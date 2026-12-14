use lawgen::{
    Result, check, collect, compare, digits, graph, kind_code, krlaw, lean, machine, norms,
    ordinance, ordinance_atlas, parse, results,
};
use std::{collections::BTreeMap, path::Path, process::ExitCode};

fn run() -> Result<i32> {
    let mut raw = std::env::args().skip(1);
    let command = raw.next().ok_or(
        "expected parse, compare-mcp, list, fetch-web, fetch-hier, verify, graph, check, machine, lean, results, compare-krlaw, norms, ord-list, fetch-ord, ord-deleg, ord-parse or ord-parse-all",
    )?;
    if command == "norms" {
        return norms::cli(raw);
    }
    let (required, optional): (&[&str], &[&str]) = match command.as_str() {
        "parse" => (&["--html", "--kind", "--mst", "--ef-yd", "--out"], &[]),
        "compare-mcp" => (
            &[
                "--html",
                "--kind",
                "--mst",
                "--ef-yd",
                "--mcp-dir",
                "--graph",
                "--out",
            ],
            &[],
        ),
        "list" => (&["--out"], &["--queries", "--delay-ms"]),
        "fetch-web" => (
            &["--list", "--out"],
            &["--delay-ms", "--timeout-s", "--max"],
        ),
        "fetch-hier" => (&["--list", "--out"], &["--delay-ms"]),
        "verify" => (&["--dir"], &[]),
        "graph" => (&["--corpus", "--list", "--out"], &[]),
        "check" => (&["--graph", "--out"], &[]),
        "lean" => (
            &["--graph", "--check", "--out"],
            &["--laws", "--chunk-arts", "--chunk-refs", "--machine"],
        ),
        "machine" => (
            &["--graph", "--corpus", "--as-of", "--out"],
            &["--list", "--old-names"],
        ),
        "results" => (
            &["--check", "--machine", "--graph", "--out"],
            &["--explorer", "--fetch-log", "--generated-at"],
        ),
        "compare-krlaw" => (&["--items", "--results", "--graph", "--out"], &[]),
        "ord-list" => (&["--region", "--out"], &["--delay-ms"]),
        "fetch-ord" => (&["--list", "--out"], &["--delay-ms"]),
        "ord-deleg" => (&["--law", "--region", "--out"], &["--delay-ms"]),
        "ord-parse" => (&["--json", "--out"], &["--laws"]),
        "ord-parse-all" => (&["--dir", "--out"], &["--laws"]),
        "ord-atlas" => (
            &["--ordin-dir", "--lg-codes", "--graph", "--as-of", "--out"],
            &["--old-names", "--lean"],
        ),
        _ => return Err(format!("unknown command: {command}").into()),
    };
    let mut args = BTreeMap::new();
    while let Some(key) = raw.next() {
        if !required.contains(&key.as_str()) && !optional.contains(&key.as_str()) {
            return Err(format!("unknown option: {key}").into());
        }
        let value = raw
            .next()
            .filter(|v| !v.is_empty() && !v.starts_with("--"))
            .ok_or_else(|| format!("missing value for {key}"))?;
        if args.insert(key.clone(), value).is_some() {
            return Err(format!("duplicate option: {key}").into());
        }
    }
    for key in required {
        if !args.contains_key(*key) {
            return Err(format!("missing {key}").into());
        }
    }
    let get = |key: &str| -> Result<&str> {
        args.get(key)
            .map(String::as_str)
            .ok_or_else(|| format!("missing {key}").into())
    };
    if let Some(s) = args.get("--delay-ms")
        && s.parse::<u64>()? < 1000
    {
        return Err("--delay-ms must be at least 1000".into());
    }
    for key in ["--timeout-s", "--max", "--chunk-arts", "--chunk-refs"] {
        if let Some(s) = args.get(key)
            && s.parse::<u64>()? == 0
        {
            return Err(format!("{key} must be positive").into());
        }
    }
    if command == "graph" {
        graph::run(
            Path::new(get("--corpus")?),
            Path::new(get("--list")?),
            Path::new(get("--out")?),
        )?;
        Ok(0)
    } else if command == "check" {
        check::run(Path::new(get("--graph")?), Path::new(get("--out")?))?;
        Ok(0)
    } else if command == "lean" {
        lean::run(
            Path::new(get("--graph")?),
            Path::new(get("--check")?),
            Path::new(get("--out")?),
            args.get("--laws").map(String::as_str),
            args.get("--chunk-arts").map_or(Ok(400), |v| v.parse())?,
            args.get("--chunk-refs").map_or(Ok(1500), |v| v.parse())?,
            args.get("--machine").map(Path::new),
        )?;
        Ok(0)
    } else if command == "machine" {
        machine::run(&machine::Args {
            graph: Path::new(get("--graph")?),
            corpus: Path::new(get("--corpus")?),
            list: args.get("--list").map(Path::new),
            old_names: args.get("--old-names").map(Path::new),
            as_of: get("--as-of")?,
            out: Path::new(get("--out")?),
        })?;
        Ok(0)
    } else if command == "results" {
        results::run(&results::Args {
            check: Path::new(get("--check")?),
            machine: Path::new(get("--machine")?),
            graph: Path::new(get("--graph")?),
            out: Path::new(get("--out")?),
            explorer: args.get("--explorer").map(Path::new),
            fetch_log: args.get("--fetch-log").map(Path::new),
            generated_at: args.get("--generated-at").map(String::as_str),
        })?;
        Ok(0)
    } else if command == "compare-krlaw" {
        krlaw::run(&krlaw::Args {
            items: Path::new(get("--items")?),
            results: Path::new(get("--results")?),
            graph: Path::new(get("--graph")?),
            out: Path::new(get("--out")?),
        })?;
        Ok(0)
    } else if matches!(command.as_str(), "parse" | "compare-mcp") {
        let html = Path::new(get("--html")?);
        let kind = get("--kind")?;
        let mst = get("--mst")?;
        let ef = get("--ef-yd")?;
        let out = Path::new(get("--out")?);
        kind_code(kind)?;
        if !digits(mst) || !digits(ef) || ef.len() != 8 {
            return Err("invalid mst or ef-yd".into());
        }
        if command == "parse" {
            parse::parse_file(html, kind, mst, ef)?.write(out)?;
        } else {
            compare::run(
                html,
                kind,
                mst,
                ef,
                Path::new(get("--mcp-dir")?),
                Path::new(get("--graph")?),
                out,
            )?;
        }
        Ok(0)
    } else if command == "ord-atlas" {
        let summary = ordinance_atlas::run(&ordinance_atlas::Args {
            ordin_dir: Path::new(get("--ordin-dir")?),
            lg_codes: Path::new(get("--lg-codes")?),
            graph: Path::new(get("--graph")?),
            old_names: args.get("--old-names").map(Path::new),
            as_of: get("--as-of")?,
            out: Path::new(get("--out")?),
            lean: args.get("--lean").map(Path::new),
        })?;
        println!("{}", serde_json::to_string_pretty(&summary)?);
        Ok(0)
    } else if command.starts_with("ord-") || command == "fetch-ord" {
        ordinance::run(&command, &args)
    } else {
        collect::run(&command, &args)
    }
}

fn main() -> ExitCode {
    match run() {
        Ok(code) => ExitCode::from(u8::try_from(code).unwrap_or(1)),
        Err(err) => {
            eprintln!("lawgen: {err}");
            ExitCode::FAILURE
        }
    }
}
