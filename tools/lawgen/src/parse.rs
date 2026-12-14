//! 한 줄 글 = 그 <p>의 태그를 걷고 HTML 엔터티를 풀고, 그림은 [그림:{flSeq}]로
//! 바꾸고, 공백류(ASCII 공백·탭·줄바꿈·U+00A0)의 연속을 공백 하나로 줄이고
//! 앞뒤를 자른 것. 따옴표·가운뎃점·개정 표시 글자는 바꾸지 않는다.
//! 머리 줄에 첫 항이 붙어 있으면(제목 괄호 뒤 첫 글자가 ①… 원문자)
//! 머리 줄은 「제N조(제목)」까지, 나머지는 항 1의 글로 가른다.
//! 항이 없는 조는 머리 줄이 글 전체(「제N조(제목) 글…」).
//! 조문 블록 글 = 머리 줄, 그다음 문서 순서대로 항·호·목·세목 글
//! (빈 항 자리표시 줄은 건너뜀), LF로 잇고 끝 줄바꿈 없음.
//! [본조신설 …]·[제목개정 …]·[종전 …] 같은 대괄호 주석 줄은
//! 블록 글에 넣지 않고 조문 notes에 담는다(MCP 참고자료와 같은 자리).
//! web_block_sha256(조), web_text_sha256(노드 한 줄) =
//! SHA-256 소문자 16진수. MCP 해시와 섞이지 않도록 web_ 이름을 붙인다.
use crate::{Result, digits, kind_code, sha256, write_json, write_jsonl};
use serde_json::{Value, json};
use std::{collections::BTreeMap, fs, path::Path};

#[derive(Debug, Default)]
struct Tag {
    name: String,
    attrs: BTreeMap<String, String>,
    end: bool,
    empty: bool,
}

impl Tag {
    fn attr(&self, key: &str) -> &str {
        self.attrs.get(key).map(String::as_str).unwrap_or("")
    }
    fn class(&self, class: &str) -> bool {
        self.attr("class")
            .split_ascii_whitespace()
            .any(|s| s == class)
    }
}

fn decode(s: &str) -> String {
    html_escape::decode_html_entities(s).into_owned()
}

pub fn normalize(s: &str) -> String {
    s.split(|c: char| c.is_ascii_whitespace() || c == '\u{a0}')
        .filter(|x| !x.is_empty())
        .collect::<Vec<_>>()
        .join(" ")
}

fn tag(raw: &str) -> Tag {
    let raw = raw.trim();
    let end = raw.starts_with('/');
    let raw = raw.trim_start_matches('/').trim_start();
    let name_end = raw
        .find(|c: char| c.is_ascii_whitespace() || c == '/')
        .unwrap_or(raw.len());
    let mut t = Tag {
        name: raw[..name_end].to_ascii_lowercase(),
        end,
        empty: raw.ends_with('/'),
        ..Default::default()
    };
    let mut rest = raw[name_end..].trim_start();
    while !rest.is_empty() && !rest.starts_with('/') {
        let n = rest
            .find(|c: char| c.is_ascii_whitespace() || c == '=' || c == '/')
            .unwrap_or(rest.len());
        if n == 0 {
            break;
        }
        let key = rest[..n].to_ascii_lowercase();
        rest = rest[n..].trim_start();
        let mut val = "";
        if let Some(r) = rest.strip_prefix('=') {
            rest = r.trim_start();
            if rest.starts_with(['"', '\'']) {
                let q = rest.as_bytes()[0] as char;
                rest = &rest[1..];
                let v = rest.find(q).unwrap_or(rest.len());
                val = &rest[..v];
                rest = rest.get(v + 1..).unwrap_or("").trim_start();
            } else {
                let v = rest.find(char::is_whitespace).unwrap_or(rest.len());
                val = &rest[..v];
                rest = rest[v..].trim_start();
            }
        }
        t.attrs.insert(key, decode(val));
    }
    t
}

fn tag_end(s: &str) -> Option<usize> {
    let mut quote = None;
    for (i, c) in s.char_indices() {
        match (quote, c) {
            (Some(q), c) if q == c => quote = None,
            (None, '\'' | '"') => quote = Some(c),
            (None, '>') => return Some(i),
            _ => {}
        }
    }
    None
}

#[derive(Debug, Clone, Default)]
struct Line {
    index: usize,
    class: String,
    text: String,
    label: String,
    jo: String,
    anchor: String,
    data_jo: String,
    links: Vec<Value>,
    images: Vec<String>,
    lawcon: bool,
}

#[derive(Default)]
struct Document {
    id: String,
    name: String,
    mst: String,
    ef: String,
    lines: Vec<Line>,
    diagnostics: Vec<Value>,
}

fn diag(d: &mut Vec<Value>, code: &str, p: usize, detail: &str) {
    d.push(json!({"code":code,"p_index":p,"detail":detail}));
}

fn link(t: &Tag) -> Option<Value> {
    let script = t.attr("onclick");
    let (kind, args) = if let Some(r) = script.split_once("fncLsLawPop(") {
        (
            "law",
            r.1.split(')')
                .next()?
                .split(',')
                .take(2)
                .map(|x| x.trim().trim_matches(['\'', '"']))
                .collect::<Vec<_>>(),
        )
    } else if let Some(r) = script.split_once("fncLsPttnLinkPop(") {
        (
            "delegation",
            r.1.split(')')
                .next()?
                .split(',')
                .take(1)
                .map(|x| x.trim().trim_matches(['\'', '"']))
                .collect(),
        )
    } else if t.class("delegatedOrdin_link") {
        (
            "ordinance_delegation",
            script
                .split_once('(')
                .map(|(_, r)| {
                    r.split(')')
                        .next()
                        .unwrap_or("")
                        .split(',')
                        .map(|x| x.trim().trim_matches(['\'', '"']))
                        .collect()
                })
                .unwrap_or_default(),
        )
    } else if t.class("delegatedAdmRul_link") {
        (
            "administrative_rule_delegation",
            script
                .split_once('(')
                .map(|(_, r)| {
                    r.split(')')
                        .next()
                        .unwrap_or("")
                        .split(',')
                        .map(|x| x.trim().trim_matches(['\'', '"']))
                        .collect()
                })
                .unwrap_or_default(),
        )
    } else {
        return None;
    };
    Some(json!({"kind":kind,"arguments":args,"onclick":script}))
}

fn finish_line(doc: &mut Document, line: Option<Line>) {
    if let Some(mut p) = line {
        p.text = normalize(&p.text);
        p.label = normalize(&p.label);
        if p.lawcon
            || p.class
                .split_ascii_whitespace()
                .any(|c| c == "gtit" || c.starts_with("pty3"))
        {
            doc.lines.push(p);
        }
    }
}

fn scan(html: &str) -> Result<Document> {
    let mut doc = Document::default();
    let mut rest = html;
    let mut current: Option<Line> = None;
    let mut label = false;
    let mut anchor = String::new();
    let mut divs = Vec::new();
    let mut law_depth = 0usize;
    let mut index = 0usize;
    while !rest.is_empty() {
        let i = rest.find('<').unwrap_or(rest.len());
        if let Some(p) = current.as_mut() {
            let txt = decode(&rest[..i]);
            p.text.push_str(&txt);
            if label {
                p.label.push_str(&txt);
            }
        }
        rest = &rest[i..];
        if rest.is_empty() {
            break;
        }
        if let Some(r) = rest.strip_prefix("<!--") {
            rest = r.split_once("-->").ok_or("unclosed HTML comment")?.1;
            continue;
        }
        let Some(end) = tag_end(&rest[1..]) else {
            return Err("unclosed HTML tag".into());
        };
        let t = tag(&rest[1..end + 1]);
        rest = &rest[end + 2..];
        if !t.end && (t.name == "script" || t.name == "style") {
            let closing = format!("</{}", t.name);
            rest = rest
                .get(rest.find(&closing).ok_or("unclosed raw HTML element")?..)
                .ok_or("invalid raw HTML element")?;
            continue;
        }
        match (t.name.as_str(), t.end) {
            ("div", false) if !t.empty => {
                let is_law = t.class("lawcon");
                divs.push(is_law);
                if is_law {
                    law_depth += 1;
                }
            }
            ("div", true) => {
                if divs.pop() == Some(true) {
                    law_depth = law_depth.saturating_sub(1);
                    if current.is_some() {
                        diag(
                            &mut doc.diagnostics,
                            "unclosed_p",
                            index,
                            "lawcon closed before p",
                        );
                        finish_line(&mut doc, current.take());
                    }
                }
            }
            ("p", false) => {
                if current.is_some() {
                    diag(
                        &mut doc.diagnostics,
                        "unclosed_p",
                        index,
                        "new p before prior close",
                    );
                    finish_line(&mut doc, current.take());
                }
                index += 1;
                label = false;
                current = Some(Line {
                    index,
                    class: t.attr("class").to_owned(),
                    anchor: anchor.clone(),
                    data_jo: t.attr("data-joidfull").to_owned(),
                    lawcon: law_depth > 0,
                    ..Default::default()
                });
            }
            ("p", true) => {
                finish_line(&mut doc, current.take());
                label = false;
            }
            ("input", false) => {
                match t.attr("id") {
                    "lsId" => doc.id = t.attr("value").to_owned(),
                    "lsNm" => doc.name = t.attr("value").to_owned(),
                    "lsiSeq" => doc.mst = t.attr("value").to_owned(),
                    "efYd" => doc.ef = t.attr("value").to_owned(),
                    _ => {}
                }
                if t.attr("name") == "joNoList"
                    && let Some(p) = current.as_mut()
                {
                    p.jo = t.attr("value").to_owned();
                }
            }
            ("label", end) => label = !end,
            ("a", false) => {
                if t.attr("name").starts_with('J') {
                    anchor = t.attr("name").to_owned();
                }
                if let Some(p) = current.as_mut()
                    && let Some(l) = link(&t)
                {
                    p.links.push(l);
                }
            }
            ("img", false) => {
                if let Some(p) = current.as_mut() {
                    if let Some((_, tail)) = t.attr("src").split_once("flSeq=") {
                        let id = tail.split(['&', '#']).next().unwrap_or("");
                        if digits(id) {
                            p.text.push_str(&format!("[그림:{id}]"));
                            p.images.push(id.to_owned());
                        } else {
                            diag(
                                &mut doc.diagnostics,
                                "image_missing_flseq",
                                p.index,
                                t.attr("src"),
                            );
                        }
                    } else if p.lawcon {
                        diag(
                            &mut doc.diagnostics,
                            "image_missing_flseq",
                            p.index,
                            t.attr("src"),
                        );
                    }
                }
            }
            _ => {}
        }
    }
    if current.is_some() {
        diag(&mut doc.diagnostics, "unclosed_p", index, "end of HTML");
        finish_line(&mut doc, current.take());
    }
    if law_depth != 0 {
        diag(
            &mut doc.diagnostics,
            "unclosed_lawcon",
            index,
            "end of HTML",
        );
    }
    Ok(doc)
}

fn circled(c: char) -> Option<u32> {
    let n = c as u32;
    match n {
        0x2460..=0x2473 => Some(n - 0x2460 + 1),
        0x3251..=0x325f => Some(n - 0x3251 + 21),
        0x32b1..=0x32bf => Some(n - 0x32b1 + 36),
        _ => None,
    }
}

pub(crate) fn korean_no(s: &str) -> Option<usize> {
    // Korean legal designation sequence: 가..하, 거..허, 고..호, 구..후,
    // 그..흐, 기..히; then double letter sequences.
    let initials = [
        "가", "나", "다", "라", "마", "바", "사", "아", "자", "차", "카", "타", "파", "하",
    ];
    let vowels = ['ㅏ', 'ㅓ', 'ㅗ', 'ㅜ', 'ㅡ', 'ㅣ'];
    let mut value = 0usize;
    for c in s.chars() {
        let n = (c as u32).checked_sub(0xac00)?;
        if n >= 11172 || n % 28 != 0 {
            return None;
        }
        let initial = n / 588;
        let vowel = n % 588 / 28;
        let idx = initials
            .iter()
            .position(|v| (v.chars().next().unwrap_or(' ') as u32 - 0xac00) / 588 == initial)?;
        let v = char::from_u32(0x314f + vowel)?;
        let group = vowels.iter().position(|x| *x == v)?;
        value = value.checked_mul(84)?.checked_add(group * 14 + idx + 1)?;
    }
    (value != 0).then_some(value)
}

fn number(s: &str) -> Option<String> {
    let (n, branch) = s.split_once('의').map_or((s, None), |(n, b)| (n, Some(b)));
    if !digits(n) || branch.is_some_and(|b| !digits(b)) {
        return None;
    }
    let n = n.parse::<u64>().ok()?;
    if n == 0 {
        return None;
    }
    if let Some(b) = branch {
        let b = b.parse::<u64>().ok()?;
        (b != 0).then(|| format!("{n}_{b}"))
    } else {
        Some(n.to_string())
    }
}

fn designation(text: &str) -> Option<(usize, String, String)> {
    // Indentation may contain U+3000; preserve it in canonical text/hash.
    let text = text.trim_start();
    let first = text.chars().next()?;
    if let Some(n) = circled(first) {
        return Some((1, n.to_string(), first.to_string()));
    }
    let end = text.find(['.', ')'])?;
    let part = &text[..end];
    let delimiter = text.as_bytes()[end] as char;
    let mut mark_end = end + 1;
    let (depth, mut n) = if let Some(n) = number(part) {
        (if delimiter == '.' { 2 } else { 4 }, n)
    } else {
        (
            if delimiter == '.' { 3 } else { 5 },
            korean_no(part)?.to_string(),
        )
    };
    if delimiter == ')'
        && let Some(after_ui) = text[mark_end..].strip_prefix('의')
    {
        let dlen = after_ui.bytes().take_while(u8::is_ascii_digit).count();
        if dlen > 0
            && let Ok(branch) = after_ui[..dlen].parse::<u64>()
            && branch != 0
        {
            n = format!("{n}_{branch}");
            mark_end += '의'.len_utf8() + dlen;
        }
    }
    Some((depth, n, text[..mark_end].to_owned()))
}

fn article_stem(line: &Line) -> Result<(String, String, String, String)> {
    let lead = line
        .label
        .strip_prefix('제')
        .or_else(|| line.text.strip_prefix('제'))
        .ok_or("missing article heading")?;
    let (num, rest) = lead.split_once('조').ok_or("missing article number")?;
    let mut article = number(num).ok_or("invalid article number")?;
    let mut label = format!("제{num}조");
    if let Some(r) = rest.strip_prefix('의') {
        let end = r.find(|c: char| !c.is_ascii_digit()).unwrap_or(r.len());
        let b = &r[..end];
        article = number(&format!("{num}의{b}")).ok_or("invalid branch number")?;
        label.push_str(&format!("의{b}"));
    }
    let label_text = if line.label.is_empty() {
        &line.text
    } else {
        &line.label
    };
    let tail = label_text
        .strip_prefix(&label)
        .ok_or("heading mismatch")?
        .trim_start();
    let mut title = String::new();
    let mut head_len = label.len();
    if let Some((open, close)) = tail
        .starts_with('(')
        .then_some(('(', ')'))
        .or_else(|| tail.starts_with('[').then_some(('[', ']')))
    {
        let mut depth = 0i32;
        for (i, c) in tail.char_indices() {
            if c == open {
                depth += 1;
            }
            if c == close {
                depth -= 1;
                if depth == 0 {
                    title = tail[1..i].to_owned();
                    head_len = label_text.len() - tail.len() + i + 1;
                    break;
                }
            }
        }
    }
    Ok((article, label, title, label_text[..head_len].to_owned()))
}

fn deleted(text: &str) -> bool {
    let text = text.trim_start();
    text.strip_prefix("삭제").is_some_and(|tail| {
        tail.is_empty()
            || tail.starts_with(char::is_whitespace)
            || tail.starts_with(['<', '[', '('])
    })
}

fn deletion_range(stem: &str, suffix: &str) -> Option<(u32, u32)> {
    let start = stem.parse::<u32>().ok()?;
    let tail = suffix.trim_start();
    let tail = tail
        .strip_prefix("내지")
        .or_else(|| tail.strip_prefix("부터"))?
        .trim_start();
    let tail = tail.strip_prefix('제')?;
    let (end, body) = tail.split_once('조')?;
    let end = end.parse::<u32>().ok()?;
    let body = body.trim_start();
    let body = body.strip_prefix("까지").unwrap_or(body).trim_start();
    (end >= start && end - start <= 100_000 && deleted(body)).then_some((start, end))
}

fn node(
    id: &str,
    kind: &str,
    parent: Option<&str>,
    label: &str,
    text: &str,
    line: &Line,
    file: &str,
) -> Value {
    let visible = text.trim_start();
    let body = designation(visible)
        .and_then(|(_, _, mark)| visible.strip_prefix(&mark))
        .unwrap_or(visible);
    json!({"id":id,"kind":kind,"parent":parent,"label":label,"text":text,
        "web_text_sha256":sha256(text.as_bytes()),"chars":text.chars().count(),
        "deleted":deleted(body),
        "web_links":line.links,"images":line.images,
        "source":{"file":file,"p_index":line.index}})
}

#[derive(Debug)]
pub struct Parsed {
    pub nodes: Vec<Value>,
    pub blocks: BTreeMap<String, String>,
    pub addenda: Vec<Value>,
    pub headings: Vec<Value>,
    pub diagnostics: Vec<Value>,
    pub meta: Value,
}

impl Parsed {
    pub fn write(&self, out: &Path) -> Result<()> {
        write_jsonl(&out.join("nodes.jsonl"), &self.nodes)?;
        write_jsonl(&out.join("addenda.jsonl"), &self.addenda)?;
        write_jsonl(&out.join("headings.jsonl"), &self.headings)?;
        write_jsonl(&out.join("diagnostics.jsonl"), &self.diagnostics)?;
        write_json(&out.join("meta.json"), &self.meta)
    }
}

struct Article {
    id: String,
    index: usize,
    lines: Vec<String>,
    notes: Vec<String>,
    parents: [Option<String>; 5],
}

struct Build {
    rows: Vec<Value>,
    ids: BTreeMap<String, usize>,
    blocks: BTreeMap<String, String>,
    diagnostics: Vec<Value>,
}

impl Build {
    fn unique(&mut self, base: &str, p: usize) -> String {
        let n = self.ids.entry(base.to_owned()).or_default();
        *n += 1;
        if *n == 1 {
            base.to_owned()
        } else {
            diag(&mut self.diagnostics, "duplicate_designation", p, base);
            format!("{base}~{n}")
        }
    }
    fn close(&mut self, article: Option<Article>) {
        if let Some(a) = article {
            let moved = a.lines.len() == 1
                && self.rows[a.index]["text"] == self.rows[a.index]["label"]
                && a.notes
                    .iter()
                    .any(|n| n.starts_with("[종전 제") && n.contains("이동"));
            self.rows[a.index]["status"] = json!(if moved {
                "moved"
            } else if self.rows[a.index]["deleted"] == true {
                "deleted"
            } else {
                "inForce"
            });
            if moved {
                self.rows.retain(|n| {
                    !(n["parent"] == a.id.as_str() && n["kind"] == "paragraph" && n["text"] == "")
                });
            }
            let block = a.lines.join("\n");
            self.rows[a.index]["web_block_sha256"] = json!(sha256(block.as_bytes()));
            self.rows[a.index]["notes"] = json!(a.notes);
            self.blocks.insert(a.id, block);
        }
    }
    fn child(
        &mut self,
        a: &mut Article,
        marker: (usize, &str, &str),
        text: &str,
        line: &Line,
        file: &str,
    ) {
        let (depth, n, label) = marker;
        let parent = if depth == 1 {
            a.id.clone()
        } else if let Some(parent) = &a.parents[depth - 2] {
            parent.clone()
        } else {
            diag(&mut self.diagnostics, "missing_parent", line.index, text);
            a.parents[..depth - 1]
                .iter()
                .rev()
                .find_map(Clone::clone)
                .unwrap_or_else(|| a.id.clone())
        };
        let id = self.unique(&format!("{parent}-{n}"), line.index);
        let kind = ["paragraph", "item", "subitem", "subsubitem", "subsubitem"][depth - 1];
        self.rows
            .push(node(&id, kind, Some(&parent), label, text, line, file));
        a.parents[depth - 1] = Some(id);
        for p in &mut a.parents[depth..] {
            *p = None;
        }
    }
}

fn class_depth(class: &str) -> Option<usize> {
    match class {
        "pty1_de2_1" => Some(1),
        "pty1_de2h" => Some(2),
        "pty1_de3" => Some(3),
        "pty1_de4_1" => Some(4),
        _ => None,
    }
}

pub fn parse_file(html: &Path, kind: &str, mst: &str, ef: &str) -> Result<Parsed> {
    let text = fs::read_to_string(html)?;
    let file = html
        .file_name()
        .ok_or("missing filename")?
        .to_string_lossy();
    parse_html(&text, kind, mst, ef, &file)
}

pub fn validate_web(html: &str, mst: &str, ef: &str) -> Result<()> {
    let doc = scan(html)?;
    if !digits(&doc.id)
        || (!doc.mst.is_empty() && doc.mst != mst)
        || (!doc.ef.is_empty() && doc.ef != ef)
    {
        return Err("missing law identity or wrong law version".into());
    }
    // 조문이 없는 법령(예: 「포획심판소및고등포획심판소개설에관한건」, 글이 `pgroup` 한 문단뿐)도 법령 화면이다.
    // 법령 화면인지는 위 신원(lsId·MST·시행일) 확인이 정하고, 조문이 없다는 것은 파서 진단으로 남긴다
    // (2026-12-11 오케: 처음 수집에서 이런 법령 7개가 invalid로 빠졌다).
    Ok(())
}

pub fn parse_html(html: &str, kind: &str, mst: &str, ef: &str, file: &str) -> Result<Parsed> {
    let doc = scan(html)?;
    if !digits(&doc.id) || !digits(mst) || ef.len() != 8 || !digits(ef) {
        return Err("missing/invalid law ID, MST or effective date".into());
    }
    if (!doc.mst.is_empty() && doc.mst != mst) || (!doc.ef.is_empty() && doc.ef != ef) {
        return Err("HTML version does not match requested MST/effective date".into());
    }
    let law = format!("KR:{}:{}:{ef}", kind_code(kind)?, doc.id);
    let mut b = Build {
        rows: vec![node(
            &law,
            "law",
            None,
            &doc.name,
            "",
            &Line::default(),
            file,
        )],
        ids: BTreeMap::new(),
        blocks: BTreeMap::new(),
        diagnostics: doc.diagnostics,
    };
    let mut article: Option<Article> = None;
    let mut headings = Vec::new();
    let mut addenda = Vec::new();
    for p in doc.lines {
        if p.class == "gtit" {
            headings.push(json!({"text":p.text,"data_joidfull":p.data_jo,"source":{"file":file,"p_index":p.index}}));
            continue;
        }
        if p.class.starts_with("pty3") {
            b.close(article.take());
            addenda.push(json!({"text":p.text,"class":p.class,"web_links":p.links,"images":p.images,"source":{"file":file,"p_index":p.index}}));
            continue;
        }
        if !p.lawcon || p.text.is_empty() {
            continue;
        }
        if p.class == "pty1_p4" || !p.jo.is_empty() {
            b.close(article.take());
            let (stem, label, title, head_label) = article_stem(&p)?;
            let expected = stem.replace('_', ":");
            let expected = if expected.contains(':') {
                expected
            } else {
                format!("{expected}:0")
            };
            if (!p.anchor.is_empty() && p.anchor != format!("J{expected}"))
                || (!p.jo.is_empty() && !p.jo.starts_with(&format!("{expected}:")))
            {
                diag(
                    &mut b.diagnostics,
                    "article_designation_mismatch",
                    p.index,
                    &p.text,
                );
            }
            let suffix = p
                .text
                .strip_prefix(&head_label)
                .ok_or_else(|| format!("heading prefix mismatch at p {}", p.index))?
                .trim_start();
            if let Some((first, last)) = deletion_range(&stem, suffix) {
                diag(
                    &mut b.diagnostics,
                    "deleted_article_range",
                    p.index,
                    &p.text,
                );
                for k in first..=last {
                    let id = b.unique(&format!("{law}#{k}"), p.index);
                    let mut n = node(
                        &id,
                        "article",
                        Some(&law),
                        &format!("제{k}조"),
                        &p.text,
                        &p,
                        file,
                    );
                    n["title"] = json!("");
                    n["deleted"] = json!(true);
                    n["status"] = json!("deleted");
                    n["web_block_sha256"] = json!(sha256(p.text.as_bytes()));
                    n["notes"] = json!([]);
                    n["range_source"] = json!(format!("{first}-{last}"));
                    b.rows.push(n);
                    b.blocks.insert(id, p.text.clone());
                }
                continue;
            }
            let leading = designation(suffix).filter(|(depth, _, _)| *depth == 1);
            let head = if leading.is_some() {
                head_label.as_str()
            } else {
                p.text.as_str()
            };
            let id = b.unique(&format!("{law}#{stem}"), p.index);
            let mut head_line = p.clone();
            if leading.is_some() {
                head_line.links.clear();
                head_line.images.clear();
            }
            let mut n = node(&id, "article", Some(&law), &label, head, &head_line, file);
            n["title"] = json!(title);
            n["deleted"] = json!(deleted(suffix));
            let index = b.rows.len();
            b.rows.push(n);
            let mut a = Article {
                id,
                index,
                lines: vec![head.to_owned()],
                notes: vec![],
                parents: Default::default(),
            };
            if let Some((_, num, mark)) = leading {
                a.lines.push(suffix.to_owned());
                b.child(&mut a, (1, &num, &mark), suffix, &p, file);
            } else {
                b.child(&mut a, (1, "0", "본문"), suffix, &p, file);
            }
            article = Some(a);
            continue;
        }
        let Some(a) = article.as_mut() else {
            diag(&mut b.diagnostics, "orphan_line", p.index, &p.text);
            continue;
        };
        if p.class == "pty1_de2"
            && p.text.starts_with('[')
            && p.text.ends_with(']')
            && !p.text.starts_with("[그림:")
        {
            a.notes.push(p.text);
            continue;
        }
        a.lines.push(p.text.clone());
        if let Some((depth, num, mark)) = designation(&p.text) {
            if class_depth(&p.class) != Some(depth)
                && !(depth == 5 && class_depth(&p.class) == Some(4))
            {
                diag(
                    &mut b.diagnostics,
                    "class_designation_mismatch",
                    p.index,
                    &format!("{}: {}", p.class, p.text),
                );
            }
            b.child(a, (depth, &num, &mark), &p.text, &p, file);
        } else {
            diag(
                &mut b.diagnostics,
                "unrecognized_designation",
                p.index,
                &p.text,
            );
        }
    }
    b.close(article);
    b.rows
        .sort_by(|a, b| a["id"].as_str().cmp(&b["id"].as_str()));
    let meta = json!({"law_id":doc.id,"law_name":doc.name,"kind":kind,"mst":mst,"ef_yd":ef,"id":law,
        "articles":b.blocks.len(),"nodes":b.rows.len(),"diagnostics":b.diagnostics.len(),
        "headings":headings.len(),"addenda":addenda.len()});
    Ok(Parsed {
        nodes: b.rows,
        blocks: b.blocks,
        addenda,
        headings,
        diagnostics: b.diagnostics,
        meta,
    })
}
