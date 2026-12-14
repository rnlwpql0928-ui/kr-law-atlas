use serde::{Deserialize, Serialize};
use serde_json::{Value, json};
use sha2::{Digest, Sha256};
use std::{collections::BTreeSet, time::Duration};

pub mod files;
pub mod runner;

pub type Result<T> = std::result::Result<T, Box<dyn std::error::Error>>;
pub const SCHEMA: &str = "law-atlas.upstream.v1";
pub const DEFAULT_ENDPOINT: &str = "https://www.law.go.kr/lawmcp";

fn fail<T>(message: impl Into<String>) -> Result<T> {
    Err(message.into().into())
}

fn digits(s: &str) -> bool {
    !s.is_empty() && s.bytes().all(|b| b.is_ascii_digit())
}

pub fn validate_id(s: &str) -> Result<()> {
    if digits(s) {
        Ok(())
    } else {
        fail("law_id must contain only ASCII digits")
    }
}

pub fn sha256(bytes: &[u8]) -> String {
    format!("{:x}", Sha256::digest(bytes))
}

fn scalar(v: &Value) -> Option<String> {
    match v {
        Value::String(s) => Some(s.clone()),
        Value::Number(n) if n.is_u64() => Some(n.to_string()),
        _ => None,
    }
}

fn field(v: &Value, key: &str) -> Result<String> {
    scalar(&v[key]).ok_or_else(|| format!("missing/invalid {key}").into())
}

fn count(v: &Value, key: &str) -> Result<usize> {
    Ok(field(v, key)?.parse()?)
}

fn array<'a>(v: &'a Value, key: &str) -> Result<&'a Vec<Value>> {
    v[key]
        .as_array()
        .ok_or_else(|| format!("missing/invalid {key} array").into())
}

#[derive(Debug, Clone, PartialEq, Eq, PartialOrd, Ord)]
pub struct Number {
    pub no: u64,
    pub branch: Option<u64>,
}

impl Number {
    fn parse(s: &str) -> Result<Self> {
        let (a, b) = match s.split_once('의') {
            Some((a, b)) => (a, Some(b)),
            None => (s, None),
        };
        if !digits(a) || b.is_some_and(|x| !digits(x)) {
            return fail(format!("invalid number: {s}"));
        }
        let no = a.parse()?;
        let branch = b.map(str::parse).transpose()?;
        if no == 0 || branch == Some(0) {
            return fail(format!("invalid zero number: {s}"));
        }
        Ok(Self { no, branch })
    }

    pub fn article(label: &str) -> Result<Self> {
        let (no, rest) = label
            .trim()
            .strip_prefix('제')
            .and_then(|s| s.split_once('조'))
            .ok_or("invalid article label")?;
        if rest.is_empty() {
            Self::parse(no)
        } else if rest.starts_with('의') {
            Self::parse(&format!("{no}{rest}"))
        } else {
            fail(format!("invalid article label: {label}"))
        }
    }

    pub fn form(label: &str) -> Result<Self> {
        Self::parse(
            label
                .trim()
                .strip_prefix("별표")
                .ok_or("invalid form label")?
                .trim(),
        )
    }

    pub fn stem(&self) -> String {
        match self.branch {
            Some(b) => format!("{}_{b}", self.no),
            None => self.no.to_string(),
        }
    }

    pub fn api_no(&self) -> String {
        self.stem().replace('_', "의")
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Request {
    pub path: String,
    pub tool: &'static str,
    pub arguments: Value,
}

impl Request {
    fn new(path: impl Into<String>, tool: &'static str, arguments: Value) -> Self {
        Self {
            path: path.into(),
            tool,
            arguments,
        }
    }

    pub fn info(law_id: &str) -> Self {
        Self::new("law_info.json", "get_law_info", json!({"law_id": law_id}))
    }

    pub fn rpc(&self, id: u64) -> Value {
        json!({"jsonrpc":"2.0","id":id,"method":"tools/call",
               "params":{"name":self.tool,"arguments":self.arguments}})
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Info {
    pub law_id: String,
    pub law_name: String,
    pub kind_name: String,
    pub mst: String,
    pub ef_yd: String,
    pub promulgated: String,
    pub promulgation_no: String,
    pub server_version: Option<String>,
}

impl Info {
    pub fn parse(law_id: &str, response: &Response) -> Result<Self> {
        if response.is_error {
            return fail("get_law_info isError");
        }
        let v = &response.body;
        let current = &v["현행_시행본"];
        let info = Self {
            law_id: field(v, "법령ID")?,
            law_name: field(v, "법령명")?,
            kind_name: field(v, "법종구분")?,
            mst: field(current, "mst")?,
            ef_yd: field(current, "ef_yd")?,
            promulgated: field(current, "공포일자")?,
            promulgation_no: field(current, "공포번호")?,
            server_version: response.server_version.clone(),
        };
        if info.law_id != law_id
            || !digits(&info.mst)
            || !digits(&info.ef_yd)
            || info.ef_yd.len() != 8
            || info.law_name.is_empty()
            || info.kind_name.is_empty()
        {
            return fail("invalid law_info identity");
        }
        Ok(info)
    }

    pub fn version_dir(&self) -> String {
        format!("{}_{}", self.mst, self.ef_yd)
    }

    fn pinned(&self) -> Value {
        json!({"mst": self.mst, "ef_yd": self.ef_yd})
    }
}

#[derive(Debug)]
pub struct Response {
    pub body: Value,
    pub is_error: bool,
    pub server_version: Option<String>,
}

impl Response {
    pub fn decode(bytes: &[u8], request: &Request) -> Result<Self> {
        let envelope: Value = serde_json::from_slice(bytes)?;
        if envelope["jsonrpc"] != "2.0" || envelope.get("error").is_some() {
            return fail(format!("invalid JSON-RPC response: {}", request.tool));
        }
        let result = &envelope["result"];
        let text = result["content"][0]["text"]
            .as_str()
            .ok_or("missing result.content[0].text")?;
        let is_error = result["isError"] == true;
        let tolerable = request.tool == "get_three_tier_comparison"
            || (request.tool == "get_attached_form" && request.arguments.get("no").is_some());
        // MCP tool errors may be plain text; only the two specified body tools may retain them.
        let body = match serde_json::from_str::<Value>(text) {
            Ok(v) if v.is_object() => v,
            _ if is_error && tolerable => json!({"안내": text}),
            _ => return fail(format!("invalid tool JSON: {}", request.tool)),
        };
        if is_error && !tolerable {
            return fail(format!("tool isError: {}", request.tool));
        }
        let server_version = scalar(&result["server_version"])
            .or_else(|| scalar(&body["server_version"]))
            .or_else(|| scalar(&envelope["server_version"]));
        Ok(Self {
            body,
            is_error,
            server_version,
        })
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
pub struct FileEntry {
    pub path: String,
    pub tool: String,
    pub arguments: Value,
    pub sha256: String,
    pub bytes: u64,
    pub fetched_at: String,
}

impl FileEntry {
    pub fn new(request: &Request, bytes: &[u8], timestamp: String) -> Self {
        Self {
            path: request.path.clone(),
            tool: request.tool.into(),
            arguments: request.arguments.clone(),
            sha256: sha256(bytes),
            bytes: bytes.len() as u64,
            fetched_at: timestamp,
        }
    }

    pub fn matches(&self, bytes: &[u8]) -> bool {
        self.bytes == bytes.len() as u64 && self.sha256 == sha256(bytes)
    }

    pub fn matches_request(&self, request: &Request) -> bool {
        self.path == request.path
            && self.tool == request.tool
            && self.arguments == request.arguments
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
pub struct Missing {
    pub tool: String,
    pub arguments: Value,
    pub reason: String,
    #[serde(
        rename = "원문PDF",
        alias = "pdf",
        skip_serializing_if = "Option::is_none"
    )]
    pub pdf: Option<String>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct Manifest {
    pub schema: String,
    pub endpoint: String,
    pub server_version: Option<String>,
    pub law_id: String,
    pub law_name: String,
    pub kind_name: String,
    pub mst: String,
    pub ef_yd: String,
    pub promulgated: String,
    pub promulgation_no: String,
    pub article_count: Option<usize>,
    pub started_at: String,
    pub finished_at: Option<String>,
    pub delay_ms: u64,
    pub files: Vec<FileEntry>,
    pub missing: Vec<Missing>,
    pub complete: bool,
}

impl Manifest {
    pub fn new(info: &Info, endpoint: &str, delay_ms: u64, now: String) -> Self {
        Self {
            schema: SCHEMA.into(),
            endpoint: endpoint.into(),
            server_version: info.server_version.clone(),
            law_id: info.law_id.clone(),
            law_name: info.law_name.clone(),
            kind_name: info.kind_name.clone(),
            mst: info.mst.clone(),
            ef_yd: info.ef_yd.clone(),
            promulgated: info.promulgated.clone(),
            promulgation_no: info.promulgation_no.clone(),
            article_count: None,
            started_at: now,
            finished_at: None,
            delay_ms,
            files: Vec::new(),
            missing: Vec::new(),
            complete: false,
        }
    }

    pub fn check_identity(&self, info: &Info, endpoint: &str) -> Result<()> {
        self.check_paths()?;
        if self.schema != SCHEMA
            || self.endpoint != endpoint
            || self.law_id != info.law_id
            || self.law_name != info.law_name
            || self.kind_name != info.kind_name
            || self.mst != info.mst
            || self.ef_yd != info.ef_yd
            || self.promulgated != info.promulgated
            || self.promulgation_no != info.promulgation_no
        {
            return fail("manifest identity differs from law_info/endpoint");
        }
        Ok(())
    }

    pub fn check_paths(&self) -> Result<()> {
        let mut paths = BTreeSet::new();
        for f in &self.files {
            // Only collector-generated relative paths, no absolute path or traversal.
            let safe = f.path.split('/').all(|part| {
                !part.is_empty()
                    && part != "."
                    && part != ".."
                    && part
                        .bytes()
                        .all(|b| b.is_ascii_alphanumeric() || b"._-".contains(&b))
            });
            if !safe
                || !f.path.ends_with(".json")
                || f.path == "manifest.json"
                || !paths.insert(f.path.to_ascii_lowercase())
            {
                return fail(format!("unsafe or duplicate manifest path: {}", f.path));
            }
        }
        Ok(())
    }

    pub fn record(&mut self, entry: FileEntry, missing: Option<Missing>, delay_ms: u64) {
        self.complete = false;
        self.finished_at = None;
        self.delay_ms = delay_ms;
        self.missing
            .retain(|m| m.tool != entry.tool || m.arguments != entry.arguments);
        if let Some(m) = missing {
            self.missing.push(m);
        }
        if let Some(existing) = self.files.iter_mut().find(|f| f.path == entry.path) {
            *existing = entry;
        } else {
            self.files.push(entry);
        }
    }

    pub fn finish(&mut self, now: String) {
        self.complete = self.missing.is_empty();
        self.finished_at = Some(now);
    }
}

#[derive(Debug, Default)]
pub struct Assessment {
    pub missing: Option<Missing>,
    pub consecutive_failure: bool,
}

fn missing(
    request: &Request,
    reason: String,
    pdf: Option<String>,
    consecutive_failure: bool,
) -> Assessment {
    Assessment {
        missing: Some(Missing {
            tool: request.tool.into(),
            arguments: request.arguments.clone(),
            reason,
            pdf,
        }),
        consecutive_failure,
    }
}

fn reason(body: &Value, fallback: &str) -> String {
    body["결과"]
        .as_str()
        .or_else(|| body["안내"].as_str())
        .filter(|s| !s.is_empty())
        .unwrap_or(fallback)
        .chars()
        .take(200)
        .collect()
}

pub fn assess(request: &Request, response: &Response, info: &Info) -> Result<Assessment> {
    let b = &response.body;
    match request.tool {
        "get_article" => {
            let branch = request.arguments["branch"].as_str().unwrap_or("");
            if field(b, "법령_시행일자")? != info.ef_yd
                || field(b, "조문번호")? != field(&request.arguments, "no")?
                || field(b, "가지번호")? != branch
                || b.get("법령명_주의").is_some()
            {
                return fail(format!("article identity mismatch: {}", request.path));
            }
        }
        "get_three_tier_comparison" => {
            if response.is_error || b["결과"] == "확인 불가" {
                return Ok(missing(request, reason(b, "isError"), None, true));
            }
            match b["결과"].as_str() {
                Some("있음" | "연결 없음" | "하위법령 조문 없음" | "조 없음") => {}
                _ => return fail(format!("unknown comparison result: {}", request.path)),
            }
        }
        "get_attached_form" if request.arguments.get("no").is_some() => {
            if response.is_error {
                return Ok(missing(request, reason(b, "isError"), None, true));
            }
            let forms = array(b, "별표")?;
            if forms.is_empty() {
                return Ok(missing(request, reason(b, "별표 없음"), None, false));
            }
            for form in forms {
                if let (Some(shown), Some(total)) =
                    (scalar(&form["실린줄수"]), scalar(&form["전체줄수"]))
                {
                    let shown: u64 = shown.parse()?;
                    let total: u64 = total.parse()?;
                    if shown < total {
                        return Ok(missing(
                            request,
                            format!("partial {shown}/{total}"),
                            scalar(&form["원문PDF"]),
                            false,
                        ));
                    }
                }
            }
        }
        _ => {}
    }
    Ok(Assessment::default())
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum Phase {
    Lists(usize),
    Structure,
    Articles(usize),
    Tiers(usize),
    Hierarchy,
    AttachedList,
    Attached(usize),
    Done,
}

pub struct Planner {
    info: Info,
    phase: Phase,
    articles: Vec<Number>,
    forms: Vec<Number>,
    seen: BTreeSet<Number>,
    article_count: Option<usize>,
}

impl Planner {
    pub fn new(info: Info) -> Self {
        Self {
            info,
            phase: Phase::Lists(0),
            articles: Vec::new(),
            forms: Vec::new(),
            seen: BTreeSet::new(),
            article_count: None,
        }
    }

    pub fn article_count(&self) -> Option<usize> {
        self.article_count
    }

    pub fn next(&self) -> Option<Request> {
        let mut a = self.info.pinned();
        Some(match self.phase {
            Phase::Lists(offset) => {
                a["offset"] = json!(offset);
                a["limit"] = json!(100);
                Request::new(format!("article_list_{offset}.json"), "get_article_list", a)
            }
            Phase::Structure => Request::new("structure.json", "get_structure", a),
            Phase::Articles(i) => {
                let n = self.articles.get(i)?;
                a["no"] = json!(n.no);
                if let Some(branch) = n.branch {
                    a["branch"] = json!(branch.to_string());
                }
                Request::new(format!("articles/{}.json", n.stem()), "get_article", a)
            }
            Phase::Tiers(i) => {
                let n = self.articles.get(i)?;
                Request::new(
                    format!("three_tier/{}.json", n.stem()),
                    "get_three_tier_comparison",
                    json!({"mst":self.info.mst,"no":n.api_no()}),
                )
            }
            Phase::Hierarchy => Request::new(
                "hierarchy.json",
                "get_law_hierarchy",
                json!({"mst":self.info.mst}),
            ),
            Phase::AttachedList => Request::new("attached/list.json", "get_attached_form", a),
            Phase::Attached(i) => {
                let n = self.forms.get(i)?;
                a["no"] = json!(n.api_no());
                Request::new(
                    format!("attached/{}.json", n.stem()),
                    "get_attached_form",
                    a,
                )
            }
            Phase::Done => return None,
        })
    }

    fn after_articles(&self) -> Phase {
        if self.info.kind_name == "법률" {
            if self.articles.is_empty() {
                Phase::Hierarchy
            } else {
                Phase::Tiers(0)
            }
        } else {
            Phase::AttachedList
        }
    }

    pub fn advance(&mut self, response: &Response) -> Result<Assessment> {
        let request = self.next().ok_or("planner already complete")?;
        let assessment = assess(&request, response, &self.info)?;
        let b = &response.body;
        self.phase = match self.phase {
            Phase::Lists(offset) => {
                let total = count(b, "조문수")?;
                if self.article_count.is_some_and(|n| n != total) {
                    return fail("article count changed during pagination");
                }
                if b.get("offset").is_some() && count(b, "offset")? != offset {
                    return fail("article list offset mismatch");
                }
                if b.get("시행일자").is_some() && field(b, "시행일자")? != self.info.ef_yd {
                    return fail("article list effective date mismatch");
                }
                let page = array(b, "조문목록")?;
                let end = offset
                    .checked_add(page.len())
                    .ok_or("article offset overflow")?;
                if page.len() > 100 || end > total || (page.is_empty() && end < total) {
                    return fail("invalid article pagination");
                }
                let mut page_seen = BTreeSet::new();
                let mut page_numbers = Vec::with_capacity(page.len());
                for item in page {
                    let n = Number::article(&field(item, "조문")?)?;
                    if self.seen.contains(&n) || !page_seen.insert(n.clone()) {
                        return fail("duplicate article in list");
                    }
                    page_numbers.push(n);
                }
                self.seen.extend(page_seen);
                self.articles.extend(page_numbers);
                self.article_count = Some(total);
                if end == total {
                    Phase::Structure
                } else {
                    Phase::Lists(end)
                }
            }
            Phase::Structure => {
                if self.articles.is_empty() {
                    self.after_articles()
                } else {
                    Phase::Articles(0)
                }
            }
            Phase::Articles(i) => {
                if i + 1 == self.articles.len() {
                    self.after_articles()
                } else {
                    Phase::Articles(i + 1)
                }
            }
            Phase::Tiers(i) => {
                if i + 1 == self.articles.len() {
                    Phase::Hierarchy
                } else {
                    Phase::Tiers(i + 1)
                }
            }
            Phase::Hierarchy => Phase::AttachedList,
            Phase::AttachedList => {
                let mut seen = BTreeSet::new();
                let mut forms = Vec::new();
                if let Some(list) = b["별표목록"].as_array() {
                    for item in list {
                        if item["삭제"] == true {
                            continue;
                        }
                        let n = Number::form(&field(item, "별표")?)?;
                        if !seen.insert(n.clone()) {
                            return fail("duplicate attached form");
                        }
                        forms.push(n);
                    }
                } else if !b["별표"].as_array().is_some_and(Vec::is_empty) {
                    return fail("invalid attached list");
                }
                self.forms = forms;
                if self.forms.is_empty() {
                    Phase::Done
                } else {
                    Phase::Attached(0)
                }
            }
            Phase::Attached(i) => {
                if i + 1 == self.forms.len() {
                    Phase::Done
                } else {
                    Phase::Attached(i + 1)
                }
            }
            Phase::Done => return fail("planner already complete"),
        };
        Ok(assessment)
    }
}

pub fn remaining_delay(last_end: Option<Duration>, now: Duration, delay: Duration) -> Duration {
    last_end.map_or(Duration::ZERO, |end| {
        delay.saturating_sub(now.saturating_sub(end))
    })
}

pub fn next_streak(previous: u8, failure: bool) -> u8 {
    if failure {
        previous.saturating_add(1)
    } else {
        0
    }
}

// SystemTime supplies Unix seconds; add nine hours for Korea Standard Time.
pub fn kst_timestamp(unix_seconds: u64) -> Result<String> {
    let local = unix_seconds
        .checked_add(9 * 3600)
        .ok_or("timestamp overflow")?;
    let mut days = local / 86400;
    let seconds = local % 86400;
    let mut year = 1970_u64;
    let leap = |y: u64| y.is_multiple_of(4) && (!y.is_multiple_of(100) || y.is_multiple_of(400));
    if days > 2_932_896 {
        return fail("timestamp exceeds year 9999");
    }
    loop {
        let len = if leap(year) { 366 } else { 365 };
        if days < len {
            break;
        }
        days -= len;
        year += 1;
    }
    let lengths = [
        31,
        if leap(year) { 29 } else { 28 },
        31,
        30,
        31,
        30,
        31,
        31,
        30,
        31,
        30,
        31,
    ];
    let mut month = 1;
    for len in lengths {
        if days < len {
            break;
        }
        days -= len;
        month += 1;
    }
    Ok(format!(
        "{year:04}-{month:02}-{:02}T{:02}:{:02}:{:02}+09:00",
        days + 1,
        seconds / 3600,
        seconds / 60 % 60,
        seconds % 60
    ))
}
