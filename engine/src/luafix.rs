//! Transpile Path of Building's Lua dialect to standard LuaJIT 2.1 syntax.
//!
//! PoB ships a patched LuaJIT that accepts a few extensions. Stock LuaJIT does not, so
//! `poe-agent pob setup` runs every PoB `.lua` file through this module and writes the
//! changed ones to an overlay directory the bridge loads first.
//!
//! Handled extensions:
//! - compound assignment: `a.b[c] += x` → `a.b[c] = a.b[c] + (x)`  (`+= -= *= /= %= ^= ..=`)
//! - `continue` inside loops → `goto __continue_N` with a `::__continue_N::` label before
//!   the loop's closing `end`
//! - lambdas: `|a, b| -> expr` → `function(a, b) return expr end`
//! - safe navigation: `a?.b` → `(a or {}).b`, `a?.[k]` / `a?[k]` → `(a or {})[k]`,
//!   `(x)?.:m()` / `x?:m()` → `(x):m()` / `x:m()`
//!
//! Known gaps: the left-hand side of a compound assignment is evaluated twice (harmless for
//! PoB's usage), and `continue` inside `repeat ... until` puts the label before `until`.

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum Kind {
    Space,
    Comment,
    Name,
    Number,
    Str,
    Op,
}

#[derive(Debug, Clone, Copy)]
struct Tok {
    kind: Kind,
    start: usize,
    end: usize,
}

const KEYWORDS: &[&str] = &[
    "and", "break", "do", "else", "elseif", "end", "false", "for", "function", "goto", "if", "in",
    "local", "nil", "not", "or", "repeat", "return", "then", "true", "until", "while",
];

const OPS: &[&str] = &[
    "...", "..=", "..", "==", "~=", "<=", ">=", "::", "+=", "-=", "*=", "/=", "%=", "^=", "+", "-",
    "*", "/", "%", "^", "#", "<", ">", "=", "(", ")", "{", "}", "[", "]", ";", ":", ",", ".", "?",
];

fn long_bracket_level(b: &[u8], i: usize) -> Option<usize> {
    // At b[i] == '[', return level if this opens a long bracket ([[ or [==[).
    if b.get(i) != Some(&b'[') {
        return None;
    }
    let mut j = i + 1;
    let mut level = 0;
    while b.get(j) == Some(&b'=') {
        level += 1;
        j += 1;
    }
    if b.get(j) == Some(&b'[') { Some(level) } else { None }
}

fn find_long_close(b: &[u8], from: usize, level: usize) -> usize {
    let mut i = from;
    while i < b.len() {
        if b[i] == b']' {
            let mut j = i + 1;
            let mut l = 0;
            while b.get(j) == Some(&b'=') {
                l += 1;
                j += 1;
            }
            if l == level && b.get(j) == Some(&b']') {
                return j + 1;
            }
        }
        i += 1;
    }
    b.len()
}

fn tokenize(src: &str) -> Vec<Tok> {
    let b = src.as_bytes();
    let mut toks = Vec::new();
    let mut i = 0;
    while i < b.len() {
        let c = b[i];
        let start = i;
        let kind;
        if c.is_ascii_whitespace() {
            while i < b.len() && b[i].is_ascii_whitespace() {
                i += 1;
            }
            kind = Kind::Space;
        } else if c == b'-' && b.get(i + 1) == Some(&b'-') {
            i += 2;
            if let Some(level) = long_bracket_level(b, i) {
                i = find_long_close(b, i + level + 2, level);
            } else {
                while i < b.len() && b[i] != b'\n' {
                    i += 1;
                }
            }
            kind = Kind::Comment;
        } else if let Some(level) = long_bracket_level(b, i) {
            i = find_long_close(b, i + level + 2, level);
            kind = Kind::Str;
        } else if c == b'"' || c == b'\'' {
            i += 1;
            while i < b.len() && b[i] != c && b[i] != b'\n' {
                if b[i] == b'\\' {
                    i += 1;
                }
                i += 1;
            }
            i = (i + 1).min(b.len());
            kind = Kind::Str;
        } else if c.is_ascii_digit() || (c == b'.' && b.get(i + 1).is_some_and(|d| d.is_ascii_digit())) {
            while i < b.len() {
                let d = b[i];
                if (d == b'e' || d == b'E' || d == b'p' || d == b'P')
                    && matches!(b.get(i + 1), Some(b'+') | Some(b'-'))
                    && !(start + 1 < b.len() && (b[start + 1] == b'x' || b[start + 1] == b'X') && (d == b'e' || d == b'E'))
                {
                    i += 2;
                } else if d.is_ascii_alphanumeric() || d == b'_' || d == b'.' {
                    i += 1;
                } else {
                    break;
                }
            }
            kind = Kind::Number;
        } else if c.is_ascii_alphabetic() || c == b'_' {
            while i < b.len() && (b[i].is_ascii_alphanumeric() || b[i] == b'_') {
                i += 1;
            }
            kind = Kind::Name;
        } else if let Some(op) = OPS.iter().find(|op| b[i..].starts_with(op.as_bytes())) {
            i += op.len();
            kind = Kind::Op;
        } else {
            // Non-ASCII outside strings or an unknown byte: treat as a one-char op so we never stall.
            i += src[i..].chars().next().map(|ch| ch.len_utf8()).unwrap_or(1);
            kind = Kind::Op;
        }
        toks.push(Tok { kind, start, end: i });
    }
    toks
}

struct Doc<'a> {
    src: &'a str,
    sig: Vec<Tok>, // significant tokens (no space/comments)
}

impl<'a> Doc<'a> {
    fn new(src: &'a str) -> Self {
        let sig = tokenize(src)
            .into_iter()
            .filter(|t| t.kind != Kind::Space && t.kind != Kind::Comment)
            .collect();
        Doc { src, sig }
    }
    fn text(&self, i: usize) -> &'a str {
        let t = self.sig[i];
        &self.src[t.start..t.end]
    }
    fn is(&self, i: usize, s: &str) -> bool {
        i < self.sig.len() && self.text(i) == s
    }
    fn is_keyword(&self, i: usize) -> bool {
        self.sig[i].kind == Kind::Name && KEYWORDS.contains(&self.text(i))
    }
    fn is_ident(&self, i: usize) -> bool {
        self.sig[i].kind == Kind::Name && !self.is_keyword(i)
    }
    /// Token ends an operand (something a binary operator or suffix could follow).
    fn ends_operand(&self, i: usize) -> bool {
        let t = self.sig[i];
        match t.kind {
            Kind::Name => !self.is_keyword(i) || matches!(self.text(i), "nil" | "true" | "false" | "end"),
            Kind::Number | Kind::Str => true,
            Kind::Op => matches!(self.text(i), ")" | "]" | "}" | "..."),
            _ => false,
        }
    }
    fn newline_between(&self, a: usize, b: usize) -> bool {
        self.src[self.sig[a].end..self.sig[b].start].contains('\n')
    }
    fn match_back(&self, mut i: usize, open: &str, close: &str) -> usize {
        let mut depth = 0i32;
        loop {
            if self.is(i, close) {
                depth += 1;
            } else if self.is(i, open) {
                depth -= 1;
                if depth == 0 {
                    return i;
                }
            }
            if i == 0 {
                return 0;
            }
            i -= 1;
        }
    }
    /// Index of the first token of the prefix expression that ends at token `i`.
    fn prefix_start(&self, mut i: usize) -> usize {
        loop {
            let txt = self.text(i);
            let (j, callable) = match txt {
                "]" => (self.match_back(i, "[", "]"), true),
                ")" => (self.match_back(i, "(", ")"), false),
                "}" => (self.match_back(i, "{", "}"), false),
                _ if self.sig[i].kind == Kind::Str => (i, false),
                _ if self.is_ident(i) => {
                    if i >= 2 && (self.is(i - 1, ".") || self.is(i - 1, ":")) {
                        i -= 2;
                        continue;
                    }
                    return i;
                }
                _ => return i,
            };
            // `[k]` always indexes the operand before it; `(...)`, `{...}`, "str" are a call
            // suffix only if an operand directly precedes them.
            if j == 0 {
                return 0;
            }
            let prev = j - 1;
            let prev_is_operand = self.ends_operand(prev) && !self.is(prev, "end") && !self.is_keyword_nonvalue(prev);
            if callable || (prev_is_operand && !self.newline_between(prev, j)) {
                i = prev;
            } else {
                return j;
            }
        }
    }
    fn is_keyword_nonvalue(&self, i: usize) -> bool {
        self.is_keyword(i) && !matches!(self.text(i), "nil" | "true" | "false")
    }
}

struct Edits(Vec<(usize, usize, String)>); // (start, end, replacement)

impl Edits {
    fn apply(mut self, src: &str) -> String {
        // Stable sort by start; inserts (start==end) at the same position keep insertion order.
        self.0.sort_by_key(|e| (e.0, e.1 != e.0));
        let mut out = String::with_capacity(src.len() + 64);
        let mut pos = 0;
        for (s, e, rep) in self.0 {
            if s < pos {
                continue; // overlapping edit; skip defensively
            }
            out.push_str(&src[pos..s]);
            out.push_str(&rep);
            pos = e;
        }
        out.push_str(&src[pos..]);
        out
    }
}

fn pass_safe_nav(src: &str) -> String {
    let d = Doc::new(src);
    let mut ed = Edits(Vec::new());
    let n = d.sig.len();
    for i in 1..n {
        if !d.is(i, "?") {
            continue;
        }
        let q = d.sig[i];
        // `?.:` or `?:`  → drop the `?.` / `?`
        if d.is(i + 1, ".") && d.is(i + 2, ":") {
            ed.0.push((q.start, d.sig[i + 1].end, String::new()));
            continue;
        }
        if d.is(i + 1, ":") {
            ed.0.push((q.start, q.end, String::new()));
            continue;
        }
        let (repl_end, suffix) = if d.is(i + 1, ".") && i + 2 < n && (d.is_ident(i + 2) || d.is_keyword(i + 2)) {
            (d.sig[i + 1].end, " or {}).")
        } else if d.is(i + 1, ".") && d.is(i + 2, "[") {
            (d.sig[i + 1].end, " or {})")
        } else if d.is(i + 1, "[") {
            (q.end, " or {})")
        } else {
            continue; // ternary-like or unknown use of '?': leave untouched
        };
        let start = d.prefix_start(i - 1);
        ed.0.push((d.sig[start].start, d.sig[start].start, "(".into()));
        ed.0.push((q.start, repl_end, suffix.into()));
    }
    ed.apply(src)
}


/// `|a, b| -> expr`  →  `function(a, b) return expr end`
fn pass_lambda(src: &str) -> String {
    let d = Doc::new(src);
    let mut ed = Edits(Vec::new());
    let n = d.sig.len();
    let mut i = 0;
    while i < n {
        if !d.is(i, "|") {
            i += 1;
            continue;
        }
        // parameter list: names and commas up to the closing '|'
        let mut j = i + 1;
        while j < n && (d.is_ident(j) || d.is(j, ",")) {
            j += 1;
        }
        let arrow = d.is(j, "|") && d.is(j + 1, "-") && d.is(j + 2, ">") && d.sig[j + 2].start == d.sig[j + 1].end;
        if !arrow || j + 3 >= n {
            i += 1;
            continue;
        }
        let params = if j > i + 1 { &src[d.sig[i + 1].start..d.sig[j - 1].end] } else { "" };
        let body_start = j + 3;
        let last = expr_end(&d, body_start);
        ed.0.push((d.sig[i].start, d.sig[body_start].start, format!("function({params}) return ")));
        ed.0.push((d.sig[last].end, d.sig[last].end, " end".into()));
        i = last + 1;
    }
    ed.apply(src)
}

const COMPOUND: &[&str] = &["+=", "-=", "*=", "/=", "%=", "^=", "..="];
const STMT_KEYWORDS: &[&str] = &[
    "end", "else", "elseif", "until", "then", "do", "local", "return", "break", "goto", "if", "for",
    "while", "repeat", "in",
];

/// Index of the last token of the expression starting at token `first`.
fn expr_end(d: &Doc, first: usize) -> usize {
    let n = d.sig.len();
    let mut j = first;
    let mut depth = 0i32; // brackets
    let mut blocks = 0i32; // function/if/do ... end inside the expression
    let mut last = first.saturating_sub(1);
    while j < n {
        let t = d.text(j);
        if depth == 0 && blocks == 0 && j > first {
            if t == ";" || t == "," || t == ")" || t == "]" || t == "}" {
                break;
            }
            if d.sig[j].kind == Kind::Name && STMT_KEYWORDS.contains(&t) {
                break;
            }
            if t == "continue" && d.sig[j].kind == Kind::Name {
                break;
            }
            let starts_primary = d.is_ident(j)
                || t == "function"
                || (t == "(" && d.newline_between(last, j))
                || d.sig[j].kind == Kind::Number;
            if starts_primary && d.ends_operand(last) {
                break;
            }
        }
        if depth == 0 && blocks == 0 && j == first && matches!(t, ")" | "]" | "}" | ",") {
            break;
        }
        match t {
            "(" | "[" | "{" => depth += 1,
            ")" | "]" | "}" => {
                if depth == 0 {
                    break;
                }
                depth -= 1
            }
            "function" | "if" | "do" if d.sig[j].kind == Kind::Name => blocks += 1,
            "end" if d.sig[j].kind == Kind::Name => blocks -= 1,
            _ => {}
        }
        last = j;
        j += 1;
    }
    last
}

fn pass_compound(src: &str) -> String {
    let d = Doc::new(src);
    let mut ed = Edits(Vec::new());
    let n = d.sig.len();
    let mut i = 1;
    while i < n {
        let op = d.text(i);
        if !COMPOUND.contains(&op) || d.sig[i].kind != Kind::Op {
            i += 1;
            continue;
        }
        let lv_start = d.prefix_start(i - 1);
        let lv = &src[d.sig[lv_start].start..d.sig[i - 1].end];
        let last = expr_end(&d, i + 1);
        let rhs = &src[d.sig[i + 1].start..d.sig[last].end];
        let bin = &op[..op.len() - 1];
        ed.0.push((d.sig[i].start, d.sig[last].end, format!("= {lv} {bin} ({rhs})")));
        i = last + 1;
    }
    ed.apply(src)
}

#[derive(Clone, Copy, PartialEq)]
enum Block {
    Func,
    Loop { awaiting_do: bool, id: usize, used: bool },
    Repeat { id: usize, used: bool },
    Other,
}

fn is_continue_stmt(d: &Doc, i: usize) -> bool {
    if !(d.sig[i].kind == Kind::Name && d.text(i) == "continue") {
        return false;
    }
    if i > 0 && matches!(d.text(i - 1), "." | ":" | "local" | "function" | "goto" | "::") {
        return false;
    }
    !(i + 1 < d.sig.len() && matches!(d.text(i + 1), "=" | "(" | "." | "[" | "," | ":" | "==" | "~=" | "{"))
}

fn pass_continue(src: &str) -> String {
    let d = Doc::new(src);
    let mut ed = Edits(Vec::new());
    let mut stack: Vec<Block> = Vec::new();
    let mut next_id = 0usize;
    for i in 0..d.sig.len() {
        if d.sig[i].kind != Kind::Name {
            continue;
        }
        match d.text(i) {
            "function" => stack.push(Block::Func),
            "while" | "for" => {
                next_id += 1;
                stack.push(Block::Loop { awaiting_do: true, id: next_id, used: false });
            }
            "do" => match stack.last_mut() {
                Some(Block::Loop { awaiting_do, .. }) if *awaiting_do => *awaiting_do = false,
                _ => stack.push(Block::Other),
            },
            "if" => stack.push(Block::Other),
            "repeat" => {
                next_id += 1;
                stack.push(Block::Repeat { id: next_id, used: false });
            }
            "end" | "until" => {
                if let Some(Block::Loop { id, used: true, .. } | Block::Repeat { id, used: true }) = stack.pop() {
                    let at = d.sig[i].start;
                    ed.0.push((at, at, format!("::__continue_{id}:: ")));
                }
            }
            "continue" if is_continue_stmt(&d, i) => {
                let mut target = None;
                for b in stack.iter_mut().rev() {
                    match b {
                        Block::Func => break,
                        Block::Loop { id, used, .. } | Block::Repeat { id, used } => {
                            *used = true;
                            target = Some(*id);
                            break;
                        }
                        Block::Other => {}
                    }
                }
                if let Some(id) = target {
                    ed.0.push((d.sig[i].start, d.sig[i].end, format!("goto __continue_{id}")));
                }
            }
            _ => {}
        }
    }
    ed.apply(src)
}

/// Quick check: could this source contain PoB dialect extensions?
pub fn needs_transpile(src: &str) -> bool {
    let d = Doc::new(src);
    (0..d.sig.len()).any(|i| {
        let t = d.text(i);
        (d.sig[i].kind == Kind::Op && (t == "?" || t == "|" || COMPOUND.contains(&t))) || is_continue_stmt(&d, i)
    })
}

/// Transpile PoB-dialect Lua to standard Lua. Returns the input unchanged if nothing to do.
pub fn transpile(src: &str) -> String {
    if !needs_transpile(src) {
        return src.to_string();
    }
    let s = pass_lambda(src);
    let s = pass_safe_nav(&s);
    let s = pass_compound(&s);
    pass_continue(&s)
}

#[cfg(test)]
mod tests {
    use super::transpile;

    #[test]
    fn compound_simple() {
        assert_eq!(transpile("count += 1\n"), "count = count + (1)\n");
        assert_eq!(transpile("a.b[c] -= x * 2\n"), "a.b[c] = a.b[c] - (x * 2)\n");
        assert_eq!(transpile("url ..= \"/\" .. league\n"), "url = url .. (\"/\" .. league)\n");
    }

    #[test]
    fn compound_mid_line() {
        let src = "if c == \"{\" then depth += 1 elseif c == \"}\" then depth -= 1 end\n";
        let out = "if c == \"{\" then depth = depth + (1) elseif c == \"}\" then depth = depth - (1) end\n";
        assert_eq!(transpile(src), out);
        assert_eq!(
            transpile("for _ in s:gmatch(\"\\n\") do line += 1 end"),
            "for _ in s:gmatch(\"\\n\") do line = line + (1) end"
        );
    }

    #[test]
    fn compound_complex_rhs_and_method_lvalue() {
        assert_eq!(
            transpile("y += self.c:IsShown() and 24 or 0\nz = 1"),
            "y = y + (self.c:IsShown() and 24 or 0)\nz = 1"
        );
        assert_eq!(transpile("t[f(x)].n += 1"), "t[f(x)].n = t[f(x)].n + (1)");
    }

    #[test]
    fn safe_nav() {
        assert_eq!(transpile("local x = a.b?.c == 1"), "local x = (a.b or {}).c == 1");
        assert_eq!(transpile("local s = T?.[m[k]]"), "local s = (T or {})[m[k]]");
        assert_eq!(transpile("x = (s:match(p) or s)?.:lower()"), "x = (s:match(p) or s):lower()");
        assert_eq!(transpile("x = g.d?.e.f"), "x = (g.d or {}).e.f");
    }

    #[test]
    fn continue_loops() {
        let src = "for i = 1, 3 do\n  if i == 2 then continue end\n  print(i)\nend\n";
        let out = "for i = 1, 3 do\n  if i == 2 then goto __continue_1 end\n  print(i)\n::__continue_1:: end\n";
        assert_eq!(transpile(src), out);
        // nested function resets the target; while loop with inner do-block
        let src2 = "while x do do continue end end";
        assert_eq!(transpile(src2), "while x do do goto __continue_1 end ::__continue_1:: end");
    }

    #[test]
    fn lambda() {
        assert_eq!(
            transpile("local m = { __index = |_, key| -> a.c[key] or b.c[key] }"),
            "local m = { __index = function(_, key) return a.c[key] or b.c[key] end }"
        );
        assert_eq!(transpile("f(|x| -> x * 2, 3)"), "f(function(x) return x * 2 end, 3)");
        assert_eq!(transpile("local g = || -> 1\nh()"), "local g = function() return 1 end\nh()");
    }

    #[test]
    fn strings_and_comments_untouched() {
        let src = "-- a += 1 continue x?.y\nlocal s = \"a += b ?. continue\"\nlocal t = [[ x += 1 ]]\n";
        assert_eq!(transpile(src), src);
    }

    #[test]
    fn standard_code_unchanged() {
        let src = "local a = b <= c and d >= e or f ~= g\nlocal v = -1\nlocal w = x*-y\n";
        assert_eq!(transpile(src), src);
    }
}
