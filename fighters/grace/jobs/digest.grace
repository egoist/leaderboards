use std.crypto
use jobs.kit.{Dice, MASK}

fn repeat_sha(h: Bytes, left: i64) -> i64 {
    if left == 0 { return h.read_u32_be(0) & MASK }
    let next = crypto.sha256_raw(h)
    repeat_sha(next, left - 1)
}

pub fn run(seed: i64, n: i64, rounds: i64) -> i64 {
    var dice = Dice.new(seed)
    var data = Bytes.with_capacity(n)
    for _ in 0..n {
        data.push(dice.roll() >> 24)
    }
    let first = crypto.sha256_raw(data)
    repeat_sha(first, rounds)
}
