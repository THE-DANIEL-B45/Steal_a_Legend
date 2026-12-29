"""Builds Ammit, the Sacred Devourer: a small biped with a crocodile's face, a golden lion's mane and Egyptian jewels. 1 unit = 1 stud, faces -Y.
P(dx, sx, gy): pixels of the reference: dx from the middle of the FRONT view, sx across the SIDE view (front to back), gy down."""
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = BL + r"\_Region6\Ammit", 'Ammit', 'AT_', 'Ammit_Root'
PAL = {
    'teal':  ('1a454e', '285f68', '387a80', '559a98'),
    'turq':  ('1c7c78', '2ca096', '4cc0ae', '86dcc8'),
    'cream': ('9c8058', 'c4a87c', 'dec698', 'f4e6c2'),
    'mane':  ('7c451a', 'aa682a', 'ce8e40', 'ecba66'),
    'brown': ('2e180e', '442616', '5c3620', '78492c'),
    'gold':  ('94661a', 'c8942c', 'ecc04e', 'ffe896'),
    'lapis': ('1c1a54', '2a2a7e', '3e40a6', '5a5ec8'),
    'mouth': ('3c0e10', '5e181a', '8a2c2a', 'b04a40'),
    'tooth': ('c8b894', 'e4d8b8', 'f6eed8', 'ffffff'),
    'claw':  ('8c7a60', 'b4a284', 'd2c4a8', 'ece2cc'),
}
MATERIAL = {'teal': 'AT_Teal_Skin', 'turq': 'AT_Turquoise', 'cream': 'AT_Cream_Belly', 'mane': 'AT_Mane', 'brown': 'AT_Brows', 'gold': 'AT_Gold', 'lapis': 'AT_Lapis', 'mouth': 'AT_Mouth', 'tooth': 'AT_Teeth', 'claw': 'AT_Claws'}
GLOW = {}
GRAD = {'eye':   ('AT_Yellow_Eyes', [(0, 'e08a10'), (.5, 'ffc424'), (1, 'fff4a0')], (-.8, .9)),
        'magic': ('AT_Magic', [(0, 'f0a018'), (.5, 'ffd04a'), (1, 'fffbd8')], (-.9, .6))}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
exec(open(BL + r"\_Kit\shapes_kit.py", encoding="utf-8").read())
K = .0132


def P(dx, sx, gy):
    return V((dx * K, (sx - 838) * K, (608 - gy) * K))


def px(*rows):
    return [(x, h * K, w * K) for x, h, w in rows]


TEAL, TURQ, CREAM, MANE, GOLD = tone('teal', 0, 3, 1.4, 1.1, .35), tone('turq', 0, 3, 1.5, .9, .3), tone('cream', 0, 3, 1.8, .9, .25), tone('mane', 0, 3, 1.5, 1.1, .5), tone('gold', 0, 3, 1.7, 1., .2)
TOOTH, CLAW = tone('tooth', 1, 3, 2.1, .7), tone('claw', 0, 3, 1.8, .9)
SIDES = ((-1, 'R'), (1, 'L'))
F = V((0, -1, 0))
Z = random.Random(8)
EMPTIES.append(('Anim_Corpo', P(0, 838, 520), ROOT))


def scale(part, c, d, r, col=TURQ, n=4, k=1.25):
    dot(part, part, V(c) - V(d).normalized() * 1.2, d, r * K, r * K * k, col, (0, 0, 1), n, .025, .05)


# ================================================================ torso
TC = Curve([P(0, 842, 572), P(0, 834, 530), P(0, 828, 482), P(0, 832, 430), P(0, 838, 380), P(0, 838, 352)], F)
SKN = lambda i, c, n: (CREAM if i % 18 in (0, 1, 2, 15, 16, 17) and c.z < P(0, 0, 412).z else TEAL)(i, c, n)
(HP, CH), SK = chain(['Hips', 'Chest'], 'Body', TC, px((0, 20, 24), (.08, 40, 50), (.2, 52, 74), (.36, 58, 80), (.52, 58, 76), (.68, 52, 68), (.84, 44, 60), (1, 36, 44)), (0, .40, 1), SKN, 'Anim_Corpo', 18, .95, 4, .05)
for s in (-1, 1):
    for g, a, r in ((440, 118, 8), (456, 128, 7), (468, 112, 8), (484, 126, 7), (500, 114, 7), (425, 134, 7)):
        x = (572 - g) / 220
        p, n, t = SK.at(x, s * a)
        scale(HP if x < .4 else CH, p, -n, r)
    for k in range(7):                                      # ridge of the back, two rows
        x = .30 + .085 * k
        p, n, t = SK.at(x, 180 - s * 9)
        hull(HP if x < .4 else CH, [p + t * 7 * K, p - t * 8 * K, p + n * 9 * K - t * 5 * K, p - n * .03 + V((s * 6 * K, 0, 0)), p - n * .03 - V((s * 6 * K, 0, 0))], TEAL, 2)

# ================================================================ legs
for s, side in SIDES:
    U = Part('UpperLeg_' + side, 'Legs', P(s * 48, 842, 512), 'Hips')
    seg(U, P(s * 46, 844, 494), P(s * 56, 836, 556), px((0, 22, 20), (.15, 36, 32), (.45, 42, 40), (.75, 40, 39), (1, 28, 28)), TEAL, n=11)
    for x, y, g, r in ((82, 800, 518, 9), (92, 822, 534, 7), (70, 796, 536, 7), (95, 850, 516, 8), (92, 868, 536, 6)):
        scale(U, P(s * x, y, g), V((s * -(x - 52), 842 - y, 0)), r)
    L = Part('LowerLeg_' + side, 'Legs', P(s * 56, 838, 548), U.name)
    seg(L, P(s * 55, 838, 540), P(s * 53, 847, 590), px((0, 30, 30), (.4, 29, 29), (1, 24, 24)), TEAL, n=11)
    A = Part('Anklet_' + side, 'Anklets', P(s * 53, 846, 575), L.name)
    cuff(A, P(s * 53, 846, 584), P(s * 53.5, 845, 565), (30 * K, 29 * K), GOLD, ('gold', 0), 14, 1, marks=9)
    FT = Part('Foot_' + side, 'Paws', P(s * 53, 848, 582), L.name)
    hull(FT, [P(s * 55 + a, b, g) for a, b, g in ((-22, 872, 608), (22, 872, 608), (-26, 850, 608), (26, 850, 608), (-28, 806, 608), (30, 806, 608), (-20, 868, 586), (20, 868, 586), (-24, 848, 582), (24, 848, 582), (-22, 815, 589), (24, 815, 589))], TEAL, 3)
    for k in range(4):
        x = s * 56 + (k - 1.5) * 15.5
        hull(FT, [P(x + a, b - (2 - abs(k - 1.5)) * 3, g) for a, b, g in ((-8, 812, 608), (8, 812, 608), (-7.5, 793, 608), (7.5, 793, 608), (-7, 810, 591), (7, 810, 591), (-6, 795, 596), (6, 795, 596), (0, 789, 603))], TEAL, 2)
        horn(FT, P(x, 795 - (2 - abs(k - 1.5)) * 3, 601), P(x, 780 - (2 - abs(k - 1.5)) * 3, 606), 4.6 * K, CLAW, 1)

# ================================================================ arms
ARMS = {}
for s, side in SIDES:
    a, b, c = P(s * 66, 850, 392), P(s * 96, 852, 438), P(s * 114, 842, 474)
    ARMS[side] = (a, b, c)
    U = Part('UpperArm_' + side, 'Arms', a, 'Chest')
    seg(U, a - (b - a).normalized() * .20, b + (b - a).normalized() * .06, px((0, 18, 18), (.2, 31, 30), (.55, 31, 30), (1, 25, 24)), TEAL, n=10)
    for x, y, g, r in ((100, 838, 402, 8), (104, 856, 412, 7), (88, 822, 408, 7), (96, 870, 402, 7)):
        scale(U, P(s * x, y, g), V((s * -(x - 74), 852 - y, 0)), r)
    for g, L_ in ((400, 16), (412, 20), (424, 15)):         # fins of the elbow
        e = a.lerp(b, (g - 392) / 46) + V((s * 24 * K, .10, 0))
        horn(U, e, e + V((s * L_ * K * .8, .10, L_ * K * .9)), 6 * K, TEAL, .6)
    L = Part('LowerArm_' + side, 'Arms', b, U.name)
    d = (c - b).normalized()
    seg(L, b - d * .08, c + d * .05, px((0, 25, 24), (1, 20, 19)), TEAL, n=10)
    W = Part('Bracelet_' + side, 'Bracelets', b.lerp(c, .4), L.name)
    cuff(W, b.lerp(c, -.10), b.lerp(c, .78), (28.5 * K, 27.5 * K), GOLD, ('gold', 0), 14, 1, marks=9)
    H = Part('Hand_' + side, 'Arms', c, L.name)
    hull(H, [c + V((s * x * K, y * K, -z * K)) for x, y, z in ((-14, -14, 0), (-14, 14, 0), (16, -14, 0), (16, 14, 0), (-17, -17, 14), (-14, 14, 16), (20, -15, 14), (20, 12, 16), (-13, -14, 26), (16, -12, 27), (-10, 8, 25), (15, 8, 26))], TEAL, 3)
    for k, (x, y, L_) in enumerate(((-13, -13, 15), (-1, -16, 18), (11, -13, 17), (18, -2, 14))):
        q = c + V((s * x * K, y * K, -21 * K))
        e = q + V((s * .03, -.05, -L_ * K))
        hull(H, [q + V((i * 6 * K, j * 6 * K, 0)) for i in (-1, 1) for j in (-1, 1)] + [e + V((i * 4.6 * K, j * 4.6 * K, 0)) for i in (-1, 1) for j in (-1, 1)], TEAL, 2)
        horn(H, e + V((0, 0, .02)), e + V((0, -.03, -11 * K)), 4 * K, CLAW, 1)

# ================================================================ head
HD = Part('Head', 'Head', P(0, 846, 356), 'Chest')
hull(HD, mirror(P(0, 792, 238), P(34, 792, 241), P(60, 818, 246), P(71, 846, 282), P(70, 850, 312), P(60, 860, 352), P(56, 784, 300), P(44, 773, 270), P(0, 768, 262), P(28, 770, 262), P(50, 800, 328), P(0, 870, 236), P(0, 872, 352), P(56, 866, 252)), TEAL, 3)
hull(HD, mirror(P(0, 704, 304), P(18, 704, 303), P(31, 712, 304), P(26, 716, 293), P(0, 712, 291), P(35, 718, 317), P(0, 708, 321), P(44, 752, 323), P(56, 795, 324), P(54, 790, 292), P(34, 768, 270), P(27, 742, 286), P(0, 742, 283), P(0, 770, 264), P(20, 770, 266)), TEAL, 3)
for s, _ in SIDES:
    hull(HD, [P(s * a, b, g) for a, b, g in ((9, 703, 300), (27, 706, 300), (29, 716, 291), (10, 714, 288), (18, 702.5, 306), (26, 726, 292), (12, 726, 288), (30, 712, 307))], TEAL, 2)     # nose
    disc(HD, P(s * 17, 703, 300), V((s * .25, -1, .25)), 5.5 * K, 4 * K, ('brown', 0), .03, (0, 0, 1), 7)
    hull(HD, [P(s * a, b, g) for a, b, g in ((36, 730, 319), (50, 768, 316), (59, 794, 309), (71, 826, 296), (80, 848, 314), (76, 852, 350), (60, 806, 350), (48, 792, 334), (36, 732, 326))], CREAM, 3)          # cheek
    hull(HD, [P(s * a, b, g) for a, b, g in ((8, 768, 266), (22, 762, 270), (46, 768, 263), (64, 798, 254), (60, 812, 246), (40, 782, 250), (12, 774, 256), (30, 762, 262), (52, 776, 254))], TEAL, 2)            # brow bone
    BR = tone('brown', 0, 3, 1.6, .9)
    hull(HD, [P(s * a, b, g) for a, b, g in ((12, 757, 269), (15, 753, 260), (32, 753, 253), (52, 768, 246), (64, 788, 243), (56, 774, 256), (34, 754, 264), (30, 762, 252), (54, 780, 244))], BR, 2)
    for a, b, g in ((30, 757, 254), (44, 764, 249), (58, 780, 245)):
        horn(HD, P(s * a, b + 3, g + 5), P(s * (a + 15), b + 9, g - 9), 7.5 * K, BR, .8)
    for x, y, g, r in ((60, 800, 280, 4.5), (64, 814, 272, 4), (62, 806, 292, 4), (40, 748, 300, 4), (44, 758, 296, 3.6)):
        scale(HD, P(s * x, y, g), (-s, .35, 0), r)
    ball(HD, P(s * 70, 846, 246), (13 * K, 9 * K, 18 * K), TEAL, 9, 5)
    ball(HD, P(s * 72, 841, 246), (8 * K, 6.5 * K, 11.5 * K), tone('teal', 0, 1, .3, .6), 8, 5)
hull(HD, mirror(P(0, 716, 320), P(28, 720, 320), P(50, 790, 322), P(0, 795, 322), P(26, 722, 324), P(46, 788, 328), P(0, 720, 324), P(0, 790, 328)), ('mouth', 0), 2)
for s in (-1, 1):
    for k in range(8):
        t = k / 7
        a = P(s * (8 + 24 * min(1, t * 3) + 18 * max(0, t - .33)), 710 + 8 * min(1, t * 3) + 88 * max(0, t - .33) ** 1.0, 319 + 3 * t)
        L_ = (8, 9, 14, 8, 10, 8, 9, 7)[k]
        horn(HD, a, a + V((0, .01, -L_ * K)), 4 * K, TOOTH, 1)
JW = Part('Jaw_Lower', 'Face', P(0, 818, 328), 'Head')
hull(JW, mirror(P(0, 719, 344), P(20, 719, 342), P(29, 723, 341), P(31, 725, 352), P(0, 720, 356), P(41, 764, 336), P(51, 806, 330), P(50, 818, 352), P(40, 775, 358), P(0, 770, 362), P(0, 822, 360), P(20, 726, 358)), CREAM, 3)
hull(JW, mirror(P(0, 724, 342), P(22, 726, 340), P(38, 766, 334), P(46, 806, 328), P(0, 806, 330), P(0, 770, 350), P(30, 800, 345)), ('mouth', 1), 2)
seg(JW, P(0, 800, 338), P(0, 732, 341), px((0, 4, 18), (.5, 4, 16), (.85, 3, 12), (1, .8, 5)), ('mouth', 2), V((0, 0, .03)), (0, 0, 1), 7)
for s in (-1, 1):
    for k in range(6):
        t = k / 5
        a = P(s * (8 + 18 * min(1, t * 3) + 24 * max(0, t - .33)), 723 + 5 * min(1, t * 3) + 96 * max(0, t - .33), 342 - 9 * t)
        L_ = (8, 13, 8, 10, 8, 7)[k]
        horn(JW, a, a + V((0, -.01, L_ * K)), 4 * K, TOOTH, 1)
EY, LD = Part('Eyes', 'Face', HD.origin, 'Head'), Part('Eyelids', 'Face', HD.origin, 'Head')
for s, _ in SIDES:
    d = V((s * .55, -.83, .10)).normalized()
    c, _n = ray(HD, P(s * 41, 776, 274) + d * 1.2, -d)
    q = K
    eye(EY, LD, c, d, (12.5 * q, 8.6 * q), s, .34, [(1.28, ('brown', 0), 0, 0), (1, ('eye', Same(.25)), 0, 0), (1, ('eye', Same(.75)), 0, -1.6 * q, (9 * q, 5.6 * q)), (1, ('brown', 0), 0, 0, (2.2 * q, 7.6 * q)), (1, ('tooth', 3), 3.6 * q, 3.4 * q, (2 * q, 2 * q))], TEAL, back=.2, lift=.02)

# forehead ornament: a band and a cobra
OR = Part('Forehead_Ornament', 'Forehead_Ornament', P(0, 772, 250), 'Head')
for s in (-1, 1):
    tube(OR, Curve([P(s * 2, 764, 262), P(s * 24, 767, 250), P(s * 46, 786, 241), P(s * 60, 818, 243)], (0, 0, 1), 6), px((0, 4, 3), (.7, 3.6, 3), (1, 3, 2.4)), GOLD, 5)
flatdisc(OR, P(0, 764, 252), (0, -1, .45), [(x * K, y * K) for x, y in ((-6, 14), (6, 14), (11, 4), (7, -9), (0, -20), (-7, -9), (-11, 4))], .05, .10, ('gold', 2), dome=.0)
flatdisc(OR, P(0, 760.5, 253), (0, -1, .45), [(x * K, y * K) for x, y in ((-4, 9), (4, 9), (6.5, 3), (0, -12), (-6.5, 3))], .03, .04, ('turq', 1), dome=.02)
tube(OR, Curve([P(0, 762, 242), P(0, 760, 232), P(0, 766, 226), P(0, 764, 219), P(0, 754, 221)], (1, 0, 0), 5), px((0, 5, 4), (.5, 4, 4), (.8, 5, 6), (1, 1.5, 2)), GOLD, 6)

# ================================================================ mane, in five sections
MS = {n: Part('Mane_' + n, 'Mane', P(*o), 'Head') for n, o in (('Top', (0, 850, 236)), ('Right', (-62, 856, 290)), ('Left', (62, 856, 290)), ('Back', (0, 900, 280)), ('Beard', (0, 840, 350)))}
MC, MR = P(0, 872, 296), V((78, 58, 82)) * K
ball(HD, MC, (MR.x * .94, MR.y * .94, MR.z * .94), tone('mane', 0, 1, .5, .6), 12, 7)
for j, (th, n, L_, w) in enumerate(((36, 15, 40, 14), (56, 15, 46, 15), (76, 15, 50, 17), (100, 13, 52, 19), (124, 10, 54, 20), (150, 6, 54, 21), (176, 1, 52, 22))):
    for k in range(n):                                      # th: angle from the front; each ring points a little further back
        ph = 360 * (k + .5 * (j % 2)) / n
        a = V((sin(rad(th)) * sin(rad(ph)), -cos(rad(th)), sin(rad(th)) * cos(rad(ph))))
        p = MC + V((a.x * MR.x, a.y * MR.y, a.z * MR.z))
        nn = V((a.x / MR.x, a.y / MR.y, a.z / MR.z)).normalized()
        back = V((0, 1, -.25 if th > 90 else 0))
        t = (back - nn * back.dot(nn)).normalized()
        if th > 110:
            t = (t * .4 + V((0, .15, -1)) - nn * V((0, .15, -1)).dot(nn)).normalized()
        if th < 60 and a.z < -.42:
            continue
        front = p.y < P(0, 850, 0).y and a.z < -.55
        if front:                                           # the beard hangs over the collar
            t = V((a.x * .5, -.10, -1)).normalized()
            nn = V((a.x, -1, 0)).normalized()
        d = (t + nn * (.62 if not front else .15)).normalized()
        g = Z.uniform(.88, 1.15) * L_ * K
        name = 'Beard' if a.z < -.6 and th < 110 else 'Top' if a.z > .62 and th < 110 else 'Back' if th > 110 else 'Left' if a.x > 0 else 'Right'
        feather(MS[name], p - d * .12, p + d * g, w * K, 7.5 * K, nn, MANE, bend=-.06, side=Z.uniform(-.05, .05), shape=((0, .55), (.28, 1), (.62, .82), (.86, .42)))
for k, x in enumerate((-22, 0, 22)):                        # crest over the forehead
    feather(MS['Top'], P(x, 822, 248), P(x * 1.7, 832, 190 + abs(x) * .4), 15 * K, 8 * K, (0, -1, .5), MANE, bend=.05, shape=((0, .6), (.3, 1), (.62, .82), (.86, .42)))

for g0, y0, xs, L_, w in ((330, 826, (-72, -48, -24, 0, 24, 48, 72), 62, 15), (338, 808, (-60, -36, -12, 12, 36, 60), 60, 14), (346, 796, (-44, -22, 0, 22, 44), 54, 13)):
    for x in xs:                                            # beard under the jaw, down to the collar
        y = y0 + abs(x) * .42
        feather(MS['Beard'], P(x, y, g0 - abs(x) * .22), P(x * 1.22, y - 8 + abs(x) * .16, g0 + L_ * Z.uniform(.92, 1.08) - abs(x) * .42), w * K, 8 * K, (x * .012, -1, .15), MANE, bend=.10, shape=((0, .6), (.3, 1), (.62, .82), (.86, .42)))

# ================================================================ collar and scarab
CO = Part('Egyptian_Collar', 'Egyptian_Collar', P(0, 838, 380), 'Chest')
usekh(CO, lambda a: P(50 * sin(rad(a)), 838 - 46 * cos(rad(a)), 368 + 8 * cos(rad(a))), lambda a: P(93 * sin(rad(a)), 838 - (71 if cos(rad(a)) > 0 else 60) * cos(rad(a)), 394 + (31 if cos(rad(a)) > 0 else 2) * cos(rad(a))), 28, [TURQ, tone('lapis', 0, 3, 1.4, .8), TURQ, tone('lapis', 0, 3, 1.2, .8)], .07)
SC = Part('Scarab_Jewel', 'Egyptian_Collar', P(0, 764, 418), 'Egyptian_Collar')
ball(SC, P(0, 760, 431), (12 * K, 9 * K, 17 * K), GOLD, 8, 6)
ball(SC, P(0, 760, 412), (8.5 * K, 7 * K, 7 * K), GOLD, 7, 4)
hull(SC, [P(x, 751, g) for x, g in ((-1, 420), (1, 420), (-1, 446), (1, 446))] + [P(0, 748.5, 430), P(0, 756, 446)], ('gold', 0), 1)
for s in (-1, 1):
    horn(SC, P(s * 5, 758, 407), P(s * 9, 756, 399), 3 * K, GOLD, 1)
    for g, e, f in ((420, 409, 13), (428, 430, 12), (438, 449, 12)):
        tube(SC, Curve([P(s * 7, 758, g), P(s * 17, 756, (g + e) / 2 - 2), P(s * (10 + f * .9), 757, e)], F, 4), px((0, 2.4, 2.6), (.5, 2.2, 2.6), (1, 1, 1)), GOLD, 5)

# ================================================================ tail
TT = Curve([P(0, 872, 512), P(0, 905, 534), P(0, 945, 552), P(6, 985, 562), P(16, 1034, 560)])
TS, SKT = chain(['Tail_Base', 'Tail_01', 'Tail_02', 'Tail_03', 'Tail_Tip'], 'Tail', TT, px((0, 40, 44), (.2, 32, 38), (.45, 24, 28), (.7, 15, 18), (1, 2.5, 3)), (0, .22, .42, .62, .80, 1), lambda i, c, n: (CREAM if 4 <= i % 12 <= 7 else TEAL)(i, c, n), 'Hips', 12, 1., 3, .03)
for k in range(10):
    x = .06 + .088 * k
    q = TS[min(4, int(np.searchsorted((.22, .42, .62, .80), x)))]
    for s in ((-1, 1) if x < .55 else (0,)):
        p, n, t = SKT.at(x, s * 24)
        z = (19 - 11 * x) * K
        hull(q, [p - t * z * .8, p + t * z * .9, p + n * z * 1.05 + t * z * .7, p - n * .03 + n.cross(t) * z * .5, p - n * .03 - n.cross(t) * z * .5], TEAL, 2)
for s in (-1, 1):
    for x, a, r in ((.10, 62, 7), (.22, 74, 6), (.34, 60, 6), (.46, 72, 5), (.60, 62, 4)):
        p, n, t = SKT.at(x, s * a)
        scale(TS[min(4, int(np.searchsorted((.22, .42, .62, .80), x)))], p, -n, r)

# ================================================================ golden magic
HIDE = ['Eyelids']
for j in range(14):
    p = Part('Gold_Particle_%02d' % (j + 1), 'Magic_VFX', V((0, 0, .2)), ROOT)
    star4(p, (.11, .16, .08)[j % 3], ('magic', Same(.85)))
    HIDE.append(p.name)
p = Part('Magic_Burst', 'Magic_VFX', V((0, 0, 0)), ROOT)
for k in range(14):
    a = 2 * pi * k / 14
    o = V((cos(a), 0, sin(a)))
    feather(p, o * .06, o * (1.0 if k % 2 else .62) + V((0, -.18 if k % 2 else .1, 0)), .13, .07, (0, 1, 0), 'magic', 1.05, .35)
ball(p, p.origin, .30, ('magic', Same(1)), 8, 5)
HIDE.append(p.name)
p = Part('Magic_Ring', 'Magic_VFX', V((0, 0, 0)), ROOT)
for r, w in ((1.0, .055), (.78, .03)):
    torus(p, p.origin, (0, 1, 0), r, w, ('magic', Same(.6)), 20, 4, .03)
for k, key in enumerate(('ankh', 'eye', 'sun', 'ankh', 'wave', 'sun')):
    a = 2 * pi * k / 6 + pi / 2
    rune(p, V((cos(a) * 1.28, 0, sin(a) * 1.28)), (0, -1, 0), SIGNS[key], .19, .055, (cos(a), 0, sin(a)), 'magic', 0, .05, .7, 1)
HIDE.append(p.name)
result = build(HIDE)