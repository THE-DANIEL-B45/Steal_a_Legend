"""Builds the Yuki-Onna: a small snow spirit in a long white kimono, clasped hands, long wavy black hair with snow on it.
1 unit = 1 stud, faces -Y, +X is the right side of the front view (its left).
P(dx, sx, gy): pixels of the reference: dx from the middle of the FRONT view, sx across the SIDE view, gy down."""
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = BL + r"\_Region7\Yuki-Onna", 'Yuki_Onna', 'YukiOnna_', 'YukiOnna_Root'
PAL = {
    'skin':  ('958faa', 'b4afc6', 'cbc7d9', 'dcd9e6'),
    'hair':  ('17161f', '22212b', '302f3c', '45435a'),
    'snow':  ('98a4c2', 'b6c1da', 'cdd7e9', 'e2e9f5'),
    'robe':  ('7f8297', 'a0a3b5', 'bbbdcb', 'd1d3de'),
    'shade': ('5f6682', '7b829d', '949ab2', 'abb0c5'),
    'eyew':  ('a4a8bc', 'bcc0d2', 'd2d5e2', 'f4f5fa'),
    'iris':  ('41475c', '5a6078', '757c96', '9aa1b8'),
    'ink':   ('0e0d14', '1a1922', '2a2834', '3c3a4a'),
    'lid':   ('6f6884', '8d86a0', 'a59fb8', 'bab5ca'),
    'flake': ('dfe6f4', 'eef2fa', 'f8faff', 'ffffff'),
    'ice':   ('8cb4e8', 'b0d0f4', 'd0e4fa', 'eef7ff'),
}
MATERIAL = {'skin': 'YukiOnna_Skin_White', 'hair': 'YukiOnna_Hair_Black', 'snow': 'YukiOnna_Snow_White', 'robe': 'YukiOnna_Kimono_White', 'shade': 'YukiOnna_Kimono_Shadow', 'eyew': 'YukiOnna_Eye_White', 'iris': 'YukiOnna_Eye_BlueGray', 'ink': 'YukiOnna_Eye_Dark', 'lid': 'YukiOnna_Skin_Shadow', 'flake': 'YukiOnna_Embroidery', 'ice': 'YukiOnna_Ice_Cyan'}
GLOW = {}
GRAD = {}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
exec(open(BL + r"\_Kit\shapes_kit.py", encoding="utf-8").read())
K = .0125


def P(dx, sx, gy):
    return V((dx * K, (sx - 950) * K, (552 - gy) * K))


def px(*rows):
    return [(x, h * K, w * K) for x, h, w in rows]


SKIN, HAIR, SNOW, ROBE, SHADE, ICE = tone('skin', 1, 3, 2.1, .35, .0), tone('hair', 0, 3, 1.35, 1.0, .25), tone('snow', 0, 3, 2.0, 1.0, .2), tone('robe', 0, 3, 2.0, .7, .05), tone('shade', 0, 3, 1.8, .7, .05), tone('ice', 0, 3, 1.8, 1.1, .3)
SIDES = ((-1, 'R'), (1, 'L'))
UP, F, X, Y = V((0, 0, 1)), V((0, -1, 0)), V((1, 0, 0)), V((0, 1, 0))
EMPTIES.append(('Body_Root', P(0, 950, 540), ROOT))


def turned(part, rows, col, n=16, c=(0, 950), p=1.):
    """rings one above the other: (gy, half width, half depth, shift back)"""
    rr = []
    for gy, a, b, o in rows:
        q = []
        for k in range(n):
            u, v = sq(2 * pi * (k + .5) / n, p)
            q.append(P(c[0], c[1], gy) + V((u * a * K, (v * b + o) * K, 0)))
        rr.append(q)
    loft(part, rr, col)


def patch(part, target, c, d, outline, col, lift=.03, sink=.06, up=UP, rings=(0, .4, .75, 1)):
    """painted mark with any outline, laid over the curved surface of target; seen from the direction d"""
    d = V(d).normalized()
    a = up.cross(d).normalized()
    b = d.cross(a)
    t = BVHTree.FromPolygons([tuple(v) for v in target.v], target.f)
    n = len(outline)
    m = V((sum(q[0] for q in outline) / n, sum(q[1] for q in outline) / n))

    def at(x, y, l):
        o = V(c) + a * x + b * y
        q = t.ray_cast(o + d * 5, -d)
        return (q[0] if q[0] else o) + d * l
    mid = lambda q, k: (m.x + (q[0] - m.x) * k, m.y + (q[1] - m.y) * k)
    v = [at(m.x, m.y, lift)] + [at(*mid(q, k), lift) for k in rings[1:] for q in outline] + [at(*q, -sink) for q in outline]
    f = [[0, 1 + k, 1 + (k + 1) % n] for k in range(n)]
    for j in range(len(rings) - 1):
        f += [[1 + j * n + k, 1 + j * n + n + k, 1 + j * n + n + (k + 1) % n, 1 + j * n + (k + 1) % n] for k in range(n)]
    f.append([1 + (len(rings) - 1) * n + k for k in range(n)])
    part.solid(v, f, col)



def tree(*parts):
    v, f = [], []
    for q in parts:
        n = len(v)
        v += [tuple(p) for p in q.v]
        f += [[i + n for i in g] for g in q.f]
    return BVHTree.FromPolygons(v, f)


def spot(t, c, d):
    """point of a surface seen from the direction d; the same point when nothing is there"""
    q = t.ray_cast(V(c) + d * 2.5, -d)
    return q[0] if q[0] else V(c)


def stroke(part, t, c, d, pts, w, col, shape, th=.022, n=7):
    """painted line over a surface; pts in pixels from c, seen from the direction d"""
    d = V(d).normalized()
    a = UP.cross(d).normalized()
    b = d.cross(a)
    lock(part, [spot(t, c + a * x * K + b * y * K, d) + d * .008 for x, y in pts], w * K, th, col, up=d, n=n, shape=shape)


# ================================================================ kimono
CR = [(396, 43, 891, 973), (425, 47, 889, 981), (460, 53, 888, 993), (495, 61, 887, 1010), (522, 69, 887, 1028), (541, 76, 886, 1044), (549, 78, 888, 1046), (552, 74, 893, 1040)]


def low(deg, gy, l=0.):
    """place on the skirt; deg: 0 in front, 90 on its left"""
    w, a, b = [float(np.interp(gy, [r[0] for r in CR], [r[i] for r in CR])) for i in (1, 2, 3)]
    u, v = sin(rad(deg)), -cos(rad(deg))
    g = max(0, (gy - 430) / 120) * 2.2 * cos(9 * rad(deg))    # soft folds, deeper at the hem
    return P(0, (a + b) / 2, gy) + V((u * (w + l + g) * K, v * ((b - a) / 2 + l + g) * K, 0))


LO = Part('Kimono_Lower', 'Kimono_System', P(0, 935, 402), 'Body_Root')
loft(LO, [[low(360 * k / 36, r[0]) for k in range(36)] for r in CR], lambda *a: SHADE(*a))


def cloth(name, edge0, edge1, n, l0, l1, rows=(400, 428, 460, 495, 525, 546), drop=0):
    """layer of the skirt between two angles, which may change with the height"""
    q = Part(name, 'Kimono_System', low((edge0(400) + edge1(400)) / 2, 402), LO.name)
    grid = [[low(edge0(g) + (edge1(g) - edge0(g)) * k / n, g + (drop if g > 540 else 0), l0 + (l1 - l0) * i / (len(rows) - 1)) for k in range(n + 1)] for i, g in enumerate(rows)]
    sheet(q, grid, .05, lambda i, j, s: ('robe', (2, 2, 1, 2, 3, 2)[j % 6]) if s != 1 else ('shade', 1))
    return q


open_ = lambda g: 2 + 13 * max(0, (g - 420) / 130) ** 1.1
FP = {s: cloth('Kimono_Front_' + side, *((lambda g: open_(g), lambda g: 80) if s > 0 else (lambda g: -80, lambda g: -open_(g))), 7, 2.5, 5.5, drop=3) for s, side in SIDES}
SP_ = {s: cloth('Kimono_Side_' + side, *((lambda g: 74, lambda g: 134) if s > 0 else (lambda g: -134, lambda g: -74)), 6, 1.4, 3) for s, side in SIDES}
BP = cloth('Kimono_Back', lambda g: 127, lambda g: 233, 9, 2.5, 5)

UB = Part('Kimono_Upper', 'Kimono_System', P(0, 935, 398), 'Body_Root')
turned(UB, UBR := [(g, w, (b - a) / 2, (a + b) / 2 - 950) for g, w, a, b in ((304, 15, 915, 950), (309, 26, 908, 957), (320, 37, 902, 966), (338, 43, 898, 970), (360, 44, 895, 972), (385, 43, 893, 973), (405, 42, 893, 972))], tone('robe', 0, 3, 1.4, .7, .05), 20)
OB = Part('White_Sash', 'Kimono_System', UB.origin, UB.name)
turned(OB, [(g, w, (b - a) / 2, (a + b) / 2 - 950) for g, w, a, b in ((348, 45, 895, 975), (350, 47.5, 891, 978), (354, 46, 892.5, 976.5), (396, 45.5, 889.5, 976.5), (399, 47.5, 887, 978.5), (406, 47.5, 887, 978.5), (408, 45, 890, 976))], SHADE, 20)
tu = tree(UB)
COL = Part('Collar', 'Kimono_System', UB.origin, UB.name)
turned(COL, [(299, 17, 19, -16), (298, 19, 21, -16), (308, 25, 27, -16), (312, 26, 26, -16)], tone('robe', 1, 3, 2.2, .5, .05), 14)
for s, l in ((1, 0), (-1, .035)):                            # the left side of the front view goes on top
    pts = [spot(tu, P(s * x, 900, y), F) + F * (.045 + l) for x, y in ((17, 306), (13, 311), (8, 317), (0, 326), (-12, 337), (-22, 349))]
    pts[-1] = pts[-1] + Y * .10
    lock(COL, pts, 8.5 * K, 4 * K, tone('robe', 1, 3, 2.3, .6, .1), up=F, n=8, shape=((0, .8), (.2, 1), (1, 1)))
    lock(COL, [p + F * .012 + V((-s * .055, 0, -.055)) if i > 1 else p for i, p in enumerate(pts)], 1.4 * K, 4.4 * K, ('shade', 0), up=F, n=8, shape=((0, .3), (.5, 1), (.8, .8), (.9, .05)))

SL = {}
for s, side in SIDES:
    q = SL[s] = Part('Sleeve_' + side, 'Kimono_System', P(s * 34, 936, 322), UB.name)
    hull(q, [P(s * x, y, g) for x, y, g in ((26, 932, 309), (38, 922, 316), (40, 950, 318), (52, 920, 338), (54, 948, 342), (60, 922, 366), (59, 962, 372), (40, 900, 350), (24, 889, 357), (13, 884, 361), (34, 960, 330), (14, 881, 372), (17, 884, 393), (24, 886, 396), (38, 896, 432), (50, 903, 472), (56, 914, 480), (61, 934, 476), (77, 982, 432), (74, 988, 428), (66, 975, 395), (42, 955, 440), (64, 940, 430))], ROBE, 5)
    tq, df = tree(q), V((-s * .25, -1, 0)).normalized()
    e = [spot(tq, P(s * x, y, g), df) + df * .012 for x, y, g in ((16, 882, 362), (17, 881, 377), (20, 888, 392), (39, 898, 430), (51, 906, 468))]
    lock(q, e, 5 * K, 3 * K, tone('robe', 1, 3, 2.6, .5, .1), up=V((-s * .5, -1, 0)), n=9, shape=((0, .7), (.2, 1), (.9, 1), (1, .5)))

CC = Part('Clasp_Control', 'Hand_System', P(0, 890, 374), UB.name)
tube(CC, Curve([P(-17, 891, 375), P(0, 886, 375), P(17, 891, 375)], UP, 4), px((0, 9, 7), (.5, 9, 7), (1, 9, 7)), SKIN, 8)
HL = Part('Hand_L', 'Hand_System', P(12, 886, 374), CC.name)
hull(HL, [P(x, y, g) for x, y, g in ((17, 890, 364), (17, 890, 386), (12, 877, 366), (12, 876, 383), (0, 873, 366), (-4, 873, 384), (-10, 877, 370), (-10, 878, 387), (0, 885, 390), (0, 886, 362))], SKIN, 5)
HR_ = Part('Hand_R', 'Hand_System', P(-12, 886, 374), CC.name)
for k in range(4):                                           # fingers folded over the other hand
    g = 366 + 6 * k
    tube(HR_, Curve([P(-14, 884, g + 2), P(-6, 872.5, g + 1.5), P(5, 870.5, g + .5), P(13 - k * .8, 874, g - 1)], UP, 5), px((0, 3.6, 4), (.4, 3.7, 4), (.8, 3.3, 3.6), (1, 2, 2)), SKIN, 6)
hull(HR_, [P(x, y, g) for x, y, g in ((-18, 890, 363), (-18, 890, 387), (-13, 877, 363), (-14, 877, 388), (-6, 874, 364), (-6, 874, 387), (-8, 886, 390), (-8, 886, 360))], SKIN, 5)
tube(HR_, Curve([P(-13, 882, 365), P(-6, 876, 360), P(4, 875, 361)], F, 4), px((0, 4, 4), (.6, 3.8, 3.8), (1, 2, 2)), SKIN, 6)

# ================================================================ head
NK = Part('Neck', 'Head_System', P(0, 932, 312), UB.name)
turned(NK, [(292, 13, 13, -16), (312, 13, 13, -16), (322, 18, 16, -16)], tone('lid', 0, 3, 2.2, .6, .1))
HD = Part('Head', 'Head_System', P(0, 935, 298), NK.name)
turned(HD, [(178, 36, 34, -10), (195, 46, 46, -12), (215, 52, 54, -14), (238, 56, 57, -15), (258, 59, 57.5, -15), (274, 58, 57, -15), (287, 50, 52, -16), (296, 37, 42, -17), (302, 20, 26, -18), (304, 6, 8, -18)], SKIN, 22, p=.95)
hull(HD, [P(x, y, g) for x, y, g in ((-4, 882, 281), (4, 882, 281), (0, 874.5, 277), (-2.5, 878, 279.5), (2.5, 878, 279.5), (0, 880, 268), (-3, 884, 274), (3, 884, 274))], tone('skin', 1, 3, 2.3, .6, .1), 3)
th_ = tree(HD)
dirs = {s: V((s * .42, -1, 0)).normalized() for s in (1, -1)}
LASH = ((0, .15), (.15, .6), (.45, 1), (.75, .95), (.92, .5), (1, .08))
for s, side in SIDES:
    d, c = dirs[s], P(s * 36, 895, 262)
    m = lambda pts: [(s * x * K, y * K) for x, y in pts][::s]
    E = Part('Eye_' + side, 'Head_System', c, HD.name)
    patch(E, HD, c, d, m([(-20, -7), (-11, -9.5), (0, -10), (10, -7), (17, -1), (21, 8), (10, 7), (0, 5), (-11, 0)]), ('eyew', 2), .02)
    I = Part('Iris_' + side, 'Head_System', c, E.name)
    patch(I, HD, c, d, m([(-12, -3), (-9, -8.5), (-2, -10), (5, -8), (8, -2), (7, 6), (0, 5), (-9, 1)]), ('iris', 1), .033, .01)
    patch(I, HD, c, d, m([(-10, -5), (-7, -8.6), (-2, -9.4), (3.5, -7.6), (5.5, -4), (-2, -3)]), ('iris', 2), .043, .01)
    patch(I, HD, c, d, m([(cos(k * pi / 4) * 3.4 - 1.5, sin(k * pi / 4) * 3.4 - .5) for k in range(8)]), ('ink', 1), .053, .01)
    patch(I, HD, c, d, m([(cos(k * pi / 3) * 1.5 + 2.4, sin(k * pi / 3) * 1.5 + 1.8) for k in range(6)]), ('eyew', 3), .062, .01)
    stroke(E, th_, c, d, [(s * x, y) for x, y in ((-22, -8), (-12, -.6), (0, 4.6), (12, 8), (25, 12.5))], 4.3, ('ink', 1), LASH, .055, 8)
    stroke(E, th_, c, d, [(s * x, y) for x, y in ((21, 7), (17, -1.5), (9, -8), (0, -10.5))], 1.0, ('ink', 2), ((0, 1), (.4, .8), (1, .1)), .04, 6)
    stroke(E, th_, c, d, [(s * x, y) for x, y in ((-15, 6), (-4, 12), (8, 14.5), (20, 16.5))], .8, ('lid', 1), ((0, .2), (.4, 1), (1, .4)), .02, 6)
    BW = Part('Eyebrow_' + side, 'Head_System', P(s * 30, 885, 236), HD.name)
    stroke(BW, th_, c, d, [(s * x, y) for x, y in ((-20, 20), (-10, 26.5), (0, 30.5), (10, 32))], 2.3, ('ink', 2), ((0, .25), (.3, 1), (.7, .8), (1, .1)), .035, 7)
    LI = Part('Eyelid_' + side, 'Eyelids', c, HD.name)
    patch(LI, HD, c, d, m([(-21, -8), (-11, -11.5), (0, -12), (11, -9), (19, -2), (24, 9), (12, 9), (0, 7), (-12, 2)]), tone('skin', 1, 3, 1.8, .5, .1), .075)
    stroke(LI, th_, c + d * .07, d, [(s * x, y) for x, y in ((-20, -8), (-10, -10.5), (0, -10.5), (11, -7.5), (24, 2))], 2.0, ('ink', 1), LASH, .16, 8)
ML = Part('Mouth_Closed', 'Head_System', P(0, 884, 291), HD.name)
stroke(ML, th_, P(0, 884, 291), F, [(-6.5, -1.5), (-2.5, .8), (0, .2), (2.5, .8), (6.5, -1.5)], 1.05, ('lid', 0), ((0, .3), (.3, 1), (.7, 1), (1, .3)), .03, 8)
MO = Part('Mouth_Open', 'Eyelids', P(0, 884, 290), HD.name)
patch(MO, HD, P(0, 884, 290), F, [(cos(2 * pi * k / 12) * 6.6 * K, sin(2 * pi * k / 12) * 5.6 * K) for k in range(12)], ('lid', 0), .02)
patch(MO, HD, P(0, 884, 290), F, [(cos(2 * pi * k / 12) * 5 * K, sin(2 * pi * k / 12) * 4.2 * K) for k in range(12)], ('ink', 1), .035)
FO = Part('FrostBreathOrigin', 'VFX_Attachments', P(0, 880, 290), HD.name)
ball(FO, P(0, 896, 290), .02, ('ice', 1), 4, 3)

# ================================================================ hair
HM = Part('Hair_Main', 'Hair_System', P(0, 950, 230), HD.name)
turned(HM, [(g, w, (b - a) / 2, (a + b) / 2 - 950) for g, w, a, b in ((127, 24, 935, 985), (134, 50, 910, 1012), (150, 72, 890, 1034), (172, 86, 880, 1048), (192, 92, 886, 1054), (204, 94, 906, 1056), (235, 95, 930, 1057), (270, 93, 942, 1056), (310, 90, 955, 1056), (330, 86, 962, 1053), (365, 78, 972, 1052), (400, 62, 984, 1048), (428, 30, 1000, 1036))], HAIR, 26)
WAVE = ((0, .55), (.15, .95), (.4, 1), (.65, .85), (.85, .52), (.95, .25), (1, .05))


def curl(part, pts, w, t, up, n=8, shape=WAVE):
    xs = (0, .09, .2, .31, .42, .53, .64, .73, .81, .88, .945, 1)
    shape = [(x, float(np.interp(x, [q[0] for q in shape], [q[1] for q in shape]))) for x in xs]
    lock(part, [P(*p) for p in pts], w * K, t * K, HAIR, up=up, n=n, shape=shape)


HB = Part('Hair_Back', 'Hair_System', P(0, 1040, 250), HD.name)
HT = Part('Hair_Back_Tips', 'Hair_System', P(0, 1050, 350), HB.name)
LOCKS = {}
for s, side in SIDES:
    U, M_, L = LOCKS[s] = [Part('Hair_' + n, 'Hair_System', P(s * a, b, c), HD.name) for n, a, b, c in (({1: 'Left', -1: 'Right'}[s], 80, 950, 190), ({1: 'Left', -1: 'Right'}[s] + '_Mid', 70, 930, 270), ('Tips_' + side, 74, 950, 320))]
    fr = V((s * .45, -1, .2))
    # parting and curtains round the face
    curl(HM, [(s * 1, 912, 138), (s * 14, 884, 158), (s * 35, 877, 184), (s * 55, 893, 222), (s * 69, 916, 262)], 18, 12, fr, shape=((0, .55), (.2, .9), (.5, 1), (.8, .9), (1, .55)))
    curl(HM, [(s * 2, 896, 160), (s * 10, 880, 176), (s * 25, 880, 192), (s * 42, 889, 216), (s * 57, 904, 246)], 9, 8, fr, shape=((0, .5), (.3, 1), (.8, .8), (1, .1)))
    curl(HM, [(s * 12, 925, 130), (s * 40, 890, 150), (s * 67, 896, 186), (s * 85, 920, 226), (s * 92, 948, 262)], 21, 15, fr)
    curl(HM, [(s * 64, 910, 236), (s * 66, 917, 280), (s * 69, 926, 325), (s * 76, 962, 366), (s * 80, 992, 404)], 13, 10, V((s * .7, -1, 0)))
    # upper waves
    curl(U, [(s * 48, 912, 146), (s * 82, 935, 180), (s * 108, 975, 208), (s * 126, 1010, 232), (s * 121, 1030, 252), (s * 102, 1030, 260)], 21, 15, V((s * .5, -.6, 1)))
    curl(U, [(s * 55, 898, 200), (s * 82, 925, 238), (s * 102, 968, 256), (s * 112, 1010, 262), (s * 104, 1040, 276), (s * 90, 1040, 290)], 17, 13, V((s * .6, -.6, .8)))
    curl(U, [(s * 58, 950, 142), (s * 86, 985, 172), (s * 97, 1015, 202), (s * 95, 1038, 226), (s * 80, 1048, 246)], 24, 15, V((s, .2, .6)))
    # middle
    curl(M_, [(s * 62, 905, 236), (s * 92, 945, 272), (s * 126, 1000, 288), (s * 146, 1050, 312), (s * 143, 1088, 338), (s * 126, 1092, 356), (s * 112, 1070, 358)], 21, 15, V((s * .5, -.3, 1)))
    curl(M_, [(s * 84, 950, 296), (s * 100, 990, 340), (s * 112, 1025, 384), (s * 116, 1040, 420), (s * 108, 1026, 446), (s * 98, 1004, 450)], 21, 15, V((s, -.3, .3)))
    # low, with curled tips
    curl(L, [(s * 66, 925, 274), (s * 92, 968, 326), (s * 126, 1015, 366), (s * 152, 1055, 402), (s * 159, 1086, 434), (s * 144, 1092, 464), (s * 118, 1068, 468)], 23, 16, V((s * .7, -.4, .8)))
    curl(L, [(s * 72, 950, 320), (s * 96, 990, 388), (s * 107, 1015, 440), (s * 116, 1036, 480), (s * 104, 1046, 508), (s * 84, 1030, 512)], 23, 16, V((s, -.4, .2)))
    curl(L, [(s * 62, 930, 290), (s * 74, 972, 345), (s * 87, 1012, 410), (s * 86, 1024, 470), (s * 66, 1018, 517)], 25, 16, V((s * .7, -1, 0)))
    # back
    curl(HB, [(s * 20, 1010, 142), (s * 27, 1052, 200), (s * 32, 1066, 280), (s * 36, 1070, 350), (s * 28, 1064, 410)], 25, 16, Y)
    curl(HB, [(s * 52, 1000, 160), (s * 68, 1038, 225), (s * 74, 1054, 300), (s * 80, 1060, 370), (s * 72, 1055, 425)], 27, 16, V((s * .6, 1, 0)))
    curl(HB, [(s * 8, 1062, 200 + 14 * s), (s * 26, 1076, 232 + 14 * s), (s * 48, 1080, 252 + 14 * s), (s * 56, 1076, 280 + 14 * s), (s * 48, 1068, 302 + 14 * s)], 16, 12, V((0, 1, .5)))
    curl(HT, [(s * 34, 1056, 330), (s * 42, 1066, 400), (s * 34, 1062, 455), (s * 20, 1048, 490), (s * (4 if s > 0 else 12), 1040, 500)], 25, 16, Y)
    curl(HT, [(s * 74, 1050, 335), (s * 78, 1062, 405), (s * 66, 1060, 455), (s * 62, 1048, 492), (s * 42, 1040, 509)], 25, 16, V((s * .5, 1, 0)))
curl(HB, [(0, 1012, 150), (0, 1054, 190), (3, 1072, 270), (-3, 1074, 350), (0, 1068, 420)], 24, 15, Y)
curl(HT, [(0, 1062, 330), (-5, 1072, 400), (4, 1064, 450), (-8, 1046, 484), (-26, 1040, 494)], 27, 15, Y)

# ================================================================ snow on the hair
HAIRS = [HM, HB, HT] + LOCKS[1] + LOCKS[-1]
TREES = {q.name: tree(q) for q in HAIRS}
SNOWS = {}
RS = random.Random(11)


def snow(c, d, along, L, W, h=5.5, only=None):
    """a patch of snow lying on the locks: long side along the direction given"""
    d = V(d).normalized()
    c = P(*c)
    best = max(((q[0].dot(d), n, q[0]) for n, q in ((n, TREES[n].ray_cast(c + d * 2.5, -d)) for n in ([only] if only else TREES)) if q[0]), default=None)
    if not best:
        print('no hair under the snow', c)
        return
    n, c = best[1], best[2]
    a = V(along) - d * V(along).dot(d)
    a.normalize()
    b = d.cross(a)
    N = 14
    k0, k1 = RS.uniform(0, 6), RS.uniform(0, 6)
    out = [(cos(z) * L * (1 + .10 * sin(3 * z + k0)), sin(z) * W * (1 + .28 * sin(4 * z + k1))) for z in (2 * pi * k / N for k in range(N))]

    def at(x, y, l):
        o = c + a * x * K + b * y * K
        q = TREES[n].ray_cast(o + d * 2.5, -d)
        z = max(-.16, min(.10, (q[0] - c).dot(d))) if q[0] else -.12
        return o + d * (z + l * K)
    rows = ((.35, h * 1.05), (.7, h * .85), (.95, h * .42), (1.0, -1.5), (.8, -5))
    v = [at(0, 0, h * 1.1)] + [at(x * f * (1 + RS.uniform(-.05, .05)), y * f, l * RS.uniform(.9, 1.1)) for f, l in rows for x, y in out]
    f = [[0, 1 + k, 1 + (k + 1) % N] for k in range(N)]
    for j in range(len(rows) - 1):
        f += [[1 + j * N + k, 1 + j * N + N + k, 1 + j * N + N + (k + 1) % N, 1 + j * N + (k + 1) % N] for k in range(N)]
    f.append([1 + (len(rows) - 1) * N + k for k in range(N)])
    if n not in SNOWS:
        q = next(q for q in HAIRS if q.name == n)
        SNOWS[n] = Part('Snow_' + n.replace('Hair_', ''), 'Snow_System', q.origin, n)
    SNOWS[n].solid(v, f, SNOW)


snow((-58, 940, 150), (-.55, -.25, 1), (-1, .1, -.5), 27, 13, 7)
snow((-26, 975, 130), (-.2, 0, 1), (-1, .5, 0), 20, 11, 6)
snow((30, 950, 130), (.35, -.1, 1), (1, .2, -.4), 32, 12, 7)
snow((74, 960, 166), (1, -.1, .7), (.4, .6, -1), 15, 7, 5)
for s in (-1, 1):
    n = 'Hair_' + {1: 'Left', -1: 'Right'}[s]
    snow((s * 104, 975, 205), (s * .4, -.5, 1), (s, 1.3, -.7), 21, 8.5, 6, n)
    snow((s * 90, 995, 182), (s, .1, .7), (0, 1, -.45), 28, 9, 6, n)
    snow((s * 128, 1008, 286), (s * .4, -.3, 1), (s * .6, 1, -.3), 25, 8.5, 6, n + '_Mid')
    snow((s * 138, 1035, 382), (s * .6, -.4, 1), (s, 1, -1.2), 20, 7.5, 5.5, 'Hair_Tips_L' if s > 0 else 'Hair_Tips_R')
for x, g, L, W in ((30, 150, 22, 11), (-18, 147, 19, 9), (27, 232, 24, 9), (68, 376, 13, 9), (-45, 378, 9, 8), (-66, 285, 13, 8)):
    snow((x, 1060, g), (x * .006, 1, .75 if g < 200 else .45), (1, 0, .25 if x > 0 else -.25), L, W, 6)

# ================================================================ embroidered snowflakes
def flake(part, c, d, r, turn=0.):
    t = tree(part)
    d = V(d).normalized()
    a = UP.cross(d).normalized()
    b = d.cross(a)
    c = P(*c)

    def bar(p0, p1, w):
        u = V((p1[0] - p0[0], p1[1] - p0[1]))
        u = V((-u.y, u.x)).normalized() * w
        q = [(p0[0] - u.x, p0[1] - u.y), (p1[0] - u.x, p1[1] - u.y), (p1[0] + u.x, p1[1] + u.y), (p0[0] + u.x, p0[1] + u.y)]
        s = [spot(t, c + a * x * K + b * y * K, d) for x, y in q]
        part.solid([p + d * .016 for p in s] + [p - d * .02 for p in s], [[0, 1, 2, 3], [7, 6, 5, 4], [0, 4, 5, 1], [1, 5, 6, 2], [2, 6, 7, 3], [3, 7, 4, 0]], ('flake', 2))
    for k in range(6):
        z = pi / 3 * k + turn
        at = lambda q, o=0: (cos(z) * q * r - sin(z) * o * r, sin(z) * q * r + cos(z) * o * r)
        bar(at(.08), at(1), .085 * r + .35)
        if r > 9:
            for o in (-1, 1):
                bar(at(.55), at(.82, .27 * o), .07 * r + .25)


for s in (-1, 1):
    q = FP[s]
    for x, g, r, z in ((28, 492, 12.5, .3), (47, 522, 11, .1), (40, 458, 6.5, .2)):
        flake(q, (s * x, 890, g), V((s * x * .012, -1, 0)), r, z)
    flake(SP_[s], (s * 70, 960, 512), (s, -.1, .25), 15, .2)
    flake(SL[s], (s * 60, 940, 432), (s, -.35, .1), 15, .25)
for x, g, r in ((52, 524, 12), (10, 527, 11), (-44, 520, 10)):
    flake(BP, (x, 1040, g), (x * .01, 1, .3), r, x * .1)

# ================================================================ frozen breath (hidden; the animations grow it from the mouth)
HIDE = ['Eyelid_L', 'Eyelid_R', 'Mouth_Open']
O0 = V((0, 0, 0))
CURLS = [(x, float(np.interp(x, (0, .12, .35, .6, .8, .92, 1), (.10, .30, .66, 1, .85, .5, .08)))) for x in (0, .08, .17, .26, .35, .44, .52, .60, .67, .74, .81, .87, .93, .97, 1)]
for j, pts in enumerate((
        [(0, 0, 0), (.06, -.9, .06), (-.10, -1.8, -.06), (.08, -2.6, .10), (.06, -3.3, .34), (.0, -3.55, .62), (0, -3.3, .74)],
        [(0, 0, 0), (-.14, -.8, .02), (-.26, -1.6, .18), (-.34, -2.3, .20), (-.52, -2.9, .36), (-.60, -3.05, .60), (-.5, -2.8, .68)],
        [(0, 0, 0), (.14, -.8, -.04), (.28, -1.6, -.10), (.34, -2.4, .04), (.55, -3.0, -.04), (.72, -3.2, .14), (.66, -2.98, .28)],
        [(0, 0, 0), (0, -.9, -.10), (-.10, -1.7, -.24), (.02, -2.5, -.22), (-.12, -3.2, -.36), (-.14, -3.55, -.20), (-.1, -3.4, -.06)])):
    n = 'Frost_Stream_%d' % (j + 1)
    HIDE.append(n)
    q = Part(n, 'FX_System', O0, ROOT)
    lock(q, [V(p) for p in pts], .29 - .02 * j, .20, tone('ice', j % 2, 3, 1.6 + .3 * (j % 2), .9, .2), up=UP if j in (0, 3) else V((.5, 0, 1)), n=12, shape=CURLS)
HIDE.append('Breath_Plume')
q = Part('Breath_Plume', 'FX_System', O0, ROOT)
lock(q, [V(p) for p in ((0, 0, 0), (.02, -.35, -.04), (.0, -.75, -.12), (.03, -1.1, .02), (.0, -1.18, .24), (.0, -.98, .30), (0, -.88, .2))], .13, .10, tone('ice', 1, 3, 2.2, .8, .2), up=UP, n=11, shape=CURLS)
lock(q, [V(p) for p in ((0, 0, 0), (-.03, -.35, .05), (.05, -.7, .08), (.02, -.95, .0))], .08, .06, tone('ice', 1, 3, 2.6, .8, .2), up=UP, n=8, shape=CURLS)
for j in range(8):
    n = 'Frost_Puff_%d' % (j + 1)
    HIDE.append(n)
    q = Part(n, 'FX_System', O0, ROOT)
    for p, r in (((0, 0, 0), .20), ((.17, .05, .04), .13), ((-.16, -.04, .06), .14), ((.02, .05, .17), .13)):
        ball(q, V(p), (r, r, r * .85), ICE, 7, 5)
for j in range(10):
    n = 'Snowflake_%02d' % (j + 1)
    HIDE.append(n)
    q = Part(n, 'FX_System', O0, ROOT)
    for k in range(3):
        z = pi / 3 * k
        u = V((cos(z), 0, sin(z)))
        box(q, O0, (.30, .035, .045), ('flake', 3), bevel=0, m=Matrix((u, Y, u.cross(Y))).transposed()) if False else lock(q, [-u * .15, O0, u * .15], .022, .018, ('flake', 3), up=Y, n=3, shape=((0, 1), (1, 1)))
for j in range(6):
    n = 'Ice_Crystal_%d' % (j + 1)
    HIDE.append(n)
    q = Part(n, 'FX_System', O0, ROOT)
    lock(q, [V((0, .16, 0)), O0, V((0, -.20, 0))], .06, .06, ICE, up=UP, n=3, shape=((0, .05), (.45, 1), (1, .04)))
result = build(HIDE)