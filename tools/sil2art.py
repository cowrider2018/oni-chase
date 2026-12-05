"""Convert rendered silhouette sequences into character-cell animation frames.

Each take is a numbered PNG sequence with a transparent background
(art/ref/anim/<TAKE>_<view>_01.png ...), shot in Blender with flat, unlit
colours from a fixed orthographic camera. Alpha gives the silhouette; the flat
colour inside it picks the shade.

- Each flat colour is a material; the sheet's palette maps it to a shade char by nearest
  colour, so a part keeps its shade in every frame and take.
- One cell size per sheet, set by the first take (RUN). Every take of that
  sheet uses the same cell size and grid origin, and one canvas big enough for
  all of them, so switching takes never rescales or shifts the character, and
  a swinging sword is never cut off.
- Square sheets crop RUN to a square of N x N cells. Text-mode sheets make RUN
  exactly ROWS cells tall with cells ASPECT times taller than wide, matching
  the text screen on a 4:3 monitor (40x25: about 1:1.2, 80x25: about 1:2.4).

Usage: python tools/sil2art.py [N]
Writes art/anim.txt (back view: RUN, TURN-L, TURN-R, SLASH-H, SLASH-V, and the
24-frame charged CHARGE-H, CHARGE-V, then the standing IDLE and the
backstepping GUARD), art/hero40.txt and art/hero80.txt (the same takes for the 40x25 and 80x25 screens, RUN 13
cells tall), art/hero40s.txt and art/hero80s.txt (the same, flattened to 3/4
height without re-rendering), art/anim_side.txt (side view RUN, kept for
later) and art/oni40.txt, oni80.txt, oni40s.txt, oni80s.txt (the oni's front
view ONI-WALK, ONI-HIT and ONI-CHARGE on the matching hero sheet's cells).
Frames are named TAKE-01 ...
"""
import pathlib
import sys

import numpy as np
from PIL import Image

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from img2art import FIGURE_SHARE  # noqa: E402

ROOT = pathlib.Path(__file__).resolve().parent.parent
SRC = ROOT / 'art' / 'ref' / 'anim'
BACK_TAKES = ['RUN', 'TURN-L', 'TURN-R', 'SLASH-H', 'SLASH-V', 'CHARGE-H', 'CHARGE-V', 'IDLE', 'GUARD']

# Flat render colours (sRGB) of each model's materials -> shade char.
# Chars @ h m p o l show as  @ # * + : .  (darkest to lightest).
HERO = [
    ((60, 56, 56), '@'),     # hair
    ((88, 92, 112), '@'),    # hakama
    ((60, 60, 72), '@'),     # sword grip
    ((68, 108, 196), 'h'),   # kimono
    ((160, 48, 48), 'h'),    # scabbard lacquer
    ((228, 188, 128), 'm'),  # rope
    ((176, 144, 104), 'm'),  # sandals
    ((252, 220, 116), 'm'),  # gold fittings
    ((232, 236, 244), 'p'),  # blade
    ((244, 196, 164), 'o'),  # skin
    ((244, 216, 152), 'l'),  # straw hat
]
ONI = [
    ((237, 97, 75), 'h'),    # red skin
    ((203, 75, 56), '@'),    # brow ridge, nose
    ((39, 39, 48), '@'),     # eyes
    ((160, 69, 69), '@'),    # mouth
    ((124, 118, 112), '@'),  # club spikes
    ((255, 206, 63), 'p'),   # loincloth, its own shade so it stands out from the skin
    ((255, 221, 118), 'm'),  # horns
    ((179, 137, 89), 'o'),   # club
    ((250, 246, 231), 'l'),  # tusks
]
# Palette index -> share of a cell at which that colour claims the cell over
# the majority, lowest share first. The thin blade claims a cell at 15%, so it
# stays one unbroken line.
HERO_SHARES = {8: 0.15}   # blade

# output file -> (view, takes, text mode (rows, aspect, squash) or None for
# square cells, palette, claiming shares); the first take sets
# the cell size. squash < 1 flattens the silhouettes towards the ground line
# before sampling, on the same cells, so the character comes out that much
# shorter but just as wide.
ONI_TAKES = ['ONI-WALK', 'ONI-HIT', 'ONI-CHARGE']
# Sheets drawn on another sheet's cells, so the oni comes out at the hero's
# scale: the first take's centre sits on a cell centre and its lowest row (the
# soles of its feet) on a cell boundary.
CELLS_FROM = {'oni40.txt': 'hero40.txt', 'oni80.txt': 'hero80.txt',
              'oni40s.txt': 'hero40s.txt', 'oni80s.txt': 'hero80s.txt'}
SHEETS = {
    'anim.txt': ('back', BACK_TAKES, None, HERO, HERO_SHARES),
    'hero40.txt': ('back', BACK_TAKES, (13, 1.2, 1), HERO, HERO_SHARES),
    'hero80.txt': ('back', BACK_TAKES, (13, 2.4, 1), HERO, HERO_SHARES),
    'hero40s.txt': ('back', BACK_TAKES, (13, 1.2, 0.75), HERO, HERO_SHARES),
    'hero80s.txt': ('back', BACK_TAKES, (13, 2.4, 0.75), HERO, HERO_SHARES),
    'anim_side.txt': ('side', ['RUN'], None, HERO, HERO_SHARES),
    'oni40.txt': ('front', ONI_TAKES, (13, 1.2, 1), ONI, {}),
    'oni80.txt': ('front', ONI_TAKES, (13, 2.4, 1), ONI, {}),
    'oni40s.txt': ('front', ONI_TAKES, (13, 1.2, 0.75), ONI, {}),
    'oni80s.txt': ('front', ONI_TAKES, (13, 2.4, 0.75), ONI, {}),
}
# Takes played backwards: SLASH-H was shot swinging right to left, and is used
# left to right. Frame 1 (the run pose) stays first so the take still joins RUN.
REVERSED = {'SLASH-H'}
ALPHA_MIN = 128


def load(take, view):
    paths = sorted(SRC.glob(f'{take}_{view}_*.png'))
    if not paths:
        sys.exit(f'no frames for {take} {view} in {SRC}')
    if take in REVERSED:
        paths = paths[:1] + paths[:0:-1]
    imgs = [np.asarray(Image.open(p).convert('RGBA')) for p in paths]
    return [(im[..., :3].astype(float), im[..., 3] >= ALPHA_MIN) for im in imgs]


def bbox(masks):
    ys, xs = np.nonzero(np.any(masks, axis=0))
    return ys.min(), ys.max() + 1, xs.min(), xs.max() + 1


def grid_for(takes, n, text, cell=None):
    """Cell size from the first take, or `cell` (cw, ch) when given; canvas
    covering every take.

    Square: the first take cropped to a square of n x n cells. Text mode
    (rows, aspect, squash): the unsquashed first take is exactly `rows` cells
    tall, cells are `aspect` times taller than wide, and its centre sits on a
    cell centre. Squashing keeps the first take's lowest row (the ground line)
    on a cell boundary. Returns the cell size, grid origin, canvas size and
    the ground line (pixel row) that squashing pivots on.
    """
    y0, y1, x0, x1 = bbox([m for _, m in takes[0][1]])
    sq = text[2] if text else 1
    if cell:
        cw, ch = cell
        top, left = y1, (x0 + x1) / 2 - cw / 2
    elif text:
        rows, aspect = text[:2]
        ch = (y1 - y0) / rows
        cw = ch / aspect
        top, left = y0, (x0 + x1) / 2 - cw / 2
    else:
        side = max(y1 - y0, x1 - x0)
        ch = cw = side / n
        top, left = (y0 + y1) / 2 - side / 2, (x0 + x1) / 2 - side / 2
    a0, a1, b0, b1 = bbox([m for _, frames in takes for _, m in frames])
    a0, a1 = y1 - (y1 - a0) * sq, y1 - (y1 - a1) * sq
    gy0, gx0 = int(np.floor((a0 - top) / ch + 1e-6)), int(np.floor((b0 - left) / cw + 1e-6))
    gy1, gx1 = int(np.ceil((a1 - top) / ch - 1e-6)), int(np.ceil((b1 - left) / cw - 1e-6))
    return cw, ch, top + gy0 * ch, left + gx0 * cw, gx1 - gx0, gy1 - gy0, y1


def cells(rgb, mask, palette, shares, cw, ch, top, left, w, h, ground=0, sq=1):
    """Sample one frame. With sq < 1 the picture is first flattened towards
    the ground row: an output row y shows source row ground - (ground - y) / sq."""
    src = lambda y: ground - (ground - y) / sq
    ih, iw = mask.shape
    colours = np.array([c for c, _ in palette], dtype=float)
    labels = np.full((ih, iw), -1)
    labels[mask] = np.argmin(((rgb[mask][:, None, :] - colours[None]) ** 2).sum(-1), axis=1)
    rows = []
    for gy in range(h):
        row = ''
        for gx in range(w):
            ya, yb = int(round(src(top + gy * ch))), int(round(src(top + (gy + 1) * ch)))
            xa, xb = int(round(left + gx * cw)), int(round(left + (gx + 1) * cw))
            ya, yb, xa, xb = max(ya, 0), min(yb, ih), max(xa, 0), min(xb, iw)
            block = labels[ya:yb, xa:xb].ravel() if yb > ya and xb > xa else np.array([-1])
            on = block[block >= 0]
            claim = next((i for i, s in sorted(shares.items(), key=lambda kv: kv[1])
                          if np.count_nonzero(on == i) >= s * len(block)), None)
            if claim is not None:
                row += palette[claim][1]
            elif len(on) >= FIGURE_SHARE * len(block):
                row += palette[int(np.bincount(on).argmax())][1]
            else:
                row += ' '
        rows.append(row.rstrip())
    while rows and not rows[0]:
        rows.pop(0)
    return rows


def main():
    n = int(sys.argv[1]) if len(sys.argv) > 1 else 32
    cache, sizes = {}, {}
    for out, (view, names, text, palette, shares) in SHEETS.items():
        for t in names:
            if (t, view) not in cache:
                cache[t, view] = load(t, view)
        takes = [(t, cache[t, view]) for t in names]
        cell = sizes[CELLS_FROM[out]] if out in CELLS_FROM else None
        cw, ch, top, left, w, h, ground = grid_for(takes, n, text, cell)
        sizes[out] = cw, ch
        sq = text[2] if text else 1
        if cell:
            size = f'{cw:.1f} x {ch:.1f} px per cell, the cells of {CELLS_FROM[out]}'
        elif text:
            size = f'{cw:.1f} x {ch:.1f} px per cell, {names[0]} {text[0]} cells tall'
        else:
            size = f'{cw:.1f} px per cell'
        if sq != 1:
            size += f', squashed to {sq:g} of its height'
        lines = [f'; GENERATED by tools/sil2art.py from art/ref/anim/*_{view}_*.png',
                 f'; {view} view, 12 fps, {size}', '']
        for take, frames in takes:
            for k, (rgb, mask) in enumerate(frames, 1):
                lines += [f'=FRAME {take}-{k:02d} {w} {h}']
                lines += cells(rgb, mask, palette, shares, cw, ch, top, left, w, h, ground, sq) + ['=END', '']
        path = ROOT / 'art' / out
        path.write_text('\n'.join(lines), encoding='utf-8')
        print(f'{path.relative_to(ROOT)}: {view}, {len(takes)} takes, {w}x{h} cells')


if __name__ == '__main__':
    main()
