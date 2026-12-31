use std.str
use jobs.kit.{MASK}

const PROGRAM: str = "get 0 push 1664525 mul push 1013904223 add set 0 get 0 push 13 shr push 255 and set 2 get 2 load get 0 xor push 5 rot get 2 store get 1 get 2 load add set 1 get 3 push 4294967295 add set 3 get 3 jump 0 halt"

enum Op { Push, Get, Set, Load, Store, Add, Mul, Xor, And, Shr, Rot, Jump, Halt }

struct Inst { op: Op, arg: i64 }

fn assemble(text: str) -> Vec[Inst] {
    var code = Vec[Inst].with_capacity(48)
    let tokens = str.split(text, " ")
    for i in 0..tokens.len() {
        let tok = tokens.get(i)
        if str.len(tok) == 0 { continue }
        if tok[0] >= 48 && tok[0] <= 57 {
            code[code.len() - 1].arg = str.parse_i64_or(tok, 0)
        } else {
            let op = match tok {
                "push" => Op.Push, "get" => Op.Get, "set" => Op.Set,
                "load" => Op.Load, "store" => Op.Store, "add" => Op.Add,
                "mul" => Op.Mul, "xor" => Op.Xor, "and" => Op.And,
                "shr" => Op.Shr, "rot" => Op.Rot, "jump" => Op.Jump, _ => Op.Halt,
            }
            code.push(Inst { op: op, arg: 0 })
        }
    }
    code
}

fn execute(code: Vec[Inst], mut slots: Vec[i64]) -> i64 {
    var memory = Vec[i64].zeroed(256)
    var stack = Vec[i64].with_capacity(16)
    var at: i64 = 0
    while true {
        let inst = code[at]
        at += 1
        match inst.op {
            .Push => stack.push(inst.arg),
            .Get => stack.push(slots[inst.arg]),
            .Set => { slots[inst.arg] = stack.pop() }
            .Load => stack.push(memory[stack.pop()]),
            .Store => { let addr = stack.pop(); memory[addr] = stack.pop() }
            .Jump => { if stack.pop() != 0 { at = inst.arg } }
            .Halt => { return slots[1] }
            _ => {
                let b = stack.pop()
                let a = stack.pop()
                let res = match inst.op {
                    .Add => (a + b) & MASK,
                    .Mul => (a * b) & MASK,
                    .Xor => a ^ b,
                    .And => a & b,
                    .Rot => ((a << b) | (a >> (32 - b))) & MASK,
                    _ => a >> b,
                }
                stack.push(res)
            }
        }
    }
    0
}

pub fn run(seed: i64, loops: i64) -> i64 {
    var slots = Vec[i64].with_capacity(4)
    slots.push(seed & MASK); slots.push(0); slots.push(0); slots.push(loops & MASK)
    execute(assemble(PROGRAM), mut slots)
}
