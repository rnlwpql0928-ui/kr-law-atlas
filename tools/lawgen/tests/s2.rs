mod common;
use common::Temp;
use lawgen::{check, graph, lean};
use serde_json::{Value, json};
use std::fs;

fn article(n: u32, body: &str, children: &str) -> String {
    format!(
        r#"<div class="lawcon"><p class="pty1_p4"><span class="bl"><label>제{n}조</label></span> {body}</p>{children}</div>"#
    )
}
fn page(id: &str, name: &str, articles: &str) -> String {
    format!(r#"<input id="lsId" value="{id}"/><input id="lsNm" value="{name}"/>{articles}"#)
}
#[test]
fn corpus_resolution_and_proof_inputs() {
    let temp = Temp::new("s2");
    let root = temp.path();
    let corpus = root.join("corpus");
    fs::create_dir_all(corpus.join("web")).unwrap();
    fs::create_dir_all(corpus.join("hierarchy")).unwrap();
    let list = corpus.join("laws.jsonl");
    let rows = [
        json!({"법령명":"시험법","법령구분":"법률","mst":"1","ef_yd":"20261210"}),
        json!({"법령명":"시험법 시행령","법령구분":"대통령령","mst":"2","ef_yd":"20261210"}),
        json!({"법령명":"미수집법","법령구분":"법률","mst":"3","ef_yd":"20261210"}),
    ];
    fs::write(
        &list,
        rows.iter().map(|r| format!("{r}\n")).collect::<String>(),
    )
    .unwrap();
    let mut a = article(
        1,
        "① 제99조, 제2조제2항, 제3조제2호, 제4조, 제5조제1항제1호 및 제5조제9항. 제2조제2호 및 제1조제1항. 「미수집법」 제1조, 「서울특별시 조례」 제1조, 「이름모를법」 제1조, 구 「시험법」 제2조. 제7조. 대통령령으로 정한다.",
        "",
    );
    a.push_str(&article(
        2,
        "본문",
        r#"<p class="pty1_de2h">1. 첫째</p><p class="pty1_de2h">2. 둘째</p>"#,
    ));
    a.push_str(&article(3, "① 첫째", r#"<p class="pty1_de2_1">② 둘째</p>"#));
    a.push_str(&article(4, "삭제", ""));
    a.push_str(&article(5,"① 본문",r#"<p class="pty1_de2h">1. 삭제</p><p class="pty1_de2h">3. 셋째</p><p class="pty1_de2_1">③ 셋째</p><p class="pty1_de2_1">③ 중복</p>"#));
    a.push_str(&article(
        7,
        "본문",
        r#"<p class="pty1_de2">[시행일: 2027. 1. 1.]</p>"#,
    ));
    a.push_str(&article(8, "부터 제10조까지 삭제", ""));
    fs::write(
        corpus.join("web/1_20261210.html"),
        page("000001", "시험법", &a),
    )
    .unwrap();
    let d = article(
        1,
        "「시험법」(이하 \"법\"이라 한다) 제1조에 따른다. 법 제2조제2호.",
        "",
    );
    fs::write(
        corpus.join("web/2_20261210.html"),
        page("000002", "시험법 시행령", &d),
    )
    .unwrap();
    fs::write(corpus.join("hierarchy/1.json"),json!({"체계":{"하위법령":[{"종류":"대통령령","법령":"시험법 시행령","mst":"2","시행일자":"20261210"}]}}).to_string()).unwrap();
    let g = root.join("graph");
    let c = root.join("check");
    let l = root.join("lean");
    graph::run(&corpus, &list, &g).unwrap();
    check::run(&g, &c).unwrap();
    lean::run(&g, &c, &l, Some("000001"), 2, 3, None).unwrap();
    let faults = graph::read_rows(&c.join("faults.jsonl")).unwrap();
    let has = |kind: &str, target: &str| {
        faults.iter().any(|f| {
            f["evidence"]["kind"] == kind
                && f["target"].as_str().is_some_and(|s| s.ends_with(target))
        })
    };
    assert!(has("noArticle", "#99"));
    assert!(has("levelSlip", "#2-2"));
    assert!(has("levelSlip", "#3-0-2"));
    assert!(has("inactive", "#4"));
    assert!(has("inactive", "#5-1-1"));
    assert!(has("missing", "#5-9"));
    assert!(has("duplicate", "#5-3"));
    assert!(has("gap", "#5-2"));
    assert!(has("gap", "#5-1-2"));
    assert!(has("artGap", "#6"));
    assert!(!has("artGap", "#9"));
    assert!(!has("artGap", "#10"));
    let unresolved = graph::read_rows(&c.join("unresolved.jsonl")).unwrap();
    for reason in [
        "not_fetched",
        "outside_corpus",
        "name_unknown",
        "old_version",
        "not_yet",
        "law_level",
    ] {
        assert!(
            unresolved.iter().any(|r| r["reason"] == reason),
            "{reason}: {unresolved:?}"
        );
    }
    let edges = graph::read_rows(&g.join("000001/1_20261210/edges.jsonl")).unwrap();
    assert!(edges.iter().any(|r| r["kind"] == "delegation"
        && r["via"] == "hierarchy"
        && r["to"] == "KR:decree:000002:20261210"));
    let ok = graph::read_rows(&c.join("ok_refs.jsonl")).unwrap();
    assert!(
        ok.iter()
            .any(|r| r["from"] == "KR:decree:000002:20261210#1-0"
                && r["to"] == "KR:act:000001:20261210#2-0-2")
    );
    let root_lean = fs::read_to_string(l.join("LawKr.lean")).unwrap();
    assert!(root_lean.contains("L000001.Index"));
    assert!(!root_lean.contains("L000002.Index"));
    assert!(l.join("LawKr/Laws/L000002/S0.lean").is_file());
    let manifest: Value =
        serde_json::from_str(&fs::read_to_string(l.join("lean_manifest.json")).unwrap()).unwrap();
    assert_eq!(manifest["laws"].as_array().unwrap().len(), 2);
}
