pub mod agent_api;
pub mod breadth;
pub mod bridge;
pub mod cases;
pub mod charts;
pub mod config;
pub mod graph;
pub mod html;
pub mod lean;
mod out;
mod pages;
pub mod route;

use serde::{Deserialize, Serialize};
use sha2::{Digest, Sha256};
use std::{
    collections::BTreeMap,
    fmt, fs,
    path::{Path, PathBuf},
};

pub type Result<T> = std::result::Result<T, SiteError>;
#[derive(Debug)]
pub enum SiteError {
    Data {
        file: String,
        line: usize,
        message: String,
    },
    Usage(String),
}
impl fmt::Display for SiteError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::Data {
                file,
                line,
                message,
            } => write!(f, "{file}:{line}: {message}"),
            Self::Usage(message) => write!(f, "{message}"),
        }
    }
}
impl std::error::Error for SiteError {}
pub fn error(file: impl Into<String>, line: usize, message: impl Into<String>) -> SiteError {
    SiteError::Data {
        file: file.into(),
        line,
        message: message.into(),
    }
}
pub fn hash(bytes: &[u8]) -> String {
    format!("{:x}", Sha256::digest(bytes))
}
pub fn relative(root: &Path, path: &Path) -> String {
    path.strip_prefix(root)
        .unwrap_or_else(|_| Path::new("[저장소 밖]"))
        .to_string_lossy()
        .replace('\\', "/")
}
pub fn is_link(meta: &fs::Metadata) -> bool {
    #[cfg(windows)]
    {
        use std::os::windows::fs::MetadataExt;
        meta.file_type().is_symlink() || meta.file_attributes() & 0x400 != 0
    }
    #[cfg(not(windows))]
    {
        meta.file_type().is_symlink()
    }
}
#[derive(Clone, Serialize)]
pub struct Input {
    pub path: String,
    pub sha256: String,
    pub bytes: usize,
}
pub struct Reader {
    pub root: PathBuf,
    pub inputs: BTreeMap<String, Input>,
}
impl Reader {
    pub fn new(root: PathBuf) -> Self {
        Self {
            root,
            inputs: BTreeMap::new(),
        }
    }
    pub fn name(&self, path: &Path) -> String {
        relative(&self.root, path)
    }
    pub fn fail(&self, path: &Path, line: usize, msg: impl Into<String>) -> SiteError {
        error(self.name(path), line, msg)
    }
    pub fn checked_path(&self, path: &Path) -> Result<PathBuf> {
        let path = self.root.join(path);
        let mut ancestor = path.as_path();
        let mut missing = Vec::new();
        let usage = || SiteError::Usage("설정·입력 경로는 저장소 안이어야 함".into());
        loop {
            match fs::canonicalize(ancestor) {
                Ok(mut canonical) => {
                    if !canonical.starts_with(&self.root) {
                        return Err(usage());
                    }
                    for part in missing.into_iter().rev() {
                        canonical.push(part);
                    }
                    return Ok(canonical);
                }
                Err(e) if e.kind() == std::io::ErrorKind::NotFound => {
                    missing.push(ancestor.file_name().ok_or_else(usage)?);
                    ancestor = ancestor.parent().ok_or_else(usage)?;
                }
                Err(e) => return Err(self.fail(&path, 1, format!("경로 확인 실패: {}", e.kind()))),
            }
        }
    }
    pub fn text(&mut self, path: &Path) -> Result<String> {
        let path = self.checked_path(path)?;
        let bytes =
            fs::read(&path).map_err(|e| self.fail(&path, 1, format!("읽기 실패: {}", e.kind())))?;
        let key = self.name(&path);
        self.inputs.insert(
            key.clone(),
            Input {
                path: key,
                sha256: hash(&bytes),
                bytes: bytes.len(),
            },
        );
        String::from_utf8(bytes).map_err(|_| self.fail(&path, 1, "UTF-8이 아님"))
    }
    pub fn json<T: for<'de> Deserialize<'de>>(&mut self, path: &Path) -> Result<T> {
        let text = self.text(path)?;
        serde_json::from_str(text.trim_start_matches('\u{feff}'))
            .map_err(|e| self.fail(path, e.line(), format!("JSON 자료 오류: {e}")))
    }
    pub fn jsonl<T: for<'de> Deserialize<'de>>(&mut self, path: &Path) -> Result<Vec<T>> {
        let text = self.text(path)?;
        text.lines()
            .enumerate()
            .filter(|(_, s)| !s.trim().is_empty())
            .map(|(i, s)| {
                serde_json::from_str(s)
                    .map_err(|e| self.fail(path, i + 1, format!("JSONL 자료 오류: {e}")))
            })
            .collect()
    }
    pub fn entries(&self, path: &Path) -> Result<Vec<PathBuf>> {
        let checked = self.checked_path(path)?;
        if fs::symlink_metadata(path).is_ok_and(|meta| is_link(&meta)) {
            return Err(self.fail(&checked, 1, "링크 폴더는 훑지 않음"));
        }
        let mut entries = Vec::new();
        for entry in fs::read_dir(&checked)
            .map_err(|e| self.fail(&checked, 1, format!("폴더 읽기 실패: {}", e.kind())))?
        {
            let entry = entry
                .map_err(|e| self.fail(&checked, 1, format!("폴더 항목 오류: {}", e.kind())))?;
            let path = entry.path();
            let meta = fs::symlink_metadata(&path)
                .map_err(|e| self.fail(&path, 1, format!("폴더 항목 오류: {}", e.kind())))?;
            if !is_link(&meta) {
                entries.push(path);
            }
        }
        entries.sort();
        Ok(entries)
    }
}
#[derive(Debug, Clone)]
pub struct Options {
    pub root: PathBuf,
    pub config: PathBuf,
    pub out: Option<PathBuf>,
    pub base_url: Option<String>,
    pub check: bool,
}
pub fn run(options: &Options) -> Result<()> {
    out::run(options)
}
