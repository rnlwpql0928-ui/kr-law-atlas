//! 자치법규(조례·규칙) 수집: 목록(`ord-list`), 본문(`fetch-ord`), 위임 연결(`ord-deleg`).
//!
//! 법제처 MCP 호출·간격·재시도·장부·`state.json`·이어받기·스스로 멈춤은 중앙 법령 수집기
//! ([`crate::collect::Collector`])를 그대로 쓴다. 이 파일은 요청 꼴과 응답 꼴 검사, 목록 거르기만 맡는다.

use crate::{
    Result, atomic_write,
    collect::{Clock, Collector, Http, Outcome, RealClock, Request, Transport, read_optional},
    compare::mcp_payload,
    digits, write_json, write_jsonl,
};
use serde_json::{Value, json};
use std::{
    collections::{BTreeMap, BTreeSet},
    fs,
    path::Path,
};

const MCP: &str = "https://www.law.go.kr/lawmcp";
/// `search_ordinances` 한 쪽에 받는 건수.
pub const PAGE_SIZE: usize = 100;
/// 쪽 넘김 상한(응답이 끝없이 이어지는 경우를 막는다).
const MAX_PAGES: usize = 10_000;

fn count(v: &Value) -> Option<usize> {
    match v {
        Value::Number(n) => n.as_u64().and_then(|n| usize::try_from(n).ok()),
        Value::String(s) if digits(s) => s.parse().ok(),
        _ => None,
    }
}

/// 일련번호 칸(문자열 숫자 또는 수)을 문자열로.
pub fn serial_of(v: &Value) -> Option<String> {
    match v {
        Value::String(s) if digits(s) => Some(s.clone()),
        Value::Number(n) => n.as_u64().map(|n| n.to_string()),
        _ => None,
    }
}

pub fn list_request(region: &str, page: usize) -> Request {
    Request {
        kind: "ord_list".into(),
        target: json!({"query":region,"page":page}),
        url: MCP.into(),
        tool: Some("search_ordinances".into()),
        arguments: json!({"query":region,"display":PAGE_SIZE,"page":page}),
        path: format!("ord_list/p{page}.json").into(),
    }
}

pub fn ord_request(serial: &str) -> Result<Request> {
    if !digits(serial) {
        return Err(format!("invalid ordinance serial: {serial}").into());
    }
    Ok(Request {
        kind: "ord".into(),
        target: json!({"serial":serial}),
        url: MCP.into(),
        tool: Some("get_ordinance".into()),
        arguments: json!({"mst":serial}),
        path: format!("ord/{serial}.json").into(),
    })
}

/// 파일 이름 한 토막: 글자·숫자·`._-`만 남기고 나머지(공백·가운뎃점·괄호 등)는 `_`로 바꾼다.
pub fn file_component(name: &str) -> Result<String> {
    let s: String = name
        .trim()
        .chars()
        .map(|c| {
            if c.is_alphanumeric() || "._-".contains(c) {
                c
            } else {
                '_'
            }
        })
        .collect();
    if s.is_empty() || s.chars().all(|c| c == '.') {
        return Err(format!("unusable file name: {name:?}").into());
    }
    Ok(s)
}

pub fn deleg_request(law: &str, region: &str) -> Result<Request> {
    let (law, region) = (law.trim(), region.trim());
    if law.is_empty() || region.is_empty() {
        return Err("empty law name or region".into());
    }
    Ok(Request {
        kind: "deleg".into(),
        target: json!({"law_name":law,"region":region}),
        url: MCP.into(),
        tool: Some("get_delegated_ordinances".into()),
        arguments: json!({"law_name":law,"region":region}),
        path: format!(
            "deleg/{}__{}.json",
            file_component(law)?,
            file_component(region)?
        )
        .into(),
    })
}

/// `search_ordinances` 한 쪽.
#[derive(Debug)]
pub struct ListPage {
    pub total: usize,
    pub page: Option<usize>,
    pub rows: Vec<Value>,
}

pub fn parse_list_page(body: &[u8]) -> Result<ListPage> {
    let v = mcp_payload(body)?;
    let total = count(&v["전체건수"]).ok_or("missing 전체건수")?;
    let rows = v["자치법규"]
        .as_array()
        .ok_or("missing 자치법규 array")?
        .clone();
    if rows.len() > PAGE_SIZE || rows.len() > total || (rows.is_empty() && total > 0) {
        return Err("invalid ordinance list page size".into());
    }
    for row in &rows {
        let ok = row.is_object()
            && serial_of(&row["자치법규일련번호"]).is_some()
            && row["자치법규명"]
                .as_str()
                .is_some_and(|s| !s.trim().is_empty())
            && row["지자체"].is_string();
        if !ok {
            return Err("ordinance list row without serial/name/region".into());
        }
    }
    Ok(ListPage {
        total,
        page: count(&v["page"]),
        rows,
    })
}

/// `get_ordinance` 응답을 검사하고 내용(JSON)을 돌려준다. `serial`이 있으면 같은 번호인지도 본다.
pub fn check_ordinance(body: &[u8], serial: Option<&str>) -> Result<Value> {
    let v = mcp_payload(body)?;
    let head = &v["자치법규"];
    if !head.is_object() {
        return Err("missing 자치법규 object".into());
    }
    let got = serial_of(&head["자치법규일련번호"]).ok_or("missing 자치법규일련번호")?;
    if let Some(want) = serial
        && got != want
    {
        return Err(format!("serial mismatch: asked {want}, got {got}").into());
    }
    let ef = head["시행일자"].as_str().unwrap_or_default();
    if ef.len() != 8 || !digits(ef) {
        return Err("missing or invalid 시행일자".into());
    }
    let articles = v["조문"].as_array().ok_or("missing 조문 array")?;
    let n = count(&v["조문_수"]).ok_or("missing 조문_수")?;
    if n != articles.len() {
        return Err(format!("조문_수 {n} but {} articles", articles.len()).into());
    }
    for a in articles {
        if a["조"].as_str().is_none_or(|s| s.trim().is_empty()) || !a["내용"].is_string() {
            return Err("article without 조/내용".into());
        }
    }
    Ok(v)
}

fn check_deleg(body: &[u8]) -> Result<()> {
    let v = mcp_payload(body)?;
    if v["결과"].as_str().is_none_or(|s| s.trim().is_empty()) || !v["법령"].is_string() {
        return Err("delegation response without 결과/법령".into());
    }
    Ok(())
}

/// 수집기가 받은 몸체가 그 종류의 바른 응답인지 본다(아니면 장부에 `invalid`).
pub(crate) fn valid_body(r: &Request, body: &[u8]) -> Result<()> {
    match r.kind.as_str() {
        "ord_list" => {
            let page = parse_list_page(body)?;
            let want = count(&r.target["page"]);
            if page.page.is_some() && page.page != want {
                return Err("ordinance list page number mismatch".into());
            }
            Ok(())
        }
        "ord" => check_ordinance(body, r.target["serial"].as_str()).map(|_| ()),
        "deleg" => check_deleg(body),
        _ => Err("unknown ordinance request kind".into()),
    }
}

/// `ord-list`: 지자체 이름으로 쪽을 넘겨 다 받고, `지자체` 칸이 정확히 같은 것만 남긴다.
pub fn ord_list<T: Transport, C: Clock>(c: &mut Collector<T, C>, region: &str) -> Result<i32> {
    let region = region.trim();
    if region.is_empty() {
        return Err("empty region".into());
    }
    let root = c.root().to_owned();
    let config = root.join("ord_list_config.json");
    let wanted = json!({"region":region,"display":PAGE_SIZE});
    match read_optional(&config)? {
        Some(bytes) if serde_json::from_slice::<Value>(&bytes)? != wanted => {
            return Err("region changed; choose a new output root".into());
        }
        Some(_) => {}
        None => write_json(&config, &wanted)?,
    }
    let mut page = 1;
    let mut total = None;
    let mut received = 0usize;
    let mut pages = 0usize;
    let mut complete = true;
    let mut stopped = false;
    let mut kept: BTreeMap<(u64, String), Value> = BTreeMap::new();
    let mut seen_serials: BTreeSet<String> = BTreeSet::new();
    let mut dropped = 0usize;
    let mut dropped_by: BTreeMap<String, usize> = BTreeMap::new();
    let mut duplicates = 0usize;
    loop {
        if page > MAX_PAGES {
            complete = false;
            break;
        }
        let bytes = match c.call(&list_request(region, page))? {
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
        let lp = parse_list_page(&bytes)?;
        if total.is_some_and(|t| t != lp.total) || received.saturating_add(lp.rows.len()) > lp.total
        {
            complete = false;
            break;
        }
        total = Some(lp.total);
        received += lp.rows.len();
        pages += 1;
        for mut row in lp.rows {
            let serial = serial_of(&row["자치법규일련번호"]).ok_or("missing serial")?;
            if !seen_serials.insert(serial.clone()) {
                duplicates += 1;
                complete = false;
                continue;
            }
            let place = row["지자체"].as_str().unwrap_or_default().to_owned();
            if place != region {
                dropped += 1;
                *dropped_by.entry(place).or_default() += 1;
                continue;
            }
            let key = (serial.parse::<u64>()?, serial);
            if let Some(obj) = row.as_object_mut() {
                obj.insert("region".into(), json!(region));
            }
            kept.insert(key, row);
        }
        if received >= lp.total {
            break;
        }
        page += 1;
    }
    let rows: Vec<Value> = kept.into_values().collect();
    write_jsonl(&root.join("ordinances.jsonl"), &rows)?;
    let complete = complete && !stopped;
    write_json(
        &root.join("ord_list_manifest.json"),
        &json!({"query":region,"region":region,"display":PAGE_SIZE,"pages":pages,
            "전체건수":total,"received":received,"kept":rows.len(),"dropped":dropped,
            "dropped_by_region":dropped_by,"duplicates":duplicates,"complete":complete,
            "fetched_at":c.timestamp()?}),
    )?;
    if !stopped {
        c.set_state(
            if complete { "complete" } else { "incomplete" },
            &json!({"kind":"ord_list","region":region}),
        )?;
    }
    if stopped {
        return Ok(3);
    }
    if rows.is_empty() && total.is_some_and(|t| t > 0) {
        eprintln!(
            "warning: no row had 지자체 == {region:?}; see dropped_by_region in ord_list_manifest.json"
        );
        return Ok(1);
    }
    Ok(i32::from(!complete))
}

fn read_serials(bytes: &[u8]) -> Result<Vec<String>> {
    let mut out = Vec::new();
    let mut seen = BTreeSet::new();
    for line in std::str::from_utf8(bytes)?.lines() {
        if line.trim().is_empty() {
            continue;
        }
        let row: Value = serde_json::from_str(line)?;
        let serial =
            serial_of(&row["자치법규일련번호"]).ok_or("list row without 자치법규일련번호")?;
        if !seen.insert(serial.clone()) {
            return Err(format!("duplicate serial in list: {serial}").into());
        }
        out.push(serial);
    }
    Ok(out)
}

/// `fetch-ord`: 목록의 건마다 `get_ordinance`를 불러 `ord/{일련번호}.json`에 받은 그대로 둔다.
pub fn fetch_ord<T: Transport, C: Clock>(c: &mut Collector<T, C>, list: &Path) -> Result<i32> {
    let bytes = fs::read(list)?;
    let serials = read_serials(&bytes)?;
    let snapshot = c.root().join("ord_input.jsonl");
    match read_optional(&snapshot)? {
        Some(old) if old != bytes => {
            return Err(
                "output ord_input.jsonl differs from input list; choose a new output root".into(),
            );
        }
        Some(_) => {}
        None => atomic_write(&snapshot, &bytes)?,
    }
    let mut failures = 0usize;
    let mut ok = 0usize;
    for serial in &serials {
        match c.call(&ord_request(serial)?)? {
            Outcome::Data(_) => ok += 1,
            Outcome::Failed => failures += 1,
            Outcome::Stopped => return Ok(3),
        }
    }
    c.set_state(
        if failures == 0 {
            "complete"
        } else {
            "incomplete"
        },
        &json!({"kind":"ord","ok":ok,"failures":failures}),
    )?;
    Ok(i32::from(failures != 0))
}

/// `ord-deleg`: `get_delegated_ordinances` 응답을 `deleg/{법령명}__{지자체}.json`에 받은 그대로 둔다.
pub fn ord_deleg<T: Transport, C: Clock>(
    c: &mut Collector<T, C>,
    law: &str,
    region: &str,
) -> Result<i32> {
    let r = deleg_request(law, region)?;
    match c.call(&r)? {
        Outcome::Data(_) => {
            c.set_state("complete", &r.target)?;
            println!("{}", r.path.to_string_lossy());
            Ok(0)
        }
        Outcome::Failed => Ok(1),
        Outcome::Stopped => Ok(3),
    }
}

pub fn run(command: &str, args: &BTreeMap<String, String>) -> Result<i32> {
    let get = |k: &str| {
        args.get(k)
            .map(String::as_str)
            .ok_or_else(|| format!("missing {k}"))
    };
    let laws = args.get("--laws").map(Path::new);
    match command {
        "ord-parse" => {
            crate::ordinance_parse::parse_file(
                Path::new(get("--json")?),
                laws,
                Path::new(get("--out")?),
            )?;
            Ok(0)
        }
        "ord-parse-all" => crate::ordinance_parse::parse_all(
            Path::new(get("--dir")?),
            laws,
            Path::new(get("--out")?),
        ),
        "ord-list" | "fetch-ord" | "ord-deleg" => {
            let delay = args
                .get("--delay-ms")
                .map(|s| s.parse())
                .transpose()?
                .unwrap_or(1100);
            if delay < 1000 {
                return Err("--delay-ms must be at least 1000".into());
            }
            let root = Path::new(get("--out")?);
            let mut c = Collector::new(root, delay, Http::new(240)?, RealClock::default())?;
            match command {
                "ord-list" => ord_list(&mut c, get("--region")?),
                "fetch-ord" => fetch_ord(&mut c, Path::new(get("--list")?)),
                _ => ord_deleg(&mut c, get("--law")?, get("--region")?),
            }
        }
        _ => Err(format!("unknown ordinance command: {command}").into()),
    }
}
