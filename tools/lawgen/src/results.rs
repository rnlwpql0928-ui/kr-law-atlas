//! S3 result files from check (proof) and machine faults: CSV, JSONL, SQLite, per-family
//! JSONL, summary and fault-explorer data. Paths inside outputs are relative only.
use crate::{
    Result, atomic_write,
    check::{self, LawData},
    graph::{field, law_dir, location, read_rows},
    machine::{tier_name, tier_rank},
    sha256, write_json,
};
use serde_json::{Map, Value, json};
use std::{
    collections::{BTreeMap, BTreeSet},
    fs,
    path::Path,
};

pub const COLUMNS: &[&str] = &[
    "id",
    "family",
    "kind",
    "method",
    "basis",
    "rule",
    "law_id",
    "law_name",
    "law_kind",
    "site",
    "site_label",
    "target",
    "target_label",
    "target_law_kind",
    "cross_tier",
    "evidence",
    "evidence_args",
    "words",
    "matched",
    "note",
    "source_url",
    "fetched_at",
];
pub const FAMILIES: &[&str] = &["reference", "numbering", "wording", "outdated"];
const MOK: &str = "가나다라마바사아자차카타파하거너더러머버서어저처커터퍼허";
/// Above this many rows the explorer script drops evidence_args and cuts words.
pub const LIGHT_ROWS: usize = 50_000;

fn branch(s: &str, unit: &str) -> String {
    match s.split_once('_') {
        Some((a, b)) => format!("제{a}{unit}의{b}"),
        None => format!("제{s}{unit}"),
    }
}
/// 「제N조의M」 for an article key.
pub fn art_label(key: &str) -> String {
    branch(key, "조")
}
/// 「제N조제M항제K호다목」 for a key and canonical path (항 0 is not printed).
pub fn place_label(key: &str, path: &str) -> String {
    let mut s = art_label(key);
    for (depth, part) in path.split('/').filter(|p| !p.is_empty()).enumerate() {
        match depth {
            0 if part == "0" => {}
            0 => s.push_str(&branch(part, "항")),
            1 => s.push_str(&branch(part, "호")),
            2 => {
                let (n, rest) = part.split_once('_').unwrap_or((part, ""));
                match n
                    .parse::<usize>()
                    .ok()
                    .and_then(|i| MOK.chars().nth(i.wrapping_sub(1)))
                {
                    Some(c) if rest.is_empty() => s.push_str(&format!("{c}목")),
                    Some(c) => s.push_str(&format!("{c}목의{rest}")),
                    None => s.push_str(&format!("{part}목")),
                }
            }
            _ => s.push_str(&format!(" {part})")),
        }
    }
    s
}

/// Named evidence arguments (the Lean evidence form's parameters).
pub fn evidence_args(ev: &Value) -> Value {
    let a = |i: usize| ev["args"][i].clone();
    let num = |i: usize| {
        ev["args"][i]
            .as_str()
            .and_then(|s| s.parse::<u64>().ok())
            .map_or(Value::Null, |n| json!(n))
    };
    let sec = ev["section_id"].clone();
    let law = ev["law"].clone();
    match ev["kind"].as_str().unwrap_or("") {
        "missing" | "inactive" | "duplicate" | "noChildren" => json!({"sec":sec,"path":a(0)}),
        "levelSlip" => json!({"sec":sec,"said":a(0),"fits":a(1)}),
        "gap" => json!({"sec":sec,"before":a(0),"skipped":a(1),"after":a(2)}),
        "noArticle" | "dupArticle" => json!({"law":law,"key":a(0)}),
        "artGap" => json!({"law":law,"before":a(0),"skipped":a(1),"after":a(2)}),
        "noImpl" => json!({"sub":law,"cites":ev["cites"],"art":a(0)}),
        "figures" => json!({"digits":num(0),"spelled":num(1)}),
        "pastDate" => json!({"date":num(0),"asOf":num(1)}),
        "oldName" => json!({"name":a(0),"source":a(1)}),
        "noDelegWord" => json!({"said":a(0),"found":ev["found"]}),
        _ => json!({"args":ev["args"]}),
    }
}

struct LawInfo<'a> {
    meta: &'a Value,
    data: &'a LawData,
    tier: String,
    url: String,
    fetched_at: Option<String>,
}

fn read_fetch_log(path: &Path) -> Result<BTreeMap<(String, String), String>> {
    let text = fs::read_to_string(path)?;
    let mut lines = text.lines();
    let header: Vec<_> = lines
        .next()
        .ok_or("empty fetch log")?
        .trim_start_matches('\u{feff}')
        .split('\t')
        .collect();
    let col = |n: &str| header.iter().position(|h| *h == n);
    let (Some(mi), Some(ei)) = (col("mst"), col("ef_yd")) else {
        return Err("fetch log lacks mst/ef_yd".into());
    };
    let ti = col("finished_at")
        .or_else(|| col("fetched_at"))
        .ok_or("fetch log lacks finished_at")?;
    let mut out = BTreeMap::new();
    for line in lines.filter(|l| !l.trim().is_empty()) {
        let c: Vec<_> = line.split('\t').collect();
        if let (Some(m), Some(e), Some(t)) = (c.get(mi), c.get(ei), c.get(ti)) {
            out.insert((m.to_string(), e.to_string()), t.to_string());
        }
    }
    Ok(out)
}

fn row(f: &Value, infos: &BTreeMap<&str, LawInfo<'_>>) -> Result<Value> {
    let site = field(f, "site")?;
    let (art, key, path) = location(site).ok_or("invalid site")?;
    let law_id = art.split_once('#').ok_or("invalid site")?.0;
    let info = infos.get(law_id).ok_or("fault in unknown law")?;
    let target = f["target"].as_str().filter(|t| *t != "-");
    let (target_label, target_kind, cross) = match target {
        Some(t) => {
            let tl = t.split_once('#').map_or(t, |x| x.0);
            let tinfo = infos.get(tl);
            let name = tinfo.map(|i| i.data.law_name.as_str());
            let label = match location(t) {
                Some((_, k, p)) => {
                    let place = place_label(&k, &p);
                    match name {
                        Some(n) if tl != law_id => format!("{n} {place}"),
                        _ => place,
                    }
                }
                None => name.unwrap_or(tl).to_owned(),
            };
            let cross = tier_rank(tl).is_some_and(|r| Some(r) != tier_rank(law_id));
            (json!(label), tinfo.map(|i| json!(i.tier)), cross)
        }
        None => (Value::Null, None, false),
    };
    let method = field(f, "method")?;
    let basis = if method == "proof" {
        "proved"
    } else {
        "mechanical"
    };
    let matched = if f["matched"].is_object() {
        f["matched"].clone()
    } else {
        let span = &f["quote_span"];
        let words = field(f, "words")?;
        match (span[0].as_u64(), span[1].as_u64()) {
            (Some(s), Some(e)) => {
                let text = words.get(s as usize..e as usize).unwrap_or("");
                json!({"text":text,"start":s,"end":e})
            }
            _ => Value::Null,
        }
    };
    let mut m = Map::new();
    let pairs = [
        ("id", json!(field(f, "id")?)),
        ("family", json!(field(f, "family")?)),
        ("kind", json!(field(f, "kind")?)),
        ("method", json!(method)),
        ("basis", json!(basis)),
        ("rule", f.get("rule").cloned().unwrap_or(Value::Null)),
        ("law_id", json!(info.data.law_id)),
        ("law_name", json!(info.data.law_name)),
        ("law_kind", json!(info.tier)),
        ("site", json!(site)),
        ("site_label", json!(place_label(&key, &path))),
        ("target", json!(target)),
        ("target_label", target_label),
        ("target_law_kind", target_kind.unwrap_or(Value::Null)),
        ("cross_tier", json!(cross)),
        ("evidence", json!(field(&f["evidence"], "kind")?)),
        ("evidence_args", evidence_args(&f["evidence"])),
        ("words", json!(field(f, "words")?)),
        ("matched", matched),
        (
            "note",
            f["note"]
                .as_str()
                .filter(|s| !s.is_empty())
                .map_or(Value::Null, |s| json!(s)),
        ),
        ("source_url", json!(info.url)),
        ("fetched_at", json!(info.fetched_at)),
    ];
    for (k, v) in pairs {
        m.insert(k.to_owned(), v);
    }
    Ok(Value::Object(m))
}

fn csv_cell(v: &Value) -> String {
    let s = match v {
        Value::Null => String::new(),
        Value::String(s) => s.clone(),
        other => other.to_string(),
    };
    if s.contains([',', '"', '\n', '\r']) {
        format!("\"{}\"", s.replace('"', "\"\""))
    } else {
        s
    }
}
/// RFC 4180 CSV (CRLF records, quoted when needed), UTF-8 without BOM.
pub fn csv(rows: &[Value]) -> String {
    let mut out = COLUMNS.join(",");
    out.push_str("\r\n");
    for r in rows {
        let cells: Vec<String> = COLUMNS.iter().map(|c| csv_cell(&r[*c])).collect();
        out.push_str(&cells.join(","));
        out.push_str("\r\n");
    }
    out
}

fn utf16_index(s: &str, byte: usize) -> usize {
    s.get(..byte).map_or(0, |p| p.encode_utf16().count())
}
/// Explorer row: `matched` offsets become UTF-16 indexes into `words`.
pub fn explorer_row(r: &Value, light: bool) -> Value {
    let mut v = r.clone();
    let words = r["words"].as_str().unwrap_or("");
    if let (Some(s), Some(e)) = (r["matched"]["start"].as_u64(), r["matched"]["end"].as_u64()) {
        v["matched"] = json!({"text":r["matched"]["text"],"start":utf16_index(words, s as usize),
            "end":utf16_index(words, e as usize)});
    }
    if light {
        if let Some(o) = v.as_object_mut() {
            o.remove("evidence_args");
        }
        if words.chars().count() > 500 {
            v["words"] = json!(words.chars().take(500).collect::<String>());
            v["words_cut"] = json!(true);
        }
    }
    v
}

fn sql_value(v: &Value) -> rusqlite::types::Value {
    use rusqlite::types::Value as S;
    match v {
        Value::Null => S::Null,
        Value::Bool(b) => S::Integer(i64::from(*b)),
        Value::Number(n) => n
            .as_i64()
            .map_or_else(|| S::Real(n.as_f64().unwrap_or(0.0)), S::Integer),
        Value::String(s) => S::Text(s.clone()),
        other => S::Text(other.to_string()),
    }
}
fn write_sqlite(path: &Path, rows: &[Value], laws: &[Value], refs: &[Value]) -> Result<()> {
    let parent = path.parent().ok_or("sqlite path without parent")?;
    fs::create_dir_all(parent)?;
    let tmp = parent.join(format!(".faults.sqlite.{}.tmp", std::process::id()));
    if tmp.exists() {
        fs::remove_file(&tmp)?;
    }
    let result = fill_sqlite(&tmp, path, rows, laws, refs);
    if result.is_err() && tmp.exists() {
        let _ = fs::remove_file(&tmp);
    }
    result
}
fn fill_sqlite(
    tmp: &Path,
    path: &Path,
    rows: &[Value],
    laws: &[Value],
    refs: &[Value],
) -> Result<()> {
    {
        let mut conn = rusqlite::Connection::open(tmp)?;
        let tables: [(&str, Vec<&str>, &[Value]); 3] = [
            ("faults", COLUMNS.to_vec(), rows),
            (
                "laws",
                vec![
                    "id",
                    "law_id",
                    "law_name",
                    "law_kind",
                    "kind_raw",
                    "mst",
                    "ef_yd",
                    "articles",
                    "places",
                    "faults",
                    "source_url",
                    "fetched_at",
                ],
                laws,
            ),
            (
                "refs_summary",
                vec![
                    "id",
                    "law_id",
                    "refs_total",
                    "refs_ok",
                    "refs_fault",
                    "refs_unresolved",
                    "cross_tier",
                    "cross_tier_unresolved",
                ],
                refs,
            ),
        ];
        let tx = conn.transaction()?;
        for (name, cols, data) in &tables {
            tx.execute_batch(&format!("CREATE TABLE {name} ({});", cols.join(", ")))?;
            let marks = vec!["?"; cols.len()].join(", ");
            let mut stmt = tx.prepare(&format!("INSERT INTO {name} VALUES ({marks})"))?;
            for r in data.iter() {
                stmt.execute(rusqlite::params_from_iter(
                    cols.iter().map(|c| sql_value(&r[*c])),
                ))?;
            }
        }
        tx.execute_batch(
            "CREATE INDEX faults_law_id ON faults(law_id);
             CREATE INDEX faults_family ON faults(family);
             CREATE INDEX faults_kind ON faults(kind);",
        )?;
        tx.commit()?;
        conn.close().map_err(|(_, e)| e)?;
    }
    fs::rename(tmp, path)?;
    Ok(())
}

/// UTC time as YYYY-MM-DDTHH:MM:SSZ (no calendar dependency).
pub fn utc_now() -> String {
    let secs = std::time::SystemTime::now()
        .duration_since(std::time::UNIX_EPOCH)
        .map_or(0, |d| d.as_secs());
    let days = (secs / 86_400) as i64;
    let rem = secs % 86_400;
    // Howard Hinnant's civil_from_days.
    let z = days + 719_468;
    let era = z.div_euclid(146_097);
    let doe = z - era * 146_097;
    let yoe = (doe - doe / 1460 + doe / 36_524 - doe / 146_096) / 365;
    let doy = doe - (365 * yoe + yoe / 4 - yoe / 100);
    let mp = (5 * doy + 2) / 153;
    let d = doy - (153 * mp + 2) / 5 + 1;
    let m = if mp < 10 { mp + 3 } else { mp - 9 };
    let y = yoe + era * 400 + i64::from(m <= 2);
    format!(
        "{y:04}-{m:02}-{d:02}T{:02}:{:02}:{:02}Z",
        rem / 3600,
        rem % 3600 / 60,
        rem % 60
    )
}

pub struct Args<'a> {
    pub check: &'a Path,
    pub machine: &'a Path,
    pub graph: &'a Path,
    pub out: &'a Path,
    pub explorer: Option<&'a Path>,
    pub fetch_log: Option<&'a Path>,
    pub generated_at: Option<&'a str>,
}

fn bump(map: &mut BTreeMap<String, usize>, key: &str) {
    *map.entry(key.to_owned()).or_default() += 1;
}
fn cross_of(src: &str, e: &Value) -> Option<bool> {
    match e["target_law"].as_str() {
        Some(t) => Some(tier_rank(t) != tier_rank(src)),
        None if e["kind"] == "delegation" => Some(true),
        None => None,
    }
}

pub fn run(a: &Args<'_>) -> Result<()> {
    let metas = read_rows(&a.graph.join("laws.jsonl"))?;
    let laws = check::load_laws(a.graph)?;
    let log = a
        .fetch_log
        .map(read_fetch_log)
        .transpose()?
        .unwrap_or_default();
    let mut infos: BTreeMap<&str, LawInfo<'_>> = BTreeMap::new();
    for m in &metas {
        let id = field(m, "id")?;
        let data = laws
            .iter()
            .find(|l| l.id == id)
            .ok_or("law metadata without data")?;
        infos.insert(
            id,
            LawInfo {
                meta: m,
                data,
                tier: tier_name(field(m, "kind")?),
                url: format!(
                    "https://www.law.go.kr/LSW/lsInfoP.do?lsiSeq={}&efYd={}",
                    data.mst, data.ef_yd
                ),
                fetched_at: log.get(&(data.mst.clone(), data.ef_yd.clone())).cloned(),
            },
        );
    }
    let mut faults = read_rows(&a.check.join("faults.jsonl"))?;
    faults.extend(read_rows(&a.machine.join("faults.jsonl"))?);
    let mut rows = faults
        .iter()
        .map(|f| row(f, &infos))
        .collect::<Result<Vec<_>>>()?;
    rows.sort_by(|x, y| x["id"].as_str().cmp(&y["id"].as_str()));
    if rows.windows(2).any(|w| w[0]["id"] == w[1]["id"]) {
        return Err("duplicate fault id across check and machine".into());
    }
    // References per law.
    let ok_rows = read_rows(&a.check.join("ok_refs.jsonl"))?;
    let unresolved = read_rows(&a.check.join("unresolved.jsonl"))?;
    let law_of = |e: &Value| -> Result<String> {
        Ok(field(e, "from")?
            .split_once('#')
            .ok_or("invalid edge source")?
            .0
            .to_owned())
    };
    let mut ok_by: BTreeMap<String, usize> = BTreeMap::new();
    for e in &ok_rows {
        bump(&mut ok_by, &law_of(e)?);
    }
    let (mut un_by, mut cross_un_by, mut reasons) =
        (BTreeMap::new(), BTreeMap::new(), BTreeMap::new());
    for e in &unresolved {
        let src = law_of(e)?;
        bump(&mut un_by, &src);
        bump(&mut reasons, e["reason"].as_str().unwrap_or("unknown"));
        if cross_of(&src, e) == Some(true) {
            bump(&mut cross_un_by, &src);
        }
    }
    let (mut refs_rows, mut law_rows) = (Vec::new(), Vec::new());
    let (mut total, mut cross_total, mut unknown_tier) = (0usize, 0usize, 0usize);
    let mut fault_by_law: BTreeMap<&str, usize> = BTreeMap::new();
    for r in &rows {
        *fault_by_law
            .entry(
                r["site"]
                    .as_str()
                    .and_then(|s| s.split_once('#'))
                    .map_or("", |x| x.0),
            )
            .or_default() += 1;
    }
    let mut by_tier: BTreeMap<String, (usize, usize)> = BTreeMap::new();
    for (id, info) in &infos {
        let edges = read_rows(&law_dir(a.graph, info.meta)?.join("edges.jsonl"))?;
        let mut cross = 0usize;
        for e in &edges {
            match cross_of(id, e) {
                Some(true) => cross += 1,
                None => unknown_tier += 1,
                Some(false) => {}
            }
        }
        total += edges.len();
        cross_total += cross;
        let ok = ok_by.get(*id).copied().unwrap_or(0);
        let un = un_by.get(*id).copied().unwrap_or(0);
        refs_rows.push(
            json!({"id":id,"law_id":info.data.law_id,"refs_total":edges.len(),"refs_ok":ok,
            "refs_fault":edges.len().saturating_sub(ok+un),"refs_unresolved":un,"cross_tier":cross,
            "cross_tier_unresolved":cross_un_by.get(*id).copied().unwrap_or(0)}),
        );
        let nf = fault_by_law.get(id).copied().unwrap_or(0);
        let t = by_tier.entry(info.tier.clone()).or_default();
        t.0 += 1;
        t.1 += nf;
        law_rows.push(json!({"id":id,"law_id":info.data.law_id,"law_name":info.data.law_name,"law_kind":info.tier,
            "kind_raw":info.meta["kind"],"mst":info.data.mst,"ef_yd":info.data.ef_yd,"articles":info.data.sections.len(),
            "places":info.data.sections.iter().map(|s|s.subs.len()).sum::<usize>(),"faults":nf,
            "source_url":info.url,"fetched_at":info.fetched_at}));
    }
    let ok_total = ok_rows.len();
    // Fault counts.
    let mut by_family: BTreeMap<&str, Value> =
        ["reference", "numbering", "wording", "logic", "outdated"]
            .iter()
            .map(|f| (*f, json!({"total":0,"proof":0,"machine":0})))
            .collect();
    let mut by_kind: BTreeMap<String, Value> = BTreeMap::new();
    let (mut by_method, mut by_basis) = (BTreeMap::new(), BTreeMap::new());
    let mut family_rows: BTreeMap<&str, Vec<Value>> =
        FAMILIES.iter().map(|f| (*f, vec![])).collect();
    for r in &rows {
        let fam = field(r, "family")?;
        let kind = field(r, "kind")?;
        let method = field(r, "method")?;
        for v in [
            by_family
                .entry(fam)
                .or_insert_with(|| json!({"total":0,"proof":0,"machine":0})),
            by_kind
                .entry(kind.to_owned())
                .or_insert_with(|| json!({"family":fam,"total":0,"proof":0,"machine":0})),
        ] {
            for k in ["total", method] {
                v[k] = json!(v[k].as_u64().unwrap_or(0) + 1);
            }
        }
        bump(&mut by_method, method);
        bump(&mut by_basis, field(r, "basis")?);
        family_rows.entry(fam).or_default().push(r.clone());
    }
    let mut top: Vec<(&&str, &usize)> = fault_by_law.iter().collect();
    top.sort_by(|x, y| y.1.cmp(x.1).then(x.0.cmp(y.0)));
    let top_laws: Vec<Value> = top
        .into_iter()
        .take(20)
        .filter_map(|(id, n)| {
            infos.get(*id).map(|i| {
                json!({"law_id":i.data.law_id,"id":id,"law_name":i.data.law_name,"law_kind":i.tier,"count":n})
            })
        })
        .collect();
    let machine_summary: Value =
        serde_json::from_slice(&fs::read(a.machine.join("machine_summary.json"))?)?;
    let fetched: BTreeSet<&str> = infos
        .values()
        .filter_map(|i| i.fetched_at.as_deref().and_then(|t| t.get(..10)))
        .collect();
    let fetched_on = match (fetched.first(), fetched.last()) {
        (Some(f), Some(l)) if f == l => json!(f),
        (Some(f), Some(l)) => json!(format!("{f}~{l}")),
        _ => Value::Null,
    };
    let generated_at = a.generated_at.map_or_else(utc_now, str::to_owned);
    let tiers: BTreeMap<&String, Value> = by_tier
        .iter()
        .map(|(t, (l, f))| (t, json!({"laws":l,"faults":f})))
        .collect();
    let summary = json!({
        "generated_at": generated_at,
        "as_of": machine_summary["as_of"],
        "fetched_on": fetched_on,
        "laws": infos.len(),
        "articles": laws.iter().map(|l| l.sections.len()).sum::<usize>(),
        "places": laws.iter().map(|l| l.sections.iter().map(|s| s.subs.len()).sum::<usize>()).sum::<usize>(),
        "refs_total": total,
        "refs_ok": ok_total,
        "refs_fault": total.saturating_sub(ok_total + unresolved.len()),
        "refs_unresolved": unresolved.len(),
        "unresolved_by_reason": reasons,
        "faults": rows.len(),
        "by_family": by_family,
        "by_kind": by_kind,
        "by_method": by_method,
        "by_basis": by_basis,
        "by_tier": tiers,
        "cross_tier_refs": {"total": cross_total, "unresolved": cross_un_by.values().sum::<usize>(), "tier_unknown": unknown_tier},
        "top_laws": top_laws,
        "machine": {"by_rule": machine_summary["by_rule"], "unresolved_by_rule": machine_summary["unresolved_by_rule"],
            "figure_patterns_seen": machine_summary["figure_patterns_seen"], "staleName_ran": machine_summary["staleName_ran"]},
        "grade": "none: every row is a case awaiting review",
    });
    let out = a.out;
    let mut files = BTreeMap::new();
    let mut put = |name: &str, bytes: Vec<u8>, n: usize| -> Result<()> {
        atomic_write(&out.join(name), &bytes)?;
        files.insert(name.to_owned(), json!({"sha256":sha256(&bytes),"rows":n}));
        Ok(())
    };
    put("faults.csv", csv(&rows).into_bytes(), rows.len())?;
    let jsonl = |rs: &[Value]| -> Result<Vec<u8>> {
        let mut b = Vec::new();
        for r in rs {
            serde_json::to_writer(&mut b, r)?;
            b.push(b'\n');
        }
        Ok(b)
    };
    put("faults.jsonl", jsonl(&rows)?, rows.len())?;
    for (fam, rs) in &family_rows {
        put(&format!("by_family/{fam}.jsonl"), jsonl(rs)?, rs.len())?;
    }
    put("laws.jsonl", jsonl(&law_rows)?, law_rows.len())?;
    put("refs_summary.jsonl", jsonl(&refs_rows)?, refs_rows.len())?;
    write_sqlite(&out.join("faults.sqlite"), &rows, &law_rows, &refs_rows)?;
    write_json(&out.join("summary.json"), &summary)?;
    write_json(
        &out.join("manifest.json"),
        &json!({"files":files,"sqlite":{"file":"faults.sqlite","tables":["faults","laws","refs_summary"],
            "faults":rows.len(),"laws":law_rows.len(),"refs_summary":refs_rows.len()},"summary":"summary.json"}),
    )?;
    if let Some(dir) = a.explorer {
        let full: Vec<Value> = rows.iter().map(|r| explorer_row(r, false)).collect();
        let light = rows.len() > LIGHT_ROWS;
        let script: Vec<Value> = rows.iter().map(|r| explorer_row(r, light)).collect();
        let mut s = summary.clone();
        s["sample"] = json!(false);
        let mut fj = serde_json::to_vec(&full)?;
        fj.push(b'\n');
        atomic_write(&dir.join("faults.json"), &fj)?;
        write_json(&dir.join("summary.json"), &s)?;
        let wrap = |name: &str, v: &Value| -> Result<()> {
            let text = format!("window.{name} = {};\n", serde_json::to_string(v)?);
            atomic_write(
                &dir.join(if name == "LAW_FAULTS" {
                    "faults.js"
                } else {
                    "summary.js"
                }),
                text.as_bytes(),
            )
        };
        wrap("LAW_FAULTS", &Value::Array(script))?;
        wrap("LAW_SUMMARY", &s)?;
    }
    Ok(())
}
