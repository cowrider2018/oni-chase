// Headless run: prints selected frames of web/ANIM.BAS to the terminal.
// Usage: node tools/preview.js 0,12,15   (frame numbers, comma separated)
const fs = require('fs');
const path = require('path');
const TinyBasic = require('../web/basic.js');

const src = fs.readFileSync(path.join(__dirname, '..', 'web', 'ANIM.BAS'), 'utf8');
const want = new Set((process.argv[2] || '0').split(',').map(Number));
const last = Math.max(...want);

const m = TinyBasic.create(src, { frameLines: 36 });
const t0 = Date.now();
for (let n = 0; n <= last; ) {
  const r = m.run(1e7);
  if (r === 'done') { console.log('program ended'); break; }
  if (r !== 'frame') continue;
  const f = m.takeFrame();
  if (want.has(n)) console.log(`--- frame ${n} ${f[0].trim()} ---\n` + f.slice(6).map((l) => '|' + l.padEnd(59) + '|').join('\n'));
  n++;
}
console.log(`avg ${((Date.now() - t0) / (last + 1)).toFixed(1)} ms/frame`);
