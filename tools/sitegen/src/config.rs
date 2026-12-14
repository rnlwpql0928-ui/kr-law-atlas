use crate::{Reader, Result};
use serde::Deserialize;
use std::{collections::BTreeMap, path::PathBuf};
#[derive(Deserialize)]
pub struct Config {
    pub schema: String,
    pub site_title: String,
    pub notice: String,
    pub jurisdiction: PathBuf,
    #[serde(default)]
    pub lg_codes_csv: Option<PathBuf>,
    pub graph_roots: Vec<PathBuf>,
    pub breadth_roots: Vec<PathBuf>,
    #[serde(default)]
    pub breadth_summary: Option<PathBuf>,
    pub breadth_faults: Option<PathBuf>,
    #[serde(default)]
    pub ordinance_summary: Option<PathBuf>,
    #[serde(default)]
    pub ordinance_index: Option<PathBuf>,
    #[serde(default)]
    pub ordinance_faults: Option<PathBuf>,
    pub lean_root: PathBuf,
    #[serde(default)]
    pub lean_entry: Option<PathBuf>,
    pub lean_sources: PathBuf,
    pub progress_csv: PathBuf,
    pub cases_dir: PathBuf,
    pub out_dir: PathBuf,
    #[serde(default)]
    pub delegation_bridge: Option<PathBuf>,
    pub repo_url: Option<String>,
    pub laws: BTreeMap<String, LawConfig>,
    pub review_type_labels: BTreeMap<String, String>,
    pub status_labels: BTreeMap<String, String>,
}
#[derive(Deserialize)]
pub struct LawConfig {
    pub short: Option<String>,
    pub aliases: Vec<String>,
    pub field: String,
}
#[derive(Deserialize)]
pub struct Column {
    pub key: String,
    pub label: String,
    #[serde(default)]
    pub tiers: Vec<String>,
    #[serde(default)]
    pub kind_names: Vec<String>,
    #[serde(default)]
    pub group_by: Option<String>,
}
#[derive(Deserialize)]
pub struct Jurisdiction {
    pub schema: String,
    pub columns: Vec<Column>,
    pub outside_column: Column,
    pub notice_column: String,
    pub subitem_letters: Vec<String>,
}
impl Jurisdiction {
    pub fn column(&self, tier: &str, kind: &str) -> Option<&str> {
        self.columns
            .iter()
            .find(|c| c.tiers.iter().any(|x| x == tier) || c.kind_names.iter().any(|x| x == kind))
            .map(|c| c.key.as_str())
    }
    pub fn order(&self, key: &str) -> usize {
        self.columns
            .iter()
            .position(|c| c.key == key)
            .unwrap_or(self.columns.len())
    }
    pub fn label(&self, key: &str) -> &str {
        self.columns
            .iter()
            .chain(std::iter::once(&self.outside_column))
            .find(|c| c.key == key)
            .map_or("", |c| c.label.as_str())
    }
    pub fn groups_municipalities(&self, key: &str) -> bool {
        self.columns
            .iter()
            .chain(std::iter::once(&self.outside_column))
            .any(|c| c.key == key && c.group_by.as_deref() == Some("municipality"))
    }
}
#[derive(Clone, Debug)]
pub struct LgCode {
    pub lg_code: String,
    pub full_name: String,
    pub parent_code: String,
    pub parent_name: String,
}
#[derive(Default)]
pub struct LgCodes {
    by_code: BTreeMap<String, LgCode>,
}
impl LgCodes {
    pub fn load(r: &mut Reader, c: &Config) -> Result<Self> {
        let mut codes = Self::default();
        let Some(csv) = &c.lg_codes_csv else {
            return Ok(codes);
        };
        let path = r.checked_path(csv)?;
        let text = r.text(&path)?;
        for (i, line) in text.trim_start_matches('\u{feff}').lines().enumerate() {
            if line.trim().is_empty() {
                continue;
            }
            if i == 0 && line.starts_with("lg_code,") {
                continue;
            }
            let fields = line.split(',').map(str::trim).collect::<Vec<_>>();
            if fields.len() < 6 || fields[..6].iter().any(|s| s.is_empty()) {
                return Err(r.fail(&path, i + 1, "지자체 코드 CSV 필드 오류"));
            }
            let entry = LgCode {
                lg_code: fields[0].into(),
                full_name: fields[2].into(),
                parent_code: fields[4].into(),
                parent_name: fields[5].into(),
            };
            if codes.by_code.insert(entry.lg_code.clone(), entry).is_some() {
                return Err(r.fail(&path, i + 1, "지자체 코드 중복"));
            }
        }
        Ok(codes)
    }
    pub fn by_code(&self, code: &str) -> Option<&LgCode> {
        self.by_code.get(code)
    }
    pub fn by_full_name(&self, name: &str) -> Option<&LgCode> {
        self.by_code.values().find(|entry| entry.full_name == name)
    }
}
pub fn load(r: &mut Reader, config: PathBuf) -> Result<(Config, Jurisdiction)> {
    let path = r.checked_path(&config)?;
    let c: Config = r.json(&path)?;
    if c.schema != "law-atlas.sitegen.config.v1" {
        return Err(r.fail(&path, 1, "설정 schema 오류"));
    }
    for input in c
        .graph_roots
        .iter()
        .chain(&c.breadth_roots)
        .chain(c.breadth_summary.iter())
        .chain(c.breadth_faults.iter())
        .chain(c.ordinance_summary.iter())
        .chain(c.ordinance_index.iter())
        .chain(c.ordinance_faults.iter())
        .chain(c.lg_codes_csv.iter())
        .chain(c.lean_entry.iter())
        .chain([
            &c.jurisdiction,
            &c.lean_root,
            &c.lean_sources,
            &c.progress_csv,
            &c.cases_dir,
        ])
    {
        r.checked_path(input)?;
    }
    let path = r.root.join(&c.jurisdiction);
    let j: Jurisdiction = r.json(&path)?;
    if j.schema != "law-atlas.jurisdiction.v1" {
        return Err(r.fail(&path, 1, "관할 schema 오류"));
    }
    Ok((c, j))
}
