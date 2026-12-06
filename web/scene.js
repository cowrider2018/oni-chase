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
  // One winding road through a forest: straight stretches joined by single
  // right-angle corners, each turning left or right at random. There are no
  // forks or crossroads, so the only way on is along it. Stretches are 3 to 5
  // STEPs long and start on a STEP grid, and the road never comes back within
  // CLEAR of itself, so the forest between two stretches is always deep. The
  // road meets the forest directly, with no curb or verge.
  const ROAD = 2.6;                              // half width of the road, metres
  const STEP = 4 * ROAD;                         // 10.4 m
  const CLEAR = 2 * STEP;                        // closest two stretches' centre lines come
  const DIRS = [[0, 1], [1, 0], [0, -1], [-1, 0]];  // +z, +x, -z, -x: dir + 1 turns right

  function segEnd(g) { return { x: g.x + DIRS[g.dir][0] * g.len, z: g.z + DIRS[g.dir][1] * g.len }; }

  // Whether (x, z) lies within m of a stretch's centre line, the stretch also
  // lengthened by m at both ends so that corners are square.
  function inStretch(g, x, z, m) {
    const [dx, dz] = DIRS[g.dir], rx = x - g.x, rz = z - g.z;
    const along = rx * dx + rz * dz;
    return Math.abs(rx * dz - rz * dx) < m && along > -m && along < g.len + m;
  }

  function stretchBox(g) {
    const e = segEnd(g);
    return [Math.min(g.x, e.x), Math.max(g.x, e.x), Math.min(g.z, e.z), Math.max(g.z, e.z)];
  }
  function boxGap(A, B) {
    return Math.hypot(Math.max(0, A[0] - B[1], B[0] - A[1]), Math.max(0, A[2] - B[3], B[2] - A[3]));
  }

  // The road, laid out ahead on demand. Each corner turns a random way unless
  // that would bring the road back near itself, now or one stretch later.
  function makePath(rand) {
    const segs = [{ x: 0, z: 0, dir: 0, len: 4 * STEP }];
    const clear = (g, skip) => segs.every((h, i) => i === skip || boxGap(stretchBox(g), stretchBox(h)) >= CLEAR);
    const after = (prev, turn, len) => { const e = segEnd(prev); return { x: e.x, z: e.z, dir: (prev.dir + turn + 4) % 4, len }; };
    function grow() {
      const prev = segs[segs.length - 1];
      const len = STEP * (3 + Math.floor(rand() * 3));
      const first = rand() < 0.5 ? -1 : 1;
      for (const turn of [first, -first]) {
        const g = after(prev, turn, len);
        if (!clear(g, segs.length - 1)) continue;
        if (![-1, 1].some((t) => clear(after(g, t, 3 * STEP), -1))) continue;
        segs.push(g);
        return;
      }
      segs.push(after(prev, first, len));      // boxed in: cannot happen with the look-ahead
    }
    function ensure(k) { while (segs.length <= k) grow(); }
    // Stretches with any part within r of (x, z).
    function near(x, z, r) {
      return segs.filter((g) => boxGap(stretchBox(g), [x, x, z, z]) < r);
    }
    return { segs, ensure, near };
  }

  // Ground: blank road, dotted forest floor.
  function groundDark(near, x, z) {
    for (const g of near) if (inStretch(g, x, z, ROAD)) return 0;
    return 2;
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
  // PINE_GAP divides STEP, with the lattice offset by half a gap, so every
  // road edge has the same first row of trunks 3.25 m from the centre line
  // (0.65 m off the edge), mirrored on both sides.
  const PINE_GAP = STEP / 8, EDGE = 0.4;     // 1.3 m; trunks keep at least EDGE metres off the road
  function propsNear(near, cx, cz, r) {
    const out = [];
    const i0 = Math.floor((cx - r) / PINE_GAP), i1 = Math.ceil((cx + r) / PINE_GAP);
    const j0 = Math.floor((cz - r) / PINE_GAP), j1 = Math.ceil((cz + r) / PINE_GAP);
    for (let i = i0; i <= i1; i++) {
      for (let j = j0; j <= j1; j++) {
        const x = (i + 0.5) * PINE_GAP, z = (j + 0.5) * PINE_GAP;
        if (near.some((g) => inStretch(g, x, z, ROAD + EDGE))) continue;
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
  // The hero always stands on the road's centre line, at a distance s along
  // stretch k, with a heading (radians, 0 = +z, positive turns right). The
  // camera sits behind and above the hero and looks along the heading.
  // Keys are taps (press), not held: W runs or stops, S steps back behind a
  // raised guard or stops, and A / D turn 90 degrees, smoothly over TURN_TIME,
  // playing the leaning TURN-L / TURN-R. The hero only moves while facing
  // along the road: running into a corner stops there, still set to run, and
  // turning the road's way sets them off again.
  function create(animTxt, opts = {}) {
    const W = opts.width || 120, H = opts.height || 80;
    const F = opts.focal || 56;                  // columns per unit of ray slope
    const ASPECT = opts.aspect || 1;             // cell height / cell width
    const FY = F / ASPECT;                       // rows per unit of ray slope
    const PITCH = (opts.pitch ?? 15) * Math.PI / 180;
    const SPEED = opts.speed ?? 5;               // running, metres per second
    const BACK = opts.backSpeed ?? 1.2;          // stepping back behind the guard
    const TURN_TIME = opts.turnTime ?? 1;        // seconds per 90-degree turn
    const QUARTER = Math.PI / 2;
    const FAR = opts.far || 90;
    const SS = 3;                                // supersamples per cell edge
    const sinP = Math.sin(PITCH), cosP = Math.cos(PITCH);
    const cx = W / 2, cy = H / 2;

    const anim = parseAnim(animTxt);
    const takes = {};
    for (const [k, name] of [['run', 'RUN'], ['left', 'TURN-L'], ['right', 'TURN-R'], ['idle', 'IDLE'], ['guard', 'GUARD'],
      ['slashV', 'SLASH-V'], ['slashH', 'SLASH-H'], ['chargeV', 'CHARGE-V'], ['chargeH', 'CHARGE-H']]) {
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

    const rand = opts.seed != null ? seeded(opts.seed) : Math.random;
    const path = makePath(rand);
    const state = { k: 0, s: 6, x: 0, z: 6, heading: 0, turning: 0, t: 0, move: 0, take: 'idle', fight: null };

    // ---------- the duel ----------
    // Just past each corner (opts.oni: an oni sheet in the hero's cells) an
    // oni drops out of the sky ONI_GAP ahead and the hero stops to fight.
    // One blow settles it. The fight counts in frames, one per update.
    //   Oni: lands (DROP frames), stands on guard for 1 to 2 seconds, then
    //   plays ONI-CHARGE: frames 1-9 crouch, 10-15 in the air, 16 the chop,
    //   17-24 landing; then stands on guard again.
    //   Hero: J light vertical, K light horizontal (blow lands on frame 6),
    //   U heavy vertical, I heavy horizontal (frame 16), S raises or lowers
    //   the guard. An attack runs to its end and drops the guard.
    //   The hero's blow: against the oni's guard a heavy blow breaks through
    //   and wins, a light one is turned aside and the oni cuts the hero down;
    //   in the air only a vertical blow reaches it (a horizontal one misses);
    //   crouching or landing it is open to anything.
    //   The oni's chop: blocked if the hero is on guard and not attacking,
    //   otherwise the hero loses. A blow landing on the chop's frame wins.
    // Winning, the oni reels (ONI-HIT) and flies off; losing, the run starts over.
    const oniAnim = opts.oni ? parseAnim(opts.oni) : null;
    const oniTakes = {};
    if (oniAnim) for (const [k, name] of [['walk', 'ONI-WALK'], ['charge', 'ONI-CHARGE'], ['hit', 'ONI-HIT']]) {
      oniTakes[k] = takeFrames(oniAnim, name);
      if (!oniTakes[k].length) throw new Error(`oni sheet has no ${name} take`);
    }
    let oniFoot = 0, oniMid = 0;
    if (oniAnim) {
      const ow = oniTakes.walk[0].w;
      let x0 = ow, x1 = 0;
      for (const f of oniTakes.walk) for (let i = 0; i < f.dark.length; i++) if (f.dark[i]) {
        const x = i % ow;
        oniFoot = Math.max(oniFoot, (i / ow) | 0); x0 = Math.min(x0, x); x1 = Math.max(x1, x);
      }
      oniMid = (x0 + x1 + 1) / 2;
    }
    const ATTACKS = {
      J: { take: 'slashV', blow: 6, vertical: true, heavy: false },
      K: { take: 'slashH', blow: 6, vertical: false, heavy: false },
      U: { take: 'chargeV', blow: 16, vertical: true, heavy: true },
      I: { take: 'chargeH', blow: 16, vertical: false, heavy: true },
    };
    const ONI_GAP = opts.oniGap ?? 4;            // metres ahead of the hero
    const DROP = 6, LEAVE = 6;                   // frames falling in, flying off
    const AIR0 = 10, AIR1 = 15, CHOP = 16;       // ONI-CHARGE frames, from 1
    const OVER = 24;                             // frames before a lost run starts over
    const fought = new Set();                    // stretches whose oni has come

    function toPhase(phase) {
      const f = state.fight;
      f.phase = phase;
      f.n = 0;
      if (phase === 'stand') f.wait = 12 + Math.floor(rand() * 13);
    }

    function startFight() {
      fought.add(state.k);
      const g = path.segs[state.k];
      state.move = 0;
      state.fight = { k: state.k, s: Math.min(g.len, state.s + ONI_GAP), phase: 'drop', n: 0, act: null, guard: false, result: null };
    }

    function blowResult(a) {
      const f = state.fight;
      if (f.phase === 'stand') return a.heavy ? 'won' : 'lost';
      if (f.phase !== 'attack') return null;
      const k = f.n + 1;
      return k >= AIR0 && k <= AIR1 && !a.vertical ? null : 'won';
    }

    function restart() {
      Object.assign(state, { k: 0, s: 6, x: 0, z: 6, heading: 0, turning: 0, t: 0, move: 0, take: 'idle', fight: null });
      fought.clear();
    }

    // One frame of the fight.
    function fightStep(dt) {
      const f = state.fight;
      f.n++;
      if (f.phase === 'lost') {                  // the hero holds the last pose
        if (f.n >= OVER) restart();
        return;
      }
      if (f.act) {
        f.act.n++;
        const a = ATTACKS[f.act.key];
        if (f.act.n + 1 === a.blow && !f.result) {
          const r = blowResult(a);
          if (r) { f.result = r; toPhase(r); }
          if (r === 'lost') return;
        }
        if (f.act && f.act.n >= takes[a.take].length) f.act = null;
      }
      if (f.phase === 'drop' && f.n >= DROP) toPhase('stand');
      else if (f.phase === 'stand' && f.n >= f.wait) toPhase('attack');
      else if (f.phase === 'attack') {
        if (f.n + 1 === CHOP && !(f.guard && !f.act)) { f.result = 'lost'; toPhase('lost'); f.chopAt = CHOP - 1; return; }
        if (f.n >= oniTakes.charge.length) toPhase('stand');
      } else if (f.phase === 'won' && f.n >= oniTakes.hit.length + LEAVE && !f.act) {
        state.fight = null;
        state.take = 'idle';
        state.t = 0;
        return;
      }
      // The hero's pose.
      const was = state.take;
      if (f.act) { state.take = ATTACKS[f.act.key].take; state.t = f.act.n / 12; }
      else if (f.guard) { state.take = 'guard'; state.t = 0; }
      else { state.take = 'idle'; state.t = was === 'idle' ? state.t + dt : 0; }
    }

    // A tap: 'W', 'S', 'A', 'D', or in a fight 'J', 'K', 'U', 'I', 'S'.
    function press(key) {
      const f = state.fight;
      if (f) {
        if (f.phase === 'lost' || f.act) return;
        if (ATTACKS[key] && f.phase !== 'won') { f.act = { key, n: -1 }; f.guard = false; }
        else if (key === 'S' && f.phase !== 'won') f.guard = !f.guard;
        return;
      }
      if (key === 'W') state.move = state.move < 0 ? 0 : 1;
      else if (key === 'S') state.move = state.move > 0 ? 0 : -1;
      else if ((key === 'A' || key === 'D') && !state.turning) state.turning = (key === 'A' ? -1 : 1) * QUARTER;
    }

    // Walk d metres along the centre line in direction dm (an index into
    // DIRS), crossing a corner only onto the stretch that goes that way.
    // Returns the metres actually walked.
    function walk(dm, d) {
      const d0 = d;
      for (let n = 0; d > 1e-9 && n < 8; n++) {
        let g = path.segs[state.k];
        if (state.s >= g.len - 1e-9) {
          path.ensure(state.k + 1);
          if (path.segs[state.k + 1].dir === dm) { state.k++; state.s = 0; g = path.segs[state.k]; }
        }
        if (state.s <= 1e-9 && state.k > 0 && dm === (path.segs[state.k - 1].dir + 2) % 4) {
          state.k--; g = path.segs[state.k]; state.s = g.len;
        }
        if (dm === g.dir && state.s < g.len - 1e-9) {
          const t = Math.min(g.len - state.s, d); state.s += t; d -= t;
        } else if (dm === (g.dir + 2) % 4 && state.s > 1e-9) {
          const t = Math.min(state.s, d); state.s -= t; d -= t;
        } else break;
      }
      const g = path.segs[state.k];
      state.x = g.x + DIRS[g.dir][0] * state.s;
      state.z = g.z + DIRS[g.dir][1] * state.s;
      return d0 - d;
    }

    // Advance dt seconds.
    function update(dt) {
      if (state.fight) { fightStep(dt); return; }
      let turn = 0, walked = 0;
      if (state.turning) {
        const a = Math.sign(state.turning) * Math.min(QUARTER / TURN_TIME * dt, Math.abs(state.turning));
        state.heading += a;
        state.turning -= a;
        turn = Math.sign(a);
        if (Math.abs(state.turning) < 1e-9) { state.turning = 0; state.heading = Math.round(state.heading / QUARTER) * QUARTER; }
      } else if (state.move) {
        const hd = ((Math.round(state.heading / QUARTER) % 4) + 4) % 4;
        walked = walk(state.move > 0 ? hd : (hd + 2) % 4, (state.move > 0 ? SPEED : BACK) * dt);
      }
      const take = turn ? (turn < 0 ? 'left' : 'right') : state.move < 0 ? 'guard' : walked ? 'run' : 'idle';
      // A new take starts from its first frame; RUN and the turns share the leg
      // cycle, so switching between them keeps the stride going.
      const runs = (k) => k === 'run' || k === 'left' || k === 'right';
      if (take !== state.take && !(runs(take) && runs(state.take))) state.t = 0;
      state.take = take;
      state.t += dt;
      // Just round a corner: the oni of this stretch drops in.
      if (oniAnim && walked && state.move > 0 && state.k > 0 && state.s >= 1 && !fought.has(state.k)) startFight();
    }

    // The oni's frame and how many rows above its place it hangs.
    function oniPose(sy) {
      const f = state.fight, T = oniTakes;
      const fall = (p) => Math.round((sy + 1) * p * p);
      switch (f.phase) {
        case 'drop': return { fr: T.walk[0], lift: fall(1 - f.n / (DROP - 1)) };
        case 'stand': return { fr: T.walk[f.n % T.walk.length], lift: 0 };
        case 'attack': return { fr: T.charge[Math.min(f.n, T.charge.length - 1)], lift: 0 };
        case 'lost': return { fr: T.charge[Math.min((f.chopAt ?? 0) + f.n, T.charge.length - 1)], lift: 0 };
        default: {                               // won: reel, then fly off
          const k = f.n - T.hit.length;
          return k < 0 ? { fr: T.hit[f.n], lift: 0 } : { fr: T.walk[0], lift: fall(Math.min(1, (k + 1) / LEAVE)) };
        }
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

    function drawGround(c, near) {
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
              s += groundDark(near, x, z);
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
      path.ensure(state.k + 3);                  // 3 stretches are at least FAR
      const near = path.near(c.x, c.z, FAR + ROAD + EDGE);
      drawGround(c, near);
      drawStar(c);
      const items = [];
      for (const p of propsNear(near, c.x, c.z, FAR)) {
        const q = project(c, p.x, 0, p.z);
        if (q.d > 0.6 && q.d < FAR && q.sx > -20 && q.sx < W + 20) items.push({ ...p, ...q });
      }
      if (state.fight && oniAnim) {
        const g = path.segs[state.fight.k];
        const q = project(c, g.x + DIRS[g.dir][0] * state.fight.s, 0, g.z + DIRS[g.dir][1] * state.fight.s);
        if (q.d > 0.6) items.push({ kind: 'oni', ...q });
      }
      items.push({ kind: 'hero', d: dHero });
      items.sort((a, b) => b.d - a.d);
      const take = takes[state.take];
      const hf = take[Math.floor(state.t * 12 + 1e-6) % take.length];
      for (const it of items) {
        if (it.kind === 'hero') stamp(hf.dark, heroLeft, heroTop, hw, hh);
        else if (it.kind === 'oni') {
          // At the size of its sheet whatever its depth: shrunk, it could not be read.
          const { fr, lift } = oniPose(it.sy);
          stamp(fr.dark, Math.round(it.sx - oniMid), Math.round(it.sy - oniFoot - 1) - lift, fr.w, fr.h);
        } else rasterProp(PROPS[it.kind], it.scale, it.sx, it.sy, it.d);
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

    return { width: W, height: H, state, path, press, update, render, gallery, camHeight: camH };
  }

  return { create, SHADES, PROPS };
});
