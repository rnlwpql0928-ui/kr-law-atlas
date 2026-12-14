use crate::{
    FileEntry, Info, Manifest, Planner, Request, Response, Result, SCHEMA, kst_timestamp,
    next_streak, remaining_delay, validate_id,
};
use std::{
    fs::{self, File, OpenOptions},
    io::{ErrorKind, Read, Write},
    path::{Path, PathBuf},
    sync::atomic::{AtomicU64, Ordering},
    time::{Duration, Instant, SystemTime, UNIX_EPOCH},
};
use ureq::tls::{TlsConfig, TlsProvider};

mod files;
pub use files::{FileHttp, FileTransport, FilesConfig, FilesStats, InputError, files};

#[derive(Debug)]
pub struct Config {
    pub law_id: String,
    pub out: PathBuf,
    pub endpoint: String,
    pub delay_ms: u64,
    pub timeout_s: u64,
    pub max_calls: Option<u64>,
}

#[derive(Debug, Default)]
pub struct Stats {
    pub fetched: u64,
    pub skipped: u64,
    pub missing: usize,
    pub calls: u64,
    pub complete: bool,
}

pub trait Clock {
    fn monotonic(&self) -> Duration;
    fn timestamp(&self) -> Result<String>;
    fn sleep(&mut self, duration: Duration);
}

pub struct RealClock(Instant);

impl Default for RealClock {
    fn default() -> Self {
        Self(Instant::now())
    }
}

impl Clock for RealClock {
    fn monotonic(&self) -> Duration {
        self.0.elapsed()
    }
    fn timestamp(&self) -> Result<String> {
        kst_timestamp(SystemTime::now().duration_since(UNIX_EPOCH)?.as_secs())
    }
    fn sleep(&mut self, duration: Duration) {
        std::thread::sleep(duration);
    }
}

pub trait Transport {
    fn post(&mut self, endpoint: &str, body: &[u8]) -> Result<Vec<u8>>;
}

pub struct Http(ureq::Agent);

impl Http {
    pub fn new(timeout_s: u64) -> Result<Self> {
        if timeout_s == 0 {
            return Err("timeout-s must be positive".into());
        }
        let config = ureq::Agent::config_builder()
            .tls_config(
                TlsConfig::builder()
                    .provider(TlsProvider::NativeTls)
                    .build(),
            )
            .timeout_global(Some(Duration::from_secs(timeout_s)))
            .http_status_as_error(false)
            .max_redirects(0)
            .proxy(None)
            .build();
        Ok(Self(config.new_agent()))
    }
}

impl Transport for Http {
    fn post(&mut self, endpoint: &str, body: &[u8]) -> Result<Vec<u8>> {
        let mut response = self
            .0
            .post(endpoint)
            .header("Content-Type", "application/json")
            .header("Accept", "application/json, text/event-stream")
            .send(body)?;
        if response.status().as_u16() != 200 {
            return Err(format!("HTTP {}", response.status()).into());
        }
        let mut bytes = Vec::new();
        response.body_mut().as_reader().read_to_end(&mut bytes)?;
        Ok(bytes)
    }
}

pub struct Paced<'a, T, C> {
    transport: &'a mut T,
    clock: &'a mut C,
    endpoint: &'a str,
    delay: Duration,
    max_calls: Option<u64>,
    last_end: Option<Duration>,
}

impl<'a, T: Transport, C: Clock> Paced<'a, T, C> {
    pub fn new(config: &'a Config, transport: &'a mut T, clock: &'a mut C) -> Self {
        Self {
            transport,
            clock,
            endpoint: &config.endpoint,
            delay: Duration::from_millis(config.delay_ms),
            max_calls: config.max_calls,
            last_end: None,
        }
    }

    pub fn call(&mut self, request: &Request, stats: &mut Stats) -> Result<Option<Vec<u8>>> {
        if self.max_calls.is_some_and(|n| stats.calls >= n) {
            return Ok(None);
        }
        // Use the end of the preceding transfer, even when disk I/O occurred in between.
        loop {
            let wait = remaining_delay(self.last_end, self.clock.monotonic(), self.delay);
            if wait.is_zero() {
                break;
            }
            self.clock.sleep(wait);
        }
        stats.calls += 1;
        let body = serde_json::to_vec(&request.rpc(stats.calls))?;
        let result = self.transport.post(self.endpoint, &body);
        self.last_end = Some(self.clock.monotonic());
        result.map(Some)
    }

    fn timestamp(&self) -> Result<String> {
        self.clock.timestamp()
    }
}

static TEMP_ID: AtomicU64 = AtomicU64::new(0);

struct Temp(PathBuf);
impl Drop for Temp {
    fn drop(&mut self) {
        let _ = fs::remove_file(&self.0);
    }
}

fn atomic_write(path: &Path, bytes: &[u8]) -> Result<()> {
    let parent = path.parent().ok_or("missing file parent")?;
    fs::create_dir_all(parent)?;
    for _ in 0..100 {
        let serial = TEMP_ID.fetch_add(1, Ordering::Relaxed);
        let temp = parent.join(format!(".lawfetch-{}-{serial}.tmp", std::process::id()));
        let mut file = match OpenOptions::new().write(true).create_new(true).open(&temp) {
            Ok(f) => f,
            Err(e) if e.kind() == ErrorKind::AlreadyExists => continue,
            Err(e) => return Err(e.into()),
        };
        let guard = Temp(temp);
        // Close the handle before rename on Windows, including write failures.
        let written = file.write_all(bytes).and_then(|()| file.sync_all());
        drop(file);
        written?;
        fs::rename(&guard.0, path)?;
        return Ok(());
    }
    Err("could not allocate temporary file".into())
}

fn read_optional(path: &Path) -> Result<Option<Vec<u8>>> {
    match fs::read(path) {
        Ok(bytes) => Ok(Some(bytes)),
        Err(e) if e.kind() == ErrorKind::NotFound => Ok(None),
        Err(e) => Err(e.into()),
    }
}

struct Store {
    dir: PathBuf,
    manifest: Manifest,
}

impl Store {
    fn load(dir: PathBuf) -> Result<Option<Self>> {
        let Some(bytes) = read_optional(&dir.join("manifest.json"))? else {
            return Ok(None);
        };
        let manifest: Manifest = serde_json::from_slice(&bytes)?;
        if manifest.schema != SCHEMA {
            return Err("unsupported manifest schema".into());
        }
        manifest.check_paths()?;
        Ok(Some(Self { dir, manifest }))
    }

    fn cached(&self, request: &Request) -> Result<Option<Vec<u8>>> {
        let Some(entry) = self
            .manifest
            .files
            .iter()
            .find(|f| f.matches_request(request))
        else {
            return Ok(None);
        };
        let bytes = read_optional(&self.dir.join(&request.path))?;
        Ok(bytes.filter(|b| entry.matches(b)))
    }

    fn save(&self) -> Result<()> {
        let mut bytes = serde_json::to_vec_pretty(&self.manifest)?;
        bytes.push(b'\n');
        atomic_write(&self.dir.join("manifest.json"), &bytes)
    }

    fn record(
        &mut self,
        request: &Request,
        bytes: &[u8],
        assessment: crate::Assessment,
        timestamp: String,
        delay_ms: u64,
    ) -> Result<()> {
        let entry = FileEntry::new(request, bytes, timestamp);
        atomic_write(&self.dir.join(&request.path), bytes)?;
        self.manifest.record(entry, assessment.missing, delay_ms);
        self.save()
    }
}

// One collector per law/output root. An OS file lock is released even after process death.
// The persistent lock file is outside the immutable version directory.
fn lock_law(root: &Path) -> Result<File> {
    fs::create_dir_all(root)?;
    let file = OpenOptions::new()
        .read(true)
        .write(true)
        .create(true)
        .truncate(false)
        .open(root.join(".lawfetch.lock"))?;
    file.try_lock()
        .map_err(|e| format!("law already locked or lock failed: {e}"))?;
    Ok(file)
}

fn resume(root: &Path, config: &Config, request: &Request) -> Result<Option<(Store, Info)>> {
    let mut candidate = None;
    for item in fs::read_dir(root)? {
        let item = item?;
        if !item.file_type()?.is_dir() {
            continue;
        }
        let name = item.file_name();
        let Some(name) = name.to_str() else {
            continue;
        };
        let Some((mst, date)) = name.split_once('_') else {
            continue;
        };
        if validate_id(mst).is_err() || validate_id(date).is_err() || date.len() != 8 {
            continue;
        }
        let Some(store) = Store::load(item.path())? else {
            continue;
        };
        if store.manifest.finished_at.is_some() || store.manifest.endpoint != config.endpoint {
            continue;
        }
        let Some(bytes) = store.cached(request)? else {
            continue;
        };
        let response = Response::decode(&bytes, request)?;
        let info = Info::parse(&config.law_id, &response)?;
        store.manifest.check_identity(&info, &config.endpoint)?;
        if name != info.version_dir() {
            return Err("manifest directory identity mismatch".into());
        }
        if candidate.is_some() {
            return Err("multiple unfinished versions; choose a separate output root".into());
        }
        candidate = Some((store, info));
    }
    Ok(candidate)
}

pub fn fetch<T: Transport, C: Clock>(
    config: &Config,
    transport: &mut T,
    clock: &mut C,
    stats: &mut Stats,
) -> Result<()> {
    validate_id(&config.law_id)?;
    if config.timeout_s == 0 {
        return Err("timeout-s must be positive".into());
    }
    if config.max_calls == Some(0) {
        return Ok(());
    }
    let root = config.out.join(&config.law_id);
    let _lock = lock_law(&root)?;
    let info_request = Request::info(&config.law_id);
    let mut paced = Paced::new(config, transport, clock);
    let (mut store, info) = if let Some((store, info)) = resume(&root, config, &info_request)? {
        stats.skipped += 1;
        (store, info)
    } else {
        // No unfinished version: discover the current version, even if a completed copy exists.
        let started_at = paced.timestamp()?;
        let Some(bytes) = paced.call(&info_request, stats)? else {
            return Ok(());
        };
        let response = Response::decode(&bytes, &info_request)?;
        let info = Info::parse(&config.law_id, &response)?;
        let dir = root.join(info.version_dir());
        let mut store = match Store::load(dir.clone())? {
            Some(store) => {
                store.manifest.check_identity(&info, &config.endpoint)?;
                store
            }
            None => Store {
                dir,
                manifest: Manifest::new(&info, &config.endpoint, config.delay_ms, started_at),
            },
        };
        if store.cached(&info_request)?.is_some() {
            stats.skipped += 1;
        } else {
            store.record(
                &info_request,
                &bytes,
                crate::Assessment::default(),
                paced.timestamp()?,
                config.delay_ms,
            )?;
            stats.fetched += 1;
        }
        (store, info)
    };
    stats.missing = store.manifest.missing.len();
    if store.manifest.finished_at.is_none() && config.max_calls == Some(stats.calls) {
        return Ok(());
    }
    let mut planner = Planner::new(info);
    let mut streak = 0;
    while let Some(request) = planner.next() {
        if let Some(bytes) = store.cached(&request)? {
            let response = Response::decode(&bytes, &request)?;
            let assessment = planner.advance(&response)?;
            // Cache integrity includes the semantic missing record, not just the raw hash.
            let previous = store
                .manifest
                .missing
                .iter()
                .find(|m| m.tool == request.tool && m.arguments == request.arguments);
            if previous != assessment.missing.as_ref() {
                return Err(format!("cached missing record mismatch: {}", request.path).into());
            }
            if request.tool == "get_article_list"
                && store.manifest.article_count != planner.article_count()
            {
                return Err("cached article count mismatch".into());
            }
            stats.skipped += 1;
            continue;
        }
        let Some(bytes) = paced.call(&request, stats)? else {
            return Ok(());
        };
        let response = Response::decode(&bytes, &request)?;
        // Validate before exposing any raw response file.
        let assessment = planner.advance(&response)?;
        let failed = assessment.consecutive_failure;
        store.manifest.article_count = planner.article_count();
        store.record(
            &request,
            &bytes,
            assessment,
            paced.timestamp()?,
            config.delay_ms,
        )?;
        stats.fetched += 1;
        stats.missing = store.manifest.missing.len();
        streak = next_streak(streak, failed);
        if streak >= 5 {
            return Err("five consecutive unavailable/tool-error responses".into());
        }
        if config.max_calls == Some(stats.calls) {
            return Ok(());
        }
    }
    let complete = store.manifest.missing.is_empty();
    if store.manifest.finished_at.is_none() || store.manifest.complete != complete {
        store.manifest.finish(paced.timestamp()?);
        store.save()?;
    }
    stats.complete = store.manifest.complete;
    Ok(())
}

pub fn verify(dir: &Path) -> Result<(usize, Vec<String>)> {
    if dir
        .file_name()
        .and_then(|name| name.to_str())
        .is_some_and(|name| name.ends_with(".files"))
    {
        return files::verify_files(dir);
    }
    let store = Store::load(dir.to_path_buf())?.ok_or("manifest.json not found")?;
    let mut differences = Vec::new();
    for entry in &store.manifest.files {
        match fs::read(dir.join(&entry.path)) {
            Ok(bytes) if entry.matches(&bytes) => {}
            Ok(_) => differences.push(format!("{}: SHA-256 or size mismatch", entry.path)),
            Err(e) => differences.push(format!("{}: {e}", entry.path)),
        }
    }
    Ok((store.manifest.files.len(), differences))
}
