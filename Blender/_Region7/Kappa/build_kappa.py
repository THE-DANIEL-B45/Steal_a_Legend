"""Builds the Kappa: a chubby pond creature with curly dark hair and a water lily leaf for a hat.
1 unit = 1 stud, faces -Y, +X is the right side of the front view.
P(dx, sx, gy): pixels of the reference: dx from the middle of the FRONT view, sx across the SIDE view, gy down.
The leaf (VictoriaRegia_Root, with its water and drops) is apart from the head: the attack takes it off, held by the front edge."""
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = BL + r"\_Region7\Kappa", 'Kappa', 'KP_', 'Kappa_Root'
PAL = {
    'skin':  ('23666a', '2f8486', '44a59f', '6cc4b6'),
    'mint':  ('8fbd86', 'b0d69c', 'cbe8b6', 'e2f5cf'),
    'leaf':  ('4fae5c', '69cc69', '84e07c', 'a6f294'),
    'under': ('1d5450', '27685f', '327c70', '459485'),
    'rim':   ('2f7f50', '3c9459', '4caa62', '66c272'),
    'tail':  ('7fae52', 'a0c866', 'bfdf82', 'd8f0a4'),
    'hair':  ('1b1826', '272234', '363044', '4b445c'),
    'beak':  ('d8a41c', 'f2c62e', 'ffdb48', 'ffec88'),
    'white': ('cfc4d0', 'ece4e6', 'fbf6f0', 'ffffff'),
    'iris':  ('20243e', '2c3258', '44548e', '6c86c0'),
    'ink':   ('12101c', '1a1828', '262238', '342e4a'),
    'mouth': ('2c1a44', '46265c', '7c4488', 'a064a4'),
    'water': ('48b4c0', '74d4d8', 'a4ecea', 'e6fffc'),
    'blush': ('c0806a', 'd49070', 'e4a282', 'f4c0a0'),
}
MATERIAL = {'skin': 'KP_Skin_Teal', 'mint': 'KP_Belly_Mint', 'leaf': 'KP_VictoriaRegia_Green', 'under': 'KP_VictoriaRegia_DarkGreen', 'rim': 'KP_VictoriaRegia_Rim', 'tail': 'KP_Tail_Leaf', 'hair': 'KP_Hair_DarkPurple', 'beak': 'KP_Beak_Yellow', 'white': 'KP_Eye_White', 'iris': 'KP_Eye_Iris', 'ink': 'KP_Eye_Pupil', 'mouth': 'KP_Mouth', 'water': 'KP_VictoriaRegia_Water', 'blush': 'KP_Blush'}
GLOW = {'water': .12}
GRAD = {'splash': ('KP_Water_Splash', [(0, '4aa8e4'), (.5, '86d8f4'), (1, 'f2ffff')], (-.6, 1.2))}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
exec(open(BL + r"\_Kit\shapes_kit.py", encoding="utf-8").read())
K = .0115


def P(dx, sx, gy):
    return V((dx * K, (sx - 930) * K, (519 - gy) * K))


def px(*rows):
    return [(x, h * K, w * K) for x, h, w in rows]


def egg(part, c, r, col, n=14, m=10):
    ball(part, P(*c), [q * K for q in r], col, n, m)


SKIN, MINT, HAIR, BEAK, TAILC = tone('skin', 0, 3, 2.0, 1.1, .12), tone('mint', 0, 3, 1.9, .9, .12), tone('hair', 0, 3, 1.2, 1.2, .2), tone('beak', 0, 3, 1.8, 1.0, .12), tone('tail', 0, 3, 1.6, 1.2, .2)
WATER = tone('water', 0, 3, 1.3, 1.1, .2)
SIDES = ((-1, 'R'), (1, 'L'))
F, UP = V((0, -1, 0)), V((0, 0, 1))
EMPTIES.append(('Anim_Corpo', P(0, 930, 470), ROOT))

# ================================================================ body: a pear, with the pale belly in front
TO = Part('Kappa_Torso', 'Body_System', P(0, 932, 462), 'Anim_Corpo')
tube(TO, Curve([P(0, 930, 374), P(0, 932, 420), P(0, 936, 487)], F, 6), px((0, 18, 24), (.16, 23, 31), (.42, 32, 40), (.66, 38, 46), (.84, 34, 43), (.95, 22, 29), (1, 9, 11)), SKIN, 14)
BE = Part('Kappa_Belly', 'Body_System', TO.origin, TO.name)
egg(BE, (0, 922, 439), (39, 39, 48), MINT, 16, 11)
TL = Part('Tail', 'Body_System', P(0, 966, 456), TO.name)
for a, b, w, t in (((0, 962, 456), (0, 1014, 443), 17, 13), ((8, 962, 458), (40, 1000, 460), 14, 10), ((-8, 962, 458), (-40, 1000, 460), 14, 10), ((22, 950, 460), (62, 980, 461), 12, 8), ((-22, 950, 460), (-62, 980, 461), 12, 8), ((0, 962, 464), (0, 1000, 470), 15, 9)):
    feather(TL, P(*a), P(*b), w * K, t * K, (0, .2, 1), TAILC, bend=.05, shape=((0, .6), (.28, 1), (.6, .8), (.85, .36)))

# ================================================================ legs with webbed feet
for s, side in SIDES:
    U = Part('Leg_' + side, 'Legs_System', P(s * 26, 934, 464), TO.name)
    tube(U, Curve([P(s * 25, 936, 458), P(s * 28, 930, 474), P(s * 31, 930, 492)], F, 5), px((0, 20, 17), (.4, 21, 18), (.8, 16, 14.5), (1, 11, 10)), SKIN, 10)
    L = Part('LowerLeg_' + side, 'Legs_System', P(s * 31, 931, 488), U.name)
    tube(L, Curve([P(s * 31, 931, 482), P(s * 32, 936, 508)], F, 3), px((0, 13, 12), (.4, 14.5, 13), (1, 13, 11)), SKIN, 9)
    FO = Part('Foot_' + side, 'Legs_System', P(s * 32, 938, 507), L.name)
    d = V((s * .30, -1, 0)).normalized()
    e = V((-d.y, d.x, 0)) * s
    c = P(s * 32, 938, 519)
    hull(FO, [c + d * a * K + e * b * K + UP * h * K for a, b, h in ((-15, -10, 0), (-15, 10, 0), (22, -14, 0), (22, 14, 0), (-14, -9, 13), (-14, 9, 13), (4, -11, 12), (4, 11, 12), (24, -11, 5), (24, 11, 5))], SKIN, 3)
    for q in (-1, 0, 1):
        o = c + d * 16 * K + e * q * 9 * K
        t = (d + e * q * .38).normalized()
        hull(FO, [o + t * a * K + e * b * K + UP * h * K for a, b, h in ((-4, -6, 0), (-4, 6, 0), (15, -5.5, 0), (15, 5.5, 0), (20, 0, 0), (-4, -5, 8), (-4, 5, 8), (12, -4, 6), (12, 4, 6), (18, 0, 3))], SKIN, 2)

# ================================================================ arms: hands on the hips
for s, side in SIDES:
    a, b, c = P(s * 28, 934, 396), P(s * 69, 958, 412), P(s * 46, 934, 443)
    U = Part('UpperArm_' + side, 'Arms_System', a, TO.name)
    tube(U, Curve([a - (b - a) * .18, a.lerp(b, .5) + UP * .03, b], UP, 5), px((0, 13, 13), (.3, 16, 15), (.7, 15, 14), (1, 12.5, 12.5)), SKIN, 9)
    L = Part('Forearm_' + side, 'Arms_System', b, U.name)
    ball(L, b, (13.5 * K,) * 3, SKIN, 9, 6)
    tube(L, Curve([b, b.lerp(c, .5) + V((s * .03, 0, -.02)), c], F, 5), px((0, 13, 13), (.4, 13.5, 13), (1, 9.5, 9.5)), SKIN, 9)
    H = Part('Hand_' + side, 'Arms_System', c, L.name)
    t = (c - b).normalized()
    ball(H, c + t * .06, (10.5 * K, 11.5 * K, 11 * K), SKIN, 9, 6)
    for q in (-1, 0, 1):
        o = c + t * .10 + F * q * .085
        tube(H, Curve([o, o + t * .10 + V((-s * .02, 0, -.02)), o + t * .15 + V((-s * .07, 0, 0))], F, 4), px((0, 5, 5), (.6, 5, 5), (1, 2.6, 2.6)), SKIN, 6)

# ================================================================ head
HD = Part('Kappa_Head', 'Head_System', P(0, 932, 381), TO.name)
C0 = (0, 922, 309)
egg(HD, C0, (86, 78, 77), SKIN, 18, 13)
seg(HD, P(0, 931, 398), P(0, 930, 366), px((0, 19, 25), (1, 20, 27)), SKIN, n=12)
LDS = Part('Eyelids', 'Head_System', HD.origin, HD.name)
oval = lambda rx, ry, n=16: [(cos(2 * pi * k / n) * rx * K, sin(2 * pi * k / n) * ry * K) for k in range(n)]
for s, side in SIDES:
    c, nn = ray(HD, P(s * 47, 500, 311), (0, 1, 0))
    d = (nn + V((0, -.55, 0))).normalized()
    E = Part('Kappa_Eye_' + side, 'Head_System', c, HD.name)
    mv = lambda o, x, y: [(a + x * K, b + y * K) for a, b in o]
    flatdisc(E, c, d, mv(oval(25, 32), s * .5, 1.5), .012, .22, ('ink', 1))
    flatdisc(E, c, d, oval(22, 28.5), .026, .05, ('white', 2), dome=.02)
    flatdisc(E, c, d, mv([(cos(q) * 22 * K, max(sin(q) * 28.5, 13) * K) for q in [2 * pi * k / 24 for k in range(13)]], 0, 0), .050, .02, ('white', 0))
    I = Part('Kappa_Iris_' + side, 'Head_System', c, E.name)
    x0 = -s * 4
    flatdisc(I, c, d, mv(oval(17, 23), x0, -1), .060, .03, ('iris', 0))
    flatdisc(I, c, d, mv([(cos(q) * 14 * K, sin(q) * 17 * K) for q in [pi + pi * k / 10 for k in range(11)]], x0, -4), .072, .02, ('iris', 2))
    flatdisc(I, c, d, mv(oval(9.5, 13.5), x0, 0), .080, .03, ('ink', 0))
    for x, y, r, k in ((-8, 11, 4.6, 3), (8, 13, 3.2, 2), (9, -8, 2.4, 2)):
        flatdisc(I, c, d, mv(oval(r, r * 1.25, 6), x0 + x, y), .092, .03, ('white', 3) if k == 3 else ('water', 2))
    flatdisc(LDS, c, d, mv(oval(25.5, 32.5), s * .5, 1.5), .10, .03, tone('skin', 1, 3, 2.1, .6), dome=.05)
    tube(LDS, Curve([c + d * .125 + V((u * K, 0, v * K)) for u, v in ((-19, -6), (-10, -13), (0, -15), (10, -13), (19, -6))], F, 4), px((0, 1.5, 1.5), (.5, 2.6, 2.6), (1, 1.5, 1.5)), ('ink', 0), 5)
    b, bn = ray(HD, P(s * 60, 500, 347), (0, 1, 0))
    flatdisc(HD, b, bn, oval(14, 9.5, 10), .012, .06, ('blush', 1))
    flatdisc(HD, b, bn, oval(9, 6, 8), .020, .05, ('blush', 2))
    flatdisc(HD, b + V((-s * 2 * K, 0, 0)), bn, oval(2.4, 2.4, 6), .032, .03, ('white', 2))
BK = Part('Kappa_Beak', 'Head_System', P(0, 850, 325), HD.name)
hull(BK, mirror(P(0, 849, 299), P(9, 850, 309), P(24, 860, 336), P(0, 838, 309), P(10, 836, 324), P(8, 824, 333), P(0, 822, 332), P(0, 826, 339), P(17, 838, 338), P(24, 858, 341), P(0, 858, 342)), BEAK, 3)
for s in (-1, 1):
    dot(BK, BK, P(s * 7, 700, 317), (0, 1, 0), 2.0 * K, 1.5 * K, ('ink', 2), lift=.008, sink=.02)
MO = Part('Kappa_Mouth', 'Head_System', P(0, 852, 338), HD.name)
hull(MO, mirror(P(21, 860, 338), P(0, 842, 338), P(15, 846, 338), P(18, 851, 350), P(8, 846, 361), P(0, 845, 363), P(0, 868, 350), P(10, 862, 360)), ('mouth', 0), 2)
hull(MO, mirror(P(12, 847, 353), P(0, 839.5, 351), P(8, 843, 361), P(0, 842, 363), P(0, 850, 356)), ('mouth', 2), 2)
tube(MO, Curve([P(-23, 858, 338), P(-19, 850, 351), P(-10, 845, 362), P(0, 843, 367), P(10, 845, 362), P(19, 850, 351), P(23, 858, 338)], F, 5), px((0, 2.5, 2.5), (.3, 4, 4), (.5, 5.5, 5.5), (.7, 4, 4), (1, 2.5, 2.5)), BEAK, 6)

hull(BK, mirror(P(0, 843, 370), P(10, 846, 365), P(20, 853, 352), P(0, 890, 368), P(16, 880, 358), P(0, 848, 362)), BEAK, 2)

# ================================================================ curly hair in big rounded clumps
SHP = ((0, .5), (.18, .92), (.42, 1), (.62, .84), (.78, .58), (.90, .32), (1, .10))


def curl(part, pts, w, t=None, up=F):
    c = [P(*p) for p in pts]
    lock(part, c, w * K, (t or w * .8) * K, HAIR, up=up, n=7, shape=SHP)


HM = Part('Hair_Main', 'Hair_System', HD.origin, HD.name)
egg(HM, (0, 954, 303), (92, 74, 63), HAIR, 16, 11)
egg(HM, (0, 936, 262), (84, 80, 34), HAIR, 14, 8)
H3 = Part('Hair_03', 'Hair_System', P(0, 860, 255), HD.name)
curl(H3, [(36, 862, 268), (18, 841, 272), (0, 834, 286), (-16, 836, 293), (-23, 840, 285)], 15, 9)
curl(H3, [(-16, 862, 266), (-6, 845, 268), (6, 838, 276), (14, 838, 282)], 13, 8)
for s, side in SIDES:
    q = Part('Hair_0' + ('1' if s < 0 else '2'), 'Hair_System', P(s * 62, 890, 275), HD.name)
    curl(q, [(s * 30, 856, 250), (s * 52, 856, 262), (s * 72, 866, 280), (s * 82, 872, 296)], 15, 10)
    curl(q, [(s * 56, 872, 256), (s * 77, 868, 282), (s * 88, 872, 316), (s * 84, 868, 338), (s * 75, 864, 337)], 15, 10)
    curl(q, [(s * 54, 894, 250), (s * 95, 886, 262), (s * 126, 884, 282), (s * 143, 886, 272), (s * 137, 886, 259)], 20)
    curl(q, [(s * 62, 894, 276), (s * 104, 886, 302), (s * 136, 884, 326), (s * 155, 886, 314), (s * 149, 887, 300)], 24)
    curl(q, [(s * 62, 900, 306), (s * 92, 892, 338), (s * 114, 890, 358), (s * 132, 892, 350), (s * 127, 892, 340)], 20)
    curl(q, [(s * 66, 918, 240), (s * 92, 918, 268), (s * 97, 918, 300), (s * 98, 908, 322), (s * 100, 898, 318)], 21, 13)
    curl(q, [(s * 72, 942, 256), (s * 97, 940, 284), (s * 101, 936, 308), (s * 99, 928, 334), (s * 101, 918, 332)], 22, 13)
    curl(q, [(s * 64, 912, 330), (s * 76, 906, 356), (s * 90, 906, 374), (s * 104, 908, 368)], 15)
HR = [Part('Hair_0' + n, 'Hair_System', P(x, 990, 320), HD.name) for n, x in (('5', 40), ('4', -40))]
for r, (z0, rr, w, col) in enumerate(((268, 1.0, 25, 7), (318, .93, 23, 6))):
    for k in range(col):
        a = 78 + (282 - 78) * (k + .5) / col
        o = V((sin(rad(a)), -cos(rad(a)), 0))
        g = 1 if k % 2 else -1
        q = HM if r == 0 else HR[a > 180]
        side_ = V((-o.y, o.x, 0)) * g
        at = lambda f, z, u=0.: P(0, 946, z) + V((o.x * 92 * f * K, o.y * 84 * f * K, 0)) + side_ * u * K
        lock(q, [at(.62 * rr, z0 - 8), at(1.02 * rr, z0 + 4), at(1.12 * rr, z0 + 34, 4), at(1.18 * rr, z0 + 50, 14), at(1.27 * rr, z0 + 44, 24), at(1.28 * rr, z0 + 33, 22)], w * K, w * .8 * K, HAIR, up=o, n=7, shape=SHP)

# ================================================================ the water lily leaf
VR = Part('VictoriaRegia_Root', 'VictoriaRegia_System', P(0, 936, 236), HD.name)
CX = 936
NOTCH = ((6, .20, 5), (42, .16, 5), (-46, .16, 5), (112, .20, 6), (-112, .14, 5), (150, .16, 5), (-162, .10, 6))


def edge(a):
    """distance from the middle to the rim, in pixels, at the angle a (0 = front, 90 = her left)"""
    s, c = sin(rad(a)), cos(rad(a))
    r = 1 / math.sqrt((s / 168) ** 2 + (c / (112 if c > 0 else 158)) ** 2)
    for m, dep, w in NOTCH:
        d = abs((a - m + 180) % 360 - 180)
        r *= 1 - dep * max(0, 1 - d / w)
    return r


def height(a, u):
    """gy of the leaf: dips round the water, the two sides curl up, front and back hang"""
    s, c = sin(rad(a)), cos(rad(a))
    side = abs(s) ** 2.4
    front = max(0, c) ** 1.5
    back = max(0, -c) ** 1.4
    z = 219 + 10 * u
    z += side * (22 * sin(pi * min(1, u * 1.25) * .8) - 60 * max(0, u - .5) ** 1.35 * 1.9)
    z += front * (33 * u ** 1.6) + back * (46 * u ** 1.5)
    return z + 4 * sin(rad(a * 5)) * u


angs = []
for a in range(-180, 181, 9):
    angs.append(a)
for m, _, w in NOTCH:
    angs += [m - w, m, m + w]
angs = sorted(set(a for a in angs if -180 <= a <= 180))
angs = [a for i, a in enumerate(angs) if i == 0 or a - angs[i - 1] > 1.5 or any(a == n[0] for n in NOTCH)]
G = []
for u in (.20, .45, .72, .90, 1.):
    G.append([P(sin(rad(a)) * edge(a) * (u if u > .5 else u * 150 / edge(a)), CX - cos(rad(a)) * edge(a) * (u if u > .5 else u * 150 / edge(a)), height(a, u)) for a in angs])
RT_ = random.Random(3)
shade = [RT_.choice((1, 2, 2, 3)) for _ in angs]
sheet(VR, G, 9 * K, lambda i, j, k: ('rim', 1 + (j % 5 == 0)) if k == 2 else ('leaf' if k == 0 else 'under', min(3, max(0, shade[(j // 3 * 3) % len(shade)] + (i == 3) - (i == 0))) if k == 0 else 1 + (j // 3) % 2))
for a in (24, 68, 90, 132, 180, -24, -68, -90, -135):       # raised veins on both faces
    l = [P(sin(rad(a)) * edge(a) * u, CX - cos(rad(a)) * edge(a) * u, height(a, u) - 4.5) for u in (.34, .55, .75, .93)]
    tube(VR, Curve(l, UP, 4), px((0, 2.6, 4), (.6, 2, 3), (1, .6, .8)), ('rim', 2), 4)
drum(VR, P(0, CX, 229), UP, 44 * K, 10 * K, ('under', 1), 16)
torus(VR, P(0, CX, 221), UP, 46 * K, 4.2 * K, ('under', 0), 18, 5)
for a in (62, 78, -66, -82, 170):
    o = V((sin(rad(a)), -cos(rad(a)), 0))
    b = P(0, CX, 220) + o * 46 * K
    claw(VR, b, b + o * 9 * K + UP * 14 * K, 5.5 * K, ('under', 0), -.25, o)
VW = Part('VictoriaRegia_Water', 'VictoriaRegia_System', P(0, CX, 216), VR.name)
rr = [[P(0, CX, 222) + V((cos(2 * pi * k / 14) * 43 * K * c, sin(2 * pi * k / 14) * 43 * K * c, 33 * K * z)) for k in range(14)] for c, z in ((1, -.05), (.98, .22), (.86, .52), (.62, .80), (.30, .97))]
loft(VW, rr, lambda i, c, n: WATER(i, c, n))
c, nn = ray(VW, P(-14, 700, 196), (0, 1, 0))
flatdisc(VW, c, nn, oval(11, 6, 8), .02, .04, ('water', 3))
c, nn = ray(VW, P(18, 700, 207), (0, 1, 0))
flatdisc(VW, c, nn, oval(6, 3, 6), .02, .04, ('water', 3))
for j, (a, u, r) in enumerate(((-72, .62, 13), (70, .60, 13), (-38, .84, 8), (26, .80, 9), (152, .72, 12), (-150, .66, 10), (106, .74, 8), (-110, .80, 8))):
    g = P(sin(rad(a)) * edge(a) * u, CX - cos(rad(a)) * edge(a) * u, height(a, u))
    q = Part('WaterDroplet_%02d' % (j + 1), 'VictoriaRegia_System', g, VR.name)
    ball(q, g + UP * (.35 * r + 3) * K, (r * K, r * K, r * .82 * K), lambda i, c, n: ('water', 3 if n.z > .55 and n.x < .3 else 1 if n.z > -.1 else 2), 8, 6)

# ================================================================ effects
HIDE = ['Eyelids']


def fx(name, at=(0, 0, .2)):
    HIDE.append(name)
    return Part(name, 'Water_VFX', V(at), ROOT)


for j in range(16):
    q = fx('Splash_Drop_%02d' % (j + 1))
    drop(q, .07 + .025 * (j % 3), 'splash', (1, .7, .45)[j % 3], 2.2)
for n_ in ('A', 'B'):
    q = fx('Splash_Crown_' + n_, (0, 0, 0))                 # crown of water round a foot
    for k in range(9):
        a = 2 * pi * k / 9
        o = V((cos(a), sin(a), 0))
        feather(q, o * .22, o * (.50 if k % 2 else .62) + UP * (.55 if k % 2 else .32), .13, .06, o + UP * .5, 'splash', .1, 1.05, .12, shape=((0, .8), (.35, 1), (.7, .6), (.9, .25)))
    q = fx('Ripple_' + n_, (0, 0, 0))
    torus(q, V((0, 0, .02)), UP, .5, .035, ('splash', Same(.7)), 18, 4, .015)
    torus(q, V((0, 0, .02)), UP, .78, .022, ('splash', Same(.95)), 20, 4, .012)
q = fx('Hit_Splash', (0, 0, 0))                             # burst of the slap: opens forwards
for k in range(13):
    a = 2 * pi * k / 13
    o = V((cos(a), 0, sin(a) * .8))
    feather(q, o * .30 + V((0, .1, 0)), o * (1.25 if k % 2 else .85) + V((0, -.65 if k % 2 else -1.0, 0)), .20, .08, V((0, -1, 0)) + o * .4, 'splash', .1, 1.05, .14, shape=((0, .7), (.3, 1), (.7, .6), (.9, .25)))
q = fx('Hit_Ring', (0, 0, 0))
torus(q, V((0, 0, 0)), F, 1., .06, ('splash', Same(.75)), 20, 4, .03)
q = fx('Water_Arc', (0, 0, 0))                              # trail of the leaf, in the plane of the slap (X = 0), radius 1
for r0, w, v0 in ((1., .085, .9), (.86, .05, .5), (1.10, .035, .7)):
    tube(q, Curve([V((0, -sin(rad(a)) * r0, cos(rad(a)) * r0)) for a in range(-6, 119, 12)], (1, 0, 0), 5), [(i / 12, max(.01, w * .7 * sin(pi * (i / 12) ** 2.2)), max(.01, w * 1.6 * sin(pi * (i / 12) ** 2.2))) for i in range(13)], rows_grad('splash', [v0 * (.3 + .7 * i / 12) for i in range(13)], 6), 6)
result = build(HIDE)