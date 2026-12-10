use crate::model::{Source, SourceKey};
use std::collections::{BTreeMap, BTreeSet};

pub fn ident(c: char) -> bool {
    c.is_alphanumeric()
        || matches!(c, '_' | '\'' | '\u{2032}' | '\u{2033}')
        || ('\u{0300}'..='\u{036f}').contains(&c)
}

pub fn last_name(name: &str) -> &str {
    name.rsplit('.').next().unwrap_or(name)
}

pub fn words(line: &str) -> impl Iterator<Item = &str> {
    line.split(|c: char| !ident(c)).filter(|s| !s.is_empty())
}

pub fn header(lean: &str) -> (Vec<Source>, Vec<String>) {
    let mut sources = Vec::new();
    let mut errors = Vec::new();
    let Some(block) = lean
        .trim_start()
        .strip_prefix("/-")
        .and_then(|s| s.split_once("-/").map(|(block, _)| block))
    else {
        return (sources, vec!["missing leading @source comment".into()]);
    };
    for (i, line) in block.lines().enumerate() {
        let mut parts = line.split_whitespace();
        if parts.next() != Some("@source") {
            continue;
        }
        let mut fields = BTreeMap::new();
        let mut valid = true;
        for part in parts {
            if let Some((key, value)) = part.split_once('=') {
                if !matches!(key, "law_id" | "mst" | "ef_yd" | "article" | "block_sha256")
                    || value.is_empty()
                    || fields.insert(key, value).is_some()
                {
                    valid = false;
                }
            } else {
                valid = false;
            }
        }
        if !valid || fields.len() != 5 {
            errors.push(format!("malformed @source at header line {}", i + 1));
            continue;
        }
        let get = |k| fields.get(k).copied().unwrap_or_default().to_owned();
        let key = SourceKey {
            law_id: get("law_id"),
            mst: get("mst"),
            ef_yd: get("ef_yd"),
            article: get("article"),
        };
        if let Err(error) = key.validate() {
            errors.push(format!("@source line {}: {error}", i + 1));
        } else {
            sources.push(Source {
                key,
                block_sha256: get("block_sha256"),
            });
        }
    }
    if sources.is_empty() {
        errors.push("no valid @source line".into());
    }
    (sources, errors)
}

// Replace comments and strings with spaces, keeping line numbers and token boundaries.
pub fn strip_comments_and_strings(text: &str) -> String {
    strip_lean(text).0
}

// Doc comments also mark the start of the next top-level command.
fn strip_lean(text: &str) -> (String, BTreeMap<usize, usize>) {
    let mut chars = text.chars().peekable();
    let mut depth = 0usize;
    let mut line_comment = false;
    let mut string = false;
    let mut escaped = false;
    let mut out = String::with_capacity(text.len());
    let mut docs = BTreeMap::new();
    let mut line = 0;
    let mut line_start = 0;
    while let Some(c) = chars.next() {
        let next = chars.peek().copied();
        if c == '\n' {
            out.push(c);
            line += 1;
            line_start = out.len();
            line_comment = false;
            escaped = false;
            continue;
        }
        if line_comment {
            out.push(' ');
        } else if depth > 0 {
            if c == '/' && next == Some('-') {
                chars.next();
                depth += 1;
                out.push(' ');
            } else if c == '-' && next == Some('/') {
                chars.next();
                depth -= 1;
                out.push(' ');
            }
            out.push(' ');
        } else if string {
            if escaped {
                escaped = false;
            } else if c == '\\' {
                escaped = true;
            } else if c == '"' {
                string = false;
            }
            out.push(' ');
        } else if c == '-' && next == Some('-') {
            chars.next();
            line_comment = true;
            out.push_str("  ");
        } else if c == '/' && next == Some('-') {
            chars.next();
            if chars.peek() == Some(&'-') && out[line_start..].trim().is_empty() {
                docs.insert(line, out.len() - line_start);
            }
            depth = 1;
            out.push_str("  ");
        } else if c == '"' {
            string = true;
            out.push(' ');
        } else {
            out.push(c);
        }
    }
    (out, docs)
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Kind {
    Def,
    Abbrev,
    Structure,
    Inductive,
    Instance,
    Theorem,
    Example,
    Other,
}

impl Kind {
    pub fn number_checked(self) -> bool {
        matches!(
            self,
            Self::Def | Self::Abbrev | Self::Structure | Self::Inductive | Self::Instance
        )
    }
}

#[derive(Debug)]
pub struct Member {
    pub name: String,
    pub start: usize,
    pub end: usize,
}

#[derive(Debug)]
pub struct Declaration {
    pub kind: Kind,
    pub name: String,
    pub qualified_name: String,
    pub start: usize,
    pub end: usize,
    pub members: Vec<Member>,
    pub boolean: bool,
    name_start: usize,
}

fn command(line: &str) -> Option<(Kind, String, usize, &str)> {
    let mut head = line.trim_start();
    while head.starts_with("@[") {
        let (_, rest) = head.split_once(']')?;
        head = rest.trim_start();
    }
    loop {
        let token = head.split_whitespace().next()?;
        if matches!(
            token,
            "private" | "protected" | "noncomputable" | "partial" | "unsafe" | "scoped" | "local"
        ) {
            head = head.get(token.len()..)?.trim_start();
        } else {
            break;
        }
    }
    let token = head.split_whitespace().next()?;
    let kind = match token {
        "def" => Kind::Def,
        "abbrev" => Kind::Abbrev,
        "structure" => Kind::Structure,
        "inductive" => Kind::Inductive,
        "instance" => Kind::Instance,
        "theorem" => Kind::Theorem,
        "example" => Kind::Example,
        "namespace" | "section" | "end" | "open" | "import" | "variable" | "variables"
        | "universe" | "universes" | "attribute" | "set_option" | "mutual" | "export"
        | "notation" | "infix" | "infixl" | "infixr" | "prefix" | "postfix" | "macro"
        | "syntax" | "elab" | "axiom" | "opaque" | "class" => Kind::Other,
        _ if token.starts_with('#') => Kind::Other,
        _ => return None,
    };
    let rest = head.get(token.len()..)?.trim_start();
    let name: String = rest
        .chars()
        .take_while(|c| ident(*c) || *c == '.' || *c == '?' || *c == '!')
        .collect();
    Some((kind, name, line.len() - rest.len(), token))
}

pub fn absolute_name(name: &str) -> &str {
    name.strip_prefix("_root_.").unwrap_or(name)
}

pub fn qualify(namespace: &str, name: &str) -> String {
    if name.is_empty() || namespace.is_empty() || name.starts_with("_root_.") {
        absolute_name(name).to_owned()
    } else {
        format!("{namespace}.{name}")
    }
}

fn references(text: &str, name: &str) -> bool {
    text.split(|c: char| !ident(c) && !matches!(c, '.' | '?' | '!'))
        .filter(|token| !token.is_empty())
        .any(|token| {
            let token = absolute_name(token.trim_start_matches('.'));
            // Accept full names, namespace-relative names and bare names, including projections.
            std::iter::once(name)
                .chain(name.match_indices('.').map(|(i, _)| &name[i + 1..]))
                .any(|suffix| {
                    token == suffix
                        || token
                            .strip_prefix(suffix)
                            .is_some_and(|rest| rest.starts_with('.'))
                })
        })
}

fn member_names(kind: Kind, line: &str) -> Vec<&str> {
    if !line.starts_with(char::is_whitespace) {
        return Vec::new();
    }
    let line = line.trim_start();
    if kind == Kind::Inductive {
        if let Some(rest) = line.strip_prefix('|') {
            let name = rest
                .trim_start()
                .split(|c: char| !ident(c))
                .next()
                .unwrap_or_default();
            if !name.is_empty() {
                return vec![name];
            }
        }
    } else if kind == Kind::Structure
        && let Some((left, _)) = line.split_once(':')
    {
        let names: Vec<_> = left.split_whitespace().collect();
        if !names.is_empty()
            && names.iter().all(|s| {
                s.chars().next().is_some_and(|c| !c.is_ascii_digit()) && s.chars().all(ident)
            })
            && !matches!(
                names[0],
                "where" | "let" | "match" | "if" | "then" | "else" | "by"
            )
        {
            return names;
        }
    }
    Vec::new()
}

pub struct LeanFile {
    pub lines: Vec<String>,
    pub declarations: Vec<Declaration>,
}

fn bool_signature(signature: &str) -> bool {
    let mut depth = 0usize;
    for (i, c) in signature.char_indices() {
        match c {
            '(' | '[' | '{' | '⟨' => depth += 1,
            ')' | ']' | '}' | '⟩' => depth = depth.saturating_sub(1),
            ':' if depth == 0 && signature[i..].starts_with(":=") => {
                return signature[..i]
                    .rsplit_once(':')
                    .is_some_and(|(_, result)| result.trim() == "Bool");
            }
            _ => {}
        }
    }
    false
}

impl LeanFile {
    pub fn parse(text: &str) -> Self {
        let (stripped, docs) = strip_lean(text);
        let lines: Vec<String> = stripped.lines().map(str::to_owned).collect();
        let mut starts = Vec::new();
        let mut active_indent = None;
        let mut namespace = String::new();
        let mut scopes = Vec::new();
        for (i, line) in lines.iter().enumerate() {
            let indent = line.len() - line.trim_start().len();
            if let Some((kind, name, name_start, keyword)) = command(line) {
                // An indented term can start with a command-like word (open ... in).
                if kind == Kind::Other && active_indent.is_some_and(|previous| indent > previous) {
                    continue;
                }
                active_indent = if kind == Kind::Other {
                    None
                } else {
                    Some(indent)
                };
                if kind == Kind::Other {
                    match keyword {
                        "namespace" => {
                            scopes.push(namespace.clone());
                            namespace = qualify(&namespace, &name);
                        }
                        "section" | "mutual" => scopes.push(namespace.clone()),
                        "end" => {
                            if let Some(previous) = scopes.pop() {
                                namespace = previous;
                            }
                        }
                        _ => {}
                    }
                }
                let qualified = qualify(&namespace, &name);
                starts.push((i, kind, name, name_start, qualified));
            } else if (line.trim_start().starts_with("@[")
                || line.split_whitespace().next() == Some("private")
                || docs.contains_key(&i))
                && active_indent
                    .is_none_or(|previous| docs.get(&i).copied().unwrap_or(indent) <= previous)
            {
                starts.push((i, Kind::Other, String::new(), 0, String::new()));
            }
        }
        let mut declarations = Vec::new();
        for (index, (start, kind, name, name_start, qualified)) in starts.iter().enumerate() {
            if *kind == Kind::Other {
                continue;
            }
            let end = starts.get(index + 1).map_or(lines.len(), |(i, ..)| *i);
            let mut members = Vec::new();
            if matches!(kind, Kind::Structure | Kind::Inductive) {
                let mut groups = Vec::new();
                for (i, line) in lines.iter().enumerate().take(end).skip(start + 1) {
                    let names = member_names(*kind, line);
                    if !names.is_empty() {
                        groups.push((i, names));
                    }
                }
                for (index, (i, names)) in groups.iter().enumerate() {
                    let member_end = groups.get(index + 1).map_or(end, |(next, _)| *next);
                    for member in names {
                        members.push(Member {
                            name: format!("{name}.{member}"),
                            start: *i,
                            end: member_end,
                        });
                    }
                }
            }
            let signature = lines[*start..end].join(" ");
            let boolean = *kind == Kind::Def && bool_signature(&signature);
            declarations.push(Declaration {
                kind: *kind,
                name: name.clone(),
                qualified_name: qualified.clone(),
                start: *start,
                end,
                members,
                boolean,
                name_start: *name_start,
            });
        }
        Self {
            lines,
            declarations,
        }
    }

    pub fn names(&self) -> BTreeSet<&str> {
        self.declarations
            .iter()
            .filter(|d| d.kind != Kind::Example)
            .flat_map(|d| {
                std::iter::once(last_name(&d.name))
                    .chain(d.members.iter().map(|m| last_name(&m.name)))
            })
            .filter(|name| !name.is_empty())
            .collect()
    }

    pub fn is_bool_def(&self, name: &str) -> bool {
        self.declarations
            .iter()
            .any(|d| d.boolean && last_name(&d.name) == name)
    }

    pub fn examples(&self, name: &str) -> (bool, bool, bool) {
        let mut any = false;
        let mut positive = false;
        let mut negative = false;
        for decl in &self.declarations {
            if decl.kind != Kind::Example {
                continue;
            }
            let block = self.lines[decl.start..decl.end].join(" ");
            if words(&block).any(|w| w == name) {
                any = true;
                let has_result = |value: &str| {
                    block.match_indices('=').any(|(index, _)| {
                        if block[..index]
                            .chars()
                            .next_back()
                            .is_some_and(|c| matches!(c, '=' | ':' | '!' | '<' | '>'))
                        {
                            return false;
                        }
                        let part = block[index + 1..].trim_start();
                        part.strip_prefix(value)
                            .is_some_and(|tail| !tail.starts_with(ident))
                    })
                };
                positive |= has_result("true");
                negative |= has_result("false");
            }
        }
        (any, positive, negative)
    }

    pub fn test_input_uses(&self, name: &str, test_inputs: &BTreeSet<&str>) -> Vec<usize> {
        let mut declarations = self.declarations.iter().peekable();
        let mut uses = Vec::new();
        for (i, line) in self.lines.iter().enumerate() {
            while declarations.peek().is_some_and(|decl| decl.end <= i) {
                declarations.next();
            }
            let used = if let Some(decl) = declarations.peek().filter(|decl| decl.start <= i) {
                let own = decl.kind == Kind::Def && decl.qualified_name == name;
                let allowed = matches!(decl.kind, Kind::Example | Kind::Theorem)
                    || (decl.kind == Kind::Def
                        && !own
                        && test_inputs.contains(decl.qualified_name.as_str()));
                if allowed {
                    // Attributes before the declaration are not part of the test body.
                    i == decl.start && references(&line[..decl.name_start], name)
                } else if own && i == decl.start {
                    // Skip only the declaration name, not references in its signature or body.
                    references(&line[..decl.name_start], name)
                        || references(&line[decl.name_start + decl.name.len()..], name)
                } else {
                    references(line, name)
                }
            } else {
                references(line, name)
            };
            if used {
                uses.push(i + 1);
            }
        }
        uses
    }
}

pub fn banned_lines(lean: &str) -> Vec<(usize, BTreeSet<&str>)> {
    lean.lines()
        .enumerate()
        .filter_map(|(i, line)| {
            let found: BTreeSet<_> = words(line)
                .filter(|w| matches!(*w, "sorry" | "admit" | "axiom" | "unsafe" | "native_decide"))
                .collect();
            (!found.is_empty()).then_some((i + 1, found))
        })
        .collect()
}
