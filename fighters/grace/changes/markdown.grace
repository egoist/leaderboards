use jobs.kit.{Dice, fnv_bytes}

fn phrase(mut d: Dice, mut out: Bytes) {
    for i in 0..(3 + (d.roll() >> 29)) {
        if i > 0 { out.push(32) }
        match d.roll() >> 28 {
            0 => { out.push_str("**"); d.push_word(mut out); out.push_str("**") }
            1 => { out.push(96); d.push_word(mut out); out.push(96) }
            2 => out.push(60),
            3 => out.push(38),
            _ => d.push_word(mut out),
        }
    }
}

fn document(mut d: Dice, blocks: i64) -> Bytes {
    var out = Bytes.with_capacity(blocks * 40)
    for b in 0..blocks {
        if b > 0 { out.push(10) }
        let kind = d.roll() >> 29
        if kind == 0 {
            for _ in 0..(1 + ((d.roll() >> 30) % 3)) { out.push(35) }
            out.push(32)
            phrase(mut d, mut out)
        } else if kind < 4 {
            out.push_str("- ")
            phrase(mut d, mut out)
        } else if kind == 5 {
            out.push_str("| ")
            for c in 0..(2 + (d.roll() >> 31)) {
                if c > 0 { out.push_str(" | ") }
                phrase(mut d, mut out)
            }
            out.push_str(" |")
        } else if kind != 4 {
            phrase(mut d, mut out)
        }
    }
    out
}

fn inline(text: Bytes, start: i64, end: i64, mut out: Bytes) {
    var bold = false
    var code = false
    var at = start
    while at < end {
        let c = text[at]
        if c == 42 && at + 1 < end && text[at + 1] == 42 {
            bold = !bold
            out.push_str(if bold { "<b>" } else { "</b>" })
            at += 2
        } else if c == 96 {
            code = !code
            out.push_str(if code { "<code>" } else { "</code>" })
            at += 1
        } else if c == 60 { out.push_str("&lt;"); at += 1 }
        else if c == 38 { out.push_str("&amp;"); at += 1 }
        else { out.push(c); at += 1 }
    }
}

fn wrap(mut out: Bytes, tag: str, text: Bytes, a: i64, b: i64) {
    out.push(60); out.push_str(tag); out.push(62)
    inline(text, a, b, mut out)
    out.push_str("</"); out.push_str(tag); out.push_str(">\n")
}

fn render(text: Bytes) -> Bytes {
    let n = text.len()
    var out = Bytes.with_capacity(n * 2)
    var inside = ""
    var pos: i64 = 0
    while pos <= n {
        let nl = text.find_byte(10, pos)
        let end = if nl < 0 { n } else { nl }
        let ln = end - pos
        let around = if ln >= 2 && text[pos + 1] == 32 {
            if text[pos] == 45 { "ul" } else if text[pos] == 124 { "table" } else { "" }
        } else { "" }
        if around != inside {
            if inside != "" { out.push_str("</"); out.push_str(inside); out.push_str(">\n") }
            if around != "" { out.push(60); out.push_str(around); out.push_str(">\n") }
            inside = around
        }
        if around == "ul" {
            wrap(mut out, "li", text, pos + 2, end)
        } else if around == "table" {
            out.push_str("<tr>")
            var c = pos + 2
            let lim = end - 2
            while c <= lim {
                var s = c
                while s + 2 < lim && !(text[s] == 32 && text[s + 1] == 124 && text[s + 2] == 32) { s += 1 }
                let ce = if s + 2 < lim { s } else { lim }
                out.push_str("<td>"); inline(text, c, ce, mut out); out.push_str("</td>")
                if ce == lim { break }
                c = s + 3
            }
            out.push_str("</tr>\n")
        } else if ln > 0 && text[pos] == 35 {
            let sp = text.find_byte(32, pos)
            let lv = sp - pos
            let tag = if lv == 1 { "h1" } else if lv == 2 { "h2" } else { "h3" }
            wrap(mut out, tag, text, sp + 1, end)
        } else if ln > 0 {
            wrap(mut out, "p", text, pos, end)
        }
        if nl < 0 { break }
        pos = nl + 1
    }
    if inside != "" { out.push_str("</"); out.push_str(inside); out.push_str(">\n") }
    out
}

pub fn run(seed: i64, blocks: i64) -> i64 {
    var d = Dice.new(seed)
    let doc = document(mut d, blocks)
    let html = render(doc)
    fnv_bytes(html)
}
