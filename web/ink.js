/*
 * Inks for the text screen (web/index.html): for each cell an
 * ink from its colour (GW-BASIC's COLOR 0-15, carried in each frame) and its
 * character, on the paper.
 *
 * Colour 7, the default, is the newspaper look: six inks by character, @
 * darkest to . lightest, and the text in the second. The other colours are
 * printing inks; each is darkened for the dense shade characters and thinned
 * towards the paper for the light ones, so a coloured part still shows its
 * light and shade.
 */
const Ink = (function () {
  const PAPER = '#e2dcb9';
  const PLAIN = { '@': '#2c2b1a', '#': '#47452a', '*': '#5c5935', '+': '#6f6b42', ':': '#8a8558', '.': '#a29d72' };
  const PLAIN_TEXT = '#47452a';
  // Solid cells: a to i the pictures' pixels in the grey they are drawn in (tools/cli.js
  // SHADES gives each grey its letter); j the far mountains (GAME.BAS 7000);
  // s the red of the aim: the lock's corners and the log's arrowhead (6700, 5000);
  // t the green of the goal's flag (5300); u the gold of a sword's pommel and guard (5500);
  // v the purple of a record point's pennant (5540).
  const BLOCKS = { a: '#1b1b1b', b: '#333333', c: '#3b3b3b', d: '#565656', e: '#646464', f: '#6d6d6d',
    g: '#888888', h: '#949494', i: '#a2a2a2', j: '#cbc4a0', k: '#bcbcbc',
    l: '#5a5a5a', m: '#8e8e8e', n: '#c6c6c6',
    o: '#4d4d4d', p: '#6c6c6c', q: '#8c8c8c', r: '#a7a7a7',
    s: '#b3282a', t: '#3d7a3a', u: '#c9952a', v: '#8a3aa8' };
  // 0 black, 1 blue, 2 green, 3 cyan, 4 red, 5 magenta, 6 brown, 7 (plain),
  // 8 grey, 9 light blue, 10 light green, 11 light cyan, 12 light red,
  // 13 light magenta, 14 yellow, 15 bright white
  const COLOURS = ['#22201c', '#2f4470', '#3d6a3a', '#2e6b70', '#a3282a', '#6e2a45', '#8a5636', null,
    '#57544c', '#5f7ea8', '#6b9a4e', '#5c9fa6', '#d4463a', '#d98c80', '#c9952a', '#eeeadc'];
  // per shade character: below 0 mixes towards black, above 0 towards the paper
  const LIFT = { '@': -.35, '#': -.18, '*': 0, '+': .15, ':': .3, '.': .45 };

  const rgb = (hex) => [1, 3, 5].map((i) => parseInt(hex.slice(i, i + 2), 16));
  const paper = rgb(PAPER);
  const cache = new Map();

  // The ink for character ch printed in colour c (0-15, or a hex digit).
  function ink(ch, c) {
    c = typeof c === 'string' ? parseInt(c, 16) : c;
    if (!(c >= 0 && c <= 15) || c === 7) return PLAIN[ch] || PLAIN_TEXT;
    const key = c + ch;
    let v = cache.get(key);
    if (!v) {
      const t = LIFT[ch] || 0, base = rgb(COLOURS[c]);
      const mix = base.map((x, i) => Math.round(t < 0 ? x * (1 + t) : x + (paper[i] - x) * t));
      v = 'rgb(' + mix.join(',') + ')';
      cache.set(key, v);
    }
    return v;
  }

  return { PAPER, BLOCKS, ink };
})();
