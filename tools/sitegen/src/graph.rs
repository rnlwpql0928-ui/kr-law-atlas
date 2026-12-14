use crate::{
    Reader, Result,
    config::{Config, Jurisdiction, LgCode, LgCodes},
};
use serde::{Deserialize, Serialize};
use std::{
    collections::{BTreeMap, BTreeSet},
    path::Path,
};

#[derive(Clone, Deserialize)]
pub struct Law {
    pub id: String,
    pub law_id: String,
    pub name: String,
    pub kind_name: String,
    pub mst: String,
    pub effective: String,
    pub tier: String,
    pub source_url: String,
    #[serde(default)]
    pub promulgated: String,
    #[serde(default)]
    pub promulgation_no: String,
    #[serde(default)]
    pub lg_code: Option<String>,
    #[serde(default)]
    pub lg_level: Option<String>,
    #[serde(default)]
    pub issuer: Option<String>,
}
#[derive(Clone, Deserialize)]
pub struct Node {
    pub id: String,
    pub kind: String,
    pub parent: Option<String>,
    pub label: String,
    #[serde(default)]
    pub title: String,
    pub text: String,
    pub chars: usize,
    pub deleted: bool,
}
#[derive(Clone, Deserialize)]
pub struct Edge {
    pub from: String,
    pub to: Option<String>,
    pub kind: String,
    pub evidence: String,
    pub resolved: bool,
    pub target_label: Option<String>,
}
#[derive(Deserialize)]
struct Meta {
    law: Law,
}
#[derive(Clone)]
pub struct Article {
    pub id: String,
    pub key: String,
    pub law: String,
    pub nodes: Vec<String>,
    pub chars: usize,
}
#[derive(Clone, Serialize)]
pub struct Card {
    pub key: String,
    pub name: String,
    pub short: Option<String>,
    pub col: String,
    pub stub: Option<String>,
    pub first: Option<usize>,
    pub n: usize,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub lg_code: Option<String>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub municipality: Option<String>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub region_code: Option<String>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub region: Option<String>,
    #[serde(skip)]
    pub field: String,
    #[serde(skip)]
    pub chips: BTreeSet<String>,
    #[serde(skip)]
    pub received: usize,
}
impl Card {
    pub fn municipality_key(&self) -> (&str, &str, &str, &str) {
        (
            self.region_code.as_deref().unwrap_or("0000000"),
            self.region.as_deref().unwrap_or("지역 미분류"),
            self.lg_code.as_deref().unwrap_or("0000000"),
            self.municipality.as_deref().unwrap_or("지자체 미분류"),
        )
    }
}
fn municipality(law: &Law, codes: &LgCodes) -> LgCode {
    let candidate = law
        .lg_code
        .as_deref()
        .map(str::trim)
        .filter(|s| !s.is_empty())
        .or_else(|| {
            law.id
                .strip_prefix("KR:ordin:")?
                .split(':')
                .next()
                .filter(|s| s.len() == 7 && s.bytes().all(|b| b.is_ascii_digit()))
        });
    let issuer = law
        .issuer
        .as_deref()
        .map(str::trim)
        .filter(|s| !s.is_empty());
    if let Some(entry) = candidate
        .and_then(|code| codes.by_code(code))
        .or_else(|| issuer.and_then(|name| codes.by_full_name(name)))
    {
        return entry.clone();
    }
    LgCode {
        lg_code: issuer.and(candidate).unwrap_or("0000000").into(),
        full_name: issuer.unwrap_or("지자체 미분류").into(),
        parent_code: "0000000".into(),
        parent_name: "지역 미분류".into(),
    }
}
pub const KINDS: [&str; 4] = [
    "reference",
    "delegation",
    "notice_delegation",
    "external_reference",
];
pub fn bit(kind: &str) -> u8 {
    match kind {
        "reference" => 1,
        "delegation" => 2,
        "notice_delegation" => 4,
        "external_reference" => 8,
        _ => 0,
    }
}
pub fn art_id(id: &str) -> Option<&str> {
    let (prefix, tail) = id.split_once('#')?;
    Some(&id[..prefix.len() + 1 + tail.split('-').next()?.len()])
}
pub fn number_key(s: &str) -> Vec<(u64, u64, u64)> {
    s.rsplit_once('#')
        .map_or(s, |(_, s)| s)
        .split('-')
        .map(|part| {
            let (part, duplicate) = part
                .split_once('~')
                .map_or((part, 0), |(a, b)| (a, b.parse().unwrap_or(0)));
            let (a, b) = part.split_once('_').unwrap_or((part, "0"));
            (
                a.parse().unwrap_or(u64::MAX),
                b.parse().unwrap_or(u64::MAX),
                duplicate,
            )
        })
        .collect()
}
pub fn place(id: &str, letters: &[String]) -> String {
    let tail = id.rsplit_once('#').map_or(id, |(_, s)| s);
    let mut result = String::new();
    for (i, p) in tail.split('-').enumerate() {
        let (n, b) = p.split_once('_').unwrap_or((p, ""));
        if i == 1 && n == "0" {
            continue;
        }
        if i == 3 {
            let name = n
                .parse::<usize>()
                .ok()
                .and_then(|n| n.checked_sub(1))
                .and_then(|n| letters.get(n))
                .map_or(n, String::as_str);
            result.push_str(&format!("{name}목"));
        } else if i >= 4 {
            result.push_str(&format!("{n})"));
        } else {
            let unit = ["조", "항", "호"][i];
            result.push_str(&format!("제{n}{unit}"));
            if !b.is_empty() {
                result.push_str(&format!("의{b}"));
            }
        }
    }
    result
}
#[derive(Clone)]
pub enum Target {
    Article(String),
    Stub(String, String),
    Missing,
}
pub struct Graph {
    pub laws: BTreeMap<String, Law>,
    pub nodes: BTreeMap<String, Node>,
    pub articles: BTreeMap<String, Article>,
    pub law_articles: BTreeMap<String, Vec<String>>,
    pub edges: Vec<Edge>,
    pub targets: Vec<Target>,
    pub outgoing: BTreeMap<String, Vec<usize>>,
    pub incoming: BTreeMap<String, Vec<usize>>,
    pub cards: Vec<Card>,
    pub card_index: BTreeMap<String, usize>,
    pub art_index: BTreeMap<String, usize>,
}
fn filename(p: &Path) -> &str {
    p.file_name().and_then(|s| s.to_str()).unwrap_or("")
}
pub fn load(
    r: &mut Reader,
    c: &Config,
    j: &Jurisdiction,
    warnings: &mut Vec<String>,
) -> Result<Graph> {
    let lg_codes = LgCodes::load(r, c)?;
    let mut chosen = BTreeMap::<String, (bool, std::path::PathBuf)>::new();
    for (breadth, roots) in [(false, &c.graph_roots), (true, &c.breadth_roots)] {
        for root in roots {
            let mut root = r.root.join(root);
            if breadth {
                root = root.join("graph");
            }
            for law in r.entries(&root)?.into_iter().filter(|p| p.is_dir()) {
                let key = filename(&law).to_owned();
                let mut versions = r
                    .entries(&law)?
                    .into_iter()
                    .filter(|p| p.is_dir())
                    .collect::<Vec<_>>();
                versions.sort_by_key(|p| {
                    let name = filename(p);
                    (
                        name.rsplit_once('_').map_or(name, |(_, s)| s).to_owned(),
                        name.to_owned(),
                    )
                });
                let latest = versions
                    .pop()
                    .ok_or_else(|| r.fail(&law, 1, "법령 판 폴더 없음"))?;
                for old in versions {
                    warnings.push(format!("이전 판 제외: {}", r.name(&old)));
                }
                if let Some((old_breadth, old)) = chosen.get(&key) {
                    if !old_breadth && breadth {
                        warnings.push(format!("깊이 층 우선: {}", r.name(&latest)));
                        continue;
                    }
                    let date = |p: &Path| {
                        filename(p)
                            .rsplit_once('_')
                            .map_or("", |(_, s)| s)
                            .to_owned()
                    };
                    if *old_breadth == breadth && date(old) >= date(&latest) {
                        warnings.push(format!("중복 판 제외: {}", r.name(&latest)));
                        continue;
                    }
                    warnings.push(format!("중복 판 제외: {}", r.name(old)));
                }
                chosen.insert(key, (breadth, latest));
            }
        }
    }
    let mut g = Graph {
        laws: BTreeMap::new(),
        nodes: BTreeMap::new(),
        articles: BTreeMap::new(),
        law_articles: BTreeMap::new(),
        edges: Vec::new(),
        targets: Vec::new(),
        outgoing: BTreeMap::new(),
        incoming: BTreeMap::new(),
        cards: Vec::new(),
        card_index: BTreeMap::new(),
        art_index: BTreeMap::new(),
    };
    for (key, (_, dir)) in chosen {
        let path = dir.join("meta.json");
        let Meta { law } = r.json(&path)?;
        if law.law_id != key || j.column(&law.tier, &law.kind_name).is_none() || !safe_key(&key) {
            return Err(r.fail(&path, 1, "법령 ID 또는 위계 오류"));
        }
        if !crate::html::official_source(&law.source_url) {
            warnings.push(format!(
                "{}: 허용되지 않은 출처 주소 ({})",
                r.name(&path),
                law.law_id
            ));
        }
        let path = dir.join("nodes.jsonl");
        let mut nodes = r.jsonl::<Node>(&path)?;
        let mut local = BTreeMap::new();
        let mut integrity = Vec::new();
        for (i, n) in nodes.iter().enumerate() {
            if local.insert(n.id.as_str(), n).is_some() || g.nodes.contains_key(&n.id) {
                integrity.push(format!("{}: 노드 ID 중복: {}", i + 1, n.id));
            }
        }
        for (i, n) in nodes.iter().enumerate() {
            let problem = |reason: &str| format!("{}: {reason}: {}", i + 1, n.id);
            if n.id.split('#').next() != Some(law.id.as_str()) {
                integrity.push(problem("소속 법령 불일치"));
            }
            if n.kind == "law" {
                if n.id != law.id || n.parent.is_some() {
                    integrity.push(problem("법령 노드 또는 부모 오류"));
                }
                continue;
            }
            let Some(parent) = n.parent.as_deref().and_then(|id| local.get(id)) else {
                integrity.push(problem("부모 없음"));
                continue;
            };
            if parent.id.split('#').next() != Some(law.id.as_str()) {
                integrity.push(problem("부모 소속 법령 불일치"));
            }
            if n.kind == "article" {
                if parent.kind != "law" || parent.id != law.id {
                    integrity.push(problem("조의 부모 법령 불일치"));
                }
                continue;
            }
            let ancestor = art_id(&n.id);
            let mut current = Some(*parent);
            let mut seen = BTreeSet::new();
            let mut found = false;
            while let Some(p) = current {
                if !seen.insert(p.id.as_str()) {
                    break;
                }
                if p.kind == "article" {
                    found = Some(p.id.as_str()) == ancestor;
                    break;
                }
                current = p.parent.as_deref().and_then(|id| local.get(id)).copied();
            }
            if !found {
                integrity.push(problem("조상 조 없음 또는 불일치"));
            }
        }
        if !integrity.is_empty() {
            return Err(r.fail(&path, 1, integrity.join("\n")));
        }
        nodes.sort_by_key(|n| number_key(&n.id));
        for (i, n) in nodes.into_iter().enumerate() {
            if n.kind == "article" {
                let k =
                    n.id.split_once('#')
                        .map(|(_, k)| k)
                        .filter(|k| safe_key(k))
                        .ok_or_else(|| r.fail(&path, i + 1, "조 ID 오류"))?;
                g.law_articles
                    .entry(key.clone())
                    .or_default()
                    .push(n.id.clone());
                g.articles.insert(
                    n.id.clone(),
                    Article {
                        id: n.id.clone(),
                        key: k.to_owned(),
                        law: key.clone(),
                        nodes: Vec::new(),
                        chars: 0,
                    },
                );
            }
            g.nodes.insert(n.id.clone(), n);
        }
        for a in g.law_articles.get(&key).into_iter().flatten() {
            if let Some(art) = g.articles.get_mut(a) {
                let prefix = format!("{a}-");
                art.chars = g.nodes.get(a).map_or(0, |n| n.chars);
                for (id, node) in g
                    .nodes
                    .range(prefix.clone()..)
                    .take_while(|(id, _)| id.starts_with(&prefix))
                {
                    art.nodes.push(id.clone());
                    art.chars = art
                        .chars
                        .checked_add(node.chars)
                        .ok_or_else(|| r.fail(&path, 1, format!("글자 수 넘침: {id}")))?;
                }
                art.nodes.sort_by_key(|id| number_key(id));
            }
        }
        let path = dir.join("edges.jsonl");
        for (i, mut e) in r.jsonl::<Edge>(&path)?.into_iter().enumerate() {
            let normalized = match e.kind.as_str() {
                "ordinance_delegation" => Some("delegation"),
                "ordinance_basis" => Some("reference"),
                "admrule_delegation" if e.to.is_none() => Some("notice_delegation"),
                "admrule_delegation" => Some("delegation"),
                _ => None,
            };
            if let Some(kind) = normalized {
                e.kind = kind.into();
            }
            if bit(&e.kind) == 0 || !g.nodes.contains_key(&e.from) {
                return Err(r.fail(&path, i + 1, "선 종류 또는 출발 노드 오류"));
            }
            g.edges.push(e);
        }
        let cfg = c.laws.get(&key);
        let col = j.column(&law.tier, &law.kind_name).unwrap_or("");
        let muni = j
            .groups_municipalities(col)
            .then(|| municipality(&law, &lg_codes));
        g.cards.push(Card {
            key: key.clone(),
            name: law.name.clone(),
            short: cfg.and_then(|x| x.short.clone()),
            col: col.to_owned(),
            stub: None,
            first: None,
            n: g.law_articles.get(&key).map_or(0, Vec::len),
            lg_code: muni.as_ref().map(|m| m.lg_code.clone()),
            municipality: muni.as_ref().map(|m| m.full_name.clone()),
            region_code: muni.as_ref().map(|m| m.parent_code.clone()),
            region: muni.map(|m| m.parent_name),
            field: cfg.map_or("분야 미분류", |x| x.field.as_str()).to_owned(),
            chips: BTreeSet::new(),
            received: 0,
        });
        g.laws.insert(key, law);
    }
    let mut stubs = BTreeMap::<String, Card>::new();
    for (i, e) in g.edges.iter().enumerate() {
        let from = art_id(&e.from).filter(|a| g.articles.contains_key(*a));
        let target = if let Some(to) =
            e.to.as_deref()
                .filter(|s| g.nodes.contains_key(*s))
                .and_then(art_id)
                .filter(|a| g.articles.contains_key(*a))
        {
            Target::Article(to.to_owned())
        } else if e.kind == "external_reference" {
            if let Some((name, article)) =
                e.to.as_deref()
                    .and_then(|s| s.strip_prefix("KR:?:"))
                    .and_then(|s| s.split_once('#'))
            {
                let key = format!("x:{name}");
                let card = stubs
                    .entry(key.clone())
                    .or_insert_with(|| stub(&key, name, &j.outside_column.key, "external"));
                let label = place(article, &j.subitem_letters);
                card.chips
                    .insert(article.split('-').next().unwrap_or(article).to_owned());
                card.received += 1;
                Target::Stub(key, label)
            } else {
                Target::Missing
            }
        } else if e.kind == "notice_delegation" && e.to.is_none() {
            if let Some(name) = e.target_label.as_deref().filter(|s| !s.is_empty()) {
                let key = format!("n:{name}");
                let card = stubs.entry(key.clone()).or_insert_with(|| {
                    stub(&key, &format!("{name} 고시"), &j.notice_column, "notice")
                });
                card.received += 1;
                Target::Stub(key, "".into())
            } else {
                Target::Missing
            }
        } else {
            Target::Missing
        };
        if let Some(a) = from {
            g.outgoing.entry(a.to_owned()).or_default().push(i);
            if let Target::Article(to) = &target {
                g.incoming.entry(to.clone()).or_default().push(i);
            }
        }
        g.targets.push(target);
    }
    g.cards.extend(stubs.into_values());
    g.cards.sort_by(|a, b| {
        j.order(&a.col)
            .cmp(&j.order(&b.col))
            .then_with(|| {
                if j.groups_municipalities(&a.col) {
                    a.municipality_key().cmp(&b.municipality_key())
                } else {
                    a.stub.is_some().cmp(&b.stub.is_some()).then_with(|| {
                        if a.stub.is_some() {
                            b.received.cmp(&a.received)
                        } else {
                            a.field.cmp(&b.field)
                        }
                    })
                }
            })
            .then_with(|| a.name.cmp(&b.name))
            .then_with(|| a.key.cmp(&b.key))
    });
    let mut index = 0;
    for (i, card) in g.cards.iter_mut().enumerate() {
        g.card_index.insert(card.key.clone(), i);
        if card.stub.is_none() {
            card.first = Some(index);
            for a in g.law_articles.get(&card.key).into_iter().flatten() {
                g.art_index.insert(a.clone(), index);
                index += 1;
            }
        }
    }
    Ok(g)
}
fn stub(key: &str, name: &str, col: &str, kind: &str) -> Card {
    Card {
        key: key.into(),
        name: name.into(),
        short: None,
        col: col.into(),
        stub: Some(kind.into()),
        first: None,
        n: 0,
        lg_code: None,
        municipality: None,
        region_code: None,
        region: None,
        field: if kind == "notice" {
            "고시 위임 받는 곳"
        } else {
            "받은 선 많은 순"
        }
        .into(),
        chips: BTreeSet::new(),
        received: 0,
    }
}
pub fn safe_key(s: &str) -> bool {
    !s.is_empty()
        && s.bytes()
            .all(|b| b.is_ascii_alphanumeric() || b == b'_' || b == b'-' || b == b'~')
}
impl Graph {
    pub fn map_json(&self) -> serde_json::Value {
        let mut links = BTreeMap::<(usize, usize, Option<usize>, u8), usize>::new();
        for (e, t) in self.edges.iter().zip(&self.targets) {
            let Some(from) = art_id(&e.from).and_then(|a| self.art_index.get(a)) else {
                continue;
            };
            let (law, to) = match t {
                Target::Article(a) => {
                    let Some(art) = self.articles.get(a) else {
                        continue;
                    };
                    (&art.law, self.art_index.get(a).copied())
                }
                Target::Stub(key, _) => (key, None),
                Target::Missing => continue,
            };
            if to == Some(*from) {
                continue;
            }
            if let Some(l) = self.card_index.get(law) {
                *links.entry((*from, *l, to, bit(&e.kind))).or_default() += 1;
            }
        }
        let mut links = links.into_iter().collect::<Vec<_>>();
        links.sort_by_key(|((a, l, t, b), _)| (*a, *l, t.unwrap_or(usize::MAX), *b));
        serde_json::json!({"schema":"law-atlas.site.map.v1","kinds":KINDS,"laws":self.cards,"links":links.into_iter().map(|((a,l,t,b),n)|serde_json::json!([a,l,t,b,n])).collect::<Vec<_>>()})
    }
    pub fn href(&self, id: &str) -> Option<String> {
        let a = self.articles.get(art_id(id)?)?;
        let suffix = id.strip_prefix(&a.id).unwrap_or("");
        Some(format!(
            "a/{}/{}.html{}",
            a.law,
            a.key,
            if suffix.is_empty() {
                String::new()
            } else {
                format!("#n{}", suffix)
            }
        ))
    }
    pub fn article_name(&self, id: &str) -> String {
        self.nodes.get(id).map_or_else(
            || id.to_owned(),
            |n| {
                format!(
                    "{}{}{}",
                    n.label,
                    if n.title.is_empty() { "" } else { " " },
                    n.title
                )
            },
        )
    }
}
