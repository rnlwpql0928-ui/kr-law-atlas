use serde::{Deserialize, Serialize};
use sha2::{Digest, Sha256};
use std::{collections::BTreeMap, fmt, str::FromStr};

mod compare;
mod output;
mod parse;
mod references;
mod snapshot;

pub use compare::{compare, compare_directory, crosscheck, Report};
pub use output::{law_outputs, LawOutput};
pub use parse::{build, build_inputs, BuildMode, BuildOutput, LawInput, LawInventory};
pub use snapshot::{validate_snapshot_folder, SnapshotFile, SnapshotInput};

#[derive(Debug)]
pub enum Error {
    Parse(String),
    Json(serde_json::Error),
}
impl fmt::Display for Error {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::Parse(s) => f.write_str(s),
            Self::Json(e) => write!(f, "JSON: {e}"),
        }
    }
}
impl std::error::Error for Error {}
impl From<serde_json::Error> for Error {
    fn from(e: serde_json::Error) -> Self {
        Self::Json(e)
    }
}
pub(crate) fn err(s: impl Into<String>) -> Error {
    Error::Parse(s.into())
}
pub fn sha256(text: &[u8]) -> String {
    format!("{:x}", Sha256::digest(text))
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Serialize, Deserialize)]
#[serde(rename_all = "snake_case")]
pub enum Tier {
    Act,
    Decree,
    Rule,
}
impl fmt::Display for Tier {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(match self {
            Self::Act => "act",
            Self::Decree => "decree",
            Self::Rule => "rule",
        })
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord)]
pub struct ArticleNo {
    pub base: u32,
    pub branch: Option<u32>,
}
impl ArticleNo {
    pub fn id_part(self) -> String {
        match self.branch {
            Some(b) => format!("{}_{b}", self.base),
            None => self.base.to_string(),
        }
    }
}
impl FromStr for ArticleNo {
    type Err = Error;
    fn from_str(s: &str) -> Result<Self, Error> {
        fn positive(s: &str) -> Result<u32, Error> {
            if s.is_empty() || !s.bytes().all(|b| b.is_ascii_digit()) {
                return Err(err(format!("invalid number: {s}")));
            }
            s.parse::<u32>()
                .ok()
                .filter(|n| *n > 0)
                .ok_or_else(|| err(format!("invalid number: {s}")))
        }
        let (base, branch) = match s.split_once('의') {
            Some((a, b)) => (positive(a)?, Some(positive(b)?)),
            None => (positive(s)?, None),
        };
        Ok(Self { base, branch })
    }
}
impl fmt::Display for ArticleNo {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        write!(f, "{}", self.base)?;
        if let Some(b) = self.branch {
            write!(f, "의{b}")?;
        }
        Ok(())
    }
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct Law {
    pub id: String,
    pub tier: Tier,
    pub name: String,
    pub law_id: String,
    pub mst: String,
    pub kind_name: String,
    pub promulgated: String,
    pub promulgation_no: String,
    pub effective: String,
    pub source_url: String,
    pub input_file: String,
    pub input_sha256: String,
}
#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "snake_case")]
pub enum NodeKind {
    Law,
    Article,
    Paragraph,
    Item,
    Subitem,
}
impl NodeKind {
    pub fn key(self) -> &'static str {
        match self {
            Self::Law => "law",
            Self::Article => "article",
            Self::Paragraph => "paragraph",
            Self::Item => "item",
            Self::Subitem => "subitem",
        }
    }
}
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct Source {
    pub file: String,
    #[serde(default, skip_serializing_if = "is_zero")]
    pub start: usize,
    #[serde(default, skip_serializing_if = "is_zero")]
    pub end: usize,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub pointer: Option<String>,
}
fn is_zero(value: &usize) -> bool {
    *value == 0
}
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct Node {
    pub id: String,
    pub kind: NodeKind,
    pub parent: Option<String>,
    pub label: String,
    #[serde(skip_serializing_if = "Option::is_none", default)]
    pub title: Option<String>,
    pub text: String,
    pub text_sha256: String,
    pub chars: usize,
    pub deleted: bool,
    pub source: Source,
    #[serde(skip_serializing_if = "Option::is_none", default)]
    pub block_sha256: Option<String>,
}
#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Serialize, Deserialize)]
#[serde(rename_all = "snake_case")]
pub enum EdgeKind {
    Delegation,
    Reference,
    ExternalReference,
    NoticeDelegation,
}
impl EdgeKind {
    pub fn key(self) -> &'static str {
        match self {
            Self::Delegation => "delegation",
            Self::Reference => "reference",
            Self::ExternalReference => "external_reference",
            Self::NoticeDelegation => "notice_delegation",
        }
    }
}
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct Edge {
    pub from: String,
    pub to: Option<String>,
    pub kind: EdgeKind,
    pub evidence: String,
    pub resolved: bool,
    pub target_label: String,
}
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct Mention {
    pub node: String,
    pub text: String,
    #[serde(default, skip_serializing_if = "is_zero")]
    pub line: usize,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub pointer: Option<String>,
}
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct Unparsed {
    pub law_id: String,
    pub file: String,
    pub reason: String,
}
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct Stats {
    pub nodes: usize,
    pub edges_by_kind: BTreeMap<String, usize>,
    pub articles_by_law: BTreeMap<String, usize>,
}
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct Graph {
    pub schema: String,
    pub generated_by: String,
    pub focus: String,
    pub laws: Vec<Law>,
    pub nodes: Vec<Node>,
    pub edges: Vec<Edge>,
    pub unresolved_mentions: Vec<Mention>,
    #[serde(default)]
    pub delegation_phrase_not_found: Vec<Mention>,
    #[serde(default)]
    pub unparsed: Vec<Unparsed>,
    pub stats: Stats,
}
pub struct Input<'a> {
    pub tier: Tier,
    pub file: &'a str,
    pub text: &'a str,
}
pub fn graph_json(graph: &Graph) -> Result<String, Error> {
    Ok(serde_json::to_string_pretty(graph)? + "\n")
}
