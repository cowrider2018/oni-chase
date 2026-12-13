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
cells tall), art/hero80x6.txt (the same for six 80x25 windows tiled 2 x 3, RUN 26
cells tall), art/hero40s.txt and art/hero80s.txt (the same, flattened to 3/4
height without re-rendering), art/anim_side.txt (side view RUN, kept for
later) and art/oni40.txt, oni80.txt, oni40s.txt, oni80s.txt, oni80x6.txt (the oni's front
view ONI-WALK, ONI-HIT and ONI-CHARGE, and ONI-WALK30 / 60 and ONI-CHARGE30 / 60 shot 30 and 60
degrees round to the oni's left, the same with R round to its right, on the matching hero
sheet's cells), and art/hero2d.txt and art/oni2d.txt (the side views for the
2D chase on the 80x25 screen, RUN 10 cells tall: the hero and the fleeing oni
face right, the oni's leaping chop faces left), and art/hero2d50.txt and
art/oni2d50.txt (the same side views for the 240x50 screen, RUN 20 cells tall),
and art/tengu2d.txt and art/tengu2dl.txt (the tengu samurai's TENGU-RUN,
TENGU-IAI and TENGU-HIT shot from its right and its left, all of them, sword
swings included, 32 cell widths (14 rows) tall, cut at the ground, each part's shade moved
by a lighting pass in art/ref/anim/light/, each cell given its part's
colour).
Frames are named TAKE-01 ...
A take written TAKE@view is loaded from that view instead of the sheet's.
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
# The eyes are left blank and show the paper, so they read as white.
ONI = [
    ((237, 97, 75), 'h'),    # red skin, nose
    ((203, 75, 56), '@'),    # brows
    ((90, 200, 255), ' '),   # eyes, blank
    ((160, 69, 69), '@'),    # mouth
    ((124, 118, 112), '@'),  # club spikes
    ((255, 206, 63), 'p'),   # loincloth, its own shade so it stands out from the skin
    ((255, 221, 118), 'm'),  # horns
    ((179, 137, 89), 'o'),   # club
    ((250, 246, 231), 'l'),  # tusks
]
# The tengu samurai (tengu_v5.blend): Workbench flat colours
# of its materials, each at the shade it starts from before the lighting pass
# (LIGHT) moves it. Shades darkest to lightest: @ h m p o l. Spread over all
# six and kept light, since the paper is light: only the hair, soles, gloves
# and rivets start at @; the dark cloth and plates at h or m; the reds at p
# (the face too, between the dark hair and the light hat), and the blade, so
# it is still a line where the light turns it a shade lighter; the gold, hilt,
# skin and hat at o.
TENGU = [
    ((30, 28, 37), '@'),     # 0 hair
    ((80, 34, 45), 'm'),     # 1 kusazuri plates
    ((89, 22, 29), 'h'),     # 2 hakama, knee backs
    ((63, 53, 63), 'h'),     # 3 cape lining
    ((56, 39, 60), 'h'),     # 4 sode rims
    ((89, 44, 53), 'm'),     # 5 straps, knots
    ((77, 56, 53), 'm'),     # 6 hat underside
    ((45, 40, 55), '@'),     # 7 soles
    ((69, 33, 48), 'm'),     # 8 sode tops
    ((44, 41, 48), '@'),     # 9 gloves
    ((75, 53, 66), 'm'),     # 10 knee guards
    ((60, 45, 50), 'h'),     # 11 collar
    ((48, 29, 34), '@'),     # 12 rivets
    ((80, 85, 80), 'h'),     # 13 moustache
    ((206, 56, 60), 'p'),    # 14 face, nose
    ((190, 45, 52), 'p'),    # 15 cape
    ((184, 48, 56), 'p'),    # 16 sash
    ((188, 48, 56), 'p'),    # 17 feet
    ((170, 44, 53), 'p'),    # 18 bracers
    ((139, 34, 38), 'm'),    # 19 chest plate
    ((124, 36, 44), 'm'),    # 20 shins
    ((150, 40, 45), 'm'),    # 21 scabbard
    ((149, 56, 63), 'p'),    # 22 knee rivets
    ((205, 160, 95), 'o'),   # 23 gold
    ((115, 66, 33), 'p'),    # 24 collar gold
    ((237, 149, 48), 'o'),   # 25 eyes
    ((206, 212, 221), 'p'),  # 26 blade
    ((231, 231, 231), 'o'),  # 27 hilt
    ((200, 200, 190), 'o'),  # 28 fangs
    ((231, 155, 139), 'o'),  # 29 skin, ears
    ((162, 104, 100), 'o'),  # 30 hat
]
# The thin blade claims a cell at 15% like the old hero's; the face and its long
# nose at 30%, so the nose stays a line.
TENGU_SHARES = {26: 0.15, 14: 0.3}
# Each tengu material's colour (GW-BASIC's COLOR 0-15; web/ink.js turns them
# into inks), by TENGU index, so the parts are told apart by colour and the
# shade characters show light and shade: 12 light red the face and nose, 4 red
# the cape, sash, armour, feet and scabbard, 5 magenta (a wine ink) the
# hakama, kusazuri, straps, sode tops and knee guards, 0 black the hair, cape
# lining, sode rims, gloves, soles, collar and rivets, 6 brown the hat, 14
# yellow (gold) the gold fittings and eyes, 13 light magenta (flesh) the skin,
# 9 light blue (steel) the blade, 8 grey the hilt and moustache, 15 white the
# fangs.
TENGU_COLOURS = [0, 5, 5, 0, 0, 5, 6, 0, 5, 0, 5, 0, 0, 8, 12, 4, 4, 4, 4, 4, 4, 4, 4, 14, 6, 14, 9, 8, 15, 13, 6]
# Palette index -> share of a cell at which that colour claims the cell over
# the majority, lowest share first. The thin blade claims a cell at 15%, so it
# stays one unbroken line.
HERO_SHARES = {8: 0.15}   # blade
# The face (brows, eyes, mouth) and the slim horns claim a cell at 30%, so the
# expression and both horns survive coarse cells. The two lower tusks are
# markers: one cell each.
ONI_SHARES = {1: 0.3, 2: 0.3, 3: 0.3, 6: 0.3}
ONI_TUSK = 8

# output file -> (view, takes, text mode (rows, aspect, squash) or None for
# square cells, palette, claiming shares, marker index or None); the first take sets
# the cell size. squash < 1 flattens the silhouettes towards the ground line
# before sampling, on the same cells, so the character comes out that much
# shorter but just as wide.
ONI_TAKES = ['ONI-WALK', 'ONI-HIT', 'ONI-CHARGE', 'ONI-WALK30', 'ONI-WALK60', 'ONI-CHARGE30', 'ONI-CHARGE60',
             'ONI-WALK30R', 'ONI-WALK60R', 'ONI-CHARGE30R', 'ONI-CHARGE60R']
# Sheets drawn on another sheet's cells, so the oni comes out at the hero's
# scale: the first take's centre sits on a cell centre and its lowest row (the
# soles of its feet) on a cell boundary.
CELLS_FROM = {'oni40.txt': 'hero40.txt', 'oni80.txt': 'hero80.txt',
              'oni40s.txt': 'hero40s.txt', 'oni80s.txt': 'hero80s.txt', 'oni80x6.txt': 'hero80x6.txt',
              'oni2d.txt': 'hero2d.txt', 'oni2d50.txt': 'hero2d50.txt'}
# The 2D chase is shot from the side: SilCamRight for the hero (facing right),
# SilCamOniRight for the fleeing oni and SilCamOniLeft for its leaping chop
# back at the hero (facing left).
SIDE_TAKES = ['RUN', 'JUMP', 'GUARD-S', 'SLASH-H', 'SLASH-V', 'CHARGE-H', 'CHARGE-V']
TENGU_TAKES = ['TENGU-RUN', 'TENGU-IAI', 'TENGU-HIT']
ONI_SIDE_TAKES = ['ONI-RUN', 'ONI-THROW', 'ONI-CHARGE@left']
SHEETS = {
    'anim.txt': ('back', BACK_TAKES, None, HERO, HERO_SHARES, None),
    'hero40.txt': ('back', BACK_TAKES, (13, 1.2, 1), HERO, HERO_SHARES, None),
    'hero80.txt': ('back', BACK_TAKES, (13, 2.4, 1), HERO, HERO_SHARES, None),
    'hero40s.txt': ('back', BACK_TAKES, (13, 1.2, 0.75), HERO, HERO_SHARES, None),
    'hero80s.txt': ('back', BACK_TAKES, (13, 2.4, 0.75), HERO, HERO_SHARES, None),
    # Six 80x25 windows tiled 2 high by 3 wide make one 240x50 screen of
    # 80-column cells; at twice one window's detail, RUN is 26 cells tall.
    'hero80x6.txt': ('back', BACK_TAKES, (26, 2.4, 1), HERO, HERO_SHARES, None),
    'anim_side.txt': ('side', ['RUN'], None, HERO, HERO_SHARES, None),
    'oni40.txt': ('front', ONI_TAKES, (13, 1.2, 1), ONI, ONI_SHARES, ONI_TUSK),
    'oni80.txt': ('front', ONI_TAKES, (13, 2.4, 1), ONI, ONI_SHARES, ONI_TUSK),
    'oni40s.txt': ('front', ONI_TAKES, (13, 1.2, 0.75), ONI, ONI_SHARES, ONI_TUSK),
    'oni80s.txt': ('front', ONI_TAKES, (13, 2.4, 0.75), ONI, ONI_SHARES, ONI_TUSK),
    'oni80x6.txt': ('front', ONI_TAKES, (26, 2.4, 1), ONI, ONI_SHARES, ONI_TUSK),
    'hero2d.txt': ('right', SIDE_TAKES, (10, 2.4, 1), HERO, HERO_SHARES, None),
    'oni2d.txt': ('right', ONI_SIDE_TAKES, (10, 2.4, 1), ONI, ONI_SHARES, ONI_TUSK),
    # The same side views for the 240x50 screen: twice the detail, RUN 20 cells tall.
    'hero2d50.txt': ('right', SIDE_TAKES, (20, 2.4, 1), HERO, HERO_SHARES, None),
    'oni2d50.txt': ('right', ONI_SIDE_TAKES, (20, 2.4, 1), ONI, ONI_SHARES, ONI_TUSK),
    # The tengu samurai (the new hero) for the 160x50 screen, shot from both
    # sides: Cam2D_P90 facing right and Cam2D_M90 facing left, real left-facing
    # frames so the sword stays in the right hand. The cells are sized by FIT,
    # not by a row count.
    'tengu2d.txt': ('right', TENGU_TAKES, (None, 2.4, 1), TENGU, TENGU_SHARES, None),
    'tengu2dl.txt': ('left', TENGU_TAKES, (None, 2.4, 1), TENGU, TENGU_SHARES, None),
}
CELLS_FROM['tengu2dl.txt'] = 'tengu2d.txt'
# Sheets whose cells are sized so all their takes together, sword swings
# included (and cut at the ground, see GROUND_CLIP), are exactly this many
# cell widths tall: a box this many cells wide would be a square on the screen.
# On the 1:2.4 text screen 32 widths are 13.3 rows; the width follows from the
# shot. The grid's left edge is on that union's left edge and the first take's
# lowest row (the ground) on a cell boundary.
FIT = {'tengu2d.txt': 32, 'tengu2dl.txt': 32}
# Sheets cut at the ground (the first take's lowest row): what dips below it in
# the shot (a cape hem, a scabbard tip) is hidden by the ledge, and would
# otherwise lift the frame when it is dropped onto the ledge.
GROUND_CLIP = {'tengu2d.txt', 'tengu2dl.txt'}
FPS = {'tengu2d.txt': 24, 'tengu2dl.txt': 24}
# Takes played backwards: SLASH-H was shot swinging right to left, and is used
# left to right. Frame 1 (the run pose) stays first so the take still joins RUN.
REVERSED = {'SLASH-H'}
ALPHA_MIN = 128
# The shade chars, darkest to lightest.
SHADES = '@hmpol'
# Sheets shaded by a lighting pass: the same takes shot again from the same
# cameras in Workbench Studio light, every surface one grey, into
# art/ref/anim/light/. A pixel starts at its colour's shade in the palette and
# moves one shade darker where that pass is darker than the first value
# (surfaces turned from the light) and one lighter where it is brighter than
# the second (surfaces facing it), so a part keeps its shade but shows its form.
LIGHT_SRC = SRC / 'light'
LIGHT = {'tengu2d.txt': (90, 150), 'tengu2dl.txt': (90, 150)}
# Sheets that give every cell a colour too (a palette index -> colour list):
# the colour of the material that picks the cell, written after the frame's
# rows as =COLOR and a hex digit a cell.
COLOURS = {'tengu2d.txt': TENGU_COLOURS, 'tengu2dl.txt': TENGU_COLOURS}


def load(take, view, src=SRC):
    paths = sorted(src.glob(f'{take}_{view}_*.png'))
    if not paths:
        sys.exit(f'no frames for {take} {view} in {src}')
    if take in REVERSED:
        paths = paths[:1] + paths[:0:-1]
    imgs = [np.asarray(Image.open(p).convert('RGBA')) for p in paths]
    return [(im[..., :3].astype(float), im[..., 3] >= ALPHA_MIN) for im in imgs]


def load_light(take, view):
    """The lighting pass of a take: one grey per pixel (0-255)."""
    return [rgb.mean(-1) for rgb, _ in load(take, view, LIGHT_SRC)]


def bbox(masks):
    ys, xs = np.nonzero(np.any(masks, axis=0))
    return ys.min(), ys.max() + 1, xs.min(), xs.max() + 1


def grid_for(takes, n, text, cell=None, fit=None, clip=False):
    """Cell size from the first take, or `cell` (cw, ch) when given; canvas
    covering every take.

    Square: the first take cropped to a square of n x n cells. Text mode
    (rows, aspect, squash): the unsquashed first take is exactly `rows` cells
    tall, cells are `aspect` times taller than wide, and its centre sits on a
    cell centre. Squashing keeps the first take's lowest row (the ground line)
    on a cell boundary. With `fit`, every take together is exactly `fit` cell
    widths tall instead (or `cell` sized), the grid starts at their left edge
    and the first take's lowest row is on a cell boundary; with `clip`, nothing
    below that row counts. Returns the cell size, grid origin, canvas size and the
    ground line (pixel row) that squashing pivots on.
    """
    y0, y1, x0, x1 = bbox([m for _, m in takes[0][1]])
    sq = text[2] if text else 1
    if fit:
        a0, a1, b0, b1 = bbox([m for _, frames in takes for _, m in frames])
        if clip:
            a1 = min(a1, y1)
        cw, ch = cell if cell else ((a1 - a0) / fit, (a1 - a0) / fit * text[1])
        top, left = y1, b0
    elif cell:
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
    if clip:
        a1 = min(a1, y1)
    a0, a1 = y1 - (y1 - a0) * sq, y1 - (y1 - a1) * sq
    gy0, gx0 = int(np.floor((a0 - top) / ch + 1e-6)), int(np.floor((b0 - left) / cw + 1e-6))
    gy1, gx1 = int(np.ceil((a1 - top) / ch - 1e-6)), int(np.ceil((b1 - left) / cw - 1e-6))
    return cw, ch, top + gy0 * ch, left + gx0 * cw, gx1 - gx0, gy1 - gy0, y1


def cells(rgb, mask, palette, shares, mark, cw, ch, top, left, w, h, ground=0, sq=1, light=None, inks=None):
    """Sample one frame. With sq < 1 the picture is first flattened towards
    the ground row: an output row y shows source row ground - (ground - y) / sq.

    `light` is (lighting pass, (dark, lit)) or None: with it every figure pixel
    gets its palette shade moved by the lighting (see LIGHT), and a cell shows
    the shade most of its figure pixels have (a claimed cell: most of the
    claiming colour's pixels), not the shade of its most common colour.

    With `inks` (a colour for each palette index) it returns the rows and,
    as many, rows of colours: a hex digit a cell, the colour of the claiming
    material or else the most common one, a space where the row is blank.

    `mark` is a palette index (or None) drawn as markers, not sampled: its
    pixels count towards the figure but do not vote (a cell with no other
    votes takes the first palette colour), and each blob of them (split
    left/right at the widest gap between their columns) becomes exactly one
    cell at its centroid, so a small part shows as one cell in every frame."""
    src = lambda y: ground - (ground - y) / sq
    ih, iw = mask.shape
    colours = np.array([c for c, _ in palette], dtype=float)
    labels = np.full((ih, iw), -1)
    labels[mask] = np.argmin(((rgb[mask][:, None, :] - colours[None]) ** 2).sum(-1), axis=1)
    marked = labels == mark if mark is not None else np.zeros_like(mask)
    labels[marked] = -2
    shade = None
    if light is not None:
        grey, (dark, lit) = light
        base = np.array([SHADES.index(c) for _, c in palette])
        shade = np.full((ih, iw), -1)
        step = (grey[mask] > lit).astype(int) - (grey[mask] < dark).astype(int)
        shade[mask] = np.clip(base[labels[mask]] + step, 0, len(SHADES) - 1)
    grid, tint = [], []
    for gy in range(h):
        row, hue = [], []
        tint.append(hue)
        for gx in range(w):
            ya, yb = int(round(src(top + gy * ch))), int(round(src(top + (gy + 1) * ch)))
            xa, xb = int(round(left + gx * cw)), int(round(left + (gx + 1) * cw))
            ya, yb, xa, xb = max(ya, 0), min(yb, ih), max(xa, 0), min(xb, iw)
            block = labels[ya:yb, xa:xb].ravel() if yb > ya and xb > xa else np.array([-1])
            on = block[block >= 0]
            figure = np.count_nonzero(block != -1)
            claim = next((i for i, s in sorted(shares.items(), key=lambda kv: kv[1])
                          if np.count_nonzero(on == i) >= s * len(block)), None)
            if inks is not None:
                pick = claim if claim is not None else (int(np.bincount(on).argmax()) if len(on) else 0)
                hue.append('%x' % inks[pick])
            if shade is not None and (claim is not None or figure >= FIGURE_SHARE * len(block)):
                tone = shade[ya:yb, xa:xb].ravel()
                tone = tone[block == claim] if claim is not None else tone[block >= 0]
                row.append(SHADES[int(np.bincount(tone).argmax())])
            elif claim is not None:
                row.append(palette[claim][1])
            elif figure >= FIGURE_SHARE * len(block):
                row.append(palette[int(np.bincount(on).argmax()) if len(on) else 0][1])
            else:
                row.append(' ')
        grid.append(row)
    for ys, xs in blobs(marked):
        gy = int((ground - (ground - ys.mean()) * sq - top) // ch)
        gx = int((xs.mean() - left) // cw)
        if 0 <= gy < h and 0 <= gx < w:
            grid[gy][gx] = palette[mark][1]
    rows = [''.join(r).rstrip() for r in grid]
    hues = [''.join(c if s != ' ' else ' ' for s, c in zip(r, t)).rstrip() for r, t in zip(grid, tint)]
    while rows and not rows[0]:
        rows.pop(0)
        hues.pop(0)
    return (rows, hues) if inks is not None else rows


def blobs(marked, gap=3):
    """Pixel rows and columns of the marked area, as one blob, or two split
    at the widest run of empty columns if that run is wider than `gap`."""
    ys, xs = np.nonzero(marked)
    if not len(xs):
        return []
    cols = np.unique(xs)
    steps = np.diff(cols)
    if len(steps) and steps.max() > gap:
        cut = cols[np.argmax(steps)]
        return [(ys[xs <= cut], xs[xs <= cut]), (ys[xs > cut], xs[xs > cut])]
    return [(ys, xs)]


def main():
    n = int(sys.argv[1]) if len(sys.argv) > 1 else 32
    cache, sizes = {}, {}
    for out, (view, names, text, palette, shares, mark) in SHEETS.items():
        specs = [(t.split('@')[0], t.split('@')[1] if '@' in t else view) for t in names]
        for t, v in specs:
            if (t, v) not in cache:
                cache[t, v] = load(t, v)
        takes = [(t, cache[t, v]) for t, v in specs]
        names = [t for t, _ in specs]
        cell = sizes[CELLS_FROM[out]] if out in CELLS_FROM else None
        clip = out in GROUND_CLIP
        cw, ch, top, left, w, h, ground = grid_for(takes, n, text, cell, FIT.get(out), clip)
        sizes[out] = cw, ch
        sq = text[2] if text else 1
        if out in FIT:
            size = f'{cw:.1f} x {ch:.1f} px per cell, every take {FIT[out]} cell widths tall'
            if clip:
                size += ', cut at the ground'
        elif cell:
            size = f'{cw:.1f} x {ch:.1f} px per cell, the cells of {CELLS_FROM[out]}'
        elif text:
            size = f'{cw:.1f} x {ch:.1f} px per cell, {names[0]} {text[0]} cells tall'
        else:
            size = f'{cw:.1f} px per cell'
        if sq != 1:
            size += f', squashed to {sq:g} of its height'
        lines = [f'; GENERATED by tools/sil2art.py from art/ref/anim/*_{view}_*.png',
                 f'; {view} view, {FPS.get(out, 12)} fps, {size}', '']
        for (take, frames), (_, v) in zip(takes, specs):
            greys = load_light(take, v) if out in LIGHT else [None] * len(frames)
            for k, ((rgb, mask), grey) in enumerate(zip(frames, greys), 1):
                if clip:
                    mask = mask.copy()
                    mask[int(ground):] = False
                light = (grey, LIGHT[out]) if grey is not None else None
                lines += [f'=FRAME {take}-{k:02d} {w} {h}']
                got = cells(rgb, mask, palette, shares, mark, cw, ch, top, left, w, h, ground, sq,
                            light, COLOURS.get(out))
                lines += got[0] + ['=COLOR'] + got[1] if out in COLOURS else got
                lines += ['=END', '']
        path = ROOT / 'art' / out
        path.write_text('\n'.join(lines), encoding='utf-8')
        print(f'{path.relative_to(ROOT)}: {view}, {len(takes)} takes, {w}x{h} cells')


if __name__ == '__main__':
    main()
