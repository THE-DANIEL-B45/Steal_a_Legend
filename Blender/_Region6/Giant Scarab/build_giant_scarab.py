"""Builds the Giant Scarab: a temple beetle with two curved horns, a teal and gold carapace, six legs and two purple wings. 1 unit = 1 stud, faces -Y.
P(dx, sx, gy): pixels of the reference: dx from the middle of the FRONT view, sx across the SIDE view (front to back), gy down.
At rest the wings are raised, as in the reference; the idle folds them over the back."""
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = BL + r"\_Region6\Giant Scarab", 'Giant_Scarab', 'GS_', 'Giant_Scarab_Root'
PAL = {
    'teal':   ('0c4a5a', '14707e', '20949a', '46b8b4'),
    'navy':   ('0e1230', '1a2046', '28305e', '3c4678'),
    'tip':    ('341a52', '4c2874', '683a98', '8656b8'),
    'violet': ('43226e', '633296', '8450b4', 'a87ccc'),
    'glass':  ('2c6c94', '4494b0', '6cbcc8', '9cdcdc'),
    'gold':   ('8a5e1c', 'b8862e', 'dcb04c', 'f8dc8c'),
    'red':    ('5e0a18', '96142a', 'ce2a40', 'ff7a80'),
}
MATERIAL = {'teal': 'GS_Teal_Carapace', 'navy': 'GS_Navy_Underside', 'tip': 'GS_Purple_Tips', 'violet': 'GS_Wing_Violet', 'glass': 'GS_Wing_Blue', 'gold': 'GS_Ancient_Gold', 'red': 'GS_Mystic_Red'}
GLOW = {}
GRAD = {'eye':   ('GS_Blue_Eyes', [(0, '0a78e8'), (.5, '30c4ff'), (1, 'e8fcff')], (-.8, .9)),
        'magic': ('GS_Magic', [(0, 'f0a018'), (.5, 'ffd04a'), (1, 'fffbd8')], (-.9, .6))}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
exec(open(BL + r"\_Kit\shapes_kit.py", encoding="utf-8").read())
K = .0175


def P(dx, sx, gy):
    return V((dx * K, (sx - 860) * K, (542 - gy) * K))


def px(*rows):
    return [(x, h * K, w * K) for x, h, w in rows]


TEAL, NAVY, TIP, GOLD, RED = tone('teal', 0, 3, 1.3, 1.1, .45), tone('navy', 0, 3, 1.5, 1., .35), tone('tip', 0, 3, 1.6, 1., .2), tone('gold', 0, 3, 1.7, 1., .2), tone('red', 0, 3, 1.7, 1., .3)
SIDES = ((-1, 'R'), (1, 'L'))
F, UP = V((0, -1, 0)), V((0, 0, 1))
EMPTIES.append(('Anim_Corpo', P(0, 860, 440), ROOT))


def line(part, pts, r, col, n=5, flat=1.):
    """gold edge through points, open"""
    pts = [V(p) for p in pts]
    for a, b in zip(pts, pts[1:]):                          # one straight bar per stretch, so the corners stay sharp
        d = (b - a).normalized()
        tube(part, Curve([a - d * r * .5, b + d * r * .5], UP if abs(d.z) < .9 else F, 2), [(0, r * flat, r), (1, r * flat, r)], col, n)


# ================================================================ dark body
BM = Part('Body_Main', 'Body', P(0, 850, 440), 'Anim_Corpo')
AB = Part('Abdomen', 'Body', P(0, 872, 440), 'Body_Main')
TH = Part('Thorax', 'Body', P(0, 832, 436), 'Body_Main')
sec = lambda sx, w, top, bot, n=12: [P(sin(2 * pi * k / n) * w, sx, (top + bot) / 2 - cos(2 * pi * k / n) * (bot - top) / 2) for k in range(n)]
loft(BM, [sec(*r) for r in ((828, 50, 385, 474), (842, 58, 380, 480), (860, 60, 380, 484), (884, 58, 384, 484))], NAVY)
loft(AB, [sec(*r) for r in ((866, 58, 384, 484), (890, 68, 382, 489), (925, 66, 388, 487), (955, 53, 400, 476), (976, 32, 420, 462), (986, 10, 436, 450))], NAVY)
loft(TH, [sec(*r) for r in ((844, 58, 376, 478), (822, 66, 366, 476), (800, 62, 374, 468), (782, 48, 392, 458), (772, 34, 404, 450))], NAVY)


def rows_shell(prof, a0, a1, n):
    """grid of a domed shell: prof = (sx, half width, gy of the top, gy of the edge)"""
    return [[P(sin(rad(a)) * w, sx, e - (e - t) * max(0, cos(rad(a))) ** .72) for a in [a0 + (a1 - a0) * k / n for k in range(n + 1)]] for sx, w, t, e in prof]


# ================================================================ carapace: collar shell and two wing cases
TS = Part('Thorax_Shell', 'Carapace', P(0, 832, 380), 'Thorax')
G = rows_shell(((767, 42, 404, 430), (777, 60, 382, 437), (796, 76, 360, 438), (818, 81, 349, 436), (838, 78, 349, 428)), -90, 90, 12)
sheet(TS, G, .12, lambda i, k, sd: TEAL(i, V(), V((0, 0, .9 - abs(k - 5.5) * .28))) if sd != 2 else ('gold', 1))
loop = G[0] + [r[-1] for r in G[1:-1]] + G[-1][::-1] + [r[0] for r in G[1:-1]][::-1]
torus_path(TS, loop, 4.6 * K, GOLD, 5)
CP = {}
for s, side in SIDES:
    C = CP[side] = Part('Carapace_' + side, 'Carapace', P(s * 30, 846, 376), 'Body_Main')
    G = rows_shell(((843, 73, 380, 440), (862, 81, 371, 446), (892, 84, 367, 449), (925, 79, 373, 448), (955, 65, 388, 443), (978, 42, 410, 440), (991, 16, 434, 441)), 0, s * 92, 7)
    sheet(C, G, .12, lambda i, k, sd: TEAL(i, V(), V((0, 0, .95 - k * .24))) if sd != 2 else ('gold', 1))
    loop = G[0] + [r[-1] for r in G[1:-1]] + G[-1][::-1] + [r[0] for r in G[1:-1]][::-1]
    torus_path(C, loop, 4.4 * K, GOLD, 5)
    on = lambda part, sx, g: (lambda q: q[0] + q[1] * .035)(ray(part, P(s * 160, sx, g), (-s, 0, 0)))
    line(C, [on(C, x, g) for x, g in ((866, 402), (866, 388), (884, 383), (906, 383), (904, 392), (890, 393))], 1.9 * K, GOLD, 4)
    line(TS, [on(TS, x, g) for x, g in ((826, 378), (816, 384), (816, 396), (804, 402), (804, 414))], 1.9 * K, GOLD, 4)
    up = lambda x, sx: (lambda q: q[0] + q[1] * .035)(ray(TS, P(s * x, sx, 250), (0, 0, -1)))
    line(TS, [up(x, y) for x, y in ((22, 784), (30, 796), (27, 812), (36, 824))], 1.9 * K, GOLD, 4)
    line(TS, [up(x, y) for x, y in ((40, 790), (46, 802), (43, 816))], 1.7 * K, GOLD, 4)
# the great red gem
GM = Part('Thorax_Gem', 'Red_Markings', P(0, 790, 366), 'Thorax_Shell')
gp, gn = ray(TS, P(0, 760, 330), V((0, .55, -.83)))
hexa = lambda rx, ry: [(x * rx * K, y * ry * K) for x, y in ((0, 1), (.87, .5), (.87, -.5), (0, -1), (-.87, -.5), (-.87, .5))]
flatdisc(GM, gp, gn, hexa(20, 22), .06, .10, ('gold', 1))
flatdisc(GM, gp, gn, hexa(15.5, 17.5), .15, .02, RED, dome=.0)
flatdisc(GM, gp + gn * .15, gn, hexa(9, 10.5), .06, .02, ('red', 3))

# ================================================================ head
HD = Part('Head', 'Head', P(0, 786, 432), 'Thorax')
hull(HD, mirror(P(0, 792, 398), P(34, 792, 406), P(44, 790, 432), P(34, 788, 458), P(0, 788, 464), P(30, 764, 408), P(42, 762, 436), P(32, 760, 458), P(0, 764, 398), P(14, 748, 420), P(16, 742, 446), P(18, 746, 463), P(0, 740, 446), P(0, 744, 466)), NAVY, 3)
hull(HD, mirror(P(0, 780, 392), P(26, 778, 397), P(31, 764, 410), P(22, 748, 426), P(14, 740, 449), P(0, 737, 453), P(0, 746, 418), P(0, 764, 398), P(20, 764, 424), P(0, 776, 440)), TEAL, 3)
line(HD, [P(s, y, g) for s, y, g in ((-31, 765, 410), (-22, 747, 426), (-14, 739, 449), (0, 736, 453), (14, 739, 449), (22, 747, 426), (31, 765, 410))], 2.2 * K, GOLD, 5)
c, n = ray(HD, P(0, 700, 428), (0, 1, 0))
flatdisc(HD, c, n, [(x * K, y * K) for x, y in ((0, 14), (10, 0), (0, -14), (-10, 0))], .03, .06, ('gold', 1))
flatdisc(HD, c, n, [(x * K, y * K) for x, y in ((0, 10), (7, 0), (0, -10), (-7, 0))], .06, .02, ('red', 2), dome=.05)
EY = Part('Eyes', 'Eyes', P(0, 762, 442), 'Head')
for s, side in SIDES:
    e = P(s * 33, 758, 441)
    d = V((s * .55, -.82, .05)).normalized()
    a = UP.cross(d).normalized()
    for r, o, col in (((17, 8, 18.5), 0, ('navy', 0)), ((14.5, 12, 16), .02, ('eye', Same(.15))), ((10.5, 13, 12), .06, ('eye', Same(.6))), ((5.5, 11.5, 6.5), .13, ('eye', Same(1)))):
        rr = []
        for i in range(6):
            q = pi * (i + .3) / 5.6
            rr.append([e + d * (o - cos(q) * r[1] * K) + (a * cos(2 * pi * k / 10) * r[0] + UP * sin(2 * pi * k / 10) * r[2]) * sin(q) * K for k in range(10)])
        loft(HD if o == 0 else EY, rr, col)
    M = Part('Mandible_' + side, 'Head', P(s * 15, 748, 461), 'Head')
    tube(M, Curve([P(s * 15, 752, 458), P(s * 24, 742, 468), P(s * 20, 731, 478)], F, 5), px((0, 6, 6), (.5, 5, 5.5), (1, .8, .8)), TIP, 6)
    H = Part('Horn_' + side, 'Horns', P(s * 23, 768, 416), 'Head')
    HC = Curve([P(s * 21, 772, 424), P(s * 36, 744, 400), P(s * 47, 722, 366), P(s * 45, 714, 332), P(s * 33, 730, 298)], (s, 0, 0), 12)
    tube(H, HC, px((0, 12, 13), (.12, 12, 12.5), (.24, 11.5, 11.5), (.36, 10.6, 10.6), (.48, 9.6, 9.6), (.60, 8.4, 8.4), (.71, 6.9, 6.9), (.81, 5.1, 5.1), (.91, 3, 3), (1, .6, .6)), TEAL, 7)
    for x, r in ((.40, 11.4), (.62, 9.2)):
        p, t, _u, _s = HC.at(x)
        torus(H, p, t, r * K, 1.7 * K, GOLD, 9, 4, 2.6 * K)
    p, t, _u, _s = HC.at(.07)
    torus(H, p, t, 15 * K, 2.4 * K, GOLD, 9, 4, 3.2 * K)
    line(H, [HC.at(x)[0] + V((0, -r * K, r * .35 * K)) for x, r in ((.12, 13.5), (.24, 12.5), (.38, 11.5))], 1.6 * K, GOLD, 4)

# ================================================================ six legs
LEGS = {'Front': ((38, 806, 462), (78, 784, 454), (90, 764, 519), (97, 744, 541)), 'Middle': ((46, 862, 466), (98, 868, 450), (120, 873, 519), (133, 878, 541)), 'Rear': ((42, 916, 463), (84, 944, 453), (103, 966, 519), (113, 988, 541))}
for s, side in SIDES:
    for nm, pts in LEGS.items():
        a, b, c, e = [P(s * x, y, g) for x, y, g in pts]
        U = Part(f'Leg_{nm}_{side}_Upper', 'Legs', a, 'Thorax' if nm == 'Front' else 'Body_Main' if nm == 'Middle' else 'Abdomen')
        d = (b - a).normalized()
        ball(U, a, 13 * K, NAVY, 8, 5)
        seg(U, a, b + d * .05, px((0, 10, 10), (.3, 13, 12), (.34, 15, 14), (.75, 16, 15), (.98, 17, 15), (1, 12, 11)), TEAL, up=UP, n=7)
        L = Part(f'Leg_{nm}_{side}_Lower', 'Legs', b, U.name)
        d = (c - b).normalized()
        ball(L, b, 12 * K, NAVY, 8, 5)
        seg(L, b, b.lerp(c, .55), px((0, 10, 10), (.25, 15, 14), (.9, 15.5, 14), (1, 11, 10)), TEAL, up=F, n=7)
        seg(L, b.lerp(c, .50), c + d * .03, px((0, 11, 10), (.15, 13, 12), (.9, 11, 10), (1, 8, 8)), NAVY, up=F, n=7)
        T = Part(f'Leg_{nm}_{side}_Foot', 'Purple_Tips', c, L.name)
        o = (e - c)
        o = V((o.x, o.y, 0)).normalized()
        g = V((c.x, c.y, 0))
        w = V((-o.y, o.x, 0))
        hull(T, [c + o * i * 6.5 * K + w * j * 6.5 * K + V((0, 0, .02)) for i in (-1, 1) for j in (-1, 1)] + [g + o * i * K + w * j * K + V((0, 0, z)) for i, j, z in ((-9, -7, 0), (-9, 7, 0), (12, -9, 0), (12, 9, 0), (-8, 0, .2), (11, -7, .13), (11, 7, .13))], TIP, 3)
        for j in (-1, 1):
            horn(T, g + o * 9 * K + w * j * 5.5 * K + V((0, 0, .08)), g + o * 27 * K + w * j * 11 * K + V((0, 0, .02)), 5.5 * K, TIP, 1)

# ================================================================ wings: three pieces each, purple glass between golden veins
TOPV = ((0, 5), (.12, 13), (.36, 19), (.52, 22), (.68, 25), (.84, 26), (.95, 21), (1, 9))
BOTV = ((0, -6), (.12, -19), (.36, -38), (.52, -43), (.68, -41), (.84, -31), (.95, -15), (1, -2))
lerp1 = lambda q, u: float(np.interp(u, [a for a, _ in q], [b for _, b in q]))
CUTS = ((0, .36), (.36, .68), (.68, 1))
for s, side in SIDES:
    o = P(s * 25, 848, 356)
    d = V((s * 118, 146, 123)).normalized()
    w = V((s * .42, .364, -.83))
    w = (d * w.dot(d) - w).normalized()                     # towards the leading edge, up
    nn = d.cross(w).normalized()
    LN = 236 * K
    pt = lambda u, f, lift=0: o + d * u * LN + w * (lerp1(TOPV, u) * (1 - f) + lerp1(BOTV, u) * f) * K + nn * (lift + .10 * sin(pi * f))
    par = 'Body_Main'
    for q, (nm, (u0, u1)) in enumerate(zip(('Base', 'Mid', 'Tip'), CUTS)):
        W = Part(f'Wing_{side}_{nm}', 'Wings', o + d * u0 * LN, par)
        par = W.name
        us = [u0 + (u1 - u0) * k / 4 for k in range(5)]
        fs = (0, .22, .48, .74, 1)

        def paint(i, k, sd, q=q):
            u = us[i] + .04
            if sd == 2:
                return ('gold', 1)
            blue = k * .30 + (.75 - u) * .9 > 1.05
            return ('glass', min(3, 1 + (i + k) % 2 + (k == 3))) if blue else ('violet', (1, 0, 1, 2)[k] + (i + k + q) % 2)
        sheet(W, [[pt(u, f) for f in fs] for u in us], .045, paint)
        line(W, [pt(u, 0) for u in us], 4.6 * K, GOLD, 6)
        line(W, [pt(u, 1) for u in us], 2.0 * K, GOLD, 5)
        line(W, [pt(u, .30 + .06 * sin(9 * u)) for u in us], 1.9 * K, GOLD, 5, 2.)
        if q:
            line(W, [pt(u, .64 - .05 * sin(8 * u)) for u in us], 1.7 * K, GOLD, 5, 2.)
        for u, f0, f1 in ((u0 + .06, 0, .32), (u0 + .17, .30, .64), (u0 + .10, .62, 1), (u0 + .27, 0, .32), (u0 + .29, .62, 1)):
            if u < .97 and (q or f0 < .6):
                line(W, [pt(u, f0), pt(u + .035, (f0 + f1) / 2), pt(u + .06, f1)] if u < .92 else [pt(u, f0), pt(u, f1)], 1.6 * K, GOLD, 4, 2.)
        if q == 2:
            line(W, [pt(1, f) for f in (0, .5, 1)], 2.4 * K, GOLD, 5)
        if q == 0:
            hull(W, [o + d * a * K + w * b * K + nn * c * K for a, b, c in ((-9, -8, -8), (-9, 8, -8), (-9, -8, 8), (-9, 8, 8), (12, -12, -7), (12, 14, -7), (12, -12, 7), (12, 14, 7), (28, -4, -4), (28, 12, -4), (28, -4, 4), (28, 12, 4))], GOLD, 3)
            ball(W, o - d * 4 * K, 13 * K, NAVY, 8, 5)

# ================================================================ golden magic
HIDE = []
for j in range(14):
    p = Part('Gold_Particle_%02d' % (j + 1), 'Magic_VFX', V((0, 0, .2)), ROOT)
    star4(p, (.12, .18, .09)[j % 3], ('magic', Same(.85)))
    HIDE.append(p.name)
p = Part('Aura_Ring', 'Magic_VFX', V((0, 0, .06)), ROOT)
torus(p, p.origin, (0, 0, 1), 2.5, .045, ('magic', Same(.35)), 24, 4, .03)
torus(p, p.origin, (0, 0, 1), 2.25, .025, ('magic', Same(.6)), 24, 4, .02)
for k in range(8):
    a = 2 * pi * k / 8
    rune(p, V((cos(a) * 2.38, sin(a) * 2.38, .07)), (0, 0, 1), SIGNS[('eye', 'ankh', 'sun', 'wave')[k % 4]], .16, .045, (cos(a), sin(a), 0), 'magic', 0, .03, .5, .9)
HIDE.append(p.name)
p = Part('Horn_Flash', 'Magic_VFX', V((0, 0, 0)), ROOT)
for k in range(14):
    a = 2 * pi * k / 14
    o = V((cos(a), 0, sin(a)))
    feather(p, o * .08, o * (1.0 if k % 2 else .6), .13, .07, (0, 1, 0), 'magic', 1.05, .35)
ball(p, p.origin, .28, ('magic', Same(1)), 8, 5)
HIDE.append(p.name)
p = Part('Shockwave', 'Magic_VFX', V((0, 0, 0)), ROOT)
for r, w in ((1.0, .06), (.8, .03)):
    torus(p, p.origin, (0, 1, 0), r, w, ('magic', Same(.55)), 22, 4, .03)
HIDE.append(p.name)
for s, side in SIDES:                                       # trails: of the horns in the charge, of the wing tips in the flight
    p = Part('Horn_Trail_' + side, 'Magic_VFX', V((0, 0, 0)), ROOT)
    tube(p, Curve([V((0, 0, 0)), V((0, 1.0, .06)), V((0, 2.0, .20))], UP, 5), [(0, .02, .02), (.15, .07, .05), (1, .004, .004)], ('magic', Same(.6)), 5)
    HIDE.append(p.name)
result = build(HIDE)
for s, side in SIDES:                                       # where each wing points and where its leading edge is, for the animations
    d = V((s * 118, 146, 123)).normalized()
    w = V((s * .42, .364, -.83))
    bpy.data.objects[f'Wing_{side}_Base']['along'], bpy.data.objects[f'Wing_{side}_Base']['lead'] = tuple(d), tuple((d * w.dot(d) - w).normalized())