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

/// Plate width of the always-drawn constellation map (SVG user units).
pub const MAP_W: f64 = 960.0;
const MAP_H: f64 = 560.0;
const LANE_TOP: f64 = 96.0;
const LANE_PITCH: f64 = 80.0;
const AXIS_X0: f64 = 128.0;
const AXIS_X1: f64 = 944.0;

/// Six statutory tiers drawn as SpaceX S-1 milestone lanes, top to bottom.
pub const MAP_LANES: [(&str, &str, &str); 6] = [
    ("01", "판례", "PRECEDENTS"),
    ("02", "법률", "ACT"),
    ("03", "대통령령", "DECREE"),
    ("04", "시행규칙", "RULE"),
    ("05", "고시·별표", "NOTICE"),
    ("06", "자치법규", "ORDINANCE"),
];

/// Where one node sits: lane index, dot x on the lane axis and callout width.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct LaneNode {
    pub id: &'static str,
    pub lane: usize,
    pub x: f64,
    pub w: f64,
}

const LAYOUT: [LaneNode; 12] = [
    LaneNode {
        id: "case-cluster",
        lane: 0,
        x: 170.0,
        w: 300.0,
    },
    LaneNode {
        id: "law-010513",
        lane: 1,
        x: 250.0,
        w: 200.0,
    },
    LaneNode {
        id: "breadth-central",
        lane: 1,
        x: 470.0,
        w: 200.0,
    },
    LaneNode {
        id: "deleg-domains",
        lane: 1,
        x: 690.0,
        w: 220.0,
    },
    LaneNode {
        id: "law-010817",
        lane: 2,
        x: 330.0,
        w: 280.0,
    },
    LaneNode {
        id: "deleg-chains",
        lane: 2,
        x: 790.0,
        w: 158.0,
    },
    LaneNode {
        id: "law-010820",
        lane: 3,
        x: 410.0,
        w: 140.0,
    },
    LaneNode {
        id: "fault-ledger",
        lane: 3,
        x: 600.0,
        w: 240.0,
    },
    LaneNode {
        id: "notice-fsc",
        lane: 4,
        x: 490.0,
        w: 250.0,
    },
    LaneNode {
        id: "hwp-tables",
        lane: 4,
        x: 800.0,
        w: 148.0,
    },
    LaneNode {
        id: "ordinance-live",
        lane: 5,
        x: 770.0,
        w: 170.0,
    },
    LaneNode {
        id: "deleg-values",
        lane: 5,
        x: 200.0,
        w: 200.0,
    },
];

/// Connections between nodes: (from, to, kind). Kinds map to stroke styles.
pub const MAP_ARCS: [(&str, &str, &str); 14] = [
    ("case-cluster", "law-010513", "case"),
    ("law-010513", "law-010817", "deleg"),
    ("law-010513", "law-010820", "ref"),
    ("law-010817", "law-010820", "deleg"),
    ("law-010817", "notice-fsc", "notice"),
    ("law-010820", "notice-fsc", "deleg"),
    ("breadth-central", "ordinance-live", "ref"),
    ("breadth-central", "fault-ledger", "fault"),
    ("deleg-domains", "deleg-chains", "deleg"),
    ("deleg-chains", "hwp-tables", "deleg"),
    ("hwp-tables", "ordinance-live", "deleg"),
    ("ordinance-live", "deleg-values", "deleg"),
    ("law-010513", "ordinance-live", "trajectory"),
    ("breadth-central", "hwp-tables", "trajectory"),
];

/// The fixed node placement of the constellation map.
pub fn constellation_layout() -> &'static [LaneNode] {
    &LAYOUT
}

/// Axis y of a lane.
pub fn lane_y(lane: usize) -> f64 {
    LANE_TOP + LANE_PITCH * lane as f64
}

fn n(v: f64) -> String {
    if v.fract() == 0.0 {
        format!("{v:.0}")
    } else {
        format!("{v:.1}")
    }
}

/// Bezier between two node dots. Lane changes leave and arrive vertically
/// (the callout stems are vertical too) and stop 7 units above the target dot
/// so the arrowhead never covers it. Same-lane arcs dip under the axis.
pub fn arc_path(a: (f64, f64), b: (f64, f64)) -> String {
    let (x1, y1) = a;
    let (x2, y2) = b;
    if (y2 - y1).abs() < f64::EPSILON {
        let c = y1 + 26.0;
        return format!(
            "M{},{} C{},{} {},{} {},{}",
            n(x1),
            n(y1),
            n(x1),
            n(c),
            n(x2),
            n(c),
            n(x2),
            n(y2 + 7.0)
        );
    }
    let mid = y1 + (y2 - y1) / 2.0;
    let end = if y2 > y1 { y2 - 7.0 } else { y2 + 7.0 };
    format!(
        "M{},{} C{},{} {},{} {},{}",
        n(x1),
        n(y1),
        n(x1),
        n(mid),
        n(x2),
        n(mid),
        n(x2),
        n(end)
    )
}

/// Estimated ink box of one callout (title, metric, sub) in SVG user units.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct TextBox {
    pub x0: f64,
    pub y0: f64,
    pub x1: f64,
    pub y1: f64,
}

impl TextBox {
    fn contains(&self, p: (f64, f64)) -> bool {
        p.0 >= self.x0 && p.0 <= self.x1 && p.1 >= self.y0 && p.1 <= self.y1
    }
}

/// Callout type sizes; CSS `.s1-t-*` must use the same numbers.
const FS_TITLE: f64 = 15.5;
const FS_METRIC: f64 = 12.5;
const FS_SUB: f64 = 12.0;
/// Text starts this far right of the dot (the stem stays clear of glyphs).
const TEXT_DX: f64 = 9.0;
/// Plate-coloured outline drawn under every callout glyph.
const HALO: &str =
    " paint-order=\"stroke\" stroke=\"#F8F9FB\" stroke-width=\"3.5\" stroke-linejoin=\"round\"";

/// Advance-width estimate: Hangul is near full-em, Latin about half an em,
/// monospace 0.6 em. Errs wide so the clearance check stays conservative.
fn text_w(s: &str, fs: f64, mono: bool, bold: bool) -> f64 {
    let em = s
        .chars()
        .map(|c| {
            if c as u32 >= 0x1100 {
                if bold { 1.0 } else { 0.95 }
            } else if mono {
                0.6
            } else if c == ' ' {
                0.28
            } else if c.is_ascii_uppercase() {
                0.66
            } else {
                0.58
            }
        })
        .sum::<f64>();
    em * fs
}

/// Ink box of a node callout whose dot sits at (x, y) on its lane axis.
pub fn node_text_box(x: f64, y: f64, title: &str, metric: &str, sub: &str) -> TextBox {
    let w = text_w(title, FS_TITLE, false, true)
        .max(text_w(metric, FS_METRIC, true, false))
        .max(text_w(sub, FS_SUB, false, false));
    TextBox {
        x0: x + TEXT_DX - 3.0,
        y0: y - 56.0,
        x1: x + TEXT_DX + w + 3.0,
        y1: y - 4.0,
    }
}

type Cubic = [(f64, f64); 4];

fn cubic_at(c: &Cubic, t: f64) -> (f64, f64) {
    let u = 1.0 - t;
    let (a, b, d, e) = (u * u * u, 3.0 * u * u * t, 3.0 * u * t * t, t * t * t);
    (
        a * c[0].0 + b * c[1].0 + d * c[2].0 + e * c[3].0,
        a * c[0].1 + b * c[1].1 + d * c[2].1 + e * c[3].1,
    )
}

fn cubic_hits(c: &Cubic, boxes: &[TextBox]) -> usize {
    (0..=64)
        .map(|i| cubic_at(c, f64::from(i) / 64.0))
        .filter(|p| boxes.iter().any(|b| b.contains(*p)))
        .count()
}

fn cubic_d(c: &Cubic) -> String {
    format!(
        "M{},{} C{},{} {},{} {},{}",
        n(c[0].0),
        n(c[0].1),
        n(c[1].0),
        n(c[1].1),
        n(c[2].0),
        n(c[2].1),
        n(c[3].0),
        n(c[3].1)
    )
}

/// Picks the connection shape that crosses the fewest callout glyphs.
/// Candidates, in order of preference: vertical leave/arrive sweeping at the
/// midpoint or in the clear band just under each lane axis (between an axis
/// and the next lane's callouts), a left-hugging gutter that runs along the
/// target axis into the dot, and a corner that runs along the source axis
/// then drops down the target stem. Returns the path and its glyph hits.
pub fn route_arc(a: (f64, f64), b: (f64, f64), boxes: &[TextBox]) -> (String, usize) {
    let (x1, y1) = a;
    let (x2, y2) = b;
    let dx = x2 - x1;
    let dy = y2 - y1;
    if dy.abs() < f64::EPSILON {
        let c = y1 + 26.0;
        let curve = [(x1, y1), (x1, c), (x2, c), (x2, y2 + 7.0)];
        return (cubic_d(&curve), cubic_hits(&curve, boxes));
    }
    let top = (x2, if dy > 0.0 { y2 - 7.0 } else { y2 + 7.0 });
    let side = (if dx >= 0.0 { x2 - 7.0 } else { x2 + 7.0 }, y2);
    let mut cands: Vec<Cubic> = vec![[a, (x1, y1 + dy / 2.0), (x2, y1 + dy / 2.0), top]];
    let mut s = y1.min(y2) + 11.0;
    while s < y1.max(y2) - 20.0 {
        cands.push([a, (x1, s), (x2, s), top]);
        s += LANE_PITCH;
    }
    cands.push([a, (x1, y2), (x1 + 0.35 * dx, y2), side]);
    cands.push([a, (x1 + 0.8 * dx, y1), (x2, y1 + 0.2 * dy), top]);
    // Tight corners: run the whole way along one axis before turning.
    cands.push([a, (x2, y1), (x2, y1), top]);
    cands.push([a, (x1, y2), (x1, y2), side]);
    let mut best: Option<(usize, Cubic)> = None;
    for c in cands {
        let h = cubic_hits(&c, boxes);
        if best.is_none_or(|(bh, _)| h < bh) {
            best = Some((h, c));
        }
    }
    best.map_or_else(|| (arc_path(a, b), usize::MAX), |(h, c)| (cubic_d(&c), h))
}

fn arc_style(kind: &str) -> (&'static str, &'static str, &'static str, &'static str) {
    // stroke, width, dash, marker
    match kind {
        "case" => ("#111317", "1.8", "", "url(#s1-arr-ink)"),
        "ref" => ("#3B71A8", "1.4", "5 3", "url(#s1-arr-steel)"),
        "notice" => ("#8B5E12", "1.4", "4 3", "url(#s1-arr-ochre)"),
        "fault" => ("#C9462D", "1.6", "2 3", "url(#s1-arr-vermilion)"),
        "trajectory" => ("#3B71A8", "1.2", "", ""),
        _ => ("#1A3D6B", "1.8", "", "url(#s1-arr-navy)"),
    }
}

/// SpaceX S-1 × Swiss Modernism Always-Drawn 6-Tier Interactive Constellation Map.
/// Six milestone lanes (판례 → 자치법규) with dotted callout stems, drawn in pure SVG so
/// visitors and non-JS crawlers see the full structure without scripts.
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

    let act_arts = g.law_articles.get("010513").map_or(0, std::vec::Vec::len);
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

    // (id, kind, accent, title, metric, sub)
    let texts: [(&str, &str, &str, &str, String, String); 12] = [
        (
            "case-cluster",
            "case",
            "#111317",
            "확정 판례 경로",
            format!("{}건 연결", cases.len()),
            "자본시장법 인용 추적".into(),
        ),
        (
            "law-010513",
            "act",
            "#1A3D6B",
            "자본시장법",
            format!("{}조 · 선 {}", comma(act_arts), comma(edge_total)),
            format!("Lean {}자리 · 검토 {}", comma(lean_slots), review_cnt),
        ),
        (
            "breadth-central",
            "breadth",
            "#3B6E74",
            "전 중앙법령 넓이층",
            format!(
                "{}법령 · 후보 {}",
                comma(central_laws),
                comma(central_faults)
            ),
            breadth.summary.as_ref().map_or_else(
                || "넓이층 미집계".into(),
                |b| {
                    format!(
                        "참조 {} · 확인 {}",
                        short_num(b.refs_total),
                        short_num(b.refs_ok)
                    )
                },
            ),
        ),
        (
            "deleg-domains",
            "domain",
            "#1A3D6B",
            "전문 분야 위임 묶음",
            format!("{}분야 · {}법령", deleg_domains, comma(deleg_statutes)),
            format!("{deleg_exams}개 시험·학습 범위"),
        ),
        (
            "law-010817",
            "decree",
            "#3B71A8",
            "자본시장법 시행령",
            format!("{}조 · 위임 연결", comma(dec_arts)),
            "대통령령 위임 구체화".into(),
        ),
        (
            "deleg-chains",
            "chain",
            "#1A3D6B",
            "상위법 숫자 범위 사슬",
            format!("경계 {} · 정리 {}", deleg_chains, comma(deleg_thms)),
            format!("총 {}위임 · Lean 4 판정", comma(deleg_total_chains)),
        ),
        (
            "law-010820",
            "rule",
            "#3B6E74",
            "자본시장법 시행규칙",
            format!("{}조 · 하위 기준", comma(rule_arts)),
            "총리령 세부 절차".into(),
        ),
        (
            "fault-ledger",
            "fault",
            "#C9462D",
            "오류·검토 대기 원장",
            format!("증명+기계 {}", comma(central_faults + ord_faults)),
            "근거 원문·SHA-256 첨부".into(),
        ),
        (
            "notice-fsc",
            "notice",
            "#8B5E12",
            "금융위·증선위 고시",
            format!("고시 위임 {}선", comma(notice_edges)),
            "행정규칙 위임 정류장".into(),
        ),
        (
            "hwp-tables",
            "hwp",
            "#3B6E74",
            "별표 결정표 실행화",
            format!("{}파일 · {}셀", deleg_hwp, comma(deleg_hwp_cells)),
            "건축·소방·중개보수 표".into(),
        ),
        (
            "ordinance-live",
            "ordinance",
            "#3B6E74",
            "전국 자치법규",
            format!("{}건 · 후보 {}", comma(ord_count), comma(ord_faults)),
            if breadth.ordin_summary.is_some() {
                format!("{ord_regions}개 지자체 · 조례 집계")
            } else {
                "자치법규 미집계".into()
            },
        ),
        (
            "deleg-values",
            "ordinance",
            "#3B6E74",
            "지자체 조례 수치",
            format!("{}개 추출값", comma(deleg_values)),
            format!("범위 밖 후보 {}건", comma(deleg_outside)),
        ),
    ];
    let dot = |id: &str| -> Option<(f64, f64)> {
        LAYOUT
            .iter()
            .find(|p| p.id == id)
            .map(|p| (p.x, lane_y(p.lane)))
    };
    // 글자 상자를 먼저 어림해, 곡선이 그 상자를 피하는 모양을 고르게 한다.
    let boxes = texts
        .iter()
        .filter_map(|(id, _, _, title, metric, sub)| {
            LAYOUT
                .iter()
                .find(|p| p.id == *id)
                .map(|p| node_text_box(p.x, lane_y(p.lane), title, metric, sub))
        })
        .collect::<Vec<_>>();

    let mut svg = String::with_capacity(16_000);
    svg.push_str("<figure class=\"s1-plate s1-plate--map\" aria-labelledby=\"plate-map-cap\">");
    svg.push_str("<div class=\"s1-plate-head\"><span class=\"eyebrow\">PLATE 01 · UNIFIED STATUTORY CONSTELLATION</span><figcaption id=\"plate-map-cap\">한국 법령 6단계 통합 관계 지도 — 점을 누르면 연결 궤적과 오른쪽 인스펙터가 함께 바뀝니다</figcaption></div>");
    svg.push_str(&format!(
        "<div class=\"s1-scroll\"><svg class=\"s1-svg s1-constellation\" viewBox=\"0 0 {} {}\" role=\"img\" aria-label=\"판례, 법률, 대통령령, 시행규칙, 고시·별표, 자치법규 6단계 법령 관계 지도\">",
        n(MAP_W),
        n(MAP_H)
    ));
    svg.push_str("<defs>");
    for (id, color) in [
        ("navy", "#1A3D6B"),
        ("steel", "#3B71A8"),
        ("ink", "#111317"),
        ("ochre", "#8B5E12"),
        ("vermilion", "#C9462D"),
    ] {
        svg.push_str(&format!(
            "<marker id=\"s1-arr-{id}\" viewBox=\"0 0 10 10\" refX=\"7\" refY=\"5\" markerWidth=\"7\" markerHeight=\"7\" orient=\"auto-start-reverse\"><path d=\"M1.5,1.5 L8,5 L1.5,8.5\" fill=\"none\" stroke=\"{color}\" stroke-width=\"1.5\"/></marker>"
        ));
    }
    svg.push_str("</defs>");

    // Column ruler: hairline verticals every 80 units, like a print plate grid.
    svg.push_str("<g class=\"s1-grid\" aria-hidden=\"true\">");
    let mut gx = AXIS_X0 + 42.0;
    while gx < AXIS_X1 {
        svg.push_str(&format!(
            "<line x1=\"{0}\" y1=\"28\" x2=\"{0}\" y2=\"{1}\"/>",
            n(gx),
            n(lane_y(5) + 22.0)
        ));
        gx += 80.0;
    }
    svg.push_str("</g>");

    // Lanes: pill label, axis with arrowhead (SpaceX S-1 "SPACE / CONNECTIVITY / AI").
    svg.push_str("<g class=\"s1-lanes\">");
    for (i, (num, ko, en)) in MAP_LANES.iter().enumerate() {
        let y = lane_y(i);
        svg.push_str(&format!(
            "<g class=\"s1-lane\" aria-label=\"{num} {en} · {ko}\"><rect class=\"s1-lane-pill\" x=\"8\" y=\"{}\" width=\"108\" height=\"26\" rx=\"3\"/>",
            n(y - 13.0)
        ));
        svg.push_str(&format!(
            "<text class=\"s1-t-num\" x=\"18\" y=\"{}\">{num}</text><text class=\"s1-t-lane\" x=\"40\" y=\"{}\">{ko}</text>",
            n(y + 4.0),
            n(y + 4.5)
        ));
        svg.push_str(&format!(
            "<line class=\"s1-axis\" x1=\"{}\" y1=\"{}\" x2=\"{}\" y2=\"{}\"/><path class=\"s1-axis-head\" d=\"M{},{} L{},{} L{},{}\"/></g>",
            n(AXIS_X0),
            n(y),
            n(AXIS_X1),
            n(y),
            n(AXIS_X1 - 7.0),
            n(y - 4.0),
            n(AXIS_X1),
            n(y),
            n(AXIS_X1 - 7.0),
            n(y + 4.0)
        ));
    }
    svg.push_str("</g>");

    // Connections (always drawn; JS only lights or dims them).
    svg.push_str("<g class=\"s1-arcs\">");
    for (from, to, kind) in MAP_ARCS {
        let (Some(a), Some(b)) = (dot(from), dot(to)) else {
            continue;
        };
        let (stroke, sw, dash, marker) = arc_style(kind);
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
            "<path class=\"map-arc map-arc--{kind}\" data-from=\"{from}\" data-to=\"{to}\" d=\"{}\" fill=\"none\" stroke=\"{stroke}\" stroke-width=\"{sw}\"{dash_attr}{mk_attr}/>",
            route_arc(a, b, &boxes).0
        ));
    }
    svg.push_str("</g>");

    // Nodes: dot on the lane axis, dotted stem up to a left-aligned callout.
    svg.push_str("<g class=\"s1-nodes\">");
    for (id, kind, accent, title, metric, sub) in &texts {
        let Some(p) = LAYOUT.iter().find(|p| p.id == *id) else {
            continue;
        };
        let y = lane_y(p.lane);
        let x = p.x;
        svg.push_str(&format!(
            "<g class=\"map-node\" data-entity-id=\"{}\" data-entity-kind=\"{}\" tabindex=\"0\" role=\"button\" aria-label=\"{} — {}\">",
            esc(id),
            esc(kind),
            esc(title),
            esc(metric)
        ));
        svg.push_str(&format!(
            "<rect class=\"map-node-box\" x=\"{}\" y=\"{}\" width=\"{}\" height=\"66\" rx=\"3\"/>",
            n(x - 8.0),
            n(y - 58.0),
            n(p.w + 8.0)
        ));
        svg.push_str(&format!(
            "<line class=\"s1-stem\" x1=\"{0}\" y1=\"{1}\" x2=\"{0}\" y2=\"{2}\"/>",
            n(x),
            n(y - 54.0),
            n(y - 5.0)
        ));
        svg.push_str(&format!(
            "<circle class=\"map-node-ring\" cx=\"{}\" cy=\"{}\" r=\"9\" stroke=\"{accent}\"/><circle class=\"map-node-dot\" cx=\"{}\" cy=\"{}\" r=\"4.5\" fill=\"{accent}\"/>",
            n(x),
            n(y),
            n(x),
            n(y)
        ));
        let tx = n(x + TEXT_DX);
        // 바탕색 외곽선: 어떤 곡선 위에서도 글자 둘레가 끊겨 선명하게 떨어진다.
        let halo = HALO;
        svg.push_str(&format!(
            "<text class=\"s1-t-title\" x=\"{tx}\"{halo} y=\"{}\">{}</text>",
            n(y - 40.0),
            esc(title)
        ));
        svg.push_str(&format!(
            "<text class=\"s1-t-metric\" x=\"{tx}\"{halo} y=\"{}\">{}</text>",
            n(y - 23.0),
            esc(metric)
        ));
        svg.push_str(&format!(
            "<text class=\"s1-t-sub\" x=\"{tx}\"{halo} y=\"{}\">{}</text>",
            n(y - 9.0),
            esc(sub)
        ));
        svg.push_str("</g>");
    }
    svg.push_str("</g>");

    // Footer axis and legend (S-1 baseline timeline).
    let fy = MAP_H - 28.0;
    svg.push_str(&format!(
        "<line class=\"s1-baseline\" x1=\"8\" y1=\"{0}\" x2=\"{1}\" y2=\"{0}\"/><circle class=\"s1-baseline-dot\" cx=\"8\" cy=\"{0}\" r=\"2.5\"/><circle class=\"s1-baseline-dot\" cx=\"{1}\" cy=\"{0}\" r=\"2.5\"/>",
        n(fy),
        n(AXIS_X1)
    ));
    let ly = n(fy + 18.0);
    svg.push_str(&format!(
        "<text class=\"s1-t-foot\" x=\"8\" y=\"{ly}\">상위 근거 → 하위 집행</text>"
    ));
    let legend = [
        (300.0, "#1A3D6B", "", "위임"),
        (380.0, "#3B71A8", "5 3", "참조"),
        (460.0, "#8B5E12", "4 3", "고시 위임"),
        (564.0, "#C9462D", "2 3", "검토 후보"),
        (668.0, "#3B71A8", "", "넓이 궤적"),
    ];
    for (lx, color, dash, label) in legend {
        let dash_attr = if dash.is_empty() {
            String::new()
        } else {
            format!(" stroke-dasharray=\"{dash}\"")
        };
        svg.push_str(&format!(
            "<line x1=\"{}\" y1=\"{}\" x2=\"{}\" y2=\"{}\" stroke=\"{color}\" stroke-width=\"1.6\"{dash_attr}/><text class=\"s1-t-foot\" x=\"{}\" y=\"{ly}\">{label}</text>",
            n(lx),
            n(fy + 14.0),
            n(lx + 22.0),
            n(fy + 14.0),
            n(lx + 28.0)
        ));
    }
    svg.push_str(&format!(
        "<text class=\"s1-t-foot\" x=\"{}\" y=\"{ly}\" text-anchor=\"end\">LEAN 4.35 · CANDIDATES ONLY</text>",
        n(AXIS_X1)
    ));
    svg.push_str("</svg></div></figure>");
    svg
}

/// Ref 1 (TOTAL ADAPTATION FINANCE FLOWS) Multi-Panel Swiss Statistical Bar Chart for breadth.html.
pub fn breadth_taxonomy_svg(breadth: &BreadthData) -> String {
    let Some(b) = &breadth.summary else {
        return String::new();
    };
    let mut svg = String::with_capacity(9_000);
    let cap = if let Some(o) = &breadth.ordin_summary {
        format!(
            "중앙 법령 {}건과 전국 자치법규 {}건({}개 지자체) 검토 대기 후보의 갈래·위계별 분포",
            comma(b.laws),
            comma(o.ordinances),
            comma(o.regions_covered)
        )
    } else {
        format!(
            "중앙 법령 {}건 검토 대기 후보의 갈래·위계별 분포",
            comma(b.laws)
        )
    };
    svg.push_str("<figure class=\"s1-plate\" aria-labelledby=\"plate-breadth-cap\">");
    svg.push_str(&format!(
        "<div class=\"s1-plate-head\"><div><span class=\"eyebrow\">PLATE 01 · FAULT TAXONOMY &amp; TIER DISTRIBUTION</span><figcaption id=\"plate-breadth-cap\">{}</figcaption></div><div class=\"s1-plate-kpis\"><span>중앙 후보 <strong class=\"num\">",
        esc(&cap)
    ));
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

        let raw_max = items.iter().map(|(_, v)| *v).max().unwrap_or(0);
        let max_v = raw_max.max(1);
        let min_v = items.iter().map(|(_, v)| *v).min().unwrap_or(0);

        // Extreme callout box (Ref 1 signature: MAX — MIN)
        svg.push_str(&format!(
            "<line x1=\"{px:.1}\" y1=\"92\" x2=\"{:.1}\" y2=\"92\" stroke=\"#2B2D31\" stroke-width=\"1\"/>",
            px + pw
        ));
        svg.push_str(&format!(
            "<text x=\"{:.1}\" y=\"111\" text-anchor=\"middle\" font-family=\"var(--font-mono)\" font-size=\"11\" font-weight=\"600\" fill=\"#111317\">MAX {}  <tspan fill=\"{color}\">━━</tspan>  MIN {}</text>",
            px + pw / 2.0,
            short_num(raw_max),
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

    svg.push_str("<text x=\"28\" y=\"346\" font-family=\"var(--font-mono)\" font-size=\"10\" fill=\"#5E626A\">SOURCE: 국가법령정보센터 원문 기반 집계 · ZERO LEGAL CONCLUSIONS (CANDIDATES ONLY)</text>");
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
            if breadth.ordin_summary.is_some() {
                "자치법규 전수 검증"
            } else {
                "자치법규 미집계"
            },
        ),
        (
            920,
            "#C9462D",
            "자치법규 총 후보",
            comma(breadth.ordin_summary.as_ref().map_or(0, |o| o.faults)),
            if let Some(o) = &breadth.ordin_summary {
                if o.regions_covered > 0 {
                    "지자체 원문 대조 대상"
                } else {
                    "자치법규 집계"
                }
            } else {
                "자치법규 미집계"
            },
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
    svg.push_str("<div class=\"s1-plate-head\"><span class=\"eyebrow\">PLATE 02 · 4-STAGE DELEGATION LADDER</span><figcaption id=\"plate-edu-cap\">법률에서 지자체 조례까지 이어지는 4단계 위임 사슬과 ");
    svg.push_str(&comma(t.exams));
    svg.push_str("개 시험·학습 범위</figcaption></div>");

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
            "01",
            "법률",
            format!(
                "{}개 중앙 법령 · {}개 분야",
                comma(t.statutes),
                comma(t.domains)
            ),
            "세무·관세·건축·소방·주택·산안·환경".to_owned(),
        ),
        (
            "02",
            "대통령령",
            format!(
                "{}개 위임 사슬 · 숫자 경계 {}건",
                comma(total_chains),
                comma(t.numeric_chains)
            ),
            "상위법이 주는 숫자 범위 [min, max]".to_owned(),
        ),
        (
            "03",
            "시행규칙·별표",
            format!(
                "HWP5/HWPX {}파일 · {}셀 결정표",
                t.hwp_files,
                comma(t.hwp_cells)
            ),
            "용도·시설·중개보수 기준표 실행화".to_owned(),
        ),
        (
            "04",
            "자치법규",
            format!(
                "지자체 추출 수치 {}건 · 범위 밖 후보 {}건",
                comma(t.numeric_values),
                comma(t.numeric_values_outside)
            ),
            format!(
                "Lean 4.35 커널 정리 {}개로 대조",
                comma(t.lean_kernel_theorems)
            ),
        ),
    ];
    let lane = |i: usize| 64.0 + 64.0 * i as f64;
    let pill_x = |i: usize| 8.0 + 56.0 * i as f64;
    let dot_x = |i: usize| pill_x(i) + 176.0 + 28.0;
    let h = lane(tracks.len() - 1) + 52.0;
    svg.push_str(&format!(
        "<div class=\"s1-scroll\"><svg class=\"s1-svg s1-ladder\" viewBox=\"0 0 800 {}\" role=\"img\" aria-label=\"법률, 대통령령, 시행규칙·별표, 자치법규 4단계 위임 학습 도표\">",
        n(h)
    ));
    svg.push_str("<defs><marker id=\"s1-arr-ladder\" viewBox=\"0 0 10 10\" refX=\"7\" refY=\"5\" markerWidth=\"7\" markerHeight=\"7\" orient=\"auto-start-reverse\"><path d=\"M1.5,1.5 L8,5 L1.5,8.5\" fill=\"none\" stroke=\"#1A3D6B\" stroke-width=\"1.5\"/></marker></defs>");
    svg.push_str("<g class=\"s1-grid\" aria-hidden=\"true\">");
    let mut gx = 40.0;
    while gx < 800.0 {
        svg.push_str(&format!(
            "<line x1=\"{0}\" y1=\"16\" x2=\"{0}\" y2=\"{1}\"/>",
            n(gx),
            n(h - 30.0)
        ));
        gx += 80.0;
    }
    svg.push_str("</g>");
    for i in 0..tracks.len() - 1 {
        svg.push_str(&format!(
            "<path class=\"s1-ladder-link\" d=\"{}\" marker-end=\"url(#s1-arr-ladder)\"/>",
            arc_path((dot_x(i), lane(i)), (dot_x(i + 1), lane(i + 1)))
        ));
    }
    for (i, (num, ko, metric, desc)) in tracks.iter().enumerate() {
        let y = lane(i);
        let px = pill_x(i);
        let dx = dot_x(i);
        svg.push_str(&format!(
            "<g class=\"s1-lane\"><rect class=\"s1-lane-pill\" x=\"{}\" y=\"{}\" width=\"176\" height=\"26\" rx=\"3\"/><text class=\"s1-t-num\" x=\"{}\" y=\"{}\">{num}</text><text class=\"s1-t-lane\" x=\"{}\" y=\"{}\">{ko}</text>",
            n(px),
            n(y - 13.0),
            n(px + 10.0),
            n(y + 4.0),
            n(px + 32.0),
            n(y + 4.5)
        ));
        svg.push_str(&format!(
            "<line class=\"s1-axis\" x1=\"{}\" y1=\"{}\" x2=\"792\" y2=\"{}\"/><path class=\"s1-axis-head\" d=\"M785,{} L792,{} L785,{}\"/>",
            n(px + 184.0),
            n(y),
            n(y),
            n(y - 4.0),
            n(y),
            n(y + 4.0)
        ));
        svg.push_str(&format!(
            "<circle class=\"map-node-dot\" cx=\"{}\" cy=\"{}\" r=\"4.5\" fill=\"#1A3D6B\"/>",
            n(dx),
            n(y)
        ));
        svg.push_str(&format!(
            "<text class=\"s1-t-title\" x=\"{}\" y=\"{}\"{HALO}>{}</text><text class=\"s1-t-sub\" x=\"{}\" y=\"{}\"{HALO}>{}</text></g>",
            n(dx + 12.0),
            n(y - 24.0),
            esc(metric),
            n(dx + 12.0),
            n(y - 9.0),
            esc(desc)
        ));
    }
    let fy = h - 22.0;
    svg.push_str(&format!(
        "<line class=\"s1-baseline\" x1=\"8\" y1=\"{0}\" x2=\"792\" y2=\"{0}\"/><text class=\"s1-t-foot\" x=\"8\" y=\"{1}\">모법 근거 → 위임 범위 → 지자체 집행 → Lean 커널 대조</text>",
        n(fy),
        n(fy + 16.0)
    ));
    svg.push_str("</svg></div></figure>");
    svg
}
