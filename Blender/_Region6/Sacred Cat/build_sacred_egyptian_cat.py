"""Builds the Sacred Egyptian Cat: a black faceted cat with golden eyes, a broad collar, hoop earrings and gold bracelets. 1 unit = 1 stud, faces -Y.
P(dx, sx, gy): pixels of the reference: dx from the middle of the FRONT view, sx across the SIDE view (front to back), gy down.
It rests standing on four legs, as in the reference; the idle makes it sit."""
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = BL + r"\_Region6\Sacred Cat", 'Sacred_Egyptian_Cat', 'SC_', 'Sacred_Cat_Root'
PAL = {
    'fur':    ('18181b', '26262a', '34343a', '4a4a52'),
    'ink':    ('08080a', '0e0e11', '16161a', '222228'),
    'inner':  ('2e1e20', '4a3032', '644244', '7e5656'),
    'gold':   ('8a5e1c', 'b8862e', 'dcb04c', 'f8dc8c'),
    'eyes':   ('b87808', 'e8a818', 'fcd02c', 'fff0a0'),
    'nose':   ('8a2010', 'c03418', 'e85a30', 'ff8a5c'),
    'navy':   ('141a5a', '1e2a86', '2e3eb0', '5464d0'),
    'turq':   ('0e6a6a', '189494', '30bab0', '74dcd0'),
    'claw':   ('b0a890', 'd4ccb4', 'ece6d2', 'fffaec'),
}
MATERIAL = {'fur': 'SC_Black_Fur', 'ink': 'SC_Pupil_Ink', 'inner': 'SC_Ear_Inner', 'gold': 'SC_Gold', 'eyes': 'SC_Yellow_Eyes', 'nose': 'SC_Nose', 'navy': 'SC_Collar_Navy', 'turq': 'SC_Collar_Turquoise', 'claw': 'SC_Claws'}
GLOW, GRAD = {}, {}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
exec(open(BL + r"\_Kit\shapes_kit.py", encoding="utf-8").read())
K = .0105


def P(dx, sx, gy):
    return V((dx * K, (sx - 860) * K, (637 - gy) * K))


def px(*rows):
    return [(x, h * K, w * K) for x, h, w in rows]


FUR, GOLD = tone('fur', 0, 3, 1.3, 1., .5), tone('gold', 0, 3, 1.8, 1., .25)
SIDES = ((-1, 'R'), (1, 'L'))
F, UP = V((0, -1, 0)), V((0, 0, 1))
EMPTIES.append(('Anim_Corpo', P(0, 972, 425), ROOT))


def bars(part, pts, r, col, n=4):
    pts = [V(p) for p in pts]
    for i, (a, b) in enumerate(zip(pts, pts[1:])):
        d = (b - a).normalized()
        tube(part, Curve([a - d * r[i] * .4, b + d * r[i + 1] * .4], F if abs(d.y) < .8 else UP, 2), [(0, r[i], r[i]), (1, r[i + 1], r[i + 1])], col, n)


# ================================================================ body, neck
TC = Curve([P(0, 1026, 412), P(0, 975, 418), P(0, 900, 427), P(0, 840, 432), P(0, 780, 430), P(0, 730, 424)], UP, 20)
TORSO, SK = chain(['Hips', 'Spine', 'Chest'], 'Body', TC, px((0, 12, 16), (.05, 36, 38), (.16, 53, 54), (.30, 60, 54), (.45, 64, 53), (.62, 69, 57), (.78, 68, 60), (.90, 60, 57), (1, 36, 40)), (0, .30, .60, 1), FUR, 'Anim_Corpo', 11, 1., 4, .06)
NK = Part('Neck', 'Body', P(0, 775, 385), 'Chest')
tube(NK, Curve([P(0, 782, 402), P(0, 762, 355), P(0, 738, 312)], F, 6), px((0, 44, 50), (.45, 40, 44), (1, 36, 38)), FUR, 9)

# ================================================================ head
HD = Part('Head', 'Head', P(0, 748, 325), 'Neck')
hull(HD, mirror(P(0, 748, 238), P(30, 742, 241), P(0, 706, 249), P(27, 706, 253), P(54, 740, 260), P(66, 736, 298), P(64, 722, 316), P(58, 708, 288), P(44, 697, 268), P(20, 688, 268), P(0, 686, 270),
                P(48, 700, 338), P(52, 742, 340), P(30, 690, 350), P(0, 688, 353), P(0, 786, 262), P(36, 781, 268), P(50, 776, 306), P(34, 772, 342), P(0, 782, 340), P(44, 688, 312), P(20, 677, 300), P(0, 676, 298)), FUR, 3)
hull(HD, mirror(P(0, 658, 316), P(9, 659, 317), P(6, 656, 324), P(23, 668, 328), P(27, 680, 318), P(25, 682, 342), P(16, 665, 342), P(0, 660, 346), P(0, 712, 354), P(24, 712, 349), P(14, 690, 300), P(0, 688, 300), P(10, 674, 304), P(0, 670, 304)), FUR, 3)
hull(HD, mirror(P(9, 655.5, 318), P(4, 652, 321), P(0, 655, 331), P(0, 652, 321), P(7, 664, 317), P(0, 664, 331)), tone('nose', 1, 3, 2, .8, .2), 3)


def on(x, g, l=.012):
    """point on the front of the head; slides inwards when the line misses it"""
    p = None
    while p is None:
        p, n = ray(HD, P(x, 560, g), (0, 1, 0))
        x *= .98
    return p + n * l


bars(HD, [on(0, 331), on(0, 337)], (.012, .012), ('ink', 0))
EY, LD = Part('Eyes', 'Eyes', HD.origin, 'Head'), Part('Eyelids', 'Face', HD.origin, 'Head')
for s, side in SIDES:
    bars(HD, [on(0, 337), on(s * 11, 341.5), on(s * 20, 338), on(s * 26, 332)], (.012, .013, .011, .004), ('ink', 0))
    c = P(s * 32, 684, 297)
    d = V((s * .42, -.90, .06)).normalized()
    q = K
    eye(EY, LD, c, d, (17 * q, 11.8 * q), s, .20, [(1.20, ('gold', 2), 0, 0), (1.09, ('ink', 1), 0, 0), (1, ('eyes', 1), 0, 0), (1, ('eyes', 2), 0, -.8 * q, (11 * q, 8.6 * q))], FUR, back=.16, lift=.02)
    PU = Part('Pupil_' + side, 'Eyes', c, 'Eyes')
    a = UP.cross(d).normalized()
    flatdisc(PU, c, d, almond(3.4 * q, 9.6 * q, 0, 10, 0), .074, .01, ('ink', 0))
    flatdisc(PU, c + a * 3.6 * q + V((0, 0, 3.8 * q)), d, almond(1.9 * q, 1.9 * q, 0, 6, 0), .080, .01, ('claw', 3))
    # golden eyeliner: a tail beyond the outer corner and a small one towards the nose
    b = d.cross(a)
    at = lambda x, y, l=.035: c + a * s * x * q + b * y * q + d * l
    wing = lambda x, y: (lambda r: r[0] + r[1] * .008)(ray(HD, at(x, y, 1.), -d))
    bars(HD, [at(-4, 12.5, .02), at(12, 11, .02), wing(24, 11), wing(33, 14)], (.012, .024, .022, .005), ('gold', 2))
    bars(HD, [at(-17, -4, .02), on(s * 12, 307, .01)], (.020, .005), ('gold', 2))
    # ears
    E = Part('Ear_' + side, 'Ears', P(s * 47, 738, 256), 'Head')
    tip = P(s * 62, 730, 203)
    ri, ro, bk = P(s * 25, 727, 252), P(s * 67, 727, 275), P(s * 46, 762, 262)
    hull(E, [tip, ri, ro, bk, P(s * 29, 746, 250), P(s * 66, 752, 268), P(s * 68, 734, 244), P(s * 42, 730, 222), P(s * 58, 748, 226)], FUR, 3)
    m = (tip + ri + ro) / 3
    n = (ri - tip).cross(ro - tip).normalized()
    n = n if n.y < 0 else -n
    panel(E, [m + (p - m) * .74 + n * .012 for p in (tip, ri, ro)], .03, n, ('inner', 2))
    mid = [m + (p - m) * .74 + n * .03 for p in (tip, ro)] + [m + (ri - m) * .05 + n * .03]
    panel(E, mid, .02, n, ('inner', 1))
    g = Part('Earring_' + side, 'Earrings', P(s * 70, 744, 262), E.name)
    torus(g, P(s * 71, 744, 275), (1, -.35 * s, 0), 13 * K, 2.6 * K, GOLD, 14, 5)
# golden triangle
c, n = ray(HD, P(0, 640, 262), (0, 1, .12))
FO = Part('Forehead_Ornament', 'Face', c, 'Head')
tri = lambda k: [(-15 * k * K, 9 * k * K), (15 * k * K, 9 * k * K), (0, -12 * k * K)]
flatdisc(FO, c, n, tri(1), .045, .10, ('gold', 2))
flatdisc(FO, c, n, tri(.62), .052, .01, ('gold', 0))
flatdisc(FO, c, n, tri(.46), .066, .01, ('gold', 3))

# ================================================================ collar
CO = Part('Egyptian_Collar', 'Collar', P(0, 776, 380), 'Chest')
cs = lambda a: cos(rad(a))
usekh(CO, lambda a: P(47 * sin(rad(a)), 764 - 44 * cs(a), 355 + 26 * cs(a)), lambda a: P(64 * sin(rad(a)), 768 - 57 * cs(a), 397 + 47 * cs(a) + 9 * max(0, cs(a)) ** 10), 26,
      [tone('navy', 0, 3, 1.6, .8), tone('turq', 0, 3, 1.6, .8)], .055, rings=(0, .08, .42, .50, .92, 1))

# ================================================================ legs
for s, side in SIDES:
    a, b, c = P(s * 33, 797, 428), P(s * 34, 803, 522), P(s * 33, 785, 604)
    U = Part(f'FrontLeg_{side}_Upper', 'Legs', a, 'Chest')
    seg(U, a + V((0, 0, .18)), b + V((0, 0, -.06)), px((0, 20, 14), (.18, 42, 28), (.45, 42, 30), (.75, 31, 25), (.95, 25, 21), (1, 18, 15)), FUR, n=8)
    L = Part(f'FrontLeg_{side}_Lower', 'Legs', b, U.name)
    seg(L, b + V((0, 0, .10)), c + V((0, 0, -.04)), px((0, 17, 14), (.15, 25, 21), (.5, 21, 19), (.9, 17.5, 16.5), (1, 15, 14)), FUR, n=8)
    G = Part('Bracelet_' + side, 'Bracelets', b.lerp(c, .70), L.name)
    d = (c - b).normalized()
    cuff(G, b.lerp(c, .52), b.lerp(c, .90), (21.5 * K, 20.5 * K), GOLD, ('gold', 3), 10, 1., marks=6)
    W = Part('FrontPaw_' + side, 'Paws', c, L.name)
    paw(W, c, P(s * 33, 745, 637), 19 * K, 27 * K, 4, FUR, r=16 * K, spread=1.0, deep=.80)
    C = Part('Claws_' + side, 'Paws', P(s * 33, 752, 628), W.name)
    for i in range(4):
        x = s * 33 + (i - 1.5) * 9
        claw(C, P(x, 750, 628), P(x, 732, 634), 3 * K, tone('claw', 1, 3, 2, 1.))
    h, k, o, m = P(s * 36, 974, 428), P(s * 47, 942, 512), P(s * 45, 1019, 562), P(s * 45, 999, 620)
    U = Part(f'RearLeg_{side}_Upper', 'Legs', h, 'Hips')
    seg(U, h + V((0, .06, .22)), k + V((0, -.02, -.08)), px((0, 22, 12), (.2, 46, 26), (.5, 50, 31), (.8, 38, 26), (1, 18, 15)), FUR, n=8)
    L = Part(f'RearLeg_{side}_Lower', 'Legs', k, U.name)
    seg(L, k + V((0, -.06, .10)), o + V((0, .05, -.02)), px((0, 20, 14), (.15, 34, 23), (.45, 30, 21), (.8, 19, 16), (1, 12, 12)), FUR, n=8)
    W = Part('RearPaw_' + side, 'Paws', o, L.name)
    seg(W, o + V((0, .02, .12)), m + V((0, 0, -.04)), px((0, 13, 11), (.2, 19, 16), (.6, 16, 15), (1, 15, 14)), FUR, n=8)
    T = Part('RearToes_' + side, 'Paws', m, W.name)
    paw(T, m + V((0, 0, .02)), P(s * 45, 958, 637), 19 * K, 25 * K, 4, FUR, r=15 * K, spread=1.0, deep=.80)

# ================================================================ tail
TT = Curve([P(0, 1000, 396), P(0, 1030, 372), P(0, 1051, 340), P(0, 1052, 300), P(0, 1041, 255), P(0, 1050, 215), P(0, 1088, 192)], F, 24)
TAIL, ST = chain(['Tail_Base', 'Tail_01', 'Tail_02', 'Tail_03', 'Tail_04', 'Tail_Tip'], 'Tail', TT, px((0, 22, 22), (.15, 19, 18), (.4, 16, 15), (.7, 14.5, 13.5), (.94, 12.5, 12), (1, 6, 6)), (0, .15, .32, .50, .67, .84, 1), FUR, 'Hips', 8, 1., 3, .03)
G = Part('Bracelet_Tail', 'Bracelets', TT.at(.56)[0], 'Tail_03')
cuff(G, TT.at(.50)[0], TT.at(.63)[0], (18.5 * K, 17.5 * K), GOLD, ('gold', 3), 10, 1., marks=6)
result = build(['Eyelids', 'Claws_R', 'Claws_L'])