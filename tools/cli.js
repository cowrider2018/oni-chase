#!/usr/bin/env node
/*
 * Tools for game/GAME.BAS (the utilitarian route).
 *
 *   node tools/cli.js pack    art/tengu2d.txt + tengu2dl.txt, art/oni2d.txt (and its mirror image) -> game/ART.BAS
 *   node tools/cli.js build   game/MAIN.BAS + game/ART.BAS   -> game/GAME.BAS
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

// Clips in table order: the clip number is the position in this list (1-based).
// Every frame is kept. The side views face as drawn (the tengu hero right,
// ONI-RUN and ONI-THROW right, ONI-CHARGE left); clips 7-12 are clips 1-6
// facing the other way: the tengu shot from its left, the oni mirrored. The anchor is the column (0-based, in the
// sheet) that stands on the game's X: the middle of the feet. A clip may name a
// second sheet and anchor shot from the other side, used for its other-way
// clip as drawn; without one, the other way is the clip mirrored.
const CLIPS = [
  ['tengu2d.txt', 'TENGU-RUN', 15, 'tengu2dl.txt', 18],
  ['tengu2d.txt', 'TENGU-HIT', 15, 'tengu2dl.txt', 18],
  ['tengu2d.txt', 'TENGU-IAI', 15, 'tengu2dl.txt', 18],
  ['oni2d.txt', 'ONI-RUN', 24], ['oni2d.txt', 'ONI-THROW', 24], ['oni2d.txt', 'ONI-CHARGE', 21],
];
const MIRRORED = true;
const SHADE = { '@': '@', h: '#', m: '*', p: '+', o: ':', l: '.' };
// Every frame is dropped to the bottom of a 14-row canvas (the tengu's height),
// so its lowest row stands on the ledge whatever the shot did (the jumps and
// charges were shot with the leap in them; in the game the leap is the physics).
const CANVAS_ROWS = 14;   // game/MAIN.BAS 6208 counts on it
const TABLE_LINE = 9000;  // ON A9 GOTO: the clip lines
const CLIP_LINE = 9100;   // clip c: ON F9 GOTO at CLIP_LINE + c
const ENTRY_LINE = 10000; // frame k (0-based): RESTORE at 10000 + 2k, RETURN after
const DATA_LINE = 20000;
const MAX_LINE = 255;
// 600 frames is 25 seconds at 24 a second. The statement limit is only there
// to keep the web page smooth (the engine runs about 19 million a second).
const BUDGET = { stmts: 8000, frames: 600 };
const SCREEN = { cols: 160, rows: 50 };

// A frame is its rows of shade characters, then optionally `=COLOR` and as
// many rows of colours (a hex digit a cell, GW-BASIC's COLOR 0-15); without
// them every cell is colour 7, plain.
function loadSheet(file) {
  const frames = new Map();
  let cur = null, into = null;
  for (const l of fs.readFileSync(path.join(ROOT, 'art', file), 'utf8').split(/\r?\n/)) {
    if (l.startsWith('=FRAME')) {
      const [, name, w, h] = l.split(' ');
      cur = { name, w: +w, h: +h, rows: [], colors: null };
      into = cur.rows;
      frames.set(name, cur);
    } else if (l.startsWith('=COLOR')) into = cur.colors = [];
    else if (l.startsWith('=END')) cur = into = null;
    else if (into) into.push(l);
  }
  return frames;
}

// One frame as DATA items: its top row on the canvas (1-14), the row count,
// its leftmost column counted from the anchor (negative to the left), then each
// row as runs of one colour. A run is CHR$(97 + colour) and its text, the
// spaces before it included (so they still cover what is behind, as before
// there were colours); a row's first run is led by its leading spaces counted
// from that column (CHR$(65 + n)) and its run count (CHR$(65 + n)), and the
// rest of its runs are items of their own. `mirror` flips it left to right
// about the anchor.
function frameItems(f, anchor, mirror) {
  let rows = f.rows.map((t, i) => ({ t: t.padEnd(f.w), c: (f.colors ? f.colors[i] || '' : '').padEnd(f.w, '7') }));
  const empty = (r) => !r.t.trim();
  while (rows.length && empty(rows[rows.length - 1])) rows.pop();
  while (rows.length && empty(rows[0])) rows.shift();
  if (!rows.length) throw new Error(f.name + ': empty');
  if (rows.length > CANVAS_ROWS) throw new Error(f.name + ': taller than ' + CANVAS_ROWS + ' rows');
  if (mirror) {
    rows = rows.map((r) => ({ t: [...r.t].reverse().join(''), c: [...r.c].reverse().join('') }));
    anchor = f.w - 1 - anchor;
  }
  const indent = (r) => r.t.length - r.t.trimStart().length;
  const left = Math.min(...rows.filter((r) => !empty(r)).map(indent));
  const items = [String(CANVAS_ROWS - rows.length + 1), String(rows.length), String(left - anchor)];
  const quote = (s) => (s.includes(':') ? '"' + s + '"' : s);
  for (const r of rows) {
    const runs = [];
    let gap = '';
    for (let x = empty(r) ? r.t.length : indent(r); x < r.t.trimEnd().length; x++) {
      const c = r.t[x];
      if (c === ' ') { gap += ' '; continue; }
      if (!SHADE[c]) throw new Error(f.name + ': unknown shade ' + c);
      const colour = parseInt(r.c[x], 16);
      if (!(colour >= 0 && colour <= 15)) throw new Error(f.name + ': no colour for a cell');
      const last = runs[runs.length - 1];
      if (last && last.colour === colour) last.text += gap + SHADE[c];
      else runs.push({ colour, text: gap + SHADE[c] });
      gap = '';
    }
    const lead = empty(r) ? 0 : indent(r) - left;
    if (lead > 61 || runs.length > 61) throw new Error(f.name + ': too many leading spaces or runs');
    const run = (u) => String.fromCharCode(97 + u.colour) + u.text;
    items.push(quote(String.fromCharCode(65 + lead) + String.fromCharCode(65 + runs.length) + (runs.length ? run(runs[0]) : '')));
    for (const u of runs.slice(1)) items.push(quote(run(u)));
  }
  return items;
}

function pack() {
  const sheets = {};
  const out = ['1 REM ART.BAS - generated by tools/cli.js pack, do not edit'];
  const dataLines = [];
  const entries = [];      // per frame: first DATA line
  const clipFrames = [];   // per clip: list of frame numbers (0-based, global)
  let ln = DATA_LINE;
  const all = CLIPS.map(([f, c, a]) => [f, c, a, false]).concat(MIRRORED
    ? CLIPS.map(([f, c, a, of, oa]) => (of ? [of, c, oa, false] : [f, c, a, true]))
    : []);
  for (const [file, clip, anchor, mirror] of all) {
    const sheet = sheets[file] || (sheets[file] = loadSheet(file));
    const names = [...sheet.keys()].filter((n) => n.replace(/-\d+$/, '') === clip);
    if (!names.length) throw new Error('no frames for ' + clip);
    const list = [];
    names.forEach((name) => {
      list.push(entries.length);
      entries.push(ln);
      let line = '';
      for (const item of frameItems(sheet.get(name), anchor, mirror)) {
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
    clipFrames.push(list);
  }
  if (all.length > 99) throw new Error('too many clips');
  out.push(TABLE_LINE + ' ON A9 GOTO ' + all.map((c, i) => CLIP_LINE + i + 1).join(','));
  clipFrames.forEach((list, i) => {
    out.push((CLIP_LINE + i + 1) + ' ON F9 GOTO ' + list.map((k) => ENTRY_LINE + 2 * k).join(','));
  });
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
  all.forEach(([f, c, , m], i) => console.log(`  clip ${i + 1} ${f} ${c}${m ? ' mirrored' : ''}: ${clipFrames[i].length} frames`));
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
    if (f.rows.length !== SCREEN.rows || f.rows[0].length !== SCREEN.cols) {
      fails.push(`frame ${i} is ${f.rows[0].length}x${f.rows.length}, not ${SCREEN.cols}x${SCREEN.rows}`);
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
