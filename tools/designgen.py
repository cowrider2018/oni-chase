"""Generate art/designs.txt: 8 hair variants of the HERO, back view, running, 32 x 32 cells.

The body is slim (V torso; legs continue the waist outline and their thickness
is set by the gap between them). Variants differ only in the five hair locks.

Body chars: @ ink   h dark (#)   m mid-dark (*)   p mid (+)   o light (:)   l faint (.)
Usage: python tools/designgen.py
"""
import math
import pathlib

ROOT = pathlib.Path(__file__).resolve().parent.parent
N = 32


class Canvas:
    def __init__(self):
        self.g = [[' '] * N for _ in range(N)]

    def _fill(self, inside, ch):
        for y in range(N):
            for x in range(N):
                if inside(x + 0.5, y + 0.5):
                    self.g[y][x] = ch

    def poly(self, pts, ch):
        def inside(px, py):
            hit = False
            for (x1, y1), (x2, y2) in zip(pts, pts[1:] + pts[:1]):
                if (y1 > py) != (y2 > py) and px < x1 + (py - y1) * (x2 - x1) / (y2 - y1):
                    hit = not hit
            return hit
        self._fill(inside, ch)

    def ellipse(self, cx, cy, rx, ry, ch):
        self._fill(lambda x, y: ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1, ch)

    def rect(self, x0, y0, x1, y1, ch):
        self._fill(lambda x, y: x0 <= x <= x1 and y0 <= y <= y1, ch)

    def line(self, pts, r, ch):
        """Thick polyline (capsules). r may be a number or a (start, end) taper."""
        r0, r1 = (r, r) if isinstance(r, (int, float)) else r
        segs = list(zip(pts, pts[1:]))
        for k, ((x1, y1), (x2, y2)) in enumerate(segs):
            ra = r0 + (r1 - r0) * k / len(segs)
            rb = r0 + (r1 - r0) * (k + 1) / len(segs)

            def inside(px, py, x1=x1, y1=y1, x2=x2, y2=y2, ra=ra, rb=rb):
                dx, dy = x2 - x1, y2 - y1
                t = max(0, min(1, ((px - x1) * dx + (py - y1) * dy) / (dx * dx + dy * dy or 1)))
                return math.hypot(px - x1 - t * dx, py - y1 - t * dy) <= ra + (rb - ra) * t
            self._fill(inside, ch)

    def text(self):
        return [''.join(r).rstrip() for r in self.g]


# ---------- shared running body (frame A: left leg planted, right leg kicked back) ----------
def body(c, cloth='@', pants=None, boots='h', belt='h', skin='o', sleeve=None):
    pants = pants or cloth
    sleeve = sleeve or cloth
    # legs: outer edges continue the waist (x 12..20); 1-cell gap between them
    c.poly([(12.4, 21), (15.5, 21), (15.2, 29.5), (12.0, 29.5)], pants)        # planted left leg
    c.rect(11.6, 28.6, 15.6, 31.5, boots)                                       # left boot
    c.poly([(16.5, 21), (19.6, 21), (19.4, 24.6), (16.8, 24.6)], pants)        # lifted right thigh
    c.ellipse(18.4, 26.0, 2.0, 1.7, boots)                                      # sole kicked back
    # forward (left) arm: elbow out, hand tucked forward
    c.line([(11.2, 14.4), (9.4, 18.0), (11.2, 19.8)], 1.0, sleeve)
    # torso: V shape, shoulders 10.5..21.5, waist 12.4..19.6
    c.poly([(10.5, 13), (21.5, 13), (19.6, 21.4), (12.4, 21.4)], cloth)
    c.ellipse(11.4, 14.0, 1.5, 1.4, cloth)
    c.ellipse(20.6, 14.0, 1.5, 1.4, cloth)
    if belt:
        c.rect(12.6, 19.6, 19.4, 21.2, belt)
    # back (right) arm swinging behind, hand by the hip
    c.line([(20.8, 14.4), (22.8, 18.4), (23.2, 21.6)], (1.1, 0.9), sleeve)
    c.ellipse(23.2, 22.4, 1.1, 1.1, skin)
    c.rect(14.6, 11.0, 17.4, 13.4, skin)                                        # neck


def hero(c, locks):
    """HERO: design 05 body, shaved shoulder corners, compact head with five hair locks.

    Each lock is (angle in degrees from straight up, positive to the right; length beyond
    the head outline; half-width at the root).
    """
    cx, cy, r = 16, 8.2, 4.2
    body(c, cloth='p', pants='@', belt=None, sleeve='p')
    c.ellipse(cx, cy, r, r, 'o')
    for k, (ang, length, half) in enumerate(locks):
        ux, uy = math.sin(math.radians(ang)), -math.cos(math.radians(ang))
        bx, by = cx + ux * (r - 1.2), cy + uy * (r - 1.2)
        tx, ty = cx + ux * (r + length), cy + uy * (r + length)
        c.poly([(bx - uy * half, by + ux * half), (bx + uy * half, by - ux * half), (tx, ty)], 'o')
        if k in (1, 3):                                 # a groove on the 2nd and 4th lock
            c.line([(bx + ux * 0.6, by + uy * 0.6), (bx + (tx - bx) * 0.7, by + (ty - by) * 0.7)], 0.4, 'p')
    c.g[13][10] = ' '                                   # shave one corner off each shoulder
    c.g[13][21] = ' '


def mirror(locks):
    return [(-a, l, w) for a, l, w in reversed(locks)]


SWEPT_RIGHT = [(-20, 3.5, 2.0), (10, 5.0, 2.2), (40, 6.0, 2.2), (70, 6.0, 2.0), (100, 4.5, 1.8)]
VARIANTS = [
    ('1-FAN',         [(-70, 4.0, 2.0), (-35, 5.0, 2.0), (0, 5.5, 2.0), (35, 5.0, 2.0), (70, 4.0, 2.0)]),
    ('2-SWEPT-RIGHT', SWEPT_RIGHT),
    ('3-FLAME',       [(-50, 3.5, 1.8), (-20, 5.0, 2.0), (0, 7.0, 2.2), (20, 5.0, 2.0), (50, 3.5, 1.8)]),
    ('4-SIDE-WINGS',  [(-95, 5.0, 2.0), (-40, 4.0, 2.0), (0, 4.5, 2.0), (40, 4.0, 2.0), (95, 5.0, 2.0)]),
    ('5-DROOP',       [(-130, 4.0, 2.2), (-75, 4.5, 2.2), (0, 3.5, 2.2), (75, 4.5, 2.2), (130, 4.0, 2.2)]),
    ('6-SWEPT-LEFT',  mirror(SWEPT_RIGHT)),
    ('7-WIDE-CROWN',  [(-80, 3.0, 2.4), (-40, 3.5, 2.4), (0, 3.5, 2.4), (40, 3.5, 2.4), (80, 3.0, 2.4)]),
    ('8-TALL-CENTER', [(-60, 3.0, 1.6), (-28, 4.0, 1.8), (0, 8.0, 2.4), (28, 4.0, 1.8), (60, 3.0, 1.6)]),
]


def main():
    out = ['; GENERATED by tools/designgen.py - edit the generator, not this file.',
           '; Back-view running designs, 32 x 32 cells.',
           '; Body chars: @ ink   h dark (#)   m mid-dark (*)   p mid (+)   o light (:)   l faint (.)', '']
    for name, locks in VARIANTS:
        c = Canvas()
        hero(c, locks)
        out += [f'=FRAME {name} {N} {N}'] + c.text() + ['=END', '']
    path = ROOT / 'art' / 'designs.txt'
    path.write_text('\n'.join(out), encoding='utf-8')
    print(f'{path.relative_to(ROOT)}: {len(VARIANTS)} designs')


if __name__ == '__main__':
    main()
