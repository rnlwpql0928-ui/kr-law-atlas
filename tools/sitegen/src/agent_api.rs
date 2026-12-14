use crate::{
    graph::art_id,
    html::comma,
    pages::{Outputs, Site, put_json},
};
use serde_json::{Value, json};
use std::collections::BTreeSet;

pub(crate) fn emit_agent_discovery(outputs: &mut Outputs, site: &Site<'_>) {
    let Site {
        c,
        g,
        lean,
        cases,
        breadth,
        bridge,
        base,
        ..
    } = *site;
    let base_root = base.unwrap_or("https://rnlwpql0928-ui.github.io/kr-law-atlas");
    let central_laws = breadth.summary.as_ref().map_or(g.laws.len(), |b| b.laws);
    let central_faults = breadth.summary.as_ref().map_or(0, |b| b.faults);
    let ord_count = breadth.ordin_summary.as_ref().map_or(0, |o| o.ordinances);
    let ord_regions = breadth
        .ordin_summary
        .as_ref()
        .map_or(0, |o| o.regions_covered);
    let ord_faults = breadth.ordin_summary.as_ref().map_or(0, |o| o.faults);
    let translated_slots: usize = g.articles.values().map(|a| lean.count(&a.nodes).0).sum();

    // 1. /api/v1/manifest.json
    let manifest = json!({
        "schema": "kr-law-atlas.agent-manifest.v1",
        "name": c.site_title,
        "description": "Unified Korean statutory relationship atlas, education curriculum, and Lean 4 formal verification ledger (central statutes, municipal ordinances, precedents, delegation chains).",
        "base_url": base_root,
        "repository": "https://github.com/rnlwpql0928-ui/kr-law-atlas",
        "sister_atlas": bridge.map(|b| json!({
            "name": b.sister_name,
            "url": b.sister_url,
            "repository": b.sister_repo,
            "totals": b.totals
        })),
        "license": {
            "code": "MIT",
            "data_and_lean": "CC0-1.0",
            "statute_source": "국가법령정보센터 (법제처, 저작권법 제7조)"
        },
        "neutrality_policy": {
            "legal_advice": false,
            "review_candidates_are_not_verdicts": true,
            "human_checked_distinguished": true
        },
        "counts": {
            "depth_laws": g.laws.len(),
            "depth_articles": g.articles.len(),
            "depth_edges": g.edges.len(),
            "depth_lean_slots": translated_slots,
            "depth_review_candidates": lean.reviews.len(),
            "precedents": cases.len(),
            "breadth_central_laws": central_laws,
            "breadth_central_faults": central_faults,
            "breadth_ordinances": ord_count,
            "breadth_regions": ord_regions,
            "breadth_ordinance_faults": ord_faults,
            "delegation_domains": bridge.map_or(0, |b| b.totals.domains),
            "delegation_exams": bridge.map_or(0, |b| b.totals.exams),
            "delegation_lean_kernel_theorems": bridge.map_or(0, |b| b.totals.lean_kernel_theorems)
        },
        "endpoints": {
            "llms_txt": format!("{base_root}/llms.txt"),
            "llms_full_txt": format!("{base_root}/llms-full.txt"),
            "openapi": format!("{base_root}/openapi.json"),
            "agent_card": format!("{base_root}/.well-known/agent-card.json"),
            "search_index": format!("{base_root}/api/v1/search-index.json"),
            "graph": format!("{base_root}/api/v1/graph.json"),
            "faults": format!("{base_root}/api/v1/faults.json"),
            "full_search_json": format!("{base_root}/data/search.json"),
            "build_provenance": format!("{base_root}/data/build.json")
        },
        "url_templates": if breadth.has_page() {
            json!({
                "workspace_mode": format!("{base_root}/index.html?mode={{map|learn|lean}}&id={{entity_id}}"),
                "workspace_query": format!("{base_root}/index.html?q={{query}}&mode={{map|learn|lean}}"),
                "law_page": format!("{base_root}/law/{{law_id}}.html"),
                "article_page": format!("{base_root}/a/{{law_id}}/{{article_key}}.html"),
                "case_page": format!("{base_root}/case/{{prec_id}}.html"),
                "breadth_page": format!("{base_root}/breadth.html")
            })
        } else {
            json!({
                "workspace_mode": format!("{base_root}/index.html?mode={{map|learn|lean}}&id={{entity_id}}"),
                "workspace_query": format!("{base_root}/index.html?q={{query}}&mode={{map|learn|lean}}"),
                "law_page": format!("{base_root}/law/{{law_id}}.html"),
                "article_page": format!("{base_root}/a/{{law_id}}/{{article_key}}.html"),
                "case_page": format!("{base_root}/case/{{prec_id}}.html")
            })
        }
    });
    put_json(outputs, "api/v1/manifest.json", &manifest);

    // 2. /api/v1/search-index.json — Unified flat entity index for AI agents & SaaS Command Palette
    let mut items: Vec<Value> = Vec::new();
    for entry in cases {
        let ce = &entry.case;
        let rel_laws: Vec<String> = entry
            .fragments
            .iter()
            .filter_map(|f| f.node.as_deref())
            .filter_map(art_id)
            .filter_map(|aid| g.articles.get(aid))
            .map(|a| format!("law-{}", a.law))
            .collect::<BTreeSet<_>>()
            .into_iter()
            .collect();
        items.push(json!({
            "id": format!("case-{}", ce.prec_id),
            "kind": "case",
            "tier": "판례",
            "title": format!("{} {}", ce.court, ce.case_no),
            "subtitle": ce.case_name,
            "summary": ce.ref_articles_text,
            "url": format!("case/{}.html", ce.prec_id),
            "workspace_url": format!("index.html?mode=map&id=case-{}", ce.prec_id),
            "learn_url": format!("index.html?mode=learn&id=case-{}", ce.prec_id),
            "lean_url": format!("index.html?mode=lean&id=case-{}", ce.prec_id),
            "related": rel_laws
        }));
    }
    for card in g.cards.iter().filter(|card| card.stub.is_none()) {
        if let Some(law) = g.laws.get(&card.key) {
            let arts = g
                .law_articles
                .get(&law.law_id)
                .map_or(&[][..], Vec::as_slice);
            let art_cnt = arts.len();
            let lean_cnt: usize = arts
                .iter()
                .filter_map(|aid| g.articles.get(aid))
                .map(|a| lean.count(&a.nodes).0)
                .sum();
            let rev_cnt = lean.crosscheck.laws.get(&law.law_id).copied().unwrap_or(0);
            items.push(json!({
                "id": format!("law-{}", law.law_id),
                "kind": match law.tier.as_str() {
                    "act" => "act",
                    "decree" => "decree",
                    "rule" => "rule",
                    _ => "law",
                },
                "tier": law.tier,
                "title": law.name,
                "subtitle": format!("조문 {} · Lean 옮긴 자리 {} · 검토 대기 {}", art_cnt, lean_cnt, rev_cnt),
                "summary": format!("자본시장법 3단 통합 그래프 수록 ({})", law.law_id),
                "url": format!("law/{}.html", law.law_id),
                "workspace_url": format!("index.html?mode=map&id=law-{}", law.law_id),
                "learn_url": format!("index.html?mode=learn&id=law-{}", law.law_id),
                "lean_url": format!("index.html?mode=lean&id=law-{}", law.law_id),
                "lean_count": lean_cnt,
                "fault_count": rev_cnt,
                "related": ["law-010513", "law-010817", "law-010820"]
            }));
        }
    }
    if let Some(br) = bridge {
        for dom in &br.domains {
            items.push(json!({
                "id": format!("domain-{}", dom.slug),
                "kind": "domain",
                "tier": "위임 분야",
                "title": format!("{} ({})", dom.label, dom.slug),
                "subtitle": format!("법령 {} · 위임 사슬 {} · Lean 정리 {} · 후보 {}", dom.statutes, dom.chains, dom.lean_theorems, dom.candidates),
                "summary": dom.summary,
                "url": dom.url,
                "workspace_url": format!("index.html?mode=map&id=domain-{}", dom.slug),
                "learn_url": format!("index.html?mode=learn&id=domain-{}", dom.slug),
                "lean_url": format!("index.html?mode=lean&id=domain-{}", dom.slug),
                "lean_count": dom.lean_theorems,
                "fault_count": dom.candidates,
                "key_laws": dom.key_laws,
                "exams": dom.exams,
                "related": ["deleg-domains", "deleg-chains", "hwp-tables"]
            }));
        }
        for ex in &br.exams {
            items.push(json!({
                "id": format!("exam-{}", ex.name),
                "kind": "exam",
                "tier": "국가자격·교육",
                "title": ex.name,
                "subtitle": format!("연계 분야 {}개 · 수록 법령 {}개", ex.domains.len(), ex.statutes),
                "summary": format!("시험 공고 원문 범위 연계 학습 지도 ({})", ex.domains.join(", ")),
                "url": ex.url,
                "workspace_url": format!("index.html?mode=learn&id=exam-{}", ex.name),
                "learn_url": format!("index.html?mode=learn&id=exam-{}", ex.name),
                "lean_url": format!("index.html?mode=lean&id=domain-{}", ex.domains.first().map_or("tax", String::as_str)),
                "related": ex.domains.iter().map(|s| format!("domain-{s}")).collect::<Vec<_>>()
            }));
        }
        for ch in &br.top_chains {
            items.push(json!({
                "id": format!("chain-{}", ch.id),
                "kind": "chain",
                "tier": "L5 숫자 범위",
                "title": format!("{} {}", ch.law_name, ch.bound_label),
                "subtitle": format!("지자체 수치 {}건 (범위 밖 {}건) · {}", ch.dots_total, ch.outside_count, ch.lean_module),
                "summary": ch.quote,
                "url": ch.url,
                "workspace_url": format!("index.html?mode=learn&id=chain-{}", ch.id),
                "learn_url": format!("index.html?mode=learn&id=chain-{}", ch.id),
                "lean_url": format!("index.html?mode=lean&id=chain-{}", ch.id),
                "related": [format!("domain-{}", ch.domain), "ordinance-live"]
            }));
        }
    }
    // Add top 40 municipal ordinances with faults for instant agent/command lookup (only when breadth exists)
    if breadth.has_page() {
        let mut ord_top = breadth.ordinances.iter().collect::<Vec<_>>();
        ord_top.sort_by(|a, b| b.faults.cmp(&a.faults).then_with(|| a.id.cmp(&b.id)));
        for row in ord_top.into_iter().take(40) {
            items.push(json!({
                "id": format!("ordin-{}", row.id),
                "kind": "ordinance",
                "tier": "자치법규",
                "title": row.ordin_name,
                "subtitle": format!("{} · {}조 · 검토 대기 후보 {}건", row.municipality, row.articles, row.faults),
                "summary": format!("지자체 {} ({}) · 시행일 {}", row.municipality, row.lg_code, row.ef_yd),
                "url": "breadth.html",
                "workspace_url": format!("index.html?mode=lean&id=ordin-{}", row.id),
                "learn_url": "breadth.html",
                "lean_url": "breadth.html",
                "fault_count": row.faults,
                "related": ["ordinance-live", "breadth-central"]
            }));
        }
    }

    let search_index = json!({
        "schema": "kr-law-atlas.agent-search-index.v1",
        "total_items": items.len(),
        "note": "For all 1,466 municipal ordinances and 1,214 Capital Markets articles, also see /data/search.json",
        "items": items
    });
    put_json(outputs, "api/v1/search-index.json", &search_index);

    // 3. /api/v1/graph.json — High-level typed architecture graph for agents
    let law_lean = |id: &str| -> usize {
        g.law_articles.get(id).map_or(0, |arts| {
            arts.iter()
                .filter_map(|aid| g.articles.get(aid))
                .map(|a| lean.count(&a.nodes).0)
                .sum()
        })
    };
    let breadth_href = if breadth.has_page() {
        "breadth.html"
    } else {
        "index.html"
    };
    let graph_api = json!({
        "schema": "kr-law-atlas.agent-graph.v1",
        "tiers": ["case", "act", "decree", "rule", "notice_hwp", "ordinance"],
        "nodes": [
            {"id": "case-cluster", "tier": "case", "label": "대법원 확정 판례", "count": cases.len(), "url": "find.html"},
            {"id": "law-010513", "tier": "act", "label": "자본시장과 금융투자업에 관한 법률", "articles": g.law_articles.get("010513").map_or(0, Vec::len), "lean_slots": law_lean("010513"), "url": "law/010513.html"},
            {"id": "law-010817", "tier": "decree", "label": "자본시장법 시행령", "articles": g.law_articles.get("010817").map_or(0, Vec::len), "lean_slots": law_lean("010817"), "url": "law/010817.html"},
            {"id": "law-010820", "tier": "rule", "label": "자본시장법 시행규칙", "articles": g.law_articles.get("010820").map_or(0, Vec::len), "lean_slots": law_lean("010820"), "url": "law/010820.html"},
            {"id": "notice-fsc", "tier": "notice_hwp", "label": "금융위원회·증권선물위원회 고시", "url": "index.html"},
            {"id": "breadth-central", "tier": "act", "label": "전 중앙법령 넓이층", "laws": central_laws, "faults": central_faults, "url": breadth_href},
            {"id": "ordinance-live", "tier": "ordinance", "label": "전국 245개 지자체 자치법규", "ordinances": ord_count, "regions": ord_regions, "faults": ord_faults, "url": breadth_href},
            {"id": "deleg-domains", "tier": "act", "label": "전문 분야 8-도메인 위임 묶음", "domains": bridge.map_or(0, |b| b.totals.domains), "statutes": bridge.map_or(0, |b| b.totals.statutes), "url": "https://rnlwpql0928-ui.github.io/kr-delegation-atlas/"},
            {"id": "deleg-chains", "tier": "decree", "label": "상위법 숫자 범위 L5 사슬", "bounds": bridge.map_or(0, |b| b.totals.numeric_chains), "values": bridge.map_or(0, |b| b.totals.numeric_values), "url": "https://rnlwpql0928-ui.github.io/kr-delegation-atlas/chains.html"},
            {"id": "hwp-tables", "tier": "notice_hwp", "label": "HWP5/HWPX 별표 결정표", "files": bridge.map_or(0, |b| b.totals.hwp_files), "cells": bridge.map_or(0, |b| b.totals.hwp_cells), "url": "https://rnlwpql0928-ui.github.io/kr-delegation-atlas/"}
        ],
        "edges": [
            {"from": "case-cluster", "to": "law-010513", "kind": "case_cites"},
            {"from": "law-010513", "to": "law-010817", "kind": "delegates_to"},
            {"from": "law-010817", "to": "law-010820", "kind": "delegates_to"},
            {"from": "law-010513", "to": "law-010820", "kind": "references"},
            {"from": "law-010817", "to": "notice-fsc", "kind": "delegates_notice"},
            {"from": "breadth-central", "to": "ordinance-live", "kind": "cross_references"},
            {"from": "deleg-domains", "to": "deleg-chains", "kind": "delegates_numeric_bound"},
            {"from": "deleg-chains", "to": "hwp-tables", "kind": "specifies_table"},
            {"from": "hwp-tables", "to": "ordinance-live", "kind": "executed_in_ordinance"}
        ]
    });
    put_json(outputs, "api/v1/graph.json", &graph_api);

    // 4. /api/v1/faults.json — Consolidated Lean & review candidates summary
    let faults_api = json!({
        "schema": "kr-law-atlas.agent-faults.v1",
        "neutrality": "Candidates are review queues, not legal conclusions. Verify against official law.go.kr primary text.",
        "depth_reviews": lean.reviews.iter().map(|r| json!({
            "kind": r.review.kind,
            "status": r.review.status,
            "nodes": r.review.nodes,
            "quotes": r.review.quotes,
            "lean_files": r.files.iter().collect::<Vec<_>>(),
            "lean_names": r.review.lean_names
        })).collect::<Vec<_>>(),
        "breadth_central": breadth.summary.as_ref().map(|b| json!({
            "laws": b.laws,
            "articles": b.articles,
            "faults": b.faults,
            "by_family": b.by_family,
            "by_method": b.by_method,
            "refs_total": b.refs_total,
            "refs_ok": b.refs_ok,
            "refs_unresolved": b.refs_unresolved,
            "as_of": b.as_of
        })),
        "breadth_ordinances": breadth.ordin_summary.as_ref().map(|o| json!({
            "ordinances": o.ordinances,
            "regions_covered": o.regions_covered,
            "faults": o.faults,
            "by_kind": o.by_kind,
            "by_method": o.by_method,
            "as_of": o.as_of
        })),
        "delegation_atlas": bridge.map(|b| json!({
            "candidates": b.totals.candidates,
            "model_reviewed": b.totals.candidates_model_reviewed,
            "human_checked": b.totals.candidates_human_checked,
            "lean_kernel_theorems": b.totals.lean_kernel_theorems,
            "negative_controls": b.totals.negative_controls,
            "lean_libraries": b.lean_libraries
        }))
    });
    put_json(outputs, "api/v1/faults.json", &faults_api);

    // 5. /openapi.json — OpenAPI 3.1.0 read-only spec for AI agents / tool callers
    let openapi = json!({
        "openapi": "3.1.0",
        "info": {
            "title": "kr-law-atlas Static Agent API",
            "version": "1.0.0",
            "description": "Read-only static JSON API for Korean statutory relationships, precedents, delegation chains, education curricula, and Lean 4 formal verification candidates. Neutral reference data (CC0 1.0), not legal advice.",
            "license": {"name": "CC0-1.0", "url": "https://creativecommons.org/publicdomain/zero/1.0/"}
        },
        "servers": [{"url": base_root}],
        "paths": {
            "/api/v1/manifest.json": {"get": {"operationId": "getManifest", "summary": "Unified atlas counts, provenance, and endpoint directory", "responses": {"200": {"description": "JSON manifest"}}}},
            "/api/v1/search-index.json": {"get": {"operationId": "getSearchIndex", "summary": "Unified entity index across cases, statutes, decrees, ordinances, domains, exams, and numeric chains", "responses": {"200": {"description": "Entity index"}}}},
            "/api/v1/graph.json": {"get": {"operationId": "getHierarchyGraph", "summary": "6-tier Korean legal relationship graph", "responses": {"200": {"description": "Graph JSON"}}}},
            "/api/v1/faults.json": {"get": {"operationId": "getFaultsSummary", "summary": "Lean 4 verification & review candidate summary across central statutes, ordinances, and delegation chains", "responses": {"200": {"description": "Faults JSON"}}}},
            "/data/search.json": {"get": {"operationId": "getFullSearchIndex", "summary": "Complete searchable index including all 1,466 municipal ordinances and 1,214 Capital Markets Act articles", "responses": {"200": {"description": "Full search JSON"}}}},
            "/llms.txt": {"get": {"operationId": "getLlmsTxt", "summary": "Concise markdown entry point for LLM agents", "responses": {"200": {"description": "Markdown text"}}}},
            "/llms-full.txt": {"get": {"operationId": "getLlmsFullTxt", "summary": "Comprehensive markdown index of statutes, cases, domains, exams, and Lean modules", "responses": {"200": {"description": "Markdown text"}}}}
        }
    });
    put_json(outputs, "openapi.json", &openapi);

    // 6. /.well-known/agent-card.json — A2A / Agent Discovery card
    let agent_card = json!({
        "schema": "agent-card.v1",
        "name": "kr-law-atlas",
        "display_name": "한국 법령 통합 지도 & Lean 4 형식 검증 아틀라스",
        "url": base_root,
        "documentation_url": format!("{base_root}/llms.txt"),
        "openapi_url": format!("{base_root}/openapi.json"),
        "manifest_url": format!("{base_root}/api/v1/manifest.json"),
        "authentication": {"type": "none"},
        "capabilities": {
            "static_json_api": true,
            "non_js_html_visible": true,
            "lean4_kernel_verified": true,
            "neutrality_enforced": true
        },
        "skills": [
            {"id": "statutory_map", "name": "6-Tier Statutory Map", "description": "Traverse Act -> Presidential Decree -> Enforcement Rule -> Notice/HWP -> Municipal Ordinance & Precedents."},
            {"id": "education_mode", "name": "Statutory Delegation Education", "description": "Explore 17 Korean study scopes (16 national qualification exam scopes + 1 reference scope) and step-by-step statutory delegation chains."},
            {"id": "lean_verification", "name": "Lean 4 Formal Verification & Error Audit", "description": "Inspect formal Lean 4 predicates, standard-axiom proofs, negative controls, and review candidates with SHA-256 primary quotes."}
        ],
        "sister_agents": [
            {"name": "kr-delegation-atlas", "url": "https://rnlwpql0928-ui.github.io/kr-delegation-atlas/.well-known/agent-card.json"}
        ]
    });
    put_json(outputs, ".well-known/agent-card.json", &agent_card);

    // 7. /llms-full.txt — Complete markdown index for LLM agents
    let mut full = format!(
        "# {} — Full AI Agent Index\n\n> {}\n> Base URL: {base_root}\n> Agent API: `{base_root}/api/v1/manifest.json` | OpenAPI: `{base_root}/openapi.json` | Agent Card: `{base_root}/.well-known/agent-card.json`\n\n",
        c.site_title, c.notice
    );
    full.push_str("## 1. Quick Deep-Link Protocol\n\n");
    full.push_str(&format!(
        "- Unified Map Mode: `{base_root}/index.html?mode=map&id=<entity_id>`\n"
    ));
    full.push_str(&format!(
        "- Education Mode: `{base_root}/index.html?mode=learn&id=<entity_id>`\n"
    ));
    full.push_str(&format!(
        "- Lean & Error Mode: `{base_root}/index.html?mode=lean&id=<entity_id>`\n"
    ));
    full.push_str(&format!(
        "- Direct Query: `{base_root}/index.html?q=<keyword>&mode=map`\n\n"
    ));

    full.push_str("## 2. Precedents (사건 · 판례)\n\n");
    for entry in cases {
        let ce = &entry.case;
        full.push_str(&format!(
            "- **{} {}** (`case-{}`): {} — `{base_root}/case/{}.html`\n",
            ce.court, ce.case_no, ce.prec_id, ce.ref_articles_text, ce.prec_id
        ));
    }
    full.push_str("\n## 3. Core 3-Tier Depth Statutes (자본시장법)\n\n");
    for card in g.cards.iter().filter(|card| card.stub.is_none()) {
        full.push_str(&format!(
            "- **{}** (`law-{}`): `{base_root}/law/{}.html`\n",
            card.name, card.key, card.key
        ));
    }
    if let Some(br) = bridge {
        full.push_str(
            "\n## 4. Unified 8 Delegation Domains & 17 Study Scopes (16 Qualification Exams + 1 Reference Scope)\n\n",
        );
        for d in &br.domains {
            full.push_str(&format!(
                "- **{}** (`domain-{}`): {}법령 · {}위임사슬 · {} Lean 정리 · {}후보 — {}\n",
                d.label,
                d.slug,
                comma(d.statutes),
                comma(d.chains),
                comma(d.lean_theorems),
                comma(d.candidates),
                d.url
            ));
        }
        full.push_str("\n### Top L5 Numeric Bounds\n\n");
        for ch in &br.top_chains {
            full.push_str(&format!(
                "- **{} {}** (`chain-{}`): 지자체 {}건(범위 밖 {}건) — {}\n",
                ch.law_name, ch.bound_label, ch.id, ch.dots_total, ch.outside_count, ch.url
            ));
        }
    }
    if breadth.has_page() {
        full.push_str(&format!(
            "\n## 5. Breadth Audit Ledger\n\n- Central Statutes: {} laws, {} review candidates (`{base_root}/breadth.html`)\n- Municipal Ordinances: {} ordinances across {} regions, {} review candidates (`{base_root}/breadth.html`)\n",
            comma(central_laws),
            comma(central_faults),
            comma(ord_count),
            comma(ord_regions),
            comma(ord_faults)
        ));
    }
    outputs.insert("llms-full.txt".into(), full.into_bytes());
}
