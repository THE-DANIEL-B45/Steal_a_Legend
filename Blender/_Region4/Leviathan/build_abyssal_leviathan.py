"""Builds the Abyssal Leviathan: a whale with the wings of a manta ray and long tendrils at the mouth. 1 unit = 1 stud, faces -Y.
P(dx, sx, gy): pixels of the reference: dx from the middle of the FRONT view, sx across the SIDE view (front to back), gy down. It floats."""
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = BL + r"\_Region4\Leviathan", 'Abyssal_Leviathan', 'AL_', 'Abyssal_Leviathan_Root'
PAL = {
    'blue':   ('123950', '1a536e', '25708e', '3a90ac'),
    'deep':   ('0c2436', '13384e', '1b4d68', '296884'),
    'ivory':  ('a59a86', 'cbc1ac', 'e5dcc6', 'f8f1e0'),
    'gold':   ('e08a10', 'ffb21e', 'ffd248', 'fff09c'),
    'mouth':  ('3a0c14', '5c1620', '862a30', 'aa4644'),
    'tooth':  ('d8ceb4', 'efe8d2', 'fbf7e8', 'ffffff'),
    'bubble': ('4a9ce0', '7cc6f4', 'b0e4ff', 'eefbff'),
}
MATERIAL = {'blue': 'AL_Ocean_Blue', 'deep': 'AL_Midnight_Blue', 'ivory': 'AL_Ivory_Underside', 'gold': 'AL_Golden_Spots', 'mouth': 'AL_Mouth', 'tooth': 'AL_Teeth', 'bubble': 'AL_Bubbles'}
GLOW = {'gold': .75, 'bubble': .35}
GRAD = {'tendril': ('AL_Tendrils', [(0, '153c54'), (.72, '1f5e7c'), (.80, 'b07a2c'), (.90, 'ffb820'), (1, 'ffe680')], (.74, 1.0)),
        'eye':     ('AL_Yellow_Eyes', [(0, 'e07c08'), (.5, 'ffb81c'), (1, 'fff2a0')], (-.5, .8)),
        'wave':    ('AL_Impact', [(0, '1f7ab8'), (.5, '5ccaf0'), (1, 'f4ffff')], (-.4, 1.0))}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
exec(open(BL + r"\_Kit\shapes_kit.py", encoding="utf-8").read())
K = .0265


def P(dx, sx, gy):
    return V((dx * K, (sx - 800) * K, (528 - gy) * K))


def px(*rows):
    return [(x, h * K, w * K) for x, h, w in rows]


BLUE, DEEP, IVO, TOOTH = tone('blue', 0, 3, 1.5, 1.1, .45), tone('deep', 0, 3, 1.5, 1.1, .4), tone('ivory', 0, 3, 1.9, .9, .3), tone('tooth', 1, 3, 2.1)
GOLD = ('gold', 2)
SIDES = ((-1, 'R'), (1, 'L'))
EMPTIES.append(('Anim_Corpo', P(0, 790, 398), ROOT))

# ================================================================ body and tail
TC = Curve([P(0, 738, 400), P(0, 790, 398), P(0, 850, 400), P(0, 902, 410), P(0, 940, 432), P(0, 970, 460), P(0, 992, 484)])
TR = px((0, 36, 39), (.12, 40, 44), (.24, 40, 44), (.42, 32, 35), (.60, 21, 22), (.76, 13, 13), (.90, 8, 9), (1, 4, 7))
CUT = (0, .20, .36, .52, .66, .78, .90, 1)
NAMES = ['Body_Front', 'Body_Mid', 'Body_Rear', 'Tail_Base', 'Tail_01', 'Tail_02', 'Tail_03']


def skin(i, c, n):                                          # 12 sides from the top: the lower ones are ivory
    return (IVO if 4 <= i % 12 <= 7 else DEEP if i % 12 in (0, 11) else BLUE)(i, c, n)


PT, SK = chain(NAMES, 'Body', TC, TR, CUT, skin, 'Anim_Corpo', 12, 1., 3, .02)
AT_ = lambda x: PT[max(i for i in range(7) if CUT[i] <= x)]
Z = random.Random(5)
for i in range(30):                                         # golden spots on the back
    x, a = .06 + .84 * i / 30, Z.uniform(12, 78) * (1 if i % 2 else -1)
    p, n, t = SK.at(x, a)
    r = Z.uniform(1.3, 2.4) * K * (1.1 - .5 * x)
    disc(AT_(x), p + n * .02, n, r, r * Z.uniform(1.1, 1.9), GOLD, .07, t, 5)
for s in (-1, 1):                                           # big plates on the shoulders
    plates(PT[0], SK, [(.05, s * 30), (.13, s * 62), (.10, s * 8)], .95, .42, .07, DEEP, .10, .02)
DF = Part('Dorsal_Fin', 'Fins', SK.at(.60, 0)[0], AT_(.60).name)
p, n, t = SK.at(.58, 0)
feather(DF, p - n * .15, P(0, 921, 372), 15 * K, .16, (1, 0, 0), DEEP, side=.12, shape=((0, 1), (.35, .75), (.7, .42)))

# ================================================================ head
HD = Part('Head', 'Head', P(0, 748, 398), 'Body_Front')
hull(HD, mirror(P(0, 665, 404), P(10, 668, 404), P(0, 663, 412), P(12, 668, 413), P(25, 696, 415), P(38, 738, 416), P(42, 752, 410), P(41, 750, 386), P(33, 742, 366), P(16, 738, 356), P(0, 742, 353), P(0, 710, 364), P(15, 708, 367), P(28, 716, 380), P(17, 684, 392), P(0, 686, 384)), BLUE, 4)
hull(HD, mirror(P(0, 668, 401), P(7, 672, 401), P(9, 706, 363), P(13, 738, 353), P(0, 738, 349), P(0, 706, 359), P(0, 750, 356), P(14, 750, 362)), DEEP, 3)
hull(HD, mirror(P(0, 667, 412), P(9, 671, 413), P(21, 698, 416), P(33, 740, 417), P(0, 668, 417), P(18, 698, 421), P(28, 742, 424), P(0, 742, 426)), ('mouth', 1), 3)
for s, _ in SIDES:
    hull(HD, [P(s * a, b, c) for a, b, c in ((14, 690, 386), (30, 712, 376), (41, 738, 372), (45, 748, 384), (38, 726, 383), (26, 706, 388), (28, 720, 372), (38, 748, 376))], DEEP, 3)      # brow
    hull(HD, [P(s * a, b, c) for a, b, c in ((40, 736, 400), (45, 752, 398), (43, 754, 420), (36, 734, 418), (30, 714, 412), (38, 742, 408))], DEEP, 3)
    for k in range(9):
        t = k / 8
        a = P(s * (4 + 33 * t ** .8), 667 + 66 * t ** 1.25, 412.5 + 3 * t)
        claw(HD, a, a + V((0, .02, -(10 if k in (1, 3) else 7.5) * K * (1.1 - .4 * t))), 2.5 * K * (1.05 - .3 * t), TOOTH, 0, (0, 1, 0))
JW = Part('Jaw_Lower', 'Jaw', P(0, 744, 415), 'Head')
hull(JW, mirror(P(0, 676, 435), P(9, 678, 434), P(21, 700, 429), P(35, 740, 419), P(38, 756, 414), P(0, 680, 445), P(12, 688, 444), P(25, 712, 443), P(34, 754, 434), P(0, 712, 451), P(0, 758, 446), P(20, 752, 446)), IVO, 4)
hull(JW, mirror(P(0, 680, 433.5), P(8, 683, 433), P(18, 702, 428), P(30, 740, 417), P(0, 742, 415), P(0, 690, 440), P(16, 710, 438)), ('mouth', 1), 3)
seg(JW, P(0, 738, 420), P(0, 688, 431), px((0, 4, 14), (.5, 4, 12), (.85, 3, 8), (1, .6, 3)), ('mouth', 3), V((0, 0, .06)), (0, 0, 1), 7)
for s, _ in SIDES:
    for k in range(7):
        t = k / 6
        a = P(s * (3.5 + 29 * t ** .8), 680 + 50 * t ** 1.2, 434.5 - 13 * t)
        claw(JW, a, a + V((0, -.02, (9 if k in (1, 3) else 6.5) * K * (1.1 - .4 * t))), 2.4 * K * (1.05 - .3 * t), TOOTH, 0, (0, 1, 0))
EY, LD = Part('Eyes', 'Eyes', HD.origin, 'Head'), Part('Eyelids', 'Eyes', HD.origin, 'Head')
for s, _ in SIDES:
    d = V((s * .84, -.52, .12)).normalized()
    c, _n = ray(HD, P(s * 33, 725, 395) + d * 2, -d)
    q = K
    eye(EY, LD, c, d, (12 * q, 8.2 * q), s, .34, [(1.32, ('deep', 0), 0, 0), (1, ('eye', Same(.2)), 0, 0), (.76, ('eye', Same(.55)), 0, 0), (.48, ('eye', Same(1)), 0, 0)], DEEP, back=.3)

# ================================================================ tendrils: six on each side, three pieces each; all but the first leave from under the jaw
for s, side in SIDES:
    for i, (pts, r) in enumerate((
            (((20, 694, 392), (35, 726, 374), (36, 752, 362), (29, 776, 346)), 4.2),
            (((31, 728, 420), (42, 752, 432), (50, 790, 426), (60, 836, 424)), 4.2),
            (((29, 722, 428), (44, 754, 447), (53, 812, 457), (66, 884, 462)), 4.6),
            (((24, 716, 436), (36, 744, 460), (43, 792, 494), (52, 854, 503)), 4.6),
            (((18, 708, 442), (29, 734, 458), (35, 782, 480), (40, 860, 478)), 4.2),
            (((11, 700, 444), (19, 712, 458), (24, 724, 467), (27, 740, 472)), 3.6))):
        c = Curve([P(s * a, b, g) for a, b, g in pts], (0, 0, 1), 8)
        xs = (0, .16, .33, .50, .66, .80, .86, .93, 1)
        w = (1.15, 1.05, .95, .85, .75, .68, 1.25, 1.0, .08)
        par = 'Jaw_Lower' if i else 'Head'
        for j, (nm, a, b) in enumerate((('Base', 0, 2), ('Mid', 2, 4), ('Tip', 4, 8))):
            q = Part('Tendril_%s_%02d_%s' % (side, i + 1, nm), 'Mouth_Tendrils', c.at(xs[a])[0], par)
            rr = [(xs[k] - (.02 if k == a and j else 0), r * K * w[k], r * K * w[k]) for k in range(a, b + 1)]
            tube(q, c, rr, rows_grad('tendril', [xs[k] if k < 5 else .74 + (xs[k] - .80) * 1.3 for k in range(a, b + 1)], 5), 5)
            par = q.name

# ================================================================ the two wings of a manta ray
LX, LZ = (30, 58, 84, 108, 130, 150), (402, 372, 339, 307, 283, 267)
LE, TE = (756, 772, 800, 834, 874, 918), (868, 872, 872, 880, 896, 922)
US = [k / 5 for k in range(6)]
NC = 6


def wing(s, u, v):
    x, z, a, b = (float(np.interp(u, US, q)) for q in (LX, LZ, LE, TE))
    arch = sin(pi * v) * (1 - u)                            # thicker and arched near the body
    return P(s * x, a + (b - a) * v, z - 5 * arch + 9 * v * (1 - u) * (v > .5) * .6)


for s, side in SIDES:
    par = 'Body_Front'
    for j, (nm, us, th) in enumerate((('Base', (0, .12, .25, .38), .15), ('Mid', (.38, .49, .60, .70), .14), ('Tip', (.70, .80, .90, 1), .12))):
        q = Part('Fin_%s_%s' % (side, nm), 'Fins', wing(s, us[0], .42), par)
        G = [[wing(s, u - (.012 if j and k == 0 else 0), v / NC) for v in range(NC + 1)] for k, u in enumerate(us)]
        top = 0 if s > 0 else 1

        def paint(i, k, side_, top=top):
            if side_ == 2:
                return 'deep', 1
            if side_ == top:
                return ('deep' if k == 0 else 'blue'), R.choice((1, 2, 2, 2, 2) if k else (1, 2, 2))
            return ('deep', 1) if k == 0 else ('ivory', R.choice((2, 2, 3)))
        sheet(q, G, th, paint)
        seg(q, wing(s, us[0], 0), wing(s, us[-1], 0), [(0, .14 * (1 - .55 * us[0]), .13 * (1 - .55 * us[0])), (1, .14 * (1 - .8 * us[-1]), .13 * (1 - .8 * us[-1]))], DEEP, n=6)       # strong front edge
        for k in range((9, 8, 5)[j]):
            u, v = Z.uniform(us[0] + .02, us[-1] - .03), Z.uniform(.16, .80)
            r = Z.uniform(1.4, 2.6) * K * (1.1 - .5 * u)
            up = V((-s * .72, 0, .69))
            dot(q, q, wing(s, u, v) + up * .6, -up, r, r * 1.5, GOLD, (0, 1, 0), 5, .015, .05)
        par = q.name
    F = Part('Flipper_%s' % side, 'Fins', P(s * 36, 778, 428), 'Body_Front')                       # the small fins under the body
    feather(F, F.origin, P(s * 62, 836, 484), 17 * K, .14, (s * .8, -.3, .5), BLUE, side=s * .08, shape=((0, .55), (.3, 1), (.6, .85), (.85, .5)))
    F = Part('Rear_Fin_%s' % side, 'Fins', P(s * 20, 878, 412), 'Tail_Base')
    feather(F, F.origin, P(s * 40, 918, 440), 12 * K, .11, (s * .8, -.3, .5), BLUE, side=s * .08, shape=((0, .6), (.3, 1), (.6, .8), (.85, .45)))

# ================================================================ whale fluke
for s, side in SIDES:
    q = Part('Tail_Fluke_%s' % side, 'Tail', P(s * 3, 972, 463), 'Tail_03')
    lead, trail = ((0, 960, 451), (20, 974, 464), (44, 994, 484), (64, 1016, 506)), ((0, 996, 489), (18, 1003, 496), (40, 1010, 501), (64, 1018, 508))
    G = []
    for a, b in zip(lead, trail):
        G.append([P(s * (a[0] + (b[0] - a[0]) * v), a[1] + (b[1] - a[1]) * v, a[2] + (b[2] - a[2]) * v) for v in (0, .35, .7, 1)])
    top = 0 if s > 0 else 1
    sheet(q, G, .11, lambda i, k, side_, top=top: ('deep', 1) if side_ == 2 else ('deep' if k == 0 else 'blue', R.choice((1, 2, 2))) if side_ == top else ('ivory', R.choice((2, 2, 3))))
    up = V((0, .72, .69))
    for a, b, g in ((26, 988, 480), (44, 1002, 493)):
        dot(q, q, P(s * a, b, g) + up * .5, -up, 1.6 * K, 5 * K, GOLD, (s * .5, .7, -.7), 5, .015, .05)

# ================================================================ effects
HIDE = ['Eyelids']
for j in range(10):
    p = Part('Bubble_%02d' % (j + 1), 'VFX', V((0, 0, .2)), ROOT)
    ball(p, p.origin, (.12, .17, .085)[j % 3], lambda i, c, n: ('bubble', 3 if n.z > .55 and n.x < .3 else 1 if n.z < 0 else 2), 7, 5)
    HIDE.append(p.name)
for j in range(10):
    p = Part('Water_Drop_%02d' % (j + 1), 'VFX', V((0, 0, .2)), ROOT)
    drop(p, .08 + .02 * (j % 3), 'wave', 1, 2.4)
    HIDE.append(p.name)
p = Part('Bite_Impact', 'VFX', V((0, 0, 0)), ROOT)
torus(p, p.origin, (0, 1, 0), 1.0, .05, ('wave', Same(.6)), 18, 4, .03)
for k in range(12):
    a = 2 * pi * k / 12
    o = V((cos(a), 0, sin(a)))
    feather(p, o * .10, o * (.98 if k % 2 else .62) + V((0, .2, 0)), .11, .06, (0, 1, 0), 'wave', 1.05, .5)
HIDE.append(p.name)
result = build(HIDE)
