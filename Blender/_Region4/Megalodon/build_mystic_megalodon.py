"""Builds the Mystic Abyssal Megalodon: a shark of stone plates with cyan runes and cyan fire in its mouth. 1 unit = 1 stud, faces -Y.
P(dx, sx, gy): pixels of the reference: dx from the middle of the FRONT view, sx across the SIDE view (nose to tail), gy down. It floats."""
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = BL + r"\_Region4\Megalodon", 'Mystic_Megalodon', 'MM_', 'Mystic_Megalodon_Root'
PAL = {
    'navy':  ('101636', '18214e', '222f68', '34458a'),
    'gap':   ('070a1a', '0b1028', '101736', '172046'),
    'stone': ('565c68', '7c8492', 'a2aab6', 'c8ced6'),
    'tooth': ('6c7078', '989ea6', 'c0c6cc', 'e2e6ea'),
    'maw':   ('064a5c', '0a7c92', '10a8c0', '30d4e8'),
}
MATERIAL = {'navy': 'MM_Navy_Stone', 'gap': 'MM_Dark_Seams', 'stone': 'MM_Blue_Gray_Underside', 'tooth': 'MM_Teeth', 'maw': 'MM_Mouth_Glow'}
GLOW = {'maw': .75}
GRAD = {'rune': ('MM_Runes', [(0, '08a8cc'), (.55, '18d4ee'), (1, 'a8fcff')], (-1., .3)),
        'fire': ('MM_Energy', [(0, '0898c4'), (.5, '1ed8ee'), (1, 'd8ffff')], (-1., .5)),
        'eye':  ('MM_Eyes', [(0, '06a0c8'), (.5, '30e4f8'), (1, 'f0ffff')], (-1., .3))}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
exec(open(BL + r"\_Kit\shapes_kit.py", encoding="utf-8").read())
K = .0135


def P(dx, sx, gy):
    return V((dx * K, (sx - 760) * K, (972 - gy) * K))


NAVY = lambda d=0.: tone('navy', 0, 3, 1.45 + d, .9, .25)
GAP, STONE, TOOTH, MAW = tone('gap', 0, 3, 1.2, .8), tone('stone', 0, 3, 1.7, 1.0, .3), tone('tooth', 0, 3, 2., .9), tone('maw', 0, 3, 1.6, .9)
SIDES = ((-1, 'R'), (1, 'L'))
Z = random.Random(11)
EMPTIES.append(('Anim_Corpo', P(0, 700, 812), ROOT))

# ================================================================ body: a dark core with stone plates
XS = (592, 640, 700, 760, 820, 890, 960, 1020, 1072)
CZ = (815, 809, 809, 812, 815, 821, 827, 830, 831)
HH = (64, 74, 74, 67, 53, 36, 23, 16, 14)
WW = (74, 84, 86, 78, 61, 41, 25, 16, 11)
TC = Curve([P(0, x, z) for x, z in zip(XS, CZ)])
XF = lambda px: float(np.interp(px, XS, [k / 8 for k in range(9)]))
CUTPX = (592, 690, 770, 845, 905, 960, 1015, 1072)
NAMES = ['Spine_01', 'Spine_02', 'Spine_03', 'Tail_01', 'Tail_02', 'Tail_03', 'Tail_04']
PT, SK = chain(NAMES, 'Body', TC, [(k / 8, (HH[k] - 4) * K, (WW[k] - 4) * K) for k in range(9)], [XF(q) for q in CUTPX], GAP, 'Anim_Corpo', 12, 1., 3, .02)
by = lambda px: PT[max(i for i in range(7) if CUTPX[i] <= px + .01)]
ROWS = (592, 642, 690, 732, 770, 808, 845, 875, 905, 932, 960, 988, 1015, 1043, 1072)
for j, (a, b) in enumerate(zip(ROWS, ROWS[1:])):
    q = by(a)
    h = (8, 9, 9, 9, 8, 8, 7, 6.5, 6, 5.5, 5, 5, 4.5, 4.5)[j] * K
    big = a < 900
    cuts = ((-24, 24, 1), (24, 78, 1), (78, 122, 1)) if j % 2 == 0 else ((0, 48, 1), (48, 94, 1), (94, 122, 0))
    if not big:
        cuts = ((-38, 38, 1), (38, 122, 1)) if j % 2 == 0 else ((0, 66, 1), (66, 122, 1))
    for lo, hi, n in cuts:
        for s in (-1, 1):
            if lo < 0 and s < 0:
                continue
            g = Z.uniform(.8, 1.15)
            slab(q, SK, XF(a) + .001, XF(b) - .001, *(sorted((s * (lo + 1.2), s * (hi - 1.2)))), h * g, NAVY(Z.uniform(-.45, .35)), 2 if hi - lo > 50 and big else 1)
    for lo, hi in ((123, 178), (182, 237)) if big and j % 2 else ((123, 237),):
        slab(q, SK, XF(a) + .001, XF(b) - .001, lo, hi, h * .8, STONE, 2)


def sk(px, deg):
    return SK.at(XF(px), deg)


for px, deg, key, sz in ((622, 52, 'zig', 13), (664, 28, 'key', 14), (664, 62, 'hook', 12), (712, 50, 'cee', 15), (752, 62, 'dash', 10), (790, 34, 'flag', 13), (790, 66, 'key', 12), (828, 50, 'hook', 12), (890, 50, 'zig', 11),
                         (946, 60, 'hook', 8), (974, 40, 'zig', 7), (1030, 60, 'cee', 7), (1058, 55, 'diamond', 7), (712, 98, 'arrow', 11)):
    for s in (-1, 1):
        p, n, t = sk(px, s * deg)
        rune_on(by(px), by(px), p + n * 1.2, -n, key, sz * K, 4.0 * K if sz > 9 else 2.9 * K)
for path, w in (([(735, 60), (737, 88), (733, 118)], 3.4), ([(771, 74), (786, 96), (772, 118)], 3.6), ([(809, 78), (797, 95), (786, 96)], 3.2), ([(846, 46), (848, 80)], 3.0), ([(906, 40), (908, 78)], 2.6), ([(691, 92), (693, 120)], 3.0)):
    for s in (-1, 1):                                       # light in the seams
        stripe(by(path[len(path) // 2][0]), Skin(TC, [(x, h + 5 * K, w_ + 5 * K) for x, h, w_ in SK.r]), [(XF(x), s * a) for x, a in path], w * K, 'rune' and rows_grad('rune', [.4, .7, 1, .7, .4], 4), .05)
for s in (-1, 1):                                           # gills
    for k in range(4):
        x = 604 + 9 * k
        p, n, t = sk(x, s * 80)
        c, nn = ray(PT[0], p + n * 1.2, -n)
        if c:
            rune(PT[0], c, nn, [[(-.25, 1), (.1, .2), (0, -1)]], 13 * K, 3.4 * K)

# ================================================================ spikes on the back and sides
for a, b, r, col in (((640, 742), (640, 704), 11, 'n'), ((668, 734), (682, 709), 9, 's'), ((783, 752), (792, 716), 8, 's'), ((822, 768), (850, 735), 11, 'n'), ((906, 792), (950, 756), 12, 'n'),
                     ((966, 808), (992, 797), 6, 's'), ((1024, 818), (1045, 788), 8, 'n'), ((868, 780), (880, 758), 6, 's')):
    horn(by(a[0]), P(0, a[0], a[1] + 6), P(0, *b), r * K, NAVY(.2) if col == 'n' else STONE, .6)
for s in (-1, 1):
    for px, deg, L, r, col in ((622, 38, 20, 8, 'n'), (664, 46, 18, 7, 's'), (668, 88, 30, 10, 's'), (748, 40, 18, 7, 'n'), (814, 44, 17, 6, 's'), (862, 70, 20, 7, 'n'), (936, 62, 13, 5, 's'), (846, 118, 16, 6, 's')):
        p, n, t = sk(px, s * deg)
        horn(by(px), p, p + (n * .75 + t * .66).normalized() * (L + 8) * K, r * K, NAVY(.3) if col == 'n' else STONE, .8, t)

# ================================================================ fins
DF = Part('Dorsal_Fin', 'Fins', P(0, 745, 752), 'Spine_02')
blade(DF, P(0, 716, 752), P(0, 782, 752), P(0, 744, 692), P(0, 790, 692), (1, 0, 0), 13 * K, 9 * K, NAVY(.1))
blade(DF, P(0, 740, 740), P(0, 774, 740), P(0, 764, 666), P(0, 784, 666), (1, 0, 0), 7 * K, 5 * K, GAP)
blade(DF, P(0, 742, 694), P(0, 800, 686), P(0, 764, 662), P(0, 792, 662), (1, 0, 0), 9 * K, 6 * K, NAVY(.3))
hull(DF, [P(d, x, z) for d, x, z in ((6, 764, 663), (-6, 764, 663), (6, 790, 663), (-6, 790, 663), (0, 760, 664), (0, 796, 664), (0, 800, 632))], NAVY(.1), 3)
blade(DF, P(0, 702, 742), P(0, 722, 746), P(0, 718, 714), P(0, 736, 718), (1, 0, 0), 10 * K, 8 * K, STONE)
blade(DF, P(0, 720, 711), P(0, 738, 715), P(0, 738, 674), P(0, 748, 684), (1, 0, 0), 8 * K, 6 * K, STONE)
for s, side in SIDES:
    rune_on(DF, DF, P(s * 90, 764, 718), (-s, 0, 0), 'key', 18 * K, 4.2 * K)
    up = V((s * .55, 0, .84))
    F = Part('Pectoral_Fin_%s' % side, 'Fins', P(s * 72, 690, 834), 'Spine_01')
    blade(F, P(s * 66, 655, 834), P(s * 66, 722, 822), P(s * 116, 712, 886), P(s * 116, 758, 860), up, 17 * K, 11 * K, NAVY(.15))
    blade(F, P(s * 60, 656, 846), P(s * 60, 700, 850), P(s * 108, 706, 892), P(s * 108, 742, 876), up, 12 * K, 7 * K, NAVY(-.5))
    F2 = Part('Pectoral_Fin_Tip_%s' % side, 'Fins', P(s * 116, 736, 874), F.name)
    blade(F2, P(s * 115, 712, 888), P(s * 115, 762, 862), P(s * 152, 758, 918), P(s * 152, 790, 896), up, 10.5 * K, 7 * K, NAVY(.3))
    n = up * K
    hull(F2, [P(s * 151, 760, 919) + n * 5, P(s * 151, 760, 919) - n * 5, P(s * 151, 790, 896) + n * 5, P(s * 151, 790, 896) - n * 5, P(s * 160, 778, 912) + n * 7, P(s * 160, 778, 912) - n * 6, P(s * 194, 824, 942)], NAVY(0), 3)
    for q, c, key, sz in ((F, (92, 704, 852), 'key', 15), (F2, (131, 754, 888), 'zig', 11), (F2, (155, 778, 912), 'hook', 9)):
        rune_on(q, q, P(s * c[0], c[1], c[2]) + up, -up, key, sz * K, 3.8 * K, (0, -.6, .8))
    F = Part('Pelvic_Fin_%s' % side, 'Fins', P(s * 28, 890, 846), 'Tail_01')
    blade(F, P(s * 26, 868, 846), P(s * 26, 914, 842), P(s * 46, 914, 868), P(s * 46, 936, 862), up, 9 * K, 5 * K, NAVY(.2))
    hull(F, [P(s * 45, 914, 868) + n * 3, P(s * 45, 914, 868) - n * 3, P(s * 45, 936, 862) + n * 3, P(s * 45, 936, 862) - n * 3, P(s * 62, 964, 884)], NAVY(0), 3)
AF = Part('Anal_Fin', 'Fins', P(0, 872, 858), 'Tail_01')
horn(AF, P(0, 862, 852), P(0, 900, 892), 15 * K, NAVY(0), .5)
TF = [Part('Tail_Fin_Upper', 'Tail', P(0, 1070, 826), 'Tail_04'), Part('Tail_Fin_Upper_Tip', 'Tail', P(0, 1112, 742), 'Tail_Fin_Upper'), Part('Tail_Fin_Lower', 'Tail', P(0, 1072, 838), 'Tail_04')]
X = (1, 0, 0)
blade(TF[0], P(0, 1052, 822), P(0, 1106, 822), P(0, 1066, 786), P(0, 1112, 790), X, 13 * K, 10 * K, NAVY(0))
blade(TF[0], P(0, 1070, 784), P(0, 1116, 788), P(0, 1088, 742), P(0, 1130, 754), X, 10 * K, 8 * K, NAVY(.3))
blade(TF[0], P(0, 1062, 788), P(0, 1078, 792), P(0, 1074, 764), P(0, 1086, 768), X, 8 * K, 6 * K, STONE)
blade(TF[1], P(0, 1087, 740), P(0, 1132, 754), P(0, 1104, 712), P(0, 1140, 724), X, 8.5 * K, 7 * K, NAVY(.1))
hull(TF[1], [P(d, x, z) for d, x, z in ((6, 1106, 710), (-6, 1106, 710), (6, 1140, 723), (-6, 1140, 723), (0, 1101, 712), (0, 1145, 724), (3, 1140, 700), (-3, 1140, 700), (0, 1180, 680))], NAVY(.3), 3)
blade(TF[2], P(0, 1054, 838), P(0, 1106, 830), P(0, 1078, 868), P(0, 1122, 858), X, 12 * K, 9 * K, NAVY(.2))
hull(TF[2], [P(d, x, z) for d, x, z in ((7, 1080, 869), (-7, 1080, 869), (7, 1118, 860), (-7, 1118, 860), (0, 1075, 868), (0, 1124, 860), (4, 1122, 892), (-4, 1122, 892), (0, 1164, 910))], NAVY(0), 3)
for s in (-1, 1):
    for q, x, z, key, sz in ((TF[0], 1084, 806, 'hook', 10), (TF[0], 1100, 772, 'diamond', 11), (TF[1], 1112, 733, 'vee', 12), (TF[1], 1134, 712, 'flag', 9), (TF[2], 1088, 850, 'cee', 10), (TF[2], 1118, 876, 'arrow', 9)):
        rune_on(q, q, P(s * 90, x, z), (-s, 0, 0), key, sz * K, 3.6 * K)

# ================================================================ head
HD = Part('Head', 'Head', P(0, 606, 812), 'Spine_01')
hull(HD, mirror(P(27, 463, 795), P(29, 463, 806), P(24, 468, 784), P(36, 482, 818), P(48, 520, 772), P(62, 556, 798), P(72, 602, 796), P(66, 602, 760), P(40, 602, 738), P(0, 602, 734), P(30, 540, 752), P(0, 540, 749), P(66, 570, 822), P(70, 606, 834), P(50, 520, 828)), NAVY(-.3), 3)
for s in (-1, 1):                                           # plates of the skull
    hull(HD, [P(s * a, b, c) for a, b, c in ((2, 498, 771), (26, 492, 776), (36, 536, 761), (28, 548, 752), (2, 548, 746), (30, 496, 790), (42, 534, 775))], NAVY(.25), 3)
    hull(HD, [P(s * a, b, c) for a, b, c in ((2, 552, 744), (30, 552, 750), (44, 566, 757), (46, 600, 748), (24, 604, 730), (2, 604, 727), (2, 560, 742))], NAVY(.05), 3)
    hull(HD, [P(s * a, b, c) for a, b, c in ((46, 556, 762), (58, 552, 777), (74, 606, 776), (66, 606, 754), (50, 570, 756), (68, 574, 780))], NAVY(.3), 3)
    hull(HD, [P(s * a, b, c) for a, b, c in ((34, 504, 794), (53, 530, 788), (67, 562, 784), (70, 566, 795), (57, 534, 799), (38, 506, 802), (50, 540, 782))], NAVY(-.1), 3)       # brow
    hull(HD, [P(s * a, b, c) for a, b, c in ((40, 494, 812), (54, 524, 808), (70, 566, 810), (73, 604, 806), (74, 606, 832), (68, 570, 826), (54, 524, 826), (40, 492, 820))], NAVY(.1), 3)     # cheek
    hull(HD, [P(s * a, b, c) for a, b, c in ((30, 474, 814), (44, 494, 819), (58, 526, 826), (70, 568, 826), (70, 590, 834), (58, 530, 834), (42, 494, 828), (28, 476, 821))], STONE, 3)       # gum
    horn(HD, P(s * 43, 503, 803), P(s * 54, 520, 778), 9 * K, STONE, .8)
    horn(HD, P(s * 20, 520, 768), P(s * 24, 536, 748), 7 * K, STONE if s > 0 else STONE, .8)
    horn(HD, P(s * 46, 586, 754), P(s * 58, 602, 730), 8 * K, NAVY(.3), .8)
    for x, y, z, key, sz in ((22, 522, 700, 'key', 11), (24, 582, 700, 'zig', 12), (18, 566, 700, 'cee', 8)):
        rune_on(HD, HD, P(s * x, y, z), (0, 0, -1), key, sz * K, 3.6 * K, (0, 1, 0))
    rune_on(HD, HD, P(s * 140, 588, 772), (-s, 0, 0), 'hook', 11 * K, 3.8 * K)
    rune_on(HD, HD, P(s * 140, 592, 818), (-s, 0, 0), 'cee', 8 * K, 3.2 * K)
hull(HD, mirror(P(24, 462, 797), P(20, 461, 806), P(28, 476, 815), P(22, 474, 788)), NAVY(.35), 3)
horn(HD, P(0, 574, 748), P(0, 590, 716), 9 * K, STONE, .7)
hull(HD, mirror(P(26, 476, 820), P(52, 530, 832), P(62, 590, 838), P(0, 476, 818), P(0, 596, 822), P(20, 476, 816), P(50, 590, 818)), MAW, 3)     # roof of the mouth


def teeth(part, path, up, lens, r, first=.5):
    """a gum that follows the edge of the mouth from one side to the other (path = half, from the middle), with the teeth set along its middle.
    up = 1 for teeth that point up, -1 down"""
    q = [V(p) for p in path]
    q = [V((-p.x, p.y, p.z)) for p in q[:0:-1]] + q
    out = []
    for i, p in enumerate(q):
        t = (q[min(i + 1, len(q) - 1)] - q[max(i - 1, 0)]).normalized()
        n = t.cross(V((0, 0, 1))).normalized()                  # across the gum
        out.append([p + n * w * K + V((0, 0, up * h * K)) for w, h in ((-6, -7), (6, -7), (6.5, -1), (-6.5, -1), (3.6, 2), (-3.6, 2))])
    for a, b in zip(out, out[1:]):
        hull(part, a + b, STONE, 2)
    half = q[len(path) - 1:]
    l = [0]
    for a, b in zip(half, half[1:]):
        l.append(l[-1] + (b - a).length)
    m = len(lens)
    step = (l[-1] - 3 * K) / (m - .5 + first)
    for k, L in enumerate(lens):
        x = step * (k + first)
        i = max(j for j in range(len(half) - 1) if l[j] <= x)
        p = half[i].lerp(half[i + 1], (x - l[i]) / (l[i + 1] - l[i]))
        t = (half[i + 1] - half[i]).normalized()
        w = min(r * K * (.62 + .38 * L / max(lens)), step * .47)
        for s in (-1, 1):
            f = V((s, 1, 1))
            c = V((p.x * f.x, p.y, p.z))
            horn(part, c, c + V((-s * .012, 0, up * (L + 2) * K)), w, TOOTH, 1, V((t.x * f.x, t.y, 0)))


teeth(HD, [P(*p) for p in ((0, 469, 817), (15, 470, 817), (26, 476, 819), (36, 490, 822), (45, 508, 826), (54, 530, 830), (61, 556, 833), (66, 584, 836))], -1, (15, 12, 17, 13, 17, 13, 16, 12, 14, 11, 12, 9), 6)
EY, LD = Part('Eyes', 'Eyes', HD.origin, 'Head'), Part('Eyelids', 'Eyes', HD.origin, 'Head')
for s, _ in SIDES:
    d = V((s * .80, -.58, .14)).normalized()
    c, _n = ray(HD, P(s * 57, 543, 803) + d * 1.5, -d)
    eye(EY, LD, c, d, (10.5 * K, 6.2 * K), s, .42, [(1.45, ('gap', 0), 0, 0), (1, ('eye', Same(.3)), 0, 0), (.66, ('eye', Same(1)), 0, 0)], NAVY(0), back=.25, lift=.02)

# ================================================================ lower jaw, wide open at rest
JW = Part('Jaw_Lower', 'Jaw', P(0, 600, 842), 'Head')
hull(JW, mirror(P(24, 530, 906), P(20, 528, 916), P(24, 546, 922), P(44, 566, 884), P(48, 574, 902), P(62, 598, 846), P(66, 610, 872), P(0, 528, 908), P(0, 526, 918), P(0, 548, 926), P(0, 612, 890)), STONE, 3)
for s in (-1, 1):                                           # blocks of the jaw
    hull(JW, [P(s * a, b, c) for a, b, c in ((2, 525, 904), (24, 528, 902), (28, 540, 898), (30, 550, 920), (22, 536, 926), (2, 532, 929), (2, 552, 928))], STONE, 3)
    hull(JW, [P(s * a, b, c) for a, b, c in ((30, 541, 896), (46, 563, 880), (54, 575, 894), (36, 553, 918), (50, 572, 906))], STONE, 3)
    hull(JW, [P(s * a, b, c) for a, b, c in ((48, 564, 879), (64, 594, 844), (74, 612, 850), (72, 612, 876), (54, 578, 897), (64, 598, 882))], STONE, 3)
hull(JW, mirror(P(20, 534, 903), P(40, 564, 879), P(58, 596, 845), P(0, 532, 904), P(0, 598, 856), P(0, 566, 893), P(20, 600, 872)), MAW, 3)
hull(JW, mirror(P(10, 546, 895), P(16, 570, 878), P(14, 594, 858), P(0, 544, 893), P(0, 572, 872), P(0, 594, 852), P(10, 594, 866)), ('maw', 3), 3)     # tongue of energy
teeth(JW, [P(*p) for p in ((0, 531, 902), (13, 531, 902), (23, 535, 899), (33, 548, 891), (43, 563, 879), (52, 579, 863), (60, 595, 846))], 1, (14, 11, 17, 12, 17, 12, 15, 11, 11, 8), 6)

# ================================================================ cyan energy
FLAMES = [('Mouth_Energy_1', 'Head', (10, 556, 856), (4, 462, 858), 15, 1), ('Mouth_Energy_2', 'Head', (-14, 560, 864), (-20, 492, 874), 10, -1), ('Mouth_Energy_3', 'Head', (0, 566, 846), (12, 500, 842), 8, 1),
          ('Dorsal_Energy', 'Spine_02', (0, 766, 748), (0, 806, 730), 8, 1), ('Tail_Energy', 'Tail_Fin_Upper', (0, 1100, 822), (0, 1152, 788), 11, 1), ('Rear_Energy', 'Tail_02', (0, 936, 850), (0, 986, 872), 8, -1)]
for s, side in SIDES:
    FLAMES += [('Fin_Energy_' + side, 'Pectoral_Fin_' + side, (s * 92, 738, 850), (s * 118, 792, 838), 9, 1), ('Belly_Energy_' + side, 'Spine_02', (s * 56, 690, 866), (s * 72, 720, 906), 8, -1)]
for nm, par, a, b, w, k in FLAMES:
    q = Part(nm, 'Mouth_VFX' if 'Mouth' in nm else 'Energy_VFX', P(*a), par)
    a, b = P(*a), P(*b)
    d = b - a
    s_ = d.cross(V((1, 0, 0))).normalized() * d.length * .13 * k
    c = Curve([a, a.lerp(b, .3) + s_, a.lerp(b, .62) - s_ * .8, b + s_ * .7], (1, 0, 0), 6)
    xs = (0, .14, .32, .5, .68, .84, 1)
    tube(q, c, [(x, w * K * .38 * g, w * K * g) for x, g in zip(xs, (.35, 1, .72, 1.05, .62, .5, .03))], rows_grad('fire', (1, .85, .6, .7, .45, .3, .1), 5), 5)
    for x, g in ((.34, .5), (.62, .4)):                     # small tongues that break away
        p, t, u, v = c.at(x)
        e = v * (1 if x < .5 else -1)
        tube(q, Curve([p, p + (t * .5 + e * .5) * d.length * .2, p + (t * .95 + e * .35) * d.length * .36], (1, 0, 0), 4), [(0, w * K * .25, w * K * .5), (.5, w * K * .2, w * K * .36), (1, .006, .006)], rows_grad('fire', (.7, .5, .15), 4), 4)

HIDE = ['Eyelids']
for j in range(12):
    p = Part('Energy_%02d' % (j + 1), 'Attack_VFX', V((0, 0, .2)), ROOT)
    drop(p, .07 + .025 * (j % 3), 'fire', 1, 2.2)
    HIDE.append(p.name)
p = Part('Bite_Shock', 'Attack_VFX', V((0, 0, 0)), ROOT)
torus(p, p.origin, (0, 1, 0), 1.0, .06, ('fire', Same(.6)), 18, 4, .03)
for k in range(10):
    a = 2 * pi * k / 10
    o = V((cos(a), 0, sin(a)))
    feather(p, o * .08, o * (.95 if k % 2 else .55) + V((0, .15, 0)), .12, .06, (0, 1, 0), 'fire', 1.05, .4)
HIDE.append(p.name)
p = Part('Bite_Slash', 'Attack_VFX', V((0, 0, 0)), ROOT)    # crescent, open to the front view
for m, v in ((1, 1.), (.8, .55)):
    tube(p, Curve([V((1.25 * m * sin(a), -.25 * cos(a), -1.25 * m * cos(a) + .5)) for a in (-1.35, -.8, 0, .8, 1.35)], (0, 1, 0), 6), [(0, .01, .01), (.25, .05, .12), (.5, .07, .20), (.75, .05, .12), (1, .01, .01)], rows_grad('fire', (.3, v, 1, v, .3), 5), 5)
HIDE.append(p.name)
result = build(HIDE)