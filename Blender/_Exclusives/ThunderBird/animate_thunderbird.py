"""Animations of the Thunderbird. 1_Thunderbird_Idle, 8 s loop: wings folded, looks left and right, opens the wings and the beak and lets out
the storm (marker Discharge), then folds them again. 2_Thunderbird_Fly, 1.2 s loop: strong wing beats, currents running to the wing tips and a trail of bolts.
3_Thunderbird_Attack, 0.75 s, in the air: 0.15 legs forward, 0.20 wing beat, 0.10 one bolt from each talon (marker TalonBolts), 0.30 back to the flight."""
FPS = 60
KIT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\_Kit\animation_kit.py"
exec(open(KIT, encoding="utf-8").read())
exec(open(KIT.replace('animation_kit', 'motion_kit'), encoding="utf-8").read())
names = lambda *b: sorted(o.name for o in bpy.data.objects if o.name.startswith(b) and o.type == 'MESH')
BODY, SIDES = 'Anim_Corpo', (('L', 1), ('R', -1))
SEGS = ('Root', '01', '02', '03', 'Tip')
WING = [f'Wing_{s}_{j}' for s, _ in SIDES for j in SEGS]
QUILL = {s: names(f'Feather_{s}_') for s, _ in SIDES}
COVER = [f'Coverts_{s}_{k}' for s, _ in SIDES for k in ('01', '02', '03')]
LEGS = [f'{j}_{s}' for s, _ in SIDES for j in ('UpperLeg', 'LowerLeg', 'Ankle', 'Foot')]
TOES = [f'Toe_{s}_{i}' for s, _ in SIDES for i in (1, 2, 3, 4)]
TAIL = names('Tail_Feather_', 'Tail_Tip')
ARC = {s: names(f'Wing_Arc_{s}_') for s, _ in SIDES}
TARC = {s: names(f'Talon_Arc_{s}_') for s, _ in SIDES}
HARC, CARC, DIS, TRAIL, SPARK, RINGS = names('Head_Arc_'), names('Chest_Arc_'), names('Discharge_'), names('Trail_Bolt_'), names('Spark_'), names('Shock_Ring_')
FX = ARC['L'] + ARC['R'] + TARC['L'] + TARC['R'] + HARC + CARC + DIS + TRAIL + SPARK + RINGS + ['Flash', 'Talon_Bolt_L', 'Talon_Bolt_R', 'Talon_Flash_L', 'Talon_Flash_R']
MOVES = [BODY, 'Body', 'Chest', 'Neck', 'Head_Main', 'Beak_Lower', 'Beak_Upper', 'Head_Feathers', 'Tail_Base', 'Tail_Mid', 'Eye_Spark_L', 'Eye_Spark_R'] + TAIL + WING + QUILL['L'] + QUILL['R'] + COVER + LEGS + TOES
SCALED = ['Eyelids'] + FX
clear_animations()
joints(*(MOVES + SCALED))
X = Matrix.Diagonal((-1, 1, 1))
mir = lambda m, d: m if d > 0 else X @ m @ X
SPREAD = (6, 16, 26, 36, 46, 55, 63, 70, 76, 82, 87, 92, 97, 102, 107, 111)       # angles of the flight feathers in the model (see QUILLS there)
CLOSED = (83, 85, 87, 88.5, 90, 91, 92, 92, 91, 90, 89, 88, 88, 87, 86, 85)
PAR = ('Tip',) * 4 + ('03',) * 3 + ('02',) * 5 + ('01',) * 4
PSI = {'Root': 0, '01': 68, '02': -42, '03': 68, 'Tip': 70}     # turn of each part, in the plane of the wing, when it closes
COV = {'01': -18, '02': 4, '03': 40}


def plane(v, n):
    """rotation that takes the wing's feathers (+Y) to v and its blue side (+Z) to n"""
    v = V(v).normalized()
    n = V(n)
    n = (n - v * n.dot(v)).normalized()
    return Matrix((v.cross(n), v, n)).transposed()


SHUT = plane((-.17, .85, -.50), (1, .16, .22))
OPEN = rot(0, -36, 0) @ rot(-64, 0, 0) @ rot(0, 0, 6)


def wing(p, f, M, bend=(0, 0, 0), flut=lambda i, d: 0., out=.30, base=None):
    """f: 1 = closed, 0 = open. M: turn of the whole wing (of the left one); bend: forearm, hand and tip up. base: M is in the world, not in the chest"""
    q0 = base.transposed() if base else ID
    for s, d in SIDES:
        psi = {k: PSI[k] * f for k in SEGS}
        p[f'Wing_{s}_Root'] = (V((d * out * f, 0, -.05 * f)), q0 @ mir(M, d), 1)
        last = 'Root'
        for k, b in zip(SEGS[1:], (0,) + tuple(bend)):
            p[f'Wing_{s}_{k}'] = (V(), mir(rot(0, 0, psi[k] - psi[last]) @ rot(0, -b, 0), d), 1)
            last = k
        for i, n in enumerate(QUILL[s]):
            a = SPREAD[i] + (CLOSED[i] - SPREAD[i]) * f
            p[n] = (V((0, 0, -.018 * f * (i - 8) * .5)), mir(rot(0, 0, a - SPREAD[i] - psi[PAR[i]]) @ rot(flut(i, d), 0, 0), d), 1)
        for k, c in COV.items():
            low = .42 * f if k == '01' else 0                   # the closed coverts go down over the shoulder
            p[f'Coverts_{s}_{k}'] = (mir(rot(0, 0, -psi[k]), d) @ V((d * low, .10 * low, .05 * low)), mir(rot(0, 0, c * f - psi[k]) @ rot(.4 * flut(3, d), 0, 0), d), 1)


def mix(a, b, k):
    return a.to_quaternion().slerp(b.to_quaternion(), k).to_matrix()


def fx(p, ns):
    """these pieces were placed in the world: takes the movement of the body out of them"""
    a, q = p.world(BODY)
    for n in ns:
        l, r, s = p[n]
        p[n] = (q.transposed() @ (AT[n] + l - a) + AT[BODY] - AT[n], q.transposed() @ r, s)


def bolt(p, n, at, d, size, roll=0.):
    """a bolt that starts at a point and goes along d"""
    p[n] = (V(at) - AT[n], V((0, 0, 1)).rotation_difference(V(d).normalized()).to_matrix() @ rot(0, 0, roll), size)


W = lambda s, d, u, v, n=0.: AT[f'Wing_{s}_Root'] + V((d * u, v, n))
LEN = (2.72, 2.86, 2.84, 2.72, 2.56, 2.38, 2.24, 2.14, 2.06, 1.98, 1.90, 1.84, 1.78, 1.68, 1.56, 1.40)


def way(p, s, d, i, side, k=.94):
    """road of a current: shoulder, elbow, wrist and one feather to its tip; side: 1 over the blue, -1 over the white"""
    h = .26 * side
    a = rad(SPREAD[i])
    n = QUILL[s][i]
    r = AT[n]
    t = r + V((d * cos(a), sin(a), 0)) * LEN[i] * k
    P = [p.point(f'Wing_{s}_01', W(s, d, 0, 0, h))]
    if i < 12:
        P.append(p.point(f'Wing_{s}_02', W(s, d, .98, .24, h)))
    if i < 7:
        P.append(p.point(f'Wing_{s}_03', W(s, d, 2.14, -.22, h)))
    return P + [p.point(n, r + V((0, 0, h * .7))), p.point(n, t + V((0, 0, h * .45)))]


def along(P, q):
    L = [0]
    for a, b in zip(P, P[1:]):
        L.append(L[-1] + (b - a).length)
    g = max(0, min(.9999, q)) * L[-1]
    j = next(j for j in range(len(P) - 1) if g <= L[j + 1])
    return P[j].lerp(P[j + 1], (g - L[j]) / max(1e-6, L[j + 1] - L[j]))


def currents(p, t, T, per, size, k=1., pick=(1, 4, 7, 10, 2, 5, 9)):
    """electricity that runs from the shoulders to the tips, over both sides of the wings"""
    for s, d in SIDES:
        for j, n in enumerate(ARC[s]):
            u = t / T * per + j / len(ARC[s]) + (.07 if d < 0 else 0)
            q = u % 1
            i = pick[(j + int(u // 1) % per) % len(pick)]
            P = way(p, s, d, i, 1 if j % 2 else -1)
            a, b = along(P, .02 + .88 * q), along(P, .10 + .90 * q)
            blinkk = .72 + .28 * sin(2 * pi * (7 * q + .3 * j))
            bolt(p, n, a, b - a if (b - a).length > 1e-3 else V((d, 0, 0)), size * k * blinkk * sin(pi * min(1, q * 1.02)) ** .6, 360 * q)


def arcs(p, ns, t, T, per, spots, size, k=1.):
    """small bolts that flash over a part of the body. spots: [(piece, rest point, direction)]"""
    for j, n in enumerate(ns):
        u = t / T * per + j / len(ns)
        q, e = u % 1, spots[(j + int(u // 1) % per) % len(spots)]
        on = pulse(q, 0, .06, .30, .42) * (.75 + .25 * sin(2 * pi * 6 * q))
        bolt(p, n, p.point(e[0], e[1]), p.world(e[0])[1] @ V(e[2]), size * k * on, 50 * int(q * 12))


HEAD = [('Head_Main', V((s * .50, -.80, 4.45)), (s * .8, .3 * k, .6)) for s, k in ((1, 1), (-1, 1), (1, -1), (-1, -1))]
CHEST = [('Chest', V((s * .62, -1.20, z)), (s * .8, -.3, e)) for s, z, e in ((1, 3.1, .5), (-1, 2.8, -.3), (1, 2.6, -.5), (-1, 3.2, .6))]


def legs(p):
    for s, d in SIDES:
        limb(p, 'UpperLeg_' + s, 'LowerLeg_' + s, 'Ankle_' + s, AT['Ankle_' + s], ID, (0, -1, 0), .85)


def tail(p, x, fan, f):
    p.add('Tail_Base', x, 0, 0)
    p.add('Tail_Mid', .7 * x, 0, 0)
    for n in TAIL:
        i = int(n[-1]) if n[-1].isdigit() else 0
        a = 11 * ((i + 1) // 2) * (1 if i % 2 else -1)
        p.add(n, f(i), 0, fan * a / 11)


TI, DISC = 8., 4.45


def idle0(t):
    p = Pose()
    w = 2 * pi / TI
    br = sin(3 * w * t)
    o = track(t, (0, 0), (2.95, 0), (4.10, 1), (5.45, 1), (6.75, 0), (TI, 0))
    late = lambda q: track(t - q, (0, 0), (2.95, 0), (4.10, 1), (5.45, 1), (6.75, 0), (TI, 0)) if t < TI - .6 else 0
    k = pulse(t, DISC - .06, DISC + .04, 5.2, 5.6)
    sh = k * sin(58 * t)
    p.add(BODY, 0, 0, 0, (0, .05 * o, .010 * br - .05 * pulse(t, 2.6, 2.95, 3.1, 3.5) - .05 * pulse(t, 6.2, 6.7, 6.8, 7.2)))
    p.add('Body', -3 * o, 0, 0)
    p.add('Chest', -6 * o - .8 * br, 0, .5 * sh)
    yaw = track(t, (0, 0), (.3, 0), (.95, 40), (1.45, 38), (2.15, -40), (2.65, -37), (3.15, 0), (TI, 0))
    nod = track(t, (0, 0), (.95, -4), (1.4, 5), (2.1, -4), (2.6, 4), (3.2, 0), (4.0, 7), (DISC + .05, -10), (5.2, -8), (5.9, 2), (6.8, 0), (TI, 0))
    p.add('Neck', .4 * nod + 3 * o + .6 * br, 0, .38 * yaw)
    p.add('Head_Main', .7 * nod + 4 * o + .8 * sh, -.12 * yaw, .62 * yaw)
    beak = track(t, (0, 0), (3.7, 0), (DISC - .02, 1), (5.15, .9), (5.6, 0), (TI, 0))
    p.add('Beak_Lower', 27 * beak + .8 * sh, 0, 0)
    p.add('Beak_Upper', -7 * beak, 0, 0)
    p.add('Head_Feathers', -7 * o + 1.5 * sin(3 * w * t - 1) + 1.5 * sh, 0, 0)
    blink(p, 'Eyelids', t, (.62, 1.78, 6.4), .12)
    for s, d in SIDES:
        p.add('Eye_Spark_' + s, 7 * sin(5 * w * t + d), 0, d * (5 * sin(4 * w * t) + 14 * o))
    settle = 5 * (late(0) - late(.18))
    f = 1 - ease(.36, 1, o)                                     # first the whole wing goes up, then it opens
    M = rot(0, -29 * sin(pi * o ** .6), 0) @ mix(SHUT, OPEN, ease(0, .70, o))
    wing(p, f + .012 * br * f, M @ rot(0, 1.2 * br * f, 0), (5 * o - 9 * settle, 5 * o - 10 * settle, 4 * o - 12 * settle), lambda i, d: 1.2 * sin(3 * w * t - .35 * i) * (.3 + o) + 2.2 * k * sin(50 * t - .9 * i) - 2 * settle, .22)
    legs(p)
    tail(p, 1.6 * sin(2 * w * t) + 5 * o, 3.5 * o, lambda i: 1.2 * sin(3 * w * t - .5 * i))
    return p


def idle(t):
    p = idle0(t)
    hide(p, FX)
    o = track(t, (0, 0), (2.95, 0), (4.10, 1), (5.45, 1), (6.75, 0), (TI, 0))
    calm = .55 * pulse(t, .5, 1.2, 2.6, 3.0) + 1. * pulse(t, 2.8, 3.8, 5.8, 7.2)
    currents(p, t, TI, 6, 1.35, pulse(t, 2.9, 3.7, 5.7, 6.8))
    arcs(p, HARC, t, TI, 9, HEAD, 1., calm)
    arcs(p, CARC, t, TI, 8, CHEST, 1., calm)
    for s, d in SIDES:
        F0 = AT['Foot_' + s]
        arcs(p, TARC[s], t, TI, 7, [('Foot_' + s, F0 + V((d * .18, -.3, .02)), (d * .9, -.3, .5)), ('Foot_' + s, F0 + V((-d * .16, -.2, .04)), (-d * .7, -.6, .5)), ('Foot_' + s, F0 + V((0, .2, .1)), (d * .3, .8, .6))], .7, .25 + .75 * pulse(t, 3.6, 4.2, 5.5, 6.5) if 0 < t < TI else 0)
        for n in TARC[s]:
            p.size(n, p[n][2] * pulse(t, .1, .5, 7.4, 7.9))
    B = p.world('Body')[0] + V((0, 0, .3))                      # the storm: bolts that leave the wings, the head, the chest and the body
    src = []
    for s, d in SIDES:
        src += [(way(p, s, d, 1, -1)[-1], (d * .9, -.25, .8)), (way(p, s, d, 5, -1)[-1], (d * 1, -.3, -.25)), (p.point(f'Wing_{s}_03', W(s, d, 2.2, -.2, .1)), (d * .35, -.35, 1)), (p.point(f'Wing_{s}_02', W(s, d, 1.6, .6, -.1)), (d * .6, -.8, -.35)),
                (p.point('Chest', V((d * .55, -1.25, 2.9))), (d * .7, -1, -.1)), (p.point('Body', V((d * .7, .1, 1.9))), (d * 1, .2, -.55)), (p.point('Head_Main', V((d * .3, -.8, 4.8))), (d * .45, -.2, 1))]
    for j, n in enumerate(DIS):
        a, d = src[(j * 5) % len(src)]
        g = 0
        for t0 in (DISC + .035 * (j % 4), DISC + .30 + .04 * (j % 5), DISC + .58 + .03 * (j % 3)):
            g = max(g, pulse(t, t0, t0 + .035, t0 + .13, t0 + .24))
        e = (.78 + .22 * sin(95 * t + j)) * g
        bolt(p, n, a, d, V((e, e, e * (1.05 + .3 * ease(DISC, DISC + .7, t)))), 137 * int((t - DISC) * 14) + 40 * j)
    c = p.point('Chest', V((0, -1.35, 3.0)))
    p['Flash'] = (c - AT['Flash'], rot(0, 160 * (t - DISC), 0), 1.35 * max(pulse(t, DISC - .03, DISC + .03, DISC + .05, DISC + .16), .7 * pulse(t, DISC + .30, DISC + .34, DISC + .36, DISC + .45)))
    for j, n in enumerate(RINGS):
        x = (t - DISC - .16 * j) / .62
        p[n] = (B - AT[n], rot(0, (14, -20)[j], 50 * x), (1 + 3.4 * ease(0, 1, x) ** .8 * x ** .2) * (1 - ease(.72, 1, x)) if 0 < x < 1 else 0)
    burst(p, SPARK[:20], t, DISC, B, lambda j, r: V((r.uniform(-1, 1), r.uniform(-.8, .5), r.uniform(-.1, .9))).normalized() * r.uniform(7, 15), .95, 1.5, 5, 0., 3., align=False)
    for j, n in enumerate(SPARK[20:]):                          # a few stay on the feathers until the wings close
        t0 = 4.9 + .16 * j
        q = (t - t0) / .9
        s, d = SIDES[j % 2]
        a = way(p, s, d, (2, 5, 8, 11, 13)[j % 5], -1)
        p[n] = (along(a, .35 + .5 * (j % 4) / 4) + V((0, -.15, .35 * q)) - AT[n], rot(0, 90 * q, 0), 1.1 * sin(pi * q) if 0 < q < 1 else 0)
    fx(p, FX)
    return p


TF, ALT = 1.2, 1.15


def beat(b):
    """one wing beat: lift of the wing, bend of forearm, hand and tip, twist, how closed it is"""
    e = b + .34 * sin(b)                                        # quicker on the way down
    return [10 + 37 * cos(e), 2 + 15 * cos(e - .75), 1 + 15 * cos(e - 1.25), 11 * cos(e - 1.7), -20 - 15 * sin(e), .13 * (.5 - .5 * sin(e - .2))]


def flap(p, q, b, k=1.):
    a, b2, b3, b4, tw, f = q
    wing(p, f, rot(0, -a, 0) @ rot(tw, 0, 0) @ rot(0, 0, 4), (b2, b3, b4), lambda i, d: k * (2.5 + .28 * (12 - i)) * sin(b - 1.2 - .16 * i), .1, p.world('Chest')[1])


def fly0(t):
    p = Pose()
    b = 2 * pi * t / TF
    lift = -sin(b - .55)
    p.add(BODY, 24 + 2.5 * cos(b - 1.0), 0, 0, (0, 0, ALT + .17 * lift))
    p.add('Body', 3, 0, 0)
    p.add('Chest', -3 + 2.5 * cos(b - 1.2), 0, 0)
    p.add('Neck', -8 - 2.5 * cos(b - 1.1), 0, 0)
    p.add('Head_Main', -13 - 2.3 * cos(b - 1.1), 0, 0)
    p.add('Beak_Lower', 9 + 2 * sin(b), 0, 0)
    p.add('Head_Feathers', 8 + 4 * sin(b - 1.4), 0, 0)
    for s, d in SIDES:
        p.add('Eye_Spark_' + s, 10 + 6 * sin(2 * b + d), 0, -d * 14)
        q = 3 * sin(b - 1.2 + .3 * d)
        for n, x in (('UpperLeg_', 14), ('LowerLeg_', 24), ('Ankle_', 12), ('Foot_', 22)):
            p.add(n + s, x + q, 0, 0)
        for i in (1, 2, 3, 4):
            p.add(f'Toe_{s}_{i}', (22 if i < 4 else -30) + 3 * sin(b - 2), 0, 0)
    flap(p, beat(b), b)
    tail(p, -1 + 6 * sin(b - 1.3), 2.5 + 2.2 * sin(b - .8), lambda i: 2.2 * sin(b - 1.8 - .3 * i))
    p.size('Eyelids', 0)
    return p


def trail(p, t, T, k=1.):
    """short bolts and sparks that stay behind and fade"""
    src = [('Tail_Tip', V((0, 2.4, .8))), ('Feather_L_02', None), ('Feather_R_02', None), ('Body', V((.4, .8, 1.9))), ('Body', V((-.4, .8, 1.9))), ('Feather_L_08', None), ('Feather_R_08', None)]

    def at(j):
        n, a = src[j % 7]
        if a is None:
            s, d = n[8], 1 if n[8] == 'L' else -1
            i = int(n[-2:]) - 1
            g = rad(SPREAD[i])
            a = AT[n] + V((d * cos(g), sin(g), 0)) * LEN[i] * .95
        return lambda q: fly0(q % TF).point(n, a)
    for j, n in enumerate(TRAIL):
        stream(p, [n], (t - j * T / 10) % T, T, lambda q, j=j: at(j)(q + j * T / 10), (0, 5.2, -.1), .55, 1.1 * k, 30 + j, (.5, .8, .5), 0, .10, align=True)
        l, r, s = p[n]
        p[n] = (l, r, s * (.7 + .3 * sin(2 * pi * 9 * t / T + j)) if not hasattr(s, '__len__') else s)
    for j, n in enumerate(SPARK):
        stream(p, [n], (t - j * T / 30) % T, T, lambda q, j=j: at(j)(q + j * T / 30), (0, 5.0, 0), .75, 1.15 * k, 60 + j, (.9, .9, .8), .8, .12, spin=200)


def fly(t):
    p = fly0(t)
    hide(p, FX)
    currents(p, t, TF, 2, 1.45)
    arcs(p, HARC[:2], t, TF, 2, HEAD, .8)
    arcs(p, CARC[:2], t, TF, 2, CHEST, .8)
    trail(p, t, TF)
    fx(p, FX)
    return p


TA, HIT = .75, .35


def attack0(t):
    p = fly0(0)
    tr = lambda a, h, b=None: track(t, (0, 0), (.15, a), (HIT, h), (.45, h if b is None else b), (TA, 0))
    p.add(BODY, tr(9, -34, -31), 0, 0, (0, tr(.15, -.50, -.42), tr(-.08, .28, .24)))
    p.add('Chest', tr(4, 4), 0, 0)
    p.add('Neck', tr(-6, 16, 14), 0, 0)
    p.add('Head_Main', tr(-6, 14, 13), 0, 0)
    p.add('Beak_Lower', tr(4, 20, 16), 0, 0)
    p.add('Head_Feathers', tr(8, -12, -4), 0, 0)
    for s, d in SIDES:
        p.add('UpperLeg_' + s, tr(-38, -64, -60), 0, d * tr(3, 8))
        p.add('LowerLeg_' + s, tr(-6, -26, -24), 0, 0)
        p.add('Ankle_' + s, tr(-6, 2, 4), 0, 0)
        p.add('Foot_' + s, tr(-14, 12, 14), 0, 0)
        for i in (1, 2, 3, 4):
            p.add(f'Toe_{s}_{i}', tr(-34, -48, -40) * (1 if i < 4 else -1), 0, 0)
    q0 = beat(0)
    up, dn = [62, 14, 10, 2, -14, .02], [-26, -8, 8, 12, -48, 0]
    q = [track(t, (0, a), (.15, b), (HIT + .02 * min(i, 3), c), (.47, c), (TA, a)) for i, (a, b, c) in enumerate(zip(q0, up, dn))]
    b = 2 * pi * t / TA
    flap(p, q, 0)
    for s, d in SIDES:
        for i, n in enumerate(QUILL[s]):
            p.turn(n, mir(rot(.55 * (12 - .5 * i) * pulse(t, .16, .26, .32, .50), 0, 0), d))
    tail(p, tr(-4, 26, 20), tr(-1, 4, 3), lambda i: 0)
    return p


def attack(t):
    p = attack0(t)
    f = fly(0)
    hide(p, FX)
    currents(p, 0, TF, 2, 1.45)
    e = 1 - pulse(t, 0, .10, .65, TA) * .55
    for n in ARC['L'] + ARC['R']:                               # the currents of the flight go on
        p.size(n, p[n][2] * e * (.8 + .2 * cos(60 * t) if 0 < t < TA else 1))
    for s, d in SIDES:
        tip = p.point('Foot_' + s, AT['Foot_' + s] + V((0, -.42, -.02)))
        g = ease(.02, HIT - .05, t) * (1 - ease(.50, .70, t))
        for j, n in enumerate(TARC[s]):
            a = 2.1 * j + 14 * t
            on = .7 + .3 * sin(80 * t + 2 * j)
            bolt(p, n, tip + V((cos(a), 0, sin(a))) * .20, V((cos(a + 1.2), -.35, sin(a + 1.2))), 1.15 * g * on, 90 * int(t * 25))
        at = attack0(HIT).point('Foot_' + s, AT['Foot_' + s] + V((0, -.42, -.02)))
        k = t - HIT
        go = V((d * .07, -1, -.16)).normalized()
        L = ease(-.02, .05, k)
        w = (.85 + .15 * sin(110 * t)) * (1 - ease(.16, .27, k))
        bolt(p, 'Talon_Bolt_' + s, (tip if k < .10 else at) + go * 15 * max(0, k - .10), go, V((1.15 * w, 1.15 * w, 1.25 * L * (w > 0))) if L > 0 and w > .01 else 0, 120 * int(max(0, k) * 24))
        p['Talon_Flash_' + s] = (tip + V((0, -.08, 0)) - AT['Talon_Flash_' + s], rot(0, 300 * k, 0), 1.0 * pulse(k, -.03, .015, .05, .14) + .5 * pulse(t, .05, .2, .3, .36))
        burst(p, SPARK[:14] if d > 0 else SPARK[14:28], t, HIT, at, lambda j, r, d=d: (d * r.uniform(-1.5, 3), -r.uniform(7, 24), r.uniform(-4, 3)), .34, 1.3, 7 + d, 0, 3., align=False)
    fx(p, FX)
    base = ease(0, .10, TA - t) if t > TA / 2 else ease(0, .10, t)
    for n in TRAIL + HARC + CARC + SPARK[28:]:
        l, r, s = f[n]
        p[n] = (l, r, s * (1 - base))
    if t in (0, TA):
        for n in FX:
            p[n] = f[n]
    return p


result = make_actions('Thunderbird', [('1_Thunderbird_Idle', idle, TI, True), ('2_Thunderbird_Fly', fly, TF, True), ('3_Thunderbird_Attack', attack, TA, False)], MOVES, SCALED)
result['seam attack to flight'] = (seam(fly(0), attack(0), MOVES), seam(fly(0), attack(TA), MOVES))
for a, k in (('1_Thunderbird_Idle', (('WingsOpen', 4.1), ('Discharge', DISC), ('DischargeEnd', 5.2))), ('2_Thunderbird_Fly', (('DownBeat', .15),)), ('3_Thunderbird_Attack', (('TalonBolts', HIT), ('BoltsAway', .45)))):
    for n, x in k:
        bpy.data.actions[a].pose_markers.new(n).frame = int(round(x * FPS)) + 1
result['low'] = {a: ground(names('Talon_L', 'Talon_R', 'Toe_', 'Feather_'), a, 8) for a in ('1_Thunderbird_Idle', '2_Thunderbird_Fly', '3_Thunderbird_Attack')}
usar('1_Thunderbird_Idle')
