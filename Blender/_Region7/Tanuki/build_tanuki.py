"""Builds the Pot Tanuki: a round tanuki that lives in an olive pot, with the lid for a hat and a big striped tail.
1 unit = 1 stud, faces -Y, +X is the right side of the front view (its left).
P(dx, sx, gy): pixels of the reference: dx from the middle of the FRONT view, sx across the SIDE view, gy down."""
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = BL + r"\_Region7\Tanuki", 'Tanuki', 'Tanuki_', 'PotTanuki_Root'
PAL = {
    'pot':   ('424a2e', '566039', '6c7648', '868e5c'),
    'band':  ('7c8246', '949a54', 'a8ac62', 'bcc078'),
    'fur':   ('7c4c32', '9a6240', 'b27850', 'c89068'),
    'dark':  ('3c2620', '50342a', '664536', '7e5846'),
    'cream': ('c49a72', 'dcb68a', 'eccca0', 'f8e2c0'),
    'leaf':  ('5c9420', '78b428', '94cc38', 'b2de5c'),
    'red':   ('8c2620', 'ae362c', 'c84a3c', 'dc6a58'),
    'ink':   ('0e0c0e', '181518', '262024', '3a3034'),
    'shine': ('8c8c90', 'b4b4b8', 'e8e8ea', 'ffffff'),
    'dust':  ('9c8464', 'b8a080', 'd2bc9c', 'e8d8bc'),
    'soil':  ('4e3626', '6a4a32', '866244', 'a07c58'),
}
MATERIAL = {'pot': 'Tanuki_Pot_Olive_Green', 'band': 'Tanuki_Pot_Light_Green', 'fur': 'Tanuki_Fur_Warm_Brown', 'dark': 'Tanuki_Fur_Dark_Brown', 'cream': 'Tanuki_Fur_Cream', 'leaf': 'Tanuki_Leaf_Bright_Green', 'red': 'Tanuki_Bow_Red', 'ink': 'Tanuki_Eye_Dark', 'shine': 'Tanuki_Eye_Shine', 'dust': 'Tanuki_Dust', 'soil': 'Tanuki_Soil'}
GLOW = {}
GRAD = {}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
exec(open(BL + r"\_Kit\shapes_kit.py", encoding="utf-8").read())
K = .0115
DEEP = .90                                                   # the pot and the lid are a little less deep than wide


def P(dx, sx, gy):
    return V((dx * K, (sx - 941) * K, (752 - gy) * K))


def px(*rows):
    return [(x, h * K, w * K) for x, h, w in rows]


POT, BAND, FUR, DARK, CREAM, LEAFC, RED = tone('pot', 0, 3, 1.35, 1.0, .2), tone('band', 0, 3, 1.4, 1.0, .2), tone('fur', 0, 3, 1.15, 1.1, .2), tone('dark', 0, 3, 1.4, 1.1, .25), tone('cream', 0, 3, 1.8, .9, .25), tone('leaf', 0, 3, 1.1, 1.0, .3), tone('red', 0, 3, 1.6, 1.1, .25)
SIDES = ((-1, 'R'), (1, 'L'))
UP, F, X = V((0, 0, 1)), V((0, -1, 0)), V((1, 0, 0))
EMPTIES.append(('Anim_Corpo', (0, 0, 0), ROOT))


def turned(part, rows, col, n=18, c=(0, 941), caps=(True, True), p=1.):
    """rings one above the other: (gy, half width, half depth, shift back)"""
    rr = []
    for i, r in enumerate(rows):
        gy, a, b, *o = r
        o = o[0] if o else 0
        q = []
        for k in range(n):
            u, v = sq(2 * pi * (k + .5) / n, p)
            q.append(P(c[0], c[1], gy) + V((u * a * K, (v * b + o) * K, 0)))
        rr.append(q)
    loft(part, rr, col, caps)


def patch(part, target, c, d, outline, col, lift=.03, sink=.06, up=UP, rings=(0, .4, .75, 1)):
    """painted mark with any outline, laid over the curved surface of target; seen from the direction d"""
    d = V(d).normalized()
    a = up.cross(d).normalized()
    b = d.cross(a)
    t = BVHTree.FromPolygons([tuple(v) for v in target.v], target.f)
    n = len(outline)

    def at(x, y, l):
        o = V(c) + a * x + b * y
        q = t.ray_cast(o + d * 5, -d)
        return (q[0] if q[0] else o) + d * l
    v = [at(0, 0, lift)] + [at(x * k, y * k, lift if k < 1 else lift * .5) for k in rings[1:] for x, y in outline] + [at(x * 1.0, y * 1.0, -sink) for x, y in outline]
    f = [[0, 1 + k, 1 + (k + 1) % n] for k in range(n)]
    for j in range(len(rings) - 1):
        f += [[1 + j * n + k, 1 + j * n + n + k, 1 + j * n + n + (k + 1) % n, 1 + j * n + (k + 1) % n] for k in range(n)]
    f.append([1 + (len(rings) - 1) * n + k for k in range(n)])
    part.solid(v, f, col)


def oval(rx, ry, n=16, slant=0.):
    q = []
    for k in range(n):
        x, y = cos(2 * pi * k / n) * rx * K, sin(2 * pi * k / n) * ry * K
        q.append((x + slant * y, y))
    return q


# ================================================================ the pot
PO = Part('Pot_Body', 'Pot_System', (0, 0, 0), 'Anim_Corpo')
R_ = [(752, 62), (744, 72), (737, 77), (712, 105)], [(669, 131), (640, 132), (614, 125), (590, 109), (580, 108)]
turned(PO, [(g, r, r * DEEP) for g, r in R_[0]] + [(g, r, r * DEEP) for g, r in ((690, 122), (669, 129))] + [(g, r, r * DEEP) for g, r in R_[1]], POT)
RM = Part('Pot_Rim', 'Pot_System', P(0, 941, 570), PO.name)
turned(RM, [(g, r, r * DEEP) for g, r in ((588, 108), (580, 120), (557, 124), (549, 118), (549, 104), (566, 98))], POT)
BD = Part('Pot_Decorative_Band', 'Pot_System', P(0, 941, 690), PO.name)
turned(BD, [(g, r, r * DEEP) for g, r in ((714, 101), (712, 107), (690, 124.5), (669, 132.5), (667, 128))], BAND)


def on_band(deg, gy, l=0.):
    """place on the band; deg: 0 in front, 90 on its left"""
    r = float(np.interp(gy, (669, 690, 712), (132.5, 124.5, 107))) * .993 + l
    return P(0, 941, gy) + V((sin(rad(deg)) * r * K, -cos(rad(deg)) * r * DEEP * K, 0))


for k in range(7):                                           # waves that end in a curl, one after the other
    o = k * 360 / 7 + 8
    for ln, w in ((((-24, 684), (-18, 697), (-9, 704), (2, 699), (11, 686), (21, 678), (29, 681), (31, 690), (25, 694), (21, 689)), 4.6), (((-9, 703), (-14, 690), (-22, 680), (-30, 678), (-35, 684)), 3.8)):
        pts = [on_band(o + a, g, 1.0) for a, g in ln]
        c = Curve(pts, UP, 4)
        tube(BD, c, [(x / 14, w * K * float(np.interp(x / 14, (0, .15, .5, .85, 1), (.3, .9, 1.15, .9, .6))), 2.2 * K) for x in range(15)], ('pot', 1), 4)

# ================================================================ the tanuki inside it
UB = Part('Tanuki_UpperBody', 'Tanuki', P(0, 941, 575), PO.name)
turned(UB, [(585, 96, 86), (556, 98, 88), (543, 90, 80), (530, 66, 58)], FUR, 16)
bib = []
for f, l in ((1, .10), (.96, -.06), (.70, -.16), (.36, -.20)):
    bib.append([P(cos(a) * 48 * f, 941 - 119 * DEEP + 10, 586 - sin(a) * 40 * f) + V((0, l, 0)) for a in [2 * pi * k / 16 for k in range(16)]])
loft(UB, bib, CREAM)
HD = Part('Tanuki_Head', 'Tanuki', P(0, 945, 545), UB.name)
H0 = 940
turned(HD, [(394, 36, 30, -8), (404, 60, 48, -6), (428, 90, 72, -4), (455, 108, 86, 0), (482, 117, 91, 0), (505, 117, 90, 0), (527, 98, 80, 3), (548, 72, 62, 6)], FUR, 18, (0, H0), p=.94)
for s in (-1, 1):
    for a, b, w in (((106, 912, 476), (131, 918, 488), 17), ((108, 906, 498), (129, 908, 508), 18)):
        feather(HD, P(s * a[0], *a[1:]), P(s * b[0], *b[1:]), w * K, 9 * K, (s * .3, -1, .1), FUR, shape=((0, 1), (.4, .75), (.75, .36)))
MZ = Part('Tanuki_Muzzle', 'Tanuki', P(0, 872, 508), HD.name)
ball(MZ, P(0, 878, 510), (42 * K, 37 * K, 35 * K), CREAM, 14, 9)
NO = Part('Tanuki_Nose', 'Tanuki', P(0, 845, 490), MZ.name)
hull(NO, mirror(P(12, 847, 484), P(9, 838, 483), P(11, 840, 490), P(4, 834, 487), P(5, 838, 497), P(0, 840, 500), P(0, 858, 488), P(10, 855, 492)), ('ink', 1), 3)
hull(NO, mirror(P(7, 839, 482.5), P(5, 835.5, 485), P(4, 840, 481.5)), ('ink', 3), 2)
MO = Part('Tanuki_Mouth', 'Tanuki', P(0, 845, 505), MZ.name)
for s in (-1, 1):
    q = []
    for x, g in ((0, 499), (1.5, 505), (7, 510), (13, 509), (18, 503)):
        c, nn = ray(MZ, P(s * x, 700, g), (0, 1, 0))
        q.append(c + nn * .012)
    tube(MO, Curve(q, F, 4), px(*[(x / 9, 1.8, 1.8) for x in range(10)]), ('dark', 0), 5)
LDS = Part('Eyelids', 'Tanuki', HD.origin, HD.name)
for s, side in SIDES:
    d = V((s * .42, -1, .03)).normalized()
    M_ = Part('Tanuki_EyeMask_' + side, 'Tanuki', P(s * 54, 862, 476), HD.name)
    patch(M_, HD, P(s * 57, 862, 477), d, oval(36, 37, 18, -s * .22), tone('dark', 1, 2, 1.5, .5, .1), .05)
    c, _ = ray(HD, P(s * 47, 862, 475) + d * 3, -d)
    E = Part('Tanuki_Eye_' + side, 'Tanuki', c, HD.name)
    a = UP.cross(d).normalized()

    def orb(part, col, r, l, n=14, m=8):
        """oval button that faces d"""
        rr = []
        for h, k in ((-.12, 1), (.0, 1), (.34, .93), (.65, .74), (.88, .45), (.98, .16)):
            rr.append([c + d * (h * r[2] * K + l) + a * cos(2 * pi * j / n) * r[0] * k * K + UP * sin(2 * pi * j / n) * r[1] * k * K for j in range(n)])
        loft(part, rr, col)
    orb(E, tone('ink', 0, 2, .7, .6, .1), (17, 19.5, 7), .02)
    orb(LDS, tone('dark', 1, 3, 2.0, .6, .1), (18.5, 21, 9), .02)
    tube(LDS, Curve([c + d * (.02 + 7.5 * K) + a * u * K + UP * v * K for u, v in ((-15, 1), (-8, -5), (0, -7), (8, -5), (15, 1))], F, 4), px(*[(x / 8, 1.8, 1.8) for x in range(9)]), ('ink', 1), 5)
    flatdisc(E, c + d * (6.2 * K + .02) + a * -2 * K + UP * 8 * K, d + UP * .25, oval(5, 5, 8), .012, .05, ('shine', 1))
    flatdisc(E, c + d * (5.4 * K + .02) + a * 6 * K - UP * 8 * K, d - UP * .2, oval(2.4, 2.4, 6), .012, .05, ('shine', 0))
    A = Part('Tanuki_Ear_' + side, 'Tanuki', P(s * 78, 962, 436), HD.name)
    tilt = V((s * .50, .10, 1)).normalized()
    fr = V((s * .30, -1, 0)).normalized()
    sd = tilt.cross(fr).normalized()
    c = P(s * 94, 964, 416)
    prof = [(cos(2 * pi * k / 12) * 33 * K, sin(2 * pi * k / 12) * 38 * K) for k in range(12)]
    rr = [[c + sd * x * f + tilt * y * f + fr * h * K for x, y in prof] for f, h in ((.55, -17), (.88, -13), (1, -3), (1, 5), (.90, 10), (.72, 11))]
    loft(A, rr, DARK)
    rr = [[c - tilt * 4 * K + sd * x * f + tilt * y * f + fr * h * K for x, y in prof] for f, h in ((.70, 8), (.68, 14), (.45, 13.5))]
    loft(A, rr, CREAM)
    # paws that hold on to the rim
    W = Part('Tanuki_Paw_' + side, 'Tanuki', P(s * 80, 902, 552), UB.name)
    ball(W, P(s * 80, 884, 551), (20 * K, 26 * K, 17 * K), DARK, 12, 7)
    tube(W, Curve([P(s * 80, 890, 551), P(s * 74, 915, 556), P(s * 66, 930, 566)], UP, 4), px((0, 15, 20), (.6, 14, 18), (1, 10, 14)), DARK, 9)
    for q in (-1, 0, 1):
        ball(W, P(s * 80 + q * 14.5, 866 + abs(q) * 3, 555), (8.5 * K, 12 * K, 13 * K), DARK, 9, 6)

# ================================================================ lid, worn as a hat
LN = V((.36, .44, 1)).normalized()
LC = P(20, 945, 424)
LD = Part('Lid_Hat', 'Lid_System', LC, HD.name)
la = (X - LN * X.dot(LN)).normalized()
lb = LN.cross(la)


def lid(r, h, sh=0., n=18):
    return [LC + (la * cos(2 * pi * k / n) * r + lb * sin(2 * pi * k / n) * r * .95) * K + LN * h * K - (la * .75 + lb * .65) * sh * K for k in range(n)]


loft(LD, [lid(74, -6), lid(102, -9), lid(109, -5), lid(110, 5), lid(103, 12), lid(93, 13), lid(86, 27, 2), lid(68, 42, 7), lid(43, 52, 12), lid(18, 56, 15)], POT)
KC = LC + LN * 70 * K - (la * .75 + lb * .65) * 20 * K
KN = Part('Lid_Knob', 'Lid_System', LC + LN * 44 * K, LD.name)
ball(KN, KC, (25 * K, 25 * K, 23 * K), POT, 12, 8)
LF = ((0, .10), (.10, .52), (.26, .90), (.44, 1), (.64, .84), (.82, .50), (.94, .20))
for nm, par, a, b, w, nr, bd in (('Lid_Leaf', LD.name, (42, 926, 398), (108, 978, 349), 23, (-.35, -.8, .35), .10), ('Leaf_01', RM.name, (92, 868, 588), (158, 936, 626), 27, (.75, -.7, .35), .10), ('Leaf_02', RM.name, (-92, 872, 600), (-146, 890, 654), 23, (-.7, -.75, .2), .10), ('Leaf_03', RM.name, (-94, 874, 598), (-152, 900, 576), 21, (-.5, -.8, .45), .10)):
    q = Part(nm, 'Lid_System' if 'Lid' in nm else 'Accessories', P(*a), par)
    feather(q, P(*a), P(*b), w * K, 5 * K, nr, LEAFC, bend=bd, shape=LF)
    tube(q, Curve([P(*a) - (P(*b) - P(*a)).normalized() * .10, P(*a), P(*a) + (P(*b) - P(*a)) * .15], UP, 3), px((0, 2.6, 2.6), (1, 2, 2)), tone('leaf', 0, 1, .5, .5), 5)

# ================================================================ bow
BC = Part('Bow_Center', 'Accessories', P(0, 838, 562), UB.name)
hull(BC, mirror(*[P(x, 822 + y, 562 + z) for x, y, z in ((11, 2, -13), (12, 2, 13), (8, -5, -9), (8, -5, 10), (10, 18, -16), (10, 18, 16))]), RED, 3)
for s, side in ((-1, 'Right'), (1, 'Left')):
    q = Part('Bow_' + side, 'Accessories', P(s * 9, 832, 562), BC.name)
    out = [(7, 826, 553), (24, 822, 543), (48, 824, 538), (53, 828, 549), (50, 829, 580), (38, 826, 601), (22, 823, 586), (7, 826, 573)]
    mid = P(s * 30, 814, 563)
    fr = [P(s * x, y, g) for x, y, g in out]
    bk = [p + V((0, 16 * K, 0)) for p in fr]
    n = len(out)
    q.solid(fr + bk + [mid], [[k, (k + 1) % n, 2 * n] for k in range(n)] + [[k, n + k, n + (k + 1) % n, (k + 1) % n] for k in range(n)] + [[n + k for k in range(n)]], RED)
    feather(q, P(s * 9, 818, 562), P(s * 31, 812.5, 561), 5 * K, 2.5 * K, F, ('red', 0), shape=((0, .5), (.5, 1), (.8, .5)))

# ================================================================ striped tail
TN = ['Tail_Base', 'Tail_01', 'Tail_02', 'Tail_03', 'Tail_04', 'Tail_05', 'Tail_Tip']
TC = Curve([P(6, 1012, 652), P(26, 1050, 650), P(58, 1092, 630), P(88, 1122, 592), P(100, 1132, 540)], UP, 10)
TS = Skin(TC, px((0, 38, 38), (.14, 53, 53), (.34, 64, 63), (.56, 69, 67), (.74, 65, 62), (.86, 53, 50), (.94, 37, 35), (1, 14, 13)))
CUT = (0, .13, .27, .39, .51, .62, .73, 1)
par = PO.name
for j, nm in enumerate(TN):
    a, b = CUT[j], CUT[j + 1]
    q = Part(nm, 'Tail_System', TC.at(a)[0], par)
    col = CREAM if j in (0, 1, 4, 5) else DARK
    if j == 6:
        rows = [(a - .09, .66), (a - .04, .88), (a, 1), (.80, 1), (.87, 1), (.93, 1), (.975, 1), (1, 1)]
    else:
        rows = ([(a - .08, .66), (a - .035, .88)] if j else []) + [(a, 1), ((a + b) / 2, 1), (b, 1), (b + .035, .88), (b + .08, .66)]
    tube(q, TC, [(x, TS.size(min(1, max(0, x)))[0] * f, TS.size(min(1, max(0, x)))[1] * f) for x, f in rows], col, 14)
    par = nm

# ================================================================ dust, soil and the mark on the ground (attack and hops)
HIDE = ['Eyelids']


def fx(name, group='FX_System'):
    HIDE.append(name)
    return Part(name, group, V((0, 0, 0)), ROOT)


DUST, SOIL = tone('dust', 0, 3, 1.9, 1.0, .25), tone('soil', 0, 3, 1.5, 1.1, .3)
q = fx('Dust_Ring')
for k in range(16):
    a = 2 * pi * k / 16
    ball(q, V((cos(a), sin(a), .13)), (.22, .22, .17 + .05 * (k % 3)), DUST, 7, 5)
q = fx('Shock_Ring')
band(q, V((0, 0, .04)), UP, .93, .07, .12, ('dust', 3), 26)
q = fx('Ground_Crack')
for k in range(9):
    a = 2 * pi * (k + .3 * (k % 2)) / 9
    d, e = V((cos(a), sin(a), 0)), V((-sin(a), cos(a), 0))
    L = 1.0 if k % 2 else .72
    z = 1 if k % 3 else -1
    lock(q, [d * .05, d * .35 * L + e * .06 * z, d * .65 * L - e * .05 * z, d * L + e * .05 * z], .07, .016, ('soil', 0), up=UP, n=4, shape=((0, 1), (.35, .9), (.7, .55), (1, .05)))
for j in range(10):
    ball(fx('Dust_%02d' % (j + 1)), V((0, 0, 0)), (.27, .27, .23), DUST, 8, 6)
for j in range(12):
    rock(fx('Soil_%02d' % (j + 1)), V((0, 0, 0)), (.13, .12, .10), SOIL, 10, j)
result = build(HIDE)