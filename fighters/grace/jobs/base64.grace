use std.enc
use jobs.kit.{Dice, fnv_str}

pub fn run(seed: i64, n: i64) -> i64 {
    var dice = Dice.new(seed)
    var data = Bytes.with_capacity(n)
    for _ in 0..n {
        data.push(dice.roll() >> 24)
    }
    let text = enc.base64_encode_bytes(data)
    let decoded = enc.base64_decode(text)
    if decoded.eq(data) { fnv_str(text) } else { 0 }
}
