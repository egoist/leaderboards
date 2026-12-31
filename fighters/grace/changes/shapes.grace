use jobs.kit.{Dice, MASK}

enum Kind {
    Adder,
    Scaler,
    Turner,
    Counter,
    Mixer,
}

fn hit(kind: Kind, mut state: i64, x: i64) -> i64 {
    match kind {
        .Adder => {
            state = (state + x) & MASK
            state >> 3
        }
        .Scaler => {
            state = ((state ^ x) * 31) & MASK
            state >> 5
        }
        .Turner => {
            state = ((((state << 5) & MASK) | (state >> 27)) + x) & MASK
            state
        }
        .Counter => {
            state = (state + 1) & MASK
            (state * x) & MASK
        }
        .Mixer => {
            state = ((state + x) & MASK) ^ (state >> 7)
            state >> 1
        }
    }
}

pub fn run(seed: i64, steps: i64) -> i64 {
    var dice = Dice.new(seed)
    var kinds = Vec[Kind].with_capacity(1024)
    var states = Vec[i64].with_capacity(1024)
    for _ in 0..1024 {
        let r = dice.roll()
        let k = match r % 5 {
            0 => Kind.Adder,
            1 => Kind.Scaler,
            2 => Kind.Turner,
            3 => Kind.Counter,
            _ => Kind.Mixer,
        }
        kinds.push(k)
        states.push(r)
    }
    var x = dice.x
    for _ in 0..steps {
        let idx = (x >> 12) & 1023
        var st = states[idx]
        let h = hit(kinds[idx], mut st, x)
        states[idx] = st
        x = ((x * 1664525 + 1013904223) & MASK) ^ h
    }
    for i in 0..1024 {
        var st = states[i]
        let h = hit(kinds[i], mut st, 1)
        states[i] = st
        x = (x * 33 + h) & MASK
    }
    x
}
