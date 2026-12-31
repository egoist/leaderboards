use jobs.kit.{Dice, MASK}

fn push_num(mut out: Bytes, n: i64) {
    if n >= 10 { push_num(mut out, n / 10) }
    out.push(48 + (n % 10))
}

fn sheet(seed: i64, terms: i64) -> Bytes {
    var d = Dice.new(seed)
    var out = Bytes.with_capacity(terms * 8)
    var depth: i64 = 0
    for i in 0..terms {
        if i > 0 {
            out.push_str(match (d.roll() >> 28) & 3 { 0 => " + ", 1 => " - ", 2 => " * ", _ => " / " })
        }
        if (d.roll() >> 30) == 0 && depth < 8 { out.push(40); depth += 1 }
        let v = d.roll()
        if (v >> 28) != 0 { push_num(mut out, (v >> 8) & 65535) } else { out.push(120) }
        if (d.roll() >> 30) == 0 && depth > 0 { out.push(41); depth -= 1 }
    }
    for _ in 0..depth { out.push(41) }
    out
}

fn peek(t: Bytes, mut at: i64) -> i64 {
    let n = t.len()
    while at < n && t[at] == 32 { at += 1 }
    if at < n { t[at] } else { 0 }
}

fn factor(t: Bytes, mut at: i64, x: i64) -> i64 throws i64 {
    let c = peek(t, mut at)
    if c == 120 { at += 1; return x }
    if c == 40 {
        at += 1
        let v = expr(t, mut at, x)?
        let _ = peek(t, mut at)
        at += 1
        return v
    }
    var num: i64 = 0
    let n = t.len()
    while at < n && t[at] >= 48 && t[at] <= 57 {
        num = num * 10 + (t[at] - 48)
        at += 1
    }
    num
}

fn term(t: Bytes, mut at: i64, x: i64) -> i64 throws i64 {
    var v = factor(t, mut at, x)?
    while true {
        let c = peek(t, mut at)
        if c == 42 { at += 1; v = (v * factor(t, mut at, x)?) & MASK }
        else if c == 47 {
            at += 1
            let rhs = factor(t, mut at, x)?
            check rhs != 0 else throw 1
            v /= rhs
        } else { break }
    }
    v
}

fn expr(t: Bytes, mut at: i64, x: i64) -> i64 throws i64 {
    var v = term(t, mut at, x)?
    while true {
        let c = peek(t, mut at)
        if c == 43 { at += 1; v = (v + term(t, mut at, x)?) & MASK }
        else if c == 45 { at += 1; v = (v - term(t, mut at, x)?) & MASK }
        else { break }
    }
    v
}

pub fn run(seed: i64, terms: i64, rounds: i64) -> i64 {
    let t = sheet(seed, terms)
    var total: i64 = 0
    for r in 0..rounds {
        var at: i64 = 0
        let val = expr(t, mut at, (seed + r) & MASK) catch _ => 57005
        total = (total * 33 + val) & MASK
    }
    total
}
