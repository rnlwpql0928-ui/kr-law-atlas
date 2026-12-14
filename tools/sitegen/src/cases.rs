use crate::{
    Reader, Result,
    config::Config,
    graph::{Graph, safe_key},
};
use serde::{Deserialize, Serialize};
use std::collections::BTreeSet;
#[derive(Clone, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Case {
    pub schema: String,
    pub prec_id: String,
    pub case_no: String,
    pub court: String,
    pub decided: String,
    pub case_name: String,
    pub ref_articles_text: String,
    pub source_url: String,
    pub fetched_on: String,
    pub fetched_via: String,
}
#[derive(Clone, Debug, Serialize, PartialEq, Eq)]
pub struct Fragment {
    pub raw: String,
    pub node: Option<String>,
    pub resolved: bool,
    pub historical: bool,
}
pub struct CaseEntry {
    pub case: Case,
    pub fragments: Vec<Fragment>,
}
#[derive(Clone, Debug)]
pub struct LawName {
    pub id: String,
    pub name: String,
    pub aliases: Vec<String>,
}
pub fn law_names(g: &Graph, c: &Config) -> Vec<LawName> {
    g.laws
        .values()
        .map(|l| LawName {
            id: l.id.clone(),
            name: l.name.clone(),
            aliases: c
                .laws
                .get(&l.law_id)
                .map_or_else(Vec::new, |x| x.aliases.clone()),
        })
        .collect()
}
fn same(s: &str) -> Option<(&str, &str)> {
    let s = s.strip_prefix("같은")?.trim_start();
    for w in ["법", "조", "항"] {
        if let Some(rest) = s.strip_prefix(w) {
            return Some((w, rest.trim_start()));
        }
    }
    None
}
fn digits(s: &str) -> Option<(&str, &str)> {
    let s = s.trim_start();
    let n = s.bytes().take_while(u8::is_ascii_digit).count();
    if n == 0 {
        None
    } else {
        Some((&s[..n], s[n..].trim_start()))
    }
}
fn starts_number(s: &str) -> bool {
    s.strip_prefix("제").and_then(digits).is_some()
}
fn number<'a>(s: &'a str, unit: &str) -> Option<(String, &'a str)> {
    let (n, tail) = digits(s.strip_prefix('제')?)?;
    let tail = tail.strip_prefix(unit)?.trim_start();
    if let Some((b, tail)) = tail.strip_prefix('의').and_then(digits) {
        return Some((format!("{n}_{b}"), tail));
    }
    Some((n.into(), tail))
}
fn strip_number_marker(s: &str) -> &str {
    let Some((n, tail)) = s.strip_prefix('[').and_then(|s| s.split_once(']')) else {
        return s;
    };
    if !n.is_empty() && n.bytes().all(|b| b.is_ascii_digit()) {
        tail.trim_start()
    } else {
        s
    }
}
pub fn split_parts(text: &str) -> Vec<&str> {
    let mut out = Vec::new();
    let mut start = 0;
    let mut depth = 0usize;
    for (i, ch) in text.char_indices() {
        if ch == '(' {
            depth += 1;
        } else if ch == ')' {
            depth = depth.saturating_sub(1);
        }
        if depth == 0 && matches!(ch, ',' | 'ㆍ' | '·' | '/') {
            let part = strip_number_marker(text[start..i].trim());
            if !part.is_empty() {
                out.push(part);
            }
            start = i + ch.len_utf8();
        } else if depth == 0 && i >= start && ch.is_whitespace() {
            let rest = text[i..].trim_start();
            for w in ["및", "또는"] {
                if let Some(tail) = rest
                    .strip_prefix(w)
                    .filter(|t| t.starts_with(char::is_whitespace))
                {
                    let tail = tail.trim_start();
                    let check = same(tail).map_or(tail, |(_, s)| s);
                    if starts_number(check) {
                        let part = strip_number_marker(text[start..i].trim());
                        if !part.is_empty() {
                            out.push(part);
                        }
                        start = text.len() - tail.len();
                        break;
                    }
                }
            }
        }
    }
    let part = strip_number_marker(text[start..].trim());
    if !part.is_empty() {
        out.push(part);
    }
    out
}
pub fn parse_ref_articles(text: &str, laws: &[LawName], nodes: &BTreeSet<String>) -> Vec<Fragment> {
    let letters = [
        "가", "나", "다", "라", "마", "바", "사", "아", "자", "차", "카", "타", "파", "하",
    ];
    parse_with_letters(text, laws, nodes, &letters)
}
fn parse_with_letters(
    text: &str,
    laws: &[LawName],
    nodes: &BTreeSet<String>,
    letters: &[impl AsRef<str>],
) -> Vec<Fragment> {
    let mut names = laws
        .iter()
        .flat_map(|l| {
            std::iter::once(l.name.as_str())
                .chain(l.aliases.iter().map(String::as_str))
                .map(move |n| (n, l))
        })
        .filter(|(n, _)| !n.is_empty())
        .collect::<Vec<_>>();
    names.sort_by(|(a, l), (b, r)| {
        b.chars()
            .count()
            .cmp(&a.chars().count())
            .then_with(|| a.cmp(b))
            .then_with(|| l.id.cmp(&r.id))
    });
    let (mut law, mut art, mut para, mut item): (
        Option<&LawName>,
        Option<String>,
        Option<String>,
        Option<String>,
    ) = (None, None, None, None);
    let mut out = Vec::new();
    let mut historical = false;
    for part in split_parts(text) {
        let mut rest = part;
        if let Some(old) = rest.strip_prefix("구 ")
            && let Some((version, tail)) = old.split_once(')')
            && version.contains("개정되기 전")
        {
            historical = true;
            law = None;
            art = None;
            para = None;
            item = None;
            rest = tail.trim_start();
        }
        let mut matched = None;
        for (name, l) in &names {
            let quoted = format!("「{name}」");
            let rem = rest
                .strip_prefix(&quoted)
                .or_else(|| rest.strip_prefix(name))
                .map(str::trim_start);
            if let Some(rem) = rem.filter(|s| s.is_empty() || starts_number(s)) {
                matched = Some(*l);
                rest = rem;
                break;
            }
        }
        let mut keep = false;
        if matched.is_none()
            && let Some((unit, tail)) = same(rest)
        {
            rest = tail;
            keep = true;
            if unit == "법" {
                art = None;
                para = None;
                item = None;
            } else if unit == "조" {
                para = None;
                item = None;
            } else {
                item = None;
            }
            if unit == "법" {
                for suffix in ["시행령", "시행규칙"] {
                    if let Some(tail) = rest.strip_prefix(suffix) {
                        rest = tail.trim_start();
                        if let Some(l) = law {
                            let base = l
                                .name
                                .strip_suffix(" 시행령")
                                .or_else(|| l.name.strip_suffix(" 시행규칙"))
                                .unwrap_or(&l.name);
                            let desired = format!("{base} {suffix}");
                            matched = laws.iter().find(|l| l.name == desired);
                        }
                        law = None;
                        art = None;
                        para = None;
                        item = None;
                        break;
                    }
                }
            }
        }
        if let Some(l) = matched {
            historical = false;
            law = Some(l);
            art = None;
            para = None;
            item = None;
        } else if !keep
            && !starts_number(rest)
            && !letters.iter().any(|letter| {
                rest.strip_prefix(letter.as_ref())
                    .is_some_and(|tail| tail.trim_start().starts_with('목'))
            })
        {
            historical = false;
            law = None;
            art = None;
            para = None;
            item = None;
        }
        let mut consumed = false;
        if let Some((n, tail)) = number(rest, "조") {
            art = Some(n);
            para = None;
            item = None;
            rest = tail;
            consumed = true;
        }
        if let Some((n, tail)) = number(rest, "항") {
            para = Some(n);
            item = None;
            rest = tail;
            consumed = true;
        }
        if let Some((n, tail)) = number(rest, "호") {
            item = Some(n);
            rest = tail;
            consumed = true;
        }
        let mut sub = None;
        for (i, letter) in letters.iter().enumerate() {
            if let Some(tail) = rest
                .strip_prefix(letter.as_ref())
                .and_then(|s| s.trim_start().strip_prefix('목'))
            {
                sub = Some(i + 1);
                rest = tail.trim_start();
                consumed = true;
                break;
            }
        }
        let valid = (consumed || keep) && rest.is_empty() && (sub.is_none() || item.is_some());
        let node = law
            .zip(art.as_ref())
            .filter(|_| valid && !historical)
            .map(|(law, art)| {
                let mut n = format!("{}#{art}", law.id);
                if let Some(item) = &item {
                    n.push_str(&format!("-{}-{item}", para.as_deref().unwrap_or("0")));
                    if let Some(sub) = sub {
                        n.push_str(&format!("-{sub}"));
                    }
                } else if let Some(para) = &para {
                    n.push_str(&format!("-{para}"));
                }
                n
            });
        let resolved = node.as_ref().is_some_and(|n| nodes.contains(n));
        out.push(Fragment {
            raw: part.into(),
            node,
            resolved,
            historical,
        });
    }
    out
}
pub fn date(s: &str) -> String {
    if s.len() == 8 && s.bytes().all(|b| b.is_ascii_digit()) {
        format!("{}-{}-{}", &s[..4], &s[4..6], &s[6..])
    } else {
        s.into()
    }
}
pub fn load(
    r: &mut Reader,
    c: &Config,
    g: &Graph,
    j: &crate::config::Jurisdiction,
    warnings: &mut Vec<String>,
) -> Result<Vec<CaseEntry>> {
    let dir = r.root.join(&c.cases_dir);
    if !dir.is_dir() {
        return Err(r.fail(&dir, 1, "판례 폴더 없음"));
    }
    let laws = law_names(g, c);
    let nodes = g.nodes.keys().cloned().collect::<BTreeSet<_>>();
    let mut cases = Vec::new();
    let mut ids = BTreeSet::new();
    for path in r
        .entries(&dir)?
        .into_iter()
        .filter(|p| p.extension().is_some_and(|x| x == "json"))
    {
        let case: Case = r.json(&path)?;
        if case.schema != "law-atlas.case.v1"
            || !safe_key(&case.prec_id)
            || !ids.insert(case.prec_id.clone())
            || case.court != "대법원"
            || case.decided.len() != 8
            || !case.decided.bytes().all(|b| b.is_ascii_digit())
        {
            return Err(r.fail(&path, 1, "판례 schema·ID·법원·선고일 오류"));
        }
        if !crate::html::official_source(&case.source_url) {
            warnings.push(format!("{}: 허용되지 않은 출처 주소", r.name(&path)));
        }
        let fragments =
            parse_with_letters(&case.ref_articles_text, &laws, &nodes, &j.subitem_letters);
        if !fragments.iter().any(|f| f.resolved) {
            return Err(r.fail(&path, 1, "그래프에 이은 판례 참조조문이 없음"));
        }
        cases.push(CaseEntry { case, fragments });
    }
    if cases.is_empty() {
        warnings.push(format!("{}: 판례 0건", r.name(&dir)));
    }
    cases.sort_by(|a, b| a.case.prec_id.cmp(&b.case.prec_id));
    Ok(cases)
}
