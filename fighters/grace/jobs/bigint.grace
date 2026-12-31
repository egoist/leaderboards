use std.bigint.{BigInt}
use jobs.kit.{Dice, MASK, fnv_str}

fn product(mut dice: Dice, n: i64) -> BigInt {
    if n == 1 {
        return BigInt.from_i64(dice.roll() | 1)
    }
    let mid = n / 2
    let left = product(mut dice, mid)
    let right = product(mut dice, n - mid)
    left.mul(right)
}

fn round_hash(mut dice: Dice, n: i64, one: BigInt) -> i64 {
    let a = product(mut dice, n)
    let b = product(mut dice, n)
    let b1 = b.add(one)
    let prod = a.mul(b1)
    let s = prod.to_str()
    fnv_str(s)
}

pub fn run(seed: i64, n: i64, rounds: i64) -> i64 {
    var dice = Dice.new(seed)
    let one = BigInt.one()
    var total: i64 = 0
    for _ in 0..rounds {
        total = (total * 31 + round_hash(mut dice, n, one)) & MASK
    }
    total
}
