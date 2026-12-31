use jobs.kit.{Dice, MASK, fnv_bytes}

struct HNode { count: i64, id: i64, left: i64, right: i64 }

fn pop_min(pool: Vec[HNode], mut active: Vec[i64]) -> i64 {
    var best: i64 = 0
    for i in 1..active.len() {
        let a = pool[active[i]]
        let b = pool[active[best]]
        if a.count < b.count || (a.count == b.count && a.id < b.id) { best = i }
    }
    let idx = active[best]
    let last = active.pop()
    if best < active.len() { active[best] = last }
    idx
}

fn build_codes(pool: Vec[HNode], idx: i64, bits: i64, size: i64, mut cb: Vec[i64], mut cs: Vec[i64]) {
    let node = pool[idx]
    if node.left >= 0 {
        build_codes(pool, node.left, bits << 1, size + 1, mut cb, mut cs)
        build_codes(pool, node.right, (bits << 1) | 1, size + 1, mut cb, mut cs)
    } else {
        cb[node.id] = bits
        cs[node.id] = size
    }
}

pub fn run(seed: i64, n: i64) -> i64 {
    var d = Dice.new(seed)
    var data = Bytes.with_capacity(n)
    var counts = Vec[i64].zeroed(256)
    for _ in 0..n {
        let b = (d.roll() & d.roll()) >> 28
        data.push(b)
        counts[b] += 1
    }
    var pool = Vec[HNode].with_capacity(512)
    var active = Vec[i64].with_capacity(256)
    for i in 0..256 {
        if counts[i] > 0 {
            active.push(pool.len())
            pool.push(HNode { count: counts[i], id: i, left: -1, right: -1 })
        }
    }
    var made: i64 = 256
    while active.len() > 1 {
        let a = pop_min(pool, mut active)
        let b = pop_min(pool, mut active)
        active.push(pool.len())
        pool.push(HNode { count: pool[a].count + pool[b].count, id: made, left: a, right: b })
        made += 1
    }
    let root = active[0]
    var cb = Vec[i64].zeroed(256)
    var cs = Vec[i64].zeroed(256)
    build_codes(pool, root, 0, 0, mut cb, mut cs)

    var packed = Bytes.with_capacity(n)
    var hold: i64 = 0
    var held: i64 = 0
    var total: i64 = 0
    for i in 0..n {
        let b = data[i]
        let sz = cs[b]
        hold = (hold << sz) | cb[b]
        held += sz
        total += sz
        while held >= 8 {
            held -= 8
            packed.push((hold >> held) & 255)
            hold &= (1 << held) - 1
        }
    }
    if held > 0 { packed.push((hold << (8 - held)) & 255) }

    var unpacked = Bytes.with_capacity(n)
    var cur = root
    for i in 0..total {
        let bit = (packed[i >> 3] >> (7 - (i & 7))) & 1
        let child = if bit != 0 { pool[cur].right } else { pool[cur].left }
        if pool[child].left < 0 { unpacked.push(pool[child].id); cur = root } else { cur = child }
    }
    if unpacked.eq(data) { (fnv_bytes(packed) ^ total) & MASK } else { 0 }
}
