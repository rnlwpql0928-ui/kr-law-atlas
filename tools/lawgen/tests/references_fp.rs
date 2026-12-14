//! Citations of other laws that the grammar used to resolve to the citing law
//! itself (forms A to F of the breadth-run false positives).
mod common;
use lawgen::graph;
use lawgen::references::{Citation, Scope, extract, extract_scoped};
use serde_json::{Value, json};
use std::fs;

fn law(c: &Citation) -> Option<&str> {
    c.target.law.as_deref()
}
fn find<'a>(a: &'a [Citation], evidence: &str) -> &'a Citation {
    a.iter()
        .find(|c| c.evidence.ends_with(evidence))
        .unwrap_or_else(|| panic!("{evidence}: {a:?}"))
}
fn spans_hold(s: &str, a: &[Citation]) {
    for c in a {
        assert_eq!(&s[c.span[0]..c.span[1]], c.evidence);
    }
}

#[test]
fn a_definition_between_name_and_article() {
    let s = "① 「가상융합산업 진흥법」(이하 “법”이라 한다) 제9조제1항에 따라";
    let a = extract(s, "2", "1");
    let c = find(&a, "제9조제1항");
    assert_eq!(law(c), Some("가상융합산업 진흥법"));
    assert_eq!(c.target.key.as_deref(), Some("9"));
    assert_eq!(c.target.path.as_deref(), Some("1"));
    assert!(a.iter().all(|c| c.target.law.is_some()), "{a:?}");
    spans_hold(s, &a);
    let s = "「지방공무원 임용령」(이하 “임용령”이라 한다) 제46조제1항, 같은 영 별표 8";
    let a = extract(s, "5", "3");
    assert_eq!(law(find(&a, "제46조제1항")), Some("지방공무원 임용령"));
    spans_hold(s, &a);
}

#[test]
fn b_list_continues_the_outside_law() {
    let s =
        "「민사집행법」 제280조제1항, 제281조, 제290조제2항 중 제288조제1항에 대한 부분, 제291조";
    let a = extract(s, "6", "3");
    assert!(a.iter().all(|c| law(c) == Some("민사집행법")), "{a:?}");
    assert!(a.iter().all(|c| !c.inherited));
    let s = "1. 「감염병의 예방 및 관리에 관한 법률」 제8조의2에 따른 감염병전문병원 및 제36조에 따른 감염병관리기관";
    let a = extract(s, "2_2", "0/1");
    let c = find(&a, "제36조");
    assert_eq!(law(c), Some("감염병의 예방 및 관리에 관한 법률"));
    assert!(c.inherited);
    let s = "7.「형법」 제2편제32장 강간과 추행의 죄 중 제297조(강간), 제297조의2(유사강간)";
    let a = extract(s, "8", "1/7");
    for ev in ["제297조", "제297조의2"] {
        let c = find(&a, ev);
        assert_eq!(law(c), Some("형법"), "{a:?}");
        assert!(c.reason.is_none(), "{a:?}");
    }
    spans_hold(s, &a);
    // A bare article after a clause that does not end in a connector stays here.
    let a = extract(
        "「민법」 제32조에 따라 설립된 법인은 제10조에 따른 신고를 하여야 한다.",
        "3",
        "1",
    );
    assert_eq!(law(find(&a, "제10조")), None);
    // The end of a sentence ends the list.
    let a = extract("「민법」 제32조를 준용한다. 제10조 및 제11조", "3", "1");
    assert_eq!(law(find(&a, "제10조")), None);
    assert_eq!(law(find(&a, "제11조")), None);
}

#[test]
fn c_same_law_decree_and_rule() {
    let a = extract(
        "이 규칙은 「지방재정법」 제48조와 같은 법 시행령 제53조 및 제54조 등에 따라",
        "1",
        "0",
    );
    assert_eq!(law(find(&a, "제53조")), Some("지방재정법 시행령"));
    assert_eq!(law(find(&a, "제54조")), Some("지방재정법 시행령"));
    let a = extract(
        "「초ㆍ중등교육법 시행령」 제90조제1항제10호의 산업수요 맞춤형 고등학교와 같은 법 시행령 제91조제1항에 따른",
        "8",
        "0/2",
    );
    assert_eq!(law(find(&a, "제91조제1항")), Some("초ㆍ중등교육법 시행령"));
    let a = extract("법 제3조 및 같은 법 시행령 제5조", "1", "1");
    assert_eq!(law(find(&a, "제5조")), Some("영"));
    // 같은 법 binds to the last law named, not to a self-citation in between.
    let a = extract(
        "「노동조합 및 노동관계조정법」 제29조, 이 법 제14조제1항 및 같은 법 제58조",
        "14",
        "1",
    );
    assert_eq!(
        law(find(&a, "같은 법 제58조")),
        Some("노동조합 및 노동관계조정법")
    );
    // Without any named law the number is still swallowed, as ambiguous.
    let a = extract("같은 법 시행령 제7조", "1", "1");
    assert_eq!(a.len(), 1, "{a:?}");
    assert_eq!(a[0].reason.as_deref(), Some("ambiguous"));
}

#[test]
fn d_bare_law_names() {
    let a = extract(
        "그러나 상법 제336조제2항과 제3항의 적용에 영향을 미치지 아니한다",
        "18",
        "0",
    );
    assert_eq!(law(find(&a, "상법 제336조제2항")), Some("상법"));
    assert_eq!(law(find(&a, "제3항")), Some("상법"));
    let a = extract(
        "상법 제452조와 동법 제583조제1항에서 준용하는 동법 제452조의",
        "37",
        "0",
    );
    assert!(a.iter().all(|c| law(c) == Some("상법")), "{a:?}");
    let a = extract("④ 마드리드 의정서 제4조의2(2)에 따른 신청", "183", "4");
    assert!(law(&a[0]).is_some_and(|l| l.ends_with("의정서")), "{a:?}");
    let s = "①공기업의경영구조개선및민영화에관한법률(이하 “법”이라 한다) 제11조의 규정에 의한";
    let a = extract(s, "2", "1");
    let c = find(&a, "제11조");
    assert_eq!(law(c), Some("공기업의경영구조개선및민영화에관한법률"));
    assert!(c.evidence.starts_with("공기업의"));
    spans_hold(s, &a);
    // A name the law list knows wins as a whole, even over several words.
    let known = |n: &str| n == "지방공무원 임용령";
    let a = extract_scoped(
        "지방공무원 임용령 제46조제1항에 따라",
        "5",
        "3",
        &mut Scope::default(),
        &known,
    );
    assert_eq!(law(&a[0]), Some("지방공무원 임용령"));
    // Ordinary nouns ending in 법 are not law names.
    let a = extract("그 방법 제3조에 따른", "1", "1");
    assert_eq!(law(&a[0]), None);
}

#[test]
fn e_quoted_words_are_not_references() {
    let s = "같은 법 제189조제1항 중 “제186조제1항”은 “제103조제1항”으로 본다.";
    let a = extract(s, "105", "3");
    for ev in ["제186조제1항", "제103조제1항"] {
        assert_eq!(find(&a, ev).reason.as_deref(), Some("quoted"), "{a:?}");
    }
    assert_ne!(
        find(&a, "같은 법 제189조제1항").reason.as_deref(),
        Some("quoted")
    );
    let a = extract(
        "같은 법 제90조 중 \"제44조제2항, 제69조제4항\"는 \"제8조\"로 본다",
        "14",
        "1",
    );
    let quoted = a
        .iter()
        .filter(|c| c.reason.as_deref() == Some("quoted"))
        .count();
    assert_eq!(quoted, 3, "{a:?}");
    // An unclosed quote does not swallow the rest of the text.
    let a = extract("“정의 제3조에 따른", "1", "1");
    assert!(a[0].reason.is_none());
}

#[test]
fn f_alias_and_particle() {
    let a = extract(
        "임용권자는 임용령 제41조제1항제1호부터 제4호까지의 규정 중",
        "19",
        "0",
    );
    assert_eq!(law(&a[0]), Some("임용령"));
    // `(이하 “인재원”이라 한다)이 법 제11조`: 이 is a particle and 법 the alias.
    let s = "「한국보건복지인재원법」(이하 “법”이라 한다)에 따른 한국보건복지인재원(이하 “인재원”이라 한다)이 법 제11조제1항에 따른";
    let a = extract(s, "2", "1");
    let c = find(&a, "제11조제1항");
    assert_eq!(law(c), Some("법"));
    spans_hold(s, &a);
}

fn art(n: u32, body: &str) -> String {
    format!(
        r#"<div class="lawcon"><p class="pty1_p4"><span class="bl"><label>제{n}조</label></span> {body}</p></div>"#
    )
}
fn page(id: &str, name: &str, body: &str) -> String {
    format!(r#"<input id="lsId" value="{id}"/><input id="lsNm" value="{name}"/>{body}"#)
}

#[test]
fn graph_resolves_bare_names_aliases_and_decrees() {
    let temp = common::Temp::new("refs_fp");
    let corpus = temp.path().join("corpus");
    fs::create_dir_all(corpus.join("web")).unwrap();
    let list = corpus.join("laws.jsonl");
    let rows = [
        json!({"법령명":"시험법","법령구분":"법률","mst":"1","ef_yd":"20261210"}),
        json!({"법령명":"시험법 시행령","법령구분":"대통령령","mst":"2","ef_yd":"20261210"}),
        json!({"법령명":"다른 시험법","법령구분":"법률","mst":"3","ef_yd":"20261210"}),
    ];
    let listed: String = rows.iter().map(|r| format!("{r}\n")).collect();
    fs::write(&list, listed).unwrap();
    let two = art(1, "본문") + &art(2, "본문");
    fs::write(
        corpus.join("web/2_20261210.html"),
        page("000002", "시험법 시행령", &two),
    )
    .unwrap();
    fs::write(
        corpus.join("web/3_20261210.html"),
        page("000003", "다른 시험법", &two),
    )
    .unwrap();
    let body = art(
        1,
        "「시험법 시행령」(이하 “하위령”이라 한다) 제2조에 따른다.",
    ) + &art(
        2,
        "다른시험법 제1조 및 같은 법 제2조. 하위령 제1조. 「다른 시험법」 제1조와 같은 법 시행령 제1조.",
    );
    fs::write(
        corpus.join("web/1_20261210.html"),
        page("000001", "시험법", &body),
    )
    .unwrap();
    let g = temp.path().join("graph");
    graph::run(&corpus, &list, &g).unwrap();
    let edges = graph::read_rows(&g.join("000001/1_20261210/edges.jsonl")).unwrap();
    let hit = |evidence: &str| -> &Value {
        edges
            .iter()
            .find(|r| {
                r["evidence"]
                    .as_str()
                    .is_some_and(|e| e.ends_with(evidence))
            })
            .unwrap_or_else(|| panic!("{evidence}: {edges:?}"))
    };
    let at = |r: &Value| (r["target_law"].clone(), r["target_key"].clone());
    let decree = json!("KR:decree:000002:20261210");
    let other = json!("KR:act:000003:20261210");
    assert_eq!(at(hit("한다) 제2조")), (decree.clone(), json!("2")));
    assert_eq!(at(hit("다른시험법 제1조")), (other.clone(), json!("1")));
    assert_eq!(at(hit("같은 법 제2조")), (other, json!("2")));
    assert_eq!(at(hit("하위령 제1조")), (decree, json!("1")));
    assert_eq!(hit("같은 법 시행령 제1조")["reason"], "name_unknown");
    assert!(
        edges
            .iter()
            .all(|r| r["target_law"] != "KR:act:000001:20261210"),
        "{edges:?}"
    );
}

#[test]
fn check_transfers_inherited_flag_to_faults() {
    let temp = common::Temp::new("refs_inherited");
    let corpus = temp.path().join("corpus");
    fs::create_dir_all(corpus.join("web")).unwrap();
    let list = corpus.join("laws.jsonl");
    let rows = [
        json!({"법령명":"시험법","법령구분":"법률","mst":"1","ef_yd":"20261210"}),
        json!({"법령명":"다른법","법령구분":"법률","mst":"2","ef_yd":"20261210"}),
    ];
    fs::write(
        &list,
        rows.iter().map(|r| format!("{r}\n")).collect::<String>(),
    )
    .unwrap();
    let other = art(1, "본문");
    fs::write(
        corpus.join("web/2_20261210.html"),
        page("000002", "다른법", &other),
    )
    .unwrap();
    let body = art(1, "「다른법」 제1조에 따른 기관 및 제99조에 따른 단체");
    fs::write(
        corpus.join("web/1_20261210.html"),
        page("000001", "시험법", &body),
    )
    .unwrap();
    let g = temp.path().join("graph");
    let c = temp.path().join("check");
    graph::run(&corpus, &list, &g).unwrap();
    lawgen::check::run(&g, &c).unwrap();
    let faults = graph::read_rows(&c.join("faults.jsonl")).unwrap();
    let f = faults
        .iter()
        .find(|r| r["target"] == "KR:act:000002:20261210#99")
        .unwrap_or_else(|| panic!("missing inherited fault: {faults:?}"));
    assert_eq!(f["inherited"], json!(true));
}

#[test]
fn cos_review_edge_cases() {
    // F01: Multi-word bare name ending in 법률 resolved via known().
    let known = |n: &str| n == "정보통신망 이용촉진 및 정보보호 등에 관한 법률";
    let a = extract_scoped(
        "정보통신망 이용촉진 및 정보보호 등에 관한 법률 제44조에 따른",
        "1",
        "1",
        &mut Scope::default(),
        &known,
    );
    assert_eq!(
        law(&a[0]),
        Some("정보통신망 이용촉진 및 정보보호 등에 관한 법률")
    );
    // F02: Inherited propagates across pure comma continuations.
    let a = extract("「민법」 제1조에 따른 기관 및 제99조, 제100조", "2", "1");
    assert!(find(&a, "제99조").inherited);
    assert!(find(&a, "제100조").inherited);
    // F04: Explicit self-reference inside parentheses stays on the citing law.
    let a = extract(
        "「민법」 제1조(이 법 제2조에 따른 경우는 제외한다)",
        "3",
        "1",
    );
    assert_eq!(law(find(&a, "제1조")), Some("민법"));
    assert_eq!(law(find(&a, "이 법 제2조")), None);
    // F05: Earlier old-particle delegation is not shadowed by later `으로`.
    let a = extract("대통령령이 정하는 사항은 총리령으로 정한다.", "4", "1");
    let delegs: Vec<&str> = a
        .iter()
        .filter(|c| c.kind == "delegation")
        .filter_map(|c| c.target.law.as_deref())
        .collect();
    assert_eq!(delegs, vec!["대통령령", "시행규칙"]);
    // F05b: `필요한 자료` is not misclassified as descriptive `한 자`.
    let a = extract(
        "대통령령으로 정하는 바에 따라 필요한 자료를 제출한다.",
        "5",
        "1",
    );
    assert_eq!(a.len(), 1);
    assert_eq!(a[0].kind, "delegation");
    // AIS Neon P0: `따라 서류를/서면으로` is NOT dropped by `따라서` check.
    for s in [
        "총리령으로 정하는 바에 따라 서류를 첨부하여 제출하여야 한다.",
        "국토교통부령으로 정하는 바에 따라 심의를 신청한 자에게 통보하여야 한다.",
        "대통령령으로 정한 기한 내에 제출한다.",
    ] {
        let a = extract(s, "6", "1");
        assert_eq!(a.len(), 1, "{s}: {a:?}");
        assert_eq!(a[0].kind, "delegation", "{s}: {a:?}");
    }
    assert!(extract("대통령령으로 정하는 바에 따라 신고한 사람", "6", "1").is_empty());
}
