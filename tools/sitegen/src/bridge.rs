use crate::{Reader, Result, config::Config};
use serde::{Deserialize, Serialize};
use std::path::Path;

#[derive(Clone, Debug, Default, Deserialize, Serialize)]
pub struct BridgeTotals {
    #[serde(default)]
    pub domains: usize,
    #[serde(default)]
    pub statutes: usize,
    #[serde(default)]
    pub exams: usize,
    #[serde(default)]
    pub exams_qual: usize,
    #[serde(default)]
    pub exams_ref: usize,
    #[serde(default)]
    pub numeric_chains: usize,
    #[serde(default)]
    pub numeric_values: usize,
    #[serde(default)]
    pub numeric_values_outside: usize,
    #[serde(default)]
    pub hwp_files: usize,
    #[serde(default)]
    pub hwp_cells: usize,
    #[serde(default)]
    pub lean_modules: usize,
    #[serde(default)]
    pub lean_theorems: usize,
    #[serde(default)]
    pub lean_kernel_theorems: usize,
    #[serde(default)]
    pub negative_controls: usize,
    #[serde(default)]
    pub candidates: usize,
    #[serde(default)]
    pub candidates_model_reviewed: usize,
    #[serde(default)]
    pub candidates_human_checked: usize,
}

#[derive(Clone, Debug, Deserialize, Serialize)]
pub struct BridgeDomain {
    pub slug: String,
    pub label: String,
    pub summary: String,
    pub statutes: usize,
    pub chains: usize,
    pub candidates: usize,
    pub lean_theorems: usize,
    #[serde(default)]
    pub exams: Vec<String>,
    #[serde(default)]
    pub key_laws: Vec<String>,
    pub url: String,
}

#[derive(Clone, Debug, Deserialize, Serialize)]
pub struct BridgeExam {
    pub name: String,
    #[serde(default)]
    pub domains: Vec<String>,
    pub statutes: usize,
    pub url: String,
}

#[derive(Clone, Debug, Deserialize, Serialize)]
pub struct BridgeChain {
    pub id: String,
    pub law_name: String,
    pub key_label: String,
    pub domain: String,
    pub bound_label: String,
    pub upper_node_id: String,
    pub quote: String,
    pub dots_total: usize,
    pub inside_count: usize,
    pub outside_count: usize,
    pub lean_module: String,
    pub url: String,
}

#[derive(Clone, Debug, Deserialize, Serialize)]
pub struct BridgeLeanLib {
    pub lib: String,
    pub modules: usize,
    pub theorems: usize,
}

#[derive(Clone, Debug, Deserialize, Serialize)]
pub struct DelegationBridge {
    pub schema: String,
    pub sister_name: String,
    pub sister_url: String,
    pub sister_repo: String,
    #[serde(default)]
    pub lean_toolchain: String,
    pub totals: BridgeTotals,
    #[serde(default)]
    pub domains: Vec<BridgeDomain>,
    #[serde(default)]
    pub exams: Vec<BridgeExam>,
    #[serde(default)]
    pub top_chains: Vec<BridgeChain>,
    #[serde(default)]
    pub lean_libraries: Vec<BridgeLeanLib>,
}

pub fn load(r: &mut Reader, c: &Config) -> Result<Option<DelegationBridge>> {
    let Some(rel) = &c.delegation_bridge else {
        return Ok(None);
    };
    let path = Path::new(rel);
    let data: DelegationBridge = r.json(path)?;
    Ok(Some(data))
}
