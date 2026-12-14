use crate::{
    cases::CaseEntry,
    config::Jurisdiction,
    graph::{Graph, Target, art_id, number_key},
    html::{esc, link},
};
use std::collections::{BTreeMap, BTreeSet};

pub const RULES: &str = r#"<p>출발 자리 S(조 하나, 판례면 참조조문이 이은 조들)에서:</p>
<ol><li><strong>아래로 위임</strong>: S에서 나가는 <code>delegation</code> 선을 따라 내려가고, 닿은 조에서 다시 <code>delegation</code>을 따라 내려간다(3단까지). 닿은 조에서 나가는 <code>notice_delegation</code>은 「○○ 고시 · 자료 없음」 정류장에서 멈춘다.</li>
<li><strong>위에서 위임</strong>: S로 들어오는 <code>delegation</code> 선을 거슬러 올라간다(3단까지).</li>
<li><strong>참조</strong>(조문 쪽에서만): S에서 나가는 <code>reference</code> 선 한 번(「이 조가 가리키는 곳」), S로 들어오는 <code>reference</code> 선 한 번(「이 조를 가리키는 곳」)을 따로 보인다. 판례 쪽에서는 참조를 그리지 않고 수와 조 쪽 링크만 적는다.</li>
<li><strong>바깥 법령</strong>: S에서 나가는 <code>external_reference</code>는 「「법령 이름」 제N조 · 자료 없음」 정류장에서 멈춘다. 위계(법률·시행령)를 짐작하지 않고 <code>아직 싣지 않은 법령</code> 열에 둔다.</li>
<li><strong>판례 참조조문</strong>(판례 쪽): 판례 정류장 → 참조조문 글자를 조각낸 자리. 그래프에 없는 조각은 「자료에 없음」으로 남기고 다른 자리로 바꿔 잇지 않는다.</li>
<li>원본에 없는 선 종류는 만들지 않는다. 원본 선 종류는 <code>reference</code>·<code>external_reference</code>·<code>delegation</code>·<code>notice_delegation</code> 넷이다. 「준용」은 원본에 따로 없어서 지금은 그리지 않는다(원본 파서가 나누면 붙인다).</li>
<li>노선도는 <strong>현행 조문 기준</strong>이다. 판례는 선고 당시 조문을 가리키므로 지금 조문과 다를 수 있다 — 판례 노선도마다 이 줄을 보인다.</li>
<li>이웃하지 않은 열 사이 선은 가운데 열의 정류장을 가로지르지 않도록 그림 위쪽 「버스 길」(열 이름과 첫 정류장 사이)로 넘어간다.</li>
<li>열마다 정류장은 24개까지 그리고, 넘으면 마지막 정류장을 「외 N곳 · 목록에서 보기」로 둔다. 목록은 모두 싣는다.</li></ol>"#;
pub const GROUPS: [&str; 7] = [
    "아래로 위임",
    "위에서 위임",
    "이 조가 가리키는 곳",
    "이 조를 가리키는 곳",
    "고시로 맡김 · 자료 없음",
    "바깥 법령 · 자료 없음",
    "자료에 없음",
];
#[derive(Clone, Debug)]
pub struct Stop {
    pub key: String,
    pub col: String,
    pub name: String,
    pub full_name: String,
    pub href: Option<String>,
    pub start: bool,
    pub stub: bool,
}
#[derive(Clone, Debug, PartialEq, Eq, PartialOrd, Ord)]
pub struct Line {
    pub from: String,
    pub to: String,
    pub kind: String,
}
#[derive(Default)]
pub struct Route {
    pub stops: BTreeMap<String, Stop>,
    pub lines: BTreeSet<Line>,
    pub groups: BTreeMap<usize, BTreeSet<usize>>,
    pub case_references: Vec<(String, usize)>,
}
fn article_stop(g: &Graph, id: &str, start: bool) -> Option<Stop> {
    let a = g.articles.get(id)?;
    let law = g.laws.get(&a.law)?;
    let card = g.cards.get(*g.card_index.get(&a.law)?)?;
    let article_name = g.article_name(id);
    let name = match card.municipality.as_deref() {
        Some(muni) => {
            let short_muni = muni.split_whitespace().last().unwrap_or(muni);
            format!("{short_muni} · {article_name}")
        }
        None => article_name.clone(),
    };
    Some(Stop {
        key: id.into(),
        col: card.col.clone(),
        full_name: format!("{} {article_name}", law.name),
        name,
        href: g.href(id),
        start,
        stub: false,
    })
}
fn add_article(r: &mut Route, g: &Graph, id: &str, start: bool) {
    if let Some(stop) = article_stop(g, id, start) {
        r.stops
            .entry(id.into())
            .and_modify(|s| s.start |= start)
            .or_insert(stop);
    }
}
fn add_edge(r: &mut Route, g: &Graph, index: usize, group: usize) {
    let Some(e) = g.edges.get(index) else { return };
    let Some(target) = g.targets.get(index) else {
        return;
    };
    let Some(from) = art_id(&e.from) else { return };
    if matches!(target,Target::Article(to) if from==to) {
        return;
    }
    r.groups.entry(group).or_default().insert(index);
    let to = match target {
        Target::Article(to) => {
            add_article(r, g, to, false);
            to.clone()
        }
        Target::Stub(key, chip) => {
            let Some(card) = g.card_index.get(key).and_then(|i| g.cards.get(*i)) else {
                return;
            };
            let stop_key = format!("{key}#{chip}");
            let name = if chip.is_empty() {
                card.name.clone()
            } else {
                format!("「{}」 {chip}", card.name)
            };
            r.stops.entry(stop_key.clone()).or_insert(Stop {
                key: stop_key.clone(),
                col: card.col.clone(),
                name: name.clone(),
                full_name: format!("{name} · 자료 없음"),
                href: None,
                start: false,
                stub: true,
            });
            stop_key
        }
        Target::Missing => return,
    };
    add_article(r, g, from, false);
    r.lines.insert(Line {
        from: from.into(),
        to,
        kind: e.kind.clone(),
    });
}
pub fn calculate(g: &Graph, starts: &BTreeSet<String>, case: Option<&CaseEntry>) -> Route {
    let mut r = Route::default();
    for a in starts {
        add_article(&mut r, g, a, true);
    }
    for (down, group) in [(true, 0), (false, 1)] {
        let mut visited = starts.clone();
        let mut layer = starts.clone();
        for _ in 0..3 {
            let mut next = BTreeSet::new();
            for a in &layer {
                let edges = if down {
                    g.outgoing.get(a)
                } else {
                    g.incoming.get(a)
                };
                for &i in edges.into_iter().flatten() {
                    let e = &g.edges[i];
                    if e.kind != "delegation" {
                        continue;
                    }
                    if let Target::Article(to) = &g.targets[i] {
                        let neighbor = if down {
                            Some(to.as_str())
                        } else {
                            art_id(&e.from)
                        };
                        if let Some(neighbor) = neighbor.filter(|n| *n != a) {
                            add_edge(&mut r, g, i, group);
                            if visited.insert(neighbor.into()) {
                                next.insert(neighbor.into());
                            }
                        }
                    } else if down && matches!(g.targets[i], Target::Missing) {
                        add_edge(&mut r, g, i, 6);
                    }
                }
            }
            layer = next;
        }
        if down {
            for a in visited {
                for &i in g.outgoing.get(&a).into_iter().flatten() {
                    if g.edges[i].kind == "notice_delegation" {
                        let group = if matches!(g.targets[i], Target::Missing) {
                            6
                        } else {
                            4
                        };
                        add_edge(&mut r, g, i, group);
                    }
                }
            }
        }
    }
    for a in starts {
        let mut refs = BTreeSet::new();
        for &i in g.outgoing.get(a).into_iter().flatten() {
            let e = &g.edges[i];
            if matches!(g.targets[i], Target::Missing) {
                add_edge(&mut r, g, i, 6);
            } else if e.kind == "external_reference" {
                add_edge(&mut r, g, i, 5);
            } else if e.kind == "reference" && matches!(&g.targets[i],Target::Article(to) if to!=a)
            {
                refs.insert(i);
                if case.is_none() {
                    add_edge(&mut r, g, i, 2);
                }
            }
        }
        for &i in g.incoming.get(a).into_iter().flatten() {
            if g.edges[i].kind == "reference" && art_id(&g.edges[i].from) != Some(a) {
                refs.insert(i);
                if case.is_none() {
                    add_edge(&mut r, g, i, 3);
                }
            }
        }
        if case.is_some() {
            r.case_references.push((a.clone(), refs.len()));
        }
    }
    if let Some(case) = case {
        let key = format!("case:{}", case.case.prec_id);
        r.stops.insert(
            key.clone(),
            Stop {
                key: key.clone(),
                col: "case".into(),
                name: case.case.case_no.clone(),
                full_name: format!("{} {}", case.case.case_no, case.case.case_name),
                href: Some(format!("case/{}.html", case.case.prec_id)),
                start: true,
                stub: false,
            },
        );
        for a in starts {
            r.lines.insert(Line {
                from: key.clone(),
                to: a.clone(),
                kind: "case".into(),
            });
        }
    }
    r
}
pub fn kind_class(kind: &str) -> &str {
    match kind {
        "reference" => "ref",
        "delegation" => "deleg",
        "notice_delegation" => "notice",
        "external_reference" => "ext",
        "case" => "case",
        _ => "",
    }
}
pub fn kind_label(kind: &str) -> &str {
    match kind {
        "reference" => "참조",
        "delegation" => "위임",
        "notice_delegation" => "고시 위임",
        "external_reference" => "바깥 법령 참조",
        "case" => "판례 참조조문",
        _ => kind,
    }
}
pub fn legend_items() -> String {
    ["delegation", "reference", "notice_delegation", "external_reference", "case"]
        .iter()
        .map(|kind| format!("<li><svg class=\"legend-swatch\" viewBox=\"0 0 32 12\" aria-hidden=\"true\"><path class=\"ln ln--{}\" d=\"M2 6H30\"/></svg>{}</li>", kind_class(kind), kind_label(kind)))
        .collect()
}
pub fn short(s: &str) -> String {
    if s.chars().count() > 18 {
        format!("{}…", s.chars().take(18).collect::<String>())
    } else {
        s.into()
    }
}
type Point = (i32, i32);
const PITCH: i32 = 320;
const BOX_WIDTH: i32 = 228;
const LEFT: i32 = 8;
const FIRST_ROW: i32 = 60;
fn towards(a: Point, b: Point, d: i32) -> Point {
    let dx = b.0 - a.0;
    let dy = b.1 - a.1;
    (
        a.0 + dx.signum() * d.min(dx.abs()),
        a.1 + dy.signum() * d.min(dy.abs()),
    )
}
fn rounded(points: &[Point]) -> String {
    let Some(first) = points.first() else {
        return String::new();
    };
    let mut d = format!("M {} {}", first.0, first.1);
    for p in points.windows(3) {
        let (a, b, c) = (p[0], p[1], p[2]);
        let distance = |a: Point, b: Point| (a.0 - b.0).abs() + (a.1 - b.1).abs();
        let radius = 6.min(distance(a, b) / 2).min(distance(b, c) / 2);
        let before = towards(b, a, radius);
        let after = towards(b, c, radius);
        d.push_str(&format!(
            " L {} {} Q {} {} {} {}",
            before.0, before.1, b.0, b.1, after.0, after.1
        ));
    }
    if let Some(last) = points.last() {
        d.push_str(&format!(" L {} {}", last.0, last.1));
    }
    d
}
pub fn path(from: Point, to: Point, lane: i32) -> String {
    let right = LEFT + BOX_WIDTH;
    let gap = PITCH - BOX_WIDTH;
    let offset = lane - 10;
    let from = (from.0, from.1 + lane / 5 * 4 - 8);
    let to = (to.0, to.1 + lane / 5 * 4 - 8);
    if from.0 == to.0 {
        let x = from.0 + right;
        let turn = x + 10 + lane;
        rounded(&[(x, from.1), (turn, from.1), (turn, to.1), (x, to.1)])
    } else {
        let (a, b) = if from.0 < to.0 {
            (from.0 + right, to.0 + LEFT)
        } else {
            (from.0 + LEFT, to.0 + right)
        };
        if (from.0 - to.0).abs() > PITCH {
            let dir = (b - a).signum();
            let exit = a + dir * (gap / 2) + offset;
            let enter = b - dir * (gap / 2) + offset;
            let bus = 24 + lane;
            return rounded(&[
                (a, from.1),
                (exit, from.1),
                (exit, bus),
                (enter, bus),
                (enter, to.1),
                (b, to.1),
            ]);
        }
        if from.1 == to.1 {
            return format!("M {a} {} H {b}", from.1);
        }
        let mid = (a + b) / 2 + offset;
        rounded(&[(a, from.1), (mid, from.1), (mid, to.1), (b, to.1)])
    }
}
pub fn svg(route: &Route, j: &Jurisdiction, root: &str) -> String {
    let case_route = route.stops.values().any(|s| s.col == "case");
    let origin = |s: &Stop| if case_route { s.col == "case" } else { s.start };
    let mut priority = BTreeMap::<&str, u8>::new();
    for line in &route.lines {
        let rank = match line.kind.as_str() {
            "delegation" => 1,
            "case" => 2,
            "reference" => 3,
            _ => 4,
        };
        for key in [&line.from, &line.to] {
            let p = priority.entry(key).or_insert(rank);
            *p = (*p).min(rank);
        }
    }
    let cols = std::iter::once(("case", "판례"))
        .chain(j.columns.iter().map(|c| (c.key.as_str(), c.label.as_str())))
        .chain(std::iter::once((
            j.outside_column.key.as_str(),
            j.outside_column.label.as_str(),
        )))
        .filter(|(key, _)| route.stops.values().any(|s| s.col == *key))
        .collect::<Vec<_>>();
    let mut positions = BTreeMap::new();
    let mut stops = String::new();
    let mut max_rows = 0;
    for (col, (key, label)) in cols.iter().enumerate() {
        let x = (col as i32) * PITCH;
        stops.push_str(&format!(
            "<text class=\"col-label\" x=\"{}\" y=\"16\">{}</text>",
            x + 8,
            esc(label)
        ));
        let mut rows = route
            .stops
            .values()
            .filter(|s| s.col == *key)
            .collect::<Vec<_>>();
        let order = |a: &&Stop, b: &&Stop| {
            a.key
                .split('#')
                .next()
                .cmp(&b.key.split('#').next())
                .then_with(|| number_key(&a.key).cmp(&number_key(&b.key)))
                .then_with(|| a.key.cmp(&b.key))
        };
        let count = rows.len();
        let more = count.saturating_sub(23);
        if count > 24 {
            let rank = |s: &Stop| {
                if origin(s) {
                    0
                } else {
                    priority.get(s.key.as_str()).copied().unwrap_or(4)
                }
            };
            rows.sort_by(|a, b| rank(a).cmp(&rank(b)).then_with(|| order(a, b)));
            rows.truncate(23);
        }
        rows.sort_by(order);
        max_rows = max_rows.max(count.min(24));
        for (i, s) in rows.iter().enumerate() {
            let y = FIRST_ROW + i as i32 * 30;
            positions.insert(s.key.clone(), (x, y + 11));
            let group = format!(
                "<g class=\"st{}{}\"><rect x=\"{}\" y=\"{y}\" width=\"{BOX_WIDTH}\" height=\"22\" rx=\"6\"/><text x=\"{}\" y=\"{}\">{}</text><title>{}</title></g>",
                if origin(s) {
                    " st--origin"
                } else if s.start {
                    " st--start"
                } else {
                    ""
                },
                if s.stub { " st--stub" } else { "" },
                x + 8,
                x + 16,
                y + 11,
                esc(&short(&s.name)),
                esc(&s.full_name)
            );
            if let Some(href) = &s.href {
                stops.push_str(&format!(
                    "<a href=\"{}{}\">{group}</a>",
                    esc(root),
                    esc(href)
                ));
            } else {
                stops.push_str(&group);
            }
        }
        if count > 24 {
            let y = FIRST_ROW + 23 * 30;
            stops.push_str(&format!("<a href=\"#route-lists\"><g class=\"st st--more\"><rect x=\"{}\" y=\"{y}\" width=\"{BOX_WIDTH}\" height=\"22\" rx=\"6\"/><text x=\"{}\" y=\"{}\">외 {more}곳 · 목록에서 보기</text></g></a>",x+8,x+16,y+11));
        }
    }
    let mut lines = String::new();
    for line in &route.lines {
        if let (Some(a), Some(b)) = (positions.get(&line.from), positions.get(&line.to)) {
            let lane = match line.kind.as_str() {
                "reference" => 0,
                "delegation" => 5,
                "notice_delegation" => 10,
                "external_reference" => 15,
                _ => 20,
            };
            lines.push_str(&format!(
                "<path class=\"ln ln--{}\" d=\"{}\"/>",
                kind_class(&line.kind),
                path(*a, *b, lane)
            ));
        }
    }
    let w = cols.len().saturating_sub(1) * PITCH as usize + (LEFT + BOX_WIDTH + 40) as usize;
    let h = FIRST_ROW as usize + max_rows * 30 + 8;
    format!(
        "<svg class=\"route-svg\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 {w} {h}\" width=\"{w}\" height=\"{h}\" role=\"img\" aria-label=\"현행 조문 기준 노선도\">{lines}{stops}</svg>"
    )
}
pub fn render(route: &Route, g: &Graph, j: &Jurisdiction, root: &str) -> String {
    let mut body = format!(
        "<p class=\"note\">현행 조문 기준 · 판례는 선고 당시 조문과 다를 수 있다.</p><figure class=\"route\"><div class=\"route-scroll\">{}</div><figcaption><ul class=\"legend\">",
        svg(route, j, root)
    );
    body.push_str(&legend_items());
    body.push_str(&format!("</ul><details class=\"route-rule\"><summary>경로 규칙</summary>{RULES}</details></figcaption></figure><div class=\"route-lists\" id=\"route-lists\">"));
    for (group, title) in GROUPS.iter().enumerate() {
        let ids = route.groups.get(&group);
        let n = ids.map_or(0, BTreeSet::len);
        body.push_str(&format!(
            "<section class=\"route-group\"><h3>{title}<span class=\"count\">{n}</span></h3><ul>"
        ));
        for &i in ids.into_iter().flatten() {
            let e = &g.edges[i];
            let target = &g.targets[i];
            let label = match target {
                Target::Article(a) => {
                    let id = e.to.as_deref().unwrap_or(a);
                    let other = if group == 1 || group == 3 {
                        &e.from
                    } else {
                        id
                    };
                    let name = art_id(other)
                        .and_then(|a| g.articles.get(a))
                        .and_then(|a| g.laws.get(&a.law))
                        .map_or("", |l| l.name.as_str());
                    link(
                        g.href(other).map(|h| format!("{root}{h}")).as_deref(),
                        &format!("{name} {}", crate::graph::place(other, &j.subitem_letters)),
                    )
                }
                Target::Stub(key, chip) => {
                    let name = g
                        .card_index
                        .get(key)
                        .and_then(|i| g.cards.get(*i))
                        .map_or(key.as_str(), |c| c.name.as_str());
                    esc(&format!("{name} {chip} · 자료 없음"))
                }
                Target::Missing => esc(&format!(
                    "{} · 자료에 없음",
                    e.target_label
                        .as_deref()
                        .or(e.to.as_deref())
                        .unwrap_or("미확인")
                )),
            };
            let source = crate::graph::place(&e.from, &j.subitem_letters);
            let source = link(
                g.href(&e.from).map(|h| format!("{root}{h}")).as_deref(),
                &source,
            );
            body.push_str(&format!(
                "<li>{label}<span class=\"ev\">{} · 출발 자리 {source}</span></li>",
                esc(&e.evidence)
            ));
        }
        body.push_str("</ul></section>");
    }
    if !route.case_references.is_empty() {
        body.push_str(&format!("<section class=\"route-group\"><h3>참조선 수 (조 쪽에서 보기)<span class=\"count\">{}</span></h3><ul>", route.case_references.len()));
        for (a, n) in &route.case_references {
            body.push_str(&format!(
                "<li>{}<span class=\"ev\">참조선 {n}개</span></li>",
                link(
                    g.href(a).map(|h| format!("{root}{h}")).as_deref(),
                    &g.article_name(a)
                )
            ));
        }
        body.push_str("</ul></section>");
    }
    body.push_str("</div>");
    body
}
