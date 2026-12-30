"""Builds the Frost Titan (Gigante de Gelo), second version: large clean stone plates, thick fists, L-shaped shoulder guards full of crystals, a beard of long facets.
1 unit = 1 stud, faces -Y. P(dx, sx, gy): pixels of the reference: dx from the middle of the FRONT view, sx across the SIDE view, gy down.
All the stone uses one gradient (navy to frost): each facet takes one shade from its base and the direction it faces, so the plates read as one material."""
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = globals().get('OUT_DIR', BL + r"\_Region5\Ice Golem"), 'Frost_Titan', 'FT_', 'Frost_Titan_Root'
PAL = {'navy': ('0c1740', '142456', '1d3270', '29438a')}
MATERIAL = {'navy': 'FT_Ice_Spear'}
GLOW = {}
GRAD = {'stone': ('FT_Ice_Main', [(0, '101d52'), (.18, '20357a'), (.36, '37529f'), (.54, '5b77bf'), (.72, '859bd6'), (.88, 'b3c3ea'), (1, 'e2eafa')], (2, 9)),
        'cry':  ('FT_Ice_Crystal', [(0, '0a50b8'), (.25, '0f7bdc'), (.5, '18a8fa'), (.72, '3cc8ff'), (.88, '74dcff'), (1, 'b0eeff')], (-.3, 1.7)),
        'cloth': ('FT_Ice_Crystal_Dark', [(0, '0c3a8c'), (.5, '1262c0'), (1, '1e94e4')], (.6, 3)),
        'beard': ('FT_Ice_Beard', [(0, '3f9fe4'), (.3, '6cbcf0'), (.55, '9ccbf2'), (.78, 'c3d4f0'), (1, 'eef3fd')], (2, 9)),
        'eye':  ('FT_Ice_Eyes_Emission', [(0, '0a90e8'), (.5, '10dcff'), (1, 'd8ffff')], (-.8, .5)),
        'fx':   ('FT_Ice_Rune_Emission', [(0, '1496f0'), (.5, '46dcff'), (1, 'f0ffff')], (-.8, .8))}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
exec(open(BL + r"\_Kit\shapes_kit.py", encoding="utf-8").read())
exec(open(BL + r"\_Kit\organic_kit.py", encoding="utf-8").read())
K = .0165
DOME = (45, 72)
SIDES = ((-1, 'R'), (1, 'L'))
F, UP = V((0, -1, 0)), V((0, 0, 1))


def P(dx, sx, gy):
    return V((dx * K, (sx - 1105) * K, (824 - gy) * K))


def px(*rows):
    return [(x, h * K, w * K) for x, h, w in rows]


def ST(base, edge=.0, j=.03):
    """stone: one shade per facet, lighter on top and in front; edge lightens the bevels"""
    def f(i, c, n):
        e = edge if max(abs(n.x), abs(n.y), abs(n.z)) < .9 else 0
        return 'stone', Same(base + .20 * n.z - .07 * n.y + e + R.uniform(-j, j))
    return f


FROST, ICE, SLATE, DEEP, NAVY = ST(.80, .07), ST(.62, .05), ST(.47, .04), ST(.30, .03), ST(.13, .03)


def H(part, pts, col, flat=5):
    hull(part, [P(*p) for p in pts], col, flat)


def st(part, c, r, col, n=14, seed=0):
    rock(part, P(*c), [q * K for q in r], col, n, seed)


def block(part, lo, hi, col, b=6, taper=None, turn=None, about=None):
    """bevelled block between two corners in pixels (dx, sx, gy); taper(x, y, g) -> moved point"""
    pts = []
    for i in (0, 1):
        for j in (0, 1):
            for k in (0, 1):
                c = [(lo, hi)[i][0], (lo, hi)[j][1], (lo, hi)[k][2]]
                for a in range(3):
                    q = list(c)
                    for o in range(3):
                        if o != a:
                            q[o] += b * (1 if (i, j, k)[o] == 0 else -1)
                    pts.append(taper(*q) if taper else q)
    p = [P(*q) for q in pts]
    if turn:
        o = P(*about)
        p = [o + turn @ (q - o) for q in p]
    hull(part, p, col, 4)


def layer(part, rows, col, n=8, front=0., ends=(True, True), turn=0.):
    """shell of stone round a limb. rows: (dx, sx, gy, half width, half depth); front lifts its front edge (pixels) and gives an arch"""
    rr = []
    for i, (x, y, g, w, d) in enumerate(rows):
        r = []
        for k in range(n):
            a = 2 * pi * (k + turn) / n
            r.append(P(x + w * sin(a), y - d * cos(a), g - front * cos(a) * (i / (len(rows) - 1))))
        rr.append(r)
    loft(part, rr, col, ends)


def boulder(part, rows, col, n=6, front=0., seed=0, wob=.07, turn=0.):
    """one big stone plate round a limb: hull of rings that are turned against each other, so the facets are large and uneven. rows as in layer"""
    q = random.Random(seed * 101 + 3)
    pts = []
    for i, (x, y, g, w, d) in enumerate(rows):
        for k in range(n):
            a = 2 * pi * (k + turn + .5 * (i % 2) + q.uniform(-.10, .10)) / n
            m = 1 + q.uniform(-wob, wob)
            pts.append(P(x + w * m * sin(a), y - d * m * cos(a), g - front * cos(a) * (1 if i < len(rows) / 2 else .6) + q.uniform(-2, 2)))
    hull(part, pts, col, 7)


def cryst(part, root, tip, w, seed=0, wide=.52, flat=.8, lo=.12, hi=.78, foot=.55, turn=0., cut=.30, name='cry'):
    """ice crystal: four broad faces and four narrow bright bevels, one shade per facet, deep blue at the foot and pale at the tip"""
    q = random.Random(seed * 31 + 5)
    root, tip = V(root), V(tip)
    d = tip - root
    L = d.length
    d.normalize()
    a = d.cross(F)
    a = a.normalized() if a.length > .15 else V((1, 0, 0))
    b = d.cross(a)
    o = [(1, -cut), (1, cut), (cut, 1), (-cut, 1), (-1, cut), (-1, -cut), (-cut, -1), (cut, -1)]
    if turn:
        o = [(x * cos(turn) - y * sin(turn), x * sin(turn) + y * cos(turn)) for x, y in o]
    v = []
    tilt = q.uniform(-.09, .09), q.uniform(-.09, .09)
    for x, k in ((0, foot), (wide, 1)):
        for u, z in o:
            v.append(root + d * L * (x + (u * tilt[0] + z * tilt[1]) * (x > 0)) + (a * u + b * z * flat) * w * k)
    v.append(tip)
    f = [[i, (i + 1) % 8, 8 + (i + 1) % 8, 8 + i] for i in range(8)] + [[8 + i, 8 + (i + 1) % 8, 16] for i in range(8)] + [list(range(8))]
    j = [q.uniform(-.09, .09) for _ in range(8)]

    def col(i, c, n):
        if i >= 16:
            return name, Same(lo)
        k = i % 8
        e = lo + (hi - lo) * (.62 if i >= 8 else .20) + .16 * n.z + .10 * n.x - .04 * n.y + j[k // 2 * 2] + (.24 if k % 2 == 0 else 0)
        return name, Same(e)
    part.solid(v, f, col)


def gem(part, c, d, w, h, depth, up=UP, name='cry', long=1., off=.18):
    """cut diamond that sits on a surface, facing d; its ridge is a little to one side, as in the reference"""
    a, b, d = around(c, d, up)
    c = V(c)
    v = [c + b * h, c + a * w, c - b * h * long, c - a * w, c + d * depth + b * h * .12 - a * w * off, c - d * depth * .8]
    f = [[0, 1, 4], [1, 2, 4], [2, 3, 4], [3, 0, 4], [1, 0, 5], [2, 1, 5], [3, 2, 5], [0, 3, 5]]
    e = [.98, .50, .22, .74, .5, .4, .2, .4]
    part.solid(v, f, lambda i, cc, n: (name, Same(e[i])))


QUILL = ((0, .42), (.30, .92), (.52, 1), (.76, .62))


def quill(part, root, tip, w, th, nrm, g, v0=0., v1=1., side=0., bend=0., shape=QUILL, jit=.04):
    """broad pointed slab with a ridge on both faces, one shade per facet"""
    root, tip = V(root), V(tip)
    d = tip - root
    L = d.length
    t = d / L
    n = V(nrm)
    n = (n - t * n.dot(t)).normalized()
    s = t.cross(n)
    v = []
    for i, (x, q) in enumerate(shape):
        c = root + d * x + s * side * sin(pi * x) * L + n * bend * sin(pi * x) * L
        v += [c + s * w * q, c + n * th * (.4 + .6 * q), c - s * w * q, c - n * th * (.4 + .6 * q)]
    v.append(tip)
    m = len(shape)
    f = [[i * 4 + k, i * 4 + (k + 1) % 4, i * 4 + 4 + (k + 1) % 4, i * 4 + 4 + k] for i in range(m - 1) for k in range(4)]
    f += [[(m - 1) * 4 + k, (m - 1) * 4 + (k + 1) % 4, m * 4] for k in range(4)] + [[0, 1, 2, 3]]
    part.solid(v, f, g if callable(g) else lambda i, c, nn: (g, Same(v0 + (v1 - v0) * (c - root).dot(t) / L + (.09 if (c - root).dot(s) * (1 if s.x > 0 else -1) > 0 else -.09) + R.uniform(-jit, jit))))


def brick(part, a, b, w, th, nrm, col):
    """thick lock of the mane: blunt slab with bevelled edges"""
    a, b = P(*a), P(*b)
    t = (b - a).normalized()
    n = V(nrm)
    n = (n - t * n.dot(t)).normalized()
    s = t.cross(n)
    L = (b - a).length
    w, th = w * K, th * K
    pts = []
    for x, k, h in ((0, .72, .8), (.62, 1.02, 1), (1, .50, .42)):
        for u in (-1, 1):
            pts += [a + t * L * x + s * w * k * u - n * th * .5, a + t * L * x + s * w * k * u + n * th * h * .25, a + t * L * x + s * w * k * u * .38 + n * th * h]
    hull(part, pts, col, 4)


EMPTIES.append(('Anim_Corpo', P(0, 1108, 590), ROOT))

# ================================================================ hips, belt and cloth
PV = Part('Pelvis', 'Body', P(0, 1108, 590), 'Anim_Corpo')
H(PV, [(a * s, b, g) for s in (-1, 1) for a, b, g in ((28, 1080, 568), (28, 1138, 568), (38, 1086, 594), (38, 1134, 594), (18, 1082, 616), (18, 1136, 616), (6, 1078, 622), (6, 1138, 622))], NAVY)
for s, _ in SIDES:                                          # belt: four thick bars that rise to the hips
    for y0, y1, k in ((1060, 1076, 1), (1156, 1140, -1)):
        H(PV, [(s * a, b, g) for a, b, g in ((6, y0, 571), (6, y0 + 3 * k, 592), (8, y1, 568), (8, y1, 590), (36, y0 + 3 * k, 556), (39, y0 + 5 * k, 582), (45, y0 + 9 * k, 557), (48, y0 + 11 * k, 578), (40, y1 + 6 * k, 553), (44, y1 + 6 * k, 580))], ICE)
    H(PV, [(s * a, b, g) for a, b, g in ((41, 1072, 557), (49, 1074, 562), (47, 1074, 579), (41, 1144, 557), (49, 1142, 562), (47, 1142, 579), (40, 1080, 553), (40, 1136, 553), (54, 1108, 561), (52, 1108, 580), (42, 1108, 586), (42, 1108, 551))], SLATE)
for y, d in ((1058, F), (1158, -F)):
    armor(PV, P(0, y, 581), d, [(0, 23 * K), (17 * K, 0), (0, -24 * K), (-17 * K, 0)], 7 * K, 6 * K, FROST, inset=.30)
    gem(PV, P(0, y, 580) + d * 6 * K, d, 10 * K, 14.5 * K, 6 * K, off=0)


def cloth(names, y, spread, rows, back):
    """strips of blue cloth, cut in an upper and a lower joint. spread: how far they hang from the legs"""
    up_, lo_ = Part(names[0], 'Body', P(0, y, 588), 'Pelvis'), Part(names[1], 'Body', P(0, y + spread * .5, 645), names[0])
    for x, w, end, z, v in rows:
        yy = lambda g: y + spread * (g - 588) / 124 + z * (1 if back else -1)
        for q, g0, g1 in ((up_, 588, 646), (lo_, 640, end)):
            for u, e in ((-1, 0), (1, .22)):                # folded along the middle: one half is lighter
                a = [(x, yy(g0) + (3 if back else -3), g0), (x + u * w, yy(g0), g0)]
                b = [(x + u * w, yy(g1 - 15), g1 - 15), (x, yy(g1) + (3 if back else -3), g1)] if q is lo_ else [(x + u * w, yy(g1), g1), (x, yy(g1) + (3 if back else -3), g1)]
                panel(q, [P(*p) for p in a + b], .08, (0, 1, .1), 'cloth', [v + e] * 4)


cloth(('Cloth_Front', 'Cloth_Front_Low'), 1064, -4, ((1, 9, 714, 4, .60), (-11.5, 6, 692, 0, .30), (13.5, 6.5, 690, 0, .36), (4, 15, 676, -5, .0)), False)
cloth(('Cloth_Back', 'Cloth_Back_Low'), 1152, 26, ((0, 10, 714, 4, .60), (-13, 6, 690, 0, .32), (13, 6, 692, 0, .30), (12, 9, 738, -5, .0), (-8, 9, 726, -5, .0)), True)

# ================================================================ waist and chest
BD = Part('Body', 'Body', P(0, 1108, 572), 'Pelvis')
layer(BD, ((0, 1108, 590, 27, 27), (0, 1108, 566, 28, 27), (0, 1108, 546, 29, 28), (0, 1110, 520, 36, 34)), NAVY, 8, turn=.5)
for g, w in ((562, 27), (546, 28)):
    for s in (-1, 1):
        H(BD, [(s * a, b, g + c) for a, b, c in ((1, 1079, -7), (1, 1079, 5), (w - 8, 1082, -7), (w - 9, 1082, 5), (w, 1096, -6), (w - 1, 1096, 4), (w * .5, 1075, -1), (3, 1090, 0))], ST(.20, .02))
CH = Part('Chest', 'Chest_Armor', P(0, 1110, 545), 'Body')
layer(CH, ((0, 1110, 552, 28, 27), (0, 1112, 534, 43, 41), (0, 1114, 506, 57, 52), (0, 1114, 472, 60, 53), (0, 1116, 438, 54, 47), (0, 1118, 416, 34, 30)), ST(.40, .02), 10, turn=.5)
for s in (-1, 1):                                           # two great petals of stone that meet at the bottom, ribs behind them
    H(CH, [(s * a, b, g) for a, b, g in ((2, 1060, 520), (3, 1066, 550), (20, 1062, 543), (42, 1070, 524), (57, 1082, 498), (58, 1086, 462), (44, 1066, 456), (24, 1055, 470), (2, 1054, 478), (26, 1052, 508), (46, 1064, 498), (30, 1090, 536), (40, 1096, 470))], SLATE)
    H(CH, [(s * a, b, g) for a, b, g in ((54, 1092, 462), (64, 1112, 470), (56, 1140, 462), (54, 1092, 506), (62, 1112, 516), (52, 1142, 508), (40, 1108, 542), (36, 1130, 540), (40, 1096, 534))], ST(.38, .03))
    H(CH, [(s * a, b, g) for a, b, g in ((3, 1166, 500), (4, 1160, 540), (28, 1156, 536), (48, 1148, 510), (52, 1146, 470), (30, 1170, 470), (4, 1174, 466), (26, 1168, 506), (30, 1130, 520))], ST(.40, .03))
    H(CH, [(s * a, b, g) for a, b, g in ((0, 1094, 408), (22, 1094, 412), (46, 1100, 426), (56, 1116, 434), (52, 1150, 446), (30, 1166, 446), (0, 1172, 434), (0, 1124, 402), (26, 1124, 406), (0, 1154, 412), (30, 1148, 418), (34, 1100, 452))], FROST)
    for a, b, w, th, n, c in (((20, 1078, 424), (54, 1078, 430), 10, 11, (s * .1, -.45, .9), FROST), ((22, 1070, 434), (57, 1068, 448), 9.5, 12, (s * .2, -.8, .5), FROST), ((22, 1064, 448), (55, 1058, 472), 11, 13, (s * .3, -.9, .2), ST(.74, .08)),
                              ((30, 1096, 414), (54, 1108, 424), 12, 9, (0, 0, 1), FROST)):      # mane
        brick(CH, (s * a[0], *a[1:]), (s * b[0], *b[1:]), w, th, n, c)
BC = Part('Back_Crystal_Control', 'Back_Crystals', P(0, 1160, 470), 'Chest')
H(BC, [(s * a, b, g) for s in (-1, 1) for a, b, g in ((14, 1160, 410), (24, 1164, 440), (22, 1166, 490), (12, 1162, 530), (0, 1160, 552), (0, 1176, 430), (0, 1180, 480), (0, 1174, 520), (0, 1160, 404), (12, 1174, 450), (11, 1176, 490))], ST(.70, .06))
gem(BC, P(0, 1172, 424), (0, 1, .35), 10 * K, 21 * K, 7 * K, long=1.1, off=0)
gem(BC, P(0, 1178, 468), (0, 1, .02), 15 * K, 29 * K, 9 * K, long=1.3, off=0)
gem(BC, P(0, 1170, 524), (0, 1, -.15), 13 * K, 18 * K, 8 * K, long=1.7, off=0)
for s in (-1, 1):
    quill(BC, P(s * 22, 1160, 474), P(s * 50, 1156, 414), 18 * K, 13 * K, (s * .35, 1, .3), 'cry', .30, .95)
    quill(BC, P(s * 20, 1160, 506), P(s * 56, 1152, 460), 15 * K, 12 * K, (s * .4, 1, .1), 'cry', .20, .85)
    quill(BC, P(s * 20, 1158, 506), P(s * 33, 1152, 538), 13 * K, 10 * K, (s * .5, 1, -.2), ST(.42, .03))
cryst(BC, P(-50, 1134, 452), P(-62, 1130, 336), 15 * K, 4, .60, .75, lo=.10)
cryst(BC, P(-42, 1140, 452), P(-48, 1148, 384), 12 * K, 5, .5, .8)
cryst(BC, P(56, 1134, 452), P(45, 1130, 348), 14 * K, 6, .55, .75, lo=.10)
cryst(BC, P(46, 1142, 450), P(56, 1156, 392), 10 * K, 7, .5, .8)

# ================================================================ head: a helmet with a sharp brow
NK = Part('Neck', 'Head', P(0, 1098, 448), 'Chest')
seg(NK, P(0, 1112, 462), P(0, 1078, 436), px((0, 27, 30), (1, 20, 21)), DEEP, up=UP, n=8)
HD = Part('Head', 'Head', P(0, 1086, 446), 'Neck')
H(HD, [(s * a, b, g) for s in (-1, 1) for a, b, g in ((0, 1056, 402), (10, 1058, 406), (24, 1062, 424), (27, 1072, 432), (24, 1094, 424), (12, 1098, 408), (0, 1102, 404), (22, 1094, 452), (17, 1068, 462), (0, 1100, 458), (0, 1078, 397))], FROST, 3)
H(HD, [(s * a, b, g) for s in (-1, 1) for a, b, g in ((21, 1053, 428), (21, 1054, 450), (5, 1048, 432), (5, 1049, 464), (13, 1051, 466), (17, 1070, 440))], NAVY, 3)      # dark hollow of the eyes and mouth
for s in (-1, 1):
    H(HD, [(s * a, b, g) for a, b, g in ((0, 1036, 440), (0, 1046, 414), (12, 1048, 416), (29, 1056, 419), (30, 1059, 427), (15, 1043, 434), (4, 1037, 446), (0, 1058, 440), (26, 1070, 422), (8, 1044, 424))], ST(.86, .06), 3)      # brow
    H(HD, [(s * a, b, g) for a, b, g in ((0, 1034, 434), (7, 1039, 439), (10, 1043, 447), (6, 1040, 454), (0, 1032, 449), (0, 1036, 461), (0, 1052, 446), (9, 1052, 446))], ST(.88 if s > 0 else .70), 3)      # nose guard
    H(HD, [(s * a, b, g) for a, b, g in ((25, 1053, 428), (30, 1059, 427), (28, 1058, 448), (18, 1048, 462), (10, 1043, 474), (8, 1043, 464), (13, 1045, 453), (22, 1050, 447), (27, 1070, 446), (17, 1062, 466))], ST(.78, .06), 3)      # cheek guard
gem(HD, P(0, 1047, 413), (0, -1, .45), 8.5 * K, 15 * K, 8 * K, off=0)
EY, LD = Part('Eyes', 'Head', HD.origin, 'Head'), Part('Eyelids', 'Head', HD.origin, 'Head')
EYE = ((-8.2, -4.4), (-4.4, .2), (0, 2.6), (4.6, 4.4), (7.8, 4.6), (7.2, .4), (4, -3.0), (-.6, -4.8), (-5, -5.4))      # (outwards, up)
for s in (-1, 1):
    c, d = P(s * 13.5, 1049, 441), V((s * .20, -1, 0)).normalized()
    out = lambda k, u=0, v=0: [((x * k + u) * K * s, (y * k + v) * K) for x, y in EYE][::s]
    flatdisc(EY, c, d, out(1.14), .02, .05, ('eye', Same(.05)))
    flatdisc(EY, c, d, out(.86), .035, .03, ('eye', Same(.45)), dome=.01)
    flatdisc(EY, c, d, out(.50, .6, .3), .050, .03, ('eye', Same(1)), dome=.01)
    flatdisc(LD, c, d, out(1.12), .07, .02, ST(.70), dome=.02)
for s, side in SIDES:                                       # horns: four blocks that close over the head
    HN = Part('Horn_' + side, 'Horns', P(s * 17, 1078, 418), 'Head')
    q = Curve([P(s * a, b, g) for a, b, g in ((14, 1072, 426), (29, 1080, 416), (39, 1086, 398), (35, 1082, 381), (24, 1072, 371), (13, 1060, 372), (9, 1056, 384))], (0, -1, 0), 6)
    cut = (0, .25, .47, .70, 1)
    r = lambda x: 12.5 - 5.0 * x
    for i in range(4):
        a, b = cut[i], cut[i + 1]
        c = SLATE if i % 2 else ST(.40, .06)
        if i < 3:
            tube(HN, q, px((a - .03, r(a) * .84, r(a) * .84), (a + .02, r(a) * 1.08, r(a) * 1.08), (b - .02, r(b) * 1.05, r(b) * 1.05), (b + .02, r(b) * .8, r(b) * .8)), c, 6, turn=.5)
        else:
            tube(HN, q, px((a - .03, r(a) * .84, r(a) * .84), (a + .02, r(a) * 1.08, r(a) * 1.08), (.84, 6.2, 6.6), (1.02, .5, .5)), c, 6, turn=.5)
# beard: one full mass, wide in the middle and pointed below, covered by big plates that overlap


def tuft(part, out, ridge, y, h, v0, v1, back=11, bow=.009, jit=.03):
    """plate of the beard. out: outline (dx, gy); ridge: two points of its crest; y: how far forward; h: height of the crest; v0, v1: shades at the top and at the tip"""
    d = lambda x: y + bow * x * x
    n = len(out)
    g0, g1 = min(q[1] for q in out), max(q[1] for q in out)
    v = [P(x, d(x), g) for x, g in out] + [P(x, d(x) - h, g) for x, g in ridge] + [P(x * .94, d(x) + back, g - 1) for x, g in out]
    f = [[n + 2 + k for k in range(n)]] + [[k, (k + 1) % n, n + 2 + (k + 1) % n, n + 2 + k] for k in range(n)]
    near = [0 if (V(q) - V(ridge[0])).length < (V(q) - V(ridge[1])).length else 1 for q in out]
    for k in range(n):
        m = (k + 1) % n
        f.append([k, m, n + near[k]])
        if near[k] != near[m]:
            f.append([m, n + near[m], n + near[k]])

    def col(i, c, nn):
        x = (824 - c.z / K - g0) / (g1 - g0)
        return 'beard', Same(v0 + (v1 - v0) * x + .22 * nn.x + .16 * nn.z + R.uniform(-jit, jit))
    part.solid(v, f, col)


BP = {'Beard_Center': Part('Beard_Center', 'Head', P(0, 1052, 460), 'Head')}
H(BP['Beard_Center'], [(s * a, b, g) for s in (-1, 1) for a, b, g in ((14, 1056, 452), (30, 1064, 484), (20, 1062, 520), (0, 1058, 542), (0, 1046, 468), (14, 1048, 488), (0, 1044, 518))], lambda i, c, n: ('beard', Same(.02 + R.uniform(-.02, .03))))
for s, side in SIDES:
    q = BP[side] = Part('Beard_' + side, 'Head', P(s * 13, 1052, 460), 'Head')
    m = lambda *a: [(s * x, g) for x, g in a]
    tuft(q, m((22, 458), (35, 464), (46, 486), (43, 508), (35, 525), (26, 504)), m((34, 474), (37, 496)), 1048, 6, .50, .02)
    tuft(q, m((12, 452), (26, 458), (37, 484), (34, 512), (22, 541), (9, 516), (7, 480)), m((23, 470), (23, 503)), 1043, 8, .84, .14)
tuft(BP['Beard_Center'], [(0, 468), (-15, 486), (-20, 510), (-1, 558), (19, 510), (16, 486)], [(0, 486), (-1, 518)], 1036, 9, .90, .24)
for s, side in SIDES:                                       # moustache: two pale plates that open under the nose
    tuft(BP[side], [(s * x, g) for x, g in ((2, 461), (10, 455), (21, 459), (32, 477), (30, 501), (13, 488))], [(s * 13, 465), (s * 21, 482)], 1035, 7, 1.0, .70)

# ================================================================ shoulders: a wall by the neck and a shelf, one L of frosted stone, with crystals growing in the corner
for s, side in SIDES:
    SH = Part('Shoulder_' + side, 'Shoulder_Armor', P(s * 66, 1110, 478), 'Chest')
    m = lambda q: [(s * a, b, g) for a, b, g in q]
    H(SH, m(((52, 1082, 470), (92, 1082, 482), (92, 1142, 482), (52, 1142, 470), (56, 1086, 512), (98, 1088, 516), (98, 1136, 516), (56, 1138, 512))), DEEP)
    H(SH, m(((55, 1072, 446), (60, 1066, 452), (60, 1076, 434), (70, 1078, 430), (82, 1080, 436), (84, 1070, 446), (82, 1070, 496), (58, 1070, 496), (55, 1072, 498),
             (55, 1150, 446), (60, 1156, 452), (60, 1146, 434), (70, 1144, 430), (82, 1142, 436), (84, 1152, 446), (82, 1152, 496), (58, 1152, 496), (55, 1150, 498), (66, 1111, 427), (78, 1111, 430))), FROST)
    H(SH, m(((56, 1066, 484), (58, 1062, 490), (58, 1064, 502), (62, 1070, 508), (112, 1066, 485), (117, 1072, 489), (114, 1070, 504), (108, 1076, 510), (122, 1086, 480), (122, 1088, 498), (112, 1090, 510),
             (56, 1156, 484), (58, 1160, 490), (58, 1158, 502), (62, 1152, 508), (112, 1156, 485), (117, 1150, 489), (114, 1152, 504), (108, 1146, 510), (122, 1136, 480), (122, 1134, 498), (112, 1132, 510), (84, 1062, 486), (84, 1160, 486))), ST(.76, .08))
    H(SH, m(((84, 1160, 462), (106, 1156, 470), (112, 1150, 488), (84, 1160, 490), (84, 1146, 462), (104, 1142, 470), (108, 1140, 488), (84, 1140, 490))), ST(.66, .06))      # low wall behind
    H(SH, m(((83, 1076, 456), (83, 1146, 454), (83, 1074, 488), (83, 1150, 488), (106, 1080, 486), (106, 1144, 486), (96, 1088, 470), (96, 1138, 468))), lambda i, c, n: ('cry', Same(.10 + .12 * n.z + R.uniform(-.04, .04))))      # deep ice in the corner
    SC = Part('Shoulder_Crystal_Control_' + side, 'Ice_Crystals', P(s * 92, 1112, 486), SH.name)
    if s > 0:
        rows = (((90, 1120, 482), (101, 1140, 382), 21, .62), ((92, 1144, 480), (104, 1166, 400), 14, .55), ((97, 1084, 490), (99, 1072, 447), 14, .55), ((106, 1130, 488), (124, 1150, 452), 11, .5), ((88, 1096, 480), (88, 1092, 430), 10, .55))
    else:
        rows = (((88, 1118, 482), (99, 1134, 410), 18, .55), ((90, 1142, 480), (94, 1166, 392), 17, .6), ((97, 1084, 490), (104, 1070, 454), 12, .55), ((104, 1118, 488), (124, 1112, 460), 10, .5), ((86, 1096, 480), (84, 1094, 436), 10, .55))
    for i, (a, b, w, x) in enumerate(rows):
        cryst(SC, P(s * a[0], *a[1:]), P(s * b[0], *b[1:]), w * K, 10 + i + 7 * (s > 0), x, .85)
    quill(SC, P(s * 88, 1152, 474), P(s * 96, 1184, 494), 15 * K, 11 * K, (s * .5, .5, .8), 'cry', .25, .75)

# ================================================================ arms
ARM = {'R': ((-74, 1112, 488), (-93, 1112, 546), (-119, 1048, 541)), 'L': ((74, 1112, 488), (101, 1118, 545), (124, 1098, 596))}
for s, side in SIDES:
    A, B, C = ARM[side]
    g_ = 'Arm_' + ('Left' if s > 0 else 'Right')
    U = Part('UpperArm_' + side, g_, P(*A), 'Shoulder_' + side)
    seg(U, P(*A), P(*B), px((0, 24, 23), (.35, 28, 27), (.75, 25, 23), (1, 18, 17)), ST(.24, .03), n=7, p=.9)
    st(U, (A[0] * .5 + B[0] * .5 + s * 7, A[1] - 7, 514), (20, 25, 21), ST(.36, .03), 13, 7)
    E = Part('Elbow_' + side, g_, P(*B), U.name)
    st(E, B, (19, 21, 19), NAVY, 14, 2)
    L = Part('Forearm_' + side, g_, P(*B), U.name)
    if s > 0:                                               # a flared gauntlet: light on top, crystals on the outer side
        seg(L, P(*B), P(127, 1096, 604), px((-.04, 24, 22), (.25, 36, 31), (.62, 41, 34), (.86, 38, 31), (.96, 28, 24)), ST(.46, .04), n=8, p=.85)
        H(L, [(a, b, g) for a, b, g in ((90, 1080, 540), (98, 1074, 531), (116, 1078, 529), (124, 1088, 534), (124, 1132, 534), (116, 1142, 530), (98, 1142, 532), (90, 1134, 542), (104, 1062, 556), (134, 1066, 562), (150, 1078, 572), (150, 1130, 572), (134, 1144, 564),
                                        (106, 1056, 584), (112, 1058, 594), (158, 1068, 594), (162, 1076, 600), (162, 1126, 600), (158, 1136, 596), (112, 1150, 596), (106, 1146, 586), (140, 1054, 588), (130, 1070, 604), (154, 1078, 606), (154, 1126, 606), (128, 1140, 604))], ST(.74, .08))
        for i, (a, b, w, x) in enumerate((((132, 1104, 582), (150, 1104, 526), 21, .50), ((116, 1108, 552), (126, 1100, 512), 11, .5), ((134, 1130, 584), (158, 1170, 556), 14, .55), ((122, 1132, 566), (134, 1150, 528), 11, .5))):
            cryst(L, P(*a), P(*b), w * K, 30 + i, x, .9)
        quill(L, P(100, 1112, 590), P(68, 1118, 546), 15 * K, 10 * K, (.2, -1, .2), 'cry', .10, .55)
    else:
        seg(L, P(*B), P(*C), px((-.10, 24, 22), (.25, 36, 31), (.60, 39, 33), (.86, 32, 28), (1, 24, 22)), ST(.44, .04), up=UP, n=8, p=.85)
        H(L, [(a, b, g) for a, b, g in ((-108, 1112, 512), (-124, 1108, 522), (-94, 1104, 512), (-92, 1074, 512), (-104, 1060, 505), (-128, 1062, 508), (-144, 1064, 524), (-146, 1066, 556), (-134, 1068, 576), (-132, 1104, 560), (-144, 1088, 536))], ST(.64, .08))
        for i, (a, b, w, x) in enumerate((((-122, 1088, 544), (-160, 1104, 512), 17, .5), ((-106, 1092, 526), (-112, 1116, 480), 11, .5), ((-116, 1094, 560), (-136, 1132, 572), 13, .5))):
            cryst(L, P(*a), P(*b), w * K, 40 + i, x, .9)
        quill(L, P(-96, 1066, 556), P(-66, 1078, 572), 14 * K, 11 * K, (.2, -1, .2), 'cry', .15, .60)
    HA = Part('Hand_' + side, g_, P(*C), L.name)
    if s > 0:                                               # hanging fist: two huge fingers and a thumb
        H(HA, [(a, b, g) for a, b, g in ((108, 1074, 592), (148, 1070, 592), (150, 1128, 592), (108, 1126, 592), (104, 1078, 606), (104, 1120, 606), (112, 1078, 624), (150, 1070, 624), (152, 1130, 624), (112, 1124, 624), (128, 1064, 606))], ST(.24, .02))
        FI, FT_, TH = Part('Fingers_L', g_, P(144, 1100, 618), HA.name), Part('FingerTips_L', g_, P(152, 1100, 640), 'Fingers_L'), Part('Thumb_L', g_, P(106, 1078, 604), HA.name)
        for k in range(2):
            y, w = 1083 + 34 * k, 16.4
            f1, f2 = ((122, 600), (146, 597), (160, 610), (165, 632), (163, 640), (140, 646), (130, 630)), ((165, 633), (161, 654), (148, 668), (130, 674), (116, 670), (113, 658), (130, 652), (140, 638))
            H(FI, [(a, y + u * w, g) for u in (-.72, .72) for a, g in f1] + [(128 + (a - 128) * .90, y + u * w, 618 + (g - 618) * .84) for u in (-1, 1) for a, g in f1], ST(.68 - .05 * k, .07), 3)
            H(FT_, [(a, y + u * w * .96, g) for u in (-.72, .72) for a, g in f2] + [(142 + (a - 142) * .88, y + u * w * .96, 654 + (g - 654) * .84) for u in (-1, 1) for a, g in f2], ST(.40, .05), 3)
        H(TH, [(a, b, g) for a, b, g in ((92, 1054, 598), (110, 1052, 596), (116, 1058, 616), (108, 1056, 638), (94, 1056, 638), (87, 1060, 618), (92, 1078, 598), (112, 1078, 596), (116, 1080, 618), (106, 1076, 640), (92, 1076, 634), (86, 1072, 612), (100, 1050, 616))], ST(.50, .05), 3)
    else:                                                   # fist closed round the shaft
        H(HA, [(a, b, g) for a, b, g in ((-146, 1050, 510), (-104, 1050, 510), (-148, 1050, 570), (-104, 1050, 570), (-158, 1022, 508), (-112, 1024, 504), (-158, 1022, 570), (-112, 1024, 572), (-162, 1030, 540), (-98, 1036, 540))], ST(.26, .03))
        FI, TH = Part('Fingers_R', g_, P(-142, 1024, 540), HA.name), Part('Thumb_R', g_, P(-108, 1036, 520), HA.name)
        for k, (g, h, z) in enumerate(((521, 15, 0), (552, 16, 3))):
            c = ST(.54 - .08 * k, .07)
            H(FI, [(a, b, g + u * h * v) for u in (-1, 1) for v, q in ((1, .55), (.45, 1)) for a, b in ((-138 - 3 * q, 1036), (-155 - 9 * q, 1028), (-155 - 10 * q + z, 1006), (-148 - 4 * q, 995), (-138, 1003))], c, 3)
            H(FI, [(a, b, g + u * h * v) for u in (-1, 1) for v, q in ((1, .55), (.45, 1)) for a, b in ((-154 - 3 * q, 1003), (-149 - 3 * q, 990 - 6 * q), (-131, 982 - 7 * q), (-114 + 2 * q, 987 - 5 * q), (-108 + 3 * q, 998), (-114, 1003), (-140, 1003))], c, 3)
        H(TH, [(a, b, g) for g, q in ((503, 0), (511, 1), (530, 1), (539, 0)) for a, b in ((-104 + 3 * q, 1044), (-90 + 5 * q, 1034), (-90 + 5 * q, 1004), (-97 + 3 * q, 986 - 4 * q), (-107, 981 - 4 * q), (-114, 990), (-112, 1010))], ST(.62, .07), 3)

# ================================================================ spear
X, Y = -127, 1012
T = lambda a, g, b=0: P(X + a, Y + b, g)
GR = Part('Spear_Grip', 'Ice_Spear', T(0, 538), 'Hand_R')
drum(GR, T(0, 500), V((.10, 0, 1)), 11.5 * K, 9 * K, ICE, 6, .25)
drum(GR, T(0, 540), UP, 8.6 * K, 74 * K, NAVY, 6, .05)
SP = Part('Ice_Spear', 'Ice_Spear', T(0, 538), 'Spear_Grip')
seg(SP, T(0, 772), T(0, 440), px((0, 8.2, 8.2), (1, 8.2, 8.2)), ST(.15, .0), n=6)
for g, r, h, t in ((613, 11, 11, .28), (630, 11.5, 13, -.24), (698, 11.5, 12, .26), (712, 11, 9, -.2), (461, 11.5, 9, 0), (450, 9.6, 14, 0)):      # bandages of frost, a little askew
    drum(SP, T(0, g), V((t, -t * .6, 1)), r * K, h * K, ICE, 6, .25)
H(SP, [(X + a, Y + b, g) for a, b, g in ((-11, 0, 760), (11, 0, 760), (0, -11, 760), (0, 11, 760), (-10, -10, 778), (10, -10, 778), (10, 10, 778), (-10, 10, 778), (-15, 0, 788), (15, 0, 788), (0, 15, 788), (0, -15, 788), (0, 0, 824), (5, 0, 820), (-5, 0, 820))], ST(.58, .06), 2)
for i, (a, b) in enumerate(((V((1, 0, 0)), V((0, 1, 0))), (V((-1, 0, 0)), V((0, 1, 0))), (V((0, 1, 0)), V((1, 0, 0))), (V((0, -1, 0)), V((1, 0, 0))))):      # crown: four arms that rise like a V, each with a lighter crest
    k = 1 if i < 2 else .82
    q = lambda x, g, w: [T(0, g) + a * x * k * K + b * w * u * K for u in (-1, 1)]
    hull(SP, sum([q(*e) for e in ((0, 446, 8), (10, 442, 8), (30, 426, 6), (31, 412, 5), (24, 409, 5), (8, 424, 8), (0, 428, 8))], []), ST(.46, .06), 3)
    hull(SP, sum([q(*e) for e in ((2, 434, 9.5), (12, 428, 9), (27, 415, 6.5), (27, 401, 2), (19, 409, 5), (6, 419, 9), (2, 422, 9.5))], []), ST(.80, .08), 3)
SX = Part('Spear_Crystal', 'Ice_Spear', T(0, 426), 'Ice_Spear')
q = T(0, 432), T(0, 378), T(0, 287)
o = [(1, -.40), (1, .40), (.40, 1), (-.40, 1), (-1, .40), (-1, -.40), (-.40, -1), (.40, -1)]
v = [q[0] + V((a, b, 0)) * 4 * K for a, b in o] + [q[1] + V((a * 23 * K, b * 17 * K, (3 if j % 4 in (2, 3) else -2) * K)) for j, (a, b) in enumerate(o)] + [q[2]]
SX.solid(v, [[i, (i + 1) % 8, 8 + (i + 1) % 8, 8 + i] for i in range(8)] + [[8 + i, 8 + (i + 1) % 8, 16] for i in range(8)] + [list(range(8))],
         lambda i, c, n: ('cry', Same((.10 if i % 2 == 0 else .58) + (.05 if n.x > 0 else 0)) if i < 8 else Same((.42 if i % 2 == 0 else .92) + (.05 if n.x > 0 else 0)) if i < 16 else Same(0)))

# ================================================================ legs: thigh in two plates, dark knee, shin and a wide plate over the foot
LEGS = {'R': ((-33, 1106, 594), (-62, 1084, 672), (-78, 1106, 770)), 'L': ((33, 1110, 594), (72, 1092, 672), (92, 1116, 770))}
for s, side in SIDES:
    A, B, C = LEGS[side]
    grp = 'Leg_' + ('Left' if s > 0 else 'Right')
    lr = lambda t, dx=0, dy=0, dz=0, a=A, b=B: (a[0] + (b[0] - a[0]) * t + s * dx, a[1] + (b[1] - a[1]) * t + dy, a[2] + (b[2] - a[2]) * t + dz)
    TG = Part('Thigh_' + side, grp, P(*A), 'Pelvis')
    a, b = P(*lr(-.12, 2)), P(*lr(1.02, 0))
    seg(TG, a, b, px((0, 22, 20), (.4, 27, 24), (1, 20, 18)), ST(.20, .02), n=8, p=.9)
    th = lambda t, w, d, x=0, y=0: (*lr(t, x, y), w, d)
    boulder(TG, (th(.04, 22, 24), th(.18, 34, 34, 3, -2), th(.42, 36, 36, 5, -4), th(.56, 27, 27, 4, -2)), ICE, 6, 3, 11 + s)
    boulder(TG, (th(.40, 27, 28, 3), th(.54, 36, 36, 5, -4), th(.76, 34, 34, 3, -3), th(.93, 22, 24)), ST(.57, .06), 6, 3, 21 + s, turn=.3)
    KN = Part('Knee_' + side, grp, P(*B), TG.name)
    st(KN, (B[0], B[1], B[2] + 1), (23, 24, 19), ST(.24, .03), 14, 4)
    LL = Part('LowerLeg_' + side, grp, P(*B), TG.name)
    lo = lambda t, dx=0, dy=0, dz=0: lr(t, dx, dy, dz, B, C)
    x0, y0, x1, y1 = B[0], B[1], C[0], C[1]
    e = lambda t, w, d, dy=0: (x0 + (x1 - x0) * t, y0 + (y1 - y0) * t + dy, 672 + 98 * t, w, d)
    boulder(LL, (e(.05, 20, 20), e(.20, 32, 32), e(.50, 37, 39, 2), e(.80, 28, 30, 3)), ST(.51, .06), 6, 2, 31 + s)
    boulder(LL, (e(.58, 29, 32, 2), e(.74, 39, 42, 2), e(1.02, 45, 50, 1), e(1.17, 38, 42, 1)), ST(.58, .06), 7, 10, 41 + s, wob=.04)
    gem(LL, P(*lo(.10, 15, -31)), (s * .50, -1, .1), 19 * K, 27 * K, 13 * K, long=1.35, off=.25 * s)
    cryst(LL, P(*lo(.30, 26, 2)), P(*lo(-.10, 34, -4)), 10 * K, 70 + s, .5, .8)
    for i, (a, b, w) in enumerate(((lo(.62, 0, 28), lo(.0, 0, 36), 19), (lo(1.0, 22, 26), lo(.44, 32, 34), 15), (lo(1.05, -20, 28), lo(.60, -26, 36), 13), (lo(1.0, 2, 38), lo(.56, 2, 44), 13))):      # ice that climbs the calf
        cryst(LL, P(*a), P(*b), w * K, 74 + 3 * i + s, .52, .75, lo=.18, hi=.80, foot=.8)
    FO = Part('Foot_' + side, grp, P(*C), LL.name)
    w = V((s * .20, -1, 0)).normalized()                    # the toes point a little outwards
    u = V((-w.y, w.x, 0)) * (1 if s > 0 else 1)
    o = V((P(*C).x, P(*C).y, 0))

    def arch(rows, col):
        """vault of stone that stands on the ground. rows: (forward, half width, height)"""
        hull(FO, [o + w * f * K + u * x * k * K + V((0, 0, z * h * K)) for f, k, h in rows for x, z in ((-1, 0), (-.86, .62), (-.34, 1), (.30, 1), (.82, .66), (1, 0))], col, 6)
    arch(((-58, 32, 26), (-46, 41, 44), (4, 45, 54), (12, 36, 42)), ST(.34, .04))
    arch(((-6, 40, 48), (4, 50, 52), (32, 49, 41), (39, 40, 30)), ST(.54, .06))
    arch(((18, 34, 34), (36, 40, 36), (66, 32, 15), (78, 21, 3)), ST(.38, .05))
    cryst(FO, o - w * 46 * K + V((0, 0, .06)), o - w * 56 * K + V((0, 0, 62 * K)), 18 * K, 84 + s, .5, .7, lo=.3, hi=.85, foot=.95)

# ================================================================ floating crystals and effects
for j, (a, b, g, r) in enumerate(((88, 1130, 352, 1.), (143, 1100, 491, .85), (137, 1090, 722, .95), (-150, 1130, 440, .9), (-150, 1150, 660, .85), (60, 1210, 545, 1.1))):
    q = Part('Float_%d' % (j + 1), 'Ice_Effects', P(a, b, g), 'Anim_Corpo')
    gem(q, q.origin, (.3, -1, .1), 8 * r * K, 17 * r * K, 7 * r * K)
HIDE = ['Eyelids']
for j in range(18):
    q = Part('Ice_Shard_%02d' % (j + 1), 'Ice_Effects', V((0, 0, .2)), ROOT)
    r = (.13, .19, .10)[j % 3]
    if j % 3 == 2:
        rock(q, q.origin, (r, r * .8, r * 1.1), FROST, 8, j)
    else:
        gem(q, q.origin, (.3, -1, .1), r * .6, r * 1.2, r * .5)
    HIDE.append(q.name)
q = Part('Ice_Burst', 'Ice_Effects', V((0, 0, 0)), ROOT)       # crown of ice out of the ground
for k in range(9):
    a = 2 * pi * (k + .3) / 9
    o = V((cos(a), sin(a), 0))
    cryst(q, o * .22, o * R.uniform(.55, .85) + V((0, 0, R.uniform(.5, .95))), .14, 100 + k, .5, .9, lo=.35, hi=1.)
q2 = Part('Ice_Ring', 'Ice_Effects', V((0, 0, 0)), ROOT)
torus(q2, q2.origin, UP, 1., .05, ('fx', Same(.6)), 20, 4, .03)
q3 = Part('Impact_Flash', 'Ice_Effects', V((0, 0, 0)), ROOT)
for k in range(12):
    a = 2 * pi * k / 12
    o = V((cos(a), 0, sin(a)))
    feather(q3, o * .05, o * (1.15 if k % 3 == 0 else .7) + V((0, -.15 + .35 * (k % 2), 0)), .14, .08, (0, 1, 0), 'fx', 1.05, .35)
rock(q3, q3.origin, (.26, .22, .26), ('fx', Same(1)), 12, 2)
q4 = Part('Impact_Ring', 'Ice_Effects', V((0, 0, 0)), ROOT)
torus(q4, q4.origin, (0, 1, 0), 1., .06, ('fx', Same(.55)), 20, 4, .03)
q5 = Part('Thrust_Trail', 'Ice_Effects', V((0, 0, 0)), ROOT)
for k in range(4):
    a = pi / 4 + k * pi / 2
    o = V((cos(a) * .30, 0, sin(a) * .30))
    tube(q5, Curve([o, o * 1.1 + V((0, 1.4, 0)), o * .9 + V((0, 3.0, 0))], UP, 4), [(0, .03, .03), (.3, .06, .06), (1, .008, .008)], rows_grad('fx', (1, .5, .1), 5), 5)
HIDE += [x.name for x in (q, q2, q3, q4, q5)]

# ================================================================ short legs and arms: the parts above are drawn in the proportions of the reference, then the limbs are cut here
LEG_CUT, UPPER_CUT, FORE_CUT, FOOT_CUT = .76, .80, .86, .93
Z0, Z1 = 54 * K, 230 * K                                    # ankle and hip


def lower(z):
    """height after the legs are cut"""
    return z if z < Z0 else Z0 + (min(z, Z1) - Z0) * LEG_CUT + max(0, z - Z1)


DOWN = V((0, 0, lower(Z1) - Z1))


def bone(a, b, k):
    """shortens along a bone; returns the change and how far its end moves"""
    d = (b - a).normalized()
    return (lambda q: q + d * (q - a).dot(d) * (k - 1)), (b - a) * (k - 1)


def move(names, f, o=None):
    for n in names:
        q = PARTS[n]
        q.v = [f(x) for x in q.v]
        q.origin = (o or f)(q.origin)


done = set()
for s, side in SIDES:
    a, b, c = (P(*q) for q in ARM[side])
    f, e = bone(a, b, UPPER_CUT)
    g, w = bone(b, c, FORE_CUT)
    move(['UpperArm_' + side], lambda q: f(q) + DOWN)
    move(['Elbow_' + side], lambda q: q + e + DOWN)
    move(['Forearm_' + side], lambda q: g(q) + e + DOWN)
    hand = [n for n in ('Hand_' + side, 'Fingers_' + side, 'FingerTips_' + side, 'Thumb_' + side) if n in PARTS]
    move(hand, lambda q: q + e + w + DOWN)
    done |= {'UpperArm_' + side, 'Elbow_' + side, 'Forearm_' + side, *hand}
    if side == 'R':                                         # the spear follows the hand; only the shaft under it gets shorter
        m = e + w + DOWN
        z0, z1 = 84 * K, 286 * K

        def shaft_(q):
            z = q.z if q.z < z0 else z0 + (min(q.z, z1) - z0) * (z1 - z0 + m.z) / (z1 - z0) + max(0, q.z - z1)
            return V((q.x + m.x, q.y + m.y, z))
        move(['Spear_Grip', 'Ice_Spear', 'Spear_Crystal'], shaft_)
        done |= {'Spear_Grip', 'Ice_Spear', 'Spear_Crystal'}
    ft = P(*LEGS[side][2])
    move(['Foot_' + side], lambda q: V((ft.x + (q.x - ft.x) * FOOT_CUT, ft.y + (q.y - ft.y) * FOOT_CUT, q.z)), lambda q: q)
    done.add('Foot_' + side)
for n, q in PARTS.items():
    if n in done or n in HIDE:
        continue
    if n.startswith('Float_') or q.group in ('Head', 'Horns', 'Chest_Armor', 'Back_Crystals', 'Shoulder_Armor', 'Ice_Crystals'):
        o = q.origin
        m = V((0, 0, lower(o.z) - o.z))
        move([n], lambda x: x + m)
    else:
        move([n], lambda x: V((x.x, x.y, lower(x.z))))
EMPTIES[:] = [(n, V((V(a).x, V(a).y, lower(V(a).z))), b) for n, a, b in EMPTIES]
result = build(HIDE)
