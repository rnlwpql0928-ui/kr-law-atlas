use lawfetch::{
    DEFAULT_ENDPOINT, Result,
    runner::{
        Config, FileHttp, FilesConfig, Http, InputError, RealClock, Stats, fetch, files, verify,
    },
};
use std::{collections::BTreeMap, path::PathBuf, time::Instant};

enum Command {
    Fetch(Config),
    Files(FilesConfig),
    Verify(PathBuf),
}

fn parse() -> Result<Command> {
    let mut args = std::env::args().skip(1);
    let command = args.next().ok_or("expected fetch, files or verify")?;
    let mut options = BTreeMap::new();
    while let Some(key) = args.next() {
        if !key.starts_with("--") {
            return Err(format!("unexpected argument: {key}").into());
        }
        let value = args
            .next()
            .ok_or_else(|| format!("missing value for {key}"))?;
        if options.insert(key.clone(), value).is_some() {
            return Err(format!("duplicate {key}").into());
        }
    }
    let result = match command.as_str() {
        "fetch" => Command::Fetch(Config {
            law_id: options.remove("--law-id").ok_or("missing --law-id")?,
            out: options.remove("--out").ok_or("missing --out")?.into(),
            endpoint: options
                .remove("--endpoint")
                .unwrap_or_else(|| DEFAULT_ENDPOINT.into()),
            delay_ms: options
                .remove("--delay-ms")
                .map(|s| s.parse())
                .transpose()?
                .unwrap_or(1000),
            timeout_s: options
                .remove("--timeout-s")
                .map(|s| s.parse())
                .transpose()?
                .unwrap_or(30),
            max_calls: options
                .remove("--max-calls")
                .map(|s| s.parse())
                .transpose()?,
        }),
        "files" => Command::Files(FilesConfig {
            dir: options.remove("--dir").ok_or("missing --dir")?.into(),
            delay_ms: options
                .remove("--delay-ms")
                .map(|s| s.parse())
                .transpose()?
                .unwrap_or(1000),
            timeout_s: options
                .remove("--timeout-s")
                .map(|s| s.parse())
                .transpose()?
                .unwrap_or(60),
            max_bytes: options
                .remove("--max-bytes")
                .map(|s| s.parse())
                .transpose()?
                .unwrap_or(52428800),
            allow_origin: options.remove("--allow-origin"),
        }),
        "verify" => Command::Verify(options.remove("--dir").ok_or("missing --dir")?.into()),
        _ => return Err(format!("unknown command: {command}").into()),
    };
    if let Some(key) = options.keys().next() {
        return Err(format!("unknown option: {key}").into());
    }
    Ok(result)
}

fn run(command: Command) -> Result<bool> {
    match command {
        Command::Fetch(config) => {
            let start = Instant::now();
            let mut stats = Stats::default();
            let result = Http::new(config.timeout_s).and_then(|mut http| {
                fetch(&config, &mut http, &mut RealClock::default(), &mut stats)
            });
            println!(
                "fetched={} skipped={} missing={} calls={} elapsed_s={} complete={}",
                stats.fetched,
                stats.skipped,
                stats.missing,
                stats.calls,
                start.elapsed().as_secs(),
                stats.complete
            );
            result?;
            Ok(true)
        }
        Command::Files(config) => {
            let stats = files(
                &config,
                &mut FileHttp::new(config.timeout_s),
                &mut RealClock::default(),
            )?;
            if stats.ok == 0 && stats.failed == 0 {
                println!("받을 것 없음");
            }
            println!(
                "files ok={} failed={} skipped={}",
                stats.ok, stats.failed, stats.skipped
            );
            Ok(stats.failed == 0)
        }
        Command::Verify(dir) => {
            let (count, differences) = verify(&dir)?;
            if differences.is_empty() {
                println!("verified={count}");
                Ok(true)
            } else {
                for line in differences {
                    println!("{line}");
                }
                Ok(false)
            }
        }
    }
}

fn main() -> std::process::ExitCode {
    let command = match parse() {
        Ok(command) => command,
        Err(e) => {
            eprintln!("lawfetch: {e}");
            return if std::env::args().nth(1).as_deref() == Some("files") {
                std::process::ExitCode::from(2)
            } else {
                std::process::ExitCode::FAILURE
            };
        }
    };
    match run(command) {
        Ok(true) => std::process::ExitCode::SUCCESS,
        Ok(false) => std::process::ExitCode::FAILURE,
        Err(e) => {
            eprintln!("lawfetch: {e}");
            if e.downcast_ref::<InputError>().is_some() {
                std::process::ExitCode::from(2)
            } else {
                std::process::ExitCode::FAILURE
            }
        }
    }
}
