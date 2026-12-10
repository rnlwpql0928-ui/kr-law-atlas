use crate::Report;
use crate::lean::{Kind, LeanFile, absolute_name, ident};
use crate::model::{Contract, Graph};
use std::collections::{BTreeMap, BTreeSet};

#[derive(Default)]
pub struct Stats {
    pub defs: usize,
    pub literals: usize,
    pub in_text: usize,
    pub exempt: usize,
    pub not_in_text: usize,
    pub uncontracted: usize,
    pub warnings: usize,
    pub test_inputs: usize,
    pub test_literals: usize,
}

impl Stats {
    pub fn summary(&self) -> String {
        format!(
            "numbers defs={} literals={} in_text={} exempt={} not_in_text={} uncontracted={} warnings={} test_inputs={} test_literals={}",
            self.defs,
            self.literals,
            self.in_text,
            self.exempt,
            self.not_in_text,
            self.uncontracted,
            self.warnings,
            self.test_inputs,
            self.test_literals
        )
    }
}

fn canonical(s: &str) -> String {
    let stripped = s.trim_start_matches('0');
    if stripped.is_empty() {
        "0".into()
    } else {
        stripped.into()
    }
}

fn digit_end(chars: &[char], mut i: usize) -> usize {
    while chars.get(i).is_some_and(char::is_ascii_digit) {
        i += 1;
    }
    i
}

fn spaces(chars: &[char], mut i: usize) -> usize {
    while chars
        .get(i)
        .is_some_and(|c| *c != '\n' && c.is_whitespace())
    {
        i += 1;
    }
    i
}

fn mask(chars: &mut [char], start: usize, end: usize) {
    for c in &mut chars[start..end] {
        if *c != '\n' {
            *c = ' ';
        }
    }
}

fn strip_source_labels(text: &str) -> Vec<char> {
    let mut chars: Vec<char> = text.chars().collect();
    let mut i = 0;
    while i < chars.len() {
        if matches!(chars[i], '<' | '[') {
            let closer = if chars[i] == '<' { '>' } else { ']' };
            if let Some(offset) = chars[i + 1..].iter().position(|c| *c == closer) {
                let end = i + 1 + offset;
                let inside: String = chars[i + 1..end].iter().collect();
                let prefixes: &[&str] = if closer == '>' {
                    &["개정", "신설", "삭제", "전문개정"]
                } else {
                    &["본조신설", "본조개정", "본조삭제", "전문개정"]
                };
                if prefixes.iter().any(|p| inside.trim_start().starts_with(p)) {
                    mask(&mut chars, i, end + 1);
                    i = end + 1;
                    continue;
                }
            }
        }
        if chars[i] == '제' {
            let n = spaces(&chars, i + 1);
            let end = digit_end(&chars, n);
            let unit = spaces(&chars, end);
            if end > n
                && chars
                    .get(unit)
                    .is_some_and(|c| matches!(c, '조' | '항' | '호' | '목' | '편' | '장' | '절'))
            {
                let mut stop = unit + 1;
                let branch = spaces(&chars, stop);
                if chars[unit] == '조' && chars.get(branch) == Some(&'의') {
                    let m = spaces(&chars, branch + 1);
                    let m_end = digit_end(&chars, m);
                    if m_end > m {
                        stop = m_end;
                    }
                }
                mask(&mut chars, i, stop);
                i = stop;
                continue;
            }
        }
        i += 1;
    }

    // Numbered list markers, but not the integer part of a decimal.
    let mut line = 0;
    while line < chars.len() {
        let start = spaces(&chars, line);
        let mut end = digit_end(&chars, start);
        if end > start {
            if chars.get(end) == Some(&'의') {
                let branch = digit_end(&chars, end + 1);
                if branch > end + 1 {
                    end = branch;
                }
            }
            if chars.get(end) == Some(&'.') && !chars.get(end + 1).is_some_and(char::is_ascii_digit)
            {
                mask(&mut chars, start, end + 1);
            }
        }
        let Some(offset) = chars[line..].iter().position(|c| *c == '\n') else {
            break;
        };
        line += offset + 1;
    }
    chars
}

pub fn source_numbers(text: &str) -> BTreeSet<String> {
    let chars = strip_source_labels(text);
    let mut values = BTreeSet::new();
    let mut i = 0;
    while i < chars.len() {
        if !chars[i].is_ascii_digit() {
            i += 1;
            continue;
        }
        let mut end = digit_end(&chars, i);
        // Commas between digit groups are part of the same number.
        while chars.get(end) == Some(&',') && chars.get(end + 1).is_some_and(char::is_ascii_digit) {
            end = digit_end(&chars, end + 1);
        }
        let digits: String = chars[i..end]
            .iter()
            .filter(|c| c.is_ascii_digit())
            .collect();
        let value = canonical(&digits);
        values.insert(value.clone());
        let mut unit = end;
        let mut zeros = 0;
        if let Some(power) = chars.get(unit).and_then(|c| match c {
            '십' => Some(1),
            '백' => Some(2),
            '천' => Some(3),
            _ => None,
        }) {
            zeros += power;
            unit += 1;
        }
        if let Some(power) = chars.get(unit).and_then(|c| match c {
            '만' => Some(4),
            '억' => Some(8),
            '조' => Some(12),
            _ => None,
        }) {
            zeros += power;
        }
        if zeros > 0 && value != "0" {
            values.insert(format!("{value}{}", "0".repeat(zeros)));
        }
        i = end;
    }
    values
}

pub fn lean_numbers(line: &str) -> Vec<String> {
    let chars: Vec<_> = line.chars().collect();
    let mut values = Vec::new();
    let mut i = 0;
    while i < chars.len() {
        if !chars[i].is_ascii_digit() {
            i += 1;
            continue;
        }
        let end = digit_end(&chars, i);
        let prev = i.checked_sub(1).and_then(|p| chars.get(p)).copied();
        let next = chars.get(end).copied();
        if !prev.is_some_and(|c| ident(c) || c == '.') && !next.is_some_and(ident) {
            let raw: String = chars[i..end].iter().collect();
            values.push(canonical(&raw));
        }
        i = end;
    }
    values
}

fn relative<'a>(namespace: &str, name: &'a str) -> &'a str {
    if let Some(tail) = name
        .strip_prefix(namespace)
        .and_then(|s| s.strip_prefix('.'))
    {
        tail
    } else {
        name
    }
}

#[derive(Default)]
struct Binding {
    nodes: BTreeSet<String>,
    values: BTreeSet<String>,
}

pub fn check(
    contract: &Contract,
    text: &str,
    graph: &Graph,
    report: &mut Report,
    stats: &mut Stats,
) {
    let mut bindings = BTreeMap::<&str, Binding>::new();
    stats.defs += contract.definitions.len();
    for def in &contract.definitions {
        let name = relative(&contract.namespace, &def.lean_name);
        let binding = bindings.entry(name).or_default();
        for id in &def.nodes {
            binding.nodes.insert(id.clone());
            if let Some(node) = graph.nodes.get(id) {
                binding.values.extend(source_numbers(&node.text));
            } else {
                report.error(format!(
                    "{}: {} unknown node {id}",
                    contract.lean_file, def.lean_name
                ));
            }
        }
    }
    let mut exemptions = BTreeSet::new();
    let mut unused = BTreeSet::new();
    for exemption in &contract.numbers_not_from_text {
        let name = relative(&contract.namespace, &exemption.lean_name);
        if exemption.value.is_empty()
            || !exemption.value.bytes().all(|b| b.is_ascii_digit())
            || exemption.why.trim().is_empty()
        {
            report.error(format!(
                "{}: invalid numbers_not_from_text {} value={}",
                contract.lean_file, exemption.lean_name, exemption.value
            ));
            continue;
        }
        let pair = (name, canonical(&exemption.value));
        exemptions.insert(pair.clone());
        unused.insert(pair);
    }

    let lean = LeanFile::parse(text);
    stats.test_inputs += contract.test_inputs.len();
    let test_inputs: BTreeSet<_> = contract
        .test_inputs
        .iter()
        .map(|name| absolute_name(name))
        .collect();
    for decl in &lean.declarations {
        if !decl.kind.number_checked() {
            continue;
        }
        let is_test = decl.kind == Kind::Def && test_inputs.contains(decl.qualified_name.as_str());
        for (index, line) in lean
            .lines
            .iter()
            .enumerate()
            .take(decl.end)
            .skip(decl.start)
        {
            let members: Vec<&str> = decl
                .members
                .iter()
                .filter(|member| (member.start..member.end).contains(&index))
                .map(|member| relative(&contract.namespace, &member.name))
                .collect();
            let parent = relative(&contract.namespace, &decl.name);
            let mut names: Vec<&str> = members
                .iter()
                .copied()
                .filter(|name| bindings.contains_key(name))
                .collect();
            if names.is_empty() && bindings.contains_key(parent) {
                names.push(parent);
            }
            let display = if names.is_empty() {
                if members.is_empty() {
                    parent
                } else {
                    members[0]
                }
            } else {
                names[0]
            };
            let qualified = |name: &str| {
                if name.is_empty() {
                    "(anonymous instance)".to_owned()
                } else if contract.namespace.is_empty() {
                    name.to_owned()
                } else {
                    format!("{}.{name}", contract.namespace)
                }
            };
            let nodes: BTreeSet<_> = names
                .iter()
                .filter_map(|name| bindings.get(name))
                .flat_map(|binding| binding.nodes.iter().map(String::as_str))
                .collect();
            for value in lean_numbers(line) {
                // A declared exemption is considered present even if the text also supplies the number.
                for name in std::iter::once(parent).chain(members.iter().copied()) {
                    unused.remove(&(name, value.clone()));
                }
                if is_test {
                    stats.test_literals += 1;
                    continue;
                }
                if names.is_empty() && decl.kind == Kind::Inductive {
                    continue;
                }
                stats.literals += 1;
                if names.is_empty() {
                    stats.uncontracted += 1;
                    report.error(format!(
                        "{}:{}: 계약에 없는 선언 {} value={value} (definitions에도 test_inputs에도 없음)",
                        contract.lean_file,
                        index + 1,
                        qualified(display)
                    ));
                } else if names.iter().any(|name| {
                    bindings
                        .get(name)
                        .is_some_and(|b| b.values.contains(&value))
                }) {
                    stats.in_text += 1;
                } else if names
                    .iter()
                    .any(|name| exemptions.contains(&(*name, value.clone())))
                {
                    stats.exempt += 1;
                } else {
                    stats.not_in_text += 1;
                    report.error(format!(
                        "{}:{}: {} value={value} nodes={}",
                        contract.lean_file,
                        index + 1,
                        qualified(display),
                        nodes.iter().copied().collect::<Vec<_>>().join(",")
                    ));
                }
            }
        }
    }
    for (name, value) in unused {
        stats.warnings += 1;
        report.warn(format!(
            "{}: unused numbers_not_from_text {name} value={value}",
            contract.lean_file
        ));
    }
}
