use crate::model::{Contract, Graph, normalize_space};
use crate::{InputResult, Report};
use std::collections::{BTreeMap, BTreeSet};
use std::fmt::Write;

#[derive(Clone, Copy, PartialEq, Eq, PartialOrd, Ord)]
enum Class {
    NotCompared,
    NoMatch,
    Overlap,
    ExtractInside,
    Same,
    U1Inside,
}

impl Class {
    fn name(self) -> &'static str {
        match self {
            Self::NotCompared => "not_compared",
            Self::NoMatch => "no_match",
            Self::Overlap => "overlap",
            Self::ExtractInside => "extract_inside",
            Self::Same => "same",
            Self::U1Inside => "u1_inside",
        }
    }
}

#[derive(Default)]
struct Counts {
    spans: usize,
    same: usize,
    u1_inside: usize,
    extract_inside: usize,
    overlap: usize,
    no_match: usize,
    not_compared: usize,
}

impl Counts {
    fn record(&mut self, class: Class) {
        self.spans += 1;
        match class {
            Class::Same => self.same += 1,
            Class::U1Inside => self.u1_inside += 1,
            Class::ExtractInside => self.extract_inside += 1,
            Class::Overlap => self.overlap += 1,
            Class::NoMatch => self.no_match += 1,
            Class::NotCompared => self.not_compared += 1,
        }
    }

    fn summary(&self) -> String {
        format!(
            "spans={} same={} u1_inside={} extract_inside={} overlap={} no_match={} not_compared={}",
            self.spans,
            self.same,
            self.u1_inside,
            self.extract_inside,
            self.overlap,
            self.no_match,
            self.not_compared
        )
    }
}

#[derive(Default)]
struct Stats {
    files: usize,
    counts: Counts,
    extract_lines: usize,
    extract_not_in_text: usize,
    extract_wide: usize,
    extract_unknown_node: usize,
    nodes_with_spans: usize,
    nodes_compared: usize,
}

impl Stats {
    fn summary(&self) -> String {
        format!(
            "spans_cmp files={} {} extract_lines={} extract_not_in_text={} extract_wide={} extract_unknown_node={} nodes_with_spans={} nodes_compared={} nodes_not_compared={}",
            self.files,
            self.counts.summary(),
            self.extract_lines,
            self.extract_not_in_text,
            self.extract_wide,
            self.extract_unknown_node,
            self.nodes_with_spans,
            self.nodes_compared,
            self.nodes_with_spans - self.nodes_compared
        )
    }
}

// Half-open Unicode scalar offsets; windows also find overlapping occurrences.
#[derive(Clone, Copy)]
struct Interval {
    start: usize,
    end: usize,
}

fn positions(text: &[char], span: &[char]) -> Vec<Interval> {
    if span.is_empty() {
        return Vec::new();
    }
    text.windows(span.len())
        .enumerate()
        .filter(|(_, window)| *window == span)
        .map(|(start, _)| Interval {
            start,
            end: start + span.len(),
        })
        .collect()
}

impl Interval {
    fn relation(self, extract: Self) -> Option<(Class, usize)> {
        let overlap = self
            .end
            .min(extract.end)
            .saturating_sub(self.start.max(extract.start));
        if overlap == 0 {
            return None;
        }
        let class = if self.start == extract.start && self.end == extract.end {
            Class::Same
        } else if extract.start <= self.start && extract.end >= self.end {
            Class::U1Inside
        } else if self.start <= extract.start && self.end >= extract.end {
            Class::ExtractInside
        } else {
            Class::Overlap
        };
        let score = if class == Class::U1Inside {
            extract.end - extract.start
        } else {
            overlap
        };
        Some((class, score))
    }
}

struct Extract {
    text: String,
    intervals: Vec<Interval>,
}

fn classify<'a>(intervals: &[Interval], extracts: Option<&'a Vec<Extract>>) -> (Class, &'a str) {
    let Some(extracts) = extracts else {
        return (Class::NotCompared, "");
    };
    let mut best = (Class::NoMatch, 0);
    let mut selected = "";
    for extract in extracts {
        for &u1 in intervals {
            for &candidate in &extract.intervals {
                if let Some(score) = u1.relation(candidate)
                    && score > best
                {
                    best = score;
                    selected = &extract.text;
                }
            }
        }
    }
    (best.0, selected)
}

fn contract_nodes<'a>(contracts: &'a [Contract], graph: &'a Graph) -> BTreeSet<&'a str> {
    let mut nodes = BTreeSet::new();
    for c in contracts {
        nodes.extend(c.field_spans.iter().map(|s| s.node.as_str()));
        nodes.extend(c.slots.iter().map(|s| s.node.as_str()));
        nodes.extend(
            c.definitions
                .iter()
                .flat_map(|d| d.nodes.iter().map(String::as_str)),
        );
        nodes.extend(c.assumptions.iter().map(|a| a.node.as_str()));
        nodes.extend(
            c.review_queue
                .iter()
                .flat_map(|r| r.nodes.iter().map(String::as_str)),
        );
        nodes.extend(
            c.sources
                .iter()
                .filter_map(|s| graph.article(&s.key))
                .map(|n| n.id.as_str()),
        );
    }
    nodes
}

fn read_extracts<'a>(
    text: &'a str,
    known: &BTreeSet<&str>,
    graph: &Graph,
    stats: &mut Stats,
) -> InputResult<BTreeMap<&'a str, Vec<Extract>>> {
    let mut extracts: BTreeMap<&str, Vec<Extract>> = BTreeMap::new();
    let text = text.strip_prefix('\u{feff}').unwrap_or(text);
    for (index, line) in text.lines().enumerate() {
        if line.trim().is_empty() || line.starts_with('#') {
            continue;
        }
        let (id, span) = line
            .split_once('\t')
            .filter(|(id, _)| !id.trim().is_empty())
            .ok_or_else(|| format!("extract line {}: expected node<TAB>span", index + 1))?;
        stats.extract_lines += 1;
        if !known.contains(id) {
            stats.extract_unknown_node += 1;
            continue;
        }
        let Some(node) = graph.nodes.get(id) else {
            stats.extract_not_in_text += 1;
            continue;
        };
        let source: Vec<_> = normalize_space(&node.text).chars().collect();
        let span = normalize_space(span);
        let needle: Vec<_> = span.chars().collect();
        let intervals = positions(&source, &needle);
        if intervals.is_empty() {
            stats.extract_not_in_text += 1;
            continue;
        }
        // ceil(80% of source length), without multiplication overflow.
        if needle.len() >= source.len() - source.len() / 5 {
            stats.extract_wide += 1;
            continue;
        }
        extracts.entry(id).or_default().push(Extract {
            text: span,
            intervals,
        });
    }
    Ok(extracts)
}

// Normalize spans for comparison and keep each report row a single TSV record.
fn tsv_cell(value: &str) -> String {
    value.replace(['\t', '\r', '\n'], " ")
}

pub fn compare(
    contracts: &[Contract],
    graph: &Graph,
    extract_text: &str,
    report: &mut Report,
) -> InputResult<String> {
    let mut stats = Stats {
        files: contracts.len(),
        ..Stats::default()
    };
    let known = contract_nodes(contracts, graph);
    let extracts = read_extracts(extract_text, &known, graph, &mut stats)?;
    let mut tsv = String::from("file\tfield\tnode\tclass\tu1_span\textract\n");
    let mut all_nodes = BTreeSet::new();
    for contract in contracts {
        let mut counts = Counts::default();
        let mut nodes = BTreeSet::new();
        for span in &contract.field_spans {
            nodes.insert(span.node.as_str());
            let quote = normalize_space(&span.span);
            let needle: Vec<_> = quote.chars().collect();
            let intervals = graph.nodes.get(&span.node).map_or_else(Vec::new, |node| {
                let source: Vec<_> = normalize_space(&node.text).chars().collect();
                positions(&source, &needle)
            });
            let (class, extract) = classify(&intervals, extracts.get(span.node.as_str()));
            counts.record(class);
            stats.counts.record(class);
            writeln!(
                tsv,
                "{}\t{}\t{}\t{}\t{}\t{}",
                tsv_cell(&contract.lean_file),
                tsv_cell(&span.field),
                tsv_cell(&span.node),
                class.name(),
                quote,
                extract
            )
            .expect("writing to String cannot fail");
        }
        let compared = nodes
            .iter()
            .filter(|&&id| extracts.contains_key(id))
            .count();
        report.lines.push(format!(
            "SPANSCMP {} {} nodes_with_spans={} nodes_compared={}",
            contract.lean_file,
            counts.summary(),
            nodes.len(),
            compared
        ));
        all_nodes.extend(nodes);
    }
    stats.nodes_with_spans = all_nodes.len();
    stats.nodes_compared = all_nodes
        .iter()
        .filter(|&&id| extracts.contains_key(id))
        .count();
    report.lines.push(stats.summary());
    Ok(tsv)
}
