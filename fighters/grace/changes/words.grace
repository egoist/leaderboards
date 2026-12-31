use std.collections.{Map}
use std.sort
use std.str
use jobs.kit.{Dice, MASK, fnv_str}

pub fn run(seed: i64, n: i64) -> i64 {
    var dice = Dice.new(seed)
    var counts = Map[str, i64].with_capacity(8192)
    for _ in 0..n {
        let w = dice.word()
        if !counts.with_get_mut(w, |mut c: i64| { c += 1 }) {
            counts.insert(w, 1)
        }
    }
    var ws = StrVec.new()
    var cs = Vec[i64].new()
    counts.for_each(|w: str, c: i64| {
        ws.push(w)
        cs.push(c)
    })
    var idx = Vec[i64].with_capacity(ws.len())
    for i in 0..ws.len() { idx.push(i) }
    sort.sort_by(mut idx, |a: i64, b: i64| {
        if cs[a] != cs[b] { return cs[b] - cs[a] }
        str.cmp(ws.get(a), ws.get(b))
    })
    var total: i64 = 0
    let top = if idx.len() < 10 { idx.len() } else { 10 }
    for i in 0..top {
        let k = idx[i]
        total = (total * 31 + fnv_str(ws.get(k)) + cs[k]) & MASK
    }
    total
}
