/*
 * Scene prototype: a winding road through a forest, seen from a camera
 * pitched 15 degrees down that follows the hero and turns with them, with
 * billboard props (trees, bushes) that always show the same face to the
 * camera. The road meets the forest directly, with no curb or verge, and its
 * surface is drawn as staggered dashes across the road.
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
  // The road lies on a grid: straight stretches along the axes, joined by
  // bends that turn it 90 degrees along an arc and straighten it onto the next
  // axis. It never heads back (-z), so it cannot cross itself. The forest on
  // both sides cannot be entered.
  const ROAD = 2.6;          // half width of the road, metres
  const FOREST = 20;         // forest depth on each side (rows further back stay hidden)
  // Road texture: dashes across the road every DASH_GAP metres along it,
  // DASH_ON long with DASH_OFF gaps, each row offset by half a period.
  const DASH_GAP = 1.0, DASH_W = 0.12, DASH_ON = 1.0, DASH_OFF = 0.6;
  const GRID = 10;           // metres; every corner of the road lies on this grid
  const BEND_R = GRID;       // radius of every bend
  const STRAIGHT = [3, 8];   // straight lengths between bends, in grid units

  // Pieces in order along the road; s0 is the distance along it at the start.
  // Directions: 0 +z, 1 +x, 2 -z, 3 -x (each a quarter turn to the right).
  const DX = [0, 1, 0, -1], DZ = [1, 0, -1, 0];
  const PIECES = [];
  (function layRoad() {
    let x = 0, z = -4 * GRID, dir = 0, s = 0;
    for (let k = 0; k < 400; k++) {
      const len = k === 0 ? 10 * GRID
        : GRID * (STRAIGHT[0] + Math.floor(hash(k, 0, 21) * (STRAIGHT[1] - STRAIGHT[0] + 1)));
      PIECES.push({ x0: x, z0: z, dir, len, s0: s,
        box: [Math.min(x, x + DX[dir] * len), Math.min(z, z + DZ[dir] * len), Math.max(x, x + DX[dir] * len), Math.max(z, z + DZ[dir] * len)] });
      x += DX[dir] * len; z += DZ[dir] * len; s += len;
      // Heading +z the bend goes either way; heading +x or -x it turns back to +z.
      const turn = dir === 0 ? (hash(k, 0, 22) < 0.5 ? -1 : 1) : dir === 1 ? -1 : 1;
      const nd = (dir + turn + 4) % 4;
      // The centre lies on the turning side: right of direction d is (DZ[d], -DX[d]).
      const cx = x + turn * DZ[dir] * BEND_R, cz = z - turn * DX[dir] * BEND_R;
      const ex = cx - turn * DZ[nd] * BEND_R, ez = cz + turn * DX[nd] * BEND_R;
      PIECES.push({ cx, cz, turn, e0: [x - cx, z - cz], e1: [ex - cx, ez - cz], s0: s,
        box: [cx - BEND_R, cz - BEND_R, cx + BEND_R, cz + BEND_R] });
      x = ex; z = ez; dir = nd; s += BEND_R * Math.PI / 2;
    }
  })();

  function piecesNear(x, z, r) {
    return PIECES.filter((p) => x > p.box[0] - r && x < p.box[2] + r && z > p.box[1] - r && z < p.box[3] + r);
  }
  let active = piecesNear(0, 0, 200);

  // Road coordinates of a ground point: u across the road (+ to the right of
  // the direction of travel), v the distance along it. The nearest piece wins.
  function roadUV(x, z, pieces = active) {
    let bu = Infinity, bv = 0;
    for (const p of pieces) {
      let u, v;
      if (p.e0) {
        const wx = x - p.cx, wz = z - p.cz;
        const a = wx * p.e0[0] + wz * p.e0[1], b = wx * p.e1[0] + wz * p.e1[1];
        if (a < 0 || b < 0) continue;            // outside the bend's quarter: the straights cover it
        u = -p.turn * (Math.hypot(wx, wz) - BEND_R);
        v = p.s0 + BEND_R * Math.atan2(b, a);
      } else {
        const dx = DX[p.dir], dz = DZ[p.dir], wx = x - p.x0, wz = z - p.z0;
        const t = wx * dx + wz * dz, side = wx * dz - wz * dx;
        const tc = Math.max(0, Math.min(p.len, t));
        u = t === tc ? side : (side < 0 ? -1 : 1) * Math.hypot(side, t - tc);
        v = p.s0 + tc;
      }
      if (Math.abs(u) < Math.abs(bu)) { bu = u; bv = v; }
    }
    return { u: bu, v: bv };
  }

  // Ground materials. Values >= LINE are joints: they claim a cell at low
  // coverage while they are big enough on screen to be drawn as lines.
  const LINE = 4;
  function dashes(across, along) {
    const j = Math.floor(along / DASH_GAP);
    if (along - j * DASH_GAP >= DASH_W) return 0;
    const period = DASH_ON + DASH_OFF;
    const xo = across + (j & 1 ? period / 2 : 0);
    return xo - Math.floor(xo / period) * period < DASH_ON ? LINE : 0;
  }
  function groundDark(x, z) {
    const { u, v } = roadUV(x, z);
    const au = Math.abs(u);
    if (au < ROAD) return dashes(u, v);
    // Forest floor with tufts on a jittered grid.
    const floor = 2;
    const gi = Math.floor(x / 0.6), gj = Math.floor(z / 0.6);
    if (hash(gi, gj, 2) < 0.45) {
      const tx = (gi + 0.2 + hash(gi, gj, 3) * 0.6) * 0.6, tz = (gj + 0.2 + hash(gi, gj, 4) * 0.6) * 0.6;
      const ux = (x - tx) / 0.13, uz = (z - tz) / 0.13;
      if (ux * ux + uz * uz < 1) return floor + 1;
    }
    return floor;
  }

  // Flat tone of each material once its pattern is too small to draw:
  // blank road, dotted forest floor.
  function groundFar(x, z) {
    const au = Math.abs(roadUV(x, z).u);
    return au < ROAD ? 0 : 2;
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
  const PROPS = {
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
  // The forest fills both sides from the road edge.
  const TREE_CELL = 1.3, EDGE = 0.3;   // trunks keep EDGE metres off the road
  function propsNear(cx, cz, r) {
    const out = [];
    for (let i = Math.floor((cx - r) / TREE_CELL); i * TREE_CELL <= cx + r; i++) {
      for (let j = Math.floor((cz - r) / TREE_CELL); j * TREE_CELL <= cz + r; j++) {
        const x = (i + 0.1 + hash(i, j, 12) * 0.8) * TREE_CELL;
        const z = (j + 0.1 + hash(i, j, 13) * 0.8) * TREE_CELL;
        const au = Math.abs(roadUV(x, z).u);
        if (au < ROAD + EDGE || au > ROAD + FOREST) continue;
        const h = hash(i, j, 11);
        // The first rows of the forest edge are dense; deeper in, gaps open up.
        if (h > (au < ROAD + 4 ? 0.9 : 0.65)) continue;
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
  // back keeps the guard up. Leaving the road crashes into the forest: the
  // hero rolls (ROLL, 2 s), lies face down (DOWN, 1 s), then the game restarts.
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
    for (const [k, name] of [['run', 'RUN'], ['left', 'TURN-L'], ['right', 'TURN-R'], ['idle', 'IDLE'], ['guard', 'GUARD'], ['roll', 'ROLL'], ['down', 'DOWN']]) {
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
    // Start on the centre line, facing along the road. crash is the time since
    // the hero left the road, or -1 while on it.
    const START = { x: 0, z: 6, heading: 0, t: 0, move: 0, turn: 0, take: 'idle', crash: -1 };
    const state = { ...START };
    const KEEP_OUT = ROAD - 0.35;                // past this the hero is in the forest
    const ROLL_S = 2, DOWN_S = 1;                // crash: seconds rolling, then lying down

    function takeFor(move, turn) {
      if (move < 0) return 'guard';
      if (turn) return turn < 0 ? 'left' : 'right';
      return move > 0 ? 'run' : 'idle';
    }

    // Advance dt seconds. move: 1 forward, 0 stand, -1 back; turn: -1 left, 0, 1 right.
    // Returns 'crash' on the step that leaves the road, 'restart' when the crash
    // is over and the game starts again, and nothing otherwise. Input is ignored
    // during a crash.
    function update(dt, move, turn) {
      if (state.crash >= 0) {
        state.crash += dt;
        if (state.crash >= ROLL_S + DOWN_S - 1e-6) { Object.assign(state, START); return 'restart'; }
        const take = state.crash < ROLL_S - 1e-6 ? 'roll' : 'down';
        if (take !== state.take) state.t = 0; else state.t += dt;
        state.take = take;
        return;
      }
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
      state.t += dt;
      if (Math.abs(roadUV(state.x, state.z, piecesNear(state.x, state.z, ROAD + 1)).u) > KEEP_OUT) {
        Object.assign(state, { crash: 0, take: 'roll', t: 0, move: 0, turn: 0 });
        return 'crash';
      }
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
        const sharp = sinP + vTop * cosP > 0 && zAt(vTop) - zAt(vBot) < DASH_GAP / 1.6;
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
        if (v && sx >= 0 && sy >= 0 && sx < W && sy < H) dark[sy * W + sx] = v;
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
        cells[y * w + x] = Math.max(1, best - (best > 2 ? fade : 0));
      }
      stamp(cells, left, top, w, h);
    }

    function render() {
      const c = camera();
      drawGround(c);
      const items = [];
      active = piecesNear(c.x, c.z, FAR + ROAD + FOREST);
      for (const p of propsNear(c.x, c.z, FAR)) {
        const q = project(c, p.x, 0, p.z);
        if (q.d > 0.6 && q.d < FAR && q.sx > -20 && q.sx < W + 20) items.push({ ...p, ...q });
      }
      items.push({ kind: 'hero', d: dHero });
      items.sort((a, b) => b.d - a.d);
      const take = takes[state.take];
      // ROLL and DOWN play once and hold their last frame; the rest loop.
      const n = Math.floor(state.t * 12 + 1e-6);
      const hf = take[state.take === 'roll' || state.take === 'down' ? Math.min(n, take.length - 1) : n % take.length];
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

    return { width: W, height: H, state, update, render, gallery, camHeight: camH, roadUV };
  }

  return { create, SHADES, PROPS };
});
