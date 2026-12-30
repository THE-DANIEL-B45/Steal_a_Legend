"""Builds Fenrir, the colossal wolf. 1 unit = 1 stud, faces -Y, +X is the right side of the front view. 12 studs tall.
Running it again replaces only this creature.
P(x, sx, gy): pixels of the SIDE view of the reference enlarged 3x: sx front to back, gy down (ground at 1316), x from the middle.
F(fx, fy): (x, gy) of a pixel of the FRONT view enlarged 4x. The runes are traced with these pixels."""
import os
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = BL + r"\Fenrir", 'Fenrir', 'FN_', 'Fenrir_Root'
PAL = {
    'fur':   ('31211a', '402b20', '52392a', '664936'),
    'dark':  ('291e19', '382a22', '483629', '5b4637'),
    'light': ('422c20', '583c2b', '6f4e38', '87624a'),
    'tan':   ('5f402d', '78523a', '92694c', 'a87d5d'),
    'ear':   ('24150f', '4f3323', '7d5539', '99704f'),
    'nose':  ('070607', '201f21', '353538', '56575b'),
    'mouth': ('100807', '1d0f0c', '3a1c16', '54291f'),
    'tooth': ('b9ac97', 'd8cdb9', 'efe7d8', 'ffffff'),
    'gold':  ('5b4015', '8a6420', 'b98a2e', 'd9ae4c'),
    'claw':  ('15110f', '241d19', '372d27', '4c4038'),
    'tongue': ('6b272c', '9a3f45', 'bd5a5e', 'd67f80'),
}
MATERIAL = {'fur': 'FN_Chocolate_Fur', 'dark': 'FN_Charcoal_Fur', 'light': 'FN_Light_Fur', 'tan': 'FN_Face_Marks', 'ear': 'FN_Inner_Ear', 'nose': 'FN_Nose',
            'mouth': 'FN_Mouth', 'tooth': 'FN_Teeth', 'gold': 'FN_Antique_Gold', 'claw': 'FN_Claws', 'tongue': 'FN_Tongue'}
SNOW = True                                             # False = the brown wolf of the reference picture
RUNE = ('35525a', '3fa9be', '7fe3f2', 'd6fbff')
if SNOW:                                                # light = snow of the back, fur = in between, dark = blue grey of the belly and legs
    PAL.update({'light': ('a3b6ca', 'bfcedc', 'd6e0ea', 'e9eff5'), 'fur': ('869cb2', 'a0b4c7', 'b9c9d8', 'cfdbe6'), 'dark': ('4a5f75', '5f778e', '778fa6', '92a8bc'),
                'tan': ('5d748c', '738ba3', '8aa1b7', 'a2b6c8'), 'ear': ('27313f', '566880', '8295ab', 'a5b5c6'), 'claw': ('141a22', '222b36', '35414f', '4a5868')})
    MATERIAL.update({'light': 'FN_Snow_Fur', 'fur': 'FN_Mist_Fur', 'dark': 'FN_Slate_Fur'})
    RUNE = ('3d7fae', '0f7fc4', '1fc0ee', '9af0ff')     # stronger, or they would vanish on the white
GLOW = {}
GRAD = {'iris': ('FN_Amber_Eyes', ((0, '2a0d04'), (.2, '6e2403'), (.42, 'd87a08'), (.7, 'ffc01c'), (1, 'ffe95a')), (.15, .9))}
for _k in ('fur', 'dark', 'light'):
    for _s in range(4):                                 # the halo of a rune fades into the shade of the facet below it
        GRAD['rune_%s%d' % (_k, _s)] = ('FN_Ice_Runes', ((0, PAL[_k][_s]), (.25, RUNE[0]), (.5, RUNE[1]), (.66, RUNE[2]), (1, RUNE[3])), (.1, .75))
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
K = 12 / 1271


def P(x, sx, gy):
    return V((x * K, (sx - 700) * K, (1316 - gy) * K))


def F(fx, fy):
    return (fx - 388) * .75, 45 + (fy - 50) * .741


def shade(key, bias=0., var=.35, lo=0, hi=3, seed=0):
    """one variation per face; mirrored faces get the same one"""
    def f(i, c, n):
        r = random.Random(int(abs(c.x) * 9) * 7919 + int(c.y * 9) * 131 + int(c.z * 9) + seed * 977).uniform(-var, var)
        return key, max(lo, min(hi, int(round(1.35 + 1.0 * n.z - .25 * n.y * (n.y < 0) + bias + r))))
    return f


def rough(p, a):
    """moves a point a little, the same on both sides, so the facets are irregular"""
    q = random.Random(int(abs(p.x) * 50) * 613 + int(p.y * 50) * 17 + int(p.z * 50))
    d = V((q.uniform(-a, a) * (abs(p.x) > .1), q.uniform(-a, a), q.uniform(-a, a))) * K
    d.x *= 1 if p.x > 0 else -1
    return p + d


def oval(cx, a, b, w, gy, n, p=.85):
    """level ring from a (front) to b (back)"""
    out = []
    for k in range(n):
        c, s = sq(2 * pi * k / n, p)
        out.append(P(cx + w * s, (a + b) / 2 - (b - a) / 2 * c, gy))
    return out


def band(part, rows, col, closed=True):
    m, n = len(rows), len(rows[0])
    w = n if closed else n - 1
    f = [[r * n + k, r * n + (k + 1) % n, (r + 1) % m * n + (k + 1) % n, (r + 1) % m * n + k] for r in range(m) for k in range(w)]
    if not closed:
        f += [[r * n for r in range(m)], [r * n + n - 1 for r in range(m)]]
    part.solid([p for r in rows for p in r], f, col)


def lock(part, pts, nrm, w, th, col):
    """pointed lock of fur along three points, with a ridge: root, middle, tip. w, th in pixels"""
    a, m, z = pts
    c1 = m * 2 - (a + z) / 2
    at = lambda t: a * (1 - t) ** 2 + c1 * 2 * t * (1 - t) + z * t * t
    v = []
    for t, q, h in ((0, .42, .5), (.34, 1, 1), (.68, .58, .8)):
        c = at(t)
        d = (at(t + .05) - at(t - .05)).normalized()
        n = (V(nrm) - d * d.dot(V(nrm))).normalized()
        s = d.cross(n)
        v += [c + s * w * q * K, c + n * th * h * K, c - s * w * q * K, c - n * th * h * .55 * K]
    v.append(z)
    f = [[i * 4 + k, i * 4 + (k + 1) % 4, i * 4 + 4 + (k + 1) % 4, i * 4 + 4 + k] for i in (0, 1) for k in range(4)] + [[8 + k, 8 + (k + 1) % 4, 12] for k in range(4)] + [[0, 1, 2, 3]]
    part.solid(v, f, col)


def fluff(part, root, tip, w, th, nrm, col, lift=10):
    """lock given by pixels (x, sx, gy)"""
    a, z, n = P(*root), P(*tip), V(nrm).normalized()
    lock(part, (a, (a + z) / 2 + n * lift * K, z), n, w, th, col)


# ================================================================ body
BD = Part('Main_Body', 'Main_Body', P(0, 780, 660), ROOT)
rows = []
for sx, top, bot, w, lo in ((286, 600, 780, 104, .8), (322, 540, 848, 162, .8), (420, 470, 884, 200, .8), (540, 436, 892, 212, .85), (680, 446, 884, 205, .85), (810, 462, 866, 192, .82), (930, 473, 838, 180, .74), (1040, 482, 812, 178, .7), (1116, 506, 800, 168, .7), (1182, 562, 752, 122, .7)):
    ring = []
    for k in range(14):
        c, s = sq(2 * pi * k / 14, .84 if sx < 900 else 1.05)
        z = (top + bot) / 2 - (bot - top) / 2 * c
        ring.append(rough(P(w * s * (1 if c > -.3 else lo), sx, z), 7))
    rows.append(ring)
loft(BD, rows, lambda i, c, n: shade('dark' if n.z < -.5 or (abs(n.x) > .5 and n.z < -.12) else 'fur', .1, .45)(i, c, n))
BELLY = Part('Belly_Fur', 'Fur_Details', P(0, 780, 850), 'Main_Body')
for k in (-1, 1):
    for j, (sx, g, L, x) in enumerate(((622, 822, 104, 150), (690, 822, 100, 148), (760, 812, 112, 142), (826, 802, 92, 134), (890, 786, 84, 124))):
        fluff(BELLY, (k * x, sx - 34, g - 24), (k * (x - 40), sx + 54, g + L * .8), 44, 11, (k, 0, -.45), shade('light', -.35, .4, 0, 2, j), 6)
    for j, sx in enumerate((640, 700, 762, 824)):
        fluff(BELLY, (k * (194 - j * 6), sx - 36, 716 - j * 4), (k * (172 - j * 7), sx + 62, 826 - j * 8), 34, 5, (k, 0, -.1), shade('dark', -.1, .3, 0, 2, j + 9), 4)

# ================================================================ neck and mane: rings between a point of the nape and one of the throat
RINGS = (((372, 176), (300, 420), 128), ((430, 196), (264, 474), 164), ((502, 256), (254, 535), 184), ((566, 322), (258, 602), 196), ((632, 382), (276, 680), 202), ((708, 432), (306, 760), 206), ((800, 468), (352, 850), 204), ((880, 478), (400, 900), 190))


def neck(s, az, out=0.):
    """point of the neck; s = ring (0 = head), az = 0 at the throat, 180 at the nape"""
    i = max(0, min(len(RINGS) - 2, int(math.floor(s))))
    t = s - i
    (na, fa, wa), (nb, fb, wb) = RINGS[i], RINGS[i + 1]
    mix = lambda a, b: a + (b - a) * t
    n, f, w = V((0, mix(na[0], nb[0]), mix(na[1], nb[1]))), V((0, mix(fa[0], fb[0]), mix(fa[1], fb[1]))), mix(wa, wb)
    c, h = (n + f) / 2, (f - n) / 2
    a, b = sq(rad(az), .88)
    q = c + h * a + V((w * b, 0, 0))
    o = (h.normalized() * a + V((b, 0, 0))).normalized()
    q = q + o * out
    return P(*q)


def outward(s, az):
    return (neck(s, az, 10) - neck(s, az)).normalized()


NK = Part('Neck', 'Neck', P(0, 500, 540), 'Main_Body')
loft(NK, [[rough(neck(s, 360 * k / 12), 4) for k in range(12)] for s in (0, 1, 2, 3, 4, 5)], shade('fur', -.4, .3))
MN, MB, CH = Part('Mane', 'Fur_Details', P(0, 480, 420), 'Neck'), Part('Shoulder_Mane', 'Fur_Details', P(0, 640, 520), 'Main_Body'), Part('Chest', 'Chest', P(0, 300, 620), 'Neck')
for r in range(10):
    s, n = -.5 + .6 * r, (6, 7, 8, 8, 9, 9, 10, 10, 10, 9)[r]
    for j in range(-n + (r % 2), n + 1, 2):
        az = 180 * j / n
        if az <= -179.9:
            continue
        q = abs(az)
        if q < 48 or r >= 4 and q < 58 or r >= 5 and q < 78 or r >= 6 and q < 88 or r >= 7 and q < 98:
            continue
        rnd = random.Random(r * 97 + int(q)).uniform
        ln = 1.45 * rnd(.92, 1.15) * (.82 if r == 5 and q < 90 else 1)
        part = MN if r < 6 else MB
        tip = (66 if q > 130 else 52 if q > 70 else 34) * rnd(.85, 1.15)     # the tips stand away from the body
        key = 'dark' if q > 100 and rnd(0, 1) < .25 else 'light' if 45 < q < 130 and rnd(0, 1) < .4 else 'fur'
        o = outward(s + ln * .6, az)
        lock(part, (neck(max(s, -.4), az, -14), neck(s + ln * .5, az, 13), neck(s + ln, az, tip)), o, (52 if r < 2 else 60) * rnd(.95, 1.12), 22, shade(key, .15 if key != 'light' else 0, .5, 0, 3, r * 40 + int(q)))
# the bib: leaves in layers, the upper ones over the lower ones, ending in a point


def front(x, g, out):
    return P(x, float(np.interp(g, (420, 474, 535, 602, 680, 760), (292, 262, 252, 256, 274, 300))) + (x / 190) ** 2 * 120 - out, g)


for g, L, xs, w, key, tip in ((410, 126, (0, 72, 134), 56, 'fur', 30), (452, 136, (37, 106), 58, 'light', 28), (500, 150, (0, 74), 60, 'light', 26), (550, 120, (38, 100), 52, 'fur', 20), (580, 140, (0,), 58, 'dark', 14)):
    for x in sorted({k * x for x in xs for k in (1, -1)}):
        l2 = L * (1 - .0016 * abs(x)) if g < 580 or x == 0 else L * .72
        lock(CH, (front(x, g, -10), front(x * 1.02, g + l2 * .5, 15), front(x * .96, g + l2, tip)), V((x * .008, -1, 0)), w, 18, shade(key, 0, .45, 0, 3, int(g + abs(x))))

for x, a, b, w in ((66, (304, 760), (330, 872), 44), (-66, (304, 760), (330, 872), 44), (0, (318, 836), (344, 900), 42), (112, (330, 752), (366, 862), 38), (-112, (330, 752), (366, 862), 38)):
    fluff(BELLY, (x, a[0], a[1]), (x * .84, b[0], b[1]), w, 7, (x * .005, -1, -.2), shade('fur', -.5, .4, 0, 2, abs(x)), 2)

# ================================================================ head
HD = Part('Head', 'Head', P(0, 350, 330), 'Neck')
SEC = ((410, ((0, 186), (60, 192), (112, 235), (138, 310), (120, 395), (60, 440), (0, 455))),
       (338, ((0, 158), (58, 162), (124, 214), (164, 300), (150, 390), (82, 448), (0, 468))),
       (268, ((0, 165), (54, 168), (120, 214), (152, 296), (140, 384), (84, 450), (0, 474))),
       (222, ((0, 198), (46, 196), (92, 234), (102, 292), (116, 376), (74, 438), (0, 452))),
       (184, ((0, 226), (36, 226), (56, 254), (62, 300), (96, 378), (62, 428), (0, 440))),
       (152, ((0, 284), (30, 283), (48, 312), (72, 352), (80, 396), (50, 422), (0, 432))))


def section(sx, half, a=0.):
    r = [P(x, sx, g) for x, g in half] + [P(-x, sx, g) for x, g in reversed(half[1:-1])]
    return [rough(p, a) for p in r]


def face(i, c, n):
    """dark crown and mask, light cheeks"""
    g, x = 1316 - c.z / K, abs(c.x) / K
    sx = 700 + c.y / K
    if n.z < -.88 and sx < 250 and g > 415:
        return 'mouth', 1
    if g > 330 and sx < 330:
        return shade('light', -.15, .35)(i, c, n)
    if g < 262 and x > 60 and sx > 200:
        return shade('dark', .1, .3)(i, c, n)
    if sx < 205 and x < 45:
        return shade('dark', -.3, .3)(i, c, n)
    return shade('dark', .2, .3)(i, c, n)


loft(HD, [section(sx, h, 3) for sx, h in SEC], face)
skull = BVHTree.FromPolygons([tuple(v) for v in HD.v], HD.f)


def on(x, g, l=0.):
    """point of the face seen from the front, l pixels in front of it"""
    h = skull.ray_cast(P(x, -200, g), V((0, 1, 0)))
    return h[0] + V((0, -l * K, 0))


# cheeks: three layers of locks that open like a collar round the face
for k in (-1, 1):
    N1, N2 = (k * 1, -.55, .1), (k * .9, -.8, .05)
    for a, b, w, key, bi in (((104, 270, 232), (214, 384, 296), 40, 'dark', .1), ((120, 256, 292), (240, 392, 366), 46, 'dark', 0), ((118, 244, 352), (232, 372, 432), 46, 'fur', .1),
                             ((100, 232, 408), (192, 334, 478), 42, 'fur', 0), ((66, 226, 440), (132, 314, 512), 27, 'fur', -.2)):
        fluff(HD, (k * a[0], *a[1:]), (k * b[0], *b[1:]), w, 20, N1, shade(key, bi, .45, 0, 3, w), 12)
    for a, b, w in (((106, 236, 322), (212, 344, 334), 36), ((108, 234, 362), (218, 346, 402), 42), ((98, 230, 406), (184, 326, 464), 38)):
        fluff(HD, (k * a[0], *a[1:]), (k * b[0], *b[1:]), w, 13, N2, shade('light', .05, .5, 0, 3, w), 9)

MZ = Part('Muzzle', 'Head', P(0, 165, 370), 'Head')
muz = ((190, ((0, 268), (30, 270), (58, 336), (80, 394), (74, 422), (0, 440))), (134, ((0, 306), (30, 308), (48, 346), (62, 398), (55, 440), (0, 452))),
       (96, ((0, 334), (30, 336), (43, 366), (51, 408), (42, 450), (0, 458))), (58, ((0, 370), (24, 372), (34, 392), (40, 418), (30, 442), (0, 448))))
loft(MZ, [section(sx, h) for sx, h in muz], lambda i, c, n: ('mouth', 2) if n.z < -.6 else shade('fur', .7, .35)(i, c, n) if 700 + c.y / K > 134 and n.z > .3 else shade('light', .25 if n.z > .3 else .05, .35)(i, c, n))
NS = Part('Nose', 'Head', P(0, 66, 395), 'Muzzle')
hull(NS, [P(k * x, sx, g) for k in (-1, 1) for x, sx, g in ((26, 74, 361), (30, 46, 368), (39, 70, 384), (39, 38, 392), (34, 30, 404), (27, 40, 424), (9, 50, 440), (26, 72, 432), (14, 27, 394))], lambda i, c, n: ('nose', 3 if n.z > .6 else 2 if n.z > .05 else 1), 3)
for k in (-1, 1):
    hull(NS, [P(k * x, sx + (x - 10) * .12, g) for x, g in ((11, 406), (27, 404), (26, 415), (15, 418)) for sx in (28 + (g - 404) * .35, 46)], ('nose', 0), 1)
hull(NS, [P(x, sx, g) for x in (-2.5, 2.5) for sx, g in ((56, 432), (59, 456), (70, 456), (70, 432))], ('mouth', 0), 1)
JW = Part('Jaw', 'Head', P(0, 215, 425), 'Head')
loft(JW, [section(sx, h) for sx, h in ((250, ((0, 420), (68, 424), (74, 446), (46, 484), (0, 496))), (190, ((0, 424), (66, 420), (66, 442), (42, 476), (0, 487))), (130, ((0, 436), (51, 440), (50, 458), (34, 482), (0, 489))),
                                             (96, ((0, 446), (38, 450), (37, 466), (26, 484), (0, 488))), (80, ((0, 452), (28, 456), (27, 466), (20, 474), (0, 476))))], lambda i, c, n: ('mouth', 2) if n.z > .6 else shade('light', -.35, .3)(i, c, n))
TH = Part('Mouth', 'Head', P(0, 150, 440), 'Muzzle')
lip = [(94, 212, 400), (80, 188, 420), (64, 150, 438), (53, 116, 450), (40, 80, 455), (0, 60, 457)]
lip = [P(*p) for p in lip] + [P(-x, sx, g) for x, sx, g in reversed(lip[:-1])]
c0 = P(0, 200, 440)
rows = [[], [], [], []]
for i, p in enumerate(lip):
    o = V((p.x - c0.x, p.y - c0.y, 0)).normalized()
    h = 1.5 if i in (0, len(lip) - 1) else 3.6
    for r, (u, z) in enumerate(((3, h), (3, -h), (-14, -h), (-14, h))):
        rows[r].append(p + o * u * K + V((0, 0, z * K)))
band(TH, rows, ('mouth', 0), False)
for k in (-1, 1):
    spike(TH, P(k * 43, 92, 455), P(k * 41, 89, 472), 4.6 * K, 4 * K, (0, -1, 0), ('tooth', 2))

# teeth and tongue, hidden inside the shut mouth
for k in (-1, 1):
    spike(JW, P(k * 33, 97, 453), P(k * 32, 91, 430), 4.6 * K, 4 * K, (0, -1, 0), ('tooth', 2))
    for x, sx in ((39, 118), (43, 138), (46, 158)):
        spike(TH, P(k * x, sx, 444), P(k * (x - 2), sx, 461), 6.5 * K, 3.5 * K, (0, -1, 0), ('tooth', 1))
        spike(JW, P(k * (x - 4), sx + 9, 450 - (sx - 118) * .2), P(k * (x - 6), sx + 9, 429), 6 * K, 3.5 * K, (0, -1, 0), ('tooth', 1))


def tongue(name, parent, rows):
    q = Part(name, 'Head', P(0, rows[0][0] - 4, rows[0][1]), parent)
    loft(q, [[P(w * x, sx, g + y) for x, y in ((0, -3), (.55, -6), (1, -1), (.7, 5), (0, 6), (-.7, 5), (-1, -1), (-.55, -6))] for sx, g, w in rows],
         lambda i, c, n: ('tongue', 1 if n.z < .3 else 2))
    return q


tongue('Tongue', JW.name, ((196, 418, 24), (165, 420, 28), (136, 424, 28), (122, 427, 27)))
tongue('Tongue_Tip', 'Tongue', ((130, 425, 27), (112, 428, 29), (96, 433, 25), (86, 436, 17), (80, 438, 7)))

# ---------------------------------------------------------------- eyes, brows and marks
for k, side in ((-1, 'Right'), (1, 'Left')):
    c = on(k * 77, 292)
    d = V((k * .62, -1, .12)).normalized()
    a = V((0, 0, 1)).cross(d).normalized()
    b = d.cross(a)
    b = b if b.z > 0 else -b
    a = a if a.x * k > 0 else -a                            # a points away from the nose
    c = c + d * 2 * K
    E = Part('Eye_' + side, 'Eyes', c, 'Head')
    at = lambda x, y, z: c + (a * x + b * y + d * z) * K
    rim = [(-44, -15), (-30, -22), (-4, -27), (20, -20), (42, 6), (28, 22), (2, 27), (-22, 16)]
    loft(E, [[at(x * q, y * q, z) for x, y in rim] for q, z in ((1, -26), (1, 3), (.86, 5))], lambda i, cc, n: ('mouth', 1 if i < 8 else 2))
    n = 16
    vals, v = {}, []
    for q, z in ((1., -4), (1., 8), (.80, 9), (.40, 9.6), (.36, 9.6)):
        for j in range(n):
            t = 2 * pi * j / n
            v.append(at(cos(t) * 21.5 * q, sin(t) * 22.5 * q - 1, z))
            vals[len(v) - 1] = {1.: .36, .80: .80 - .18 * sin(t), .40: .74 - .1 * sin(t), .36: .04}[q]
    E.solid(v, [[i * n + j, i * n + (j + 1) % n, i * n + n + (j + 1) % n, i * n + n + j] for i in range(4) for j in range(n)] + [list(range(n)), [4 * n + j for j in range(n)]], ('iris', vals))
    hull(E, [at(-7.5 + cos(2 * pi * j / 8) * 4.2, 4 + sin(2 * pi * j / 8) * 4.2, z) for j in range(8) for z in (6, 11.5)], ('tooth', 3), 1)
    # eyelid: a thin dome of fur kept inside the socket; the animation brings it forward
    LD = Part('Eyelid_' + side, 'Eyes', c - d * 14 * K, 'Head')
    loft(LD, [[at(cos(2 * pi * j / 14) * 31 * q, sin(2 * pi * j / 14) * 24 * q - 2, z) for j in range(14)] for q, z in ((.94, -18), (1, -14.5), (.94, -13), (.6, -12))], lambda i, cc, n: ('dark', 1))
    arc = [(-27, -6), (-16, -14), (0, -18), (16, -14), (27, -6)]
    band(LD, [[at(x, y + g, z) for x, y in arc] for g, z in ((3.5, -15), (3.5, -9.5), (-3.5, -9.5), (-3.5, -15))], ('nose', 0), False)
    B = Part('Brow_' + side, 'Head', c + b * 26 * K, 'Head')
    # heavy brow over the eye, lower near the nose: calm and stern
    hull(B, [at(*p) for p in ((-54, -6, -4), (-40, 6, 13), (-8, 17, 15), (28, 18, 12), (54, 4, -2), (60, 24, -24), (30, 48, -8), (-8, 54, -4), (-46, 36, -4), (-56, 16, -14), (0, 40, -36))], shade('dark', -.1, .35), 4)
    hull(B, [at(*p) for p in ((-44, 6, 7), (-26, 13, 15), (-10, 28, 15), (-14, 44, 7), (-36, 62, -3), (-50, 44, 0), (-50, 22, 4), (-24, 40, -20))], shade('tan', .1, .25, 1, 3), 3)
    hull(B, [at(*p) for p in ((-26, -23, 6), (20, -18, 10), (54, 2, -4), (64, -16, -20), (42, -44, -6), (6, -50, 0), (20, -34, -34))], shade('dark', -.2, .35), 3)

# ---------------------------------------------------------------- ears
for k, side in ((-1, 'Right'), (1, 'Left')):
    E = Part('Ear_' + side, 'Head', P(k * 124, 345, 215), 'Head')
    Q = lambda x, sx, g: P(k * x, sx, g)
    rim = [Q(82, 286, 186), Q(92, 288, 130), Q(120, 298, 80), Q(148, 308, 45), Q(172, 322, 84), Q(188, 344, 152), Q(180, 364, 244), Q(126, 322, 236)]
    c = sum(rim, V()) / 8
    n = V((k * .55, -1, .05)).normalized()
    inn = [c + (r - c) * .80 + n * 2 * K for r in rim]
    deep = [c + (r - c) * .50 - n * 36 * K for r in rim]
    back = [Q(48, 352, 152), Q(66, 368, 122), Q(110, 346, 76), Q(146, 316, 46), Q(168, 352, 90), Q(178, 398, 158), Q(166, 414, 252), Q(104, 410, 240)]
    loft(E, [deep, inn, rim, back], lambda i, cc, m: ('ear', 0) if i == 24 else ('ear', 2 if i in (4, 5, 3) else 1) if i < 8 else ('dark', 1) if i < 16 else shade('fur' if k * m.x > .2 else 'dark', .1, .4)(i, cc, m))
    for r0, t0, w in (((102, 312, 214), (126, 296, 122), 15), ((124, 326, 228), (148, 310, 152), 16), ((96, 304, 184), (108, 288, 104), 11), ((148, 340, 230), (162, 332, 176), 13)):
        spike(E, Q(*r0), Q(*t0), w * K, 6 * K, n, lambda i, cc, m: ('tan', i % 2))
# crest between the ears
for x, a, b, w in ((0, (268, 160), (430, 140), 50), (48, (280, 166), (424, 164), 44), (-48, (280, 166), (424, 164), 44)):
    lock(HD, (P(x, a[0], a[1] + 24), P(x, (a[0] + b[0]) / 2, min(a[1], b[1]) + 8), P(x * 1.1, *b)), V((x * .01, .1, 1)), w, 14, shade('dark', .1, .3))


# ================================================================ legs
def limb_part(name, group, cx, rows, origin, parent, col, n=12, a=5, p=.82):
    q = Part(name, group, P(*origin), parent)
    loft(q, [[rough(v, a) for v in oval(cx_, f, b, w, g, n, p)] for g, cx_, f, b, w in rows], col)
    return q


def paw(name, s, cx, f, k, hw, parent):
    W = Part(name, 'Paws', P(s * (cx - 12), k - (20 if hw > 70 else 42), 1206), parent)      # the joint is in the middle of the ankle
    loft(W, [oval(s * (cx - e), a, b, w, g, 12, 1.) for g, a, b, w, e in ((1316, f + 70, k - 6, hw - 10, 0), (1288, f + 60, k + 3, hw - 2, 0), (1250, f + 84, k, hw - 8, 2), (1212, f + 108, k - 8, hw - 19, 8), (1190, f + 124, k - 14, hw - 27, 12), (1172, f + 142, k - 34, hw - 44, 12))], shade('fur', .1, .4))
    for j in range(4):
        q = (j - 1.5) / 1.5
        y0, x, w = f + 24 * abs(q) ** 2, s * cx + (j - 1.5) * hw * .505, hw * .27
        sec = ((120, 1314), (12, 1314), (0, 1297), (8, 1272), (36, 1248), (74, 1231), (104, 1220))
        loft(W, [[P(x + w * t, y0 + y + ins * (0 < i < 4), min(1314, g + ins * 1.1 * (1 < i))) for i, (y, g) in enumerate(sec)] for t, ins in ((-1, 26), (-.6, 5), (0, 0), (.6, 5), (1, 26))], shade('fur', .3 + .3 * (j % 2), .3, seed=j))
        spike(W, P(x, y0 + 20, 1280), P(x, y0 - 22, 1306), 9.5 * K, 10 * K, (0, 0, 1), ('claw', 1))
    return W


def bracelet(name, s, parent, cx, f, b, w, g0, g1):
    """antique gold: two raised rims, a dark plate and a pattern of a diamond and triangles"""
    G = Part(name, 'Gold_Leg_Ornaments', P(s * cx, (f + b) / 2, (g0 + g1) / 2), parent)
    N = 16
    r = lambda e, g: oval(s * cx, f - e, b + e, w + e, g, N, .9)
    band(G, [r(3, g0 + 4), r(6, g0 + 8), r(6, g1 - 8), r(3, g1 - 4), r(-9, g1 - 4), r(-9, g0 + 4)], lambda i, c, n: ('gold', 0))
    for g in (g0 + 6, g1 - 6):
        band(G, [r(5, g - 9), r(11, g - 5), r(11, g + 5), r(5, g + 9), r(-9, g + 9), r(-9, g - 9)], lambda i, c, n: ('gold', max(1, min(3, int(round(1.9 + 1.1 * n.z + .3 * (i % 2)))))))
    top, bot, mid = g0 + 15, g1 - 15, (g0 + g1) / 2

    def q(az, g, e):
        k = az / (2 * pi) * N
        i = int(math.floor(k))
        R1 = oval(s * cx, f - e, b + e, w + e, g, N, .9)
        return R1[i % N].lerp(R1[(i + 1) % N], k - i)

    def bar(a, b_, t=4.5):
        """raised line on the plate, from (angle, height) to (angle, height)"""
        m = 3
        for i in range(m):
            z = [(a[0] + (b_[0] - a[0]) * j / m, a[1] + (b_[1] - a[1]) * j / m) for j in (i, i + 1)]
            pts = []
            for az, g in z:
                pts += [q(az, g + h, e) for h in (-t, t) for e in (3, 8.5)]
            hull(G, pts, lambda i, c, n: ('gold', 2), 2)
    for az, big in ((0, 1.), (pi, .8)):
        dg, da = (bot - top) / 2 + 12 * big, .50 * big
        hull(G, [q(az, mid - dg, 7), q(az, mid + dg, 7), q(az - da, mid, 7), q(az + da, mid, 7), q(az, mid - dg, 11), q(az, mid + dg, 11), q(az - da, mid, 11), q(az + da, mid, 11)], lambda i, c, n: ('gold', 2), 2)
        hull(G, [q(az, mid - dg * .5, 12), q(az, mid + dg * .5, 12), q(az - da * .5, mid, 12), q(az + da * .5, mid, 12), q(az, mid, 18)], lambda i, c, n: ('gold', 3 if n.z > .1 else 1), 1)
    for h in (1, -1):
        # the outer side has its own sign: a curl on the front legs, a small diamond on the hind ones
        if h == s:
            if g1 - g0 > 90:
                z = [(2.05, -22), (1.86, -2), (1.62, 14), (1.34, 14), (1.16, 0), (1.24, -14), (1.44, -16), (1.54, -5)]
            else:
                z = [(1.02, -24), (1.36, 0), (1.62, -20), (1.98, -2), (1.60, 18), (1.36, 0)]
            z = [(a, mid + g) for a, g in z]
            for a, b_ in zip(z, z[1:]):
                bar((h * a[0], a[1]), (h * b_[0], b_[1]), 3.6)
            bar((h * .60, bot), (h * .92, top)), bar((h * 2.52, bot), (h * 2.24, top))
            continue
        z = [.62, 1.10, pi / 2, 2.04, 2.52]
        for i in range(4):
            bar((h * z[i], bot if i % 2 == 0 else top), (h * z[i + 1], top if i % 2 == 0 else bot))
    return G


for s, side in ((-1, 'Right'), (1, 'Left')):
    U = limb_part('Front_%s_Upper_Leg' % side, 'Legs', 0, [(432, s * 150, 500, 575, 26), (480, s * 160, 430, 622, 60), (560, s * 164, 394, 636, 70), (660, s * 165, 384, 634, 73), (750, s * 164, 398, 630, 71), (826, s * 160, 444, 632, 66), (884, s * 156, 484, 638, 62), (916, s * 155, 500, 622, 50)],
                  (s * 160, 530, 600), 'Main_Body', shade('fur', 0, .4), 14, 6)
    L = limb_part('Front_%s_Lower_Leg' % side, 'Legs', 0, [(858, s * 155, 494, 618, 50), (900, s * 155, 486, 628, 59), (970, s * 153, 490, 618, 57), (1040, s * 152, 492, 602, 53), (1120, s * 152, 490, 594, 50), (1190, s * 155, 484, 584, 52), (1226, s * 160, 474, 580, 50)],
                  (s * 155, 560, 884), U.name, shade('fur', -.05, .4), 12, 4)
    paw('Front_%s_Paw' % side, s, 168, 364, 552, 73, L.name)
    bracelet('Gold_Band_Front_' + side, s, L.name, 152, 489, 597, 52, 1060, 1156)
    for a, b, w, p in (((158, 606, 818), (160, 662, 902), 34, U), ((186, 596, 838), (196, 648, 926), 26, U), ((150, 600, 880), (150, 640, 962), 28, L), ((154, 570, 1160), (150, 598, 1206), 17, L), ((140, 572, 1140), (134, 590, 1190), 14, L)):
        fluff(p, (s * a[0], *a[1:]), (s * b[0], *b[1:]), w, 12, (s * .5, 1, .2), shade('light', -.4, .4, 0, 2), 8)
    U = limb_part('Hind_%s_Upper_Leg' % side, 'Legs', 0, [(556, s * 118, 1000, 1090, 22), (606, s * 130, 966, 1138, 42), (672, s * 140, 944, 1180, 59), (750, s * 146, 950, 1190, 64), (840, s * 146, 976, 1184, 58), (910, s * 146, 1000, 1186, 51), (960, s * 146, 1050, 1186, 42)],
                  (s * 140, 1080, 590), 'Main_Body', shade('fur', 0, .4), 14, 6)
    L = limb_part('Hind_%s_Lower_Leg' % side, 'Legs', 0, [(880, s * 146, 1010, 1172, 42), (930, s * 146, 1016, 1188, 48), (985, s * 146, 1072, 1212, 46), (1035, s * 146, 1126, 1240, 43), (1070, s * 146, 1142, 1243, 41), (1130, s * 146, 1146, 1236, 40), (1190, s * 149, 1142, 1226, 42), (1226, s * 154, 1130, 1222, 42)],
                  (s * 146, 1090, 920), U.name, shade('fur', -.05, .4), 12, 4)
    paw('Hind_%s_Paw' % side, s, 162, 1044, 1224, 62, L.name)
    bracelet('Gold_Band_Hind_' + side, s, L.name, 146, 1144, 1238, 43, 1112, 1194)
    for a, b, w in (((150, 1150, 690), (152, 1204, 800), 40), ((146, 1150, 780), (146, 1196, 880), 36), ((168, 1130, 760), (178, 1176, 856), 28)):
        fluff(U, (s * a[0], *a[1:]), (s * b[0], *b[1:]), w, 12, (s * .5, 1, .1), shade('fur', .1, .4, 0, 3), 8)

# ================================================================ tail
TC = Curve([P(0, 1140, 545), P(0, 1196, 640), P(0, 1238, 760), P(0, 1306, 862), P(0, 1404, 916), P(0, 1505, 908), P(0, 1592, 846)], (0, 1, 0))
wide = lambda x: float(np.interp(x, (0, .14, .3, .45, .58, .72, .85, 1), (42, 56, 70, 82, 84, 66, 42, 3)))
par = 'Main_Body'
TN = 10
for i, (x0, x1, nm) in enumerate(((0, .30, 'Tail_Base'), (.22, .66, 'Tail_Middle'), (.58, .84, 'Tail_Upper'), (.74, 1, 'Tail_Tip'))):
    T = Part(nm, 'Tail', TC.at(x0 + .02)[0], par)
    par = nm
    rr = []
    for j in range(5):
        x = x0 + (x1 - x0) * j / 4
        c, t, u, sd = TC.at(x)
        r = wide(x) * K * (.86 if j == 0 else .80 if j == 4 and i < 3 else 1)
        rr.append([rough(c + (u * cos(2 * pi * k / TN) + sd * sin(2 * pi * k / TN) * .95) * r, 3) for k in range(TN)])
    loft(T, rr, shade('fur', .1 if i else 0, .35, seed=i))
    # locks along the top, the bottom and, near the tip, all round; the flat sides stay free for the rune
    for x, ln, azs, w in {0: ((.0, .22, (0, 48, -48), 50), (.11, .22, (0, 180), 52), (.13, .18, (40, -40), 40)), 1: ((.22, .22, (0, 36, -36, 180), 50), (.34, .22, (0, 150, -150, 180), 50), (.45, .21, (0, 36, -36, 145, -145, 180), 52)),
                          2: ((.57, .24, (0, 45, -45, 90, -90, 135, -135, 180), 58), (.65, .25, (30, -30, 90, -90, 150, -150), 62)),
                          3: ((.73, .27, (0, 72, -72, 144, -144), 60), (.84, .20, (36, -36, 108, -108, 180), 42))}[i]:
        for az in azs:
            def sk(xx, e):
                c, t, u, sd = TC.at(min(xx, 1))
                o = u * cos(rad(az)) + sd * sin(rad(az))
                return c + o * (wide(min(xx, 1)) + e) * K + t * max(0, xx - 1) * 700 * K, o
            q = random.Random(int(abs(az)) + i * 50 + int(x * 100)).uniform(.92, 1.12)
            tip = 40 if x < .5 else 66 if x < .72 else 44 if x < .8 else 14
            lock(T, (sk(x, -12)[0], sk(x + ln * q * .5, 10)[0], sk(x + ln * q, tip)[0]), sk(x + ln * .5, 0)[1], w, 17, shade('light' if i > 1 and (int(abs(az)) + int(x * 100)) % 3 == 0 else 'dark' if (int(abs(az)) + int(x * 100)) % 4 == 0 else 'fur', .1, .45, 0, 3, i * 9 + int(az)))

# ================================================================ snow wolf: white above, blue grey below, before the runes take the colour of the fur
def snow(name, part):
    for i, (f, c) in enumerate(zip(part.f, part.c)):
        if c[0] not in ('fur', 'dark', 'light'):
            continue
        if name.startswith(('Brow', 'Eyelid')):                # a soft shadow round the eyes
            part.c[i] = ('fur', c[1])
            continue
        t = [part.v[k] for k in f]
        m, n = sum(t, V()) / len(t), (t[1] - t[0]).cross(t[2] - t[0])
        n = n.normalized() if n.length > 1e-9 else V((0, 0, 1))
        r = random.Random(int(abs(m.x) * 9) * 7919 + int(m.y * 9) * 131 + int(m.z * 9)).uniform(-.35, .35)
        h = m.z + .9 * n.z + r
        if name.startswith('Tail'):
            h = 5.9 + 1.3 * n.z + r
        elif name in ('Jaw', 'Muzzle', 'Head') or name.startswith('Ear'):
            h = m.z - 2.4 + .7 * n.z + r - .8 * (c[0] == 'dark')
        part.c[i] = ('light' if h > 6.1 else 'fur' if h > 5. else 'dark', c[1])


if SNOW:
    for _n, _p in PARTS.items():
        snow(_n, _p)

# ================================================================ runes: traced on the reference and cut on the facets
W = 9.8


def rune(name, target, lines, d, mark=(), front=False, halo=.075, facing=.10):
    """lines: pixels of the side view (sx, gy), or of the front view; closed when the last point is the first"""
    R_ = Part(name, 'Rune_Markings', PARTS[target].origin, target)
    conv = (lambda p: (F(*p)[0] * K, (1316 - F(*p)[1]) * K)) if front else (lambda p: ((p[0] - 700) * K, (1316 - p[1]) * K))
    pol = []
    for l in lines:
        w = W
        if isinstance(l[0], (int, float)):
            w, l = l[0], l[1:]
        q = [conv(p) for p in l]
        ends = l[0] != l[-1]
        pts = [(*p, (w * K) * ((1 if i == 0 else .4 if i == len(q) - 1 else 1) if ends else 1)) for i, p in enumerate(q)]
        pol += stroke(pts, halo)
    for m in mark:
        q = [conv(p) for p in m]
        c = [sum(p[i] for p in q) / len(q) for i in (0, 1)]
        pol += [[(*c, 1), (*q[i], .7), (*q[(i + 1) % len(q)], .7)] for i in range(len(q))]
    u = (1, 0, 0) if front else (0, 1, 0)
    for part_, up in (([p for p in pol if max(q[2] for q in p) < .6], .012), ([p for p in pol if max(q[2] for q in p) >= .6], .024)):
      decal(R_, PARTS[target], part_, d, u, lambda c: 'rune_%s%d' % (c[0] if c[0] in ('fur', 'dark', 'light') else 'fur', c[1] if isinstance(c[1], int) else 1), up, facing)
    return R_


D = lambda a, b, c, d: (a, b, c, d, a)
SHOULDER = [D((495, 562), (570, 655), (498, 742), (425, 662)), D((493, 618), (526, 657), (493, 697), (461, 657)), D((509, 736), (537, 776), (512, 810), (481, 778)), ((512, 806), (522, 850)),
            ((527, 602), (556, 545), (570, 512), (566, 458)), ((566, 524), (604, 516)), ((531, 536), (539, 572)), ((540, 616), (560, 598), (584, 556)), ((434, 580), (462, 612)),
            ((544, 688), (579, 742)), ((452, 696), (430, 724), (413, 736)), ((432, 722), (447, 736), (440, 756))]
FLANK = [((660, 632), (740, 612), (800, 580), (840, 548)), ((686, 586), (742, 573), (784, 548), (768, 530)), ((793, 513), (840, 550), (877, 604)), ((700, 624), (696, 672), (657, 742)),
         ((750, 608), (764, 646), (737, 692)), ((806, 576), (822, 604), (811, 643))]
BACK = [((886, 548), (960, 541), (1012, 518), (1066, 492)), ((902, 521), (960, 518), (1010, 500), (1066, 492)), D((1056, 503), (1096, 530), (1046, 570), (1014, 528)), ((974, 540), (997, 568))]
THIGH = [D((1050, 662), (1092, 702), (1060, 742), (1014, 702)), ((994, 664), (1012, 627), (1050, 662), (1072, 682)), ((1097, 642), (1074, 618), (1050, 652), (1030, 680)), ((1060, 740), (1064, 800), (1070, 884)),
         ((1042, 846), (1070, 884), (1090, 848)), ((978, 720), (1012, 770), (1064, 802)), ((1126, 702), (1108, 758), (1064, 802)), ((1002, 758), (981, 792)), ((1027, 782), (1013, 818)), ((1112, 738), (1135, 768)), ((1094, 772), (1121, 806))]
FOREARM = [((567, 926), (552, 896), (504, 948), (500, 1040)), ((526, 962), (560, 934)), ((519, 1046), (530, 986), (562, 956)), ((530, 988), (546, 1012))]
TAIL = [((1284, 698), (1280, 806), (1336, 814), (1332, 768), (1306, 764), (1306, 788)), ((1334, 812), (1356, 868))]
for s, side in ((1, 'Left'), (-1, 'Right')):
    d = (s, 0, 0)
    rune('Rune_Shoulder_' + side, 'Front_%s_Upper_Leg' % side, SHOULDER, d)
    rune('Rune_Forearm_' + side, 'Front_%s_Lower_Leg' % side, FOREARM, d, facing=.25)
    rune('Rune_Flank_' + side, 'Main_Body', FLANK + [tuple((a, b + 22) for a, b in l) for l in BACK], d, [((864, 526), (880, 514), (900, 530)), ((910, 590), (937, 587), (922, 604)), ((940, 517), (972, 513), (956, 525))], facing=.06)
    rune('Rune_Thigh_' + side, 'Hind_%s_Upper_Leg' % side, THIGH, d, [((1041, 702), (1051, 692), (1061, 702), (1051, 712))])
    rune('Rune_Tail_' + side, 'Tail_Middle', TAIL, d)
m = lambda l: [tuple((776 - p[0], p[1]) for p in q) for q in l]
CHEST = [((250, 900), (310, 952), (388, 1045)), D((212, 828), (250, 862), (254, 905), (226, 896)), ((276, 902), (286, 932)), ((328, 908), (302, 960), (308, 1000), (326, 1046))]
rune('Rune_Chest', 'Main_Body', CHEST + m(CHEST) + [D((388, 1045), (422, 1078), (388, 1113), (355, 1078))], (0, -1, 0), [((388, 972), (402, 992), (388, 1012), (374, 992))], front=True)
result = build()
