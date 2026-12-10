use lawslice::{Graph, NodeKind};
use std::{
    collections::BTreeSet,
    fs,
    path::{Path, PathBuf},
    process::{Command, Output},
};

struct Case {
    dir: PathBuf,
}
impl Case {
    fn new(name: &str) -> Self {
        let dir = PathBuf::from(env!("CARGO_MANIFEST_DIR"))
            .join("target")
            .join(format!("lawslice-test-{}-{name}", std::process::id()));
        fs::create_dir_all(&dir).expect("create test directory");
        Self { dir }
    }
    fn path(&self, name: &str) -> PathBuf {
        self.dir.join(name)
    }
    fn write(&self, name: &str, contents: &str) -> PathBuf {
        let path = self.path(name);
        fs::write(&path, contents).expect("write fixture");
        path
    }
}
impl Drop for Case {
    fn drop(&mut self) {
        let _ = fs::remove_dir_all(&self.dir);
    }
}
fn cmd() -> Command {
    Command::new(env!("CARGO_BIN_EXE_lawslice"))
}
fn build(law: &Path, decree: &Path, rule: &Path, article: &str, out: &Path) -> Output {
    cmd()
        .arg("build")
        .arg("--law")
        .arg(law)
        .arg("--decree")
        .arg(decree)
        .arg("--rule")
        .arg(rule)
        .arg("--article")
        .arg(article)
        .arg("--out")
        .arg(out)
        .output()
        .expect("run build")
}
fn compare(graph: &Path, three: &Path, hierarchy: &Path) -> Output {
    cmd()
        .arg("compare")
        .arg("--graph")
        .arg(graph)
        .arg("--three-tier")
        .arg(three)
        .arg("--hierarchy")
        .arg(hierarchy)
        .output()
        .expect("run compare")
}
fn ok(output: Output) -> String {
    assert!(
        output.status.success(),
        "{}",
        String::from_utf8_lossy(&output.stderr)
    );
    String::from_utf8(output.stdout).expect("UTF-8 stdout")
}
fn bad(output: Output) {
    assert_eq!(output.status.code(), Some(2), "{output:?}");
    let message = String::from_utf8(output.stderr).expect("UTF-8 stderr");
    assert_eq!(message.lines().count(), 1, "{message}");
    assert!(!message.trim().is_empty());
}
fn graph(path: &Path) -> Graph {
    serde_json::from_slice(&fs::read(path).expect("read graph")).expect("parse graph")
}
fn document(name: &str, law_id: &str, kind: &str, body: &str) -> String {
    format!("---\n제목: {name}\n법령MST: 123\n법령ID: '{law_id}'\n법령구분: {kind}\n공포일자: 2026-01-01\n공포번호: '123'\n시행일자: 2026-01-02\n출처: https://example.invalid\n---\n\n{body}\n")
}
fn fixtures(case: &Case) -> (PathBuf, PathBuf, PathBuf) {
    (
        case.write("한글 법률.md", &document("법률","000001","법률",
            "##### 제172조 (제목)\n\n**①** 대통령령으로 정하는 자\n  1\\. 첫째\n  2\\. 둘째\n##### 제172조의2\n\n**①** 다른 조")),
        case.write("한글 시행령.md", &document("시행령","000002","대통령령",
            "##### 제1조 (제목)\n\n법 제172조제1항에서 \"대통령령으로 정하는 자\"란 다음 자를 말한다.\n##### 제2조\n\n법 제172조의2에 따른 사항")),
        case.write("한글 시행규칙.md", &document("시행규칙","000003","총리령",
            "##### 제1조\n\n법 제1조의 사항")),
    )
}

#[test]
fn actual_inputs_determinism_and_invariants() {
    let case = Case::new("real");
    let root = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("..");
    let law = root.join("input/law.md");
    let decree = root.join("input/decree.md");
    let rule = root.join("input/rule.md");
    let out = case.path("graph.json");
    ok(build(&law, &decree, &rule, "172", &out));
    let first = fs::read(&out).expect("first graph");
    ok(build(&law, &decree, &rule, "172", &out));
    assert_eq!(first, fs::read(&out).expect("second graph"));
    let g = graph(&out);
    let ids: BTreeSet<_> = g.nodes.iter().map(|n| n.id.as_str()).collect();
    assert_eq!(ids.len(), g.nodes.len());
    assert!(g
        .nodes
        .iter()
        .all(|n| n.parent.as_deref().is_none_or(|p| ids.contains(p))));
    assert!(g.edges.iter().all(|e| ids.contains(e.from.as_str())
        && (!e.resolved || e.to.as_deref().is_some_and(|t| ids.contains(t)))));
    assert_eq!(
        g.nodes
            .iter()
            .filter(|n| n.kind == NodeKind::Paragraph && n.parent.as_deref() == Some(&g.focus))
            .count(),
        7
    );
    let p1 = format!("{}-1", g.focus);
    assert_eq!(
        g.nodes
            .iter()
            .filter(|n| n.kind == NodeKind::Item && n.parent.as_deref() == Some(&p1))
            .count(),
        4
    );
    assert_eq!(
        g.nodes
            .iter()
            .find(|n| n.id == g.focus)
            .and_then(|n| n.block_sha256.as_deref()),
        Some("d1543bd104dca45785584d75ea5bb9f175d229cf3f73c4efd2387627ea53fab8")
    );
}
#[test]
fn fix10_compare_actual_expected_values() {
    let case = Case::new("compare-real");
    let root = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("..");
    let out = case.path("graph.json");
    let three = root.join("raw/three_tier_art172.json");
    ok(build(
        &root.join("input/law.md"),
        &root.join("input/decree.md"),
        &root.join("input/rule.md"),
        "172",
        &out,
    ));
    let raw: serde_json::Value =
        serde_json::from_slice(&fs::read(&three).expect("three-tier")).expect("JSON");
    assert_eq!(raw["시행령_조문"].as_array().expect("decree rows").len(), 6);
    assert_eq!(raw["시행규칙_조문"].as_array().expect("rule rows").len(), 0);
    let report = ok(compare(
        &out,
        &three,
        &root.join("raw/law_hierarchy_010513.json"),
    ));
    let rows: Vec<_> = report
        .lines()
        .filter(|l| l.contains(" | true | true | match"))
        .collect();
    let expected: Vec<_> = (194..=199)
        .map(|n| {
            format!("자본시장과 금융투자업에 관한 법률 시행령 | 제{n}조 | true | true | match")
        })
        .collect();
    assert_eq!(rows, expected);
    assert!(report
        .lines()
        .any(|l| l == "match=6 graph_only=0 three_tier_only=0"));
    assert!(report
        .lines()
        .any(|l| l == "010817 | mst | 291669 | 292487 | mismatch"));
    assert!(report
        .lines()
        .any(|l| l == "010817 | effective | 2026-11-13 | 20261209 | mismatch"));
    assert!(report.lines().any(|l| l == "match=10 mismatch=2"));
}
#[test]
fn unicode_paths_bom_crlf_and_branch() {
    let case = Case::new("unicode");
    let (law, decree, rule) = fixtures(&case);
    let out = case.path("그래프 파일.json");
    ok(build(&law, &decree, &rule, "172", &out));
    let first = graph(&out);
    let law_text = fs::read_to_string(&law).expect("fixture");
    fs::write(&law, format!("\u{feff}{}", law_text.replace('\n', "\r\n"))).expect("BOM CRLF");
    ok(build(&law, &decree, &rule, "172", &out));
    let second = graph(&out);
    assert_eq!(first.focus, second.focus);
    assert_eq!(
        first
            .nodes
            .iter()
            .find(|n| n.id == first.focus)
            .and_then(|n| n.block_sha256.as_ref()),
        second
            .nodes
            .iter()
            .find(|n| n.id == second.focus)
            .and_then(|n| n.block_sha256.as_ref())
    );
    assert_ne!(first.laws[0].input_sha256, second.laws[0].input_sha256);
    assert_eq!(second.stats.articles_by_law[&second.laws[1].id], 1);
    ok(build(&law, &decree, &rule, "172의2", &out));
    let branch = graph(&out);
    assert!(branch.focus.ends_with("#172_2"));
    assert!(branch
        .nodes
        .iter()
        .any(|n| n.id.ends_with("#2") && n.id.starts_with("KR:decree:")));
    assert!(!branch
        .nodes
        .iter()
        .any(|n| n.id.ends_with("#1") && n.id.starts_with("KR:decree:")));
}
#[test]
fn invalid_inputs_and_output() {
    let case = Case::new("fail");
    let (law, decree, rule) = fixtures(&case);
    let out = case.path("graph.json");
    bad(cmd().arg("build").output().expect("missing arguments"));
    bad(cmd().arg("other").output().expect("bad command"));
    bad(build(&case.path("missing.md"), &decree, &rule, "172", &out));
    bad(build(&law, &decree, &rule, "9999", &out));
    bad(build(&law, &decree, &rule, "172의", &out));
    bad(build(
        &law,
        &decree,
        &rule,
        "172",
        &case.path("missing/graph.json"),
    ));
    let empty = case.write("empty.md", "");
    bad(build(&empty, &decree, &rule, "172", &out));
    let no_yaml = case.write("no-yaml.md", "##### 제172조\n");
    bad(build(&no_yaml, &decree, &rule, "172", &out));
    let bad_heading = case.write(
        "broken.md",
        &document("법률", "000001", "법률", "##### 제172조 (깨진 제목"),
    );
    bad(build(&bad_heading, &decree, &rule, "172", &out));
    let original = fs::read(&law).expect("input");
    bad(build(&law, &decree, &rule, "172", &law));
    assert_eq!(original, fs::read(&law).expect("unchanged input"));
    assert!(!out.exists());
    ok(build(&law, &decree, &rule, "172", &out));
    let broken = case.write("bad.json", "{");
    bad(compare(&broken, &broken, &broken));
    bad(compare(&out, &broken, &broken));
}
