use crate::parse::{article_prefix, mok_number, MOK};
use crate::*;
use std::collections::{BTreeMap, BTreeSet};

#[derive(Debug, Clone, PartialEq, Eq)]
struct Location {
    law: String,
    external: bool,
    article: Option<ArticleNo>,
    paragraph: Option<u32>,
    item: Option<ArticleNo>,
    subitem: Option<usize>,
}
impl Location {
    fn law(law: String, external: bool) -> Self {
        Self {
            law,
            external,
            article: None,
            paragraph: None,
            item: None,
            subitem: None,
        }
    }
    fn from_id(id: &str) -> Result<Self, Error> {
        let (law, tail) = id
            .split_once('#')
            .ok_or_else(|| err(format!("missing article in {id}")))?;
        let mut loc = Self::law(law.to_owned(), false);
        let mut parts = tail.split('-');
        let article = parts
            .next()
            .ok_or_else(|| err(format!("missing article in {id}")))?;
        loc.article = Some(article.replace('_', "의").parse()?);
        if let Some(p) = parts.next() {
            loc.paragraph = Some(
                p.parse()
                    .map_err(|_| err(format!("invalid paragraph in {id}")))?,
            );
        }
        if let Some(i) = parts.next() {
            loc.item = Some(i.replace('_', "의").parse()?);
        }
        if let Some(m) = parts.next() {
            loc.subitem = Some(
                m.parse()
                    .map_err(|_| err(format!("invalid subitem in {id}")))?,
            );
        }
        if parts.next().is_some() {
            return Err(err(format!("invalid node id {id}")));
        }
        Ok(loc)
    }
    fn article_id(&self) -> Option<String> {
        self.article
            .map(|a| format!("{}#{}", self.law, a.id_part()))
    }
    fn id(&self) -> String {
        let Some(mut id) = self.article_id() else {
            return self.law.clone();
        };
        if let Some(p) = self.paragraph {
            id.push_str(&format!("-{p}"));
        } else if self.item.is_some() {
            id.push_str("-0");
        }
        if let Some(i) = self.item {
            id.push_str(&format!("-{}", i.id_part()));
        }
        if let Some(m) = self.subitem {
            id.push_str(&format!("-{m}"));
        }
        id
    }
    fn level(&self) -> u8 {
        if self.subitem.is_some() {
            4
        } else if self.item.is_some() {
            3
        } else if self.paragraph.is_some() {
            2
        } else if self.article.is_some() {
            1
        } else {
            0
        }
    }
    fn at_level(&self, level: u8) -> Self {
        let mut loc = self.clone();
        if level < 4 {
            loc.subitem = None;
        }
        if level < 3 {
            loc.item = None;
        }
        if level < 2 {
            loc.paragraph = None;
        }
        if level < 1 {
            loc.article = None;
        }
        loc
    }
    fn sibling_parent(&self) -> String {
        let level = self.level();
        let mut parent = self.at_level(level.saturating_sub(1));
        if level == 3 && parent.paragraph.is_none() {
            parent.paragraph = Some(0);
        }
        parent.id()
    }
    fn number(&self) -> Option<ArticleNo> {
        match self.level() {
            1 => self.article,
            2 => Some(ArticleNo {
                base: self.paragraph?,
                branch: None,
            }),
            3 => self.item,
            4 => Some(ArticleNo {
                base: u32::try_from(self.subitem?).ok()?,
                branch: None,
            }),
            _ => None,
        }
    }
    fn label(&self, current: &Self, act: &str) -> String {
        let mut label = if self.external {
            format!("「{}」 ", self.law.trim_start_matches("KR:?:"))
        } else if self.law == act && self.law != current.law {
            "법 ".into()
        } else {
            String::new()
        };
        if let Some(a) = self.article {
            label.push_str(&format!("제{}조", a.base));
            if let Some(b) = a.branch {
                label.push_str(&format!("의{b}"));
            }
        }
        if let Some(p) = self.paragraph.filter(|p| *p != 0) {
            label.push_str(&format!("제{p}항"));
        }
        if let Some(i) = self.item {
            label.push_str(&format!("제{}호", i.base));
            if let Some(b) = i.branch {
                label.push_str(&format!("의{b}"));
            }
        }
        if let Some(m) = self
            .subitem
            .and_then(|m| m.checked_sub(1))
            .and_then(|m| MOK.chars().nth(m))
        {
            label.push(m);
            label.push('목');
        }
        label
    }
}

fn num_prefix(s: &str, unit: char) -> Option<(ArticleNo, usize)> {
    let rest = s.strip_prefix('제')?;
    let n = rest.bytes().take_while(u8::is_ascii_digit).count();
    let tail = rest.get(n..)?.strip_prefix(unit)?;
    let mut end = s.len() - tail.len();
    let mut number = rest.get(..n)?.to_owned();
    if unit != '항' {
        if let Some(b) = tail.strip_prefix('의') {
            let m = b.bytes().take_while(u8::is_ascii_digit).count();
            if m > 0 {
                number.push('의');
                number.push_str(b.get(..m)?);
                end += '의'.len_utf8() + m;
            }
        }
    }
    Some((number.parse().ok()?, end))
}
fn mok_prefix(s: &str) -> Option<(usize, usize)> {
    let c = s.chars().next()?;
    let tail = s.get(c.len_utf8()..)?.strip_prefix('목')?;
    Some((mok_number(c)?, s.len() - tail.len()))
}
fn trim_space(s: &str) -> usize {
    s.len() - s.trim_start_matches([' ', '\t']).len()
}
fn range_space(s: &str) -> usize {
    s.len() - s.trim_start_matches(char::is_whitespace).len()
}
fn next_part(s: &str, end: usize, unit: char) -> Option<(ArticleNo, usize)> {
    let start = end + trim_space(s.get(end..)?);
    let (part, len) = num_prefix(s.get(start..)?, unit)?;
    Some((part, start + len))
}

fn parse_location(s: &str, base: &Location) -> Option<(Location, usize)> {
    let (mut loc, mut end) = if let Some((a, len)) = article_prefix(s) {
        let mut loc = base.at_level(0);
        loc.article = Some(a);
        (loc, len)
    } else if let Some((p, len)) = num_prefix(s, '항') {
        let mut loc = base.at_level(1);
        loc.article?;
        loc.paragraph = Some(p.base);
        (loc, len)
    } else if let Some((i, len)) = num_prefix(s, '호') {
        let mut loc = base.at_level(2);
        loc.article?;
        loc.item = Some(i);
        (loc, len)
    } else if let Some((m, len)) = mok_prefix(s) {
        let mut loc = base.at_level(3);
        loc.item?;
        loc.subitem = Some(m);
        (loc, len)
    } else {
        return None;
    };
    if loc.level() == 1 {
        if let Some((p, len)) = next_part(s, end, '항') {
            loc.paragraph = Some(p.base);
            end = len;
        }
    }
    if loc.level() < 3 {
        if let Some((i, len)) = next_part(s, end, '호') {
            loc.item = Some(i);
            end = len;
        }
    }
    if loc.level() == 3 {
        let start = end + trim_space(s.get(end..)?);
        if let Some((m, len)) = mok_prefix(s.get(start..)?) {
            loc.subitem = Some(m);
            end = start + len;
        }
    }
    Some((loc, end))
}

#[derive(Debug)]
enum Parsed {
    Ref(Location, usize),
    Unresolved(usize),
}
fn without_context(s: &str) -> usize {
    // Preserve an immediately following explicit citation as part of the unresolved mention.
    let space = trim_space(s);
    let dummy = Location {
        law: String::new(),
        external: false,
        article: Some(ArticleNo {
            base: 1,
            branch: None,
        }),
        paragraph: Some(1),
        item: Some(ArticleNo {
            base: 1,
            branch: None,
        }),
        subitem: None,
    };
    parse_location(&s[space..], &dummy).map_or(0, |(_, n)| space + n)
}

fn parse_ref(
    s: &str,
    current: &Location,
    base: &Location,
    previous: Option<&Location>,
    act: &str,
    laws: &[Law],
) -> Option<Parsed> {
    if let Some(rest) = s.strip_prefix('「') {
        let (name, tail) = rest.split_once('」')?;
        let offset = s.len() - tail.len();
        let start = offset + trim_space(tail);
        let law = laws.iter().find(|law| law.name == name).map_or_else(
            || Location::law(format!("KR:?:{name}"), true),
            |law| Location::law(law.id.clone(), false),
        );
        return parse_location(&s[start..], &law).map(|(loc, len)| Parsed::Ref(loc, start + len));
    }
    if let Some(tail) = s.strip_prefix("법 ") {
        let offset = s.len() - tail.len();
        let loc = Location::law(act.to_owned(), false);
        return parse_location(tail, &loc).map(|(v, n)| Parsed::Ref(v, offset + n));
    }
    for prefix in ["이 영 ", "이 규칙 ", "이 법 "] {
        if let Some(tail) = s.strip_prefix(prefix) {
            return parse_location(tail, &current.at_level(0))
                .map(|(v, n)| Parsed::Ref(v, prefix.len() + n));
        }
    }
    for (prefix, level, prior) in [
        ("같은 법", 0, true),
        ("같은 조", 1, true),
        ("같은 항", 2, true),
        ("같은 호", 3, true),
        ("이 조", 1, false),
        ("이 항", 2, false),
        ("이 호", 3, false),
        ("이 장", 5, false),
    ] {
        if let Some(tail) = s.strip_prefix(prefix) {
            if level != 5 && !relative_boundary(tail) {
                continue;
            }
            let next = prefix.len() + trim_space(tail);
            if level == 5 {
                return Some(Parsed::Unresolved(prefix.len() + without_context(tail)));
            }
            let context = if prior { previous } else { Some(current) };
            let Some(context) = context.filter(|l| l.level() >= level) else {
                return Some(Parsed::Unresolved(prefix.len() + without_context(tail)));
            };
            let loc = context.at_level(level);
            return Some(match parse_location(&s[next..], &loc) {
                Some((v, n)) => Parsed::Ref(v, next + n),
                None => Parsed::Ref(loc, prefix.len()),
            });
        }
    }
    parse_location(s, base).map(|(v, n)| Parsed::Ref(v, n))
}

fn word_boundary(s: &str) -> bool {
    s.chars().next().is_none_or(|c| !c.is_alphanumeric())
}
fn relative_boundary(s: &str) -> bool {
    word_boundary(s)
        || without_context(s) > 0
        || suffix(s) > 0
        || [
            "에",
            "에서",
            "에서의",
            "에서는",
            "에게",
            "에도",
            "에만",
            "의",
            "을",
            "를",
            "은",
            "는",
            "이",
            "가",
            "과",
            "와",
            "도",
            "만",
            "로",
            "으로",
            "으로부터",
            "부터",
            "까지",
            "까지는",
            "보다",
            "이나",
            "나",
            "와는",
        ]
        .iter()
        .any(|p| s.strip_prefix(*p).is_some_and(word_boundary))
}
fn embedded_prefix(s: &str, pos: usize) -> bool {
    let tail = &s[pos..];
    (tail.starts_with("법 ") || tail.starts_with("같은 ") || tail.starts_with("이 "))
        && s[..pos]
            .chars()
            .next_back()
            .is_some_and(char::is_alphanumeric)
}

fn suffix(s: &str) -> usize {
    let mut end = 0;
    loop {
        let start = end + trim_space(&s[end..]);
        let rest = &s[start..];
        let matched = ["각 호 외의 부분", "전단", "후단", "본문", "단서"]
            .iter()
            .find(|x| rest.starts_with(**x));
        if let Some(word) = matched {
            end = start + word.len();
        } else {
            return end;
        }
    }
}

// Law IDs index articles; subordinate parent IDs index their immediate children.
pub(crate) type ArticleCatalog = BTreeMap<String, Vec<ArticleNo>>;
fn expand(start: &Location, end: &Location, catalog: &ArticleCatalog) -> Option<Vec<Location>> {
    let level = start.level();
    let parent = start.sibling_parent();
    if level == 0
        || level != end.level()
        || parent != end.sibling_parent()
        || start.external != end.external
    {
        return None;
    }
    let (a, b) = (start.number()?, end.number()?);
    if a > b {
        return None;
    }
    let mut numbers = catalog.get(&parent).map_or_else(Vec::new, |siblings| {
        let first = siblings.partition_point(|n| *n < a);
        let last = siblings.partition_point(|n| *n <= b);
        siblings[first..last].to_vec()
    });
    // Preserve explicit endpoints even when unavailable; never invent interior nodes.
    if numbers.first() != Some(&a) {
        numbers.insert(0, a);
    }
    if numbers.last() != Some(&b) {
        numbers.push(b);
    }
    Some(
        numbers
            .into_iter()
            .map(|n| {
                let mut loc = start.clone();
                match level {
                    1 => loc.article = Some(n),
                    2 => loc.paragraph = Some(n.base),
                    3 => loc.item = Some(n),
                    4 => loc.subitem = Some(n.base as usize),
                    _ => {}
                }
                loc
            })
            .collect(),
    )
}
fn connector(s: &str) -> bool {
    matches!(s.trim(), "및" | "또는" | "," | "ㆍ" | "·")
}

// Selection and edge resolution use the same citation grammar and article inventory.
pub(crate) fn mentions_focus(
    s: &str,
    law: &Law,
    act: &Law,
    focus: ArticleNo,
    catalog: &ArticleCatalog,
    sparse: bool,
) -> bool {
    if !s.contains("법 ") && !s.contains('「') {
        return false;
    }
    let current = Location::law(law.id.clone(), false);
    let laws = std::slice::from_ref(act);
    let matches = |loc: &Location| loc.law == act.id && loc.article == Some(focus);
    let mut previous = None;
    let mut pos = 0;
    let mut prev_end = 0;
    while pos < s.len() {
        let base = previous
            .as_ref()
            .filter(|_| connector(&s[prev_end..pos]))
            .map_or(&current, |v| v);
        match (!embedded_prefix(s, pos))
            .then(|| parse_ref(&s[pos..], &current, base, previous.as_ref(), &act.id, laws))
            .flatten()
        {
            Some(Parsed::Ref(loc, n)) => {
                let end = pos + n + suffix(&s[pos + n..]);
                let rstart = end + range_space(&s[end..]);
                if let Some(after) = s[rstart..].strip_prefix("부터") {
                    let next = s.len() - after.len() + range_space(after);
                    pos = next;
                    previous = None;
                    if let Some(Parsed::Ref(last, m)) =
                        parse_ref(&s[next..], &current, &loc, Some(&loc), &act.id, laws)
                    {
                        let rend = next + m + suffix(&s[next + m..]);
                        pos = rend;
                        let until = rend + range_space(&s[rend..]);
                        if s[until..].starts_with("까지") {
                            pos = until + "까지".len();
                            pos += suffix(&s[pos..]);
                            if let Some(locs) = expand(&loc, &last, catalog) {
                                if locs.iter().any(matches) {
                                    return true;
                                }
                                previous = Some(last);
                            } else if sparse
                                && loc.law == act.id
                                && last.law == act.id
                                && loc.level() == 1
                                && last.level() == 1
                                && loc.article.is_some_and(|a| a <= focus)
                                && last.article.is_some_and(|b| focus <= b)
                            {
                                // A sparse snapshot may omit the range endpoints.
                                // Selection needs only the stated interval, not invented nodes.
                                return true;
                            }
                        }
                    }
                } else {
                    if matches(&loc) {
                        return true;
                    }
                    previous = Some(loc);
                    pos = end;
                }
                prev_end = pos;
            }
            Some(Parsed::Unresolved(n)) => {
                pos += n + suffix(&s[pos + n..]);
                previous = None;
                prev_end = pos;
            }
            None => {
                if let Some(c) = s[pos..].chars().next() {
                    pos += c.len_utf8();
                } else {
                    break;
                }
            }
        }
    }
    false
}

#[derive(Debug, PartialEq, Eq)]
enum DelegationTail<'a> {
    Matched(usize),
    PhraseNotFound { phrase: &'a str, offset: usize },
}
const AUTHORITY_PHRASES: [&str; 2] = ["대통령령으로 정하는 ", "총리령으로 정하는 "];
fn quoted_delegation<'a>(
    s: &'a str,
    start: usize,
    targets: &[&str],
    require_definition: bool,
) -> Option<DelegationTail<'a>> {
    let quoted = &s[start..];
    for (left, right) in [('"', '"'), ('“', '”')] {
        if let Some(body) = quoted.strip_prefix(left) {
            if let Some((phrase, after)) = body.split_once(right) {
                if AUTHORITY_PHRASES.iter().any(|p| phrase.contains(*p)) {
                    let ending = ["이란", "란"].iter().find(|word| after.starts_with(**word));
                    if require_definition && ending.is_none() {
                        return None;
                    }
                    let len = ending.map_or(0, |word| word.len());
                    return Some(if targets.iter().any(|text| text.contains(phrase)) {
                        DelegationTail::Matched(s.len() - after.len() + len)
                    } else {
                        DelegationTail::PhraseNotFound {
                            phrase,
                            offset: start + left.len_utf8(),
                        }
                    });
                }
            }
        }
    }
    None
}
fn sentence(s: &str) -> &str {
    s.split(['\n', '.', '。', ';'])
        .next()
        .map_or(s, |part| part)
}
fn delegation_tail<'a>(s: &'a str, targets: &[&str]) -> Option<DelegationTail<'a>> {
    let start = trim_space(s);
    let tail = &s[start..];
    if let Some(rest) = tail.strip_prefix("에서") {
        let offset = s.len() - rest.len();
        let qstart = offset + trim_space(rest);
        if let Some(result) = quoted_delegation(s, qstart, targets, true) {
            return Some(result);
        }
    }
    if let Some(rest) = tail.strip_prefix("에 따라") {
        let offset = s.len() - rest.len();
        let clause = sentence(rest);
        // Check complete quoted wording before considering an unquoted phrase.
        for (i, _) in clause.match_indices(['"', '“']) {
            if let Some(result) = quoted_delegation(s, offset + i, targets, false) {
                return Some(result);
            }
        }
        for phrase in AUTHORITY_PHRASES {
            if let Some(i) = clause.find(phrase) {
                let noun = &clause[i + phrase.len()..];
                let Some(word) = noun.split(|c: char| !c.is_alphanumeric()).next() else {
                    continue;
                };
                if word.is_empty() {
                    continue;
                }
                let stems = [
                    Some(word),
                    word.strip_suffix("은"),
                    word.strip_suffix("는"),
                    word.strip_suffix("이란"),
                    word.strip_suffix("란"),
                ];
                if targets.iter().any(|text| {
                    text.match_indices(phrase).any(|(at, _)| {
                        let body = &text[at + phrase.len()..];
                        stems.iter().flatten().any(|stem| {
                            !stem.is_empty()
                                && body.strip_prefix(*stem).is_some_and(relative_boundary)
                        })
                    })
                }) {
                    return Some(DelegationTail::Matched(
                        offset + i + phrase.len() + word.len(),
                    ));
                }
            }
        }
    }
    // The unquoted forms must define the delegated subject, not merely cite a paragraph
    // that happens to contain an unrelated authorization.
    let clause = sentence(tail);
    if clause.starts_with("에 따른 이익은")
        && targets.iter().any(|text| {
            text.split('.')
                .any(|part| part.contains("이익의 산정기준") && part.contains("대통령령으로 정"))
        })
    {
        if let Some(i) = clause.find("방법으로 계산한다") {
            return Some(DelegationTail::Matched(
                start + i + "방법으로 계산한다".len(),
            ));
        }
    }
    if clause.starts_with("에 규정된 ")
        && clause.contains("준용규정은")
        && clause.contains("이내에")
        && targets
            .iter()
            .any(|text| text.contains("대통령령으로 정하는 기간 동안 준용"))
    {
        if let Some(i) = clause.find("에 준용한다") {
            return Some(DelegationTail::Matched(start + i + "에 준용한다".len()));
        }
    }
    None
}

struct Scan<'a> {
    act: &'a str,
    laws: &'a [Law],
    catalog: &'a ArticleCatalog,
    nodes: BTreeMap<&'a str, &'a Node>,
    focus: &'a str,
    edges: Vec<Edge>,
    mentions: Vec<Mention>,
    phrase_not_found: Vec<Mention>,
}
impl Scan<'_> {
    fn mention(&mut self, node: &Node, start: usize, end: usize) {
        self.mentions.push(Mention {
            node: node.id.clone(),
            text: node.text[start..end].to_owned(),
            line: mention_line(node, start),
            pointer: node.source.pointer.clone(),
        });
    }
    fn add_edge(
        &mut self,
        node: &Node,
        current: &Location,
        loc: &Location,
        evidence: &str,
        label: String,
        tail: &str,
    ) -> Result<(), Error> {
        let id = loc.id();
        let resolved = !loc.external && self.nodes.contains_key(id.as_str());
        if current.law != self.act
            && loc.law == self.act
            && (self.focus.is_empty() || loc.article_id().as_deref() == Some(self.focus))
            && !(evidence.contains("부터") && evidence.contains("까지"))
        {
            let prefix = format!("{id}-");
            let targets: Vec<_> = match self.nodes.get(id.as_str()) {
                Some(target) if target.kind == NodeKind::Article => self
                    .nodes
                    .range(prefix.as_str()..)
                    .take_while(|(key, _)| key.starts_with(&prefix))
                    .map(|(_, n)| n.text.as_str())
                    .collect(),
                Some(target) => vec![target.text.as_str()],
                None => Vec::new(),
            };
            match delegation_tail(tail, &targets) {
                Some(DelegationTail::Matched(n)) if resolved && !evidence.starts_with('「') => {
                    let to = current
                        .article_id()
                        .ok_or_else(|| err("delegation outside article"))?;
                    self.edges.push(Edge {
                        from: id,
                        resolved: self.nodes.contains_key(to.as_str()),
                        to: Some(to),
                        kind: EdgeKind::Delegation,
                        evidence: format!("{evidence}{}", &tail[..n]),
                        target_label: label,
                    });
                    return Ok(());
                }
                Some(DelegationTail::PhraseNotFound { phrase, offset }) => {
                    let start = node.text.len() - tail.len() + offset;
                    self.phrase_not_found.push(Mention {
                        node: node.id.clone(),
                        text: phrase.to_owned(),
                        line: mention_line(node, start),
                        pointer: node.source.pointer.clone(),
                    });
                }
                _ => {}
            }
        }
        self.edges.push(Edge {
            from: node.id.clone(),
            to: Some(id),
            kind: if loc.external {
                EdgeKind::ExternalReference
            } else {
                EdgeKind::Reference
            },
            evidence: evidence.to_owned(),
            resolved,
            target_label: label,
        });
        Ok(())
    }
    fn scan_node(&mut self, node: &Node, previous: &mut Option<Location>) -> Result<(), Error> {
        if matches!(node.kind, NodeKind::Law | NodeKind::Article) {
            *previous = None;
            return Ok(());
        }
        if node.text.is_empty() {
            return Ok(());
        }
        let current = Location::from_id(&node.id)?;
        let s = node.text.as_str();
        let mut pos = 0;
        let mut prev_end = 0;
        while pos < s.len() {
            let tail = &s[pos..];
            let base = previous
                .as_ref()
                .filter(|_| connector(&s[prev_end..pos]))
                .map_or(&current, |v| v);
            let parsed = if embedded_prefix(s, pos) {
                None
            } else {
                parse_ref(tail, &current, base, previous.as_ref(), self.act, self.laws)
            };
            match parsed {
                Some(Parsed::Unresolved(n)) => {
                    let end = pos + n + suffix(&s[pos + n..]);
                    self.mention(node, pos, end);
                    *previous = None;
                    prev_end = end;
                    pos = end;
                }
                Some(Parsed::Ref(loc, n)) => {
                    let citation_end = pos + n;
                    let end = citation_end + suffix(&s[citation_end..]);
                    let rstart = end + range_space(&s[end..]);
                    if let Some(after) = s[rstart..].strip_prefix("부터") {
                        let next = s.len() - after.len() + range_space(after);
                        let mut incomplete_end = next;
                        if let Some(Parsed::Ref(last, m)) =
                            parse_ref(&s[next..], &current, &loc, Some(&loc), self.act, self.laws)
                        {
                            let rend = next + m + suffix(&s[next + m..]);
                            incomplete_end = rend;
                            let until = rend + range_space(&s[rend..]);
                            if s[until..].starts_with("까지") {
                                let range_end = until + "까지".len();
                                let finish = range_end + suffix(&s[range_end..]);
                                if let Some(locs) = expand(&loc, &last, self.catalog) {
                                    for (index, v) in locs.iter().enumerate() {
                                        let mut label = v.label(&current, self.act);
                                        if index == 0 {
                                            label.push_str(&s[citation_end..end]);
                                        }
                                        if index + 1 == locs.len() {
                                            label.push_str(&s[next + m..rend]);
                                        }
                                        label.push_str(&s[range_end..finish]);
                                        self.add_edge(
                                            node,
                                            &current,
                                            v,
                                            &s[pos..finish],
                                            label,
                                            &s[finish..],
                                        )?;
                                    }
                                    *previous = Some(last);
                                } else {
                                    self.mention(node, pos, finish);
                                    *previous = None;
                                }
                                pos = finish;
                                prev_end = finish;
                                continue;
                            }
                        }
                        // Do not turn a syntactically incomplete range into two independent assertions.
                        let finish = incomplete_end;
                        self.mention(node, pos, finish);
                        pos = finish;
                        prev_end = finish;
                        *previous = None;
                        continue;
                    }
                    self.add_edge(
                        node,
                        &current,
                        &loc,
                        &s[pos..end],
                        s[pos..end].to_owned(),
                        &s[end..],
                    )?;
                    *previous = Some(loc);
                    prev_end = end;
                    pos = end;
                }
                None => {
                    if let Some(c) = tail.chars().next() {
                        pos += c.len_utf8();
                    } else {
                        break;
                    }
                }
            }
        }
        for (i, phrase) in s.match_indices("가 정하여 고시") {
            let prefix = &s[..i];
            let start = prefix
                .char_indices()
                .rev()
                .find(|(_, c)| !c.is_alphanumeric())
                .map_or(0, |(j, c)| j + c.len_utf8());
            let agency = &s[start..i];
            if !agency.is_empty() {
                self.edges.push(Edge {
                    from: node.id.clone(),
                    to: None,
                    kind: EdgeKind::NoticeDelegation,
                    evidence: format!("{agency}{phrase}"),
                    resolved: false,
                    target_label: agency.to_owned(),
                });
            }
        }
        Ok(())
    }
}

fn mention_line(node: &Node, start: usize) -> usize {
    if node.source.pointer.is_some() {
        0
    } else {
        node.source.start + node.text[..start].bytes().filter(|b| *b == b'\n').count()
    }
}

pub(crate) fn add_references(graph: &mut Graph, catalog: &ArticleCatalog) -> Result<(), Error> {
    let act = graph
        .laws
        .iter()
        .find(|l| l.tier == Tier::Act)
        .ok_or_else(|| err("missing act"))?;
    let ids: BTreeSet<_> = graph.nodes.iter().map(|n| n.id.as_str()).collect();
    let mut ranges = catalog.clone();
    for node in &graph.nodes {
        if matches!(
            node.kind,
            NodeKind::Paragraph | NodeKind::Item | NodeKind::Subitem
        ) {
            let loc = Location::from_id(&node.id)?;
            let number = loc.number().ok_or_else(|| err("missing sibling number"))?;
            ranges.entry(loc.sibling_parent()).or_default().push(number);
        }
    }
    for siblings in ranges.values_mut() {
        siblings.sort_unstable();
        siblings.dedup();
    }
    let mut scan = Scan {
        act: &act.id,
        laws: &graph.laws,
        catalog: &ranges,
        nodes: graph.nodes.iter().map(|n| (n.id.as_str(), n)).collect(),
        focus: &graph.focus,
        edges: Vec::new(),
        mentions: Vec::new(),
        phrase_not_found: Vec::new(),
    };
    let mut previous = None;
    for node in &graph.nodes {
        scan.scan_node(node, &mut previous)?;
    }
    for edge in &scan.edges {
        if !ids.contains(edge.from.as_str())
            || (edge.resolved && !edge.to.as_deref().is_some_and(|id| ids.contains(id)))
        {
            return Err(err("edge invariant violated"));
        }
    }
    graph.edges = scan.edges;
    graph.unresolved_mentions = scan.mentions;
    graph.delegation_phrase_not_found = scan.phrase_not_found;
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;
    fn fixture_graph(act: &str, decree: &str) -> Result<Graph, Error> {
        let doc = |name: &str, kind: &str, id: &str, body: &str| {
            format!("---\n제목: {name}\n법령MST: 1\n법령ID: {id}\n법령구분: {kind}\n공포일자: 2026-01-01\n공포번호: 1\n시행일자: 2026-01-02\n출처: https://example.invalid\n---\n{body}\n")
        };
        let a = doc("시험법", "법률", "1", act);
        let d = doc("시험법 시행령", "대통령령", "2", decree);
        let r = doc("시험법 시행규칙", "총리령", "3", "##### 제1조\n내용");
        build(
            [
                Input {
                    tier: Tier::Act,
                    file: "law.md",
                    text: &a,
                },
                Input {
                    tier: Tier::Decree,
                    file: "decree.md",
                    text: &d,
                },
                Input {
                    tier: Tier::Rule,
                    file: "rule.md",
                    text: &r,
                },
            ],
            "172".parse()?,
        )
    }
    #[test]
    fn fix01_delegation_requires_implementing_language() -> Result<(), Error> {
        let g = fixture_graph(
            "##### 제172조\n**①** 대통령령으로 정하는 증권을 제외한다. 이익의 산정기준은 대통령령으로 정한다.\n**②** 대통령령으로 정하는 기간 동안 준용한다.",
            concat!(
                "##### 제1조\n법 제172조제1항에 따른 증권을 취득하는 경우.\n",
                "##### 제2조\n법 제172조제1항에 따른 이익은 다음 각 호의 방법으로 계산한다.\n",
                "##### 제3조\n법 제172조제2항에 규정된 준용규정은 그 날부터 6개월 이내에 매수하는 경우에 준용한다.\n",
                "##### 제4조\n법 제172조제1항에서 \"대통령령으로 정하는 증권\"이란 다음과 같다.\n",
                "##### 제5조\n법 제172조제1항에 따라 대통령령으로 정하는 증권은 다음과 같다.\n",
                "##### 제6조\n법 제172조제1항에 따른 신고를 한다. 다른 사안은 대통령령으로 정하는 바에 따른다."
            ),
        )?;
        let delegated: Vec<_> = g
            .edges
            .iter()
            .filter(|e| e.kind == EdgeKind::Delegation)
            .filter_map(|e| e.to.as_deref())
            .collect();
        assert_eq!(
            delegated,
            [
                "KR:decree:2:20260102#2",
                "KR:decree:2:20260102#3",
                "KR:decree:2:20260102#4",
                "KR:decree:2:20260102#5"
            ]
        );
        assert!(g
            .edges
            .iter()
            .any(|e| e.from.ends_with("#1-0") && e.kind == EdgeKind::Reference && e.resolved));
        Ok(())
    }
    #[test]
    fn fix02_delegation_phrase_must_exist_at_target() -> Result<(), Error> {
        let g = fixture_graph(
            "##### 제172조\n**①** 대통령령으로 정하는 증권.\n  1\\. 대통령령으로 정하는 자.",
            "##### 제1조\n법 제172조제1항에서 \"대통령령으로 정하는 자\"란 다음.\n##### 제2조\n법 제172조제1항제1호에서 “대통령령으로 정하는 자”란 다음.\n##### 제3조\n법 제172조제1항에 따라 “대통령령으로 정하는 자”는 다음과 같다.",
        )?;
        assert!(g
            .edges
            .iter()
            .any(|e| e.from.ends_with("#1-0") && e.kind == EdgeKind::Reference && e.resolved));
        assert_eq!(
            g.edges
                .iter()
                .filter(|e| e.kind == EdgeKind::Delegation)
                .count(),
            1
        );
        let j = serde_json::to_value(&g)?;
        let m = &j["delegation_phrase_not_found"];
        assert_eq!(m.as_array().map(Vec::len), Some(2));
        assert_eq!(m[0]["node"], "KR:decree:2:20260102#1-0");
        assert_eq!(m[0]["text"], "대통령령으로 정하는 자");
        assert_eq!(m[0]["line"], 12);
        assert_eq!(m[1]["node"], "KR:decree:2:20260102#3-0");
        assert_eq!(m[1]["text"], "대통령령으로 정하는 자");
        assert_eq!(m[1]["line"], 16);
        Ok(())
    }
    #[test]
    fn fix03_quoted_input_law_names_are_internal() -> Result<(), Error> {
        let g = fixture_graph(
            "##### 제172조\n「시험법」 제172조. 「시험법 시행령」 제1조. 「시험법 시행령」 제99조. 「시험법 시행규칙」 제1조. 「외부법」 제1조. 대통령령으로 정하는 자.",
            "##### 제1조\n법 제172조에 따른 사항. 「시험법」 제172조에서 \"대통령령으로 정하는 자\"란 다음.",
        )?;
        for (id, resolved) in [
            ("KR:act:1:20260102#172", true),
            ("KR:decree:2:20260102#1", true),
            ("KR:decree:2:20260102#99", false),
            ("KR:rule:3:20260102#1", false),
        ] {
            assert!(g.edges.iter().any(|e| e.kind == EdgeKind::Reference
                && e.to.as_deref() == Some(id)
                && e.resolved == resolved));
        }
        assert!(g.edges.iter().any(|e| e.kind == EdgeKind::ExternalReference
            && e.to.as_deref() == Some("KR:?:외부법#1")
            && !e.resolved));
        assert!(g.edges.iter().any(|e| e.kind == EdgeKind::Reference
            && e.evidence == "「시험법」 제172조"
            && e.resolved));
        assert!(!g.edges.iter().any(|e| e.kind == EdgeKind::Delegation));
        Ok(())
    }
    #[test]
    fn fix07_relative_word_boundaries() -> Result<(), Error> {
        let g = fixture_graph(
            "##### 제172조\n**①** 제172조 같은 종류, 같은 항목, 같은 호칭, 같은 법률, 이 조문, 이 항목, 같은 조에 따른 것, 이 항의 사항.",
            "##### 제1조\n내용.",
        )?;
        let evidence: Vec<_> = g.edges.iter().map(|e| e.evidence.as_str()).collect();
        assert_eq!(evidence, ["제172조", "같은 조", "이 항"]);
        assert!(g.unresolved_mentions.is_empty());
        Ok(())
    }
    #[test]
    fn fix08_article_ranges_use_document_inventory() -> Result<(), Error> {
        let g = fixture_graph(
            "##### 제171조의2\n내용\n##### 제172조\n제171조의2부터 제174조의2까지. 「외부법」 제3조부터 제6조까지.\n##### 제172조의2\n내용\n##### 제174조의2\n내용",
            "##### 제1조\n내용.",
        )?;
        let actual: Vec<_> = g
            .edges
            .iter()
            .map(|e| (e.to.as_deref(), e.resolved))
            .collect();
        assert_eq!(
            actual,
            [
                (Some("KR:act:1:20260102#171_2"), false),
                (Some("KR:act:1:20260102#172"), true),
                (Some("KR:act:1:20260102#172_2"), false),
                (Some("KR:act:1:20260102#174_2"), false),
                (Some("KR:?:외부법#3"), false),
                (Some("KR:?:외부법#6"), false),
            ]
        );
        Ok(())
    }
    fn loc(id: &str) -> Result<Location, Error> {
        Location::from_id(id)
    }
    fn parsed(
        s: &str,
        base: &Location,
        previous: Option<&Location>,
    ) -> Result<(Location, usize), Error> {
        match parse_ref(s, base, base, previous, "KR:act:1:20261209", &[]) {
            Some(Parsed::Ref(l, n)) => Ok((l, n)),
            _ => Err(err(format!("failed to parse {s}"))),
        }
    }
    #[test]
    fn explicit_and_relative() -> Result<(), Error> {
        let current = loc("KR:decree:2:20261113#196-0-1-1")?;
        let cases = [
            ("법 제172조제1항제1호", "KR:act:1:20261209#172-1-1"),
            (
                "제172조의2제1항제3호가목",
                "KR:decree:2:20261113#172_2-1-3-1",
            ),
            ("제2항", "KR:decree:2:20261113#196-2"),
            ("제2호", "KR:decree:2:20261113#196-0-2"),
            ("제1호의2", "KR:decree:2:20261113#196-0-1_2"),
            ("나목", "KR:decree:2:20261113#196-0-1-2"),
            ("이 조", "KR:decree:2:20261113#196"),
            ("「상법」 제401조의2제1항", "KR:?:상법#401_2-1"),
        ];
        for (s, expected) in cases {
            let (l, n) = parsed(s, &current, None)?;
            assert_eq!(l.id(), expected);
            assert_eq!(n, s.len());
        }
        let previous = loc("KR:act:1:20261209#172-1-1")?;
        assert_eq!(
            parsed("같은 법 제173조", &current, Some(&previous))?.0.id(),
            "KR:act:1:20261209#173"
        );
        assert_eq!(
            parsed("같은 조 제2항", &current, Some(&previous))?.0.id(),
            "KR:act:1:20261209#172-2"
        );
        assert!(matches!(
            parse_ref("같은 법 제173조", &current, &current, None, "act", &[]),
            Some(Parsed::Unresolved(_))
        ));
        assert!(matches!(
            parse_ref("이 장", &current, &current, None, "act", &[]),
            Some(Parsed::Unresolved(_))
        ));
        Ok(())
    }
    #[test]
    fn ranges_and_qualifiers() -> Result<(), Error> {
        let a = loc("KR:decree:2:20261113#196-0-1")?;
        let b = loc("KR:decree:2:20261113#196-0-3")?;
        let mut catalog = ArticleCatalog::new();
        catalog.insert(
            a.sibling_parent(),
            vec!["1".parse()?, "2".parse()?, "3".parse()?],
        );
        assert_eq!(expand(&a, &b, &catalog).map(|v| v.len()), Some(3));
        assert_eq!(expand(&a, &a, &catalog).map(|v| v.len()), Some(1));
        assert!(expand(&b, &a, &catalog).is_none());
        let p = loc("KR:decree:2:20261113#36")?;
        let q = loc("KR:decree:2:20261113#39")?;
        assert_eq!(expand(&p, &q, &catalog).map(|v| v.len()), Some(2));
        for t in [" 각 호 외의 부분 전단", " 후단", " 본문", " 단서"] {
            assert_eq!(suffix(t), t.len());
        }
        assert!(connector(" 및 ") && connector(" 또는 "));
        Ok(())
    }
    #[test]
    fn delegation_conditions() {
        let node = Node {
            id: String::new(),
            kind: NodeKind::Paragraph,
            parent: None,
            label: "①".into(),
            title: None,
            text: "① 대통령령으로 정하는 자".into(),
            text_sha256: String::new(),
            chars: 0,
            deleted: false,
            source: Source {
                file: "law.md".into(),
                start: 1,
                end: 1,
                pointer: None,
            },
            block_sha256: None,
        };
        let mut other = node.clone();
        other.text = "일반 인용".into();
        assert!(matches!(
            delegation_tail("에서 \"대통령령으로 정하는 자\"란 다음", &[&node.text]),
            Some(DelegationTail::Matched(_))
        ));
        assert!(matches!(
            delegation_tail("에서 “총리령으로 정하는 사항”이란", &[&other.text]),
            Some(DelegationTail::PhraseNotFound { .. })
        ));
        assert!(delegation_tail("에 따른 이익", &[&node.text]).is_none());
        assert!(delegation_tail("에 규정된 이익", &[&node.text]).is_none());
        assert!(delegation_tail("에 따른 이익", &[&other.text]).is_none());
        assert!(delegation_tail("의 이익", &[&node.text]).is_none());
    }
    #[test]
    fn reference_graph_rules() -> Result<(), Error> {
        fn doc(kind: &str, id: &str, body: &str) -> String {
            format!("---\n제목: {kind}\n법령MST: 1\n법령ID: '{id}'\n법령구분: {kind}\n공포일자: 2026-01-01\n공포번호: 1\n시행일자: 2026-01-02\n출처: https://example.invalid\n---\n{body}\n")
        }
        let law = doc("법률", "1", concat!(
            "##### 제172조\n**①** 같은 법 제3조. 대통령령으로 정하는 자. 제1항 및 제2항.\n",
            "  1\\. 제1호 또는 제2호. 제1호부터 제3호까지 본문. 제3호부터 제1호까지. 제1호부터 제1호까지. 제2호부터 제3호.\n",
            "  2\\. 「근로복지기본법」 제36조부터 제39조까지 또는 제44조에 따른 경우. 같은 법 제43조. 같은 조 제1항.\n",
            "  3\\. 같은 법 제45조. 증권선물위원회가 정하여 고시하는 경우. 이 장.\n",
            "**②** 일반 인용. 이 조.\n"
        ));
        let decree = doc("대통령령","2",concat!(
            "##### 제194조\n법 제172조제1항 각 호 외의 부분 전단에서 \"대통령령으로 정하는 자\"란 다음.\n",
            "##### 제195조\n법 제172조제2항에 따른 사항.\n",
            "##### 제196조\n법 제172조제1항에 따른 사항.\n"
        ));
        let rule = doc("총리령", "3", "##### 제1조\n다른 내용.");
        let g = build(
            [
                Input {
                    tier: Tier::Act,
                    file: "law.md",
                    text: &law,
                },
                Input {
                    tier: Tier::Decree,
                    file: "decree.md",
                    text: &decree,
                },
                Input {
                    tier: Tier::Rule,
                    file: "rule.md",
                    text: &rule,
                },
            ],
            "172".parse()?,
        )?;
        let edge = |kind, evidence: &str, to: &str| {
            g.edges
                .iter()
                .any(|e| e.kind == kind && e.evidence == evidence && e.to.as_deref() == Some(to))
        };
        let a = "KR:act:1:20260102#172";
        let d = "KR:decree:2:20260102#";
        for (raw, suffix) in [
            ("제1항", "-1"),
            ("제2항", "-2"),
            ("제1호", "-1-1"),
            ("제2호", "-1-2"),
        ] {
            assert!(edge(EdgeKind::Reference, raw, &format!("{a}{suffix}")));
        }
        for n in 1..=3 {
            let target = format!("{a}-1-{n}");
            assert!(g.edges.iter().any(|e| e.to.as_deref() == Some(&target)
                && e.evidence == "제1호부터 제3호까지 본문"
                && e.target_label.ends_with("본문")
                && e.resolved));
        }
        assert_eq!(
            g.edges
                .iter()
                .filter(|e| e.evidence == "제1호부터 제1호까지")
                .count(),
            1
        );
        assert!(g
            .unresolved_mentions
            .iter()
            .any(|m| m.text == "제3호부터 제1호까지"));
        assert!(g
            .unresolved_mentions
            .iter()
            .any(|m| m.text == "제2호부터 제3호"));
        assert!(g
            .unresolved_mentions
            .iter()
            .any(|m| m.text == "같은 법 제3조"));
        assert!(g.unresolved_mentions.iter().any(|m| m.text == "이 장"));
        for n in [36, 39] {
            assert!(edge(
                EdgeKind::ExternalReference,
                "「근로복지기본법」 제36조부터 제39조까지",
                &format!("KR:?:근로복지기본법#{n}")
            ));
        }
        assert!(edge(
            EdgeKind::ExternalReference,
            "제44조",
            "KR:?:근로복지기본법#44"
        ));
        assert!(edge(
            EdgeKind::ExternalReference,
            "같은 법 제43조",
            "KR:?:근로복지기본법#43"
        ));
        assert!(edge(
            EdgeKind::ExternalReference,
            "같은 조 제1항",
            "KR:?:근로복지기본법#43-1"
        ));
        assert!(edge(
            EdgeKind::ExternalReference,
            "같은 법 제45조",
            "KR:?:근로복지기본법#45"
        ));
        assert!(g.edges.iter().any(|e| e.kind == EdgeKind::NoticeDelegation
            && e.to.is_none()
            && !e.resolved
            && e.target_label == "증권선물위원회"));
        assert!(edge(
            EdgeKind::Delegation,
            "법 제172조제1항 각 호 외의 부분 전단에서 \"대통령령으로 정하는 자\"란",
            &format!("{d}194")
        ));
        assert!(edge(
            EdgeKind::Reference,
            "법 제172조제2항",
            &format!("{a}-2")
        ));
        assert!(edge(
            EdgeKind::Reference,
            "법 제172조제1항",
            &format!("{a}-1")
        ));
        Ok(())
    }
}
