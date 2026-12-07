/*
 * Hold-and-release keys on top of a game that only reads taps.
 *
 * The game (like GW-BASIC's INKEY$) sees one freshly pressed key per frame
 * and never a release. The shell turns holding into taps the game already
 * understands, so the game itself stays tap-only:
 *   W / S   held: sent every frame (W keeps running, S keeps stepping back).
 *           released: the opposite key is sent once, which is the game's stop.
 *   A / D   on the road, taps only: a tap turns 45 degrees, and the turn
 *           takes TURN frames (its TURN-L / TURN-R). A tap in its last
 *           BUFFER frames is held over and turns again the frame it ends
 *           (one tap at most); a tap earlier in the turn is dropped. Holding
 *           does not repeat; releasing sends nothing.
 *   A / D   in a duel: exactly like W / S (the game circles on A / D and
 *           stops on the opposite key, as it runs on W and stops on S).
 *   U J I K taps only.
 * Presses and releases queue (up to the 15-key buffer) and go out one per
 * frame, ahead of held-key repeats, so none is lost; a turn coming due goes
 * out ahead of them all, to keep its timing.
 */
const Keys = (() => {
  function create(opts = {}) {
    const TURN = opts.turn ?? 6, BUFFER = opts.buffer ?? 3;
    const OPPOSITE = { W: 'S', S: 'W', A: 'D', D: 'A' };
    let inDuel = false;                           // as of the last frame
    let turnShown = 0, turnNext = '';             // frames of the turn on screen; the tap held over
    const held = new Set();                       // held W A S D, in press order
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
      if ('WASD'.includes(k)) held.add(k);
      if ((k === 'A' || k === 'D') && !inDuel) {
        if (!turnNext && (turnShown === 0 || turnShown > TURN - BUFFER)) turnNext = k;
      } else push(k);
    });
    addEventListener('keyup', (e) => release(e.key.toUpperCase()));
    addEventListener('blur', () => { for (const k of [...held]) release(k); });

    // The one key to hand the game this frame, or '' for none.
    function next(duel) {
      inDuel = duel;
      if (duel) { turnShown = 0; turnNext = ''; }
      if (turnShown && ++turnShown > TURN) turnShown = 0;
      if (turnNext && turnShown === 0) {          // a turn starts
        const k = turnNext;
        turnNext = '';
        turnShown = 1;
        return k;
      }
      if (events.length) return events.shift();
      const order = [...held].reverse();          // the latest press wins
      for (const k of order) if (k === 'W' || k === 'S' || duel) return k;
      return '';
    }
    return { next };
  }
  return { create };
})();
