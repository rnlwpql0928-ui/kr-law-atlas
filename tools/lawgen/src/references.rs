//! Citation grammar adapted from fixtures/ref/lawslice_src/references.rs:
//! explicit/relative locations, connector and suffix boundaries, inventory ranges.
//! Keep byte spans in the unmodified web text; resolve names in graph.rs.
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct Target {
    pub law: Option<String>,
    pub key: Option<String>,
    pub path: Option<String>,
}
#[derive(Clone, Debug)]
pub struct Citation {
    pub target: Target,
    pub range_end: Option<Target>,
    pub kind: String,
    pub evidence: String,
    pub span: [usize; 2],
    pub reason: Option<String>,
    /// The law was carried over a modifier from an earlier citation in the
    /// same list (`「X」 제8조에 따른 … 및 제36조`), not stated at the number.
    pub inherited: bool,
}
/// Citation state carried between the nodes of one article.
#[derive(Clone, Debug, Default)]
pub struct Scope {
    /// The last unquoted citation, for `같은 조`, `전항` and plain lists.
    pub previous: Option<Target>,
    /// The last law named outright (「X」, a bare name, an alias), for `같은 법`.
    pub named: Option<String>,
    /// The last act (ending in `법`/`법률`) named outright, for `같은 법`/`동법`.
    pub named_act: Option<String>,
}
fn ws(s: &str) -> usize {
    s.len() - s.trim_start().len()
}
fn number(s: &str) -> Option<(&str, usize)> {
    let n = s.bytes().take_while(u8::is_ascii_digit).count();
    let num = s.get(..n)?;
    (num.parse::<u32>().ok()? > 0).then_some((num, n))
}
fn numbered(s: &str, unit: char) -> Option<(String, usize)> {
    let rest = s.strip_prefix('제')?;
    let (n, len) = number(rest)?;
    let tail = rest[len..].strip_prefix(unit)?;
    let mut end = s.len() - tail.len();
    let mut key = n.parse::<u32>().ok()?.to_string();
    if unit != '항'
        && let Some(b) = tail.strip_prefix('의')
        && let Some((n, len)) = number(b)
    {
        key.push('_');
        key.push_str(&n.parse::<u32>().ok()?.to_string());
        end += '의'.len_utf8() + len;
    }
    Some((key, end))
}
fn mok(s: &str) -> Option<(String, usize)> {
    let (end, _) = s.char_indices().take(4).find(|(_, c)| *c == '목')?;
    let mark = &s[..end];
    if mark.is_empty() {
        return None;
    }
    let mut len = end + '목'.len_utf8();
    if let Some((_, dlen)) = number(&s[len..])
        && s[len + dlen..].starts_with(')')
    {
        len += dlen + 1;
    }
    if !relative_boundary(&s[len..]) {
        return None;
    }
    Some((crate::parse::korean_no(mark)?.to_string(), len))
}
impl Target {
    fn at(&self, level: usize) -> Self {
        let mut t = self.clone();
        if level == 0 {
            t.key = None;
            t.path = None;
        } else if let Some(path) = &self.path {
            t.path = Some(
                path.split('/')
                    .filter(|x| !x.is_empty())
                    .take(level - 1)
                    .collect::<Vec<_>>()
                    .join("/"),
            );
        }
        t
    }
    fn level(&self) -> usize {
        if self.key.is_none() {
            0
        } else {
            1 + self
                .path
                .as_deref()
                .unwrap_or("")
                .split('/')
                .filter(|p| !p.is_empty())
                .count()
        }
    }
    fn child(&mut self, level: usize, value: &str) -> Option<()> {
        self.key.as_ref()?;
        let mut path = self
            .path
            .as_deref()
            .unwrap_or("")
            .split('/')
            .filter(|p| !p.is_empty())
            .take(level - 2)
            .collect::<Vec<_>>();
        if level == 3 && path.is_empty() {
            path.push("0");
        }
        if level == 4 && path.len() != 2 {
            return None;
        }
        path.push(value);
        self.path = Some(path.join("/"));
        Some(())
    }
}
fn has_inner_ref(s: &str) -> bool {
    let bytes = s.as_bytes();
    for (i, c) in s.char_indices() {
        if c == '제' && bytes.get(i + c.len_utf8()).is_some_and(u8::is_ascii_digit) {
            return true;
        }
    }
    ["같은 ", "이 조", "이 항", "전항", "전조", "각 호", "각 목"]
        .iter()
        .any(|k| s.contains(k))
}
fn explicit(s: &str, base: &Target) -> Option<(Target, usize)> {
    let (mut loc, mut end) = if let Some((a, mut n)) = numbered(s, '조') {
        if a.contains('_')
            && let Some(after_jo) = s[n..].strip_prefix('조')
            && (numbered(after_jo, '항').is_some() || numbered(after_jo, '호').is_some())
        {
            n += '조'.len_utf8();
        } else if let Some(inner) = s[n..].strip_prefix('(')
            && let Some(close) = inner.find(')')
            && !inner[..close].contains('(')
            && !has_inner_ref(&inner[..close])
        {
            let after_paren = n + 1 + close + 1;
            let next_start = after_paren + ws(&s[after_paren..]);
            if numbered(&s[next_start..], '항').is_some()
                || numbered(&s[next_start..], '호').is_some()
            {
                n = after_paren;
            }
        }
        (
            Target {
                law: base.law.clone(),
                key: Some(a),
                path: Some(String::new()),
            },
            n,
        )
    } else if let Some((a, n)) = numbered(s, '항') {
        let mut t = base.at(1);
        t.child(2, &a)?;
        (t, n)
    } else if let Some((a, mut n)) = numbered(s, '호') {
        if let Some(inner) = s[n..].strip_prefix('(')
            && let Some(close) = inner.find(')')
            && !inner[..close].contains('(')
        {
            let after_p = n + 1 + close + 1;
            let ns = after_p + ws(&s[after_p..]);
            if mok(&s[ns..]).is_some() {
                n = after_p;
            }
        }
        let mut t = base.at(2);
        t.child(3, &a)?;
        (t, n)
    } else if let Some((a, n)) = mok(s) {
        let mut t = base.at(3);
        t.child(4, &a)?;
        (t, n)
    } else {
        return None;
    };
    for (level, unit) in [(2, '항'), (3, '호'), (4, '목')] {
        if loc.level() >= level {
            continue;
        }
        let start = end + ws(&s[end..]);
        let next = if unit == '목' {
            mok(&s[start..])
        } else {
            numbered(&s[start..], unit)
        };
        if let Some((value, n)) = next {
            loc.child(level, &value)?;
            end = start + n;
            if unit == '호'
                && let Some(inner) = s[end..].strip_prefix('(')
                && let Some(close) = inner.find(')')
                && !inner[..close].contains('(')
            {
                let after_p = end + 1 + close + 1;
                let ns = after_p + ws(&s[after_p..]);
                if mok(&s[ns..]).is_some() {
                    end = after_p;
                }
            }
        }
    }
    Some((loc, end))
}
fn boundary(s: &str) -> bool {
    s.chars()
        .next()
        .is_none_or(|c| !c.is_alphanumeric() || c == 'ㆍ')
}
fn suffix(s: &str) -> usize {
    let mut end = 0;
    loop {
        let start = end + ws(&s[end..]);
        if let Some(m) = [
            "각 호 외의 부분",
            "각 호",
            "각 목",
            "각 항",
            "전단",
            "후단",
            "본문",
            "단서",
        ]
        .iter()
        .find(|m| s[start..].starts_with(**m))
        {
            end = start + m.len();
        } else {
            return end;
        }
    }
}
fn relative_boundary(s: &str) -> bool {
    boundary(s)
        || s.starts_with('제')
        || s.starts_with("까지")
        || suffix(s) != 0
        || [
            "에",
            "에서",
            "에서의",
            "에서는",
            "에게",
            "에도",
            "에만",
            "의",
            "을",
            "를",
            "은",
            "는",
            "이",
            "가",
            "과",
            "와",
            "도",
            "만",
            "로",
            "으로",
            "으로부터",
            "부터",
            "까지",
            "까지는",
            "보다",
            "이나",
            "나",
            "와는",
        ]
        .iter()
        .any(|x| s.strip_prefix(x).is_some_and(boundary))
}
fn looks_law(name: &str) -> bool {
    [
        "법", "법률", "령", "규칙", "규정", "고시", "조례", "지침", "헌법", "조약", "협약", "협정",
        "기준", "준칙", "요령", "공고",
    ]
    .iter()
    .any(|x| name.ends_with(x))
}
/// Space- and middle-dot-insensitive spelling of a law name.
pub fn normalize_name(name: &str) -> String {
    let mut stripped = String::with_capacity(name.len());
    let mut rest = name;
    while let Some(open) = rest.find('(') {
        stripped.push_str(&rest[..open]);
        if let Some(close) = rest[open + 1..].find(')') {
            let inner = &rest[open + 1..open + 1 + close];
            let has_hanja = inner.chars().any(|c| {
                ('\u{4E00}'..='\u{9FFF}').contains(&c) || ('\u{F900}'..='\u{FAFF}').contains(&c)
            });
            if !has_hanja {
                stripped.push('(');
                stripped.push_str(inner);
                stripped.push(')');
            }
            rest = &rest[open + 1 + close + 1..];
        } else {
            stripped.push_str(&rest[open..]);
            rest = "";
        }
    }
    stripped.push_str(rest);
    stripped
        .chars()
        .filter(|c| !c.is_whitespace())
        .map(|c| {
            if matches!(c, '·' | '・' | '‧') {
                'ㆍ'
            } else {
                c
            }
        })
        .collect()
}
pub fn base_name(name: &str) -> &str {
    name.strip_suffix(" 시행령")
        .or_else(|| name.strip_suffix(" 시행규칙"))
        .unwrap_or(name)
}
// Names that stand for a real law (not annex labels or delegation markers).
fn external(law: &str) -> bool {
    !matches!(
        law,
        "별표" | "별지" | "별책" | "별첨" | "대통령령" | "시행규칙"
    )
}
fn name_char(c: char) -> bool {
    ('가'..='힣').contains(&c) || c.is_ascii_alphanumeric() || matches!(c, 'ㆍ' | '·')
}
/// A word written in front of `제N조` that names a law without 「」: old
/// statutes write `상법 제546조`. Ordinary nouns ending in 법/령 are excluded.
pub fn law_word(word: &str) -> bool {
    const NOT: [&str; 50] = [
        "법",
        "영",
        "규칙",
        "법령",
        "법률",
        "법규",
        "방법",
        "용법",
        "불법",
        "위법",
        "적법",
        "편법",
        "입법",
        "사법",
        "문법",
        "요법",
        "기법",
        "공법",
        "수법",
        "화법",
        "세법",
        "구법",
        "신법",
        "본법",
        "동법",
        "명령",
        "훈령",
        "발령",
        "시행령",
        "시행규칙",
        "대통령령",
        "총리령",
        "준칙",
        "규정",
        "지침",
        "요령",
        "세칙",
        "강령",
        "관련규정",
        "해당규정",
        "세부규정",
        "개정규정",
        "종전규정",
        "관계규정",
        "시행규정",
        "예외규정",
        "특례규정",
        "벌칙규정",
        "경과규정",
        "적용규정",
    ];
    word.chars().count() >= 2
        && word.chars().all(name_char)
        && !NOT.contains(&word)
        && !word.ends_with("부령")
        && [
            "법",
            "법률",
            "령",
            "규칙",
            "준칙",
            "규정",
            "지침",
            "요령",
            "세칙",
            "강령",
            "의정서",
            "협약",
            "조약",
            "협정",
            "헌장",
        ]
        .iter()
        .any(|x| word.ends_with(x))
}
/// The law name written right before a bare `제N조`, with its start offset.
/// A `(이하 “법”이라 한다)` definition between the name and the number is skipped.
fn bare_name(before: &str, known: &dyn Fn(&str) -> bool) -> Option<(String, usize)> {
    let mut end = before.trim_end().len();
    if before[..end].ends_with(')') {
        let open = before[..end].rfind('(')?;
        let inner = before[open + 1..].trim_start();
        if !inner.starts_with("이하") && !inner.starts_with("以下") {
            return None;
        }
        end = before[..open].trim_end().len();
    }
    let mut starts = Vec::new();
    let mut i = end;
    while starts.len() < 32 {
        let start = before[..i]
            .char_indices()
            .rev()
            .take_while(|(_, c)| name_char(*c))
            .last()
            .map(|(j, _)| j)?;
        starts.push(start);
        match before[..start].strip_suffix(' ') {
            Some(rest) if rest.chars().next_back().is_some_and(name_char) => i = rest.len(),
            _ => break,
        }
    }
    let first = *starts.first()?;
    let word = &before[first..end];
    // Check known multi-word names and explicit law aliases first.
    for &start in starts.iter().rev() {
        let name = &before[start..end];
        if !matches!(name, "법" | "영" | "규칙" | "이 법" | "이 영" | "이 규칙") && known(name)
        {
            return Some((name.to_owned(), start));
        }
    }
    if !law_word(word) && !matches!(word, "시행령" | "시행규칙") {
        return None;
    }
    if law_word(word) {
        return Some((word.to_owned(), first));
    }
    // `X법 시행령 제3조` with an unlisted X: keep the pair as one unknown name.
    let second = *starts.get(1)?;
    law_word(&before[second..first - 1]).then(|| (before[second..end].to_owned(), second))
}
/// Whether byte `pos` of `s` lies inside a closed “…” or "…" pair. Quoted
/// words in 준용 바꿔 읽기 are another law's text, not references of this one.
fn in_quote(s: &str, pos: usize) -> bool {
    let (before, after) = s.split_at(pos);
    let curly = before
        .rfind('“')
        .is_some_and(|a| before.rfind('”').is_none_or(|b| a > b))
        && after.contains('”');
    let straight = before.matches('"').count() % 2 == 1 && after.contains('"');
    curly || straight
}
/// A short modifier that still ends in a list connector:
/// `제8조의2에 따른 감염병전문병원 및 제36조`, `제2편제32장 … 중 제297조`.
fn modifier_gap(gap: &str) -> bool {
    let g = gap.trim();
    let last = g.rsplit(' ').next().unwrap_or("");
    g.chars().count() <= 40
        && !g.contains(['.', ';', '\n', ':', '“', '”', '"', '「', '」'])
        && ![
            "이 법",
            "이 영",
            "이 규칙",
            "이 조례",
            "령으로",
            "으로 정하",
        ]
        .iter()
        .any(|x| g.contains(x))
        && (matches!(last, "및" | "또는" | "중" | "그리고")
            || last.ends_with("죄중")
            || last.ends_with("편중")
            || last.ends_with("장중")
            || g.ends_with([',', 'ㆍ', '·'])
            || (last.ends_with(['와', '과', '나'])
                && last.chars().count() >= 2
                && !matches!(
                    last,
                    "결과" | "효과" | "성과" | "초과" | "경과" | "통과" | "부과" | "이나" | "하나"
                )))
}
fn junyong_list_gap(gap: &str) -> bool {
    if gap.contains("준용") && gap.trim_end().ends_with("이 경우") {
        return true;
    }
    let tail = gap.split_once("이 경우").map_or(gap, |(_, r)| r);
    let g = tail.trim();
    !g.contains(['.', ';', '\n', '「', '」'])
        && g.contains(['”', '"'])
        && [
            "으로,",
            "로,",
            "으로 하고,",
            "로 하고,",
            "으로 하며,",
            "로 하며,",
            "으로 보고,",
            "로 보고,",
            "으로 보며,",
            "로 보며,",
            "으로 본다,",
            "로 본다,",
        ]
        .iter()
        .any(|x| g.ends_with(x))
}
fn clause_bare_law(before: &str, known: &dyn Fn(&str) -> bool) -> Option<String> {
    let b = before.trim_end();
    if !b.ends_with('중') {
        return None;
    }
    let clause = b
        .rsplit(['.', ',', ';', '(', ')', '「', '」', '\n'])
        .next()
        .unwrap_or("");
    for raw in clause.split_whitespace().rev() {
        let mut w = raw;
        for p in ["에서", "에", "의", "을", "를", "은", "는", "이", "가"] {
            if let Some(s) = w.strip_suffix(p) {
                w = s;
                break;
            }
        }
        if law_word(w) && known(w) {
            return Some(w.to_owned());
        }
    }
    None
}
fn annex(s: &str) -> Option<(Target, usize, Option<String>)> {
    for label in [
        "같은 별표",
        "동별표",
        "같은 표",
        "동표",
        "이 표",
        "별표",
        "별지",
        "별책",
        "별첨",
    ] {
        if let Some(tail) = s.strip_prefix(label) {
            let start = label.len() + ws(tail);
            let rest = &s[start..];
            let mut t = Target {
                law: Some("별표".into()),
                key: Some("1".into()),
                path: Some(String::new()),
            };
            let mut end = start;
            if let Some((key, n)) = numbered(rest, '호') {
                t.path = Some(format!("0/{key}"));
                end += n;
            } else if let Some((key, n)) = number(rest) {
                t.key = Some(key.into());
                end += n;
                if let Some(tail) = s[end..].strip_prefix('의')
                    && let Some((branch, n)) = number(tail)
                {
                    t.key = Some(format!("{key}_{branch}"));
                    end += '의'.len_utf8() + n;
                }
            } else if !relative_boundary(tail) && !rest.starts_with("서식") {
                continue;
            }
            for note_kw in ["의 비고", " 비고", "의"] {
                if let Some(after_kw) = s[end..].strip_prefix(note_kw)
                    && (after_kw.trim_start().starts_with('제')
                        || mok(after_kw.trim_start()).is_some())
                {
                    end += note_kw.len();
                    break;
                }
            }
            let loc_start = end + ws(&s[end..]);
            if let Some((loc, n)) = explicit(&s[loc_start..], &t) {
                t = loc;
                end = loc_start + n;
            }
            for note_kw in ["의 비고", " 비고"] {
                if let Some(after_kw) = s[end..].strip_prefix(note_kw) {
                    let after_trim = after_kw.trim_start();
                    if after_trim.starts_with('제') || mok(after_trim).is_some() {
                        end += note_kw.len();
                        let sub_start = end + ws(&s[end..]);
                        let note_base = Target {
                            law: Some("별표".into()),
                            key: t.key.clone().or_else(|| Some("1".into())),
                            path: Some(String::new()),
                        };
                        if let Some((loc, n)) = explicit(&s[sub_start..], &note_base) {
                            t = loc;
                            end = sub_start + n;
                        }
                        break;
                    }
                }
            }
            let form_start = end + ws(&s[end..]);
            if s[form_start..].starts_with("서식") {
                end = form_start + "서식".len();
            }
            return Some((t, end, Some("outside_corpus".into())));
        }
    }
    if let Some((_, n)) = numbered(s, '호')
        && s[n..].trim_start().starts_with("서식")
    {
        return Some((
            Target {
                law: Some("별지".into()),
                ..Default::default()
            },
            n + ws(&s[n..]) + "서식".len(),
            Some("outside_corpus".into()),
        ));
    }
    None
}
fn chapter(s: &str, base: &Target) -> Option<(Target, usize, Option<String>)> {
    for unit in ['편', '장', '절', '관'] {
        if let Some((_, n)) = numbered(s, unit) {
            return Some((base.at(0), n, Some("outside_corpus".into())));
        }
    }
    None
}
fn decimal_article(s: &str, base: &Target) -> Option<(Target, usize, Option<String>)> {
    let rest = s.strip_prefix('제')?;
    let (_, n1) = number(rest)?;
    let mut off = '제'.len_utf8() + n1;
    let mut dots = 0usize;
    while let Some(after_dot) = s[off..].strip_prefix('.') {
        let (_, nd) = number(after_dot)?;
        off += 1 + nd;
        dots += 1;
    }
    if dots == 0 {
        return None;
    }
    let after_jo = s[off..].strip_prefix('조')?;
    let mut end = s.len() - after_jo.len();
    let dummy = Target {
        law: base.law.clone().or_else(|| Some("조약".into())),
        key: Some("1".into()),
        path: Some(String::new()),
    };
    let sub_start = end + ws(&s[end..]);
    if let Some((_, n)) = explicit(&s[sub_start..], &dummy) {
        end = sub_start + n;
    }
    Some((base.at(0), end, Some("outside_corpus".into())))
}
/// What a citation may lean on: the previous citation, the last law named
/// outright, and the names (law list and aliases) the caller knows.
#[derive(Clone, Copy)]
struct Context<'a> {
    prev: Option<&'a Target>,
    named: Option<&'a str>,
    named_act: Option<&'a str>,
    named_art: Option<&'a Target>,
    known: &'a dyn Fn(&str) -> bool,
}
// `같은 법 시행령`, `동법 시행규칙`: a subordinate law of the last named law.
fn sub_law(s: &str, cx: Context) -> Option<(Target, usize, Option<String>)> {
    for (prefix, sub) in [
        ("같은 법 시행령", "시행령"),
        ("같은 법 시행규칙", "시행규칙"),
        ("동법 시행령", "시행령"),
        ("동법 시행규칙", "시행규칙"),
        ("동법시행령", "시행령"),
        ("동법시행규칙", "시행규칙"),
    ] {
        let Some(tail) = s.strip_prefix(prefix) else {
            continue;
        };
        if !relative_boundary(tail) {
            continue;
        }
        let (law, reason) = match (cx.named, cx.prev) {
            (Some("법" | "영"), _) if sub == "시행령" => ("영".to_owned(), None),
            (Some(name), _) if name != "법" && name != "영" => {
                (format!("{} {sub}", base_name(name)), None)
            }
            // The subordinate law of this law's own act, resolved through the hierarchy.
            (_, Some(p)) if p.law.is_none() => (
                if sub == "시행령" {
                    "대통령령"
                } else {
                    "시행규칙"
                }
                .to_owned(),
                None,
            ),
            _ => (sub.to_owned(), Some("ambiguous".to_owned())),
        };
        let t = Target {
            law: Some(law),
            ..Default::default()
        };
        let start = prefix.len() + ws(tail);
        // Swallow the article number even when the law is unknown.
        return Some(match explicit(&s[start..], &t) {
            Some((v, n)) => (v, start + n, reason),
            None => (t, prefix.len(), reason),
        });
    }
    None
}
fn parse_ref(
    s: &str,
    current: &Target,
    base: &Target,
    cx: Context,
) -> Option<(Target, usize, Option<String>)> {
    let prev = cx.prev;
    if let Some(r) = annex(s) {
        return Some(r);
    }
    for prefix in ["구 ", "종전의 "] {
        if let Some(tail) = s.strip_prefix(prefix) {
            let (t, n, _) = parse_ref(tail, current, base, cx)?;
            return Some((t, prefix.len() + n, Some("old_version".into())));
        }
    }
    if let Some((tail, min_num)) = s
        .strip_prefix("법률 제")
        .map(|t| (t, 1u32))
        .or_else(|| s.strip_prefix("법 제").map(|t| (t, 1000u32)))
        && let Some((num_s, n)) = number(tail)
        && num_s.parse::<u32>().is_ok_and(|v| v >= min_num)
        && let Some(rest) = tail[n..].strip_prefix('호')
    {
        let offset = s.len() - rest.len() + ws(rest);
        let rest = &s[offset..];
        if let Some((t, n, _)) = rest
            .starts_with('「')
            .then(|| parse_ref(rest, current, base, cx))
            .flatten()
        {
            return Some((t, offset + n, Some("old_version".into())));
        }
        for (i, _) in rest.char_indices().filter(|(_, c)| *c == '제') {
            let name = rest[..i].trim();
            if looks_law(name) {
                let base = Target {
                    law: Some(name.into()),
                    ..Default::default()
                };
                if let Some((t, n)) = explicit(&rest[i..], &base) {
                    return Some((t, offset + i + n, Some("old_version".into())));
                }
            }
        }
        return Some((
            Target::default(),
            s.len() - rest.len(),
            Some("old_version".into()),
        ));
    }
    if let Some(r) = s.strip_prefix('「') {
        let (name, tail) = r.split_once('」')?;
        let end = s.len() - tail.len();
        let mut start = end + ws(tail);
        let mut reason = None;
        let mut name = name.to_owned();
        // `「X」 시행령 제3조` names X's decree.
        for sub in ["시행령", "시행규칙"] {
            if let Some(rest) = s[start..].strip_prefix(sub)
                && rest.trim_start().starts_with('제')
            {
                name = format!("{name} {sub}");
                start = s.len() - rest.len() + ws(rest);
                break;
            }
        }
        let t = Target {
            law: Some(name.clone()),
            ..Default::default()
        };
        if let Some((qualifier, rest)) =
            s[start..].strip_prefix('(').and_then(|x| x.split_once(')'))
            && (qualifier.contains("개정되기 전") || qualifier.contains("폐지되기 전"))
        {
            reason = Some("old_version".into());
            start = s.len() - rest.len() + ws(rest);
        }
        // `「X」(이하 “법”이라 한다) 제9조`: the definition does not end the citation.
        if let Some((qualifier, rest)) =
            s[start..].strip_prefix('(').and_then(|x| x.split_once(')'))
            && qualifier.trim_start().starts_with("이하")
            && !qualifier.contains('(')
            && rest.trim_start().starts_with('제')
            && explicit(rest.trim_start(), &t).is_some()
        {
            start = s.len() - rest.len() + ws(rest);
        }
        if let Some(rest) = s[start..].strip_prefix("부칙") {
            reason = Some("outside_corpus".into());
            start = s.len() - rest.len() + ws(rest);
        }
        if let Some((v, n, r)) =
            chapter(&s[start..], &t).or_else(|| decimal_article(&s[start..], &t))
        {
            return Some((v, start + n, reason.or(r)));
        }
        let parsed = explicit(&s[start..], &t);
        if parsed.is_none() && !looks_law(&name) {
            return None;
        }
        return Some(match parsed {
            Some((v, n)) => (v, start + n, reason),
            None => (t, end, reason),
        });
    }
    if let Some(r) = sub_law(s, cx) {
        return Some(r);
    }
    for prefix in ["법", "영", "규칙"] {
        // `규칙` is an abbreviation only where the law defines it.
        if prefix == "규칙" && !(cx.known)("규칙") {
            continue;
        }
        if let Some(tail) = s.strip_prefix(prefix) {
            let mut offset = prefix.len() + ws(tail);
            let mut reason = None;
            if let Some((qualifier, rest)) = s[offset..]
                .strip_prefix('(')
                .and_then(|x| x.split_once(')'))
                && (qualifier.contains("개정되기 전") || qualifier.contains("폐지되기 전"))
            {
                reason = Some("old_version".into());
                offset = s.len() - rest.len() + ws(rest);
            }
            let t = Target {
                law: Some(prefix.into()),
                ..Default::default()
            };
            if let Some((t, n)) = explicit(&s[offset..], &t) {
                return Some((t, offset + n, reason));
            }
            // Repair missing `제` typo right after `법`/`영`/`규칙` (e.g. `법 68조제6항`).
            let d = s[offset..].bytes().take_while(u8::is_ascii_digit).count();
            if d > 0 && s[offset + d..].starts_with('조') {
                let synthetic = format!("제{}", &s[offset..]);
                if let Some((t, n)) = explicit(&synthetic, &t) {
                    return Some((t, offset + n - '제'.len_utf8(), reason));
                }
            }
            // Swallow real-statute typo `법 제112호제10항...` (where `호` was printed for `조`) as ambiguous.
            if let Some((art_num, hn)) = numbered(&s[offset..], '호')
                && numbered(&s[offset + hn..], '항').is_some()
            {
                let mut end_typo = offset + hn;
                let mut typo_t = Target {
                    law: Some(prefix.into()),
                    key: Some(art_num),
                    path: Some(String::new()),
                };
                if let Some((loc, n2)) = explicit(&s[end_typo..], &typo_t) {
                    typo_t = loc;
                    end_typo += n2;
                }
                return Some((typo_t, end_typo, Some("ambiguous".into())));
            }
            if let Some((t, n, r)) = chapter(&s[offset..], &t) {
                return Some((t, offset + n, reason.or(r)));
            }
        }
    }
    for (prefix, level, prior) in [
        ("같은 법", 0, true),
        ("같은 영", 0, true),
        ("같은 규칙", 0, true),
        ("같은 규정", 0, true),
        ("같은 조례", 0, true),
        ("같은 조", 1, true),
        ("같은 항", 2, true),
        ("같은 호", 3, true),
        ("동법", 0, true),
        ("동 법", 0, true),
        ("동영", 0, true),
        ("동 영", 0, true),
        ("동규칙", 0, true),
        ("동 규칙", 0, true),
        ("동규정", 0, true),
        ("동 규정", 0, true),
        ("동조", 1, true),
        ("동 조", 1, true),
        ("동항", 2, true),
        ("동 항", 2, true),
        ("동호", 3, true),
        ("동 호", 3, true),
        ("이 법", 0, false),
        ("이 영", 0, false),
        ("이 규칙", 0, false),
        ("이 규정", 0, false),
        ("이 조례", 0, false),
        ("이 조", 1, false),
        ("이 항", 2, false),
        ("이 호", 3, false),
        ("전항", 2, false),
        ("전조", 1, false),
    ] {
        if let Some(tail) = s.strip_prefix(prefix) {
            if !relative_boundary(tail) {
                continue;
            }
            let start = prefix.len() + ws(tail);
            // `같은 법` binds to the last law named outright, never to a
            // self-citation that happens to sit in between. When `같은 법`/`동법`
            // follows a non-act (e.g. 규정/규칙), prefer the last named act.
            let picked_named = if matches!(prefix, "같은 법" | "동법") {
                match cx.named {
                    Some(l) if l.ends_with("법") || l.ends_with("법률") => Some(l),
                    _ => cx.named_act.or(cx.named),
                }
            } else {
                cx.named
            };
            let named = (prior && level == 0)
                .then_some(picked_named)
                .flatten()
                .map(|law| Target {
                    law: Some(law.to_owned()),
                    ..Default::default()
                });
            let ctx = if named.is_some() {
                named.as_ref()
            } else if prior && level == 1 {
                cx.named_art.or(prev)
            } else if prior {
                prev.filter(|c| c.level() >= level).or(cx.named_art)
            } else {
                Some(current)
            };
            if let Some(ctx) = ctx.filter(|c| c.level() >= level) {
                let mut t = ctx.at(level);
                if prefix == "전조" {
                    let n = t
                        .key
                        .as_deref()
                        .and_then(|s| s.parse::<u32>().ok())
                        .filter(|n| *n > 1);
                    if let Some(n) = n {
                        t.key = Some((n - 1).to_string());
                    } else {
                        return Some((t, prefix.len(), Some("ambiguous".into())));
                    }
                } else if prefix == "전항" {
                    let n = t
                        .path
                        .as_deref()
                        .and_then(|x| x.parse::<u32>().ok())
                        .filter(|n| *n > 1);
                    if let Some(n) = n {
                        t.path = Some((n - 1).to_string());
                    } else {
                        return Some((t, prefix.len(), Some("ambiguous".into())));
                    }
                }
                return Some(match explicit(&s[start..], &t) {
                    Some((v, n)) => (v, start + n, None),
                    None => (t, prefix.len(), None),
                });
            }
            let dummy = Target {
                law: None,
                key: Some("1".into()),
                path: Some("1/1".into()),
            };
            let end = explicit(&s[start..], &dummy).map_or(prefix.len(), |(_, n)| start + n);
            return Some((Target::default(), end, Some("ambiguous".into())));
        }
    }
    chapter(s, base)
        .or_else(|| decimal_article(s, base))
        .or_else(|| explicit(s, base).map(|(t, n)| (t, n, None)))
}
fn connector(s: &str) -> bool {
    matches!(
        s.trim(),
        "및" | "또는" | "," | "ㆍ" | "·" | "와" | "과" | "나" | "이나"
    )
}
fn old_version(before: &str, target: &Target, after: &str) -> bool {
    let prefix = before.trim_end();
    let last = prefix
        .rsplit(['.', ';', '。', '\n', '(', ')'])
        .next()
        .unwrap_or("");
    let numbered_law = last.rsplit_once("법률 제").is_some_and(|(_, n)| {
        let n = n.trim();
        n.strip_suffix('호').is_some_and(crate::digits)
    });
    prefix.split_whitespace().next_back() == Some("구")
        || prefix.ends_with("종전의")
        || before.contains("개정되기 전의 것을 말한다")
        || before.contains("폐지되기 전의 것을 말한다")
        || numbered_law
        || target
            .law
            .as_deref()
            .is_some_and(|n| n.starts_with("구 ") || n.starts_with("종전의 "))
        || after
            .trim_start()
            .strip_prefix('(')
            .and_then(|x| x.split_once(')'))
            .is_some_and(|(x, _)| x.contains("개정되기 전") || x.contains("폐지되기 전"))
}
fn descriptive_person(clause: &str) -> bool {
    const MARKERS: [&str; 8] = [
        "한 자",
        "하는 자",
        "받은 자",
        "된 자",
        "한 사람",
        "하는 사람",
        "받은 사람",
        "된 사람",
    ];
    const SUBJ_PARTICLES: [&str; 6] = ["는", "가", "은", "이", "로서", "로서는"];
    let trimmed = clause.trim_end();
    for m in MARKERS {
        for (i, _) in trimmed.match_indices(m) {
            let tail = &trimmed[i + m.len()..];
            // Only exclude subject/clause-final descriptive person conditions
            // (e.g. `신고한 자`, `신고한 자는`), not dative/object recipients like
            // `신청한 자에게 통보하여야 한다`.
            if tail.is_empty()
                || SUBJ_PARTICLES.iter().any(|p| {
                    tail.strip_prefix(p)
                        .is_some_and(|r| r.is_empty() || r.starts_with(char::is_whitespace))
                })
            {
                return true;
            }
        }
    }
    false
}
fn delegation(s: &str, before: &str) -> Option<(String, usize)> {
    // Reject ordinary word starts before examining the prefix or the full node.
    let limit = s.char_indices().nth(27).map_or(s.len(), |(i, _)| i);
    let slice = &s[..limit];
    let euro = slice
        .split_once("으로")
        .filter(|(a, _)| a.ends_with('령'))
        .map(|(a, _)| (a, "으로".len()));
    let ryeong_i = slice
        .split_once("령이")
        .map(|(a, _)| (&slice[..a.len() + '령'.len_utf8()], '이'.len_utf8()));
    let (authority, particle_len) = match (euro, ryeong_i) {
        (Some(a), Some(b)) => {
            if a.0.len() <= b.0.len() {
                a
            } else {
                b
            }
        }
        (Some(a), None) => a,
        (None, Some(b)) => b,
        (None, None) => return None,
    };
    if authority.chars().count() > 24 || !authority.ends_with('령') {
        return None;
    }
    // Do not read quoted implementing definitions as new delegation (require closing quote).
    let quoted = (before.chars().filter(|c| *c == '"').count() % 2 == 1 && s.contains('"'))
        || (before
            .rfind('“')
            .is_some_and(|a| before.rfind('”').is_none_or(|b| a > b))
            && s.contains('”'))
        || (before
            .rfind('‘')
            .is_some_and(|a| before.rfind('’').is_none_or(|b| a > b))
            && s.contains('’'));
    if quoted
        || before
            .chars()
            .next_back()
            .is_some_and(|c| c.is_alphanumeric() && c != 'ㆍ')
    {
        return None;
    }
    let after = &s[authority.len() + particle_len..];
    let law = if authority == "대통령령" {
        "대통령령"
    } else if authority == "총리령"
        || authority.ends_with("부령")
            && authority
                .split_whitespace()
                .all(|w| w.chars().all(char::is_alphanumeric))
    {
        "시행규칙"
    } else {
        return None;
    };
    if authority.chars().any(char::is_whitespace) {
        let valid_pair = authority
            .strip_prefix("총리령 또는 ")
            .is_some_and(|r| r.ends_with("부령") && !r.chars().any(char::is_whitespace));
        if !valid_pair {
            return None;
        }
    }
    let tail = after.trim_start();
    let n = s.len() - tail.len();
    if let Some(raw_rest) = tail.strip_prefix("정하는 바에 따라") {
        // Reject only attached `따라서` (not `따라 서류를`, `따라 서면으로`, `따라 서울특별시`).
        if raw_rest.starts_with('서') {
            return None;
        }
        let rest = raw_rest.trim_start();
        // A descriptive condition ('... 따라 신고한 자') is not an authorization,
        // whereas '... 따라 ... 경우', '... 필요한 자료', and '... 신청한 자에게 통보' are.
        let clause = rest.split(['.', ';', ',', ')']).next().unwrap_or("");
        if descriptive_person(clause) {
            return None;
        }
        return Some((law.into(), n + "정하는 바에 따라".len()));
    }
    let lead = before.trim_end();
    if [
        "이 법 또는",
        "이 법이나",
        "이 법 및",
        "이 영 또는",
        "이 영이나",
    ]
    .iter()
    .any(|p| lead.ends_with(p))
    {
        return None;
    }
    for phrase in [
        "정하는 바에 따른다",
        "정한다",
        "정하는",
        "정할",
        "정하도록",
        "정한",
    ] {
        if let Some(after_p) = tail.strip_prefix(phrase) {
            let next = after_p.trim_start();
            if phrase == "정하도록" && next.starts_with("한") && !next.starts_with("한다") {
                return None;
            }
            if matches!(phrase, "정한" | "정하는") && next.starts_with("규정") {
                return None;
            }
            return Some((law.into(), n + phrase.len()));
        }
    }
    None
}
fn make(
    s: &str,
    start: usize,
    end: usize,
    target: Target,
    range_end: Option<Target>,
    reason: Option<String>,
    delegated: bool,
) -> Citation {
    let after = &s[end..];
    let kind = if delegated {
        "delegation"
    } else if after
        .split(['.', ';', '。'])
        .next()
        .is_some_and(|x| x.contains("준용"))
    {
        "junyong"
    } else if target.law.is_some() {
        "external_reference"
    } else {
        "reference"
    };
    Citation {
        target,
        range_end,
        kind: kind.into(),
        evidence: s[start..end].into(),
        span: [start, end],
        reason,
        inherited: false,
    }
}
pub fn extract_with_context(
    s: &str,
    key: &str,
    path: &str,
    previous: &mut Option<Target>,
) -> Vec<Citation> {
    let mut scope = Scope {
        previous: previous.take(),
        named: None,
        named_act: None,
    };
    let out = extract_scoped(s, key, path, &mut scope, &|_| false);
    *previous = scope.previous;
    out
}
/// Extract with a law-name lookup (law list and this law's aliases), so that
/// bare names such as `상법 제546조` and `임용령 제41조` resolve outside this law.
pub fn extract_scoped(
    s: &str,
    key: &str,
    path: &str,
    scope: &mut Scope,
    known: &dyn Fn(&str) -> bool,
) -> Vec<Citation> {
    let current = Target {
        law: None,
        key: Some(key.into()),
        path: Some(path.into()),
    };
    extract_in(s, &current, &current, scope, 0, known)
}

// An attached parenthesis restricts the preceding citation, e.g.
// 제100조의3(제1항 및 제2항은 제외한다). Its abbreviated citations
// inherit that article/law, while explicit `이 법`/`이 조` still refer to
// the enclosing document (`doc_current`).
fn qualifiers(
    s: &str,
    mut end: usize,
    doc_current: &Target,
    target: &Target,
    depth: usize,
    reason: &Option<String>,
    cx: Context<'_>,
) -> (usize, Vec<Citation>) {
    let mut citations = Vec::new();
    if depth >= 16 {
        return (end, citations);
    }
    let (named, known) = (cx.named, cx.known);
    loop {
        let open = end + ws(&s[end..]);
        let Some((open_ch, close_ch, inner)) = s[open..]
            .strip_prefix('(')
            .map(|r| ('(', ')', r))
            .or_else(|| {
                s[open..]
                    .strip_prefix('[')
                    .filter(|r| {
                        ![
                            "그림:",
                            "본조신설",
                            "전문개정",
                            "제목개정",
                            "종전",
                            "시행일",
                        ]
                        .iter()
                        .any(|k| r.starts_with(k))
                    })
                    .map(|r| ('[', ']', r))
            })
        else {
            break;
        };
        let mut nesting = 1usize;
        let mut close = None;
        for (i, ch) in inner.char_indices() {
            if ch == open_ch {
                nesting += 1;
            } else if ch == close_ch {
                nesting -= 1;
                if nesting == 0 {
                    close = Some(i);
                    break;
                }
            }
        }
        let Some(close) = close else { break };
        let offset = open + 1;
        let mut scope = Scope {
            previous: Some(target.clone()),
            named: target
                .law
                .as_deref()
                .filter(|l| external(l))
                .or(named)
                .map(str::to_owned),
            named_act: target
                .law
                .as_deref()
                .filter(|l| external(l) && (l.ends_with("법") || l.ends_with("법률")))
                .or(cx.named_act)
                .map(str::to_owned),
        };
        let mut rows = extract_in(
            &inner[..close],
            doc_current,
            target,
            &mut scope,
            depth + 1,
            known,
        );
        for row in &mut rows {
            row.span[0] += offset;
            row.span[1] += offset;
            if reason.is_some()
                && !(reason.as_deref() == Some("outside_corpus")
                    && target.key.is_none()
                    && !matches!(
                        target.law.as_deref(),
                        Some("별지" | "별표" | "별책" | "별첨")
                    ))
            {
                row.reason.clone_from(reason);
            }
        }
        citations.extend(rows);
        end = offset + close + 1;
    }
    (end, citations)
}
fn extract_in(
    s: &str,
    doc_current: &Target,
    default_base: &Target,
    scope: &mut Scope,
    depth: usize,
    known: &dyn Fn(&str) -> bool,
) -> Vec<Citation> {
    let mut out = Vec::new();
    let mut pos = 0;
    let mut prev_end = 0;
    let mut prev_reason: Option<String> = None;
    let mut prev_inherited = false;
    let mut local_named_art: Option<Target> = None;
    let mut seen_ext_art: std::collections::BTreeMap<String, Option<String>> =
        std::collections::BTreeMap::new();
    let mut seen_para_ho: std::collections::BTreeMap<String, Option<String>> =
        std::collections::BTreeMap::new();
    let mut seen_ho_mok: std::collections::BTreeMap<String, Option<String>> =
        std::collections::BTreeMap::new();
    while pos < s.len() {
        let tail = &s[pos..];
        let before = &s[..pos];
        let gap = &s[prev_end..pos];
        let prev_law = scope
            .previous
            .as_ref()
            .and_then(|p| p.law.as_deref())
            .filter(|l| external(l));
        // A plain list continues the previous citation: `제280조제1항, 제281조`,
        // `제290조제2항 중 제288조제1항에 대한 부분, 제291조`.
        let gap_trimmed = gap.trim();
        let tail_gap = gap_trimmed
            .strip_prefix("까지의 규정")
            .or_else(|| gap_trimmed.strip_prefix("까지 규정"))
            .or_else(|| gap_trimmed.strip_prefix("의 규정"))
            .or_else(|| gap_trimmed.strip_prefix("에 대한 부분"))
            .or_else(|| gap_trimmed.strip_prefix("에 관한 부분"))
            .unwrap_or(gap_trimmed)
            .trim();
        let pure = prev_end > 0 && (connector(tail_gap) || tail_gap == "중");
        // A law or chapter cited without an article, followed at once by a
        // number: `「형법」 제2편제32장`.
        let glued = prev_end > 0
            && gap.trim().is_empty()
            && prev_law.is_some()
            && (scope.previous.as_ref().is_some_and(|p| p.key.is_none())
                || numbered(tail, '조').is_some());
        if tail.starts_with('(')
            && prev_end > 0
            && (matches!(gap.trim(), "의 죄" | "의 규정" | "의 사항")
                || ((s[..prev_end].ends_with("각 호") || s[..prev_end].ends_with("각 목"))
                    && gap.starts_with('의')
                    && gap.chars().count() <= 10
                    && !gap.contains(['.', ',', ';', '(', ')']))
                || (scope.previous.as_ref().is_some_and(|p| {
                    matches!(p.law.as_deref(), Some("별표" | "별지" | "별책" | "별첨"))
                }) && gap.chars().count() <= 14
                    && !gap.contains(['.', ',', ';', '(', ')'])))
            && let Some(prev_target) = scope.previous.as_ref()
        {
            let cx_q = Context {
                prev: scope.previous.as_ref(),
                named: scope.named.as_deref(),
                named_act: scope.named_act.as_deref(),
                named_art: local_named_art.as_ref(),
                known,
            };
            let (qend, qrows) =
                qualifiers(s, pos, doc_current, prev_target, depth, &prev_reason, cx_q);
            if qend > pos {
                out.extend(qrows);
                pos = qend;
                prev_end = qend;
                continue;
            }
        }
        if let Some(inner) = tail.strip_prefix('(')
            && depth < 16
            && !in_quote(s, pos)
        {
            let mut nesting = 1usize;
            let mut close = None;
            for (i, ch) in inner.char_indices() {
                if ch == '(' {
                    nesting += 1;
                } else if ch == ')' {
                    nesting -= 1;
                    if nesting == 0 {
                        close = Some(i);
                        break;
                    }
                }
            }
            if let Some(close) = close {
                let body = inner[..close].trim();
                if body.starts_with("이하")
                    && (body.ends_with("한다") || body.ends_with("같다"))
                    && !has_inner_ref(body)
                {
                    pos += 1 + close + 1;
                    continue;
                }
                let mut inner_scope = scope.clone();
                let clause_qual = prev_end > 0
                    && !gap.contains(['.', ';', '\n'])
                    && (numbered(body, '항').is_some()
                        || numbered(body, '호').is_some()
                        || mok(body).is_some())
                    && (body.contains("의 경우")
                        || body.contains("는 제외")
                        || body.contains("은 제외")
                        || body.contains("로 한정")
                        || body.contains("으로 한정"))
                    && scope.previous.as_ref().is_some_and(|p| p.key.is_some());
                let inner_base = if clause_qual {
                    scope.previous.as_ref().unwrap_or(default_base)
                } else {
                    default_base
                };
                let mut rows = extract_in(
                    &inner[..close],
                    doc_current,
                    inner_base,
                    &mut inner_scope,
                    depth + 1,
                    known,
                );
                let offset = pos + 1;
                for row in &mut rows {
                    row.span[0] += offset;
                    row.span[1] += offset;
                    if clause_qual {
                        row.inherited = true;
                        if row.reason.is_none() && prev_reason.is_some() {
                            row.reason.clone_from(&prev_reason);
                        }
                    }
                }
                out.extend(rows);
                pos += 1 + close + 1;
                continue;
            }
        }
        let article = numbered(tail, '조').is_some();
        let is_chap = chapter(tail, default_base).is_some();
        let named = ((article || is_chap) && !pure && !glued)
            .then(|| bare_name(before, known))
            .flatten()
            .filter(|(name, start)| *start >= prev_end || known(name));
        if let Some((_, start)) = &named
            && *start < prev_end
        {
            out.retain(|c: &Citation| c.span[0] < *start);
        }
        let carried_sub = !pure
            && !glued
            && prev_end > 0
            && scope.previous.is_some()
            && modifier_gap(gap)
            && !gap.trim_end().ends_with("하되,")
            && (((numbered(tail, '호').is_some() || mok(tail).is_some())
                && (gap.trim().ends_with("중")
                    || (prev_law.is_some()
                        && (gap.trim().starts_with("중") || gap.trim().starts_with("에 따른")))
                    || (scope
                        .previous
                        .as_ref()
                        .is_some_and(|p| p.key.is_some() && p.key != doc_current.key)
                        && gap.trim_end().ends_with("거나"))))
                || (numbered(tail, '항').is_some()
                    && scope
                        .previous
                        .as_ref()
                        .is_some_and(|p| p.key.is_some() && p.key != doc_current.key)
                    && gap.trim().starts_with("에 따른")
                    && matches!(gap.trim().rsplit(' ').next().unwrap_or(""), "및" | "또는")));
        let chap_mod = scope.previous.as_ref().is_some_and(|p| p.key.is_none())
            && gap.chars().count() <= 40
            && !gap.contains(['.', ';', '\n', ':', '“', '”', '"', '「', '」'])
            && matches!(
                gap.trim().rsplit(' ').next().unwrap_or(""),
                "관한" | "따른" | "의한" | "대한"
            );
        let carried = named.is_none()
            && ((article || is_chap)
                && !pure
                && !glued
                && prev_end > 0
                && prev_law.is_some()
                && (modifier_gap(gap) || junyong_list_gap(gap) || chap_mod)
                || carried_sub);
        let chained = pure || glued || carried;
        let clause_law = (article && named.is_none() && !chained)
            .then(|| clause_bare_law(before, known))
            .flatten();
        let non_stat_ho = !chained && numbered(tail, '호').is_some() && {
            let big_ho = numbered(tail, '호').is_some_and(|(h, _)| {
                h.split('_')
                    .next()
                    .and_then(|d| d.parse::<u32>().ok())
                    .is_some_and(|n| n >= 1000)
            });
            let b = before.trim_end();
            let b = b.strip_suffix(" 중").map_or(b, str::trim_end);
            let grade_like = b
                .strip_suffix(['급', '종', '류'])
                .is_some_and(|head| head.bytes().last().is_some_and(|c| c.is_ascii_digit()));
            let col_ran = b.ends_with('란')
                && !["”란", "\"란", "’란", "'란", "이란"]
                    .iter()
                    .any(|q| b.ends_with(q))
                && b.split_whitespace()
                    .next_back()
                    .is_some_and(|w| w.chars().count() >= 3);
            let after_annex = prev_end > 0
                && !gap.contains(['.', ';', '\n'])
                && gap.chars().count() <= 24
                && scope.previous.as_ref().is_some_and(|p| {
                    matches!(p.law.as_deref(), Some("별표" | "별지" | "별책" | "별첨"))
                });
            big_ho
                || grade_like
                || col_ran
                || after_annex
                || [
                    "비상근무",
                    "경보",
                    "경계",
                    "방호",
                    "보안",
                    "호봉",
                    "등급",
                    "서식",
                    "양식",
                    "표지",
                    "증명서",
                    "신청서",
                    "신고서",
                    "법률",
                    "대통령령",
                    "총리령",
                    "부령",
                    "조례",
                    "규칙",
                    "훈령",
                    "예규",
                    "고시",
                    "공고",
                    "기준",
                    "의 표",
                    "항 표",
                    "조 표",
                    "다음 표",
                    "품목번호",
                    "기재요령",
                    "기재방법",
                    "작성요령",
                    "작성방법",
                    "품명란",
                    "비고란",
                    "구분란",
                    "항목란",
                    "내용란",
                    "기준란",
                    "종류란",
                    "대상란",
                    "요건란",
                    "비고",
                    "Ⅰ.",
                    "Ⅱ.",
                    "Ⅲ.",
                    "Ⅳ.",
                    "Ⅴ.",
                    "Ⅰ",
                    "Ⅱ",
                    "Ⅲ",
                ]
                .iter()
                .any(|w| b.ends_with(w))
        };
        let bare_high_mok = !chained
            && named.is_none()
            && mok(tail).is_some_and(|(m, _)| m.parse::<usize>().is_ok_and(|n| n > 14));
        let particle = before.ends_with([')', '”', '"', '」'])
            && (tail.starts_with("이 법") || tail.starts_with("이 영"));
        let named_base = named
            .as_ref()
            .map(|(law, _)| Target {
                law: Some(law.clone()),
                ..Default::default()
            })
            .or_else(|| {
                clause_law.as_ref().map(|law| Target {
                    law: Some(law.clone()),
                    ..Default::default()
                })
            });
        let base = named_base.as_ref().unwrap_or_else(|| {
            scope
                .previous
                .as_ref()
                .filter(|_| chained)
                .unwrap_or(default_base)
        });
        let cx = Context {
            prev: scope.previous.as_ref(),
            named: scope.named.as_deref(),
            named_act: scope.named_act.as_deref(),
            named_art: local_named_art.as_ref(),
            known,
        };
        let embedded = before
            .chars()
            .next_back()
            .is_some_and(|c| c.is_alphabetic() && c != 'ㆍ')
            && !chained
            && named.is_none()
            && ([
                "같은 ", "이 ", "법 ", "영 ", "법제", "영제", "전항", "전조", "동법", "동조",
                "동항", "동호",
            ]
            .iter()
            .any(|x| tail.starts_with(x))
                || mok(tail).is_some());
        let skip = pos + "이 ".len();
        let parsed = if embedded || bare_high_mok {
            None
        } else if non_stat_ho {
            let ns_base = Target {
                law: Some("별지".into()),
                key: Some("1".into()),
                path: Some("0".into()),
            };
            explicit(tail, &ns_base).map(|(t, n)| (t, pos, pos + n, Some("outside_corpus".into())))
        } else if particle
            && let Some((t, n, r)) =
                parse_ref(&s[skip..], doc_current, base, cx).filter(|r| r.0.key.is_some())
        {
            Some((t, skip, skip + n, r))
        } else {
            parse_ref(tail, doc_current, base, cx)
                .map(|(t, n, r)| (t, named.as_ref().map_or(pos, |x| x.1), pos + n, r))
        };
        if let Some((mut target, start, stop, mut reason)) = parsed {
            let mut end = stop + suffix(&s[stop..]);
            let lead = &s[..start];
            if old_version(lead, &target, &s[end..]) {
                reason = Some("old_version".into());
            }
            let relative = ["같은 ", "동법", "동조", "동항", "동호"]
                .iter()
                .any(|x| tail.starts_with(x));
            if reason.is_none()
                && ((chained && !carried)
                    || relative
                    || (carried && prev_reason.as_deref() == Some("old_version")))
            {
                reason = prev_reason.clone();
            }
            if lead.trim_end().ends_with("부칙") {
                reason = Some("outside_corpus".into());
            }
            let quoted = in_quote(s, start);
            if quoted {
                reason = Some("quoted".into());
            }
            let explicit_law = named.is_some()
                || tail.starts_with('「')
                || tail.starts_with("이 법")
                || tail.starts_with("이 영")
                || tail.starts_with("이 규칙")
                || tail.starts_with("이 조례")
                || tail.starts_with("같은 법")
                || tail.starts_with("같은 영")
                || tail.starts_with("같은 규칙")
                || tail.starts_with("동법");
            let paren_junyong = depth > 0
                && !explicit_law
                && !chained
                && target.law.is_some()
                && s[end..].trim_start().starts_with("에서 준용");
            let mut anaphora_inherited = false;
            if !quoted && reason.is_none() && !explicit_law && !chained && target.law.is_none() {
                let last_sent = before.rsplit('.').next().unwrap_or("");
                let in_followup = before.contains('.')
                    && (last_sent.contains("다만") || last_sent.contains("이 경우"));
                if in_followup {
                    if article
                        && let Some(k) = target.key.as_deref()
                        && let Some(Some(ext_law)) = seen_ext_art.get(k)
                    {
                        target.law = Some(ext_law.clone());
                        anaphora_inherited = true;
                    } else if numbered(tail, '호').is_some()
                        && target.key == doc_current.key
                        && let Some(cur_path) = target.path.as_deref()
                        && let Some((_, ho)) = cur_path.split_once('/')
                        && !ho.contains('/')
                        && let Some(Some(prev_para)) = seen_para_ho.get(ho)
                    {
                        target.path = Some(format!("{prev_para}/{ho}"));
                        anaphora_inherited = true;
                    } else if mok(tail).is_some()
                        && target.key == doc_current.key
                        && let Some(cur_path) = target.path.as_deref()
                        && let Some((_, mk)) = cur_path.rsplit_once('/')
                        && let Some(Some(prev_ph)) = seen_ho_mok.get(mk)
                    {
                        target.path = Some(format!("{prev_ph}/{mk}"));
                        anaphora_inherited = true;
                    }
                }
            }
            let pure_ext_art = pure
                && article
                && gap.trim() == "또는"
                && matches!(prev_law, Some("법" | "영" | "규칙"));
            let pure_bare_para = pure
                && numbered(tail, '항').is_some()
                && scope
                    .previous
                    .as_ref()
                    .is_some_and(|p| p.path.as_deref() == Some("") && p.key != doc_current.key);
            let pure_bare_ho = pure
                && numbered(tail, '호').is_some()
                && scope.previous.as_ref().is_some_and(|p| {
                    p.key != doc_current.key
                        && p.path.as_deref().is_some_and(|pp| !pp.contains('/'))
                });
            let pure_bare_mok = pure
                && mok(tail).is_some()
                && scope
                    .previous
                    .as_ref()
                    .is_some_and(|p| p.law.is_none() && p.key == doc_current.key);
            let is_inherited = !explicit_law
                && (carried
                    || paren_junyong
                    || anaphora_inherited
                    || pure_ext_art
                    || pure_bare_para
                    || pure_bare_ho
                    || pure_bare_mok
                    || ((pure || glued) && prev_inherited));
            let (mut next_pos, mut nested) =
                qualifiers(s, end, doc_current, &target, depth, &reason, cx);
            let rstart = next_pos + ws(&s[next_pos..]);
            let mut range_end = None;
            if let Some((sep, rest)) = ["부터", "내지", "에서"]
                .iter()
                .find_map(|sep| s[rstart..].strip_prefix(sep).map(|r| (*sep, r)))
            {
                let next = s.len() - rest.len() + ws(rest);
                if let Some((last, m, r)) = parse_ref(
                    &s[next..],
                    doc_current,
                    &target,
                    Context {
                        prev: Some(&target),
                        named: scope.named.as_deref(),
                        named_act: scope.named_act.as_deref(),
                        named_art: local_named_art.as_ref(),
                        known,
                    },
                ) {
                    let cand_end = next + m + suffix(&s[next + m..]);
                    let (cand_qend, cand_rows) =
                        qualifiers(s, cand_end, doc_current, &last, depth, &reason, cx);
                    let cand_until = cand_qend + ws(&s[cand_qend..]);
                    if let Some(rest_k) = s[cand_until..].strip_prefix("까지") {
                        end = s.len() - rest_k.len();
                        end += suffix(&s[end..]);
                        let (qend2, rows2) =
                            qualifiers(s, end, doc_current, &target, depth, &reason, cx);
                        end = qend2;
                        nested.extend(cand_rows);
                        nested.extend(rows2);
                        range_end = Some(last);
                        if r.is_some() {
                            reason = r;
                        }
                        next_pos = end;
                    } else if sep == "내지" {
                        end = cand_qend;
                        nested.extend(cand_rows);
                        range_end = Some(last);
                        next_pos = end;
                    } else if sep != "에서" {
                        end = cand_qend;
                        nested.extend(cand_rows);
                        reason = Some("ambiguous".into());
                        next_pos = end;
                    }
                } else if sep != "에서" {
                    end = next;
                    reason = Some("ambiguous".into());
                    next_pos = end;
                }
            }
            // Quoted words belong to another law's text: they move no state.
            if !quoted {
                if reason.as_deref() != Some("ambiguous")
                    && let Some(law) = target.law.as_deref().filter(|l| external(l))
                {
                    scope.named = Some(law.to_owned());
                    if law.ends_with("법") || law.ends_with("법률") {
                        scope.named_act = Some(law.to_owned());
                    }
                }
                if reason.is_none() {
                    if let (Some(law), Some(k)) = (
                        target.law.as_deref().filter(|l| external(l)),
                        target.key.as_deref(),
                    ) {
                        seen_ext_art
                            .entry(k.to_owned())
                            .and_modify(|e| {
                                if e.as_deref() != Some(law) {
                                    *e = None;
                                }
                            })
                            .or_insert_with(|| Some(law.to_owned()));
                    } else if target.law.is_none()
                        && target.key == doc_current.key
                        && let Some(p) = target.path.as_deref()
                    {
                        let mut segs = p.split('/');
                        match (segs.next(), segs.next(), segs.next(), segs.next()) {
                            (Some(para), Some(ho), None, None)
                                if doc_current
                                    .path
                                    .as_deref()
                                    .and_then(|dp| dp.split('/').next())
                                    .is_some_and(|dp| dp != para) =>
                            {
                                seen_para_ho
                                    .entry(ho.to_owned())
                                    .and_modify(|e| {
                                        if e.as_deref() != Some(para) {
                                            *e = None;
                                        }
                                    })
                                    .or_insert_with(|| Some(para.to_owned()));
                            }
                            (Some(para), Some(ho), Some(mk), None) => {
                                let ph = format!("{para}/{ho}");
                                let cur_ph = doc_current
                                    .path
                                    .as_deref()
                                    .map(|dp| dp.split('/').take(2).collect::<Vec<_>>().join("/"));
                                if cur_ph.as_deref() != Some(ph.as_str()) {
                                    seen_ho_mok
                                        .entry(mk.to_owned())
                                        .and_modify(|e| {
                                            if e.as_deref() != Some(ph.as_str()) {
                                                *e = None;
                                            }
                                        })
                                        .or_insert_with(|| Some(ph));
                                }
                            }
                            _ => {}
                        }
                    }
                }
                let final_target = range_end.as_ref().unwrap_or(&target);
                let named_art_explicit = final_target.key.is_some()
                    && (article
                        || named.is_some()
                        || [
                            "「",
                            "법",
                            "영",
                            "규칙",
                            "같은 법",
                            "같은 영",
                            "같은 규칙",
                            "같은 조",
                            "동법",
                            "동조",
                            "이 법",
                            "이 영",
                            "이 규칙",
                            "이 조례",
                            "이 조",
                            "전조",
                        ]
                        .iter()
                        .any(|p| tail.starts_with(p)));
                if reason.as_deref() != Some("ambiguous") && named_art_explicit {
                    local_named_art = Some(final_target.clone());
                }
                scope.previous = Some(final_target.clone());
                prev_reason = reason.clone();
                prev_inherited = is_inherited;
            }
            let mut c = make(s, start, end, target, range_end, reason, false);
            c.inherited = is_inherited;
            if is_inherited {
                for row in &mut nested {
                    if row.target.law == c.target.law {
                        row.inherited = true;
                    }
                }
            }
            out.push(c);
            out.extend(nested);
            pos = next_pos;
            prev_end = next_pos;
            continue;
        }
        let deleg_from_cited = prev_end > 0
            && gap.chars().count() <= 24
            && ((prev_law.is_some()
                && (gap.trim_end().ends_with("에 따라")
                    || gap.trim_end().ends_with("에서")
                    || gap.contains("의 규정에 따라")))
                || (scope
                    .previous
                    .as_ref()
                    .is_some_and(|p| p.key.is_some() && p.key != doc_current.key)
                    && (gap.trim_end().ends_with("에 따라")
                        || gap.contains("의 규정에 따라")
                        || gap.trim_end().ends_with("을 위반하여")
                        || gap.trim_end().ends_with("를 위반하여"))));
        if !deleg_from_cited && let Some((law, n)) = delegation(tail, before) {
            let end = pos + n;
            out.push(make(
                s,
                pos,
                end,
                Target {
                    law: Some(law),
                    ..Default::default()
                },
                None,
                None,
                true,
            ));
            pos = end;
            continue;
        }
        // Quoted expressions that are not law names are not scanned as citations.
        if tail.starts_with('「')
            && let Some(end) = tail.find('」')
        {
            pos += end + '」'.len_utf8();
            continue;
        }
        if let Some(c) = tail.chars().next() {
            pos += c.len_utf8();
        } else {
            break;
        }
    }
    if prev_reason.is_some() {
        scope.previous = None;
    }
    out
}
pub fn extract(text: &str, key: &str, path: &str) -> Vec<Citation> {
    extract_with_context(text, key, path, &mut None)
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn explicit_and_relative() {
        let a = extract(
            "제172조의2제1항제3호가목, 같은 조 제2항 및 제3항. 이 조 및 전항.",
            "196",
            "4/1",
        );
        assert_eq!(a[0].target.key.as_deref(), Some("172_2"));
        assert_eq!(a[0].target.path.as_deref(), Some("1/3/1"));
        assert_eq!(a[1].target.path.as_deref(), Some("2"));
        assert_eq!(a[2].target.path.as_deref(), Some("3"));
        assert_eq!(a[3].target.key.as_deref(), Some("196"));
        assert_eq!(a[4].target.path.as_deref(), Some("3"));
        assert_eq!(
            extract("제2호", "1", "0")[0].target.path.as_deref(),
            Some("0/2")
        );
        assert!(extract("같은 조문, 이 항목, 같은 법률", "1", "1").is_empty());
    }
    #[test]
    fn ranges_and_names() {
        let s = "「민법」 제1조부터 제3조까지 및 제4조, 같은 법 제5조. 법 제6조, 영 제7조";
        let a = extract(s, "1", "1");
        assert_eq!(
            a[0].range_end.as_ref().and_then(|x| x.key.as_deref()),
            Some("3")
        );
        assert_eq!(a[1].target.law.as_deref(), Some("민법"));
        assert_eq!(a[2].target.law.as_deref(), Some("민법"));
        assert_eq!(a[3].target.law.as_deref(), Some("법"));
        assert_eq!(a[4].target.law.as_deref(), Some("영"));
        for c in a {
            assert_eq!(&s[c.span[0]..c.span[1]], c.evidence);
        }
        assert_eq!(
            extract("구 「민법」 제2조", "1", "1")[0].reason.as_deref(),
            Some("old_version")
        );
        for s in [
            "구 「민법」 제2조 및 제3조",
            "「민법」(법률 제123호로 개정되기 전의 것) 제2조",
            "법률 제123호 민법 제2조",
        ] {
            let a = extract(s, "1", "1");
            assert!(!a.is_empty());
            assert!(
                a.iter().all(|c| c.reason.as_deref() == Some("old_version")),
                "{s}: {a:?}"
            );
        }
        assert_eq!(
            extract("부칙 제2조", "1", "1")[0].reason.as_deref(),
            Some("outside_corpus")
        );
    }
    #[test]
    fn attached_qualifiers_keep_article_context() {
        let s = "「민법」 제3조(제1항, 제2항은 제외한다) 및 제4조(제1항)부터 제6조까지";
        let a = extract(s, "99", "1");
        assert_eq!(a.len(), 5, "{a:?}");
        assert_eq!(a[1].target.key.as_deref(), Some("3"));
        assert_eq!(a[1].target.path.as_deref(), Some("1"));
        assert_eq!(a[2].target.path.as_deref(), Some("2"));
        assert_eq!(a[3].target.key.as_deref(), Some("4"));
        assert_eq!(
            a[3].range_end.as_ref().and_then(|t| t.key.as_deref()),
            Some("6")
        );
        assert_eq!(a[4].target.key.as_deref(), Some("4"));
        assert!(a.iter().all(|c| c.target.law.as_deref() == Some("민법")));
        for c in a {
            assert_eq!(&s[c.span[0]..c.span[1]], c.evidence);
        }
    }
    #[test]
    fn form_chapter_and_label_boundaries() {
        assert!(extract("1. 임대차목적물", "6", "1/1").is_empty());
        let a = extract("①영 제26조제5항", "11", "2");
        assert_eq!(a[0].target.law.as_deref(), Some("영"));
        for s in [
            "별지 제160호서식",
            "별표 2 제4호나목부터 마목까지",
            "제55호서식",
        ] {
            let a = extract(s, "99", "1/2");
            assert!(!a.is_empty());
            assert!(
                a.iter()
                    .all(|r| r.reason.as_deref() == Some("outside_corpus")),
                "{s}: {a:?}"
            );
        }
        let a = extract("법 제10편(제443조부터 제448조까지)", "371", "3/2");
        assert_eq!(a[0].reason.as_deref(), Some("outside_corpus"));
        assert_eq!(a[1].target.law.as_deref(), Some("법"));
        assert_eq!(a[1].target.key.as_deref(), Some("443"));
        assert!(a[1].reason.is_none());
        let a = extract("전조제2항", "511", "0");
        assert_eq!(a[0].target.key.as_deref(), Some("510"));
        assert_eq!(a[0].target.path.as_deref(), Some("2"));
    }
    #[test]
    fn delegation_boundaries() {
        for s in [
            "대통령령으로 정하는 사항",
            "총리령으로 정한다",
            "법무부령으로 정한다",
            "총리령 또는 법무부령으로 정한다",
            "대통령령으로 정하는 바에 따라 신고하여야 한다",
        ] {
            assert_eq!(extract(s, "1", "1")[0].kind, "delegation");
        }
        assert!(extract("대통령령으로 정하는 바에 따라 신고한 자", "1", "1").is_empty());
        assert!(extract("“대통령령으로 정하는 사항”이란", "1", "1").is_empty());
    }
}
