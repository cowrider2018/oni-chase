/*
 * Scene prototype: one winding road through a forest, seen from a camera
 * pitched 15 degrees down that follows the hero and turns with them, with
 * billboard props (pines) that always show the same face to the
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

  // Ground: blank road, dotted forest floor, blank where a duel has swept
  // the forest away (clearings: circles { x, z, r } swept so far).
  function groundDark(near, x, z, clearings) {
    for (const g of near) if (inStretch(g, x, z, ROAD)) return 0;
    for (const c of clearings) if ((x - c.x) * (x - c.x) + (z - c.z) * (z - c.z) < c.r * c.r) return 0;
    return 2;
  }

  // Billboard props: primitives in metres, x right, y up from the base point.
  // dark may be a number or a function of local (x, y). thin parts claim a
  // cell at low coverage so poles stay one unbroken line.
  // The forest is one kind of thin pine, all the same size, lit from the left:
  // a fixed light half and dark half keep the texture the same on every tree.
  const PINE_TOP = 2.8;
  const PROPS = {
    pine: [
      { rect: [-0.05, 0, 0.05, 0.45], dark: 5, thin: true },
      { tri: [-0.42, 0.35, 0.42, 0.35, 0, PINE_TOP], dark: (x) => (x < 0 ? 3 : 4) },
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
  // The hero stands anywhere on the road at (x, z), on stretch k, with a
  // heading (radians, 0 = +z, positive turns right). The camera sits behind
  // and above the hero and looks along the heading.
  // Keys are taps (press), not held: W runs or stops, S steps back behind a
  // raised guard or stops, and A / D turn TURN_STEP (45 degrees) at once,
  // then show the leaning TURN-L / TURN-R for TURN_SHOW frames, during which
  // another tap is ignored: one turn at most in any TURN_SHOW frames. Running at 45
  // degrees to the road drifts across it, so the hero steers by hand and
  // takes a corner with two taps. The forest cannot be entered: a step that
  // would leave the road keeps only the part along it, sliding by the edge.
  function create(animTxt, opts = {}) {
    const W = opts.width || 120, H = opts.height || 80;
    const F = opts.focal || 56;                  // columns per unit of ray slope
    const ASPECT = opts.aspect || 1;             // cell height / cell width
    const FY = F / ASPECT;                       // rows per unit of ray slope
    const PITCH = (opts.pitch ?? 15) * Math.PI / 180;
    const SPEED = opts.speed ?? 5;               // running, metres per second
    const BACK = opts.backSpeed ?? 1.2;          // stepping back behind the guard
    const TURN_STEP = Math.PI / 4;               // 45 degrees per tap
    const TURN_SHOW = 3;                         // frames of TURN-L / TURN-R after a tap
    const KEEP_OUT = ROAD - 0.35;                // the hero's feet stay on the road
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
    const state = { k: 0, x: 0, z: 6, heading: 0, turn: 0, turnLeft: 0, t: 0, move: 0, take: 'idle', act: null, crash: 0,
      fight: null, clear: null, toOni: 0, wipe: null };

    // ---------- obstacles ----------
    // Each stretch holds one or two obstacles, OBST_MIN apart and clear of its
    // corners. The only kind is a log. It blocks the whole width of the road,
    // so steering does not get round it: it must be split with a vertical blow.
    // Four blows: U light vertical, J light horizontal, I heavy vertical, K
    // heavy horizontal. A light blow lands on frame 6 of its take, a heavy one
    // on frame 16. A vertical blow splits a log; a horizontal one cuts nothing.
    // A blow is lenient. From the tap until it lands it locks on
    // to the nearest obstacle that comes 0 to REACH metres ahead, as long as
    // the obstacle has not yet passed the hero: while the hero's figure
    // covers it, a blow still breaks it. If that is the kind the blow cuts,
    // it breaks when the blow lands, or as soon as it reaches the hero if
    // that comes first; if not, the blow is spent.
    //   log: lies in the treetops until the hero comes LOG_WAKE metres from it,
    //     drops across the road over LOG_DROP frames, then rolls towards the
    //     hero at LOG_ROLL. A vertical blow (U, I) splits it.
    // Only silhouettes are drawn, so nothing has any thickness: the hero is
    // the single point at their feet and an obstacle the line across the road
    // through its centre. One that passes strictly beyond that point (nearer
    // the camera) without being broken crashes: the hero stops for CRASH frames,
    // then starts the stretch over from its corner.
    // Blows do not stop the hero: a running cut keeps running.
    const BLOWS = {
      U: { take: 'slashV', cuts: 'log', blow: 6 },
      J: { take: 'slashH', cuts: null, blow: 6 },
      I: { take: 'chargeV', cuts: 'log', blow: 16 },
      K: { take: 'chargeH', cuts: null, blow: 16 },
    };
    const REACH = 3;
    const OBST_MIN = 12, OBST_EDGE = 10, OBST_START = 20;   // the first stretch gives a run-up
    const LOG_WAKE = 14, LOG_DROP = 6, LOG_ROLL = 1.5, LOG_R = 0.3, LOG_TOP = PINE_TOP;
    const CRASH = 24;
    const obstacles = [];                        // per stretch
    function obstaclesOf(k) {
      while (obstacles.length <= k) {
        const j = obstacles.length;
        path.ensure(j);
        const g = path.segs[j], list = [];
        const n = 1 + Math.floor(rand() * 2);
        const end = g.len - OBST_EDGE;
        for (let a = (j ? OBST_EDGE : OBST_START) + 4 + rand() * 6; list.length < n && a < end; a += OBST_MIN + rand() * 8) {
          list.push({ kind: 'log', s0: a });
        }
        list.forEach(resetObstacle);
        obstacles.push(list);
      }
      return obstacles[k];
    }
    function resetObstacle(o) { o.s = o.s0; o.phase = 'wait'; o.n = 0; }
    // The hero's distance along stretch k.
    function along(k) {
      const g = path.segs[k];
      return (state.x - g.x) * DIRS[g.dir][0] + (state.z - g.z) * DIRS[g.dir][1];
    }
    const blocks = (o) => o.kind === 'log' && (o.phase === 'stand' || o.phase === 'roll');

    function obstacleStep(dt) {
      const a = along(state.k);
      for (const o of obstaclesOf(state.k)) {
        if (o.phase === 'wait' && o.s - a < LOG_WAKE) { o.phase = 'drop'; o.n = 0; }
        else if (o.phase === 'drop' && ++o.n >= LOG_DROP) o.phase = 'roll';
        else if (o.phase === 'roll') o.s = Math.max(1, o.s - LOG_ROLL * dt);
        if (!blocks(o) || o.s - a >= 0) continue;
        if (state.act && state.act.target === o) { o.phase = 'cut'; continue; }
        if (o.s - a > -1) {
          state.crash = CRASH; state.move = 0; state.act = null;
          return;
        }
      }
    }

    // Lock the blow on to the nearest obstacle within reach, if there is one
    // yet: the right kind becomes its target, the wrong kind spends it.
    function lockOn(act) {
      const g = path.segs[state.k];
      const facing = Math.sin(state.heading) * DIRS[g.dir][0] + Math.cos(state.heading) * DIRS[g.dir][1];
      if (facing < 0.5) return;
      const a = along(state.k);
      let best = null;
      for (const o of obstaclesOf(state.k)) {
        const gap = o.s - a;
        if (blocks(o) && gap >= 0 && gap <= REACH && (!best || gap < best.s - a)) best = o;
      }
      if (!best) return;
      act.locked = true;
      if (best.kind === BLOWS[act.key].cuts) act.target = best;
    }

    // ---------- the duel ----------
    // With opts.oni (an oni sheet on the hero's cells), an oni comes as an
    // event of its own, apart from the stretches and their logs: after every
    // ONI_RUN_MIN to ONI_RUN_MAX metres run, at the first moment the hero
    // runs roughly along a stretch with room ahead on it and no log down,
    // it drops out of the sky ONI_GAP metres straight up the road, already
    // at duel distance. The hero stops at once and faces it. It is drawn at
    // the size of its sheet (shrunk, it could not be read). It falls for
    // DROP frames, and the moment it lands a wind from it sweeps outwards
    // over WAVE frames, blowing every tree within CLEAR_R metres off to its
    // side of the road (lifted and gone after FLY frames) and baring the
    // ground, so they fight one on one in a clearing.
    // The duel is an action fight counted in frames. The hero moves only on a
    // ring round the oni at the distance the duel began, always facing it:
    //   A / D work like W / S on the road: A circles left round the ring at
    //   CIRCLE per frame, or stops if circling right; D the other way.
    //   S guards where the hero stands (no step back) for GUARD_F frames.
    //   U I J K are the four blows of the road (U / I vertical, J / K
    //   horizontal, light / heavy). Each counts only on its one landing frame
    //   (light 6, heavy 16); the rest of the take is wind-up and follow-through.
    //   One move at a time: a guard or blow stops the circling and runs to
    //   its end first; A / D meanwhile do nothing.
    //   Oni: stands on guard for 1 to 2 seconds, then plays ONI-CHARGE:
    //   frames 1-9 crouch, 10-15 in the air, 16 the chop, 17-24 landing; then
    //   stands on guard again. It turns towards the hero GUARD_TURN a frame
    //   on guard (90 degrees a second) and CHARGE_TURN while charging, up to
    //   the chop (75 degrees a second); the hero circles 10 a frame, so the
    //   hero gains 2.5 a frame on guard and 3.75 charging, and 8 frames of
    //   circling get round a charge begun facing the hero (30 degrees off).
    //   However fast the hero goes, the oni never lets it get more than
    //   MAX_OFF (45 degrees) off, so the 60-degree views never show. Its view is how far
    //   the hero is off its facing rounded down to 0, 30 or 60 degrees:
    //   ONI-WALK / ONI-CHARGE under 30, ONI-WALK30 / ONI-CHARGE30 under 60,
    //   ONI-WALK60 / ONI-CHARGE60 beyond, so a chop that misses is seen to
    //   go wide. Each side view is shot from both sides of the oni (R is
    //   its right), never mirrored, so the club stays in its right hand.
    //   The hero's blow, on its landing frame, always hurts the oni: on
    //   guard or mid-charge it breaks off and reels (ONI-HIT). The oni never
    //   blocks or strikes back; it only charges on its own time, and only a
    //   charge that runs to its chop can hurt the hero.
    //   The oni's chop, on frame CHOP only: if its view is not the front
    //   (the hero is 30 degrees or more off its facing), it cuts air; otherwise it
    //   is blocked if the hero is guarding (and not mid-blow), else the hero
    //   loses. A blow landing on the chop's frame wins.
    // Winning, the oni reels (ONI-HIT) and flies off while the hero stands.
    // Then a curtain rises from the bottom of the screen over WIPE frames,
    // stays up HOLD frames and rises off the top over WIPE more. While it
    // covers the screen the forest comes back, every tree where it stood, and
    // the hero is put on the road where they stand, facing along it. Once the
    // curtain is gone the hero runs on by themselves. Losing, the stretch
    // starts over, trees and all.
    const oniAnim = opts.oni ? parseAnim(opts.oni) : null;
    const oniTakes = {};
    let oniFoot = 0, oniMid = 0;
    if (oniAnim) {
      for (const [k, name] of [['walk', 'ONI-WALK'], ['charge', 'ONI-CHARGE'], ['hit', 'ONI-HIT'],
        ['walk30', 'ONI-WALK30'], ['walk60', 'ONI-WALK60'], ['charge30', 'ONI-CHARGE30'], ['charge60', 'ONI-CHARGE60'],
        ['walk30r', 'ONI-WALK30R'], ['walk60r', 'ONI-WALK60R'], ['charge30r', 'ONI-CHARGE30R'], ['charge60r', 'ONI-CHARGE60R']]) {
        oniTakes[k] = takeFrames(oniAnim, name);
        if (!oniTakes[k].length) throw new Error(`oni sheet has no ${name} take`);
      }
      const ow = oniTakes.walk[0].w;
      let x0 = ow, x1 = 0;
      for (const f of oniTakes.walk) for (let i = 0; i < f.dark.length; i++) if (f.dark[i]) {
        const x = i % ow;
        oniFoot = Math.max(oniFoot, (i / ow) | 0); x0 = Math.min(x0, x); x1 = Math.max(x1, x);
      }
      oniMid = (x0 + x1 + 1) / 2;
    }
    const ONI_GAP = 4;                           // metres from the hero it lands, the duel's distance
    const ONI_RUN_MIN = 40, ONI_RUN_MAX = 80;    // metres run between onis
    const DROP = 6, LEAVE = 6;                   // frames falling in, flying off
    const CHOP = 16;                             // the chop's frame in ONI-CHARGE, from 1
    const OVER = 24;                             // frames before a lost stretch starts over
    const CLEAR_R = 12, WAVE = 8, FLY = 10;      // clearing radius m; frames the wind takes to reach it; a tree's flight
    const BLOW_V = 0.6, BLOW_UP = 0.05;          // sideways and upward pull, m per frame squared
    const WIPE = 8, HOLD = 2;                    // frames the curtain takes to rise over the screen; up
    const CIRCLE = 10 * Math.PI / 180, GUARD_F = 8;   // circling, radians per frame
    const DEG = Math.PI / 180;
    const GUARD_TURN = 90 * DEG / 12, CHARGE_TURN = 75 * DEG / 12;   // the oni's turn, radians per frame
    const MAX_OFF = 45 * DEG;                    // the furthest the hero gets off the oni's facing
    const FIGHT_BLOWS = new Set(['U', 'J', 'I', 'K']);
    const wrap = (a) => Math.atan2(Math.sin(a), Math.cos(a));

    function toPhase(phase) {
      const f = state.fight;
      f.phase = phase;
      f.n = 0;
      if (phase === 'stand') f.wait = 12 + Math.floor(rand() * 13);
    }

    const oniRun = () => ONI_RUN_MIN + rand() * (ONI_RUN_MAX - ONI_RUN_MIN);
    state.toOni = oniAnim ? oniRun() : Infinity;

    // Whether an oni may drop now: running within 45 degrees of the road,
    // with room for it on this stretch and no log down to come at the hero
    // after the duel (logs still up in the trees are LOG_WAKE away at least).
    function oniMayDrop() {
      const g = path.segs[state.k];
      const facing = Math.sin(state.heading) * DIRS[g.dir][0] + Math.cos(state.heading) * DIRS[g.dir][1];
      return state.move > 0 && facing >= 0.5 && along(state.k) + ONI_GAP < g.len
        && obstaclesOf(state.k).every((o) => o.phase === 'wait' || o.phase === 'cut');
    }

    // The oni drops ONI_GAP up the road from the hero; the duel starts now.
    function startFight() {
      const g = path.segs[state.k], [dx, dz] = DIRS[g.dir];
      const ox = state.x + dx * ONI_GAP, oz = state.z + dz * ONI_GAP;
      const phi = Math.atan2(ox - state.x, oz - state.z);
      state.clear = { x: ox, z: oz, n: 0, sx: dz, sz: -dx };   // the wind starts on landing
      state.toOni = oniRun();
      Object.assign(state, { move: 0, act: null, turnLeft: 0, heading: phi, take: 'idle', t: 0 });
      state.fight = { ox, oz, r: ONI_GAP, phi, face: phi,
        phase: 'drop', n: 0, act: null, circle: 0, guard: 0, result: null };
    }

    // The hero on the ring at angle phi, facing the oni.
    function placeOnRing(f) {
      state.x = f.ox - Math.sin(f.phi) * f.r;
      state.z = f.oz - Math.cos(f.phi) * f.r;
      state.heading = f.phi;
    }

    // One frame of the fight.
    function fightStep(dt) {
      const f = state.fight;
      f.n++;
      if (f.phase === 'drop') {                  // falling: the hero just waits
        if (f.n >= DROP) toPhase('blast');
        state.t += dt;
        return;
      }
      if (state.clear.n < WAVE + FLY) state.clear.n++;
      if (f.phase === 'lost') {                  // the hero holds the last pose
        if (f.n >= OVER) { state.fight = null; startOver(); }
        return;
      }
      // The hero's move.
      if (f.circle) f.phi = wrap(f.phi + f.circle * CIRCLE);
      if (f.guard > 0) f.guard--;
      if (f.act) {
        f.act.n++;
        const blow = BLOWS[f.act.key].blow, take = BLOWS[f.act.key].take;
        if (f.act.n + 1 === blow && !f.result) {   // the landing frame, and only it
          if (f.phase === 'stand' || f.phase === 'attack') { f.result = 'won'; toPhase('won'); }
        }
        if (f.act && f.act.n >= takes[take].length) f.act = null;
      }
      // The oni.
      if (f.phase === 'blast' || f.phase === 'stand' || f.phase === 'attack') {
        const turn = f.phase !== 'attack' ? GUARD_TURN : f.n + 1 <= CHOP ? CHARGE_TURN : 0;
        let off = wrap(f.phi - f.face);
        if (Math.abs(off) <= turn) off = 0;
        else off -= Math.sign(off) * turn;
        if (Math.abs(off) > MAX_OFF) off = Math.sign(off) * MAX_OFF;   // dragged round
        f.face = wrap(f.phi - off);
      }
      if (f.phase === 'blast' && f.n >= WAVE + FLY) toPhase('stand');
      else if (f.phase === 'stand') {
        if (f.n >= f.wait) toPhase('attack');
      } else if (f.phase === 'attack') {
        if (f.n + 1 === CHOP && oniView(f) === 0 && !(f.guard > 0 && !f.act)) {
          f.result = 'lost'; toPhase('lost'); f.chopAt = CHOP - 1; placeOnRing(f); return;
        }
        if (f.n >= oniTakes.charge.length) toPhase('stand');
      } else if (f.phase === 'won') {
        f.circle = 0;
        if (f.n >= oniTakes.hit.length + LEAVE && !f.act) {   // the oni gone, the blow done
          placeOnRing(f);
          Object.assign(state, { fight: null, take: 'idle', t: 0, wipe: { n: 0 } });
          return;
        }
      }
      placeOnRing(f);
      // The hero's pose.
      const was = state.take;
      if (f.act) { state.take = BLOWS[f.act.key].take; state.t = f.act.n / 12; }
      else if (f.circle) {
        state.take = f.circle < 0 ? 'right' : 'left';
        state.t = was === state.take ? state.t + dt : 0;
      }
      else if (f.guard > 0) { state.take = 'guard'; state.t = (GUARD_F - f.guard - 1) / 12; }
      else { state.take = 'idle'; state.t = was === 'idle' ? state.t + dt : 0; }
    }

    function fightPress(key) {
      const f = state.fight;
      if (f.phase === 'drop' || f.phase === 'blast' || f.phase === 'won' || f.phase === 'lost' || f.act || f.guard > 0) return;
      // Angles grow to the hero's left on the ring: A circles left, D right.
      if (key === 'A') f.circle = f.circle < 0 ? 0 : 1;
      else if (key === 'D') f.circle = f.circle > 0 ? 0 : -1;
      else if (FIGHT_BLOWS.has(key)) { f.act = { key, n: -1 }; f.circle = 0; }
      else if (key === 'S') { f.guard = GUARD_F; f.circle = 0; }
    }

    // How far the hero is off the oni's facing, rounded down to 0, 30 or 60
    // degrees, negative to the oni's left. 1e-9 absorbs rounding, so three
    // 10-degree steps count as 30. The chop goes by it too: it misses
    // unless this is 0.
    function oniView(f) {
      const off = wrap(f.phi - f.face), a = Math.abs(off) + 1e-9;
      return Math.sign(off) * (a < 30 * DEG ? 0 : a < 60 * DEG ? 30 : 60);
    }
    // A take in the view. The camera behind the hero sees the oni from the
    // hero's side: a hero off to the oni's left (v < 0) sees the shots taken
    // from its left, one off to its right the R shots.
    const inView = (v, front, at30, at30r, at60, at60r) =>
      v === 0 ? front : v === -30 ? at30 : v === 30 ? at30r : v < 0 ? at60 : at60r;

    // The oni's frame and how many rows above its place it hangs.
    function oniPose(sy) {
      const T = oniTakes, fall = (p) => Math.round((sy + 1) * p * p), f = state.fight;
      switch (f.phase) {
        case 'drop': return { fr: T.walk[0], lift: fall(1 - f.n / (DROP - 1)) };
        case 'blast': case 'stand': {
          const walk = inView(oniView(f), T.walk, T.walk30, T.walk30r, T.walk60, T.walk60r);
          return { fr: walk[f.n % walk.length], lift: 0 };
        }
        case 'attack': case 'lost': {
          const take = inView(oniView(f), T.charge, T.charge30, T.charge30r, T.charge60, T.charge60r);
          const k = f.phase === 'attack' ? f.n : (f.chopAt ?? 0) + f.n;
          return { fr: take[Math.min(k, take.length - 1)], lift: 0 };
        }
        default: {                               // won: reel, then fly off
          const k = f.n - T.hit.length;
          return k < 0 ? { fr: T.hit[f.n], lift: 0 } : { fr: T.walk[0], lift: fall(Math.min(1, (k + 1) / LEAVE)) };
        }
      }
    }

    // The clearing of the last duel, if it still stands, and where a tree at
    // (x, z) has been blown to: null if it stands, 'gone' once blown away.
    const clearingsNear = () => (state.clear ? [state.clear] : []);
    function blown(clearings, x, z) {
      for (const c of clearings) {
        const rx = x - c.x, rz = z - c.z, r = Math.hypot(rx, rz);
        if (r >= CLEAR_R) continue;
        const t = c.n - WAVE * r / CLEAR_R;      // frames since the wind reached it
        if (t <= 0) continue;
        if (t >= FLY) return 'gone';
        const side = rx * c.sx + rz * c.sz < 0 ? -1 : 1;
        const push = BLOW_V * t * t;
        return { x: x + c.sx * side * push, z: z + c.sz * side * push, y: BLOW_UP * t * t };
      }
      return null;
    }

    // Under the curtain: the forest back as it was and the hero on the road
    // of their stretch, where they stand, facing along it.
    function backOnRoad() {
      const g = path.segs[state.k], [dx, dz] = DIRS[g.dir];
      const rx = state.x - g.x, rz = state.z - g.z;
      const a = Math.min(g.len, Math.max(0, rx * dx + rz * dz));
      const edge = KEEP_OUT - 0.01;              // just inside: a step must stay strictly within KEEP_OUT
      const side = Math.min(edge, Math.max(-edge, rx * dz - rz * dx));
      state.x = g.x + dx * a + dz * side;
      state.z = g.z + dz * a - dx * side;
      Object.assign(state, { heading: g.dir * Math.PI / 2, clear: null, take: 'idle', t: 0 });
    }

    function wipeStep() {
      const w = state.wipe;
      w.n++;
      if (w.n === WIPE) backOnRoad();
      if (w.n >= 2 * WIPE + HOLD) { state.wipe = null; state.move = 1; }
    }

    // The curtain: solid, with a fringe fading upwards above its top edge and
    // downwards below its bottom edge. Both edges rise from the bottom of the
    // screen and leave by the top, the bottom one HOLD frames after the top
    // one has gone.
    function drawWipe(n) {
      const fr = Math.max(2, Math.round(H / 10));
      const edge = (k) => Math.round(H - (H + fr) * Math.min(1, Math.max(0, k / WIPE)));
      const top = edge(n), bottom = edge(n - WIPE - HOLD);
      for (let row = 0; row < H; row++) {
        let v = 0;
        if (row >= top && row < bottom) v = 6;
        else if (row < top && top - row <= fr) v = 1 + Math.floor(5 * (fr - (top - row)) / fr);
        else if (row >= bottom && row - bottom < fr) v = 1 + Math.floor(5 * (fr - 1 - (row - bottom)) / fr);
        if (!v) continue;
        for (let col = 0; col < W; col++) {
          const i = row * W + col, d = dark[i] === STAR ? 0 : dark[i];
          dark[i] = v === 6 ? 6 : Math.max(d, v);
        }
      }
    }

    function startOver() {
      const g = path.segs[state.k];
      state.x = g.x + DIRS[g.dir][0] * 2;
      state.z = g.z + DIRS[g.dir][1] * 2;
      state.heading = g.dir * Math.PI / 2;
      Object.assign(state, { move: 0, turnLeft: 0, act: null, take: 'idle', t: 0, fight: null, clear: null });
      obstaclesOf(state.k).forEach(resetObstacle);
    }


    // A tap: 'W', 'S', 'A', 'D', or a blow 'U', 'J', 'I' or 'K'.
    function press(key) {
      if (state.crash || state.wipe) return;
      if (state.fight) { fightPress(key); return; }
      if (BLOWS[key]) { if (!state.act) state.act = { key, n: 0, locked: false, target: null }; }
      else if (key === 'W') state.move = state.move < 0 ? 0 : 1;
      else if (key === 'S') state.move = state.move > 0 ? 0 : -1;
      else if (key === 'A' || key === 'D') {
        if (state.turnLeft > 0) return;
        state.turn = key === 'A' ? -1 : 1;
        state.heading += state.turn * TURN_STEP;
        state.turnLeft = TURN_SHOW;
      }
    }

    // The stretch whose road (corners included) holds (x, z), looking at the
    // current one and its neighbours; -1 if none, i.e. in the forest.
    function stretchAt(x, z, m) {
      path.ensure(state.k + 1);
      for (const k of [state.k, state.k + 1, state.k - 1]) {
        if (k >= 0 && inStretch(path.segs[k], x, z, m)) return k;
      }
      return -1;
    }

    // Advance dt seconds.
    function update(dt) {
      if (state.wipe) { wipeStep(); return; }
      if (state.fight) { fightStep(dt); return; }
      if (state.crash) {
        if (--state.crash === 0) startOver();
        return;
      }
      if (state.act) {
        const act = state.act, b = BLOWS[act.key];
        act.n++;
        if (act.n <= b.blow && !act.locked) lockOn(act);
        if (act.n === b.blow && act.target && blocks(act.target)) act.target.phase = 'cut';
        if (act.n >= takes[b.take].length) state.act = null;
      }
      const turn = state.turnLeft > 0 ? state.turn : 0;
      if (state.turnLeft > 0) state.turnLeft--;
      let walked = false;
      if (state.move) {
        const v = (state.move > 0 ? SPEED : -BACK) * dt;
        const dx = Math.sin(state.heading) * v, dz = Math.cos(state.heading) * v;
        for (const [mx, mz] of [[dx, dz], [dx, 0], [0, dz]]) {
          if (Math.abs(mx) + Math.abs(mz) < 1e-9) continue;
          const k = stretchAt(state.x + mx, state.z + mz, KEEP_OUT);
          if (k < 0) continue;
          state.x += mx; state.z += mz; state.k = k; walked = true;
          if (state.move > 0) state.toOni -= Math.hypot(mx, mz);
          break;
        }
      }
      obstacleStep(dt);
      if (state.crash) return;
      if (state.toOni <= 0 && oniMayDrop()) { startFight(); return; }
      const take = state.act ? BLOWS[state.act.key].take
        : state.move < 0 ? 'guard' : turn ? (turn < 0 ? 'left' : 'right') : walked ? 'run' : 'idle';
      // A new take starts from its first frame; RUN and the turns share the leg
      // cycle, so switching between them keeps the stride going.
      const runs = (k) => k === 'run' || k === 'left' || k === 'right';
      if (take !== state.take && !(runs(take) && runs(state.take))) state.t = 0;
      state.take = take;
      state.t = state.act ? (state.act.n - 1) / 12 : state.t + dt;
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

    function drawGround(c, near, clearings) {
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
              s += groundDark(near, x, z, clearings);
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

    // A log lies across the road and a little into the forest on each side: a
    // light top row over a dark body, one column at a time. Dropping, it
    // falls from the treetops.
    function drawLog(c, g, o) {
      const [dx, dz] = DIRS[g.dir];
      const p = o.phase === 'drop' ? 1 - (o.n + 1) / LOG_DROP : 0;
      const y = LOG_R + LOG_TOP * p * p;
      const bx = g.x + dx * o.s, bz = g.z + dz * o.s, half = ROAD + 0.4;
      // Step well under one column at the log's depth, so no column is skipped
      // however fine the screen.
      const mid = project(c, bx, y, bz);
      const du = mid.d > 0.6 ? Math.min(0.04, 0.4 * mid.d / F) : 0.04;
      let last = null;
      for (let u = -half; u <= half; u += du) {
        const x = bx + dz * u, z = bz - dx * u;
        const top = project(c, x, y + LOG_R, z), bot = project(c, x, y - LOG_R, z);
        if (top.d < 0.6 || bot.d < 0.6) continue;
        const col = Math.floor(top.sx);
        if (col === last || col < 0 || col >= W) continue;
        last = col;
        const r0 = Math.floor(top.sy), r1 = Math.max(r0, Math.floor(bot.sy));
        for (let r = r0; r <= r1; r++) if (r >= 0 && r < H) dark[r * W + col] = r === r0 && r1 > r0 ? 3 : 5;
      }
    }

    function render() {
      const c = camera();
      path.ensure(state.k + 3);                  // 3 stretches are at least FAR
      const near = path.near(c.x, c.z, FAR + ROAD + EDGE);
      const clearings = clearingsNear();
      // The swept ground: within the wind's reach so far.
      const swept = clearings.map((k) => ({ x: k.x, z: k.z, r: CLEAR_R * Math.min(1, k.n / WAVE) }));
      drawGround(c, near, swept);
      drawStar(c);
      const items = [];
      for (const p of propsNear(near, c.x, c.z, FAR)) {
        const b = clearings.length ? blown(clearings, p.x, p.z) : null;
        if (b === 'gone') continue;
        const q = b ? project(c, b.x, b.y, b.z) : project(c, p.x, 0, p.z);
        if (q.d > 0.6 && q.d < FAR && q.sx > -20 && q.sx < W + 20) items.push({ ...p, ...q });
      }
      for (let k = Math.max(0, state.k - 1); k <= state.k + 2; k++) {
        const g = path.segs[k], [dx, dz] = DIRS[g.dir];
        for (const o of obstaclesOf(k)) {
          if (o.phase === 'wait' || o.phase === 'cut') continue;
          const q = project(c, g.x + dx * o.s, 0, g.z + dz * o.s);
          if (q.d < 0.6 || q.d > FAR) continue;
          items.push({ kind: o.kind, o, g, ...q });
        }
      }
      if (state.fight) {
        const q = project(c, state.fight.ox, 0, state.fight.oz);
        if (q.d >= 0.6 && q.d <= FAR) items.push({ kind: 'oni', ...q });
      }
      items.push({ kind: 'hero', d: dHero });
      items.sort((a, b) => b.d - a.d);
      const take = takes[state.take];
      const hf = take[Math.floor(state.t * 12 + 1e-6) % take.length];
      for (const it of items) {
        if (it.kind === 'hero') stamp(hf.dark, heroLeft, heroTop, hw, hh);
        else if (it.kind === 'log') drawLog(c, it.g, it.o);
        else if (it.kind === 'oni') {
          // At the size of its sheet whatever its depth: shrunk, it could not be read.
          const { fr, lift } = oniPose(it.sy);
          stamp(fr.dark, Math.round(it.sx - oniMid), Math.round(it.sy - oniFoot - 1) - lift, fr.w, fr.h);
        }
        else rasterProp(PROPS[it.kind], it.scale, it.sx, it.sy, it.d);
      }
      if (state.wipe) drawWipe(state.wipe.n);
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

    return { width: W, height: H, state, path, obstaclesOf, along, press, update, render, gallery, camHeight: camH,
      oniView: () => (state.fight ? oniView(state.fight) : null) };
  }

  return { create, SHADES, PROPS };
});
