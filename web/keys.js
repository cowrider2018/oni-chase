/*
 * Hold-and-release keys on top of a game that only reads taps.
 *
 * The game (like GW-BASIC's INKEY$) sees one freshly pressed key per frame
 * and never a release. The shell turns holding into taps the game already
 * understands, so the game itself stays tap-only:
 *   W / S   held: sent every frame (W keeps running, S keeps stepping back).
 *           released: the opposite key is sent once, which is the game's stop.
 *   A / D   on the road: one tap turns 45 degrees at once, and no other
 *           turn can follow for TURN frames (its TURN-L / TURN-R). Held, the
 *           shell sends the next tap the frame those end, so the hero turns
 *           45 degrees every TURN frames through the eight headings.
 *           Released, nothing more is sent and no further turn follows.
 *           A press during a turn is not remembered; it only counts if the
 *           key is still held when the turn ends. A press while standing
 *           still turns at once, even if released before the next frame.
 *   A / D   in a duel: exactly like W / S on the road (the game circles on
 *           A / D and stops on the opposite key, as it runs on W and stops on S).
 *   W / S   in a duel: released, nothing is sent; S there is a guard, so
 *           letting go of W after running in must not send one.
 *   U J I K taps only.
 * Presses and releases queue (up to the 15-key buffer) and go out one per
 * frame, ahead of held-key repeats, so none is lost; a turn coming due goes
 * out ahead of them all, to keep its timing.
 */
const Keys = (() => {
  function create(opts = {}) {
    const TURN = opts.turn ?? 3;
    const OPPOSITE = { W: 'S', S: 'W', A: 'D', D: 'A' };
    let inDuel = false;                           // as of the last frame
    let turnShown = 0, turnTap = '';              // frames of the turn on screen; a press while not turning
    const held = new Set();                       // held W A S D, in press order
    const events = [];

    const push = (k) => { if (events.length < 15) events.push(k); };
    const release = (k) => {
      if (!held.delete(k)) return;
      // On the road W / S stop on release; in a duel A / D do instead, and
      // W / S send nothing (there S is a guard and W does nothing).
      if (inDuel ? k === 'A' || k === 'D' : k === 'W' || k === 'S') push(OPPOSITE[k]);
    };
    addEventListener('keydown', (e) => {
      const k = e.key.toUpperCase();
      if (k.length !== 1 || !'WASDUJIK'.includes(k)) return;
      e.preventDefault();
      if (e.repeat || held.has(k)) return;        // the shell makes its own repeats
      if ('WASD'.includes(k)) held.add(k);
      if ((k === 'A' || k === 'D') && !inDuel) {
        if (turnShown === 0 || turnShown >= TURN) turnTap = k;   // the turn on screen is done
      } else push(k);
    });
    addEventListener('keyup', (e) => release(e.key.toUpperCase()));
    addEventListener('blur', () => { for (const k of [...held]) release(k); });

    // The one key to hand the game this frame, or '' for none.
    function next(duel) {
      inDuel = duel;
      if (duel) { turnShown = 0; turnTap = ''; }
      if (turnShown && ++turnShown > TURN) turnShown = 0;
      if (!duel && turnShown === 0) {             // free to turn: a fresh press, else a held A / D
        const k = turnTap || [...held].reverse().find((h) => h === 'A' || h === 'D');
        turnTap = '';
        if (k) { turnShown = 1; return k; }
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
