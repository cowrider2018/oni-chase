"""Convert rendered silhouette sequences into character-cell animation frames.

Each take is a numbered PNG sequence with a transparent background
(art/ref/anim/<TAKE>_<view>_01.png ...), shot in Blender with flat, unlit
colours from a fixed orthographic camera. Alpha gives the silhouette; the flat
colour inside it picks the shade.

- Each flat colour is a material; PALETTE maps it to a shade char by nearest
  colour, so a part keeps its shade in every frame and take.
- One cell size per view: the RUN take's silhouettes, cropped to a square, make
  N x N cells. Every take of that view uses the same cell size and grid origin,
  and one canvas big enough for all of them, so switching takes never rescales
  or shifts the character, and a swinging sword is never cut off.

Usage: python tools/sil2art.py [N]
Writes art/anim.txt (back view: RUN, TURN-L, TURN-R, SLASH-H, SLASH-V, and the
24-frame charged CHARGE-H, CHARGE-V) and
art/anim_side.txt (side view RUN, kept for later). Frames are named TAKE-01 ...
"""
import pathlib
import sys

import numpy as np
from PIL import Image

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from img2art import FIGURE_SHARE  # noqa: E402

ROOT = pathlib.Path(__file__).resolve().parent.parent
SRC = ROOT / 'art' / 'ref' / 'anim'
SHEETS = {  # output file -> (view, takes); the first take sets the cell size
    'anim.txt': ('back', ['RUN', 'TURN-L', 'TURN-R', 'SLASH-H', 'SLASH-V', 'CHARGE-H', 'CHARGE-V']),
    'anim_side.txt': ('side', ['RUN']),
}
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
HAT = 10                  # PALETTE index of the straw hat
# Exception, one take only: while the jump chop winds up, the hand sits under the
# hat brim, so the hat hides the hilt and the blade root. In these frames the
# sword is drawn over the hat (never over the body), from a sword-only pass
# <TAKE>_sword_NN.png shot with the same camera.
SWORD_OVER_HAT = {'CHARGE-V': range(3, 15)}   # charge frames only; frames 1-2 still match RUN


def nearest(rgb):
    return np.argmin(((rgb[..., None, :] - COLOURS) ** 2).sum(-1), axis=-1)


def sword_over_hat(take, k, rgb, mask):
    sword = np.asarray(Image.open(SRC / f'{take}_sword_{k:02d}.png').convert('RGBA'))
    over = (sword[..., 3] >= ALPHA_MIN) & mask & (nearest(rgb) == HAT)
    rgb = rgb.copy()
    rgb[over] = sword[..., :3][over]
    return rgb


def load(take, view):
    paths = sorted(SRC.glob(f'{take}_{view}_*.png'))
    if not paths:
        sys.exit(f'no frames for {take} {view} in {SRC}')
    frames = []
    for k, p in enumerate(paths, 1):
        im = np.asarray(Image.open(p).convert('RGBA'))
        rgb, mask = im[..., :3].astype(float), im[..., 3] >= ALPHA_MIN
        if view == 'back' and k in SWORD_OVER_HAT.get(take, ()):
            rgb = sword_over_hat(take, k, rgb, mask)
        frames.append((rgb, mask))
    return frames


def bbox(masks):
    ys, xs = np.nonzero(np.any(masks, axis=0))
    return ys.min(), ys.max() + 1, xs.min(), xs.max() + 1


def grid_for(takes, n):
    """Cell size from the first take's square crop; canvas covering every take."""
    y0, y1, x0, x1 = bbox([m for _, m in takes[0][1]])
    side = max(y1 - y0, x1 - x0)
    cell = side / n
    top, left = (y0 + y1) / 2 - side / 2, (x0 + x1) / 2 - side / 2
    a0, a1, b0, b1 = bbox([m for _, frames in takes for _, m in frames])
    gy0, gx0 = int(np.floor((a0 - top) / cell)), int(np.floor((b0 - left) / cell))
    gy1, gx1 = int(np.ceil((a1 - top) / cell)), int(np.ceil((b1 - left) / cell))
    return cell, top + gy0 * cell, left + gx0 * cell, gx1 - gx0, gy1 - gy0


def cells(rgb, mask, cell, top, left, w, h):
    ih, iw = mask.shape
    labels = np.full((ih, iw), -1)
    labels[mask] = np.argmin(((rgb[mask][:, None, :] - COLOURS[None]) ** 2).sum(-1), axis=1)
    rows = []
    for gy in range(h):
        row = ''
        for gx in range(w):
            ya, yb = int(round(top + gy * cell)), int(round(top + (gy + 1) * cell))
            xa, xb = int(round(left + gx * cell)), int(round(left + (gx + 1) * cell))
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
    sheets = {out: (view, [(t, load(t, view)) for t in takes]) for out, (view, takes) in SHEETS.items()}
    for out, (view, takes) in sheets.items():
        cell, top, left, w, h = grid_for(takes, n)
        lines = [f'; GENERATED by tools/sil2art.py from art/ref/anim/*_{view}_*.png',
                 f'; {view} view, 12 fps, {cell:.1f} px per cell', '']
        for take, frames in takes:
            for k, (rgb, mask) in enumerate(frames, 1):
                lines += [f'=FRAME {take}-{k:02d} {w} {h}']
                lines += cells(rgb, mask, cell, top, left, w, h) + ['=END', '']
        path = ROOT / 'art' / out
        path.write_text('\n'.join(lines), encoding='utf-8')
        print(f'{path.relative_to(ROOT)}: {view}, {len(takes)} takes, {w}x{h} cells')


if __name__ == '__main__':
    main()
