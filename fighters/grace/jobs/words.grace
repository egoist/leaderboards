use std.collections.{Map}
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
    let total = counts.fold(0, |acc: i64, w: str, c: i64| {
        (acc + fnv_str(w) * c * c) & MASK
    })
    (total ^ counts.len()) & MASK
}
