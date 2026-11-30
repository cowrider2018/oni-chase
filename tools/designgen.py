"""Generate art/designs.txt: 16 back-view running character designs, 32 x 32 cells.

All designs share one body (slim V torso; legs continue the waist outline and
their thickness is set by the gap between them). Each design adds hair,
headwear, clothing shades and accessories on top.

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


def head(c, ch, rx=4.2, ry=4.6):
    c.ellipse(16, 8, rx, ry, ch)


def spikes(c, tips, ch, cx=16, cy=8, base=1.8):
    """Triangles rooted inside the head outline, pointing at each tip."""
    for tx, ty in tips:
        dx, dy = tx - cx, ty - cy
        d = math.hypot(dx, dy)
        ux, uy = dx / d, dy / d
        bx, by = cx + ux * 2.5, cy + uy * 2.5
        c.poly([(bx - uy * base, by + ux * base), (bx + uy * base, by - ux * base), (tx, ty)], ch)


# ---------- the 16 designs ----------
def d01(c):  # spiky hair + scarf + sword
    c.line([(23.4, 22.6), (28.4, 31.5)], 0.6, 'm')
    body(c)
    head(c, 'o')
    spikes(c, [(7.5, 9.5), (8.5, 3.5), (12.5, 0), (17.5, -0.5), (22.5, 1.5), (25, 5.5), (24.5, 10.5)], 'o')
    c.rect(13, 11.2, 19.2, 13.6, 'h')
    c.poly([(18.5, 11.4), (24, 9.5), (29, 11.5), (31.5, 10.5), (29.5, 14), (24, 13.2), (19, 14)], 'h')


def d02(c):  # ponytail
    body(c)
    head(c, 'h')
    c.ellipse(16.4, 6.0, 1.3, 1.1, 'p')
    c.line([(16.4, 6.2), (19.5, 9.5), (21.5, 13.5), (22.5, 17)], (1.9, 0.7), 'h')


def d03(c):  # hood with drape
    body(c)
    c.poly([(10, 13.5), (22, 13.5), (19, 17.5), (16, 19.5), (13, 17.5)], 'h')
    c.ellipse(16, 8.2, 5.0, 5.4, 'h')
    c.rect(12, 9, 20, 13.8, 'h')


def d04(c):  # plumed helmet + pauldrons
    body(c)
    head(c, 'm', 4.6, 4.8)
    c.rect(11.4, 8.6, 20.6, 9.6, 'p')
    c.line([(16, 3.4), (19, 1.2), (23, 1.4), (26, 4.5), (27, 8.5)], (1.6, 0.6), 'p')
    c.ellipse(11.0, 14.0, 2.5, 1.8, 'm')
    c.ellipse(21.0, 14.0, 2.5, 1.8, 'm')


def d05(c):  # backward cap, t-shirt
    body(c, cloth='p', pants='@', belt=None, sleeve='p')
    head(c, 'h')
    c.ellipse(16, 6.2, 4.6, 3.4, 'm')
    c.rect(11.2, 6.2, 20.8, 7.4, 'm')
    c.ellipse(16, 8.6, 5.2, 1.4, '@')
    c.rect(15.2, 6.4, 16.8, 7.6, 'o')


def d06(c):  # bandana with flowing tails
    body(c)
    head(c, 'h')
    c.rect(11.6, 5.2, 20.4, 7.4, 'p')
    c.line([(19.5, 6.4), (23, 5.6), (27, 7), (30, 6)], (1.0, 0.5), 'p')
    c.line([(19.5, 7.0), (23, 8.6), (26.5, 10.6)], (0.9, 0.4), 'p')


def d07(c):  # long hair down the back
    body(c)
    head(c, 'h', 4.6, 4.8)
    c.poly([(11.4, 8), (20.6, 8), (21.5, 14), (21.2, 19), (18, 18.4), (16, 19.4), (13.5, 18.4), (11, 18.8), (11, 13)], 'h')


def d08(c):  # mohawk, shaved head
    body(c)
    head(c, 'o')
    c.rect(14.8, 2, 17.2, 11.4, 'm')
    for x in (14.6, 15.6, 16.6):
        c.poly([(x, 4), (x + 1.6, 4), (x + 0.8, -0.5)], 'm')


def d09(c):  # horns
    body(c)
    head(c, 'h')
    c.line([(12.6, 5.6), (10, 3.4), (8.2, 4.6), (7.0, 2.0)], (1.4, 0.5), 'o')
    c.line([(19.4, 5.6), (22, 3.4), (23.8, 4.6), (25.0, 2.0)], (1.4, 0.5), 'o')


def d10(c):  # wizard hat + robe
    body(c, cloth='m', sleeve='m', belt='h')
    c.poly([(12.4, 21), (19.6, 21), (20.2, 26.5), (11.8, 26.5)], 'm')
    head(c, 'h')
    c.ellipse(16, 6.6, 7.4, 1.6, 'h')
    c.poly([(11.6, 6.4), (20.4, 6.4), (19, 2), (21.5, -0.5), (16.8, 1), (13.6, 2.5)], 'h')


def d11(c):  # hair bun + sword across the back
    body(c)
    head(c, 'h')
    c.ellipse(16, 3.2, 2.2, 2.0, 'h')
    c.line([(23.5, 9.5), (9.0, 25.0)], 0.75, 'o')
    c.line([(24.8, 8.0), (22.4, 10.8)], 0.9, 'm')
    c.line([(21.4, 9.4), (24.8, 12.0)], 0.6, 'm')


def d12(c):  # twin tails
    body(c)
    head(c, 'h')
    c.line([(12.2, 6.5), (9.2, 10), (8.0, 15), (8.6, 19)], (1.8, 0.7), 'h')
    c.line([(19.8, 6.5), (22.8, 10), (24.0, 15), (23.4, 19)], (1.8, 0.7), 'h')
    c.ellipse(12.4, 6.4, 1.0, 1.0, 'p')
    c.ellipse(19.6, 6.4, 1.0, 1.0, 'p')


def d13(c):  # light hair + long cape
    body(c)
    c.poly([(10.4, 13), (21.6, 13), (23, 18), (26, 23.5), (29.5, 26.5), (24.5, 25.6), (20.5, 27),
            (16, 25.8), (12, 27), (9.8, 25), (11, 18)], 'h')
    head(c, 'o')
    c.poly([(11.8, 6), (20.2, 6), (21, 10), (19, 9), (17, 11), (15, 9), (13, 10.6), (11.4, 9)], 'o')


def d14(c):  # samurai topknot + katana at the hip
    c.line([(5.5, 24.5), (13.0, 19.6)], 0.6, 'o')
    body(c, belt='p')
    c.line([(12.4, 20.6), (14.6, 19.2)], 0.8, 'm')
    head(c, 'h')
    c.ellipse(16, 2.8, 1.2, 1.6, 'h')
    c.rect(15, 4.2, 17, 4.8, 'p')


def d15(c):  # backpack adventurer
    body(c)
    head(c, 'h')
    c.rect(12.2, 13.6, 19.8, 21.4, 'm')
    c.rect(12.2, 13.6, 19.8, 15.6, 'p')
    c.rect(15.0, 15.2, 17.0, 16.6, 'o')
    c.rect(12.4, 22.0, 19.6, 22.6, 'm')


def d16(c):  # robot
    body(c, cloth='@', boots='m', belt='p', skin='m', sleeve='@')
    c.rect(12, 4, 20, 11.6, 'm')
    c.rect(13, 6.6, 19, 8.2, 'p')
    c.line([(16, 4), (16, 0.8)], 0.5, 'm')
    c.ellipse(16, 0.8, 1.0, 1.0, 'o')
    c.rect(13.6, 14.6, 18.4, 18.4, 'p')
    c.rect(14.6, 15.6, 17.4, 17.4, 'h')


def d17(c):  # HERO: design 05 body, rounded shoulders, big spiky manga hair
    body(c, cloth='p', pants='@', belt=None, sleeve='p')
    # hair silhouette: one zig-zag outline, big spikes up and out, short points at the nape
    c.poly([(10.6, 12.6), (6.5, 11.8), (9.6, 9.6), (3.8, 6.8), (9.4, 5.8), (5.6, 1.2),
            (11.6, 3.4), (12.2, -1.0), (14.6, 2.4), (17.0, -1.8), (18.4, 2.4), (22.6, -0.6),
            (21.8, 3.6), (27.2, 2.0), (22.8, 6.2), (28.4, 8.0), (22.8, 9.2), (26.0, 12.4),
            (21.4, 11.6), (21.0, 12.8), (19.4, 12.2), (18.0, 13.2), (16.6, 12.2), (15.2, 13.2),
            (13.8, 12.2), (12.4, 13.0)], 'o')
    # grooves between the main locks
    c.line([(14.4, 7.4), (11.8, 2.6)], 0.4, 'p')
    c.line([(17.8, 6.8), (20.6, 1.8)], 0.4, 'p')
    c.line([(12.6, 8.8), (7.8, 6.4)], 0.4, 'p')
    c.line([(19.6, 8.6), (24.6, 7.4)], 0.4, 'p')
    c.g[13][10] = ' '                                   # shave one corner off each shoulder
    c.g[13][21] = ' '


DESIGNS = [
    ('01-SPIKY-SCARF', d01), ('02-PONYTAIL', d02), ('03-HOOD', d03), ('04-PLUMED-HELM', d04),
    ('05-BACKWARD-CAP', d05), ('06-BANDANA', d06), ('07-LONG-HAIR', d07), ('08-MOHAWK', d08),
    ('09-HORNS', d09), ('10-WIZARD-HAT', d10), ('11-BUN-BACKSWORD', d11), ('12-TWIN-TAILS', d12),
    ('13-LONG-CAPE', d13), ('14-SAMURAI', d14), ('15-BACKPACK', d15), ('16-ROBOT', d16),
    ('17-HERO', d17),
]


def main():
    out = ['; GENERATED by tools/designgen.py - edit the generator, not this file.',
           '; Back-view running designs, 32 x 32 cells.',
           '; Body chars: @ ink   h dark (#)   m mid-dark (*)   p mid (+)   o light (:)   l faint (.)', '']
    for name, draw in DESIGNS:
        c = Canvas()
        draw(c)
        out += [f'=FRAME {name} {N} {N}'] + c.text() + ['=END', '']
    path = ROOT / 'art' / 'designs.txt'
    path.write_text('\n'.join(out), encoding='utf-8')
    print(f'{path.relative_to(ROOT)}: {len(DESIGNS)} designs')


if __name__ == '__main__':
    main()
