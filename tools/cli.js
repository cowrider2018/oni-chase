#!/usr/bin/env node
/*
 * Tools for game/ONICHASE.BAS (the utilitarian route).
 *
 *   node tools/cli.js pack    img/*.png (and their mirror images)  -> game/ART.BAS
 *   node tools/cli.js build   game/MAIN.BAS + game/ART.BAS   -> game/ONICHASE.BAS
 *   node tools/cli.js check   strict compile, 600-frame run, statement budget
 *   node tools/cli.js dist    the page, the engine, the sounds and ONICHASE.BAS in one HTML -> dist/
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
// clips 11-20 are clips 1-10 mirrored. The pictures face right (the samurai) or
// hold the club on the right (the oni). A clip given as [name, picture, first
// row, last row] is a strip cut out of one picture. The log (the rock the oni
// throws) is log_1 and log_2, 24 by 8 pixels.
const CLIPS = ['s_stand', 's_run', 'm_stand', 'm_run', 'm_attack', 'm_drop', 'log', 's_jump', 's_attack', 'm_jump'];
// A clip that stands on another clip's anchor, its own figure being of another
// width: the oni leaps with its club behind it, and must not shift at take-off.
const ANCHOR_AS = { m_jump: 'm_run' };
const MIRRORED = true;
// grey -> [block character, COLOR]: each grey the pictures use has its own
// letter, a (darkest) to i, then k for the blade's 188, l m n for the
// stone, o p q r for the log, which the web shell paints as a solid cell of that
// grey (web/ink.js BLOCKS, keep the two in step). Besides j (the far mountains, the arrow)
// nothing else the game prints is lower case.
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
// interlaced, as the pictures are drawn. Only zlib, no packages.
function readPng(file) {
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
  const rows = [];
  for (let y = 0; y < h; y++) {
    const r = [];
    for (let x = 0; x < w; x++) {
      const o = y * stride + x * bpp, [R, G, B] = [out[o], out[o + 1], out[o + 2]];
      if (bpp === 4 && out[o + 3] === 0) { r.push(null); continue; }
      if (R !== G || G !== B) throw new Error(`${path.basename(file)}: pixel ${x},${y} is not grey`);
      r.push(R === 255 ? null : R);
    }
    rows.push(r);
  }
  return { w, h, rows };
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
// the clip's first frame's figure (so every frame of a clip shares it; a
// picture of another width is lined up by the middle of its canvas, see pack).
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
    const anchor = anchorOf((ANCHOR_AS[clip] ? clipFrames(ANCHOR_AS[clip]) : frames)[0]);
    const list = [];
    frames.forEach((frame) => {
      list.push(entries.length);
      entries.push(ln);
      let line = '';
      for (const item of frameItems(frame, anchor + (frame.w - frames[0].w) / 2, mirror)) {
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
  const seen = new Map();
  for (const l of all) {
    if (seen.has(l.n)) throw new Error(`line ${l.n} is in both ${seen.get(l.n)} and ${l.file}`);
    seen.set(l.n, l.file);
    if (l.text.length > MAX_LINE) throw new Error(`${l.file} line ${l.n} is longer than ${MAX_LINE}`);
  }
  all.sort((a, b) => a.n - b.n);
  // CRLF line ends: GW-BASIC loads an ASCII program written by DOS tools.
  fs.writeFileSync(GAME('ONICHASE.BAS'), all.map((l) => l.text).join('\r\n') + '\r\n');
  console.log(`ONICHASE.BAS: ${all.length} lines, ${fs.statSync(GAME('ONICHASE.BAS')).size} bytes`);
}

// A repeatable random sequence for the check run (a small LCG).
function seeded(seed) {
  let s = seed >>> 0;
  return () => { s = (Math.imul(s, 1103515245) + 12345) >>> 0; return (s >>> 8) / 16777216; };
}

// The fixed keys of the check run: frame number -> the keys held in that
// frame (the shell sends every held key once a frame). Starts the game, runs
// right and left, jumps (twice in the air too), strikes, dashes and drops, in
// both cases and with an unused key; every other 120 frames with the arrows.
function scriptKeys(i) {
  if (i === 2) return [' '];
  if (i < 4) return [];
  const k = i % 120;
  const keys = [];
  keys.push(k < 70 ? 'd' : k < 100 ? 'A' : 'd');
  if (k % 16 < 5) keys.push(k % 32 < 16 ? 'w' : ' ');
  if (k % 16 === 9 || k % 16 === 10) keys.push('W');
  if (k % 10 === 3) keys.push(k % 20 === 3 ? 'f' : 'F');
  if (k % 25 === 7) keys.push('j');
  if (k === 110) keys.push('s');
  if (k === 50) keys.push('k');
  const arrow = { a: '\x1d', d: '\x1c', w: '\x1e', s: '\x1f' };
  return i % 240 < 120 ? keys : keys.map((c) => arrow[c.toLowerCase()] || c);
}

function check() {
  const file = GAME('ONICHASE.BAS');
  const src = fs.readFileSync(file, 'utf8');
  const fails = [];
  const bytes = Buffer.byteLength(src);
  console.log(`size: ${bytes} bytes (no limit since the 240x50 turn; reported only)`);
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

// What itch.io gets: web/index.html with its scripts, sounds and ONICHASE.BAS put inside,
// one file that also runs when opened from a folder, and ONICHASE.BAS to read.
function dist() {
  const read = (...p) => fs.readFileSync(path.join(ROOT, ...p), 'utf8');
  let html = read('web', 'index.html');
  const put = (tag, open, text) => {
    if (html.split(tag).length !== 2) throw new Error(`web/index.html should have ${tag} once`);
    if (/<\/script|<!--/i.test(text)) throw new Error(`${tag}: the text would end its script element`);
    // a function, so that $ in the text stays as it is
    html = html.replace(tag, () => `${open}\n${text}</script>`);
  };
  const engine = '<script src="../tools/basic.js"></script>';
  put(engine, '<script>', read('tools', 'basic.js'));
  put('<script src="ink.js"></script>', '<script type="text/plain" id="bas">\n' + read('game', 'ONICHASE.BAS') + '</script>\n<script>', read('web', 'ink.js'));
  const sounds = {};
  for (const [, f] of read('game', 'ONICHASE.BAS').matchAll(/ PLAY "([^"]+)"/g)) sounds[f] = fs.readFileSync(path.join(ROOT, 'sfx', f)).toString('base64');
  html = html.replace('<script type="text/plain" id="bas">', (tag) => `<script type="application/json" id="sfx">${JSON.stringify(sounds)}</script>\n${tag}`);
  const out = path.join(ROOT, 'dist');
  fs.mkdirSync(out, { recursive: true });
  fs.writeFileSync(path.join(out, 'oni-chase.html'), html);
  fs.copyFileSync(GAME('ONICHASE.BAS'), path.join(out, 'ONICHASE.BAS'));
  for (const f of ['oni-chase.html', 'ONICHASE.BAS']) console.log(`dist/${f}: ${fs.statSync(path.join(out, f)).size} bytes`);
}

const cmd = process.argv[2];
const cmds = { pack, build, check, dist };
if (!cmds[cmd]) {
  console.log('usage: node tools/cli.js pack|build|check|dist');
  process.exitCode = 2;
} else {
  try { cmds[cmd](); } catch (e) { console.error('ERROR', e.message); process.exitCode = 1; }
}
