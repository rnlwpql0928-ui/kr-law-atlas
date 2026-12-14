use crate::{
    breadth::{BreadthData, family_label, kind_label, method_label},
    cases::{CaseEntry, date},
    config::{Config, Jurisdiction},
    graph::{Article, Card, Graph, KINDS, Target, art_id, number_key, place},
    html::{Frame, comma, crumbs, dl_entry, esc, frame, json_script, link, wrapped_entry},
    lean::{ExampleKind, Lean, ReviewEntry},
    route,
};
use serde_json::{Value, json};
use std::collections::{BTreeMap, BTreeSet};
pub type Outputs = BTreeMap<String, Vec<u8>>;
pub struct Site<'a> {
    pub c: &'a Config,
    pub j: &'a Jurisdiction,
    pub g: &'a Graph,
    pub lean: &'a Lean,
    pub cases: &'a [CaseEntry],
    pub breadth: &'a BreadthData,
    pub base: Option<&'a str>,
}
impl Site<'_> {
    pub fn counts(&self) -> Value {
        let mut edges = BTreeMap::new();
        for kind in KINDS {
            edges.insert(kind, 0usize);
        }
        for e in &self.g.edges {
            *edges.entry(&e.kind).or_default() += 1;
        }
        let mut statuses = BTreeMap::<&str, usize>::new();
        for (_, s) in &self.lean.sources {
            for slot in &s.slots {
                *statuses.entry(&slot.status).or_default() += 1;
            }
        }
        let translated = self
            .g
            .articles
            .values()
            .map(|a| self.lean.count(&a.nodes).0)
            .sum::<usize>();
        let mut counts = json!({"laws":self.g.laws.len(),"articles":self.g.articles.len(),"nodes":self.g.nodes.len(),"positions":self.g.articles.values().map(|a|a.nodes.len()).sum::<usize>(),"edges":edges,"lean_files":self.lean.sources.len(),"lean_statuses":statuses,"lean_translated":translated,"reviews":self.lean.reviews.len(),"cases":self.cases.len()});
        if let Some(b) = &self.breadth.summary {
            counts["breadth"] = json!({"laws":b.laws,"articles":b.articles,"places":b.places,"faults":b.faults,"fault_rows":self.breadth.fault_total});
        }
        if let Some(o) = &self.breadth.ordin_summary {
            counts["ordinances"] = json!({"ordinances":o.ordinances,"regions":o.regions_covered,"articles":o.articles,"places":o.places,"faults":o.faults,"index_rows":self.breadth.ordinances.len(),"fault_rows":self.breadth.ordin_fault_total});
        }
        counts
    }
    fn page(
        &self,
        outputs: &mut Outputs,
        path: &str,
        page: &str,
        title: &str,
        description: &str,
        body: &str,
    ) {
        let root = match page {
            "article" => "../../",
            "law" | "case" => "../",
            _ => "",
        };
        outputs.insert(
            path.into(),
            frame(
                self.c,
                Frame {
                    page,
                    path,
                    title,
                    description,
                    root,
                    base: self.base,
                    has_breadth: self.breadth.has_page(),
                },
                body,
            )
            .into_bytes(),
        );
    }
    fn label(&self, a: &Article) -> String {
        let (k, _) = self.lean.count(&a.nodes);
        if k == 0 {
            "구조만".into()
        } else {
            format!("Lean 옮김 {}/{} 자리", comma(k), comma(a.nodes.len()))
        }
    }
    fn lean_badge(&self, a: &Article) -> String {
        let class = if self.lean.count(&a.nodes).0 > 0 {
            "lean"
        } else {
            "struct"
        };
        format!(
            "<span class=\"badge badge--{class}\">{}</span>",
            esc(&self.label(a))
        )
    }
    fn article_node_link(&self, id: &str, a: &Article, root: &str) -> String {
        if let Some(suffix) = id
            .strip_prefix(&a.id)
            .filter(|s| s.is_empty() || s.starts_with('-'))
        {
            let href = if suffix.is_empty() {
                "#main".into()
            } else {
                format!("#n{suffix}")
            };
            return link(Some(&href), &place(id, &self.j.subitem_letters));
        }
        self.node_link(id, root)
    }
    fn node_link(&self, id: &str, root: &str) -> String {
        let name = art_id(id)
            .and_then(|a| self.g.articles.get(a))
            .and_then(|a| self.g.laws.get(&a.law))
            .map_or("", |l| l.name.as_str());
        let href = self
            .g
            .nodes
            .contains_key(id)
            .then(|| self.g.href(id))
            .flatten()
            .map(|h| format!("{root}{h}"));
        link(
            href.as_deref(),
            &format!("{name} {}", place(id, &self.j.subitem_letters)),
        )
    }
    fn summary(&self) -> Vec<(String, usize)> {
        let positions = self.g.articles.values().map(|a| a.nodes.len()).sum();
        let translated = self
            .g
            .articles
            .values()
            .map(|a| self.lean.count(&a.nodes).0)
            .sum();
        let mut v = vec![
            ("법령 수".into(), self.g.laws.len()),
            ("조 수".into(), self.g.articles.len()),
            ("자리 수".into(), positions),
            ("선 수".into(), self.g.edges.len()),
        ];
        for k in KINDS {
            v.push((
                route::kind_label(k).into(),
                self.g.edges.iter().filter(|e| e.kind == k).count(),
            ));
        }
        v.extend([
            ("Lean 옮긴 자리 수".into(), translated),
            ("검토 대기 건 수".into(), self.lean.reviews.len()),
            ("판례 경로 예 수".into(), self.cases.len()),
        ]);
        v
    }
    fn law_stats(&self, key: &str) -> (usize, usize, usize, usize) {
        let arts = self.g.law_articles.get(key).map_or(&[][..], Vec::as_slice);
        let mut positions = 0;
        let mut translated = 0;
        for a in arts {
            if let Some(a) = self.g.articles.get(a) {
                positions += a.nodes.len();
                translated += self.lean.count(&a.nodes).0;
            }
        }
        (
            arts.len(),
            positions,
            translated,
            self.lean.crosscheck.laws.get(key).copied().unwrap_or(0),
        )
    }
    fn facts(&self, key: &str, wrapped: bool) -> String {
        let (a, n, l, r) = self.law_stats(key);
        [
            ("조", a),
            ("자리", n),
            ("Lean 옮긴 자리", l),
            ("검토 대기 건", r),
        ]
        .iter()
        .map(|(label, num)| {
            if wrapped {
                wrapped_entry(label, &comma(*num))
            } else {
                dl_entry(label, &comma(*num))
            }
        })
        .collect()
    }
    fn card(&self, card: &Card, root: &str, open: bool) -> String {
        let index = self.g.card_index.get(&card.key).copied().unwrap_or(0);
        if card.stub.is_some() {
            let mut s = format!(
                "<div class=\"card card--stub\" data-law=\"{index}\"><p class=\"card-name\">{}</p><p class=\"card-facts\"><span class=\"badge badge--stub\">자료 없음</span> 받은 선 {}곳</p>",
                esc(&card.name),
                comma(card.received)
            );
            if !card.chips.is_empty() {
                let mut chips = card.chips.iter().collect::<Vec<_>>();
                chips.sort_by_key(|chip| number_key(chip));
                s.push_str("<ul class=\"chips\">");
                for chip in chips.iter().take(12) {
                    s.push_str(&format!(
                        "<li>{}</li>",
                        esc(&place(chip, &self.j.subitem_letters))
                    ));
                }
                if chips.len() > 12 {
                    s.push_str(&format!("<li>외 {}</li>", chips.len() - 12));
                }
                s.push_str("</ul>");
            }
            s.push_str("</div>");
            return s;
        }
        let Some(law) = self.g.laws.get(&card.key) else {
            return String::new();
        };
        let mut s = if open {
            format!(
                "<div class=\"card card--open\" id=\"law-{}\" data-law=\"{index}\"><div class=\"card-sum\">",
                esc(&card.key)
            )
        } else {
            format!(
                "<details class=\"card\" id=\"law-{}\" data-law=\"{index}\"><summary class=\"card-sum\">",
                esc(&card.key)
            )
        };
        s.push_str(&format!("<span class=\"card-name\">{}</span><span class=\"badge badge--tier\">{}</span><dl class=\"card-facts\">{}</dl>{}<div class=\"minimap\" role=\"group\" aria-label=\"{} 조문 미니맵\">",esc(&law.name),esc(&law.kind_name),self.facts(&card.key,true),if open{"</div>"}else{"</summary>"},esc(&law.name)));
        let arts = self
            .g
            .law_articles
            .get(&card.key)
            .map_or(&[][..], Vec::as_slice);
        let max = arts
            .iter()
            .filter_map(|id| self.g.articles.get(id))
            .map(|a| a.chars)
            .max()
            .unwrap_or(0);
        for chunk in arts.chunks(50) {
            let first = chunk
                .first()
                .and_then(|a| self.g.nodes.get(a))
                .map_or("", |n| n.label.as_str());
            s.push_str(&format!(
                "<div class=\"mm-row\"><span class=\"mm-label\">{}</span><span class=\"mm-ticks\">",
                esc(first)
            ));
            for id in chunk {
                let (Some(a), Some(n), Some(i)) = (
                    self.g.articles.get(id),
                    self.g.nodes.get(id),
                    self.g.art_index.get(id),
                ) else {
                    continue;
                };
                let height = if max == 0 {
                    0.0
                } else {
                    (a.chars as f64).sqrt() / (max as f64).sqrt()
                };
                let has_lean = self.lean.count(&a.nodes).0 > 0;
                let review = self.lean.review_ids(id).len();
                let mut label = format!("{} · {}자", self.g.article_name(id), comma(a.chars));
                if has_lean {
                    label.push_str(" · Lean 옮김");
                }
                if review > 0 {
                    label.push_str(&format!(" · 검토 대기 {review}건"));
                }
                if n.deleted {
                    label.push_str(" · 삭제");
                }
                s.push_str(&format!("<a class=\"tick\" data-i=\"{i}\" href=\"{root}a/{}/{}.html\" aria-label=\"{}\" title=\"{}\" style=\"--h:{height:.2}\"{}{}{}></a>",esc(&a.law),esc(&a.key),esc(&label),esc(&label),if has_lean{" data-lean"}else{""},if review>0{" data-review"}else{""},if n.deleted{" data-deleted"}else{""}));
            }
            s.push_str("</span></div>");
        }
        s.push_str(&format!(
            "</div><p class=\"card-more\"><a href=\"{root}law/{}.html\">조 목록 보기</a></p>{}",
            esc(&card.key),
            if open { "</div>" } else { "</details>" }
        ));
        s
    }
    fn municipality_groups(&self, col: &str, cards: &[&Card]) -> String {
        let mut regions = BTreeMap::<_, usize>::new();
        let mut groups = BTreeMap::<_, Vec<_>>::new();
        for &card in cards {
            let (region_code, region, _, _) = card.municipality_key();
            *regions.entry((region_code, region)).or_default() += 1;
            groups
                .entry(card.municipality_key())
                .or_default()
                .push(card);
        }
        let col = esc(col);
        let mut s = format!(
            "<div class=\"region-filter\" data-region-filter><label class=\"field-label\" for=\"region-select-{col}\">지역 고르기</label><select class=\"input region-select\" id=\"region-select-{col}\" data-col-filter=\"{col}\"><option value=\"\">전체 지역 ({}건)</option>",
            comma(cards.len())
        );
        for ((code, region), count) in regions {
            s.push_str(&format!(
                "<option value=\"{}\">{} ({}건)</option>",
                esc(code),
                esc(region),
                comma(count)
            ));
        }
        s.push_str("</select></div>");
        for ((region_code, _, lg_code, name), cards) in groups {
            s.push_str(&format!(
                "<details class=\"muni-group\" data-region=\"{}\" data-lg=\"{}\"><summary class=\"muni-sum\"><span class=\"muni-name\">{}</span><span class=\"badge\">자치법규 {}건</span></summary><div class=\"muni-cards\">",
                esc(region_code),
                esc(lg_code),
                esc(name),
                comma(cards.len())
            ));
            for card in cards {
                s.push_str(&self.card(card, "", false));
            }
            s.push_str("</div></details>");
        }
        s
    }
    fn ordinance_index_groups(&self, col: &str) -> String {
        let mut regions = BTreeMap::<(&str, &str), usize>::new();
        let mut groups = BTreeMap::<(&str, &str, &str, &str), Vec<_>>::new();
        for row in &self.breadth.ordinances {
            *regions
                .entry((row.region_code.as_str(), row.region.as_str()))
                .or_default() += 1;
            groups
                .entry((
                    row.region_code.as_str(),
                    row.region.as_str(),
                    row.lg_code.as_str(),
                    row.municipality.as_str(),
                ))
                .or_default()
                .push(row);
        }
        let col = esc(col);
        let mut s = format!(
            "<div class=\"region-filter\" data-region-filter><label class=\"field-label\" for=\"region-select-{col}\">지역 고르기</label><select class=\"input region-select\" id=\"region-select-{col}\" data-col-filter=\"{col}\"><option value=\"\">전체 지역 ({}건)</option>",
            comma(self.breadth.ordinances.len())
        );
        for ((code, region), count) in regions {
            s.push_str(&format!(
                "<option value=\"{}\">{} ({}건)</option>",
                esc(code),
                esc(region),
                comma(count)
            ));
        }
        s.push_str("</select></div>");
        for ((region_code, _, lg_code, name), rows) in groups {
            s.push_str(&format!(
                "<details class=\"muni-group\" data-region=\"{}\" data-lg=\"{}\"><summary class=\"muni-sum\"><span class=\"muni-name\">{}</span><span class=\"badge\">자치법규 {}건</span></summary><div class=\"muni-cards\">",
                esc(region_code),
                esc(lg_code),
                esc(name),
                comma(rows.len())
            ));
            for row in rows {
                let kind = if row.ordin_name.ends_with("규칙") {
                    "규칙"
                } else {
                    "조례"
                };
                let title = crate::html::source_link(&row.source_url, &row.ordin_name);
                let mut facts = String::new();
                for (label, value) in [
                    ("조", comma(row.articles)),
                    ("자리", comma(row.places)),
                    ("참조", comma(row.proved_refs)),
                    ("검토 대기 후보", comma(row.faults)),
                    ("시행일", date(&row.ef_yd)),
                ] {
                    facts.push_str(&wrapped_entry(label, &value));
                }
                s.push_str(&format!(
                    "<div class=\"card card--ordin\"><p class=\"card-name\">{title}</p><span class=\"badge badge--tier\">{kind}</span><dl class=\"card-facts\">{facts}</dl></div>"
                ));
            }
            s.push_str("</div></details>");
        }
        s
    }
    fn map(&self, outputs: &mut Outputs) {
        let desc = "법령의 구조와 조문 사이의 연결, Lean으로 옮긴 자리와 검토 대기 건을 함께 살펴보는 공개 지도입니다.";
        let mut s = format!("<h1>법령 지도</h1><p>{desc}</p><div class=\"summary-band\">");
        let summary = self.summary();
        for (id, title, entries) in [
            ("scale", "규모", &summary[..3]),
            ("connections", "연결", &summary[3..8]),
            ("lean-review", "Lean·검토", &summary[8..]),
        ] {
            s.push_str(&format!("<section class=\"summary-group\" aria-labelledby=\"summary-{id}\"><h2 class=\"summary-title\" id=\"summary-{id}\">{title}</h2><dl class=\"summary\">"));
            for (label, count) in entries {
                s.push_str(&wrapped_entry(label, &comma(*count)));
            }
            s.push_str("</dl></section>");
        }
        s.push_str("</div>");
        if self.breadth.has_page() {
            s.push_str("<section class=\"breadth-callout\"><h2><a href=\"breadth.html\">넓이 층 검토 대기 후보</a></h2>");
            if let Some(b) = &self.breadth.summary {
                s.push_str(&format!(
                    "<p>법령 수 {} · 조 수 {} · 검토 대기 후보 수 {}</p>",
                    comma(b.laws),
                    comma(b.articles),
                    comma(b.faults)
                ));
            }
            if let Some(o) = &self.breadth.ordin_summary {
                s.push_str(&format!(
                    "<p>자치법규 수 {} · 지자체 수 {} · 조 수 {} · 검토 대기 후보 수 {}</p>",
                    comma(o.ordinances),
                    comma(o.regions_covered),
                    comma(o.articles),
                    comma(o.faults)
                ));
            }
            s.push_str("</section>");
        }
        s.push_str("<form class=\"map-find\" action=\"find.html\"><label class=\"field-label\" for=\"map-q\">법령 또는 조문 찾기</label><input class=\"input\" id=\"map-q\" name=\"q\"><button class=\"btn\" type=\"submit\">찾기</button></form><ul class=\"legend\">");
        s.push_str(&route::legend_items());
        s.push_str("<li><span class=\"legend-tick legend-tick--lean\" aria-hidden=\"true\"></span>Lean으로 옮긴 조</li><li><span class=\"legend-tick legend-tick--hit\" aria-hidden=\"true\"></span>이어진 조</li><li><span class=\"review-mark\" aria-hidden=\"true\">▲</span>검토 대기 건 있는 조</li>");
        // JS가 선을 줄여 그릴 때 띄우는 안내와 같은 문장을 미리 그려 둔다(JS만 보는 문장이 없게, 설계 §0-1). 숫자는 map.js의 선 상한과 같다.
        s.push_str("</ul><details class=\"route-rule\"><summary>선·찾기 규칙</summary><ol><li>조를 누르면 선 80개만 그림 · 나머지는 이어진 곳 탭</li><li>아직 싣지 않은 법령은 받은 선이 많은 8곳만 선을 그림 · 모두는 이 목록과 법령 쪽 표에</li><li class=\"missing-place-note\">그 조는 있으나 그 항·호는 자료에 없음</li></ol></details><div class=\"map\"><svg class=\"map-lines\" aria-hidden=\"true\"></svg>");
        for col in self
            .j
            .columns
            .iter()
            .chain(std::iter::once(&self.j.outside_column))
        {
            let cards = self
                .g
                .cards
                .iter()
                .filter(|c| c.col == col.key)
                .collect::<Vec<_>>();
            let outside = col.key == self.j.outside_column.key;
            let ordin_index = cards.is_empty()
                && col.group_by.as_deref() == Some("municipality")
                && !self.breadth.ordinances.is_empty();
            let grouped = (!cards.is_empty() || ordin_index)
                && col.group_by.as_deref() == Some("municipality");
            let is_empty = cards.is_empty() && !ordin_index;
            let col_key = esc(&col.key);
            s.push_str(&format!(
                "<section class=\"col{}{}\" data-col=\"{col_key}\" aria-labelledby=\"col-head-{col_key}\"{}><h2 class=\"col-head\" id=\"col-head-{col_key}\">{}</h2>",
                if is_empty {
                    " col--empty"
                } else if grouped {
                    " col--grouped"
                } else if !outside && cards.iter().all(|c| c.stub.is_some()) {
                    " col--stubs"
                } else {
                    ""
                },
                if outside { " col--outside" } else { "" },
                if grouped {
                    " data-group-by=\"municipality\""
                } else {
                    ""
                },
                esc(&col.label)
            ));
            if is_empty {
                s.push_str("<p class=\"col-empty-note\">자료 없음</p>");
            }
            if ordin_index {
                s.push_str(&self.ordinance_index_groups(&col.key));
                s.push_str("</section>");
                continue;
            }
            if grouped {
                s.push_str(&self.municipality_groups(&col.key, &cards));
                s.push_str("</section>");
                continue;
            }
            let mut current: Option<&str> = None;
            for (i, card) in cards.iter().enumerate() {
                if outside && i == 20 {
                    if current.take().is_some() {
                        s.push_str("</section>");
                    }
                    s.push_str(&format!(
                        "<details class=\"more\"><summary>외 {}개 법령</summary><ul>",
                        cards.len() - 20
                    ));
                }
                if outside && i >= 20 {
                    s.push_str(&format!("<li>{}</li>", self.card(card, "", false)));
                    continue;
                }
                if current != Some(&card.field) {
                    if current.is_some() {
                        s.push_str("</section>");
                    }
                    s.push_str(&format!(
                        "<section class=\"field\"><h3 class=\"field-head\">{}</h3>",
                        esc(&card.field)
                    ));
                    current = Some(&card.field);
                }
                s.push_str(&self.card(card, "", false));
            }
            if current.is_some() {
                s.push_str("</section>");
            }
            if outside && cards.len() > 20 {
                s.push_str("</ul></details>");
            }
            s.push_str("</section>");
        }
        s.push_str("</div>");
        let id = |fragment: &str| {
            self.base.map_or_else(
                || format!("#{fragment}"),
                |b| format!("{b}/index.html#{fragment}"),
            )
        };
        let jsonld = json!({"@context":"https://schema.org","@graph":[{"@type":"WebSite","@id":id("site"),"name":self.c.site_title,"description":desc},{"@type":"Dataset","@id":id("dataset"),"name":self.c.site_title,"description":desc,"license":"https://creativecommons.org/publicdomain/zero/1.0/"}]});
        s.push_str(&format!(
            "<script type=\"application/ld+json\">{}</script>",
            json_script(&jsonld)
        ));
        self.page(outputs, "index.html", "map", &self.c.site_title, desc, &s);
    }
    fn breadth(&self, outputs: &mut Outputs) {
        if !self.breadth.has_page() {
            return;
        }
        let title = "넓이 층 검토 대기 후보";
        let desc = "기계·증명 검사로 추출한 검토 대기 후보 집계입니다. 법률 판단이 아니며 원문 대조가 필요합니다.";
        let mut s = format!("<h1>{title}</h1><p class=\"note\">{desc}</p>");
        if let Some(b) = &self.breadth.summary {
            s.push_str("<div class=\"summary-band summary-band--even\">");
            for (id, label, entries) in [
                (
                    "scale",
                    "규모",
                    [
                        ("법령 수", b.laws),
                        ("조 수", b.articles),
                        ("자리 수", b.places),
                    ],
                ),
                (
                    "references",
                    "참조",
                    [
                        ("참조 수", b.refs_total),
                        ("확인됨", b.refs_ok),
                        ("미해결", b.refs_unresolved),
                    ],
                ),
                (
                    "candidates",
                    "후보",
                    [
                        ("검토 대기 후보 수", b.faults),
                        (
                            "증명 층 후보 (커널·표본 검증)",
                            b.by_method.get("proof").copied().unwrap_or(0),
                        ),
                        (
                            "기계 검사",
                            b.by_method.get("machine").copied().unwrap_or(0),
                        ),
                    ],
                ),
            ] {
                s.push_str(&format!("<section class=\"summary-group\" aria-labelledby=\"summary-{id}\"><h2 class=\"summary-title\" id=\"summary-{id}\">{label}</h2><dl class=\"summary\">"));
                for (label, count) in entries {
                    s.push_str(&wrapped_entry(label, &comma(count)));
                }
                s.push_str("</dl></section>");
            }
            s.push_str("</div><p class=\"note\">중앙 법령은 커널·구조·색인 전수와 표본 결함 모듈을 Lean 4로 검증했으며, 전체 결함 모듈 일괄 빌드는 다음 단계 대기 중입니다.</p>");
            if !b.as_of.is_empty() || !b.fetched_on.is_empty() {
                s.push_str("<dl class=\"kv\">");
                if !b.as_of.is_empty() {
                    s.push_str(&dl_entry("기준일", &date(&b.as_of)));
                }
                if !b.fetched_on.is_empty() {
                    s.push_str(&dl_entry("수집일", &date(&b.fetched_on)));
                }
                s.push_str("</dl>");
            }
            s.push_str("<h2>위계별 집계</h2><div class=\"table-wrap\"><table class=\"table\"><thead><tr><th>위계</th><th class=\"num\">법령 수</th><th class=\"num\">검토 대기 후보 수</th></tr></thead><tbody>");
            for (tier, count) in &b.by_tier {
                let label = if tier.is_ascii() {
                    let mapped = self.j.label(self.j.column(tier, tier).unwrap_or(tier));
                    if mapped.is_empty() {
                        tier.as_str()
                    } else {
                        mapped
                    }
                } else {
                    tier.as_str()
                };
                s.push_str(&format!(
                    "<tr><td>{}</td><td class=\"num\">{}</td><td class=\"num\">{}</td></tr>",
                    esc(label),
                    comma(count.laws),
                    comma(count.faults)
                ));
            }
            s.push_str("</tbody></table></div><h2>갈래별 집계</h2><div class=\"table-wrap\"><table class=\"table\"><thead><tr><th>갈래</th><th class=\"num\">검토 대기 후보 수</th><th class=\"num\">증명 검사</th><th class=\"num\">기계 검사</th></tr></thead><tbody>");
            for (family, count) in &b.by_family {
                s.push_str(&format!(
                    "<tr><td>{}</td><td class=\"num\">{}</td><td class=\"num\">{}</td><td class=\"num\">{}</td></tr>",
                    esc(family_label(family)),
                    comma(count.total),
                    comma(count.proof),
                    comma(count.machine)
                ));
            }
            s.push_str("</tbody></table></div><h2>유형별 집계</h2><div class=\"table-wrap\"><table class=\"table\"><thead><tr><th>갈래</th><th>유형</th><th class=\"num\">검토 대기 후보 수</th><th class=\"num\">증명 검사</th><th class=\"num\">기계 검사</th></tr></thead><tbody>");
            for (kind, count) in &b.by_kind {
                s.push_str(&format!(
                    "<tr><td>{}</td><td>{}</td><td class=\"num\">{}</td><td class=\"num\">{}</td><td class=\"num\">{}</td></tr>",
                    esc(family_label(&count.family)),
                    esc(kind_label(kind)),
                    comma(count.total),
                    comma(count.proof),
                    comma(count.machine)
                ));
            }
            s.push_str("</tbody></table></div><h2>상위 법령</h2><div class=\"table-wrap\"><table class=\"table\"><thead><tr><th>법령</th><th>종류</th><th class=\"num\">검토 대기 후보 수</th></tr></thead><tbody>");
            for law in &b.top_laws {
                let href = self
                    .g
                    .laws
                    .contains_key(&law.law_id)
                    .then(|| format!("law/{}.html", law.law_id));
                s.push_str(&format!(
                    "<tr><td>{}</td><td>{}</td><td class=\"num\">{}</td></tr>",
                    link(href.as_deref(), &law.law_name),
                    esc(&law.law_kind),
                    comma(law.count)
                ));
            }
            s.push_str("</tbody></table></div>");
            if !self.breadth.preview.is_empty() {
                s.push_str(&format!("<h2>검토 대기 후보 미리보기</h2><p>{}건 / {}건</p><div class=\"table-wrap\"><table class=\"table\"><thead><tr><th>법령·자리</th><th>유형</th><th>방법</th><th>대상·근거</th><th>원문 발췌</th></tr></thead><tbody>",comma(self.breadth.preview.len()),comma(self.breadth.fault_total)));
                for row in &self.breadth.preview {
                    let site = if row.site_label.is_empty() {
                        &row.site
                    } else {
                        &row.site_label
                    };
                    let source_label = if crate::html::official_source(&row.source_url) {
                        "원문"
                    } else {
                        row.source_url.as_str()
                    };
                    let source = crate::html::source_link(&row.source_url, source_label);
                    let target = row
                        .target_label
                        .as_deref()
                        .or(row.target.as_deref())
                        .unwrap_or("");
                    s.push_str(&format!(
                        "<tr><td>{}<br>{}<br>{}</td><td>{} · {}</td><td>{}</td><td>{}<br>{}</td><td>{}</td></tr>",
                        esc(&row.law_name),
                        esc(site),
                        source,
                        esc(family_label(&row.family)),
                        esc(kind_label(&row.kind)),
                        esc(method_label(&row.method)),
                        esc(target),
                        esc(&row.evidence),
                        esc(&row.words)
                    ));
                }
                s.push_str("</tbody></table></div>");
            }
        }
        if let Some(o) = &self.breadth.ordin_summary {
            s.push_str("<section class=\"sec\" aria-labelledby=\"ordin-breadth-head\"><h2 id=\"ordin-breadth-head\">자치법규 검토 대기 후보</h2><div class=\"summary-band summary-band--even\">");
            for (id, label, entries) in [
                (
                    "ordin-scale",
                    "규모",
                    [
                        ("자치법규 수", o.ordinances),
                        ("지자체 수", o.regions_covered),
                        ("조 수", o.articles),
                    ],
                ),
                (
                    "ordin-references",
                    "참조",
                    [
                        ("참조 수", o.refs_total),
                        ("중앙 법령 확인", o.refs_ok_central),
                        ("조례 내부 확인", o.refs_ok_internal),
                    ],
                ),
                (
                    "ordin-candidates",
                    "후보",
                    [
                        ("검토 대기 후보 수", o.faults),
                        (
                            "자치법규 전수 검증",
                            o.by_method.get("proof").copied().unwrap_or(0),
                        ),
                        (
                            "기계 검사",
                            o.by_method.get("machine").copied().unwrap_or(0),
                        ),
                    ],
                ),
            ] {
                s.push_str(&format!("<section class=\"summary-group\" aria-labelledby=\"summary-{id}\"><h3 class=\"summary-title\" id=\"summary-{id}\">{label}</h3><dl class=\"summary\">"));
                for (label, count) in entries {
                    s.push_str(&wrapped_entry(label, &comma(count)));
                }
                s.push_str("</dl></section>");
            }
            s.push_str("</div>");
            if !o.as_of.is_empty() {
                s.push_str(&format!(
                    "<dl class=\"kv\">{}</dl>",
                    dl_entry("기준일", &date(&o.as_of))
                ));
            }
            if !o.by_family.is_empty() {
                s.push_str("<h3>자치법규 갈래별 집계</h3><div class=\"table-wrap\"><table class=\"table\"><thead><tr><th>갈래</th><th class=\"num\">검토 대기 후보 수</th></tr></thead><tbody>");
                for (family, count) in &o.by_family {
                    s.push_str(&format!(
                        "<tr><td>{}</td><td class=\"num\">{}</td></tr>",
                        esc(family_label(family)),
                        comma(*count)
                    ));
                }
                s.push_str("</tbody></table></div>");
            }
            if !o.by_kind.is_empty() {
                s.push_str("<h3>자치법규 유형별 집계</h3><div class=\"table-wrap\"><table class=\"table\"><thead><tr><th>유형</th><th class=\"num\">검토 대기 후보 수</th></tr></thead><tbody>");
                for (kind, count) in &o.by_kind {
                    s.push_str(&format!(
                        "<tr><td>{}</td><td class=\"num\">{}</td></tr>",
                        esc(kind_label(kind)),
                        comma(*count)
                    ));
                }
                s.push_str("</tbody></table></div>");
            }
            if !self.breadth.ordin_preview.is_empty() {
                s.push_str(&format!("<h3>자치법규 검토 대기 후보 미리보기</h3><p>{}건 / {}건</p><div class=\"table-wrap\"><table class=\"table\"><thead><tr><th>지자체·자치법규·자리</th><th>유형</th><th>방법</th><th>대상·근거</th><th>원문 발췌</th></tr></thead><tbody>", comma(self.breadth.ordin_preview.len()), comma(self.breadth.ordin_fault_total)));
                for row in &self.breadth.ordin_preview {
                    let site = place(&row.site, &self.j.subitem_letters);
                    let source_label = if crate::html::official_source(&row.source_url) {
                        "원문"
                    } else {
                        row.source_url.as_str()
                    };
                    let source = crate::html::source_link(&row.source_url, source_label);
                    let target = match (row.target_law_name.as_deref(), row.target.as_deref()) {
                        (Some(name), Some(t)) if !name.is_empty() && !t.is_empty() => {
                            format!("{name} {}", place(t, &self.j.subitem_letters))
                        }
                        (Some(name), _) if !name.is_empty() => name.to_owned(),
                        (_, Some(t)) if !t.is_empty() => place(t, &self.j.subitem_letters),
                        _ => String::new(),
                    };
                    let head = if row.region.is_empty() {
                        esc(&row.ordin_name)
                    } else {
                        format!("{} · {}", esc(&row.region), esc(&row.ordin_name))
                    };
                    s.push_str(&format!(
                        "<tr><td>{head}<br>{}<br>{}</td><td>{} · {}</td><td>{}</td><td>{}<br>{}</td><td>{}</td></tr>",
                        esc(&site),
                        source,
                        esc(family_label(&row.family)),
                        esc(kind_label(&row.kind)),
                        esc(method_label(&row.method)),
                        esc(&target),
                        esc(&row.evidence),
                        esc(&row.words)
                    ));
                }
                s.push_str("</tbody></table></div>");
            }
            s.push_str("</section>");
        }
        self.page(outputs, "breadth.html", "breadth", title, desc, &s);
    }
    fn law(&self, outputs: &mut Outputs, key: &str) {
        let Some(law) = self.g.laws.get(key) else {
            return;
        };
        let Some(card) = self
            .g
            .card_index
            .get(key)
            .and_then(|i| self.g.cards.get(*i))
        else {
            return;
        };
        let desc = format!("{}의 조문 구조와 이어진 법령입니다.", law.name);
        let mut s = format!(
            "{}<h1>{}</h1><p>{}</p><dl class=\"kv\">",
            crumbs(&[
                ("지도", Some("../index.html")),
                (
                    self.j.label(&card.col),
                    Some(&format!("../index.html#law={key}"))
                ),
                (&law.name, None)
            ]),
            esc(&law.name),
            esc(&desc)
        );
        for (label, val) in [
            ("종류", law.kind_name.clone()),
            ("시행일", date(&law.effective)),
            (
                "공포",
                format!("{} {}", date(&law.promulgated), law.promulgation_no),
            ),
            ("법령판", law.mst.clone()),
        ] {
            s.push_str(&dl_entry(label, &val));
        }
        if let Some(municipality) = &card.municipality {
            s.push_str(&dl_entry("지자체", municipality));
        }
        s.push_str(&self.facts(key, false));
        s.push_str(&format!("<dt>출처</dt><dd>{}</dd></dl><h2>이어진 법령</h2><div class=\"table-wrap\"><table class=\"table\"><thead><tr><th>상대 법령</th><th>방향</th><th class=\"num\">참조</th><th class=\"num\">위임</th><th class=\"num\">고시 위임</th><th class=\"num\">바깥 법령 참조</th></tr></thead><tbody>",crate::html::source_link(&law.source_url,"국가법령정보센터 원문")));
        let mut connections = BTreeMap::<(String, bool), [usize; 4]>::new();
        for (e, t) in self.g.edges.iter().zip(&self.g.targets) {
            let Some(src) = art_id(&e.from).and_then(|a| self.g.articles.get(a)) else {
                continue;
            };
            let dst = match t {
                Target::Article(a) => self.g.articles.get(a).map(|a| a.law.as_str()),
                Target::Stub(k, _) => Some(k.as_str()),
                Target::Missing => None,
            };
            let Some(dst) = dst else { continue };
            if src.law == dst {
                continue;
            }
            let Some(idx) = KINDS.iter().position(|k| *k == e.kind) else {
                continue;
            };
            if src.law == key {
                connections.entry((dst.into(), true)).or_default()[idx] += 1;
            }
            if dst == key {
                connections.entry((src.law.clone(), false)).or_default()[idx] += 1;
            }
        }
        for ((other, outgoing), counts) in connections {
            let Some(card) = self
                .g
                .card_index
                .get(&other)
                .and_then(|i| self.g.cards.get(*i))
            else {
                continue;
            };
            let href = card.stub.is_none().then(|| format!("{other}.html"));
            s.push_str(&format!(
                "<tr><td>{}</td><td>{}</td>{}</tr>",
                link(href.as_deref(), &card.name),
                if outgoing { "나감" } else { "들어옴" },
                counts
                    .iter()
                    .map(|n| format!("<td class=\"num\">{}</td>", comma(*n)))
                    .collect::<String>()
            ));
        }
        s.push_str("</tbody></table></div><h2>미니맵</h2>");
        s.push_str(&self.card(card, "../", true));
        s.push_str("<h2>조 목록</h2><div class=\"table-wrap\"><table class=\"table\"><thead><tr><th>조</th><th>제목</th><th class=\"num\">글자 수</th><th>Lean</th><th class=\"num\">검토 대기</th></tr></thead><tbody>");
        for id in self.g.law_articles.get(key).into_iter().flatten() {
            let (Some(a), Some(n)) = (self.g.articles.get(id), self.g.nodes.get(id)) else {
                continue;
            };
            s.push_str(&format!(
                "<tr><td>{}</td><td>{}{}</td><td class=\"num\">{}</td><td>{}</td><td class=\"num\">{}</td></tr>",
                link(Some(&format!("../a/{key}/{}.html", a.key)), &n.label),
                esc(&n.title),
                if n.deleted { " · 삭제" } else { "" },
                comma(a.chars),
                self.lean_badge(a),
                self.lean.review_ids(id).len()
            ));
        }
        s.push_str("</tbody></table></div>");
        self.page(
            outputs,
            &format!("law/{key}.html"),
            "law",
            &law.name,
            &desc,
            &s,
        );
    }
    fn review_item(&self, entry: &ReviewEntry, root: &str) -> String {
        let q = &entry.review;
        let label = self
            .c
            .review_type_labels
            .get(&q.kind)
            .map_or(q.kind.as_str(), String::as_str);
        let mut s = format!(
            "<article class=\"review-item\"><header><span class=\"badge badge--review\">{}</span><span class=\"badge\">{}</span></header>",
            esc(label),
            esc(&q.status)
        );
        for (i, quote) in q.quotes.iter().enumerate() {
            let node = q
                .nodes
                .get(i)
                .map_or_else(String::new, |n| self.node_link(n, root));
            s.push_str(&format!(
                "<blockquote class=\"quote\">{}<cite>{node}</cite></blockquote>",
                esc(quote)
            ));
        }
        for file in &entry.files {
            s.push_str(&format!(
                "<p class=\"src\">출처 파일 <code>{}</code></p>",
                esc(file)
            ));
        }
        if let Some(found) = &q.found_by {
            let value = found
                .as_str()
                .map_or_else(|| found.to_string(), str::to_owned);
            s.push_str(&format!("<p class=\"src\">발견: {}</p>", esc(&value)));
        }
        s.push_str("</article>");
        s
    }
    fn lean_view(&self, a: &Article, root: &str) -> String {
        let nodes = a.nodes.iter().map(String::as_str).collect::<BTreeSet<_>>();
        let mut s = format!("<p>{}</p>", self.lean_badge(a));
        let mut names = BTreeSet::<(usize, String)>::new();
        let mut slots = String::new();
        let mut fields = String::new();
        let mut assumptions = String::new();
        for n in &a.nodes {
            for (i, k) in self.lean.slots.get(n).into_iter().flatten() {
                let Some(slot) = self.lean.sources.get(*i).and_then(|s| s.1.slots.get(*k)) else {
                    continue;
                };
                for name in &slot.lean {
                    names.insert((*i, name.clone()));
                }
                let label = self
                    .c
                    .status_labels
                    .get(&slot.status)
                    .map_or(slot.status.as_str(), String::as_str);
                slots.push_str(&format!(
                    "<tr><td>{}</td><td><span class=\"badge\">{}</span></td><td>{}</td><td>{}</td></tr>",
                    self.article_node_link(n, a, root),
                    esc(label),
                    slot.lean.iter().map(|name| {
                        let prefix = format!("{}.", self.lean.sources[*i].1.namespace);
                        // 긴 Lean 이름은 글자 중간이 아니라 점 뒤에서만 줄을 바꾸게 한다(좁은 펼침 표).
                        format!("<code>{}</code>", esc(name.strip_prefix(&prefix).unwrap_or(name)).replace('.', ".<wbr>"))
                    }).collect::<Vec<_>>().join(", "),
                    esc(&slot.reason)
                ));
            }
        }
        if !slots.is_empty() {
            s.push_str(&format!("<h3>자리별 상태</h3><div class=\"table-wrap\"><table class=\"table\"><thead><tr><th>자리</th><th>상태</th><th>Lean 이름</th><th>까닭</th></tr></thead><tbody>{slots}</tbody></table></div>"));
        }
        let mut quotes = BTreeMap::<(String, String), BTreeMap<String, BTreeSet<String>>>::new();
        for (i, (_, source)) in self.lean.sources.iter().enumerate() {
            for d in &source.definitions {
                if d.nodes.iter().any(|n| nodes.contains(n.as_str())) {
                    names.insert((i, d.lean_name.clone()));
                }
                if names.contains(&(i, d.lean_name.clone()))
                    && let Some(key) = self.lean.resolved.get(&(i, d.lean_name.clone()))
                {
                    quotes
                        .entry(key.clone())
                        .or_default()
                        .entry(d.quote.clone())
                        .or_default()
                        .extend(d.nodes.iter().cloned());
                }
            }
            for f in &source.field_spans {
                if nodes.contains(f.node.as_str()) {
                    fields.push_str(&format!(
                        "<tr><td><code>{}</code></td><td>{}</td><td>{}</td></tr>",
                        esc(&f.field),
                        self.article_node_link(&f.node, a, root),
                        esc(&f.span)
                    ));
                }
            }
            for a in &source.assumptions {
                if nodes.contains(a.node.as_str()) {
                    assumptions.push_str(&format!(
                        "<li><code>{}</code> · {} · {}</li>",
                        esc(&a.lean_name),
                        self.node_link(&a.node, root),
                        esc(&a.what)
                    ));
                }
            }
        }
        let resolved = names
            .iter()
            .filter_map(|n| self.lean.resolved.get(n))
            .cloned()
            .collect::<BTreeSet<_>>();
        for (index, (file, name)) in resolved.into_iter().enumerate() {
            let Some(d) = self
                .lean
                .files
                .get(&file)
                .and_then(|p| p.declarations.get(&name))
            else {
                continue;
            };
            let file_href = self
                .c
                .repo_url
                .as_ref()
                .filter(|u| crate::html::http_host(u).is_some())
                .map(|u| format!("{}/{file}", u.trim_end_matches('/')));
            let counts = [
                (ExampleKind::Positive, "만족 예시"),
                (ExampleKind::Negative, "불만족 예시"),
                (ExampleKind::Value, "값 예시"),
            ]
            .iter()
            .filter_map(|(kind, label)| {
                let n = d.examples.iter().filter(|e| e.kind == *kind).count();
                (n > 0).then(|| format!("{label} {n}"))
            })
            .collect::<Vec<_>>()
            .join(" · ");
            s.push_str(&format!("<details class=\"lean-def\"{}><summary><code>{}</code><span class=\"badge\">{}</span><span class=\"muted\">{}</span></summary><p class=\"muted\">{}</p><pre class=\"code\">{}</pre>", if index == 0 {" open"} else {""}, esc(&name),esc(&d.kind),esc(&counts),link(file_href.as_deref(),&file),esc(&d.code)));
            if !d.examples.is_empty() {
                s.push_str("<ul class=\"examples\">");
                for e in &d.examples {
                    let (class, label) = match e.kind {
                        ExampleKind::Positive => ("true", "만족"),
                        ExampleKind::Negative => ("false", "불만족"),
                        ExampleKind::Value => ("value", "값"),
                    };
                    s.push_str(&format!("<li><span class=\"ex-tag ex-tag--{class}\">{label}</span><code>{}</code></li>",esc(&e.code)));
                }
                s.push_str("</ul>");
            }
            for (quote, nodes) in quotes
                .get(&(file.clone(), name.clone()))
                .into_iter()
                .flatten()
            {
                let places = nodes
                    .iter()
                    .map(|n| self.article_node_link(n, a, root))
                    .collect::<Vec<_>>()
                    .join(", ");
                s.push_str(&format!(
                    "<blockquote class=\"quote\">{}<cite>원문 인용 · {places}</cite></blockquote>",
                    esc(quote)
                ));
            }
            s.push_str("</details>");
        }
        if !fields.is_empty() {
            s.push_str(&format!("<h3>입력 칸과 원문 발췌</h3><div class=\"table-wrap\"><table class=\"table\"><thead><tr><th>입력 칸</th><th>자리</th><th>원문 발췌</th></tr></thead><tbody>{fields}</tbody></table></div>"));
        }
        if !assumptions.is_empty() {
            s.push_str(&format!("<h3>가정</h3><ul>{assumptions}</ul>"));
        }
        s
    }
    fn article(&self, outputs: &mut Outputs, a: &Article) {
        let (Some(n), Some(law)) = (self.g.nodes.get(&a.id), self.g.laws.get(&a.law)) else {
            return;
        };
        let root = "../../";
        let title = self.g.article_name(&a.id);
        let desc = format!("{} {}의 원문과 연결, Lean 보기입니다.", law.name, n.label);
        let municipality = self
            .g
            .card_index
            .get(&a.law)
            .and_then(|i| self.g.cards.get(*i))
            .and_then(|card| card.municipality.as_deref())
            .map_or_else(String::new, |muni| format!(" · {}", esc(muni)));
        let mut s = format!(
            "{}<article class=\"art\" data-law=\"{}\" data-art=\"{}\"><header class=\"art-head\"><h1>{}</h1><p class=\"art-meta\">{}{municipality} · <span class=\"badge badge--tier\">{}</span> · 시행 {} · {}자 · {}</p><nav class=\"art-nav\">{} · {} · <a href=\"../../index.html#a={}/{}\">지도에서 보기</a>",
            crumbs(&[
                ("지도", Some("../../index.html")),
                (
                    self.j
                        .label(self.j.column(&law.tier, &law.kind_name).unwrap_or("")),
                    Some(&format!("../../index.html#law={}", a.law))
                ),
                (&law.name, Some(&format!("../../law/{}.html", a.law))),
                (&n.label, None)
            ]),
            esc(&a.law),
            esc(&a.key),
            esc(&title),
            esc(&law.name),
            esc(&law.kind_name),
            esc(&date(&law.effective)),
            comma(a.chars),
            self.lean_badge(a),
            crate::html::source_link(&law.source_url, "국가법령정보센터 원문"),
            link(Some(&format!("../../law/{}.html", a.law)), "조 목록"),
            esc(&a.law),
            esc(&a.key)
        );
        if let Some(arts) = self.g.law_articles.get(&a.law)
            && let Some(i) = arts.iter().position(|id| id == &a.id)
        {
            for (idx, label) in [(i.checked_sub(1), "앞 조"), (i.checked_add(1), "뒤 조")] {
                if let Some(other) = idx
                    .and_then(|i| arts.get(i))
                    .and_then(|id| self.g.articles.get(id))
                {
                    s.push_str(" · ");
                    s.push_str(&link(
                        Some(&format!("{}.html", other.key)),
                        &format!("{label}: {}", self.g.article_name(&other.id)),
                    ));
                }
            }
        }
        s.push_str(
            "</nav></header><section class=\"sec\" data-sec=\"text\"><h2>원문</h2><ol class=\"nodes\">",
        );
        if !n.text.is_empty() || n.deleted {
            s.push_str(&format!(
                "<li class=\"node{}\"><span class=\"node-text\">{}</span>{}</li>",
                if n.deleted { " is-deleted" } else { "" },
                esc(&n.text),
                if n.deleted {
                    " <span class=\"badge badge--deleted\">삭제</span>"
                } else {
                    ""
                }
            ));
        }
        for id in &a.nodes {
            let Some(node) = self.g.nodes.get(id) else {
                continue;
            };
            let class = match node.kind.as_str() {
                "paragraph" => "para",
                "item" => "item",
                _ => "sub",
            };
            let suffix = id.strip_prefix(&a.id).unwrap_or("");
            s.push_str(&format!(
                "<li class=\"node node--{class}{}\" id=\"n{}\"><span class=\"node-text\">{}</span>",
                if node.deleted { " is-deleted" } else { "" },
                esc(suffix),
                esc(&node.text)
            ));
            if node.deleted {
                s.push_str(" <span class=\"badge badge--deleted\">삭제</span>");
            }
            for slot in self.lean.slots_for(id) {
                let label = self
                    .c
                    .status_labels
                    .get(&slot.status)
                    .map_or(slot.status.as_str(), String::as_str);
                s.push_str(&format!(" <span class=\"badge\">{}</span>", esc(label)));
            }
            s.push_str("</li>");
        }
        s.push_str("</ol></section><section class=\"sec\" data-sec=\"lean\"><h2>Lean 보기</h2>");
        s.push_str(&self.lean_view(a, root));
        s.push_str("</section><section class=\"sec\" data-sec=\"review\"><h2>검토 대기 건</h2>");
        let reviews = self.lean.review_ids(&a.id);
        if reviews.is_empty() {
            s.push_str("<p class=\"muted\">이 조에 걸린 검토 대기 건 없음</p>");
        }
        s.push_str("<div class=\"review-list\">");
        for i in reviews {
            if let Some(entry) = self.lean.reviews.get(*i) {
                s.push_str(&self.review_item(entry, root));
            }
        }
        s.push_str("</div></section><section class=\"sec\" data-sec=\"route\"><h2>이어진 곳</h2>");
        let route = route::calculate(self.g, &BTreeSet::from([a.id.clone()]), None);
        s.push_str(&route::render(&route, self.g, self.j, root));
        s.push_str("</section></article>");
        self.page(
            outputs,
            &format!("a/{}/{}.html", a.law, a.key),
            "article",
            &title,
            &desc,
            &s,
        );
    }
    fn case_route(&self, entry: &CaseEntry, root: &str) -> String {
        let starts = entry
            .fragments
            .iter()
            .filter(|f| f.resolved)
            .filter_map(|f| art_id(f.node.as_deref()?))
            .map(str::to_owned)
            .collect();
        let route = route::calculate(self.g, &starts, Some(entry));
        route::render(&route, self.g, self.j, root)
    }
    fn case(&self, outputs: &mut Outputs, entry: &CaseEntry) {
        let c = &entry.case;
        let desc = format!(
            "{} {} 판례의 참조조문과 현행 조문 경로입니다.",
            c.court, c.case_no
        );
        let mut s = format!(
            "{}<h1>{}</h1><p>{}</p><dl class=\"kv\">",
            crumbs(&[
                ("지도", Some("../index.html")),
                ("판례", Some("../find.html")),
                (&c.case_no, None)
            ]),
            esc(&c.case_no),
            esc(&desc)
        );
        for (label, val) in [
            ("사건번호", c.case_no.clone()),
            ("법원", c.court.clone()),
            ("선고일", date(&c.decided)),
            ("사건명", c.case_name.clone()),
        ] {
            s.push_str(&dl_entry(label, &val));
        }
        s.push_str(&format!("<dt>출처</dt><dd>{}</dd></dl><h2>참조조문(판례 원문 글자)</h2><p>{}</p><div class=\"table-wrap\"><table class=\"table\"><thead><tr><th>조각</th><th>이은 자리</th><th>상태</th></tr></thead><tbody>",crate::html::source_link(&c.source_url,"국가법령정보센터 판례"),esc(&c.ref_articles_text)));
        for f in &entry.fragments {
            let node = if f.resolved {
                f.node
                    .as_ref()
                    .map_or_else(String::new, |n| self.node_link(n, "../"))
            } else {
                "자료에 없음".into()
            };
            s.push_str(&format!(
                "<tr><td>{}</td><td>{node}</td><td>{}</td></tr>",
                esc(&f.raw),
                if f.resolved {
                    "<span class=\"badge\">이음</span>"
                } else if f.historical {
                    "<span class=\"badge badge--stub\">옛 판 · 자료에 없음</span>"
                } else {
                    "<span class=\"badge badge--stub\">자료에 없음</span>"
                }
            ));
        }
        s.push_str(
            "</tbody></table></div><section class=\"sec\" data-sec=\"route\"><h2>이어진 곳</h2>",
        );
        s.push_str(&self.case_route(entry, "../"));
        s.push_str("</section>");
        self.page(
            outputs,
            &format!("case/{}.html", c.prec_id),
            "case",
            &c.case_no,
            &desc,
            &s,
        );
    }
    fn find(&self, outputs: &mut Outputs) {
        let desc = "법령 이름과 조문 번호 또는 확정 판례 사건번호로 조문 사이의 연결을 찾습니다.";
        let mut s = format!(
            "<h1>연결 찾기</h1><p>{desc}</p><form class=\"finder\"><div class=\"finder-box\"><label class=\"field-label\" for=\"find-q\">법령 이름과 조문 또는 사건번호</label><input class=\"input\" id=\"find-q\" name=\"q\" list=\"find-suggest\"></div><button class=\"btn\" type=\"submit\">찾기</button><datalist id=\"find-suggest\">"
        );
        let mut options = BTreeSet::new();
        for law in self.g.laws.values() {
            options.insert(law.name.clone());
            if let Some(c) = self.c.laws.get(&law.law_id) {
                options.extend(c.aliases.iter().cloned());
                if let Some(short) = &c.short {
                    options.insert(short.clone());
                }
            }
        }
        for c in self.cases {
            options.insert(c.case.case_no.clone());
        }
        for card in &self.g.cards {
            if let Some(muni) = &card.municipality {
                options.insert(muni.clone());
            }
        }
        for row in &self.breadth.ordinances {
            options.insert(row.municipality.clone());
            options.insert(row.ordin_name.clone());
        }
        for o in options {
            s.push_str(&format!("<option value=\"{}\"></option>", esc(&o)));
        }
        s.push_str(&format!("</datalist></form><section id=\"find-result\" aria-live=\"polite\"></section><section class=\"sec\"><h2>경로 규칙</h2><p class=\"missing-place-note\">그 조는 있으나 그 항·호는 자료에 없음</p>{}</section><noscript><p>JS 없이: 아래 판례나 법령 목록에서 고르세요</p></noscript><p><a href=\"index.html\">법령 목록</a></p><h2>판례 경로 예</h2><ul class=\"case-list\">",route::RULES));
        let mut cases = self.cases.iter().collect::<Vec<_>>();
        cases.sort_by_key(|entry| (&entry.case.case_no, &entry.case.prec_id));
        for entry in &cases {
            let c = &entry.case;
            s.push_str(&format!(
                "<li><a class=\"case-no\" href=\"case/{}.html\">{}</a> <span class=\"muted\">{} · {} · {}</span><p class=\"muted\">{}</p><span class=\"badge\">이은 조각 {}/{}</span></li>",
                esc(&c.prec_id),
                esc(&c.case_no),
                esc(&c.court),
                esc(&date(&c.decided)),
                esc(&c.case_name),
                esc(&c.ref_articles_text),
                entry.fragments.iter().filter(|f| f.resolved).count(),
                entry.fragments.len()
            ));
        }
        s.push_str("</ul>");
        if let Some(first) = cases.first() {
            s.push_str(&self.case_route(first, ""));
        }
        self.page(outputs, "find.html", "find", "연결 찾기", desc, &s);
    }
    pub fn generate(&self) -> Outputs {
        let mut outputs = Outputs::new();
        self.map(&mut outputs);
        self.find(&mut outputs);
        self.breadth(&mut outputs);
        let desc = "조문 원문과 Lean 옮김 자료에 기록된 검토 대기 건입니다.";
        let mut s = format!(
            "<h1>검토 대기 건</h1><p>{desc}</p><p>{}건</p><div class=\"review-list\">",
            comma(self.lean.reviews.len())
        );
        for r in &self.lean.reviews {
            s.push_str(&self.review_item(r, ""));
        }
        s.push_str("</div>");
        self.page(
            &mut outputs,
            "review.html",
            "review",
            "검토 대기 건",
            desc,
            &s,
        );
        for key in self.g.laws.keys() {
            self.law(&mut outputs, key);
        }
        for a in self.g.articles.values() {
            self.article(&mut outputs, a);
        }
        for c in self.cases {
            self.case(&mut outputs, c);
        }
        let laws = self
            .g
            .cards
            .iter()
            .filter(|card| card.stub.is_none())
            .filter_map(|card| {
                let law = self.g.laws.get(&card.key)?;
                let mut entry = json!({
                    "key": law.law_id,
                    "name": law.name,
                    "aliases": self.c.laws.get(&law.law_id).map_or(&[][..], |c| c.aliases.as_slice()),
                    "tier": law.tier,
                    "articles": self.g.law_articles.get(&law.law_id).into_iter().flatten().filter_map(|a| self.g.articles.get(a).map(|a| &a.key)).collect::<Vec<_>>()
                });
                for (key, value) in [
                    ("lg_code", &card.lg_code),
                    ("municipality", &card.municipality),
                    ("region", &card.region),
                ] {
                    if let Some(value) = value {
                        entry[key] = json!(value);
                    }
                }
                Some(entry)
            })
            .collect::<Vec<_>>();
        let ordinances = self
            .breadth
            .ordinances
            .iter()
            .map(|row| {
                let mut entry = json!({
                    "id": row.id,
                    "name": row.ordin_name,
                    "lg_code": row.lg_code,
                    "municipality": row.municipality,
                    "region": row.region,
                    "articles": row.articles,
                    "faults": row.faults,
                    "ef_yd": date(&row.ef_yd)
                });
                if crate::html::official_source(&row.source_url) {
                    entry["href"] = json!(row.source_url);
                }
                entry
            })
            .collect::<Vec<_>>();
        let mut search = json!({"schema":"law-atlas.site.search.v1","laws":laws,"cases":self.cases.iter().map(|c|json!({"no":c.case.case_no,"id":c.case.prec_id,"court":c.case.court,"decided":date(&c.case.decided),"href":format!("case/{}.html",c.case.prec_id)})).collect::<Vec<_>>()});
        if !ordinances.is_empty() {
            search["ordinances"] = Value::Array(ordinances);
        }
        put_json(&mut outputs, "data/map.json", &self.g.map_json());
        put_json(&mut outputs, "data/search.json", &search);
        let mut llms = format!("# {}\n\n{}\n\n", self.c.site_title, self.c.notice);
        for (label, count) in self.summary() {
            llms.push_str(&format!("- {label}: {}\n", comma(count)));
        }
        llms.push_str("\n- [지도](index.html)\n- [연결 찾기](find.html)\n- [검토 대기 건](review.html)\n- [빌드 자료](data/build.json)\n");
        if let Some(b) = &self.breadth.summary {
            llms.push_str(&format!(
                "- [넓이 층 검토 대기 후보](breadth.html) · 법령 수 {} · 조 수 {} · 검토 대기 후보 수 {}\n",
                comma(b.laws),
                comma(b.articles),
                comma(b.faults)
            ));
        }
        if let Some(o) = &self.breadth.ordin_summary {
            if self.breadth.summary.is_none() {
                llms.push_str(&format!(
                    "- [넓이 층 검토 대기 후보](breadth.html) · 자치법규 수 {} · 지자체 수 {} · 검토 대기 후보 수 {}\n",
                    comma(o.ordinances),
                    comma(o.regions_covered),
                    comma(o.faults)
                ));
            } else {
                llms.push_str(&format!(
                    "- 자치법규 검토 대기 후보 · 자치법규 수 {} · 지자체 수 {} · 검토 대기 후보 수 {}\n",
                    comma(o.ordinances),
                    comma(o.regions_covered),
                    comma(o.faults)
                ));
            }
        }
        for c in self.g.cards.iter().filter(|c| c.stub.is_none()) {
            llms.push_str(&format!("- [{}](law/{}.html)\n", c.name, c.key));
        }
        for c in self.cases {
            llms.push_str(&format!(
                "- [{}](case/{}.html)\n",
                c.case.case_no, c.case.prec_id
            ));
        }
        outputs.insert("llms.txt".into(), llms.into_bytes());
        let mut robots = "User-agent: *\nAllow: /\n".to_owned();
        if let Some(base) = self.base {
            robots.push_str(&format!("Sitemap: {base}/sitemap.xml\n"));
            let mut sitemap="<?xml version=\"1.0\" encoding=\"UTF-8\"?><urlset xmlns=\"http://www.sitemaps.org/schemas/sitemap/0.9\">".to_owned();
            for path in outputs.keys().filter(|p| p.ends_with(".html")) {
                sitemap.push_str(&format!(
                    "<url><loc>{}</loc></url>",
                    esc(&format!("{base}/{path}"))
                ));
            }
            sitemap.push_str("</urlset>\n");
            outputs.insert("sitemap.xml".into(), sitemap.into_bytes());
        }
        outputs.insert("robots.txt".into(), robots.into_bytes());
        outputs.insert(".nojekyll".into(), Vec::new());
        outputs
    }
}
pub fn put_json(outputs: &mut Outputs, path: &str, value: &Value) {
    let mut s = value.to_string();
    s.push('\n');
    outputs.insert(path.into(), s.into_bytes());
}
