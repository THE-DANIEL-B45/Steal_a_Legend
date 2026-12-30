"""Builds the Anubis pet: a chibi jackal with huge ears, golden Egyptian jewels, a white skirt and its own magic cloud. 1 unit = 1 stud, faces -Y.
P(dx, sx, gy): pixels of the reference: dx from the middle of the FRONT view, sx across the SIDE view (front to back), gy down.
At rest it stands, as in the reference; the cloud is hidden and only the animations bring it."""
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = BL + r"\_Region6\Anubis", 'Anubis_Pet', 'AN_', 'Anubis_Root'
PAL = {
    'navy':  ('1a1c3a', '282b52', '363a68', '4a4f84'),
    'sand':  ('a8743c', 'cc9450', 'e4b36c', 'f4d090'),
    'gold':  ('94661a', 'c8942c', 'ecc04e', 'ffe896'),
    'ivory': ('b8b2a8', 'dcd8ce', 'f2efe8', 'ffffff'),
    'blue':  ('0c3f8c', '1470c8', '2ea6f0', '8adcff'),
    'dark':  ('0a0a12', '17151c', '2c2624', '46403c'),
    'cloud': ('a8c8ec', 'cbe0f8', 'e8f3ff', 'ffffff'),
}
MATERIAL = {'navy': 'AN_Midnight_Fur', 'sand': 'AN_Ear_Sand', 'gold': 'AN_Antique_Gold', 'ivory': 'AN_Ivory_Cloth', 'blue': 'AN_Blue_Iris', 'dark': 'AN_Nose', 'cloud': 'AN_Cloud'}
GLOW = {}
GRAD = {'eye':   ('AN_Yellow_Eyes', [(0, 'f0a820'), (.5, 'ffd848'), (1, 'fff2a0')], (-.8, .9)),
        'magic': ('AN_Magic', [(0, 'f0a018'), (.5, 'ffd04a'), (1, 'fffbd8')], (-.9, .6))}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
exec(open(BL + r"\_Kit\shapes_kit.py", encoding="utf-8").read())
K = .0095


def P(dx, sx, gy):
    return V((dx * K, (sx - 848) * K, (635 - gy) * K))


def px(*rows):
    return [(x, h * K, w * K) for x, h, w in rows]


NAVY, SAND, GOLD, IVORY = tone('navy', 0, 3, 1.4, 1., .35), tone('sand', 0, 3, 1.7, .6, .3), tone('gold', 0, 3, 1.7, 1., .2), tone('ivory', 0, 3, 1.9, .8, .2)
CLOUD = tone('cloud', 0, 3, 1.25, 1.15, .2)
SIDES = ((-1, 'R'), (1, 'L'))
F = V((0, -1, 0))
Z = random.Random(5)
EMPTIES.append(('Anim_Corpo', P(0, 848, 545), ROOT))
EMPTIES.append(('Cloud_Control', V((0, 0, .8)), ROOT))


def oval(gy, w, a, b, n=16, p=.92):
    """horizontal section: half width w, from sx a (front) to sx b (back)"""
    out = []
    for k in range(n):
        c, s = sq(2 * pi * k / n, p)
        out.append(P(s * w, (a + b) / 2 - c * (b - a) / 2, gy))
    return out


# ================================================================ torso
HP = Part('Hips', 'Body', P(0, 848, 540), 'Anim_Corpo')
loft(HP, [oval(*r) for r in ((566, 40, 812, 890), (556, 58, 795, 902), (535, 66, 786, 904), (512, 66, 785, 902), (494, 62, 786, 900))], NAVY)
CH = Part('Chest', 'Body', P(0, 846, 500), 'Hips')
loft(CH, [oval(*r) for r in ((514, 61, 789, 898), (498, 64, 787, 898), (475, 62, 789, 897), (452, 56, 796, 893), (430, 47, 806, 886), (412, 34, 818, 876), (396, 26, 824, 868))], NAVY)

# ================================================================ legs
for s, side in SIDES:
    L = Part('HindLeg_' + side, 'Legs', P(s * 42, 850, 562), 'Hips')
    seg(L, P(s * 41, 851, 552), P(s * 46, 853, 618), px((0, 28, 26), (.35, 29, 27), (.75, 24, 23), (1, 23, 22)), NAVY, n=11)
    T = Part('HindFoot_' + side, 'Legs', P(s * 46, 853, 610), L.name)
    hull(T, [P(s * 47 + a, b, g) for a, b, g in ((-20, 876, 635), (20, 876, 635), (-24, 855, 635), (24, 855, 635), (-25, 822, 635), (25, 822, 635), (-20, 874, 608), (20, 874, 608), (-22, 848, 604), (22, 848, 604), (-22, 822, 616), (22, 822, 616))], NAVY, 3)
    for k in range(3):
        x = s * 47 + (k - 1) * 16.5
        hull(T, [P(x + a, b, g) for a, b, g in ((-8, 826, 635), (8, 826, 635), (-7, 810 - 2 * (k == 1), 634), (7, 810 - 2 * (k == 1), 634), (-8, 826, 614), (8, 826, 614), (-6.5, 809 - 2 * (k == 1), 620), (6.5, 809 - 2 * (k == 1), 620))], NAVY, 2)

# ================================================================ arms, with digits that can snap
for s, side in SIDES:
    a, b, c = P(s * 52, 850, 434), P(s * 82, 850, 474), P(s * 73, 792, 492)
    U = Part('UpperArm_' + side, 'Arms', a, 'Chest')
    d = (b - a).normalized()
    seg(U, a - d * .16, b + d * .06, px((0, 14, 14), (.22, 24, 22), (.6, 24, 23), (1, 20, 20)), NAVY, n=10)
    L = Part('ForeArm_' + side, 'Arms', b, U.name)
    d = (c - b).normalized()
    seg(L, b - d * .16, c + d * .04, px((0, 12, 12), (.2, 21, 21), (1, 17, 17)), NAVY, n=10)
    W = Part('Bracelet_' + side, 'Bracelets', b.lerp(c, .62), L.name)
    cuff(W, b.lerp(c, .34), b.lerp(c, .92), (24 * K, 24 * K), GOLD, ('gold', 0), 14, 1, marks=8)
    H = Part('ForePaw_' + side, 'Arms', c, L.name)
    d, q = V((0, -.52, -.85)).normalized(), V((0, -.85, .52))        # along the paw, and its back
    e = V((s, 0, 0))                                                # outwards
    at = lambda x, y, z: c + e * x * K + d * y * K + q * z * K
    hull(H, [at(x, y, z) for x, y, z in ((-13, -6, -11), (13, -6, -11), (-13, -6, 11), (13, -6, 11), (-19, 10, -14), (19, 10, -14), (-18, 10, 14), (18, 10, 14), (-17, 22, -13), (19, 22, -13), (-16, 22, 12), (17, 22, 12))], NAVY, 3)
    dig = lambda part, x, y0, y1, w, z=0, k=0: hull(part, [at(x + i * w * f + k * g, y, z + j * w * 1.25 * f) for y, f, g in ((y0, 1, 0), ((y0 + y1) / 2, 1.08, .5), (y1, .72, 1)) for i in (-1, 1) for j in (-1, 1)], NAVY, 2)
    dig(H, 12, 18, 37, 7.2)
    dig(H, -13, 18, 36, 6.6)
    G = Part('Digit_' + side, 'Arms', at(0, 19, 0), H.name)
    dig(G, 0, 17, 40, 7.4)
    TH = Part('Thumb_' + side, 'Arms', at(-15, 6, -6), H.name)
    dig(TH, -17, 2, 24, 6.2, -7, -5)

# ================================================================ head
HD = Part('Head', 'Head', P(0, 846, 404), 'Chest')
loft(HD, [oval(*r, 16, .95) for r in ((411, 44, 796, 882), (398, 72, 772, 903), (376, 92, 757, 917), (348, 100, 752, 923), (320, 100, 752, 924), (292, 93, 759, 918), (268, 76, 774, 904), (250, 48, 798, 880), (243, 20, 822, 858))], NAVY)
for s, _ in SIDES:
    for x, y, g, u, v, w, L_ in ((92, 822, 352, 1, .22, 10, 24), (92, 826, 368, .95, .6, 11, 25), (84, 824, 384, .8, .95, 11, 24), (90, 846, 376, .9, .85, 11, 22), (70, 812, 398, .5, 1, 10, 15)):
        a = P(s * x, y, g)
        dd = V((s * u, .18, -v)).normalized()
        feather(HD, a - dd * .10, a + dd * L_ * K, w * K, 7 * K, (s * .5, -.8, 0), NAVY, shape=((0, .8), (.35, 1), (.7, .62), (.9, .25)))
MZ = [(-36, 760, 352), (36, 760, 352), (-37, 756, 386), (37, 756, 386), (-25, 733, 366), (25, 733, 366), (-23, 732, 388), (23, 732, 388), (-9, 724, 370), (9, 724, 370), (-8, 726, 389), (8, 726, 389), (-15, 752, 399), (15, 752, 399), (-12, 748, 344), (12, 748, 344)]
hull(HD, [P(*p) for p in MZ], NAVY, 3)
hull(HD, [P(*p) for p in ((-13, 723, 358), (13, 723, 358), (-15, 720, 365), (15, 720, 365), (-6, 720, 375), (6, 720, 375), (0, 716, 366), (-11, 736, 354), (11, 736, 354), (-8, 734, 376), (8, 734, 376))], tone('dark', 1, 3, 1.6, 1.), 2)
face = lambda x, g, out=.02: (lambda q: q[0] - V((0, 1, 0)) * out if q[0] else P(x, 760, g))(ray(HD, P(x, 640, g), (0, 1, 0)))
for s in (-1, 1):
    tube(HD, Curve([face(s * .5, 377, .004), face(s * 2, 388, .004), face(s * 11, 394, .004), face(s * 24, 390, .004), face(s * 29, 384, .004)], F, 7), [(0, .012, .016), (.6, .014, .022), (1, .008, .010)], ('dark', 0), 4)
GN = Part('Nose_Ornament', 'Face', P(0, 738, 348), 'Head')
sheet(GN, [[face(x, g, .012) for x in (-25, -15, -6, 0, 6, 15, 25)] for g in (353, 348.5, 344)], .035, lambda i, k, sd: ('gold', 1 if sd == 2 else 2))
for x in (-16, -8, 0, 8, 16):
    dot(GN, HD, P(x, 640, 348.5), F, 2.2 * K, 2.6 * K, ('gold', 0), (0, 0, 1), 4, .034, .02)

# eyes with the golden Egyptian line
EY, EL = Part('Eyes', 'Eyes', HD.origin, 'Head'), Part('Eyeliner', 'Face', HD.origin, 'Head')
# the lids are bands that unroll one after the other, from the top of the eye to the bottom, always inside its outline
BANDS = [1 - 1.97 * j / 7 for j in range(8)]
LIDS = [Part('Eyelid_%d' % (j + 1), 'Eyes', P(0, 846, 332) + V((0, 0, BANDS[j] * 27 * K)), 'Head') for j in range(7)]
LASH = {}
PU = {side: Part('Pupil_' + side, 'Eyes', face(s * 48, 332), 'Head') for s, side in SIDES}
for s, side in SIDES:
    d = V((s * .36, -.93, .02)).normalized()
    c, _n = ray(HD, P(s * 53, 762, 332) + d * 1.2, -d)
    q = K
    egg = lambda rx, ry, n=12: [(cos(2 * pi * k / n) * rx, sin(2 * pi * k / n) * ry) for k in range(n)]
    # the outline goes from the nose (left of the list) to the outer corner, higher
    o = [(-1, -.05), (-.88, .48), (-.5, .86), (0, 1), (.5, .88), (.9, .58), (1.16, .30), (1.0, -.12), (.78, -.55), (.4, -.88), (0, -.98), (-.45, -.86), (-.84, -.5)]
    ax = V((0, 0, 1)).cross(d).normalized()
    OUTL = lambda rx, ry, u=0, v=0: (lambda e: e if (ax.x * s > 0) else e[::-1])([((x * rx + u) * (1 if ax.x * s > 0 else -1), y * ry + v) for x, y in o])
    flatdisc(EL, c, d, OUTL(29 * q, 29.5 * q), .03, .28, ('gold', 1))
    flatdisc(EY, c, d, OUTL(25.5 * q, 26 * q), .05, .05, ('eye', Same(.95)))
    pc = c + d * .05 + V((-s * 4.5 * q, 0, 0))
    m = PU[side]
    m.origin = pc.copy()
    flatdisc(m, pc, d, egg(19.5 * q, 22.5 * q), .015, .03, ('blue', 0))
    flatdisc(m, pc, d, egg(17.5 * q, 20.5 * q), .03, .02, ('blue', 1))
    flatdisc(m, pc + V((0, 0, -5 * q)), d, egg(13.5 * q, 13.5 * q), .042, .02, ('blue', 2))
    flatdisc(m, pc + V((0, 0, 1.5 * q)), d, egg(11 * q, 13 * q), .055, .02, ('dark', 0))
    flatdisc(m, pc + V((-5 * q, 0, 9 * q)), d, egg(5 * q, 5.6 * q, 8), .068, .02, ('ivory', 3))
    flatdisc(m, pc + V((6 * q, 0, -9 * q)), d, egg(2.6 * q, 2.6 * q, 6), .068, .02, ('ivory', 3))
    up = d.cross(ax)

    def span(y):
        """inner and outer edge of the eye at a height"""
        xs = [a[0] + (b[0] - a[0]) * (y - a[1]) / (b[1] - a[1]) for a, b in zip(o, o[1:] + o[:1]) if (a[1] - y) * (b[1] - y) <= 0 and a[1] != b[1]]
        return (min(xs), max(xs)) if xs else (0, 0)

    def lid(y, f):
        """point of the closed lid: a soft dome over the iris"""
        a, b = span(max(-.975, min(.995, y)))
        x = (a + b) / 2 + (b - a) / 2 * f
        far = min(1, max(abs(f), abs(y)))
        return c + ax * s * x * 26.9 * q + up * y * 27.3 * q + d * (.046 + .12 * (1 - far ** 4))
    for j, L_ in enumerate(LIDS):
        L_.origin.z = c.z + BANDS[j] * 27 * q
        sheet(L_, [[lid(BANDS[j] + (BANDS[j + 1] - BANDS[j]) * r / 2, f) for f in (-1, -.8, -.5, 0, .5, .8, 1)] for r in range(3)], .03, lambda i, k, sd: ('navy', 2))
    LA = Part('Lash_' + side, 'Eyes', c.copy(), 'Head')    # dark edge of the lid; it follows the lid down
    tube(LA, Curve([c + ax * s * x * q * 26.6 + d * (.012 - .115 * abs(x) ** 4) for x in (-.98, -.86, -.6, 0, .6, .86, .98)], (0, 0, 1), 10), [(0, .010, .02), (.2, .020, .03), (.8, .020, .03), (1, .010, .02)], ('navy', 0), 5)
    LASH[side] = [[y] + [v for v in (lid(y, 0) - c)] + [(span(y)[1] - span(y)[0]) / 2] for y in [.97 - 1.93 * k / 24 for k in range(25)]]
    ln = lambda pts, w: tube(EL, Curve([face(s * x, g, .02) for x, g in pts], F, 5), [(0, .025, w * K), (.6, .025, w * K * .85), (1, .012, w * K * .25)], ('gold', 2), 4)
    ln([(74, 318), (82, 315), (89, 314)], 4)                # tail of the eye
    ln([(30, 350), (24, 357), (17, 358)], 3.2)              # to the nose
    ln([(74, 346), (82, 352), (88, 350), (89, 344), (84, 343)], 3.0)      # curl
    BR = Part('Eyebrow_' + side, 'Face', face(s * 35, 293), 'Head')
    d2 = V((s * .25, -.9, .35)).normalized()
    flatdisc(BR, face(s * 35, 293, 0), d2, [(x * cos(-s * .35) - y * sin(-s * .35), x * sin(-s * .35) + y * cos(-s * .35)) for x, y in egg(12 * q, 6.8 * q, 10)], .05, .08, ('sand', 2), dome=.02)

# ================================================================ ears
for s, side in SIDES:
    E = Part('Ear_' + side, 'Ears', P(s * 66, 850, 282), 'Head')
    n = V((s * .48, -.87, .05)).normalized()
    #       gy, inner dx, outer dx, sx of the rim, hollow
    R_ = ((300, 40, 100, 838, 12), (272, 33, 113, 838, 24), (240, 40, 118, 842, 27), (208, 50, 115, 846, 24), (178, 61, 105, 850, 18), (152, 71, 92, 853, 9), (136, 78, 83, 855, 1))
    fs = (0, .10, .16, .36, .64, .84, .90, 1)
    hol = (0, .02, .12, .85, .85, .12, .02, 0)
    dp = lambda f, g: 40 * (f - .25) * min(1, (g - 130) / 110)          # the outer edge is further back
    G = [[P(s * (a + (b - a) * f), y + dp(f, g), g) - n * h * w * K * .75 for f, w in zip(fs, hol)] for g, a, b, y, h in R_]
    back = [[P(s * (a + (b - a) * f), y + dp(f, g), g) - n * (h * w * .75 + (6 + 14 * sin(pi * f)) * min(1, (b - a) / 40)) * K for f, w in zip(fs, hol)] for g, a, b, y, h in R_]
    m = len(fs)
    v = [p for r in G for p in r] + [p for r in back for p in r]
    N = len(R_) * m
    fc = []
    for i in range(len(R_) - 1):
        for k in range(m - 1):
            a = [i * m + k, i * m + k + 1, (i + 1) * m + k + 1, (i + 1) * m + k]
            fc += [a, [x + N for x in a]]
        for k in (0, m - 1):
            fc.append([i * m + k, (i + 1) * m + k, (i + 1) * m + k + N, i * m + k + N])
    fc += [[k, k + 1, k + 1 + N, k + N] for k in range(m - 1)] + [[(len(R_) - 1) * m + k, (len(R_) - 1) * m + k + 1, (len(R_) - 1) * m + k + 1 + N, (len(R_) - 1) * m + k + N] for k in range(m - 1)]
    nf = (m - 1) * 2 + 2

    def paint(i, c, nn):
        row, j = divmod(i, nf)
        if row < len(R_) - 1 and j < (m - 1) * 2 and j % 2 == 0 and 2 <= j // 2 <= 4 and row < 5:
            return ('sand', (0 if row == 0 else 1 if row == 1 else 2) + (j // 2 == (4 if s > 0 else 4)) * 1 if row < 5 else 2)
        return NAVY(i, c, nn)
    E.solid(v, fc, paint)
    for x, g, L_, w in ((46, 292, 34, 8), (55, 296, 28, 8), (64, 298, 22, 8), (40, 284, 24, 6)):      # tufts at the foot of the ear
        a = P(s * x, 836, g)
        feather(E, a, a + V((s * .10, -.04, 1)).normalized() * L_ * K, w * K, 6 * K, n, NAVY, shape=((0, .8), (.35, 1), (.7, .62), (.9, .25)))
    CF = Part('Ear_Rings_' + side, 'Ears', P(s * 112, 848, 210), E.name)
    for g, x, t in ((199, 112, -.16), (287, 107, .32)):
        o = P(s * x, 846 + 30 * min(1, (g - 130) / 110), g)
        ta = V((s * t * -1, 0, 1)).normalized()
        cc = V((s, 0, 0)) - ta * V((s, 0, 0)).dot(ta)
        box = [(a, b, h) for a in (-9.5, 8) for b in (-9, 13) for h in (-7, 7)]
        hull(CF, [o + cc.normalized() * a * K + V((0, b * K, 0)) + ta * h * K for a, b, h in box] + [o + cc.normalized() * 9.5 * K + V((0, b * K, 0)) + ta * h * K for b in (-5, 9) for h in (-5, 5)], GOLD, 2)

# ================================================================ jewels and clothes
CO = Part('Golden_Collar', 'Clothing', P(0, 846, 425), 'Chest')
usekh(CO, lambda a: P(35 * sin(rad(a)), 846 - 34 * cos(rad(a)), 412 - 2 * cos(rad(a))), lambda a: P(67 * sin(rad(a)), 842 - (56 if cos(rad(a)) > 0 else 52) * cos(rad(a)), 438 + (22 if cos(rad(a)) > 0 else 6) * cos(rad(a))), 26, [('gold', 1), ('gold', 2)], .07, (0, .10, .16, .80, .88, 1))
BT = Part('Golden_Belt', 'Belt', P(0, 846, 520), 'Hips')
rows = ((539, 77), (537, 80), (532, 80), (530, 76.5), (513, 75.5), (511, 78.5), (506, 78), (504, 73))
loft(BT, [oval(g, w, 842 - w * .86, 846 + w * .80, 18, 1) for g, w in rows], GOLD)
flatdisc(BT, P(0, 777, 521), F, [(x * K, y * K) for x, y in ((-19, 14), (19, 14), (19, -8), (0, -18), (-19, -8))], .05, .10, ('gold', 1))
flatdisc(BT, P(0, 773, 521), F, [(x * K, y * K) for x, y in ((-13.5, 9.5), (13.5, 9.5), (13.5, -5), (0, -12.5), (-13.5, -5))], .03, .04, ('gold', 3))


def skirt(name, a0, a1, n, org, k0=0., gmax=584, th=.05):
    part = Part(name, 'Cloth_Skirt', org, 'Hips')
    G = []
    for f in (0, .4, .76, .82, 1):
        r = []
        for k in range(n + 1):
            a = rad(a0 + (a1 - a0) * k / n)
            w = 1 + (.018 if k % 2 else -.018) * f
            r.append(P(sin(a) * (73 + 14 * f + k0) * w, 846 - cos(a) * (62 + (6 if cos(a) < 0 else 3) * f + k0) * w, 533 + (gmax - 533 - 7 * max(0, cos(a)) ** 2) * f))
        G.append(r)
    sheet(part, G, th, lambda i, k, sd: ('gold', 2) if i == 2 and sd != 2 else ('ivory', 1 if k % 3 == 1 else 2))
    return part


skirt('Skirt_Back', 88, 272, 14, P(0, 890, 534))
for s, side in SIDES:
    skirt('Skirt_' + side, *((8, 100) if s > 0 else (-100, -8)), 7, P(s * 50, 815, 534), 1.8)
AP = Part('Skirt_Apron', 'Cloth_Skirt', P(0, 781, 534), 'Hips')
sheet(AP, [[P(x * (25 + 13 * f), 777 - 1.5 * f + abs(x) * 3, 533 + (66 - 4 * abs(x)) * f) for x in (-1, -.86, -.74, 0, .74, .86, 1)] for f in (0, .45, .86, .92, 1)], .05,
      lambda i, k, sd: ('gold', 2) if sd != 2 and (k in (1, 4) and i < 3 or i == 2 and 1 <= k <= 4) else ('ivory', 2))

# ================================================================ tail
TC = Curve([P(0, 893, 532), P(0, 930, 552), P(0, 968, 549), P(4, 998, 520), P(6, 999, 478), P(4, 990, 450)])
RW = ((0, 11, 11), (.12, 16, 15), (.3, 23, 21), (.5, 28, 25), (.68, 25, 22), (.84, 15, 13), (1, 1.5, 1.5))
TL, SK = chain(['Tail_Base', 'Tail_01', 'Tail_02', 'Tail_Tip'], 'Tail', TC, px(*RW), (0, .24, .46, .68, 1), NAVY, 'Hips', 9, 1., 3, .03)
for k in range(11):
    x = .20 + .066 * k
    q = TL[min(3, int(np.searchsorted((.24, .46, .68), x)))]
    for a in ((0, 120, 240) if k % 2 else (60, 180, 300)):
        p, n, t = SK.at(x, a + Z.uniform(-15, 15))
        dd = (t * 1 + n * .42).normalized()
        L_ = (36 - 10 * x) * K * Z.uniform(.9, 1.15)
        feather(q, p - dd * .10, p + dd * L_, 17 * K * (1.1 - .45 * x), 7 * K, n, NAVY, shape=((0, .7), (.35, 1), (.7, .62), (.9, .25)))

# ================================================================ cloud and magic (hidden at rest)
HIDE = [L_.name for L_ in LIDS] + ['Lash_R', 'Lash_L']
CL = [('Cloud_Core', (0, .05, .70), (1.45, 1.30, .52))]
for k, (a, r, z, w) in enumerate(((0, 1.30, .62, .62), (42, 1.42, .72, .66), (86, 1.55, .66, .60), (130, 1.48, .74, .66), (180, 1.42, .70, .68), (228, 1.48, .72, .64), (272, 1.55, .66, .60), (318, 1.42, .74, .66))):
    CL.append((f'Cloud_Puff_{k + 1}', (sin(rad(a)) * r, .05 - cos(rad(a)) * r * .88, z), (w, w * .92, w * .72)))
CL += [('Cloud_Puff_9', (.55, .30, .36), (.75, .7, .34)), ('Cloud_Puff_10', (-.60, -.2, .36), (.78, .7, .34))]
for n_, c, r in CL:
    p = Part(n_, 'Cloud', V(c), 'Cloud_Control')
    ball(p, c, r, CLOUD, 10, 7)
    HIDE.append(n_)
for j in range(12):
    p = Part('Gold_Particle_%02d' % (j + 1), 'Magic_VFX', V((0, 0, .2)), ROOT)
    star4(p, (.10, .15, .075)[j % 3], ('magic', Same(.85)))
    HIDE.append(p.name)
p = Part('Snap_Flash', 'Magic_VFX', V((0, 0, 0)), ROOT)
for k in range(12):
    a = 2 * pi * k / 12
    o = V((cos(a), 0, sin(a)))
    feather(p, o * .05, o * (1.0 if k % 3 == 0 else .5 if k % 2 else .66), .10, .06, (0, 1, 0), 'magic', 1.05, .4)
ball(p, p.origin, .24, ('magic', Same(1)), 8, 5)
HIDE.append(p.name)
p = Part('Snap_Ring', 'Magic_VFX', V((0, 0, 0)), ROOT)
torus(p, p.origin, (0, 1, 0), .85, .045, ('magic', Same(.6)), 20, 4, .03)
for k, key in enumerate(('ankh', 'eye', 'sun', 'wave', 'ankh')):
    a = 2 * pi * k / 5 + pi / 2
    rune(p, V((cos(a) * 1.12, 0, sin(a) * 1.12)), (0, -1, 0), SIGNS[key], .15, .045, (cos(a), 0, sin(a)), 'magic', 0, .04, .7, 1)
HIDE.append(p.name)
result = build(HIDE)
for side in LASH:                                          # height, place and width of the edge of the lid, for the animations
    bpy.data.objects['Lash_' + side]['way'] = [v for r in LASH[side] for v in r]
