// Headless run of web/scene.js: prints scene frames to the terminal.
// Usage: node tools/scene.js [t1,t2,...]   (times in seconds, default 0)
const fs = require('fs');
const path = require('path');
const Scene = require('../web/scene.js');

const anim = fs.readFileSync(path.join(__dirname, '..', 'art', 'anim.txt'), 'utf8');
const scene = Scene.create(anim);
const t0 = Date.now();
const times = (process.argv[2] || '0').split(',').map(Number);
for (const t of times) {
  console.log(`--- t=${t}s ---`);
  console.log(scene.frame(t).join('\n'));
}
console.error(`${scene.width}x${scene.height}, camera ${scene.camHeight.toFixed(2)} m, ${((Date.now() - t0) / times.length).toFixed(1)} ms/frame`);
