"""Convert rendered silhouette sequences into character-cell animation frames.

Each take is a numbered PNG sequence with a transparent background
(art/ref/anim/<TAKE>_<view>_01.png ...), shot in Blender with flat, unlit
colours from a fixed orthographic camera. Alpha gives the silhouette; the flat
colour inside it picks the shade.

- Each flat colour is a material; PALETTE maps it to a shade char by nearest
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
24-frame charged CHARGE-H, CHARGE-V, then the standing IDLE, the backstepping
GUARD, the 24-frame forward ROLL and the DOWN fall to prone), art/hero40.txt
and art/hero80.txt (the same takes for the 40x25 and 80x25 screens, RUN 13
cells tall) and art/anim_side.txt (side view RUN, kept for later).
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
BACK_TAKES = ['RUN', 'TURN-L', 'TURN-R', 'SLASH-H', 'SLASH-V', 'CHARGE-H', 'CHARGE-V', 'IDLE', 'GUARD', 'ROLL', 'DOWN']
# output file -> (view, takes, text mode (rows, aspect) or None for square cells);
# the first take sets the cell size
SHEETS = {
    'anim.txt': ('back', BACK_TAKES, None),
    'hero40.txt': ('back', BACK_TAKES, (13, 1.2)),
    'hero80.txt': ('back', BACK_TAKES, (13, 2.4)),
    'anim_side.txt': ('side', ['RUN'], None),
}
# Takes played backwards: SLASH-H was shot swinging right to left, and is used
# left to right. Frame 1 (the run pose) stays first so the take still joins RUN.
REVERSED = {'SLASH-H'}
ALPHA_MIN = 128
# Flat render colours (sRGB) of the model's materials -> shade char.
# Chars @ h m p o l show as  @ # * + : .  (darkest to lightest).
PALETTE = [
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
COLOURS = np.array([c for c, _ in PALETTE], dtype=float)
BLADE = 8                 # PALETTE index of the blade
BLADE_SHARE = 0.15        # the thin blade claims a cell at this share, so it stays one unbroken line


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


def grid_for(takes, n, text):
    """Cell size from the first take; canvas covering every take.

    Square: the first take cropped to a square of n x n cells. Text mode
    (rows, aspect): the first take is exactly `rows` cells tall, cells are
    `aspect` times taller than wide, and its centre sits on a cell centre.
    """
    y0, y1, x0, x1 = bbox([m for _, m in takes[0][1]])
    if text:
        rows, aspect = text
        ch = (y1 - y0) / rows
        cw = ch / aspect
        top, left = y0, (x0 + x1) / 2 - cw / 2
    else:
        side = max(y1 - y0, x1 - x0)
        ch = cw = side / n
        top, left = (y0 + y1) / 2 - side / 2, (x0 + x1) / 2 - side / 2
    a0, a1, b0, b1 = bbox([m for _, frames in takes for _, m in frames])
    gy0, gx0 = int(np.floor((a0 - top) / ch + 1e-6)), int(np.floor((b0 - left) / cw + 1e-6))
    gy1, gx1 = int(np.ceil((a1 - top) / ch - 1e-6)), int(np.ceil((b1 - left) / cw - 1e-6))
    return cw, ch, top + gy0 * ch, left + gx0 * cw, gx1 - gx0, gy1 - gy0


def cells(rgb, mask, cw, ch, top, left, w, h):
    ih, iw = mask.shape
    labels = np.full((ih, iw), -1)
    labels[mask] = np.argmin(((rgb[mask][:, None, :] - COLOURS[None]) ** 2).sum(-1), axis=1)
    rows = []
    for gy in range(h):
        row = ''
        for gx in range(w):
            ya, yb = int(round(top + gy * ch)), int(round(top + (gy + 1) * ch))
            xa, xb = int(round(left + gx * cw)), int(round(left + (gx + 1) * cw))
            ya, yb, xa, xb = max(ya, 0), min(yb, ih), max(xa, 0), min(xb, iw)
            block = labels[ya:yb, xa:xb].ravel() if yb > ya and xb > xa else np.array([-1])
            on = block[block >= 0]
            if np.count_nonzero(on == BLADE) >= BLADE_SHARE * len(block):
                row += PALETTE[BLADE][1]
            elif len(on) >= FIGURE_SHARE * len(block):
                row += PALETTE[int(np.bincount(on).argmax())][1]
            else:
                row += ' '
        rows.append(row.rstrip())
    while rows and not rows[0]:
        rows.pop(0)
    return rows


def main():
    n = int(sys.argv[1]) if len(sys.argv) > 1 else 32
    cache = {}
    for out, (view, names, text) in SHEETS.items():
        for t in names:
            if (t, view) not in cache:
                cache[t, view] = load(t, view)
        takes = [(t, cache[t, view]) for t in names]
        cw, ch, top, left, w, h = grid_for(takes, n, text)
        size = f'{cw:.1f} x {ch:.1f} px per cell, {names[0]} {text[0]} cells tall' if text else f'{cw:.1f} px per cell'
        lines = [f'; GENERATED by tools/sil2art.py from art/ref/anim/*_{view}_*.png',
                 f'; {view} view, 12 fps, {size}', '']
        for take, frames in takes:
            for k, (rgb, mask) in enumerate(frames, 1):
                lines += [f'=FRAME {take}-{k:02d} {w} {h}']
                lines += cells(rgb, mask, cw, ch, top, left, w, h) + ['=END', '']
        path = ROOT / 'art' / out
        path.write_text('\n'.join(lines), encoding='utf-8')
        print(f'{path.relative_to(ROOT)}: {view}, {len(takes)} takes, {w}x{h} cells')


if __name__ == '__main__':
    main()
