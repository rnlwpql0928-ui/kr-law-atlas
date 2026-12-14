use crate::*;
use serde::Serialize;
use std::collections::{BTreeMap, BTreeSet};

pub struct LawOutput {
    pub relative_dir: String,
    pub files: Vec<(&'static str, String)>,
}
#[derive(Serialize)]
struct Diagnostic<'a> {
    kind: &'static str,
    #[serde(flatten)]
    mention: &'a Mention,
}
fn jsonl<T: Serialize>(rows: &[T]) -> Result<String, Error> {
    let mut out = String::new();
    for row in rows {
        out.push_str(&serde_json::to_string(row)?);
        out.push('\n');
    }
    Ok(out)
}
fn owner(id: &str) -> &str {
    id.split_once('#').map_or(id, |(law, _)| law)
}
fn counts<K: AsRef<str>>(keys: impl IntoIterator<Item = K>) -> BTreeMap<String, usize> {
    let mut out = BTreeMap::new();
    for k in keys {
        *out.entry(k.as_ref().to_owned()).or_default() += 1;
    }
    out
}
fn decimal(s: &str) -> bool {
    !s.is_empty() && s.bytes().all(|b| b.is_ascii_digit())
}
pub fn law_outputs(output: &BuildOutput) -> Result<Vec<LawOutput>, Error> {
    let graph = &output.graph;
    let mut out = Vec::new();
    let mut directories = BTreeSet::new();
    if graph.laws.len() != output.inventory.len() {
        return Err(err("missing inventory"));
    }
    for (law, inventory) in graph.laws.iter().zip(&output.inventory) {
        let effective = law.effective.replace('-', "");
        if !decimal(&law.law_id)
            || !decimal(&law.mst)
            || !decimal(&effective)
            || effective.len() != 8
        {
            return Err(err("invalid output path from law metadata"));
        }
        let relative_dir = format!("{}/{}_{}", law.law_id, law.mst, effective);
        if !directories.insert(relative_dir.clone()) {
            return Err(err(format!(
                "duplicate law output directory: {relative_dir}"
            )));
        }
        let mut nodes: Vec<_> = graph
            .nodes
            .iter()
            .filter(|n| owner(&n.id) == law.id)
            .collect();
        nodes.sort_by(|a, b| a.id.cmp(&b.id));
        let mut edges: Vec<_> = graph
            .edges
            .iter()
            .filter(|e| owner(&e.from) == law.id)
            .collect();
        edges.sort_by(|a, b| {
            (
                &a.from,
                &a.to,
                a.kind,
                &a.evidence,
                a.resolved,
                &a.target_label,
            )
                .cmp(&(
                    &b.from,
                    &b.to,
                    b.kind,
                    &b.evidence,
                    b.resolved,
                    &b.target_label,
                ))
        });
        let mut unresolved: Vec<_> = graph
            .unresolved_mentions
            .iter()
            .filter(|m| owner(&m.node) == law.id)
            .collect();
        unresolved.sort_by(|a, b| {
            (&a.node, &a.pointer, a.line, &a.text).cmp(&(&b.node, &b.pointer, b.line, &b.text))
        });
        let mut unparsed: Vec<_> = graph
            .unparsed
            .iter()
            .filter(|u| u.law_id == law.law_id)
            .collect();
        unparsed.sort_by(|a, b| (&a.file, &a.reason).cmp(&(&b.file, &b.reason)));
        let mut diagnostics: Vec<_> = graph
            .delegation_phrase_not_found
            .iter()
            .filter(|m| owner(&m.node) == law.id)
            .map(|mention| Diagnostic {
                kind: "delegation_phrase_not_found",
                mention,
            })
            .collect();
        diagnostics.sort_by(|a, b| {
            (
                a.kind,
                &a.mention.node,
                &a.mention.pointer,
                a.mention.line,
                &a.mention.text,
            )
                .cmp(&(
                    b.kind,
                    &b.mention.node,
                    &b.mention.pointer,
                    b.mention.line,
                    &b.mention.text,
                ))
        });
        let mut nodes_by_kind = counts(nodes.iter().map(|n| n.kind.key()));
        for kind in ["law", "article", "paragraph", "item", "subitem"] {
            nodes_by_kind.entry(kind.into()).or_default();
        }
        let mut edges_by_kind = counts(edges.iter().map(|e| e.kind.key()));
        for kind in [
            EdgeKind::Delegation,
            EdgeKind::Reference,
            EdgeKind::ExternalReference,
            EdgeKind::NoticeDelegation,
        ] {
            edges_by_kind.entry(kind.key().into()).or_default();
        }
        let meta = serde_json::json!({
            "law": law,
            "generated_by": graph.generated_by,
            "nodes": nodes.len(),
            "nodes_by_kind": nodes_by_kind,
            "edges": edges.len(),
            "edges_by_kind": edges_by_kind,
            "article_files": inventory.article_files,
            "articles_read": inventory.articles_read,
            "unresolved_mentions": unresolved.len(),
            "unparsed": unparsed.len(),
            "diagnostics": diagnostics.len()
        });
        out.push(LawOutput {
            relative_dir,
            files: vec![
                ("nodes.jsonl", jsonl(&nodes)?),
                ("edges.jsonl", jsonl(&edges)?),
                ("unresolved.jsonl", jsonl(&unresolved)?),
                ("unparsed.jsonl", jsonl(&unparsed)?),
                ("diagnostics.jsonl", jsonl(&diagnostics)?),
                ("meta.json", serde_json::to_string_pretty(&meta)? + "\n"),
            ],
        });
    }
    Ok(out)
}
