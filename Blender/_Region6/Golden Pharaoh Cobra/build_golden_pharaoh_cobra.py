"""Builds the Golden Pharaoh Cobra: a coiled body of overlapping scales, a raised S neck with pale belly plates, a striped hood in two halves and a plated head.
1 unit = 1 stud, faces -Y, +X is the creature's left. P(dx, sx, gy): pixels of the reference: dx from the middle of the FRONT view, sx across the SIDE view (front to back), gy down.
The body is one line from the head to the tail, cut in a chain of rigid pieces: Raised_Neck_1 (at the ground) to 5 (at the head), and Body_Coil_01 to 28 (to the tail): short ones, so the coil can open into a moving snake. Each keeps its rest direction in the properties end and back.
The fangs rest folded against the roof of the mouth, like a viper's, and the tongue rests inside the head.
Hood_Left and Hood_Right turn on the spine, so the hood can open and close."""
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = globals().get('OUT_DIR', BL + r"\_Region6\Golden Pharaoh Cobra"), 'Golden_Pharaoh_Cobra', 'GPC_', 'Golden_Pharaoh_Cobra_Root'
PAL = {
    'gold':   ('8f5f18', 'b98528', 'd8a43c', 'eec262'),
    'old':    ('7d5014', '9f701e', 'bf8c2e', 'd9a848'),
    'light':  ('bd8a2a', 'd9a842', 'eac060', 'f6d684'),
    'shade':  ('3e240a', '543411', '6e4717', '8a5c1e'),
    'belly':  ('b3915a', 'd0b27c', 'e6cd9a', 'f5e4bc'),
    'navy':   ('0f172e', '182441', '223258', '324874'),
    'hood':   ('a26c1c', 'c8912e', 'e4b248', 'f6cf74'),
    'eye':    ('d9560a', 'f98a14', 'ffb83c', 'ffe79a'),
    'pupil':  ('140803', '1c0d05', '2a1508', '3a2010'),
    'mouth':  ('241206', '351c0a', '48280f', '5c3614'),
    'flesh':  ('5a1618', '84262a', 'a83c3c', 'c85a54'),
}
MATERIAL = {'gold': 'GPC_Main_Golden_Scales', 'old': 'GPC_Secondary_Gold', 'light': 'GPC_Scale_Highlights', 'shade': 'GPC_Scale_Shadows', 'belly': 'GPC_Belly_Plates', 'navy': 'GPC_Hood_Stripes',
            'hood': 'GPC_Hood_Base', 'eye': 'GPC_Eyes', 'pupil': 'GPC_Pupils', 'mouth': 'GPC_Mouth_Details', 'flesh': 'GPC_Mouth_Inside'}
GLOW = {'eye': .7}
GRAD = {}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
exec(open(BL + r"\_Kit\shapes_kit.py", encoding="utf-8").read())
K = .0135
SIDES = ((-1, 'Right'), (1, 'Left'))


def P(dx, sx, gy):
    return V((dx * K, (sx - 852) * K, (667 - gy) * K))


GOLD, OLD, LIGHT, SHADE = tone('gold', 0, 3, 1.6, 1.0, .35), tone('old', 0, 3, 1.6, 1.0, .35), tone('light', 0, 3, 1.4, 1.1, .3), ('shade', 1)
BEL, HOOD, NAVY = tone('belly', 0, 3, 1.9, .9, .25), tone('hood', 0, 3, 1.7, 1.0, .35), tone('navy', 0, 3, 1.5, .9, .35)

# ================================================================ rows of the hood
#        edge height, half width, height of the middle, navy band below this row
ROW = [(193, 47, 182, 0), (202, 72, 190, 0), (222, 97, 222, 1), (235, 105, 243, 0), (250, 113, 259, 1), (268, 118, 278, 0), (285, 120, 296, 1), (303, 118, 314, 0), (318, 114, 330, 1), (336, 107, 348, 0), (351, 100, 363, 1), (367, 91, 380, 0), (382, 82, 395, 1), (396, 74, 409, 0), (408, 66, 421, 1), (420, 59, 432, 0),
       (442, 49, 451, 0), (468, 42, 474, 0)]

# ================================================================ the line of the body: (place, half thickness, half width, belly direction, half angle of the belly)
DN, FR = V((0, 0, -1)), V((0, -1, 0))
LINE = [((0, 822, 222), 24, 34, DN * .9 + FR * .4, 66), ((0, 846, 240), 27, 37, DN * .6 + FR * .8, 66), ((0, 862, 272), 29, 39, FR + DN * .15, 66), ((0, 866, 312), 29, 39, FR, 66), ((0, 853, 355), 30, 39, FR + V((0, 0, .25)), 66), ((0, 831, 394), 32, 39, FR + V((0, 0, .5)), 66),
        ((0, 805, 435), 35, 40, FR + V((0, 0, .5)), 66), ((0, 785, 478), 37, 41, FR + V((0, 0, .25)), 65), ((0, 780, 520), 37, 41, FR, 64), ((-2, 790, 562), 38, 41, FR + DN * .35, 62), ((-7, 818, 593), 38, 41, FR * .7 + DN * .8, 58), ((-10, 858, 602), 38, 40, DN, 52), ((6, 898, 604), 38, 39, DN, 48)]
for ph, r, z, h in ((156, 78, 62, 38), (130, 85, 55, 39), (100, 91, 46, 40), (65, 94, 41, 41), (30, 94, 40, 40.5), (0, 94, 40, 40.5), (-35, 94, 40, 40.5), (-70, 95, 40, 40.5), (-105, 96, 40, 40), (-140, 98, 39.5, 39.5), (-172, 104, 38, 38), (-200, 114, 34, 34), (-226, 126, 29.5, 29.5),
                    (-252, 137, 25, 25), (-278, 143, 20.5, 20.5), (-302, 146, 16, 16), (-324, 149, 11.5, 11.5), (-342, 156, 7.5, 7), (-354, 164, 4, 3)):
    a = rad(ph)
    LINE.append(((r * sin(a), 852 - r * cos(a), 667 - z - 4), h, h, DN * .85 + V((sin(a), -cos(a), 0)) * .62, 44))
L_ = [P(*q[0]) for q in LINE]
SM = smooth(L_, 10)
ACC = [0.]
for a, b in zip(SM, SM[1:]):
    ACC.append(ACC[-1] + (b - a).length)
AT = [ACC[i * 10] for i in range(len(LINE))]                 # length along the line at each given point


def fr(s):
    """point, direction (to the tail), back, side, half thickness, half width, half angle of the belly at s"""
    s = max(0, min(ACC[-1] - 1e-4, s))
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


S_HOOD, S_BASE = AT[6] - .10, AT[9]                          # the hood ends; the neck meets the coil
cutN = [AT[0], AT[2], AT[4], AT[6], AT[7] + .25, S_BASE]
cutC = [S_BASE + (ACC[-1] - S_BASE) * i / 28 for i in range(29)]
EMPTIES.append(('Anim_Corpo', P(0, 852, 600), ROOT))
SEG = []
for i in range(5):                                          # neck: 1 at the ground, 5 at the head
    SEG.append([cutN[i], cutN[i + 1], 'Raised_Neck_%d' % (5 - i), 'Raised_Neck', cutN[i + 1], 'Raised_Neck_%d' % (4 - i) if i < 4 else 'Anim_Corpo', 'Neck_%d' % (5 - i)])
for i in range(28):
    SEG.append([cutC[i], cutC[i + 1], 'Body_Coil_%02d' % (i + 1), 'Body_Coil', cutC[i], 'Body_Coil_%02d' % i if i else 'Anim_Corpo', 'Coil_%02d' % (i + 1)])
BODY, SCALE, BELLY = [], [], []
ROWS_S, x_ = [], 0.
for q in ROW:                                               # where the neck passes the height of each row
    while x_ < S_BASE and (667 - fr(x_)[0].z / K) < q[0] * .5 + q[2] * .5:
        x_ += .01
    ROWS_S.append(x_)
for s0, s1, name, grp, sp, par, tag in SEG:
    o = fr(sp)[0]
    q = Part(name, grp, o, par)
    BODY.append(q)
    SCALE.append(Part('Scales_' + tag, 'Scale_Details', o, name))
    BELLY.append(Part('Belly_' + tag, 'Belly_Plates', o, name))
    m = max(2, int((s1 - s0) / .30))
    a, b = max(0, s0 - .10), min(ACC[-1], s1 + .10)
    if s0 >= cutN[3] - .01:
        loft(q, [ring(a + (b - a) * i / m, 14, -.03) for i in range(m + 1)], ('old', 0))
    else:                                                   # inside the hood: the stripes go on to the belly
        cs_ = [a] + [x for x in ROWS_S if a + .02 < x < b - .02] + [b]

        def nc(i, c, n, cs_=cs_):
            if i >= (len(cs_) - 1) * 14:
                return 'old', 0
            j = i // 14
            m_ = (cs_[j] + cs_[j + 1]) / 2
            k = max([x for x in range(len(ROW)) if ROWS_S[x] <= m_] or [0])
            return (NAVY if ROW[k][3] else tone('hood', 0, 3, 1.25, .7, .3))(i, c, n)
        loft(q, [ring(x) for x in cs_], nc)


def ball(part, s, k, col):
    """round end inside a joint, so that a bend never opens a gap"""
    c, d, b, e, h, w, _ = fr(s)
    rows = [[c + d * sin(rad(p)) * h * k + (b * cos(2 * pi * j / 10) * h + e * sin(2 * pi * j / 10) * w) * k * cos(rad(p)) for j in range(10)] for p in (-72, -40, 0, 40, 72)]
    loft(part, rows, lambda i, q, n: ('belly', 1) if n.dot(b) < -.45 else col(i, q, n))


for i, (s0, s1, name, grp, sp, par, tag) in enumerate(SEG):
    ball(BODY[i], sp, .97, tone('hood', 0, 2, 1.0, .6, .2) if i < 3 else tone('old', 0, 1, .6, .7, .2))
which = lambda s: max(0, min(len(SEG) - 1, next((i for i, g in enumerate(SEG) if s < g[1]), len(SEG) - 1)))

# ================================================================ scales: rows of diamonds, each with a ridge, its tip raised over the next ones
s, odd, NC = S_HOOD - .12, 0, 8
while s < ACC[-1] - .06:
    r = fr(s)[4]
    st = max(.075, .46 * r)
    B = fr(s)[6]
    span = 180 - B + 2
    da = 2 * span / NC
    q = SCALE[which(s + st * .6)]
    lf = min(.05, .10 * r)
    for k in range(NC + (1 if odd else 0)):
        a = -span + da * (k + (0 if odd else .5))
        z = random.Random(int(s * 1000) * 31 + k)
        lim = 180 - B + 4
        cl = lambda x: max(-lim, min(lim, x))
        if abs(a) > lim + da * .3:
            continue
        e_ = .25 if abs(a) > lim - da * .3 else 1
        H, L, R_, T, C = skin(s + .04 * st, cl(a)), skin(s + st, cl(a - da * .465), lf * .35 * e_), skin(s + st, cl(a + da * .465), lf * .35 * e_), skin(s + 1.93 * st, cl(a), lf * e_), skin(s + 1.05 * st, cl(a), lf * 1.25 * e_)
        L0, R0, T0 = skin(s + st, cl(a - da * .5), -.04), skin(s + st, cl(a + da * .5), -.04), skin(s + 1.98 * st, cl(a), -.04)
        nn = (R_ - L).cross(T - H).normalized()
        out = (C - fr(s + st)[0]).normalized()
        up = out.z
        base = 1.35 + .85 * up + z.uniform(-.35, .35)
        fam = 'old' if z.random() < .34 else 'light' if z.random() < .06 else 'gold'
        c = lambda x: (fam, max(0, min(3, int(round(base + x)))))
        vs = [H, L, R_, T, C, L0, R0, T0]
        fs = [[0, 1, 4], [0, 4, 2], [1, 3, 4], [4, 3, 2], [1, 5, 7, 3], [3, 7, 6, 2]]
        cs = [c(.35), c(.0), c(-.05), c(-.55), ('old', 0), ('shade', 3)]
        if (L - H).cross(C - H).dot(out) < 0:
            fs = [f[::-1] for f in fs]
        q.raw(vs, fs, cs)
    s += st
    odd ^= 1

# ================================================================ belly plates: wide, each one over the next, a little pointed towards the tail
s, NB = AT[1] - .02, 6
while s < ACC[-1] - .16:
    c, d, b, e, h, w, B = fr(s)
    st = max(.13, .52 * h)
    q = BELLY[which(s + st * .5)]
    lf, top, bot, tb, bb = min(.06, .13 * h), [], [], [], []
    e1 = min(ACC[-1] - .02, s + st * .93)
    for k in range(NB + 1):
        u = -1 + 2 * k / NB
        a = 180 + u * B
        v = .16 * st * (1 - abs(u))
        top.append(skin(s + v, a, lf * .45))
        bot.append(skin(e1 + v, a, lf))
        tb.append(skin(s + v, a, -.05))
        bb.append(skin(e1 + v, a, -.05))
    m = NB + 1
    vs, z = top + bot + tb + bb, random.Random(int(s * 997))
    fs = [[k, k + 1, m + k + 1, m + k] for k in range(NB)] + [[m + k, m + k + 1, 3 * m + k + 1, 3 * m + k] for k in range(NB)] + [[2 * m + k, 2 * m + k + 1, k + 1, k] for k in range(NB)] + [[0, m, 3 * m, 2 * m], [m - 1, 2 * m - 1, 4 * m - 1, 3 * m - 1], list(range(2 * m, 3 * m)) + list(range(4 * m - 1, 3 * m - 1, -1))]
    j = z.uniform(-.25, .25)

    def pc(i, c_, n, j=j):
        if i < NB:
            return 'belly', max(0, min(3, int(round((1.5, 2.05, 2.55, 2.45, 1.95, 1.4)[i] + .5 * n.z + j))))
        return 'shade', 3
    q.solid(vs, fs[:-1] + [fs[-1]], pc)
    s += st


# ================================================================ plates
def plate(part, pts, out, col, gap=1.0, lift=1.6, drop=1.5):
    """flat stone cut to a polygon: slanted sides and a dark joint of gap pixels around it"""
    pts = [V(p) for p in pts]
    m = sum(pts, V()) / len(pts)
    n = sum(((pts[i] - m).cross(pts[(i + 1) % len(pts)] - m) for i in range(len(pts))), V())
    n.normalize()
    if n.dot(V(out)) < 0:
        n, pts = -n, pts[::-1]
    N = len(pts)
    inn = lambda g: [p + (m - p).normalized() * min(g * K, (m - p).length * .5) for p in pts]
    a, b = [p - n * drop * K for p in inn(gap * .5)], [p + n * lift * K for p in inn(gap + 1.1)]
    vs = a + b + [m + n * (lift + .5) * K]
    c = col(0, m, n)
    fs, cs = [], []
    for i in range(N):
        j = (i + 1) % N
        fs.append([i, j, N + j, N + i])
        cs.append((c[0], max(0, c[1] - 1)))
        fs.append([N + i, N + j, 2 * N])
        q = (b[j] - b[i]).cross(vs[2 * N] - b[i]).normalized()
        cs.append(col(0, m, q))
    part.raw(vs, fs, cs)


def tiles(part, rows, colour, mid, **k):
    """dark core with one plate on each cell. rows: rings of points; colour(i, j) -> colour function, or None for no plate"""
    n = len(rows[0])
    loft(part, rows, ('shade', 1))
    for i in range(len(rows) - 1):
        for j in range(n):
            q = [rows[i][j], rows[i][(j + 1) % n], rows[i + 1][(j + 1) % n], rows[i + 1][j]]
            c = colour(i, j)
            if c:
                plate(part, q, sum(q, V()) / 4 - mid(i), c, **k)


# ================================================================ head
HO = P(0, 838, 226)
HD = Part('Head', 'Head', HO, 'Raised_Neck_5')
UP_ = [(724, 229, (9, 230), (14, 235), (15, 243), (12, 249.5)), (737, 221, (13, 222), (22, 229), (27, 240), (24, 251)), (753, 211, (15, 211), (28, 215), (36, 235), (33, 249.5)), (774, 199, (18, 197), (42, 203), (48, 227), (44, 247.5)),
       (797, 187, (22, 186), (48, 196), (53, 220), (49, 240)), (822, 181, (24, 181.5), (48, 195), (52, 215), (47, 230)), (848, 183, (23, 185), (43, 199), (46, 215), (42, 227)), (872, 195, (16, 198), (32, 210), (35, 222), (30, 231))]
rows = []
for sx, t0, *h in UP_:
    half = [P(a, sx, b) for a, b in h]
    rows.append([P(0, sx, t0)] + half + [V((-p.x, p.y, p.z)) for p in half[::-1]])


def hcol(i, j):
    j = min(j, 8 - j)                                       # 0 top, 1 upper side, 2 cheek, 3 lip, 4 under the lip
    if j == 4:
        return None
    if j == 0 and i >= 3:
        return NAVY
    if j == 2 and i == 2:
        return None                                         # the eye goes here
    return LIGHT if j < 2 and i < 5 or (j == 2 and i == 3) else HOOD


tiles(HD, rows, hcol, lambda i: P(0, (UP_[i][0] + UP_[i + 1][0]) / 2 + (6 if i == 0 else 0), (241, 238, 228, 222, 215, 210, 212)[i]), gap=.7, lift=1.4)
r0 = rows[0]
plate(HD, [r0[0], r0[1], r0[2], r0[3], r0[4], r0[5], r0[6], r0[7], r0[8]], (0, -1, 0), HOOD, .7, 1.6)
for s, side in SIDES:
    m = lambda *q: [P(s * a, b, c) for a, b, c in q]
    hull(HD, m((8, 749, 208), (18, 743, 215), (24, 743, 221), (33, 752, 219.5), (50, 775, 211.5), (57, 799, 203), (55, 803, 197), (43, 789, 191), (25, 767, 198), (30, 754, 210), (52, 786, 200), (44, 778, 208)), tone('light', 0, 3, .7, 1.8, .2), 2)      # heavy brow over the eye
    hull(HD, m((26, 748, 230), (38, 758, 234), (48, 776, 230), (54, 792, 220), (50, 776, 236), (38, 756, 240), (28, 746, 237), (50, 788, 230)), HOOD, 2)      # cheek under the eye
    c, n = ray(HD, P(s * 13.5, 690, 237.5), (0, 1, 0))
    disc(HD, c + n * .008, n, 2.1 * K, 3.2 * K, ('mouth', 0), .02, n=6)

# ---------------------------------------------------------------- mouth: closed, a dark line between the lips and the pale jaw
MO = Part('Mouth_Line', 'Mouth', P(0, 830, 236), 'Head')
JW = Part('Jaw', 'Mouth', P(0, 832, 236), 'Head')
LIP = [(728, 10.5, 250), (737, 23, 251.5), (753, 32, 250), (774, 43, 248), (797, 48, 240.5), (822, 46.5, 230.5), (846, 41, 228)]
loft(MO, [[P(-w + .4, sx, y - 2), P(w - .4, sx, y - 2), P(w - .4, sx, y + 2.6), P(-w + .4, sx, y + 2.6)] for sx, w, y in LIP], ('mouth', 1))
JR = [(729, (10, 252), (9, 254.5), (5, 256.5)), (738, (22, 253.5), (20, 257), (11, 261)), (753, (31, 252), (28, 257.5), (16, 263.5)), (774, (42, 250), (38, 256), (21, 263.5)), (797, (47, 242.5), (43, 253), (25, 262)), (822, (45.5, 232.5), (43, 248), (27, 261)), (846, (40, 230), (38, 246), (26, 259))]
rows = []
for sx, *h in JR:
    half = [P(a, sx, b) for a, b in h]
    rows.append(half + [P(0, sx, h[2][1] + 1)] + [V((-p.x, p.y, p.z)) for p in half[::-1]])
tiles(JW, rows, lambda i, j: None if j == 6 else BEL, lambda i: P(0, (JR[i][0] + JR[i + 1][0]) / 2, 236), gap=.6, lift=1.2)
plate(JW, rows[0], (0, -1, 0), BEL, .6, 1.2)

slab = lambda part, rows, a, b, col: loft(part, [[P(-w, sx, y + a), P(w, sx, y + a), P(w, sx, y + b), P(-w, sx, y + b)] for sx, w, y in rows], col)
slab(MO, [(sx, w - 5, y) for sx, w, y in LIP[1:]], 0, 3.1, ('flesh', 1))          # roof of the mouth
slab(JW, [(sx, w - 7, y) for sx, w, y in LIP[1:]], 1.4, 5, ('flesh', 2))          # floor of the mouth
for s, side in SIDES:
    FG = Part('Fang_' + side, 'Mouth', P(s * 15, 744, 250.5), 'Head')
    spike(FG, P(s * 15, 743, 250.8), P(s * 14, 767, 248.5), 2.9 * K, ('belly', 3), n=5) if False else loft(FG, [[P(s * 15 + q * a, sx, y + q * b) for a, b in ((-1, -1), (1, -1), (1.3, .3), (0, 1.2), (-1.3, .3))] for sx, y, q in ((741, 250.6, 2.0), (749, 251, 2.0), (759, 250.4, 1.3), (768, 248.6, .3))], ('belly', 3))
TG = Part('Tongue', 'Mouth', P(0, 770, 251), 'Head')
loft(TG, [[P(-w, sx, 250.3), P(w, sx, 250.3), P(w, sx, 252), P(-w, sx, 252)] for sx, w in ((790, 3), (752, 2.6), (749, 3.2))], ('flesh', 1))
for s in (-1, 1):
    loft(TG, [[P(s * c - w, sx, 250.4), P(s * c + w, sx, 250.4), P(s * c + w, sx, 251.8), P(s * c - w, sx, 251.8)] for sx, c, w in ((750, 1.6, 1.5), (742, 3.8, 1.2), (734, 7, .3))], ('flesh', 1))

# ---------------------------------------------------------------- eyes: amber almond with a slit, under the brow
EYE = ((-10.5, -4.5), (-6, 1.5), (0, 5.2), (6.5, 6.6), (10, 4), (9, -1), (4.5, -5), (-3, -6.6))      # (outwards, up): low sharp corner by the snout
LD = Part('Eyelids', 'Head', HO, 'Head')
for s, side in SIDES:
    EY = Part('Eye_' + side, 'Eye_' + side, P(s * 38, 764, 221), 'Head')
    q = [P(s * x, y, z) for x, y, z in ((28, 753, 215), (42, 774, 203), (48, 774, 227), (36, 753, 235))]
    d = (q[2] - q[0]).cross(q[3] - q[1]).normalized()
    d = (d if d.x * s > 0 else -d)
    d = (d + V((0, -.10, .02))).normalized()
    c = sum(q, V()) / 4 + d * .012 + V((0, 0, -.015))
    k_ = 1.12
    out = lambda k, u=0, v=0: [((x * k + u) * k_ * K * s, (y * k + v) * k_ * K) for x, y in EYE][::s]
    flatdisc(EY, c, d, out(1.20), .010, .16, ('shade', 0), dome=.0)
    flatdisc(EY, c, d, out(1.0), .026, .12, ('eye', 0), dome=.004)
    flatdisc(EY, c, d, out(.84), .036, .08, ('eye', 1), dome=.006)
    flatdisc(EY, c, d, out(.56, .3, .2), .048, .06, ('eye', 2), dome=.004)
    slit = [(.4, 5.4), (2.0, .8), (.4, -5.2), (-1.2, .8)]
    flatdisc(EY, c, d, [(x * k_ * K * s, y * k_ * K) for x, y in slit][::-s], .060, .05, ('pupil', 1), dome=.0)
    flatdisc(EY, c, d, [((x * 1.2 - 3.3) * K * s, (y * 1.2 + 2.0) * K) for x, y in ((-1, 0), (0, 1), (1, 0), (0, -1))][::-s], .060, .03, ('eye', 3))
    flatdisc(LD, c, d, out(1.14), .078, .02, HOOD, dome=.02)

# ---------------------------------------------------------------- the small cobra of the crown
UR = Part('Uraeus', 'Head', P(0, 756, 209), 'Head')
sec = lambda sx, gy, w, t, tx, ty: [P(a * w, sx + tx * b * t, gy + ty * b * t) for a, b in ((-.62, -1), (.62, -1), (1, 0), (.62, 1), (-.62, 1), (-1, 0))]
loft(UR, [sec(753, 212, 8, 4, 1, .2), sec(756, 199, 9.5, 4, 1, .25), sec(764, 189, 14, 4, .9, .5), sec(766, 181, 13, 4, 1, -.2), sec(761, 176, 8, 3.6, .5, -.9)], HOOD)
loft(UR, [sec(764, 178, 8, 3.8, .2, -1), sec(757, 177.5, 8.5, 4, 0, -1), sec(750, 180, 6.5, 3.6, -.1, -1), sec(745.5, 182.5, 3.5, 2.2, -.2, -1)], LIGHT)
for i, (sx, gy, w) in enumerate(((749.6, 207.5, 4.6), (751, 201, 5), (754.6, 194.5, 5.6), (759, 188.5, 6))):      # its own belly
    plate(UR, [P(-w, sx, gy + 2.8), P(w, sx, gy + 2.8), P(w, sx + 1.8, gy - 2.8), P(-w, sx + 1.8, gy - 2.8)], (0, -1, .3), BEL, .4, 1.0, 2)
for s in (-1, 1):
    disc(UR, P(s * 6.2, 752, 179.5), (s, -.35, .2), 1.3 * K, 1.3 * K, ('eye', 0), .03, n=6)

# ================================================================ hood: two halves that turn on the spine
bx = lambda g: float(np.interp(g, (181, 188, 204, 233, 257, 283, 310, 340, 370, 400, 430, 463, 480), (835, 864, 889, 910, 920, 924, 922, 914, 902, 884, 859, 834, 824)))
ex = lambda g: float(np.interp(g, (193, 203, 222, 245, 270, 290, 320, 355, 395, 430, 468), (818, 842, 866, 884, 892, 893, 887, 873, 848, 822, 800)))
US = (0, .15, .34, .62, .96)
for s, side in SIDES:
    HB = Part('Hood_' + side, 'Hood', P(0, 893, 300), 'Raised_Neck_4')
    ST = Part('Hood_Stripes_' + side, 'Hood_Stripes', HB.origin, HB.name)
    G = []
    for r_, (ge, w, gm, _) in enumerate(ROW):
        row = []
        for j, u in enumerate(US):
            g = gm + (ge - gm) * min(1, u / .96) ** .8 + (0, -8, -4, 0, 0)[j] * (1 if 2 <= r_ <= 15 else .3)
            q = u ** 1.7
            row.append((s * w * u, bx(g) * (1 - q) + ex(ge) * q + (2.5 if j == 0 else 0), g))
        G.append(row)
    for r_ in range(len(ROW) - 1):
        navy = ROW[r_][3]
        part, col = (ST, 'navy') if navy else (HB, 'hood')
        for j in range(len(US) - 1):
            q = [G[r_][j], G[r_][j + 1], G[r_ + 1][j + 1], G[r_ + 1][j]]
            z = random.Random(r_ * 91 + j)
            for lay in (0, 1):                              # 0 = the back, 1 = the inside that faces the front
                off = -9 if lay else 0
                v = [P(a, b + off, c) for a, b, c in q]
                tri = ((0, 1, 2), (0, 2, 3)) if (r_ + j) % 2 else ((0, 1, 3), (1, 2, 3))
                fs, cs = [], []
                for t in tri:
                    n = (v[t[1]] - v[t[0]]).cross(v[t[2]] - v[t[0]]).normalized()
                    if (n.y > 0) == bool(lay):
                        t, n = t[::-1], -n
                    fs.append(list(t))
                    base = (1.55 if lay else 1.75) + .7 * n.z + z.uniform(-.55, .55) - (.35 if lay and j < 2 else 0)
                    cs.append((col, max(0, min(3, int(round(base))))))
                part.raw(v, fs, cs)
    for r_, pr in ((0, 1), (len(ROW) - 1, 0)):              # closes the top and the bottom of the sheet
        for j in range(len(US) - 1):
            a, b = G[r_][j], G[r_][j + 1]
            v = [P(*a), P(*b), P(b[0], b[1] - 9, b[2]), P(a[0], a[1] - 9, a[2])]
            n = (v[1] - v[0]).cross(v[2] - v[0])
            f = [0, 1, 2, 3] if (n.z > 0) == bool(pr) else [3, 2, 1, 0]
            HB.raw(v, [f], [('hood', 2 if pr else 0)])
    RM = [0, 1, 2, 4, 6, 7, 9, 11, 13, 15, 16, 17]         # thick rim, in cut blocks; one block follows the navy band
    for a, b in zip(RM, RM[1:]):
        pts = []
        for r_, sg in ((a, 1), (b, -1)):
            ge, w, _, _ = ROW[r_]
            ga = ROW[b][0] - ROW[a][0]
            g, x = ge + sg * .3, ex(ge)
            k = .8 if r_ == 17 else 1
            for u, off in ((w - 11 * k, 3), (w + 1.5 * k, 3.5), (w + 4.5 * k, -3), (w + 1 * k, -10), (w - 7 * k, -13.5 * k), (w - 12 * k, -11 * k)):
                pts.append(P(s * u, x + off, g))
        band = (a, b) == (6, 7)
        hull(ST if band else HB, pts, NAVY if band else tone('hood', 1, 3, 2.1, .9, .2), 2)
for n in [n for n, p in PARTS.items() if not p.f]:           # no scales under the hood
    del PARTS[n]
HIDE = ['Eyelids']
result = build(HIDE)
for s0, s1, name, *_ in SEG:                                # rest direction of each piece, for the animations
    o, c = bpy.data.objects[name], name.startswith('Body')
    o['end'] = tuple(fr(s1 if c else s0)[0])
    o['back'] = tuple(fr((s0 + s1) / 2)[2])
    o['thick'] = fr(s1)[4]
for m in bpy.data.materials:                                # matte: the gold comes from the colours, not from reflections
    if m.name.startswith(PRE):
        for n in m.node_tree.nodes:
            if n.type == 'BSDF_PRINCIPLED':
                n.inputs['Metallic'].default_value, n.inputs['Roughness'].default_value = 0, .62
