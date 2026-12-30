"""Builds the Phoenix (second version, from the new reference sheet). 1 unit = 1 stud, faces -Y, +X is the creature's left.
P(dx, sx, gy): pixels of the SIDE view of the reference: dx from the middle, sx front to back, gy down (ground at 792).
Few and large feathers, each facet with one flat colour. Each wing has four joints, so it can fold in its own plane; each tail plume has three."""
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = globals().get('OUT_DIR', BL + r"\_Region3\Fenix"), 'Phoenix', 'PX_', 'Phoenix_Root'
PAL = {
    'crim':  ('760c12', '9c1216', 'bd1c1a', 'd62c20'),
    'red':   ('a8161a', 'cc231b', 'e8391f', 'fb5a2c'),
    'cream': ('c99a6e', 'e3bf92', 'f4dab0', 'fdeccc'),
    'gold':  ('b9760f', 'dc9a18', 'f7b926', 'ffd552'),
    'claw':  ('3c3436', '584e50', '786c6c', '9a8e8a'),
    'eye':   ('0f9a58', '2fdc8c', '8cf7c0', 'f0fff6'),
    'dark':  ('14060a', '240a10', '3a0f16', '541820'),
}
MATERIAL = {'crim': 'PX_Crimson_Body', 'red': 'PX_Red_Head', 'cream': 'PX_Cream_Belly', 'gold': 'PX_Yellow_Beak_And_Feet', 'claw': 'PX_Talons', 'eye': 'PX_Emerald_Eyes', 'dark': 'PX_Eye_Contours'}
GLOW = {'crim': .04, 'red': .08, 'gold': .08, 'eye': .9}
GRAD = {'wine':  ('PX_Wing_Wine', [(0, '4a0812'), (.5, '6f0f1a'), (1, '981a20')], (.2, 5)),
        'fire':  ('PX_Wing_Red', [(0, 'a81318'), (.35, 'cf231a'), (.65, 'ec3c1c'), (1, 'ff6a24')], (.2, 3.4)),
        'blaze': ('PX_Wing_Gold', [(0, 'c61e19'), (.28, 'e23a19'), (.52, 'f55e18'), (.70, 'ff8a18'), (.85, 'ffb41e'), (1, 'ffdc3c')], (.45, 1.5)),
        'plume': ('PX_Tail_Flames', [(0, '8c0f15'), (.25, 'b81a1a'), (.5, 'dc2c1b'), (.64, 'f4551a'), (.77, 'ff8a18'), (.89, 'ffb822'), (1, 'ffe046')], (.55, 1.5)),
        'burn':  ('PX_Breath_Fire', [(0, 'fff0a0'), (.25, 'ffcc34'), (.52, 'ff8c1a'), (.76, 'f24a16'), (1, 'b81a14')], (-1.2, .0)),
        'smoke': ('PX_Red_Smoke', [(0, '7c0f1e'), (.5, 'd2261f'), (1, 'ff7a30')], (-.2, 1.6))}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
exec(open(BL + r"\_Kit\shapes_kit.py", encoding="utf-8").read())
exec(open(BL + r"\_Kit\organic_kit.py", encoding="utf-8").read())
K = .026
DOME = (36, 68)
SIDES = ((-1, 'Right'), (1, 'Left'))


def P(dx, sx, gy):
    return V((dx * K, (sx - 490) * K, (792 - gy) * K))


def px(*rows):
    return [(x, h * K, w * K) for x, h, w in rows]


CRIM, RED = tone('crim', 0, 3, 1.6, 1.2, .30), tone('red', 0, 3, 1.6, 1.1, .30)
CREAM, GOLD, CLAW = tone('cream', 0, 3, 2.0, .9, .25), tone('gold', 0, 3, 1.7, 1.1, .22), tone('claw', 0, 3, 1.5, 1.1, .2)


def flat(g, v, jit=.07):
    """one colour of a gradient for a whole facet"""
    return g, Same(v + R.uniform(-jit, jit))


QUILL = ((0, .34), (.24, .76), (.50, 1), (.76, .70))
SPIKE = ((0, .60), (.30, 1), (.62, .72))


def quill(part, root, tip, w, th, nrm, g, v0=0., v1=1., side=0., bend=0., shape=QUILL, jit=.05):
    """broad pointed feather with a ridge on both faces; g: gradient (v0 at the root, v1 at the tip) or a colour function"""
    root, tip = V(root), V(tip)
    d = tip - root
    L = d.length
    t = d / L
    n = V(nrm)
    n = (n - t * n.dot(t)).normalized()
    s = t.cross(n)
    v = []
    for i, (x, q) in enumerate(shape):
        c = root + d * x + s * side * sin(pi * x) * L + n * bend * sin(pi * x) * L
        a = (.90, 1.08)[i % 2] if 0 < i else 1
        v += [c + s * w * q * a, c + n * th * (.4 + .6 * q), c - s * w * q * (2 - a), c - n * th * (.4 + .6 * q)]
    v.append(tip)
    m, f = len(shape), []
    for i in range(m - 1):
        for k in range(4):
            a, b, c, e = i * 4 + k, i * 4 + (k + 1) % 4, i * 4 + 4 + (k + 1) % 4, i * 4 + 4 + k
            f += [[a, b, c], [a, c, e]] if (i + k) % 2 else [[a, b, e], [b, c, e]]
    f += [[(m - 1) * 4 + k, (m - 1) * 4 + (k + 1) % 4, m * 4] for k in range(4)] + [[0, 1, 2, 3]]
    if callable(g):
        part.solid(v, f, g)
    else:
        part.solid(v, f, lambda i, c, nn: flat(g, v0 + (v1 - v0) * (.02 + (c - root).dot(t) / L * 1.12) + (.05 if (c - root).dot(s) > 0 else -.05), jit))


def tongue(part, pts, w, th, g, v0, v1, n=5, up=(0, -1, .5), shape=((0, .70), (.16, 1), (.34, .92), (.52, .74), (.70, .50), (.86, .24), (1, .02))):
    """wavy lick of fire along points, one colour on each facet"""
    c = Curve(pts, up, 6)
    at = [c.at(i / 40)[0] for i in range(41)]

    def col(i, p, nn):
        x = min(range(41), key=lambda k: (at[k] - p).length_squared) / 40
        return flat(g, v0 + (v1 - v0) * x + .08 * nn.z, .05)
    tube(part, c, [(x, th * q, w * q) for x, q in shape], col, n)
    return c


def spine(pts, n=14):
    """curve through (sx, gy, half height, half width) and its rows, each one at its own point"""
    c = Curve([P(0, a, b) for a, b, _, _ in pts], (0, 0, 1), n)
    return c, [(c.l[i * n] / c.len, h * K, w * K) for i, (_, _, h, w) in enumerate(pts)]


def flesh(part, sk, x0, x1, steps, n, col, ends=(True, True), wob=.03):
    rr = []
    for i in range(steps + 1):
        x = x0 + (x1 - x0) * i / steps
        c, t, u, s = sk.c.at(x)
        h, w = sk.size(x)
        r = []
        for k in range(n):
            a = 2 * pi * (k + .5 * (i % 2)) / n
            g = 1 + random.Random('%d %.3f %.3f' % (i, x0, cos(a))).uniform(-wob, wob)
            r.append(c + u * cos(a) * h * g + s * sin(a) * w * g)
        rr.append(r)
    domed(part, rr, col, ends, .75)


# ================================================================ body and neck: one line from the rump to the head
SC, SR = spine([(537, 705, 8, 9), (518, 699, 18, 17), (495, 690, 26, 22), (471, 679, 29, 23.5), (452, 662, 24, 21), (445, 643, 17, 15.5), (441, 627, 13.5, 12), (432, 612, 12, 11)])
SK = Skin(SC, SR)
EMPTIES.append(('Anim_Corpo', P(0, 494, 690), ROOT))
X1, X2 = SR[4][0], SR[5][0] + .03
AX = [(SC.at(i / 80), i / 80) for i in range(81)]


def coat(i, c, n):
    """cream in front and below, red everywhere else"""
    (p, t, u, s), x = min(AX, key=lambda q: (q[0][0] - c).length_squared)
    d = c - p
    h, w = SK.size(x)
    a = math.degrees(math.atan2(abs(d.dot(s)) / w, -d.dot(u) / h))
    lim = 68 - 20 * max(0, x - .55) / .45 - 22 * max(0, .28 - x) / .28
    return CREAM(i, c, n) if a < lim else (RED if c.z > 3.0 and n.z > -.2 else CRIM)(i, c, n)


TO = Part('Torso', 'Body', P(0, 494, 690), 'Anim_Corpo')
NK = Part('Neck', 'Body', SC.at(X1)[0], 'Torso')
NU = Part('Neck_Upper', 'Body', SC.at(X2)[0], 'Neck')
flesh(TO, SK, 0, X1 + .03, 6, 12, coat)
flesh(NK, SK, X1 - .02, X2 + .01, 2, 11, coat)
flesh(NU, SK, X2 - .02, 1, 2, 10, coat)
BF = Part('Body_Flames', 'Body', TO.origin, 'Torso')


def lay(part, x, a, L, w, g, v0=0., v1=1., lift=.10, th=.06, down=0.):
    """feather that lies on the body and points to the tail; down turns it towards the belly"""
    p, n, t = SK.at(x, a)
    s = t.cross(n) * (1 if a > 0 else -1)
    d = (-t + n * lift + s * down).normalized()
    quill(part, p - n * .02 - d * .1, p + n * .02 + d * L * K, w * K, th, n, g, v0, v1)


for s in (-1, 1):                                           # points that cut the edge of the cream, from the neck to the thighs
    for part, x, a, L, w, d in ((NU, .955, 104, 24, 6.5, .20), (NU, .87, 108, 27, 7, .28), (NK, .78, 104, 32, 8.5, .30), (BF, .62, 100, 36, 11, .24), (BF, .47, 100, 36, 12, .18), (BF, .33, 104, 32, 11, .12)):
        lay(part, x, s * a, L, w, RED, down=d)
    for part, x, a, L, w in ((NU, .95, 60, 24, 7), (NK, .82, 66, 28, 8), (NK, .74, 30, 28, 8)):
        lay(part, x, s * a, L, w, CRIM if a > 50 else RED)
    lay(BF, .22, s * 58, 34, 11, CRIM, lift=.16)
    lay(BF, .13, s * 28, 40, 11, 'fire', .1, .8, lift=.20)
for part, x, L, w in ((NU, .97, 24, 7), (NK, .80, 28, 8.5), (BF, .58, 34, 11), (BF, .40, 36, 12), (BF, .22, 44, 12)):
    lay(part, x, 0, L, w, RED if x > .3 else CRIM, lift=.16)

# ================================================================ head
HD = Part('Head', 'Head', P(0, 430, 612), 'Neck_Upper')
hull(HD, mirror(P(0, 398, 607), P(0, 402, 595), P(0, 413, 587), P(0, 427, 590), P(0, 437, 603), P(6, 399, 606), P(9, 405, 595), P(12, 418, 590), P(12, 430, 599), P(14, 408, 602), P(16, 421, 606), P(11, 434, 612),
                P(10, 401, 616), P(14, 412, 617), P(12, 426, 622), P(0, 402, 623), P(0, 424, 627), P(6, 412, 626)), RED, 3)
for s, _ in SIDES:
    hull(HD, [P(s * a, b, c) for a, b, c in ((3, 399, 602), (7, 397, 607), (12, 402, 602), (17, 414, 594), (16, 424, 589), (9, 420, 588), (5, 406, 594), (13, 408, 604), (17, 420, 598))], tone('red', 1, 3, 2.3, .7, .3), 2)       # angry brow
    for a, b, w, g in (((13, 420, 612), (21, 442, 618), 6.5, RED), ((12, 416, 620), (17, 434, 632), 6, CRIM)):
        quill(HD, P(s * a[0], *a[1:]), P(s * b[0], *b[1:]), w * K, .07, V((s, -.2, .1)), g)
C1, C2 = Part('Flame_Crest', 'Head', P(0, 416, 592), 'Head'), Part('Flame_Crest_Back', 'Head', P(0, 430, 604), 'Head')
for part, pts, w, th, v0, v1 in (
        (C1, ((0, 405, 596), (0, 409, 584), (0, 414, 577), (0, 414, 565)), 4.2, 4.5, .15, .60),
        (C1, ((0, 416, 592), (0, 430, 580), (0, 443, 576), (0, 455, 557)), 6.5, 6.5, .25, 1.05),
        (C1, ((5, 410, 593), (8, 419, 581), (8, 428, 575), (11, 435, 556)), 5.2, 5.2, .10, .75),
        (C1, ((-5, 411, 593), (-9, 422, 580), (-9, 430, 575), (-13, 440, 560)), 5.2, 5.2, .10, .70),
        (C1, ((10, 420, 594), (16, 436, 584), (18, 447, 581), (24, 461, 566)), 6, 5.5, .20, 1.05),
        (C1, ((-10, 420, 594), (-16, 436, 584), (-18, 447, 581), (-24, 461, 566)), 6, 5.5, .20, 1.05),
        (C2, ((12, 428, 602), (19, 445, 596), (23, 457, 598), (31, 472, 588)), 6, 5, .15, 1.05),
        (C2, ((-12, 428, 602), (-19, 445, 596), (-23, 457, 598), (-31, 472, 588)), 6, 5, .15, 1.05),
        (C2, ((12, 429, 611), (18, 444, 611), (21, 454, 616), (28, 467, 612)), 5.5, 4.6, .10, .95),
        (C2, ((-12, 429, 611), (-18, 444, 611), (-21, 454, 616), (-28, 467, 612)), 5.5, 4.6, .10, .95),
        (C2, ((0, 430, 598), (0, 446, 590), (0, 458, 592), (0, 473, 580)), 6, 5.5, .15, .95),
        (C2, ((10, 428, 618), (14, 438, 625), (16, 445, 634), (22, 456, 636)), 5, 4.2, .10, .85),
        (C2, ((-10, 428, 618), (-14, 438, 625), (-16, 445, 634), (-22, 456, 636)), 5, 4.2, .10, .85)):
    tongue(part, [P(*q) for q in pts], w * K, th * K, 'blaze', v0, v1)

BU = Part('Beak_Upper', 'Head', P(0, 407, 613), 'Head')
tube(BU, Curve([P(0, 408, 612), P(0, 398, 612), P(0, 391.5, 618), P(0, 389.5, 632)], (0, 0, 1)), px((0, 8, 9.5), (.30, 7.8, 7.6), (.58, 6, 5), (.82, 3.2, 2.6), (1, .3, .3)), tone('gold', 0, 3, 2.1, .9, .2), 7)
for s, _ in SIDES:
    c, n = ray(BU, P(s * 30, 398, 610), (-s, 0, 0))
    disc(BU, c + n * .01, n, 1.6 * K, .9 * K, ('dark', 1), .04, n=6)
BD = Part('Beak_Lower', 'Head', P(0, 411, 619), 'Head')
tube(BD, Curve([P(0, 412, 619), P(0, 403, 627), P(0, 398, 638)], (0, -.6, .7)), px((0, 3.6, 8), (.5, 3.2, 5.6), (.82, 2, 3), (1, .3, .4)), tone('gold', 0, 2, 1.2, 1, .2), 6)
seg(BD, P(0, 408, 620), P(0, 400.5, 631), px((0, 2, 4.5), (.6, 1.8, 3.2), (1, .5, .6)), ('dark', 3), up=(0, -.6, .7), n=6)
MO = Part('Mouth', 'Head', BU.origin, 'Head')
hull(MO, mirror(P(6.5, 412, 615), P(6, 412, 622), P(6, 403, 617), P(5.5, 405, 622), P(0, 398, 619), P(0, 412, 624), P(0, 404, 623)), ('dark', 1), 3)

EC, EY, LD = Part('Eye_Contours', 'Eyes', HD.origin, 'Head'), Part('Eyes', 'Eyes', HD.origin, 'Head'), Part('Eyelids', 'Eyes', P(10, 405, 608) * 1, 'Head')
LD.origin.x = 0
EYE = ((-9, -5.2), (-5.4, -1.2), (-1.4, 1.9), (3.2, 4.3), (7.8, 5.8), (8.6, 3.2), (7.4, -.4), (4.2, -3.4), (-.2, -5.1), (-4.8, -5.9))      # (outwards, up): low sharp corner by the beak
E = .68 * K                                                 # size of the eyes
for s, _ in SIDES:
    o = P(s * 12.5, 407.5, 608)
    d = V((s * .74, -.66, .05)).normalized()
    c, _n = ray(HD, o + d * 2, -d)
    c = c if c and (c - o).length < .3 else o
    out = lambda k, u=0, v=0: [((x * k + u) * E * s, (y * k + v) * E) for x, y in EYE][::s]
    up = V((0, 0, 1))
    a = up.cross(d).normalized() * s                        # towards the back of the head
    flatdisc(EC, c, d, out(1.46, .3, .1), .02, .12, ('dark', 1), dome=.015)
    quill(EC, c + a * 6 * E + up * 4 * E, c + a * 27 * E + up * 18 * E - d * .13, 4.6 * E, .045, d, tone('dark', 0, 2, 1), shape=SPIKE)      # dark stroke at the corner
    quill(EC, c - a * 11 * E + up * 4.5 * E + d * .015, c + a * 11 * E + up * 15.5 * E, 3.2 * E, .05, d, 'blaze', .84, .95, shape=SPIKE)       # golden marks
    quill(EC, c + a * 3 * E - up * 9.5 * E, c + a * 18 * E - up * 2 * E - d * .08, 3.2 * E, .05, d, 'blaze', .78, .92, shape=SPIKE)
    flatdisc(EY, c, d, out(1.), .045, .10, ('eye', 0), dome=.02)
    flatdisc(EY, c, d, out(.80, .3, .1), .058, .06, ('eye', 1), dome=.02)
    flatdisc(EY, c, d, out(.52, .7, .3), .074, .05, ('eye', 2), dome=.02)
    flatdisc(EY, c, d, out(.22, 1.6, 1.0), .094, .05, ('eye', 3), dome=.01)
    flatdisc(LD, c, d, out(1.16), .115, .02, tone('red', 1, 3, 2), dome=.02)

# ================================================================ wings
SWEEP, WS = .62, 1.22
PLANE = {s: V((SWEEP * s, -1, 0)).normalized() for s in (-1, 1)}
AXES = {}


def W(s, dx, gy, lift=0.):
    d, h = (dx - 20) * WS, (gy - 650) * WS
    return P(s * (17 + d), 462 + d * SWEEP, 652 + h) + PLANE[s] * lift


SH, EL, WR, HT = (20, 650), (47, 640), (66, 616), (78, 590)
LONG = (('Hand', (79, 592), (134, 549), 9.5), ('Hand', (80, 598), (166, 556), 14), ('Hand', (78, 606), (168, 606), 14), ('Hand_Low', (74, 613), (156, 653), 13.5), ('Hand_Low', (68, 620), (127, 688), 13),
        ('Forearm', (62, 628), (98, 709), 12.5), ('Forearm', (55, 635), (74, 711), 11.5), ('Arm', (47, 641), (53, 706), 11), ('Arm', (38, 645), (35, 701), 10), ('Arm', (29, 648), (21, 693), 9))
MID = (('Hand', (74, 594), (107, 561), 8.5, 'wine'), ('Hand', (76, 600), (127, 584), 9.5, 'wine'), ('Hand', (73, 608), (122, 618), 10, 'wine'), ('Hand_Low', (69, 615), (113, 643), 10, 'wine'), ('Hand_Low', (63, 622), (94, 664), 10, 'wine'),
       ('Forearm', (58, 629), (76, 679), 10, 'fire'), ('Forearm', (50, 636), (59, 682), 9.5, 'fire'), ('Arm', (42, 641), (44, 680), 9, 'blaze'), ('Arm', (32, 645), (30, 678), 8.5, 'blaze'))
TOP = (('Hand', (70, 598), (99, 584), 7, 'fire'), ('Hand', (69, 606), (100, 604), 7.5, 'fire'), ('Hand_Low', (66, 612), (97, 626), 8, 'fire'), ('Hand_Low', (62, 618), (86, 644), 8, 'fire'), ('Forearm', (57, 624), (74, 656), 8, 'fire'),
       ('Forearm', (50, 632), (60, 663), 8, 'fire'), ('Arm', (42, 638), (47, 664), 7.5, 'fire'), ('Arm', (32, 643), (34, 667), 7.5, 'fire'))
for s, side in SIDES:
    n = PLANE[s]
    o = {'Arm': SH, 'Forearm': EL, 'Hand': WR, 'Hand_Low': (64, 619)}
    par = {'Arm': 'Torso', 'Forearm': 'Wing_%s_Arm' % side, 'Hand': 'Wing_%s_Forearm' % side, 'Hand_Low': 'Wing_%s_Forearm' % side}
    J = {k: Part('Wing_%s_%s' % (side, k), 'Wings', W(s, *o[k]), par[k]) for k in ('Arm', 'Forearm', 'Hand', 'Hand_Low')}
    for i, (j, r, t, w) in enumerate(LONG):
        quill(J[j], W(s, *r, .018 * (i % 2)), W(s, *t, .03 * (i % 2)), w * WS * K, .075, n, 'blaze', .02, 1.0, (.05 if i < 3 else -.05) * -s)
    for layer, h, th, hi in ((MID, .085, .065, 1.), (TOP, .15, .07, .85)):
        for i, (j, r, t, w, g) in enumerate(layer):
            for f in (1, -1):
                quill(J[j], W(s, *r, f * h), W(s, *t, f * (h - .02 + .012 * (i % 2))), w * WS * K, th, n, g, .10, hi if g != 'blaze' else .78, 0, 0)
    for k, a, b, r0, r1 in (('Arm', (12, 652), EL, 9, 7), ('Forearm', EL, WR, 7.4, 6), ('Hand', WR, HT, 6.2, 4.5)):
        q = W(s, *a), W(s, *b)
        c = Curve([q[0], (q[0] + q[1]) / 2, q[1]], n, 6)
        rr = []
        for x, r in ((0, r0), (.5, (r0 + r1) / 2 * 1.04), (1, r1)):
            p, t, u, sd = c.at(x)
            rr.append([p + u * cos(2 * pi * (i + .5) / 7) * r * WS * K * .92 + sd * sin(2 * pi * (i + .5) / 7) * r * WS * K for i in range(7)])
        domed(J[k], rr, RED, (True, True), .8)
    for k, a, b, w, g, v0, v1 in (('Hand', (69, 610), (83, 562), 7.5, 'fire', .55, .95), ('Hand', (66, 612), (74, 582), 6, 'fire', .6, 1.), ('Forearm', (57, 626), (62, 597), 6, 'fire', .6, 1.), ('Forearm', (52, 630), (51, 607), 4.6, 'blaze', .35, .95),
                                  ('Arm', (43, 638), (47, 618), 4.6, 'fire', .6, 1.), ('Arm', (35, 642), (38, 625), 4, 'blaze', .35, .95)):
        quill(J[k], W(s, *a), W(s, *b), w * WS * K, .13, n, g, v0, v1, .10 * s, shape=SPIKE)
    for i, (x, a, L, w) in enumerate(((.60, 84, 34, 11), (.50, 70, 38, 13))):       # shoulder, over the root of the wing
        lay(BF, x, s * a, L, w, RED, lift=.28)

# ================================================================ legs


def E(c, r, k=.10):
    return ('e', tuple(P(*c)), tuple(x * K for x in r)), k


def C_(a, b, ra, rb, k=.10):
    return ('c', tuple(P(*a)), tuple(P(*b)), ra * K, rb * K), k


for s, side in SIDES:
    H, KN, AN, FT = P(s * 15, 503, 694), P(s * 17, 498, 723), P(s * 17, 520, 744), P(s * 17, 499, 772)
    TH = Part('%s_Thigh' % side, 'Legs', H, 'Torso')
    blob(TH, tuple(P(s * 17, 502, 707)), (11 * K, 17 * K, 23 * K), [E((s * 16, 503, 703), (11, 18, 20)), C_((s * 17, 501, 712), (s * 17, 500, 726), 11, 8.5)], 2,
         RED, None, None, .22)
    quill(TH, P(s * 15, 492, 700), P(s * 18, 489, 730), 7 * K, .07, V((s * .3, -1, .1)), 'blaze', .30, .62)
    quill(TH, P(s * 20, 508, 708), P(s * 20, 528, 733), 8 * K, .06, V((s, 0, .2)), CRIM)
    SHK = Part('%s_Shank' % side, 'Legs', KN, TH.name)
    blob(SHK, tuple(KN.lerp(AN, .45)), (8 * K, 13 * K, 13 * K), [C_((s * 17, 498, 722), (s * 17, 520, 745), 9.5, 6.2)], 2, CRIM, None, None, .2)
    quill(SHK, P(s * 17, 513, 734), P(s * 18, 532, 752), 6 * K, .07, V((s, 0, 0)), RED, shape=SPIKE)
    TA = Part('%s_Tarsus' % side, 'Legs', AN, SHK.name)
    seg(TA, AN + (AN - FT) * .04, FT, px((0, 5.6, 5.4), (.25, 5.4, 5), (.7, 5, 4.6), (1.05, 6, 5.8)), GOLD, n=6)
    F = Part('%s_Foot' % side, 'Legs', FT, TA.name)
    rock(F, FT + V((0, 0, .01)), (8 * K, 9 * K, 7.4 * K), GOLD, 13, 5)
    for ang, L, w in ((-30, 23, 4.6), (0, 26, 5), (30, 23, 4.6), (180, 21, 4.8)):
        e = V((sin(rad(ang)), -cos(rad(ang)), 0))
        g = lambda a, h: V((FT.x, FT.y, 0)) + e * a * K + V((0, 0, h * K))
        tube(F, Curve([g(3, 19), g(L * .55, 17), g(L, 10)], (0, 0, 1), 5), px((0, 5.4, w * 1.05), (.35, 5.2, w), (.55, 4.8, w * .95), (.82, 5.4, w * 1.10), (1, 4.2, w * .85)), GOLD, 6)
        tube(F, Curve([g(L - 1.5, 11), g(L + 6.5, 9.5), g(L + 8, .3)], (0, .01, 1), 6), px((0, 4, 3.6), (.35, 3.8, 3.2), (.72, 2.3, 2), (1, .25, .25)), CLAW, 5)

# ================================================================ three great tail plumes, with short ones between them
TAILS = (('Tail_Plume_01', ((-5, 530, 706), (-13, 566, 714), (-27, 602, 733), (-40, 634, 750), (-48, 664, 753), (-52, 690, 742), (-54, 716, 728)), 15, 8.5),
         ('Tail_Plume_02', ((0, 532, 703), (0, 578, 705), (0, 628, 718), (0, 680, 736), (0, 728, 738), (0, 768, 712), (0, 806, 694)), 18, 9.5),
         ('Tail_Plume_03', ((5, 530, 701), (14, 580, 694), (28, 625, 683), (42, 664, 688), (52, 700, 698), (58, 732, 680), (60, 758, 653)), 15, 8.5))
for i, (name, pts, H0, W0) in enumerate(TAILS):
    c = Curve([P(*q) for q in pts], (0, 0, 1), 10)
    wd = lambda x: float(np.interp(x, (0, .15, .35, .55, .70, .82, .92, 1), (.38, .46, .66, .95, 1, .72, .34, .01)))
    smp = [c.at(k / 80)[0] for k in range(81)]

    def paint(j, p, nn):
        x = min(range(81), key=lambda k: (smp[k] - p).length_squared) / 80
        return flat('plume', x * 1.02 + .07 * nn.z, .055)
    par = 'Torso'
    for j, (x0, x1) in enumerate(((0, .33), (.33, .64), (.64, 1))):
        p = Part('%s_%s' % (name, ('Base', 'Middle', 'Tip')[j]), 'Tail', c.at(x0)[0], par)
        xs = [x0 - .025] * (j > 0) + [x0 + (x1 - x0) * k / (3 if j < 2 else 5) for k in range(4 if j < 2 else 6)]
        rr = []
        for k, x in enumerate(xs):
            o, t, u, sd = c.at(max(0, x))
            q = wd(max(0, x)) * (.90 if j and k == 0 else 1)
            rr.append([o + u * cos(2 * pi * (m + .5 * (k % 2)) / 7) * H0 * q * K + sd * sin(2 * pi * (m + .5 * (k % 2)) / 7) * W0 * q * K for m in range(7)])
        loft(p, rr, paint)
        for x, e, L, w in (((.10, 1, 44, 8), (.24, -1, 46, 8.5)), ((.40, 1, 46, 9), (.50, -1, 44, 9), (.58, 1, 42, 9)), ((.68, -1, 40, 8.5), (.72, 1, 42, 9), (.80, 1, 30, 6)))[j]:
            o, t, u, sd = c.at(x)                           # flame points that leave the edges
            h = wd(x) * H0 * K
            quill(p, o + u * e * h * .30, o + u * e * (h + 9 * K) + t * L * K, w * K, .10, sd, 'plume', x - .02, min(1, x + .30), 0, 0, SPIKE)
        par = p.name
    if i != 1:                                              # short plume under each side one
        s = -1 if i == 0 else 1
        b = PARTS[name + '_Base']
        q = ((s * 4, 528, 704), (s * 16, 556, 716), (s * 30, 582, 736), (s * 38, 604, 750), (s * 46, 624, 746)) if i == 0 else ((s * 4, 528, 700), (s * 14, 560, 690), (s * 26, 590, 676), (s * 36, 612, 672), (s * 46, 632, 678))
        tongue(b, [P(*v) for v in q], 5.5 * K, 10 * K, 'plume', .22, 1.05, 6, (0, 0, 1), ((0, .5), (.2, .75), (.45, 1), (.65, .85), (.82, .45), (1, .02)))

# ================================================================ fire effects
HIDE = ['Eyelids']


def tuft(p, r, k, h, seed):
    """ball of fire with pointed tongues that trail behind (+Z)"""
    o, z = p.origin, random.Random(seed)
    ball(p, o, (r, r, r * .86), ('burn', Same(.08)), 6, 4)
    for j in range(k):
        a = 2 * pi * (j + z.uniform(-.25, .25)) / k
        e = V((cos(a), sin(a), 0))
        spike(p, o + e * r * .4 - V((0, 0, r * .15)), o + e * r * z.uniform(1.3, 2.1) + V((0, 0, h * z.uniform(.55, 1))), r * .63, r * .5, e, 'burn', .1)
    spike(p, o, o + V((z.uniform(-.1, .1), z.uniform(-.1, .1), h * 1.15)), r * .73, r * .73, (1, 0, 0), 'burn')


for j in range(8):                                          # the fire it breathes all the time: licks and red smoke
    p = Part('Breath_%02d' % (j + 1), 'Fire_Breath', V((0, 0, .3)), ROOT)
    flame(p, p.origin - V((0, 0, .06)), (0, 0, 1), .42, .085, 'smoke' if j % 2 else 'blaze', .7 if j % 2 else 1., .1 if j % 2 else .35, (1, 0, 0), .20)
    HIDE.append(p.name)
for j in range(16):
    p = Part('Burst_%02d' % (j + 1), 'Attack_Burst', V((0, 0, .3)), ROOT)
    z = random.Random(j + 40)                               # tongues of fire, base in the middle, tips outwards
    for k in range(3):
        a = 2.1 * k + z.random()
        q = V((cos(a), sin(a), 0))
        L = z.uniform(.75, 1.25) * (1 if k else 1.25)
        tongue(p, [p.origin + q * .06 - V((0, 0, .15)), p.origin + q * .20 + V((0, 0, L * .35)), p.origin + q * .16 + V((0, 0, L * .7)), p.origin + q * .36 + V((0, 0, L))], .24, .17, 'burn', 0, 1.0, 5, (q.y, -q.x, 0))
    HIDE.append(p.name)
p = Part('Burst_Core', 'Attack_Burst', V((0, 0, .5)), ROOT)
for i in range(18):                                         # star of flames that opens forward
    z = 1 - 1.45 * (i + .5) / 18
    a = i * 2.39996
    q = math.sqrt(max(0, 1 - z * z))
    d = V((cos(a) * q, -z, sin(a) * q))
    spike(p, p.origin + d * .2, p.origin + d * R.uniform(.85, 1.4), R.uniform(.16, .24), .14, d.orthogonal(), 'burn', 0)
ball(p, p.origin, (.46, .46, .46), ('burn', Same(.05)), 8, 5)
HIDE.append(p.name)
for j in range(14):
    p = Part('Ember_%02d' % (j + 1), 'Embers', V((0, 0, .2)), ROOT)
    r = .07 + .025 * (j % 3)
    spike(p, p.origin - V((0, 0, r)), p.origin + V((r * .5, 0, r * 2.6)), r, r * .4, (0, 1, 0), 'blaze', .02)
    HIDE.append(p.name)
for j in range(12):
    p = Part('Trail_%02d' % (j + 1), 'Fire_Trail', V((0, 0, .3)), ROOT)
    tongue(p, [p.origin + V(q) for q in ((0, 0, -.2), (.09, 0, .15), (-.05, 0, .5), (.12, 0, .95))], .20, .12, 'blaze', 1.0, .30, 5, (0, 1, 0))
    HIDE.append(p.name)
result = build(HIDE)
bpy.data.objects[ROOT]['mouth'] = tuple(P(0, 396, 626))
