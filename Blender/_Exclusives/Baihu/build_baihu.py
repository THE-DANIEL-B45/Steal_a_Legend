"""Builds Baihu, the celestial white tiger: white faceted fur, silver and glowing blue stripes laid on the surface, a jaw that opens on a
blue mouth, and a small universe around the body (smoke ribbons, spiral galaxies, stars). 1 unit = 1 stud, faces -Y.
Q(x, y, z): units of the reference (10 pixels of the enlarged front view), z above the ground.
Rigid pivots, no bones: Hips > Spine > Chest > Neck > Head > Jaw, four legs, five pieces of tail.
Hidden until an animation shows them: Eyelids, Mouth_Glow, Roar_*, Ripple_*, Burst_*, Puff_*, Trail_*."""
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = globals().get('OUT_DIR', BL + r"\_Exclusives\Baihu"), 'Baihu', 'BH_', 'Baihu_Root'
PAL = {
    'fur':    ('8fa3bf', 'b8c6da', 'd9e2ee', 'f1f5fa'),
    'shade':  ('566a8a', '7388a8', '93a6c2', 'b0c0d6'),
    'silver': ('2c3850', '3f4e69', '586a88', '8796aa'),
    'claw':   ('28344c', '44546e', '6a7c98', '9aabc4'),
    'nose':   ('1c2a44', '2c4164', '40608c', '6a90b8'),
    'ear':    ('2a78b0', '3f9fd2', '6cc8ec', 'a8e6fa'),
    'eye':    ('0c86c4', '39dfff', '9af4ff', 'ffffff'),
    'mouth':  ('062a4c', '0a4a7c', '087ebd', '22b4ec'),
    'tooth':  ('b4c2d4', 'dbe4ee', 'f2f6fa', 'ffffff'),
}
MATERIAL = {'fur': 'Baihu_Fur_White', 'shade': 'Baihu_Fur_Shadow', 'silver': 'Baihu_Silver_Stripes', 'claw': 'Baihu_Claws', 'nose': 'Baihu_Nose', 'ear': 'Baihu_Ear', 'eye': 'Baihu_Eye_Emission',
            'mouth': 'Baihu_Mouth_Interior', 'tooth': 'Baihu_Teeth'}
GLOW = {'eye': 1., 'ear': .15, 'mouth': .35}
GRAD = {'blue': ('Baihu_Blue_Stripes', [(0, '176ca7'), (.35, '1fa4e0'), (.7, '36cfff'), (1, 'b9f4ff')], (-1, 1)),
        'core': ('Baihu_Mouth_Emission', [(0, '087ebd'), (.4, '22c4f8'), (.75, '8cf0ff'), (1, 'ffffff')], (-2, 1)),
        'neb': ('Baihu_Nebula', [(0, 'c8f2ff'), (.25, '7cc4f4'), (.5, '4a78d8'), (.75, '6c56c8'), (1, 'a070dc')], (-1.4, 1)),
        'cblue': ('Baihu_Cosmic_Blue', [(0, 'e8fcff'), (.35, '7ce4ff'), (.7, '36b0f4'), (1, '3156a8')], (-1.4, 1)),
        'cwhite': ('Baihu_Cosmic_White', [(0, 'ffffff'), (.6, 'd4f6ff'), (1, '8cd4ff')], (-1.5, 1))}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
SRC = open(BL + r"\_Kit\shapes_kit.py", encoding="utf-8").read()
A = "pts += [base - d * w * .75 + s * w * q + V((0, 0, u)) for q in (-.7, .7) for u in (0, h * .5)]"
assert A in SRC                                                 # heel of the kit's paw, rounded for a cat
exec(SRC.replace(A, "pts += [base - d * w * k + s * w * q + V((0, 0, u)) for q, k, u in ((-.6, .25, 0), (.6, .25, 0), (-.62, .74, h * .42), (.62, .74, h * .42), (0, .86, h * .55), (0, .5, 0))]"))
K = .0395
SIDES = ((1, 'L'), (-1, 'R'))
Q = lambda x, y, z: V((x * K, y * K, z * K))
SHADE, CLAW, NOSE, TOOTH = tone('shade', 0, 3, 1.5, 1.2, .5), tone('claw', 0, 3, 1.5, 1., .3), tone('nose', 0, 3, 1.5, 1.4, .2), tone('tooth', 0, 3, 2.2, .8, .2)


def FUR(i, c, n):
    """white above and in front, blue grey below, like the reference"""
    k = n.z * .95 - .25 * n.y + .18 * (c.z / K - 50) / 50
    if k < -.45:
        return 'shade', max(0, min(3, int(round(2.6 + 1.6 * (k + .45) + R.uniform(-.5, .5)))))
    return 'fur', max(0, min(3, int(round(2.15 + 1.15 * k + R.uniform(-.55, .55)))))


def tri(part, rings, col, caps=(True, True)):
    """like loft, with triangles: every other ring is turned by half a step before (see ring)"""
    n = len(rings[0])
    v = [p for r in rings for p in r]
    f = []
    for i in range(len(rings) - 1):
        for k in range(n):
            a, b, c, d = i * n + k, i * n + (k + 1) % n, (i + 1) * n + k, (i + 1) * n + (k + 1) % n
            f += [[a, b, c], [b, d, c]] if i % 2 == 0 else [[a, b, d], [a, d, c]]
    if caps[0]:
        f.append(list(range(n)))
    if caps[1]:
        f.append([(len(rings) - 1) * n + k for k in range(n)])
    part.solid(v, f, col)


#        y, top, bottom, half width
PROF = [(-34, 76, 58, 9), (-29, 85, 47, 18), (-19, 91, 41, 23.5), (-8, 90.5, 39.5, 25), (4, 87, 40.5, 24), (16, 84, 43, 21.5), (28, 83, 45.5, 21), (38, 82, 48, 21), (46, 78, 51, 18), (52, 71, 56, 11)]


def prof(y):
    return [float(np.interp(y, [p[0] for p in PROF], [p[i] for p in PROF])) for i in (1, 2, 3)]


def ring(y, i, n=12, k=1., p=.92):
    t, b, w = prof(y)
    out = []
    for j in range(n):
        c, s = sq(2 * pi * (j + (.5 if i % 2 else 0)) / n, p)
        out.append(Q(s * w * k, y, (t + b) / 2 + c * (t - b) / 2 * k))
    return out


# ================================================================ torso
EMPTIES.append(('Anim_Corpo', Q(0, 10, 62), ROOT))
HP = Part('Hips', 'Body', Q(0, 28, 66), 'Anim_Corpo')
tri(HP, [ring(y, i, k=q) for i, (y, q) in enumerate(((18, .90), (23, .99), (30, 1), (38, 1), (46, 1), (52, 1)))], FUR)
SP = Part('Spine', 'Body', Q(0, 8, 66), 'Hips')
tri(SP, [ring(y, i, k=q) for i, (y, q) in enumerate(((-4, .88), (2, .985), (9, 1), (16, 1), (23, .985), (28, .9)))], FUR)
CH = Part('Chest', 'Body', Q(0, -6, 66), 'Spine')
tri(CH, [ring(y, i, k=q) for i, (y, q) in enumerate(((-34, 1), (-29, 1), (-19, 1), (-8, 1), (2, 1), (8, .94)))], FUR)
hull(CH, [Q(*p) for p in ((-15, -26, 70), (15, -26, 70), (0, -38, 62), (-9, -36, 66), (9, -36, 66), (0, -33, 46), (-10, -30, 52), (10, -30, 52), (0, -30, 78))], FUR, 3)
NK = Part('Neck', 'Body', Q(0, -20, 76), 'Chest')
c = Curve([Q(0, -12, 70), Q(0, -22, 80), Q(0, -34, 91)], (0, 0, 1), 5)
rr = []
for i, (x, h, w) in enumerate(((0, 17, 19), (.3, 18, 19.5), (.62, 16.5, 17.5), (1, 14, 15))):
    p, t, u, s = c.at(x)
    rr.append([p + u * sq(2 * pi * (j + .5 * (i % 2)) / 11, .92)[0] * h * K + s * sq(2 * pi * (j + .5 * (i % 2)) / 11, .92)[1] * w * K for j in range(11)])
tri(NK, rr, FUR)

# ================================================================ legs
JF = dict(sh=(17, -12, 66), el=(18.5, -5, 42), wr=(18.5, -11, 13))
JB = dict(hip=(13, 34, 66), kn=(17, 22, 40), hk=(17.5, 46, 23), an=(17.5, 43, 9))
for s, side in SIDES:
    m = lambda p: Q(s * p[0], p[1], p[2])
    J = {k: m(p) for k, p in JF.items()}
    q = Part('Shoulder_F' + side, 'Front_Legs', m((16, -12, 72)), 'Chest')
    hull(q, [m(p) for p in ((20, -24, 72), (24, -14, 78), (22, -2, 76), (27, -17, 62), (27.5, -6, 60), (24, 2, 58), (25, -22, 56), (17, -29, 62), (26, -14, 48), (24, -3, 46), (20, -22, 46), (12, -12, 80), (10, -10, 50))], FUR, 2)
    q = Part('UpperLeg_F' + side, 'Front_Legs', J['sh'], 'Shoulder_F' + side)
    seg(q, m((17.5, -13, 62)), m((18.5, -5, 40)), [(0, 9 * K, 7 * K), (.3, 11 * K, 9 * K), (.65, 10 * K, 8.8 * K), (1, 7 * K, 7 * K)], FUR, n=8, p=.95)
    hull(q, [m(p) for p in ((23, -2, 46), (24, 3, 41), (20, 5.5, 41), (14, 3, 42), (18, -2, 50), (18, -2, 35), (24, -4, 38))], FUR, 2)       # elbow
    q = Part('LowerLeg_F' + side, 'Front_Legs', J['el'], 'UpperLeg_F' + side)
    seg(q, m((18.5, -5.5, 44)), m((18.5, -11, 10)), [(0, 6.6 * K, 6.6 * K), (.16, 8.9 * K, 8.4 * K), (.45, 8.3 * K, 8 * K), (.78, 7 * K, 7.2 * K), (1, 6.6 * K, 7 * K)], FUR, n=8, p=.95)
    q = Part('Paw_F' + side, 'Paws', J['wr'], 'LowerLeg_F' + side)
    paw(q, m((18.5, -11, 14)), m((19, -27, 0)), 9.2 * K, 10.5 * K, 4, FUR, CLAW, 3.2 * K, 1.02, .5, 7 * K)
    J = {k: m(p) for k, p in JB.items()}
    q = Part('UpperLeg_B' + side, 'Back_Legs', J['hip'], 'Hips')
    hull(q, [m(p) for p in ((13, 46, 76), (19, 34, 78), (17, 22, 70), (22.5, 30, 62), (21.5, 44, 62), (13, 51, 62), (22, 20, 52), (23, 32, 48), (20, 42, 46), (22, 17, 40), (22, 27, 36), (12, 18, 42), (11, 30, 38), (10, 44, 52), (14, 13.5, 44), (17, 15, 37))], FUR, 2)
    q = Part('Knee_B' + side, 'Back_Legs', J['kn'], 'UpperLeg_B' + side)
    seg(q, m((17, 20.5, 43)), m((17.5, 47, 21.5)), [(0, 6.5 * K, 6 * K), (.2, 9.2 * K, 8 * K), (.55, 7.6 * K, 7 * K), (.85, 5.6 * K, 5.8 * K), (1, 4.5 * K, 5 * K)], FUR, (0, 0, -.02), n=8, p=.95)
    q = Part('LowerLeg_B' + side, 'Back_Legs', J['hk'], 'Knee_B' + side)
    seg(q, m((17.5, 48, 26)), m((17.5, 42.5, 6)), [(0, 3.8 * K, 4.4 * K), (.2, 6 * K, 6 * K), (.55, 5.6 * K, 5.8 * K), (1, 5.8 * K, 6.4 * K)], FUR, n=8, p=.95)
    q = Part('Paw_B' + side, 'Paws', J['an'], 'LowerLeg_B' + side)
    paw(q, m((17.5, 43, 11)), m((18, 27, 0)), 8.6 * K, 9.5 * K, 4, FUR, CLAW, 3 * K, 1.02, .5, 6 * K)

# ================================================================ tail
TC = Curve([Q(*p) for p in ((0, 48, 73), (0, 58, 66), (0, 64, 50), (0, 67, 33), (0, 75, 21), (0, 87, 21), (0, 95, 33), (0, 95, 42))], (0, 0, 1), 7)
TAIL = ('Tail_Base', 'Tail_01', 'Tail_02', 'Tail_03', 'Tail_Tip')
TW = [(0, 5.6), (.2, 4.7), (.5, 4.1), (.8, 4.1), (.93, 4.6), (1, 1.6)]


def tailcol(j):
    def f(i, c, n):
        r = i // 8
        dark = r % 2 == 1 if j < 4 else r >= 1
        if dark:
            return 'silver', max(0, min(3, int(round((1.2 if j < 4 else .8) + n.z + R.uniform(-.3, .3)))))
        return FUR(i, c, n)
    return f


par, cuts = 'Hips', (0, .22, .42, .62, .82, 1)
for j, nm in enumerate(TAIL):
    a, b = cuts[j], cuts[j + 1]
    q = Part(nm, 'Tail', TC.at(a)[0], par)
    par = nm
    xs = [a - (.02 if j else 0)] + [a + (b - a) * k / 4 for k in range(1, 5)]
    w = [float(np.interp(x, [t[0] for t in TW], [t[1] for t in TW])) * K * (.94 if j and k == 0 else 1) for k, x in enumerate(xs)]
    tube(q, TC, [(max(0, x), h, h) for x, h in zip(xs, w)], tailcol(j), 8)
TIP = TC.at(1)[0]

# ================================================================ head
HO = Q(0, -32, 90)
HD = Part('Head_Main', 'Head', HO, 'Neck')
HR = [(80, ((0, -60), (6, -59), (9.5, -55), (13, -46), (16, -36), (12, -26), (0, -24))), (84, ((0, -63), (7, -62), (11, -56), (15.5, -46), (18.5, -36), (14, -24), (0, -21))), (89, ((0, -63), (5.6, -61.5), (9.5, -55), (16, -46), (19.5, -35), (15, -22), (0, -19))),
      (94.5, ((0, -58.5), (4.6, -57), (8, -51), (16, -46), (19.5, -34), (15, -21), (0, -18))), (100, ((0, -54.5), (4.6, -53.5), (10, -49.5), (16.5, -43), (18.5, -32), (14, -20), (0, -17))), (105, ((0, -49), (6, -48.5), (11.5, -45), (15, -38), (15.5, -30), (12, -20), (0, -17))),
      (109, ((0, -41), (5, -40.5), (8.5, -38), (11, -33), (11, -28), (8, -22), (0, -20))), (110.4, ((0, -35), (2.6, -34.6), (4, -33), (4.6, -31), (4.4, -29), (3, -26.4), (0, -26)))]
rows = [[Q(x, y, z) for x, y in h] + [Q(-x, y, z) for x, y in h[-2:0:-1]] for z, h in HR]
nq = (len(rows) - 1) * len(rows[0])
loft(HD, rows, lambda i, c, n: ('mouth', 2) if i == nq else FUR(i, c, n))
for s in (-1, 1):
    hull(HD, [Q(s * x, y, z) for x, y, z in ((3.5, -56.5, 99), (4.5, -54.5, 104), (15.5, -46.5, 106), (18.5, -39, 104.5), (17, -44, 100.8), (9, -52.5, 100.5), (8, -48, 106))], FUR, 2)      # heavy brow
    hull(HD, [Q(s * x, y, z) for x, y, z in ((6, -56, 91.5), (13, -52, 93), (18.5, -43, 95), (19.5, -40, 88), (13, -52, 85), (8, -57, 88))], FUR, 2)      # cheek bone
MZ = Part('Muzzle', 'Face', HO, 'Head_Main')
for s in (-1, 1):
    hull(MZ, [Q(s * x, y, z) for x, y, z in ((0, -64, 86), (0, -65, 81), (3.5, -67, 86.5), (6, -66, 81.5), (4, -66, 79.6), (10.5, -60, 86), (12, -57, 82), (10, -58, 79.4), (4, -61, 89), (0, -56, 80))], FUR, 2)
NS = Part('Nose', 'Face', HO, 'Head_Main')
hull(NS, [Q(*p) for p in ((-4.6, -64.5, 90), (4.6, -64.5, 90), (0, -64, 91), (-3.6, -68, 88.6), (3.6, -68, 88.6), (0, -68.6, 85), (-1.2, -67.6, 84.4), (1.2, -67.6, 84.4), (0, -62, 86), (-4, -65.5, 87.4), (4, -65.5, 87.4))], NOSE, 2)
panel(NS, [Q(-.45, -67.2, 85), Q(.45, -67.2, 85), Q(.45, -66.2, 80.5), Q(-.45, -66.2, 80.5)], .02, (0, -1, 0), ('nose', 0))
WH = Part('Whiskers', 'Face', HO, 'Head_Main')
for s in (-1, 1):
    for j, (z, dz, l) in enumerate(((86, 3, 15), (84.4, 0, 17), (82.8, -4, 14))):
        a = Q(s * 9.5, -61 + .5 * j, z)
        tube(WH, Curve([a, a + Q(s * l * .5, -1, dz * .7), a + Q(s * l, 3.5, dz * .4)], (0, 0, 1), 4), [(0, .010, .010), (.5, .008, .008), (1, .002, .002)], ('fur', 3), 4)
LD = Part('Eyelids', 'Eyes', HO, 'Head_Main')
EYE = ((-3.9, -1.7), (-2.4, .7), (0, 1.9), (2.4, 2.5), (4.3, 2.6), (3.4, .2), (1.6, -1.6), (-.9, -2.2), (-2.8, -2.2))
for s, side in SIDES:
    d = V((s * .42, -.90, .06)).normalized()
    c = Q(s * 9.2, -52.6, 97.4)
    EY = Part('Eye_' + side, 'Eyes', c, 'Head_Main')
    out = lambda k, dx=0: [((x * k + dx) * K * s, y * k * K) for x, y in EYE][::s]
    flatdisc(EY, c, d, out(1.42), .035, .10, ('silver', 0))
    flatdisc(EY, c, d, out(1.05), .052, .06, ('eye', 1), dome=.01)
    flatdisc(EY, c, d, out(.68), .068, .04, ('eye', 2), dome=.008)
    flatdisc(EY, c, d, out(.34), .084, .03, ('eye', 3), dome=.006)
    flatdisc(LD, c, d, out(1.15), .102, .02, ('fur', 1), dome=.02)
    # energy that leaves the corner of the eye
    q = Part('Eye_Wisp_' + side, 'Cosmic_Energy', c + Q(s * 3, 1, 1), 'Head_Main')
    for tp, w in (((26, -38, 104), 1.0), ((21, -42, 108), .7)):
        a = Q(s * 12, -50, 99)
        lock(q, [a, Q(s * 17, -46.5, 100.5), Q(s * tp[0], tp[1], tp[2])], w * K, w * K * .6, 'cblue', 0, .6)
    q = Part('Ear_' + side, 'Head', Q(s * 14, -30, 104), 'Head_Main')
    m = lambda x, y, z: Q(s * x, y, z)
    hull(q, [m(9, -32, 106), m(10, -26, 107), m(18.5, -31, 99), m(18, -25, 99), m(21.5, -30, 113), m(20.5, -26, 113), m(16.5, -30, 118), m(16, -26.5, 117.5), m(12, -30.5, 115), m(20, -29, 117), m(15, -23.5, 108)], lambda i, c, n: ('silver', max(0, min(3, int(round(1.6 + n.z + R.uniform(-.3, .3)))))) if n.y > -.2 else ('fur', 2), 2)
    hull(q, [m(12, -33.6, 106), m(18, -32.6, 101.5), m(20, -31.8, 111.5), m(17, -31.6, 115), m(14, -32.2, 113), m(16, -30, 108)], tone('ear', 0, 3, 1.4, 1.2, .4), 2)
    hull(q, [m(9.5, -34, 105), m(12, -34.5, 111), m(13.5, -34, 106), m(17, -34.5, 104), m(18, -32, 100), m(12, -32, 103)], FUR, 2)
    # cheek fur: pointed blades that open outwards
    q = Part('Cheek_Fur_' + side, 'Head', Q(s * 18, -36, 92), 'Head_Main')
    for (x0, y0, z0), (x1, y1, z1), w in (((17, -34, 101), (27, -25, 97), 4.6), ((18, -36, 95), (28.5, -26, 88), 5.4), ((17.5, -37, 89), (26.5, -29, 79.5), 5.4), ((14.5, -38, 85), (20, -33, 74), 5.0), ((15, -28, 92), (24, -17, 84), 6), ((13, -28, 86), (18, -20, 74), 6)):
        a, b = m(x0, y0, z0), m(x1, y1, z1)
        t = (b - a).normalized()
        n = V((s * .55, -.75, .35))
        n = (n - t * n.dot(t)).normalized()
        u = t.cross(n)
        k = a.lerp(b, .38)
        hull(q, [a - t * 3 * K + n * 1.5 * K, a - u * w * K * .8, a + u * w * K * .8, k + u * w * K, k - u * w * K, k + n * 2.6 * K, k - n * 1.6 * K, b, a - n * 2 * K], FUR, 2)

# ---------------------------------------------------------------- jaw, teeth and the blue mouth
JO = Q(0, -39, 83)
JW = Part('Jaw_Lower', 'Jaw', JO, 'Head_Main')
top = [(-8.6, -44, 80.4), (8.6, -44, 80.4), (-7.6, -56, 80), (7.6, -56, 80), (-4, -62, 79.6), (4, -62, 79.6), (-9, -38, 81.5), (9, -38, 81.5)]
low = [(-6.5, -42, 75), (6.5, -42, 75), (-6, -54, 73.6), (6, -54, 73.6), (-4, -61, 73.8), (4, -61, 73.8), (0, -63.4, 76.6), (-7.4, -57.5, 76.4), (7.4, -57.5, 76.4), (-11.5, -44, 77.5), (11.5, -44, 77.5), (-12, -36, 80), (12, -36, 80), (-8, -35, 75.5), (8, -35, 75.5)]
hull(JW, [Q(*p) for p in top + low], lambda i, c, n: ('mouth', 1) if n.z > .8 else FUR(i, c, n), 3)
for j, dx in enumerate((-1, 0, 1)):
    hull(JW, [Q(dx * 3.4 + a, b, z) for a, b, z in ((-1.8, -61.6, 75.5), (1.8, -61.6, 75.5), (0, -62, 71.6 + abs(dx) * .8), (0, -58, 74.5), (0, -63.4, 74.6))], FUR, 2)       # chin tuft
TG = Part('Tongue', 'Jaw', Q(0, -44, 81), 'Jaw_Lower')
hull(TG, [Q(*p) for p in ((-4, -44, 80), (4, -44, 80), (-4.4, -52, 80.6), (4.4, -52, 80.6), (0, -58, 80.8), (-2.4, -57, 80.6), (2.4, -57, 80.6), (0, -50, 82.4), (0, -44, 82), (0, -50, 79))], ('mouth', 3), 2)
MI = Part('Mouth_Interior', 'Jaw', Q(0, -42, 82), 'Head_Main')
hull(MI, [Q(x, y, z) for x in (-8, 8) for y, z in ((-45, 82), (-44, 77.6), (-37, 76.6), (-34, 84))], ('mouth', 0), 2)
flatdisc(MI, Q(0, -45, 79.6), (0, -1, -.15), [(x * K, y * K) for x, y in poly(8, 5.6, 1.7)], .02, .03, ('core', Same(.12)), dome=.04)
TU, TL = Part('Teeth_Upper', 'Teeth', HO, 'Head_Main'), Part('Teeth_Lower', 'Teeth', JO, 'Jaw_Lower')
for s, side in SIDES:
    q = Part('Fang_' + side, 'Teeth', Q(s * 5.6, -61.5, 81), 'Head_Main')
    horn(q, Q(s * 5.6, -61.5, 81.5), Q(s * 5.3, -60.6, 73.8), 1.35 * K, TOOTH)
    horn(TL, Q(s * 4.3, -59.6, 79.6), Q(s * 4.4, -59.8, 85), 1.05 * K, TOOTH)
    for i in range(3):
        horn(TU, Q(s * (.8 + 1.5 * i), -62.8 + .3 * i, 80.4), Q(s * (.8 + 1.5 * i), -62.6 + .3 * i, 78.6), .7 * K, TOOTH)
        horn(TL, Q(s * (.7 + 1.1 * i), -60.6, 79.4), Q(s * (.7 + 1.1 * i), -60.6, 81.4), .55 * K, TOOTH)
        horn(TU, Q(s * (8.3 + .5 * i), -56 + 3.6 * i, 80.6), Q(s * (8 + .5 * i), -56 + 3.6 * i, 78), 1.0 * K, TOOTH)
        horn(TL, Q(s * (6.6 + .3 * i), -55 + 3.6 * i, 80), Q(s * (6.4 + .3 * i), -55 + 3.6 * i, 82.4), .9 * K, TOOTH)

# ================================================================ stripes, laid on the faces of the fur
TREE = {}


def hit(names, p, d):
    """outermost point of some parts along a line"""
    best = None
    for n in names:
        if n not in TREE:
            TREE[n] = BVHTree.FromPolygons([tuple(v) for v in PARTS[n].v], PARTS[n].f)
        h = TREE[n].ray_cast(p, d)
        if h[0] and (best is None or h[3] < best[2]):
            best = (h[0], h[1] if h[1].dot(d) < 0 else -h[1], h[3])
    return best


def mark(part, names, pts, w, proj, col='silver', lift=.010, k0=.02, peak=.45, n=9):
    """pointed stripe through pts (u, v) in units. proj(u, v) -> the line that goes into the skin"""
    P = [V((a, b)) for a, b in pts]
    L = [0]
    for a, b in zip(P, P[1:]):
        L.append(L[-1] + (b - a).length)
    row = []
    for i in range(n + 1):
        x = i / n
        g = x * L[-1]
        j = max(0, min(len(P) - 2, next((q for q in range(len(L) - 1) if g <= L[q + 1] + 1e-9), 0)))
        f = (g - L[j]) / max(1e-6, L[j + 1] - L[j])
        c = P[j].lerp(P[j + 1], f)
        d0 = (P[j + 1] - P[j]).normalized()
        o = V((-d0.y, d0.x))
        e = w * max(k0, (x / peak) ** .8 if x < peak else ((1 - x) / (1 - peak)) ** .8)
        q = [hit(names, *proj(*(c + o * e * t))) for t in (-1, 0, 1)]
        if None in q:
            continue
        row.append((q, x))
    if len(row) < 3:
        return
    v, f, val = [], [], {}
    for q, x in row:
        for j, h in enumerate(q):
            val[len(v)] = 1 - abs(2 * x - 1) * .9 - (.25 if j != 1 else 0)
            v.append(h[0] + h[1] * lift * (1.6 if j == 1 else 1))
        for h in q:
            val[len(v)] = 0
            v.append(h[0] - h[1] * .02)
    m = len(row)
    for i in range(m - 1):
        a, b = i * 6, i * 6 + 6
        f += [[a, a + 1, b + 1, b], [a + 1, a + 2, b + 2, b + 1], [a + 3, a + 4, b + 4, b + 3], [a + 4, a + 5, b + 5, b + 4], [a, b, b + 3, a + 3], [a + 2, b + 2, b + 5, a + 5]]
    f += [[0, 1, 4, 3], [1, 2, 5, 4], [6 * m - 6, 6 * m - 5, 6 * m - 2, 6 * m - 3], [6 * m - 5, 6 * m - 4, 6 * m - 1, 6 * m - 2]]
    val = {i: max(0., min(1., q)) for i, q in val.items()}
    part.solid(v, f, tone('silver', 0, 2, 1.0, .9, .25) if col == 'silver' else ('blue', val))


def both(sil, blu, names, pts, w, proj, blue=False, **k):
    mark(sil, names, pts, w, proj, **k)
    if blue:
        a, b = V(pts[0]), V(pts[-1])
        P = [V(p) for p in pts]
        q = [tuple(P[0].lerp(P[1], .18))] + pts[1:-1] + [tuple(P[-2].lerp(P[-1], .80))] if len(P) > 2 else [tuple(a.lerp(b, .12)), tuple(a.lerp(b, .85))]
        mark(blu, names, q, w * .66, proj, 'blue', .024, **k)


def stripes(name, parent):
    o = PARTS[parent].origin
    return Part('Silver_Stripes_' + name, 'Silver_Stripes', o, parent), Part('Blue_Stripes_' + name, 'Blue_Stripes', o, parent)


R0 = 24.
for name, names, sets in (
        ('Chest', ['Chest'], ((-27, .3, 0, 26, 2.4, 0), (-20, 0, 1, 22, 2.6, 1), (-12, 0, 0, 24, 2.3, 0), (-4, 0, -1, 28, 2.5, 1), (3.5, 0, 0, 22, 2.1, 0))),
        ('Spine', ['Spine'], ((6.5, 0, 1, 27, 2.3, 1), (12, 0, 0, 22, 2.0, 0), (17.5, 0, 1, 26, 2.3, 1))),
        ('Hips', ['Hips'], ((22.5, 0, 0, 24, 2.0, 0), (28, 0, 1, 27, 2.3, 1), (34, 0, 0, 20, 2.0, 0), (40, 0, -1, 22, 2.2, 1), (45.5, 0, 0, 16, 1.9, 0)))):
    S, B = stripes(name, name)

    def proj(u, v, names=names):
        t, b, w = prof(u)
        a = v / R0
        d = V((sin(a), 0, cos(a)))
        c = Q(0, u, (t + b) / 2)
        return c + d * 3, -d
    for s in (-1, 1):
        for y, a0, bow, l, w, bl in sets:
            both(S, B, names, [(y, s * (1.2 + a0)), (y - 1.6 + bow, s * (8 + l * .22)), (y + 1.4 + bow, s * l * .72), (y - 1.2 + bow, s * (l + 5))], w, proj, bool(bl), peak=.4, n=10)
        # stripes that rise from the belly, between the ones of the back
        for y, l0, l1, w, bl in {'Chest': (), 'Spine': ((4, 40, 58, 2.2, 1), (12.5, 42, 58, 2.2, 1)), 'Hips': ((21.5, 41, 56, 2.0, 0),)}[name]:
            both(S, B, names, [(y + 3, s * l0), (y + 1.5, s * (l0 * .5 + l1 * .5)), (y - 1, s * l1)], w, proj, bool(bl), n=8)
S, B = stripes('Front', 'Neck')
PN = lambda u, v: (Q(u, -90, v), V((0, 1, 0)))
SC, BC = PARTS['Silver_Stripes_Chest'], PARTS['Blue_Stripes_Chest']
for s in (-1, 1):
    both(SC, BC, ['Chest', 'Neck'], [(s * 14.5, 76), (s * 12, 68), (s * 6.5, 62), (s * 4, 57)], 1.8, PN, False)
    side = 'L' if s > 0 else 'R'

    def pn(u, v, s=s):
        d = V((s * .92, -.10, .36)).normalized()
        return Q(0, u, 84) + V((0, d.y * 0, 0)) + V((s * 3, 0, 0)) + V((0, 0, (v - 84) * K)), V((-s, 0, 0))
    for y, z0, z1, w, bl in ((-15.5, 97, 79, 1.7, 0), (-23, 98, 78, 1.9, 1)):
        both(S, B, ['Neck'], [(y, z0), (y - 2, z0 * .5 + z1 * .5 + 2), (y + 1, z1)], w, pn, bool(bl))
    # shoulders and front legs: from the side
    ps = lambda u, v, s=s: (Q(s * 60, u, v), V((-s, 0, 0)))
    pf = lambda u, v: (Q(u, -90, v), V((0, 1, 0)))
    a, b = stripes('Shoulder_F' + side, 'Shoulder_F' + side)
    nm = ['Shoulder_F' + side]
    both(a, b, nm, [(-12, 78), (-15, 70), (-21, 64)], 2.2, ps, True)
    both(a, b, nm, [(-3, 72), (-7, 64), (-14, 58.5)], 2.3, ps, True)
    both(a, b, nm, [(0, 62), (-4, 55), (-11, 50.5)], 1.9, ps, False)
    a, b = stripes('LowerLeg_F' + side, 'LowerLeg_F' + side)
    nm = ['LowerLeg_F' + side]
    both(a, b, nm, [(2, 37), (-4, 33.5), (-11, 29)], 1.8, ps, True)
    both(a, b, nm, [(1, 28), (-6, 25), (-13, 20.5)], 1.7, ps, True)
    both(a, b, nm, [(s * 25.5, 36), (s * 21, 31.5), (s * 18.5, 27)], 1.5, pf, False)
    both(a, b, nm, [(s * 25, 26), (s * 21, 22), (s * 18.5, 18.5)], 1.4, pf, False)
    both(a, b, nm, [(s * 11.2, 31), (s * 14.5, 28.4), (s * 17, 29)], 1.3, pf, False)
    # haunches and back legs
    a, b = stripes('UpperLeg_B' + side, 'UpperLeg_B' + side)
    nm = ['UpperLeg_B' + side]
    both(a, b, nm, [(27, 73), (25, 62), (28, 53)], 2.0, ps, True)
    both(a, b, nm, [(36, 74), (33, 62), (36.5, 50), (31, 42)], 2.0, ps, False)
    both(a, b, nm, [(43.5, 70), (41, 60), (42.5, 51)], 1.8, ps, True)
    a, b = stripes('Knee_B' + side, 'Knee_B' + side)
    nm = ['Knee_B' + side]
    both(a, b, nm, [(40, 38), (31, 32), (24, 34)], 1.7, ps, True)
    both(a, b, nm, [(45, 31), (39, 25.5), (32, 27)], 1.5, ps, False)
S, B = stripes('Head', 'Head_Main')
PT = lambda u, v: (Q(u, v, 160), V((0, 0, -1)))
H = ['Head_Main']
for s in (-1, 1):
    ps = lambda u, v, s=s: (Q(s * 60, u, v), V((-s, 0, 0)))
    for y, l, w in ((-44, 8, 1.0), (-38.5, 10.5, 1.2), (-32.5, 9.5, 1.2), (-26.5, 9, 1.2)):                 # arcs over the head
        both(S, B, H, [(0, y - 1.5), (s * l * .5, y - .2), (s * l, y + 3.4)], w, PT, False, k0=.45, peak=.3)
    both(S, B, H, [(s * .9, 109), (s * 2.2, 105), (s * 1.2, 102.4)], .9, PN, False)
    both(S, B, H, [(s * 4.2, 107.4), (s * 6.4, 105.6), (s * 8, 106.4), (s * 12, 104.5)], .9, PN, False)
    both(S, B, H, [(s * 12.5, 92.6), (s * 14, 90), (s * 9.5, 88.6)], .8, PN, False)
    both(S, B, H, [(-43, 104), (-39.5, 101), (-38.5, 95.5), (-40, 89.5)], 1.3, ps, True)
    both(S, B, H, [(-36.5, 101.5), (-34.5, 96), (-36, 89), (-41, 85)], 1.3, ps, True)
    side = 'L' if s > 0 else 'R'
    a, b = stripes('Cheek_' + side, 'Cheek_Fur_' + side)
    both(a, b, ['Cheek_Fur_' + side], [(s * 18.6, 100), (s * 21.2, 94), (s * 20, 86)], 1.2, PN, True)
    both(a, b, ['Cheek_Fur_' + side], [(s * 22.5, 91), (s * 22.4, 86), (s * 19.5, 81.5)], 1.0, PN, False)
for j, nm in enumerate(TAIL[:4]):                       # blue light on the dark rings of the tail
    a = Part('Blue_Stripes_' + nm, 'Blue_Stripes', PARTS[nm].origin, nm)
    for k in (1.5, 3.5):
        x = cuts[j] + (cuts[j + 1] - cuts[j]) * (k - .5 + .5) / 4 - .006
        c, t, u, sd = TC.at(x)
        for g in (-90, 90):
            d = u * cos(rad(g)) + sd * sin(rad(g))
            h = hit([nm], c + d * .6, -d)
            if h:
                flatdisc(a, h[0], h[1], [(p * K, q * K) for p, q in poly(4, 1.1, 2.6)], .02, .02, ('blue', Same(.75)), up=u if abs(u.dot(h[1])) < .9 else t)

# ================================================================ the universe around the tiger
CORE = 'Anim_Corpo'


def wisp(part, pts, w, col='neb', v0=0., v1=1., th=.34):
    """ribbon of smoke: flat, wide in the middle, curling to a point at both ends"""
    c0 = Curve([Q(*p) for p in pts], (0, 0, 1), 6)
    L = sum((V(a) - V(b)).length for a, b in zip(pts, pts[1:])) * K
    P, ph = [], R.uniform(0, 6)
    for i in range(12):                                     # ripples along the ribbon and a curl at its end
        x = i / 11
        p, t, u, s = c0.at(x)
        e = max(0, x - .72) / .28
        P.append(p + u * L * (.045 * sin(7.5 * x + ph) + .10 * e * e) + s * L * (.035 * sin(6 * x + ph + 1.5)) - t * L * .13 * e * e * e)
    c = Curve(P, (0, 0, 1), 3)
    xs = (0, .06, .14, .24, .34, .44, .54, .64, .74, .83, .91, .97, 1)
    ks = (.02, .30, .62, .92, 1, .82, .90, .74, .52, .42, .28, .12, .02)
    tube(part, c, [(x, w * K * k, w * K * k * th) for x, k in zip(xs, ks)], rows_grad(col, [v0 + (v1 - v0) * x for x in xs], 6), 6)


SMOKE = {
    'Cosmic_Smoke_Head': ((0, -34, 112), [([(-24, -30, 98), (-31, -20, 108), (-22, -8, 118), (-6, -6, 124), (4, -14, 129)], 3.4, 'neb'), ([(22, -26, 104), (31, -16, 110), (27, -2, 119), (15, 2, 121)], 2.6, 'cblue')]),
    'Cosmic_Smoke_Chest': ((0, -34, 52), [([(-31, -26, 72), (-37, -38, 58), (-27, -49, 44), (-10, -51, 38), (4, -46, 41)], 3.4, 'neb'), ([(12, -46, 32), (26, -44, 34), (36, -32, 44), (37, -20, 56)], 2.7, 'cblue')]),
    'Cosmic_Smoke_Back': ((0, 14, 96), [([(-4, -6, 104), (6, 8, 112), (2, 24, 106), (-8, 38, 104), (-6, 54, 112), (6, 62, 120)], 4.2, 'neb'), ([(12, 0, 98), (17, 16, 105), (10, 32, 98), (14, 46, 94)], 3.0, 'cblue')]),
    'Cosmic_Smoke_Left': ((34, 14, 50), [([(30, -22, 60), (38, -6, 48), (36, 12, 38), (33, 30, 44), (38, 46, 58), (32, 58, 66)], 3.8, 'neb'), ([(34, 4, 62), (39, 18, 68), (35, 34, 74), (27, 46, 86)], 2.5, 'cblue')]),
    'Cosmic_Smoke_Right': ((-34, 14, 50), [([(-30, -18, 44), (-38, -2, 54), (-36, 16, 64), (-33, 34, 60), (-39, 50, 48), (-34, 62, 40)], 3.8, 'neb'), ([(-34, 8, 38), (-39, 22, 32), (-36, 38, 28), (-28, 52, 30)], 2.5, 'cblue')]),
    'Cosmic_Smoke_Tail': ((0, 74, 40), [([(-9, 60, 74), (-15, 74, 66), (-8, 88, 58), (5, 98, 62), (9, 108, 74)], 3.4, 'neb'), ([(8, 62, 24), (15, 78, 17), (8, 96, 17), (-4, 106, 26)], 2.7, 'cblue')]),
}
for n, (o, ls) in SMOKE.items():
    q = Part(n, 'Cosmic_Smoke', Q(*o), CORE)
    for pts, w, col in ls:
        wisp(q, pts, w, col, .05, .95)
FL = Part('Cosmic_Smoke_Floor', 'Cosmic_Smoke', Q(0, 6, 3), ROOT)
for a0, r, w, col in ((200, 46, 3.4, 'neb'), (330, 50, 3.0, 'cblue'), (80, 48, 3.2, 'neb')):
    wisp(FL, [(sin(rad(a0 + 22 * k)) * (r + 2.5 * k) * .92, 8 - cos(rad(a0 + 22 * k)) * (r + 2.5 * k) * 1.15, 6 + 1.1 * k) for k in range(5)], w, col, .1, .95, .5)


def galaxy(part, c, r, axis, arms=3, col='neb'):
    """small spiral: a bright core and curved arms"""
    a, b, d = around(c, axis)
    ball(part, c, r * .24, ('cwhite', Same(.05)), 6, 4)
    for k in range(arms):
        g = 2 * pi * k / arms
        pt = [c + (a * cos(g + t * 2.7) + b * sin(g + t * 2.7)) * r * (.12 + .88 * t) for t in (0, .25, .5, .75, 1)]
        lock(part, pt, r * .17, r * .07, col, .1, .95, up=d)


GAL = (((-34, 2, 84), 6.5, (-.8, -.5, .5)), ((33, 34, 92), 7.5, (.7, -.5, .6)), ((-36, 44, 74), 6, (-.9, .2, .4)), ((36, -18, 28), 5.5, (.7, -.6, .4)))
for i, (p, r, ax) in enumerate(GAL):
    galaxy(Part('Nebula_%02d' % (i + 1), 'Nebula_Effects', Q(*p), CORE), Q(*p), r * K, ax)
for i, (p, r) in enumerate((((26, -36, 72), 3.2), ((-29, 26, 100), 3.6), ((12, 70, 92), 3.4), ((-28, -34, 30), 3.0))):
    galaxy(Part('Galaxy_Fragment_%02d' % (i + 1), 'Star_Particles', Q(*p), CORE), Q(*p), r * K, (.2 * (-1) ** i, -.9, .4), 2, 'cblue')
STAR = ((-32, -24, 88), (30, -28, 58), (-26, 10, 108), (22, 26, 112), (38, 14, 76), (-40, 28, 56), (36, 50, 42), (-20, 62, 94), (16, 84, 78), (-30, -40, 60), (4, 40, 122), (-34, 52, 26), (42, 0, 40), (0, -20, 130))
for i, p in enumerate(STAR):
    star4(Part('Cosmic_Star_%02d' % (i + 1), 'Star_Particles', Q(*p), CORE), (3.6, 2.4, 3.0)[i % 3] * K, ('cwhite', Same(.15 + .3 * (i % 3))), .3)
for i in range(12):
    a = i * 2.4
    q = Part('Cosmic_Dust_%02d' % (i + 1), 'Star_Particles', Q(sin(a) * 34, 12 - cos(a) * 50, 26 + (i * 37) % 78), CORE)
    drop(q, (1.0 + .3 * (i % 3)) * K, ('cblue', Same(.2 + .2 * (i % 3))), tail=1.2)
for (n, s) in (('FL', 1), ('FR', -1), ('BL', 1), ('BR', -1)):
    p = Q(s * 18.5, -19 if n[0] == 'F' else 35, 1)
    q = Part('Ripple_' + n, 'Cosmic_Energy', p, CORE)            # rings under a paw that touches the air
    torus(q, p, (0, 0, 1), 11 * K, .9 * K, 'cblue' if False else ('cblue', Same(.25)), 16, 4)
    torus(q, p - V((0, 0, .02)), (0, 0, 1), 6.5 * K, .7 * K, ('cwhite', Same(.3)), 14, 4)
MO = Q(0, -56, 80)
q = Part('Mouth_Glow', 'Cosmic_Energy', MO, CORE)
rock(q, MO, (4.5 * K, 4 * K, 3.6 * K), ('core', Same(.95)), 12, 2)
for k in range(8):
    a = 2 * pi * k / 8
    e = V((cos(a) * .7, -.9, sin(a) * .3)).normalized()
    spike(q, MO + e * 2.5 * K, MO + e * (11 if k % 2 else 7) * K, 1.3 * K, 1.3 * K, (0, 1, 0), ('core', Same(.75)))
for i in range(5):
    q = Part('Roar_Ring_%02d' % (i + 1), 'Cosmic_Energy', MO, CORE)
    torus(q, MO, (0, 1, 0), 9 * K, 1.1 * K, ('cblue', Same((.15, .4, .65)[i % 3])), 18, 4)
    for k in range(6):
        a = 2 * pi * (k + .5 * (i % 2)) / 6
        e = V((cos(a), 0, sin(a)))
        spike(q, MO + e * 8.6 * K, MO + e * 12.5 * K, .9 * K, .9 * K, (0, 1, 0), ('cwhite', Same(.4)))
for i in range(26):
    star4(Part('Burst_Star_%02d' % (i + 1), 'Star_Particles', MO, CORE), (4.2, 3.0, 2.2)[i % 3] * K, ('cwhite', Same((.05, .4, .8)[i % 3])), .35)
for i in range(16):
    q = Part('Burst_Dust_%02d' % (i + 1), 'Star_Particles', MO, CORE)
    drop(q, (2.0, 1.5, 1.2)[i % 3] * K, ('cblue', Same((.35, .6, .85)[i % 3])), tail=2.2)
for i in range(12):
    q = Part('Burst_Streak_%02d' % (i + 1), 'Cosmic_Energy', MO, CORE)
    spike(q, MO - V((0, 0, 2 * K)), MO + V((0, 0, 21 * K)), 1.3 * K, 1.3 * K, (0, 1, 0), 'core' if False else 'cblue')
for i in range(5):
    q = Part('Burst_Nebula_%02d' % (i + 1), 'Nebula_Effects', MO, CORE)
    galaxy(q, MO, 6.5 * K, (0, -1, .2), 3, ('neb', 'cblue')[i % 2])
for i in range(8):                                              # curls of smoke that flow along the body or stay behind in the leap
    q = Part('Puff_%02d' % (i + 1), 'Cosmic_Smoke', Q(0, 60, 70), CORE)
    o = (0, 60, 70)
    wisp(q, [(0, 50, 69), (2, 56, 73), (0, 63, 71), (-2, 70, 67), (0, 76, 70)], 3.4, ('neb', 'cblue')[i % 2], .05, .95, .6)
HIDE = ['Eyelids', 'Mouth_Glow'] + [n for n in PARTS if n.startswith(('Roar_', 'Ripple_', 'Burst_', 'Puff_'))]
result = build(HIDE)


def attach(name, place, parent):
    c = bpy.data.collections.get('Effect_Attachments') or bpy.data.collections.new('Effect_Attachments')
    if not c.users:
        bpy.data.collections[NAME + '_Model'].children.link(c)
    e = bpy.data.objects.new(name, None)
    e.empty_display_size, e.parent = .12, bpy.data.objects[parent]
    e.location = V(place) - PARTS[parent].origin
    c.objects.link(e)


for s, side in SIDES:
    attach('Cosmic_Paw_F' + side, Q(s * 18.5, -19, 0), 'Paw_F' + side)
    attach('Cosmic_Paw_B' + side, Q(s * 18, 35, 0), 'Paw_B' + side)
attach('Cosmic_Mouth_Attachment', MO, 'Head_Main')
attach('Cosmic_Tail_Attachment', TIP, 'Tail_Tip')
attach('Cosmic_Back_Attachment', Q(0, 10, 88), 'Spine')
