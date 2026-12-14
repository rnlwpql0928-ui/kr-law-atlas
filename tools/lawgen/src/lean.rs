//! Deterministic Lean modules generated from the same inventory used by check.
use crate::{
    Result, atomic_write,
    check::{self, LawData, Section},
    graph::{field, location},
    sha256, write_json,
};
use serde_json::{Value, json};
use std::{
    collections::{BTreeMap, BTreeSet},
    fs,
    io::{BufRead, BufReader, Lines},
    path::{Path, PathBuf},
};

fn quote(s: &str) -> Result<String> {
    let mut out = String::from("\"");
    for c in s.chars() {
        match c {
            '\\' => out.push_str("\\\\"),
            '"' => out.push_str("\\\""),
            '\n' => out.push_str("\\n"),
            '\r' => out.push_str("\\r"),
            '\t' => out.push_str("\\t"),
            c if c.is_control() => {
                return Err(format!("unsupported control character U+{:04X}", c as u32).into());
            }
            c => out.push(c),
        }
    }
    out.push('"');
    Ok(out)
}
fn ascii_quote(s: &str) -> Result<String> {
    if !s.is_ascii() {
        return Err(format!("non-ASCII structural string: {s}").into());
    }
    quote(s)
}
fn status(s: &str) -> Result<&str> {
    if matches!(s, "inForce" | "deleted" | "moved" | "notYet" | "unknown") {
        Ok(s)
    } else {
        Err(format!("invalid Lean status {s}").into())
    }
}
struct SecRef<'a> {
    sec: &'a Section,
    module: String,
    name: String,
}
struct LawRef {
    namespace: String,
    module: String,
}
struct Registry<'a> {
    sections: BTreeMap<&'a str, SecRef<'a>>,
    laws: BTreeMap<&'a str, LawRef>,
}
impl<'a> Registry<'a> {
    fn new(laws: &'a [LawData], chunk: usize) -> Result<Self> {
        let mut reg = Self {
            sections: BTreeMap::new(),
            laws: BTreeMap::new(),
        };
        let mut counts = BTreeMap::new();
        for l in laws {
            *counts.entry(l.law_id.as_str()).or_insert(0usize) += 1;
        }
        for l in laws {
            let suffix = if counts[l.law_id.as_str()] > 1 {
                format!("_V{}_{}", l.ef_yd, l.mst)
            } else {
                String::new()
            };
            let ns = format!("LawKr.Laws.L{}{suffix}", l.law_id);
            reg.laws.insert(
                l.id.as_str(),
                LawRef {
                    namespace: ns.clone(),
                    module: format!("{ns}.S0"),
                },
            );
            for (i, sec) in l.sections.iter().enumerate() {
                let tail = sec
                    .id
                    .split_once('#')
                    .ok_or("invalid section id")?
                    .1
                    .replace('~', "_dup");
                if !tail.bytes().all(|b| b.is_ascii_alphanumeric() || b == b'_') {
                    return Err("invalid section identifier".into());
                }
                let name = format!("{ns}.«a{tail}»");
                let module = format!("{ns}.S{}", i / chunk);
                if reg
                    .sections
                    .insert(sec.id.as_str(), SecRef { sec, module, name })
                    .is_some()
                {
                    return Err("duplicate section identity".into());
                }
            }
        }
        Ok(reg)
    }
    fn law(&self, id: &str) -> Result<&LawRef> {
        self.laws
            .get(id)
            .ok_or_else(|| format!("missing Lean law {id}").into())
    }
    fn sec(&self, id: &str) -> Result<&SecRef<'a>> {
        self.sections
            .get(id)
            .ok_or_else(|| format!("missing Lean section {id}").into())
    }
    fn loc(&self, id: &str, path: &str, imports: &mut BTreeSet<String>) -> Result<String> {
        let s = self.sec(id)?;
        imports.insert(s.module.clone());
        let idx = if path.is_empty() {
            "none".to_owned()
        } else {
            format!(
                "some {}",
                s.sec
                    .index(path)
                    .ok_or_else(|| format!("missing position {id} {path}"))?
            )
        };
        Ok(format!("⟨{}, {}, {idx}⟩", s.name, ascii_quote(path)?))
    }
}
fn module_path(name: &str) -> String {
    format!("{}.lean", name.replace('.', "/"))
}
fn header(imports: &BTreeSet<String>, ns: &str) -> String {
    let mut s = String::new();
    for i in imports {
        s.push_str(&format!("import {i}\n"));
    }
    s.push_str(&format!("\nnamespace {ns}\nopen LawKr\nset_option maxRecDepth 100000\nset_option maxHeartbeats 0\n\n"));
    s
}
fn close(s: &mut String, ns: &str) {
    s.push_str(&format!("\nend {ns}\n"));
}
fn law_value(law: &LawData) -> Result<String> {
    let arts = law
        .sections
        .iter()
        .map(|s| ascii_quote(&s.key))
        .collect::<Result<Vec<_>>>()?;
    Ok(format!(
        "⟨{}, [{}]⟩",
        ascii_quote(&law.id)?,
        arts.join(", ")
    ))
}
fn sec_value(sec: &Section) -> Result<String> {
    let mut subs = Vec::new();
    for (path, st) in &sec.subs {
        subs.push(format!("({}, .{})", ascii_quote(path)?, status(st)?));
    }
    Ok(format!(
        "⟨{}, {}, .{}, [{}]⟩",
        ascii_quote(&sec.id)?,
        ascii_quote(&sec.key)?,
        status(&sec.status)?,
        subs.join(", ")
    ))
}
struct Output<'a> {
    root: &'a Path,
    files: BTreeMap<String, String>,
}
impl Output<'_> {
    fn write(&mut self, name: &str, bytes: &[u8]) -> Result<()> {
        if self.files.insert(name.to_owned(), sha256(bytes)).is_some() {
            return Err(format!("duplicate generated file {name}").into());
        }
        atomic_write(&self.root.join(name), bytes)
    }
    fn module(&mut self, name: &str, text: &str) -> Result<()> {
        self.write(&module_path(name), text.as_bytes())
    }
}
fn structures(
    out: &mut Output<'_>,
    reg: &Registry<'_>,
    law: &LawData,
    chunk: usize,
) -> Result<(usize, String)> {
    let ns = &reg.law(&law.id)?.namespace;
    let mut modules = 0;
    let mut index_imports = BTreeSet::new();
    // S0 owns the exact law list as well, so cross-law fault evidence never imports
    // Index (which would unnecessarily pull in every structure chunk).
    let chunks = law.sections.len().div_ceil(chunk).max(1);
    for i in 0..chunks {
        let module = format!("{ns}.S{i}");
        let mut text = header(&BTreeSet::from(["LawKr.Kernel.Basic".into()]), ns);
        if i == 0 {
            text.push_str(&format!(
                "noncomputable def lawData : Law := {}\n\n",
                law_value(law)?
            ));
        }
        for sec in &law.sections[i * chunk..((i + 1) * chunk).min(law.sections.len())] {
            let name = reg
                .sec(&sec.id)?
                .name
                .rsplit('.')
                .next()
                .ok_or("missing section name")?;
            text.push_str(&format!(
                "noncomputable def {name} : Sec := {}\n",
                sec_value(sec)?
            ));
        }
        close(&mut text, ns);
        out.module(&module, &text)?;
        index_imports.insert(module);
        modules += 1;
    }
    let mut text = header(&index_imports, ns);
    let sec_names = law
        .sections
        .iter()
        .map(|s| Ok(reg.sec(&s.id)?.name.clone()))
        .collect::<Result<Vec<_>>>()?;
    text.push_str(&format!("noncomputable def law : Law := lawData\n\ntheorem law_matches : law.matches [\n  {}\n] = true := by decide +kernel\n",sec_names.join(",\n  ")));
    close(&mut text, ns);
    let index = format!("{ns}.Index");
    out.module(&index, &text)?;
    Ok((modules + 1, index))
}
fn edge_term(reg: &Registry<'_>, row: &Value, imports: &mut BTreeSet<String>) -> Result<String> {
    let (src, _, src_path) = location(field(row, "from")?).ok_or("invalid ref source")?;
    let (dst, _, _) = location(field(row, "to")?).ok_or("law-level reference cannot be a Loc")?;
    let path = field(row, "target_path")?;
    let src = reg.loc(&src, &src_path, imports)?;
    let dst = reg.loc(&dst, path, imports)?;
    let kind = match field(row, "kind")? {
        "reference" => "internal",
        "external_reference" => "external",
        "junyong" => "junyong",
        "delegation" => "delegation",
        _ => return Err("invalid reference kind".into()),
    };
    Ok(format!("⟨{src}, {dst}, .{kind}⟩"))
}
fn evidence_term(
    reg: &Registry<'_>,
    ev: &Value,
    imports: &mut BTreeSet<String>,
    lists: &mut BTreeMap<String, String>,
) -> Result<String> {
    let k = field(ev, "kind")?;
    let args = ev["args"].as_array().ok_or("missing evidence args")?;
    let strs = args
        .iter()
        .map(|v| v.as_str().ok_or_else(|| "non-string evidence arg".into()))
        .collect::<Result<Vec<_>>>()?;
    let nat = |s: &str| -> Result<String> {
        if crate::digits(s) {
            Ok(s.to_owned())
        } else {
            Err(format!("non-numeric evidence arg {s}").into())
        }
    };
    let strings = |key: &str| -> Result<Vec<String>> {
        ev[key]
            .as_array()
            .ok_or_else(|| format!("missing evidence {key}"))?
            .iter()
            .map(|v| v.as_str().ok_or_else(|| "non-string list item".into()))
            .map(|s| s.and_then(quote))
            .collect()
    };
    match (k, strs.as_slice()) {
        ("figures" | "pastDate", [a, b]) => return Ok(format!(".{k} {} {}", nat(a)?, nat(b)?)),
        ("oldName", [a, b]) => return Ok(format!(".oldName {} {}", quote(a)?, quote(b)?)),
        ("noDelegWord", [a]) => {
            return Ok(format!(
                ".noDelegWord {} [{}]",
                quote(a)?,
                strings("found")?.join(", ")
            ));
        }
        ("noImpl", [a]) => {
            let l = reg.law(field(ev, "law")?)?;
            imports.insert(l.module.clone());
            let term = format!("[{}]", strings("cites")?.join(", "));
            let next = format!("cites{}", lists.len());
            let name = lists.entry(term).or_insert(next).clone();
            return Ok(format!(
                ".noImpl {}.lawData {name} {}",
                l.namespace,
                ascii_quote(a)?
            ));
        }
        ("figures" | "pastDate" | "oldName" | "noDelegWord" | "noImpl", _) => {
            return Err(format!("wrong argument count for {k}").into());
        }
        _ => {}
    }
    let (arg_count, is_law) = match k {
        "missing" | "inactive" | "duplicate" | "noChildren" => (1, false),
        "levelSlip" => (2, false),
        "gap" => (3, false),
        "noArticle" | "dupArticle" => (1, true),
        "artGap" => (3, true),
        _ => return Err(format!("unsupported evidence {k}").into()),
    };
    let base = if is_law {
        let l = reg.law(field(ev, "law")?)?;
        imports.insert(l.module.clone());
        format!("{}.lawData", l.namespace)
    } else {
        let s = reg.sec(field(ev, "section_id")?)?;
        imports.insert(s.module.clone());
        s.name.clone()
    };
    if strs.len() != arg_count {
        return Err("wrong evidence argument count".into());
    }
    let args = strs
        .iter()
        .map(|v| ascii_quote(v))
        .collect::<Result<Vec<_>>>()?;
    Ok(format!(".{k} {base} {}", args.join(" ")))
}
fn fault_term(
    reg: &Registry<'_>,
    row: &Value,
    imports: &mut BTreeSet<String>,
    lists: &mut BTreeMap<String, String>,
) -> Result<String> {
    let (src, _, path) = location(field(row, "site")?).ok_or("invalid fault source")?;
    if field(row, "site_path")? != path {
        return Err("fault site path mismatch".into());
    }
    let loc = reg.loc(&src, &path, imports)?;
    let kind = field(row, "kind")?;
    if !matches!(
        kind,
        "danglingRef"
            | "refToInactive"
            | "wrongLevel"
            | "duplicateDesignation"
            | "designationGap"
            | "delegationGap"
            | "basisGap"
            | "missingList"
            | "expired"
            | "staleName"
            | "figureSlip"
    ) {
        return Err(format!("invalid fault kind {kind}").into());
    }
    let ev = evidence_term(reg, &row["evidence"], imports, lists)?;
    Ok(format!(
        "⟨{}, .{kind}, {loc}, {}, {ev}, \"\"⟩",
        ascii_quote(field(row, "id")?)?,
        quote(field(row, "words")?)?
    ))
}
fn refs(
    out: &mut Output<'_>,
    reg: &Registry<'_>,
    law: &LawData,
    rows: &[Value],
    chunk: usize,
) -> Result<Vec<String>> {
    let ns = &reg.law(&law.id)?.namespace;
    let mut names = Vec::new();
    for (i, group) in rows.chunks(chunk).enumerate() {
        let mut imports = BTreeSet::new();
        let terms = group
            .iter()
            .map(|row| edge_term(reg, row, &mut imports))
            .collect::<Result<Vec<_>>>()?;
        let mut text = header(&imports, ns);
        text.push_str(&format!("noncomputable def r{i} : List Ref := [\n  {}\n]\n\ntheorem r{i}_ok : r{i}.all Ref.ok = true := by decide +kernel\n",terms.join(",\n  ")));
        close(&mut text, ns);
        let module = format!("{ns}.R{i}");
        out.module(&module, &text)?;
        names.push(module);
    }
    Ok(names)
}
fn faults(
    out: &mut Output<'_>,
    reg: &Registry<'_>,
    law: &LawData,
    rows: &[Value],
) -> Result<String> {
    let ns = &reg.law(&law.id)?.namespace;
    let mut imports = BTreeSet::from(["LawKr.Kernel.Fault".into()]);
    let mut lists = BTreeMap::new();
    let terms = rows
        .iter()
        .map(|r| fault_term(reg, r, &mut imports, &mut lists))
        .collect::<Result<Vec<_>>>()?;
    let mut text = header(&imports, ns);
    // Shared citation lists of noImpl evidence, in first-use order.
    let mut hoisted: Vec<(&String, &String)> = lists.iter().map(|(t, n)| (n, t)).collect();
    hoisted.sort_by_key(|(n, _)| n.trim_start_matches("cites").parse::<usize>().unwrap_or(0));
    for (name, term) in hoisted {
        text.push_str(&format!("def {name} : List String := {term}\n"));
    }
    text.push_str(&format!("noncomputable def faults : List Fault := [\n  {}\n]\n\ntheorem faults_ok : faults.all Fault.ok = true := by decide +kernel\n",terms.join(",\n  ")));
    close(&mut text, ns);
    let module = format!("{ns}.F");
    out.module(&module, &text)?;
    Ok(module)
}
// Check output is streamed in law order. Load only the current law's rows.
struct GroupedRows {
    lines: Lines<BufReader<fs::File>>,
    pending: Option<Value>,
    field: &'static str,
}
impl GroupedRows {
    fn new(path: &Path, field: &'static str) -> Result<Self> {
        Ok(Self {
            lines: BufReader::new(fs::File::open(path)?).lines(),
            pending: None,
            field,
        })
    }
    fn advance(&mut self) -> Result<()> {
        self.pending = None;
        for line in self.lines.by_ref() {
            let line = line?;
            if !line.trim().is_empty() {
                self.pending = Some(serde_json::from_str(&line)?);
                break;
            }
        }
        Ok(())
    }
    fn take_for(&mut self, id: &str) -> Result<Vec<Value>> {
        let mut rows = Vec::new();
        if self.pending.is_none() {
            self.advance()?;
        }
        while let Some(row) = self.pending.as_ref() {
            let source = field(row, self.field)?
                .split_once('#')
                .ok_or("invalid row source")?
                .0;
            if source > id {
                break;
            }
            if source < id {
                return Err(format!("out of order check row for {source}, expected {id}").into());
            }
            rows.push(self.pending.take().ok_or("missing pending row")?);
            self.advance()?;
        }
        Ok(rows)
    }
}
const KERNEL: &[(&str, &[u8])] = &[
    (
        "LawKr/Kernel/Basic.lean",
        include_bytes!("../fixtures/kernel/LawKr/Kernel/Basic.lean"),
    ),
    (
        "LawKr/Kernel/Fault.lean",
        include_bytes!("../fixtures/kernel/LawKr/Kernel/Fault.lean"),
    ),
    (
        "LawKr/Kernel/Norm.lean",
        include_bytes!("../fixtures/kernel/LawKr/Kernel/Norm.lean"),
    ),
    (
        "LawKr/Kernel/Examples.lean",
        include_bytes!("../fixtures/kernel/LawKr/Kernel/Examples.lean"),
    ),
    (
        "lakefile.toml",
        include_bytes!("../fixtures/kernel/lakefile.toml"),
    ),
    (
        "lean-toolchain",
        include_bytes!("../fixtures/kernel/lean-toolchain"),
    ),
];
fn stale_files(root: &Path, previous: &Value, files: &BTreeMap<String, String>) -> Result<()> {
    if let Some(old) = previous["files"].as_object() {
        for (name, hash) in old {
            if !files.contains_key(name) && name.starts_with("LawKr/Laws/") {
                let path = PathBuf::from(name);
                if path
                    .components()
                    .any(|c| !matches!(c, std::path::Component::Normal(_)))
                {
                    return Err("unsafe stale module path".into());
                }
                let target = root.join(path);
                if target.exists() {
                    if hash.as_str() != Some(&sha256(&fs::read(&target)?)) {
                        return Err(format!("modified stale module: {name}").into());
                    }
                    fs::remove_file(target)?;
                }
            }
        }
    }
    Ok(())
}
pub fn run(
    graph: &Path,
    check_dir: &Path,
    out: &Path,
    selected: Option<&str>,
    chunk_arts: usize,
    chunk_refs: usize,
    machine: Option<&Path>,
) -> Result<()> {
    if chunk_arts == 0 || chunk_refs == 0 {
        return Err("chunk sizes must be positive".into());
    }
    let laws = check::load_laws(graph)?;
    let reg = Registry::new(&laws, chunk_arts)?;
    let chosen = selected.map(|s| s.split(',').collect::<BTreeSet<_>>());
    if let Some(ids) = &chosen {
        for id in ids {
            if !laws.iter().any(|l| l.law_id == *id) {
                return Err(format!("unknown --laws id: {id}").into());
            }
        }
    }
    let manifest_path = out.join("lean_manifest.json");
    let previous = if manifest_path.exists() {
        serde_json::from_slice::<Value>(&fs::read(&manifest_path)?)?
    } else {
        Value::Null
    };
    let mut output = Output {
        root: out,
        files: BTreeMap::new(),
    };
    for (name, bytes) in KERNEL {
        output.write(name, bytes)?;
    }
    let mut root = String::from(
        "import LawKr.Kernel.Basic\nimport LawKr.Kernel.Fault\nimport LawKr.Kernel.Norm\nimport LawKr.Kernel.Examples\n",
    );
    let mut ok_rows = GroupedRows::new(&check_dir.join("ok_refs.jsonl"), "from")?;
    let mut fault_rows = GroupedRows::new(&check_dir.join("faults.jsonl"), "site")?;
    let mut machine_rows = machine
        .map(|m| GroupedRows::new(&m.join("faults.jsonl"), "site"))
        .transpose()?;
    let mut manifest_laws = Vec::new();
    for law in &laws {
        let (n, index) = structures(&mut output, &reg, law, chunk_arts)?;
        let r = ok_rows.take_for(&law.id)?;
        let mut f = fault_rows.take_for(&law.id)?;
        let proof_count = f.len();
        if let Some(m) = machine_rows.as_mut() {
            f.extend(m.take_for(&law.id)?);
        }
        let ref_modules = refs(&mut output, &reg, law, &r, chunk_refs)?;
        let fault_module = faults(&mut output, &reg, law, &f)?;
        let enabled = chosen
            .as_ref()
            .is_none_or(|ids| ids.contains(law.law_id.as_str()));
        if enabled {
            for m in std::iter::once(&index)
                .chain(ref_modules.iter())
                .chain(std::iter::once(&fault_module))
            {
                root.push_str(&format!("import {m}\n"));
            }
        }
        manifest_laws.push(json!({"id":law.id,"law_id":law.law_id,"modules":n+ref_modules.len()+1,"articles":law.sections.len(),
            "positions":law.sections.iter().map(|s|s.subs.len()).sum::<usize>(),"references":r.len(),"faults":f.len(),
            "faults_check":proof_count,"faults_machine":f.len()-proof_count,"selected":enabled}));
    }
    if ok_rows.pending.is_some()
        || fault_rows.pending.is_some()
        || machine_rows.as_ref().is_some_and(|m| m.pending.is_some())
    {
        return Err("check rows refer to an unknown law".into());
    }
    output.write("LawKr.lean", root.as_bytes())?;
    stale_files(out, &previous, &output.files)?;
    write_json(
        &manifest_path,
        &json!({"chunk_arts":chunk_arts,"chunk_refs":chunk_refs,"laws":manifest_laws,"files":output.files}),
    )
}
#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn escaping() -> Result<()> {
        assert_eq!(
            quote("한글 \"인용\"\\역슬래시\n")?,
            "\"한글 \\\"인용\\\"\\\\역슬래시\\n\""
        );
        assert!(ascii_quote("한글").is_err());
        Ok(())
    }
}
