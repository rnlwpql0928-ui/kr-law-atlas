mod common;
use common::Temp;
use std::{fs, process::Command};
fn run(args: &[&str]) -> bool {
    Command::new(env!("CARGO_BIN_EXE_lawgen"))
        .args(args)
        .status()
        .unwrap()
        .success()
}
#[test]
fn cli_validation_and_unicode_paths() {
    assert!(!run(&["parse"]));
    assert!(!run(&["unknown"]));
    assert!(!run(&["parse", "--unknown", "value"]));
    assert!(!run(&[
        "parse",
        "--html",
        "not-present.html",
        "--kind",
        "법률",
        "--mst",
        "123",
        "--ef-yd",
        "20261210",
        "--out",
        "unused"
    ]));
    assert!(!run(&["list", "--out", "unused", "--delay-ms", "999"]));
    let t = Temp::new("cli");
    let html = t.path().join("한글 경로.html");
    let out = t.path().join("결과 폴더");
    fs::write(&html,r#"<input id="lsId" value="012345"/><div class="lawcon"><p class="pty1_p4"><label>제1조(목적)</label> 본문</p></div>"#).unwrap();
    assert!(run(&[
        "parse",
        "--html",
        html.to_str().unwrap(),
        "--kind",
        "법률",
        "--mst",
        "123",
        "--ef-yd",
        "20261210",
        "--out",
        out.to_str().unwrap()
    ]));
    assert!(out.join("nodes.jsonl").is_file());
}
