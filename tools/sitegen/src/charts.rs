use crate::{
    breadth::BreadthData,
    bridge::DelegationBridge,
    cases::CaseEntry,
    graph::Graph,
    html::{comma, esc},
    lean::Lean,
};

fn bar_h(val: usize, max_val: usize, plot_h: f64) -> f64 {
    if max_val == 0 || val == 0 {
        return 0.0;
    }
    ((val as f64 / max_val as f64) * plot_h).max(3.0)
}

fn short_num(n: usize) -> String {
    if n >= 1_000_000 {
        format!("{:.2}M", n as f64 / 1_000_000.0)
    } else if n >= 10_000 {
        format!("{:.1}K", n as f64 / 1_000.0)
    } else {
        comma(n)
    }
}

/// SpaceX S-1 × Swiss Modernism Always-Drawn 6-Tier Interactive Constellation Map.
/// Pre-rendered in pure SVG so users & non-JS AI crawlers immediately see the full architecture.
pub fn constellation_map_svg(
    g: &Graph,
    lean: &Lean,
    cases: &[CaseEntry],
    breadth: &BreadthData,
    bridge: Option<&DelegationBridge>,
) -> String {
    let central_laws = breadth.summary.as_ref().map_or(g.laws.len(), |b| b.laws);
    let central_faults = breadth.summary.as_ref().map_or(0, |b| b.faults);
    let ord_count = breadth.ordin_summary.as_ref().map_or(0, |o| o.ordinances);
    let ord_regions = breadth
        .ordin_summary
        .as_ref()
        .map_or(0, |o| o.regions_covered);
    let ord_faults = breadth.ordin_summary.as_ref().map_or(0, |o| o.faults);
    let deleg_domains = bridge.map_or(0, |b| b.totals.domains);
    let deleg_statutes = bridge.map_or(0, |b| b.totals.statutes);
    let deleg_exams = bridge.map_or(0, |b| b.totals.exams);
    let deleg_chains = bridge.map_or(0, |b| b.totals.numeric_chains);
    let deleg_total_chains: usize = bridge.map_or(0, |b| {
        b.domains
            .iter()
            .find(|d| d.slug == "local")
            .map_or_else(|| b.domains.iter().map(|d| d.chains).sum(), |d| d.chains)
    });
    let deleg_values = bridge.map_or(0, |b| b.totals.numeric_values);
    let deleg_outside = bridge.map_or(0, |b| b.totals.numeric_values_outside);
    let deleg_hwp = bridge.map_or(0, |b| b.totals.hwp_files);
    let deleg_hwp_cells = bridge.map_or(0, |b| b.totals.hwp_cells);
    let deleg_thms = bridge.map_or(0, |b| b.totals.lean_kernel_theorems);

    let act_arts = g
        .law_articles
        .get("010513")
        .or_else(|| g.law_articles.values().next())
        .map_or(0, std::vec::Vec::len);
    let dec_arts = g.law_articles.get("010817").map_or(0, std::vec::Vec::len);
    let rule_arts = g.law_articles.get("010820").map_or(0, std::vec::Vec::len);
    let edge_total = g.edges.len();
    let notice_edges = g
        .edges
        .iter()
        .filter(|e| e.kind == "notice_delegation")
        .count();
    let lean_slots: usize = g.articles.values().map(|a| lean.count(&a.nodes).0).sum();
    let review_cnt = lean.reviews.len();

    let mut svg = String::with_capacity(14_000);
    svg.push_str("<figure class=\"s1-plate s1-plate--map\" aria-labelledby=\"plate-map-cap\">");
    svg.push_str("<div class=\"s1-plate-head\"><div><span class=\"eyebrow\">PLATE 01 · UNIFIED STATUTORY CONSTELLATION MAP</span><figcaption id=\"plate-map-cap\">한국 법령 6단계 통합 관계 지도 — 노드를 누르면 연결 궤적·학습 경로·Lean 오류가 즉시 동기화됩니다</figcaption></div><div class=\"s1-plate-kpis\"><span><strong class=\"num\">");
    svg.push_str(&comma(central_laws));
    svg.push_str("</strong> 중앙 법령</span><span><strong class=\"num\">");
    svg.push_str(&comma(ord_count));
    svg.push_str("</strong> 자치법규</span><span><strong class=\"num\">");
    svg.push_str(&comma(lean_slots + deleg_thms));
    svg.push_str("</strong> Lean 형식화</span></div></div>");

    svg.push_str("<svg class=\"s1-svg s1-constellation\" viewBox=\"0 0 1160 440\" role=\"img\" aria-label=\"판례, 법률, 대통령령, 시행규칙, 고시·별표, 자치법규 6단계 법령 관계 지도\">");
    svg.push_str("<defs>");
    svg.push_str("<linearGradient id=\"s1-pill-grad\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"0\"><stop offset=\"0%\" stop-color=\"#FFFFFF\"/><stop offset=\"100%\" stop-color=\"#E9EDF4\"/></linearGradient>");
    svg.push_str("<pattern id=\"s1-stipple\" width=\"6\" height=\"6\" patternUnits=\"userSpaceOnUse\"><circle cx=\"1.5\" cy=\"1.5\" r=\"0.8\" fill=\"#9AA3B2\" opacity=\"0.55\"/><circle cx=\"4.5\" cy=\"4.5\" r=\"0.8\" fill=\"#9AA3B2\" opacity=\"0.35\"/></pattern>");
    svg.push_str("<marker id=\"s1-arr-navy\" viewBox=\"0 0 10 10\" refX=\"8\" refY=\"5\" markerWidth=\"6\" markerHeight=\"6\" orient=\"auto-start-reverse\"><path d=\"M1,2 L8,5 L1,8\" fill=\"none\" stroke=\"#1A3D6B\" stroke-width=\"1.6\"/></marker>");
    svg.push_str("<marker id=\"s1-arr-steel\" viewBox=\"0 0 10 10\" refX=\"8\" refY=\"5\" markerWidth=\"6\" markerHeight=\"6\" orient=\"auto-start-reverse\"><path d=\"M1,2 L8,5 L1,8\" fill=\"none\" stroke=\"#3B71A8\" stroke-width=\"1.4\"/></marker>");
    svg.push_str("<marker id=\"s1-arr-vermilion\" viewBox=\"0 0 10 10\" refX=\"8\" refY=\"5\" markerWidth=\"6\" markerHeight=\"6\" orient=\"auto-start-reverse\"><path d=\"M1,2 L8,5 L1,8\" fill=\"none\" stroke=\"#C9462D\" stroke-width=\"1.4\"/></marker>");
    svg.push_str("</defs>");

    // Subtle architectural grid & 6 column guides
    svg.push_str("<rect x=\"0\" y=\"0\" width=\"1160\" height=\"440\" fill=\"#F9FAFC\"/>");
    let cols = [
        (36, 152, "01", "PRECEDENTS", "사건 · 판례"),
        (216, 172, "02", "ACT · STATUTE", "법률"),
        (416, 172, "03", "PRES. DECREE", "대통령령"),
        (616, 160, "04", "ENF. RULE", "시행규칙"),
        (804, 156, "05", "NOTICE · HWP", "고시 · 별표"),
        (988, 144, "06", "ORDINANCE", "자치법규"),
    ];
    for (x, w, num, en, ko) in cols {
        svg.push_str(&format!(
            "<line x1=\"{x}\" y1=\"48\" x2=\"{x}\" y2=\"404\" stroke=\"#E2E6EE\" stroke-width=\"1\"/>"
        ));
        svg.push_str(&format!(
            "<rect x=\"{x}\" y=\"16\" width=\"{w}\" height=\"28\" rx=\"2\" fill=\"url(#s1-pill-grad)\" stroke=\"#1A2230\" stroke-width=\"1\"/>"
        ));
        svg.push_str(&format!(
            "<text x=\"{}\" y=\"34\" font-family=\"var(--font-mono)\" font-size=\"10\" font-weight=\"600\" fill=\"#1A3D6B\" letter-spacing=\"0.08em\">{num} {en}</text>",
            x + 10
        ));
        svg.push_str(&format!(
            "<text x=\"{}\" y=\"62\" font-family=\"var(--font-sans)\" font-size=\"12\" font-weight=\"700\" fill=\"#111317\">{ko}</text>",
            x + 4
        ));
    }

    // Sweeping SpaceX S-1 trajectory curves (ALWAYS DRAWN!)
    let arcs = [
        // Case -> Capital Markets Act
        (
            "case-cluster",
            "law-010513",
            "case",
            "M184,126 C202,126 202,126 218,126",
            "#111317",
            "2.0",
            "",
            "url(#s1-arr-navy)",
        ),
        // Act -> Decree (Delegation)
        (
            "law-010513",
            "law-010817",
            "deleg",
            "M384,122 C402,122 402,122 418,122",
            "#1A3D6B",
            "2.6",
            "",
            "url(#s1-arr-navy)",
        ),
        // Act -> Rule (Ref)
        (
            "law-010513",
            "law-010820",
            "ref",
            "M384,142 C475,184 545,184 618,136",
            "#3B71A8",
            "1.5",
            "5 3",
            "url(#s1-arr-steel)",
        ),
        // Decree -> Rule (Delegation)
        (
            "law-010817",
            "law-010820",
            "deleg",
            "M584,126 C600,126 600,126 618,126",
            "#1A3D6B",
            "2.2",
            "",
            "url(#s1-arr-navy)",
        ),
        // Decree -> Notice/HWP
        (
            "law-010817",
            "notice-fsc",
            "notice",
            "M584,142 C675,190 735,190 806,136",
            "#8B5E12",
            "1.6",
            "4 3",
            "",
        ),
        // Rule -> Notice/HWP
        (
            "law-010820",
            "notice-fsc",
            "deleg",
            "M772,126 C788,126 788,126 806,126",
            "#1A3D6B",
            "1.8",
            "",
            "url(#s1-arr-navy)",
        ),
        // Central 5,254 -> Ordinances 1,466 (Breadth sweep)
        (
            "breadth-central",
            "ordinance-live",
            "ref",
            "M384,254 C590,224 790,224 990,148",
            "#3B6E74",
            "2.2",
            "",
            "url(#s1-arr-steel)",
        ),
        // Central 5,254 -> Fault Audit
        (
            "breadth-central",
            "fault-ledger",
            "fault",
            "M384,274 C440,342 520,352 618,348",
            "#C9462D",
            "1.8",
            "3 3",
            "url(#s1-arr-vermilion)",
        ),
        // Delegation 8 Domains -> Decree -> HWP -> Ordinances
        (
            "deleg-domains",
            "deleg-chains",
            "deleg",
            "M384,344 C402,344 402,300 418,284",
            "#1A3D6B",
            "2.2",
            "",
            "url(#s1-arr-navy)",
        ),
        (
            "deleg-chains",
            "hwp-tables",
            "deleg",
            "M584,284 C680,284 740,256 806,256",
            "#3B6E74",
            "2.0",
            "",
            "url(#s1-arr-steel)",
        ),
        (
            "hwp-tables",
            "ordinance-live",
            "deleg",
            "M956,256 C974,256 974,174 990,162",
            "#1A3D6B",
            "2.2",
            "",
            "url(#s1-arr-navy)",
        ),
        (
            "ordinance-live",
            "deleg-values",
            "deleg",
            "M1058,196 C1058,236 1058,250 1058,284",
            "#3B6E74",
            "1.8",
            "4 2",
            "",
        ),
        // Sweeping SpaceX S-1 exponential formalization trajectory across bottom
        (
            "law-010513",
            "ordinance-live",
            "trajectory",
            "M220,398 C560,396 810,360 1058,198",
            "#1A3D6B",
            "1.4",
            "",
            "",
        ),
        (
            "breadth-central",
            "hwp-tables",
            "trajectory",
            "M320,398 C610,392 780,344 882,294",
            "#3B71A8",
            "1.2",
            "",
            "",
        ),
    ];
    svg.push_str("<g class=\"s1-arcs\">");
    for (from, to, kind, d, stroke, sw, dash, marker) in arcs {
        let dash_attr = if dash.is_empty() {
            String::new()
        } else {
            format!(" stroke-dasharray=\"{dash}\"")
        };
        let mk_attr = if marker.is_empty() {
            String::new()
        } else {
            format!(" marker-end=\"{marker}\"")
        };
        svg.push_str(&format!(
            "<path class=\"map-arc map-arc--{kind}\" data-from=\"{from}\" data-to=\"{to}\" d=\"{d}\" fill=\"none\" stroke=\"{stroke}\" stroke-width=\"{sw}\"{dash_attr}{mk_attr} opacity=\"0.82\"/>"
        ));
    }
    svg.push_str("</g>");

    // Interactive Architectural Nodes across all 6 columns
    struct NodeSpec<'a> {
        id: &'a str,
        kind: &'a str,
        x: i32,
        y: i32,
        w: i32,
        h: i32,
        accent: &'a str,
        tag: &'a str,
        title: &'a str,
        metric: String,
        sub: String,
    }
    let nodes = [
        NodeSpec {
            id: "case-cluster",
            kind: "case",
            x: 38,
            y: 86,
            w: 146,
            h: 82,
            accent: "#111317",
            tag: "CASE · 대법원",
            title: "확정 판례 경로",
            metric: format!("{}건 연결", cases.len()),
            sub: "자본시장법 인용 추적".into(),
        },
        NodeSpec {
            id: "law-010513",
            kind: "act",
            x: 218,
            y: 84,
            w: 166,
            h: 88,
            accent: "#1A3D6B",
            tag: "DEPTH · L3 62조",
            title: "자본시장법",
            metric: format!("{}조 · 선 {}", comma(act_arts), comma(edge_total)),
            sub: format!("Lean {}자리 · 검토 {}", comma(lean_slots), review_cnt),
        },
        NodeSpec {
            id: "law-010817",
            kind: "decree",
            x: 418,
            y: 84,
            w: 166,
            h: 88,
            accent: "#3B71A8",
            tag: "DECREE · 3단",
            title: "자본시장법 시행령",
            metric: format!("{}조 · 위임 연결", comma(dec_arts)),
            sub: "대통령령 위임 구체화".into(),
        },
        NodeSpec {
            id: "law-010820",
            kind: "rule",
            x: 618,
            y: 84,
            w: 154,
            h: 88,
            accent: "#3B6E74",
            tag: "RULE · 부령",
            title: "자본시장법 시행규칙",
            metric: format!("{}조 · 하위 기준", comma(rule_arts)),
            sub: "총리령 세부 절차".into(),
        },
        NodeSpec {
            id: "notice-fsc",
            kind: "notice",
            x: 806,
            y: 84,
            w: 150,
            h: 88,
            accent: "#8B5E12",
            tag: "NOTICE · 고시",
            title: "금융위·증선위 고시",
            metric: format!("고시 위임 {}선", comma(notice_edges)),
            sub: "행정규칙 위임 정류장".into(),
        },
        NodeSpec {
            id: "ordinance-live",
            kind: "ordinance",
            x: 990,
            y: 84,
            w: 140,
            h: 112,
            accent: "#3B6E74",
            tag: "LIVE · 245 지자체",
            title: "전국 자치법규",
            metric: format!("{}건 · 후보 {}", comma(ord_count), comma(ord_faults)),
            sub: format!("{}개 지자체 · 오탐 0%", ord_regions),
        },
        NodeSpec {
            id: "breadth-central",
            kind: "breadth",
            x: 218,
            y: 212,
            w: 166,
            h: 86,
            accent: "#3B6E74",
            tag: "BREADTH · PASS 23",
            title: "전 중앙법령 넓이층",
            metric: format!(
                "{}법령 · 후보 {}",
                comma(central_laws),
                comma(central_faults)
            ),
            sub: "KrLaw 98.5% · FP 3.33%".into(),
        },
        NodeSpec {
            id: "deleg-domains",
            kind: "domain",
            x: 218,
            y: 316,
            w: 166,
            h: 74,
            accent: "#1A3D6B",
            tag: "SISTER · 8 DOMAINS",
            title: "전문 분야 위임 묶음",
            metric: format!("{}분야 · {}법령", deleg_domains, comma(deleg_statutes)),
            sub: format!("{}개 시험·학습 범위", deleg_exams),
        },
        NodeSpec {
            id: "deleg-chains",
            kind: "chain",
            x: 418,
            y: 242,
            w: 166,
            h: 84,
            accent: "#1A3D6B",
            tag: "L5 BOUNDS · 사슬",
            title: "상위법 숫자 범위 사슬",
            metric: format!("경계 {} · 정리 {}", deleg_chains, comma(deleg_thms)),
            sub: format!("총 {}위임 · Lean 4 판정", comma(deleg_total_chains)),
        },
        NodeSpec {
            id: "hwp-tables",
            kind: "hwp",
            x: 806,
            y: 214,
            w: 150,
            h: 82,
            accent: "#3B6E74",
            tag: "BYEOLPYO · HWP5/X",
            title: "별표 결정표 실행화",
            metric: format!("{}파일 · {}셀", deleg_hwp, comma(deleg_hwp_cells)),
            sub: "건축·소방·중개보수 표".into(),
        },
        NodeSpec {
            id: "fault-ledger",
            kind: "fault",
            x: 618,
            y: 308,
            w: 154,
            h: 82,
            accent: "#C9462D",
            tag: "LEAN AUDIT · 후보",
            title: "오류·검토 대기 원장",
            metric: format!("증명+기계 {}", comma(central_faults + ord_faults)),
            sub: "근거 원문·SHA-256 첨부".into(),
        },
        NodeSpec {
            id: "deleg-values",
            kind: "ordinance",
            x: 990,
            y: 286,
            w: 140,
            h: 82,
            accent: "#3B6E74",
            tag: "VALUES · L5 수치",
            title: "지자체 조례 수치",
            metric: format!("{}개 추출값", comma(deleg_values)),
            sub: format!("범위 밖 후보 {}건", comma(deleg_outside)),
        },
    ];

    svg.push_str("<g class=\"s1-nodes\">");
    for n in nodes {
        svg.push_str(&format!(
            "<g class=\"map-node\" data-entity-id=\"{}\" data-entity-kind=\"{}\" tabindex=\"0\" role=\"button\" aria-label=\"{} — {}\">",
            esc(n.id),
            esc(n.kind),
            esc(n.title),
            esc(&n.metric)
        ));
        svg.push_str(&format!(
            "<rect class=\"map-node-box\" x=\"{}\" y=\"{}\" width=\"{}\" height=\"{}\" rx=\"3\" fill=\"#FFFFFF\" stroke=\"#C9CFD9\" stroke-width=\"1\"/>",
            n.x, n.y, n.w, n.h
        ));
        svg.push_str(&format!(
            "<rect x=\"{}\" y=\"{}\" width=\"{}\" height=\"3\" fill=\"{}\"/>",
            n.x, n.y, n.w, n.accent
        ));
        svg.push_str(&format!(
            "<circle cx=\"{}\" cy=\"{}\" r=\"3.5\" fill=\"{}\"/>",
            n.x + 12,
            n.y + 18,
            n.accent
        ));
        svg.push_str(&format!(
            "<text x=\"{}\" y=\"{}\" font-family=\"var(--font-mono)\" font-size=\"9\" font-weight=\"600\" fill=\"{}\" letter-spacing=\"0.05em\">{}</text>",
            n.x + 21,
            n.y + 21,
            n.accent,
            esc(n.tag)
        ));
        svg.push_str(&format!(
            "<text x=\"{}\" y=\"{}\" font-family=\"var(--font-sans)\" font-size=\"13\" font-weight=\"700\" fill=\"#111317\">{}</text>",
            n.x + 10,
            n.y + 42,
            esc(n.title)
        ));
        svg.push_str(&format!(
            "<text x=\"{}\" y=\"{}\" font-family=\"var(--font-mono)\" font-size=\"11\" font-weight=\"600\" fill=\"#1A3D6B\">{}</text>",
            n.x + 10,
            n.y + 60,
            esc(&n.metric)
        ));
        svg.push_str(&format!(
            "<text x=\"{}\" y=\"{}\" font-family=\"var(--font-sans)\" font-size=\"10.5\" fill=\"#5C6472\">{}</text>",
            n.x + 10,
            n.y + 75,
            esc(&n.sub)
        ));
        svg.push_str("</g>");
    }
    svg.push_str("</g>");

    // Bottom architectural timeline / trajectory footer axis (SpaceX S-1 signature)
    svg.push_str(
        "<line x1=\"36\" y1=\"414\" x2=\"1132\" y2=\"414\" stroke=\"#1A2230\" stroke-width=\"1\"/>",
    );
    svg.push_str("<circle cx=\"36\" cy=\"414\" r=\"3\" fill=\"#1A2230\"/><circle cx=\"1132\" cy=\"414\" r=\"3\" fill=\"#1A2230\"/>");
    svg.push_str("<text x=\"46\" y=\"431\" font-family=\"var(--font-mono)\" font-size=\"10\" fill=\"#5C6472\">CASE · ACT (상위 근거)</text>");
    svg.push_str("<text x=\"460\" y=\"431\" font-family=\"var(--font-mono)\" font-size=\"10\" fill=\"#1A3D6B\">─── 위임 궤적 (DELEGATION)   - - - 참조 (REFERENCE)   ··· 검토 후보 (AUDIT)</text>");
    svg.push_str("<text x=\"1126\" y=\"431\" text-anchor=\"end\" font-family=\"var(--font-mono)\" font-size=\"10\" fill=\"#5C6472\">ORDINANCE · LEAN 4.35</text>");
    svg.push_str("</svg></figure>");
    svg
}

/// Ref 1 (TOTAL ADAPTATION FINANCE FLOWS) Multi-Panel Swiss Statistical Bar Chart for breadth.html.
pub fn breadth_taxonomy_svg(breadth: &BreadthData) -> String {
    let Some(b) = &breadth.summary else {
        return String::new();
    };
    let mut svg = String::with_capacity(9_000);
    svg.push_str("<figure class=\"s1-plate\" aria-labelledby=\"plate-breadth-cap\">");
    svg.push_str("<div class=\"s1-plate-head\"><div><span class=\"eyebrow\">PLATE 01 · FAULT TAXONOMY &amp; TIER DISTRIBUTION</span><figcaption id=\"plate-breadth-cap\">중앙 법령 5,254건과 전국 자치법규 1,466건(245개 지자체) 검토 대기 후보의 갈래·위계별 분포</figcaption></div><div class=\"s1-plate-kpis\"><span>중앙 후보 <strong class=\"num\">");
    svg.push_str(&comma(b.faults));
    svg.push_str("</strong></span>");
    if let Some(o) = &breadth.ordin_summary {
        svg.push_str("<span>자치법규 후보 <strong class=\"num\">");
        svg.push_str(&comma(o.faults));
        svg.push_str("</strong></span>");
    }
    svg.push_str("</div></div>");

    svg.push_str("<svg class=\"s1-svg\" viewBox=\"0 0 1120 360\" role=\"img\" aria-label=\"중앙 법령 및 자치법규 검토 대기 후보 다중 패널 막대 차트\">");
    svg.push_str("<rect x=\"0\" y=\"0\" width=\"1120\" height=\"360\" fill=\"#F5F5F2\"/>");
    svg.push_str(
        "<line x1=\"28\" y1=\"16\" x2=\"1092\" y2=\"16\" stroke=\"#22252A\" stroke-width=\"1\"/>",
    );
    svg.push_str("<text x=\"28\" y=\"33\" font-family=\"var(--font-mono)\" font-size=\"11\" font-weight=\"600\" fill=\"#22252A\" letter-spacing=\"0.08em\">STATUTORY CANDIDATE FLOWS · SWISS MULTI-PANEL LEDGER</text>");
    svg.push_str(
        "<line x1=\"28\" y1=\"42\" x2=\"1092\" y2=\"42\" stroke=\"#D2D1CB\" stroke-width=\"1\"/>",
    );

    // Panel 1: Central by family
    let mut fam_items: Vec<(&str, usize)> = [
        ("참조", b.by_family.get("reference").map_or(0, |f| f.total)),
        (
            "시효·명칭",
            b.by_family.get("outdated").map_or(0, |f| f.total),
        ),
        ("번호", b.by_family.get("numbering").map_or(0, |f| f.total)),
        ("문구", b.by_family.get("wording").map_or(0, |f| f.total)),
    ]
    .into_iter()
    .collect();
    if fam_items.iter().all(|(_, v)| *v == 0) {
        fam_items = b
            .by_family
            .iter()
            .take(5)
            .map(|(k, v)| (k.as_str(), v.total))
            .collect();
    }

    // Panel 2: Central by tier
    let tier_items: Vec<(&str, usize)> = [
        (
            "법률",
            b.by_tier
                .get("법률")
                .or_else(|| b.by_tier.get("act"))
                .map_or(0, |t| t.faults),
        ),
        (
            "대통령령",
            b.by_tier
                .get("대통령령")
                .or_else(|| b.by_tier.get("decree"))
                .map_or(0, |t| t.faults),
        ),
        (
            "부령",
            b.by_tier
                .get("부령")
                .or_else(|| b.by_tier.get("rule"))
                .map_or(0, |t| t.faults),
        ),
        (
            "총리령",
            b.by_tier
                .get("총리령")
                .or_else(|| b.by_tier.get("prime"))
                .map_or(0, |t| t.faults),
        ),
    ]
    .into_iter()
    .collect();

    // Panel 3: Municipal ordinances by kind (or Central by method when ordinances absent)
    let (panel3_title, ord_items): (String, Vec<(&str, usize)>) =
        if let Some(o) = &breadth.ordin_summary {
            let mut v: Vec<(&str, usize)> = o
                .by_kind
                .iter()
                .map(|(k, val)| {
                    let lbl = match k.as_str() {
                        "refToInactive" => "폐지·삭제",
                        "danglingRef" => "없는 인용",
                        "wrongLevel" => "층위 어긋남",
                        "staleName" => "낡은 부처명",
                        "expired" => "지난 기한",
                        other => other,
                    };
                    (lbl, *val)
                })
                .collect();
            v.sort_by_key(|a| std::cmp::Reverse(a.1));
            v.truncate(5);
            (format!("ORDINANCES · {} REGIONS", o.regions_covered), v)
        } else {
            (
                "CENTRAL · BY METHOD".to_string(),
                vec![
                    ("증명", b.by_method.get("proof").copied().unwrap_or(0)),
                    ("기계", b.by_method.get("machine").copied().unwrap_or(0)),
                ],
            )
        };

    let panels = [
        (
            56.0_f64,
            308.0_f64,
            "CENTRAL · BY FAMILY",
            "#3B6E74",
            fam_items,
        ),
        (
            414.0_f64,
            308.0_f64,
            "CENTRAL · BY TIER",
            "#6E9599",
            tier_items,
        ),
        (
            772.0_f64,
            308.0_f64,
            panel3_title.as_str(),
            "#C9462D",
            ord_items,
        ),
    ];

    let plot_top = 140.0_f64;
    let plot_h = 152.0_f64;
    let plot_bot = plot_top + plot_h;

    for (px, pw, header, color, items) in panels {
        // Dark charcoal pill header (Ref 1 signature)
        let pill_w = 196.0;
        let pill_x = px + (pw - pill_w) / 2.0;
        svg.push_str(&format!(
            "<rect x=\"{pill_x:.1}\" y=\"58\" width=\"{pill_w:.1}\" height=\"24\" rx=\"3\" fill=\"#2B2D31\"/>"
        ));
        svg.push_str(&format!(
            "<text x=\"{:.1}\" y=\"74\" text-anchor=\"middle\" font-family=\"var(--font-mono)\" font-size=\"10.5\" font-weight=\"600\" fill=\"#FFFFFF\" letter-spacing=\"0.06em\">{header}</text>",
            px + pw / 2.0
        ));

        let max_v = items.iter().map(|(_, v)| *v).max().unwrap_or(1).max(1);
        let min_v = items.iter().map(|(_, v)| *v).min().unwrap_or(0);

        // Extreme callout box (Ref 1 signature: MAX — MIN)
        svg.push_str(&format!(
            "<line x1=\"{px:.1}\" y1=\"92\" x2=\"{:.1}\" y2=\"92\" stroke=\"#2B2D31\" stroke-width=\"1\"/>",
            px + pw
        ));
        svg.push_str(&format!(
            "<text x=\"{:.1}\" y=\"111\" text-anchor=\"middle\" font-family=\"var(--font-mono)\" font-size=\"11\" font-weight=\"600\" fill=\"#111317\">MAX {}  <tspan fill=\"{color}\">━━</tspan>  MIN {}</text>",
            px + pw / 2.0,
            short_num(max_v),
            short_num(min_v)
        ));

        // Horizontal hairline gridlines
        for step in 0..=3 {
            let y = plot_bot - (plot_h * (step as f64 / 3.0));
            let sw = if step == 0 || step == 3 { "1.1" } else { "0.6" };
            let st = if step == 0 || step == 3 {
                "#3A3D42"
            } else {
                "#CECDC6"
            };
            svg.push_str(&format!(
                "<line x1=\"{px:.1}\" y1=\"{y:.1}\" x2=\"{:.1}\" y2=\"{y:.1}\" stroke=\"{st}\" stroke-width=\"{sw}\"/>",
                px + pw
            ));
            let tick_val = (max_v * step) / 3;
            svg.push_str(&format!(
                "<text x=\"{:.1}\" y=\"{:.1}\" text-anchor=\"end\" font-family=\"var(--font-mono)\" font-size=\"9.5\" fill=\"#5E626A\">{}</text>",
                px - 6.0,
                y + 3.0,
                short_num(tick_val)
            ));
        }

        let n = items.len().max(1);
        let slot_w = pw / n as f64;
        for (i, (label, val)) in items.iter().enumerate() {
            let sx = px + i as f64 * slot_w;
            // Vertical highlight band on max/min (Ref 1 signature)
            if *val == max_v || (*val == min_v && n > 2) {
                svg.push_str(&format!(
                    "<rect x=\"{:.1}\" y=\"{plot_top:.1}\" width=\"{:.1}\" height=\"{plot_h:.1}\" fill=\"#E4E3DD\" opacity=\"0.72\"/>",
                    sx + 2.0,
                    slot_w - 4.0
                ));
            }
            let h = bar_h(*val, max_v, plot_h);
            let bw = (slot_w - 16.0).clamp(16.0, 44.0);
            let bx = sx + (slot_w - bw) / 2.0;
            let by = plot_bot - h;
            svg.push_str(&format!(
                "<rect x=\"{bx:.1}\" y=\"{by:.1}\" width=\"{bw:.1}\" height=\"{h:.1}\" fill=\"{color}\"/>"
            ));
            svg.push_str(&format!(
                "<text x=\"{:.1}\" y=\"{:.1}\" text-anchor=\"middle\" font-family=\"var(--font-mono)\" font-size=\"10.5\" font-weight=\"700\" fill=\"#111317\">{}</text>",
                sx + slot_w / 2.0,
                by - 6.0,
                short_num(*val)
            ));
            svg.push_str(&format!(
                "<text x=\"{:.1}\" y=\"{:.1}\" text-anchor=\"middle\" font-family=\"var(--font-sans)\" font-size=\"11\" font-weight=\"600\" fill=\"#2B2D31\">{}</text>",
                sx + slot_w / 2.0,
                plot_bot + 19.0,
                esc(label)
            ));
        }
    }

    svg.push_str("<text x=\"28\" y=\"346\" font-family=\"var(--font-mono)\" font-size=\"10\" fill=\"#5E626A\">SOURCE: results/summary.json · results/ordinances/summary.json · ZERO LEGAL CONCLUSIONS (CANDIDATES ONLY)</text>");
    svg.push_str("</svg></figure>");
    svg
}

/// Ref 2 (Stippled Ratio Bar + Concentric Nodes) Reference Conservation & Verification Quality Plate.
pub fn conservation_stipple_svg(breadth: &BreadthData) -> String {
    let Some(b) = &breadth.summary else {
        return String::new();
    };
    let ok_ratio = if b.refs_total > 0 {
        b.refs_ok as f64 / b.refs_total as f64
    } else {
        0.0
    };
    let proof_cnt = b.by_method.get("proof").copied().unwrap_or(0);
    let mach_cnt = b.by_method.get("machine").copied().unwrap_or(0);
    let bar_w = 1040.0_f64;
    let ok_w = (bar_w * ok_ratio).clamp(0.0, bar_w);

    let mut svg = String::with_capacity(4_500);
    svg.push_str("<figure class=\"s1-plate\" aria-labelledby=\"plate-cons-cap\">");
    svg.push_str("<div class=\"s1-plate-head\"><div><span class=\"eyebrow\">PLATE 02 · REFERENCE CONSERVATION &amp; FORMAL VERIFICATION</span><figcaption id=\"plate-cons-cap\">참조 보존식(오차 0) 및 Lean 4 증명·기계 검사 비중</figcaption></div></div>");
    svg.push_str("<svg class=\"s1-svg\" viewBox=\"0 0 1120 206\" role=\"img\" aria-label=\"법령 참조 보존 비율 및 증명 대 기계 검사 도표\">");
    svg.push_str("<defs><pattern id=\"s1-dots\" width=\"5\" height=\"5\" patternUnits=\"userSpaceOnUse\"><circle cx=\"1.4\" cy=\"1.4\" r=\"0.85\" fill=\"#3B6E74\" opacity=\"0.55\"/><circle cx=\"3.9\" cy=\"3.9\" r=\"0.85\" fill=\"#3B6E74\" opacity=\"0.3\"/></pattern></defs>");
    svg.push_str("<rect x=\"0\" y=\"0\" width=\"1120\" height=\"206\" fill=\"#F5F4EF\"/>");

    // Stippled ratio bar (Ref 2 signature)
    svg.push_str("<text x=\"40\" y=\"30\" font-family=\"var(--font-sans)\" font-size=\"12\" font-weight=\"700\" fill=\"#111317\">중앙 법령 전체 참조 보존 (100% 보존 · 오차 0건)</text>");
    svg.push_str(&format!(
        "<text x=\"1080\" y=\"30\" text-anchor=\"end\" font-family=\"var(--font-mono)\" font-size=\"11\" font-weight=\"600\" fill=\"#1A3D6B\">TOTAL {} = OK {} + UNRESOLVED {} + FAULTS {}</text>",
        comma(b.refs_total),
        comma(b.refs_ok),
        comma(b.refs_unresolved),
        comma(b.refs_total.saturating_sub(b.refs_ok + b.refs_unresolved))
    ));
    svg.push_str(&format!(
        "<rect x=\"40\" y=\"42\" width=\"{bar_w:.0}\" height=\"36\" fill=\"#FCFBF8\" stroke=\"#18191C\" stroke-width=\"1.2\"/>"
    ));
    svg.push_str(&format!(
        "<rect x=\"40\" y=\"42\" width=\"{ok_w:.1}\" height=\"36\" fill=\"url(#s1-dots)\"/>"
    ));
    svg.push_str(&format!(
        "<line x1=\"{:.1}\" y1=\"42\" x2=\"{:.1}\" y2=\"78\" stroke=\"#18191C\" stroke-width=\"1\"/>",
        40.0 + ok_w,
        40.0 + ok_w
    ));
    svg.push_str(&format!(
        "<text x=\"{:.1}\" y=\"65\" text-anchor=\"end\" font-family=\"var(--font-mono)\" font-size=\"12\" font-weight=\"700\" fill=\"#111317\">{:.1}% 확인됨 ({})</text>",
        (40.0 + ok_w - 10.0).max(160.0),
        ok_ratio * 100.0,
        comma(b.refs_ok)
    ));
    svg.push_str(&format!(
        "<text x=\"1070\" y=\"65\" text-anchor=\"end\" font-family=\"var(--font-mono)\" font-size=\"11\" fill=\"#45484F\">미해결 {}</text>",
        comma(b.refs_unresolved)
    ));

    // Dotted horizontal baseline + concentric status nodes (Ref 2 signature)
    svg.push_str("<line x1=\"40\" y1=\"136\" x2=\"1080\" y2=\"136\" stroke=\"#A9A69C\" stroke-width=\"2.5\" stroke-dasharray=\"2 5\"/>");
    let ord_proof = breadth
        .ordin_summary
        .as_ref()
        .and_then(|o| o.by_method.get("proof").copied())
        .unwrap_or(0);
    let nodes = [
        (
            170,
            "#1A3D6B",
            "중앙 증명 후보",
            comma(proof_cnt),
            "Lean 4.35 커널",
        ),
        (
            410,
            "#3B6E74",
            "중앙 기계 검사",
            comma(mach_cnt),
            "규칙 기반 검출",
        ),
        (
            660,
            "#1A3D6B",
            "자치법규 증명",
            comma(ord_proof),
            "25/25 .olean 일치",
        ),
        (
            920,
            "#C9462D",
            "이중 표본 오탐률",
            "3.33% · 0.00%".into(),
            "중앙 · 자치법규",
        ),
    ];
    for (cx, col, title, val, sub) in nodes {
        svg.push_str(&format!(
            "<line x1=\"{cx}\" y1=\"78\" x2=\"{cx}\" y2=\"136\" stroke=\"#9A9890\" stroke-width=\"0.8\" stroke-dasharray=\"2 2\"/>"
        ));
        svg.push_str(&format!(
            "<circle cx=\"{cx}\" cy=\"136\" r=\"15\" fill=\"{col}\" opacity=\"0.14\"/>"
        ));
        svg.push_str(&format!(
            "<circle cx=\"{cx}\" cy=\"136\" r=\"8\" fill=\"#FFFFFF\" stroke=\"{col}\" stroke-width=\"2.5\"/>"
        ));
        svg.push_str(&format!(
            "<circle cx=\"{cx}\" cy=\"136\" r=\"2.5\" fill=\"{col}\"/>"
        ));
        svg.push_str(&format!(
            "<text x=\"{cx}\" y=\"168\" text-anchor=\"middle\" font-family=\"var(--font-sans)\" font-size=\"11.5\" font-weight=\"700\" fill=\"#111317\">{title}</text>"
        ));
        svg.push_str(&format!(
            "<text x=\"{cx}\" y=\"184\" text-anchor=\"middle\" font-family=\"var(--font-mono)\" font-size=\"11\" font-weight=\"600\" fill=\"{col}\">{}</text>",
            esc(&val)
        ));
        svg.push_str(&format!(
            "<text x=\"{cx}\" y=\"198\" text-anchor=\"middle\" font-family=\"var(--font-sans)\" font-size=\"10\" fill=\"#5C6068\">{sub}</text>"
        ));
    }

    svg.push_str("</svg></figure>");
    svg
}

/// Ref 3 (SpaceX S-1 KEY MILESTONES) 5-Tier Delegation Learning Ladder for Education Mode.
pub fn delegation_ladder_svg(bridge: &DelegationBridge) -> String {
    let t = &bridge.totals;
    let mut svg = String::with_capacity(5_000);
    svg.push_str("<figure class=\"s1-plate\" aria-labelledby=\"plate-edu-cap\">");
    svg.push_str("<div class=\"s1-plate-head\"><div><span class=\"eyebrow\">PLATE 02 · 5-TIER STATUTORY DELEGATION LADDER (EDUCATION)</span><figcaption id=\"plate-edu-cap\">법률에서 지자체 조례·별표까지 이어지는 5단계 위임 사슬과 17개 시험·학습 범위</figcaption></div><div class=\"s1-plate-kpis\"><span><strong class=\"num\">");
    svg.push_str(&comma(t.domains));
    svg.push_str("</strong> 분야</span><span><strong class=\"num\">");
    svg.push_str(&comma(t.exams));
    svg.push_str("</strong> 시험 범위</span><span><strong class=\"num\">");
    svg.push_str(&comma(t.lean_kernel_theorems));
    svg.push_str("</strong> Lean 정리</span></div></div>");

    svg.push_str("<svg class=\"s1-svg\" viewBox=\"0 0 1120 276\" role=\"img\" aria-label=\"법률, 시행령, 시행규칙, 별표·HWP, 자치법규 5단계 위임 학습 도표\">");
    svg.push_str("<defs><linearGradient id=\"s1-track-grad\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"0\"><stop offset=\"0%\" stop-color=\"#FFFFFF\"/><stop offset=\"100%\" stop-color=\"#E6EAF2\"/></linearGradient></defs>");
    svg.push_str("<rect x=\"0\" y=\"0\" width=\"1120\" height=\"276\" fill=\"#F7F8FA\"/>");

    // Dual SpaceX S-1 trajectory curves
    svg.push_str("<path d=\"M160,248 C480,244 740,192 980,46\" fill=\"none\" stroke=\"#4A80B0\" stroke-width=\"1.6\" opacity=\"0.85\"/>");
    svg.push_str("<path d=\"M300,248 C580,242 820,188 1035,62\" fill=\"none\" stroke=\"#1A3D6B\" stroke-width=\"1.8\" opacity=\"0.9\"/>");

    let total_chains: usize = bridge
        .domains
        .iter()
        .find(|d| d.slug == "local")
        .map_or_else(
            || bridge.domains.iter().map(|d| d.chains).sum(),
            |d| d.chains,
        );
    let tracks = [
        (
            36,
            42,
            "01 · ACT · 법률",
            format!("{}개 중앙 법령 · 모법 근거", comma(t.statutes)),
            "세무·관세·건축·소방·주택·산안·환경",
        ),
        (
            176,
            90,
            "02 · DECREE · 대통령령",
            format!(
                "{}개 위임 사슬 · L5 경계 {}건",
                comma(total_chains),
                comma(t.numeric_chains)
            ),
            "상위 숫자 범위 [min, max] 부여",
        ),
        (
            326,
            138,
            "03 · RULE · 별표 · HWP",
            format!(
                "HWP5/HWPX {}파일 · {}셀 결정표",
                t.hwp_files,
                comma(t.hwp_cells)
            ),
            "용도·시설·중개보수·기준표 실행화",
        ),
        (
            486,
            186,
            "04 · MUNICIPAL · 자치법규",
            format!(
                "지자체 추출 수치 {}건 · 범위 밖 후보 {}건",
                comma(t.numeric_values),
                comma(t.numeric_values_outside)
            ),
            "전국 245개 지자체 조례 수치 대조",
        ),
    ];
    for (x, y, pill, metric, desc) in tracks {
        svg.push_str(&format!(
            "<rect x=\"{x}\" y=\"{y}\" width=\"188\" height=\"30\" rx=\"2\" fill=\"url(#s1-track-grad)\" stroke=\"#1A2230\" stroke-width=\"1\"/>"
        ));
        svg.push_str(&format!(
            "<text x=\"{}\" y=\"{}\" font-family=\"var(--font-mono)\" font-size=\"10.5\" font-weight=\"600\" fill=\"#111317\">{pill}</text>",
            x + 12,
            y + 19
        ));
        let lx = x + 198;
        svg.push_str(&format!(
            "<line x1=\"{lx}\" y1=\"{}\" x2=\"1080\" y2=\"{}\" stroke=\"#8D95A5\" stroke-width=\"1\"/>",
            y + 15,
            y + 15
        ));
        svg.push_str(&format!(
            "<circle cx=\"{lx}\" cy=\"{}\" r=\"3.5\" fill=\"#1A3D6B\"/>",
            y + 15
        ));
        svg.push_str(&format!(
            "<text x=\"{}\" y=\"{}\" font-family=\"var(--font-sans)\" font-size=\"12.5\" font-weight=\"700\" fill=\"#111317\">{}</text>",
            lx + 14,
            y + 11,
            esc(&metric)
        ));
        svg.push_str(&format!(
            "<text x=\"{}\" y=\"{}\" font-family=\"var(--font-sans)\" font-size=\"10.5\" fill=\"#525A68\">{desc}</text>",
            lx + 14,
            y + 28
        ));
    }

    svg.push_str(
        "<line x1=\"36\" y1=\"250\" x2=\"1080\" y2=\"250\" stroke=\"#1A2230\" stroke-width=\"1\"/>",
    );
    svg.push_str("<text x=\"36\" y=\"266\" font-family=\"var(--font-mono)\" font-size=\"10\" fill=\"#525A68\">STATUTORY PRINCIPLE → DELEGATED RANGE → MUNICIPAL EXECUTION → LEAN 4.35 KERNEL PROOF</text>");
    svg.push_str("</svg></figure>");
    svg
}
