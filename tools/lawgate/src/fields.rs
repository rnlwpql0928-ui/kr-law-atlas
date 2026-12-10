use crate::Report;
use crate::lean::{Kind, LeanFile, last_name};
use crate::model::{Contract, Graph, normalize_space};
use std::collections::BTreeSet;

#[derive(Default)]
pub struct Stats {
    pub files: usize,
    pub structures: usize,
    pub fields: usize,
    pub spans: usize,
    pub missing_fields: usize,
    pub unknown_fields: usize,
    pub bad_node: usize,
    pub empty_span: usize,
    pub not_in_text: usize,
}

impl Stats {
    fn counts(&self) -> String {
        format!(
            "structures={} fields={} spans={} missing_fields={} unknown_fields={} bad_node={} empty_span={} not_in_text={}",
            self.structures,
            self.fields,
            self.spans,
            self.missing_fields,
            self.unknown_fields,
            self.bad_node,
            self.empty_span,
            self.not_in_text
        )
    }

    pub fn summary(&self) -> String {
        format!("fields files={} {}", self.files, self.counts())
    }

    fn add(&mut self, other: &Self) {
        self.files += other.files;
        self.structures += other.structures;
        self.fields += other.fields;
        self.spans += other.spans;
        self.missing_fields += other.missing_fields;
        self.unknown_fields += other.unknown_fields;
        self.bad_node += other.bad_node;
        self.empty_span += other.empty_span;
        self.not_in_text += other.not_in_text;
    }
}

pub fn check(
    contract: &Contract,
    text: &str,
    graph: &Graph,
    report: &mut Report,
    totals: &mut Stats,
) {
    let file = &contract.lean_file;
    let parsed = LeanFile::parse(text);
    let prefix = format!("{}.", contract.namespace);
    let mut stats = Stats {
        files: 1,
        spans: contract.field_spans.len(),
        ..Stats::default()
    };
    let mut expected = BTreeSet::new();
    for decl in parsed
        .declarations
        .iter()
        .filter(|d| d.kind == Kind::Structure)
    {
        stats.structures += 1;
        let name = decl
            .qualified_name
            .strip_prefix(&prefix)
            .unwrap_or(&decl.qualified_name);
        for member in &decl.members {
            expected.insert(format!("{name}.{}", last_name(&member.name)));
        }
    }
    stats.fields = expected.len();
    let articles: BTreeSet<_> = contract
        .sources
        .iter()
        .filter_map(|source| graph.article(&source.key))
        .map(|node| node.id.as_str())
        .collect();
    let mut seen = BTreeSet::new();
    for span in &contract.field_spans {
        seen.insert(span.field.as_str());
        if !expected.contains(&span.field) {
            stats.unknown_fields += 1;
            report.error(format!("{file}: unknown field {}", span.field));
        }
        let node = graph.nodes.get(&span.node);
        if !node
            .and_then(|n| n.article_id())
            .is_some_and(|id| articles.contains(id))
        {
            stats.bad_node += 1;
            report.error(format!(
                "{file}: bad node {} for field {}",
                span.node, span.field
            ));
        }
        let quote = normalize_space(&span.span);
        if quote.is_empty() {
            stats.empty_span += 1;
            report.error(format!(
                "{file}: empty span for field {} node {}",
                span.field, span.node
            ));
        } else if node.is_some_and(|n| !normalize_space(&n.text).contains(&quote)) {
            stats.not_in_text += 1;
            report.error(format!(
                "{file}: span not in text for field {} node {}",
                span.field, span.node
            ));
        }
    }
    for field in &expected {
        if !seen.contains(field.as_str()) {
            stats.missing_fields += 1;
            report.error(format!("{file}: missing field {field}"));
        }
    }
    report
        .lines
        .push(format!("FIELDS {file} {}", stats.counts()));
    totals.add(&stats);
}
