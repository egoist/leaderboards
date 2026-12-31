use jobs.kit.{MASK}

enum Tree {
    Leaf(i64),
    Node(i64, Tree, Tree),
}

fn build(depth: i64, x: i64) -> Tree {
    if depth == 0 {
        return Tree.Leaf(x)
    }
    let nx = (x * 1664525 + 1013904223) & MASK
    Tree.Node(x, build(depth - 1, nx), build(depth - 1, (nx + 1) & MASK))
}

fn sum_tree(t: Tree) -> i64 {
    match t {
        .Leaf(v) => v,
        .Node(v, l, r) => (((sum_tree(l) * 31) ^ sum_tree(r)) + v) & MASK,
    }
}

pub fn run(seed: i64, depth: i64, rounds: i64) -> i64 {
    var result: i64 = 0
    with Arena.new() {
        let kept = build(depth, seed & MASK)
        var total: i64 = 0
        for r in 0..rounds {
            var s: i64 = 0
            with Arena.new() {
                s = sum_tree(build(depth, (seed + r) & MASK))
            }
            total = (total * 33 + s) & MASK
        }
        result = (total ^ sum_tree(kept)) & MASK
    }
    result
}
