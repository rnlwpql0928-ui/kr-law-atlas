//! S3 comparison with the KrLaw machine table (KrLaw, https://github.com/CodeBBakGoSu/krlaw,
//! CC BY 4.0). Key: citing law + citing article, target law + target article and paragraph.
//! Items and sub-items are dropped from our side, so they never count as a mismatch.
use crate::{
    Result, atomic_write,
    graph::{field, law_dir, location, read_rows},
    write_json,
};
use serde_json::{Value, json};
use std::{
    collections::{BTreeMap, BTreeSet},
    fs,
    path::Path,
};

pub const ATTRIBUTION: &str = "KrLaw (https://github.com/CodeBBakGoSu/krlaw), CC BY 4.0";
const KINDS: &[&str] = &["danglingRef", "refToInactive"];

fn squash(s: &str) -> String {
    s.chars().filter(|c| !c.is_whitespace()).collect()
}
fn num(s: &str) -> Option<(&str, &str)> {
    let n = s.bytes().take_while(u8::is_ascii_digit).count();
    (n > 0).then(|| (&s[..n], &s[n..]))
}
/// 「제6조의2제1항(제3호…)」 → (`6_2`, Some(`1`)); anything after the paragraph is dropped.
pub fn label_key(label: &str) -> Option<(String, Option<String>)> {
    let s = label.trim().strip_prefix('제')?;
    let (a, rest) = num(s)?;
    let mut rest = rest.strip_prefix('조')?;
    let mut key = a.to_owned();
    if let Some(r) = rest.strip_prefix('의')
        && let Some((b, r2)) = num(r)
    {
        key = format!("{a}_{b}");
        rest = r2;
    }
    let para = rest
        .trim_start()
        .strip_prefix('제')
        .and_then(num)
        .filter(|(_, r)| r.starts_with('항'))
        .map(|(p, _)| p.to_owned());
    Some((key, para))
}
/// Our place reduced to article and paragraph (paragraph 0 means none).
pub fn reduce(key: &str, path: &str) -> (String, Option<String>) {
    let para = path
        .split('/')
        .next()
        .filter(|p| !p.is_empty() && *p != "0")
        .map(|p| p.split('~').next().unwrap_or(p).to_owned());
    (key.to_owned(), para)
}
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Key {
    pub citing_law: String,
    pub citing_art: String,
    pub target_law: String,
    pub target_art: String,
    pub target_para: Option<String>,
}
/// KrLaw rows name the paragraph only when they mean it; a row without one matches any.
pub fn same(kr: &Key, ours: &Key) -> bool {
    kr.citing_law == ours.citing_law
        && kr.citing_art == ours.citing_art
        && kr.target_law == ours.target_law
        && kr.target_art == ours.target_art
        && (kr.target_para.is_none() || kr.target_para == ours.target_para)
}

fn esc(s: &str) -> String {
    s.replace('\\', "\\\\")
        .replace('\t', "\\t")
        .replace('\n', "\\n")
        .replace('\r', "\\r")
}
fn tsv(header: &[&str], rows: &[Vec<String>]) -> Vec<u8> {
    let mut out = header.join("\t");
    out.push('\n');
    for r in rows {
        out.push_str(&r.iter().map(|c| esc(c)).collect::<Vec<_>>().join("\t"));
        out.push('\n');
    }
    out.into_bytes()
}

pub struct Args<'a> {
    pub items: &'a Path,
    pub results: &'a Path,
    pub graph: &'a Path,
    pub out: &'a Path,
}

struct Edge {
    key: Key,
    reason: String,
    evidence: String,
    from: String,
}

fn is_act(f: &Value) -> bool {
    let site_law = f["site"]
        .as_str()
        .and_then(|s| s.split(':').nth(1))
        .unwrap_or("");
    let law_kind = f["law_kind"].as_str().unwrap_or("");
    law_kind == "법률" || (law_kind.is_empty() && site_law == "act")
}

pub fn run(a: &Args<'_>) -> Result<()> {
    let metas = read_rows(&a.graph.join("laws.jsonl"))?;
    let mut names: BTreeMap<String, String> = BTreeMap::new();
    for m in &metas {
        names.insert(field(m, "id")?.to_owned(), squash(field(m, "law_name")?));
    }
    let corpus: BTreeSet<&String> = names.values().collect();
    let name_of = |id: &str| names.get(id).cloned();
    // Our comparable reference faults (acts only, matching `KINDS`), reduced to article and paragraph.
    let mut ours: Vec<(Key, Value)> = Vec::new();
    for f in read_rows(&a.results.join("faults.jsonl"))? {
        let kind = f["kind"].as_str().unwrap_or("");
        if f["family"] != "reference" || !is_act(&f) || !KINDS.contains(&kind) {
            continue;
        }
        let (Some(site), Some(target)) = (f["site"].as_str(), f["target"].as_str()) else {
            continue;
        };
        let (Some((sart, skey, _)), Some((tart, tkey, tpath))) = (location(site), location(target))
        else {
            continue;
        };
        let (Some(sl), Some(tl)) = (
            sart.split_once('#').and_then(|x| name_of(x.0)),
            tart.split_once('#').and_then(|x| name_of(x.0)),
        ) else {
            continue;
        };
        let (target_art, target_para) = reduce(&tkey, &tpath);
        ours.push((
            Key {
                citing_law: sl,
                citing_art: skey,
                target_law: tl,
                target_art,
                target_para,
            },
            f,
        ));
    }
    // Unresolved graph citations (including name_unknown) for the same key.
    let mut edges = Vec::new();
    for m in &metas {
        let law = squash(field(m, "law_name")?);
        for e in read_rows(&law_dir(a.graph, m)?.join("unresolved.jsonl"))? {
            let from = field(&e, "from")?.to_owned();
            let Some((_, skey, _)) = location(&from) else {
                continue;
            };
            let target_law = e["target_law"]
                .as_str()
                .and_then(name_of)
                .unwrap_or_default();
            let (target_art, target_para) = match e["target_key"].as_str() {
                Some(k) => reduce(k, e["target_path"].as_str().unwrap_or("")),
                None => (String::new(), None),
            };
            edges.push(Edge {
                key: Key {
                    citing_law: law.clone(),
                    citing_art: skey,
                    target_law,
                    target_art,
                    target_para,
                },
                reason: e["reason"].as_str().unwrap_or("").to_owned(),
                evidence: squash(e["evidence"].as_str().unwrap_or("")),
                from,
            });
        }
    }
    let edge_hits = |kr: &Key, only: Option<&str>| -> Vec<String> {
        let mut ids: Vec<String> = edges
            .iter()
            .filter(|e| only.is_none_or(|r| e.reason == r))
            .filter(|e| e.key.citing_law == kr.citing_law && e.key.citing_art == kr.citing_art)
            .filter(|e| e.key.target_law == kr.target_law || e.evidence.contains(&kr.target_law))
            .filter(|e| {
                e.key.target_art.is_empty()
                    || (e.key.target_art == kr.target_art
                        && (kr.target_para.is_none() || kr.target_para == e.key.target_para))
            })
            .map(|e| e.from.clone())
            .collect();
        ids.sort();
        ids.dedup();
        ids
    };
    let text = fs::read_to_string(a.items)?;
    let mut lines = text.lines();
    let header: Vec<&str> = lines
        .next()
        .ok_or("empty KrLaw table")?
        .trim_start_matches('\u{feff}')
        .split('\t')
        .collect();
    let col = |n: &str| {
        header
            .iter()
            .position(|h| *h == n)
            .ok_or_else(|| format!("KrLaw table lacks {n}"))
    };
    let cols = [
        "src",
        "id",
        "family",
        "class",
        "verdict",
        "grade",
        "citing_law",
        "citing_art",
        "target_law",
        "target_art",
    ]
    .map(col);
    let mut idx = [0usize; 10];
    for (i, c) in cols.into_iter().enumerate() {
        idx[i] = c?;
    }
    let mut out_rows = Vec::new();
    let mut matched_ids: BTreeSet<String> = BTreeSet::new();
    let (mut by_match, mut by_fv, mut control) = (
        BTreeMap::new(),
        BTreeMap::<String, BTreeMap<String, usize>>::new(),
        BTreeMap::new(),
    );
    let mut rows_n = 0usize;
    for line in lines.filter(|l| !l.trim().is_empty()) {
        let c: Vec<&str> = line.split('\t').collect();
        let g = |i: usize| c.get(idx[i]).copied().unwrap_or("").trim();
        rows_n += 1;
        let (src, family, verdict, grade) = (g(0), g(2), g(4), g(5));
        let citing = label_key(g(7));
        let target = label_key(g(9));
        let kr = Key {
            citing_law: squash(g(6)),
            citing_art: citing.as_ref().map(|x| x.0.clone()).unwrap_or_default(),
            target_law: squash(g(8)),
            target_art: target.as_ref().map(|x| x.0.clone()).unwrap_or_default(),
            target_para: target.and_then(|x| x.1),
        };
        let (m, ids) = if !corpus.contains(&kr.citing_law) || citing.is_none() {
            ("out_of_scope", vec![])
        } else if src == "outdated" {
            let hits = edge_hits(&kr, Some("name_unknown"));
            if hits.is_empty() {
                let other = edge_hits(&kr, None);
                if other.is_empty() {
                    ("krlaw_only", vec![])
                } else {
                    ("ours_unresolved", other)
                }
            } else {
                ("both", hits)
            }
        } else {
            let hits: Vec<String> = ours
                .iter()
                .filter(|(k, _)| same(&kr, k))
                .filter_map(|(_, f)| f["id"].as_str().map(str::to_owned))
                .collect();
            if !hits.is_empty() {
                ("both", hits)
            } else {
                let other = edge_hits(&kr, None);
                if other.is_empty() {
                    ("krlaw_only", vec![])
                } else {
                    ("ours_unresolved", other)
                }
            }
        };
        let negative = grade.is_empty() || grade == "excluded";
        // Control rows that we also flag are matched too, so they stay out of ours_only.
        if m == "both" && src != "outdated" {
            matched_ids.extend(ids.iter().cloned());
        }
        *by_match.entry(m.to_owned()).or_insert(0usize) += 1;
        *by_fv
            .entry(format!("{src}/{family}/{verdict}"))
            .or_default()
            .entry(m.to_owned())
            .or_insert(0) += 1;
        if negative {
            *control.entry(m.to_owned()).or_insert(0usize) += 1;
        }
        let mut row: Vec<String> = (0..10).map(|i| g(i).to_owned()).collect();
        row.push(m.to_owned());
        row.push(ids.join(","));
        row.push(if negative { "yes" } else { "no" }.to_owned());
        out_rows.push(row);
    }
    let mut only_rows = Vec::new();
    for (k, f) in &ours {
        let kind = f["kind"].as_str().unwrap_or("");
        let id = f["id"].as_str().unwrap_or("");
        if is_act(f) && KINDS.contains(&kind) && !matched_ids.contains(id) {
            only_rows.push(vec![
                id.to_owned(),
                kind.to_owned(),
                f["law_name"].as_str().unwrap_or("").to_owned(),
                k.citing_art.clone(),
                k.target_law.clone(),
                k.target_art.clone(),
                k.target_para.clone().unwrap_or_default(),
                f["words"].as_str().unwrap_or("").to_owned(),
            ]);
        }
    }
    only_rows.sort();
    let mut head = vec![
        "src",
        "id",
        "family",
        "class",
        "verdict",
        "grade",
        "citing_law",
        "citing_art",
        "target_law",
        "target_art",
    ];
    head.extend(["match", "ours_ids", "negative_control"]);
    atomic_write(&a.out.join("krlaw_compare.tsv"), &tsv(&head, &out_rows))?;
    atomic_write(
        &a.out.join("ours_only.tsv"),
        &tsv(
            &[
                "id",
                "kind",
                "law_name",
                "citing_art",
                "target_law",
                "target_art",
                "target_para",
                "words",
            ],
            &only_rows,
        ),
    )?;
    write_json(
        &a.out.join("krlaw_compare_summary.json"),
        &json!({"attribution":ATTRIBUTION,"krlaw_rows":rows_n,"by_match":by_match,
        "by_src_family_verdict":by_fv,"negative_control":{"rule":"grade empty or excluded","rows":control.values().sum::<usize>(),"by_match":control},
        "ours_considered":{"family":"reference","kinds":KINDS,"law_kind":"법률","rows":ours.iter().filter(|(_,f)|is_act(f) && KINDS.contains(&f["kind"].as_str().unwrap_or(""))).count()},
        "ours_only":only_rows.len(),
        "key":"citing law + citing article; target law + target article + paragraph (items and sub-items dropped; a KrLaw row without a paragraph matches any paragraph)"}),
    )
}
