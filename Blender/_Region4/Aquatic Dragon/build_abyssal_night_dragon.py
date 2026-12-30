"""Builds the Abyssal Night Dragon (Aquatic Dragon). 1 unit = 1 stud, faces -Y, +X is the right side of the front view.
Q(x, y, z): pixels of the reference: x from the middle, y from the middle of the body (front is negative), z up from the ground."""
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = BL + r"\_Region4\Aquatic Dragon", 'Abyssal_Night_Dragon', 'AN_', 'Abyssal_Dragon_Root'
PAL = {
    'navy':   ('0a1028', '111a3e', '1a2454', '293670'),
    'scale':  ('10173a', '1a2450', '263268', '384886'),
    'belly':  ('180f3a', '24174e', '312264', '41307e'),
    'claw':   ('1b57b4', '2c84ea', '5cb6ff', 'b0e4ff'),
    'glow':   ('1c8cff', '2cc8ff', '6cecff', 'e8ffff'),
    'mouth':  ('160a30', '26124a', '3c1e68', '5a3490'),
    'tooth':  ('9cc4e8', 'c4e2f8', 'e2f4ff', 'ffffff'),
    'bubble': ('4a9ce0', '7cc6f4', 'b0e4ff', 'eefbff'),
}
MATERIAL = {'navy': 'AN_Main_Body', 'scale': 'AN_Secondary_Scales', 'belly': 'AN_Belly', 'claw': 'AN_Claws', 'glow': 'AN_Glow_Markings', 'mouth': 'AN_Mouth', 'tooth': 'AN_Teeth', 'bubble': 'AN_Bubbles'}
GLOW = {'glow': .95, 'claw': .25, 'bubble': .35}
GRAD = {'fin':  ('AN_Violet_Fins', [(0, '2a1460'), (.35, '4c2690'), (.64, '6c38b0'), (.80, '4a78ea'), (1, '66d0ff')], (.62, 1.25)),
        'wave': ('AN_Energy', [(0, '1a3ec0'), (.45, '1f9cff'), (.8, '5ce6ff'), (1, 'e8ffff')], (-.6, .8))}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
exec(open(BL + r"\_Kit\shapes_kit.py", encoding="utf-8").read())
K = .0158


def Q(x, y, z):
    return V((x * K, y * K, z * K))


def px(*rows):
    return [(x, h * K, w * K) for x, h, w in rows]


NAVY, SCA, BEL, CLAW = tone('navy', 0, 3, 1.4, 1.2, .35), tone('scale', 0, 3, 1.6, 1.1, .3), tone('belly', 0, 3, 1.6, 1.0, .3), tone('claw', 0, 3, 1.6, 1.2, .2)
GL = ('glow', 1)
EMPTIES.append(('Anim_Corpo', Q(0, 25, 150), ROOT))


def spots_on(part, skin, places, up=None):
    """glowing marks: (place along the skin, degrees, length, width)"""
    for x, a, l, w in places:
        p, n, t = skin.at(x, a)
        disc(part, p + n * .025, n, w * K, l * K, GL, .07, t, 6)


# ================================================================ body: three pieces, so it can swim like a snake
TC = Curve([Q(0, -72, 146), Q(0, -40, 160), Q(0, 20, 172), Q(0, 85, 168), Q(0, 142, 150)])
TR = px((0, 34, 36), (.13, 52, 54), (.34, 49, 50), (.6, 43, 43), (.82, 41, 42), (1, 29, 28))
CUT = (0, .40, .68, 1)
(S1, S2, S3), SK = chain(('Spine_01', 'Spine_02', 'Spine_03'), 'Body', TC, TR, CUT, NAVY, 'Anim_Corpo', 11, 1., 3, .03)
PIECE = lambda x: S1 if x < CUT[1] else S2 if x < CUT[2] else S3
for i in range(8):
    x = -.02 + i * .118
    shell(PIECE(x + .03), SK, x, x + .16, 180 - 46, 180 + 46, .01, .06, BEL, 5, .06, .03)
for s in (-1, 1):                                          # big scales on the flanks
    for j, (x, a) in enumerate(((.22, 48), (.34, 72), (.46, 46), (.56, 78), (.66, 48), (.78, 70), (.88, 44))):
        plates(PIECE(x), SK, [(x, s * a)], .62, .24, .06, SCA, .14, .02)
    for x, l, w in ((.24, 12, 3.4), (.33, 7, 3), (.40, 13, 3.6), (.49, 6, 2.8), (.56, 12, 3.2), (.65, 8, 2.8), (.73, 11, 3), (.81, 6, 2.6), (.89, 9, 2.6)):
        spots_on(PIECE(x), SK, [(x, s * 27, l, w)])
    for x, a, l, w in ((.30, 58, 6, 4), (.43, 66, 8, 3.4), (.53, 58, 4, 3), (.62, 70, 6, 3)):
        spots_on(PIECE(x), SK, [(x, s * a, l, w)])

# ================================================================ neck
NC = Curve([Q(0, -36, 160), Q(0, -62, 182), Q(0, -76, 212), Q(0, -80, 246)], (0, 1, .3))
(N1, N2), NS = chain(('Neck_Base', 'Neck'), 'Body', NC, px((0, 44, 42), (.35, 36, 34), (.7, 28, 27), (1, 27, 28)), (0, .5, 1), NAVY, 'Spine_01', 10)
for i in range(7):
    x = .98 - i * .145
    shell(N2 if x > .55 else N1, NS, x, x - .19, 180 - 50, 180 + 50, .01, .07, BEL, 5, .07, -.05)
for s in (-1, 1):
    spots_on(N1, NS, [(.30, s * 60, 7, 3), (.44, s * 36, 6, 3)])
    spots_on(N2, NS, [(.62, s * 58, 6, 2.8), (.76, s * 40, 5, 2.6)])

# ================================================================ head: an axolotl's, wide and flat, with a blunt snout and a long smile
HD = Part('Head', 'Head', Q(0, -80, 246), 'Neck')
#        y    half width, top, mouth line, chin
HEAD = ((-196, 20, 256, 245, 237), (-190, 40, 270, 242, 228), (-175, 57, 284, 239, 219), (-155, 67, 297, 239, 213), (-133, 74, 307, 244, 210), (-110, 78, 312, 256, 209), (-90, 77, 312, 264, 211))
sg = lambda v, e: (1 if v >= 0 else -1) * abs(v) ** e
half = lambda y, w, m, z, n=10: [Q(w * sg(cos(pi * k / n), .72), y, m + (z - m) * sin(pi * k / n) ** .80) for k in range(n + 1)]
loft(HD, [half(y, w, m, t) for y, w, t, m, _ in HEAD], NAVY)
full = lambda y, w, t, b, n=20: [Q(w * sg(cos(2 * pi * k / n), .78), y, (t + b) / 2 + (t - b) / 2 * sg(sin(2 * pi * k / n), .80)) for k in range(n)]
loft(HD, [full(*r) for r in ((-108, 72, 308, 214), (-90, 77, 312, 209), (-68, 68, 308, 212), (-48, 48, 294, 222), (-38, 28, 280, 232))], NAVY)
JW = Part('Jaw', 'Jaw', Q(0, -92, 238), 'Head')
loft(JW, [half(y + 2, w * .965, m - 3.2, b) for y, w, _, m, b in HEAD[:6]], lambda i, c, n: ('mouth', 0) if n.z > .5 else BEL(i, c, n) if n.z < -.62 else NAVY(i, c, n))
loft(HD, [[Q(x * w * .93, y + 5, m + z) for x, z in ((-1, 7), (1, 7), (1, -9), (-1, -9))] for y, w, _, m, _ in HEAD[1:]], ('mouth', 0))       # dark line of the smile
for s in (-1, 1):
    disc(HD, ray(HD, Q(s * 15, -260, 263), (0, 1, 0))[0], (s * .35, -.85, .4), 3.6 * K, 2.6 * K, ('mouth', 0), .07, n=6)
    # dragon: brow scales swept back over the eyes, and a smaller row behind them
    for (a, b, w) in (((30, -166, 330), (52, -112, 330), 13), ((24, -138, 330), (44, -84, 330), 12), ((50, -118, 330), (64, -74, 330), 11)):
        p, n = ray(HD, Q(s * a[0], *a[1:]), (0, 0, -1))
        q, m = ray(HD, Q(s * b[0], *b[1:]), (0, 0, -1))
        feather(HD, p - n * .02, q + m * .13, w * K, .075, n + m, SCA)
    for p, d, rx, ry, up in (((8, -260, 283), (0, 1, 0), 2.6, 4.6, (0, 0, 1)), ((20, -260, 291), (0, 1, 0), 2.3, 3.6, (0, 0, 1)), ((9, -122, 380), (0, 0, -1), 3, 6, (0, 1, 0)), ((12, -98, 380), (0, 0, -1), 2.6, 4.6, (0, 1, 0)),
                             ((160, -146, 257), (-1, 0, 0), 2.4, 3.4, (0, 1, .3)), ((160, -130, 262), (-1, 0, 0), 2.8, 4.6, (0, 1, .4)), ((160, -112, 268), (-1, 0, 0), 3, 5, (0, 1, .5)), ((160, -96, 282), (-1, 0, 0), 2.6, 4.4, (0, 1, .8)),
                             ((160, -104, 236), (-1, 0, 0), 2.6, 4.2, (0, 1, .2)), ((160, -88, 226), (-1, 0, 0), 2.2, 3.4, (0, 1, .2))):
        dot(HD, HD, Q(s * p[0], *p[1:]), (s * d[0], *d[1:]), rx * K, ry * K, GL, up)
leaf(HD, Q(0, -112, 306), Q(0, -70, 352), 17 * K, .08, (1, 0, 0), 'fin', edge=.3)
leaf(HD, Q(0, -78, 304), Q(0, -40, 332), 13 * K, .07, (1, 0, 0), 'fin', edge=.3)
EY, LD = Part('Eyes', 'Eyes', HD.origin, 'Head'), Part('Eyelids', 'Eyes', HD.origin, 'Head')
for s in (-1, 1):                                          # far apart, almost on the sides
    d = V((s * .72, -.62, .30)).normalized()
    c, _ = ray(HD, Q(s * 60, -146, 277) + d * 2.5, -d)
    al = lambda q, u=0, v=0: [(x + u * K, y + v * K) for x, y in almond(15 * K * q, 12.5 * K * q, .20, 12, .22, -s)]
    flatdisc(EY, c, d, al(1.26), .05, .35, ('navy', 0))
    flatdisc(EY, c, d, al(1), .085, .1, ('glow', 0))
    flatdisc(EY, c, d, al(.72), .10, .05, ('glow', 1))
    flatdisc(EY, c, d, al(.40), .115, .05, ('glow', 2))
    flatdisc(EY, c, d, al(.22, -4, 4), .128, .05, ('glow', 3))
    flatdisc(LD, c, d, al(1.18), .14, .02, tone('scale', 1, 3, 1.8))

# ================================================================ six gills: branches with leaves at the end and a fringe along them, like an axolotl's
GO = lambda s, p: Q(s * (p[0] * 1.10 + 29), p[1] * 1.05 + 4, 262 + (p[2] - 262) * 1.14)
for s, side in ((-1, 'R'), (1, 'L')):
    for i, (root, stem, lv) in enumerate((
            ((30, -72, 290), (56, -42, 326), (((58, -40, 326), (92, 28, 376), 24), ((48, -52, 314), (62, -16, 372), 14), ((58, -40, 322), (124, 6, 336), 19))),
            ((38, -72, 266), (74, -48, 280), (((74, -48, 280), (128, 14, 292), 22), ((62, -56, 274), (128, -16, 258), 17), ((58, -58, 274), (104, -14, 312), 13))),
            ((36, -70, 242), (62, -54, 236), (((62, -54, 236), (106, -8, 208), 20), ((54, -60, 238), (76, -30, 192), 14), ((54, -58, 240), (112, -22, 236), 13))))):
        r, e = GO(s, root), GO(s, stem)
        G = Part('Gill_%s_%02d' % (side, i + 1), 'Gill_Fins', r, 'Head')
        far = GO(s, lv[0][1])
        c = Curve([r - (e - r) * .35, e, e.lerp(far, .55)], (0, -1, .2), 6)
        rows = px((0, 13, 12), (.35, 9.5, 9), (.7, 5, 5), (1, .5, .5))
        tube(G, c, rows, NAVY, 6)
        gs = Skin(c, rows)
        nn = V((0, -.92, .30)) if i < 2 else V((s * .1, -.95, -.1))
        for a, b, w in lv:
            leaf(G, GO(s, a), GO(s, b), w * 1.14 * K, .09, nn, 'fin', side=s * .05, bend=.05)
        for x, l in ((.24, 17), (.36, 21), (.48, 22), (.60, 20)):
            p, t, _u, _s = c.at(x)
            o = nn.cross(t).normalized()
            for g in (-1, 1):
                feather(G, p + o * g * .05, p + (o * g + t * .75).normalized() * l * K, 4.6 * K, .045, nn, 'fin', .45, 1.0)
        for x in (.22, .36, .50, .64):
            p, n, t = gs.at(x, 0)
            disc(G, p + n * .02, n, 2.4 * K, 3.8 * K, GL, .06, t, 6)
# ================================================================ sail on the back
for i, (x, h, w) in enumerate(((.42, 50, 27), (.56, 58, 28), (.70, 50, 26), (.84, 42, 23), (.97, 32, 19))):
    p, n, t = SK.at(x, 0)
    D = Part('Dorsal_Fin_%02d' % (i + 1), 'Scales', p - n * .1, PIECE(x - .02).name)
    leaf(D, p - n * .12 - t * .05, p + n * h * K * .86 + t * h * .82 * K, w * K, .085, (1, 0, 0), 'fin', side=.13, shape=((0, .92), (.2, 1), (.42, .86), (.52, .66), (.72, .52), (.9, .22)))

# ================================================================ legs
for s, side in ((-1, 'R'), (1, 'L')):
    for front in (True, False):
        nm = ('Front' if front else 'Rear') + 'Leg_%s_' % side
        fm = ('Front' if front else 'Rear') + 'Foot_%s' % side
        if front:
            A, B, C, T = Q(s * 50, -44, 150), Q(s * 74, -16, 86), Q(s * 75, -52, 34), Q(s * 80, -100, 0)
        else:
            A, B, C, T = Q(s * 40, 104, 152), Q(s * 70, 74, 90), Q(s * 72, 118, 34), Q(s * 76, 72, 0)
        U = Part(nm + 'Upper', 'Legs', A, 'Spine_01' if front else 'Spine_03')
        L = Part(nm + 'Lower', 'Legs', B, U.name)
        F = Part(fm, 'Legs', C, L.name)
        rock(U, A.lerp(B, .22) + V((s * .06, 0, 0)), (31 * K, 41 * K, 43 * K), NAVY, 22, 3 if front else 8)
        seg(U, A, B, px((0, 32, 26), (.55, 30, 25), (1, 23, 21)), NAVY, n=8)
        seg(L, B + V((0, 0, .06)), C, px((0, 24, 22), (.35, 25, 23), (.8, 18, 18), (1.05, 18, 18)), NAVY, (0, .05, 0), n=8)
        for a, b, w in (((66, 0, 158), (80, 30, 118), 17), ((70, -16, 134), (84, 8, 96), 15)):
            y = -44 if front else 100
            feather(U, Q(s * a[0], y + a[1], a[2]), Q(s * b[0], y + b[1], b[2]), w * K, .09, V((s, 0, .2)), SCA)
        paw(F, C, T, 24 * K, 27 * K, 4, NAVY, CLAW, 10 * K, 1.4, .5, 18 * K)
        y0 = A.y / K
        for u, z, rx, ry in ((-8, 162, 4.6, 9), (6, 150, 3.4, 5), (-12, 140, 3.8, 7), (4, 130, 4.6, 9), (-6, 118, 3, 4.6)):
            dot(U, U, Q(s * 140, y0 + u, z), (-s, 0, 0), rx * K, ry * K, GL, (0, .3, 1))
        yb = (B.y + C.y) / 2 / K
        for u, z, rx, ry in ((4, 72, 3.6, 7), (-4, 56, 2.8, 4.6)):
            dot(L, L, Q(s * 140, yb + u, z), (-s, 0, 0), rx * K, ry * K, GL, (0, .3, 1))

# ================================================================ tail: seven pieces, it rests curled to the left
QC = Curve([Q(0, 132, 152), Q(0, 196, 112), Q(14, 252, 70), Q(62, 288, 48), Q(128, 280, 44), Q(186, 238, 50), Q(222, 186, 66)])
QR = px((0, 29, 28), (.18, 23, 23), (.4, 17, 17), (.62, 13, 13), (.8, 10.5, 10.5), (.93, 7.5, 7.5), (1, 3, 3))
CT = (0, .15, .30, .45, .60, .74, .87, 1)
TAIL, QS = chain(['Tail_Base'] + ['Tail_%02d' % i for i in range(1, 6)] + ['Tail_Fin'], 'Tail', QC, QR, CT, NAVY, 'Spine_03', 9, 1., 3, .02)
for j, q in enumerate(TAIL):
    a, b = CT[j], CT[j + 1]
    for s in (-1, 1):
        for x in (a + .03, a + .075, a + .12):
            if x < .95:
                spots_on(q, QS, [(x, s * 34, 7 - 4 * x, 2.8 - 1.2 * x)])
    if j < 5:
        shell(q, QS, a, b + .01, 180 - 44, 180 + 44, .0, .035, BEL, 4, .05)
        for x in (a + .045, a + .115):                     # the sail goes on, smaller and smaller
            p, n, t = QS.at(x, 0)
            h = 30 - 24 * x
            leaf(q, p - n * .08, p + n * h * K * .85 + t * h * K, (15 - 9 * x) * K, .07, n.cross(t), 'fin', side=.1, shape=((0, .92), (.25, 1), (.5, .78), (.75, .5), (.9, .22)))
for x, ang, l, w, back in ((.62, 0, 48, 19, .9), (.68, 74, 50, 18, .9), (.68, -74, 50, 18, .9), (.77, 0, 60, 22, 1), (.80, 80, 70, 23, 1.1), (.80, -80, 70, 23, 1.1), (.92, 90, 84, 24, 1.5), (.92, -90, 84, 24, 1.5)):
    j = max(i for i in range(7) if CT[i] <= x)
    p, n, t = QS.at(x, ang)
    d = (n * .75 + t * back).normalized()
    leaf(TAIL[j], p - n * .06, p + d * l * K, w * K, .08, n.cross(t), 'fin', side=-.10, edge=.24)
p, t, u, _ = QC.at(.90)
leaf(TAIL[6], p, p + (t + V((0, 0, .22))).normalized() * 125 * K, 30 * K, .10, u.cross(t), 'fin', side=-.06)

# ================================================================ effects
HIDE = ['Eyelids']
for j in range(10):
    p = Part('Bubble_%02d' % (j + 1), 'VFX', V((0, 0, .2)), ROOT)
    r = (.10, .15, .075)[j % 3]
    ball(p, p.origin, r, lambda i, c, n: ('bubble', 3 if n.z > .55 and n.x < .3 else 1 if n.z < 0 else 2), 7, 5)
    HIDE.append(p.name)
for j in range(10):
    p = Part('Spark_%02d' % (j + 1), 'VFX', V((0, 0, .2)), ROOT)
    drop(p, .08 + .02 * (j % 3), 'wave', 1, 3)
    HIDE.append(p.name)
p = Part('Tail_Slash', 'VFX', V((0, 0, 0)), ROOT)          # crescent round the middle of the body, its bright end leads
for r, w, z, a0 in ((6.1, .42, 0, -118), (5.3, .22, .16, -96), (6.7, .15, -.14, -84)):
    n = 14
    c = Curve([V((r * cos(rad(a0 + (0 - a0) * k / n)), r * sin(rad(a0 + (0 - a0) * k / n)), z)) for k in range(n + 1)], (0, 0, 1), 2)
    xs = [k / 12 for k in range(13)]
    tube(p, c, [(x, .05 + .10 * x ** 1.5 * (1 - x ** 8), .01 + w * x ** 1.4 * (1 - x ** 10)) for x in xs], rows_grad('wave', [x ** 1.2 for x in xs], 6), 6)
HIDE.append(p.name)
p = Part('Shockwave', 'VFX', V((0, 0, 0)), ROOT)
torus(p, p.origin, (0, 1, 0), 1.0, .05, ('wave', Same(.75)), 18, 4, .03)
torus(p, p.origin, (0, 1, 0), .66, .03, ('wave', Same(1)), 14, 4, .02)
for k in range(10):
    a = 2 * pi * k / 10
    o = V((cos(a), 0, sin(a)))
    feather(p, o * .1, o * (.95 if k % 2 else .62), .10, .05, (0, 1, 0), 'wave', 1.05, .4)
HIDE.append(p.name)
result = build(HIDE)
