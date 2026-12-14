//! Two-pass corpus graph: keep the designation inventory, not the complete HTML corpus, in memory.
use crate::{
    Result, digits, kind_code, parse,
    references::{self, Citation},
    write_json, write_jsonl,
};
use serde_json::{Value, json};
use std::{
    collections::{BTreeMap, BTreeSet},
    fs,
    io::{BufRead, BufReader},
    path::{Path, PathBuf},
};

pub fn field<'a>(v: &'a Value, key: &str) -> Result<&'a str> {
    v[key]
        .as_str()
        .ok_or_else(|| format!("missing string field {key}: {v}").into())
}
pub fn read_rows(path: &Path) -> Result<Vec<Value>> {
    let mut rows = Vec::new();
    for line in BufReader::new(fs::File::open(path)?).lines() {
        let line = line?;
        if !line.trim().is_empty() {
            rows.push(serde_json::from_str(line.trim_start_matches('\u{feff}'))?);
        }
    }
    Ok(rows)
}
pub fn law_dir(root: &Path, row: &Value) -> Result<PathBuf> {
    let id = field(row, "law_id")?;
    let mst = field(row, "mst")?;
    let ef = field(row, "ef_yd")?;
    if !digits(id) || !digits(mst) || !digits(ef) || ef.len() != 8 {
        return Err("invalid graph directory identity".into());
    }
    Ok(root.join(id).join(format!("{mst}_{ef}")))
}
// The actual article id (with any duplicate suffix), its canonical key, and canonical Lean path.
pub fn location(id: &str) -> Option<(String, String, String)> {
    let (law, tail) = id.split_once('#')?;
    let mut parts = tail.split('-');
    let art = parts.next()?;
    let strip = |s: &str| s.split('~').next().unwrap_or("").to_owned();
    Some((
        format!("{law}#{art}"),
        strip(art),
        parts.map(strip).collect::<Vec<_>>().join("/"),
    ))
}
fn status(node: &Value) -> &str {
    node["status"]
        .as_str()
        .unwrap_or(if node["deleted"] == true {
            "deleted"
        } else {
            "inForce"
        })
}
fn date(s: &str) -> Option<String> {
    let mut parts = s.trim().trim_end_matches('.').split('.').map(str::trim);
    let y = parts.next()?.parse::<u32>().ok()?;
    let m = parts.next()?.parse::<u32>().ok()?;
    let d = parts.next()?.parse::<u32>().ok()?;
    (parts.next().is_none() && (1..=12).contains(&m) && (1..=31).contains(&d))
        .then(|| format!("{y:04}{m:02}{d:02}"))
}
fn pending_marker(s: &str, ef: &str) -> bool {
    s.split_once("[시행일:")
        .and_then(|(_, r)| r.split_once(']'))
        .and_then(|(r, _)| date(r))
        .is_some_and(|d| d.as_str() > ef)
}
fn mark_status(nodes: &mut [Value], ef: &str) {
    for node in nodes {
        let st = if pending_marker(node["text"].as_str().unwrap_or(""), ef)
            || node["notes"].as_array().is_some_and(|notes| {
                notes
                    .iter()
                    .any(|n| n.as_str().is_some_and(|s| pending_marker(s, ef)))
            }) {
            "notYet"
        } else {
            status(node)
        };
        node["status"] = json!(st);
    }
}
#[derive(Default)]
struct Inventory {
    by_key: BTreeMap<String, BTreeMap<String, (String, bool, bool)>>,
    has_image: BTreeSet<(String, String)>,
}
impl Inventory {
    fn from_nodes(nodes: &[Value]) -> Self {
        let mut inv = Self::default();
        for n in nodes {
            if let Some(id) = n["id"].as_str()
                && let Some((_, key, path)) = location(id)
            {
                let st = status(n);
                if n["images"].as_array().is_some_and(|a| !a.is_empty()) {
                    inv.has_image.insert((key.clone(), path.clone()));
                }
                let paths = inv.by_key.entry(key).or_default();
                paths.entry(path).or_insert_with(|| {
                    (
                        id.to_owned(),
                        st == "notYet",
                        matches!(st, "deleted" | "moved"),
                    )
                });
            }
        }
        inv
    }
    fn actual(&self, key: &str, path: &str) -> Option<&(String, bool, bool)> {
        self.by_key.get(key)?.get(path)
    }
    fn pending(&self, key: &str, path: &str) -> bool {
        self.actual(key, "").is_some_and(|v| v.1) || self.actual(key, path).is_some_and(|v| v.1)
    }
    fn inactive(&self, key: &str, path: &str) -> bool {
        self.actual(key, path).is_some_and(|v| v.2)
    }
    fn ancestor_has_image(&self, key: &str, path: &str) -> bool {
        if self.has_image.contains(&(key.to_owned(), String::new()))
            || self.has_image.contains(&(key.to_owned(), "0".to_owned()))
        {
            return true;
        }
        let mut cur = path;
        while let Some((parent, _)) = cur.rsplit_once('/') {
            if self
                .has_image
                .contains(&(key.to_owned(), parent.to_owned()))
            {
                return true;
            }
            cur = parent;
        }
        false
    }
}
struct Entry {
    name: String,
    kind: String,
    mst: String,
    ef: String,
    meta: Option<Value>,
    inventory: Inventory,
}
struct Catalog {
    entries: Vec<Entry>,
    names: BTreeMap<String, Vec<usize>>,
    // Space-insensitive names: old statutes write 공기업의경영구조개선및…법률.
    norm: BTreeMap<String, Vec<usize>>,
    versions: BTreeMap<(String, String), usize>,
}
impl Catalog {
    fn new(list: &Path) -> Result<Self> {
        let mut c = Self {
            entries: vec![],
            names: BTreeMap::new(),
            norm: BTreeMap::new(),
            versions: BTreeMap::new(),
        };
        for row in read_rows(list)? {
            let (name, kind, mst, ef) = (
                field(&row, "법령명")?,
                field(&row, "법령구분")?,
                field(&row, "mst")?,
                field(&row, "ef_yd")?,
            );
            kind_code(kind)?;
            if !digits(mst) || !digits(ef) || ef.len() != 8 {
                return Err("invalid list version".into());
            }
            let i = c.entries.len();
            if c.versions.insert((mst.into(), ef.into()), i).is_some() {
                return Err("duplicate list version".into());
            }
            c.names.entry(name.into()).or_default().push(i);
            c.norm
                .entry(references::normalize_name(name))
                .or_default()
                .push(i);
            c.entries.push(Entry {
                name: name.into(),
                kind: kind.into(),
                mst: mst.into(),
                ef: ef.into(),
                meta: None,
                inventory: Inventory::default(),
            });
        }
        Ok(c)
    }
    fn name(&self, name: &str) -> std::result::Result<usize, &'static str> {
        let found = self
            .names
            .get(name)
            .or_else(|| self.norm.get(&references::normalize_name(name)))
            .or_else(|| {
                (name == "헌법")
                    .then(|| self.names.get("대한민국헌법"))
                    .flatten()
            });
        match found.map(Vec::as_slice) {
            Some([i]) => Ok(*i),
            Some(_) => Err("ambiguous"),
            None => Err(if outside(name) {
                "outside_corpus"
            } else {
                "name_unknown"
            }),
        }
    }
}
fn outside(name: &str) -> bool {
    [
        "고시",
        "조례",
        "훈령",
        "예규",
        "지침",
        "공고",
        "행정규칙",
        "국회규칙",
        "대법원규칙",
        "헌법재판소규칙",
        "선거관리위원회규칙",
        "감사원규칙",
        "민사소송규칙",
        "형사소송규칙",
        "가사소송규칙",
        "조약",
        "협약",
        "협정",
    ]
    .iter()
    .any(|x| name.ends_with(x))
}
fn alias_definitions(nodes: &[Value]) -> BTreeMap<String, BTreeSet<String>> {
    let mut aliases: BTreeMap<String, BTreeSet<String>> = BTreeMap::new();
    for n in nodes {
        let Some((_, key, _)) = n["id"].as_str().and_then(location) else {
            continue;
        };
        // `법`·`영` stay bound to the definitions in the opening articles;
        // other aliases (`임용령`) may be defined anywhere in the law.
        let opening = key
            .split('_')
            .next()
            .and_then(|x| x.parse::<u32>().ok())
            .is_some_and(|x| x <= 10);
        let s = n["text"].as_str().unwrap_or("");
        for (pos, _) in s.match_indices('(') {
            let Some(r) = s[pos + 1..].trim_start().strip_prefix("이하") else {
                continue;
            };
            let head = s[..pos].trim_end();
            // 「X」(이하 …), or an unbracketed old name X(이하 …).
            let name = if let Some(h) = head.strip_suffix('」') {
                h.rfind('「').map(|i| &h[i + '「'.len_utf8()..])
            } else {
                head.char_indices()
                    .rev()
                    .take_while(|(_, c)| {
                        ('가'..='힣').contains(c)
                            || c.is_ascii_alphanumeric()
                            || matches!(c, 'ㆍ' | '·')
                    })
                    .last()
                    .map(|(i, _)| &head[i..])
                    .filter(|w| references::law_word(w))
            };
            let Some(name) = name else {
                continue;
            };
            let r = r.trim_start();
            let quoted = r
                .strip_prefix('"')
                .and_then(|x| x.split_once('"'))
                .or_else(|| r.strip_prefix('“').and_then(|x| x.split_once('”')));
            if let Some((alias, rest)) = quoted
                && {
                    let t = rest.trim_start();
                    t.starts_with("이라 한")
                        || t.starts_with("이라 하")
                        || t.starts_with("라 한")
                        || t.starts_with("라 하")
                }
                && !alias.is_empty()
                && alias.chars().count() <= 30
                && (opening || !matches!(alias, "법" | "영" | "규칙"))
            {
                aliases
                    .entry(alias.to_owned())
                    .or_default()
                    .insert(name.to_owned());
            }
        }
    }
    aliases
}
type ScopedAlias = (String, String, String, String);
fn scope_prefix_for(scope_kw: &str, path: &str) -> String {
    match scope_kw {
        "이 조에서" => String::new(),
        "이 항에서" => path.split('/').next().unwrap_or("").to_owned(),
        "이 호에서" => path.split('/').take(2).collect::<Vec<_>>().join("/"),
        "이 목에서" => path.split('/').take(3).collect::<Vec<_>>().join("/"),
        _ => String::new(),
    }
}
fn path_in_scope(path: &str, prefix: &str) -> bool {
    prefix.is_empty()
        || path == prefix
        || path
            .strip_prefix(prefix)
            .is_some_and(|rest| rest.starts_with('/'))
}
fn scoped_alias_definitions(nodes: &[Value]) -> Vec<ScopedAlias> {
    let mut out = Vec::new();
    for n in nodes {
        let Some((_, key, path)) = n["id"].as_str().and_then(location) else {
            continue;
        };
        let s = n["text"].as_str().unwrap_or("");
        for (pos, _) in s.match_indices('(') {
            let Some(r0) = s[pos + 1..].trim_start().strip_prefix("이하") else {
                continue;
            };
            let r0 = r0.trim_start();
            let Some((scope_kw, r)) = ["이 조에서", "이 항에서", "이 호에서", "이 목에서"]
                .iter()
                .find_map(|kw| r0.strip_prefix(kw).map(|rest| (*kw, rest.trim_start())))
            else {
                continue;
            };
            let head = s[..pos].trim_end();
            let name = if let Some(h) = head.strip_suffix('」') {
                h.rfind('「').map(|i| &h[i + '「'.len_utf8()..])
            } else {
                head.char_indices()
                    .rev()
                    .take_while(|(_, c)| {
                        ('가'..='힣').contains(c)
                            || c.is_ascii_alphanumeric()
                            || matches!(c, 'ㆍ' | '·')
                    })
                    .last()
                    .map(|(i, _)| &head[i..])
                    .filter(|w| references::law_word(w))
            };
            let Some(name) = name else {
                continue;
            };
            let quoted = r
                .strip_prefix('"')
                .and_then(|x| x.split_once('"'))
                .or_else(|| r.strip_prefix('“').and_then(|x| x.split_once('”')));
            if let Some((alias, rest)) = quoted
                && {
                    let t = rest.trim_start();
                    t.starts_with("이라 한")
                        || t.starts_with("이라 하")
                        || t.starts_with("라 한")
                        || t.starts_with("라 하")
                }
                && !alias.is_empty()
                && alias.chars().count() <= 30
            {
                let prefix = scope_prefix_for(scope_kw, &path);
                out.push((key.clone(), prefix, alias.to_owned(), name.to_owned()));
            }
        }
    }
    out
}
fn hierarchy_children<'a>(row: &'a Value, kind: &str, out: &mut Vec<&'a Value>) {
    if let Some(children) = row["하위법령"].as_array() {
        for child in children {
            let ty = child["종류"].as_str().unwrap_or("");
            if (kind == "대통령령" && ty == "대통령령")
                || (kind == "시행규칙" && kind_code(ty).ok() == Some("rule"))
            {
                out.push(child);
            }
            hierarchy_children(child, kind, out);
        }
    }
}
fn delegation_target(
    catalog: &Catalog,
    source: usize,
    kind: &str,
    corpus: &Path,
) -> Result<(std::result::Result<usize, &'static str>, String)> {
    let base = references::base_name(&catalog.entries[source].name);
    let act = catalog.name(base);
    if let Ok(i) = act {
        let path = corpus
            .join("hierarchy")
            .join(format!("{}.json", catalog.entries[i].mst));
        if path.exists() {
            let raw = fs::read(path)?;
            let payload = match crate::compare::mcp_payload(&raw) {
                Ok(v) => v,
                Err(_) => serde_json::from_slice::<Value>(&raw)?,
            };
            if let Some(root) = payload.get("체계") {
                let mut candidates = Vec::new();
                hierarchy_children(root, kind, &mut candidates);
                let resolved = match candidates.as_slice() {
                    [row] => {
                        let name = row["법령"].as_str().unwrap_or("");
                        let mst = row["mst"]
                            .as_str()
                            .map(str::to_owned)
                            .or_else(|| row["mst"].as_u64().map(|n| n.to_string()));
                        let ef = row["시행일자"]
                            .as_str()
                            .unwrap_or("")
                            .replace(['-', '.', ' '], "");
                        mst.and_then(|m| catalog.versions.get(&(m, ef)).copied())
                            .map_or_else(|| catalog.name(name), Ok)
                    }
                    [] => Err("name_unknown"),
                    _ => Err("ambiguous"),
                };
                return Ok((resolved, "hierarchy".into()));
            } else if payload.get("결과").and_then(Value::as_str) != Some("체계도 없음") {
                return Err("missing hierarchy 체계".into());
            }
        }
    }
    let suffix = if kind == "대통령령" {
        " 시행령"
    } else {
        " 시행규칙"
    };
    Ok((catalog.name(&format!("{base}{suffix}")), "name".into()))
}
fn target_law(
    catalog: &Catalog,
    source: usize,
    c: &Citation,
    aliases: &BTreeMap<String, BTreeSet<String>>,
    corpus: &Path,
) -> Result<(std::result::Result<usize, &'static str>, Option<String>)> {
    let Some(name) = c.target.law.as_deref() else {
        return Ok((Ok(source), None));
    };
    if c.kind == "delegation" || matches!(name, "대통령령" | "시행규칙") {
        let (index, via) = delegation_target(catalog, source, name, corpus)?;
        return Ok((index, Some(via)));
    }
    if matches!(name, "법" | "영") {
        if let Some(names) = aliases.get(name) {
            if names.len() == 1
                && let Some(n) = names.first()
                && let Ok(idx) = catalog.name(n)
            {
                return Ok((Ok(idx), None));
            }
            if names.len() > 1 {
                let resolved: Vec<usize> =
                    names.iter().filter_map(|n| catalog.name(n).ok()).collect();
                if resolved.len() == 1 {
                    return Ok((Ok(resolved[0]), None));
                }
            }
        }
        let src_name = &catalog.entries[source].name;
        let base = references::base_name(src_name);
        if name == "법"
            && base != src_name
            && let Ok(parent) = catalog.name(base)
        {
            return Ok((Ok(parent), None));
        }
        if name == "영"
            && src_name.ends_with(" 시행규칙")
            && let Ok(decree) = catalog.name(&format!("{base} 시행령"))
        {
            return Ok((Ok(decree), None));
        }
        return Ok((Err("ambiguous"), None));
    }
    // An alias this law defines (`(이하 “임용령”이라 한다)`) names that law.
    if let Some(names) = aliases.get(name) {
        let index = match names.iter().collect::<Vec<_>>().as_slice() {
            [n] => catalog.name(n),
            _ => Err("ambiguous"),
        };
        return Ok((index, None));
    }
    Ok((catalog.name(name), None))
}
fn number_order(s: &str) -> Option<(u32, u32)> {
    let (base, branch) = s.split_once('_').map_or((s, "0"), |(a, b)| (a, b));
    Some((base.parse().ok()?, branch.parse().ok()?))
}
type LocationParts = (Option<String>, Option<String>);
fn range(
    c: &Citation,
    inventory: Option<&Inventory>,
) -> std::result::Result<Vec<LocationParts>, &'static str> {
    let start = (c.target.key.clone(), c.target.path.clone());
    let Some(last) = &c.range_end else {
        return Ok(vec![start]);
    };
    let (Some(a), Some(p), Some(b), Some(q)) =
        (&c.target.key, &c.target.path, &last.key, &last.path)
    else {
        return Err("ambiguous");
    };
    if c.target.law != last.law {
        return Err("ambiguous");
    }
    let mut result = BTreeSet::new();
    if p.is_empty() && q.is_empty() {
        let (Some(lo), Some(hi)) = (number_order(a), number_order(b)) else {
            return Err("ambiguous");
        };
        if lo > hi {
            return Err("ambiguous");
        }
        if let Some(inv) = inventory {
            for k in inv.by_key.keys() {
                if number_order(k).is_some_and(|n| lo < n && n < hi) && !inv.inactive(k, "") {
                    result.insert((Some(k.clone()), Some(String::new())));
                }
            }
        }
    } else if a == b && !p.is_empty() && !q.is_empty() {
        let (parent, pn) = p.rsplit_once('/').unwrap_or(("", p));
        let (parent2, qn) = q.rsplit_once('/').unwrap_or(("", q));
        let (Some(lo), Some(hi)) = (number_order(pn), number_order(qn)) else {
            return Err("ambiguous");
        };
        if parent != parent2 || lo > hi {
            return Err("ambiguous");
        }
        if let Some(inv) = inventory
            && let Some(paths) = inv.by_key.get(a)
        {
            for k in paths.keys().filter(|x| !x.is_empty()) {
                let (par, n) = k.rsplit_once('/').unwrap_or(("", k));
                if par == parent
                    && number_order(n).is_some_and(|n| lo < n && n < hi)
                    && !inv.inactive(a, k)
                {
                    result.insert((Some(a.clone()), Some(k.clone())));
                }
            }
        }
    } else {
        return Err("ambiguous");
    }
    result.insert(start);
    result.insert((last.key.clone(), last.path.clone()));
    Ok(result.into_iter().collect())
}
fn sort_edges(rows: &mut [Value]) {
    rows.sort_by(|a, b| {
        (
            a["from"].as_str(),
            a["to"].as_str(),
            a["span"][0].as_u64(),
            a["span"][1].as_u64(),
            a["kind"].as_str(),
        )
            .cmp(&(
                b["from"].as_str(),
                b["to"].as_str(),
                b["span"][0].as_u64(),
                b["span"][1].as_u64(),
                b["kind"].as_str(),
            ))
    });
}
fn edge(
    c: &Citation,
    source_id: &str,
    source: usize,
    cat: &Catalog,
    aliases: &BTreeMap<String, BTreeSet<String>>,
    corpus: &Path,
) -> Result<Vec<Value>> {
    let (target, via) = target_law(cat, source, c, aliases, corpus)?;
    let entry = target.ok().map(|i| &cat.entries[i]);
    let base_reason = c
        .reason
        .clone()
        .or_else(|| target.err().map(str::to_owned))
        .or_else(|| {
            entry
                .filter(|e| e.meta.is_none())
                .map(|_| "not_fetched".to_owned())
        });
    let expanded = range(c, entry.map(|e| &e.inventory));
    let reason = base_reason.or_else(|| expanded.as_ref().err().map(|r| (*r).to_owned()));
    let locations =
        expanded.unwrap_or_else(|_| vec![(c.target.key.clone(), c.target.path.clone())]);
    let mut rows = Vec::new();
    for (key, path) in locations {
        let law = entry
            .and_then(|e| e.meta.as_ref())
            .and_then(|m| m["id"].as_str());
        let actual = entry.and_then(|e| e.inventory.actual(key.as_deref()?, path.as_deref()?));
        let pending = entry.is_some_and(|e| {
            e.inventory
                .pending(key.as_deref().unwrap_or(""), path.as_deref().unwrap_or(""))
        });
        let img_parent = actual.is_none()
            && entry.is_some_and(|e| {
                key.as_deref()
                    .zip(path.as_deref())
                    .filter(|(_, p)| !p.is_empty())
                    .is_some_and(|(k, p)| e.inventory.ancestor_has_image(k, p))
            });
        let reason = reason
            .clone()
            .or_else(|| pending.then(|| "not_yet".to_owned()))
            .or_else(|| img_parent.then(|| "outside_corpus".to_owned()));
        let to = law.map(|id| match (&key, &path) {
            (Some(k), Some(p)) => actual.map(|a| a.0.clone()).unwrap_or_else(|| {
                if p.is_empty() {
                    format!("{id}#{k}")
                } else {
                    format!("{id}#{k}-{}", p.replace('/', "-"))
                }
            }),
            _ => id.to_owned(),
        });
        let kind = match c.kind.as_str() {
            "delegation" | "junyong" => c.kind.as_str(),
            _ if target == Ok(source) => "reference",
            _ => "external_reference",
        };
        let label = if c.range_end.is_some() {
            format!(
                "{}#{}{}{}",
                entry
                    .map(|e| e.name.as_str())
                    .or(c.target.law.as_deref())
                    .unwrap_or(""),
                key.as_deref().unwrap_or(""),
                if path.as_deref().is_some_and(|p| !p.is_empty()) {
                    "/"
                } else {
                    ""
                },
                path.as_deref().unwrap_or("")
            )
        } else {
            c.evidence.clone()
        };
        let mut row = json!({"from":source_id,"to":to,"kind":kind,"evidence":c.evidence,
            "resolved":reason.is_none() && law.is_some() && (key.is_none() || actual.is_some()),
            "target_label":label,"target_law":law,"target_key":key,"target_path":path,"span":c.span});
        if let Some(e) = entry {
            row["target_mst"] = json!(e.mst);
            row["target_ef_yd"] = json!(e.ef);
        }
        if let Some(v) = via.as_ref() {
            row["via"] = json!(v);
        }
        if c.inherited {
            row["inherited"] = json!(true);
        }
        if let Some(r) = reason {
            row["reason"] = json!(r);
        }
        rows.push(row);
    }
    Ok(rows)
}
pub fn run(corpus: &Path, list: &Path, out: &Path) -> Result<()> {
    let mut cat = Catalog::new(list)?;
    let mut found = BTreeSet::new();
    // Parse every downloaded version listed in S1 inventory. A missing download
    // stays in the name catalog and cannot become a false dangling reference.
    for e in &mut cat.entries {
        let file = corpus.join("web").join(format!("{}_{}.html", e.mst, e.ef));
        if !file.is_file() {
            continue;
        }
        let mut p = parse::parse_file(&file, &e.kind, &e.mst, &e.ef)?;
        let id = field(&p.meta, "id")?.to_owned();
        if !found.insert(id.clone()) {
            return Err(format!("duplicate fetched version identity {id}").into());
        }
        if field(&p.meta, "law_name")? != e.name {
            return Err(format!("list/HTML law name mismatch: {}", e.name).into());
        }
        mark_status(&mut p.nodes, &e.ef);
        e.inventory = Inventory::from_nodes(&p.nodes);
        let dir = law_dir(out, &p.meta)?;
        write_jsonl(&dir.join("nodes.jsonl"), &p.nodes)?;
        p.diagnostics.sort_by_key(|d| d["p_index"].as_u64());
        write_jsonl(&dir.join("diagnostics.jsonl"), &p.diagnostics)?;
        e.meta = Some(p.meta);
    }
    let mut indexes: Vec<_> = cat
        .entries
        .iter()
        .enumerate()
        .filter_map(|(i, e)| e.meta.as_ref().map(|_| i))
        .collect();
    indexes.sort_by_key(|i| {
        cat.entries[*i]
            .meta
            .as_ref()
            .and_then(|m| m["id"].as_str())
            .unwrap_or("")
    });
    if indexes.is_empty() {
        return Err("no listed HTML files in corpus".into());
    }
    let mut laws = Vec::new();
    for i in indexes {
        let e = &cat.entries[i];
        let mut meta = e.meta.clone().ok_or("missing parsed metadata")?;
        let dir = law_dir(out, &meta)?;
        let mut nodes = read_rows(&dir.join("nodes.jsonl"))?;
        let aliases = alias_definitions(&nodes);
        let scoped_aliases = scoped_alias_definitions(&nodes);
        // Document order preserves relative citations across adjacent nodes.
        nodes.sort_by(|a, b| {
            (a["source"]["p_index"].as_u64(), a["id"].as_str())
                .cmp(&(b["source"]["p_index"].as_u64(), b["id"].as_str()))
        });
        let mut edges = Vec::new();
        let mut scope = references::Scope::default();
        let mut prev_art = String::new();
        for n in &nodes {
            let id = field(n, "id")?;
            let Some((art, key, path)) = location(id) else {
                continue;
            };
            if art != prev_art {
                scope = references::Scope::default();
                prev_art = art;
            }
            if matches!(status(n), "deleted" | "moved" | "notYet") {
                continue;
            }
            let words = field(n, "text")?;
            // Only scan the title of an article head: its body is also in paragraph 0.
            let (words, offset) = if n["kind"] == "article" {
                let title = n["title"].as_str().unwrap_or("");
                if title.is_empty() {
                    continue;
                }
                let Some(offset) = words.find(title) else {
                    continue;
                };
                (title, offset)
            } else {
                (words, 0)
            };
            let local_overrides: Vec<(&str, &str)> = scoped_aliases
                .iter()
                .filter(|(sk, sp, _, _)| sk == &key && path_in_scope(&path, sp))
                .map(|(_, _, a, t)| (a.as_str(), t.as_str()))
                .collect();
            let effective_aliases;
            let active_aliases = if local_overrides.is_empty() {
                &aliases
            } else {
                effective_aliases = {
                    let mut m = aliases.clone();
                    for (a, t) in &local_overrides {
                        let mut set = BTreeSet::new();
                        set.insert((*t).to_owned());
                        m.insert((*a).to_owned(), set);
                    }
                    m
                };
                &effective_aliases
            };
            let known = |name: &str| {
                cat.norm.contains_key(&references::normalize_name(name))
                    || active_aliases.contains_key(name)
            };
            for mut c in references::extract_scoped(words, &key, &path, &mut scope, &known) {
                c.span[0] += offset;
                c.span[1] += offset;
                edges.extend(edge(&c, id, i, &cat, active_aliases, corpus)?);
            }
        }
        sort_edges(&mut edges);
        let unresolved: Vec<_> = edges
            .iter()
            .filter(|e| e.get("reason").is_some())
            .cloned()
            .collect();
        meta["edges"] = json!(edges.len());
        meta["unresolved"] = json!(unresolved.len());
        write_jsonl(&dir.join("edges.jsonl"), &edges)?;
        write_jsonl(&dir.join("unresolved.jsonl"), &unresolved)?;
        write_json(&dir.join("meta.json"), &meta)?;
        laws.push(meta);
    }
    write_jsonl(&out.join("laws.jsonl"), &laws)
}
#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn inventory_range_and_pending() -> Result<()> {
        let inv = Inventory::from_nodes(&[
            json!({"id":"KR:act:1:20261210#1"}),
            json!({"id":"KR:act:1:20261210#1_2"}),
            json!({"id":"KR:act:1:20261210#3"}),
        ]);
        let cs = references::extract("제1조부터 제3조까지", "4", "1");
        let r = range(&cs[0], Some(&inv))?;
        assert_eq!(
            r.iter().map(|(k, _)| k.as_deref()).collect::<Vec<_>>(),
            [Some("1"), Some("1_2"), Some("3")]
        );
        assert!(outside("서울특별시 조례"));
        assert!(!outside("이름모를법"));
        assert!(pending_marker("[시행일: 2027. 1. 2.]", "20261210"));
        assert!(!pending_marker("[시행일: 2026. 1. 2.]", "20261210"));
        Ok(())
    }
    #[test]
    fn alias_def() {
        let n = json!({"id":"KR:decree:2:20261210#1-0","text":"「시험법」(이하 “법”이라 한다)과 「시험법 시행령」(이하 \"영\"이라 한다)"});
        let a = alias_definitions(&[n]);
        assert_eq!(a["법"].first().map(String::as_str), Some("시험법"));
        assert_eq!(a["영"].first().map(String::as_str), Some("시험법 시행령"));
    }
}
