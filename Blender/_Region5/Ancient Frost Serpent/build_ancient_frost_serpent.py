"""Builds the Ancient Frost Serpent: a long body in an S that ends in one open coil, overlapping scales, pale belly plates, an ice crest along the back and a dragon head with a beard.
1 unit = 1 stud, faces -Y, +X is the creature's left. P(dx, sx, gy): pixels of the reference: dx from the middle of the FRONT view, sx across the SIDE view (front to back), gy down.
The body is one line from the head to the tail, cut in a chain of rigid pieces that overlap: Neck_01 (at the ground) to 12 (at the head), Body_01 to 14 and Tail_01 to 10.
Each keeps its rest direction in the properties end and back, like the Golden Pharaoh Cobra."""
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = globals().get('OUT_DIR', BL + r"\_Region5\Ancient Frost Serpent"), 'Ancient_Frost_Serpent', 'AFS_', 'Ancient_Frost_Serpent_Root'
PAL = {
    'teal':   ('1c4d59', '2d6b75', '44868c', '66a6a6'),
    'turq':   ('28626d', '3c7f87', '589da0', '82bfbb'),
    'deep':   ('12353f', '1a4752', '275d67', '39747e'),
    'facet':  ('3f858b', '5aa0a2', '7cbab8', 'a2d3ce'),
    'belly':  ('83999b', 'a5b6b5', 'bfccc7', 'd5dcd3'),
    'snow':   ('a5cadb', 'c9e3ee', 'e4f3f9', 'fbfeff'),
    'ice':    ('6d9fb8', '97c3d8', 'c2e0ed', 'e9f6fc'),
    'shade':  ('0b2129', '112e37', '1a404a', '265560'),
    'beard':  ('17414d', '245965', '37757f', '58989f'),
    'eye':    ('c9620c', 'f29413', 'ffc02e', 'ffe88c'),
    'pupil':  ('0a0603', '140b05', '1e1208', '2c1c0e'),
    'mouth':  ('10171b', '1c262b', '2c393e', '435257'),
    'tooth':  ('aeb0a4', 'd2d3c6', 'ecece0', 'fbfbf5'),
    'flesh':  ('43202c', '64303d', '8a4754', 'b06a74'),
}
MATERIAL = {'teal': 'AFS_Deep_Teal_Scales', 'turq': 'AFS_Medium_Turquoise_Scales', 'deep': 'AFS_Dark_BlueGreen_Scales', 'facet': 'AFS_Light_Teal_Facets', 'belly': 'AFS_Pale_Icy_Belly', 'snow': 'AFS_Snow_White',
            'ice': 'AFS_Ice_Crystal', 'shade': 'AFS_Facial_Shadows', 'beard': 'AFS_Beard_Tendrils', 'eye': 'AFS_Amber_Eyes', 'pupil': 'AFS_Pupils', 'mouth': 'AFS_Mouth', 'tooth': 'AFS_Teeth', 'flesh': 'AFS_Mouth_Inside'}
GLOW = {'eye': .75}
GRAD = {}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
exec(open(BL + r"\_Kit\shapes_kit.py", encoding="utf-8").read())
K = .0135
SIDES = ((-1, 'Right'), (1, 'Left'))
X = V((1, 0, 0))


def P(dx, sx, gy):
    return V((dx * K, (sx - 850) * K, (660.5 - gy) * K))


TEAL, TURQ, DEEP, FACET = tone('teal', 0, 3, 1.5, 1.2, .3), tone('turq', 0, 3, 1.5, 1.2, .3), tone('deep', 0, 3, 1.5, 1.2, .3), tone('facet', 0, 3, 1.3, 1.2, .3)
SNOW, ICE, BEARD, TOOTH = tone('snow', 0, 3, 1.8, 1.3, .35), tone('ice', 0, 3, 1.8, 1.4, .4), tone('beard', 0, 3, 1.5, 1.4, .45), ('tooth', 2)

# ================================================================ the line of the body: (place, half thickness, half width, belly direction, half angle of the belly)
DN, FR = V((0, 0, -1)), V((0, -1, 0))
LINE = [((0, 832, 250), 27, 35, DN, 56), ((0, 866, 262), 31, 38, DN * .9 + FR * .45, 57), ((0, 886, 288), 34, 40, DN * .45 + FR * .9, 58), ((0, 896, 327), 37, 41, FR, 59), ((0, 889, 370), 39, 42.5, FR * .9 + DN * -.45, 60), ((0, 853, 415), 41, 44, FR * .7 + DN * -.72, 61),
        ((0, 803, 455), 43, 46, FR * .7 + DN * -.72, 62), ((0, 765, 497), 44, 47.5, FR * .93 + DN * -.35, 63), ((0, 751, 540), 44, 49, FR, 63), ((0, 762, 584), 43, 49, FR * .85 + DN * .5, 61), ((-6, 792, 611), 42, 48, FR * .3 + DN * .95, 60), ((-28, 826, 612), 41, 45, DN, 60)]
for dx, sx, h in ((-66, 852, 40), (-91, 892, 39), (-84, 936, 38), (-48, 965, 37), (0, 973, 36), (48, 965, 34.5), (84, 940, 32), (100, 905, 28.5), (92, 870, 24.5), (81, 838, 20.5), (86, 808, 16), (110, 783, 11), (134, 766, 6.5), (148, 757, 2.5)):
    LINE.append(((dx, sx, 656 - h * 1.06), h, h * 1.04, DN, 60))
L_ = [P(*q[0]) for q in LINE]
SM = smooth(L_, 10)
ACC = [0.]
for a, b in zip(SM, SM[1:]):
    ACC.append(ACC[-1] + (b - a).length)
AT = [ACC[i * 10] for i in range(len(LINE))]                 # length along the line at each given point
END = ACC[-1]


def fr(s):
    """point, direction (to the tail), back, side, half thickness, half width, half angle of the belly at s"""
    s = max(0, min(END - 1e-4, s))
    i = max(0, min(len(SM) - 2, int(np.searchsorted(ACC, s)) - 1))
    k = (s - ACC[i]) / (ACC[i + 1] - ACC[i])
    t = lambda j: (SM[min(j + 1, len(SM) - 1)] - SM[max(j - 1, 0)]).normalized()
    d = t(i).lerp(t(i + 1), k).normalized()
    j = max(0, min(len(AT) - 2, int(np.searchsorted(AT, s)) - 1))
    q = (s - AT[j]) / (AT[j + 1] - AT[j])
    q = q * q * (3 - 2 * q) * .5 + q * .5
    g = lambda m: LINE[j][m] * (1 - q) + LINE[j + 1][m] * q
    b = -g(3)
    b = (b - d * b.dot(d)).normalized()
    return SM[i].lerp(SM[i + 1], k), d, b, d.cross(b), g(1) * K, g(2) * K, g(4)


def skin(s, a, lift=0.):
    """point of the skin at the angle a (degrees from the middle of the back)"""
    c, d, b, e, h, w, _ = fr(s)
    a = rad(a)
    return c + b * cos(a) * (h + lift) + e * sin(a) * (w + lift)


def ring(s, n=14, lift=0.):
    return [skin(s, 360 * (k + .5) / n, lift) for k in range(n)]


S_BASE = AT[10]                                              # the neck meets the ground
S_TAIL = AT[18]
cutN = [S_BASE * i / 12 for i in range(13)]
cutB = [S_BASE + (S_TAIL - S_BASE) * i / 14 for i in range(15)]
cutT = [S_TAIL + (END - S_TAIL) * i / 10 for i in range(11)]
EMPTIES.append(('Anim_Corpo', P(0, 850, 600), ROOT))
SEG = []
for i in range(12):                                         # neck: 1 at the ground, 12 at the head
    SEG.append([cutN[i], cutN[i + 1], 'Neck_%02d' % (12 - i), 'Main_Serpentine_Body', cutN[i + 1], 'Neck_%02d' % (11 - i) if i < 11 else 'Anim_Corpo'])
for i in range(14):
    SEG.append([cutB[i], cutB[i + 1], 'Body_%02d' % (i + 1), 'Main_Serpentine_Body', cutB[i], 'Body_%02d' % i if i else 'Anim_Corpo'])
for i in range(10):
    SEG.append([cutT[i], cutT[i + 1], 'Tail_%02d' % (i + 1), 'Tail', cutT[i], 'Tail_%02d' % i if i else 'Body_14'])
BODY, SCALE, BELLY, CREST = [], [], [], []


def ball_(part, s, k):
    """round end inside a joint, so that a bend never opens a gap"""
    c, d, b, e, h, w, _ = fr(s)
    rr = [[c + d * sin(rad(p)) * h * k + (b * cos(2 * pi * j / 10) * h + e * sin(2 * pi * j / 10) * w) * k * cos(rad(p)) for j in range(10)] for p in (-72, -40, 0, 40, 72)]
    loft(part, rr, lambda i, q, n: ('belly', 0) if n.dot(b) < -.45 else ('teal', 1))


for s0, s1, name, grp, sp, par in SEG:
    o = fr(sp)[0]
    q = Part(name, grp, o, par)
    BODY.append(q)
    SCALE.append(Part('Scales_' + name, 'Dorsal_Scales', o, name))
    BELLY.append(Part('Belly_' + name, 'Ventral_Belly_Plates', o, name))
    CREST.append(Part('Snow_' + name, 'Snow_White_Dorsal_Region', o, name))
    m = max(2, int((s1 - s0) / .30))
    a, b = max(0, s0 - .10), min(END, s1 + .10)
    loft(q, [ring(a + (b - a) * i / m, 14, -.03) for i in range(m + 1)], ('teal', 1))      # as light as the scales: it shows where the neck stretches
    ball_(q, sp, .95)
which = lambda s: max(0, min(len(SEG) - 1, next((i for i, g in enumerate(SEG) if s < g[1]), len(SEG) - 1)))


def strand(part, pts, w, th, col, up, shape, n=6):
    """like lock, but its thickness also ends in a point"""
    tube(part, Curve(pts, up, 6), [(x, th * q, w * q) for x, q in shape], col, n)


def snowy(s):
    """how far the snow comes down from the middle of the back, in degrees"""
    return float(np.interp(s, (0, AT[2], AT[4], AT[5], AT[7], AT[9], AT[11], AT[16], AT[20], END), (62, 58, 48, 30, 17, 24, 30, 27, 24, 20)))


# ================================================================ scales: rows of diamonds, each with a ridge, its tip raised over the next ones
s, odd = 0, 0
while s < END - .06:
    r = fr(s)[4]
    st, NC = max(.10, .47 * r), 8 if r > .27 else 6
    B = fr(s)[6]
    span = 180 - B + 2
    da = 2 * span / NC
    i_ = which(s + st * .6)
    lf = min(.065, .13 * r)
    for k in range(NC + (1 if odd else 0)):
        a = -span + da * (k + (0 if odd else .5))
        z = random.Random(int(s * 1000) * 31 + k)
        lim = 180 - B + 4
        cl = lambda x: max(-lim, min(lim, x))
        if abs(a) > lim + da * .3:
            continue
        e_ = .25 if abs(a) > lim - da * .3 else 1
        H, L, R_, T, C = skin(s + .04 * st, cl(a)), skin(s + st, cl(a - da * .462), lf * .3 * e_), skin(s + st, cl(a + da * .462), lf * .3 * e_), skin(s + 1.92 * st, cl(a), lf * e_), skin(s + 1.05 * st, cl(a), lf * 1.35 * e_)
        L0, R0, T0 = skin(s + st, cl(a - da * .5), -.04), skin(s + st, cl(a + da * .5), -.04), skin(s + 1.98 * st, cl(a), -.04)
        out = (C - fr(s + st)[0]).normalized()
        white = abs(a) < 21 or (abs(a) < snowy(s) + z.uniform(-8, 8) and z.random() < .42)      # patches between the teal scales
        x_ = z.random()
        if white:
            fam, base, q = 'snow' if x_ < .7 else 'ice', 1.9 + .7 * out.z + z.uniform(-.3, .3), CREST[i_]
        else:
            fam, base, q = 'teal' if x_ < .56 else 'turq' if x_ < .82 else 'deep', 1.45 + .75 * out.z + z.uniform(-.3, .3), SCALE[i_]
        c = lambda x: (fam, max(0, min(3, int(round(base + x)))))
        vs = [H, L, R_, T, C, L0, R0, T0]
        fs = [[0, 1, 4], [0, 4, 2], [1, 3, 4], [4, 3, 2], [1, 5, 7, 3], [3, 7, 6, 2]]
        cs = [c(.75), c(.05), c(.1), c(-.75), ('shade', 2), ('shade', 1)]
        if (L - H).cross(C - H).dot(out) < 0:
            fs = [f[::-1] for f in fs]
        q.raw(vs, fs, cs)
    s += st
    odd ^= 1

# ================================================================ belly plates: wide, each one over the next, a little pointed towards the tail
s, NB = AT[0] + .05, 6
while s < END - .16:
    c, d, b, e, h, w, B = fr(s)
    st = max(.14, .64 * h)
    q = BELLY[which(s + st * .5)]
    lf, top, bot, tb, bb = min(.075, .15 * h), [], [], [], []
    e1 = min(END - .02, s + st * .95)
    for k in range(NB + 1):
        u = -1 + 2 * k / NB
        a = 180 + u * B
        v = .27 * st * (1 - abs(u))
        top.append(skin(s + v, a, lf * .4))
        bot.append(skin(e1 + v, a, lf))
        tb.append(skin(s + v, a, -.05))
        bb.append(skin(e1 + v, a, -.05))
    m = NB + 1
    vs, z = top + bot + tb + bb, random.Random(int(s * 997))
    fs = [[k, k + 1, m + k + 1, m + k] for k in range(NB)] + [[m + k, m + k + 1, 3 * m + k + 1, 3 * m + k] for k in range(NB)] + [[2 * m + k, 2 * m + k + 1, k + 1, k] for k in range(NB)] + [[0, m, 3 * m, 2 * m], [m - 1, 2 * m - 1, 4 * m - 1, 3 * m - 1], list(range(2 * m, 3 * m)) + list(range(4 * m - 1, 3 * m - 1, -1))]
    j = z.uniform(-.25, .25)

    def pc(i, c_, n, j=j):
        if i < NB:
            return 'belly', max(0, min(3, int(round((1.3, 2.0, 2.6, 2.4, 1.9, 1.2)[i] + .6 * n.z + j))))
        return 'belly', 0
    q.solid(vs, fs, pc)
    s += st


# ================================================================ ice crest: fins that lean towards the tail, each a diamond seen from behind
def fin(part, A, B, T, up, side, w, col=None):
    """A front foot, B back foot, T tip; w = half width of its middle"""
    A, B, T, up, side = V(A), V(B), V(T), V(up).normalized(), V(side).normalized()
    m1 = A.lerp(T, .5) + up * (T - A).length * .11
    m2 = B.lerp(T, .5) - (T - A).normalized() * (T - B).length * .20
    mid = A.lerp(B, .55).lerp(T, .22)
    lo = A.lerp(B, .5) - up * w * .8
    vs = [A, m1, T, m2, B, lo, mid + side * w, mid - side * w]
    rim = [0, 1, 2, 3, 4, 5]
    fs = [[rim[i], rim[(i + 1) % 6], 6 + q] for q in (0, 1) for i in range(6)]
    part.solid(vs, fs, col or ICE)


s, n_ = AT[1] + .10, 0
while s < END - .5:
    c, d, b, e, h, w, _ = fr(s)
    st = max(.17, float(np.interp(s, (0, AT[4], AT[7], AT[9], AT[11], END), (.98, .98, .74, .60, .92, .95))) * h)
    H_ = h * float(np.interp(s, (0, AT[2], AT[5], AT[7], AT[9], AT[11], AT[18], END), (.86, 1.0, .90, .70, .56, .72, .70, .60))) * (1 + .10 * (n_ % 2))
    T = skin(s + st * 1.22, 0) + fr(s + st)[2] * H_
    fin(CREST[which(s + st * .5)], skin(s - st * .12, 0, -.03), skin(s + st * 1.02, 0, -.03), T, b, e, min(.30 * h, .16), SNOW if n_ % 3 == 1 else ICE)
    s += st
    n_ += 1

# ================================================================ head
HO = P(0, 848, 262)
HD = Part('Head', 'Main_Head', HO, 'Neck_12')
#       sx, top, then half of the section from the top to the lip
UP_ = [(693, 291, (9, 289), (17, 294), (20, 304), (17, 314)), (701, 283, (11, 282), (21, 288), (25, 302), (22, 317)), (716, 278, (11, 278), (21, 285), (27, 300), (25, 314)), (734, 268, (12, 269), (21, 280), (31, 296), (30, 308)),
       (751, 252, (14, 254), (25, 266), (38, 287), (38, 302)), (769, 239, (17, 241), (38, 253), (48, 276), (45, 297)), (791, 229, (20, 230), (43, 241), (52, 266), (49, 288)), (813, 225, (21, 227), (43, 239), (51, 264), (46, 288)), (836, 229, (19, 231), (38, 243), (44, 264), (37, 286)),
       (856, 240, (15, 242), (29, 250), (33, 264), (27, 280))]
rows = []
for sx, t0, *h in UP_:
    half = [P(a, sx, b) for a, b in h]
    rows.append([P(0, sx, t0)] + half + [V((-p.x, p.y, p.z)) for p in half[::-1]])


def hc(i, c, n):
    j = i % 9 if i < 81 else 0
    j = min(j, 8 - j)
    return (FACET if j == 0 and i // 9 < 4 else TURQ if j < 2 else TEAL)(i, c, n) if j != 4 else ('mouth', 1)


loft(HD, rows, hc)


def cut(part, pts, col, flat=2):
    """hull of points given in pixels, on both sides"""
    for s in (-1, 1):
        hull(part, [P(s * a, b, c) for a, b, c in pts], col, flat)


hull(HD, [P(s * a, b, c) for s in (-1, 1) for a, b, c in ((0, 687.5, 296), (0, 689, 311), (12, 691, 292), (15, 691.5, 306), (9, 692, 314), (18, 696, 300), (7, 694, 287))], TURQ, 2)      # front of the nose, with a ridge
BR = {s: Part('Brow_' + side, 'Brow_Ridges', P(s * 30, 760, 256), 'Head') for s, side in SIDES}
FC = Part('Face_Plates', 'Facial_Structure', HO, 'Head')
cut(FC, ((24, 734, 283), (34, 748, 280), (45, 768, 276), (53, 792, 263), (54, 800, 270), (50, 780, 284), (38, 754, 293), (28, 736, 294), (46, 764, 286)), FACET)      # cheekbone under the eye
cut(FC, ((25, 704, 299), (30, 726, 297), (37, 748, 296), (45, 768, 291), (44, 768, 299), (36, 748, 305), (29, 727, 311), (24, 706, 316), (28, 716, 306)), TURQ)        # upper lip
cut(HD, ((0, 706, 281), (9, 706, 281), (12, 724, 273), (12, 738, 263), (0, 738, 260), (0, 722, 271.5), (13, 740, 272), (12, 712, 283)), FACET)                           # bridge of the nose
cut(FC, ((6, 696, 287), (12, 693.5, 285), (20, 697, 287), (23, 706, 288), (18, 710, 281), (9, 706, 281), (22, 700, 297), (8, 692.5, 295), (16, 692, 297)), TURQ)        # nostrils
for s, side in SIDES:
    d = V((s * .62, -.78, .06)).normalized()
    c, n = ray(FC, P(s * 15.5, 696, 292.5) + d * 2, -d)
    flatdisc(FC, c, (d + n).normalized(), [(x * K * s, y * K) for x, y in ((-3.6, 3.4), (1.0, 3.4), (3.8, -.5), (2.8, -4.4), (-1.0, -2.4))][::s], .010, .04, ('shade', 0))

for s, side in SIDES:                                       # heavy brow: teal below, ice on its top edge
    q = BR[s]
    m = lambda *p: [P(s * a, b, c) for a, b, c in p]
    hull(q, m((7, 733, 268), (9, 741, 255), (20, 735, 271), (27, 742, 268), (43, 757, 259), (56, 782, 251), (50, 787, 237), (36, 768, 240), (22, 752, 247), (53, 772, 253), (12, 732, 271), (33, 752, 270), (50, 776, 262), (16, 740, 274)), TURQ, 2)
    hull(q, m((14, 738, 260), (25, 740, 261), (40, 755, 253), (42, 763, 236), (30, 758, 243), (17, 746, 250), (34, 768, 245)), ICE, 2)
    hull(q, m((41, 757, 252), (47, 764, 251), (56, 779, 246), (53, 787, 227), (42, 772, 236), (36, 764, 242), (44, 786, 240)), ICE, 2)

# ---------------------------------------------------------------- scales of the skull, their points towards the neck
for i in range(4, 9):
    for j in range(9):
        k = min(j, 8 - j)
        if k == 4 or (k > 0 and i < 5) or (k == 1 and i < 6) or (k == 2 and i < 6) or (k == 3 and i < 7):
            continue
        a, b, c_, d_ = rows[i][j], rows[i][(j + 1) % 9], rows[i + 1][(j + 1) % 9], rows[i + 1][j]
        f, g = (a + b) / 2, (c_ + d_) / 2
        ce = (f + g) / 2
        n = (b - a).cross(d_ - a).normalized()
        n = n if n.dot(ce - P(0, UP_[i][0] + 10, 262)) > 0 else -n
        for x, w_ in (((0, .58),) if k in (0, 3) else ((-.24, .36), (.24, .36))):
            o = (b - a) * x
            feather(HD, f.lerp(g, -.10) + o - n * .02, f.lerp(g, 1.22) + o * .95 + n * (.055 + .02 * (k == 1)), (b - a).length * w_, .055, n, (DEEP, TEAL, TURQ)[(i + j) % 3], shape=((0, .55), (.35, 1), (.68, .70)))
for a, b, w, col in (((30, 772, 246), (36, 800, 220), 9, TEAL), ((40, 786, 252), (52, 812, 240), 9, TURQ), ((46, 778, 264), (55, 810, 260), 8, FACET), ((45, 762, 279), (54, 790, 274), 8, FACET), ((15, 772, 240), (21, 800, 216), 8, TEAL), ((49, 786, 280), (55, 816, 277), 8, TEAL),
                     ((10, 752, 252), (11, 776, 233), 8, TURQ), ((22, 764, 245), (27, 786, 227), 8, TURQ)):
    for s in (-1, 1):
        feather(HD, P(s * a[0], *a[1:]), P(s * b[0], *b[1:]), w * K, 5 * K, (s * .8, -.25, .6), col, shape=((0, .6), (.35, 1), (.68, .68)))

# ---------------------------------------------------------------- horns, ice spikes of the cheeks and the crest of the head
PJ = Part('Head_Crest', 'Snow_White_Dorsal_Region', HO, 'Head')
fin(PJ, P(0, 742, 257), P(0, 774, 238), P(0, 770, 222), (0, -.5, .8), X, 9.5 * K, SNOW)
fin(PJ, P(0, 770, 240), P(0, 810, 227), P(0, 808, 201), (0, -.4, .9), X, 13 * K, SNOW)
fin(PJ, P(0, 806, 230), P(0, 850, 238), P(0, 858, 212), (0, -.1, 1), X, 11 * K, ICE)
for s, side in SIDES:
    H = Part('Horn_' + side, 'Head_Projections', P(s * 36, 804, 234), 'Head')
    strand(H, [P(s * a, b, c) for a, b, c in ((33, 794, 239), (43, 822, 221), (54, 846, 209), (62, 866, 197), (58, 893, 170))], 15 * K, 12 * K, ICE, X * s, ((0, .85), (.22, 1), (.48, .84), (.68, .66), (.84, .36), (1, .015)))
    q = Part('Cheek_Spikes_' + side, 'Head_Projections', P(s * 48, 812, 270), 'Head')
    for a, b, w in (((42, 804, 260), (72, 862, 228), 11), ((46, 798, 277), (74, 863, 258), 10.5)):
        feather(q, P(s * a[0], *a[1:]), P(s * b[0], *b[1:]), w * K, 7.5 * K, (s * .75, -.5, .25), ICE, bend=.06, shape=((0, .5), (.32, 1), (.66, .62)))

# ---------------------------------------------------------------- jaw and mouth
JW = Part('Jaw', 'Facial_Structure', P(0, 806, 292), 'Head')
MO = Part('Mouth_Inside', 'Facial_Structure', HO, 'Head')
JR = [(700, (13, 325), (14, 328), (7, 331)), (712, (21, 323), (22, 332), (13, 341)), (728, (27, 318), (28, 330), (15, 340)), (747, (34, 311), (35, 322), (19, 333)), (768, (42, 304), (44, 314), (26, 328)), (790, (47, 294), (51, 305), (31, 324)), (808, (46, 288), (51, 301), (31, 319)), (826, (38, 286), (42, 297), (24, 310))]
rr = []
for sx, *h in JR:
    half = [P(a, sx, b) for a, b in h]
    rr.append(half + [P(0, sx, h[2][1] + 2)] + [V((-p.x, p.y, p.z)) for p in half[::-1]])
loft(JW, rr, lambda i, c, n: ('flesh', 1) if i % 7 == 6 and i < 49 else TEAL(i, c, n))
hull(JW, [P(s * a, b, c) for s in (-1, 1) for a, b, c in ((3, 706, 324), (9, 716, 319), (12, 740, 309), (12, 770, 299), (8, 716, 324), (11, 740, 315), (11, 770, 306))] + [P(0, 716, 321), P(0, 745, 310)], tone('flesh', 1, 3, 2.0, .8, .1), 2)      # tongue
hull(MO, [P(s * a, b, c) for s in (-1, 1) for a, b, c in ((17, 704, 312), (17, 704, 326), (24, 730, 306), (24, 730, 322), (37, 768, 294), (37, 768, 308), (42, 800, 284), (42, 800, 292))], ('mouth', 0), 2)
cut(JW, ((44, 776, 298), (51, 794, 287), (55, 812, 285), (54, 819, 295), (50, 812, 310), (46, 794, 317), (45, 774, 312), (54, 798, 300)), TURQ)          # muscle of the jaw
cut(JW, ((26, 728, 321), (36, 748, 314), (44, 768, 307), (47, 780, 309), (45, 770, 317), (35, 748, 326), (27, 730, 331)), FACET)                          # lower lip
for s, side in SIDES:
    for a, b, w in (((47, 806, 290), (66, 850, 288), 8.5), ((45, 802, 304), (62, 840, 312), 8), ((44, 786, 313), (55, 818, 326), 6), ((41, 768, 316), (48, 791, 328), 4.6)):
        feather(JW, P(s * a[0], *a[1:]), P(s * b[0], *b[1:]), w * K, 6 * K, (s * .85, -.5, .1), ICE, shape=((0, .55), (.32, 1), (.66, .62)))
    for a, b, w in (((18.5, 706, 312), (17, 710.5, 331), 4.6), ((35, 750, 301), (35.5, 753, 311), 2.7), ((27, 727, 308), (27, 729, 315), 2), ((31, 739, 305), (31, 741, 311.5), 1.9), ((9, 697, 313), (9, 698, 320.5), 2.1), ((3.2, 696, 313), (3.2, 697, 320.5), 2.1)):
        spike(MO, P(s * a[0], *a[1:]), P(s * b[0], *b[1:]), w * K, w * K, FR, TOOTH)
    for a, b, w in (((12.5, 703, 327), (12.5, 702, 318.5), 2), ((6, 702, 327), (6, 701, 320), 1.8), ((24, 721, 322), (24, 721, 315), 1.9), ((32, 744, 314), (32, 744, 307), 1.9)):
        spike(JW, P(s * a[0], *a[1:]), P(s * b[0], *b[1:]), w * K, w * K, FR, TOOTH)

# ---------------------------------------------------------------- eyes: amber almond with a slit, deep under the brow
LD = Part('Eyelids', 'Facial_Structure', HO, 'Head')
EYE = ((-10.5, -6.0), (-6.5, .2), (0, 4.0), (6.5, 7.0), (10.5, 7.6), (9, 1.6), (4.5, -3.2), (-3, -6.2))      # (outwards, up): low sharp corner by the nose
for s, side in SIDES:
    EY = Part('Eye_' + side, 'Eye_' + side, P(s * 34, 757, 270), 'Head')
    d = V((s * .64, -.76, .08)).normalized()
    c, _ = ray(HD, P(s * 31, 753, 271.5) + d * 2, -d)
    c = c + d * .05
    out = lambda k, u=0, v=0: [((x * k + u) * K * s, (y * k + v) * K) for x, y in EYE][::s]
    flatdisc(EY, c, d, out(1.34), .010, .25, ('shade', 0))
    flatdisc(EY, c, d, out(1.05), .026, .12, ('eye', 0), dome=.004)
    flatdisc(EY, c, d, out(.86), .036, .08, ('eye', 1), dome=.006)
    flatdisc(EY, c, d, out(.60, .3, .2), .048, .06, ('eye', 2), dome=.004)
    flatdisc(EY, c, d, [(x * K * s, y * K) for x, y in ((.2, 4.8), (1.7, .4), (.2, -4.8), (-1.3, .4))][::-s], .060, .05, ('pupil', 1))
    flatdisc(EY, c, d, [((x * 1.1 - 3.2) * K * s, (y * 1.1 + 1.2) * K) for x, y in ((-1, 0), (0, 1), (1, 0), (0, -1))][::-s], .060, .03, ('eye', 3))
    flatdisc(LD, c, d, out(1.2), .078, .02, FACET, dome=.02)
    for q in (((-13, -6.6), (-4, -5.0), (-4, -7.6)), ((-4, -5.0), (5, -1.0), (5.4, -3.8), (-4, -7.6)), ((5, -1.0), (13, 7.0), (5.4, -3.8))):      # line of the closed eye
        flatdisc(LD, c, d, [(x * K * s, y * K) for x, y in q][::-s], .112, .05, ('shade', 0))

# ================================================================ beard and whiskers: tendrils that hang from the jaw
TS = ((0, .8), (.14, 1), (.29, .98), (.44, .88), (.59, .72), (.73, .52), (.87, .29), (1, .03))
STRAND = lambda i, c, n: ('beard', (2, 1, 0, 0, 1, 3)[i % 6] if i < 42 else 1)      # light in front, dark behind


def tendril(name, pts, w, parent='Jaw', s=1, up=None):
    q = Part(name, 'Beard_Tendrils', P(s * pts[0][0], *pts[0][1:]), parent)
    strand(q, [P(s * a, b, c) for a, b, c in pts], w * K, w * .85 * K, STRAND, up or V((s * .5, -.85, 0)), TS)


tendril('Beard_Center', ((0, 717, 332), (1, 724, 364), (-6, 720, 392), (4, 717, 418), (-2, 725, 449)), 11, up=FR)
for s, side in SIDES:
    for i, (w, *pts) in enumerate(((6.3, (13, 710, 333), (18, 713, 358), (18, 710, 374), (23, 711, 392)), (7, (15, 730, 335), (15, 740, 368), (20, 735, 398), (16, 739, 424)), (8.8, (34, 772, 320), (43, 792, 346), (45, 790, 368), (49, 780, 393), (46, 791, 423)), (7.5, (28, 766, 324), (32, 777, 350), (32, 767, 384), (29, 775, 415)),
                                   (7.2, (42, 796, 316), (52, 810, 344), (54, 804, 364), (64, 817, 386)), (6, (44, 806, 312), (55, 823, 336), (56, 820, 350), (62, 826, 364)), (5.8, (44, 814, 306), (53, 827, 328), (60, 836, 337), (67, 847, 337)), (5.2, (34, 754, 324), (39, 766, 346), (37, 761, 358), (40, 766, 372)), (4, (24, 745, 330), (27, 751, 344), (27, 755, 354)))):
        tendril('Beard_%s_%d' % (side, i + 1), pts, w, s=s)
    tendril('Whisker_' + side, ((20, 722, 303), (36, 730, 311), (41, 742, 338), (39, 744, 364), (42, 757, 394)), 5.4, 'Head', s, V((s, -.2, 0)))

for n in [n for n, p in PARTS.items() if not p.f]:
    del PARTS[n]
HIDE = ['Eyelids']                                           # closed only when it blinks
result = build(HIDE)
for s0, s1, name, *_ in SEG:                                # rest direction of each piece, for the animations
    o, c = bpy.data.objects[name], not name.startswith('Neck')
    o['end'] = tuple(fr(s1 if c else s0)[0])
    o['back'] = tuple(fr((s0 + s1) / 2)[2])
    o['thick'] = fr(s1)[4]
