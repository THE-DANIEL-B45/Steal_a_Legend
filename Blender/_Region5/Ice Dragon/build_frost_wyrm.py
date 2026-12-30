"""Builds the Frost Wyrm (Ice Dragon), second version: a body of cut ice, crystals with two tones each, wings of overlapping spears and a tail of frozen flames.
1 unit = 1 stud, faces -Y, +X is the creature's left. P(dx, sx, gy): pixels of the reference: dx from the middle of the FRONT view, sx across the SIDE view (front to back), gy down.
Same pieces and pivots as the first version, so the animations fit. Wings: Root (shoulder to elbow), 01 (elbow to wrist) and three spines (Tip, 02, 03), each with its rigid panels."""
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = globals().get('OUT_DIR', BL + r"\_Region5\Ice Dragon"), 'Frost_Wyrm', 'Frostwyrm_', 'FrostWyrm_Root'
PAL = {
    'bib':   ('5f86c4', '8fb2e4', 'b8d3f6', 'e6f2ff'),
    'mouth': ('0c5c9c', '1493d2', '2ccdf6', '92f6ff'),
    'tooth': ('a4d8f4', 'c8ecfc', 'e4f8ff', 'ffffff'),
    'eye':   ('12c4f0', '4fe8ff', 'b4fbff', 'ffffff'),
    'ink':   ('06122a', '0a1d42', '10305f', '184c86'),
}
MATERIAL = {'bib': 'Frostwyrm_IceScales', 'mouth': 'Frostwyrm_MouthGlow', 'tooth': 'Frostwyrm_ToothIce', 'eye': 'Frostwyrm_EyeEmission', 'ink': 'Frostwyrm_Contour'}
GLOW = {'eye': .95, 'mouth': .6}
GRAD = {'ice': ('Frostwyrm_DarkBody', [(0, '0b2354'), (.16, '143c78'), (.32, '1e589e'), (.48, '3585d2'), (.64, '62bdf6'), (.80, '9fe4ff'), (1, 'dcfaff')], (.40, 1.30)),
        'crys': ('Frostwyrm_CyanCrystal', [(0, '1c5ea6'), (.3, '3c98de'), (.62, '80d0f6'), (1, 'effcff')], (.3, 3.2)),
        'pane': ('Frostwyrm_LightCrystal', [(0, '2a7ac6'), (.35, '55b0ea'), (.65, '9cdefa'), (1, 'f0fcff')], (.2, 3.0)),
        'claw': ('Frostwyrm_ClawIce', [(0, '5fb4e8'), (.5, 'bdeeff'), (1, 'ffffff')], (.4, 5)),
        'fx':   ('Frostwyrm_BreathEffect', [(0, '19b4f4'), (.45, '62e6ff'), (1, 'f4feff')], (-.9, 1.1))}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
exec(open(BL + r"\_Kit\shapes_kit.py", encoding="utf-8").read())
exec(open(BL + r"\_Kit\organic_kit.py", encoding="utf-8").read())
K = .0195
SPK = dict(shape=((0, 1.0), (.3, .92), (.62, .52), (.86, .18)))
SIDES = ((-1, 'R'), (1, 'L'))
UP, F = V((0, 0, 1)), V((0, -1, 0))


def P(dx, sx, gy):
    return V((dx * K, (sx - 1035) * K, (497 - gy) * K))


def px(*rows):
    return [(x, h * K, w * K) for x, h, w in rows]


def IC(base=.17, j=.035, z=.15):
    """cut ice: one shade for each facet, lighter where it looks up"""
    return lambda i, c, n: ('ice', Same(base + z * n.z - .03 * n.y + R.uniform(-j, j)))


DARK, ARM, EDGE = IC(.15), IC(.26), IC(.40)


def emit(part, vs, faces, mid=None):
    """faces: (points, values): gradient 'ice' at each point; turned to look away from the middle"""
    m = mid or sum(vs, V()) / len(vs)
    fs, cs = [], []
    for f, v in faces:
        a, b, c = (vs[k] for k in f[:3])
        n = (b - a).cross(c - a)
        if n.length < 1e-9:
            continue
        if n.dot((a + b + c) / 3 - m) < 0:
            f, v = f[::-1], v[::-1]
        fs.append(list(f))
        cs.append(('ice', [max(0, min(1, x)) for x in v]))
    part.raw(vs, fs, cs)


def shard(part, a, b, w, nrm, th=.10, v=(.30, .98), d=.15, peak=.36, side=0.):
    """crystal from a to b (points), w: half width in pixels, nrm: where its ridge looks. One half is lighter than the other; the tip is almost white"""
    a, b = V(a), V(b)
    t = (b - a).normalized()
    s = t.cross(V(nrm)).normalized()
    u = s.cross(t)
    if s.z < -.05 or (abs(s.z) <= .05 and s.x < 0):          # the light half is always the upper one
        s = -s
    p = a.lerp(b, peak) + s * side * K
    vs = [a, p + s * w * K, p - s * w * K, p + u * th, p - u * th * .7, b]
    m = v[0] + (v[1] - v[0]) * .48
    fs = []
    for r in (3, 4):
        for e, q in ((1, d), (2, -d)):
            fs += [((0, e, r), (v[0] + q, m + q * 1.3, m + q * .6)), ((e, 5, r), (m + q * 1.3, v[1] + q * .3, m + q * .6))]
    emit(part, vs, fs)


def sh(part, a, b, w, nrm, **k):
    shard(part, P(*a), P(*b), w, nrm, **k)


def crest(part, sk, x, L, h, w, v=(.55, 1.), under=.34):
    """arrowhead of the back: wide seen from behind, a leaning triangle seen from the side; pale on top and blue below"""
    p, n, t = sk.at(x, 0)
    t = -t if t.y < 0 else t
    s = t.cross(n).normalized()
    q = lambda a, b, c: p + t * a * K + n * b * K + s * c * K
    vs = [q(-L * .52, -4, 0), q(L * .10, -3, w), q(L * .10, -3, -w), q(L * .22, -5, 0), q(L * .62, h, 0), q(-L * .02, h * .52, 0)]
    lo, hi = v
    emit(part, vs, [((0, 1, 5), (lo - .1, lo + .1, lo + .12)), ((0, 5, 2), (lo - .16, lo + .06, lo)), ((1, 4, 5), (lo + .1, hi, lo + .16)), ((2, 4, 5), (lo, hi - .05, lo + .06)),
                    ((1, 3, 4), (under, under - .1, under + .25)), ((2, 3, 4), (under - .06, under - .14, under + .2)), ((0, 1, 3), (.2, .2, .2)), ((0, 2, 3), (.2, .2, .2))])


def E(c, r, k=.10):
    return ('e', tuple(P(*c)), tuple(x * K for x in r)), k


def C_(a, b, ra, rb, k=.10):
    return ('c', tuple(P(*a)), tuple(P(*b)), ra * K, rb * K), k


def muscle(part, c, reach, form, n=2, col=None, wob=.30):
    blob(part, tuple(P(*c)), tuple(x * K for x in reach), form, n, col or DARK, None, None, wob)


def spine(pts, n=14):
    c = Curve([P(0, a, b) for a, b, _, _ in pts], (0, 0, 1), n)
    return c, [(c.l[i * n] / c.len, h * K, w * K) for i, (_, _, h, w) in enumerate(pts)]


def flesh(part, sk, x0, x1, steps, n, col, ends=(True, True), wob=.05):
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


# ================================================================ body, chest and neck: one S from the hips to the head
SC, SR = spine([(1092, 402, 22, 21), (1056, 389, 29, 28), (1015, 383, 28, 28), (972, 378, 36, 34), (952, 350, 28, 26), (949, 320, 20, 19), (944, 294, 17, 17), (926, 274, 15, 16)])
SK = Skin(SC, SR)
X = [r[0] for r in SR]
EMPTIES.append(('Anim_Corpo', P(0, 1030, 390), ROOT))
BD = Part('Body', 'Body', P(0, 1030, 390), 'Anim_Corpo')
flesh(BD, SK, 0, X[2] + .05, 4, 10, DARK)
CH = Part('Chest', 'Body', P(0, 1005, 384), 'Body')
flesh(CH, SK, X[2] - .04, X[4] + .02, 4, 10, DARK)
cuts = (X[4] - .01, X[5] - .01, X[6], 1.)
NK, up_ = [], 'Chest'
for j in range(3):
    q = Part('Neck_0%d' % (j + 1), 'Neck', SC.at(cuts[j])[0], up_)
    flesh(q, SK, cuts[j] - .02, cuts[j + 1] + (.01 if j < 2 else 0), 2, 10, DARK)
    NK.append(q)
    up_ = q.name
own = lambda x: NK[2] if x > cuts[2] + .02 else NK[1] if x > cuts[1] + .02 else NK[0] if x > cuts[0] + .03 else CH
for i in range(6):                                          # pale shields: pointed, each one over the next, bright ridge in the middle
    x = .975 - i * .078
    a = 43 + 6 * sin(pi * min(1, i / 7))

    def plate(j, c, n):
        return 'bib', (0 if j >= 16 or j % 2 else 1 if j < 8 else 3 if j % 8 < 4 else 2)
    shell(own(x), SK, x, x - .108, 180 - a, 180 + a, .0, .14, plate, 4, .07, -.05)
hull(CH, mirror(P(15, 934, 390), P(0, 925, 392), P(0, 938, 424), P(11, 948, 411), P(0, 962, 413), P(15, 952, 396)), lambda i, c, n: ('bib', 1 if n.x > .2 else 2 if n.y < -.3 else 0), 3)      # keel of the breast
for s, _ in SIDES:                                          # large flat plates along the flank and the neck
    for part, x, a, L, w, v in ((CH, X[3] - .03, 62, 44, 15, .26), (BD, X[2] + .02, 58, 42, 13, .24), (BD, X[1] + .05, 50, 40, 12, .28), (BD, X[2] - .02, 96, 40, 13, .18), (BD, X[1], 88, 38, 12, .20), (NK[0], X[4] + .05, 78, 30, 9, .24), (NK[1], X[5] + .05, 74, 26, 8, .26), (NK[2], X[6] + .05, 70, 24, 8, .28)):
        p, n, t = SK.at(x, s * a)
        shard(part, p + t * L * .45 * K - n * .06, p - t * L * .55 * K + n * .05, w, n, .09, (v, v + .26), .07, .42)
DC = Part('Dorsal_Crystals', 'Dorsal_Crystals', P(0, 1000, 352), 'Chest')
DB = Part('Dorsal_Crystals_Back', 'Dorsal_Crystals', P(0, 1060, 362), 'Body')
for x, L, h, w, q in ((X[3] + .05, 32, 26, 11, DC), (X[3] - .05, 32, 17, 11, DC), (X[2] + .01, 34, 16, 11, DB), (X[1] + .07, 38, 16, 12, DB), (X[1] - .025, 38, 16, 12, DB), (.055, 34, 15, 11, DB)):
    crest(q, SK, x, L * 1.12, h * 1.12, w * 1.3)
for x, L, h, w in ((X[4] + .015, 26, 14, 8), (X[4] + .085, 26, 15, 8), (X[5] + .02, 26, 15, 8), (X[5] + .085, 26, 16, 8), (X[6] + .02, 27, 17, 8.5), (X[6] + .10, 27, 16, 8.5)):
    p, n, t = SK.at(x, 0)
    q = own(x)
    t = t * (-1 if t.z > 0 else 1)                           # they lean backwards and a little down
    e = (n * .9 + V((0, .5, .10))).normalized()
    s = V((1, 0, 0))
    vs = [p - t * L * .42 * K - n * 3 * K, p + s * w * K - n * 3 * K, p - s * w * K - n * 3 * K, p + t * L * .40 * K - n * 3 * K, p + e * (h + 5) * K, p - t * L * .1 * K + e * h * .5 * K]
    emit(q, vs, [((0, 1, 5), (.5, .62, .72)), ((0, 5, 2), (.44, .66, .56)), ((1, 4, 5), (.62, 1., .74)), ((2, 4, 5), (.56, .95, .68)), ((1, 3, 4), (.34, .24, .62)), ((2, 3, 4), (.30, .20, .56)), ((0, 1, 3), (.2,) * 3), ((0, 2, 3), (.2,) * 3)])

# ================================================================ tail
LC, LR = spine([(1080, 398, 23, 22), (1108, 410, 20, 18), (1140, 424, 16, 15), (1172, 438, 12.5, 12), (1202, 450, 9.5, 9.5), (1232, 453, 6, 6)])
LS = Skin(LC, LR)
cut = (0, .19, .37, .54, .70, .85, 1)
TAIL, up_ = [], 'Body'
for j in range(6):
    q = Part('Tail_0%d' % (j + 1), 'Tail', LC.at(max(.03, cut[j]))[0], up_)
    flesh(q, LS, max(0, cut[j] - .02), cut[j + 1] + (.01 if j < 5 else 0), 2, 8, DARK)
    shell(q, LS, cut[j], min(1, cut[j + 1] + .03), 180 - 48, 180 + 48, .01, .05, ARM, 4, .05, .02)
    for s, _ in SIDES:
        p, n, t = LS.at(cut[j] + .06, s * 72)
        L = 34 - 3 * j
        shard(q, p - t * L * .4 * K - n * .05, p + t * L * .6 * K + n * .03, 9.5 - j * 1.1, n, .06, (.22, .48), .07, .42)
    TAIL.append(q)
    up_ = q.name
for j, x, L, h, w in ((0, .10, 34, 15, 11), (1, .245, 32, 14, 10), (2, .40, 30, 13, 9), (3, .555, 27, 12, 8.5), (4, .70, 24, 11, 7.5), (5, .84, 20, 10, 6.5)):
    crest(TAIL[j], LS, x, L * 1.1, h * 1.15, w * 1.3)
TX = Part('Tail_Crystal', 'Tail', LC.at(.86)[0], TAIL[5].name)
for a, b, w, v in (((0, 1200, 446), (0, 1246, 434), 9, (.25, .66)), ((5, 1202, 448), (15, 1244, 436), 7, (.22, .6)), ((-5, 1202, 448), (-15, 1244, 436), 7, (.22, .6)), ((0, 1204, 456), (0, 1246, 458), 8, (.2, .5)), ((6, 1206, 454), (14, 1242, 455), 6, (.2, .55)), ((-6, 1206, 454), (-14, 1242, 455), 6, (.2, .55))):
    sh(TX, a, b, w, (1, 0, .3) if a[0] == 0 else (a[0], 0, 6), th=.12, v=v)


def flame(part, pts, w, v=(.56, 1.10), up=(1, 0, 0), th=2.6):
    """frozen tongue of fire: a curved blade, pale towards the tip"""
    lock(part, [P(*p) for p in pts], w * 1.25 * K, th * K, 'ice', v[0], v[1], up=up, n=6, shape=((0, .35), (.22, .92), (.42, 1), (.64, .72), (.84, .36), (1, .02)))


for pts, w in (([(0, 1212, 446), (0, 1240, 432), (0, 1244, 416), (0, 1254, 399)], 9), ([(0, 1216, 448), (0, 1254, 434), (0, 1268, 420), (0, 1286, 413)], 10), ([(0, 1218, 452), (0, 1258, 448), (0, 1286, 434), (0, 1324, 441)], 12), ([(0, 1210, 458), (0, 1236, 470), (0, 1258, 470), (0, 1284, 458)], 9),
               ([(0, 1196, 456), (0, 1212, 468), (0, 1232, 474), (0, 1256, 474)], 7), ([(0, 1204, 444), (0, 1214, 430), (0, 1212, 420), (0, 1222, 408)], 7)):
    flame(TX, pts, w)
for s in (-1, 1):
    for pts, w in (([(s * 3, 1212, 448), (s * 13, 1240, 438), (s * 20, 1256, 424), (s * 17, 1276, 410)], 9), ([(s * 3, 1214, 452), (s * 17, 1244, 450), (s * 25, 1268, 446), (s * 20, 1300, 448)], 9.5), ([(s * 3, 1208, 455), (s * 14, 1228, 462), (s * 18, 1248, 465), (s * 14, 1272, 468)], 7)):
        flame(TX, pts, w, up=(s, -.2, .45))


# ================================================================ head, on the drawing of the Fire Dragon's
def H(dx, sx, gy):
    return P(dx * .82, 863 + (sx - 855) * .80, 272 + (gy - 244) * .76)


def hh(part, pts, col, flat=3):
    hull(part, [H(*p) for p in pts], col, flat)


def ms(*pts):
    return [(k * a, b, c) for k in ((-1, 1) if True else ()) for a, b, c in pts]


SKULL, LITE, LIP = IC(.27, .03, .17), IC(.40, .03, .17), IC(.33, .03, .15)
HD = Part('Head', 'Head', H(0, 934, 244), 'Neck_03')
hh(HD, ms((0, 893, 227), (0, 915, 219), (0, 940, 230), (14, 900, 222), (20, 922, 222), (15, 940, 236), (26, 905, 232), (27, 922, 238), (20, 938, 250), (23, 912, 257), (10, 936, 264), (10, 880, 248), (10, 883, 238), (26, 897, 234), (24, 895, 251), (0, 882, 238), (0, 880, 250), (12, 900, 262), (0, 905, 264)), SKULL)
hh(HD, ms((9, 892, 236), (0, 888, 233), (7, 866, 249), (0, 865, 247.5), (15, 884, 249), (20, 900, 247), (13, 866, 261), (18, 892, 262), (21, 908, 255), (11, 861, 267), (0, 865, 271), (0, 900, 264)), SKULL)      # muzzle
hh(HD, ms((8, 868, 248), (0, 866, 246), (8.5, 860, 251), (0, 857, 250), (12, 863, 260), (8.5, 854.5, 258), (0, 851, 260), (9.5, 861, 272), (6.5, 855, 268), (3, 856, 277), (0, 856, 278), (13, 874, 265)), LIP)      # nose
MO = Part('Jaw_Upper', 'Jaw', HD.origin, 'Head')
hh(MO, ms((17, 905, 257), (15, 890, 263), (10, 866, 272), (0, 864, 273), (12, 886, 266), (17, 916, 262), (10, 912, 268), (0, 912, 270)), ('mouth', 1))
for s, side in SIDES:
    m = lambda *q: [(s * a, b, c) for a, b, c in q]
    hh(HD, m((5, 877, 240), (9, 872, 244), (10, 875, 239), (24, 885, 233), (31, 903, 227), (31, 924, 224), (22, 918, 217), (13, 896, 222), (7, 885, 232), (25, 900, 236), (26, 890, 236)), LITE, 2)      # heavy brow
    hh(HD, m((14, 876, 254), (24, 893, 251), (28, 914, 246), (26, 923, 253), (22, 908, 259), (16, 884, 260), (20, 896, 257)), LIP, 2)      # cheek
    c, n = ray(HD, H(s * 14, 836, 258), (-s * .25, 1, 0))
    disc(HD, c + n * .010, n, 2.7 * K, 1.6 * K, ('ink', 0), .012, V((s * .5, 0, 1)), 6)
    for a, b, w, v, nn in (((22, 908, 236), (58, 948, 220), 10, (.30, .98), (s * .4, -.6, 1)), ((22, 908, 250), (54, 942, 250), 9, (.28, .95), (s * .3, -.6, 1)), ((20, 918, 258), (40, 946, 266), 7, (.36, 1.), (s * .4, -.6, 1)), ((20, 926, 240), (44, 968, 232), 9, (.24, .85), (s * .8, -.2, .7)), ((14, 928, 248), (30, 966, 250), 8, (.4, .98), (s, 0, .3))):
        shard(HD, H(s * a[0], *a[1:]), H(s * b[0], *b[1:]), w, nn, .12, v)
    HN = Part('Horn_' + side, 'Head', H(s * 15, 912, 226), 'Head')
    a, b, c_, d = H(s * 13, 905, 230), H(s * 26, 922, 204), H(s * 21, 928, 186), H(s * 29, 944, 146)
    ln = Curve([a, b, c_, d], (0, -1, .5), 6)
    tube(HN, ln, px((0, 8, 7.5), (.30, 8.2, 7.2), (.46, 6.6, 6), (.56, 6.8, 6), (.82, 3.2, 3), (1, .2, .2)), rows_grad('ice', (.14, .26, .34, .42, .62, 1.), 6), 5)
    shard(HN, H(s * 20, 916, 232), H(s * 43, 966, 166), 9.5, (s * .7, -.7, .3), .15, (.48, 1.02), .14, .40)      # pale crystal beside the horn
    shard(HN, H(s * 16, 922, 224), H(s * 30, 974, 190), 7.5, (s * .7, -.3, .6), .12, (.34, .98))
for a, b, w, v in (((0, 896, 228), (0, 930, 178), 8, (.45, 1.04)), ((0, 912, 222), (0, 954, 186), 8.5, (.36, 1.)), ((0, 922, 228), (0, 972, 208), 8.5, (.3, .98))):
    shard(HD, H(*a), H(*b), w, (1, 0, 0), .15, v)
for s in (-1, 1):
    shard(HD, H(s * 5, 900, 226), H(s * 13, 932, 192), 6, (s, -.7, .2), .12, (.42, 1.))

JW = Part('Jaw_Lower', 'Jaw', H(0, 917, 254), 'Head')
inner = V((0, -.45, .89))
hh(JW, ms((21, 922, 248), (22, 918, 256), (17, 909, 270), (11, 897, 288), (8, 890, 296), (0, 890, 297), (9, 877, 293), (0, 874, 293), (9, 879, 286), (0, 876, 286), (18, 904, 260), (0, 902, 262), (0, 912, 274)), lambda i, c, n: ('mouth', 2) if n.dot(inner) > .86 else SKULL(i, c, n))
for s in (-1, 1):
    hh(JW, [(s * a, b, c) for a, b, c in ((22.5, 922, 246), (24, 916, 258), (18, 902, 259), (19.5, 907, 269), (12, 886, 281), (13, 890, 285), (16, 899, 262), (18, 914, 250))], LITE)         # lip
    shard(JW, H(s * 16, 908, 268), H(s * 24, 932, 284), 5, (s, -.2, 0), .08, (.3, .9))
seg(JW, H(0, 909, 264), H(0, 884, 284), px((0, 3, 7.5), (.55, 3, 6.6), (1, .7, 2.6)), ('mouth', 3), V((0, -.04, .06)), (0, -.7, .7), 7)
hh(JW, ms((10, 880, 281), (12.5, 887, 279), (9, 875, 291), (0, 873, 292), (8, 875, 284), (0, 873, 285), (9, 884, 282), (0, 879, 286), (0, 881, 293), (11, 886, 289)), LITE)      # chin
for s, L in ((0, 1), (-1, .7), (1, .7)):                    # icicles under the chin
    shard(JW, H(s * 5, 882, 290), H(s * 8, 878 + 5 * abs(s), 290 + 26 * L), 4.6, (1 if s == 0 else s, -.8, 0), .08, (.55, 1.05))
TE, TJ = Part('Teeth_Upper', 'Ice_Teeth', HD.origin, 'Head'), Part('Teeth_Lower', 'Ice_Teeth', JW.origin, 'Jaw_Lower')
TOOTH = tone('tooth', 1, 3, 2.1, .6)
for s in (-1, 1):
    for a, h, w in (((7, 861, 274), 7.5, 1.9), ((11, 868, 270), 5, 1.5), ((14, 878, 267), 8, 2.1), ((16, 887, 264), 5, 1.6), ((17.5, 896, 261.5), 6, 1.7)):
        q = H(s * a[0], a[1], a[2] - 2)
        claw(TE, q, q + V((0, .03, -h * K)), w * K, TOOTH, 0, (0, 1, 0))
    for a, h, w in (((6, 877, 282), 6.5, 1.7), ((10.5, 883, 279), 7, 1.9), ((13, 890, 274), 4.5, 1.5), ((15, 897, 269), 5.5, 1.7)):
        q = H(s * a[0], a[1] + 1, a[2] + 1.5)
        claw(TJ, q, q + V((0, -.45 * h * K, h * .9 * K)), w * K, TOOTH, 0, (0, 1, 0))
LD = Part('Eyelids', 'Head', HD.origin, 'Head')
EYE = ((-10, -5), (-3, .6), (3, 4), (9, 6.4), (10.6, 2.6), (7.4, -2.6), (1.5, -5), (-5, -5.8))      # (outwards, up): low sharp corner by the nose
for s, side in SIDES:
    EY = Part('Eye_' + side, 'Head', HD.origin, 'Head')
    d = V((s * .64, -.76, .06)).normalized()
    c0 = H(s * 18, 889, 244.5)
    c, _n = ray(HD, c0 + d * 2, -d)
    c = c0 + d * max(-.02, (c - c0).dot(d) if (c - c0).length < .2 else 0)
    k_ = .86
    out = lambda k, u=0, v=0: [((x * k + u) * k_ * K * s, (y * k + v) * k_ * K) for x, y in EYE][::s]
    flatdisc(EY, c, d, out(1.24), .010, .12, ('ink', 1), dome=.02)
    flatdisc(EY, c, d, out(1.), .026, .08, ('eye', 0), dome=.035)
    flatdisc(EY, c, d, out(.72, .8, .1), .044, .05, ('eye', 1), dome=.03)
    flatdisc(EY, c, d, out(.42, 1.2, .2), .064, .04, ('eye', 3), dome=.02)
    flatdisc(LD, c, d, out(1.12), .100, .02, LITE, dome=.03)
AT_ = Part('IceBreath_Attachment', 'Effect_Attachments', H(0, 884, 274), 'Head')      # where the breath is born; -Y is its direction
star4(AT_, .05, ('fx', Same(.8)))

# ================================================================ legs


def foot(name, ankle, dx, L, w, r, up_):
    """broad paw: palm, three toes and pale talons that touch the ground, one more behind"""
    F_, CL = Part(name + '_Foot', 'Legs', P(*ankle), up_), None
    CL = Part(name + '_Claws', 'Claws', P(*ankle), F_.name)
    o = P(dx, ankle[1], 497)
    f, sd = V((0, -1, 0)), V((1, 0, 0))
    q = lambda a, b, c: o + f * a * K + sd * b * K + UP * c * K
    A = P(*ankle)
    hull(F_, [A + V((cos(a), sin(a), .25 * sin(a))) * r * K for a in [pi * i / 4 for i in range(8)]] + [q(-r * .8, w * b, 0) for b in (-.45, .45)] + [q(-r * 1.15, w * b, 8) for b in (-.45, .45)] + [q(0, w * b * .8, c) for b in (-1, 1) for c in (0, 11)] +
         [q(L * .42, w * b, c) for b in (-.92, .92) for c in (0, 8)] + [q(L * .36, w * b, 15) for b in (-.45, .45)] + [q(L * .50, 0, 12)], DARK, 4)
    for b in (-1, 0, 1):
        a = rad(27 * b)
        e = f * cos(a) + sd * sin(a)
        k0, k1 = q(L * .30, w * b * .62, 7), q(L * .30, w * b * .62, 7) + e * L * (.42 - .08 * abs(b)) * K
        tube(F_, Curve([k0, (k0 + k1) / 2 + UP * 2.6 * K, k1], (0, 0, 1), 4), px((0, 5, 5), (.5, 8, w * .33), (1, 5.8, w * .28)), ARM, 6)
        g = k1 - e * 1.5 * K
        tube(CL, Curve([g + UP * 1.2 * K, g + e * 7 * K + UP * 1.6 * K, V((g.x, g.y, 0)) + e * 16 * K + UP * .3 * K], (0, 0, 1), 5), px((0, 5.4, w * .23), (.3, 5.8, w * .23), (.7, 3.4, w * .14), (1, .3, .3)), rows_grad('claw', (.35, .62, .85, 1.), 5), 5)
    g = q(-r * .9, 0, 7)
    tube(CL, Curve([g, g - f * 6 * K, V((g.x, g.y, 0)) - f * 11 * K + UP * .3 * K], (0, 0, 1), 5), px((0, 4.4, 4), (.4, 4, 3.6), (1, .3, .3)), rows_grad('claw', (.35, .65, 1.), 5), 5)


for s, side in SIDES:
    n = 'FrontLeg_' + side
    A, B, C = (36, 966, 382), (43, 980, 428), (34, 944, 467)
    m = lambda q: (s * q[0], q[1], q[2])
    U = Part(n + '_Upper', 'Legs', P(*m(A)), 'Chest')
    muscle(U, (s * 40, 970, 396), (17, 26, 42), [E((s * 38, 966, 382), (16, 25, 31)), C_((s * 41, 972, 400), (s * 43, 980, 428), 16, 12.5)])
    for a, b, w, v, th in (((46, 956, 376), (52, 992, 336), 12, (.26, .84), .13), ((46, 962, 394), (56, 1010, 370), 13, (.24, .92), .13), ((50, 962, 368), (52, 976, 420), 13, (.24, .44), .09), ((42, 944, 392), (46, 962, 352), 9, (.22, .55), .10)):
        sh(U, m(a), m(b), w, (s, -.1, .2), v=v, th=th)
    W = Part(n + '_Lower', 'Legs', P(*m(B)), U.name)
    muscle(W, (s * 39, 964, 446), (14, 23, 28), [C_((s * 43, 979, 429), (s * 34, 945, 466), 13, 10.5), E((s * 41, 968, 440), (13, 16, 17))])
    for a, b, w, v in (((50, 972, 446), (58, 990, 420), 7, (.36, 1.)), ((44, 976, 424), (38, 944, 456), 11, (.26, .48)), ((37, 958, 434), (32, 936, 462), 8, (.30, .55))):
        sh(W, m(a), m(b), w, (s * .8, -.6, .3), v=v, th=.10)
    foot(n, m(C), s * 34, 25, 16, 11, W.name)

    n = 'RearLeg_' + side
    A, B, C = (34, 1062, 394), (58, 1062, 446), (68, 1112, 471)
    U = Part(n + '_Upper', 'Legs', P(*m(A)), 'Body')
    muscle(U, (s * 46, 1060, 418), (20, 29, 42), [E((s * 42, 1060, 408), (20, 28, 34)), C_((s * 50, 1060, 420), (s * 58, 1064, 445), 20, 14)])
    for a, b, w, v in (((60, 1050, 382), (74, 1068, 452), 17, (.24, .44)),):
        sh(U, m(a), m(b), w, (s, -.1, .15), v=v, th=.10)
    W = Part(n + '_Lower', 'Legs', P(*m(B)), U.name)
    muscle(W, (s * 63, 1088, 457), (14, 31, 19), [C_((s * 58, 1066, 446), (s * 66, 1100, 452), 13, 11), C_((s * 66, 1102, 453), (s * 68, 1112, 470), 11.5, 9.5)])
    sh(W, m((66, 1106, 456)), m((70, 1121, 424)), 7, (s, 0, .1), v=(.34, 1.), th=.10)
    sh(W, m((66, 1064, 440)), m((74, 1102, 456)), 9, (s, 0, .3), v=(.26, .46), th=.09)
    foot(n, m(C), s * 70, 23, 15, 10.5, W.name)

# ================================================================ wings: blue spines and overlapping spears of ice
for s, side in SIDES:
    Q = lambda q: P(s * q[0], q[1], q[2])
    grp = 'Left_Wing' if s > 0 else 'Right_Wing'
    SH, EL, WR = (24, 978, 352), (62, 1052, 296), (88, 1002, 238)
    F1, F2, F3 = (WR, (104, 1085, 198), (114, 1172, 162)), (WR, (124, 1112, 240), (144, 1228, 272)), (WR, (106, 1086, 284), (118, 1182, 356))
    n = ((Q(F1[2]) - Q(WR)).cross(Q(F3[2]) - Q(WR))).normalized()
    RT = Part('Wing_%s_Root' % side, grp, Q(SH), 'Chest')
    W1 = Part('Wing_%s_01' % side, grp, Q(EL), RT.name)
    WT = Part('Wing_%s_Tip' % side, grp, Q(WR), W1.name)
    W2 = Part('Wing_%s_02' % side, grp, Q(WR), W1.name)
    W3 = Part('Wing_%s_03' % side, grp, Q(WR), W1.name)
    seg(RT, Q((14, 966, 360)), Q(EL), px((0, 18, 16), (.3, 16, 14), (.62, 11.5, 10.5), (1.03, 11, 10)), DARK, (0, 0, 0), n, 6)
    shard(RT, Q((18, 968, 352)), Q((60, 1046, 292)), 9, n + UP * .6, .20, (.22, .50), .07, .35)
    shard(RT, Q((30, 990, 350)), Q((58, 1040, 306)), 8, V((s, -.4, .2)), .16, (.24, .42), .06, .4)
    seg(W1, Q(EL), Q(WR), px((-.05, 11, 10), (.5, 10.5, 9.5), (1.03, 11.5, 10.5)), DARK, (0, 0, 0), n, 6)
    shard(W1, Q((66, 1052, 292)), Q((92, 1000, 242)), 8, V((s, .1, .3)), .16, (.26, .46), .06, .4)
    rock(W1, Q(EL), (12 * K,) * 3, ARM, 12, 2)
    hull(W1, [Q(WR) + V((s * a, b, c)) * K for a, b, c in ((-9, -8, -10), (9, -8, -10), (-10, -14, 4), (8, -15, 6), (-8, -10, 18), (6, -8, 20), (-10, 8, 14), (10, 10, 14), (10, 12, -4), (-10, 10, -8), (13, 0, 0), (0, 2, -14))], ARM, 3)      # block of the wrist
    for a, b, w, v in (((86, 992, 226), (88, 981, 200), 8, (.24, .60)), ((90, 1002, 226), (100, 1044, 180), 11, (.24, .62)), ((92, 1022, 212), (106, 1076, 168), 10, (.5, 1.04)), ((96, 1010, 232), (112, 1052, 196), 9, (.42, .95))):
        shard(W1, Q(a), Q(b), w, V((s, -.3, .3)), .15, v)

    def bone(part, f, r0):
        c = Curve([Q(f[0]), Q(f[1]), Q(f[2])], n, 8)
        tube(part, c, px((0, r0, r0), (.25, r0 * .95, r0 * .95), (.5, r0 * .78, r0 * .78), (.8, r0 * .42, r0 * .42), (1, .5, .5)), lambda i, cc, nn: ('ice', Same(.20 + .12 * nn.z + .30 * max(0, min(1, (cc - Q(WR)).length / (175 * K))) + R.uniform(-.03, .03))), 5)
        return c
    c1, c2, c3 = bone(WT, F1, 8.5), bone(W2, F2, 8), bone(W3, F3, 7.5)

    def spears(part, a, b, row, lift=.10, lo=.40, th=.05, seed=0):
        """one sheet of cut ice between the lines a(e) and b(e), in large uneven facets, that ends in long points.
        row: (from, to, notch at the start, notch at the end, place of the tip, length of the tip)"""
        z = random.Random(seed)
        N = 2 * len(row)
        cols, notch = [row[0][0]], [row[0][2]]
        for v0, v1, e0, e1, vt, et in row:
            cols += [v0 + (v1 - v0) * .5, v1]
            notch += [(e0 + e1) / 2 + .02, e1]
        top, val, ids = [], [], {}

        def add(e, v, h, c):
            top.append(a(e).lerp(b(e), v) + n * h)
            val.append(c)
            return len(top) - 1
        for i, u in enumerate((.02, .36, .70, 1.)):
            for j in range(N + 1):
                inner = 0 < j < N and 0 < i < 3
                e = .02 if i == 0 else notch[j] * u + (z.uniform(-.09, .09) if inner else 0)
                v = cols[j] + (z.uniform(-.07, .07) if inner else 0)
                ids[i, j] = add(e, v, lift * sin(pi * v) * min(1, 1.6 * e) + (z.uniform(-.05, .05) if inner else 0), min(.98, lo + .50 * e / max(notch) + (.10 if i == 3 else 0)))
        tri = []
        for i in range(3):
            for j in range(N):
                p, q, r_, s_ = ids[i, j], ids[i, j + 1], ids[i + 1, j + 1], ids[i + 1, j]
                tri += [(p, q, r_), (p, r_, s_)] if (i + j) % 2 else [(p, q, s_), (q, r_, s_)]
        rim = [ids[i, 0] for i in range(3)] + [ids[3, 0]]
        for k, (v0, v1, e0, e1, vt, et) in enumerate(row):
            tip = add(et, vt, 0, 1.02)
            x, m_, y = (ids[3, 2 * k + q] for q in (0, 1, 2))
            tri += [(x, m_, tip), (m_, y, tip)]
            rim += [tip, y]
        rim += [ids[i, N] for i in (2, 1, 0)]
        M_ = len(top)
        vs = [p + n * th / 2 for p in top] + [p - n * th / 2 for p in top]
        fs, cs = [], []
        for f in tri:
            sh_ = z.uniform(-.12, .10)
            for lay in (0, 1):
                q, c = [i + M_ * lay for i in f], [max(0, min(1, val[i] + sh_)) for i in f]
                nn = (vs[q[1]] - vs[q[0]]).cross(vs[q[2]] - vs[q[0]])
                if nn.length < 1e-7:
                    continue
                if (nn.dot(n) < 0) != (lay == 1):
                    q, c = q[::-1], c[::-1]
                fs.append(q)
                cs.append(('ice', c))
        way = 1 if sum((top[i].cross(top[j]) for i, j in zip(rim, rim[1:] + rim[:1])), V()).dot(n) > 0 else -1
        for i, j in zip(rim, rim[1:] + rim[:1]):
            q = [i, i + M_, j + M_, j][::way]
            fs.append(q)
            cs.append(('ice', [min(1, val[k % M_] + .15) for k in q]))
        part.raw(vs, fs, cs)
    at = lambda c: lambda e: c.at(min(1, e))[0] + (c.at(1)[0] - c.at(.9)[0]) * 10 * max(0, e - 1)
    spears(W2, at(c1), at(c2), ((0, .50, .74, .60, .20, 1.14), (.50, 1, .60, .76, .70, 1.02)), .10, .40, seed=3)
    spears(W3, at(c2), at(c3), ((0, .52, .78, .56, .20, 1.02), (.52, 1, .56, .76, .70, 1.0)), .10, .40, seed=5)
    LOW = [Q(q) for q in ((76, 1108, 338), (54, 1062, 350), (30, 1012, 358))]
    lw = Curve([Q(WR), Q(EL).lerp(LOW[0], .25), LOW[0]], n, 8)
    spears(W1, at(c3), at(lw), ((0, .54, .78, .66, .28, 1.02), (.54, 1, .66, .86, .76, 1.08)), .08, .40, seed=7)
    e_, b_ = Q(EL), Q((20, 984, 352))
    spears(RT, lambda e: e_.lerp(LOW[0], e), lambda e: b_.lerp(LOW[2], e), ((0, .36, .9, .66, .16, 1.), (.36, .70, .66, .62, .52, 1.02), (.70, 1, .62, .9, .84, 1.05)), .06, .42, seed=9)
    for part, a, b, q0, q1, q2, q3 in ((W2, c1, c2, (.10, .30), (.52, .12), (.70, .50), (.30, .55)), (W2, c1, c2, (.12, .55), (.50, .62), (.66, .92), (.32, .86)), (W3, c2, c3, (.12, .10), (.54, .06), (.74, .30), (.36, .44)), (W3, c2, c3, (.12, .55), (.42, .52), (.68, .80), (.36, .90))):
        for q in (1, -1):                                   # large facets that rise from the sheet, on both faces
            g = lambda e, v, h: a.at(e)[0].lerp(b.at(e)[0], v) + n * q * h
            o = [g(*q0, .06), g(*q1, .06), g(*q2, .10), g(*q3, .06)]
            m = sum(o, V()) / 4 + n * q * .13
            emit(part, o + [m], [((i, (i + 1) % 4, 4), ((.42, .62, .88, .60)[i] + d, (.42, .62, .88, .60)[(i + 1) % 4] + d, .70 + d)) for i, d in enumerate((.08, -.02, -.12, .02))], m - n * q)

# ================================================================ effects
HIDE = ['Eyelids', 'IceBreath_Attachment']


def fx(name, at=(0, 0, .3)):
    q = Part(name, 'Ice_Effects', V(at), ROOT)
    HIDE.append(name)
    return q


for j in range(14):
    q, r = fx('Ice_Fragment_%02d' % (j + 1)), .075 + .03 * (j % 3)
    ring = [V((cos(a), sin(a), .12 * (-1) ** k)) * r for k, a in enumerate([2 * pi * k / 4 for k in range(4)])]
    v = [q.origin + V((0, 0, 2.2 * r))] + [q.origin + p for p in ring] + [q.origin - V((0, 0, 1.6 * r))]
    q.solid(v, [[0, 1 + k, 1 + (k + 1) % 4] for k in range(4)] + [[5, 1 + k, 1 + (k + 1) % 4] for k in range(4)], ('crys', {0: 1., 1: .3, 2: .7, 3: .4, 4: .8, 5: .1}))
for j in range(10):
    q = fx('Cold_Mist_%02d' % (j + 1))
    for a, r in (((0, 0, 0), .20), ((.17, .05, .06), .14), ((-.15, .06, -.05), .15), ((.02, -.08, .14), .12)):
        rock(q, q.origin + V(a), (r, r, r * .85), lambda i, c, n: ('fx', Same(.86 + .14 * n.z)), 12, j)
for j in range(10):
    star4(fx('Ice_Spark_%02d' % (j + 1)), .08 + .03 * (j % 3), ('fx', Same(.35 + .25 * (j % 3))), .4)
for j in range(6):
    q = fx('Frost_Trail_%02d' % (j + 1))
    tube(q, Curve([q.origin - V((0, 0, .5)), q.origin + V((.05, 0, 0)), q.origin + V((0, 0, .9))], F, 4), [(0, .01, .01), (.25, .06, .06), (.6, .04, .04), (1, .005, .005)], rows_grad('fx', (1, .7, .4, .1), 5), 5)
q = fx('Breath_Core', (0, 0, 0))                            # the stream: grows from the mouth along -Y, wider and wider, in uneven facets
rs = random.Random(4)
rr, n_ = [], 9
for i, (y, r) in enumerate(((0, .10), (.35, .22), (1., .36), (1.9, .52), (2.9, .72), (3.9, .92), (4.7, .84), (5.3, .40))):
    rr.append([V((cos(k_ := 2 * pi * (k + .5 * (i % 2)) / n_) * r * (g := rs.uniform(.86, 1.14)), -y - rs.uniform(0, .18), sin(k_) * r * g * .85)) for k in range(n_)])
domed(q, rr, lambda i, c, n: ('fx', Same(min(1, max(.25, .98 - .10 * abs(c.y) + rs.uniform(-.10, .14))))), (True, True), .6)
q = fx('Breath_Shards', (0, 0, 0))                          # pale blades that open around the stream
for k in range(34):
    a, y = 2.4 * k, .30 + 4.7 * (k / 34) ** .8
    o = V((cos(a), 0, sin(a) * .85))
    r = .10 + .17 * y
    f_ = V((0, -y, 0)) + o * r
    e_ = V((0, -y - rs.uniform(.8, 1.5), 0)) + o * (r + .10 + .15 * y * rs.uniform(.5, 1.2))
    if k % 3:
        shard(q, f_, e_, rs.uniform(7, 12) * (.5 + .17 * y), o, .10, (.62, 1.04), .08, .34)
    else:
        feather(q, f_, e_, rs.uniform(.10, .17) * (.6 + .16 * y), .08, o, 'fx', .5, 1.05, **SPK)
q = fx('Breath_Impact', (0, 0, 0))                          # burst of crystals where the breath hits
for k in range(20):
    a = 2.4 * k
    z = 1 - 1.25 * (k + .5) / 20
    e = math.sqrt(max(0, 1 - z * z))
    d = V((cos(a) * e, -z, sin(a) * e))
    shard(q, d * .15, d * rs.uniform(.9, 1.6), rs.uniform(8, 14), d.orthogonal(), .15, (.68, 1.06), .10, .42)
rock(q, V((0, 0, 0)), (.50, .50, .50), ('fx', Same(.95)), 16, 3)
q = fx('Mouth_Glow', (0, 0, 0))
rock(q, V((0, 0, 0)), (.17, .24, .13), ('fx', Same(.8)), 14, 6)
result = build(HIDE)