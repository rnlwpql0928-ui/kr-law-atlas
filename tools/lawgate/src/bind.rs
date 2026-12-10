use crate::lean::{self, LeanFile};
use crate::model::{
    ArticleCopy, Contract, Graph, STATUSES, Source, SourceKey, article_block, normalize_space,
    sha256,
};
use crate::{InputResult, Report};
use std::collections::{BTreeMap, BTreeSet};

#[derive(Default)]
pub struct Stats {
    pub files: usize,
    pub sources: usize,
    pub hash_mismatch: usize,
    pub slots: usize,
    pub missing_slots: usize,
    pub extra_slots: usize,
    pub bad_status: usize,
    pub missing_lean: usize,
    pub quote_mismatch: usize,
    pub banned: usize,
    pub example_missing: usize,
    pub warnings: usize,
    pub bad_test_input: usize,
}

impl Stats {
    pub fn summary(&self) -> String {
        format!(
            "bind files={} sources={} hash_mismatch={} slots={} missing_slots={} extra_slots={} bad_status={} missing_lean={} quote_mismatch={} banned={} example_missing={} warnings={} bad_test_input={}",
            self.files,
            self.sources,
            self.hash_mismatch,
            self.slots,
            self.missing_slots,
            self.extra_slots,
            self.bad_status,
            self.missing_lean,
            self.quote_mismatch,
            self.banned,
            self.example_missing,
            self.warnings,
            self.bad_test_input
        )
    }

    fn hash_error(&mut self, report: &mut Report, message: String) {
        self.hash_mismatch += 1;
        report.error(message);
    }
}

pub fn keys(contract: &Contract, text: &str) -> BTreeSet<SourceKey> {
    let (header, _) = lean::header(text);
    contract
        .sources
        .iter()
        .chain(&header)
        .map(|source| source.key.clone())
        .collect()
}

fn index_sources<'a>(
    sources: &'a [Source],
    origin: &str,
    file: &str,
    stats: &mut Stats,
    report: &mut Report,
) -> BTreeMap<&'a SourceKey, &'a str> {
    let mut index = BTreeMap::new();
    for source in sources {
        if index
            .insert(&source.key, source.block_sha256.as_str())
            .is_some()
        {
            stats.hash_error(
                report,
                format!("{file}: duplicate {origin} source {}", source.key.display()),
            );
        }
    }
    index
}

pub fn check(
    contract: &Contract,
    text: &str,
    graph: &Graph,
    copies: &BTreeMap<SourceKey, ArticleCopy>,
    report: &mut Report,
    stats: &mut Stats,
) -> InputResult<()> {
    let file = &contract.lean_file;
    stats.files += 1;
    let (header, header_errors) = lean::header(text);
    for error in header_errors {
        stats.hash_error(report, format!("{file}: {error}"));
    }
    let header_index = index_sources(&header, "header", file, stats, report);
    let contract_index = index_sources(&contract.sources, "contract", file, stats, report);
    if contract_index.is_empty() {
        stats.hash_error(report, format!("{file}: empty contract sources"));
    }
    let all_keys = keys(contract, text);
    let mut scoped_articles = BTreeSet::new();
    let mut warned_manifests = BTreeSet::new();
    for key in &all_keys {
        stats.sources += 1;
        let path = key.display();
        let copy = copies
            .get(key)
            .ok_or_else(|| format!("missing article copy: {path}"))?;
        let (effective, canonical) =
            article_block(&copy.bytes).map_err(|e| format!("{path}: {e}"))?;
        let computed = sha256(canonical.as_bytes());
        if effective != key.ef_yd {
            stats.hash_error(
                report,
                format!(
                    "{file}: {path} effective date copy={effective} expected={}",
                    key.ef_yd
                ),
            );
        }
        for (origin, index) in [("header", &header_index), ("contract", &contract_index)] {
            match index.get(key) {
                Some(&expected) if expected == computed => {}
                Some(expected) => stats.hash_error(
                    report,
                    format!("{file}: {path} {origin} block_sha256={expected} computed={computed}"),
                ),
                None => stats.hash_error(report, format!("{file}: {path} missing {origin} source")),
            }
        }
        if let Some(node) = graph.article(key) {
            if contract_index.contains_key(key) {
                scoped_articles.insert(node.id.as_str());
            }
            if node.block_sha256.as_deref() != Some(computed.as_str()) {
                stats.hash_error(
                    report,
                    format!(
                        "{file}: {} graph block_sha256={} computed={computed}",
                        node.id,
                        node.block_sha256.as_deref().map_or("(missing)", |s| s)
                    ),
                );
            }
        } else {
            stats.hash_error(
                report,
                format!("{file}: {path} graph article absent or ambiguous"),
            );
        }
        if let Some(manifest) = &copy.manifest {
            let relative = key.article_path();
            let entries: Vec<_> = manifest
                .files
                .iter()
                .filter(|f| f.path.replace('\\', "/") == relative)
                .collect();
            if let [entry] = entries.as_slice() {
                let hash = sha256(&copy.bytes);
                if entry.sha256 != hash {
                    stats.hash_error(
                        report,
                        format!(
                            "{file}: {path} manifest sha256={} computed={hash}",
                            entry.sha256
                        ),
                    );
                }
                if entry.bytes != copy.bytes.len() as u64 {
                    stats.hash_error(
                        report,
                        format!(
                            "{file}: {path} manifest bytes={} actual={}",
                            entry.bytes,
                            copy.bytes.len()
                        ),
                    );
                }
            } else {
                stats.hash_error(
                    report,
                    format!(
                        "{file}: {path} manifest entries={} expected=1",
                        entries.len()
                    ),
                );
            }
        } else if warned_manifests.insert(key.version_path()) {
            stats.warnings += 1;
            report.warn(format!(
                "{file}: {}/manifest.json absent; skipped",
                key.version_path()
            ));
        }
    }

    let expected = graph.expected_slots(&scoped_articles);
    let parsed = LeanFile::parse(text);
    check_test_inputs(contract, &parsed, report, stats);
    let names = parsed.names();
    let mut seen = BTreeSet::new();
    let mut direct = BTreeSet::new();
    for slot in &contract.slots {
        stats.slots += 1;
        if !seen.insert(slot.node.as_str()) {
            stats.extra_slots += 1;
            report.error(format!("{file}: duplicate slot {}", slot.node));
        }
        if !expected.contains(slot.node.as_str()) {
            stats.extra_slots += 1;
            report.error(format!("{file}: extra slot {}", slot.node));
        }
        let needs_lean = matches!(
            slot.status.as_str(),
            "direct" | "fact_input" | "computed_input" | "open_predicate" | "value"
        );
        let needs_reason = matches!(slot.status.as_str(), "open_predicate" | "unlinked");
        let mut issues = Vec::new();
        if !STATUSES.contains(&slot.status.as_str()) {
            issues.push("unknown status");
        }
        if needs_lean && slot.lean.is_empty() {
            issues.push("missing lean");
        }
        if needs_reason && slot.reason.trim().is_empty() {
            issues.push("missing reason");
        }
        if graph
            .nodes
            .get(&slot.node)
            .is_some_and(|node| node.deleted != (slot.status == "deleted"))
        {
            issues.push("deleted flag mismatch");
        }
        if !issues.is_empty() {
            stats.bad_status += 1;
            report.error(format!(
                "{file}: bad slot status {} status={}: {}",
                slot.node,
                slot.status,
                issues.join(", ")
            ));
        }
        for name in &slot.lean {
            let end = lean::last_name(name);
            if !names.contains(end) {
                stats.missing_lean += 1;
                report.error(format!(
                    "{file}: slot {} missing Lean declaration {name}",
                    slot.node
                ));
            } else if slot.status == "direct" {
                direct.insert(end);
            }
        }
    }
    for id in expected.difference(&seen) {
        stats.missing_slots += 1;
        report.error(format!("{file}: missing slot {id}"));
    }

    for definition in &contract.definitions {
        let mut texts = Vec::new();
        for id in &definition.nodes {
            if let Some(node) = graph.nodes.get(id) {
                texts.push(normalize_space(&node.text));
            } else {
                report.error(format!(
                    "{file}: definition {} unknown node {id}",
                    definition.lean_name
                ));
            }
        }
        let quote = normalize_space(&definition.quote);
        let valid = !quote.is_empty()
            && (texts.contains(&quote) || (texts.len() > 1 && texts.join(" ").contains(&quote)));
        if !valid || texts.len() != definition.nodes.len() {
            stats.quote_mismatch += 1;
            report.error(format!(
                "{file}: quote mismatch {} nodes={}",
                definition.lean_name,
                definition.nodes.join(",")
            ));
        }
    }
    for assumption in &contract.assumptions {
        if !graph.nodes.contains_key(&assumption.node) {
            report.error(format!(
                "{file}: assumption unknown node {}",
                assumption.node
            ));
        }
    }
    for (i, review) in contract.review_queue.iter().enumerate() {
        if review.kind.trim().is_empty()
            || review.status.trim().is_empty()
            || review.nodes.iter().collect::<BTreeSet<_>>().len() < 2
            || review
                .quotes
                .iter()
                .filter(|s| !s.trim().is_empty())
                .count()
                < 2
        {
            report.error(format!(
                "{file}: review_queue[{}] missing type/status/two nodes/two quotes",
                i
            ));
        }
        for id in &review.nodes {
            if !graph.nodes.contains_key(id) {
                report.error(format!("{file}: review_queue[{i}] unknown node {id}"));
            }
        }
    }

    for (line, words) in lean::banned_lines(text) {
        stats.banned += 1;
        report.error(format!(
            "{file}:{line}: banned word {}",
            words.into_iter().collect::<Vec<_>>().join(",")
        ));
    }
    for name in direct {
        let (any, positive, negative) = parsed.examples(name);
        if parsed.is_bool_def(name) {
            if !positive || !negative {
                stats.example_missing += 1;
                report.error(format!(
                    "{file}: {name} missing Bool example true={} false={}",
                    !positive, !negative
                ));
            }
        } else if !any {
            stats.warnings += 1;
            report.warn(format!("{file}: {name} has no example"));
        }
    }
    Ok(())
}

fn check_test_inputs(
    contract: &Contract,
    parsed: &LeanFile,
    report: &mut Report,
    stats: &mut Stats,
) {
    let test_inputs: BTreeSet<_> = contract
        .test_inputs
        .iter()
        .map(|name| lean::absolute_name(name))
        .collect();
    for input in &contract.test_inputs {
        let name = lean::absolute_name(input);
        let mut issues = Vec::new();
        let exists = !name.is_empty()
            && parsed
                .declarations
                .iter()
                .any(|decl| decl.kind == lean::Kind::Def && decl.qualified_name == name);
        if !exists {
            issues.push("missing Lean def".to_owned());
        } else {
            let uses = parsed.test_input_uses(name, &test_inputs);
            if !uses.is_empty() {
                issues.push(format!("used outside test bodies at lines {uses:?}"));
            }
        }
        let same_name = |candidate: &str| {
            lean::absolute_name(candidate) == name
                || lean::qualify(&contract.namespace, candidate) == name
        };
        if contract
            .slots
            .iter()
            .flat_map(|slot| &slot.lean)
            .any(|s| same_name(s))
        {
            issues.push("also in slots[].lean".to_owned());
        }
        if contract
            .definitions
            .iter()
            .any(|def| same_name(&def.lean_name))
        {
            issues.push("also in definitions[].lean_name".to_owned());
        }
        if !issues.is_empty() {
            stats.bad_test_input += 1;
            report.error(format!(
                "{}: bad test_input {input}: {}",
                contract.lean_file,
                issues.join(", ")
            ));
        }
    }
}
