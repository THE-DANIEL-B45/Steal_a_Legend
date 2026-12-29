"""Builds the Phoenix, the fire bird. 1 unit = 1 stud, faces -Y, +X is the right side of the front view.
P(fx, sx, gy): pixels of the reference: fx across the FRONT view, sx across the SIDE view (front to back), gy down.
Each wing has four joints, so it can fold; each tail plume has three. The feathers are flames: long gold ones, then red, then wine near the bone."""
import os
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = BL + r"\_Region3\Fenix", 'Phoenix', 'PX_', 'Phoenix_Root'
PAL = {
    'crim':  ('5a0a14', '86101a', 'b01a1c', 'd42c20'),
    'red':   ('a3141a', 'cf221a', 'e93a1c', 'ff5a26'),
    'gold':  ('c4780e', 'e89c14', 'ffbe22', 'ffdc50'),
    'claw':  ('6b4326', '8f6238', 'b88a56', 'dcb684'),
    'eye':   ('0c7a34', '1fc95a', '5cff8e', 'f2fff4'),
    'dark':  ('14060a', '200a10', '2e0f16', '441820'),
}
MATERIAL = {'crim': 'PX_Crimson_Body', 'red': 'PX_Red_Head', 'gold': 'PX_Yellow_Beak_And_Feet', 'claw': 'PX_Talons', 'eye': 'PX_Emerald_Eyes', 'dark': 'PX_Eye_Contours'}
GLOW = {'crim': .12, 'red': .25, 'gold': .25, 'eye': .7}
GRAD = {'wine':  ('PX_Wing_Wine', [(0, '3a0612'), (.5, '6d0b1b'), (1, 'a8131c')], (.2, 2.6)),
        'fire':  ('PX_Wing_Red', [(0, '9c1018'), (.45, 'd8201a'), (.8, 'f8481a'), (1, 'ff8420')], (0, 1.9)),
        'blaze': ('PX_Wing_Gold', [(0, 'e0300f'), (.35, 'ff7210'), (.65, 'ffa818'), (1, 'ffe640')], (-.4, 1.5)),
        'white': ('PX_White_Hot_Belly', [(0, 'f6b26a'), (.35, 'ffdcae'), (1, 'fff6e4')], (-.4, 2.6)),
        'plume': ('PX_Tail_Flames', [(0, 'ffb020'), (.18, 'f2501a'), (.42, 'c81a1c'), (.68, 'e6341a'), (.86, 'ff8a18'), (1, 'ffe23c')], (-.2, 1.7)),
        'smoke': ('PX_Red_Smoke', [(0, '7c0f1e'), (.5, 'd2261f'), (1, 'ff7a30')], (-.2, 1.6))}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
exec(open(BL + r"\_Kit\shapes_kit.py", encoding="utf-8").read())
K = .021
S = lambda gy: (935 - gy) * K


def P(fx, sx, gy):
    return V(((fx - 243) * K, (sx - 640) * K, S(gy)))


def px(*rows):
    return [(x, h * K, w * K) for x, h, w in rows]


EMPTIES.append(('Anim_Corpo', P(243, 650, 800), ROOT))
CRIM, RED, GOLD = tone('crim'), tone('red', 0, 3, 1.5, 1.1), tone('gold', 0, 3, 1.6, 1.1)

# ================================================================ torso
TC = Curve([P(243, 588, 762), P(243, 615, 790), P(243, 655, 812), P(243, 712, 822), P(243, 738, 822)])
TR = px((0, 17, 17), (.16, 33, 28), (.38, 40, 34), (.6, 34, 31), (.82, 19, 19), (1, 7, 8))
TO = Part('Torso', 'Body', P(243, 650, 800), 'Anim_Corpo')
tube(TO, TC, TR, lambda i, c, n: ('white', Same(.55 + .3 * n.z)) if i < 60 and 4 <= i % 12 <= 7 else CRIM(i, c, n), 12)
SK = Skin(TC, TR)
BF = Part('Body_Flames', 'Body', TO.origin, 'Torso')
plates(BF, SK, [q for q in grid((.02, .16, .30, .44, .58, .72, .86), 36, 0, 360) if 0 <= abs((q[1] + 180) % 360 - 180) < 118], lambda x, a: (34 - 6 * x) * K, lambda x, a: (13 - 5 * x) * K, .05,
       spots(lambda x, a: ('fire', .0 + .12 * (abs((a + 180) % 360 - 180) > 80), .72 + .30 * (abs((a + 180) % 360 - 180) > 70))), .12, .04)
WB = Part('White_Belly_Feathers', 'Body', TO.origin, 'Torso')
plates(WB, SK, [(x, 180 + a) for j, x in enumerate((.72, .60, .48, .36, .25, .14, .03)) for a in ((-56, -28, 0, 28, 56) if j % 2 else (-42, -14, 14, 42))], lambda x, a: 30 * K, lambda x, a: 13 * K, .06, ('white', .0, 1.), .30, -.01)

# ================================================================ neck
NC = Curve([P(243, 612, 786), P(243, 588, 760), P(243, 577, 735), P(243, 570, 712)], (0, 1, .2))
NR = px((0, 20, 21), (.35, 16, 17), (.7, 13, 14), (1, 12, 13))
NK = Part('Neck', 'Body', P(243, 604, 776), 'Torso')
tube(NK, NC, NR, lambda i, c, n: ('white', Same(.6 + .3 * n.z)) if i < 30 and 4 <= i % 10 <= 5 else CRIM(i, c, n), 10)
NS = Skin(NC, NR)
plates(NK, NS, [q for q in grid((.98, .82, .64, .46, .28), 40, 0, 360) if abs((q[1] + 180) % 360 - 180) < 125], 26 * K, 9 * K, .04, ('fire', 0, .85), .22, .03, -1)
plates(NK, NS, [(x, 180 + a) for x in (.22, .42, .62, .82) for a in (-34, 0, 34)], 27 * K, 10 * K, .045, ('white', .1, 1.), .28, -.01, -1)

# ================================================================ head
HD = Part('Head', 'Head', P(243, 574, 716), 'Neck')
HC = Curve([P(243, 592, 706), P(243, 572, 703), P(243, 552, 707), P(243, 533, 717)], (0, 0, 1))
tube(HD, HC, px((0, 9, 9), (.2, 20, 19), (.48, 22, 23), (.74, 17, 19), (1, 9, 9)), RED, 12)
for s in (-1, 1):                                           # cheek flames that run into the ruff
    for (a, b, w) in (((13, 560, 716), (22, 598, 738), 8), ((15, 566, 706), (26, 610, 716), 8), ((9, 562, 724), (15, 590, 752), 8), ((12, 575, 698), (19, 618, 694), 7)):
        feather(HD, P(243 + s * a[0], a[1], a[2]), P(243 + s * b[0], b[1], b[2]), w * K, .05, V((s, 0, .1)), 'blaze', -.25, .95, .08)
CR = Part('Flame_Crest', 'Head', P(243, 566, 690), 'Head')
for fx, sx, gy, tx, ty, tz, w in ((0, 556, 692, 0, 578, 640, 8.5), (-7, 564, 690, -14, 604, 648, 8), (7, 564, 690, 14, 604, 648, 8), (0, 572, 688, 0, 624, 658, 8), (-9, 572, 694, -22, 622, 676, 7), (9, 572, 694, 22, 622, 676, 7), (-4, 552, 696, -8, 556, 662, 6), (4, 552, 696, 8, 556, 662, 6)):
    a, b = P(243 + fx, sx, gy + 4), P(243 + tx, ty, tz)
    feather(CR, a, b, w * 1.15 * K, .055, V((.9 if tx >= 0 else -.9, -.8, .3)), 'fire' if w > 6 else 'blaze', .1, 1.25 if w > 7.5 else 1., -.06, -.12 if tx >= 0 else .12, .12)
BU = Part('Beak_Upper', 'Head', P(243, 542, 716), 'Head')
tube(BU, Curve([P(243, 549, 713), P(243, 534, 713), P(243, 523, 721), P(243, 519, 737)], (0, 0, 1)), px((0, 10, 11), (.3, 9.5, 9), (.62, 7, 5.6), (.86, 3.4, 2.6), (1, .5, .5)), GOLD, 8)
BD = Part('Beak_Lower', 'Head', P(243, 548, 724), 'Head')
tube(BD, Curve([P(243, 550, 725), P(243, 538, 729), P(243, 526, 736)], (0, 0, 1)), px((0, 5.5, 9), (.5, 4.5, 6.4), (1, .6, .8)), tone('gold', 0, 2, 1.0, 1.1), 7)
MO = Part('Mouth', 'Head', BU.origin, 'Head')
tube(MO, Curve([P(243, 556, 720), P(243, 540, 722), P(243, 530, 727)], (0, 0, 1)), px((0, 5, 8), (.6, 3.4, 5.4), (1, .6, .8)), ('dark', 1), 6)
EC, EY, LD = Part('Eye_Contours', 'Eyes', HD.origin, 'Head'), Part('Eyes', 'Eyes', HD.origin, 'Head'), Part('Eyelids', 'Eyes', P(243, 552, 706), 'Head')
for s in (-1, 1):
    c, _ = ray(HD, P(243 + s * 80, 549, 707), (-s, 0, 0))
    d = V((s * .80, -.60, .12)).normalized()
    al = lambda q: almond(8.6 * K * q, 6.0 * K * q, .20, 12, .1, -s)
    flatdisc(EC, c, d, al(1.40), .015, .12, ('dark', 1))
    out = V((0, 0, 1)).cross(d) * -s                        # towards the back of the head
    out = out if out.y > 0 else -out
    feather(EC, c + out * 7 * K + d * .02, c + out * 25 * K + V((0, 0, 7 * K)) - d * .20, 5.0 * K, .04, d, tone('dark', 1, 2))
    feather(EC, c - out * 8 * K + d * .02, c - out * 17 * K - V((0, 0, 7 * K)) - d * .06, 3.4 * K, .03, d, tone('dark', 1, 2))
    flatdisc(EY, c, d, al(1.0), .035, .10, ('eye', 1))
    flatdisc(EY, c - d * .0, d, circle(-s * .01, 0, 4.4 * K, 5.0 * K, 9), .050, .05, ('eye', 2))
    flatdisc(EY, c, d, circle(0, 0, 1.7 * K, 4.2 * K, 8), .060, .05, ('dark', 0))
    flatdisc(EY, c, d, circle(-2.8 * K, 2.4 * K, 1.5 * K, 1.5 * K, 6), .068, .04, ('eye', 3))
    flatdisc(LD, c, d, al(1.12), .085, .02, tone('red', 1, 3, 1.8))
    feather(EC, c + V((0, 0, 8.6 * K)) - out * 11 * K, c + V((0, 0, 14 * K)) + out * 17 * K, 3.6 * K, .06, d, 'blaze', .5, 1., .10)

# ================================================================ wings
SWEEP = .55
PLANE = {s: V((SWEEP * s, -1, 0)).normalized() for s in (-1, 1)}


def W(s, fx, gy, lift=0.):
    d = fx - 268
    return V((s * (fx - 243) * K, (634 - 640 + d * SWEEP) * K, S(gy))) + PLANE[s] * lift


SH, EL, WR, HT = (264, 772), (320, 742), (372, 697), (396, 668)
RANKS = [  # joint, root on the bone, tip of the long flame, half width
    ('Hand', (394, 672), (408, 640), 12), ('Hand', (390, 676), (440, 636), 14), ('Hand', (386, 682), (470, 664), 15), ('Hand', (381, 690), (474, 698), 15),
    ('Hand_Low', (374, 698), (466, 732), 15), ('Hand_Low', (366, 704), (450, 764), 15), ('Hand_Low', (358, 710), (428, 790), 15),
    ('Forearm', (350, 718), (400, 808), 15), ('Forearm', (338, 727), (371, 818), 15), ('Forearm', (326, 736), (342, 824), 15),
    ('Arm', (310, 746), (315, 828), 14), ('Arm', (294, 755), (290, 822), 13)]
for s, side in ((-1, 'Right'), (1, 'Left')):
    n = PLANE[s]
    o = {'Arm': SH, 'Forearm': EL, 'Hand': WR, 'Hand_Low': (366, 704)}
    par = {'Arm': 'Torso', 'Forearm': 'Wing_%s_Arm' % side, 'Hand': 'Wing_%s_Forearm' % side, 'Hand_Low': 'Wing_%s_Forearm' % side}
    J = {k: Part('Wing_%s_%s' % (side, k), 'Wings', W(s, *o[k]), par[k]) for k in ('Arm', 'Forearm', 'Hand', 'Hand_Low')}
    q = lambda a, b, k: (a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k)
    for i, (j, r, t, w) in enumerate(RANKS):
        up = i < 4
        feather(J[j], W(s, *r), W(s, *t), w * K, .035, n, 'blaze', .02, 1.02, .03, (.07 if i < 5 else -.05) * -s, .16)
        nxt = RANKS[min(i + 1, len(RANKS) - 1)]
        tm = q(t, nxt[2], .5) if nxt[0] == j else q(t, RANKS[i - 1][2], .15)
        rm = q(r, nxt[1], .4) if nxt[0] == j else r
        for f in (1, -1):
            feather(J[j], W(s, *rm, f * .05), W(s, *q(rm, tm, .80), f * .055), w * .92 * K, .035, n, 'fire', .05, 1.0, 0, (.05 if up else -.04) * -s, .12)
            feather(J[j], W(s, *r, f * .10), W(s, *q(r, t, .60), f * .105), w * .84 * K, .038, n, 'wine' if i % 3 else 'fire', .25 if i % 3 else 0, 1.05 if i % 3 else .45, 0, 0, .08)
            feather(J[j], W(s, *q(r, t, -.10), f * .15), W(s, *q(r, t, .34), f * .14), w * .72 * K, .04, n, 'fire' if i % 2 else 'wine', .1, .75, 0, 0, 0)
    for k, a, b, r0, r1 in (('Arm', (246, 782), EL, 13, 10.5), ('Forearm', EL, WR, 10.5, 8.5), ('Hand', WR, HT, 8.5, 3)):
        c = Curve([W(s, *a), W(s, *q(a, b, .5)) + V((0, 0, .05)), W(s, *b)], (0, 0, 1))
        tube(J[k], c, px((0, r0, r0), (.5, (r0 + r1) * .52, (r0 + r1) * .5), (1.04, r1, r1)), CRIM, 8)
    for k, a, b, w in (('Arm', (276, 764), (306, 738), 8), ('Arm', (296, 754), (330, 720), 8), ('Forearm', (326, 736), (352, 698), 8), ('Forearm', (346, 718), (374, 672), 8), ('Hand', (368, 698), (392, 648), 8), ('Hand', (382, 682), (412, 630), 7)):
        feather(J[k], W(s, *a), W(s, *b), w * K, .09, n, 'fire', .1, 1.15 if k == 'Hand' else .9, 0, .08 * s, .1)
    for i in range(5):                                      # small flames over the arm, in front and behind
        for f in (1, -1):
            a = q((252, 778), EL, i / 5)
            feather(J['Arm'], W(s, *a, f * .2), W(s, a[0] + 26, a[1] + 8, f * .22), 11 * K, .05, n, 'fire', .05, .85, 0, 0, .08)
    for i, (dx, dy) in enumerate(((0, 0), (10, 10), (-8, 14))):  # shoulder flames
        feather(TO, W(s, 262 + dx, 768 + dy, -.1) + V((s * .12, -.12, 0)), W(s, 288 + dx, 794 + dy) + V((s * .05, .5, 0)), 10 * K, .06, V((s, -.3, .3)), 'fire', .1, .95)

# ================================================================ legs
for s, side in ((-1, 'Right'), (1, 'Left')):
    H, KN, AN, FT = P(243 + s * 17, 658, 828), P(243 + s * 23, 646, 868), P(243 + s * 23, 676, 896), P(243 + s * 23, 658, 926)
    TH = Part('%s_Thigh' % side, 'Legs', H, 'Torso')
    c = Curve([H + V((0, 0, .2)), H.lerp(KN, .5) + V((s * .05, .02, 0)), KN + (KN - H) * .1], (0, -1, 0))
    r = px((0, 15, 13), (.3, 18, 15), (.7, 13, 11.5), (1, 8, 8))
    tube(TH, c, r, CRIM, 9)
    plates(TH, Skin(c, r), [q for q in grid((.05, .3, .55), 60, 0, 360)], 24 * K, 9 * K, .045, ('fire', .0, .95), .16, .03)
    SHK = Part('%s_Shank' % side, 'Legs', KN, TH.name)
    tube(SHK, Curve([KN + V((0, .0, .10)), KN.lerp(AN, .5), AN], (0, -1, 0)), px((0, 8, 8), (.4, 7.5, 7), (1, 6, 6)), GOLD, 7)
    for a in (-40, 40):
        feather(SHK, KN + V((s * .02, 0, .06)), KN.lerp(AN, .75) + V((sin(rad(a)) * .15, .12, 0)), 6 * K, .05, V((sin(rad(a)), -.6, .2)), 'blaze', .1, .9)
    TA = Part('%s_Tarsus' % side, 'Legs', AN, SHK.name)
    rock(TA, AN, (7.5 * K,) * 3, GOLD, 12, 3)
    tube(TA, Curve([AN, AN.lerp(FT, .5) + V((0, -.02, 0)), FT], (0, -1, 0)), px((0, 6.5, 6), (.5, 5.4, 5), (1, 6, 6)), GOLD, 7)
    F = Part('%s_Foot' % side, 'Legs', FT, TA.name)
    rock(F, FT + V((0, 0, .0)), (8.5 * K, 8.5 * K, 7 * K), GOLD, 12, 5)
    for ang, L in ((-34, 21), (0, 24), (34, 21), (180, 15)):
        d = V((sin(rad(ang)), -cos(rad(ang)), 0))
        a, z = FT + d * 4 * K, S(935)
        m, e = a + d * L * .5 * K, a + d * L * K
        tube(F, Curve([a, V((m.x, m.y, z + 6.8 * K)), V((e.x, e.y, z + 3.9 * K))], (0, 0, 1)), px((0, 4.6, 4.8), (.5, 5.2, 4.8), (.8, 3.9, 4), (1, 3.6, 3.7)), GOLD, 6)
        tip = e + d * 10 * K
        claw(F, V((e.x, e.y, z + 3.9 * K)) - d * 2 * K, V((tip.x, tip.y, z + .01)), 3.6 * K, tone('claw', 0, 3, 1.6), .22)

# ================================================================ three tail plumes
for i, (name, pts, tilt) in enumerate((('Tail_Plume_01', ((236, 722, 820), (226, 790, 818), (208, 880, 838), (192, 962, 884), (184, 1012, 872)), -38),
                                       ('Tail_Plume_02', ((243, 726, 816), (243, 800, 794), (243, 890, 800), (243, 985, 836), (243, 1072, 806)), 52),
                                       ('Tail_Plume_03', ((250, 722, 820), (262, 786, 806), (284, 868, 796), (306, 946, 806), (318, 1006, 772)), 42))):
    up = V((sin(rad(tilt)), 0, cos(rad(tilt))))
    c = Curve([P(*q) for q in pts], up)
    wd = lambda x: float(np.interp(x, (0, .12, .35, .6, .8, .92, 1), (6, 11, 15, 20, 19, 11, .5))) * K
    par = 'Torso'
    for j, (x0, x1) in enumerate(((0, .34), (.34, .68), (.68, 1))):
        p = Part('%s_%s' % (name, ('Base', 'Middle', 'Tip')[j]), 'Tail', c.at(x0)[0], par)
        xs = [x0 - .03 * (j > 0)] + [x0 + (x1 - x0) * k / 5 for k in range(6)]
        tube(p, c, [(x, wd(x) * (.96 if k == 0 else 1), wd(x) * .30 + .02) for k, x in enumerate(xs)], rows_grad('plume', [x for x in xs], 6), 6)
        for k in range(2 if j < 2 else 3):                      # flame tongues on both edges
            x = x0 + (x1 - x0) * (k + .5) / (2 if j < 2 else 3.4)
            q, t, u, sd = c.at(x)
            for e in (-1, 1):
                L = (52 + 26 * x + 8 * (k % 2)) * K
                feather(p, q + u * e * wd(x) * .35, q + u * e * (wd(x) + (7 + 6 * x) * K) + t * L, (10 + 5 * x) * K, .05, sd, 'blaze', -.05 + .25 * x, 1.0, 0, 0, .1)
        par = p.name

# ================================================================ fire effects
FB = Part('Fire_Breath', 'Fire_Breath', P(243, 522, 736), 'Head')
for a, b, c, w in (((0, 0, 0), (0, -16, -10), (2, -34, 2), 5.4), ((1, -20, -4), (4, -38, -16), (-2, -40, -32), 4.6), ((-1, -18, 0), (-4, -34, 14), (2, -30, 30), 5)):
    o = P(243, 518, 737)
    q = [o + V(v) * K for v in (a, b, c)]
    q.append(q[2] + V((0, 10, 14 if c[2] > 0 else -10)) * K)
    cu = Curve(q, (1, 0, 0))
    tube(FB, cu, [(x, w * K * r, w * K * r * .8) for x, r in ((0, .25), (.15, .7), (.3, 1), (.45, .85), (.6, 1), (.8, .6), (1, .05))], rows_grad('smoke', (1, .85, .7, .55, .45, .35, .25), 6), 6)
HIDE = ['Eyelids']
for j in range(8):
    p = Part('Breath_%02d' % (j + 1), 'Fire_Breath', V((0, 0, .3)), ROOT)
    if j % 3 == 2:
        drop(p, .10, 'blaze', .9, 2.4)
    else:
        o, q = p.origin, random.Random(j)
        rock(p, o, (.13, .13, .11), lambda i, c, n: ('smoke', Same(.45 + .4 * n.z)), 12, j)
        flame(p, o, (0, .2, 1), .34, .08, 'smoke', .7, .1, (1, 0, 0), .35)
    HIDE.append(p.name)
BC = Part('Burst_Core', 'Attack_Burst', V((0, 0, .5)), ROOT)
for i in range(20):                                         # a star of flames that opens forward
    z = 1 - 1.5 * (i + .5) / 20
    a = i * 2.39996
    q = math.sqrt(max(0, 1 - z * z))
    d = V((cos(a) * q, -z, sin(a) * q))
    feather(BC, BC.origin, BC.origin + d * R.uniform(.75, 1.45), R.uniform(.13, .24), .10, d.orthogonal(), 'blaze', 1., R.uniform(.1, .5), 0, R.choice((-.14, .14)), .25)
rock(BC, BC.origin, (.42, .42, .42), lambda i, c, n: ('blaze', Same(1)), 16, 3)
BO = Part('Burst_Outer', 'Attack_Burst', V((0, 0, .5)), ROOT)
for i in range(16):
    a = 2 * pi * (i + R.uniform(-.3, .3)) / 16
    d = V((cos(a), -.2 - R.uniform(0, .9), sin(a))).normalized()
    feather(BO, BO.origin + d * .25, BO.origin + d * R.uniform(.8, 1.3), R.uniform(.10, .19), .08, V((0, 1, 0)), 'smoke' if i % 3 == 0 else 'fire', .95, .1, .05, R.choice((-.16, .16)), .25)
HIDE += ['Burst_Core', 'Burst_Outer']
for j in range(14):
    p = Part('Ember_%02d' % (j + 1), 'Embers', V((0, 0, .2)), ROOT)
    drop(p, .055 + .02 * (j % 3), 'blaze', (1, .8, .55)[j % 3], 2.2)
    HIDE.append(p.name)
for j in range(12):
    p = Part('Trail_%02d' % (j + 1), 'Fire_Trail', V((0, 0, .3)), ROOT)
    flame(p, p.origin - V((0, 0, .15)), (0, 0, 1), 1.0, .17, 'blaze' if j % 3 else 'fire', 1.0, .1, (1, 0, 0), .16)
    HIDE.append(p.name)
result = build(HIDE)
