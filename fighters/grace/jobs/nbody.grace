use std.math
use jobs.kit.{Dice, MASK}

struct Body { x: f64, y: f64, z: f64, vx: f64, vy: f64, vz: f64, mass: f64 }

pub fn run(seed: i64, steps: i64) -> i64 {
    var d = Dice.new(seed)
    let sun = 4.0 * math.PI * math.PI
    var bodies = Vec[Body].with_capacity(5)
    bodies.push(Body { x: 0.0, y: 0.0, z: 0.0, vx: 0.0, vy: 0.0, vz: 0.0, mass: sun })
    for i in 1..5 {
        let far = (3 * i) as f64 + ((d.roll() >> 24) as f64) / 256.0
        bodies.push(Body { x: far, y: 0.0, z: far / 16.0, vx: 0.0, vy: math.sqrt(sun / far), vz: 0.0, mass: sun / ((1000 * i) as f64) })
    }
    for _ in 0..steps {
        for i in 0..5 {
            for j in (i + 1)..5 {
                let a = bodies[i]
                let b = bodies[j]
                let dx = a.x - b.x
                let dy = a.y - b.y
                let dz = a.z - b.z
                let near = dx * dx + dy * dy + dz * dz
                let pull = 0.01 / (near * math.sqrt(near))
                let p = b.mass * pull
                let q = a.mass * pull
                bodies[i].vx -= dx * p; bodies[i].vy -= dy * p; bodies[i].vz -= dz * p
                bodies[j].vx += dx * q; bodies[j].vy += dy * q; bodies[j].vz += dz * q
            }
        }
        for i in 0..5 {
            bodies[i].x += bodies[i].vx * 0.01
            bodies[i].y += bodies[i].vy * 0.01
            bodies[i].z += bodies[i].vz * 0.01
        }
    }
    var energy: f64 = 0.0
    for i in 0..5 {
        let b = bodies[i]
        energy += b.mass * (b.vx * b.vx + b.vy * b.vy + b.vz * b.vz) / 2.0
        for j in (i + 1)..5 {
            let o = bodies[j]
            let dx = b.x - o.x; let dy = b.y - o.y; let dz = b.z - o.z
            energy -= b.mass * o.mass / math.sqrt(dx * dx + dy * dy + dz * dz)
        }
    }
    ((math.fabs(energy) * 10000000.0 + 0.5) as i64) & MASK
}
