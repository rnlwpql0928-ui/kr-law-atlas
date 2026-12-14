use crate::{
    Reader, Result,
    config::Config,
    graph::{Graph, art_id},
};
use serde::{Deserialize, Serialize};
use std::{
    collections::{BTreeMap, BTreeSet},
    path::{Path, PathBuf},
};
#[derive(Clone, Deserialize)]
pub struct Slot {
    pub node: String,
    pub status: String,
    pub lean: Vec<String>,
    pub reason: String,
}
#[derive(Clone, Deserialize)]
pub struct Definition {
    pub lean_name: String,
    pub nodes: Vec<String>,
    pub quote: String,
}
#[derive(Clone, Deserialize)]
pub struct Assumption {
    pub lean_name: String,
    pub node: String,
    pub what: String,
}
#[derive(Clone, Deserialize)]
pub struct FieldSpan {
    pub field: String,
    pub node: String,
    pub span: String,
}
#[derive(Clone, Deserialize)]
pub struct Review {
    #[serde(rename = "type")]
    pub kind: String,
    pub status: String,
    pub nodes: Vec<String>,
    pub quotes: Vec<String>,
    #[serde(default)]
    pub lean_names: Vec<String>,
    #[serde(default)]
    pub found_by: Option<serde_json::Value>,
}
#[derive(Deserialize)]
pub struct Source {
    pub lean_file: PathBuf,
    pub namespace: String,
    pub slots: Vec<Slot>,
    #[serde(default)]
    pub definitions: Vec<Definition>,
    #[serde(default)]
    pub assumptions: Vec<Assumption>,
    #[serde(default)]
    pub field_spans: Vec<FieldSpan>,
    #[serde(default)]
    pub review_queue: Vec<Review>,
}
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum ExampleKind {
    Positive,
    Negative,
    Value,
}
#[derive(Clone, Debug)]
pub struct Example {
    pub code: String,
    pub value: String,
    pub kind: ExampleKind,
}
#[derive(Clone, Debug)]
pub struct Declaration {
    pub kind: String,
    pub code: String,
    pub examples: Vec<Example>,
}
#[derive(Default)]
pub struct Parsed {
    pub declarations: BTreeMap<String, Declaration>,
    pub namespaces: BTreeSet<String>,
    pub skipped_examples: usize,
}
pub fn parse(text: &str) -> Parsed {
    let mut out = Parsed::default();
    let mut blocks = Vec::new();
    let mut block = String::new();
    let mut comments = String::new();
    let mut in_comment = 0usize;
    for line in text.lines() {
        let trim = line.trim_start();
        if in_comment > 0 || trim.starts_with("/-") {
            if in_comment == 0 && !line.starts_with(char::is_whitespace) && !block.is_empty() {
                blocks.push(std::mem::take(&mut block));
            }
            let opens = line.matches("/-").count();
            let closes = line.matches("-/").count();
            in_comment = (in_comment + opens).saturating_sub(closes);
            continue;
        }
        if line.starts_with("--") {
            if !block.is_empty() {
                blocks.push(std::mem::take(&mut block));
            }
            comments.push_str(line);
            comments.push('\n');
            continue;
        }
        if !line.is_empty()
            && !line.starts_with(char::is_whitespace)
            && !line.starts_with("--")
            && !block.is_empty()
        {
            blocks.push(std::mem::take(&mut block));
        }
        if !block.is_empty() {
            block.push('\n');
        } else if !line.trim().is_empty() {
            block.push_str(&std::mem::take(&mut comments));
        }
        if !block.is_empty() || !line.trim().is_empty() {
            block.push_str(line);
        }
    }
    if !block.is_empty() {
        blocks.push(block);
    }
    let mut examples = Vec::new();
    for block in blocks {
        let mut words = block
            .lines()
            .filter(|line| !line.starts_with("--"))
            .flat_map(str::split_whitespace);
        match words.next() {
            Some("namespace") => {
                if let Some(n) = words.next() {
                    out.namespaces.insert(n.to_owned());
                }
            }
            Some(
                kind @ ("def" | "structure" | "inductive" | "abbrev" | "theorem" | "instance"),
            ) => {
                if let Some(name) = words.next() {
                    let name = name.trim_end_matches(':');
                    if !name.is_empty() {
                        out.declarations.insert(
                            name.to_owned(),
                            Declaration {
                                kind: kind.into(),
                                code: block.trim_end().to_owned(),
                                examples: Vec::new(),
                            },
                        );
                    }
                }
            }
            Some("example") => examples.push(block),
            _ => {}
        }
    }
    for block in examples {
        let flat = block
            .lines()
            .map(|line| line.split_once("--").map_or(line, |(code, _)| code))
            .flat_map(str::split_whitespace)
            .collect::<Vec<_>>()
            .join(" ");
        let parsed = flat
            .strip_prefix("example : ")
            .and_then(|s| s.strip_suffix(" := by decide"))
            .and_then(|s| s.rsplit_once(" = "));
        if let Some((left, right)) = parsed {
            let name = left
                .chars()
                .take_while(|c| c.is_ascii_alphanumeric() || matches!(c, '_' | '.' | '\''))
                .collect::<String>();
            if name.starts_with(|c: char| c.is_ascii_alphabetic() || c == '_')
                && let Some(d) = lookup_mut(&mut out.declarations, &name)
            {
                d.examples.push(Example {
                    code: format!("{left} = {right}"),
                    value: right.into(),
                    kind: match right {
                        "true" => ExampleKind::Positive,
                        "false" => ExampleKind::Negative,
                        _ => ExampleKind::Value,
                    },
                });
                continue;
            }
        }
        out.skipped_examples += 1;
    }
    out
}
fn lookup_mut<'a>(
    map: &'a mut BTreeMap<String, Declaration>,
    name: &str,
) -> Option<&'a mut Declaration> {
    if map.contains_key(name) {
        return map.get_mut(name);
    }
    map.get_mut(name.split('.').next()?)
}
pub fn lookup<'a>(
    map: &'a BTreeMap<String, Declaration>,
    name: &str,
) -> Option<(&'a str, &'a Declaration)> {
    map.get_key_value(name)
        .or_else(|| map.get_key_value(name.split('.').next()?))
        .map(|(n, d)| (n.as_str(), d))
}
#[derive(Clone)]
pub struct ReviewEntry {
    pub review: Review,
    pub files: BTreeSet<String>,
}
#[derive(Default, Serialize)]
pub struct Crosscheck {
    pub files: BTreeMap<String, usize>,
    pub total: usize,
    pub duplicates: usize,
    pub laws: BTreeMap<String, usize>,
    pub progress: BTreeMap<String, usize>,
    pub differences: BTreeMap<String, (usize, usize)>,
    #[serde(skip_serializing_if = "Vec::is_empty")]
    pub skipped_unpromoted: Vec<String>,
    #[serde(skip_serializing_if = "BTreeMap::is_empty")]
    pub l3_laws: BTreeMap<String, usize>,
    #[serde(skip_serializing_if = "BTreeMap::is_empty")]
    pub l3_progress: BTreeMap<String, usize>,
    #[serde(skip_serializing_if = "BTreeMap::is_empty")]
    pub l3_differences: BTreeMap<String, (usize, usize)>,
}
pub struct Lean {
    pub sources: Vec<(String, Source)>,
    pub files: BTreeMap<String, Parsed>,
    pub resolved: BTreeMap<(usize, String), (String, String)>,
    pub slots: BTreeMap<String, Vec<(usize, usize)>>,
    pub reviews: Vec<ReviewEntry>,
    pub review_by_article: BTreeMap<String, Vec<usize>>,
    pub crosscheck: Crosscheck,
}
pub fn l3(status: &str) -> bool {
    matches!(
        status,
        "direct" | "fact_input" | "computed_input" | "open_predicate"
    )
}
pub fn translated(status: &str) -> bool {
    l3(status) || status == "value"
}
fn strip_lean_comments(text: &str) -> String {
    let mut cleaned = String::with_capacity(text.len());
    let mut i = 0usize;
    let mut depth = 0usize;
    while i < text.len() {
        let rest = &text[i..];
        if depth > 0 {
            if rest.starts_with("/-") {
                depth += 1;
                i += 2;
            } else if rest.starts_with("-/") {
                depth -= 1;
                i += 2;
            } else if rest.starts_with('\n') {
                cleaned.push('\n');
                i += 1;
            } else {
                i += rest.chars().next().map_or(1, char::len_utf8);
            }
        } else if rest.starts_with("/-") {
            depth = 1;
            cleaned.push(' ');
            i += 2;
        } else if rest.starts_with("--") {
            match rest.find('\n') {
                Some(nl) => i += nl,
                None => break,
            }
        } else {
            let ch = rest.chars().next().unwrap();
            cleaned.push(ch);
            i += ch.len_utf8();
        }
    }
    cleaned
}
fn imported_modules(text: &str) -> Vec<String> {
    let mut out = Vec::new();
    for line in strip_lean_comments(text).lines() {
        let line = line.trim();
        if let Some(rest) = line.strip_prefix("import")
            && rest.starts_with(char::is_whitespace)
            && let Some(module) = rest.split_whitespace().next()
            && !module.is_empty()
        {
            out.push(module.to_owned());
        }
    }
    out
}
fn promoted_files(
    r: &mut Reader,
    c: &Config,
    lean_root: &Path,
) -> Result<Option<BTreeSet<String>>> {
    let entry = match &c.lean_entry {
        Some(rel) => {
            let p = r.root.join(rel);
            if !p.exists() {
                return Err(r.fail(&p, 1, "Lean 진입 파일 없음"));
            }
            r.checked_path(&p)?
        }
        None => {
            let p = lean_root.join("LawSlice.lean");
            if !p.exists() {
                return Ok(None);
            }
            r.checked_path(&p)?
        }
    };
    let mut allowed = BTreeSet::new();
    let mut queue = std::collections::VecDeque::from([entry]);
    let mut seen = BTreeSet::new();
    while let Some(path) = queue.pop_front() {
        let key = r.name(&path);
        if !seen.insert(key.clone()) {
            continue;
        }
        allowed.insert(key);
        let text = r.text(&path)?;
        for module in imported_modules(&text) {
            let rel = format!("{}.lean", module.replace('.', "/"));
            let candidate = lean_root.join(&rel);
            if candidate.exists() {
                queue.push_back(r.checked_path(&candidate)?);
            }
        }
    }
    Ok(Some(allowed))
}
fn parse_tier_count(cell: &str, label: &str) -> std::result::Result<Option<usize>, String> {
    let mut found = None;
    for part in cell.split(';') {
        let part = part.trim();
        let Some(rest) = part.strip_prefix(label) else {
            continue;
        };
        if rest.starts_with(|c: char| c.is_ascii_alphanumeric() || c == '_') {
            continue;
        }
        if !rest.starts_with(char::is_whitespace) {
            return Err(format!("{label} 깊이 등급 형식 오류: {part}"));
        }
        if found.is_some() {
            return Err(format!("{label} 깊이 등급 중복: {part}"));
        }
        let Some((num, den)) = rest.trim().split_once('/') else {
            return Err(format!("{label} 깊이 등급 형식 오류: {part}"));
        };
        let (Ok(count), Ok(total)) = (num.trim().parse::<usize>(), den.trim().parse::<usize>())
        else {
            return Err(format!("{label} 깊이 등급 숫자 오류: {part}"));
        };
        if total == 0 || count > total {
            return Err(format!("{label} 깊이 등급 범위 오류: {part}"));
        }
        found = Some(count);
    }
    Ok(found)
}
fn collect_lean(r: &Reader, dir: &Path, files: &mut Vec<PathBuf>) -> Result<()> {
    for p in r.entries(dir)? {
        if p.is_dir() && p.file_name().is_some_and(|n| n != "Alt") {
            collect_lean(r, &p, files)?;
        } else if p.extension().is_some_and(|e| e == "lean") {
            files.push(p);
        }
    }
    Ok(())
}
pub fn load(r: &mut Reader, c: &Config, g: &Graph, warnings: &mut Vec<String>) -> Result<Lean> {
    let source_dir = r.root.join(&c.lean_sources);
    let lean_root = r.root.join(&c.lean_root);
    let mut result = Lean {
        sources: Vec::new(),
        files: BTreeMap::new(),
        resolved: BTreeMap::new(),
        slots: BTreeMap::new(),
        reviews: Vec::new(),
        review_by_article: BTreeMap::new(),
        crosscheck: Crosscheck::default(),
    };
    let promoted = promoted_files(r, c, &lean_root)?;
    let mut paths = Vec::new();
    collect_lean(r, &lean_root, &mut paths)?;
    for p in paths {
        let key = r.name(&p);
        if let Some(allowed) = &promoted
            && !allowed.contains(&key)
        {
            continue;
        }
        let parsed = parse(&r.text(&p)?);
        if parsed.skipped_examples > 0 {
            warnings.push(format!(
                "{key}: 해석하지 않은 예시 {}개",
                parsed.skipped_examples
            ));
        }
        result.files.insert(key, parsed);
    }
    let mut review_map = BTreeMap::<(String, Vec<String>), ReviewEntry>::new();
    let mut missing = Vec::new();
    for p in r.entries(&source_dir)?.into_iter().filter(|p| {
        p.file_name()
            .is_some_and(|n| n.to_string_lossy().ends_with(".sources.json"))
    }) {
        let source: Source = r.json(&p)?;
        let file = r.name(&r.checked_path(&lean_root.join(&source.lean_file))?);
        if let Some(allowed) = &promoted
            && !allowed.contains(&file)
        {
            result.crosscheck.skipped_unpromoted.push(r.name(&p));
            continue;
        }
        let local = result
            .files
            .get(&file)
            .ok_or_else(|| r.fail(&p, 1, format!("Lean 파일 없음: {file}")))?;
        let idx = result.sources.len();
        let names = source
            .slots
            .iter()
            .flat_map(|s| s.lean.iter())
            .chain(source.definitions.iter().map(|d| &d.lean_name))
            .chain(source.assumptions.iter().map(|a| &a.lean_name))
            .chain(source.review_queue.iter().flat_map(|q| q.lean_names.iter()))
            .collect::<BTreeSet<_>>();
        for name in names {
            let prefix = format!("{}.", source.namespace);
            let local_name = name.strip_prefix(&prefix).unwrap_or(name);
            let found = lookup(&local.declarations, local_name)
                .map(|(n, _)| (file.clone(), n.to_owned()))
                .or_else(|| {
                    result.files.iter().find_map(|(f, p)| {
                        p.namespaces
                            .iter()
                            .filter_map(|ns| {
                                name.strip_prefix(ns).and_then(|s| s.strip_prefix('.'))
                            })
                            .find_map(|n| {
                                lookup(&p.declarations, n).map(|(n, _)| (f.clone(), n.to_owned()))
                            })
                    })
                });
            if let Some(found) = found {
                result.resolved.insert((idx, name.clone()), found);
            } else {
                missing.push(format!("{}: {name}", r.name(&p)));
            }
        }
        for (i, slot) in source.slots.iter().enumerate() {
            if !g.nodes.contains_key(&slot.node) {
                warnings.push(format!(
                    "{}: 현재 그래프에 없는 자리 {}",
                    r.name(&p),
                    slot.node
                ));
            }
            result
                .slots
                .entry(slot.node.clone())
                .or_default()
                .push((idx, i));
        }
        let path = r.name(&p);
        result
            .crosscheck
            .files
            .insert(path.clone(), source.review_queue.len());
        result.crosscheck.total += source.review_queue.len();
        for review in &source.review_queue {
            let mut nodes = review.nodes.clone();
            nodes.sort();
            nodes.dedup();
            review_map
                .entry((review.kind.clone(), nodes))
                .and_modify(|x| {
                    x.files.insert(path.clone());
                })
                .or_insert_with(|| ReviewEntry {
                    review: review.clone(),
                    files: BTreeSet::from([path.clone()]),
                });
        }
        result.sources.push((path, source));
    }
    if !missing.is_empty() {
        return Err(crate::error(
            &missing[0],
            1,
            format!("Lean 선언 없음:\n{}", missing.join("\n")),
        ));
    }
    result.reviews = review_map.into_values().collect();
    result.reviews.sort_by_key(|r| {
        let mut nodes = r
            .review
            .nodes
            .iter()
            .map(|id| {
                (
                    id.split(':').nth(2).unwrap_or("").to_owned(),
                    crate::graph::number_key(id),
                )
            })
            .collect::<Vec<_>>();
        nodes.sort();
        (nodes, r.review.kind.clone())
    });
    result.crosscheck.duplicates = result.crosscheck.total - result.reviews.len();
    for (i, entry) in result.reviews.iter().enumerate() {
        let arts = entry
            .review
            .nodes
            .iter()
            .filter_map(|n| art_id(n))
            .collect::<BTreeSet<_>>();
        let mut laws = BTreeSet::new();
        for a in arts {
            result
                .review_by_article
                .entry(a.into())
                .or_default()
                .push(i);
            if let Some(art) = g.articles.get(a) {
                laws.insert(art.law.clone());
            }
        }
        for law in laws {
            *result.crosscheck.laws.entry(law).or_default() += 1;
        }
    }
    let path = r.root.join(&c.progress_csv);
    let text = r.text(&path)?;
    let mut lines = text.lines();
    let header = lines
        .next()
        .ok_or_else(|| r.fail(&path, 1, "진행표 비어 있음"))?;
    let cols = csv_row(header);
    let id = cols
        .iter()
        .position(|s| s.trim_start_matches('\u{feff}') == "법령ID")
        .ok_or_else(|| r.fail(&path, 1, "법령ID 칸 없음"))?;
    let review = cols
        .iter()
        .position(|s| s == "검토 대기 건 수")
        .ok_or_else(|| r.fail(&path, 1, "검토 대기 건 수 칸 없음"))?;
    let depth_col = cols.iter().position(|s| s == "깊이 등급");
    let mut l2_progress = BTreeMap::<String, usize>::new();
    for (i, line) in lines.enumerate().filter(|(_, s)| !s.trim().is_empty()) {
        let row = csv_row(line);
        let law = row
            .get(id)
            .ok_or_else(|| r.fail(&path, i + 2, "법령ID 없음"))?;
        let count = row
            .get(review)
            .and_then(|s| s.parse::<usize>().ok())
            .ok_or_else(|| r.fail(&path, i + 2, "검토 대기 건 수 오류"))?;
        result.crosscheck.progress.insert(law.clone(), count);
        if let Some(cell) = depth_col.and_then(|col| row.get(col)) {
            if let Some(l3_count) =
                parse_tier_count(cell, "L3").map_err(|msg| r.fail(&path, i + 2, msg))?
            {
                result.crosscheck.l3_progress.insert(law.clone(), l3_count);
            }
            if let Some(l2_count) =
                parse_tier_count(cell, "L2").map_err(|msg| r.fail(&path, i + 2, msg))?
            {
                l2_progress.insert(law.clone(), l2_count);
            }
        }
    }
    let mut actual_l2 = BTreeMap::<String, usize>::new();
    for (law, arts) in &g.law_articles {
        let mut l3_total = 0usize;
        let mut l2_total = 0usize;
        for art in arts {
            if let Some(article) = g.articles.get(art) {
                for node in &article.nodes {
                    let mut has_l3 = false;
                    let mut has_value = false;
                    for slot in result.slots_for(node) {
                        if l3(&slot.status) {
                            has_l3 = true;
                        } else if slot.status == "value" {
                            has_value = true;
                        }
                    }
                    if has_l3 {
                        l3_total += 1;
                    } else if has_value {
                        l2_total += 1;
                    }
                }
            }
        }
        result.crosscheck.l3_laws.insert(law.clone(), l3_total);
        actual_l2.insert(law.clone(), l2_total);
    }
    for law in g.laws.keys() {
        let actual = *result.crosscheck.laws.entry(law.clone()).or_default();
        let expected = result.crosscheck.progress.get(law).copied().unwrap_or(0);
        if actual != expected {
            result
                .crosscheck
                .differences
                .insert(law.clone(), (actual, expected));
            warnings.push(format!(
                "검토 대기 건 수 차이 {law}: 자료 {actual}, 진행표 {expected}"
            ));
        }
        if let Some(&expected_l3) = result.crosscheck.l3_progress.get(law) {
            let actual_l3 = result.crosscheck.l3_laws.get(law).copied().unwrap_or(0);
            if actual_l3 != expected_l3 {
                result
                    .crosscheck
                    .l3_differences
                    .insert(law.clone(), (actual_l3, expected_l3));
                warnings.push(format!(
                    "L3 옮긴 자리 수 차이 {law}: 자료 {actual_l3}, 진행표 {expected_l3}"
                ));
            }
        }
        if let Some(&expected_l2) = l2_progress.get(law) {
            let actual_l2 = actual_l2.get(law).copied().unwrap_or(0);
            if actual_l2 != expected_l2 {
                warnings.push(format!(
                    "L2 값만 자리 수 차이 {law}: 자료 {actual_l2}, 진행표 {expected_l2}"
                ));
            }
        }
    }
    Ok(result)
}
fn csv_row(line: &str) -> Vec<String> {
    let mut out = Vec::new();
    let mut field = String::new();
    let mut quoted = false;
    let mut chars = line.chars().peekable();
    while let Some(c) = chars.next() {
        match c {
            '"' if quoted && chars.peek() == Some(&'"') => {
                chars.next();
                field.push('"');
            }
            '"' => quoted = !quoted,
            ',' if !quoted => out.push(std::mem::take(&mut field)),
            _ => field.push(c),
        }
    }
    out.push(field);
    out
}
impl Lean {
    pub fn slots_for(&self, node: &str) -> impl Iterator<Item = &Slot> {
        self.slots
            .get(node)
            .into_iter()
            .flatten()
            .filter_map(|(i, j)| self.sources.get(*i)?.1.slots.get(*j))
    }
    pub fn count(&self, nodes: &[String]) -> (usize, usize) {
        let mut all = 0;
        let mut translated_count = 0;
        for n in nodes {
            let mut slots = self.slots_for(n).peekable();
            if slots.peek().is_some() {
                all += 1;
                if slots.any(|s| translated(&s.status)) {
                    translated_count += 1;
                }
            }
        }
        (translated_count, all)
    }
    pub fn review_ids(&self, article: &str) -> &[usize] {
        self.review_by_article
            .get(article)
            .map_or(&[], Vec::as_slice)
    }
}
