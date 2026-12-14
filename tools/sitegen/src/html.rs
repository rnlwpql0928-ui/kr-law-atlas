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
        "map" => "map.js",
        "find" => "find.js",
        _ => "",
    };
    let script = if extra.is_empty() {
        String::new()
    } else {
        format!("<script defer src=\"{root}assets/{extra}\"></script>")
    };
    let title = if f.title == c.site_title {
        esc(f.title)
    } else {
        format!("{} · {}", esc(f.title), esc(&c.site_title))
    };
    format!(
        "<!doctype html><html lang=\"ko\"><head><meta charset=\"utf-8\"><meta name=\"viewport\" content=\"width=device-width, initial-scale=1\"><title>{title}</title><meta name=\"description\" content=\"{}\"><meta name=\"robots\" content=\"index, follow, max-snippet:-1\"><link rel=\"icon\" href=\"data:,\"><link rel=\"stylesheet\" href=\"{root}assets/tokens.css\"><link rel=\"stylesheet\" href=\"{root}assets/components.css\"><link rel=\"describedby\" type=\"text/markdown\" href=\"{root}llms.txt\">{canonical}</head><body data-page=\"{}\"><a class=\"skip-link\" href=\"#main\">본문으로 건너뛰기</a><header class=\"site-header\"><a class=\"site-title\" href=\"{root}index.html\">{}</a><nav class=\"site-nav\" aria-label=\"주 메뉴\">{nav}</nav></header><p class=\"notice\">{}</p><main id=\"main\" class=\"page\">{body}</main><footer class=\"site-footer\">출처 <a href=\"https://www.law.go.kr\">국가법령정보센터</a> · 자료 <a href=\"https://creativecommons.org/publicdomain/zero/1.0/\">CC0 1.0</a> · <a href=\"{root}styleguide.html\">견본 화면</a> · <a href=\"{root}data/build.json\">build.json</a></footer><script defer src=\"{root}assets/site.js\"></script>{script}</body></html>\n",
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
