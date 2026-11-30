// Prints art/designs.txt as a sheet (N per row) and checks sprite sizes.
// Usage: node tools/designs.js [perRow] [firstIndex] [count]
const fs = require('fs');
const path = require('path');
const SHOW = { '@': '@', h: '#', m: '*', p: '+', o: ':', l: '.', ' ': ' ' };
const perRow = +(process.argv[2] || 4), first = +(process.argv[3] || 0), count = +(process.argv[4] || 99);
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
  designs.push({ name: m[1], w, h, grid: Array(h - rows.length).fill('').concat(rows).map((r) => [...r.padEnd(w)].map((c) => SHOW[c]).join('')) });
}
const pick = designs.slice(first, first + count);
for (let r = 0; r < pick.length; r += perRow) {
  const row = pick.slice(r, r + perRow);
  console.log(row.map((d) => d.name.padEnd(d.w + 2)).join(''));
  for (let y = 0; y < row[0].h; y++) console.log(row.map((d) => d.grid[y] + '  ').join(''));
  console.log();
}
