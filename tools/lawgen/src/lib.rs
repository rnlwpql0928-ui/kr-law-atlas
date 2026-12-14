use serde_json::Value;
use sha2::{Digest, Sha256};
use std::{
    fs::{self, OpenOptions},
    io::Write,
    path::Path,
    sync::atomic::{AtomicU64, Ordering},
};

pub mod check;
pub mod collect;
pub mod compare;
pub mod graph;
pub mod krlaw;
pub mod lean;
pub mod machine;
pub mod norms;
pub mod ordinance;
pub mod ordinance_atlas;
pub mod ordinance_parse;
pub mod parse;
pub mod references;
pub mod results;

pub type Result<T> = std::result::Result<T, Box<dyn std::error::Error>>;

pub fn sha256(bytes: &[u8]) -> String {
    format!("{:x}", Sha256::digest(bytes))
}

pub fn digits(s: &str) -> bool {
    !s.is_empty() && s.bytes().all(|b| b.is_ascii_digit())
}

pub fn kind_code(kind: &str) -> Result<&'static str> {
    match kind {
        "헌법" => Ok("const"),
        "법률" => Ok("act"),
        "대통령령" => Ok("decree"),
        k if k == "총리령" || k.ends_with("부령") => Ok("rule"),
        _ => Err(format!("unsupported law kind: {kind}").into()),
    }
}

static TEMP_ID: AtomicU64 = AtomicU64::new(0);

pub fn atomic_write(path: &Path, bytes: &[u8]) -> Result<()> {
    let parent = path
        .parent()
        .filter(|p| !p.as_os_str().is_empty())
        .unwrap_or(Path::new("."));
    fs::create_dir_all(parent)?;
    path.file_name().ok_or("missing output filename")?;
    let temp = parent.join(format!(
        ".lawgen-{}-{}.tmp",
        std::process::id(),
        TEMP_ID.fetch_add(1, Ordering::Relaxed)
    ));
    let mut file = OpenOptions::new()
        .write(true)
        .create_new(true)
        .open(&temp)?;
    let written = file.write_all(bytes).and_then(|()| file.sync_all());
    drop(file);
    let result = written.and_then(|()| fs::rename(&temp, path));
    if result.is_err() {
        let _ = fs::remove_file(&temp);
    }
    Ok(result?)
}

pub fn write_json(path: &Path, value: &Value) -> Result<()> {
    let mut bytes = serde_json::to_vec_pretty(value)?;
    bytes.push(b'\n');
    atomic_write(path, &bytes)
}

pub fn write_jsonl(path: &Path, rows: &[Value]) -> Result<()> {
    let mut bytes = Vec::new();
    for row in rows {
        serde_json::to_writer(&mut bytes, row)?;
        bytes.push(b'\n');
    }
    atomic_write(path, &bytes)
}
