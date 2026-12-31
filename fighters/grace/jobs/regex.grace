use std.regex.{Regex}
use jobs.kit.{Dice, MASK}

fn push_u8_dec(mut out: Bytes, n: i64) {
    if n >= 100 { out.push(48 + n / 100) }
    if n >= 10 { out.push(48 + (n / 10) % 10) }
    out.push(48 + n % 10)
}

fn letter(mut dice: Dice, n: i64) -> str {
    var out = Bytes.with_capacity(n * 20)
    for i in 0..n {
        if i > 0 { out.push(32) }
        let kind = dice.roll() >> 30
        dice.push_word(mut out)
        if kind == 0 || kind == 2 {
            push_u8_dec(mut out, (dice.roll() >> 20) & 255)
        }
        if kind < 3 {
            out.push(64)
            dice.push_word(mut out)
            out.push(46)
            if kind == 2 {
                out.push_str("xyz")
            } else {
                out.push_str(match dice.roll() % 3 {
                    0 => "com",
                    1 => "org",
                    _ => "net",
                })
            }
        }
    }
    out.to_str()
}

pub fn run(seed: i64, n: i64) -> i64 {
    var dice = Dice.new(seed)
    let text = letter(mut dice, n)
    let pat = Regex.compile(re"[a-z]+[0-9]+@[a-z]+\.(com|org|net)")
    let ends = pat.find_all_ends(text)
    var total: i64 = 0
    for i in 0..ends.len() {
        total = (total * 31 + ends[i]) & MASK
    }
    total
}
