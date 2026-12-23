// A bot plays all three levels with ordinary inputs, which proves each can be finished. Run: node web/test.js
const assert = require("node:assert");
const { Sim, enemyBox, DT, MOVER_W } = require("./sim.js");

// Full jump is about 3.5 tiles; a tap is much lower.
const apex = (ticks) => {
  const s = new Sim(0); let top = 0;
  for (let i = 0; i < 60; i++) { s.step({ jump: i < ticks }); top = Math.max(top, s.p.y - s.start.y); }
  return top;
};
assert(apex(60) > 3.3 && apex(60) < 3.8, `full jump ${apex(60)}`);
assert(apex(3) < 2, `tap jump ${apex(3)}`);

function bot(s, held) {
  const { x, y, floor, on, vy } = s.p, solid = [...s.ground, ...s.ledges];
  const at = (px, feet) => solid.some((g) => px >= g.x0 && px <= g.x1 && g.top <= feet + 0.1);
  const nearAt = (px) => solid.some((g) => px >= g.x0 && px <= g.x1 && Math.abs(g.top - y) <= 1);
  let right = true, jump = false;
  if (floor) {
    const edge = on ? x + 0.5 > on.x + MOVER_W : !at(x + 0.45, y) || (!nearAt(x + 0.45) && !at(x + 2, y));
    if (edge) {
      jump = right = (!on && at(x + 0.45, y)) || [2, 3, 4, 4.5].some((d) => at(x + d, y + 3))
        || (!on && s.movers.some((m) => m.x > x - 1.9 && m.x < x + 2.2));
    }
    if (!on && s.ground.some((g) => g.x0 > x && g.x0 < x + 1.25 && g.top > y + 0.1)) jump = true;
    if (s.spikes.some((k) => k.x0 > x && k.x0 < x + 1.4 && Math.abs(k.y0 - y) < 0.25)) jump = true;
  } else {
    jump = vy > 0;
    if (s.movers.some((m) => x > m.x + 1.5 && x < m.x + 4 && y > m.top - 0.1) && !at(x + 2, y)) right = false;
  }
  const foe = s.enemies.find((e) => {
    const b = enemyBox(e);
    return e.hp > 0 && e.x > x && e.x < x + 6.5 && Math.abs((b.y0 + b.y1) / 2 - y - 0.75) < 1.05;
  });
  if (foe && floor && !jump && s.slipper && foe.x < x + 2.8) right = false;
  return { right, jump, throw: !!foe && !s.slipper && !held.throw };
}

for (let i = 0; i < 3; i++) {
  const s = new Sim(i); let input = {}, falls = 0, hurt = 0, n = 0;
  for (; n < 60 * 120 && !s.done; n++) {
    input = bot(s, input);
    s.step(input);
    for (const [type, , y] of s.events.splice(0)) if (type === "hurt") y === 0 ? falls++ : hurt++;
  }
  console.log(`level ${i + 1}: ${s.done ? "finished" : "STUCK at " + s.p.x.toFixed(1)} in ${(n * DT).toFixed(1)} s, hits ${hurt}, falls ${falls}, pisos ${s.pisos}`);
  assert(s.done);
}
console.log("PASS");
