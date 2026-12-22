#!/usr/bin/env node
// Level-testing bots. They play the real game/GAME.BAS through the engine,
// only by pressing keys, a tick at a time; the rules stay in the BASIC.
//
//   node tools/bot.js explore   the test run: every foothold the hero can
//                               reach from the start (the land does not
//                               fall), and the footholds drawn in
//                               img/level.png that it cannot reach
//   node tools/bot.js escape    the escape: the fastest way from the start to
//                               the goal flag, with the land falling as in
//                               play; prints the time and the keys
//
// Both search the game in time order. A step is STEP ticks of the same keys
// (space, S and U pressed on its first tick only), to keep the search small;
// in the air where a jump does something (against a wall, or just off an
// edge) a step can be one tick, so no moment to kick off a wall is missed.
// Each bot searches twice, with those one-tick steps and without: states
// are merged by a coarse key, so each way finds some the other misses (the
// first state at a key is kept, not always the best one). The test run
// takes the footholds of both, the escape the faster way. The
// states after a step are told apart by a coarse key (where the hero is, how
// it moves, what it is doing), and a state already reached is not searched
// again. States are taken tick by tick, so the first to reach a place is
// the earliest.
//
// For the search the source is changed in two lines, only in memory: the oni
// does not play (line 540) and nothing is drawn (line 600 prints one
// character, so frames still end once a tick).

'use strict';
const fs = require('fs');
const path = require('path');
const B = require('./basic');

const ROOT = path.join(__dirname, '..');
const STEP = 4;          // ticks a step
const GRID = 8;          // columns told apart in a state key
const TICK = 24;         // ticks a second
const CELL = 16;         // columns a cell
// the world row standing on row r: the last row but one (D6) tops at row 0
const rowTop = (v, r) => 8 * (v.D6 - r);

// Keys of a step: held for the whole step, or pressed on its first tick.
// A jump in the air does something only against a wall (a kick) or just
// off an edge (coyote time), so it is tried only then.
const MOVES = [
  { name: '-', hold: '', tap: '' },
  { name: 'A', hold: 'A', tap: '' },
  { name: 'D', hold: 'D', tap: '' },
  { name: 'jump', hold: '', tap: ' ', jump: true },
  { name: 'A+jump', hold: 'A', tap: ' ', jump: true },
  { name: 'D+jump', hold: 'D', tap: ' ', jump: true },
  { name: 'S', hold: '', tap: 'S', ground: true },
  { name: 'U', hold: '', tap: 'U', tree: true },
];

function source() {
  let src = fs.readFileSync(path.join(ROOT, 'game/GAME.BAS'), 'utf8');
  const swap = (re, to) => {
    if (!re.test(src)) throw new Error('bot: GAME.BAS has no line ' + re.source + '; run node tools/cli.js build');
    src = src.replace(re, to);
  };
  swap(/^540 GOSUB 2000\r?$/m, '540 REM');
  swap(/^600 GOSUB 4000\r?$/m, '600 PRINT "*";');
  return src;
}

// ----- the machine, a tick at a time -----
// The arrays play changes (keys, logs, trees, the falling rows, swords); the
// rest are read only, or the drawing's, and are shared between states.
const LIVE = new Set(['K', 'M', 'L1', 'L2', 'L3', 'L4', 'L5', 'I2', 'I3', 'Y7', 'L$', 'V1']);
const SKIP = { has: (k) => !LIVE.has(k) };

function tick(m, keys) {
  for (const k of keys) m.press(k);
  let r;
  do r = m.run(1e6); while (r === 'budget');
  m.frames.length = 0;
  if (r === 'done') throw new Error('bot: the program ended');
}
function save(m) {
  const a = Object.create(null);
  for (const k in m.a) a[k] = SKIP.has(k) ? m.a[k] : { size: m.a[k].size, data: m.a[k].data.slice() };
  return {
    v: Object.assign(Object.create(null), m.v), a, pc: m.pc, dp: m.dp,
    forStack: m.forStack.map((e) => Object.assign({}, e)),
    subStack: m.subStack.slice(),
  };
}
function load(m, s) {
  m.v = Object.assign(Object.create(null), s.v);
  m.a = Object.create(null);
  for (const k in s.a) m.a[k] = SKIP.has(k) ? s.a[k] : { size: s.a[k].size, data: s.a[k].data.slice() };
  m.pc = s.pc; m.dp = s.dp;
  m.forStack = s.forStack.map((e) => Object.assign({}, e));
  m.subStack = s.subStack.slice();
  m.keys.length = 0;
}

// The start of a chase: the title waits for a key.
function start(m) {
  for (let i = 0; i < 200 && m.v.W !== 0; i++) tick(m, i % 2 ? ['P'] : []);
  if (m.v.W !== 0) throw new Error('bot: the chase did not start');
}

const wx = (v) => v.S8 + v.X;
// Footholds: standing on the land (not a log), the cells under the two feet
// (12 columns either side of the middle) whose top is under them.
function footholds(m) {
  const v = m.v;
  if (v.G !== 1) return [];
  const r = v.D6 - v.Y / 8;
  if (Math.abs(r - Math.round(r)) > 1e-6 || r < 0 || r > v.D7) return [];
  const row = m.a['L$'].data[Math.round(r)], out = [];
  for (const dx of [-12, 12]) {
    const c = Math.floor((wx(v) + dx) / CELL);
    if (c >= 0 && c < v.W6 && row[c % 128] !== '0' && !out.includes(c)) out.push(c + ',' + Math.round(v.Y));
  }
  return out;
}

function stateKey(v, withFall) {
  const f = withFall ? '|' + v.E9 : '';
  const x = Math.round(wx(v) / GRID);
  if (v.G > 0 && v.A !== 3) return 'g' + v.G + ',' + x + ',' + Math.round(v.Y) + f;
  let k = x + ',' + Math.round(v.Y / 4) + ',' + Math.round(v.V / 1.5) + ',' + v.A + ',' + v.F2;
  if (v.U5 > 0 || v.Q1 > 0) k += ',c';
  if (v.Q2 > 0) k += ',' + Math.round(v.U2 / 2);
  if (v.A === 3) k += ',' + Math.round(v.M3 / 2) + ',' + Math.round(v.M4 / 2) + ',' + v.F1;
  return k + f;
}

// One step from state s with move mv. Returns the state after it and what
// happened in it.
// Ticks of a step from state v: one where a jump in the air does something.
const canKick = (v) => v.G === 0 && (!!v.U3 || v.U5 > 0);
const stepTicks = (v, fine) => (fine && canKick(v) ? 1 : STEP);

function step(m, s, mv, fine) {
  load(m, s);
  const out = { feet: [], fell: false, goal: false, ticks: 0 };
  const n = stepTicks(s.v, fine);
  for (let t = 0; t < n; t++) {
    const keys = mv.hold ? [mv.hold] : [];
    if (t === 0 && mv.tap) keys.push(mv.tap);
    tick(m, keys);
    out.ticks++;
    const v = m.v;
    if (v.H === 36) { out.fell = true; break; }       // just fell and came back
    for (const f of footholds(m)) if (!out.feet.includes(f)) out.feet.push(f);
    if (v.W === 2) { out.goal = true; break; }
  }
  out.state = save(m);
  return out;
}

// ----- the search -----
function search(opts) {
  const m = B.create(source(), { random: () => 0.5 });
  start(m);
  if (!opts.fall) { m.v.E9 = m.v.D8; m.v.F3 = -1; }  // no area ever falls
  const first = save(m);
  const seen = new Map();                              // state key -> { from, move }
  const feet = new Map();                              // foothold -> state key, tick
  const k0 = stateKey(m.v, opts.fall);
  seen.set(k0, null);
  for (const f of footholds(m)) feet.set(f, { key: k0, at: 0 });
  // states waiting, by the tick they are at
  const queue = new Map([[0, [{ key: k0, s: first }]]]);
  let t = 0, goal = null, tried = 0, waiting = 1;
  const push = (at, node) => {
    if (!queue.has(at)) queue.set(at, []);
    queue.get(at).push(node);
    waiting++;
  };
  while (waiting && t < opts.maxTicks && !(goal && opts.stopAtGoal)) {
    const layer = queue.get(t) || [];
    queue.delete(t);
    waiting -= layer.length;
    for (const node of layer) {
      const v = node.s.v;
      for (const mv of MOVES) {
        if (mv.ground && v.G === 0) continue;
        if (mv.tree && v.Q8 !== 3) continue;
        if (mv.jump && v.G === 0 && !v.U3 && !(v.U5 > 0)) continue;
        if (mv.name === '-' && v.G > 0 && v.A === 0) continue;   // standing still gets nowhere
        tried++;
        const r = step(m, node.s, mv, opts.fine);
        if (r.fell) continue;
        const key = stateKey(r.state.v, opts.fall);
        if (seen.has(key)) continue;
        seen.set(key, { from: node.key, move: mv.name, ticks: r.ticks });
        for (const f of r.feet) if (!feet.has(f)) feet.set(f, { key, at: t + r.ticks });
        if (r.goal) {
          if (!goal) goal = { key, at: t + r.ticks };
          if (opts.stopAtGoal) break;
          continue;                                    // the chase is over there
        }
        push(t + r.ticks, { key, s: r.state });
      }
      if (goal && opts.stopAtGoal) break;
    }
    t++;
    if (opts.progress && t % STEP === 0) process.stderr.write('\r' + (t / TICK).toFixed(1) + ' s, ' + seen.size + ' states, ' + feet.size + ' footholds   ');
  }
  if (opts.progress) process.stderr.write('\n');
  return { seen, feet, goal, tried, start: first.v };
}

function route(seen, key) {
  const moves = [];
  for (let k = key; seen.get(k); k = seen.get(k).from) moves.push(seen.get(k));
  moves.reverse();
  // Runs of the same move, as "D x12" (a step is STEP ticks).
  const out = [];
  for (const mv of moves) {
    const last = out[out.length - 1];
    if (last && last.move === mv.move) { last.ticks += mv.ticks; last.n++; } else out.push({ move: mv.move, ticks: mv.ticks, n: 1 });
  }
  return out;
}

// The footholds drawn: the top of each cell with two empty cells above it
// (the hero is 15 rows high).
function drawn(L, width, rows) {
  const kind = (r, c) => (r < 0 || r >= rows || c < 0 || c >= width ? '0' : L[r][c % 128]);
  const out = [];
  for (let r = 0; r < rows; r++)
    for (let c = 0; c < width; c++)
      if (kind(r, c) !== '0' && kind(r - 1, c) === '0' && kind(r - 2, c) === '0') out.push([r, c]);
  return out;
}

function explore() {
  const res = search({ fall: false, maxTicks: 24 * 600, progress: true });
  const res2 = search({ fall: false, maxTicks: 24 * 600, progress: true, fine: true });
  for (const [f, at] of res2.feet) if (!res.feet.has(f)) res.feet.set(f, at);
  res.goal = res.goal || res2.goal;
  res.tried += res2.tried;
  for (const k of res2.seen.keys()) res.seen.set(k, null);
  const m = B.create(source(), { random: () => 0.5 });
  start(m);
  const L = m.a['L$'].data, width = m.v.W6;
  const want = drawn(L, width, m.v.D7 + 1);
  const miss = want.filter(([r, c]) => !res.feet.has(c + ',' + rowTop(m.v, r)));
  console.log('test run: ' + res.feet.size + ' footholds reached, ' + (want.length - miss.length) + ' of the ' + want.length +
    ' drawn (' + res.seen.size + ' states, ' + res.tried + ' steps tried)');
  console.log(res.goal ? 'the goal can be reached' : 'the goal cannot be reached');
  if (!miss.length) { console.log('every drawn foothold can be reached'); return res.goal ? 0 : 1; }
  console.log('not reached (row r is world row ' + rowTop(m.v, 0) + ' - 8r; columns are cells of 16):');
  const runs = [];
  for (const [r, c] of miss) {
    const last = runs[runs.length - 1];
    if (last && last.r === r && last.c1 === c - 1) last.c1 = c; else runs.push({ r, c0: c, c1: c });
  }
  for (const u of runs) console.log('  row ' + u.r + ' (Y ' + rowTop(m.v, u.r) + '), cells ' + (u.c0 === u.c1 ? u.c0 : u.c0 + '-' + u.c1));
  return 1;
}

function escape() {
  const a = search({ fall: true, stopAtGoal: true, maxTicks: 24 * 300, progress: true });
  const b = search({ fall: true, stopAtGoal: true, maxTicks: 24 * 300, progress: true, fine: true });
  const res = !a.goal || (b.goal && b.goal.at < a.goal.at) ? b : a;
  if (!res.goal) { console.log('escape: the goal was not reached (' + res.seen.size + ' states)'); return 1; }
  console.log('escape: the goal in ' + (res.goal.at / TICK).toFixed(2) + ' s (' + res.goal.at + ' ticks, ' + res.seen.size + ' states)');
  const r = route(res.seen, res.goal.key);
  let t = 0;
  for (const p of r) {
    console.log('  ' + (t / TICK).toFixed(2).padStart(6) + ' s  ' + p.move + (p.n > 1 ? ' x' + p.n : '') + ' (' + p.ticks + ' ticks)');
    t += p.ticks;
  }
  return 0;
}

if (require.main === module) {
  const cmd = process.argv[2];
  const run = { explore, escape }[cmd];
  if (!run) { console.log('usage: node tools/bot.js explore | escape'); process.exit(2); }
  process.exit(run());
}
module.exports = { search, drawn, source, tick, save, load, start, stateKey, MOVES, STEP, TICK, CELL, rowTop, canKick, footholds };
