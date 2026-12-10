use lawgate::model::{ArticleCopy, Contract, Graph, Manifest, SourceKey, parse_json};
use lawgate::{InputResult, Report, bind, fields, numbers, progress, spans_cmp};
use std::collections::BTreeMap;
use std::fs::{self, OpenOptions};
use std::io::{self, Write};
use std::path::{Component, Path, PathBuf};
use std::process::ExitCode;
use std::rc::Rc;

fn read_text(path: &Path) -> InputResult<String> {
    fs::read_to_string(path).map_err(|e| format!("{}: {e}", path.display()))
}

fn optional_text(path: &Path) -> InputResult<Option<String>> {
    match fs::read_to_string(path) {
        Ok(s) => Ok(Some(s)),
        Err(e) if e.kind() == io::ErrorKind::NotFound => Ok(None),
        Err(e) => Err(format!("{}: {e}", path.display())),
    }
}

fn entries(path: &Path) -> InputResult<Vec<PathBuf>> {
    let mut paths = Vec::new();
    for entry in fs::read_dir(path).map_err(|e| format!("{}: {e}", path.display()))? {
        paths.push(
            entry
                .map_err(|e| format!("{}: {e}", path.display()))?
                .path(),
        );
    }
    paths.sort();
    Ok(paths)
}

fn contracts(path: &Path) -> InputResult<Vec<Contract>> {
    let mut out = Vec::new();
    for file in entries(path)? {
        if file
            .file_name()
            .and_then(|n| n.to_str())
            .is_some_and(|n| n.ends_with(".sources.json"))
        {
            let c = Contract::parse(&read_text(&file)?)
                .map_err(|e| format!("{}: {e}", file.display()))?;
            out.push(c);
        }
    }
    Ok(out)
}

fn lean_text(root: &Path, contract: &Contract) -> InputResult<String> {
    let path = Path::new(&contract.lean_file);
    if path.as_os_str().is_empty()
        || path
            .components()
            .any(|c| !matches!(c, Component::Normal(_)))
    {
        return Err(format!(
            "invalid relative lean_file: {}",
            contract.lean_file
        ));
    }
    read_text(&root.join(path))
}

fn version_dirs(root: &Path, marker: &str) -> InputResult<Vec<PathBuf>> {
    let mut versions = Vec::new();
    if root.join(marker).is_file() {
        versions.push(root.to_owned());
    } else {
        for law in entries(root)? {
            if !law.is_dir() {
                continue;
            }
            for version in entries(&law)? {
                if version.is_dir() && version.join(marker).is_file() {
                    versions.push(version);
                } else if marker == "nodes.jsonl"
                    && version.is_dir()
                    && version.join("meta.json").is_file()
                {
                    return Err(format!("{}: missing nodes.jsonl", version.display()));
                }
            }
        }
    }
    if versions.is_empty() {
        return Err(format!("{}: no {marker} found", root.display()));
    }
    Ok(versions)
}

fn graph(path: &Path) -> InputResult<Graph> {
    if path.is_dir() {
        let mut graph = Graph::default();
        for dir in version_dirs(path, "nodes.jsonl")? {
            let file = dir.join("nodes.jsonl");
            graph
                .add_jsonl(&read_text(&file)?)
                .map_err(|e| format!("{}: {e}", file.display()))?;
        }
        Ok(graph)
    } else {
        Graph::from_slice(&read_text(path)?).map_err(|e| format!("{}: {e}", path.display()))
    }
}

fn load_copy(
    store: &Path,
    key: &SourceKey,
    manifests: &mut BTreeMap<String, Option<Rc<Manifest>>>,
) -> InputResult<ArticleCopy> {
    let version = key.version_path();
    let dir = store.join(&version);
    let file = dir.join(key.article_path());
    let bytes = fs::read(&file).map_err(|e| format!("{}: {e}", file.display()))?;
    let manifest_path = dir.join("manifest.json");
    let manifest = if let Some(cached) = manifests.get(&version) {
        cached.clone()
    } else {
        let parsed = optional_text(&manifest_path)?
            .map(|s| {
                parse_json::<Manifest>(&s)
                    .map(Rc::new)
                    .map_err(|e| format!("{}: {e}", manifest_path.display()))
            })
            .transpose()?;
        manifests.insert(version, parsed.clone());
        parsed
    };
    Ok(ArticleCopy { bytes, manifest })
}

fn load_progress(root: &Path) -> InputResult<(Vec<progress::Law>, Graph)> {
    let mut laws = Vec::new();
    let mut graph = Graph::default();
    for dir in version_dirs(root, "meta.json")? {
        let folder = dir
            .file_name()
            .and_then(|s| s.to_str())
            .ok_or("missing version folder name")?;
        let (mst, effective) = folder.split_once('_').ok_or("expected mst_ef_yd folder")?;
        let law_id = dir
            .parent()
            .and_then(Path::file_name)
            .and_then(|s| s.to_str())
            .ok_or("missing law ID folder")?;
        let key = SourceKey {
            law_id: law_id.into(),
            mst: mst.into(),
            ef_yd: effective.into(),
            article: "1".into(),
        };
        key.validate()?;
        let meta_file = dir.join("meta.json");
        let meta: serde_json::Value = parse_json(&read_text(&meta_file)?)
            .map_err(|e| format!("{}: {e}", meta_file.display()))?;
        if !meta.is_object() {
            return Err(format!("{}: meta must be an object", meta_file.display()));
        }
        for (field, expected) in [
            ("law_id", law_id),
            ("mst", mst),
            ("ef_yd", effective),
            ("effective", effective),
        ] {
            if let Some(value) = meta.get(field) {
                let actual = match value {
                    serde_json::Value::String(s) => s.clone(),
                    serde_json::Value::Number(n) => n.to_string(),
                    _ => return Err(format!("{}: invalid {field}", meta_file.display())),
                };
                if actual != expected {
                    return Err(format!(
                        "{}: {field}={actual} differs from folder {expected}",
                        meta_file.display()
                    ));
                }
            }
        }
        let file = dir.join("nodes.jsonl");
        let mut version_graph = Graph::default();
        version_graph
            .add_jsonl(&read_text(&file)?)
            .map_err(|e| format!("{}: {e}", file.display()))?;
        let label = version_graph
            .nodes
            .values()
            .find(|n| {
                n.kind == "law"
                    && n.law_id() == Some(law_id)
                    && n.id.rsplit(':').next() == Some(effective)
            })
            .map(|n| n.label.as_str());
        let name = meta
            .get("law_name")
            .or_else(|| meta.get("name"))
            .and_then(|v| v.as_str())
            .filter(|s| !s.trim().is_empty())
            .or(label.filter(|s| !s.trim().is_empty()))
            .ok_or_else(|| format!("{}: missing law name", meta_file.display()))?;
        laws.push(progress::Law {
            id: law_id.into(),
            name: name.into(),
            effective: effective.into(),
            mst: mst.into(),
        });
        graph.insert(version_graph.nodes.into_values())?;
    }
    Ok((laws, graph))
}

struct Prepared {
    temporary: PathBuf,
    destination: PathBuf,
}

impl Prepared {
    fn new(destination: &Path, content: &str) -> InputResult<Self> {
        if destination.is_dir() {
            return Err(format!("{}: output is a directory", destination.display()));
        }
        let filename = destination.file_name().ok_or("missing output file name")?;
        let mut tmp_name = filename.to_os_string();
        tmp_name.push(format!(".lawgate.{}.tmp", std::process::id()));
        let temporary = destination.with_file_name(tmp_name);
        let mut file = OpenOptions::new()
            .write(true)
            .create_new(true)
            .open(&temporary)
            .map_err(|e| format!("{}: {e}", temporary.display()))?;
        let prepared = Self {
            temporary,
            destination: destination.to_owned(),
        };
        let result = file
            .write_all(content.as_bytes())
            .and_then(|()| file.sync_all())
            .map_err(|e| format!("{}: {e}", prepared.temporary.display()));
        drop(file);
        result?;
        Ok(prepared)
    }

    fn commit(self) -> InputResult<()> {
        fs::rename(&self.temporary, &self.destination)
            .map_err(|e| format!("{}: {e}", self.destination.display()))
    }
}

impl Drop for Prepared {
    fn drop(&mut self) {
        let _ = fs::remove_file(&self.temporary);
    }
}

const USAGE: &str = "usage: lawgate bind --lean-root PATH --sources PATH --store PATH --graph PATH [--report PATH]\n       lawgate numbers --lean-root PATH --sources PATH --graph PATH [--report PATH]\n       lawgate fields --lean-root PATH --sources PATH --graph PATH [--report PATH]\n       lawgate spans-cmp --sources PATH --graph PATH --extract PATH --report PATH\n       lawgate progress --graph-root PATH --sources PATH --out PATH --articles-out PATH --wave TEXT --build STATE --numbers STATE --sample TEXT --date YYYY-MM-DD";

struct Args {
    command: String,
    values: BTreeMap<String, String>,
}

impl Args {
    fn parse(args: impl IntoIterator<Item = String>) -> InputResult<Self> {
        let mut args = args.into_iter();
        let command = args.next().ok_or(USAGE)?;
        let required: &[&str] = match command.as_str() {
            "bind" => &["--lean-root", "--sources", "--store", "--graph"],
            "numbers" | "fields" => &["--lean-root", "--sources", "--graph"],
            "spans-cmp" => &["--sources", "--graph", "--extract", "--report"],
            "progress" => &[
                "--graph-root",
                "--sources",
                "--out",
                "--articles-out",
                "--wave",
                "--build",
                "--numbers",
                "--sample",
                "--date",
            ],
            _ => return Err(format!("unknown command {command}\n{USAGE}")),
        };
        let mut values = BTreeMap::new();
        while let Some(flag) = args.next() {
            if !(required.contains(&flag.as_str()) || (command != "progress" && flag == "--report"))
            {
                return Err(format!("unknown argument {flag}\n{USAGE}"));
            }
            let value = args
                .next()
                .filter(|v| !v.starts_with("--") && !v.is_empty())
                .ok_or_else(|| format!("missing value for {flag}"))?;
            if values.insert(flag.clone(), value).is_some() {
                return Err(format!("duplicate argument {flag}"));
            }
        }
        for flag in required {
            if !values.contains_key(*flag) {
                return Err(format!("missing required argument {flag}"));
            }
        }
        Ok(Self { command, values })
    }

    fn get(&self, flag: &str) -> InputResult<&str> {
        self.values
            .get(flag)
            .map(String::as_str)
            .ok_or_else(|| format!("missing {flag}"))
    }

    fn path(&self, flag: &str) -> InputResult<&Path> {
        Ok(Path::new(self.get(flag)?))
    }
}

fn stdout(text: &str) -> InputResult<()> {
    io::stdout()
        .lock()
        .write_all(text.as_bytes())
        .map_err(|e| e.to_string())
}

fn run(args: &Args) -> InputResult<u8> {
    let contracts = contracts(args.path("--sources")?)?;
    if args.command == "progress" {
        let labels = progress::Labels {
            wave: args.get("--wave")?,
            build: args.get("--build")?,
            numbers: args.get("--numbers")?,
            sample: args.get("--sample")?,
            date: args.get("--date")?,
        };
        for state in [labels.build, labels.numbers] {
            if !matches!(state, "통과" | "실패" | "안 돌림") {
                return Err(format!("invalid progress state {state}"));
            }
        }
        if !progress::valid_date(labels.date) {
            return Err(format!("invalid date {}", labels.date));
        }
        let (laws, graph) = load_progress(args.path("--graph-root")?)?;
        let out = args.path("--out")?;
        let articles = args.path("--articles-out")?;
        if out == articles
            || (out.exists()
                && articles.exists()
                && fs::canonicalize(out).ok() == fs::canonicalize(articles).ok())
        {
            return Err("progress outputs must be different files".into());
        }
        let prior = optional_text(out)?;
        let tables = progress::compute(&laws, &graph, &contracts, prior.as_deref(), &labels)?;
        let first = Prepared::new(out, &tables.laws)?;
        let second = Prepared::new(articles, &tables.articles)?;
        first.commit()?;
        second.commit()?;
        stdout(&format!(
            "progress laws={} articles={}\n",
            tables.law_count, tables.article_count
        ))?;
        return Ok(0);
    }
    if contracts.is_empty() {
        return Err("no *.sources.json contracts".into());
    }
    let graph = graph(args.path("--graph")?)?;
    if args.command == "spans-cmp" {
        let mut report = Report::default();
        let extract = args.path("--extract")?;
        let tsv = spans_cmp::compare(&contracts, &graph, &read_text(extract)?, &mut report)
            .map_err(|e| format!("{}: {e}", extract.display()))?;
        Prepared::new(args.path("--report")?, &tsv)?.commit()?;
        stdout(&report.text())?;
        return Ok(0);
    }
    let root = args.path("--lean-root")?;
    if !root.is_dir() {
        return Err(format!("{}: missing Lean root directory", root.display()));
    }
    let mut report = Report::default();
    if args.command == "bind" {
        let mut stats = bind::Stats::default();
        let store = args.path("--store")?;
        if !store.is_dir() {
            return Err(format!(
                "{}: missing article store directory",
                store.display()
            ));
        }
        for contract in &contracts {
            let text = lean_text(root, contract)?;
            let mut copies = BTreeMap::new();
            let mut manifests = BTreeMap::new();
            for key in bind::keys(contract, &text) {
                copies.insert(key.clone(), load_copy(store, &key, &mut manifests)?);
            }
            bind::check(contract, &text, &graph, &copies, &mut report, &mut stats)?;
        }
        report.lines.push(stats.summary());
    } else if args.command == "fields" {
        let mut stats = fields::Stats::default();
        for contract in &contracts {
            let text = lean_text(root, contract)?;
            fields::check(contract, &text, &graph, &mut report, &mut stats);
        }
        report.lines.push(stats.summary());
    } else {
        let mut stats = numbers::Stats::default();
        for contract in &contracts {
            let text = lean_text(root, contract)?;
            numbers::check(contract, &text, &graph, &mut report, &mut stats);
        }
        report.lines.push(stats.summary());
    }
    let text = report.text();
    if args.command == "fields" {
        let mut summary = String::new();
        for line in &report.lines {
            if !line.starts_with("ERROR ") {
                summary.push_str(line);
                summary.push('\n');
            }
        }
        stdout(&summary)?;
    } else {
        stdout(&text)?;
    }
    if let Some(path) = args.values.get("--report") {
        Prepared::new(Path::new(path), &text)?.commit()?;
    }
    Ok(u8::from(report.errors != 0))
}

fn main() -> ExitCode {
    let result = std::env::args_os()
        .skip(1)
        .map(|arg| {
            arg.into_string()
                .map_err(|_| "non-UTF-8 argument".to_owned())
        })
        .collect::<InputResult<Vec<_>>>()
        .and_then(Args::parse)
        .and_then(|args| run(&args));
    match result {
        Ok(code) => ExitCode::from(code),
        Err(message) => {
            eprintln!("ERROR {message}");
            ExitCode::from(2)
        }
    }
}
