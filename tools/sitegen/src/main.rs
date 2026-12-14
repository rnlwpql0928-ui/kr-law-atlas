use sitegen::{Options, SiteError};
use std::{path::PathBuf, process::ExitCode};
fn parse() -> Result<Options, SiteError> {
    let usage = || {
        SiteError::Usage("사용법: sitegen build|check --root <폴더> [--config <파일>] [--out <폴더>] [--base-url <주소>]".into())
    };
    let mut args = std::env::args().skip(1);
    let check = match args.next().as_deref() {
        Some("build") => false,
        Some("check") => true,
        _ => return Err(usage()),
    };
    let (mut root, mut config, mut out, mut base_url) = (None, None, None, None);
    while let Some(flag) = args.next() {
        let value = args
            .next()
            .filter(|s| !s.starts_with("--") && !s.is_empty())
            .ok_or_else(usage)?;
        match flag.as_str() {
            "--root" if root.is_none() => root = Some(PathBuf::from(value)),
            "--config" if config.is_none() => config = Some(PathBuf::from(value)),
            "--out" if out.is_none() => out = Some(PathBuf::from(value)),
            "--base-url" if base_url.is_none() && sitegen::html::http_host(&value).is_some() => {
                base_url = Some(value.trim_end_matches('/').to_owned())
            }
            _ => return Err(usage()),
        }
    }
    Ok(Options {
        root: root.ok_or_else(usage)?,
        config: config.unwrap_or_else(|| "tools/sitegen/config/sitegen.json".into()),
        out,
        base_url,
        check,
    })
}
fn main() -> ExitCode {
    match parse().and_then(|o| sitegen::run(&o)) {
        Ok(()) => ExitCode::SUCCESS,
        Err(e) => {
            eprintln!("{e}");
            ExitCode::from(if matches!(e, SiteError::Usage(_)) {
                2
            } else {
                1
            })
        }
    }
}
