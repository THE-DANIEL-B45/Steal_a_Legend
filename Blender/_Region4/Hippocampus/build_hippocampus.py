"""Builds the Hippocampus, the enchanted sea horse. 1 unit = 1 stud, faces -Y, +X is the right side of the front view.
P(dx, sx, gy): pixels of the reference: dx from the middle of the FRONT view, sx across the SIDE view (front to back), gy down.
Two front legs and one long tail; every lock of the mane and every fin is its own piece, so it can wave."""
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = BL + r"\_Region4\Hippocampus", 'Hippocampus', 'HC_', 'Hippocampus_Root'
PAL = {
    'pink':   ('b8468e', 'd85fa8', 'ee82c2', 'ffaedd'),
    'light':  ('d48cc0', 'eab0d8', 'f8cdea', 'ffe6f6'),
    'blue':   ('2350b4', '2f6cd2', '438aec', '6cb0ff'),
    'cyan':   ('2a86dc', '35a8f0', '4cc8fc', '8ce8ff'),
    'dark':   ('200c2e', '341644', '4c2460', '6a3a80'),
    'hoof':   ('3c1444', '56205c', '702f74', '8c4690'),
    'iris':   ('8c0a58', 'd01a84', 'ff4cae', 'ffb4e2'),
    'white':  ('d8c8e4', 'efe4f6', 'fbf6ff', 'ffffff'),
    'bubble': ('4a9ce0', '7cc6f4', 'b0e4ff', 'eefbff'),
}
MATERIAL = {'pink': 'HC_Pink_Body', 'light': 'HC_Light_Pink', 'blue': 'HC_Blue_Tail', 'cyan': 'HC_Cyan_Markings', 'dark': 'HC_Eyeliner', 'hoof': 'HC_Hooves', 'iris': 'HC_Pink_Eyes', 'white': 'HC_Eye_White', 'bubble': 'HC_Bubbles'}
GLOW = {'iris': .35, 'bubble': .3}
GRAD = {'fin':  ('HC_Light_Blue_Fins', [(0, '1f62d0'), (.38, '2f98ee'), (.70, '46c8ff'), (1, 'b4f4ff')], (.5, 2.6)),
        'mane': ('HC_Mane', [(0, 'f07abf'), (.24, 'd456b4'), (.42, '9a5cd4'), (.58, '5080e8'), (.80, '3cb4f8'), (1, '8eeeff')], (.6, 3.5))}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
exec(open(BL + r"\_Kit\shapes_kit.py", encoding="utf-8").read())
K = .0168


def P(dx, sx, gy):
    return V((dx * K, (sx - 660) * K, (942 - gy) * K))


def px(*rows):
    return [(x, h * K, w * K) for x, h, w in rows]


PINK, LIGHT, BLUE, CYAN, DARK, HOOF = [tone(n, 0, 3, m, 1.1, .3) for n, m in (('pink', 1.6), ('light', 1.8), ('blue', 1.5), ('cyan', 1.7), ('dark', 1.2), ('hoof', 1.4))]
EMPTIES.append(('Anim_Corpo', P(0, 600, 810), ROOT))

# ================================================================ body and tail: one long tube
TC = Curve([P(0, 528, 804), P(0, 580, 806), P(0, 640, 810), P(0, 700, 826), P(0, 760, 858), P(0, 820, 880), P(0, 870, 874), P(0, 912, 846)])
TR = px((0, 30, 36), (.10, 44, 48), (.22, 44, 47), (.42, 48, 42), (.56, 42, 36), (.70, 28, 24), (.82, 18, 15), (.92, 12, 10), (1, 8, 7))
CUT = (0, .27, .42, .55, .67, .78, .89, 1)
BODY = ['Torso', 'Body_Rear', 'Tail_1', 'Tail_2', 'Tail_3', 'Tail_4', 'Tail_5']


def skin(i, c, n):                                          # pink in front, blue behind, with flames at the border
    a = math.degrees(math.atan2(abs(c.x), n.z + 1e-6))
    edge = 752 + 30 * abs(((a / 36) % 2) - 1) - .10 * a
    return (BLUE if c.y / K + 660 > edge else PINK if n.z > -.72 else LIGHT)(i, c, n)


PT, SK = chain(BODY, 'Body', TC, TR, CUT, skin, 'Anim_Corpo', 12, 1., 5, .02)
AT_ = lambda x: PT[max(i for i in range(7) if CUT[i] <= x)]
for s in (-1, 1):                                           # markings on the back
    for x, l, w in ((.24, 44, .10), (.31, 58, .12), (.385, 66, .13), (.46, 74, .13), (.53, 70, .12)):
        stripe(AT_(x), SK, [(x, s * 12), (x + .022, s * (12 + l * .5)), (x + .062, s * (12 + l))], w, BLUE if x > .4 else CYAN)
for j, x in enumerate(grid([.60 + .042 * k for k in range(9)], 45, -157, 157)):         # scales of the tail
    r = 1.15 - x[0] * .8
    plates(AT_(x[0]), SK, [x], .62 * r, .30 * r, .05, BLUE if (j * 7) % 5 > 1 else CYAN, .10, .02)

# ================================================================ chest and neck
CH = Part('Chest', 'Body', P(0, 545, 800), 'Torso')
rock(CH, P(0, 538, 804), (44 * K, 34 * K, 46 * K), PINK, 30, 4)
hull(CH, mirror(P(15, 521, 742), P(18, 514, 762), P(28, 508, 792), P(25, 508, 816), P(0, 500, 798), P(0, 507, 766), P(0, 515, 738), P(0, 505, 832), P(12, 514, 838), P(0, 540, 852), P(28, 530, 800)), LIGHT, 3)
NC = Curve([P(0, 566, 790), P(0, 548, 766), P(0, 531, 742), P(0, 514, 712)], (0, 1, .4))
NR_ = px((0, 42, 40), (.3, 32, 30), (.65, 23, 22), (1, 21, 21))
(N1, N2), NS = chain(('Neck_Base', 'Neck'), 'Body', NC, NR_, (0, .5, 1), PINK, 'Torso', 11)
for i in range(5):
    x = .97 - i * .19
    shell(N2 if x > .55 else N1, NS, x, x - .24, 180 - 42, 180 + 42, .01, .045, LIGHT, 5, .06, -.05)

# ================================================================ head
HD = Part('Head', 'Head', P(0, 516, 706), 'Neck')
hull(HD, mirror(P(0, 480, 652), P(17, 484, 654), P(35, 500, 666), P(41, 502, 686), P(33, 512, 712), P(0, 520, 652), P(27, 530, 668), P(27, 534, 708), P(0, 540, 690), P(18, 490, 724), P(0, 500, 726), P(26, 476, 706), P(18, 464, 690), P(0, 464, 676)), PINK, 4)
hull(HD, mirror(P(0, 446, 703), P(11, 447, 706), P(14, 449, 716), P(0, 443, 712), P(0, 446, 724), P(11, 450, 725), P(0, 466, 730), P(14, 472, 728), P(26, 490, 720), P(25, 474, 702), P(15, 462, 692), P(0, 460, 686)), LIGHT, 4)
hull(HD, mirror(P(0, 482, 648), P(9, 480, 658), P(12, 466, 684), P(0, 462, 678), P(13, 486, 662), P(0, 490, 652)), LIGHT, 3)
for s in (-1, 1):
    disc(HD, P(s * 7, 445.5, 710), (s * .6, -1, .1), .05, .035, ('pink', 0), .05, n=6)
    seg(HD, P(0, 444.5, 720), P(s * 14, 456, 719), [(0, .012, .02), (.5, .016, .03), (1, .006, .02)], ('pink', 0), up=(0, 0, 1), n=4)
    feather(HD, P(s * 23, 506, 664), P(s * 62, 528, 616), 15 * K, .16, V((s * .35, -.9, .1)), PINK, side=-s * .10)        # ears
    feather(HD, P(s * 27, 501, 662), P(s * 57, 522, 624), 8.5 * K, .13, V((s * .35, -.9, .1)), LIGHT, side=-s * .10)
EY, LD = Part('Eyes', 'Eyes', HD.origin, 'Head'), Part('Eyelids', 'Eyes', HD.origin, 'Head')
for s in (-1, 1):
    d = V((s * .74, -.67, .06)).normalized()
    c, _ = ray(HD, P(s * 29, 476, 690) + d * 1.5, -d)
    q = K
    eye(EY, LD, c, d, (13.5 * q, 9.6 * q), s, .34, [(1.24, ('dark', 1), 0, .8 * q), (1.0, ('white', 2), 0, -.8 * q), (1, ('iris', 0), -s * 1 * q, 0, (9.2 * q, 9.6 * q)), (.80, ('iris', 1), -s * 1 * q, -.5 * q, (9.2 * q, 9.6 * q)),
        (.55, ('iris', 2), -s * 1 * q, -4 * q, (8.2 * q, 7 * q)), (.42, ('dark', 0), -s * 1 * q, .5 * q, (8.2 * q, 9.8 * q)), (.24, ('white', 3), -s * 4 * q, 4 * q, (8 * q, 9 * q))], PINK, back=.35)
    a, b, _ = around(c, d)
    for u, v, u2, v2, w in ((12, 7, 27, 14, 3.4), (14, 4, 27, 6, 3.0), (7, 9, 17, 20, 3.0)):                                # long lashes at the outer corner
        feather(EY, c + (a * s * u + b * v) * K + d * .06, c + (a * s * u2 + b * v2) * K - d * .02, w * K, .05, d, DARK, side=-s * .14, shape=((0, 1), (.4, .7), (.75, .35)))
    lock(EY, [c + (a * s * x + b * y) * K + d * .10 for x, y in ((-15, 1), (-7, 8.5), (4, 10.5), (16, 8))], 3.0 * K, .04, DARK, up=d, n=4, shape=((0, .3), (.3, .9), (.7, 1), (1, .5)))
    lock(HD, [c + (a * s * x + b * y) * K + d * .04 for x, y in ((-13, 11), (-2, 17), (13, 17))], 3.2 * K, .05, PINK, up=d, n=4)
    G = Part('Ear_Fin_%s' % ('Left' if s > 0 else 'Right'), 'Fins', P(s * 34, 512, 684), 'Head')
    for e, w in (((90, 572, 660), 9), ((86, 566, 680), 9), ((68, 552, 700), 8)):
        leaf(G, G.origin, P(s * e[0], *e[1:]), w * K, .06, V((s * -.4, -.75, .3)), 'fin', (.25, .62, .95), edge=.25, shape=((0, .25), (.3, .75), (.6, 1), (.78, .55), (.9, .3)))

# ================================================================ mane
MANE = []


def strand(root, pts, w, v0, v1, th=.10, up=(0, 0, 1), par='Head', scale=1):
    p = Part('Mane_%02d' % (len(MANE) + 1), 'Mane', P(*root), par)
    lock(p, [P(*root)] + [P(*q) for q in pts], w * K, th * 1.5, 'mane', v0, v1, up, 6)
    MANE.append(p.name)


strand((0, 500, 664), [(0, 474, 644), (0, 472, 622), (0, 486, 604), (3, 502, 606)], 17, 0, .06, .16, (0, -1, .4))         # crest on the forehead
strand((10, 498, 662), [(20, 484, 642), (18, 484, 622), (10, 498, 612)], 11, .05, .14, .13, (0, -1, .4))
strand((-10, 498, 662), [(-20, 484, 642), (-18, 484, 622), (-10, 498, 612)], 11, .05, .14, .13, (0, -1, .4))
strand((0, 512, 652), [(0, 545, 632), (0, 590, 640), (0, 625, 662), (0, 640, 652)], 19, .02, .22, .16)
strand((0, 528, 664), [(0, 575, 660), (0, 612, 690), (0, 655, 700), (0, 668, 676)], 25, .45, 1, .18)
strand((0, 536, 690), [(0, 580, 700), (0, 606, 726), (0, 640, 738), (0, 656, 720)], 25, .40, .95, .18, (0, 0, 1), 'Neck')
strand((0, 546, 720), [(0, 580, 735), (0, 602, 758), (0, 632, 768), (0, 648, 754)], 24, .35, .9, .18, (0, 0, 1), 'Neck_Base')
for s in (-1, 1):
    strand((s * 14, 510, 654), [(s * 26, 550, 640), (s * 34, 590, 654), (s * 38, 618, 682), (s * 46, 640, 678)], 15, .06, .40, .13, (s * .7, 0, 1))
    strand((s * 24, 518, 664), [(s * 40, 556, 672), (s * 52, 590, 706), (s * 66, 624, 722), (s * 78, 640, 706)], 19, .30, 1, .15, (s, .2, .5))
    strand((s * 28, 522, 684), [(s * 46, 552, 704), (s * 60, 572, 742), (s * 82, 592, 772), (s * 108, 598, 768)], 20, .22, 1, .15, (s, .1, .3))
    strand((s * 26, 526, 704), [(s * 42, 548, 734), (s * 52, 560, 776), (s * 72, 576, 812), (s * 98, 578, 812)], 20, .12, .95, .15, (s, .1, .2), 'Neck')
    strand((s * 22, 516, 712), [(s * 38, 518, 744), (s * 50, 522, 790), (s * 54, 532, 840), (s * 48, 546, 876)], 10, .10, .72, .13, (s, -.4, .1), 'Neck')
    strand((s * 20, 530, 726), [(s * 40, 552, 756), (s * 56, 566, 800), (s * 58, 576, 846), (s * 70, 590, 868)], 15, .28, .9, .14, (s, 0, .2), 'Neck')

# ================================================================ two front legs
for s, side in ((-1, 'Right'), (1, 'Left')):
    A, B, C = P(s * 28, 556, 826), P(s * 27, 540, 878), P(s * 26, 537, 918)
    U = Part('Front_%s_Upper' % side, 'Legs', A, 'Torso')
    seg(U, A + V((0, .1, .35)), B, px((0, 27, 20), (.35, 25, 18), (.7, 14, 12), (1, 10, 9.5)), PINK, (0, .06, 0), n=8)
    L = Part('Front_%s_Lower' % side, 'Legs', B, U.name)
    seg(L, B + V((0, 0, .08)), C, px((0, 10, 9.5), (.25, 11.5, 10), (.5, 8, 7.6), (.85, 7.5, 7.5), (1.05, 10, 9.5)), PINK, n=8)
    H = Part('Front_%s_Hoof' % side, 'Legs', C, L.name)
    band(H, C + V((0, 0, -.02)), (0, 0, 1), 9 * K, .13, .05, LIGHT, 8)
    for q in (-1, 1):
        hull(H, [P(s * 26 + q * w, y, g) for w, y, g in ((.8, 517, 942), (11, 520, 942), (13, 536, 942), (10, 550, 942), (.8, 551, 942), (.8, 527, 919), (8.5, 529, 919), (8.5, 545, 919), (.8, 546, 919), (6, 516, 942), (5, 521, 930))], HOOF, 3)
    F = Part('Leg_Fin_%s' % side, 'Fins', P(s * 34, 574, 838), 'Torso')
    leaf(F, F.origin, P(s * 44, 622, 904), 13 * K, .07, (1, 0, 0), 'fin', (.0, .30, .55), side=.1, edge=.25)
    leaf(F, F.origin, P(s * 40, 600, 896), 9 * K, .07, (1, 0, 0), 'fin', (.0, .30, .55), side=.1, edge=.25)

# ================================================================ fins of the back and the tail
FINS = []


def fin(name, par, root, tip, w, vals=(.12, .55, .95), side=.10, nrm=(1, 0, 0), th=.10, shape=LEAF):
    f = Part(name, 'Fins', root, par)
    leaf(f, root, tip, w * K, th, nrm, 'fin', vals, side=side, edge=.16, shape=shape)
    FINS.append(name)
    return f


for i, (x, tip, w) in enumerate(((.27, (742, 730), 15), (.32, (780, 766), 17), (.375, (792, 794), 16), (.44, (822, 816), 14), (.50, (846, 838), 12))):
    p, n, t = SK.at(x, 0)
    fin('Dorsal_Fin_%d' % (i + 1), AT_(x).name, p - n * .12, P(0, *tip), w, side=.14, shape=((0, .55), (.2, .95), (.42, 1), (.6, .74), (.8, .5), (.92, .22)))
R5 = P(0, 896, 858)
for i, (tip, w, sd, dx) in enumerate((((1007, 684), 34, .10, 0), ((1108, 738), 36, .10, 5), ((1062, 838), 24, .04, -5), ((1000, 902), 20, -.06, 4))):
    f = fin('Tail_Fin_%d' % (i + 1), 'Tail_5', R5 + V((dx * K * .6, 0, 0)), P(dx, *tip), w, (.0, .52, .98), sd, th=.13, shape=((0, .30), (.2, .62), (.42, .92), (.60, 1), (.70, .80), (.84, .60), (.94, .24)))
    d = P(dx, *tip) - R5
    m = R5 + d * .30
    side_ = d.cross(V((1, 0, 0))).normalized() * (1 if i < 2 else -1)
    leaf(f, m, R5 + d * .80 + side_ * -w * .95 * K, w * .42 * K, .08, (1, 0, 0), 'fin', (.1, .5, .9), edge=.2, side=.05)
fin('Tail_Fin_5', 'Tail_4', SK.at(.86, 0)[0], P(0, 888, 812), 11, side=.1)
fin('Tail_Fin_6', 'Tail_3', SK.at(.72, 180)[0], P(0, 880, 932), 15, side=-.12)
for s, side in ((-1, 'Right'), (1, 'Left')):                # side fins where the body becomes a tail
    p, n, t = SK.at(.60, s * 112)
    fin('Side_Fin_%s' % side, 'Tail_1' if .60 < .67 and .60 >= .55 else 'Tail_2', p - n * .1, p + n * .75 + t * 1.15 + V((0, 0, -.35)), 14, side=.05, nrm=(0, .3, 1))

# ================================================================ effects
HIDE = ['Eyelids']
for j in range(10):
    p = Part('Bubble_%02d' % (j + 1), 'VFX', V((0, 0, .2)), ROOT)
    ball(p, p.origin, (.10, .15, .075)[j % 3], lambda i, c, n: ('bubble', 3 if n.z > .55 and n.x < .3 else 1 if n.z < 0 else 2), 7, 5)
    HIDE.append(p.name)
for j in range(10):
    p = Part('Water_Drop_%02d' % (j + 1), 'VFX', V((0, 0, .2)), ROOT)
    drop(p, .08 + .02 * (j % 3), 'fin', 1, 2.2)
    HIDE.append(p.name)
for s, side in ((-1, 'Right'), (1, 'Left')):                # splash where each hoof hits
    p = Part('Hoof_Splash_%s' % side, 'VFX', V((0, 0, 0)), ROOT)
    torus(p, p.origin, (0, 1, 0), .62, .045, ('fin', Same(.85)), 14, 4, .03)
    for k in range(9):
        a = 2 * pi * k / 9
        o = V((cos(a), 0, sin(a)))
        feather(p, o * .12, o * (.95 if k % 2 else .66) + V((0, .18, 0)), .10, .05, (0, 1, 0), 'fin', 1.05, .5)
    HIDE.append(p.name)
result = build(HIDE)
