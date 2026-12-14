//! 자치법규 본문(`get_ordinance` 응답)을 조·항·호·목 노드로 나누고 상위법 근거 선을 뽑는다.
//!
//! 조례 조문은 항·호·목이 한 덩어리 글로 온다(예: `…말한다.1. 「모자보건법」 … 영유아2. 「감염병…`).
//! 경계 규칙:
//! - 항: 원문자 ①~⑳(그 뒤 `<21>` 꼴), 앞 번호 +1일 때만.
//! - 호: `N.`(또는 `N의M.`) 뒤에 공백·여는 따옴표. 첫 호 `1.`은 앞 글자가 글 처음·공백·문장 끝
//!   (`.`·`>`·`)`·`]`·`:`·`다`·`음`)일 때만, 다음 호부터는 차례(+1 또는 `N의M`)만 본다. 실제 응답에서
//!   둘째 호부터는 `심리치료2.`처럼 명사 뒤에 바로 붙어 오기 때문이다.
//! - 목: `가.`·`나.`… 뒤에 공백, 차례일 때만. 같은 글자 후보가 여럿이면 앞 글자가 한글이 아닌 것을
//!   고르고, 모두 한글 뒤면 첫 것을 고르며 `ambiguous_subitem_marker`를 남긴다(`한다. 다만`과 `다.` 목).
//! - 괄호·꺾쇠·낫표·따옴표 안(`<개정 2025. 4. 9.>`, `(개정, 2017. 2. 6.)`)은 경계로 보지 않는다.
//! - 차례가 아닌 번호는 나누지 않고 `unsplit_designation` 진단을 남긴다.

use crate::{
    Result,
    ordinance::{check_ordinance, serial_of},
    write_json, write_jsonl,
};
use serde_json::{Value, json};
use std::{collections::BTreeMap, fs, path::Path};

const MOK: [char; 28] = [
    '가', '나', '다', '라', '마', '바', '사', '아', '자', '차', '카', '타', '파', '하', '거', '너',
    '더', '러', '머', '버', '서', '어', '저', '처', '커', '터', '퍼', '허',
];

fn opens(c: char) -> bool {
    matches!(
        c,
        '(' | '[' | '<' | '「' | '『' | '“' | '‘' | '〈' | '《' | '{'
    )
}

fn closes(c: char) -> bool {
    matches!(
        c,
        ')' | ']' | '>' | '」' | '』' | '”' | '’' | '〉' | '》' | '}'
    )
}

fn is_hangul(c: char) -> bool {
    ('\u{AC00}'..='\u{D7A3}').contains(&c)
}

fn terminator(c: char) -> bool {
    matches!(c, '.' | '>' | ')' | ']' | ':' | '다' | '음')
}

fn circled(c: char) -> Option<u32> {
    let n = u32::from(c);
    (0x2460..=0x2473).contains(&n).then(|| n - 0x2460 + 1)
}

fn split_digits(s: &str) -> Option<(&str, &str)> {
    let end = s.bytes().take_while(u8::is_ascii_digit).count();
    (end > 0).then(|| s.split_at(end))
}

/// 조 이름(`제5조`, `제5조의2`)을 노드 id 조각(`5`, `5_2`)으로.
pub fn article_key(label: &str) -> Option<String> {
    let rest = label.trim().strip_prefix('제')?;
    let (n, rest) = split_digits(rest)?;
    let rest = rest.strip_prefix('조')?;
    if rest.is_empty() {
        return Some(n.to_owned());
    }
    let (m, rest) = split_digits(rest.strip_prefix('의')?)?;
    rest.is_empty().then(|| format!("{n}_{m}"))
}

/// `s`가 `(`로 시작하면 짝이 맞는 `)` 다음 바이트 위치.
fn balanced_paren(s: &str) -> Option<usize> {
    if !s.starts_with('(') {
        return None;
    }
    let mut depth = 0usize;
    for (i, c) in s.char_indices() {
        if c == '(' {
            depth += 1;
        } else if c == ')' {
            depth = depth.saturating_sub(1);
            if depth == 0 {
                return Some(i + 1);
            }
        }
    }
    None
}

fn split_header<'a>(label: &str, title: &str, content: &'a str) -> Option<(&'a str, &'a str)> {
    let rest = content.strip_prefix(label.trim())?;
    let mut cut = content.len() - rest.len();
    let titled = format!("({title})");
    if !title.is_empty() && rest.starts_with(&titled) {
        cut += titled.len();
    } else if let Some(close) = balanced_paren(rest) {
        cut += close;
    }
    Some(content.split_at(cut))
}

fn deleted_body(body: &str) -> bool {
    body.trim_start().strip_prefix("삭제").is_some_and(|r| {
        let r = r.trim_start();
        r.is_empty() || r.starts_with(['<', '(', '['])
    })
}

/// `<21>` 꼴 항 번호와 바이트 길이.
fn angle_number(s: &str) -> Option<(u32, usize)> {
    let (n, rest) = split_digits(s.strip_prefix('<')?)?;
    rest.starts_with('>').then_some(())?;
    Some((n.parse().ok()?, n.len() + 2))
}

struct Ctx<'a> {
    article: &'a str,
    diagnostics: &'a mut Vec<Value>,
}

impl Ctx<'_> {
    fn diag(&mut self, code: &str, extra: Value) {
        let mut d = json!({"code":code,"article":self.article});
        if let (Some(obj), Value::Object(more)) = (d.as_object_mut(), extra) {
            obj.extend(more);
        }
        self.diagnostics.push(d);
    }
}

/// 항 경계: (바이트 위치, 번호, 표시).
fn paragraph_cuts(body: &str, ctx: &mut Ctx) -> Vec<(usize, u32, String)> {
    let mut cuts = Vec::new();
    let mut expected = 1u32;
    let mut depth = 0usize;
    let mut skip_until = 0usize;
    for (i, c) in body.char_indices() {
        if i < skip_until {
            continue;
        }
        if depth == 0 {
            if let Some(n) = circled(c) {
                if n == expected {
                    cuts.push((i, n, c.to_string()));
                    expected += 1;
                } else {
                    ctx.diag(
                        "unsplit_designation",
                        json!({"level":"paragraph","marker":c.to_string(),"expected":expected,"offset":i}),
                    );
                }
                continue;
            }
            if c == '<'
                && expected >= 21
                && let Some((n, len)) = angle_number(&body[i..])
                && n == expected
            {
                cuts.push((i, n, body[i..i + len].to_owned()));
                expected += 1;
                skip_until = i + len;
                continue;
            }
        }
        if opens(c) {
            depth += 1;
        } else if closes(c) {
            depth = depth.saturating_sub(1);
        }
    }
    if depth != 0 {
        ctx.diag("unbalanced_brackets", json!({"depth":depth}));
    }
    cuts
}

struct ItemMarker {
    main: u32,
    sub: u32,
    len: usize,
}

fn item_marker(s: &str) -> Option<ItemMarker> {
    let (d, mut rest) = split_digits(s)?;
    if d.len() > 3 {
        return None;
    }
    let mut sub = 0;
    if let Some(r) = rest.strip_prefix('의')
        && let Some((m, r2)) = split_digits(r)
        && m.len() <= 3
    {
        sub = m.parse().ok()?;
        rest = r2;
    }
    let after = rest.strip_prefix('.')?;
    let next = after.chars().next()?;
    if !(next.is_whitespace() || matches!(next, '“' | '「' | '"' | '‘')) {
        return None;
    }
    Some(ItemMarker {
        main: d.parse().ok()?,
        sub,
        len: s.len() - after.len(),
    })
}

/// 호 경계: (바이트 위치, id 조각, 표시). `from`부터 찾는다.
fn item_cuts(seg: &str, from: usize, ctx: &mut Ctx) -> Vec<(usize, String, String)> {
    let mut cuts = Vec::new();
    let mut cur: Option<(u32, u32)> = None;
    let mut depth = 0usize;
    let mut prev = seg[..from].chars().next_back();
    let mut i = from;
    while let Some(c) = seg[i..].chars().next() {
        if depth == 0
            && c.is_ascii_digit()
            && !prev.is_some_and(|p| p.is_ascii_digit())
            && let Some(m) = item_marker(&seg[i..])
        {
            let accept = match cur {
                None => {
                    m.main == 1
                        && m.sub == 0
                        && prev.is_none_or(|p| {
                            p.is_whitespace() || terminator(p) || circled(p).is_some()
                        })
                }
                Some((a, b)) => {
                    (m.main == a + 1 && m.sub == 0) || (m.main == a && m.sub == b.max(1) + 1)
                }
            };
            if accept {
                let key = if m.sub == 0 {
                    m.main.to_string()
                } else {
                    format!("{}_{}", m.main, m.sub)
                };
                cuts.push((i, key, seg[i..i + m.len].to_owned()));
                cur = Some((m.main, m.sub));
                prev = Some('.');
                i += m.len;
                continue;
            }
            if m.main <= 99
                && (cur.is_some() || prev.is_none_or(|p| p.is_whitespace() || terminator(p)))
            {
                ctx.diag(
                    "unsplit_designation",
                    json!({"level":"item","marker":&seg[i..i + m.len],"offset":i}),
                );
            }
        }
        if opens(c) {
            depth += 1;
        } else if closes(c) {
            depth = depth.saturating_sub(1);
        }
        prev = Some(c);
        i += c.len_utf8();
    }
    cuts
}

/// 목 경계: (바이트 위치, 순번, 표시). `from`부터 찾는다.
fn subitem_cuts(seg: &str, from: usize, ctx: &mut Ctx) -> Vec<(usize, u32, String)> {
    // 후보: 바깥 깊이의 「가.」 꼴 + 공백. (위치, 순번, 앞 글자)
    let mut cands: Vec<(usize, u32, Option<char>)> = Vec::new();
    let mut depth = 0usize;
    let mut prev = seg[..from].chars().next_back();
    for (j, c) in seg[from..].char_indices() {
        let i = from + j;
        if depth == 0
            && let Some(k) = MOK.iter().position(|m| *m == c)
            && seg[i + c.len_utf8()..].starts_with('.')
            && seg[i + c.len_utf8() + 1..]
                .chars()
                .next()
                .is_some_and(char::is_whitespace)
        {
            cands.push((i, k as u32 + 1, prev));
        }
        if opens(c) {
            depth += 1;
        } else if closes(c) {
            depth = depth.saturating_sub(1);
        }
        prev = Some(c);
    }
    let mut cuts = Vec::new();
    let mut expected = 1u32;
    let mut after = from;
    loop {
        let same: Vec<_> = cands
            .iter()
            .filter(|x| x.0 >= after && x.1 == expected)
            .collect();
        let Some(first) = same.first() else {
            break;
        };
        // 다음 목 후보 앞까지만 고른다.
        let limit = cands
            .iter()
            .find(|x| x.0 > first.0 && x.1 == expected + 1)
            .map_or(seg.len(), |x| x.0);
        let window: Vec<_> = same.iter().filter(|x| x.0 < limit).collect();
        let clean = window.iter().find(|x| !x.2.is_some_and(is_hangul));
        let pick = match clean {
            Some(x) => ***x,
            None => {
                if window.len() > 1 {
                    ctx.diag(
                        "ambiguous_subitem_marker",
                        json!({"marker":format!("{}.", MOK[expected as usize - 1]),"candidates":window.len(),"offset":first.0}),
                    );
                }
                **first
            }
        };
        let len = MOK[expected as usize - 1].len_utf8() + 1;
        cuts.push((pick.0, expected, seg[pick.0..pick.0 + len].to_owned()));
        after = pick.0 + len;
        expected += 1;
        if expected as usize > MOK.len() {
            break;
        }
    }
    for x in cands.iter().filter(|x| x.0 >= after && x.1 > expected) {
        if x.2.is_none_or(|p| !is_hangul(p)) {
            let len = MOK[x.1 as usize - 1].len_utf8() + 1;
            ctx.diag(
                "unsplit_designation",
                json!({"level":"subitem","marker":&seg[x.0..x.0 + len],"offset":x.0}),
            );
        }
    }
    cuts
}

fn node(id: String, kind: &str, parent: &str, label: &str, text: &str, deleted: bool) -> Value {
    json!({"id":id,"kind":kind,"parent":parent,"label":label,"text":text.trim(),"deleted":deleted})
}

/// 한 조의 본문을 항·호·목 노드로 나눈다(문서 순서).
fn split_article(art_id: &str, body: &str, ctx: &mut Ctx) -> Vec<Value> {
    let mut nodes = Vec::new();
    let mut paras = paragraph_cuts(body, ctx);
    match paras.first().map(|f| f.0) {
        None => paras.push((0, 0, String::new())),
        Some(p) if !body[..p].trim().is_empty() => {
            ctx.diag("text_before_first_paragraph", json!({}));
            paras.insert(0, (0, 0, String::new()));
        }
        Some(_) => {}
    }
    for (pi, (start, num, plabel)) in paras.iter().enumerate() {
        let end = paras.get(pi + 1).map_or(body.len(), |x| x.0);
        let seg = &body[*start..end];
        let pid = format!("{art_id}-{num}");
        let items = item_cuts(seg, plabel.len(), ctx);
        let ptext_end = items.first().map_or(seg.len(), |x| x.0);
        nodes.push(node(
            pid.clone(),
            "paragraph",
            art_id,
            plabel,
            &seg[..ptext_end],
            false,
        ));
        for (ii, (istart, ikey, ilabel)) in items.iter().enumerate() {
            let iend = items.get(ii + 1).map_or(seg.len(), |x| x.0);
            let iseg = &seg[*istart..iend];
            let iid = format!("{pid}-{ikey}");
            let subs = subitem_cuts(iseg, ilabel.len(), ctx);
            let itext_end = subs.first().map_or(iseg.len(), |x| x.0);
            nodes.push(node(
                iid.clone(),
                "item",
                &pid,
                ilabel,
                &iseg[..itext_end],
                false,
            ));
            for (si, (sstart, snum, slabel)) in subs.iter().enumerate() {
                let send = subs.get(si + 1).map_or(iseg.len(), |x| x.0);
                nodes.push(node(
                    format!("{iid}-{snum}"),
                    "subitem",
                    &iid,
                    slabel,
                    &iseg[*sstart..send],
                    false,
                ));
            }
        }
    }
    nodes
}

/// 중앙 법령 목록(`laws.jsonl`)의 이름 찾기표.
#[derive(Debug, Default)]
pub struct LawIndex(BTreeMap<String, (String, Option<String>, Option<String>)>);

fn norm(name: &str) -> String {
    name.chars()
        .filter(|c| !c.is_whitespace())
        .map(|c| {
            if matches!(c, 'ㆍ' | '·' | '・' | '‧') {
                '·'
            } else {
                c
            }
        })
        .collect()
}

pub fn load_laws(path: &Path) -> Result<LawIndex> {
    let mut map: BTreeMap<String, (String, Option<String>, Option<String>)> = BTreeMap::new();
    for line in fs::read_to_string(path)?.lines() {
        if line.trim().is_empty() {
            continue;
        }
        let row: Value = serde_json::from_str(line)?;
        let name = row["법령명"]
            .as_str()
            .ok_or("law list row without 법령명")?;
        let ef = row["ef_yd"]
            .as_str()
            .or(row["시행일자"].as_str())
            .unwrap_or_default()
            .to_owned();
        let id = row["법령ID"]
            .as_str()
            .filter(|s| !s.is_empty())
            .map(str::to_owned);
        let mst = serial_of(&row["mst"]).or_else(|| serial_of(&row["MST"]));
        let key = norm(name);
        if map.get(&key).is_none_or(|old| old.0 <= ef) {
            map.insert(key, (ef, id, mst));
        }
    }
    Ok(LawIndex(map))
}

/// 한 인용(`제N조(의M)(제K항)(제J호(의L))`)의 길이와 조각.
fn citation(s: &str) -> Option<(usize, String, Option<String>, Option<String>)> {
    let rest = s.strip_prefix('제')?;
    let (n, mut rest) = split_digits(rest)?;
    rest = rest.strip_prefix('조')?;
    let mut article = n.to_owned();
    if let Some(r) = rest.strip_prefix('의')
        && let Some((m, r2)) = split_digits(r)
    {
        article = format!("{n}_{m}");
        rest = r2;
    }
    let part = |unit: char, rest: &mut &str| -> Option<String> {
        let r = rest.trim_start_matches(' ').strip_prefix('제')?;
        let (k, r) = split_digits(r)?;
        let mut r = r.strip_prefix(unit)?;
        let mut key = k.to_owned();
        if unit == '호'
            && let Some(r1) = r.strip_prefix('의')
            && let Some((m, r2)) = split_digits(r1)
        {
            key = format!("{k}_{m}");
            r = r2;
        }
        *rest = r;
        Some(key)
    };
    let para = part('항', &mut rest);
    let item = part('호', &mut rest);
    Some((s.len() - rest.len(), article, para, item))
}

/// 제1조·정의 조의 `「○○법」(이하 “법”이라 한다)` 정의.
fn alias_defs(text: &str) -> Vec<(String, String)> {
    let mut out = Vec::new();
    for (i, _) in text.match_indices('「') {
        let Some(close) = text[i..].find('」') else {
            continue;
        };
        let name = &text[i + '「'.len_utf8()..i + close];
        let after = text[i + close + '」'.len_utf8()..].trim_start();
        let Some(r) = after.strip_prefix("(이하") else {
            continue;
        };
        let r = r.trim_start();
        let Some(q) = r
            .chars()
            .next()
            .filter(|c| matches!(c, '“' | '"' | '‘' | '\''))
        else {
            continue;
        };
        let r = &r[q.len_utf8()..];
        let Some(end) = r.find(['”', '"', '’', '\'']) else {
            continue;
        };
        let alias = &r[..end];
        let tail = r[end..].chars().skip(1).collect::<String>();
        if !alias.is_empty()
            && alias.chars().count() <= 10
            && (tail.starts_with("이라 한다") || tail.starts_with("라 한다"))
        {
            out.push((alias.to_owned(), name.to_owned()));
        }
    }
    out
}

enum RefName {
    Named(String),
    Alias(String, String),
    Same(&'static str),
}

struct RawRef {
    start: usize,
    end: usize,
    name: RefName,
    article: String,
    para: Option<String>,
    item: Option<String>,
}

fn after_suffix(s: &str) -> (&'static str, usize) {
    [" 시행령", " 시행규칙"]
        .into_iter()
        .find(|suffix| s.starts_with(suffix))
        .map_or(("", 0), |suffix| (suffix, suffix.len()))
}

fn raw_refs(text: &str, aliases: &[(String, String)]) -> Vec<RawRef> {
    let mut out = Vec::new();
    for (i, _) in text.match_indices('「') {
        let Some(close) = text[i..].find('」') else {
            continue;
        };
        let name = &text[i + '「'.len_utf8()..i + close];
        let mut pos = i + close + '」'.len_utf8();
        let ws = text[pos..].len() - text[pos..].trim_start().len();
        pos += ws;
        if text[pos..].starts_with("(이하")
            && let Some(len) = balanced_paren(&text[pos..])
        {
            pos += len;
            pos += text[pos..].len() - text[pos..].trim_start().len();
        }
        if let Some((len, article, para, item)) = citation(&text[pos..]) {
            out.push(RawRef {
                start: i,
                end: pos + len,
                name: RefName::Named(name.to_owned()),
                article,
                para,
                item,
            });
        }
    }
    let mut same_spans = Vec::new();
    for (i, m) in text.match_indices("같은 법") {
        let mut pos = i + m.len();
        let (suffix, slen) = after_suffix(&text[pos..]);
        pos += slen;
        pos += text[pos..].len() - text[pos..].trim_start().len();
        if let Some((len, article, para, item)) = citation(&text[pos..]) {
            same_spans.push(i..i + m.len());
            out.push(RawRef {
                start: i,
                end: pos + len,
                name: RefName::Same(suffix),
                article,
                para,
                item,
            });
        }
    }
    for (alias, full) in aliases {
        for (i, m) in text.match_indices(alias.as_str()) {
            if text[..i]
                .chars()
                .next_back()
                .is_some_and(char::is_alphanumeric)
                || same_spans.iter().any(|r| r.contains(&i))
            {
                continue;
            }
            let mut pos = i + m.len();
            let (suffix, slen) = after_suffix(&text[pos..]);
            pos += slen;
            pos += text[pos..].len() - text[pos..].trim_start().len();
            if let Some((len, article, para, item)) = citation(&text[pos..]) {
                out.push(RawRef {
                    start: i,
                    end: pos + len,
                    name: RefName::Alias(format!("{full}{suffix}"), alias.clone()),
                    article,
                    para,
                    item,
                });
            }
        }
    }
    out.sort_by_key(|r| r.start);
    out
}

fn basis_reason(rest: &str, purpose: bool) -> Option<&'static str> {
    let rest = rest.trim_start();
    if ["의 위임", "에서 위임", "에 따른 위임", "에 따라 위임"]
        .iter()
        .any(|p| rest.starts_with(p))
    {
        Some("delegation")
    } else if ["에 근거", "의 근거"].iter().any(|p| rest.starts_with(p)) {
        Some("grounds")
    } else if purpose
        && ["에 따라", "에서 정한", "에서 정하는", "의 규정에 따라"]
            .iter()
            .any(|p| rest.starts_with(p))
    {
        Some("purpose_clause")
    } else {
        None
    }
}

fn resolve(name: &str, laws: Option<&LawIndex>, region: &str) -> (Value, Value, Value) {
    let ordinance_like = name.ends_with("조례")
        || (name.ends_with("규칙")
            && region
                .split_whitespace()
                .next()
                .is_some_and(|r| name.starts_with(r)));
    let Some(index) = laws else {
        return (Value::Null, Value::Null, json!("no_law_list"));
    };
    match index.0.get(&norm(name)) {
        Some((_, Some(id), mst)) => (json!(id), json!(mst), Value::Null),
        Some((_, None, mst)) => (Value::Null, json!(mst), json!("law_list_row_without_id")),
        None if ordinance_like => (Value::Null, Value::Null, json!("ordinance_reference")),
        None => (Value::Null, Value::Null, json!("not_in_law_list")),
    }
}

/// 파싱 결과. `nodes`·`upper_refs`·`diagnostics`는 문서 순서.
#[derive(Debug)]
pub struct Parsed {
    pub meta: Value,
    pub nodes: Vec<Value>,
    pub diagnostics: Vec<Value>,
    pub upper_refs: Vec<Value>,
}

pub fn parse_bytes(raw: &[u8], laws: Option<&LawIndex>, source: &str) -> Result<Parsed> {
    let v = check_ordinance(raw, None)?;
    let head = &v["자치법규"];
    let serial = serial_of(&head["자치법규일련번호"]).ok_or("missing serial")?;
    let ef = head["시행일자"].as_str().ok_or("missing 시행일자")?;
    let name = head["이름"]
        .as_str()
        .or(head["자치법규명"].as_str())
        .unwrap_or_default();
    let region = head["지자체"].as_str().unwrap_or_default();
    let base = format!("KR:ordinance:S{serial}:{ef}");
    let mut nodes = vec![
        json!({"id":base,"kind":"ordinance","parent":null,"label":name,"text":"","deleted":false}),
    ];
    let mut diagnostics = Vec::new();
    let mut upper_refs = Vec::new();
    let mut seen: BTreeMap<String, usize> = BTreeMap::new();
    let articles = v["조문"].as_array().ok_or("missing 조문")?;
    // 줄임 정의는 제1조와 정의 조에서만 받는다.
    let mut aliases = Vec::new();
    for a in articles {
        let label = a["조"].as_str().unwrap_or_default();
        if article_key(label).as_deref() == Some("1")
            || a["제목"].as_str().is_some_and(|t| t.contains("정의"))
        {
            aliases.extend(alias_defs(a["내용"].as_str().unwrap_or_default()));
        }
    }
    let mut deleted_articles = 0usize;
    let mut article_count = 0usize;
    for a in articles {
        let label = a["조"].as_str().unwrap_or_default().trim();
        let title = a["제목"].as_str().unwrap_or_default().trim();
        let content = a["내용"].as_str().unwrap_or_default();
        let mut ctx = Ctx {
            article: label,
            diagnostics: &mut diagnostics,
        };
        let Some(mut key) = article_key(label) else {
            ctx.diag("bad_article_label", json!({"text":content}));
            continue;
        };
        let n = seen.entry(key.clone()).or_default();
        *n += 1;
        if *n > 1 {
            ctx.diag("duplicate_article", json!({"copy":*n}));
            key = format!("{key}~{n}");
        }
        article_count += 1;
        let art_id = format!("{base}#{key}");
        let (header, body) = match split_header(label, title, content) {
            Some(x) => x,
            None => {
                ctx.diag("header_mismatch", json!({}));
                ("", content)
            }
        };
        let deleted = deleted_body(body);
        let mut art = node(
            art_id.clone(),
            "article",
            &base,
            label,
            if deleted { content } else { header },
            deleted,
        );
        if let Some(obj) = art.as_object_mut() {
            obj.insert("title".into(), json!(title));
        }
        nodes.push(art);
        if deleted {
            deleted_articles += 1;
            continue;
        }
        let first = nodes.len();
        nodes.extend(split_article(&art_id, body, &mut ctx));
        // 상위법 근거 선: 이 조의 노드 글에서 문서 순서로.
        let purpose = key == "1";
        let mut last_law: Option<String> = None;
        for nd in &nodes[first..] {
            let text = nd["text"].as_str().unwrap_or_default();
            let from = nd["id"].as_str().unwrap_or_default();
            let raws = raw_refs(text, &aliases);
            let mut rows: Vec<Value> = Vec::new();
            for r in &raws {
                let (law_name, alias) = match &r.name {
                    RefName::Named(n) => (n.clone(), None),
                    RefName::Alias(n, a) => (n.clone(), Some(a.clone())),
                    RefName::Same(suffix) => match &last_law {
                        Some(l) => (format!("{l}{suffix}"), None),
                        None => {
                            ctx.diag(
                                "unresolved_same_law",
                                json!({"node":from,"evidence":&text[r.start..r.end]}),
                            );
                            continue;
                        }
                    },
                };
                if !matches!(r.name, RefName::Same(_)) {
                    last_law = Some(law_name.clone());
                }
                let (target, mst, why) = resolve(&law_name, laws, region);
                let reason = basis_reason(&text[r.end..], purpose);
                rows.push(json!({"from":from,"law_name":law_name,"alias":alias,
                    "same_law":matches!(r.name, RefName::Same(_)),
                    "article":r.article,"para":r.para,"item":r.item,
                    "evidence":&text[r.start..r.end],"span":[r.start,r.end],
                    "basis":reason.is_some(),"basis_reason":reason,
                    "target_law":target,"target_mst":mst,"unresolved":why}));
            }
            // 「A」 제1조 및 「B」 제2조에 따라 — 이어진 인용은 뒤 인용의 근거 꼴을 물려받는다.
            for k in (0..rows.len().saturating_sub(1)).rev() {
                let gap_start = rows[k]["span"][1].as_u64().unwrap_or(0) as usize;
                let gap_end = rows[k + 1]["span"][0].as_u64().unwrap_or(0) as usize;
                let joined = gap_end >= gap_start
                    && gap_end - gap_start <= 60
                    && ["및", "ㆍ", "·", ",", "과 ", "와 "]
                        .iter()
                        .any(|p| text[gap_start..].trim_start().starts_with(p));
                if joined && rows[k]["basis"] == false && rows[k + 1]["basis"] == true {
                    let reason = rows[k + 1]["basis_reason"].clone();
                    rows[k]["basis"] = json!(true);
                    rows[k]["basis_reason"] = reason;
                }
            }
            upper_refs.extend(rows);
        }
    }
    let meta = json!({"id":base,"이름":name,"지자체":region,"종류":head["종류"],
        "시행일자":ef,"공포일자":head["공포일자"],"공포번호":head["공포번호"],
        "자치법규일련번호":serial,"articles":article_count,"deleted_articles":deleted_articles,
        "nodes":nodes.len(),"upper_refs":upper_refs.len(),"diagnostics":diagnostics.len(),
        "aliases":aliases.iter().map(|(a, n)| json!({"alias":a,"law_name":n})).collect::<Vec<_>>(),
        "source":source});
    Ok(Parsed {
        meta,
        nodes,
        diagnostics,
        upper_refs,
    })
}

impl Parsed {
    /// `nodes.jsonl`(id 사전순), `meta.json`, `diagnostics.jsonl`, `upper_refs.jsonl`.
    pub fn write(&self, out: &Path) -> Result<()> {
        let mut nodes = self.nodes.clone();
        nodes.sort_by(|a, b| a["id"].as_str().cmp(&b["id"].as_str()));
        write_jsonl(&out.join("nodes.jsonl"), &nodes)?;
        write_json(&out.join("meta.json"), &self.meta)?;
        write_jsonl(&out.join("diagnostics.jsonl"), &self.diagnostics)?;
        write_jsonl(&out.join("upper_refs.jsonl"), &self.upper_refs)
    }
}

fn source_name(path: &Path) -> String {
    path.file_name()
        .map(|s| s.to_string_lossy().into_owned())
        .unwrap_or_default()
}

pub fn parse_file(json: &Path, laws: Option<&Path>, out: &Path) -> Result<Parsed> {
    let index = laws.map(load_laws).transpose()?;
    let parsed = parse_bytes(&fs::read(json)?, index.as_ref(), &source_name(json))?;
    parsed.write(out)?;
    Ok(parsed)
}

/// 폴더의 `*.json`을 모두 읽어 `out/{파일 이름}/`에 쓰고 `ord_parse_summary.json`을 남긴다.
/// 종료 0 = 모두 읽음, 1 = 읽지 못한 파일 있음.
pub fn parse_all(dir: &Path, laws: Option<&Path>, out: &Path) -> Result<i32> {
    let index = laws.map(load_laws).transpose()?;
    let mut files: Vec<_> = fs::read_dir(dir)?
        .filter_map(|e| e.ok().map(|e| e.path()))
        .filter(|p| p.is_file() && p.extension().is_some_and(|x| x == "json"))
        .collect();
    files.sort();
    if files.is_empty() {
        return Err("no .json files in --dir".into());
    }
    let mut errors = Vec::new();
    let mut totals: BTreeMap<&str, usize> = BTreeMap::new();
    let mut codes: BTreeMap<String, usize> = BTreeMap::new();
    for path in &files {
        let name = source_name(path);
        let stem = path
            .file_stem()
            .map(|s| s.to_string_lossy().into_owned())
            .unwrap_or_default();
        let result: Result<Parsed> = fs::read(path)
            .map_err(Into::into)
            .and_then(|b| parse_bytes(&b, index.as_ref(), &name))
            .and_then(|p| p.write(&out.join(&stem)).map(|()| p));
        match result {
            Ok(p) => {
                *totals.entry("ok").or_default() += 1;
                *totals.entry("nodes").or_default() += p.nodes.len();
                *totals.entry("upper_refs").or_default() += p.upper_refs.len();
                *totals.entry("diagnostics").or_default() += p.diagnostics.len();
                for d in &p.diagnostics {
                    let code = d["code"].as_str().unwrap_or_default().to_owned();
                    *codes.entry(code).or_default() += 1;
                }
            }
            Err(e) => errors.push(json!({"file":name,"error":e.to_string()})),
        }
    }
    write_json(
        &out.join("ord_parse_summary.json"),
        &json!({"files":files.len(),"totals":totals,"diagnostic_codes":codes,"errors":errors}),
    )?;
    Ok(i32::from(!errors.is_empty()))
}
