use crate::config::Config;
pub fn esc(s: &str) -> String {
    let mut out = String::with_capacity(s.len());
    for c in s.chars() {
        match c {
            '&' => out.push_str("&amp;"),
            '<' => out.push_str("&lt;"),
            '>' => out.push_str("&gt;"),
            '"' => out.push_str("&quot;"),
            '\'' => out.push_str("&#39;"),
            _ => out.push(c),
        }
    }
    out
}
pub fn link(href: Option<&str>, label: &str) -> String {
    match href {
        Some(h) => format!("<a href=\"{}\">{}</a>", esc(h), esc(label)),
        None => esc(label),
    }
}
// Reject browser URL normalization tricks (backslashes, controls, credentials).
pub fn http_host(url: &str) -> Option<&str> {
    if url
        .chars()
        .any(|c| c.is_whitespace() || c.is_control() || c == '\\')
    {
        return None;
    }
    let rest = url
        .strip_prefix("https://")
        .or_else(|| url.strip_prefix("http://"))?;
    let authority = rest.split(['/', '?', '#']).next()?;
    let (host, port) = if let Some(ip) = authority.strip_prefix('[') {
        let (ip, tail) = ip.split_once(']')?;
        ip.parse::<std::net::Ipv6Addr>().ok()?;
        (
            &authority[..ip.len() + 2],
            tail.strip_prefix(':')
                .or_else(|| tail.is_empty().then_some(""))?,
        )
    } else {
        let (host, port) = authority.split_once(':').unwrap_or((authority, ""));
        if host.is_empty()
            || !host.trim_end_matches('.').split('.').all(|label| {
                !label.is_empty()
                    && !label.starts_with('-')
                    && !label.ends_with('-')
                    && label
                        .bytes()
                        .all(|b| b.is_ascii_alphanumeric() || b == b'-')
            })
        {
            return None;
        }
        (host, port)
    };
    if authority.ends_with(':') || (!port.is_empty() && port.parse::<u16>().is_err()) {
        return None;
    }
    Some(host)
}
pub fn official_source(url: &str) -> bool {
    url.starts_with("https://")
        && http_host(url).is_some_and(|host| {
            host.eq_ignore_ascii_case("law.go.kr") || host.eq_ignore_ascii_case("www.law.go.kr")
        })
}
pub fn source_link(url: &str, label: &str) -> String {
    link(official_source(url).then_some(url), label)
}
pub fn comma(n: usize) -> String {
    let s = n.to_string();
    let mut out = String::new();
    for (i, c) in s.chars().enumerate() {
        if i > 0 && (s.len() - i).is_multiple_of(3) {
            out.push(',');
        }
        out.push(c);
    }
    out
}
pub fn dl_entry(label: &str, value: &str) -> String {
    format!("<dt>{}</dt><dd>{}</dd>", esc(label), esc(value))
}
pub fn wrapped_entry(label: &str, value: &str) -> String {
    format!("<div>{}</div>", dl_entry(label, value))
}
pub fn crumbs(parts: &[(&str, Option<&str>)]) -> String {
    let items = parts
        .iter()
        .map(|(label, href)| {
            href.map_or_else(
                || format!("<span>{}</span>", esc(label)),
                |h| link(Some(h), label),
            )
        })
        .collect::<Vec<_>>()
        .join("<span aria-hidden=\"true\">›</span>");
    format!("<nav class=\"crumbs\" aria-label=\"위치\">{items}</nav>")
}
pub struct Frame<'a> {
    pub page: &'a str,
    pub path: &'a str,
    pub title: &'a str,
    pub description: &'a str,
    pub root: &'a str,
    pub base: Option<&'a str>,
    pub has_breadth: bool,
}
pub fn frame(c: &Config, f: Frame<'_>, body: &str) -> String {
    let root = f.root;
    let canonical = f.base.map_or_else(String::new, |base| {
        format!(
            "<link rel=\"canonical\" href=\"{}\">",
            esc(&format!("{base}/{}", f.path))
        )
    });
    let mut nav = String::new();
    for (page, path, label) in [
        ("map", "index.html", "지도"),
        ("find", "find.html", "연결 찾기"),
        ("review", "review.html", "검토 대기 건"),
    ] {
        nav.push_str(&format!(
            "<a href=\"{root}{path}\"{}>{label}</a>",
            if f.page == page {
                " aria-current=\"page\""
            } else {
                ""
            }
        ));
    }
    if f.has_breadth {
        nav.push_str(&format!(
            "<a href=\"{root}breadth.html\"{}>넓이 층</a>",
            if f.page == "breadth" {
                " aria-current=\"page\""
            } else {
                ""
            }
        ));
    }
    let extra = match f.page {
        "map" => vec!["workspace.js", "map.js"],
        "find" => vec!["find.js"],
        _ => Vec::new(),
    };
    let script = extra
        .into_iter()
        .map(|file| format!("<script defer src=\"{root}assets/{file}\"></script>"))
        .collect::<String>();
    let title = if f.title == c.site_title {
        esc(f.title)
    } else {
        format!("{} · {}", esc(f.title), esc(&c.site_title))
    };
    let font_links = "<link rel=\"preconnect\" href=\"https://cdn.jsdelivr.net\" crossorigin><link rel=\"preconnect\" href=\"https://fonts.googleapis.com\"><link rel=\"preconnect\" href=\"https://fonts.gstatic.com\" crossorigin><link rel=\"stylesheet\" href=\"https://cdn.jsdelivr.net/gh/orioncactus/pretendard@v1.3.9/dist/web/variable/pretendardvariable-dynamic-subset.min.css\"><link rel=\"stylesheet\" href=\"https://fonts.googleapis.com/css2?family=IBM+Plex+Mono:wght@400;500;600&family=Space+Grotesk:wght@500;600;700&display=swap\">";
    let cmd_action = format!("{root}index.html");
    format!(
        "<!doctype html><html lang=\"ko\"><head><meta charset=\"utf-8\"><meta name=\"viewport\" content=\"width=device-width, initial-scale=1\"><title>{title}</title><meta name=\"description\" content=\"{}\"><meta name=\"robots\" content=\"index, follow, max-snippet:-1\"><link rel=\"icon\" href=\"data:,\">{font_links}<link rel=\"stylesheet\" href=\"{root}assets/tokens.css\"><link rel=\"stylesheet\" href=\"{root}assets/components.css\"><link rel=\"describedby\" type=\"text/markdown\" href=\"{root}llms.txt\"><link rel=\"alternate\" type=\"text/markdown\" title=\"Full AI Agent Index\" href=\"{root}llms-full.txt\"><link rel=\"alternate\" type=\"application/json\" title=\"Agent API Manifest\" href=\"{root}api/v1/manifest.json\">{canonical}</head><body data-page=\"{}\"><a class=\"skip-link\" href=\"#main\">본문으로 건너뛰기</a><header class=\"site-header\"><div class=\"header-inner\"><a class=\"site-title\" href=\"{root}index.html\"><span class=\"brand-mark\" aria-hidden=\"true\"></span><span class=\"brand-text\">{}</span><span class=\"brand-ver\">ATLAS 2.0</span></a><form class=\"cmd-bar\" action=\"{cmd_action}\" method=\"get\" role=\"search\" aria-label=\"통합 명령 검색\"><label class=\"sr-only\" for=\"global-cmd\">사건·판례·법률·시행령·조례·시험 검색</label><input class=\"cmd-input\" id=\"global-cmd\" name=\"q\" type=\"search\" placeholder=\"판례·법률·대통령령·조례·시험 검색…\" autocomplete=\"off\"><kbd class=\"cmd-kbd\" aria-hidden=\"true\">⌘K</kbd></form><nav class=\"site-nav\" aria-label=\"주 메뉴\">{nav}<a class=\"nav-ext\" href=\"{root}api/v1/manifest.json\">Agent API</a><a class=\"nav-ext\" href=\"https://rnlwpql0928-ui.github.io/kr-delegation-atlas/\" target=\"_blank\" rel=\"noopener\">위임 아틀라스 ↗</a></nav></div></header><p class=\"notice\"><span class=\"notice-inner\">{}</span></p><main id=\"main\" class=\"page\">{body}</main><footer class=\"site-footer\"><div class=\"footer-inner\">출처 <a href=\"https://www.law.go.kr\">국가법령정보센터</a> · 자료 <a href=\"https://creativecommons.org/publicdomain/zero/1.0/\">CC0 1.0</a> · <a href=\"{root}llms.txt\">llms.txt</a> · <a href=\"{root}llms-full.txt\">llms-full.txt</a> · <a href=\"{root}openapi.json\">openapi.json</a> · <a href=\"{root}.well-known/agent-card.json\">agent-card</a> · <a href=\"{root}styleguide.html\">견본 화면</a> · <a href=\"{root}data/build.json\">build.json</a></div></footer><script defer src=\"{root}assets/site.js\"></script>{script}</body></html>\n",
        esc(f.description),
        esc(f.page),
        esc(&c.site_title),
        esc(&c.notice)
    )
}
pub fn json_script(v: &serde_json::Value) -> String {
    v.to_string()
        .replace('&', "\\u0026")
        .replace('<', "\\u003c")
        .replace('>', "\\u003e")
        .replace('\u{2028}', "\\u2028")
        .replace('\u{2029}', "\\u2029")
}
