use crate::InputResult;
use serde::Deserialize;
use sha2::{Digest, Sha256};
use std::collections::{BTreeMap, BTreeSet};
use std::rc::Rc;

#[derive(Clone, Debug, Deserialize, Eq, PartialEq, Ord, PartialOrd)]
pub struct SourceKey {
    pub law_id: String,
    pub mst: String,
    pub ef_yd: String,
    pub article: String,
}

impl SourceKey {
    pub fn validate(&self) -> InputResult<()> {
        let digits = |s: &str| !s.is_empty() && s.bytes().all(|b| b.is_ascii_digit());
        if !digits(&self.law_id)
            || !digits(&self.mst)
            || self.ef_yd.len() != 8
            || !digits(&self.ef_yd)
            || !self.article.split('_').all(digits)
            || self.article.split('_').count() > 2
        {
            return Err(format!("invalid source identity: {self:?}"));
        }
        Ok(())
    }

    pub fn version_path(&self) -> String {
        format!("{}/{}_{}", self.law_id, self.mst, self.ef_yd)
    }

    pub fn article_path(&self) -> String {
        format!("articles/{}.json", self.article)
    }

    pub fn display(&self) -> String {
        format!("{}/{}", self.version_path(), self.article_path())
    }
}

#[derive(Clone, Debug, Deserialize)]
pub struct Source {
    #[serde(flatten)]
    pub key: SourceKey,
    pub block_sha256: String,
}

#[derive(Clone, Debug, Deserialize)]
pub struct Contract {
    pub schema: u64,
    pub lean_file: String,
    pub namespace: String,
    pub sources: Vec<Source>,
    pub slots: Vec<Slot>,
    pub definitions: Vec<Definition>,
    pub assumptions: Vec<Assumption>,
    pub numbers_not_from_text: Vec<Exemption>,
    #[serde(default)]
    pub test_inputs: Vec<String>,
    #[serde(default)]
    pub field_spans: Vec<FieldSpan>,
    pub review_queue: Vec<Review>,
}

#[derive(Clone, Debug, Deserialize)]
pub struct FieldSpan {
    pub field: String,
    pub node: String,
    pub span: String,
}

impl Contract {
    pub fn parse(text: &str) -> InputResult<Self> {
        let value: serde_json::Value = parse_json(text)?;
        if value.get("schema").and_then(serde_json::Value::as_u64) != Some(2) {
            return Err("contract schema must be 2".into());
        }
        let contract: Self = serde_json::from_value(value).map_err(|e| e.to_string())?;
        for source in &contract.sources {
            source.key.validate()?;
        }
        Ok(contract)
    }
}

#[derive(Clone, Debug, Deserialize)]
pub struct Slot {
    #[serde(default)]
    pub node: String,
    #[serde(default)]
    pub status: String,
    #[serde(default)]
    pub lean: Vec<String>,
    #[serde(default)]
    pub reason: String,
}

pub const STATUSES: [&str; 7] = [
    "direct",
    "fact_input",
    "computed_input",
    "open_predicate",
    "value",
    "unlinked",
    "deleted",
];

#[derive(Clone, Debug, Deserialize)]
pub struct Definition {
    pub lean_name: String,
    pub nodes: Vec<String>,
    pub quote: String,
}

#[derive(Clone, Debug, Deserialize)]
pub struct Assumption {
    pub node: String,
}

#[derive(Clone, Debug, Deserialize)]
pub struct Exemption {
    pub lean_name: String,
    pub value: String,
    pub why: String,
}

#[derive(Clone, Debug, Deserialize)]
pub struct Review {
    #[serde(rename = "type", default)]
    pub kind: String,
    #[serde(default)]
    pub status: String,
    #[serde(default)]
    pub nodes: Vec<String>,
    #[serde(default)]
    pub quotes: Vec<String>,
}

#[derive(Clone, Debug, Deserialize)]
pub struct Node {
    pub id: String,
    pub kind: String,
    #[serde(default)]
    pub label: String,
    pub text: String,
    pub deleted: bool,
    pub block_sha256: Option<String>,
}

impl Node {
    pub fn law_id(&self) -> Option<&str> {
        self.id.split('#').next()?.split(':').nth(2)
    }

    pub fn article_id(&self) -> Option<&str> {
        let (law, tail) = self.id.split_once('#')?;
        let article = tail.split('-').next()?;
        self.id.get(..law.len() + 1 + article.len())
    }
}

#[derive(Default, Debug)]
pub struct Graph {
    pub nodes: BTreeMap<String, Node>,
}

impl Graph {
    pub fn insert(&mut self, nodes: impl IntoIterator<Item = Node>) -> InputResult<()> {
        for node in nodes {
            let id = node.id.clone();
            if self.nodes.insert(id.clone(), node).is_some() {
                return Err(format!("duplicate graph node: {id}"));
            }
        }
        Ok(())
    }

    pub fn from_slice(text: &str) -> InputResult<Self> {
        #[derive(Deserialize)]
        struct Slice {
            nodes: Vec<Node>,
        }
        let mut graph = Self::default();
        graph.insert(parse_json::<Slice>(text)?.nodes)?;
        Ok(graph)
    }

    pub fn add_jsonl(&mut self, text: &str) -> InputResult<()> {
        for (i, line) in text.lines().enumerate() {
            if !line.trim().is_empty() {
                self.insert([parse_json::<Node>(line)
                    .map_err(|e| format!("nodes.jsonl line {}: {e}", i + 1))?])?;
            }
        }
        Ok(())
    }

    pub fn article(&self, key: &SourceKey) -> Option<&Node> {
        let mut matches = ["act", "decree", "rule"]
            .iter()
            .filter_map(|tier| {
                self.nodes.get(&format!(
                    "KR:{tier}:{}:{}#{}",
                    key.law_id, key.ef_yd, key.article
                ))
            })
            .filter(|node| node.kind == "article");
        let first = matches.next()?;
        if matches.next().is_some() {
            None
        } else {
            Some(first)
        }
    }

    pub fn expected_slots(&self, articles: &BTreeSet<&str>) -> BTreeSet<&str> {
        let mut expected = BTreeSet::new();
        for article in articles {
            let prefix = format!("{article}-");
            for (id, node) in self.nodes.range(prefix.clone()..) {
                if !id.starts_with(&prefix) {
                    break;
                }
                if node.kind != "article" {
                    expected.insert(id.as_str());
                }
            }
        }
        expected
    }
}

pub fn parse_json<T: serde::de::DeserializeOwned>(text: &str) -> InputResult<T> {
    serde_json::from_str(text).map_err(|e| e.to_string())
}

pub fn sha256(bytes: &[u8]) -> String {
    format!("{:x}", Sha256::digest(bytes))
}

#[derive(Deserialize)]
struct Envelope {
    result: RpcResult,
}
#[derive(Deserialize)]
struct RpcResult {
    content: Vec<RpcContent>,
}
#[derive(Deserialize)]
struct RpcContent {
    text: String,
}
#[derive(Deserialize)]
struct Article {
    #[serde(rename = "법령_시행일자")]
    effective: String,
    #[serde(rename = "본문")]
    body: String,
    #[serde(rename = "항", default)]
    paragraphs: Vec<Paragraph>,
}
#[derive(Deserialize)]
struct Paragraph {
    #[serde(rename = "내용")]
    text: String,
    #[serde(rename = "호", default)]
    items: Vec<Item>,
}
#[derive(Deserialize)]
struct Item {
    #[serde(rename = "내용")]
    text: String,
    #[serde(rename = "목", default)]
    subitems: Vec<Subitem>,
}
#[derive(Deserialize)]
struct Subitem {
    #[serde(rename = "내용")]
    text: String,
}

pub fn article_block(bytes: &[u8]) -> InputResult<(String, String)> {
    let envelope: Envelope = serde_json::from_slice(bytes).map_err(|e| e.to_string())?;
    let content = envelope.result.content.first().ok_or("empty RPC content")?;
    let article: Article = parse_json(&content.text)?;
    // Trim only trailing whitespace on each original line; keep internal line breaks.
    let normalize = |s: &str| {
        s.split('\n')
            .map(str::trim_end)
            .collect::<Vec<_>>()
            .join("\n")
    };
    let mut lines = Vec::new();
    let body = normalize(&article.body);
    if !body.is_empty() {
        lines.push(body);
    }
    for paragraph in article.paragraphs {
        let text = normalize(&paragraph.text);
        if !text.is_empty() {
            lines.push(text);
        }
        for item in paragraph.items {
            lines.push(normalize(&item.text));
            for subitem in item.subitems {
                lines.push(normalize(&subitem.text));
            }
        }
    }
    Ok((article.effective, lines.join("\n")))
}

#[derive(Debug, Deserialize)]
pub struct Manifest {
    pub files: Vec<ManifestFile>,
}
#[derive(Debug, Deserialize)]
pub struct ManifestFile {
    pub path: String,
    pub sha256: String,
    pub bytes: u64,
}

pub struct ArticleCopy {
    pub bytes: Vec<u8>,
    pub manifest: Option<Rc<Manifest>>,
}

pub fn normalize_space(text: &str) -> String {
    text.split_whitespace().collect::<Vec<_>>().join(" ")
}
