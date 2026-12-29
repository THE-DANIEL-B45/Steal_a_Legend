"""Builds the Lava Elemental. 1 unit = 1 stud, faces -Y, +X is the right side of the front view.
Running it again replaces only this creature (and its animations: run animate_lava.py afterwards).
P(fx, sx, gy): pixels of the reference enlarged 3x: fx across the FRONT view, sx across the SIDE view (front to back), gy down.
Lava bodies are the joints; the basalt plates and their glowing seams are a child object of each one."""
import os
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = BL + r"\_Region3\Lava Elemental", 'Lava_Elemental', 'LE_', 'Lava_Elemental_Root'
PAL = {
    'basalt': ('2b2523', '3d3431', '51463f', '6b5d53'),
    'lava':   ('780f0e', '9f1912', 'c42a17', 'dd431e'),
    'hot':    ('d23a12', 'ec5416', 'ff7420', 'ff9430'),
    'crust':  ('3a1815', '55231d', '742f26', '924034'),
    'core':   ('ff9a1f', 'ffb938', 'ffd95e', 'fff2a8'),
}
MATERIAL = {'basalt': 'LE_Basalt', 'lava': 'LE_Molten_Lava', 'hot': 'LE_Hot_Lava', 'crust': 'LE_Dark_Crust', 'core': 'LE_Bright_Core'}
GLOW = {'lava': .22, 'hot': .6, 'core': 1.}
GRAD = {'seam': ('LE_Lava_Seams', [(0, 'c42817'), (.4, 'ee4f1a'), (.75, 'ff8420'), (1, 'ffbe42')], (0, 1.1)),
        'drip': ('LE_Lava_Seams', [(0, 'c92d18'), (.5, 'f5581c'), (1, 'ff9234')], (0, 1.5)),
        'flame': ('LE_Flame', [(0, 'ffe88a'), (.35, 'ffb52e'), (.7, 'ff6c1e'), (1, 'd9341a')], (-1.5, .3)),
        'crest': ('LE_Bright_Core', [(0, 'ff8a1a'), (.5, 'ffc23a'), (1, 'fff6b8')], (-1, .4))}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
K = .0069


def P(fx, sx, gy):
    return V(((fx - 872) * K, (sx - 960) * K, (1311 - gy) * K))


EMPTIES.append(('Anim_Corpo', P(872, 1010, 960), ROOT))
TREE, SKIP, SEATS = {}, [], {}


def tone(name, lo, hi, mid=1.5, k=1., var=.3):
    return lambda i, c, n: (name, max(lo, min(hi, int(round(mid + k * n.z + R.uniform(-var, var))))))


LAVA = tone('lava', 0, 3, 1.6, 1.0, .45)
BAS = tone('basalt', 0, 3, 1.5, 1.2, .35)
VIEW = {'F': (0, -1, 0), 'B': (0, 1, 0), 'S': (1, 0, 0), 'I': (-1, 0, 0), 'T': (0, 0, 1)}


def rocks_of(target):
    n = target.name + '_Rocks'
    if n not in PARTS:
        Part(n, 'Basalt_Plates', target.origin, target.name)
    return PARTS[n]


def plate(target, view, x, gy, rx, ry, h=.13, s=-1, top=None, tilt=0., sides=7):
    """basalt plate seated on the lava, with a glowing seam round it. x is fx for F and B, sx for S and I (mirrored by s for the +X side)"""
    if target.name not in TREE:
        TREE[target.name] = BVHTree.FromPolygons([tuple(v) for v in target.v], target.f)
    tree, d = TREE[target.name], V(VIEW[view])
    if view in 'SI':
        d = d * s
        o = P(872, x, gy)
        o.x = target.origin.x
    elif view == 'T':
        o = P(872 - s * (872 - x) * -1 if s > 0 else x, gy, 700)
    else:
        o = P(872 + s * (872 - x), 960, gy)
        o.y = target.origin.y
    hit = tree.ray_cast(o + d * 6, -d)
    if hit[0] is None:
        SKIP.append((target.name, view, x, gy))
        return
    c, n = hit[0], (hit[1] * .6 + d * .4).normalized()
    if hit[1].dot(d) < 0:
        n = d
    u = (V((0, 0, 1)) if abs(n.z) < .85 else V((0, -1, 0)))
    u = (u - n * u.dot(n)).normalized()
    u = Matrix.Rotation(rad(tilt + R.uniform(-9, 9)), 3, n) @ u
    w = u.cross(n)
    rx, ry = rx * K, ry * K
    SEATS.setdefault(target.name, []).append((c, n, min(rx, ry)))
    part, ring, q = rocks_of(target), [], [R.uniform(.86, 1.08) for _ in range(sides)]
    a0 = R.uniform(0, 1)

    def seat(p, lift):
        r = tree.ray_cast(p + n * .7, -n, 1.6)
        return (r[0] if r[0] else p - n * .12) + n * lift
    base, hi, inn, out = [], [], [], []
    for k in range(sides):
        a = 2 * pi * (k + a0) / sides
        e = w * cos(a) * rx * q[k] + u * sin(a) * ry * q[k]
        base += [seat(c + e, -.06), seat(c + e, .03)]
        hi.append(c + e * R.uniform(.62, .76) + n * h * R.uniform(.75, 1.05))
        inn.append(seat(c + e * .97, .05))
        m = 1 + .085 / max(.08, e.length)
        out.append(seat(c + e * m, .006))
    if top:                                          # tall pointed stones of the forearms
        hi = [p.lerp(c, .35) for p in hi] + [c + u * ry * top + n * h * 1.25]
    hull(part, base + hi, BAS, 5)
    for k in range(sides):
        j = (k + 1) % sides
        f = [out[k], out[j], inn[j], inn[k]]
        if (f[1] - f[0]).cross(f[2] - f[0]).dot(n) < 0:
            part.raw(f[::-1], [[0, 1, 2, 3]], [('seam', [1, 1, .1, .1])])
        else:
            part.raw(f, [[0, 1, 2, 3]], [('seam', [.1, .1, 1, 1])])


def thin(pts):
    """light version of stroke for the many small cracks: bright line that fades into the lava"""
    q = [V(p[:2]) for p in pts]
    nn = []
    for i in range(len(q)):
        a = (q[min(i + 1, len(q) - 1)] - q[max(i - 1, 0)]).normalized()
        nn.append(V((-a.y, a.x)) * pts[i][2])
    out = []
    for i in range(len(q) - 1):
        for s in (1, -1):
            a, b, c, d = (*q[i], 1), (*q[i + 1], 1), (*(q[i + 1] + nn[i + 1] * s), .1), (*(q[i] + nn[i] * s), .1)
            out += [[a, b, c], [a, c, d]]
    return out


def web(target, reach=1.0, most=2):
    """glowing cracks from each plate to its nearest neighbours"""
    done, S = set(), SEATS.get(target.name, [])
    for i, (a, n, r) in enumerate(S):
        near = sorted((((a - b).length - r - q), j) for j, (b, m, q) in enumerate(S) if j != i and n.dot(m) > .15)
        for gap, j in near[:most]:
            if gap > reach or (min(i, j), max(i, j)) in done:
                continue
            done.add((min(i, j), max(i, j)))
            b, m, _ = S[j]
            d = (n + m).normalized()
            u = d.cross(V((0, 0, 1)) if abs(d.z) < .9 else V((0, 1, 0))).normalized()
            w = u.cross(d)
            if w.z < 0 or (abs(w.z) < 1e-6 and w.y > 0):
                w = -w
            side = (b - a).cross(d).normalized() * R.uniform(-.09, .09)
            pts = [(q.dot(u), q.dot(w), t) for q, t in ((a, .08), (a.lerp(b, .5) + side, .11), (b, .08))]
            decal(rocks_of(target), target, thin(pts), d, u, 'seam', .010, .05)


def hang(part, target, p, L, r=.055):
    """drop that starts on the skin of the body nearest to p"""
    if target.name not in TREE:
        TREE[target.name] = BVHTree.FromPolygons([tuple(v) for v in target.v], target.f)
    c, n = TREE[target.name].find_nearest(p)[:2]
    drip(part, c + n * r * .3, L, r)


def drip(part, p, L, r=.055, lean=0.):
    """hanging drop: a thin neck and a heavy end"""
    p = V(p)
    cur = Curve([p + V((0, 0, .10)), p - V((0, 0, L * .4)), p + V((lean, 0, -L))], (0, -1, 0), 4)
    rows = [(0, 1.7), (.18, 1.05), (.55, .72), (.76, 1.05), (.88, 1.35), (.97, .95), (1, .35)]
    tube(part, cur, [(x, r * q, r * q) for x, q in rows], rows_grad('drip', [0, .15, .4, .7, .9, 1, 1], 6), 6)


def tongue(part, pts, w, th=.5):
    cur = Curve([V(p) for p in pts], (0, -1, 0), 4)
    rows = [(0, .55), (.16, 1), (.38, .92), (.62, .58), (.84, .26), (1, .03)]
    tube(part, cur, [(x, w * q * th, w * q) for x, q in rows], rows_grad('flame', [0, .12, .35, .6, .82, 1], 5), 5)


def flow(part, target, pts, d=(0, -1, 0)):
    """stream of brighter lava on the body: [(world x, gy, width)]"""
    decal(part, target, stroke([(x, (1311 - gy) * K, w) for x, gy, w in pts], .06), d, (1, 0, 0), 'seam', .012, .05)


# ================================================================ torso
PEL = Part('Pelvis', 'Lava_Body', P(872, 1010, 960), 'Anim_Corpo')
loft(PEL, [[P(872 + w * sq(2 * pi * k / 12, .85)[1], (a + b) / 2 - (b - a) / 2 * sq(2 * pi * k / 12, .85)[0], gy) for k in range(12)] for gy, w, a, b in
           ((880, 138, 905, 1130), (930, 150, 890, 1145), (985, 128, 905, 1140), (1030, 70, 945, 1100))], LAVA)
TOR = Part('Torso', 'Lava_Body', P(872, 1010, 900), 'Pelvis')
rr = []
for gy, w, a, b in ((925, 128, 915, 1120), (885, 143, 880, 1145), (835, 158, 842, 1162), (775, 208, 795, 1175), (705, 246, 772, 1172), (630, 250, 778, 1150), (565, 226, 800, 1115), (510, 182, 830, 1078), (468, 118, 868, 1030), (448, 60, 905, 990)):
    rr.append([P(872 + w * sq(2 * pi * k / 16, .85)[1] * R.uniform(.98, 1.02), (a + b) / 2 - (b - a) / 2 * sq(2 * pi * k / 16, .85)[0], gy + R.uniform(-5, 5)) for k in range(16)])
Z = lambda gy: (1311 - gy) * K
hotz = lambda c: Z(935) < c.z < Z(815) and c.y < P(0, 960, 0).y and abs(c.x) < 1.0
loft(TOR, rr, lambda i, c, n: tone('hot', 0, 3, 1.6, 1.3, .5)(i, c, n) if hotz(c) else tone('hot', 0, 2, .8, .6, .5)(i, c, n) if n.y > .5 and abs(c.x) < .5 and c.z > Z(800) else LAVA(i, c, n))
for s in (-1, 1):                                    # numbers are the image-left side; s = 1 mirrors them
    plate(TOR, 'F', 762, 742, 88, 74, .26, s, tilt=-12 * s)
    plate(TOR, 'F', 742, 838, 52, 22, .10, s, tilt=-22 * s)
    plate(TOR, 'F', 790, 800, 38, 16, .06, s, tilt=-16 * s)
    plate(TOR, 'F', 716, 590, 40, 34, .16, s)
    plate(TOR, 'T', 742, 965, 58, 60, .42, s)
    plate(TOR, 'S', 1090, 800, 40, 46, .14, s)
    plate(TOR, 'S', 900, 800, 46, 40, .14, s)
plate(TOR, 'F', 806, 893, 21, 19, .08, -1, tilt=30)
plate(TOR, 'F', 814, 868, 17, 14, .07, 1, tilt=-30)
for x, gy, a, b, h in ((1004, 610, 62, 64, .24), (762, 556, 70, 62, .28), (980, 505, 36, 28, .16), (944, 726, 28, 34, .13), (816, 722, 22, 27, .10), (718, 668, 36, 42, .16), (1000, 712, 20, 26, .1), (940, 852, 12, 14, .06), (808, 850, 12, 14, .06), (842, 500, 26, 14, .08)):
    plate(TOR, 'B', x if x < 872 else 2 * 872 - x, gy, a, b, h, -1 if x < 872 else 1)
TF = Part('Lava_Flows', 'Lava_Seams', TOR.origin, 'Torso')
flow(TF, TOR, [(0, 690, .10), (0, 740, .26), (0, 800, .22), (0, 850, .16), (0, 905, .05)])
flow(TF, TOR, [(-.85, 800, .03), (-.45, 818, .09), (0, 810, .12), (.45, 818, .09), (.85, 800, .03)])
flow(TF, TOR, [(-.55, 850, .03), (-.28, 872, .10), (.02, 905, .16), (.32, 880, .10), (.6, 850, .03)])
B = (0, 1, 0)
flow(TF, TOR, [(0, 480, .12), (0, 560, .38), (-.02, 650, .24), (.02, 760, .16), (0, 860, .12), (0, 915, .22)], B)
flow(TF, TOR, [(.22, 590, .05), (.42, 640, .12), (.62, 700, .10), (.66, 790, .08), (.62, 840, .13)], B)
flow(TF, TOR, [(-.22, 610, .05), (-.40, 650, .13), (-.55, 710, .10), (-.50, 800, .08), (-.52, 850, .12)], B)
for x, gy, a, b in ((800, 648, 20, 16), (668, 690, 20, 30), (840, 545, 15, 13)):
    for s in (-1, 1):
        plate(TOR, 'F', x, gy, a, b, .09, s)
plate(TOR, 'B', 720, 800, 24, 34, .12, -1)
plate(TOR, 'B', 716, 806, 26, 32, .12, 1)
web(TOR, 1.1)
TD = Part('Torso_Drips', 'Lava_Drips', TOR.origin, 'Torso')
for x, sx, gy, L in ((753, 800, 712, .30), (1003, 802, 672, .28), (872, 800, 806, .42), (690, 860, 815, .32), (1052, 870, 808, .24), (792, 886, 905, .52), (955, 886, 900, .50),
                     (790, 1160, 880, .34), (872, 1168, 868, .42), (960, 1160, 830, .30)):
    hang(TD, TOR, P(x, sx, gy), L, .055 if L < .4 else .065)
# basalt hips
for a in ('front', 'back'):
    pr = rocks_of(PEL)
    if a == 'front':
        hull(pr, [P(872 + x, sx, gy) for x, sx, gy in ((-72, 885, 958), (72, 885, 958), (-60, 868, 975), (60, 868, 975), (-38, 862, 1018), (38, 862, 1018), (-28, 880, 1052), (28, 880, 1052), (0, 858, 995), (-62, 960, 975), (62, 960, 975), (-30, 960, 1055), (30, 960, 1055), (0, 868, 950))], BAS, 5)
    else:
        for s in (-1, 1):
            rock(pr, P(872 + s * 66, 1125, 985), (84 * K, 62 * K, 74 * K), BAS, 20, 3 + s)
    for s in (-1, 1):
        if a == 'front':
            rock(pr, P(872 + s * 140, 1010, 930), (30 * K, 88 * K, 34 * K), BAS, 18, 6 + s)

# ================================================================ head
NK = Part('Neck', 'Lava_Body', P(872, 840, 600), 'Torso')
tube(NK, Curve([P(872, 900, 590), P(872, 820, 585), P(872, 745, 575)], (0, 0, 1)), [(0, .85, .95), (.5, .72, .78), (1, .55, .55)], LAVA, 10)
HD = Part('Head', 'Head', P(872, 775, 590), 'Neck')
rr = []
for gy, w, a, b in ((612, 80, 640, 800), (585, 93, 628, 806), (545, 97, 634, 812), (500, 92, 650, 816), (462, 72, 680, 812), (440, 36, 715, 795)):
    rr.append([P(872 + w * sq(2 * pi * k / 12, .8)[1], (a + b) / 2 - (b - a) / 2 * sq(2 * pi * k / 12, .8)[0], gy) for k in range(12)])
loft(HD, rr, lambda i, c, n: tone('lava', 0, 3, 1.2, 1.2, .4)(i, c, n) if c.z > Z(470) or n.y > .3 else tone('crust', 0, 3, 1.4, 1.2, .3)(i, c, n))
FA = Part('Face_Rocks', 'Head', HD.origin, 'Head')
MO = Part('Mouth_Glow', 'Face', HD.origin, 'Head')
EY = Part('Eyes_and_Crest', 'Face', HD.origin, 'Head')
JW = Part('Jaw', 'Head', P(872, 770, 625), 'Head')
CR = tone('crust', 0, 3, 1.5, 1.2, .3)
FB = lambda i, c, n: BAS(i, c, n) if R.random() < .75 else CR(i, c, n)
hull(MO, [P(x, sx, gy) for x in (826, 918) for sx, gy in ((640, 600), (652, 668), (740, 600), (740, 668))], tone('core', 1, 3, 2, 0, .8), 1)
disc(MO, P(872, 633, 636), (0, -1, 0), .26, .17, ('core', 3), .04, n=10)
for s in (-1, 1):
    X = lambda x: 872 + s * (872 - x)
    # brow, cheekbone, muzzle and jaw
    hull(FA, [P(X(x), sx, gy) for x, sx, gy in ((784, 668, 512), (778, 720, 525), (792, 640, 548), (868, 606, 578), (868, 612, 556), (820, 628, 522), (868, 640, 552), (800, 700, 545), (868, 650, 580), (846, 618, 540))], FB, 5)
    hull(FA, [P(X(x), sx, gy) for x, sx, gy in ((782, 650, 570), (770, 760, 560), (780, 740, 640), (796, 636, 592), (806, 640, 622), (788, 690, 640), (800, 720, 585), (784, 780, 600))], FB, 5)
    hull(FA, [P(X(x), sx, gy) for x, sx, gy in ((872, 604, 580), (872, 612, 612), (838, 614, 590), (812, 630, 600), (808, 640, 622), (840, 620, 618), (872, 680, 582), (820, 680, 606), (858, 598, 590))], FB, 5)
    hull(JW, [P(X(x), sx, gy) for x, sx, gy in ((784, 700, 618), (780, 770, 610), (792, 655, 648), (806, 640, 690), (826, 632, 712), (812, 700, 708), (800, 760, 690), (806, 655, 640), (838, 640, 690), (820, 750, 650))], FB, 5)
    hull(JW, [P(X(x), sx, gy) for x, sx, gy in ((872, 622, 672), (872, 628, 722), (838, 626, 676), (826, 632, 712), (872, 720, 676), (832, 720, 712), (846, 622, 720))], FB, 5)
    for x, L in ((858, 20), (836, 27), (816, 22)):       # teeth cut from the rock
        spike(FA, P(X(x), 624, 606), P(X(x + 1), 618, 612 + L), .075, .06, (0, -1, 0), CR)
    for x, L in ((850, 24), (826, 34), (806, 40)):
        spike(JW, P(X(x), 634, 682), P(X(x + 1), 626, 682 - L), .075, .06, (0, -1, 0), CR)
    # eyes: slanted almonds, bright core
    for pts, col, sx in ((((804, 548), (832, 556), (858, 580), (838, 588), (812, 580)), ('hot', 3), 618), (((810, 555), (832, 562), (852, 579), (837, 584), (816, 576)), ('core', 3), 613)):
        a = [P(X(x), sx + (872 - x) * .16, gy) for x, gy in pts]
        EY.solid(a + [p + V((0, .16, 0)) for p in a], [list(range(5)), [5, 6, 7, 8, 9]] + [[k, (k + 1) % 5, 5 + (k + 1) % 5, 5 + k] for k in range(5)], col)
    spike(HD, P(X(836), 735, 452), P(X(826), 745, 408), .12, .10, (0, -1, 0), lambda i, c, n: ('lava', 3 if n.z > 0 else 2), .02)
    spike(HD, P(X(798), 745, 500), P(X(782), 760, 452), .10, .10, (0, -1, 0), lambda i, c, n: ('lava', 2), .02)
c = [P(872, 636, 508), P(872, 652, 462), P(898, 648, 508), P(872, 628, 554), P(846, 648, 508), P(872, 700, 508)]
f = [[0, 1, 2], [0, 2, 3], [0, 3, 4], [0, 4, 1], [5, 1, 2], [5, 2, 3], [5, 3, 4], [5, 4, 1]]
rim = [P(872, 645, 508)] + [P(872, 645, 508) + (p - P(872, 645, 508)) * 1.28 + V((0, .05, 0)) for p in c[1:]]
EY.solid(rim, f, tone('crust', 0, 1, .5))
EY.solid([p + V((0, -.03, 0)) for p in c], f, ('crest', {0: 1, 1: .45, 2: .25, 3: .45, 4: .25, 5: 0}))
drip(rocks_of(JW), P(842, 636, 716), .30, .05)
drip(rocks_of(JW), P(905, 650, 712), .20, .045)

# ================================================================ arms
for s, side in ((-1, 'Right'), (1, 'Left')):
    X = lambda x: 872 + s * (872 - x)
    A, B_, C = P(X(612), 955, 600), P(X(474), 1020, 765), P(X(408), 945, 1000)
    UA = Part('%s_Upper_Arm' % side, 'Arms', A, 'Torso')
    rock(UA, A + V((0, 0, .05)), (.62, .66, .62), LAVA, 34, 3)
    tube(UA, Curve([A, A.lerp(B_, .5) + V((0, .03, .04)), B_], (0, -1, 0)), [(0, .60, .60), (.35, .66, .64), (.75, .62, .58), (1.08, .46, .45)], LAVA, 10)
    FO = Part('%s_Forearm' % side, 'Arms', B_, UA.name)
    tube(FO, Curve([B_, B_.lerp(C, .45) + V((s * .06, .04, 0)), C], (0, -1, 0)), [(-.12, .40, .40), (.06, .60, .56), (.30, .74, .69), (.62, .66, .62), (1.02, .44, .42)], LAVA, 12)
    HA = Part('%s_Hand' % side, 'Hands', C, FO.name)
    rock(HA, P(X(412), 918, 1048), (.40, .50, .46), tone('crust', 1, 3, 2, .8, .5), 26, 4)
    FI = Part('%s_Fingers' % side, 'Hands', P(X(388), 915, 1082), HA.name)
    TH = Part('%s_Thumb' % side, 'Hands', P(X(462), 880, 1015), HA.name)

    def seg(part, pts, w, cols):
        for k, (a, b) in enumerate(zip(pts, pts[1:])):
            a, b, ww = P(X(a[0]), a[1], a[2]), P(X(b[0]), b[1], b[2]), w * (1 - .13 * k)
            d = (b - a) * .06
            tube(part, Curve([a - d, a.lerp(b, .5), b + d], (0, -1, 0), 2), [(0, ww * .85, ww * .85), (.3, ww * 1.06, ww * 1.06), (.8, ww, ww), (1, ww * .78, ww * .78)], cols[k], 6)
            if k:
                rock(part, a, (ww * .86,) * 3, ('hot', 1), 10, k)
    for j in range(4):
        x, dy, L = 846 + 47 * j, (j - 1.5) * 4, (0, 10, 6, -10)[j]
        seg(FI, [(382, x, 1066), (374, x - 4, 1118 + L * .5), (404, x - 10 + dy, 1158 + L), (452, x - 14 + dy, 1176 + L)], .20, (CR, BAS, BAS))
        rock(rocks_of(FI), P(X(366), x, 1072), (.12, .13, .18), BAS, 12, j)
    seg(TH, [(432, 892, 1022), (512, 862, 1034), (538, 856, 1090)], .21, (CR, BAS))
    rock(rocks_of(TH), P(X(506), 848, 1006), (.19, .13, .13), BAS, 12, 9)
    # shoulder and upper arm
    for v, x, gy, a, b, h, top in (('S', 935, 600, 74, 64, .30, 0), ('F', 630, 632, 44, 42, .17, 0), ('F', 580, 762, 46, 36, .17, 0), ('F', 552, 678, 18, 24, .10, 0), ('S', 1055, 706, 40, 40, .17, 0),
                                   ('S', 905, 700, 32, 26, .13, 0), ('F', 690, 545, 30, 26, .12, 0), ('T', 612, 1010, 46, 38, .20, 0), ('B', 566, 706, 72, 60, .22, 0), ('B', 640, 610, 40, 36, .14, 0)):
        plate(UA, v, x, gy, a, b, h, s, top, tilt=(18 * s if v in 'FB' else 0))
    # tall pointed stones outside the forearm
    for v, x, gy, a, b, h, top in (('S', 1000, 850, 54, 62, .24, 1.30), ('S', 975, 962, 40, 50, .20, 1.18), ('S', 905, 915, 24, 42, .13, 0), ('S', 1085, 895, 24, 42, .13, 0), ('F', 446, 885, 27, 50, .14, 0),
                                   ('F', 512, 846, 20, 34, .10, 0), ('F', 414, 968, 18, 26, .10, 0), ('F', 478, 962, 16, 22, .08, 0), ('I', 1000, 890, 40, 48, .14, 0), ('B', 484, 826, 30, 36, .14, 0),
                                   ('B', 424, 930, 27, 42, .14, 0), ('B', 510, 912, 34, 40, .13, 0)):
        plate(FO, v, x, gy, a, b, h, s, top)
    for v, x, gy, a, b in (('F', 520, 700, 20, 22), ('B', 520, 790, 18, 22), ('T', 640, 900, 30, 26), ('S', 1010, 780, 26, 20)):
        plate(UA, v, x, gy, a, b, .11, s)
    for v, x, gy, a, b in (('F', 480, 805, 22, 26), ('F', 540, 925, 18, 28), ('B', 462, 990, 18, 20), ('S', 930, 800, 24, 28)):
        plate(FO, v, x, gy, a, b, .11, s)
    web(UA)
    web(FO)
    plate(HA, 'F', 418, 1040, 20, 20, .08, s)
    plate(HA, 'S', 925, 1035, 34, 26, .09, s)
    dr = Part('%s_Arm_Drips' % side, 'Lava_Drips', A, UA.name)
    hang(dr, UA, P(X(625), 945, 800), .62 + .05 * s, .068)
    hang(dr, UA, P(X(596), 1010, 820), .30, .05)
    hang(dr, UA, P(X(560), 1000, 842), .20, .045)
    dr = Part('%s_Forearm_Drips' % side, 'Lava_Drips', B_, FO.name)
    hang(dr, FO, P(X(570), 1000, 885), .46, .06)
    hang(dr, FO, P(X(530), 960, 960), .26, .05)
    dr = rocks_of(FI)
    drip(dr, P(X(438), 875, 1172), .42, .055)
    drip(rocks_of(TH), P(X(541), 856, 1098), .28, .05)
    # little flame over the elbow stone
    fl = Part('Flame_%s_Forearm' % side, 'Flames', P(X(392), 1010, 760), FO.name)
    tongue(fl, [P(X(392), 1010, 768), P(X(384), 1008, 735), P(X(406), 1008, 705), P(X(418), 1010, 672)], .13)
    tongue(fl, [P(X(402), 1030, 768), P(X(414), 1034, 748), P(X(408), 1034, 725)], .08)
    rock(fl, P(X(436), 1012, 652), (.035, .03, .07), ('core', 0), 8, 1)
# the big fire is on her left shoulder only, as in the reference
SF = [((1165, 545), (1178, 500), (1150, 478), (1160, 440), 0), ((1135, 548), (1118, 515), (1128, 495), (1120, 470), 22), ((1190, 556), (1206, 525), (1192, 500), (1205, 480), -16), ((1150, 560), (1140, 530), (1152, 510), (1140, 488), -40)]
for j, (a, b, c, d, dy) in enumerate(SF):
    fl = Part('Flame_Shoulder_%d' % (j + 1), 'Flames', P(a[0] - 8, 985 + dy, a[1] + 6), 'Left_Upper_Arm')
    tongue(fl, [P(q[0] - 8, 985 + dy, q[1]) for q in (a, b, c, d)], .24 if j == 0 else .17)

# ================================================================ legs: the right foot steps ahead, the left one stays back
for s, side, sf in ((-1, 'Right', 905), (1, 'Left', 1150)):
    X = lambda x: 872 + s * (872 - x)
    A, B_, C = P(X(768), 1015, 975), P(X(700), (1015 + sf) / 2 - 26, 1120), P(X(676), sf, 1240)
    UL = Part('%s_Upper_Leg' % side, 'Legs', A, 'Pelvis')
    tube(UL, Curve([A + V((-s * .05, 0, .12)), A.lerp(B_, .5) + V((s * .03, -.03, 0)), B_], (0, -1, 0)), [(0, .46, .46), (.35, .52, .50), (.75, .47, .45), (1.06, .38, .37)], LAVA, 10)
    LL = Part('%s_Lower_Leg' % side, 'Legs', B_, UL.name)
    tube(LL, Curve([B_, B_.lerp(C, .5) + V((0, .04, 0)), C], (0, -1, 0)), [(-.10, .32, .32), (.12, .44, .43), (.5, .44, .43), (1.06, .42, .40)], LAVA, 10)
    FT = Part('%s_Foot' % side, 'Legs', C, LL.name)
    rr = []
    for z, r, lobe in ((.56, .40, 0), (.40, .47, .03), (.24, .62, .06), (.13, .86, .13), (.075, 1.02, .17), (0, 1.05, .18)):
        ring = []
        for k in range(16):
            a = 2 * pi * k / 16
            q = r + lobe * (sin(3 * a + 1.3 * s) + .6 * sin(5 * a + .7))
            ring.append(V((C.x + s * .04 + q * .98 * sin(a), C.y - .02 - q * cos(a), z)))
        rr.append(ring)
    loft(FT, rr, lambda i, c, n: ('lava', 0) if c.z < .05 else tone('lava', 0, 3, 1.2, 1.4, .5)(i, c, n) if R.random() < .82 or c.z > .5 else ('hot', 1))
    d = sf - 1015
    for v, x, gy, a, b, h in (('F', 716, 985, 26, 34, .13), ('F', 672, 1026, 24, 40, .13), ('F', 738, 1046, 18, 24, .10), ('F', 778, 1022, 22, 30, .11), ('F', 680, 1092, 24, 24, .11), ('S', 1015 + d * .25, 1035, 34, 46, .17),
                              ('S', 960 + d * .2, 1000, 22, 34, .12), ('B', 716, 1040, 36, 40, .13), ('B', 766, 1050, 22, 30, .1), ('S', 1062 + d * .3, 1080, 22, 26, .11)):
        plate(UL, v, x, gy, a, b, h, s, tilt=14 * s)
    for v, x, gy, a, b, h in (('F', 672, 1158, 34, 36, .16), ('F', 728, 1160, 18, 26, .10), ('F', 700, 1212, 15, 18, .08), ('S', sf - 10, 1160, 26, 36, .14), ('S', sf + 46, 1195, 20, 28, .11), ('I', sf, 1180, 26, 40, .12),
                              ('B', 690, 1158, 32, 38, .15), ('B', 655, 1212, 16, 22, .09), ('B', 736, 1186, 17, 28, .1)):
        plate(LL, v, x, gy, a, b, h, s)
    for v, x, gy, a, b, h in (('F', 648, 1258, 24, 14, .09), ('F', 716, 1262, 15, 11, .07), ('S', sf + 30, 1255, 20, 14, .08), ('B', 700, 1258, 20, 13, .07)):
        plate(FT, v, x, gy, a, b, h, s, sides=6)
    web(UL, .7)
    web(LL, .7)
    web(FT, .8)
    dr = Part('%s_Leg_Drips' % side, 'Lava_Drips', A, UL.name)
    hang(dr, UL, P(X(818), 1000, 1060), .52 + .05 * s, .06)
    hang(dr, UL, P(X(790), 1040, 1090), .22, .045)

# ================================================================ floating chunks and falling pieces
FXG = 'Effects'
for j, (x, sx, gy, r, kind) in enumerate(((578, 1010, 482, .12, 'r'), (1088, 1050, 418, .075, 'r'), (664, 1000, 418, .085, 'e'), (1182, 1010, 442, .05, 'e'))):
    p = Part('Floating_%d' % (j + 1), FXG, P(x, sx, gy), 'Anim_Corpo')
    if kind == 'r':
        rock(p, p.origin, (r * 1.1, r, r * 1.2), BAS, 11, j)
    else:
        rock(p, p.origin, (r * .7, r * .6, r * 1.4), ('core', 0), 9, j, rot := Matrix.Rotation(rad(25), 3, 'Y'))
HIDE = []
for j in range(12):
    p = Part('Lava_Drop_%02d' % (j + 1), FXG, V((0, 0, .2)), ROOT)
    q = .85 + .3 * R.random()
    tube(p, Curve([V((0, 0, .06)), V((0, 0, .2)), V((0, 0, .38))], (0, -1, 0), 3), [(0, .04 * q, .04 * q), (.2, .095 * q, .095 * q), (.45, .085 * q, .085 * q), (.75, .04 * q, .04 * q), (1, .008, .008)], rows_grad('drip', [1, 1, .8, .5, .3], 6), 6)
    HIDE.append(p.name)
for j in range(10):
    p = Part('Rock_Flake_%02d' % (j + 1), FXG, V((0, 0, .1)), ROOT)
    q = R.uniform(.07, .12)
    rock(p, p.origin, (q * 1.1, q * .8, q), BAS, 10, 40 + j)
    HIDE.append(p.name)
result = build(HIDE)
result['skipped'] = SKIP
