//! Deterministic seeded property tests + positive/negative controls covering every
//! Wave 1 bug & FP class (`refs`, `delegation`/`basisGap`, `krlaw::ours_considered`,
//! and `check::add_fault` inherited-vs-explicit merge).
mod common;
use common::Temp;
use lawgen::{check, graph, krlaw, machine, references};
use serde_json::{Value, json};
use std::fs;

struct Rng(u64);
impl Rng {
    fn new(seed: u64) -> Self {
        Self(seed)
    }
    fn next_u64(&mut self) -> u64 {
        let mut x = self.0;
        x ^= x << 13;
        x ^= x >> 7;
        x ^= x << 17;
        self.0 = x;
        x
    }
    fn pick<'a, T>(&mut self, xs: &'a [T]) -> &'a T {
        &xs[(self.next_u64() as usize) % xs.len()]
    }
    fn range(&mut self, lo: u32, hi: u32) -> u32 {
        lo + (self.next_u64() as u32) % (hi - lo + 1)
    }
}

#[test]
fn prop_refs_spans_and_cross_statute_isolation() {
    let mut rng = Rng::new(0x5EED_2026_1214_0001);
    let laws = [
        "민법",
        "상법",
        "조세특례제한법",
        "정보통신망 이용촉진 및 정보보호 등에 관한 법률",
        "대한민국과 아메리카합중국 간의 상호방위조약 제4조에 의한 시설과 구역 및 대한민국에서의 합중국 군대의 지위에 관한 협정의 시행에 관한 민사특별법 시행령",
        "자본시장과 금융투자업에 관한 법률",
        "지방공무원 임용령",
    ];
    let aliases = ["법", "영", "임용령", "특례법"];
    let modifiers = [
        "에 따른 기관 및 ",
        "에 따른 지정병원 및 ",
        "에 따른 위원회 또는 ",
        "의 적용을 받는 단체, ",
    ];
    let known = |n: &str| laws.contains(&n) || aliases.contains(&n);

    for case in 0..200 {
        let ext = *rng.pick(&laws);
        let a1 = rng.range(1, 300);
        let a2 = rng.range(1, 300);
        let a3 = rng.range(1, 300);
        let self_art = rng.range(1, 50);
        let mode = case % 5;
        let text = match mode {
            // Bracketed + alias def + article + comma continuation
            0 => format!(
                "① 「{ext}」(이하 “{}”이라 한다) 제{a1}조제1항, 제{a2}조",
                rng.pick(&aliases)
            ),
            // Bare multi-word known name + modifier gap -> inherited + pure comma propagation
            1 => format!("{ext} 제{a1}조{}제{a2}조, 제{a3}조", rng.pick(&modifiers)),
            // Parenthesized explicit self-reference stays on citing law (`None`)
            2 => format!(
                "「{ext}」 제{a1}조(이 법 제{self_art}조에 따른 경우는 제외한다) 및 같은 법 제{a2}조"
            ),
            // Quoted words inside `“…”` or `"…"` never produce unquoted faults
            3 => format!("「{ext}」 제{a1}조 중 “제{a2}조”를 \"제{a3}조\"로 본다."),
            // Plain list with `에 대한 부분, ` is NOT marked inherited
            _ => format!("「{ext}」 제{a1}조제1항 중 제{a2}조에 대한 부분, 제{a3}조"),
        };
        let mut scope = references::Scope::default();
        let cites = references::extract_scoped(&text, "999", "1", &mut scope, &known);
        assert!(!cites.is_empty(), "case {case} empty: {text}");
        for c in &cites {
            assert_eq!(
                &text[c.span[0]..c.span[1]],
                c.evidence,
                "case {case} span mismatch: {c:?} in {text}"
            );
        }
        match mode {
            0 => {
                assert!(
                    cites.iter().all(|c| c.target.law.as_deref() == Some(ext)),
                    "case {case} leaked to self: {cites:?} in {text}"
                );
            }
            1 => {
                let c2 = cites
                    .iter()
                    .find(|c| c.target.key.as_deref() == Some(&a2.to_string()))
                    .unwrap_or_else(|| panic!("case {case} missing a2={a2}: {cites:?}"));
                let c3 = cites
                    .iter()
                    .find(|c| c.target.key.as_deref() == Some(&a3.to_string()))
                    .unwrap_or_else(|| panic!("case {case} missing a3={a3}: {cites:?}"));
                assert_eq!(c2.target.law.as_deref(), Some(ext));
                assert_eq!(c3.target.law.as_deref(), Some(ext));
                assert!(
                    c2.inherited,
                    "case {case} expected inherited on a2: {cites:?}"
                );
                assert!(
                    c3.inherited,
                    "case {case} expected inherited on a3: {cites:?}"
                );
            }
            2 => {
                let self_c = cites
                    .iter()
                    .find(|c| c.evidence.starts_with("이 법"))
                    .unwrap_or_else(|| panic!("case {case} missing self ref: {cites:?}"));
                assert_eq!(
                    self_c.target.law, None,
                    "case {case} paren leaked: {cites:?}"
                );
                let same_c = cites
                    .iter()
                    .find(|c| c.evidence.starts_with("같은 법"))
                    .unwrap_or_else(|| panic!("case {case} missing 같은 법: {cites:?}"));
                assert_eq!(same_c.target.law.as_deref(), Some(ext));
            }
            3 => {
                let quoted_n = cites
                    .iter()
                    .filter(|c| c.reason.as_deref() == Some("quoted"))
                    .count();
                assert_eq!(quoted_n, 2, "case {case} quoted count: {cites:?}");
            }
            _ => {
                assert!(
                    cites
                        .iter()
                        .all(|c| c.target.law.as_deref() == Some(ext) && !c.inherited),
                    "case {case} plain list mismatch: {cites:?}"
                );
            }
        }
    }
}

#[test]
fn prop_delegation_and_basis_authority_consistency() {
    let mut rng = Rng::new(0x5EED_2026_1214_0002);
    let authorities = [
        ("대통령령", "대통령령", "대통령령"),
        ("총리령", "총리령", "시행규칙"),
        ("부령", "부령", "시행규칙"),
        ("국토교통부령", "부령", "시행규칙"),
        ("재정경제부령", "부령", "시행규칙"),
        ("기획재정부령", "부령", "시행규칙"),
    ];
    let particles = ["으로", "이"];
    let verbs = [
        "정한다",
        "정하는 사항",
        "정할 수 있다",
        "정하도록 한다",
        "정한 기한",
        "정하는 바에 따라 서류를 제출한다",
        "정하는 바에 따라 서면으로 신청한다",
        "정하는 바에 따라 사업을 개시하지 아니한 경우",
        "정하는 바에 따라 심의를 신청한 자에게 통보하여야 한다",
    ];
    let quote_pairs = [("\"", "\""), ("“", "”"), ("‘", "’")];

    for case in 0..180 {
        let (word, norm_tier, deleg_target) = *rng.pick(&authorities);
        let part = *rng.pick(&particles);
        let verb = *rng.pick(&verbs);
        let positive = format!("① 필요한 사항은 {word}{part} {verb}.");
        let extracted = references::extract(&positive, "1", "1");
        assert!(
            extracted
                .iter()
                .any(|c| c.kind == "delegation" && c.target.law.as_deref() == Some(deleg_target)),
            "case {case} missed delegation in `{positive}`: {extracted:?}"
        );
        let ev = &extracted
            .iter()
            .find(|c| c.kind == "delegation")
            .unwrap()
            .evidence;
        assert_eq!(
            machine::authority_words(ev),
            vec![norm_tier],
            "case {case} authority_words mismatch on `{ev}`"
        );
        assert_eq!(
            machine::text_authority_words(&positive),
            vec![norm_tier],
            "case {case} text_authority_words mismatch on `{positive}`"
        );

        // Positive control for basis_said
        let lower = format!("에서 “{word}{part} {verb}”란");
        assert_eq!(
            machine::basis_said(&lower).map(|x| x.0),
            Some(norm_tier),
            "case {case} basis_said missed `{lower}`"
        );

        // Negative control: closed quotes never emit delegation or text_authority_words
        let (ql, qr) = *rng.pick(&quote_pairs);
        let quoted = format!("법 제1조에서 {ql}{word}{part} {verb}{qr}란 다음을 말한다.");
        assert!(
            references::extract(&quoted, "1", "1")
                .iter()
                .all(|c| c.kind != "delegation"),
            "case {case} leaked quoted delegation in `{quoted}`"
        );
        assert!(
            machine::text_authority_words(&quoted).is_empty(),
            "case {case} leaked quoted text_authority_words in `{quoted}`"
        );
    }

    // Compound connectors in text_authority_words
    for (phrase, expected) in [
        ("총리령 또는 부령으로 정할 수 있다", vec!["부령", "총리령"]),
        (
            "대통령령, 농림축산식품부령 또는 해양수산부령으로 정한다",
            vec!["대통령령", "부령"],
        ),
        (
            "대통령령ㆍ총리령ㆍ부령으로 정한 기준",
            vec!["대통령령", "부령", "총리령"],
        ),
    ] {
        assert_eq!(machine::text_authority_words(phrase), expected, "{phrase}");
    }
}

#[test]
fn prop_krlaw_ours_considered_strictly_filters_acts() {
    let mut rng = Rng::new(0x5EED_2026_1214_0003);
    let tiers = [
        ("const", "헌법"),
        ("act", "법률"),
        ("decree", "대통령령"),
        ("rule", "총리령"),
        ("rule", "부령"),
    ];
    let kinds = [
        ("reference", "danglingRef"),
        ("reference", "refToInactive"),
        ("reference", "wrongLevel"),
        ("reference", "delegationGap"),
        ("reference", "basisGap"),
        ("outdated", "expired"),
    ];

    for trial in 0..20 {
        let temp = Temp::new(&format!("prop_krlaw_{trial}"));
        let g = temp.path().join("graph");
        let r = temp.path().join("results");
        let o = temp.path().join("out");
        fs::create_dir_all(&g).unwrap();
        fs::create_dir_all(&r).unwrap();

        let mut metas = Vec::new();
        for (idx, (code, raw_kind)) in tiers.iter().enumerate() {
            let law_id = format!("{:06}", idx + 1);
            let mst = format!("{}", idx + 1);
            let id = format!("KR:{code}:{law_id}:20261213");
            let dir = g.join(&law_id).join(format!("{mst}_20261213"));
            fs::create_dir_all(&dir).unwrap();
            fs::write(dir.join("unresolved.jsonl"), "").unwrap();
            metas.push(json!({
                "id": id,
                "law_id": law_id,
                "law_name": format!("시험{raw_kind}"),
                "kind": raw_kind,
                "mst": mst,
                "ef_yd": "20261213"
            }));
        }
        fs::write(
            g.join("laws.jsonl"),
            metas.iter().map(|m| format!("{m}\n")).collect::<String>(),
        )
        .unwrap();

        let mut faults = Vec::new();
        let mut expected_considered = 0usize;
        let n_faults = rng.range(10, 40) as usize;
        for j in 0..n_faults {
            let t_idx = (rng.next_u64() as usize) % tiers.len();
            let (code, raw_kind) = tiers[t_idx];
            let (fam, kind) = *rng.pick(&kinds);
            let law_id = format!("{:06}", t_idx + 1);
            let site = format!("KR:{code}:{law_id}:20261213#{}-1", j + 1);
            let target = format!("KR:{code}:{law_id}:20261213#999");
            if raw_kind == "법률" && matches!(kind, "danglingRef" | "refToInactive") {
                expected_considered += 1;
            }
            faults.push(json!({
                "id": format!("{kind}:{site}:{target}:{j:016x}"),
                "family": fam,
                "kind": kind,
                "law_kind": raw_kind,
                "law_name": format!("시험{raw_kind}"),
                "site": site,
                "target": target,
                "words": "시험 원문"
            }));
        }
        fs::write(
            r.join("faults.jsonl"),
            faults.iter().map(|f| format!("{f}\n")).collect::<String>(),
        )
        .unwrap();
        let items = temp.path().join("items.tsv");
        fs::write(
            &items,
            "src\tid\tfamily\tclass\tverdict\tgrade\tciting_law\tciting_art\ttarget_law\ttarget_art\tsaving_clause\tnote\n",
        )
        .unwrap();
        krlaw::run(&krlaw::Args {
            items: &items,
            results: &r,
            graph: &g,
            out: &o,
        })
        .unwrap();
        let summary: Value =
            serde_json::from_slice(&fs::read(o.join("krlaw_compare_summary.json")).unwrap())
                .unwrap();
        assert_eq!(
            summary["ours_considered"]["rows"].as_u64().unwrap() as usize,
            expected_considered,
            "trial {trial}: {summary}"
        );
        assert_eq!(
            summary["ours_only"].as_u64().unwrap() as usize,
            expected_considered,
            "trial {trial}: {summary}"
        );
    }
}

#[test]
fn prop_check_add_fault_inherited_merge_order_independent() {
    let temp = Temp::new("prop_inherited_order");
    for (order_name, body_text, expect_inherited, expect_span_contains) in [
        (
            "inherited_then_explicit",
            "「다른법」 제1조에 따른 기관 및 제99조. 같은 법 제99조.",
            false,
            "같은 법 제99조",
        ),
        (
            "explicit_then_inherited",
            "「다른법」 제99조. 같은 법 제1조에 따른 기관 및 제99조.",
            false,
            "「다른법」 제99조",
        ),
        (
            "inherited_only",
            "「다른법」 제1조에 따른 기관 및 제99조, 제99조.",
            true,
            "제99조",
        ),
    ] {
        let sub = temp.path().join(order_name);
        let corpus = sub.join("corpus");
        fs::create_dir_all(corpus.join("web")).unwrap();
        let list = corpus.join("laws.jsonl");
        let rows = [
            json!({"법령명":"시험법","법령구분":"법률","mst":"1","ef_yd":"20261213"}),
            json!({"법령명":"다른법","법령구분":"법률","mst":"2","ef_yd":"20261213"}),
        ];
        fs::write(
            &list,
            rows.iter().map(|r| format!("{r}\n")).collect::<String>(),
        )
        .unwrap();
        let mk = |id: &str, name: &str, body: &str| {
            format!(
                r#"<input id="lsId" value="{id}"/><input id="lsNm" value="{name}"/><div class="lawcon"><p class="pty1_p4"><span class="bl"><label>제1조</label></span> {body}</p></div>"#
            )
        };
        fs::write(
            corpus.join("web/2_20261213.html"),
            mk("000002", "다른법", "본문"),
        )
        .unwrap();
        fs::write(
            corpus.join("web/1_20261213.html"),
            mk("000001", "시험법", body_text),
        )
        .unwrap();
        let g = sub.join("graph");
        let c = sub.join("check");
        graph::run(&corpus, &list, &g).unwrap();
        check::run(&g, &c).unwrap();
        let faults = graph::read_rows(&c.join("faults.jsonl")).unwrap();
        let f = faults
            .iter()
            .find(|r| r["target"] == "KR:act:000002:20261213#99")
            .unwrap_or_else(|| panic!("{order_name}: missing fault in {faults:?}"));
        assert_eq!(
            f.get("inherited") == Some(&json!(true)),
            expect_inherited,
            "{order_name}: {f}"
        );
        let words = f["words"].as_str().unwrap();
        let s = f["quote_span"][0].as_u64().unwrap() as usize;
        let e = f["quote_span"][1].as_u64().unwrap() as usize;
        assert!(
            words[s..e].contains(expect_span_contains),
            "{order_name}: span `{}` did not contain `{expect_span_contains}`",
            &words[s..e]
        );
    }
}

#[test]
fn prop_pass2_fp_fixes_positive_and_negative_controls() {
    let parsed = lawgen::parse::parse_html(
        r#"<input id="lsId" value="001206"/><input id="lsNm" value="시험가사법"/><div class="lawcon">
<p class="pty1_p4"><span class="bl"><label>제2조(관할)</label></span> ① 관할은 다음과 같다.</p>
<p class="pty1_de2h">1. 사건</p>
<p class="pty1_de3">가. 유형</p>
<p class="pty1_de4_1">1) 첫째</p>
<p class="pty1_de4_1">1)의2 둘째</p>
<p class="pty1_de4_1">1)의3 셋째</p>
</div>"#,
        "법률",
        "10",
        "20261213",
        "10_20261213.html",
    )
    .unwrap();
    let ids: Vec<&str> = parsed
        .nodes
        .iter()
        .filter_map(|n| n["id"].as_str())
        .collect();
    assert!(ids.contains(&"KR:act:001206:20261213#2-1-1-1-1"));
    assert!(ids.contains(&"KR:act:001206:20261213#2-1-1-1-1_2"));
    assert!(ids.contains(&"KR:act:001206:20261213#2-1-1-1-1_3"));
    assert!(
        parsed
            .diagnostics
            .iter()
            .all(|d| d["code"] != "duplicate_designation")
    );

    let annex_s = "2. 「건축법 시행령」 별표 1 제1호, 제4호가목부터 아목까지, 차목부터 거목까지, 러목ㆍ머목, 제19호, 제20호가목, 사목부터 자목까지 및 제26호";
    let annex_c = references::extract(annex_s, "44", "3/2");
    assert!(
        annex_c
            .iter()
            .skip(1)
            .all(|c| c.reason.as_deref() == Some("outside_corpus")),
        "annex broke outside_corpus: {annex_c:?}"
    );

    let junchik = references::extract("수사준칙 제43조의2에 따라 통보한다.", "10", "1");
    assert_eq!(junchik.len(), 1);
    assert_eq!(junchik[0].target.law.as_deref(), Some("수사준칙"));

    let non_stat = references::extract("비상근무 제3호 또는 제4호를 발령한다.", "10", "1");
    assert_eq!(non_stat.len(), 2);
    assert!(
        non_stat
            .iter()
            .all(|c| c.reason.as_deref() == Some("outside_corpus")),
        "non_stat leaked: {non_stat:?}"
    );

    let stray_jo = references::extract("법 제31조의3조제5항에 따른다.", "10", "1");
    assert_eq!(stray_jo.len(), 1, "stray_jo split: {stray_jo:?}");
    assert_eq!(stray_jo[0].target.key.as_deref(), Some("31_3"));
    assert_eq!(stray_jo[0].target.path.as_deref(), Some("5"));

    assert_eq!(
        machine::text_authority_words("필요한 사항은 총리령 으로 정하는 바에 따른다."),
        vec!["총리령"]
    );
    assert_eq!(
        machine::text_authority_words(
            "이 경우 “지정기간”은 “총리령으로 정하는 기간 내에 제출하는 것”으로 본다."
        ),
        vec!["총리령"]
    );
    assert!(
        machine::text_authority_words("법 제1조에서 “총리령으로 정하는 사항”이란 다음을 말한다.")
            .is_empty()
    );

    assert!(machine::expired_hits("2021년 12월 31일까지: 100분의 5", 20261213).is_empty());
    assert!(machine::expired_hits("1962년 6월 9일까지 제정된 법령에 따른다.", 20261213).is_empty());
    assert!(
        machine::expired_hits("2020년 12월 31일까지 공급받은 재화에 적용한다.", 20261213)
            .is_empty()
    );
    assert_eq!(
        machine::expired_hits("2021년 12월 31일까지 신청하여야 한다.", 20261213).len(),
        1
    );
    assert_eq!(
        machine::expired_hits("2022년 12월 31일까지는 1만분의 43으로 한다.", 20261213).len(),
        1
    );

    assert!(machine::figure_hits("임금단가×25(일)× 12(월)").is_empty());
    assert!(machine::figure_hits("최대 25(일) 이내").is_empty());
    assert_eq!(machine::figure_hits("5(삼)일 이내"), vec![(5, 3, 0, 6)]);

    let temp = Temp::new("prop_pass2_e2e");
    let corpus = temp.path().join("corpus");
    fs::create_dir_all(corpus.join("web")).unwrap();
    let list = corpus.join("laws.jsonl");
    let rows = [
        json!({"법령명":"모법","법령구분":"법률","mst":"1","ef_yd":"20261213"}),
        json!({"법령명":"모법 시행령","법령구분":"대통령령","mst":"2","ef_yd":"20261213"}),
    ];
    fs::write(
        &list,
        rows.iter().map(|r| format!("{r}\n")).collect::<String>(),
    )
    .unwrap();
    fs::write(
        corpus.join("web/1_20261213.html"),
        r#"<input id="lsId" value="000001"/><input id="lsNm" value="모법"/><div class="lawcon">
<p class="pty1_p4"><span class="bl"><label>제1조(위임)</label></span> ① 필요한 사항은 대통령령으로 정한다.</p>
<p class="pty1_de2_1">② 제1호부터 제3호까지 적용하고, 제2호도 따로 본다.</p>
<p class="pty1_de2h">1. 첫째</p>
<p class="pty1_de2h">2. 삭제 &lt;2020. 1. 1.&gt;</p>
<p class="pty1_de2h">3. 셋째</p>
<p class="pty1_de2_1">③ “다음 각 호의 구분에 따른 날”은 “접수일”로 본다.</p>
<p class="pty1_de2_1">④ 다음 각 호의 사항을 제출한다. 1. 성명 2. 주소</p>
<p class="pty1_de2_1">⑤ 다음 각 호의 기준을 따른다.</p>
</div>"#,
    )
    .unwrap();
    fs::write(
        corpus.join("web/2_20261213.html"),
        r#"<input id="lsId" value="000002"/><input id="lsNm" value="모법 시행령"/><div class="lawcon">
<p class="pty1_p4"><span class="bl"><label>제1조(목적)</label></span> 이 영은 「모법」에서 위임된 사항을 규정한다.</p>
<p class="pty1_p4"><span class="bl"><label>제2조(세부)</label></span> ① 법 제1조제1항에 따라 국토교통부령으로 정하는 서류를 낸다.</p>
</div>"#,
    )
    .unwrap();
    let g = temp.path().join("graph");
    let c = temp.path().join("check");
    let m = temp.path().join("machine");
    graph::run(&corpus, &list, &g).unwrap();
    check::run(&g, &c).unwrap();
    machine::run(&machine::Args {
        graph: &g,
        corpus: &corpus,
        list: Some(&list),
        old_names: None,
        as_of: "20261213",
        out: &m,
    })
    .unwrap();
    let cf = graph::read_rows(&c.join("faults.jsonl")).unwrap();
    let rti: Vec<_> = cf
        .iter()
        .filter(|r| r["kind"] == "refToInactive" && r["target"] == "KR:act:000001:20261213#1-2-2")
        .collect();
    assert_eq!(rti.len(), 1, "direct refToInactive must fire once: {rti:?}");
    let rti_words = rti[0]["words"].as_str().unwrap();
    let rs = rti[0]["quote_span"][0].as_u64().unwrap() as usize;
    let re = rti[0]["quote_span"][1].as_u64().unwrap() as usize;
    assert_eq!(&rti_words[rs..re], "제2호");

    let mf = graph::read_rows(&m.join("faults.jsonl")).unwrap();
    assert!(
        mf.iter().all(|r| r["kind"] != "delegationGap"),
        "implicit parent fallback must resolve 법 제1조: {mf:?}"
    );
    assert!(
        mf.iter().all(|r| r["kind"] != "basisGap"),
        "decree re-delegation via 에 따라 OO부령 must not fire basisGap: {mf:?}"
    );
    let ml: Vec<_> = mf.iter().filter(|r| r["kind"] == "missingList").collect();
    assert_eq!(
        ml.len(),
        1,
        "only genuine missingList (⑤) should fire: {ml:?}"
    );
    assert_eq!(ml[0]["site"], "KR:act:000001:20261213#1-5");

    let t_title = references::extract(
        "「정보통신망법」 제2조(정의)제1항제3호 및 제87조(단체의 선거운동금지)제1항제1호 내지 제6호",
        "29",
        "2",
    );
    assert_eq!(t_title.len(), 2, "inline title split: {t_title:?}");
    assert_eq!(t_title[0].target.law.as_deref(), Some("정보통신망법"));
    assert_eq!(t_title[0].target.key.as_deref(), Some("2"));
    assert_eq!(t_title[0].target.path.as_deref(), Some("1/3"));
    assert_eq!(t_title[1].target.key.as_deref(), Some("87"));
    assert_eq!(t_title[1].target.path.as_deref(), Some("1/1"));

    let t_gakh = references::extract(
        "⑤ 제12조제19항 각 호(제18호 및 제20호는 제외한다), 같은 조 제22항 각 호",
        "16_2",
        "5",
    );
    assert!(
        t_gakh.iter().all(|c| c.target.key.as_deref() == Some("12")),
        "각 호 qualifier leaked to self: {t_gakh:?}"
    );

    let t_range_q = references::extract(
        "2. 제10조제3항제1호부터 제14호까지(제5호 및 제13호는 제외한다)",
        "200",
        "7/2",
    );
    assert!(
        t_range_q
            .iter()
            .all(|c| c.target.key.as_deref() == Some("10")),
        "range-end qualifier leaked to self: {t_range_q:?}"
    );

    let t_old = references::extract(
        "2. 법(법률 제7293호에 의하여 개정되기 전의 것을 말한다) 제49조의2에 따른 표지",
        "22",
        "0/2",
    );
    assert_eq!(t_old.len(), 1);
    assert_eq!(t_old[0].reason.as_deref(), Some("old_version"));

    let t_self_paren = references::extract(
        "1. 법 제31조의3제1항에 따른 실태조사(제28조의3제2항에 따른 계획 수립은 제외한다)",
        "71",
        "6/1",
    );
    assert_eq!(t_self_paren[0].target.law.as_deref(), Some("법"));
    assert_eq!(t_self_paren[1].target.law, None);

    let t_jung_ho = references::extract(
        "④ 공직자윤리위원회는 제2항 각 호의 조치 중 제3호의 조치는 함께 할 수 있다.",
        "8_2",
        "4",
    );
    assert_eq!(t_jung_ho[1].target.path.as_deref(), Some("2/3"));

    let t_annex_wa = references::extract(
        "1. 별표 2의 제1호가목부터 다목까지와 제2호가목ㆍ나목",
        "31",
        "1/1",
    );
    assert!(
        t_annex_wa
            .iter()
            .all(|c| c.reason.as_deref() == Some("outside_corpus")),
        "까지와 broke annex chain: {t_annex_wa:?}"
    );

    let t_jy_sent = references::extract(
        "「외국인보호규칙」 제49조를 준용한다. 이 경우 “보호외국인”은 “입실외국인”으로, 제42조, 제43조의3제1호가목",
        "9",
        "0",
    );
    assert!(
        t_jy_sent
            .iter()
            .all(|c| c.target.law.as_deref() == Some("외국인보호규칙")),
        "이 경우 junyong broke: {t_jy_sent:?}"
    );

    let known_drug = |n: &str| n == "마약류관리에관한법률";
    let mut sc_drug = references::Scope::default();
    let t_drug = references::extract_scoped(
        "6. 마약류관리에관한법률에 규정된 범죄중 제58조 내지 제62조의 죄",
        "5",
        "1/6",
        &mut sc_drug,
        &known_drug,
    );
    assert_eq!(
        t_drug[0].target.law.as_deref(),
        Some("마약류관리에관한법률")
    );

    assert!(
        machine::expired_hits(
            "다만, 2009년 7월 1일부터 2011년 6월 30일까지 공급되는 조성토지등만 해당한다",
            20261213
        )
        .is_empty()
    );

    assert!(
        machine::expired_hits(
            "2003년 1월 1일부터 2005년 12월 31일까지 농업에 이용된 농지등",
            20261213
        )
        .is_empty()
    );
    assert!(
        machine::expired_hits(
            "러ㆍ일전쟁 개전시부터 1945년 8월 15일까지 일본제국주의를 위하여 행한 친일반민족행위",
            20261213
        )
        .is_empty()
    );

    let sq_parsed = lawgen::parse::parse_html(
        r#"<input id="lsId" value="000311"/><input id="lsNm" value="시험변리사법"/><div class="lawcon">
<p class="pty1_p4"><span class="bl"><label>제6조의21[특허법인(유한)의 회계처리 등]</label></span> ① 첫 항이다.</p>
<p class="pty1_de2_1">② 제1항에 따른다.</p>
</div>"#,
        "법률",
        "11",
        "20261213",
        "11_20261213.html",
    )
    .unwrap();
    assert!(
        sq_parsed
            .nodes
            .iter()
            .any(|n| n["id"] == "KR:act:000311:20261213#6_21-1"),
        "square-bracket article title missed para 1"
    );

    for s in [
        "나. 동표 제3호 가목의 소매점",
        "⑤ 별표 2 제1호가목 및 같은 표 제2호가목을 준용한다.",
        "법 별표 1의 비고 제2호에 따른 근무",
        "2. 「건축법 시행령」 별표 1 제4호 각 목[마목ㆍ거목부터 더목까지 및 러목(안마시술소로 한정한다)은 제외한다]의 시설",
    ] {
        let cs = references::extract(s, "14", "1/1");
        let after_law: Vec<_> = cs.iter().filter(|c| c.target.key.is_some()).collect();
        assert!(
            !after_law.is_empty()
                && after_law
                    .iter()
                    .all(|c| c.reason.as_deref() == Some("outside_corpus")),
            "annex/bracket leaked in `{s}`: {cs:?}"
        );
    }

    let chap_chain = references::extract(
        "가. 「형법」 제2편제1장의 죄, 제2장의 죄, 제39장의 죄, 제122조, 제124조",
        "2",
        "0/1/1",
    );
    assert!(
        chap_chain
            .iter()
            .all(|c| c.target.law.as_deref() == Some("형법")),
        "chapter chain leaked to self: {chap_chain:?}"
    );

    let jy_chain = references::extract(
        "이 경우 「노동조합법」 제3조 중 “단체교섭 또는 쟁의행위”는 “단체교섭”으로, 제4조 본문 중 “쟁의행위”는 “교섭”으로, 제60조제2항부터 제4항까지",
        "17",
        "2",
    );
    assert!(
        jy_chain
            .iter()
            .all(|c| c.target.law.as_deref() == Some("노동조합법")),
        "junyong chain leaked to self: {jy_chain:?}"
    );

    assert_eq!(
        references::normalize_name("선박평형수(船舶平衡水) 관리법"),
        references::normalize_name("선박평형수 관리법")
    );

    let t_jy_first = references::extract(
        "「고등교육법 시행령」 제44조 및 제51조를 준용한다. 이 경우 제44조제2항 중 “A”는 “B”로, 제45조 중 “C”는 “D”로 본다.",
        "14",
        "3",
    );
    assert!(
        t_jy_first
            .iter()
            .all(|c| c.target.law.as_deref() == Some("고등교육법 시행령")),
        "이 경우 first article leaked: {t_jy_first:?}"
    );

    let t_mok_sub = references::extract(
        "3. 제1항제2호가목ㆍ나목ㆍ다목2)(기준치 부적합)ㆍ라목ㆍ바목",
        "14_2",
        "2/3",
    );
    assert!(
        t_mok_sub.iter().all(|c| c
            .target
            .path
            .as_deref()
            .is_some_and(|p| p.starts_with("1/2/"))),
        "다목2) broke mok chain: {t_mok_sub:?}"
    );

    let t_crime_paren = references::extract(
        "가. 「형법」 제2편제38장 절도와 강도의 죄 중 제342조(미수범)의 죄(제333조부터 제341조까지의 미수범만을 말한다) 및 제343조(예비, 음모)의 죄",
        "2",
        "0/3_3/1",
    );
    assert!(
        t_crime_paren
            .iter()
            .all(|c| c.target.law.as_deref() == Some("형법")),
        "의 죄(...) leaked to self: {t_crime_paren:?}"
    );

    let t_chap_gwan = references::extract(
        "① 「형사소송법」 제2편제1장(수사) 중 사법경찰관의 수사에 관한 제198조, 제199조, 제200조",
        "23_2",
        "1",
    );
    assert!(
        t_chap_gwan
            .iter()
            .all(|c| c.target.law.as_deref() == Some("형사소송법")),
        "chapter+관한 leaked: {t_chap_gwan:?}"
    );

    let t_reg = references::extract(
        "② 성과평가규정(같은 규정 제23조부터 제27조까지는 제외한다)을 적용한다.",
        "20",
        "2",
    );
    assert!(
        t_reg
            .iter()
            .all(|c| c.reason.as_deref() == Some("ambiguous")),
        "같은 규정 leaked: {t_reg:?}"
    );

    let t_promulg = references::extract(
        "4. 법 제10699호 국가공무원법 일부개정법률 제4조제1항에 따라",
        "11",
        "1/4",
    );
    assert!(
        t_promulg
            .iter()
            .all(|c| c.reason.as_deref() == Some("old_version")),
        "법 제10699호 leaked: {t_promulg:?}"
    );

    let t_ext_deleg = references::extract(
        "② 「방송법」 제2조제3호가목의 사업자에게 같은 법 제73조제4항에 따라 대통령령으로 정하는 비율의 범위에서",
        "9_3",
        "2",
    );
    assert!(
        t_ext_deleg.iter().all(|c| c.kind != "delegation"),
        "external act 에 따라 대통령령 leaked delegation: {t_ext_deleg:?}"
    );

    let t_kijun = references::extract(
        "라. 상이등급의 결정기준 제5호(제5급)바목 및 제7호(제7급)카목",
        "7",
        "5/1/4",
    );
    assert!(
        t_kijun
            .iter()
            .all(|c| c.reason.as_deref() == Some("outside_corpus")),
        "결정기준 제5호(제5급)바목 leaked: {t_kijun:?}"
    );

    let t_gakho_sayu = references::extract(
        "① 법 제5조 각 호의 사유(제1호의 경우와 제4호의 경우는 제외한다)로",
        "6",
        "1",
    );
    assert!(
        t_gakho_sayu
            .iter()
            .all(|c| c.target.law.as_deref() == Some("법") && c.target.key.as_deref() == Some("5")),
        "각 호의 사유(...) leaked: {t_gakho_sayu:?}"
    );
}

#[test]
fn pass8_fp_regressions() {
    let t_bogo = references::extract(
        "② 「상법」 제522조제1항 및 제527조의5제1항을 준용한다. 이 경우 제522조제1항 중 “회사”는 “조합”으로 보고, 제522조의2제1항제3호 중 “각 회사”는 “각 조합”으로 본다.",
        "112_9",
        "2",
    );
    assert!(
        t_bogo
            .iter()
            .any(|c| c.target.law.as_deref() == Some("상법")
                && c.target.key.as_deref() == Some("522_2")),
        "으로 보고, dropped 상법: {t_bogo:?}"
    );

    let t_title_je = references::extract(
        "다만, 같은 법 제8조제2항에서 준용되는 「민사소송법」 제145조(화해의 권고), 제147조(제출기간의 제한)제2항, 제284조(변론준비절차의 종결)제1항, 제285조(변론준비기일을 종결한 효과) 및 제288조(불요증사실)의 규정을 제외한다.",
        "227",
        "0",
    );
    assert!(
        t_title_je
            .iter()
            .filter(|c| matches!(c.target.key.as_deref(), Some("147" | "284" | "285" | "288")))
            .all(|c| c.target.law.as_deref() == Some("민사소송법")),
        "(제출기간의 제한) dropped 민사소송법: {t_title_je:?}"
    );

    let t_na = references::extract(
        "③ 제1항제2호나 제3호에 따라 환자의 의사를 확인한 담당의사는",
        "17",
        "3",
    );
    assert!(
        t_na.iter()
            .any(|c| c.target.key.as_deref() == Some("17")
                && c.target.path.as_deref() == Some("1/3")),
        "제1항제2호나 제3호 lost 제1항: {t_na:?}"
    );

    assert!(
        machine::expired_hits(
            "다만, 3년이 되는 날이 2018년 4월 1일부터 2019년 6월 30일까지에 해당하는 경우에는 2019년 7월 1일로 한다.",
            20261213
        )
        .is_empty(),
        "date range 까지에 해당 should not flag expired"
    );

    let current = std::collections::BTreeSet::from(["행정안전부".to_owned()]);
    let old = vec![("내무부".to_owned(), "test".to_owned())];
    assert!(
        machine::stale_hits("종전 내무부 소관의 토지로서", &current, &old).is_empty(),
        "종전 내무부 should not flag staleName"
    );
    assert_eq!(
        machine::stale_hits("내무부장관의 승인을 받아", &current, &old).len(),
        1
    );
}

#[test]
fn pass9_fp_regressions() {
    let t_iha = references::extract(
        "③ 경찰관서의 장은 제1항에 따라 「위치정보의 보호 및 이용 등에 관한 법률」 제2조제2호에 따른 개인위치정보(이하 이 항에서 “개인위치정보”라 한다)의 제공을 요청할 경우 같은 조 제8호에 따른 위치정보시스템을 통한 방식으로 요청하여야 한다.",
        "4_3",
        "3",
    );
    assert!(
        t_iha.iter().any(|c| {
            c.target.law.as_deref() == Some("위치정보의 보호 및 이용 등에 관한 법률")
                && c.target.key.as_deref() == Some("2")
                && c.target.path.as_deref() == Some("0/8")
        }),
        "(이하 이 항에서...) broke 같은 조 제8호: {t_iha:?}"
    );

    let t_same_art = references::extract(
        "① 다만, 제46조제7호의 재원은 제4호의 용도에만, 같은 조 제9호의 재원은 제6호의 용도에만, 같은 조 제11호의 재원은 제8호의 용도에만 사용하여야 한다.",
        "47",
        "1",
    );
    assert!(
        t_same_art
            .iter()
            .any(|c| c.target.key.as_deref() == Some("46")
                && c.target.path.as_deref() == Some("0/11")),
        "같은 조 제11호 lost 제46조 after bare 제6호: {t_same_art:?}"
    );

    let t_para_sub = references::extract(
        "② 사업자가 해당 과세기간에 지출한 기부금 및 제5항에 따라 이월된 기부금 중 제1호에 따른 특례기부금은 제2호에 따라 산출한다.",
        "34",
        "2",
    );
    assert!(
        t_para_sub
            .iter()
            .any(|c| c.target.key.as_deref() == Some("34")
                && c.target.path.as_deref() == Some("5/1")
                && c.inherited),
        "제5항 ... 중 제1호 should carry inherited=true for check fallback: {t_para_sub:?}"
    );

    let t_table_ho = references::extract(
        "④ 제1항의 표 제1호의 서류 및 같은 항의 표 제2호부터 제17호까지의 서류를 복사하여",
        "101",
        "4",
    );
    assert!(
        t_table_ho
            .iter()
            .filter(|c| c.evidence.contains("제2호"))
            .all(|c| c.reason.as_deref() == Some("outside_corpus")),
        "같은 항의 표 제2호 should be outside_corpus: {t_table_ho:?}"
    );

    let t_ext_sub = references::extract(
        "④ 산업보건보상정책관은 「고용노동부와 그 소속기관 직제」 제13조제3항제1호부터 제6호까지 중 산업보건에 관한 사항 및 제11호부터 제18호까지의 사항에 관하여 보좌한다.",
        "8",
        "4",
    );
    assert!(
        t_ext_sub.iter().any(|c| {
            c.target.law.as_deref() == Some("고용노동부와 그 소속기관 직제")
                && c.target.key.as_deref() == Some("13")
                && c.target.path.as_deref() == Some("3/11")
        }),
        "external sub-range after 및 lost 직제: {t_ext_sub:?}"
    );

    let current = std::collections::BTreeSet::from(["국토교통부".to_owned()]);
    let old = vec![("건설교통부".to_owned(), "test".to_owned())];
    assert!(
        machine::stale_hits(
            "건설교통부령 제488호 도시공원법시행규칙 전부개정령의 시행일",
            &current,
            &old
        )
        .is_empty(),
        "historical promulgation 건설교통부령 제488호 should not flag staleName"
    );
}

#[test]
fn pass10_fp_regressions() {
    let t_hs = references::extract(
        "3. 홍합(영 별표 15 품목번호 제1605539000호의 홍합으로 한정한다)",
        "3",
        "1/3",
    );
    assert!(
        t_hs.iter()
            .filter(|c| c.evidence.contains("1605539000"))
            .all(|c| c.reason.as_deref() == Some("outside_corpus")),
        "HS tariff code should be outside_corpus: {t_hs:?}"
    );

    let t_form_guide = references::extract(
        "「특허법 시행규칙」 별지 제32호서식의 기재요령 제9호라목(2) 및 같은 호 마목에 따른",
        "3",
        "3/5/2",
    );
    assert!(
        t_form_guide
            .iter()
            .filter(|c| c.evidence.contains("제9호"))
            .all(|c| c.reason.as_deref() == Some("outside_corpus")),
        "기재요령 제9호라목 should be outside_corpus: {t_form_guide:?}"
    );

    let t_art_para = references::extract(
        "④ 제8조 및 제1항부터 제3항까지의 규정과 관련한 분쟁에서",
        "9",
        "4",
    );
    assert!(
        t_art_para
            .iter()
            .any(|c| c.evidence.contains("제1항") && c.inherited),
        "제8조 및 제1항부터 제3항까지 should mark inherited=true: {t_art_para:?}"
    );

    assert!(
        machine::expired_hits(
            "2010년 12월 31일까지 「수산업협동조합의 부실예방 및 구조개선에 관한 법률」 제7조제1항제3호에 따라 자금을 지원(무이자로 대출받아 예치하는 지원을 말한다)받은 경우로서",
            20261213
        )
        .is_empty(),
        "지원(...)받은 경우 should not flag expired"
    );
    assert!(
        machine::expired_hits(
            "2008년 1월 1일부터 2008년 12월 31일까지 취득 및 임대하는 매입임대주택으로서",
            20261213
        )
        .is_empty(),
        "closed historical cohort range should not flag expired"
    );
}

#[test]
fn pass11_fp_regressions() {
    let t_compliance = references::extract(
        "우편관서는 취급 중인 우편물이 이 법 또는 대통령령으로 정한 규정을 위반하였을 때에는",
        "29",
        "0",
    );
    assert!(
        t_compliance.iter().all(|c| c.kind != "delegation"),
        "이 법 또는 대통령령으로 정한 규정 should not emit delegation: {t_compliance:?}"
    );

    let t_special_ord = references::extract(
        "「지방자치법」 제49조제7항에도 불구하고 같은 항에서 대통령령으로 정하도록 한 사항은 통합특별시조례로 정할 수 있다.",
        "31",
        "0",
    );
    assert!(
        t_special_ord.iter().all(|c| c.kind != "delegation"),
        "같은 항에서 대통령령으로 정하도록 한 사항 should not emit delegation: {t_special_ord:?}"
    );

    let t_overview = references::extract(
        "3. 제51조부터 제67조까지, 제67조의2 및 제68조부터 제77조까지의 규정에 따라 대통령령 또는 재정경제부령으로 정하는 세율",
        "49",
        "0/3",
    );
    assert!(
        t_overview.iter().all(|c| c.kind != "delegation"),
        "overview list citing other articles' delegations should not emit delegation: {t_overview:?}"
    );

    let t_gloss_scope = references::extract(
        "⑥ 법 제48조의4제1항에 따라 노무제공플랫폼사업자(「고용보험법」 제77조의7제1항에 따른 노무제공플랫폼사업자를 말한다. 이하 같다)가 같은 항 제2호에 따른 신고를",
        "7",
        "6",
    );
    assert!(
        t_gloss_scope.iter().any(|c| {
            c.target.law.as_deref() == Some("법")
                && c.target.key.as_deref() == Some("48_4")
                && c.target.path.as_deref() == Some("1/2")
        }),
        "inline gloss paren leaked into outer 같은 항 제2호: {t_gloss_scope:?}"
    );

    let t_kijun_jung = references::extract(
        "가. 중등학교의 정교사(2급) 자격기준 중 제1호ㆍ제2호ㆍ제4호ㆍ제5호 또는 제7호에 해당하는 사람",
        "45",
        "1/1/1",
    );
    assert!(
        t_kijun_jung
            .iter()
            .all(|c| c.reason.as_deref() == Some("outside_corpus")),
        "자격기준 중 제1호..제7호 should be outside_corpus: {t_kijun_jung:?}"
    );
}

#[test]
fn pass12_fp_regressions() {
    let t_daman_ext = references::extract(
        "5. 「형법」 제2편제25장 상해와 폭행의 죄 중 제258조(중상해) 및 제262조(폭행치사상)의 죄. 다만, 제262조(폭행치사상)의 죄의 경우 중상해에 이른 경우에 한정한다.",
        "2",
        "0/5",
    );
    assert!(
        t_daman_ext
            .iter()
            .filter(|c| c.target.key.as_deref() == Some("262"))
            .all(|c| c.target.law.as_deref() == Some("형법")),
        "다만, 제262조 lost 형법: {t_daman_ext:?}"
    );

    let t_same_act = references::extract(
        "① 군검사가 「군사법원법」 제131조와 「군검찰사무 운영규정」 제14조에 따라 피고인과 같은 법 제63조에 정해진 사람 외의 사람과의 접견 금지",
        "55",
        "1",
    );
    assert!(
        t_same_act
            .iter()
            .any(|c| c.target.law.as_deref() == Some("군사법원법")
                && c.target.key.as_deref() == Some("63")),
        "같은 법 bound to 운영규정 instead of 군사법원법: {t_same_act:?}"
    );

    let t_hanja_iha = references::extract(
        "1. 귀속재산처리법(以下 法이라 略稱한다) 제8조제1항제1호에 규정된 기업체",
        "3",
        "0/1",
    );
    assert!(
        t_hanja_iha
            .iter()
            .any(|c| c.target.law.as_deref() == Some("귀속재산처리법")
                && c.target.key.as_deref() == Some("8")),
        "(以下 ...) broke bare_name: {t_hanja_iha:?}"
    );

    let t_daman_ho = references::extract(
        "② 제1항제8호 및 제9호의 위원은 금융위원회가 위촉한다. 다만, 제9호의 위원은 합의하여 위촉한다.",
        "11",
        "2",
    );
    assert!(
        t_daman_ho
            .iter()
            .filter(|c| c.evidence == "제9호")
            .all(|c| c.target.path.as_deref() == Some("1/9")),
        "다만, 제9호 lost 제1항: {t_daman_ho:?}"
    );

    let t_annex_paren = references::extract(
        "5. 별표 9의 각 수당(제1호가목의 수당, 같은 호 나목의 수당은 제외한다)과 같은 표 제11호가목의 수당",
        "19",
        "3/5",
    );
    assert!(
        t_annex_paren
            .iter()
            .all(|c| c.reason.as_deref() == Some("outside_corpus")),
        "별표 9의 각 수당(...) leaked to self: {t_annex_paren:?}"
    );

    let t_mok_wa = references::extract(
        "라. 제1호부터 제4호까지와 가목부터 다목까지에 규정된 물품",
        "11",
        "1/5/4",
    );
    assert!(
        t_mok_wa
            .iter()
            .any(|c| c.evidence.contains("가목") && c.inherited),
        "제4호까지와 가목부터 다목까지 should mark inherited=true: {t_mok_wa:?}"
    );
}

#[test]
fn pass13_fp_regressions() {
    let t_gyujung = references::extract(
        "② 「군인의 지위 및 복무에 관한 기본법 시행령」 제10조, 제10조의2 및 제11조부터 제13조까지의 규정(제12조제1항제1호, 같은 조 제12항 및 제13조제3항은 제외한다)을 준용한다.",
        "54",
        "2",
    );
    assert!(
        t_gyujung
            .iter()
            .filter(|c| c.evidence.contains("제12항"))
            .all(|c| c.target.law.as_deref() == Some("군인의 지위 및 복무에 관한 기본법 시행령")),
        "의 규정(...) lost external law: {t_gyujung:?}"
    );

    let t_sahang = references::extract(
        "⑥ 연장등록출원서에 적혀 있는 사항 중 제1항제3호부터 제6호까지의 사항(제3호 중 연장대상특허권의 특허번호는 제외한다)에 대하여 보정할 수 있다.",
        "90",
        "6",
    );
    assert!(
        t_sahang
            .iter()
            .filter(|c| c.evidence == "제3호")
            .all(|c| c.target.path.as_deref() == Some("1/3")),
        "의 사항(...) lost 제1항: {t_sahang:?}"
    );

    let t_junyong_paren = references::extract(
        "4. 「상법」 제354조제1항(제189조제9항에서 준용하는 경우를 포함한다. 이하 이 조에서 같다)에 따라",
        "237",
        "8/4",
    );
    assert!(
        t_junyong_paren.iter().any(|c| c.inherited
            && c.target.key.as_deref() == Some("189")
            && c.target.path.as_deref() == Some("9")),
        "(제189조제9항에서 준용하는 경우) should mark inherited=true: {t_junyong_paren:?}"
    );

    let t_gijae = references::extract(
        "13. 별지 제8호서식의 기재방법 제9호사목에 따른 파일 형식",
        "24",
        "1/13",
    );
    assert!(
        t_gijae
            .iter()
            .all(|c| c.reason.as_deref() == Some("outside_corpus")),
        "기재방법 제9호사목 should be outside_corpus: {t_gijae:?}"
    );
}

#[test]
fn pass14_fp_regressions() {
    let t_joejung = references::extract(
        "1. 「형법」 제2편중 제38장 절도와 강도의 죄중 제329조 내지 제331조, 제333조 내지 제341조, 제342조",
        "5",
        "1/1",
    );
    assert!(
        t_joejung
            .iter()
            .filter(|c| c.target.key.as_deref() == Some("342"))
            .all(|c| c.target.law.as_deref() == Some("형법")),
        "죄중 broke 형법 chain: {t_joejung:?}"
    );

    let t_or_ho = references::extract(
        "② 「신용정보의 이용 및 보호에 관한 법률」 제2조제8호의2에 따른 개인사업자신용평가업 또는 제8호의3에 따른 기업신용조회업",
        "25",
        "2",
    );
    assert!(
        t_or_ho.iter().any(|c| {
            c.target.law.as_deref() == Some("신용정보의 이용 및 보호에 관한 법률")
                && c.target.key.as_deref() == Some("2")
                && c.target.path.as_deref() == Some("0/8_3")
        }),
        "에 따른 ... 또는 제8호의3 lost external law: {t_or_ho:?}"
    );

    let t_hang_pyo = references::extract(
        "③ 같은 항 표 제4호ㆍ제5호ㆍ제7호 및 제8호에서 정하는 서류",
        "9",
        "3",
    );
    assert!(
        t_hang_pyo
            .iter()
            .filter(|c| c.evidence.contains("제8호"))
            .all(|c| c.reason.as_deref() == Some("outside_corpus")),
        "같은 항 표 제8호 should be outside_corpus: {t_hang_pyo:?}"
    );

    let t_viol_deleg = references::extract(
        "9의2. 제27조의2제1항을 위반하여 총리령으로 정하는 내용을 소비자에게 통지하지 아니한 자",
        "53",
        "4/9_2",
    );
    assert!(
        t_viol_deleg.iter().all(|c| c.kind != "delegation"),
        "제27조의2제1항을 위반하여 총리령으로 정하는 should not emit delegation: {t_viol_deleg:?}"
    );
}

#[test]
fn pass15_fp_regressions() {
    let t_no_je = references::extract(
        "② 법 68조제6항에 따른 참가압류재산 매각처분의 통지는 별지 제58호서식에 따른다.",
        "46",
        "2",
    );
    assert!(
        t_no_je.iter().any(|c| {
            c.target.law.as_deref() == Some("법")
                && c.target.key.as_deref() == Some("68")
                && c.target.path.as_deref() == Some("6")
        }),
        "법 68조제6항 should bind to 법 제68조제6항: {t_no_je:?}"
    );

    let t_roman = references::extract(
        "다만, 경찰청장이 별표 6 Ⅰ. 제1호타목에 따른 가변형 속도제한표지로",
        "19",
        "2",
    );
    assert!(
        t_roman
            .iter()
            .filter(|c| c.evidence.contains("제1호"))
            .all(|c| c.reason.as_deref() == Some("outside_corpus")),
        "별표 6 Ⅰ. 제1호타목 should be outside_corpus: {t_roman:?}"
    );

    let t_gloss_hanjeong = references::extract(
        "4. 「임업 및 산촌 진흥촉진에 관한 법률 시행령」 제2조제1호에 따른 임업인(「산림자원의 조성 및 관리에 관한 법률」 제13조제4항에 따라 산림을 경영하고 있는 자만 해당한다), 같은 조 제2호 및 제3호",
        "14",
        "1/4",
    );
    assert!(
        t_gloss_hanjeong
            .iter()
            .filter(|c| c.evidence.contains("제3호"))
            .all(
                |c| c.target.law.as_deref() == Some("임업 및 산촌 진흥촉진에 관한 법률 시행령")
                    && c.target.key.as_deref() == Some("2")
            ),
        "inline 만 해당한다 gloss leaked into 같은 조 제3호: {t_gloss_hanjeong:?}"
    );

    let current = std::collections::BTreeSet::from(["산업통상부".to_owned()]);
    let old = vec![("통상산업부".to_owned(), "test".to_owned())];
    assert!(
        machine::stale_hits(
            "① 종전의 법(법률 제5355호 상표법중개정법률로 개정되기 전의 것을 말한다) 제10조제1항에 따른 통상산업부령으로 정하는",
            &current,
            &old
        )
        .is_empty(),
        "historical 개정법률 통상산업부령 should not flag staleName"
    );
}

#[test]
fn pass16_fp_regressions() {
    let known = |name: &str| name == "형법";
    let mut scope = references::Scope::default();
    let t_bare_chap = references::extract_scoped(
        "1. 형법 제2편중 제1장 내란의 죄, 제32장 강간과 추행의 죄중 제297조 내지 제301조의2, 제305조의 죄",
        "5",
        "1/1",
        &mut scope,
        &known,
    );
    assert!(
        t_bare_chap
            .iter()
            .filter(|c| c.target.key.as_deref() == Some("305"))
            .all(|c| c.target.law.as_deref() == Some("형법")),
        "bare 형법 제2편중 lost 형법 on 제305조: {t_bare_chap:?}"
    );

    let t_paren_iso = references::extract(
        "6. 「산업집적활성화 및 공장설립에 관한 법률」 제28조의4에 따라 분양받은 입주자(「중소기업기본법」 제2조에 따른 중소기업을 영위하는 자로 한정한다)로서 같은 법 제28조의5제1항제1호",
        "102",
        "8/6",
    );
    assert!(
        t_paren_iso
            .iter()
            .filter(|c| c.target.key.as_deref() == Some("28_5"))
            .all(|c| c.target.law.as_deref() == Some("산업집적활성화 및 공장설립에 관한 법률")),
        "paren aside leaked 중소기업기본법 into outer 같은 법: {t_paren_iso:?}"
    );

    let t_eseo_range = references::extract(
        "7의3. “복합용지”란 제7호의2, 제8호, 제9호나목에서 마목까지의 시설을 말한다.",
        "2",
        "0/7_3",
    );
    assert!(
        t_eseo_range.iter().any(|c| {
            c.target.path.as_deref() == Some("0/9/2")
                && c.range_end.as_ref().and_then(|r| r.path.as_deref()) == Some("0/9/5")
        }),
        "제9호나목에서 마목까지 should parse as range 0/9/2..0/9/5: {t_eseo_range:?}"
    );

    let t_geona = references::extract(
        "② 위원은 정당에 가입하거나 제6조제4항제2호 또는 제3호의 직에 취임 또는 임용되거나 제4호에 해당하게 된 때에는 당연히 퇴직된다.",
        "7",
        "2",
    );
    assert!(
        t_geona.iter().any(|c| {
            c.target.key.as_deref() == Some("6")
                && c.target.path.as_deref() == Some("4/4")
                && c.inherited
        }),
        "제6조제4항... 임용되거나 제4호 should carry 제6조제4항: {t_geona:?}"
    );
}

#[test]
fn pass17_fp_regressions() {
    let t_dong_rule = references::extract(
        "「국민건강보험 요양급여의 기준에 관한 규칙」 제8조제2항에 따른 결정은 동 규칙 제13조제2항 및 제4항에 따른다.",
        "10_2",
        "0",
    );
    assert!(
        t_dong_rule
            .iter()
            .filter(|c| c.target.key.as_deref() == Some("13"))
            .all(|c| c.target.law.as_deref() == Some("국민건강보험 요양급여의 기준에 관한 규칙")),
        "동 규칙 제13조제4항 leaked to self: {t_dong_rule:?}"
    );

    let t_para_carry = references::extract(
        "① 보건복지부장관은 제3조제3항 및 제4항에 따른 평가 및 제5항에 따른 현지조사 업무를 위탁할 수 있다.",
        "7",
        "1",
    );
    assert!(
        t_para_carry.iter().any(|c| {
            c.target.key.as_deref() == Some("3")
                && c.target.path.as_deref() == Some("5")
                && c.inherited
        }),
        "제3조제4항에 따른 평가 및 제5항 lost 제3조: {t_para_carry:?}"
    );

    let t_hadoe = references::extract(
        "2. 다만, 법 제5조제1항에 따른 변경지정은 제외하되, 제1호에 따른 경미한 변경지정은 포함한다.",
        "50",
        "1/2",
    );
    assert!(
        t_hadoe
            .iter()
            .filter(|c| c.evidence == "제1호")
            .all(|c| c.target.law.is_none() && c.target.key.as_deref() == Some("50")),
        "제외하되, 제1호 leaked into 법 제5조: {t_hadoe:?}"
    );
}

#[test]
fn pass18_fp_regressions() {
    let known_notary = |n: &str| n == "공증인법";
    let mut sc = references::Scope::default();
    let t_notary = references::extract_scoped(
        "이 규칙은 공증인법 (이하“법”이라한다) 제10조제2항에 따른 공증인의 정원을 정한다.",
        "1",
        "0",
        &mut sc,
        &known_notary,
    );
    assert!(
        t_notary.iter().any(|c| {
            c.target.law.as_deref() == Some("공증인법")
                && c.target.key.as_deref() == Some("10")
                && c.target.path.as_deref() == Some("2")
        }),
        "공증인법 (이하...) 제10조제2항 leaked to self: {t_notary:?}"
    );

    let t_mofa = references::extract(
        "③ 해외안전기획관은 「외교부와 그 소속기관 직제」 제24조의2제3항제6호부터 제10호까지의 규정 및 제12호의 사항에 관하여 보좌한다.",
        "20_2",
        "3",
    );
    assert!(
        t_mofa.iter().any(|c| {
            c.target.law.as_deref() == Some("외교부와 그 소속기관 직제")
                && c.target.key.as_deref() == Some("24_2")
                && c.target.path.as_deref() == Some("3/12")
        }),
        "까지의 규정 및 제12호 lost external law/article/para: {t_mofa:?}"
    );

    let t_rcep = references::extract(
        "21. 「역내포괄적경제동반자협정」 제2.6조제3항에 따른 원산지결정기준의 특례: 별표 15의7",
        "4",
        "0/21",
    );
    assert!(
        t_rcep
            .iter()
            .all(|c| c.reason.as_deref() == Some("outside_corpus")),
        "treaty decimal article 제2.6조제3항 leaked 제3항 to self: {t_rcep:?}"
    );

    assert!(
        machine::expired_hits(
            "④ 2015년 12월 31일까지 대통령령으로 정하는 에너지신기술중소기업(이하 “에너지신기술중소기업”이라 한다)에 해당하는 경우에는 세액을 감면한다.",
            20261213
        )
        .is_empty(),
        "eligibility condition 까지 ...에 해당하는 경우 must not flag expired"
    );
    assert_eq!(
        machine::expired_hits(
            "제41조 적용시한에 따른 재평가신고는 2000년 12월 31일까지 하여야 한다.",
            20261213
        )
        .len(),
        1
    );
}

#[test]
fn pass19_fp_regressions() {
    let t_col = references::extract(
        "①「위험물안전관리법 시행령」(이하 “영”이라 한다) 별표 1 제1류의 품명란 제10호에서 정하는 것",
        "3",
        "1",
    );
    assert!(
        t_col
            .iter()
            .filter(|c| c.evidence.contains("제10호"))
            .all(|c| c.reason.as_deref() == Some("outside_corpus")),
        "품명란 제10호 leaked to self: {t_col:?}"
    );

    let t_bigo = references::extract(
        "1) 「주류 면허 등에 관한 법률 시행령」 별표 1 제4호의 비고 제1호가목부터 다목까지의 규정에 따라 판매하는 경우",
        "5",
        "1/2/7/1",
    );
    assert!(
        t_bigo
            .iter()
            .filter(|c| c.target.key.is_some())
            .all(|c| c.reason.as_deref() == Some("outside_corpus")),
        "별표 1 제4호의 비고 제1호가목 leaked to self: {t_bigo:?}"
    );

    let t_same_para = references::extract(
        "가. 법 제71조제1항제1호에 따른 휴직 중 「공무원 재해보상법」에 따른 공무상 질병이나 부상으로 인한 휴직과 같은 항 제3호ㆍ제5호ㆍ제6호 또는 같은 조 제2항제1호에 따른 휴직",
        "14",
        "4/1/1",
    );
    for ho in ["1/3", "1/5", "1/6"] {
        assert!(
            t_same_para.iter().any(|c| {
                c.target.law.as_deref() == Some("법")
                    && c.target.key.as_deref() == Some("71")
                    && c.target.path.as_deref() == Some(ho)
            }),
            "같은 항 제3호ㆍ제5호ㆍ제6호 lost 법 제71조제1항 ({ho}): {t_same_para:?}"
        );
    }
}

#[test]
fn pass20_fp_regressions() {
    let t_ran = references::extract(
        "② 영 별표 4의2의 기술사 응시자격란 제8호ㆍ제9호에서 정하는 교육훈련기관",
        "10_2",
        "2",
    );
    assert!(
        t_ran
            .iter()
            .filter(|c| c.evidence.contains("제8호") || c.evidence.contains("제9호"))
            .all(|c| c.reason.as_deref() == Some("outside_corpus")),
        "응시자격란 제8호ㆍ제9호 leaked to self: {t_ran:?}"
    );

    let t_missing_comma = references::extract(
        "⑥ 「전자상거래 등에서의 소비자보호에 관한 법률」 제31조, 제32조 제40조, 제41조 및 제44조를 준용한다.",
        "36",
        "6",
    );
    assert!(
        t_missing_comma
            .iter()
            .filter(|c| matches!(c.target.key.as_deref(), Some("40" | "41" | "44")))
            .all(|c| c.target.law.as_deref() == Some("전자상거래 등에서의 소비자보호에 관한 법률")),
        "제32조 제40조 missing-comma leaked to self: {t_missing_comma:?}"
    );

    let t_pure_ho = references::extract(
        "11. 제4조제1항 또는 제1호부터 제10호까지의 규정에서 금지한 행위",
        "3",
        "0/11",
    );
    assert!(
        t_pure_ho
            .iter()
            .any(|c| c.evidence.contains("제1호부터 제10호") && c.inherited),
        "제4조제1항 또는 제1호부터 제10호 should be marked inherited: {t_pure_ho:?}"
    );

    let temp = Temp::new("pass20_scoped_alias_and_para_lead");
    let corpus = temp.path().join("corpus");
    fs::create_dir_all(corpus.join("web")).unwrap();
    let list = corpus.join("laws.jsonl");
    let rows = [
        json!({"법령명":"축산시험법","법령구분":"법률","mst":"1","ef_yd":"20261213"}),
        json!({"법령명":"친환경시험법","법령구분":"법률","mst":"2","ef_yd":"20261213"}),
        json!({"법령명":"축산시험법 시행령","법령구분":"대통령령","mst":"3","ef_yd":"20261213"}),
    ];
    fs::write(
        &list,
        rows.iter().map(|r| format!("{r}\n")).collect::<String>(),
    )
    .unwrap();
    fs::write(
        corpus.join("web/1_20261213.html"),
        r#"<input id="lsId" value="000001"/><input id="lsNm" value="축산시험법"/><div class="lawcon"><p class="pty1_p4"><span class="bl"><label>제1조</label></span> 본문</p></div>"#,
    )
    .unwrap();
    fs::write(
        corpus.join("web/2_20261213.html"),
        r#"<input id="lsId" value="000002"/><input id="lsNm" value="친환경시험법"/><div class="lawcon"><p class="pty1_p4"><span class="bl"><label>제27조</label></span> ① 본문</p><p class="pty1_de2h">4. 인증 결과 보고</p></div>"#,
    )
    .unwrap();
    fs::write(
        corpus.join("web/3_20261213.html"),
        r#"<input id="lsId" value="000003"/><input id="lsNm" value="축산시험법 시행령"/><div class="lawcon">
<p class="pty1_p4"><span class="bl"><label>제1조</label></span> 이 영은 「축산시험법」(이하 “법”이라 한다)의 시행을 정한다.</p>
<p class="pty1_p4"><span class="bl"><label>제26조</label></span> ① 다음 각 호의 권한을 위임한다.</p>
<p class="pty1_de2h">11. 준용 권한</p>
<p class="pty1_de3">가. 「친환경시험법」(이하 이 호에서 “법”이라 한다) 제27조제1항제4호</p>
<p class="pty1_de3">마. 법 제27조제1항제4호에 따른 보고</p>
<p class="pty1_p4"><span class="bl"><label>제28조</label></span> ③ 정원은 다음 각 호와 같다.</p>
<p class="pty1_de2h">1. 갑</p><p class="pty1_de2h">2. 을</p><p class="pty1_de2h">3. 병</p><p class="pty1_de2h">4. 정</p>
<p class="pty1_de2_1">④ 제3항의 규정에 의하여 장관이 제2호 내지 제4호에 관한 사항을 정한다.</p>
</div>"#,
    )
    .unwrap();
    let g = temp.path().join("graph");
    let c = temp.path().join("check");
    graph::run(&corpus, &list, &g).unwrap();
    check::run(&g, &c).unwrap();
    let cf = graph::read_rows(&c.join("faults.jsonl")).unwrap();
    let ref_faults: Vec<_> = cf.iter().filter(|f| f["family"] == "reference").collect();
    assert!(
        ref_faults.is_empty(),
        "scoped alias and para_lead must yield 0 reference faults: {ref_faults:?}"
    );
}

#[test]
fn pass21_fp_regressions() {
    assert_eq!(
        machine::text_authority_words(
            "7. 그 밖에 시장등의 활성화를 위하여 중소벤처기업부령 또는 지방자치단체의 조례로 정하는 용도를 위한 장소"
        ),
        vec!["부령"]
    );

    let known_tr = |n: &str| n == "특례규정";
    let mut sc = references::Scope::default();
    let t_tr = references::extract_scoped(
        "② 특례규정 제17조제3항에 따라 낙찰정보 등을 공개하지 아니할 수 있는 경우",
        "4",
        "2",
        &mut sc,
        &known_tr,
    );
    assert!(
        t_tr.iter().any(|c| {
            c.target.law.as_deref() == Some("특례규정")
                && c.target.key.as_deref() == Some("17")
                && c.target.path.as_deref() == Some("3")
        }),
        "known alias 특례규정 leaked to self: {t_tr:?}"
    );

    let t_old_ctx = references::extract(
        "11. 종전의 「민간임대주택에 관한 특별법」(법률 제17482호에 따라 개정되기 전의 것을 말한다. 이하 이 조에서 같다) 제2조제5호의 장기일반민간임대주택 또는 제2조제6호의 단기민간임대주택",
        "6",
        "1/11",
    );
    assert!(
        t_old_ctx
            .iter()
            .filter(|c| c.evidence == "제2조제6호")
            .all(|c| c.reason.as_deref() == Some("old_version")),
        "제2조제6호 after 개정되기 전의 것을 말한다 must be old_version: {t_old_ctx:?}"
    );

    let t_typo = references::extract(
        "3. 법 제112호제10항제4호에서 제6호까지의 규정에 해당하는 자 또는 기관(제6호의 경우 위원회를 말한다)",
        "165",
        "0/3",
    );
    assert!(
        t_typo
            .iter()
            .filter(|c| c.evidence == "제6호")
            .all(|c| c.target.law.is_some() || c.reason.is_some()),
        "법 제112호제10항 ... (제6호) leaked to self: {t_typo:?}"
    );

    let current = std::collections::BTreeSet::from(["고용노동부".to_owned()]);
    let old = vec![("보건사회부".to_owned(), "test".to_owned())];
    assert!(
        machine::stale_hits(
            "고용노동부(1981년 4월 7일 이전의 노동청 및 1963년 8월 31일 이전의 보건사회부 노동국을 포함한다)",
            &current,
            &old,
        )
        .is_empty(),
        "1963년 이전의 보건사회부 must not flag staleName"
    );
}

#[test]
fn pass22_fp_regressions() {
    let t_or_self = references::extract(
        "국토교통부장관은 법 제16조제3항 각 호, 법 제17조제3항 또는 제20조제2항 중 어느 하나에 해당하여 회수하는 경우",
        "18",
        "0",
    );
    assert!(
        t_or_self
            .iter()
            .any(|c| c.evidence == "제20조제2항" && c.inherited),
        "법 제17조제3항 또는 제20조제2항 must mark 제20조제2항 inherited for self-fallback: {t_or_self:?}"
    );

    let t_mok_anaphora = references::extract(
        "나. 제1호바목, 아목, 차목, 카목 및 파목의 서류. 다만, 새로 편입되는 산지의 면적이 660제곱미터 미만인 경우에는 차목 및 카목의 서류를 제출하지 않는다.",
        "10",
        "2/2/2",
    );
    let proviso_cha: Vec<_> = t_mok_anaphora
        .iter()
        .filter(|c| c.span[0] > 80 && (c.evidence == "차목" || c.evidence == "카목"))
        .collect();
    assert_eq!(
        proviso_cha.len(),
        2,
        "expected proviso 차목 and 카목: {t_mok_anaphora:?}"
    );
    assert!(
        proviso_cha.iter().all(|c| {
            c.target
                .path
                .as_deref()
                .is_some_and(|p| p.starts_with("2/1/"))
        }),
        "proviso 차목 및 카목 must resolve to 2/1/10..11 via seen_ho_mok: {proviso_cha:?}"
    );
}

#[test]
fn audit_b_level_slip_rel_and_witness_soundness() {
    // Positive controls (omitted/spurious paragraph or single-segment para<->item swap)
    assert!(check::level_slip_rel("0/2/3", "1/2/3"));
    assert!(check::level_slip_rel("0/5", "1/5"));
    assert!(check::level_slip_rel("0/1/3", "1/1/3"));
    assert!(check::level_slip_rel("0/3", "1/3"));
    assert!(check::level_slip_rel("1", "0/1"));
    assert!(check::level_slip_rel("0/1", "1"));
    assert!(check::level_slip_rel("1/2", "0/2"));

    // Negative controls (all 4 COS Audit B P0-02 counterexamples + reflexivity)
    assert!(!check::level_slip_rel("1/2", "1/3"));
    assert!(!check::level_slip_rel("0/2/3", "1/3"));
    assert!(!check::level_slip_rel("0/5", "1/5/5"));
    assert!(!check::level_slip_rel("5/1", "1"));
    assert!(!check::level_slip_rel("1/2", "1/2"));
    assert!(!check::level_slip_rel("", "0/1"));
    assert!(!check::level_slip_rel("0", "0/0"));

    // Section witness selection: must pick exact omitted-paragraph witness over bogus suffix matches
    let sec = check::Section {
        id: "KR:act:000001:20260101#6".to_owned(),
        key: "6".to_owned(),
        status: "inForce".to_owned(),
        subs: vec![
            ("1".to_owned(), "inForce".to_owned()),
            ("1/3".to_owned(), "inForce".to_owned()),
            ("1/2/3".to_owned(), "inForce".to_owned()),
            ("1/1/3".to_owned(), "inForce".to_owned()),
            ("1/5/5".to_owned(), "inForce".to_owned()),
            ("1/5".to_owned(), "inForce".to_owned()),
            ("3".to_owned(), "inForce".to_owned()),
        ],
    };
    assert_eq!(
        check::level_slip_fits(&sec, "0/2/3").as_deref(),
        Some("1/2/3")
    );
    assert_eq!(check::level_slip_fits(&sec, "0/5").as_deref(), Some("1/5"));
    assert_eq!(
        check::level_slip_fits(&sec, "0/1/3").as_deref(),
        Some("1/1/3")
    );
    // Even though "3" exists, omitted-paragraph "1/3" must be preferred over "3"
    assert_eq!(check::level_slip_fits(&sec, "0/3").as_deref(), Some("1/3"));
    // Deleted-para reference "5/1" must NOT produce bogus wrongLevel("1")
    assert_eq!(check::level_slip_fits(&sec, "5/1"), None);
    // Unrelated sibling "1/2" must NOT match "1/3"
    assert_eq!(check::level_slip_fits(&sec, "1/2"), None);
}

#[test]
fn audit_b_krlaw_label_key_whitespace_and_symmetric_both_filter() {
    // P1-03: space between article and paragraph must not drop paragraph
    assert_eq!(
        krlaw::label_key("제6조의2 제1항"),
        Some(("6_2".to_owned(), Some("1".to_owned())))
    );
    assert_eq!(
        krlaw::label_key("제6조 제2항제3호"),
        Some(("6".to_owned(), Some("2".to_owned())))
    );
    assert_eq!(
        krlaw::label_key("제6조의2제1항"),
        Some(("6_2".to_owned(), Some("1".to_owned())))
    );

    // P1-02: wrongLevel / non-act faults must NOT match as `both` in krlaw::run
    let tmp = Temp::new("krlaw_p102");
    let graph_dir = tmp.path().join("graph");
    let results_dir = tmp.path().join("results");
    let out_dir = tmp.path().join("out");
    let act_dir = graph_dir.join("000001").join("100000_20260101");
    let dec_dir = graph_dir.join("000002").join("100001_20260101");
    fs::create_dir_all(&act_dir).unwrap();
    fs::create_dir_all(&dec_dir).unwrap();
    fs::create_dir_all(&results_dir).unwrap();
    fs::write(
        graph_dir.join("laws.jsonl"),
        concat!(
            "{\"id\":\"KR:act:000001:20260101\",\"law_id\":\"000001\",\"law_name\":\"시험법\",\"kind\":\"법률\",\"mst\":\"100000\",\"ef_yd\":\"20260101\"}\n",
            "{\"id\":\"KR:decree:000002:20260101\",\"law_id\":\"000002\",\"law_name\":\"시험법 시행령\",\"kind\":\"대통령령\",\"mst\":\"100001\",\"ef_yd\":\"20260101\"}\n"
        ),
    )
    .unwrap();
    fs::write(act_dir.join("unresolved.jsonl"), "").unwrap();
    fs::write(dec_dir.join("unresolved.jsonl"), "").unwrap();
    // Fault 1: wrongLevel on act (must NOT match KrLaw `both`!)
    // Fault 2: danglingRef on decree (non-act, must NOT match KrLaw `both`!)
    // Fault 3: danglingRef on act (SHOULD match KrLaw `both`!)
    fs::write(
        results_dir.join("faults.jsonl"),
        concat!(
            "{\"id\":\"f_wl\",\"family\":\"reference\",\"kind\":\"wrongLevel\",\"law_kind\":\"법률\",\"law_name\":\"시험법\",\"site\":\"KR:act:000001:20260101#1-1\",\"target\":\"KR:act:000001:20260101#2-0-1\",\"words\":\"제2조제1호\"}\n",
            "{\"id\":\"f_dec\",\"family\":\"reference\",\"kind\":\"danglingRef\",\"law_kind\":\"대통령령\",\"law_name\":\"시험법 시행령\",\"site\":\"KR:decree:000002:20260101#3-1\",\"target\":\"KR:act:000001:20260101#9\",\"words\":\"법 제9조\"}\n",
            "{\"id\":\"f_act\",\"family\":\"reference\",\"kind\":\"danglingRef\",\"law_kind\":\"법률\",\"law_name\":\"시험법\",\"site\":\"KR:act:000001:20260101#5-1\",\"target\":\"KR:act:000001:20260101#99\",\"words\":\"제99조\"}\n"
        ),
    )
    .unwrap();
    let items_tsv = tmp.path().join("items.tsv");
    fs::write(
        &items_tsv,
        concat!(
            "src\tid\tfamily\tclass\tverdict\tgrade\tciting_law\tciting_art\ttarget_law\ttarget_art\n",
            "ext\tk1\tref\tdangling\tconfirmed\tA\t시험법\t제1조\t시험법\t제2조\n",
            "ext\tk2\tref\tdangling\tconfirmed\tA\t시험법 시행령\t제3조\t시험법\t제9조\n",
            "ext\tk3\tref\tdangling\tconfirmed\tA\t시험법\t제5조\t시험법\t제99조\n"
        ),
    )
    .unwrap();
    krlaw::run(&krlaw::Args {
        items: &items_tsv,
        results: &results_dir,
        graph: &graph_dir,
        out: &out_dir,
    })
    .unwrap();
    let summary: Value =
        serde_json::from_slice(&fs::read(out_dir.join("krlaw_compare_summary.json")).unwrap())
            .unwrap();
    assert_eq!(
        summary["by_match"]["both"], 1,
        "only act danglingRef k3 may match both: {summary}"
    );
    assert_eq!(
        summary["by_match"]["krlaw_only"], 2,
        "wrongLevel k1 and decree k2 must not match both: {summary}"
    );
    assert_eq!(summary["ours_considered"]["rows"], 1);
    assert_eq!(summary["ours_only"], 0);
}
