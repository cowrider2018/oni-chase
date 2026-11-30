// Headless run of web/scene.js: plays the scene at 12 fps and prints frames.
// Usage: node tools/scene.js [script] [t1,t2,...]
//   script: one char per frame, L / R / - (turn left, right, straight); the
//   last char repeats. Default "-". Times in seconds, default 0.
const fs = require('fs');
const path = require('path');
const Scene = require('../web/scene.js');

const FPS = 12;
const anim = fs.readFileSync(path.join(__dirname, '..', 'art', 'anim.txt'), 'utf8');
const scene = Scene.create(anim);
const script = process.argv[2] || '-';
const times = (process.argv[3] || '0').split(',').map(Number);
const last = Math.round(Math.max(...times) * FPS);
const want = new Set(times.map((t) => Math.round(t * FPS)));
const TURN = { L: -1, R: 1, '-': 0 };
let ms = 0, shown = 0;
for (let f = 0; f <= last; f++) {
  if (want.has(f)) {
    const t0 = Date.now();
    const rows = scene.render();
    ms += Date.now() - t0; shown++;
    const s = scene.state;
    console.log(`--- t=${(f / FPS).toFixed(2)}s  x=${s.x.toFixed(1)} z=${s.z.toFixed(1)} heading=${(s.heading * 180 / Math.PI).toFixed(0)} ---`);
    console.log(rows.join('\n'));
  }
  scene.update(1 / FPS, TURN[script[Math.min(f, script.length - 1)]] ?? 0);
}
console.error(`${scene.width}x${scene.height}, camera ${scene.camHeight.toFixed(2)} m, ${(ms / shown).toFixed(1)} ms/frame`);
