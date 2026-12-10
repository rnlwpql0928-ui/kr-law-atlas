use lawgate::model::article_block;
use lawgate::numbers::source_numbers;
use lawgate::progress::parse_csv;
use serde_json::{Value, json};
use std::fs;
use std::path::{Path, PathBuf};
use std::process::{Command, Output};
use std::sync::atomic::{AtomicUsize, Ordering};

static NEXT: AtomicUsize = AtomicUsize::new(0);
const LEAN: &str = "lean/Example.lean";
const CONTRACT: &str = "sources/Example.sources.json";
const ARTICLE: &str = "store/999001/123_20261209/articles/1.json";
const MANIFEST: &str = "store/999001/123_20261209/manifest.json";

struct Fixture(PathBuf);

fn copy_dir(from: &Path, to: &Path) {
    fs::create_dir_all(to).unwrap();
    for entry in fs::read_dir(from).unwrap() {
        let entry = entry.unwrap();
        let dst = to.join(entry.file_name());
        if entry.file_type().unwrap().is_dir() {
            copy_dir(&entry.path(), &dst);
        } else {
            fs::copy(entry.path(), dst).unwrap();
        }
    }
}

impl Fixture {
    fn new() -> Self {
        let root = Path::new(env!("CARGO_MANIFEST_DIR")).join("target/lawgate-tests");
        fs::create_dir_all(&root).unwrap();
        let path = root.join(format!(
            "시험 {}-{}",
            std::process::id(),
            NEXT.fetch_add(1, Ordering::Relaxed)
        ));
        fs::create_dir(&path).unwrap();
        let fixture = Self(path);
        copy_dir(
            &Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/fixtures"),
            &fixture.0,
        );
        fixture
    }

    fn read(&self, path: &str) -> String {
        fs::read_to_string(self.0.join(path)).unwrap()
    }

    fn write(&self, path: &str, text: &str) {
        fs::write(self.0.join(path), text.as_bytes()).unwrap();
    }

    fn edit(&self, path: &str, before: &str, after: &str) {
        let original = self.read(path);
        assert!(
            original.contains(before),
            "missing fixture edit target: {before}"
        );
        self.write(path, &original.replacen(before, after, 1));
    }

    fn json_edit(&self, path: &str, f: impl FnOnce(&mut Value)) {
        let mut value: Value = serde_json::from_str(&self.read(path)).unwrap();
        f(&mut value);
        self.write(path, &serde_json::to_string_pretty(&value).unwrap());
    }

    fn run(&self, args: &[&str], code: i32) -> String {
        let Output {
            status,
            stdout,
            stderr,
        } = Command::new(env!("CARGO_BIN_EXE_lawgate"))
            .current_dir(&self.0)
            .args(args)
            .output()
            .unwrap();
        let out = String::from_utf8(stdout).unwrap();
        let err = String::from_utf8(stderr).unwrap();
        assert_eq!(status.code(), Some(code), "stdout:\n{out}\nstderr:\n{err}");
        out + &err
    }

    fn bind(&self, code: i32) -> String {
        self.run(
            &[
                "bind",
                "--lean-root",
                "lean",
                "--sources",
                "sources",
                "--store",
                "store",
                "--graph",
                "graph.json",
            ],
            code,
        )
    }

    fn numbers(&self, code: i32) -> String {
        self.run(
            &[
                "numbers",
                "--lean-root",
                "lean",
                "--sources",
                "sources",
                "--graph",
                "graph.json",
            ],
            code,
        )
    }

    fn progress(&self, out: &str, articles: &str, code: i32) -> String {
        self.run(
            &[
                "progress",
                "--graph-root",
                "graph",
                "--sources",
                "sources",
                "--out",
                out,
                "--articles-out",
                articles,
                "--wave",
                "W0",
                "--build",
                "안 돌림",
                "--numbers",
                "통과",
                "--sample",
                "안 함",
                "--date",
                "2026-12-09",
            ],
            code,
        )
    }
}

impl Drop for Fixture {
    fn drop(&mut self) {
        let _ = fs::remove_dir_all(&self.0);
    }
}

#[test]
fn bind_valid_and_jsonl_graph_and_report() {
    let f = Fixture::new();
    let text = f.bind(0);
    assert!(text.contains("bind files=1 sources=2 hash_mismatch=0 slots=7 missing_slots=0 extra_slots=0 bad_status=0 missing_lean=0 quote_mismatch=0 banned=0 example_missing=0 warnings=0"));
    let actual = f.run(
        &[
            "bind",
            "--lean-root",
            "lean",
            "--sources",
            "sources",
            "--store",
            "store",
            "--graph",
            "graph",
            "--report",
            "검사 결과.txt",
        ],
        0,
    );
    assert_eq!(actual, text);
    assert_eq!(f.read("검사 결과.txt"), text);
}

#[test]
fn bind_header_hash_changed() {
    let f = Fixture::new();
    f.edit(LEAN, "254c0cb2", "154c0cb2");
    assert!(f.bind(1).contains("header block_sha256"));
}

#[test]
fn bind_missing_header_field() {
    let f = Fixture::new();
    f.edit(LEAN, "mst=123 ", "");
    assert!(f.bind(1).contains("malformed @source"));
}

#[test]
fn bind_article_text_changed() {
    let f = Fixture::new();
    f.edit(ARTICLE, "5천만원", "4천만원");
    let out = f.bind(1);
    assert!(out.contains("header block_sha256"));
    assert!(out.contains("contract block_sha256"));
    assert!(out.contains("graph block_sha256"));
    assert!(out.contains("manifest sha256"));
}

#[test]
fn bind_copy_wrong_effective_date() {
    let f = Fixture::new();
    f.edit(ARTICLE, "20261209", "20261208");
    assert!(f.bind(1).contains("effective date copy=20261208"));
}

#[test]
fn bind_contract_hash_changed() {
    let f = Fixture::new();
    f.json_edit(CONTRACT, |c| c["sources"][0]["block_sha256"] = json!("bad"));
    assert!(f.bind(1).contains("contract block_sha256"));
}

#[test]
fn bind_graph_hash_changed() {
    let f = Fixture::new();
    f.json_edit("graph.json", |g| {
        g["nodes"][1]["block_sha256"] = json!("bad")
    });
    assert!(f.bind(1).contains("graph block_sha256"));
}

#[test]
fn bind_missing_slot() {
    let f = Fixture::new();
    f.json_edit(CONTRACT, |c| {
        c["slots"].as_array_mut().unwrap().remove(0);
    });
    assert!(
        f.bind(1)
            .contains("missing slot KR:act:999001:20261209#1-1")
    );
}

#[test]
fn bind_duplicate_slot() {
    let f = Fixture::new();
    f.json_edit(CONTRACT, |c| {
        let first = c["slots"][0].clone();
        c["slots"].as_array_mut().unwrap().push(first);
    });
    assert!(f.bind(1).contains("duplicate slot"));
}

#[test]
fn bind_extra_slot() {
    let f = Fixture::new();
    f.json_edit(CONTRACT, |c| {
        c["slots"][0]["node"] = json!("KR:act:999001:20261209#9-1")
    });
    assert!(f.bind(1).contains("extra slot"));
}

#[test]
fn bind_missing_lean_name() {
    let f = Fixture::new();
    f.json_edit(CONTRACT, |c| {
        c["slots"][0]["lean"][0] = json!("TestLaw.missingName")
    });
    assert!(f.bind(1).contains("missing Lean declaration"));
}

#[test]
fn bind_bad_status() {
    let f = Fixture::new();
    f.json_edit(CONTRACT, |c| c["slots"][0]["status"] = json!("invalid"));
    assert!(f.bind(1).contains("bad slot status"));
}

#[test]
fn bind_unlinked_without_reason() {
    let f = Fixture::new();
    f.json_edit(CONTRACT, |c| {
        c["slots"][2].as_object_mut().unwrap().remove("reason");
    });
    assert!(f.bind(1).contains("bad slot status"));
}

#[test]
fn bind_deleted_mismatch() {
    let f = Fixture::new();
    f.json_edit(CONTRACT, |c| c["slots"][6]["status"] = json!("unlinked"));
    assert!(f.bind(1).contains("bad slot status"));
}

#[test]
fn bind_quote_changed() {
    let f = Fixture::new();
    f.json_edit(CONTRACT, |c| {
        let quote = c["definitions"][0]["quote"]
            .as_str()
            .unwrap()
            .replace("5천만", "4천만");
        c["definitions"][0]["quote"] = json!(quote);
    });
    assert!(f.bind(1).contains("quote mismatch"));
}

#[test]
fn bind_review_and_reference_errors() {
    let f = Fixture::new();
    f.json_edit(CONTRACT, |c| {
        c["review_queue"][0]["quotes"] = json!(["one"]);
        c["assumptions"][0]["node"] = json!("missing");
        c["definitions"][0]["nodes"] = json!(["missing"]);
    });
    let out = f.bind(1);
    assert!(out.contains("review_queue[0]"));
    assert!(out.contains("assumption unknown node"));
    assert!(out.contains("definition TestLaw.qualifies unknown node"));
}

#[test]
fn bind_banned_word_in_comment() {
    let f = Fixture::new();
    f.edit(LEAN, "-- 999", "-- sorry admit");
    let out = f.bind(1);
    assert!(out.contains("banned=1"));
    assert!(out.contains("banned word"));
}

#[test]
fn bind_missing_false_example() {
    let f = Fixture::new();
    f.edit(
        LEAN,
        "example : qualifies 8 = false := by decide",
        "-- removed",
    );
    assert!(f.bind(1).contains("missing Bool example"));
}

#[test]
fn bind_multiline_examples() {
    let f = Fixture::new();
    f.edit(
        LEAN,
        "example : qualifies 6 = true := by decide",
        "example :\n  qualifies 6\n  = true := by decide",
    );
    f.edit(
        LEAN,
        "example : qualifies 8 = false := by decide",
        "example : qualifies\n  8 = false := by decide",
    );
    assert!(f.bind(0).contains("example_missing=0"));
}

#[test]
fn bind_multiline_true_only() {
    let f = Fixture::new();
    f.edit(
        LEAN,
        "example : qualifies 6 = true := by decide",
        "example : qualifies\n  6 = true := by decide",
    );
    f.edit(
        LEAN,
        "example : qualifies 8 = false := by decide",
        "-- removed",
    );
    assert!(
        f.bind(1)
            .contains("qualifies missing Bool example true=false false=true")
    );
}

#[test]
fn bind_multiline_comment_is_not_false_example() {
    let f = Fixture::new();
    f.edit(
        LEAN,
        "example : qualifies 6 = true := by decide",
        "example : qualifies\n  6 = true := by decide",
    );
    f.edit(
        LEAN,
        "example : qualifies 8 = false := by decide",
        "/- example : qualifies 8 = false := by decide /- nested -/ -/",
    );
    assert!(
        f.bind(1)
            .contains("qualifies missing Bool example true=false false=true")
    );
}

#[test]
fn bind_example_name_as_argument_counts() {
    let f = Fixture::new();
    f.edit(
        LEAN,
        "example : qualifies 6 = true := by decide",
        "example : id\n  (qualifies 6) = true := by decide",
    );
    f.edit(
        LEAN,
        "example : qualifies 8 = false := by decide",
        "example : id\n  (qualifies 8) = false := by decide",
    );
    assert!(f.bind(0).contains("example_missing=0"));
}

fn add_test_input(f: &Fixture) {
    f.edit(
        LEAN,
        "end TestLaw",
        "private def sample : Nat :=\n  99 + 88\nexample : sample = 187 := by decide\nend TestLaw",
    );
    f.json_edit(CONTRACT, |c| c["test_inputs"] = json!(["TestLaw.sample"]));
}

#[test]
fn numbers_declared_private_test_input() {
    let f = Fixture::new();
    add_test_input(&f);
    let out = f.numbers(0);
    assert!(out.contains("literals=7 in_text=7"));
    assert!(out.contains("test_inputs=1 test_literals=2"));
}

#[test]
fn numbers_undeclared_test_input_reason() {
    let f = Fixture::new();
    add_test_input(&f);
    f.json_edit(CONTRACT, |c| {
        c.as_object_mut().unwrap().remove("test_inputs");
    });
    let out = f.numbers(1);
    assert!(out.contains(
        "계약에 없는 선언 TestLaw.sample value=99 (definitions에도 test_inputs에도 없음)"
    ));
    assert!(out.contains("test_inputs=0 test_literals=0"));
}

#[test]
fn bind_test_input_missing() {
    let f = Fixture::new();
    f.json_edit(CONTRACT, |c| {
        c["test_inputs"] = json!(["TestLaw.missingSample"])
    });
    assert!(f.bind(1).contains("bad_test_input=1"));
}

#[test]
fn bind_test_input_used_in_decision() {
    let f = Fixture::new();
    add_test_input(&f);
    f.edit(
        LEAN,
        "def workItem1 : Bool := true",
        "def workItem1 : Bool := TestLaw.sample == 99",
    );
    assert!(f.bind(1).contains("bad_test_input=1"));
}

#[test]
fn bind_test_input_in_slot() {
    let f = Fixture::new();
    add_test_input(&f);
    f.json_edit(CONTRACT, |c| {
        c["slots"][1]["lean"] = json!(["TestLaw.sample"])
    });
    assert!(f.bind(1).contains("bad_test_input=1"));
}

#[test]
fn bind_test_input_in_definition() {
    let f = Fixture::new();
    add_test_input(&f);
    f.json_edit(CONTRACT, |c| {
        c["definitions"][0]["lean_name"] = json!("TestLaw.sample")
    });
    assert!(f.bind(1).contains("bad_test_input=1"));
}

#[test]
fn test_inputs_reject_non_string_arrays() {
    let f = Fixture::new();
    for value in [
        json!("TestLaw.sample"),
        json!(["TestLaw.sample", 7]),
        json!(null),
    ] {
        f.json_edit(CONTRACT, |c| c["test_inputs"] = value);
        f.bind(2);
        f.numbers(2);
    }
}

#[test]
fn bind_test_inputs_allow_other_tests_and_theorems() {
    let f = Fixture::new();
    add_test_input(&f);
    f.edit(LEAN, "end TestLaw", "private def sample2 : Nat := sample + 1\ntheorem sample_ok : sample2 = 188 := by decide\n-- sample\ndef sampleOther : Nat := 0\nend TestLaw");
    f.json_edit(CONTRACT, |c| {
        c["test_inputs"] = json!(["TestLaw.sample", "TestLaw.sample2"])
    });
    assert!(f.bind(0).contains("bad_test_input=0"));
}

#[test]
fn bind_test_input_wrong_namespace_or_kind() {
    let f = Fixture::new();
    add_test_input(&f);
    for name in ["Other.sample", "TestLaw.Fact"] {
        f.json_edit(CONTRACT, |c| c["test_inputs"] = json!([name]));
        assert!(f.bind(1).contains("bad_test_input=1"));
    }
}

#[test]
fn bind_test_input_used_outside_declarations() {
    let f = Fixture::new();
    add_test_input(&f);
    f.edit(LEAN, "end TestLaw", "#check sample\nend TestLaw");
    assert!(f.bind(1).contains("bad_test_input=1"));
}

#[test]
fn bind_manifest_file_hash_and_size() {
    let f = Fixture::new();
    // Raw bytes change, canonical block does not.
    let raw = f.read(ARTICLE);
    f.write(ARTICLE, &(raw + " "));
    let out = f.bind(1);
    assert!(out.contains("manifest sha256"));
    assert!(out.contains("manifest bytes"));
    assert!(!out.contains("header block_sha256"));
}

#[test]
fn bind_missing_manifest_warns() {
    let f = Fixture::new();
    fs::remove_file(f.0.join(MANIFEST)).unwrap();
    let out = f.bind(0);
    assert!(out.contains("manifest.json absent"));
    assert!(out.contains("warnings=1"));
}

#[test]
fn canonical_empty_ho_and_mok_preserved() {
    let f = Fixture::new();
    let (date, block) = article_block(&fs::read(f.0.join(ARTICLE)).unwrap()).unwrap();
    assert_eq!(date, "20261209");
    assert_eq!(
        block,
        "제1조(시험용 가짜 조문)\n① 시험용 가짜 조문 5천만원, 100분의 5, 1,000원, 6개월.\n1. 시험용 가짜 조문 수치 7.\n\n"
    );
}

#[test]
fn numbers_valid_ignores_comments_strings_examples_and_projections() {
    let f = Fixture::new();
    let out = f.numbers(0);
    assert!(out.contains(
        "numbers defs=4 literals=7 in_text=7 exempt=0 not_in_text=0 uncontracted=0 warnings=0"
    ));
    assert_eq!(
        out,
        f.run(
            &[
                "numbers",
                "--lean-root",
                "lean",
                "--sources",
                "sources",
                "--graph",
                "graph"
            ],
            0
        )
    );
}

#[test]
fn numbers_not_in_text() {
    let f = Fixture::new();
    f.edit(LEAN, "n == 6", "n == 42");
    let out = f.numbers(1);
    assert!(out.contains("TestLaw.qualifies value=42 nodes=KR:act:999001:20261209#1-1"));
}

#[test]
fn numbers_exempted() {
    let f = Fixture::new();
    f.edit(LEAN, "n == 6", "n == 42");
    f.json_edit(
        CONTRACT,
        |c| {
            c["numbers_not_from_text"] =
                json!([{"lean_name":"TestLaw.qualifies","value":"42","why":"시험용 면제"}])
        },
    );
    assert!(f.numbers(0).contains("exempt=1"));
}

#[test]
fn numbers_unused_exemption_warns() {
    let f = Fixture::new();
    f.json_edit(
        CONTRACT,
        |c| {
            c["numbers_not_from_text"] =
                json!([{"lean_name":"TestLaw.qualifies","value":"42","why":"시험용 면제"}])
        },
    );
    assert!(f.numbers(0).contains("unused numbers_not_from_text"));
}

#[test]
fn numbers_uncontracted_def() {
    let f = Fixture::new();
    f.edit(
        LEAN,
        "def workItem1 : Bool := true",
        "def workItem1 : Nat := 99",
    );
    assert!(
        f.numbers(1)
            .contains("계약에 없는 선언 TestLaw.workItem1 value=99")
    );
}

#[test]
fn numbers_structure_default() {
    let f = Fixture::new();
    f.edit(LEAN, "limit : Nat := 2", "limit : Nat := 55");
    assert!(f.numbers(1).contains("TestLaw.Fact.limit value=55"));
}

#[test]
fn numbers_source_korean_units_and_references() {
    let numbers = source_numbers(
        "1. 5천만, 3백만, 1억, 10억, 2조, 100분의 5, 1,000원. 제172조제19항, 제43조의27, 제26편 제25장 제24절 제23목 제22호 <개정 2013.5.28> <신설 2001.2.3> [본조신설 2010.4.30]\n3의2. 8개월",
    );
    for n in [
        "5",
        "50000000",
        "3000000",
        "100000000",
        "1000000000",
        "2000000000000",
        "100",
        "1000",
        "8",
    ] {
        assert!(numbers.contains(n), "missing {n}: {numbers:?}");
    }
    for n in [
        "172", "19", "43", "27", "26", "25", "24", "23", "22", "2013", "28", "2001", "2010", "30",
    ] {
        assert!(!numbers.contains(n), "unexpected {n}: {numbers:?}");
    }
    assert!(source_numbers("제172조제1항\n3의2. 시험 <개정 2013.5.28>").is_empty());
}

#[test]
fn numbers_lean_word_boundaries() {
    use lawgate::numbers::lean_numbers;
    assert_eq!(
        lean_numbers("x.1 workItem1 항목2 a3' 4abc 5_6 (7) -8 09"),
        ["7", "8", "9"]
    );
}

#[test]
fn progress_new_and_deterministic() {
    let f = Fixture::new();
    assert!(
        f.progress("progress.csv", "articles.csv", 0)
            .contains("progress laws=1 articles=2")
    );
    let before = f.read("progress.csv");
    let articles = f.read("articles.csv");
    let rows = parse_csv(&before).unwrap();
    assert_eq!(
        rows[1],
        [
            "999001",
            "시험용 가짜 법령, 예시",
            "20261209",
            "L1; L2 2/7; L3 1/7",
            "W0",
            "안 돌림",
            "통과",
            "안 함",
            "1",
            "2026-12-09"
        ]
    );
    let rows = parse_csv(&articles).unwrap();
    assert_eq!(
        rows[1],
        [
            "999001",
            "20261209",
            "1",
            "5",
            "1",
            "0",
            "0",
            "0",
            "1",
            "3",
            "0",
            "Example.lean"
        ]
    );
    assert_eq!(
        rows[2],
        [
            "999001",
            "20261209",
            "2",
            "2",
            "0",
            "0",
            "0",
            "0",
            "1",
            "0",
            "1",
            "Example.lean"
        ]
    );
    f.progress("progress.csv", "articles.csv", 0);
    assert_eq!(before.as_bytes(), f.read("progress.csv").as_bytes());
    assert_eq!(articles.as_bytes(), f.read("articles.csv").as_bytes());
}

#[test]
fn progress_keeps_unrelated_law() {
    let f = Fixture::new();
    f.progress("progress.csv", "articles.csv", 0);
    let initial = f.read("progress.csv");
    let old = "000001,\"다른 법령, \"\"시험\"\"\",20250101,L1,A,통과,통과,완료,0,2025-01-01\n";
    let prior = initial.replace("W0", "OLD") + old;
    f.write("progress.csv", &prior);
    f.progress("progress.csv", "articles.csv", 0);
    let actual = f.read("progress.csv");
    assert!(actual.contains(old));
    assert!(!actual.contains("OLD"));
    assert_eq!(parse_csv(&actual).unwrap()[1][0], "000001");
}

#[test]
fn progress_unwritable_path_is_input_error() {
    let f = Fixture::new();
    f.progress("progress.csv", "missing/articles.csv", 2);
    assert!(!f.0.join("progress.csv").exists());
}

#[test]
fn progress_without_slots_l1() {
    let f = Fixture::new();
    fs::remove_file(f.0.join(CONTRACT)).unwrap();
    f.progress("progress.csv", "articles.csv", 0);
    assert_eq!(parse_csv(&f.read("progress.csv")).unwrap()[1][3], "L1");
    assert_eq!(parse_csv(&f.read("articles.csv")).unwrap().len(), 1);
}

#[test]
fn input_errors_bad_args_missing_file_and_schema() {
    let f = Fixture::new();
    assert!(f.run(&["bind"], 2).contains("missing required argument"));
    assert!(f.run(&["bogus"], 2).contains("unknown command"));
    fs::remove_file(f.0.join(ARTICLE)).unwrap();
    assert!(f.bind(2).contains("articles"));
    f.json_edit(CONTRACT, |c| c["schema"] = json!(1));
    assert!(f.numbers(2).contains("schema must be 2"));
    assert!(f.bind(2).contains("schema must be 2"));
    assert!(
        f.progress("progress.csv", "articles.csv", 2)
            .contains("schema must be 2")
    );
}

#[test]
fn input_errors_invalid_json() {
    let f = Fixture::new();
    f.write("graph.json", "{invalid");
    f.bind(2);
    f.numbers(2);
}

#[test]
fn numbers_indented_open_does_not_end_declaration() {
    let f = Fixture::new();
    f.edit(
        LEAN,
        "def itemValue : Nat := 7",
        "def itemValue : Nat :=\n  open Nat in\n  77",
    );
    assert!(f.numbers(1).contains("TestLaw.itemValue value=77"));
}

#[test]
fn bind_bool_signature_with_default_argument() {
    let f = Fixture::new();
    f.edit(LEAN, "(n : Nat) : Bool", "(n : Nat := 6) : Bool");
    f.edit(
        LEAN,
        "example : qualifies 8 = false := by decide",
        "-- removed",
    );
    assert!(f.bind(1).contains("missing Bool example"));
}

#[test]
fn progress_partial_article_reports_total_and_preserves_raw_old_row() {
    let f = Fixture::new();
    f.progress("progress.csv", "articles.csv", 0);
    let old = "\"000001\",\"다른 법령\",\"20250101\",\"L1\",\"A\",\"통과\",\"통과\",\"완료\",\"0\",\"2025-01-01\"\n";
    f.write("progress.csv", &(f.read("progress.csv") + old));
    f.json_edit(CONTRACT, |c| {
        c["slots"].as_array_mut().unwrap().remove(0);
    });
    f.progress("progress.csv", "articles.csv", 0);
    let law_csv = f.read("progress.csv");
    assert!(law_csv.contains(old));
    assert!(law_csv.contains("L1; L2 2/7; L3 0/7"));
    let articles = parse_csv(&f.read("articles.csv")).unwrap();
    assert_eq!(articles[1][3], "5");
    assert_eq!(articles[1][4], "0");
}

const FIELD_CONTRACT: &str = "field_spans/sources/Fields.sources.json";
const FIELD_LEAN: &str = "field_spans/lean/Fields.lean";
const EXTRACT: &str = "field_spans/extract.tsv";
const FIELD_NODE_A: &str = "KR:act:999001:20261209#1-1";
const FIELD_NODE_B: &str = "KR:act:999001:20261209#1-2";
const FIELD_NODE_C: &str = "KR:act:999001:20261209#1-3";

impl Fixture {
    fn fields(&self, code: i32) -> String {
        self.run(
            &[
                "fields",
                "--lean-root",
                "field_spans/lean",
                "--sources",
                "field_spans/sources",
                "--graph",
                "field_spans/graph.json",
                "--report",
                "fields.txt",
            ],
            code,
        )
    }

    fn spans_cmp(&self, code: i32) -> String {
        self.run(
            &[
                "spans-cmp",
                "--sources",
                "field_spans/sources",
                "--graph",
                "field_spans/graph.json",
                "--extract",
                EXTRACT,
                "--report",
                "spans.tsv",
            ],
            code,
        )
    }

    fn set_span(&self, index: usize, key: &str, value: &str) {
        self.json_edit(FIELD_CONTRACT, |c| {
            c["field_spans"][index][key] = json!(value)
        });
    }
}

#[test]
fn gate_span_fields_valid() {
    let f = Fixture::new();
    let out = f.fields(0);
    assert!(out.contains("FIELDS Fields.lean structures=1 fields=2 spans=2 missing_fields=0 unknown_fields=0 bad_node=0 empty_span=0 not_in_text=0"));
    assert!(out.contains("fields files=1 structures=1 fields=2 spans=2 missing_fields=0 unknown_fields=0 bad_node=0 empty_span=0 not_in_text=0"));
    assert_eq!(out, f.read("fields.txt"));
}

#[test]
fn gate_span_fields_missing() {
    let f = Fixture::new();
    f.json_edit(FIELD_CONTRACT, |c| {
        c["field_spans"].as_array_mut().unwrap().pop();
    });
    let out = f.fields(1);
    assert!(out.contains("missing_fields=1"));
    assert!(
        f.read("fields.txt")
            .contains("Fields.lean: missing field Facts.b")
    );
}

#[test]
fn gate_span_fields_not_in_text() {
    let f = Fixture::new();
    f.set_span(0, "span", "임직원 가나다");
    assert!(f.fields(1).contains("not_in_text=1"));
}

#[test]
fn gate_span_fields_unknown() {
    let f = Fixture::new();
    f.set_span(0, "field", "Facts.absent");
    let out = f.fields(1);
    assert!(out.contains("missing_fields=1 unknown_fields=1"));
}

#[test]
fn gate_span_fields_bad_node() {
    let f = Fixture::new();
    f.set_span(0, "node", "KR:act:999001:20261209#1-99");
    assert!(f.fields(1).contains("bad_node=1"));
    f.set_span(0, "node", "KR:act:999001:20261209#2-1");
    assert!(f.fields(1).contains("bad_node=1"));
}

#[test]
fn gate_span_fields_empty() {
    let f = Fixture::new();
    f.set_span(0, "span", " \t\n ");
    assert!(f.fields(1).contains("empty_span=1"));
}

#[test]
fn gate_span_fields_multiple_members_and_spans() {
    let f = Fixture::new();
    f.json_edit(FIELD_CONTRACT, |c| {
        c["field_spans"].as_array_mut().unwrap().push(json!({
            "field": "Facts.a", "node": FIELD_NODE_B, "span": "라마"
        }));
    });
    assert!(f.fields(0).contains("structures=1 fields=2 spans=3"));
}

#[test]
fn gate_span_fields_no_structure() {
    let f = Fixture::new();
    f.write(
        FIELD_LEAN,
        "namespace TestLaw\ndef exampleValue : Bool := true\nend TestLaw\n",
    );
    f.json_edit(FIELD_CONTRACT, |c| {
        c.as_object_mut().unwrap().remove("field_spans");
    });
    assert!(f.fields(0).contains("structures=0 fields=0 spans=0"));
}

#[test]
fn gate_span_fields_normalized() {
    let f = Fixture::new();
    f.set_span(0, "span", "  상장법인의\t\n 임직원  ");
    f.fields(0);
}

#[test]
fn gate_span_cmp_inside_and_same() {
    let f = Fixture::new();
    let out = f.spans_cmp(0);
    assert!(out.contains("SPANSCMP Fields.lean spans=2 same=1 u1_inside=1 extract_inside=0 overlap=0 no_match=0 not_compared=0 nodes_with_spans=2 nodes_compared=2"));
    assert!(out.contains("spans_cmp files=1 spans=2 same=1 u1_inside=1 extract_inside=0 overlap=0 no_match=0 not_compared=0 extract_lines=4 extract_not_in_text=0 extract_wide=0 extract_unknown_node=0 nodes_with_spans=2 nodes_compared=2 nodes_not_compared=0"));
    assert_eq!(
        f.read("spans.tsv"),
        format!(
            "file\tfield\tnode\tclass\tu1_span\textract\nFields.lean\tFacts.a\t{FIELD_NODE_A}\tu1_inside\t상장법인의 임직원\t해당 상장법인의 임직원 뒷말\nFields.lean\tFacts.b\t{FIELD_NODE_B}\tsame\t가나다\t가나다\n"
        )
    );
}

#[test]
fn gate_span_cmp_not_in_text() {
    let f = Fixture::new();
    f.write(
        EXTRACT,
        &format!("{FIELD_NODE_A}\t상장법인의 임직원 없음\n{FIELD_NODE_A}\t상장법인의 임직원\n"),
    );
    let out = f.spans_cmp(0);
    assert!(out.contains("extract_not_in_text=1 extract_wide=0"));
    assert!(
        f.read("spans.tsv")
            .contains("\tsame\t상장법인의 임직원\t상장법인의 임직원")
    );
}

#[test]
fn gate_span_cmp_wide_including_exact_threshold() {
    let f = Fixture::new();
    f.set_span(0, "node", FIELD_NODE_C);
    f.set_span(0, "span", "라마");
    f.write(EXTRACT, &format!("{FIELD_NODE_C}\t가나다라마바사아\n{FIELD_NODE_C}\t가나다라마바사아자\n{FIELD_NODE_C}\t라마\n"));
    let out = f.spans_cmp(0);
    assert!(out.contains("extract_not_in_text=0 extract_wide=2"));
    assert!(f.read("spans.tsv").contains("\tsame\t라마\t라마"));
}

#[test]
fn gate_span_cmp_no_extract() {
    let f = Fixture::new();
    f.write(EXTRACT, "# comment\n\n");
    let out = f.spans_cmp(0);
    assert!(out.contains("not_compared=2 extract_lines=0"));
    assert!(out.contains("nodes_with_spans=2 nodes_compared=0 nodes_not_compared=2"));
}

#[test]
fn gate_span_cmp_repeated_occurrence() {
    let f = Fixture::new();
    f.write(EXTRACT, &format!("{FIELD_NODE_B}\t하 가나다\n"));
    let out = f.spans_cmp(0);
    assert!(out.contains("same=0 u1_inside=1"));
    assert!(
        f.read("spans.tsv")
            .contains("\tu1_inside\t가나다\t하 가나다")
    );
}

#[test]
fn gate_span_cmp_other_classes_and_unknown() {
    let f = Fixture::new();
    f.json_edit(FIELD_CONTRACT, |c| {
        c["field_spans"].as_array_mut().unwrap().push(json!({
            "field": "Facts.a", "node": FIELD_NODE_A, "span": "추가 조건"
        }));
        c["field_spans"].as_array_mut().unwrap().push(json!({
            "field": "Facts.a", "node": FIELD_NODE_A, "span": "임직원 뒷말"
        }));
    });
    f.write(EXTRACT, &format!("{FIELD_NODE_A}\t임직원\n{FIELD_NODE_A}\t법인의 임직원 뒷말 추가\n{FIELD_NODE_A}\t임직원 뒷말\n{FIELD_NODE_B}\t아자차\nKR:act:999001:20261209#2-1\t다른 조문\n"));
    // An exact match is outranked by a strict containing interval.
    let out = f.spans_cmp(0);
    assert!(
        out.contains("same=0 u1_inside=1 extract_inside=1 overlap=1 no_match=1 not_compared=0")
    );
    assert!(out.contains("extract_unknown_node=1"));
    assert!(
        f.read("spans.tsv")
            .contains("\toverlap\t추가 조건\t법인의 임직원 뒷말 추가")
    );
}

#[test]
fn gate_span_cmp_extract_inside_best_overlap() {
    let f = Fixture::new();
    f.write(
        EXTRACT,
        &format!("{FIELD_NODE_A}\t임직원\n{FIELD_NODE_A}\t법인의 임직원\n"),
    );
    let out = f.spans_cmp(0);
    assert!(out.contains("extract_inside=1"));
    assert!(
        f.read("spans.tsv")
            .contains("\textract_inside\t상장법인의 임직원\t법인의 임직원")
    );
}

#[test]
fn gate_span_cmp_invalid_tsv_is_input_error() {
    let f = Fixture::new();
    f.write(EXTRACT, "missing delimiter\n");
    assert!(f.spans_cmp(2).contains("line 1"));
    assert!(!f.0.join("spans.tsv").exists());
}
