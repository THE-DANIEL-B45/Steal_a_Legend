"""Builds the Arcane Merman (Triton): a Roblox figure with long blue hair, fin ears, a navy and gold outfit, a fish tail and a golden trident.
1 unit = 1 stud, faces -Y. P(dx, sx, gy): pixels of the reference: dx from the middle of the FRONT view, sx across the SIDE view, gy down."""
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = BL + r"\_Region4\Triton", 'Arcane_Merman', 'AM_', 'Arcane_Merman_Root'
PAL = {
    'skin':  ('7690c0', '94aedc', 'b0c8ee', 'd2e4fc'),
    'hair':  ('121c58', '1a2a7a', '26409e', '3a5cc0'),
    'navy':  ('0b1130', '121a42', '1b2656', '28366e'),
    'gold':  ('9c6a1a', 'd29a2e', 'f0c250', 'ffe492'),
    'sash':  ('123a80', '1a50a8', '2468c8', '3c86e0'),
    'tail':  ('0d458c', '1460b4', '1e7cd2', '389ce8'),
    'cyan':  ('2a86c4', '46aae0', '70ccf0', 'a6eaff'),
    'white': ('b8b4aa', 'd8d4ca', 'ece8e0', 'ffffff'),
    'dark':  ('0a0f28', '10183a', '18224a', '22305e'),
}
MATERIAL = {'skin': 'AM_Icy_Skin', 'hair': 'AM_Royal_Blue_Hair', 'navy': 'AM_Navy_Cloth', 'gold': 'AM_Gold', 'sash': 'AM_Blue_Sash', 'tail': 'AM_Tail', 'cyan': 'AM_Fins', 'white': 'AM_White', 'dark': 'AM_Eye_Marks'}
GLOW = {}
GRAD = {'rune': ('AM_Runes', [(0, '1c8cd8'), (1, '48c8f8')], (-.6, .8)),
        'eye':  ('AM_Pink_Eyes', [(0, 'a81c98'), (.5, 'e84cd8'), (1, 'ffc4f8')], (-.8, .6)),
        'gem':  ('AM_Gem', [(0, '0c78b8'), (.5, '18b4e8'), (1, 'a8f4ff')], (-.6, .5)),
        'wave': ('AM_Magic', [(0, '1890d8'), (.5, '40d8f8'), (1, 'f0ffff')], (-.8, .7))}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
exec(open(BL + r"\_Kit\shapes_kit.py", encoding="utf-8").read())
K = .0109


def P(dx, sx, gy):
    return V((dx * K, (sx - 996) * K, (664 - gy) * K))


def px(*rows):
    return [(x, h * K, w * K) for x, h, w in rows]


SKIN, HAIR, NAVY, GOLD, SASH = tone('skin', 0, 3, 1.7, .8, .15), tone('hair', 0, 3, 1.4, 1.2, .35), tone('navy', 0, 3, 1.4, .9, .3), tone('gold', 0, 3, 1.7, 1.0, .2), tone('sash', 0, 3, 1.4, .9, .25)
TAILC, CYAN, WHITE = tone('tail', 0, 3, 1.4, 1.1, .3), tone('cyan', 0, 3, 1.6, 1.1, .3), tone('white', 1, 3, 2.2, .7, .1)
SIDES = ((-1, 'R'), (1, 'L'))
F = V((0, -1, 0))
EMPTIES.append(('Anim_Corpo', P(0, 1000, 420), ROOT))

# ================================================================ hips, belt and ornament
HP = Part('Hips', 'Body', P(0, 1000, 418), 'Anim_Corpo')
seg(HP, P(0, 1000, 446), P(0, 1000, 396), px((0, 40, 58), (.5, 46, 66), (1, 42, 61)), NAVY, n=16, p=.62)
band(HP, P(0, 1000, 419), (0, 0, 1), (43 * K, 62 * K), 20 * K, 8 * K, SASH, 16)
OR = Part('Waist_Ornament', 'Clothing', P(0, 948, 392), 'Hips')
for g, r in ((383, 9), (398, 7.5), (411, 6.5), (424, 7.5), (437, 6.5), (450, 6.5), (464, 9)):
    ball(OR, P(0, 943, g), (r * 1.05 * K, r * .8 * K, r * K), GOLD, 6, 4)
for s in (-1, 1):
    horn(OR, P(s * 4, 943, 400), P(s * 17, 943, 394), 5 * K, GOLD, 1)
    horn(OR, P(s * 4, 943, 464), P(s * 14, 943, 470), 4 * K, GOLD, 1)
horn(OR, P(0, 943, 382), P(0, 943, 366), 6 * K, GOLD, 1)
for x in (-7, 0, 7):
    seg(OR, P(x * .5, 943, 472), P(x * 1.35, 943 - (x == 0) * 2, 520 - abs(x)), px((0, 4, 3.2), (.6, 6, 4.6), (1, 5, 4.6)), WHITE, n=5)

# ================================================================ the skirt of the coat, in two halves
for s, side in SIDES:
    q = Part('Skirt_' + side, 'Clothing', P(s * 50, 1004, 410), 'Hips')
    ph = (32, 52, 74, 98, 122, 148, 176)
    hem = (482, 512, 532, 546, 552, 548, 530)
    G = []
    for u in (0, .3, .62, .90, 1):
        row = []
        for a, h in zip(ph, hem):
            r = rad(a)
            row.append(P(s * (64 + 44 * u ** .8) * sin(r), 1001 - (45 + 32 * u ** .8) * cos(r), 408 + (h - 408) * u))
        G.append(row)
    sheet(q, G, .05, lambda i, k, sd: ('sash', 2) if i == 3 and sd != 2 else ('gold', 2) if i == 3 else ('navy', R.choice((1, 1, 2))))
    tube(q, Curve([p + V((0, 0, -.01)) for p in G[-1]], (0, 0, 1), 8), px((0, 2.4, 2.4), (.5, 3, 3), (1, 2.4, 2.4)), GOLD, 5)
    tube(q, Curve([r[0] for r in G], F, 5), px((0, 3, 5), (.5, 3, 5.5), (1, 2.4, 2.4)), SASH, 5)
    tube(q, Curve([r[0] + V((-s * .06, -.015, 0)) for r in G], F, 5), px((0, 1.6, 1.6), (.5, 1.8, 1.8), (1, 1.6, 1.6)), GOLD, 4)
    for k in (1, 2, 3, 4, 5):                               # little waves over the hem
        c = (G[2][k] + G[3][k]) / 2
        n = V((c.x, c.y - P(0, 1001, 0).y, .25)).normalized()
        rune(q, c + n * .02, n, [[(-1, -.8), (-.5, .5), (.3, .8), (.7, .1), (.2, -.35), (-.05, .1)]], 9 * K, 3 * K, col=CYAN and 'rune', lift=.02, th=.04)

# ================================================================ chest
CH = Part('Chest', 'Body', P(0, 1000, 396), 'Hips')
seg(CH, P(0, 1000, 402), P(0, 998, 278), px((0, 39, 58), (.12, 37, 55), (.35, 38, 55), (.62, 42, 62), (.85, 42, 65), (1, 34, 56)), NAVY, n=16, p=.55)
hull(CH, mirror(P(6, 955, 290), P(20, 953, 312), P(27, 955, 345), P(24, 960, 380), P(0, 951, 318), P(0, 952, 350), P(0, 960, 386), P(14, 950, 330), P(12, 953, 366), P(20, 962, 384), P(0, 960, 285)), SKIN, 2)
for s in (-1, 1):
    hull(CH, [P(s * a, b, g) for a, b, g in ((2, 950, 303), (21, 952, 309), (25, 953, 328), (13, 947, 331), (2, 949, 328), (12, 947, 312))], SKIN, 2)
    for g, w in ((341, 12), (355, 11), (369, 10)):
        hull(CH, [P(s * a, b, g + c) for a, b, c in ((1.2, 951, -5.5), (w, 952, -5.5), (w, 953, 5.5), (1.2, 951.5, 5.5), (w * .7, 949.3, 3), (3, 949.3, 3), (w * .7, 949.3, -3), (3, 949.3, -3))], SKIN, 2)
    hull(CH, [P(s * a, b, g) for a, b, g in ((8, 953, 288), (24, 952, 312), (33, 955, 350), (30, 961, 388), (40, 958, 380), (44, 953, 340), (40, 951, 300), (24, 956, 280))], NAVY, 2)       # edge of the vest
    tube(CH, Curve([P(s * 34, 985, 270), P(s * 24, 960, 279), P(s * 12, 951, 288), P(0, 947, 297)], F, 5), px((0, 3.2, 4), (.6, 3.6, 4.6), (1, 3.6, 4.6)), GOLD, 5)
    for pts in (((8, 950, 392), (22, 953, 380), (32, 957, 368), (48, 960, 365)), ((47, 960, 365), (57, 982, 366), (56, 1022, 368), (30, 1040, 370), (0, 1041, 370))):
        tube(CH, Curve([P(s * a, b, g) for a, b, g in pts], F if pts[0][0] == 8 else (0, 0, 1), 5), px((0, 2.6, 3.4), (.5, 3, 3.6), (1, 2.6, 3.4)), GOLD, 5)
hull(CH, [P(a, b, g) for a, b, g in ((-15, 946, 285), (15, 946, 285), (0, 945, 304), (-9, 942, 286), (9, 942, 286), (0, 941, 297), (0, 951, 290))], GOLD, 2)

# ================================================================ head
HD = Part('Head', 'Head', P(0, 1000, 274), 'Chest')
seg(HD, P(0, 1000, 290), P(0, 998, 262), px((0, 24, 26), (1, 22, 24)), SKIN, n=10)
seg(HD, P(0, 996, 270), P(0, 996, 168), px((0, 38, 34), (.05, 43, 39), (.22, 46, 43), (.8, 46, 43), (1, 38, 36)), SKIN, n=16, p=.45)
hull(HD, mirror(P(4, 950, 235), P(0, 950, 220), P(0, 945, 234), P(0, 950, 238)), SKIN, 2)
EY, LD, BW = (Part(n, 'Eyes', HD.origin, 'Head') for n in ('Eyes', 'Eyelids', 'Eyebrows'))
for s, _ in SIDES:
    d = V((s * .08, -1, 0)).normalized()
    c, _n = ray(HD, P(s * 21, 700, 223), (0, 1, 0))
    q = K
    eye(EY, LD, c, d, (11.5 * q, 6.4 * q), s, .36, [(1, ('dark', 0), s * 1.2 * q, 3.4 * q, (14 * q, 8.6 * q)), (1, ('white', 2), 0, 0), (1, ('eye', Same(.25)), -s * .5 * q, 0, (6.8 * q, 6.6 * q)), (1, ('eye', Same(.6)), -s * .5 * q, -1.8 * q, (4.8 * q, 3.8 * q)), (1, ('dark', 0), -s * .5 * q, .4 * q, (2.4 * q, 3.4 * q)), (1, ('white', 3), 2 * q, 3 * q, (1.9 * q, 1.9 * q))], SKIN, back=.10, lift=.006, step=.007)
    hull(EY, [c + V((s * a * q, -.012 + b, g * q)) for a, b, g in ((9, 0, 5), (17, .01, 9), (21, .02, 12), (15, .01, 2), (9, -.02, 8), (15, -.02, 6))], ('dark', 1), 2)      # mark at the corner
    hull(BW, [P(s * a, b, g) for a, b, g in ((4, 948, 220), (6, 948, 213), (22, 948, 208), (39, 950, 201), (37, 950, 207), (20, 948, 215), (12, 944.5, 214), (28, 945, 208))], ('hair', 0), 2)
panel(HD, [P(x, 948.6 + abs(x) * .03, g) for x, g in ((-15, 247.5), (-5, 248.5), (8, 247.5), (20, 242.5), (17, 249), (9, 254.5), (-4, 255), (-12, 252))], .02, F, ('dark', 1))
panel(HD, [P(x, 947.4 + abs(x) * .03, g) for x, g in ((-12.5, 248.7), (-4, 249.7), (8, 248.7), (17.5, 244.8), (15, 248.8), (8, 253), (-4, 253.4), (-10.5, 251.2))], .02, F, ('white', 3))

# ================================================================ hair: a cap with the fringe, and sections that move
HC = Part('Hair_Cap', 'Hair', HD.origin, 'Head')
BL_ = ((0, .72), (.3, 1), (.62, .86), (.86, .52), (1, .04))
hull(HC, mirror(P(0, 948, 178), P(40, 950, 182), P(54, 970, 196), P(56, 990, 258), P(50, 1040, 268), P(0, 1050, 270), P(64, 1000, 200), P(56, 1040, 200), P(0, 1062, 206), P(46, 985, 150), P(42, 1025, 154), P(0, 990, 140), P(0, 1040, 154), P(26, 962, 154), P(0, 956, 152)), HAIR, 3)


def tuft(part, pts, w, t, up):
    lock(part, [P(*p) for p in pts], w * K, t * K, HAIR, up=up, n=6, shape=BL_)


for pts, w, t in (([(-6, 960, 150), (-14, 938, 166), (-16, 936, 190), (-10, 938, 214)], 12, 8), ([(-14, 966, 148), (-34, 942, 162), (-42, 940, 190), (-38, 943, 224)], 13, 8), ([(4, 960, 149), (14, 936, 164), (18, 934, 196), (12, 938, 230)], 13, 8),
                  ([(14, 964, 149), (32, 940, 162), (40, 940, 194), (35, 943, 226)], 13, 8), ([(-26, 976, 152), (-54, 956, 172), (-58, 954, 210), (-52, 957, 252)], 13, 9), ([(26, 976, 152), (54, 956, 172), (59, 954, 214), (52, 957, 256)], 13, 9),
                  ([(-30, 966, 158), (-52, 942, 166), (-62, 938, 178), (-66, 940, 192)], 10, 7), ([(30, 966, 156), (56, 944, 164), (68, 942, 178), (72, 944, 194)], 10, 7)):
    tuft(HC, pts, w, t, F)
for pts, w, t in (([(-2, 982, 152), (0, 968, 126), (6, 964, 116), (14, 962, 114)], 15, 11), ([(4, 990, 150), (20, 980, 128), (34, 976, 126), (46, 976, 134)], 14, 9), ([(-6, 996, 150), (-26, 984, 132), (-40, 980, 136), (-50, 978, 148)], 14, 9)):
    tuft(HC, pts, w, t, F)
for s in (-1, 1):                                           # crown
    for pts, w, t in (([(6, 1000, 146), (44, 1000, 146), (70, 1000, 168), (84, 1000, 180)], 18, 9), ([(6, 1010, 144), (38, 1036, 146), (62, 1050, 172), (78, 1056, 188)], 19, 10), ([(20, 990, 160), (62, 990, 178), (74, 994, 200), (92, 1000, 216)], 16, 9), ([(4, 1020, 146), (18, 1062, 152), (28, 1084, 180), (36, 1092, 200)], 20, 10)):
        tuft(HC, [(s * a, b, g) for a, b, g in pts], w, t, (s * .4, .2, .8))
ROWS = ((206, 1050, 1.0), (268, 1072, 1.05), (332, 1078, .78))
for r, (g, y, wide) in enumerate(ROWS):                     # five columns, three rows, each hangs from the one above
    for c in range(5):
        x = (c - 2) * 27 * wide
        yy = y - abs(c - 2) * (13, 12, 10)[r]
        nm = 'Hair_%s_%d' % (('Upper', 'Middle', 'Lower')[r], c + 1)
        q = Part(nm, 'Hair', P(x, yy - 8, g), 'Hair_Cap' if r == 0 else 'Hair_%s_%d' % (('Upper', 'Middle')[r - 1], c + 1))
        e = 0 if c == 2 else (1 if c > 2 else -1)
        o = V((e * .5, 1, .2))
        ex = (abs(c - 2) * 7) * e
        L = 84 if r < 2 else 74 - abs(c - 2) * 12
        tuft(q, [(x, yy - 12, g - 16), (x + ex, yy + 10, g + L * .28), (x + ex * 1.4, yy + 8, g + L * .62), (x + ex * 2.4 + e * 3, yy + 26 + 4 * (c % 2), g + L)], 21 * wide, 13, o)
        tuft(q, [(x + 9, yy - 14, g - 10), (x + 13 + ex, yy + 4, g + L * .3), (x + 11 + ex * 1.2, yy + 4, g + L * .7), (x + 17 + ex * 1.6, yy + 15, g + L * 1.12)], 13 * wide, 11, o)
        if abs(c - 2) == 2:
            tuft(q, [(x, yy - 16, g - 8), (x + e * 12, yy - 14, g + 18), (x + e * 13, yy - 16, g + 38), (x + e * 27, yy - 14, g + 54)], 13 * wide, 10, o)
for s, side in SIDES:                                       # sections in front of the ears
    q = Part('Hair_Side_' + side, 'Hair', P(s * 52, 988, 204), 'Hair_Cap')
    tuft(q, [(s * 50, 990, 196), (s * 64, 984, 222), (s * 60, 984, 244), (s * 72, 988, 268)], 15, 10, (s, 0, .2))
    tuft(q, [(s * 52, 1008, 200), (s * 68, 1012, 232), (s * 66, 1014, 254), (s * 86, 1020, 274)], 17, 11, (s, .2, .2))

# ================================================================ fin ears and gold tassels
for s, side in SIDES:
    E = Part('Ear_Fin_' + side, 'Ears_Fins', P(s * 50, 984, 226), 'Head')
    web(E, [P(s * 52, 978, 214), P(s * 54, 980, 224), P(s * 54, 980, 233), P(s * 52, 978, 242)], [P(s * 104, 1022, 205), P(s * 98, 1026, 224), P(s * 88, 1022, 241), P(s * 72, 1006, 254)], [CYAN, CYAN, tone('cyan', 1, 3, 2.3, .8)], tone('cyan', 0, 2, 1., .8), .06, .22, .04)
    T = Part('Earring_' + side, 'Clothing', P(s * 54, 972, 238), 'Head')
    seg(T, P(s * 54, 972, 236), P(s * 55, 972, 272), px((0, 4, 3.5), (.12, 6, 5), (.2, 4.5, 4), (.3, 6, 6), (1, 9, 8.5)), GOLD, n=4)

# ================================================================ arms: the right one holds the trident
SWIRL = [[(-.1, -.15), (.2, -.05), (.12, .32), (-.35, .30), (-.55, -.10), (-.25, -.6), (.4, -.55), (.75, 0), (.55, .75), (-.1, 1)]]
CURL = [[(.05, .1), (-.2, .3), (-.5, 0), (-.2, -.5), (.4, -.4), (.6, .3), (.2, .95)]]
D = V((-.683, -.730, 0))
ARMS = {'R': ((-74, 1000, 288), (-100, 996, 368), (-142, 951, 357)), 'L': ((74, 1000, 288), (101, 998, 374), (118, 994, 440))}
for s, side in SIDES:
    a, b, c = (P(*p) for p in ARMS[side])
    U = Part('UpperArm_' + side, 'Arms', a, 'Chest')
    seg(U, a + V((0, 0, .14)), b + (b - a).normalized() * .08, px((0, 21, 19), (.1, 27, 26), (.5, 28, 28), (.9, 26, 26), (1, 21, 21)), SKIN, n=12, p=.55)
    L = Part('LowerArm_' + side, 'Arms', b, U.name)
    t = (c - b).normalized()
    up = F if s > 0 else V((0, 0, 1))
    seg(L, b - t * .06, c, px((0, 24, 24), (.5, 26, 26), (1, 23, 23)), SKIN, up=up, n=12, p=.55)
    ln = (c - b).length
    k = V((1, 0, 0)) if s > 0 else V((t.y, -t.x, 0)).normalized()
    for f0, f1, r, col in ((.12, .30, 32, GOLD), (.30, .78, 30, NAVY), (.78, .96, 33, GOLD)):
        seg(L, b + t * ln * f0, b + t * ln * f1, px((0, r - 2, r - 2), (.15, r, r), (.85, r, r), (1, r - 2, r - 2)), col, up=up, n=12, p=.55)
    H = Part('Hand_' + side, 'Arms', c, L.name)
    if s > 0:
        block_hand(H, c - t * .05, (.06, 0, -1), (-.35, -.94, 0), 23 * K, SKIN, 1.0)
    else:
        block_hand(H, c - D * .04, D, (.730, -.683, 0), 23 * K, SKIN, 1.0)
    d = V((s * .62, -.78, 0)).normalized()
    T = Part('Runes_%s' % side, 'Runic_Tattoos', a, U.name)
    for g, z, ln_, m in ((.18, 17, SWIRL, 1), (.52, 15, CURL, -1), (.80, 12, SWIRL, -1)):
        p = a.lerp(b, g)
        cc, nn = ray(U, p + d * 1.5, -d)
        rune(T, cc, nn, [[(x * m * s, y) for x, y in l] for l in ln_], z * K, 4.6 * K, col='rune', lift=.012, th=.04, v0=.4, v1=1)

# ================================================================ trident
G = P(-172, 0, 0).x, (P(*ARMS['R'][2]) + D * 23 * K * 1.42).y
TR = Part('Trident', 'Trident', V((P(*ARMS['R'][2]) + D * 23 * K * 1.42).to_tuple()), 'Hand_R')
X0, Y0 = TR.origin.x, TR.origin.y


def T(dx, gy, dy=0):
    return V((X0 + dx * K, Y0 + dy * K, (664 - gy) * K))


seg(TR, T(0, 592), T(0, 282), px((0, 8.5, 8.5), (1, 8.5, 8.5)), lambda i, c, n: ('navy', 1 + (i + int(c.z / .16)) % 2), n=8)
for k in range(9):
    drum(TR, T(0, 575 - 33 * k), (0, 0, 1), 9.2 * K, 3 * K, ('navy', 3), 8)
for g, r, h in ((288, 14, 12), (272, 17, 14), (258, 13, 14), (246, 20, 10), (592, 14, 10), (603, 19, 14), (615, 14, 10)):
    drum(TR, T(0, g), (0, 0, 1), r * K, h * K, GOLD, 8, .22)
hull(TR, [T(a, g, b) for a, g, b in ((-10, 616, 0), (10, 616, 0), (0, 616, 10), (0, 616, -10), (0, 655, 0), (12, 624, 0), (-12, 624, 0), (0, 624, 12), (0, 624, -12))], GOLD, 2)
hull(TR, [T(a, g, b) for a, g, b in ((0, 182, 7), (0, 182, -7), (-30, 212, 7), (-30, 212, -7), (30, 212, 7), (30, 212, -7), (0, 246, 9), (0, 246, -9), (0, 214, 13), (0, 214, -13), (-12, 184, 0), (12, 184, 0), (13, 246, 0), (-13, 246, 0))], GOLD, 2)
for s in (-1, 1):
    hull(TR, [T(a, g, s * b) for a, g, b in ((0, 190, 13), (0, 238, 13), (-15, 214, 12), (15, 214, 12), (0, 214, 21), (0, 214, 0))], ('gem', {0: 1, 1: .1, 2: .4, 3: .5, 4: .8, 5: 0}) if False else (lambda i, c, n: ('gem', Same(.35 + .5 * n.z + R.uniform(-.1, .15)))), 1)
    seg(TR, T(s * 16, 224), T(s * 46, 200), px((0, 9, 12), (1, 8, 11)), GOLD, up=F, n=6)
    seg(TR, T(s * 43, 206), T(s * 50, 146), px((0, 9, 11), (.2, 9, 10), (1, 7, 7.5)), GOLD, up=F, n=6)
for x, base, wide, tip, r in ((-50, 148, 134, 94, 13), (50, 148, 134, 94, 13), (0, 120, 104, 58, 16)):
    drum(TR, T(x, base + 3), (0, 0, 1), r * .72 * K, 7 * K, GOLD, 6, .2)
    hull(TR, [T(x + a, g, b) for a, g, b in ((-r * .5, base, 0), (r * .5, base, 0), (0, base, 5), (0, base, -5), (-r, wide, 0), (r, wide, 0), (0, wide, 7), (0, wide, -7), (0, tip, 0))], GOLD, 2)
seg(TR, T(0, 190), T(0, 118), px((0, 9, 10), (1, 8, 9)), GOLD, up=F, n=6)

# ================================================================ legs
for s, side in SIDES:
    U = Part('UpperLeg_' + side, 'Legs', P(s * 34, 1002, 432), 'Hips')
    seg(U, P(s * 33, 1002, 424), P(s * 50, 1000, 540), px((0, 40, 31), (.2, 46, 36), (.6, 49, 42), (.9, 48, 44), (1, 42, 40)), NAVY, n=12, p=.7)
    L = Part('LowerLeg_' + side, 'Legs', P(s * 50, 1000, 532), U.name)
    seg(L, P(s * 50, 1000, 522), P(s * 60, 1004, 604), px((0, 43, 40), (.25, 50, 47), (.5, 50, 47), (.78, 42, 39), (1, 38, 35)), NAVY, n=12, p=.7)
    seg(L, P(s * 59, 1004, 598), P(s * 61, 1004, 609), px((0, 38, 35), (.2, 41, 38), (.8, 41, 38), (1, 38, 35)), GOLD, n=12, p=.7)
    FT = Part('Foot_' + side, 'Legs', P(s * 61, 1004, 612), L.name)
    seg(FT, P(s * 61, 1005, 600), P(s * 62, 1005, 640), px((0, 28, 27), (1, 31, 30)), SKIN, n=10, p=.55)
    hull(FT, [P(s * 62 + a, b, g) for a, b, g in ((-31, 1040, 664), (31, 1040, 664), (-32, 958, 664), (32, 958, 664), (-29, 1040, 632), (29, 1040, 632), (-30, 975, 628), (30, 975, 628), (-31, 957, 646), (31, 957, 646))], SKIN, 3)
    for k in range(4):
        x = s * 62 + (k - 1.5) * 15
        hull(FT, [P(x + a, b, g) for a, b, g in ((-6.6, 965, 664), (6.6, 965, 664), (-6, 951, 664), (6, 951, 664), (-6.4, 965, 646), (6.4, 965, 646), (-5.6, 952, 651), (5.6, 952, 651))], SKIN, 2)
        hull(FT, [P(x + a, b, g) for a, b, g in ((-5, 956, 645), (5, 956, 645), (-5, 947, 663), (5, 947, 663), (-4.6, 947, 651), (4.6, 947, 651), (-4, 962, 643), (4, 962, 643), (0, 955, 660))], ('sash', 0), 2)

# ================================================================ fish tail
TC = Curve([P(0, 1036, 424), P(-2, 1062, 480), P(4, 1082, 548), P(28, 1102, 604), P(72, 1122, 632), P(116, 1132, 624), P(142, 1134, 606)], (0, 1, .3))
TS, SK = chain(['Tail_Base', 'Tail_01', 'Tail_02', 'Tail_03', 'Tail_04'], 'Tail', TC, px((0, 20, 24), (.2, 24, 26), (.45, 23, 24), (.7, 19, 19), (1, 11, 11)), (0, .21, .42, .62, .81, 1), TAILC, 'Hips', 8, 1., 3, .03)
for j, x in enumerate((.03, .13, .23, .33, .44, .55, .67, .79, .90)):       # overlapping plates on the back
    q = TS[min(4, int(x / .205))]
    for a in ((0,) if j % 2 else (-24, 24)):
        p, n, t = SK.at(x, a)
        w = (17 - 8 * x) * K
        feather(q, p - t * .02 - n * .03, p + t * (.42 - .18 * x) + n * .10, w, .06, n, TAILC, shape=((0, .8), (.35, 1), (.75, .75), (.93, .3)))
TF = Part('Tail_Fin', 'Tail', P(136, 1134, 610), 'Tail_04')
for tip, w, col in (((150, 1126, 488), 17, TAILC), ((214, 1152, 574), 17, CYAN), ((186, 1150, 644), 12, CYAN), ((182, 1142, 532), 10, CYAN)):
    feather(TF, TF.origin - (P(*tip) - TF.origin).normalized() * .08, P(*tip), w * K, 8 * K, (.1, 1, .2), col, shape=((0, .55), (.28, 1), (.5, .95), (.8, .5)))

# ================================================================ effects
HIDE = ['Eyelids']
for j in range(10):
    p = Part('Bubble_%02d' % (j + 1), 'Bubble_VFX', V((0, 0, .2)), ROOT)
    ball(p, p.origin, (.09, .13, .06)[j % 3], lambda i, c, n: ('cyan', 3 if n.z > .4 and n.x < .3 else 1 if n.z < 0 else 2), 7, 5)
    HIDE.append(p.name)
for j in range(10):
    p = Part('Water_Drop_%02d' % (j + 1), 'Attack_VFX', V((0, 0, .2)), ROOT)
    drop(p, .06 + .02 * (j % 3), 'wave', 1, 2.4)
    HIDE.append(p.name)
p = Part('Trident_Impact', 'Attack_VFX', V((0, 0, 0)), ROOT)
torus(p, p.origin, (0, 1, 0), 1.0, .06, ('wave', Same(.6)), 18, 4, .03)
for k in range(10):
    a = 2 * pi * k / 10
    o = V((cos(a), 0, sin(a)))
    feather(p, o * .08, o * (.95 if k % 2 else .55) + V((0, .2, 0)), .12, .06, (0, 1, 0), 'wave', 1.05, .4)
HIDE.append(p.name)
p = Part('Thrust_Trail', 'Attack_VFX', V((0, 0, 0)), ROOT)
for x in (-.54, 0, .54):
    tube(p, Curve([V((x, 0, 0)), V((x, 1.1, 0)), V((x * .9, 2.4, 0))], (0, 0, 1), 4), [(0, .05, .05), (.3, .05, .06), (1, .008, .008)], rows_grad('wave', (1, .6, .1), 5), 5)
HIDE.append(p.name)
p = Part('Staff_Ring', 'Attack_VFX', V((0, 0, 0)), ROOT)
torus(p, p.origin, (0, 0, 1), 1.0, .05, ('wave', Same(.6)), 18, 4, .03)
HIDE.append(p.name)
result = build(HIDE)