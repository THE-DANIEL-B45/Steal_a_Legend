"""Builds the Fire Dragon (second version, from the new reference sheet). 1 unit = 1 stud, faces -Y, +X is the creature's left.
P(dx, sx, gy): pixels of the SIDE view of the reference: dx from the middle, sx front to back, gy down (ground at 452).
Each wing is a cloth with three folds: Arm > Forearm > Finger_2 > Finger_1. Each one turns on a line that both sides share
(kept in obj['axis']), so the membrane bends and folds without ever opening a gap."""
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = globals().get('OUT_DIR', BL + r"\_Region3\Fire Dragon"), 'Fire_Dragon', 'FD_', 'Fire_Dragon_Root'
PAL = {
    'red':   ('8e1113', 'b81917', 'd8281b', 'f04428'),
    'crim':  ('5c0b11', '7e1115', '9c1818', 'b8221d'),
    'belly': ('b86c0c', 'de9212', 'f6b020', 'ffca40'),
    'gold':  ('e08a10', 'fbab1a', 'ffc82e', 'ffe25e'),
    'coal':  ('17161a', '252328', '353238', '4c474e'),
    'bone':  ('231012', '35181a', '472222', '5c2f2c'),
    'mouth': ('3c0410', '640a16', '90141c', 'bc2a2a'),
    'tooth': ('e0b050', 'f4d080', 'ffe8b0', 'fff6dc'),
    'eye':   ('ff9a14', 'ffc82c', 'ffe978', 'fffbe0'),
}
MATERIAL = {'red': 'FD_Red_Scales', 'crim': 'FD_Crimson_Scales', 'belly': 'FD_Golden_Belly', 'gold': 'FD_Golden_Details', 'coal': 'FD_Charcoal', 'bone': 'FD_Wing_Bones',
            'mouth': 'FD_Mouth', 'tooth': 'FD_Teeth', 'eye': 'FD_Glowing_Eyes'}
GLOW = {'eye': .95, 'gold': .18}
GRAD = {'wing':  ('FD_Wing_Membrane', [(0, '7c0e13'), (.30, 'b81a17'), (.52, 'e23a18'), (.68, 'fb6d17'), (.82, 'ff9c1a'), (1, 'ffc830')], (.60, 1.9)),
        'flare': ('FD_Flame_Scales', [(0, 'b81917'), (.35, 'd8281b'), (.62, 'f4501f'), (.82, 'ff8420'), (1, 'ffc83a')], (.6, 1.9)),
        'blaze': ('FD_Tail_Flame', [(0, 'e03a10'), (.22, 'fb6c14'), (.5, 'ffa31a'), (.78, 'ffcf30'), (1, 'ffee6c')], (-.4, 1.3)),
        'burn':  ('FD_Breath_Fire', [(0, 'fff6b8'), (.30, 'ffdc48'), (.62, 'ff9a1c'), (.85, 'f8581a'), (1, 'd8300f')], (-1.2, .2))}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
exec(open(BL + r"\_Kit\shapes_kit.py", encoding="utf-8").read())
exec(open(BL + r"\_Kit\organic_kit.py", encoding="utf-8").read())
K = .023
DOME = (36, 68)


def P(dx, sx, gy):
    return V((dx * K, (sx - 1000) * K, (452 - gy) * K))


def px(*rows):
    return [(x, h * K, w * K) for x, h, w in rows]


SIDES = ((-1, 'Right'), (1, 'Left'))
RED, CRIM = tone('red', 0, 3, 1.6, 1.15, .22), tone('crim', 0, 3, 1.7, 1.15, .22)
THORN = ((0, .62), (.18, 1), (.42, .84), (.68, .50), (.88, .19))
SHARP = ((0, .5), (.22, .92), (.45, 1), (.68, .66), (.88, .23))
BEL, GOLD, COAL, BONE = tone('belly', 0, 3, 1.9, .8, .22), tone('gold', 0, 3, 1.8, .8, .35), tone('coal', 0, 3, 1.35, 1.2, .3), tone('bone', 0, 3, 1.5, 1.1, .3)
TOOTH = tone('tooth', 1, 3, 2.1, .6)


def body(i, c, n):
    """dark back and flanks, brighter where the light falls"""
    return CRIM(i, c, n)


def E(c, r, k=.12):
    return ('e', tuple(P(*c)), tuple(x * K for x in r)), k


def C_(a, b, ra, rb, k=.12):
    return ('c', tuple(P(*a)), tuple(P(*b)), ra * K, rb * K), k


def muscle(part, c, reach, form, n=2, col=RED, wob=.22, floor=None):
    blob(part, tuple(P(*c)), tuple(x * K for x in reach), form, n, col, floor, None, wob)


def spine(pts, n=14):
    """curve through (sx, gy, half height, half width) and its rows, each one at its own point"""
    c = Curve([P(0, a, b) for a, b, _, _ in pts], (0, 0, 1), n)
    return c, [(c.l[i * n] / c.len, h * K, w * K) for i, (_, _, h, w) in enumerate(pts)]


def flesh(part, sk, x0, x1, steps, n, col, ends=(True, True), wob=.03):
    """body of uneven facets, the same on both sides; round ends, so the joints stay full"""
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


def fin(part, sk, x, L, h, w=4.2, back=1.):
    """black shark fin of the spine, leaning back"""
    p, n, t = sk.at(x, 0)
    t = t * back
    s = t.cross(n)
    q = lambda a, b, d: p + t * a * K + n * b * K + s * d * K
    hull(part, [q(-L * .5, -4, 0), q(L * .5, -4, 0), q(-L * .12, -4, w), q(-L * .12, -4, -w), q(L * .30, -4, w * .7), q(L * .30, -4, -w * .7),
                q(-L * .16, h * .50, w * .45), q(-L * .16, h * .50, -w * .45), q(-L * .30, h * .42, 0), q(L * .62, h, 0), q(L * .42, h * .36, 0)], COAL, 2)


# ================================================================ torso and neck: one S from the hips to the head
SC, SR = spine([(1066, 366, 22, 21), (1028, 353, 30, 27), (990, 338, 36, 31), (962, 319, 36, 32), (946, 296, 30, 27), (939, 272, 23, 21), (933, 252, 19, 18), (926, 238, 17, 17)])
SK = Skin(SC, SR)
EMPTIES.append(('Anim_Corpo', P(0, 1005, 345), ROOT))
TO = Part('Torso', 'Body', P(0, 1005, 345), 'Anim_Corpo')
X1, X2 = SR[4][0] - .005, SR[5][0] + .015
N1 = Part('Neck_Base', 'Body', SC.at(X1)[0], 'Torso')
N2 = Part('Neck_Upper', 'Body', SC.at(X2)[0], 'Neck_Base')
flesh(TO, SK, 0, X1 + .02, 5, 10, body)
flesh(N1, SK, X1 - .02, X2 + .01, 2, 10, body)
flesh(N2, SK, X2 - .02, 1, 2, 10, body)
BE = Part('Belly_Plates', 'Body', TO.origin, 'Torso')
m = 10
for i in range(m):                                          # shields: pointed towards the tail, each one over the next
    x = .985 - i * .107
    q = N2 if x > X2 + .02 else N1 if x > X1 + .02 else BE
    a = 48 + 10 * sin(pi * min(1, i / 7)) - (6 if i > 7 else 0)
    x1 = max(-.03, x - .125)

    def plate(j, c, n):                                     # dark step under the plate before it, bright halves with a ridge
        return 'belly', (0 if j >= 16 or j % 2 else 1 if j < 8 else 3 if j % 8 < 4 else 2)
    shell(q, SK, x, x1, 180 - a, 180 + a, .0, .15, plate, 4, .08, -.05)
for s, _ in SIDES:                                          # flat scales that dress the sides
    for part, x, a, L, w in ((TO, .38, 74, 38, 16),):
        p, n, t = SK.at(x, s * a)
        feather(part, p + t * L * .4 * K - n * .05, p - t * L * .6 * K + n * .03, w * K, .07, n, RED, shape=SHARP)
SP = Part('Back_Spikes', 'Scale_Details', TO.origin, 'Torso')
for x, L, h in ((.40, 27, 17), (.17, 26, 17)):
    fin(SP, SK, x, L, h, back=-1)
fin(N1, SK, .735, 20, 14, back=-1)
fin(N2, SK, .865, 21, 15, back=-1)

# ================================================================ tail
LC, LR = spine([(1052, 358, 22, 20), (1080, 370, 20, 18), (1108, 383, 17, 15.5), (1140, 398, 13.5, 12.5), (1172, 405, 11, 10), (1202, 402, 9, 8), (1226, 392, 6, 5.5)])
LS = Skin(LC, LR)
cuts = (0, .20, .40, .59, .77, 1)
TAIL, par = [], 'Torso'
for j in range(5):
    q = Part('Tail_%d' % (j + 1), 'Tail', LC.at(max(.03, cuts[j]))[0], par)
    flesh(q, LS, max(0, cuts[j] - .02), cuts[j + 1] + (.01 if j < 4 else 0), 2, 9, body)
    for i in range(2):
        x = cuts[j] + (cuts[j + 1] - cuts[j]) * i / 2
        if x > .05 and x < .9:
            shell(q, LS, x - .01, min(1, x + .125), 180 - 52, 180 + 52, .012, .05, BEL, 4, .05, .02)
    TAIL.append(q)
    par = q.name
for j, x, L, h in ((0, .13, 24, 16), (1, .30, 23, 15), (2, .47, 22, 14), (3, .64, 19, 12)):
    fin(TAIL[j], LS, x, L, h)
for a, b, w in (((3, 1212, 398), (8, 1246, 378), 7), ((-3, 1212, 400), (-9, 1240, 392), 6.5)):
    feather(TAIL[4], P(*a), P(*b), w * K, .09, V((1, 0, .2)), 'flare', .1, .75)
TF = Part('Tail_Flame', 'Tail_Flame', P(0, 1210, 398), 'Tail_5')
for a, b, w, v0, c in (((0, 1206, 396), (0, 1268, 350), 12, .15, .10), ((0, 1202, 394), (-3, 1226, 350), 10, .2, -.08), ((3, 1206, 398), (20, 1262, 366), 10, .05, .08), ((-3, 1206, 398), (-20, 1258, 370), 10, .05, -.08),
                       ((2, 1210, 402), (12, 1268, 394), 9, .2, .10), ((-2, 1210, 402), (-12, 1262, 402), 9, .1, -.08), ((0, 1202, 404), (3, 1228, 425), 8, -.1, .1), ((4, 1200, 396), (24, 1228, 384), 7, 0, .1), ((-4, 1200, 396), (-24, 1226, 388), 7, 0, -.1)):
    feather(TF, P(*a), P(*b), w * K, .13, V((1, 0, .15 if a[0] >= 0 else -.15)), 'blaze', v0 - .1, .98, 0, c, .22, SHARP)

# ================================================================ head
HD = Part('Head', 'Head', P(0, 930, 244), 'Neck_Upper')
hull(HD, mirror(P(0, 893, 227), P(0, 915, 219), P(0, 940, 230), P(14, 900, 222), P(20, 922, 222), P(15, 940, 236), P(26, 905, 232), P(27, 922, 238), P(20, 938, 250), P(23, 912, 257), P(10, 936, 264),
                P(10, 880, 248), P(10, 883, 238), P(26, 897, 234), P(24, 895, 251), P(0, 882, 238), P(0, 880, 250), P(12, 900, 262), P(0, 905, 264)), RED, 3)      # skull; the last corners are the face of the eyes
hull(HD, mirror(P(9, 892, 236), P(0, 888, 234), P(7, 868, 251), P(0, 867, 250), P(15, 884, 249), P(20, 900, 247), P(13, 868, 262), P(18, 892, 262), P(21, 908, 255), P(12, 864, 268), P(0, 868, 272), P(0, 900, 264)), RED, 3)      # muzzle
hull(HD, mirror(P(8, 871, 250), P(0, 869, 248.5), P(8.5, 863, 253), P(0, 861, 252), P(13, 866, 260), P(8.5, 858.5, 259), P(0, 855.5, 261), P(9.5, 865, 273), P(6.5, 859, 269), P(3, 861, 278), P(0, 861, 279), P(13, 876, 266)), RED, 3)       # nose
MO = Part('Mouth_Upper', 'Head', HD.origin, 'Head')
hull(MO, mirror(P(17, 905, 257), P(15, 890, 263), P(10, 868, 273), P(0, 866, 274), P(12, 886, 266), P(17, 916, 262), P(10, 912, 268), P(0, 912, 270)), ('mouth', 1), 3)
for s, _ in SIDES:
    hull(HD, [P(s * a, b, c) for a, b, c in ((5, 880, 241), (9, 875, 244), (10, 877, 240), (24, 886, 233), (30, 903, 228), (30, 921, 226), (22, 916, 219), (13, 896, 224), (7, 887, 234), (25, 900, 236), (26, 890, 236))], tone('red', 1, 3, 2.3, .7, .3), 2)      # heavy brow
    hull(HD, [P(s * a, b, c) for a, b, c in ((14, 878, 254), (24, 893, 251), (27, 912, 247), (26, 921, 253), (22, 908, 259), (16, 886, 260), (20, 896, 257))], tone('red', 1, 3, 1.9, .8, .3), 2)      # cheek bone under the eye
    c, n = ray(HD, P(s * 14, 840, 259), (-s * .25, 1, 0))
    disc(HD, c + n * .012, n, 3.4 * K, 2.0 * K, ('mouth', 0), .05, V((s * .5, 0, 1)), 6)
    for a, b, w, th, v1 in (((21, 907, 237), (50, 952, 224), 10.5, .17, 1.), ((20, 906, 252), (42, 948, 259), 9, .15, 1.), ((20, 928, 244), (36, 962, 243), 8, .12, .6)):
        feather(HD, P(s * a[0], *a[1:]), P(s * b[0], *b[1:]), w * K, th, V((s * .5, -.35, 1)), 'flare', .05, v1, .05, shape=THORN)
    # horns: a great one that goes out, back and in again at the tip; a lower one with a golden point
    c = Curve([P(s * 12, 896, 231), P(s * 21, 917, 214), P(s * 30, 933, 198), P(s * 28, 947, 172)], (0, -1, .6), 8)
    tube(HD, c, px((0, 8, 7), (.22, 10, 8), (.52, 8.5, 7), (.78, 4.6, 4), (1, .3, .3)), COAL, 5)
    c = Curve([P(s * 22, 919, 230), P(s * 32, 936, 221), P(s * 40, 951, 212), P(s * 44, 965, 195)], (0, -1, .6), 8)
    tube(HD, c, px((0, 6, 5.5), (.25, 7.5, 6.5), (.55, 6, 5), (.80, 3.3, 3)), COAL, 5)
    tube(HD, c, px((.79, 3.4, 3.1), (1, .3, .3)), GOLD, 5)
feather(HD, P(0, 893, 230), P(0, 930, 188), 9 * K, .17, V((1, 0, 0)), 'flare', .10, 1.05, 0, -.06, shape=SHARP)
feather(HD, P(0, 914, 224), P(0, 946, 204), 9 * K, .13, V((1, 0, 0)), CRIM, side=-.05, shape=SHARP)
feather(HD, P(0, 926, 230), P(0, 966, 214), 9 * K, .13, V((1, 0, 0)), COAL, side=-.05, shape=SHARP)

JW = Part('Jaw', 'Head', P(0, 917, 254), 'Head')
inner = V((0, -.45, .89))


def jawcol(i, c, n):
    return ('mouth', 1) if n.dot(inner) > .86 else BEL(i, c, n)


hull(JW, mirror(P(21, 922, 248), P(22, 918, 256), P(17, 909, 270), P(11, 899, 288), P(8, 893, 296), P(0, 894, 297), P(9, 880, 293), P(0, 878, 293), P(9, 882, 286), P(0, 880, 286), P(18, 904, 260), P(0, 902, 262), P(0, 912, 274)), jawcol, 3)
for s, _ in SIDES:
    hull(JW, [P(s * a, b, c) for a, b, c in ((22.5, 922, 246), (23.5, 916, 258), (18, 902, 259), (19, 907, 268), (12, 889, 281), (13, 893, 284), (16, 899, 262), (18, 914, 250))], RED, 3)         # lip
seg(JW, P(0, 909, 264), P(0, 886, 284), px((0, 3.5, 9), (.55, 3.6, 8), (1, .8, 3)), ('mouth', 3), V((0, -.05, .07)), (0, -.7, .7), 7)
hull(JW, mirror(P(10, 883, 281), P(12.5, 889, 279), P(9, 879, 291), P(0, 877.5, 292), P(8, 878, 284), P(0, 877, 285), P(9, 887, 282), P(0, 882, 286), P(0, 884, 293), P(11, 889, 289)), BEL, 3)      # chin
TE, TJ = Part('Teeth_Upper', 'Head', HD.origin, 'Head'), Part('Teeth_Lower', 'Head', JW.origin, 'Jaw')
for s, _ in SIDES:
    for a, h, w in (((7, 865, 275), 7, 2.1), ((11, 871, 271), 5, 1.8), ((14, 880, 267.5), 8, 2.5), ((16.5, 891, 263.5), 5.5, 2.1)):
        q = P(s * a[0], a[1], a[2] - 2)
        claw(TE, q, q + V((0, .03, -h * K)), w * K, TOOTH, 0, (0, 1, 0))
    for a, h, w in (((6, 880, 282), 7, 2.0), ((10.5, 886, 279), 7.5, 2.4), ((14, 894, 272), 5.5, 2.1)):
        q = P(s * a[0], a[1] + 1, a[2] + 1.5)
        claw(TJ, q, q + V((0, -.45 * h * K, h * .9 * K)), w * K, TOOTH, 0, (0, 1, 0))

EY, LD = Part('Eyes', 'Eyes', HD.origin, 'Head'), Part('Eyelids', 'Eyes', HD.origin, 'Head')
EYE = ((-10, -5), (-3, .6), (3, 4), (9, 6.4), (10.6, 2.6), (7.4, -2.6), (1.5, -5), (-5, -5.8))      # (outwards, up): low sharp corner by the nose
for s, _ in SIDES:
    d = V((s * .64, -.76, .06)).normalized()
    c, _n = ray(HD, P(s * 18, 889, 244) + d * 2, -d)
    c = P(s * 18, 889, 244) + d * max(-.02, (c - P(s * 18, 889, 244)).dot(d) if (c - P(s * 18, 889, 244)).length < .2 else 0)
    out = lambda k, u=0, v=0: [((x * k + u) * K * s, (y * k + v) * K) for x, y in EYE][::s]
    flatdisc(EY, c, d, out(1.20), .012, .14, ('coal', 0), dome=.03)
    flatdisc(EY, c, d, out(1.), .03, .10, ('eye', 1), dome=.045)
    flatdisc(EY, c, d, out(.62, 1.2, .1), .055, .06, ('eye', 2), dome=.04)
    flatdisc(EY, c, d, out(.34, 1.6, .2), .080, .05, ('eye', 3), dome=.03)
    flatdisc(LD, c, d, out(1.12), .125, .02, tone('red', 1, 3, 2), dome=.03)

# ================================================================ legs


def foot(F, ankle, dx, L, w, r):
    """broad paw: palm, four round toes, black talons that touch the ground and golden plates between them"""
    o = P(dx, ankle[1], 452)
    f, sd, up = V((0, -1, 0)), V((1, 0, 0)), V((0, 0, 1))
    q = lambda a, b, c: o + f * a * K + sd * b * K + up * c * K
    A = P(*ankle)
    hull(F, [A + V((cos(a), sin(a), .25 * sin(a))) * r * K for a in [pi * i / 4 for i in range(8)]] + [q(-r * .75, w * b, 0) for b in (-.45, .45)] + [q(-r * 1.15, w * b, 9) for b in (-.45, .45)] + [q(0, w * b * .8, c) for b in (-1, 1) for c in (0, 14)] +
         [q(L * .42, w * b, c) for b in (-.92, .92) for c in (0, 11)] + [q(L * .36, w * b, 18) for b in (-.45, .45)] + [q(L * .55, 0, 14)], RED, 4)
    for b in (-1, 0, 1):
        a = rad(27 * b)
        e = f * cos(a) + sd * sin(a)
        k0, k1 = q(L * .30, w * b * .62, 9), q(L * .30, w * b * .62, 9) + e * L * (.40 - .08 * abs(b)) * K
        tube(F, Curve([k0, (k0 + k1) / 2 + up * 1.8 * K, k1], (0, 0, 1), 4), px((0, 6, 6), (.5, 9, w * .34), (1, 7, w * .30)), RED, 7)
        g = k1 - e * 1.5 * K
        tube(F, Curve([g + up * 1.2 * K, g + e * 9 * K + up * 1.5 * K, V((g.x, g.y, 0)) + e * 18 * K + up * .4 * K], (0, 0, 1), 5), px((0, 8.2, w * .29), (.3, 8.8, w * .29), (.7, 5, w * .17), (1, .4, .4)), COAL, 6)
    for b in (-.52, .52):
        a = rad(24 * b)
        e = f * cos(a) + sd * sin(a)
        g = q(L * .56, w * b * .78, 3)
        feather(F, g - up * 2 * K, g + e * 1 * K + up * 16 * K, 3.2 * K, .10, e, GOLD, shape=((0, .7), (.3, 1), (.6, .9), (.85, .45)))


def star(part, target, s, c, tips, dip, col, lift=.012):
    """flame mark painted on a muscle: four points round c, in side view pixels"""
    o = []
    for i, t in enumerate(tips):
        a, b = V((*c, 0)), V((*t, 0))
        z = V((*tips[(i + 1) % 4], 0))
        o += [b, a.lerp((b + z) / 2, dip)]
    o = [((p.x - 1000) * K, (452 - p.y) * K) for p in o]
    m = ((c[0] - 1000) * K, (452 - c[1]) * K)
    tri = [[(*m, 0.), (*o[i], 1.), (*o[(i + 1) % 8], 1.)] for i in range(8)]
    decal(part, target, tri, (s, 0, 0), (0, 1, 0), col, lift, .05)


for s, side in SIDES:
    U = Part('Front_%s_Upper' % side, 'Legs', P(s * 40, 976, 314), 'Torso')
    muscle(U, (s * 45, 978, 322), (18, 26, 30), [E((s * 45, 977, 318), (18, 26, 28)), C_((s * 46, 982, 330), (s * 47, 994, 362), 18, 14.5)])
    star(U, U, s, (983, 314), ((977, 302), (1000, 315), (992, 329), (968, 314)), .50, ('gold', 2))
    star(U, U, s, (962, 305), ((957, 296), (968, 303), (968, 321), (957, 312)), .9, ('gold', 0))
    W = Part('Front_%s_Lower' % side, 'Legs', P(s * 47, 994, 362), U.name)
    muscle(W, (s * 46, 981, 386), (15, 17, 27), [C_((s * 47, 993, 364), (s * 45, 961, 416), 15, 11.5), E((s * 47, 985, 380), (15.5, 16, 19))])
    feather(W, P(s * 56, 986, 392), P(s * 60, 1019, 354), 9 * K, .11, V((s, -.2, .2)), 'flare', .25, 1.05, shape=((0, .5), (.25, 1), (.55, .85), (.8, .45)))
    feather(W, P(s * 48, 996, 380), P(s * 50, 1022, 372), 8 * K, .13, V((s, 0, 0)), COAL)
    foot(Part('Front_%s_Foot' % side, 'Legs', P(s * 45, 961, 418), W.name), (s * 45, 961, 418), s * 45, 36, 22, 12.5)

    U = Part('Rear_%s_Upper' % side, 'Legs', P(s * 36, 1054, 352), 'Torso')
    muscle(U, (s * 46, 1053, 370), (18, 24, 32), [E((s * 44, 1052, 367), (19, 25, 31)), C_((s * 48, 1056, 378), (s * 50, 1063, 398), 17, 14)])
    star(U, U, s, (1056, 358), ((1047, 346), (1064, 353), (1062, 376), (1047, 360)), .48, ('gold', 2))
    W = Part('Rear_%s_Lower' % side, 'Legs', P(s * 50, 1063, 398), U.name)
    muscle(W, (s * 52, 1077, 411), (13, 17, 20), [C_((s * 50, 1064, 399), (s * 54, 1091, 429), 14.5, 10.5), E((s * 51, 1069, 404), (14, 15, 14))])
    feather(W, P(s * 60, 1070, 404), P(s * 60, 1096, 388), 7 * K, .10, V((s, 0, .3)), 'flare', .2, 1.)
    feather(W, P(s * 54, 1092, 424), P(s * 54, 1112, 410), 6 * K, .10, V((s, 0, 0)), COAL)
    foot(Part('Rear_%s_Foot' % side, 'Legs', P(s * 54, 1092, 430), W.name), (s * 54, 1092, 430), s * 54, 31, 19, 11)

# ================================================================ wings
AXES = {}
for s, side in SIDES:
    Q = lambda q: P(s * q[0], q[1], q[2])
    SH, EL, WR, BD = (24, 976, 292), (62, 1026, 253), (78, 1004, 181), (17, 1006, 308)
    F1, F2, F3 = (WR, (85, 1047, 158), (112, 1168, 187), (121, 1222, 256)), (WR, (97, 1062, 200), (110, 1116, 228), (117, 1183, 302)), (WR, (92, 1044, 243), (98, 1082, 324))
    n = (Q(F1[2]) - Q(EL)).cross(Q(F3[2]) - Q(EL)).normalized()
    AR = Part('Wing_%s_Arm' % side, 'Wings', Q(SH), 'Torso')
    FA = Part('Wing_%s_Forearm' % side, 'Wings', Q(EL), AR.name)
    H2 = Part('Wing_%s_Finger_2' % side, 'Wings', Q(WR), FA.name)
    H1 = Part('Wing_%s_Finger_1' % side, 'Wings', Q(WR), H2.name)
    AXES[FA.name], AXES[H2.name], AXES[H1.name] = [(Q(b[-1]) - Q(a)).normalized() for a, b in ((EL, F3), (WR, F3), (WR, F2))]
    c1, c2, c3 = [Curve([Q(p) for p in f], n, 8) for f in (F1, F2, F3)]
    seg(AR, Q((14, 966, 301)), Q(EL), px((0, 13, 11), (.3, 13, 11), (.65, 11, 9), (1.04, 9.5, 8)), BONE, up=n, n=6)
    hull(AR, [Q(q) for q in ((10, 962, 296), (18, 958, 288), (30, 985, 272), (52, 1012, 252), (20, 985, 300), (12, 975, 306), (26, 972, 284))], CRIM, 3)
    seg(FA, Q(EL), Q(WR), px((-.04, 9.5, 8), (.5, 9.5, 8), (1, 10.5, 9)), BONE, up=n, n=6)
    rock(FA, Q(WR), (11 * K,) * 3, BONE, 14, 3)
    feather(FA, Q((78, 1000, 178)), Q((74, 971, 191)), 8 * K, .16, V((s, 0, .2)), GOLD, shape=((0, .8), (.3, 1), (.6, .75), (.85, .35)))
    tube(FA, c3, px((0, 6.5, 6.5), (.5, 5.4, 5.4), (.88, 3.6, 3.6), (.97, .8, .8)), BONE, 5)
    tube(H2, c2, px((0, 7, 7), (.5, 6.2, 6.2), (.86, 3.8, 3.8), (.96, .8, .8)), BONE, 5)
    x1, x2 = c1.l[8] / c1.len, c1.l[16] / c1.len
    tube(H1, c1, px((0, 10.5, 9.5), (x1, 10, 9), (x1 + .03, 9.5, 8.5), (.5, 8.4, 7.6), (x2, 7.4, 6.6), (x2 + .06, 4.5, 4)), BONE, 5)
    feather(H1, c1.at(x2 - .015)[0], c1.at(1.02)[0], 6.5 * K, .13, n, GOLD, shape=((0, .55), (.2, 1), (.5, .85), (.8, .45)))
    a = c1.at(x1)[0]
    feather(H1, a + V((0, -20 * K, -1 * K)), a + V((s * 2 * K, 3 * K, 17 * K)), 7.5 * K, .15, V((s, 0, .1)), GOLD, shape=((0, .5), (.3, 1), (.6, .8), (.85, .35)))

    def cloth(part, a, b, dip, lift, star=.30, lo=.04, nr=11, nc=8, free=True, tip=1.):
        """membrane between two lines; the free edge is hollow, golden, and a golden thorn climbs from the middle of the hollow"""
        G, vals = [], {}
        for i in range(nr + 1):
            row = []
            for j in range(nc + 1):
                u, v = i / nr, j / nc
                e = u * (1 - dip * sin(pi * v) ** .8) * tip if free else u * tip
                row.append(a(e).lerp(b(e), v) + n * lift * sin(pi * v) * sin(pi * min(1, u * .9)))
                r = .88 - star * max(0, 1 - abs(v - .5) / .20) if free else 2
                y = lo + .46 * u
                vals[i, j] = min(1, y if u < r - .11 else (.80 + .2 * (u > .95) if u >= r else .60))
            G.append(row)
        sheet(part, G, .055, lambda i, j, k: 'wing', vals)
    at = lambda c: lambda e: c.at(e)[0]
    ln = lambda p, q: lambda e: p.lerp(q, e)
    cloth(H1, at(c1), at(c2), .30, .10, tip=1.0)
    cloth(H2, at(c2), at(c3), .34, .10, tip=1.0)
    cloth(FA, at(c3), ln(Q(EL), c3.at(1)[0]), 0, .02, free=False, nc=2)
    cloth(AR, ln(Q(EL), c3.at(1)[0]), ln(Q(SH), Q(BD)), .24, .05, .18)

# ================================================================ effects
HIDE = ['Eyelids']
for j in range(10):
    p = Part('Ember_%02d' % (j + 1), 'Embers', V((0, 0, .2)), ROOT)
    drop(p, .07 + .025 * (j % 3), 'blaze', (1, .8, .55)[j % 3], 2.0)
    HIDE.append(p.name)
for j in range(16):                                         # tufts of the fire breath: a hot core with pointed tongues that trail behind (+Z)
    p = Part('Fire_Breath_%02d' % (j + 1), 'Fire_Breath', V((0, 0, .3)), ROOT)
    o, z = p.origin, random.Random(j + 40)
    ball(p, o, (.30, .30, .26), ('burn', Same(.08)), 6, 4)
    for k in range(5):
        a = 2 * pi * (k + z.uniform(-.25, .25)) / 5
        e = V((cos(a), sin(a), 0))
        h = z.uniform(.55, 1.0)
        spike(p, o + e * .12 - V((0, 0, .05)), o + e * z.uniform(.38, .62) + V((0, 0, h)), .19, .15, e, 'burn', .10)
    spike(p, o, o + V((z.uniform(-.1, .1), z.uniform(-.1, .1), 1.15)), .22, .22, (1, 0, 0), 'burn')
    HIDE.append(p.name)
p = Part('Throat_Fire', 'Fire_Breath', P(0, 905, 266), 'Head')    # glow that gathers in the mouth before the breath
ball(p, p.origin, (.24, .28, .20), ('burn', Same(.12)), 8, 5)
for k in range(7):
    a = 2 * pi * k / 7
    e = V((cos(a), -.5, sin(a)))
    spike(p, p.origin + e * .10, p.origin + e * .42, .10, .08, V((0, 1, 0)), 'burn')
HIDE.append(p.name)
result = build(HIDE)
for k, a in AXES.items():
    bpy.data.objects[k]['axis'] = tuple(a)
bpy.data.objects[ROOT]['mouth'] = tuple(P(0, 890, 274))
