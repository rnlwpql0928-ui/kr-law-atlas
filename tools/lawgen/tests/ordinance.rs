mod common;
use common::Temp;
use lawgen::{
    Result,
    collect::{Clock, Collector, Request, Response, Transport},
    ordinance::{deleg_request, fetch_ord, ord_deleg, ord_list, parse_list_page},
    ordinance_parse::{Parsed, article_key, load_laws, parse_bytes},
};
use serde_json::{Value, json};
use std::{
    cell::RefCell, collections::VecDeque, fs, path::Path, process::Command, rc::Rc, time::Duration,
};

#[derive(Clone, Default)]
struct FakeClock {
    now: Rc<RefCell<Duration>>,
}
impl Clock for FakeClock {
    fn monotonic(&self) -> Duration {
        *self.now.borrow()
    }
    fn timestamp(&self) -> Result<String> {
        Ok("2026-12-11T01:00:00+09:00".into())
    }
    fn sleep(&mut self, d: Duration) {
        *self.now.borrow_mut() += d;
    }
}
struct FakeHttp {
    responses: VecDeque<(u16, Vec<u8>)>,
    seen: Vec<(String, Value)>,
}
impl Transport for FakeHttp {
    fn request(&mut self, r: &Request, _: u64) -> Result<Response> {
        self.seen
            .push((r.tool.clone().unwrap_or_default(), r.arguments.clone()));
        let (status, body) = self.responses.pop_front().expect("unexpected request");
        Ok(Response { status, body })
    }
}
fn collector(root: &Path, responses: Vec<(u16, Vec<u8>)>) -> Collector<FakeHttp, FakeClock> {
    let h = FakeHttp {
        responses: responses.into(),
        seen: vec![],
    };
    Collector::new(root, 1100, h, FakeClock::default()).unwrap()
}
fn fixture(name: &str) -> Vec<u8> {
    fs::read(
        Path::new(env!("CARGO_MANIFEST_DIR"))
            .join("fixtures/ordinance")
            .join(name),
    )
    .unwrap()
}
fn envelope(payload: &Value) -> Vec<u8> {
    json!({"jsonrpc":"2.0","id":1,"result":{"content":[{"type":"text","text":payload.to_string()}]}})
        .to_string()
        .into_bytes()
}
fn list_body(total: usize, page: usize, rows: &[(&str, &str)]) -> Vec<u8> {
    let rows: Vec<Value> = rows
        .iter()
        .map(|(serial, place)| {
            json!({"자치법규명":format!("{place} 조례 {serial}"),"지자체":place,"종류":"조례",
                "시행일자":"20250101","공포일자":"20250101","제개정구분":"제정",
                "자치법규일련번호":serial,"분야":"기타"})
        })
        .collect();
    envelope(&json!({"전체건수":total,"page":page,"자치법규":rows}))
}
fn ord_payload(serial: &str, articles: &[(&str, &str, &str)]) -> Value {
    let arts: Vec<Value> = articles
        .iter()
        .map(|(n, t, c)| json!({"조":n,"제목":t,"내용":c}))
        .collect();
    json!({"자치법규":{"이름":"시험 조례","지자체":"세종특별자치시","종류":"조례","시행일자":"20250101",
        "공포일자":"20250101","공포번호":"1","제개정":"제정","자치법규일련번호":serial},
        "조문_수":arts.len(),"조문":arts,"부칙_수":0,"최근_부칙":"","출처":"https://www.law.go.kr/"})
}
fn ids(p: &Parsed) -> Vec<String> {
    p.nodes
        .iter()
        .map(|n| n["id"].as_str().unwrap().to_owned())
        .collect()
}
fn text_of<'a>(p: &'a Parsed, id: &str) -> &'a str {
    p.nodes
        .iter()
        .find(|n| n["id"] == id)
        .unwrap_or_else(|| panic!("missing node {id}"))["text"]
        .as_str()
        .unwrap()
}
fn squash(s: &str) -> String {
    s.chars().filter(|c| !c.is_whitespace()).collect()
}
fn read_jsonl(path: &Path) -> Vec<Value> {
    fs::read_to_string(path)
        .unwrap()
        .lines()
        .map(|l| serde_json::from_str(l).unwrap())
        .collect()
}

/// 헤더와 노드 글을 문서 순서로 이으면 원문 `내용`과 같다(공백만 다를 수 있음).
fn assert_lossless(raw: &[u8], p: &Parsed) {
    let v: Value = serde_json::from_slice(raw).unwrap();
    let payload: Value =
        serde_json::from_str(v["result"]["content"][0]["text"].as_str().unwrap()).unwrap();
    let base = p.meta["id"].as_str().unwrap();
    for a in payload["조문"].as_array().unwrap() {
        let art = format!("{base}#{}", article_key(a["조"].as_str().unwrap()).unwrap());
        let joined: String = p
            .nodes
            .iter()
            .filter(|n| {
                let id = n["id"].as_str().unwrap();
                id == art || id.starts_with(&format!("{art}-"))
            })
            .map(|n| n["text"].as_str().unwrap())
            .collect();
        assert_eq!(
            squash(&joined),
            squash(a["내용"].as_str().unwrap()),
            "lossless {art}"
        );
    }
}

#[test]
fn real_list_pages_pin_region_form() {
    let sejong = parse_list_page(&fixture("list_sejong_p1.json")).unwrap();
    assert_eq!(
        (sejong.total, sejong.page, sejong.rows.len()),
        (1245, Some(1), 100)
    );
    let count = |place: &str| sejong.rows.iter().filter(|r| r["지자체"] == place).count();
    assert_eq!(count("세종특별자치시"), 94);
    assert_eq!(count("세종특별자치시교육청"), 5);
    assert_eq!(count("충청북도"), 1);
    // 기초 지자체의 `지자체` 칸은 「광역 기초」 꼴이다(「광진구」가 아니다).
    let gwangjin = parse_list_page(&fixture("list_gwangjin_p1.json")).unwrap();
    assert_eq!(gwangjin.total, 507);
    assert!(
        gwangjin
            .rows
            .iter()
            .all(|r| r["지자체"] == "서울특별시 광진구")
    );
}

#[test]
fn ord_list_filters_other_regions_pages_and_resumes() {
    let t = Temp::new("ordlist");
    let region = "세종특별자치시";
    let mut c = collector(
        t.path(),
        vec![
            (200, list_body(3, 1, &[("10", region), ("1", "충청북도")])),
            (200, list_body(3, 2, &[("2", region)])),
        ],
    );
    assert_eq!(ord_list(&mut c, region).unwrap(), 0);
    let (h, _) = c.into_parts();
    assert_eq!(h.seen.len(), 2);
    assert_eq!(h.seen[0].0, "search_ordinances");
    assert_eq!(h.seen[1].1, json!({"query":region,"display":100,"page":2}));
    let rows = read_jsonl(&t.path().join("ordinances.jsonl"));
    let serials: Vec<_> = rows.iter().map(|r| r["자치법규일련번호"].clone()).collect();
    assert_eq!(serials, vec![json!("2"), json!("10")]);
    assert!(rows.iter().all(|r| r["region"] == region));
    let m: Value =
        serde_json::from_slice(&fs::read(t.path().join("ord_list_manifest.json")).unwrap())
            .unwrap();
    assert_eq!(m["pages"], 2);
    assert_eq!(m["kept"], 2);
    assert_eq!(m["dropped"], 1);
    assert_eq!(m["dropped_by_region"]["충청북도"], 1);
    assert_eq!(m["complete"], true);
    // 두 번째 실행은 받은 쪽을 건너뛴다(요청이 오면 FakeHttp가 실패).
    let mut again = collector(t.path(), vec![]);
    assert_eq!(ord_list(&mut again, region).unwrap(), 0);
    assert_eq!(again.into_parts().0.seen.len(), 0);
    // 같은 출력 폴더에 다른 지자체는 거절.
    let mut other = collector(t.path(), vec![]);
    assert!(ord_list(&mut other, "광진구").is_err());
}

#[test]
fn ord_list_wrong_region_form_keeps_nothing() {
    let t = Temp::new("ordlist-form");
    let mut c = collector(
        t.path(),
        vec![(200, list_body(1, 1, &[("5", "서울특별시 광진구")]))],
    );
    assert_eq!(ord_list(&mut c, "광진구").unwrap(), 1);
    let m: Value =
        serde_json::from_slice(&fs::read(t.path().join("ord_list_manifest.json")).unwrap())
            .unwrap();
    assert_eq!(m["kept"], 0);
    assert_eq!(m["dropped_by_region"]["서울특별시 광진구"], 1);
}

#[test]
fn ord_list_bad_page_is_invalid_and_incomplete() {
    let t = Temp::new("ordlist-bad");
    // 행 배열 없음 → invalid, 목록은 incomplete(종료 1).
    let mut c = collector(t.path(), vec![(200, envelope(&json!({"전체건수":3})))]);
    assert_eq!(ord_list(&mut c, "세종특별자치시").unwrap(), 1);
    let ledger = read_jsonl(&t.path().join("ledger.jsonl"));
    assert_eq!(ledger[0]["outcome"], "invalid");
}

#[test]
fn fetch_ord_invalid_then_resume() {
    let t = Temp::new("fetchord");
    let list = t.path().join("목록 파일.jsonl");
    fs::write(
        &list,
        "{\"자치법규일련번호\":\"2060805\"}\n{\"자치법규일련번호\":\"1747887\"}\n",
    )
    .unwrap();
    let out = t.path().join("출력");
    let good = fixture("ord_2060805.json");
    // 둘째 건에 첫째 건 응답이 오면 일련번호가 달라 invalid.
    let mut c = collector(&out, vec![(200, good.clone()), (200, good.clone())]);
    assert_eq!(fetch_ord(&mut c, &list).unwrap(), 1);
    assert_eq!(fs::read(out.join("ord/2060805.json")).unwrap(), good);
    assert!(!out.join("ord/1747887.json").exists());
    let ledger = read_jsonl(&out.join("ledger.jsonl"));
    assert_eq!(ledger[1]["outcome"], "invalid");
    assert!(
        ledger[1]["error"]
            .as_str()
            .unwrap()
            .contains("serial mismatch")
    );
    assert_eq!(ledger[0]["tool"], "get_ordinance");
    assert_eq!(ledger[0]["arguments"], json!({"mst":"2060805"}));
    // 이어받기: 받은 건은 건너뛰고 남은 한 건만 부른다.
    drop(c);
    let second = fixture("ord_1747887.json");
    let mut again = collector(&out, vec![(200, second.clone())]);
    assert_eq!(fetch_ord(&mut again, &list).unwrap(), 0);
    let (h, _) = again.into_parts();
    assert_eq!(
        h.seen,
        vec![("get_ordinance".into(), json!({"mst":"1747887"}))]
    );
    assert_eq!(fs::read(out.join("ord/1747887.json")).unwrap(), second);
    // 다른 목록으로 같은 출력 폴더를 쓰면 거절.
    let other = t.path().join("other.jsonl");
    fs::write(&other, "{\"자치법규일련번호\":\"1\"}\n").unwrap();
    assert!(fetch_ord(&mut collector(&out, vec![]), &other).is_err());
}

#[test]
fn consecutive_failures_stop_with_exit_3() {
    let t = Temp::new("ordstop");
    let list = t.path().join("list.jsonl");
    let lines: String = (1..=5)
        .map(|n| format!("{{\"자치법규일련번호\":\"{n}\"}}\n"))
        .collect();
    fs::write(&list, lines).unwrap();
    let out = t.path().join("out");
    let mut c = collector(
        &out,
        vec![
            (404, b"no".to_vec()),
            (404, b"no".to_vec()),
            (404, b"no".to_vec()),
        ],
    );
    assert_eq!(fetch_ord(&mut c, &list).unwrap(), 3);
    assert_eq!(c.into_parts().0.seen.len(), 3);
    let state: Value = serde_json::from_slice(&fs::read(out.join("state.json")).unwrap()).unwrap();
    assert_eq!(state["status"], "stopped");
}

#[test]
fn deleg_korean_path_invalid_and_recovery() {
    let t = Temp::new("deleg");
    let body = fixture("deleg_parking_sejong.json");
    let mut c = collector(
        t.path(),
        vec![(200, body.clone()), (200, envelope(&json!({"x":1})))],
    );
    assert_eq!(ord_deleg(&mut c, "주차장법", "세종특별자치시").unwrap(), 0);
    assert_eq!(
        fs::read(t.path().join("deleg/주차장법__세종특별자치시.json")).unwrap(),
        body
    );
    // 공백 든 지자체 이름은 `_`로, 결과 칸 없는 응답은 invalid → 종료 1.
    assert_eq!(
        ord_deleg(&mut c, "주차장법", "서울특별시 광진구").unwrap(),
        1
    );
    assert!(deleg_request("..", "세종특별자치시").is_err());
    assert_eq!(
        deleg_request(
            "가정폭력방지 및 피해자보호 등에 관한 법률",
            "서울특별시 광진구"
        )
        .unwrap()
        .path,
        Path::new("deleg/가정폭력방지_및_피해자보호_등에_관한_법률__서울특별시_광진구.json")
    );
    drop(c);
    // 게시 직전에 죽은 한글 경로의 pending 기록도 다시 열 수 있어야 한다.
    let r = t.path().join("recover");
    fs::create_dir_all(&r).unwrap();
    let pending = json!({"request_id":1,"ts":"x","kind":"deleg","target":{"law_name":"주차장법","region":"세종특별자치시"},
        "path":"deleg/주차장법__세종특별자치시.json","sha256":"00","bytes":1,"outcome":"ok","error":null});
    fs::write(
        r.join("state.json"),
        json!({"status":"committing","target":{},"pending":pending,"sequence":1}).to_string(),
    )
    .unwrap();
    drop(collector(&r, vec![]));
    let ledger = read_jsonl(&r.join("ledger.jsonl"));
    assert_eq!(ledger[0]["outcome"], "error");
    // 경로 밖으로 나가는 pending은 여전히 거절.
    let bad = t.path().join("bad");
    fs::create_dir_all(&bad).unwrap();
    let mut p2 = pending.clone();
    p2["path"] = json!("deleg/../../밖.json");
    fs::write(
        bad.join("state.json"),
        json!({"status":"committing","target":{},"pending":p2,"sequence":1}).to_string(),
    )
    .unwrap();
    let h = FakeHttp {
        responses: VecDeque::new(),
        seen: vec![],
    };
    assert!(Collector::new(&bad, 1100, h, FakeClock::default()).is_err());
}

#[test]
fn parse_real_gwangjin_ordinance() {
    let raw = fixture("ord_2060805.json");
    let p = parse_bytes(&raw, None, "ord_2060805.json").unwrap();
    let base = "KR:ordinance:S2060805:20250817";
    assert_eq!(p.meta["id"], base);
    assert_eq!(p.meta["지자체"], "서울특별시 광진구");
    let ids = ids(&p);
    let has = |s: &str| ids.contains(&format!("{base}{s}"));
    assert!(has("#2") && has("#2-0") && has("#2-0-5") && !has("#2-0-6"));
    assert!(text_of(&p, &format!("{base}#2-0")).ends_with("<개정 2025.7.28.>"));
    assert!(text_of(&p, &format!("{base}#2-0-1")).starts_with("1. “1인가구”란"));
    assert!(has("#3-1") && has("#3-2") && !has("#3-0"));
    assert!(has("#6-0-7") && !has("#6-0-8"));
    assert!(has("#9-1") && has("#9-2") && has("#9-3") && has("#9-1-10") && !has("#9-1-11"));
    assert!(text_of(&p, &format!("{base}#9-1-10")).starts_with("10. 그 밖에"));
    assert_lossless(&raw, &p);
    let r = p
        .upper_refs
        .iter()
        .find(|r| r["from"] == format!("{base}#2-0-5"))
        .unwrap();
    assert_eq!(r["law_name"], "장사 등에 관한 법률");
    assert_eq!(
        (r["article"].clone(), r["item"].clone()),
        (json!("2"), json!("16"))
    );
    assert_eq!(r["evidence"], "「장사 등에 관한 법률」 제2조제16호");
    assert_eq!(r["unresolved"], "no_law_list");
    for r in &p.upper_refs {
        let text = text_of(&p, r["from"].as_str().unwrap());
        let (s, e) = (
            r["span"][0].as_u64().unwrap() as usize,
            r["span"][1].as_u64().unwrap() as usize,
        );
        assert_eq!(&text[s..e], r["evidence"].as_str().unwrap());
    }
}

#[test]
fn parse_real_sejong_ordinance_with_subitems() {
    let raw = fixture("ord_1747887.json");
    let t = Temp::new("laws");
    let laws = t.path().join("laws.jsonl");
    fs::write(
        &laws,
        "{\"법령명\":\"119구조·구급에 관한 법률 시행령\",\"법령ID\":\"009999\",\"mst\":\"1\",\"ef_yd\":\"20240101\"}\n",
    )
    .unwrap();
    let index = load_laws(&laws).unwrap();
    let p = parse_bytes(&raw, Some(&index), "ord_1747887.json").unwrap();
    let base = "KR:ordinance:S1747887:20221114";
    let ids = ids(&p);
    let has = |s: &str| ids.contains(&format!("{base}{s}"));
    assert!(has("#9-0-1-4") && !has("#9-0-1-5"));
    assert!(has("#9-0-2-5") && !has("#9-0-2-6"));
    assert!(text_of(&p, &format!("{base}#9-0-2-3")).starts_with("다. 의용소방대원"));
    assert!(text_of(&p, &format!("{base}#9-0-1-3")).starts_with("다. 수난구조관련"));
    assert!(has("#3-3-3") && !has("#3-3-4") && has("#3-4"));
    assert!(text_of(&p, &format!("{base}#2-0-2")).contains("[제1호에서 이동(개정, 2017. 2. 6.)]"));
    assert_lossless(&raw, &p);
    let first = p
        .upper_refs
        .iter()
        .find(|r| r["from"] == format!("{base}#1-0"))
        .unwrap();
    assert_eq!(first["law_name"], "119구조ㆍ구급에 관한 법률 시행령");
    assert_eq!(first["basis"], true);
    assert_eq!(first["basis_reason"], "purpose_clause");
    // 이름의 가운뎃점(ㆍ/·)은 찾을 때만 맞춘다.
    assert_eq!(first["target_law"], "009999");
    let ord_ref = p
        .upper_refs
        .iter()
        .find(|r| r["from"] == format!("{base}#14-0"))
        .unwrap();
    assert_eq!(ord_ref["target_law"], Value::Null);
    assert_eq!(ord_ref["unresolved"], "ordinance_reference");
}

#[test]
fn parse_rules_on_synthetic_text() {
    let payload = ord_payload(
        "77",
        &[
            (
                "제1조",
                "목적",
                "제1조(목적) 이 조례는 「주차장법」(이하 “법”이라 한다) 제12조의 위임에 따라 필요한 사항을 정한다.",
            ),
            (
                "제3조",
                "기준",
                "제3조(기준)① 시장은 법 제19조제1항에 근거하여 정한다.② 시장은 같은 법 시행령 제6조에 따른 기준과 방법 제2조를 따른다.",
            ),
            (
                "제4조",
                "구성",
                "제4조(구성) 위원은 다음과 같다.1. 위원장2. 부위원장4. 위원",
            ),
            (
                "제5조의2",
                "특례",
                "제5조의2(특례)시장은 다음 각 호를 한다.3. 셋째",
            ),
            (
                "제7조",
                "자격",
                "제7조(자격) 다음과 같다.1. 요원가. 첫째 사람나. 둘째는 한다. 다만 셋째)다. 넷째",
            ),
            ("제9조", "", "제9조 삭제 <2019. 1. 1.>"),
        ],
    );
    let raw = envelope(&payload);
    let t = Temp::new("synlaws");
    let laws = t.path().join("laws.jsonl");
    fs::write(
        &laws,
        "{\"법령명\":\"주차장법\",\"법령ID\":\"001814\",\"mst\":\"10\",\"ef_yd\":\"20240101\"}\n{\"법령명\":\"주차장법 시행령\",\"mst\":\"11\",\"ef_yd\":\"20240101\"}\n",
    )
    .unwrap();
    let index = load_laws(&laws).unwrap();
    let p = parse_bytes(&raw, Some(&index), "syn.json").unwrap();
    let base = "KR:ordinance:S77:20250101";
    let ids = ids(&p);
    let has = |s: &str| ids.contains(&format!("{base}{s}"));
    // 차례가 아닌 번호는 나누지 않고 진단.
    assert!(has("#4-0-1") && has("#4-0-2") && !has("#4-0-4") && !has("#4-0-3"));
    assert_eq!(text_of(&p, &format!("{base}#4-0-2")), "2. 부위원장4. 위원");
    assert!(!has("#5_2-0-3") && has("#5_2-0"));
    let unsplit = p
        .diagnostics
        .iter()
        .filter(|d| d["code"] == "unsplit_designation")
        .count();
    assert_eq!(unsplit, 2);
    // 목: 「한다. 다만」은 목이 아니고 「)다.」가 목.
    assert_eq!(
        text_of(&p, &format!("{base}#7-0-1-2")),
        "나. 둘째는 한다. 다만 셋째)"
    );
    assert_eq!(text_of(&p, &format!("{base}#7-0-1-3")), "다. 넷째");
    // 삭제된 조.
    let del = p
        .nodes
        .iter()
        .find(|n| n["id"] == format!("{base}#9"))
        .unwrap();
    assert_eq!(del["deleted"], true);
    assert!(!has("#9-0"));
    assert_eq!(p.meta["deleted_articles"], 1);
    // 줄임 정의와 풀기, 근거 꼴.
    assert_eq!(
        p.meta["aliases"],
        json!([{"alias":"법","law_name":"주차장법"}])
    );
    let refs: Vec<_> = p
        .upper_refs
        .iter()
        .map(|r| {
            (
                r["from"]
                    .as_str()
                    .unwrap()
                    .trim_start_matches(base)
                    .to_owned(),
                r["law_name"].as_str().unwrap().to_owned(),
                r["article"].as_str().unwrap().to_owned(),
                r["basis_reason"].clone(),
            )
        })
        .collect();
    assert_eq!(
        refs,
        vec![
            (
                "#1-0".into(),
                "주차장법".into(),
                "12".into(),
                json!("delegation")
            ),
            (
                "#3-1".into(),
                "주차장법".into(),
                "19".into(),
                json!("grounds")
            ),
            (
                "#3-2".into(),
                "주차장법 시행령".into(),
                "6".into(),
                Value::Null
            ),
        ]
    );
    assert_eq!(p.upper_refs[1]["alias"], "법");
    assert_eq!(p.upper_refs[1]["para"], "1");
    assert_eq!(p.upper_refs[1]["evidence"], "법 제19조제1항");
    assert_eq!(p.upper_refs[2]["same_law"], true);
    assert_eq!(p.upper_refs[0]["target_law"], "001814");
    assert_eq!(p.upper_refs[2]["target_law"], Value::Null);
    assert_eq!(p.upper_refs[2]["target_mst"], "11");
    assert_eq!(p.upper_refs[2]["unresolved"], "law_list_row_without_id");
    assert_eq!(article_key("제5조의2").as_deref(), Some("5_2"));
    assert_eq!(article_key("제5조의"), None);
}

#[test]
fn paragraphs_past_twenty_use_angle_form() {
    let mut text = String::from("제2조(많은 항)");
    for n in 1..=20u32 {
        text.push(char::from_u32(0x2460 + n - 1).unwrap());
        text.push_str(&format!(" 항{n}이다."));
    }
    text.push_str("<21> 항21이다.<개정 2020. 1. 1.>");
    let raw = envelope(&ord_payload("5", &[("제2조", "많은 항", &text)]));
    let p = parse_bytes(&raw, None, "x.json").unwrap();
    assert_eq!(
        text_of(&p, "KR:ordinance:S5:20250101#2-21"),
        "<21> 항21이다.<개정 2020. 1. 1.>"
    );
    assert_lossless(&raw, &p);
}

#[test]
fn wrong_shape_ordinance_is_rejected() {
    let mut payload = ord_payload("5", &[("제1조", "목적", "제1조(목적) 글")]);
    payload["조문_수"] = json!(2);
    assert!(parse_bytes(&envelope(&payload), None, "x").is_err());
    assert!(parse_bytes(b"not json", None, "x").is_err());
}

fn bin(args: &[&str]) -> std::process::ExitStatus {
    Command::new(env!("CARGO_BIN_EXE_lawgen"))
        .args(args)
        .status()
        .unwrap()
}

#[test]
fn cli_ord_parse_and_parse_all() {
    let t = Temp::new("ordcli");
    let src = t.path().join("받은 본문");
    fs::create_dir_all(&src).unwrap();
    for f in ["ord_2060805.json", "ord_1747887.json"] {
        fs::write(src.join(f), fixture(f)).unwrap();
    }
    let out = t.path().join("한글 출력");
    let one = src.join("ord_2060805.json");
    assert!(
        bin(&[
            "ord-parse",
            "--json",
            one.to_str().unwrap(),
            "--out",
            out.to_str().unwrap()
        ])
        .success()
    );
    assert!(out.join("nodes.jsonl").is_file() && out.join("upper_refs.jsonl").is_file());
    let all = t.path().join("all");
    assert!(
        bin(&[
            "ord-parse-all",
            "--dir",
            src.to_str().unwrap(),
            "--out",
            all.to_str().unwrap()
        ])
        .success()
    );
    fs::write(src.join("broken.json"), b"{}").unwrap();
    assert_eq!(
        bin(&[
            "ord-parse-all",
            "--dir",
            src.to_str().unwrap(),
            "--out",
            all.to_str().unwrap()
        ])
        .code(),
        Some(1)
    );
    let summary: Value =
        serde_json::from_slice(&fs::read(all.join("ord_parse_summary.json")).unwrap()).unwrap();
    assert_eq!(summary["totals"]["ok"], 2);
    assert_eq!(summary["errors"].as_array().unwrap().len(), 1);
    println!("summary: {summary}");
    assert!(
        !bin(&[
            "ord-list",
            "--region",
            "x",
            "--out",
            "unused",
            "--delay-ms",
            "999"
        ])
        .success()
    );
    assert!(!bin(&["fetch-ord", "--out", "unused"]).success());
}
