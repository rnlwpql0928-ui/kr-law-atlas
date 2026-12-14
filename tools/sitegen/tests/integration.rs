use serde_json::{Value, json};
use sitegen::{
    cases::{LawName, parse_ref_articles},
    graph::number_key,
    lean::{self, ExampleKind},
    route::{self, Line, Route, Stop},
};
use std::{
    collections::BTreeMap,
    fs,
    path::{Path, PathBuf},
    process::{Command, Output},
    sync::atomic::{AtomicU64, Ordering},
};
static NEXT: AtomicU64 = AtomicU64::new(0);
fn temp() -> PathBuf {
    let time = std::time::SystemTime::now()
        .duration_since(std::time::UNIX_EPOCH)
        .unwrap()
        .as_nanos();
    let path = Path::new(env!("CARGO_MANIFEST_DIR"))
        .join("target/test-fixtures")
        .join(format!(
            "sitegen-test-{}-{time}-{}",
            std::process::id(),
            NEXT.fetch_add(1, Ordering::Relaxed)
        ));
    fs::create_dir_all(&path).unwrap();
    path
}
fn copy_tree(from: &Path, to: &Path) {
    fs::create_dir_all(to).unwrap();
    for e in fs::read_dir(from).unwrap() {
        let e = e.unwrap();
        let t = to.join(e.file_name());
        if e.path().is_dir() {
            copy_tree(&e.path(), &t);
        } else {
            fs::copy(e.path(), t).unwrap();
        }
    }
}
fn fixture_at(path: &Path) -> PathBuf {
    copy_tree(
        &Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/fixtures/mini"),
        path,
    );
    path.to_path_buf()
}
fn fixture() -> PathBuf {
    fixture_at(&temp().join("mini"))
}
fn cli(args: &[&str]) -> Output {
    Command::new(env!("CARGO_BIN_EXE_sitegen"))
        .args(args)
        .output()
        .unwrap()
}
fn command(mode: &str, root: &Path, out: &Path) -> Output {
    Command::new(env!("CARGO_BIN_EXE_sitegen"))
        .arg(mode)
        .arg("--root")
        .arg(root)
        .arg("--out")
        .arg(out)
        .output()
        .unwrap()
}
fn assert_code(o: Output, code: i32) {
    assert_eq!(
        o.status.code(),
        Some(code),
        "stdout: {}\nstderr: {}",
        String::from_utf8_lossy(&o.stdout),
        String::from_utf8_lossy(&o.stderr)
    );
}
fn build(root: &Path) -> PathBuf {
    let out = root.join("output");
    assert_code(command("build", root, &out), 0);
    out
}
fn read(path: &Path) -> String {
    fs::read_to_string(path).unwrap()
}
fn json_file(path: &Path) -> Value {
    serde_json::from_str(&read(path)).unwrap()
}
fn all_bytes(root: &Path) -> BTreeMap<String, Vec<u8>> {
    fn walk(root: &Path, dir: &Path, files: &mut BTreeMap<String, Vec<u8>>) {
        for entry in fs::read_dir(dir).unwrap() {
            let p = entry.unwrap().path();
            if p.is_dir() {
                walk(root, &p, files);
            } else {
                files.insert(
                    p.strip_prefix(root).unwrap().to_string_lossy().into_owned(),
                    fs::read(&p).unwrap(),
                );
            }
        }
    }
    let mut files = BTreeMap::new();
    walk(root, root, &mut files);
    files
}
#[test]
fn deterministic() {
    let root = fixture();
    let a = build(&root);
    let first = all_bytes(&a);
    let mt = fs::metadata(a.join("index.html"))
        .unwrap()
        .modified()
        .unwrap();
    assert_code(command("build", &root, &a), 0);
    assert_eq!(first, all_bytes(&a));
    assert_eq!(
        mt,
        fs::metadata(a.join("index.html"))
            .unwrap()
            .modified()
            .unwrap()
    );
    let b = root.join("output2");
    assert_code(command("build", &root, &b), 0);
    assert_eq!(first, all_bytes(&b));
}
#[test]
fn lean_edit_does_not_churn_unrelated_html() {
    let root = fixture();
    let out = build(&root);
    let unaffected = fs::read(out.join("a/000002/1.html")).unwrap();
    let affected = fs::read(out.join("a/000001/2.html")).unwrap();
    let manifest = json_file(&out.join("data/build.json"));
    let assert_footers = || {
        for (path, bytes) in all_bytes(&out) {
            if path.ends_with(".html") {
                let html = String::from_utf8(bytes).unwrap();
                let (_, tail) = html.split_once("<footer class=\"site-footer\">").unwrap();
                let (footer, _) = tail.split_once("</footer>").unwrap();
                assert!(!footer.contains("· 입력 "), "{path}: {footer}");
                assert!(footer.contains("data/build.json"), "{path}: {footer}");
            }
        }
    };
    assert_footers();
    let path = root.join("slice/lean/Example.lean");
    let text = read(&path);
    let edited = text.replace(
        "def eligible (x : Facts) : Bool := x.ready",
        "def eligible (x : Facts) : Bool := x.ready -- comment inside declaration",
    );
    assert_ne!(text, edited);
    fs::write(path, edited).unwrap();
    assert_code(command("build", &root, &out), 0);
    let updated = json_file(&out.join("data/build.json"));
    assert_ne!(manifest["input_sha256"], updated["input_sha256"]);
    assert_eq!(unaffected, fs::read(out.join("a/000002/1.html")).unwrap());
    assert_ne!(affected, fs::read(out.join("a/000001/2.html")).unwrap());
    assert_footers();
    assert_code(command("check", &root, &out), 0);
}
#[test]
fn ordinance_municipality_grouping_and_lg_codes() {
    let root = fixture();
    let out = build(&root);
    let empty = read(&out.join("index.html"));
    assert!(empty.contains("<section class=\"col col--empty\" data-col=\"ordinance\" aria-labelledby=\"col-head-ordinance\"><h2 class=\"col-head\" id=\"col-head-ordinance\">자치법규</h2><p class=\"col-empty-note\">자료 없음</p></section>"));
    assert!(!empty.contains("region-select-ordinance"));
    let central_map = json_file(&out.join("data/map.json"));
    let central_search = json_file(&out.join("data/search.json"));

    let config = root.join("tools/sitegen/config");
    let path = config.join("sitegen.json");
    let mut c = json_file(&path);
    c["lg_codes_csv"] = json!("tools/sitegen/config/lg_codes.csv");
    fs::write(path, c.to_string()).unwrap();
    let path = config.join("jurisdiction.kr.json");
    let mut jurisdiction = json_file(&path);
    let ordinance = jurisdiction["columns"]
        .as_array_mut()
        .unwrap()
        .iter_mut()
        .find(|col| col["key"] == "ordinance")
        .unwrap();
    ordinance["tiers"] = json!(["ordinance", "ordin"]);
    ordinance["kind_names"] = json!(["조례", "규칙"]);
    ordinance["group_by"] = json!("municipality");
    fs::write(path, jurisdiction.to_string()).unwrap();
    fs::write(
        config.join("lg_codes.csv"),
        "lg_code,level,full_name,name,parent_code,parent_name,status,source_file\n\
         6260000,광역,부산광역시,본청,6260000,부산광역시,현행,fixture\n\
         6110000,광역,서울특별시,본청,6110000,서울특별시,현행,fixture\n\
         3040000,기초,서울특별시 광진구,광진구,6110000,서울특별시,현행,fixture\n",
    )
    .unwrap();
    assert_code(command("build", &root, &out), 0);
    assert_eq!(empty, read(&out.join("index.html")));

    let act = "KR:act:000001:20260101#2-1";
    let fixtures = [
        (
            "2145180",
            "KR:ordin:3040000:2145180:20260227",
            "견본 광진구 조례",
            "조례",
            "ordin",
            None,
            None,
            "3040000",
            "서울특별시 광진구",
            "6110000",
            "서울특별시",
        ),
        (
            "2000351",
            "KR:ordin:6110000:2000351:20261001",
            "견본 서울시 규칙",
            "규칙",
            "ordinance",
            Some("6110000"),
            None,
            "6110000",
            "서울특별시",
            "6110000",
            "서울특별시",
        ),
        (
            "3000001",
            "KR:ordin:6260000:3000001:20260101",
            "견본 부산시 조례",
            "조례",
            "ordin",
            Some("9999999"),
            Some("부산광역시"),
            "6260000",
            "부산광역시",
            "6260000",
            "부산광역시",
        ),
    ];
    let edge_path = root.join("data/graph/000001/123_20260101/edges.jsonl");
    let mut edges = read(&edge_path);
    for (key, id, name, kind, tier, code, issuer, ..) in fixtures {
        let effective = id.rsplit(':').next().unwrap();
        let dir = root.join(format!("data/graph/{key}/123_{effective}"));
        fs::create_dir_all(&dir).unwrap();
        fs::write(
            dir.join("meta.json"),
            json!({"law":{"id":id,"law_id":key,"name":name,"kind_name":kind,"mst":"123","effective":effective,"tier":tier,"source_url":"https://www.law.go.kr","lg_code":code,"issuer":issuer}}).to_string(),
        )
        .unwrap();
        let article = format!("{id}#1");
        let nodes = [
            json!({"id":id,"kind":"law","parent":null,"label":name,"text":"","chars":0,"deleted":false}),
            json!({"id":article,"kind":"article","parent":id,"label":"제1조","text":"","chars":0,"deleted":false}),
        ];
        fs::write(
            dir.join("nodes.jsonl"),
            nodes
                .iter()
                .map(Value::to_string)
                .collect::<Vec<_>>()
                .join("\n"),
        )
        .unwrap();
        fs::write(
            dir.join("edges.jsonl"),
            json!({"from":article,"to":act,"kind":"ordinance_basis","evidence":"근거 조문","resolved":true}).to_string(),
        )
        .unwrap();
        edges.push('\n');
        edges.push_str(
            &json!({"from":act,"to":article,"kind":"ordinance_delegation","evidence":"조례","resolved":true}).to_string(),
        );
    }
    fs::write(&edge_path, edges).unwrap();
    assert_code(command("build", &root, &out), 0);
    let html = read(&out.join("index.html"));
    assert!(html.contains(
        "<section class=\"col col--grouped\" data-col=\"ordinance\" aria-labelledby=\"col-head-ordinance\" data-group-by=\"municipality\">"
    ));
    assert!(html.contains("id=\"region-select-ordinance\""));
    for option in [
        "<option value=\"\">전체 지역 (3건)</option>",
        "<option value=\"6110000\">서울특별시 (2건)</option>",
        "<option value=\"6260000\">부산광역시 (1건)</option>",
    ] {
        assert!(html.contains(option), "{option}");
    }
    let groups = fixtures.map(|(_, _, _, _, _, _, _, code, _, region_code, _)| {
        html.find(&format!(
            "<details class=\"muni-group\" data-region=\"{region_code}\" data-lg=\"{code}\">"
        ))
        .unwrap()
    });
    assert!(groups.windows(2).all(|pair| pair[0] < pair[1]));

    let map = json_file(&out.join("data/map.json"));
    let search = json_file(&out.join("data/search.json"));
    let cards = map["laws"].as_array().unwrap();
    let search_laws = search["laws"].as_array().unwrap();
    let act_index = cards
        .iter()
        .position(|card| card["key"] == "000001")
        .unwrap();
    let act_tick = cards[act_index]["first"].as_u64().unwrap();
    let links = map["links"].as_array().unwrap();
    for key in ["000001", "000002"] {
        let card = cards.iter().find(|card| card["key"] == key).unwrap();
        let entry = search_laws.iter().find(|law| law["key"] == key).unwrap();
        assert_eq!(
            card,
            central_map["laws"]
                .as_array()
                .unwrap()
                .iter()
                .find(|c| c["key"] == key)
                .unwrap()
        );
        assert_eq!(
            entry,
            central_search["laws"]
                .as_array()
                .unwrap()
                .iter()
                .find(|l| l["key"] == key)
                .unwrap()
        );
        for field in ["lg_code", "municipality", "region_code", "region"] {
            assert!(card.get(field).is_none(), "{key}: {field}");
            assert!(entry.get(field).is_none(), "{key}: {field}");
        }
    }
    for (key, _, name, _, _, _, _, code, muni, region_code, region) in fixtures {
        let (index, card) = cards
            .iter()
            .enumerate()
            .find(|(_, c)| c["key"] == key)
            .unwrap();
        let entry = search_laws.iter().find(|law| law["key"] == key).unwrap();
        for (field, value) in [
            ("lg_code", code),
            ("municipality", muni),
            ("region", region),
        ] {
            assert_eq!(card[field], value, "{key}: {field}");
            assert_eq!(entry[field], value, "{key}: {field}");
        }
        assert_eq!(card["region_code"], region_code);
        assert_eq!(card["col"], "ordinance");
        assert_eq!(card["name"], name);
        let tick = card["first"].as_u64().unwrap();
        assert!(links.contains(&json!([act_tick, index, tick, 2, 1])));
        assert!(links.contains(&json!([tick, act_index, act_tick, 1, 1])));
        let page = read(&out.join(format!("law/{key}.html")));
        assert!(page.contains(&format!("<dt>지자체</dt><dd>{muni}</dd>")));
    }
    let manifest = json_file(&out.join("data/build.json"));
    assert_eq!(manifest["counts"]["edges"]["delegation"], 5);
    assert!(
        manifest["inputs"]
            .as_array()
            .unwrap()
            .iter()
            .any(|input| input["path"] == "tools/sitegen/config/lg_codes.csv")
    );
    let first = all_bytes(&out);
    assert_code(command("build", &root, &out), 0);
    assert_eq!(first, all_bytes(&out));
    assert_code(command("check", &root, &out), 0);

    // With no CSV, an issuer remains visible; an unknown issuer/code does not
    // imply a region. A code embedded in an ID alone cannot supply a name.
    let path = config.join("sitegen.json");
    c.as_object_mut().unwrap().remove("lg_codes_csv");
    fs::write(path, c.to_string()).unwrap();
    assert_code(command("build", &root, &out), 0);
    let map = json_file(&out.join("data/map.json"));
    let cards = map["laws"].as_array().unwrap();
    for (key, code, muni) in [
        ("2145180", "0000000", "지자체 미분류"),
        ("2000351", "0000000", "지자체 미분류"),
        ("3000001", "9999999", "부산광역시"),
    ] {
        let card = cards.iter().find(|card| card["key"] == key).unwrap();
        assert_eq!(card["lg_code"], code);
        assert_eq!(card["municipality"], muni);
        assert_eq!(card["region_code"], "0000000");
        assert_eq!(card["region"], "지역 미분류");
    }
    let html = read(&out.join("index.html"));
    assert!(html.contains("<option value=\"0000000\">지역 미분류 (3건)</option>"));
    assert_code(command("check", &root, &out), 0);
}
#[test]
fn admrule_delegation_aliases_preserve_links_and_unknown_kinds_fail() {
    let root = fixture();
    let out = build(&root);
    let map = fs::read(out.join("data/map.json")).unwrap();
    let counts = json_file(&out.join("data/build.json"))["counts"].clone();
    let path = root.join("data/graph/000001/123_20260101/edges.jsonl");
    let original = read(&path);
    let aliased = original
        .replace("\"delegation\"", "\"admrule_delegation\"")
        .replace("\"notice_delegation\"", "\"admrule_delegation\"");
    assert_ne!(original, aliased);
    fs::write(&path, &aliased).unwrap();
    assert_code(command("build", &root, &out), 0);
    assert_eq!(map, fs::read(out.join("data/map.json")).unwrap());
    assert_eq!(counts, json_file(&out.join("data/build.json"))["counts"]);
    assert_code(command("check", &root, &out), 0);
    fs::write(
        path,
        aliased.replace("\"admrule_delegation\"", "\"unknown_delegation\""),
    )
    .unwrap();
    let output = command("build", &root, &out);
    assert!(String::from_utf8_lossy(&output.stderr).contains("선 종류 또는 출발 노드 오류"));
    assert_code(output, 1);
}
#[test]
fn escaped() {
    let root = fixture();
    let out = build(&root);
    for p in ["a/000001/2.html", "case/123.html", "review.html"] {
        let html = read(&out.join(p));
        assert!(html.contains("&lt;script&gt;&amp;&quot;"), "{p}");
        assert!(!html.contains("<script>&\""), "{p}");
    }
    let html = read(&out.join("a/000001/2.html"));
    assert!(html.contains("-- &lt;script&gt;&amp;&quot;"));
}
#[test]
fn reference_parsing() {
    let a = "KR:act:000001:20260101";
    let d = "KR:decree:000002:20260101";
    let laws = [
        LawName {
            id: a.into(),
            name: "시험에 관한 법률".into(),
            aliases: vec!["시험법".into()],
        },
        LawName {
            id: d.into(),
            name: "시험에 관한 법률 시행령".into(),
            aliases: vec!["시험법 시행령".into()],
        },
    ];
    let nodes = [
        format!("{a}#2"),
        format!("{a}#2-1"),
        format!("{a}#2-2"),
        format!("{a}#2-2-1"),
        format!("{a}#3"),
        format!("{d}#1"),
    ]
    .into_iter()
    .collect();
    let f = parse_ref_articles(
        "「시험에 관한 법률」 제2조제1항, 같은 항 제1호, 같은 조 제2항, 같은 항 제1호 및 제3조, 같은 법 시행령 제1조, 다른 법 제2조, 제3조",
        &laws,
        &nodes,
    );
    assert_eq!(f.len(), 8);
    assert_eq!(
        f.iter().map(|f| f.resolved).collect::<Vec<_>>(),
        [true, false, true, true, true, true, false, false]
    );
    assert_eq!(f[1].node, Some(format!("{a}#2-1-1")));
    assert_eq!(f[5].node, Some(format!("{d}#1")));
    assert_eq!(f[7].node, None);
    let f = parse_ref_articles(
        "시험법 제2조, 같은 법 제3조, 시험법 시행령 제1조",
        &laws,
        &nodes,
    );
    assert!(f.iter().all(|f| f.resolved));
    assert!(parse_ref_articles("  ", &laws, &nodes).is_empty());
}
#[test]
fn case_real_reference_patterns() {
    let a = "KR:act:000001:20260101";
    let laws = [LawName {
        id: a.into(),
        name: "시험에 관한 법률".into(),
        aliases: vec!["시험법".into()],
    }];
    let nodes = [
        "2-1-1", "3-1-8", "2-2", "3-1-9", "2", "3-1-6", "3", "2-1", "3-1-1",
    ]
    .iter()
    .map(|n| format!("{a}#{n}"))
    .collect();
    let f = parse_ref_articles(
        "[1] 시험에 관한 법률 제2조 제1항 제1호, 제3조 제1항 제8호 / [2] 시험에 관한 법률 제2조 제2항, 제3조 제1항 제9호 / [3] 시험에 관한 법률 제2조 제1항 제1호, 제2항, 제3조 제1항 제8호, 제9호",
        &laws,
        &nodes,
    );
    assert_eq!(f.len(), 8);
    assert!(
        f.iter()
            .all(|f| f.resolved && !f.historical && !f.raw.starts_with('['))
    );
    let f = parse_ref_articles(
        "시험에 관한 법률 제2조, 구 시험에 관한 법률(2013. 5. 28. 법률 제11845호로 개정되기 전의 것) 제3조 제1항 제6호, 제2조, 시험에 관한 법률 제3조",
        &laws,
        &nodes,
    );
    assert_eq!(
        f.iter()
            .map(|f| (f.resolved, f.historical))
            .collect::<Vec<_>>(),
        [(true, false), (false, true), (false, true), (true, false)]
    );
    assert!(f[1..3].iter().all(|f| f.node.is_none()));
    let f = parse_ref_articles(
        "헌법 제12조 제1항, 형법 제1조 제1항, 시험에 관한 법률 제2조, 제2조 제1항, 제3조 제1항 제1호",
        &laws,
        &nodes,
    );
    assert_eq!(
        f.iter().map(|f| f.resolved).collect::<Vec<_>>(),
        [false, false, true, true, true]
    );
}
#[test]
fn case_zero_resolved_is_data_error() {
    let root = fixture();
    let path = root.join("site/data/cases/123.json");
    let mut value = json_file(&path);
    value["ref_articles_text"] =
        json!("구 시험에 관한 법률(2013. 5. 28. 개정되기 전의 것) 제2조, 제3조");
    fs::write(path, value.to_string()).unwrap();
    let output = command("build", &root, &root.join("out"));
    assert!(String::from_utf8_lossy(&output.stderr).contains("그래프에 이은 판례 참조조문이 없음"));
    assert_code(output, 1);
}
#[test]
fn reference_requires_full_exact_place() {
    let a = "KR:act:000001:20260101";
    let laws = [LawName {
        id: a.into(),
        name: "시험법".into(),
        aliases: vec![],
    }];
    let mut nodes = ["2", "2-2", "2-2-1"]
        .into_iter()
        .map(|n| format!("{a}#{n}"))
        .collect::<std::collections::BTreeSet<_>>();
    let f = parse_ref_articles(
        "시험법 제2조제2항제1호가목, 제2조제2항제1호 다른 글",
        &laws,
        &nodes,
    );
    assert!(!f[0].resolved);
    assert_eq!(f[0].node.as_deref(), Some(format!("{a}#2-2-1-1").as_str()));
    assert!(!f[1].resolved);
    nodes.insert(format!("{a}#2-2-1-1"));
    assert!(parse_ref_articles("시험법 제2조제2항제1호가목", &laws, &nodes)[0].resolved);
}
#[test]
fn missing_case_directory_is_data_error() {
    let root = fixture();
    let path = root.join("tools/sitegen/config/sitegen.json");
    let mut c = json_file(&path);
    c["cases_dir"] = json!("missing-cases");
    fs::write(path, c.to_string()).unwrap();
    let o = command("build", &root, &root.join("out"));
    assert!(String::from_utf8_lossy(&o.stderr).contains("판례 폴더 없음"));
    assert_code(o, 1);
}
#[test]
fn unsafe_source_urls_are_text_and_warn() {
    let root = fixture();
    let path = root.join("data/graph/000001/123_20260101/meta.json");
    let mut m = json_file(&path);
    m["law"]["source_url"] = json!("javascript:alert(1)");
    fs::write(path, m.to_string()).unwrap();
    let path = root.join("site/data/cases/123.json");
    let mut c = json_file(&path);
    c["source_url"] = json!("https://law.go.kr@evil.example/");
    fs::write(path, c.to_string()).unwrap();
    let out = build(&root);
    for path in ["law/000001.html", "a/000001/2.html", "case/123.html"] {
        let html = read(&out.join(path));
        assert!(!html.contains("href=\"javascript:"));
        assert!(!html.contains("href=\"https://law.go.kr@"));
    }
    let manifest = json_file(&out.join("data/build.json"));
    assert_eq!(
        manifest["warnings"]
            .as_array()
            .unwrap()
            .iter()
            .filter(|w| w.as_str().unwrap().contains("허용되지 않은 출처 주소"))
            .count(),
        2
    );
    for bad in [
        "http://law.go.kr",
        "https://law.go.kr.evil.example/",
        "https://law.go.kr\\@evil.example",
        "https://www.law.go.kr:bad",
        "https:///law.go.kr",
    ] {
        assert!(!sitegen::html::official_source(bad), "{bad}");
    }
    assert!(sitegen::html::official_source(
        "https://www.law.go.kr/LSW/precInfoP.do?precSeq=1"
    ));
}
#[test]
fn mixed_map_kind_counts_match_law_table() {
    let root = fixture();
    let path = root.join("data/graph/000001/123_20260101/edges.jsonl");
    let text = read(&path);
    let delegation = text
        .lines()
        .find(|line| line.contains("\"delegation\""))
        .unwrap();
    let reference = delegation.replace("\"delegation\"", "\"reference\"");
    fs::write(path, format!("{text}\n{reference}\n{reference}\n")).unwrap();
    let out = build(&root);
    let map = json_file(&out.join("data/map.json"));
    let pair = map["links"]
        .as_array()
        .unwrap()
        .iter()
        .filter(|l| l[0] == 0 && l[1] == 1 && l[2] == 4)
        .map(|l| (l[3].as_u64().unwrap(), l[4].as_u64().unwrap()))
        .collect::<BTreeMap<_, _>>();
    assert_eq!(pair, BTreeMap::from([(1, 2), (2, 1)]));
    let html = read(&out.join("law/000001.html"));
    assert!(html.contains("000002.html"));
    let row = html
        .split("<tr>")
        .find(|r| r.contains("000002.html") && r.contains("나감"))
        .unwrap();
    assert!(
        row.contains("<td class=\"num\">2</td><td class=\"num\">1</td>"),
        "{row}"
    );
}
#[test]
fn graph_invalid_nodes_and_overflow_are_data_errors() {
    let a = "KR:act:000001:20260101";
    for (kind, expected) in [
        ("duplicate", "노드 ID 중복"),
        ("parent", "부모 없음"),
        ("law", "소속 법령 불일치"),
        ("ancestor", "조상 조 없음"),
        ("overflow", "글자 수 넘침"),
    ] {
        let root = fixture();
        let path = root.join("data/graph/000001/123_20260101/nodes.jsonl");
        let mut nodes = read(&path)
            .lines()
            .map(|l| serde_json::from_str::<Value>(l).unwrap())
            .collect::<Vec<_>>();
        let idx = nodes
            .iter()
            .position(|n| n["id"] == format!("{a}#2-2"))
            .unwrap();
        let article = nodes
            .iter()
            .position(|n| n["id"] == format!("{a}#2"))
            .unwrap();
        match kind {
            "duplicate" => nodes.push(nodes[idx].clone()),
            "parent" => nodes[idx]["parent"] = json!(format!("{a}#999")),
            "law" => nodes[idx]["id"] = json!("KR:act:999999:20260101#2-2"),
            "ancestor" => nodes[idx]["parent"] = json!(a),
            "overflow" => nodes[article]["chars"] = json!(usize::MAX),
            _ => unreachable!(),
        }
        fs::write(
            path,
            nodes
                .iter()
                .map(Value::to_string)
                .collect::<Vec<_>>()
                .join("\n"),
        )
        .unwrap();
        let o = command("build", &root, &root.join("out"));
        let stderr = String::from_utf8_lossy(&o.stderr);
        assert!(
            stderr.contains(expected) && stderr.contains("#2"),
            "{kind}: {stderr}"
        );
        assert_code(o, 1);
    }
}
#[test]
fn outside_config_and_inputs_are_usage_errors() {
    let root = fixture();
    let other = fixture();
    let outside = other.join("tools/sitegen/config/sitegen.json");
    let o = Command::new(env!("CARGO_BIN_EXE_sitegen"))
        .args(["build", "--root"])
        .arg(&root)
        .arg("--config")
        .arg(&outside)
        .output()
        .unwrap();
    assert_code(o, 2);
    let path = root.join("tools/sitegen/config/sitegen.json");
    let mut c = json_file(&path);
    c["progress_csv"] = json!(other.join("data/progress.csv"));
    fs::write(&path, c.to_string()).unwrap();
    assert_code(command("build", &root, &root.join("out")), 2);
    c["progress_csv"] = json!("data/../data/progress.csv");
    fs::write(path, c.to_string()).unwrap();
    let out = build(&root);
    let manifest = json_file(&out.join("data/build.json"));
    assert!(manifest["inputs"].as_array().unwrap().iter().all(|v| {
        let p = v["path"].as_str().unwrap();
        !p.contains(':') && !p.starts_with('/') && !p.contains("..")
    }));
    assert!(
        manifest["inputs"]
            .as_array()
            .unwrap()
            .iter()
            .any(|v| v["path"] == "data/progress.csv")
    );
}
#[test]
fn missing_assumption_name_is_data_error() {
    let root = fixture();
    let path = root.join("slice/lean/sources/Example.sources.json");
    let mut source = json_file(&path);
    source["assumptions"][0]["lean_name"] = json!("Mini.absent");
    fs::write(path, source.to_string()).unwrap();
    let o = command("build", &root, &root.join("out"));
    assert!(String::from_utf8_lossy(&o.stderr).contains("Mini.absent"));
    assert_code(o, 1);
}
#[test]
fn empty_or_invalid_base_host_is_usage_error() {
    for url in [
        "https://",
        "http:///path",
        "https://user@host",
        "https://host:bad",
        "https://host\\evil",
    ] {
        assert_code(cli(&["build", "--root", ".", "--base-url", url]), 2);
    }
}
#[test]
fn lean_comments_and_inline_examples() {
    let p = lean::parse(
        "namespace Mini\n-- first\ndef f := true\nexample : f = true := by decide -- trailing\n-- nodes: second\ndef g := false\nexample : g = false := by decide\n-- nodes: value\ndef h := 3\nexample : h = 3 := by decide\nend Mini",
    );
    assert_eq!(p.skipped_examples, 0);
    assert!(p.declarations["f"].code.starts_with("-- first\n"));
    assert!(!p.declarations["f"].code.contains("second"));
    assert!(p.declarations["g"].code.starts_with("-- nodes: second\n"));
    assert!(p.declarations["h"].code.starts_with("-- nodes: value\n"));
    assert_eq!(p.declarations["f"].examples[0].code, "f = true");
    assert_eq!(p.declarations["g"].examples[0].kind, ExampleKind::Negative);
}
#[test]
fn route_bus_and_horizontal() {
    assert_eq!(route::path((0, 71), (320, 71), 5), "M 236 67 H 328");
    let bus = route::path((0, 71), (640, 71), 15);
    assert!(bus.contains("Q 287 39"));
    assert!(bus.contains("Q 607 39"));
    let reverse = route::path((640, 101), (0, 71), 15);
    assert!(reverse.contains("Q 607 39"));
    assert!(reverse.contains("Q 287 39"));
    let parallel = route::path((0, 71), (640, 71), 20);
    assert!(parallel.contains("Q 292 44"));
    assert!(parallel.contains("Q 612 44"));
    assert!(route::path((0, 71), (0, 101), 20).contains("Q 266"));
    assert!(route::path((0, 71), (320, 101), 0).contains("Q 272"));
}
#[test]
fn lean_declarations_examples_and_missing() {
    let p = lean::parse(
        "namespace A\nstructure Facts where\n  ready : Bool\ndef ok (x : Facts) := x.ready\nexample : ok x = true := by decide\nexample : ok y = false := by decide\nexample : ok z = 2 := by decide\nexample : by True := by trivial\nend A",
    );
    let (_, d) = lean::lookup(&p.declarations, "ok").unwrap();
    assert_eq!(
        d.examples
            .iter()
            .map(|x| x.kind.clone())
            .collect::<Vec<_>>(),
        [
            ExampleKind::Positive,
            ExampleKind::Negative,
            ExampleKind::Value
        ]
    );
    assert_eq!(p.skipped_examples, 1);
    assert_eq!(
        lean::lookup(&p.declarations, "Facts.ready").unwrap().0,
        "Facts"
    );
    assert!(lean::lookup(&p.declarations, "unknown").is_none());
    let root = fixture();
    let path = root.join("slice/lean/sources/Example.sources.json");
    let mut source = json_file(&path);
    source["slots"][0]["lean"][0] = json!("Mini.absent");
    fs::write(path, source.to_string()).unwrap();
    let output = command("build", &root, &root.join("out"));
    assert!(String::from_utf8_lossy(&output.stderr).contains("Mini.absent"));
    assert_code(output, 1);
}
#[test]
fn case_unknown_and_fault_sample() {
    let root = fixture();
    let path = root.join("site/data/cases/123.json");
    let mut value = json_file(&path);
    value["summary"] = json!("금지");
    fs::write(path, value.to_string()).unwrap();
    assert_code(command("build", &root, &root.join("out")), 1);
    let root = fixture();
    let path = root.join("tools/sitegen/config/sitegen.json");
    let mut config = json_file(&path);
    config["breadth_faults"] = json!("faults.jsonl");
    fs::write(path, config.to_string()).unwrap();
    fs::write(root.join("faults.jsonl"), "{\"sample\":true}\n").unwrap();
    let o = command("build", &root, &root.join("out"));
    assert!(String::from_utf8_lossy(&o.stderr).contains("sample: true"));
    assert_code(o, 1);
}

fn configure_breadth(root: &Path, summary: &Value) {
    let path = root.join("tools/sitegen/config/sitegen.json");
    let mut config = json_file(&path);
    config["breadth_summary"] = json!("results/summary.json");
    config["breadth_faults"] = json!("results/faults.jsonl");
    fs::write(path, config.to_string()).unwrap();
    fs::create_dir_all(root.join("results")).unwrap();
    fs::write(root.join("results/summary.json"), summary.to_string()).unwrap();
}

fn breadth_fault(id: &str) -> Value {
    json!({
        "id": id,
        "family": "reference",
        "kind": "danglingRef",
        "method": "machine",
        "law_id": "000001",
        "law_name": "시험법",
        "law_kind": "법률",
        "site": "KR:act:000001:20260101#2-1",
        "site_label": "제2조제1항",
        "target": "KR:act:000001:20260101#99",
        "target_label": "제99조",
        "evidence": "참조 대조",
        "words": "제99조에 따른다",
        "source_url": "https://www.law.go.kr/법령/시험법"
    })
}

fn write_faults(root: &Path, rows: &[Value]) {
    fs::write(
        root.join("results/faults.jsonl"),
        rows.iter()
            .map(Value::to_string)
            .collect::<Vec<_>>()
            .join("\n"),
    )
    .unwrap();
}

#[test]
fn breadth_summary_and_faults_ingestion() {
    let root = fixture();
    let central = build(&root);
    assert!(!central.join("breadth.html").exists());
    for name in ["index.html", "llms.txt"] {
        assert!(!read(&central.join(name)).contains("breadth.html"));
    }
    let central_counts = json_file(&central.join("data/build.json"))["counts"].clone();
    assert!(central_counts.get("breadth").is_none());
    let mut summary = json!({
        "sample": false,
        "laws": 1234, "articles": 4567, "places": 8910,
        "refs_total": 12, "refs_ok": 9, "refs_fault": 2, "refs_unresolved": 1,
        "faults": 2, "as_of": "2026-12-13", "fetched_on": "2026-12-14",
        "by_method": {"proof": 1, "machine": 1},
        "by_family": {"reference": {"total": 2, "proof": 1, "machine": 1}},
        "by_kind": {
            "danglingRef": {"family": "reference", "total": 1, "proof": 0, "machine": 1},
            "delegationGap": {"family": "reference", "total": 1, "proof": 1, "machine": 0}
        },
        "by_tier": {"act": {"laws": 1234, "faults": 2}},
        "top_laws": [
            {"law_id": "000001", "law_name": "시험법", "law_kind": "법률", "count": 1},
            {"law_id": "999999", "law_name": "외부 시험법", "count": 1}
        ]
    });
    configure_breadth(&root, &summary);
    let mut rows = [breadth_fault("a"), breadth_fault("b")];
    rows[0]["sample"] = json!(false);
    rows[1]["law_id"] = json!("999999");
    rows[1]["law_name"] = json!("외부 시험법");
    rows[1]["kind"] = json!("delegationGap");
    rows[1]["method"] = json!("proof");
    rows[1]["source_url"] = json!("https://law.go.kr@evil.example/");
    write_faults(&root, &rows);
    let path = root.join("tools/sitegen/config/sitegen.json");
    let mut config = json_file(&path);
    config["breadth_summary"] = Value::Null;
    fs::write(&path, config.to_string()).unwrap();
    let faults_only = root.join("faults-only");
    assert_code(command("build", &root, &faults_only), 0);
    assert!(!faults_only.join("breadth.html").exists());
    for name in ["index.html", "llms.txt"] {
        assert_eq!(read(&central.join(name)), read(&faults_only.join(name)));
    }
    assert_eq!(
        central_counts,
        json_file(&faults_only.join("data/build.json"))["counts"]
    );
    config["breadth_summary"] = json!("results/summary.json");
    config["breadth_faults"] = Value::Null;
    fs::write(&path, config.to_string()).unwrap();
    let summary_only = root.join("summary-only");
    assert_code(command("build", &root, &summary_only), 0);
    assert!(!read(&summary_only.join("breadth.html")).contains("검토 대기 후보 미리보기"));
    assert_eq!(
        json_file(&summary_only.join("data/build.json"))["counts"]["breadth"]["fault_rows"],
        0
    );
    config["breadth_faults"] = json!("results/faults.jsonl");
    fs::write(path, config.to_string()).unwrap();
    let out = build(&root);
    let page = read(&out.join("breadth.html"));
    assert!(page.contains("<h1>넓이 층 검토 대기 후보</h1>"));
    assert!(page.contains("증명 층 후보 (커널·표본 검증)"));
    assert!(page.contains("href=\"breadth.html\" aria-current=\"page\">넓이 층</a>"));
    assert!(page.contains("<dt>법령 수</dt><dd>1,234</dd>"));
    assert!(page.contains("<dt>미해결</dt><dd>1</dd>"));
    assert!(page.contains("끊긴 참조 후보"));
    assert!(page.contains("위임 공백 후보"));
    assert!(page.contains("<a href=\"law/000001.html\">시험법</a>"));
    assert!(!page.contains("law/999999.html"));
    assert!(page.contains("href=\"https://www.law.go.kr/법령/시험법\""));
    assert!(page.contains("https://law.go.kr@evil.example/"));
    assert!(!page.contains("href=\"https://law.go.kr@evil.example/"));
    let index = read(&out.join("index.html"));
    let (_, nav) = index.split_once("<nav class=\"site-nav\"").unwrap();
    assert!(
        nav.split_once("</nav>")
            .unwrap()
            .0
            .contains("href=\"breadth.html\"")
    );
    assert!(index.contains("<section class=\"breadth-callout\">"));
    assert!(index.contains("법령 수 1,234 · 조 수 4,567 · 검토 대기 후보 수 2"));
    assert!(read(&out.join("llms.txt")).contains("- [넓이 층 검토 대기 후보](breadth.html)"));
    let manifest = json_file(&out.join("data/build.json"));
    assert_eq!(
        manifest["counts"]["breadth"],
        json!({"laws":1234,"articles":4567,"places":8910,"faults":2,"fault_rows":2})
    );
    assert!(manifest["warnings"].as_array().unwrap().iter().any(|w| {
        w.as_str()
            .unwrap()
            .contains("허용되지 않은 출처 주소: 넓이 층 b")
    }));
    for (path, bytes) in all_bytes(&out) {
        if path.ends_with(".html") || path == "llms.txt" {
            let text = String::from_utf8(bytes).unwrap();
            for forbidden in ["위반이다", "불법이다", "유리하다", "불리하다"] {
                assert!(!text.contains(forbidden), "{path}: {forbidden}");
            }
        }
    }
    let first = all_bytes(&out);
    assert_code(command("build", &root, &out), 0);
    assert_eq!(first, all_bytes(&out));
    assert_code(command("check", &root, &out), 0);

    fs::write(
        root.join("results/faults.jsonl"),
        serde_json::to_string_pretty(&rows).unwrap(),
    )
    .unwrap();
    assert_code(command("build", &root, &out), 0);
    assert_eq!(page, read(&out.join("breadth.html")));
    assert_code(command("check", &root, &out), 0);

    summary["faults"] = json!(3);
    configure_breadth(&root, &summary);
    assert_code(command("build", &root, &out), 0);
    let manifest = json_file(&out.join("data/build.json"));
    assert!(
        manifest["warnings"]
            .as_array()
            .unwrap()
            .contains(&json!("넓이 층 건수 불일치: summary 3건, faults 2건"))
    );
    rows[1]["metadata"] = json!({"sample": true});
    fs::write(
        root.join("results/faults.jsonl"),
        serde_json::to_string(&rows).unwrap(),
    )
    .unwrap();
    let failed = command("build", &root, &out);
    assert!(String::from_utf8_lossy(&failed.stderr).contains("sample: true"));
    assert_code(failed, 1);
    rows[1].as_object_mut().unwrap().remove("metadata");
    write_faults(&root, &rows);
    summary["sample"] = json!(true);
    configure_breadth(&root, &summary);
    let failed = command("build", &root, &out);
    assert!(String::from_utf8_lossy(&failed.stderr).contains("sample: true"));
    assert_code(failed, 1);
    summary["sample"] = json!(false);
    summary["metadata"] = json!([{"sample": true}]);
    configure_breadth(&root, &summary);
    let failed = command("build", &root, &out);
    assert!(String::from_utf8_lossy(&failed.stderr).contains("sample: true"));
    assert_code(failed, 1);
}

#[test]
fn route_central_to_ordinance_multi_hop() {
    let root = fixture();
    let config = root.join("tools/sitegen/config");
    let path = config.join("jurisdiction.kr.json");
    let mut jurisdiction = json_file(&path);
    let col = jurisdiction["columns"]
        .as_array_mut()
        .unwrap()
        .iter_mut()
        .find(|col| col["key"] == "ordinance")
        .unwrap();
    col["tiers"] = json!(["ordinance", "ordin"]);
    col["group_by"] = json!("municipality");
    fs::write(path, jurisdiction.to_string()).unwrap();
    let act = "KR:act:000001:20260101#2-1";
    let decree = "KR:decree:000002:20260101#1";
    let ord = "KR:ordin:3040000:2145180:20260227";
    let article = format!("{ord}#1");
    let dir = root.join("data/graph/2145180/123_20260227");
    fs::create_dir_all(&dir).unwrap();
    fs::write(
        dir.join("meta.json"),
        json!({"law":{"id":ord,"law_id":"2145180","name":"견본 조례","kind_name":"조례","mst":"123","effective":"20260227","tier":"ordin","issuer":"서울특별시 광진구","source_url":"https://www.law.go.kr"}}).to_string(),
    )
    .unwrap();
    let nodes = [
        json!({"id":ord,"kind":"law","parent":null,"label":"견본 조례","text":"","chars":0,"deleted":false}),
        json!({"id":article,"kind":"article","parent":ord,"label":"제1조","text":"","chars":0,"deleted":false}),
    ];
    fs::write(
        dir.join("nodes.jsonl"),
        nodes
            .iter()
            .map(Value::to_string)
            .collect::<Vec<_>>()
            .join("\n"),
    )
    .unwrap();
    fs::write(
        dir.join("edges.jsonl"),
        json!({"from":article,"to":act,"kind":"ordinance_basis","evidence":"근거 조문","resolved":true}).to_string(),
    )
    .unwrap();
    let path = root.join("data/graph/000002/123_20260101/edges.jsonl");
    let mut edges = read(&path);
    edges.push('\n');
    edges.push_str(
        &json!({"from":decree,"to":article,"kind":"ordinance_delegation","evidence":"조례 위임","resolved":true}).to_string(),
    );
    fs::write(path, edges).unwrap();
    let out = build(&root);
    let page = read(&out.join("a/000001/2.html"));
    let (_, svg) = page.split_once("<svg class=\"route-svg\"").unwrap();
    let (svg, _) = svg.split_once("</svg>").unwrap();
    for column in ["법률", "대통령령", "자치법규"] {
        assert!(svg.contains(&format!(">{column}</text>")), "{column}");
    }
    for path in ["a/000001/2.html", "a/000002/1.html", "a/2145180/1.html"] {
        assert!(svg.contains(&format!("href=\"../../{path}\"")));
        assert!(out.join(path).is_file());
    }
    assert_eq!(svg.matches("st--origin").count(), 1);
    assert!(svg.matches("ln--deleg").count() >= 2);
    assert!(svg.contains("ln--ref"));
    let (_, down) = page
        .split_once("<section class=\"route-group\"><h3>아래로 위임")
        .unwrap();
    let (down, _) = down.split_once("</section>").unwrap();
    assert!(down.contains("href=\"../../a/2145180/1.html\">견본 조례 제1조</a>"));
    assert!(down.contains("조례 위임 · 출발 자리 <a href=\"../../a/000002/1.html\">"));
    let (_, incoming) = page
        .split_once("<section class=\"route-group\"><h3>이 조를 가리키는 곳")
        .unwrap();
    assert!(
        incoming
            .split_once("</section>")
            .unwrap()
            .0
            .contains("근거 조문")
    );
    let ordinance = read(&out.join("a/2145180/1.html"));
    assert!(ordinance.contains("<p class=\"art-meta\"><span class=\"meta-i\">견본 조례</span><span class=\"meta-i\">서울특별시 광진구</span>"));
    assert!(read(&out.join("find.html")).contains("<option value=\"서울특별시 광진구\"></option>"));
    assert_code(command("check", &root, &out), 0);
}

#[test]
fn property_breadth_preview_determinism_and_escaping() {
    let root = fixture();
    let summary = json!({
        "laws": 4, "articles": 120, "places": 240,
        "refs_total": 200, "refs_ok": 120, "faults": 80
    });
    configure_breadth(&root, &summary);
    let mut seed = 0x4c41_5741_544c_4153;
    let mut rows = (0..80)
        .map(|i| {
            let mut row = breadth_fault(&format!("fault-{i:03}"));
            let (family, kind) = [
                ("reference", "danglingRef"),
                ("reference", "wrongLevel"),
                ("numbering", "designationGap"),
                ("wording", "figureSlip"),
            ][((next_u64(&mut seed) >> 32) % 4) as usize];
            row["family"] = json!(family);
            row["kind"] = json!(kind);
            row["law_id"] = json!(format!("{:06}", (next_u64(&mut seed) >> 32) % 4 + 1));
            row["site"] = json!(format!("site-{:02}", (next_u64(&mut seed) >> 32) % 12));
            row["words"] = json!(format!("row-{i:03} <script>&\""));
            row["target_label"] = json!("<script>&\"");
            row
        })
        .collect::<Vec<_>>();
    rows.sort_by_cached_key(|r| {
        ["family", "kind", "law_id", "site", "id"].map(|key| r[key].as_str().unwrap().to_owned())
    });
    write_faults(&root, &rows);
    let out = build(&root);
    let expected = read(&out.join("breadth.html"));
    let mut last = 0;
    for (i, row) in rows.iter().enumerate() {
        let escaped = sitegen::html::esc(row["words"].as_str().unwrap());
        if i < 50 {
            let pos = expected.find(&escaped).unwrap();
            assert!(pos > last);
            last = pos;
        } else {
            assert!(!expected.contains(&escaped));
        }
    }
    assert!(!expected.contains("<script>&\""));
    assert_eq!(expected.matches("&lt;script&gt;&amp;&quot;").count(), 100);
    for _ in 0..4 {
        for i in (1..rows.len()).rev() {
            let j = (next_u64(&mut seed) % (i as u64 + 1)) as usize;
            rows.swap(i, j);
        }
        write_faults(&root, &rows);
        assert_code(command("build", &root, &out), 0);
        assert_eq!(expected, read(&out.join("breadth.html")));
        assert_code(command("check", &root, &out), 0);
    }
}

#[test]
fn exit_codes() {
    let root = temp();
    assert_code(
        command("build", &root.join("missing"), &root.join("out")),
        1,
    );
    assert_code(cli(&["build", "--root"]), 2);
    assert_code(cli(&["oops"]), 2);
    let root = fixture();
    let path = root.join("tools/sitegen/config/sitegen.json");
    let mut c = json_file(&path);
    c["graph_roots"] = json!(["no-such-directory"]);
    fs::write(path, c.to_string()).unwrap();
    assert_code(command("build", &root, &root.join("out")), 1);
}
#[test]
fn korean_space_path() {
    let root = fixture_at(&temp().join("한글 폴더 이름"));
    build(&root);
}
#[test]
fn map_order() {
    let root = fixture();
    let out = build(&root);
    let html = read(&out.join("index.html"));
    let values = html
        .split("data-i=\"")
        .skip(1)
        .map(|s| s.split('"').next().unwrap().parse::<usize>().unwrap())
        .collect::<Vec<_>>();
    assert_eq!(values, (0..6).collect::<Vec<_>>());
    let map = json_file(&out.join("data/map.json"));
    assert_eq!(map["laws"][0]["first"], 0);
    assert_eq!(map["laws"][0]["n"], 4);
    assert_eq!(map["laws"][1]["first"], 4);
    let search = json_file(&out.join("data/search.json"));
    assert_eq!(
        search["laws"][0]["articles"],
        json!(["2", "2_2", "3", "10"])
    );
    let mut keys = ["10", "3", "2_2", "2"];
    keys.sort_by_key(|s| number_key(s));
    assert_eq!(keys, ["2", "2_2", "3", "10"]);
}
#[test]
fn route_truncation_and_same_column() {
    let j: sitegen::config::Jurisdiction = serde_json::from_value(json_file(
        &Path::new(env!("CARGO_MANIFEST_DIR"))
            .join("tests/fixtures/mini/tools/sitegen/config/jurisdiction.kr.json"),
    ))
    .unwrap();
    let mut r = Route::default();
    for i in 1..=25 {
        let key = format!("KR:act:000001:20260101#{i}");
        r.stops.insert(
            key.clone(),
            Stop {
                key,
                col: "act".into(),
                name: format!("제{i}조"),
                full_name: format!("제{i}조"),
                href: None,
                start: i == 25,
                stub: false,
            },
        );
    }
    r.lines.insert(Line {
        from: "KR:act:000001:20260101#25".into(),
        to: "KR:act:000001:20260101#24".into(),
        kind: "reference".into(),
    });
    r.lines.insert(Line {
        from: "KR:act:000001:20260101#25".into(),
        to: "KR:act:000001:20260101#23".into(),
        kind: "delegation".into(),
    });
    let svg = route::svg(&r, &j, "");
    assert!(svg.contains("st--more"));
    assert!(svg.contains("외 2곳"));
    assert_eq!(svg.matches("<rect ").count(), 24);
    assert_eq!(svg.matches("st--origin").count(), 1);
    assert!(svg.contains("<title>제25조</title>"));
    assert!(svg.contains("<title>제24조</title>"));
    assert!(svg.contains("<title>제23조</title>"));
    assert!(svg.contains("ln--ref"));
    assert!(svg.contains("ln--deleg"));
}
#[test]
fn check_detects_edit_and_missing() {
    let root = fixture();
    let out = build(&root);
    assert_code(command("check", &root, &out), 0);
    fs::write(out.join("index.html"), "손으로 수정").unwrap();
    assert_code(command("check", &root, &out), 1);
    assert_code(command("build", &root, &out), 0);
    assert_code(command("check", &root, &out), 0);
    assert_code(command("check", &root, &root.join("missing")), 1);
}
#[test]
fn map_omits_same_article_and_unresolved() {
    let root = fixture();
    let out = build(&root);
    let map = json_file(&out.join("data/map.json"));
    let links = map["links"].as_array().unwrap();
    assert_eq!(links.len(), 6);
    assert!(links.iter().all(|l| l[0] != l[2]));
    assert!(links.iter().any(|l| l[3] == 4 && l[2].is_null()));
    assert!(links.iter().any(|l| l[3] == 8 && l[2].is_null()));
    let article = read(&out.join("a/000001/2.html"));
    assert!(article.contains("자료에 없음"));
    assert!(article.contains("없는 조"));
}
#[test]
fn metadata_and_base_url() {
    let root = fixture();
    let out = root.join("out");
    let output = Command::new(env!("CARGO_BIN_EXE_sitegen"))
        .args(["build", "--root"])
        .arg(&root)
        .arg("--out")
        .arg(&out)
        .args(["--base-url", "https://example.org/atlas/"])
        .output()
        .unwrap();
    assert_code(output, 0);
    let html = read(&out.join("index.html"));
    assert!(html.contains("https://example.org/atlas/index.html"));
    assert!(
        read(&out.join("robots.txt")).contains("Sitemap: https://example.org/atlas/sitemap.xml")
    );
    let build = json_file(&out.join("data/build.json"));
    assert_eq!(build["review_crosscheck"]["total"], 1);
    assert_eq!(build["counts"]["cases"], 1);
    assert!(
        build["review_crosscheck"]["differences"]
            .as_object()
            .unwrap()
            .is_empty()
    );
    let outputs = build["outputs"].as_array().unwrap();
    for entry in outputs {
        let path = entry["path"].as_str().unwrap();
        assert_eq!(
            entry["sha256"],
            sitegen::hash(&fs::read(out.join(path)).unwrap())
        );
    }
}
fn next_u64(state: &mut u64) -> u64 {
    *state = state
        .wrapping_mul(6364136223846793005)
        .wrapping_add(1442695040888963407);
    *state
}
#[test]
fn property_ordinance_grouping_and_card_index_invariants() {
    let regions = [
        ("6110000", "서울특별시", "3040000", "서울특별시 광진구"),
        ("6110000", "서울특별시", "3220000", "서울특별시 강남구"),
        ("6260000", "부산광역시", "6260000", "부산광역시"),
        (
            "6530000",
            "강원특별자치도",
            "4181000",
            "강원특별자치도 춘천시",
        ),
        (
            "6540000",
            "전북특별자치도",
            "4641000",
            "전북특별자치도 전주시",
        ),
    ];
    let mut seed = 0x517e_2026_1214u64;
    for trial in 0..8 {
        let root = fixture();
        let config = root.join("tools/sitegen/config");
        let use_csv = trial % 4 != 3;
        let sitegen_path = config.join("sitegen.json");
        let mut c = json_file(&sitegen_path);
        if use_csv {
            c["lg_codes_csv"] = json!("tools/sitegen/config/lg_codes.csv");
            fs::write(
                config.join("lg_codes.csv"),
                "lg_code,level,full_name,name,parent_code,parent_name,status,source_file\n\
                 6110000,광역,서울특별시,본청,6110000,서울특별시,현행,fixture\n\
                 3040000,기초,서울특별시 광진구,광진구,6110000,서울특별시,현행,fixture\n\
                 3220000,기초,서울특별시 강남구,강남구,6110000,서울특별시,현행,fixture\n\
                 6260000,광역,부산광역시,본청,6260000,부산광역시,현행,fixture\n\
                 6530000,광역,강원특별자치도,본청,6530000,강원특별자치도,현행,fixture\n\
                 4181000,기초,강원특별자치도 춘천시,춘천시,6530000,강원특별자치도,현행,fixture\n\
                 6540000,광역,전북특별자치도,본청,6540000,전북특별자치도,현행,fixture\n\
                 4641000,기초,전북특별자치도 전주시,전주시,6540000,전북특별자치도,현행,fixture\n",
            )
            .unwrap();
        }
        fs::write(&sitegen_path, c.to_string()).unwrap();

        let jur_path = config.join("jurisdiction.kr.json");
        let mut j = json_file(&jur_path);
        let ord_col = j["columns"]
            .as_array_mut()
            .unwrap()
            .iter_mut()
            .find(|col| col["key"] == "ordinance")
            .unwrap();
        ord_col["tiers"] = json!(["ordinance", "ordin"]);
        ord_col["kind_names"] = json!(["조례", "규칙"]);
        ord_col["group_by"] = json!("municipality");
        fs::write(&jur_path, j.to_string()).unwrap();

        let act_node = "KR:act:000001:20260101#2-1";
        let edge_path = root.join("data/graph/000001/123_20260101/edges.jsonl");
        let mut act_edges = read(&edge_path);

        let count = 1 + (next_u64(&mut seed) % 6) as usize;
        let mut expected_regions = BTreeMap::<(String, String), usize>::new();
        let mut expected_groups = BTreeMap::<(String, String, String, String), usize>::new();

        for idx in 0..count {
            let pick = (next_u64(&mut seed) as usize) % (regions.len() + 1);
            let key = format!("9{:06}", trial * 10 + idx);
            let tier = if next_u64(&mut seed).is_multiple_of(2) {
                "ordin"
            } else {
                "ordinance"
            };
            let kind = if next_u64(&mut seed).is_multiple_of(2) {
                "조례"
            } else {
                "규칙"
            };
            let (doc_id, lg_field, issuer_field, oracle) = if pick < regions.len() {
                let (rc, rn, lg, muni) = regions[pick];
                let via_issuer_only = next_u64(&mut seed).is_multiple_of(3);
                let id = format!("KR:ordin:{lg}:{key}:20260301");
                if use_csv {
                    (
                        id,
                        if via_issuer_only { None } else { Some(lg) },
                        if via_issuer_only { Some(muni) } else { None },
                        (rc.to_owned(), rn.to_owned(), lg.to_owned(), muni.to_owned()),
                    )
                } else {
                    (
                        id,
                        None,
                        Some(muni),
                        (
                            "0000000".to_owned(),
                            "지역 미분류".to_owned(),
                            lg.to_owned(),
                            muni.to_owned(),
                        ),
                    )
                }
            } else {
                (
                    format!("KR:ordin:0000000:{key}:20260301"),
                    None,
                    None,
                    (
                        "0000000".to_owned(),
                        "지역 미분류".to_owned(),
                        "0000000".to_owned(),
                        "지자체 미분류".to_owned(),
                    ),
                )
            };
            *expected_regions
                .entry((oracle.0.clone(), oracle.1.clone()))
                .or_default() += 1;
            *expected_groups.entry(oracle).or_default() += 1;

            let dir = root.join(format!("data/graph/{key}/100_20260301"));
            fs::create_dir_all(&dir).unwrap();
            let name = format!("시드{trial}_{idx} {kind}");
            fs::write(
                dir.join("meta.json"),
                json!({"law":{"id":doc_id,"law_id":key,"name":name,"kind_name":kind,"mst":"100","effective":"20260301","tier":tier,"source_url":"https://www.law.go.kr","lg_code":lg_field,"issuer":issuer_field}}).to_string(),
            )
            .unwrap();
            let art = format!("{doc_id}#1");
            fs::write(
                dir.join("nodes.jsonl"),
                format!(
                    "{}\n{}",
                    json!({"id":doc_id,"kind":"law","parent":null,"label":name,"text":"","chars":0,"deleted":false}),
                    json!({"id":art,"kind":"article","parent":doc_id,"label":"제1조","text":"조례 본문","chars":5,"deleted":false})
                ),
            )
            .unwrap();
            fs::write(
                dir.join("edges.jsonl"),
                json!({"from":art,"to":act_node,"kind":"ordinance_basis","evidence":"근거","resolved":true}).to_string(),
            )
            .unwrap();
            act_edges.push('\n');
            act_edges.push_str(
                &json!({"from":act_node,"to":art,"kind":"ordinance_delegation","evidence":"위임","resolved":true}).to_string(),
            );
        }
        fs::write(&edge_path, act_edges).unwrap();

        let out = build(&root);
        let html = read(&out.join("index.html"));
        let map = json_file(&out.join("data/map.json"));

        // Oracle 1: tick indices strictly monotonic 0..N
        let tick_ids = html
            .split("data-i=\"")
            .skip(1)
            .map(|s| s.split('"').next().unwrap().parse::<usize>().unwrap())
            .collect::<Vec<_>>();
        assert_eq!(
            tick_ids,
            (0..tick_ids.len()).collect::<Vec<_>>(),
            "trial={trial}"
        );

        // Oracle 2: data-law indices strictly monotonic 0..M matching map.json laws
        let card_ids = html
            .split("data-law=\"")
            .skip(1)
            .map(|s| s.split('"').next().unwrap().parse::<usize>().unwrap())
            .collect::<Vec<_>>();
        let map_laws = map["laws"].as_array().unwrap();
        assert_eq!(
            card_ids,
            (0..map_laws.len()).collect::<Vec<_>>(),
            "trial={trial}"
        );

        // Oracle 3: region options and municipality details match oracle counts & sorted order
        assert!(html.contains(&format!(
            "<option value=\"\">전체 지역 ({count}건)</option>"
        )));
        for ((rc, rn), n) in &expected_regions {
            assert!(
                html.contains(&format!("<option value=\"{rc}\">{rn} ({n}건)</option>")),
                "trial={trial} missing region {rc}/{rn}"
            );
        }
        let mut last_pos = 0usize;
        for ((rc, _, lg, muni), n) in &expected_groups {
            let needle = format!(
                "<details class=\"muni-group\" data-region=\"{rc}\" data-lg=\"{lg}\"><summary class=\"muni-sum\"><span class=\"muni-name\">{muni}</span><span class=\"badge\">자치법규 {n}건</span></summary>"
            );
            let pos = html
                .find(&needle)
                .unwrap_or_else(|| panic!("trial={trial} missing group {needle}"));
            assert!(pos >= last_pos, "trial={trial} out-of-order group {lg}");
            last_pos = pos;
        }

        // Oracle 4: deterministic double build + sitegen check exit 0 + zero footer hashes
        let snap = all_bytes(&out);
        assert_code(command("build", &root, &out), 0);
        assert_eq!(snap, all_bytes(&out), "trial={trial} non-deterministic");
        assert_code(command("check", &root, &out), 0);
        for (p, bytes) in &snap {
            if p.ends_with(".html") {
                let s = String::from_utf8_lossy(bytes);
                let footer = s.split("<footer class=\"site-footer\">").nth(1).unwrap();
                assert!(!footer.contains("· 입력 "), "trial={trial} {p}");
            }
        }
    }
}
#[test]
fn property_html_escaping_and_footer_decoupling() {
    let payloads = [
        "<script>alert(1)</script>",
        "\"'><img src=x onerror=1>&amp;",
        "조례 & 규칙 <\"테스트\">",
        "줄바꿈\u{2028}분리\u{2029}문자",
    ];
    for (i, payload) in payloads.iter().enumerate() {
        let root = fixture();
        let config = root.join("tools/sitegen/config");
        let jur_path = config.join("jurisdiction.kr.json");
        let mut j = json_file(&jur_path);
        let ord_col = j["columns"]
            .as_array_mut()
            .unwrap()
            .iter_mut()
            .find(|col| col["key"] == "ordinance")
            .unwrap();
        ord_col["tiers"] = json!(["ordinance", "ordin"]);
        ord_col["kind_names"] = json!(["조례", "규칙"]);
        ord_col["group_by"] = json!("municipality");
        fs::write(&jur_path, j.to_string()).unwrap();

        let dir = root.join("data/graph/888888/100_20260301");
        fs::create_dir_all(&dir).unwrap();
        let doc_id = "KR:ordin:0000000:888888:20260301";
        let name = format!("시험조례 {payload}");
        let issuer = format!("지자체 {payload}");
        fs::write(
            dir.join("meta.json"),
            json!({"law":{"id":doc_id,"law_id":"888888","name":name,"kind_name":"조례","mst":"100","effective":"20260301","tier":"ordin","source_url":"https://www.law.go.kr","issuer":issuer}}).to_string(),
        )
        .unwrap();
        let art = format!("{doc_id}#1");
        fs::write(
            dir.join("nodes.jsonl"),
            format!(
                "{}\n{}",
                json!({"id":doc_id,"kind":"law","parent":null,"label":name,"text":"","chars":0,"deleted":false}),
                json!({"id":art,"kind":"article","parent":doc_id,"label":"제1조","title":payload,"text":payload,"chars":payload.chars().count(),"deleted":false})
            ),
        )
        .unwrap();
        fs::write(dir.join("edges.jsonl"), "").unwrap();

        let out = build(&root);
        for rel in ["index.html", "law/888888.html", "a/888888/1.html"] {
            let html = read(&out.join(rel));
            assert!(
                !html.contains("<script>alert(1)</script>"),
                "case={i} {rel}"
            );
            assert!(!html.contains("<img src=x"), "case={i} {rel}");
            if let Some((_, script_tail)) = html.split_once("<script type=\"application/ld+json\">")
            {
                let (jsonld, _) = script_tail.split_once("</script>").unwrap();
                assert!(!jsonld.contains('\u{2028}'), "case={i} {rel}");
                assert!(!jsonld.contains('\u{2029}'), "case={i} {rel}");
            }
        }
        assert_code(command("check", &root, &out), 0);
    }
}
#[test]
fn ordinance_results_index_and_summary_ingestion() {
    let root = fixture();
    let cfg_dir = root.join("tools/sitegen/config");
    let jur_path = cfg_dir.join("jurisdiction.kr.json");
    let mut j = json_file(&jur_path);
    let ord_col = j["columns"]
        .as_array_mut()
        .unwrap()
        .iter_mut()
        .find(|col| col["key"] == "ordinance")
        .unwrap();
    ord_col["tiers"] = json!(["ordinance", "ordin"]);
    ord_col["kind_names"] = json!(["조례", "규칙"]);
    ord_col["group_by"] = json!("municipality");
    fs::write(&jur_path, j.to_string()).unwrap();

    fs::write(
        cfg_dir.join("lg_codes.csv"),
        "lg_code,name,full_name,level,parent_code,parent_name\n3000000,종로구,서울특별시 종로구,basic,1100000,서울특별시\n3250000,중구,부산광역시 중구,basic,2600000,부산광역시\n",
    )
    .unwrap();
    let cfg_path = cfg_dir.join("sitegen.json");
    let mut cfg = json_file(&cfg_path);
    cfg["lg_codes_csv"] = json!("tools/sitegen/config/lg_codes.csv");
    cfg["ordinance_summary"] = json!("results/ordinances/summary.json");
    cfg["ordinance_index"] = json!("results/ordinances/ordinances.jsonl");
    cfg["ordinance_faults"] = json!("results/ordinances/faults.jsonl");
    fs::write(&cfg_path, cfg.to_string()).unwrap();

    let ord_dir = root.join("results/ordinances");
    fs::create_dir_all(&ord_dir).unwrap();
    let summary = json!({
        "sample": false,
        "ordinances": 2,
        "regions_covered": 2,
        "articles": 25,
        "places": 80,
        "refs_total": 100,
        "refs_ok": 60,
        "refs_ok_central": 45,
        "refs_ok_internal": 15,
        "refs_unresolved": 38,
        "faults": 2,
        "as_of": "20261213",
        "by_family": {"outdated": 1, "reference": 1},
        "by_kind": {"expired": 1, "refToInactive": 1},
        "by_method": {"machine": 1, "proof": 1}
    });
    fs::write(ord_dir.join("summary.json"), summary.to_string()).unwrap();
    let idx_rows = [
        json!({
            "id": "KR:ordin:3000000:2080095:20251219",
            "lg_code": "3000000",
            "ordin_id": "2080095",
            "ordin_name": "서울특별시 종로구 주차장 조례 <script>alert(1)</script>",
            "ef_yd": "20251219",
            "region": "서울특별시 종로구",
            "articles": 15,
            "places": 50,
            "proved_refs": 30,
            "faults": 1,
            "source_url": "https://www.law.go.kr/LSW/ordinInfoP.do?ordinSeq=2094257"
        }),
        json!({
            "id": "KR:ordin:3250000:2099999:20260101",
            "lg_code": "3250000",
            "ordin_id": "2099999",
            "ordin_name": "부산광역시 중구 주차장 시행규칙",
            "ef_yd": "20260101",
            "region": "부산광역시 중구",
            "articles": 10,
            "places": 30,
            "proved_refs": 15,
            "faults": 1,
            "source_url": "https://law.go.kr@evil.example/ordin"
        }),
    ];
    fs::write(
        ord_dir.join("ordinances.jsonl"),
        idx_rows
            .iter()
            .map(Value::to_string)
            .collect::<Vec<_>>()
            .join("\n"),
    )
    .unwrap();
    let fault_rows = [
        json!({
            "id": "f1",
            "family": "reference",
            "kind": "refToInactive",
            "method": "proof",
            "lg_code": "3000000",
            "ordin_id": "2080095",
            "ordin_name": "서울특별시 종로구 주차장 조례",
            "region": "서울특별시 종로구",
            "site": "KR:ordin:3000000:2080095:20251219#22-3",
            "target": "KR:act:001814:20260828#12-6",
            "target_law_name": "주차장법",
            "evidence": "inactive",
            "words": "법 제12조제6항에 따른 <script>x</script>",
            "source_url": "https://www.law.go.kr/LSW/ordinInfoP.do?ordinSeq=2094257"
        }),
        json!({
            "id": "f2",
            "family": "outdated",
            "kind": "expired",
            "method": "machine",
            "lg_code": "3250000",
            "ordin_id": "2099999",
            "ordin_name": "부산광역시 중구 주차장 시행규칙",
            "region": "부산광역시 중구",
            "site": "KR:ordin:3250000:2099999:20260101#6_2-1-14",
            "target": null,
            "target_law_name": null,
            "evidence": "pastDate",
            "words": "2019년 12월 31일까지 유효함",
            "source_url": "https://www.law.go.kr/LSW/ordinInfoP.do?ordinSeq=2188091"
        }),
    ];
    fs::write(
        ord_dir.join("faults.jsonl"),
        fault_rows
            .iter()
            .map(Value::to_string)
            .collect::<Vec<_>>()
            .join("\n"),
    )
    .unwrap();

    let out = build(&root);
    let index = read(&out.join("index.html"));
    assert!(index.contains("data-col=\"ordinance\" aria-labelledby=\"col-head-ordinance\" data-group-by=\"municipality\""));
    assert!(
        index.contains("<section class=\"col col--grouped col--index\" data-col=\"ordinance\"")
    );
    assert!(index.contains("id=\"region-select-ordinance\""));
    assert!(index.contains("<option value=\"\">전체 지역 (2건)</option>"));
    assert!(index.contains("<option value=\"1100000\">서울특별시 (1건)</option>"));
    assert!(index.contains("<option value=\"2600000\">부산광역시 (1건)</option>"));
    assert!(index.contains("class=\"card card--ordin\""));
    assert!(index.contains("href=\"https://www.law.go.kr/LSW/ordinInfoP.do?ordinSeq=2094257\""));
    assert!(!index.contains("href=\"https://law.go.kr@evil.example/ordin\""));
    assert!(!index.contains("<script>alert(1)</script>"));
    assert!(index.contains("<span class=\"badge badge--tier\">규칙</span>"));
    assert!(index.contains("자치법규 수 2 · 지자체 수 2 · 조 수 25 · 검토 대기 후보 수 2"));

    let breadth = read(&out.join("breadth.html"));
    assert!(breadth.contains("자치법규 검토 대기 후보"));
    assert!(breadth.contains("자치법규 전수 검증"));
    assert!(breadth.contains("<dt>자치법규 수</dt><dd>2</dd>"));
    assert!(breadth.contains("<dt>중앙 법령 확인</dt><dd>45</dd>"));
    assert!(breadth.contains("주차장법 제12조제6항"));
    assert!(breadth.contains("제22조제3항"));
    assert!(breadth.contains("삭제·시행 전 참조 후보"));
    assert!(breadth.contains("기한 경과 후보"));
    assert!(!breadth.contains("<script>x</script>"));

    let manifest = json_file(&out.join("data/build.json"));
    assert_eq!(
        manifest["counts"]["ordinances"],
        json!({"ordinances":2,"regions":2,"articles":25,"places":80,"faults":2,"index_rows":2,"fault_rows":2})
    );
    assert!(manifest["warnings"].as_array().unwrap().iter().any(|w| {
        w.as_str()
            .unwrap()
            .contains("허용되지 않은 출처 주소: 자치법규 KR:ordin:3250000:2099999:20260101")
    }));
    assert!(read(&out.join("llms.txt")).contains("- [넓이 층 검토 대기 후보](breadth.html) · 자치법규 수 2 · 지자체 수 2 · 검토 대기 후보 수 2"));
    let search = json_file(&out.join("data/search.json"));
    let search_ords = search["ordinances"].as_array().unwrap();
    assert_eq!(search_ords.len(), 2);
    assert_eq!(search_ords[0]["municipality"], "서울특별시 종로구");
    assert_eq!(
        search_ords[0]["href"],
        "https://www.law.go.kr/LSW/ordinInfoP.do?ordinSeq=2094257"
    );
    assert_eq!(search_ords[1]["municipality"], "부산광역시 중구");
    assert!(search_ords[1].get("href").is_none());
    let find_html = read(&out.join("find.html"));
    assert!(find_html.contains("부산광역시 중구 주차장 시행규칙"));
    assert!(find_html.contains("서울특별시 종로구"));

    let snap = all_bytes(&out);
    assert_code(command("build", &root, &out), 0);
    assert_eq!(snap, all_bytes(&out));
    assert_code(command("check", &root, &out), 0);
    for (path, bytes) in &snap {
        if path.ends_with(".html") || path == "llms.txt" {
            let text = String::from_utf8_lossy(bytes);
            for forbidden in ["위반이다", "불법이다", "유리하다", "불리하다"] {
                assert!(!text.contains(forbidden), "{path}: {forbidden}");
            }
        }
    }

    for (file, payload) in [
        ("summary.json", "{\"sample\":true}"),
        ("summary.json", "{\"sample\":\"true\"}"),
        ("summary.json", "{\"sample\":1}"),
        ("ordinances.jsonl", "{\"sample\":true}\n"),
        ("faults.jsonl", "{\"sample\":true}\n"),
    ] {
        let orig = read(&ord_dir.join(file));
        fs::write(ord_dir.join(file), payload).unwrap();
        let o = command("build", &root, &root.join("out-sample"));
        assert!(
            String::from_utf8_lossy(&o.stderr).contains("sample: true"),
            "{file}"
        );
        assert_code(o, 1);
        fs::write(ord_dir.join(file), orig).unwrap();
    }
}
#[test]
fn lawslice_import_filter_and_l3_progress_crosscheck() {
    let root = fixture();
    fs::write(root.join("slice/lean/LawSlice.lean"), "import Example\n").unwrap();
    fs::write(
        root.join("slice/lean/Pending.lean"),
        "namespace Pending\ndef draft := true\nexample : draft = true := by decide\nend Pending\n",
    )
    .unwrap();
    fs::write(
        root.join("slice/lean/sources/Pending.sources.json"),
        json!({
            "lean_file": "Pending.lean",
            "namespace": "Pending",
            "slots": [
                {"node": "KR:act:000001:20260101#2-1", "status": "direct", "lean": ["Pending.draft"], "reason": "미승격"}
            ],
            "definitions": [
                {"lean_name": "Pending.draft", "nodes": ["KR:act:000001:20260101#2-1"], "quote": "미승격"}
            ],
            "review_queue": [
                {"type": "scope_gap", "status": "open", "nodes": ["KR:act:000001:20260101#2-1"], "quotes": ["미승격"]}
            ]
        })
        .to_string(),
    )
    .unwrap();
    let progress_path = root.join("data/progress.csv");
    fs::write(
        &progress_path,
        "법령ID,법령명,시행일,깊이 등급,물결,빌드,숫자 대조,표본 검수,검토 대기 건 수,마지막 갱신\n000001,시험에 관한 법률,20260101,L1; L2 0/3; L3 1/3,W1,통과,통과,0,1,2026-01-01\n000002,시험에 관한 법률 시행령,20260101,L1; L2 0/1; L3 0/1,W1,통과,통과,0,1,2026-01-01\n",
    )
    .unwrap();

    let out = build(&root);
    let manifest = json_file(&out.join("data/build.json"));
    assert_eq!(manifest["counts"]["lean_files"], 1);
    assert_eq!(manifest["counts"]["lean_translated"], 1);
    assert_eq!(manifest["counts"]["reviews"], 1);
    assert_eq!(
        manifest["review_crosscheck"]["skipped_unpromoted"],
        json!(["slice/lean/sources/Pending.sources.json"])
    );
    assert!(
        manifest["review_crosscheck"]
            .get("l3_differences")
            .is_none()
    );
    assert!(
        manifest["inputs"]
            .as_array()
            .unwrap()
            .iter()
            .any(|v| v["path"] == "slice/lean/LawSlice.lean")
    );
    assert!(
        !manifest["warnings"]
            .as_array()
            .unwrap()
            .iter()
            .any(|w| w.as_str().unwrap().contains("L3 옮긴 자리 수 차이"))
    );
    assert!(!read(&out.join("a/000001/2.html")).contains("Pending.draft"));

    fs::write(
        &progress_path,
        "법령ID,법령명,시행일,깊이 등급,물결,빌드,숫자 대조,표본 검수,검토 대기 건 수,마지막 갱신\n000001,시험에 관한 법률,20260101,L1; L2 0/3; L3 2/3,W1,통과,통과,0,1,2026-01-01\n000002,시험에 관한 법률 시행령,20260101,L1; L2 0/1; L3 0/1,W1,통과,통과,0,1,2026-01-01\n",
    )
    .unwrap();
    let out_mismatch = root.join("output-l3-mismatch");
    assert_code(command("build", &root, &out_mismatch), 0);
    let mismatch = json_file(&out_mismatch.join("data/build.json"));
    assert_eq!(
        mismatch["review_crosscheck"]["l3_differences"]["000001"],
        json!([1, 2])
    );
    assert!(
        mismatch["warnings"]
            .as_array()
            .unwrap()
            .iter()
            .any(|w| w.as_str().unwrap() == "L3 옮긴 자리 수 차이 000001: 자료 1, 진행표 2")
    );

    fs::write(
        root.join("slice/lean/LawSlice.lean"),
        "import Example\n/-\nimport Pending\n-/\n/- outer /- nested -/\nimport Pending\n-/\n-- import Pending\n",
    )
    .unwrap();
    fs::write(
        &progress_path,
        "법령ID,법령명,시행일,깊이 등급,물결,빌드,숫자 대조,표본 검수,검토 대기 건 수,마지막 갱신\n000001,시험에 관한 법률,20260101,L1; L2 0/3; L3 1/3,W1,통과,통과,0,1,2026-01-01\n000002,시험에 관한 법률 시행령,20260101,L1; L2 0/1; L3 0/1,W1,통과,통과,0,1,2026-01-01\n",
    )
    .unwrap();
    let out_comment = root.join("output-block-comment");
    assert_code(command("build", &root, &out_comment), 0);
    let comment_manifest = json_file(&out_comment.join("data/build.json"));
    assert_eq!(comment_manifest["counts"]["lean_files"], 1);
    assert_eq!(
        comment_manifest["review_crosscheck"]["skipped_unpromoted"],
        json!(["slice/lean/sources/Pending.sources.json"])
    );
    assert!(!read(&out_comment.join("a/000001/2.html")).contains("Pending.draft"));

    for bad_tier in [
        "L1; L2 0/3; L3 X/3",
        "L1; L2 0/3; L3 1/0",
        "L1; L2 0/3; L3 5/3",
        "L1; L2 bad; L3 1/3",
        "L1; L2 0/3; L3 1/3; L3 X/3",
        "L1; L2 0/3; L3 1/3; L3 2/3",
        "L1; L2 0/3; L3 1/3; L3=2/3",
        "L1; L2 0/3; L3=1/3",
        "L1; L2 0/3; L2 0/3; L3 1/3",
    ] {
        fs::write(
            &progress_path,
            format!(
                "법령ID,법령명,시행일,깊이 등급,물결,빌드,숫자 대조,표본 검수,검토 대기 건 수,마지막 갱신\n000001,시험에 관한 법률,20260101,{bad_tier},W1,통과,통과,0,1,2026-01-01\n000002,시험에 관한 법률 시행령,20260101,L1; L2 0/1; L3 0/1,W1,통과,통과,0,1,2026-01-01\n"
            ),
        )
        .unwrap();
        let o = command("build", &root, &root.join("output-bad-tier"));
        assert_code(o, 1);
    }

    fs::write(
        &progress_path,
        "법령ID,법령명,시행일,깊이 등급,물결,빌드,숫자 대조,표본 검수,검토 대기 건 수,마지막 갱신\n000001,시험에 관한 법률,20260101,L1; L2 0/3; L3 1/3,W1,통과,통과,0,1,2026-01-01\n000002,시험에 관한 법률 시행령,20260101,L1; L2 0/1; L3 0/1,W1,통과,통과,0,1,2026-01-01\n",
    )
    .unwrap();
    let example_src = root.join("slice/lean/sources/Example.sources.json");
    let orig_src = read(&example_src);
    let mut src_json: Value = serde_json::from_str(&orig_src).unwrap();
    src_json["slots"][0]["lean"]
        .as_array_mut()
        .unwrap()
        .push(json!("Pending.draft"));
    fs::write(&example_src, src_json.to_string()).unwrap();
    let o_unpromoted = command("build", &root, &root.join("output-unpromoted-lookup"));
    assert!(String::from_utf8_lossy(&o_unpromoted.stderr).contains("Pending.draft"));
    assert_code(o_unpromoted, 1);
    fs::write(&example_src, orig_src).unwrap();

    let cfg_path = root.join("tools/sitegen/config/sitegen.json");
    let mut cfg = json_file(&cfg_path);
    cfg["lean_entry"] = json!("slice/lean/MissingEntry.lean");
    fs::write(&cfg_path, cfg.to_string()).unwrap();
    let o_missing_entry = command("build", &root, &root.join("output-missing-entry"));
    assert!(String::from_utf8_lossy(&o_missing_entry.stderr).contains("Lean 진입 파일 없음"));
    assert_code(o_missing_entry, 1);
}
#[test]
fn zero_summary_faults_still_warns_on_fault_rows_mismatch() {
    let root = fixture();
    let summary = json!({
        "sample": false,
        "laws": 1, "articles": 1, "places": 1,
        "refs_total": 1, "refs_ok": 1, "refs_fault": 0, "refs_unresolved": 0,
        "faults": 0
    });
    configure_breadth(&root, &summary);
    write_faults(&root, &[breadth_fault("z1")]);

    let cfg_path = root.join("tools/sitegen/config/sitegen.json");
    let mut cfg = json_file(&cfg_path);
    cfg["ordinance_summary"] = json!("results/ordinances/summary.json");
    cfg["ordinance_faults"] = json!("results/ordinances/faults.jsonl");
    fs::write(&cfg_path, cfg.to_string()).unwrap();

    let ord_dir = root.join("results/ordinances");
    fs::create_dir_all(&ord_dir).unwrap();
    fs::write(
        ord_dir.join("summary.json"),
        json!({
            "sample": false,
            "ordinances": 1, "regions_covered": 1, "articles": 1, "places": 1,
            "refs_total": 1, "refs_ok": 1, "faults": 0
        })
        .to_string(),
    )
    .unwrap();
    fs::write(
        ord_dir.join("faults.jsonl"),
        json!({
            "id": "oz1", "family": "reference", "kind": "danglingRef", "method": "proof",
            "ordin_name": "시험조례", "site": "KR:ordin:3000000:1:20260101#1",
            "source_url": "https://www.law.go.kr/LSW/ordinInfoP.do?ordinSeq=1"
        })
        .to_string(),
    )
    .unwrap();

    let out = build(&root);
    let warnings = json_file(&out.join("data/build.json"))["warnings"].clone();
    let list = warnings.as_array().unwrap();
    assert!(
        list.contains(&json!("넓이 층 건수 불일치: summary 0건, faults 1건")),
        "{warnings}"
    );
    assert!(
        list.contains(&json!("자치법규 건수 불일치: summary 0건, faults 1건")),
        "{warnings}"
    );
}
#[test]
fn unified_workspace_always_drawn_map_and_agent_discovery() {
    let root = fixture();
    let out = build(&root);
    let index = read(&out.join("index.html"));
    assert!(index.contains("id=\"workspace\""));
    assert!(index.contains("s1-constellation"));
    assert!(index.contains("data-mode=\"map\""));
    assert!(index.contains("data-mode=\"learn\""));
    assert!(index.contains("data-mode=\"lean\""));
    assert!(index.contains("assets/workspace.js"));

    for rel in [
        "api/v1/manifest.json",
        "api/v1/search-index.json",
        "api/v1/graph.json",
        "api/v1/faults.json",
        "openapi.json",
        ".well-known/agent-card.json",
        "llms-full.txt",
    ] {
        assert!(out.join(rel).exists(), "missing agent file: {rel}");
    }
    let manifest = json_file(&out.join("api/v1/manifest.json"));
    assert_eq!(manifest["schema"], "kr-law-atlas.agent-manifest.v1");
    assert_eq!(manifest["neutrality_policy"]["legal_advice"], false);
    let openapi = json_file(&out.join("openapi.json"));
    assert_eq!(openapi["openapi"], "3.1.0");
    let card = json_file(&out.join(".well-known/agent-card.json"));
    assert_eq!(card["capabilities"]["non_js_html_visible"], true);
    let robots = read(&out.join("robots.txt"));
    assert!(robots.contains("User-agent: OAI-SearchBot"));
    assert!(robots.contains("User-agent: Claude-SearchBot"));
    assert!(robots.contains("User-agent: PerplexityBot"));
    // B02 regression: when breadth is absent, no Agent API file leaks breadth.html
    for rel in ["api/v1/manifest.json", "api/v1/graph.json", "llms-full.txt"] {
        assert!(
            !read(&out.join(rel)).contains("breadth.html"),
            "{rel} leaked breadth.html without breadth data"
        );
    }
}

#[test]
fn constellation_layout_draws_six_lanes_without_overlap() {
    use sitegen::charts::{MAP_ARCS, MAP_LANES, MAP_W, constellation_layout, lane_y};
    let nodes = constellation_layout();
    for lane in 0..MAP_LANES.len() {
        let mut row = nodes.iter().filter(|n| n.lane == lane).collect::<Vec<_>>();
        assert!(!row.is_empty(), "lane {lane} must always be drawn");
        row.sort_by(|a, b| a.x.total_cmp(&b.x));
        for pair in row.windows(2) {
            assert!(
                pair[0].x + pair[0].w + 8.0 <= pair[1].x,
                "{} overlaps {}",
                pair[0].id,
                pair[1].id
            );
        }
        let last = row[row.len() - 1];
        assert!(
            last.x + last.w <= MAP_W - 12.0,
            "{} leaves the plate",
            last.id
        );
    }
    for pair in (0..MAP_LANES.len()).collect::<Vec<_>>().windows(2) {
        assert!(lane_y(pair[1]) - lane_y(pair[0]) >= 76.0);
    }
    for (from, to, _) in MAP_ARCS {
        assert!(nodes.iter().any(|n| n.id == from), "arc from {from}");
        assert!(nodes.iter().any(|n| n.id == to), "arc to {to}");
    }
}

#[test]
fn constellation_arc_paths_use_vertical_tangents_and_stop_short() {
    use sitegen::charts::arc_path;
    assert_eq!(
        arc_path((250.0, 172.0), (330.0, 252.0)),
        "M250,172 C250,212 330,212 330,245"
    );
    // Same lane: dips under the axis and lands beside the dot from below.
    assert_eq!(
        arc_path((600.0, 492.0), (800.0, 492.0)),
        "M600,492 C600,518 800,518 800,499"
    );
}

#[test]
fn review_page_has_kind_tally_matching_total() {
    let root = fixture();
    let out = build(&root);
    let html = read(&out.join("review.html"));
    assert!(
        html.contains("class=\"tally\""),
        "review tally plate missing"
    );
    let total: usize = html
        .split("<span class=\"tally-n num\">")
        .skip(1)
        .map(|s| {
            s.split('<')
                .next()
                .unwrap()
                .replace(',', "")
                .parse::<usize>()
                .unwrap()
        })
        .sum();
    let items = html.matches("<article class=\"review-item\">").count();
    assert!(items > 0);
    assert_eq!(total, items);
}

#[test]
fn constellation_arcs_avoid_estimated_text_boxes() {
    use sitegen::charts::{MAP_ARCS, constellation_layout, lane_y, node_text_box, route_arc};
    // 실제 사이트와 같은 길이의 글자(숫자 자리 수 포함)로 상자를 어림한다.
    let texts = [
        (
            "case-cluster",
            "확정 판례 경로",
            "5건 연결",
            "자본시장법 인용 추적",
        ),
        (
            "law-010513",
            "자본시장법",
            "599조 · 선 12,435",
            "Lean 1,020자리 · 검토 30",
        ),
        (
            "breadth-central",
            "전 중앙법령 넓이층",
            "5,254법령 · 후보 5,023",
            "KrLaw 98.5% · FP 3.33%",
        ),
        (
            "deleg-domains",
            "전문 분야 위임 묶음",
            "8분야 · 165법령",
            "17개 시험·학습 범위",
        ),
        (
            "law-010817",
            "자본시장법 시행령",
            "557조 · 위임 연결",
            "대통령령 위임 구체화",
        ),
        (
            "deleg-chains",
            "상위법 숫자 범위 사슬",
            "경계 84 · 정리 2,052",
            "총 514위임 · Lean 4 판정",
        ),
        (
            "law-010820",
            "자본시장법 시행규칙",
            "58조 · 하위 기준",
            "총리령 세부 절차",
        ),
        (
            "fault-ledger",
            "오류·검토 대기 원장",
            "증명+기계 6,423",
            "근거 원문·SHA-256 첨부",
        ),
        (
            "notice-fsc",
            "금융위·증선위 고시",
            "고시 위임 853선",
            "행정규칙 위임 정류장",
        ),
        (
            "hwp-tables",
            "별표 결정표 실행화",
            "21파일 · 888셀",
            "건축·소방·중개보수 표",
        ),
        (
            "ordinance-live",
            "전국 자치법규",
            "1,466건 · 후보 1,400",
            "245개 지자체 · 오탐 0%",
        ),
        (
            "deleg-values",
            "지자체 조례 수치",
            "6,009개 추출값",
            "범위 밖 후보 0건",
        ),
    ];
    let layout = constellation_layout();
    let boxes = texts
        .iter()
        .map(|(id, title, metric, sub)| {
            let p = layout.iter().find(|p| p.id == *id).unwrap();
            node_text_box(p.x, lane_y(p.lane), title, metric, sub)
        })
        .collect::<Vec<_>>();
    for b in &boxes {
        assert!(
            b.x1 <= sitegen::charts::MAP_W - 4.0,
            "text leaves plate: {b:?}"
        );
    }
    let dot = |id: &str| {
        let p = layout.iter().find(|p| p.id == id).unwrap();
        (p.x, lane_y(p.lane))
    };
    for (from, to, _) in MAP_ARCS {
        let (path, hits) = route_arc(dot(from), dot(to), &boxes);
        assert!(path.starts_with('M'), "{from}->{to}");
        assert_eq!(hits, 0, "{from}->{to} crosses a label: {path}");
    }
}

#[test]
fn article_meta_items_carry_no_literal_separators() {
    let root = fixture();
    let out = build(&root);
    let html = read(&out.join("a/000001/2.html"));
    for class in ["art-meta", "art-nav"] {
        let start = html.find(&format!("class=\"{class}\"")).unwrap();
        let tail = &html[start..];
        let end = tail
            .find("</p>")
            .into_iter()
            .chain(tail.find("</nav>"))
            .min()
            .unwrap();
        let block = &tail[..end];
        assert!(block.contains("class=\"meta-i\""), "{class}: {block}");
        // 구분점은 CSS가 그린다 — 줄 끝·줄 머리에 글자 「·」가 남지 않게.
        assert!(!block.contains(" · "), "{class}: {block}");
    }
}
