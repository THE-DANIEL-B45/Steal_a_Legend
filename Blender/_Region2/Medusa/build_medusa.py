"""Builds The Serpent Queen (Medusa). 1 unit = 1 stud, faces -Y, +X is the right side of the front view.
Running it again replaces only her collection (and its animations: run animate_medusa.py afterwards).
P(fx, sx, gy): pixels of the reference enlarged 3x. fx across the FRONT view, sx across the SIDE view (front to back), gy down."""
import os
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = BL + r"\Medusa", 'The_Serpent_Queen_Medusa', 'MD_', 'The_Serpent_Queen_Root'
PAL = {
    'skin':  ('3f8a55', '4b9c62', '58ad6f', '69bc80'),
    'green': ('14502f', '1c6239', '267646', '358c57'),
    'hair':  ('185637', '20683f', '2a7a4b', '3b9060'),
    'belly': ('8fae72', 'a3c084', 'b5cf95', 'c6dca8'),
    'cloth': ('b9b5ae', 'd2cec7', 'e6e3dd', 'f5f3ef'),
    'gold':  ('a8741f', 'c8922d', 'dfae45', 'f0c867'),
    'dark':  ('0a1512', '14241d', '1d3a2b', '2a4d3a'),
    'white': ('c3d2de', 'dfe9f0', 'f0f5f9', 'ffffff'),
    'lips':  ('1c4488', '2a5fb0', '3c7bcb', '5c97dd'),
    'tong':  ('a8323f', 'c84a55', 'd9646b', 'e58085'),
    'cyan':  ('1fa8a8', '35c9c4', '5fe3da', 'a5f5ee'),
}
MATERIAL = {'skin': 'MD_Emerald_Skin', 'green': 'MD_Forest_Scales', 'hair': 'MD_Snake_Hair', 'belly': 'MD_Snake_Belly', 'cloth': 'MD_White_Cloth',
            'gold': 'MD_Gold', 'dark': 'MD_Details', 'white': 'MD_White_Eyes', 'lips': 'MD_Blue_Lips', 'tong': 'MD_Details', 'cyan': 'MD_Cyan_Magic'}
GLOW = {'cyan': .6, 'white': .25}
GRAD = {'gem': ('MD_Cyan_Magic', [(0, '1c7f74'), (.6, '3fd0c4'), (1, 'b4fff6')], (0, 1.4))}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
K = 6.5 / 1525


def P(fx, sx, gy):
    return V(((fx - 457) * K, (sx - 400) * K, (1581 - gy) * K))


INFO = {}
EMPTIES.append(('Anim_Corpo', P(457, 395, 870), ROOT))


def tone(name, lo, hi, mid=1.5, k=1., var=.25):
    return lambda i, c, n: (name, max(lo, min(hi, int(round(mid + k * n.z + R.uniform(-var, var))))))


# ================================================================ snake bodies
def body(part, cur, x0, x1, radius, name='green', belly=(115, 245), n=10, lap=.30, caps=.66, steps=None, flat=1., plates=0.):
    """one rigid piece of a snake: facets in diamonds, pale belly. It starts inside the piece before it, so the joint can bend"""
    L = x1 - x0
    steps = steps or 2
    rows = [(x0 - L * lap, caps), (x0 - L * lap * .45, .93), (x0 + L * .04, 1.0)]
    rows += [(x0 + L * k / steps, 1.) for k in range(1, steps)] + [(x1, .985)]
    ang = sorted({(360 * k / n) % 360 for k in range(n)} | set(belly)) if belly else [360 * k / n for k in range(n)]
    ang = [a for a in ang if not belly or a in belly or min(abs(a - b) for b in belly) > 14]
    m = len(ang)
    v = []
    for j, (x, q) in enumerate(rows):
        c, t, u, s = cur.at(x)
        r = radius(max(0, min(1, x))) * q
        for a in ang:
            b = rad(a)
            fl = flat if cos(b) < 0 else 1
            v.append(c + (u * cos(b) * fl + s * sin(b)) * r)
    f, cols = [], []
    for j in range(len(rows) - 1):
        for k in range(m):
            a, b, d, e = j * m + k, j * m + (k + 1) % m, (j + 1) * m + (k + 1) % m, (j + 1) * m + k
            mid = (ang[k] + (ang[(k + 1) % m] or 360)) / 2 if k < m - 1 else (ang[k] + 360 + ang[0]) / 2
            pale = belly and belly[0] < mid < belly[1]
            if pale:
                f.append([a, b, d, e])
                cols.append('belly')
            else:
                f += [[a, b, d], [a, d, e]] if (j + k) % 2 else [[a, b, e], [b, d, e]]
                cols += [name] * 2
    f += [list(range(m)), [(len(rows) - 1) * m + k for k in range(m)]]
    cols += ['dark', 'dark']

    def col(i, c, nn):
        if cols[i] == 'dark':
            return name, 0
        if cols[i] == 'belly':
            return 'belly', max(0, min(3, int(round(1.6 + .5 * nn.z + R.uniform(-.3, .3)))))
        return name, max(0, min(3, int(round(1.35 + .95 * nn.z + R.uniform(-.55, .55)))))
    part.solid(v, f, col)


def snake_head(part, O, fw, up, r, name, tongue=False, jaw=None, eyes=True):
    """wedge head with a pale jaw, golden eyes. r = radius of the neck. jaw: another part for the lower half"""
    fw = V(fw).normalized()
    up = (V(up) - fw * V(up).dot(fw)).normalized()
    lf = up.cross(fw)
    H = lambda u, l, z: O + (fw * u + lf * l + up * z) * r
    S = [(-.35, .80, .78, -.72), (.25, 1.12, 1.02, -.80), (.95, 1.34, 1.04, -.80), (1.65, 1.10, .74, -.70), (2.35, .74, .46, -.58), (2.72, .46, .20, -.46)]
    lo = jaw or part
    for kind, dst in (('up', part), ('low', lo)):
        rr = []
        for u, w, t, b in S:
            prof = [(0, t * 1.02), (w * .62, t * .84), (w, .10), (w * .96, -.16), (-w * .96, -.16), (-w, .10), (-w * .62, t * .84)] if kind == 'up' else \
                   [(w * .92, -.15), (w * .88, -.34), (w * .48, b), (-w * .48, b), (-w * .88, -.34), (-w * .92, -.15)]
            rr.append([H(u * (1 if kind == 'up' else .965), a, z) for a, z in prof])
        if kind == 'up':
            loft(dst, rr, lambda i, c, n: ('tong', 0) if i < 35 and i % 7 == 3 else (name, max(1, min(3, int(round(1.7 + 1.1 * n.dot(up) + R.uniform(-.3, .3)))))))
        else:
            loft(dst, rr, lambda i, c, n: ('tong', 0) if i < 30 and i % 6 == 5 else ('belly', 2 if n.dot(up) > -.6 else 1))
    if eyes:
        for s in (1, -1):
            d = (lf * s + up * .28 + fw * .25).normalized()
            c = H(1.22, s * 1.18, .42)
            disc(part, c, d, .30 * r, .30 * r, ('gold', 0), .22 * r, up, 8)
            disc(part, c + d * .06 * r, d, .23 * r, .23 * r, ('gold', 3), .06 * r, up, 8)
            disc(part, c + d * .10 * r, d, .055 * r, .19 * r, ('dark', 0), .05 * r, up, 6)
    if tongue:
        a, b = H(2.55, 0, -.20), H(3.45, 0, -.52)
        spike(part, a, b, .13 * r, .07 * r, up, ('tong', 2))
        for s in (1, -1):
            spike(part, a.lerp(b, .7), H(3.95, s * .32, -.95), .10 * r, .06 * r, up, ('tong', 2))
    return H


def gold_ring(part, cur, x, r, w=.034):
    c, t, u, s = cur.at(x)
    torus(part, c, t, r, w, tone('gold', 1, 3, 1.8), 12, 5, ref=u)


# ================================================================ great tail
TP = [P(457, 408, 860), P(457, 408, 980), P(457, 372, 1110), P(457, 332, 1250), P(466, 330, 1375), P(520, 385, 1462), P(610, 480, 1478), P(682, 590, 1482), P(690, 700, 1484),
      P(610, 775, 1486), P(480, 785, 1488), P(345, 735, 1491), P(235, 645, 1494), P(155, 530, 1498), P(112, 400, 1502), P(100, 285, 1488), P(92, 235, 1410), P(82, 235, 1300), P(48, 215, 1175)]
TAIL = Curve(TP, (0, 1, 0))
# the belly must face the front on the column and the floor on the coil: the up direction is chosen by hand
for i, (t, u) in enumerate(TAIL.f):
    x = TAIL.l[i] / TAIL.len
    k = max(0, min(1, (x - .19) / .10))
    w = V((0, 1, 0)).lerp(V((0, 0, 1)), k * k * (3 - 2 * k))
    if x > .86:
        w = w.lerp(V((-.3, -.9, .2)), min(1, (x - .86) / .06))
    TAIL.f[i] = (t, (w - t * w.dot(t)).normalized())
tail_r = lambda x: float(np.interp(x, (0, .05, .14, .25, .34, .5, .66, .82, .90, .955, 1), (.44, .50, .58, .53, .42, .385, .345, .28, .20, .125, .015)))
NT, par, last = 21, 'Anim_Corpo', None
for i in range(NT):
    p = Part('Serpent_Tail_%02d' % (i + 1), 'Serpent_Tail', TAIL.at(i / NT)[0], par)
    body(p, TAIL, i / NT, (i + 1) / NT, tail_r, 'green', (118, 242), 12, .34, .70, 2)
    if i and i < NT - 1:                       # raised edge of each belly plate
        x = i / NT
        c, t, u, s = TAIL.at(x)
        r = tail_r(x)
        pts = []
        for a in (124, 150, 180, 210, 236):
            for q, d in ((.90, -.03), (1.045, .0), (1.0, .10)):
                pts.append(c + (u * cos(rad(a)) + s * sin(rad(a))) * r * q + t * (d * r - .10 * r * max(0, -cos(rad(a))) ** 2))
        f = [[j * 3 + k, j * 3 + (k + 1) % 3, j * 3 + 3 + (k + 1) % 3, j * 3 + 3 + k] for j in range(4) for k in range(3)] + [[0, 1, 2], [12, 13, 14]]
        p.solid(pts, f, lambda i, c, n: ('belly', 3 if i % 3 == 1 else 0))
    if i in (3, 5, 7, 9, 11, 13):              # restrained magic between the scales
        c, t, u, s = TAIL.at((i + .55) / NT)
        r = tail_r((i + .55) / NT)
        for q in ((1, -1) if i == 3 else (0,)):
            d = (u + s * q * 1.1).normalized()
            m = c + d * r * .985
            e = d.cross(t).normalized()
            p.solid([m + d * .035, m + t * .10, m + e * .055, m - t * .10, m - e * .055, m - d * .05], [[0, 1, 2], [0, 2, 3], [0, 3, 4], [0, 4, 1], [5, 1, 2], [5, 2, 3], [5, 3, 4], [5, 4, 1]],
                    ('gem', {0: 1, 1: .5, 2: .35, 3: .5, 4: .35, 5: .2}))
    par = p.name
    INFO[p.name] = dict(end=tuple(TAIL.at((i + 1) / NT)[0]), up=tuple(TAIL.at((i + .5) / NT)[2]), r=tail_r((i + .5) / NT))
gr = Part('Tail_Ring', 'Tail_Ornaments', TAIL.at(19 / NT)[0], 'Serpent_Tail_20')
gold_ring(gr, TAIL, 19.35 / NT, tail_r(19.35 / NT) * 1.12, .042)

# ================================================================ torso


def oval(rows, n=16, p=.86, front=None):
    """rows: gy, half width, sx front, sx back (pixels)"""
    rr = []
    for gy, w, a, b in rows:
        r = []
        for k in range(n):
            c, s = sq(2 * pi * k / n, p)
            r.append(P(457 + w * s, (a + b) / 2 - (b - a) / 2 * c, gy + (front(gy, c, s) if front else 0)))
        rr.append(r)
    return rr


TORSO = Part('Torso', 'Upper_Body', P(457, 405, 840), 'Anim_Corpo')
loft(TORSO, oval([(860, 118, 300, 520), (760, 112, 304, 520), (690, 128, 294, 530), (610, 132, 300, 528), (560, 126, 318, 514), (532, 92, 345, 490), (512, 50, 368, 462), (470, 46, 372, 458)]), tone('skin', 1, 3, 1.8, .7, .15))
CL = Part('Bodice', 'Clothing', TORSO.origin, 'Torso')
# high, straight neckline with a small dip; the whole chest is covered
dip = lambda gy, c, s: (14 * max(0, c) * (1 - abs(s)) - 16 * abs(s) ** 2 * (c > -.2)) if gy < 600 else 0
bod = [(588, 135, 288, 534), (632, 142, 268, 540), (690, 138, 268, 538), (745, 124, 288, 530), (805, 119, 296, 526), (850, 126, 290, 532)]
rr = oval(bod, 18, .86, dip)
loft(CL, rr, tone('cloth', 1, 3, 2.1, .9, .3))


def band(part, ring, h, w, col, up=V((0, 0, 1))):
    """gold strip that follows a closed line of points"""
    m = sum(ring, V()) / len(ring)
    v = []
    for p in ring:
        o = p - m
        o.z = 0
        o.normalize()
        v += [p + o * w + up * h, p + o * w - up * h, p - o * w - up * h, p - o * w + up * h]
    n = len(ring)
    part.solid(v, [[i * 4 + k, i * 4 + (k + 1) % 4, (i + 1) % n * 4 + (k + 1) % 4, (i + 1) % n * 4 + k] for i in range(n) for k in range(4)], col)


GB = Part('Golden_Borders', 'Golden_Borders', TORSO.origin, 'Torso')
band(GB, rr[0], .035, .030, tone('gold', 1, 3, 1.9))
SUN = P(457, 262, 662)
disc(GB, SUN + V((0, -.03, 0)), (0, -1, .05), .125, .125, ('gold', 1), .10, n=12)
disc(GB, SUN + V((0, -.06, 0)), (0, -1, .05), .095, .095, ('gold', 3), .05, n=12)
disc(GB, SUN + V((0, -.085, 0)), (0, -1, .05), .05, .05, ('gold', 2), .05, n=8)
for k in range(8):
    a = 2 * pi * k / 8
    d = V((sin(a), 0, cos(a)))
    spike(GB, SUN + d * .09, SUN + d * (.25 if k % 2 == 0 else .21), .052, .045, (0, -1, 0), lambda i, c, n: ('gold', 3 if n.z > .1 else 1))

# ================================================================ skirt
rad_at = lambda gy: (float(np.interp(gy, (800, 860, 920, 1000, 1100), (119, 140, 168, 192, 212))), float(np.interp(gy, (800, 860, 920, 1000, 1100), (288, 274, 254, 232, 212))), float(np.interp(gy, (800, 860, 920, 1000, 1100), (526, 536, 552, 578, 604))))


def around(a, gy, off=0.):
    """point on the skirt: a = degrees from the front, positive to +X"""
    w, f, b = rad_at(gy)
    c, s = cos(rad(a)), sin(rad(a))
    return P(457 + (w + off) * s, (f + b) / 2 - ((b - f) / 2 + off) * c, gy)


SK = Part('Skirt', 'Waist_Fabric', P(457, 405, 850), 'Anim_Corpo')
n, rr = 36, []
hem = lambda a: 1078 + 26 * cos(rad(a)) ** 2
for t in (0, .28, .62, 1.):
    r = []
    for k in range(n):
        a = 360 * k / n
        r.append(around(a, 815 + (hem(a) + (7 if k % 2 else -5) * (t == 1) - 815) * t, (9 if k % 2 else -7) * t))
    rr.append(r)
inner = [[around(360 * k / n, 1070 + 26 * cos(rad(360 * k / n)) ** 2, -16) for k in range(n)], [around(360 * k / n, 1000, -24) for k in range(n)]]
loft(SK, rr + inner, lambda i, c, nn: ('cloth', 0) if i >= 3 * n else ('cloth', (3 if i % 2 else 2) - (1 if nn.z < -.35 and R.random() < .4 else 0)))
SG = Part('Skirt_Gold', 'Golden_Borders', SK.origin, 'Skirt')
band(SG, [around(360 * k / n, hem(360 * k / n) - 26, (5 if k % 2 else -3)) for k in range(n)], .014, .014, ('gold', 2))
for k in range(12):                             # tassels and diamonds of the hem
    a = 15 + 30 * k
    o = around(a, hem(a) + 4, 0)
    d = V((sin(rad(a)), -cos(rad(a)), 0))
    rock(SG, o - V((0, 0, .02)), (.042, .042, .035), ('gold', 2), 8, k)
    tube(SG, Curve([o - V((0, 0, .03)), o - V((0, 0, .10)), o - V((0, 0, .19))], d), [(0, .022, .022), (.35, .034, .034), (1, .062, .062)], lambda i, c, nn: ('gold', 1 + i % 2), 6)
    for q, gy in ((a - 15, 1030), (a, 1042)):
        o, u = around(q, gy, 5), V((0, 0, 1))
        d = V((sin(rad(q)), -cos(rad(q)), 0))
        e = u.cross(d)
        if abs((q + 180) % 360 - 180) < 125:
            m = [o + d * .03, o + u * .075, o + e * .042, o - u * .075, o - e * .042, o - d * .03]
            SG.solid(m, [[0, 1, 2], [0, 2, 3], [0, 3, 4], [0, 4, 1], [5, 1, 2], [5, 2, 3], [5, 3, 4], [5, 4, 1]], lambda i, c, nn: ('gold', 3 if nn.z > 0 else 2))
# draped wrap: the lower edge runs down to the -X side, with the wide golden sash on it
WR = Part('Waist_Wrap', 'Waist_Fabric', SK.origin, 'Skirt')
low = lambda a: 885 + 58 * cos(rad(a + 68))
rr = []
for t, off in ((0, 6), (.25, 16), (.5, 11), (.75, 18), (1, 12)):
    rr.append([around(360 * k / 24, 800 + (low(360 * k / 24) - 800) * t, off) for k in range(24)])
loft(WR, rr, lambda i, c, nn: ('cloth', 0) if i >= 96 else ('cloth', max(0, min(3, int(round(2.0 + 1.2 * nn.z + R.uniform(-.2, .2)))))))
SA = Part('Golden_Sash', 'Golden_Borders', SK.origin, 'Skirt')
band(SA, [around(10 * k, low(10 * k) + 4, 17) for k in range(36)], .085, .022, ('gold', 2))
for e in (-1, 1):
    band(SA, [around(10 * k, low(10 * k) + 4 + e * 20, 20) for k in range(36)], .017, .030, ('gold', 3))
for k in range(18):                             # zigzag relief
    a0, a1, a2 = 20 * k, 20 * k + 10, 20 * k + 20
    for x, y, e in ((a0, a1, 1), (a1, a2, -1)):
        A, B = around(x, low(x) + 4 + e * 12, 22), around(y, low(y) + 4 - e * 12, 22)
        spike(SA, A, B, .012, .012, (sin(rad(x)), -cos(rad(x)), 0), ('gold', 3), 0, 3)
for a in (-112, -86, -60, -34, -8, 18, 42):
    o = around(a, low(a) + 52, 20)
    d = V((sin(rad(a)), -cos(rad(a)), 0))
    e, u = V((0, 0, 1)).cross(d), V((0, 0, 1))
    m = [o + d * .03, o + u * .105, o + e * .045, o - u * .095, o - e * .045, o - d * .03]
    SA.solid(m, [[0, 1, 2], [0, 2, 3], [0, 3, 4], [0, 4, 1], [5, 1, 2], [5, 2, 3], [5, 3, 4], [5, 4, 1]], lambda i, c, nn: ('gold', 3 if nn.z > 0 else 1))

# ================================================================ mantle over the +X shoulder and the back
MA = Part('Shoulder_Mantle', 'Shoulder_Mantle', TORSO.origin, 'Torso')
for i, (dz, do, r) in enumerate(((0, 0, 27), (30, 12, 30), (62, 20, 30))):
    pts = [P(452 + i * 10, 284 - i * 4, 604 + i * 8), P(520 + i * 8, 288 - do * .5, 560 + dz * .9), P(585 + do, 330 - do * .4, 522 + dz * .8), P(612 + do, 410, 512 + dz * .8), P(590 + do, 495 + do * .3, 535 + dz * .9),
           P(520, 540 + do * .8, 575 + dz), P(457, 552 + do * .9, 590 + dz * 1.05), P(390, 540 + do * .8, 570 + dz), P(330 - do * .7, 495, 535 + dz * .8), P(308 - do * .4, 430, 540 + dz * .5)]
    cur = Curve(pts, (0, -.3, 1), 5)
    m = 15
    tube(MA, cur, [(k / m, r * K * (1.05 if 0 < k < m else .35), r * K * .62 * (1 if 0 < k < m else .3)) for k in range(m + 1)], tone('cloth', 0, 3, 1.9, 1.1, .25), 6)
g = []
for i in range(5):                              # cape
    t = i / 4
    g.append([P(457 + (j - 5) * (24 + 3.6 * t), 542 + 34 * t + (9 if j % 2 else -7) * (.5 + t) - abs(j - 5) * 5, 590 + 215 * t + (10 if j % 2 else 0) * t) for j in range(11)])
CP = Part('Cape', 'Shoulder_Mantle', P(457, 535, 590), 'Torso')
sheet(CP, g, .03, lambda i, j, s: ('cloth', 0 if s == 2 else 2 if j % 2 else 1))

# ================================================================ arms
for s, side in ((-1, 'Right'), (1, 'Left')):      # her right arm is on -X
    X = lambda fx: 457 + s * (457 - fx)
    A, B, C = P(X(302), 440, 575), P(X(243), 455, 765), P(X(150), 440, 888)
    up = Part('%s_Upper_Arm' % side, 'Arms', A, 'Torso')
    rock(up, A + V((s * .02, 0, -.02)), (.21, .22, .23), tone('skin', 1, 3, 1.8, .7, .15), 18, 3)
    tube(up, Curve([A, A.lerp(B, .5), B], (0, -1, 0)), [(0, .20, .19), (.5, .19, .185), (1, .165, .16)], tone('skin', 1, 3, 1.7, .7, .15), 8)
    rock(up, B, (.165, .165, .165), tone('skin', 1, 3, 1.7, .7, .1), 14, 4)
    lo = Part('%s_Forearm' % side, 'Arms', B, up.name)
    tube(lo, Curve([B, B.lerp(C, .5), C], (0, -1, 0)), [(-.02, .15, .15), (.25, .175, .17), (1, .125, .125)], tone('skin', 1, 3, 1.7, .7, .15), 8)
    ha = Part('%s_Hand' % side, 'Hands', C, lo.name)
    cur = Curve([P(X(74), 430, 1022), P(X(62), 430, 975), P(X(78), 432, 925), P(X(118), 434, 905), P(X(152), 434, 930), P(X(150), 430, 1000)], (0, -1, 0))
    tube(ha, cur, [(0, .17, .085), (.18, .20, .10), (.4, .215, .125), (.6, .215, .125), (.82, .20, .10), (1, .17, .08)], tone('skin', 1, 3, 1.8, .7, .1), 8, .7, .5)
    rock(ha, P(X(138), 437, 902), (.13, .16, .12), tone('skin', 1, 3, 1.8, .6, .1), 14, 2)
    d = (B - A).normalized()
    bz = Part('%s_Armband' % side, 'Bracelets', up.origin, up.name)
    for t0, t1, r, c in ((.40, .76, .218, 2), (.36, .43, .238, 3), (.73, .80, .232, 3)):
        a, b = A.lerp(B, t0), A.lerp(B, t1)
        tube(bz, Curve([a, a.lerp(b, .5), b], (0, -1, 0)), [(0, r, r), (.5, r * 1.02, r * 1.02), (1, r, r)], lambda i, cc, n, c=c: ('gold', max(0, min(3, c + (1 if n.z > .3 else 0) - (1 if n.y > .5 else 0)))), 10)
    bz = Part('%s_Bracelet' % side, 'Bracelets', lo.origin, lo.name)
    torus(bz, B.lerp(C, .90), C - B, .165, .036, tone('gold', 1, 3, 1.9), 12, 6)
    # golden tattoos cut on the skin
    tt = Part('Tattoo_%s_Arm' % side, 'Tattoos', lo.origin, lo.name)
    q = B.lerp(C, .42)
    T = lambda pts: stroke([(q.x + s * x, q.z + z, w) for x, z, w in pts], .003)
    for st in ([(-.10, .06, .02), (-.03, .0, .03), (-.05, -.10, .025), (-.12, -.16, .01)], [(-.03, .0, .03), (.04, .06, .025), (.02, .14, .012)], [(-.05, .09, .012), (-.02, .16, .025), (-.06, .20, .01)], [(-.05, -.10, .02), (.03, -.13, .02), (.06, -.06, .01)]):
        decal(tt, lo, T(st), (0, -1, 0), (1, 0, 0), ('gold', 2), .008, .05)
    tu = Part('Tattoo_%s_Shoulder' % side, 'Tattoos', up.origin, up.name)
    q = A + V((s * .05, 0, -.03))
    for st in ([(-.07, .09, .012), (-.02, -.02, .03), (.0, -.10, .02)], [(.09, .10, .012), (.03, -.01, .03), (.0, -.10, .02)], [(.01, .12, .02), (.01, .04, .012)]):
        decal(tu, up, T(st), (0, -1, 0), (1, 0, 0), ('gold', 2), .008, .05)
        decal(tu, up, stroke([(q.y + x, q.z + z, w) for x, z, w in st], .003), (s, 0, 0), (0, 1, 0), ('gold', 2), .008, .05)

# ================================================================ head
NK = Part('Neck', 'Head', P(457, 415, 520), 'Torso')
tube(NK, Curve([P(457, 418, 545), P(457, 412, 505), P(457, 408, 455)], (0, -1, 0)), [(0, .22, .23), (.5, .19, .20), (1, .20, .21)], tone('skin', 0, 2, 1.2, .5, .1), 10)
CH = Part('Choker', 'Jewelry', NK.origin, 'Neck')
torus(CH, P(457, 412, 502), (0, 0, 1), .235, .030, tone('gold', 1, 3, 1.9), 14, 6, .05)
rock(CH, P(457, 350, 528), (.055, .05, .065), tone('gold', 1, 3, 2), 10, 2)
HEAD = Part('Head', 'Head', P(457, 405, 478), 'Neck')
loft(HEAD, oval([(491, 74, 326, 470), (482, 106, 304, 486), (458, 131, 288, 498), (420, 140, 281, 506), (340, 143, 278, 510), (255, 141, 280, 510), (190, 128, 294, 500), (145, 92, 326, 470)], 20, .66),
     lambda i, c, n: ('skin', 1 if n.z < -.35 else 2 if n.y < 0 or abs(n.x) > .3 else 1))
FACE = Part('Face', 'Face', HEAD.origin, 'Head')
EYE = Part('White_Eyes', 'Eyes', HEAD.origin, 'Head')
LIDS = Part('Eyelids', 'Eyes', HEAD.origin, 'Head')
fr, rt = (0, -1, 0), (1, 0, 0)
Q = lambda fx, gy: ((fx - 457) * K, (1581 - gy) * K)


def paint(part, poly, col, lift):
    """flat shape cut on the head, seen from the front. poly in pixels"""
    decal(part, HEAD, fan([Q(*p) for p in poly]), fr, rt, col, lift, .05)


def ell(cx, cy, rx, ry, n=16, a0=0, a1=360):
    return [(cx + rx * cos(rad(a0 + (a1 - a0) * k / n)), cy + ry * sin(rad(a0 + (a1 - a0) * k / n))) for k in range(n if a1 - a0 >= 360 else n + 1)]


for s in (1, -1):
    X = lambda fx: 457 + s * (fx - 457)
    m = lambda poly: [(X(a), b) for a, b in poly]
    cx, cy = 533, 336
    paint(EYE, m(ell(cx, cy - 4, 50, 46)), ('dark', 0), .006)                      # lash line and socket
    paint(EYE, m(ell(cx - 1, cy + 7, 43, 38)), ('white', 1), .010)
    paint(EYE, m(ell(cx - 5, cy + 7, 32, 35)), ('white', 0), .013)                 # faint ring: no pupil
    paint(EYE, m(ell(cx - 5, cy + 7, 29, 32)), ('white', 2), .016)
    paint(EYE, m(ell(cx - 14, cy - 8, 10, 9, 8)), ('white', 3), .020)
    for root, tip in (((566, 322), (600, 296)), ((558, 308), (586, 278)), ((572, 338), (603, 322))):   # lashes
        a, b = V(root), V(tip)
        d = (b - a).normalized()
        nn = V((-d.y, d.x)) * 8
        paint(FACE, m([tuple(a - nn), tuple(a + nn), tuple(b)]), ('dark', 0), .009)
    for a, b, c, d in ((492, 274, 520, 262), (520, 262, 548, 262), (548, 262, 576, 276)):             # brows
        w0, w1 = (7 if a == 492 else 9), (4 if c == 576 else 9)
        paint(FACE, m([(a, b - w0), (c, d - w1), (c, d + w1), (a, b + w0)]), ('dark', 2), .009)
    paint(LIDS, m(ell(cx, cy - 2, 53, 49)), ('skin', 2), .024)
    for k in range(6):
        a, b = (cx - 48 + 16 * k), (cx - 48 + 16 * (k + 1))
        y = lambda x: cy + 22 - .010 * (x - cx) ** 2
        paint(LIDS, m([(a, y(a) - 5), (b, y(b) - 5), (b, y(b) + 5), (a, y(a) + 5)]), ('dark', 0), .029)
    for st in ([(540, 388, .012), (556, 402, .030), (553, 424, .008)], [(580, 384, .010), (562, 396, .026), (556, 404, .03)], [(556, 378, .010), (560, 392, .022)], [(536, 402, .008), (550, 408, .02)]):
        decal(FACE, HEAD, stroke([(*Q(X(a), b), w) for a, b, w in st], .003), fr, rt, ('gold', 2), .008, .05)
for st in ([(402, 212, .008), (416, 232, .026), (434, 254, .010)], [(424, 208, .008), (420, 232, .024)], [(396, 236, .008), (418, 236, .024), (432, 224, .008)]):
    decal(FACE, HEAD, stroke([(*Q(a, b), w) for a, b, w in st], .003), fr, rt, ('gold', 2), .008, .05)
# blue lips, small nose and its golden ring
paint(FACE, [(420, 418), (432, 424), (457, 427), (482, 424), (494, 418), (482, 430), (457, 434), (432, 430)], ('dark', 1), .008)
fy = 276
hull(FACE, [P(x, y, g) for x, y, g in ((430, fy + 5, 425), (484, fy + 5, 425), (445, fy - 5, 414), (469, fy - 5, 414), (457, fy - 3, 418), (457, fy - 6, 426), (436, fy - 1, 425), (478, fy - 1, 425), (457, fy + 8, 420))], lambda i, c, n: ('lips', 1), 3)
hull(FACE, [P(x, y, g) for x, y, g in ((432, fy + 5, 427), (482, fy + 5, 427), (444, fy - 4, 440), (470, fy - 4, 440), (457, fy - 8, 434), (441, fy - 5, 428), (473, fy - 5, 428), (457, fy + 8, 434))], lambda i, c, n: ('lips', 3 if n.z > 0 else 2), 3)
hull(HEAD, [P(x, y, g) for x, y, g in ((457, fy - 18, 384), (443, fy + 4, 392), (471, fy + 4, 392), (457, fy + 4, 352), (449, fy - 10, 391), (465, fy - 10, 391), (457, fy + 6, 396))], ('skin', 3), 3)
NR = Part('Nose_Ring', 'Jewelry', HEAD.origin, 'Head')
torus(NR, P(457, fy - 13, 400), (0, 1, .15), .034, .010, ('gold', 3), 12, 5)

# ================================================================ snake hair
CAP = Part('Hair_Base', 'Snake_Hair', HEAD.origin, 'Head')
rock(CAP, P(457, 448, 262), (160 * K, 152 * K, 194 * K), tone('hair', 0, 1, .6, .6, .3), 40, 5)
rock(CAP, P(457, 520, 400), (128 * K, 78 * K, 130 * K), ('hair', 0), 22, 6)
for s in (1, -1):
    rock(CAP, P(457 + s * 118, 455, 330), (42 * K, 84 * K, 140 * K), tone('hair', 0, 1, .6, .6, .3), 24, 7)
hair_r = lambda r: (lambda x: r * float(np.interp(x, (0, .15, .55, .85, 1), (.92, 1.08, .95, .74, .66))) * K)
H_FREE = [  # name, radius, path, tongue, joints along the body, up of the head
    ('01', 37, [(476, 330, 122), (392, 262, 128), (325, 248, 205), (290, 246, 268), (238, 246, 292)], 0, (0, .62), None),
    ('02', 33, [(470, 345, 88), (372, 296, 86), (292, 296, 160), (252, 306, 270), (276, 312, 362), (246, 306, 410), (196, 298, 428)], 1, (0, .55, .72, .87), None),
    ('03', 32, [(462, 395, 66), (345, 372, 80), (268, 380, 190), (238, 388, 252), (196, 390, 254), (166, 390, 205), (142, 388, 178)], 1, (0, .52, .70, .86), None),
    ('04', 32, [(455, 440, 72), (330, 430, 105), (258, 440, 225), (232, 442, 330), (190, 438, 358), (152, 434, 322), (116, 430, 310)], 0, (0, .52, .72, .87), None),
    ('05', 32, [(445, 470, 84), (310, 470, 160), (268, 470, 300), (288, 462, 400), (272, 456, 470), (232, 450, 515)], 0, (0, .55, .78), None),
    ('06', 37, [(470, 330, 122), (552, 262, 130), (612, 262, 215), (632, 280, 335), (628, 290, 432), (672, 296, 484), (722, 298, 474)], 1, (0, .60, .76, .89), None),
    ('07', 33, [(476, 350, 84), (592, 322, 100), (660, 334, 215), (680, 344, 330), (716, 352, 392), (762, 360, 370), (800, 364, 350)], 0, (0, .55, .72, .87), None),
    ('08', 32, [(474, 400, 66), (610, 388, 106), (678, 398, 222), (712, 404, 284), (744, 406, 262), (762, 406, 215), (782, 406, 198)], 0, (0, .54, .72, .87), None),
    ('09', 32, [(472, 450, 78), (622, 450, 165), (652, 452, 320), (640, 446, 430), (664, 444, 500), (694, 444, 538)], 0, (0, .55, .78), None),
]
wave = (18, -20, 16, -14, 20, -16, 18)
for i, (dx, end) in enumerate(((-172, 560), (-116, 585), (-58, 622), (2, 540), (62, 612), (118, 580), (174, 545))):
    b = 150 - abs(dx) * .42
    H_FREE.append(('%02d' % (10 + i), 35, [(457 + .22 * dx, 470, 62), (457 + .75 * dx, 560 + b * .1, 92), (457 + 1.02 * dx, 512 + b, 215), (457 + 1.05 * dx + wave[i] * .3, 505 + b, 340),
                                         (457 + 1.02 * dx - wave[i], 500 + b, 430), (457 + 1.05 * dx + wave[i], 512 + b, end - 65), (457 + 1.12 * dx + wave[i] * 1.6, 545 + b, end - 14)], i in (3,), (0, .50, .72, .87), None))
RINGS = {'03': .93, '12': .90, '14': .90, '07': .94}
for nm, r, path, tongue, cuts, _ in H_FREE:
    pts = [P(*q) for q in path]
    cur = Curve(pts, pts[0] - P(457, 440, 300))
    for k, (t, u) in enumerate(cur.f):            # the back of each snake looks away from the head, then up
        x = cur.l[k] / cur.len
        away = cur.p[k] - P(457, 440, min(420, path[-1][2]))
        w = away.normalized().lerp(V((0, 0, 1)) + away.normalized() * .35, max(0, min(1, (x - .6) / .3)))
        cur.f[k] = (t, (w - t * w.dot(t)).normalized())
    par, rr = 'Head', hair_r(r)
    for j, x0 in enumerate(cuts):
        x1 = cuts[j + 1] if j + 1 < len(cuts) else 1.
        p = Part('Snake_%s_%d' % (nm, j + 1), 'Snake_Hair', cur.at(x0)[0], par)
        steps = 5 if j == 0 else 2
        body(p, cur, x0, x1, rr, 'hair', (118, 242) if j else None, 7 if j else 7, .02 if j == 0 else .28, .7, steps)
        par = p.name
        INFO.setdefault(p.name, {})['end'] = tuple(cur.at(x1)[0])
    c, t, u, s = cur.at(1)
    h = Part('Snake_%s_Head' % nm, 'Snake_Hair', c, par)
    f = t if t.z > -.8 else (t + V((0, .5, .2))).normalized()
    snake_head(h, c, (f + V((0, -.15, .10 if t.z > -.6 else 0))).normalized(), u, r * K * .80, 'hair', tongue)
    if nm in RINGS:
        g = Part('Snake_%s_Ring' % nm, 'Snake_Rings', h.origin, 'Snake_%s_%d' % (nm, len(cuts)))
        gold_ring(g, cur, RINGS[nm], rr(RINGS[nm]) * 1.12, .022)
    if nm == '06':                                # the two golden clips over the fringe
        g = Part('Hair_Clips', 'Snake_Rings', HEAD.origin, 'Head')
        for x in (.27, .335):
            gold_ring(g, cur, x, rr(x) * 1.14, .021)

# ================================================================ companion serpent: two chains that start behind the back
comp_r = lambda gy: gy * K
HEADSIDE = [P(457, 668, 893), P(330, 662, 890), P(190, 612, 868), P(82, 500, 842), P(48, 380, 818), P(52, 285, 770), P(84, 226, 690), P(104, 190, 615), P(108, 168, 585)]
TAILSIDE = [P(457, 668, 893), P(590, 650, 858), P(715, 580, 785), P(785, 465, 735), P(790, 355, 778), P(748, 300, 880), P(724, 305, 990), P(740, 345, 1080), P(800, 400, 1140), P(872, 440, 1132), P(926, 468, 1080), P(944, 476, 1050)]
for label, pts, n, table_r in (('Neck', HEADSIDE, 9, ((0, .3, .65, .9, 1), (62, 61, 55, 47, 45))), ('Back', TAILSIDE, 12, ((0, .3, .55, .75, .92, 1), (62, 60, 52, 38, 17, 2)))):
    cur = Curve(pts, (0, .4, 1))
    for k, (t, u) in enumerate(cur.f):
        x = cur.l[k] / cur.len
        w = V((0, .45, 1))
        out = cur.p[k] - P(457, 400, 850)
        out.z = 0
        w = w + out.normalized() * .5
        if label == 'Neck' and x > .55:
            w = w.lerp(V((0, 1, .25)), min(1, (x - .55) / .25))
        if label == 'Back' and x > .45:
            w = w.lerp(out.normalized() + V((0, -.8, 0)), min(1, (x - .45) / .15))
        cur.f[k] = (t, (w - t * w.dot(t)).normalized())
    par, rr = 'Torso', (lambda x, q=table_r: float(np.interp(x, q[0], q[1])) * K)
    for i in range(n):
        p = Part('Companion_%s_%02d' % (label, i + 1), 'Companion_Serpent', cur.at(i / n)[0], par)
        body(p, cur, i / n, (i + 1) / n, rr, 'green', (116, 244), 10, .34 if i else .10, .74, 2)
        if i % 3 == 1 and i < n - 2:
            c, t, u, s = cur.at((i + .5) / n)
            m, e = c + u * rr((i + .5) / n) * .985, s
            p.solid([m + u * .03, m + t * .085, m + e * .045, m - t * .085, m - e * .045, m - u * .04], [[0, 1, 2], [0, 2, 3], [0, 3, 4], [0, 4, 1], [5, 1, 2], [5, 2, 3], [5, 3, 4], [5, 4, 1]],
                    ('gem', {0: 1, 1: .5, 2: .35, 3: .5, 4: .35, 5: .2}))
        par = p.name
        INFO[p.name] = dict(end=tuple(cur.at((i + 1) / n)[0]), up=tuple(cur.at((i + .5) / n)[2]))
    if label == 'Neck':
        o = cur.at(1)[0]
        hd = Part('Companion_Head', 'Companion_Serpent', o, par)
        jw = Part('Companion_Jaw', 'Companion_Serpent', o + V((0, -.02, -.02)), 'Companion_Head')
        H = snake_head(hd, o, (.06, -1, -.06), (0, 0, 1), 45 * K, 'green', jaw=jw)
        for s in (1, -1):                          # fangs, hidden while the mouth is shut
            spike(hd, H(2.2, s * .42, -.16), H(2.25, s * .40, -.52), .022, .022, (0, 1, 0), ('white', 2))
        tg = Part('Companion_Tongue', 'Companion_Serpent', H(1.6, 0, -.22), 'Companion_Jaw')
        a, b = H(1.6, 0, -.24), H(3.35, 0, -.36)
        spike(tg, a, b, .032, .016, (0, 0, 1), ('tong', 2))
        for s in (1, -1):
            spike(tg, a.lerp(b, .78), H(3.9, s * .30, -.62), .024, .014, (0, 0, 1), ('tong', 2))
    else:
        g = Part('Companion_Ring', 'Golden_Ornaments', cur.at(9 / n)[0], 'Companion_Back_10')
        gold_ring(g, cur, 9.4 / n, rr(9.4 / n) * 1.20, .036)

result = build(('Eyelids',))
for n, d in INFO.items():
    for k, x in d.items():
        bpy.data.objects[n][k] = x
