#!/usr/bin/env node
/*
 * Tools for game/GAME.BAS (the utilitarian route).
 *
 *   node tools/cli.js pack    img/*.png (and their mirror images), img/level.png -> game/ART.BAS
 *   node tools/cli.js build   game/MAIN.BAS + game/ART.BAS + game/NAV.BAS -> game/GAME.BAS
 *   node tools/cli.js check   strict compile, 600-frame run, statement budget
 *
 * The art format and the frame table are described in docs/architecture.md,
 * "美術資料格式".
 */
'use strict';
const fs = require('fs');
const path = require('path');
const B = require('./basic.js');

const ROOT = path.join(__dirname, '..');
const GAME = (f) => path.join(ROOT, 'game', f);

// The art is the pixel pictures in img/ (my own): img/<who>_<clip>_<n>.png,
// or _<n>_<m>.png for one picture used as frames n and m, or no number for a
// clip of one frame. White is nothing (what is behind shows through). Each
// pixel is 2 columns by 1 row, which keeps it square (a cell is 1:2.4), and
// its grey is a shade character, darkest @ to lightest . (see SHADES).
// Clips in table order: the clip number is the position in this list (1-based);
// clips 10-18 are clips 1-9 mirrored. The pictures face right (the samurai) or
// hold the club on the right (the oni). A clip given as [name, picture, first
// row, last row] is a strip cut out of one picture. The log (the rock the oni
// throws) is log_1 and log_2, 24 by 8 pixels.
const CLIPS = ['s_stand', 's_run', 'm_stand', 'm_walk', 'm_attack', 'm_drop', 'log', 's_jump', 's_attack'];
const MIRRORED = true;
// grey -> [block character, COLOR]: each grey the pictures use has its own
// letter, a (darkest) to i, then k for the blade's 188, l m n for the
// stone, o p q r for the log, which the web shell paints as a solid cell of that
// grey (web/ink.js BLOCKS, keep the two in step). Besides j (the far mountains)
// and s (the aim's red), nothing else the game prints is lower case.
const SHADES = { 27: ['a', 7], 51: ['b', 7], 59: ['c', 7], 86: ['d', 7], 100: ['e', 7], 109: ['f', 7],
  136: ['g', 7], 148: ['h', 7], 162: ['i', 7], 188: ['k', 7],
  90: ['l', 7], 142: ['m', 7], 198: ['n', 7],
  77: ['o', 7], 108: ['p', 7], 140: ['q', 7], 167: ['r', 7] };
const PX_COLS = 2;
// The samurai's pictures lose their top row (the knob on the hat): the
// hero goes without it, look and box alike. The PNGs keep it.
const TRIM_TOP = { s_: 1 };
// Every frame stands on the bottom row of a 24-row canvas (the oni's picture),
// so its lowest row is on the ledge.
const CANVAS_ROWS = 24;   // game/MAIN.BAS 6208 counts on it
// The ground's tile, img/stone.png: one DATA line of its rows, a letter a
// pixel (SHADES), a space where it is clear; game/MAIN.BAS reads it at 144.
const TILE = 'stone.png';
const TILE_LINE = 9990;
const TABLE_LINE = 9000;  // ON A9 GOTO: the clip lines
const CLIP_LINE = 9100;   // clip c: ON F9 GOTO at CLIP_LINE + c
const ENTRY_LINE = 10000; // frame k (0-based): RESTORE at 10000 + 2k, RETURN after
const DATA_LINE = 20000;
const MAX_LINE = 255;
// 600 frames is 25 seconds at 24 a second. The statement limit is only there
// to keep the web page smooth (the engine runs about 19 million a second).
const BUDGET = { stmts: 16000, frames: 600 };
const SCREEN = { cols: 480, rows: 150 };

// A PNG as rows of grey levels (null for white): 8-bit RGB or RGBA, not
// interlaced, as the pictures are drawn; with colour, as rgba (rows of
// [R, G, B], null where clear). Only zlib, no packages.
function readPng(file, colour) {
  const buf = fs.readFileSync(file);
  let p = 8, w, h, type, idat = [];
  while (p < buf.length) {
    const len = buf.readUInt32BE(p), kind = buf.toString('latin1', p + 4, p + 8), d = buf.subarray(p + 8, p + 8 + len);
    if (kind === 'IHDR') {
      w = d.readUInt32BE(0); h = d.readUInt32BE(4); type = d[9];
      if (d[8] !== 8 || (type !== 2 && type !== 6) || d[12] !== 0) throw new Error(file + ': not 8-bit RGB(A), non-interlaced');
    } else if (kind === 'IDAT') idat.push(d);
    p += 12 + len;
  }
  const bpp = type === 6 ? 4 : 3, raw = require('zlib').inflateSync(Buffer.concat(idat)), stride = w * bpp;
  const out = Buffer.alloc(h * stride);
  for (let y = 0; y < h; y++) {
    const f = raw[y * (stride + 1)], src = y * (stride + 1) + 1, dst = y * stride;
    for (let i = 0; i < stride; i++) {
      const a = i >= bpp ? out[dst + i - bpp] : 0, b = y ? out[dst + i - stride] : 0, c = i >= bpp && y ? out[dst + i - stride - bpp] : 0;
      const x = raw[src + i];
      let v;
      if (f === 0) v = x; else if (f === 1) v = x + a; else if (f === 2) v = x + b; else if (f === 3) v = x + ((a + b) >> 1);
      else { const pa = Math.abs(b - c), pb = Math.abs(a - c), pc = Math.abs(a + b - 2 * c); v = x + (pa <= pb && pa <= pc ? a : pb <= pc ? b : c); }
      out[dst + i] = v & 255;
    }
  }
  // rgba[y][x]: [R, G, B], or null where it is clear
  const rgba = [];
  for (let y = 0; y < h; y++) {
    const r = [];
    for (let x = 0; x < w; x++) {
      const o = y * stride + x * bpp;
      r.push(bpp === 4 && out[o + 3] < 128 ? null : [out[o], out[o + 1], out[o + 2]]);
    }
    rgba.push(r);
  }
  if (colour) return { w, h, rgba };
  const rows = rgba.map((r, y) => r.map((c, x) => {
    if (!c) return null;
    const [R, G, B] = c;
    if (R !== G || G !== B) throw new Error(`${path.basename(file)}: pixel ${x},${y} is not grey`);
    return R === 255 ? null : R;
  }));
  return { w, h, rows };
}

// The land, img/level.png (my drawing): a pixel a cell (16 columns by
// 8 rows). Black is a cell, white or clear nothing, red a dead tree (the one
// to swing on), green the start (the lowest green) and the goal (the other),
// yellow a sword stuck in the ground, blue the edge of an area of land that
// falls once the hero has left it (blue is no cell): each blue of its own
// shade is one area, from its top row to its bottom row. What is drawn is cut
// to its bounds and must be LEVEL_ROWS high or less; the top of its last row
// but one is world row 0 (MAIN.BAS 1950). One DATA line at LEVEL_LINE: the
// width in cells, the last row, the count of blue areas and each one's top
// row (the lowest area first), the start (world column of its middle, world
// row it stands on), the goal (its left and right world columns, the row it
// stands on, its height in rows), the tree count and each tree (world column
// of its middle, the row it stands on, the cell row under it), the sword
// count and each sword (world column of its middle, the row it stands on);
// then a line a row of cells, top first, a
// character a cell column as GAME.BAS draws it (L$, 4040): 0 none, 1 a cell,
// 2 one with none above, 3 none below, 4 neither. Then a line a row of the
// same row falling and of it with the row under it gone (packLevel).
const LEVEL = 'level.png';
const LEVEL_LINE = 9800;
const LEVEL_ROWS = 64;
function packLevel() {
  const { w, h, rgba } = readPng(path.join(ROOT, 'img', LEVEL), true);
  const kind = (c, x, y) => {
    if (!c) return '.';
    const [R, G, B] = c;
    if (R > 230 && G > 230 && B > 230) return '.';
    if (R < 80 && G < 80 && B < 80) return '#';
    if (R > 150 && G < 100 && B < 100) return 'R';
    if (R > 200 && G > 150 && B < 80) return 'Y';
    if (G > 120 && R < 120 && B < 120) return 'G';
    if (B > 150 && R < 120) return 'B' + c.join(',');
    throw new Error(`${LEVEL}: pixel ${x},${y} is none of black, red, yellow, green, blue or white`);
  };
  const k = rgba.map((r, y) => r.map((c, x) => kind(c, x, y)));
  let x0 = w, x1 = -1, y0 = h, y1 = -1;
  k.forEach((r, y) => r.forEach((v, x) => { if (v !== '.') { x0 = Math.min(x0, x); x1 = Math.max(x1, x); y0 = Math.min(y0, y); y1 = Math.max(y1, y); } }));
  const W = x1 - x0 + 1, H = y1 - y0 + 1;
  if (H < 20 || H > LEVEL_ROWS) throw new Error(`${LEVEL}: the land is ${H} rows high, not 20 to ${LEVEL_ROWS}`);
  const ground = H - 2;
  if (W < 30 || W > 97) throw new Error(`${LEVEL}: the land is ${W} columns wide, not 30 to 97`);
  const at = (x, y) => (x < 0 || y < 0 || x >= W || y >= H ? '.' : k[y + y0][x + x0]);
  // the pieces of one colour, 4 ways joined, as their bounds
  const pieces = (want) => {
    const seen = new Set(), out = [];
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
      if (at(x, y) !== want || seen.has(x + ',' + y)) continue;
      const b = { x0: x, x1: x, y0: y, y1: y }, todo = [[x, y]];
      seen.add(x + ',' + y);
      while (todo.length) {
        const [a, c] = todo.pop();
        b.x0 = Math.min(b.x0, a); b.x1 = Math.max(b.x1, a); b.y0 = Math.min(b.y0, c); b.y1 = Math.max(b.y1, c);
        for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) {
          const n = (a + dx) + ',' + (c + dy);
          if (at(a + dx, c + dy) === want && !seen.has(n)) { seen.add(n); todo.push([a + dx, c + dy]); }
        }
      }
      out.push(b);
    }
    return out;
  };
  const top = (row) => 8 * (ground - row);
  const mid = (b) => 8 * (b.x0 + b.x1 + 1);
  const greens = pieces('G').sort((a, b) => b.y1 - a.y1 || a.x0 - b.x0);
  if (greens.length !== 2) throw new Error(`${LEVEL}: ${greens.length} green pieces, not 2 (the start and the goal)`);
  const [start, goal] = greens;
  const trees = pieces('R');
  if (trees.length > 32) throw new Error(`${LEVEL}: more than 32 trees`);
  // each shade of blue: its top and bottom rows, the lowest first
  const areas = new Map();
  for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
    const v = at(x, y);
    if (v[0] !== 'B' || v.length === 1) continue;
    const a = areas.get(v) || { y0: y, y1: y };
    a.y0 = Math.min(a.y0, y); a.y1 = Math.max(a.y1, y);
    areas.set(v, a);
  }
  const blue = [...areas.values()].sort((a, b) => b.y1 - a.y1);
  if (!blue.length) throw new Error(`${LEVEL}: no blue edge`);
  if (blue.length > 8) throw new Error(`${LEVEL}: more than 8 blue areas`);
  const swords = pieces('Y');
  if (swords.length > 8) throw new Error(`${LEVEL}: more than 8 swords`);
  const head = [W, H - 1, blue.length, ...blue.map((b) => b.y0), mid(start), top(start.y1 + 1),
    16 * goal.x0, 16 * (goal.x1 + 1), top(goal.y1 + 1), 8 * (goal.y1 - goal.y0 + 1), trees.length];
  for (const t of trees) head.push(mid(t), top(t.y1 + 1), t.y1 + 1);
  head.push(swords.length);
  for (const t of swords) head.push(mid(t), top(t.y1 + 1));
  const cell = (x, y) => at(x, y) === '#';
  const lines = [LEVEL_LINE + ' DATA ' + head.join(',')];
  for (let y = 0; y < H; y++) {
    let s = '';
    for (let x = 0; x < W; x++) s += !cell(x, y) ? '0' : String(1 + (cell(x, y - 1) ? 0 : 1) + (cell(x, y + 1) ? 0 : 2));
    lines.push((LEVEL_LINE + 1 + y) + ' DATA "' + s + '"');
  }
  // then a line a row again: the row as it falls, apart from the rows round
  // it (every cell 4), and as it is once the row under it has fallen away (1
  // and 2 become 3 and 4), so GAME.BAS need not work them out cell by cell
  for (let y = 0; y < H; y++) {
    let a = '', b = '';
    for (let x = 0; x < W; x++) {
      if (!cell(x, y)) { a += '0'; b += '0'; continue; }
      a += '4';
      b += cell(x, y - 1) ? '3' : '4';
    }
    lines.push((LEVEL_LINE + 1 + H + y) + ' DATA "' + a + '","' + b + '"');
  }
  console.log(`level: ${W} by ${H} cells, ${trees.length} trees, ${swords.length} swords, blue areas from rows ${blue.map((b) => b.y0 + '-' + b.y1).join(', ')}`);
  return lines;
}

// The frames of a clip, in order: img/<clip>.png, or img/<clip>_<n>[_<m>...].png.
function clipFrames(clip) {
  const frames = [];
  for (const f of fs.readdirSync(path.join(ROOT, 'img'))) {
    const m = new RegExp('^' + clip + '((?:_\\d+)*)\\.png$').exec(f);
    if (!m) continue;
    const at = m[1] ? m[1].slice(1).split('_').map(Number) : [1];
    for (const n of at) {
      if (frames[n - 1]) throw new Error(clip + ': two pictures for frame ' + n);
      const png = readPng(path.join(ROOT, 'img', f));
      const trim = TRIM_TOP[f.slice(0, 2)] || 0;
      frames[n - 1] = { name: f, ...png, h: png.h - trim, rows: png.rows.slice(trim) };
    }
  }
  if (!frames.length) throw new Error('no pictures for ' + clip);
  for (let i = 0; i < frames.length; i++) if (!frames[i]) throw new Error(clip + ': no picture for frame ' + (i + 1));
  return frames;
}

// The column (in pixels, 0-based) that stands on the game's X: the middle of
// the clip's first frame's figure (so every frame of a clip shares it).
function anchorOf(frame) {
  let lo = Infinity, hi = -1;
  for (const r of frame.rows) r.forEach((v, x) => { if (v !== null) { lo = Math.min(lo, x); hi = Math.max(hi, x); } });
  return (lo + hi + 1) / 2;
}

// One frame as DATA items: its top row on the canvas (1-24), the row count,
// its leftmost column counted from the anchor (negative to the left), then
// for each row the count of its runs (CHR$(65 + n)) followed by the runs, an
// item each: CHR$(97 + colour), CHR$(65 + its column from the leftmost), and
// its shade characters. A run is pixels of one colour with no white between,
// so white is never drawn. `mirror` flips it left to right about the anchor.
function frameItems(f, anchor, mirror) {
  let rows = f.rows.map((r) => (mirror ? r.slice().reverse() : r));
  if (mirror) anchor = f.w - anchor;
  const empty = (r) => r.every((v) => v === null);
  while (rows.length && empty(rows[rows.length - 1])) rows.pop();
  while (rows.length && empty(rows[0])) rows.shift();
  if (!rows.length) throw new Error(f.name + ': empty');
  if (rows.length > CANVAS_ROWS) throw new Error(f.name + ': taller than ' + CANVAS_ROWS + ' rows');
  const left = Math.min(...rows.filter((r) => !empty(r)).map((r) => r.findIndex((v) => v !== null)));
  const items = [String(CANVAS_ROWS - rows.length + 1), String(rows.length), String(Math.round((left - anchor) * PX_COLS))];
  const quote = (s) => (s.includes(':') ? '"' + s + '"' : s);
  for (const r of rows) {
    const runs = [];
    let last = null;
    r.forEach((v, x) => {
      if (v === null) { last = null; return; }
      if (!SHADES[v]) throw new Error(`${f.name}: grey ${v} has no shade (SHADES)`);
      const [ch, colour] = SHADES[v];
      if (last && last.colour === colour) last.text += ch.repeat(PX_COLS);
      else runs.push(last = { colour, at: (x - left) * PX_COLS, text: ch.repeat(PX_COLS) });
    });
    if (runs.length > 61) throw new Error(f.name + ': too many runs in a row');
    items.push(String.fromCharCode(65 + runs.length));
    for (const u of runs) {
      if (u.at > 61) throw new Error(f.name + ': a run starts too far right');
      items.push(quote(String.fromCharCode(97 + u.colour) + String.fromCharCode(65 + u.at) + u.text));
    }
  }
  return items;
}

function pack() {
  const out = ['1 REM ART.BAS - generated by tools/cli.js pack, do not edit'];
  const dataLines = [];
  const entries = [];      // per frame: first DATA line
  const clipList = [];     // per clip: list of frame numbers (0-based, global)
  let ln = DATA_LINE;
  const all = CLIPS.map((c) => [c, false]).concat(MIRRORED ? CLIPS.map((c) => [c, true]) : []);
  for (const [clip, mirror] of all) {
    const frames = Array.isArray(clip)
      ? [(({ w, h, rows }) => ({ name: clip[0], w, h, rows: rows.slice(clip[2], clip[3] + 1) }))(readPng(path.join(ROOT, 'img', clip[1])))]
      : clipFrames(clip);
    const anchor = anchorOf(frames[0]);
    const list = [];
    frames.forEach((frame) => {
      list.push(entries.length);
      entries.push(ln);
      let line = '';
      for (const item of frameItems(frame, anchor, mirror)) {
        const head = ln + ' DATA ';
        if (line && (head + line + ',' + item).length > MAX_LINE) {
          dataLines.push(head + line);
          ln++;
          line = '';
        }
        line += (line ? ',' : '') + item;
      }
      dataLines.push(ln + ' DATA ' + line);
      ln++;
    });
    clipList.push(list);
  }
  if (all.length > 99) throw new Error('too many clips');
  out.push(TABLE_LINE + ' ON A9 GOTO ' + all.map((c, i) => CLIP_LINE + i + 1).join(','));
  clipList.forEach((list, i) => {
    out.push((CLIP_LINE + i + 1) + ' ON F9 GOTO ' + list.map((k) => ENTRY_LINE + 2 * k).join(','));
  });
  const tile = readPng(path.join(ROOT, 'img', TILE));
  if (tile.w !== 8 || tile.h !== 8) throw new Error(TILE + ': not 8 by 8');
  out.push(TILE_LINE + ' DATA ' + tile.rows.map((r) => '"' + r.map((v) => {
    if (v === null) return ' ';
    if (!SHADES[v]) throw new Error(`${TILE}: grey ${v} has no shade (SHADES)`);
    return SHADES[v][0];
  }).join('') + '"').join(','));
  out.push(...packLevel());
  entries.forEach((dl, k) => {
    out.push((ENTRY_LINE + 2 * k) + ' RESTORE ' + dl);
    out.push((ENTRY_LINE + 2 * k + 1) + ' RETURN');
  });
  if (ENTRY_LINE + 2 * entries.length > DATA_LINE) throw new Error('frame table runs into the DATA lines');
  if (ln > 65529) throw new Error('DATA lines run past line 65529');
  out.push(...dataLines);
  for (const l of out) if (l.length > MAX_LINE) throw new Error('line too long: ' + l);
  fs.mkdirSync(GAME(''), { recursive: true });
  fs.writeFileSync(GAME('ART.BAS'), out.join('\r\n') + '\r\n');
  const bytes = fs.statSync(GAME('ART.BAS')).size;
  console.log(`ART.BAS: ${entries.length} frames in ${all.length} clips, ${dataLines.length} DATA lines, ${bytes} bytes`);
  all.forEach(([c, m], i) => console.log(`  clip ${i + 1} ${Array.isArray(c) ? c[0] : c}${m ? ' mirrored' : ''}: ${clipList[i].length} frames`));
}

function numbered(file) {
  const lines = [];
  for (const raw of fs.readFileSync(GAME(file), 'utf8').split(/\r?\n/)) {
    if (!raw.trim()) continue;
    const m = /^(\d+) /.exec(raw);
    if (!m) throw new Error(file + ': line without number: ' + raw);
    lines.push({ n: +m[1], text: raw.replace(/\s+$/, ''), file });
  }
  return lines;
}

function build() {
  const all = numbered('MAIN.BAS').concat(numbered('ART.BAS'));
  // the oni's way (tools/nav.js), made from GAME.BAS: none yet, the build goes on without it
  if (fs.existsSync(GAME('NAV.BAS'))) all.push(...numbered('NAV.BAS'));
  const seen = new Map();
  for (const l of all) {
    if (seen.has(l.n)) throw new Error(`line ${l.n} is in both ${seen.get(l.n)} and ${l.file}`);
    seen.set(l.n, l.file);
    if (l.text.length > MAX_LINE) throw new Error(`${l.file} line ${l.n} is longer than ${MAX_LINE}`);
  }
  all.sort((a, b) => a.n - b.n);
  // CRLF line ends: GW-BASIC loads an ASCII program written by DOS tools.
  fs.writeFileSync(GAME('GAME.BAS'), all.map((l) => l.text).join('\r\n') + '\r\n');
  console.log(`GAME.BAS: ${all.length} lines, ${fs.statSync(GAME('GAME.BAS')).size} bytes`);
}

// A repeatable random sequence for the check run (a small LCG).
function seeded(seed) {
  let s = seed >>> 0;
  return () => { s = (Math.imul(s, 1103515245) + 12345) >>> 0; return (s >>> 8) / 16777216; };
}

// The fixed keys of the check run: frame number -> the keys held in that
// frame (the shell sends every held key once a frame). Starts the game, runs
// right and left, jumps (twice in the air too), strikes, dashes and drops, in
// both cases and with an unused key.
function scriptKeys(i) {
  if (i === 2) return [' '];
  if (i < 4) return [];
  const k = i % 120;
  const keys = [];
  keys.push(k < 70 ? 'd' : k < 100 ? 'A' : 'd');
  if (k % 16 < 5) keys.push(k % 32 < 16 ? 'w' : ' ');
  if (k % 16 === 9 || k % 16 === 10) keys.push('W');
  if (k % 10 === 3) keys.push(k % 20 === 3 ? 'u' : 'U');
  if (k % 25 === 7) keys.push('j');
  if (k === 110) keys.push('s');
  if (k === 50) keys.push('k');
  return keys;
}

function check() {
  const file = GAME('GAME.BAS');
  const src = fs.readFileSync(file, 'utf8');
  const fails = [];
  const bytes = Buffer.byteLength(src);
  console.log(`size: ${bytes} bytes (no limit since the 240x50 turn; reported only)`);
  const nav = require('./nav');
  if (nav.madeWith() !== nav.signature()) fails.push('game/NAV.BAS is not made from this land and body: run node tools/nav.js, then build');
  const m = B.create(src, { strict: true, random: seeded(1) });
  console.log('strict compile: ok');
  const counts = [];
  for (let i = 0; i < BUDGET.frames; i++) {
    for (const key of scriptKeys(i)) m.press(key);
    let r;
    do r = m.run(1e6); while (r === 'budget' && counts.length < 1e6);
    if (r === 'done') { fails.push('program ended at frame ' + i); break; }
    const f = m.takeFrame();
    counts.push(f.stmts);
    if (f.height !== SCREEN.rows || f.cols !== SCREEN.cols) {
      fails.push(`frame ${i} is ${f.cols}x${f.height}, not ${SCREEN.cols}x${SCREEN.rows}`);
      break;
    }
  }
  const max = Math.max(...counts);
  const avg = counts.reduce((a, b) => a + b, 0) / counts.length;
  console.log(`frames: ${counts.length}, statements per frame: max ${max} (frame ${counts.indexOf(max)}), average ${avg.toFixed(0)} (limit ${BUDGET.stmts})`);
  if (max > BUDGET.stmts) fails.push('a frame runs more than ' + BUDGET.stmts + ' statements');
  if (fails.length) { fails.forEach((f) => console.log('FAIL', f)); process.exitCode = 1; }
  else console.log('check passed');
}

const cmd = process.argv[2];
const cmds = { pack, build, check };
if (!cmds[cmd]) {
  console.log('usage: node tools/cli.js pack|build|check');
  process.exitCode = 2;
} else {
  try { cmds[cmd](); } catch (e) { console.error('ERROR', e.message); process.exitCode = 1; }
}
