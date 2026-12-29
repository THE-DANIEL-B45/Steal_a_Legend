"""Builds the Fire Dragon. 1 unit = 1 stud, faces -Y, +X is the right side of the front view.
P(dx, sx, gy): pixels of the reference: dx from the middle of the FRONT view, sx across the SIDE view (front to back), gy down.
Each wing: arm, two fingers and a third one; every finger carries the membrane next to it, so the wing closes like a fan."""
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = BL + r"\_Region3\Fire Dragon", 'Fire_Dragon', 'FD_', 'Fire_Dragon_Root'
PAL = {
    'red':   ('821014', 'ab1919', 'd0281d', 'ea4427'),
    'crim':  ('5e0c12', '7e1216', '9c1a1a', 'bc2a22'),
    'belly': ('b8700e', 'dc9414', 'f4b424', 'ffcc48'),
    'gold':  ('d88410', 'f8a81a', 'ffc72e', 'ffe05c'),
    'coal':  ('1c1416', '2a2022', '3a2e2f', '544546'),
    'mouth': ('4a0610', '6e0c16', '94161c', 'b82a28'),
    'tooth': ('d8b878', 'f0d8a0', 'fff0c8', 'fffaea'),
    'eye':   ('ffb01e', 'ffd040', 'ffee8c', 'fffbe0'),
}
MATERIAL = {'red': 'FD_Red_Scales', 'crim': 'FD_Crimson_Scales', 'belly': 'FD_Golden_Belly', 'gold': 'FD_Golden_Details', 'coal': 'FD_Charcoal', 'mouth': 'FD_Mouth', 'tooth': 'FD_Teeth', 'eye': 'FD_Glowing_Eyes'}
GLOW = {'eye': .95, 'gold': .12}
GRAD = {'wing':  ('FD_Wing_Membrane', [(0, '7e1014'), (.45, 'c01c18'), (.74, 'e63c1c'), (.86, 'ff7a1a'), (1, 'ffc42c')], (.55, 1.8)),
        'blaze': ('FD_Tail_Flame', [(0, 'e8360f'), (.3, 'ff7a10'), (.65, 'ffb41c'), (1, 'ffe848')], (-.4, 1.3))}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
exec(open(BL + r"\_Kit\shapes_kit.py", encoding="utf-8").read())
K = .02
SPK = dict(shape=((0, 1.15), (.3, .86), (.62, .48), (.86, .18)))      # thorn: wide foot, sharp point


def P(dx, sx, gy):
    return V((dx * K, (sx - 680) * K, (932 - gy) * K))


def px(*rows):
    return [(x, h * K, w * K) for x, h, w in rows]


EMPTIES.append(('Anim_Corpo', P(0, 690, 815), ROOT))
RED, CRIM, BEL, GOLD, COAL = tone('red', 0, 3, 1.4, 1.2, .45), tone('crim', 0, 3, 1.4, 1.2, .4), tone('belly', 0, 3, 1.7, 1.0, .3), tone('gold', 0, 3, 1.7, 1, .4), tone('coal', 0, 3, 1.2, 1.2, .35)


def scales(i, c, n):
    return CRIM(i, c, n) if n.z < -.2 or R.random() < .16 else RED(i, c, n)


# ================================================================ torso, neck
TC = Curve([P(0, 590, 800), P(0, 625, 806), P(0, 690, 808), P(0, 750, 806), P(0, 805, 808)])
TR = px((0, 30, 28), (.15, 44, 40), (.36, 48, 44), (.6, 36, 35), (.8, 34, 34), (1, 22, 22))
TO = Part('Torso', 'Body', P(0, 690, 815), 'Anim_Corpo')
tube(TO, TC, TR, scales, 12)
SK = Skin(TC, TR)
BE = Part('Belly_Plates', 'Body', TO.origin, 'Torso')
for i in range(8):
    x = .0 + i * .115
    w = 52 - 3.0 * abs(i - 1)
    shell(BE, SK, x, x + .165, 180 - w, 180 + w, .015, .11, BEL, 6, .09, .035)
NC = Curve([P(0, 622, 790), P(0, 592, 772), P(0, 568, 748), P(0, 543, 728)], (0, 1, .3))
(N1, N2), NS = chain(('Neck_Base', 'Neck_Upper'), 'Body', NC, px((0, 36, 32), (.3, 29, 26), (.65, 22, 21), (1, 20, 21)), (0, .5, 1), scales, 'Torso', 11)
hull(BE, mirror(P(20, 592, 776), P(27, 590, 802), P(24, 606, 846), P(0, 574, 790), P(0, 576, 812), P(0, 594, 848), P(0, 640, 852), P(0, 600, 776)), BEL, 3)
for i in range(7):                                          # throat and chest shields
    x = .97 - i * .135
    shell(N2 if x > .52 else N1, NS, x, x - .18, 180 - 46, 180 + 46, .015, .10, BEL, 6, .09, -.05)
SC = Part('Shoulder_Scales', 'Scale_Details', TO.origin, 'Torso')
for s in (-1, 1):
    rock(SC, P(s * 40, 640, 800), (22 * K, 40 * K, 42 * K), RED, 20, 4)
    rock(SC, P(s * 30, 752, 802), (20 * K, 34 * K, 32 * K), RED, 18, 6)
    for a, b, w in (((52, 622, 800), (44, 690, 770), 13), ((50, 640, 822), (46, 704, 806), 12), ((40, 600, 780), (44, 646, 752), 10)):
        feather(SC, P(s * a[0], *a[1:]), P(s * b[0], *b[1:]), w * K, .09, V((s, 0, .4)), RED)

# ================================================================ back spikes and tail
SP = Part('Back_Spikes', 'Scale_Details', TO.origin, 'Torso')
for x, h, w in ((.16, 30, 9), (.36, 34, 10), (.56, 26, 9), (.76, 28, 9), (.94, 20, 7)):
    p, n, t = SK.at(x, 0)
    feather(SP, p - n * .12, p + n * h * K + t * h * .9 * K, w * K * 1.5, .11, V((1, 0, 0)), COAL, side=.10, **SPK)
for x, h, prt in ((.30, 26, N1), (.62, 30, N2), (.9, 26, N2)):
    p, n, t = NS.at(x, 0)
    feather(prt, p - n * .12, p + n * h * K - t * h * .8 * K, 13 * K, .10, V((1, 0, 0)), COAL, side=.10, **SPK)
LC = Curve([P(0, 775, 806), P(0, 830, 820), P(0, 890, 840), P(0, 950, 846), P(0, 1000, 830), P(0, 1030, 808)])
TAIL, LS = chain([f'Tail_{i}' for i in range(1, 6)], 'Tail', LC, px((0, 26, 25), (.2, 19, 18), (.45, 13.5, 13), (.7, 9.5, 9), (.9, 6.5, 6), (1, 5, 5)), (0, .2, .4, .6, .8, 1), scales, 'Torso', 9, 1., 3)
for j, q in enumerate(TAIL):
    for i in range(2):
        x = j * .2 + i * .10
        shell(q, LS, x, min(1, x + .125), 180 - 46, 180 + 46, .01, .045, BEL, 4, .05, .012)
    for x in ((j + .30) * .2, (j + .78) * .2):
        p, n, t = LS.at(x, 0)
        h = (24 - 15 * x) * K
        feather(q, p - n * .06, p + n * h + t * h * .9, h * .55, .07, V((1, 0, 0)), COAL, side=.10, **SPK)
TF = Part('Tail_Flame', 'Tail_Flame', LC.at(.96)[0], 'Tail_5')
o = LC.at(.95)[0]
for a, b, w, v0 in (((0, 0, 0), (3, 62, 24), 15, .15), ((0, -8, 2), (-8, 34, 50), 13, 0), ((0, -2, 6), (6, 58, 52), 13, .1), ((0, -6, -2), (7, 40, -20), 12, .05), ((0, -4, 0), (-10, 60, 2), 13, .1), ((0, -14, 0), (14, 18, 34), 9, 0), ((0, -14, -2), (-12, 22, -14), 9, 0)):
    q = lambda e: o + V((e[0] * K, e[1] * K, e[2] * K))
    feather(TF, q(a), q(b), w * K, .10, V((1, 0, .1)), 'blaze', v0, 1.05, 0, R.choice((-.08, .08)), .22)
for a, b in (((3, -14, 6), (9, 30, 22)), ((-3, -14, 0), (-9, 32, 10))):
    feather(TF, q(a), q(b), 9 * K, .08, V((1, 0, 0)), RED)

# ================================================================ head
HD = Part('Head', 'Head', P(0, 548, 732), 'Neck_Upper')
hull(HD, mirror(P(0, 566, 712), P(17, 562, 718), P(25, 540, 728), P(24, 516, 738), P(12, 512, 726), P(0, 514, 722), P(20, 556, 752), P(23, 530, 758), P(0, 560, 758), P(0, 545, 704), P(14, 540, 708)), RED, 3)
hull(HD, mirror(P(21, 524, 736), P(12, 474, 751), P(0, 520, 723), P(0, 480, 743), P(22, 526, 764), P(16, 478, 776), P(0, 526, 768), P(0, 476, 779)), RED, 3)
hull(HD, mirror(P(13, 480, 749), P(0, 480, 743), P(0, 453, 757), P(9, 455, 760), P(12, 458, 772), P(0, 452, 774), P(15, 480, 777), P(0, 480, 780)), RED, 3)
for s in (-1, 1):
    rock(HD, P(s * 7.5, 459, 756), (5 * K, 7 * K, 5 * K), RED, 10, 2)
    disc(HD, P(s * 8.5, 451.5, 757), V((s * .5, -1, .25)), 2.6 * K, 2.0 * K, ('mouth', 0), .05, n=6)
    feather(HD, P(s * 10, 492, 737), P(s * 27, 540, 717), 8 * K, .13, V((s * .4, 0, 1)), RED)                          # brow
    feather(HD, P(s * 14, 488, 742), P(s * 24, 512, 731), 4 * K, .10, V((s * .5, 0, 1)), GOLD)
    for a, b, w, c in (((22, 535, 742), (43, 578, 728), 10, RED), ((22, 535, 754), (42, 574, 756), 9, RED), ((19, 540, 762), (30, 572, 778), 8, GOLD), ((20, 552, 730), (40, 594, 708), 9, COAL), ((12, 560, 716), (20, 604, 698), 9, COAL)):
        feather(HD, P(s * a[0], *a[1:]), P(s * b[0], *b[1:]), w * K, .10, V((s, -.2, .3)), c, **SPK)
    seg(HD, P(s * 15, 545, 714), P(s * 27, 583, 660), px((0, 9, 8), (.35, 7.6, 7), (.7, 4.6, 4.4), (1, .5, .5)), COAL, V((s * 9, 9, -4)) * K, (0, -1, .5), 6)      # horn
    feather(HD, P(s * 21, 546, 722), P(s * 38, 592, 678), 8 * K, .13, V((s, -.4, .2)), GOLD, **SPK)
feather(HD, P(0, 530, 722), P(0, 560, 672), 10 * K, .14, V((1, 0, 0)), GOLD, **SPK)
feather(HD, P(0, 506, 730), P(0, 528, 706), 7 * K, .11, V((1, 0, 0)), COAL, **SPK)
feather(HD, P(0, 550, 712), P(0, 588, 684), 10 * K, .12, V((1, 0, 0)), RED, **SPK)
MO = Part('Mouth_Upper', 'Head', HD.origin, 'Head')
hull(MO, mirror(P(18, 540, 768), P(12, 480, 778), P(0, 470, 778), P(16, 540, 774), P(10, 482, 782), P(0, 474, 782)), ('mouth', 1), 3)
JW = Part('Jaw', 'Head', P(0, 545, 762), 'Head')
hull(JW, mirror(P(20, 552, 758), P(20, 540, 774), P(12, 500, 795), P(7, 484, 799), P(0, 481, 800), P(0, 484, 811), P(7, 488, 810), P(15, 538, 795), P(0, 540, 797), P(0, 552, 770)), lambda i, c, n: BEL(i, c, n) if n.z < .2 else ('mouth', 1), 3)
hull(JW, mirror(P(21, 548, 762), P(21, 536, 775), P(14, 498, 796), P(18, 535, 785), P(18, 552, 778)), RED, 3)
seg(JW, P(0, 540, 776), P(0, 494, 795), px((0, 5, 11), (.6, 4, 9), (1, 1, 4)), ('mouth', 3), V((0, 0, .06)), (0, 0, 1), 7)
TE = Part('Teeth_Upper', 'Head', HD.origin, 'Head')
TJ = Part('Teeth_Lower', 'Head', JW.origin, 'Jaw')
for s in (-1, 1):
    for t, h in ((.0, 13), (.22, 9), (.42, 11), (.62, 8), (.82, 7)):
        a = P(s * (12 + 8 * t), 464 + 62 * t, 775 - 3 * t)
        claw(TE, a, a + V((0, .02, -h * K)), 3.0 * K, tone('tooth', 1, 3, 2.2), 0, (0, 1, 0))
        b = P(s * (8 + 8 * t), 489 + 44 * t, 800 - 20 * t)
        claw(TJ, b, b + V((0, -.02, h * .85 * K)), 2.8 * K, tone('tooth', 1, 3, 2.2), 0, (0, 1, 0))
EY, LD = Part('Eyes', 'Eyes', HD.origin, 'Head'), Part('Eyelids', 'Eyes', HD.origin, 'Head')
for s in (-1, 1):
    c, _ = ray(HD, P(s * 60, 509, 746), (-s, 0, 0))
    d = V((s * .82, -.55, .14)).normalized()
    al = lambda q: almond(9 * K * q, 5.2 * K * q, .42, 10, .1, -s)
    flatdisc(EY, c, d, al(1.35), .02, .14, ('coal', 0))
    flatdisc(EY, c, d, al(1), .05, .08, ('eye', 1))
    flatdisc(EY, c, d, al(.55), .065, .05, ('eye', 3))
    flatdisc(LD, c, d, al(1.2), .085, .02, tone('red', 1, 3, 1.8))

# ================================================================ legs
for s, side in ((-1, 'Right'), (1, 'Left')):
    A, B, C = P(s * 48, 642, 812), P(s * 60, 660, 862), P(s * 62, 622, 898)
    U = Part('Front_%s_Upper' % side, 'Legs', A, 'Torso')
    seg(U, A + V((-s * .1, 0, .15)), B, px((0, 28, 20), (.35, 27, 20), (.75, 18, 15), (1.05, 14, 12)), RED, (s * .06, .02, 0), (0, -1, 0), 9)
    feather(U, P(s * 70, 636, 798), P(s * 64, 676, 842), 15 * K, .09, V((s, 0, .3)), RED)
    feather(U, P(s * 74, 632, 802), P(s * 68, 664, 826), 8 * K, .10, V((s, 0, .3)), GOLD, jag=.3)
    feather(U, B + V((s * .05, .05, .1)), B + V((s * .12, .62, .35)), 8 * K, .08, V((s, 0, 0)), COAL, **SPK)
    W = Part('Front_%s_Lower' % side, 'Legs', B, U.name)
    seg(W, B + V((0, .02, .08)), C, px((0, 15, 13), (.3, 17, 14), (.75, 12, 11), (1.05, 12, 11)), RED, (0, .05, 0), (0, -1, 0), 8)
    feather(W, P(s * 66, 626, 890), P(s * 70, 668, 842), 9 * K, .10, V((s, -.6, .2)), GOLD)
    F = Part('Front_%s_Foot' % side, 'Legs', C, W.name)
    paw(F, C, P(s * 64, 580, 932), 17 * K, 17 * K, 4, RED, COAL, 13 * K, 1.3, .5, 12 * K)
    A, B, C = P(s * 38, 758, 808), P(s * 54, 738, 858), P(s * 57, 792, 890)
    U = Part('Rear_%s_Upper' % side, 'Legs', A, 'Torso')
    seg(U, A + V((-s * .1, 0, .15)), B, px((0, 28, 18), (.35, 34, 22), (.75, 23, 17), (1.05, 13, 12)), RED, (s * .10, .10, 0), (0, -1, 0), 9)
    feather(U, P(s * 62, 748, 800), P(s * 66, 770, 846), 16 * K, .09, V((s, 0, .3)), RED)
    feather(U, P(s * 65, 742, 806), P(s * 69, 766, 830), 8 * K, .10, V((s, 0, .3)), GOLD, jag=.3)
    W = Part('Rear_%s_Lower' % side, 'Legs', B, U.name)
    seg(W, B + V((0, 0, .06)), C, px((0, 15, 13), (.35, 15, 12.5), (.8, 9.5, 9.5), (1.05, 10, 10)), RED, (0, .02, .04), (0, -1, 0), 8)
    feather(W, C + V((s * .06, .02, .02)), C + V((s * .05, .42, .34)), 7 * K, .07, V((s, 0, 0)), COAL, **SPK)
    F = Part('Rear_%s_Foot' % side, 'Legs', C, W.name)
    paw(F, C, P(s * 60, 758, 932), 15 * K, 15 * K, 4, RED, COAL, 12 * K, 1.3, .5, 10 * K)

# ================================================================ wings
for s, side in ((-1, 'Right'), (1, 'Left')):
    Q = lambda q: P(s * q[0], q[1], q[2])
    SH, EL, WR = (26, 652, 776), (72, 676, 738), (108, 630, 684)
    F1, F2, F3 = ((WR, (150, 760, 662), (200, 896, 724)), (WR, (140, 742, 706), (172, 852, 780)), (WR, (112, 700, 734), (126, 758, 812)))
    BD = (32, 742, 792)
    n = ((Q(F1[2]) - Q(WR)).cross(Q(F3[2]) - Q(WR))).normalized()
    AR = Part('Wing_%s_Arm' % side, 'Wings', Q(SH), 'Torso')
    H1 = Part('Wing_%s_Finger_1' % side, 'Wings', Q(WR), AR.name)
    H2 = Part('Wing_%s_Finger_2' % side, 'Wings', Q(WR), AR.name)
    H3 = Part('Wing_%s_Finger_3' % side, 'Wings', Q(WR), AR.name)
    seg(AR, Q((14, 645, 786)), Q(EL), px((0, 15, 14), (.5, 11, 10), (1.03, 8.5, 8)), COAL, (0, 0, 0), (0, 0, 1), 7)
    seg(AR, Q(EL), Q(WR), px((-.05, 8.5, 8.5), (.5, 8, 7.5), (1.03, 8.5, 8)), COAL, (0, 0, 0), (0, 0, 1), 7)
    rock(AR, Q(EL), (9 * K,) * 3, COAL, 12, 2)
    rock(AR, Q(WR), (11 * K,) * 3, RED, 14, 3)
    seg(AR, Q((14, 640, 794)), Q((62, 662, 752)), px((0, 16, 12), (.5, 13, 9), (1, 4, 4)), RED, (0, 0, 0), (0, 0, 1), 7)
    feather(AR, Q((106, 652, 672)), Q((116, 606, 712)), 12 * K, .20, V((s, .2, .5)), GOLD, 0, 1, .12, **SPK)          # claw at the wrist
    feather(AR, Q((108, 618, 690)), Q((124, 684, 654)), 11 * K, .16, V((s, .2, .5)), GOLD, **SPK)

    def finger(part, f, r0):
        c = Curve([Q(f[0]), Q(f[1]), Q(f[2])], n, 8)
        tube(part, c, px((0, r0, r0), (.45, r0 * .8, r0 * .8), (.55, r0 * .85, r0 * .85), (.82, r0 * .5, r0 * .5), (1, .6, .6)), COAL, 6)
        return c
    c1, c2, c3 = finger(H1, F1, 6.8), finger(H2, F2, 6), finger(H3, F3, 5.6)
    body = Curve([Q(EL), Q((52, 712, 768)), Q(BD)], n, 8)

    def web(part, a, b, dip, lift):
        """membrane between two bones; its free edge is hollow and golden, with a point at each bone"""
        G, vals = [], {}
        NR, NC = 6, 6
        for i in range(NR + 1):
            row = []
            for j in range(NC + 1):
                u, v = i / NR, j / NC
                e = u * (1 - dip * sin(pi * v))
                p = a.at(e)[0].lerp(b.at(e)[0], v) + n * lift * sin(pi * v) * u
                row.append(p)
                edge = max((u - .62) / .38 if u > .62 else 0, 0)
                vals[(i, j)] = min(1, .12 + .45 * u + .55 * edge ** 1.3 * (1 if 0 < j < NC else .9) + (.06 if (i + j) % 2 else 0))
            G.append(row)
        sheet(part, G, .055, lambda i, j, k: 'wing', vals)
    web(H2, c1, c2, .30, .14)
    web(H3, c2, c3, .30, .14)
    web(AR, c3, Curve([Q(WR), Q(EL), Q((54, 716, 770)), Q(BD)], n, 8), .22, .06)
    tip = c1.at(.62)[0], c1.at(1.03)[0]
    feather(H1, tip[0], tip[1], 6 * K, .10, n, GOLD)

# ================================================================ effects
HIDE = ['Eyelids']
for j in range(10):
    p = Part('Ember_%02d' % (j + 1), 'Embers', V((0, 0, .2)), ROOT)
    drop(p, .06 + .02 * (j % 3), 'blaze', (1, .8, .55)[j % 3], 2.0)
    HIDE.append(p.name)
for s, side in ((-1, 'Right'), (1, 'Left')):                # claw marks in the air: four crescents, drawn downwards
    p = Part('Claw_Slash_%s' % side, 'Attack_Slash', V((0, 0, 1.2)), ROOT)
    for i in range(4):
        x = (i - 1.5) * .26
        c = Curve([p.origin + V((x * .8, .25, 1.0)), p.origin + V((x, -.42, .25)), p.origin + V((x * 1.1, -.35, -.95 + .12 * abs(i - 1.5)))], (0, 1, 0), 6)
        tube(p, c, [(0, .02, .01), (.3, .07, .05), (.6, .10, .06), (.85, .06, .04), (1, .01, .01)], rows_grad('blaze', (0, .25, .6, .9, 1), 4), 4)
    HIDE.append(p.name)
result = build(HIDE)
