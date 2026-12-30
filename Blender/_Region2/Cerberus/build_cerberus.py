"""Builds Cerberus, the three-headed shadow wolf. 1 unit = 1 stud, faces -Y, +X is the right side of the front view.
Running it again replaces only this creature.
P(x, sx, gy): pixels of the reference enlarged 5x: x from the centre of the FRONT view, sx across the SIDE view (front to back), gy down.
Fur is made of layers with a zigzag hem (band), never of loose leaves. The head is modelled once, in its own pixels around
the middle of the skull, and placed three times by head()."""
import os
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = BL + r"\Cerberus", 'Cerberus', 'CB_', 'Cerberus_Root'
PAL = {
    'fur':    ('18181a', '222224', '2e2e32', '424247'),
    'tuft':   ('1f1f22', '2b2b2e', '3a3a3f', '505057'),
    'ear':    ('231f22', '312b2e', '3d3639', '4a4246'),
    'nose':   ('060607', '0d0d0f', '161619', '26262a'),
    'mouth':  ('1a0812', '2c0f1e', '431a30', '5c2442'),
    'cream':  ('e08a55', 'ffbf8c', 'ffe9d2', 'ffffff'),
    'green':  ('0a7a14', '11a51e', '19c428', '3ddc48'),
    'bone':   ('6f6b64', '9f9b92', 'c6c2b8', 'ebe7dc'),
    'gold':   ('5e421c', '86602a', 'ad8140', 'cfa25c'),
    'collar': ('0c0c0e', '151518', '202024', '33333a'),
    'ribbon': ('7d0d14', 'a8141c', 'c81e26', 'dc3238'),
}
MATERIAL = {'fur': 'CB_Charcoal_Fur', 'tuft': 'CB_Graphite_Fur', 'ear': 'CB_Inner_Ear', 'nose': 'CB_Nose_Black', 'mouth': 'CB_Mouth',
            'cream': 'CB_Eye_White_And_Teeth', 'green': 'CB_Emerald_Tongue', 'bone': 'CB_Aged_Bone', 'gold': 'CB_Aged_Gold',
            'collar': 'CB_Dark_Metal', 'ribbon': 'CB_Crimson_Ribbon'}
GLOW = {}
GRAD = {'iris': ('CB_Ruby_Eyes', ((0, '2e0204'), (.25, '7a0608'), (.55, 'd01210'), (.8, 'f4301a'), (1, 'ff7a3c')), (.2, 1.5))}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
K = .0034


def P(x, sx, gy):
    return V((x * K, (sx - 750) * K, (1515 - gy) * K))


def shade(key, bias=0., var=.3, lo=0, hi=3, seed=0):
    """like lit(), but the whole face gets one variation, so quads stay whole"""
    def f(i, c, n):
        r = random.Random(i * 31 + seed * 977).uniform(-var, var)
        return key, max(lo, min(hi, int(round(1.3 + 1.4 * n.z - .35 * n.y * (n.y < 0) + bias + r))))
    return f


FUR, TUFT = shade('fur', .1, .2), shade('tuft', .1, .25)


def band(part, rows, col, closed=True):
    """solid whose section is the loop of rows; every row has the same number of points. closed: the rows go all the way round"""
    m, n = len(rows), len(rows[0])
    w = n if closed else n - 1
    v = [p for r in rows for p in r]
    f = [[r * n + k, r * n + (k + 1) % n, (r + 1) % m * n + (k + 1) % n, (r + 1) % m * n + k] for r in range(m) for k in range(w)]
    if not closed:
        f += [[r * n for r in range(m)], [r * n + n - 1 for r in range(m)]]
    part.solid(v, f, col)


def oval(cx, a, b, w, gy, n, p=.85):
    """ring at height gy, from a (front) to b (back) of the side view"""
    out = []
    for k in range(n):
        c, s = sq(2 * pi * k / n, p)
        out.append(P(cx + w * s, (a + b) / 2 - (b - a) / 2 * c, gy))
    return out


# ================================================================ body
BD = Part('Body', 'Body', P(0, 760, 1020), ROOT)
rings = []
for sx, top, bot, w in ((300, 930, 1100, 120), (345, 850, 1215, 215), (460, 800, 1292, 285), (650, 770, 1280, 305), (860, 768, 1255, 292), (1030, 785, 1222, 285), (1170, 838, 1190, 245), (1258, 950, 1110, 140)):
    ring = []
    for k in range(12):
        c, s = sq(2 * pi * k / 12, .84)
        ring.append(P(w * s, sx, (top + bot) / 2 - (bot - top) / 2 * c))
    rings.append(ring)
loft(BD, rings, FUR)
NC = Part('Neck_Center', 'Neck_Center', P(0, 520, 900), 'Body')
loft(NC, [oval(0, a, b, w, gy, 12) for gy, w, a, b in ((1010, 250, 312, 740), (900, 268, 300, 720), (800, 236, 330, 660), (690, 195, 360, 590), (620, 170, 370, 560))], shade('fur', -.6))

# ---------------------------------------------------------------- fur of the chest: layers with a zigzag hem
CH = Part('Chest', 'Chest', P(0, 330, 1000), 'Body')
tree = BVHTree.FromPolygons([tuple(v) for v in BD.v + NC.v], BD.f + [[i + len(BD.v) for i in f] for f in NC.f])


def skin(az, gy, lift):
    """point of the body at an angle round the chest (0 = front, + = the creature's left)"""
    d = V((sin(rad(az)), -cos(rad(az)), 0))
    c = P(0, 560, gy)
    h = tree.ray_cast(c + d * 6, -d)[0] or tree.find_nearest(c + d * 1.0)[0]
    return h + d * lift


def chest(steps, top, lift, col):
    """steps: (angle, height of the hem)"""
    A = [skin(a, top + 26 * (abs(a) < 20), -.03) for a, g in steps]
    M = [skin(a, top * .5 + g * .5, lift * .85) for a, g in steps]
    H = [skin(a, g, lift + .02) for a, g in steps]
    B = [skin(a, g - 22, -.05) for a, g in steps]
    band(CH, [A, M, H, B], col, False)


def mirror(s):
    return [(-a, g) for a, g in reversed(s) if a] + s


chest(mirror([(0, 1215), (14, 1130), (30, 1178), (44, 1075), (60, 1110), (76, 1010)]), 960, .055, shade('fur', .5, .3, seed=1))
chest(mirror([(0, 1040), (13, 1105), (29, 1010), (45, 1092), (60, 1000), (76, 1062), (92, 960)]), 885, .095, shade('tuft', -.25, .35, seed=2))
chest(mirror([(0, 975), (10, 915), (24, 1012), (38, 922), (52, 985), (66, 905), (82, 962), (98, 890), (114, 930), (128, 870)]), 838, .135, shade('tuft', .15, .4, seed=3))


# ================================================================ heads
def eye(part, c, d, k):
    """smooth eye on the face: dark socket, cream white, ruby iris with a soft pupil and one highlight"""
    d = V(d).normalized()
    a = V((0, 0, 1)).cross(d).normalized()              # to the right of the picture
    a = a if a.x > 0 else -a
    b = V((0, 0, 1)) - d * d.z
    b.normalize()
    N = 20

    def disc_(o, r, h, z0, z1, col, rings=((1., 0.),), val=None, seg=N):
        """rings: (part of the radius, height added)"""
        v, vals = [], {}
        cc = c + a * o[0] + b * o[1]
        for q, z in [(1., None)] + list(rings):
            for j in range(seg):
                t = 2 * pi * j / seg
                v.append(cc + a * cos(t) * r * q + b * sin(t) * h * q + d * (z0 if z is None else z1 + z))
                if val:
                    vals[len(v) - 1] = val(q if z is not None else 1., sin(t))
        m = len(rings) + 1
        f = [[i * seg + j, i * seg + (j + 1) % seg, i * seg + seg + (j + 1) % seg, i * seg + seg + j] for i in range(m - 1) for j in range(seg)]
        f += [list(range(seg)), [(m - 1) * seg + j for j in range(seg)]]
        part.solid(v, f, (col, vals) if val else (lambda i, cx, n: col))
    disc_((0, 0), 71, 72, -45, 2, ('nose', 1))
    disc_((k * 1, 0), 62, 63, -30, 4, ('cream', 1), ((1., 0),))
    disc_((k * 1, 0), 57, 58, -10, 5, ('cream', 2), ((1., 0),))
    o = -k * 10
    disc_((o * .8, 0), 53, 60, -10, 6.5, 'iris', ((1., 0), (.86, 1), (.62, 2), (.42, 2.5), (.30, 2.5)),
          lambda q, s: {1.: .16, .86: .50 - .22 * s, .62: .56 - .40 * s, .42: .36 - .25 * s, .30: .08}[q])
    disc_((o - 15, 25), 16, 17, 2, 10.5, ('cream', 3), seg=12)
    disc_((o + 17, -30), 6, 6, 2, 10, ('cream', 1), seg=6)


def lid(part, c, d):
    """eyelid: a thin dome of fur with a dark curve, kept inside the dark socket, 20 pixels behind the face of the eye.
    The animation brings it forward, the top first, so it covers the eye from top to bottom"""
    d = V(d).normalized()
    a = V((0, 0, 1)).cross(d).normalized()
    a = a if a.x > 0 else -a
    b = (V((0, 0, 1)) - d * d.z).normalized()
    N, rows = 20, []
    for q, z in ((.97, -9), (1., -3), (.97, 0), (.90, 1.5)):
        rows.append([c + a * cos(2 * pi * j / N) * 67 * q + b * sin(2 * pi * j / N) * 68 * q + d * (z - 20) for j in range(N)])
    loft(part, rows, lambda i, cx, n: ('fur', 0) if i < N else ('tuft', 2))
    arc = [(-56, 4), (-40, -17), (-15, -28), (15, -28), (40, -17), (56, 4)]
    band(part, [[c + a * x * q + b * (y + g) + d * (z - 20) for x, y in arc] for q, g, z in ((1, 7, -4), (1, 7, 5), (1, -7, 5), (1, -7, -4))], ('nose', 1), False)


def pointed_ear(p, s, lean=0.):
    """upright wolf ear with a real cup"""
    X = lambda x, y, z: V((s * (x - lean * max(0, z - 120) / 290), y, z))
    rim = [X(250, 0, 92), X(290, 10, 175), X(294, 24, 268), X(266, 30, 368), X(228, 36, 412), X(190, 20, 360), X(142, -12, 262), X(168, -34, 165)]
    c = sum(rim, V()) / 8
    n = (rim[1] - rim[6]).cross(rim[4] - rim[0]).normalized()
    n = n if n.y < 0 else -n
    q = [c + (r - c) * .80 + n * 3 for r in rim]
    q[4] = c + (rim[4] - c) * .80 + n * 3
    deep = [c + (r - c) * .52 - n * 42 for r in rim]
    back = [X(248, 120, 80), X(278, 128, 160), X(274, 110, 262), X(248, 76, 362), X(226, 50, 408), X(168, 74, 338), X(96, 100, 238), X(120, 90, 130)]
    loft(p, [deep, q, rim, back], lambda i, cc, m: ('ear', 1) if i < 8 or i == 24 else ('tuft', 1) if i < 16 else FUR(i, cc, m))
    for (x, z), (x1, z1), w in (((172, 172), (200, 256), 26), ((200, 140), (232, 214), 26), ((156, 212), (172, 292), 20)):
        a, b = X(x, 0, z), X(x1, 0, z1)
        for r, g in ((a, 4), (b, -6)):
            r.y = c.y - (n.x * (r.x - c.x) + n.z * (r.z - c.z)) / n.y - g
        spike(p, a, b, w, 12, n, lambda i, cc, m: ('tuft', 2 if i % 2 else 1))


def folded_ear(p, s, inner=False):
    """ear that rises and folds forward and down; the inner one stands higher and closer to the head"""
    def X(x, y, z):
        if inner:
            x, z = 110 + (x - 110) * .78, z + (52 if z > 215 or x > 280 else -20)
        th = rad(48 if inner else 0)                   # the flap turns a little to the front
        dx, dy = x - 170, y - 25
        if inner or x > 170:
            x, y = 170 + dx * cos(th) + dy * sin(th) * .6, 25 - dx * sin(th) + dy * cos(th)
        return V((s * x, y, z))
    stem = [X(105, -30, 205), X(120, 120, 200), X(238, -20, 85), X(245, 110, 70), X(176, -62, 246), X(194, 116, 246), X(236, -70, 222), X(256, 112, 220)]
    hull(p, stem, FUR, 3)
    top = [X(186, -76, 252), X(202, 126, 252), X(296, 142, 176), X(352, 78, 84), X(376, -14, 22), X(352, -84, 72), X(290, -100, 176)]
    m = sum(top, V()) / 7
    out = V((s * .76, 0, .65))
    low = [m + (q - m) * .94 - out * 24 for q in top]
    mid = [m + (q - m) * .72 + out * 7 for q in top]
    loft(p, [low, top, mid], lambda i, c, n: ('fur', 0) if i == 14 else FUR(i, c, n))


def head(tag, at, s, yaw, roll, ears):
    """everything in pixels around the middle of the skull: x to the creature's left, y back, z up"""
    M = Matrix.Rotation(rad(yaw), 3, 'Z') @ Matrix.Rotation(rad(roll), 3, 'Y')
    G, new = 'Head_' + tag, []

    def part(name, origin, parent):
        p = Part(name, G, origin, parent)
        new.append(p)
        return p
    H = part('Head_' + tag, (0, 110, -190), 'Neck_' + tag)
    N, rr = 12, []
    for z, w, a, b in ((-300, 130, 10, 120), (-232, 205, -45, 175), (-165, 243, -118, 200), (-95, 262, -172, 212), (-20, 264, -183, 216), (52, 262, -186, 212), (78, 256, -198, 206), (142, 226, -176, 182), (202, 172, -128, 142), (244, 104, -74, 90), (262, 40, -26, 42)):
        ring = []
        for k in range(N):
            c, q = sq(2 * pi * k / N, .90)
            ring.append(V((w * q, (a + b) / 2 - (b - a) / 2 * c, z)))
        rr.append(ring)
    loft(H, rr, lambda i, c, n: ('fur', 1) if 3 * N <= i < 5 * N and n.y < -.5 else shade('fur', -.12, .04)(i, c, n))
    skull = BVHTree.FromPolygons([tuple(v) for v in H.v], H.f)
    on = lambda x, z, l=0.: skull.ray_cast(V((x, -600, z)), V((0, 1, 0)))[0] + V((0, -l, 0))
    for k in (-1, 1):
        # cheek: one piece with three points, part of the face
        band(H, [[V((k * x, y, z)) for x, y, z in r] for r in (
            ((140, -150, -84), (142, -158, -100), (142, -160, -120), (164, -144, -136), (178, -118, -168), (182, -90, -205), (160, -70, -250)),
            ((236, -112, -44), (266, -92, -80), (262, -92, -108), (266, -86, -146), (252, -84, -180), (240, -70, -222), (186, -66, -262)),
            ((268, -20, -30), (330, 0, -84), (310, -12, -104), (346, 0, -156), (304, -8, -186), (312, 6, -244), (222, -10, -276)),
            ((250, 100, -20), (262, 120, -60), (262, 110, -90), (258, 130, -130), (246, 110, -165), (226, 120, -210), (180, 100, -262)))],
            lambda i, c, n: ('tuft', max(0, min(3, int(round(1.3 + .75 * n.z + (.15 if i % 2 else -.15)))))), False)
        # brow
        br = [(58, 66), (62, 100), (98, 122), (146, 112), (150, 92), (112, 78)]
        q = [on(k * x, z, -10) for x, z in br]
        loft(H, [q, [on(k * x, z, 9) for x, z in br], [on(k * (102 + (x - 102) * .72), 95 + (z - 95) * .66, 17) for x, z in br]], lambda i, c, n: ('tuft', 3 if n.z > -.35 else 1))
    MZ = part('Muzzle_' + tag, (0, -150, -110), H.name)
    rr = []
    for y, tw, top, mw, mid, lw, bot in ((-85, 72, -4, 172, -120, 146, -172), (-180, 58, -36, 156, -128, 128, -192), (-248, 60, -64, 122, -138, 96, -222), (-296, 50, -80, 82, -142, 58, -222)):
        half = [(tw, top), ((tw + mw) / 2 + 12, (top + mid) / 2 + 12), (mw, mid), (lw, bot + 12), (lw * .5, bot)]
        rr.append([V((0, y, top + 5))] + [V((x, y + abs(x) * .10, z)) for x, z in half] + [V((0, y, bot + 14))] + [V((-x, y + abs(x) * .10, z)) for x, z in reversed(half)])
    loft(MZ, rr, shade('tuft', .25, .22))
    NS = part('Nose_' + tag, (0, -305, -115), MZ.name)
    hull(NS, [V((k * x, y, z)) for k in (-1, 1) for x, y, z in ((44, -270, -66), (56, -300, -72), (64, -318, -88), (63, -322, -118), (44, -326, -138), (14, -324, -164), (32, -338, -96), (20, -336, -140), (16, -285, -160))], lambda i, c, n: ('nose', 3 if n.z > .6 else 2 if n.z > .1 else 1), 3)
    for k in (-1, 1):
        hull(NS, [V((k * x, y, z)) for x, z in ((30, -118), (52, -116), (50, -128), (34, -134)) for y in (-338, -312)], ('nose', 0), 1)
    hull(MZ, [V((x, y, z)) for x in (-3.5, 3.5) for y, z in ((-300, -150), (-305, -160), (-300, -212), (-280, -212))], ('nose', 0), 1)
    # mouth: the upper teeth stay with the head, the jaw opens on its own joint
    MO = part('Mouth_' + tag, (0, -110, -190), H.name)
    hull(MO, [V((k * x, y, z)) for k in (-1, 1) for x, y, z in ((146, -88, -160), (136, -120, -180), (84, -210, -200), (108, -120, -245), (60, -168, -298), (110, 0, -180), (90, 0, -280))], ('mouth', 0), 4)
    for k in (-1, 1):
        spike(MO, (k * 78, -240, -200), (k * 72, -250, -262), 19, 13, (0, -1, 0), ('cream', 3))
        spike(MO, (k * 106, -182, -190), (k * 105, -188, -216), 10, 8, (0, -1, 0), ('cream', 2))
    JW = part('Jaw_' + tag, (0, -60, -200), H.name)
    rr = []
    for L, O, B in (((168, -40, -152), (238, -6, -215), (175, 90, -296)), ((152, -92, -178), (212, -76, -238), (160, 0, -322)), ((126, -146, -236), (166, -134, -276), (124, -80, -342)),
                    ((92, -190, -282), (112, -184, -312), (86, -142, -354)), ((52, -218, -310), (62, -216, -334), (50, -182, -364)), ((20, -227, -316), (24, -227, -338), (20, -196, -367))):
        q = [L, (L[0] * .5 + O[0] * .5 + 5, L[1] * .5 + O[1] * .5 - 3, L[2] * .5 + O[2] * .5), O, B]
        inn = (L[0] * .84, L[1] + 14, L[2] - 6)
        rr.append([V(x) for x in q] + [V((-x, y, z)) for x, y, z in reversed(q)] + [V((-inn[0], inn[1], inn[2])), V(inn)])
    loft(JW, rr, lambda i, c, n: ('mouth', 1) if i < 50 and i % 10 == 8 else ('mouth', 3) if i < 50 and i % 10 in (7, 9) else shade('fur', .3, .25)(i, c, n))
    for k in (-1, 1):
        for x, y, z, h in ((66, -200, -304, 48), (104, -160, -264, 20), (122, -132, -236, 18), (136, -104, -205, 15)):
            spike(JW, (k * x, y, z - 6), (k * (x - 2), y - 4, z + h), 16 if h > 40 else 10, 12 if h > 40 else 8, (0, -1, 0), ('cream', 3 if h > 40 else 2))
    TG = part('Tongue_' + tag, (0, -90, -218), JW.name)
    cur = Curve([V((0, -60, -212)), V((0, -140, -224)), V((0, -200, -250)), V((0, -236, -286)), V((0, -246, -322)), V((0, -240, -356))], (0, -.3, 1))
    rows = []
    for x, h, w in ((0, 12, 48), (.3, 14, 58), (.5, 14, 62), (.68, 14, 63), (.82, 13, 58), (.92, 11, 44), (1, 6, 20)):
        c, t, u, sd = cur.at(x)
        # section with a crease along the middle of the top
        rows.append([c + sd * w * a + u * h * b for a, b in ((0, .45), (.07, .95), (.6, .9), (1, .1), (.7, -.8), (0, -1), (-.7, -.8), (-1, .1), (-.6, .9), (-.07, .95))])
    loft(TG, rows, lambda i, c, n: ('green', 0 if i < 40 and i % 10 in (0, 9) else 2 if i < 60 and i % 10 in (0, 1, 2, 7, 8, 9) else 1))
    EY = part('Eyes_' + tag, (0, -170, -18), H.name)
    for k in (-1, 1):
        d = V((k * .42, -1, .03))
        eye(EY, on(k * 141, -14, 4), d, k)
        lid(part('Eyelid_%s_%s' % ('Left' if k > 0 else 'Right', tag), on(k * 141, -14, 4), H.name), on(k * 141, -14, 4), d)
    for k, side in ((-1, 'Right'), (1, 'Left')):
        E = part('Ear_%s_%s' % (side, tag), (k * 175, 40, 170), H.name)
        kind = ears[side]
        if kind[0] == 'up':
            pointed_ear(E, k, kind[1])
        else:
            folded_ear(E, k, kind[1])
    for p in new:
        p.v = [at + M @ (v * K * s) for v in p.v]
        p.origin = at + M @ (p.origin * K * s)


def hood(part, cur, rows, hem, n, col, turn=0.):
    """fur that comes down from the head round a neck and ends in points. rows: (x, half depth, half width); hem: (x short, x long, radius)"""
    def ring(xs, h, w):
        out = []
        for k in range(n):
            a, b = sq(2 * pi * (k + turn) / n, .92)
            c, t, u, sd = cur.at(xs[k % len(xs)])
            out.append(c + u * a * h + sd * b * w)
        return out
    rr = [ring([x], h, w) for x, h, w in rows]
    x0, x1, r = hem
    rr.append(ring([x1, x0], r, r))
    rr.append(ring([x0 - .06], r * .72, r * .72))
    rr.append(ring([rows[0][0]], rows[0][1] * .6, rows[0][2] * .6))
    band(part, rr, col)


SIDE_X, SIDE_S = 458, .885
for k, tag in ((-1, 'Right'), (1, 'Left')):
    n = Part('Neck_' + tag, 'Neck_' + tag, P(k * 175, 610, 950), 'Body')
    cur = Curve([P(k * 405, 715, 560), P(k * 372, 700, 700), P(k * 272, 672, 800), P(k * 150, 645, 890), P(k * 70, 625, 960)], (0, 1, 0))
    tube(n, cur, [(0, .50, .50), (.35, .54, .53), (.7, .44, .48), (1, .34, .40)], shade('fur', -.1), 12, .95)
    F = Part('Fur_Neck_' + tag, 'Fur_Details', cur.at(.45)[0], n.name)
    hood(F, cur, [(.0, .66, .68), (.15, .72, .72), (.30, .74, .72)], (.33, .43, .74), 12, shade('fur', .15, .22, seed=5))
MN = Part('Fur_Neck_Center', 'Fur_Details', P(0, 520, 700), 'Neck_Center')
rows = [oval(0, 400, b, w, gy, 12, .9) for gy, b, w in ((540, 545, 215), (610, 592, 232), (665, 632, 238))]
hem = [(oval(0, 400, 668, 246, 765, 12, .9) if k % 2 == 0 else oval(0, 400, 655, 240, 700, 12, .9))[k] for k in range(12)]
band(MN, rows + [hem, oval(0, 420, 590, 190, 690, 12, .9), oval(0, 420, 510, 170, 545, 12, .9)], shade('fur', .15, .2, seed=6))
# the mane of the side heads lies on the shoulders and ends in points
for k, tag in ((-1, 'Right'), (1, 'Left')):
    st = ((520, 840, 260), (550, 915, 330), (588, 872, 392), (648, 985, 420), (702, 895, 436), (752, 960, 430), (798, 872, 408), (846, 915, 364), (884, 835, 300), (915, 800, 220))
    q = shade('tuft', -.1, .35, seed=9)
    band(PARTS['Fur_Neck_' + tag], [[P(k * (x - 14), sx * .8 + 140, 770) for sx, g, x in st], [P(k * (x + 22), sx, (g + 790) / 2) for sx, g, x in st],
                                    [P(k * x, sx, g) for sx, g, x in st], [P(k * (x - 120), sx * .8 + 140, g - 45) for sx, g, x in st]], q, False)
head('Center', P(0, 350, 460), 1., 0, 0, {'Right': ('up', 0), 'Left': ('up', 0)})
head('Right', P(-SIDE_X, 700, 511), SIDE_S, -27, -9, {'Right': ('fold', False), 'Left': ('up', 85)})
head('Left', P(SIDE_X, 700, 511), SIDE_S, 27, 9, {'Right': ('fold', True), 'Left': ('fold', False)})

# ================================================================ collar and skull
CO = Part('Collar', 'Skull_Necklace', P(0, 490, 850), 'Neck_Center')
ax = V((0, -.33, 1)).normalized()
cc, ra, rb = P(0, 492, 792), 246 * K, 276 * K
a = (V((0, -1, 0)) - ax * V((0, -1, 0)).dot(ax)).normalized()
b = ax.cross(a)
rr = []
for off, h in ((.05, -.15), (.075, -.125), (.075, .125), (.05, .15), (-.03, .15), (-.03, -.15)):
    rr.append([cc + a * cos(2 * pi * k / 20) * (ra + off) + b * sin(2 * pi * k / 20) * (rb + off) + ax * h for k in range(20)])
band(CO, rr, lambda i, c, n: ('collar', 3 if i // 20 in (2, 0) else 1 + (i % 2) if i // 20 == 1 else 0))
for j in range(-6, 7):
    if j == 0:
        continue
    q = rad(j * 26)
    o = (a * cos(q) + b * sin(q)).normalized()
    p0 = cc + a * cos(q) * ra + b * sin(q) * rb + o * .07
    s = ax.cross(o)
    v = [p0 + s * .085 + ax * .085, p0 - s * .085 + ax * .085, p0 - s * .085 - ax * .085, p0 + s * .085 - ax * .085, p0 + o * .20 + ax * .015]
    CO.solid(v, [[0, 1, 2, 3], [0, 1, 4], [1, 2, 4], [2, 3, 4], [3, 0, 4]], lambda i, c, n: ('tuft', 2 if n.z > .3 else 1 if n.z > -.3 else 0))
SK = Part('Skull_Pendant', 'Skull_Necklace', P(0, 262, 870), 'Collar')
S = lambda x, y, gy: P(x, 222 + y, gy)
torus(SK, S(0, 6, 880), (1, 0, 0), (.125, .085), .024, lit('gold', 1, 3), 12, 4)
face = [(26, 903), (56, 918), (80, 950), (87, 990), (80, 1022), (56, 1040), (50, 1050)]
ringof = lambda q, y: [S(x * q, y, 975 + (g - 975) * q) for x, g in face] + [S(-x * q, y, 975 + (g - 975) * q) for x, g in reversed(face)]
loft(SK, [ringof(.80, 46), ringof(1.0, 24), ringof(1.0, 4), ringof(.97, -4), ringof(.84, -24), ringof(.52, -36)], lambda i, c, n: ('gold', 1) if 28 <= i < 42 else ('bone', max(0, min(3, int(round(1.45 + 1.3 * n.z - .45 * (i % 2)))))))
hull(SK, [S(k * x, y, g) for k in (-1, 1) for x, y, g in ((50, -20, 1030), (46, 18, 1030), (43, -24, 1078), (38, 12, 1078), (22, -34, 1036), (20, -32, 1076))], lit('bone', 1, 2, .2, .2), 3)
for x, w, g in ((-32, 12, 1092), (0, 15, 1096), (32, 12, 1092)):
    hull(SK, [S(x + dx * w, y, gg) for dx in (-1, 1) for y, gg in ((-32 + abs(x) * .2, 1066), (6, 1066), (-30 + abs(x) * .2, g), (4, g))], ('bone', 3 if x else 2), 2)
for x in (-17, 17):
    hull(SK, [S(x + dx, y, g) for dx in (-3, 3) for y in (-31, 0) for g in (1070, 1090)], ('gold', 1), 1)
for k in (-1, 1):                                       # slanted sockets with an aged gold rim, really hollow
    o = [(-29, 6), (-23, -9), (26, -30), (35, -5), (20, 18), (-16, 23)]
    rg = lambda q, y: [S(k * (43 + dx * q), y + abs(43 + dx * q) * .16, 1000 + dy * q) for dx, dy in o]
    band(SK, [rg(1.24, -18), rg(1.19, -52), rg(1.0, -53), rg(.94, -20)], lambda i, c, n: ('gold', 2 if i // 6 < 2 else 0))
    loft(SK, [rg(1.02, -10), rg(1.02, -48)], ('nose', 0))
hull(SK, [S(x, y, g) for x, g in ((0, 1018), (-13, 1044), (0, 1038), (13, 1044)) for y in (-41, -10)], ('nose', 0), 1)


# ================================================================ legs and paws
def leg(name, x, up, low, paw, s, w):
    """up, low: rows (gy, front, back, half width); paw: (front, back)"""
    U = Part(name + '_Upper_Leg', 'Legs', P(x * s, (up[1][1] + up[1][2]) / 2, up[1][0]), 'Body')
    loft(U, [oval(x * s, a, b, hw, gy, 10, .72) for gy, a, b, hw in up], FUR)
    L = Part(name + '_Lower_Leg', 'Legs', P(x * s, (low[0][1] + low[0][2]) / 2, low[0][0]), U.name)
    loft(L, [oval(x * s, a, b, hw, gy, 10, .72) for gy, a, b, hw in low], FUR)

    def at(gy, e):                                      # a little outside the leg
        i = max(0, min(len(low) - 2, sum(gy >= r[0] for r in low) - 1))
        q = (gy - low[i][0]) / (low[i + 1][0] - low[i][0])
        _, a, b, hw = [low[i][j] + (low[i + 1][j] - low[i][j]) * q for j in range(4)]
        return oval(x * s, a - e, b + e, hw + e, gy, 20, .72)
    zig = lambda e, d: [at(1376 + d, e)[k] if k % 2 else at((1338, 1352)[k // 2 % 2] + d, e)[k] for k in range(20)]
    band(L, [at(1450, 4), at(1408, 4), zig(3, 0), zig(-9, 8), at(1450, -9)], shade('tuft', .1, .25, seed=int(x)))
    f, k = paw
    W = Part(name + '_Paw', 'Paws', P(x * s, (f + k) / 2, 1425), L.name)
    pad = [oval(x * s, a, b, hw, gy, 12, .62) for gy, a, b, hw in ((1515, f + 40, k, w - 6), (1488, f + 32, k + 2, w), (1452, f + 52, k, w - 4), (1418, f + 92, k - 8, w - 16))]
    loft(W, pad, TUFT)
    for j in range(4):
        q = (j - 1.5) / 1.5
        y0, cx, hw = f + 16 * abs(q) ** 2, x * s + (j - 1.5) * w * .485, w * .228
        sec = [(100, 1513), (6, 1513), (0, 1494), (10, 1464), (34, 1441), (100, 1424)]
        rows = [[P(cx + hw * t, y0 + y + ins * (0 < i < 5), g + ins * .55 * (g < 1500)) for i, (y, g) in enumerate(sec)] for t, ins in ((-1, 15), (-.62, 2), (.62, 2), (1, 15))]
        loft(W, rows, shade('tuft', .2, .2, seed=j))
        hull(W, [P(cx + dx, y0 + dy, g) for dx, dy, g in ((-10, 12, 1486), (10, 12, 1486), (-10, 14, 1514), (10, 14, 1514), (0, -9, 1498), (0, -11, 1513))], ('nose', 1), 1)


for s, side in ((-1, 'Right'), (1, 'Left')):
    leg('Front_' + side, 230, [(930, 440, 640, 60), (1040, 392, 690, 108), (1170, 408, 712, 114), (1270, 440, 696, 108), (1325, 458, 668, 94)],
        [(1290, 454, 682, 98), (1370, 452, 650, 95), (1440, 436, 626, 96), (1480, 430, 620, 98)], (366, 618), s, 112)
    leg('Hind_' + side, 214, [(860, 1060, 1190, 50), (970, 992, 1262, 100), (1090, 985, 1276, 114), (1200, 1030, 1272, 108), (1285, 1105, 1296, 90), (1320, 1144, 1294, 79)],
        [(1262, 1100, 1304, 86), (1330, 1134, 1300, 82), (1420, 1136, 1286, 84), (1480, 1120, 1278, 86)], (1046, 1282), s, 102)

# ================================================================ tail: sleeves of fur that open towards the tip
TC = Curve([P(0, 1175, 890), P(0, 1290, 935), P(0, 1410, 965), P(0, 1512, 925), P(0, 1558, 815), P(0, 1535, 690), P(0, 1428, 540)], (0, 0, 1))
rt = lambda x: float(np.interp(x, (0, .15, .3, .42, .55, .68, .8, .9, 1), (50, 56, 66, 88, 104, 102, 78, 44, 4))) * K
par, TN = 'Body', 12


def sleeve(p, x0, x1, long_, end, col):
    """x0..x1 along the tail; long_ = how far the points pass the valleys; end = the next sleeve starts inside"""
    m = 4
    ring = lambda f, q: [(lambda c, t, u, sd: c + u * cos(2 * pi * k / TN) * rt(xx) * q + sd * sin(2 * pi * k / TN) * rt(xx) * q * .97)(*TC.at(xx)) for k in range(TN) for xx in (f(k),)]
    rr = [ring(lambda k: x0, .80)] + [ring(lambda k, j=j: x0 + (x1 - x0) * j / m, (.94, 1.0, 1.02, 1.05)[j - 1]) for j in range(1, m)]
    if end:
        hem = []
        for k in range(TN):
            xx = x1 + (long_ * (.95 if k % 4 == 1 else .7) if k % 2 else -.01)
            c, t, u, sd = TC.at(xx)
            o = u * cos(2 * pi * k / TN) + sd * sin(2 * pi * k / TN)
            hem.append(c + o * (rt(x1) * 1.05 + (.05 if k % 2 else .0)))
        rr += [hem, ring(lambda k: x1 - .05, .78), ring(lambda k: x0 + .01, .5)]
        band(p, rr, col)
    else:
        rr.append(ring(lambda k: 1., 1.))
        loft(p, rr, col)


for i, (x0, x1, L, nm) in enumerate(((0, .40, .10, 'Tail_Base'), (.30, .56, .12, 'Tail_Middle'), (.47, .74, .12, 'Tail_Upper'), (.62, 1, 0, 'Tail_Tip'))):
    p = Part(nm, 'Tail', TC.at(x0)[0], par)
    sleeve(p, x0, x1, L, i < 3, shade(('fur', 'fur', 'tuft', 'tuft')[i], (.1, .25, -.1, .2)[i], .3, seed=i + 20))
    par = nm

# ================================================================ ribbon
RB = Part('Tail_Ribbon', 'Tail_Ribbon', TC.at(.27)[0], 'Tail_Base')
RED = shade('ribbon', .35, .3)
c, t, u, sd = TC.at(.27)
r = rt(.27)
ring = lambda q, h: [c + u * cos(2 * pi * k / 14) * (r + q) + sd * sin(2 * pi * k / 14) * (r + q) + t * h for k in range(14)]
band(RB, [ring(.03, -.09), ring(.06, 0), ring(.03, .09), ring(-.05, .09), ring(-.05, -.09)], RED)
out = sd if sd.x > 0 else -sd
knot = c + out * (r + .10)
ex = V((0, 1, 0))
hull(RB, [knot + ex * a * .085 * q + V((0, 0, 1)) * b * .10 * q + out * o for q, o in ((1, -.08), (1.08, 0), (.7, .085)) for a, b in ((-1, -.5), (-1, .5), (-.4, 1), (.4, 1), (1, .5), (1, -.5), (.4, -1), (-.4, -1))], RED, 4)


def loop(tip, w):
    """bow loop: a ribbon that leaves the knot, turns round and comes back, open at the sides"""
    d = V(tip) - knot
    L = d.length
    d.normalize()
    s = d.cross(out).normalized()
    o = s.cross(d).normalized()
    o = o if o.dot(out) > 0 else -o
    g = []
    for x, h, q in ((.02, .05, .40), (.22, .15, .66), (.55, .20, .92), (.86, .15, 1.05), (1., .02, 1.10), (.88, -.10, 1.05), (.55, -.13, .90), (.22, -.08, .62), (.02, -.03, .40)):
        g.append([knot + d * L * x + o * h + s * w * q * j + d * .025 * abs(j) * x for j in (-1, -.35, .35, 1)])
    sheet(RB, g, .034, lambda i, j, side: ('ribbon', 1 if side == 2 else ((2, 3, 2, 1) if side else (1, 1, 0, 0))[i] if i < 4 else (1, 0)[side]))


loop(P(0, 1296, 818) + out * (r + .22), .185)
loop(P(0, 1478, 990) + out * (r + .42), .20)


def strand(pts, w):
    """hanging end with a swallow-tail cut"""
    cv = Curve(pts, out)
    g = []
    m = 6
    for i in range(m + 1):
        q, tt, uu, ss = cv.at(i / m)
        ww = w * min(1, .55 + .25 * i)
        e = i == m
        g.append([q + ss * ww + tt * (.10 if e else 0), q - tt * (.05 if e else 0), q - ss * ww + tt * (.10 if e else 0)])
    sheet(RB, g, .036, lambda i, j, side: ('ribbon', 1 if side == 2 else (1, 2, 2, 2, 2, 1)[i]))


strand([knot - out * .03, P(0, 1348, 1000) + out * (r + .12), P(0, 1362, 1105) + out * (r + .22), P(0, 1398, 1212) + out * (r + .20)], .105)
strand([knot - out * .03, P(0, 1408, 1005) + out * (r + .18), P(0, 1442, 1085) + out * (r + .34), P(0, 1508, 1152) + out * (r + .46)], .10)
result = build()
