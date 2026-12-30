"""Builds the Runic Raven (Magic Raven): a dark bird with glowing runes on its feathers, long cyan brows, a crescent moon on the chest and a spectral mantle.
1 unit = 1 stud, faces -Y. P(dx, sx, gy): pixels of the reference: dx from the middle of the FRONT view, sx across the SIDE view, gy down.
Each wing has an arm, a forearm and three groups of feathers; each ribbon of the mantle is a chain of joints."""
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = BL + r"\_Region5\Magic Raven", 'Runic_Raven', 'RR_', 'Runic_Raven_Root'
PAL = {
    'navy':  ('0b0d1c', '14172d', '1e2240', '2d3258'),
    'indigo': ('14143a', '1e1e50', '2c2a6c', '403c8e'),
    'graph': ('20222f', '313446', '474b60', '676c84'),
    'eye':   ('38c8f0', '6ee4ff', 'b0f6ff', 'f0ffff'),
}
MATERIAL = {'navy': 'RR_Raven_Navy', 'indigo': 'RR_Raven_Indigo', 'graph': 'RR_Raven_Graphite', 'eye': 'RR_Moon_Emission'}
GLOW = {'eye': .85}
GRAD = {'quill': ('RR_Raven_Violet', [(0, '10132a'), (.62, '1a1c3c'), (.72, '28255c'), (.80, '43359a'), (1, '6552cc')], (.9, 6)),
        'brow': ('RR_Magic_Cyan', [(0, '7cecff'), (.45, '58ccf6'), (1, '9cf0ff')], (-.9, 1.2)),
        'rune': ('RR_Rune_Emission', [(0, '28c4ec'), (1, '8cf6ff')], (-1., .6)),
        'silk': ('RR_Spectral_Blue', [(0, '5866cc'), (.3, '7a8cec'), (.6, '9aaaf6'), (.85, 'b4d2fc'), (1, 'd4f0ff')], (-.2, 3)),
        'lav':  ('RR_Spectral_Lavender', [(0, '6470d4'), (.35, '9088e8'), (.65, 'aa98ee'), (.85, 'b0c4fa'), (1, 'd4f0ff')], (-.2, 3)),
        'fx':   ('RR_Magic_Blue', [(0, '1890f0'), (.5, '48dcff'), (1, 'f0ffff')], (-.8, .8))}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
exec(open(BL + r"\_Kit\shapes_kit.py", encoding="utf-8").read())
K = .0165


def P(dx, sx, gy):
    return V((dx * K, (sx - 1140) * K, (772 - gy) * K))


def px(*rows):
    return [(x, h * K, w * K) for x, h, w in rows]


NAVY, IND, GRAPH = tone('navy', 0, 3, 1.35, 1.2, .3), tone('indigo', 0, 3, 1.1, 1.1, .3), tone('graph', 0, 3, 1.5, 1.2, .3)
SIDES = ((-1, 'R'), (1, 'L'))
UP, F = V((0, 0, 1)), V((0, -1, 0))
BLADE = ((0, .40), (.22, .86), (.55, 1), (.80, .84), (.92, .48))
LEAF = ((0, .55), (.25, 1), (.55, .92), (.80, .48))              # the small feathers end in a sharp point
EMPTIES.append(('Anim_Corpo', P(0, 1138, 590), ROOT))

# ================================================================ body: hips, chest, neck
TC = Curve([P(0, 1112, 500), P(0, 1118, 540), P(0, 1132, 582), P(0, 1152, 618), P(0, 1168, 642)], F, 10)
TR = px((0, 23, 25), (.18, 32, 34), (.38, 38, 39), (.60, 35, 36), (.82, 23, 24), (1, 11, 13))
SK = Skin(TC, TR)
BD = Part('Body', 'Body', P(0, 1138, 590), 'Anim_Corpo')
tube(BD, TC, [(x, *SK.size(x)) for x in (.42, .52, .64, .76, .88, 1)], NAVY, 12)
CH = Part('Chest', 'Body', P(0, 1132, 575), 'Body')
tube(CH, TC, [(x, *SK.size(x)) for x in (0, .12, .24, .36, .48, .58)], NAVY, 12)
front = lambda a: abs((a + 180) % 360 - 180)                # 0 = chest side
plates(BD, SK, [q for q in grid((.94, .80, .66), 40, 0, 360) if front(q[1]) > 60], 48 * K, 15 * K, .06, NAVY, .14, .05, shape=LEAF)
plates(CH, SK, [q for q in grid((.52, .38, .24, .10), 36, 0, 360) if front(q[1]) > 75], 44 * K, 14 * K, .06, NAVY, .12, .05, shape=LEAF)
plates(CH, SK, [(.44, 0), (.40, 24), (.40, -24), (.34, 48), (.34, -48)], 36 * K, 17 * K, .05, tone('navy', 1, 3, 1.2, 1.1, .3), .02, .03, shape=((0, .7), (.35, 1), (.75, .5)))
NK = Part('Neck', 'Body', P(0, 1112, 506), 'Chest')
NC = Curve([P(0, 1118, 524), P(0, 1112, 498), P(0, 1110, 470)], F)
NR = px((0, 26, 29), (.5, 23, 25), (1, 22, 23))
tube(NK, NC, NR, NAVY, 10)
NS = Skin(NC, NR)
plates(NK, NS, grid((.86, .56, .28), 40, 0, 360), 27 * K, 11 * K, .05, NAVY, .20, .03, -1, shape=LEAF)

# ================================================================ head
HD = Part('Head', 'Head', P(0, 1108, 474), 'Neck')
HC = Curve([P(0, 1148, 464), P(0, 1126, 458), P(0, 1100, 459), P(0, 1080, 472)], UP)
HR = px((0, 13, 15), (.25, 25, 25), (.58, 27, 27), (.85, 19, 20), (1, 11, 13))
tube(HD, HC, HR, NAVY, 10)
HS = Skin(HC, HR)
for x, a, L, w in ((.30, 0, 38, 11), (.22, 40, 36, 11), (.22, -40, 36, 11), (.14, 80, 32, 11), (.14, -80, 32, 11), (.55, 0, 40, 10), (.50, 34, 36, 10), (.50, -34, 36, 10), (.10, 125, 30, 11), (.10, -125, 30, 11), (.05, 180, 26, 11)):
    plates(HD, HS, [(x, a)], L * K, w * K, .06, NAVY, .20, .02, -1, shape=LEAF)
FC = Part('Face_Feathers', 'Face', HD.origin, 'Head')
for s in (-1, 1):                                           # cheeks
    for a, b, w in (((20, 1092, 484), (35, 1112, 498), 8), ((22, 1096, 474), (39, 1122, 482), 8), ((14, 1088, 494), (26, 1104, 512), 8), ((22, 1100, 464), (36, 1130, 466), 7), ((5, 1086, 498), (10, 1094, 520), 7)):
        feather(FC, P(s * a[0], *a[1:]), P(s * b[0], *b[1:]), w * K, .05, V((s, -.5, .1)), NAVY, shape=LEAF)
BU = Part('Beak_Upper', 'Face', P(0, 1084, 480), 'Head')
tube(BU, Curve([P(0, 1092, 473), P(0, 1072, 474), P(0, 1055, 482), P(0, 1046, 500)], UP), px((0, 13, 13), (.3, 11.5, 11.5), (.62, 8.5, 8), (.86, 4.2, 3.8), (1, .6, .6)), GRAPH, 8)
BW = Part('Beak_Lower', 'Face', P(0, 1088, 490), 'Head')
tube(BW, Curve([P(0, 1092, 489), P(0, 1074, 493), P(0, 1056, 498)], UP), px((0, 6, 10), (.5, 5, 7), (1, .8, 1)), tone('graph', 0, 2, .8, 1.1), 7)
EY, LD = Part('Eyes', 'Eyes', HD.origin, 'Head'), Part('Eyelids', 'Eyes', HD.origin, 'Head')
for s, side in SIDES:
    d = V((s * .72, -.69, .05)).normalized()
    c, _ = ray(HD, P(s * 16, 1085, 478) + d * 2, -d)
    c = c + d * .01
    eye(EY, LD, c, d, (8 * K, 6 * K), s, .30, [(1.3, ('navy', 0), 0, 0), (1, ('eye', 1), 0, 0), (.62, ('eye', 3), 0, 0)], ('indigo', 1), back=.10, lift=.02, step=.014)
    BR = Part('Brow_' + side, 'Head', P(s * 12, 1084, 470), 'Head')
    lock(BR, [P(s * a, b, g) for a, b, g in ((7, 1076, 478), (20, 1086, 464), (36, 1106, 450), (46, 1126, 428), (45, 1140, 398))], 9 * K, 4.5 * K, 'brow', 0, 1, V((s * .5, -.4, .8)), shape=((0, .35), (.14, .75), (.34, 1), (.55, .95), (.75, .65), (.9, .32), (1, .03)))
    lock(BR, [P(s * a, b, g) for a, b, g in ((24, 1096, 466), (42, 1118, 456), (53, 1138, 442), (55, 1150, 422))], 6.5 * K, 3.6 * K, 'brow', .2, 1, V((s * .6, -.3, .7)))
    lock(BR, [P(s * a, b, g) for a, b, g in ((18, 1096, 460), (30, 1116, 446), (38, 1136, 428), (36, 1150, 408))], 5.5 * K, 3.2 * K, 'brow', .3, 1, V((s * .4, -.4, .8)))

# ================================================================ crescent moon
q, nn = ray(CH, P(0, 1000, 545), (0, 1, 0))
MN = Part('Chest_Moon', 'Chest_Moon', q, 'Chest')
n = V((0, -1, .16)).normalized()
a_, b_, n = around(q, n)
for r0, off, col, h in ((17.5, 0, ('indigo', 0), .035), (14.5, 0, None, .07)):
    r0 *= K
    if col:
        disc(MN, q + n * h, n, r0, r0, col, .10, UP, 12)
        continue
    pts = [(r0 * cos(rad(g)), r0 * sin(rad(g))) for g in range(35, 326, 29)]
    c2, r2 = .42 * r0, .76 * r0
    a1 = math.atan2(pts[-1][1], pts[-1][0] - c2)
    a2 = math.atan2(pts[0][1], pts[0][0] - c2)
    rr = math.hypot(pts[0][0] - c2, pts[0][1])
    inn = [(c2 + rr * cos(-t), rr * sin(-t)) for t in [a2 + (2 * pi - 2 * a2) * k / 8 for k in range(1, 8)]]
    pts += inn
    panel(MN, [q + n * h + a_ * x + b_ * y for x, y in pts], .06, n, ('eye', 2))

# ================================================================ wings
SWEEP = .80
PLANE = {s: V((SWEEP * s, -1, 0)).normalized() for s in (-1, 1)}


def W(s, dx, gy, lift=0.):
    return V((s * dx * K, (1146 - 1140 + (dx - 40) * SWEEP) * K, (772 - gy) * K)) + PLANE[s] * lift


SQ = [(-.8, -.8), (.8, -.9), (.9, .8), (-.8, .9), (-.8, -.8)]
SIGN = [[SQ, [(-.35, -.4), (.35, .4)]], [SQ, [(-.8, .9), (.1, 0), (.9, .8)]], [SQ, [(-.3, .35), (.3, .1), (-.2, -.35)]], [[(-.8, -.9), (-.8, .8), (.1, .1), (.8, .9), (.8, -.9)]],
        [[(-.8, -.6), (.8, -.7), (.1, .8), (-.8, -.6)]], [SQ, [(-.8, -.8), (.9, .8)]], [[(-.7, -.9), (-.8, .8), (.7, .7), (.6, -.1), (-.2, -.2), (.7, -.9)]], [[(-.7, .7), (.8, .5), (.2, -.8), (-.7, .7)]]]
SH, EL, WR = (42, 512), (63, 478), (76, 443)
QUILLS = [  # group, root, tip, half width, runes at
    ('Primary', (78, 436), (162, 369), 14, ()), ('Primary', (77, 446), (181, 396), 15, (.64, .42)), ('Primary', (75, 457), (180, 434), 15, (.64, .42)),
    ('Primary_Low', (72, 468), (167, 474), 14, (.62, .41)), ('Primary_Low', (68, 479), (149, 507), 13, (.60, .40)),
    ('Secondary', (64, 489), (126, 533), 11.5, (.55,)), ('Secondary', (57, 499), (104, 549), 10, ()), ('Secondary', (49, 507), (83, 558), 9, ())]
lin = lambda a, b, k: (a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k)
for s, side in SIDES:
    n, grp = PLANE[s], 'Wing_' + ('Left' if s > 0 else 'Right')
    A = Part('Wing_%s_Arm' % side, grp, W(s, *SH), 'Chest')
    FO = Part('Wing_%s_Forearm' % side, grp, W(s, *EL), A.name)
    J = {'Primary': Part('Wing_%s_Primary' % side, grp, W(s, *WR), FO.name), 'Primary_Low': Part('Wing_%s_Primary_Low' % side, grp, W(s, 72, 462), FO.name), 'Secondary': Part('Wing_%s_Secondary' % side, grp, W(s, 60, 490), A.name)}
    RN = {k: Part('Runes_%s_%s' % (side, k), 'Wing_Runes', J[k].origin, J[k].name) for k in J}
    num = 0
    for i, (g, r, t, w, marks) in enumerate(QUILLS):
        z = .012 * (i % 2)
        feather(J[g], W(s, *r, z), W(s, *t, z), w * K, .04, n, 'quill', 0, 1.02, .02, (.05 if i < 4 else -.03) * -s, .06, shape=BLADE)
        for f in (1, -1):                                   # coverts over the roots, in front and behind
            feather(J[g], W(s, *r, f * .06), W(s, *lin(r, t, .33), f * .06), w * .80 * K, .04, n, IND if i % 2 else NAVY, shape=BLADE)
            feather(J[g], W(s, *lin(r, t, -.10), f * .11), W(s, *lin(r, t, .20), f * .10), w * .66 * K, .04, n, NAVY, shape=LEAF)
        dr = (W(s, *t) - W(s, *r)).normalized()
        for k, m in enumerate(marks):
            for f in (1, -1):
                sign = SIGN[(num * 3 + k) % len(SIGN)]
                rune(RN[g], W(s, *lin(r, t, m), f * (.065 + z * f)) + UP * 0, n * f, [[(x * f, y) for x, y in l] for l in sign], (6.6 if k == 0 else 4.6) * K, (2.0 if k == 0 else 1.6) * K, UP * .5 + V((-s * .25, 0, .4)), 'rune', .0, .03, .5, 1.)
        num += 1
    for part, a, b, r0, r1 in ((A, (32, 520), EL, 14, 10), (FO, EL, WR, 10, 7)):
        tube(part, Curve([W(s, *a), W(s, *lin(a, b, .5)) + V((0, 0, .02)), W(s, *b)], UP), px((0, r0, r0), (.5, (r0 + r1) * .52, (r0 + r1) * .5), (1.05, r1, r1)), NAVY, 8)
    feather(FO, W(s, 62, 486), W(s, 85, 418), 11 * K, .10, n, NAVY, 0, 1, 0, .05 * s, shape=BLADE)      # big feathers on the leading edge
    feather(J['Primary'], W(s, 74, 452, .02), W(s, 122, 392, .02), 11 * K, .07, n, NAVY, 0, 1, 0, .02 * s, shape=BLADE)
    feather(A, W(s, 42, 516), W(s, 66, 462), 11 * K, .11, n, NAVY, shape=BLADE)
    for i in range(4):                                      # small feathers at the shoulder
        for f in (1, -1):
            a = lin((38, 516), EL, i / 4)
            feather(A, W(s, *a, f * .16), W(s, a[0] + 20, a[1] + 15 - 2 * i, f * .14), 9 * K, .05, n, IND if i == 1 else NAVY, shape=LEAF)

# ================================================================ legs and claws
for s, side in SIDES:
    H, KN, AN = P(s * 21, 1138, 602), P(s * 22, 1136, 648), P(s * 22, 1122, 676)
    TH = Part('Thigh_' + side, 'Legs', H, 'Body')
    sk = seg(TH, H + V((0, .05, .22)), KN, px((0, 20, 16), (.3, 25, 20), (.65, 20, 17), (1, 10, 10)), NAVY, n=9)
    plates(TH, sk, grid((.42, .70), 60, 0, 360), 31 * K, 12 * K, .05, NAVY, .10, .03, shape=LEAF)
    LG = Part('Leg_' + side, 'Legs', KN, TH.name)
    seg(LG, KN + V((0, 0, .06)), AN, px((0, 6.5, 6.5), (.5, 5.5, 5.5), (1, 6.5, 6.5)), GRAPH, n=6)
    drum(LG, KN.lerp(AN, .45), KN - AN, 7 * K, 5 * K, GRAPH, 6)
    FT = Part('Foot_' + side, 'Legs', AN, LG.name)
    rock(FT, AN + V((0, -.02, -.01)), (8.5 * K, 9 * K, 6.5 * K), GRAPH, 12, 5)
    for i, (dx, y0, y1, y2, z2) in enumerate(((-13, -6, -22, -30, 19), (0, -9, -28, -37, 20), (13, -6, -22, -30, 19), (0, 7, 17, 22, 20))):
        o = AN + V((dx * .35, y0, 1)) * K
        T = Part('Toe_%s_%d' % (side, i + 1), 'Claws', o, FT.name)
        a = AN + V((dx * .85, y1 * .62, 5)) * K
        b = AN + V((dx, y1, -3)) * K
        tube(T, Curve([o, a, b], UP, 4), px((0, 5, 4.6), (.45, 6, 5), (.6, 4.8, 4.4), (.9, 5.4, 4.6), (1, 3.8, 3.6)), GRAPH, 6)
        claw(T, b + V((0, 0, .02)), AN + V((dx * 1.08, y2 * .98, -z2)) * K, 3.9 * K, tone('graph', 0, 2, .8, 1.2, .2), .28, V((0, -1 if i < 3 else 1, .3)))

# ================================================================ tail
TB = Part('Tail', 'Tail', P(0, 1160, 628), 'Body')
tube(TB, Curve([P(0, 1150, 616), P(0, 1168, 640), P(0, 1180, 662)], F), px((0, 14, 17), (.5, 12, 18), (1, 4, 14)), NAVY, 8)
TAIL = [((0, 1176, 640), (0, 1226, 771), 13.5), ((8, 1177, 638), (45, 1240, 764), 13), ((13, 1178, 634), (76, 1262, 742), 12.5), ((16, 1178, 630), (93, 1284, 704), 11.5), ((17, 1176, 626), (80, 1274, 681), 9)]
for i, (r, t, w) in enumerate(TAIL):
    for s, side in (SIDES if i else ((1, 'C'),)):
        q = Part('Tail_%d_%s' % (i, side) if i else 'Tail_0', 'Tail', P(s * r[0], *r[1:]), 'Tail')
        nn = V((s * (.30 + .30 * i / 4) if i else 0, 1, .75))
        feather(q, q.origin, P(s * t[0], *t[1:]), w * K, .05, nn, 'quill', .06, 1.02, .03, 0, .05, shape=BLADE)
for a, b, w in (((0, 1172, 618), (0, 1206, 700), 13), ((9, 1172, 618), (26, 1212, 690), 12), ((14, 1168, 612), (46, 1214, 668), 12), ((20, 1160, 602), (48, 1186, 640), 12), ((8, 1174, 604), (15, 1200, 662), 12)):
    for s in ((-1, 1) if a[0] else (1,)):
        feather(TB, P(s * a[0], *a[1:]), P(s * b[0], *b[1:]), w * K, .06, V((s * .2, 1, .7)), NAVY, .0, 1, .03, shape=BLADE)

# ================================================================ spectral mantle: collar on the chest, ribbons in chains
def ribbon(names_, group, pts, wid, ups, parent, col, cuts, v0=0., v1=1., th=.035, steps=4):
    """strip of silk cut in joints; wid: [(x, half width)], ups: width direction at the start and at the end"""
    c = Curve(pts, V(ups[0]).cross(V(pts[1]) - V(pts[0])), 10)
    out = []
    for j, nm in enumerate(names_):
        a, b = cuts[j], cuts[j + 1]
        q = Part(nm, group, c.at(a)[0], parent)
        G, val = [], {}
        xs = [a + (b - a) * k / steps for k in range(steps + 1)]
        if j:
            xs = [a - .02] + xs
        for i, x in enumerate(xs):
            p, t, u, sd = c.at(x)
            d = V(ups[0]).lerp(V(ups[1]), x)
            d = (d - t * d.dot(t)).normalized()
            nrm = t.cross(d)
            w = float(np.interp(x, [e[0] for e in wid], [e[1] for e in wid])) * K
            z = round(x * 40) % 2
            G.append([p + d * w * e + nrm * (.045 * sin(9 * x + 2.2 * e) + (.05 if m == 1 else -.02) * (1 if z else .3)) for m, e in enumerate((-1, -.30 + .2 * z, .35 + .15 * z, 1))])
            for k in range(4):
                val[i, k] = v0 + (v1 - v0) * x + (.10, -.06, .02, .12)[k]
        sheet(q, G, th, lambda i, k, sd: col, val)
        out.append(q)
        parent = nm
    return out, c


for s, side in SIDES:
    CL = Part('Mantle_Collar_' + side, 'Spectral_Mantle', P(s * 26, 1118, 512), 'Chest')
    for pts, w0, w1, ups, v in (([(14, 1078, 536), (30, 1092, 516), (40, 1118, 497), (30, 1150, 502), (0, 1170, 528), (-22, 1172, 548)], 8, 17, ((1, 0, .6), (0, .3, 1)), (.0, .55)),
                                ([(13, 1077, 536), (26, 1084, 526), (36, 1096, 512), (38, 1110, 500)], 5, 13, ((.6, 0, 1), (.2, -.6, 1)), (.45, .8))):
        c = Curve([P(s * a, b, g) for a, b, g in pts], (0, 0, 1), 8)
        G, val = [], {}
        for i in range(9):
            p, t, u, sd = c.at(i / 8)
            d = V((s * ups[0][0], ups[0][1], ups[0][2])).lerp(V((s * ups[1][0], ups[1][1], ups[1][2])), i / 8)
            d = (d - t * d.dot(t)).normalized()
            o = (p - P(0, 1120, 528))
            o = (o - t * o.dot(t) - d * o.dot(d))
            o = o.normalized() if o.length > 1e-3 else V((0, 1, 0))
            w = (w0 + (w1 - w0) * sin(pi * min(1, i / 8 * 1.25) * .5 + .0)) * K
            G.append([p + d * w * e + o * (.05 + h) for e, h in ((-1, 0), (-.35, .06 + .03 * (i % 2)), (.35, .03), (1, .0))])
            for k in range(4):
                val[i, k] = v[0] + (v[1] - v[0]) * i / 8 + (.12, -.05, .05, .16)[k]
        sheet(CL, G, .05, lambda i, k, sd: 'silk', val)
    nm = lambda a, m: ['Mantle_%s_%s_%d' % (a, side, i + 1) for i in range(m)]
    ribbon(nm('Main', 6), 'Spectral_Mantle', [P(s * a, b, g) for a, b, g in ((13, 1080, 536), (36, 1098, 552), (62, 1130, 574), (96, 1170, 590), (132, 1212, 586), (162, 1258, 598), (168, 1296, 628), (146, 1322, 656), (112, 1330, 668))],
           [(0, 5), (.10, 13), (.3, 16), (.6, 19), (.8, 17), (.93, 10), (1, 1)], ((s * .35, 0, 1), (s * -.3, .5, .8)), 'Chest', 'silk' if s > 0 else 'lav', (0, .16, .33, .50, .67, .84, 1), .05, 1.)
    ribbon(nm('Low', 4), 'Spectral_Mantle', [P(s * a, b, g) for a, b, g in ((-14, 1172, 540), (14, 1186, 560), (40, 1204, 592), (72, 1232, 622), (104, 1262, 636), (126, 1290, 652))],
           [(0, 13), (.3, 15), (.7, 14), (.9, 8), (1, 1)], ((s * .5, .2, 1), (0, .2, 1)), 'Chest', 'lav' if s > 0 else 'silk', (0, .26, .5, .75, 1), .2, 1.)

# ================================================================ effects
HIDE = ['Eyelids']
for j in range(12):
    q = Part('Magic_Feather_%02d' % (j + 1), 'Feather_Effects', V((0, 0, .3)), ROOT)
    L = (.34, .44, .28)[j % 3]
    feather(q, q.origin - V((0, 0, L / 2)), q.origin + V((0, 0, L / 2)), L * .26, .03, F, 'quill', .25, 1.05, .12, .10, .1, shape=BLADE)
    HIDE.append(q.name)
for j in range(12):
    q = Part('Magic_Spark_%02d' % (j + 1), 'Feather_Effects', V((0, 0, .2)), ROOT)
    star4(q, .10 + .03 * (j % 3), ('fx', Same(.45 + .2 * (j % 3))), .4)
    HIDE.append(q.name)
for j in range(8):
    q = Part('Magic_Trail_%02d' % (j + 1), 'Feather_Effects', V((0, 0, .2)), ROOT)
    tube(q, Curve([q.origin - V((0, 0, .5)), q.origin + V((.05, 0, 0)), q.origin + V((0, 0, .8))], F, 4), [(0, .01, .01), (.25, .05, .05), (.6, .035, .035), (1, .005, .005)], rows_grad('fx', (1, .7, .4, .1), 5), 5)
    HIDE.append(q.name)
q = Part('Impact_Flash', 'Feather_Effects', V((0, 0, 0)), ROOT)
for k in range(12):
    a = 2 * pi * k / 12
    o = V((cos(a), 0, sin(a)))
    feather(q, o * .05, o * (1.1 if k % 3 == 0 else .65) + V((0, -.12 + .3 * (k % 2), 0)), .13, .07, (0, 1, 0), 'fx', 1.05, .3)
rock(q, q.origin, (.22, .2, .22), ('fx', Same(1)), 12, 2)
q2 = Part('Impact_Ring', 'Feather_Effects', V((0, 0, 0)), ROOT)
torus(q2, q2.origin, (0, 1, 0), 1., .06, ('fx', Same(.5)), 20, 4, .03)
q3 = Part('Claw_Slash', 'Feather_Effects', V((0, 0, 0)), ROOT)       # three cuts in the air
for x in (-.42, 0, .42):
    lock(q3, [V((x - .12, 0, .75)), V((x, -.22, .25)), V((x + .05, -.22, -.3)), V((x + .02, 0, -.8))], .09, .04, 'fx', .4, 1., F, 5, ((0, .03), (.2, .5), (.5, 1), (.8, .5), (1, .03)))
HIDE += [q.name, q2.name, q3.name]
result = build(HIDE)
for m in ('RR_Spectral_Blue', 'RR_Spectral_Lavender'):      # in Blender only; in Roblox use the Transparency of the parts
    b = next(x for x in bpy.data.materials[m].node_tree.nodes if x.type == 'BSDF_PRINCIPLED')
    b.inputs['Alpha'].default_value = .86