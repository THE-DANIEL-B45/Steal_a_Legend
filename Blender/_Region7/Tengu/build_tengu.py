"""Builds the Tengu: a small sturdy martial arts master, red skin, very long nose, white hair, short folded wings.
1 unit = 1 stud, faces -Y, +X is the right side of the front view (its left).
P(dx, sx, gy): pixels of the reference: dx from the middle of the FRONT view, sx across the SIDE view, gy down."""
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = BL + r"\_Region7\Tengu", 'Tengu', 'Tengu_', 'Tengu_Root'
PAL = {
    'skin':  ('8e2620', 'b8372c', 'd84c3c', 'ea6650'),
    'white': ('a49fb6', 'c2bdce', 'dcd8e4', 'efedf3'),
    'brow':  ('aca6bc', 'cbc6d4', 'e4e1ea', 'f6f4f8'),
    'navy':  ('2a2438', '393149', '4a405e', '5e5276'),
    'hat':   ('2e2740', '40365a', '54486e', '6a5c86'),
    'vest':  ('3e5064', '54687e', '6c8296', '869cae'),
    'gold':  ('b8641a', 'dc8420', 'f2a02c', 'ffbe4e'),
    'wing':  ('5a3620', '7a4c2c', '98643c', 'b27c4e'),
    'wood':  ('6a4224', '8a5a34', 'a87246', 'c08c5c'),
    'strap': ('4c1418', '6a1c20', '86282a', 'a03a38'),
    'ink':   ('0e0d12', '1a181e', '2a2830', '3c3a44'),
    'line':  ('5c1614', '701c18', '8c261e', 'a83428'),
    'streak': ('d8d4dc', 'ecebf0', 'f8f8fa', 'ffffff'),
}
MATERIAL = {'skin': 'Tengu_Skin_Red', 'white': 'Tengu_Hair_White', 'brow': 'Tengu_Eyebrow_White', 'navy': 'Tengu_Robe_Navy', 'hat': 'Tengu_Hat_Indigo', 'vest': 'Tengu_Vest_BlueGray', 'gold': 'Tengu_Belt_Gold', 'wing': 'Tengu_Wing_Brown', 'wood': 'Tengu_Wood', 'strap': 'Tengu_Sandal_Straps', 'ink': 'Tengu_Eye_Dark', 'line': 'Tengu_Skin_Shadow', 'streak': 'Tengu_Motion_Streak'}
GLOW = {}
GRAD = {}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
exec(open(BL + r"\_Kit\shapes_kit.py", encoding="utf-8").read())
K = .0115


def P(dx, sx, gy):
    return V((dx * K, (sx - 985) * K, (753 - gy) * K))


def px(*rows):
    return [(x, h * K, w * K) for x, h, w in rows]


SKIN, WHITE, BROW, NAVY, HAT, VEST, GOLD, WING, WOOD, STRAP = tone('skin', 0, 3, 1.7, .9, .2), tone('white', 0, 3, 1.15, 1.1, .2), tone('brow', 0, 3, 1.35, 1.0, .15), tone('navy', 0, 3, 1.4, 1.0, .2), tone('hat', 0, 3, 1.4, 1.1, .2), tone('vest', 0, 3, 1.6, .9, .2), tone('gold', 0, 3, 1.7, .9, .2), tone('wing', 0, 3, 1.6, 1.0, .3), tone('wood', 0, 3, 1.6, 1.0, .2), tone('strap', 0, 3, 1.5, 1.0, .2)
SIDES = ((-1, 'R'), (1, 'L'))
UP, F, X = V((0, 0, 1)), V((0, -1, 0)), V((1, 0, 0))
EMPTIES.append(('Anim_Corpo', P(0, 985, 640), ROOT))


def turned(part, rows, col, n=16, c=(0, 985), p=1.):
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


# ================================================================ robe, vest and belt
TR = [(478, 46, 40, -2), (492, 70, 50, -2), (515, 79, 62, -4), (552, 80, 72, -6), (590, 82, 79, -5), (622, 83, 78, -3), (644, 78, 68, 0)]
size = lambda gy: [float(np.interp(gy, [r[0] for r in TR], [r[i] for r in TR])) for i in (1, 2, 3)]
TO = Part('Torso', 'Body_System', P(0, 985, 612), 'Anim_Corpo')
turned(TO, TR, NAVY, 16)


def on(deg, gy, l=0.):
    """place over the robe; deg: 0 in front, 90 on its left"""
    a, b, o = size(gy)
    return P(0, 985, gy) + V((sin(rad(deg)) * (a + l) * K, (-cos(rad(deg)) * (b + l) + o) * K, 0))


for s in (1, -1):                                            # crossed collar
    lock(TO, [on(s * 20, 494, 1), on(s * 6, 522, 2), on(-s * 8, 548, 1.5), on(-s * 18, 572, 0)], 8 * K, 3.5 * K, tone('navy', 1, 3, 2.1, .7, .1) if s > 0 else tone('navy', 0, 2, 1.6, .7, .1), up=F, n=6, shape=((0, .8), (.3, 1), (.7, 1), (1, .8)))
VE = Part('Outer_Vest', 'Clothing_System', TO.origin, TO.name)


def wrap(part, a0, a1, rows, n, th=.07):
    """cloth round the body between two angles; rows: (gy, distance from the robe)"""
    sheet(part, [[on(a0 + (a1 - a0) * k / n, g, l) for k in range(n + 1)] for g, l in rows], th, lambda i, j, s: ('vest', 1 + i % 2) if s < 2 else ('vest', 0))


wrap(VE, 20, 340, [(482, 5), (494, 6), (515, 6), (552, 6), (590, 5), (606, 5)], 20)
for nm, a0, a1, n in (('Vest_Skirt', 78, 282, 12), ('Left_Vest_Panel', 17, 80, 4), ('Right_Vest_Panel', -80, -17, 4)):
    q = Part(nm, 'Clothing_System', on((a0 + a1) / 2, 604, 3) if nm != 'Vest_Skirt' else TO.origin, TO.name)
    wrap(q, a0, a1, [(600, 5), (622, 11), (643, 18)], n)
BT = Part('Golden_Belt', 'Clothing_System', TO.origin, TO.name)
turned(BT, [(608, 92, 89, -5), (606, 96.5, 93, -5), (586, 96.5, 93, -5), (584, 92, 89, -5)], GOLD, 20)
for s, side in SIDES:
    q = Part('White_Cord_' + side, 'Clothing_System', on(s * 34, 498, 8), TO.name)
    a = [on(s * g, y, l) for g, y, l in ((34, 492, 6), (34, 515, 9), (36, 543, 10), (36, 568, 10), (35, 592, 13))]
    tube(q, Curve(a, F, 4), px(*[(i / 6, 2.8, 2.8) for i in range(7)]), WHITE, 6)
    for g, y, l in ((36, 541, 13), (35, 589, 17)):
        c = on(s * g, y, l)
        ball(q, c, (11 * K, 9 * K, 11 * K), BROW, 8, 6)
        for k in range(7):
            z = 2 * pi * k / 7 + .3
            ball(q, c + V((cos(z) * 9.5 * K, 0, sin(z) * 9.5 * K)), (5.5 * K, 7 * K, 5.5 * K), BROW, 6, 4)
    c = on(s * 35, 604, 15)
    lock(q, [c, c - UP * .06, c - UP * .13], 3.5 * K, 3 * K, WHITE, up=F, n=5, shape=((0, .9), (.6, 1), (1, .5)))

# ================================================================ legs
HI = Part('Hips', 'Clothing_System', P(0, 985, 640), 'Anim_Corpo')
turned(HI, [(618, 80, 72, 0), (640, 80, 70, 2), (656, 70, 62, 2), (668, 40, 40, 2)], NAVY, 16)
HX, KX = 46, 49
for s, side in SIDES:
    U = Part('Thigh_' + side, 'Legs_System', P(s * HX, 987, 636), HI.name)
    turned(U, [(618, 34, 48, 2), (632, 44, 60, 1), (655, 49, 64, 0), (674, 50, 65, 0), (688, 44, 56, 0), (692, 40, 50, 0), (690, 32, 40, 4), (680, 28, 34, 6)], NAVY, 12, (s * 50, 985))
    L = Part('Shin_' + side, 'Legs_System', P(s * KX, 984, 678), U.name)
    turned(L, [(664, 24, 28, 0), (676, 29, 34, 0), (700, 30, 35, 0), (716, 31, 37, 0), (722, 26, 30, 0)], SKIN, 10, (s * KX, 1000))
    FT = Part('Foot_' + side, 'Legs_System', P(s * 50, 1000, 711), L.name)
    hull(FT, [P(s * x, y, g) for x, y, g in ((24, 1034, 731), (76, 1034, 731), (26, 955, 731), (86, 955, 731), (24, 1036, 712), (74, 1036, 712), (30, 965, 716), (80, 965, 717), (34, 990, 703), (68, 990, 703), (32, 1030, 700), (68, 1030, 700))], SKIN, 4)
    ball(FT, P(s * 42, 952, 720), (15 * K, 19 * K, 12.5 * K), SKIN, 9, 6)
    for k in range(3):
        ball(FT, P(s * (63 + 10 * k), 950 + 4 * k, 722 + k * .6), (7.5 * K, 15 * K, (10 - k) * K), SKIN, 7, 5)
    SA = Part('Sandal_' + side, 'Legs_System', P(s * 60, 987, 736), FT.name)
    cx = 60
    out = [(-41, 933), (-32, 927), (34, 927), (44, 936), (44, 1036), (34, 1046), (-34, 1046), (-42, 1036)]
    loft(SA, [[P(s * (cx + x * f), 987 + (y - 987) * f, g) for x, y in out] for g, f in ((743, .98), (741, 1), (730, 1), (727.5, .95))], WOOD)
    for y0, y1 in ((931, 990), (1008, 1042)):
        box(SA, P(s * cx, (y0 + y1) / 2, 746), (82 * K, (y1 - y0) * K, 14 * K), WOOD, bevel=.2)
    t0 = P(s * 56, 938, 717)
    tube(SA, Curve([P(s * 55, 944, 731), P(s * 55, 938, 716), P(s * 56, 948, 706)], X, 4), px((0, 4, 4), (.5, 4.5, 5), (1, 5, 5)), STRAP, 6)
    for pts in ([(56, 944, 707), (40, 952, 703.5), (24, 975, 710), (20, 992, 729)], [(56, 944, 707), (70, 950, 706), (86, 968, 712), (92, 988, 729)]):
        tube(SA, Curve([P(s * a, b, c) for a, b, c in pts], UP, 5), px(*[(i / 7, 4.2, 5.2) for i in range(8)]), STRAP, 6)

# ================================================================ arms: wide sleeves and fists
for s, side in SIDES:
    A, B, C = P(s * 68, 985, 508), P(s * 111, 985, 566), P(s * 128, 985, 602)
    U = Part('UpperArm_' + side, 'Arms_System', A, TO.name)
    d = (B - A).normalized()
    e = P(s * 126, 985, 585)
    cv = Curve([A - d * .16, A, A.lerp(e, .5) + V((s * .04, 0, .03)), e], F, 6)
    tube(U, cv, px((0, 20, 14), (.10, 32, 24), (.24, 39, 30), (.5, 44, 33), (.8, 49, 36), (.97, 52, 38), (1, 50, 36), (.985, 43, 30), (.80, 34, 24)), NAVY, 12)
    L = Part('Forearm_' + side, 'Arms_System', B, U.name)
    t = (C - B).normalized()
    tube(L, Curve([B - t * .12, B, B.lerp(C, .5), C + t * .04], F, 4), px((0, 12, 11), (.2, 24, 20), (.55, 29, 24), (1, 26, 22)), SKIN, 9)
    H = Part('Hand_' + side, 'Arms_System', C, L.name)
    c = C + t * 19 * K
    inn = V((-s, 0, 0))
    inn = (inn - t * inn.dot(t)).normalized()                # towards the body: where the fingers close
    q = lambda x, y, z: c + t * x * K + F * y * K + inn * z * K
    hull(H, [q(*v) for v in ((-20, 20, -16), (-20, -20, -16), (-20, 20, 14), (-20, -20, 14), (-4, 33, -20), (-4, -33, -20), (2, 33, 12), (2, -33, 12), (20, 28, -20), (20, -28, -18), (27, 24, -4), (27, -26, -4), (22, 26, 12), (22, -26, 12))], SKIN, 5)
    for k in range(4):                                       # closed fingers
        y = 21.5 - 14.5 * k
        hull(H, [q(x, y + v, z) for x, z in ((25, -8), (28, 2), (24, 14), (12, 22), (0, 21), (2, 10), (14, 0)) for v in (-6.2, 6.2)], SKIN, 5)
    tube(H, Curve([q(-10, 26, 8), q(0, 34, 16), q(12, 27, 25), q(17, 12, 26)], t, 4), px((0, 9, 9), (.4, 9.5, 9), (.8, 8, 7.5), (1, 4.5, 4.5)), SKIN, 7)

# ================================================================ head
HD = Part('Head', 'Head_System', P(0, 975, 490), TO.name)
turned(HD, [(330, 48, 40, -25), (346, 68, 57, -26), (370, 80, 67, -26), (400, 85, 70, -25), (440, 85, 71, -25), (466, 77, 68, -25), (486, 58, 56, -23), (500, 38, 36, -14)], SKIN, 18, p=.94)
turned(HD, [(480, 30, 30, -5), (505, 34, 34, -4)], SKIN, 10)
for s, side in SIDES:
    d = V((s * .50, -1, 0)).normalized()
    oval = lambda x, y, r, h=None, n=16: [(x * K + cos(2 * pi * k / n) * r * K, y * K + sin(2 * pi * k / n) * (h or r) * K) for k in range(n)]
    c = P(s * 42, 905, 407)
    E = Part('Eye_' + side, 'Head_System', c, HD.name)
    patch(E, HD, c, d, oval(0, 0, 27, 26.5), ('line', 0), .015)
    patch(E, HD, c, d, oval(0, 0, 24.5, 24), ('brow', 3), .035)
    PU = Part('Pupil_' + side, 'Head_System', c, E.name)
    patch(PU, HD, c, d, oval(-s * 9, 1, 11.5, 12), ('ink', 1), .055, .01)
    patch(PU, HD, c, d, oval(-s * 6, 6, 2.6, 2.6, 6), ('brow', 3), .07, .01)
    LI = Part('Eyelid_' + side, 'Eyelids', c, HD.name)
    patch(LI, HD, c, d, oval(0, 0, 25, 24.5), tone('skin', 1, 3, 2.0, .7, .1), .09)
    patch(LI, HD, c, d, [(x * K, y * K) for x, y in ((-22, -8), (-10, -14), (0, -15.5), (10, -14), (22, -8), (10, -17), (0, -19), (-10, -17))], ('line', 0), .105, -.05)
    BW = Part('Eyebrow_' + side, 'Head_System', P(s * 30, 890, 385), HD.name)
    up = V((s * .35, -1, .15))
    SH = ((0, .55), (.12, .95), (.35, 1), (.62, .92), (.82, .62), (.94, .28), (1, .05))
    lock(BW, [P(s * 9, 884, 401), P(s * 30, 884, 391), P(s * 58, 890, 380), P(s * 88, 920, 368)], 13.5 * K, 8 * K, BROW, up=up, n=7, shape=SH)
    lock(BW, [P(s * 26, 885, 385), P(s * 44, 885, 371), P(s * 62, 893, 361), P(s * 82, 912, 354)], 12 * K, 7 * K, BROW, up=up, n=7, shape=SH)
    MU = Part('Mustache_' + side, 'Head_System', P(s * 10, 886, 454), HD.name)
    lock(MU, [P(s * 2, 884, 452), P(s * 28, 881, 463), P(s * 62, 890, 469), P(s * 92, 922, 457), P(s * 110, 950, 442)], 17 * K, 10 * K, BROW, up=V((s * .35, -1, .1)), n=8, shape=((0, .6), (.12, .85), (.35, 1), (.6, .88), (.8, .55), (.93, .25), (1, .04)))
    lock(MU, [P(s * 52, 892, 464), P(s * 76, 906, 454), P(s * 86, 928, 432)], 11 * K, 7 * K, BROW, up=V((s * .5, -1, .1)), n=7, shape=((0, .7), (.35, 1), (.65, .75), (.88, .32), (1, .04)))
    EA = Part('Ear_' + side, 'Head_System', P(s * 86, 985, 420), HD.name)
    dn = V((s * .86, -.52, 0)).normalized()
    a = UP.cross(dn).normalized()
    c = P(s * 92, 990, 419)
    egg_ = [(cos(2 * pi * k / 12) * 24, sin(2 * pi * k / 12) * 36 + 3) for k in range(12)]
    loft(EA, [[c + a * x * f * K + UP * y * f * K + dn * h * K for x, y in egg_] for f, h in ((.55, -14), (.9, -8), (1, 2), (.94, 9), (.78, 11), (.62, 5), (.30, 3))], SKIN)
    lock(EA, [c + dn * 6 * K + a * x * s * K + UP * y * K for x, y in ((-7, 14), (-1, 4), (-6, -8))], 6 * K, 5 * K, ('line', 2), up=dn, n=5, shape=((0, .4), (.4, 1), (.8, .8), (1, .3)))
NO = Part('Long_Nose', 'Head_System', P(0, 896, 438), HD.name)
tube(NO, Curve([P(0, 912, 434), P(0, 885, 440), P(0, 855, 447), P(0, 825, 449), P(0, 810, 449)], UP, 6), px((0, 23, 32), (.2, 21, 29), (.42, 19, 25), (.62, 19.5, 25), (.78, 22.5, 27.5), (.90, 21, 25.5), (.97, 14, 17), (1, 6, 8)), SKIN, 12)
MO = Part('Mouth', 'Head_System', P(0, 892, 475), HD.name)
patch(MO, HD, P(0, 900, 474), F, [(x * K, y * K) for x, y in ((-26, -7), (-14, -2.5), (0, -1), (14, -2.5), (26, -7), (14, 0), (0, 2), (-14, 0))], ('line', 0), .02, .0)

# hair
HM = Part('Hair_Main', 'Hair_System', HD.origin, HD.name)
HR = [(297, 40, 940, 1030), (308, 68, 916, 1062), (324, 88, 902, 1084), (342, 97, 908, 1093), (358, 100, 936, 1096), (380, 98, 958, 1096), (415, 94, 968, 1092), (445, 88, 975, 1082), (466, 70, 982, 1066), (478, 44, 995, 1045)]
turned(HM, [(g, w, (b - a) / 2, (a + b) / 2 - 985) for g, w, a, b in HR], WHITE, 18)
WISP = ((0, .7), (.2, 1), (.45, .92), (.7, .62), (.88, .30), (1, .04))


def curl(part, pts, w, t, up):
    lock(part, [P(*p) for p in pts], w * K, t * K, WHITE, up=up, n=7, shape=WISP)


FR = Part('Hair_01', 'Hair_System', P(0, 905, 325), HD.name)
curl(FR, [(0, 918, 312), (0, 896, 330), (0, 885, 362)], 25, 12, F)
SB = {s: Part('Hair_0' + n, 'Hair_System', P(s * 80, 985, 350), HD.name) for s, n in ((-1, '2'), (1, '3'))}
for s in (-1, 1):
    curl(FR, [(s * 6, 893, 350), (s * 26, 894, 338), (s * 46, 899, 328), (s * 62, 906, 321)], 15, 11, F)
    curl(FR, [(s * 20, 905, 330), (s * 50, 902, 340), (s * 74, 920, 352), (s * 88, 945, 372)], 14, 10, V((s * .5, -1, .2)))
    q = SB[s]
    curl(q, [(s * 40, 960, 312), (s * 64, 975, 299), (s * 84, 985, 296)], 17, 13, F)
    curl(q, [(s * 62, 958, 322), (s * 98, 975, 322), (s * 126, 992, 339)], 22, 17, V((s * .4, -1, .3)))
    curl(q, [(s * 80, 975, 350), (s * 112, 992, 360), (s * 133, 1008, 382)], 23, 17, V((s * .5, -1, .2)))
    curl(q, [(s * 84, 1010, 385), (s * 108, 1030, 402), (s * 120, 1046, 428)], 22, 17, V((s * .6, -1, .2)))
    curl(q, [(s * 85, 948, 356), (s * 86, 962, 385), (s * 86, 968, 430)], 11, 7, V((s, -.4, 0)))
    curl(q, [(s * 74, 1000, 325), (s * 92, 1035, 335), (s * 96, 1062, 362)], 26, 14, V((s, 0, .5)))
BK = Part('Hair_04', 'Hair_System', P(0, 1075, 390), HD.name)
Y = V((0, 1, 0))
for s in (-1, 1):
    curl(BK, [(s * 40, 1045, 316), (s * 54, 1085, 322), (s * 60, 1112, 336)], 28, 20, Y)
    curl(BK, [(s * 50, 1070, 345), (s * 76, 1096, 380), (s * 92, 1108, 412)], 34, 20, V((s * .5, 1, .2)))
    curl(BK, [(s * 40, 1080, 390), (s * 58, 1096, 425), (s * 64, 1092, 456)], 30, 18, V((s * .4, 1, 0)))
    curl(BK, [(s * 25, 1070, 430), (s * 38, 1076, 462), (s * 46, 1070, 486)], 24, 18, V((s * .4, 1, -.2)))
curl(BK, [(0, 1078, 318), (0, 1106, 355), (0, 1112, 398)], 46, 18, Y)
curl(BK, [(0, 1090, 395), (0, 1096, 440), (0, 1078, 494)], 34, 18, Y)
BD = Part('Beard', 'Head_System', P(0, 905, 490), HD.name)
for s in (-1, 1):
    curl(BD, [(s * 84, 970, 455), (s * 74, 935, 484), (s * 46, 908, 500), (s * 14, 896, 508)], 14, 12, V((s * .6, -1, -.4)))
    curl(BD, [(s * 30, 902, 492), (s * 24, 893, 510), (s * 12, 892, 526)], 14, 11, F)
curl(BD, [(0, 900, 491), (0, 888, 508), (0, 891, 535)], 26, 13, F)

# hat
HT = Part('Tengu_Tokin', 'Hat_System', P(0, 987, 310), HD.name)
ring_ = lambda r, g, k=1.: [P(sin(rad(45 * i + 22.5)) * r, 987 - cos(rad(45 * i + 22.5)) * r * k, g) for i in range(8)]
loft(HT, [ring_(43, 318), ring_(46.5, 313), ring_(42, 283), ring_(38, 278), [P(sin(rad(45 * i + 22.5)) * 3, 987 - cos(rad(45 * i + 22.5)) * 3, 257) for i in range(8)]], HAT)

# ================================================================ folded wings
BLUNT = ((0, .55), (.2, .85), (.5, 1), (.78, .88), (.93, .58), (1, .20))
for s, side in SIDES:
    W = Part('Wing_' + side, 'Wing_System', P(s * 34, 1052, 520), TO.name)
    nr = V((-s * .53, .85, .05)).normalized()
    ball(W, P(s * 40, 1062, 528), (27 * K, 20 * K, 42 * K), WING, 9, 7)
    for a, m, b, w, o in (((34, 1050, 535), (96, 1096, 482), (158, 1138, 420), 25, 0), ((38, 1056, 545), (100, 1096, 518), (158, 1132, 480), 20, .02), ((40, 1060, 552), (92, 1090, 545), (146, 1118, 526), 18, .04), ((38, 1060, 548), (66, 1080, 566), (102, 1096, 575), 17, .06)):
        lock(W, [P(s * a[0], *a[1:]) - nr * o, P(s * m[0], *m[1:]) - nr * o, P(s * b[0], *b[1:]) - nr * o], w * K, 8 * K, WING, up=nr, n=8, shape=BLUNT)
    for a, b, w in (((40, 1066, 520), (88, 1100, 486), 15), ((42, 1068, 532), (96, 1104, 522), 15), ((40, 1066, 542), (70, 1090, 562), 14)):
        for o in (.10, -.10):
            feather(W, P(s * a[0], *a[1:]) + nr * o, P(s * b[0], *b[1:]) + nr * o * .8, w * K, 6 * K, nr, tone('wing', 0, 3, 2.0, .8, .3), shape=((0, .7), (.3, 1), (.6, .9), (.82, .5)))

# ================================================================ streaks of the punch
HIDE = ['Eyelid_L', 'Eyelid_R']
for j in range(5):
    HIDE.append('Punch_Streak_%02d' % (j + 1))
    q = Part(HIDE[-1], 'FX_System', V((0, 0, 0)), ROOT)
    lock(q, [V((0, 0, 0)), V((0, .5, 0)), V((0, 1, 0))], .045, .045, tone('streak', 1, 3, 2.5, .5, .1), up=UP, n=4, shape=((0, .1), (.25, 1), (.6, .7), (1, .03)))
HIDE.append('Punch_Ring')
q = Part('Punch_Ring', 'FX_System', V((0, 0, 0)), ROOT)
torus(q, V((0, 0, 0)), F, .5, .035, ('streak', 3), 18, 4, .035)
result = build(HIDE)