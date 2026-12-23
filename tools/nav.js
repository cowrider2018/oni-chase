#!/usr/bin/env node
// The oni's way through the level (cold path; nothing here runs in play).
//
//   node tools/nav.js        game/GAME.BAS -> game/NAV.BAS
//   node tools/nav.js test   the oni, in the real game, from every foothold
//                            to the goal: none may fall or stall
//
// The hero and the oni move by one body (MAIN.BAS 1100, the oni through
// 2150), so a run of keys that takes the hero from one foothold to another
// takes the oni there too. For every foothold drawn (a cell top with two
// empty cells over it) this searches, from standing at its own spot (the
// middle of the cell, pushed clear of walls), the keys to each foothold
// next to it: the first a run of keys stands on, the hero never falling.
// Where a dead tree stands over a gap (the oni cannot swing) or at a log gap
// (MAIN.BAS 2600: the oni leaps it and throws logs back over it) the way
// over is a leap at a fixed speed across, its jump as high as the cells
// over it let it. Then each foothold's way to the goal, the shortest in
// ticks: the first step of it is written for that foothold, with how far it
// is from the goal. NAV.BAS also holds the land it was made from, so check
// can tell when it is out of date.

'use strict';
const fs = require('fs');
const path = require('path');
const crypto = require('crypto');
const B = require('./basic');
const bot = require('./bot');

const ROOT = path.join(__dirname, '..');
const NAV = path.join(ROOT, 'game', 'NAV.BAS');
const FIRST_LINE = 30000;
const MOVES = bot.MOVES.filter((mv) => !mv.ground && !mv.tree);   // the oni has no S, no U
const MAX_TICKS = 120;   // the longest run of keys searched
const DROP = 120;        // rows under where a run starts that it may fall to

// ----- the machine -----
function machine(withOni) {
  let src = bot.source();
  // the test: the oni plays, and takes the hero as nearer the goal than it
  // can ever be (2016), so it never waits and runs on to the goal
  if (withOni) src = src.replace(/^540 REM\r?$/m, '540 GOSUB 2000').replace(/^2016 .*$/m, '2016 LET H3 = -1E9');
  // no NAV.BAS built in yet: an empty one (the oni's way is what this makes)
  if (!/^30000 /m.test(src)) src += '30000 REM\r\n30001 DATA 0,0\r\n';
  const m = B.create(src, { random: () => 0.5 });
  bot.start(m);
  return m;
}

// ----- the land -----
function land(m) {
  const v = m.v, L = m.a['L$'].data;
  const W = v.W6, rows = v.D7 + 1, D6 = v.D6;
  const kind = (r, c) => (r < 0 || r >= rows || c < 0 || c >= W ? '0' : L[r][c % 128]);
  const ids = new Map(), nodes = [];
  for (let r = 0; r < rows; r++)
    for (let c = 0; c < W; c++)
      if (kind(r, c) !== '0' && kind(r - 1, c) === '0' && kind(r - 2, c) === '0') {
        ids.set(r * 1000 + c, nodes.length);
        nodes.push({ r, c, Y: 8 * (D6 - r) });
      }
  const at = (r, c) => (ids.has(r * 1000 + c) ? ids.get(r * 1000 + c) : -1);
  // where a body stands, as MAIN.BAS 2190 finds it: the cell under its
  // middle, else under its left foot, else its right
  const locate = (x, Y) => {
    const rf = D6 - Y / 8, r = Math.round(rf);
    if (Math.abs(rf - r) > 1e-6) return -1;
    for (const dx of [0, -12, 12]) {
      const n = at(r, Math.floor((x + dx) / 16));
      if (n >= 0) return n;
    }
    return -1;
  };
  return { W, rows, D6, kind, nodes, at, locate };
}

// What NAV.BAS was made from: the land (ART.BAS 9800-9989) and the body
// (MAIN.BAS 1100-1499 and 1900-1999); check tells it is out of date by it.
function signature() {
  const pick = (file, ok) => fs.readFileSync(path.join(ROOT, 'game', file), 'utf8').split(/\r?\n/)
    .filter((l) => { const n = parseInt(l, 10); return ok(n); }).join('\n');
  const text = pick('ART.BAS', (n) => n >= 9800 && n <= 9989) + '|' +
    pick('MAIN.BAS', (n) => (n >= 1100 && n <= 1499) || (n >= 1900 && n <= 1999));
  return crypto.createHash('sha1').update(text).digest('hex').slice(0, 12);
}
// The signature NAV.BAS was made with, '' when there is none.
function madeWith() {
  if (!fs.existsSync(NAV)) return '';
  const m = /made from ([0-9a-f]+)/.exec(fs.readFileSync(NAV, 'utf8'));
  return m ? m[1] : '';
}

// ----- a step of keys from a state (as bot.js steps) -----
function keysOf(mv) { return { hold: mv.hold, tap: mv.tap }; }
function step(m, s, mv, fine) {
  bot.load(m, s);
  const n = fine && bot.canKick(s.v) ? 1 : bot.STEP;
  const out = { fell: false, goal: false, ticks: 0 };
  for (let t = 0; t < n; t++) {
    const keys = mv.hold ? [mv.hold] : [];
    if (t === 0 && mv.tap) keys.push(mv.tap);
    bot.tick(m, keys);
    out.ticks++;
    if (m.v.H === 36) { out.fell = true; break; }
    if (m.v.W === 2) { out.goal = true; break; }
  }
  out.state = bot.save(m);
  return out;
}

// The keys of a run, a letter a tick: a none, c A, e D; one more with the
// jump pressed (b, d, f).
function letters(moves) {
  let s = '';
  for (const p of moves) {
    const dir = p.mv.hold === 'A' ? 1 : p.mv.hold === 'D' ? 2 : 0;
    for (let t = 0; t < p.ticks; t++) s += String.fromCharCode(97 + dir * 2 + (t === 0 && p.mv.tap ? 1 : 0));
  }
  return s;
}

// The hero standing still at world column x on row Y, from the state base.
function place(m, base, x, Y) {
  bot.load(m, base);
  const v = m.v;
  v.S8 = Math.max(0, Math.min(v.S2, x - 240));
  v.X = x - v.S8;
  v.Y = Y; v.G = 1; v.V = 0; v.U2 = 0; v.Q1 = 0; v.Q2 = 0; v.U5 = 0; v.F2 = 0; v.A = 0; v.U3 = 0; v.H = 0;
  v.U1 = 0;
  return bot.save(m);
}

// From standing at node n's spot: the first run of keys to stand on each
// other node (searched in time order, with 4-tick and with one-tick steps
// where a kick is possible, as bot.js).
function hops(m, nav, n) {
  const best = new Map();
  for (const fine of [false, true]) {
    const s0 = nav.spots[n].state;
    const seen = new Map([[bot.stateKey(s0.v, false), null]]);
    const queue = new Map([[0, [{ key: bot.stateKey(s0.v, false), s: s0 }]]]);
    let waiting = 1;
    for (let t = 0; waiting && t < MAX_TICKS; t++) {
      const layer = queue.get(t) || [];
      queue.delete(t);
      waiting -= layer.length;
      for (const node of layer) {
        const v = node.s.v;
        for (const mv of MOVES) {
          if (mv.jump && v.G === 0 && !v.U3 && !(v.U5 > 0)) continue;
          if (mv.name === '-' && v.G > 0) continue;
          const r = step(m, node.s, mv, fine);
          if (r.fell) continue;
          const at = t + r.ticks;
          if (at > MAX_TICKS) continue;
          const key = bot.stateKey(r.state.v, false);
          if (seen.has(key)) continue;
          seen.set(key, { from: node.key, mv, ticks: r.ticks });
          const w = r.state.v;
          if (w.G === 1) {
            const d = nav.land.locate(w.S8 + w.X, w.Y);
            if (d !== n) {
              // stands on another foothold (or on no foothold): the run ends
              if (d >= 0) {
                const cost = at + Math.abs(w.S8 + w.X - nav.spots[d].x) / 3.2;
                const old = best.get(d);
                if (!old || cost < old.cost) {
                  const moves = [];
                  for (let k = key; seen.get(k); k = seen.get(k).from) moves.push(seen.get(k));
                  moves.reverse();
                  best.set(d, { to: d, cost, keys: letters(moves), goal: r.goal });
                }
              }
              continue;
            }
          }
          if (r.goal) continue;
          if (w.Y < s0.v.Y - DROP) continue;
          if (!queue.has(at)) queue.set(at, []);
          queue.get(at).push({ key, s: r.state });
          waiting++;
        }
      }
    }
  }
  return [...best.values()];
}

// Leaps (the oni's only): from an edge of node n the way d, over a gap with
// a dead tree over it, or a log gap, to the first top in the next 12 cell
// columns (MAIN.BAS's old rules, 3100 and 3200).
function leaps(m, nav, n) {
  const L = nav.land, me = nav.spots[n], node = L.nodes[n], v0 = m.v;
  const out = [];
  for (const d of [-1, 1]) {
    if (L.kind(node.r, node.c + d) !== '0') continue;          // not an edge
    let tree = false;
    for (let i = 0; i < v0.I0; i++) {
      const tx = m.a.I2.data[i], ty = m.a.I3.data[i];
      if (tx === -9999) continue;
      const z = (tx - me.x) * d;
      if (z > 0 && z < 192 && Math.abs(ty - me.Y) <= 80) tree = true;
    }
    // the first top in the next 12 columns within 40 rows (tree) or 16 rows
    // (a log gap), with room over it
    // only the first top with room over it counts: a leap over to it, or none
    let target = -1, log = false, found = false;
    for (let k = 1; k <= 12 && !found; k++) {
      const c = node.c + d * k;
      for (let r = Math.max(0, node.r - 5); r < L.rows; r++) {
        if (L.kind(r, c) === '0') continue;
        const Y = 8 * (L.D6 - r);
        if (Y < me.Y - 40) break;
        const t = L.at(r, c);
        if (t >= 0) {
          const rise = Y - me.Y;
          if (Math.abs(rise) <= 16) {
            const T2 = (v0.J8 + Math.sqrt(v0.J8 * v0.J8 - 0.8 * rise)) / 0.4;
            const z4 = 16 * c + 8;
            if (Math.abs(z4 - 8 * d - me.x) - 8 > 0.95 * v0.P9 * T2) log = true;
          }
          if (tree || log) target = t;
          found = true;
        }
        break;
      }
    }
    if (target < 0) continue;
    const to = nav.spots[target];
    for (let v = v0.J8; v >= 2; v -= 0.5) {
      if (v * v / 0.8 < to.Y - me.Y + 4) break;
      let y = me.Y, vy = v, T = 0;
      do { vy -= v0.F7; if (vy < -6) vy = -6; y += vy; T++; } while (!(vy <= 0 && y <= to.Y) && T < 200);
      const u = (to.x - me.x) / T;
      bot.load(m, me.state);
      Object.assign(m.v, { V: v, G: 0, U2: u, Q2: T + 2, U5: 0 });
      let fell = false, t = 0;
      for (; t < 90; t++) {
        bot.tick(m, []);
        if (m.v.H === 36) { fell = true; break; }
        if (m.v.G === 1) break;
      }
      if (fell || m.v.G !== 1) continue;
      const got = L.locate(m.v.S8 + m.v.X, m.v.Y);
      if (got !== target) continue;
      const leap = { to: target, cost: log ? 1 : t + 1 + Math.abs(m.v.S8 + m.v.X - to.x) / 3.2, v, u, q: T + 2, log: log ? 1 : 0 };
      if (log) Object.assign(leap, { m5: d > 0 ? 16 * (node.c + 1) : 16 * node.c, m6: 16 * L.nodes[target].c + 8 - 8 * d, m7: to.Y, u6: d });
      out.push(leap);
      break;
    }
  }
  return out;
}

// Every foothold's spot: the middle of its cell, as the body is pushed clear
// of walls in a tick (else 6 to either side); ok if it stands there.
function spotsOf(m, L) {
  const base = bot.save(m);
  const spots = [];
  for (let n = 0; n < L.nodes.length; n++) {
    const nd = L.nodes[n];
    let spot = { ok: false };
    for (const dx of [8, 2, 14]) {
      const s = place(m, base, 16 * nd.c + dx, nd.Y);
      bot.load(m, s);
      bot.tick(m, []);
      const v = m.v;
      if (v.G === 1 && L.locate(v.S8 + v.X, v.Y) === n) { spot = { x: v.S8 + v.X, Y: v.Y, ok: true, state: bot.save(m) }; break; }
    }
    spots.push(spot);
  }
  bot.load(m, base);
  return spots;
}

// One worker's share of the footholds (n mod k = i): their ways out, as JSON.
function part(i, k) {
  const m = machine(false);
  const L = land(m);
  const nav = { land: L, spots: spotsOf(m, L) };
  const out = {};
  for (let n = i; n < L.nodes.length; n += k)
    out[n] = nav.spots[n].ok ? hops(m, nav, n).concat(leaps(m, nav, n)).filter((e) => nav.spots[e.to].ok) : [];
  process.stdout.write(JSON.stringify(out));
}

function make() {
  const m = machine(false);
  const L = land(m);
  const nav = { land: L, spots: spotsOf(m, L) };
  // the footholds' ways out, searched by as many workers as there are cores
  const k = Math.max(1, require('os').cpus().length);
  const t0 = Date.now();
  const kids = [];
  for (let i = 0; i < k; i++) kids.push(require('child_process').spawn(process.execPath, [__filename, '--part', i + '/' + k]));
  const edges = L.nodes.map(() => []);
  return Promise.all(kids.map((c) => new Promise((ok, no) => {
    let text = '';
    c.stdout.on('data', (d) => { text += d; });
    c.stderr.on('data', (d) => process.stderr.write(d));
    c.on('close', (code) => {
      if (code) return no(new Error('nav: a worker failed'));
      for (const [n, e] of Object.entries(JSON.parse(text))) edges[n] = e;
      ok();
    });
  }))).then(() => {
    process.stderr.write('ways out searched in ' + ((Date.now() - t0) / 1000).toFixed(0) + ' s by ' + k + ' workers\n');
    return finish(m, L, nav, edges);
  });
}

function finish(m, L, nav, edges) {
  // the goal: footholds under the flag
  const v = m.v;
  const dist = L.nodes.map(() => Infinity), next = L.nodes.map(() => null);
  for (let n = 0; n < L.nodes.length; n++) {
    const s = nav.spots[n];
    if (s.ok && s.Y === v.G9 && s.x + 12 >= v.G7 && s.x - 12 <= v.G8) dist[n] = 0;
  }
  for (let n = 0; n < L.nodes.length; n++) for (const e of edges[n]) if (e.goal && dist[n] > e.cost) { dist[n] = e.cost; next[n] = e; }
  // shortest ways to the goal (Bellman-Ford; the graph is small)
  for (let changed = true; changed;) {
    changed = false;
    for (let n = 0; n < L.nodes.length; n++)
      for (const e of edges[n])
        if (dist[e.to] + e.cost < dist[n] - 1e-9) { dist[n] = dist[e.to] + e.cost; next[n] = e; changed = true; }
  }
  return { m, L, nav, edges, dist, next };
}

function write(res) {
  const { L, nav, dist, next } = res;
  const out = [];
  let ln = FIRST_LINE;
  const line = (t) => out.push(ln++ + ' ' + t);
  line('REM NAV.BAS - made by node tools/nav.js, do not edit; made from ' + signature());
  line('DATA ' + L.nodes.length + ',' + L.rows);
  // each row: a letter a cell, the foothold there (CHR$(35 + its number)), else !
  for (let r = 0; r < L.rows; r++) {
    let s = '';
    for (let c = 0; c < L.W; c++) { const n = L.at(r, c); s += n >= 0 && nav.spots[n].ok ? String.fromCharCode(35 + n) : '!'; }
    line('DATA "' + s + '"');
  }
  ln = FIRST_LINE + 100;
  const num = (x) => String(Math.round(x * 1e6) / 1e6);
  for (let n = 0; n < L.nodes.length; n++) {
    const s = nav.spots[n], e = next[n];
    const d = Number.isFinite(dist[n]) ? Math.round(dist[n]) : 99999;
    let kind = 0, keys = '', lp = [0, 0, 0, 0, 0, 0, 0, 0];
    if (e && e.keys !== undefined) { kind = 1; keys = e.keys; }
    else if (e) { kind = 2; lp = [e.v, e.u, e.q, e.log, e.m5 || 0, e.m6 || 0, e.m7 || 0, e.u6 || 0]; }
    if (keys.length > 250) throw new Error('nav: a run of ' + keys.length + ' keys');
    line('DATA ' + [num(s.x), s.Y, d, kind].join(',') + ',"' + keys + '",' + lp.map(num).join(','));
  }
  fs.writeFileSync(NAV, out.join('\r\n') + '\r\n');
  // only footholds the hero or the oni can come to matter: those reached by
  // the ways out from the start's foothold and the oni's (the rest, such as
  // tops outside a closed cave, have no way and need none)
  const v = res.m.v;
  const reach = new Set(), todo = [];
  for (const [x, Y] of [[v.S0, v.S1], [v.S8 + v.O1, v.O2]]) {
    const n = L.locate(x, Y);
    if (n >= 0 && !reach.has(n)) { reach.add(n); todo.push(n); }
  }
  while (todo.length) {
    const n = todo.pop();
    for (const e of res.edges[n]) if (e.to !== undefined && !reach.has(e.to)) { reach.add(e.to); todo.push(e.to); }
  }
  const lost = L.nodes.filter((_, n) => reach.has(n) && !Number.isFinite(dist[n]));
  const away = L.nodes.filter((_, n) => !reach.has(n)).length;
  console.log('NAV.BAS: ' + L.nodes.length + ' footholds, ' + reach.size + ' reached from the start, ' +
    (reach.size - lost.length) + ' of them with a way to the goal (' + away + ' never reached)');
  if (!reach.size) { console.log('  the start stands on no foothold'); return 1; }
  for (const nd of lost) console.log('  no way to the goal from row ' + nd.r + ', cell ' + nd.c);
  return lost.length;
}

// ----- the test: the oni from every foothold to the goal -----
function test() {
  const m = machine(true);
  const L = land(m);
  const base = bot.save(m);
  const limit = 24 * 90;
  let bad = 0, worst = 0;
  for (let n = 0; n < L.nodes.length; n++) {
    bot.load(m, base);
    const v = m.v;
    const dist = m.a.D0.data[n];
    if (dist >= 99999) continue;
    // the oni stands at the foothold's own spot; acts and logs are off; the
    // hero is taken as past the goal (H3), so the oni runs on to it
    const x = m.a.U0.data[n], Y = m.a.Y4.data[n];
    v.O1 = x - v.S8; v.O2 = Y; v.R2 = 1; v.R1 = 0; v.U7 = 0; v.U8 = 0; v.U9 = 0; v.O7 = 0; v.K1 = 0;
    v.G3 = -1; v.O9 = 1e9; v.O8 = 0; v.M8 = 0; v.V3 = 0;
    let t = 0, ok = false, why = '';
    for (; t < limit; t++) {
      m.v.M8 = 0;   // the hero is taken as over every log gap: the oni does not wait for it there
      bot.tick(m, []);
      const w = m.v;
      if (w.S5 > 0) { why = 'fell at ' + Math.round(w.S8 + w.O1) + ',' + Math.round(w.O2); break; }
      if (w.R2 === 1 && w.G3 < 0) {
        const at = L.locate(w.S8 + w.O1, w.O2);
        if (at >= 0 && m.a.D0.data[at] === 0) { ok = true; break; }
      }
    }
    if (!ok) {
      bad++;
      const w = m.v;
      if (!why) why = 'stalled at ' + Math.round(w.S8 + w.O1) + ',' + Math.round(w.O2);
      console.log('  from row ' + L.nodes[n].r + ', cell ' + L.nodes[n].c + ': ' + why);
    }
    worst = Math.max(worst, t);
  }
  console.log('nav test: the oni from ' + L.nodes.length + ' footholds, ' + (bad ? bad + ' failed' : 'all reached the goal') +
    ' (the longest ' + (worst / 24).toFixed(1) + ' s)');
  return bad ? 1 : 0;
}

if (require.main === module) {
  if (process.argv[2] === 'test') process.exit(test());
  if (process.argv[2] === '--part') { const [i, k] = process.argv[3].split('/').map(Number); part(i, k); }
  else make().then((res) => process.exit(write(res) ? 1 : 0), (e) => { console.error(e.message); process.exit(1); });
}
module.exports = { make, write, test, land, signature, madeWith, machine, place, hops, leaps };
