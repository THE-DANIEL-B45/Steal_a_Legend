"""Builds the Oriental Serpent Dragon: ivory head, long teal body in an S that floats, four short dark limbs, flames along the back.
The picture is made of voxels, but the text asks for faceted pieces, so the same shapes are built with facets.
1 unit = 1 stud, faces -Y, +X is its left. P(dx, sx, gy): pixels of the reference: dx from the middle of the FRONT view, sx across the SIDE view, gy down.
The spine is two chains from Spine_08, in the middle: one to the head, one to the tail, so the tail can whip while the head stays."""
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = BL + r"\_Region7\Oriental Dragon", 'Oriental_Dragon', 'Dragon_', 'OrientalDragon_Root'
PAL = {
    'ivory': ('a8a296', 'cbc6ba', 'e6e2d8', 'f8f6ee'),
    'teal':  ('0f5a66', '18808a', '27a29e', '52c4ac'),
    'deep':  ('0a3e4a', '0f525e', '176a74', '248890'),
    'jade':  ('2f9a8c', '4cbc9c', '78d4a8', 'a8e4b4'),
    'belly': ('9a8c70', 'c0b294', 'dccfb2', 'f0e8d2'),
    'coal':  ('17181c', '25262c', '383a42', '52545e'),
    'claw':  ('b0a898', 'd0cabc', 'eae6da', 'fbf9f2'),
    'red':   ('8a1f1c', 'bc3024', 'de4a30', 'f0704a'),
    'orange': ('c85a1e', 'e87c2a', 'f79a3c', 'ffc062'),
    'gold':  ('d88a14', 'f4b41e', 'ffd63c', 'fff08c'),
    'pink':  ('6a4a5e', '86627a', 'a4809a', 'c4a4bc'),
    'mouth': ('3a0e12', '581a1c', '7c2a2a', 'a04040'),
    'smoke': ('cdb8a6', 'e6d6c0', 'f4ead6', 'fdf8ec'),
    'pearl': ('bca8a4', 'd8c4bc', 'ecdcd2', 'f8efe8'),
}
MATERIAL = {'ivory': 'Dragon_Ivory_White', 'teal': 'Dragon_Teal', 'deep': 'Dragon_DarkTeal', 'jade': 'Dragon_Emerald', 'belly': 'Dragon_Pearl_Gray', 'coal': 'Dragon_Charcoal', 'claw': 'Dragon_Claw', 'red': 'Dragon_Coral_Red', 'orange': 'Dragon_Orange', 'gold': 'Dragon_Eye_Gold', 'pink': 'Dragon_Ear_Inside', 'mouth': 'Dragon_Mouth', 'smoke': 'Dragon_Smoke_Ivory', 'pearl': 'Dragon_Smoke_Pearl'}
GLOW = {'gold': .35}
GRAD = {'fire': ('Dragon_Golden_Yellow', [(0, 'b02a22'), (.3, 'de4a2c'), (.62, 'f48a30'), (1, 'ffc648')], (.06, .06)),
        'horn': ('Dragon_Horn', [(0, '24242a'), (.45, '3a3234'), (.75, '7a4a34'), (1, 'c87440')], (0, 0)),
        'blaze': ('Dragon_FlameFX', [(0, 'fff0a0'), (.3, 'ffc83c'), (.65, 'ff7c2c'), (1, 'e03c28')], (1.6, .5)),
        'aqua': ('Dragon_Turquoise', [(0, 'c8fff0'), (.5, '4cdcc8'), (1, '1c94a0')], (1.2, .4))}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
exec(open(BL + r"\_Kit\shapes_kit.py", encoding="utf-8").read())
K = .0125


def P(dx, sx, gy):
    return V((dx * K, (sx - 880) * K, (690 - gy) * K))


def px(*rows):
    return [(x, h * K, w * K) for x, h, w in rows]


IVORY, TEAL, DEEP, BELLY, COAL, CLAW = tone('ivory', 0, 3, 1.9, 1.0, .25), tone('teal', 0, 3, 1.5, .9, .5), tone('deep', 0, 3, 1.4, 1.1, .3), tone('belly', 0, 3, 1.9, .9, .25), tone('coal', 0, 3, 1.3, 1.2, .3), tone('claw', 0, 3, 2.0, 1.0, .2)
RED, ORANGE = tone('red', 0, 3, 1.7, 1.0, .25), tone('orange', 0, 3, 1.8, 1.0, .25)
SIDES = ((-1, 'R'), (1, 'L'))
UP, F, X = V((0, 0, 1)), V((0, -1, 0)), V((1, 0, 0))
MID = P(0, 860, 418)
EMPTIES.append(('Anim_Corpo', MID, ROOT))


def slab(part, pts, th, w, *a, **k):
    """flame flat across X, wide in the side view"""
    lock(part, pts, w, th, *a, **k)


# ================================================================ body: two chains that leave from the middle
REAR = Curve([MID, P(0, 815, 448), P(0, 793, 490), P(0, 806, 531), P(0, 850, 552), P(2, 905, 543), P(6, 955, 530), P(24, 990, 552), P(42, 996, 582), P(38, 975, 609), P(8, 935, 622), P(-26, 895, 627)], (0, .5, -.86), 10)
RR = px((0, 27, 31), (.12, 28, 32), (.25, 28, 32), (.38, 25, 29), (.52, 21, 25), (.64, 18, 22), (.75, 14, 18), (.86, 10, 13), (.95, 7, 8), (1, 4, 4))
FRONT = Curve([MID, P(0, 898, 407), P(0, 942, 383), P(0, 968, 344), P(0, 969, 300), P(0, 945, 263), P(0, 902, 247), P(0, 846, 256)], (0, .5, -.86), 10)
FR = px((0, 27, 31), (.2, 28, 32), (.5, 29, 32), (.8, 28, 31), (1, 27, 30))
RN = ['Spine_%02d' % i for i in range(8, 17)] + ['Tail_01', 'Tail_02', 'Tail_03']
FN = ['Spine_%02d' % i for i in range(7, 0, -1)] + ['Neck_03', 'Neck_02', 'Neck_01']


def body(names, curve, rows, parent, belly=2):
    sk, out, n = Skin(curve, rows, .85), [], 12
    N = len(names)
    for j, nm in enumerate(names):
        a, b = j / N, (j + 1) / N
        q = Part(nm, 'Dragon_Body', curve.at(a)[0], parent)
        xs = [a - .30 / N, a, a + .33 / N, a + .67 / N, b, b + .16 / N]
        rr = []
        for k, x in enumerate(xs):
            h, w = sk.size(max(0, min(1, x)))
            s = (.80, .97, 1, 1, .985, .90)[k]
            rr.append((x, h * s, w * s))

        def scales(i, c, nn, sk=sk):
            r = R.random()
            return ('jade', R.choice((0, 0, 1, 1, 2))) if r < .30 else ('teal', R.choice((0, 1, 1, 2, 2, 3))) if r < .94 else ('orange', R.choice((1, 2)))
        tube(q, curve, rr, scales, n, .85)
        th = sk.size((a + b) / 2)[0]
        for m in range(belly):                               # ivory plates below, each one over the next
            x0, x1 = a + (b - a) * m / belly, a + (b - a) * (m + 1.12) / belly
            shell(q, sk, x0, min(1, x1), 128, 232, .035, .012, BELLY, 4, .055)
        shell(q, sk, a, min(1, b + .1 / N), -34, 34, .012, .045, DEEP, 4, .05)     # dark ridge under the flames
        out.append(q)
        parent = nm
    return out, sk


RP, RS = body(RN, REAR, RR, 'Anim_Corpo')
FP, FS = body(FN, FRONT, FR, 'Spine_08')
TT = Part('Tail_Tip', 'Dragon_Tail', REAR.at(.97)[0], 'Tail_03')

for names, curve, sk, way in ((RN, REAR, RS, 1), (FN, FRONT, FS, -1)):       # flames on the back, their tips towards the tail
    N = len(names)
    for j, nm in enumerate(names):
        x = (j + .5) / N
        c, t, u, s = curve.at(x)
        h, _ = sk.size(x)
        t = t * way
        g = h / (28 * K)
        if nm in ('Neck_01',):
            continue
        b = c + u * h * .86
        z = (.9 + .25 * (j % 3) / 2) * (.45 + .55 * g)
        q = PARTS[nm]
        slab(q, [b - t * 13 * K * g, b + u * 9 * K * z + t * 1 * K, b + u * 19 * K * z + t * 13 * K * z, b + u * 21 * K * z + t * 27 * K * z], 5 * K * g, 13 * K * g, 'fire', .05, 1, X, 6, ((0, .8), (.22, 1), (.48, .8), (.72, .5), (.9, .24), (1, .03)))
        slab(q, [b + t * 4 * K * g, b + u * 8 * K * z + t * 13 * K * g, b + u * 11 * K * z + t * 24 * K * z], 4 * K * g, 9 * K * g, 'fire', 0, .65, X, 5, ((0, .9), (.4, .9), (.75, .45), (1, .03)))
    for j, nm in enumerate(names):                           # small ornament of orange scales on each flank
        x = (j + .5) / N
        h, w = sk.size(x)
        if h < 11 * K:
            continue
        for sd in (-1, 1):
            for dx_, da, r in ((-.018, 80, 4), (.0, 70, 3.6), (.020, 78, 4), (.012, 97, 3.6), (-.012, 104, 4))[j % 2:]:
                p, nn, t = sk.at(min(1, max(0, x + dx_)), sd * da)
                g = h / (28 * K)
                flatdisc(PARTS[nm], p, nn, [(cos(a) * r * K * g, sin(a) * r * K * g) for a in [2 * pi * k / 6 for k in range(6)]], .018, .05, ORANGE)
for pts, w, v in ((((-22, 902, 627), (-46, 872, 632), (-66, 852, 622), (-90, 822, 613)), 13, (.35, 1)), (((-20, 908, 624), (-32, 886, 610), (-40, 876, 602), (-58, 864, 600)), 12, (.0, .75)), (((-14, 916, 622), (-20, 906, 606), (-26, 896, 598), (-40, 896, 593)), 10, (0, .6)),
                  (((-20, 910, 628), (-36, 892, 642), (-44, 880, 648), (-60, 866, 648)), 12, (.05, .8)), (((-14, 918, 628), (-22, 910, 644), (-30, 904, 652), (-44, 896, 654)), 10, (0, .6)), (((-8, 926, 626), (-12, 922, 612), (-14, 914, 603), (-22, 908, 602)), 8, (0, .5))):
    lock(TT, [P(*p) for p in pts], w * K, 5 * K, 'fire', max(.04, v[0]), v[1], (.55, -.83, 0), 6, ((0, .5), (.2, .95), (.42, 1), (.65, .7), (.85, .34), (1, .03)))
tube(TT, REAR, px((.93, 6, 7), (.98, 5.5, 6), (1.03, 1, 1)), DEEP, 8)

# ================================================================ head
HD = Part('Head', 'Dragon_Head', P(0, 840, 258), 'Neck_01')
tube(HD, Curve([P(0, 856, 258), P(0, 826, 258), P(0, 796, 268), P(0, 768, 286), P(0, 746, 298), P(0, 729, 304)], UP, 8), px((0, 26, 30), (.18, 32, 38), (.38, 31, 37), (.55, 21, 27), (.72, 13.5, 21), (.90, 12.5, 22), (1, 8, 17)), IVORY, 10, .75, .5)
for s in (-1, 1):
    rock(HD, P(s * 13, 737, 296), (9 * K, 10 * K, 9 * K), IVORY, 14, 2)
    flatdisc(HD, P(s * 11.5, 727.5, 299), V((s * .25, -1, .1)), [(cos(a) * 4 * K, sin(a) * 3.4 * K) for a in [2 * pi * k / 7 for k in range(7)]], .03, .06, ('coal', 0))
    for a, b, w in (((37, 832, 270), (46, 860, 262), 9), ((37, 826, 284), (46, 852, 284), 9), ((34, 820, 296), (42, 842, 302), 8), ((30, 836, 250), (40, 858, 244), 8)):
        feather(HD, P(s * a[0], *a[1:]), P(s * b[0], *b[1:]), w * K, 4 * K, (s, -.1, .1), IVORY)
    tube(HD, Curve([P(s * 11, 735, 314), P(s * 20, 743, 312), P(s * 23, 762, 306), P(s * 30, 790, 296), P(s * 35, 812, 285)], UP, 5), px((0, 2.6, 2.6), (.5, 3.4, 3.4), (1, 3, 3)), RED, 6)
    tube(HD, Curve([P(s * 34, 811, 285), P(s * 34, 815, 298)], F, 3), px((0, 3, 3), (1, 2.6, 2.6)), RED, 6)
    for x, y, d, l in ((736, 314, 16, 14), (750, 311, 20, 8), (772, 304, 23, 7), (784, 300, 26, 7)):
        spike(HD, P(s * d, x, y - 2), P(s * d, x + 3, y + l), 3.4 * K, 3.4 * K, F, CLAW, .05)
    E = Part('Ear_L' if s > 0 else 'Ear_R', 'Dragon_Head', P(s * 34, 830, 250), 'Head')
    a, b = P(s * 33, 826, 250), P(s * 62, 862, 224)
    feather(E, a, b, 13 * K, 5 * K, (s * .6, -1, .1), IVORY, shape=((0, .6), (.3, 1), (.6, .8), (.85, .4)))
    feather(E, a.lerp(b, .1) + V((s * .03, -.07, 0)), a.lerp(b, .82) + V((s * .02, -.045, 0)), 8 * K, 2.5 * K, (s * .6, -1, .1), tone('pink', 0, 3, 1.6, .9), shape=((0, .6), (.3, 1), (.6, .8), (.85, .4)))
tube(HD, Curve([P(-12, 735, 314), P(0, 733, 314), P(12, 735, 314)], UP, 3), px((0, 3, 3), (1, 3, 3)), RED, 6)
hull(HD, [P(s * d, x, g) for s in (-1, 1) for d, x, g in ((18, 735, 311), (28, 800, 292), (28, 812, 296), (18, 740, 315))], ('mouth', 1), 2)
EY, LD = Part('Eyes', 'Dragon_Head', HD.origin, 'Head'), Part('Eyelids', 'Dragon_Head', HD.origin, 'Head')
for s, side in SIDES:
    d = V((s * .74, -.66, .06)).normalized()
    c, _ = ray(HD, P(s * 28, 784, 270) + d * 2, -d)
    eye(EY, LD, c, d, (11.5 * K, 7 * K), s, .42, [(1.42, ('red', 1), 0, 0), (1.1, ('mouth', 0), 0, 0), (1, ('gold', 2), 0, 0), (1, ('gold', 3), -s * .02, .012, (4.6 * K, 4.4 * K)), (1, ('coal', 0), -s * .02, 0, (1.7 * K, 5.0 * K))], ('red', 2), back=.14)
    feather(HD, c + d * .05 + V((-s * .13, -.10, .02)), P(s * 44, 814, 240), 8 * K, 8 * K, (s * .5, -.6, .7), RED, bend=.10, shape=((0, .7), (.25, 1), (.55, .9), (.82, .5)))
    feather(HD, c + V((s * .16, .10, .06)), P(s * 47, 822, 252), 6 * K, 5 * K, (s, -.4, .3), ORANGE)
JW = Part('Jaw', 'Dragon_Head', P(0, 814, 294), 'Head')
tube(JW, Curve([P(0, 822, 296), P(0, 797, 319), P(0, 772, 337), P(0, 753, 347)], UP, 6), px((0, 9, 30), (.35, 10, 27), (.7, 9, 22), (.92, 8, 19), (1, 5, 15)), IVORY, 10, .8, .5)
gum = [(s * d, x, g) for s in (-1, 1) for d, x, g in ((26, 808, 299), (20, 778, 323), (16, 756, 337))]
hull(JW, [P(*q) for q in gum] + [P(q[0] * .9, q[1] + 4, q[2] + 6) for q in gum], ('mouth', 1), 2)
hull(JW, [P(s * d, x, g) for s in (-1, 1) for d, x, g in ((9, 802, 299), (10, 780, 314), (6, 764, 327), (9, 804, 304), (10, 782, 321), (6, 766, 333))], ('mouth', 3), 3)
for s in (-1, 1):
    tube(JW, Curve([P(0, 750, 340), P(s * 14, 752, 339), P(s * 21, 772, 327), P(s * 27, 797, 309), P(s * 31, 813, 296)], UP, 5), px((0, 3.2, 3.2), (.5, 3.4, 3.4), (1, 2.6, 2.6)), RED, 6)
    for x, y, d, l in ((755, 338, 15, 15), (768, 330, 20, 8), (784, 319, 24, 7), (798, 309, 27, 6)):
        spike(JW, P(s * d, x, y + 2), P(s * d, x - 2, y - l), 3.4 * K, 3.4 * K, F, CLAW, -.05)
BR = Part('Beard', 'Dragon_Beard', P(0, 766, 345), 'Jaw')
for d, a, b, c_, w in ((0, (764, 345), (766, 362), (776, 384), 9), (9, (764, 344), (765, 358), (770, 373), 7), (-9, (764, 344), (765, 358), (770, 373), 7), (16, (772, 340), (776, 352), (784, 362), 7), (-16, (772, 340), (776, 352), (784, 362), 7), (22, (788, 328), (795, 341), (806, 346), 7), (-22, (788, 328), (795, 341), (806, 346), 7)):
    lock(BR, [P(d, *a), P(d * 1.1, *b), P(d * 1.15, *c_)], w * K, w * .7 * K, IVORY, up=F, n=6, shape=((0, .7), (.3, 1), (.6, .75), (.85, .35), (1, .03)))
# whiskers
WL = (17, 748, 302), (33, 762, 306), (54, 782, 322), (80, 806, 326), (93, 826, 310), (104, 846, 291), (114, 860, 299)
for s, side in SIDES:
    chain(['Whisker_%s_01' % side, 'Whisker_%s_02' % side], 'Dragon_Head', Curve([P(s * a, b, g) for a, b, g in WL], UP, 6), px((0, 4, 4), (.4, 3.5, 3.5), (.8, 2.7, 2.7), (1, .5, .5)), (0, .5, 1), IVORY, 'Head', 6, steps=6)
    # horns: thick rings, each one narrower than the last
    H = Part('Horn_' + side, 'Dragon_Head', P(s * 24, 824, 234), 'Head')
    hc = Curve([P(s * 22, 822, 238), P(s * 28, 836, 214), P(s * 37, 857, 197), P(s * 47, 878, 184), P(s * 54, 891, 170), P(s * 57, 897, 146)], (0, -.7, .7), 8)
    rows, vals = [], []
    for i in range(8):
        r = 14.5 - 1.45 * i
        rows += [(i / 8 + .004, r * K, r * K), ((i + 1) / 8, (r - 2.2) * K, (r - 2.2) * K)]
        vals += [max(.04, i / 8), max(.04, i / 8 + .06)]
    tube(H, hc, rows + [(1.03, 1.5 * K, 1.5 * K)], rows_grad('horn', vals + [1], 8), 8)
# flaming mane round the neck and the crest
MA = {s: Part('Mane_' + side, 'Dragon_Mane', P(s * 32, 846, 272), 'Head') for s, side in SIDES}
for s, _ in SIDES:
    for a, m, b, w in (((30, 838, 246), (50, 862, 238), (66, 888, 211), 13), ((34, 842, 260), (56, 872, 262), (76, 896, 247), 14), ((34, 842, 274), (54, 868, 284), (70, 892, 279), 13), ((30, 836, 288), (46, 854, 300), (56, 872, 306), 11), ((24, 846, 236), (38, 868, 226), (48, 886, 206), 11), ((28, 850, 288), (40, 868, 296), (48, 884, 292), 9)):
        lock(MA[s], [P(s * a[0], *a[1:]), P(s * m[0], *m[1:]), P(s * b[0], *b[1:])], w * K, 5.5 * K, 'fire', .06, 1, (s, -.45, .1), 6, ((0, .7), (.25, 1), (.52, .85), (.78, .45), (1, .03)))
CR = Part('Mane_Crest', 'Dragon_Mane', P(0, 812, 234), 'Head')
for a, m, b, w, v in (((798, 244), (802, 222), (818, 202), 11, .5), ((818, 234), (826, 214), (842, 196), 12, .8), ((838, 232), (856, 218), (880, 203), 12, .6)):
    slab(CR, [P(0, *a), P(0, *m), P(0, *b)], 5.5 * K, w * K, 'fire', .06, v, X, 6, ((0, .9), (.3, 1), (.6, .7), (.85, .34), (1, .03)))
for s in (-1, 1):
    slab(CR, [P(s * 8, 802, 240), P(s * 10, 808, 226), P(s * 11, 820, 214)], 4 * K, 8 * K, 'fire', .06, .4, X, 5, ((0, .9), (.3, 1), (.6, .7), (.85, .34), (1, .03)))

# ================================================================ four short limbs
FIN = ((0, .85), (.3, 1), (.6, .7), (.85, .34), (1, .03))


def hand(part, c, fwd, s, k=1.):
    """dark paw with three long fingers in front and one behind, ivory claws"""
    fwd = V(fwd).normalized()
    sd = V((s, 0, 0))
    sd = (sd - fwd * sd.dot(fwd)).normalized()
    dn = V((0, 0, -1))
    rock(part, c, (15 * K * k, 14 * K * k, 10 * K * k), COAL, 16, 5)
    for q in (-1, 0, 1):
        o = c + sd * q * 10 * K * k + fwd * 7 * K * k
        d = (fwd + sd * q * .30).normalized()
        a, b, e = o + d * 13 * K * k + dn * -3 * K * k, o + d * 23 * K * k + dn * 8 * K * k, o + d * 25 * K * k + dn * 24 * K * k
        tube(part, Curve([o, a, b], UP, 4), px((0, 7 * k, 6.5 * k), (.5, 7.5 * k, 6.5 * k), (1, 6 * k, 5.5 * k)), COAL, 7)
        claw(part, b - dn * 2 * K, e, 5 * K * k, CLAW, .12, d)
    o = c - fwd * 8 * K * k
    b = o - fwd * 6 * K * k + dn * 12 * K * k
    tube(part, Curve([o, o - fwd * 6 * K * k + dn * 5 * K, b], UP, 4), px((0, 6.5 * k, 6.5 * k), (1, 5 * k, 5 * k)), COAL, 7)
    claw(part, b - dn * 2 * K, b + dn * 14 * K * k + fwd * 4 * K * k, 4.5 * K * k, CLAW, .1, -fwd)


for s, side in SIDES:
    A, B, C = P(s * 27, 884, 408), P(s * 60, 898, 446), P(s * 72, 858, 453)
    U = Part('FrontLimb_' + side, 'Dragon_Limbs', A, 'Spine_07')
    seg(U, A, B, px((0, 21, 15), (.4, 19, 15), (.8, 15, 13), (1, 12, 11)), lambda i, c, n: ('teal', R.choice((1, 1, 2, 3))) if R.random() < .7 else ('jade', R.choice((0, 1))), n=9)
    for a, m, m2, b, w in (((40, 868, 424), (47, 870, 398), (52, 890, 390), (54, 905, 370), 15), ((42, 880, 414), (50, 892, 404), (54, 908, 408), (56, 922, 400), 11), ((40, 866, 410), (46, 872, 394), (48, 880, 386), (50, 884, 376), 10), ((44, 874, 420), (52, 884, 410), (55, 892, 412), (56, 892, 422), 7)):
        slab(U, [P(s * q[0], *q[1:]) for q in (a, m, m2, b)], 6 * K, w * K, 'fire', .1, 1, X, 6, FIN)
    L = Part('FrontForearm_' + side, 'Dragon_Limbs', B, U.name)
    ball(L, B, (13 * K,) * 3, TEAL, 9, 6)
    seg(L, B, C, px((0, 12, 12), (.4, 12, 12), (.8, 10, 11), (1, 9, 10)), COAL, n=8)
    slab(L, [P(s * 61, 894, 456), P(s * 64, 914, 462), P(s * 66, 934, 450)], 5 * K, 10 * K, 'fire', .1, 1, X, 6, FIN)
    H = Part('FrontClaw_' + side, 'Dragon_Limbs', C, L.name)
    hand(H, C, (s * .10, -1, .05), s, 1.0)
    A, B, C = P(s * 26, 806, 500), P(s * 52, 822, 516), P(s * 60, 806, 546)
    U = Part('RearLimb_' + side, 'Dragon_Limbs', A, 'Spine_10')
    seg(U, A, B, px((0, 21, 17), (.5, 21, 17), (1, 14, 13)), COAL, n=9)
    L = Part('RearShin_' + side, 'Dragon_Limbs', B, U.name)
    ball(L, B, (13.5 * K,) * 3, COAL, 9, 6)
    seg(L, B, C, px((0, 12, 13), (.6, 11, 11), (1, 9, 10)), COAL, n=8)
    H = Part('RearClaw_' + side, 'Dragon_Limbs', C, L.name)
    hand(H, C, (s * .16, -1, 0), s, .92)

# ================================================================ clouds and flames that float around it, apart from the body
HIDE = ['Eyelids']


def fx(name, group='FlameFX', at=(0, 0, 0)):
    HIDE.append(name)
    return Part(name, group, V(at), ROOT)


for j in range(5):                                           # stylized cloud: big lumps in front, a tail that trails along +Y
    q = fx('Smoke_Cloud_%02d' % (j + 1), 'SmokeFX')
    col = tone('smoke' if j % 2 == 0 else 'pearl', 0, 3, 2.0, 1.0, .2)
    rs = random.Random(j + 3)
    for c, r in (((0, -.10, .10), .32), ((0, -.42, -.04), .25), ((.05, .24, -.02), .25), ((-.05, .50, .06), .17), ((0, -.16, -.12), .28)):
        ball(q, V(c) + V((rs.uniform(-.06, .06), 0, rs.uniform(-.04, .04))), (r * .80, r * 1.1, r * .88), col, 8, 6)
    lock(q, [V((0, .40, -.04)), V((0, .80, -.12)), V((0, 1.15, -.02)), V((0, 1.5, -.10))], .13, .10, col, up=UP, n=6, shape=((0, .9), (.4, .9), (.75, .5), (1, .05)))
    for s in (-1, 1):
        torus(q, V((s * .24, -.12, .08)), X, .13, .03, ('smoke' if j % 2 else 'pearl', 0), 10, 4)
for j in range(12):
    q = fx('Energy_Ribbon_%02d' % (j + 1))
    z = (-1) ** j
    lock(q, [V((0, -.45, 0)), V((.05 * z, -.10, .13)), V((-.06 * z, .28, -.05)), V((.06 * z, .75, .14))], .07, .15, 'aqua' if j % 4 == 3 else 'blaze', .1, 1, (1, 0, .2), 5, ((0, .2), (.25, 1), (.5, .8), (.78, .4), (1, .02)))
q = fx('Impact_Flash')
for k in range(14):
    a = 2 * pi * k / 14
    o = V((cos(a), .35 * (k % 2) - .15, sin(a))).normalized()
    side_v = V((-sin(a), 0, cos(a)))
    L = 1.7 if k % 2 else 1.15
    lock(q, [o * .12, o * L * .45 + side_v * .12, o * L * .75 - side_v * .05, o * L + side_v * .16], .17, .10, 'blaze', .05, 1, (0, 1, 0), 6, ((0, .5), (.25, 1), (.55, .8), (.8, .4), (1, .02)))
ball(q, V((0, 0, 0)), (.42, .36, .42), ('blaze', Same(.05)), 9, 6)
q = fx('Impact_Ring')
torus(q, V((0, 0, 0)), F, 1.2, .07, ('blaze', Same(.35)), 22, 4, .04)
torus(q, V((0, .05, 0)), F, .92, .04, ('aqua', Same(.4)), 20, 4, .03)
for j in range(6):
    ball(fx('Impact_Smoke_%02d' % (j + 1), 'SmokeFX'), V((0, 0, 0)), (.30, .30, .27), tone('smoke', 0, 3, 2.1, .9, .2), 8, 6)
for j in range(10):
    crystal(fx('Teal_Spark_%02d' % (j + 1)), V((0, 0, .14)), V((0, 0, -.14)), .06, 'aqua', F)
result = build(HIDE)