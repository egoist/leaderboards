use jobs.kit.{Dice, MASK}

fn step(grid: Bytes, mut next: Bytes, n: i64) {
    for y in 0..n {
        let ay = (if y == 0 { n - 1 } else { y - 1 }) * n
        let cy = y * n
        let by = (if y + 1 == n { 0 } else { y + 1 }) * n
        for x in 0..n {
            let lx = if x == 0 { n - 1 } else { x - 1 }
            let rx = if x + 1 == n { 0 } else { x + 1 }
            let near = grid[ay + lx] + grid[ay + x] + grid[ay + rx] +
                grid[cy + lx] + grid[cy + rx] + grid[by + lx] + grid[by + x] + grid[by + rx]
            next[cy + x] = if near == 3 || (near == 2 && grid[cy + x] != 0) { 1 } else { 0 }
        }
    }
}

pub fn run(seed: i64, size: i64, rounds: i64) -> i64 {
    var d = Dice.new(seed)
    let cells = size * size
    var a = Bytes.zeroed(cells)
    var b = Bytes.zeroed(cells)
    for i in 0..cells { if (d.roll() >> 30) == 0 { a[i] = 1 } }
    for r in 0..rounds {
        if (r & 1) == 0 { step(a, mut b, size) } else { step(b, mut a, size) }
    }
    var total: i64 = 0
    let odd = (rounds & 1) != 0
    for i in 0..cells { total = (total * 31 + if odd { b[i] } else { a[i] }) & MASK }
    total
}
