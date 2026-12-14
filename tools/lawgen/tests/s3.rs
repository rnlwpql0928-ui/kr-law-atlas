mod common;
use common::Temp;
use lawgen::{check, graph, krlaw, lean, machine, results};
use serde_json::{Value, json};
use std::{collections::BTreeSet, fs, path::Path};

fn article(n: u32, body: &str, children: &str) -> String {
    format!(
        r#"<div class="lawcon"><p class="pty1_p4"><span class="bl"><label>제{n}조</label></span> {body}</p>{children}</div>"#
    )
}
fn page(id: &str, name: &str, articles: &str) -> String {
    format!(r#"<input id="lsId" value="{id}"/><input id="lsNm" value="{name}"/>{articles}"#)
}
fn para(text: &str) -> String {
    format!(r#"<p class="pty1_de2_1">{text}</p>"#)
}
fn item(text: &str) -> String {
    format!(r#"<p class="pty1_de2h">{text}</p>"#)
}

#[test]
fn rule_units() {
    assert_eq!(
        machine::authority_words("총리령 또는 법무부령으로 정한다"),
        vec!["부령", "총리령"]
    );
    assert_eq!(
        machine::authority_words("재정경제부령이 정하는"),
        vec!["부령"]
    );
    assert_eq!(
        machine::authority_words("대통령령으로 정하는"),
        vec!["대통령령"]
    );
    assert_eq!(
        machine::text_authority_words(
            "총리령 또는 법무부령으로 정하는 바에 따라 신고한 자 및 대통령령이 정하는 서류"
        ),
        vec!["대통령령", "부령", "총리령"]
    );
    assert!(machine::text_authority_words("법 제1조에서 “대통령령으로 정하는 자”란").is_empty());
    assert!(machine::text_authority_words("「대통령령으로 정하는 사항」이라는 문구").is_empty());
    assert!(machine::text_authority_words("‘대통령령으로 정하는 사항’이라는 문구").is_empty());
    assert_eq!(
        machine::text_authority_words("총리령 또는 부령으로 정할 수 있다"),
        vec!["부령", "총리령"]
    );
    assert_eq!(
        machine::text_authority_words("대통령령, 농림축산식품부령 또는 해양수산부령으로 정한다"),
        vec!["대통령령", "부령"]
    );
    assert_eq!(
        machine::authority_words("재정경제부령이 정하는 방법으로"),
        vec!["부령"]
    );
    assert_eq!(
        machine::basis_said("에서 “대통령령으로 정한 기한”이란").map(|x| x.0),
        Some("대통령령")
    );
    assert_eq!(
        machine::basis_said("에서 “대통령령이 정하는 사항”이란").map(|x| x.0),
        Some("대통령령")
    );
    assert_eq!(
        machine::basis_said("에서 “대통령령으로 정하는 자”란").map(|x| x.0),
        Some("대통령령")
    );
    assert_eq!(
        machine::basis_said("에 따라 국토교통부령으로 정하는 서류").map(|x| x.0),
        Some("부령")
    );
    assert_eq!(machine::basis_said("에 따른 신고"), None);
    assert_eq!(machine::basis_said("에 따라 신고한 자"), None);
    // Deadlines: before, same day, after; spacing variants are one date.
    let t = "2026년 1월 1일까지 하고, 2026 년 1 월 1 일까지 한다. 2026년 6월 1일까지. 2027년 1월 1일까지";
    let hits = machine::expired_hits(t, 20260601);
    assert_eq!(hits.len(), 1);
    assert_eq!(hits[0].0, 20260101);
    assert_eq!(&t[hits[0].1..hits[0].2], "2026년 1월 1일까지");
    assert!(machine::expired_hits("2026년 6월 1일까지", 20260601).is_empty());
    // Old names: Hangul left edge, allowed right edge, reused names.
    let current: BTreeSet<String> = ["고용노동부".to_owned()].into();
    let old = vec![
        ("고용노동부".to_owned(), "s".to_owned()),
        ("노동부".to_owned(), "s".to_owned()),
    ];
    assert!(machine::stale_hits("고용노동부장관이 정한다", &current, &old).is_empty());
    assert!(machine::stale_hits("노동부문 예산", &current, &old).is_empty());
    let hits = machine::stale_hits("(노동부장관)과 협의", &current, &old);
    assert_eq!(hits.len(), 1);
    assert_eq!(hits[0].0, "노동부");
    // Figures.
    assert_eq!(machine::korean_number("삼십오"), Some(35));
    assert_eq!(machine::korean_number("만이천"), Some(12_000));
    assert_eq!(machine::korean_number("이삼"), None);
    let f = machine::figure_hits("삼(4)명, 5(오)명, 1,000(천)원, 제이(2)");
    let slips: Vec<_> = f.iter().filter(|x| x.0 != x.1).collect();
    assert_eq!(f.len(), 3);
    assert_eq!(slips.len(), 1);
    assert_eq!((slips[0].0, slips[0].1), (4, 3));
    // Labels and KrLaw keys.
    assert_eq!(
        results::place_label("12_2", "3/2/1"),
        "제12조의2제3항제2호가목"
    );
    assert_eq!(results::place_label("5", "0/3_2"), "제5조제3호의2");
    assert_eq!(
        krlaw::label_key("제6조의2제1항제3호"),
        Some(("6_2".into(), Some("1".into())))
    );
    assert_eq!(krlaw::label_key("제8조"), Some(("8".into(), None)));
    assert_eq!(krlaw::reduce("9", "1/2/3"), ("9".into(), Some("1".into())));
    assert_eq!(krlaw::reduce("9", "0/2"), ("9".into(), None));
    let csv = results::csv(&[json!({"id":"a","words":"쉼표, \"따옴표\"\n줄"})]);
    assert!(csv.contains("\"쉼표, \"\"따옴표\"\"\n줄\""));
    let long = json!({"words":"가".repeat(600),"evidence_args":{},"matched":null});
    let light = results::explorer_row(&long, true);
    assert_eq!(light["words_cut"], true);
    assert!(light.get("evidence_args").is_none());
    assert_eq!(light["words"].as_str().unwrap().chars().count(), 500);
}

fn kernel_check(f: &Value, laws: &[check::LawData]) -> bool {
    let ev = &f["evidence"];
    let arg = |i: usize| ev["args"][i].as_str().unwrap_or("");
    let num = |i: usize| arg(i).parse::<u64>().unwrap();
    match ev["kind"].as_str().unwrap() {
        "noChildren" => {
            let law = laws.iter().find(|l| l.id == ev["law"]).unwrap();
            machine::no_children(
                law.section(ev["section_id"].as_str().unwrap()).unwrap(),
                arg(0),
            )
        }
        "noImpl" => {
            let sub = laws.iter().find(|l| l.id == ev["law"]).unwrap();
            let cites: Vec<&str> = ev["cites"]
                .as_array()
                .unwrap()
                .iter()
                .map(|v| v.as_str().unwrap())
                .collect();
            !sub.sections.is_empty() && !cites.contains(&arg(0))
        }
        "figures" => num(0) != num(1),
        "pastDate" => num(0) < num(1),
        "oldName" => !arg(0).is_empty() && !arg(1).is_empty(),
        "noDelegWord" => {
            let found: Vec<&str> = ev["found"]
                .as_array()
                .unwrap()
                .iter()
                .map(|v| v.as_str().unwrap())
                .collect();
            !arg(0).is_empty() && !found.contains(&arg(0))
        }
        other => panic!("unexpected evidence {other}"),
    }
}

fn write_corpus(corpus: &Path) {
    fs::create_dir_all(corpus.join("web")).unwrap();
    fs::create_dir_all(corpus.join("hierarchy")).unwrap();
    let rows = [
        json!({"법령명":"시험법","법령구분":"법률","mst":"1","ef_yd":"20260101","소관부처":"고용노동부"}),
        json!({"법령명":"시험법 시행령","법령구분":"대통령령","mst":"2","ef_yd":"20260101","소관부처":"고용노동부"}),
    ];
    fs::write(
        corpus.join("laws.jsonl"),
        rows.iter().map(|r| format!("{r}\n")).collect::<String>(),
    )
    .unwrap();
    let mut a = article(1, "① 신고 절차는 대통령령으로 정한다.", "");
    a.push_str(&article(2, "① 서류의 서식은 총리령으로 정한다.", ""));
    a.push_str(&article(3, "① 그 밖의 사항은 대통령령으로 정한다.", ""));
    a.push_str(&article(4, "① 다음 각 호의 사항을 신고한다.", ""));
    a.push_str(&article(
        5,
        "① 다음 각 호의 구분에 따라 처리한다.",
        &format!("{}{}", para("② 구분은 다음과 같다."), item("1. 갑")),
    ));
    a.push_str(&article(
        6,
        "① 이 조는 2026년 1월 1일까지 효력을 가진다. 다시 2026 년 1 월 1 일까지.",
        &format!(
            "{}{}",
            para("② 2026년 6월 1일까지 신청한다."),
            para("③ 2027년 1월 1일까지 신청한다.")
        ),
    ));
    a.push_str(&article(
        7,
        "① 노동부장관은 고용노동부장관과 협의하여 삼(4)명 이하로 하되 5(오)명은 아니며, 제9조제1항제2호에 따른 사람은 뺀다.",
        "",
    ));
    a.push_str(&article(
        8,
        "① 「옛시험법」 제2조에 따른 신고를 한 사람.",
        "",
    ));
    fs::write(
        corpus.join("web/1_20260101.html"),
        page("000001", "시험법", &a),
    )
    .unwrap();
    let mut d = article(
        1,
        "① 이 영은 「시험법」(이하 \"법\"이라 한다)의 시행에 필요한 사항을 정한다.",
        "",
    );
    d.push_str(&article(
        2,
        "① 법 제2조에서 “대통령령으로 정하는 서류”란 신청서를 말한다.",
        "",
    ));
    d.push_str(&article(
        3,
        "① 법 제1조에 따라 대통령령으로 정하는 사항은 신고서로 한다.",
        "",
    ));
    d.push_str(&article(4, "① 법 제1조에 따른 신고는 서면으로 한다.", ""));
    d.push_str(&article(
        5,
        "① 법 제9조에서 대통령령으로 정하는 것은 없다.",
        "",
    ));
    fs::write(
        corpus.join("web/2_20260101.html"),
        page("000002", "시험법 시행령", &d),
    )
    .unwrap();
    fs::write(corpus.join("hierarchy/1.json"),json!({"체계":{"하위법령":[{"종류":"대통령령","법령":"시험법 시행령","mst":"2","시행일자":"20260101"}]}}).to_string()).unwrap();
    fs::write(
        corpus.join("old.tsv"),
        "name\tsource\tfirst_ef_yd\tlast_ef_yd\tcount\n노동부\t시험 목록\t19810101\t20100704\t1\n고용노동부\t시험 목록\t20100705\t20280101\t1\n",
    )
    .unwrap();
}

#[test]
fn machine_lean_results_krlaw_end_to_end() {
    let temp = Temp::new("s3");
    let root = temp.path();
    let corpus = root.join("corpus");
    write_corpus(&corpus);
    let (g, c, m, l) = (
        root.join("graph"),
        root.join("check"),
        root.join("machine"),
        root.join("lean"),
    );
    graph::run(&corpus, &corpus.join("laws.jsonl"), &g).unwrap();
    check::run(&g, &c).unwrap();
    let old = corpus.join("old.tsv");
    machine::run(&machine::Args {
        graph: &g,
        corpus: &corpus,
        list: None,
        old_names: Some(&old),
        as_of: "20260601",
        out: &m,
    })
    .unwrap();
    let faults = graph::read_rows(&m.join("faults.jsonl")).unwrap();
    let by = |rule: &str| -> Vec<&Value> { faults.iter().filter(|f| f["rule"] == rule).collect() };
    let site_ends = |rule: &str, end: &str| {
        by(rule)
            .iter()
            .any(|f| f["site"].as_str().unwrap().ends_with(end))
    };
    // delegationGap: art 3 is not cited by the decree, art 1 is; art 2 has no sub law.
    assert_eq!(by("delegationGap").len(), 1, "{faults:#?}");
    assert!(site_ends("delegationGap", "000001:20260101#3-1"));
    let unresolved = graph::read_rows(&m.join("unresolved.jsonl")).unwrap();
    assert!(unresolved.iter().any(|u| u["rule"] == "delegationGap"
        && u["reason"] == "sub_missing"
        && u["from"].as_str().unwrap().ends_with("#2-1")));
    // basisGap: 법 제2조 carries 대통령령 but art 2 says 총리령; 법 제1조 matches; 「에 따른」 is not read.
    assert_eq!(by("basisGap").len(), 1);
    assert!(site_ends("basisGap", "000002:20260101#2-1"));
    assert_eq!(by("basisGap")[0]["evidence"]["found"], json!(["총리령"]));
    assert!(
        unresolved
            .iter()
            .any(|u| u["rule"] == "basisGap" && u["reason"] == "missing")
    );
    // missingList: no items under 제4조제1항; 제5조제1항 items sit under 제2항 (noted).
    assert_eq!(by("missingList").len(), 2);
    let five = by("missingList")
        .into_iter()
        .find(|f| f["site"].as_str().unwrap().ends_with("#5-1"))
        .unwrap();
    assert!(five["note"].as_str().unwrap().contains("2/1"));
    assert_eq!(five["method"], "proof");
    // expired: one per node and date, only before as-of.
    assert_eq!(by("expired").len(), 1);
    assert!(site_ends("expired", "#6-1"));
    // staleName and figureSlip.
    assert_eq!(by("staleName").len(), 1);
    assert_eq!(by("staleName")[0]["matched"]["text"], "노동부");
    assert_eq!(by("figureSlip").len(), 1);
    // Every candidate satisfies the kernel check form it will be given.
    let laws = check::load_laws(&g).unwrap();
    for f in &faults {
        assert!(kernel_check(f, &laws), "{f}");
    }
    // Lean: proof and machine faults in F.
    lean::run(&g, &c, &l, None, 400, 1500, Some(&m)).unwrap();
    let fa = fs::read_to_string(l.join("LawKr/Laws/L000001/F.lean")).unwrap();
    for needle in [
        ".noImpl",
        ".noChildren",
        ".pastDate 20260101 20260601",
        ".oldName \"노동부\"",
        ".figures 4 3",
        ".noArticle",
        "faults_ok",
    ] {
        assert!(fa.contains(needle), "{needle}\n{fa}");
    }
    let fd = fs::read_to_string(l.join("LawKr/Laws/L000002/F.lean")).unwrap();
    assert!(
        fd.contains(".noDelegWord \"대통령령\" [\"총리령\"]"),
        "{fd}"
    );
    // Results twice: CSV and JSONL bytes equal, SQLite rows equal.
    let run = |out: &Path, ex: &Path| {
        results::run(&results::Args {
            check: &c,
            machine: &m,
            graph: &g,
            out,
            explorer: Some(ex),
            fetch_log: None,
            generated_at: Some("2026-12-11T00:00:00Z"),
        })
        .unwrap();
    };
    let (r1, r2, e1) = (root.join("r1"), root.join("r2"), root.join("e1"));
    run(&r1, &e1);
    run(&r2, &root.join("e2"));
    for f in [
        "faults.csv",
        "faults.jsonl",
        "by_family/reference.jsonl",
        "by_family/outdated.jsonl",
        "summary.json",
    ] {
        assert_eq!(
            fs::read(r1.join(f)).unwrap(),
            fs::read(r2.join(f)).unwrap(),
            "{f}"
        );
    }
    let rows = graph::read_rows(&r1.join("faults.jsonl")).unwrap();
    let proof = graph::read_rows(&c.join("faults.jsonl")).unwrap().len();
    assert_eq!(rows.len(), proof + faults.len());
    let dg = rows.iter().find(|r| r["kind"] == "delegationGap").unwrap();
    assert_eq!(dg["basis"], "mechanical");
    assert_eq!(dg["cross_tier"], true);
    assert_eq!(dg["target_law_kind"], "대통령령");
    assert_eq!(dg["site_label"], "제3조제1항");
    assert!(
        dg["source_url"]
            .as_str()
            .unwrap()
            .ends_with("lsiSeq=1&efYd=20260101")
    );
    let ml = rows.iter().find(|r| r["kind"] == "missingList").unwrap();
    assert_eq!(ml["basis"], "proved");
    let sql = |p: &Path| -> Vec<String> {
        let conn = rusqlite::Connection::open(p.join("faults.sqlite")).unwrap();
        let mut st = conn
            .prepare("SELECT id || '|' || kind || '|' || words FROM faults ORDER BY id")
            .unwrap();
        st.query_map([], |r| r.get::<_, String>(0))
            .unwrap()
            .map(Result::unwrap)
            .collect()
    };
    assert_eq!(sql(&r1).len(), rows.len());
    assert_eq!(sql(&r1), sql(&r2));
    let summary: Value =
        serde_json::from_slice(&fs::read(r1.join("summary.json")).unwrap()).unwrap();
    assert_eq!(summary["as_of"], "20260601");
    assert_eq!(summary["by_family"]["logic"]["total"], 0);
    assert!(summary["by_tier"]["법률"]["faults"].as_u64().unwrap() > 0);
    let js = fs::read_to_string(e1.join("faults.js")).unwrap();
    assert!(js.starts_with("window.LAW_FAULTS = ["));
    assert!(
        fs::read_to_string(e1.join("summary.js"))
            .unwrap()
            .starts_with("window.LAW_SUMMARY = {")
    );
    // KrLaw: key match with item reduction, no match, out of scope, old law name, control row.
    let items = root.join("items.tsv");
    fs::write(&items, "src\tid\tfamily\tclass\tverdict\tgrade\tciting_law\tciting_art\ttarget_law\ttarget_art\tsaving_clause\tnote\n\
final\tK1\treference\tarticleMissing\tbroken\tcertain\t시험법\t제7조\t시험법\t제9조제1항\t\t\n\
final\tK2\treference\tarticleDeleted\tbroken\tcertain\t시험법\t제1조\t다른법\t제3조\t\t\n\
final\tK3\treference\tarticleDeleted\tbroken\tcertain\t없는법\t제1조\t시험법\t제1조\t\t\n\
outdated\tN1\toutdated\tstaleActName\trenamed_deemed\tprobable\t시험법\t제8조\t옛시험법\t제2조\t\t\n\
final\tK4\texcluded\tarticleMissing\tdata_issue\t\t시험법\t제7조\t시험법\t제9조\t\t\n\
final\tK5\treference\tarticleDeleted\tbroken\tcertain\t시험법\t제8조\t옛시험법\t제2조\t\t\n").unwrap();
    let k = root.join("krlaw");
    krlaw::run(&krlaw::Args {
        items: &items,
        results: &r1,
        graph: &g,
        out: &k,
    })
    .unwrap();
    let cmp = fs::read_to_string(k.join("krlaw_compare.tsv")).unwrap();
    let get = |id: &str| -> Vec<String> {
        cmp.lines()
            .find(|l| l.split('\t').nth(1) == Some(id))
            .unwrap()
            .split('\t')
            .map(str::to_owned)
            .collect()
    };
    assert_eq!(get("K1")[10], "both");
    assert!(get("K1")[11].contains("danglingRef"));
    assert_eq!(get("K2")[10], "krlaw_only");
    assert_eq!(get("K3")[10], "out_of_scope");
    assert_eq!(get("N1")[10], "both");
    assert!(get("N1")[11].ends_with("#8-1"));
    assert_eq!(get("K4")[10], "both");
    assert_eq!(get("K4")[12], "yes");
    assert_eq!(get("K5")[10], "ours_unresolved");
    let ks: Value =
        serde_json::from_slice(&fs::read(k.join("krlaw_compare_summary.json")).unwrap()).unwrap();
    assert_eq!(ks["attribution"], krlaw::ATTRIBUTION);
    assert_eq!(ks["negative_control"]["rows"], 1);
    assert_eq!(ks["ours_considered"]["rows"], 1);
    assert_eq!(ks["ours_only"], 0);
}
