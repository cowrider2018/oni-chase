/*
 * Scene prototype: a grid of roads through a forest, seen from a camera
 * pitched 15 degrees down that follows the hero and turns with them, with
 * billboard props (trees, bushes) that always show the same face to the
 * camera. The road meets the forest directly, with no curb or verge, and its
 * surface is left blank.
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
  const STAR = 7;                                 // cell value of the star's centre, not a shade
  const GLYPHS = SHADES + 'o';                    // cell value -> char; STAR shows as 'o'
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

  // ---------- world ----------
  // An open grid of roads: one road along z through every multiple of BLOCK
  // in x, and one along x through every multiple of BLOCK in z, so a crossroads
  // comes every four road widths. The blocks between them are forest, which
  // cannot be entered.
  const ROAD = 2.6;          // half width of the road, metres
  const BLOCK = 4 * 2 * ROAD; // 20.8 m between neighbouring centre lines

  // Road coordinates of a ground point: u across the road (+ to the right of
  // the direction of travel, +z or +x), v the distance along it. The nearer
  // road wins, so the two roads split a crossroads along its diagonals.
  function roadUV(x, z) {
    const ax = x - Math.round(x / BLOCK) * BLOCK;   // off the nearest road along z
    const az = z - Math.round(z / BLOCK) * BLOCK;   // off the nearest road along x
    return Math.abs(ax) <= Math.abs(az) ? { u: ax, v: z } : { u: -az, v: x };
  }

  // Ground: blank road, dotted forest floor.
  function groundDark(x, z) {
    return Math.abs(roadUV(x, z).u) < ROAD ? 0 : 2;
  }

  // Billboard props: primitives in metres, x right, y up from the base point.
  // dark may be a number or a function of local (x, y). thin parts claim a
  // cell at low coverage so poles stay one unbroken line.
  // The forest is one kind of thin pine, all the same size, lit from the left:
  // a fixed light half and dark half keep the texture the same on every tree.
  const PROPS = {
    pine: [
      { rect: [-0.05, 0, 0.05, 0.45], dark: 5, thin: true },
      { tri: [-0.42, 0.35, 0.42, 0.35, 0, 2.8], dark: (x) => (x < 0 ? 3 : 4) },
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

  // Pines stand on a square lattice aligned with the axes, PINE_GAP apart.
  // PINE_GAP divides BLOCK, with the lattice offset by half a gap, so every
  // road edge has the same first row of trunks 3.25 m from the centre line
  // (0.65 m off the edge), mirrored on both sides, and each block holds 12 x 12.
  const PINE_GAP = BLOCK / 16, EDGE = 0.4;   // 1.3 m; trunks keep at least EDGE metres off the road
  function propsNear(cx, cz, r) {
    const out = [];
    const i0 = Math.floor((cx - r) / PINE_GAP), i1 = Math.ceil((cx + r) / PINE_GAP);
    const j0 = Math.floor((cz - r) / PINE_GAP), j1 = Math.ceil((cz + r) / PINE_GAP);
    for (let i = i0; i <= i1; i++) {
      for (let j = j0; j <= j1; j++) {
        const x = (i + 0.5) * PINE_GAP, z = (j + 0.5) * PINE_GAP;
        if (Math.abs(roadUV(x, z).u) < ROAD + EDGE) continue;
        out.push({ kind: 'pine', x, z, scale: 1 });
      }
    }
    return out;
  }

  // Small seeded generator (mulberry32) so headless runs can be repeated.
  function seeded(seed) {
    let a = seed >>> 0;
    return function () {
      a = (a + 0x6d2b79f5) >>> 0;
      let t = Math.imul(a ^ (a >>> 15), 1 | a);
      t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
      return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
    };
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

    // Oni (opts.oni: an oni sheet drawn in the same cells as the hero's sheet).
    // They walk the centre lines of the road grid and pick a new way at every
    // crossroads, never straight back. When the hero passes the middle of a
    // stretch of road, one is set on the left or right branch of the
    // crossroads ahead, ONI_AT of the way out, walking towards the crossroads:
    // the forest still hides it there, so it never pops into view but comes
    // round the corner soon after. It waits there, not yet drawn, until a
    // frame in which it would not show at all (the tops of the pines leave
    // gaps a head can show through), so it is never seen appearing. If the
    // hero instead takes the opposite
    // branch and gets ONI_QUIT of the way along it, that oni is taken away.
    // One that wanders far off leaves.
    const rand = opts.seed != null ? seeded(opts.seed) : Math.random;
    const oniAnim = opts.oni ? parseAnim(opts.oni) : null;
    const oniWalk = oniAnim ? takeFrames(oniAnim, 'ONI-WALK') : [];
    if (oniAnim && !oniWalk.length) throw new Error('oni sheet has no ONI-WALK take');
    const ONI_SPEED = opts.oniSpeed ?? 1.4;      // metres per second
    const ONI_AT = 0.6, ONI_QUIT = 0.8;          // fractions of a stretch from the crossroads
    const ONI_MIN = 0.6;                         // size of the farthest oni, against its size beside the hero
    const ONI_GONE = FAR + BLOCK;                // leaves past this far from the hero
    const DIRS = [[0, 1], [1, 0], [0, -1], [-1, 0]];
    const onis = [], waiting = [];
    let oniFoot = 0, oniMid = 0;
    if (oniWalk.length) {
      const ow = oniWalk[0].w;
      let x0 = ow, x1 = 0;
      for (const f of oniWalk) for (let i = 0; i < f.dark.length; i++) if (f.dark[i]) {
        const x = i % ow;
        oniFoot = Math.max(oniFoot, (i / ow) | 0); x0 = Math.min(x0, x); x1 = Math.max(x1, x);
      }
      oniMid = (x0 + x1 + 1) / 2;
    }

    // Start on the centre line, facing along the road.
    const state = { x: 0, z: 6, heading: 0, t: 0, move: 0, turn: 0, take: 'idle' };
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
      const px = state.x, pz = state.z;
      state.x += Math.sin(state.heading) * v * dt;
      state.z += Math.cos(state.heading) * v * dt;
      // The forest cannot be entered: a step that would leave the road is undone.
      if (Math.abs(roadUV(state.x, state.z).u) > KEEP_OUT) { state.x = px; state.z = pz; }
      state.t += dt;
      if (oniAnim) plantOni(onRoad(px, pz), onRoad(state.x, state.z));
      updateOnis(dt);
    }

    function oniPos(o) {
      const [dx, dz] = DIRS[o.dir], k = o.s / BLOCK;
      return { x: (o.i + dx * k) * BLOCK, z: (o.j + dz * k) * BLOCK };
    }

    // Whether the oni would change the current frame.
    function wouldShow(o) {
      const without = render().join('');
      onis.push(o);
      const withOni = render().join('');
      onis.pop();
      return withOni !== without;
    }

    // Which road a point is on (the nearer one at a crossroads): alongZ, the
    // index of its line, and v the distance along it.
    function onRoad(x, z) {
      const ax = x - Math.round(x / BLOCK) * BLOCK, az = z - Math.round(z / BLOCK) * BLOCK;
      return Math.abs(ax) <= Math.abs(az)
        ? { alongZ: true, line: Math.round(x / BLOCK), v: z }
        : { alongZ: false, line: Math.round(z / BLOCK), v: x };
    }

    // Called with the hero's road position before and after a step. Crossing
    // the middle of a stretch sets an oni at the crossroads ahead, one per
    // crossroads at a time.
    function plantOni(r0, r1) {
      if (r0.alongZ !== r1.alongZ || r0.line !== r1.line || r0.v === r1.v) return;
      const h0 = Math.floor(r0.v / BLOCK - 0.5), h1 = Math.floor(r1.v / BLOCK - 0.5);
      if (h0 === h1) return;
      const n = r1.v > r0.v ? h1 + 1 : h0;       // the crossroads ahead, along this road
      const ni = r1.alongZ ? r1.line : n, nj = r1.alongZ ? n : r1.line;
      if (onis.concat(waiting).some((o) => o.home.i === ni && o.home.j === nj)) return;
      const sides = r1.alongZ ? [1, 3] : [0, 2];
      const side = sides[Math.floor(rand() * 2)];
      const o = {
        i: ni + DIRS[side][0], j: nj + DIRS[side][1], dir: (side + 2) % 4,
        s: (1 - ONI_AT) * BLOCK, t: rand() * 2, home: { i: ni, j: nj, side },
      };
      waiting.push(o);
    }

    // The hero is ONI_QUIT of the way down the branch opposite the oni's.
    function tookOtherWay(o) {
      const h = o.home, [dx, dz] = DIRS[(h.side + 2) % 4];
      const rx = state.x - h.i * BLOCK, rz = state.z - h.j * BLOCK;
      const along = rx * dx + rz * dz, across = rx * dz - rz * dx;
      return Math.abs(across) < ROAD && along >= ONI_QUIT * BLOCK && along <= BLOCK;
    }

    function updateOnis(dt) {
      for (const o of onis) {
        o.s += ONI_SPEED * dt;
        o.t += dt;
        while (o.s >= BLOCK) {
          o.s -= BLOCK;
          o.i += DIRS[o.dir][0]; o.j += DIRS[o.dir][1];
          const ways = [0, 1, 2, 3].filter((d) => d !== (o.dir + 2) % 4);
          o.dir = ways[Math.floor(rand() * ways.length)];
        }
      }
      for (let k = onis.length - 1; k >= 0; k--) {
        const p = oniPos(onis[k]);
        if (Math.hypot(p.x - state.x, p.z - state.z) > ONI_GONE || tookOtherWay(onis[k])) onis.splice(k, 1);
      }
      for (let k = waiting.length - 1; k >= 0; k--) {
        const o = waiting[k];
        if (tookOtherWay(o)) waiting.splice(k, 1);
        else if (!wouldShow(o)) { waiting.splice(k, 1); onis.push(o); }
      }
    }

    // Draw an oni scaled to its depth: k screen cells per sheet cell, each
    // screen cell taking the commonest shade of the sheet cells under it.
    // True perspective would shrink a far oni to a speck, so the shrink is
    // squeezed into ONI_MIN..1 of its size beside the hero: distance still
    // shows, the oni stays readable, and it keeps its full shades.
    function drawOni(o, sx, sy, d) {
      const f = oniWalk[Math.floor(o.t * 12 + 1e-6) % oniWalk.length];
      const k = oniAnim.cellM / anim.cellM * (ONI_MIN + (1 - ONI_MIN) * Math.min(1, dHero / d));
      const w = Math.max(1, Math.round(f.w * k)), h = Math.max(1, Math.round(f.h * k));
      const cells = new Int8Array(w * h);
      for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
        const a0 = Math.floor(x * f.w / w), a1 = Math.max(a0 + 1, Math.floor((x + 1) * f.w / w));
        const b0 = Math.floor(y * f.h / h), b1 = Math.max(b0 + 1, Math.floor((y + 1) * f.h / h));
        let cover = 0;
        hits.fill(0);
        for (let b = b0; b < b1; b++) for (let a = a0; a < a1; a++) {
          const v = f.dark[b * f.w + a];
          if (v) { cover++; hits[v]++; }
        }
        if (cover < 0.4 * (a1 - a0) * (b1 - b0)) continue;
        let best = 1;
        for (let v = 1; v < 7; v++) if (hits[v] > hits[best]) best = v;
        cells[y * w + x] = best;
      }
      stamp(cells, Math.round(sx - oniMid * w / f.w), Math.round(sy - (oniFoot + 1) * h / f.h), w, h);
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
        for (let col = 0; col < W; col++) {
          let s = 0, n = 0, sky = 0;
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
              s += groundDark(x, z);
            }
          }
          dark[row * W + col] = sky === n ? 0 : Math.round(s / (n - sky));
        }
      }
      const hr = Math.floor(horizon);
      if (hr >= 0 && hr < H) for (let col = 0; col < W; col++) dark[hr * W + col] = 2;
    }

    // The North Star hangs infinitely far away due +z, the way the hero faces at
    // the start, so it marks north like a compass: walking never moves it, only
    // turning does. Its altitude is the latitude of Kiyosu, Oda Nobunaga's
    // castle in Owari (35.2 N). The camera only sees about 24 degrees above the
    // horizon, so the sky strip is drawn compressed: the horizon row is
    // altitude 0 and the top of the screen SKY_TOP, linearly, while the column
    // follows the star's true bearing. It is a 3 x 3 cross, o in the centre,
    // + left and right, : above and below, with blank corners, drawn before
    // the props so trees in front of it hide it.
    const STAR_ALT = 35.2, SKY_TOP = 45;         // degrees
    const horizon = cy - FY * sinP / cosP;       // screen row of the horizon
    function drawStar(c) {
      const lx = c.rz, lz = c.fz;                // bearing of +z in camera space
      if (lz <= 0) return;                       // behind the camera
      const sx = Math.round(cx + F * lx / (lz * cosP) - 0.5);
      const sy = Math.round(horizon * (1 - STAR_ALT / SKY_TOP) - 0.5);
      const put = (col, row, v) => { if (col >= 0 && row >= 0 && col < W && row < H) dark[row * W + col] = v; };
      put(sx, sy, STAR);                         // o
      put(sx - 1, sy, 3); put(sx + 1, sy, 3);    // +
      put(sx, sy - 1, 2); put(sx, sy + 1, 2);    // :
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
      drawStar(c);
      const items = [];
      for (const p of propsNear(c.x, c.z, FAR)) {
        const q = project(c, p.x, 0, p.z);
        if (q.d > 0.6 && q.d < FAR && q.sx > -20 && q.sx < W + 20) items.push({ ...p, ...q });
      }
      for (const o of onis) {
        const p = oniPos(o), q = project(c, p.x, 0, p.z);
        if (q.d > 0.6 && q.d < FAR && q.sx > -20 && q.sx < W + 20) items.push({ kind: 'oni', o, ...q });
      }
      items.push({ kind: 'hero', d: dHero });
      items.sort((a, b) => b.d - a.d);
      const take = takes[state.take];
      const hf = take[Math.floor(state.t * 12 + 1e-6) % take.length];
      for (const it of items) {
        if (it.kind === 'hero') stamp(hf.dark, heroLeft, heroTop, hw, hh);
        else if (it.kind === 'oni') drawOni(it.o, it.sx, it.sy, it.d);
        else rasterProp(PROPS[it.kind], it.scale, it.sx, it.sy, it.d);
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
        for (let x = 0; x < W; x++) r += GLYPHS[dark[y * W + x]];
        rows.push(r);
      }
      return rows;
    }

    return { width: W, height: H, state, onis, waiting, oniPos, update, render, gallery, camHeight: camH, roadUV };
  }

  return { create, SHADES, PROPS };
});
