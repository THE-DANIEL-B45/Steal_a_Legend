"""Builds the Frost Titan (Ice Golem): a giant of compacted ice with horns, a crystal beard, shoulder armour full of crystals and a spear in its right hand.
1 unit = 1 stud, faces -Y. P(dx, sx, gy): pixels of the reference: dx from the middle of the FRONT view, sx across the SIDE view, gy down."""
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = BL + r"\_Region5\Ice Golem", 'Frost_Titan', 'FT_', 'Frost_Titan_Root'
PAL = {
    'frost': ('7486bc', '94a5d2', 'b4c2e6', 'dce6f8'),
    'ice':   ('5468a4', '6c82bc', '8a9fd2', 'aabce6'),
    'slate': ('33498c', '435ca4', '566fb8', '6e87cc'),
    'deep':  ('17275c', '213672', '2c458a', '3a56a0'),
    'navy':  ('101c44', '172856', '1f346a', '294280'),
}
MATERIAL = {'frost': 'FT_Ice_Armor', 'ice': 'FT_Ice_Main', 'slate': 'FT_Ice_Shadow', 'deep': 'FT_Ice_Deep', 'navy': 'FT_Ice_Spear'}
GLOW = {}
GRAD = {'cry':  ('FT_Ice_Crystal', [(0, '0a5cc0'), (.3, '1488e4'), (.55, '1fb8fa'), (.8, '5cdcff'), (1, 'b4f6ff')], (.1, 2.2)),
        'cloth': ('FT_Ice_Crystal_Dark', [(0, '0c3f94'), (.5, '1466c4'), (1, '1c8ce0')], (.6, 3)),
        'beard': ('FT_Ice_Beard', [(0, 'f0f6fe'), (.35, 'c4d6f2'), (.7, '86c0f0'), (1, '3cc4f8')], (.7, 2.5)),
        'eye':  ('FT_Ice_Eyes_Emission', [(0, '0a90e8'), (.5, '10dcff'), (1, 'd8ffff')], (-.8, .5)),
        'fx':   ('FT_Ice_Rune_Emission', [(0, '1496f0'), (.5, '46dcff'), (1, 'f0ffff')], (-.8, .8))}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
exec(open(BL + r"\_Kit\shapes_kit.py", encoding="utf-8").read())
K = .0165


def P(dx, sx, gy):
    return V((dx * K, (sx - 1105) * K, (824 - gy) * K))


def px(*rows):
    return [(x, h * K, w * K) for x, h, w in rows]


FROST, ICE, SLATE, DEEP, NAVY = tone('frost', 0, 3, 1.7, 1.3, .3), tone('ice', 0, 3, 1.5, 1.4, .35), tone('slate', 0, 3, 1.5, 1.4, .35), tone('deep', 0, 3, 1.5, 1.3, .35), tone('navy', 0, 3, 1.4, 1.2, .3)
SIDES = ((-1, 'R'), (1, 'L'))
F, UP = V((0, -1, 0)), V((0, 0, 1))


def H(part, pts, col, flat=4):
    """solid from pixel points"""
    hull(part, [P(*p) for p in pts], col, flat)


def st(part, c, r, col, n=16, seed=0):
    """ice boulder: centre and radii in pixels (x, y, z)"""
    rock(part, P(*c), [q * K for q in r], col, n, seed)


def shard(part, root, tip, w, flat=.8, lo=.15, hi=.75, wide=.42, foot=.62, m=6, seed=0, turn=.25, name='cry'):
    """crystal with clear facets: each face has its own brightness, lighter towards the tip"""
    q = random.Random(seed * 31 + 5)
    root, tip = V(root), V(tip)
    d = tip - root
    L = d.length
    d.normalize()
    a = d.cross(F)
    a = a.normalized() if a.length > .15 else V((1, 0, 0))
    b = d.cross(a)
    v, t = [], []
    for x, k in ((0, foot), (wide, 1)):
        for i in range(m):
            g = 2 * pi * (i + turn) / m
            z = x + (q.uniform(-.07, .07) if x else 0)
            v.append(root + d * L * z + (a * cos(g) + b * sin(g) * flat) * w * k)
            t.append(z)
    v.append(tip)
    t.append(1)
    f = [[i, (i + 1) % m, m + (i + 1) % m, m + i] for i in range(m)] + [[m + i, m + (i + 1) % m, 2 * m] for i in range(m)] + [list(range(m))]

    def col(i, c, n):
        e = lo + (hi - lo) * (.5 + .38 * n.z + .22 * (n.x * .6 - n.y * .5)) + q.uniform(-.13, .13) + (.14 if i >= m else 0)
        return name, {j: max(0, min(1, e + .30 * t[j] - .08)) for j in range(len(v))}
    part.solid(v, f, col)


def gem(part, c, d, w, h, depth, up=UP, name='cry', long=1.):
    """cut diamond that sits on a surface, facing d; long stretches its lower half"""
    a, b, d = around(c, d, up)
    c = V(c)
    v = [c + b * h, c + a * w, c - b * h * long, c - a * w, c + d * depth + b * h * .12, c - d * depth * .8]
    f = [[0, 1, 4], [1, 2, 4], [2, 3, 4], [3, 0, 4], [1, 0, 5], [2, 1, 5], [3, 2, 5], [0, 3, 5]]
    e = [.95, .55, .25, .72, .5, .4, .2, .4]
    part.solid(v, f, lambda i, cc, n: (name, {j: e[i] + (.15 if j == 0 else 0) for j in range(6)}))


EMPTIES.append(('Anim_Corpo', P(0, 1108, 590), ROOT))

# ================================================================ hips, belt and cloth
PV = Part('Pelvis', 'Body', P(0, 1108, 590), 'Anim_Corpo')
H(PV, [(a * s, b, g) for s in (-1, 1) for a, b, g in ((28, 1078, 572), (28, 1140, 572), (40, 1085, 596), (40, 1134, 596), (20, 1080, 618), (20, 1136, 618), (6, 1076, 624), (6, 1140, 624))], NAVY)
for s, _ in SIDES:
    H(PV, [(s * a, b, g) for a, b, g in ((8, 1062, 568), (8, 1064, 592), (30, 1062, 562), (30, 1064, 588), (47, 1078, 556), (50, 1080, 578), (12, 1074, 566), (40, 1088, 556), (12, 1076, 592), (42, 1090, 582))], ICE)
    H(PV, [(s * a, b, g) for a, b, g in ((44, 1074, 555), (50, 1080, 580), (44, 1142, 555), (50, 1136, 580), (38, 1084, 555), (38, 1132, 555), (42, 1086, 582), (42, 1130, 582), (54, 1108, 566))], SLATE)
    H(PV, [(s * a, b, g) for a, b, g in ((8, 1154, 568), (8, 1152, 592), (30, 1154, 562), (30, 1152, 588), (47, 1138, 556), (50, 1136, 578), (12, 1142, 566), (40, 1128, 556), (12, 1140, 592), (42, 1126, 582))], ICE)
for y, d in ((1062, F), (1154, -F)):
    armor(PV, P(0, y, 579), d, [(0, 23 * K), (17 * K, 0), (0, -24 * K), (-17 * K, 0)], 6 * K, 6 * K, FROST, inset=.28)
    gem(PV, P(0, y, 579) + d * 6 * K, d, 9.5 * K, 13 * K, 5 * K)
CL = tone('deep', 0, 3, 1.5, .8, .3)


def cloth(names, y, d, spread, rows, back):
    """strips of blue cloth, cut in an upper and a lower joint. spread: how far they hang from the legs"""
    up_ = Part(names[0], 'Body', P(0, y, 588), 'Pelvis')
    lo_ = Part(names[1], 'Body', P(0, y + spread * .45 * -d.y * -1 if False else y + spread * .5, 645), names[0])
    for x, w, end, z, v in rows:
        yy = lambda g: y + spread * ((g - 588) / 124) ** 1.0 + z * (1 if back else -1)
        for q, g0, g1 in ((up_, 588, 646), (lo_, 640, end)):
            pts = [(x - w, yy(g0), g0), (x + w, yy(g0), g0)]
            pts += [(x + w * .98, yy(g1 - 14), g1 - 14), (x, yy(g1), g1), (x - w * .98, yy(g1 - 18), g1 - 18)] if q is lo_ else [(x + w, yy(g1), g1), (x - w, yy(g1), g1)]
            panel(q, [P(*p) for p in pts], .07, (0, 1, .1), 'cloth', [v] * 2 + [min(1, v + .25)] * (len(pts) - 2))


cloth(('Cloth_Front', 'Cloth_Front_Low'), 1064, F, -4, ((1, 9.5, 712, 3, .62), (-11.5, 5.5, 690, 0, .30), (14, 6.5, 688, 0, .38), (3, 15, 676, -4, .0)), False)
cloth(('Cloth_Back', 'Cloth_Back_Low'), 1152, -F, 26, ((0, 10, 712, 3, .62), (-13, 5.5, 688, 0, .35), (13, 5.5, 692, 0, .30), (4, 13, 728, -4, .0)), True)

# ================================================================ waist and chest
BD = Part('Body', 'Body', P(0, 1108, 572), 'Pelvis')
seg(BD, P(0, 1108, 588), P(0, 1108, 524), px((0, 27, 29), (.5, 27, 28), (1, 33, 38)), NAVY, n=9, p=.8)
for g in (560, 546):
    for s in (-1, 1):
        H(BD, [(s * a, b, g + c) for a, b, c in ((2, 1081, -6), (2, 1081, 5), (20, 1084, -6), (18, 1084, 5), (28, 1096, -5), (10, 1077, 0), (3, 1090, 0))], DEEP)
CH = Part('Chest', 'Chest_Armor', P(0, 1110, 545), 'Body')
rr = []
for g, w, a, b in ((548, 30, 1080, 1140), (530, 43, 1070, 1156), (505, 54, 1062, 1166), (478, 59, 1062, 1168), (450, 58, 1070, 1166), (428, 46, 1080, 1158), (414, 30, 1092, 1144)):
    rr.append([P(w * sq(2 * pi * (k + .5) / 12, .85)[1] * R.uniform(.94, 1.05), (a + b) / 2 - (b - a) / 2 * sq(2 * pi * (k + .5) / 12, .85)[0] * R.uniform(.96, 1.04), g + R.uniform(-5, 5)) for k in range(12)])
loft(CH, rr, lambda i, c, n: (ICE if c.z > P(0, 0, 452).z else SLATE)(i, c, n))
for s in (-1, 1):                                           # breast plates and ribs
    H(CH, [(s * a, b, g) for a, b, g in ((4, 1064, 470), (52, 1074, 456), (58, 1078, 486), (46, 1064, 508), (20, 1056, 516), (4, 1056, 505), (26, 1052, 484), (44, 1080, 470), (10, 1076, 510))], SLATE)
    H(CH, [(s * a, b, g) for a, b, g in ((6, 1062, 512), (42, 1064, 512), (50, 1078, 508), (40, 1070, 532), (18, 1064, 546), (4, 1064, 540), (24, 1056, 522), (10, 1084, 540))], DEEP)
    H(CH, [(s * a, b, g) for a, b, g in ((56, 1090, 470), (62, 1110, 476), (57, 1136, 470), (56, 1094, 512), (58, 1112, 520), (50, 1140, 512), (44, 1110, 536), (46, 1100, 470))], SLATE)
    for a, b, c, w in (((26, 1076, 436), (56, 1064, 452), (.4, -.5, .6), 9), ((28, 1072, 450), (60, 1062, 476), (.4, -.7, .3), 10), ((24, 1084, 424), (55, 1080, 432), (.3, -.4, .9), 10), ((22, 1070, 464), (46, 1056, 490), (.4, -.8, .2), 9)):     # frosty mane round the neck
        feather(CH, P(s * a[0], *a[1:]), P(s * b[0], *b[1:]), w * K, 7 * K, (s * c[0], c[1], c[2]), FROST, shape=((0, .6), (.35, 1), (.75, .75)))
    H(CH, [(s * a, b, g) for a, b, g in ((4, 1130, 410), (30, 1120, 414), (52, 1128, 432), (50, 1154, 446), (30, 1168, 448), (4, 1172, 436), (28, 1140, 408), (8, 1110, 420), (44, 1112, 440))], FROST)
BC = Part('Back_Crystal_Control', 'Back_Crystals', P(0, 1160, 470), 'Chest')
gd = lambda a, b, w, t, n, v0=.0, v1=1.: feather(BC, P(*a), P(*b), w * K, t * K, n, 'beard', v0, v1, shape=((0, .35), (.32, 1), (.62, .82), (.86, .4)))
gd((0, 1162, 404), (0, 1166, 552), 19, 11, (0, 1, .1), .25, 1.05)
gem(BC, P(0, 1178, 446), (0, 1, .25), 9 * K, 30 * K, 6 * K, long=1.25)
for s in (-1, 1):
    gd((s * 18, 1160, 462), (s * 40, 1160, 412), 14, 10, (s * .2, 1, .3), .5, 1.1)
    gd((s * 12, 1166, 510), (s * 45, 1160, 460), 13, 10, (s * .3, 1, .1), .4, .95)
    gd((s * 14, 1168, 490), (s * 18, 1160, 542), 12, 9, (s * .2, 1, -.1), .3, .8)
    gd((s * 30, 1162, 500), (s * 40, 1148, 546), 12, 9, (s * .5, 1, -.1), .2, .8)
    gd((s * 34, 1160, 486), (s * 60, 1146, 446), 11, 9, (s * .5, 1, .1), .4, 1.05)
    gd((s * 8, 1166, 440), (s * 24, 1166, 402), 11, 10, (s * .1, 1, .5), .1, .8)
    shard(BC, P(s * 44, 1146, 452), P(s * (62 if s < 0 else 46), 1132, 336 if s < 0 else 348), 14 * K, .7, seed=4 + s, wide=.5)
    shard(BC, P(s * 30, 1158, 446), P(s * 40, 1178, 398), 9 * K, .8, seed=14 + s)

# ================================================================ head
NK = Part('Neck', 'Head', P(0, 1098, 448), 'Chest')
seg(NK, P(0, 1112, 462), P(0, 1078, 436), px((0, 26, 28), (1, 20, 21)), DEEP, up=UP, n=8)
HD = Part('Head', 'Head', P(0, 1086, 446), 'Neck')
H(HD, mirror and [(s * a, b, g) for s in (-1, 1) for a, b, g in ((0, 1062, 398), (12, 1060, 404), (22, 1062, 422), (24, 1076, 428), (22, 1096, 422), (12, 1100, 408), (0, 1104, 406), (20, 1058, 432), (0, 1048, 420), (22, 1096, 452), (14, 1060, 458), (0, 1100, 460))], FROST, 3)
H(HD, [(s * a, b, g) for s in (-1, 1) for a, b, g in ((18, 1052, 430), (18, 1053, 450), (6, 1049, 432), (6, 1050, 462), (12, 1052, 464), (16, 1070, 440))], NAVY, 3)          # dark hollow of the eyes and mouth
for s in (-1, 1):                                           # brow, nose guard, cheeks
    H(HD, [(s * a, b, g) for a, b, g in ((0, 1040, 436), (0, 1046, 418), (12, 1046, 420), (26, 1054, 420), (27, 1056, 427), (14, 1043, 432), (4, 1039, 441), (0, 1056, 440), (24, 1066, 424))], FROST, 2)
    H(HD, [(s * a, b, g) for a, b, g in ((0, 1038, 436), (5, 1041, 437), (6.5, 1041, 450), (0, 1036, 452), (0, 1043, 459), (5, 1046, 454), (0, 1056, 446), (5, 1054, 446))], FROST, 2)
    H(HD, [(s * a, b, g) for a, b, g in ((10, 1045, 450), (20, 1050, 442), (25, 1058, 440), (22, 1054, 462), (13, 1046, 474), (9, 1046, 462), (18, 1066, 458), (16, 1043, 455))], FROST, 2)
    for a, b, w in (((20, 1058, 432), (45, 1066, 424), 8), ((20, 1062, 444), (42, 1070, 448), 7), ((14, 1070, 408), (34, 1088, 402), 6)):
        feather(HD, P(s * a[0], *a[1:]), P(s * b[0], *b[1:]), w * K, 6 * K, (s * .2, -.8, .6), FROST, shape=((0, .8), (.4, 1), (.8, .55)))
gem(HD, P(0, 1050, 412), (0, -1, .35), 8 * K, 14 * K, 7 * K)
EY = Part('Eyes', 'Head', HD.origin, 'Head')
LD = Part('Eyelids', 'Head', HD.origin, 'Head')
for s in (-1, 1):
    c, d = P(s * 12, 1049, 441), V((s * .15, -1, 0)).normalized()
    eye(EY, LD, c, d, (6.6 * K, 4.6 * K), s, .38, [(1.25, ('eye', Same(.12)), 0, 0), (1, ('eye', Same(.55)), 0, 0), (.55, ('eye', Same(1)), 0, .3 * K)], ('ice', 1), back=.06, lift=.02, step=.012)
for s, side in SIDES:                                       # horns: five blocks, each narrower
    HN = Part('Horn_' + side, 'Horns', P(s * 17, 1078, 418), 'Head')
    q = Curve([P(s * a, b, g) for a, b, g in ((14, 1074, 422), (30, 1084, 415), (39, 1092, 398), (36, 1088, 380), (25, 1074, 369), (14, 1060, 366))], (0, -1, 0), 6)
    for i in range(5):
        a, b = i / 5, (i + 1) / 5
        r = lambda x: 12 - 6.5 * x
        tube(HN, q, px((a - .02, r(a) * .86, r(a) * .86), (a + .03, r(a) * 1.06, r(a) * 1.06), (b - .03, r(b) * 1.04, r(b) * 1.04), (b + .01, r(b) * .8, r(b) * .8)) if i < 4 else px((a - .02, r(a) * .9, r(a) * .9), (a + .04, r(a), r(a)), (.95, 4, 4), (1.02, .8, .8)), SLATE if i % 2 == 0 else DEEP, 6)
for nm, rows in (('Beard_Center', ((0, 1046, 458, 0, 1036, 545, 17, .0),)), ('Beard_L', ((13, 1050, 452, 20, 1044, 530, 12, .15), (24, 1056, 450, 36, 1052, 498, 9, .3), (10, 1041, 462, 13, 1036, 500, 8, -.1))),
                 ('Beard_R', ((-13, 1050, 452, -20, 1044, 530, 12, .15), (-24, 1056, 450, -36, 1052, 498, 9, .3), (-10, 1041, 462, -13, 1036, 500, 8, -.1)))):
    q = Part(nm, 'Head', P(rows[0][0], 1052, 460), 'Head')
    for a, b, g, a2, b2, g2, w, v in rows:
        feather(q, P(a, b, g), P(a2, b2, g2), w * K, 8 * K, (a2 * .012, -1, .1), 'beard', v, v + .85, bend=.05, shape=((0, .5), (.25, .92), (.48, 1), (.76, .62), (.9, .3)))

# ================================================================ shoulders: a wall and a shelf of frosted ice, with crystals growing between them
for s, side in SIDES:
    SH = Part('Shoulder_' + side, 'Shoulder_Armor', P(s * 66, 1110, 478), 'Chest')
    st(SH, (s * 72, 1112, 474), (26, 36, 30), DEEP, 20, 3)
    H(SH, [(s * a, b, g) for a, b, g in ((58, 1072, 440), (70, 1072, 432), (82, 1074, 440), (80, 1070, 500), (56, 1072, 498), (58, 1152, 442), (70, 1154, 434), (82, 1150, 442), (80, 1156, 500), (56, 1152, 498), (74, 1110, 431), (62, 1110, 432))], FROST)
    H(SH, [(s * a, b, g) for a, b, g in ((58, 1066, 484), (58, 1068, 504), (112, 1070, 484), (110, 1072, 507), (118, 1086, 480), (114, 1088, 506), (118, 1140, 478), (114, 1138, 506), (112, 1156, 484), (110, 1154, 506), (58, 1160, 484), (58, 1156, 504), (88, 1064, 487), (88, 1164, 487))], FROST)
    H(SH, [(s * a, b, g) for a, b, g in ((80, 1070, 456), (80, 1070, 492), (104, 1074, 492), (80, 1086, 460), (100, 1086, 492), (84, 1066, 486))], FROST)
    H(SH, [(s * a, b, g) for a, b, g in ((80, 1154, 452), (80, 1156, 492), (106, 1152, 492), (80, 1138, 456), (102, 1138, 492), (84, 1160, 484))], ICE)
    SC = Part('Shoulder_Crystal_Control_' + side, 'Ice_Crystals', P(s * 92, 1112, 486), SH.name)
    st(SC, (s * 90, 1112, 480), (20, 30, 14), lambda i, c, n: ('cry', Same(.25 + .25 * n.z + R.uniform(-.1, .1))), 16, 5)
    big = ((100, 1128, 482), (102, 1152, 382), 19) if s > 0 else ((-86, 1130, 480), (-92, 1152, 392), 17)
    shard(SC, P(*big[0]), P(*big[1]), big[2] * K, .85, seed=1, wide=.5)
    shard(SC, P(s * 90, 1112, 484), P(s * 90, 1112, 415), 13 * K, .85, seed=2 + s, wide=.5)
    shard(SC, P(s * 98, 1090, 488), P(s * 100, 1082, 452), 12 * K, .9, seed=6 + s, lo=.45, hi=1, foot=.8)
    shard(SC, P(s * 96, 1140, 484), P(s * 122, 1182, 462), 12 * K, .9, seed=8 + s)
    shard(SC, P(s * 104, 1112, 486), P(s * 126, 1104, 466), 9 * K, .9, seed=9 + s)

# ================================================================ arms
ARM = {'R': ((-74, 1112, 488), (-93, 1112, 546), (-119, 1048, 541)), 'L': ((74, 1112, 488), (101, 1118, 545), (124, 1098, 596))}
for s, side in SIDES:
    A, B, C = ARM[side]
    U = Part('UpperArm_' + side, 'Arm_' + ('Left' if s > 0 else 'Right'), P(*A), 'Shoulder_' + side)
    seg(U, P(*A), P(*B), px((0, 24, 23), (.3, 27, 25), (.75, 23, 22), (1, 18, 18)), DEEP, n=8, p=.85)
    st(U, (A[0] * .45 + B[0] * .55 + s * 6, A[1] - 6, 512), (19, 24, 20), SLATE, 14, 7)
    shard(U, P(s * 96, 1130, 520), P(s * 116, 1150, 504), 8 * K, .9, seed=22 + s)
    E = Part('Elbow_' + side, U.group, P(*B), U.name)
    st(E, B, (19, 21, 19), NAVY, 14, 2)
    L = Part('Forearm_' + side, U.group, P(*B), U.name)
    if s > 0:
        seg(L, P(*B), P(*C), px((-.05, 20, 18), (.3, 34, 28), (.8, 38, 32), (1.02, 26, 24)), SLATE, n=8, p=.8)
        H(L, [(a, b, g) for a, b, g in ((92, 1086, 540), (100, 1078, 532), (122, 1086, 534), (100, 1140, 532), (124, 1136, 536), (92, 1130, 545), (140, 1070, 584), (156, 1080, 596), (158, 1128, 596), (142, 1140, 588), (118, 1066, 588), (112, 1072, 600), (150, 1078, 606), (150, 1130, 606), (108, 1140, 598), (134, 1062, 592), (146, 1108, 562))], FROST)
        shard(L, P(134, 1110, 584), P(146, 1118, 520), 19 * K, .9, seed=3, wide=.48, lo=.25, hi=.9)
        shard(L, P(124, 1100, 562), P(122, 1092, 514), 9 * K, .9, seed=33)
        shard(L, P(136, 1126, 586), P(152, 1172, 556), 13 * K, .85, seed=34)
        shard(L, P(98, 1126, 556), P(72, 1138, 540), 11 * K, .9, seed=35)
        shard(L, P(100, 1118, 584), P(84, 1130, 588), 9 * K, .9, seed=36)
    else:
        seg(L, P(*B), P(*C), px((-.08, 20, 20), (.25, 27, 25), (.7, 30, 27), (1, 22, 20)), SLATE, up=UP, n=8, p=.8)
        H(L, [(a, b, g) for a, b, g in ((-104, 1108, 520), (-122, 1106, 530), (-90, 1098, 516), (-84, 1070, 512), (-104, 1056, 508), (-128, 1060, 514), (-140, 1062, 534), (-138, 1064, 562), (-124, 1066, 574), (-126, 1104, 560), (-118, 1050, 512), (-140, 1082, 540))], FROST)
        shard(L, P(-122, 1090, 545), P(-150, 1108, 508), 14 * K, .9, seed=3, wide=.48, lo=.25, hi=.9)
        shard(L, P(-104, 1090, 528), P(-104, 1112, 488), 9 * K, .9, seed=33)
        shard(L, P(-112, 1096, 556), P(-124, 1134, 562), 12 * K, .85, seed=34)
        shard(L, P(-94, 1076, 552), P(-72, 1072, 570), 11 * K, .9, seed=35)
    HA = Part('Hand_' + side, U.group, P(*C), L.name)
    if s > 0:
        H(HA, [(a, b, g) for a, b, g in ((108, 1072, 592), (146, 1072, 592), (150, 1130, 592), (108, 1130, 592), (106, 1074, 616), (152, 1070, 622), (154, 1132, 622), (106, 1130, 616), (128, 1064, 604))], DEEP)
        FI, FT_, TH = Part('Fingers_L', U.group, P(144, 1100, 618), HA.name), Part('FingerTips_L', U.group, P(152, 1100, 640), 'Fingers_L'), Part('Thumb_L', U.group, P(106, 1078, 604), HA.name)
        for k in range(3):
            y = 1078 + 22 * k
            H(FI, [(a, y + b, g) for b in (-10.4, 10.4) for a, g in ((120, 612), (148, 608), (161, 626), (160, 644), (140, 646), (132, 630))], ICE, 2)
            H(FT_, [(a, y + b, g) for b in (-9.6, 9.6) for a, g in ((161, 640), (158, 654), (142, 670), (118, 668), (114, 656), (132, 650), (140, 636))], SLATE, 2)
        H(TH, [(a, b, g) for b in (1058, 1078) for a, g in ((92, 602), (112, 600), (114, 624), (104, 638), (92, 636), (87, 618))], SLATE, 2)
    else:
        H(HA, [(a, b, g) for a, b, g in ((-140, 1048, 514), (-104, 1048, 514), (-142, 1048, 566), (-106, 1048, 566), (-146, 1022, 510), (-118, 1024, 508), (-148, 1022, 568), (-120, 1024, 568), (-150, 1030, 540))], DEEP)
        FI, TH = Part('Fingers_R', U.group, P(-142, 1024, 540), HA.name), Part('Thumb_R', U.group, P(-108, 1036, 520), HA.name)
        for k in range(3):                                  # three thick fingers close round the shaft
            g = 520 + 19.5 * k
            H(FI, [(a, b, g + c) for c in (-9, 9) for a, b in ((-138, 1030), (-150, 1026), (-155, 1010), (-138, 1010))] + [(-158, 1016, g)], SLATE, 2)
            H(FI, [(a, b, g + c) for c in (-9, 9) for a, b in ((-154, 1010), (-147, 994), (-120, 990), (-108, 995), (-116, 1001), (-138, 1003))] + [(-134, 984, g), (-150, 998, g)], ICE if k == 0 else SLATE, 2)
            H(FI, [(a, b, g + c) for c in (-8, 8) for a, b in ((-112, 991), (-102, 1002), (-103, 1016), (-115, 1014), (-117, 1000))], DEEP, 2)
        H(TH, [(a, b, g) for g in (500, 516) for a, b in ((-104, 1040), (-92, 1030), (-92, 1000), (-100, 986), (-112, 988), (-116, 1010), (-116, 1034))], ICE, 2)

# ================================================================ spear
X, Y = -127, 1012
T = lambda a, g, b=0: P(X + a, Y + b, g)
GR = Part('Spear_Grip', 'Ice_Spear', T(0, 538), 'Hand_R')
for g in (499, 508, 572, 581):
    drum(GR, T(0, g), UP, 11.5 * K, 7 * K, ICE if g in (499, 581) else SLATE, 6, .25)
drum(GR, T(0, 540), UP, 9 * K, 62 * K, NAVY, 6, .05)
SP = Part('Ice_Spear', 'Ice_Spear', T(0, 538), 'Spear_Grip')
seg(SP, T(0, 772), T(0, 448), px((0, 8, 8), (1, 8, 8)), NAVY, n=6)
for g, r, h in ((612, 11.5, 8), (621, 9.5, 8), (632, 12, 13), (692, 11.5, 8), (701, 9.5, 8), (711, 11.5, 8), (466, 11, 9), (452, 10.5, 16)):
    drum(SP, T(0, g), UP, r * K, h * K, ICE, 6, .25, turn=R.uniform(0, 1))
for a in (0, 90, 180, 270):                                 # small lights along the shaft
    d = V((sin(rad(a)), -cos(rad(a)), 0))
    for g in (660, 480, 740):
        gem(SP, T(0, g) + d * 7.4 * K, d, 2.6 * K, 8 * K, 2.4 * K, name='fx')
H(SP, [(X + a, Y + b, g) for a, b, g in ((-11, 0, 764), (11, 0, 764), (0, -11, 764), (0, 11, 764), (-9, -9, 780), (9, -9, 780), (9, 9, 780), (-9, 9, 780), (-14, 0, 790), (14, 0, 790), (0, 14, 790), (0, -14, 790), (0, 0, 824), (4, 0, 822), (-4, 0, 822))], ICE, 2)
H(SP, [(X + a, Y + b, g) for a, b, g in ((-9, -9, 446), (9, -9, 446), (9, 9, 446), (-9, 9, 446), (-15, 0, 432), (15, 0, 432), (0, -14, 428), (0, 14, 428), (0, -12, 416), (0, 12, 416), (-12, 0, 420), (12, 0, 420))], ICE, 2)
for s in (-1, 1):
    H(SP, [(X + s * a, Y + b, g) for a, b, g in ((2, -10, 440), (2, 10, 440), (4, -10, 422), (4, 10, 422), (29, -7, 418), (29, 7, 418), (26, -6, 406), (26, 6, 406), (30, 0, 424), (22, 0, 408))], FROST, 2)
    H(SP, [(X + s * a, Y + b, g) for a, b, g in ((22, -6, 420), (22, 6, 420), (31, -5, 420), (31, 5, 420), (24, 0, 398), (29, 0, 402))], FROST, 2)
    H(SP, [(X + b, Y + s * a, g) for a, b, g in ((2, -9, 438), (2, 9, 438), (4, -9, 422), (4, 9, 422), (22, -5, 420), (22, 5, 420), (18, 0, 400), (24, 0, 412))], FROST, 2)
    shard(SP, T(s * 9, 428, -6), T(s * 21, 384, -9), 5 * K, .9, seed=50 + s, lo=.4, hi=1)
    shard(SP, T(s * 9, 428, 6), T(s * 18, 392, 9), 5 * K, .9, seed=52 + s, lo=.4, hi=1)
SX = Part('Spear_Crystal', 'Ice_Spear', T(0, 426), 'Ice_Spear')
v = [T(0, 428), T(0, 286)] + [T(a, g, b) for a, g, b in ((-24, 376, 0), (0, 380, -13), (24, 376, 0), (0, 380, 13))]
SX.solid(v, [[0, 3, 2], [0, 4, 3], [0, 5, 4], [0, 2, 5], [1, 2, 3], [1, 3, 4], [1, 4, 5], [1, 5, 2]],
         lambda i, c, n: ('cry', [{0: .10, 1: 0, 2: .30, 3: .06, 4: .3, 5: .06}, {0: .2, 1: 0, 2: 0, 3: .22, 4: .5, 5: .2}, {0: .10, 3: .06, 4: .3, 5: .06}, {0: .2, 5: .22, 2: .5}, {1: 1, 2: .9, 3: .42}, {1: .95, 3: .60, 4: 1}, {1: 1, 4: .9, 5: .42}, {1: .95, 5: .6, 2: 1}][i]))

# ================================================================ legs
LEGS = {'R': ((-33, 1106, 594), (-62, 1084, 672), (-78, 1106, 770)), 'L': ((33, 1110, 594), (72, 1092, 672), (92, 1116, 770))}
for s, side in SIDES:
    A, B, C = LEGS[side]
    grp = 'Leg_' + ('Left' if s > 0 else 'Right')
    lr = lambda t, dx=0, dy=0, dz=0, a=A, b=B: (a[0] + (b[0] - a[0]) * t + s * dx, a[1] + (b[1] - a[1]) * t + dy, a[2] + (b[2] - a[2]) * t + dz)
    TG = Part('Thigh_' + side, grp, P(*A), 'Pelvis')
    seg(TG, P(*lr(-.1)), P(*lr(1)), px((0, 24, 21), (.3, 26, 24), (.7, 24, 22), (1, 19, 18)), DEEP, n=8, p=.85)
    for u, dx, dy, r, c, q in ((.22, 5, -3, (31, 35, 31), ICE, 1), (.30, 2, 10, (28, 30, 30), SLATE, 3), (.70, 4, -2, (27, 30, 25), ICE, 4), (.72, 0, 8, (24, 26, 24), SLATE, 5)):
        st(TG, lr(u, dx, dy), r, c, 15, q * 7 + s)
    shard(TG, P(*lr(.62, 20, 6, 0)), P(*lr(.42, 36, 16, -18)), 9 * K, .9, seed=60 + s)
    KN = Part('Knee_' + side, grp, P(*B), TG.name)
    st(KN, B, (23, 23, 19), NAVY, 14, 4)
    LL = Part('LowerLeg_' + side, grp, P(*B), TG.name)
    lo = lambda t, dx=0, dy=0, dz=0: lr(t, dx, dy, dz, B, C)
    seg(LL, P(*lo(.08)), P(*lo(1.0)), px((0, 20, 19), (.3, 29, 27), (.7, 30, 28), (1, 28, 26)), SLATE, n=8, p=.85)
    st(LL, lo(.42, 2, -5), (30, 30, 27), ICE, 18, 8 + s)
    st(LL, lo(.40, -2, 16), (24, 22, 28), SLATE, 14, 12)
    for u, w, h, c in ((.62, 32, 15, ICE), (.93, 37, 16, ICE)):     # two layered shells over the shin
        x, y, g = lo(u)
        H(LL, [(x + a, y + b, g + z) for a, b, z in ((-w * .55, -w * .95, -h * .55), (w * .55, -w * .95, -h * .55), (0, -w * 1.1, -h * .9), (-w * .9, -w * .35, -h * .8), (w * .9, -w * .35, -h * .8), (-w, w * .45, -h * .5), (w, w * .45, -h * .5),
                                                         (-w * 1.05, -w * .3, h * .8), (w * 1.05, -w * .3, h * .8), (-w * .6, -w * 1.12, h * .75), (w * .6, -w * 1.12, h * .75), (0, -w * 1.25, h * .35), (-w * .9, w * .6, h), (w * .9, w * .6, h), (0, w * .9, h), (0, w * .75, -h * .6))], c, 3)
    # crystals: the big one over the knee, a cluster behind the shin
    kc = lo(-.04, 10, -26)
    gem(LL, P(*kc), (s * .45, -1, .1), 17 * K, 26 * K, 11 * K, long=1.35)
    shard(LL, P(*lo(.10, 14, -12)), P(*lo(-.12, 24, -16)), 9 * K, .9, seed=70 + s)
    shard(LL, P(*lo(.52, 0, 22)), P(*lo(.02, 0, 32)), 14 * K, .8, seed=72 + s)
    shard(LL, P(*lo(.90, 12, 24)), P(*lo(.40, 24, 34)), 12 * K, .8, seed=74 + s)
    shard(LL, P(*lo(1.0, -10, 26)), P(*lo(.62, -16, 36)), 10 * K, .8, seed=76 + s)
    shard(LL, P(*lo(.95, 26, 4)), P(*lo(.52, 34, 6)), 10 * K, .8, seed=78 + s)
    FO = Part('Foot_' + side, grp, P(*C), LL.name)
    x, y = C[0], C[1]
    H(FO, [(x + a, y + b, g) for a, b, g in ((-30, 34, 770), (30, 34, 770), (-40, 50, 824), (40, 50, 824), (-43, -16, 824), (43, -16, 824), (-32, -22, 768), (32, -22, 768), (0, 57, 800), (0, 34, 764), (0, -24, 762), (-39, 14, 790), (39, 14, 790))], DEEP)
    H(FO, [(x + s * a, y + b, g) for a, b, g in ((-34, -8, 784), (30, -8, 780), (0, -18, 770), (-42, -14, 806), (44, -10, 804), (-30, -44, 802), (32, -46, 800), (4, -54, 794), (-34, -30, 812), (38, -30, 812), (0, 0, 776))], ICE)
    H(FO, [(x + s * a, y + b, g) for a, b, g in ((-42, -20, 804), (44, -18, 802), (-46, -30, 824), (50, -26, 824), (-32, -66, 824), (40, -68, 824), (6, -82, 824), (-22, -56, 804), (28, -56, 802), (4, -62, 802), (0, -14, 796))], SLATE)
    shard(FO, P(x, y + 44, 818), P(x + s * 2, y + 48, 768), 13 * K, .8, seed=80 + s)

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
    shard(q, o * .22, o * R.uniform(.55, .85) + V((0, 0, R.uniform(.5, .95))), .13, .9, .4, 1., seed=100 + k, m=5)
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
result = build(HIDE)