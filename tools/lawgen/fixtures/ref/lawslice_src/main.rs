use lawslice::{
    build_inputs, compare, compare_directory, crosscheck, graph_json, law_outputs,
    validate_snapshot_folder, ArticleNo, BuildMode, Graph, Input, LawInput, SnapshotFile,
    SnapshotInput, Tier,
};
use std::{
    collections::{BTreeMap, BTreeSet},
    env, fmt, fs,
    io::{self, Write},
    path::{Path, PathBuf},
    process::ExitCode,
};

#[derive(Debug)]
enum CliError {
    Arguments(String),
    Io { path: PathBuf, source: io::Error },
    Domain(lawslice::Error),
}
impl fmt::Display for CliError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::Arguments(s) => f.write_str(s),
            Self::Io { path, source } => write!(f, "{}: {source}", path.display()),
            Self::Domain(e) => write!(f, "{e}"),
        }
    }
}
impl From<lawslice::Error> for CliError {
    fn from(e: lawslice::Error) -> Self {
        Self::Domain(e)
    }
}
impl From<serde_json::Error> for CliError {
    fn from(e: serde_json::Error) -> Self {
        Self::Domain(e.into())
    }
}
fn arg_err(s: impl Into<String>) -> CliError {
    CliError::Arguments(s.into())
}
fn io_err(path: &Path, source: io::Error) -> CliError {
    CliError::Io {
        path: path.to_owned(),
        source,
    }
}
enum Destination {
    Slice {
        article: ArticleNo,
        out: PathBuf,
    },
    All {
        out_dir: PathBuf,
        bundle: Option<PathBuf>,
    },
}
enum Command {
    Build {
        law: PathBuf,
        decree: PathBuf,
        rule: PathBuf,
        destination: Destination,
    },
    Compare {
        graph: PathBuf,
        three_tier: PathBuf,
        hierarchy: PathBuf,
    },
    CompareDirectory {
        graph: PathBuf,
        three_tier_dir: PathBuf,
        report: Option<PathBuf>,
    },
    Crosscheck {
        a: PathBuf,
        b: PathBuf,
        report: Option<PathBuf>,
    },
}
fn arguments(mut args: impl Iterator<Item = String>) -> Result<Command, CliError> {
    let cmd = args
        .next()
        .ok_or_else(|| arg_err("usage: lawslice build|compare|crosscheck [options]"))?;
    let allowed: &[&str] = match cmd.as_str() {
        "build" => &[
            "--law",
            "--decree",
            "--rule",
            "--article",
            "--out",
            "--all",
            "--out-dir",
            "--bundle",
        ],
        "compare" => &[
            "--graph",
            "--three-tier",
            "--hierarchy",
            "--three-tier-dir",
            "--report",
        ],
        "crosscheck" => &["--a", "--b", "--report"],
        _ => return Err(arg_err(format!("unknown command: {cmd}"))),
    };
    let mut values = BTreeMap::new();
    while let Some(key) = args.next() {
        if !allowed.contains(&key.as_str()) {
            return Err(arg_err(format!("unknown option: {key}")));
        }
        let val = if key == "--all" {
            String::new()
        } else {
            args.next()
                .filter(|s| !s.starts_with("--") && !s.is_empty())
                .ok_or_else(|| arg_err(format!("missing value for {key}")))?
        };
        if values.insert(key.clone(), val).is_some() {
            return Err(arg_err(format!("duplicate option: {key}")));
        }
    }
    let get = |k: &str| {
        values
            .get(k)
            .cloned()
            .ok_or_else(|| arg_err(format!("missing option: {k}")))
    };
    let opt = |k: &str| values.get(k).map(PathBuf::from);
    let has = |k: &str| values.contains_key(k);
    match cmd.as_str() {
        "build" => {
            if has("--article") == has("--all") {
                return Err(arg_err("choose exactly one of --article or --all"));
            }
            let destination = if has("--all") {
                if has("--out") {
                    return Err(arg_err("--all uses --out-dir and optional --bundle"));
                }
                Destination::All {
                    out_dir: get("--out-dir")?.into(),
                    bundle: opt("--bundle"),
                }
            } else {
                if has("--out-dir") || has("--bundle") {
                    return Err(arg_err("--article uses --out"));
                }
                Destination::Slice {
                    article: get("--article")?.parse()?,
                    out: get("--out")?.into(),
                }
            };
            Ok(Command::Build {
                law: get("--law")?.into(),
                decree: get("--decree")?.into(),
                rule: get("--rule")?.into(),
                destination,
            })
        }
        "compare" if has("--three-tier-dir") => {
            if has("--three-tier") || has("--hierarchy") {
                return Err(arg_err(
                    "--three-tier-dir cannot be combined with --three-tier or --hierarchy",
                ));
            }
            Ok(Command::CompareDirectory {
                graph: get("--graph")?.into(),
                three_tier_dir: get("--three-tier-dir")?.into(),
                report: opt("--report"),
            })
        }
        "compare" => {
            if has("--report") {
                return Err(arg_err("--report requires --three-tier-dir"));
            }
            Ok(Command::Compare {
                graph: get("--graph")?.into(),
                three_tier: get("--three-tier")?.into(),
                hierarchy: get("--hierarchy")?.into(),
            })
        }
        "crosscheck" => Ok(Command::Crosscheck {
            a: get("--a")?.into(),
            b: get("--b")?.into(),
            report: opt("--report"),
        }),
        _ => Err(arg_err("unknown command")),
    }
}
fn read(path: &Path) -> Result<String, CliError> {
    fs::read_to_string(path).map_err(|e| io_err(path, e))
}
fn filename(path: &Path) -> Result<&str, CliError> {
    path.file_name()
        .and_then(|s| s.to_str())
        .ok_or_else(|| arg_err(format!("invalid filename: {}", path.display())))
}
fn json_paths(dir: &Path, allow_missing: bool) -> Result<Option<Vec<PathBuf>>, CliError> {
    let entries = match fs::read_dir(dir) {
        Ok(entries) => entries,
        Err(e) if allow_missing && e.kind() == io::ErrorKind::NotFound => return Ok(None),
        Err(e) => return Err(io_err(dir, e)),
    };
    let mut paths = Vec::new();
    for entry in entries {
        let entry = entry.map_err(|e| io_err(dir, e))?;
        let path = entry.path();
        if path.extension().is_some_and(|s| s == "json")
            && entry.file_type().map_err(|e| io_err(&path, e))?.is_file()
        {
            paths.push(path);
        }
    }
    paths.sort();
    Ok(Some(paths))
}
enum ReadInput {
    Markdown {
        tier: Tier,
        file: String,
        text: String,
    },
    Snapshot(SnapshotInput),
}
impl ReadInput {
    fn as_input(&self) -> LawInput<'_> {
        match self {
            Self::Markdown { tier, file, text } => LawInput::Markdown(Input {
                tier: *tier,
                file,
                text,
            }),
            Self::Snapshot(input) => LawInput::Snapshot(input),
        }
    }
}
fn read_input(path: &Path, tier: Tier) -> Result<ReadInput, CliError> {
    let meta = fs::metadata(path).map_err(|e| io_err(path, e))?;
    if meta.is_dir() {
        let law_info = read(&path.join("law_info.json"))?;
        let folder = fs::canonicalize(path).map_err(|e| io_err(path, e))?;
        let folder_effective =
            validate_snapshot_folder(&law_info, filename(parent(&folder))?, filename(&folder)?)?;
        let article_paths = json_paths(&path.join("articles"), true)?;
        let articles_missing = article_paths.is_none();
        let articles = article_paths
            .unwrap_or_default()
            .into_iter()
            .map(|p| {
                Ok(SnapshotFile {
                    file: format!("articles/{}", filename(&p)?),
                    text: fs::read_to_string(&p).map_err(|e| e.to_string()),
                })
            })
            .collect::<Result<Vec<_>, CliError>>()?;
        Ok(ReadInput::Snapshot(SnapshotInput {
            tier,
            law_info,
            articles,
            folder_effective: Some(folder_effective),
            articles_missing,
        }))
    } else if meta.is_file() && path.extension().is_some_and(|s| s == "md") {
        Ok(ReadInput::Markdown {
            tier,
            file: filename(path)?.to_owned(),
            text: read(path)?,
        })
    } else {
        Err(arg_err(format!(
            "expected Markdown file or snapshot directory: {}",
            path.display()
        )))
    }
}
fn parent(path: &Path) -> &Path {
    path.parent()
        .filter(|p| !p.as_os_str().is_empty())
        .unwrap_or_else(|| Path::new("."))
}
fn normalized_output_path(path: &Path) -> Result<PathBuf, CliError> {
    use std::path::Component;
    let absolute = std::path::absolute(path).map_err(|e| io_err(path, e))?;
    let mut ancestor = absolute.as_path();
    let mut missing = Vec::new();
    let mut resolved = loop {
        match fs::canonicalize(ancestor) {
            Ok(resolved) => break resolved,
            Err(e) if e.kind() == io::ErrorKind::NotFound => {
                // An existing but dangling link is not a missing path component:
                // its destination could become available when outputs are created.
                match fs::symlink_metadata(ancestor) {
                    Ok(_) => return Err(io_err(ancestor, e)),
                    Err(meta) if meta.kind() == io::ErrorKind::NotFound => {}
                    Err(meta) => return Err(io_err(ancestor, meta)),
                }
                let component = ancestor
                    .components()
                    .next_back()
                    .ok_or_else(|| arg_err("missing output ancestor"))?;
                let next = ancestor.parent().ok_or_else(|| io_err(ancestor, e))?;
                missing.push(component.as_os_str().to_owned());
                ancestor = next;
            }
            Err(e) => return Err(io_err(ancestor, e)),
        }
    };
    for component in missing.iter().rev() {
        resolved.push(component);
    }
    let mut normalized = PathBuf::new();
    for component in resolved.components() {
        match component {
            Component::CurDir => {}
            Component::ParentDir => {
                normalized.pop();
            }
            _ => normalized.push(component.as_os_str()),
        }
    }
    #[cfg(windows)]
    let normalized = {
        let lower = normalized.to_string_lossy().to_lowercase();
        // Windows absolute paths can have either ordinary or verbatim prefixes.
        let ordinary = if let Some(rest) = lower.strip_prefix(r"\\?\unc\") {
            format!(r"\\{rest}")
        } else if let Some(rest) = lower
            .strip_prefix(r"\\?\")
            .filter(|rest| rest.as_bytes().get(1) == Some(&b':'))
        {
            rest.to_owned()
        } else {
            lower
        };
        PathBuf::from(ordinary)
    };
    Ok(normalized)
}
fn output_guard(out: &Path, inputs: &[&Path]) -> Result<(), CliError> {
    // Resolve an existing ancestor even when the output directory has yet to
    // be created. Never create or overwrite files within an input snapshot.
    let mut existing = out;
    while !existing.exists() {
        let p = parent(existing);
        if p == existing {
            break;
        }
        existing = p;
    }
    let existing_path = fs::canonicalize(existing).map_err(|e| io_err(existing, e))?;
    let output_path = if out.exists() {
        Some(fs::canonicalize(out).map_err(|e| io_err(out, e))?)
    } else {
        None
    };
    for input in inputs {
        let input_path = fs::canonicalize(input).map_err(|e| io_err(input, e))?;
        if (input.is_dir() && existing_path.starts_with(&input_path))
            || output_path.as_ref() == Some(&input_path)
        {
            return Err(arg_err("output must not overwrite an input"));
        }
    }
    Ok(())
}
fn atomic_write(out: &Path, content: &str, inputs: &[&Path]) -> Result<(), CliError> {
    output_guard(out, inputs)?;
    let temp = out.with_file_name(format!(".{}.tmp", filename(out)?));
    let mut f = fs::OpenOptions::new()
        .write(true)
        .create_new(true)
        .open(&temp)
        .map_err(|e| io_err(&temp, e))?;
    let result = f
        .write_all(content.as_bytes())
        .map_err(|e| io_err(&temp, e));
    drop(f);
    let result = result.and_then(|()| fs::rename(&temp, out).map_err(|e| io_err(out, e)));
    if result.is_err() {
        let _ = fs::remove_file(&temp);
    }
    result
}
fn mkdir(path: &Path, inputs: &[&Path]) -> Result<(), CliError> {
    output_guard(path, inputs)?;
    fs::create_dir_all(path).map_err(|e| io_err(path, e))
}
fn read_graph(path: &Path) -> Result<Graph, CliError> {
    Ok(serde_json::from_str(
        read(path)?.trim_start_matches('\u{feff}'),
    )?)
}
fn report_write(report: Option<&Path>, contents: &str, inputs: &[&Path]) -> Result<(), CliError> {
    if let Some(path) = report {
        mkdir(parent(path), inputs)?;
        atomic_write(path, contents, inputs)?;
    }
    Ok(())
}
fn run(cmd: Command) -> Result<(), CliError> {
    match cmd {
        Command::Build {
            law,
            decree,
            rule,
            destination,
        } => {
            let paths = [law.as_path(), decree.as_path(), rule.as_path()];
            let inputs = [
                read_input(&law, Tier::Act)?,
                read_input(&decree, Tier::Decree)?,
                read_input(&rule, Tier::Rule)?,
            ];
            let mode = match &destination {
                Destination::Slice { article, .. } => BuildMode::Article(*article),
                Destination::All { .. } => BuildMode::All,
            };
            let output = build_inputs(inputs.each_ref().map(ReadInput::as_input), mode)?;
            let graph = &output.graph;
            let destination = match destination {
                Destination::Slice { out, .. } => {
                    atomic_write(&out, &graph_json(graph)?, &paths)?;
                    out
                }
                Destination::All { out_dir, bundle } => {
                    let shards = law_outputs(&output)?;
                    let physical_out = normalized_output_path(&out_dir)?;
                    let physical_bundle = if let Some(path) = &bundle {
                        output_guard(path, &paths)?;
                        let physical = normalized_output_path(path)?;
                        if physical.starts_with(&physical_out) {
                            return Err(arg_err("--bundle must be outside --out-dir"));
                        }
                        Some(physical)
                    } else {
                        None
                    };
                    // A shard may itself be redirected by an existing directory link.
                    // Check every destination before creating or writing any output.
                    let mut directories = BTreeSet::new();
                    let mut files = BTreeSet::new();
                    for shard in &shards {
                        let dir = out_dir.join(&shard.relative_dir);
                        let physical = normalized_output_path(&dir)?;
                        if physical_bundle
                            .as_ref()
                            .is_some_and(|b| b.starts_with(&physical))
                        {
                            return Err(arg_err("--bundle must be outside law output directories"));
                        }
                        if !directories.insert(physical) {
                            return Err(arg_err(format!(
                                "duplicate law output directory: {}",
                                dir.display()
                            )));
                        }
                        for (name, _) in &shard.files {
                            let file = dir.join(name);
                            let physical = normalized_output_path(&file)?;
                            if physical_bundle.as_ref() == Some(&physical) {
                                return Err(arg_err("--bundle overlaps a law output file"));
                            }
                            if !files.insert(physical) {
                                return Err(arg_err(format!(
                                    "duplicate law output file: {}",
                                    file.display()
                                )));
                            }
                        }
                    }
                    mkdir(&out_dir, &paths)?;
                    for shard in shards {
                        let dir = out_dir.join(shard.relative_dir);
                        mkdir(&dir, &paths)?;
                        for (name, contents) in shard.files {
                            atomic_write(&dir.join(name), &contents, &paths)?;
                        }
                    }
                    if let Some(path) = bundle {
                        atomic_write(&path, &graph_json(graph)?, &paths)?;
                    }
                    out_dir
                }
            };
            println!(
                "built {}: {} nodes, {} edges, {} unresolved mentions",
                destination.display(),
                graph.nodes.len(),
                graph.edges.len(),
                graph.unresolved_mentions.len()
            );
        }
        Command::Compare {
            graph,
            three_tier,
            hierarchy,
        } => {
            let graph = read_graph(&graph)?;
            print!(
                "{}",
                compare(&graph, &read(&three_tier)?, &read(&hierarchy)?)?
            );
        }
        Command::CompareDirectory {
            graph,
            three_tier_dir,
            report,
        } => {
            let files = json_paths(&three_tier_dir, false)?
                .ok_or_else(|| arg_err("missing three-tier directory"))?
                .into_iter()
                .map(|p| Ok((filename(&p)?.to_owned(), read(&p)?)))
                .collect::<Result<Vec<_>, CliError>>()?;
            let result = compare_directory(&read_graph(&graph)?, &files)?;
            report_write(report.as_deref(), &result.csv, &[&graph, &three_tier_dir])?;
            print!("{}", result.summary);
        }
        Command::Crosscheck { a, b, report } => {
            let result = crosscheck(&read_graph(&a)?, &read_graph(&b)?)?;
            report_write(report.as_deref(), &result.csv, &[&a, &b])?;
            print!("{}", result.summary);
        }
    }
    Ok(())
}
fn fail(e: CliError, code: u8) -> ExitCode {
    eprintln!("{}", e.to_string().replace(['\r', '\n'], " "));
    ExitCode::from(code)
}
fn main() -> ExitCode {
    match arguments(env::args().skip(1)) {
        Ok(cmd) => {
            let error_code = if matches!(&cmd, Command::Crosscheck { .. }) {
                1
            } else {
                2
            };
            match run(cmd) {
                Ok(()) => ExitCode::SUCCESS,
                Err(e) => fail(e, error_code),
            }
        }
        Err(e) => fail(e, 2),
    }
}
