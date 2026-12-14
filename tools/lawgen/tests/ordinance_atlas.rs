use lawgen::ordinance_atlas::{self, Args};
use std::{fs, path::PathBuf};

struct TempDir(PathBuf);
impl TempDir {
    fn new(tag: &str) -> Self {
        let p =
            std::env::temp_dir().join(format!("lawgen_ord_atlas_{}_{}", tag, std::process::id()));
        let _ = fs::remove_dir_all(&p);
        fs::create_dir_all(&p).unwrap();
        Self(p)
    }
}
impl Drop for TempDir {
    fn drop(&mut self) {
        let _ = fs::remove_dir_all(&self.0);
    }
}

#[test]
fn ord_atlas_parses_checks_and_emits_deterministic_lean() {
    let tmp = TempDir::new("e2e");
    let ordin_dir = tmp.0.join("ordin_seq");
    let seq_dir = ordin_dir.join("1008323");
    fs::create_dir_all(&seq_dir).unwrap();
    let html = r#"<!DOCTYPE html><html lang="ko"><body>
<input type="hidden" id="ordinNm" value="무주군 시험 주차장 조례" />
<input type="hidden" id="ordinSeq" value="1008323" />
<input type="hidden" id="ordinId" value="2056776" />
<input type="hidden" id="ancYd" value="20240101" />
<input type="hidden" id="ancNo" value="1983" />
<div class="subtit1">[시행 2024. 1. 1.] [전북특별자치도무주군조례 제1983호]</div>
<div class="cont_subtit"><p>전북특별자치도 무주군(산업경제과), 063-320-2363</p></div>
<div class="lawcon">
  <p class="pty1_p2">제1조(목적)</p>
  <p class="pty3_dep1">이 조례는 「주차장법」(이하 “법”이라 한다) 제19조제5항에서 위임된 사항을 규정하며, 이 조례 제2조를 적용한다.</p>
</div>
<div class="lawcon">
  <p class="pty1_p2">제2조(준용) ① 법 제19조제5항 및 제99조를 따른다.</p>
  <p class="pty1_de2_1">② 제1조 및 국토해양부장관의 기준을 따른다.</p>
</div>
<div id="arDivArea"><div class="lawcon"><p class="pty1_p2">제1조(시행일)</p><p class="pty3_dep1">공포한 날부터 시행한다.</p></div></div>
</body></html>"#;
    fs::write(seq_dir.join("body.html"), html).unwrap();

    let lg_csv = tmp.0.join("lg_codes.csv");
    fs::write(
        &lg_csv,
        "lg_code,level,full_name,name,parent_code,parent_name,status,source_file\n4740000,기초,전북특별자치도 무주군,무주군,6450000,전북특별자치도,현행,test\n",
    )
    .unwrap();

    let graph_dir = tmp.0.join("graph");
    let law_dir = graph_dir.join("001814").join("280000_20260101");
    fs::create_dir_all(&law_dir).unwrap();
    fs::write(
        graph_dir.join("laws.jsonl"),
        "{\"id\":\"KR:act:001814:20260101\",\"law_id\":\"001814\",\"law_name\":\"주차장법\",\"kind\":\"법률\",\"mst\":\"280000\",\"ef_yd\":\"20260101\"}\n",
    )
    .unwrap();
    fs::write(
        law_dir.join("nodes.jsonl"),
        concat!(
            "{\"id\":\"KR:act:001814:20260101#19\",\"kind\":\"article\",\"status\":\"inForce\",\"text\":\"제19조\",\"source\":{\"p_index\":0}}\n",
            "{\"id\":\"KR:act:001814:20260101#19-5\",\"kind\":\"paragraph\",\"status\":\"inForce\",\"text\":\"⑤ ...\",\"source\":{\"p_index\":1}}\n"
        ),
    )
    .unwrap();

    let old_tsv = tmp.0.join("old_ministries.tsv");
    fs::write(&old_tsv, "name\tsource\n국토해양부\ttest\n").unwrap();

    let out_dir = tmp.0.join("out");
    let lean1 = tmp.0.join("lean1");
    let lean2 = tmp.0.join("lean2");
    let s1 = ordinance_atlas::run(&Args {
        ordin_dir: &ordin_dir,
        lg_codes: &lg_csv,
        graph: &graph_dir,
        old_names: Some(&old_tsv),
        as_of: "20261213",
        out: &out_dir,
        lean: Some(&lean1),
    })
    .unwrap();
    let _ = ordinance_atlas::run(&Args {
        ordin_dir: &ordin_dir,
        lg_codes: &lg_csv,
        graph: &graph_dir,
        old_names: Some(&old_tsv),
        as_of: "20261213",
        out: &out_dir,
        lean: Some(&lean2),
    })
    .unwrap();

    assert_eq!(s1["ordinances"], 1);
    assert_eq!(s1["articles"], 2);
    assert_eq!(s1["refs_ok_central"], 2);
    assert_eq!(s1["refs_ok_internal"], 2);
    assert_eq!(s1["by_kind"]["danglingRef"], 1);
    assert_eq!(s1["by_kind"]["staleName"], 1);
    // P0-01 conservation law: refs_total == refs_ok_internal + refs_ok_central + refs_unresolved + refs_fault_edges
    assert_eq!(
        s1["refs_total"].as_u64().unwrap(),
        s1["refs_ok_internal"].as_u64().unwrap()
            + s1["refs_ok_central"].as_u64().unwrap()
            + s1["refs_unresolved"].as_u64().unwrap()
            + s1["refs_fault_edges"].as_u64().unwrap(),
        "ordinance ref conservation must hold: {s1}"
    );

    let m1 = fs::read_to_string(lean1.join("lean_manifest.json")).unwrap();
    let m2 = fs::read_to_string(lean2.join("lean_manifest.json")).unwrap();
    assert_eq!(
        m1, m2,
        "Wave 2 ordinance Lean generation must be deterministic"
    );
}

#[test]
fn ord_atlas_conservation_with_annex_guards_and_deleted_para_not_wrong_level() {
    let tmp = TempDir::new("p0_conserv_levelslip");
    let ordin_dir = tmp.0.join("ordin_seq");
    let seq_dir = ordin_dir.join("1009999");
    fs::create_dir_all(&seq_dir).unwrap();
    // Exercises:
    // 1. P0-01 annex guard (`별표 1` + bare `제2호`) and post-external bare `제3호` guard -> counted in refs_total & refs_unresolved
    // 2. P0-02 deleted-para reference `법 제19조제5항제1호` against central section having only `"1"` -> MUST be danglingRef/missing, NEVER wrongLevel("1")!
    let html = r#"<!DOCTYPE html><html lang="ko"><body>
<input type="hidden" id="ordinNm" value="무주군 보존 시험 조례" />
<input type="hidden" id="ordinSeq" value="1009999" />
<input type="hidden" id="ordinId" value="2099999" />
<input type="hidden" id="ancYd" value="20240101" />
<input type="hidden" id="ancNo" value="2001" />
<div class="subtit1">[시행 2024. 1. 1.] [전북특별자치도무주군조례 제2001호]</div>
<div class="cont_subtit"><p>전북특별자치도 무주군(기획실), 063-320-0000</p></div>
<div class="lawcon">
  <p class="pty1_p2">제1조(목적)</p>
  <p class="pty1_de2_1">① 「주차장법」(이하 “법”이라 한다) 제19조제5항제1호에 따른다.</p>
  <p class="pty1_de2_1">② 별표 1의 제2호에 따른 시설은 제외한다.</p>
  <p class="pty1_de2_1">③ 법 제19조제1항에 따르되, 다만 제3호의 경우는 그러하지 아니하다.</p>
</div>
<div id="arDivArea"><div class="lawcon"><p class="pty1_p2">제1조(시행일)</p><p class="pty3_dep1">공포한 날부터 시행한다.</p></div></div>
</body></html>"#;
    fs::write(seq_dir.join("body.html"), html).unwrap();

    let lg_csv = tmp.0.join("lg_codes.csv");
    fs::write(
        &lg_csv,
        "lg_code,level,full_name,name,parent_code,parent_name,status,source_file\n4740000,기초,전북특별자치도 무주군,무주군,6450000,전북특별자치도,현행,test\n",
    )
    .unwrap();

    let graph_dir = tmp.0.join("graph");
    let law_dir = graph_dir.join("001814").join("280000_20260101");
    fs::create_dir_all(&law_dir).unwrap();
    fs::write(
        graph_dir.join("laws.jsonl"),
        "{\"id\":\"KR:act:001814:20260101\",\"law_id\":\"001814\",\"law_name\":\"주차장법\",\"kind\":\"법률\",\"mst\":\"280000\",\"ef_yd\":\"20260101\"}\n",
    )
    .unwrap();
    fs::write(
        law_dir.join("nodes.jsonl"),
        concat!(
            "{\"id\":\"KR:act:001814:20260101#19\",\"kind\":\"article\",\"status\":\"inForce\",\"text\":\"제19조\",\"source\":{\"p_index\":0}}\n",
            "{\"id\":\"KR:act:001814:20260101#19-1\",\"kind\":\"paragraph\",\"status\":\"inForce\",\"text\":\"① ...\",\"source\":{\"p_index\":1}}\n"
        ),
    )
    .unwrap();

    let out_dir = tmp.0.join("out");
    let s = ordinance_atlas::run(&Args {
        ordin_dir: &ordin_dir,
        lg_codes: &lg_csv,
        graph: &graph_dir,
        old_names: None,
        as_of: "20261213",
        out: &out_dir,
        lean: None,
    })
    .unwrap();

    assert_eq!(
        s["refs_total"].as_u64().unwrap(),
        s["refs_ok_internal"].as_u64().unwrap()
            + s["refs_ok_central"].as_u64().unwrap()
            + s["refs_unresolved"].as_u64().unwrap()
            + s["refs_fault_edges"].as_u64().unwrap(),
        "conservation must hold even when annex/post-ext guards trigger: {s}"
    );
    assert!(
        s["refs_unresolved"].as_u64().unwrap() >= 2,
        "annex/post-ext unresolved guards should have been exercised: {s}"
    );
    assert_eq!(
        s["by_kind"].get("wrongLevel"),
        None,
        "deleted-para 5/1 against sub '1' must NEVER emit wrongLevel: {s}"
    );
    assert_eq!(
        s["by_kind"]["danglingRef"], 1,
        "deleted-para 5/1 must emit danglingRef/missing: {s}"
    );
}

#[test]
fn ord_atlas_future_effective_date_marked_not_yet_emits_zero_faults() {
    let tmp = TempDir::new("p0_future_notyet");
    let ordin_dir = tmp.0.join("ordin_seq");
    let seq_dir = ordin_dir.join("1012027");
    fs::create_dir_all(&seq_dir).unwrap();
    let html = r#"<!DOCTYPE html><html lang="ko"><body>
<input type="hidden" id="ordinNm" value="무주군 미래시행 시험 조례" />
<input type="hidden" id="ordinSeq" value="1012027" />
<input type="hidden" id="ordinId" value="2012027" />
<input type="hidden" id="ancYd" value="20261201" />
<input type="hidden" id="ancNo" value="2027" />
<div class="subtit1">[시행 2027. 1. 1.] [전북특별자치도무주군조례 제2027호]</div>
<div class="cont_subtit"><p>전북특별자치도 무주군(기획실), 063-320-0000</p></div>
<div class="lawcon">
  <p class="pty1_p2">제1조(목적)</p>
  <p class="pty3_dep1">이 조례는 「주차장법」 제99조 및 국토해양부장관 기준과 이 조례 제88조를 따른다.</p>
</div>
<div id="arDivArea"><div class="lawcon"><p class="pty1_p2">제1조(시행일)</p><p class="pty3_dep1">2027년 1월 1일부터 시행한다.</p></div></div>
</body></html>"#;
    fs::write(seq_dir.join("body.html"), html).unwrap();

    let lg_csv = tmp.0.join("lg_codes.csv");
    fs::write(
        &lg_csv,
        "lg_code,level,full_name,name,parent_code,parent_name,status,source_file\n4740000,기초,전북특별자치도 무주군,무주군,6450000,전북특별자치도,현행,test\n",
    )
    .unwrap();

    let graph_dir = tmp.0.join("graph");
    let law_dir = graph_dir.join("001814").join("280000_20260101");
    fs::create_dir_all(&law_dir).unwrap();
    fs::write(
        graph_dir.join("laws.jsonl"),
        "{\"id\":\"KR:act:001814:20260101\",\"law_id\":\"001814\",\"law_name\":\"주차장법\",\"kind\":\"법률\",\"mst\":\"280000\",\"ef_yd\":\"20260101\"}\n",
    )
    .unwrap();
    fs::write(
        law_dir.join("nodes.jsonl"),
        "{\"id\":\"KR:act:001814:20260101#1\",\"kind\":\"article\",\"status\":\"inForce\",\"text\":\"제1조\",\"source\":{\"p_index\":0}}\n",
    )
    .unwrap();

    let old_tsv = tmp.0.join("old_ministries.tsv");
    fs::write(&old_tsv, "name\tsource\n국토해양부\ttest\n").unwrap();

    let out_dir = tmp.0.join("out");
    let s = ordinance_atlas::run(&Args {
        ordin_dir: &ordin_dir,
        lg_codes: &lg_csv,
        graph: &graph_dir,
        old_names: Some(&old_tsv),
        as_of: "20261213",
        out: &out_dir,
        lean: None,
    })
    .unwrap();

    assert_eq!(s["ordinances"], 1);
    assert_eq!(s["not_yet_ordinances"], 1);
    assert_eq!(
        s["faults"], 0,
        "future ordinance (ef_yd=20270101 > as_of=20261213) must emit 0 active faults: {s}"
    );
    assert_eq!(s["refs_total"], 0);
    let ords = fs::read_to_string(out_dir.join("ordinances.jsonl")).unwrap();
    assert!(
        ords.contains("\"status\":\"notYet\""),
        "ordinances.jsonl must mark status=notYet: {ords}"
    );
}
