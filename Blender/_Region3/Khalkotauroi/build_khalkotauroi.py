"""Builds Khalkotauroi, the bronze bull. 1 unit = 1 stud, faces -Y, +X is the right side of the front view.
P(dx, sx, gy): pixels of the reference: dx from the middle of the FRONT view, sx across the SIDE view (front to back), gy down.
Every rune is its own piece, with its origin in the middle, so it can pulse; the gear turns on its X axis."""
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = BL + r"\_Region3\Khalkotauroi", 'Khalkotauroi', 'KT_', 'Khalkotauroi_Root'
PAL = {
    'bronze': ('6a3a16', '9a5e26', 'c2823a', 'e6ae5e'),
    'aged':   ('43240f', '6b3d19', '905727', 'b87a3c'),
    'iron':   ('1d1618', '2c2224', '403234', '5e4c4c'),
    'gold':   ('b06a10', 'e09a1c', 'ffc436', 'ffe67c'),
    'eye':    ('1290e0', '1fc0ff', '7fe6ff', 'eafcff'),
}
MATERIAL = {'bronze': 'KT_Bronze_Metal', 'aged': 'KT_Aged_Bronze_Metal', 'iron': 'KT_Black_Iron_Metal', 'gold': 'KT_Gold_Ring', 'eye': 'KT_Glowing_Eyes'}
GLOW = {'eye': .95}
GRAD = {'rune':  ('KT_Glowing_Runes', [(0, 'c2500a'), (.5, 'ff8a14'), (1, 'ffd850')], (-.6, .7)),
        'blaze': ('KT_Forge_Fire', [(0, 'e8480c'), (.3, 'ff7e10'), (.65, 'ffb41c'), (1, 'ffee58')], (-.5, 1.2))}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
exec(open(BL + r"\_Kit\shapes_kit.py", encoding="utf-8").read())
K = .02


def P(dx, sx, gy):
    return V((dx * K, (sx - 680) * K, (948 - gy) * K))


def px(*rows):
    return [(x, h * K, w * K) for x, h, w in rows]


BRO, AGE, IRON, GOLD = tone('bronze', 0, 3, 1.7, 1.1, .3), tone('aged', 0, 3, 1.6, 1.1, .3), tone('iron', 0, 3, 1.4, 1.2, .35), tone('gold', 0, 3, 1.8, 1.1, .2)
RUNE = []


def sign(kind, c, d, size, parent, up=(0, 0, 1), w=.085):
    q = Part('Rune_%02d' % (len(RUNE) + 1), 'Runes', c, parent)
    rune(q, c, d, RUNES[kind], size, w, up)
    RUNE.append(q.name)


def shield(part, c, d, outline, depth, kind=None, size=.3, up=(0, 0, 1), col=None, back=.18, w=.085):
    armor(part, c, d, outline, depth, back, col or BRO, up)
    if kind:
        sign(kind, V(c) + V(d).normalized() * depth, d, size, part.name, up, w)


EMPTIES.append(('Anim_Corpo', P(0, 690, 800), ROOT))
# ================================================================ torso
TC = Curve([P(0, 530, 800), P(0, 580, 778), P(0, 660, 795), P(0, 740, 800), P(0, 812, 796)])
TR = px((0, 44, 44), (.12, 74, 74), (.24, 82, 84), (.42, 66, 74), (.62, 52, 62), (.82, 48, 60), (1, 30, 40))
TO = Part('Torso', 'Body', P(0, 690, 800), 'Anim_Corpo')
tube(TO, TC, TR, IRON, 12)
SK = Skin(TC, TR)
AR = Part('Armor_Plates', 'Body', TO.origin, 'Torso')
shell(AR, SK, .075, .235, -180, 180, .13, .17, BRO, 16, .16)                          # collar
CH = Part('Chest', 'Body', TO.origin, 'Torso')
hull(CH, mirror(P(34, 533, 800), P(46, 545, 838), P(22, 546, 862), P(0, 542, 874), P(0, 524, 830), P(0, 584, 874), P(32, 584, 862), P(16, 526, 800)), BRO, 3)
for s in (-1, 1):
    shield(CH, P(s * 27, 531, 838), (s * .55, -.82, -.08), poly(5, .42, .36, .25), .14, 'arrow' if s > 0 else 'dash', .2)
for s in (-1, 1):
    p, n, t = SK.at(.155, s * 42)
    shield(AR, p + n * .13, n, poly(6, .62, .50, 0, (1, .9, 1.05)), .20, 'hook' if s > 0 else 'zig', .30, V((0, .25, 1)))
    p, n, t = SK.at(.42, s * 36)
    shield(AR, p, n, poly(5, .62, .55, .2), .22, None, .3, V((0, 0, 1)), AGE)
    p, n, t = SK.at(.53, s * 78)
    shield(AR, p, n, [(-.42, .62), (.36, .58), (.48, -.40), (.10, -.72), (-.40, -.52)], .24, 'flag', .34)
    p, n, t = SK.at(.50, s * 122)
    shield(AR, p, n, [(-.6, .34), (.5, .4), (.6, -.2), (-.45, -.4)], .16, None, .3, V((0, 0, 1)), AGE)
    p, n, t = SK.at(.64, s * 116)
    shield(AR, p, n, [(-.4, .45), (.4, .5), (.5, -.35), (-.3, -.5)], .16)
    p, n, t = SK.at(.72, s * 40)
    shield(AR, p, n, [(-.7, .34), (.6, .4), (.75, -.3), (-.6, -.36)], .18, None, .3, V((0, 0, 1)), AGE)
for x, w in ((.34, .72), (.46, .66), (.58, .56), (.70, .50)):                          # belly plates
    p, n, t = SK.at(x, 180)
    shield(AR, p, n, [(-.36, w), (.36, w * .9), (.36, -w * .9), (-.36, -w)], .12, None, .3, V((1, 0, 0)), AGE)
for x, w in ((.84, .5), (.95, .4)):
    p, n, t = SK.at(x, 0)
    shield(AR, p, n, [(-w * .8, .26), (0, .36), (w * .8, .26), (w * .8, -.26), (-w * .8, -.26)], .16, None, .3, V((0, -1, 0)))

# ================================================================ gear on the back
G = P(0, 672, 722)
SU = Part('Gear_Support', 'Back_Gear', G, 'Torso')
for s in (-1, 1):
    x = s * 26 * K
    hull(SU, [V((x + u, y, z)) for u in (-.10, .10) for y, z in ((G.y - .95, 3.55), (G.y + .95, 3.40), (G.y + .28, G.z + .16), (G.y - .28, G.z + .16), (G.y - .95, 3.0), (G.y + .95, 2.9))], AGE, 3)
    drum(SU, V((x + s * .12, G.y, G.z)), (s, 0, 0), .44, .18, BRO, 6, .3)
    drum(SU, V((x + s * .24, G.y, G.z)), (s, 0, 0), .25, .14, IRON, 6, .3)
for y in (-1.35, 1.40):                                                                # rails in front of and behind the slot
    box(SU, V((0, G.y + y, 3.52 - .06 * y)), (1.1, .34, .7), IRON)
GE = Part('Main_Gear', 'Back_Gear', G, 'Gear_Support')
TH, N = .30, 24


def ringed(r0, r1, th, n, col, flat=()):
    v = [G + V((x, cos(2 * pi * k / n) * r, sin(2 * pi * k / n) * r)) for k in range(n) for x, r in ((-th, r1 - .05), (-th + .05, r1), (th - .05, r1), (th, r1 - .05), (th, r0), (-th, r0))]
    GE.solid(v, [[k * 6 + j, k * 6 + (j + 1) % 6, (k + 1) % n * 6 + (j + 1) % 6, (k + 1) % n * 6 + j] for k in range(n) for j in range(6)], col)


GCOL = lambda i, c, n: ('bronze', 2 if abs(n.x) > .5 else 1)
ringed(1.06, 1.36, TH, N, GCOL)
for k in range(12):
    a = 2 * pi * k / 12
    d, e = V((0, cos(a), sin(a))), V((0, -sin(a), cos(a)))
    hull(GE, [G + d * r + e * w * q + V((x * t, 0, 0)) for r, w, t in ((1.30, .21, TH * .92), (1.58, .19, TH * .92), (1.64, .14, TH * .75)) for q in (-1, 1) for x in (-1, 1)], GCOL, 2)
for k in range(6):
    a = 2 * pi * (k + .5) / 6
    d, e = V((0, cos(a), sin(a))), V((0, -sin(a), cos(a)))
    hull(GE, [G + d * r + e * w * q + V((x * .17, 0, 0)) for r, w in ((.3, .15), (1.1, .12)) for q in (-1, 1) for x in (-1, 1)], IRON, 2)
drum(GE, G, (1, 0, 0), .52, .62, BRO, 10, .15)

# ================================================================ neck and head
NK = Part('Neck', 'Body', P(0, 552, 782), 'Torso')
seg(NK, P(0, 580, 780), P(0, 505, 768), px((0, 52, 48), (.4, 48, 44), (.75, 42, 38), (1, 32, 30)), IRON, (0, 0, .1), (0, 0, 1), 10)
NS = Skin(Curve([P(0, 580, 780), P(0, 542, 772), P(0, 505, 768)]), px((0, 52, 48), (.4, 48, 44), (.75, 42, 38), (1, 32, 30)))
shell(NK, NS, .50, .82, -75, 75, .05, .11, AGE, 8, .09)
HD = Part('Head', 'Head', P(0, 518, 768), 'Neck')
hull(HD, mirror(P(30, 522, 738), P(33, 496, 748), P(24, 460, 772), P(18, 446, 796), P(20, 454, 814), P(23, 486, 826), P(27, 518, 806), P(0, 442, 800), P(0, 504, 722), P(0, 490, 832)), IRON, 3)
hull(HD, mirror(P(20, 466, 784), P(19, 440, 790), P(21, 438, 806), P(14, 444, 820), P(0, 434, 789), P(0, 433, 806), P(21, 470, 812), P(0, 448, 822)), AGE, 3)
hull(HD, mirror(P(15, 486, 742), P(10, 441, 781), P(16, 450, 789), P(21, 478, 768), P(0, 437, 779), P(0, 486, 734)), BRO, 3)
hull(HD, mirror(P(21, 512, 704), P(27, 502, 726), P(15, 474, 748), P(0, 466, 751), P(0, 508, 696), P(24, 526, 722), P(0, 532, 712), P(0, 484, 718), P(12, 488, 716)), BRO, 3)
sign('diamond', P(0, 477, 731.5), (0, -.9, .47), .22, 'Head', w=.07)
for s in (-1, 1):
    hull(HD, [P(s * a, b, c) for a, b, c in ((10, 468, 752), (13, 478, 742), (40, 488, 736), (42, 502, 742), (36, 484, 748), (14, 472, 759), (34, 500, 752))], BRO, 3)
    hull(HD, [P(s * a, b, c) for a, b, c in ((36, 497, 766), (30, 474, 778), (24, 464, 792), (24, 474, 804), (31, 503, 806), (37, 517, 778), (20, 480, 790), (20, 510, 785))], BRO, 3)
    c, _ = ray(HD, P(s * 90, 500, 787), (-s, 0, 0))
    sign('vee', c, (s, -.22, 0), .13, 'Head', w=.055)
    feather(HD, P(s * 32, 512, 748), P(s * 72, 520, 738), 13 * K, .12, V((0, -1, .35)), BRO, side=s * .06)
    feather(HD, P(s * 38, 508, 748), P(s * 64, 514, 740), 7 * K, .11, V((0, -1, .35)), 'rune', .2, .8, side=s * .06)
    disc(HD, P(s * 11, 435, 799), V((s * .5, -1, 0)), .10, .075, ('iron', 0), .05, n=6)
    HO = Part('Horn_%s' % ('Left' if s > 0 else 'Right'), 'Head', P(s * 26, 504, 724), 'Head')
    HC = Curve([P(s * 18, 508, 724), P(s * 62, 492, 726), P(s * 104, 462, 726), P(s * 123, 448, 700), P(s * 111, 450, 664), P(s * 78, 460, 632)], (0, 1, .2), 8)
    rows = []
    for x, r in ((0, 19), (.10, 20), (.12, 17), (.24, 18), (.26, 15.5), (.38, 16.5), (.40, 14.5), (.52, 14.5), (.54, 12.5), (.66, 11.5), (.80, 7.5), (1, .5)):
        rows.append((x, r, r))
    tube(HO, HC, px(*rows), IRON, 8)
    HS = Skin(HC, px(*rows))
    for x in (.45, .60, .72):
        shell(HO, HS, x, x + .022, -180, 180, .02, .02, lambda i, c, n: ('rune', Same(.55)), 8, .05)
EY, LD = Part('Eyes', 'Eyes', HD.origin, 'Head'), Part('Eyelids', 'Eyes', HD.origin, 'Head')
for s in (-1, 1):
    c, d = P(s * 27, 467, 766), V((s * .62, -.78, .05)).normalized()
    al = lambda q: almond(10 * K * q, 6 * K * q, .40, 10, .1, -s)
    flatdisc(EY, c, d, al(1.35), .03, .3, ('iron', 0))
    flatdisc(EY, c, d, al(1), .06, .1, ('eye', 1))
    flatdisc(EY, c, d, al(.55), .075, .05, ('eye', 3))
    flatdisc(LD, c, d, al(1.2), .095, .03, tone('aged', 1, 3, 1.8))
NR = Part('Nose_Ring', 'Head', P(0, 437, 806), 'Head')
torus(NR, P(0, 434, 822), (0, 1, -.15), 17 * K, 3.6 * K, GOLD, 14, 6)

# ================================================================ legs
FIRE = []
for s, side in ((-1, 'Right'), (1, 'Left')):
    for front in (True, False):
        nm = ('Front_' if front else 'Rear_') + side
        if front:
            A, B, C, F = P(s * 80, 592, 782), P(s * 97, 616, 842), P(s * 103, 592, 908), P(s * 104, 576, 948)
        else:
            A, B, C, F = P(s * 62, 772, 796), P(s * 86, 834, 852), P(s * 92, 838, 910), P(s * 94, 826, 948)
        U = Part(nm + '_Upper', 'Legs', A, 'Torso')
        L = Part(nm + '_Lower', 'Legs', B, U.name)
        H = Part(nm + '_Hoof', 'Legs', C, L.name)
        X = V((s, 0, 0))
        if front:
            rock(U, A, (30 * K, 40 * K, 46 * K), IRON, 22, 3)
            seg(U, A, B, px((0, 30, 24), (.6, 27, 22), (1, 22, 18)), IRON, n=8)
            shield(U, P(s * 104, 610, 762), (s * .82, .10, .42), poly(6, .74, .66, .3, (1, .92, 1.04)), .26, 'zig', .36)
            shield(U, P(s * 104, 566, 790), (s * .62, -.76, .16), poly(6, .56, .60, 0, (1, 1.05, .92)), .26, 'diamond' if s < 0 else 'hook', .33)
            shield(U, P(s * 104, 640, 796), (s * .9, .42, .02), poly(5, .42, .44, .1), .2, None, col=AGE)
            r = 27
        else:
            rock(U, P(s * 62, 778, 800), (28 * K, 44 * K, 44 * K), IRON, 22, 5)
            seg(U, P(s * 66, 785, 805), B, px((0, 36, 26), (.5, 30, 22), (1, 20, 17)), IRON, n=8)
            shield(U, P(s * 80, 776, 796), (s, .02, .16), [(-.98, .62), (.10, .82), (.84, .66), (.76, -.10), (.34, -.80), (-.52, -.62)], .30, 'key', .50, w=.10)
            shield(U, P(s * 90, 812, 836), (s * .95, .2, .3), poly(5, .40, .34, .15), .16, None, col=AGE)
            shield(U, P(s * 80, 822, 806), (s * .5, .8, .35), poly(5, .42, .40, .15), .16, None, col=BRO)
            r = 21
        for q, col in ((r, IRON), (r * .62, AGE), (r * .36, IRON)):
            drum(L, B + X * ((r - q) * .25 * K), X, q * K, (30 + (r - q) * .5) * K, col, 8, .2)
        if front:
            sign('cee', B + X * (17.5 * K), X, .36, L.name, w=.075)
        seg(L, B, C, px((0, 22, 17), (.4, 20, 17), (.8, 14, 13), (1.05, 13, 13)), IRON, n=8)
        m = B.lerp(C, .48)
        shield(L, m + V((s * .26, -.12, .02)), (s * .8, -.6, .1), [(-.34, .42), (.30, .46), (.38, 0), (.04, -.52), (-.36, -.30)], .16, 'diamond' if front else 'dash', .24, w=.07)
        shield(L, m + V((s * .14, .26, .05)), (s * .5, .86, .1), poly(5, .34, .38, .25), .14, None, col=AGE)
        shield(L, m + V((-s * .22, -.10, 0)), (-s * .9, -.4, .1), poly(5, .30, .36, .25), .12, None, col=AGE)
        drum(H, C, X, 14 * K, 30 * K, IRON, 8, .2)
        for q in (-1, 1):                                                              # cloven hoof
            hull(H, [F + V((q * (9 + w) * K, y * K, z * K)) for w, y, z in ((-7.6, -25, 0), (15, -18, 0), (17, 14, 0), (-7.6, 18, 0), (-7.0, -9, 30), (9, -7, 30), (10, 14, 30), (-7.0, 15, 30), (5, -26, 0), (4, -19, 18), (13, -13, 16))], tone('iron', 0, 3, 1.5, 1.2, .3), 3)
        band(H, F + V((0, 4 * K, 30 * K)), (0, 0, 1), (17 * K, 19 * K), .16, .10, BRO, 8)
        for i, (n, h, w, rr, v0, v1) in enumerate(((8, .95, .24, 20, .75, -.05), (6, .75, .20, 17, 1.1, .45))):
            q = Part('Hoof_Fire_%s_%s' % (nm, 'AB'[i]), 'Hoof_Fire', F + V((0, 3 * K, 25 * K)), H.name)
            fire_ring(q, q.origin, rr * K, h, n, 'blaze', w, .34 if i == 0 else .22, v0, v1, .5 * i)
            FIRE.append(q.name)

# ================================================================ tail
QC = Curve([P(0, 800, 768), P(0, 826, 750), P(0, 860, 750), P(0, 892, 770), P(0, 920, 786), P(0, 956, 790)])
QR = []
for i in range(7):
    a = i / 7
    QR += [(a, 10.5 - 4 * a, 10.5 - 4 * a), (a + .115, 9.5 - 4 * a, 9.5 - 4 * a), (a + .125, 7 - 3 * a, 7 - 3 * a)]
QR.append((1, 5, 5))
TAIL, QS = chain(['Tail_%d' % i for i in range(1, 6)], 'Tail', QC, px(*QR), (0, .2, .4, .6, .8, 1), AGE, 'Torso', 8, 1., 5)
for j, q in enumerate(TAIL):
    shell(q, QS, j * .2 + .03, j * .2 + .11, -180, 180, .02, .02, IRON if j < 3 else BRO, 8, .05)
c = QC.at(.90)[0]
seg(TAIL[4], QC.at(.78)[0], QC.at(.99)[0], px((0, 8, 8), (.25, 13, 13), (.7, 14, 14), (1, 9, 9)), BRO, n=7)
q = lambda e, o=P(0, 948, 790): o + V((e[0] * K, e[1] * K, e[2] * K))
for i, tongues in enumerate((((( 0, 0, 0), (0, 165, 46), 20, .75, -.05), ((0, 10, 6), (10, 112, 66), 15, .7, 0), ((0, 14, -8), (-8, 118, -26), 16, .7, -.05), ((0, 0, 8), (-12, 60, 44), 11, .7, 0), ((0, 0, -8), (12, 66, -34), 11, .7, 0), ((0, 30, 0), (26, 104, 14), 13, .7, 0), ((0, 30, 0), (-26, 96, 24), 13, .7, 0)),
                             (((0, -6, 0), (0, 122, 30), 13, 1.1, .5), ((0, 0, 6), (6, 82, 42), 10, 1.1, .5), ((0, 0, -6), (-6, 84, -12), 10, 1.1, .5), ((0, 0, 0), (16, 76, 8), 10, 1.1, .5)))):
    TF = Part('Tail_Fire_' + 'AB'[i], 'Tail_Fire', P(0, 948, 790), 'Tail_5')
    for a, b, w, v0, v1 in tongues:
        nn = V((1, 0, 0)) if abs(b[0]) < 15 else V((0, 0, 1))
        feather(TF, q(a), q(b), w * K * (1.15 if i == 0 else 1.25), .13 if i == 0 else .22, nn, 'blaze', v0, v1, 0, R.choice((-.12, .12)), .25, shape=((0, .5), (.2, 1), (.45, .82), (.7, .5), (.88, .2)))
    FIRE.append(TF.name)

# ================================================================ effects
HIDE = ['Eyelids']
for j in range(10):
    p = Part('Ember_%02d' % (j + 1), 'Embers', V((0, 0, .2)), ROOT)
    drop(p, .06 + .02 * (j % 3), 'blaze', (1, .8, .55)[j % 3], 2.0)
    HIDE.append(p.name)
for j in range(12):                                         # flames left on the ground by the hooves
    p = Part('Fire_Trail_%02d' % (j + 1), 'Fire_Trail', V((0, 0, 0)), ROOT)
    for x, y, h in ((0, 0, .9), (.2, .22, .6), (-.2, .15, .66), (.05, -.25, .5), (-.08, .42, .45)):
        feather(p, V((x, y, 0)), V((x * 1.3, y + .28, h * R.uniform(.9, 1.1))), .17, .07, V((R.uniform(-.5, .5), 1, 0)), 'blaze', 1.05, .0, .1, .06, .2, shape=((0, .7), (.2, 1), (.45, .8), (.7, .46), (.88, .18)))
    HIDE.append(p.name)
p = Part('Horn_Impact', 'Attack_Impact', V((0, 0, 0)), ROOT)
for k in range(12):
    a = 2 * pi * k / 12
    o = V((cos(a), 0, sin(a)))
    l = 1.5 if k % 2 == 0 else .95
    feather(p, o * .28 + V((0, -.1, 0)), o * l + V((0, .25, 0)), .17, .06, V((0, 1, 0)), 'blaze', 1.05, .15)
HIDE.append(p.name)
result = build(HIDE)
