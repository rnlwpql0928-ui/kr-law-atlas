use serde_json::{json, Value};
use std::{
    collections::BTreeSet,
    fs,
    path::{Path, PathBuf},
    process::{Command, Output},
};

struct Case(PathBuf);
impl Case {
    fn new(name: &str) -> Self {
        let p = PathBuf::from(env!("CARGO_MANIFEST_DIR"))
            .join("target")
            .join(format!("snapshot-{}-{name}", std::process::id()));
        fs::create_dir_all(&p).unwrap();
        Self(p)
    }
    fn path(&self, name: &str) -> PathBuf {
        self.0.join(name)
    }
}
impl Drop for Case {
    fn drop(&mut self) {
        let _ = fs::remove_dir_all(&self.0);
    }
}
fn slice() -> PathBuf {
    PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("..")
}
fn inputs() -> [PathBuf; 3] {
    let root = slice().join("fixtures/lawgokr");
    [
        root.join("010513/289411_20261209"),
        root.join("010817/292487_20261209"),
        root.join("010820/291415_20261020"),
    ]
}
fn cli() -> Command {
    Command::new(env!("CARGO_BIN_EXE_lawslice"))
}
fn build(paths: &[PathBuf; 3]) -> Command {
    let mut cmd = cli();
    cmd.arg("build")
        .arg("--law")
        .arg(&paths[0])
        .arg("--decree")
        .arg(&paths[1])
        .arg("--rule")
        .arg(&paths[2]);
    cmd
}
fn run(cmd: &mut Command) -> Output {
    cmd.output().unwrap()
}
fn ok(cmd: &mut Command) -> String {
    let out = run(cmd);
    assert!(
        out.status.success(),
        "{}",
        String::from_utf8_lossy(&out.stderr)
    );
    String::from_utf8(out.stdout).unwrap()
}
fn read(path: &Path) -> Value {
    serde_json::from_slice(&fs::read(path).unwrap()).unwrap()
}
fn nodes(g: &Value) -> &[Value] {
    g["nodes"].as_array().unwrap()
}
fn id(n: &Value) -> &str {
    n["id"].as_str().unwrap()
}
fn node<'a>(g: &'a Value, suffix: &str) -> &'a Value {
    nodes(g).iter().find(|n| id(n).ends_with(suffix)).unwrap()
}
fn snapshot(case: &Case) -> PathBuf {
    let p = case.path("graph.json");
    ok(build(&inputs()).args(["--article", "172", "--out"]).arg(&p));
    p
}
#[test]
fn snapshot_slice_hashes_and_ids() {
    let case = Case::new("slice");
    let path = snapshot(&case);
    let g = read(&path);
    let expected = [
        (
            "010513:20261209#172",
            "dff5a37dbef248b3d8d238eb25b93a982debe9dbeabc31930d006c3fbeab080c",
        ),
        (
            "010817:20261209#194",
            "9a08dd88d160e93c7fc0a819989979e716322973d1ea0b1e8c5d86c6425a5538",
        ),
        (
            "010817:20261209#195",
            "540fe76ebb558b02feb90a677f974f3f2e2de72e24862e7629fd3ecb1cc3ef3e",
        ),
        (
            "010817:20261209#196",
            "3e5e1451ff0cf665039a9929245b4ae5c84c8771c520070d0acc81fdd1ca53df",
        ),
        (
            "010817:20261209#197",
            "4e67a8f550497bc56d68b842d369893312e0d0ed701b88abd8a5c20d1b78dc7c",
        ),
        (
            "010817:20261209#198",
            "72770fd63535fec27fcf5894fb3d7f41a31840e04c0be32ad59fcdb5e55f8694",
        ),
        (
            "010817:20261209#199",
            "4f34ef8a3889e8f40ab2887f92ef3a280f36986eb27f672960d919b25b3bcca0",
        ),
        (
            "010817:20261209#387_2",
            "48d40cef0a044c41601fea9f7ceb12990d6cd2c49ef16f76e7162ea40f2081df",
        ),
    ];
    for (suffix, hash) in expected {
        assert_eq!(node(&g, suffix)["block_sha256"], hash, "{suffix}");
    }
    let p = node(&g, "#196-0");
    assert_eq!(
        p["text"],
        "법 제172조제1항제1호에서 \"대통령령으로 정하는 증권\"이란 다음 각 호의 증권을 말한다."
    );
    assert_eq!(p["source"]["pointer"], "/본문");
    assert_eq!(node(&g, "#196-0-1-1")["label"], "가.");
    let md = case.path("md.json");
    let root = slice().join("input");
    ok(build(&[
        root.join("law.md"),
        root.join("decree.md"),
        root.join("rule.md"),
    ])
    .args(["--article", "172", "--out"])
    .arg(&md));
    let relevant = |g: &Value| -> BTreeSet<String> {
        nodes(g)
            .iter()
            .filter_map(|n| {
                let (prefix, part) = id(n).split_once('#')?;
                let law = prefix.rsplit_once(':')?.0;
                let art = part.split('-').next()?;
                (law.ends_with(":010513") && art == "172"
                    || law.ends_with(":010817")
                        && ["194", "195", "196", "197", "198", "199"].contains(&art))
                .then(|| format!("{law}#{part}"))
            })
            .collect()
    };
    assert_eq!(relevant(&g), relevant(&read(&md)));
    assert_eq!(
        g["unparsed"],
        json!([{"law_id":"010820","file":"articles","reason":"articles 폴더 없음"}])
    );
}
#[test]
fn all_outputs_are_deterministic() {
    let case = Case::new("all");
    let paths = inputs();
    let a = case.path("a");
    let b = case.path("b");
    for dest in [&a, &b] {
        ok(build(&paths).args(["--all", "--out-dir"]).arg(dest));
    }
    for (law, version, count) in [
        ("010513", "289411_20261209", 1),
        ("010817", "292487_20261209", 10),
        ("010820", "291415_20261020", 0),
    ] {
        let relative = PathBuf::from(law).join(version);
        for file in [
            "nodes.jsonl",
            "edges.jsonl",
            "unresolved.jsonl",
            "unparsed.jsonl",
            "diagnostics.jsonl",
            "meta.json",
        ] {
            let rel = relative.join(file);
            assert_eq!(
                fs::read(a.join(&rel)).unwrap(),
                fs::read(b.join(&rel)).unwrap()
            );
        }
        let meta = read(&a.join(&relative).join("meta.json"));
        assert_eq!(meta["article_files"], count);
        assert_eq!(meta["articles_read"], count);
        let lines = fs::read_to_string(a.join(&relative).join("nodes.jsonl")).unwrap();
        assert_eq!(meta["nodes"], lines.lines().count());
        let ids: Vec<_> = lines
            .lines()
            .map(|l| {
                serde_json::from_str::<Value>(l).unwrap()["id"]
                    .as_str()
                    .unwrap()
                    .to_owned()
            })
            .collect();
        assert!(ids.windows(2).all(|w| w[0] < w[1]));
    }
}
#[test]
fn malformed_article_is_recorded_and_good_nodes_preserved() {
    let case = Case::new("bad");
    let mut paths = inputs();
    let original = paths[0].clone();
    paths[0] = case.path("010513/289411_20261209");
    fs::create_dir_all(paths[0].join("articles")).unwrap();
    fs::copy(
        original.join("law_info.json"),
        paths[0].join("law_info.json"),
    )
    .unwrap();
    fs::copy(
        original.join("articles/172.json"),
        paths[0].join("articles/172.json"),
    )
    .unwrap();
    let broken = json!({"법령명":"자본시장과 금융투자업에 관한 법률","법령_시행일자":"20261209","조문번호":"173","가지번호":"","조문":"제173조","제목":"", "본문":"제173조", "항":[{"항번호":"①","호":[]}]});
    let envelope = json!({"result":{"content":[{"text":broken.to_string()}]}});
    fs::write(paths[0].join("articles/173.json"), envelope.to_string()).unwrap();
    let out = case.path("all.json");
    ok(build(&paths)
        .args(["--all", "--out-dir"])
        .arg(case.path("all"))
        .arg("--bundle")
        .arg(&out));
    let g = read(&out);
    assert!(g["unparsed"].as_array().unwrap().iter().any(|u| u["file"]
        .as_str()
        .unwrap()
        .ends_with("173.json")
        && u["reason"].as_str().unwrap().contains("내용")));
    assert_eq!(
        node(&g, "#172")["block_sha256"],
        node(&read(&snapshot(&case)), "#172")["block_sha256"]
    );
    assert!(nodes(&g).iter().any(|n| id(n).ends_with("#173")));
}
#[test]
fn compare_directory_and_crosscheck() {
    let case = Case::new("compare");
    let p = snapshot(&case);
    let report = case.path("pairs.csv");
    let out = ok(cli()
        .arg("compare")
        .arg("--graph")
        .arg(&p)
        .arg("--three-tier-dir")
        .arg(inputs()[0].join("three_tier"))
        .arg("--report")
        .arg(&report));
    assert_eq!(out, "three_tier_only_outside_graph=0\nmatch=6 graph_only=0 three_tier_only=1 law_articles=2 with_pairs=2 graph_unresolved=0\n");
    let lower = "자본시장과 금융투자업에 관한 법률 시행령";
    let mut expected = String::from("law_article,lower_law,lower_article,status\n");
    for n in 194..=199 {
        expected.push_str(&format!("172,{lower},{n},match\n"));
    }
    expected.push_str(&format!("173_2,{lower},200_2,three_tier_only\n"));
    assert_eq!(fs::read_to_string(&report).unwrap(), expected);
    let same = ok(cli().args(["crosscheck", "--a"]).arg(&p).arg("--b").arg(&p));
    assert_eq!(
        same.lines().next(),
        Some("only_a=0 only_b=0 same_id=229 text_diff=0")
    );
    let mut changed = read(&p);
    changed["nodes"][0]["text"] = json!("changed");
    let b = case.path("changed.json");
    fs::write(&b, changed.to_string()).unwrap();
    let out = ok(cli()
        .args(["crosscheck", "--a"])
        .arg(&p)
        .arg("--b")
        .arg(&b)
        .arg("--report")
        .arg(case.path("diff.csv")));
    assert_eq!(
        out.lines().next(),
        Some("only_a=0 only_b=0 same_id=229 text_diff=1")
    );
    assert_eq!(
        run(cli()
            .args(["crosscheck", "--a"])
            .arg(&p)
            .arg("--b")
            .arg(case.path("missing")))
        .status
        .code(),
        Some(1)
    );
}
#[test]
fn snapshot_invalid_paths_and_options() {
    let case = Case::new("invalid");
    let paths = inputs();
    let out = case.path("out");
    assert_eq!(
        run(build(&paths)
            .args(["--all", "--article", "172", "--out-dir"])
            .arg(&out))
        .status
        .code(),
        Some(2)
    );
    let mut bad = paths.clone();
    bad[0] = case.path("missing");
    assert_eq!(
        run(build(&bad).args(["--all", "--out-dir"]).arg(&out))
            .status
            .code(),
        Some(2)
    );
    fs::create_dir(&bad[0]).unwrap();
    assert_eq!(
        run(build(&bad).args(["--all", "--out-dir"]).arg(&out))
            .status
            .code(),
        Some(2)
    );
    fs::write(&out, "file").unwrap();
    assert_eq!(
        run(build(&paths).args(["--all", "--out-dir"]).arg(&out))
            .status
            .code(),
        Some(2)
    );
}
