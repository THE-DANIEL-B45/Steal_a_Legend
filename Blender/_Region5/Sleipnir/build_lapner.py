"""Builds Lapner (Sleipnir), second version: the black divine horse with exactly eight legs, broad blades of mane and tail, gold knotwork traced from the reference and a cracked golden disc.
1 unit = 1 stud, faces -Y. P(dx, sx, gy): pixels of the reference: dx from the middle of the FRONT view, sx across the SIDE view, gy down.
Every leg has its own Upper, Lower and Hoof joints. gilt() lays a gold ridge over the body where a drawing in pixels falls on it."""
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = globals().get('OUT_DIR', BL + r"\_Region5\Sleipnir"), 'Lapner', 'Lapner_', 'Lapner_Root'
PAL = {'black': ('08080c', '111116', '1c1c23', '2a2a33')}
MATERIAL = {'black': 'Lapner_Black'}
GLOW = {}
GRAD = {'coat': ('Lapner_Charcoal', [(0, '0a0a0e'), (.25, '19191f'), (.5, '2c2c35'), (.75, '43434f'), (1, '666675')], (2, 9)),
        'gold': ('Lapner_Gold', [(0, '7a480a'), (.3, 'b67a16'), (.55, 'e2a82c'), (.8, 'fbd260'), (1, 'ffeda6')], (-.2, 4.)),
        'eye': ('Lapner_Eye_Emission', [(0, 'c07408'), (.45, 'ffca44'), (1, 'fffbe4')], (-.4, .6)),
        'lit': ('Lapner_Gold_Emission', [(0, 'f09c14'), (.5, 'ffcc3c'), (1, 'fff0a0')], (-.8, 1.)),
        'halo': ('Lapner_Halo', [(0, '835a1a'), (.5, 'a67626'), (1, 'd8a43a')], (-.3, 2.6))}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
exec(open(BL + r"\_Kit\shapes_kit.py", encoding="utf-8").read())
exec(open(BL + r"\_Kit\organic_kit.py", encoding="utf-8").read())
K = .0135
SIDES = ((-1, 'Right'), (1, 'Left'))
UP, F = V((0, 0, 1)), V((0, -1, 0))
_trees = {}


def ray(part, p, d):
    """as in the kit, with the search tree kept"""
    k = part.name, len(part.f)
    if k not in _trees:
        _trees[k] = BVHTree.FromPolygons([tuple(v) for v in part.v], part.f)
    q = _trees[k].ray_cast(V(p), V(d).normalized())
    return (q[0], q[1] if q[1].dot(V(d)) < 0 else -q[1]) if q[0] else (None, None)


def P(dx, sx, gy):
    return V((dx * K, (sx - 1080) * K, (828 - gy) * K))


def px(*rows):
    return [(x, h * K, w * K) for x, h, w in rows]


def CT(base=.42, j=.05):
    """coat: one shade per facet, by the direction it faces"""
    return lambda i, c, n: ('coat', Same(base + .34 * n.z - .10 * n.y + R.uniform(-j, j)))


def GL(base=.55, j=.04):
    return lambda i, c, n: ('gold', Same(base + .28 * n.z - .10 * n.y + R.uniform(-j, j)))


COAT, SOFT_, HOOF = CT(), CT(.36), CT(.52)


def H(part, pts, col, flat=4):
    hull(part, [P(*p) for p in pts], col, flat)


def sym(*pts):
    return [(s * a, b, g) for s in (-1, 1) for a, b, g in pts]


E = lambda x, y, g, a, b, c, k=20: (('e', P(x, y, g), (a * K, b * K, c * K)), k * K)
C_ = lambda a, b, r0, r1, k=20: (('c', P(*a), P(*b), r0 * K, r1 * K), k * K)
EMPTIES.append(('Anim_Corpo', P(0, 1090, 580), ROOT))

# ================================================================ body, chest, neck
BD = Part('Body', 'Body', P(0, 1090, 580), 'Anim_Corpo')
blob(BD, P(0, 1118, 566), (60 * K, 86 * K, 60 * K), [C_((0, 1040, 568), (0, 1130, 562), 60, 54), E(0, 1150, 545, 40, 46, 38, 24), E(-34, 1156, 566, 40, 45, 60, 22), E(34, 1156, 566, 40, 45, 60, 22)], 4, COAT, wob=.22)
CH = Part('Chest', 'Body', P(0, 1040, 570), 'Body')
blob(CH, P(0, 1004, 556), (62 * K, 76 * K, 64 * K), [C_((0, 985, 560), (0, 1062, 568), 54, 59), E(0, 958, 560, 38, 29, 48, 18), E(-38, 1002, 552, 27, 40, 62, 16), E(38, 1002, 552, 27, 40, 62, 16), E(0, 1040, 518, 26, 36, 27, 22)], 4, COAT, wob=.20)
NK = Part('Neck', 'Body', P(0, 1000, 520), 'Chest')
NC = Curve([P(0, 994, 530), P(0, 988, 490), P(0, 992, 452), P(0, 986, 420), P(0, 970, 388)], F, 10)
tube(NK, NC, px((0, 62, 50), (.26, 52, 39), (.52, 42, 31), (.76, 35, 27), (1, 22, 20)), COAT, 10, turn=.5)
for s in (-1, 1):                                           # long muscle down the side of the neck
    H(NK, [(s * a, b, g) for a, b, g in ((20, 968, 424), (27, 984, 420), (28, 990, 440), (30, 978, 466), (38, 985, 500), (43, 966, 516), (30, 950, 514), (26, 958, 470), (20, 974, 420))], CT(.46))

# ================================================================ head
HD = Part('Head', 'Head', P(0, 975, 388), 'Neck')
rings = []
for t, b, wt, wm, wb, f in (((976, 370), (986, 408), 7, 15, 9, .5), ((956, 363), (974, 432), 10, 22, 13, .45), ((931, 377), (953, 440), 12, 25, 12, .45), ((915, 398), (934, 441), 9.5, 19, 10, .5), ((905, 416), (922, 447), 7, 12.5, 8, .5), ((896, 429), (911, 453), 8.5, 14, 9, .5), ((891, 439), (898, 453), 8, 11.5, 7, .5)):
    m = (t[0] + (b[0] - t[0]) * f, t[1] + (b[1] - t[1]) * f)
    rings.append([P(x, *q) for x, q in ((-wt, t), (wt, t), (wm, m), (wb, b), (-wb, b), (-wm, m))])
loft(HD, rings, COAT)
for s in (-1, 1):
    m = lambda *q: [(s * a, b, g) for a, b, g in q]
    H(HD, m((14, 946, 398), (24, 952, 398), (26, 968, 396), (22, 981, 404), (25, 975, 424), (20, 962, 438), (22, 948, 434), (17, 936, 424), (8, 962, 436), (8, 978, 410)), CT(.50, .03), 3)      # cheek
    H(HD, m((9, 924, 386), (17, 926, 389), (27, 942, 385), (26, 952, 380), (14, 950, 368), (9, 936, 374), (25, 942, 392), (17, 928, 396)), CT(.52, .03), 3)      # brow
    H(HD, m((5, 891, 432), (12, 893, 432), (16, 902, 430), (15, 909, 440), (11, 900, 447), (5, 892, 447), (6, 904, 426)), CT(.50, .03), 3)      # nostril
    flatdisc(HD, P(s * 14.0, 897.5, 437), V((s * .80, -.62, .05)), [(x * K, y * K) for x, y in ((-3.6, -1), (-1, -4.8), (3, -3.6), (3.6, 1.5), (0, 4.8), (-3, 3))], .012, .10, ('coat', Same(0)))
H(HD, sym((6, 904, 453), (8, 912, 452), (9, 924, 445), (10, 936, 439), (5, 904, 457), (6, 908, 461), (7, 918, 461), (7, 924, 455), (7, 932, 446)), CT(.40, .03), 3)      # lower lip, with the line of the mouth above it
EYE_ = ((-11, -5.2), (-4.5, -5.4), (2, -3.6), (7.5, .2), (11.5, 6.4), (4.5, 5.4), (-1.5, 3.2), (-7, -.6))      # (outwards, up): sharp and slanted
EY, LD = Part('Eyes', 'Head', HD.origin, 'Head'), Part('Eyelids', 'Head', HD.origin, 'Head')
for s, side in SIDES:
    d = V((s * .86, -.50, .02)).normalized()
    c, _ = ray(HD, P(s * 22, 937, 402) + d * 2, -d)
    a_, b_ = UP.cross(d).normalized(), d.cross(UP.cross(d).normalized())
    ln = lambda k, dy=0.: [(x * s * K * k, (y * k + dy) * K) for x, y in EYE_][::s]
    flatdisc(EY, c, d, ln(1.30, -.2), .016, .12, ('coat', Same(.0)), UP)                       # dark socket
    flatdisc(EY, c, d, ln(1.09), .026, .04, ('eye', Same(.12)), UP)                            # warm edge of the glow
    flatdisc(EY, c, d, ln(.94), .036, .04, ('eye', {i: 1. if i == 2 * len(EYE_) else .66 for i in range(2 * len(EYE_) + 1)}), UP, .014)
    flatdisc(LD, c, d, ln(1.20), .058, .03, CT(.5), UP)
    q = lambda x, y, z: c + a_ * x * s * K + b_ * y * K + d * z * K
    hull(HD, [q(*p) for p in ((-13, -3.4, 1.5), (-7.5, .4, 5.2), (-1.5, 4.0, 6.0), (4.5, 6.3, 5.6), (13, 8.2, 1.5), (-13, -.6, 0), (-7, 5.0, 3.0), (0, 9.0, 3.2), (7, 11.0, 2.0), (13, 11.0, -1), (-10, 0, -7), (0, 5.5, -8), (12, 9, -8))], CT(.50, .03), 3)      # heavy brow over the eye
    e = Part('Ear_' + side, 'Head', P(s * 13, 962, 369), 'Head')
    m = lambda *q: [(s * a, b, g) for a, b, g in q]
    H(e, m((8, 952, 372), (18, 956, 374), (17, 970, 372), (9, 970, 368), (10, 948, 358), (20, 953, 357), (18, 966, 356), (12, 966, 355), (17, 950, 340)), CT(.44, .03), 3)
    panel(e, [P(s * a, b, g) for a, b, g in ((11, 949.0, 368), (17.5, 952.0, 368), (18.5, 950.4, 357), (16.8, 948.2, 345), (12, 946.6, 358))], .025, (s * .25, -1, .1), ('coat', Same(.02)))


# ================================================================ mane and tail: broad blades with one golden edge
def blade_(part, pts, w, th, up, edge, gold=0., base=.40, shape=((0, .50), (.18, .90), (.42, 1), (.68, .72), (.86, .34), (1, .02)), start=.18, n=6):
    """flat pointed lock along points (pixels). up: the way its face looks; edge: the side that carries the gold; gold: how much of that half it takes near the tip"""
    c = Curve([P(*q) for q in pts], up, 8)
    v = []
    m = 6 if gold else 4
    for x, q in shape:
        p, t, u, s = c.at(x)
        if s.dot(V(edge)) < 0:
            s = -s
        a, b, e, g = p + u * th * K * (.35 + .65 * q), p - u * th * K * (.35 + .65 * q), p + s * w * K * q, p - s * w * K * q
        if gold:
            k = gold * max(.02, min(1, (x - start) / .38)) * (1 if x < .99 else .5)
            f = u * th * K * .12 * (x > start)
            v += [a, e.lerp(a, k) + f, e + s * w * K * .05 * (x > start), e.lerp(b, k) - f, b, g]
        else:
            v += [a, e, b, g]
    nr = len(shape)
    f = [[i * m + k, i * m + (k + 1) % m, (i + 1) * m + (k + 1) % m, (i + 1) * m + k] for i in range(nr - 1) for k in range(m)] + [list(range(m)), [(nr - 1) * m + k for k in range(m)]]
    CC, GG = CT(base), GL(.62)

    def col(i, cc, nn):
        if gold and i < (nr - 1) * m and i % m in (1, 2) and i // m >= sum(1 for x, _ in shape if x < start):
            return GG(i, cc, nn)
        return CC(i, cc, nn)
    part.solid(v, f, col)


MN = [Part('Mane_%02d' % (i + 1), 'Mane', P(0, x, y), ('Head', 'Neck', 'Neck', 'Neck')[i]) for i, (x, y) in enumerate(((978, 368), (1000, 390), (1018, 432), (1030, 474)))]
# joint, root, middle, tip (sx, gy), half width, gold
ROWS = [(0, (958, 366), (1002, 352), (1043, 372), 11, .75), (0, (976, 372), (1026, 371), (1071, 406), 12, .60), (1, (1002, 384), (1046, 398), (1093, 434), 13, .55),
        (1, (1013, 402), (1056, 430), (1102, 462), 14, .75), (2, (1020, 424), (1058, 460), (1096, 488), 13.5, .50), (2, (1024, 446), (1060, 482), (1092, 508), 13, 0), (3, (1026, 468), (1054, 498), (1078, 517), 11, .4)]
FL = (22, 30, 37, 42, 41, 35, 27)
for i, (j, a, b, c, w, g) in enumerate(ROWS):
    d = FL[i]
    blade_(MN[j], [(0, a[0] - 4, a[1] - 3), (0, (a[0] + b[0]) / 2 + 3, (a[1] + b[1]) / 2 - 8), (0, b[0] + 4, b[1] - 3), (0, c[0] + 4, c[1] - 4)], w * 1.25, 7, (0, .45, 1), (1, 0, 0) if i % 2 else (-1, 0, 0), 0 if i % 2 else .35, .50)      # crest
    for s in (-1, 1):
        q = [(s * 5, a[0] - 2, a[1] + 2), (s * (d * .66), (a[0] + b[0]) / 2, (a[1] + b[1]) / 2), (s * d, *b), (s * d, *c)]
        blade_(MN[j], q, w, 6, (s, -.05, .30), (0, .4, 1), g, .44)
        if 0 < i < 6:                                       # a darker layer between the big ones
            blade_(MN[j], [(s * 6, a[0] + 2, a[1] + 12), (s * (d * .70 + 4), (a[0] + b[0]) / 2 - 2, (a[1] + b[1]) / 2 + 15), (s * (d + 2), b[0] - 8, b[1] + 17), (s * (d - 3), c[0] - 22, c[1] + 13)], w * .9, 5.5, (s, -.05, .15), (0, .4, 1), .5 if i % 2 else 0, .34)
for s, b, c, g in ((0, (0, 926, 366), (0, 911, 398), .8), (1, (12, 930, 368), (15, 918, 394), 0), (-1, (-12, 930, 368), (-15, 918, 394), 0)):      # forelock
    blade_(MN[0], [(s * 5, 966, 362), (s * 9, 946, 363), (b[0], b[1] + 3, b[2] + 8), (c[0], c[1] - 2, c[2] + 6)], 8.5 if s == 0 else 8, 5, (s * .5, -.6, 1), (1, 0, 0), g, .42, start=.35)

names = ['Tail_%02d' % i for i in range(1, 5)]
TL = Curve([P(0, 1186, 524), P(0, 1216, 518), P(0, 1244, 552), P(0, 1256, 612), P(0, 1262, 680), P(0, 1262, 742)], (0, 1, .5), 10)
CUT = (0, .20, .44, .70, 1)
chain(names, 'Tail', TL, px((0, 15, 14), (.18, 21, 17), (.45, 22, 19), (.75, 14, 14), (1, 1, 1)), CUT, CT(.32), 'Body', 6)
LOCKS = [  # joint, place along the core, tip (dx, sx, gy), half width, gold
    (0, .02, (0, 1212, 496), 7, .4), (0, .04, (0, 1262, 536), 13, 0), (0, .07, (11, 1280, 552), 14, .85), (0, .07, (-14, 1274, 562), 14, .7), (0, .13, (-21, 1262, 606), 13, 0), (0, .13, (22, 1266, 600), 13, .3), (0, .12, (8, 1212, 630), 10, 0), (0, .12, (-9, 1216, 618), 10, .3),
    (1, .20, (3, 1298, 604), 13, .4), (1, .22, (10, 1295, 618), 13, .55), (1, .24, (-24, 1292, 634), 14, .7), (1, .27, (26, 1286, 650), 14, 0), (1, .27, (2, 1310, 652), 14, .55), (1, .30, (-14, 1232, 692), 12, .3), (1, .30, (15, 1230, 684), 12, 0),
    (2, .45, (13, 1306, 712), 14, .8), (2, .47, (-26, 1296, 712), 14, 0), (2, .49, (30, 1292, 722), 14, .5), (2, .51, (-7, 1310, 740), 15, .8), (2, .50, (9, 1242, 744), 12, .5), (2, .48, (-12, 1238, 736), 12, 0),
    (3, .68, (17, 1301, 764), 13, .8), (3, .68, (-19, 1288, 764), 13, .6), (3, .70, (-2, 1268, 772), 13, .4), (3, .68, (8, 1250, 764), 11, 0)]
for j, x, t, w, g in LOCKS:
    t, g = (t[0] * 1.45, t[1], t[2]), min(.95, g * 1.25)
    p, tt, u, sd = TL.at(x)
    a = (0, p.y / K + 1080, 828 - p.z / K)
    q, _, _, _ = TL.at(min(1, x + .17))
    m = (t[0] * .75, (q.y / K + 1080) * .52 + t[1] * .48 + 7, (828 - q.z / K) * .74 + t[2] * .26 - 2)
    n = (t[0] * 1.05, m[1] * .42 + t[1] * .58 + 6, m[2] * .42 + t[2] * .58)
    s = 1 if t[0] >= 0 else -1
    blade_(PARTS[names[j]], [a, m, n, t], w, 6, (s * (.55 + abs(t[0]) * .02), .62, .30), (s * .5, 1, .6), g, .38 if j % 2 else .44)

# ================================================================ eight legs
LEGS = [('Front', 0, 996, 990, 998, 25), ('MidFront', 0, 1062, 1056, 1064, 51), ('MidRear', 1, 1116, 1133, 1122, 25), ('Hind', 1, 1166, 1202, 1190, 52)]


def hoop(part, c, r, h, w, dip, col, n=8, rise=0.):
    """flat golden band that drops to a point at the front and rises behind"""
    v = []
    for k in range(n):
        a = 2 * pi * k / n
        o = V((sin(a), -cos(a), 0))
        z = -dip * max(0, 1 - 1.35 * min(k, n - k) / (n / 2)) + rise * (k == n // 2)
        e = V(c) + V((o.x * r[1], o.y * r[0], z * K))
        pt = 1.7 if k == 0 else 1
        for x, y in ((-2.5, -.5), (w * pt, -.40), (w * pt, .40), (-2.5, .5)):
            v.append(e + o * x * K + UP * h * y * K)
    part.solid(v, [[k * 4 + j, k * 4 + (j + 1) % 4, (k + 1) % n * 4 + (j + 1) % 4, (k + 1) % n * 4 + j] for k in range(n) for j in range(4)], col)


def strut(part, c, r, a0, z0, a1, z1, w=2.2, out=2.4):
    """slanted bar between two hoops"""
    q = []
    for a, z in ((a0, z0), (a1, z1)):
        o = V((sin(rad(a)), -cos(rad(a)), 0))
        q.append((V(c) + V((o.x * r[1], o.y * r[0], z * K)), o))
    d = (q[1][0] - q[0][0]).normalized()
    pts = []
    for p, o in q:
        s = d.cross(o).normalized() * w * K
        pts += [p + s - o * K * 2, p - s - o * K * 2, p + s * .7 + o * out * K, p - s * .7 + o * out * K]
    hull(part, pts, GL(.60), 3)


for name, back, hip, knee, fet, dx in LEGS:
    for s, side in SIDES:
        L = '%s_%s' % (name, side)
        grp = 'Leg_' + L
        A, KN, FE = P(s * (dx - 2 * (dx > 40)), hip, 588), P(s * dx, knee, 684), P(s * dx, fet, 772)
        U = Part(L + '_Upper', grp, A, 'Chest' if name == 'Front' else 'Body')
        seg(U, A + V((-s * .10 * (dx > 40), 0, .52)), KN, px((0, 9, 5), (.14, 24, 14), (.30, 31, 20), (.54, 25, 19.5), (.80, 16.5, 15), (.93, 18, 16.5), (1.05, 13, 12)), COAT, V((s * .03, -.06 if back else .04, 0)), n=7, p=.95)
        t = lambda x, y, g: (s * (dx + x), hip + (knee - hip) * (g - 588) / 96 + y * (.8 if back else 1), g)
        H(U, [t(8, -20, 596), t(17, -4, 606), t(19, 6, 624), t(12, -10, 660), t(4, -22, 640), t(6, 14, 640), t(10, 16, 606), t(0, 0, 590), t(0, 0, 650)], CT(.48, .03), 3)      # muscle
        LO = Part(L + '_Lower', grp, KN, U.name)
        rock(LO, KN + V((0, 0, .02)), (15.5 * K, 17.5 * K, 16 * K), COAT, 13, 4)
        seg(LO, KN, FE + V((0, 0, .02)), px((0, 14, 13), (.22, 15.5, 14), (.50, 13.5, 12.5), (.84, 19, 17), (1.02, 11.5, 11.5)), CT(.44), n=6, p=.95)
        HO = Part(L + '_Hoof', 'Hooves', FE, LO.name)
        o = lambda y, w0, w1, z, k=1.: [FE + V((x * K, (y + q) * K, 0)) * 1 + V((0, 0, z * K - FE.z)) for x, q in ((-w0 * .45, -w1), (w0 * .45, -w1), (w0, -w1 * .40), (w0, w1 * .5), (w0 * .5, w1 * .95), (-w0 * .5, w1 * .95), (-w0, w1 * .5), (-w0, -w1 * .40))]
        hull(HO, o(1, 10, 11, 62) + o(0, 12, 13, 50) + o(-1, 18.5, 21, 29) + o(-1, 18, 20, 25), CT(.46, .03), 3)
        hull(HO, o(-1, 17, 19.5, 28) + o(-4, 22, 26, 0) + o(-3.6, 21.6, 25, 5), CT(.36, .03), 3)
        GB = Part(L + '_Gold', 'Golden_Leg_Bands', KN, LO.name)
        g = KN + V((0, 0, -3 * K))
        r = (17.5, 16)
        rr = (r[0] * K, r[1] * K)
        hoop(GB, g + V((0, 0, 3.5 * K)), rr, 9.5, 3.8, 9, GL(.62), rise=5)
        hoop(GB, g + V((0, 0, -11.5 * K)), (15.8 * K, 14.6 * K), 7.5, 3.8, 9, GL(.56), rise=1)
        for a in (-1, 1):
            strut(GB, g, rr, a * 62, 1, a * 98, -10)
            strut(GB, g, rr, a * 128, 3, a * 98, -10)
        g = FE + V((0, 0, 3 * K))
        hoop(GB, g, (13.5 * K, 13.5 * K), 10.5, 3.8, 7, GL(.60), rise=-7)
        for a in (-1, 1):                                   # dark cuts that make the band look open
            d = V((a, -.05, 0)).normalized()
            panel(GB, [g + d * 17.5 * K + V((0, y * K, z * K)) for y, z in ((-4.5, -1.6), (3.5, -2.6), (2.6, 2.2))], .02, d, ('coat', Same(.02)))
        if name == 'Front':
            gem_h = g + V((0, -20.0 * K, -7 * K))
            hull(GB, [gem_h + V((x * K, y * K, z * K)) for x, y, z in ((0, 0, 6), (4, 1, 0), (-4, 1, 0), (0, 0, -7), (0, -3, 0), (0, 3, 0))], GL(.66), 2)
# ================================================================ knotwork, traced from the reference
RN = {k: Part('Runes_' + k, 'Golden_Runes', o.origin, o.name) for k, o in (('Neck', NK), ('Chest', CH), ('Body', BD), ('Head', HD))}
TIP_ = (.35, .8)


def gilt(part, targets, q, view, w, h=.036, col=None, wide=None, row=None):
    """ridge of gold over the first surface found under a line drawn in pixels. view: 'L' and 'R' (sx, gy), 'F' and 'B' (dx, gy), 'T' (dx, sx). wide: width along the line, as (place, factor)"""
    row = row or []
    for a, b in q:
        o, d = {'L': (P(200, a, b), (-1, 0, 0)), 'R': (P(-200, a, b), (1, 0, 0)), 'F': (P(a, 700, b), (0, 1, 0)), 'B': (P(a, 1500, b), (0, -1, 0)), 'T': (P(a, b, 100), (0, 0, -1))}[view]
        hit = [x for x in (ray(t, o, d) for t in targets) if x[0]]
        row.append(min(hit, key=lambda x: (x[0] - o).length) if hit else None)
    run = []
    CC = col or GL(.62)
    for r in row + [None]:
        if r and (not run or (r[0] - run[-1][0]).length < .5):
            run.append(r)
            continue
        if len(run) > 1:
            m = len(run)
            loop = (run[0][0] - run[-1][0]).length < 1e-4
            vs, fs, cs = [], [], []
            for i, (p, nn) in enumerate(run):
                nn = sum((run[max(0, min(m - 1, i + z))][1] for z in (-2, -1, 1, 2)), nn * 1.).normalized()
                t = (run[1][0] - run[-2][0]) if loop and i in (0, m - 1) else run[min(m - 1, i + 1)][0] - run[max(0, i - 1)][0]
                k = i / (m - 1)
                f = 1 if loop else TIP_[0] if i in (0, m - 1) else 1
                if wide:
                    f *= float(np.interp(k, [z[0] for z in wide], [z[1] for z in wide]))
                e = t.cross(nn).normalized() * w * K * f
                vs += [p - e - nn * .012, p + nn * h * (.6 + .4 * min(1.4, f)), p + e - nn * .012]
            for i in range(m - 1):
                for j in (0, 1):
                    a, b, c, d = i * 3 + j, i * 3 + j + 1, i * 3 + j + 4, i * 3 + j + 3
                    for f in ((a, b, c), (a, c, d)):
                        x = (vs[f[1]] - vs[f[0]]).cross(vs[f[2]] - vs[f[0]])
                        if x.length < 1e-10:
                            continue
                        if x.dot(run[i][1]) < 0:
                            f = f[::-1]
                            x = -x
                        fs.append(list(f))
                        k = CC(i, V(), x.normalized())
                        cs.append((k[0], [k[1][z] for z in f]))
            part.raw(vs, fs, cs)
        run = [r] if r else []


def curve2(q, n=3):
    return [(p.x, p.y) for p in smooth([(a, b, 0) for a, b in q], n)]


gem_ = lambda x, y, r=4.: [(x, y - r * 1.4), (x + r, y), (x, y + r * 1.4), (x - r, y), (x, y - r * 1.4)]
ring_ = lambda x, y, r: [(x + r * cos(k * pi / 4), y + r * sin(k * pi / 4)) for k in range(9)]
BANDW = ((0, .5), (.25, 1.2), (.7, 1.25), (1, .5))
for name, *_ in LEGS:                                       # cracks of gold above every knee
    for s, side in SIDES:
        L = '%s_%s' % (name, side)
        U, A, KN = PARTS[L + '_Upper'], PARTS[L + '_Upper'].origin, PARTS[L + '_Lower'].origin
        G2 = Part(L + '_Marks', 'Golden_Leg_Bands', A, U.name)
        for q, w in (([(-62, 26), (-42, 33), (-20, 40), (0, 29), (22, 37), (44, 27)], 2.2), ([(84, 27), (98, 35), (118, 30)], 2.2), ([(-20, 40), (-28, 52)], 2.0), ([(62, 38), (72, 50)], 2.8), ([(0, 29), (3, 21)], 1.9), ([(-92, 32), (-100, 48)], 2.8),
                     ([(22, 38), (14, 48)], 1.7), ([(150, 30), (178, 42), (204, 32)], 2.0), ([(178, 42), (176, 56)], 1.8), ([(24, 56), (30, 64)], 1.7)):
            rw = []
            for (a, h), (a2, h2) in zip(q, q[1:] + q[-1:]):
                for f in ((0, .5) if (a, h) != (a2, h2) else (0,)):
                    b, g = a + (a2 - a) * f, h + (h2 - h) * f
                    d = V((s * sin(rad(b)), -cos(rad(b)), 0))
                    rw.append(ray(U, KN + (A - KN) * (g / 96) + d, -d))
            if all(p for p, _ in rw):
                gilt(G2, (), (), 'L', w, .04, row=rw)
NECK = [(curve2(q, 3), w, z) for q, w, z in (
    ([(966, 371), (987, 377), (1005, 388), (1016, 402), (1024, 418)], 3.0, BANDW),
    ([(970, 376), (985, 385), (999, 391), (1004, 402), (1011, 412), (1020, 423)], 1.9, None),
    ([(990, 379), (984, 385)], 1.8, None), ([(1003, 389), (1010, 397), (1003, 404)], 1.8, None), ([(1016, 403), (1008, 409)], 1.8, None),
    ([(1005, 414), (1009, 427), (1019, 432), (1024, 443), (1021, 455), (1024, 467), (1018, 477), (1008, 484)], 2.5, None),
    ([(1000, 427), (1009, 436), (1003, 446), (1013, 453), (1003, 462), (1009, 473), (1018, 466), (1023, 458)], 2.0, None),
    ([(1018, 428), (1010, 441), (1019, 449), (1012, 461), (1020, 471), (1012, 481)], 2.0, None),
    ([(1010, 484), (992, 483), (977, 487), (979, 478), (991, 474), (1004, 476)], 2.5, None),
    ([(977, 487), (967, 496), (957, 499), (950, 509), (944, 523)], 2.8, ((0, 1), (.5, .8), (.8, 1.3), (1, .4))),
    ([(983, 480), (987, 469), (989, 476)], 1.8, None), ([(975, 492), (968, 503)], 1.8, None), ([(968, 510), (957, 518)], 2.2, None), ([(958, 508), (952, 520), (946, 530)], 2.0, None))] + \
    [(ring_(1000, 418, 7.5), 2.3, None), (gem_(983, 415, 3), 1.6, None), (gem_(986, 429, 1.8), 1.3, None), (gem_(984, 452, 2.6), 1.5, None), (gem_(980, 467, 1.8), 1.3, None), (gem_(991, 398, 1.8), 1.3, None)]
CHEST = [(curve2(q, 3), w, z) for q, w, z in (
    ([(1046, 489), (1028, 493), (1006, 503), (986, 516), (968, 531), (957, 549)], 4.6, ((0, .4), (.15, .9), (.6, 1.15), (.9, .9), (1, .4))),
    ([(1046, 500), (1031, 500), (1011, 510), (990, 525), (974, 540), (962, 553)], 2.4, None),
    ([(1024, 494), (1018, 506)], 1.8, None), ([(1002, 505), (999, 518)], 1.8, None), ([(980, 520), (979, 535)], 1.8, None),
    ([(969, 547), (968, 560), (959, 581), (953, 566), (960, 552), (969, 547)], 2.8, None), ([(955, 567), (968, 557)], 1.8, None),
    ([(1032, 500), (1037, 515), (1034, 535)], 2.2, None), ([(1026, 503), (1030, 514), (1040, 519)], 1.8, None),
    ([(1022, 511), (1016, 526), (1001, 527), (994, 536), (999, 546), (1009, 543), (1010, 535), (1003, 533)], 2.5, None), ([(1021, 514), (1028, 522), (1033, 532)], 2.0, None),
    ([(944, 545), (948, 556), (942, 566), (945, 580)], 2.0, None))] + \
    [(gem_(965, 591, 4), 1.9, None), (gem_(1000, 554, 1.8), 1.3, None), (ring_(1021, 512, 4), 1.8, None)]
BODY = [(curve2(q, 3), w, z) for q, w, z in (
    ([(1060, 499), (1078, 506), (1098, 510), (1118, 510), (1132, 507)], 2.4, BANDW), ([(1066, 504), (1077, 517), (1089, 509), (1101, 521), (1114, 511), (1124, 520)], 1.8, None), ([(1122, 508), (1124, 520), (1113, 530)], 1.8, None),
    ([(1046, 545), (1055, 550), (1054, 541)], 1.7, None), ([(1064, 541), (1068, 551), (1062, 557)], 1.7, None), ([(1127, 531), (1124, 543), (1131, 548)], 1.8, None), ([(1144, 545), (1159, 552), (1170, 546)], 1.7, None),
    ([(1056, 505), (1048, 533), (1040, 553), (1032, 567), (1036, 578), (1044, 576), (1041, 569)], 2.9, ((0, .6), (.4, 1.25), (.7, 1), (1, .5))),
    ([(1056, 506), (1067, 520), (1056, 533), (1045, 549)], 2.1, None), ([(1052, 531), (1068, 527)], 1.7, None), ([(1060, 518), (1060, 541)], 1.7, None), ([(1052, 524), (1067, 541)], 1.7, None), ([(1064, 536), (1060, 546), (1054, 543)], 1.7, None),
    ([(1065, 520), (1087, 517), (1108, 520), (1117, 528)], 2.3, None), ([(1064, 512), (1080, 530), (1100, 535), (1113, 525)], 2.2, None), ([(1070, 526), (1092, 521), (1105, 533), (1111, 552)], 2.0, None), ([(1078, 517), (1086, 527), (1098, 518)], 1.7, None),
    ([(1111, 530), (1114, 550), (1106, 561), (1110, 571), (1119, 562), (1117, 548), (1107, 553)], 2.5, None),
    ([(1112, 537), (1125, 530), (1130, 518), (1143, 513), (1160, 520), (1177, 530)], 2.6, None), ([(1132, 516), (1149, 525), (1152, 537)], 2.1, None), ([(1125, 522), (1140, 524), (1155, 518)], 1.8, None),
    ([(1140, 541), (1137, 553), (1145, 558), (1151, 548), (1145, 540), (1140, 541)], 2.3, None),
    ([(1147, 543), (1149, 565), (1145, 585), (1137, 600), (1142, 612), (1150, 617), (1142, 621)], 2.7, None), ([(1144, 568), (1136, 580), (1141, 592), (1149, 600), (1145, 611)], 2.0, None),
    ([(1152, 558), (1160, 561), (1159, 571), (1151, 574)], 2.0, None), ([(1151, 548), (1166, 537), (1181, 549)], 2.2, None),
    ([(1166, 537), (1176, 548), (1171, 561), (1179, 571), (1169, 580), (1171, 591), (1165, 603)], 2.4, None), ([(1176, 552), (1184, 563), (1180, 576)], 1.8, None))] + \
    [(gem_(1037, 589, 4), 1.8, None), (gem_(1110, 583, 4), 1.8, None), (gem_(1154, 631, 3.6), 1.8, None), (gem_(1162, 614, 2.4), 1.5, None), (gem_(1131, 566, 1.8), 1.3, None), (gem_(1082, 543, 1.8), 1.3, None), (gem_(1090, 544, 1.8), 1.3, None), (gem_(1165, 527, 1.8), 1.3, None)]
for v in 'LR':
    for l, t, k in (([([(a - 9 * max(0, min(1, (500 - b) / 20)), b) for a, b in q], w * 1.12, z) for q, w, z in NECK], (NK, CH), 'Neck'), (CHEST, (CH,), 'Chest'), (BODY, (BD, CH), 'Body')):
        for q, w, z in l:
            gilt(RN[k], t, q, v, w, .045, wide=z)
    for q, w in (([(926, 399), (932, 393), (944, 387), (951, 382), (953, 377)], 2.0), ([(931, 394), (925, 390)], 1.5), ([(920, 408), (912, 420), (907, 430)], 1.6)):
        gilt(RN['Head'], (HD,), curve2(q, 2), v, w, .03, GL(.72))
for s in (-1, 1):                                           # the collar, seen from the front
    m = lambda q: [(s * a, b) for a, b in q]
    for q, w, z in (([(42, 517), (32, 528), (17, 538), (0, 547)], 3.4, ((0, .4), (.5, 1), (1, 1.3))), ([(41, 523), (28, 541), (12, 554), (0, 570)], 3.4, ((0, .4), (.5, 1), (1, 1.3))), ([(30, 530), (27, 541)], 1.8, None), ([(17, 538), (14, 552)], 1.8, None),
                    ([(24, 560), (14, 569), (12, 578)], 2.2, None), ([(29, 555), (25, 566)], 1.8, None)):
        gilt(RN['Chest'], (CH, NK), curve2(m(q), 3), 'F', w, .06, wide=z)
    for q, w in (([(8, 385), (7, 394), (0, 401)], 1.9), ([(19, 383), (15, 392), (11, 401)], 1.7), ([(9, 402), (6, 412), (4, 424)], 1.4)):
        gilt(RN['Head'], (HD,), curve2(m(q), 2), 'F', w, .03, GL(.72))
    for q, w in (([(9, 516), (22, 511), (31, 517), (26, 529), (34, 540), (30, 552), (35, 560)], 2.4), ([(10, 520), (20, 524), (29, 520)], 2.0), ([(22, 512), (18, 522), (26, 533)], 1.8), ([(47, 522), (54, 534), (48, 547), (56, 560), (53, 574)], 2.4), ([(55, 530), (49, 540), (57, 550)], 1.8)):
        gilt(RN['Body'], (BD,), curve2(m(q), 3), 'B', w, .045)
gilt(RN['Head'], (HD,), gem_(0, 407, 4.6), 'F', 1.8, .03, GL(.72))
gilt(RN['Head'], (HD,), [(0, 413), (0, 422), (0, 432)], 'F', 1.9, .03, GL(.72))
OR = Part('Chest_Jewel', 'Golden_Ornaments', P(0, 930, 556), 'Chest')
for y0, y1, w, d in ((541, 575, 12, 7), (580, 597, 5.5, 4)):
    c, _ = ray(CH, P(0, 700, (y0 + y1) / 2 - 3), (0, 1, 0))
    a, _ = ray(CH, P(0, 700, y0), (0, 1, 0))
    b, _ = ray(CH, P(0, 700, y1), (0, 1, 0))
    v = [a + F * .02, c + V((w * K, 0, 0)), b + F * .02, c - V((w * K, 0, 0)), c + F * d * K, c - F * .1]
    OR.solid(v, [[0, 1, 4], [1, 2, 4], [2, 3, 4], [3, 0, 4], [1, 0, 5], [2, 1, 5], [3, 2, 5], [0, 3, 5]], lambda i, c, n: ('gold', Same((.92, .55, .40, .74, .3, .3, .3, .3)[i])))
TJ = Part('Tail_Jewel', 'Golden_Ornaments', P(0, 1188, 512), 'Body')
v = [P(0, 1168, 504), P(11, 1188, 513), P(0, 1206, 538), P(-11, 1188, 513), P(0, 1192, 501), P(0, 1180, 525)]
TJ.solid(v, [[0, 1, 4], [1, 2, 4], [2, 3, 4], [3, 0, 4], [1, 0, 5], [2, 1, 5], [3, 2, 5], [0, 3, 5]], lambda i, c, n: ('gold', Same((.80, .50, .72, .95, .3, .3, .3, .3)[i])))

# ================================================================ divine disc: amber glass with cracks of light, the same on both faces
HL = Part('Divine_Halo', 'Divine_Halo', P(0, 1122, 424), 'Chest')
R_ = 88 * K
HC = P(0, 1124, 416)
N_ = 32
for f in (1, -1):                                           # plate: brighter in the middle
    v = [HC + F * f * .05]
    for r in (.45, .97):
        v += [HC + F * f * .05 + V((cos(2 * pi * k / N_), 0, sin(2 * pi * k / N_))) * R_ * r for k in range(N_)]
    HL.raw(v, [[0, 1 + k, 1 + (k + 1) % N_][::f] for k in range(N_)] + [[1 + k, 1 + N_ + k, 1 + N_ + (k + 1) % N_, 1 + (k + 1) % N_][::f] for k in range(N_)],
           [('halo', [1, .55, .55][::f])] * N_ + [('halo', [.55, .1, .1, .55][::f])] * N_)
v, prof = [], ((.95, .055), (.99, .07), (1.02, .035), (1.02, -.035), (.99, -.07), (.95, -.055))
for k in range(N_):
    o = V((cos(2 * pi * k / N_), 0, sin(2 * pi * k / N_)))
    v += [HC + o * R_ * r + F * y for r, y in prof]
HL.solid(v, [[k * 6 + j, k * 6 + (j + 1) % 6, (k + 1) % N_ * 6 + (j + 1) % 6, (k + 1) % N_ * 6 + j] for k in range(N_) for j in range(6)], lambda i, c, n: ('lit', Same((.62, .42, .30, .42, .62, .3)[i % 6])))
VEINS = (([(-.19, .94), (.03, .78), (.13, .68), (.14, .46), (.09, .36)], .030), ([(.32, .90), (.26, .80), (.13, .68)], .026), ([(-.36, .22), (-.22, .33), (-.05, .37), (.09, .36), (.22, .33), (.36, .22), (.42, .05), (.36, -.12), (.31, -.21)], .042),
         ([(.88, .36), (.63, .32), (.56, .24), (.46, .19), (.42, .08)], .030), ([(.95, -.10), (.80, .01), (.64, .01), (.56, .10), (.44, .12)], .028), ([(.31, -.21), (.41, -.39), (.53, -.49), (.76, -.60)], .032), ([(.53, -.49), (.56, -.63), (.56, -.78)], .024),
         ([(.14, .46), (.21, .33)], .02), ([(-.36, .22), (-.50, .27), (-.60, .42), (-.72, .46), (-.84, .46)], .030), ([(-.60, .42), (-.58, .58), (-.66, .70)], .022),
         ([(-.36, .22), (-.41, .04), (-.33, -.12), (-.38, -.30), (-.31, -.44)], .036), ([(-.41, .04), (-.58, -.03), (-.70, .03), (-.95, -.07)], .028), ([(-.38, -.30), (-.55, -.40), (-.62, -.52), (-.80, -.55)], .028),
         ([(-.31, -.44), (-.17, -.55), (-.18, -.72), (-.10, -.94)], .030), ([(-.17, -.55), (-.02, -.52), (.10, -.40), (.31, -.21)], .024))
for ln, w in VEINS:
    for u in (1,):
        q = [V((x * u, 0, y * u)) for x, y in ln]
        rows = []
        for i, p in enumerate(q):
            t = (q[min(len(q) - 1, i + 1)] - q[max(0, i - 1)]).normalized()
            n = t.cross(F) * w * (1.25 if i == 0 else 1.) * (1 if i % 2 else .82)
            rows.append((p, n))
        for f in (1, -1):
            v = [HC + (p + n * g) * R_ + F * f * y for p, n in rows for g, y in ((1, .045), (.0, .085), (-1, .045))]
            fs = [[i * 3 + j, i * 3 + j + 1, i * 3 + j + 4, i * 3 + j + 3] for i in range(len(q) - 1) for j in (0, 1)]
            fs = [a if (v[a[1]] - v[a[0]]).cross(v[a[2]] - v[a[0]]).dot(F * f) > 0 else a[::-1] for a in fs]
            HL.raw(v, fs, [('lit', [.78, .62][k % 2:][:1] * 4) for k in range(len(fs))])
HIDE = ['Eyelids']
def fx(name, group='Divine_Effects', at=(0, 0, .2)):
    q = Part(name, group, V(at), ROOT)
    HIDE.append(name)
    return q


for j in range(14):
    star4(fx('Gold_Spark_%02d' % (j + 1)), .09 + .03 * (j % 3), ('lit', Same(.4 + .25 * (j % 3))), .4)
SIGNS_ = [[[(-.6, -1), (-.6, 1)], [(-.6, 1), (.6, .5), (-.6, 0)]], [[(0, -1), (0, 1)], [(-.6, .4), (0, 1), (.6, .4)]], [[(-.6, -1), (-.6, 1), (.6, -1), (.6, 1)]], [[(0, 1), (.7, 0), (0, -1), (-.7, 0), (0, 1)]]]
for j in range(8):
    q = fx('Rune_Fragment_%02d' % (j + 1))
    rune(q, q.origin, F, SIGNS_[j % 4], .13, .035, UP, 'lit', .02, .05, .4, .9)
for j in range(8):
    q = fx('Gold_Trail_%02d' % (j + 1))
    tube(q, Curve([q.origin - V((0, 0, .5)), q.origin + V((.05, 0, 0)), q.origin + V((0, 0, .9))], F, 4), [(0, .01, .01), (.25, .055, .055), (.6, .035, .035), (1, .005, .005)], rows_grad('lit', (1, .7, .4, .1), 5), 5)
for name, *_ in LEGS:
    for s, side in SIDES:
        q = fx('Hoof_Flash_%s_%s' % (name, side), at=(0, 0, .04))
        torus(q, q.origin, UP, .30, .035, ('lit', Same(.6)), 10, 4)
        for k in range(5):
            a = 2 * pi * k / 5
            o = V((cos(a), sin(a), 0))
            crystal(q, q.origin + o * .30, q.origin + o * .50 + V((0, 0, .28)), .05, 'lit', o.cross(UP))
q = fx('Impact_Flash', at=(0, 0, .1))
for k in range(14):
    a = 2 * pi * k / 14
    o = V((cos(a), sin(a), .35 + .5 * (k % 2))).normalized()
    feather(q, q.origin + o * .1, q.origin + o * (1.35 if k % 2 else .95), .15, .08, o.cross(V((0, 0, 1))).normalized(), 'lit', 1., .1)
rock(q, q.origin + V((0, 0, .1)), (.34, .34, .3), ('lit', Same(1)), 14, 2)
q = fx('Impact_Ring', at=(0, 0, .06))
torus(q, q.origin, UP, 1., .06, ('lit', Same(.6)), 22, 4, .04)
q = fx('Ground_Cracks', at=(0, 0, .03))
for k in range(7):
    a = 2 * pi * (k + .2) / 7
    p = [q.origin + V((cos(a + e) * r, sin(a + e) * r, 0)) for r, e in ((.12, 0), (.5, .22), (.85, -.05), (1.25, .12))]
    lock(q, p, .075, .025, 'lit', 1., .2, UP, 4, ((0, .8), (.3, 1), (.7, .6), (1, .05)))
result = build(HIDE)
