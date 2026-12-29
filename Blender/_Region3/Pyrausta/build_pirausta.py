"""Builds Pirausta, the fire moth. 1 unit = 1 stud, faces -Y, +X is the right side of the front view.
Running it again replaces only this creature (and its animations: run animate_pirausta.py afterwards).
P(fx, sx, gy): pixels of the reference enlarged 4x: fx across the FRONT view, sx across the SIDE view (front to back), gy down.
Two wings, one per side; the lower lobe is a child of its wing, so it can lag behind."""
import os
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = BL + r"\_Region3\Pyrausta", 'Pirausta', 'PI_', 'Pirausta_Root'
PAL = {
    'crim':   ('560c12', '741217', '92181b', 'b0221f'),
    'red':    ('a51b17', 'c3291b', 'da3921', 'ee552e'),
    'orange': ('e24a0c', 'f66a12', 'ff871c', 'ffa230'),
    'leg':    ('540d14', '701319', '8f1c1e', 'b52b22'),
    'eye':    ('ff9c14', 'ffbe1e', 'ffd944', 'fff4a8'),
}
MATERIAL = {'crim': 'PI_Crimson_Body', 'red': 'PI_Bright_Red_Plates', 'orange': 'PI_Orange_Body', 'leg': 'PI_Dark_Red_Legs', 'eye': 'PI_Luminous_Eyes'}
GLOW = {'orange': .45, 'eye': .8}
GRAD = {'blaze': ('PI_Wing_Flames', [(0, 'ff5a10'), (.45, 'ff8a10'), (.8, 'ffb51a'), (1, 'ffcc28')], (-.8, 1.05)),
        'ember': ('PI_Wing_Dark_Red', [(0, '5e0c13'), (.35, '99151a'), (.7, 'd92f14'), (1, 'ff5c14')], (.3, 1.9)),
        'tips':  ('PI_Flame_Tips', [(0, '8a171a'), (.3, 'e84a14'), (.6, 'ff8c14'), (1, 'ffca2a')], (.15, 1.1))}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
from mathutils.geometry import tessellate_polygon
K = .0043


def P(fx, sx, gy):
    return V(((fx - 988) * K, (sx - 600) * K, (1105 - gy) * K))


def tone(name, lo, hi, mid=1.5, k=1., var=.3):
    return lambda i, c, n: (name, max(lo, min(hi, int(round(mid + k * n.z + R.uniform(-var, var))))))


EMPTIES.append(('Anim_Corpo', P(988, 560, 800), ROOT))
RED, CRIM, ORG, LEG = tone('red', 0, 3, 1.6, 1.2, .4), tone('crim', 0, 3, 1.5, 1.2, .35), tone('orange', 0, 3, 1.4, 1.1, .4), tone('leg', 0, 3, 1.5, 1.2, .35)

# ================================================================ thorax
TH = Part('Thorax', 'Thorax', P(988, 560, 800), 'Anim_Corpo')
loft(TH, [[P(988 + w * sq(2 * pi * k / 12, .9)[1], (a + b) / 2 - (b - a) / 2 * sq(2 * pi * k / 12, .9)[0], gy) for k in range(12)] for gy, w, a, b in
          ((1000, 62, 520, 690), (950, 128, 420, 760), (860, 172, 372, 790), (760, 178, 372, 780), (670, 150, 390, 720), (600, 108, 400, 640), (545, 52, 430, 560))], CRIM)
PL = Part('Thorax_Plates', 'Body_Plates', TH.origin, 'Thorax')
for y0, y1, w, sx, col in ((835, 948, 122, 362, RED), (905, 1008, 104, 400, CRIM), (965, 1052, 74, 452, CRIM)):      # chest shields, point down
    hull(PL, [P(988 + s * w, sx + 45, y0) for s in (-1, 1)] + [P(988 + s * w * .8, sx + 42, (y0 + y1) / 2) for s in (-1, 1)] +
         [P(988, sx, y0 - 10), P(988, sx + 4, (y0 + y1) / 2), P(988, sx + 38, y1), P(988, sx + 130, y0), P(988, sx + 140, y1 - 25), P(988 + w * .8, sx + 130, y0), P(988 - w * .8, sx + 130, y0)], col, 4)
for s in (-1, 1):                                      # shoulder shells
    rock(PL, P(988 + s * 172, 452, 762), (56 * K, 74 * K, 100 * K), RED, 20, 3)
    rock(PL, P(988 + s * 160, 590, 800), (48 * K, 82 * K, 92 * K), CRIM, 18, 5)
for j, (sx, gy, col) in enumerate(((455, 548, CRIM), (530, 566, RED), (620, 612, CRIM))):                           # back shields
    hull(PL, [P(988 + s * w, sx + d, gy + h) for s in (-1, 1) for w, d, h in ((104, -40, 62), (112, 40, 74), (50, -45, 8), (54, 60, 12))] + [P(988, sx - 50, gy - 14), P(988, sx + 95, gy + 6), P(988, sx, gy + 90)], col, 4)
RF = Part('Collar_Ruff', 'Thorax', P(988, 400, 690), 'Thorax')
for x, L, sx in ((0, 190, 306), (-74, 142, 316), (74, 142, 316), (-136, 118, 352), (136, 118, 352)):
    a, b = P(988 + x * .92, sx + 26, 668), P(988 + x * 1.03, sx - 6, 678 + L)
    d = V((x * .012, -1, .1)).normalized()
    e = V((0, 0, 1)).cross(d).normalized()
    m = a.lerp(b, .42)
    w = 62 * K
    pts = [a + e * w * .9, a - e * w * .9, m + e * w * 1.1, m - e * w * 1.1, m + d * .10, b, a + d * .06, a - d * .22, m - d * .16]
    hull(RF, pts, lambda i, c, n: ('orange', max(1, min(3, int(round(2.0 + n.z + R.uniform(-.5, .5)))))), 3)

# ================================================================ abdomen
AC = Curve([P(988, 640, 720), P(988, 790, 755), P(988, 960, 835), P(988, 1120, 905), P(988, 1268, 968)], (0, 0, 1))
rad_a = lambda x: float(np.interp(x, (0, .2, .45, .68, .85, 1), (.50, .62, .66, .55, .36, .02)))
par, NA = 'Thorax', 5
INFO = {}
for i in range(NA):
    x0, x1 = i / NA, (i + 1) / NA
    p = Part('Abdomen_%d' % (i + 1), 'Abdomen', AC.at(x0 + .02)[0], par)
    L = x1 - x0
    last = i == NA - 1
    rows = [(x0 - L * .28, rad_a(x0) * .80), (x0 + L * .12, rad_a(x0 + L * .12) * .97), (x0 + L * .72, rad_a(x0 + L * .72) * 1.06), (x1 + L * .10, rad_a(x1) * (1.06 if not last else 1))]
    base = ('red', 'orange', 'red', 'orange', 'crim')[i]

    def col(k, c, n, i=i, base=base):
        r, q = divmod(k, 12)
        if base == 'red' and r == 2 and n.z > -.2:
            return 'orange', 2 if n.z > .3 else 1
        if base == 'orange' and n.z < -.3:
            return 'red', 0
        if n.z < -.45:
            return 'crim', 1
        return base, max(0, min(3, int(round((1.5 if base != 'orange' else 1.2) + n.z + R.uniform(-.35, .35)))))
    rr = []
    for x, r in rows:
        c, t, u, sd = AC.at(x)
        ring = []
        for k in range(12):
            a, b = sq(2 * pi * k / 12, .95)
            v = max(0, a) ** 2 * .16 * (x > x0 + L * .5) * (not last)       # the edge of each plate runs to a point on top
            ring.append(c + u * a * r * .92 + sd * b * r + t * v)
        rr.append(ring)
    loft(p, rr, col)
    par = p.name

# ================================================================ head
HD = Part('Head', 'Head', P(988, 400, 610), 'Thorax')
hr = []
for gy, w, a, b in ((716, 58, 160, 290), (694, 132, 134, 335), (640, 194, 121, 398), (565, 213, 124, 438), (490, 198, 142, 428), (430, 152, 172, 392), (386, 84, 214, 342), (364, 20, 262, 296)):
    ring = []
    for k in range(14):
        c, s = sq(2 * pi * k / 14, .92)
        ring.append(P(988 + w * s, (a + b) / 2 - (b - a) / 2 * c, gy + (12 * max(0, c) * (gy > 650))))
    hr.append(ring)
loft(HD, hr, lambda i, c, n: ('red', max(0, min(3, int(round(1.7 + 1.1 * n.z - (.6 if n.y > .3 else 0) + (.5 if abs(c.x) < .3 and c.z > 1.9 and n.y < 0 else 0) + R.uniform(-.3, .3)))))))
FA = Part('Face', 'Head', HD.origin, 'Head')
EY = Part('Eyes', 'Eyes', HD.origin, 'Head')
LD = Part('Eyelids', 'Eyes', HD.origin, 'Head')
tree = BVHTree.FromPolygons([tuple(v) for v in HD.v], HD.f)
for s in (-1, 1):
    d = V((s * .66, -.75, .03)).normalized()
    c = tree.ray_cast(P(988 + s * 128, -600, 578), V((0, 1, 0)))[0]
    u = (V((0, 0, 1)) - d * d.z).normalized()
    e = u.cross(d)
    e = e if e.x * s > 0 else -e                        # outwards
    a = rad(13)                                         # leaf shape: round top leaning out, bottom towards the nose
    uu, ee = u * cos(a) + e * sin(a), e * cos(a) - u * sin(a)

    def leaf(part, r, h, depth, front, color, dx=0., dz=0., n=14, center=None):
        v, o = [], c + ee * dx + uu * dz
        for q, z in ((1, -.26), (1, front * .25), (.72, front * .85)):
            for k in range(n):
                t = 2 * pi * k / n
                y = sin(t)
                w = cos(t) * (1 - .30 * max(0, -y) ** 1.5)
                v.append(o + ee * w * r * q + uu * y * h * q * (1.10 if y < 0 else .95) + d * z)
        v.append(o + d * front)
        f = [[j * n + k, j * n + (k + 1) % n, j * n + n + (k + 1) % n, j * n + n + k] for j in (0, 1) for k in range(n)] + [[2 * n + k, 2 * n + (k + 1) % n, 3 * n] for k in range(n)] + [list(range(n))]
        part.solid(v, f, color)
    leaf(FA, .335, .405, 0, .06, tone('crim', 0, 3, 1.4, 1.2, .2))
    leaf(EY, .262, .330, 0, .115, lambda i, cc, n: ('eye', 1 if i >= 14 else 0), n=14)
    leaf(EY, .150, .200, 0, .130, ('eye', 2), .015, .03, 10)
    leaf(EY, .070, .095, 0, .142, ('eye', 3), .03, .09, 8)
    leaf(LD, .30, .37, 0, .165, tone('red', 1, 3, 1.8, 1, .2))
# small smile
for s in (-1, 1):
    decal(FA, HD, stroke([(0, (1105 - 694) * K, .012), (s * .13, (1105 - 700) * K, .024), (s * .25, (1105 - 684) * K, .012)], .003), (0, -1, 0), (1, 0, 0), ('crim', 1), .008, .02)

# ================================================================ antennae: three joints each
for s, side, dz in ((-1, 'Right', 8), (1, 'Left', -6)):
    X = lambda x: 988 + s * x
    pts = [P(X(64), 262, 440), P(X(74), 215, 330 + dz), P(X(98), 178, 232 + dz), P(X(142), 158, 152 + dz), P(X(212), 156, 96 + dz), P(X(296), 172, 128 + dz * 2)]
    cur = Curve(pts, (0, -1, 0))
    r = lambda x: float(np.interp(x, (0, .3, .52, .62, .74, .88, .96, 1), (.118, .102, .092, .135, .195, .188, .12, .035)))
    val = lambda x: float(np.interp(x, (0, .42, .6, 1), (0, .10, .55, 1)))
    par = 'Head'
    for j, (x0, x1, m) in enumerate(((0, .30, 4), (.30, .60, 4), (.60, 1., 7))):
        nm = 'Antenna_%s_%s' % (side, ('Base', 'Middle', 'Flame_Tip')[j])
        p = Part(nm, 'Antennae', cur.at(x0)[0], par)
        xs = [x0 - .045 * (j > 0)] + [x0 + (x1 - x0) * k / (m - 1) for k in range(m)]
        if j < 2:
            tube(p, cur, [(x, r(x) * (.94 if k == 0 else 1), r(x) * (.94 if k == 0 else 1)) for k, x in enumerate(xs)], rows_grad('tips', [val(x) for x in xs], 7), 7)
        else:
            tube(p, cur, [(x, r(x) * 1.05, r(x)) for x in xs], rows_grad('tips', [val(x) for x in xs], 7), 7)
        par = nm

# ================================================================ legs
for s, side in ((-1, 'Right'), (1, 'Left')):
    for nm, hip, knee, ft in (('Front', (100, 442, 868), (150, 322, 892), (124, 322, 1105)), ('Middle', (118, 560, 880), (240, 566, 900), (238, 588, 1105)), ('Rear', (108, 672, 886), (218, 742, 906), (208, 768, 1105))):
        H, N, F = (P(988 + s * q[0], q[1], q[2]) for q in (hip, knee, ft))
        an = F.lerp(N, .22)
        up = Part('%s_%s_Upper_Leg' % (nm, side), 'Legs', H, 'Thorax')
        tube(up, Curve([H, H.lerp(N, .55) + V((0, 0, .05)), N], (0, 0, 1)), [(-.15, .18, .17), (.3, .24, .21), (.8, .215, .195), (1.0, .17, .16)], LEG, 7)
        rock(up, N + V((0, 0, .015)), (.20, .20, .20), tone('red', 0, 2, .8, 1.2, .3), 14, 2)
        lo = Part('%s_%s_Lower_Leg' % (nm, side), 'Legs', N, up.name)
        tube(lo, Curve([N, N.lerp(an, .5) + V((s * .02, 0, 0)), an], (0, -1, 0)), [(-.10, .14, .14), (.12, .205, .19), (.45, .175, .165), (1.03, .092, .086)], LEG, 6)
        fo = Part('%s_%s_Foot' % (nm, side), 'Legs', an, lo.name)
        tube(fo, Curve([an, an.lerp(F, .5), F], (0, -1, 0)), [(-.15, .080, .074), (0, .093, .087), (1, .012, .012)], tone('leg', 0, 1, .5, .6, .2), 6)

# ================================================================ wings
SWEEP = .74


def W(s, fx, gy, lift=0.):
    d = fx - 1165
    n = V((SWEEP * s, -1, 0)).normalized()
    return V((s * (fx - 988) * K, (455 - 600 + d * SWEEP) * K, (1105 - gy) * K)) + n * lift


def panel(part, s, poly, th, grad, lo=0., hi=1., span=720, shift=0.):
    """flat piece of the wing with thickness, seen from both sides. The colour runs from the root to the edge"""
    n = len(poly)
    v = [W(s, *q, th / 2 + shift) for q in poly] + [W(s, *q, -th / 2 + shift) for q in poly]
    val = {}
    for i, (x, y) in enumerate(poly):
        t = lo + (hi - lo) * max(0, min(1, math.hypot(x - 1165, y - 590) / span))
        val[i] = val[i + n] = t
    tri = [list(t) for t in tessellate_polygon([[V((x, y, 0)) for x, y in poly]])]
    f = tri + [[a + n for a in t] for t in tri] + [[i, (i + 1) % n, (i + 1) % n + n, i + n] for i in range(n)]
    part.solid(v, f, (grad, val))


UP = [(1150, 512), (1265, 325), (1320, 262), (1490, 182), (1630, 125), (1780, 116), (1822, 110), (1846, 150), (1882, 165), (1868, 215), (1884, 238), (1856, 262), (1858, 330), (1826, 372), (1800, 440), (1748, 505), (1722, 560), (1700, 612),
      (1640, 632), (1590, 668), (1500, 680), (1420, 672), (1360, 652), (1200, 656), (1150, 640)]
UPPER = [  # dark and red islands of the upper lobe
    [(1150, 512), (1265, 325), (1320, 262), (1490, 176), (1630, 118), (1778, 110), (1745, 172), (1705, 192), (1665, 180), (1625, 212), (1606, 262), (1572, 275), (1530, 240), (1455, 282), (1432, 335), (1368, 440), (1300, 512), (1226, 572), (1182, 606), (1150, 600)],
    [(1302, 520), (1395, 405), (1440, 335), (1495, 306), (1557, 324), (1547, 384), (1470, 436), (1385, 474)],
    [(1552, 384), (1612, 322), (1692, 280), (1750, 224), (1817, 234), (1812, 288), (1786, 330), (1777, 388), (1704, 420), (1702, 498), (1650, 548), (1606, 520), (1606, 468), (1566, 440), (1582, 406)],
    [(1150, 604), (1186, 608), (1250, 580), (1358, 548), (1422, 502), (1490, 486), (1544, 500), (1548, 545), (1502, 590), (1422, 604), (1350, 606), (1270, 632), (1196, 652), (1150, 645)],
    [(1504, 622), (1560, 598), (1602, 610), (1562, 640), (1522, 642)]]
FLAMES = [  # orange tongues that leave the edge
    [(1800, 118), (1822, 104), (1884, 160), (1840, 168)], [(1850, 200), (1884, 236), (1862, 300), (1836, 300)], [(1740, 508), (1830, 512), (1768, 600), (1688, 626), (1715, 560)],
    [(1696, 612), (1664, 660), (1602, 696), (1540, 704), (1418, 682), (1500, 668), (1590, 655), (1640, 622)], [(1800, 420), (1846, 392), (1826, 440), (1770, 478)]]
LOW = [(1150, 668), (1180, 648), (1290, 660), (1385, 680), (1500, 740), (1585, 793), (1630, 850), (1674, 915), (1550, 942), (1470, 950), (1448, 970), (1430, 945), (1340, 900), (1230, 810), (1168, 722)]
LOWER = [
    [(1150, 664), (1180, 646), (1290, 658), (1385, 678), (1500, 738), (1572, 786), (1522, 786), (1532, 820), (1562, 836), (1600, 842), (1612, 885), (1520, 894), (1476, 885), (1490, 850), (1452, 800), (1430, 766), (1386, 746), (1345, 720), (1272, 690), (1312, 730), (1308, 762), (1268, 766), (1212, 718), (1176, 688)],
    [(1342, 756), (1362, 772), (1402, 762), (1444, 800), (1450, 850), (1432, 906), (1372, 882), (1330, 836), (1328, 806), (1346, 790)]]
for s, side in ((-1, 'Right'), (1, 'Left')):
    wg = Part('Wing_%s' % side, 'Wings', W(s, 1160, 590), 'Thorax')
    panel(wg, s, UP, .055, 'blaze', .12, 1.05)
    panel(wg, s, UPPER[0], .105, 'ember', 0, .72)
    for q in UPPER[1:4]:
        panel(wg, s, q, .095, 'ember', .12, 1.0)
    panel(wg, s, UPPER[4], .090, 'ember', .5, 1.1)
    for q in FLAMES:
        panel(wg, s, q, .045, 'blaze', .0, .28)
    # structure: a thick spar on the leading edge and a root that enters the thorax
    sp = Part('Wing_%s_Spar' % side, 'Wings', wg.origin, wg.name)
    cur = Curve([W(s, *q) for q in ((1118, 590), (1190, 452), (1265, 325), (1325, 260), (1490, 176), (1630, 118), (1782, 106))], (0, 0, 1), 6)
    tube(sp, cur, [(0, .17, .17), (.16, .125, .125), (.36, .115, .11), (.6, .09, .085), (.82, .06, .055), (1, .015, .015)], tone('crim', 1, 3, 2.1, .9, .3), 6)
    rock(sp, W(s, 1150, 600), (.20, .26, .26), CRIM, 16, 4)
    lw = Part('Wing_%s_Lower_Lobe' % side, 'Wings', W(s, 1160, 668), wg.name)
    panel(lw, s, LOW, .050, 'blaze', .2, 1.15, 600, -.035)
    for q in LOWER:
        panel(lw, s, q, .090, 'ember', .08, 1.05, 600, -.035)
    panel(lw, s, [(1545, 940), (1640, 918), (1600, 940), (1450, 975), (1440, 955)], .040, 'blaze', 0, .3, 600, -.035)
    em = Part('Wing_%s_Embers' % side, 'Wing_Embers', wg.origin, wg.name)
    panel(em, s, [(1832, 440), (1840, 392), (1888, 352), (1882, 402)], .06, 'blaze', 0, .25, 720, .02)
    panel(em, s, [(1722, 768), (1730, 740), (1752, 728), (1754, 748)], .05, 'blaze', 0, .4, 720, .02)

# ================================================================ lava droplets, hidden until she flies
HIDE = ['Eyelids']
for j in range(14):
    p = Part('Lava_Drop_%02d' % (j + 1), 'Effects', V((0, 0, .2)), ROOT)
    q = .75 + .5 * R.random()
    hot = (.95, .6, .35)[j % 3]
    tube(p, Curve([V((0, 0, .10)), V((0, 0, .2)), V((0, 0, .36))], (0, -1, 0), 3), [(0, .03 * q, .03 * q), (.2, .075 * q, .075 * q), (.45, .068 * q, .068 * q), (.75, .03 * q, .03 * q), (1, .006, .006)], rows_grad('blaze', [hot, hot, hot * .9, hot * .6, hot * .3], 6), 6)
    HIDE.append(p.name)
result = build(HIDE)
