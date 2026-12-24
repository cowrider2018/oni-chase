/*
 * The colours of the screen (web/index.html): the paper, and the solid colour
 * of each block letter. Everything the game prints is a block letter or a space.
 */
const Ink = (function () {
  const PAPER = '#e2dcb9';
  // Solid cells: a to i the pictures' pixels in the grey they are drawn in (tools/cli.js
  // SHADES gives each grey its letter); j the far mountains (ONICHASE.BAS 7000);
  // the arrowhead round the hero and the key to press are in it too (5000, 4650).
  const BLOCKS = { a: '#1b1b1b', b: '#333333', c: '#3b3b3b', d: '#565656', e: '#646464', f: '#6d6d6d',
    g: '#888888', h: '#949494', i: '#a2a2a2', j: '#cbc4a0', k: '#bcbcbc',
    l: '#5a5a5a', m: '#8e8e8e', n: '#c6c6c6',
    o: '#4d4d4d', p: '#6c6c6c', q: '#8c8c8c', r: '#a7a7a7' };
  return { PAPER, BLOCKS };
})();
