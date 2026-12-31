use std.json.{JsonBuilder, JsonDoc}
use jobs.kit.{Dice, MASK}

fn push_tag(mut dice: Dice, mut jb: JsonBuilder) {
    let tag = dice.word()
    jb.push_str(tag)
}

fn push_person(mut dice: Dice, mut jb: JsonBuilder, id: i64) {
    jb.begin_obj()
    jb.kv_i64("id", id)
    let name = dice.word()
    jb.kv_str("name", name)
    jb.kv_i64("score", dice.roll() >> 12)
    jb.kv_bool("good", (dice.roll() >> 31) == 1)
    jb.key("tags")
    jb.begin_arr()
    let ntags = dice.roll() >> 30
    for _ in 0..ntags {
        push_tag(mut dice, mut jb)
    }
    jb.end_arr()
    jb.end_obj()
}

pub fn run(seed: i64, n: i64) -> i64 {
    var dice = Dice.new(seed)
    var jb = JsonBuilder.with_capacity(n * 80)
    jb.begin_arr()
    for i in 0..n {
        push_person(mut dice, mut jb, i)
    }
    jb.end_arr()
    let text = jb.finish()
    let doc = JsonDoc.parse(text)
    let end = doc.node_end(0)
    var idx: i64 = 1
    var total: i64 = 0
    while idx < end {
        let id = doc.obj_get_i64(idx, "id")
        let name_len = doc.node_str_len(doc.obj_find(idx, "name"))
        let tags = doc.node_len(doc.obj_find(idx, "tags"))
        total = (total * 31 + id + name_len + tags) & MASK
        if doc.obj_get_bool(idx, "good") {
            total = (total + doc.obj_get_i64(idx, "score")) & MASK
        }
        idx = doc.node_next(idx)
    }
    total
}
