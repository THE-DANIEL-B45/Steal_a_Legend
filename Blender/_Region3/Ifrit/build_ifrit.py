"""Builds the Ifrit: a small dark blue fire spirit with goat legs, red horns, white beard and hair, a mane of fire and fire in both hands. 1 unit = 1 stud, faces -Y.
Q(x, y, z): pixels of the reference: x from the middle of the front view (+ = creature's left), y towards the back, z above the ground.
Rigid pivots, no bones: Hips > Spine > Chest > Head, arms, five fingers, and legs of four pieces (Thigh, Shin, Hock, Hoof).
Hidden until an animation shows them: Eyelids, Palm_Glow_*, Spark_*, Streak_*, Fragment_*, Trail_*."""
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = globals().get('OUT_DIR', BL + r"\_Region3\Ifrit"), 'Ifrit', 'IF_', 'Ifrit_Root'
PAL = {
    'skin':  ('0f1c38', '182b4e', '223c69', '355686'),
    'shin':  ('0c162c', '12213f', '192d54', '253f6c'),
    'hair':  ('a2908e', 'c4b6b2', 'dfd6d0', 'f2ede6'),
    'beard': ('a89894', 'cabdb7', 'e4dbd3', 'f4efe8'),
    'gold':  ('9a5a12', 'cf8a1e', 'f2b432', 'ffdc6e'),
    'hoof':  ('1c1414', '2c2020', '40302c', '5a463e'),
    'cloth': ('300f1e', '4a1626', '641c2c', '822834'),
    'red':   ('780c18', 'a01420', 'c8202a', 'ea4436'),
    'trim':  ('b04c10', 'd86a18', 'f28c28', 'ffb04a'),
    'eye':   ('ff8a10', 'ffc020', 'ffe860', 'fffbd8'),
    'dark':  ('0a0c1a', '11142a', '1a1e3a', '262c4e'),
}
MATERIAL = {'skin': 'Ifrit_Skin', 'shin': 'Ifrit_Skin_Shadow', 'hair': 'Ifrit_Hair', 'beard': 'Ifrit_Beard', 'gold': 'Ifrit_Gold', 'hoof': 'Ifrit_Hoof', 'cloth': 'Ifrit_Cloth', 'red': 'Ifrit_Cloth_Red',
            'trim': 'Ifrit_Trim', 'eye': 'Ifrit_Eye_Emission', 'dark': 'Ifrit_Dark'}
GLOW = {'eye': 1., 'trim': .12, 'red': .10}
FIRE = [(0, 'fffbc4'), (.2, 'fff07a'), (.42, 'ffd23c'), (.62, 'ffa424'), (.82, 'ff7a18'), (1, 'f24c10')]
GRAD = {'horn': ('Ifrit_Horn', [(0, '3c0c1c'), (.25, '6a1020'), (.55, 'a01420'), (.8, 'cc1c22'), (1, 'f03c28')], (2, 3)),
        'fireo': ('Ifrit_Fire_Orange', FIRE, (-3, 1)), 'firey': ('Ifrit_Fire_Yellow', FIRE, (-3, 1)), 'core': ('Ifrit_Fire_Core', FIRE, (-3, 1))}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
exec(open(BL + r"\_Kit\shapes_kit.py", encoding="utf-8").read())
K = .0121
SIDES = ((-1, 'R'), (1, 'L'))
Q = lambda x, y, z: V((x * K, y * K, z * K))
SKIN, SHIN, HAIR, BEARD = tone('skin', 0, 3, 1.35, 1.2, .3), tone('shin', 0, 3, 1.4, 1.1, .3), tone('hair', 0, 3, 1.9, 1.1, .3), tone('beard', 0, 3, 2.0, .9, .3)
GOLD, HOOF, CLOTH, RED, TRIM = tone('gold', 0, 3, 1.7, 1.2, .3), tone('hoof', 0, 3, 1.4, 1.1, .3), tone('cloth', 0, 3, 1.4, 1.1, .35), tone('red', 0, 3, 1.4, 1.1, .35), tone('trim', 0, 3, 1.7, 1., .3)
DARK = tone('dark', 0, 3, 1.2, 1., .2)


def E(z, w, d, y=0, n=10, x=0, turn=.5):
    """ring of a body part: half width w, half depth d"""
    return [Q(x + w * sin(2 * pi * (k + turn) / n), y - d * cos(2 * pi * (k + turn) / n), z) for k in range(n)]


def tongue(part, pts, w, g, v0, v1, th=.62, up=(0, 1, 0), n=6):
    """one flame: fat near the foot, curling, pointed. The value goes from v0 at the foot to v1 at the tip, one shade per facet"""
    c = Curve([Q(*p) for p in pts], up, 6)
    sh = ((0, .12), (.10, .72), (.24, 1), (.40, .88), (.55, .66), (.70, .46), (.85, .25), (1, .015))
    j = R.uniform(-.04, .04)

    def col(i, m, nn):
        r = min(i // n, len(sh) - 2)
        return g, Same(v0 + (v1 - v0) * (r + .3) / (len(sh) - 1) - .05 * nn.z + j + R.uniform(-.05, .05))
    tube(part, c, [(x, w * K * q * th, w * K * q) for x, q in sh], col, n)


def fl(part, b, t, w, g='fireo', v0=.45, v1=1., curl=.13, side=None, th=.62):
    """flame from b to t with an S bend of size curl"""
    b, t = V(b), V(t)
    d = t - b
    s = V(side) if side else V((1, 0, 0)) if abs(d.normalized().x) < .75 else V((0, 0, 1))
    s = (s - d.normalized() * s.dot(d.normalized())).normalized() * d.length * curl
    up = d.normalized().cross(s)
    tongue(part, [b, b + d * .34 + s, b + d * .68 - s * .55, t + s * .25], w, g, v0, v1, th, up)


# ================================================================ body
EMPTIES.append(('Anim_Corpo', Q(0, 4, 128), ROOT))
HI = Part('Hips', 'Body', Q(0, 4, 128), 'Anim_Corpo')
loft(HI, [E(100, 15, 13, 5), E(110, 26, 19, 5), E(124, 29, 20, 5), E(140, 25, 17, 4)], CLOTH)
SP = Part('Spine', 'Body', Q(0, 4, 146), 'Hips')
loft(SP, [E(136, 23, 16, 4), E(152, 21, 15, 4), E(166, 24, 17, 4), E(176, 27, 18, 5)], SKIN)
CH = Part('Chest', 'Body', Q(0, 5, 172), 'Spine')
loft(CH, [E(168, 24, 16, 5), E(180, 31, 20, 4), E(194, 37, 22, 5), E(205, 34, 19, 8), E(212, 20, 15, 8)], SKIN)
for s in (-1, 1):
    hull(CH, [Q(s * x, y, z) for x, y, z in ((2, -17, 199), (28, -14, 202), (30, -12, 188), (18, -18, 181), (3, -18, 184), (12, -21, 193), (22, -19, 194))], SKIN, 3)
NK = Part('Neck', 'Body', Q(0, 8, 206), 'Chest')
loft(NK, [E(202, 15, 13, 8, 8), E(216, 13, 12, 4, 8), E(232, 14, 13, 2, 8)], SHIN)
OR = Part('Necklace', 'Ornaments', Q(0, 6, 208), 'Chest')
torus(OR, Q(0, 0, 204), (0, .45, 1), (27 * K, 25 * K), 2.4 * K, GOLD, 14, 5, ref=(1, 0, 0))
armor(OR, Q(0, -23, 190), (0, -1, .2), poly(4, 7 * K, 9 * K), .03, .06, GOLD)
armor(OR, Q(0, -25, 190), (0, -1, .2), poly(4, 4 * K, 5.4 * K), .03, .03, RED)

# ---------------------------------------------------------------- belt, skirt and cloths
BT = Part('Belt', 'Ornaments', Q(0, 4, 142), 'Hips')
loft(BT, [E(134, 27, 19, 4, 12), E(136, 32, 23, 4, 12), E(147, 32, 23, 4, 12), E(150, 27, 19, 4, 12)], GOLD)
loft(BT, [E(122, 28, 20, 4, 12), E(125, 31, 22, 4, 12), E(134, 30, 21, 4, 12)], CLOTH)
armor(BT, Q(0, -21, 130), (0, -1, .05), poly(4, 19 * K, 21 * K), .07, .10, GOLD, inset=.25)
armor(BT, Q(0, -26, 130), (0, -1, .05), poly(4, 11.5 * K, 13 * K), .04, .04, tone('red', 0, 1, .4, .6), inset=.12)
for a, b in (((-2, 7), (2, -7)), ((-6, 1), (6, 3))):
    panel(BT, [Q(a[0], -30.3, 130 + a[1]), Q(-a[0], -30.3, 130 + a[1]), Q(b[0], -30.3, 130 + b[1] * 1), Q(-b[0], -30.3, 130 + b[1])] if a[0] == -2 else [Q(-6, -30.6, 131), Q(-6, -30.6, 134.5), Q(6, -30.6, 134.5), Q(6, -30.6, 131)], .02, (0, -1, 0), ('red', 3))
for s, side in SIDES:
    for nm, a0, a1, zb in (('Front', 24, 92, 99), ('Back', 98, 158, 97)):
        SK = Part('Skirt_%s_%s' % (nm, side), 'Ornaments', Q(s * (20 if nm == 'Front' else 18), -8 if nm == 'Front' else 18, 134), 'Hips')
        G = []
        for z, rx, ry in ((136, 30, 22), (118, 47, 46), (zb + 6, 55, 51), (zb, 57, 50)):
            G.append([Q(s * rx * sin(rad(a0 + (a1 - a0) * k / 4)), 4 - ry * cos(rad(a0 + (a1 - a0) * k / 4)), z - (5 * sin(pi * k / 4) if z < 110 else 0)) for k in range(5)])
        sheet(SK, G, 2.6 * K, lambda i, j, q: ('trim', R.choice((1, 2, 2))) if i == 2 else ('cloth', R.choice((1, 2, 2, 3)) if q != 1 else 1))
        for k in range(4):
            pass
CF = Part('Cloth_Front', 'Ornaments', Q(0, -27, 118), 'Hips')
for off, w, z1, c in ((0, 17, 46, TRIM), (-1.6, 12.5, 55, RED)):
    v = [Q(x, y + off + q, z) for q in (0, 2.6) for x, y, z in ((-w * .8, -27, 120), (w * .8, -27, 120), (w, -39, 92), (w * .95, -40, z1 + 18), (0, -39, z1), (-w * .95, -40, z1 + 18), (-w, -39, 92), (0, -30, 119), (0, -42, 90))]
    f = [[0, 7, 8, 6], [7, 1, 2, 8], [6, 8, 4, 5], [8, 2, 3, 4]]
    CF.solid(v, f + [[i + 9 for i in q] for q in f] + [[a, b, b + 9, a + 9] for a, b in ((0, 7), (7, 1), (1, 2), (2, 3), (3, 4), (4, 5), (5, 6), (6, 0))], c)
# the long red scarf at the back, with fire at its end
par = 'Hips'
TP = [(4, 24, 138), (0, 46, 120), (-8, 76, 98), (-18, 108, 78)]
for i in range(3):
    a, b = V(TP[i]), V(TP[i + 1])
    q = Part('Cloth_Back_%02d' % (i + 1), 'Ornaments', Q(*TP[i]), par)
    par = q.name
    wa, wb = (13, 17, 20, 14)[i], (13, 17, 20, 14)[i + 1]
    for lay, (k, c) in enumerate(((1, CLOTH), (.62, RED))):
        up = V((0, .52, .85)) * (2.2 * lay)
        pts = []
        for p, w in ((a - (b - a) * .06, wa), (b, wb)):
            for x, h in ((-1, 0), (-.5, 3), (.5, 3), (1, 0), (.5, -2.4), (-.5, -2.4)):
                pts.append(Q(*(V(p) + V((x * w * k * .86, x * w * k * -.12, x * w * k * .55 + h * 1.5)) + up)))
        loft(q, [pts[:6], pts[6:]], c)
    if i == 2:
        for x, l in ((-9, 20), (3, 30), (11, 16)):
            hull(q, [Q(-18 + x - 6, 104, 78 + x * .6), Q(-18 + x + 6, 104, 80 + x * .6), Q(-18 + x, 104, 86 + x * .6), Q(-18 + x, 104, 74 + x * .6), Q(-21 + x * 1.1, 104 + l, 78 + x * .6 - l * .7)], RED)
FC = Part('Flame_Cloth', 'Fire_Geometry', Q(-18, 108, 78), 'Cloth_Back_03')
for b, t, w, g, v0, v1, c in (((-6, 98, 88), (-4, 150, 138), 13, 'fireo', .5, 1, .16), ((2, 104, 84), (2, 172, 118), 14, 'fireo', .45, 1, -.14), ((-12, 104, 78), (-14, 148, 60), 12, 'fireo', .5, 1, .14), ((-5, 98, 88), (-6, 152, 104), 11, 'core', .0, .5, .12), ((4, 100, 80), (6, 140, 44), 10, 'fireo', .5, 1, .15)):
    fl(FC, V(b) + V((-11, 1, -3)), V(t) + V((-16, 1, -3)), w, g, v0, v1, c, side=(0, 0, 1))

# ================================================================ legs of a goat
LEG = dict(hip=(19, 5, 116), knee=(31, -16, 84), hock=(31, 17, 54), ankle=(33, 5, 25))
for s, side in SIDES:
    m = lambda p: Q(s * p[0], p[1], p[2])
    J = {k: m(p) for k, p in LEG.items()}
    q = Part('Thigh_' + side, 'Goat_Legs', J['hip'], 'Hips')
    seg(q, m((20, 5, 124)), m((31, -15, 82)), [(0, .10, .12), (.18, .145, .15), (.42, .19, .195), (.62, .235, .225), (.82, .215, .215), (1, .15, .155)], SKIN, (s * .03, -.05, 0), (0, -1, 0), 8, .9)
    q = Part('Shin_' + side, 'Goat_Legs', J['knee'], 'Thigh_' + side)
    seg(q, m((31, -19, 90)), m((31, 18, 52)), [(0, .12, .13), (.14, .205, .20), (.42, .20, .19), (.75, .13, .13), (1, .105, .11)], SHIN, (0, -.02, -.03), (0, -1, 0), 8, .9)
    for k in range(5):                                      # ragged fur over the hock
        a = 2 * pi * (k + .3) / 5
        o = V((sin(a), -cos(a), 0))
        hull(q, [m((31, 11, 62)) + V((s * o.x, o.y, 0)) * .11 + V((dx, 0, dz)) for dx, dz in ((-.06, .06), (.06, .06))] + [m((31, 12, 60)), m((31, 14, 46)) + V((s * o.x, o.y, 0)) * .15], SHIN)
    q = Part('Hock_' + side, 'Goat_Legs', J['hock'], 'Shin_' + side)
    seg(q, m((31, 19, 58)), m((33, 4, 23)), [(0, .10, .105), (.15, .125, .12), (.5, .09, .095), (1, .10, .105)], HOOF, (0, 0, 0), (0, -1, 0), 7, 1)
    q = Part('Ankle_Guard_' + side, 'Ornaments', J['ankle'], 'Hock_' + side)
    sk = seg(q, m((31, 16, 55)), m((33, 4, 25)), [(0, .165, .175), (.12, .155, .16), (.55, .135, .145), (.78, .165, .17), (.84, .20, .205), (1, .185, .19)], GOLD, (0, 0, 0), (0, -1, 0), 8, .9)
    hull(q, [m((25, -5, 42)), m((39, -5, 42)), m((32, -13, 33)), m((32, -8, 61)), m((25, -8, 28)), m((39, -8, 28)), m((32, 2, 40))], GOLD, 2)
    q = Part('Hoof_' + side, 'Hooves', J['ankle'], 'Hock_' + side)
    hull(q, [m(p) for p in ((25, -4, 27), (41, -4, 27), (26, 12, 27), (40, 12, 27), (24, 16, 10), (42, 16, 10), (33, -8, 24))], HOOF)
    for d in (-1, 1):
        x = 33 + d * 8.4
        hull(q, [m((x + a * 7.2, b, c)) for a, b, c in ((-1, 17, 0), (1, 17, 0), (-1, -20, 0), (.9, -20, 0), (-.9, -21, 5), (.7, -21, 5), (-.85, -4, 26), (.75, -4, 26), (-1, 15, 20), (.9, 15, 20))] + [m((x + d * 2, -26, 2))], HOOF, 3)

# ================================================================ arms, bracelets and hands
ARM = dict(sh=(38, 6, 198), el=(63, 10, 171), wr=(80, 2, 144))
for s, side in SIDES:
    m = lambda p: Q(s * p[0], p[1], p[2])
    par = 'Shoulder_' + side
    q = Part(par, 'Arms', m((30, 7, 202)), 'Chest')
    rock(q, m((41, 6, 197)), (.185, .18, .175), SKIN, 14, 3)
    q = Part('Shoulder_Plate_' + side, 'Ornaments', m((38, 6, 198)), par)
    hull(q, [m(p) for p in ((44, -6, 212), (50, -8, 200), (56, -4, 190), (60, 7, 190), (48, 6, 217), (56, 6, 206), (50, 20, 200), (44, 18, 211), (56, 16, 191))], GOLD, 4)
    q = Part('UpperArm_' + side, 'Arms', m(ARM['sh']), par)
    seg(q, m((40, 6, 197)), m((64, 10, 170)), [(0, .13, .13), (.3, .155, .15), (.7, .125, .12), (1, .105, .105)], SKIN, (0, 0, .01), (0, -1, 0), 8, .9)
    cuff(q, m((49, 7.5, 187)), m((54, 8.5, 181)), (.165, .160), GOLD, n=8)
    q = Part('Forearm_' + side, 'Arms', m(ARM['el']), 'UpperArm_' + side)
    seg(q, m((62, 10, 173)), m((81, 1, 142)), [(0, .11, .11), (.25, .145, .14), (.6, .13, .125), (1, .10, .105)], SKIN, (s * .01, 0, 0), (0, -1, 0), 8, .9)
    q = Part('Bracelet_' + side, 'Ornaments', m(ARM['wr']), 'Forearm_' + side)
    seg(q, m((70, 6, 161)), m((83, 0, 139)), [(0, .235, .235), (.10, .275, .275), (.24, .235, .235), (.7, .215, .215), (.78, .26, .26), (1, .235, .235)], GOLD, (0, 0, 0), (0, -1, 0), 8, .95)
    H = 'Hand_' + side
    q = Part(H, 'Hands', m(ARM['wr']), 'Forearm_' + side)
    hull(q, [m(p) for p in ((74, -6, 146), (74, 8, 146), (88, -6, 145), (88, 8, 145), (76, -13, 124), (77, 14, 124), (95, -12, 126), (95, 13, 126), (80, -12, 111), (81, 13, 111), (93, -11, 111), (93, 12, 111), (98, 0, 128))], SKIN, 4)
    for i, (y, l) in enumerate(((-9.5, .94), (-3, 1.04), (3.6, 1.0), (10, .84))):
        f = Part(('Index_', 'Middle_', 'Ring_', 'Little_')[i] + side, 'Hands', m((88, y, 114)), H)
        c = [m((88, y, 117)), m((91 - .3 * abs(y), y * 1.12, 104)), m((87, y * 1.15, 104 - 12 * l)), m((79, y * 1.1, 106 - 21 * l))]
        tube(f, Curve(c, (0, 1, 0), 4), [(0, .052, .058), (.3, .056, .060), (.6, .050, .054), (.85, .042, .044), (1, .012, .012)], SKIN if i % 2 else SHIN, 6)
    f = Part('Thumb_' + side, 'Hands', m((78, -8, 124)), H)
    tube(f, Curve([m((79, -8, 126)), m((70, -15, 118)), m((68, -17, 108)), m((71, -16, 98))], (0, 1, 0), 4), [(0, .06, .062), (.35, .064, .064), (.75, .05, .05), (1, .012, .012)], SKIN, 6)
    F = Part('Flame_Palm_' + side, 'Fire_Geometry', m((98, 2, 124)), H)
    for b, t, w, g, v0, v1, c in (((97, 4, 108), (116, 6, 178), 17, 'fireo', .5, 1, .14), ((106, 4, 112), (138, 4, 162), 14, 'fireo', .5, 1, -.14), ((92, 10, 124), (96, 14, 186), 13, 'fireo', .5, 1, -.10), ((104, 2, 104), (133, 2, 128), 11, 'fireo', .5, 1, .16),
                                  ((99, -1, 106), (114, 0, 160), 13, 'core', .0, .5, .12), ((104, 0, 108), (127, 0, 142), 10, 'core', .0, .5, -.12), ((94, 14, 112), (88, 26, 152), 10, 'fireo', .5, 1, .12)):
        fl(F, (s * b[0], b[1], b[2]), (s * t[0], t[1], t[2]), w, g, v0, v1, c * s)
    F = Part('Flame_Shoulder_' + side, 'Fire_Geometry', m((52, 10, 204)), par)
    fl(F, (s * 50, 12, 200), (s * 60, 22, 236), 8, 'fireo', .4, 1, .14 * s)
    fl(F, (s * 44, 16, 202), (s * 48, 30, 228), 7, 'core', .1, .7, -.12 * s)

# ================================================================ head
HO = Q(0, 4, 226)
HD = Part('Head', 'Head', HO, 'Neck')
HR = [(219, ((0, -46), (14, -44), (26, -32), (30, -8), (18, 14), (0, 18))), (230, ((0, -60), (12, -55), (31, -42), (39, -10), (28, 20), (0, 28))), (239, ((0, -63), (9, -56), (33, -44), (44, -10), (34, 24), (0, 33))), (249, ((0, -52), (12, -50), (37, -41), (47, -8), (38, 26), (0, 37))),
      (264, ((0, -55), (15, -53), (41, -41), (49, -6), (40, 28), (0, 39))), (286, ((0, -45), (17, -42), (40, -29), (47, -2), (38, 28), (0, 38))), (308, ((0, -27), (12, -26), (29, -16), (34, 4), (26, 24), (0, 30))), (317, ((0, -10), (7, -9), (14, -5), (16, 4), (12, 14), (0, 18)))]
rows = [[Q(x, y, z) for x, y in h] + [Q(-x, y, z) for x, y in h[-2:0:-1]] for z, h in HR]
loft(HD, rows, SKIN)
hull(HD, [Q(*p) for p in ((-7, -58, 238), (7, -58, 238), (0, -69, 236), (-4, -62, 231), (4, -62, 231), (0, -56, 252), (-5, -50, 250), (5, -50, 250))], SKIN, 2)      # nose
for s in (-1, 1):
    hull(HD, [Q(s * x, y, z) for x, y, z in ((3, -58, 252), (4, -57, 262), (24, -55, 259), (44, -40, 270), (46, -36, 279), (20, -48, 276), (4, -60, 255), (40, -44, 264))], SKIN, 2)      # brow
    hull(HD, [Q(s * x, y, z) for x, y, z in ((14, -56, 236), (34, -47, 240), (42, -34, 243), (36, -36, 229), (18, -50, 228), (40, -30, 233))], SKIN, 2)      # cheek
panel(HD, [Q(-17, -58.5, 226.5), Q(0, -62.5, 228.5), Q(17, -58.5, 226.5), Q(0, -62, 225.5)], .03, (0, -1, 0), ('dark', 0))
LD = Part('Eyelids', 'Face', HO, 'Head')
EYE = ((-13, -4), (-8, 3), (0, 7.5), (8, 9.5), (12.5, 8.5), (12, 1), (6, -6), (-3, -8.5), (-10, -7))
for s, side in SIDES:
    EY = Part('Eye_' + side, 'Face', Q(s * 25, -46, 249), 'Head')
    d = V((s * .36, -.93, .02)).normalized()
    c = Q(s * 25, -47.5, 248.5)
    out = lambda k: [(x * k * K * s, y * k * K) for x, y in EYE][::s]
    flatdisc(EY, c, d, out(1.25), .012, .10, ('trim', 0), dome=.0)
    flatdisc(EY, c, d, out(1.0), .030, .06, ('eye', 1), dome=.01)
    flatdisc(EY, c, d, out(.66), .046, .04, ('eye', 2), dome=.01)
    flatdisc(EY, c, d, out(.34), .062, .03, ('eye', 3), dome=.008)
    flatdisc(LD, c, d, out(1.12), .080, .02, SKIN, dome=.02)

# ---------------------------------------------------------------- horns
for s, side in SIDES:
    q = Part('Horn_' + side, 'Horns', Q(s * 30, -20, 296), 'Head')
    c = Curve([Q(s * x, y, z) for x, y, z in ((27, -20, 288), (47, -24, 305), (71, -24, 326), (83, -16, 354), (77, -6, 380), (64, 4, 399))], (0, 1, 0), 5)
    n, sh = 6, ((0, 17), (.12, 18.5), (.30, 17.5), (.48, 16), (.66, 12.5), (.82, 7.5), (.93, 3.6), (1, .4))
    tube(q, c, [(x, w * K * .95, w * K) for x, w in sh], lambda i, m, nn: ('horn', Same(min(i // n, 7) / 7 * .75 + .12 + .13 * nn.z + R.uniform(-.06, .06))), n, turn=.5)


# ---------------------------------------------------------------- hair and beard: large faceted locks with a ridge
def lk(part, pts, w, col, th=.42, up=(0, -1, 0), n=6, sh=((0, .55), (.14, .9), (.34, 1), (.56, .78), (.78, .45), (1, .02))):
    tube(part, Curve([Q(*p) for p in pts], up, 5), [(x, w * K * q * th, w * K * q) for x, q in sh], col, n)


HM = Part('Hair_Main', 'Hair', Q(0, 0, 300), 'Head')
hull(HM, [Q(x, y, z) for x, y, z in ((-20, -36, 300), (20, -36, 300), (-24, 10, 318), (24, 10, 318), (0, -34, 318), (0, 14, 330), (-38, 6, 296), (38, 6, 296), (-30, 26, 290), (30, 26, 290))], HAIR)
HF = Part('Hair_Front', 'Hair', Q(0, -36, 306), 'Head')
hull(HF, [Q(*p) for p in ((0, -66, 252), (-15, -50, 286), (15, -50, 286), (0, -66, 286), (-20, -40, 312), (20, -40, 312), (0, -56, 316), (-9, -22, 336), (9, -22, 336), (0, -30, 349), (0, -14, 326), (-12, -30, 300), (12, -30, 300))], HAIR, 2)
for s in (-1, 1):
    lk(HF, [(s * 9, -44, 300), (s * 15, -34, 322), (s * 17, -16, 340)], 8, HAIR, .6)
for s, side in SIDES:
    q = Part('Hair_Side_' + side, 'Hair', Q(s * 40, -24, 268), 'Head')
    lk(q, [(s * 30, -42, 262), (s * 56, -34, 279), (s * 78, -16, 292), (s * 103, 2, 303)], 15, HAIR, .42, (0, -.6, .8))
    lk(q, [(s * 42, -20, 282), (s * 58, -2, 298), (s * 74, 18, 312)], 13, HAIR, .42, (0, -.4, .9))
    lk(q, [(s * 38, -36, 252), (s * 52, -26, 256), (s * 70, -10, 262)], 9.5, HAIR, .5, (0, -.8, .6))
    lk(q, [(s * 42, -14, 246), (s * 50, 2, 226), (s * 48, 16, 200)], 12, HAIR, .5, (s, 0, 0))
    lk(q, [(s * 34, 14, 246), (s * 38, 26, 222), (s * 30, 32, 198)], 13, HAIR, .5, (s, .5, 0))
    q = Part('Ear_' + side, 'Head', Q(s * 45, -4, 252), 'Head')
    hull(q, [Q(s * x, y, z) for x, y, z in ((42, -10, 262), (42, -8, 242), (44, 6, 256), (60, -8, 272), (62, 2, 250), (56, -6, 240), (96, 12, 292), (66, 8, 268))], SHIN, 2)
    hull(q, [Q(s * x, y, z) for x, y, z in ((50, -12, 260), (52, -10, 246), (62, -9, 268), (62, -4, 252), (86, 4, 284))], tone('cloth', 1, 3, 2.2, .6), 2)
    q = Part('Earring_' + side, 'Ornaments', Q(s * 60, -5, 243), 'Ear_' + side)
    torus(q, Q(s * 63, -5, 231), (0, 1, .1), 11.5 * K, 3 * K, GOLD, 12, 5)
BM = Part('Beard_Main', 'Beard', Q(0, -52, 222), 'Head')
for s in (-1, 1):
    lk(BM, [(s * 1, -62, 221), (s * 17, -60, 220), (s * 30, -48, 210), (s * 42, -36, 204)], 9, BEARD, .7, (0, -.5, .85))
    lk(BM, [(s * 30, -40, 226), (s * 41, -30, 212), (s * 45, -14, 186)], 12, BEARD, .45, (s, -.6, 0))
hull(BM, [Q(*p) for p in ((-30, -40, 222), (30, -40, 222), (-26, -50, 212), (26, -50, 212), (0, -62, 218), (-20, -44, 196), (20, -44, 196), (0, -57, 198), (0, -30, 200), (-24, -22, 206), (24, -22, 206))], BEARD, 3)
for nm, x, pts, w in (('Beard_01', 0, ((0, -50, 216), (0, -58, 194), (1, -55, 168), (2, -44, 142)), 18), ('Beard_02', -14, ((-13, -44, 214), (-20, -50, 194), (-17, -43, 164)), 13), ('Beard_03', 14, ((13, -44, 214), (20, -50, 194), (17, -43, 164)), 13)):
    q = Part(nm, 'Beard', Q(x, -46, 208), 'Beard_Main')
    lk(q, pts, w, BEARD, .55)
    if x:
        lk(q, [(x * 1.7, -40, 212), (x * 2.1, -40, 198), (x * 2.0, -34, 182)], 8, BEARD, .55)

# ================================================================ the mane of fire
F1 = Part('Flame_Head_01', 'Fire_Geometry', Q(0, 14, 302), 'Head')
rock(F1, Q(0, 18, 292), (.47, .36, .50), lambda i, c, n: ('fireo', Same(.5 + R.uniform(-.1, .1))), 18, 5)
for b, t, w, g, v0, v1, c in (((2, 24, 306), (4, 22, 432), 31, 'fireo', .5, .95, .13), ((-10, 30, 306), (-14, 52, 404), 22, 'fireo', .5, 1, -.12), ((12, 34, 306), (18, 66, 398), 20, 'fireo', .5, 1, .12),
                              ((0, 6, 308), (-2, 8, 398), 24, 'firey', .12, .5, -.12), ((9, 0, 306), (20, 4, 376), 15, 'core', .02, .4, .13), ((-10, 0, 306), (-22, 4, 366), 14, 'core', .02, .4, -.13), ((0, 40, 300), (2, 58, 384), 18, 'firey', .1, .55, .12)):
    fl(F1, b, t, w, g, v0, v1, c)
for s, side, nm in ((-1, 'R', 'Flame_Head_02'), (1, 'L', 'Flame_Head_03')):
    q = Part(nm, 'Fire_Geometry', Q(s * 26, 16, 298), 'Head')
    k = 1 if s < 0 else .94
    for b, t, w, g, v0, v1, c in (((28, 18, 296), (40, 22, 396 * k + 22 * (1 - k)), 20, 'fireo', .5, 1, .16), ((38, 22, 288), (62, 28, 358), 16, 'fireo', .5, 1, -.14), ((26, 6, 298), (44, 8, 360), 14, 'firey', .1, .55, .14), ((36, 8, 290), (56, 10, 334), 11, 'core', .05, .5, -.12),
                                  ((26, 34, 294), (40, 72, 352), 17, 'fireo', .5, 1, .14)):
        fl(q, (s * b[0], b[1], b[2]), (s * t[0], t[1], t[2]), w, g, v0, v1, c * s)
    q = Part('Flame_Side_' + side, 'Fire_Geometry', Q(s * 44, 16, 270), 'Head')
    for b, t, w, g, v0, v1, c in (((44, 18, 262), (124, 20, 352), 15, 'fireo', .45, 1, -.20), ((42, 18, 268), (92, 18, 326), 13, 'firey', .1, .6, .14), ((44, 22, 254), (104, 26, 294), 13, 'fireo', .5, 1, .16), ((42, 26, 246), (78, 40, 262), 11, 'fireo', .5, 1, -.14)):
        fl(q, (s * b[0], b[1], b[2]), (s * t[0], t[1], t[2]), w, g, v0, v1, c * s, side=(0, 0, 1))
F2 = Part('Flame_Back_01', 'Fire_Geometry', Q(0, 34, 280), 'Head')
rock(F2, Q(0, 30, 262), (.42, .24, .46), lambda i, c, n: ('fireo', Same(.55 + R.uniform(-.12, .12))), 16, 8)
for b, t, w, g, v0, v1, c in (((0, 34, 318), (4, 108, 376), 22, 'fireo', .4, 1, .16), ((-12, 40, 296), (-14, 118, 326), 21, 'fireo', .4, 1, .16), ((13, 40, 284), (16, 112, 318), 19, 'fireo', .45, 1, -.14), ((0, 42, 270), (0, 90, 284), 20, 'fireo', .45, 1, .14), ((-24, 34, 280), (-36, 78, 300), 15, 'fireo', .5, 1, .14),
                              ((24, 34, 276), (36, 78, 292), 15, 'fireo', .5, 1, .14), ((4, 44, 300), (2, 88, 334), 16, 'firey', .05, .55, -.14)):
    fl(F2, b, t, w, g, v0, v1, c, side=(0, 0, 1))
F3 = Part('Flame_Back_02', 'Fire_Geometry', Q(0, 36, 246), 'Head')
for b, t, w, g, v0, v1, c in (((-16, 34, 262), (-22, 72, 236), 16, 'fireo', .5, 1, -.14), ((16, 34, 258), (24, 70, 228), 16, 'fireo', .5, 1, .14), ((0, 42, 256), (2, 66, 212), 19, 'fireo', .45, 1, .12), ((0, 36, 240), (0, 40, 184), 19, 'firey', .1, .6, .08), ((-15, 32, 238), (-20, 36, 198), 12, 'fireo', .5, 1, .1), ((15, 32, 238), (20, 36, 198), 12, 'fireo', .5, 1, -.1)):
    fl(F3, b, t, w, g, v0, v1, c, side=(1, 0, 0))
FB = Part('Flame_Back_03', 'Fire_Geometry', Q(0, 26, 176), 'Chest')
for b, t, w, g, v0, v1, c in (((0, 22, 168), (4, 78, 206), 13, 'fireo', .45, 1, .18), ((-7, 20, 164), (-8, 74, 178), 11, 'fireo', .5, 1, -.16), ((2, 20, 166), (2, 60, 190), 9, 'core', .05, .5, .14)):
    fl(FB, b, t, w, g, v0, v1, c, side=(0, 0, 1))
FT = Part('Flame_Chest', 'Fire_Geometry', Q(0, -24, 200), 'Chest')
for s in (-1, 1):
    fl(FT, (s * 27, -16, 196), (s * 35, -20, 221), 5.5, 'fireo', .3, 1, .14 * s)


# ================================================================ loose pieces: embers in the air, and the effects of the animations
def gem(part, r, g, v, tall=1.5):
    """faceted ember round the part's joint"""
    o = part.origin
    rr = [o + V((cos(2 * pi * k / 5 + R.random()) * r, sin(2 * pi * k / 5) * r * .7, r * R.uniform(-.2, .3))) for k in range(5)]
    hull(part, rr + [o + V((r * .15, 0, r * tall)), o - V((r * .1, 0, r * tall * .8))], lambda i, c, n: (g, Same(v + R.uniform(-.14, .14) - .1 * n.z)), 2)


EM = ((-108, 4, 384), (-46, 8, 412), (46, 14, 416), (92, 6, 386), (-114, 6, 288), (100, 2, 302), (-122, 0, 188), (114, 4, 196), (30, 130, 280), (-10, 96, 236), (6, 128, 168), (84, 30, 204))
for i, p in enumerate(EM):
    gem(Part('Ember_%02d' % (i + 1), 'Fire_Particles', Q(*p), 'Anim_Corpo'), (6.5, 5, 5.5, 7, 6, 5.5, 8, 8, 6, 5, 8, 5)[i] * K, 'fireo', .86 if i % 3 else .6)
HP = {side: Q(s * 86, -6, 122) for s, side in SIDES}
for s, side in SIDES:
    q = Part('Palm_Glow_' + side, 'Fire_Particles', HP[side], 'Anim_Corpo')
    rock(q, HP[side], (.16, .16, .16), lambda i, c, n: ('core', Same(.04)), 12, 2)
    for k in range(8):
        a = 2 * pi * k / 8
        spike(q, HP[side] + V((cos(a), 0, sin(a))) * .1, HP[side] + V((cos(a), 0, sin(a))) * (.34 if k % 2 else .46), .05, .05, (0, 1, 0), ('core', Same(.3)))
for i in range(28):
    star4(Part('Spark_%02d' % (i + 1), 'Fire_Particles', HP['R'], 'Anim_Corpo'), (.17, .13, .10)[i % 3], ('core', Same((.05, .3, .55)[i % 3])), .35)
for i in range(14):                                         # long bright trails; +Z of each is its tail
    q = Part('Streak_%02d' % (i + 1), 'Fire_Particles', HP['R'], 'Anim_Corpo')
    spike(q, q.origin - V((0, 0, .06)), q.origin + V((0, 0, .85)), .055, .055, (0, 1, 0), 'firey', m=4)
for i in range(10):
    gem(Part('Fragment_%02d' % (i + 1), 'Fire_Particles', HP['R'], 'Anim_Corpo'), .10, 'fireo', .8)
for i in range(8):
    q = Part('Trail_%02d' % (i + 1), 'Fire_Particles', Q(0, 60, 150), 'Anim_Corpo')
    o = q.origin / K
    fl(q, o - V((0, 0, 9)), o + V((0, 0, 26)), 9, 'fireo', .35, 1, .16)
for s, side in SIDES:                                        # large hands
    o = Q(s * 80, 2, 144)
    for nm in ('Hand_', 'Index_', 'Middle_', 'Ring_', 'Little_', 'Thumb_'):
        q = PARTS[nm + side]
        q.v = [o + (v - o) * 1.17 for v in q.v]
        q.origin = o + (q.origin - o) * 1.17
HIDE = ['Eyelids', 'Palm_Glow_L', 'Palm_Glow_R'] + [n for n in PARTS if n.startswith(('Spark_', 'Streak_', 'Fragment_', 'Trail_'))]
result = build(HIDE)


def attach(name, place, parent):
    """empty where the game puts an effect"""
    c = bpy.data.collections.get('Effect_Attachments') or bpy.data.collections.new('Effect_Attachments')
    if not c.users:
        bpy.data.collections[NAME + '_Model'].children.link(c)
    e = bpy.data.objects.new(name, None)
    e.empty_display_size, e.parent = .12, bpy.data.objects[parent]
    e.location = V(place) - PARTS[parent].origin
    c.objects.link(e)


for s, side in SIDES:
    attach('FirePalm_' + side, HP[side], 'Hand_' + side)
attach('Flame_Head', Q(0, 14, 330), 'Head')
attach('Flame_Chest_Point', Q(0, -24, 200), 'Chest')
attach('Flame_Back', Q(0, 30, 180), 'Chest')
