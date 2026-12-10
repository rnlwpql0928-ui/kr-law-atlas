use lawslice::{build_inputs, BuildMode, LawInput, SnapshotFile, SnapshotInput, Tier};
use serde_json::{json, Value};
use std::{
    fs,
    path::{Path, PathBuf},
    process::{Command, Output},
    sync::atomic::{AtomicUsize, Ordering},
};

const ACT: &str = "KR:act:010513:20261209";
const DECREE: &str = "KR:decree:010817:20261209";
static NEXT: AtomicUsize = AtomicUsize::new(0);

struct Case(PathBuf);
impl Case {
    fn new() -> Self {
        let p = PathBuf::from(env!("CARGO_MANIFEST_DIR"))
            .join("target")
            .join(format!(
                "review2-{}-{}",
                std::process::id(),
                NEXT.fetch_add(1, Ordering::Relaxed)
            ));
        fs::create_dir_all(&p).unwrap();
        Self(p)
    }
    fn copy(&self) -> [PathBuf; 3] {
        let fixtures = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../fixtures/lawgokr");
        [
            "010513/289411_20261209",
            "010817/292487_20261209",
            "010820/291415_20261020",
        ]
        .map(|rel| {
            let dest = self.0.join("input").join(rel);
            copy_tree(&fixtures.join(rel), &dest);
            dest
        })
    }
    fn graph(&self, inputs: &[PathBuf; 3]) -> PathBuf {
        let graph = self.0.join("graph.json");
        let o = build(inputs)
            .args(["--article", "172", "--out"])
            .arg(&graph)
            .output()
            .unwrap();
        assert!(o.status.success(), "{}", String::from_utf8_lossy(&o.stderr));
        graph
    }
    fn compare(&self, graph: &Path, three: &Path) -> Output {
        cli()
            .args(["compare", "--graph"])
            .arg(graph)
            .arg("--three-tier-dir")
            .arg(three)
            .arg("--report")
            .arg(self.0.join("report.csv"))
            .output()
            .unwrap()
    }
    fn reject_compare(&self, graph: &Path, three: &Path, diagnostic: &str) {
        reject(self.compare(graph, three), diagnostic);
        assert!(!self.0.join("report.csv").exists());
    }
    fn reject_build(&self, inputs: &[PathBuf; 3], diagnostic: &str) {
        let out = self.0.join("out");
        let bundle = self.0.join("bundle.json");
        reject(
            build(inputs)
                .args(["--all", "--out-dir"])
                .arg(&out)
                .arg("--bundle")
                .arg(&bundle)
                .output()
                .unwrap(),
            diagnostic,
        );
        assert!(!out.exists());
        assert!(!bundle.exists());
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
fn cli() -> Command {
    Command::new(env!("CARGO_BIN_EXE_lawslice"))
}
fn build(inputs: &[PathBuf; 3]) -> Command {
    let mut c = cli();
    c.arg("build")
        .arg("--law")
        .arg(&inputs[0])
        .arg("--decree")
        .arg(&inputs[1])
        .arg("--rule")
        .arg(&inputs[2]);
    c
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
fn reject(o: Output, diagnostic: &str) {
    let stderr = String::from_utf8_lossy(&o.stderr);
    assert_eq!(o.status.code(), Some(2), "{stderr}");
    assert!(stderr.contains(diagnostic), "{stderr}");
}

#[cfg(windows)]
fn directory_alias(alias: &Path, target: &Path) -> Result<(), String> {
    let o = Command::new("cmd")
        .args(["/c", "mklink", "/J"])
        .arg(alias.components().collect::<PathBuf>())
        .arg(target.components().collect::<PathBuf>())
        .output()
        .map_err(|e| e.to_string())?;
    if o.status.success() {
        Ok(())
    } else {
        Err(format!(
            "{} {}",
            String::from_utf8_lossy(&o.stdout),
            String::from_utf8_lossy(&o.stderr)
        ))
    }
}
#[cfg(unix)]
fn directory_alias(alias: &Path, target: &Path) -> Result<(), String> {
    std::os::unix::fs::symlink(target, alias).map_err(|e| e.to_string())
}

#[test]
#[cfg(any(windows, unix))]
fn b1_bundle_junction_alias_rejected_before_write() {
    let c = Case::new();
    let inputs = c.copy();
    let out = c.0.join("out");
    fs::create_dir(&out).unwrap();
    if let Err(e) = directory_alias(&c.0.join("alias"), &out) {
        eprintln!("SKIP b1: could not create directory alias: {e}");
        return;
    }
    reject(
        build(&inputs)
            .current_dir(&c.0)
            .args([
                "--all",
                "--out-dir",
                "out",
                "--bundle",
                "alias/010513/289411_20261209/nodes.jsonl",
            ])
            .output()
            .unwrap(),
        "--bundle",
    );
    assert_eq!(fs::read_dir(&out).unwrap().count(), 0);
}

#[test]
#[cfg(any(windows, unix))]
fn b1_bundle_alias_of_nested_shard_rejected_before_write() {
    let c = Case::new();
    let inputs = c.copy();
    let out = c.0.join("out");
    let physical = c.0.join("physical");
    fs::create_dir_all(out.join("010513")).unwrap();
    fs::create_dir(&physical).unwrap();
    if let Err(e) = directory_alias(&out.join("010513/289411_20261209"), &physical) {
        eprintln!("SKIP b1 nested: could not create directory alias: {e}");
        return;
    }
    reject(
        build(&inputs)
            .args(["--all", "--out-dir"])
            .arg(&out)
            .arg("--bundle")
            .arg(physical.join("nodes.jsonl"))
            .output()
            .unwrap(),
        "--bundle",
    );
    assert_eq!(fs::read_dir(&physical).unwrap().count(), 0);
    assert!(!out.join("010817").exists());
}

fn missing_endpoint(endpoint: &str) {
    let c = Case::new();
    let inputs = c.copy();
    let graph = c.graph(&inputs);
    let mut g = read(&graph);
    let edge = g["edges"]
        .as_array()
        .unwrap()
        .iter()
        .find(|e| e["kind"] == "delegation" && e["to"] == format!("{DECREE}#194"))
        .unwrap();
    assert_eq!(edge["resolved"], true);
    let missing = edge[endpoint].as_str().unwrap().to_owned();
    g["nodes"]
        .as_array_mut()
        .unwrap()
        .retain(|n| n["id"] != missing);
    fs::write(&graph, g.to_string()).unwrap();
    c.reject_compare(&graph, &inputs[0].join("three_tier"), &missing);
}
#[test]
fn b2_missing_source_is_input_error() {
    missing_endpoint("from");
}
#[test]
fn b2_missing_target_is_input_error() {
    missing_endpoint("to");
}

#[test]
fn b3_mst_mismatch_rejected_before_write() {
    let c = Case::new();
    let inputs = c.copy();
    change(&inputs[0].join("law_info.json"), |v| {
        v["현행_시행본"]["mst"] = json!("999999");
    });
    c.reject_build(&inputs, "289411_20261209");
}
#[test]
fn b3_law_id_mismatch_rejected_before_write() {
    let c = Case::new();
    let inputs = c.copy();
    change(&inputs[0].join("law_info.json"), |v| {
        v["법령ID"] = json!("999999");
    });
    c.reject_build(&inputs, "010513");
}
#[test]
fn b3_effective_mismatch_rejected_before_write() {
    let c = Case::new();
    let inputs = c.copy();
    change(&inputs[0].join("law_info.json"), |v| {
        v["현행_시행본"]["ef_yd"] = json!("20261208");
    });
    c.reject_build(&inputs, "289411_20261209");
}
#[test]
fn b3_noncanonical_version_folder_rejected() {
    let c = Case::new();
    let mut inputs = c.copy();
    let wrong = c.0.join("other/010513/not-a-version");
    copy_tree(&inputs[0], &wrong);
    inputs[0] = wrong;
    c.reject_build(&inputs, "not-a-version");
}

#[test]
fn b4_same_output_identity_across_tiers_rejected_before_write() {
    let c = Case::new();
    let mut inputs = c.copy();
    // Separate snapshot roots keep both folder identities valid.
    let duplicate = c.0.join("other/010513/289411_20261209");
    copy_tree(&inputs[1], &duplicate);
    change(&duplicate.join("law_info.json"), |v| {
        v["법령ID"] = json!("010513");
        v["현행_시행본"]["mst"] = json!("289411");
    });
    inputs[1] = duplicate;
    c.reject_build(&inputs, "010513/289411_20261209");
}

#[test]
#[cfg(any(windows, unix))]
fn b4_shard_directory_alias_rejected_before_write() {
    let c = Case::new();
    let inputs = c.copy();
    let out = c.0.join("out");
    let physical = out.join("010513/289411_20261209");
    fs::create_dir_all(&physical).unwrap();
    fs::create_dir_all(out.join("010817")).unwrap();
    if let Err(e) = directory_alias(&out.join("010817/292487_20261209"), &physical) {
        eprintln!("SKIP b4 alias: could not create directory alias: {e}");
        return;
    }
    reject(
        build(&inputs)
            .args(["--all", "--out-dir"])
            .arg(&out)
            .output()
            .unwrap(),
        "duplicate law output",
    );
    assert_eq!(fs::read_dir(&physical).unwrap().count(), 0);
    assert!(!out.join("010820").exists());
}

fn snapshot(path: &Path, tier: Tier) -> SnapshotInput {
    let articles = path.join("articles");
    SnapshotInput {
        tier,
        law_info: fs::read_to_string(path.join("law_info.json")).unwrap(),
        articles: if articles.exists() {
            fs::read_dir(&articles)
                .unwrap()
                .map(|e| {
                    let p = e.unwrap().path();
                    SnapshotFile {
                        file: format!("articles/{}", p.file_name().unwrap().to_str().unwrap()),
                        text: Ok(fs::read_to_string(p).unwrap()),
                    }
                })
                .collect()
        } else {
            Vec::new()
        },
        folder_effective: Some(
            path.file_name()
                .unwrap()
                .to_str()
                .unwrap()
                .split_once('_')
                .unwrap()
                .1
                .to_owned(),
        ),
        articles_missing: !articles.exists(),
    }
}
#[test]
fn s1_duplicate_snapshot_file_reaches_duplicate_branch() {
    let c = Case::new();
    let inputs = c.copy();
    let mut a = snapshot(&inputs[0], Tier::Act);
    let d = snapshot(&inputs[1], Tier::Decree);
    let r = snapshot(&inputs[2], Tier::Rule);
    let original = a
        .articles
        .iter()
        .find(|f| f.file == "articles/172.json")
        .unwrap();
    a.articles.push(SnapshotFile {
        file: original.file.clone(),
        text: original.text.clone(),
    });
    let out = build_inputs([&a, &d, &r].map(LawInput::Snapshot), BuildMode::All).unwrap();
    assert_eq!(out.inventory[0].article_files, 2);
    assert_eq!(out.inventory[0].articles_read, 1);
    assert_eq!(
        out.graph
            .nodes
            .iter()
            .filter(|n| n.id == format!("{ACT}#172"))
            .count(),
        1
    );
    let diagnostics: Vec<_> = out
        .graph
        .unparsed
        .iter()
        .filter(|u| u.file == "articles/172.json")
        .collect();
    assert_eq!(diagnostics.len(), 1);
    assert_eq!(diagnostics[0].reason, "duplicate article 172");
}

fn assert_range(g: &Value, source: &str, evidence: &str, prefix: &str, targets: &[(&str, bool)]) {
    let actual: Vec<_> = g["edges"]
        .as_array()
        .unwrap()
        .iter()
        .filter(|e| e["from"] == source && e["evidence"] == evidence)
        .map(|e| {
            (
                e["to"].as_str().unwrap().to_owned(),
                e["resolved"].as_bool().unwrap(),
            )
        })
        .collect();
    let expected: Vec<_> = targets
        .iter()
        .map(|(id, resolved)| (format!("{prefix}{id}"), *resolved))
        .collect();
    assert_eq!(actual, expected, "{evidence}");
}

#[test]
fn s2_range_order_and_multiplicity() {
    let c = Case::new();
    let inputs = c.copy();
    change(&inputs[0].join("articles/172.json"), |v| {
        v["항"] = json!([
            {"항번호":"①","내용":"① 시험용 가짜 조문. 제1호부터 제2호까지. 제1항부터 제3항까지. 제1호부터 제4호까지. 제1호의2부터 제2호까지. 제1항부터\n제3항까지.","호":[
                {"호번호":"1.","내용":"1. 시험용 가짜 조문. 가목부터 다목까지.","목":[
                    {"목번호":"가.","내용":"가. 시험용 가짜 조문"},
                    {"목번호":"다.","내용":"다. 시험용 가짜 조문"}
                ]},
                {"호번호":"1의2.","내용":"1의2. 시험용 가짜 조문"},
                {"호번호":"2.","내용":"2. 시험용 가짜 조문"}]},
            {"항번호":"③","내용":"③ 시험용 가짜 조문"}
        ]);
    });
    let graph = read(&c.graph(&inputs));
    let source = format!("{ACT}#172-1");
    let items = format!("{source}-");
    let paragraphs = format!("{ACT}#172-");
    assert_range(
        &graph,
        &source,
        "제1호부터 제2호까지",
        &items,
        &[("1", true), ("1_2", true), ("2", true)],
    );
    assert_range(
        &graph,
        &source,
        "제1호의2부터 제2호까지",
        &items,
        &[("1_2", true), ("2", true)],
    );
    assert_range(
        &graph,
        &source,
        "제1호부터 제4호까지",
        &items,
        &[("1", true), ("1_2", true), ("2", true), ("4", false)],
    );
    for evidence in ["제1항부터 제3항까지", "제1항부터\n제3항까지"] {
        assert_range(
            &graph,
            &source,
            evidence,
            &paragraphs,
            &[("1", true), ("3", true)],
        );
    }
    assert_range(
        &graph,
        &format!("{source}-1"),
        "가목부터 다목까지",
        &format!("{source}-1-"),
        &[("1", true), ("3", true)],
    );
}
#[test]
fn s2_article_range_order_and_missing_endpoint() {
    let c = Case::new();
    let inputs = c.copy();
    change(&inputs[1].join("articles/194.json"), |v| {
        v["본문"] = json!(
            "제194조(단기매매차익 반환대상 직원의 범위) 시험용 가짜 조문. 제194조부터 제200조까지."
        );
    });
    let out = c.0.join("out");
    let bundle = c.0.join("bundle.json");
    let o = build(&inputs)
        .args(["--all", "--out-dir"])
        .arg(out)
        .arg("--bundle")
        .arg(&bundle)
        .output()
        .unwrap();
    assert!(o.status.success(), "{}", String::from_utf8_lossy(&o.stderr));
    assert_range(
        &read(&bundle),
        &format!("{DECREE}#194-0"),
        "제194조부터 제200조까지",
        &format!("{DECREE}#"),
        &[
            ("194", true),
            ("195", true),
            ("196", true),
            ("197", true),
            ("198", true),
            ("199", true),
            ("200", false),
        ],
    );
}

fn invalid_three_label(label: Option<Value>) {
    let c = Case::new();
    let inputs = c.copy();
    let graph = c.graph(&inputs);
    let three = inputs[0].join("three_tier");
    change(&three.join("172.json"), |v| {
        if let Some(label) = label {
            v["법률_조문"]["조문"] = label;
        } else {
            v["법률_조문"].as_object_mut().unwrap().remove("조문");
        }
    });
    c.reject_compare(&graph, &three, "172.json");
}
#[test]
fn s3_missing_three_article_label_rejected() {
    invalid_three_label(None);
}
#[test]
fn s3_nonstring_three_article_label_rejected() {
    invalid_three_label(Some(json!(172)));
}
#[test]
fn s3_malformed_three_article_label_rejected() {
    invalid_three_label(Some(json!("제172조 시험용 가짜 조문")));
}
