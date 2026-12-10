use super::{Clock, Http, atomic_write, lock_law};
use crate::{
    Result,
    files::{
        Attempt, Download, Downloaded, Failed, Failure, FilesManifest, Source, Target,
        check_allow_origin, check_body, check_length, check_status, check_url,
    },
    remaining_delay,
};
use std::{
    collections::BTreeSet,
    fs,
    io::{ErrorKind, Read},
    path::{Path, PathBuf},
    time::Duration,
};

#[derive(Debug)]
pub struct FilesConfig {
    pub dir: PathBuf,
    pub delay_ms: u64,
    pub timeout_s: u64,
    pub max_bytes: u64,
    pub allow_origin: Option<String>,
}

impl FilesConfig {
    fn validate(&self) -> Result<()> {
        if self.timeout_s == 0 {
            return Err("timeout-s must be positive".into());
        }
        if self.max_bytes == 0 || self.max_bytes >= usize::MAX as u64 {
            return Err("max-bytes must be positive and leave room for one extra byte".into());
        }
        if let Some(origin) = &self.allow_origin {
            check_allow_origin(origin)?;
        }
        Ok(())
    }
}

#[derive(Debug)]
pub struct InputError(String);

impl std::fmt::Display for InputError {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        f.write_str(&self.0)
    }
}
impl std::error::Error for InputError {}

fn input<T>(result: Result<T>) -> Result<T> {
    result.map_err(|e| Box::new(InputError(e.to_string())) as Box<dyn std::error::Error>)
}

#[derive(Debug, Default)]
pub struct FilesStats {
    pub ok: usize,
    pub failed: usize,
    pub skipped: usize,
}

pub trait FileTransport {
    fn get(&mut self, url: &str, max_bytes: u64) -> std::result::Result<Download, Failure>;
}

pub struct FileHttp {
    timeout_s: u64,
}

impl FileHttp {
    pub fn new(timeout_s: u64) -> Self {
        Self { timeout_s }
    }
}

impl FileTransport for FileHttp {
    fn get(&mut self, url: &str, max_bytes: u64) -> std::result::Result<Download, Failure> {
        // A fresh agent per GET avoids pooled-connection retries. The existing HTTP
        // configuration disables redirects and proxies and sets a global timeout.
        let http = Http::new(self.timeout_s).map_err(|e| Failure::new(e, None))?;
        let mut response = http
            .0
            .get(url)
            .header("Accept-Encoding", "identity")
            .header("Connection", "close")
            .call()
            .map_err(|e| Failure::new(e, None))?;
        let status = response.status().as_u16();
        let location = response
            .headers()
            .get("Location")
            .map(|v| String::from_utf8_lossy(v.as_bytes()));
        check_status(status, location.as_deref())?;
        let header = |name: &str| -> std::result::Result<Option<String>, Failure> {
            response
                .headers()
                .get(name)
                .map(|v| {
                    std::str::from_utf8(v.as_bytes())
                        .map(str::to_owned)
                        .map_err(|e| Failure::new(format!("invalid {name}: {e}"), Some(status)))
                })
                .transpose()
        };
        let length = header("Content-Length")?
            .map(|s| s.parse::<u64>())
            .transpose()
            .map_err(|e| Failure::new(format!("invalid Content-Length: {e}"), Some(status)))?;
        check_length(length, max_bytes)?;
        let content_type = header("Content-Type")?;
        let content_disposition = header("Content-Disposition")?;
        let mut bytes = Vec::new();
        let limit = max_bytes.saturating_add(1);
        let result = response
            .body_mut()
            .as_reader()
            .take(limit)
            .read_to_end(&mut bytes);
        if let Err(e) = result {
            if length.is_some_and(|n| n != bytes.len() as u64) {
                return Err(Failure::new(
                    format!(
                        "Content-Length mismatch: received {}, expected {}; {e}",
                        bytes.len(),
                        length.unwrap_or_default()
                    ),
                    Some(status),
                ));
            }
            return Err(Failure::new(format!("body read failed: {e}"), Some(status)));
        }
        Ok(Download {
            bytes,
            length,
            content_type,
            content_disposition,
        })
    }
}

fn source_and_destination(dir: &Path) -> Result<(PathBuf, PathBuf, Source)> {
    let dir = fs::canonicalize(dir)?;
    let name = dir
        .file_name()
        .and_then(|s| s.to_str())
        .ok_or("invalid version folder name")?;
    let parent = dir.parent().ok_or("version folder has no parent")?;
    let dest = parent.join(format!("{name}.files"));
    let source = Source::parse(&fs::read(dir.join("manifest.json"))?)?;
    if name != format!("{}_{}", source.mst, source.ef_yd) {
        return Err("source manifest directory identity mismatch".into());
    }
    Ok((dir, dest, source))
}

// Only ordinary files within the sibling are accepted; never follow a link into
// the immutable source directory (including Windows directory junctions).
fn existing_dir(dir: &Path) -> Result<bool> {
    match fs::symlink_metadata(dir) {
        Ok(m) if m.file_type().is_dir() && fs::canonicalize(dir)? == dir => Ok(true),
        Ok(_) => Err(format!("not a regular files directory: {}", dir.display()).into()),
        Err(e) if e.kind() == ErrorKind::NotFound => Ok(false),
        Err(e) => Err(e.into()),
    }
}

fn regular_bytes(path: &Path) -> Result<Option<Vec<u8>>> {
    match fs::symlink_metadata(path) {
        Ok(m) if m.file_type().is_file() => Ok(Some(fs::read(path)?)),
        Ok(_) => Err(format!("not a regular file: {}", path.display()).into()),
        Err(e) if e.kind() == ErrorKind::NotFound => Ok(None),
        Err(e) => Err(e.into()),
    }
}

fn load(dir: &Path) -> Result<Option<FilesManifest>> {
    regular_bytes(&dir.join("manifest.json"))?
        .map(|bytes| {
            let manifest: FilesManifest = serde_json::from_slice(&bytes)?;
            manifest.check()?;
            Ok(manifest)
        })
        .transpose()
}

fn save(dir: &Path, manifest: &FilesManifest) -> Result<()> {
    let mut bytes = serde_json::to_vec_pretty(manifest)?;
    bytes.push(b'\n');
    atomic_write(&dir.join("manifest.json"), &bytes)
}

// Only our exact temporary-name pattern and generated target paths are eligible
// for recovery cleanup. Unknown files are never removed.
fn temp_name(name: &str) -> bool {
    name.strip_prefix(".lawfetch-")
        .and_then(|s| s.strip_suffix(".tmp"))
        .and_then(|s| s.split_once('-'))
        .is_some_and(|(a, b)| {
            [a, b]
                .iter()
                .all(|s| !s.is_empty() && s.bytes().all(|b| b.is_ascii_digit()))
        })
}

fn inspect(dir: &Path, source: &Source, has_manifest: bool) -> Result<Vec<PathBuf>> {
    let mut allowed = BTreeSet::new();
    if has_manifest {
        allowed.insert("manifest.json".to_owned());
        for target in &source.targets {
            allowed.extend(target.paths()?);
        }
    }
    let mut temps = Vec::new();
    for entry in fs::read_dir(dir)? {
        let entry = entry?;
        let name = entry.file_name();
        let name = name.to_str().ok_or("non-UTF-8 files directory entry")?;
        if !entry.file_type()?.is_file() {
            return Err(format!("unexpected directory or link: {name}").into());
        }
        if temp_name(name) {
            temps.push(entry.path());
        } else if !allowed.contains(name) {
            return Err(format!("unrecognized files directory entry: {name}").into());
        }
    }
    Ok(temps)
}

fn remove_if_present(path: &Path) -> Result<()> {
    match fs::remove_file(path) {
        Ok(()) => Ok(()),
        Err(e) if e.kind() == ErrorKind::NotFound => Ok(()),
        Err(e) => Err(e.into()),
    }
}

fn cleanup(dir: &Path, target: &Target, keep: Option<&str>) -> Result<()> {
    for path in target.paths()? {
        if keep != Some(path.as_str()) {
            remove_if_present(&dir.join(path))?;
        }
    }
    Ok(())
}

fn wait<C: Clock>(clock: &mut C, last_end: Option<Duration>, delay: Duration) {
    loop {
        let remaining = remaining_delay(last_end, clock.monotonic(), delay);
        if remaining.is_zero() {
            break;
        }
        clock.sleep(remaining);
    }
}

pub fn files<T: FileTransport, C: Clock>(
    config: &FilesConfig,
    transport: &mut T,
    clock: &mut C,
) -> Result<FilesStats> {
    input(config.validate())?;
    let (dir, dest, source) = input(source_and_destination(&config.dir))?;
    if source.targets.is_empty() && !input(existing_dir(&dest))? {
        return Ok(FilesStats::default());
    }
    // Reuse the collector's OS lock, outside both version and files directories.
    // This also excludes a concurrent fetch touching the source while we run.
    let _lock = lock_law(dir.parent().ok_or("missing source parent")?)?;
    let (_, _, locked_source) = input(source_and_destination(&dir))?;
    if locked_source.hash != source.hash {
        return input(Err("source manifest changed before acquiring lock".into()));
    }
    let exists = input(existing_dir(&dest))?;
    let previous = if exists { input(load(&dest))? } else { None };
    if let Some(m) = &previous {
        input(m.check_source(&source))?;
    }
    if source.targets.is_empty() {
        return Ok(FilesStats::default());
    }
    let has_manifest = previous.is_some();
    let mut manifest = match previous {
        Some(m) => m,
        None => FilesManifest::new(&source, clock.timestamp()?, config.delay_ms),
    };
    let temps = if exists {
        input(inspect(&dest, &source, has_manifest))?
    } else {
        Vec::new()
    };
    let mut valid = BTreeSet::new();
    for entry in &manifest.files {
        if regular_bytes(&dest.join(&entry.path))?.is_some_and(|bytes| entry.matches(&bytes)) {
            valid.insert(entry.no.clone());
        }
    }
    let pending = manifest.pending(&source.targets, &valid);
    let skipped = source.targets.len() - pending.len();
    for temp in temps {
        remove_if_present(&temp)?;
    }
    for target in &source.targets {
        if valid.contains(&target.no) {
            let entry = manifest
                .files
                .iter()
                .find(|f| f.no == target.no)
                .ok_or("missing valid entry")?;
            cleanup(&dest, target, Some(&entry.path))?;
        }
    }
    if pending.is_empty() {
        return Ok(FilesStats {
            ok: skipped,
            failed: 0,
            skipped,
        });
    }

    // Persist source identity before the first GET, and mark a resumed run active.
    manifest.finished_at = None;
    manifest.delay_ms = config.delay_ms;
    save(&dest, &manifest)?;
    let mut last_end = None;
    let delay = Duration::from_millis(config.delay_ms);
    for (index, target) in pending.iter().enumerate() {
        let result = match check_url(&target.url, config.allow_origin.as_deref()) {
            Ok(()) => {
                wait(clock, last_end, delay);
                let result = transport.get(&target.url, config.max_bytes);
                last_end = Some(clock.monotonic());
                result
            }
            Err(e) => Err(Failure::new(e, None)),
        };
        let now = clock.timestamp()?;
        let assessed = result.and_then(|download| {
            check_body(&download.bytes, download.length, config.max_bytes)
                .map(|kind| (download, kind))
        });
        let (attempt, keep) = match assessed {
            Ok((download, kind)) => {
                let entry = Downloaded::new(target, &download, kind, now.clone())?;
                atomic_write(&dest.join(&entry.path), &download.bytes)?;
                let path = entry.path.clone();
                (Attempt::Saved(entry), Some(path))
            }
            Err(failure) => (
                Attempt::Failed(Failed::new(target, failure, now.clone())),
                None,
            ),
        };
        let finished_at = (index + 1 == pending.len()).then_some(now);
        manifest.record(attempt, config.delay_ms, finished_at);
        save(&dest, &manifest)?;
        // If an interruption left an old extension/orphan, the next run repeats
        // this cleanup under the same lock. Never delete an unrelated entry.
        cleanup(&dest, target, keep.as_deref())?;
    }
    Ok(FilesStats {
        ok: manifest.files.len(),
        failed: manifest.failed.len(),
        skipped,
    })
}

pub fn verify_files(dir: &Path) -> Result<(usize, Vec<String>)> {
    let manifest = load(dir)?.ok_or("files manifest.json not found")?;
    let mut differences = Vec::new();
    let mut known = BTreeSet::from(["manifest.json"]);
    for entry in &manifest.files {
        known.insert(entry.path.as_str());
        match regular_bytes(&dir.join(&entry.path)) {
            Ok(Some(bytes)) if entry.matches(&bytes) => {}
            Ok(_) => differences.push(format!(
                "{}: missing or size/SHA-256/signature mismatch",
                entry.path
            )),
            Err(e) => differences.push(format!("{}: {e}", entry.path)),
        }
    }
    for entry in fs::read_dir(dir)? {
        let entry = entry?;
        let name = entry.file_name();
        if !name.to_str().is_some_and(|s| known.contains(s)) {
            differences.push(format!("unlisted entry: {}", name.to_string_lossy()));
        }
    }
    differences.sort();
    Ok((manifest.files.len(), differences))
}
