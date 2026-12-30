"""Builds the Frost Wyrm (Ice Dragon). 1 unit = 1 stud, faces -Y, +X is the right side of the front view.
P(dx, sx, gy): pixels of the reference: dx from the middle of the FRONT view, sx across the SIDE view (front to back), gy down.
The wings are solid crystal: Root (shoulder to elbow), 01 (elbow to wrist) and three spines (Tip, 02, 03), each with its rigid panels."""
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = BL + r"\_Region5\Ice Dragon", 'Frost_Wyrm', 'Frostwyrm_', 'FrostWyrm_Root'
PAL = {
    'dark':  ('0c2145', '123461', '184c86', '2566a8'),
    'armor': ('174b83', '2063a4', '2f80c6', '55a6e2'),
    'bib':   ('6f93cc', '94b4e2', 'b9d2f4', 'dcebff'),
    'mouth': ('0c5c9c', '1493d2', '2ccdf6', '92f6ff'),
    'tooth': ('a4d8f4', 'c8ecfc', 'e4f8ff', 'ffffff'),
    'eye':   ('19dfff', '6cf2ff', 'c4fcff', 'ffffff'),
    'ink':   ('081730', '0c2145', '123461', '184c86'),
}
MATERIAL = {'dark': 'Frostwyrm_DarkBody', 'armor': 'Frostwyrm_BlueArmor', 'bib': 'Frostwyrm_IceScales', 'mouth': 'Frostwyrm_MouthGlow', 'tooth': 'Frostwyrm_ToothIce', 'eye': 'Frostwyrm_EyeEmission', 'ink': 'Frostwyrm_Contour'}
GLOW = {'eye': .95, 'mouth': .55}
GRAD = {'crys': ('Frostwyrm_CyanCrystal', [(0, '1c5ea6'), (.3, '3c98de'), (.62, '80d0f6'), (1, 'effcff')], (.3, 3.2)),
        'deep': ('Frostwyrm_DeepCrystal', [(0, '123461'), (.5, '2266a8'), (.8, '4fa8e6'), (1, 'a8e4fc')], (.5, 5)),
        'pane': ('Frostwyrm_LightCrystal', [(0, '2a7ac6'), (.35, '55b0ea'), (.65, '9cdefa'), (1, 'f0fcff')], (.2, 3.0)),
        'claw': ('Frostwyrm_ClawIce', [(0, '5fb4e8'), (.5, 'bdeeff'), (1, 'ffffff')], (.4, 5)),
        'fx':   ('Frostwyrm_BreathEffect', [(0, '19b4f4'), (.45, '62e6ff'), (1, 'f4feff')], (-.9, 1.1))}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
exec(open(BL + r"\_Kit\shapes_kit.py", encoding="utf-8").read())
K = .0195
SPK = dict(shape=((0, 1.0), (.3, .92), (.62, .52), (.86, .18)))


def P(dx, sx, gy):
    return V((dx * K, (sx - 1035) * K, (497 - gy) * K))


def px(*rows):
    return [(x, h * K, w * K) for x, h, w in rows]


SIDES = ((-1, 'R'), (1, 'L'))
UP, F = V((0, 0, 1)), V((0, -1, 0))
DARK, ARM, BIB, INK = tone('dark', 0, 3, 1.3, 1.5, .25), tone('armor', 0, 3, 1.4, 1.3, .4), tone('bib', 0, 3, 1.8, 1.1, .4), tone('ink', 0, 2, 1., 1.)
CR = lambda i, c, n: ('crys', Same(.32 + .28 * n.z + .12 * n.x + .1 * R.random()))
EMPTIES.append(('Anim_Corpo', P(0, 1030, 390), ROOT))
scales = lambda i, c, n: ARM(i, c, n) if n.z > .75 and R.random() < .5 else DARK(i, c, n)

# ================================================================ body and chest
TC = Curve([P(0, 934, 380), P(0, 960, 381), P(0, 1005, 381), P(0, 1050, 389), P(0, 1098, 402)], UP, 10)
TR = px((0, 24, 22), (.14, 35, 33), (.32, 34, 33), (.52, 29, 28), (.74, 31, 30), (1, 23, 23))
SK = Skin(TC, TR)
BD = Part('Body', 'Body', P(0, 1030, 390), 'Anim_Corpo')
tube(BD, TC, [(x, *SK.size(x)) for x in (.40, .50, .60, .72, .86, 1)], scales, 11)
CH = Part('Chest', 'Body', P(0, 1005, 384), 'Body')
tube(CH, TC, [(x, *SK.size(x)) for x in (0, .07, .16, .26, .36, .46)], scales, 11)
for s in (-1, 1):
    rock(CH, P(s * 28, 958, 378), (17 * K, 25 * K, 32 * K), DARK, 20, 4)
    rock(BD, P(s * 24, 1062, 394), (17 * K, 28 * K, 28 * K), DARK, 20, 6)
    for a, b, w, c in (((42, 962, 372), (46, 990, 340), 9, 'deep'), ((44, 955, 392), (50, 1008, 370), 9, 'crys'), ((38, 948, 360), (40, 966, 330), 7, 'crys')):
        feather(CH, P(s * a[0], *a[1:]), P(s * b[0], *b[1:]), w * K, .11, V((s, -.2, .3)), c, .1, 1.05, **SPK)
    for a, b, w in (((30, 1000, 374), (36, 1046, 362), 10), ((30, 1012, 392), (33, 1056, 388), 10), ((27, 1040, 372), (30, 1084, 372), 9)):
        feather(BD, P(s * a[0], *a[1:]), P(s * b[0], *b[1:]), w * K, .08, V((s, 0, .4)), ARM, **SPK)

# ================================================================ neck in three pieces, with the pale shield
NC = Curve([P(0, 962, 372), P(0, 954, 342), P(0, 950, 310), P(0, 938, 284), P(0, 922, 272)], (0, 1, .3), 10)
NR = px((0, 33, 30), (.28, 24, 22), (.55, 18, 17), (.8, 16, 16), (1, 15, 16))
NK, NS = chain(('Neck_01', 'Neck_02', 'Neck_03'), 'Neck', NC, NR, (0, .36, .68, 1), scales, 'Chest', 10)
for i in range(7):
    x = .98 - i * .135
    shell(NK[2 if x > .72 else 1 if x > .40 else 0], NS, x, x - .19, 180 - 50, 180 + 50, .015, .10, BIB, 6, .08, -.07)
for i, (x0, w) in enumerate(((.02, 58), (.10, 50), (.18, 40))):
    shell(CH, SK, x0 - .02 if i else 0, x0 + .13, 180 - w, 180 + w, .02, .10, BIB, 6, .08, .05)
hull(CH, mirror(P(17, 928, 366), P(13, 926, 388), P(0, 916, 368), P(0, 917, 392), P(0, 930, 414), P(9, 934, 402), P(0, 950, 400)), BIB, 3)

# ================================================================ crystals along the back
DC = Part('Dorsal_Crystals', 'Dorsal_Crystals', P(0, 1000, 352), 'Chest')
DB = Part('Dorsal_Crystals_Back', 'Dorsal_Crystals', P(0, 1060, 362), 'Body')


def thorn(part, sk, x, h, w, back, c='crys', tilt=0.):
    p, n, t = sk.at(x, tilt)
    feather(part, p - n * .10, p + n * h * K + t * back * K, w * K, .12, V((1, 0, 0)), c, .05, 1.05, side=.08, **SPK)


for x, h, w, b, q in ((.17, 40, 12, 14, DC), (.33, 26, 11, 24, DC), (.50, 24, 11, 26, DB), (.68, 23, 11, 26, DB), (.86, 20, 10, 24, DB)):
    thorn(q, SK, x, h, w, b, 'crys')
    for s in (-1, 1):
        thorn(q, SK, x + .05, h * .5, w * .7, b * .8, 'deep', s * 26)
for x, h, j in ((.10, 20, 0), (.27, 20, 0), (.44, 19, 1), (.60, 18, 1), (.76, 18, 2), (.92, 17, 2)):
    thorn(NK[j], NS, x, h, 9, -12, 'crys' if j != 1 else 'pane')
    thorn(NK[j], NS, x + .07, h * .62, 7, -8, 'deep', 22 if j % 2 else -22)

# ================================================================ tail
LC = Curve([P(0, 1088, 400), P(0, 1132, 414), P(0, 1176, 434), P(0, 1216, 450), P(0, 1246, 452), P(0, 1268, 446)], UP, 10)
TAIL, LS = chain(['Tail_%02d' % i for i in range(1, 7)], 'Tail', LC, px((0, 23, 23), (.2, 18, 18), (.45, 13, 13), (.7, 9, 9), (1, 5, 5)), (0, .18, .35, .52, .68, .84, 1), scales, 'Body', 9, 1., 2)
for j, q in enumerate(TAIL):
    a, b = j / 6, (j + 1) / 6
    for x in (a + .03, a + .11):
        if x < .9:
            thorn(q, LS, x, 20 - 11 * x, 9 - 4 * x, 20 - 8 * x)
    shell(q, LS, a, min(1, b + .03), 180 - 50, 180 + 50, .01, .05, ARM, 4, .05, .02)
TX = Part('Tail_Crystal', 'Tail', LC.at(.86)[0], TAIL[5].name)
for (a, b, c), (d, e, f), w, col in (((0, 1236, 450), (0, 1328, 441), 13, 'pane'), ((0, 1232, 444), (3, 1252, 398), 10, 'pane'), ((0, 1240, 446), (-4, 1284, 416), 11, 'crys'), ((0, 1236, 454), (4, 1288, 462), 11, 'crys'), ((0, 1226, 456), (-3, 1244, 478), 9, 'pane'),
                                     ((4, 1228, 448), (16, 1268, 430), 9, 'crys'), ((-4, 1228, 448), (-16, 1268, 430), 9, 'crys'), ((4, 1230, 452), (14, 1272, 456), 9, 'pane'), ((-4, 1230, 452), (-14, 1272, 456), 9, 'pane'), ((0, 1222, 442), (0, 1224, 412), 8, 'crys')):
    feather(TX, P(a, b, c), P(d, e, f), w * K, .15, V((1, 0, .1)) if abs(d) < 10 else V((.3, 0, 1)), col, .1, 1.05, 0, R.choice((-.07, .07)), .16, **SPK)

# ================================================================ head
def H(dx, sx, gy):
    """points of the head, drawn on a larger grid"""
    return P(dx * .84, 862 + (sx - 452) * .68, 269 + (gy - 745) * .68)


def hp(*rows):
    return [(x, h * K * .68, w * K * .68) for x, h, w in rows]


HD = Part('Head', 'Head', H(0, 552, 740), 'Neck_03')
hull(HD, mirror(H(0, 568, 716), H(19, 562, 722), H(27, 540, 730), H(26, 516, 740), H(12, 512, 726), H(0, 514, 722), H(22, 558, 752), H(25, 530, 758), H(0, 564, 758), H(0, 545, 706), H(15, 540, 710)), DARK, 3)
hull(HD, mirror(H(22, 524, 736), H(13, 474, 751), H(0, 520, 723), H(0, 480, 743), H(23, 526, 764), H(17, 478, 776), H(0, 526, 768), H(0, 476, 779)), ARM, 3)
hull(HD, mirror(H(14, 480, 749), H(0, 480, 743), H(0, 453, 757), H(10, 455, 760), H(13, 458, 772), H(0, 452, 774), H(16, 480, 777), H(0, 480, 780)), ARM, 3)
for s, side in SIDES:
    rock(HD, H(s * 8, 459, 756), (5 * K * .7, 7 * K * .7, 5 * K * .7), ARM, 10, 2)
    disc(HD, H(s * 9.5, 451, 757), V((s * .5, -1, .25)), 2.0 * K, 1.5 * K, ('ink', 0), .05, n=6)
    feather(HD, H(s * 9, 486, 741), H(s * 30, 548, 714), 7 * K, .13, V((s * .4, -.1, 1)), 'crys', -.1, .85)          # brow
    for a, b, w, c in (((24, 535, 744), (56, 582, 728), 8, 'crys'), ((23, 538, 756), (52, 580, 760), 7, 'crys'), ((20, 542, 766), (38, 576, 786), 6, 'pane'), ((23, 550, 730), (52, 596, 700), 8, 'deep'), ((14, 562, 718), (28, 606, 694), 7, 'crys')):
        feather(HD, H(s * a[0], *a[1:]), H(s * b[0], *b[1:]), w * K, .09, V((s * .6, -.7, .3)), c, 0, 1.05, **SPK)
    HN = Part('Horn_' + side, 'Head', H(s * 15, 546, 718), 'Head')
    seg(HN, H(s * 14, 544, 720), H(s * 36, 582, 640), hp((0, 12, 11), (.30, 10, 9), (.36, 11.5, 10.5), (.68, 6.5, 6), (.72, 7.6, 7), (1, .5, .5)), rows_grad('deep', (.1, .35, .5, .65, .75, 1.05), 6), V((s * 10, 12, -7)) * K * .8, (0, -1, .5), 6)
    feather(HN, H(s * 18, 556, 716), H(s * 34, 618, 656), 7 * K, .11, V((s, -.4, .2)), 'pane', .1, 1.05, **SPK)
for a, b, w, c in (((0, 528, 724), (0, 562, 660), 8, 'pane'), ((0, 504, 731), (0, 526, 704), 5, 'crys'), ((0, 552, 712), (0, 596, 672), 8, 'crys')):
    feather(HD, H(*a), H(*b), w * K, .12, V((1, 0, 0)), c, .1, 1.05, **SPK)
for a, b, w in (((0, 548, 716), (0, 552, 664), 9),):
    feather(HD, H(*a), H(*b), w * K, .12, F, 'pane', .1, 1.05, **SPK)
JU = Part('Jaw_Upper', 'Jaw', HD.origin, 'Head')
hull(JU, mirror(H(19, 542, 766), H(13, 480, 777), H(0, 470, 777), H(17, 542, 773), H(11, 482, 781), H(0, 474, 781)), ('mouth', 1), 3)
JW = Part('Jaw_Lower', 'Jaw', H(0, 545, 762), 'Head')
hull(JW, mirror(H(21, 552, 758), H(21, 540, 774), H(13, 500, 795), H(8, 484, 799), H(0, 481, 800), H(0, 484, 811), H(8, 488, 810), H(16, 538, 795), H(0, 540, 797), H(0, 552, 770)), lambda i, c, n: ('mouth', 2) if n.z > .3 else DARK(i, c, n), 3)
hull(JW, mirror(H(22, 548, 762), H(22, 536, 775), H(15, 498, 796), H(19, 535, 785), H(19, 552, 778)), ARM, 3)
seg(JW, H(0, 540, 776), H(0, 494, 795), hp((0, 5, 11), (.6, 4, 9), (1, 1, 4)), ('mouth', 3), V((0, 0, .04)), (0, 0, 1), 7)
for s in (0, -1, 1):
    feather(JW, H(s * 6, 494, 806), H(s * 9, 486 + 8 * abs(s), 836 - 10 * abs(s)), 5 * K, .08, V((1, -.4, 0)), 'pane', .1, 1.05, **SPK)
TE, TJ = Part('Teeth_Upper', 'Ice_Teeth', HD.origin, 'Head'), Part('Teeth_Lower', 'Ice_Teeth', JW.origin, 'Jaw_Lower')
for s in (-1, 1):
    for t, h in ((.0, 17), (.22, 11), (.42, 14), (.62, 10), (.82, 8)):
        a = H(s * (12.5 + 8 * t), 463 + 62 * t, 774 - 3 * t)
        claw(TE, a, a + V((0, .02, -h * K * .68)), 2.7 * K, tone('tooth', 1, 3, 2.2), 0, (0, 1, 0))
        b = H(s * (8.5 + 8 * t), 489 + 44 * t, 800 - 20 * t)
        claw(TJ, b, b + V((0, -.02, h * .8 * K * .68)), 2.4 * K, tone('tooth', 1, 3, 2.2), 0, (0, 1, 0))
LD = Part('Eyelids', 'Head', HD.origin, 'Head')
for s, side in SIDES:
    EY = Part('Eye_' + side, 'Head', HD.origin, 'Head')
    c, _ = ray(HD, H(s * 60, 507, 747), (-s, 0, 0))
    d = V((s * .76, -.62, .14)).normalized()
    eye(EY, LD, c, d, (8.2 * K, 4.2 * K), s, .50, [(1.4, ('ink', 0), 0, 0), (1, ('eye', 0), 0, 0), (.45, ('eye', 2), 0, 0)], ('armor', 1), back=.12, lift=.03)
AT_ = Part('IceBreath_Attachment', 'Effect_Attachments', H(0, 488, 786), 'Head')      # where the breath is born; -Y is its direction
star4(AT_, .05, ('fx', Same(.8)))

# ================================================================ legs
def foot(name, ankle, toe, w, up):
    F_ = Part(name + '_Foot', 'Legs', ankle, up)
    paw(F_, ankle, toe, w * K, w * .95 * K, 4, DARK, None, 1, 1.35, .55, w * .72 * K)
    CL = Part(name + '_Claws', 'Claws', ankle, F_.name)
    y, x0 = toe.y, toe.x
    for i in range(4):
        q = (i - 1.5) / 1.5
        a = V((x0 + q * w * 1.18 * K, y + (.06 + .10 * abs(q)), .17))
        spike(CL, a, a + V((q * .10, -.40, -.165)), 4.2 * K, 4.6 * K, UP, 'claw', .05, 4)


for s, side in SIDES:
    A, B, C = P(s * 34, 958, 378), P(s * 40, 972, 428), P(s * 33, 942, 466)
    n = 'FrontLeg_' + side
    U = Part(n + '_Upper', 'Legs', A, 'Chest')
    seg(U, A + V((-s * .08, 0, .12)), B, px((0, 22, 15), (.35, 23, 17), (.75, 16, 13), (1.05, 12, 11)), DARK, (s * .06, .02, 0), F, 8)
    feather(U, P(s * 51, 952, 372), P(s * 48, 986, 414), 11 * K, .09, V((s, -.1, .2)), 'deep', -.1, .9)
    feather(U, B + V((s * .04, .04, .06)), P(s * 50, 990, 398), 7 * K, .08, V((s, .1, 0)), 'crys', .1, 1.05, **SPK)
    W = Part(n + '_Lower', 'Legs', B, U.name)
    seg(W, B + V((0, .02, .06)), C, px((0, 13, 12), (.3, 14, 12.5), (.75, 10.5, 10), (1.05, 11, 11)), DARK, (0, .05, 0), F, 8)
    feather(W, P(s * 42, 946, 460), P(s * 52, 980, 420), 7 * K, .09, V((s, -.4, .2)), 'crys', .0, 1.05, **SPK)
    feather(W, P(s * 36, 936, 462), P(s * 40, 958, 424), 8 * K, .08, V((s * .4, -1, .3)), ARM)
    foot(n, C, P(s * 34, 912, 497), 14, W.name)
    A, B, C = P(s * 30, 1064, 394), P(s * 52, 1052, 442), P(s * 58, 1106, 468)
    n = 'RearLeg_' + side
    U = Part(n + '_Upper', 'Legs', A, 'Body')
    seg(U, A + V((-s * .08, 0, .12)), B, px((0, 24, 15), (.35, 30, 19), (.75, 20, 15), (1.05, 12, 11)), DARK, (s * .10, .10, 0), F, 9)
    feather(U, P(s * 52, 1052, 380), P(s * 64, 1068, 436), 12 * K, .09, V((s, 0, .2)), 'deep', -.1, .8)
    W = Part(n + '_Lower', 'Legs', B, U.name)
    seg(W, B + V((0, 0, .05)), C, px((0, 13, 12), (.35, 13, 11.5), (.8, 9, 9), (1.05, 10, 10)), DARK, (0, .02, .04), UP, 8)
    feather(W, C + V((s * .03, .02, .02)), P(s * 60, 1122, 432), 6 * K, .08, V((s, 0, 0)), 'crys', .1, 1.05, **SPK)
    foot(n, C, P(s * 60, 1080, 497), 14, W.name)

# ================================================================ wings of crystal
for s, side in SIDES:
    Q = lambda q: P(s * q[0], q[1], q[2])
    grp = 'Left_Wing' if s > 0 else 'Right_Wing'
    SH, EL, WR = (24, 978, 352), (62, 1052, 296), (88, 1002, 238)
    F1, F2, F3 = (WR, (104, 1085, 200), (112, 1172, 166)), (WR, (124, 1120, 246), (142, 1232, 270)), (WR, (104, 1086, 284), (116, 1184, 354))
    LOWS = [Q(q) for q in ((74, 1112, 338), (54, 1066, 348), (36, 1018, 356))]
    n = ((Q(F1[2]) - Q(WR)).cross(Q(F3[2]) - Q(WR))).normalized()
    RT = Part('Wing_%s_Root' % side, grp, Q(SH), 'Chest')
    W1 = Part('Wing_%s_01' % side, grp, Q(EL), RT.name)
    WT = Part('Wing_%s_Tip' % side, grp, Q(WR), W1.name)
    W2 = Part('Wing_%s_02' % side, grp, Q(WR), W1.name)
    W3 = Part('Wing_%s_03' % side, grp, Q(WR), W1.name)
    seg(RT, Q((12, 966, 360)), Q(EL), px((0, 16, 15), (.45, 11, 10), (1.03, 9.5, 9)), DARK, (0, 0, 0), UP, 7)
    seg(RT, Q((14, 972, 350)), Q((46, 1024, 312)), px((0, 12, 11), (.5, 9, 9), (1, 3, 3)), ARM, V((s * .06, 0, .10)), UP, 6)
    seg(W1, Q(EL), Q(WR), px((-.05, 9.5, 9.5), (.5, 9, 8.5), (1.03, 10, 9)), DARK, (0, 0, 0), UP, 7)
    rock(W1, Q(EL), (10 * K,) * 3, DARK, 12, 2)
    rock(W1, Q(WR), (12 * K,) * 3, ARM, 14, 3)
    feather(W1, Q((88, 1006, 236)), Q((96, 990, 200)), 7 * K, .15, V((s, .2, .3)), 'deep', .1, .9, **SPK)            # crystals at the wrist
    feather(W1, Q((90, 1008, 226)), Q((104, 1070, 172)), 10 * K, .13, V((s, .2, .5)), 'crys', .0, 1.05, **SPK)

    def bone(part, f, r0):
        c = Curve([Q(f[0]), Q(f[1]), Q(f[2])], n, 8)
        tube(part, c, px((0, r0, r0), (.45, r0 * .75, r0 * .75), (.8, r0 * .42, r0 * .42), (1, .6, .6)), rows_grad('deep', (0, .2, .45, .85), 5), 5)
        return c
    c1, c2, c3 = bone(WT, F1, 7), bone(W2, F2, 6.6), bone(W3, F3, 6.2)

    def pane(part, a, b, edge, lift, seed):
        """rigid crystal between two spines: flat facets with their own light, and a jagged edge that ends in long points"""
        rr = random.Random(seed)
        NC_, us = len(edge) - 1, (0, .30, .62, 1.)
        G, vals = [], {}
        for i, u in enumerate(us):
            row = []
            for j in range(NC_ + 1):
                v = j / NC_
                e = u * (1 - (1 - edge[j]) * u * u)
                p0, p1 = (c.at(min(1, e))[0] + (c.at(1)[0] - c.at(.8)[0]) * max(0, e - 1) * 5 for c in (a, b))
                row.append(p0.lerp(p1, v) + n * (lift * sin(pi * v) * u + rr.uniform(-.05, .05) * (0 < j < NC_) * (0 < i)))
                vals[i, j] = min(1, max(0, .06 + .78 * u ** 1.2 + rr.uniform(-.16, .16)))
            G.append(row)
        sheet(part, G, .07, lambda i, j, k: 'pane', vals)
    pane(W2, c1, c2, (1, .70, .66, .97, .64, .70, 1), .12, 3)
    pane(W3, c2, c3, (1, .66, .62, .92, .60, .68, 1), .12, 5)
    low = Curve([Q(WR), Q(EL).lerp(LOWS[0], .35), LOWS[0]], n, 8)
    pane(W1, c3, low, (1, .70, .92, .74, 1), .08, 7)
    hull_ = [Q(EL), Q(WR).lerp(Q(EL), .4), LOWS[0], LOWS[0].lerp(LOWS[1], .5) + V((0, -.1, .30)), LOWS[1], LOWS[1].lerp(LOWS[2], .5) + V((0, -.1, .25)), LOWS[2], Q((26, 990, 348))]
    ctr = Q((56, 1048, 316))
    for i in range(len(hull_)):                             # panels between the arm and the body
        a, b = hull_[i], hull_[(i + 1) % len(hull_)]
        if i == len(hull_) - 1:
            continue
        panel(RT if i > 2 else W1, [ctr, a, b], .06, n, 'pane', [.25 + .1 * (i % 2), .15 if i < 2 else .75 + .25 * (i % 2 == 0), .4 if i < 1 else .8 + .2 * (i % 2)])
    for part, c, d, t in ((W2, c1, c2, .55), (W2, c1, c2, .30), (W3, c2, c3, .5)):       # raised facets over the panes
        a = c.at(.18)[0].lerp(d.at(.18)[0], t)
        b = c.at(.86)[0].lerp(d.at(.86)[0], t)
        feather(part, a, b, 13 * K, .12, n, 'pane', .15, .95, .02, 0, .1)

# ================================================================ effects
HIDE = ['Eyelids', 'IceBreath_Attachment']


def fx(name, at=(0, 0, .3)):
    q = Part(name, 'Ice_Effects', V(at), ROOT)
    HIDE.append(name)
    return q


for j in range(14):
    q, r = fx('Ice_Fragment_%02d' % (j + 1)), .075 + .03 * (j % 3)
    ring = [V((cos(a), sin(a), .12 * (-1) ** k)) * r for k, a in enumerate([2 * pi * k / 4 for k in range(4)])]
    v = [q.origin + V((0, 0, 2.2 * r))] + [q.origin + p for p in ring] + [q.origin - V((0, 0, 1.6 * r))]
    q.solid(v, [[0, 1 + k, 1 + (k + 1) % 4] for k in range(4)] + [[5, 1 + k, 1 + (k + 1) % 4] for k in range(4)], ('crys', {0: 1., 1: .3, 2: .7, 3: .4, 4: .8, 5: .1}))
for j in range(10):
    q = fx('Cold_Mist_%02d' % (j + 1))
    for a, r in (((0, 0, 0), .20), ((.17, .05, .06), .14), ((-.15, .06, -.05), .15), ((.02, -.08, .14), .12)):
        rock(q, q.origin + V(a), (r, r, r * .85), lambda i, c, n: ('fx', Same(.86 + .14 * n.z)), 12, j)
for j in range(10):
    star4(fx('Ice_Spark_%02d' % (j + 1)), .08 + .03 * (j % 3), ('fx', Same(.35 + .25 * (j % 3))), .4)
for j in range(6):
    q = fx('Frost_Trail_%02d' % (j + 1))
    tube(q, Curve([q.origin - V((0, 0, .5)), q.origin + V((.05, 0, 0)), q.origin + V((0, 0, .9))], F, 4), [(0, .01, .01), (.25, .06, .06), (.6, .04, .04), (1, .005, .005)], rows_grad('fx', (1, .7, .4, .1), 5), 5)
q = fx('Breath_Core', (0, 0, 0))                            # the stream: grows from the mouth along -Y
tube(q, Curve([V((0, 0, 0)), V((0, -2, -.06)), V((0, -4.6, 0))], UP, 6), [(0, .08, .08), (.12, .20, .20), (.4, .34, .34), (.7, .50, .50), (.86, .42, .42), (1, .1, .1)], rows_grad('fx', (1.05, 1, .9, .7, .5, .4), 7), 7)
q = fx('Breath_Shards', (0, 0, 0))
rs = random.Random(4)
for k in range(26):
    a, y = 2.4 * k, .25 + 4.1 * (k / 26) ** .85
    o = V((cos(a), 0, sin(a)))
    r = .06 + .13 * y
    feather(q, V((0, -y, 0)) + o * r, V((0, -y - rs.uniform(.7, 1.3), 0)) + o * (r + .12 + .18 * y * rs.uniform(.5, 1)), rs.uniform(.09, .17) * (.6 + .16 * y), .08, o, 'pane' if k % 3 else 'fx', .35, 1.05, **SPK)
q = fx('Breath_Impact', (0, 0, 0))
for k in range(16):
    a = 2.4 * k
    z = 1 - 1.3 * (k + .5) / 16
    e = math.sqrt(max(0, 1 - z * z))
    d = V((cos(a) * e, -z, sin(a) * e))
    feather(q, d * .1, d * rs.uniform(.8, 1.35), rs.uniform(.13, .22), .12, d.orthogonal(), 'pane' if k % 2 else 'crys', .3, 1.05, **SPK)
rock(q, V((0, 0, 0)), (.42, .42, .42), ('fx', Same(.95)), 14, 3)
q = fx('Mouth_Glow', (0, 0, 0))
rock(q, V((0, 0, 0)), (.17, .24, .13), ('fx', Same(.8)), 14, 6)
result = build(HIDE)