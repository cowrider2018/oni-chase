/*
 * Hold-and-release keys on top of a game that only reads taps.
 *
 * The game (like GW-BASIC's INKEY$) sees one freshly pressed key per frame
 * and never a release. The shell turns holding into taps the game already
 * understands, so the game itself stays tap-only:
 *   W / S   held: sent every frame (W keeps running, S keeps stepping back).
 *           released: the opposite key is sent once, which is the game's stop.
 *   A / D   held: sent on press, then every TURN_EVERY frames (one 45-degree
 *           turn per TURN-L / TURN-R take); released: nothing is sent.
 *   A / D   in a duel: exactly like W / S (the game circles on A / D and
 *           stops on the opposite key, as it runs on W and stops on S).
 *   U J I K taps only.
 * Presses and releases queue (up to the 15-key buffer) and go out one per
 * frame, ahead of held-key repeats, so none is lost.
 */
const Keys = (() => {
  function create(opts = {}) {
    const TURN_EVERY = opts.turnEvery ?? 6;
    const OPPOSITE = { W: 'S', S: 'W', A: 'D', D: 'A' };
    let inDuel = false;                           // as of the last frame
    const held = new Map();                       // key -> frames held, in press order
    const events = [];

    const push = (k) => { if (events.length < 15) events.push(k); };
    const release = (k) => {
      if (!held.delete(k)) return;
      if (k === 'W' || k === 'S' || inDuel) push(OPPOSITE[k]);
    };
    addEventListener('keydown', (e) => {
      const k = e.key.toUpperCase();
      if (k.length !== 1 || !'WASDUJIK'.includes(k)) return;
      e.preventDefault();
      if (e.repeat || held.has(k)) return;        // the shell makes its own repeats
      if ('WASD'.includes(k)) held.set(k, 0);
      push(k);
    });
    addEventListener('keyup', (e) => release(e.key.toUpperCase()));
    addEventListener('blur', () => { for (const k of [...held.keys()]) release(k); });

    // The one key to hand the game this frame, or '' for none.
    function next(duel) {
      inDuel = duel;
      for (const k of held.keys()) held.set(k, held.get(k) + 1);
      if (events.length) return events.shift();
      const due = (k, n) => k === 'W' || k === 'S' || duel || n % TURN_EVERY === 0;
      const order = [...held].reverse();          // the latest press wins
      for (const [k, n] of order) if (due(k, n)) return k;
      return '';
    }
    return { next };
  }
  return { create };
})();
