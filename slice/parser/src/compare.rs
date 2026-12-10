use crate::parse::article_prefix;
use crate::*;
use serde_json::Value;
use std::collections::{BTreeMap, BTreeSet};

pub struct Report {
    pub summary: String,
    pub csv: String,
}

fn csv_row(fields: &[&str]) -> String {
    let values: Vec<_> = fields
        .iter()
        .map(|s| {
            // Keep one physical line per record even for multiline node text.
            let s = s
                .replace('\\', "\\\\")
                .replace('\r', "\\r")
                .replace('\n', "\\n");
            if s.contains([',', '"']) {
                format!("\"{}\"", s.replace('"', "\"\""))
            } else {
                s
            }
        })
        .collect();
    values.join(",") + "\n"
}

type Pair = (ArticleNo, String, ArticleNo);
fn node_article(id: &str) -> Result<(&str, ArticleNo), Error> {
    let (law, rest) = id
        .split_once('#')
        .ok_or_else(|| err(format!("missing article: {id}")))?;
    let article = rest
        .split('-')
        .next()
        .ok_or_else(|| err(format!("missing article: {id}")))?;
    Ok((law, article.replace('_', "의").parse()?))
}

fn graph_pairs(graph: &Graph) -> Result<BTreeMap<Pair, bool>, Error> {
    let laws: BTreeMap<_, _> = graph.laws.iter().map(|l| (l.id.as_str(), l)).collect();
    let nodes: BTreeMap<_, _> = graph
        .nodes
        .iter()
        .map(|n| (n.id.as_str(), n.kind))
        .collect();
    let mut pairs = BTreeMap::new();
    for edge in graph
        .edges
        .iter()
        .filter(|e| e.kind == EdgeKind::Delegation)
    {
        let to = edge
            .to
            .as_deref()
            .ok_or_else(|| err(format!("delegation without target: {}", edge.from)))?;
        if !nodes.contains_key(edge.from.as_str()) || !nodes.contains_key(to) {
            return Err(err(format!(
                "delegation endpoint not found: {} -> {to}",
                edge.from
            )));
        }
        let (upper, article) = node_article(&edge.from)?;
        let (lower, lower_article) = node_article(to)?;
        let lower_id = format!("{lower}#{}", lower_article.id_part());
        let upper = laws.get(upper).ok_or_else(|| err("missing upper law"))?;
        let lower = laws.get(lower).ok_or_else(|| err("missing lower law"))?;
        if upper.tier == Tier::Act && lower.tier != Tier::Act {
            let resolved =
                edge.resolved && nodes.get(lower_id.as_str()) == Some(&NodeKind::Article);
            let entry = pairs
                .entry((article, lower.name.clone(), lower_article))
                .or_insert(false);
            *entry |= resolved;
        }
    }
    Ok(pairs)
}
fn check_three_law(graph: &Graph, three: &Value) -> Result<(), Error> {
    let act = graph
        .laws
        .iter()
        .find(|l| l.tier == Tier::Act)
        .ok_or_else(|| err("missing act"))?;
    if three.get("법령ID").is_none() && three.get("결과").and_then(Value::as_str) != Some("있음")
    {
        // Empty responses may omit the ID and contribute no pairs.
        return Ok(());
    }
    let id = string(three, "법령ID")?;
    if id != act.law_id {
        return Err(err(format!(
            "three-tier 법령ID mismatch: expected {}, got {id}",
            act.law_id
        )));
    }
    Ok(())
}

pub fn compare_directory(graph: &Graph, files: &[(String, String)]) -> Result<Report, Error> {
    if graph.schema != "law-atlas.slice.v0" {
        return Err(err("unsupported graph schema"));
    }
    let graph_set = graph_pairs(graph)?;
    let mut three_set = BTreeSet::new();
    let mut articles = BTreeSet::new();
    let mut with_pairs = BTreeSet::new();
    for (file, text) in files {
        let law_article = snapshot::number_from_file(file)?;
        if !articles.insert(law_article) {
            return Err(err(format!("duplicate three-tier article: {file}")));
        }
        let three = snapshot::envelope(text)?;
        check_three_law(graph, &three)?;
        if string(&three, "결과")? != "있음" {
            continue;
        }
        let label = three
            .pointer("/법률_조문/조문")
            .and_then(Value::as_str)
            .ok_or_else(|| err(format!("{file}: missing or invalid /법률_조문/조문")))?;
        let number = three_article_number(label).map_err(|e| err(format!("{file}: {e}")))?;
        if number != law_article {
            return Err(err(format!(
                "three-tier filename and article differ: {file}"
            )));
        }
        let lowers = three_tier_articles(&three)?;
        if !lowers.is_empty() {
            with_pairs.insert(law_article);
        }
        three_set.extend(
            lowers
                .into_iter()
                .map(|(law, lower_article)| (law_article, law, lower_article)),
        );
    }
    let law_names: BTreeSet<_> = graph.laws.iter().map(|l| l.name.as_str()).collect();
    let (mut matched, mut graph_only, mut three_only, mut outside, mut graph_unresolved) =
        (0, 0, 0, 0, 0);
    let mut csv = String::from("law_article,lower_law,lower_article,status\n");
    let pairs: BTreeSet<_> = graph_set.keys().chain(three_set.iter()).collect();
    for pair @ (article, law, lower_article) in pairs {
        let status = match (graph_set.get(pair), three_set.contains(pair)) {
            (Some(false), _) => {
                graph_unresolved += 1;
                "graph_unresolved"
            }
            (Some(true), true) => {
                matched += 1;
                "match"
            }
            (Some(true), false) => {
                graph_only += 1;
                "graph_only"
            }
            (None, true) if !law_names.contains(law.as_str()) => {
                outside += 1;
                "three_tier_only_outside_graph"
            }
            (None, true) => {
                three_only += 1;
                "three_tier_only"
            }
            (None, false) => return Err(err("invalid pair union")),
        };
        csv.push_str(&csv_row(&[
            &article.id_part(),
            law,
            &lower_article.id_part(),
            status,
        ]));
    }
    Ok(Report {
        summary: format!("three_tier_only_outside_graph={outside}\nmatch={matched} graph_only={graph_only} three_tier_only={three_only} law_articles={} with_pairs={} graph_unresolved={graph_unresolved}\n", articles.len(), with_pairs.len()),
        csv,
    })
}

fn normalized_id(id: &str) -> String {
    let (prefix, article) = id.split_once('#').map_or((id, None), |(p, a)| (p, Some(a)));
    let prefix = match prefix.rsplit_once(':') {
        Some((law, date)) if date.len() == 8 && date.bytes().all(|b| b.is_ascii_digit()) => law,
        _ => prefix,
    };
    match article {
        Some(article) => format!("{prefix}#{article}"),
        None => prefix.to_owned(),
    }
}
fn normalized_nodes(graph: &Graph) -> Result<BTreeMap<String, &Node>, Error> {
    let mut nodes = BTreeMap::new();
    for n in &graph.nodes {
        let key = normalized_id(&n.id);
        if nodes.insert(key.clone(), n).is_some() {
            return Err(err(format!("duplicate normalized node id: {key}")));
        }
    }
    Ok(nodes)
}
fn preview(s: &str) -> String {
    s.chars().take(80).collect()
}
pub fn crosscheck(a: &Graph, b: &Graph) -> Result<Report, Error> {
    let an = normalized_nodes(a)?;
    let bn = normalized_nodes(b)?;
    let ids: BTreeSet<_> = an.keys().chain(bn.keys()).collect();
    let (mut only_a, mut only_b, mut same, mut diff) = (0, 0, 0, 0);
    let mut csv = String::from("id,kind,which,text_a,text_b\n");
    for id in ids {
        let (kind, which, text_a, text_b) = match (an.get(id), bn.get(id)) {
            (Some(a), Some(b)) => {
                same += 1;
                if snapshot::normalize_text(&a.text) == snapshot::normalize_text(&b.text) {
                    continue;
                }
                diff += 1;
                (a.kind, "text_diff", a.text.as_str(), b.text.as_str())
            }
            (Some(a), None) => {
                only_a += 1;
                (a.kind, "only_a", a.text.as_str(), "")
            }
            (None, Some(b)) => {
                only_b += 1;
                (b.kind, "only_b", "", b.text.as_str())
            }
            (None, None) => return Err(err("invalid node union")),
        };
        csv.push_str(&csv_row(&[
            id,
            kind.key(),
            which,
            &preview(text_a),
            &preview(text_b),
        ]));
    }
    let count = |graph: &Graph| {
        let mut counts = BTreeMap::new();
        for e in &graph.edges {
            *counts.entry(e.kind).or_insert(0usize) += 1;
        }
        counts
    };
    let ac = count(a);
    let bc = count(b);
    let mut summary = format!("only_a={only_a} only_b={only_b} same_id={same} text_diff={diff}\n");
    summary.push_str("edges_by_kind(a/b)");
    for kind in [
        EdgeKind::Delegation,
        EdgeKind::Reference,
        EdgeKind::ExternalReference,
        EdgeKind::NoticeDelegation,
    ] {
        summary.push_str(&format!(
            " {}={}/{}",
            kind.key(),
            ac.get(&kind).copied().unwrap_or_default(),
            bc.get(&kind).copied().unwrap_or_default()
        ));
    }
    summary.push('\n');
    Ok(Report { summary, csv })
}

fn field<'a>(value: &'a Value, key: &str) -> Result<&'a Value, Error> {
    value
        .get(key)
        .ok_or_else(|| err(format!("missing JSON field {key}")))
}
fn string<'a>(value: &'a Value, key: &str) -> Result<&'a str, Error> {
    field(value, key)?
        .as_str()
        .ok_or_else(|| err(format!("invalid JSON string {key}")))
}
fn array<'a>(value: &'a Value, key: &str) -> Result<&'a Vec<Value>, Error> {
    field(value, key)?
        .as_array()
        .ok_or_else(|| err(format!("invalid JSON array {key}")))
}
fn normalized_date(s: &str) -> String {
    s.replace('-', "")
}
type ArticleSet = BTreeSet<(String, ArticleNo)>;

fn graph_delegations(graph: &Graph) -> Result<ArticleSet, Error> {
    let law_by_id: BTreeMap<_, _> = graph.laws.iter().map(|l| (l.id.as_str(), l)).collect();
    let nodes: BTreeMap<_, _> = graph.nodes.iter().map(|n| (n.id.as_str(), n)).collect();
    let mut set = BTreeSet::new();
    for edge in graph
        .edges
        .iter()
        .filter(|e| e.kind == EdgeKind::Delegation)
    {
        let to = edge
            .to
            .as_deref()
            .ok_or_else(|| err("delegation without target"))?;
        let node = nodes
            .get(to)
            .ok_or_else(|| err(format!("delegation target not found: {to}")))?;
        if node.kind != NodeKind::Article
            || !edge.resolved
            || !nodes.contains_key(edge.from.as_str())
        {
            return Err(err(format!("invalid delegation edge to {to}")));
        }
        let (law_id, article) = to
            .split_once('#')
            .ok_or_else(|| err(format!("invalid article ID {to}")))?;
        let law = law_by_id
            .get(law_id)
            .ok_or_else(|| err(format!("law not found: {law_id}")))?;
        if law.tier == Tier::Act {
            return Err(err(format!("delegation target is an act: {to}")));
        }
        set.insert((law.name.clone(), article.replace('_', "의").parse()?));
    }
    Ok(set)
}
fn three_article_number(label: &str) -> Result<ArticleNo, Error> {
    let (number, end) =
        article_prefix(label).ok_or_else(|| err(format!("invalid three-tier article: {label}")))?;
    let tail = label[end..].trim();
    if !tail.is_empty() && !(tail.starts_with('(') && tail.ends_with(')')) {
        return Err(err(format!("invalid three-tier article: {label}")));
    }
    Ok(number)
}
fn three_tier_articles(three: &Value) -> Result<ArticleSet, Error> {
    let mut set = BTreeSet::new();
    for key in ["시행령_조문", "시행규칙_조문"] {
        for row in array(three, key)? {
            let law = string(row, "법령")?;
            let title = string(row, "조")?;
            let number = three_article_number(title)?;
            set.insert((law.to_owned(), number));
        }
    }
    Ok(set)
}
fn walk_hierarchy<'a>(
    row: &'a Value,
    by_name: &mut BTreeMap<&'a str, &'a Value>,
) -> Result<(), Error> {
    let name = string(row, "법령")?;
    for key in ["법령ID", "종류", "mst", "시행일자"] {
        string(row, key)?;
    }
    if by_name.insert(name, row).is_some() {
        return Err(err(format!("duplicate hierarchy law: {name}")));
    }
    if row.get("하위법령").is_some() {
        for child in array(row, "하위법령")? {
            walk_hierarchy(child, by_name)?;
        }
    }
    Ok(())
}

pub fn compare(graph: &Graph, three: &str, hierarchy: &str) -> Result<String, Error> {
    if graph.schema != "law-atlas.slice.v0" {
        return Err(err("unsupported graph schema"));
    }
    let three: Value = serde_json::from_str(three.trim_start_matches('\u{feff}'))?;
    let hierarchy: Value = serde_json::from_str(hierarchy.trim_start_matches('\u{feff}'))?;
    check_three_law(graph, &three)?;
    let graph_set = graph_delegations(graph)?;
    let three_set = three_tier_articles(&three)?;
    let mut output = String::from(
        "[delegation vs three-tier]\nlaw | article | in_graph | in_three_tier | verdict\n",
    );
    let (mut matched, mut graph_only, mut three_only) = (0, 0, 0);
    for entry in graph_set.union(&three_set) {
        let in_graph = graph_set.contains(entry);
        let in_three = three_set.contains(entry);
        let verdict = match (in_graph, in_three) {
            (true, true) => {
                matched += 1;
                "match"
            }
            (true, false) => {
                graph_only += 1;
                "graph_only"
            }
            (false, true) => {
                three_only += 1;
                "three_tier_only"
            }
            (false, false) => return Err(err("invalid set union")),
        };
        let (law, n) = entry;
        let label = format!(
            "제{}조{}",
            n.base,
            n.branch.map_or(String::new(), |b| format!("의{b}"))
        );
        output.push_str(&format!(
            "{law} | {label} | {in_graph} | {in_three} | {verdict}\n"
        ));
    }
    output.push_str(&format!(
        "match={matched} graph_only={graph_only} three_tier_only={three_only}\n"
    ));
    output.push_str("[laws vs hierarchy]\nlaw_id | field | graph | hierarchy | verdict\n");
    let mut by_name = BTreeMap::new();
    walk_hierarchy(field(&hierarchy, "체계")?, &mut by_name)?;
    let (mut matched, mut mismatch) = (0, 0);
    for law in &graph.laws {
        let row = by_name.get(law.name.as_str());
        let fields = [
            ("law_id", "법령ID", law.law_id.as_str()),
            ("kind_name", "종류", law.kind_name.as_str()),
            ("mst", "mst", law.mst.as_str()),
            ("effective", "시행일자", law.effective.as_str()),
        ];
        for (label, key, g) in fields {
            let h = match row {
                Some(r) => string(r, key)?,
                None => "(missing)",
            };
            let equal = if label == "effective" {
                normalized_date(g) == normalized_date(h)
            } else {
                g == h
            };
            let verdict = if equal {
                matched += 1;
                "match"
            } else {
                mismatch += 1;
                "mismatch"
            };
            output.push_str(&format!(
                "{} | {label} | {g} | {h} | {verdict}\n",
                law.law_id
            ));
        }
    }
    output.push_str(&format!("match={matched} mismatch={mismatch}\n"));
    Ok(output)
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn raw_validation() -> Result<(), Error> {
        let raw: Value = serde_json::from_str(
            r#"{"시행령_조문":[{"법령":"령","조":"제172조의2(제목)"}],"시행규칙_조문":[]}"#,
        )?;
        let set = three_tier_articles(&raw)?;
        assert!(set.contains(&("령".to_owned(), "172의2".parse()?)));
        assert!(three_tier_articles(&Value::Null).is_err());
        assert!(walk_hierarchy(&Value::Null, &mut BTreeMap::new()).is_err());
        Ok(())
    }
}
