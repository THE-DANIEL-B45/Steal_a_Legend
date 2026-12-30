"""Builds Lapner (Sleipnir), the black divine horse with exactly eight legs and gold knotwork in relief.
1 unit = 1 stud, faces -Y. P(dx, sx, gy): pixels of the reference: dx from the middle of the FRONT view, sx across the SIDE view, gy down.
Every leg has its own Upper, Lower and Hoof joints. gilt() lays a gold ridge over the body where a drawing in pixels falls on it."""
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = BL + r"\_Region5\Sleipnir", 'Lapner', 'Lapner_', 'Lapner_Root'
PAL = {
    'black': ('0a0a0e', '14141a', '1f1f27', '30303b'),
    'char':  ('111116', '1c1c23', '2a2a33', '3d3d49'),
    'blue':  ('0c0f18', '151a27', '212838', '323c50'),
    'hoof':  ('0c0c10', '18181e', '26262e', '3a3a45'),
    'gold':  ('7c4a0c', 'b87616', 'e6a324', 'ffd564'),
    'anti':  ('5c3608', '8a540f', 'b4771a', 'd99c30'),
    'eye':   ('ffc83c', 'ffe27a', 'fff3c0', 'fffdf0'),
}
MATERIAL = {'black': 'Lapner_Black', 'char': 'Lapner_Charcoal', 'blue': 'Lapner_BlueBlack', 'hoof': 'Lapner_Hoof', 'gold': 'Lapner_Gold', 'anti': 'Lapner_AntiqueGold', 'eye': 'Lapner_Eye_Emission'}
GLOW = {'eye': .9, 'gold': .16}
GRAD = {'lit': ('Lapner_Gold_Emission', [(0, 'f09c14'), (.5, 'ffcc3c'), (1, 'fff0a0')], (-.8, 1.)),
        'jewel': ('Lapner_BrightGold', [(0, '8a560e'), (.6, 'eeac2a'), (1, 'ffe27a')], (.2, 5.)),
        'halo': ('Lapner_Halo', [(0, '6e4408'), (1, 'a8700f')], (0, 4.))}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
exec(open(BL + r"\_Kit\shapes_kit.py", encoding="utf-8").read())
K = .0135


def P(dx, sx, gy):
    return V((dx * K, (sx - 1080) * K, (828 - gy) * K))


def px(*rows):
    return [(x, h * K, w * K) for x, h, w in rows]


BLACK, CHAR, BLUE, HOOF = tone('black', 0, 3, 1.3, 1.3, .4), tone('char', 0, 3, 1.3, 1.2, .4), tone('blue', 0, 3, 1.3, 1.2, .4), tone('hoof', 0, 3, 1.3, 1.3, .3)
GOLD, ANTI, BRIGHT = tone('gold', 0, 3, 1.8, 1.3, .4), tone('anti', 0, 3, 1.6, 1.2, .4), tone('gold', 1, 3, 2.3, 1., .3)
SIDES = ((-1, 'Right'), (1, 'Left'))
UP, F = V((0, 0, 1)), V((0, -1, 0))
EMPTIES.append(('Anim_Corpo', P(0, 1090, 580), ROOT))

# ================================================================ body, chest, neck
TC = Curve([P(0, 938, 556), P(0, 975, 560), P(0, 1040, 566), P(0, 1110, 564), P(0, 1165, 560), P(0, 1200, 562)], UP, 10)
TR = px((0, 24, 24), (.10, 48, 46), (.25, 62, 57), (.45, 58, 56), (.65, 53, 53), (.82, 54, 55), (.94, 42, 44), (1, 22, 26))
SK = Skin(TC, TR)
BD = Part('Body', 'Body', P(0, 1090, 580), 'Anim_Corpo')
tube(BD, TC, [(x, *SK.size(x)) for x in (.38, .47, .56, .66, .75, .84, .92, 1)], BLACK, 12)
CH = Part('Chest', 'Body', P(0, 1040, 570), 'Body')
tube(CH, TC, [(x, *SK.size(x)) for x in (0, .05, .12, .20, .28, .37, .44)], BLACK, 12)
for s in (-1, 1):
    rock(BD, P(s * 34, 1160, 566), (30 * K, 40 * K, 56 * K), BLACK, 26, 3)
    rock(CH, P(s * 32, 988, 560), (27 * K, 36 * K, 56 * K), BLACK, 26, 5)
    rock(CH, P(s * 17, 944, 562), (22 * K, 22 * K, 34 * K), BLACK, 18, 8)
NK = Part('Neck', 'Body', P(0, 1000, 520), 'Chest')
NC = Curve([P(0, 992, 545), P(0, 994, 500), P(0, 996, 455), P(0, 990, 412), P(0, 972, 382)], F, 10)
NR = px((0, 60, 44), (.22, 52, 38), (.48, 42, 31), (.76, 35, 26), (1, 26, 21))
tube(NK, NC, NR, BLACK, 12)

# ================================================================ head
HD = Part('Head', 'Head', P(0, 975, 388), 'Neck')
tube(HD, Curve([P(0, 985, 384), P(0, 962, 390), P(0, 936, 406), P(0, 912, 430), P(0, 900, 446)], UP, 8),
     px((0, 20, 18), (.18, 31, 24), (.42, 30, 24), (.62, 21, 18), (.82, 17, 14.5), (.94, 16, 15), (1, 11, 11)), BLACK, 10)
for s in (-1, 1):
    rock(HD, P(s * 12, 966, 408), (14 * K, 27 * K, 25 * K), BLACK, 18, 4)             # jaw
    rock(HD, P(s * 7, 903, 434), (8 * K, 10 * K, 9 * K), CHAR, 12, 2)                 # nostrils
    flatdisc(HD, P(s * 13.5, 899, 434), V((s * .85, -.55, .1)), circle(0, 0, 3.4 * K, 5 * K, 7), .025, .06, ('black', 0))
    rock(HD, P(s * 16, 938, 391), (8 * K, 17 * K, 6 * K), BLACK, 12, 6)               # brow
tube(HD, Curve([P(0, 942, 428), P(0, 922, 442), P(0, 908, 451)], UP, 5), px((0, 9, 12), (.6, 8, 12), (1, 6, 9)), CHAR, 8)
EY, LD = Part('Eyes', 'Head', HD.origin, 'Head'), Part('Eyelids', 'Head', HD.origin, 'Head')
for s, side in SIDES:
    d = V((s * .88, -.46, .05)).normalized()
    c, _ = ray(HD, P(s * 22, 938, 402) + d * 2, -d)
    c = c + d * .005
    eye(EY, LD, c, d, (9.5 * K, 4.4 * K), s, .46, [(1.28, ('black', 0), 0, 0), (1, ('eye', 1), 0, 0), (.62, ('eye', 3), 0, 0)], ('char', 2), back=.10)
    E = Part('Ear_' + side, 'Head', P(s * 13, 960, 368), 'Head')
    a, b = P(s * 12, 961, 374), P(s * 17, 950, 343)
    spike(E, a, b, 9 * K, 6.5 * K, V((s * .5, -1, .2)), CHAR, .10, 4)
    feather(E, a.lerp(b, .22) + V((s * .02, -.075, 0)), a.lerp(b, .82) + V((s * .01, -.03, 0)), 5 * K, .02, V((s * .4, -1, .1)), ('black', 0))

# ================================================================ mane
def tuft(part, pts, w, th, gold, up=(0, 0, 1), col=None):
    """lock of hair with a gold strand along its lower edge"""
    lock(part, pts, w, th, col or BLACK, up=up, n=5, shape=((0, .6), (.25, 1), (.55, .85), (.8, .45), (1, .03)))
    if gold:
        c = Curve(pts, up, 6)
        q = [c.at(x) for x in (.30, .55, .80, 1.)]
        lock(part, [p + u * th * .45 + sd * w * e for (p, t, u, sd), e in zip(q, (.45, .45, .25, 0))], w * .40, th * .75, GOLD, up=up, n=4, shape=((0, .1), (.35, 1), (.7, .75), (1, .05)))


MANE = [((974, 364), (1008, 352), (1040, 370), 0), ((984, 366), (1026, 366), (1067, 404), 0), ((998, 380), (1044, 394), (1088, 431), 1), ((1010, 402), (1052, 424), (1096, 461), 1),
        ((1020, 425), (1056, 454), (1092, 486), 2), ((1027, 448), (1060, 478), (1090, 505), 2), ((1032, 470), (1058, 492), (1084, 512), 3)]
WID = (14, 30, 42, 46, 46, 40, 34)
MN = [Part('Mane_%02d' % (i + 1), 'Mane', P(0, x, y), ('Head', 'Neck', 'Neck', 'Neck')[i]) for i, (x, y) in enumerate(((978, 368), (1000, 390), (1018, 432), (1030, 474)))]
for i, (a, b, c, j) in enumerate(MANE):
    w = WID[i]
    tuft(MN[j], [P(0, *a), P(0, b[0], b[1] - 2), P(0, c[0] - 2, c[1])], 11 * K, 6 * K, i % 2 == 0, (0, .3, 1), CHAR if i % 2 else BLACK)
    for s in (-1, 1):
        tuft(MN[j], [P(s * 7, a[0] - 4, a[1] + 4), P(s * (w * .62 + 5), b[0] - 10, b[1] + 10), P(s * w, c[0] - 14, c[1] + 6)], 10 * K, 5.5 * K, True, (s * .9, .1, .7), BLACK if i % 2 else BLUE)
        if i < 6:
            tuft(MN[j], [P(s * 12, a[0] - 10, a[1] + 10), P(s * (w * .7 + 9), b[0] - 28, b[1] + 22), P(s * (w * .9 + 3), c[0] - 38, c[1] + 24)], 9 * K, 5 * K, i % 2 == 0, (s, -.1, .4), CHAR)
for s, b, c in ((0, (0, 922, 372), (0, 914, 398)), (1, (9, 928, 370), (10, 920, 392)), (-1, (-9, 928, 370), (-10, 920, 392))):
    tuft(MN[0], [P(s * 4, 972, 362), P(b[0], b[1] + 14, b[2] - 11), P(*c)], 6.5 * K, 4 * K, s == 0, (s * .4, -.5, 1), CHAR if s else BLACK)

# ================================================================ tail
TL = Curve([P(0, 1190, 526), P(0, 1222, 522), P(0, 1248, 560), P(0, 1258, 620), P(0, 1260, 690), P(0, 1256, 752)], (0, 1, .5), 10)
names = ['Tail_%02d' % i for i in range(1, 5)]
CUT = (0, .20, .44, .70, 1)
chain(names, 'Tail', TL, px((0, 11, 11), (.18, 15, 15), (.45, 17, 17), (.75, 12, 13), (1, 1, 1)), CUT, BLACK, 'Body', 7)
LOCKS = [  # joint, places along the core, tip (dx, sx, gy), half width, gold
    (0, .06, (0, 1206, 500), 7, 0), (0, .08, (6, 1274, 551), 9, 1), (0, .10, (-14, 1252, 560), 9, 0), (0, .12, (16, 1240, 590), 9, 1), (0, .10, (-10, 1216, 622), 8, 0),
    (1, .22, (4, 1290, 614), 10, 1), (1, .26, (-22, 1282, 640), 10, 1), (1, .28, (22, 1270, 655), 10, 0), (1, .30, (0, 1306, 646), 10, 1), (1, .32, (-14, 1232, 668), 9, 0),
    (2, .46, (12, 1304, 706), 10, 1), (2, .50, (-24, 1292, 716), 10, 0), (2, .54, (28, 1288, 722), 10, 1), (2, .56, (-8, 1306, 738), 10, 1), (2, .58, (10, 1240, 738), 9, 0),
    (3, .70, (14, 1298, 760), 9, 1), (3, .74, (-16, 1280, 768), 9, 1), (3, .78, (4, 1266, 778), 8, 0)]
for j, x, t, w, g in LOCKS:
    p, tt, u, sd = TL.at(x)
    tip = P(*t)
    mid = TL.at(min(1, x + .17))[0].lerp(tip, .45) + V((t[0] * K * .5, .10, .05))
    tuft(PARTS[names[j]], [p, mid, tip], w * 1.3 * K, 6 * K, g, V((t[0] * .05, 1, .4)), CHAR if t[0] > 5 else BLACK)

# ================================================================ eight legs
LEGS = [('Front', 0, 996, 990, 998, 24), ('MidFront', 0, 1062, 1056, 1064, 50), ('MidRear', 1, 1116, 1133, 1122, 24), ('Hind', 1, 1166, 1202, 1190, 51)]


def girdle(part, c, r, h, w, dip, col, n=10):
    """gold band that comes to a point at the front and at the back"""
    v = []
    for k in range(n):
        a = 2 * pi * k / n
        o = V((sin(a), -cos(a), 0))
        e = V(c) + V((o.x * r[1], o.y * r[0], dip * (abs(cos(a)) ** 1.5 - .5)))
        pt = 1 + .25 * (k in (0, n // 2))
        for x, y in ((-.02, -.5), (w * pt, -.40), (w * pt * 1.15, 0), (w * pt, .40), (-.02, .5)):
            v.append(e + o * x + UP * h * y)
    part.solid(v, [[k * 5 + j, k * 5 + (j + 1) % 5, (k + 1) % n * 5 + (j + 1) % 5, (k + 1) % n * 5 + j] for k in range(n) for j in range(5)], col)


for name, back, hip, knee, fet, dx in LEGS:
    for s, side in SIDES:
        L = '%s_%s' % (name, side)
        grp = 'Leg_' + L
        H, KN, FE = P(s * (dx - 2 * (dx > 40)), hip, 588), P(s * dx, knee, 684), P(s * dx, fet, 772)
        U = Part(L + '_Upper', grp, H, 'Chest' if name == 'Front' else 'Body')
        seg(U, H + V((0, 0, .16)), KN, px((0, 23, 14), (.22, 25, 17), (.5, 20, 16), (.78, 15, 13), (.94, 16, 14), (1.05, 12, 11)), BLACK, V((s * .03, -.05 if back else .03, 0)), n=8)
        LO = Part(L + '_Lower', grp, KN, U.name)
        rock(LO, KN, (13.5 * K, 15 * K, 14 * K), BLACK, 14, 4)
        seg(LO, KN, FE, px((0, 13, 12.5), (.25, 14, 12.5), (.55, 12, 11), (.82, 16.5, 15), (1, 12, 12)), CHAR if dx > 40 else BLACK, n=8)
        HO = Part(L + '_Hoof', 'Hooves', FE, LO.name)
        tube(HO, Curve([FE + V((0, 0, .10)), P(s * dx, fet - 3, 794), P(s * dx, fet - 5, 812), P(s * dx, fet - 5, 828)], F, 5), px((0, 11, 11), (.30, 14, 13.5), (.50, 16.5, 16), (.53, 19, 18), (1, 25, 22)), HOOF, 8)
        GB = Part(L + '_Gold', 'Golden_Leg_Bands', KN, LO.name)
        girdle(GB, KN + V((0, 0, -.02)), (17 * K, 15.5 * K), 9 * K, 2.6 * K, 10 * K, GOLD)
        girdle(GB, KN + V((0, 0, -.22)), (15.5 * K, 14 * K), 7 * K, 2.4 * K, -5 * K, ANTI if dx > 40 else GOLD)
        crystal(GB, KN + V((0, -16 * K, .13)), KN + V((0, -16.5 * K, -.27)), 4.5 * K, 'jewel', F)
        girdle(GB, FE + V((0, 0, .02)), (15.5 * K, 15 * K), 9 * K, 2.6 * K, 9 * K, GOLD)
        for a in (-1, 1):
            crystal(GB, FE + V((a * 14.5 * K, -5 * K, .09)), FE + V((a * 15 * K, -5 * K, -.12)), 3.5 * K, 'jewel', V((a, -.3, 0)))
        for a, h0, h1, o in ((0, 26, 44, 0), (-55, 22, 36, 1), (55, 22, 38, -1), (100, 24, 40, 1), (-100, 24, 38, -1), (180, 22, 38, 0)):   # small flames of gold above the knee
            d = V((sin(rad(a)), -cos(rad(a)), 0))
            q = [ray(U, KN + (H - KN) * (h / 96) + V((d.y * -o * .04 * m, d.x * o * .04 * m, 0)) + d * 1., -d) for m, h in enumerate((h0, (h0 + h1) / 2, h1))]
            if all(p for p, _ in q):
                G2 = PARTS.get(L + '_Marks') or Part(L + '_Marks', 'Golden_Leg_Bands', H, U.name)
                lock(G2, [p + nn * .01 for p, nn in q], 3.0 * K, 1.8 * K, GOLD, up=q[1][1], n=4, shape=((0, .3), (.35, 1), (1, .05)))

# ================================================================ knotwork
RN = {k: Part('Runes_' + k, 'Golden_Runes', o.origin, o.name) for k, o in (('Neck', NK), ('Chest', CH), ('Body', BD), ('Head', HD))}


def gilt(part, targets, q, view, w, h=.036, col=None):
    """ridge of gold over the first surface found under a line drawn in pixels. view: 'L' and 'R' (sx, gy), 'F' and 'B' (dx, gy), 'T' (dx, sx)"""
    row, n = [], len(q)
    for a, b in q:
        o, d = {'L': (P(200, a, b), (-1, 0, 0)), 'R': (P(-200, a, b), (1, 0, 0)), 'F': (P(a, 700, b), (0, 1, 0)), 'B': (P(a, 1500, b), (0, -1, 0)), 'T': (P(a, b, 100), (0, 0, -1))}[view]
        hit = [x for x in (ray(t, o, d) for t in targets) if x[0]]
        row.append(min(hit, key=lambda x: (x[0] - o).length) if hit else None)
    run = []
    for r in row + [None]:
        if r and (not run or (r[0] - run[-1][0]).length < .5):
            run.append(r)
            continue
        if len(run) > 1:
            m = len(run)
            vs, fs, cs = [], [], []
            for i, (p, nn) in enumerate(run):
                nn = (nn + run[max(0, i - 1)][1] + run[min(m - 1, i + 1)][1]).normalized()
                t = run[min(m - 1, i + 1)][0] - run[max(0, i - 1)][0]
                e = t.cross(nn).normalized() * w * K * (.45 if i in (0, m - 1) else 1)
                vs += [p - e - nn * .012, p + nn * h, p + e - nn * .012]
            for i in range(m - 1):
                for j in (0, 1):
                    a, b, c, d = i * 3 + j, i * 3 + j + 1, i * 3 + j + 4, i * 3 + j + 3
                    for f in ((a, b, c), (a, c, d)):
                        x = (vs[f[1]] - vs[f[0]]).cross(vs[f[2]] - vs[f[0]])
                        if x.dot(run[i][1]) < 0:
                            f = f[::-1]
                            x = -x
                        fs.append(list(f))
                        k = (col or GOLD)(i, (vs[f[0]] + vs[f[1]] + vs[f[2]]) / 3, x.normalized() if x.length > 1e-9 else run[i][1])
                        cs.append((k[0], [k[1][z] for z in f]) if isinstance(k[1], dict) else (k[0], max(0, min(3, int(k[1])))))
            part.raw(vs, fs, cs)
        run = [r] if r else []


def curve2(q, n=4):
    return [(p.x, p.y) for p in smooth([(a, b, 0) for a, b in q], n)]


def braid(q, amp, waves, n=4):
    """two strands that cross along a path"""
    c = curve2(q, n)
    out = []
    for sg in (1, -1):
        l = []
        for i, (x, y) in enumerate(c):
            a, b = c[max(0, i - 1)], c[min(len(c) - 1, i + 1)]
            m = math.hypot(b[0] - a[0], b[1] - a[1]) or 1
            k = sg * amp * sin(pi * waves * i / (len(c) - 1))
            l.append((x - (b[1] - a[1]) / m * k, y + (b[0] - a[0]) / m * k))
        out.append(l)
    return out


gem_ = lambda x, y, r=5.: [(x, y - r * 1.4), (x + r, y), (x, y + r * 1.4), (x - r, y), (x, y - r * 1.4)]
ring_ = lambda x, y, r: [(x + r * cos(k * pi / 4), y + r * sin(k * pi / 4)) for k in range(9)]
NECK = braid([(966, 368), (990, 380), (1008, 402), (1018, 428), (1022, 455), (1020, 478)], 7, 5) + braid([(1020, 478), (996, 482), (978, 492), (960, 506), (948, 520)], 5, 4) + \
    [curve2(q, 3) for q in ([(1002, 405), (993, 416), (1002, 426), (1012, 436), (1002, 448), (1008, 462), (1000, 474)], [(1012, 412), (1000, 420), (996, 434), (1006, 444), (1014, 456), (1006, 470)])] + \
    [ring_(998, 414, 6), gem_(980, 414, 3.4), gem_(985, 450, 3.2), gem_(982, 428, 2.4), gem_(990, 395, 2.6), gem_(976, 466, 2.6), [(1002, 494), (985, 502)], [(976, 508), (962, 516)]]
CHEST = braid([(1046, 494), (1018, 496), (990, 508), (968, 527), (957, 550), (960, 576)], 5.5, 5) + [curve2(q, 3) for q in (
    [(1044, 502), (1040, 516), (1026, 522), (1012, 520), (1000, 530), (996, 542), (1004, 548), (1010, 540), (1004, 535)], [(1028, 500), (1036, 512), (1044, 524), (1036, 536)], [(1018, 506), (1024, 516), (1034, 520)],
    [(972, 545), (964, 556), (970, 566), (962, 578)])] + [gem_(963, 590, 4), gem_(1028, 552, 2.6), gem_(978, 536, 2.6)]
BODY = braid([(1060, 508), (1056, 526), (1048, 546), (1038, 560)], 5, 3) + [curve2([(1038, 560), (1032, 570), (1038, 577), (1043, 570)], 3)] + braid([(1060, 508), (1078, 520), (1096, 522), (1114, 522)], 8, 4) + \
    braid([(1118, 524), (1116, 540), (1110, 556)], 5, 2) + [curve2([(1110, 556), (1114, 564), (1106, 570), (1102, 562)], 3)] + braid([(1118, 536), (1130, 520), (1146, 513), (1164, 516), (1180, 528)], 5, 4) + \
    braid([(1140, 540), (1150, 554), (1146, 572), (1138, 590), (1145, 606), (1139, 620)], 6.5, 4) + braid([(1166, 534), (1176, 550), (1180, 568), (1172, 586), (1166, 602)], 5, 4) + \
    [curve2(q, 3) for q in ([(1072, 516), (1080, 530), (1092, 514), (1104, 532)], [(1150, 548), (1162, 540), (1172, 548)], [(1064, 526), (1070, 540), (1062, 548)])] + \
    [ring_(1141, 546, 6), gem_(1037, 590, 4), gem_(1109, 583, 4), gem_(1153, 632, 4), gem_(1163, 615, 2.6), gem_(1128, 570, 2.4), gem_(1084, 542, 2.4), gem_(1092, 545, 2.2)]
for v in 'LR':
    for q in NECK:
        gilt(RN['Neck'], (NK,), q, v, 1.9)
    for q in CHEST:
        gilt(RN['Chest'], (CH,), q, v, 2.1)
    for q in BODY:
        gilt(RN['Body'], (BD, CH), q, v, 2.0)
    for q in ([(955, 382), (948, 389), (934, 393), (924, 402), (915, 414)], [(948, 389), (943, 382)], [(928, 392), (922, 400)]):
        gilt(RN['Head'], (HD,), curve2(q, 2), v, 1.7, col=BRIGHT)
for s in (-1, 1):                                           # the V on the chest, seen from the front
    for q, w in (([(43, 512), (34, 530), (18, 543), (0, 554)], 2.9), ([(40, 524), (30, 541), (15, 555), (0, 568)], 2.7), ([(36, 528), (32, 534)], 2.), ([(24, 539), (22, 548)], 2.), ([(22, 560), (14, 566), (18, 574), (10, 578)], 2.)):
        gilt(RN['Chest'], (CH, NK), curve2([(s * a, b) for a, b in q], 3), 'F', w, .05)
    for q in ([(8, 380), (9, 391), (3, 400)], [(18, 380), (22, 390), (15, 398)], [(3, 400), (0, 405)]):
        gilt(RN['Head'], (HD,), curve2([(s * a, b) for a, b in q], 2), 'F', 1.6, col=BRIGHT)
    for q in braid([(8, 516), (24, 506), (38, 516), (35, 536), (28, 552)], 4, 4):
        gilt(RN['Body'], (BD,), [(s * a, b) for a, b in q], 'B', 2.)
gilt(RN['Head'], (HD,), gem_(0, 405, 5), 'F', 1.6, col=BRIGHT)
gilt(RN['Head'], (HD,), [(0, 412), (0, 422), (0, 432)], 'F', 2., col=BRIGHT)
OR = Part('Chest_Jewel', 'Golden_Ornaments', P(0, 930, 556), 'Chest')
q, nn = ray(CH, P(0, 700, 560), (0, 1, 0))
for a, b, w in ((553, 584, 6.5), (586, 600, 4)):
    c0, _ = ray(CH, P(0, 700, a), (0, 1, 0))
    c1, n1 = ray(CH, P(0, 700, b), (0, 1, 0))
    crystal(OR, c0 + F * .02, c1 + F * .03, w * K, 'jewel', F)
TJ = Part('Tail_Jewel', 'Golden_Ornaments', P(0, 1188, 512), 'Body')
flatdisc(TJ, P(0, 1180, 513), V((0, .55, .83)), [(0, -20 * K), (10 * K, 0), (0, 15 * K), (-10 * K, 0)], .03, .10, BRIGHT, UP, .06)

# ================================================================ divine halo and effects
HL = Part('Divine_Halo', 'Divine_Halo', P(0, 1122, 424), 'Chest')
R_ = 68 * K
disc(HL, HL.origin + F * .03, F, R_, R_, ('halo', Same(.5)), .06, UP, 20)
torus(HL, HL.origin, F, R_, .045, ('lit', Same(.6)), 24, 4)
rs = random.Random(5)
for k in range(6):
    a = 2 * pi * (k + .3) / 6
    p = V((0, 0, 0))
    q = [p]
    for m in range(1, 5):
        b = a + rs.uniform(-.45, .45)
        p = V((cos(b), 0, sin(b))) * R_ * m / 4
        q.append(p)
    br = [q[2], q[2] + (q[3] - q[2]) * .5 + V((sin(a), 0, -cos(a))) * .22]
    for l in (q, br):
        for x, y in zip(l, l[1:]):
            t = (y - x).normalized()
            n = t.cross(F)
            for f in (1, -1):
                o = HL.origin + F * f * .05
                panel(HL, [o + x + n * .028, o + y + t * .01 + n * .022, o + y + t * .01 - n * .022, o + x - n * .028], .03, F * f, ('lit', Same(.75)))
HIDE = ['Eyelids']
def fx(name, group='Divine_Effects', at=(0, 0, .2)):
    q = Part(name, group, V(at), ROOT)
    HIDE.append(name)
    return q


for j in range(14):
    star4(fx('Gold_Spark_%02d' % (j + 1)), .09 + .03 * (j % 3), ('lit', Same(.4 + .25 * (j % 3))), .4)
SIGNS_ = [[[(-.6, -1), (-.6, 1)], [(-.6, 1), (.6, .5), (-.6, 0)]], [[(0, -1), (0, 1)], [(-.6, .4), (0, 1), (.6, .4)]], [[(-.6, -1), (-.6, 1), (.6, -1), (.6, 1)]], [[(0, 1), (.7, 0), (0, -1), (-.7, 0), (0, 1)]]]
for j in range(8):
    q = fx('Rune_Fragment_%02d' % (j + 1))
    rune(q, q.origin, F, SIGNS_[j % 4], .13, .035, UP, 'lit', .02, .05, .4, .9)
for j in range(8):
    q = fx('Gold_Trail_%02d' % (j + 1))
    tube(q, Curve([q.origin - V((0, 0, .5)), q.origin + V((.05, 0, 0)), q.origin + V((0, 0, .9))], F, 4), [(0, .01, .01), (.25, .055, .055), (.6, .035, .035), (1, .005, .005)], rows_grad('lit', (1, .7, .4, .1), 5), 5)
for name, *_ in LEGS:
    for s, side in SIDES:
        q = fx('Hoof_Flash_%s_%s' % (name, side), at=(0, 0, .04))
        torus(q, q.origin, UP, .30, .035, ('lit', Same(.6)), 10, 4)
        for k in range(5):
            a = 2 * pi * k / 5
            o = V((cos(a), sin(a), 0))
            crystal(q, q.origin + o * .30, q.origin + o * .50 + V((0, 0, .28)), .05, 'lit', o.cross(UP))
q = fx('Impact_Flash', at=(0, 0, .1))
for k in range(14):
    a = 2 * pi * k / 14
    o = V((cos(a), sin(a), .35 + .5 * (k % 2))).normalized()
    feather(q, q.origin + o * .1, q.origin + o * (1.35 if k % 2 else .95), .15, .08, o.cross(V((0, 0, 1))).normalized(), 'lit', 1., .1)
rock(q, q.origin + V((0, 0, .1)), (.34, .34, .3), ('lit', Same(1)), 14, 2)
q = fx('Impact_Ring', at=(0, 0, .06))
torus(q, q.origin, UP, 1., .06, ('lit', Same(.6)), 22, 4, .04)
q = fx('Ground_Cracks', at=(0, 0, .03))
for k in range(7):
    a = 2 * pi * (k + .2) / 7
    p = [q.origin + V((cos(a + e) * r, sin(a + e) * r, 0)) for r, e in ((.12, 0), (.5, .22), (.85, -.05), (1.25, .12))]
    lock(q, p, .075, .025, 'lit', 1., .2, UP, 4, ((0, .8), (.3, 1), (.7, .6), (1, .05)))
result = build(HIDE)