"""Builds the Ancient Djinn: one eye, purple turban, six arms with fingers that move, a tail of smoke and its golden lamp. 1 unit = 1 stud, faces -Y.
P(dx, sx, gy): pixels of the reference: dx from the middle of the FRONT view, sx across the SIDE view (front to back), gy down.
The drawing shows two pairs of arms; the brief asks for exactly six, so the third pair opens the fan outwards."""
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = BL + r"\_Region6\Djinn", 'Ancient_Djinn', 'DJ_', 'Djinn_Root'
PAL = {
    'skin':   ('1b4a68', '2a6a8e', '3c86ac', '62a8c8'),
    'navy':   ('10143a', '1c1f56', '2c2f74', '444890'),
    'purple': ('4a1a68', '682690', '8638ac', 'a858c8'),
    'pink':   ('7a1c74', 'a02c92', 'c044ac', 'de70c8'),
    'orange': ('a83e12', 'd65c1c', 'f2823a', 'ffb070'),
    'gold':   ('8e5c14', 'c48a26', 'ecb944', 'ffe490'),
    'cloth':  ('b2b2b8', 'd4d4d8', 'eeeef0', 'ffffff'),
    'smoke':  ('98bccc', 'bcd8e2', 'dceef2', 'ffffff'),
    'turq':   ('0c7c8c', '18a8b4', '40ccd2', '90ecec'),
    'white':  ('d8ccd0', 'ece4e6', 'faf6f6', 'ffffff'),
}
MATERIAL = {'skin': 'DJ_Ocean_Skin', 'navy': 'DJ_Dark_Lids', 'purple': 'DJ_Turban_Purple', 'pink': 'DJ_Turban_Magenta', 'orange': 'DJ_Feather', 'gold': 'DJ_Antique_Gold', 'cloth': 'DJ_Mouth_Cloth', 'smoke': 'DJ_Smoke', 'turq': 'DJ_Turquoise_Bead', 'white': 'DJ_Eye_White'}
GLOW = {}
GRAD = {'iris':  ('DJ_Violet_Iris', [(0, '8a1cb0'), (.5, 'd23cd8'), (1, 'ff9cf4')], (-.8, .9)),
        'magic': ('DJ_Magic_Gold', [(0, 'f0a018'), (.5, 'ffd860'), (1, 'fffdf0')], (-.9, .6)),
        'aura':  ('DJ_Magic_Violet', [(0, '4a3cf0'), (.5, '7c74ff'), (1, 'c4d4ff')], (-.9, .6))}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
exec(open(BL + r"\_Kit\shapes_kit.py", encoding="utf-8").read())
K = .0115


def P(dx, sx, gy):
    return V((dx * K, (sx - 853) * K, (706 - gy) * K))


def px(*rows):
    return [(x, h * K, w * K) for x, h, w in rows]


SKIN, GOLD, CLOTH, SMOKE = tone('skin', 0, 3, 1.2, 1.15, .35), tone('gold', 0, 3, 1.7, 1.1, .2), tone('cloth', 0, 3, 1.9, 1., .2), tone('smoke', 0, 3, 1.75, 1.1, .35)
NAVY = tone('navy', 0, 3, 1.4, .8, .2)
SIDES = ((-1, 'Right'), (1, 'Left'))
F = V((0, -1, 0))
Z = random.Random(4)
EMPTIES.append(('Anim_Corpo', P(0, 853, 412), ROOT))


def oval(gy, w, a, b, n=14, p=.95, dx=0):
    out = []
    for k in range(n):
        c, s = sq(2 * pi * k / n, p)
        out.append(P(dx + s * w, (a + b) / 2 - c * (b - a) / 2, gy))
    return out


# ================================================================ torso
SP = Part('Spine', 'Body', P(0, 853, 408), 'Anim_Corpo')
loft(SP, [oval(*r) for r in ((432, 50, 816, 892), (415, 56, 811, 898), (392, 56, 811, 898), (366, 60, 810, 904), (352, 60, 812, 902))], SKIN)
CH = Part('Chest', 'Body', P(0, 857, 368), 'Spine')
loft(CH, [oval(*r) for r in ((376, 58, 813, 902), (360, 65, 808, 908), (338, 76, 806, 914), (316, 82, 807, 915), (298, 74, 814, 910), (284, 50, 826, 902), (272, 29, 832, 892), (250, 27, 832, 890))], SKIN)
for s in (-1, 1):
    hull(CH, [P(s * a, b, g) for a, b, g in ((3, 807, 300), (52, 817, 300), (70, 822, 316), (62, 814, 338), (34, 803, 347), (4, 803, 341), (6, 801, 318), (44, 805, 318), (30, 840, 320))], SKIN, 3)      # chest plate
    hull(SP, [P(s * a, b, g) for a, b, g in ((3, 807.5, 360), (28, 809.5, 358), (30, 809.5, 378), (3, 807, 381), (1, 814, 356), (34, 818, 355), (35, 818, 382), (1, 814, 384))], SKIN, 2)
    hull(SP, [P(s * a, b, g) for a, b, g in ((3, 807.5, 387), (27, 809.5, 385), (26, 809.5, 400), (3, 807.5, 404), (1, 814, 384), (32, 818, 383), (30, 818, 404), (1, 814, 408))], SKIN, 2)

# ================================================================ six arms, five fingers each
ARMS = {1: ((68, 868, 292), (122, 868, 334), (166, 850, 384), 1.0), 2: ((70, 850, 316), (108, 850, 372), (136, 838, 428), 1.02), 3: ((52, 880, 346), (76, 884, 404), (90, 868, 456), .92)}
FINGERS = ('Index', 'Middle', 'Ring', 'Little')
TURN = {}
for s, side in SIDES:
    for j, (a, b, c, k) in ARMS.items():
        a, b, c = P(s * a[0], *a[1:]), P(s * b[0], *b[1:]), P(s * c[0], *c[1:])
        U = Part(f'Arm_{side}_Upper_{j:02}', 'Arms', a, 'Chest')
        d = (b - a).normalized()
        o = V((s, 0, .3))
        seg(U, a - d * .17, b + d * .05, px((0, 13 * k, 13 * k), (.18, 26 * k, 24 * k), (.42, 26 * k, 24 * k), (.75, 21 * k, 19 * k), (1, 17 * k, 16 * k)), SKIN, bow=o * .05, n=9)
        L = Part(f'Arm_{side}_Lower_{j:02}', 'Arms', b, U.name)
        d = (c - b).normalized()
        seg(L, b - d * .16, c + d * .04, px((0, 10 * k, 10 * k), (.2, 19 * k, 18 * k), (.45, 20 * k, 19 * k), (.8, 15 * k, 14 * k), (1, 13 * k, 12 * k)), SKIN, bow=o * .03, n=9)
        W = Part(f'Bracelet_{side}_{j:02}', 'Bracelets', b.lerp(c, .86), L.name)
        cuff(W, b.lerp(c, .72), b.lerp(c, .97), (22 * k * K, 21 * k * K), GOLD, None, 12, 1)
        H = Part(f'Hand_{side}_{j:02}', 'Hands', c, L.name)
        q = K * k
        dn = (d * .45 + V((0, 0, -1))).normalized()                # along the hand
        th = (V((0, -1, 0)) - dn * dn.dot(V((0, -1, 0)))).normalized()   # towards the thumb
        pl = dn.cross(th)                                          # out of the palm, towards the body
        pl = pl if pl.x * s < 0 else -pl
        at = lambda x, y, z: c + th * x * q + dn * y * q + pl * z * q
        TURN[H.name] = (tuple(dn), tuple(pl))
        hull(H, [at(x, y, z) for x, y, z in ((-11, -3, -8), (11, -3, -8), (-11, -3, 8), (11, -3, 8), (-19, 14, -8), (18, 14, -8), (-17, 14, 9), (17, 14, 9), (-19, 31, -7), (17, 31, -8), (-17, 30, 7), (16, 30, 8))], SKIN, 3)

        def finger(name, x, y, z, dx, L_, w, curl):
            """one joint: root block, then the bent tip with a golden nail"""
            f = Part(name, 'Hands', at(x, y, z), H.name)
            v = (dn + th * dx + pl * curl * .35).normalized()
            m = at(x, y, z) + v * L_ * .55 * q
            t = m + (v + pl * curl).normalized() * L_ * .5 * q
            bk = -pl
            ring = lambda p, r: [p + th * i * r * q + pl * h * r * q for i in (-1, 1) for h in (-1, 1)]
            hull(f, ring(at(x, y, z) - v * 4 * q, w) + ring(m, w * .98), SKIN, 2)
            hull(f, ring(m - v * 2 * q, w * .96) + ring(t, w * .62), SKIN, 2)
            e = (t - m).normalized()
            nb = (bk - e * bk.dot(e)).normalized()
            hull(f, [t + e * y_ * q + th * i * w * .62 * q + nb * h * q for y_ in (-6, 2.5) for i in (-1, 1) for h in (w * .5, w * .5 + 3)], ('gold', 2), 1)
        for i, (n_, L_) in enumerate(zip(FINGERS, (31, 34, 31, 25))):
            finger(f'{side}_{j:02}_{n_}', 13 - 9.6 * i, 30 - (3 if i == 3 else 0), 0, .20 - .15 * i, L_, 5.0 - .4 * (i == 3), .55)
        finger(f'{side}_{j:02}_Thumb', 15, 10, 4, .85, 25, 5.4, .7)

# ================================================================ head
HD = Part('Head', 'Head', P(0, 852, 262), 'Chest')
loft(HD, [oval(*r, 14, .9) for r in ((272, 22, 806, 868), (262, 38, 800, 884), (244, 50, 798, 898), (222, 55, 797, 904), (200, 56, 797, 906), (178, 55, 799, 908), (150, 48, 806, 900))], SKIN)
for s, side in SIDES:
    E = Part('Ear_' + side, 'Head', P(s * 53, 868, 205), 'Head')
    n = V((s * .25, -1, .1))
    feather(E, P(s * 48, 868, 212), P(s * 82, 884, 184), 15 * K, 6 * K, n, SKIN, shape=((0, .7), (.3, 1), (.65, .62), (.9, .22)))
    feather(E, P(s * 54, 862, 208), P(s * 73, 874, 191), 7.5 * K, 4 * K, n, tone('skin', 0, 1, .2, .4), shape=((0, .7), (.3, 1), (.65, .62), (.9, .22)))
    ER = Part('Earring_' + side, 'Earrings', P(s * 55, 858, 219), 'Head')
    tube(ER, Curve([P(s * 55, 858, 217), P(s * 55, 858, 228)], F, 2), px((0, 2.6, 2.6), (1, 2.6, 2.6)), GOLD, 5)
    o = P(s * 55, 858, 239)
    torus_path(ER, [o + V((x * K, 0, z * K)) for x, z in ((0, 13), (5.5, 2), (8, -6), (4.5, -12), (-4.5, -12), (-8, -6), (-5.5, 2))], 2.8 * K, GOLD, 5)
    ball(ER, o - V((0, 0, 3 * K)), 4 * K, ('turq', 2), 6, 4)
    ball(ER, P(s * 55, 858, 257), (5 * K, 5 * K, 6.5 * K), tone('turq', 0, 3, 1.6, .8), 6, 5)

# the single eye
EY, LD, BR = Part('Eye_White', 'Eye', HD.origin, 'Head'), Part('Eyelids', 'Eye', HD.origin, 'Head'), Part('Eyebrow', 'Eye', P(0, 797, 178), 'Head')
c = P(0, 795, 200)
alm = lambda rx, ry, v=0: [(x * rx * K, (y * ry + v) * K) for x, y in ((-1, .05), (-.78, .55), (-.4, .92), (0, 1), (.4, .92), (.78, .55), (1, .05), (.72, -.55), (.38, -.88), (0, -1), (-.38, -.88), (-.72, -.55))]
flatdisc(HD, c, F, alm(43, 23, -2), .02, .10, ('skin', 0))
flatdisc(EY, c, F, alm(38, 20), .04, .08, ('navy', 0))
flatdisc(EY, c, F, alm(33, 15.5, -.5), .075, .05, ('white', 2))
IR = Part('Eye_Main', 'Eye', P(0, 788, 200), 'Head')
rd = lambda r, k=1, n=12: [(cos(2 * pi * i / n) * r * K, sin(2 * pi * i / n) * r * k * K) for i in range(n)]
flatdisc(IR, IR.origin, F, rd(14.5), .01, .04, ('navy', 0))
flatdisc(IR, IR.origin, F, rd(12.8), .025, .02, ('iris', Same(.25)))
flatdisc(IR, IR.origin + V((0, 0, -3 * K)), F, rd(8.8), .035, .02, ('iris', Same(.75)))
flatdisc(IR, IR.origin + V((0, 0, .5 * K)), F, rd(6.8), .047, .02, ('navy', 0))
flatdisc(IR, IR.origin + V((-4.5 * K, 0, 5 * K)), F, rd(3.8, 1, 7), .06, .02, ('white', 3))
UL = Part('Upper_Lid', 'Eye', P(0, 789, 212), 'Head')                  # sleepy lid, always a little lowered
flatdisc(UL, c, F, [(x * K, y * K) for x, y in ((-39, 1), (-31, 12), (-16, 21), (0, 23), (16, 21), (31, 12), (39, 1), (28, 8), (14, 11), (0, 12), (-14, 11), (-28, 8))], .13, .02, NAVY)
flatdisc(LD, c, F, alm(37, 19), .165, .02, ('skin', 1))
tube(LD, Curve([P(-32, 779, 200), P(-16, 779, 208), P(0, 779, 210), P(16, 779, 208), P(32, 779, 200)], F, 6), px((0, 1.5, 1), (.5, 1.5, 2.4), (1, 1.5, 1)), ('navy', 0), 4)
tube(BR, Curve([P(-46, 806, 186), P(-26, 796, 176), P(0, 794, 172.5), P(26, 796, 176), P(46, 806, 186)], F, 7), px((0, 3, 1.5), (.25, 5, 5), (.5, 5, 6), (.75, 5, 5), (1, 3, 1.5)), NAVY, 6)

# mouth cloth, in layers
MC = Part('Mouth_Cloth', 'Mouth_Cloth', P(0, 800, 245), 'Head')
loft(MC, [oval(*r, 14, .9) for r in ((221, 57.5, 794, 880), (232, 58, 789, 884), (247, 52, 789, 884), (260, 40, 795, 872), (271, 20, 806, 856))], CLOTH)
ROWS = ((221, 57.5, 794, 880), (232, 58, 789, 884), (247, 52, 789, 884), (260, 40, 795, 872), (271, 20, 806, 856))


def wrap(g, az, off):
    """point of the cloth at a height and an angle round the face"""
    w, a, b = [float(np.interp(g, [r[0] for r in ROWS], [r[i] for r in ROWS])) for i in (1, 2, 3)]
    return P(sin(rad(az)) * (w + off), (a + b) / 2 - cos(rad(az)) * ((b - a) / 2 + off), g)


for g0, g1, sl, off in ((219, 237, 4, 1.6), (232, 251, -6, 3.0), (246, 264, 7, 2.2), (257, 271, -3, 1.2)):       # crossed layers
    sheet(MC, [[wrap(g0 + (g1 - g0) * f + sl * az / 90, az, off + 1.4 * f) for az in range(-96, 97, 16)] for f in (0, .5, 1)], .05, lambda i, k, sd: ('cloth', 0 if sd == 2 else 2 if (i + k) % 3 else 3))
sheet(MC, [[P(sin(rad(a)) * 58, 846 - cos(rad(a)) * 62, g + 3 * cos(rad(a))) for a in range(84, 277, 16)] for g in (229, 236, 246)], .06, lambda i, k, sd: ('cloth', 2 - (i == 1)))
# ================================================================ turban
TB = Part('Turban', 'Turban', P(0, 860, 190), 'Head')
TC, TR = P(0, 863, 154), V((69, 63, 58)) * K
PUR, PNK = tone('purple', 0, 3, 1.5, 1.1, .3), tone('pink', 0, 3, 1.4, 1.1, .3)
ball(TB, TC, (TR.x, TR.y, TR.z), PUR, 14, 9)


def sph(az, el, k=1.):
    a, e = rad(az), rad(el)
    n = V((sin(a) * cos(e), -cos(a) * cos(e), sin(e)))
    return TC + V((n.x * TR.x, n.y * TR.y, n.z * TR.z)) * k


for i, (path, w, col, k) in enumerate((
        ([(-6, 8), (25, -6), (60, -28), (100, -38), (140, -36), (186, -26)], 15, PNK, .99), ([(6, 8), (-25, -6), (-60, -28), (-100, -38), (-140, -36), (-186, -26)], 15, PUR, .985),
        ([(-4, 24), (25, 12), (60, -6), (100, -15), (145, -10), (190, 6)], 16, PUR, .99), ([(4, 24), (-25, 12), (-60, -6), (-100, -15), (-145, -10), (-190, 6)], 16, PNK, .985),
        ([(-4, 42), (28, 32), (62, 17), (100, 10), (145, 14), (188, 30)], 16, PNK, .98), ([(4, 42), (-28, 32), (-62, 17), (-100, 10), (-145, 14), (-188, 30)], 16, PUR, .975),
        ([(-10, 62), (35, 52), (75, 40), (115, 36), (150, 42), (185, 55)], 16, PUR, .97), ([(10, 62), (-35, 52), (-75, 40), (-115, 36), (-150, 42), (-185, 55)], 16, PNK, .965))):
    pts = [sph(a, e, k) for a, e in path]
    c_ = Curve(pts, V((0, 0, 1)), 9)
    rr = []
    for x in [q / 11 for q in range(12)]:
        p, t, _u, _s = c_.at(x)
        nn = V(((p.x - TC.x) / TR.x ** 2, (p.y - TC.y) / TR.y ** 2, (p.z - TC.z) / TR.z ** 2)).normalized()
        sd = t.cross(nn).normalized()
        g = .75 + .25 * sin(pi * x)
        rr.append([p + nn * a * 9 * K * g + sd * b * w * K * g for a, b in ((.1, 1), (.75, .72), (1, .15), (.8, -.5), (.1, -1), (-.9, 0))])
    loft(TB, rr, col)
JW = Part('Turban_Jewel', 'Turban', P(0, 792, 148), 'Turban')
for r, g, y, k in ((14, 148, 791, 1), (10.5, 148, 787, 3), (7, 148, 784, 2)):
    flatdisc(JW, P(0, y, g), F, rd(r, 1, 10), .04, .10, ('gold', k), dome=.02)
FB = Part('Feather_Base', 'Turban', P(0, 793, 140), 'Turban_Jewel')
FT = Part('Feather_Tip', 'Turban', P(0, 799, 96), 'Feather_Base')
QL = Curve([P(0, 793, 142), P(0, 792, 118), P(0, 799, 94), P(0, 812, 70), P(0, 832, 50)], (1, 0, 0), 8)
OR = lambda i, k, sd: ('orange', 0 if sd == 2 else (2, 1, 2, 3)[k])
W_ = ((0, 4, 4), (.10, 9, 8), (.22, 14, 13), (.32, 17, 16), (.345, 12, 16.5), (.44, 18, 17.5), (.50, 18.5, 18), (.505, 18.5, 18), (.58, 18, 17.5), (.605, 18, 12), (.70, 16, 15.5), (.80, 13, 12.5), (.90, 7.5, 7.5), (1, .6, .6))
for part, rows in ((FB, W_[:8]), (FT, W_[7:])):
    G = []
    for x, l, r in rows:
        p, t, u, sd = QL.at(x)
        G.append([p + V((v * 1.15 * K, abs(v) * .22 * K, 0)) for v in (-l, -l * .5, 0, r * .5, r)])
    sheet(part, G, .045, OR)
    a, b = rows[0][0], min(rows[-1][0], .96)
    tube(part, Curve([QL.at(a + (b - a) * q)[0] - V((0, .02, 0)) for q in (0, .33, .66, 1)], F, 6), px((0, 2, 2.4), (1, 1.6, 1.6)), ('orange', 0), 4)

# ================================================================ smoke
SC = Curve([P(0, 854, 418), P(1, 856, 446), P(7, 857, 478), P(28, 855, 510), P(8, 853, 540), P(-26, 852, 560), P(-20, 852, 582), P(0, 852, 600), P(0, 853, 622)], (0, -1, 0), 24)
SR = px((0, 47, 57), (.12, 52, 63), (.26, 50, 60), (.40, 33, 42), (.50, 29, 34), (.62, 25, 31), (.74, 18, 22), (.86, 11, 13), (1, 6, 6))
SM, SK = chain(['Smoke_Base', 'Smoke_Mid', 'Smoke_Lower', 'Smoke_Tip'], 'Smoke', SC, SR, (0, .30, .53, .76, 1), SMOKE, 'Spine', 10, 1., 4, .04)
hull(SM[0], [P(x, y, g) for x, y, g in [(sin(rad(a)) * 57, 854 - cos(rad(a)) * 46, 410 + 5 * (k % 2)) for k, a in enumerate(range(0, 360, 36))]] + [P(sin(rad(a)) * 58, 855 - cos(rad(a)) * 49, 436) for a in range(0, 360, 45)], SMOKE, 3)
for a, h in ((-68, 22), (-38, 13), (0, 7), (36, 12), (66, 21), (110, 14), (150, 9), (180, 16), (215, 10), (250, 17)):      # wisps that climb the waist
    b_ = P(sin(rad(a)) * 53, 854 - cos(rad(a)) * 44, 420)
    n = V((sin(rad(a)), -cos(rad(a)), 0))
    feather(SM[0], b_ - V((0, 0, .08)), b_ + V((0, 0, h * 1.35 * K)) + n * .02, 25 * K, 9 * K, n, SMOKE, shape=((0, .9), (.35, 1), (.7, .62), (.9, .25)))
for k, (dx, g, r) in enumerate(((-52, 505, 11), (38, 568, 11), (46, 536, 6), (-44, 594, 6))):
    p = Part(f'Smoke_Puff_{k + 1}', 'Smoke', P(dx, 846, g), ROOT)
    ball(p, p.origin, r * K, SMOKE, 6, 5)

# ================================================================ lamp
LP = Part('Lamp_Control', 'Lamp', P(0, 853, 672), ROOT)
rnd = lambda g, r, dx=0: [P(dx + sin(2 * pi * k / 12) * r, 853 - cos(2 * pi * k / 12) * r * .92, g) for k in range(12)]
loft(LP, [rnd(*r) for r in ((706, 27), (701, 27), (697, 17), (692, 13), (687, 24), (678, 34), (666, 39), (655, 38), (647, 31), (643, 24))], GOLD)
loft(LP, [rnd(*r) for r in ((660, 40.5), (657, 42), (653, 40))], ('gold', 3))
tube(LP, Curve([P(-22, 853, 674), P(-46, 853, 668), P(-62, 853, 652), P(-74, 853, 640), P(-90, 853, 635)], F, 8), px((0, 12, 16), (.3, 10, 12), (.6, 7, 7.5), (.85, 5.5, 5.5), (1, 7.5, 6)), GOLD, 8)
disc(LP, P(-89, 853, 635), V((-1, 0, .3)), 4.2 * K, 4.2 * K, ('gold', 0), .03, (0, 0, 1), 8)
tube(LP, Curve([P(28, 853, 652), P(44, 853, 638), P(62, 853, 631), P(76, 853, 640), P(74, 853, 657), P(58, 853, 667), P(34, 853, 676)], F, 14), px((0, 4.5, 5), (.5, 4.5, 5), (.9, 4, 4.5), (1, 5.5, 5.5)), GOLD, 7)
LI = Part('Lamp_Lid', 'Lamp', P(0, 853, 644), 'Lamp_Control')
loft(LI, [rnd(*r) for r in ((646, 26), (642, 26), (637, 21), (631, 13), (627, 6), (625, 4), (623, 6.5), (619, 7.5), (615, 5), (613, 2))], GOLD)

# ================================================================ magic
HIDE = ['Eyelids']
for j in range(12):
    p = Part('Magic_Particle_%02d' % (j + 1), 'Magic_VFX', V((0, 0, .2)), ROOT)
    star4(p, (.12, .17, .09)[j % 3], ('magic', Same(.85)) if j % 2 else ('aura', Same(.6)))
    HIDE.append(p.name)
for s, side in SIDES:
    for j in (1, 2, 3):
        p = Part(f'Burst_{side}_{j:02}', 'Magic_VFX', V((0, 0, 0)), ROOT)
        for k in range(12):
            a = 2 * pi * k / 12
            o = V((cos(a), 0, sin(a)))
            feather(p, o * .1, o * (1.0 if k % 2 else .72), .12, .06, (0, 1, 0), 'aura' if k % 2 else 'magic', 1.05, .2)
        ball(p, p.origin - V((0, .05, 0)), .26, ('magic', Same(1)), 8, 5)
        HIDE.append(p.name)
        p = Part(f'Ring_{side}_{j:02}', 'Magic_VFX', V((0, 0, 0)), ROOT)
        torus(p, p.origin, (0, 1, 0), 1.0, .05, ('aura', Same(.55)), 16, 4, .03)
        torus(p, p.origin, (0, 1, 0), .80, .03, ('magic', Same(.7)), 16, 4, .03)
        HIDE.append(p.name)
result = build(HIDE)
for n_, (a, b) in TURN.items():                             # where each hand points and faces at rest, for the animations
    bpy.data.objects[n_]['along'], bpy.data.objects[n_]['palm'] = a, b