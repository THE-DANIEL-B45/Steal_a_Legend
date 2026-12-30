"""Builds the Thunderbird: crimson head and chest, pale belly, dark talons and enormous wings, blue outside and white inside.
1 unit = 1 stud, faces -Y. The wings rest open and flat (span along X, feathers towards +Y, blue on top); the animations fold them.
Each wing: Root, 01 (arm), 02 (forearm), 03 (hand), Tip, three groups of coverts and 16 flight feathers, each one with its own pivot.
Hidden until an animation shows them: Eyelids and all the lightning (Arc_*, Discharge_*, Shock_*, Trail_Bolt_*, Talon_Bolt_*, Spark_*)."""
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = globals().get('OUT_DIR', BL + r"\_Exclusives\ThunderBird"), 'Thunderbird', 'TB_', 'Thunderbird_Root'
PAL = {
    'red':   ('741a30', '9c2840', 'c33b4d', 'e05a66'),
    'dred':  ('4e1022', '6e182c', '8f2339', 'ae3046'),
    'gray':  ('7f9ab4', 'a3bdd2', 'c8d9e6', 'e6f0f6'),
    'white': ('a8c4d8', 'cfe1ee', 'e6f0f7', 'ffffff'),
    'blue':  ('174a83', '1f62a6', '267cc0', '469ada'),
    'navy':  ('0e2445', '132f55', '174a83', '2262a4'),
    'beak':  ('0d335e', '145b9a', '2a7abc', '58a2da'),
    'leg':   ('222b3c', '364257', '4d5b72', '6c7c94'),
    'claw':  ('0e131c', '1a2230', '2b3547', '4a5870'),
    'mouth': ('4c121c', '7c2030', 'b8404c', 'e07a80'),
    'eye':   ('12a0d8', '54dfff', 'aef4ff', 'ffffff'),
}
MATERIAL = {'red': 'Thunderbird_Red', 'dred': 'Thunderbird_DarkRed', 'gray': 'Thunderbird_Belly', 'white': 'Thunderbird_Inner_White', 'blue': 'Thunderbird_Outer_Blue', 'navy': 'Thunderbird_Dark_Blue', 'beak': 'Thunderbird_Beak',
            'leg': 'Thunderbird_Leg', 'claw': 'Thunderbird_Talon', 'mouth': 'Thunderbird_Mouth', 'eye': 'Thunderbird_Eye'}
GLOW = {'eye': 1.}
GRAD = {'quill': ('Thunderbird_Flight_Feathers', [(0, '2a82c6'), (.35, '2470b2'), (.62, '1b5592'), (.82, '153f70'), (1, '112c52')], (.9, 9)),
        'fan': ('Thunderbird_Tail_Feathers', [(0, '174a83'), (.45, '2470b2'), (.66, '3a90d2'), (.76, '9cc4e2'), (.80, 'e9f3f8'), (1, 'ffffff')], (.9, 9)),
        'bolt': ('Thunderbird_Lightning', [(0, '1f9cf0'), (.4, '54dfff'), (.75, 'baf6ff'), (1, 'ffffff')], (-2, 1))}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
exec(open(BL + r"\_Kit\shapes_kit.py", encoding="utf-8").read())
SIDES, UP, F = ((1, 'L'), (-1, 'R')), V((0, 0, 1)), V((0, -1, 0))
RED, DRED, GRAY = tone('red', 0, 3, 1.55, 1.2, .5), tone('dred', 0, 3, 1.7, 1.1, .4), tone('gray', 0, 3, 1.75, 1.3, .45)
WHITE, BLUE, NAVY = tone('white', 0, 3, 2.1, .7, .45), tone('blue', 0, 3, 1.6, 1.1, .5), tone('navy', 0, 3, 1.5, 1.1, .4)
UNDER = lambda i, c, n: ('white', (2, 3, 2, 1)[i % 4])           # the inside of the wing stays white even in shadow
BEAK, LEG, CLAW = tone('beak', 0, 3, 1.5, 1.2, .3), tone('leg', 0, 3, 1.5, 1.2, .3), tone('claw', 0, 3, 1.4, 1.2, .2)
LEAF = ((0, .60), (.25, 1), (.52, .95), (.78, .55))
PEN = ((0, .50), (.30, .95), (.55, 1), (.80, .48))              # chest feathers: broad, with a sharp end
BLADE = ((0, .42), (.20, .86), (.52, 1), (.80, .88), (.93, .50))
rn = lambda a: (a + 180) % 360 - 180
EMPTIES.append(('Anim_Corpo', V((0, 0, 2.3)), ROOT))

# ================================================================ body: belly and hips, chest, neck
TC = Curve([V((0, -.86, 3.50)), V((0, -.76, 2.92)), V((0, -.42, 2.38)), V((0, .10, 1.95)), V((0, .60, 1.66)), V((0, 1.02, 1.50))], F, 12)
SK = Skin(TC, [(0, .52, .58), (.18, .70, .80), (.38, .80, .88), (.60, .72, .80), (.80, .46, .54), (1, .22, .30)])


def bodycol(i, c, n):
    if n.y * .8 + n.z * .6 > .35:
        return BLUE(i, c, n)
    return GRAY(i, c, n)


def facets(part, xs, col, n=11, k=1.):
    rings = []
    for i, x in enumerate(xs):
        c, t, u, s = TC.at(x)
        h, w = SK.size(x)
        rings.append([c + u * cos(a) * h * k + s * sin(a) * w * k for a in [2 * pi * (j + .5 * (i % 2)) / n for j in range(n)]])
    m = [p for r in rings for p in r]
    f = []
    for i in range(len(rings) - 1):
        for j in range(n):
            a, b, c, d = i * n + j, i * n + (j + 1) % n, (i + 1) * n + j, (i + 1) * n + (j + 1) % n
            f += [[a, b, c], [b, d, c]] if i % 2 == 0 else [[a, b, d], [a, d, c]]
    part.solid(m, f + [list(range(n)), [(len(rings) - 1) * n + j for j in range(n)]], col)


BD = Part('Body', 'Body', V((0, .10, 1.95)), 'Anim_Corpo')
facets(BD, (.40, .50, .60, .70, .80, .90, 1), bodycol)
CH = Part('Chest', 'Body', V((0, -.42, 2.38)), 'Body')
facets(CH, (0, .10, .20, .30, .40, .48), lambda i, c, n: BLUE(i, c, n) if n.y > .3 else DRED(i, c, n) if c.z > 2.55 else GRAY(i, c, n), 11, .99)
CF, BF = Part('Chest_Feathers', 'Chest_Feathers', CH.origin, 'Chest'), Part('Back_Feathers', 'Back_Feathers', CH.origin, 'Chest')
for x, L, w, top in ((.335, .60, .25, 14), (.27, .66, .27, 45), (.19, .66, .27, 76), (.11, .62, .26, 104), (.03, .56, .24, 104)):
    for k in range(-4, 5):                                      # few and large; the red ends in a point over the belly
        a = 28 * (k + .5 * (int(x * 100) in (27, 11)))
        if abs(a) <= top:
            plates(CF, SK, [(x, a)], L, w, .10, RED if (k + int(x * 100)) % 3 else DRED, .30, .02, shape=PEN)
for x, L, w in ((.40, .60, .26), (.28, .56, .25), (.16, .50, .23), (.05, .44, .20)):
    for a in (180, 148, -148, 118, -118):
        plates(BF, SK, [(x, a)], L, w, .08, BLUE, .12, .04, shape=LEAF)
BL2 = Part('Back_Feathers_Low', 'Back_Feathers', BD.origin, 'Body')
for x, L, w in ((.84, .56, .20), (.70, .60, .24), (.56, .60, .26)):
    for a in (180, 146, -146):
        plates(BL2, SK, [(x, a)], L, w, .08, BLUE, .12, .04, shape=LEAF)
NC = Curve([V((0, -.70, 3.15)), V((0, -.82, 3.62)), V((0, -.88, 4.10))], F)
NR = [(0, .60, .66), (.5, .52, .56), (1, .44, .48)]
NK = Part('Neck', 'Head', V((0, -.76, 3.35)), 'Chest')
tube(NK, NC, NR, RED, 10)
NS = Skin(NC, NR)
for x, L, w in ((.18, .60, .25), (.48, .56, .23), (.80, .50, .20)):
    for a in range(0, 360, 40):
        plates(NK, NS, [(x, a + 20 * (x == .48))], L, w, .09, RED if a % 120 else DRED, .32, .02, -1, shape=PEN)

# ================================================================ head
HO = V((0, -.88, 4.02))
HD = Part('Head_Main', 'Head', HO, 'Neck')
HC = Curve([V((0, -.42, 4.20)), V((0, -.70, 4.32)), V((0, -1.02, 4.34)), V((0, -1.30, 4.26)), V((0, -1.50, 4.16))], UP, 9)
tube(HD, HC, [(0, .28, .32), (.25, .46, .50), (.52, .48, .53), (.8, .37, .42), (1, .24, .27)], lambda i, c, n: WHITE(i, c, n) if c.y < -1.12 and c.z < 4.42 else RED(i, c, n), 10)
for x, a, L, w in ((.10, 180, .50, .24), (.10, 130, .5, .22), (.10, -130, .5, .22), (.22, 90, .52, .22), (.22, -90, .52, .22), (.16, 45, .5, .20), (.16, -45, .5, .20)):
    plates(HD, Skin(HC, [(0, .28, .32), (.25, .46, .50), (.52, .48, .53), (.8, .37, .42), (1, .24, .27)]), [(x, a)], L, w, .08, RED, .20, .02, -1, shape=LEAF)
FC = Part('Face_Feathers', 'Head', HO, 'Head_Main')
for s in (-1, 1):                                               # white mask behind and under the eye
    for a, b, w in (((.26, -1.50, 4.02), (.56, -.92, 3.76), .15), ((.36, -1.38, 4.14), (.66, -.80, 3.98), .15), ((.42, -1.26, 4.28), (.68, -.74, 4.20), .13), ((.16, -1.50, 3.94), (.36, -1.08, 3.58), .14), ((.02, -1.46, 3.92), (.10, -1.18, 3.50), .13)):
        feather(FC, V((s * a[0], *a[1:])), V((s * b[0], *b[1:])), w, .10, V((s, -.45, .05)), WHITE, shape=LEAF)
BR = Part('Brow_Feathers', 'Head', HO, 'Head_Main')
for s in (-1, 1):
    hull(BR, [V((s * x, y, z)) for x, y, z in ((.13, -1.56, 4.30), (.17, -1.54, 4.40), (.40, -1.30, 4.44), (.62, -.92, 4.62), (.56, -.94, 4.50), (.44, -1.26, 4.36), (.30, -1.20, 4.56), (.12, -1.40, 4.50))], DRED, 2)
    feather(BR, V((s * .36, -1.24, 4.46)), V((s * .74, -.56, 4.80)), .13, .10, V((s * .7, -.3, .6)), RED, shape=LEAF)
HF = Part('Head_Feathers', 'Head', V((0, -.95, 4.70)), 'Head_Main')
for a, b, w, c in (((0, -1.06, 4.66), (0, -.62, 5.46), .20, RED), ((.20, -1.02, 4.64), (.36, -.56, 5.30), .19, DRED), ((.36, -.94, 4.54), (.68, -.48, 5.02), .18, RED), ((0, -.76, 4.70), (0, -.12, 5.26), .22, DRED),
                   ((.24, -.72, 4.62), (.42, -.06, 5.02), .20, RED), ((.40, -.70, 4.44), (.70, -.16, 4.68), .18, DRED), ((0, -1.34, 4.56), (0, -1.16, 5.02), .15, DRED), ((.16, -1.30, 4.54), (.26, -1.06, 4.94), .14, RED),
                   ((0, -.52, 4.52), (0, .10, 4.82), .20, RED), ((.24, -.50, 4.42), (.40, .06, 4.56), .19, DRED)):
    for s in ((-1, 1) if a[0] else (1,)):
        feather(HF, V((s * a[0], *a[1:])), V((s * b[0], *b[1:])), w, .15, V((s * .45, -.75, .4)), c, bend=.06, shape=((0, .62), (.25, 1), (.55, .72), (.82, .30)))
BU = Part('Beak_Upper', 'Beak', V((0, -1.40, 4.18)), 'Head_Main')
tube(BU, Curve([V((0, -1.38, 4.22)), V((0, -1.64, 4.23)), V((0, -1.88, 4.12)), V((0, -2.00, 3.92)), V((0, -1.96, 3.66))], UP, 8), [(0, .21, .24), (.25, .20, .20), (.52, .155, .15), (.78, .085, .08), (1, .008, .008)], BEAK, 8)
for s in (-1, 1):
    flatdisc(BU, V((s * .155, -1.60, 4.27)), (s, -.25, .35), poly(5, .045, .03), .02, .03, ('navy', 0))
BW = Part('Beak_Lower', 'Beak', V((0, -1.34, 4.04)), 'Head_Main')
tube(BW, Curve([V((0, -1.34, 4.00)), V((0, -1.58, 3.97)), V((0, -1.82, 3.93))], UP, 6), [(0, .09, .19), (.5, .08, .14), (1, .015, .03)], tone('beak', 0, 2, .7, 1.1), 7)
hull(BW, [V(p) for p in ((-.09, -1.40, 4.05), (.09, -1.40, 4.05), (-.07, -1.62, 4.05), (.07, -1.62, 4.05), (0, -1.74, 4.01), (0, -1.5, 4.09))], ('mouth', 2), 2)
hull(BW, [V((x, y, z)) for x in (-.15, .15) for y, z in ((-1.32, 4.12), (-1.32, 3.98), (-1.46, 4.05), (-1.40, 4.13))], ('mouth', 1), 2)
LD = Part('Eyelids', 'Eyes', HO, 'Head_Main')
EYE = ((-.125, -.045), (-.07, .025), (.0, .055), (.08, .085), (.15, .11), (.11, .015), (.05, -.05), (-.03, -.07), (-.09, -.068))
for s, side in SIDES:
    d = V((s * .78, -.62, .04)).normalized()
    c, _ = ray(HD, V((s * .34, -1.26, 4.27)) + d, -d)
    c = c + d * .015
    q = Part('Eye_' + side, 'Eyes', c, 'Head_Main')
    o = lambda k: [(x * k * s, y * k) for x, y in EYE][::s]
    flatdisc(q, c, d, o(1.45), .035, .10, ('navy', 0))
    flatdisc(q, c, d, o(1.08), .055, .05, ('eye', 1), dome=.01)
    flatdisc(q, c, d, o(.60), .072, .03, ('eye', 3), dome=.008)
    flatdisc(LD, c, d, o(1.2), .095, .02, ('dred', 2), dome=.02)
    q = Part('Eye_Spark_' + side, 'Lightning_Geometry', c, 'Head_Main')      # light that leaves the corner of the eye
    a = c + V((s * .10, .12, .08))
    lock(q, [a, a + V((s * .16, .22, .08)), a + V((s * .24, .50, .24))], .05, .03, 'bolt', .75, .2)

# ================================================================ wings
S0 = {s: V((s * .66, -.34, 3.12)) for s, _ in SIDES}
SH, EL, WR, HE = (0, 0), (.98, .24), (2.14, -.22), (2.94, -.02)
W = lambda s, u, v, n=0.: S0[s] + V((s * u, v, n))
lin = lambda a, b, k: (a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k)
QUILLS = []                                                     # (name of the parent, root, angle from the span towards the back, length, half width)
for i, (a, L) in enumerate(((6, 2.72), (16, 2.86), (26, 2.84), (36, 2.72), (46, 2.56), (55, 2.38), (63, 2.24))):
    QUILLS.append(('Tip' if i < 4 else '03', lin(HE, WR, i / 7), a, L, .30))
for i, (a, L) in enumerate(((70, 2.14), (76, 2.06), (82, 1.98), (87, 1.90), (92, 1.84))):
    QUILLS.append(('02', lin(WR, EL, (i + .4) / 5), a, L, .30))
for i, (a, L) in enumerate(((97, 1.78), (102, 1.68), (107, 1.56), (111, 1.40))):
    QUILLS.append(('01', lin(EL, SH, (i + .3) / 4.4), a, L, .29))
dirv = lambda a: (cos(rad(a)), sin(rad(a)))
for s, side in SIDES:
    grp = ('Left' if s > 0 else 'Right') + '_Wing'
    J, par = {}, 'Chest'
    for k, o in (('Root', SH), ('01', SH), ('02', EL), ('03', WR), ('Tip', lin(WR, HE, .5))):
        J[k] = Part('Wing_%s_%s' % (side, k), grp, W(s, *o), par)
        par = J[k].name
    for k, a, b, r0, r1 in (('01', SH, EL, .25, .19), ('02', EL, WR, .19, .15), ('03', WR, lin(WR, HE, .55), .15, .12), ('Tip', lin(WR, HE, .45), HE, .12, .07)):
        c = Curve([W(s, *a), W(s, *lin(a, b, .5), .03), W(s, *b)], UP, 4)
        tube(J[k], c, [(0, r0 * .8, r0), (.5, (r0 + r1) * .42, (r0 + r1) * .52), (1, r1 * .8, r1)], lambda i, c, n: BLUE(i, c, n) if n.z > -.35 else WHITE(i, c, n), 8)
    rock(J['Root'], W(s, .06, .06, .02), (.34, .38, .26), BLUE, 16, 3)
    for i, (p, r, a, L, w) in enumerate(QUILLS):
        q = Part('Feather_%s_%02d' % (side, i + 1), 'Outer_Feathers', W(s, *r), 'Wing_%s_%s' % (side, p))
        d = dirv(a)
        z = .035 - .012 * (i % 2) - .003 * i
        at = lambda k, n: W(s, r[0] + d[0] * L * k, r[1] + d[1] * L * k, n)
        feather(q, at(0, z), at(1, z), w, .045, UP, 'quill', .02, 1., -.02, .03 * s, .05, shape=BLADE)
        q2 = Part('Inner_Feather_%s_%02d' % (side, i + 1), 'Inner_Feathers', W(s, *r), q.name)
        feather(q2, at(.02, z - .055), at(.70 if i < 7 else .80, z - .055), w * (1.06 if i < 9 else .96), .04, -UP, UNDER, bend=-.0, side=-.03 * s, shape=BLADE)
    # coverts: two rows over each part of the arm, blue above and white below
    for key, a, b, n0, a0, a1, L0, L1 in (('01', SH, EL, 4, 112, 96, 1.0, 1.05), ('02', EL, WR, 5, 92, 72, 1.12, 1.22), ('03', WR, HE, 4, 66, 26, 1.30, 1.45)):
        m = lin(a, b, .5)
        CO = Part('Coverts_%s_%s' % (side, key), 'Outer_Feathers', W(s, *m), J[key].name)
        CI = Part('Inner_Coverts_%s_%s' % (side, key), 'Inner_Feathers', W(s, *m), CO.name)
        for row, (k, h) in enumerate(((1., .085), (.62, .15), (.32, .20))):
            for i in range(n0 + (row == 0)):
                g = (i + (.0 if row % 2 else .35)) / n0
                r = lin(a, b, min(1.05, g))
                an, L = a0 + (a1 - a0) * min(1, g), (L0 + (L1 - L0) * g) * k
                d = dirv(an)
                e = (r[0] + d[0] * L, r[1] + d[1] * L)
                r = (r[0] - d[0] * .10, r[1] - d[1] * .10)
                hz = h + .008 * (i % 2)
                feather(CO, W(s, *r, hz), W(s, *e, hz - .04), .25 - .02 * row, .055, UP, (NAVY, BLUE, BLUE)[row] if (i + row) % 3 else BLUE, shape=LEAF)
                feather(CI, W(s, *r, -hz + .03), W(s, *e, -hz + .06), .25 - .02 * row, .05, -UP, UNDER, shape=LEAF)

# ================================================================ legs and talons
for s, side in SIDES:
    H, KN, AN = V((s * .46, .16, 1.86)), V((s * .60, -.08, 1.10)), V((s * .68, .16, .34))
    TH = Part('UpperLeg_' + side, 'Legs', H, 'Body')
    seg(TH, H + V((-s * .02, .02, .22)), KN + V((0, .02, -.06)), [(0, .36, .30), (.28, .47, .40), (.62, .40, .35), (1, .20, .20)], GRAY, n=9)
    for i in range(8):                                          # ragged edge of the thigh
        a = 2 * pi * i / 8
        o = KN + V((s * .0 + .22 * cos(a), .24 * sin(a) + .02, .22))
        feather(TH, o, o + V((.05 * cos(a), .06 * sin(a), -.46 - .06 * (i % 2))), .13, .08, V((cos(a), sin(a), .1)), GRAY if i % 2 else WHITE, shape=LEAF)
    LG = Part('LowerLeg_' + side, 'Legs', KN, TH.name)
    seg(LG, KN + V((0, 0, .10)), AN, [(0, .13, .13), (.4, .115, .115), (.8, .12, .12), (1, .14, .14)], LEG, n=6)
    for k in (.42, .66):
        drum(LG, KN.lerp(AN, k), KN - AN, .15, .07, LEG, 6)
    AK = Part('Ankle_' + side, 'Legs', AN, LG.name)
    rock(AK, AN, (.17, .18, .15), LEG, 12, 5)
    FO = AN + V((0, -.02, -.12))
    FT = Part('Foot_' + side, 'Legs', FO, AK.name)
    rock(FT, FO + V((0, -.03, -.02)), (.20, .22, .13), LEG, 12, 7)
    for i, (a, L, l2) in enumerate(((-34, .50, .24), (0, .60, .26), (34, .50, .24), (180, .36, .24))):
        d = V((sin(rad(a)), -cos(rad(a)), 0))
        o = FO + d * .12
        T = Part('Toe_%s_%d' % (side, i + 1), 'Legs', o, FT.name)
        base = V((FO.x, FO.y, 0))
        tube(T, Curve([o, base + d * (.12 + L * .45) + UP * .21, base + d * (.12 + L) + UP * .085], UP, 4), [(0, .10, .10), (.42, .105, .10), (.62, .08, .085), (.9, .085, .085), (1, .055, .06)], LEG, 6)
        q = Part('Talon_%s_%d' % (side, i + 1), 'Talons', base + d * (.10 + L) + UP * .10, T.name)
        claw(q, base + d * (.07 + L) + UP * .11, base + d * (.12 + L + l2) + UP * .012, .072, CLAW, .30)

# ================================================================ tail: a fan of seven feathers under the coverts
TO = V((0, .92, 1.56))
TD = V((0, .86, -.51)).normalized()                             # the way it points
TN = V((0, .51, .86)).normalized()
TX = V((1, 0, 0))
TB = Part('Tail_Base', 'Tail', TO, 'Body')
tube(TB, Curve([TO - TD * .25, TO + TD * .15, TO + TD * .62], TN, 4), [(0, .20, .30), (.5, .17, .32), (1, .06, .24)], BLUE, 8)
TM = Part('Tail_Mid', 'Tail', TO + TD * .42, 'Tail_Base')
fanat = lambda a: TD * cos(rad(a)) + TX * sin(rad(a))
for i, a in enumerate((0, 11, -11, 22, -22, 33, -33)):
    q = Part('Tail_Tip' if i == 0 else 'Tail_Feather_%d' % i, 'Tail', TO + TD * .36 + TX * (.10 * a / 11), 'Tail_Mid')
    L = 1.88 - .010 * abs(a) * 1.2
    n = (TN + TX * sin(rad(a)) * .35).normalized()
    h = -.012 * i
    feather(q, q.origin + n * h, q.origin + fanat(a) * L + n * h, .25, .055, n, 'fan', 0, 1., .03, 0, .06, shape=((0, .40), (.25, .80), (.58, 1), (.84, .92), (.95, .5)))
    feather(q, q.origin + n * (h - .05) + fanat(a) * .05, q.origin + fanat(a) * L * .80 + n * (h - .05), .23, .035, -n, WHITE, 0, 1, 0, 0, shape=BLADE)
for i, (a, L, h) in enumerate(((0, 1.05, .10), (15, .98, .085), (-15, .98, .085), (29, .86, .07), (-29, .86, .07))):
    feather(TM, TO + TD * .30 + TX * (.10 * a / 15) + TN * h, TO + TD * .30 + fanat(a) * L + TN * h * .7, .24, .06, (TN + TX * sin(rad(a)) * .4), NAVY if i in (1, 2) else BLUE, shape=LEAF)
for a, L, h in ((0, .74, .20), (20, .66, .17), (-20, .66, .17)):
    feather(TB, TO - TD * .05 + TX * (.12 * a / 20) + TN * h, TO + fanat(a) * L + TN * h * .7, .23, .07, TN, BLUE, shape=LEAF)

# ================================================================ lightning: jagged, with branches, always along +Z from its origin
def zig(part, o, L, w, seed, kinks=6, amp=.16, branches=2, v=1.):
    """sharp crooked bolt: bright in the middle, blue at the ends"""
    r = __import__('random').Random(seed)

    def path_(a, d, L, w, n, amp, v):
        s = d.orthogonal().normalized()
        t = d.cross(s)
        P = [a]
        for i in range(1, n + 1):
            g = 0 if i == n else (1 if i % 2 else -1) * r.uniform(.6, 1.2)
            e = r.uniform(-.8, .8) if i < n else 0
            P.append(a + d * L * (i + r.uniform(-.22, .22) * (i < n)) / n + (s * g + t * e) * amp * L ** .7)
        V4, fc, val = [], [], {}
        for i, p in enumerate(P):
            x = i / n
            k = w * (1 - .75 * x) * (.7 if i == 0 else 1) if i < n else .004
            q = (P[min(n, i + 1)] - P[max(0, i - 1)]).normalized()
            a1 = q.cross(t).normalized()
            a2 = q.cross(a1)
            for j, u in enumerate((a1, a2, -a1, -a2)):
                val[len(V4)] = v * (1 - .55 * x) * (1 if j % 2 == 0 else .75)
                V4.append(p + u * k)
        for i in range(n):
            fc += [[i * 4 + j, i * 4 + (j + 1) % 4, i * 4 + 4 + (j + 1) % 4, i * 4 + 4 + j] for j in range(4)]
        part.solid(V4, fc + [[0, 1, 2, 3], [4 * n + j for j in range(4)]], ('bolt', val))
        return P
    P = path_(o, UP, L, w, kinks, amp, v)
    for b in range(branches):
        i = 1 + (b * 2 + seed) % (kinks - 2)
        d = (UP * .75 + V((cos(seed + 2.4 * b), sin(seed + 2.4 * b), 0)) * .8).normalized()
        path_(P[i], d, L * r.uniform(.28, .42), w * .62, 3, amp * .8, v * .8)


BO, HIDE = V((0, 0, 2.3)), ['Eyelids']


def spare(name, make, at=BO, group='Lightning_Geometry'):
    q = Part(name, group, at, 'Anim_Corpo')
    make(q)
    HIDE.append(name)


for i in range(14):
    spare('Discharge_%02d' % (i + 1), lambda q, i=i: zig(q, BO, 2.6, .10, 10 + i, 7, .16, 3))
for s, side in SIDES:
    for i in range(7):
        spare('Wing_Arc_%s_%d' % (side, i + 1), lambda q, i=i, s=s: zig(q, BO, .95, .05, 40 + i + 9 * s, 5, .12, 2))
    spare('Talon_Bolt_' + side, lambda q, s=s: (zig(q, BO, 3.4, .15, 71 + s, 9, .13, 5), zig(q, BO, 3.2, .07, 81 + s, 8, .16, 0, .5)))
    for i in range(3):
        spare('Talon_Arc_%s_%d' % (side, i + 1), lambda q, i=i, s=s: zig(q, BO, .55, .04, 90 + i + 4 * s, 4, .16, 1))
for i in range(4):
    spare('Head_Arc_%d' % (i + 1), lambda q, i=i: zig(q, BO, .80, .045, 100 + i, 4, .16, 1))
    spare('Chest_Arc_%d' % (i + 1), lambda q, i=i: zig(q, BO, .90, .048, 110 + i, 5, .15, 1))
for i in range(10):
    spare('Trail_Bolt_%02d' % (i + 1), lambda q, i=i: zig(q, BO, 1.3, .065, 120 + i, 5, .15, 2))
for i in range(30):
    spare('Spark_%02d' % (i + 1), lambda q, i=i: star4(q, (.12, .09, .15)[i % 3], ('bolt', Same((.45, .8, .6)[i % 3])), .35))
for i in range(2):
    spare('Shock_Ring_%d' % (i + 1), lambda q, i=i: [spike(q, BO + V((cos(a), sin(a), 0)) * .95, BO + V((cos(a), sin(a), 0)) * (1.28 if k % 2 else 1.12), .05, .05, UP, ('bolt', Same(.7))) for k in range(12) for a in [2 * pi * (k + .5 * i) / 12]] + [torus(q, BO, UP, 1., .045, ('bolt', Same(.45 + .2 * i)), 20, 4)])
spare('Flash', lambda q: [spike(q, BO + d * .1, BO + d * (1.1 if k % 2 else .7), .13, .13, (.3, .5, .8), ('bolt', Same(.95))) for k in range(14) for d in [V((sin(2.4 * k) * math.sqrt(1 - ((k + .5) / 7 - 1) ** 2), cos(2.4 * k) * math.sqrt(1 - ((k + .5) / 7 - 1) ** 2), (k + .5) / 7 - 1))]] + [rock(q, BO, (.24, .24, .24), ('bolt', Same(1)), 12, 2)])
for s, side in SIDES:
    spare('Talon_Flash_' + side, lambda q: [spike(q, BO, BO + V((cos(a), sin(a) * .5, sin(a))) * (.42 if k % 2 else .28), .07, .07, F, ('bolt', Same(.95))) for k in range(9) for a in [2 * pi * k / 9]])
result = build(HIDE)


def attach(name, place, parent):
    c = bpy.data.collections.get('Effect_Attachments') or bpy.data.collections.new('Effect_Attachments')
    if not c.users:
        bpy.data.collections[NAME + '_Model'].children.link(c)
    e = bpy.data.objects.new(name, None)
    e.empty_display_size, e.parent = .12, bpy.data.objects[parent]
    e.location = V(place) - PARTS[parent].origin
    c.objects.link(e)


attach('Lightning_Head', (0, -1.0, 4.75), 'Head_Main')
attach('Lightning_Chest', (0, -1.45, 2.8), 'Chest')
attach('Lightning_Tail', TO + TD * 1.9, 'Tail_Tip')
for s, side in SIDES:
    attach('Lightning_Wing_' + side, W(s, *HE), 'Wing_%s_Tip' % side)
    attach('Lightning_Wing_Root_' + side, W(s, *SH), 'Wing_%s_01' % side)
    attach('Lightning_Talon_' + side, (s * .68, -.45, .15), 'Foot_' + side)
