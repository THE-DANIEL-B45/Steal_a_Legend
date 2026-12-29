"""Builds the Mermaid: a Roblox figure in a scaled suit, with coral antlers, ear fins, pearls and a faceted tail. 1 unit = 1 stud, faces -Y.
P(dx, sx, gy): pixels of the reference: dx from the middle of the FRONT view, sx across the SIDE view (front to back), gy down."""
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = BL + r"\_Region4\Mermaid", 'Mermaid', 'ME_', 'Mermaid_Root'
PAL = {
    'white': ('b4bcc4', 'd6dde2', 'eaeff2', 'fcfeff'),
    'line':  ('8c98a2', 'a6b2ba', 'bcc6cc', 'd0d8dc'),
    'teal':  ('18425a', '235870', '306e86', '40859a'),
    'sea':   ('2f8872', '42a688', '5cc09c', '80d6b2'),
    'mint':  ('6cb478', '88cc88', 'a4de9a', 'c4f0b4'),
    'pale':  ('94c0c4', 'b0d6d8', 'c8e8e8', 'e0f6f4'),
    'skin':  ('7c4a2a', '9a6038', 'b07446', 'c48858'),
    'hair':  ('1a7464', '26927c', '34ae92', '50c8aa'),
    'dark':  ('0e1a1e', '16282c', '24403e', '2e5a50'),
    'iris':  ('1c7a34', '2fa84a', '5cd668', 'b4f8a0'),
}
MATERIAL = {'white': 'ME_White_Pearl', 'line': 'ME_White_Shade', 'teal': 'ME_Dark_Teal', 'sea': 'ME_Seafoam', 'mint': 'ME_Mint_Fins', 'pale': 'ME_Pale_Belly', 'skin': 'ME_Skin', 'hair': 'ME_Hair', 'dark': 'ME_Eyeliner', 'iris': 'ME_Green_Eyes'}
GLOW = {}
GRAD = {'wave': ('ME_Water', [(0, '1f7ab8'), (.5, '5ccaf0'), (1, 'f4ffff')], (-.4, 1.0))}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
exec(open(BL + r"\_Kit\shapes_kit.py", encoding="utf-8").read())
K = .0113


def P(dx, sx, gy):
    return V((dx * K, (sx - 838) * K, (686 - gy) * K))


def px(*rows):
    return [(x, h * K, w * K) for x, h, w in rows]


W, LINE, TEAL, SEA, MINT, PALE = tone('white', 0, 3, 1.9, .9, .2), tone('line', 0, 3, 1.4, .8, .2), tone('teal', 0, 3, 1.4, .9, .35), tone('sea', 0, 3, 1.4, .9, .35), tone('mint', 0, 3, 1.5, .9, .3), tone('pale', 0, 3, 1.7, .8, .3)
SKIN, HAIR = tone('skin', 0, 3, 2.0, .55, .1), tone('hair', 0, 3, 1.5, 1.2, .3)
SIDES = ((-1, 'R'), (1, 'L'))
F = V((0, -1, 0))
EMPTIES.append(('Anim_Corpo', P(0, 838, 400), ROOT))


def on(part, c, d, rx, ry, col, up=(0, 0, 1), n=6, lift=.03):
    """scale on the surface of the part, seen from outside along d"""
    dot(part, part, V(c) - V(d).normalized() * 1.2, d, rx * K, ry * K, col, up, n, lift, .05)


# ================================================================ torso
TO = Part('Torso', 'Body', P(0, 838, 395), 'Anim_Corpo')


def suit(i, c, n):
    x, g = abs(c.x) / K, 686 - c.z / K
    if c.y < P(0, 838, 0).y:
        return (W if x < (52 if g < 312 else 40) else TEAL)(i, c, n)
    return (W if g < 352 or x < 26 else TEAL)(i, c, n)


TS = seg(TO, P(0, 836, 400), P(0, 836, 284), px((0, 42, 58), (.14, 39, 50), (.28, 37, 47), (.45, 41, 54), (.62, 46, 61), (.76, 46, 64), (.90, 39, 60), (1, 28, 36)), suit, (0, 0, 0), (0, -1, 0), 16, .72)
seg(TO, P(0, 838, 290), P(0, 838, 268), px((0, 26, 30), (.5, 22, 25), (1, 21, 24)), TEAL, n=10)          # neck of the suit
for s in (-1, 1):                                           # collar in V
    hull(TO, [P(s * a, b, c) for a, b, c in ((2, 789, 316), (2, 786, 322), (30, 800, 290), (36, 802, 298), (26, 812, 282), (20, 806, 290), (2, 796, 312), (34, 812, 288))], W, 3)
    hull(TO, [P(s * a, b, c) for a, b, c in ((36, 800, 290), (60, 812, 292), (62, 812, 304), (34, 794, 306), (36, 810, 286), (60, 826, 286))], W, 3)
    panel(TO, [P(s * a, b, c) for a, b, c in ((2, 784.5, 326), (36, 789, 309), (58, 802, 308), (58, 802, 311), (36, 788, 312.5), (2, 784, 330))], 3 * K, F, LINE)
    for x, g, rx, ry, c in ((50, 322, 9, 8, 'm'), (36, 327, 9, 8, 'm'), (57, 336, 8, 8, 's'), (45, 338, 10, 9, 'm'), (32, 341, 9, 8, 'm'), (52, 352, 9, 9, 'm'), (40, 354, 9, 9, 'm'), (46, 367, 8, 8, 'm'), (50, 380, 7, 8, 's'), (54, 366, 6, 7, 's')):
        on(TO, P(s * x, 800, g), (-s * .25, 1, 0), rx, ry, MINT if c == 'm' else SEA, n=6)
    for x, g in ((52, 344), (46, 358), (54, 358), (50, 372)):
        on(TO, P(s * x, 860, g), (-s * .35, -1, 0), 8, 9, SEA if x > 50 else MINT)
    tube(TO, Curve([P(s * 14, 877, 300), P(s * 34, 879, 322), P(s * 38, 874, 352)], (0, 1, 0), 5), [(0, 1.2 * K, 1.2 * K), (.5, 1.8 * K, 1.4 * K), (1, 1 * K, 1 * K)], LINE, 4)
flatdisc(TO, P(0, 789, 303), (0, -1, .15), [(0, 13 * K), (-8 * K, 0), (0, -13 * K), (8 * K, 0)], .03, .06, W, dome=.02)
flatdisc(TO, P(0, 786, 303), (0, -1, .15), [(0, 8 * K), (-5 * K, 0), (0, -8 * K), (5 * K, 0)], .02, .04, MINT, dome=.015)

BE = Part('Belt', 'Body', P(0, 838, 400), 'Torso')
band(BE, P(0, 837, 402), (0, 0, 1), (43 * K, 60 * K), 17 * K, 7 * K, W, 16)
for k in range(12):
    if k in (0, 1, 11):
        continue
    a = 2 * pi * k / 12
    r = (10.5, 9)[k % 2] * K
    ball(BE, P(66 * sin(a), 837 - 50 * cos(a), 401 + 4 * cos(a)), (r, r, r * .95), W, 8, 5)
for s in (-1, 1):
    ball(BE, P(s * 27, 789, 405), (11 * K, 9 * K, 10 * K), W, 8, 5)
    tube(BE, Curve([P(s * 66, 818, 402), P(s * 64, 800, 384), P(s * 50, 794, 380), P(s * 38, 792, 392)], (0, -1, 0), 5), px((0, 2, 2), (.5, 2.4, 2.4), (1, 1.4, 1.4)), W, 5)
for k in range(7):                                          # scallop shell
    a = rad(-62 + 124 * k / 6)
    c = P(0, 784, 398)
    feather(BE, c + V((0, 0, .02)), c + V((sin(a) * 19 * K, -.03 + .02 * abs(k - 3), -cos(a) * 25 * K)), 5.2 * K, 5 * K, F, W if k % 2 else tone('white', 0, 3, 1.4, .8), shape=((0, .35), (.4, .8), (.75, 1), (.93, .7)))
ball(BE, P(0, 783, 397), (6 * K, 6 * K, 5 * K), W, 7, 4)

# ================================================================ arms
for s, side in SIDES:
    U = Part('Upper_Arm_' + side, 'Arms', P(s * 72, 842, 306), 'Torso')
    seg(U, P(s * 72, 842, 300), P(s * 98, 848, 366), px((0, 25, 19), (.3, 27, 21), (.7, 25, 20), (1, 22, 18)), TEAL, up=(0, -1, 0), n=10, p=.75)
    ball(U, P(s * 80, 843, 311), (24 * K, 32 * K, 27 * K), W, 10, 6)
    for j, (g, m) in enumerate(((296, 4), (309, 5), (321, 6))):       # scales of the shoulder
        for k in range(m):
            a = rad(-70 + 140 * (k + .5 * (j % 2) * 0 + .5) / m)
            d = V((s * cos(a), sin(a), .55 - .32 * j)).normalized()
            c, nn = ray(U, P(s * 80, 843, 311) + d * 1.2, -d)
            if c:
                dn = (V((0, 0, -1)) + nn * nn.z).normalized()
                feather(U, c - dn * .09, c + dn * .13 + nn * .05, 10.5 * K, .035, nn, W if (k + j) % 3 else tone('white', 0, 2, 1.3, .8), shape=((0, .7), (.4, 1), (.75, .8), (.93, .4)))
    for y, g in ((828, 348), (846, 352), (836, 360)):
        on(U, P(s * 100, y, g), (-s, .1, 0), 7, 7, SEA)
    A = Part('Forearm_' + side, 'Arms', P(s * 97, 848, 362), U.name)
    seg(A, P(s * 96, 848, 356), P(s * 113, 840, 424), px((0, 20, 17), (.5, 20, 17), (1, 17, 14)), TEAL, n=10, p=.75)
    seg(A, P(s * 97, 848, 353), P(s * 112, 841, 416), px((0, 25, 23), (.06, 28, 26), (.16, 28, 26), (.20, 25, 23), (.78, 23, 21), (.82, 26, 24), (.95, 26, 24), (1, 23, 21)), W, n=10, p=.7)
    web(A, [P(s * 113, 846, 368), P(s * 115, 848, 380), P(s * 117, 848, 392), P(s * 119, 846, 402)], [P(s * 126, 862, 344), P(s * 135, 868, 362), P(s * 135, 868, 380), P(s * 131, 862, 396)], [MINT, SEA, MINT], TEAL, .04, .22, .022)
    H = Part('Hand_' + side, 'Arms', P(s * 113, 840, 420), A.name)
    block_hand(H, P(s * 113, 839, 415), (s * .10, -.10, -1), (-s * .75, -.66, 0), 19 * K, SKIN, 1.0)

# ================================================================ head
HD = Part('Head', 'Head', P(0, 838, 276), 'Torso')
HS = seg(HD, P(0, 838, 279), P(0, 838, 160), px((0, 33, 36), (.06, 42, 46), (.18, 48, 52), (.5, 49, 54), (.8, 47, 52), (1, 30, 36)), SKIN, n=20, p=.62)
hull(HD, mirror(P(5, 790, 243), P(0, 788, 230), P(0, 783.5, 242), P(3.5, 786, 244), P(0, 790, 246)), SKIN, 2)
tube(HD, Curve([P(x, y, g) for x, y, g in ((-14, 789.6, 252), (-7, 788.4, 255.5), (2, 788, 256), (10, 788.8, 254), (15, 789.8, 250.5))], F, 6), px((0, .7, .7), (.5, 1.2, 1.3), (1, .7, .7)), ('dark', 1), 5)
EY, LD, BW = (Part(n, 'Eyes', HD.origin, 'Head') for n in ('Eyes', 'Eyelids', 'Eyebrows'))
for s, _ in SIDES:
    d = V((s * .10, -1, 0)).normalized()
    c, _n = ray(HD, P(s * 27, 700, 230), (0, 1, 0))
    q = K
    eye(EY, LD, c, d, (13.5 * q, 9.4 * q), s, .16, [(1.0, ('dark', 0), s * 1.4 * q, 2.6 * q, (15.5 * q, 10.5 * q)), (1, ('white', 2), 0, 0), (1, ('dark', 1), 0, .6 * q, (8.6 * q, 9.4 * q)), (1, ('iris', 1), 0, .2 * q, (7.2 * q, 8.0 * q)), (1, ('iris', 2), 0, -2.6 * q, (5 * q, 4.4 * q)), (1, ('dark', 0), 0, .6 * q, (3 * q, 3.9 * q)), (1, ('white', 3), 2.6 * q, 3.4 * q, (2.2 * q, 2.4 * q))], SKIN, back=.12, lift=.006, step=.007)
    for k, (u, v) in enumerate(((14, 3), (16, 7))):         # outer lashes
        horn(EY, c + V((s * u * q, -.035, v * q)), c + V((s * (u + 7) * q, -.03, (v + 5) * q)), 2.0 * q, ('dark', 0), .8)
    tube(BW, Curve([P(s * a, b, g) for a, b, g in ((13, 787.5, 214.5), (24, 787, 209), (36, 788, 209.5), (45, 792, 214))], F, 5), px((0, 1.2, 2.4), (.4, 1.6, 3.0), (.8, 1.4, 2.0), (1, .5, .5)), ('hair', 0), 5)

# ================================================================ hair
HC = Part('Hair_Cap', 'Hair', HD.origin, 'Head')
hull(HC, mirror(P(0, 790, 186), P(30, 789, 188), P(54, 796, 200), P(66, 822, 226), P(64, 850, 276), P(58, 890, 284), P(0, 896, 286), P(72, 850, 214), P(74, 868, 240), P(66, 896, 236), P(40, 906, 210), P(0, 910, 206), P(52, 838, 172), P(52, 872, 174), P(36, 812, 156), P(30, 860, 145), P(0, 850, 142), P(0, 806, 152), P(0, 888, 160), P(36, 892, 172)), HAIR, 4)
for s in (-1, 1):                                           # fringe, parted a little to the right
    for pts, w, t in (([(8, 800, 150), (s * 26 + 6, 780, 172), (s * 34 + 4, 777, 196), (s * 22 + 4, 779, 214)], 12, 6), ([(6, 802, 149), (s * 36, 780, 168), (s * 52, 781, 198), (s * 47, 783, 228)], 13, 7),
                      ([(4, 810, 147), (s * 46, 792, 162), (s * 65, 793, 200), (s * 60, 789, 250)], 14, 8), ([(6, 798, 152), (s * 12 + 6, 777, 174), (s * 12 + 4, 775, 192), (s * 2 + 3, 778, 206)], 9, 5)):
        lock(HC, [P(*p) for p in pts], w * K, t * K, HAIR, up=F, n=7)
for k in range(7):                                          # crown: broad locks from the parting
    a = rad(-75 + 150 * k / 6)
    lock(HC, [P(2, 832, 141), P(40 * sin(a), 850 + 26 * cos(a), 147), P(69 * sin(a), 852 + 52 * cos(a), 182), P(80 * sin(a), 852 + 60 * cos(a), 228)], 20 * K, 7 * K, HAIR, up=(0, 0, 1), n=7)
for s_ in (-1, 1, 0):
    lock(HC, [P(s_ * 62, 832, 168), P(s_ * 77, 826, 200), P(s_ * 74, 828, 236), P(s_ * 66, 830, 266)], 18 * K, 8 * K, HAIR, up=(s_, 0, 0), n=7) if s_ else lock(HC, [P(6, 826, 146), P(0, 820, 136), P(-12, 816, 135), P(-20, 814, 143)], 4 * K, 3 * K, HAIR, up=F, n=5)
LOCKS = [('Lock_Front_%s', [(s, (54, 806, 214), (66, 794, 250), (54, 789, 280), (44, 786, 311)) for s in (-1, 1)], 12, 8),
         ('Lock_Side_%s', [(s, (62, 822, 214), (78, 816, 252), (68, 812, 276), (84, 808, 298)) for s in (-1, 1)], 15, 10),
         ('Lock_Outer_%s', [(s, (62, 862, 210), (84, 866, 246), (78, 872, 268), (96, 876, 280)) for s in (-1, 1)], 16, 11),
         ('Lock_Rear_%s', [(s, (50, 884, 208), (68, 902, 246), (60, 900, 276), (74, 916, 298)) for s in (-1, 1)], 17, 11),
         ('Lock_Back_%s', [(s, (26, 896, 208), (36, 910, 250), (28, 902, 284), (38, 918, 308)) for s in (-1, 1)], 17, 11)]
for nm, sides, w, t in LOCKS:
    for s, *pts in sides:
        q = Part(nm % ('L' if s > 0 else 'R'), 'Hair', P(s * pts[0][0], pts[0][1], pts[0][2]), 'Hair_Cap')
        out = V((s * .9, -.5, 0)) if 'Front' in nm or 'Side' in nm else V((s * .5, .9, 0))
        lock(q, [P(s * a, b, g) for a, b, g in pts], w * K, t * K, HAIR, up=out, n=7)
q = Part('Lock_Back_M', 'Hair', P(0, 898, 208), 'Hair_Cap')
lock(q, [P(0, 898, 206), P(-2, 914, 252), P(4, 906, 288), P(-4, 920, 312)], 17 * K, 11 * K, HAIR, up=(0, 1, 0), n=7)

# ================================================================ coral antlers and ear fins
for s, side in SIDES:
    A = Part('Antler_' + side, 'Antlers', P(s * 42, 826, 172), 'Head')
    for pts, r in (([(38, 822, 190), (46, 832, 168), (50, 846, 150), (60, 858, 126)], 6.4), ([(49, 842, 154), (44, 846, 138), (38, 850, 128)], 4.6), ([(46, 830, 170), (58, 838, 164), (70, 848, 158), (74, 856, 144)], 4.8), ([(64, 843, 161), (74, 848, 164), (80, 852, 160)], 3.8), ([(54, 851, 140), (64, 848, 136), (68, 850, 126)], 3.6)):
        r *= 1.12
        tube(A, Curve([P(s * (44 + (a - 44) * 1.12), b, 172 + (g - 180) * 1.12) for a, b, g in pts], F, 5), px((0, r, r), (.4, r * .82, r * .82), (.85, r * .66, r * .66), (1, r * .35, r * .35)), W, 6)
    E = Part('Ear_Fin_' + side, 'Fins', P(s * 58, 842, 230), 'Head')
    web(E, [P(s * 60, 838, 222), P(s * 62, 840, 228), P(s * 62, 840, 234), P(s * 60, 840, 240)], [P(s * 92, 874, 191), P(s * 92, 874, 218), P(s * 86, 868, 242), P(s * 74, 854, 256)], [SEA, MINT, MINT], TEAL, .04, .26, .035)

# ================================================================ tail
TC = Curve([P(0, 837, 402), P(0, 838, 440), P(0, 835, 480), P(0, 834, 520), P(0, 844, 565), P(0, 864, 600), P(0, 888, 630)], F)
TR = px((0, 44, 62), (.10, 46, 72), (.24, 45, 77), (.40, 39, 70), (.56, 32, 54), (.72, 25, 38), (.86, 16, 24), (1, 6, 9))
CUT = (0, .20, .38, .55, .72, .86, 1)


def scales(i, c, n):
    return (PALE if i % 14 in (0, 1, 12, 13) else TEAL)(i, c, n)


NAMES = ['Tail_%d' % k for k in range(1, 7)]
PT, SK = chain(NAMES, 'Tail', TC, TR, CUT, lambda i, c, n: (PALE if c.y < SKY(c) else TEAL)(i, c, n), 'Anim_Corpo', 16, .9, 3, .03) if False else chain(NAMES, 'Tail', TC, TR, CUT, scales, 'Anim_Corpo', 14, .9, 3, .03)
at = lambda x: PT[max(i for i in range(6) if CUT[i] <= x)]
Z = random.Random(4)
for s in (-1, 1):
    for k in range(17):                                     # seafoam scales along both sides of the belly
        x = .03 + .90 * k / 17
        for a, w, c in ((49 - 3 * (k % 2), 9.5, SEA), (63 + 4 * (k % 2), 7, SEA)):
            if a > 55 and k % 3 == 2:
                continue
            p, n, t = SK.at(x, s * a)
            j = (1.15 - .75 * x) * w * K
            disc(at(x), p + n * .022, n, j, j * 1.25, c, .06, t, 6)
    for x, a in ((.16, 88), (.24, 104), (.30, 82), (.36, 112), (.47, 96), (.56, 84), (.64, 108), (.12, 118), (.44, 140), (.60, 150), (.30, 145)):
        p, n, t = SK.at(x, s * a)
        j = Z.uniform(4.5, 7) * K * (1.1 - .5 * x)
        disc(at(x), p + n * .02, n, j, j * 1.2, SEA, .055, t, 5)
for nm, x, strands in (('Pearls_1', .02, ((32, 60, 420, 462), (30, 58, 420, 484))), ('Pearls_2', .45, ((30, 62, 520, 546), (34, 58, 552, 572)))):
    q = Part(nm, 'Pearls', SK.c.at(x)[0], at(x).name)
    for s in (-1, 1):
        for a0, a1, g0, g1 in strands:
            pts = []
            for k in range(7):                              # hangs from the front of the hip to the back
                u = k / 6
                g = g0 + (g1 - g0) * (1 - (2 * u - 1) ** 2)
                xx = float(np.interp(g, [402 + 4 * i for i in range(58)], [0] * 58)) if False else min(max((g - 402) / 236, 0), 1)
                for _ in range(8):
                    xx += ((686 - SK.c.at(xx)[0].z / K) * -1 + g) / 236 * .8
                    xx = min(max(xx, 0), 1)
                p, n, t = SK.at(xx, s * (38 + 100 * u))
                pts.append(p + n * .05)
            pearls(q, pts, 4.2 * K, W, 1.95, 6, 3)
DF = Part('Dorsal_Fin', 'Fins', P(0, 878, 440), 'Tail_2')
web(DF, [P(0, 874, 420), P(0, 876, 448), P(0, 874, 474), P(0, 866, 498), P(0, 860, 520)], [P(0, 902, 420), P(0, 918, 448), P(0, 914, 478), P(0, 900, 504), P(0, 878, 528)], [SEA, SEA, MINT], TEAL, .05, .24, .035)
for s, side in SIDES:
    q = Part('Hip_Fin_' + side, 'Fins', P(s * 70, 850, 440), 'Tail_1')
    web(q, [P(s * 68, 850, 416), P(s * 74, 852, 436), P(s * 76, 852, 458), P(s * 70, 850, 482)], [P(s * 92, 880, 424), P(s * 104, 890, 452), P(s * 98, 886, 484), P(s * 78, 868, 506)], [SEA, MINT, MINT], TEAL, .05, .24, .035)
    q = Part('Fluke_' + side, 'Fins', P(s * 10, 868, 600), 'Tail_6')
    Q = lambda x, g: P(s * x, 860 + (g - 575) * .78, g)
    ro, ti = [Q(2, 598), Q(18, 588), Q(38, 583), Q(60, 594), Q(78, 616), Q(90, 642)], [Q(1, 630), Q(22, 642), Q(44, 650), Q(64, 656), Q(82, 664), Q(97, 676)]
    web(q, ro, ti, [TEAL, SEA, MINT], SEA, .06, .16, .026, V((0, -.62, -.78)), (0, .34, .66, 1))
    tube(q, Curve([Q(4, 594), Q(20, 580), Q(42, 575), Q(66, 590), Q(84, 618), Q(97, 677)], (0, .6, .8), 5), px((0, 8, 9), (.25, 8, 9), (.6, 6, 7), (.9, 3.4, 4), (1, .6, .8)), TEAL, 6)

# ================================================================ water of the attack
HIDE = ['Eyelids']
for j in range(12):
    p = Part('Water_Drop_%02d' % (j + 1), 'VFX', V((0, 0, .2)), ROOT)
    drop(p, .06 + .02 * (j % 3), 'wave', 1, 2.4)
    HIDE.append(p.name)
for j in range(8):
    p = Part('Bubble_%02d' % (j + 1), 'VFX', V((0, 0, .2)), ROOT)
    ball(p, p.origin, (.08, .11, .06)[j % 3], ('wave', Same(.8)), 7, 5)
    HIDE.append(p.name)
p = Part('Tail_Slash', 'VFX', V((0, 0, 0)), ROOT)           # crescent of water around the spin
tube(p, Curve([V((2.3 * sin(a), -2.3 * cos(a), .12 * a)) for a in [-1.9 + 2.6 * k / 7 for k in range(8)]], (0, 0, 1), 5), [(0, .01, .01), (.4, .10, .06), (.8, .24, .10), (.95, .16, .08), (1, .01, .01)], rows_grad('wave', (0, .3, .7, 1, 1), 5), 5)
HIDE.append(p.name)
result = build(HIDE)