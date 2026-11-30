/*
 * Scene prototype: a stone-paved road through grass, seen from a camera
 * pitched 30 degrees down, with billboard props (street lamps, trees, bushes)
 * that always show the same face to the camera, and the hero running.
 *
 * Everything is computed as a grid of darkness values 0..6, shown with the
 * six shade chars. The maths is kept to plain arithmetic so it can be ported
 * to BASIC later. Runs in the browser (web/scene.html) and in Node
 * (tools/scene.js prints frames to the terminal).
 */
(function (root, factory) {
  if (typeof module === 'object' && module.exports) module.exports = factory();
  else root.Scene = factory();
})(typeof self !== 'undefined' ? self : this, function () {
  'use strict';

  const SHADES = ' .:+*#@';                       // darkness 0..6
  const ART = { ' ': 0, l: 1, o: 2, p: 3, m: 4, h: 5, '@': 6 };
  const ORTHO_M_PER_PX = 4.375 / 800;             // SilCam ortho scale / render width

  // ---------- hero frames from art/anim.txt ----------
  function parseAnim(txt) {
    const lines = txt.split(/\r?\n/), frames = new Map();
    let pxPerCell = 10.2;
    for (let i = 0; i < lines.length; i++) {
      const px = /([\d.]+) px per cell/.exec(lines[i]);
      if (px) pxPerCell = +px[1];
      const m = /^=FRAME (\S+) (\d+) (\d+)/.exec(lines[i]);
      if (!m) continue;
      const w = +m[2], h = +m[3], rows = [];
      while (lines[++i].trim() !== '=END') rows.push(lines[i].replace(/\s+$/, ''));
      const grid = Array(h - rows.length).fill('').concat(rows);
      const dark = new Int8Array(w * h);
      grid.forEach((r, y) => { for (let x = 0; x < r.length && x < w; x++) dark[y * w + x] = ART[r[x]] || 0; });
      frames.set(m[1], { w, h, dark });
    }
    return { frames, cellM: pxPerCell * ORTHO_M_PER_PX };
  }

  function takeFrames(anim, take) {
    const out = [];
    for (const [name, f] of anim.frames) if (name.startsWith(take + '-') && /-\d+$/.test(name)) out.push(f);
    return out;
  }

  // ---------- hashing ----------
  function hash(a, b, c) {
    let h = (a * 374761393 + b * 668265263 + (c || 0) * 2147483647) | 0;
    h = Math.imul(h ^ (h >>> 13), 1274126177);
    return ((h ^ (h >>> 16)) >>> 0) / 4294967296;
  }

  // ---------- world ----------
  const ROAD = 2.4;          // half width of the road, metres
  const CURB = 0.28;         // curb band at each road edge
  const BRICK_W = 0.5, BRICK_L = 0.25, MORTAR = 0.05;

  // Ground materials. Values >= LINE are joints: they claim a cell at low
  // coverage while they are big enough on screen to be drawn as lines.
  const LINE = 4;
  function groundDark(x, z) {
    const ax = Math.abs(x);
    if (ax < ROAD - CURB) {
      // Running bond, long side across the road.
      const j = Math.floor(z / BRICK_L);
      const xo = x + (j & 1 ? BRICK_W / 2 : 0);
      const i = Math.floor(xo / BRICK_W);
      const fx = xo - i * BRICK_W, fz = z - j * BRICK_L;
      if (fx < MORTAR || fz < MORTAR) return 4;
      return hash(i, j, 1) < 0.85 ? 0 : 1;
    }
    if (ax < ROAD) {
      const k = Math.floor(z / 0.7);
      return z - k * 0.7 < 0.07 ? 6 : 2;
    }
    // Grass: an even field of dots with tufts scattered on a jittered grid.
    const gi = Math.floor(x / 0.6), gj = Math.floor(z / 0.6);
    if (hash(gi, gj, 2) < 0.45) {
      const tx = (gi + 0.2 + hash(gi, gj, 3) * 0.6) * 0.6, tz = (gj + 0.2 + hash(gi, gj, 4) * 0.6) * 0.6;
      const dx = (x - tx) / 0.13, dz = (z - tz) / 0.2;
      if (dx * dx + dz * dz < 1) return 2;
    }
    return 1;
  }

  // Flat tone of each material once its pattern is too small to draw:
  // pale road, curb lines, dotted grass.
  function groundFar(x) {
    const ax = Math.abs(x);
    return ax < ROAD - CURB ? 0 : ax < ROAD ? 3 : 1;
  }

  // Billboard props: primitives in metres, x right, y up from the base point.
  // dark may be a number or a function of local (x, y). thin parts claim a
  // cell at low coverage so poles stay one unbroken line.
  function leafy(base, cx, cy) {
    // Light from the upper left: lit rim, body, shaded lower right, a few leaf flecks.
    return (x, y) => {
      const side = (x - cx) * 0.7 - (y - cy);
      let d = base + (side > 0.45 ? 1 : side < -0.5 ? -1 : 0);
      const r = hash(Math.floor((x + 9) / 0.22), Math.floor((y + 9) / 0.18), 7);
      if (r > 0.93) d += 1;
      return Math.max(2, Math.min(5, d));
    };
  }
  const LIT = 7;            // paper colour inside a sprite (a lit lamp)
  const PROPS = {
    lamp: [
      { rect: [-0.16, 0, 0.16, 0.3], dark: 5 },
      { rect: [-0.05, 0, 0.05, 3.0], dark: 5, thin: true },
      { rect: [-0.26, 2.95, 0.26, 3.6], dark: 5 },
      { rect: [-0.16, 3.05, 0.16, 3.5], dark: LIT },
      { tri: [-0.4, 3.58, 0.4, 3.58, 0, 3.88], dark: 5 },
    ],
    tree: [
      { rect: [-0.08, 0, 0.08, 1.05], dark: 5, thin: true },
      { ell: [0, 1.6, 0.66, 0.55], dark: leafy(3, 0, 1.6) },
      { ell: [0.08, 2.05, 0.42, 0.34], dark: leafy(3, 0, 1.6) },
      { ell: [-0.52, 1.55, 0.38, 0.36], dark: leafy(3, 0, 1.6) },
      { ell: [0.52, 1.5, 0.4, 0.38], dark: leafy(3, 0, 1.6) },
      { ell: [-0.25, 1.17, 0.42, 0.28], dark: leafy(3, 0, 1.6) },
      { ell: [0.3, 1.15, 0.38, 0.28], dark: leafy(3, 0, 1.6) },
    ],
    pine: [
      { rect: [-0.07, 0, 0.07, 0.5], dark: 5, thin: true },
      { tri: [-0.72, 0.4, 0.72, 0.4, 0, 1.35], dark: leafy(4, 0, 0.75) },
      { tri: [-0.56, 0.95, 0.56, 0.95, 0, 1.85], dark: leafy(4, 0, 1.25) },
      { tri: [-0.4, 1.48, 0.4, 1.48, 0, 2.35], dark: leafy(4, 0, 1.75) },
    ],
    bush: [
      { ell: [0, 0.28, 0.55, 0.3], dark: leafy(3, 0, 0.3) },
      { ell: [0.25, 0.4, 0.3, 0.22], dark: leafy(3, 0, 0.3) },
    ],
  };

  function inPrim(p, x, y) {
    if (p.rect) { const [a, b, c, d] = p.rect; return x >= a && x < c && y >= b && y < d; }
    if (p.ell) { const [cx, cy, rx, ry] = p.ell, u = (x - cx) / rx, v = (y - cy) / ry; return u * u + v * v < 1; }
    const [x0, y0, x1, , x2, y2] = p.tri;       // flat base y0, apex (x2, y2)
    if (y < y0 || y > y2) return false;
    const k = (y - y0) / (y2 - y0);
    return x >= x0 + (x2 - x0) * k && x <= x1 + (x2 - x1) * k;
  }
  function primBounds(prims) {
    let x0 = 0, x1 = 0, y1 = 0;
    for (const p of prims) {
      const xs = p.rect ? [p.rect[0], p.rect[2]] : p.ell ? [p.ell[0] - p.ell[2], p.ell[0] + p.ell[2]] : [p.tri[0], p.tri[2]];
      const top = p.rect ? p.rect[3] : p.ell ? p.ell[1] + p.ell[3] : p.tri[5];
      x0 = Math.min(x0, xs[0]); x1 = Math.max(x1, xs[1]); y1 = Math.max(y1, top);
    }
    return { x0, x1, y1 };
  }
  for (const k in PROPS) PROPS[k].bounds = primBounds(PROPS[k]);

  // Props are laid out in fixed slots along the road, so they stay put as the camera moves.
  const LAMP_GAP = 12, TREE_GAP = 3.2;
  function propsBetween(z0, z1) {
    const out = [];
    for (let k = Math.ceil(z0 / LAMP_GAP); k * LAMP_GAP < z1; k++) {
      for (const s of [-1, 1]) out.push({ kind: 'lamp', x: s * (ROAD + 0.45), z: k * LAMP_GAP, scale: 1 });
    }
    for (let k = Math.ceil(z0 / TREE_GAP); k * TREE_GAP < z1; k++) {
      for (const s of [-1, 1]) {
        const r = hash(k, s, 11);
        if (r < 0.2) continue;
        const z = k * TREE_GAP + (hash(k, s, 12) - 0.5) * 1.6;
        if (Math.abs(z - Math.round(z / LAMP_GAP) * LAMP_GAP) < 1.2 && hash(k, s, 15) < 0.8) continue;
        const kind = r < 0.35 ? 'bush' : r < 0.72 ? 'tree' : 'pine';
        const near = kind === 'bush' ? 0.9 : 1.6;
        const x = s * (ROAD + near + hash(k, s, 13) * 4.5);
        out.push({ kind, x, z, scale: 0.8 + hash(k, s, 14) * 0.45 });
      }
    }
    return out;
  }

  // ---------- camera and frame ----------
  function create(animTxt, opts = {}) {
    const W = opts.width || 120, H = opts.height || 80;
    const F = opts.focal || 56;                  // cells per unit of ray slope
    const PITCH = (opts.pitch ?? 30) * Math.PI / 180;
    const SPEED = opts.speed ?? 5;               // metres per second
    const FAR = opts.far || 90;
    const SS = 3;                                // supersamples per cell edge
    const sinP = Math.sin(PITCH), cosP = Math.cos(PITCH);
    const cx = W / 2, cy = H / 2;

    const anim = parseAnim(animTxt);
    const run = takeFrames(anim, 'RUN');
    const hw = run[0].w, hh = run[0].h;
    // Hero anchor: lowest occupied row (feet) and horizontal centre of the RUN take.
    let foot = 0, minX = hw, maxX = 0;
    for (const f of run) for (let i = 0; i < f.dark.length; i++) if (f.dark[i]) {
      const x = i % hw, y = (i / hw) | 0;
      foot = Math.max(foot, y); minX = Math.min(minX, x); maxX = Math.max(maxX, x);
    }
    const footRow = H - 4;
    const heroLeft = Math.round(cx - (minX + maxX + 1) / 2);
    const heroTop = footRow - foot;
    // Hero is drawn 1:1, so its feet sit where one cell is cellM metres wide:
    // that fixes the depth of the feet and therefore the camera height.
    const dHero = F * anim.cellM;
    const vFoot = (footRow + 0.5 - cy) / F;
    const camH = dHero * (sinP + vFoot * cosP);
    const heroAhead = dHero * (cosP - vFoot * sinP);

    const dark = new Int8Array(W * H);

    function project(x, y, z, camZ) {           // world -> screen col, row, depth
      const rz = z - camZ, ry = y - camH;
      const d = rz * cosP - ry * sinP;
      const up = ry * cosP + rz * sinP;
      return { sx: cx + F * x / d, sy: cy - F * up / d, d };
    }

    function drawGround(camZ) {
      for (let row = 0; row < H; row++) {
        // Depth change across this row tells whether joints are still big enough to draw.
        const vTop = (row - cy) / F, vBot = (row + 1 - cy) / F;
        const zAt = (v) => camH / (sinP + v * cosP) * (cosP - v * sinP);
        const sharp = sinP + vTop * cosP > 0 && zAt(vTop) - zAt(vBot) < BRICK_L / 1.6;
        for (let col = 0; col < W; col++) {
          let s = 0, n = 0, lines = 0, lineDark = 0, sky = 0;
          for (let a = 0; a < SS; a++) {
            const v = (row + (a + 0.5) / SS - cy) / F;
            const den = sinP + v * cosP;
            for (let b = 0; b < SS; b++) {
              n++;
              if (den <= 0) { sky++; continue; }
              const t = camH / den;
              const u = (col + (b + 0.5) / SS - cx) / F;
              const z = camZ + t * (cosP - v * sinP);
              const g = sharp ? groundDark(t * u, z) : groundFar(t * u);
              s += g;
              if (g >= LINE) { lines++; lineDark = Math.max(lineDark, g); }
            }
          }
          let v;
          if (sky === n) v = 0;
          else if (sharp && lines >= 2) v = lineDark - 1;
          else v = Math.round(s / (n - sky));
          dark[row * W + col] = Math.max(0, Math.min(6, v));
        }
      }
      const hr = Math.floor(cy - F * sinP / cosP);
      if (hr >= 0 && hr < H) for (let col = 0; col < W; col++) dark[hr * W + col] = 2;
    }

    // Stamp a sprite (darkness grid) with a one-cell blank halo so it reads against the ground.
    function stamp(cells, left, top, w, h) {
      for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
        if (!cells[y * w + x]) continue;
        for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) {
          const sx = left + x + dx, sy = top + y + dy;
          const nx = x + dx, ny = y + dy;
          if (nx >= 0 && ny >= 0 && nx < w && ny < h && cells[ny * w + nx]) continue;
          if (sx >= 0 && sy >= 0 && sx < W && sy < H) dark[sy * W + sx] = 0;
        }
      }
      for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
        const v = cells[y * w + x];
        const sx = left + x, sy = top + y;
        if (v && sx >= 0 && sy >= 0 && sx < W && sy < H) dark[sy * W + sx] = v === LIT ? 0 : v;
      }
    }

    function rasterProp(prims, scale, px, py, d) {
      const s = F / d * scale;                   // cells per prop metre
      const b = prims.bounds;
      const left = Math.floor(px + b.x0 * s) - 1, right = Math.ceil(px + b.x1 * s) + 1;
      const top = Math.floor(py - b.y1 * s) - 1, bottom = Math.ceil(py) + 1;
      const w = right - left, h = bottom - top;
      if (w <= 0 || h <= 0 || right < 0 || left >= W || bottom < 0 || top >= H) return;
      const cells = new Int8Array(w * h);
      const fade = d > 45 ? 2 : d > 25 ? 1 : 0;
      for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
        let cover = 0, thin = 0;
        const hits = new Int8Array(8);
        for (let a = 0; a < SS; a++) for (let c = 0; c < SS; c++) {
          const lx = (left + x + (c + 0.5) / SS - px) / s;
          const ly = (py - (top + y + (a + 0.5) / SS)) / s;
          let hit = null;
          for (const p of prims) if (inPrim(p, lx, ly)) hit = p;
          if (!hit) continue;
          cover++;
          if (hit.thin) thin++;
          hits[typeof hit.dark === 'function' ? hit.dark(lx, ly) : hit.dark]++;
        }
        if (cover < 0.4 * SS * SS && !(thin && thin === cover)) continue;
        let best = 1;
        for (let k = 1; k < 8; k++) if (hits[k] > hits[best]) best = k;
        cells[y * w + x] = best === LIT ? LIT : Math.max(1, best - (best > 2 ? fade : 0));
      }
      stamp(cells, left, top, w, h);
    }

    function frame(t) {
      const camZ = t * SPEED;
      drawGround(camZ);
      const heroZ = camZ + heroAhead;
      const items = propsBetween(camZ + 0.5, camZ + FAR).map((p) => ({ ...p, ...project(p.x, 0, p.z, camZ) }));
      items.push({ kind: 'hero', z: heroZ, d: dHero });
      items.sort((a, b) => b.d - a.d);
      const hf = run[Math.floor(t * 12) % run.length];
      for (const it of items) {
        if (it.kind === 'hero') stamp(hf.dark, heroLeft, heroTop, hw, hh);
        else if (it.d > 0.6) rasterProp(PROPS[it.kind], it.scale, it.sx, it.sy, it.d);
      }
      return toRows();
    }

    // Every prop kind side by side at depth d, for checking shapes.
    function gallery(d) {
      dark.fill(0);
      const kinds = Object.keys(PROPS);
      kinds.forEach((k, i) => rasterProp(PROPS[k], 1, (i + 0.5) * W / kinds.length, H - 2, d));
      return toRows();
    }
    function toRows() {
      const rows = [];
      for (let y = 0; y < H; y++) {
        let r = '';
        for (let x = 0; x < W; x++) r += SHADES[dark[y * W + x]];
        rows.push(r);
      }
      return rows;
    }

    return { width: W, height: H, frame, gallery, camHeight: camH };
  }

  return { create, SHADES, PROPS };
});
