mod common;
use common::Temp;
use lawgen::norms::{self, EXIT_INCOMPLETE, EXIT_INVALID, Outcome};
use serde_json::Value;
use std::{
    fs,
    path::{Path, PathBuf},
    process::Command,
};

const MSTS: [&str; 3] = ["150692", "195596", "240259"];
const LAW_IDS: &str = "010381,010496,006594";
const DROPPED: &str = "KR:act:010381:20140128#1-0";

fn fixtures() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).join("fixtures")
}
fn reading(kind: &str, mst: &str) -> PathBuf {
    fixtures().join("norms").join(format!("{kind}_{mst}.jsonl"))
}
/// Structure graph of the three pilot laws, built from the web fixtures.
fn pilot_graph(t: &Temp) -> PathBuf {
    let all = fs::read_to_string(fixtures().join("laws_all.jsonl")).unwrap();
    let rows: Vec<&str> = all
        .lines()
        .filter(|l| MSTS.iter().any(|m| l.contains(&format!("\"mst\":\"{m}\""))))
        .collect();
    assert_eq!(rows.len(), 3);
    let list = t.path().join("laws3.jsonl");
    fs::write(&list, format!("{}\n", rows.join("\n"))).unwrap();
    let graph = t.path().join("graph");
    lawgen::graph::run(&fixtures(), &list, &graph).unwrap();
    graph
}
/// Copy a reading, editing its rows.
fn edited(t: &Temp, src: &Path, name: &str, edit: impl Fn(&mut Vec<Value>)) -> PathBuf {
    let mut rows: Vec<Value> = fs::read_to_string(src)
        .unwrap()
        .lines()
        .filter(|l| !l.trim().is_empty())
        .map(|l| serde_json::from_str(l).unwrap())
        .collect();
    edit(&mut rows);
    let text: String = rows.iter().map(|r| format!("{r}\n")).collect();
    let path = t.path().join(name);
    fs::write(&path, text).unwrap();
    path
}
fn pairs(final_150692: &Path) -> Vec<(PathBuf, PathBuf)> {
    MSTS.iter()
        .map(|m| {
            let fin = if *m == "150692" {
                final_150692.to_path_buf()
            } else {
                reading("norms_final", m)
            };
            (reading("places", m), fin)
        })
        .collect()
}
fn run_cli(args: &[&str]) -> i32 {
    Command::new(env!("CARGO_BIN_EXE_lawgen"))
        .args(args)
        .status()
        .unwrap()
        .code()
        .unwrap()
}

#[test]
fn compare_pilot_counts() {
    let t = Temp::new("norms-compare");
    let sets: Vec<_> = MSTS
        .iter()
        .map(|m| {
            (
                reading("places", m),
                reading("norms_cos", m),
                reading("norms_gemini", m),
            )
        })
        .collect();
    let out = t.path().join("cos_vs_gemini.tsv");
    let s = norms::compare(&sets, &out).unwrap();
    assert_eq!((s.places, s.same, s.diverge), (147, 98, 49));
    assert_eq!(fs::read_to_string(&out).unwrap().lines().count(), 50);
    let summary: Value = serde_json::from_str(
        &fs::read_to_string(t.path().join("cos_vs_gemini.tsv.summary.json")).unwrap(),
    )
    .unwrap();
    assert_eq!(summary["diverge"], 49);
    assert_eq!(summary["places"], 147);
}

#[test]
fn compare_same_one_kind_and_count_mismatch() {
    let t = Temp::new("norms-compare-small");
    let places = reading("places", "150692");
    let fin = reading("norms_final", "150692");
    let out = t.path().join("same.tsv");
    let s = norms::compare(&[(places.clone(), fin.clone(), fin.clone())], &out).unwrap();
    assert_eq!((s.places, s.diverge), (44, 0));
    assert_eq!(fs::read_to_string(&out).unwrap().lines().count(), 1);

    let changed = edited(&t, &fin, "kind.jsonl", |rows| {
        rows[0]["rules"][0]["kind"] = "duty".into();
    });
    let out = t.path().join("one.tsv");
    let s = norms::compare(&[(places.clone(), fin.clone(), changed)], &out).unwrap();
    assert_eq!(s.diverge, 1);
    let tsv = fs::read_to_string(&out).unwrap();
    let row = tsv.lines().nth(1).unwrap();
    assert!(row.starts_with(&format!("{DROPPED}\t")));
    assert!(row.contains("\tpurpose\tduty\t1\t1"));

    let short = edited(&t, &fin, "short.jsonl", |rows| {
        rows.pop();
    });
    let err = norms::compare(&[(places, fin, short)], &t.path().join("bad.tsv")).unwrap_err();
    assert!(err.to_string().contains("43 readings for 44 places"));
}

#[test]
fn lean_pilot_complete_and_names_match_structure() {
    let t = Temp::new("norms-lean");
    let graph = pilot_graph(&t);
    let check = t.path().join("check");
    let root = t.path().join("lean");
    lawgen::check::run(&graph, &check).unwrap();
    lawgen::lean::run(&graph, &check, &root, Some(LAW_IDS), 400, 1500, None).unwrap();
    let Outcome::Written(r) = norms::lean(
        &graph,
        &pairs(&reading("norms_final", "150692")),
        &root,
        400,
    )
    .unwrap() else {
        panic!("pilot readings rejected");
    };
    assert!(r.incomplete.is_empty(), "{:?}", r.incomplete);
    assert_eq!(r.items, 147);
    assert_eq!(r.theorems, 2 * r.coverages);
    assert_eq!(r.modules.len(), 3);
    // Every Sec value a Norms module names is defined in the structure module it imports.
    let mut named = 0;
    for law in ["010381", "010496", "006594"] {
        let text = fs::read_to_string(root.join(format!("LawKr/Norms/N{law}.lean"))).unwrap();
        for word in ["sorry", "admit", "axiom", "unsafe", "native_decide"] {
            assert!(!text.contains(word), "{word} in N{law}");
        }
        assert!(
            text.contains("theorem cov_1_complete : cov_1.complete = true := by decide +kernel")
        );
        let s0 = fs::read_to_string(root.join(format!("LawKr/Laws/L{law}/S0.lean"))).unwrap();
        assert!(text.contains(&format!("import LawKr.Laws.L{law}.S0")));
        for piece in text.split(&format!("LawKr.Laws.L{law}.«")).skip(1) {
            let name = piece.split('»').next().unwrap();
            assert!(
                s0.contains(&format!("noncomputable def «{name}» : Sec")),
                "{name}"
            );
            named += 1;
        }
    }
    assert!(named > 147);
    let root_text = fs::read_to_string(root.join("LawKr/Norms.lean")).unwrap();
    assert_eq!(
        root_text
            .lines()
            .filter(|l| l.starts_with("import LawKr.Norms.N"))
            .count(),
        3
    );
    let manifest: Value =
        serde_json::from_str(&fs::read_to_string(root.join("norms_lean_manifest.json")).unwrap())
            .unwrap();
    assert_eq!(manifest["items"], 147);
}

#[test]
fn lean_dropped_place_is_incomplete() {
    let t = Temp::new("norms-drop");
    let graph = pilot_graph(&t);
    let fin = edited(
        &t,
        &reading("norms_final", "150692"),
        "drop.jsonl",
        |rows| {
            rows.retain(|r| r["node"] != DROPPED);
        },
    );
    let out = t.path().join("drop");
    let Outcome::Written(r) = norms::lean(&graph, &pairs(&fin), &out, 400).unwrap() else {
        panic!("dropped reading rejected");
    };
    assert_eq!(r.incomplete, vec!["LawKr.Norms.N010381.cov_1".to_owned()]);
    assert_eq!(r.items, 146);
    let text = fs::read_to_string(out.join("LawKr/Norms/N010381.lean")).unwrap();
    assert!(
        text.contains(
            "noncomputable def cov_1 : Coverage := ⟨LawKr.Laws.L010381.«a1», [], [some 0]⟩"
        )
    );
    let places = reading("places", "150692");
    let drop_out = t.path().join("drop_cli");
    let args = [
        "norms",
        "lean",
        "--graph",
        graph.to_str().unwrap(),
        "--out",
        drop_out.to_str().unwrap(),
        "--places",
        places.to_str().unwrap(),
        "--final",
        fin.to_str().unwrap(),
    ];
    assert_eq!(run_cli(&args), EXIT_INCOMPLETE);
}

#[test]
fn lean_rejects_bad_quote_and_kind() {
    let t = Temp::new("norms-bad");
    let graph = pilot_graph(&t);
    let src = reading("norms_final", "150692");
    let quote = edited(&t, &src, "quote.jsonl", |rows| {
        rows[0]["rules"][0]["quote"] = "원문에 없는 \"글\"\\".into();
    });
    let out = t.path().join("quote");
    let Outcome::Invalid(p) = norms::lean(&graph, &pairs(&quote), &out, 400).unwrap() else {
        panic!("bad quote accepted");
    };
    assert_eq!(p.len(), 1);
    assert!(p[0].contains(DROPPED) && p[0].contains("quote"));
    assert!(!out.exists());
    let places = reading("places", "150692");
    let args = [
        "norms",
        "lean",
        "--graph",
        graph.to_str().unwrap(),
        "--out",
        out.to_str().unwrap(),
        "--places",
        places.to_str().unwrap(),
        "--final",
        quote.to_str().unwrap(),
    ];
    assert_eq!(run_cli(&args), EXIT_INVALID);
    assert!(!out.exists());

    let kind = edited(&t, &src, "kind.jsonl", |rows| {
        rows[0]["rules"][0]["kind"] = "obligation".into();
    });
    let Outcome::Invalid(p) = norms::lean(&graph, &pairs(&kind), &out, 400).unwrap() else {
        panic!("unknown kind accepted");
    };
    assert!(p.iter().any(|m| m.contains("unknown kind \"obligation\"")));
    assert_ne!(run_cli(&["norms", "lean", "--graph", "x", "--out", "y"]), 0);
}

#[test]
fn lean_escapes_strings() {
    let t = Temp::new("norms-escape");
    let graph = pilot_graph(&t);
    let fin = edited(&t, &reading("norms_final", "150692"), "esc.jsonl", |rows| {
        rows[0]["rules"][0]["who"] = "따옴표 \"q\" 역슬래시 \\ 줄\n끝".into();
    });
    let out = t.path().join("esc");
    let Outcome::Written(r) = norms::lean(&graph, &pairs(&fin), &out, 400).unwrap() else {
        panic!("escape reading rejected");
    };
    assert!(r.incomplete.is_empty());
    let text = fs::read_to_string(out.join("LawKr/Norms/N010381.lean")).unwrap();
    assert!(text.contains("\"따옴표 \\\"q\\\" 역슬래시 \\\\ 줄\\n끝\""));
}
