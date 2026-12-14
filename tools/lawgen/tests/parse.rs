mod common;
use common::Temp;
use lawgen::{
    parse::{parse_file, parse_html},
    sha256,
};
use std::{fs, path::Path};
const META: &str =
    r#"<input id="lsId" name="lsId" value="010123"/><input id="lsNm" value="시험법"/>"#;
fn html(stem: &str, label: &str, body: &str, lines: &str) -> String {
    format!(
        r#"<a name="J{stem}" id="J{stem}"></a><div class="lawcon"><p class="pty1_p4"><input name="joNoList" value="{stem}:000000:123"><span class="bl"><label>{label}</label></span> {body}</p>{lines}</div>"#
    )
}
fn parse(s: &str) -> lawgen::parse::Parsed {
    parse_html(
        &format!("{META}{s}"),
        "법률",
        "123",
        "20261210",
        "test.html",
    )
    .unwrap()
}
fn n<'a>(p: &'a lawgen::parse::Parsed, s: &str) -> &'a serde_json::Value {
    let id = format!("KR:act:010123:20261210#{s}");
    p.nodes.iter().find(|v| v["id"] == id).unwrap()
}
#[test]
fn structure_and_canonical() {
    let p = parse(&html(
        "2:2",
        "제2조의2(정의)",
        "①  첫째&nbsp; &amp; “말” <a onclick=\"javascript:fncLsLawPop('123','JO','');\">제3조</a><img src=\"/LSW/flDownload.do?flSeq=7\">",
        r#"<p class="pty1_de2h">3의2. 셋</p><p class="pty1_de3">가. 가</p><p class="pty1_de4_1">1) 세목</p><p class="pty1_de3">나. 나</p><p class="pty1_de3">하. 하</p><p class="pty1_de3">거. 거</p><p class="pty1_de2">[제목개정 2020. 1. 1.]</p><p class="pty1_de2_1">② 둘째</p><p class="pty1_de2_1">② 중복</p><p class="pty1_de3">4. 클래스 다름</p>"#,
    ));
    let first = "① 첫째 & “말” 제3조[그림:7]";
    assert_eq!(n(&p, "2_2-1")["text"], first);
    assert_eq!(n(&p, "2_2-1")["web_text_sha256"], sha256(first.as_bytes()));
    assert_eq!(n(&p, "2_2-1")["images"][0], "7");
    assert_eq!(n(&p, "2_2-1")["web_links"][0]["arguments"][0], "123");
    assert_eq!(n(&p, "2_2-1-3_2-1-1")["kind"], "subsubitem");
    assert_eq!(n(&p, "2_2-1-3_2-2")["label"], "나.");
    assert_eq!(n(&p, "2_2-1-3_2-14")["label"], "하.");
    assert_eq!(n(&p, "2_2-1-3_2-15")["label"], "거.");
    assert_eq!(n(&p, "2_2-2~2")["text"], "② 중복");
    assert_eq!(n(&p, "2_2-2~2-4")["kind"], "item");
    let block = &p.blocks["KR:act:010123:20261210#2_2"];
    assert_eq!(
        block,
        &format!(
            "제2조의2(정의)\n{first}\n3의2. 셋\n가. 가\n1) 세목\n나. 나\n하. 하\n거. 거\n② 둘째\n② 중복\n4. 클래스 다름"
        )
    );
    assert_eq!(n(&p, "2_2")["web_block_sha256"], sha256(block.as_bytes()));
    assert_eq!(n(&p, "2_2")["notes"][0], "[제목개정 2020. 1. 1.]");
    assert!(
        p.diagnostics
            .iter()
            .any(|d| d["code"] == "duplicate_designation")
    );
    assert!(
        p.diagnostics
            .iter()
            .any(|d| d["code"] == "class_designation_mismatch")
    );
}
#[test]
fn unnumbered_deleted_headings_addenda() {
    let raw = format!(
        r#"<p class="gtit" data-joidfull="000100">제1장 총칙</p>{}{}<p class="pty3">부&nbsp; 칙 &lt;법률&gt;</p><p class="pty3_dep1">제1조 부칙</p>"#,
        html(
            "1:0",
            "제1조(목적)",
            "본문",
            r#"<p class="pty1_de2_1"> </p><p class="pty1_de2h">1. 호</p>"#
        ),
        html("3:0", "제3조", "삭제 &lt;2015. 2. 3.&gt;", "")
    );
    let p = parse(&raw);
    assert_eq!(n(&p, "1")["text"], "제1조(목적) 본문");
    assert_eq!(n(&p, "1-0")["text"], "본문");
    assert_eq!(n(&p, "1-0-1")["parent"], "KR:act:010123:20261210#1-0");
    assert_eq!(n(&p, "3")["deleted"], true);
    assert_eq!(n(&p, "3-0")["deleted"], true);
    assert_eq!(p.headings.len(), 1);
    assert_eq!(p.addenda.len(), 2);
    assert_eq!(p.blocks.len(), 2);
}
#[test]
fn moved_and_range_deleted() {
    let p = parse(&format!(
        "{}{}",
        html(
            "1:0",
            "제1조",
            "",
            r#"<p class="pty1_de2">[종전 제1조는 제2조로 이동 &lt;2020. 1. 1.&gt;]</p>"#
        ),
        html("3:0", "제3조", "부터 제5조까지 삭제", "")
    ));
    assert_eq!(n(&p, "1")["status"], "moved");
    assert!(
        !p.nodes
            .iter()
            .any(|v| v["id"] == "KR:act:010123:20261210#1-0")
    );
    for key in ["3", "4", "5"] {
        assert_eq!(n(&p, key)["status"], "deleted");
    }
}
#[test]
fn fullwidth_indentation_kept_but_designation_recognized() {
    let p = parse(&html(
        "1:0",
        "제1조(목적)",
        "① 본문",
        r#"<p class="pty1_de2h">1. 호</p><p class="pty1_de3">가. 목</p><p class="pty1_de4_1">　 1) 세목</p>"#,
    ));
    let v = n(&p, "1-1-1-1-1");
    assert_eq!(v["text"], "　 1) 세목");
    assert_eq!(v["label"], "1)");
    assert_eq!(v["web_text_sha256"], sha256("　 1) 세목".as_bytes()));
}
#[test]
fn nested_subsubitem_has_own_parent() {
    let p = parse(&html(
        "1:0",
        "제1조",
        "① 본문",
        r#"<p class="pty1_de2h">1. 호</p><p class="pty1_de3">가. 목</p><p class="pty1_de4_1">1) 세목</p><p class="pty1_de4_1">가) 세세목</p><p class="pty1_de4_1">나) 세세목</p><p class="pty1_de4_1">2) 세목</p>"#,
    ));
    assert_eq!(
        n(&p, "1-1-1-1-1-1")["parent"],
        "KR:act:010123:20261210#1-1-1-1-1"
    );
    assert_eq!(n(&p, "1-1-1-1-1-2")["label"], "나)");
    assert_eq!(n(&p, "1-1-1-1-2")["label"], "2)");
    assert!(
        !p.diagnostics
            .iter()
            .any(|d| d["code"] == "duplicate_designation")
    );
}
#[test]
fn malformed_html_no_panic() {
    let broken =
        format!("{META}<div class=\"lawcon\"><p class=\"pty1_p4\"><label>제1조(목적)</label> 본문");
    let p = parse_html(&broken, "법률", "123", "20261210", "test.html").unwrap();
    assert!(!p.diagnostics.is_empty());
    assert!(parse_html(&format!("{META}<p"), "법률", "123", "20261210", "test.html").is_err());
}
#[test]
fn all_pilot_deterministic() {
    let temp = Temp::new("pilot");
    let root = Path::new(env!("CARGO_MANIFEST_DIR")).join("fixtures");
    let tsv = fs::read_to_string(root.join("pilot20.tsv")).unwrap();
    let mut count = 0;
    for line in tsv.lines() {
        let f: Vec<_> = line.split('\t').collect();
        let html = root.join("web").join(format!("{}_{}.html", f[0], f[1]));
        let p = parse_file(&html, f[2], f[0], f[1]).unwrap_or_else(|e| panic!("{}: {e}", f[0]));
        let p2 = parse_file(&html, f[2], f[0], f[1]).unwrap();
        assert!(!p.blocks.is_empty(), "{}", f[0]);
        let a = temp.path().join("a");
        let b = temp.path().join("b");
        p.write(&a).unwrap();
        p2.write(&b).unwrap();
        for name in [
            "nodes.jsonl",
            "addenda.jsonl",
            "headings.jsonl",
            "diagnostics.jsonl",
            "meta.json",
        ] {
            assert_eq!(
                fs::read(a.join(name)).unwrap(),
                fs::read(b.join(name)).unwrap(),
                "{} {name}",
                f[0]
            );
        }
        println!(
            "{} {} articles={} nodes={} diagnostics={}",
            f[0],
            f[3],
            p.blocks.len(),
            p.nodes.len(),
            p.diagnostics.len()
        );
        count += 1;
    }
    assert_eq!(count, 20);
}
