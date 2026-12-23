// Bili ng Suka: level data and game rules. No rendering in here, so test.js can run it in Node.
// Level data is in tiles; rows count DOWN from the top (same data as ../levels.gd). The sim uses y UP: y = 17 - row.
// Player reach: about 3.5 tiles up and 5 across. Keep required gaps <= 4 and steps <= 3.
//   ground [x, width, top_row]   ledges [x, width, row] (one-way)   movers [x_from, x_to, row, period] (4 wide)
//   spikes [x, width, row]   coins [x, count, row]   enemies [kind, x, row, range]   parols/taho [x, row]
const LEVELS = [
	{
		name: "Barangay Maligaya", length: 128, goal: [122, 14],
		intro: ["Lola: \"Apo, bili ka ng suka!\"", "Dinner is adobo, and the vinegar just ran out."],
		ground: [[0,18,14],[21,12,14],[36,10,13],[50,8,14],[58,6,12],[78,16,14],[97,8,13],[108,20,14]],
		ledges: [[8,4,11],[13,4,8.5],[26,4,11],[40,4,10],[82,4,11],[87,4,8.5],[99,4,10]],
		movers: [[65,73,13,6.0]],
		spikes: [[27,2,14],[54,1,14],[90,2,14]],
		coins: [[8.5,4,10],[13.5,4,7.5],[18.5,3,11],[26.5,4,10],[40.5,4,9],[46.5,4,10],[59,5,11],[68,5,10],[82.5,4,10],[87.5,4,7.5],[94,3,10],[99.5,4,9],[105,3,10],[111,6,13]],
		enemies: [["manok",14,14,2.5],["manok",42,13,2.5],["ipis",47.5,9.5,2],["ipis",71,9,3],["manok",84,14,3],["ipis",95.5,10,2],["manok",101,13,3]],
		parols: [[51.5,14],[79.5,14]], taho: [[88.5,7.8]],
		signs: [[3,14,"A / D or arrows: run"],[8,14,"SPACE: jump (hold = higher)"],[22.5,14,"J or X: throw tsinelas!"],[60,12,"Wait for the jeepney"]],
	},
	{
		name: "Rice Terraces", length: 142, goal: [136, 14],
		intro: ["Aling Nena: \"Ay, ubos na ang suka!\"", "Sold out. Try the store past the rice terraces."],
		ground: [[0,12,14],[12,6,12],[18,6,10],[24,5,8],[32,6,9],[41,6,11],[47,5,14],[67,8,13],[75,6,11],[81,6,9],[90,5,9],[109,8,12],[120,6,12],[126,16,14]],
		ledges: [[4,3,11],[33,3,6],[68,4,10],[111,4,9]],
		movers: [[53,62,13,6.5],[96,104,10.5,6.0]],
		spikes: [[34,2,9],[71,2,13],[113,1,12]],
		coins: [[4.5,3,10],[13,4,11],[19,4,9],[25,3,7],[29,3,6],[33.5,3,5],[38,3,7.5],[55,8,10],[68.5,4,9],[76,4,10],[82,4,8],[87,3,6.5],[98,7,7.5],[111.5,4,8],[117,3,9],[127,5,13]],
		enemies: [["duwende",8,14,3],["duwende",21,10,2],["ipis",30.5,6,1.5],["duwende",44,11,2],["ipis",59,8,3],["duwende",78,11,2],["ipis",88.5,6,2],["duwende",92.5,9,1.5],["ipis",102,7,3],["duwende",123,12,2]],
		parols: [[49,14],[91,9],[110,12]], taho: [[34.5,5.3]],
		signs: [[2,14,"Tabi-tabi po... mind the duwende"],[48,14,"The kalabaw goes your way"]],
	},
	{
		name: "Balete Forest", length: 163, goal: [156, 14],
		intro: ["Got the suka! But now it is dark...", "The shortcut home runs through the balete forest."],
		ground: [[0,14,14],[17,4,13],[24,4,12],[31,3,11],[37,12,13],[71,10,14],[95,8,13],[103,5,10],[108,5,7],[116,3,8],[122,4,10],[129,6,13],[147,16,14]],
		ledges: [[41,4,10],[52,3,12],[58,3,10],[64,3,11],[74,4,11],[97,3,10]],
		movers: [[82,90,13.5,6.0],[136,142,13.5,5.0]],
		spikes: [[42,2,13],[76,2,14],[99,1,13],[131.5,1,13]],
		coins: [[14.5,2,11],[21.5,2,10],[28.5,2,9],[41.5,4,9],[52.5,2,11],[58.5,2,9],[64.5,2,10],[74.5,4,10],[84,7,10.5],[104,3,9],[109,3,6],[113.5,2,5],[119.5,2,6],[126,3,8],[137,6,10.5],[148,5,13]],
		enemies: [["tiyanak",9,14,3],["tiyanak",26,12,1.2],["tiyanak",46,13,2],["manananggal",61,7,3],["tiyanak",79,14,1.2],["manananggal",89,9,3],["tiyanak",101.3,13,1],["tiyanak",110.5,7,1.5],["manananggal",125,6,3],["manananggal",141,9,2],["tiyanak",151,14,2]],
		parols: [[38,13],[72,14],[96,13],[129.7,13]], taho: [[43,9.3],[98.5,9.3]],
		signs: [[2,14,"Manananggal take two hits"]],
	},
]
const ENDING = ["Lola: \"Apo... toyo ang sabi ko, hindi suka!\"", "(She says she asked for soy sauce.)"]

const DT = 1 / 60, SPEED = 8, ACCEL = 94, RISE_G = 54, FALL_G = 94, JUMP_V = 19.875, MAX_FALL = 21.9;
const COYOTE = 6, BUFFER = 7, NEVER = -1e6, HALF = 0.31, TALL = 1.375, MOVER_W = 4;
const clamp = (v, a, b) => Math.max(a, Math.min(b, v));
const toward = (v, to, d) => (v < to ? Math.min(v + d, to) : Math.max(v - d, to));
const hits = (a, b) => a.x0 < b.x1 && a.x1 > b.x0 && a.y0 < b.y1 && a.y1 > b.y0;
const flies = (e) => e.kind === "ipis" || e.kind === "manananggal";

function enemyBox(e) {
  if (e.kind === "ipis") return { x0: e.x - 0.41, x1: e.x + 0.41, y0: e.y - 0.28, y1: e.y + 0.28 };
  if (e.kind === "manananggal") return { x0: e.x - 0.56, x1: e.x + 0.56, y0: e.y - 0.5, y1: e.y + 0.62 };
  return { x0: e.x - 0.38, x1: e.x + 0.38, y0: e.y, y1: e.y + 0.88 };
}

class Sim {
  constructor(index) {
    const d = LEVELS[index], y = (row) => 17 - row;
    this.index = index;
    this.length = d.length;
    this.ground = d.ground.map(([x, w, r]) => ({ x0: x, x1: x + w, top: y(r) }));
    this.ledges = d.ledges.map(([x, w, r]) => ({ x0: x, x1: x + w, top: y(r) }));
    this.movers = d.movers.map(([a, b, r, period]) => ({ a, b, top: y(r), period, x: a, px: a, v: 0 }));
    this.spikes = d.spikes.map(([x, w, r]) => ({ x0: x + 0.15, x1: x + w - 0.15, y0: y(r), y1: y(r) + 0.44 }));
    this.coins = d.coins.flatMap(([x, n, r]) => Array.from({ length: n }, (_, i) => ({ x: x + i, y: y(r), got: false })));
    this.tahos = d.taho.map(([x, r]) => ({ x, y: y(r), got: false }));
    this.parols = d.parols.map(([x, r]) => ({ x, y: y(r) }));
    this.enemies = d.enemies.map(([kind, x, r, reach]) => ({
      kind, hx: x, hy: y(r), x, y: y(r), px: x, py: y(r), reach, dir: -1, t: (x * 0.41) % 6.28, hp: kind === "manananggal" ? 2 : 1, flash: 0, vy: 0,
    }));
    this.goal = { x: d.goal[0], y: y(d.goal[1]) };
    this.start = { x: 2, y: this.ground[0].top };
    this.p = { ...this.start, px: 2, py: this.start.y, vx: 0, vy: 0, hp: 3, face: 1, safe: 0, floor: true, on: null, ground: NEVER, press: NEVER };
    this.slipper = null;
    this.parol = -1;
    this.pisos = 0;      // change since the caller last read it
    this.tick = 0;
    this.done = false;
    this.last = {};
    this.events = [];    // [type, x, y] for sound and effects; the caller empties it
  }

  emit(type, x = this.p.x, y = this.p.y + 0.7) { this.events.push([type, x, y]); }
  body() { const p = this.p; return { x0: p.x - HALF, x1: p.x + HALF, y0: p.y, y1: p.y + TALL }; }

  // input: { left, right, jump, throw } held states; edges are worked out here.
  step(input) {
    const pressed = (k) => input[k] && !this.last[k];
    const released = (k) => !input[k] && this.last[k];
    this.tick++;
    for (const o of [this.p, ...this.enemies, ...this.movers, this.slipper]) if (o) { o.px = o.x; o.py = o.y; }
    for (const m of this.movers) {
      m.x = m.a + (m.b - m.a) * (0.5 - 0.5 * Math.cos((2 * Math.PI * this.tick * DT) / m.period));
      m.v = (m.x - m.px) / DT;
    }
    this.movePlayer(input, pressed, released);
    this.moveSlipper(pressed("throw"));
    this.enemies.forEach((e) => this.moveEnemy(e));
    if (!this.done) this.rules();
    this.last = { ...input };
  }

  movePlayer(input, pressed, released) {
    const p = this.p, dir = (input.right ? 1 : 0) - (input.left ? 1 : 0);
    p.safe = Math.max(0, p.safe - 1);
    if (dir) p.face = dir;
    p.vx = toward(p.vx, dir * SPEED, ACCEL * (p.floor ? 1 : 0.65) * DT);
    if (p.floor) p.ground = this.tick;
    if (pressed("jump")) p.press = this.tick;
    if (this.tick - p.press <= BUFFER && this.tick - p.ground <= COYOTE) {
      p.vy = input.jump ? JUMP_V : JUMP_V * 0.5;
      if (p.on) p.vx += p.on.v;
      p.press = p.ground = NEVER;
      p.floor = false; p.on = null;
      this.emit("jump", p.x, p.y);
    }
    if (released("jump") && p.vy > 0) p.vy *= 0.5;
    p.vy = Math.max(p.vy - (p.vy > 0 ? RISE_G : FALL_G) * DT, -MAX_FALL);

    p.x = clamp(p.x + p.vx * DT + (p.on ? p.on.x - p.on.px : 0), HALF, this.length - HALF);
    for (const g of this.ground) {
      if (p.y < g.top - 0.01 && p.x + HALF > g.x0 && p.x - HALF < g.x1) {
        p.x = p.px < (g.x0 + g.x1) / 2 ? g.x0 - HALF : g.x1 + HALF;
        p.vx = 0;
      }
    }
    const from = p.y, falling = p.vy <= 0, was = p.floor;
    p.y += p.vy * DT;
    p.floor = false; p.on = null;
    if (!falling) return;
    const land = (top, x0, x1, mover) => {
      if (from >= top - 0.01 && p.y <= top && p.x + HALF > x0 && p.x - HALF < x1) { p.y = top; p.floor = true; p.on = mover; }
    };
    for (const s of this.ground) land(s.top, s.x0, s.x1, null);
    for (const s of this.ledges) land(s.top, s.x0, s.x1, null);
    for (const m of this.movers) land(m.top, m.x, m.x + MOVER_W, m);
    if (p.floor) { if (!was && p.vy < -6) this.emit("land", p.x, p.y); p.vy = 0; }
  }

  moveSlipper(thrown) {
    const p = this.p;
    if (thrown && !this.slipper) {
      const x = p.x + p.face * 0.3, y = p.y + 0.75;
      this.slipper = { x, y, px: x, py: y, dir: p.face, age: 0, struck: [] };
      this.emit("throw");
    }
    const s = this.slipper;
    if (!s) return;
    s.age += DT;
    if (s.age < 0.38) { s.x += s.dir * 17.5 * DT; return; }
    const dx = p.x - s.x, dy = p.y + 0.7 - s.y, far = Math.hypot(dx, dy), go = 22 * DT;
    if (far < go + 0.4) { this.slipper = null; return; }
    s.x += (dx / far) * go; s.y += (dy / far) * go;
  }

  moveEnemy(e) {
    e.t += DT;
    e.flash = Math.max(0, e.flash - DT);
    if (e.hp <= 0) { e.vy -= 44 * DT; e.y += e.vy * DT; return; }
    if (flies(e)) {
      e.x = e.hx + Math.sin(e.t * 1.3) * e.reach;
      e.dir = Math.cos(e.t * 1.3) >= 0 ? 1 : -1;
      const near = e.kind === "manananggal" && Math.abs(this.p.x - e.x) < 8;
      const y = near ? clamp(this.p.y + 0.9, e.hy - 2.8, e.hy + 1.25) : e.hy;
      e.y = toward(e.y, y + Math.sin(e.t * 4) * 0.37, 2.8 * DT);
      return;
    }
    e.x += e.dir * (e.kind === "tiyanak" ? 3 : 1.9) * DT;
    if (Math.abs(e.x - e.hx) > e.reach) { e.x = clamp(e.x, e.hx - e.reach, e.hx + e.reach); e.dir *= -1; }
    if (e.kind === "tiyanak") e.y = e.hy + Math.abs(Math.sin(e.t * 4)) * 0.8;
  }

  strike(e) {
    e.hp--; e.flash = 0.15;
    if (e.hp <= 0) e.vy = 8;
    this.emit("hit", e.x, e.y + (flies(e) ? 0 : 0.45));
  }

  hurt(fromX) {
    const p = this.p;
    if (p.safe) return;
    p.hp--; p.safe = 80; p.vx = p.x >= fromX ? 7 : -7; p.vy = 10; p.floor = false; p.on = null;
    this.emit("hurt");
  }

  respawn() {
    const p = this.p, at = this.parol >= 0 ? this.parols[this.parol] : this.start;
    Object.assign(p, { x: at.x, y: at.y, px: at.x, py: at.y, vx: 0, vy: 0, safe: 80, floor: true, on: null, press: NEVER });
    if (p.hp <= 0) { p.hp = 3; this.pisos -= 10; }
  }

  rules() {
    const p = this.p, b = this.body();
    const near = (o, r) => o.x > b.x0 - r && o.x < b.x1 + r && o.y > b.y0 - r && o.y < b.y1 + r;
    for (const c of this.coins) if (!c.got && near(c, 0.3)) { c.got = true; this.pisos++; this.emit("coin", c.x, c.y); }
    for (const h of this.tahos) if (!h.got && p.hp < 3 && near(h, 0.25)) { h.got = true; p.hp++; this.emit("heal", h.x, h.y); }
    this.parols.forEach((o, i) => {
      if (i > this.parol && near({ x: o.x, y: o.y + 0.6 }, 0)) { this.parol = i; this.emit("check", o.x, o.y + 2.5); }
    });
    for (const e of this.enemies) {
      if (e.hp <= 0) continue;
      const box = enemyBox(e), s = this.slipper;
      if (s && !s.struck.includes(e) && hits(box, { x0: s.x - 0.38, x1: s.x + 0.38, y0: s.y - 0.38, y1: s.y + 0.38 })) {
        s.struck.push(e); this.strike(e);
      } else if (hits(b, box)) {
        if (p.vy < -2 && p.y > box.y0 + (box.y1 - box.y0) * 0.4) { this.strike(e); p.vy = JUMP_V * (this.last.jump ? 0.95 : 0.6); }
        else this.hurt(e.x);
      }
    }
    for (const s of this.spikes) if (hits(b, s)) this.hurt((s.x0 + s.x1) / 2);
    if (p.y < -2) { p.hp--; this.emit("hurt", p.x, 0); this.respawn(); }
    else if (p.hp <= 0) this.respawn();
    if (p.floor && Math.abs(p.x - this.goal.x) < 1.2) { this.done = true; this.emit("win"); }
  }
}

if (typeof module !== "undefined") module.exports = { Sim, LEVELS, enemyBox, DT, MOVER_W };
