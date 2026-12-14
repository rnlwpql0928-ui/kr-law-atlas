mod common;
use common::Temp;
use lawgen::compare::{classify, run};
use serde_json::Value;
use std::{fs, path::Path};
#[test]
fn normalization_is_comparison_only() {
    assert_eq!(
        classify("“법” <개정 2020. 1. 1.>", "\"법\" <개정 2020.1.1>"),
        ["Q", "D"]
    );
    assert_eq!(classify("①본 문", "① 본문"), ["W"]);
    assert_eq!(classify("산식[그림:123]", "산식"), ["I"]);
    assert_eq!(classify("제1조\n[본조신설 2020. 1. 1.]", "제1조"), ["N"]);
    assert_eq!(classify("금액 100원", "금액 101원"), ["other"]);
    assert_eq!(classify("2020. 1. 1.", "2020.1.1."), ["W"]);
    // Outside an amendment annotation, removing punctuation is not W or D.
    assert_eq!(classify("2020. 1. 1.", "2020.1.1"), ["other"]);
}
#[test]
fn mcp_three_laws_strict() {
    let temp = Temp::new("compare");
    let root = Path::new(env!("CARGO_MANIFEST_DIR")).join("fixtures");
    let mut failures = Vec::new();
    for (id, mst, ef, kind) in [
        ("010513", "289411", "20261209", "법률"),
        ("010817", "292487", "20261209", "대통령령"),
        ("010820", "291415", "20261020", "총리령"),
    ] {
        let version = format!("{mst}_{ef}");
        let out = temp.path().join(id);
        run(
            &root.join("web").join(format!("{version}.html")),
            kind,
            mst,
            ef,
            &root.join("mcp").join(id).join(&version),
            &root
                .join("graph")
                .join(id)
                .join(&version)
                .join("nodes.jsonl"),
            &out,
        )
        .unwrap();
        let report: Value =
            serde_json::from_slice(&fs::read(out.join("compare.json")).unwrap()).unwrap();
        println!(
            "{id}: nodes={} blocks={} web_only={} depth_only={}",
            report["node_counts"],
            report["block_counts"],
            report["web_only_count"],
            report["depth_only_count"]
        );
        if report["node_counts"]["other"] != 0 || report["block_counts"]["other"] != 0 {
            failures.push(id);
        }
    }
    assert!(
        failures.is_empty(),
        "unexplained differences in {failures:?}"
    );
}
