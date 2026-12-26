#!/usr/bin/env node
/*
 * The pictures for the pages the game is shown on, made from the game itself.
 *
 *   node tools/pictures.js cover           itch.io cover, YouTube cover, icon -> docs/images/
 *   node tools/pictures.js shots [seeds]   plays the game and keeps the best frames -> dist/shots/
 *
 * The covers and the icon come out the same every time. For the shots a bot
 * plays many chases (40 unless told) and keeps up to four frames of each kind; pick
 * one by eye and copy it to docs/images/ under its name (shot-1-log.png ...).
 */
'use strict';
const fs = require('fs');
const path = require('path');
const vm = require('vm');
const { Worker, isMainThread, parentPort, workerData } = require('worker_threads');
const B = require('./basic.js');
const { readPng, writePng } = require('./png.js');

const ROOT = path.join(__dirname, '..');
const OUT = path.join(ROOT, 'docs', 'images');
const SHOTS = path.join(ROOT, 'dist', 'shots');
const Ink = vm.runInNewContext(fs.readFileSync(path.join(ROOT, 'web', 'ink.js'), 'utf8') + ';Ink');
const PAPER = Ink.PAPER, HILL = Ink.BLOCKS.j, LINE = Ink.BLOCKS.l;
const source = () => fs.readFileSync(path.join(ROOT, 'game', 'ONICHASE.BAS'), 'utf8');

function seeded(seed) {
  let s = seed >>> 0;
  return () => { s = (Math.imul(s, 1103515245) + 12345) >>> 0; return (s >>> 8) / 16777216; };
}

function frame(m) {
  let r;
  do r = m.run(1e6); while (r === 'budget');
  if (r === 'done') throw new Error('the program ended');
  return m.takeFrame();
}

// A frame of the game as rows of colours, a cell each.
const colours = (f) => Array.from({ length: f.height }, (_, y) =>
  Array.from({ length: f.cols }, (_, x) => Ink.BLOCKS[String.fromCharCode(f.chars[y * f.cols + x])] || PAPER));

// ---- covers and icon. A cell here is a pixel of the pictures: 2 columns by
// 1 row of the game, 5 wide to 6 high.

// The title's letters, 14 by 17 cells.
const LW = 14, LH = 17, UP = 5, BAR = 4;   // UP, BAR: how thick uprights and bars are
function letter(rects, cut = '') {
  const g = Array.from({ length: LH }, () => Array(LW).fill(false));
  for (const [x, y, w, h] of rects) for (let r = y; r < y + h; r++) g[r].fill(true, x, x + w);
  for (const k of cut) {                   // corners off: 0 1 the top ones, 2 3 the bottom ones
    const x = k % 2 ? LW - 1 : 0, y = k < 2 ? 0 : LH - 1, dx = x ? -1 : 1, dy = y ? -1 : 1;
    g[y][x] = g[y][x + dx] = g[y + dy][x] = false;
  }
  return g;
}
const R = LW - UP, MID = (LH - BAR) >> 1, END = LH - BAR;
const left = [0, 0, UP, LH], right = [R, 0, UP, LH], top = [0, 0, LW, BAR], mid = [0, MID, LW, BAR], foot = [0, END, LW, BAR];
const LETTERS = {
  O: letter([left, right, top, foot], '0123'),
  N: letter([left, right, ...[0, 1, 2, 3, 4, 5].map((i) => [3 + i, 2 + 2 * i, 3, 4])]),
  I: letter([top, foot, [(LW - UP) >> 1, 0, UP + 1, LH]]),
  C: letter([left, top, foot, [R, 0, UP, 6], [R, LH - 6, UP, 6]], '0123'),
  H: letter([left, right, mid]),
  A: letter([left, right, top, [0, MID + 1, LW, BAR]], '01'),
  S: letter([top, mid, foot, [0, 0, UP, MID + BAR], [R, MID, UP, LH - MID], [R, 0, UP, 5], [0, LH - 5, UP, 5]], '0123'),
  E: letter([left, top, [0, MID, LW - 2, BAR], foot]),
};

// The cells of ONI over CHASE, its top left at x, y.
function title(x, y) {
  const on = [];
  ['ONI', 'CHASE'].forEach((word, n) => [...word].forEach((ch, i) =>
    LETTERS[ch].forEach((row, r) => row.forEach((v, c) => { if (v) on.push([x + i * (LW + 2) + c, y + n * (LH + 2) + r]); }))));
  return on;
}

// Lays the title in a colour, with a cell of paper all round it, on what is
// paper or hill: whatever else is there stands in front.
function layTitle(im, on, colour) {
  const back = on.map(([x, y]) => [-1, 0, 1].flatMap((i) => [-1, 0, 1].map((j) => [x + i, y + j]))).flat();
  const free = ([x, y]) => im[y][x] === PAPER || im[y][x] === HILL;
  const ink = on.filter(free);
  for (const [x, y] of back.filter(free)) im[y][x] = PAPER;
  for (const [x, y] of ink) im[y][x] = colour;
}

function sprite(name) {
  return readPng(path.join(ROOT, 'img', name + '.png')).rows
    .map((r) => r.map((v) => (v === null ? null : '#' + v.toString(16).padStart(2, '0').repeat(3))));
}

function put(im, name, x, y) {
  sprite(name).forEach((row, r) => row.forEach((c, i) => { if (c && im[y + r]) im[y + r][x + i] = c; }));
}

// The itch.io cover, 90 by 60 cells: the game's own drawing (GOSUB 4000) of the
// flat ground at the start, the hero striking at the oni in mid leap.
function itchCover() {
  const src = source().split(/\r?\n/).filter((l) => !/^(480|4605|4654) /.test(l))
    .concat('480 GOTO 600', '4605 GOTO 4900');   // draw at once, without the arrow or the key to press
  const m = B.create(src.join('\r\n'), { random: () => 0.5 });
  frame(m);
  Object.assign(m.v, { X: 128, Y: 0, O1: 214, O2: 22, S8: 0, W: 0, G: 1, A: 1, A1: 5, F1: 1, H: 0, V3: 0,
    K1: 0, N7: 0, O8: 0, R2: 0, R6: 6, O3: 1, R: 0, H9: 0, Q8: 0 });
  const all = colours(frame(m));
  const im = all.slice(77, 137).map((r) => Array.from({ length: 90 }, (_, x) => r[81 + 2 * x + 1]));
  const on = title(6, 5);
  layTitle(im, on, HILL);
  tidy(im, on);
  return im;
}

// Bits of hill of 12 cells or less that the title's outline has shut in.
function tidy(im, on) {
  const seen = new Set(on.map(([x, y]) => x + ',' + y));
  im.forEach((row, y0) => row.forEach((_, x0) => {
    const part = [];
    const visit = (x, y) => {
      if (!im[y] || im[y][x] !== HILL || seen.has(x + ',' + y)) return;
      seen.add(x + ',' + y);
      part.push([x, y]);
    };
    visit(x0, y0);
    for (const [x, y] of part) { visit(x + 1, y); visit(x - 1, y); visit(x, y + 1); visit(x, y - 1); }
    const y = Math.min(...part.map((p) => p[1]));
    if (part.length <= 12 && y >= 24 && y <= 40) for (const [px, py] of part) im[py][px] = PAPER;
  }));
}

// The YouTube cover, 128 by 60 cells: the title dark on the left, to be read
// small; nothing but ground at the bottom right, where the length is shown.
function wideCover() {
  const W = 128, H = 60, GROUND = 47;
  const peaks = [[-6, 19], [103, 7], [48, 27]];    // the hills' tops: x, y
  const im = Array.from({ length: H }, (_, y) => Array.from({ length: W }, (_, x) =>
    (y >= 38 || peaks.some(([px, py]) => y >= py && Math.abs(x - px) <= (y - py) * 0.9) ? HILL : PAPER)));
  layTitle(im, title(6, 5), LINE);
  const stone = sprite('stone');
  for (let y = GROUND; y < H; y++) {
    // the stone set a pixel off, as the game lays it under the outline
    for (let x = 0; x < W; x++) im[y][x] = y === GROUND ? LINE : stone[(y + 1) & 7][(x + 1) & 7] || PAPER;
  }
  put(im, 'log_1', 58, 9);
  put(im, 'm_jump', 101, 3);
  put(im, 's_attack_1_3', 86, 31);
  return im;
}

// The icon: the hero's strike on nothing, cut to its pixels at the sides, with
// clear rows above and below to make it square.
function icon() {
  let rows = sprite('s_attack_1_3').filter((r) => r.some(Boolean));
  const used = rows[0].map((_, x) => rows.some((r) => r[x]));
  rows = rows.map((r) => r.slice(used.indexOf(true), used.lastIndexOf(true) + 1));
  const w = rows[0].length, spare = w * 5 / 6 - rows.length;
  if (spare < 0 || spare % 2) throw new Error('the icon does not come out square');
  const clear = Array.from({ length: spare / 2 }, () => Array(w).fill(null));
  return [...clear, ...rows, ...clear];
}

function cover() {
  fs.mkdirSync(OUT, { recursive: true });
  const save = (name, im, w, h) => { writePng(path.join(OUT, name), im, w, h); console.log(`docs/images/${name}: ${w}x${h}`); };
  save('cover.png', itchCover(), 1260, 1000);
  save('cover-wide.png', wideCover(), 1920, 1080);
  save('icon.png', icon(), 900, 900);
}

// ---- shots, the whole screen of real play at 4 by 9.6 a cell, 1920x1440.
//   log    the oni lifts a log while another comes at the hero
//   dodge  the oni's club swings under the hero, who goes unhurt
//   miss   the hero strikes in mid air, the oni running ahead
const KEEP = 4, THREADS = 4;

// Plays chase number first, first + step ... up to last. The best frame of
// each kind in each chase, one a chase so that the four are not one moment.
function play({ first, last, step }) {
  const src = source(), found = [];
  for (let seed = first; seed <= last; seed += step) {
    const best = {};
    const keep = (kind, score, f, at) => { if (!best[kind] || score > best[kind].score) best[kind] = { kind, score, f, ...at }; };
    const m = B.create(src, { random: seeded(seed * 7919) }), rnd = seeded(seed + 99);
    const g = (n) => m.v[n] || 0;
    const calm = seed % 2 === 0;           // every other chase the bot only runs, hops and strikes
    let jump = 0, swing = null, scroll = 0, oni = 0;
    for (let i = 0; i < 1500; i++) {
      const club = g('K1');                // the oni's swing: 1 about to, 2 swinging; K2 its tick
      if (i === 3) m.press(' ');
      if (i > 6) {
        if (calm || rnd() < 0.97) m.press('d');
        if (!calm && club ? club === 2 && g('K2') >= 1 && g('K2') <= 7 : rnd() < 0.05) jump = 3;
        if (jump-- > 0) m.press('w');
        if (calm ? i % 8 === 0 : !club && rnd() < 0.05) m.press('f');
      }
      const f = frame(m);
      if (g('W') > 1) break;               // the chase is over
      const moved = g('S8') > scroll, ran = g('S8') + g('O1') > oni + 3;
      scroll = g('S8');
      oni = g('S8') + g('O1');
      const hurt = g('V3') !== 0 || g('H') !== 0;
      if (hurt) swing = null;
      if (i < 20 || g('N7') || g('W')) continue;
      const at = { seed, i }, dx = g('O1') - g('X'), dy = g('Y') - g('O2');
      if (!hurt && !g('K1') && g('O8') >= 4 && g('O8') <= 9 && g('A') === 0) {
        const L = m.a.L5.data, logs = [1, 2, 3, 4].filter((n) => L[n] === 1)
          .map((n) => ({ x: m.a.L1.data[n], y: m.a.L2.data[n] }))
          .filter((l) => l.x > g('X') + 30 && l.x < g('O1') - 60 && l.y > g('Y') - 5);
        if (logs.length) keep('log', 10 * logs.length - Math.abs(logs[0].x - g('X') - 110) / 20 + (g('G') ? 0 : 2) - Math.abs(dy) / 40, f, at);
      }
      if (!hurt && g('K1') === 2 && g('K2') >= 10 && g('K2') <= 13 && !g('G') && g('A') !== 2 && dx > -10 && dx < 60 && dy > 13 && dy < 45) {
        swing = [10 - Math.abs(dx - 46) / 6 - Math.abs(dy - 22) / 6, f, at];
      }
      if (swing && g('K1') !== 2) { keep('dodge', ...swing); swing = null; }   // it is over and he is unhurt
      if (!hurt && i >= 150 && !g('K1') && !g('O8') && !g('Q8') && g('A') === 1 && g('A2') === 1 && g('A1') >= 5 && g('A1') <= 8
        && g('R2') === 1 && moved && ran && dx >= 70 && dx <= 320) {
        keep('miss', 10 - Math.abs(dx - 150) / 25 - Math.abs(dy) / 8 + (g('G') ? 1 : 0), f, at);
      }
    }
    found.push(...Object.values(best));
  }
  return found;
}

async function shots() {
  const last = +process.argv[3] || 40;
  const found = (await Promise.all(Array.from({ length: THREADS }, (_, i) => new Promise((done, fail) => {
    new Worker(__filename, { workerData: { first: i + 1, last, step: THREADS } }).on('message', done).on('error', fail);
  })))).flat();
  fs.mkdirSync(SHOTS, { recursive: true });
  for (const kind of ['log', 'dodge', 'miss']) {
    const best = found.filter((b) => b.kind === kind).sort((p, q) => q.score - p.score || p.seed - q.seed).slice(0, KEEP);
    if (!best.length) console.log(`${kind}: none found, try more seeds`);
    best.forEach((b, n) => {
      const name = `${kind}-${n + 1}.png`;
      writePng(path.join(SHOTS, name), colours(b.f), 1920, 1440);
      console.log(`dist/shots/${name}: seed ${b.seed}, frame ${b.i}, score ${b.score.toFixed(1)}`);
    });
  }
}

const cmd = process.argv[2];
const cmds = { cover, shots };
if (!isMainThread) parentPort.postMessage(play(workerData));
else if (!cmds[cmd]) {
  console.log('usage: node tools/pictures.js cover|shots');
  process.exitCode = 2;
} else {
  Promise.resolve().then(cmds[cmd]).catch((e) => { console.error('ERROR', e.message); process.exitCode = 1; });
}
