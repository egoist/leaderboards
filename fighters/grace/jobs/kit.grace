use std.str

pub const MASK: i64 = 0xFFFFFFFF

pub struct Dice {
    pub x: i64,
}

impl Dice {
    pub fn new(seed: i64) -> Dice {
        Dice { x: seed & MASK }
    }

    pub fn roll(mut self) -> i64 {
        self.x = (self.x * 1664525 + 1013904223) & MASK
        self.x
    }

    pub fn push_word(mut self, mut out: Bytes) {
        let len = 3 + (self.roll() >> 30)
        for _ in 0..len {
            out.push(97 + ((self.roll() >> 24) & 15))
        }
    }

    pub fn word(mut self) -> str {
        var b = Bytes.with_capacity(6)
        self.push_word(mut b)
        b.to_str()
    }
}

pub fn fnv_str(s: str) -> i64 {
    var h: i64 = 2166136261
    for i in 0..str.len(s) {
        h = ((h ^ s[i]) * 16777619) & MASK
    }
    h
}

pub fn fnv_bytes(b: Bytes) -> i64 {
    var h: i64 = 2166136261
    for i in 0..b.len() {
        h = ((h ^ b[i]) * 16777619) & MASK
    }
    h
}

pub fn hex8(v: i64) -> str {
    let digits = "0123456789abcdef"
    var b = Bytes.with_capacity(8)
    for i in 0..8 {
        b.push(digits[(v >> ((7 - i) * 4)) & 15])
    }
    b.to_str()
}
