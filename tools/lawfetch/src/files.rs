//! Attached original files: input, validation and manifest transitions.
use crate::{Manifest, Number, Result, SCHEMA, sha256, validate_id};
use serde::{Deserialize, Serialize};
use std::collections::{BTreeMap, BTreeSet};
use ureq::http::Uri;

pub const FILES_SCHEMA: &str = "lawfetch-files-1";
const DEFAULT_ORIGIN: &str = "https://www.law.go.kr";

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Target {
    pub no: String,
    pub url: String,
}

fn form_stem(no: &str) -> Result<String> {
    Ok(Number::form(&format!("별표 {no}"))?.stem())
}

impl Target {
    pub fn paths(&self) -> Result<[String; 3]> {
        Ok([
            Kind::Pdf.path(&self.no)?,
            Kind::Hwp.path(&self.no)?,
            Kind::Zip.path(&self.no)?,
        ])
    }
}

pub struct Source {
    pub law_id: String,
    pub mst: String,
    pub ef_yd: String,
    pub hash: String,
    pub targets: Vec<Target>,
}

impl Source {
    pub fn parse(bytes: &[u8]) -> Result<Self> {
        let manifest: Manifest = serde_json::from_slice(bytes)?;
        if manifest.schema != SCHEMA {
            return Err("unsupported source manifest schema".into());
        }
        if manifest.finished_at.as_deref().is_none_or(str::is_empty) {
            return Err("source manifest is unfinished".into());
        }
        validate_id(&manifest.law_id)?;
        validate_id(&manifest.mst)?;
        validate_id(&manifest.ef_yd)?;
        if manifest.ef_yd.len() != 8 {
            return Err("source ef_yd must have eight digits".into());
        }
        let mut targets = Vec::new();
        let mut seen = BTreeSet::new();
        for item in manifest.missing {
            let Some(url) = item.pdf else { continue };
            let number = Number::form(&format!("별표 {}", crate::field(&item.arguments, "no")?))?;
            let no = number.api_no();
            if !seen.insert(no.clone()) {
                return Err(format!("duplicate attached number: {no}").into());
            }
            targets.push(Target { no, url });
        }
        Ok(Self {
            law_id: manifest.law_id,
            mst: manifest.mst,
            ef_yd: manifest.ef_yd,
            hash: sha256(bytes),
            targets,
        })
    }
}

// Compare the parsed authority as well as the textual scheme and authority.
// Prefix lookalikes, userinfo, fragments and ambiguous slash spellings are rejected.
fn origin(url: &str) -> Result<&str> {
    if url
        .bytes()
        .any(|b| b.is_ascii_whitespace() || b.is_ascii_control() || b == b'\\' || b == b'#')
    {
        return Err("invalid URL characters".into());
    }
    let (scheme, rest) = url
        .split_once("://")
        .ok_or("absolute HTTP(S) URL required")?;
    if !matches!(scheme, "http" | "https") {
        return Err("HTTP(S) scheme required".into());
    }
    let authority = rest.split(['/', '?']).next().ok_or("missing authority")?;
    if authority.is_empty() || authority.contains('@') {
        return Err("invalid URL authority".into());
    }
    let uri: Uri = url.parse()?;
    if uri.scheme_str() != Some(scheme)
        || uri.authority().map(|a| a.as_str()) != Some(authority)
        || uri.host().is_none_or(str::is_empty)
    {
        return Err("invalid URL authority".into());
    }
    let host = uri.host().ok_or("missing host")?;
    if authority != host && uri.port_u16().is_none() {
        return Err("invalid URL port".into());
    }
    Ok(&url[..scheme.len() + 3 + authority.len()])
}

pub fn check_allow_origin(value: &str) -> Result<()> {
    if origin(value)? != value {
        return Err("allow-origin must be exactly scheme://host[:port]".into());
    }
    Ok(())
}

pub fn check_url(url: &str, allow_origin: Option<&str>) -> Result<()> {
    let origin = origin(url)?;
    if origin != DEFAULT_ORIGIN && Some(origin) != allow_origin {
        return Err(format!("origin not allowed: {origin}").into());
    }
    Ok(())
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "lowercase")]
pub enum Kind {
    Pdf,
    Hwp,
    Zip,
}

impl std::fmt::Display for Kind {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        f.write_str(match self {
            Self::Pdf => "pdf",
            Self::Hwp => "hwp",
            Self::Zip => "zip",
        })
    }
}

impl Kind {
    pub fn detect(bytes: &[u8]) -> Option<Self> {
        if bytes.starts_with(b"%PDF") {
            Some(Self::Pdf)
        } else if bytes.starts_with(b"\xd0\xcf\x11\xe0") {
            Some(Self::Hwp)
        } else if bytes.starts_with(b"PK\x03\x04") {
            Some(Self::Zip)
        } else {
            None
        }
    }

    pub fn path(self, no: &str) -> Result<String> {
        Ok(format!("attached_{}.{self}", form_stem(no)?))
    }
}

#[derive(Debug)]
pub struct Failure {
    pub reason: String,
    pub status: Option<u16>,
}

impl Failure {
    pub fn new(reason: impl ToString, status: Option<u16>) -> Self {
        Self {
            reason: reason.to_string().lines().collect::<Vec<_>>().join(" "),
            status,
        }
    }
}

pub fn check_status(status: u16, location: Option<&str>) -> std::result::Result<(), Failure> {
    if status == 200 {
        Ok(())
    } else {
        let reason = if (300..400).contains(&status) {
            format!(
                "HTTP {status} redirect not followed: {}",
                location.unwrap_or("(no Location)")
            )
        } else {
            format!("HTTP {status}")
        };
        Err(Failure::new(reason, Some(status)))
    }
}

pub fn check_length(length: Option<u64>, max_bytes: u64) -> std::result::Result<(), Failure> {
    if length.is_some_and(|n| n > max_bytes) {
        return Err(Failure::new(
            format!("Content-Length exceeds max-bytes ({max_bytes})"),
            Some(200),
        ));
    }
    Ok(())
}

pub fn check_body(
    bytes: &[u8],
    length: Option<u64>,
    max_bytes: u64,
) -> std::result::Result<Kind, Failure> {
    let received = bytes.len() as u64;
    if received > max_bytes {
        return Err(Failure::new(
            format!("body exceeds max-bytes ({max_bytes})"),
            Some(200),
        ));
    }
    if length.is_some_and(|n| n != received) {
        return Err(Failure::new(
            format!(
                "Content-Length mismatch: received {received}, expected {}",
                length.unwrap_or_default()
            ),
            Some(200),
        ));
    }
    if bytes.is_empty() {
        return Err(Failure::new("empty body", Some(200)));
    }
    Kind::detect(bytes).ok_or_else(|| Failure::new("unrecognized document signature", Some(200)))
}

#[derive(Debug)]
pub struct Download {
    pub bytes: Vec<u8>,
    pub length: Option<u64>,
    pub content_type: Option<String>,
    pub content_disposition: Option<String>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct Downloaded {
    pub no: String,
    pub url: String,
    pub fetched_at: String,
    pub status: u16,
    pub content_type: Option<String>,
    pub content_disposition: Option<String>,
    pub bytes: u64,
    pub sha256: String,
    pub kind: Kind,
    pub path: String,
}

impl Downloaded {
    pub fn new(
        target: &Target,
        download: &Download,
        kind: Kind,
        fetched_at: String,
    ) -> Result<Self> {
        Ok(Self {
            no: target.no.clone(),
            url: target.url.clone(),
            fetched_at,
            status: 200,
            content_type: download.content_type.clone(),
            content_disposition: download.content_disposition.clone(),
            bytes: download.bytes.len() as u64,
            sha256: sha256(&download.bytes),
            kind,
            path: kind.path(&target.no)?,
        })
    }

    pub fn matches(&self, bytes: &[u8]) -> bool {
        self.bytes == bytes.len() as u64
            && self.sha256 == sha256(bytes)
            && Kind::detect(bytes) == Some(self.kind)
    }
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct Failed {
    pub no: String,
    pub url: String,
    pub fetched_at: String,
    pub reason: String,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub status: Option<u16>,
}

impl Failed {
    pub fn new(target: &Target, failure: Failure, fetched_at: String) -> Self {
        Self {
            no: target.no.clone(),
            url: target.url.clone(),
            fetched_at,
            reason: failure.reason,
            status: failure.status,
        }
    }
}

#[derive(Debug)]
pub enum Attempt {
    Saved(Downloaded),
    Failed(Failed),
}

#[derive(Debug, Serialize, Deserialize)]
pub struct FilesManifest {
    pub schema: String,
    pub law_id: String,
    pub mst: String,
    pub ef_yd: String,
    pub source_manifest_sha256: String,
    pub started_at: String,
    pub finished_at: Option<String>,
    pub delay_ms: u64,
    pub files: Vec<Downloaded>,
    pub failed: Vec<Failed>,
}

impl FilesManifest {
    pub fn new(source: &Source, now: String, delay_ms: u64) -> Self {
        Self {
            schema: FILES_SCHEMA.into(),
            law_id: source.law_id.clone(),
            mst: source.mst.clone(),
            ef_yd: source.ef_yd.clone(),
            source_manifest_sha256: source.hash.clone(),
            started_at: now,
            finished_at: None,
            delay_ms,
            files: Vec::new(),
            failed: Vec::new(),
        }
    }

    pub fn check(&self) -> Result<()> {
        if self.schema != FILES_SCHEMA {
            return Err("unsupported files manifest schema".into());
        }
        let mut seen = BTreeSet::new();
        for f in &self.files {
            if f.path != f.kind.path(&f.no)? || f.status != 200 || !seen.insert(form_stem(&f.no)?) {
                return Err(format!("invalid or duplicate files entry: {}", f.path).into());
            }
        }
        for f in &self.failed {
            if !seen.insert(form_stem(&f.no)?) {
                return Err(format!("duplicate failed number: {}", f.no).into());
            }
        }
        Ok(())
    }

    pub fn check_source(&self, source: &Source) -> Result<()> {
        if self.source_manifest_sha256 != source.hash {
            return Err("source_manifest_sha256 mismatch".into());
        }
        self.check()?;
        if self.law_id != source.law_id || self.mst != source.mst || self.ef_yd != source.ef_yd {
            return Err("files manifest identity mismatch".into());
        }
        let targets: BTreeMap<_, _> = source.targets.iter().map(|t| (&t.no, &t.url)).collect();
        for (no, url) in self
            .files
            .iter()
            .map(|f| (&f.no, &f.url))
            .chain(self.failed.iter().map(|f| (&f.no, &f.url)))
        {
            if targets.get(no) != Some(&url) {
                return Err(format!("files manifest entry outside source targets: {no}").into());
            }
        }
        Ok(())
    }

    pub fn pending<'a>(&self, targets: &'a [Target], valid: &BTreeSet<String>) -> Vec<&'a Target> {
        targets
            .iter()
            .filter(|target| {
                !self
                    .files
                    .iter()
                    .any(|f| f.no == target.no && valid.contains(&f.no))
            })
            .collect()
    }

    pub fn record(&mut self, attempt: Attempt, delay_ms: u64, finished_at: Option<String>) {
        let no = match &attempt {
            Attempt::Saved(f) => &f.no,
            Attempt::Failed(f) => &f.no,
        };
        self.files.retain(|f| f.no != *no);
        self.failed.retain(|f| f.no != *no);
        match attempt {
            Attempt::Saved(f) => self.files.push(f),
            Attempt::Failed(f) => self.failed.push(f),
        }
        self.delay_ms = delay_ms;
        self.finished_at = finished_at;
    }
}
