/*
 * Scene prototype: a winding stone-paved road through a forest, seen from a
 * camera pitched 15 degrees down that follows the hero and turns with them,
 * with billboard props (street lamps, trees, bushes) that always show the
 * same face to the camera.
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
      // Square sheets say 'N px per cell'; text-mode sheets 'W x H px per cell'.
      const px = /([\d.]+)(?: x [\d.]+)? px per cell/.exec(lines[i]);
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
  // One winding road. Its centre line is x = roadX(z); the forest on both
  // sides cannot be entered.
  const ROAD = 2.6;          // half width of the road, metres
  const CURB = 0.28;         // curb band at each road edge
  const VERGE = 1.4;         // grass between the curb and the first trees
  const FOREST = 20;         // forest depth on each side (rows further back stay hidden)
  const BRICK_W = 1.0, BRICK_L = 0.5, MORTAR = 0.1;

  function roadX(z) { return 9 * Math.sin(z / 37) + 5 * Math.sin(z / 17 + 1.3); }
  function roadSlope(z) { return 9 / 37 * Math.cos(z / 37) + 5 / 17 * Math.cos(z / 17 + 1.3); }

  // Arc length along the centre line, tabulated every half metre.
  const ARC_STEP = 0.5, ARC_SPAN = 40000;
  const arcTable = new Float64Array(2 * ARC_SPAN + 1);
  for (let k = 1; k <= ARC_SPAN; k++) {
    const za = (k - 0.5) * ARC_STEP, zb = -(k - 0.5) * ARC_STEP;
    arcTable[ARC_SPAN + k] = arcTable[ARC_SPAN + k - 1] + ARC_STEP * Math.hypot(1, roadSlope(za));
    arcTable[ARC_SPAN - k] = arcTable[ARC_SPAN - k + 1] - ARC_STEP * Math.hypot(1, roadSlope(zb));
  }
  function arc(z) {
    const f = Math.max(-ARC_SPAN, Math.min(ARC_SPAN - 1, z / ARC_STEP));
    const k = Math.floor(f);
    return arcTable[ARC_SPAN + k] + (f - k) * (arcTable[ARC_SPAN + k + 1] - arcTable[ARC_SPAN + k]);
  }

  // Road coordinates of a ground point (first order about the centre line):
  // u across the road (+ to the right going +z), v along it.
  function roadUV(x, z) {
    const m = roadSlope(z), n = Math.hypot(1, m), dx = x - roadX(z);
    return { u: dx / n, v: arc(z) + dx * m / n };
  }

  // Ground materials. Values >= LINE are joints: they claim a cell at low
  // coverage while they are big enough on screen to be drawn as lines.
  const LINE = 4;
  function bricks(across, along) {
    // Running bond, long side across the road.
    const j = Math.floor(along / BRICK_L);
    const xo = across + (j & 1 ? BRICK_W / 2 : 0);
    const i = Math.floor(xo / BRICK_W);
    if (xo - i * BRICK_W < MORTAR || along - j * BRICK_L < MORTAR) return 4;
    return hash(i, j, 1) < 0.85 ? 0 : 1;
  }
  function groundDark(x, z) {
    const { u, v } = roadUV(x, z);
    const au = Math.abs(u);
    if (au < ROAD - CURB) return bricks(u, v);
    if (au < ROAD) {
      const k = Math.floor(v / 0.7);
      return v - k * 0.7 < 0.07 ? 6 : 2;
    }
    // Verge grass, then a darker forest floor; both with tufts on a jittered grid.
    const floor = au < ROAD + VERGE ? 1 : 2;
    const gi = Math.floor(x / 0.6), gj = Math.floor(z / 0.6);
    if (hash(gi, gj, 2) < 0.45) {
      const tx = (gi + 0.2 + hash(gi, gj, 3) * 0.6) * 0.6, tz = (gj + 0.2 + hash(gi, gj, 4) * 0.6) * 0.6;
      const ux = (x - tx) / 0.13, uz = (z - tz) / 0.13;
      if (ux * ux + uz * uz < 1) return floor + 1;
    }
    return floor;
  }

  // Flat tone of each material once its pattern is too small to draw:
  // pale road, curb lines, dotted grass.
  function groundFar(x, z) {
    const au = Math.abs(roadUV(x, z).u);
    return au < ROAD - CURB ? 0 : au < ROAD ? 3 : au < ROAD + VERGE ? 1 : 2;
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
  const PROP_SCALE = 0.5;   // every prop is drawn at half its modelled size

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

  // Props sit in fixed world slots, so they stay put as the camera moves.
  // Lamps line both road edges; the forest fills both sides past the verge.
  const LAMP_GAP = 13, TREE_CELL = 1.3;
  function propsNear(cx, cz, r) {
    const out = [];
    for (let k = Math.ceil((cz - r) / LAMP_GAP); k * LAMP_GAP <= cz + r; k++) {
      const z = k * LAMP_GAP, n = Math.hypot(1, roadSlope(z));
      for (const s of [-1, 1]) {
        const off = s * (ROAD + 0.35);
        out.push({ kind: 'lamp', x: roadX(z) + off * n, z, scale: 1 });   // u = off
      }
    }
    for (let i = Math.floor((cx - r) / TREE_CELL); i * TREE_CELL <= cx + r; i++) {
      for (let j = Math.floor((cz - r) / TREE_CELL); j * TREE_CELL <= cz + r; j++) {
        const x = (i + 0.1 + hash(i, j, 12) * 0.8) * TREE_CELL;
        const z = (j + 0.1 + hash(i, j, 13) * 0.8) * TREE_CELL;
        const au = Math.abs(roadUV(x, z).u);
        if (au < ROAD + VERGE || au > ROAD + VERGE + FOREST) continue;
        const h = hash(i, j, 11);
        // The first rows of the forest edge are dense; deeper in, gaps open up.
        if (h > (au < ROAD + VERGE + 4 ? 0.9 : 0.65)) continue;
        // Forest trees grow past the half-size decorations: about 1.5 to 2.4 m.
        const kind = h < 0.08 ? 'bush' : h < 0.45 ? 'pine' : 'tree';
        const scale = kind === 'bush' ? 1 + hash(i, j, 14) * 0.5 : 1.3 + hash(i, j, 14) * 0.7;
        out.push({ kind, x, z, scale });
      }
    }
    return out;
  }

  // ---------- camera and frame ----------
  // The hero moves on (x, z) with a heading (radians, 0 = +z, positive turns
  // right). The camera sits behind and above the hero and looks along the heading.
  // Standing still is the rest state: move 1 runs forward, move -1 steps back
  // behind a raised guard, and turning works in any of the three. Turning,
  // on the spot or running, plays the leaning TURN-L / TURN-R run; stepping
  // back keeps the guard up.
  function create(animTxt, opts = {}) {
    const W = opts.width || 120, H = opts.height || 80;
    const F = opts.focal || 56;                  // columns per unit of ray slope
    const ASPECT = opts.aspect || 1;             // cell height / cell width
    const FY = F / ASPECT;                       // rows per unit of ray slope
    const PITCH = (opts.pitch ?? 15) * Math.PI / 180;
    const SPEED = opts.speed ?? 5;               // running, metres per second
    const BACK = opts.backSpeed ?? 1.2;          // stepping back behind the guard
    const TURN = (opts.turnRate ?? 75) * Math.PI / 180;   // radians per second
    const FAR = opts.far || 90;
    const SS = 3;                                // supersamples per cell edge
    const sinP = Math.sin(PITCH), cosP = Math.cos(PITCH);
    const cx = W / 2, cy = H / 2;

    const anim = parseAnim(animTxt);
    const takes = {};
    for (const [k, name] of [['run', 'RUN'], ['left', 'TURN-L'], ['right', 'TURN-R'], ['idle', 'IDLE'], ['guard', 'GUARD']]) {
      takes[k] = takeFrames(anim, name);
      if (!takes[k].length) throw new Error(`anim.txt has no ${name} take`);
    }
    const run = takes.run;
    const hw = run[0].w, hh = run[0].h;
    // Hero anchor: lowest occupied row (feet) and horizontal centre of the RUN take.
    let foot = 0, minX = hw, maxX = 0;
    for (const f of run) for (let i = 0; i < f.dark.length; i++) if (f.dark[i]) {
      const x = i % hw, y = (i / hw) | 0;
      foot = Math.max(foot, y); minX = Math.min(minX, x); maxX = Math.max(maxX, x);
    }
    const footRow = opts.footRow ?? H - 4;
    const heroLeft = Math.round(cx - (minX + maxX + 1) / 2);
    const heroTop = footRow - foot;
    // Hero is drawn 1:1, so its feet sit where one cell is cellM metres wide:
    // that fixes the depth of the feet and therefore the camera height.
    const dHero = F * anim.cellM;
    const vFoot = (footRow + 0.5 - cy) / FY;
    const camH = dHero * (sinP + vFoot * cosP);
    const heroAhead = dHero * (cosP - vFoot * sinP);

    const dark = new Int8Array(W * H);
    // Start on the centre line, facing along the road.
    const state = { x: roadX(6), z: 6, heading: Math.atan(roadSlope(6)), t: 0, move: 0, turn: 0, take: 'idle' };
    const KEEP_OUT = ROAD - 0.35;                // the hero's feet stay on the paving

    function takeFor(move, turn) {
      if (move < 0) return 'guard';
      if (turn) return turn < 0 ? 'left' : 'right';
      return move > 0 ? 'run' : 'idle';
    }

    // Advance dt seconds. move: 1 forward, 0 stand, -1 back; turn: -1 left, 0, 1 right.
    function update(dt, move, turn) {
      const take = takeFor(move, turn);
      // A new take starts from its first frame; RUN and the turns share the leg
      // cycle, so switching between them keeps the stride going.
      const runs = (k) => k === 'run' || k === 'left' || k === 'right';
      if (take !== state.take && !(runs(take) && runs(state.take))) state.t = 0;
      state.take = take;
      state.move = move;
      state.turn = turn;
      state.heading += turn * TURN * dt;
      const v = move > 0 ? SPEED : move < 0 ? -BACK : 0;
      state.x += Math.sin(state.heading) * v * dt;
      state.z += Math.cos(state.heading) * v * dt;
      // The forest cannot be entered: push the hero back onto the road.
      const { u } = roadUV(state.x, state.z);
      if (Math.abs(u) > KEEP_OUT) state.x = roadX(state.z) + Math.sign(u) * KEEP_OUT * Math.hypot(1, roadSlope(state.z));
      state.t += dt;
    }

    function camera() {
      const fx = Math.sin(state.heading), fz = Math.cos(state.heading);
      return { x: state.x - fx * heroAhead, z: state.z - fz * heroAhead, fx, fz, rx: fz, rz: -fx };
    }

    function project(c, x, y, z) {               // world -> screen col, row, depth
      const wx = x - c.x, wz = z - c.z;
      const lx = wx * c.rx + wz * c.rz, lz = wx * c.fx + wz * c.fz, ry = y - camH;
      const d = lz * cosP - ry * sinP;
      const up = ry * cosP + lz * sinP;
      return { sx: cx + F * lx / d, sy: cy - FY * up / d, d };
    }

    function drawGround(c) {
      for (let row = 0; row < H; row++) {
        // Depth change across this row tells whether joints are still big enough to draw.
        const vTop = (row - cy) / FY, vBot = (row + 1 - cy) / FY;
        const zAt = (v) => camH / (sinP + v * cosP) * (cosP - v * sinP);
        const sharp = sinP + vTop * cosP > 0 && zAt(vTop) - zAt(vBot) < BRICK_L / 1.6;
        for (let col = 0; col < W; col++) {
          let s = 0, n = 0, lines = 0, lineDark = 0, sky = 0;
          for (let a = 0; a < SS; a++) {
            const v = (row + (a + 0.5) / SS - cy) / FY;
            const den = sinP + v * cosP;
            for (let b = 0; b < SS; b++) {
              n++;
              if (den <= 0) { sky++; continue; }
              const t = camH / den;
              const lx = t * (col + (b + 0.5) / SS - cx) / F;
              const lz = t * (cosP - v * sinP);
              const x = c.x + lx * c.rx + lz * c.fx, z = c.z + lx * c.rz + lz * c.fz;
              const g = sharp ? groundDark(x, z) : groundFar(x, z);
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
      const hr = Math.floor(cy - FY * sinP / cosP);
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

    const hits = new Int8Array(8);
    function rasterProp(prims, scale, px, py, d) {
      const s = F / d * scale;                   // columns per prop metre
      const sv = s / ASPECT;                     // rows per prop metre
      const b = prims.bounds;
      const left = Math.floor(px + b.x0 * s) - 1, right = Math.ceil(px + b.x1 * s) + 1;
      const top = Math.floor(py - b.y1 * sv) - 1, bottom = Math.ceil(py) + 1;
      const w = right - left, h = bottom - top;
      if (w <= 0 || h <= 0 || right < 0 || left >= W || bottom < 0 || top >= H) return;
      const cells = new Int8Array(w * h);
      const fade = d > 40 ? 2 : d > 20 ? 1 : 0;
      // Fewer samples once a prop is small on screen; the last primitive drawn wins.
      const ss = s < 6 ? 1 : s < 14 ? 2 : SS;
      const y0 = Math.max(0, -top), y1 = Math.min(h, H - top), x0 = Math.max(0, -left), x1 = Math.min(w, W - left);
      for (let y = y0; y < y1; y++) for (let x = x0; x < x1; x++) {
        let cover = 0, thin = 0;
        hits.fill(0);
        for (let a = 0; a < ss; a++) for (let c = 0; c < ss; c++) {
          const lx = (left + x + (c + 0.5) / ss - px) / s;
          const ly = (py - (top + y + (a + 0.5) / ss)) / sv;
          let hit = null;
          for (let k = prims.length - 1; k >= 0; k--) if (inPrim(prims[k], lx, ly)) { hit = prims[k]; break; }
          if (!hit) continue;
          cover++;
          if (hit.thin) thin++;
          hits[typeof hit.dark === 'function' ? hit.dark(lx, ly) : hit.dark]++;
        }
        if (cover < 0.4 * ss * ss && !(thin && thin === cover)) continue;
        let best = 1;
        for (let k = 1; k < 8; k++) if (hits[k] > hits[best]) best = k;
        cells[y * w + x] = best === LIT ? LIT : Math.max(1, best - (best > 2 ? fade : 0));
      }
      stamp(cells, left, top, w, h);
    }

    function render() {
      const c = camera();
      drawGround(c);
      const items = [];
      for (const p of propsNear(c.x, c.z, FAR)) {
        const q = project(c, p.x, 0, p.z);
        if (q.d > 0.6 && q.d < FAR && q.sx > -20 && q.sx < W + 20) items.push({ ...p, ...q });
      }
      items.push({ kind: 'hero', d: dHero });
      items.sort((a, b) => b.d - a.d);
      const take = takes[state.take];
      const hf = take[Math.floor(state.t * 12 + 1e-6) % take.length];
      for (const it of items) {
        if (it.kind === 'hero') stamp(hf.dark, heroLeft, heroTop, hw, hh);
        else rasterProp(PROPS[it.kind], it.scale * PROP_SCALE, it.sx, it.sy, it.d);
      }
      return toRows();
    }

    // Every prop kind side by side at depth d, for checking shapes.
    function gallery(d) {
      dark.fill(0);
      const kinds = Object.keys(PROPS);
      kinds.forEach((k, i) => rasterProp(PROPS[k], PROP_SCALE, (i + 0.5) * W / kinds.length, H - 2, d));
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

    return { width: W, height: H, state, update, render, gallery, camHeight: camH, roadX };
  }

  return { create, SHADES, PROPS };
});
