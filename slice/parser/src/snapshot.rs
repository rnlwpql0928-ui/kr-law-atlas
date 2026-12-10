use crate::parse::{article_prefix, is_deleted, mok_number, node};
use crate::*;
use serde_json::Value;
use std::collections::BTreeSet;

pub struct SnapshotFile {
    pub file: String,
    pub text: Result<String, String>,
}
pub struct SnapshotInput {
    pub tier: Tier,
    pub law_info: String,
    pub articles: Vec<SnapshotFile>,
    pub folder_effective: Option<String>,
    pub articles_missing: bool,
}
pub(crate) struct SnapshotArticle {
    pub number: ArticleNo,
    pub nodes: Vec<Node>,
    pub selection_text: String,
}
pub(crate) struct ParsedSnapshot {
    pub law: Law,
    pub law_node: Node,
    pub articles: Vec<SnapshotArticle>,
    pub unparsed: Vec<Unparsed>,
    pub article_files: usize,
    pub articles_read: usize,
}

// The server's text payload is itself JSON. Legacy comparison fixtures
// are already decoded, so the caller can opt to accept those separately.
pub(crate) fn envelope(text: &str) -> Result<Value, Error> {
    let outer: Value = serde_json::from_str(text.trim_start_matches('\u{feff}'))?;
    let inner = outer
        .pointer("/result/content/0/text")
        .and_then(Value::as_str)
        .ok_or_else(|| err("missing JSON-RPC result.content[0].text"))?;
    Ok(serde_json::from_str(inner)?)
}
fn required<'a>(v: &'a Value, key: &str) -> Result<&'a str, Error> {
    v.get(key)
        .and_then(Value::as_str)
        .ok_or_else(|| err(format!("missing or invalid {key}")))
}
fn nonempty<'a>(v: &'a Value, key: &str) -> Result<&'a str, Error> {
    let s = required(v, key)?;
    if s.is_empty() {
        return Err(err(format!("empty {key}")));
    }
    Ok(s)
}
fn decimal(s: &str) -> bool {
    !s.is_empty() && s.bytes().all(|b| b.is_ascii_digit())
}
fn snapshot_identity(v: &Value) -> Result<(&str, &str, &str), Error> {
    let current = v
        .get("현행_시행본")
        .ok_or_else(|| err("missing 현행_시행본"))?;
    let law_id = nonempty(v, "법령ID")?;
    let effective = nonempty(current, "ef_yd")?;
    let mst = nonempty(current, "mst")?;
    if !decimal(law_id) || !decimal(mst) || effective.len() != 8 || !decimal(effective) {
        return Err(err("invalid law_id, mst or ef_yd in law_info.json"));
    }
    Ok((law_id, mst, effective))
}

pub fn validate_snapshot_folder(
    law_info: &str,
    law_folder: &str,
    version_folder: &str,
) -> Result<String, Error> {
    let v = envelope(law_info)?;
    let (law_id, mst, effective) = snapshot_identity(&v)?;
    if law_folder != law_id || version_folder != format!("{mst}_{effective}") {
        return Err(err(format!(
            "snapshot folder identity mismatch: {law_folder}/{version_folder}, law_info.json {law_id}/{mst}_{effective}"
        )));
    }
    Ok(effective.to_owned())
}

fn law_info(input: &SnapshotInput) -> Result<Law, Error> {
    let v = envelope(&input.law_info)?;
    let (law_id, mst, effective) = snapshot_identity(&v)?;
    if let Some(folder) = input.folder_effective.as_deref() {
        if folder != effective {
            return Err(err(format!(
                "snapshot folder effective date mismatch: {folder}, law_info.json {effective}"
            )));
        }
    }
    let current = v
        .get("현행_시행본")
        .ok_or_else(|| err("missing 현행_시행본"))?;
    let kind = nonempty(&v, "법종구분")?;
    let tier = match kind {
        "법률" => Tier::Act,
        "대통령령" => Tier::Decree,
        "총리령" | "부령" => Tier::Rule,
        _ if kind.ends_with('령') && kind.ends_with("부령") => Tier::Rule,
        _ => return Err(err(format!("unexpected 법종구분 {kind}"))),
    };
    if tier != input.tier {
        return Err(err(format!(
            "unexpected 법종구분 {kind} for {}",
            input.tier
        )));
    }
    Ok(Law {
        id: format!("KR:{tier}:{law_id}:{effective}"),
        tier,
        name: nonempty(&v, "법령명")?.to_owned(),
        law_id: law_id.to_owned(),
        mst: mst.to_owned(),
        kind_name: kind.to_owned(),
        promulgated: nonempty(current, "공포일자")?.to_owned(),
        promulgation_no: nonempty(current, "공포번호")?.to_owned(),
        effective: effective.to_owned(),
        source_url: required(&v, "출처").unwrap_or_default().to_owned(),
        input_file: "law_info.json".into(),
        input_sha256: sha256(input.law_info.as_bytes()),
    })
}
pub(crate) fn number_from_file(file: &str) -> Result<ArticleNo, Error> {
    let name = file
        .rsplit('/')
        .next()
        .ok_or_else(|| err("missing filename"))?;
    let stem = name
        .strip_suffix(".json")
        .ok_or_else(|| err("expected .json"))?;
    let n: ArticleNo = stem.replace('_', "의").parse()?;
    if n.id_part() != stem {
        return Err(err(format!("noncanonical article filename: {name}")));
    }
    Ok(n)
}
fn article_number(v: &Value) -> Result<ArticleNo, Error> {
    let base = required(v, "조문번호")?;
    let branch = required(v, "가지번호")?;
    let n: ArticleNo = if branch.is_empty() {
        base.parse()?
    } else {
        format!("{base}의{branch}").parse()?
    };
    if !decimal(base) || (!branch.is_empty() && !decimal(branch)) {
        return Err(err("invalid 조문번호 or 가지번호"));
    }
    Ok(n)
}
fn validate_article(
    v: &Value,
    filename: ArticleNo,
    law: &Law,
    folder_effective: Option<&str>,
) -> Result<(), Error> {
    if v.get("결과").and_then(Value::as_str) == Some("없음") {
        return Err(err("article not found (결과: 없음)"));
    }
    let number = article_number(v)?;
    if filename != number {
        return Err(err(format!(
            "/조문번호: filename and article differ: {}",
            number.id_part()
        )));
    }
    let name = required(v, "법령명")?;
    if name != law.name {
        return Err(err(format!(
            "법령명 mismatch: expected {}, got {name}",
            law.name
        )));
    }
    let effective = required(v, "법령_시행일자")?;
    let folder_effective = folder_effective.unwrap_or(&law.effective);
    if effective != folder_effective || effective != law.effective {
        return Err(err(format!(
            "법령_시행일자 mismatch: folder {folder_effective}, law_info {}, got {effective}",
            law.effective
        )));
    }
    let label = required(v, "조문")?;
    if !article_prefix(label).is_some_and(|(n, end)| n == number && label[end..].is_empty()) {
        return Err(err(format!("/조문: article label differs: {label}")));
    }
    required(v, "제목")?;
    required(v, "본문")?;
    if !v.get("항").is_some_and(Value::is_array) {
        return Err(err("missing or invalid 항 array"));
    }
    Ok(())
}
fn article_label(n: ArticleNo) -> String {
    format!(
        "제{}조{}",
        n.base,
        n.branch.map_or(String::new(), |b| format!("의{b}"))
    )
}
fn paragraph_number(s: &str) -> Result<u32, Error> {
    if let Some(n) = s.strip_prefix('<').and_then(|s| s.strip_suffix('>')) {
        if decimal(n) {
            if let Ok(n) = n.parse::<u32>() {
                if n > 0 {
                    return Ok(n);
                }
            }
        }
    }
    let mut chars = s.chars();
    if let Some(c) = chars.next() {
        if chars.next().is_none() && ('①'..='⑳').contains(&c) {
            return Ok(c as u32 - '①' as u32 + 1);
        }
    }
    Err(err(format!("invalid 항번호: {s}")))
}
fn item_number(s: &str) -> Result<ArticleNo, Error> {
    s.strip_suffix('.')
        .ok_or_else(|| err(format!("invalid 호번호: {s}")))?
        .parse()
}
fn subitem_number(s: &str) -> Result<usize, Error> {
    let mut chars = s.chars();
    let n = chars.next().and_then(mok_number);
    if let (Some(n), Some('.'), None) = (n, chars.next(), chars.next()) {
        Ok(n)
    } else {
        Err(err(format!("invalid 목번호: {s}")))
    }
}
pub(crate) fn normalize_text(s: &str) -> String {
    s.split('\n')
        .map(str::trim_end)
        .collect::<Vec<_>>()
        .join("\n")
}
fn snapshot_node(
    id: String,
    kind: NodeKind,
    parent: Option<String>,
    label: String,
    file: &str,
    pointer: &str,
    text: String,
) -> Node {
    let mut n = node(id, kind, parent, label, file, 0);
    n.source.pointer = Some(pointer.to_owned());
    n.chars = text.chars().count();
    n.text_sha256 = sha256(text.as_bytes());
    n.deleted = is_deleted(&text, &n.label);
    n.text = text;
    n
}

struct ArticleParser<'a> {
    file: &'a str,
    issues: Vec<String>,
    nodes: Vec<Node>,
    ids: BTreeSet<String>,
    canonical: Vec<String>,
    text_complete: bool,
}
#[derive(Clone, Copy)]
enum Canonical {
    Ignore,
    Nonempty,
    IncludeEmpty,
}
impl ArticleParser<'_> {
    fn issue(&mut self, pointer: &str, reason: impl std::fmt::Display) {
        self.issues.push(format!("{pointer}: {reason}"));
    }
    fn text(&mut self, v: &Value, key: &str, pointer: &str, canonical: Canonical) -> String {
        match required(v, key) {
            Ok(s) => {
                let s = normalize_text(s);
                if matches!(canonical, Canonical::IncludeEmpty)
                    || (matches!(canonical, Canonical::Nonempty) && !s.is_empty())
                {
                    self.canonical.push(s.clone());
                }
                s
            }
            Err(e) => {
                self.issue(pointer, e);
                if !matches!(canonical, Canonical::Ignore) {
                    self.text_complete = false;
                }
                String::new()
            }
        }
    }
    fn children<'a>(
        &mut self,
        v: &'a Value,
        key: &str,
        pointer: &str,
        required: bool,
    ) -> &'a [Value] {
        match v.get(key) {
            Some(Value::Array(a)) => a,
            None if !required => &[],
            _ => {
                self.issue(pointer, format!("missing or invalid {key} array"));
                self.text_complete = false;
                &[]
            }
        }
    }
    fn add(&mut self, n: Node) -> bool {
        if self.ids.insert(n.id.clone()) {
            self.nodes.push(n);
            true
        } else {
            self.issue(
                n.source.pointer.as_deref().unwrap_or_default(),
                format!("duplicate node {}", n.id),
            );
            false
        }
    }
    fn items(&mut self, rows: &[Value], parent: Option<&str>, prefix: &str) {
        for (i, v) in rows.iter().enumerate() {
            let pointer = format!("{prefix}/{i}");
            let text = self.text(v, "내용", &pointer, Canonical::IncludeEmpty);
            let children = self.children(v, "목", &pointer, false);
            let mut item = None;
            match required(v, "호번호").and_then(|s| item_number(s).map(|n| (s, n))) {
                Ok((label, number)) => {
                    if let Some(parent) = parent {
                        let id = format!("{parent}-{}", number.id_part());
                        if self.add(snapshot_node(
                            id.clone(),
                            NodeKind::Item,
                            Some(parent.to_owned()),
                            label.to_owned(),
                            self.file,
                            &pointer,
                            text,
                        )) {
                            item = Some(id);
                        }
                    }
                }
                Err(e) => self.issue(&pointer, e),
            }
            for (j, v) in children.iter().enumerate() {
                let pointer = format!("{pointer}/목/{j}");
                let text = self.text(v, "내용", &pointer, Canonical::IncludeEmpty);
                match required(v, "목번호").and_then(|s| subitem_number(s).map(|n| (s, n))) {
                    Ok((label, number)) => {
                        if let Some(parent) = &item {
                            self.add(snapshot_node(
                                format!("{parent}-{number}"),
                                NodeKind::Subitem,
                                Some(parent.clone()),
                                label.to_owned(),
                                self.file,
                                &pointer,
                                text,
                            ));
                        }
                    }
                    Err(e) => self.issue(&pointer, e),
                }
            }
        }
    }
    fn article(&mut self, law: &Law, number: ArticleNo, v: &Value) {
        let aid = format!("{}#{}", law.id, number.id_part());
        let label = article_label(number);
        let title = self.text(v, "제목", "/제목", Canonical::Ignore);
        let body = self.text(v, "본문", "/본문", Canonical::Nonempty);
        let rows = self.children(v, "항", "/항", true);
        let head = if title.is_empty() {
            label.clone()
        } else {
            format!("{label}({title})")
        };
        let tail = match body.strip_prefix(&head) {
            Some(s) => s.strip_prefix(' ').unwrap_or(s),
            None => {
                if !body.is_empty() {
                    self.issue("/본문", "body does not start with article heading");
                }
                body.as_str()
            }
        };
        let mut art = snapshot_node(
            aid.clone(),
            NodeKind::Article,
            Some(law.id.clone()),
            label,
            self.file,
            "",
            String::new(),
        );
        art.title = (!title.is_empty()).then_some(title);
        self.add(art);
        let has_numbered = rows.iter().any(|v| {
            v.get("항번호")
                .and_then(Value::as_str)
                .is_some_and(|s| !s.is_empty())
        });
        let has_unnumbered = rows
            .iter()
            .any(|v| v.get("항번호").and_then(Value::as_str) == Some(""));
        if has_numbered && has_unnumbered {
            self.issue("/항", "mixed numbered and unnumbered paragraphs");
        }
        let zero = format!("{aid}-0");
        if !tail.is_empty() || has_unnumbered {
            if has_numbered && !tail.is_empty() {
                self.issue("/본문", "numbered article has body after heading");
            }
            self.add(snapshot_node(
                zero.clone(),
                NodeKind::Paragraph,
                Some(aid.clone()),
                "본문".into(),
                self.file,
                "/본문",
                tail.to_owned(),
            ));
        }
        for (i, v) in rows.iter().enumerate() {
            let pointer = format!("/항/{i}");
            let text = self.text(v, "내용", &pointer, Canonical::Nonempty);
            let items = self.children(v, "호", &pointer, false);
            let mut parent = None;
            match required(v, "항번호") {
                Ok("") => {
                    if !text.is_empty() {
                        // The unnumbered wrapper normally has no text; retain
                        // unexpected text and report the unusual structure.
                        self.issue(&pointer, "unnumbered wrapper has 내용");
                        if let Some(n) = self.nodes.iter_mut().find(|n| n.id == zero) {
                            if !n.text.is_empty() {
                                n.text.push('\n');
                            }
                            n.text.push_str(&text);
                            n.chars = n.text.chars().count();
                            n.text_sha256 = sha256(n.text.as_bytes());
                            n.deleted = is_deleted(&n.text, &n.label);
                        }
                    }
                    parent = Some(zero.clone());
                }
                Ok(label) => match paragraph_number(label) {
                    Ok(n) => {
                        let id = format!("{aid}-{n}");
                        if self.add(snapshot_node(
                            id.clone(),
                            NodeKind::Paragraph,
                            Some(aid.clone()),
                            label.to_owned(),
                            self.file,
                            &pointer,
                            text,
                        )) {
                            parent = Some(id);
                        }
                    }
                    Err(e) => self.issue(&pointer, e),
                },
                Err(e) => self.issue(&pointer, e),
            }
            self.items(items, parent.as_deref(), &format!("{pointer}/호"));
        }
        let deleted = self.nodes.len() == 2 && self.nodes[1].id == zero && self.nodes[1].deleted;
        if let Some(art) = self.nodes.first_mut() {
            art.deleted = deleted;
            if self.text_complete {
                art.block_sha256 = Some(sha256(self.canonical.join("\n").as_bytes()));
            }
        }
    }
}

pub(crate) fn parse_snapshot(input: &SnapshotInput) -> Result<ParsedSnapshot, Error> {
    let law = law_info(input)?;
    let law_node = snapshot_node(
        law.id.clone(),
        NodeKind::Law,
        None,
        law.name.clone(),
        "law_info.json",
        "",
        String::new(),
    );
    let mut parsed = ParsedSnapshot {
        law,
        law_node,
        article_files: input.articles.len(),
        articles_read: 0,
        articles: Vec::new(),
        unparsed: Vec::new(),
    };
    if input.articles_missing {
        parsed.unparsed.push(Unparsed {
            law_id: parsed.law.law_id.clone(),
            file: "articles".into(),
            reason: "articles 폴더 없음".into(),
        });
    }
    let mut seen = BTreeSet::new();
    // Sort by actual numeric article/branch order, including malformed
    // filenames at the end so the diagnostics also remain deterministic.
    let mut files: Vec<_> = input.articles.iter().collect();
    files.sort_by(|a, b| {
        (
            number_from_file(&a.file).ok().is_none(),
            number_from_file(&a.file).ok(),
            &a.file,
        )
            .cmp(&(
                number_from_file(&b.file).ok().is_none(),
                number_from_file(&b.file).ok(),
                &b.file,
            ))
    });
    for file in files {
        let mut p = ArticleParser {
            file: &file.file,
            issues: Vec::new(),
            nodes: Vec::new(),
            ids: BTreeSet::new(),
            canonical: Vec::new(),
            text_complete: true,
        };
        let decoded = (|| -> Result<(ArticleNo, Value), Error> {
            let n = number_from_file(&file.file)?;
            let v = envelope(file.text.as_ref().map_err(|e| err(e.clone()))?)?;
            validate_article(&v, n, &parsed.law, input.folder_effective.as_deref())?;
            Ok((n, v))
        })();
        match decoded {
            Ok((n, v)) if seen.insert(n) => {
                p.article(&parsed.law, n, &v);
                parsed.articles_read += 1;
                parsed.articles.push(SnapshotArticle {
                    number: n,
                    nodes: p.nodes,
                    selection_text: p.canonical.join("\n"),
                });
            }
            Ok((n, _)) => {
                p.issues.push(format!("duplicate article {}", n.id_part()));
            }
            Err(e) => p.issue("", e),
        }
        if !p.issues.is_empty() {
            parsed.unparsed.push(Unparsed {
                law_id: parsed.law.law_id.clone(),
                file: file.file.clone(),
                reason: p.issues.join("; "),
            });
        }
    }
    parsed.articles.sort_by_key(|a| a.number);
    Ok(parsed)
}
