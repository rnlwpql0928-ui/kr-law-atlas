//! Wave 2 Ordinance B6-B8 pipeline: ingest cached `ordin_seq/*/body.html` and `lg_codes.csv`
//! with the central 5,254-statute graph inventory to produce structured nodes, internal and
//! central-statute reference verification, mechanical checks, results, and Lean 4 modules.

use crate::{
    Result, atomic_write,
    check::{self, LawData, Section},
    machine, parse, references, sha256, write_json, write_jsonl,
};
use serde_json::{Value, json};
use std::{
    collections::{BTreeMap, BTreeSet},
    fs,
    path::{Path, PathBuf},
};

pub struct Args<'a> {
    pub ordin_dir: &'a Path,
    pub lg_codes: &'a Path,
    pub graph: &'a Path,
    pub old_names: Option<&'a Path>,
    pub as_of: &'a str,
    pub out: &'a Path,
    pub lean: Option<&'a Path>,
}

struct LgResolver {
    by_full: BTreeMap<String, String>,
    by_compact: BTreeMap<String, String>,
}

impl LgResolver {
    fn load(path: &Path) -> Result<Self> {
        let raw = fs::read_to_string(path)?;
        let text = raw.trim_start_matches('\u{feff}');
        let mut by_full = BTreeMap::new();
        let mut by_compact = BTreeMap::new();
        let mut full_current = BTreeSet::new();
        let mut compact_current = BTreeSet::new();
        for (idx, line) in text.lines().enumerate() {
            if idx == 0 || line.trim().is_empty() {
                continue;
            }
            let cols: Vec<&str> = line.split(',').collect();
            if cols.len() < 7 {
                continue;
            }
            let code = cols[0].trim();
            let full = cols[2].trim();
            let status = cols[6].trim();
            if code.len() != 7 || !crate::digits(code) || full.is_empty() {
                continue;
            }
            let is_cur = status == "현행";
            if !by_full.contains_key(full) || (is_cur && !full_current.contains(full)) {
                by_full.insert(full.to_owned(), code.to_owned());
                if is_cur {
                    full_current.insert(full.to_owned());
                }
            }
            let compact: String = full.chars().filter(|c| !c.is_whitespace()).collect();
            if !by_compact.contains_key(&compact) || (is_cur && !compact_current.contains(&compact))
            {
                by_compact.insert(compact.clone(), code.to_owned());
                if is_cur {
                    compact_current.insert(compact);
                }
            }
        }
        Ok(Self {
            by_full,
            by_compact,
        })
    }

    fn resolve(&self, raw_region: &str) -> Option<String> {
        let cleaned = collapse_ws(raw_region);
        if cleaned.is_empty() {
            return None;
        }
        if let Some(c) = self.by_full.get(&cleaned) {
            return Some(c.clone());
        }
        let compact: String = cleaned.chars().filter(|c| !c.is_whitespace()).collect();
        if let Some(c) = self.by_compact.get(&compact) {
            return Some(c.clone());
        }
        for (old, new) in [
            ("전라북도", "전북특별자치도"),
            ("강원도", "강원특별자치도"),
            ("광주광역시", "전남광주통합특별시"),
            ("전라남도", "전남광주통합특별시"),
        ] {
            if let Some(rest) = cleaned.strip_prefix(old) {
                let cand = format!("{new}{rest}");
                if let Some(c) = self.by_full.get(&cand) {
                    return Some(c.clone());
                }
                let cc: String = cand.chars().filter(|c| !c.is_whitespace()).collect();
                if let Some(c) = self.by_compact.get(&cc) {
                    return Some(c.clone());
                }
            }
        }
        None
    }
}

fn collapse_ws(s: &str) -> String {
    let mut out = String::with_capacity(s.len());
    let mut prev_ws = true;
    for c in s.chars() {
        let is_ws = c.is_whitespace() || c == '\u{00a0}' || c == '\u{3000}';
        if is_ws {
            if !prev_ws {
                out.push(' ');
                prev_ws = true;
            }
        } else {
            out.push(c);
            prev_ws = false;
        }
    }
    if out.ends_with(' ') {
        out.pop();
    }
    out
}

fn strip_tags(html: &str) -> String {
    let mut plain = String::with_capacity(html.len());
    let mut in_tag = false;
    let mut tag_name = String::new();
    let mut reading_name = false;
    for c in html.chars() {
        match c {
            '<' => {
                in_tag = true;
                tag_name.clear();
                reading_name = true;
            }
            '>' => {
                in_tag = false;
                reading_name = false;
                let t = tag_name.as_str();
                if matches!(
                    t,
                    "br" | "br/"
                        | "p"
                        | "/p"
                        | "div"
                        | "/div"
                        | "tr"
                        | "/tr"
                        | "td"
                        | "/td"
                        | "th"
                        | "/th"
                        | "li"
                        | "/li"
                        | "hr"
                        | "hr/"
                ) {
                    plain.push(' ');
                }
            }
            _ if in_tag => {
                if reading_name {
                    if c.is_whitespace() {
                        reading_name = false;
                    } else if tag_name.len() < 8 {
                        tag_name.push(c.to_ascii_lowercase());
                    }
                }
            }
            _ => plain.push(c),
        }
    }
    let decoded = html_escape::decode_html_entities(&plain);
    collapse_ws(&decoded)
}

fn hidden_input(html: &str, id: &str) -> Option<String> {
    let needle = format!("id=\"{id}\"");
    let pos = html.find(&needle)?;
    let tail = &html[pos..];
    let tag_end = tail.find('>')?;
    let tag = &tail[..tag_end];
    let vpos = tag.find("value=\"")?;
    let rest = &tag[vpos + 7..];
    let vend = rest.find('"')?;
    let val = html_escape::decode_html_entities(&rest[..vend]);
    let s = val.trim().to_owned();
    (!s.is_empty()).then_some(s)
}

fn parse_ef_yd(html: &str, fallback: &str) -> String {
    if let Some(idx) = html.find("[시행") {
        let rest = &html[idx + "[시행".len()..];
        let limit = rest.find(']').unwrap_or(rest.len().min(40));
        let seg = &rest[..limit];
        let nums: Vec<u32> = seg
            .split(|c: char| !c.is_ascii_digit())
            .filter(|t| !t.is_empty())
            .filter_map(|t| t.parse::<u32>().ok())
            .collect();
        if nums.len() >= 3
            && (1945..=2100).contains(&nums[0])
            && (1..=12).contains(&nums[1])
            && (1..=31).contains(&nums[2])
        {
            return format!("{:04}{:02}{:02}", nums[0], nums[1], nums[2]);
        }
    }
    if fallback.len() == 8 && crate::digits(fallback) {
        fallback.to_owned()
    } else {
        "00000000".to_owned()
    }
}

fn extract_region(html: &str, lg: &LgResolver) -> (String, Option<String>) {
    if let Some(pos) = html.find("class=\"cont_subtit\"") {
        let tail = &html[pos..];
        if let Some(p0) = tail.find("<p>")
            && let Some(p1) = tail[p0 + 3..].find("</p>")
        {
            let txt = strip_tags(&tail[p0 + 3..p0 + 3 + p1]);
            let head = txt.split(['(', ',']).next().unwrap_or("").trim();
            if !head.is_empty() {
                let code = lg.resolve(head);
                if code.is_some() {
                    return (head.to_owned(), code);
                }
                return (head.to_owned(), None);
            }
        }
    }
    if let Some(pos) = html.find("class=\"subtit1\"") {
        let tail = &html[pos..];
        if let Some(d0) = tail.find('>')
            && let Some(d1) = tail[d0 + 1..].find("</div>")
        {
            let txt = strip_tags(&tail[d0 + 1..d0 + 1 + d1]);
            for chunk in txt.split('[') {
                let c = chunk.split(']').next().unwrap_or("").trim();
                if let Some(prefix) = c
                    .split("조례")
                    .next()
                    .filter(|p| p.len() < c.len())
                    .or_else(|| c.split("규칙").next().filter(|p| p.len() < c.len()))
                {
                    let cand = prefix.trim();
                    if let Some(code) = lg.resolve(cand) {
                        return (cand.to_owned(), Some(code));
                    }
                }
            }
        }
    }
    (String::new(), None)
}

#[derive(Clone, Debug)]
struct TextNode {
    id: String,
    art_key: String,
    path: String,
    text: String,
    status: String,
}

#[derive(Clone, Debug)]
struct ParsedOrdinance {
    doc_id: String,
    lg_code: String,
    region: String,
    ordin_id: String,
    ordin_seq: String,
    ordin_name: String,
    ef_yd: String,
    anc_yd: String,
    anc_no: String,
    raw_sha256: String,
    sections: Vec<Section>,
    by_key: BTreeMap<String, Vec<usize>>,
    text_nodes: Vec<TextNode>,
}

impl ParsedOrdinance {
    fn by_key(&self, key: &str) -> &[usize] {
        self.by_key.get(key).map(Vec::as_slice).unwrap_or(&[])
    }
    fn section_by_id(&self, id: &str) -> Option<&Section> {
        self.sections.iter().find(|s| s.id == id)
    }
}

fn split_article_header(text: &str) -> Option<(String, String)> {
    let rest = text.trim_start().strip_prefix('제')?;
    let n_len = rest.bytes().take_while(u8::is_ascii_digit).count();
    if n_len == 0 {
        return None;
    }
    let main = &rest[..n_len];
    let after_main = rest[n_len..].strip_prefix('조')?;
    let (key, mut tail) = if let Some(after_ui) = after_main.strip_prefix('의') {
        let b_len = after_ui.bytes().take_while(u8::is_ascii_digit).count();
        if b_len == 0 {
            return None;
        }
        (format!("{main}_{}", &after_ui[..b_len]), &after_ui[b_len..])
    } else {
        (main.to_owned(), after_main)
    };
    tail = tail.trim_start();
    if let Some(inner) = tail.strip_prefix('(') {
        let mut depth = 1usize;
        for (i, ch) in inner.char_indices() {
            if ch == '(' {
                depth += 1;
            } else if ch == ')' {
                depth -= 1;
                if depth == 0 {
                    tail = inner[i + 1..].trim_start();
                    break;
                }
            }
        }
    } else if let Some(inner) = tail.strip_prefix('[')
        && let Some(end) = inner.find(']')
    {
        tail = inner[end + 1..].trim_start();
    }
    Some((key, tail.to_owned()))
}

fn strip_leading_rev_tags(mut s: &str) -> &str {
    loop {
        let t = s.trim_start();
        if let Some(r) = t.strip_prefix('<')
            && let Some(end) = r.find('>')
            && !r[..end].bytes().all(|b| b.is_ascii_digit())
        {
            s = &r[end + 1..];
            continue;
        }
        if let Some(r) = t.strip_prefix('[')
            && let Some(end) = r.find(']')
            && (r[..end].contains("개정") || r[..end].contains("신설") || r[..end].contains("이동"))
        {
            s = &r[end + 1..];
            continue;
        }
        return t;
    }
}

fn circled_no(s: &str) -> Option<(u32, usize)> {
    let t = strip_leading_rev_tags(s);
    let c = t.chars().next()?;
    let n = u32::from(c);
    if (0x2460..=0x2473).contains(&n) {
        return Some((n - 0x2460 + 1, c.len_utf8()));
    }
    if (0x2780..=0x2789).contains(&n) {
        return Some((n - 0x2780 + 1, c.len_utf8()));
    }
    if c == 'ⓛ' {
        return Some((1, c.len_utf8()));
    }
    if let Some(rest) = t.strip_prefix('<') {
        let d = rest.bytes().take_while(u8::is_ascii_digit).count();
        if d > 0 && rest[d..].starts_with('>') {
            let v: u32 = rest[..d].parse().ok()?;
            if v >= 16 {
                return Some((v, d + 2));
            }
        }
    }
    None
}

fn item_no(s: &str) -> Option<(String, usize)> {
    let d = s.bytes().take_while(u8::is_ascii_digit).count();
    if d == 0 || d > 3 {
        return None;
    }
    let main = &s[..d];
    let mut rest = &s[d..];
    let key = if let Some(r) = rest.strip_prefix('의') {
        let b = r.bytes().take_while(u8::is_ascii_digit).count();
        if b == 0 || b > 3 {
            return None;
        }
        rest = &r[b..];
        format!("{main}_{}", &r[..b])
    } else {
        main.to_owned()
    };
    let after = rest.strip_prefix('.')?;
    let next = after.chars().next();
    if next.is_none_or(|c| c.is_whitespace() || matches!(c, '“' | '"' | '「' | '\'' | '‘' | '<'))
    {
        Some((key, s.len() - after.len()))
    } else {
        None
    }
}

fn subitem_no(s: &str) -> Option<(String, usize)> {
    let c = s.chars().next()?;
    let after = s[c.len_utf8()..].strip_prefix('.')?;
    if after.is_empty() {
        return None;
    }
    let mut buf = [0u8; 4];
    let mark = c.encode_utf8(&mut buf);
    let idx = parse::korean_no(mark)?;
    Some((idx.to_string(), c.len_utf8() + 1))
}

fn split_inline_subitems(seg: &str) -> Vec<String> {
    let mut cuts = Vec::new();
    let mut prev_ws = false;
    let mut expected_next = 1usize;
    for (idx, ch) in seg.char_indices() {
        if prev_ws {
            let mut buf = [0u8; 4];
            let mark = ch.encode_utf8(&mut buf);
            if let Some(k) = parse::korean_no(mark)
                && k == expected_next
                && let Some(after) = seg[idx + ch.len_utf8()..].strip_prefix('.')
                && !after.is_empty()
            {
                cuts.push(idx);
                expected_next += 1;
            }
        }
        prev_ws = ch.is_whitespace();
    }
    if cuts.is_empty() {
        return vec![seg.to_owned()];
    }
    let mut out = Vec::new();
    let mut start = 0usize;
    for c in cuts {
        let head = seg[start..c].trim();
        if !head.is_empty() {
            out.push(head.to_owned());
        }
        start = c;
    }
    let tail = seg[start..].trim();
    if !tail.is_empty() {
        out.push(tail.to_owned());
    }
    out
}

fn subsub_no(s: &str) -> Option<(String, usize)> {
    let d = s.bytes().take_while(u8::is_ascii_digit).count();
    if d > 0 && d <= 3 && s[d..].starts_with(')') {
        return Some((s[..d].to_owned(), d + 1));
    }
    let c = s.chars().next()?;
    if s[c.len_utf8()..].starts_with(')') {
        let mut buf = [0u8; 4];
        let mark = c.encode_utf8(&mut buf);
        let idx = parse::korean_no(mark)?;
        return Some((idx.to_string(), c.len_utf8() + 1));
    }
    None
}

fn text_status(s: &str) -> String {
    let t = s.trim();
    if let Some(stripped) = t.strip_prefix("삭제") {
        let tail = stripped.trim_start();
        if tail.is_empty() || tail.starts_with(['<', '(', '[']) {
            return "deleted".to_owned();
        }
    }
    if t.starts_with("[종전 ") && t.contains("이동") {
        return "moved".to_owned();
    }
    "inForce".to_owned()
}

fn extract_p_blocks(chunk: &str) -> Vec<(String, String)> {
    let mut out = Vec::new();
    let mut pos = 0;
    while let Some(rel) = chunk[pos..].find("<p") {
        let start = pos + rel;
        if pos > 0 {
            let between = strip_tags(&chunk[pos..start]);
            if !between.is_empty() {
                out.push((String::new(), between));
            }
        }
        let Some(gt) = chunk[start..].find('>') else {
            break;
        };
        let open_tag = &chunk[start..start + gt + 1];
        let cls = open_tag
            .find("class=\"")
            .and_then(|c| {
                let r = &open_tag[c + 7..];
                r.find('"').map(|e| r[..e].trim().to_owned())
            })
            .unwrap_or_default();
        let body_start = start + gt + 1;
        let Some(end_rel) = chunk[body_start..].find("</p>") else {
            break;
        };
        let body = strip_tags(&chunk[body_start..body_start + end_rel]);
        if !body.is_empty() {
            out.push((cls, body));
        }
        pos = body_start + end_rel + 4;
    }
    if pos > 0 && pos < chunk.len() {
        let tail = strip_tags(&chunk[pos..]);
        if !tail.is_empty() {
            out.push((String::new(), tail));
        }
    }
    out
}

fn parse_ordinance_html(
    seq_dir: &str,
    bytes: &[u8],
    lg: &LgResolver,
) -> Option<(ParsedOrdinance, Option<String>)> {
    let raw_sha256 = sha256(bytes);
    let html = String::from_utf8_lossy(bytes);
    let ordin_seq = hidden_input(&html, "ordinSeq").unwrap_or_else(|| seq_dir.to_owned());
    let ordin_id = hidden_input(&html, "ordinId")?;
    let ordin_name = hidden_input(&html, "ordinNm").unwrap_or_default();
    let anc_yd = hidden_input(&html, "ancYd").unwrap_or_default();
    let anc_no = hidden_input(&html, "ancNo").unwrap_or_default();
    let ef_yd = parse_ef_yd(&html, &anc_yd);
    let (region, lg_code_opt) = extract_region(&html, lg);
    let Some(lg_code) = lg_code_opt else {
        return Some((
            ParsedOrdinance {
                doc_id: String::new(),
                lg_code: String::new(),
                region: region.clone(),
                ordin_id,
                ordin_seq,
                ordin_name,
                ef_yd,
                anc_yd,
                anc_no,
                raw_sha256,
                sections: vec![],
                by_key: BTreeMap::new(),
                text_nodes: vec![],
            },
            Some(region),
        ));
    };

    let doc_id = format!("KR:ordin:{lg_code}:{ordin_id}:{ef_yd}");
    // Restrict strictly to active body before addenda (부칙) and annexes (별표)
    let mut body_end = html.len();
    for marker in [
        "id=\"arDivArea\"",
        "<!-- 부칙 영역 -->",
        "name=\"arArea\"",
        "<!-- 별표 -->",
    ] {
        if let Some(i) = html.find(marker) {
            body_end = body_end.min(i);
        }
    }
    let body_html = &html[..body_end];

    let mut sections = Vec::new();
    let mut by_key: BTreeMap<String, Vec<usize>> = BTreeMap::new();
    let mut text_nodes = Vec::new();
    let mut seen_art: BTreeMap<String, usize> = BTreeMap::new();

    for chunk in body_html.split("<div class=\"lawcon\">").skip(1) {
        let p_blocks = extract_p_blocks(chunk);
        if p_blocks.is_empty() {
            continue;
        }
        let first_text = &p_blocks[0].1;
        let Some((art_key, first_rest)) = split_article_header(first_text) else {
            continue;
        };
        let dup_n = seen_art.entry(art_key.clone()).or_default();
        *dup_n += 1;
        let sec_id = if *dup_n == 1 {
            format!("{doc_id}#{art_key}")
        } else {
            format!("{doc_id}#{art_key}~{dup_n}")
        };

        let mut sec_status = if !first_rest.is_empty() {
            text_status(&first_rest)
        } else if p_blocks.len() == 2 {
            text_status(&p_blocks[1].1)
        } else {
            "inForce".to_owned()
        };
        if p_blocks.len() == 1 && first_rest.is_empty() {
            sec_status = "inForce".to_owned();
        }

        let mut subs: Vec<(String, String)> = Vec::new();
        let mut cur_para = "0".to_owned();
        let mut cur_item: Option<String> = None;
        let mut cur_sub: Option<String> = None;
        let mut has_numbered_para = false;

        let push_node = |path: String,
                         txt: String,
                         subs: &mut Vec<(String, String)>,
                         text_nodes: &mut Vec<TextNode>| {
            let st = text_status(&txt);
            subs.push((path.clone(), st.clone()));
            let node_id = if path.is_empty() {
                sec_id.clone()
            } else {
                format!("{sec_id}-{}", path.replace('/', "-"))
            };
            text_nodes.push(TextNode {
                id: node_id,
                art_key: art_key.clone(),
                path,
                text: txt,
                status: st,
            });
        };

        let mut segments: Vec<String> = Vec::new();
        if !first_rest.is_empty() {
            segments.extend(split_inline_subitems(&first_rest));
        }
        for (_, txt) in p_blocks.into_iter().skip(1) {
            segments.extend(split_inline_subitems(&txt));
        }

        if sec_status != "inForce" {
            let i = sections.len();
            by_key.entry(art_key.clone()).or_default().push(i);
            sections.push(Section {
                id: sec_id,
                key: art_key,
                status: sec_status,
                subs,
            });
            continue;
        }

        for seg in segments {
            let t = seg.trim();
            if t.is_empty() {
                continue;
            }
            if let Some((pno, _)) = circled_no(t) {
                has_numbered_para = true;
                cur_para = pno.to_string();
                cur_item = None;
                cur_sub = None;
                push_node(cur_para.clone(), t.to_owned(), &mut subs, &mut text_nodes);
            } else if let Some((ino, _)) = item_no(t) {
                if !has_numbered_para && subs.is_empty() {
                    push_node("0".to_owned(), String::new(), &mut subs, &mut text_nodes);
                }
                let p = format!("{cur_para}/{ino}");
                cur_item = Some(ino);
                cur_sub = None;
                push_node(p, t.to_owned(), &mut subs, &mut text_nodes);
            } else if let Some((sno, _)) = subitem_no(t)
                && let Some(ref it) = cur_item
            {
                let p = format!("{cur_para}/{it}/{sno}");
                cur_sub = Some(sno);
                push_node(p, t.to_owned(), &mut subs, &mut text_nodes);
            } else if let Some((ssno, _)) = subsub_no(t)
                && let (Some(it), Some(su)) = (&cur_item, &cur_sub)
            {
                let p = format!("{cur_para}/{it}/{su}/{ssno}");
                push_node(p, t.to_owned(), &mut subs, &mut text_nodes);
            } else if !has_numbered_para && subs.is_empty() {
                cur_para = "0".to_owned();
                push_node("0".to_owned(), t.to_owned(), &mut subs, &mut text_nodes);
            } else if let Some(last) = text_nodes.last_mut()
                && last.art_key == art_key
            {
                last.text.push(' ');
                last.text.push_str(t);
            }
        }

        let i = sections.len();
        by_key.entry(art_key.clone()).or_default().push(i);
        sections.push(Section {
            id: sec_id,
            key: art_key,
            status: sec_status,
            subs,
        });
    }

    Some((
        ParsedOrdinance {
            doc_id,
            lg_code,
            region,
            ordin_id,
            ordin_seq,
            ordin_name,
            ef_yd,
            anc_yd,
            anc_no,
            raw_sha256,
            sections,
            by_key,
            text_nodes,
        },
        None,
    ))
}

#[derive(Debug, PartialEq, Eq)]
enum Judgment {
    Ok,
    Missing,
    Inactive,
    InactiveWhole,
    WrongLevel(String),
    Ambiguous,
    NotYet,
}

fn judge(sec: &Section, path: &str) -> Judgment {
    if sec.status == "notYet" {
        return Judgment::NotYet;
    }
    if sec.status == "deleted" || sec.status == "moved" {
        return if path.is_empty() {
            Judgment::Inactive
        } else {
            Judgment::InactiveWhole
        };
    }
    if !sec.has(path) {
        if let Some(fits) = check::level_slip_fits(sec, path) {
            return Judgment::WrongLevel(fits);
        }
        return Judgment::Missing;
    }
    if !path.is_empty() && sec.index(path).is_some_and(|i| sec.subs[i].1 == "notYet") {
        return Judgment::NotYet;
    }
    if !sec.live(path) {
        return Judgment::Inactive;
    }
    if !path.is_empty() && sec.index(path).is_some_and(|i| sec.subs[i].1 != "inForce") {
        return Judgment::Ambiguous;
    }
    Judgment::Ok
}

fn normalize_law_name(name: &str) -> String {
    let mut out = String::with_capacity(name.len());
    let mut paren = 0usize;
    for c in name.chars() {
        match c {
            '(' => paren += 1,
            ')' if paren > 0 => paren -= 1,
            _ if paren > 0 => {}
            _ if c.is_whitespace() => {}
            'ㆍ' | '·' | '・' | '‧' => out.push('·'),
            _ => out.push(c),
        }
    }
    out
}

fn extract_ordinance_aliases(nodes: &[TextNode]) -> BTreeMap<String, BTreeSet<String>> {
    let mut out: BTreeMap<String, BTreeSet<String>> = BTreeMap::new();
    for nd in nodes {
        let text = nd
            .text
            .replace('『', "「")
            .replace('』', "」")
            .replace("''", "\"");
        for (i, _) in text.match_indices('「') {
            let Some(close) = text[i..].find('」') else {
                continue;
            };
            let full = text[i + '「'.len_utf8()..i + close].trim();
            if full.is_empty() {
                continue;
            }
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
            let alias = r[..end].trim();
            let tail = &r[end..];
            if !alias.is_empty()
                && alias.chars().count() <= 10
                && (tail.contains("이라 한다") || tail.contains("라 한다"))
            {
                out.entry(alias.to_owned())
                    .or_default()
                    .insert(full.to_owned());
            }
        }
    }
    out
}

#[derive(Clone)]
struct ProvedRef {
    src_sec_id: String,
    src_path: String,
    src_idx: Option<usize>,
    dst_is_central: bool,
    dst_law_idx: usize,
    dst_sec_id: String,
    dst_path: String,
    dst_idx: Option<usize>,
    kind: &'static str,
}

#[derive(Clone)]
struct OrdFault {
    id: String,
    family: &'static str,
    kind: &'static str,
    method: &'static str,
    site_sec_id: String,
    site_path: String,
    site_idx: Option<usize>,
    words: String,
    evidence_kind: &'static str,
    evidence_dst_is_central: bool,
    evidence_dst_law_idx: usize,
    evidence_sec_id: String,
    evidence_args: Vec<String>,
    json: Value,
}

fn strip_revision_notes(s: &str) -> String {
    let mut out = String::with_capacity(s.len());
    let mut rest = s;
    while !rest.is_empty() {
        let cands = [
            rest.find('<').map(|p| (p, '<', '>')),
            rest.find('[').map(|p| (p, '[', ']')),
            rest.find('〔').map(|p| (p, '〔', '〕')),
            rest.find('(').map(|p| (p, '(', ')')),
        ];
        let Some((pos, open, close)) = cands.into_iter().flatten().min_by_key(|x| x.0) else {
            out.push_str(rest);
            break;
        };
        out.push_str(&rest[..pos]);
        let after = &rest[pos + open.len_utf8()..];
        if let Some(end) = after.find(close) {
            let inner = &after[..end];
            let is_rev = match open {
                '<' => {
                    inner.contains("개정")
                        || inner.contains("신설")
                        || inner.contains("삭제")
                        || inner.contains("이동")
                        || inner.contains("종전")
                }
                '[' | '〔' => {
                    inner.contains("개정")
                        || inner.contains("신설")
                        || inner.contains("이동")
                        || inner.contains("종전")
                }
                '(' => {
                    inner.len() <= 96
                        && !inner.contains('(')
                        && (inner.contains("종전")
                            || inner.contains("에서 이동")
                            || inner.contains("본조신설")
                            || inner.contains("전문개정")
                            || inner.contains("제목개정"))
                }
                _ => false,
            };
            if is_rev {
                out.push(' ');
                rest = &after[end + close.len_utf8()..];
                continue;
            }
        }
        out.push(open);
        rest = after;
    }
    out
}

fn preprocess_ordin_text(
    raw: &str,
    aliases: &BTreeMap<String, BTreeSet<String>>,
    has_inferred_rule: bool,
    has_inferred_decree: bool,
) -> String {
    // Normalize ordinance typography variants before feeding `references::extract_scoped`
    // while keeping raw `nd.text` pristine for evidence/words.
    let mut s = strip_revision_notes(raw)
        .replace('『', "「")
        .replace('』', "」")
        .replace(" ,", ",")
        .replace("영ㆍ 제", "영 제")
        .replace("영· 제", "영 제")
        .replace("영ㆍ제", "영 제")
        .replace("영·제", "영 제")
        .replace("법ㆍ 제", "법 제")
        .replace("법· 제", "법 제")
        .replace("법ㆍ제", "법 제")
        .replace("법·제", "법 제")
        .replace("불구하고영 제", "불구하고 영 제")
        .replace("불구하고법 제", "불구하고 법 제")
        .replace("따라영 제", "따라 영 제")
        .replace("따라법 제", "따라 법 제")
        .replace("같은항", "같은 항")
        .replace("같은조", "같은 조")
        .replace("같은호", "같은 호")
        .replace("같은목", "같은 목")
        .replace("같은법", "같은 법")
        .replace("같은영", "같은 영")
        .replace("를 적용하되, 제", "를 적용하되, 같은 조 제")
        .replace("을 적용하되, 제", "을 적용하되, 같은 조 제")
        .replace("호에서 제", "호부터 제")
        .replace("조의제", "조의")
        .replace("제조제", "「불명조문」 제")
        .replace("시행규직", "시행규칙")
        .replace("호의 가목", "호가목")
        .replace("호의 나목", "호나목")
        .replace("호의 다목", "호다목")
        .replace("호의 라목", "호라목")
        .replace("호의 마목", "호마목");

    // Insert a missing space before `영 제<digit>` / `법 제<digit>` glued to a Korean particle
    // (e.g. `이란영 제2조`, `때에는영 제22조`, `따라법 제5조`, caused by inline `<a>` tags without spaces).
    for kw in ["영 제", "법 제"] {
        let mut scan = 0usize;
        while let Some(rel) = s[scan..].find(kw) {
            let p0 = scan + rel;
            let after = &s[p0 + kw.len()..];
            if after.bytes().next().is_some_and(|b| b.is_ascii_digit())
                && let Some(prev_ch) = s[..p0].chars().next_back()
                && matches!(
                    prev_ch,
                    '란' | '는'
                        | '은'
                        | '에'
                        | '의'
                        | '과'
                        | '와'
                        | '을'
                        | '를'
                        | '도'
                        | '로'
                        | '고'
                        | '여'
                        | '라'
                        | '며'
                        | '서'
                        | '나'
                        | '니'
                )
            {
                s.insert(p0, ' ');
                scan = p0 + 1 + kw.len();
            } else {
                scan = p0 + kw.len();
            }
        }
    }

    // Repair missing opening `「` before `...법/시행령/시행규칙」 제` (e.g. `전통시장 ... 특별법 시행령」 제29조`).
    {
        let mut fixed = String::with_capacity(s.len() + 8);
        let mut cursor = 0usize;
        while let Some(rel) = s[cursor..].find('」') {
            let close = cursor + rel;
            let seg = &s[cursor..close];
            if seg.rfind('「').is_none() {
                // Insert opening `「` right after the last sentence/clause delimiter before the name.
                let start_off = seg
                    .rfind(|c: char| {
                        matches!(c, '.' | ',' | ';' | ':' | '(' | '[' | '\n')
                            || (0x2460..=0x2473).contains(&u32::from(c))
                    })
                    .map_or(0, |p| p + seg[p..].chars().next().unwrap().len_utf8());
                let lead = &seg[..start_off];
                let body = seg[start_off..].trim_start();
                fixed.push_str(lead);
                if !lead.is_empty() && !lead.ends_with(' ') {
                    fixed.push(' ');
                }
                fixed.push('「');
                fixed.push_str(body);
                fixed.push('」');
            } else {
                fixed.push_str(seg);
                fixed.push('」');
            }
            cursor = close + '」'.len_utf8();
        }
        fixed.push_str(&s[cursor..]);
        s = fixed;
    }

    // Expand non-standard ordinance aliases (e.g. `대가기준 제14조` -> `「...대가기준」 제14조`)
    // so outside-corpus standards are never misread as internal ordinance articles.
    for (alias, fulls) in aliases {
        if matches!(
            alias.as_str(),
            "법" | "영" | "령" | "규칙" | "시행령" | "시행규칙" | "조례"
        ) || fulls.len() != 1
        {
            continue;
        }
        let full = fulls.iter().next().unwrap();
        let needle = format!("{alias} 제");
        if s.contains(&needle) {
            let mut replaced = String::with_capacity(s.len() + 16);
            let mut p = 0usize;
            while let Some(rel) = s[p..].find(&needle) {
                let pos = p + rel;
                let ok_before = (pos == 0
                    || s[..pos].chars().next_back().is_none_or(|c| {
                        c.is_whitespace() || matches!(c, '(' | '[' | ',' | '·' | 'ㆍ')
                    }))
                    && {
                        let bt = s[..pos].trim_end();
                        !bt.ends_with("같은")
                            && !bt.ends_with("이")
                            && !bt.ends_with("동")
                            && !bt.ends_with('」')
                    };
                if ok_before {
                    replaced.push_str(&s[p..pos]);
                    replaced.push_str(&format!("「{full}」 제"));
                    p = pos + needle.len();
                } else {
                    replaced.push_str(&s[p..pos + alias.len()]);
                    p = pos + alias.len();
                }
            }
            replaced.push_str(&s[p..]);
            s = replaced;
        }
    }

    // Strip quotes directly wrapping `별표` (with or without spaces, e.g. `“별표1”`, `" 별표 1의2 "`).
    for pat in ["\" 별표", "\"별표", "“ 별표", "“별표", "' 별표", "'별표"] {
        while let Some(pos) = s.find(pat) {
            let after_open = pos + pat.len();
            let rest = &s[after_open..];
            if let Some(qrel) = rest.find(['"', '”', '\''])
                && qrel <= 24
            {
                let inner = rest[..qrel].trim();
                let tail = &rest[qrel + rest[qrel..].chars().next().unwrap().len_utf8()..];
                s = format!("{} 별표 {inner} {tail}", &s[..pos]);
            } else {
                break;
            }
        }
    }

    // Repair `(영 제<digits>항` (missing article number inside paren) -> `(같은 조 제<digits>항`,
    // and `호 제<digits>호` (missing comma between items) -> `호, 제<digits>호`.
    {
        let mut scan = 0usize;
        while let Some(rel) = s[scan..].find("(영 제") {
            let p0 = scan + rel;
            let after = &s[p0 + "(영 제".len()..];
            let d = after.bytes().take_while(u8::is_ascii_digit).count();
            if d > 0 && after[d..].starts_with('항') {
                s = format!("{}(같은 조 제{}", &s[..p0], after);
                scan = p0 + "(같은 조 제".len();
            } else {
                scan = p0 + "(영 제".len();
            }
        }
        scan = 0;
        while let Some(rel) = s[scan..].find("호 제") {
            let p0 = scan + rel;
            let after = &s[p0 + "호 제".len()..];
            let d = after.bytes().take_while(u8::is_ascii_digit).count();
            if d > 0 && after[d..].starts_with('호') {
                s = format!("{}호, 제{}", &s[..p0], after);
                scan = p0 + "호, 제".len();
            } else {
                scan = p0 + "호 제".len();
            }
        }
    }

    // Normalize `각 목의`/`각목의 <short noun> 및 제<n>호` -> `및 제<n>호` so parallel external item carries cleanly.
    for km in ["각 목의 ", "각목의 "] {
        let mut scan = 0usize;
        while let Some(rel) = s[scan..].find(km) {
            let p0 = scan + rel;
            let after = &s[p0 + km.len()..];
            if let Some(m) = after.find(" 및 제")
                && m <= 30
                && !after[..m].contains(['.', ',', ';', '「', '」'])
            {
                s = format!("{}{}", &s[..p0], &after[m..]);
                scan = p0 + 1;
            } else {
                scan = p0 + km.len();
            }
        }
    }

    // Normalize `같은 기준 제...`, `같은 고시 제...`, spaceless `동 법 제`, and historical `...개정조례 제M조`.
    s = s
        .replace("같은 기준 제", "「외부기준」 제")
        .replace("같은 고시 제", "「외부고시」 제")
        .replace("같은 지침 제", "「외부지침」 제")
        .replace("동 법 제", "동법 제")
        .replace("동 조 제", "동조 제")
        .replace("동 항 제", "동항 제")
        .replace("동 호", "동호");
    for hist in ["일부개정조례 제", "전부개정조례 제", "개정조례 제"] {
        if s.contains(hist) {
            s = s.replace(hist, "「개정조례」 제");
        }
    }

    // Collapse any short annex label between `별표 <num>[의<num>]` and `제<n>호`
    // (e.g. `별표 15 중 위반건축물란의 제1호`, `별표 1 비고란 제10호`, `별표16 의 제11호`).
    {
        let mut scan = 0usize;
        while let Some(rel) = s[scan..].find("별표") {
            let bp = scan + rel;
            let after_bp = bp + "별표".len();
            let rest = &s[after_bp..];
            let ws1 = rest.len() - rest.trim_start().len();
            let after_ws = &rest[ws1..];
            let d1 = after_ws.bytes().take_while(u8::is_ascii_digit).count();
            let mut num_end = after_bp + ws1 + d1;
            if d1 > 0
                && let Some(after_ui) = s[num_end..].strip_prefix('의')
            {
                let d2 = after_ui.bytes().take_while(u8::is_ascii_digit).count();
                if d2 > 0 {
                    num_end += '의'.len_utf8() + d2;
                }
            }
            // Look ahead up to 64 bytes for `제<digits>호` with no `.`, `;`, `「`, or `조`.
            let win_end = s
                .char_indices()
                .map(|(idx, _)| idx)
                .take_while(|&idx| idx <= num_end + 64)
                .last()
                .unwrap_or(num_end)
                .max(num_end);
            let win = &s[num_end..win_end];
            if let Some(je_rel) = win.find('제') {
                let gap_txt = &win[..je_rel];
                let after_je = &s[num_end + je_rel + '제'.len_utf8()..];
                let hd = after_je.bytes().take_while(u8::is_ascii_digit).count();
                if !gap_txt.trim().is_empty()
                    && hd > 0
                    && after_je[hd..].starts_with('호')
                    && !gap_txt.contains(['.', ';', '「', '」', '조', '\n'])
                {
                    let kept_num = if d1 > 0 {
                        s[bp..num_end].to_owned()
                    } else {
                        "별표 1".to_owned()
                    };
                    s = format!("{}{kept_num} {}", &s[..bp], &s[num_end + je_rel..]);
                    scan = bp + kept_num.len() + 1;
                    continue;
                }
            }
            scan = num_end.max(after_bp);
        }
    }

    // Collapse `제 <digits>` -> `제<digits>`, `제<n>조 <m> 제<k>항` -> `제<n>조의<m>제<k>항`,
    // and `제<n>의<m>호` -> `제<n>호의<m>`.
    let mut out = String::with_capacity(s.len());
    let chars: Vec<char> = s.chars().collect();
    let mut i = 0;
    while i < chars.len() {
        if chars[i] == '제' {
            let mut j = i + 1;
            while j < chars.len() && chars[j] == ' ' {
                j += 1;
            }
            if j > i + 1 && j < chars.len() && chars[j].is_ascii_digit() {
                out.push('제');
                i = j;
                continue;
            }
            let mut a1 = i + 1;
            while a1 < chars.len() && chars[a1].is_ascii_digit() {
                a1 += 1;
            }
            // Check `제<digits>조<digits>[ ]제<digits>항` (missing `의` typo, e.g. `제15조4제1항`, `제115조2 제2항`)
            if a1 > i + 1
                && a1 + 2 < chars.len()
                && chars[a1] == '조'
                && chars[a1 + 1].is_ascii_digit()
            {
                let mut a2 = a1 + 1;
                while a2 < chars.len() && chars[a2].is_ascii_digit() {
                    a2 += 1;
                }
                let mut sp = a2;
                while sp < chars.len() && chars[sp] == ' ' {
                    sp += 1;
                }
                if sp < chars.len() && chars[sp] == '제' {
                    out.push('제');
                    for &ch in &chars[i + 1..a1] {
                        out.push(ch);
                    }
                    out.push_str("조의");
                    for &ch in &chars[a1 + 1..a2] {
                        out.push(ch);
                    }
                    i = sp;
                    continue;
                }
            }
            // Check `제<digits>의<digits>제<digits>항` (missing `조` typo, e.g. `법 제77의4제1항`, `제78의3제12항`)
            if a1 > i + 1
                && a1 + 2 < chars.len()
                && chars[a1] == '의'
                && chars[a1 + 1].is_ascii_digit()
            {
                let mut a2 = a1 + 1;
                while a2 < chars.len() && chars[a2].is_ascii_digit() {
                    a2 += 1;
                }
                let mut sp = a2;
                while sp < chars.len() && chars[sp] == ' ' {
                    sp += 1;
                }
                if sp + 1 < chars.len() && chars[sp] == '제' && chars[sp + 1].is_ascii_digit() {
                    out.push('제');
                    for &ch in &chars[i + 1..a1] {
                        out.push(ch);
                    }
                    out.push_str("조의");
                    for &ch in &chars[a1 + 1..a2] {
                        out.push(ch);
                    }
                    i = sp;
                    continue;
                }
            }
            // Check `제<digits>제<digits>항` (missing `조` typo, e.g. `건축법 제14제1항`)
            if a1 > i + 1
                && a1 + 1 < chars.len()
                && chars[a1] == '제'
                && chars[a1 + 1].is_ascii_digit()
            {
                out.push('제');
                for &ch in &chars[i + 1..a1] {
                    out.push(ch);
                }
                out.push('조');
                i = a1;
                continue;
            }
            // Check `제<digits>조[의<digits>]의[ ]제<digits>항` (extra `의` typo, e.g. `제78조의3의제12항`)
            if a1 > i + 1 && a1 < chars.len() && chars[a1] == '조' {
                let mut cur = a1 + 1;
                if cur < chars.len() && chars[cur] == '의' {
                    let mut b = cur + 1;
                    while b < chars.len() && chars[b].is_ascii_digit() {
                        b += 1;
                    }
                    if b > cur + 1 {
                        cur = b;
                    }
                }
                if cur < chars.len() && chars[cur] == '의' {
                    let mut sp = cur + 1;
                    while sp < chars.len() && chars[sp] == ' ' {
                        sp += 1;
                    }
                    if sp + 1 < chars.len() && chars[sp] == '제' && chars[sp + 1].is_ascii_digit()
                    {
                        let mut hd = sp + 1;
                        while hd < chars.len() && chars[hd].is_ascii_digit() {
                            hd += 1;
                        }
                        if hd < chars.len() && matches!(chars[hd], '항' | '호') {
                            for &ch in &chars[i..cur] {
                                out.push(ch);
                            }
                            i = sp;
                            continue;
                        }
                    }
                }
            }
            // Check `제<digits>조 <digits> 제` (missing `의` typo, e.g. `법 제21조 2 제6항`)
            if a1 > i + 1
                && a1 + 3 < chars.len()
                && chars[a1] == '조'
                && chars[a1 + 1] == ' '
                && chars[a1 + 2].is_ascii_digit()
            {
                let mut a2 = a1 + 2;
                while a2 < chars.len() && chars[a2].is_ascii_digit() {
                    a2 += 1;
                }
                if a2 + 1 < chars.len() && chars[a2] == ' ' && chars[a2 + 1] == '제' {
                    out.push('제');
                    for &ch in &chars[i + 1..a1] {
                        out.push(ch);
                    }
                    out.push_str("조의");
                    for &ch in &chars[a1 + 2..a2] {
                        out.push(ch);
                    }
                    i = a2 + 1;
                    continue;
                }
            }
            // Check `제<digits>의<digits>호`
            let mut d1 = i + 1;
            while d1 < chars.len() && chars[d1].is_ascii_digit() {
                d1 += 1;
            }
            if d1 > i + 1 && d1 < chars.len() && chars[d1] == '의' {
                let mut d2 = d1 + 1;
                while d2 < chars.len() && chars[d2].is_ascii_digit() {
                    d2 += 1;
                }
                if d2 > d1 + 1 && d2 < chars.len() && chars[d2] == '호' {
                    out.push('제');
                    for &ch in &chars[i + 1..d1] {
                        out.push(ch);
                    }
                    out.push_str("호의");
                    for &ch in &chars[d1 + 1..d2] {
                        out.push(ch);
                    }
                    i = d2 + 1;
                    continue;
                }
            }
        }
        out.push(chars[i]);
        i += 1;
    }

    // Strip `(이하 ...이라 한다)` / `(이하 ...라 한다)` right after `법 시행령`/`법 시행규칙`/`시행령`/`시행규칙`
    // so the short-name rewrite binds directly to the following `제N조`.
    {
        let mut scan = 0usize;
        while let Some(rel) = s[scan..].find("(이하") {
            let p0 = scan + rel;
            let before = s[..p0].trim_end();
            if (before.ends_with("시행령") || before.ends_with("시행규칙"))
                && let Some(close) = s[p0..].find(')')
                && close <= 48
            {
                s = format!("{} {}", &s[..p0], s[p0 + close + 1..].trim_start());
                scan = p0 + 1;
            } else {
                scan = p0 + "(이하".len();
            }
        }
    }

    // Rewrite standalone ordinance short-names (`법 시행령`, `법 시행규칙`, `시행령`, `시행규칙`, `령`,
    // ministerial `...부령`) directly before `제<digit>` or `<digit>조` into `영`/`규칙`,
    // NEVER rewriting `같은 법 시행령` or `이 법 시행령`.
    let mut norm = String::with_capacity(out.len());
    let bytes = out.as_bytes();
    let mut p = 0usize;
    let is_boundary = |idx: usize| -> bool {
        if idx == 0 {
            return true;
        }
        out[..idx].chars().next_back().is_none_or(|c| {
            c.is_whitespace() || matches!(c, '(' | '[' | ',' | '·' | 'ㆍ' | '“' | '"' | ':' | ';')
        })
    };
    let preceded_by_rel = |idx: usize| -> bool {
        let bt = out[..idx].trim_end();
        bt.ends_with("같은")
            || bt.ends_with("이")
            || bt.ends_with("동")
            || bt.ends_with('」')
            || bt.ends_with("법")
            || bt.ends_with("법률")
    };
    while p < bytes.len() {
        let rest = &out[p..];
        let mut matched_rw: Option<(String, usize)> = None;
        if is_boundary(p) {
            for (pat, rep, skip_after_rel) in [
                ("법 시행령", "영", true),
                ("법 시행규칙", "규칙", true),
                ("국토교통부령", "규칙", true),
                ("행정안전부령", "규칙", true),
                ("환경부령", "규칙", true),
                ("기후에너지환경부령", "규칙", true),
                ("산업통상자원부령", "규칙", true),
                ("산업통상부령", "규칙", true),
                ("보건복지부령", "규칙", true),
                ("농림축산식품부령", "규칙", true),
                ("해양수산부령", "규칙", true),
                ("문화체육관광부령", "규칙", true),
                ("고용노동부령", "규칙", true),
                ("재정경제부령", "규칙", true),
                ("기획재정부령", "규칙", true),
                ("시행규칙", "규칙", true),
                ("시행령", "영", true),
                ("령", "영", true),
                ("영", "영", false),
                ("법", "법", false),
                ("규칙", "규칙", false),
            ] {
                if skip_after_rel && preceded_by_rel(p) {
                    continue;
                }
                if let Some(after) = rest.strip_prefix(pat)
                    && (after.starts_with(char::is_whitespace)
                        || after.starts_with(|c: char| c.is_ascii_digit()))
                {
                    let trimmed = after.trim_start();
                    let eff_rep = if (!has_inferred_rule && rep == "규칙" && pat != "규칙")
                        || (!has_inferred_decree && rep == "영" && pat != "영")
                    {
                        format!("「{pat}」")
                    } else {
                        rep.to_owned()
                    };
                    if after.starts_with(char::is_whitespace) && trimmed.starts_with('제') {
                        if pat != eff_rep {
                            matched_rw = Some((eff_rep, pat.len()));
                        }
                        break;
                    }
                    // Repair missing `제` typo like `영 86조제3항` or `영85조제11항` -> `영 제86조제3항`
                    let d = trimmed.bytes().take_while(u8::is_ascii_digit).count();
                    if d > 0 && trimmed[d..].starts_with('조') {
                        let ws_len = after.len() - trimmed.len();
                        matched_rw = Some((format!("{eff_rep} 제"), pat.len() + ws_len));
                        break;
                    }
                }
            }
        }
        if let Some((rep, adv)) = matched_rw {
            norm.push_str(&rep);
            p += adv;
        } else {
            let ch = rest.chars().next().unwrap();
            norm.push(ch);
            p += ch.len_utf8();
        }
    }
    norm
}

fn load_old_ministries(path: Option<&Path>) -> Result<Vec<(String, String)>> {
    let Some(p) = path else {
        return Ok(Vec::new());
    };
    let mut out = Vec::new();
    for (idx, line) in fs::read_to_string(p)?.lines().enumerate() {
        if idx == 0 || line.trim().is_empty() || line.starts_with('#') {
            continue;
        }
        let cols: Vec<&str> = line.split('\t').collect();
        if cols.len() >= 2 && !cols[0].trim().is_empty() {
            out.push((cols[0].trim().to_owned(), cols[1].trim().to_owned()));
        }
    }
    Ok(out)
}

fn current_ministry_set() -> BTreeSet<String> {
    [
        "재정경제부",
        "교육부",
        "과학기술정보통신부",
        "외교부",
        "통일부",
        "법무부",
        "국방부",
        "행정안전부",
        "국가보훈부",
        "문화체육관광부",
        "농림축산식품부",
        "산업통상부",
        "보건복지부",
        "기후에너지환경부",
        "고용노동부",
        "성평등가족부",
        "국토교통부",
        "해양수산부",
        "중소벤처기업부",
        "기획예산처",
        "지식재산처",
        "국가데이터처",
        "국무조정실",
        "국무총리비서실",
        "법제처",
        "식품의약품안전처",
        "인사혁신처",
        "방송미디어통신위원회",
        "공정거래위원회",
        "금융위원회",
        "개인정보보호위원회",
        "국민권익위원회",
        "원자력안전위원회",
        "국세청",
        "관세청",
        "조달청",
        "경찰청",
        "소방청",
        "국가유산청",
        "농촌진흥청",
        "산림청",
        "기상청",
        "질병관리청",
        "행정중심복합도시건설청",
        "새만금개발청",
        "해양경찰청",
        "방위사업청",
        "병무청",
        "우주항공청",
        "재외동포청",
    ]
    .into_iter()
    .map(str::to_owned)
    .collect()
}

fn lean_quote(s: &str) -> String {
    let mut out = String::from("\"");
    for c in s.chars() {
        match c {
            '\\' => out.push_str("\\\\"),
            '"' => out.push_str("\\\""),
            '\n' => out.push_str("\\n"),
            '\r' => out.push_str("\\r"),
            '\t' => out.push_str("\\t"),
            c if c.is_control() => out.push(' '),
            c => out.push(c),
        }
    }
    out.push('"');
    out
}

fn sec_lean_expr(sec: &Section) -> String {
    let subs: Vec<String> = sec
        .subs
        .iter()
        .map(|(p, st)| format!("({}, .{})", lean_quote(p), st))
        .collect();
    format!(
        "⟨{}, {}, .{}, [{}]⟩",
        lean_quote(&sec.id),
        lean_quote(&sec.key),
        sec.status,
        subs.join(", ")
    )
}

fn law_lean_expr(doc_id: &str, sections: &[Section]) -> String {
    let keys: Vec<String> = sections.iter().map(|s| lean_quote(&s.key)).collect();
    format!("⟨{}, [{}]⟩", lean_quote(doc_id), keys.join(", "))
}

fn lean_ident(s: &str) -> String {
    let mut out = String::with_capacity(s.len() + 2);
    out.push('x');
    for c in s.chars() {
        if c.is_ascii_alphanumeric() || c == '_' {
            out.push(c);
        } else {
            out.push('_');
        }
    }
    out
}

const KERNEL: &[(&str, &[u8])] = &[
    (
        "LawKr/Kernel/Basic.lean",
        include_bytes!("../fixtures/kernel/LawKr/Kernel/Basic.lean"),
    ),
    (
        "LawKr/Kernel/Fault.lean",
        include_bytes!("../fixtures/kernel/LawKr/Kernel/Fault.lean"),
    ),
    (
        "LawKr/Kernel/Norm.lean",
        include_bytes!("../fixtures/kernel/LawKr/Kernel/Norm.lean"),
    ),
    (
        "LawKr/Kernel/Examples.lean",
        include_bytes!("../fixtures/kernel/LawKr/Kernel/Examples.lean"),
    ),
    (
        "lakefile.toml",
        include_bytes!("../fixtures/kernel/lakefile.toml"),
    ),
    (
        "lean-toolchain",
        include_bytes!("../fixtures/kernel/lean-toolchain"),
    ),
];

fn csv_escape(s: &str) -> String {
    if s.contains([',', '"', '\n', '\r']) {
        format!("\"{}\"", s.replace('"', "\"\""))
    } else {
        s.to_owned()
    }
}

pub fn run(args: &Args<'_>) -> Result<Value> {
    let as_of: u32 = args
        .as_of
        .parse()
        .map_err(|_| format!("invalid --as-of {}", args.as_of))?;
    let lg = LgResolver::load(args.lg_codes)?;
    let central_laws = check::load_laws(args.graph)?;
    let mut central_by_norm: BTreeMap<String, Vec<usize>> = BTreeMap::new();
    for (idx, law) in central_laws.iter().enumerate() {
        let nk = normalize_law_name(&law.law_name);
        central_by_norm.entry(nk).or_default().push(idx);
    }
    let resolve_central = |name: &str| -> Option<usize> {
        let nk = normalize_law_name(name);
        let hits = central_by_norm.get(&nk)?;
        (hits.len() == 1).then_some(hits[0])
    };
    let old_names = load_old_ministries(args.old_names)?;
    let current_names = current_ministry_set();

    // 1. Scan & parse all ordin_seq/*/body.html
    let mut seq_dirs: Vec<(String, PathBuf)> = Vec::new();
    for entry in fs::read_dir(args.ordin_dir)? {
        let entry = entry?;
        let p = entry.path();
        if p.is_dir() {
            let body = p.join("body.html");
            if body.is_file() {
                let name = entry.file_name().to_string_lossy().into_owned();
                seq_dirs.push((name, body));
            }
        }
    }
    seq_dirs.sort_by(|a, b| a.0.cmp(&b.0));

    let mut raw_files_scanned = 0usize;
    let mut lg_unresolved: BTreeMap<String, usize> = BTreeMap::new();
    let mut dedup: BTreeMap<String, ParsedOrdinance> = BTreeMap::new();
    let mut duplicates_collapsed = 0usize;

    for (seq_name, body_path) in &seq_dirs {
        raw_files_scanned += 1;
        let bytes = fs::read(body_path)?;
        let Some((ord, unres)) = parse_ordinance_html(seq_name, &bytes, &lg) else {
            continue;
        };
        if let Some(reg) = unres {
            *lg_unresolved.entry(reg).or_default() += 1;
            continue;
        }
        if let Some(prev) = dedup.get(&ord.doc_id) {
            duplicates_collapsed += 1;
            let key_new = (
                ord.anc_yd.as_str(),
                ord.anc_no.parse::<u64>().unwrap_or(0),
                ord.ordin_seq.parse::<u64>().unwrap_or(0),
            );
            let key_old = (
                prev.anc_yd.as_str(),
                prev.anc_no.parse::<u64>().unwrap_or(0),
                prev.ordin_seq.parse::<u64>().unwrap_or(0),
            );
            if key_new > key_old {
                dedup.insert(ord.doc_id.clone(), ord);
            }
        } else {
            dedup.insert(ord.doc_id.clone(), ord);
        }
    }

    let mut ordinances: Vec<ParsedOrdinance> = dedup.into_values().collect();
    let mut not_yet_ordinances = 0usize;
    for ord in &mut ordinances {
        if ord.ef_yd.parse::<u32>().is_ok_and(|d| d > as_of) {
            not_yet_ordinances += 1;
            for sec in &mut ord.sections {
                if sec.status == "inForce" {
                    sec.status = "notYet".to_owned();
                }
                for (_, st) in &mut sec.subs {
                    if st == "inForce" {
                        *st = "notYet".to_owned();
                    }
                }
            }
            for nd in &mut ord.text_nodes {
                if nd.status == "inForce" {
                    nd.status = "notYet".to_owned();
                }
            }
        }
    }
    let mut total_articles = 0usize;
    let mut total_places = 0usize;
    let mut refs_total = 0usize;
    let mut refs_ok_internal = 0usize;
    let mut refs_ok_central = 0usize;
    let mut refs_unresolved = 0usize;
    let mut refs_fault_edges = 0usize;
    let mut by_kind: BTreeMap<String, usize> = BTreeMap::new();
    let mut by_family: BTreeMap<String, usize> = BTreeMap::new();
    let mut by_method: BTreeMap<String, usize> = BTreeMap::new();
    let mut regions_covered: BTreeSet<String> = BTreeSet::new();

    let mut ord_refs: Vec<Vec<ProvedRef>> = Vec::with_capacity(ordinances.len());
    let mut ord_faults: Vec<Vec<OrdFault>> = Vec::with_capacity(ordinances.len());
    let mut all_fault_rows: Vec<Value> = Vec::new();
    let mut all_ord_rows: Vec<Value> = Vec::new();

    for ord in &ordinances {
        regions_covered.insert(ord.lg_code.clone());
        total_articles += ord.sections.len();
        total_places += ord.text_nodes.len();
        let aliases = extract_ordinance_aliases(&ord.text_nodes);
        let mut refs_for_ord = Vec::new();
        let mut faults_for_ord: BTreeMap<String, OrdFault> = BTreeMap::new();

        // Infer unique parent act, decree, and rule from explicit aliases in the ordinance.
        let infer_alias_by_suffix = |want: &str| -> Option<usize> {
            let mut cands = BTreeSet::new();
            for fulls in aliases.values() {
                for f in fulls {
                    let ok = match want {
                        "act" => f.ends_with("법") || f.ends_with("법률"),
                        "decree" => f.ends_with("시행령"),
                        "rule" => f.ends_with("시행규칙"),
                        _ => false,
                    };
                    if ok && let Some(idx) = resolve_central(f) {
                        cands.insert(idx);
                    }
                }
            }
            if cands.len() == 1 {
                cands.into_iter().next()
            } else {
                None
            }
        };
        let inferred_decree_direct = aliases
            .get("영")
            .or_else(|| aliases.get("시행령"))
            .or_else(|| aliases.get("령"))
            .or_else(|| aliases.get("대통령령"))
            .filter(|s| s.len() == 1)
            .and_then(|s| s.iter().next())
            .and_then(|f| resolve_central(f))
            .or_else(|| infer_alias_by_suffix("decree"));
        let inferred_act = aliases
            .get("법")
            .filter(|s| s.len() == 1)
            .and_then(|s| s.iter().next())
            .and_then(|f| resolve_central(f))
            .or_else(|| infer_alias_by_suffix("act"))
            .or_else(|| {
                inferred_decree_direct.and_then(|di| {
                    let base = references::base_name(&central_laws[di].law_name);
                    resolve_central(base)
                })
            });
        let inferred_decree = inferred_decree_direct.or_else(|| {
            inferred_act
                .and_then(|ai| resolve_central(&format!("{} 시행령", central_laws[ai].law_name)))
        });
        let inferred_rule = aliases
            .get("규칙")
            .or_else(|| aliases.get("시행규칙"))
            .filter(|s| s.len() == 1)
            .and_then(|s| s.iter().next())
            .and_then(|f| resolve_central(f))
            .or_else(|| infer_alias_by_suffix("rule"))
            .or_else(|| {
                inferred_act.and_then(|ai| {
                    resolve_central(&format!("{} 시행규칙", central_laws[ai].law_name))
                })
            });

        let known_fn = |name: &str| -> bool {
            if matches!(name, "법" | "영" | "령" | "규칙" | "시행령" | "시행규칙") {
                return true;
            }
            aliases.contains_key(name) || resolve_central(name).is_some()
        };

        let resolve_target_law = |raw: &str| -> Option<usize> {
            if let Some(set) = aliases.get(raw)
                && set.len() == 1
                && let Some(full) = set.iter().next()
                && let Some(idx) = resolve_central(full)
            {
                return Some(idx);
            }
            match raw {
                "법" => return inferred_act,
                "영" | "령" | "시행령" => return inferred_decree,
                "규칙" | "시행규칙" => return inferred_rule,
                _ => {}
            }
            resolve_central(raw)
        };

        // Track paragraphs/articles whose lead-in delegates item numbering to an external `별표`
        // (e.g. `영 별표 1 "용도별 건축물" 중 다음 각 호`, `영 제3조의4 별표 1 ... 용도`).
        let mut annex_list_paras: BTreeSet<(String, String)> = BTreeSet::new();
        for nd in &ord.text_nodes {
            if !nd.path.contains('/')
                && nd.text.contains("별표")
                && (nd.text.contains("다음 각 호")
                    || nd.text.contains("다음 각호")
                    || nd.text.contains("별표 1")
                    || nd.text.contains("별표1"))
            {
                annex_list_paras.insert((nd.art_key.clone(), nd.path.clone()));
            }
        }

        let mut scope = references::Scope::default();
        let mut prev_art = String::new();
        for nd in &ord.text_nodes {
            if nd.status != "inForce" {
                continue;
            }
            if nd.art_key != prev_art {
                scope = references::Scope::default();
                prev_art = nd.art_key.clone();
            }
            let Some(src_sec) = ord.section_by_id(&format!("{}#{}", ord.doc_id, nd.art_key)) else {
                continue;
            };
            let src_idx = if nd.path.is_empty() {
                None
            } else {
                src_sec.index(&nd.path)
            };
            if !nd.path.is_empty() && src_idx.is_none() {
                continue;
            }

            let para_key = nd.path.split('/').next().unwrap_or("0").to_owned();
            let in_annex_list =
                nd.path.contains('/') && annex_list_paras.contains(&(nd.art_key.clone(), para_key));
            let pre_text = preprocess_ordin_text(
                &nd.text,
                &aliases,
                inferred_rule.is_some(),
                inferred_decree.is_some(),
            );
            let cites =
                references::extract_scoped(&pre_text, &nd.art_key, &nd.path, &mut scope, &known_fn);
            for c in cites {
                if c.kind == "delegation" {
                    continue;
                }
                refs_total += 1;
                // Annex (`별표`) item/subitem reference inside an annex-list paragraph or annex clause.
                if c.target.law.is_none()
                    && c.target.key.as_deref() == Some(nd.art_key.as_str())
                    && !nd.text.contains("이 조")
                    && ((in_annex_list
                        && (c.evidence.contains('호') || c.evidence.contains('목'))
                        && !c.evidence.contains('조')
                        && !c.evidence.contains('항'))
                        || (nd.text.contains("별표")
                            && !nd.text.contains("다음 각 호")
                            && !nd.text.contains("다음 각호")
                            && !c.evidence.contains('조')
                            && !c.evidence.contains('항')
                            && (c.evidence.contains('호') || c.evidence.contains('목'))))
                {
                    refs_unresolved += 1;
                    continue;
                }
                // Bare `제N호` immediately following an external `영 제`/`법 제` clause in the same node
                // (including `다만, 제14호` follow-up sentences) without explicit `이 조` / `다음 각 호`.
                if c.target.law.is_none()
                    && c.target.key.as_deref() == Some(nd.art_key.as_str())
                    && !nd.text.contains("이 조")
                    && !nd.text.contains("다음 각 호")
                    && !nd.text.contains("다음 각호")
                    && !c.evidence.contains('조')
                    && !c.evidence.contains('항')
                    && (c.evidence.contains('호') || c.evidence.contains('목'))
                {
                    let prev_txt = &pre_text[..c.span[0].min(pre_text.len())];
                    if prev_txt.contains("영 제")
                        || prev_txt.contains("법 제")
                        || prev_txt.contains("규칙 제")
                        || prev_txt.contains('」')
                    {
                        refs_unresolved += 1;
                        continue;
                    }
                }
                if c.reason.is_some() {
                    refs_unresolved += 1;
                    continue;
                }
                let Some(tkey) = c.target.key.as_deref() else {
                    refs_unresolved += 1;
                    continue;
                };
                let tpath = c.target.path.as_deref().unwrap_or("");
                let source_url = format!(
                    "https://www.law.go.kr/LSW/ordinInfoP.do?ordinSeq={}",
                    ord.ordin_seq
                );

                match c.target.law.as_deref() {
                    None => {
                        let explicit_self =
                            c.evidence.starts_with("이 조례") || c.evidence.starts_with("이 조");
                        let hits = ord.by_key(tkey);
                        if hits.is_empty() {
                            if !explicit_self {
                                refs_unresolved += 1;
                                continue;
                            }
                            let target_str = format!("{}#{tkey}", ord.doc_id);
                            let fid = format!(
                                "danglingRef:{}:{target_str}:{}",
                                nd.id,
                                &sha256(
                                    format!("danglingRef\0{}\0{target_str}\0{}", nd.id, nd.text)
                                        .as_bytes()
                                )[..16]
                            );
                            let row = json!({
                                "id": fid, "family": "reference", "kind": "danglingRef", "method": "proof",
                                "ordin_id": ord.ordin_id, "lg_code": ord.lg_code, "region": ord.region,
                                "ordin_name": ord.ordin_name, "ordin_seq": ord.ordin_seq, "ef_yd": ord.ef_yd,
                                "raw_html_sha256": ord.raw_sha256, "site": nd.id, "target": target_str,
                                "target_law_name": ord.ordin_name, "evidence": "noArticle",
                                "evidence_args": [tkey], "matched": c.evidence, "words": nd.text,
                                "source_url": source_url
                            });
                            refs_fault_edges += 1;
                            faults_for_ord.entry(fid.clone()).or_insert(OrdFault {
                                id: fid,
                                family: "reference",
                                kind: "danglingRef",
                                method: "proof",
                                site_sec_id: src_sec.id.clone(),
                                site_path: nd.path.clone(),
                                site_idx: src_idx,
                                words: nd.text.clone(),
                                evidence_kind: "noArticle",
                                evidence_dst_is_central: false,
                                evidence_dst_law_idx: 0,
                                evidence_sec_id: String::new(),
                                evidence_args: vec![tkey.to_owned()],
                                json: row,
                            });
                        } else if hits.len() == 1 {
                            let dsec = &ord.sections[hits[0]];
                            match judge(dsec, tpath) {
                                Judgment::Ok => {
                                    refs_ok_internal += 1;
                                    refs_for_ord.push(ProvedRef {
                                        src_sec_id: src_sec.id.clone(),
                                        src_path: nd.path.clone(),
                                        src_idx,
                                        dst_is_central: false,
                                        dst_law_idx: 0,
                                        dst_sec_id: dsec.id.clone(),
                                        dst_path: tpath.to_owned(),
                                        dst_idx: if tpath.is_empty() {
                                            None
                                        } else {
                                            dsec.index(tpath)
                                        },
                                        kind: "internal",
                                    });
                                }
                                Judgment::Ambiguous | Judgment::NotYet => {
                                    refs_unresolved += 1;
                                }
                                j @ (Judgment::Missing
                                | Judgment::Inactive
                                | Judgment::InactiveWhole
                                | Judgment::WrongLevel(_)) => {
                                    if !explicit_self {
                                        refs_unresolved += 1;
                                        continue;
                                    }
                                    if c.inherited {
                                        let self_ok = if src_sec.key != tkey
                                            && judge(src_sec, tpath) == Judgment::Ok
                                        {
                                            true
                                        } else if let Some((_, tail)) = tpath.split_once('/')
                                            && let Some(sp) = nd.path.split('/').next()
                                            && !sp.is_empty()
                                        {
                                            judge(src_sec, &format!("{sp}/{tail}")) == Judgment::Ok
                                        } else {
                                            false
                                        };
                                        if self_ok {
                                            refs_unresolved += 1;
                                            continue;
                                        }
                                    }
                                    let (fkind, evk, ev_args) = match j {
                                        Judgment::Missing => {
                                            ("danglingRef", "missing", vec![tpath.to_owned()])
                                        }
                                        Judgment::Inactive => {
                                            ("refToInactive", "inactive", vec![tpath.to_owned()])
                                        }
                                        Judgment::InactiveWhole => {
                                            ("refToInactive", "inactive", vec![String::new()])
                                        }
                                        Judgment::WrongLevel(fits) => (
                                            "wrongLevel",
                                            "levelSlip",
                                            vec![tpath.to_owned(), fits],
                                        ),
                                        _ => unreachable!(),
                                    };
                                    let target_str = if tpath.is_empty() {
                                        dsec.id.clone()
                                    } else {
                                        format!("{}-{}", dsec.id, tpath.replace('/', "-"))
                                    };
                                    let fid = format!(
                                        "{fkind}:{}:{target_str}:{}",
                                        nd.id,
                                        &sha256(
                                            format!(
                                                "{fkind}\0{}\0{target_str}\0{}",
                                                nd.id, nd.text
                                            )
                                            .as_bytes()
                                        )[..16]
                                    );
                                    let row = json!({
                                        "id": fid, "family": "reference", "kind": fkind, "method": "proof",
                                        "ordin_id": ord.ordin_id, "lg_code": ord.lg_code, "region": ord.region,
                                        "ordin_name": ord.ordin_name, "ordin_seq": ord.ordin_seq, "ef_yd": ord.ef_yd,
                                        "raw_html_sha256": ord.raw_sha256, "site": nd.id, "target": target_str,
                                        "target_law_name": ord.ordin_name, "evidence": evk,
                                        "evidence_args": ev_args, "matched": c.evidence, "words": nd.text,
                                        "source_url": source_url
                                    });
                                    refs_fault_edges += 1;
                                    faults_for_ord.entry(fid.clone()).or_insert(OrdFault {
                                        id: fid,
                                        family: "reference",
                                        kind: fkind,
                                        method: "proof",
                                        site_sec_id: src_sec.id.clone(),
                                        site_path: nd.path.clone(),
                                        site_idx: src_idx,
                                        words: nd.text.clone(),
                                        evidence_kind: evk,
                                        evidence_dst_is_central: false,
                                        evidence_dst_law_idx: 0,
                                        evidence_sec_id: dsec.id.clone(),
                                        evidence_args: ev_args,
                                        json: row,
                                    });
                                }
                            }
                        } else {
                            refs_unresolved += 1;
                        }
                    }
                    Some(ext_name) => {
                        let Some(cidx) = resolve_target_law(ext_name) else {
                            refs_unresolved += 1;
                            continue;
                        };
                        let claw: &LawData = &central_laws[cidx];
                        let hits = claw.by_key(tkey);
                        if hits.is_empty() {
                            if c.inherited
                                && let [si] = ord.by_key(tkey)
                                && judge(&ord.sections[*si], tpath) == Judgment::Ok
                            {
                                refs_unresolved += 1;
                                continue;
                            }
                            let target_str = format!("{}#{tkey}", claw.id);
                            let fid = format!(
                                "danglingRef:{}:{target_str}:{}",
                                nd.id,
                                &sha256(
                                    format!("danglingRef\0{}\0{target_str}\0{}", nd.id, nd.text)
                                        .as_bytes()
                                )[..16]
                            );
                            let row = json!({
                                "id": fid, "family": "reference", "kind": "danglingRef", "method": "proof",
                                "ordin_id": ord.ordin_id, "lg_code": ord.lg_code, "region": ord.region,
                                "ordin_name": ord.ordin_name, "ordin_seq": ord.ordin_seq, "ef_yd": ord.ef_yd,
                                "raw_html_sha256": ord.raw_sha256, "site": nd.id, "target": target_str,
                                "target_law_name": claw.law_name, "evidence": "noArticle",
                                "evidence_args": [tkey], "matched": c.evidence, "words": nd.text,
                                "source_url": source_url
                            });
                            refs_fault_edges += 1;
                            faults_for_ord.entry(fid.clone()).or_insert(OrdFault {
                                id: fid,
                                family: "reference",
                                kind: "danglingRef",
                                method: "proof",
                                site_sec_id: src_sec.id.clone(),
                                site_path: nd.path.clone(),
                                site_idx: src_idx,
                                words: nd.text.clone(),
                                evidence_kind: "noArticle",
                                evidence_dst_is_central: true,
                                evidence_dst_law_idx: cidx,
                                evidence_sec_id: String::new(),
                                evidence_args: vec![tkey.to_owned()],
                                json: row,
                            });
                        } else if hits.len() == 1 {
                            let dsec = &claw.sections[hits[0]];
                            match judge(dsec, tpath) {
                                Judgment::Ok => {
                                    refs_ok_central += 1;
                                    refs_for_ord.push(ProvedRef {
                                        src_sec_id: src_sec.id.clone(),
                                        src_path: nd.path.clone(),
                                        src_idx,
                                        dst_is_central: true,
                                        dst_law_idx: cidx,
                                        dst_sec_id: dsec.id.clone(),
                                        dst_path: tpath.to_owned(),
                                        dst_idx: if tpath.is_empty() {
                                            None
                                        } else {
                                            dsec.index(tpath)
                                        },
                                        kind: if c.kind == "junyong" {
                                            "junyong"
                                        } else {
                                            "external"
                                        },
                                    });
                                }
                                Judgment::Ambiguous | Judgment::NotYet => {
                                    refs_unresolved += 1;
                                }
                                j @ (Judgment::Missing
                                | Judgment::Inactive
                                | Judgment::InactiveWhole
                                | Judgment::WrongLevel(_)) => {
                                    if c.inherited {
                                        let self_ord_ok = matches!(ord.by_key(tkey), [si] if judge(&ord.sections[*si], tpath) == Judgment::Ok)
                                            || judge(src_sec, tpath) == Judgment::Ok
                                            || tpath.split_once('/').is_some_and(|(_, tail)| {
                                                nd.path.split('/').next().is_some_and(|sp| {
                                                    !sp.is_empty()
                                                        && judge(src_sec, &format!("{sp}/{tail}"))
                                                            == Judgment::Ok
                                                })
                                            });
                                        if self_ord_ok {
                                            refs_unresolved += 1;
                                            continue;
                                        }
                                    }
                                    let (fkind, evk, ev_args) = match j {
                                        Judgment::Missing => {
                                            ("danglingRef", "missing", vec![tpath.to_owned()])
                                        }
                                        Judgment::Inactive => {
                                            ("refToInactive", "inactive", vec![tpath.to_owned()])
                                        }
                                        Judgment::InactiveWhole => {
                                            ("refToInactive", "inactive", vec![String::new()])
                                        }
                                        Judgment::WrongLevel(fits) => (
                                            "wrongLevel",
                                            "levelSlip",
                                            vec![tpath.to_owned(), fits],
                                        ),
                                        _ => unreachable!(),
                                    };
                                    let target_str = if tpath.is_empty() {
                                        dsec.id.clone()
                                    } else {
                                        format!("{}-{}", dsec.id, tpath.replace('/', "-"))
                                    };
                                    let fid = format!(
                                        "{fkind}:{}:{target_str}:{}",
                                        nd.id,
                                        &sha256(
                                            format!(
                                                "{fkind}\0{}\0{target_str}\0{}",
                                                nd.id, nd.text
                                            )
                                            .as_bytes()
                                        )[..16]
                                    );
                                    let row = json!({
                                        "id": fid, "family": "reference", "kind": fkind, "method": "proof",
                                        "ordin_id": ord.ordin_id, "lg_code": ord.lg_code, "region": ord.region,
                                        "ordin_name": ord.ordin_name, "ordin_seq": ord.ordin_seq, "ef_yd": ord.ef_yd,
                                        "raw_html_sha256": ord.raw_sha256, "site": nd.id, "target": target_str,
                                        "target_law_name": claw.law_name, "evidence": evk,
                                        "evidence_args": ev_args, "matched": c.evidence, "words": nd.text,
                                        "source_url": source_url
                                    });
                                    refs_fault_edges += 1;
                                    faults_for_ord.entry(fid.clone()).or_insert(OrdFault {
                                        id: fid,
                                        family: "reference",
                                        kind: fkind,
                                        method: "proof",
                                        site_sec_id: src_sec.id.clone(),
                                        site_path: nd.path.clone(),
                                        site_idx: src_idx,
                                        words: nd.text.clone(),
                                        evidence_kind: evk,
                                        evidence_dst_is_central: true,
                                        evidence_dst_law_idx: cidx,
                                        evidence_sec_id: dsec.id.clone(),
                                        evidence_args: ev_args,
                                        json: row,
                                    });
                                }
                            }
                        } else {
                            refs_unresolved += 1;
                        }
                    }
                }
            }

            // Mechanical checks: staleName + expired
            let source_url = format!(
                "https://www.law.go.kr/LSW/ordinInfoP.do?ordinSeq={}",
                ord.ordin_seq
            );
            for (old_name, src_note, _, _) in
                machine::stale_hits(&nd.text, &current_names, &old_names)
            {
                let fid = format!(
                    "staleName:{}:{}",
                    nd.id,
                    &sha256(format!("staleName\0{}\0{old_name}\0{}", nd.id, nd.text).as_bytes())
                        [..16]
                );
                let row = json!({
                    "id": fid, "family": "outdated", "kind": "staleName", "method": "machine",
                    "ordin_id": ord.ordin_id, "lg_code": ord.lg_code, "region": ord.region,
                    "ordin_name": ord.ordin_name, "ordin_seq": ord.ordin_seq, "ef_yd": ord.ef_yd,
                    "raw_html_sha256": ord.raw_sha256, "site": nd.id, "target": Value::Null,
                    "target_law_name": Value::Null, "evidence": "oldName",
                    "evidence_args": [old_name, src_note], "matched": old_name, "words": nd.text,
                    "source_url": source_url
                });
                faults_for_ord.entry(fid.clone()).or_insert(OrdFault {
                    id: fid,
                    family: "outdated",
                    kind: "staleName",
                    method: "machine",
                    site_sec_id: src_sec.id.clone(),
                    site_path: nd.path.clone(),
                    site_idx: src_idx,
                    words: nd.text.clone(),
                    evidence_kind: "oldName",
                    evidence_dst_is_central: false,
                    evidence_dst_law_idx: 0,
                    evidence_sec_id: String::new(),
                    evidence_args: vec![old_name.to_owned(), src_note.to_owned()],
                    json: row,
                });
            }
            for (dt, _, end_idx) in machine::expired_hits(&nd.text, as_of) {
                let tail = &nd.text[end_idx.min(nd.text.len())..];
                let tail_short: String = tail.chars().take(60).collect();
                if [
                    "신고를 한",
                    "신고한",
                    "완료한",
                    "취득한",
                    "취득하고",
                    "설치한",
                    "등록한",
                    "준공된",
                    "허가를 받은",
                    "승인을 받은",
                    "인정을 받은",
                    "년간",
                ]
                .iter()
                .any(|w| tail_short.contains(w))
                {
                    continue;
                }
                let dt_str = dt.to_string();
                let fid = format!(
                    "expired:{}:{dt_str}:{}",
                    nd.id,
                    &sha256(format!("expired\0{}\0{dt_str}\0{}", nd.id, nd.text).as_bytes())[..16]
                );
                let row = json!({
                    "id": fid, "family": "outdated", "kind": "expired", "method": "machine",
                    "ordin_id": ord.ordin_id, "lg_code": ord.lg_code, "region": ord.region,
                    "ordin_name": ord.ordin_name, "ordin_seq": ord.ordin_seq, "ef_yd": ord.ef_yd,
                    "raw_html_sha256": ord.raw_sha256, "site": nd.id, "target": Value::Null,
                    "target_law_name": Value::Null, "evidence": "pastDate",
                    "evidence_args": [dt_str, as_of.to_string()], "matched": dt_str, "words": nd.text,
                    "source_url": source_url
                });
                faults_for_ord.entry(fid.clone()).or_insert(OrdFault {
                    id: fid,
                    family: "outdated",
                    kind: "expired",
                    method: "machine",
                    site_sec_id: src_sec.id.clone(),
                    site_path: nd.path.clone(),
                    site_idx: src_idx,
                    words: nd.text.clone(),
                    evidence_kind: "pastDate",
                    evidence_dst_is_central: false,
                    evidence_dst_law_idx: 0,
                    evidence_sec_id: String::new(),
                    evidence_args: vec![dt.to_string(), as_of.to_string()],
                    json: row,
                });
            }
        }

        let ord_fault_vec: Vec<OrdFault> = faults_for_ord.into_values().collect();
        for f in &ord_fault_vec {
            *by_kind.entry(f.kind.to_owned()).or_default() += 1;
            *by_family.entry(f.family.to_owned()).or_default() += 1;
            *by_method.entry(f.method.to_owned()).or_default() += 1;
            all_fault_rows.push(f.json.clone());
        }
        let ord_status = if ord.ef_yd.parse::<u32>().is_ok_and(|d| d > as_of) {
            "notYet"
        } else {
            "inForce"
        };
        all_ord_rows.push(json!({
            "id": ord.doc_id,
            "status": ord_status,
            "lg_code": ord.lg_code,
            "region": ord.region,
            "ordin_id": ord.ordin_id,
            "ordin_seq": ord.ordin_seq,
            "ordin_name": ord.ordin_name,
            "ef_yd": ord.ef_yd,
            "anc_yd": ord.anc_yd,
            "anc_no": ord.anc_no,
            "raw_html_sha256": ord.raw_sha256,
            "articles": ord.sections.len(),
            "places": ord.text_nodes.len(),
            "proved_refs": refs_for_ord.len(),
            "faults": ord_fault_vec.len(),
            "source_url": format!("https://www.law.go.kr/LSW/ordinInfoP.do?ordinSeq={}", ord.ordin_seq)
        }));
        ord_refs.push(refs_for_ord);
        ord_faults.push(ord_fault_vec);
    }

    // 2. Write production outputs under args.out
    fs::create_dir_all(args.out)?;
    write_jsonl(&args.out.join("ordinances.jsonl"), &all_ord_rows)?;
    write_jsonl(&args.out.join("faults.jsonl"), &all_fault_rows)?;

    let mut csv = String::from(
        "id,family,kind,method,lg_code,region,ordin_id,ordin_seq,ordin_name,ef_yd,site,target,target_law_name,evidence,matched,source_url,raw_html_sha256\n",
    );
    for r in &all_fault_rows {
        let cols = [
            r["id"].as_str().unwrap_or(""),
            r["family"].as_str().unwrap_or(""),
            r["kind"].as_str().unwrap_or(""),
            r["method"].as_str().unwrap_or(""),
            r["lg_code"].as_str().unwrap_or(""),
            r["region"].as_str().unwrap_or(""),
            r["ordin_id"].as_str().unwrap_or(""),
            r["ordin_seq"].as_str().unwrap_or(""),
            r["ordin_name"].as_str().unwrap_or(""),
            r["ef_yd"].as_str().unwrap_or(""),
            r["site"].as_str().unwrap_or(""),
            r["target"].as_str().unwrap_or(""),
            r["target_law_name"].as_str().unwrap_or(""),
            r["evidence"].as_str().unwrap_or(""),
            r["matched"].as_str().unwrap_or(""),
            r["source_url"].as_str().unwrap_or(""),
            r["raw_html_sha256"].as_str().unwrap_or(""),
        ];
        csv.push_str(
            &cols
                .iter()
                .map(|c| csv_escape(c))
                .collect::<Vec<_>>()
                .join(","),
        );
        csv.push('\n');
    }
    atomic_write(&args.out.join("faults.csv"), csv.as_bytes())?;

    let refs_accounted = refs_ok_internal + refs_ok_central + refs_unresolved + refs_fault_edges;
    if refs_total != refs_accounted {
        return Err(format!(
            "ordinance ref conservation violated: refs_total={refs_total} != ok_int={refs_ok_internal} + ok_cen={refs_ok_central} + unresolved={refs_unresolved} + fault_edges={refs_fault_edges}"
        )
        .into());
    }

    let summary = json!({
        "sample": false,
        "as_of": args.as_of,
        "grade": "none: every row is a case awaiting review",
        "raw_files_scanned": raw_files_scanned,
        "duplicates_collapsed": duplicates_collapsed,
        "lg_unresolved_count": lg_unresolved.values().sum::<usize>(),
        "lg_unresolved": lg_unresolved,
        "ordinances": ordinances.len(),
        "not_yet_ordinances": not_yet_ordinances,
        "regions_covered": regions_covered.len(),
        "articles": total_articles,
        "places": total_places,
        "refs_total": refs_total,
        "refs_ok_internal": refs_ok_internal,
        "refs_ok_central": refs_ok_central,
        "refs_ok": refs_ok_internal + refs_ok_central,
        "refs_unresolved": refs_unresolved,
        "refs_fault_edges": refs_fault_edges,
        "faults": all_fault_rows.len(),
        "by_family": by_family,
        "by_kind": by_kind,
        "by_method": by_method
    });
    write_json(&args.out.join("summary.json"), &summary)?;

    // 3. Emit deterministic Lean 4 project (`LawKr.Ordinances.*`) if requested
    if let Some(lean_root) = args.lean {
        emit_lean(
            lean_root,
            &ordinances,
            &central_laws,
            &ord_refs,
            &ord_faults,
        )?;
    }

    Ok(summary)
}

fn emit_lean(
    root: &Path,
    ordinances: &[ParsedOrdinance],
    central_laws: &[LawData],
    ord_refs: &[Vec<ProvedRef>],
    ord_faults: &[Vec<OrdFault>],
) -> Result<()> {
    let mut files: BTreeMap<String, String> = BTreeMap::new();
    let mut write_mod = |rel: &str, bytes: &[u8]| -> Result<()> {
        atomic_write(&root.join(rel), bytes)?;
        files.insert(rel.to_owned(), sha256(bytes));
        Ok(())
    };
    for (rel, bytes) in KERNEL {
        write_mod(rel, bytes)?;
    }

    // Collect referenced central sections & central laws
    let mut used_central_secs: BTreeMap<String, &Section> = BTreeMap::new();
    let mut used_central_laws: BTreeSet<usize> = BTreeSet::new();
    for refs in ord_refs {
        for r in refs {
            if r.dst_is_central
                && let Some(sec) = central_laws[r.dst_law_idx].section(&r.dst_sec_id)
            {
                used_central_secs.insert(sec.id.clone(), sec);
            }
        }
    }
    for fs in ord_faults {
        for f in fs {
            if f.evidence_dst_is_central {
                if f.evidence_kind == "noArticle" {
                    used_central_laws.insert(f.evidence_dst_law_idx);
                } else if let Some(sec) =
                    central_laws[f.evidence_dst_law_idx].section(&f.evidence_sec_id)
                {
                    used_central_secs.insert(sec.id.clone(), sec);
                }
            }
        }
    }

    // Emit LawKr/Ordinances/CentralRefs.lean
    let mut cref = String::from(
        "import LawKr.Kernel.Basic\n\nnamespace LawKr.Ordinances.CentralRefs\nopen LawKr\nset_option maxRecDepth 100000\nset_option maxHeartbeats 0\n\n",
    );
    for &cidx in &used_central_laws {
        let claw = &central_laws[cidx];
        cref.push_str(&format!(
            "noncomputable def law_{} : Law := {}\n",
            lean_ident(&claw.id),
            law_lean_expr(&claw.id, &claw.sections)
        ));
    }
    for (sid, sec) in &used_central_secs {
        cref.push_str(&format!(
            "noncomputable def sec_{} : Sec := {}\n",
            lean_ident(sid),
            sec_lean_expr(sec)
        ));
    }
    cref.push_str("\nend LawKr.Ordinances.CentralRefs\n");
    write_mod("LawKr/Ordinances/CentralRefs.lean", cref.as_bytes())?;

    // Emit chunked ordinance batches B00..BNN (~80 ordinances per batch)
    let batch_size = 80usize;
    let mut batch_names = Vec::new();
    for (bi, chunk) in ordinances.chunks(batch_size).enumerate() {
        let start_idx = bi * batch_size;
        let mod_name = format!("LawKr.Ordinances.B{bi:02}");
        batch_names.push(mod_name.clone());
        let mut s = format!(
            "import LawKr.Kernel.Basic\nimport LawKr.Kernel.Fault\nimport LawKr.Ordinances.CentralRefs\n\nnamespace {mod_name}\nopen LawKr\nset_option maxRecDepth 100000\nset_option maxHeartbeats 0\n\n"
        );
        let mut all_ref_terms = Vec::new();
        let mut all_fault_terms = Vec::new();
        let mut law_match_checks = Vec::new();

        for (offset, ord) in chunk.iter().enumerate() {
            let oi = start_idx + offset;
            let otag = format!("o{}_{}_{}", ord.lg_code, ord.ordin_id, ord.ef_yd);
            let mut sec_ident_by_id: BTreeMap<&str, String> = BTreeMap::new();
            let mut sec_names = Vec::new();
            for (si, sec) in ord.sections.iter().enumerate() {
                let sname = format!("{otag}_s{si}");
                s.push_str(&format!(
                    "noncomputable def {sname} : Sec := {}\n",
                    sec_lean_expr(sec)
                ));
                sec_ident_by_id.insert(sec.id.as_str(), sname.clone());
                sec_names.push(sname);
            }
            let lname = format!("{otag}_law");
            s.push_str(&format!(
                "noncomputable def {lname} : Law := {}\n",
                law_lean_expr(&ord.doc_id, &ord.sections)
            ));
            law_match_checks.push(format!("{lname}.matches [{}]", sec_names.join(", ")));

            for r in &ord_refs[oi] {
                let Some(src_name) = sec_ident_by_id.get(r.src_sec_id.as_str()) else {
                    continue;
                };
                let dst_name = if r.dst_is_central {
                    format!(
                        "LawKr.Ordinances.CentralRefs.sec_{}",
                        lean_ident(&r.dst_sec_id)
                    )
                } else {
                    let Some(dn) = sec_ident_by_id.get(r.dst_sec_id.as_str()) else {
                        continue;
                    };
                    dn.clone()
                };
                let sidx = r
                    .src_idx
                    .map_or_else(|| "none".to_owned(), |i| format!("some {i}"));
                let didx = r
                    .dst_idx
                    .map_or_else(|| "none".to_owned(), |i| format!("some {i}"));
                all_ref_terms.push(format!(
                    "⟨⟨{src_name}, {}, {sidx}⟩, ⟨{dst_name}, {}, {didx}⟩, .{}⟩",
                    lean_quote(&r.src_path),
                    lean_quote(&r.dst_path),
                    r.kind
                ));
            }

            for f in &ord_faults[oi] {
                let Some(site_sec_name) = sec_ident_by_id.get(f.site_sec_id.as_str()) else {
                    continue;
                };
                let sidx = f
                    .site_idx
                    .map_or_else(|| "none".to_owned(), |i| format!("some {i}"));
                let loc = format!("⟨{site_sec_name}, {}, {sidx}⟩", lean_quote(&f.site_path));
                let ev_expr = match f.evidence_kind {
                    "noArticle" => {
                        let base = if f.evidence_dst_is_central {
                            format!(
                                "LawKr.Ordinances.CentralRefs.law_{}",
                                lean_ident(&central_laws[f.evidence_dst_law_idx].id)
                            )
                        } else {
                            lname.clone()
                        };
                        format!(".noArticle {base} {}", lean_quote(&f.evidence_args[0]))
                    }
                    "missing" | "inactive" => {
                        let dsec = if f.evidence_dst_is_central {
                            format!(
                                "LawKr.Ordinances.CentralRefs.sec_{}",
                                lean_ident(&f.evidence_sec_id)
                            )
                        } else {
                            let Some(dn) = sec_ident_by_id.get(f.evidence_sec_id.as_str()) else {
                                continue;
                            };
                            dn.clone()
                        };
                        format!(
                            ".{} {dsec} {}",
                            f.evidence_kind,
                            lean_quote(&f.evidence_args[0])
                        )
                    }
                    "levelSlip" => {
                        let dsec = if f.evidence_dst_is_central {
                            format!(
                                "LawKr.Ordinances.CentralRefs.sec_{}",
                                lean_ident(&f.evidence_sec_id)
                            )
                        } else {
                            let Some(dn) = sec_ident_by_id.get(f.evidence_sec_id.as_str()) else {
                                continue;
                            };
                            dn.clone()
                        };
                        format!(
                            ".levelSlip {dsec} {} {}",
                            lean_quote(&f.evidence_args[0]),
                            lean_quote(&f.evidence_args[1])
                        )
                    }
                    "oldName" => format!(
                        ".oldName {} {}",
                        lean_quote(&f.evidence_args[0]),
                        lean_quote(&f.evidence_args[1])
                    ),
                    "pastDate" => {
                        format!(".pastDate {} {}", f.evidence_args[0], f.evidence_args[1])
                    }
                    _ => continue,
                };
                let words_short: String = f.words.chars().take(180).collect();
                all_fault_terms.push(format!(
                    "⟨{}, .{}, {loc}, {}, {ev_expr}, \"\"⟩",
                    lean_quote(&f.id),
                    f.kind,
                    lean_quote(&words_short)
                ));
            }
        }

        s.push_str(&format!(
            "\ntheorem batch_laws_match : [{}].all id = true := by decide +kernel\n",
            law_match_checks.join(", ")
        ));
        s.push_str(&format!(
            "noncomputable def batchRefs : List Ref := [\n  {}\n]\ntheorem batch_refs_ok : batchRefs.all Ref.ok = true := by decide +kernel\n",
            all_ref_terms.join(",\n  ")
        ));
        s.push_str(&format!(
            "noncomputable def batchFaults : List Fault := [\n  {}\n]\ntheorem batch_faults_ok : batchFaults.all Fault.ok = true := by decide +kernel\n",
            all_fault_terms.join(",\n  ")
        ));
        s.push_str(&format!("\nend {mod_name}\n"));
        write_mod(&format!("LawKr/Ordinances/B{bi:02}.lean"), s.as_bytes())?;
    }

    let mut all_mod = String::from(
        "import LawKr.Kernel.Basic\nimport LawKr.Kernel.Fault\nimport LawKr.Ordinances.CentralRefs\n",
    );
    for bm in &batch_names {
        all_mod.push_str(&format!("import {bm}\n"));
    }
    write_mod("LawKr/Ordinances/All.lean", all_mod.as_bytes())?;

    let lawkr_root = "import LawKr.Kernel.Basic\nimport LawKr.Kernel.Fault\nimport LawKr.Kernel.Norm\nimport LawKr.Kernel.Examples\nimport LawKr.Ordinances.All\n";
    write_mod("LawKr.lean", lawkr_root.as_bytes())?;

    write_json(
        &root.join("lean_manifest.json"),
        &json!({
            "ordinances": ordinances.len(),
            "batches": batch_names.len(),
            "central_laws_referenced": used_central_laws.len(),
            "central_secs_referenced": used_central_secs.len(),
            "files": files
        }),
    )?;
    Ok(())
}
