"""Builds the Egyptian Sphinx: lion lying down with a pharaoh's head, striped nemes, cobra, false beard and royal collar.
Faces -Y, +X is the right side of the front view (its left), 3.7 units tall, on the ground (Z = 0).
Places are in pixels of the reference enlarged 4 times: dx from the middle of the FRONT view, sx across the SIDE view, gz down.
Rigid pieces over pivots, ready to be animated by turning them.
Run in an EMPTY scene: it only makes the model and its collections; render_egyptian_sphinx.py makes cameras, lights and images."""
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = BL + r"\_Region6\Egyptian Sphinx", 'Egyptian_Sphinx', 'ES_', 'Egyptian_Sphinx_Rig_Root'
PAL = {
    'sand':   ('8f6a3a', 'a8804a', 'be965a', 'd0ab70'),
    'light':  ('9c7541', 'b68e55', 'cca667', 'dfbf86'),
    'shade':  ('684724', '7e582f', '946c3d', 'a9814e'),
    'blue':   ('27325f', '323e74', '404e89', '5160a0'),
    'stripe': ('a18046', 'ba9755', 'ccaa66', 'dabc7a'),
    'gold':   ('7e5b22', '9e762c', 'bb923e', 'd4b05c'),
    'brown':  ('58321f', '70422a', '8a5537', 'a36c48'),
    'tuft':   ('4a2b1b', '5d3825', '714630', '86573c'),
    'teal':   ('1f4b58', '2b6271', '3a7a88', '5095a0'),
    'navy':   ('131a38', '1b254c', '263462', '334578'),
    'white':  ('cbbfa6', 'ded3bd', 'efe6d4', 'fbf6ea'),
    'amber':  ('3c1d0f', '562b15', '7a431d', 'a8682c'),
    'pupil':  ('0c0806', '140d0a', '1e1410', '2a1c16'),
}
M = {'Golden_Sandstone_Skin': 'sand', 'Light_Golden_Skin': 'light', 'Golden_Brown_Shadow': 'shade', 'Royal_Blue_Headdress': 'blue', 'Headdress_Yellow_Stripes': 'stripe',
     'Antique_Gold': 'gold', 'Dark_Brown_Details': 'brown tuft pupil', 'Dark_Amber_Eyes': 'amber white', 'Dark_Navy_Accents': 'navy', 'Collar_Teal': 'teal'}
MATERIAL = {k: PRE + n for n, ks in M.items() for k in ks.split()}
MATERIAL = {k: MATERIAL[k] for k in PAL}
GLOW, GRAD = {}, {}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
exec(open(BL + r"\_Kit\shapes_kit.py", encoding="utf-8").read())
K = 3.7 / 1305
GROUND = 1370
SIDES = ((1, 'Left'), (-1, 'Right'))


def P(dx, sx, gz):
    return V((dx * K, (sx - 760) * K, (GROUND - gz) * K))


def skin(name='sand', mid=1.5, k=1.2, var=.42):
    return tone(name, 0, 3, mid, k, var)


def ip(x, xs, ys):
    return float(np.interp(x, xs, ys))


def shake(seed, a=9):
    q = random.Random(seed)
    return q.uniform(-a, a), q.uniform(-a, a), q.uniform(-a, a)


# ================================================================ lion body
TO = Part('Main_Lion_Torso', 'Main_Lion_Torso', P(0, 1240, 1080), ROOT)
CH = Part('Chest_And_Shoulders', 'Chest_And_Shoulders', P(0, 820, 1040), 'Main_Lion_Torso')
N = 16


def ring(j, sx, top, bot, w, p=.80, a=11):
    out = []
    for k in range(N):
        c, s = sq(2 * pi * k / N, p)
        m = min(k, N - k)
        x, y, z = shake(j * 100 + m, a)
        if m in (0, N // 2):
            x = 0
        out.append(P(s * w + (x if k < N / 2 else -x), sx + y, (top + bot) / 2 - c * (bot - top) / 2 + z * .8))
    return out


def ridge(gz, lo, hi):
    return max(lo, min(hi, gz))


ST = ((398, 965, 1095, 120), (432, 870, 1150, 215), (490, 775, 1190, 268), (575, 700, 1235, 290), (670, 655, 1270, 292), (775, 672, 1295, 288), (895, 745, 1302, 282),
      (1030, 792, 1300, 274), (1165, 806, 1298, 258), (1285, 826, 1310, 246), (1385, 880, 1316, 228), (1458, 965, 1306, 190), (1500, 1060, 1240, 116))
rings = [ring(j, *r) for j, r in enumerate(ST)]
loft(CH, rings[:7], skin())
loft(TO, [[P(0, 790, 990).lerp(p, .93) for p in rings[5]]] + rings[6:], skin())

LIMB = {}
for s, side in SIDES:
    # ------------------------------------------------------------ front leg: upper arm, forearm, paw
    FL = Part('Front_Leg_' + side, 'Front_Leg_' + side, P(s * 230, 660, 960), 'Chest_And_Shoulders')
    rr = []
    for j, (gz, f, b, i, o) in enumerate(((728, 600, 800, 150, 268), (850, 545, 805, 150, 312), (985, 498, 800, 140, 324), (1110, 478, 790, 140, 325), (1200, 492, 765, 150, 320), (1290, 530, 738, 160, 318), (1370, 552, 728, 166, 314))):
        r = []
        for k in range(10):
            c, q = sq(2 * pi * (k + .5) / 10, .72)
            x, y, z = shake(900 + j * 20 + k, 9)
            r.append(P(s * ((i + o) / 2 + q * (o - i) / 2 + x), (f + b) / 2 - c * (b - f) / 2 + y, gz + (z if j < 6 else 0)))
        rr.append(r)
    loft(FL, rr, skin())
    FA = Part('Front_Forearm_' + side, 'Front_Leg_' + side, P(s * 238, 640, 1290), 'Front_Leg_' + side)
    rr = []
    for j, (sx, top, i, o) in enumerate(((690, 1200, 170, 308), (560, 1158, 152, 316), (455, 1176, 158, 312), (340, 1200, 150, 298), (235, 1216, 128, 294), (165, 1244, 118, 292))):
        w, c = (o - i) / 2, (o + i) / 2
        x, y, z = shake(700 + j, 7)
        low = (1370, 1370, 1370, 1370, 1350, 1300)[j]            # short below at the end, so it stays over the ground when she stands
        r = [(c - w * .45 + x, top), (c + w * .45 + x, top + 2), (c + w * .95, top + 42 + z), (c + w, min(top + 100, low - 20)), (c + w * .9, low), (c - w * .9, low), (c - w, min(top + 100, low - 20)), (c - w * .92, top + 40 - z)]
        rr.append([P(s * a, sx + y * (k % 3 - 1), b) for k, (a, b) in enumerate(r)])
    loft(FA, rr, skin())

    def paw(part, cx, half, back, front, top, seed):
        """four toes with grooves between them and a small claw in each"""
        w = half / 4
        hull(part, [P(s * (cx + a * half * q), y, z) for a in (-1, 1) for q, y, z in ((.42, back + 95, top - 20), (.50, back, top - 6), (.80, back + 80, top + 36), (.88, back, top + 34), (.60, front + 64, top + 18), (.84, front + 58, top + 46), (.9, front + 48, 1330), (.9, front + 52, 1370), (.92, back + 70, 1370), (.94, back + 60, top + 60))], skin('sand', 1.5, 1.2, .2), 3)
        for k in range(4):
            c = cx + (k * 2 - 3) * w * .98
            f = front + (12, 0, 3, 16)[k]
            q = w * .92
            t = top + (12, 0, 2, 13)[k]
            l = back - (6, 0, 0, 8)[k]
            hull(part, [P(s * (c + a), y, z) for a, y, z in ((0, l + 16, t - 2), (-q * .8, l - 12, t + 14), (q * .8, l - 12, t + 14), (-q * .62, f + 44, t + 2), (q * .62, f + 44, t + 2), (-q, f + 48, t + 42), (q, f + 48, t + 42),
                                                             (-q * .55, f + 13, t + 30), (q * .55, f + 13, t + 30), (0, f - 3, t + 66), (-q * .9, f + 10, 1350), (q * .9, f + 10, 1350), (-q * .8, f + 18, 1370), (q * .8, f + 18, 1370),
                                                             (-q, l - 12, t + 60), (q, l - 12, t + 60), (-q, l, 1370), (q, l, 1370))], skin('sand', 1.9, 1.1, .3), 3)
            hull(part, [P(s * (c + a), y, z) for a, y, z in ((-4, f + 6, 1347), (4, f + 6, 1347), (-6, f + 8, 1367), (6, f + 8, 1367), (0, f - 7, 1364), (0, f - 1, 1348))], ('shade', 0), 2)
    FP = Part('Front_Paw_' + side, 'Paws', P(s * 204, 200, 1330), 'Front_Forearm_' + side)
    paw(FP, 206, 108, 165, 38, 1238, 1)

    # ------------------------------------------------------------ hind leg: haunch, foot
    RL = Part('Rear_Leg_' + side, 'Rear_Leg_' + side, P(s * 230, 1310, 1040), 'Main_Lion_Torso')
    OL = [(1108, 985), (1160, 912), (1255, 884), (1350, 900), (1432, 972), (1488, 1075), (1486, 1185), (1446, 1318), (1310, 1330), (1188, 1238), (1122, 1120)]
    cen = (1300, 1070)
    lay = []
    for d, q, a in ((165, .96, 0), (262, 1.0, 5), (338, .74, 12), (366, .34, 10)):
        r = []
        for k, (x, z) in enumerate(OL):
            e = shake(500 + k + int(d) * 7, a)
            r.append(P(s * (d + e[0] * .6), cen[0] + (x - cen[0]) * q + e[1], cen[1] + (z - cen[1]) * q + e[2]))
        lay.append(r)
    loft(RL, lay, skin('sand', 1.85, 1.3, .4))
    RF = Part('Rear_Foot_' + side, 'Rear_Leg_' + side, P(s * 300, 1410, 1310), 'Rear_Leg_' + side)
    hull(RF, [P(s * a, y, z) for a, y, z in ((228, 1090, 1250), (372, 1090, 1252), (236, 1230, 1236), (362, 1230, 1238), (250, 1370, 1210), (350, 1370, 1210), (262, 1440, 1262), (342, 1440, 1262), (262, 1446, 1340), (342, 1446, 1340),
                                             (222, 1092, 1322), (378, 1092, 1322), (226, 1134, 1368), (374, 1134, 1368), (240, 1430, 1370), (366, 1430, 1370), (388, 1230, 1310), (374, 1360, 1300))], skin(), 3)
    HP = Part('Rear_Paw_' + side, 'Paws', P(s * 302, 1120, 1330), 'Rear_Foot_' + side)
    paw(HP, 302, 86, 1095, 986, 1246, 2)

# ---------------------------------------------------------------- tail, resting on the ground on its left side
tl = [(0, 1420, 985), (3, 1522, 1090), (30, 1592, 1210), (105, 1628, 1300), (235, 1618, 1338), (358, 1556, 1343), (428, 1450, 1343), (440, 1318, 1340)]
cv = Curve([P(*p) for p in tl], (0, .6, 1), 8)
rows = [(0, 46 * K, 50 * K), (.12, 40 * K, 42 * K), (.3, 34 * K, 35 * K), (.55, 30 * K, 30 * K), (.8, 27 * K, 27 * K), (1, 24 * K, 24 * K)]
tail, sk = chain(['Tail_%02d' % i for i in range(1, 6)], 'Tail', cv, rows, (0, .2, .4, .6, .8, 1), skin(), 'Main_Lion_Torso', 7, 1., 2, .03)
TT = Part('Tail_Tuft', 'Tail', P(440, 1318, 1340), 'Tail_05')
tube(TT, Curve([P(440, 1335, 1338), P(441, 1210, 1322), P(438, 1085, 1346)], (0, 0, 1), 6), [(0, 20 * K, 22 * K), (.13, 40 * K, 42 * K), (.4, 47 * K, 50 * K), (.68, 30 * K, 34 * K), (1, 1 * K, 1 * K)], skin('tuft', 1.6, 1.1, .5), 7)

# ================================================================ neck and head
HD = Part('Human_Pharaoh_Head', 'Human_Pharaoh_Head', P(0, 590, 690), 'Chest_And_Shoulders')
FC = Part('Face', 'Face', P(0, 440, 450), 'Human_Pharaoh_Head')
rr = []
for gz, f, b, w in ((560, 400, 700, 104), (640, 420, 720, 118), (720, 440, 740, 122), (800, 440, 760, 140)):
    rr.append([P(q * w, (f + b) / 2 - c * (b - f) / 2, gz) for c, q in (sq(2 * pi * (k + .5) / 12, .85) for k in range(12))])
loft(HD, rr, skin('sand', .9, 1.0, .35))
hull(HD, [P(a * w, y, z) for a in (-1, 1) for w, y, z in ((150, 590, 380), (150, 720, 380), (136, 572, 588), (140, 530, 700), (140, 760, 700), (150, 760, 420))], ('stripe', 0), 3)   # lining of the cloth

FACE = [  # half of each level: (dx, sx), from the middle to the ear
    (264, [(0, 318), (22, 319), (50, 325), (85, 339), (125, 368), (150, 420), (156, 520)]),
    (284, [(0, 311), (22, 312), (50, 318), (85, 331), (125, 360), (153, 412), (159, 520)]),
    (322, [(0, 304), (19, 305), (44, 311), (85, 322), (126, 350), (154, 406), (161, 520)]),
    (350, [(0, 303), (13, 306), (36, 331), (80, 335), (126, 357), (155, 408), (162, 520)]),
    (390, [(0, 286), (14, 291), (38, 330), (78, 331), (123, 350), (154, 402), (161, 520)]),
    (424, [(0, 268), (16, 277), (36, 318), (80, 316), (120, 344), (151, 402), (158, 520)]),
    (456, [(0, 252), (19, 263), (40, 302), (72, 314), (113, 347), (147, 405), (155, 520)]),
    (476, [(0, 278), (18, 285), (38, 302), (68, 313), (108, 349), (143, 408), (152, 520)]),
    (502, [(0, 290), (20, 293), (42, 301), (70, 317), (104, 353), (139, 412), (149, 520)]),
    (552, [(0, 303), (20, 304), (42, 311), (68, 325), (98, 360), (127, 420), (139, 520)]),
    (582, [(0, 297), (24, 298), (46, 307), (66, 331), (88, 371), (108, 430), (120, 520)]),
    (608, [(0, 316), (24, 317), (42, 328), (54, 357), (67, 400), (78, 455), (88, 530)]),
]
rr = []
for gz, h in FACE:
    r = h + [(h[-1][0], 610)]
    rr.append([P(-x, y, gz) for x, y in r[:0:-1]] + [P(x, y, gz) for x, y in r])
ZONE = ((2, 2, 2, 2, 2, 1, 1), (2, 2, 2, 2, 2, 1, 1), (3, 2, 1, 1, 1, 1, 1), (3, 1, 1, 2, 2, 1, 1), (3, 1, 3, 3, 2, 1, 1), (3, 1, 2, 2, 1, 1, 1), (0, 0, 2, 2, 1, 1, 1),
        (2, 2, 2, 2, 1, 1, 0), (2, 2, 2, 1, 1, 0, 0), (2, 2, 2, 1, 1, 0, 0), (2, 2, 1, 1, 0, 0, 0))    # shade of each plane: rows down, columns from the nose to the ear


def facecol(i, c, n):
    j, k = divmod(i, 15)
    return ('light', 0) if j > 10 else ('light', ZONE[j][min(6, (6 - k) if k < 7 else (k - 7) if k < 14 else 6)])


loft(FC, rr, facecol)
for s in (1, -1):                                              # wings of the nose
    hull(FC, [P(s * a, y, z) for a, y, z in ((14, 268, 446), (22, 262, 468), (40, 284, 458), (43, 300, 470), (36, 306, 440), (16, 300, 440), (14, 290, 477), (36, 300, 477))], skin('light', 1.3, 1.3, .2), 3)
up = [(0, 281, 513), (22, 281, 508), (44, 293, 516), (66, 317, 525), (22, 283, 526), (0, 280, 526)]
lo = [(0, 283, 527), (24, 284, 527), (56, 310, 527), (32, 294, 557), (0, 290, 559), (26, 283, 541), (0, 282, 541)]
for pts, c in ((up, ('shade', 2)), (lo, None)):
    hull(FC, [q for x, y, z in pts for m in (-1, 1) for q in (P(m * x, y, z), P(m * x * .9, y + 34, z))], c or skin('light', 1.3, 1.0, .1), 3)
decal(FC, FC, [[((-60) * K, (GROUND - 528.5) * K, 0), (0, (GROUND - 529) * K, 0), (60 * K, (GROUND - 528.5) * K, 0), (0, (GROUND - 525.5) * K, 0)]], (0, -1, 0), (1, 0, 0), ('shade', 0), .006)
nose = Part('_tmp', 'x', (0, 0, 0))                             # the decals of the eyes must fall on the face alone
del PARTS['_tmp']
nose.v, nose.f, nose.c = FC.v, FC.f, FC.c


def flat(part, s, pts, col, lift):
    out = [(s * x * K, (GROUND - z) * K) for x, z in pts]
    m = (sum(p[0] for p in out) / len(out), sum(p[1] for p in out) / len(out))
    decal(part, nose, [[(*m, 0), (*a, 0), (*b, 0)] for a, b in zip(out, out[1:] + out[:1])], (0, -1, 0), (1, 0, 0), col, lift, .1)


def cut(shape, frame):
    """shape inside frame, both convex outlines"""
    q = [(x, z, 0) for x, z in shape]
    for a, b in zip(frame, frame[1:] + frame[:1]):
        out = []
        side_ = [(b[0] - a[0]) * (p[1] - a[1]) - (b[1] - a[1]) * (p[0] - a[0]) for p in q]
        for i in range(len(q)):
            j = (i + 1) % len(q)
            if side_[i] >= 0:
                out.append(q[i])
            if (side_[i] >= 0) != (side_[j] >= 0):
                t = side_[i] / (side_[i] - side_[j])
                out.append(tuple(q[i][m] + (q[j][m] - q[i][m]) * t for m in range(3)))
        q = out
    return [p[:2] for p in q]


for s, side in SIDES:
    E = Part('Eye_' + side, 'Eye_' + side, P(s * 84, 335, 369), 'Face')
    flat(E, s, [(36, 385), (50, 366), (67, 350), (86, 345), (104, 350), (124, 366), (118, 384), (92, 391), (66, 391)], ('navy', 1), .010)
    flat(E, s, [(112, 366), (153, 374), (153, 382), (114, 385)], ('navy', 1), .011)
    W = [(46, 381), (62, 364), (84, 357), (104, 363), (116, 376), (98, 384), (66, 385)]
    flat(E, s, W, ('white', 2), .015)
    circ = lambda r, x=83, z=370: [(x + r * cos(2 * pi * (k + .5) / 12), z + r * sin(2 * pi * (k + .5) / 12)) for k in range(12)]
    flat(E, s, cut(circ(21), W), ('amber', 1), .019)
    flat(E, s, cut(circ(15.5), W), ('amber', 2), .022)
    flat(E, s, cut(circ(8.5), W), ('pupil', 0), .025)
    flat(E, s, [(83 - s * 9 + x, 362 + z) for x, z in ((-3, 0), (0, -3), (3, 0), (0, 3))], ('white', 3), .028)
    B = Part('Eyebrow_' + side, 'Face', P(s * 90, 325, 318), 'Face')
    for a, b in zip(((31, 321, 334), (60, 311, 326), (110, 303, 319), (131, 317, 332), (152, 350, 357)), ((60, 311, 326), (110, 303, 319), (131, 317, 332), (152, 350, 357), None)):
        if b:
            q = []
            for x, z0, z1 in (a, b):
                for z in (z0, z1):
                    c, n = ray(nose, P(s * x, 100, z), (0, 1, 0))
                    q += [c + V((0, -.020, 0)), c + V((0, .03, 0))]
            hull(B, q, tone('navy', 1, 3, 1.7, 1, .1), 1)

    # eyelid: turns on its upper edge and comes out of the face from top to bottom. At rest (eye open) it waits inside the face
    q = []
    LX = ((44, 380, 384), (56, 367, 387), (70, 359, 388), (84, 355, 388), (98, 359, 388), (110, 367, 385), (119, 375, 380))
    for d in (-.036, .0):
        for x, z0, z1 in LX:
            for k in (0, .45, .74, 1):
                z = z0 + (z1 - z0) * k
                q.append(ray(nose, P(s * x, 100, z), (0, 1, 0))[0] + V((0, d, 0)))
    h = ray(nose, P(s * 84, 100, 355), (0, 1, 0))[0] + V((0, -.036, 0))
    q = [h + V((0, .045, 0)) + Matrix.Rotation(rad(38), 3, 'X') @ (v - h) for v in q]
    f = [[i * 4 + k, i * 4 + k + 1, i * 4 + 5 + k, i * 4 + 4 + k] for i in range(6) for k in range(3)]
    f += [[v + 28 for v in g] for g in f]
    e = list(range(4)) + [i * 4 + 3 for i in range(1, 7)] + [26, 25, 24] + [i * 4 for i in range(5, 0, -1)]
    f += [[a, b, b + 28, a + 28] for a, b in zip(e, e[1:] + e[:1])]
    LD = Part('Eyelid_' + side, 'Eye_' + side, h + V((0, .045, 0)), 'Face')
    LD.solid(q, f, lambda i, c, n: ('navy', 1) if i < 18 and i % 3 == 2 else ('light', 2 if i % 3 else 1))
    # ------------------------------------------------------------ ear
    EA = Part('Ear_' + side, 'Human_Pharaoh_Head', P(s * 160, 530, 420), 'Human_Pharaoh_Head')
    OL = [(512, 350, 180), (538, 334, 194), (566, 344, 208), (579, 378, 213), (570, 420, 204), (550, 456, 190), (526, 478, 174), (508, 464, 166), (501, 428, 166), (504, 386, 171)]
    c = (540, 404, 188)
    f = lambda q, d: [P(s * (x + d), c[0] + (y - c[0]) * q, c[1] + (z - c[1]) * q) for y, z, x in OL]
    loft(EA, [f(.8, -42), f(1, -12), f(.97, 0), f(.70, -2), f(.56, -15)], lambda i, c_, n: ('shade', 2) if i == 41 else ('shade', 3) if 30 <= i < 40 else ('light', max(0, min(3, int(round(1.5 + 1.2 * n.z))))))
    hull(EA, [P(s * a, y, z) for a, y, z in ((172, 522, 392), (182, 545, 380), (184, 550, 412), (174, 530, 436), (160, 530, 400), (160, 540, 430))], ('light', 1), 2)

# ================================================================ nemes: bands that start at the forehead or beside the face and meet at the back
NE = Part('Nemes_Headdress', 'Nemes_Headdress', P(0, 640, 520), 'Human_Pharaoh_Head')
Bk = lambda g: ip(g, [66, 105, 200, 300, 420, 560, 612], [590, 700, 780, 840, 875, 882, 862])
W2 = lambda g: ip(g, [66, 165, 585, 612], [150, 217, 373, 373])


def back(x, g):
    return 735 + (Bk(g) - 735) * max(0, 1 - min(1, abs(x) / W2(g)) ** 2.3) ** .62


FR = (.22, .44, .66, .85, 1)


def wing(u):
    """line of the side of the cloth, u = 0 at the upper corner, 1 at the lower one"""
    g, w = 150 + 435 * u, 230 + 150 * u
    a = V((160 + 4 * min(1, u * 4) - 34 * max(0, u - .5) * 2, 500 + 74 * min(1, u * 3.4) - 20 * u, 290 + 295 * u))
    b = V((w, 580 - 22 * u, g))
    bow = 1 - min(1, u * 1.6)
    q = [a, a.lerp(b, .34) + V((-6, -4, -12)) * bow, a.lerp(b, .68) + V((-4, -4, -14)) * bow, b]
    g2 = 165 + 420 * u
    e = V((W2(g2), 735, g2))
    q += [b.lerp(e, .5) + V((3, 0, -3)), e]
    kn = V((44 + 6 * u, 870, 578 + 34 * u))
    for f in FR:
        p = e.lerp(kn, f)
        q.append(V((p.x, back(p.x, p.z), p.z)))
    return q


CEN = [(318, 243), (336, 183), (388, 112), (472, 68), (590, 64), (705, 106), 215, 330, 440, 530, 590]
E0 = wing(0)


def crown(t):
    k = max(0, 1 - t ** 1.6) ** .8
    out = []
    for i, (e, c) in enumerate(zip(E0, CEN)):
        if i < 6:
            out.append(V((e.x * t, e.y + (c[0] - e.y) * k, e.z + (c[1] - e.z) * k)))
        else:
            g = e.z + (c - e.z) * k
            out.append(V((e.x * t, back(e.x * t, g), g)))
    return out


NK, NJ = 7, 13
lines = [crown(k / NK) for k in range(NK)] + [wing(j / NJ) for j in range(NJ + 1)]
cols = ['stripe' if k % 2 == 0 else 'blue' for k in range(NK)] + ['blue' if j % 2 == 0 else 'stripe' for j in range(NJ)]
vs, fs, fc, idx = [], [], [], {}


def vid(p):
    k = tuple(round(x, 2) for x in p)
    if k not in idx:
        idx[k] = len(vs)
        vs.append(P(*p))
    return idx[k]


for s in (1, -1):
    m = lambda p: vid((p.x * s if abs(p.x) > .01 else 0, p.y, p.z))
    for a, b, c in zip(lines, lines[1:], cols):
        for i in range(len(a) - 1):
            q = list(dict.fromkeys(m(p) for p in (a[i], a[i + 1], b[i + 1], b[i])))
            if len(q) > 2:
                fs.append(q)
                fc.append(c)
    low = lines[-1][3:]                                         # underside
    inn = [V((p.x * .40 if i < 5 else p.x * .9, p.y + (650 - p.y) * (.35 if i < 5 else .25), p.z + 62)) for i, p in enumerate(low)]
    for i in range(len(low) - 1):
        fs.append([m(low[i]), m(low[i + 1]), m(inn[i + 1]), m(inn[i])])
        fc.append('under')
NE.solid(vs, fs, lambda i, c, n: ('stripe', 0 if n.z < -.5 else 1) if fc[i] == 'under' else (fc[i], max(0, min(3, int(round((1.9 if fc[i] == 'stripe' else 1.5) + .9 * n.z + R.uniform(-.25, .25)))))))

for s, side in SIDES:                                           # the two ends that fall over the chest
    L = Part('Nemes_Lappet_' + side, 'Nemes_Headdress', P(s * 230, 560, 590), 'Nemes_Headdress')
    n = 15
    rr = []
    for k in range(n + 1):
        g = 584 + (986 - 584) * k / n
        w = ip(g, [584, 640, 690, 740, 870, 925, 960, 986], [379, 322, 287, 266, 244, 226, 200, 168])
        f = ip(g, [584, 650, 760, 880, 986], [552, 498, 438, 398, 372])
        d = ip(g, [584, 690, 850, 986], [4, 62, 74, 38])          # the outer edge goes back, around the chest
        t = ip(g, [584, 640, 986], [70, 60, 34])
        rr.append([P(s * 110, f - 4, g), P(s * 132, f - 4, g), P(s * 134, f + 2, g), P(s * (134 + (w - 134) * .55), f + 2 + d * .25, g), P(s * w, f + d, g), P(s * w * .96, f + d + t, g), P(s * 112, f + t, g)])
    loft(L, rr, lambda i, c, nn: ('stripe', 2) if i >= n * 7 else ('stripe', 3 if i % 7 == 0 else 1) if i % 7 in (0, 1, 5, 6) else ('stripe', 2 if i % 7 < 4 else 1) if (i // 7) % 2 == 0 else ('blue', 2 if i % 7 < 4 else 1))

PT = Part('Nemes_Tail', 'Nemes_Headdress', P(0, 850, 600), 'Nemes_Headdress')
n = 9
tube(PT, Curve([P(0, 826, 580), P(0, 884, 648), P(0, 962, 752)], (0, 1, .6), 6), [(k / n, (44 - 14 * k / n) * K, (57 - 12 * k / n) * K) for k in range(n + 1)],
     lambda i, c, nn: ('stripe', 1) if i >= n * 8 else ('stripe' if (i // 8) % 2 else 'blue', max(0, min(3, int(round(1.6 + nn.z))))), 8, .85)

BA = Part('Nemes_Gold_Band', 'Nemes_Headdress', P(0, 420, 280), 'Nemes_Headdress')
half = [(0, 304, 240, 279), (46, 311, 241, 279), (92, 328, 246, 282), (132, 358, 249, 289), (159, 400, 254, 310), (171, 448, 260, 356), (174, 498, 276, 378), (172, 552, 306, 380)]
full = [(-a, b, c, d) for a, b, c, d in half[:0:-1]] + half
loft(BA, [[P(a, b, c), P(a, b - 3, d), P(a * .9, b + 26, d), P(a * .9, b + 26, c)] for a, b, c, d in full], lambda i, c, n: ('gold', (3, 2, 3)[i // 4 % 3] if i % 4 == 0 else 1))

# ================================================================ cobra
UR = Part('Uraeus_Cobra', 'Uraeus_Cobra', P(0, 330, 240), 'Nemes_Headdress')
lev = [(268, 300, 25), (236, 290, 29), (200, 290, 34), (158, 306, 48), (122, 322, 56), (94, 328, 48), (72, 322, 28)]
rr = []
for g, y, w in lev:
    rr.append([P(-w, y + 6, g), P(-w * .80, y, g), P(-10, y + (5 if w > 40 else 0), g), P(-8, y - 7, g), P(8, y - 7, g), P(10, y + (5 if w > 40 else 0), g), P(w * .80, y, g), P(w, y + 6, g), P(w * .55, y + 30, g), P(-w * .55, y + 30, g)])
loft(UR, rr, lambda i, c, n: ('blue', 1) if i < 60 and i % 10 in (1, 5) and i // 10 in (3, 4) else ('gold', 3 if i % 10 == 3 else max(1, min(3, int(round(1.9 + n.z))))))
hull(UR, [P(m * a, y, z) for m in (-1, 1) for a, y, z in ((20, 338, 62), (30, 312, 70), (25, 268, 80), (13, 252, 90), (24, 284, 102), (22, 336, 100), (13, 296, 53))], tone('gold', 0, 3, 1.8, 1.2, .1), 3)
for m in (-1, 1):
    hull(UR, [P(m * a, y, z) for a, y, z in ((24, 276, 80), (30, 288, 76), (29, 290, 84), (31, 284, 80), (20, 284, 80))], ('pupil', 1), 1)
    torus(UR, P(m * 62, 336, 166), (m * .25, -1, .25), (34 * K, 21 * K), 9 * K, tone('gold', 0, 3, 1.8, 1.2, .1), 10, 5, 11 * K, (1, 0, 0))
tube(UR, Curve([P(0, 330, 175), P(0, 360, 135), P(0, 390, 108), P(0, 500, 74)], (0, 0, 1), 4), [(0, 9 * K, 15 * K), (.5, 8 * K, 14 * K), (1, 3 * K, 6 * K)], tone('gold', 1, 3, 1.9, 1, .1), 6)

# ================================================================ false beard
BE = Part('Ceremonial_Beard', 'Ceremonial_Beard', P(0, 345, 610), 'Face')
bz = lambda x, f, b, g0, g1: [P(-x * .72, f, g0), P(x * .72, f, g0), P(x, f + 14, g0 + (g1 - g0) * .2), P(x, b, g1), P(-x, b, g1), P(-x, f + 14, g0 + (g1 - g0) * .2)]
loft(BE, [bz(56, 293, 388, 598, 598), bz(54, 291, 382, 628, 628)], tone('gold', 1, 3, 2.1, 1, .1))
loft(BE, [bz(50, 298, 374, 624, 624), bz(47, 288, 352, 700, 704), bz(42, 272, 328, 770, 780), bz(37, 256, 308, 822, 836)], tone('blue', 0, 3, 1.4, 1, .1))
target = Part('_tmp', 'x', (0, 0, 0))
del PARTS['_tmp']
target.v, target.f, target.c = list(BE.v), list(BE.f), list(BE.c)
line = lambda a, b, w=1.5: [((a[0]) * K, (GROUND - a[1] - w) * K, 0), (b[0] * K, (GROUND - b[1] - w) * K, 0), (b[0] * K, (GROUND - b[1] + w) * K, 0), (a[0] * K, (GROUND - a[1] + w) * K, 0)]
zz = []
for k in range(7):
    a, b = 640 + k * 25, 665 + k * 25
    w0, w1 = 31 - k * 1.3, 30 - k * 1.3
    zz += [line((-w0, a), (w1, b)), line((w0, a), (-w1, b))]
decal(BE, target, zz, (0, -1, 0), (1, 0, 0), ('stripe', 2), .006, .3)
hull(BE, [P(m * a, y, z) for m in (-1, 1) for a, y, z in ((40, 252, 812), (40, 312, 826), (36, 228, 838), (34, 238, 862), (38, 300, 846), (28, 262, 872))], tone('gold', 1, 3, 2.1, 1, .1), 3)

# ================================================================ royal collar
CO = Part('Egyptian_Royal_Collar', 'Egyptian_Royal_Collar', P(0, 640, 760), 'Chest_And_Shoulders')
rim = [(0, 386, 1052), (105, 394, 1036), (200, 424, 985), (268, 490, 905), (300, 560, 826), (300, 640, 762), (266, 722, 724), (196, 800, 708), (102, 854, 718), (0, 874, 732)]
ins = [(0, 436, 742), (52, 444, 734), (92, 474, 712), (114, 526, 684), (120, 580, 658), (118, 632, 640), (108, 686, 630), (84, 736, 626), (44, 772, 626), (0, 784, 626)]
NS = 30


def half_line(pts):
    c = smooth(pts, 10)
    l = [0]
    for a, b in zip(c, c[1:]):
        l.append(l[-1] + (b - a).length)
    out = []
    for k in range(NS + 1):
        d = l[-1] * k / NS
        i = max(0, min(len(c) - 2, int(np.searchsorted(l, d)) - 1))
        out.append(c[i].lerp(c[i + 1], (d - l[i]) / max(1e-6, l[i + 1] - l[i])))
    return out


A_, B_ = half_line(ins), half_line(rim)
loop = lambda h: h + [V((-p.x, p.y, p.z)) for p in h[NS - 1:0:-1]]
A_, B_ = loop(A_), loop(B_)
NT = len(A_)
cut_ = [(0, 'gold'), (.055, 'teal'), (.20, 'gold'), (.245, 'teal'), (.39, 'gold'), (.435, 'brown'), (.57, 'gold'), (.615, 'blue'), (.75, 'gold'), (.795, 'brown'), (.95, 'gold')]
q = [x for x, _ in cut_] + [1.0]
mid = V((0, 640, 900))


def on(k, f, h):
    a, b = A_[k], B_[k]
    p = a.lerp(b, f)
    o = V((p.x, (p.y - 640) * .9, -60)).normalized()
    return P(*(p + o * (26 * sin(pi * f) + h)))


vs, fs, cc = [], [], []
for j, (f, c) in enumerate(cut_):                              # gold bands stand above the stones
    h = 5 if c == 'gold' else 0
    for g in (f, q[j + 1]):
        vs += [on(k, g, h) for k in range(NT)]
R_ = len(vs) // NT
for r in range(R_ - 1):
    c = cut_[r // 2][1] if r % 2 == 0 else 'gold'
    for k in range(NT):
        fs.append([r * NT + k, r * NT + (k + 1) % NT, (r + 1) * NT + (k + 1) % NT, (r + 1) * NT + k])
        cc.append((c, (2 if c == 'gold' and r % 2 == 0 else 1) if c == 'gold' else (2, 1)[k % 2] if c != 'brown' else (3, 1)[k % 2]))
CO.solid(vs, fs, lambda i, c, n: cc[i])
rv = [P(*p) for p in B_]
RM = []
for k in range(NT):                                             # thick gold rim
    t = (rv[(k + 1) % NT] - rv[k - 1]).normalized()
    o = V((B_[k].x, (B_[k].y - 640) * .9, 0)).normalized()
    o = V((o.x, o.y, .25)).normalized()
    u = t.cross(o).normalized()
    RM.append([rv[k] + (o * cos(2 * pi * i / 6) * 13 + u * sin(2 * pi * i / 6) * 14) * K for i in range(6)])
CO.solid([p for r in RM for p in r], [[k * 6 + i, k * 6 + (i + 1) % 6, (k + 1) % NT * 6 + (i + 1) % 6, (k + 1) % NT * 6 + i] for k in range(NT) for i in range(6)], tone('gold', 0, 3, 1.9, 1.1, .15))

result = build()


# ================================================================ collections and materials as asked
def arrange():
    top, mod = bpy.data.collections[NAME], bpy.data.collections[NAME + '_Model']
    top.name = 'Egyptian_Sphinx_Root'
    for c in list(mod.children):
        mod.children.unlink(c)
    root = bpy.data.objects[ROOT]
    mod.objects.unlink(root)
    top.objects.link(root)
    bpy.data.collections.remove(mod)
    for n in ('Main_Lion_Torso', 'Chest_And_Shoulders', 'Human_Pharaoh_Head', 'Face', 'Eye_Left', 'Eye_Right', 'Nemes_Headdress', 'Uraeus_Cobra', 'Ceremonial_Beard', 'Egyptian_Royal_Collar',
              'Front_Leg_Left', 'Front_Leg_Right', 'Rear_Leg_Left', 'Rear_Leg_Right', 'Paws', 'Tail', 'Cameras', 'Lighting'):
        top.children.link(bpy.data.collections.get(n) or bpy.data.collections.new(n))
    for m in bpy.data.materials:
        if m.name.startswith(PRE):
            b = next(x for x in m.node_tree.nodes if x.type == 'BSDF_PRINCIPLED')
            au = 'Antique' in m.name
            b.inputs['Roughness'].default_value = .45 if au else .8
            b.inputs['Metallic'].default_value = .2 if au else 0
            b.inputs['Specular IOR Level'].default_value = .4 if au else .2
            b.inputs['Emission Strength'].default_value = 0
    bpy.context.view_layer.update()


arrange()
