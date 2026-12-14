//! Structural checks corresponding to LawKr.Kernel.Basic and Fault.
use crate::{
    Result,
    graph::{field, law_dir, location, read_rows},
    sha256, write_json,
};
use serde_json::{Value, json};
use std::{
    collections::{BTreeMap, BTreeSet},
    fs,
    io::{BufWriter, Write},
    path::{Path, PathBuf},
};

#[derive(Clone, Debug)]
pub struct Section {
    pub id: String,
    pub key: String,
    pub status: String,
    pub subs: Vec<(String, String)>,
}
impl Section {
    pub fn has(&self, path: &str) -> bool {
        path.is_empty() || self.subs.iter().any(|s| s.0 == path)
    }
    pub fn live(&self, path: &str) -> bool {
        self.status == "inForce"
            && (path.is_empty() || self.subs.iter().any(|s| s.0 == path && s.1 == "inForce"))
    }
    pub fn index(&self, path: &str) -> Option<usize> {
        self.subs.iter().position(|s| s.0 == path)
    }
}
#[derive(Debug)]
pub struct LawData {
    pub id: String,
    pub law_id: String,
    pub law_name: String,
    pub mst: String,
    pub ef_yd: String,
    pub sections: Vec<Section>,
    by_key: BTreeMap<String, Vec<usize>>,
    by_id: BTreeMap<String, usize>,
}
impl LawData {
    pub fn by_key(&self, key: &str) -> &[usize] {
        self.by_key.get(key).map(Vec::as_slice).unwrap_or(&[])
    }
    pub fn section(&self, id: &str) -> Option<&Section> {
        self.by_id.get(id).and_then(|i| self.sections.get(*i))
    }
}
fn node_status(n: &Value) -> String {
    n["status"]
        .as_str()
        .unwrap_or(if n["deleted"] == true {
            "deleted"
        } else {
            "inForce"
        })
        .to_owned()
}
fn load_law(meta: &Value, mut nodes: Vec<Value>) -> Result<LawData> {
    nodes.sort_by(|a, b| {
        (a["source"]["p_index"].as_u64(), a["id"].as_str())
            .cmp(&(b["source"]["p_index"].as_u64(), b["id"].as_str()))
    });
    let mut law = LawData {
        id: field(meta, "id")?.into(),
        law_id: field(meta, "law_id")?.into(),
        law_name: field(meta, "law_name")?.into(),
        mst: field(meta, "mst")?.into(),
        ef_yd: field(meta, "ef_yd")?.into(),
        sections: vec![],
        by_key: BTreeMap::new(),
        by_id: BTreeMap::new(),
    };
    for n in &nodes {
        if n["kind"] != "article" {
            continue;
        }
        let id = field(n, "id")?;
        let (_, key, _) = location(id).ok_or("invalid article id")?;
        let i = law.sections.len();
        law.by_key.entry(key.clone()).or_default().push(i);
        if law.by_id.insert(id.to_owned(), i).is_some() {
            return Err("duplicate actual article id".into());
        }
        law.sections.push(Section {
            id: id.into(),
            key,
            status: node_status(n),
            subs: vec![],
        });
    }
    for n in nodes {
        if n["kind"] == "article" || n["kind"] == "law" {
            continue;
        }
        let (id, _, path) = location(field(&n, "id")?).ok_or("invalid subdesignation id")?;
        let i = *law.by_id.get(&id).ok_or("subdesignation without article")?;
        law.sections[i].subs.push((path, node_status(&n)));
    }
    Ok(law)
}
pub fn load_laws(graph: &Path) -> Result<Vec<LawData>> {
    let mut laws = Vec::new();
    for meta in read_rows(&graph.join("laws.jsonl"))? {
        let nodes = read_rows(&law_dir(graph, &meta)?.join("nodes.jsonl"))?;
        laws.push(load_law(&meta, nodes)?);
    }
    laws.sort_by(|a, b| a.id.cmp(&b.id));
    Ok(laws)
}
#[derive(Debug, PartialEq, Eq)]
enum Judgment {
    Ok,
    Missing,
    Inactive,
    WrongLevel(String),
    Ambiguous,
    NotYet,
}
/// Mirrors `LawKr.levelSlipRel` in `LawKr/Kernel/Fault.lean`:
/// true iff `a` and `b` differ only by an omitted/spurious leading paragraph `"0"` with identical
/// trailing item/subitem path (`0/<rest> <-> <p>/<rest>`, `p != "" && p != "0"`), OR by a
/// single-segment paragraph-vs-item swap (`k <-> 0/k`, `k != "" && k != "0"`).
pub fn level_slip_rel(a: &str, b: &str) -> bool {
    let sa: Vec<&str> = a.split('/').collect();
    let sb: Vec<&str> = b.split('/').collect();
    match (sa.as_slice(), sb.as_slice()) {
        (["0", rest @ ..], [p, rest_b @ ..])
            if !rest.is_empty() && !p.is_empty() && *p != "0" && rest == rest_b =>
        {
            true
        }
        ([p, rest @ ..], ["0", rest_b @ ..])
            if !rest.is_empty() && !p.is_empty() && *p != "0" && rest == rest_b =>
        {
            true
        }
        ([k], ["0", kb]) | (["0", k], [kb]) if !k.is_empty() && *k != "0" && k == kb => true,
        _ => false,
    }
}

/// Find a sound `wrongLevel` witness in `sec.subs` satisfying `level_slip_rel(path, fits)`.
/// Prefers omitted/spurious-paragraph matches (`0/<rest> <-> <p>/<rest>`) before falling back
/// to single-segment paragraph-vs-item swaps (`k <-> 0/k`).
pub fn level_slip_fits(sec: &Section, path: &str) -> Option<String> {
    if path.is_empty() {
        return None;
    }
    let sa: Vec<&str> = path.split('/').collect();
    // Pass 1: exact tail match across omitted/spurious paragraph (`0/<rest> <-> <p>/<rest>`).
    if sa.len() >= 2
        && let Some((fits, _)) = sec.subs.iter().find(|(p, _)| {
            let sb: Vec<&str> = p.split('/').collect();
            sb.len() == sa.len() && level_slip_rel(path, p)
        })
    {
        return Some(fits.clone());
    }
    // Pass 2: single-segment paragraph <-> item swap (`k <-> 0/k`).
    sec.subs
        .iter()
        .find(|(p, _)| level_slip_rel(path, p))
        .map(|(fits, _)| fits.clone())
}

fn judge(sec: &Section, path: &str) -> Judgment {
    if !sec.has(path) {
        if let Some(fits) = level_slip_fits(sec, path) {
            return Judgment::WrongLevel(fits);
        }
        return Judgment::Missing;
    }
    if sec.status == "notYet"
        || (!path.is_empty() && sec.index(path).is_some_and(|i| sec.subs[i].1 == "notYet"))
    {
        return Judgment::NotYet;
    }
    if !sec.live(path) {
        return Judgment::Inactive;
    }
    if !path.is_empty() && sec.index(path).is_some_and(|i| sec.subs[i].1 != "inForce") {
        // Sec.live is existential but Loc.inForce checks the first witness.
        return Judgment::Ambiguous;
    }
    Judgment::Ok
}
fn ev(kind: &str, law: &LawData, sec: Option<&Section>, args: &[&str]) -> Value {
    json!({"kind":kind,"law":law.id,"key":sec.map(|s|s.key.as_str()),"section_id":sec.map(|s|s.id.as_str()),"args":args})
}
fn family(kind: &str) -> &str {
    if matches!(kind, "designationGap" | "duplicateDesignation") {
        "numbering"
    } else {
        "reference"
    }
}
fn fault(
    kind: &str,
    law: &LawData,
    site: &Value,
    target: &str,
    evidence: Value,
    span: Value,
) -> Result<Value> {
    let site_id = field(site, "id")?;
    let (_, _, path) = location(site_id).ok_or("invalid fault site")?;
    let words = field(site, "text")?;
    let digest = sha256(format!("{kind}\0{site_id}\0{target}\0{words}").as_bytes());
    let id = format!("{kind}:{site_id}:{target}:{}", &digest[..16]);
    Ok(
        json!({"id":id,"family":family(kind),"kind":kind,"method":"proof","site":site_id,"site_path":path,
        "target":target,"evidence":evidence,"words":words,"quote_span":span,"law_id":law.law_id,"law_name":law.law_name}),
    )
}
fn add_fault(faults: &mut BTreeMap<String, Value>, mut v: Value) -> Result<()> {
    let id = field(&v, "id")?.to_owned();
    if let Some(prior) = faults.get_mut(&id) {
        let span = v["quote_span"].clone();
        if prior.get("quote_spans").is_none() {
            prior["quote_spans"] = json!([prior["quote_span"]]);
        }
        if !span.is_null()
            && let Some(spans) = prior["quote_spans"].as_array_mut()
            && !spans.contains(&span)
        {
            spans.push(span);
        }
        // Keep `inherited: true` only when every occurrence of the fault is inherited,
        // and promote an explicit occurrence as the representative record.
        if prior.get("inherited") == Some(&json!(true)) && v.get("inherited") != Some(&json!(true))
        {
            v["quote_spans"] = prior["quote_spans"].clone();
            if v["quote_span"].is_null() {
                v["quote_span"] = prior["quote_span"].clone();
            }
            *prior = v;
        }
    } else {
        faults.insert(id, v);
    }
    Ok(())
}
fn with_reason(edge: &Value, reason: &str) -> Value {
    let mut row = edge.clone();
    row["reason"] = json!(reason);
    row
}
fn span(site: &Value) -> Value {
    json!([0, site["text"].as_str().unwrap_or("").len()])
}
fn site_for<'a>(
    nodes: &'a BTreeMap<String, Value>,
    sec: &Section,
    path: &str,
) -> Result<&'a Value> {
    // The actual section id is needed for duplicate articles. Canonical paths
    // may have a duplicate marker in the actual node id.
    let expected = if path.is_empty() {
        sec.id.clone()
    } else {
        format!("{}-{}", sec.id, path.replace('/', "-"))
    };
    if let Some(n) = nodes.get(&expected) {
        return Ok(n);
    }
    nodes
        .values()
        .find(|n| {
            n["id"]
                .as_str()
                .and_then(location)
                .is_some_and(|(id, _, p)| id == sec.id && p == path)
        })
        .ok_or_else(|| format!("no site for {} {path}", sec.id).into())
}
fn number_gaps(numbers: &BTreeSet<u32>) -> Result<Vec<(Option<u32>, u32, u32)>> {
    let mut result = Vec::new();
    let mut prev = None;
    for &after in numbers {
        let start = prev.map_or(1, |x: u32| x.saturating_add(1));
        if after.saturating_sub(start) > 100_000 {
            return Err("designation gap exceeds safety bound".into());
        }
        for skipped in start..after {
            result.push((prev, skipped, after));
        }
        prev = Some(after);
    }
    Ok(result)
}
fn parent_path(parent: &str, n: u32) -> String {
    if parent.is_empty() {
        n.to_string()
    } else {
        format!("{parent}/{n}")
    }
}
fn numbering(
    law: &LawData,
    nodes: &BTreeMap<String, Value>,
    faults: &mut BTreeMap<String, Value>,
    unproved: &mut Vec<Value>,
) -> Result<()> {
    let mut article_numbers = BTreeSet::new();
    for (key, indices) in &law.by_key {
        if let Ok(n) = key.parse::<u32>()
            && n > 0
        {
            article_numbers.insert(n);
        }
        if indices.len() > 1 {
            let sec = &law.sections[indices[1]];
            let site = site_for(nodes, sec, "")?;
            add_fault(
                faults,
                fault(
                    "duplicateDesignation",
                    law,
                    site,
                    &format!("{}#{key}", law.id),
                    ev("dupArticle", law, None, &[key]),
                    span(site),
                )?,
            )?;
        }
    }
    for (before, missing, after) in number_gaps(&article_numbers)? {
        let after = after.to_string();
        let missing = missing.to_string();
        let i = *law.by_key(&after).first().ok_or("gap successor missing")?;
        let site = site_for(nodes, &law.sections[i], "")?;
        let target = format!("{}#{missing}", law.id);
        if let Some(before) = before {
            add_fault(
                faults,
                fault(
                    "designationGap",
                    law,
                    site,
                    &target,
                    ev(
                        "artGap",
                        law,
                        None,
                        &[&before.to_string(), &missing, &after],
                    ),
                    span(site),
                )?,
            )?;
        } else {
            unproved.push(json!({"kind":"designationGap","reason":"leading_gap","law_id":law.law_id,"site":site["id"],"target":target,"missing":missing,"after":after}));
        }
    }
    for sec in &law.sections {
        let mut paths: BTreeMap<&str, usize> = BTreeMap::new();
        let mut groups: BTreeMap<&str, BTreeSet<u32>> = BTreeMap::new();
        for (p, _) in &sec.subs {
            *paths.entry(p).or_default() += 1;
            let (parent, last) = p.rsplit_once('/').unwrap_or(("", p));
            if let Ok(n) = last.parse::<u32>()
                && n > 0
            {
                groups.entry(parent).or_default().insert(n);
            }
        }
        for (path, count) in paths {
            if count > 1 {
                let site = site_for(nodes, sec, path)?;
                add_fault(
                    faults,
                    fault(
                        "duplicateDesignation",
                        law,
                        site,
                        &format!("{}-{}", sec.id, path.replace('/', "-")),
                        ev("duplicate", law, Some(sec), &[path]),
                        span(site),
                    )?,
                )?;
            }
        }
        for (parent, numbers) in groups {
            for (before, missing, after) in number_gaps(&numbers)? {
                let after = parent_path(parent, after);
                let missing = parent_path(parent, missing);
                let site = site_for(nodes, sec, &after)?;
                let target = format!("{}-{}", sec.id, missing.replace('/', "-"));
                if let Some(before) = before {
                    add_fault(
                        faults,
                        fault(
                            "designationGap",
                            law,
                            site,
                            &target,
                            ev(
                                "gap",
                                law,
                                Some(sec),
                                &[&parent_path(parent, before), &missing, &after],
                            ),
                            span(site),
                        )?,
                    )?;
                } else {
                    unproved.push(json!({"kind":"designationGap","reason":"leading_gap","law_id":law.law_id,"site":site["id"],"target":target,"missing":missing,"after":after}));
                }
            }
        }
    }
    Ok(())
}
// Stream global results rather than retaining all corpus edges/fault text in memory.
struct Jsonl {
    writer: BufWriter<fs::File>,
    tmp: PathBuf,
    dest: PathBuf,
}
impl Jsonl {
    fn new(out: &Path, name: &str) -> Result<Self> {
        fs::create_dir_all(out)?;
        let dest = out.join(name);
        let tmp = out.join(format!(".{name}.{}.tmp", std::process::id()));
        let writer = BufWriter::new(fs::File::create(&tmp)?);
        Ok(Self { writer, tmp, dest })
    }
    fn push(&mut self, v: &Value) -> Result<()> {
        serde_json::to_writer(&mut self.writer, v)?;
        self.writer.write_all(b"\n")?;
        Ok(())
    }
    fn finish(mut self) -> Result<()> {
        self.writer.flush()?;
        self.writer.get_ref().sync_all()?;
        drop(self.writer);
        fs::rename(self.tmp, self.dest)?;
        Ok(())
    }
}
fn count(counts: &mut BTreeMap<String, usize>, k: &str) {
    *counts.entry(k.to_owned()).or_default() += 1;
}
pub fn run(graph: &Path, out: &Path) -> Result<()> {
    let laws = load_laws(graph)?;
    let by_id: BTreeMap<_, _> = laws.iter().map(|l| (l.id.as_str(), l)).collect();
    let mut ok = Jsonl::new(out, "ok_refs.jsonl")?;
    let mut faults_file = Jsonl::new(out, "faults.jsonl")?;
    let mut unresolved_file = Jsonl::new(out, "unresolved.jsonl")?;
    let mut unproved_file = Jsonl::new(out, "unproved_numbering.jsonl")?;
    let mut kinds = BTreeMap::new();
    let mut families = BTreeMap::new();
    let mut evidences = BTreeMap::new();
    let mut reasons = BTreeMap::new();
    let (
        mut total_edges,
        mut oks,
        mut fault_edges,
        mut fault_count,
        mut unresolved_count,
        mut unproved_count,
    ) = (0usize, 0usize, 0usize, 0usize, 0usize, 0usize);
    for meta in read_rows(&graph.join("laws.jsonl"))? {
        let law = *by_id.get(field(&meta, "id")?).ok_or("missing source law")?;
        let dir = law_dir(graph, &meta)?;
        let nodes: BTreeMap<_, _> = read_rows(&dir.join("nodes.jsonl"))?
            .into_iter()
            .map(|n| Ok((field(&n, "id")?.to_owned(), n)))
            .collect::<Result<_>>()?;
        let mut faults = BTreeMap::new();
        let mut unproved = Vec::new();
        for edge in read_rows(&dir.join("edges.jsonl"))? {
            total_edges += 1;
            let unresolved = if let Some(reason) = edge["reason"].as_str() {
                Some(reason)
            } else if edge["target_key"].is_null() {
                Some("law_level")
            } else if edge["target_law"]
                .as_str()
                .and_then(|id| by_id.get(id))
                .is_none()
            {
                Some("not_fetched")
            } else {
                None
            };
            if let Some(reason) = unresolved {
                unresolved_file.push(&with_reason(&edge, reason))?;
                unresolved_count += 1;
                count(&mut reasons, reason);
                continue;
            }
            let dst = *by_id
                .get(field(&edge, "target_law")?)
                .ok_or("missing target law")?;
            let key = field(&edge, "target_key")?;
            let path = field(&edge, "target_path")?;
            let site = nodes
                .get(field(&edge, "from")?)
                .ok_or("missing source node")?;
            let target = field(&edge, "to")?;
            let indices = dst.by_key(key);
            let result = match indices {
                [] => Some(("danglingRef", ev("noArticle", dst, None, &[key]))),
                [i] => {
                    let sec = &dst.sections[*i];
                    match judge(sec, path) {
                        Judgment::Ok => None,
                        Judgment::Missing => {
                            Some(("danglingRef", ev("missing", dst, Some(sec), &[path])))
                        }
                        Judgment::Inactive => {
                            Some(("refToInactive", ev("inactive", dst, Some(sec), &[path])))
                        }
                        Judgment::WrongLevel(fits) => Some((
                            "wrongLevel",
                            ev("levelSlip", dst, Some(sec), &[path, &fits]),
                        )),
                        Judgment::Ambiguous | Judgment::NotYet => {
                            let reason = if judge(sec, path) == Judgment::NotYet {
                                "not_yet"
                            } else {
                                "ambiguous"
                            };
                            unresolved_file.push(&with_reason(&edge, reason))?;
                            unresolved_count += 1;
                            count(&mut reasons, reason);
                            continue;
                        }
                    }
                }
                _ => {
                    unresolved_file.push(&with_reason(&edge, "ambiguous"))?;
                    unresolved_count += 1;
                    count(&mut reasons, "ambiguous");
                    continue;
                }
            };
            if let Some((kind, evidence)) = result {
                let inherited_self_ok = if edge["inherited"] == true {
                    if dst.id != law.id {
                        let same_art_ok = matches!(law.by_key(key), [si] if judge(&law.sections[*si], path) == Judgment::Ok);
                        let site_ho_ok = !same_art_ok
                            && edge["evidence"].as_str().is_some_and(|t| {
                                t.starts_with('제')
                                    && t.contains('호')
                                    && !t.contains('조')
                                    && !t.contains('항')
                            })
                            && edge["from"].as_str().and_then(location).is_some_and(
                                |(site_sec, _, site_path)| {
                                    law.sections.iter().find(|s| s.id == site_sec).is_some_and(
                                        |sec| {
                                            path.split_once('/').is_some_and(|(_, tail)| {
                                                site_path.split('/').next().is_some_and(|sp| {
                                                    !sp.is_empty()
                                                        && judge(sec, &format!("{sp}/{tail}"))
                                                            == Judgment::Ok
                                                })
                                            })
                                        },
                                    )
                                },
                            );
                        same_art_ok || site_ho_ok
                    } else if let Some((site_sec, _, site_path)) =
                        edge["from"].as_str().and_then(location)
                        && let Some(sec) = law.sections.iter().find(|s| s.id == site_sec)
                    {
                        if sec.key != key && judge(sec, path) == Judgment::Ok {
                            true
                        } else if let Some((_, tail)) = path.split_once('/')
                            && let Some(site_para) = site_path.split('/').next()
                            && !site_para.is_empty()
                        {
                            let para_ok =
                                judge(sec, &format!("{site_para}/{tail}")) == Judgment::Ok;
                            let item_ok = if !para_ok
                                && let Some((_, mok)) = tail.split_once('/')
                                && let mut sp = site_path.split('/')
                                && let (Some(p0), Some(p1)) = (sp.next(), sp.next())
                            {
                                judge(sec, &format!("{p0}/{p1}/{mok}")) == Judgment::Ok
                            } else {
                                false
                            };
                            para_ok || item_ok
                        } else {
                            false
                        }
                    } else {
                        false
                    }
                } else {
                    false
                };
                let para_lead_ok = if dst.id == law.id
                    && let Some((site_sec, _, site_path)) = edge["from"].as_str().and_then(location)
                    && let Some(ev_txt) = edge["evidence"].as_str()
                    && ev_txt.starts_with('제')
                    && ev_txt.contains('호')
                    && !ev_txt.contains('조')
                    && !ev_txt.contains('항')
                    && let Some((_, tail)) = path.split_once('/')
                    && let Some(sec) = law.sections.iter().find(|s| s.id == site_sec)
                    && sec.key == key
                {
                    if let Some((site_para, _)) = site_path.split_once('/')
                        && site_para != "0"
                        && let Some(pnode) = nodes.get(&format!("{site_sec}-{site_para}"))
                        && let Some(ptext) = pnode["text"].as_str()
                    {
                        (1..=9u8).any(|k| {
                            let k_str = k.to_string();
                            k_str != site_para
                                && ptext.contains(&format!("제{k}항 각 호"))
                                && judge(sec, &format!("{k}/{tail}")) == Judgment::Ok
                        })
                    } else if !site_path.contains('/')
                        && site_path != "0"
                        && !sec
                            .subs
                            .iter()
                            .any(|(sp, _)| sp.starts_with(&format!("{site_path}/")))
                        && let Some(stext) = site["text"].as_str()
                    {
                        (1..=20u8).any(|k| {
                            let k_str = k.to_string();
                            k_str != site_path
                                && ["제", "의", "에", " ", " 각"]
                                    .iter()
                                    .any(|suf| stext.contains(&format!("제{k}항{suf}")))
                                && judge(sec, &format!("{k}/{tail}")) == Judgment::Ok
                        })
                    } else {
                        false
                    }
                } else {
                    false
                };
                if inherited_self_ok || para_lead_ok {
                    unresolved_file.push(&with_reason(&edge, "ambiguous"))?;
                    unresolved_count += 1;
                    count(&mut reasons, "ambiguous");
                    continue;
                }
                fault_edges += 1;
                let mut f = fault(kind, law, site, target, evidence, edge["span"].clone())?;
                if edge["inherited"] == true {
                    f["inherited"] = json!(true);
                }
                add_fault(&mut faults, f)?;
            } else {
                oks += 1;
                ok.push(&edge)?;
            }
        }
        numbering(law, &nodes, &mut faults, &mut unproved)?;
        for v in faults.values() {
            fault_count += 1;
            count(&mut kinds, field(v, "kind")?);
            count(&mut families, field(v, "family")?);
            count(&mut evidences, field(&v["evidence"], "kind")?);
            faults_file.push(v)?;
        }
        for v in &unproved {
            unproved_count += 1;
            unproved_file.push(v)?;
        }
    }
    ok.finish()?;
    faults_file.finish()?;
    unresolved_file.finish()?;
    unproved_file.finish()?;
    if total_edges != oks + fault_edges + unresolved_count {
        return Err("check edge accounting mismatch".into());
    }
    write_json(
        &out.join("check_summary.json"),
        &json!({"laws":laws.len(),"edges":total_edges,"ok_refs":oks,"fault_refs":fault_edges,"faults":fault_count,
        "unresolved":unresolved_count,"by_family":families,"by_kind":kinds,"by_evidence":evidences,"by_reason":reasons,"unproved_numbering":unproved_count}),
    )
}
#[cfg(test)]
mod tests {
    use super::*;
    fn sec(status: &str, subs: &[(&str, &str)]) -> Section {
        Section {
            id: "KR:act:1:20261210#1".into(),
            key: "1".into(),
            status: status.into(),
            subs: subs
                .iter()
                .map(|(p, s)| (p.to_string(), s.to_string()))
                .collect(),
        }
    }
    #[test]
    fn ref_judgments() {
        let a = sec(
            "inForce",
            &[
                ("1", "inForce"),
                ("1/2", "deleted"),
                ("1/3", "inForce"),
                ("0/4", "inForce"),
            ],
        );
        assert_eq!(judge(&a, ""), Judgment::Ok);
        assert_eq!(judge(&a, "1"), Judgment::Ok);
        assert_eq!(judge(&a, "1/2"), Judgment::Inactive);
        assert_eq!(judge(&a, "9"), Judgment::Missing);
        assert_eq!(judge(&a, "4"), Judgment::WrongLevel("0/4".into()));
        assert_eq!(judge(&a, "0/1"), Judgment::WrongLevel("1".into()));
        assert_eq!(judge(&a, "2/3"), Judgment::Missing);
        assert_eq!(judge(&sec("deleted", &[]), ""), Judgment::Inactive);
        assert_eq!(judge(&sec("moved", &[]), ""), Judgment::Inactive);
        assert_eq!(judge(&sec("notYet", &[]), ""), Judgment::NotYet);
        assert_eq!(
            judge(&sec("inForce", &[("1", "deleted"), ("1", "inForce")]), "1"),
            Judgment::Ambiguous
        );
    }
    #[test]
    fn numbering_gaps() -> Result<()> {
        assert_eq!(
            number_gaps(&[1, 2, 4, 5].into_iter().collect())?,
            vec![(Some(2), 3, 4)]
        );
        assert!(number_gaps(&[1, 2, 3].into_iter().collect())?.is_empty());
        assert_eq!(
            number_gaps(&[2, 3].into_iter().collect())?,
            vec![(None, 1, 2)]
        );
        Ok(())
    }
    #[test]
    fn structural_faults() -> Result<()> {
        let meta = json!({"id":"KR:act:1:20261210","law_id":"1","law_name":"시험법","mst":"1","ef_yd":"20261210"});
        let ids = [
            "1", "1-1", "1-1-1", "1-1-3", "1-1-3-1", "1-1-3-3", "1-2", "1-2~2", "1-4", "1-4-1",
            "1-4-1_2", "1-4-2", "3", "3~2",
        ];
        let nodes:Vec<_>=ids.iter().enumerate().map(|(i,k)|json!({"id":format!("KR:act:1:20261210#{k}"),"kind":if !k.contains('-'){"article"}else{"paragraph"},"text":"글","source":{"p_index":i}})).collect();
        let law = load_law(&meta, nodes.clone())?;
        let map = nodes
            .into_iter()
            .map(|v| Ok((field(&v, "id")?.to_owned(), v)))
            .collect::<Result<_>>()?;
        let mut faults = BTreeMap::new();
        let mut unproved = vec![];
        numbering(&law, &map, &mut faults, &mut unproved)?;
        assert!(law.by_key("2").is_empty());
        assert_eq!(law.by_key("3").len(), 2);
        let evidence: Vec<_> = faults
            .values()
            .map(|v| field(&v["evidence"], "kind"))
            .collect::<Result<_>>()?;
        assert_eq!(evidence.iter().filter(|x| **x == "gap").count(), 3);
        assert_eq!(evidence.iter().filter(|x| **x == "artGap").count(), 1);
        assert_eq!(evidence.iter().filter(|x| **x == "duplicate").count(), 1);
        assert_eq!(evidence.iter().filter(|x| **x == "dupArticle").count(), 1);
        assert!(unproved.is_empty());
        Ok(())
    }
}
