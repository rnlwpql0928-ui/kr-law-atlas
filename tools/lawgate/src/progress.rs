use crate::InputResult;
use crate::model::{Contract, Graph, Node, STATUSES};
use std::collections::{BTreeMap, BTreeSet};

pub const LAW_HEADER: [&str; 10] = [
    "법령ID",
    "법령명",
    "시행일",
    "깊이 등급",
    "물결",
    "빌드",
    "숫자 대조",
    "표본 검수",
    "검토 대기 건 수",
    "마지막 갱신",
];
pub const ARTICLE_HEADER: [&str; 12] = [
    "법령ID",
    "시행일",
    "조",
    "자리 수",
    "direct",
    "fact_input",
    "computed_input",
    "open_predicate",
    "value",
    "unlinked",
    "deleted",
    "Lean 파일",
];

#[derive(Debug)]
pub struct Law {
    pub id: String,
    pub name: String,
    pub effective: String,
    pub mst: String,
}

pub struct Labels<'a> {
    pub wave: &'a str,
    pub build: &'a str,
    pub numbers: &'a str,
    pub sample: &'a str,
    pub date: &'a str,
}

pub struct Tables {
    pub laws: String,
    pub articles: String,
    pub law_count: usize,
    pub article_count: usize,
}

pub fn valid_date(date: &str) -> bool {
    let parts: Vec<_> = date.split('-').collect();
    if parts.len() != 3
        || parts[0].len() != 4
        || parts[1].len() != 2
        || parts[2].len() != 2
        || !parts.iter().all(|p| p.bytes().all(|b| b.is_ascii_digit()))
    {
        return false;
    }
    let (Ok(year), Ok(month), Ok(day)) = (
        parts[0].parse::<u32>(),
        parts[1].parse::<u32>(),
        parts[2].parse::<u32>(),
    ) else {
        return false;
    };
    let max = match month {
        1 | 3 | 5 | 7 | 8 | 10 | 12 => 31,
        4 | 6 | 9 | 11 => 30,
        2 if year % 400 == 0 || (year % 4 == 0 && year % 100 != 0) => 29,
        2 => 28,
        _ => 0,
    };
    year > 0 && day > 0 && day <= max
}

fn csv_cell(value: &str) -> String {
    if value.contains([',', '"', '\n', '\r']) {
        format!("\"{}\"", value.replace('"', "\"\""))
    } else {
        value.to_owned()
    }
}

fn csv_row(row: impl IntoIterator<Item = impl AsRef<str>>) -> String {
    row.into_iter()
        .map(|s| csv_cell(s.as_ref()))
        .collect::<Vec<_>>()
        .join(",")
        + "\n"
}

// Parse prior CSV rows, including commas, escaped quotes and multiline quoted cells.
pub fn parse_csv(text: &str) -> InputResult<Vec<Vec<String>>> {
    Ok(csv_records(text)?.into_iter().map(|(row, _)| row).collect())
}

fn csv_records(text: &str) -> InputResult<Vec<(Vec<String>, &str)>> {
    #[derive(PartialEq)]
    enum State {
        Start,
        Unquoted,
        Quoted,
        Closed,
    }
    let mut state = State::Start;
    let mut cell = String::new();
    let mut row = Vec::new();
    let mut rows = Vec::new();
    let mut chars = text.char_indices().peekable();
    let mut start = 0;
    while let Some((index, c)) = chars.next() {
        if state == State::Quoted {
            if c == '"' {
                if chars.peek().is_some_and(|(_, ch)| *ch == '"') {
                    chars.next();
                    cell.push('"');
                } else {
                    state = State::Closed;
                }
            } else {
                cell.push(c);
            }
            continue;
        }
        match c {
            '"' if state == State::Start => state = State::Quoted,
            ',' => {
                row.push(std::mem::take(&mut cell));
                state = State::Start;
            }
            '\n' | '\r' => {
                let mut end = index + 1;
                if c == '\r' && chars.peek().is_some_and(|(_, ch)| *ch == '\n') {
                    chars.next();
                    end += 1;
                }
                row.push(std::mem::take(&mut cell));
                rows.push((std::mem::take(&mut row), &text[start..end]));
                start = end;
                state = State::Start;
            }
            '"' => return Err("unexpected quote in CSV".into()),
            _ if state == State::Closed => {
                return Err("unexpected character after CSV quote".into());
            }
            _ => {
                cell.push(c);
                state = State::Unquoted;
            }
        }
    }
    if state == State::Quoted {
        return Err("unclosed CSV quote".into());
    }
    if !row.is_empty() || state != State::Start {
        row.push(cell);
        rows.push((row, &text[start..]));
    }
    Ok(rows)
}

fn law_key(node: &Node) -> Option<(&str, &str)> {
    let mut parts = node.id.split('#').next()?.split(':');
    if parts.next()? != "KR" {
        return None;
    }
    parts.next()?;
    let id = parts.next()?;
    let date = parts.next()?;
    parts.next().is_none().then_some((id, date))
}

#[derive(Default)]
struct SlotInfo {
    status: String,
    files: BTreeSet<String>,
}

#[derive(Default)]
struct ArticleSlots<'a> {
    total: usize,
    counts: [usize; 7],
    files: BTreeSet<&'a str>,
}

pub fn compute(
    laws: &[Law],
    graph: &Graph,
    contracts: &[Contract],
    prior: Option<&str>,
    labels: &Labels<'_>,
) -> InputResult<Tables> {
    let current_ids: BTreeSet<_> = laws.iter().map(|law| law.id.as_str()).collect();
    let mut rows = Vec::<(String, String, String)>::new();
    if let Some(prior) = prior {
        let normalized = prior.replace("\r\n", "\n").replace('\r', "\n");
        let old = csv_records(&normalized)?;
        if old
            .first()
            .is_none_or(|(row, _)| row.iter().map(String::as_str).ne(LAW_HEADER))
        {
            return Err("existing progress CSV header differs from schema".into());
        }
        for (row, raw) in old.into_iter().skip(1) {
            if row.len() != LAW_HEADER.len() || row[0].is_empty() {
                return Err("invalid existing progress CSV row".into());
            }
            if !current_ids.contains(row[0].as_str()) {
                let raw = if raw.ends_with('\n') {
                    raw.to_owned()
                } else {
                    format!("{raw}\n")
                };
                rows.push((row[0].clone(), row[2].clone(), raw));
            }
        }
    }

    let mut slots = BTreeMap::<&str, SlotInfo>::new();
    for contract in contracts {
        for slot in &contract.slots {
            let Some(node) = graph.nodes.get(&slot.node) else {
                continue;
            };
            if node.article_id().is_none() || node.kind == "article" {
                return Err(format!("invalid progress slot: {}", slot.node));
            }
            if !STATUSES.contains(&slot.status.as_str()) {
                return Err(format!(
                    "invalid progress slot status: {} {}",
                    slot.node, slot.status
                ));
            }
            let info = slots.entry(&slot.node).or_default();
            if !info.status.is_empty() && info.status != slot.status {
                return Err(format!("conflicting progress slot status: {}", slot.node));
            }
            info.status.clone_from(&slot.status);
            info.files.insert(contract.lean_file.clone());
        }
    }

    let mut by_law = BTreeMap::<(&str, &str), Vec<&Node>>::new();
    for node in graph.nodes.values() {
        let key =
            law_key(node).ok_or_else(|| format!("invalid graph node identity: {}", node.id))?;
        by_law.entry(key).or_default().push(node);
    }
    let mut review_counts = BTreeMap::<(&str, &str), usize>::new();
    for review in contracts.iter().flat_map(|c| &c.review_queue) {
        let keys: BTreeSet<_> = review
            .nodes
            .iter()
            .filter_map(|id| graph.nodes.get(id))
            .filter_map(law_key)
            .collect();
        for key in keys {
            *review_counts.entry(key).or_default() += 1;
        }
    }
    let mut article_rows = Vec::new();
    for law in laws {
        let key = (law.id.as_str(), law.effective.as_str());
        let law_nodes = by_law.get(&key).map_or(&[][..], Vec::as_slice);
        let mut total = 0;
        let mut counts = [0usize; 7];
        let mut article_slots = BTreeMap::<&str, ArticleSlots<'_>>::new();
        for node in law_nodes {
            if node.kind == "article" || node.kind == "law" {
                continue;
            }
            total += 1;
            let article = node
                .article_id()
                .ok_or_else(|| format!("missing article id {}", node.id))?;
            let entry = article_slots.entry(article).or_default();
            entry.total += 1;
            if let Some(slot) = slots.get(node.id.as_str()) {
                let index = STATUSES
                    .iter()
                    .position(|status| *status == slot.status)
                    .ok_or_else(|| format!("invalid slot status {}", slot.status))?;
                counts[index] += 1;
                entry.counts[index] += 1;
                entry.files.extend(slot.files.iter().map(String::as_str));
            }
        }
        let depth = if counts.iter().sum::<usize>() == 0 {
            "L1".to_owned()
        } else {
            format!(
                "L1; L2 {}/{total}; L3 {}/{total}",
                counts[4],
                counts[..4].iter().sum::<usize>()
            )
        };
        let reviews = review_counts.get(&key).copied().unwrap_or_default();
        let row = [
            law.id.clone(),
            law.name.clone(),
            law.effective.clone(),
            depth,
            labels.wave.into(),
            labels.build.into(),
            labels.numbers.into(),
            labels.sample.into(),
            reviews.to_string(),
            labels.date.into(),
        ];
        rows.push((law.id.clone(), law.effective.clone(), csv_row(row)));

        for (article, slots) in article_slots {
            if slots.files.is_empty() {
                continue;
            }
            let (_, number) = article.split_once('#').ok_or("missing article number")?;
            let mut row = vec![
                law.id.clone(),
                law.effective.clone(),
                number.to_owned(),
                slots.total.to_string(),
            ];
            row.extend(slots.counts.iter().map(usize::to_string));
            row.push(slots.files.into_iter().collect::<Vec<_>>().join("; "));
            article_rows.push(row);
        }
    }
    rows.sort_by(|a, b| (&a.0, &a.1).cmp(&(&b.0, &b.1)));
    article_rows.sort_by(|a, b| (&a[0], &a[1], &a[2]).cmp(&(&b[0], &b[1], &b[2])));
    let mut law_csv = csv_row(LAW_HEADER);
    let mut articles_csv = csv_row(ARTICLE_HEADER);
    for (_, _, row) in rows {
        law_csv.push_str(&row);
    }
    let article_count = article_rows.len();
    for row in article_rows {
        articles_csv.push_str(&csv_row(row));
    }
    Ok(Tables {
        laws: law_csv,
        articles: articles_csv,
        law_count: laws.len(),
        article_count,
    })
}
