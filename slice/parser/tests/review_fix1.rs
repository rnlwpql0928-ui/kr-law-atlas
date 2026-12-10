use serde_json::{json, Value};
use std::{
    collections::BTreeSet,
    fs,
    path::{Path, PathBuf},
    process::{Command, Output},
    sync::atomic::{AtomicUsize, Ordering},
};

const ACT: &str = "KR:act:010513:20261209";
const DECREE: &str = "KR:decree:010817:20261209";
const RULE: &str = "KR:rule:010820:20261020";
const LOWER: &str = "자본시장과 금융투자업에 관한 법률 시행령";
static NEXT: AtomicUsize = AtomicUsize::new(0);

struct Case(PathBuf);
impl Case {
    fn new() -> Self {
        let p = PathBuf::from(env!("CARGO_MANIFEST_DIR"))
            .join("target")
            .join(format!(
                "review1-{}-{}",
                std::process::id(),
                NEXT.fetch_add(1, Ordering::Relaxed)
            ));
        fs::create_dir_all(&p).unwrap();
        Self(p)
    }
    fn copy(&self, name: &str) -> [PathBuf; 3] {
        let paths = inputs();
        paths.each_ref().map(|p| {
            let dest = self
                .0
                .join(name)
                .join(p.parent().unwrap().file_name().unwrap())
                .join(p.file_name().unwrap());
            copy_tree(p, &dest);
            dest
        })
    }
    fn graph(&self, paths: &[PathBuf; 3], name: &str) -> Value {
        let out = self.0.join(format!("{name}.json"));
        ok(build(paths)
            .arg("--all")
            .arg("--out-dir")
            .arg(self.0.join(name))
            .arg("--bundle")
            .arg(&out));
        read(&out)
    }
}
impl Drop for Case {
    fn drop(&mut self) {
        let _ = fs::remove_dir_all(&self.0);
    }
}
fn copy_tree(src: &Path, dst: &Path) {
    fs::create_dir_all(dst).unwrap();
    for entry in fs::read_dir(src).unwrap() {
        let entry = entry.unwrap();
        let dest = dst.join(entry.file_name());
        if entry.file_type().unwrap().is_dir() {
            copy_tree(&entry.path(), &dest);
        } else {
            fs::copy(entry.path(), dest).unwrap();
        }
    }
}
fn fixtures() -> PathBuf {
    PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../fixtures/lawgokr")
}
fn inputs() -> [PathBuf; 3] {
    [
        "010513/289411_20261209",
        "010817/292487_20261209",
        "010820/291415_20261020",
    ]
    .map(|s| fixtures().join(s))
}
fn cli() -> Command {
    Command::new(env!("CARGO_BIN_EXE_lawslice"))
}
fn build(paths: &[PathBuf; 3]) -> Command {
    let mut c = cli();
    c.arg("build")
        .arg("--law")
        .arg(&paths[0])
        .arg("--decree")
        .arg(&paths[1])
        .arg("--rule")
        .arg(&paths[2]);
    c
}
fn run(c: &mut Command) -> Output {
    c.output().unwrap()
}
fn ok(c: &mut Command) -> String {
    let o = run(c);
    assert!(o.status.success(), "{}", String::from_utf8_lossy(&o.stderr));
    String::from_utf8(o.stdout).unwrap()
}
fn read(p: &Path) -> Value {
    serde_json::from_slice(&fs::read(p).unwrap()).unwrap()
}
fn change(p: &Path, f: impl FnOnce(&mut Value)) {
    let mut outer = read(p);
    let mut inner: Value =
        serde_json::from_str(outer["result"]["content"][0]["text"].as_str().unwrap()).unwrap();
    f(&mut inner);
    outer["result"]["content"][0]["text"] = json!(inner.to_string());
    fs::write(p, outer.to_string()).unwrap();
}
fn has_node(g: &Value, id: &str) -> bool {
    g["nodes"].as_array().unwrap().iter().any(|n| n["id"] == id)
}
fn unparsed<'a>(g: &'a Value, file: &str) -> &'a str {
    g["unparsed"]
        .as_array()
        .unwrap()
        .iter()
        .find(|n| n["file"] == file)
        .unwrap_or_else(|| panic!("missing diagnostic for {file}"))["reason"]
        .as_str()
        .unwrap()
}
fn range_targets(g: &Value, source: &str, evidence: &str) -> BTreeSet<(String, bool)> {
    g["edges"]
        .as_array()
        .unwrap()
        .iter()
        .filter(|e| e["evidence"] == evidence && e["from"] == source)
        .map(|e| {
            (
                e["to"].as_str().unwrap().to_owned(),
                e["resolved"].as_bool().unwrap(),
            )
        })
        .collect()
}
fn expected_targets(prefix: &str, parts: &[&str]) -> BTreeSet<(String, bool)> {
    parts
        .iter()
        .map(|s| (format!("{prefix}{s}"), true))
        .collect()
}
fn synthetic_paragraphs(p: &Path, text: &str) {
    change(p, |v| {
        v["항"] = json!([
            {"항번호":"①","내용":format!("① 시험용 가짜 조문. {text}"),"호":[
                {"호번호":"1.","내용":"1. 시험용 가짜 조문. 가목부터 다목까지.","목":[
                    {"목번호":"가.","내용":"가. 시험용 가짜 조문"},
                    {"목번호":"다.","내용":"다. 시험용 가짜 조문"}
                ]},
                {"호번호":"1의2.","내용":"1의2. 시험용 가짜 조문"},
                {"호번호":"2.","내용":"2. 시험용 가짜 조문"}]},
            {"항번호":"③","내용":"③ 시험용 가짜 조문"}
        ])
    });
}
#[test]
fn r1_wrong_law_name() {
    let c = Case::new();
    let p = c.copy("input");
    change(&p[0].join("articles/172.json"), |v| {
        v["법령명"] = json!("시험용 가짜 법령")
    });
    let g = c.graph(&p, "out");
    assert!(!has_node(&g, &format!("{ACT}#172")));
    assert!(unparsed(&g, "articles/172.json").contains("법령명"));
}
#[test]
fn r1_wrong_effective_date() {
    let c = Case::new();
    let p = c.copy("input");
    change(&p[0].join("articles/172.json"), |v| {
        v["법령_시행일자"] = json!("20261208")
    });
    let g = c.graph(&p, "out");
    assert!(!has_node(&g, &format!("{ACT}#172")));
    assert!(unparsed(&g, "articles/172.json").contains("법령_시행일자"));
}
#[test]
fn r2_not_found_has_no_node() {
    let c = Case::new();
    let p = c.copy("input");
    fs::create_dir_all(p[2].join("articles")).unwrap();
    fs::copy(
        fixtures().join("samples/article_not_found_010820_999.json"),
        p[2].join("articles/999.json"),
    )
    .unwrap();
    let g = c.graph(&p, "out");
    assert!(!has_node(&g, &format!("{RULE}#999")));
    assert!(!unparsed(&g, "articles/999.json").is_empty());
}
#[test]
fn r2_broken_outer_json() {
    let c = Case::new();
    let p = c.copy("input");
    fs::write(p[0].join("articles/172.json"), "{").unwrap();
    let g = c.graph(&p, "out");
    assert!(!has_node(&g, &format!("{ACT}#172")));
    assert!(!unparsed(&g, "articles/172.json").is_empty());
}
#[test]
fn r2_broken_inner_json() {
    let c = Case::new();
    let p = c.copy("input");
    let f = p[0].join("articles/172.json");
    let mut outer = read(&f);
    outer["result"]["content"][0]["text"] = json!("{");
    fs::write(f, outer.to_string()).unwrap();
    let g = c.graph(&p, "out");
    assert!(!has_node(&g, &format!("{ACT}#172")));
    assert!(!unparsed(&g, "articles/172.json").is_empty());
}
#[test]
fn r3_filename_mismatch_and_duplicate() {
    let c = Case::new();
    let p = c.copy("input");
    fs::copy(
        p[0].join("articles/172.json"),
        p[0].join("articles/171.json"),
    )
    .unwrap();
    let g = c.graph(&p, "out");
    let node = g["nodes"]
        .as_array()
        .unwrap()
        .iter()
        .find(|n| n["id"] == format!("{ACT}#172"))
        .unwrap();
    assert_eq!(node["source"]["file"], "articles/172.json");
    assert!(!has_node(&g, &format!("{ACT}#171")));
    assert!(unparsed(&g, "articles/171.json").contains("filename"));
}
#[test]
fn r3_branch_mismatch() {
    let c = Case::new();
    let p = c.copy("input");
    fs::copy(
        p[1].join("articles/387_2.json"),
        p[1].join("articles/387_1.json"),
    )
    .unwrap();
    let g = c.graph(&p, "out");
    let node = g["nodes"]
        .as_array()
        .unwrap()
        .iter()
        .find(|n| n["id"] == format!("{DECREE}#387_2"))
        .unwrap();
    assert_eq!(node["source"]["file"], "articles/387_2.json");
    assert!(unparsed(&g, "articles/387_1.json").contains("filename"));
}
#[test]
fn r4_empty_item_and_subitem_are_lines() {
    let c = Case::new();
    let p = c.copy("input");
    let f = p[0].join("articles/172.json");
    let outer = read(&f);
    let inner: Value =
        serde_json::from_str(outer["result"]["content"][0]["text"].as_str().unwrap()).unwrap();
    let body = inner["본문"].as_str().unwrap();
    change(
        &f,
        |v| v["항"] = json!([{"항번호":"①","내용":"① 시험용 가짜 조문","호":[{"호번호":"1.","내용":"","목":[{"목번호":"가.","내용":"가. 시험용 가짜 조문"},{"목번호":"나.","내용":""}]}]}]),
    );
    let g = c.graph(&p, "out");
    let n = g["nodes"]
        .as_array()
        .unwrap()
        .iter()
        .find(|n| n["id"] == format!("{ACT}#172"))
        .unwrap();
    let expected = format!("{body}\n① 시험용 가짜 조문\n\n가. 시험용 가짜 조문\n");
    assert_eq!(n["block_sha256"], lawslice::sha256(expected.as_bytes()));
}
#[test]
fn r5_ranges_use_existing_siblings_and_branches() {
    let c = Case::new();
    let p = c.copy("input");
    synthetic_paragraphs(
        &p[0].join("articles/172.json"),
        "제1호부터 제2호까지. 제1항부터 제3항까지. 제1호부터 제4호까지. 제1호의2부터 제2호까지.",
    );
    let g = c.graph(&p, "out");
    let source = format!("{ACT}#172-1");
    assert_eq!(
        range_targets(&g, &source, "제1호부터 제2호까지"),
        expected_targets(&format!("{ACT}#172-1-"), &["1", "1_2", "2"])
    );
    assert_eq!(
        range_targets(&g, &source, "제1호의2부터 제2호까지"),
        expected_targets(&format!("{ACT}#172-1-"), &["1_2", "2"])
    );
    assert_eq!(
        range_targets(&g, &source, "제1항부터 제3항까지"),
        expected_targets(&format!("{ACT}#172-"), &["1", "3"])
    );
    assert_eq!(
        range_targets(&g, &format!("{source}-1"), "가목부터 다목까지"),
        expected_targets(&format!("{ACT}#172-1-1-"), &["1", "3"])
    );
    let mut expected = expected_targets(&format!("{ACT}#172-1-"), &["1", "1_2", "2"]);
    expected.insert((format!("{ACT}#172-1-4"), false));
    assert_eq!(range_targets(&g, &source, "제1호부터 제4호까지"), expected);
}
#[test]
fn r5_article_range_missing_end() {
    let c = Case::new();
    let p = c.copy("input");
    change(&p[1].join("articles/194.json"), |v| {
        v["본문"] = json!(
            "제194조(단기매매차익 반환대상 직원의 범위) 시험용 가짜 조문. 제194조부터 제200조까지."
        )
    });
    let g = c.graph(&p, "out");
    let mut expected = expected_targets(
        &format!("{DECREE}#"),
        &["194", "195", "196", "197", "198", "199"],
    );
    expected.insert((format!("{DECREE}#200"), false));
    assert_eq!(
        range_targets(&g, &format!("{DECREE}#194-0"), "제194조부터 제200조까지"),
        expected
    );
}
#[test]
fn r6_newline_in_range() {
    let c = Case::new();
    let p = c.copy("input");
    synthetic_paragraphs(&p[0].join("articles/172.json"), "제1항부터\n제3항까지.");
    let g = c.graph(&p, "out");
    assert_eq!(
        range_targets(&g, &format!("{ACT}#172-1"), "제1항부터\n제3항까지"),
        expected_targets(&format!("{ACT}#172-"), &["1", "3"])
    );
}
#[test]
fn r7_bundle_inside_output_rejected_before_write() {
    let c = Case::new();
    let p = c.copy("input");
    let out = c.0.join("out");
    let dest = out.join("010513/289411_20261209/nodes.jsonl");
    let o = run(build(&p)
        .current_dir(&c.0)
        .args(["--all", "--out-dir", "out", "--bundle"])
        .arg(&dest));
    assert_eq!(o.status.code(), Some(2));
    assert!(!out.exists());
}
#[test]
fn r7_bundle_dot_dot_and_non_shard_rejected() {
    let c = Case::new();
    let p = c.copy("input");
    let out = c.0.join("out");
    let o = run(build(&p).current_dir(&c.0).args([
        "--all",
        "--out-dir",
        "out",
        "--bundle",
        "./out/../out/extra.json",
    ]));
    assert_eq!(o.status.code(), Some(2));
    assert!(!out.exists());
}
#[test]
fn r8_diagnostics_in_shards() {
    let c = Case::new();
    let p = c.copy("input");
    change(&p[1].join("articles/196.json"), |v| {
        v["본문"] = json!("제196조(단기매매차익 반환면제 증권) 법 제172조제1항제1호에서 \"대통령령으로 정하는 시험용 가짜 조문\"이란 다음과 같다.")
    });
    let out = c.0.join("out");
    ok(build(&p).args(["--all", "--out-dir"]).arg(&out));
    let d = out.join("010817/292487_20261209");
    let lines = fs::read_to_string(d.join("diagnostics.jsonl")).unwrap();
    let rows: Vec<Value> = lines
        .lines()
        .map(|l| serde_json::from_str(l).unwrap())
        .collect();
    assert!(rows
        .iter()
        .any(|r| r["kind"] == "delegation_phrase_not_found"
            && r["node"] == format!("{DECREE}#196-0")
            && r["text"] == "대통령령으로 정하는 시험용 가짜 조문"));
    assert_eq!(read(&d.join("meta.json"))["diagnostics"], rows.len());
    let rule = out.join("010820/291415_20261020");
    assert_eq!(fs::read(rule.join("diagnostics.jsonl")).unwrap(), b"");
    assert_eq!(read(&rule.join("meta.json"))["diagnostics"], 0);
}
fn compare(c: &Case, graph: &Path, three: &Path) -> (Output, PathBuf) {
    let report = c.0.join("report.csv");
    (
        run(cli()
            .args(["compare", "--graph"])
            .arg(graph)
            .arg("--three-tier-dir")
            .arg(three)
            .arg("--report")
            .arg(&report)),
        report,
    )
}
fn graph_path(c: &Case, p: &[PathBuf; 3]) -> PathBuf {
    let f = c.0.join("graph.json");
    ok(build(p).args(["--article", "172", "--out"]).arg(&f));
    f
}
#[test]
fn r9_wrong_law_id_rejected() {
    let c = Case::new();
    let p = c.copy("input");
    let g = graph_path(&c, &p);
    let three = p[0].join("three_tier");
    change(&three.join("172.json"), |v| v["법령ID"] = json!("999999"));
    let (o, report) = compare(&c, &g, &three);
    assert_eq!(o.status.code(), Some(2));
    assert!(!report.exists());
}
fn assert_unresolved_pair(remove_node: bool) {
    let c = Case::new();
    let p = c.copy("input");
    let f = graph_path(&c, &p);
    let mut g = read(&f);
    let target = format!("{DECREE}#194");
    if remove_node {
        g["nodes"]
            .as_array_mut()
            .unwrap()
            .retain(|n| n["id"] != target);
    } else {
        let e = g["edges"]
            .as_array_mut()
            .unwrap()
            .iter_mut()
            .find(|e| e["kind"] == "delegation" && e["to"] == target)
            .unwrap();
        e["resolved"] = json!(false);
    }
    fs::write(&f, g.to_string()).unwrap();
    let (o, report) = compare(&c, &f, &p[0].join("three_tier"));
    if remove_node {
        // T1 requires nonexistent delegation endpoints to be input errors.
        assert_eq!(o.status.code(), Some(2));
        assert!(String::from_utf8_lossy(&o.stderr).contains(&target));
        assert!(!report.exists());
        return;
    }
    assert!(o.status.success());
    let stdout = String::from_utf8(o.stdout).unwrap();
    assert_eq!(stdout, "three_tier_only_outside_graph=0\nmatch=5 graph_only=0 three_tier_only=1 law_articles=2 with_pairs=2 graph_unresolved=1\n");
    let csv = fs::read_to_string(report).unwrap();
    assert!(csv
        .lines()
        .any(|l| l == format!("172,{LOWER},194,graph_unresolved")));
    assert!(!csv.lines().any(|l| l == format!("172,{LOWER},194,match")));
}
#[test]
fn r9_unresolved_edge_is_not_match() {
    assert_unresolved_pair(false);
}
#[test]
fn r9_missing_target_is_not_match() {
    assert_unresolved_pair(true);
}
#[test]
fn s1_missing_directory_differs_from_empty() {
    let c = Case::new();
    let p = c.copy("input");
    let missing = c.graph(&p, "missing");
    assert_eq!(unparsed(&missing, "articles"), "articles 폴더 없음");
    fs::create_dir(p[2].join("articles")).unwrap();
    let empty = c.graph(&p, "empty");
    assert!(!empty["unparsed"]
        .as_array()
        .unwrap()
        .iter()
        .any(|v| v["law_id"] == "010820"));
}
#[test]
fn s2_diagnostics_are_relocation_independent() {
    let c = Case::new();
    let a = c.copy("a");
    let b = c.copy("b");
    for p in [&a, &b] {
        fs::write(p[0].join("articles/171.json"), [0xff]).unwrap();
    }
    let ga = c.graph(&a, "out_a");
    let gb = c.graph(&b, "out_b");
    assert_eq!(
        unparsed(&ga, "articles/171.json"),
        unparsed(&gb, "articles/171.json")
    );
    assert_eq!(
        fs::read(c.0.join("out_a.json")).unwrap(),
        fs::read(c.0.join("out_b.json")).unwrap()
    );
    for (id, version) in [
        ("010513", "289411_20261209"),
        ("010817", "292487_20261209"),
        ("010820", "291415_20261020"),
    ] {
        for file in [
            "nodes.jsonl",
            "edges.jsonl",
            "unresolved.jsonl",
            "unparsed.jsonl",
            "diagnostics.jsonl",
            "meta.json",
        ] {
            let rel = PathBuf::from(id).join(version).join(file);
            assert_eq!(
                fs::read(c.0.join("out_a").join(&rel)).unwrap(),
                fs::read(c.0.join("out_b").join(&rel)).unwrap()
            );
        }
    }
}
#[test]
fn s4_outside_graph_csv_exact() {
    let c = Case::new();
    let p = c.copy("input");
    let f = graph_path(&c, &p);
    let dir = p[0].join("three_tier");
    change(&dir.join("173_2.json"), |v| {
        v["시행령_조문"][0]["법령"] = json!("시험용 가짜 법령")
    });
    let (o, report) = compare(&c, &f, &dir);
    assert!(o.status.success(), "{}", String::from_utf8_lossy(&o.stderr));
    assert_eq!(String::from_utf8(o.stdout).unwrap(), "three_tier_only_outside_graph=1\nmatch=6 graph_only=0 three_tier_only=0 law_articles=2 with_pairs=2 graph_unresolved=0\n");
    let mut expected = String::from("law_article,lower_law,lower_article,status\n");
    for n in 194..=199 {
        expected.push_str(&format!("172,{LOWER},{n},match\n"));
    }
    expected.push_str("173_2,시험용 가짜 법령,200_2,three_tier_only_outside_graph\n");
    assert_eq!(fs::read_to_string(report).unwrap(), expected);
}
#[test]
fn r1_folder_effective_date_is_checked() {
    let c = Case::new();
    let mut p = c.copy("input");
    let altered = c.0.join("alternate/010513/289411_20261208");
    copy_tree(&p[0], &altered);
    p[0] = altered;
    let out = c.0.join("out");
    let o = run(build(&p).args(["--all", "--out-dir"]).arg(&out));
    assert_eq!(o.status.code(), Some(2));
    assert!(String::from_utf8_lossy(&o.stderr).contains("20261208"));
    assert!(!out.exists());
}
#[cfg(windows)]
#[test]
fn r7_bundle_case_alias_rejected() {
    let c = Case::new();
    let p = c.copy("input");
    let o = run(build(&p).current_dir(&c.0).args([
        "--all",
        "--out-dir",
        "out",
        "--bundle",
        "OUT/extra.json",
    ]));
    assert_eq!(o.status.code(), Some(2));
    assert!(!c.0.join("out").exists());
}

#[cfg(windows)]
#[test]
fn r7_bundle_verbatim_alias_rejected() {
    let c = Case::new();
    let p = c.copy("input");
    let bundle = fs::canonicalize(&c.0)
        .unwrap()
        .join("out/010513/289411_20261209/nodes.jsonl");
    let o = run(build(&p)
        .current_dir(&c.0)
        .args(["--all", "--out-dir", "out", "--bundle"])
        .arg(bundle));
    assert_eq!(o.status.code(), Some(2));
    assert!(!c.0.join("out").exists());
}
