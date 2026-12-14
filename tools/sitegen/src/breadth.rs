use crate::{
    Reader, Result,
    config::{Config, LgCodes},
    html::official_source,
};
use serde::{Deserialize, Serialize};
use serde_json::Value;
use std::{collections::BTreeMap, path::Path};

#[derive(Deserialize)]
pub struct BreadthSummary {
    pub laws: usize,
    pub articles: usize,
    pub places: usize,
    pub refs_total: usize,
    pub refs_ok: usize,
    #[serde(default)]
    pub refs_fault: usize,
    #[serde(default)]
    pub refs_unresolved: usize,
    #[serde(default)]
    pub faults: usize,
    #[serde(default)]
    pub as_of: String,
    #[serde(default)]
    pub fetched_on: String,
    #[serde(default)]
    pub by_method: BTreeMap<String, usize>,
    #[serde(default)]
    pub by_family: BTreeMap<String, FamilyCount>,
    #[serde(default)]
    pub by_kind: BTreeMap<String, KindCount>,
    #[serde(default)]
    pub by_tier: BTreeMap<String, TierCount>,
    #[serde(default)]
    pub top_laws: Vec<TopLaw>,
}

#[derive(Deserialize, Serialize)]
pub struct FamilyCount {
    pub total: usize,
    pub proof: usize,
    pub machine: usize,
}

#[derive(Deserialize, Serialize)]
pub struct KindCount {
    pub family: String,
    pub total: usize,
    pub proof: usize,
    pub machine: usize,
}

#[derive(Deserialize, Serialize)]
pub struct TierCount {
    pub laws: usize,
    pub faults: usize,
}

#[derive(Deserialize)]
pub struct TopLaw {
    pub law_id: String,
    pub law_name: String,
    #[serde(default)]
    pub law_kind: String,
    pub count: usize,
}

#[derive(Deserialize, PartialEq, Eq, PartialOrd, Ord)]
pub struct BreadthFault {
    pub id: String,
    pub family: String,
    pub kind: String,
    pub method: String,
    pub law_id: String,
    pub law_name: String,
    #[serde(default)]
    pub law_kind: String,
    pub site: String,
    #[serde(default)]
    pub site_label: String,
    #[serde(default)]
    pub target: Option<String>,
    #[serde(default)]
    pub target_label: Option<String>,
    #[serde(default)]
    pub evidence: String,
    #[serde(default)]
    pub words: String,
    #[serde(default)]
    pub source_url: String,
}

#[derive(Deserialize)]
pub struct OrdinanceSummary {
    pub ordinances: usize,
    #[serde(default)]
    pub regions_covered: usize,
    pub articles: usize,
    pub places: usize,
    pub refs_total: usize,
    pub refs_ok: usize,
    #[serde(default)]
    pub refs_ok_central: usize,
    #[serde(default)]
    pub refs_ok_internal: usize,
    #[serde(default)]
    pub refs_unresolved: usize,
    #[serde(default)]
    pub faults: usize,
    #[serde(default)]
    pub as_of: String,
    #[serde(default)]
    pub by_family: BTreeMap<String, usize>,
    #[serde(default)]
    pub by_kind: BTreeMap<String, usize>,
    #[serde(default)]
    pub by_method: BTreeMap<String, usize>,
}

#[derive(Deserialize)]
struct RawOrdinanceRow {
    id: String,
    #[serde(default)]
    lg_code: String,
    #[serde(default)]
    ordin_id: String,
    ordin_name: String,
    #[serde(default)]
    ef_yd: String,
    #[serde(default)]
    region: String,
    #[serde(default)]
    articles: usize,
    #[serde(default)]
    places: usize,
    #[serde(default)]
    proved_refs: usize,
    #[serde(default)]
    faults: usize,
    #[serde(default)]
    source_url: String,
}

pub struct OrdinanceIndexRow {
    pub id: String,
    pub lg_code: String,
    pub ordin_id: String,
    pub ordin_name: String,
    pub ef_yd: String,
    pub municipality: String,
    pub region_code: String,
    pub region: String,
    pub articles: usize,
    pub places: usize,
    pub proved_refs: usize,
    pub faults: usize,
    pub source_url: String,
}

#[derive(Deserialize, PartialEq, Eq, PartialOrd, Ord)]
pub struct OrdinanceFault {
    pub id: String,
    pub family: String,
    pub kind: String,
    pub method: String,
    #[serde(default)]
    pub lg_code: String,
    #[serde(default)]
    pub ordin_id: String,
    pub ordin_name: String,
    #[serde(default)]
    pub region: String,
    pub site: String,
    #[serde(default)]
    pub target: Option<String>,
    #[serde(default)]
    pub target_law_name: Option<String>,
    #[serde(default)]
    pub evidence: String,
    #[serde(default)]
    pub words: String,
    #[serde(default)]
    pub source_url: String,
}

#[derive(Default)]
pub struct BreadthData {
    pub summary: Option<BreadthSummary>,
    pub fault_total: usize,
    pub preview: Vec<BreadthFault>,
    pub ordin_summary: Option<OrdinanceSummary>,
    pub ordinances: Vec<OrdinanceIndexRow>,
    pub ordin_fault_total: usize,
    pub ordin_preview: Vec<OrdinanceFault>,
}

impl BreadthData {
    pub fn has_page(&self) -> bool {
        self.summary.is_some() || self.ordin_summary.is_some()
    }
}

fn is_sample_flag(v: &Value) -> bool {
    match v {
        Value::Bool(b) => *b,
        Value::Null => false,
        Value::Number(n) => {
            n.as_i64() != Some(0) && n.as_u64() != Some(0) && n.as_f64() != Some(0.0)
        }
        Value::String(s) => !matches!(
            s.trim().to_ascii_lowercase().as_str(),
            "" | "false" | "0" | "no" | "off"
        ),
        _ => true,
    }
}

fn sample(v: &Value) -> bool {
    match v {
        Value::Object(m) => m.get("sample").is_some_and(is_sample_flag) || m.values().any(sample),
        Value::Array(a) => a.iter().any(sample),
        _ => false,
    }
}

fn checked<T: serde::de::DeserializeOwned>(
    r: &Reader,
    path: &Path,
    line: usize,
    v: Value,
) -> Result<T> {
    if sample(&v) {
        return Err(r.fail(path, line, "표본 결함 자료(sample: true)"));
    }
    if !v.is_object() {
        return Err(r.fail(path, line, "넓이 층 JSON 자료 오류: 객체가 아님"));
    }
    serde_json::from_value(v)
        .map_err(|e| r.fail(path, line, format!("넓이 층 JSON 자료 오류: {e}")))
}

fn load_jsonl_or_array<T: serde::de::DeserializeOwned>(
    r: &mut Reader,
    path: &Path,
) -> Result<Vec<T>> {
    let text = r.text(path)?;
    let text = text.trim_start_matches('\u{feff}');
    let rows = text
        .lines()
        .enumerate()
        .filter(|(_, line)| !line.trim().is_empty())
        .map(|(i, line)| {
            let v = serde_json::from_str(line)
                .map_err(|e| r.fail(path, i + 1, format!("결함 JSON 오류: {e}")))?;
            checked(r, path, i + 1, v)
        })
        .collect::<Result<Vec<_>>>();
    match rows {
        Ok(rows) => Ok(rows),
        Err(error) => match serde_json::from_str::<Value>(text) {
            Ok(v) if sample(&v) => Err(r.fail(path, 1, "표본 결함 자료(sample: true)")),
            Ok(Value::Array(rows)) => rows.into_iter().map(|v| checked(r, path, 1, v)).collect(),
            _ => Err(error),
        },
    }
}

pub fn load(
    r: &mut Reader,
    c: &Config,
    lg_codes: &LgCodes,
    warnings: &mut Vec<String>,
) -> Result<BreadthData> {
    let mut data = BreadthData::default();
    if let Some(path) = &c.breadth_summary {
        let path = r.checked_path(path)?;
        let v: Value = r.json(&path)?;
        data.summary = Some(checked(r, &path, 1, v)?);
    }
    if let Some(path) = &c.breadth_faults {
        let path = r.checked_path(path)?;
        let mut rows: Vec<BreadthFault> = load_jsonl_or_array(r, &path)?;
        data.fault_total = rows.len();
        rows.sort_unstable_by(|a, b| {
            (&a.family, &a.kind, &a.law_id, &a.site, &a.id)
                .cmp(&(&b.family, &b.kind, &b.law_id, &b.site, &b.id))
                .then_with(|| a.cmp(b))
        });
        rows.truncate(50);
        for row in &rows {
            if !official_source(&row.source_url) {
                warnings.push(format!("허용되지 않은 출처 주소: 넓이 층 {}", row.id));
            }
        }
        data.preview = rows;
        if let Some(summary) = &data.summary
            && summary.faults != data.fault_total
        {
            warnings.push(format!(
                "넓이 층 건수 불일치: summary {}건, faults {}건",
                summary.faults, data.fault_total
            ));
        }
    }
    if let Some(path) = &c.ordinance_summary {
        let path = r.checked_path(path)?;
        let v: Value = r.json(&path)?;
        data.ordin_summary = Some(checked(r, &path, 1, v)?);
    }
    if let Some(path) = &c.ordinance_index {
        let path = r.checked_path(path)?;
        let raw_rows: Vec<RawOrdinanceRow> = load_jsonl_or_array(r, &path)?;
        let mut rows = raw_rows
            .into_iter()
            .map(|row| {
                let lg = row.lg_code.trim();
                let reg_text = row.region.trim();
                let resolved = lg_codes
                    .by_code(lg)
                    .or_else(|| lg_codes.by_full_name(reg_text));
                let (lg_code, municipality, region_code, region) = match resolved {
                    Some(entry) => (
                        entry.lg_code.clone(),
                        entry.full_name.clone(),
                        entry.parent_code.clone(),
                        entry.parent_name.clone(),
                    ),
                    None => (
                        if lg.is_empty() {
                            "0000000".to_owned()
                        } else {
                            lg.to_owned()
                        },
                        if reg_text.is_empty() {
                            "지자체 미분류".to_owned()
                        } else {
                            reg_text.to_owned()
                        },
                        "0000000".to_owned(),
                        "지역 미분류".to_owned(),
                    ),
                };
                if !official_source(&row.source_url) {
                    warnings.push(format!("허용되지 않은 출처 주소: 자치법규 {}", row.id));
                }
                OrdinanceIndexRow {
                    id: row.id,
                    lg_code,
                    ordin_id: row.ordin_id,
                    ordin_name: row.ordin_name,
                    ef_yd: row.ef_yd,
                    municipality,
                    region_code,
                    region,
                    articles: row.articles,
                    places: row.places,
                    proved_refs: row.proved_refs,
                    faults: row.faults,
                    source_url: row.source_url,
                }
            })
            .collect::<Vec<_>>();
        rows.sort_by(|a, b| {
            (
                &a.region_code,
                &a.region,
                &a.lg_code,
                &a.municipality,
                &a.ordin_name,
                &a.id,
            )
                .cmp(&(
                    &b.region_code,
                    &b.region,
                    &b.lg_code,
                    &b.municipality,
                    &b.ordin_name,
                    &b.id,
                ))
        });
        data.ordinances = rows;
    }
    if let Some(path) = &c.ordinance_faults {
        let path = r.checked_path(path)?;
        let mut rows: Vec<OrdinanceFault> = load_jsonl_or_array(r, &path)?;
        data.ordin_fault_total = rows.len();
        rows.sort_unstable_by(|a, b| {
            (&a.family, &a.kind, &a.lg_code, &a.ordin_id, &a.site, &a.id)
                .cmp(&(&b.family, &b.kind, &b.lg_code, &b.ordin_id, &b.site, &b.id))
                .then_with(|| a.cmp(b))
        });
        rows.truncate(50);
        for row in &rows {
            if !official_source(&row.source_url) {
                warnings.push(format!("허용되지 않은 출처 주소: 자치법규 후보 {}", row.id));
            }
        }
        data.ordin_preview = rows;
        if let Some(summary) = &data.ordin_summary
            && summary.faults != data.ordin_fault_total
        {
            warnings.push(format!(
                "자치법규 건수 불일치: summary {}건, faults {}건",
                summary.faults, data.ordin_fault_total
            ));
        }
    }
    Ok(data)
}

pub fn family_label(family: &str) -> &str {
    match family {
        "reference" => "참조",
        "numbering" => "번호",
        "wording" => "문구",
        "outdated" => "경과·옛 이름",
        "logic" => "논리",
        _ => family,
    }
}

pub fn kind_label(kind: &str) -> &str {
    match kind {
        "delegationGap" => "위임 공백 후보",
        "danglingRef" => "끊긴 참조 후보",
        "wrongLevel" => "자리 단계 불일치 후보",
        "refToInactive" => "삭제·시행 전 참조 후보",
        "expired" => "기한 경과 후보",
        "basisGap" => "근거 위임 공백 후보",
        "staleName" => "옛 법령명 후보",
        "designationGap" => "번호 건너뜀 후보",
        "duplicateDesignation" => "중복 번호 후보",
        "missingList" => "목록 누락 후보",
        "figureSlip" => "수치 표기 후보",
        _ => kind,
    }
}

pub fn method_label(method: &str) -> &str {
    match method {
        "proof" => "증명 검사",
        "machine" => "기계 검사",
        _ => method,
    }
}
