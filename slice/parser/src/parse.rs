use crate::*;
use std::collections::{BTreeMap, BTreeSet};

fn digits(s: &str) -> usize {
    s.bytes().take_while(u8::is_ascii_digit).count()
}

// Consume an article reference, including its branch, without consuming a following paragraph.
pub(crate) fn article_prefix(s: &str) -> Option<(ArticleNo, usize)> {
    let rest = s.strip_prefix('제')?;
    let n = digits(rest);
    let tail = rest.get(n..)?.strip_prefix('조')?;
    let mut len = s.len() - tail.len();
    let mut number = rest.get(..n)?.to_owned();
    if let Some(branch) = tail.strip_prefix('의') {
        let m = digits(branch);
        if m > 0 {
            number.push('의');
            number.push_str(branch.get(..m)?);
            len += '의'.len_utf8() + m;
        }
    }
    Some((number.parse().ok()?, len))
}
fn heading(s: &str) -> Result<Option<(ArticleNo, Option<String>)>, Error> {
    let Some(body) = s.strip_prefix("##### ") else {
        return Ok(None);
    };
    let (number, end) =
        article_prefix(body).ok_or_else(|| err(format!("invalid article heading: {s}")))?;
    let rest = body[end..].trim();
    let title = if rest.is_empty() {
        None
    } else {
        let title = rest
            .strip_prefix('(')
            .and_then(|r| r.strip_suffix(')'))
            .filter(|r| !r.is_empty())
            .ok_or_else(|| err(format!("invalid article heading: {s}")))?;
        Some(title.to_owned())
    };
    Ok(Some((number, title)))
}

fn unquote(raw: &str) -> &str {
    for quote in ['\'', '"'] {
        if let Some(value) = raw.strip_prefix(quote).and_then(|v| v.strip_suffix(quote)) {
            return value;
        }
    }
    raw
}
fn header(lines: &[&str], input: &Input<'_>) -> Result<(Law, usize), Error> {
    if lines.first().copied() != Some("---") {
        return Err(err(format!("{}: missing YAML header", input.file)));
    }
    let end = lines
        .iter()
        .enumerate()
        .skip(1)
        .find(|(_, l)| **l == "---")
        .map(|(i, _)| i)
        .ok_or_else(|| err(format!("{}: unterminated YAML header", input.file)))?;
    let mut kv = BTreeMap::new();
    let keys = [
        "제목",
        "법령MST",
        "법령ID",
        "법령구분",
        "공포일자",
        "공포번호",
        "시행일자",
        "출처",
    ];
    for line in &lines[1..end] {
        if let Some((key, value)) = line.split_once(':') {
            if keys.contains(&key) {
                let value = unquote(value.trim());
                if value.is_empty() || kv.insert(key, value).is_some() {
                    return Err(err(format!("{}: empty or duplicate {key}", input.file)));
                }
            }
        }
    }
    let get = |k| {
        kv.get(k)
            .map(|v| (*v).to_owned())
            .ok_or_else(|| err(format!("{}: missing {k}", input.file)))
    };
    let law_id = get("법령ID")?;
    let effective = get("시행일자")?;
    let effective_id = effective.replace('-', "");
    if effective_id.len() != 8 || !effective_id.bytes().all(|b| b.is_ascii_digit()) {
        return Err(err(format!("{}: invalid effective date", input.file)));
    }
    let kind_name = get("법령구분")?;
    let tier_matches = match input.tier {
        Tier::Act => kind_name == "법률",
        Tier::Decree => kind_name == "대통령령",
        Tier::Rule => matches!(kind_name.as_str(), "총리령" | "부령"),
    };
    if !tier_matches {
        return Err(err(format!(
            "{}: unexpected 법령구분 {kind_name}",
            input.file
        )));
    }
    Ok((
        Law {
            id: format!("KR:{}:{law_id}:{effective_id}", input.tier),
            tier: input.tier,
            name: get("제목")?,
            law_id,
            mst: get("법령MST")?,
            kind_name,
            promulgated: get("공포일자")?,
            promulgation_no: get("공포번호")?,
            effective,
            source_url: get("출처")?,
            input_file: input.file.to_owned(),
            input_sha256: sha256(input.text.as_bytes()),
        },
        end + 1,
    ))
}

#[derive(Debug)]
struct Block {
    number: ArticleNo,
    title: Option<String>,
    start: usize,
    end: usize, // exclusive
}
fn blocks(lines: &[&str], after_header: usize) -> Result<Vec<Block>, Error> {
    let mut result: Vec<Block> = Vec::new();
    let mut seen = BTreeSet::new();
    for (i, line) in lines.iter().enumerate().skip(after_header) {
        if let Some((number, title)) = heading(line)? {
            if !seen.insert(number) {
                return Err(err(format!("duplicate article {number}, line {}", i + 1)));
            }
            if let Some(previous) = result.last_mut().filter(|b| b.end == lines.len()) {
                previous.end = i;
            }
            result.push(Block {
                number,
                title,
                start: i,
                end: lines.len(),
            });
        } else if line.starts_with('#') {
            if let Some(previous) = result.last_mut().filter(|b| b.end == lines.len()) {
                previous.end = i;
            }
        }
    }
    if result.is_empty() {
        return Err(err("no article headings"));
    }
    for block in &mut result {
        while block.end > block.start + 1 && lines[block.end - 1].trim().is_empty() {
            block.end -= 1;
        }
    }
    Ok(result)
}
pub(crate) const MOK: &str = "가나다라마바사아자차카타파하거너더러머버서어저처커터퍼허고노도로모보소오조초코토포호구누두루무부수우주추쿠투푸후";
pub(crate) fn mok_number(ch: char) -> Option<usize> {
    MOK.chars().position(|x| x == ch).map(|n| n + 1)
}
fn para_marker(s: &str) -> Option<(usize, String)> {
    let tail = s.strip_prefix("**")?;
    let (marker, _) = tail.split_once("**")?;
    let n = if let Some(n) = marker.strip_prefix('<').and_then(|s| s.strip_suffix('>')) {
        n.parse::<usize>().ok().filter(|v| *v > 0)?
    } else {
        let mut chars = marker.chars();
        let ch = chars.next()?;
        if chars.next().is_some() || !('①'..='⑳').contains(&ch) {
            return None;
        }
        (ch as usize) - ('①' as usize) + 1
    };
    Some((n, marker.to_owned()))
}
fn list_marker(s: &str) -> Result<Option<(ArticleNo, String)>, Error> {
    let n = digits(s);
    if n == 0 {
        return Ok(None);
    }
    let mut end = n;
    if let Some(branch) = s[n..].strip_prefix('의') {
        let m = digits(branch);
        if m > 0 {
            end += '의'.len_utf8() + m;
        }
    }
    let rest = &s[end..];
    if !rest.starts_with("\\. ") && !rest.starts_with(". ") && rest != "\\." && rest != "." {
        return Ok(None);
    }
    let number: ArticleNo = s[..end].parse()?;
    Ok(Some((number, format!("{}.", &s[..end]))))
}
fn clean(s: &str) -> String {
    s.trim_start_matches([' ', '\t'])
        .replace("**", "")
        .replace('\\', "")
}
pub(crate) fn is_deleted(text: &str, label: &str) -> bool {
    let text = text.strip_prefix(label).map_or(text, |body| body).trim();
    if text.contains('\n') {
        return false;
    }
    let Some(rest) = text.strip_prefix("삭제") else {
        return false;
    };
    let rest = rest.trim();
    if rest.is_empty() {
        return true;
    }
    let Some(date) = rest.strip_prefix('<').and_then(|s| s.strip_suffix('>')) else {
        return false;
    };
    let date = date.trim();
    let date = if date.contains('.') {
        date.strip_suffix('.').map_or(date, |body| body)
    } else {
        date
    };
    let parts: Vec<_> = date
        .split(if date.contains('.') { '.' } else { '-' })
        .map(str::trim)
        .collect();
    matches!(parts.as_slice(), [year, month, day]
        if year.len() == 4 && year.bytes().all(|b| b.is_ascii_digit())
        && month.parse::<u32>().is_ok_and(|m| (1..=12).contains(&m))
        && day.parse::<u32>().is_ok_and(|d| (1..=31).contains(&d))
        && month.len() <= 2 && day.len() <= 2
        && month.bytes().all(|b| b.is_ascii_digit())
        && day.bytes().all(|b| b.is_ascii_digit()))
}
pub(crate) fn node(
    id: String,
    kind: NodeKind,
    parent: Option<String>,
    label: String,
    file: &str,
    line: usize,
) -> Node {
    Node {
        id,
        kind,
        parent,
        label,
        title: None,
        text: String::new(),
        text_sha256: sha256(b""),
        chars: 0,
        deleted: false,
        source: Source {
            file: file.to_owned(),
            start: line,
            end: line,
            pointer: None,
        },
        block_sha256: None,
    }
}
fn set_text(node: &mut Node, text: String, line: usize) {
    if !node.text.is_empty() {
        let gap = line.saturating_sub(node.source.end).max(1);
        node.text.push_str(&"\n".repeat(gap));
    }
    node.text.push_str(&text);
    node.source.end = line;
    node.chars = node.text.chars().count();
    node.text_sha256 = sha256(node.text.as_bytes());
    node.deleted = is_deleted(&node.text, &node.label);
}
fn tree(law: &Law, lines: &[&str], block: &Block) -> Result<Vec<Node>, Error> {
    let aid = format!("{}#{}", law.id, block.number.id_part());
    let mut label = format!("제{}조", block.number.base);
    if let Some(branch) = block.number.branch {
        label.push_str(&format!("의{branch}"));
    }
    let mut art = node(
        aid.clone(),
        NodeKind::Article,
        Some(law.id.clone()),
        label,
        &law.input_file,
        block.start + 1,
    );
    art.title = block.title.clone();
    let end = block.end;
    art.source.end = end;
    art.block_sha256 = Some(sha256(lines[block.start..end].join("\n").as_bytes()));
    let mut result = vec![art];
    let mut para: Option<usize> = None;
    let mut item: Option<usize> = None;
    let mut current: Option<usize> = None;
    for (i, raw) in lines.iter().enumerate().take(end).skip(block.start + 1) {
        if raw.trim().is_empty() {
            continue;
        }
        let trimmed = raw.trim_start_matches([' ', '\t']);
        let indent = raw.len() - trimmed.len();
        let text = clean(raw);
        let marked_para = if indent == 0 { para_marker(raw) } else { None };
        if let Some((n, label)) = marked_para {
            let id = format!("{aid}-{n}");
            result.push(node(
                id,
                NodeKind::Paragraph,
                Some(aid.clone()),
                label,
                &law.input_file,
                i + 1,
            ));
            para = Some(result.len() - 1);
            current = para;
            item = None;
        } else {
            if para.is_none() {
                result.push(node(
                    format!("{aid}-0"),
                    NodeKind::Paragraph,
                    Some(aid.clone()),
                    "본문".into(),
                    &law.input_file,
                    i + 1,
                ));
                para = Some(result.len() - 1);
                current = para;
            }
            let pi = para.ok_or_else(|| err("missing paragraph"))?;
            if indent == 2 {
                if let Some((n, label)) = list_marker(trimmed)? {
                    let parent = result[pi].id.clone();
                    let id = format!("{parent}-{}", n.id_part());
                    result.push(node(
                        id,
                        NodeKind::Item,
                        Some(parent),
                        label,
                        &law.input_file,
                        i + 1,
                    ));
                    item = Some(result.len() - 1);
                    current = item;
                }
            } else if indent == 4 {
                if let Some(ch) = trimmed.chars().next() {
                    let tail = &trimmed[ch.len_utf8()..];
                    if let Some(n) = mok_number(ch)
                        .filter(|_| tail.starts_with("\\. ") || tail.starts_with(". "))
                    {
                        let ii = item
                            .ok_or_else(|| err(format!("line {}: subitem without item", i + 1)))?;
                        let parent = result[ii].id.clone();
                        result.push(node(
                            format!("{parent}-{n}"),
                            NodeKind::Subitem,
                            Some(parent),
                            format!("{ch}."),
                            &law.input_file,
                            i + 1,
                        ));
                        current = Some(result.len() - 1);
                    }
                }
            }
        }
        let ci = current.ok_or_else(|| err("missing current node"))?;
        set_text(&mut result[ci], text, i + 1);
    }
    if result.len() == 2 && result[1].label == "본문" && result[1].deleted {
        result[0].deleted = true;
    }
    Ok(result)
}

#[derive(Clone, Copy)]
pub enum BuildMode {
    Article(ArticleNo),
    All,
}
pub enum LawInput<'a> {
    Markdown(Input<'a>),
    Snapshot(&'a SnapshotInput),
}
pub struct LawInventory {
    pub article_files: usize,
    pub articles_read: usize,
}
pub struct BuildOutput {
    pub graph: Graph,
    pub inventory: Vec<LawInventory>,
}
pub fn build(inputs: [Input<'_>; 3], article: ArticleNo) -> Result<Graph, Error> {
    Ok(build_inputs(inputs.map(LawInput::Markdown), BuildMode::Article(article))?.graph)
}
fn selected(
    mode: BuildMode,
    number: ArticleNo,
    text: &str,
    law: &Law,
    graph: &Graph,
    catalog: &references::ArticleCatalog,
    sparse_act: bool,
) -> Result<bool, Error> {
    match mode {
        BuildMode::All => Ok(true),
        BuildMode::Article(article) if law.tier == Tier::Act => Ok(number == article),
        BuildMode::Article(article) => {
            let act = graph.laws.first().ok_or_else(|| err("missing act"))?;
            Ok(references::mentions_focus(
                text, law, act, article, catalog, sparse_act,
            ))
        }
    }
}
pub fn build_inputs(inputs: [LawInput<'_>; 3], mode: BuildMode) -> Result<BuildOutput, Error> {
    let mut graph = Graph {
        schema: "law-atlas.slice.v0".into(),
        generated_by: format!("lawslice {}", env!("CARGO_PKG_VERSION")),
        focus: String::new(),
        laws: Vec::new(),
        nodes: Vec::new(),
        edges: Vec::new(),
        unresolved_mentions: Vec::new(),
        delegation_phrase_not_found: Vec::new(),
        unparsed: Vec::new(),
        stats: Stats {
            nodes: 0,
            edges_by_kind: BTreeMap::new(),
            articles_by_law: BTreeMap::new(),
        },
    };
    let mut catalog = BTreeMap::new();
    let mut inventory = Vec::new();
    let sparse_act = matches!(&inputs[0], LawInput::Snapshot(_));
    for (input, expected_tier) in inputs
        .into_iter()
        .zip([Tier::Act, Tier::Decree, Tier::Rule])
    {
        let (law, count, info) = match input {
            LawInput::Markdown(input) => {
                if input.tier != expected_tier {
                    return Err(err("inputs must be act, decree, rule"));
                }
                let lines: Vec<_> = input.text.trim_start_matches('\u{feff}').lines().collect();
                let (law, after_header) = header(&lines, &input)?;
                let mut law_node = node(
                    law.id.clone(),
                    NodeKind::Law,
                    None,
                    law.name.clone(),
                    &law.input_file,
                    1,
                );
                law_node.source.end = after_header;
                graph.nodes.push(law_node);
                let blocks = blocks(&lines, after_header)?;
                let mut numbers: Vec<_> = blocks.iter().map(|b| b.number).collect();
                numbers.sort_unstable();
                catalog.insert(law.id.clone(), numbers);
                let total = blocks.len();
                let mut count = 0;
                for block in blocks {
                    let text = lines[block.start + 1..block.end].join("\n");
                    if selected(
                        mode,
                        block.number,
                        &text,
                        &law,
                        &graph,
                        &catalog,
                        sparse_act,
                    )? {
                        graph.nodes.extend(tree(&law, &lines, &block)?);
                        count += 1;
                    }
                }
                (
                    law,
                    count,
                    LawInventory {
                        article_files: total,
                        articles_read: total,
                    },
                )
            }
            LawInput::Snapshot(input) => {
                if input.tier != expected_tier {
                    return Err(err("inputs must be act, decree, rule"));
                }
                let parsed = snapshot::parse_snapshot(input)?;
                let law = parsed.law;
                graph.nodes.push(parsed.law_node);
                catalog.insert(
                    law.id.clone(),
                    parsed.articles.iter().map(|a| a.number).collect(),
                );
                graph.unparsed.extend(parsed.unparsed);
                let mut count = 0;
                for article in parsed.articles {
                    if selected(
                        mode,
                        article.number,
                        &article.selection_text,
                        &law,
                        &graph,
                        &catalog,
                        sparse_act,
                    )? {
                        graph.nodes.extend(article.nodes);
                        count += 1;
                    }
                }
                (
                    law,
                    count,
                    LawInventory {
                        article_files: parsed.article_files,
                        articles_read: parsed.articles_read,
                    },
                )
            }
        };
        if law.tier == Tier::Act {
            if let BuildMode::Article(article) = mode {
                if count != 1 {
                    return Err(err(format!(
                        "article {article} not found in {}",
                        law.input_file
                    )));
                }
                graph.focus = format!("{}#{}", law.id, article.id_part());
            }
        }
        graph.stats.articles_by_law.insert(law.id.clone(), count);
        graph.laws.push(law);
        inventory.push(info);
    }
    let mut ids = BTreeSet::new();
    for node in &graph.nodes {
        if !ids.insert(node.id.clone()) {
            return Err(err(format!("duplicate node id: {}", node.id)));
        }
    }
    references::add_references(&mut graph, &catalog)?;
    graph.stats.nodes = graph.nodes.len();
    for kind in [
        EdgeKind::Delegation,
        EdgeKind::Reference,
        EdgeKind::ExternalReference,
        EdgeKind::NoticeDelegation,
    ] {
        graph.stats.edges_by_kind.insert(kind.key().into(), 0);
    }
    for edge in &graph.edges {
        *graph
            .stats
            .edges_by_kind
            .entry(edge.kind.key().into())
            .or_default() += 1;
    }
    Ok(BuildOutput { graph, inventory })
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn fix04_select_lists_ranges_and_named_act() -> Result<(), Error> {
        let a = format!("{}##### 제171조\n내용\n##### 제172조\n내용\n##### 제172조의2\n내용\n##### 제173조\n내용\n", meta());
        let d = format!(
            "{}{}",
            meta()
                .replace("제목: 법률명", "제목: 시행령")
                .replace("000001", "000002")
                .replace("법령구분: 법률", "법령구분: 대통령령"),
            concat!(
                "##### 제1조\n법 제171조 및 제172조.\n",
                "##### 제2조\n법 제171조부터 제173조까지.\n",
                "##### 제3조\n「법률명」 제172조.\n",
                "##### 제4조\n법 제172조의2.\n",
                "##### 제5조\n「외부법」 제172조.\n",
                "##### 제6조\n법 제171조부터 제173조까지. 제172조의2.\n",
                "##### 제7조\n법 제171조 및 제172조의2.\n",
                "##### 제8조\n법 제172조의2부터 제173조까지.\n",
                "##### 제9조\n법 제171조 및\n제172조.\n",
            )
        );
        let r = format!(
            "{}##### 제1조\n내용",
            meta()
                .replace("제목: 법률명", "제목: 시행규칙")
                .replace("000001", "000003")
                .replace("법령구분: 법률", "법령구분: 총리령")
        );
        let g = build(
            [
                Input {
                    tier: Tier::Act,
                    file: "law.md",
                    text: &a,
                },
                Input {
                    tier: Tier::Decree,
                    file: "decree.md",
                    text: &d,
                },
                Input {
                    tier: Tier::Rule,
                    file: "rule.md",
                    text: &r,
                },
            ],
            "172".parse()?,
        )?;
        let selected: Vec<_> = g
            .nodes
            .iter()
            .filter(|n| n.kind == NodeKind::Article && n.id.starts_with("KR:decree:"))
            .map(|n| n.label.as_str())
            .collect();
        assert_eq!(selected, ["제1조", "제2조", "제3조", "제6조", "제9조"]);
        Ok(())
    }
    #[test]
    fn fix05_deleted_article_is_marked() -> Result<(), Error> {
        let m = meta();
        let (law, _) = header(
            &m.lines().collect::<Vec<_>>(),
            &Input {
                tier: Tier::Act,
                file: "law.md",
                text: &m,
            },
        )?;
        let lines = ["##### 제172조", "", "삭제 <2020.1.1>", "", "##### 제173조"];
        let bs = blocks(&lines, 0)?;
        let ns = tree(&law, &lines, &bs[0])?;
        assert!(ns[0].deleted);
        assert!(ns[1].deleted);
        Ok(())
    }
    #[test]
    fn fix06_deleted_requires_complete_marker() {
        assert!(is_deleted("① 삭제", "①"));
        assert!(is_deleted("1. 삭제 <2020.1.1>", "1."));
        for text in [
            "① 삭제된 정보는 보존한다.",
            "① 삭제 <개정 2020.1.1>",
            "① 삭제 <2020.1.1> 추가 문장",
            "① 삭제 <2020.1.1>\n추가 본문",
            "① 삭제 <날짜 아님>",
        ] {
            assert!(!is_deleted(text, "①"), "{text}");
        }
    }
    #[test]
    fn fix09_block_ends_before_section_heading() -> Result<(), Error> {
        let m = meta();
        let (law, _) = header(
            &m.lines().collect::<Vec<_>>(),
            &Input {
                tier: Tier::Act,
                file: "law.md",
                text: &m,
            },
        )?;
        let lines = [
            "##### 제172조",
            "",
            "본문",
            "  ",
            "### 제2장 제목",
            "",
            "#### 제1절 제목",
            "##### 제173조",
            "본문",
        ];
        let bs = blocks(&lines, 0)?;
        assert_eq!(bs[0].end, 3);
        let ns = tree(&law, &lines, &bs[0])?;
        assert_eq!(ns[0].source.end, 3);
        assert_eq!(
            ns[0].block_sha256.as_deref(),
            Some(sha256(lines[..3].join("\n").as_bytes()).as_str())
        );
        Ok(())
    }
    fn meta() -> String {
        "---\n제목: 법률명\n법령MST: 123\n법령ID: '000001'\n법령구분: 법률\n공포일자: 2026-01-01\n공포번호: \"123\"\n시행일자: 2026-01-02\n출처: https://example.invalid\n---\n".to_owned()
    }
    #[test]
    fn headers_and_numbers() -> Result<(), Error> {
        let m = meta();
        let input = Input {
            tier: Tier::Act,
            file: "law.md",
            text: &m,
        };
        let (law, _) = header(&m.lines().collect::<Vec<_>>(), &input)?;
        assert_eq!(law.id, "KR:act:000001:20260102");
        assert_eq!(law.promulgation_no, "123");
        assert_eq!(
            heading("##### 제172조 (제목)")?
                .map(|x| x.0.id_part())
                .as_deref(),
            Some("172")
        );
        assert_eq!(
            heading("##### 제172조의2")?
                .map(|x| x.0.id_part())
                .as_deref(),
            Some("172_2")
        );
        assert_eq!(heading("##### 제1조")?.and_then(|x| x.1), None);
        assert!(heading("##### 제172조 (broken").is_err());
        assert!(header(&[], &input).is_err());
        assert!(header(&["not YAML"], &input).is_err());
        let focus = "172".parse()?;
        assert!(article_prefix("제172조제1항").is_some_and(|(n, _)| n == focus));
        assert!(!article_prefix("제172조의2").is_some_and(|(n, _)| n == focus));
        Ok(())
    }
    #[test]
    fn tree_and_deleted() -> Result<(), Error> {
        let m = meta();
        let input = Input {
            tier: Tier::Act,
            file: "law.md",
            text: &m,
        };
        let (law, _) = header(&m.lines().collect::<Vec<_>>(), &input)?;
        let lines = [
            "##### 제172조 (제목)",
            "",
            "**①** 본문",
            "  1\\. 호",
            "    가\\. 목",
            "  1의2\\. 삭제",
            "**②** 삭제",
            "",
            "##### 제173조",
        ];
        let bs = blocks(&lines, 0)?;
        let b = bs.first().ok_or_else(|| err("missing test article"))?;
        let ns = tree(&law, &lines, b)?;
        assert_eq!(ns.len(), 6);
        assert_eq!(ns[3].id, "KR:act:000001:20260102#172-1-1-1");
        assert_eq!(ns[3].text, "가. 목");
        assert_eq!(ns[4].id, "KR:act:000001:20260102#172-1-1_2");
        assert!(ns[4].deleted && ns[5].deleted);
        assert_eq!(
            ns[0].block_sha256.as_deref(),
            Some(sha256(lines[..7].join("\n").as_bytes()).as_str())
        );
        Ok(())
    }
}
