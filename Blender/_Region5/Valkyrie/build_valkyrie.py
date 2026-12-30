"""Builds the Valkyrie: a Roblox figure with a horned iron helmet, two blonde braids, black feathered wings, leather and a battle axe.
1 unit = 1 stud, faces -Y, +X is the right side of the front view (her left).
P(dx, sx, gy): pixels of the reference: dx from the middle of the FRONT view, sx across the SIDE view, gy down.
Wings: Root (shoulder to the arch), 01 (arch to wrist) and three fans of feathers (02, 03, Tip); modelled folded, as in the reference."""
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = BL + r"\_Region5\Valkyrie", 'Valkyrie', 'VK_', 'Valkyrie_Root'
PAL = {
    'skin':  ('c98a62', 'e2a880', 'f2c09a', 'ffdcbc'),
    'hair':  ('a87535', 'd6a34e', 'ecbe68', 'f8d890'),
    'iron':  ('45464a', '66686c', '898b8d', 'c3c5c4'),
    'horn':  ('8a7658', 'b09c78', 'd7c8a6', 'eee4cc'),
    'lea':   ('171719', '222226', '303036', '46464e'),
    'brown': ('3a2216', '503321', '6c452b', '8a5c3c'),
    'plume': ('121216', '1c1c22', '2a2a32', '444650'),
    'white': ('c8c4c0', 'e6e4e0', 'f6f4f2', 'ffffff'),
    'iris':  ('2c2c32', '5a5c64', '84868e', 'b0b2b8'),
    'ink':   ('0c0a0c', '161216', '241c1e', '3a2c2c'),
    'lip':   ('b0584a', 'd07866', 'e08c78', 'f0a894'),
}
MATERIAL = {'skin': 'VK_Skin', 'hair': 'VK_Blonde_Hair', 'iron': 'VK_Aged_Metal', 'horn': 'VK_Horn_Ivory', 'lea': 'VK_Black_Leather', 'brown': 'VK_Brown_Leather', 'plume': 'VK_Black_Feathers', 'white': 'VK_Eye_White', 'iris': 'VK_Iris', 'ink': 'VK_Lashes', 'lip': 'VK_Lips'}
GLOW = {}
GRAD = {'quill': ('VK_Flight_Feathers', [(0, '131318'), (.55, '1f1f26'), (.85, '30313a'), (1, '5c5f6a')], (.5, 6)),
        'rune':  ('VK_Engravings', [(0, '5e6066'), (1, 'b4b8bc')], (.5, 6)),
        'cut':   ('VK_Dark_Cuts', [(0, '1c1c20'), (1, '34353a')], (.5, 9)),
        'gold':  ('VK_Golden_Magic', [(0, 'ff9a14'), (.5, 'ffcf3c'), (1, 'fff8d0')], (-.9, 1.1))}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
exec(open(BL + r"\_Kit\shapes_kit.py", encoding="utf-8").read())
K = .0096


def P(dx, sx, gy):
    return V((dx * K, (sx - 680) * K, (712 - gy) * K))


def px(*rows):
    return [(x, h * K, w * K) for x, h, w in rows]


SKIN, HAIR, IRON, HORN = tone('skin', 0, 3, 1.9, .7, .1), tone('hair', 0, 3, 1.6, 1.1, .3), tone('iron', 0, 3, 1.4, 1.2, .3), tone('horn', 0, 3, 1.4, 1.1, .25)
LEA, BRO, PLU, DIRON = tone('lea', 0, 3, 1.3, 1.0, .3), tone('brown', 0, 3, 1.5, 1.0, .25), tone('plume', 0, 3, 1.1, 1.0, .35), tone('iron', 0, 2, .7, .9, .25)
SIDES = ((-1, 'R'), (1, 'L'))
F, UP = V((0, -1, 0)), V((0, 0, 1))
BLOCK = [(0, .42), (.10, 1), (.86, 1)]
EMPTIES.append(('Anim_Corpo', P(0, 678, 420), ROOT))


def rivet(part, p, r=3.4, col=IRON):
    ball(part, p, (r * K,) * 3, col, 6, 4)


def stud(part, p, n, r=3.4):
    """rivet sitting on whatever surface is under p"""
    hit = ray(part, V(p) + V(n) * .4, -V(n))[0]
    p = V(p) if hit is None else hit
    rivet(part, p + V(n) * r * .35 * K, r)


def buckle(part, c, d, w, h, t=3.2):
    """metal frame with a pin"""
    a = V(d).normalized().cross(UP).normalized()
    for u, v, su, sv in ((-w, 0, t, h + t), (w, 0, t, h + t), (0, h, w, t), (0, -h, w, t), (0, 0, w, t * .7)):
        o = c + a * u * K + UP * v * K
        e = V(d).normalized()
        hull(part, [o + a * su * i * K + UP * sv * j * K + e * k * K for i in (-1, 1) for j in (-1, 1) for k in (-3, 3)], IRON, 2)


# ================================================================ hips, chest, neck
HP = Part('Hips', 'Body', P(0, 678, 418), 'Anim_Corpo')
seg(HP, P(0, 678, 452), P(0, 676, 398), px((0, 38, 52), (.5, 42, 57), (1, 38, 54)), LEA, n=14, p=.62)
CH = Part('Chest', 'Body', P(0, 676, 396), 'Hips')
seg(CH, P(0, 676, 404), P(0, 676, 268), px((0, 36, 53), (.2, 33, 48), (.5, 38, 49), (.8, 38, 52), (.94, 34, 47), (1, 24, 34)), SKIN, n=16, p=.55)
TO = Part('Leather_Top', 'Upper_Clothing', CH.origin, 'Chest')
seg(TO, P(0, 676, 378), P(0, 676, 312), px((0, 38, 51), (.5, 44, 53), (.85, 43, 54), (1, 38, 52)), LEA, n=16, p=.55)
for s in (-1, 1):
    hull(TO, [P(s * a, b, g) for a, b, g in ((2, 636, 322), (24, 632, 311), (44, 637, 305), (47, 644, 345), (26, 626, 330), (10, 628, 336), (24, 632, 354), (2, 634, 352))], LEA, 2)
    tube(TO, Curve([P(0, 629, 322), P(s * 15, 628, 311), P(s * 30, 631, 302), P(s * 41, 641, 290), P(s * 45, 662, 271), P(s * 42, 690, 270), P(s * 40, 713, 292), P(s * 38, 718, 316)], F, 6), px((0, 3, 3.4), (.3, 3, 4), (.5, 3, 6.5), (1, 3, 6.5)), tone('lea', 1, 3, 2.2, .8), 5)
    tube(TO, Curve([P(0, 629, 354), P(s * 22, 631, 359), P(s * 46, 640, 362), P(s * 54, 676, 362), P(s * 44, 712, 362), P(0, 717, 362)], UP, 6), px((0, 3.5, 4), (1, 3.5, 4)), tone('lea', 1, 3, 2.0, .8), 5)
    tube(TO, Curve([P(0, 630, 371), P(s * 22, 632, 376), P(s * 46, 640, 378), P(s * 53, 676, 378), P(s * 44, 713, 378), P(0, 717, 378)], UP, 6), px((0, 3.5, 4), (1, 3.5, 4)), tone('lea', 1, 3, 2.0, .8), 5)
armor(TO, P(0, 628, 325), F, [(x * K, y * K) for x, y in ((-11, 6), (0, -1), (11, 6), (9, -5), (0, -13), (-9, -5))], .03, .05, IRON)
seg(CH, P(0, 676, 292), P(0, 676, 240), px((0, 24, 27), (1, 21, 24)), SKIN, n=10)
NL = Part('Necklace', 'Upper_Clothing', CH.origin, 'Chest')
tube(NL, Curve([P(-29, 676, 262), P(-26, 650, 264), P(-16, 628, 274), P(0, 626, 283), P(16, 628, 274), P(26, 650, 264), P(29, 676, 262)], F, 6), px((0, 3, 3), (1, 3, 3)), ('brown', 0), 5)
hull(NL, [P(a, b, g) for a, b, g in ((-7, 631, 286), (7, 631, 286), (0, 624, 290), (0, 640, 288), (-6, 630, 300), (6, 630, 300), (0, 631, 312))], HORN, 2)
for s in (-1, 1):
    seg(NL, P(s * 15, 632, 275), P(s * 18, 630, 290), px((0, 2.4, 2.4), (1, 3.4, 3.4)), HORN, n=5)

# ================================================================ head and face
HD = Part('Head', 'Head', P(0, 676, 256), 'Chest')
seg(HD, P(0, 677, 259), P(0, 677, 150), px((0, 42, 32), (.07, 50, 43), (.24, 55, 51), (.8, 55, 53), (1, 50, 48)), SKIN, n=18, p=.5)
hull(HD, mirror(P(5, 622, 221), P(0, 622, 204), P(0, 614.5, 220), P(0, 622, 224)), SKIN, 2)
FA = Part('Mouth', 'Face', HD.origin, 'Head')
face = lambda x, g, l=0: V((x * K, ray(HD, P(x, 560, g), (0, 1, 0))[0].y - l * K, (712 - g) * K))
tube(FA, Curve([face(-17, 230.5, .5), face(-11, 234, .8), face(0, 235, 1), face(11, 234, .8), face(17, 230.5, .5)], F, 5), px((0, .5, .8), (.2, 1, 1.2), (.8, 1, 1.2), (1, .5, .8)), ('ink', 3), 4)
panel(FA, [face(x, g, .4) for x, g in ((-10, 235), (0, 236), (10, 235), (6, 240), (0, 241.5), (-6, 240))], .012, F, ('lip', 2))
EY, LD, BW = (Part(n, 'Face', HD.origin, 'Head') for n in ('Eyes', 'Eyelids', 'Eyebrows'))
for s, _ in SIDES:
    d = V((s * .10, -1, 0)).normalized()
    c, _n = ray(HD, P(s * 26, 560, 199), (0, 1, 0))
    q = K
    eye(EY, LD, c, d, (13.5 * q, 8.6 * q), s, .16, [(1.12, ('ink', 1), s * .6 * q, 1.2 * q), (1, ('white', 2), 0, 0), (1, ('ink', 1), -s * .5 * q, .4 * q, (7.6 * q, 8.2 * q)), (1, ('iris', 1), -s * .5 * q, .2 * q, (6.4 * q, 7 * q)), (1, ('iris', 2), -s * .5 * q, -2.4 * q, (4.6 * q, 3.6 * q)), (1, ('ink', 0), -s * .5 * q, .6 * q, (3.2 * q, 3.8 * q)), (1, ('white', 3), 2 * q, 3.4 * q, (2 * q, 2 * q))], SKIN, back=.10, lift=.006, step=.006)
    hull(EY, [c + V((s * a * q, -.012 + b, g * q)) for a, b, g in ((-13, 0, 4), (-4, -.03, 9.4), (6, -.03, 9.8), (13, -.01, 6), (21, .02, 9.5), (15, 0, 2), (6, -.02, 7.6), (-4, -.02, 7.4), (0, .04, 8))], ('ink', 0), 2)
    hull(BW, [face(s * a, g, l) for a, g, l in ((10, 188, 0), (11, 183, 0), (24, 179, 0), (39, 181, 0), (25, 184.5, 0), (14, 186, 3), (26, 181.5, 3))] + [face(s * 24, 182, -4)], ('brown', 1), 2)

# ================================================================ hair
SH_ = ((0, .55), (.25, 1), (.6, .9), (.85, .5), (1, .04))


def tuft(part, pts, w, t, up, col=HAIR):
    lock(part, [P(*p) for p in pts], w * K, t * K, col, up=up, n=6, shape=SH_)


HC = Part('Hair_Cap', 'Hair', HD.origin, 'Head')
hull(HC, mirror(P(46, 660, 172), P(56, 690, 172), P(62, 700, 200), P(56, 690, 236), P(48, 726, 252), P(0, 738, 262), P(58, 730, 200), P(0, 748, 205), P(40, 742, 215), P(0, 700, 262), P(38, 700, 262), P(0, 740, 172)), HAIR, 3)
tuft(HC, [(-4, 622, 172), (-26, 613, 180), (-52, 612, 194), (-80, 622, 201)], 13, 6, F)
tuft(HC, [(-10, 621, 172), (-34, 615, 178), (-54, 620, 186), (-70, 632, 192)], 12, 6, F)
for s, side in SIDES:
    q = Part('Hair_Strand_' + side, 'Hair', P(s * 50, 640, 176), 'Hair_Cap')
    tuft(q, [(s * 45, 622, 172), (s * 51, 622, 186), (s * 53, 630, 206), (s * 50, 634, 228)], 10, 6, (s * .6, -.8, 0))
    tuft(q, [(s * 60, 690, 200), (s * 68, 698, 222), (s * 70, 702, 236), (s * 78, 706, 246)], 10, 7, (s, 0, .2))
    for pts, w in (([(s * 18, 738, 200), (s * 24, 750, 226), (s * 26, 742, 254), (s * 22, 726, 284)], 18), ([(s * 44, 712, 214), (s * 54, 728, 232), (s * 54, 724, 252), (s * 48, 704, 272)], 18), ([(s * 4, 742, 206), (s * 8, 752, 240), (s * 10, 744, 270), (s * 12, 734, 300)], 13)):
        tuft(HC, pts, w, 9, (s * .3, 1, 0))
    tuft(HC, [(s * 56, 712, 214), (s * 62, 690, 236), (s * 60, 668, 252), (s * 54, 650, 270)], 17, 13, (s, 0, .4))        # the hair that feeds the braid
    BC = Curve([P(s * 55, 660, 246), P(s * 54, 640, 270), P(s * 53, 628, 300), P(s * 53, 624, 330), P(s * 53, 624, 346)], F, 8)
    prev = 'Hair_Cap'
    n_ = 9
    for j in range(3):
        b = Part('Braid_%s_0%d' % (side, j + 1), 'Braids', BC.at((0, .35, .69)[j])[0], prev)
        prev = b.name
        for i in range(j * 3, j * 3 + 3):                   # lobes, one over the other, from side to side
            for m in (-1, 1):
                x = (i + (.5 if m > 0 else 0)) / n_
                a, z = BC.at(min(1, x))[0], BC.at(min(1, x + .20))[0]
                w = 9.4 - 2.6 * x
                feather(b, a + V((m * w * 1.25 * K, .02, .03)), z + V((-m * w * .35 * K, -.012, 0)), w * K, 10.5 * K * (1 - .2 * x), (m * .45, -1, .1), HAIR, bend=.05, side=0, shape=((0, .35), (.25, .95), (.55, 1), (.82, .62)))
        tube(b, BC, [(x, (8 - 2 * x) * K, (9 - 3 * x) * K) for x in ((0, .35), (.3, .69), (.65, 1))[j]], ('hair', 0), 6)
        if j == 2:
            e = BC.at(1)[0]
            drum(b, e + V((0, 0, -.02)), UP, 10 * K, 9 * K, BRO, 8)
            for a, w in (((0, -4), 9), ((-8, -1), 7), ((8, -1), 7), ((0, 6), 8)):
                feather(b, e + V((a[0] * .3 * K, a[1] * .3 * K, -.05)), e + V((a[0] * 1.2 * K, a[1] * K, -(42 - abs(a[0]) * 1.2) * K)), w * K, 7 * K, (a[0] * .1, -1 if a[1] < 2 else 1, 0), HAIR, shape=((0, .55), (.3, 1), (.62, .8), (.86, .35)))

# ================================================================ helmet
HM = Part('Helmet_Control', 'Helmet', HD.origin, 'Head')
DC = Curve([P(0, 678, 180), P(0, 678, 140), P(0, 678, 92)], F, 4)
DR = px((0, 68, 66), (.25, 69, 67), (.5, 63, 61), (.72, 50, 48), (.9, 30, 29), (1, 13, 13))
tube(HM, DC, DR, IRON, 16)
DS = Skin(DC, DR)
band(HM, P(0, 678, 163), UP, (69 * K, 67 * K), 27 * K, 6 * K, IRON, 18)
for a in (0, 180):                                          # rib over the dome
    l = [DS.at(x, a)[0] for x in (.28, .5, .72, .9, 1)] + [P(0, 678, 90)]
    nn_ = [DS.at(x, a)[1] for x in (.28, .5, .72, .9, 1)] + [UP]
    for (p0, n0), (p1, n1) in zip(zip(l, nn_), zip(l[1:], nn_[1:])):
        hull(HM, [p + V((i * 11 * K, 0, 0)) + n * h * K for p, n in ((p0, n0), (p1, n1)) for i, h in ((-1, -6), (1, -6), (-1, 3), (1, 3), (-.75, 6), (.75, 6))], IRON, 2)
    for x in (.42, .60, .78, .93):
        p, n, t = DS.at(x, a)
        stud(HM, p, n, 4.4)
for k in range(16):
    a = 360 * (k + .5) / 16
    stud(HM, P(73 * sin(rad(a)), 678 - 75 * cos(rad(a)), 163), V((sin(rad(a)), -cos(rad(a)), 0)), 4.2)
armor(HM, P(0, 606, 158), F, [(x * K, y * K) for x, y in ((0, 21), (15, 12), (13, -10), (0, -23), (-13, -10), (-15, 12))], .06, .10, IRON, inset=.25)
armor(HM, P(0, 609, 188), F, [(x * K, y * K) for x, y in ((-9, 10), (9, 10), (9, -1), (0, -10), (-9, -1))], .04, .06, IRON)
for s in (-1, 1):
    p, n, t = DS.at(.52, 0)
    c, nn = ray(HM, P(s * 26, 500, 133), (0, 1, 0))
    rune(HM, c, nn, [[(-.6, .9), (.6, -.9)], [(.6, .9), (-.6, -.9)]], 8.5 * K, 2.8 * K, col='cut', lift=.006, th=.03)
    pts = [P(s * x, b, g) for x, b, g in ((60, 660, 174), (61, 692, 174), (59, 684, 226), (52, 646, 250), (54, 642, 218), (58, 660, 206))]
    panel(HM, pts, 9 * K, (s, 0, 0), IRON)
    m = sum(pts, V()) / 6
    panel(HM, [m.lerp(p, .74) + V((s * 5 * K, 0, 0)) for p in pts], 3 * K, (s, 0, 0), DIRON)
    rune(HM, m + V((s * 7 * K, 0, 0)), V((s, 0, 0)), [[(-.5, .9), (.3, .4), (-.4, -.1), (.4, -.6)], [(.5, .9), (-.3, .3)]], 13 * K, 2.6 * K, lift=.006, th=.025)
    # horn, with its iron ring
    base = P(s * 60, 688, 130)
    d = V((s, 0, .28)).normalized()
    drum(HM, base + d * .05, d, 20 * K, 17 * K, DIRON, 8, .2)
    HN = Part('Horn_' + ('L' if s > 0 else 'R'), 'Horns', base, HM.name)
    tube(HN, Curve([P(s * 60, 688, 130), P(s * 84, 688, 124), P(s * 100, 688, 103), P(s * 92, 687, 78), P(s * 79, 686, 47)], (0, 1, 0), 7), px((0, 16, 16), (.2, 15.5, 15.5), (.45, 13.5, 13.5), (.72, 8.5, 8.5), (1, .6, .6)), HORN, 7, 1.)
NG = Skin(Curve([P(0, 678, 172), P(0, 680, 214)], F, 3), px((0, 69, 67), (1, 74, 74)))
for a, b in ((95, 128), (128, 180), (180, 232), (232, 265)):
    shell(HM, NG, 0, 1, a, b, .0, .02, IRON, 4, .06)
shell(HM, NG, .86, 1.03, 95, 265, .05, .06, DIRON, 12, .05)

# ================================================================ arms
D = V((-.555, -.832, 0)).normalized()
SD = V((.832, -.555, 0)).normalized()
HW = 20
GRIP = P(-166, 568, 372)
WR = GRIP - D * HW * K * 1.42
ARMS = {'R': (P(-52, 680, 288), P(-104, 664, 346), WR), 'L': (P(52, 680, 288), P(88, 700, 356), P(118, 676, 436))}
for s, side in SIDES:
    a, b, c = ARMS[side]
    U = Part('UpperArm_' + side, 'Body', a, 'Chest')
    seg(U, a + (a - b).normalized() * .16, b + (b - a).normalized() * .06, px((0, 18, 17), (.14, 24, 22), (.5, 23, 22), (.9, 21, 20), (1, 17, 17)), SKIN, up=F, n=12, p=.6)
    uc = Curve([a, b], (s, 0, .5), 3)
    US = Skin(uc, px((0, 25, 25), (1, 21, 21)))
    m = a.lerp(b, .62 if s < 0 else .80)
    band(U, m, b - a, 22 * K, 13 * K, 4 * K, BRO, 12)
    if s < 0:
        stud(U, *US.at(.62, 40)[:2], 3.2)
    L = Part('Forearm_' + side, 'Body', b, U.name)
    t = (c - b).normalized()
    up = V((s, 0, 0)) if s > 0 else UP
    seg(L, b - t * .05, c + t * .02, px((0, 19, 19), (.4, 21, 21), (1, 17, 17)), SKIN, up=up, n=12, p=.6)
    BR = Part('Bracer_' + side, 'Bracers', b, L.name)
    ln = (c - b).length
    q = lambda f: b + t * ln * f
    out = V((s, 0, .25)) if s > 0 else V((-.3, 0, 1))
    seg(BR, q(.26), q(.96), px((0, 22, 22), (1, 20, 20)), LEA, up=up, n=10, p=.6)
    for f in (.28, .94):
        band(BR, q(f), t, (23 if f < .5 else 21) * K, 9 * K, 4 * K, IRON, 10)
    for f in (.44, .60, .76):
        band(BR, q(f) + t * .01, t + V((0, 0, .18)), 22.5 * K, 7 * K, 3 * K, BRO, 10)
    BS = Skin(Curve([b, c], out, 3), px((0, 25, 25), (1, 23, 23)))
    shell(BR, BS, .18, 1.0, -58, 58, .04, .06, IRON, 5, .06)
    shell(BR, BS, .28, .90, -40, 40, .085, .10, DIRON, 4, .04)
    p, n, _ = BS.at(.59, 0)
    p, n = ray(BR, p + n * 1., -n)
    rune(BR, p, n, [[(0, 1), (.7, 0), (0, -1), (-.7, 0), (0, 1)], [(0, .45), (.3, 0), (0, -.45), (-.3, 0), (0, .45)]], 17 * K, 3 * K, up=-t, lift=.008, th=.035)
    H = Part('Hand_' + side, 'Body', c, L.name)
    if s > 0:
        block_hand(H, c - t * .03, (.10, -.12, -1), (-.45, -.89, 0), HW * K, SKIN, 1.05)
    else:
        block_hand(H, c - D * .02, D, SD, HW * K, SKIN, 1.0)
    if s > 0:                                               # the layered pauldron
        SP_ = Part('Pauldron_L', 'Upper_Clothing', a, U.name)
        PS = Skin(Curve([a + (a - b).normalized() * .24, b], (1, 0, .55), 3), px((0, 14, 16), (.12, 24, 26), (.3, 29, 29), (1, 27, 27)))
        for x0, x1, l in ((.52, .74, .02), (.38, .60, .05), (.0, .46, .085)):
            shell(SP_, PS, x0, x1, -98, 98, l, l + .035, LEA if x0 > 0 else DIRON, 8, .05, .05)
            shell(SP_, PS, x1 - .055, x1 + .01, -98, 98, l + .055, l + .06, IRON, 8, .035, .05)
        for k in (-62, 62):
            p, n, _ = PS.at(.32, k)
            stud(SP_, p, n, 3.6)

# ================================================================ skirt, belts and straps
SC = Curve([P(0, 677, 402), P(0, 677, 536)], F, 3)
SS = Skin(SC, px((0, 45, 60), (.35, 53, 72), (1, 64, 92)))
seg(HP, P(0, 677, 400), P(0, 677, 505), px((0, 43, 57), (.4, 49, 68), (1, 55, 78)), ('lea', 0), n=16, p=.8)
EDG = tone('lea', 2, 3, 2.6, .6, .1)


def plate_(part, x0, x1, a0, a1, lift, pt=0., rv=()):
    """leather plate with a raised edge"""
    shell(part, SS, x0, x1, a0, a1, lift, lift + .015, EDG, 5, .045, pt)
    m = (a1 - a0) * .11
    shell(part, SS, x0, x1 - .055, a0 + m, a1 - m, lift + .022, lift + .036, LEA, 4, .04, pt * .8)
    for x, a in rv:
        p, n, _ = SS.at(x, a)
        stud(part, p, n, 3.6)


FR = Part('Skirt_Control_01', 'Lower_Clothing', P(0, 632, 424), 'Hips')
plate_(FR, .26, .90, -27, 27, .02, .12)
plate_(FR, .24, .42, -28, 28, .065, .12, ((.40, -17), (.40, 17)))
BK = Part('Skirt_Control_04', 'Lower_Clothing', P(0, 722, 424), 'Hips')
plate_(BK, .26, .90, 155, 205, .02, .12)
plate_(BK, .24, .42, 154, 206, .065, .12, ((.40, 163), (.40, 197)))
for i, (s, side) in enumerate(SIDES):
    g = 1 if SS.at(.5, 90)[0].x * s > 0 else -1
    q = Part('Skirt_Control_0%d' % (2 if s > 0 else 3), 'Lower_Clothing', P(s * 62, 677, 424), 'Hips')
    for lo, hi, x1 in ((46, 92, .84), (86, 132, .86), (122, 158, .82)):
        a0, a1 = sorted((g * lo, g * hi))
        plate_(q, .22, x1, a0, a1, .02 + .012 * (lo == 86), .05)
        plate_(q, .20, x1 - .30, a0, a1, .07 + .012 * (lo == 86), .05, ((x1 - .36, (a0 + a1) / 2),))
    ST = Part('Strap_' + side, 'Lower_Clothing', P(s * 34, 632, 440), 'Hips')
    a = g * 36
    shell(ST, SS, .22, .80, a - 7, a + 7, .085, .10, BRO, 2, .035)
    shell(ST, SS, .78, .90, a - 8, a + 8, .10, .115, IRON, 2, .035, .06)
    for x in (.70, .82):
        p, n, _ = SS.at(x, a)
        stud(ST, p, n, 3.2)
BT = Part('Belts', 'Lower_Clothing', HP.origin, 'Hips')
band(BT, P(0, 677, 416), V((.06, .05, 1)), (50 * K, 65 * K), 17 * K, 8 * K, BRO, 18)
band(BT, P(0, 677, 435), V((.16, .10, 1)), (56 * K, 73 * K), 15 * K, 8 * K, BRO, 18)
band(BT, P(0, 677, 435), V((-.16, .06, 1)), (54 * K, 72 * K), 14 * K, 7 * K, BRO, 18)
buckle(BT, P(-4, 617, 424), F, 13, 13)
buckle(BT, P(-37, 630, 417), (-.45, -1, 0), 6, 12, 2.6)
for a in (-62, -20, 22, 58, 100, 140, 180, 220, 260):
    p, n, _ = SS.at(.25, a)
    stud(BT, p, n, 3.4)

# ================================================================ legs and boots
for s, side in SIDES:
    TH = Part('Thigh_' + side, 'Body', P(s * 34, 678, 448), 'Hips')
    seg(TH, P(s * 33, 678, 444), P(s * 47, 677, 566), px((0, 34, 27), (.3, 37, 31), (.85, 34, 31), (1, 29, 27)), SKIN, n=12, p=.6)
    LL = Part('LowerLeg_' + side, 'Body', P(s * 47, 678, 564), TH.name)
    seg(LL, P(s * 47, 678, 552), P(s * 48, 682, 606), px((0, 22, 22), (.2, 32, 28), (1, 33, 30)), SKIN, n=12, p=.6)
    hull(LL, [P(s * 47 + a, b, g) for a, b, g in ((-16, 646, 556), (16, 646, 556), (-20, 650, 576), (20, 650, 576), (-13, 640, 562), (13, 640, 562), (-15, 642, 580), (15, 642, 580), (0, 660, 566))], SKIN, 3)
    BO = Part('Boot_Shaft_' + side, 'Boots', LL.origin, LL.name)
    c0 = s * 49
    seg(BO, P(c0, 684, 592), P(s * 51, 692, 680), px((0, 35, 32), (.4, 34, 30), (1, 34, 30)), BRO, n=12, p=.6)
    CS = Skin(Curve([P(c0, 684, 580), P(c0, 685, 618)], F, 3), px((0, 36, 34), (1, 40, 39)))
    for a0, a1 in ((26, 95), (92, 178), (182, 268), (265, 334)):
        shell(BO, CS, 0, 1, a0, a1, .02, .045, BRO, 4, .06, .03)
    kn = P(c0, 643, 602)
    armor(BO, kn, F, [(x * K, y * K) for x, y in ((0, 20), (17, 12), (14, -12), (0, -21), (-14, -12), (-17, 12))], .07, .08, IRON, inset=.22)
    armor(BO, kn + F * .06, F, [(x * K, y * K) for x, y in ((0, 13), (11, 8), (9, -8), (0, -14), (-9, -8), (-11, 8))], .035, .02, DIRON, inset=.5)
    for g in (627, 638):                                    # laces
        for m in (-1, 1):
            tube(BO, Curve([P(c0 - m * 13, 655, g), P(c0, 652, g + 6), P(c0 + m * 13, 656, g + 12)], F, 3), px((0, 2, 1.8), (1, 2, 1.8)), ('brown', 3), 4)
    for g, r in ((631, 0), (655, 0)):
        if r == 0 and g == 655:
            band(BO, P(s * 51, 690, g), (0, .06, 1), (35.5 * K, 31.5 * K), 13 * K, 5 * K, BRO, 12)
        buckle(BO, P(s * 51 + s * 36, 690, g), (s, 0, 0), 7, 7, 2.2)
    band(BO, P(s * 50, 688, 631), (0, .06, 1), (35.5 * K, 31.5 * K), 10 * K, 4 * K, BRO, 12)
    FT = Part('Foot_' + side, 'Boots', P(s * 52, 692, 676), BO.name)
    x0 = s * 58
    hull(FT, [P(x0 + a, b, g) for a, b, g in ((-31, 726, 703), (31, 726, 703), (-37, 640, 703), (37, 640, 703), (-28, 612, 703), (28, 612, 703), (-28, 724, 668), (28, 724, 668), (-32, 668, 664), (32, 668, 664), (-31, 640, 676), (31, 640, 676), (-22, 614, 688), (22, 614, 688))], BRO, 3)
    hull(FT, [P(x0 + a, b, g) for a, b, g in ((-34, 642, 702), (34, 642, 702), (-26, 608, 702), (26, 608, 702), (-28, 646, 678), (28, 646, 678), (-18, 612, 685), (18, 612, 685), (0, 640, 672))], BRO, 3)
    for y, g, w in ((654, 668, 34), (672, 662, 33)):
        tube(FT, Curve([P(x0 - w, y + 4, 696), P(x0 - w + 3, y, g + 10), P(x0, y - 4, g - 2), P(x0 + w - 3, y, g + 10), P(x0 + w, y + 4, 696)], F, 5), px((0, 2.6, 5), (1, 2.6, 5)), tone('brown', 1, 3, 2.3, .8), 5)
    hull(FT, [P(x0 + a * k, b, g) for g, k in ((712, 1), (701, 1.02)) for a, b in ((-33, 729), (33, 729), (-39, 660), (39, 660), (-38, 632), (38, 632), (-27, 608), (27, 608))], ('brown', 0), 2)

# ================================================================ battle axe: standing on the floor, held a little above the middle
AXU = (P(-180, 549, 150) - P(-144, 598, 705)).normalized()
BD_ = V((-.72, -.69, 0))
BD_ = (BD_ - AXU * BD_.dot(AXU)).normalized()
NB = AXU.cross(BD_).normalized()
AX = Part('Battle_Axe', 'Axe', GRIP, 'Hand_R')


def X(l, g, h=0.):
    """l: towards the blade, g: height as in the reference, h: thickness"""
    return GRIP + AXU * (372 - g) * K + BD_ * l * K + NB * h * K


drum(AX, X(0, 428), AXU, 11 * K, 520 * K, BRO, 8, .02, BD_)
drum(AX, X(0, 156), AXU, 11.5 * K, 14 * K, BRO, 8, .25, BD_)
hull(AX, [X(a, g, b) for a in (-14, 14) for b in (-14, 14) for g in (166, 200)] + [X(a, 206, b) for a in (-9, 9) for b in (-9, 9)], IRON, 3)
for m in (-1, 1):
    rune(AX, X(0, 183, m * 14), NB * m, [[(-.7, .9), (.7, -.9)], [(.7, .9), (-.7, -.9)]], 11 * K, 3 * K, up=AXU, col='cut', lift=.008, th=.03)
    panel(AX, [X(a, g, m * 11.5) for a, g in ((-9, 200), (9, 200), (9, 270), (0, 284), (-9, 270))], 5 * K, NB, IRON)
    for g in (218, 242, 264):
        rivet(AX, X(0, g, m * 14), 3)
XB = lambda l, g, h=0.: X(l * 1.28, 186 + (g - 186) * 1.2, h)
EDGE_ = [(70, 156), (77, 180), (72, 190), (77, 203), (72, 230), (62, 248), (66, 254), (42, 290)]
IN = [(12, 168), (42, 167)]
LOW = [(29, 262), (41, 235), (35, 215), (21, 205), (12, 203)]
panel(AX, [XB(a, g) for a, g in IN + EDGE_ + LOW], 9 * K, NB, IRON)
for m in (-1, 1):
    panel(AX, [XB(a, g, m * 5.5) for a, g in ((14, 173), (42, 173), (63, 169), (66, 200), (61, 228), (46, 262), (43, 234), (37, 211), (22, 200), (14, 198))], 3 * K, NB, DIRON)
    rune(AX, XB(49, 200, m * 7), NB * m, [[(x * m, y) for x, y in l] for l in ([(-.5, .75), (0, .95), (.45, .6), (-.05, .3), (-.5, .75)], [(.45, .6), (.2, -.1), (-.3, .1)], [(.2, -.1), (.1, -.7), (-.25, -.95)], [(.15, -.35), (-.2, -.45)])], 28 * K, 3.2 * K, up=AXU, lift=.004, th=.03)
    rune(AX, XB(27, 186, m * 7), NB * m, [[(0, .8), (.7, 0), (0, -.8), (-.7, 0), (0, .8)]], 10 * K, 3 * K, up=AXU, lift=.004, th=.03)
panel(AX, [XB(a, g) for a, g in ((-12, 170), (-34, 158), (-44, 178), (-39, 202), (-12, 198))], 8 * K, NB, IRON)
hull(AX, [X(a, g, b) for g, r in ((672, 13), (678, 16), (700, 16), (707, 12)) for a in (-r, r) for b in (-r, r)], IRON, 3)
AG = Part('Axe_Grip', 'Axe', GRIP, 'Hand_R')
star4(AG, .05, ('gold', Same(.8)))

# ================================================================ wings
SWEEP = .53
PLANE = {s: V((SWEEP * s, -1, 0)).normalized() for s in (-1, 1)}


def W(s, dx, gy, lift=0.):
    return V((s * dx * K, (722 + (dx - 30) * SWEEP - 680) * K, (712 - gy) * K)) + PLANE[s] * lift


BLADE = ((0, .5), (.2, .92), (.55, 1), (.8, .82), (.93, .42))
QUILLS = [('02', (40, 276), (60, 326), 9), ('02', (53, 260), (80, 340), 10), ('02', (66, 246), (100, 352), 10.5),
          ('03', (79, 233), (121, 364), 11), ('03', (92, 222), (144, 380), 11.5), ('03', (105, 214), (166, 394), 12),
          ('Tip', (118, 212), (188, 405), 12), ('Tip', (130, 217), (206, 402), 12), ('Tip', (141, 224), (218, 386), 12), ('Tip', (149, 231), (221, 352), 11)]
lin = lambda a, b, k: (a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k)
PEAK, WRI = (108, 210), (148, 230)
SGN = [[(-.6, -.9), (-.6, .8), (.5, .2), (-.3, -.1), (.6, -.9)], [(-.7, -.8), (0, .9), (.7, -.8)], [(-.6, -.9), (.6, -.3), (-.6, .3), (.6, .9)], [(0, .9), (.6, 0), (0, -.9), (-.6, 0), (0, .9)]]
for s, side in SIDES:
    n, grp = PLANE[s], 'Left_Wing' if s > 0 else 'Right_Wing'
    RT = Part('Wing_%s_Root' % side, grp, W(s, 30, 282), 'Chest')
    W1 = Part('Wing_%s_01' % side, grp, W(s, *PEAK), RT.name)
    J = {'02': Part('Wing_%s_02' % side, grp, W(s, 54, 262), RT.name), '03': Part('Wing_%s_03' % side, grp, W(s, 92, 224), RT.name), 'Tip': Part('Wing_%s_Tip' % side, grp, W(s, 132, 220), W1.name)}
    for i, (g, r, t, w) in enumerate(QUILLS):
        z = .014 * (i % 2)
        feather(J[g], W(s, *r, z), W(s, *t, z), w * K, .035, n, 'quill', 0, 1.02, .03, -.03 * s, .05, shape=BLADE)
        for f in (1, -1):
            for k0, k1, ww, lift in ((.02, .66, .86, .045), (.0, .44, .80, .085), (-.04, .24, .72, .12)):
                feather(J[g], W(s, *lin(r, t, k0), f * lift + z), W(s, *lin(r, t, k1), f * (lift - .015) + z), w * ww * K, .028, n, 'quill' if k1 > .6 else PLU, .1, .95, 0, -.02 * s, shape=BLADE)
    FRAME = tone('lea', 1, 3, 1.7, 1.1, .2)
    path_ = [(26, 288), (48, 272), (70, 246), (88, 220), PEAK]
    tube(RT, Curve([W(s, *q) for q in path_], n, 6), px((0, 16, 12), (.5, 17, 12), (.9, 18, 15), (1.02, 15, 13)), FRAME, 6)
    tube(W1, Curve([W(s, 102, 209), W(s, 122, 214), W(s, *WRI)], n, 6), px((0, 17, 14), (.4, 18, 15), (.8, 16, 13), (1.1, 6, 6)), FRAME, 6)
    for f in (1, -1):
        for j, q in enumerate(((44, 275), (61, 258), (76, 237), (90, 220))):
            rune(RT, W(s, *q, f * 16.6 * K), n * f, [SGN[j % 4]], 8.5 * K, 2.4 * K, up=V((-s * .6, 0, .7)), lift=.01, th=.03)
        rune(W1, W(s, 124, 214, f * 17.6 * K), n * f, [SGN[1]], 7 * K, 2.4 * K, lift=.01, th=.03)
    rock(RT, W(s, 28, 284), (15 * K, 15 * K, 17 * K), LEA, 14, 3)

# ================================================================ effects
HIDE = ['Eyelids', 'Axe_Grip']


def fx(name, grp='Attack_VFX', at=(0, 0, .2)):
    HIDE.append(name)
    return Part(name, grp, V(at), ROOT)


for j in range(8):
    q = fx('Loose_Feather_%02d' % (j + 1), 'Feather_VFX')
    feather(q, q.origin - V((0, 0, .14)), q.origin + V((0, 0, .16)), .055, .02, F, 'quill', .2, 1, .08, .06, shape=BLADE)
for j in range(12):
    star4(fx('Gold_Spark_%02d' % (j + 1)), .07 + .025 * (j % 3), ('gold', Same(.4 + .28 * (j % 3))), .45)
for j in range(12):                                         # pieces of the arc: one is left at each point the blade goes through
    q = fx('Axe_Arc_%02d' % (j + 1), at=(0, 0, 0))
    v = j / 11
    hull(q, [V(p) for p in ((0, 0, -.62), (0, 0, .62), (.30, 0, -.30), (.30, 0, .30), (-.42, 0, -.30), (-.42, 0, .30), (.0, .035, 0), (0, -.035, 0))], ('gold', Same(.25 + .7 * v)), 1)
q = fx('Impact_Flash', at=(0, 0, 0))
for k in range(12):
    a = 2 * pi * k / 12
    o = V((cos(a), 0, sin(a)))
    feather(q, o * .05, o * (1. if k % 2 else .55), .10, .05, F, 'gold', 1.05, .3)
ball(q, V((0, 0, 0)), (.18, .12, .18), ('gold', Same(1)), 8, 5)
result = build(HIDE)