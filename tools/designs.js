// Prints art/designs.txt as a 4x4 sheet (each design next to its mirror) and checks sizes.
const fs = require('fs');
const path = require('path');
const SHOW = { '@': '@', h: '#', m: '*', p: '+', o: ':', l: '.', ' ': ' ' };
const txt = fs.readFileSync(path.join(__dirname, '..', 'art', 'designs.txt'), 'utf8').split(/\r?\n/);
const designs = [];
for (let i = 0; i < txt.length; i++) {
  const m = /^=FRAME (\S+) (\d+) (\d+)/.exec(txt[i]);
  if (!m) continue;
  const [w, h] = [+m[2], +m[3]];
  const rows = [];
  while (txt[++i].trim() !== '=END') rows.push(txt[i].replace(/\s+$/, ''));
  rows.forEach((r, k) => { if (r.length > w) throw new Error(`${m[1]} row ${k} is ${r.length} wide`); });
  if (rows.length > h) throw new Error(`${m[1]} has ${rows.length} rows`);
  const grid = Array(h - rows.length).fill('').concat(rows).map((r) => [...r.padEnd(w)].map((c) => SHOW[c]).join(''));
  designs.push({ name: m[1], grid });
}
for (let r = 0; r < designs.length; r += 4) {
  const row = designs.slice(r, r + 4);
  console.log(row.map((d) => d.name.padEnd(19)).join(' '));
  for (let y = 0; y < 8; y++)
    console.log(row.map((d) => d.grid[y] + '  ' + [...d.grid[y]].reverse().join('') + '         ').join(' '));
  console.log();
}
