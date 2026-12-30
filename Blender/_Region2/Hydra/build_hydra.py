"""Builds the Ancient Neon Hydra. 1 unit = 1 stud, faces -Y, creature's left = +X.
Running it again replaces only the Hydra collection (and its animations: run animate_hydra.py afterwards).
P(x, gx, gy): gx, gy are pixels of the SIDE view of the reference enlarged 4x."""
import os
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = BL + r"\Hydra", 'Ancient_Neon_Hydra', 'NH_', 'Ancient_Neon_Hydra_Root'
PAL = {
    'navy':  ('151e38', '1f2b4d', '2a3a63', '384e7e'),
    'slate': ('24263f', '31334f', '3f415f', '50526f'),
    'crim':  ('4c1c2b', '672837', '823747', '9b4a58'),
    'memb':  ('541f2a', '6b2833', '82343f', '96434d'),
    'horn':  ('19181b', '262528', '363437', '4a4648'),
    'mouth': ('30090f', '561520', '7b2430', '96343f'),
    'tong':  ('8a3440', 'ab4653', 'c65f69', 'da7d83'),
    'tooth': ('c9b48f', 'dfcfae', 'efe3c8', 'fbf4e2'),
    'dark':  ('08090f', '10121c', '191c2a', '24283a'),
    'amber': ('e07a08', 'ff9d14', 'ffbe2e', 'ffdf6a'),
    'neon':  ('0d6fd0', '17a0f5', '35c8ff', '8ceaff'),
}
MATERIAL = {'navy': 'NH_Blue_Scales', 'slate': 'NH_Blue_Scales', 'crim': 'NH_Crimson_Scales', 'memb': 'NH_Wing_Membrane', 'horn': 'NH_Horns',
            'mouth': 'NH_Mouth', 'tong': 'NH_Mouth', 'tooth': 'NH_Mouth', 'dark': 'NH_Mouth', 'amber': 'NH_Eyes', 'neon': 'NH_Energy_Veins'}
GLOW = {'amber': .95, 'neon': .9}
GRAD = {
    'vein': ('NH_Energy_Veins', [(0, '0c4c96'), (.45, '14a5ff'), (.8, '49d5ff'), (1, 'a6f2ff')], (-.1, .5)),
    'tip':  ('NH_Wing_Tips', [(0, '26345c'), (.18, '1b4f9e'), (.5, '1794f2'), (1, '62dcff')], (.10, .75)),
    'gem':  ('NH_Crystals', [(0, '1558b0'), (.5, '1b93ef'), (.8, '48c4ff'), (1, 'a2ecff')], (-.4, 1.)),
}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
K = .006


def P(x, gx, gy):
    return V((x, (870 - gx) * K, (1215 - gy) * K))


EMPTIES.append(('Anim_Corpo', P(0, 870, 850), ROOT))
navy, slate, crim = lit('navy'), lit('slate', 0, 3, .1), lit('crim', 0, 3, .1)


def skin(i, c, n):
    """blue scales with some slate facets"""
    return slate(i, c, n) if R.random() < .28 else navy(i, c, n)


# ================================================================ scaled segments (necks and tail)
def segment(part, cur, x0, x1, r0, r1, lap=.38, chev=.42, vein=True, flare=1.13):
    """one overlapping ring of scales: crimson belly plate, blue sides, a glowing vein between them.
    r = (half height, half width). The wide end lies over the segment before it, so the joint can bend."""
    L = x1 - x0
    A0 = (0, 35, 70, 100, 116, 146, 180, 214, 244, 260, 290, 325)
    A1 = (0, 35, 70, 106, 112, 146, 180, 214, 248, 254, 290, 325)
    rr = []
    for x, q, ang in ((x0 - L * lap, flare * .78, A0), (x0 - L * lap, flare * .97, A0), (x0 - L * (lap - .13), flare, A0), (x0 + L * .35, flare * .965, A1), (x1 + L * .05, .925, A1)):
        c, t, u, s = cur.at(x)
        k = max(0, min(1, (x - x0) / L))
        h, w = (r0[i] + (r1[i] - r0[i]) * k for i in (0, 1))
        ring = []
        for a in ang:
            a = rad(a)
            shift = -chev * L * (max(0, -cos(a)) ** 1.5 + .55 * max(0, cos(a)) ** 2)
            ring.append(c + (u * cos(a) * h + s * sin(a) * w) * q * (1.09 if a == pi else 1) + t * shift)
        rr.append(ring)

    def col(i, c, n):
        r, k = divmod(i, 12)
        if i >= 48:
            return 'dark', 1
        if r < 2:
            return ('navy', 0) if k in (0, 1, 2, 9, 10, 11) else ('crim', 0)
        if k in (3, 8):
            return ('vein', {j: (.8 if (j // 12) % 2 else 1.) for j in range(60)}) if vein else ('navy', 0)
        if k in (4, 5, 6, 7):
            return 'crim', max(1, min(3, int(round(2 + .7 * n.z + (.4 if k in (5, 6) else -.3) + R.uniform(-.15, .15)))))
        return 'navy', max(0, min(3, int(round(1.4 + .9 * n.z + R.uniform(-.4, .4)))))
    loft(part, rr, col)


def crest(part, cur, x0, x1, r, h, w, sweep):
    """crimson plate on the back, swept towards the tail"""
    a, b = (x1, x0) if sweep < 0 else (x0, x1)
    L = b - a
    pts = []
    for x, q, up in ((a, .55, r * .96), (a + L * .62, 1, r * .90), (b, .7, r * .93)):
        c, t, u, s = cur.at(x)
        pts += [c + u * up + s * w * q, c + u * up - s * w * q]
        if x == a:
            pts.append(c + u * (r + h * .18))
    c, t, u, s = cur.at(b + L * .32)
    pts.append(c + u * (r + h))
    hull(part, pts, lambda i, cc, n: ('crim', 1 if n.dot(u) > .3 else 0 if R.random() < .5 else 1), 3)


def chain(name, group, cur, n, radius, parent, sweep, crest_h, x_end=1., vein=True):
    out = []
    for i in range(n):
        x0, x1 = x_end * i / n, x_end * (i + 1) / n
        p = Part('%s_%02d' % (name, i + 1), group, cur.at(x0)[0], parent)
        segment(p, cur, x0, x1, radius(x0), radius(x1), vein=vein)
        r = radius((x0 + x1) / 2)
        crest(p, cur, x0, x1, r[0], crest_h(i / n), r[1] * .52, sweep)
        parent = p.name
        out.append(p)
    return out


def table(*rows):
    return lambda x: tuple(float(np.interp(x, [r[0] for r in rows], [r[k] for r in rows])) for k in (1, 2))


# ================================================================ body
BODY = Part('Body', 'Body', P(0, 870, 850), 'Anim_Corpo')
rows = [(640, 772, 915, .50), (690, 742, 955, .72), (765, 730, 975, .86), (850, 728, 985, .90), (935, 712, 990, .94), (1020, 672, 1000, .96), (1100, 650, 1000, .90), (1170, 690, 985, .72)]
rr = []
for gx, t, b, w in rows:
    r = []
    for k in range(14):
        c, s = sq(2 * pi * (k + .5) / 14, .88)
        j = R.uniform(-.025, .025)
        r.append(P((w + j) * s, gx + R.uniform(-9, 9), (t + b) / 2 - ((b - t) / 2) * c))
    rr.append(r)
loft(BODY, rr, lambda i, c, n: crim(i, c + V(), n + V((0, 0, .5))) if n.z < -.45 or c.z < 1.72 else skin(i, c, n))
back = Curve([P(0, 1010, 850), P(0, 900, 850), P(0, 790, 850), P(0, 640, 850)], (0, 0, 1))
top = lambda gx: float(np.interp(gx, [r[0] for r in rows], [r[1] for r in rows]))
for g0, g1, h, w in ((1035, 960, .30, .34), (965, 890, .34, .36), (893, 815, .36, .36), (820, 742, .36, .34), (747, 672, .34, .30)):
    pts = [P(s * w * q, g, top(g) + d) for s in (1, -1) for g, q, d in ((g0, .5, 6), ((g0 + g1) / 2 - 8, 1, 12), (g1, .75, 6))]
    pts += [P(0, g0, top(g0) - 14), P(0, g1 - 22, top(g1) - h / K)]
    hull(BODY, pts, lambda i, c, n: ('crim', 1 if n.z > .55 else 0 if n.y < 0 else 1), 3)
CHEST = Part('Chest', 'Chest', P(0, 1100, 850), 'Body')
rr = []
for gy, g0, g1, w in ((700, 1000, 1225, .62), (755, 1000, 1258, .80), (820, 1000, 1262, .86), (890, 1000, 1240, .80), (950, 1010, 1200, .62), (1000, 1030, 1140, .36)):
    r = []
    for k in range(14):
        c, s = sq(2 * pi * k / 14, .92)
        r.append(P(w * s, (g0 + g1) / 2 + (g1 - g0) / 2 * c, gy - (0 if c < 0 else -34 * c ** 3)))
    rr.append(r)
loft(CHEST, rr, lambda i, c, n: slate(i, c, n) if c.z > 1.75 else ('crim', 0 if n.z < -.6 else 1))
z = lambda gy: (1215 - gy) * K


def lines(part, target, strokes, d, u, lift=.012):
    """glowing cracks drawn over the facets"""
    for i, st in enumerate(strokes):
        decal(part, target, stroke(st, .022), d, u, 'vein', lift + .002 * (i % 3), .05)


CV = Part('Chest_Veins', 'Magical_Energy', CHEST.origin, 'Chest')
lines(CV, CHEST, [[(-.80, z(745), .02), (-.52, z(772), .05), (-.25, z(815), .06), (0, z(852), .07), (.25, z(815), .06), (.52, z(772), .05), (.80, z(745), .02)],
                  [(-.86, z(800), .0), (-.62, z(838), .05), (-.32, z(890), .06), (0, z(925), .07), (.32, z(890), .06), (.62, z(838), .05), (.86, z(800), .0)],
                  [(-.55, z(925), .0), (-.30, z(958), .05), (0, z(985), .055), (.30, z(958), .05), (.55, z(925), .0)],
                  [(-.52, z(772), .04), (-.66, z(832), .04)], [(.52, z(772), .04), (.66, z(832), .04)]], (0, -1, 0), (1, 0, 0))
yz = lambda pts: [((870 - g) * K, z(y), w * K) for g, y, w in pts]
FV = Part('Flank_Veins', 'Magical_Energy', BODY.origin, 'Body')
for s in (1, -1):
    lines(FV, BODY, [yz(q) for q in ([(832, 796, 0), (882, 800, 8), (893, 830, 9), (922, 858, 9), (965, 866, 0)], [(882, 800, 8), (935, 768, 0)],
                                     [(922, 858, 8), (906, 902, 0)], [(935, 785, 5), (962, 822, 0)], [(835, 880, 0), (860, 905, 6), (850, 940, 0)])], (s, 0, .15), (0, 1, 0))

# ================================================================ necks
NECKS = {
    'Center': (Curve([P(0, 1055, 815), P(0, 1120, 715), P(0, 1128, 610), P(0, 1088, 510), P(0, 1068, 420), P(0, 1092, 330), P(0, 1150, 278), P(0, 1222, 262)], (0, 1, .3)),
               table((0, .74, .62), (.25, .62, .54), (.55, .45, .43), (.8, .37, .37), (1, .33, .33)), 9)}
for s, side in ((1, 'Left'), (-1, 'Right')):
    NECKS[side] = (Curve([P(s * .42, 1060, 800), P(s * .70, 1125, 715), P(s * .92, 1125, 625), P(s * 1.04, 1092, 540), P(s * 1.10, 1085, 465), P(s * 1.14, 1118, 415), P(s * 1.20, 1170, 400)], (0, 1, .3)),
                   table((0, .52, .46), (.3, .45, .41), (.6, .35, .34), (.85, .29, .29), (1, .27, .27)), 7)
HEADS, INFO = {}, {}      # INFO: notes for the animation, kept on the objects
for side, (cur, radius, n) in NECKS.items():
    HEADS[side] = chain('Neck_' + side, 'Neck_' + side, cur, n, radius, 'Body', -1, lambda t, k=(1 if side == 'Center' else .8): (.30 + .06 * sin(pi * t)) * k)[-1]


# ================================================================ heads
def head(side, O, yaw, pitch, roll, s, parent, gape):
    """dragon head in its own axes: u forward, l to its left, z up"""
    F = Matrix.Rotation(rad(yaw), 3, 'Z') @ Matrix.Rotation(rad(pitch), 3, 'X') @ Matrix.Rotation(rad(roll), 3, 'Y')
    fw, lf, up = F @ V((0, -1, 0)), F @ V((1, 0, 0)), F @ V((0, 0, 1))
    H = lambda u, l, q: O + (fw * u + lf * l + up * q) * s
    g = 'Head_' + side
    SK = Part('Head_' + side, g, O, parent)
    #      u, top, brow x z, temple x z, cheek x z, lip x z, palate
    S = [(-.22, .20, .20, .16, .27, .0, .20, -.18, .10, -.24, -.24), (.05, .38, .27, .31, .40, .10, .40, -.12, .28, -.27, -.24), (.32, .45, .30, .36, .46, .13, .45, -.08, .36, -.24, -.18),
         (.56, .41, .29, .33, .41, .13, .41, -.06, .35, -.20, -.13), (.78, .30, .22, .24, .31, .08, .34, -.06, .31, -.19, -.11), (1.02, .22, .16, .19, .23, .05, .28, -.07, .27, -.19, -.11),
         (1.24, .21, .15, .18, .22, .05, .25, -.07, .24, -.20, -.12), (1.38, .15, .12, .12, .17, .02, .19, -.08, .18, -.22, -.14), (1.45, .04, .07, .02, .10, -.03, .11, -.10, .10, -.20, -.16)]
    rr = []
    for u, top_, bx, bz, tx, tz, cx, cz, lx, lz, pz in S:
        half = [(bx, bz), (tx, tz), (cx, cz), (lx, lz)]
        rr.append([H(u, 0, top_)] + [H(u, a, b) for a, b in half] + [H(u, 0, pz)] + [H(u, -a, b) for a, b in reversed(half)])

    def col(i, c, n):
        r, k = divmod(i, 10)
        if i < 80 and k in (4, 5):
            return 'mouth', 1 if r > 1 else 2
        m = n.dot(up)
        return 'navy', max(0, min(3, int(round(1.55 + 1.2 * m + R.uniform(-.3, .3)))))
    loft(SK, rr, col)
    for q in (1, -1):
        # angry brow over the eyes, nostril ridge, cheek and temple spikes
        hull(SK, [H(*p) for p in ((.30, q * .33, .36), (.30, q * .47, .24), (.62, q * .40, .30), (.62, q * .30, .37), (.98, q * .245, .15), (.98, q * .17, .22), (.60, q * .43, .235), (.94, q * .26, .10))],
             lambda i, c, n: ('navy', 3 if n.dot(up) > .3 else 1), 3)
        hull(SK, [H(*p) for p in ((1.14, q * .10, .19), (1.14, q * .21, .10), (1.38, q * .09, .16), (1.38, q * .19, .05), (1.28, q * .15, .25), (1.36, q * .15, .19))], ('navy', 2), 3)
        disc(SK, H(1.375, q * .145, .125), fw + lf * q * .5, .045 * s, .03 * s, ('dark', 0), .03, up, 6)
        for root, tip, w in (((.12, .36, .16), (-.42, .66, .34), .13), ((.10, .38, -.04), (-.36, .70, .06), .11), ((.16, .36, -.18), (-.20, .62, -.18), .09), ((.02, .22, .34), (-.42, .40, .56), .11)):
            spike(SK, H(root[0], q * root[1], root[2]), H(tip[0], q * tip[1], tip[2]), w * s, .06 * s, up, lambda i, c, n: ('navy', 2 if n.dot(up) > 0 else 0))
    crystal(SK, H(.40, 0, .40), H(.24, 0, .80), .085 * s, 'gem')
    crystal(SK, H(.62, 0, .33), H(.52, 0, .54), .055 * s, 'gem')
    HN = Part('Horns_' + side, 'Horns', H(.2, 0, .3), SK.name)
    for q in (1, -1):
        cur = Curve([H(.26, q * .17, .30), H(.02, q * .27, .52), H(-.24, q * .44, .68), H(-.44, q * .54, .92), H(-.55, q * .52, 1.18), H(-.66, q * .46, 1.42)], up)
        tube(HN, cur, [(0, .15 * s, .125 * s), (.2, .135 * s, .115 * s), (.42, .115 * s, .10 * s), (.62, .085 * s, .075 * s), (.82, .05 * s, .045 * s), (1, .004, .004)],
             lambda i, c, n: ('horn', max(0, min(3, int(round(1.5 + 1.3 * n.dot(up) + R.uniform(-.3, .3)))))), 6)
    # three eyes on each side, set on the skin
    tree = BVHTree.FromPolygons([tuple(v) for v in SK.v], SK.f)
    EY = Part('Eyes_' + side, 'Eyes', O, SK.name)
    for q in (1, -1):
        for u, y, rx, ry, tilt in ((.70, .120, .125, .082, -20), (.985, .015, .052, .034, -14), (.40, .01, .058, .040, -8)):
            o = H(u, q * 1.2, y)
            d = (H(u, 0, y) - o).normalized()
            hit, nn, _, _ = tree.ray_cast(o, d)
            nn = nn if nn.dot(d) < 0 else -nn
            nn = (nn + fw * .30 + up * .05).normalized()
            t = Matrix.Rotation(rad(tilt * q), 3, nn) @ up
            c = hit + nn * .014 * s
            disc(EY, c, nn, rx * 1.28 * s, ry * 1.42 * s, ('dark', 0), .07 * s, t, 10, .35)
            disc(EY, c + nn * .012 * s, nn, rx * s, ry * s, ('amber', 1), .03 * s, t, 10, .35)
            disc(EY, c + nn * .017 * s, nn, rx * .62 * s, ry * .72 * s, ('amber', 3), .02 * s, t, 8, .2)
            if rx > .1:
                disc(EY, c + nn * .021 * s, nn, rx * .13 * s, ry * .78 * s, ('dark', 0), .02 * s, t, 6)
    # lower jaw, already open; it turns on its own joint
    J0 = H(.10, 0, -.20)
    jr = Matrix.Rotation(rad(gape), 3, lf)
    HJ = lambda u, l, q: J0 + jr @ (H(u, l, q) - J0)
    JW = Part('Jaw_' + side, g, J0, SK.name)
    rr = []
    for u, w, t, b in ((-.06, .27, -.16, -.40), (.18, .36, -.21, -.46), (.48, .33, -.22, -.42), (.80, .27, -.22, -.38), (1.08, .22, -.22, -.36), (1.24, .15, -.21, -.33), (1.30, .07, -.22, -.29)):
        rr.append([HJ(u, l * w, h) for l, h in ((0, t - .035), (.72, t - .02), (1, t + .012), (1, (t + b) / 2 - .02), (.55, b), (-.55, b), (-1, (t + b) / 2 - .02), (-1, t + .012), (-.72, t - .02))])
    loft(JW, rr, lambda i, c, n: ('mouth', 2 if i % 9 in (0, 8) else 1) if i < 54 and i % 9 in (0, 1, 7, 8) else ('navy', max(0, min(3, int(round(1.3 + n.dot(up) + R.uniform(-.3, .3)))))))
    for q in (1, -1):
        spike(JW, HJ(.12, q * .31, -.36), HJ(-.28, q * .50, -.50), .10 * s, .05 * s, up, ('navy', 1))
        spike(JW, HJ(.95, q * .12, -.34), HJ(.80, q * .16, -.52), .05 * s, .04 * s, fw, ('navy', 0))
    spike(JW, HJ(1.18, 0, -.31), HJ(1.06, 0, -.50), .06 * s, .05 * s, fw, ('navy', 1))
    TT = Part('Upper_Teeth_' + side, 'Teeth', O, SK.name)
    TJ = Part('Lower_Teeth_' + side, 'Teeth', J0, JW.name)
    tooth = lambda i, c, n: ('tooth', 3 if n.dot(fw) > .2 else 2)
    for q in (1, -1):
        for u, l, w in ((1.34, .15, .20), (1.20, .215, .13), (1.05, .245, .11), (.90, .265, .15), (.74, .285, .10), (.58, .315, .09)):
            spike(TT, H(u, q * l, -.17), H(u + .02, q * l * .97, -.19 - w), .034 * s, .034 * s, fw, tooth)
        for u, l, w in ((1.20, .115, .17), (1.05, .185, .11), (.90, .215, .10), (.74, .245, .13), (.58, .27, .09)):
            spike(TJ, HJ(u, q * l, -.225), HJ(u + .01, q * l, -.20 + w), .032 * s, .032 * s, fw, tooth)
    spike(TT, H(1.41, 0, -.17), H(1.42, 0, -.29), .03 * s, .03 * s, fw, tooth)
    TG = Part('Tongue_' + side, 'Tongues', HJ(.35, 0, -.20), JW.name)
    cur = Curve([HJ(.25, 0, -.21), HJ(.65, 0, -.13), HJ(1.05, 0, -.13), HJ(1.36, 0, -.22), HJ(1.52, 0, -.36)], up)
    tube(TG, cur, [(0, .035 * s, .13 * s), (.35, .035 * s, .12 * s), (.7, .03 * s, .095 * s), (.98, .024 * s, .06 * s)], lit('tong', 1, 3, .1), 6)
    c, t, uu, ss = cur.at(.95)
    for q in (1, -1):
        spike(TG, c + ss * q * .025 * s, c + (t * .24 + ss * q * .10 - uu * .02) * s, .035 * s, .022 * s, uu, ('tong', 2))
    INFO[JW.name] = {'axis': tuple(lf), 'gape': gape, 'mouth': tuple(HJ(1.15, 0, .0))}
    return SK


for side, yaw, pitch, roll, s, gape in (('Center', 0, 9, 0, .94, 27), ('Left', 30, 13, -4, .77, 25), ('Right', -25, 15, 5, .77, 31)):
    cur = NECKS[side][0]
    head(side, cur.at(1)[0], yaw, pitch, roll, s, HEADS[side].name, gape)

# ================================================================ legs


def limb(part, pts, rows, col=skin, n=8, up=(0, -1, 0)):
    tube(part, Curve(pts, up), rows, col, n, .9, .5)


def foot(part, ankle, gx, x, s, w, toes):
    """broad foot and dark claws. gx = back of the heel"""
    pts = [P(x + a * w, gx + b, gy) for a in (-.8, .8) for b, gy in ((0, 1212), (0, 1180))]
    pts += [P(x + a * w * 1.05, gx + 95, 1213) for a in (-1, 1)] + [P(x + a * w * .85, gx + 80, 1175) for a in (-1, 1)]
    pts += [P(ankle.x + a * w * .72, 870 - ankle.y / K + b, 1215 - ankle.z / K) for a in (-1, 1) for b in (-34, 34)]
    hull(part, pts, skin, 5)
    for t in toes:
        a = rad(t * 25)
        b = V((x + t * w * .72, (870 - gx - 82) * K, 0))
        d = V((sin(a), -cos(a), 0))
        hull(part, [b + d * f * .34 + V((d.y, -d.x, 0)) * e * .105 * (1 - f * .25) + V((0, 0, h)) for f, e, h in
                    ((-.3, -1, .02), (-.3, 1, .02), (1, -1, .02), (1, 1, .02), (-.3, -.8, .22), (-.3, .8, .22), (.55, -.7, .25), (.55, .7, .25), (1, -.7, .15), (1, .7, .15))], skin, 5)
        q = b + d * .30 + V((0, 0, .13))
        spike(part, q, b + d * .62 + V((0, 0, .012)), .075, .085, (0, 0, 1), lambda i, c, n: ('horn', 3 if n.z > .3 else 1), .055, 5)


for s, side in ((1, 'Left'), (-1, 'Right')):
    up = Part('Front_%s_Upper_Leg' % side, 'Legs', P(s * 1.00, 1075, 830), 'Body')
    rock(up, P(s * 1.06, 1078, 832), (.44, .50, .58), skin, 22, 3)
    rock(up, P(s * 1.13, 1052, 935), (.36, .40, .42), skin, 18, 5)
    lo = Part('Front_%s_Lower_Leg' % side, 'Legs', P(s * 1.14, 1046, 990), up.name)
    limb(lo, [P(s * 1.14, 1040, 950), P(s * 1.17, 1060, 1040), P(s * 1.20, 1112, 1165)], [(0, .26, .24), (.18, .37, .34), (.42, .36, .34), (.72, .27, .26), (1, .25, .25)],
         lambda i, c, n: ('slate', 1 if n.y > 0 else 2) if c.z < .75 and R.random() < .6 else skin(i, c, n))
    ft = Part('Front_%s_Foot' % side, 'Legs', P(s * 1.20, 1110, 1150), lo.name)
    foot(ft, P(s * 1.20, 1110, 1135), 1062, s * 1.23, s, .30, (-1.1, -.37, .37, 1.1))
    g = Part('Shoulder_Crystals_' + side, 'Energy_Crystals', up.origin, up.name)
    for a, b, w in (((1.24, 1062, 765), (1.46, 1026, 668), .125), ((1.38, 1020, 806), (1.62, 990, 770), .085), ((1.46, 1082, 822), (1.66, 1080, 778), .075), ((1.38, 1128, 806), (1.56, 1132, 768), .06)):
        crystal(g, P(s * a[0], *a[1:]), P(s * b[0], *b[1:]), w, 'gem', (s, 0, 0))
    g = Part('Foreleg_Crystals_' + side, 'Energy_Crystals', lo.origin, lo.name)
    for a, b, w in (((1.36, 1006, 1012), (1.60, 938, 930), .10), ((1.38, 1024, 1068), (1.60, 962, 1030), .075)):
        crystal(g, P(s * a[0], *a[1:]), P(s * b[0], *b[1:]), w, 'gem', (s, 0, 0))
    v = Part('Foreleg_Veins_' + side, 'Magical_Energy', lo.origin, lo.name)
    lines(v, lo, [yz([(1032, 1020, 0), (1052, 1052, 8), (1072, 1062, 8), (1086, 1088, 0)])], (s, 0, 0), (0, 1, 0))
    v = Part('Shoulder_Veins_' + side, 'Magical_Energy', up.origin, up.name)
    lines(v, up, [yz([(1010, 880, 0), (1034, 905, 7), (1070, 900, 8), (1100, 925, 0)])], (s, 0, 0), (0, 1, 0))

    th = Part('Hind_%s_Upper_Leg' % side, 'Legs', P(s * .80, 735, 850), 'Body')
    rock(th, P(s * .84, 738, 872), (.42, .60, .66), skin, 24, 11, Matrix.Rotation(rad(18), 3, 'X'))
    limb(th, [P(s * .90, 742, 930), P(s * .95, 785, 1025)], [(0, .42, .33), (.6, .34, .30), (1.05, .24, .25)])
    sh = Part('Hind_%s_Lower_Leg' % side, 'Legs', P(s * .95, 785, 1015), th.name)
    limb(sh, [P(s * .95, 795, 1005), P(s * .96, 730, 1045), P(s * .97, 655, 1090)], [(0, .22, .24), (.35, .30, .28), (.8, .25, .24), (1.05, .20, .20)])
    limb(sh, [P(s * .97, 652, 1070), P(s * .97, 664, 1120), P(s * .97, 674, 1165)], [(0, .22, .22), (.5, .24, .23), (1, .22, .22)])
    ft = Part('Hind_%s_Foot' % side, 'Legs', P(s * .97, 670, 1150), sh.name)
    foot(ft, P(s * .97, 672, 1130), 628, s * .98, s, .27, (-1, 0, 1))
    g = Part('Hock_Crystal_' + side, 'Energy_Crystals', sh.origin, sh.name)
    crystal(g, P(s * 1.02, 622, 1085), P(s * 1.10, 592, 1030), .07, 'gem', (s, 0, 0))
    v = Part('Thigh_Veins_' + side, 'Magical_Energy', th.origin, th.name)
    lines(v, th, [yz(q) for q in ([(684, 868, 0), (728, 888, 8), (742, 852, 9), (776, 896, 9), (784, 945, 0)], [(728, 888, 7), (738, 915, 0)])], (s, 0, 0), (0, 1, 0))

# ================================================================ tail
TAIL = Curve([P(0, 725, 850), P(0, 640, 868), P(0, 545, 930), P(0, 450, 1005), P(-.06, 355, 1058), P(-.26, 262, 1082), P(-.62, 180, 1080), P(-1.05, 120, 1055)], (0, .3, 1))
tr = table((0, .58, .60), (.18, .50, .50), (.45, .34, .34), (.75, .20, .21), (1, .13, .14))
last = chain('Tail', 'Tail', TAIL, 11, tr, 'Body', 1, lambda t: .26 * (1 - .55 * t), vein=False)[-1]
FAN = Part('Tail_Blades', 'Tail', TAIL.at(1)[0], last.name)
c, t, u, s = TAIL.at(1)
rock(FAN, c + t * .10, (.20, .20, .17), skin, 14, 4)
for a, b, h, w in ((1.15, 0, .12, .21), (.62, .50, .16, .14), (.62, -.50, .0, .14), (.48, .06, .62, .14), (.16, .28, .42, .11), (.34, -.10, -.40, .12)):
    spike(FAN, c + t * .08, c + t * (.12 + a) + s * b + u * h, w, .07, u, lambda i, cc, n: ('navy', 2 if n.z > .2 else 0))

# ================================================================ wings
for s, side in ((1, 'Left'), (-1, 'Right')):
    sh, el, wr = P(s * .42, 985, 690), P(s * 1.40, 850, 575), P(s * 2.06, 868, 300)
    F1 = [wr, P(s * 2.98, 690, 368), P(s * 3.42, 520, 492), P(s * 3.40, 405, 640)]
    F2 = [wr, P(s * 2.52, 600, 460), P(s * 2.50, 425, 655)]
    F3 = [wr, P(s * 2.00, 690, 505), P(s * 1.72, 590, 672)]
    AN = P(s * .50, 850, 735)
    names = {}
    arm = Part('Wing_%s' % side, 'Wings', sh, 'Body')
    hand = Part('Wing_%s_Hand' % side, 'Wings', wr, arm.name)
    tipp = Part('Wing_%s_Tip' % side, 'Wings', wr, hand.name)
    ma = Part('Membrane_%s_Inner' % side, 'Wing_Membranes', sh, arm.name)
    mh = Part('Membrane_%s_Middle' % side, 'Wing_Membranes', wr, hand.name)
    mt = Part('Membrane_%s_Outer' % side, 'Wing_Membranes', wr, tipp.name)
    INFO[arm.name] = {'finger1': tuple(F1[-1]), 'finger2': tuple(F2[-1]), 'finger3': tuple(F3[-1])}
    out = V((s * .55, -.35, .75)).normalized()

    def bone(part, pts, r0, r1, claw):
        cur = Curve(pts, out, 6)
        k = [0]
        for a, b in zip(pts, pts[1:]):
            k.append(k[-1] + (b - a).length)
        ks = [x / k[-1] for x in k]
        rows = [(-.02, r0 * .8, r0 * .8)]
        for x in ks[1:-1]:                       # knuckles
            q = r0 + (r1 - r0) * x
            rows += [(x - .06, q * .88, q * .88), (x, q * 1.22, q * 1.22), (x + .06, q * .86, q * .86)]
        rows += [(.94, r1 * .95, r1 * .95), (.965, r1 * 1.35, r1 * 1.35), (1, r1 * 1.25, r1 * 1.25)]
        tube(part, cur, rows, skin, 6)
        c, t, u, sd = cur.at(1)
        spike(part, c - t * .02, c + t * claw + V((-s * .06, .05, -.12)), r1 * 1.15, r1 * 1.15, u, 'tip', .04, 5)
    # upper arm and forearm
    tube(arm, Curve([P(s * .20, 1020, 720), sh, sh.lerp(el, .5) + V((0, 0, -.04)), el], out), [(0, .30, .34), (.22, .32, .30), (.6, .24, .22), (.9, .19, .18), (1, .16, .16)], skin, 7)
    rock(arm, el, (.20, .20, .20), skin, 12, 2)
    tube(arm, Curve([el, el.lerp(wr, .5) + V((s * .05, -.10, 0)), wr], out), [(0, .17, .17), (.3, .19, .18), (.75, .15, .15), (1, .17, .17)], skin, 7)
    rock(arm, wr + V((0, 0, .03)), (.21, .22, .22), skin, 14, 6)
    spike(arm, wr + V((0, 0, .08)), wr + V((s * .42, .34, .46)), .13, .13, (0, 0, 1), 'tip', .13, 5)
    crystal(arm, wr + V((s * .02, -.16, .0)), wr + V((s * .02, -.36, .16)), .07, 'gem')
    bone(hand, F2, .115, .075, .50)
    bone(hand, F3, .110, .070, .44)
    bone(tipp, F1, .125, .080, .55)

    def web(part, A, B, sag, notch, nr=5, nc=5, flip=1):
        """membrane between two fingers: hollow, with a torn edge that ends in points on the bones"""
        ca, cb = Curve(A, out, 6), Curve(B, out, 6)
        g = []
        for i in range(nr):
            t = i / (nr - 1)
            r = []
            for j in range(nc):
                k = j / (nc - 1)
                e = (1 - notch * sin(pi * k) - .05 * (j % 2)) if t > 0 else 1
                q = .02 + .93 * t * e
                p = ca.at(q)[0].lerp(cb.at(q)[0], k)
                nrm = (B[-1] - A[0]).cross(A[-1] - A[0]).normalized()
                r.append(p + nrm * flip * sag * sin(pi * k) * sin(pi * min(1, t * .8 + .1)))
            g.append(r)
        sheet(part, g, .035, lambda i, j, side_: ('memb', 0 if side_ == 2 else (1 if j % 2 else 2) + (1 if i > 2 and j % 2 == 0 and R.random() < .5 else 0)))
    web(mt, F1, F2, .16 * s, .22)
    web(mh, F2, F3, .14 * s, .20)
    # inner membrane: finger 3, forearm and arm down to the body
    base = [F3[0], F3[1], F3[2]]
    inner = [wr, el, sh.lerp(el, .35) + V((0, .06, -.05)), AN]
    ca, cb = Curve(base, out, 6), Curve([wr, wr.lerp(el, .5), el, el.lerp(AN, .5) + V((0, .02, .05)), AN], out, 6)
    g = []
    for i in range(6):
        t = i / 5
        r = []
        for j in range(6):
            k = j / 5
            e = 1 - .30 * sin(pi * k) ** .8 - .04 * (j % 2) if t > 0 else 1
            q = .02 + .95 * t * e
            r.append(ca.at(q)[0].lerp(cb.at(.02 + .98 * t * (e if j < 5 else 1))[0], k) + V((-s * .02, .10, -.02)) * sin(pi * k) * sin(pi * t))
        g.append(r)
    sheet(ma, g, .035, lambda i, j, side_: ('memb', 0 if side_ == 2 else (1 if j % 2 else 2) + (1 if i > 3 and j == 2 else 0)))

# crystals along the upper back, between the wings
BC = Part('Back_Crystals', 'Energy_Crystals', BODY.origin, 'Body')
for s in (1, -1):
    for a, b, w in (((.52, 1040, 690), (.66, 1005, 598), .11), ((.50, 900, 738), (.62, 868, 690), .075), ((.44, 815, 750), (.54, 785, 706), .065)):
        crystal(BC, P(s * a[0], *a[1:]), P(s * b[0], *b[1:]), w, 'gem', (s, 0, 0))

# the fly of the idle: hidden, the animation shows it
FLY = Part('Tiny_Fly', 'Effects', P(0, 1500, 200), ROOT)
rock(FLY, FLY.origin, (.05, .08, .05), ('dark', 1), 10, 1)
for s in (1, -1):
    hull(FLY, [FLY.origin + V(p) for p in ((s * .02, 0, .04), (s * .16, .05, .11), (s * .18, .12, .10), (s * .05, .09, .05), (s * .08, .06, .07))], ('neon', 3), 1)

result = build(('Tiny_Fly',))
for n, d in INFO.items():
    for k, x in d.items():
        bpy.data.objects[n][k] = x
