//! S3 machine-read fault candidates. Only body nodes are read: addenda are not in
//! nodes.jsonl, and an article head repeats paragraph 0, so article nodes are skipped.
use crate::{
    Result,
    check::{self, LawData},
    graph::{field, law_dir, location, read_rows},
    sha256, write_json, write_jsonl,
};
use serde_json::{Value, json};
use std::{
    collections::{BTreeMap, BTreeSet},
    fs,
    path::Path,
};

pub fn hangul(c: char) -> bool {
    ('\u{AC00}'..='\u{D7A3}').contains(&c)
}

/// Tier rank by law id code: const 0, act 1, decree 2, rule 3.
pub fn tier_rank(law_id: &str) -> Option<u8> {
    match law_id.split(':').nth(1)? {
        "const" => Some(0),
        "act" => Some(1),
        "decree" => Some(2),
        "rule" => Some(3),
        _ => None,
    }
}

/// Tier name of a law kind (법령구분): ○○부령 becomes 부령.
pub fn tier_name(kind: &str) -> String {
    if kind != "총리령" && kind.ends_with("부령") {
        "부령".into()
    } else {
        kind.into()
    }
}

/// Hierarchy words of an S2 delegation phrase (`evidence`, e.g. 「총리령 또는 법무부령으로 정한다」
/// or older 「재정경제부령이 정하는」).
pub fn authority_words(evidence: &str) -> Vec<&'static str> {
    let euro = evidence
        .split_once("으로")
        .filter(|(h, _)| h.trim_end().ends_with('령'))
        .map(|(h, _)| h.trim());
    let ryeong_i = evidence
        .split_once("령이")
        .map(|(h, _)| evidence[..h.len() + '령'.len_utf8()].trim());
    let head = match (euro, ryeong_i) {
        (Some(a), Some(b)) => {
            if a.len() <= b.len() {
                a
            } else {
                b
            }
        }
        (Some(a), None) => a,
        (None, Some(b)) => b,
        (None, None) => "",
    };
    let mut out = Vec::new();
    for part in head.split(" 또는 ") {
        let p = part.trim();
        if p == "대통령령" {
            out.push("대통령령");
        } else if p == "총리령" {
            out.push("총리령");
        } else if p.ends_with("부령") && p.chars().all(hangul) {
            out.push("부령");
        }
    }
    out.sort_unstable();
    out.dedup();
    out
}

fn is_defining_quote(before: &str, after_raw: &str, open: char, close: char) -> bool {
    let open_pos = if open == close {
        if before.chars().filter(|c| *c == open).count() % 2 == 0 {
            return false;
        }
        before.rfind(open)
    } else {
        before
            .rfind(open)
            .filter(|a| before.rfind(close).is_none_or(|b| a > &b))
    };
    let (Some(op), Some(cl)) = (open_pos, after_raw.find(close)) else {
        return false;
    };
    let pre = before[..op].trim_end();
    let post = after_raw[cl + close.len_utf8()..].trim_start();
    pre.ends_with("에서")
        || ["이란", "란", "이라 함은", "라 함은"]
            .iter()
            .any(|p| post.starts_with(p))
}

fn in_closed_quote(before: &str, after_raw: &str) -> bool {
    (before.chars().filter(|c| *c == '"').count() % 2 == 1 && after_raw.contains('"'))
        || (before
            .rfind('“')
            .is_some_and(|a| before.rfind('”').is_none_or(|b| a > b))
            && after_raw.contains('”'))
}

fn has_inline_list(after: &str) -> bool {
    for pat in ["1.", "가."] {
        for (i, _) in after.match_indices(pat) {
            let prev = after[..i].chars().next_back();
            let next = after[i + pat.len()..].chars().next();
            let left_ok = prev.is_none_or(|c| {
                c.is_whitespace() || matches!(c, '.' | '>' | ')' | ']' | ':' | '\u{3000}')
            });
            let right_ok = next.is_some_and(|c| c.is_whitespace() || hangul(c) || c == '「');
            if left_ok && right_ok {
                return true;
            }
        }
    }
    false
}

pub fn text_authority_words(text: &str) -> Vec<&'static str> {
    let mut out = Vec::new();
    for marker in ["으로", "로", "이"] {
        for (pos, _) in text.match_indices(marker) {
            if marker == "로" && text[..pos].ends_with('으') {
                continue;
            }
            let after_raw = &text[pos + marker.len()..];
            let after = after_raw.trim_start();
            if !after.starts_with("정하")
                && !after.starts_with("정할")
                && !after.starts_with("정한다")
                && !after.starts_with("정한")
            {
                continue;
            }
            let before = &text[..pos];
            let quoted = is_defining_quote(before, after_raw, '"', '"')
                || is_defining_quote(before, after_raw, '“', '”')
                || (before
                    .rfind('‘')
                    .is_some_and(|a| before.rfind('’').is_none_or(|b| a > b))
                    && after_raw.contains('’'))
                || (before
                    .rfind('「')
                    .is_some_and(|a| before.rfind('」').is_none_or(|b| a > b))
                    && after_raw.contains('」'));
            if quoted {
                continue;
            }
            let mut cursor = pos;
            loop {
                let b = text[..cursor].trim_end();
                let word_start = b
                    .char_indices()
                    .rev()
                    .take_while(|(_, c)| hangul(*c))
                    .last()
                    .map_or(b.len(), |(i, _)| i);
                let word = &b[word_start..];
                if word == "대통령령" {
                    out.push("대통령령");
                } else if word == "총리령" {
                    out.push("총리령");
                } else if word.ends_with("부령") {
                    out.push("부령");
                } else if word.ends_with("조례") || word.ends_with("규칙") {
                    let mut p = b[..word_start].trim_end();
                    for _ in 0..3 {
                        if let Some(prev) = ["또는", "이나", "및", ",", "ㆍ", "·"]
                            .iter()
                            .find_map(|sep| p.strip_suffix(sep))
                        {
                            cursor = prev.trim_end().len();
                            p = "";
                            break;
                        }
                        let ws_prev = p
                            .char_indices()
                            .rev()
                            .take_while(|(_, c)| hangul(*c))
                            .last()
                            .map_or(p.len(), |(i, _)| i);
                        if ws_prev == p.len() {
                            break;
                        }
                        p = p[..ws_prev].trim_end();
                    }
                    if p.is_empty() && cursor < word_start {
                        continue;
                    }
                    break;
                } else {
                    break;
                }
                let prefix = b[..word_start].trim_end();
                let next_prefix = ["또는", "이나", "및", ",", "ㆍ", "·"]
                    .iter()
                    .find_map(|sep| prefix.strip_suffix(sep));
                match next_prefix {
                    Some(prev) => cursor = prev.trim_end().len(),
                    None => break,
                }
            }
        }
    }
    out.sort_unstable();
    out.dedup();
    out
}

/// After a citation of an upper article: 「에서 "?○○령으로 정하/정한/정할/정한다」 or
/// 「에 따라 ○○령으로 정하/정한/정할/정한다」.
/// Returns the carried hierarchy word (○○부령 → 부령) and the bytes consumed.
pub fn basis_said(rest: &str) -> Option<(&'static str, usize)> {
    let after = if let Some(r) = rest.strip_prefix("에서") {
        r.trim_start()
            .trim_start_matches(['"', '\u{201C}', '\'', '\u{2018}'])
    } else {
        let r = rest.strip_prefix("에 따라")?;
        let t = r.trim_start();
        if t.len() == r.len() {
            return None;
        }
        t
    };
    let euro = after.split_once("으로").filter(|(a, _)| a.ends_with('령'));
    let ryeong_i = after
        .split_once("령이")
        .map(|(a, t)| (&after[..a.len() + '령'.len_utf8()], t));
    let (authority, tail) = match (euro, ryeong_i) {
        (Some(a), Some(b)) => {
            if a.0.len() <= b.0.len() {
                a
            } else {
                b
            }
        }
        (Some(a), None) => a,
        (None, Some(b)) => b,
        (None, None) => return None,
    };
    if authority.is_empty() || authority.chars().count() > 12 || !authority.chars().all(hangul) {
        return None;
    }
    let tail = tail.trim_start();
    let verb = ["정하", "정할", "정한다", "정한"]
        .iter()
        .find(|v| tail.starts_with(**v))?;
    let said = match authority {
        "대통령령" => "대통령령",
        "총리령" => "총리령",
        a if a.ends_with("부령") => "부령",
        _ => return None,
    };
    Some((said, rest.len() - tail.len() + verb.len()))
}

fn skip_ws(s: &str, i: usize) -> usize {
    let r = &s[i..];
    i + r.len() - r.trim_start().len()
}
fn lit(s: &str, i: usize, w: &str) -> Option<usize> {
    s[i..].starts_with(w).then(|| i + w.len())
}
fn digits_at(s: &str, i: usize, min: usize, max: usize) -> Option<(u32, usize)> {
    let n = s[i..].bytes().take_while(u8::is_ascii_digit).count();
    if n < min || n > max {
        return None;
    }
    Some((s[i..i + n].parse().ok()?, i + n))
}
fn deadline(s: &str, i: usize) -> Option<(u32, usize)> {
    let (y, j) = digits_at(s, i, 4, 4)?;
    let j = lit(s, skip_ws(s, j), "년")?;
    let (m, j) = digits_at(s, skip_ws(s, j), 1, 2)?;
    let j = lit(s, skip_ws(s, j), "월")?;
    let (d, j) = digits_at(s, skip_ws(s, j), 1, 2)?;
    let j = lit(s, skip_ws(s, j), "일")?;
    let j = lit(s, skip_ws(s, j), "까지")?;
    ((1..=12).contains(&m) && (1..=31).contains(&d)).then_some((y * 10000 + m * 100 + d, j))
}

const HISTORICAL_AFTER_DEADLINE: &[&str] = &[
    ":",
    "에 해당",
    "의 기간",
    "사이",
    "종전의",
    "시행되던",
    "적용되던",
    "효력을 가지던",
    "유효하던",
    "존속하던",
    "시행된",
    "공포된",
    "제정된",
    "개정된",
    "폐지된",
    "취득한",
    "설립된",
    "설치된",
    "등록된",
    "허가받은",
    "지정된",
    "신고한",
    "입주한",
    "착공한",
    "준공된",
    "공급받은",
    "공급한",
    "납부한",
    "발행된",
    "체결한",
    "개시한",
    "완료한",
    "종료한",
    "출생한",
    "사망한",
    "발생한",
    "임용된",
    "채용된",
    "근무한",
    "재직한",
    "거주한",
    "종사한",
    "발급받은",
    "면허를 받은",
    "인가를 받은",
    "승인을 받은",
    "선임된",
    "위촉된",
    "출원된",
    "제출된",
    "확정된",
    "지급된",
    "결정된",
    "고시된",
    "공고된",
];

const NON_HISTORICAL_MODIFIERS: &[&str] = &[
    "필요한",
    "관한",
    "대한",
    "위한",
    "따른",
    "의한",
    "인한",
    "정한",
    "일정한",
    "적정한",
    "상당한",
    "적합한",
    "불가피한",
    "부득이한",
    "가능한",
    "어떠한",
    "유사한",
    "동일한",
    "명확한",
    "정확한",
    "충분한",
    "중요한",
    "긴급한",
    "특별한",
    "고유한",
    "특정한",
    "제한",
    "기한",
    "시한",
    "또한",
    "관련한",
    "비롯한",
];

fn strip_inline_asides(s: &str) -> String {
    let mut out = String::with_capacity(s.len().min(256));
    let mut paren = 0usize;
    let mut quote = false;
    for c in s.chars() {
        match c {
            '(' => paren += 1,
            ')' if paren > 0 => paren -= 1,
            '「' if paren == 0 => quote = true,
            '」' if paren == 0 && quote => quote = false,
            _ if paren == 0 && !quote => out.push(c),
            _ => {}
        }
    }
    out
}

fn historical_cutoff_after(raw_after: &str) -> bool {
    let after = raw_after.trim_start();
    if HISTORICAL_AFTER_DEADLINE
        .iter()
        .any(|p| after.starts_with(p))
    {
        return true;
    }
    if raw_after.starts_with(['는', '로', '에']) {
        return false;
    }
    let cleaned = strip_inline_asides(after);
    let clause = cleaned
        .split(['.', ',', ';', ')', ']', '。'])
        .next()
        .unwrap_or("");
    let limit = clause
        .char_indices()
        .nth(55)
        .map_or(clause.len(), |(i, _)| i);
    for w in clause[..limit].split_whitespace() {
        let w = w.trim_matches(|c: char| !hangul(c));
        if w.chars().count() < 2 || NON_HISTORICAL_MODIFIERS.contains(&w) {
            continue;
        }
        if [
            "된",
            "되는",
            "한",
            "받은",
            "되던",
            "하던",
            "있던",
            "지낸",
            "거친",
            "해당하는",
            "해당하게",
        ]
        .iter()
        .any(|s| w.ends_with(s))
        {
            return true;
        }
    }
    false
}

fn closed_historical_range(before: &str, after: &str) -> bool {
    let tail: String = before
        .trim_end()
        .chars()
        .rev()
        .take(20)
        .collect::<Vec<_>>()
        .into_iter()
        .rev()
        .collect();
    if !tail.ends_with("일부터") {
        return false;
    }
    let head = after
        .trim_start()
        .split(['.', ',', ';', ')', ']', '。'])
        .next()
        .unwrap_or("");
    let action_verbs = ["신고", "신청", "제출", "납부", "가입", "등록", "보고"];
    !action_verbs.iter().any(|v| head.contains(v))
}

pub fn expired_hits(text: &str, as_of: u32) -> Vec<(u32, usize, usize)> {
    let b = text.as_bytes();
    let mut seen = BTreeMap::new();
    for i in 0..b.len() {
        if b[i].is_ascii_digit()
            && (i == 0 || !b[i - 1].is_ascii_digit())
            && let Some((date, end)) = deadline(text, i)
            && date < as_of
        {
            if historical_cutoff_after(&text[end..])
                || closed_historical_range(&text[..i], &text[end..])
            {
                continue;
            }
            seen.entry(date).or_insert((i, end));
        }
    }
    seen.into_iter().map(|(d, (s, e))| (d, s, e)).collect()
}

const NAME_TAILS: &[&str] = &[
    "장관", "령", "의", "와", "과", "는", "은", "이", "가", "을", "를", "에", "로", "및",
];

/// Old ministry names (not in `current`) with a non-Hangul left edge and an allowed right edge.
pub fn stale_hits<'a>(
    text: &str,
    current: &BTreeSet<String>,
    old: &'a [(String, String)],
) -> Vec<(&'a str, &'a str, usize, usize)> {
    let mut out = Vec::new();
    for (name, source) in old {
        if name.is_empty() || current.contains(name) {
            continue;
        }
        for (s, _) in text.match_indices(name.as_str()) {
            let e = s + name.len();
            if text[..s].chars().next_back().is_some_and(hangul) {
                continue;
            }
            let before = text[..s].trim_end();
            let historical_prefix =
                ["종전의", "종전", "옛", "구", "이전의", "전의"]
                    .iter()
                    .any(|p| {
                        before
                            .strip_suffix(p)
                            .is_some_and(|head| !head.chars().next_back().is_some_and(hangul))
                    });
            if historical_prefix {
                continue;
            }
            let sent_before = text[..s].rsplit(['.', '。', ';']).next().unwrap_or("");
            if sent_before.contains("종전의 법")
                || sent_before.contains("개정되기 전")
                || (sent_before.contains("법률 제") && sent_before.contains("개정법률"))
            {
                continue;
            }
            let rest = &text[e..];
            let promulgation_cite = ["령 제", "고시 제", "훈령 제", "예규 제"].iter().any(|p| {
                rest.strip_prefix(p)
                    .is_some_and(|r| r.bytes().next().is_some_and(|b| b.is_ascii_digit()))
            });
            if promulgation_cite {
                continue;
            }
            let tail_ok = rest.chars().next().is_none_or(|c| !hangul(c))
                || NAME_TAILS.iter().any(|t| rest.starts_with(t));
            if tail_ok {
                out.push((name.as_str(), source.as_str(), s, e));
                break;
            }
        }
    }
    out
}

fn numeral(c: char) -> Option<u64> {
    "영일이삼사오육칠팔구"
        .chars()
        .position(|x| x == c)
        .map(|p| p as u64)
}
fn numeral_char(c: char) -> bool {
    numeral(c).is_some() || "십백천만억".contains(c)
}
/// Sino-Korean numeral value (영·일~구·십·백·천·만·억).
pub fn korean_number(s: &str) -> Option<u64> {
    let (mut total, mut section, mut digit) = (0u64, 0u64, None::<u64>);
    for c in s.chars() {
        if let Some(d) = numeral(c) {
            if digit.is_some() {
                return None;
            }
            digit = Some(d);
            continue;
        }
        let small = match c {
            '십' => 10,
            '백' => 100,
            '천' => 1000,
            _ => 0,
        };
        if small > 0 {
            section = section.checked_add(digit.take().unwrap_or(1).checked_mul(small)?)?;
            continue;
        }
        let big = match c {
            '만' => 10_000u64,
            '억' => 100_000_000,
            _ => return None,
        };
        section = section.checked_add(digit.take().unwrap_or(0))?;
        if section == 0 {
            section = 1;
        }
        total = total.checked_add(section.checked_mul(big)?)?;
        section = 0;
    }
    total.checked_add(section)?.checked_add(digit.unwrap_or(0))
}
fn ascii_number(s: &str) -> Option<u64> {
    if s.is_empty() || !s.bytes().all(|b| b.is_ascii_digit() || b == b',') {
        return None;
    }
    s.replace(',', "").parse().ok()
}

/// 「N(한글 수)」 and 「한글 수(N)」 occurrences: (digits, spelled, start, end).
pub fn figure_hits(text: &str) -> Vec<(u64, u64, usize, usize)> {
    let mut out = Vec::new();
    let mut prev: Option<char> = None;
    for (i, c) in text.char_indices() {
        let starts_digit =
            c.is_ascii_digit() && prev.is_none_or(|p| !p.is_ascii_digit() && p != ',');
        let starts_word = numeral_char(c) && prev.is_none_or(|p| !hangul(p));
        prev = Some(c);
        if !starts_digit && !starts_word {
            continue;
        }
        let rest = &text[i..];
        let Some(open) = rest
            .char_indices()
            .take(16)
            .find(|(_, c)| *c == '(')
            .map(|(j, _)| j)
        else {
            continue;
        };
        let head = &rest[..open];
        let Some(close) = rest[open..].find(')') else {
            continue;
        };
        let inner = &rest[open + 1..open + close];
        let end = i + open + close + 1;
        let formula_adj = text[..i]
            .trim_end()
            .chars()
            .next_back()
            .is_some_and(|c| matches!(c, '×' | '÷' | '=' | '*' | '/'))
            || text[end..]
                .trim_start()
                .chars()
                .next()
                .is_some_and(|c| matches!(c, '×' | '÷' | '=' | '*' | '/'));
        if formula_adj {
            continue;
        }
        if starts_digit && let Some(d) = ascii_number(head) {
            if !inner.is_empty()
                && !(inner == "일" && d != 1)
                && inner.chars().all(numeral_char)
                && let Some(w) = korean_number(inner)
            {
                out.push((d, w, i, end));
            }
        } else if starts_word
            && !head.is_empty()
            && head.chars().count() <= 12
            && head.chars().all(numeral_char)
            && let (Some(w), Some(d)) = (korean_number(head), ascii_number(inner))
        {
            out.push((d, w, i, end));
        }
    }
    out
}

fn char_floor(s: &str, mut i: usize) -> usize {
    while !s.is_char_boundary(i) {
        i -= 1;
    }
    i
}
/// The byte window of up to `n` characters on each side of [start, end).
pub fn window(text: &str, start: usize, end: usize, n: usize) -> (usize, usize) {
    let s = text[..start]
        .char_indices()
        .rev()
        .nth(n.saturating_sub(1))
        .map_or(0, |(i, _)| i);
    let e = text[end..]
        .char_indices()
        .nth(n)
        .map_or(text.len(), |(i, _)| end + i);
    (char_floor(text, s), e)
}
fn matched(text: &str, start: usize, end: usize) -> Value {
    json!({"text": text.get(start..end).unwrap_or(""), "start": start, "end": end})
}

fn family(kind: &str) -> &'static str {
    match kind {
        "designationGap" | "duplicateDesignation" => "numbering",
        "figureSlip" | "missingList" => "wording",
        "expired" | "staleName" => "outdated",
        _ => "reference",
    }
}
/// Method follows the evidence form (LawKr.Kernel.Fault Evidence.method).
pub fn method(evidence: &str) -> &'static str {
    if matches!(
        evidence,
        "noImpl" | "figures" | "pastDate" | "oldName" | "noDelegWord"
    ) {
        "machine"
    } else {
        "proof"
    }
}

struct Candidate<'a> {
    kind: &'a str,
    rule: &'a str,
    target: Option<&'a str>,
    extra: &'a str,
    evidence: Value,
    matched: Value,
    note: String,
}
fn fault(law: &LawData, site: &Value, c: Candidate<'_>) -> Result<Value> {
    let site_id = field(site, "id")?;
    let (_, _, path) = location(site_id).ok_or("invalid fault site")?;
    let words = field(site, "text")?;
    let target = c.target.unwrap_or("-");
    let digest =
        sha256(format!("{}\0{site_id}\0{target}\0{}\0{words}", c.kind, c.extra).as_bytes());
    let id = format!("{}:{site_id}:{target}:{}", c.kind, &digest[..16]);
    let ev = field(&c.evidence, "kind")?.to_owned();
    let span = [
        c.matched["start"].as_u64().unwrap_or(0),
        c.matched["end"].as_u64().unwrap_or(0),
    ];
    Ok(
        json!({"id":id,"family":family(c.kind),"kind":c.kind,"method":method(&ev),"rule":c.rule,
        "site":site_id,"site_path":path,"target":c.target,"evidence":c.evidence,"words":words,
        "quote_span":span,"matched":c.matched,"note":c.note,"law_id":law.law_id,"law_name":law.law_name}),
    )
}

/// Mirror of the kernel `noChildren` check.
pub fn no_children(sec: &check::Section, path: &str) -> bool {
    let prefix = format!("{path}/");
    sec.has(path) && !sec.subs.iter().any(|(p, _)| p.starts_with(&prefix))
}

pub struct Args<'a> {
    pub graph: &'a Path,
    pub corpus: &'a Path,
    pub list: Option<&'a Path>,
    pub old_names: Option<&'a Path>,
    pub as_of: &'a str,
    pub out: &'a Path,
}

fn read_old_names(path: &Path) -> Result<Vec<(String, String)>> {
    let text = fs::read_to_string(path)?;
    let mut lines = text.lines();
    let header: Vec<_> = lines
        .next()
        .ok_or("empty old-names table")?
        .split('\t')
        .collect();
    let col = |n: &str| {
        header
            .iter()
            .position(|h| h.trim_start_matches('\u{feff}') == n)
            .ok_or_else(|| format!("old-names table lacks {n}"))
    };
    let (ni, si) = (col("name")?, col("source")?);
    let mut out = Vec::new();
    for line in lines.filter(|l| !l.trim().is_empty()) {
        let cells: Vec<_> = line.split('\t').collect();
        let name = cells.get(ni).ok_or("short old-names row")?.trim();
        let source = cells.get(si).ok_or("short old-names row")?.trim();
        out.push((name.to_owned(), source.to_owned()));
    }
    out.sort();
    out.dedup();
    Ok(out)
}

/// Current ministry names: 정부조직법 body (machine-read, with node ids) and 소관부처 of the list.
pub fn current_names(gov_nodes: &[Value], list: &[Value]) -> Vec<(String, String, Option<String>)> {
    let mut out = BTreeSet::new();
    for n in gov_nodes {
        if n["kind"] == "article" || n["status"].as_str().is_some_and(|s| s != "inForce") {
            continue;
        }
        let (Some(id), Some(text)) = (n["id"].as_str(), n["text"].as_str()) else {
            continue;
        };
        let mut names = Vec::new();
        for marker in ["을 둔다", "를 둔다", "장관"] {
            for (i, _) in text.match_indices(marker) {
                let name: String = {
                    let mut v: Vec<char> =
                        text[..i].chars().rev().take_while(|c| hangul(*c)).collect();
                    v.reverse();
                    v.into_iter().collect()
                };
                names.push(name);
            }
        }
        // An item that is only a name: 「1. 기획재정부」.
        if let Some((num, name)) = text.split_once(". ")
            && crate::digits(num)
            && name.chars().all(hangul)
        {
            names.push(name.to_owned());
        }
        for name in names {
            if name.chars().count() >= 2
                && name != "행정각부"
                && (name.ends_with('부') || name.ends_with('처') || name.ends_with('청'))
            {
                out.insert((name, "gov_org".to_owned(), Some(id.to_owned())));
            }
        }
    }
    for row in list {
        if let Some(s) = row["소관부처"].as_str() {
            for name in s
                .split([',', '、'])
                .map(str::trim)
                .filter(|x| !x.is_empty())
            {
                out.insert((name.to_owned(), "list".to_owned(), None));
            }
        }
    }
    out.into_iter().collect()
}

fn count(map: &mut BTreeMap<String, usize>, key: &str) {
    *map.entry(key.to_owned()).or_default() += 1;
}

pub fn run(a: &Args<'_>) -> Result<()> {
    if a.as_of.len() != 8 || !crate::digits(a.as_of) {
        return Err("--as-of must be YYYYMMDD".into());
    }
    let as_of: u32 = a.as_of.parse()?;
    let metas = read_rows(&a.graph.join("laws.jsonl"))?;
    let laws = check::load_laws(a.graph)?;
    let by_id: BTreeMap<&str, &LawData> = laws.iter().map(|l| (l.id.as_str(), l)).collect();
    let meta_by_id: BTreeMap<&str, &Value> = metas
        .iter()
        .map(|m| Ok((field(m, "id")?, m)))
        .collect::<Result<_>>()?;
    let list_path = a
        .list
        .map_or_else(|| a.corpus.join("laws.jsonl"), Path::to_path_buf);
    let list = read_rows(&list_path)?;
    let mut gov_nodes = Vec::new();
    for m in &metas {
        if field(m, "law_name")? == "정부조직법" {
            gov_nodes.extend(read_rows(&law_dir(a.graph, m)?.join("nodes.jsonl"))?);
        }
    }
    let names = current_names(&gov_nodes, &list);
    let current: BTreeSet<String> = names.iter().map(|n| n.0.clone()).collect();
    let old = match a.old_names {
        Some(p) => read_old_names(p)?,
        None => Vec::new(),
    };
    let mut cites: BTreeMap<(String, String), BTreeSet<String>> = BTreeMap::new();
    let mut words: BTreeMap<String, BTreeMap<(String, String), BTreeSet<&'static str>>> =
        BTreeMap::new();
    let mut img_nodes: BTreeMap<String, BTreeSet<(String, String)>> = BTreeMap::new();
    for m in &metas {
        let id = field(m, "id")?;
        let dir = law_dir(a.graph, m)?;
        let mut node_rows = read_rows(&dir.join("nodes.jsonl"))?;
        node_rows.sort_by_key(|n| n["source"]["p_index"].as_u64().unwrap_or(0));
        let mut p_locations: Vec<(u64, String, String)> = Vec::new();
        for n in &node_rows {
            if matches!(n["kind"].as_str(), Some("article" | "law"))
                || n["status"].as_str().is_some_and(|s| s != "inForce")
            {
                continue;
            }
            if let Some((_, key, path)) = n["id"].as_str().and_then(location) {
                if let Some(pidx) = n["source"]["p_index"].as_u64() {
                    p_locations.push((pidx, key.clone(), path.clone()));
                }
                let txt = n["text"].as_str().unwrap_or("");
                if txt.contains("[그림:") {
                    img_nodes
                        .entry(id.to_owned())
                        .or_default()
                        .insert((key.clone(), path.clone()));
                }
                let ws = text_authority_words(txt);
                if !ws.is_empty() {
                    words
                        .entry(id.to_owned())
                        .or_default()
                        .entry((key, path))
                        .or_default()
                        .extend(ws);
                }
            }
        }
        let diag_path = dir.join("diagnostics.jsonl");
        if diag_path.is_file() && !p_locations.is_empty() {
            for d in read_rows(&diag_path)? {
                if d["code"].as_str() != Some("unrecognized_designation") {
                    continue;
                }
                let Some(pidx) = d["p_index"].as_u64() else {
                    continue;
                };
                let ws = text_authority_words(d["detail"].as_str().unwrap_or(""));
                if ws.is_empty() {
                    continue;
                }
                if let Some((_, key, path)) =
                    p_locations.iter().rev().find(|(pi, _, _)| *pi <= pidx)
                {
                    words
                        .entry(id.to_owned())
                        .or_default()
                        .entry((key.clone(), path.clone()))
                        .or_default()
                        .extend(ws);
                }
            }
        }
        for e in read_rows(&dir.join("edges.jsonl"))? {
            if let (Some(t), Some(k)) = (e["target_law"].as_str(), e["target_key"].as_str()) {
                cites
                    .entry((id.to_owned(), t.to_owned()))
                    .or_default()
                    .insert(k.to_owned());
            }
            if e["kind"] == "delegation"
                && let Some((_, key, path)) = location(field(&e, "from")?)
            {
                let ws = authority_words(e["evidence"].as_str().unwrap_or(""));
                words
                    .entry(id.to_owned())
                    .or_default()
                    .entry((key, path))
                    .or_default()
                    .extend(ws);
            }
        }
    }
    let empty = BTreeSet::new();
    let mut all = Vec::new();
    let mut unresolved = Vec::new();
    let (mut by_rule, mut by_kind, mut by_method) =
        (BTreeMap::new(), BTreeMap::new(), BTreeMap::new());
    let mut unresolved_by: BTreeMap<String, BTreeMap<String, usize>> = BTreeMap::new();
    let (mut figures_seen, mut sub_empty) = (0usize, 0usize);
    for law in &laws {
        let meta = *meta_by_id
            .get(law.id.as_str())
            .ok_or("law without metadata")?;
        let kind = field(meta, "kind")?;
        let rank = tier_rank(&law.id).ok_or("law id without tier")?;
        let dir = law_dir(a.graph, meta)?;
        let nodes: BTreeMap<String, Value> = read_rows(&dir.join("nodes.jsonl"))?
            .into_iter()
            .map(|n| Ok((field(&n, "id")?.to_owned(), n)))
            .collect::<Result<_>>()?;
        let mut faults: BTreeMap<String, Value> = BTreeMap::new();
        let mut add = |v: Value| -> Result<()> {
            faults.entry(field(&v, "id")?.to_owned()).or_insert(v);
            Ok(())
        };
        for n in nodes.values() {
            if matches!(n["kind"].as_str(), Some("article" | "law"))
                || n["status"].as_str().is_some_and(|s| s != "inForce")
            {
                continue;
            }
            let id = field(n, "id")?;
            let text = field(n, "text")?;
            let Some((art, _, path)) = location(id) else {
                continue;
            };
            if let Some(sec) = law.section(&art)
                && !text.contains("[그림:")
            {
                for phrase in ["다음 각 호", "다음 각 목"] {
                    if let Some(s) = text.find(phrase)
                        && no_children(sec, &path)
                        && !in_closed_quote(&text[..s], &text[s + phrase.len()..])
                        && !has_inline_list(&text[s + phrase.len()..])
                    {
                        let depth = path.split('/').count() + 1;
                        let prefix = format!("{path}/");
                        let others: Vec<&str> = sec
                            .subs
                            .iter()
                            .map(|x| x.0.as_str())
                            .filter(|p| p.split('/').count() == depth && !p.starts_with(&prefix))
                            .take(5)
                            .collect();
                        let note = if others.is_empty() {
                            String::new()
                        } else {
                            format!(
                                "같은 조의 다른 자리 아래 하위 자리 있음: {}",
                                others.join(", ")
                            )
                        };
                        add(fault(
                            law,
                            n,
                            Candidate {
                                kind: "missingList",
                                rule: "missingList",
                                target: None,
                                extra: phrase,
                                evidence: json!({"kind":"noChildren","law":law.id,"key":sec.key,"section_id":sec.id,"args":[path]}),
                                matched: matched(text, s, s + phrase.len()),
                                note,
                            },
                        )?)?;
                        break;
                    }
                }
            }
            for (date, s, e) in expired_hits(text, as_of) {
                let (ws, we) = window(text, s, e, 40);
                let mut m = matched(text, ws, we);
                m["hit"] = matched(text, s, e);
                add(fault(
                    law,
                    n,
                    Candidate {
                        kind: "expired",
                        rule: "expired",
                        target: None,
                        extra: &date.to_string(),
                        evidence: json!({"kind":"pastDate","args":[date.to_string(), a.as_of]}),
                        matched: m,
                        note: String::new(),
                    },
                )?)?;
            }
            for (name, source, s, e) in stale_hits(text, &current, &old) {
                add(fault(
                    law,
                    n,
                    Candidate {
                        kind: "staleName",
                        rule: "staleName",
                        target: None,
                        extra: name,
                        evidence: json!({"kind":"oldName","args":[name, source]}),
                        matched: matched(text, s, e),
                        note: String::new(),
                    },
                )?)?;
            }
            for (d, w, s, e) in figure_hits(text) {
                figures_seen += 1;
                if d != w {
                    add(fault(
                        law,
                        n,
                        Candidate {
                            kind: "figureSlip",
                            rule: "figureSlip",
                            target: None,
                            extra: &format!("{s}"),
                            evidence: json!({"kind":"figures","args":[d.to_string(), w.to_string()]}),
                            matched: matched(text, s, e),
                            note: String::new(),
                        },
                    )?)?;
                }
            }
        }
        for e in read_rows(&dir.join("edges.jsonl"))? {
            let from = field(&e, "from")?;
            let Some(site) = nodes.get(from) else {
                continue;
            };
            let text = field(site, "text")?;
            let span = (
                e["span"][0].as_u64().unwrap_or(0) as usize,
                e["span"][1].as_u64().unwrap_or(0) as usize,
            );
            if e["kind"] == "delegation" && kind == "법률" {
                let ev = e["evidence"].as_str().unwrap_or("");
                if ev.ends_with("정하는")
                    && (text.contains("그 밖에")
                        || text.contains("그 밖의")
                        || text.contains("기타 "))
                {
                    continue;
                }
                let sub = e["target_law"].as_str().and_then(|t| by_id.get(t));
                let ministry_mismatch = sub.is_some_and(|s| {
                    let head = ev
                        .split_once("으로")
                        .map(|(h, _)| h.trim())
                        .or_else(|| {
                            ev.split_once("령이")
                                .map(|(h, _)| ev[..h.len() + '령'.len_utf8()].trim())
                        })
                        .unwrap_or("");
                    let sub_kind = meta_by_id
                        .get(s.id.as_str())
                        .and_then(|m| m["kind"].as_str())
                        .unwrap_or("");
                    let prime_mismatch = (head == "총리령" && sub_kind != "총리령")
                        || (head.ends_with("부령")
                            && head != "부령"
                            && !head.contains(' ')
                            && sub_kind == "총리령");
                    let bulyeong_mismatch = head.ends_with("부령")
                        && head != "부령"
                        && !head.contains(' ')
                        && sub_kind.ends_with("부령")
                        && sub_kind != head
                        && head
                            .strip_suffix('령')
                            .is_some_and(|ministry| current.contains(ministry));
                    prime_mismatch || bulyeong_mismatch
                });
                let Some(sub) = sub.filter(|_| e.get("reason").is_none() && !ministry_mismatch)
                else {
                    let mut row = e.clone();
                    row["rule"] = json!("delegationGap");
                    row["reason"] = json!("sub_missing");
                    row["graph_reason"] = e.get("reason").cloned().unwrap_or(Value::Null);
                    count(
                        unresolved_by.entry("delegationGap".into()).or_default(),
                        "sub_missing",
                    );
                    unresolved.push(row);
                    continue;
                };
                if sub.sections.is_empty() {
                    sub_empty += 1;
                    continue;
                }
                let (_, art, _) = location(from).ok_or("invalid delegation source")?;
                let list = cites
                    .get(&(sub.id.clone(), law.id.clone()))
                    .unwrap_or(&empty);
                if !list.contains(&art) {
                    let cs: Vec<&String> = list.iter().collect();
                    add(fault(
                        law,
                        site,
                        Candidate {
                            kind: "delegationGap",
                            rule: "delegationGap",
                            target: Some(sub.id.as_str()),
                            extra: &art,
                            evidence: json!({"kind":"noImpl","law":sub.id,"key":null,"section_id":null,"args":[&art],"cites":cs}),
                            matched: matched(text, span.0, span.1),
                            note: String::new(),
                        },
                    )?)?;
                }
                continue;
            }
            if rank < 2 {
                continue;
            }
            let Some(key) = e["target_key"].as_str() else {
                continue;
            };
            let Some((said, used)) = text.get(span.1..).and_then(basis_said) else {
                continue;
            };
            if text.get(span.1..).is_some_and(|r| r.starts_with("에 따라"))
                && said != tier_name(kind)
            {
                continue;
            }
            let upper = e["target_law"].as_str();
            if upper.and_then(tier_rank).is_some_and(|r| r >= rank) {
                continue;
            }
            let found_law = upper.filter(|u| by_id.contains_key(u));
            let (Some(upper), true) = (found_law, e["resolved"] == true) else {
                let mut row = e.clone();
                row["rule"] = json!("basisGap");
                let reason = e["reason"].as_str().unwrap_or(match upper {
                    None => "unresolved",
                    Some(u) if !by_id.contains_key(u) => "not_fetched",
                    Some(_) => "missing",
                });
                row["reason"] = json!(reason);
                count(unresolved_by.entry("basisGap".into()).or_default(), reason);
                unresolved.push(row);
                continue;
            };
            let tp = e["target_path"].as_str().unwrap_or("");
            let prefix = format!("{tp}/");
            if img_nodes.get(upper).is_some_and(|set| {
                set.iter()
                    .any(|(k, p)| k == key && (tp.is_empty() || p == tp || p.starts_with(&prefix)))
            }) {
                continue;
            }
            let mut found: BTreeSet<&str> = BTreeSet::new();
            if let Some(map) = words.get(upper) {
                for ((k, p), ws) in map {
                    if k == key && (tp.is_empty() || p == tp || p.starts_with(&prefix)) {
                        found.extend(ws.iter().copied());
                    }
                }
            }
            if !found.contains(said) {
                let found: Vec<&str> = found.into_iter().collect();
                add(fault(
                    law,
                    site,
                    Candidate {
                        kind: "basisGap",
                        rule: "basisGap",
                        target: e["to"].as_str(),
                        extra: said,
                        evidence: json!({"kind":"noDelegWord","args":[said],"found":found}),
                        matched: matched(text, span.0, span.1 + used),
                        note: String::new(),
                    },
                )?)?;
            }
        }
        for v in faults.into_values() {
            count(&mut by_rule, field(&v, "rule")?);
            count(&mut by_kind, field(&v, "kind")?);
            count(&mut by_method, field(&v, "method")?);
            all.push(v);
        }
    }
    write_jsonl(&a.out.join("faults.jsonl"), &all)?;
    write_jsonl(&a.out.join("unresolved.jsonl"), &unresolved)?;
    let name_rows: Vec<Value> = names
        .iter()
        .map(|(n, s, node)| json!({"name":n,"source":s,"node":node}))
        .collect();
    write_jsonl(&a.out.join("current_names.jsonl"), &name_rows)?;
    let old_file = a
        .old_names
        .and_then(|p| p.file_name())
        .map(|f| f.to_string_lossy().into_owned());
    for rule in [
        "delegationGap",
        "basisGap",
        "missingList",
        "expired",
        "staleName",
        "figureSlip",
    ] {
        by_rule.entry(rule.to_owned()).or_insert(0);
    }
    write_json(
        &a.out.join("machine_summary.json"),
        &json!({"as_of":a.as_of,"laws":laws.len(),"faults":all.len(),"by_rule":by_rule,"by_kind":by_kind,
        "by_method":by_method,"unresolved":unresolved.len(),"unresolved_by_rule":unresolved_by,
        "current_names":names.len(),"current_names_gov_org":names.iter().filter(|n|n.1=="gov_org").count(),
        "old_names":old.len(),"old_names_file":old_file,"staleName_ran":a.old_names.is_some(),
        "figure_patterns_seen":figures_seen,"delegation_to_empty_sub":sub_empty}),
    )
}
