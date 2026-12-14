//! Norm (규칙) layer pilot.
//!
//! `compare` lists the places where two readings of the same places disagree on the set of
//! rule kinds. `lean` turns a final reading into one Lean `Coverage` per article, over the
//! structure modules written by `lawgen lean` (same module and value names), with `ok` and
//! `complete` theorems checked by the kernel. The positions that must be covered (`worded`)
//! come from the structure graph, never from the reading, so a reading that skips a place
//! yields a `complete` theorem that fails to build.
use crate::{
    Result, atomic_write, check,
    graph::{law_dir, location, read_rows},
    sha256, write_json,
};
use serde::{Deserialize, de::DeserializeOwned};
use serde_json::{Value, json};
use std::{
    collections::{BTreeMap, BTreeSet},
    path::{Path, PathBuf},
};

/// Rule kinds of the kernel `NKind`, in declaration order.
pub const KINDS: [&str; 14] = [
    "duty",
    "prohibition",
    "permission",
    "power",
    "right",
    "exemption",
    "definition",
    "penalty",
    "effect",
    "establishment",
    "delegation",
    "procedure",
    "purpose",
    "other",
];

/// Exit code: input rejected (quote not in the place text, unknown kind, places that do not
/// match the structure); nothing was written.
pub const EXIT_INVALID: i32 = 2;
/// Exit code: modules written, but at least one article is not covered (`complete` fails).
pub const EXIT_INCOMPLETE: i32 = 4;

#[derive(Deserialize)]
struct PlaceRow {
    node: String,
    text: String,
}
#[derive(Deserialize)]
struct KindOnly {
    kind: String,
}
#[derive(Deserialize)]
struct KindReading {
    node: String,
    #[serde(default)]
    rules: Vec<KindOnly>,
}
#[derive(Deserialize)]
struct Rule {
    kind: String,
    #[serde(default)]
    who: String,
    #[serde(default)]
    what: String,
    #[serde(default)]
    cond: Vec<String>,
    #[serde(default)]
    exc: Vec<String>,
    #[serde(default)]
    when: String,
    #[serde(default)]
    amt: String,
    #[serde(default)]
    scope: String,
    #[serde(default)]
    refs: Vec<String>,
    quote: String,
}
#[derive(Deserialize)]
struct Reading {
    node: String,
    #[serde(default)]
    rules: Vec<Rule>,
}

fn name_of(path: &Path) -> String {
    path.file_name()
        .map(|n| n.to_string_lossy().into_owned())
        .unwrap_or_default()
}
fn load<T: DeserializeOwned>(path: &Path) -> Result<Vec<T>> {
    let rows = read_rows(path).map_err(|e| format!("{}: {e}", name_of(path)))?;
    let mut out = Vec::with_capacity(rows.len());
    for (i, row) in rows.into_iter().enumerate() {
        out.push(
            serde_json::from_value(row)
                .map_err(|e| format!("{} row {}: {e}", name_of(path), i + 1))?,
        );
    }
    Ok(out)
}

/// Reversible TSV cell escape (backslash, tab, line breaks).
pub fn tsv_cell(s: &str) -> String {
    let mut out = String::with_capacity(s.len());
    for c in s.chars() {
        match c {
            '\\' => out.push_str("\\\\"),
            '\t' => out.push_str("\\t"),
            '\n' => out.push_str("\\n"),
            '\r' => out.push_str("\\r"),
            c => out.push(c),
        }
    }
    out
}

/// Lean string literal (quote, backslash and line breaks escaped; other controls rejected).
pub fn lean_string(s: &str) -> Result<String> {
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

/// Same meaning as the kernel `subseq`: `xs` occurs in `ys` in order.
pub fn subseq(xs: &[Option<usize>], ys: &[Option<usize>]) -> bool {
    let mut rest = ys.iter();
    xs.iter().all(|x| rest.any(|y| y == x))
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct CompareSummary {
    pub places: usize,
    pub same: usize,
    pub diverge: usize,
}

fn summary_path(out: &Path) -> PathBuf {
    let mut s = out.as_os_str().to_owned();
    s.push(".summary.json");
    PathBuf::from(s)
}

type KindSets = BTreeMap<String, (Vec<String>, usize)>;

fn kind_sets(path: &Path, places: &BTreeSet<&str>) -> Result<KindSets> {
    let rows: Vec<KindReading> = load(path)?;
    if rows.len() != places.len() {
        return Err(format!(
            "{}: {} readings for {} places",
            name_of(path),
            rows.len(),
            places.len()
        )
        .into());
    }
    let mut map = BTreeMap::new();
    for r in rows {
        if !places.contains(r.node.as_str()) {
            return Err(format!("{}: reading for unknown place {}", name_of(path), r.node).into());
        }
        let count = r.rules.len();
        let kinds: BTreeSet<String> = r.rules.into_iter().map(|k| k.kind).collect();
        let node = r.node;
        if map
            .insert(node.clone(), (kinds.into_iter().collect(), count))
            .is_some()
        {
            return Err(format!("{}: duplicate reading for {node}", name_of(path)).into());
        }
    }
    Ok(map)
}

/// Compare two readings per place. `sets` holds (places, a, b) file triples. Writes one TSV
/// row per place whose sorted, de-duplicated kind set differs, and `<out>.summary.json`.
pub fn compare(sets: &[(PathBuf, PathBuf, PathBuf)], out: &Path) -> Result<CompareSummary> {
    if sets.is_empty() {
        return Err("norms compare needs at least one --places/--a/--b triple".into());
    }
    let mut tsv = String::from("node\ttext\ta_kinds\tb_kinds\ta_rules\tb_rules\n");
    let mut total = CompareSummary {
        places: 0,
        same: 0,
        diverge: 0,
    };
    let mut per_set = Vec::new();
    for (places_path, a_path, b_path) in sets {
        let places: Vec<PlaceRow> = load(places_path)?;
        let wanted: BTreeSet<&str> = places.iter().map(|p| p.node.as_str()).collect();
        if wanted.len() != places.len() {
            return Err(format!("{}: duplicate place", name_of(places_path)).into());
        }
        let a = kind_sets(a_path, &wanted)?;
        let b = kind_sets(b_path, &wanted)?;
        let mut diverge = 0;
        for p in &places {
            let (ka, na) = a.get(&p.node).ok_or("missing reading")?;
            let (kb, nb) = b.get(&p.node).ok_or("missing reading")?;
            if ka != kb {
                diverge += 1;
                let head: String = p.text.chars().take(80).collect();
                tsv.push_str(&format!(
                    "{}\t{}\t{}\t{}\t{na}\t{nb}\n",
                    tsv_cell(&p.node),
                    tsv_cell(&head),
                    tsv_cell(&ka.join(",")),
                    tsv_cell(&kb.join(","))
                ));
            }
        }
        per_set.push(json!({"places_file": name_of(places_path), "a_file": name_of(a_path),
            "b_file": name_of(b_path), "places": places.len(), "same": places.len() - diverge, "diverge": diverge}));
        total.places += places.len();
        total.diverge += diverge;
    }
    total.same = total.places - total.diverge;
    atomic_write(out, tsv.as_bytes())?;
    write_json(
        &summary_path(out),
        &json!({"places": total.places, "same": total.same, "diverge": total.diverge, "sets": per_set}),
    )?;
    Ok(total)
}

struct Position {
    path: String,
    text: String,
}
struct Article {
    name: String,
    module: String,
    cov: String,
    positions: Vec<Position>,
}
struct LawIndex {
    id: String,
    law_id: String,
    module: String,
    articles: Vec<Article>,
}
#[derive(Clone, Copy)]
struct At {
    law: usize,
    art: usize,
    pos: Option<usize>,
}
/// The structure graph, named the way `lean.rs` names structure modules and `Sec` values.
struct Structure {
    laws: Vec<LawIndex>,
    at: BTreeMap<String, At>,
}
impl Structure {
    fn load(graph: &Path, chunk: usize) -> Result<Self> {
        let data = check::load_laws(graph)?;
        let mut metas = BTreeMap::new();
        for m in read_rows(&graph.join("laws.jsonl"))? {
            metas.insert(m["id"].as_str().unwrap_or_default().to_owned(), m);
        }
        let mut counts = BTreeMap::new();
        for l in &data {
            *counts.entry(l.law_id.as_str()).or_insert(0usize) += 1;
        }
        let mut laws = Vec::new();
        let mut at = BTreeMap::new();
        for (li, law) in data.iter().enumerate() {
            let suffix = if counts.get(law.law_id.as_str()).copied().unwrap_or(0) > 1 {
                format!("_V{}_{}", law.ef_yd, law.mst)
            } else {
                String::new()
            };
            let ns = format!("LawKr.Laws.L{}{suffix}", law.law_id);
            let meta = metas
                .get(&law.id)
                .ok_or_else(|| format!("missing graph metadata for {}", law.id))?;
            let mut nodes = read_rows(&law_dir(graph, meta)?.join("nodes.jsonl"))?;
            // Same order as the structure loader, so position i is `Sec.subs[i]`.
            nodes.sort_by(|a, b| {
                (a["source"]["p_index"].as_u64(), a["id"].as_str())
                    .cmp(&(b["source"]["p_index"].as_u64(), b["id"].as_str()))
            });
            let mut articles = Vec::new();
            let mut by_id = BTreeMap::new();
            for (i, sec) in law.sections.iter().enumerate() {
                let tail = sec
                    .id
                    .split_once('#')
                    .ok_or("invalid section id")?
                    .1
                    .replace('~', "_dup");
                if !tail.bytes().all(|b| b.is_ascii_alphanumeric() || b == b'_') {
                    return Err(format!("invalid section identifier {}", sec.id).into());
                }
                articles.push(Article {
                    name: format!("{ns}.«a{tail}»"),
                    module: format!("{ns}.S{}", i / chunk),
                    cov: format!("cov_{tail}"),
                    positions: Vec::new(),
                });
                by_id.insert(sec.id.as_str(), i);
                let here = At {
                    law: li,
                    art: i,
                    pos: None,
                };
                if at.insert(sec.id.clone(), here).is_some() {
                    return Err(format!("duplicate node {}", sec.id).into());
                }
            }
            for n in &nodes {
                if n["kind"] == "article" || n["kind"] == "law" {
                    continue;
                }
                let id = n["id"].as_str().ok_or("node without id")?;
                let (sid, _, path) = location(id).ok_or_else(|| format!("invalid node id {id}"))?;
                let ai = *by_id
                    .get(sid.as_str())
                    .ok_or_else(|| format!("node without article {id}"))?;
                let article = articles.get_mut(ai).ok_or("article index out of range")?;
                let here = At {
                    law: li,
                    art: ai,
                    pos: Some(article.positions.len()),
                };
                if at.insert(id.to_owned(), here).is_some() {
                    return Err(format!("duplicate node {id}").into());
                }
                article.positions.push(Position {
                    path,
                    text: n["text"].as_str().unwrap_or_default().to_owned(),
                });
            }
            for (a, sec) in articles.iter().zip(&law.sections) {
                if a.positions.len() != sec.subs.len()
                    || a.positions
                        .iter()
                        .zip(&sec.subs)
                        .any(|(p, s)| p.path != s.0)
                {
                    return Err(
                        format!("position order differs from the structure in {}", sec.id).into(),
                    );
                }
            }
            laws.push(LawIndex {
                id: law.id.clone(),
                law_id: law.law_id.clone(),
                module: format!("LawKr.Norms.N{}{suffix}", law.law_id),
                articles,
            });
        }
        Ok(Self { laws, at })
    }
    fn article(&self, at: At) -> Result<&Article> {
        self.laws
            .get(at.law)
            .and_then(|l| l.articles.get(at.art))
            .ok_or_else(|| "node position out of range".into())
    }
    fn text(&self, node: &str) -> Option<&str> {
        let at = *self.at.get(node)?;
        let art = self.article(at).ok()?;
        Some(art.positions.get(at.pos?)?.text.as_str())
    }
    fn loc(&self, at: At, imports: &mut BTreeSet<String>) -> Result<String> {
        let art = self.article(at)?;
        imports.insert(art.module.clone());
        Ok(match at.pos {
            None => format!("⟨{}, \"\", none⟩", art.name),
            Some(i) => {
                let p = art.positions.get(i).ok_or("position out of range")?;
                format!("⟨{}, {}, some {i}⟩", art.name, lean_string(&p.path)?)
            }
        })
    }
}

/// What `lean` did: either rejected the input (nothing written) or wrote the modules.
#[derive(Debug)]
pub enum Outcome {
    Invalid(Vec<String>),
    Written(LeanReport),
}
#[derive(Debug, Default)]
pub struct LeanReport {
    pub modules: Vec<String>,
    pub coverages: usize,
    pub theorems: usize,
    pub items: usize,
    pub rules: usize,
    pub refs_kept: usize,
    pub refs_dropped: usize,
    /// Coverages whose `complete` is false by the Rust `subseq` (their theorem will not build).
    pub incomplete: Vec<String>,
}

fn validate(
    st: &Structure,
    places_path: &Path,
    final_path: &Path,
    problems: &mut Vec<String>,
) -> Result<(usize, Vec<Reading>)> {
    let places: Vec<PlaceRow> = load(places_path)?;
    let finals: Vec<Reading> = load(final_path)?;
    let pname = name_of(places_path);
    let fname = name_of(final_path);
    let first = places
        .first()
        .ok_or_else(|| format!("{pname}: no places"))?;
    let law_id = first
        .node
        .split_once('#')
        .ok_or_else(|| format!("{pname}: invalid node {}", first.node))?
        .0;
    let li = st
        .laws
        .iter()
        .position(|l| l.id == law_id)
        .ok_or_else(|| format!("{pname}: law {law_id} is not in the graph"))?;
    // Places must be exactly the worded positions of the structure, in order.
    let mut expected = Vec::new();
    for (node, at) in &st.at {
        if at.law == li
            && let Some(text) = st.text(node)
            && !text.is_empty()
        {
            expected.push((at.art, at.pos, node.as_str()));
        }
    }
    expected.sort();
    let expected: Vec<&str> = expected.into_iter().map(|e| e.2).collect();
    let given: Vec<&str> = places.iter().map(|p| p.node.as_str()).collect();
    if expected != given {
        let i = expected
            .iter()
            .zip(&given)
            .position(|(a, b)| a != b)
            .unwrap_or(expected.len().min(given.len()));
        problems.push(format!(
            "{pname}: {} places but the structure has {} worded positions; first difference at row {}: structure {:?}, places {:?}",
            given.len(),
            expected.len(),
            i + 1,
            expected.get(i),
            given.get(i)
        ));
    }
    let mut texts = BTreeMap::new();
    for p in &places {
        match st.text(&p.node) {
            Some(t) if t == p.text => {}
            Some(_) => problems.push(format!(
                "{pname}: {}: text differs from the structure",
                p.node
            )),
            None => problems.push(format!(
                "{pname}: {}: not a position in the structure",
                p.node
            )),
        }
        if texts.insert(p.node.as_str(), p.text.as_str()).is_some() {
            problems.push(format!("{pname}: {}: duplicate place", p.node));
        }
    }
    let mut seen = BTreeSet::new();
    for r in &finals {
        let Some(text) = texts.get(r.node.as_str()) else {
            problems.push(format!("{fname}: {}: not in the places", r.node));
            continue;
        };
        if !seen.insert(r.node.as_str()) {
            problems.push(format!("{fname}: {}: duplicate reading", r.node));
        }
        for (k, rule) in r.rules.iter().enumerate() {
            if !KINDS.contains(&rule.kind.as_str()) {
                problems.push(format!(
                    "{fname}: {} rule {}: unknown kind {:?}",
                    r.node,
                    k + 1,
                    rule.kind
                ));
            }
            if rule.quote.is_empty() || !text.contains(rule.quote.as_str()) {
                problems.push(format!(
                    "{fname}: {} rule {}: quote is not part of the place text",
                    r.node,
                    k + 1
                ));
            }
        }
    }
    Ok((li, finals))
}

struct Module {
    name: String,
    text: String,
    manifest: Value,
}

fn norm_term(
    st: &Structure,
    rule: &Rule,
    imports: &mut BTreeSet<String>,
    report: &mut LeanReport,
    dropped: &mut BTreeMap<String, usize>,
) -> Result<String> {
    let list = |xs: &[String]| -> Result<String> {
        Ok(format!(
            "[{}]",
            xs.iter()
                .map(|x| lean_string(x))
                .collect::<Result<Vec<_>>>()?
                .join(", ")
        ))
    };
    let mut refs = Vec::new();
    for r in &rule.refs {
        if let Some(at) = st.at.get(r) {
            refs.push(st.loc(*at, imports)?);
            report.refs_kept += 1;
        } else {
            let reason = if r.starts_with("KR:") && r.contains('#') {
                "node_outside_graph"
            } else {
                "not_a_node_id"
            };
            *dropped.entry(reason.to_owned()).or_default() += 1;
            report.refs_dropped += 1;
        }
    }
    Ok(format!(
        "⟨.{}, {}, {}, {}, {}, {}, {}, {}, [{}], {}⟩",
        rule.kind,
        lean_string(&rule.who)?,
        lean_string(&rule.what)?,
        list(&rule.cond)?,
        list(&rule.exc)?,
        lean_string(&rule.when)?,
        lean_string(&rule.amt)?,
        lean_string(&rule.scope)?,
        refs.join(", "),
        lean_string(&rule.quote)?
    ))
}

fn build_module(
    st: &Structure,
    li: usize,
    finals: &[Reading],
    report: &mut LeanReport,
) -> Result<Module> {
    let law = &st.laws[li];
    let mut imports = BTreeSet::from(["LawKr.Kernel.Norm".to_owned()]);
    let mut dropped = BTreeMap::new();
    let mut items: Vec<Vec<(Option<usize>, String)>> =
        law.articles.iter().map(|_| Vec::new()).collect();
    let mut rules = 0;
    for r in finals {
        let at = *st.at.get(&r.node).ok_or("reading for unknown node")?;
        if at.law != li {
            return Err(format!("{} is not in {}", r.node, law.id).into());
        }
        let loc = st.loc(at, &mut imports)?;
        let mut terms = Vec::new();
        for rule in &r.rules {
            terms.push(norm_term(st, rule, &mut imports, report, &mut dropped)?);
        }
        rules += terms.len();
        let item = if terms.is_empty() {
            format!("⟨{loc}, [], true⟩")
        } else {
            format!("⟨{loc}, [\n    {}\n  ], true⟩", terms.join(",\n    "))
        };
        items
            .get_mut(at.art)
            .ok_or("article index out of range")?
            .push((at.pos, item));
    }
    let mut body = String::new();
    let mut incomplete = Vec::new();
    let mut worded_total = 0;
    for (art, its) in law.articles.iter().zip(&items) {
        imports.insert(art.module.clone());
        let worded: Vec<Option<usize>> = art
            .positions
            .iter()
            .enumerate()
            .filter(|(_, p)| !p.text.is_empty())
            .map(|(i, _)| Some(i))
            .collect();
        worded_total += worded.len();
        let idxs: Vec<Option<usize>> = its.iter().map(|(i, _)| *i).collect();
        if !subseq(&worded, &idxs) {
            incomplete.push(format!("{}.{}", law.module, art.cov));
        }
        let shown = worded
            .iter()
            .map(|w| w.map_or("none".to_owned(), |i| format!("some {i}")))
            .collect::<Vec<_>>()
            .join(", ");
        let item_list = if its.is_empty() {
            "[]".to_owned()
        } else {
            format!(
                "[\n  {}\n]",
                its.iter()
                    .map(|(_, t)| t.as_str())
                    .collect::<Vec<_>>()
                    .join(",\n  ")
            )
        };
        let c = &art.cov;
        body.push_str(&format!(
            "noncomputable def {c} : Coverage := ⟨{}, {item_list}, [{shown}]⟩\n\ntheorem {c}_ok : {c}.ok = true := by decide +kernel\ntheorem {c}_complete : {c}.complete = true := by decide +kernel\n\n",
            art.name
        ));
    }
    let mut text = String::new();
    for i in &imports {
        text.push_str(&format!("import {i}\n"));
    }
    text.push_str(&format!(
        "\n-- Generated by `lawgen norms lean`; do not edit.\nnamespace {}\nopen LawKr\nset_option maxRecDepth 100000\nset_option maxHeartbeats 0\n\n{body}end {}\n",
        law.module, law.module
    ));
    let n = law.articles.len();
    report.coverages += n;
    report.theorems += 2 * n;
    report.items += finals.len();
    report.rules += rules;
    report.incomplete.extend(incomplete.iter().cloned());
    Ok(Module {
        name: law.module.clone(),
        text,
        manifest: json!({"id": law.id, "law_id": law.law_id, "module": law.module, "coverages": n,
            "theorems": 2 * n, "items": finals.len(), "rules": rules, "worded": worded_total,
            "refs_dropped": dropped, "incomplete": incomplete}),
    })
}

fn module_file(name: &str) -> String {
    format!("{}.lean", name.replace('.', "/"))
}

/// Generate `LawKr/Norms/N{법령ID}.lean` per (places, final) pair and the root `LawKr/Norms.lean`
/// under `out`. `chunk` must equal the `--chunk-arts` used by `lawgen lean` for the same graph.
pub fn lean(
    graph: &Path,
    pairs: &[(PathBuf, PathBuf)],
    out: &Path,
    chunk: usize,
) -> Result<Outcome> {
    if chunk == 0 {
        return Err("--chunk-arts must be positive".into());
    }
    if pairs.is_empty() {
        return Err("norms lean needs at least one --places/--final pair".into());
    }
    let st = Structure::load(graph, chunk)?;
    let mut problems = Vec::new();
    let mut chosen = BTreeMap::new();
    for (places, fin) in pairs {
        let (li, finals) = validate(&st, places, fin, &mut problems)?;
        if chosen.insert(li, finals).is_some() {
            return Err(format!("law {} given twice", st.laws[li].id).into());
        }
    }
    if !problems.is_empty() {
        return Ok(Outcome::Invalid(problems));
    }
    let mut report = LeanReport::default();
    let mut modules = Vec::new();
    for (li, finals) in &chosen {
        modules.push(build_module(&st, *li, finals, &mut report)?);
    }
    let mut files = BTreeMap::new();
    let mut root = String::from("import LawKr.Kernel.Norm\n");
    for m in &modules {
        let file = module_file(&m.name);
        atomic_write(&out.join(&file), m.text.as_bytes())?;
        files.insert(file, sha256(m.text.as_bytes()));
        root.push_str(&format!("import {}\n", m.name));
        report.modules.push(m.name.clone());
    }
    let root_file = "LawKr/Norms.lean";
    atomic_write(&out.join(root_file), root.as_bytes())?;
    files.insert(root_file.to_owned(), sha256(root.as_bytes()));
    write_json(
        &out.join("norms_lean_manifest.json"),
        &json!({"chunk_arts": chunk, "laws": modules.iter().map(|m| m.manifest.clone()).collect::<Vec<_>>(),
            "coverages": report.coverages, "theorems": report.theorems, "items": report.items, "rules": report.rules,
            "refs_kept": report.refs_kept, "refs_dropped": report.refs_dropped, "incomplete": report.incomplete, "files": files}),
    )?;
    Ok(Outcome::Written(report))
}

/// `lawgen norms compare|lean …`. `--places`, `--a`, `--b`, `--final` may repeat (paired in order).
pub fn cli(mut args: impl Iterator<Item = String>) -> Result<i32> {
    let sub = args.next().ok_or("expected norms compare or norms lean")?;
    let (single, multi): (&[&str], &[&str]) = match sub.as_str() {
        "compare" => (&["--out"], &["--places", "--a", "--b"]),
        "lean" => (
            &["--graph", "--out", "--chunk-arts"],
            &["--places", "--final"],
        ),
        _ => return Err(format!("unknown norms command: {sub}").into()),
    };
    let mut one = BTreeMap::new();
    let mut many: BTreeMap<String, Vec<PathBuf>> = BTreeMap::new();
    while let Some(key) = args.next() {
        let value = args
            .next()
            .filter(|v| !v.is_empty() && !v.starts_with("--"))
            .ok_or_else(|| format!("missing value for {key}"))?;
        if multi.contains(&key.as_str()) {
            many.entry(key).or_default().push(PathBuf::from(value));
        } else if single.contains(&key.as_str()) {
            if one.insert(key.clone(), value).is_some() {
                return Err(format!("duplicate option: {key}").into());
            }
        } else {
            return Err(format!("unknown option: {key}").into());
        }
    }
    let get = |key: &str| -> Result<&str> {
        one.get(key)
            .map(String::as_str)
            .ok_or_else(|| format!("missing {key}").into())
    };
    let lists = multi
        .iter()
        .map(|k| many.get(*k).cloned().unwrap_or_default())
        .collect::<Vec<_>>();
    let n = lists.first().map_or(0, Vec::len);
    if n == 0 || lists.iter().any(|l| l.len() != n) {
        return Err(format!(
            "{} must each be given the same number of times",
            multi.join(", ")
        )
        .into());
    }
    if sub == "compare" {
        let sets = (0..n)
            .map(|i| {
                (
                    lists[0][i].clone(),
                    lists[1][i].clone(),
                    lists[2][i].clone(),
                )
            })
            .collect::<Vec<_>>();
        let s = compare(&sets, Path::new(get("--out")?))?;
        println!(
            "norms compare: places={} same={} diverge={}",
            s.places, s.same, s.diverge
        );
        return Ok(0);
    }
    let chunk = one.get("--chunk-arts").map_or(Ok(400), |v| v.parse())?;
    let pairs = (0..n)
        .map(|i| (lists[0][i].clone(), lists[1][i].clone()))
        .collect::<Vec<_>>();
    match lean(
        Path::new(get("--graph")?),
        &pairs,
        Path::new(get("--out")?),
        chunk,
    )? {
        Outcome::Invalid(problems) => {
            for p in &problems {
                eprintln!("lawgen norms: {p}");
            }
            Ok(EXIT_INVALID)
        }
        Outcome::Written(r) => {
            println!(
                "norms lean: modules={} coverages={} theorems={} items={} rules={} refs_kept={} refs_dropped={} incomplete={}",
                r.modules.len(),
                r.coverages,
                r.theorems,
                r.items,
                r.rules,
                r.refs_kept,
                r.refs_dropped,
                r.incomplete.len()
            );
            for c in &r.incomplete {
                eprintln!("lawgen norms: incomplete coverage {c}");
            }
            Ok(if r.incomplete.is_empty() {
                0
            } else {
                EXIT_INCOMPLETE
            })
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn escaping() -> Result<()> {
        assert_eq!(
            lean_string("따옴표 \"q\" \\ 줄\n끝")?,
            "\"따옴표 \\\"q\\\" \\\\ 줄\\n끝\""
        );
        assert!(lean_string("bell\u{7}").is_err());
        assert_eq!(tsv_cell("a\tb\\c\nd"), "a\\tb\\\\c\\nd");
        Ok(())
    }
    #[test]
    fn subseq_matches_kernel() {
        assert!(subseq(&[], &[]));
        assert!(subseq(&[Some(0), Some(2)], &[Some(0), Some(1), Some(2)]));
        assert!(!subseq(&[Some(0), Some(1)], &[Some(1), Some(0)]));
        assert!(!subseq(&[Some(0), Some(1)], &[Some(0)]));
        assert!(subseq(&[None], &[Some(3), None]));
    }
}
