use crate::{
    Options, Reader, Result, breadth, bridge, cases, config, error, graph, hash, lean,
    pages::{Outputs, Site, put_json},
    relative,
};
use serde_json::json;
use std::{
    fs,
    io::Write,
    path::Path,
    sync::atomic::{AtomicU64, Ordering},
};
static TEMP_COUNTER: AtomicU64 = AtomicU64::new(0);
fn old_files(dir: &Path, root: &Path, outputs: &Outputs, warnings: &mut Vec<String>) -> Result<()> {
    if !dir.exists() {
        return Ok(());
    }
    if fs::symlink_metadata(dir).is_ok_and(|meta| crate::is_link(&meta)) {
        return Ok(());
    }
    let entries = fs::read_dir(dir).map_err(|e| {
        error(
            relative(root, dir),
            1,
            format!("출력 폴더 읽기 실패: {}", e.kind()),
        )
    })?;
    for entry in entries {
        let entry = entry.map_err(|e| {
            error(
                relative(root, dir),
                1,
                format!("출력 폴더 항목 오류: {}", e.kind()),
            )
        })?;
        let path = entry.path();
        let meta = fs::symlink_metadata(&path).map_err(|e| {
            error(
                relative(root, &path),
                1,
                format!("출력 항목 오류: {}", e.kind()),
            )
        })?;
        if crate::is_link(&meta) {
            continue;
        }
        if meta.is_dir() {
            old_files(&path, root, outputs, warnings)?;
        } else if path.is_file() {
            let name = relative(root, &path);
            if !outputs.contains_key(&name) {
                warnings.push(format!("이번에 내지 않은 옛 파일: {name}"));
            }
        }
    }
    Ok(())
}
fn write_atomic(root: &Path, name: &str, bytes: &[u8]) -> Result<()> {
    let path = root.join(name);
    match fs::read(&path) {
        Ok(old) if old == bytes => return Ok(()),
        Ok(_) => {}
        Err(e) if e.kind() == std::io::ErrorKind::NotFound => {}
        Err(e) => return Err(error(name, 1, format!("기존 출력 읽기 실패: {}", e.kind()))),
    }
    let parent = path
        .parent()
        .ok_or_else(|| error(name, 1, "출력 폴더 없음"))?;
    fs::create_dir_all(parent)
        .map_err(|e| error(name, 1, format!("출력 폴더 만들기 실패: {}", e.kind())))?;
    let (temp, mut file) = loop {
        let i = TEMP_COUNTER.fetch_add(1, Ordering::Relaxed);
        let temp = parent.join(format!(".sitegen-{}-{i}.tmp", std::process::id()));
        match fs::OpenOptions::new()
            .write(true)
            .create_new(true)
            .open(&temp)
        {
            Ok(file) => break (temp, file),
            Err(e) if e.kind() == std::io::ErrorKind::AlreadyExists => continue,
            Err(e) => return Err(error(name, 1, format!("임시 파일 열기 실패: {}", e.kind()))),
        }
    };
    file.write_all(bytes)
        .map_err(|e| error(name, 1, format!("임시 파일 쓰기 실패: {}", e.kind())))?;
    file.sync_all()
        .map_err(|e| error(name, 1, format!("임시 파일 동기화 실패: {}", e.kind())))?;
    drop(file);
    fs::rename(&temp, &path)
        .map_err(|e| error(name, 1, format!("출력 파일 이름 바꾸기 실패: {}", e.kind())))?;
    Ok(())
}
pub fn run(options: &Options) -> Result<()> {
    if options
        .base_url
        .as_ref()
        .is_some_and(|url| crate::html::http_host(url).is_none())
    {
        return Err(crate::SiteError::Usage("base-url 주소 오류".into()));
    }
    let root = fs::canonicalize(&options.root)
        .map_err(|e| error(".", 1, format!("저장소 읽기 실패: {}", e.kind())))?;
    let mut reader = Reader::new(root.clone());
    let mut warnings = Vec::new();
    let (c, j) = config::load(&mut reader, options.config.clone())?;
    let lg_codes = config::LgCodes::load(&mut reader, &c)?;
    let breadth = breadth::load(&mut reader, &c, &lg_codes, &mut warnings)?;
    let g = graph::load(&mut reader, &c, &j, &mut warnings)?;
    let lean = lean::load(&mut reader, &c, &g, &mut warnings)?;
    let cases = cases::load(&mut reader, &c, &g, &j, &mut warnings)?;
    let bridge = bridge::load(&mut reader, &c)?;
    let out = options.out.clone().unwrap_or_else(|| root.join(&c.out_dir));
    let inputs = reader.inputs.values().collect::<Vec<_>>();
    let input_bytes = serde_json::to_vec(&inputs)
        .map_err(|e| error("data/build.json", 1, format!("입력 해시 오류: {e}")))?;
    let input_hash = hash(&input_bytes);
    let site = Site {
        c: &c,
        j: &j,
        g: &g,
        lean: &lean,
        cases: &cases,
        breadth: &breadth,
        bridge: bridge.as_ref(),
        base: options.base_url.as_deref(),
    };
    let mut outputs = site.generate();
    for dir in ["law", "a", "case"] {
        old_files(&out.join(dir), &out, &outputs, &mut warnings)?;
    }
    warnings.sort();
    warnings.dedup();
    let hashes = outputs
        .iter()
        .map(|(path, bytes)| json!({"path":path,"sha256":hash(bytes)}))
        .collect::<Vec<_>>();
    let build = json!({"schema":"law-atlas.site.build.v1","generator":{"name":"sitegen","version":env!("CARGO_PKG_VERSION")},"input_sha256":input_hash,"inputs":inputs,"counts":site.counts(),"review_crosscheck":lean.crosscheck,"warnings":warnings,"outputs":hashes});
    put_json(&mut outputs, "data/build.json", &build);
    if options.check {
        let mut mismatches = Vec::new();
        for (path, bytes) in &outputs {
            match fs::read(out.join(path)) {
                Ok(old) if old == *bytes => {}
                Ok(_) => mismatches.push(format!("다른 파일: {path}")),
                Err(e) if e.kind() == std::io::ErrorKind::NotFound => {
                    mismatches.push(format!("없는 파일: {path}"))
                }
                Err(e) => mismatches.push(format!("읽기 실패: {path} ({})", e.kind())),
            }
        }
        if !mismatches.is_empty() {
            return Err(error("출력", 1, mismatches.join("\n")));
        }
    } else {
        for (path, bytes) in &outputs {
            write_atomic(&out, path, bytes)?;
        }
    }
    println!(
        "{} 파일 {}개 · 경고 {}건 · 입력 {}",
        if options.check { "확인" } else { "생성" },
        outputs.len(),
        warnings.len(),
        &input_hash[..12]
    );
    Ok(())
}
