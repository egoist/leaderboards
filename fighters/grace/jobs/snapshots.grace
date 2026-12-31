use jobs.kit.{Dice, MASK}

pub fn run(seed: i64, n: i64) -> i64 {
    var dice = Dice.new(seed)
    var keys = Vec[i64].with_capacity(n * 18)
    var kids = Vec[i64].with_capacity(n * 18)
    var versions = Vec[i64].with_capacity(n)
    var path = Vec[i64].with_capacity(64)
    var tree: i64 = 0
    keys.push(0)
    kids.push(0)
    for _ in 0..n {
        let key = dice.roll() >> 12
        var cur = tree
        var found = false
        path.clear()
        while cur > 0 {
            let k = keys[cur]
            if key == k {
                found = true
                break
            }
            let lr = kids[cur]
            if key < k {
                path.push(cur << 1)
                cur = lr >> 32
            } else {
                path.push((cur << 1) | 1)
                cur = lr & MASK
            }
        }
        if !found {
            var child = keys.len()
            keys.push(key)
            kids.push(0)
            var d = path.len() - 1
            while d >= 0 {
                let step = path[d]
                let old = step >> 1
                let lr = kids[old]
                let id = keys.len()
                keys.push(keys[old])
                kids.push(if (step & 1) == 0 { (child << 32) | (lr & MASK) } else { (lr & (MASK << 32)) | child })
                child = id
                d -= 1
            }
            tree = child
        }
        versions.push(tree)
    }
    var total: i64 = 0
    for _ in 0..n {
        var cur = versions[dice.roll() % n]
        let key = dice.roll() >> 12
        var last: i64 = 0
        while cur > 0 && last != key {
            last = keys[cur]
            let lr = kids[cur]
            cur = if key < last { lr >> 32 } else { lr & MASK }
        }
        total = (total * 31 + last) & MASK
    }
    total
}
