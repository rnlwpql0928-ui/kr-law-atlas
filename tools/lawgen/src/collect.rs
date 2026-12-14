use crate::{
    Result, atomic_write, compare::mcp_payload, digits, kind_code, sha256, write_json, write_jsonl,
};
use serde_json::{Value, json};
use std::{
    collections::{BTreeMap, BTreeSet},
    fs::{self, File, OpenOptions},
    io::{ErrorKind, Read, Seek, SeekFrom, Write},
    path::{Path, PathBuf},
    time::{Duration, Instant, SystemTime, UNIX_EPOCH},
};
use ureq::tls::{TlsConfig, TlsProvider};

const MCP: &str = "https://www.law.go.kr/lawmcp";
const WEB: &str = "https://www.law.go.kr/LSW/lsInfoR.do";
const QUERIES: &str = "법,령,규칙,규정,직제,헌법,특례,기준,준칙,요령,조치,명령,규약";
const BACKOFF: [u64; 3] = [5, 15, 45];

pub trait Clock {
    fn monotonic(&self) -> Duration;
    fn timestamp(&self) -> Result<String>;
    fn sleep(&mut self, d: Duration);
}

pub struct RealClock(Instant);

impl Default for RealClock {
    fn default() -> Self {
        Self(Instant::now())
    }
}

impl Clock for RealClock {
    fn monotonic(&self) -> Duration {
        self.0.elapsed()
    }
    fn timestamp(&self) -> Result<String> {
        kst_timestamp(SystemTime::now().duration_since(UNIX_EPOCH)?.as_secs())
    }
    fn sleep(&mut self, d: Duration) {
        std::thread::sleep(d);
    }
}

// Based on lawfetch's UTC+09:00 conversion; no timezone database is needed.
fn kst_timestamp(seconds: u64) -> Result<String> {
    let local = seconds.checked_add(9 * 3600).ok_or("timestamp overflow")?;
    let mut days = local / 86400;
    if days > 2_932_896 {
        return Err("timestamp exceeds year 9999".into());
    }
    let mut year = 1970_u64;
    let leap = |y: u64| y.is_multiple_of(4) && (!y.is_multiple_of(100) || y.is_multiple_of(400));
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
    let sec = local % 86400;
    Ok(format!(
        "{year:04}-{month:02}-{:02}T{:02}:{:02}:{:02}+09:00",
        days + 1,
        sec / 3600,
        sec / 60 % 60,
        sec % 60
    ))
}

#[derive(Debug, Clone)]
pub struct Response {
    pub status: u16,
    pub body: Vec<u8>,
}

#[derive(Debug, Clone)]
pub struct Request {
    pub kind: String,
    pub target: Value,
    pub url: String,
    pub tool: Option<String>,
    pub arguments: Value,
    pub path: PathBuf,
}

impl Request {
    pub fn web(mst: &str, ef: &str) -> Result<Self> {
        validate_version(mst, ef)?;
        Ok(Self {
            kind: "web".into(),
            target: json!({"mst":mst,"ef_yd":ef}),
            url: format!("{WEB}?lsiSeq={mst}&efYd={ef}"),
            tool: None,
            arguments: Value::Null,
            path: format!("web/{mst}_{ef}.html").into(),
        })
    }
    pub fn hier(mst: &str) -> Result<Self> {
        if !digits(mst) {
            return Err("invalid mst".into());
        }
        Ok(Self {
            kind: "hier".into(),
            target: json!({"mst":mst}),
            url: MCP.into(),
            tool: Some("get_law_hierarchy".into()),
            arguments: json!({"mst":mst}),
            path: format!("hierarchy/{mst}.json").into(),
        })
    }
    pub fn list(query: &str, index: usize, page: usize) -> Self {
        Self {
            kind: "list".into(),
            target: json!({"query":query,"query_index":index,"page":page}),
            url: MCP.into(),
            tool: Some("search_law_name".into()),
            arguments: json!({"query":query,"display":1000,"page":page}),
            path: format!("list/q{index}_p{page}.json").into(),
        }
    }
    fn key(&self) -> String {
        format!("{}:{}", self.kind, self.target)
    }
    fn rpc(&self, id: u64) -> Value {
        json!({"jsonrpc":"2.0","id":id,"method":"tools/call","params":{"name":self.tool,"arguments":self.arguments}})
    }
}

pub trait Transport {
    fn request(&mut self, request: &Request, id: u64) -> Result<Response>;
}

pub struct Http(ureq::Agent);

impl Http {
    pub fn new(timeout: u64) -> Result<Self> {
        if timeout == 0 {
            return Err("timeout-s must be positive".into());
        }
        let config = ureq::Agent::config_builder()
            .tls_config(
                TlsConfig::builder()
                    .provider(TlsProvider::NativeTls)
                    .build(),
            )
            .timeout_global(Some(Duration::from_secs(timeout)))
            .http_status_as_error(false)
            .max_redirects(0)
            .proxy(None)
            .build();
        Ok(Self(config.new_agent()))
    }
}

impl Transport for Http {
    fn request(&mut self, r: &Request, id: u64) -> Result<Response> {
        let mut resp = if r.tool.is_some() {
            let body = serde_json::to_vec(&r.rpc(id))?;
            self.0
                .post(&r.url)
                .header("Content-Type", "application/json")
                .header("Accept", "application/json, text/event-stream")
                .send(body.as_slice())?
        } else {
            self.0.get(&r.url).header("Accept", "text/html").call()?
        };
        let status = resp.status().as_u16();
        let mut body = Vec::new();
        // Stop on denial headers without waiting for a response body.
        if matches!(status, 403 | 429) {
            return Ok(Response { status, body });
        }
        resp.body_mut().as_reader().read_to_end(&mut body)?;
        Ok(Response { status, body })
    }
}

fn validate_version(mst: &str, ef: &str) -> Result<()> {
    if digits(mst) && ef.len() == 8 && digits(ef) {
        Ok(())
    } else {
        Err("invalid MST/effective date".into())
    }
}

fn scalar(v: &Value) -> Option<String> {
    match v {
        Value::String(s) => Some(s.clone()),
        Value::Number(n) if n.is_u64() => Some(n.to_string()),
        _ => None,
    }
}

fn field(v: &Value, keys: &[&str]) -> String {
    keys.iter().find_map(|k| scalar(&v[*k])).unwrap_or_default()
}

fn list_page(body: &[u8]) -> Result<(usize, Vec<Value>)> {
    let v = mcp_payload(body)?;
    let total = field(&v, &["총건수", "totalCnt", "total_count"]).parse::<usize>()?;
    // 법제처 MCP `search_law_name`의 실제 응답은 `결과` 칸에 행 배열을 둔다(2026-12-10 실측,
    // fixtures/mcp_list/q_beop_d100.json). 나머지 이름은 S1이 짐작한 꼴로 남겨 둔다.
    let rows = ["결과", "법령목록", "법령", "laws", "검색결과"]
        .iter()
        .find_map(|k| v[*k].as_array())
        .ok_or("missing law list array")?
        .clone();
    if rows.len() > 1000 || rows.len() > total || (rows.is_empty() && total > 0) {
        return Err("invalid list page size".into());
    }
    for row in &rows {
        law_row(row)?;
    }
    Ok((total, rows))
}

fn law_row(v: &Value) -> Result<Value> {
    let mst = field(v, &["mst", "MST", "법령일련번호"]);
    let ef = field(v, &["ef_yd", "시행일자", "시행일"]);
    validate_version(&mst, &ef)?;
    let name = field(v, &["법령명", "법령명한글"]);
    let kind = field(v, &["법령구분", "법령구분명", "법종구분"]);
    if name.is_empty() || kind.is_empty() {
        return Err("missing law name/kind".into());
    }
    Ok(json!({"mst":mst,"ef_yd":ef,"법령명":name,"법령구분":kind,
        "소관부처":field(v,&["소관부처","소관부처명"]),
        "공포일자":field(v,&["공포일자"]),
        "제개정":field(v,&["제개정","제개정구분명","제개정구분"]),
        "약칭":field(v,&["약칭","법령약칭명"]),"queries":[]}))
}

fn blocked(body: &[u8]) -> bool {
    let s = String::from_utf8_lossy(body).to_lowercase();
    [
        "captcha",
        "too many requests",
        "access denied",
        "rate limit exceeded",
        "request blocked",
        "과다 요청",
        "과다요청",
        "접근이 차단",
        "접근 차단",
        "자동입력방지",
        "자동 입력 방지",
        "비정상적인 접근",
        "요청이 너무 많",
        "서비스 이용이 제한",
    ]
    .iter()
    .any(|x| s.contains(x))
}

fn valid_body(r: &Request, body: &[u8]) -> Result<()> {
    match r.kind.as_str() {
        "web" => {
            let html = std::str::from_utf8(body)?;
            crate::parse::validate_web(
                html,
                r.target["mst"].as_str().ok_or("missing mst")?,
                r.target["ef_yd"].as_str().ok_or("missing ef_yd")?,
            )
        }
        "list" => list_page(body).map(|_| ()),
        "hier" => {
            let payload = mcp_payload(body)?;
            if !payload.is_object() || payload.as_object().is_some_and(|v| v.is_empty()) {
                return Err("invalid hierarchy response".into());
            }
            Ok(())
        }
        "ord_list" | "ord" | "deleg" => crate::ordinance::valid_body(r, body),
        _ => Err("unknown request kind".into()),
    }
}

pub(crate) fn read_optional(path: &Path) -> Result<Option<Vec<u8>>> {
    match fs::read(path) {
        Ok(b) => Ok(Some(b)),
        Err(e) if e.kind() == ErrorKind::NotFound => Ok(None),
        Err(e) => Err(e.into()),
    }
}

fn key_of(v: &Value) -> String {
    format!("{}:{}", v["kind"].as_str().unwrap_or(""), v["target"])
}

fn read_ledger(root: &Path) -> Result<(Vec<Value>, usize)> {
    let Some(bytes) = read_optional(&root.join("ledger.jsonl"))? else {
        return Ok((vec![], 0));
    };
    let mut rows = Vec::new();
    let mut malformed = 0;
    for line in bytes.split(|b| *b == b'\n') {
        if line.iter().all(u8::is_ascii_whitespace) {
            continue;
        }
        match serde_json::from_slice::<Value>(line) {
            Ok(v)
                if v["request_id"].as_u64().is_some()
                    && v["kind"].is_string()
                    && v["target"].is_object() =>
            {
                rows.push(v)
            }
            // A process killed during append can leave a torn record. Retain
            // every original byte; state recovery may reconstruct that record.
            _ => {
                malformed += 1;
                eprintln!("warning: malformed ledger record retained");
            }
        }
    }
    Ok((rows, malformed))
}

fn entry_matches(root: &Path, r: &Request, e: &Value) -> Result<bool> {
    if e["outcome"] != "ok"
        || e["path"].as_str() != r.path.to_str().map(|s| s.replace('\\', "/")).as_deref()
    {
        return Ok(false);
    }
    let Some(bytes) = read_optional(&root.join(&r.path))? else {
        return Ok(false);
    };
    Ok(e["sha256"].as_str() == Some(&sha256(&bytes))
        && e["bytes"].as_u64() == Some(bytes.len() as u64))
}

fn clean_temps(root: &Path) -> Result<()> {
    // Only files owned by the lawgen atomic writer, under known directories.
    for dir in [
        root.to_path_buf(),
        root.join("list"),
        root.join("web"),
        root.join("hierarchy"),
        root.join("ord_list"),
        root.join("ord"),
        root.join("deleg"),
    ] {
        if !dir.is_dir() {
            continue;
        }
        for f in fs::read_dir(&dir)? {
            let f = f?;
            let name = f.file_name();
            let name = name.to_string_lossy();
            if f.file_type()?.is_file() && name.starts_with(".lawgen-") && name.ends_with(".tmp") {
                fs::remove_file(f.path())?;
            }
        }
    }
    Ok(())
}

struct Store {
    root: PathBuf,
    _lock: File,
    rows: Vec<Value>,
    latest: BTreeMap<String, Value>,
    sequence: u64,
    malformed: usize,
}

impl Store {
    fn open(root: &Path) -> Result<Self> {
        fs::create_dir_all(root)?;
        let lock = OpenOptions::new()
            .read(true)
            .write(true)
            .create(true)
            .truncate(false)
            .open(root.join(".lawgen.lock"))?;
        lock.try_lock()
            .map_err(|e| format!("output root locked: {e}"))?;
        clean_temps(root)?;
        let (rows, malformed) = read_ledger(root)?;
        let latest = rows.iter().map(|v| (key_of(v), v.clone())).collect();
        let sequence = rows
            .iter()
            .filter_map(|v| v["request_id"].as_u64())
            .max()
            .unwrap_or(0);
        let mut store = Self {
            root: root.to_owned(),
            _lock: lock,
            rows,
            latest,
            sequence,
            malformed,
        };
        store.recover()?;
        Ok(store)
    }
    fn state(&self, status: &str, target: &Value, entry: Option<&Value>) -> Result<()> {
        write_json(
            &self.root.join("state.json"),
            &json!({"status":status,"target":target,"pending":entry,"sequence":self.sequence}),
        )
    }
    fn append(&mut self, e: Value) -> Result<()> {
        let path = self.root.join("ledger.jsonl");
        let mut f = OpenOptions::new()
            .read(true)
            .create(true)
            .append(true)
            .open(path)?;
        if f.metadata()?.len() != 0 {
            f.seek(SeekFrom::End(-1))?;
            let mut last = [0];
            f.read_exact(&mut last)?;
            if last[0] != b'\n' {
                f.write_all(b"\n")?;
            }
        }
        let mut bytes = serde_json::to_vec(&e)?;
        bytes.push(b'\n');
        f.write_all(&bytes)?;
        f.sync_all()?;
        self.latest.insert(key_of(&e), e.clone());
        self.rows.push(e);
        Ok(())
    }
    fn recover(&mut self) -> Result<()> {
        let Some(bytes) = read_optional(&self.root.join("state.json"))? else {
            return Ok(());
        };
        let state: Value = serde_json::from_slice(&bytes)?;
        self.sequence = self.sequence.max(state["sequence"].as_u64().unwrap_or(0));
        if let Some(pending) = state.get("pending").filter(|v| v.is_object()) {
            let id = pending["request_id"].as_u64();
            if !self.rows.iter().any(|e| e["request_id"].as_u64() == id) {
                let mut entry = pending.clone();
                if state["status"] == "committing" {
                    let path = entry["path"].as_str().ok_or("missing pending path")?;
                    // Never read a path supplied by a modified state outside the root.
                    if !path.split('/').all(|s| {
                        !s.is_empty()
                            && s != "."
                            && s != ".."
                            && s.chars().all(|c| c.is_alphanumeric() || "._-".contains(c))
                    }) {
                        return Err("unsafe pending path".into());
                    }
                    let matches = read_optional(&self.root.join(path))?.is_some_and(|b| {
                        entry["sha256"].as_str() == Some(&sha256(&b))
                            && entry["bytes"].as_u64() == Some(b.len() as u64)
                    });
                    if !matches {
                        entry["outcome"] = json!("error");
                        entry["error"] = json!("interrupted before file publication");
                    }
                } else {
                    entry["outcome"] = json!("error");
                    entry["error"] = json!("interrupted before response recorded");
                }
                self.append(entry)?;
            }
            self.state("recovered", &state["target"], None)?;
        }
        Ok(())
    }
    fn cached(&self, r: &Request) -> Result<Option<Vec<u8>>> {
        if let Some(e) = self.latest.get(&r.key())
            && entry_matches(&self.root, r, e)?
        {
            return read_optional(&self.root.join(&r.path));
        }
        Ok(None)
    }
}

#[derive(Debug)]
pub enum Outcome {
    Data(Vec<u8>),
    Failed,
    Stopped,
}

pub struct Collector<T, C> {
    transport: T,
    clock: C,
    store: Store,
    delay: Duration,
    last_start: Option<Duration>,
    streak: u8,
    stopped: bool,
}

impl<T: Transport, C: Clock> Collector<T, C> {
    pub fn new(root: &Path, delay_ms: u64, transport: T, clock: C) -> Result<Self> {
        if delay_ms < 1000 {
            return Err("--delay-ms must be at least 1000".into());
        }
        Ok(Self {
            transport,
            clock,
            store: Store::open(root)?,
            delay: Duration::from_millis(delay_ms),
            last_start: None,
            streak: 0,
            stopped: false,
        })
    }
    pub fn into_parts(self) -> (T, C) {
        (self.transport, self.clock)
    }
    pub(crate) fn root(&self) -> &Path {
        &self.store.root
    }
    pub(crate) fn set_state(&self, status: &str, target: &Value) -> Result<()> {
        self.store.state(status, target, None)
    }
    pub(crate) fn timestamp(&self) -> Result<String> {
        self.clock.timestamp()
    }
    fn failure(&mut self, target: &Value) -> Result<Outcome> {
        self.streak = self.streak.saturating_add(1);
        if self.streak >= 3 {
            self.stopped = true;
            self.store.state("stopped", target, None)?;
            Ok(Outcome::Stopped)
        } else {
            self.store.state("failed", target, None)?;
            Ok(Outcome::Failed)
        }
    }
    pub fn call(&mut self, r: &Request) -> Result<Outcome> {
        if self.stopped {
            return Ok(Outcome::Stopped);
        }
        if let Some(data) = self.store.cached(r)? {
            self.streak = 0;
            return Ok(Outcome::Data(data));
        }
        for attempt in 1..=4 {
            if let Some(last) = self.last_start {
                let wait = self
                    .delay
                    .saturating_sub(self.clock.monotonic().saturating_sub(last));
                if !wait.is_zero() {
                    self.clock.sleep(wait);
                }
            }
            self.store.sequence += 1;
            let id = self.store.sequence;
            let mut e = json!({"request_id":id,"ts":self.clock.timestamp()?,"kind":r.kind,"target":r.target,
                "url":r.url,"tool":r.tool,"arguments":r.arguments,"path":r.path.to_string_lossy().replace('\\',"/"),
                "attempt":attempt,"http":null,"bytes":null,"sha256":null,"elapsed_ms":null,"outcome":"error","error":null});
            self.store.state("inflight", &r.target, Some(&e))?;
            let started = self.clock.monotonic();
            self.last_start = Some(started);
            let response = self.transport.request(r, id);
            e["elapsed_ms"] =
                json!(self.clock.monotonic().saturating_sub(started).as_millis() as u64);
            let mut transient = false;
            let mut data = None;
            match response {
                Ok(resp) => {
                    e["http"] = json!(resp.status);
                    e["bytes"] = json!(resp.body.len());
                    e["sha256"] = json!(sha256(&resp.body));
                    // 차단 글자 검사는 몸체가 그 종류의 바른 응답이 아닐 때만 한다. 법령 글에는 「접근 차단 조치」
                    // 같은 말이 그대로 나온다(2026-12-11 MST 153871 「대인지뢰 …」 제7조에서 잘못 멈춤).
                    let well_formed = resp.status == 200 && valid_body(r, &resp.body).is_ok();
                    if matches!(resp.status, 403 | 429) || (!well_formed && blocked(&resp.body)) {
                        self.stopped = true;
                        e["outcome"] = json!("stopped");
                        e["error"] = json!("server denial/rate-limit/captcha");
                        self.store.append(e)?;
                        self.store.state("stopped", &r.target, None)?;
                        return Ok(Outcome::Stopped);
                    }
                    if (500..=599).contains(&resp.status) {
                        transient = true;
                        e["error"] = json!(format!("HTTP {}", resp.status));
                    } else if resp.status != 200 {
                        e["error"] = json!(format!("HTTP {}", resp.status));
                    } else if let Err(err) = valid_body(r, &resp.body) {
                        e["outcome"] = json!("invalid");
                        e["error"] = json!(err.to_string());
                    } else {
                        data = Some(resp.body);
                    }
                }
                Err(err) => {
                    transient = true;
                    e["error"] = json!(err.to_string());
                }
            }
            if let Some(data) = data {
                e["outcome"] = json!("ok");
                self.store.state("committing", &r.target, Some(&e))?;
                if let Err(err) = atomic_write(&self.store.root.join(&r.path), &data) {
                    e["outcome"] = json!("error");
                    e["error"] = json!(err.to_string());
                    self.store.append(e)?;
                    self.store.state("error", &r.target, None)?;
                    return Err(err);
                }
                self.store.append(e)?;
                self.store.state("ok", &r.target, None)?;
                self.streak = 0;
                return Ok(Outcome::Data(data));
            }
            if transient && attempt <= 3 {
                e["outcome"] = json!("retry");
                self.store.append(e)?;
                self.store.state("retry", &r.target, None)?;
                self.clock.sleep(Duration::from_secs(BACKOFF[attempt - 1]));
            } else {
                self.store.append(e)?;
                return self.failure(&r.target);
            }
        }
        Err("retry loop exhausted".into())
    }
}

fn read_laws(path: &Path) -> Result<Vec<Value>> {
    let mut rows = Vec::new();
    let mut seen = BTreeSet::new();
    for line in fs::read_to_string(path)?.lines() {
        if line.trim().is_empty() {
            continue;
        }
        let row: Value = serde_json::from_str(line)?;
        let mst = row["mst"].as_str().ok_or("missing mst")?;
        let ef = row["ef_yd"].as_str().ok_or("missing ef_yd")?;
        validate_version(mst, ef)?;
        kind_code(row["법령구분"].as_str().ok_or("missing law kind")?)?;
        if !seen.insert((mst.to_owned(), ef.to_owned())) {
            return Err("duplicate list version".into());
        }
        rows.push(row);
    }
    Ok(rows)
}

fn requests(rows: &[Value], kind: &str) -> Result<Vec<Request>> {
    let mut rs = Vec::new();
    let mut hier = BTreeSet::new();
    for row in rows {
        let mst = row["mst"].as_str().ok_or("missing mst")?;
        let ef = row["ef_yd"].as_str().ok_or("missing ef_yd")?;
        if kind == "web" {
            rs.push(Request::web(mst, ef)?);
        } else if row["법령구분"] == "법률" && hier.insert(mst) {
            rs.push(Request::hier(mst)?);
        }
    }
    Ok(rs)
}

fn snapshot_list(out: &Path, input: &Path) -> Result<Vec<Value>> {
    let rows = read_laws(input)?;
    let bytes = fs::read(input)?;
    let path = out.join("laws.jsonl");
    match read_optional(&path)? {
        Some(old) if old != bytes => return Err("output laws.jsonl differs from input list".into()),
        None => atomic_write(&path, &bytes)?,
        _ => {}
    }
    Ok(rows)
}

pub fn fetch<T: Transport, C: Clock>(
    c: &mut Collector<T, C>,
    list: &Path,
    kind: &str,
    max: Option<usize>,
) -> Result<i32> {
    let rows = snapshot_list(&c.store.root, list)?;
    let rs = requests(&rows, kind)?;
    let mut failures = 0;
    let mut fetched = 0;
    let mut limited = false;
    for r in rs {
        if c.store.cached(&r)?.is_none() {
            if max.is_some_and(|m| fetched >= m) {
                limited = true;
                break;
            }
            fetched += 1;
        }
        match c.call(&r)? {
            Outcome::Data(_) => {}
            Outcome::Failed => failures += 1,
            Outcome::Stopped => return Ok(3),
        }
    }
    c.store.state(
        if failures == 0 && !limited {
            "complete"
        } else {
            "incomplete"
        },
        &json!({"kind":kind,"failures":failures,"limited":limited}),
        None,
    )?;
    Ok(i32::from(failures != 0 || limited))
}

pub fn list<T: Transport, C: Clock>(c: &mut Collector<T, C>, queries: &[String]) -> Result<i32> {
    let config = c.store.root.join("list_config.json");
    let qv = json!(queries);
    if let Some(bytes) = read_optional(&config)? {
        if serde_json::from_slice::<Value>(&bytes)? != qv {
            return Err("query order changed; choose a new output root".into());
        }
    } else {
        write_json(&config, &qv)?;
    }
    let mut merged: BTreeMap<(String, String), Value> = BTreeMap::new();
    let mut query_stats = Vec::new();
    let mut incomplete = false;
    let mut stopped = false;
    for (i, q) in queries.iter().enumerate() {
        let mut page = 1;
        let mut total = None;
        let mut received = 0usize;
        let mut complete = true;
        let mut seen = BTreeSet::new();
        let mut pages = 0;
        loop {
            let r = Request::list(q, i + 1, page);
            let bytes = match c.call(&r)? {
                Outcome::Data(b) => b,
                Outcome::Failed => {
                    complete = false;
                    break;
                }
                Outcome::Stopped => {
                    complete = false;
                    stopped = true;
                    break;
                }
            };
            let (t, rows) = list_page(&bytes)?;
            if total.is_some_and(|n| n != t) || received.saturating_add(rows.len()) > t {
                complete = false;
                break;
            }
            total = Some(t);
            received += rows.len();
            pages += 1;
            for raw in rows {
                let row = law_row(&raw)?;
                let key = (
                    row["mst"].as_str().ok_or("invalid mst")?.to_owned(),
                    row["ef_yd"].as_str().ok_or("invalid ef")?.to_owned(),
                );
                if !seen.insert(key.clone()) {
                    complete = false;
                }
                let e = merged.entry(key).or_insert(row);
                let qs = e["queries"].as_array_mut().ok_or("invalid queries")?;
                if !qs.iter().any(|v| v == q) {
                    qs.push(json!(q));
                }
            }
            if received == t {
                break;
            }
            page += 1;
        }
        incomplete |= !complete;
        query_stats.push(json!({"query":q,"query_index":i+1,"총건수":total,"received":received,"pages":pages,"complete":complete}));
        if stopped {
            break;
        }
    }
    let mut laws = Vec::new();
    let mut excluded = Vec::new();
    let mut kinds = BTreeMap::<String, usize>::new();
    let mut dates = BTreeMap::<String, BTreeSet<String>>::new();
    for ((mst, ef), row) in merged {
        let kind = row["법령구분"].as_str().ok_or("invalid kind")?;
        *kinds.entry(kind.to_owned()).or_default() += 1;
        dates.entry(mst).or_default().insert(ef);
        if kind_code(kind).is_ok() {
            laws.push(row);
        } else {
            excluded.push(row);
        }
    }
    let conflicts: Vec<_> = dates
        .into_iter()
        .filter(|(_, v)| v.len() > 1)
        .map(|(mst, dates)| json!({"code":"mst_multiple_effective_dates","mst":mst,"ef_yd":dates}))
        .collect();
    for rows in [&mut laws, &mut excluded] {
        rows.sort_by(|a, b| {
            let mst = |v: &Value| {
                v["mst"]
                    .as_str()
                    .and_then(|s| s.parse::<u64>().ok())
                    .unwrap_or(0)
            };
            mst(a)
                .cmp(&mst(b))
                .then_with(|| a["mst"].as_str().cmp(&b["mst"].as_str()))
                .then_with(|| a["ef_yd"].as_str().cmp(&b["ef_yd"].as_str()))
        });
    }
    write_jsonl(&c.store.root.join("laws.jsonl"), &laws)?;
    write_jsonl(&c.store.root.join("laws_excluded.jsonl"), &excluded)?;
    write_jsonl(&c.store.root.join("list_diagnostics.jsonl"), &conflicts)?;
    write_json(
        &c.store.root.join("list_manifest.json"),
        &json!({"queries":query_stats,"kind_counts":kinds,"included":laws.len(),"excluded":excluded.len(),"complete":!incomplete&&!stopped,"diagnostics":conflicts.len()}),
    )?;
    c.store.state(
        if stopped {
            "stopped"
        } else if incomplete {
            "incomplete"
        } else {
            "complete"
        },
        &json!({"kind":"list"}),
        None,
    )?;
    Ok(if stopped { 3 } else { i32::from(incomplete) })
}

pub fn verify(root: &Path) -> Result<i32> {
    if !root.is_dir() {
        return Err("verification directory not found".into());
    }
    let store = Store::open(root)?;
    let rows = read_laws(&root.join("laws.jsonl"))?;
    let mut rs = requests(&rows, "web")?;
    rs.extend(requests(&rows, "hier")?);
    let mut list_complete = true;
    if let Some(bytes) = read_optional(&root.join("list_manifest.json"))? {
        let manifest: Value = serde_json::from_slice(&bytes)?;
        list_complete = manifest["complete"] == true;
        if let Some(qs) = manifest["queries"].as_array() {
            for q in qs {
                let query = q["query"].as_str().ok_or("invalid manifest query")?;
                let index = q["query_index"].as_u64().ok_or("missing query index")? as usize;
                let pages = q["pages"].as_u64().unwrap_or(0) as usize;
                let expected = if q["complete"] == true {
                    pages.max(1)
                } else {
                    pages.saturating_add(1)
                };
                for page in 1..=expected {
                    rs.push(Request::list(query, index, page));
                }
            }
        }
    }
    let mut counts: BTreeMap<&str, Vec<Value>> = BTreeMap::from([
        ("ok", vec![]),
        ("missing", vec![]),
        ("invalid", vec![]),
        ("sha_mismatch", vec![]),
    ]);
    for r in &rs {
        let bucket = match store.latest.get(&r.key()) {
            Some(e) if e["outcome"] == "invalid" => "invalid",
            Some(e) if e["outcome"] == "ok" => {
                if entry_matches(root, r, e)? {
                    "ok"
                } else if root.join(&r.path).is_file() {
                    "sha_mismatch"
                } else {
                    "missing"
                }
            }
            _ => "missing",
        };
        counts
            .entry(bucket)
            .or_default()
            .push(json!({"kind":r.kind,"target":r.target,"path":r.path}));
    }
    // Verify all successful ledger paths, even if no longer in the input list.
    let expected: BTreeSet<_> = rs.iter().map(Request::key).collect();
    for (key, e) in &store.latest {
        if expected.contains(key) || e["outcome"] != "ok" {
            continue;
        }
        let p = e["path"].as_str().ok_or("missing ledger path")?;
        if !p.split('/').all(|s| {
            !s.is_empty()
                && s != "."
                && s != ".."
                && s.chars().all(|c| c.is_alphanumeric() || "._-".contains(c))
        }) {
            return Err("unsafe ledger path".into());
        }
        let bucket = match read_optional(&root.join(p))? {
            Some(b)
                if e["sha256"].as_str() == Some(&sha256(&b))
                    && e["bytes"].as_u64() == Some(b.len() as u64) =>
            {
                "ok"
            }
            Some(_) => "sha_mismatch",
            None => "missing",
        };
        counts
            .entry(bucket)
            .or_default()
            .push(json!({"kind":e["kind"],"target":e["target"],"path":p}));
    }
    let summary: BTreeMap<_, _> = counts.iter().map(|(k, v)| (*k, v.len())).collect();
    let complete = list_complete
        && store.malformed == 0
        && counts.iter().all(|(k, v)| *k == "ok" || v.is_empty());
    let result = json!({"counts":summary,"targets":counts,"complete":complete,"list_complete":list_complete,"malformed_ledger_records":store.malformed});
    write_json(&root.join("verify.json"), &result)?;
    println!("{}", serde_json::to_string(&result["counts"])?);
    Ok(i32::from(!complete))
}

pub fn run(command: &str, args: &BTreeMap<String, String>) -> Result<i32> {
    let get = |k: &str| {
        args.get(k)
            .map(String::as_str)
            .ok_or_else(|| format!("missing {k}"))
    };
    if command == "verify" {
        return verify(Path::new(get("--dir")?));
    }
    let delay = args
        .get("--delay-ms")
        .map(|s| s.parse())
        .transpose()?
        .unwrap_or(1100);
    if delay < 1000 {
        return Err("--delay-ms must be at least 1000".into());
    }
    let timeout = args
        .get("--timeout-s")
        .map(|s| s.parse())
        .transpose()?
        .unwrap_or(240);
    let root = Path::new(get("--out")?);
    let mut c = Collector::new(root, delay, Http::new(timeout)?, RealClock::default())?;
    match command {
        "list" => {
            let queries: Vec<_> = args
                .get("--queries")
                .map(String::as_str)
                .unwrap_or(QUERIES)
                .split(',')
                .map(str::trim)
                .filter(|s| !s.is_empty())
                .map(str::to_owned)
                .collect();
            if queries.is_empty() {
                return Err("empty query list".into());
            }
            list(&mut c, &queries)
        }
        "fetch-web" => fetch(
            &mut c,
            Path::new(get("--list")?),
            "web",
            args.get("--max").map(|s| s.parse()).transpose()?,
        ),
        "fetch-hier" => fetch(&mut c, Path::new(get("--list")?), "hier", None),
        _ => Err("unknown collection command".into()),
    }
}

#[cfg(test)]
mod real_list_tests {
    use super::list_page;

    /// 실제 법제처 MCP 응답(질의 「법」, display 100, 2026-12-10 받음)을 읽는다.
    #[test]
    fn reads_real_search_law_name_page() -> std::result::Result<(), Box<dyn std::error::Error>> {
        let path = concat!(
            env!("CARGO_MANIFEST_DIR"),
            "/fixtures/mcp_list/q_beop_d100.json"
        );
        let body = std::fs::read(path)?;
        let (total, rows) = list_page(&body)?;
        assert_eq!(total, 4537);
        assert_eq!(rows.len(), 100);
        assert_eq!(rows[0]["MST"], "253527");
        Ok(())
    }

    /// 행 배열 칸이 없으면 오류다(빈 목록으로 넘어가지 않는다).
    #[test]
    fn rejects_page_without_rows() {
        let body = br#"{"jsonrpc":"2.0","id":1,"result":{"content":[{"type":"text","text":"{\"\xec\xb4\x9d\xea\xb1\xb4\xec\x88\x98\":\"5\"}"}]}}"#;
        assert!(list_page(body).is_err());
    }
}
