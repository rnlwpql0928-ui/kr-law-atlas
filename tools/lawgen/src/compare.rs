use crate::{Result, atomic_write, parse::parse_file, sha256, write_json};
use serde_json::{Value, json};
use std::{
    collections::{BTreeMap, BTreeSet},
    fs,
    path::Path,
};

const FLAGS: [(u8, &str); 6] = [(1, "Q"), (2, "D"), (4, "W"), (8, "I"), (16, "N"), (32, "C")];

fn remove_marked(s: &str, start: &str, end: &str, allowed: impl Fn(&str) -> bool) -> String {
    let mut out = String::new();
    let mut rest = s;
    while let Some((a, b)) = rest.split_once(start) {
        out.push_str(a);
        if let Some((inner, tail)) = b.split_once(end) {
            if !allowed(inner) {
                out.push_str(start);
                out.push_str(inner);
                out.push_str(end);
            }
            rest = tail;
        } else {
            out.push_str(start);
            out.push_str(b);
            return out;
        }
    }
    out.push_str(rest);
    out
}

fn is_note(s: &str) -> bool {
    [
        "본조신설",
        "제목개정",
        "종전",
        "본조개정",
        "전문개정",
        "본조이동",
        "조문이동",
        "제목신설",
        "본항신설",
        "본항개정",
        "본조삭제",
    ]
    .iter()
    .any(|k| s.starts_with(k))
}

// Normalize dates only inside amendment annotations, not dates in statutory prose.
fn dates(s: &str) -> String {
    let mut rest = s;
    let mut out = String::new();
    while let Some((before, after)) = rest.split_once('<') {
        out.push_str(before);
        out.push('<');
        let Some((inner, tail)) = after.split_once('>') else {
            out.push_str(after);
            return out;
        };
        let original_inner = inner;
        let inner = inner.trim();
        let starts = [
            "개정",
            "신설",
            "전문개정",
            "본조신설",
            "삭제",
            "본항신설",
            "본조개정",
            "제목개정",
            "일부개정",
            "타법개정",
            "전부개정",
        ]
        .iter()
        .any(|k| inner.starts_with(k))
            || inner.starts_with(|c: char| c.is_ascii_digit());
        if starts {
            // Split into comma-delimited date chunks, preserve the marker and
            // non-date material; only three dot-separated numeric components.
            let mut chunks = Vec::new();
            for part in inner.split(',') {
                let part = part.trim();
                let pos = part.find(|c: char| c.is_ascii_digit());
                if let Some(pos) = pos {
                    let (prefix, date) = part.split_at(pos);
                    let date = date.trim_end_matches('.').trim_end();
                    let fields: Vec<_> = date.split('.').map(str::trim).collect();
                    if fields.len() == 3
                        && fields[0].len() == 4
                        && fields.iter().all(|f| crate::digits(f))
                    {
                        chunks.push(format!("{prefix}{}", fields.join(".")));
                        continue;
                    }
                }
                chunks.push(part.to_owned());
            }
            out.push_str(&chunks.join(", "));
        } else {
            out.push_str(original_inner);
        }
        out.push('>');
        rest = tail;
    }
    out.push_str(rest);
    out
}

fn normalized(s: &str, mask: u8) -> String {
    let mut t = s.to_owned();
    if mask & 32 != 0 {
        t = t
            .chars()
            .map(|c| {
                let n = c as u32;
                match n {
                    0x246f..=0x2473 => format!("<{}>", n - 0x2460 + 1),
                    0x3251..=0x325f => format!("<{}>", n - 0x3251 + 21),
                    0x32b1..=0x32bf => format!("<{}>", n - 0x32b1 + 36),
                    _ => c.to_string(),
                }
            })
            .collect();
    }
    if mask & 16 != 0 {
        t = remove_marked(&t, "[", "]", is_note);
        // Removing standalone notes should not leave an artificial blank line.
        t = t
            .lines()
            .filter(|l| !l.trim().is_empty())
            .collect::<Vec<_>>()
            .join("\n");
    }
    if mask & 8 != 0 {
        t = remove_marked(&t, "[그림:", "]", crate::digits);
        t = remove_marked(&t, "<img", ">", |s| s.contains("flSeq="));
    }
    if mask & 1 != 0 {
        t = t.replace(['“', '”'], "\"").replace(['‘', '’'], "'");
    }
    if mask & 2 != 0 {
        t = dates(&t);
    }
    if mask & 4 != 0 {
        t.retain(|c| !c.is_whitespace());
    }
    t
}

pub fn classify(web: &str, mcp: &str) -> Vec<String> {
    if web == mcp {
        return vec!["exact".into()];
    }
    // Find the smallest set of transformations that actually explains the difference.
    for n in 1..=6 {
        for mask in 1u8..64 {
            if mask.count_ones() == n && normalized(web, mask) == normalized(mcp, mask) {
                return FLAGS
                    .iter()
                    .filter(|(bit, _)| mask & bit != 0)
                    .map(|(_, name)| (*name).into())
                    .collect();
            }
        }
    }
    vec!["other".into()]
}

fn read_jsonl(path: &Path) -> Result<BTreeMap<String, Value>> {
    let mut map = BTreeMap::new();
    for line in fs::read_to_string(path)?.lines() {
        if line.trim().is_empty() {
            continue;
        }
        let v: Value = serde_json::from_str(line)?;
        let id = v["id"].as_str().ok_or("missing id in graph")?.to_owned();
        if map.insert(id.clone(), v).is_some() {
            return Err(format!("duplicate graph id {id}").into());
        }
    }
    Ok(map)
}

pub fn mcp_payload(raw: &[u8]) -> Result<Value> {
    let v: Value = match serde_json::from_slice(raw) {
        Ok(value) => value,
        Err(json_error) => {
            let text = std::str::from_utf8(raw)?;
            let mut candidates = text
                .lines()
                .filter_map(|line| line.strip_prefix("data:"))
                .filter_map(|line| serde_json::from_str::<Value>(line.trim()).ok())
                .filter(|v| v.get("result").is_some() || v.get("error").is_some());
            let v = candidates.next().ok_or(json_error)?;
            if candidates.next().is_some() {
                return Err("multiple MCP results in SSE".into());
            }
            v
        }
    };
    if v["jsonrpc"] != "2.0"
        || v.get("error").is_some()
        || v["result"]["isError"].as_bool() == Some(true)
    {
        return Err("MCP error envelope".into());
    }
    if let Some(s) = v["result"]["content"][0]["text"].as_str() {
        Ok(serde_json::from_str(s)?)
    } else {
        Err("missing MCP result.content[0].text".into())
    }
}

fn children<'a>(v: &'a Value, key: &str) -> Result<&'a [Value]> {
    match v.get(key) {
        None | Some(Value::Null) => Ok(&[]),
        Some(Value::Array(a)) => Ok(a),
        _ => Err(format!("invalid {key} array").into()),
    }
}

fn content<'a>(v: &'a Value, key: &str) -> Result<&'a str> {
    v[key]
        .as_str()
        .ok_or_else(|| format!("missing {key}").into())
}

fn trim_line(s: &str) -> String {
    s.split('\n')
        .map(str::trim_end)
        .collect::<Vec<_>>()
        .join("\n")
}

fn mcp_block(v: &Value) -> Result<String> {
    let mut lines = Vec::new();
    let head = trim_line(content(v, "본문")?);
    if !head.is_empty() {
        lines.push(head);
    }
    for p in children(v, "항")? {
        let txt = trim_line(content(p, "내용")?);
        if !txt.is_empty() {
            lines.push(txt);
        }
        for item in children(p, "호")? {
            lines.push(trim_line(content(item, "내용")?));
            for sub in children(item, "목")? {
                lines.push(trim_line(content(sub, "내용")?));
            }
        }
    }
    Ok(lines.join("\n"))
}

fn tsv(s: &str) -> String {
    s.replace('\\', "\\\\")
        .replace('\t', "\\t")
        .replace('\r', "\\r")
        .replace('\n', "\\n")
}

fn count(counts: &mut BTreeMap<String, usize>, flags: &[String]) {
    for f in flags {
        *counts.entry(f.clone()).or_default() += 1;
    }
}

fn empty_counts() -> BTreeMap<String, usize> {
    ["exact", "Q", "D", "W", "I", "N", "C", "S", "other"]
        .into_iter()
        .map(|k| (k.to_owned(), 0))
        .collect()
}

pub fn run(
    html: &Path,
    kind: &str,
    mst: &str,
    ef: &str,
    mcp_dir: &Path,
    graph: &Path,
    out: &Path,
) -> Result<()> {
    let parsed = parse_file(html, kind, mst, ef)?;
    let web: BTreeMap<_, _> = parsed
        .nodes
        .iter()
        .map(|n| (n["id"].as_str().unwrap_or("").to_owned(), n))
        .collect();
    let deep = read_jsonl(graph)?;
    let a: BTreeSet<_> = web.keys().cloned().collect();
    let b: BTreeSet<_> = deep.keys().cloned().collect();
    let common: Vec<_> = a.intersection(&b).cloned().collect();
    let (web_only_subsubitem, web_only): (Vec<_>, Vec<_>) = a
        .difference(&b)
        .cloned()
        .partition(|id| web[id]["kind"] == "subsubitem");
    let deep_only: Vec<_> = b.difference(&a).cloned().collect();
    let law = parsed.meta["id"].as_str().ok_or("missing law id")?;
    let mut mcp = BTreeMap::new();
    for entry in fs::read_dir(mcp_dir.join("articles"))? {
        let path = entry?.path();
        if path.extension().and_then(|p| p.to_str()) != Some("json") {
            continue;
        }
        let stem = path
            .file_stem()
            .and_then(|p| p.to_str())
            .ok_or("invalid article filename")?;
        let data = mcp_payload(&fs::read(&path)?)?;
        mcp.insert(format!("{law}#{stem}"), data);
    }
    let mut counts = empty_counts();
    let mut block_counts = empty_counts();
    let mut diffs = String::from("id\tclassification\tweb\tmcp\n");
    let mut block_diffs = Vec::new();
    let mut node_diffs = Vec::new();
    for id in &common {
        let wn = web[id];
        let dn = &deep[id];
        let w = content(wn, "text")?;
        // Depth article nodes have intentionally empty text; compare canonical
        // heading against MCP JSON's 본문, while all descendant text uses graph.
        let m = if wn["kind"] == "article" {
            content(
                mcp.get(id)
                    .ok_or_else(|| format!("MCP article missing: {id}"))?,
                "본문",
            )?
        } else {
            content(dn, "text")?
        };
        let mut flags = classify(w, m);
        if flags == ["other"] && wn["kind"] == "subitem" {
            let prefix = format!("{id}-");
            let mut children: Vec<_> = parsed
                .nodes
                .iter()
                .filter(|n| {
                    n["kind"] == "subsubitem"
                        && n["id"].as_str().is_some_and(|s| s.starts_with(&prefix))
                })
                .collect();
            children.sort_by_key(|n| n["source"]["p_index"].as_u64());
            if !children.is_empty() {
                let mut combined = w.to_owned();
                for child in children {
                    combined.push('\n');
                    combined.push_str(content(child, "text")?);
                }
                let merged = classify(&combined, m);
                if merged != ["other"] {
                    flags = merged.into_iter().filter(|x| x != "exact").collect();
                    flags.push("S".into());
                }
            }
        }
        count(&mut counts, &flags);
        if flags[0] != "exact" {
            diffs.push_str(&format!(
                "{}\t{}\t{}\t{}\n",
                tsv(id),
                flags.join("+"),
                tsv(w),
                tsv(m)
            ));
            node_diffs.push(json!({"id":id,"classes":flags}));
        }
    }
    for (id, wb) in &parsed.blocks {
        let Some(data) = mcp.get(id) else { continue };
        let mb = mcp_block(data)?;
        // Verify reconstruction against the saved depth hash, where present.
        let hash = sha256(mb.as_bytes());
        if let Some(expected) = deep.get(id).and_then(|v| v["block_sha256"].as_str())
            && expected != hash
        {
            return Err(format!(
                "MCP reconstructed block hash mismatch {id}: {hash} != {expected}"
            )
            .into());
        }
        let flags = classify(wb, &mb);
        count(&mut block_counts, &flags);
        if flags[0] != "exact" {
            block_diffs.push(json!({"id":id,"classes":flags,"web":wb,"mcp":mb}));
        }
    }
    let result = json!({"law_id":parsed.meta["law_id"],"mst":mst,"ef_yd":ef,
        "node_counts":counts,"block_counts":block_counts,"common_count":common.len(),
        "web_only_count":web_only.len(),"web_only_subsubitem":web_only_subsubitem.len(),"web_only_subsubitem_ids":web_only_subsubitem,"depth_only_count":deep_only.len(),
        "common_ids":common,"web_only_ids":web_only,"depth_only_ids":deep_only,
        "node_diffs":node_diffs,"block_diffs":block_diffs,
        "web_block_count":parsed.blocks.len(),"mcp_article_count":mcp.len()});
    write_json(&out.join("compare.json"), &result)?;
    atomic_write(&out.join("diffs.tsv"), diffs.as_bytes())?;
    println!(
        "{} nodes={:?} blocks={:?} web_only={} depth_only={}",
        parsed.meta["law_id"],
        counts,
        block_counts,
        web_only.len(),
        deep_only.len()
    );
    Ok(())
}
