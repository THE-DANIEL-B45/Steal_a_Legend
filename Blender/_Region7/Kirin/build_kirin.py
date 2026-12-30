"""Builds the Kirin, a dragon-horse with a golden horn, a floating mane and flame ornaments.
1 unit = 1 stud, faces -Y, +X is its left. P(dx, sx, gy): pixels of the reference: dx from the middle of the FRONT view, sx across the SIDE view, gy down.
The reference has two coloured antlers behind the golden horn: they follow the picture."""
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = BL + r"\_Region7\Kirin", 'Kirin', 'Kirin_', 'Kirin_Root'
PAL = {
    'white': ('b4aab2', 'd4ccd0', 'ece8e6', 'fbfaf6'),
    'cream': ('b8923e', 'dcb95c', 'f0d88a', 'faecb4'),
    'teal':  ('1c7f8c', '2fa8ac', '5accc0', '96e6cc'),
    'plate': ('17707c', '25a0a6', '3cc4c2', '7ce0d6'),
    'hoof':  ('1c1a1c', '2a2628', '3c3638', '565052'),
    'gold':  ('8a5c18', 'bd8a2c', 'e2b648', 'fbe08a'),
    'red':   ('8c1a24', 'c02c30', 'e2483c', 'f47a58'),
    'orange': ('c8561a', 'ec7c22', 'f9a034', 'ffc860'),
    'yellow': ('e09a1c', 'f6bc28', 'ffda48', 'ffec8c'),
    'pink':  ('a83a48', 'cc5460', 'e47a80', 'f4a4a0'),
    'eye':   ('123c5c', '1c78b0', '40b4e4', 'f4fbff'),
    'ink':   ('140e14', '1e161c', '2c2228', '3c3036'),
}
MATERIAL = {'white': 'Kirin_Leg_White', 'cream': 'Kirin_Belly_Cream', 'teal': 'Kirin_Scale_Turquoise', 'plate': 'Kirin_Leg_Turquoise', 'hoof': 'Kirin_Hoof_Black', 'gold': 'Kirin_Horn_Gold', 'red': 'Kirin_Flame_Red', 'orange': 'Kirin_Flame_Orange', 'yellow': 'Kirin_Flame_Gold', 'pink': 'Kirin_Ear_Inside', 'eye': 'Kirin_Eye_Blue', 'ink': 'Kirin_Dark'}
GLOW = {}
GRAD = {'coat': ('Kirin_Scale_Emerald', [(0, '2a8ea0'), (.22, '3dbab4'), (.42, '66d2a4'), (.58, 'a2dc74'), (.74, 'dcebc0'), (.86, 'f0ede8'), (1, 'd6ced2')], (0, 0)),
        'mane': ('Kirin_Mane_Green', [(0, '1f8890'), (.3, '35b8ac'), (.6, '62d2a0'), (.85, 'a4e48c'), (1, 'c4f0a0')], (0, 0)),
        'sea':  ('Kirin_Mane_Turquoise', [(0, '6cd6a4'), (.35, '3cc4bc'), (.7, '2a9cc4'), (1, '1f6cac')], (0, 0)),
        'horn': ('Kirin_Antler', [(0, 'd8402c'), (.35, 'c85038'), (.55, '7e8a78'), (.72, '3cb8c0'), (1, '2a92d8')], (0, 0)),
        'fire': ('Kirin_Mane_Orange', [(0, 'ffdc40'), (.35, 'fcae2c'), (.65, 'f47824'), (1, 'dc3a30')], (.10, .10)),
        'blaze': ('Kirin_FlameFX', [(0, 'fff8c0'), (.25, 'ffd840'), (.6, 'ff8a20'), (1, 'e8321c')], (2.2, .7)),
        'aqua': ('Kirin_FlameFX_Turquoise', [(0, 'd8fff0'), (.5, '4ce0d0'), (1, '20a0c0')], (1.6, .6))}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
exec(open(BL + r"\_Kit\shapes_kit.py", encoding="utf-8").read())
K = .0125


def P(dx, sx, gy):
    return V((dx * K, (sx - 850) * K, (654 - gy) * K))


def px(*rows):
    return [(x, h * K, w * K) for x, h, w in rows]


WHITE, CREAM, TEAL, PLATE, HOOF = tone('white', 0, 3, 1.9, 1.0, .15), tone('cream', 0, 3, 1.8, 1.0, .2), tone('teal', 0, 3, 1.6, 1.1, .2), tone('plate', 0, 3, 1.8, 1.1, .2), tone('hoof', 0, 3, 1.4, 1.2, .2)
GOLD, RED, ORANGE, YELLOW = tone('gold', 0, 3, 1.9, 1.1, .25), tone('red', 0, 3, 1.6, 1.0, .2), tone('orange', 0, 3, 1.7, 1.0, .2), tone('yellow', 0, 3, 1.8, 1.0, .2)
SIDES = ((-1, 'R'), (1, 'L'))
UP, F = V((0, 0, 1)), V((0, -1, 0))
EMPTIES.append(('Anim_Corpo', P(0, 850, 440), ROOT))


def slab(part, pts, th, w, *a, **k):
    """lock with its thickness first: flat across X, wide in the side view"""
    lock(part, pts, w, th, *a, **k)


def coatv(curve, rows, n, val, p=1.):
    """scales in a smooth gradient: val(point, degrees from the up side of the curve) for every vertex of a tube"""
    out = {}
    for i, (x, h, w) in enumerate(rows):
        c, t, u, s = curve.at(x)
        for k in range(n):
            a = 2 * pi * k / n
            out[i * n + k] = max(.02, min(.97, val(c + u * cos(a) * h + s * sin(a) * w, abs((math.degrees(a) + 180) % 360 - 180)) + R.uniform(-.03, .03)))
    return 'coat', out


def fall(top, bottom):
    """value by height: 0 at the gy top, 1 at the gy bottom"""
    return lambda q, a: (top - (654 - q.z / K)) / (top - bottom)


throat = lambda q, a: float(np.interp(a, (0, 62, 88, 112, 180), (.93, .90, .62, .26, .08)))


def coat(top, bottom, front=None):
    """scales on top, green on the way and white below; heights in gy. front: neck, white towards the front"""
    a, b = (654 - top) * K, (654 - bottom) * K

    def f(i, c, n):
        x = (a - c.z) / (a - b) + R.uniform(-.05, .05) - .10 * n.z
        if front is not None:
            x = front * max(0, -n.y + .05) ** .8 + .16 + R.uniform(-.05, .05)
        return 'coat', Same(max(.02, min(.97, x)))
    return f


# ================================================================ body: pelvis, chest, neck in two pieces
TC = Curve([P(0, 718, 432), P(0, 760, 437), P(0, 820, 440), P(0, 880, 431), P(0, 930, 429), P(0, 966, 424)], UP, 10)
TR = px((0, 22, 20), (.10, 48, 40), (.25, 57, 48), (.48, 51, 45), (.68, 48, 47), (.85, 46, 52), (.95, 34, 38), (1, 15, 16))
SK = Skin(TC, TR)
PV = Part('Pelvis', 'Kirin_Body', P(0, 915, 425), 'Anim_Corpo')
tube(PV, TC, q := [(x, *SK.size(x)) for x in (.42, .51, .60, .69, .78, .86, .94, 1)], coatv(TC, q, 14, fall(378, 452)), 14)
CH = Part('Chest', 'Kirin_Body', P(0, 830, 430), 'Pelvis')
tube(CH, TC, q := [(x, *SK.size(x)) for x in (0, .06, .13, .22, .31, .40, .48)], coatv(TC, q, 14, fall(378, 444)), 14)
NC = Curve([P(0, 762, 478), P(0, 758, 435), P(0, 757, 395), P(0, 764, 350), P(0, 768, 312), P(0, 764, 276)], F, 10)
NR = px((0, 30, 30), (.12, 45, 40), (.28, 51, 46), (.45, 45, 42), (.65, 33, 34), (.82, 26, 29), (1, 21, 23))
NS = Skin(NC, NR)
N1 = Part('Neck_01', 'Kirin_Body', P(0, 772, 420), 'Chest')
tube(N1, NC, q := [(x, *NS.size(x)) for x in (0, .1, .2, .3, .4, .5, .60)], coatv(NC, q, 14, throat), 14)
N2 = Part('Neck_02', 'Kirin_Body', P(0, 768, 355), 'Neck_01')
tube(N2, NC, q := [(x, NS.size(x)[0] * .99, NS.size(x)[1] * .99) for x in (.54, .64, .74, .84, .93, 1)], coatv(NC, q, 14, throat), 14)
for i in range(9):                                           # pointed cream plates down the throat and the chest
    a = .97 - .102 * i
    shell(N2 if a > .62 else N1, NS, a, a - .125, -50, 50, .010, .055, CREAM, 6, .05, -.045)
for i in range(6):
    a = .16 + .095 * i
    shell(CH if a < .42 else PV, SK, a, a + .115, 128, 232, .008, .04, CREAM, 6, .04, .02)


def scale(part, targets, s, sx, gy, r, col, rim=None):
    """round scale on the side of the body, with a darker rim below"""
    for t in targets:
        p, n = ray(t, P(s * 200, sx, gy), (-s, 0, 0))
        if p:
            o = [(cos(a) * r * K, sin(a) * r * K * (1.05 if sin(a) < 0 else .55)) for a in [2 * pi * k / 10 for k in range(10)]]
            flatdisc(part, p, n, o, .006, .06, rim or TEAL)
            flatdisc(part, p + UP * .16 * r * K, n, [(x * .86, y * .84) for x, y in o], .016, .06, col)
            return


pale = lambda v: (lambda i, c, n: ('coat', Same(v)))
for s in (-1, 1):
    for row, (gy, xs, v, r) in enumerate(((397, (900, 916, 932), .50, 8.5), (408, (890, 908, 925, 941), .52, 8.5), (421, (900, 917, 934, 948), .40, 8.5), (440, (908, 927, 945), .60, 9), (453, (917, 936), .68, 9))):
        for x in xs:
            scale(PV, [PV], s, x, gy, r, pale(v))
    for x, gy in ((784, 332), (775, 342), (789, 346), (779, 357), (770, 368), (785, 370)):
        scale(N2 if gy < 352 else N1, [N2 if gy < 352 else N1], s, x, gy, 6.5, pale(.50))

# ================================================================ head
HD = Part('Head', 'Kirin_Head', P(0, 772, 284), 'Neck_02')


def face(i, c, n):
    y = c.y / K + 850
    if n.z > .45 and abs(c.x) < 17 * K and y < 752:
        return 'coat', Same((.60 if y < 708 else .30) + R.uniform(-.05, .05))
    return WHITE(i, c, n)


tube(HD, Curve([P(0, 786, 266), P(0, 758, 270), P(0, 733, 279), P(0, 708, 291), P(0, 684, 301)], UP, 8), px((0, 20, 18), (.22, 31, 27), (.42, 27, 25), (.60, 18, 18), (.78, 12.5, 14), (.92, 11.5, 14.5), (1, 7, 9)), face, 12)
for s in (-1, 1):
    rock(HD, P(s * 7.5, 688, 300), (7 * K, 8 * K, 7 * K), WHITE, 14, 2)
    dot(HD, HD, P(s * 9, 600, 299), (0, 1, 0), 3 * K, 2.2 * K, ('red', 0), lift=.012)
    for a, b, w in (((26, 748, 283), (34, 774, 284), 9), ((25, 744, 292), (31, 764, 301), 8), ((21, 735, 298), (25, 752, 309), 7)):
        feather(HD, P(s * a[0], *a[1:]), P(s * b[0], *b[1:]), w * K, 3.5 * K, (s, -.1, .1), WHITE)
JW = Part('Jaw', 'Kirin_Head', P(0, 744, 300), 'Head')
tube(JW, Curve([P(0, 746, 300), P(0, 722, 308), P(0, 698, 311)], UP, 5), px((0, 9, 15), (.5, 7.5, 13), (.9, 6, 10.5), (1, 3, 6)), WHITE, 10)
for a, b, w in (((0, 704, 312), (0, 697, 328), 6), ((-6, 712, 312), (-8, 709, 325), 5), ((6, 712, 312), (8, 709, 325), 5)):
    spike(JW, P(*a), P(*b), w * K, w * K, F, WHITE)
MT = Part('Mouth', 'Kirin_Head', JW.origin, 'Jaw')
tube(MT, Curve([P(0, 742, 296), P(0, 722, 302.5), P(0, 702, 305)], UP, 5), px((0, 4, 11), (.5, 3.5, 10), (1, 2, 6)), ('red', 0), 8)
for s in (-1, 1):
    spike(JW, P(s * 7, 702, 307), P(s * 7, 700, 300), 2 * K, 2 * K, F, ('white', 3))
EY, LD = Part('Eyes', 'Kirin_Head', HD.origin, 'Head'), Part('Eyelids', 'Kirin_Head', HD.origin, 'Head')
# the eye as drawn in the side view (sx, gy): the outer corner rises and the lids cut the iris
PAINT = (704, 290), (706, 282), (712, 275), (720, 270.5), (730, 267), (741, 262.5), (738.5, 271), (735, 278), (729, 283.5), (720, 285.5), (712, 287)
LASH = (705.5, 288.5), (708, 281), (713, 275), (720, 271.2), (729, 268.3), (738, 265), (731.5, 271.5), (728.8, 277), (725.2, 281), (721, 283.6), (714.5, 285.3)
BALL = (709.8, 284.4), (711.8, 279.8), (715.6, 275.8), (721, 273.2), (730, 270.8), (728.4, 276), (725, 280.2), (720.9, 283), (714.8, 284.7)
SHUT = (706, 288.2, .5), (711, 286, 1.0), (716, 284.2, 1.2), (721.5, 281.6, 1.2), (726.5, 277.6, 1.1), (731, 272, .8), (736, 266.6, .3)   # line of the closed eye: point, half height
EYE, GROW = (717, 274), .90


def flat(pts):
    return [((x - EYE[0]) * 1.2 * GROW * K, (EYE[1] - y) * GROW * K) for x, y in pts]


def clip(pts, zone):
    """the part of an outline inside a convex zone"""
    m = V((sum(p[0] for p in zone), sum(p[1] for p in zone))) / len(zone)
    for k, a in enumerate(zone):
        b = zone[(k + 1) % len(zone)]
        side_ = lambda p: (b[0] - a[0]) * (p[1] - a[1]) - (b[1] - a[1]) * (p[0] - a[0])
        o = 1 if side_(m) > 0 else -1
        out = []
        for i, p in enumerate(pts):
            q = pts[(i + 1) % len(pts)]
            e, g = side_(p) * o, side_(q) * o
            if e >= 0:
                out.append(p)
            if (e >= 0) != (g >= 0):
                x = e / (e - g)
                out.append((p[0] + (q[0] - p[0]) * x, p[1] + (q[1] - p[1]) * x))
        pts = out
    return pts


def round_(x, y, rx, ry, n=14):
    return clip([(a + cos(2 * pi * k / n) * rx * GROW * K, b + sin(2 * pi * k / n) * ry * GROW * K) for a, b in flat([(x, y)]) for k in range(n)], flat(BALL))


for s, side in SIDES:
    d = V((s * .87, -.47, .13)).normalized()
    c, _ = ray(HD, P(s * 22, EYE[0], EYE[1] - 1.5) + d * 2, -d)
    put = lambda part, pts, z, col, back=.02: flatdisc(part, c, d, [(x * s, y) for x, y in pts][::s], z, back, col)
    put(EY, flat(PAINT), .030, ('red', 1), .14)
    put(EY, flat(LASH), .038, ('ink', 0))
    put(EY, flat(BALL), .046, ('eye', 3))
    put(EY, round_(718.6, 278.3, 6.3, 6.3), .053, ('eye', 0))
    put(EY, round_(718.6, 278.5, 5.5, 5.5), .060, ('eye', 1))
    put(EY, round_(718.6, 281.4, 3.9, 2.6), .067, ('eye', 2))
    put(EY, round_(718.6, 278.0, 2.4, 3.0), .074, ('ink', 0))
    put(EY, round_(716.4, 276.6, 1.4, 1.4, 8), .081, ('eye', 3))
    put(LD, flat(LASH), .090, ('red', 2))
    for (x0, y0, a0), (x1, y1, a1) in zip(SHUT, SHUT[1:]):
        put(LD, flat([(x0, y0 + a0), (x1, y1 + a1), (x1, y1 - a1), (x0, y0 - a0)]), .098, ('ink', 0))
    E = Part('Ear_' + side, 'Kirin_Head', P(s * 26, 764, 262), 'Head')
    a, b = P(s * 24, 762, 268), P(s * 62, 800, 236)
    feather(E, a, b, 13 * K, 6 * K, (s * .5, -1, .1), WHITE, bend=-.08, shape=((0, .55), (.3, 1), (.6, .85), (.85, .4)))
    feather(E, a.lerp(b, .10) + V((s * .04, -.085, .01)), a.lerp(b, .84) + V((s * .02, -.05, 0)), 8.5 * K, 2.5 * K, (s * .5, -1, .1), tone('pink', 0, 3, 1.4, .8, .1), bend=-.08, shape=((0, .55), (.3, 1), (.6, .85), (.85, .4)))
# whiskers in two joints each
WL = (13, 698, 302), (28, 718, 304), (50, 746, 327), (68, 772, 346), (92, 802, 353), (111, 838, 342), (113, 866, 326)
for s, side in SIDES:
    c = Curve([P(s * a, b, g) for a, b, g in WL], UP, 6)
    chain(['Whisker_%s_01' % side, 'Whisker_%s_02' % side], 'Kirin_Head', c, px((0, 3.4, 3.4), (.4, 3.2, 3.2), (.8, 2.4, 2.4), (1, .3, .3)), (0, .5, 1), WHITE, 'Head', 6, steps=6)

# ================================================================ golden horn and crown
HR = Part('Horn', 'Kirin_Head', P(0, 712, 250), 'Head')
blade_ = lambda pts, rows, col=GOLD, part=HR, n=6: tube(part, Curve([P(*p) for p in pts], (0, .6, .8), 6), px(*rows), col, n)
blade_([(0, 722, 262), (0, 706, 240), (0, 690, 222), (0, 688, 204), (0, 672, 188), (0, 652, 172), (0, 637, 145)], ((0, 12, 12), (.18, 13, 11), (.36, 11, 9), (.50, 9, 8), (.60, 13, 8.5), (.76, 8.5, 7), (.9, 4, 4), (1, .3, .3)))
blade_([(0, 694, 236), (0, 680, 236), (0, 668, 219)], ((0, 8, 6), (.5, 7, 5), (1, .3, .3)))
blade_([(0, 696, 232), (0, 710, 222), (0, 706, 212), (0, 697, 198)], ((0, 8, 6), (.4, 7, 5.5), (.7, 5, 4), (1, .3, .3)))
blade_([(0, 684, 206), (0, 690, 194), (0, 672, 178)], ((0, 5, 5), (.4, 7, 5), (1, .3, .3)))
feather(HR, P(0, 716, 236), P(0, 700, 276), 13 * K, 6 * K, (0, -1, .7), GOLD, shape=((0, .5), (.3, 1), (.6, .8), (.85, .4)))
crystal(HR, P(0, 703, 238), P(0, 699, 262), 4.5 * K, 'fire', F)
for s in (-1, 1):
    feather(HR, P(s * 9, 704, 271), P(s * 35, 744, 256), 6.5 * K, 5 * K, (s * .6, -.6, .5), GOLD, bend=.12, shape=((0, .7), (.3, 1), (.6, .85), (.85, .4)))
    feather(HR, P(s * 14, 720, 254), P(s * 33, 745, 214), 10 * K, 5 * K, (s * .8, -.6, .1), GOLD, side=s * .08, shape=((0, .6), (.3, 1), (.6, .85), (.85, .4)))
    q = V((s * .7, -.7, .2)).normalized()
    torus(HR, P(s * 25, 718, 242), q, 6 * K, 2.4 * K, GOLD, 10, 5)
    ball(HR, P(s * 25, 718, 242), (3 * K,) * 3, GOLD, 6, 5)
    torus(HR, P(s * 13, 706, 255), q, 4.5 * K, 2 * K, GOLD, 9, 5)
AN = Part('Antlers', 'Kirin_Head', P(0, 756, 250), 'Head')
for s in (-1, 1):
    a = Curve([P(s * 20, 742, 256), P(s * 27, 768, 234), P(s * 34, 789, 216), P(s * 38, 796, 194), P(s * 46, 813, 178), P(s * 50, 825, 147)], (0, -.7, .7), 8)
    rr = px((0, 9, 8), (.22, 10, 8.5), (.42, 9, 7.5), (.60, 7, 6.5), (.76, 7, 6), (.90, 4, 3.6), (1, .3, .3))
    tube(AN, a, rr, rows_grad('horn', [.04, .15, .36, .58, .74, .9, 1], 7), 7)
    b = Curve([P(s * 33, 786, 219), P(s * 46, 806, 224), P(s * 58, 822, 212), P(s * 63, 836, 192)], (0, -.7, .7), 6)
    tube(AN, b, px((0, 6, 6), (.35, 7.5, 6.5), (.7, 5, 4.5), (1, .3, .3)), rows_grad('horn', [.3, .12, .07, .04], 6), 6)
    spike(AN, P(s * 30, 774, 232), P(s * 42, 792, 232), 5 * K, 5 * K, UP, 'horn', .1)

# ================================================================ floating mane
MSH = ((0, .5), (.16, .88), (.36, 1), (.55, .88), (.72, .62), (.88, .30), (1, .03))


def hair(part, pts, w, g='mane', v=(0, 1), up=(0, .3, 1), th=.5):
    a, b = (w, w * th) if abs(up[0]) > .5 else (w * th, w)
    lock(part, [P(*p) for p in pts], a * K, b * K, g, max(.04, v[0]), max(.04, v[1]), up, 6, MSH)


MF = Part('Mane_Front', 'Kirin_Mane', P(0, 748, 246), 'Head')
MB = Part('Mane_Base', 'Kirin_Mane', P(0, 780, 258), 'Head')
ball(MB, P(0, 782, 262), (32 * K, 32 * K, 34 * K), lambda i, c, n: ('mane', Same(.15 + .25 * max(0, n.z) + R.uniform(-.05, .05))), 12, 8)
hair(MF, [(0, 736, 250), (0, 748, 216), (0, 776, 200), (0, 794, 180), (0, 788, 162), (0, 772, 167)], 13, th=.6)
for s in (-1, 1):
    hair(MF, [(s * 9, 728, 250), (s * 14, 726, 218), (s * 17, 744, 204), (s * 21, 760, 181)], 15, up=(s * .7, -.7, .2), v=(.35, 1), th=.55)
    hair(MF, [(s * 17, 742, 248), (s * 24, 748, 224), (s * 22, 764, 210), (s * 24, 772, 186)], 13, 'sea', (.6, .1), up=(s, -.3, .2))
M3 = [Part('Mane_Back_0%d' % i, 'Kirin_Mane', o, p) for i, o, p in ((1, P(0, 800, 250), 'Mane_Base'), (2, P(0, 796, 285), 'Neck_02'), (3, P(0, 792, 318), 'Neck_02'))]
hair(M3[0], [(0, 766, 238), (0, 800, 224), (0, 832, 236), (0, 857, 216)], 19)
hair(M3[0], [(0, 778, 252), (0, 822, 250), (0, 862, 262), (0, 894, 237)], 24)
hair(M3[1], [(0, 784, 280), (0, 826, 280), (0, 858, 298), (0, 890, 283)], 20, 'mane', (0, .75))
hair(M3[2], [(0, 782, 304), (0, 816, 304), (0, 842, 326), (0, 879, 331)], 18, 'sea', (.15, .85))
for i, (side, s) in enumerate((('Left', 1), ('Right', -1))):
    ML = Part('Mane_' + side, 'Kirin_Mane', P(s * 24, 776, 270), 'Head')
    MT_ = Part('Mane_Tip_0%d' % (i + 1), 'Kirin_Mane', P(s * 24, 786, 296), 'Neck_02')
    o = (s, .1, .35)
    hair(ML, [(s * 22, 772, 242), (s * 34, 806, 240), (s * 38, 834, 252), (s * 46, 868, 236)], 18, up=o)
    hair(ML, [(s * 27, 772, 262), (s * 41, 806, 262), (s * 44, 838, 274), (s * 54, 872, 262)], 17, 'mane', (.1, .85), o)
    hair(ML, [(s * 28, 762, 278), (s * 46, 786, 285), (s * 52, 804, 294), (s * 62, 824, 281)], 13, 'mane', (.3, 1), o)
    hair(MT_, [(s * 22, 776, 286), (s * 38, 808, 290), (s * 38, 838, 308), (s * 46, 866, 304)], 16, 'sea', (.1, .75), o)
    hair(MT_, [(s * 25, 766, 296), (s * 38, 778, 302), (s * 42, 788, 312), (s * 48, 798, 313)], 10, 'mane', (.35, 1), o)
    hair(MT_, [(s * 22, 778, 302), (s * 34, 800, 312), (s * 35, 808, 332), (s * 40, 830, 343)], 13, 'sea', (0, .7), o)

# ================================================================ flames along the back
FN = [Part('Spine_Flames_%s' % n, 'Kirin_Flame_Ornaments', o, p) for n, o, p in (('Neck', P(0, 795, 345), 'Neck_01'), ('Back', P(0, 915, 384), 'Pelvis'))]
for j, (a, m, b, w) in enumerate((((792, 322), (806, 324), (812, 344), 10), ((790, 342), (812, 346), (826, 352), 11), ((790, 366), (814, 366), (831, 352), 11), ((800, 392), (828, 384), (842, 366), 11), ((838, 396), (862, 386), (872, 368), 11), ((864, 392), (888, 380), (893, 356), 12), ((888, 390), (916, 376), (936, 352), 14), ((914, 392), (944, 380), (962, 369), 12), ((938, 400), (962, 390), (979, 391), 10))):
    slab(FN[j > 4], [P(0, *a), P(0, *m), P(0, *b)], w * .42 * K, w * K, 'fire', .95, .45, (1, 0, 0), 6, ((0, 1), (.3, 1), (.55, .75), (.8, .38), (1, .03)))

# ================================================================ flame ornaments on the shoulders
BASE = [(727, 432), (723, 446), (741, 467), (743, 458), (757, 461), (772, 446), (782, 452), (778, 463), (800, 456), (807, 443), (827, 436), (810, 428), (807, 416), (836, 425), (853, 417), (879, 400), (851, 395), (836, 404), (822, 402), (819, 391), (832, 384), (862, 374), (850, 364), (800, 374), (785, 377), (762, 375), (754, 393), (767, 388), (772, 398), (764, 408), (741, 417)]
INNER = [(733, 432), (738, 447), (752, 452), (768, 440), (785, 440), (798, 444), (800, 424), (812, 411), (840, 414), (866, 402), (838, 407), (815, 404), (808, 391), (822, 381), (850, 370), (800, 380), (768, 380), (776, 392), (773, 409), (748, 421)]
for s, side in SIDES:
    A = Part('Flame_Shoulder_' + side, 'Kirin_Flame_Ornaments', P(s * 50, 785, 415), 'Chest')
    n = V((s, -.10, .12)).normalized()
    out = lambda gy: s * (57 + (430 - gy) * .06)
    panel(A, [P(out(b), a, b) for a, b in BASE], 7 * K, n, RED)
    panel(A, [P(out(b), a, b) + n * 5 * K for a, b in INNER], 6 * K, n, lambda i, c, nn: ('fire', Same(max(0, min(1, .10 + (c.z / K - 225) * -.012 + R.uniform(-.04, .04))))))
    for a, b, r in ((746, 433, 14), (788, 438, 9.5), (784, 410, 7.5), (795, 392, 6.5)):
        c = P(out(b), a, b) + n * 8 * K
        o = [(cos(q) * r * K, sin(q) * r * K) for q in [2 * pi * k / 12 for k in range(12)]]
        flatdisc(A, c, n, o, 3.5 * K, 6 * K, ORANGE if r > 8 else YELLOW, dome=2 * K)
        ball(A, c - n * 3 * K, (8 * K, r * .9 * K, r * .9 * K), ORANGE, 8, 5)
        torus(A, c + n * 4 * K, n, r * .55 * K, 1.5 * K, RED if r > 8 else ORANGE, 10, 4)
    G = Part('Flame_Ribbon_' + side, 'Kirin_Flame_Ornaments', P(s * 60, 845, 376), A.name)
    X = lambda q: P(s * q[0], *q[1:])
    main = [(59, 826, 386), (62, 852, 376), (66, 868, 356), (67, 851, 334), (70, 862, 314), (74, 896, 309), (79, 926, 302), (81, 926, 278), (86, 948, 259), (89, 978, 256), (88, 1007, 242)]
    slab(G, [X(q) for q in main], 6 * K, 15 * K, 'fire', .02, 1, (1, 0, 0), 6, ((0, .6), (.10, 1), (.22, 1.0), (.33, .80), (.45, .85), (.58, .95), (.70, .85), (.82, .62), (.92, .34), (1, .02)))
    slab(G, [X(q) for q in ((75, 902, 308), (77, 912, 324), (80, 934, 322), (84, 956, 301))], 5 * K, 11 * K, 'fire', .35, .95, (1, 0, 0), 6, ((0, .7), (.35, 1), (.65, .8), (.86, .4), (1, .02)))
    slab(G, [X(q) for q in ((77, 922, 300), (79, 908, 286), (80, 909, 272))], 4 * K, 7 * K, 'fire', .5, .9, (1, 0, 0), 5, ((0, .9), (.4, .9), (.75, .5), (1, .02)))
    slab(G, [X(q) for q in ((66, 866, 366), (68, 880, 356), (69, 876, 340))], 4 * K, 7 * K, 'fire', .1, .6, (1, 0, 0), 5, ((0, .9), (.4, .9), (.75, .5), (1, .02)))

# ================================================================ legs
LEGS = {'Front': dict(hip=(772, 442, 38), knee=(778, 548, 34), fet=(772, 622, 33), par='Chest'), 'Hind': dict(hip=(925, 432, 35), knee=(964, 545, 35), fet=(957, 622, 35), par='Pelvis')}
for nm, L in LEGS.items():
    for s, side in SIDES:
        at = lambda q, e=0: P(s * (q[2] + e), q[0], q[1])
        H, KN, FE = at(L['hip']), at(L['knee']), at(L['fet'])
        grp = '%sLeg_%s' % (nm, side)
        U = Part(nm + 'UpperLeg_' + side, grp, H, L['par'])
        if nm == 'Front':
            tube(U, c := Curve([P(s * 37, 772, 418), P(s * 36, 775, 480), KN], F, 6), q := px((0, 22, 13), (.12, 27, 17), (.24, 29, 20), (.36, 27, 19), (.50, 23, 17.5), (.65, 19, 15.5), (.80, 16, 14), (.92, 14.5, 13), (1, 12, 11)), coatv(c, q, 10, fall(424, 532)), 10)
            for x, gy in ((764, 472), (779, 474), (792, 470), (772, 485), (786, 485)):
                scale(U, [U], s, x, gy, 7.5, pale(.46))
            for a, b in (((40, 790, 486), (44, 812, 486)), ((38, 788, 502), (42, 806, 501))):
                feather(U, P(s * a[0], *a[1:]), P(s * b[0], *b[1:]), 8 * K, 4 * K, (s, 0, .2), 'mane', .4, .9)
        else:
            c = Curve([P(s * 34, 922, 412), P(s * 38, 918, 460), P(s * 37, 922, 502), KN], F, 8)
            r = px((0, 30, 13), (.12, 39, 19), (.26, 41, 22), (.40, 37, 22), (.52, 32, 20), (.64, 26, 18), (.80, 18, 14), (.95, 15, 13), (1, 12, 11))
            tube(U, c, r, coatv(c, r, 10, fall(388, 488)), 10)
            for x, gy in ((912, 440), (930, 442), (946, 440), (921, 455), (938, 455), (927, 470), (944, 468), (920, 482), (934, 494)):
                scale(U, [U], s, x, gy, 7.5, pale(.60 if gy < 460 else .82), pale(.12))
        LO = Part(nm + 'LowerLeg_' + side, grp, KN, U.name)
        rock(LO, KN, (12.5 * K, 14 * K, 13 * K), WHITE, 14, 3)
        seg(LO, KN, FE, px((0, 13, 12), (.25, 13, 11.5), (.6, 11, 10.5), (.85, 14, 12.5), (1, 11, 11)), WHITE, n=8)
        for i in range(3):                                   # turquoise plates on the shin
            x0, x1 = .16 + .26 * i, .46 + .26 * i
            f = KN.lerp(FE, (x0 + x1) / 2) + F * 12.5 * K
            h, w = (x1 - x0) / 2 * (KN - FE).length, 9.5 * K
            d = V((0, -(KN - FE).z, (KN - FE).y)).normalized()
            flatdisc(LO, f, d, [(-w, h * .75), (0, h * 1.15), (w, h * .75), (w, -h * .55), (0, -h), (-w, -h * .55)], (4.2 - i * .7) * K, 6 * K, PLATE, dome=2 * K)
        c0 = KN.lerp(FE, .62) + V((s * 9 * K, 9 * K, 0))     # white curls like smoke behind the fetlock
        Q = Part(nm + 'LegFlame_' + side, 'Kirin_Flame_Ornaments', c0, LO.name)
        w = lambda x, y, z: c0 + V((s * x * K, y * K, z * K))
        slab(Q, [w(0, -4, -12), w(6, 4, 12), w(12, 24, 28), w(16, 34, 40), w(18, 40, 62)], 5 * K, 11 * K, WHITE, up=(1, 0, 0), n=6, shape=((0, .6), (.2, 1), (.45, .95), (.7, .6), (.88, .28), (1, .02)))
        slab(Q, [w(2, -2, -12), w(8, 14, -10), w(13, 28, -4), w(15, 31, 12)], 4 * K, 8 * K, WHITE, up=(1, 0, 0), n=6, shape=((0, .7), (.3, 1), (.6, .75), (.85, .35), (1, .02)))
        n = V((s, 0, 0))
        torus(Q, w(6, 0, -4), n, 6.5 * K, 2 * K, ('white', 1), 10, 4)
        ball(Q, w(5, 0, -4), (4 * K, 6 * K, 6 * K), WHITE, 8, 5)
        HO = Part(nm + 'Hoof_' + side, 'Kirin_Hooves', FE, LO.name)
        g = lambda x, y, z: V((FE.x + x * K, FE.y + y * K, z * K))
        hull(HO, [FE + V((x * 9 * K, y * 10 * K, 3 * K)) for x in (-1, 1) for y in (-1, 1)] + [g(x, y, 17) for x, y in ((-15, -20), (15, -20), (-14, 11), (14, 11), (-6, -25), (6, -25), (0, 13))], WHITE, 3)
        for k in (-1, 1):
            hull(HO, [g(k * a, y, z) for a, y, z in ((1, 12, 0), (17, 11, 0), (19, -16, 0), (10, -32, 0), (1.5, -30, 0), (1, 12, 19), (15, 11, 19), (15.5, -14, 19), (8, -24, 19), (1.5, -23, 19))], HOOF, 3)

# ================================================================ tail
TL = Curve([P(0, 950, 408), P(0, 978, 418), P(0, 994, 450), P(0, 1001, 486), P(0, 1020, 512), P(0, 1048, 518), P(0, 1066, 510)], (0, 1, .4), 10)
TN = ['Tail_Base', 'Tail_Mid', 'Tail_End', 'Tail_Tip']
TRW = px((0, 17, 15), (.2, 14, 14), (.45, 12, 12), (.7, 11, 11), (.9, 10, 10), (1, 6, 6))
tcol = lambda i, c, n: ('coat', Same(max(0, min(1, .16 + ((c.y / K + 850) - 960) * .008 + (.35 if n.y < -.3 or n.z < -.5 else 0) + R.uniform(-.04, .04)))))
chain(TN[:3], 'Kirin_Tail', TL, TRW, (0, .32, .62, 1), tcol, 'Pelvis', 9)
TT = Part('Tail_Tip', 'Kirin_Tail', P(0, 1050, 515), 'Tail_End')
TSH = ((0, .5), (.18, .9), (.4, 1), (.62, .8), (.82, .42), (1, .02))
for pts, w, g, v in (
        ([(0, 1050, 512), (0, 1046, 470), (0, 1016, 425), (0, 1006, 390), (0, 1040, 348)], 17, 'sea', (0, 1)), ([(-7, 1060, 508), (-9, 1068, 456), (-8, 1046, 418), (-7, 1052, 380)], 14, 'sea', (0, .6)),
        ([(7, 1062, 508), (10, 1080, 462), (9, 1068, 430), (8, 1064, 402)], 13, 'mane', (.2, .9)), ([(0, 1072, 506), (0, 1092, 470), (0, 1090, 446), (0, 1081, 422)], 11, 'mane', (.9, .1)),
        ([(8, 1040, 505), (10, 1036, 462), (9, 1016, 446), (8, 1001, 409)], 10, 'sea', (0, .55)),
        ([(-10, 1062, 510), (-14, 1078, 478), (-13, 1070, 450), (-11, 1053, 425)], 9, 'fire', (.7, 1)), ([(12, 1062, 510), (16, 1078, 478), (15, 1070, 450), (13, 1053, 425)], 9, 'fire', (.7, 1)),
        ([(0, 1040, 512), (0, 1056, 484), (0, 1046, 458), (0, 1030, 458), (0, 1028, 474)], 9, GOLD, (0, 1))):
    slab(TT, [P(*p) for p in pts], w * .5 * K, w * K, g, max(.04, v[0]), max(.04, v[1]), (1, 0, 0), 6, TSH)
slab(TT, [P(0, 1040, 517), P(0, 1066, 519), P(0, 1084, 502), P(0, 1100, 488)], 9 * K, 10 * K, WHITE, up=(1, 0, 0), n=7, shape=((0, .8), (.3, 1), (.6, .7), (.85, .35), (1, .02)))

# ================================================================ effects, apart from the body
HIDE = ['Eyelids']


def fx(name, at=(0, 0, .2)):
    HIDE.append(name)
    return Part(name, 'Kirin_FlameFX', V(at), ROOT)


for j in range(16):                                          # wisps: the foot at the origin, the tip trails along +Y
    q = fx('Flame_Wisp_%02d' % (j + 1), (0, 0, 0))
    g = 'aqua' if j % 4 == 3 else 'blaze'
    z = (-1) ** j
    lock(q, [V((0, -.30, 0)), V((.04 * z, -.05, .10)), V((-.05 * z, .22, -.04)), V((.05 * z, .55, .12))], .05, .12, g, .1, 1, (1, 0, .2), 5, ((0, .25), (.25, 1), (.5, .8), (.78, .4), (1, .02)))
FB = fx('Fire_Core', (0, 0, 0))                              # breath: from the mouth at the origin forwards, 3.4 studs long
lock(FB, [V((0, .05, 0)), V((0, -.8, .02)), V((0, -1.7, -.02)), V((0, -2.6, .04))], .26, .26, 'blaze', 0, .35, UP, 8, ((0, .22), (.25, .65), (.55, 1), (.78, .75), (1, .02)))
FO = fx('Fire_Outer', (0, 0, 0))
for k in range(9):
    a = 2 * pi * k / 9
    o = V((cos(a), 0, sin(a)))
    L = (3.4, 2.7, 3.0)[k % 3]
    lock(FO, [o * .06, o * .28 + F * L * .35, o * .44 + F * L * .68, o * (.36 if k % 2 else .62) + F * L], .13, .24, 'blaze', .25, 1, o, 6, ((0, .3), (.3, .9), (.58, 1), (.8, .55), (1, .02)))
for j in range(10):
    q = fx('Ember_%02d' % (j + 1), (0, 0, 0))
    crystal(q, V((0, 0, .10)), V((0, 0, -.10)), .055, 'blaze', F)
result = build(HIDE)