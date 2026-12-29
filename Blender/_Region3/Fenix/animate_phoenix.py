"""Animations of the Phoenix. 1_Phoenix_Idle, 4.8 s loop: folded wings, looks to both sides, breathes fire.
2_Phoenix_Fly, 1.6 s loop: two wing beats, plumes streaming, trail of fire. 3_Phoenix_Attack, 0.75 s: a burst that stays in front of the beak."""
FPS = 60
KIT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\_Kit\animation_kit.py"
exec(open(KIT, encoding="utf-8").read())
exec(open(KIT.replace('animation_kit', 'motion_kit'), encoding="utf-8").read())
BODY, SIDES = 'Anim_Corpo', (('Right', -1), ('Left', 1))
WING = [f'Wing_{s}_{j}' for s, _ in SIDES for j in ('Arm', 'Forearm', 'Hand', 'Hand_Low')]
LEGS = {s: [f'{s}_{j}' for j in ('Thigh', 'Shank', 'Tarsus', 'Foot')] for s, _ in SIDES}
TAIL = [[f'Tail_Plume_0{i}_{j}' for j in ('Base', 'Middle', 'Tip')] for i in (1, 2, 3)]
BREATH, EMBER, TRAIL = ([f'{n}_{i:02}' for i in range(1, m + 1)] for n, m in (('Breath', 8), ('Ember', 14), ('Trail', 12)))
MOVES = [BODY, 'Torso', 'Neck', 'Head', 'Flame_Crest', 'Beak_Upper', 'Beak_Lower'] + WING + sum(LEGS.values(), []) + sum(TAIL, [])
BURST = ['Burst_Core', 'Burst_Outer']
FLICK = ['Body_Flames', 'White_Belly_Feathers', 'Fire_Breath']
SCALED = ['Eyelids'] + FLICK + BREATH + EMBER + TRAIL + BURST
clear_animations()
joints(*(MOVES + SCALED))
BEAK = V((0, -2.52, 4.17))
PLANE = {s: V((.55 * k, -1, 0)).normalized() for s, k in SIDES}


def fold(p, f):
    """1 = wings closed against the body, 0 = as modelled"""
    for s, k in SIDES:
        n = PLANE[s]
        for j, a in (('Arm', -72), ('Forearm', 118), ('Hand', -124), ('Hand_Low', -62)):
            p.turn(f'Wing_{s}_{j}', turn(n, k * a * f))
        p.turn(f'Wing_{s}_Arm', rot(0, k * -8 * f, 0) @ rot(0, 0, k * 57 * f), (k * .10 * f, 0, .05 * f))


def stand(p):
    for s, k in SIDES:
        limb(p, *LEGS[s][:3], AT[LEGS[s][2]], ID)


def burn(p, t, T, k=1.):
    """the feathers of the body flicker"""
    w = 2 * pi / T
    p.size('Body_Flames', 1 + k * (.012 * sin(5 * w * t) + .010 * sin(8 * w * t + 1)))
    p.size('White_Belly_Feathers', 1 + k * .012 * sin(6 * w * t + 2))


TI = 4.8
WI = 2 * pi / TI


def idle0(t):
    p = Pose()
    br = sin(2 * WI * t)
    p.add(BODY, .8 * br, 0, 1.5 * sin(WI * t), (0, 0, .035 * br))
    yaw = track(t, (0, 0), (.3, 0), (1.0, 30), (1.8, 28), (2.6, -28), (3.6, -30), (4.4, 0), (TI, 0))
    nod = track(t, (0, 0), (1.0, -5), (1.6, 3), (2.7, 3), (3.4, -5), (4.4, 0), (TI, 0))
    p.add('Neck', nod * .5 + 1.2 * sin(2 * WI * t - .6), 0, yaw * .35)
    p.add('Head', nod + 1.0 * sin(2 * WI * t - 1), -yaw * .18, yaw * .75)
    p.add('Flame_Crest', 3 * sin(3 * WI * t) + 2 * sin(5 * WI * t), 0, 3 * sin(4 * WI * t))
    o = 4 + 2.5 * sin(4 * WI * t)
    p.add('Beak_Lower', o)
    fold(p, 1)
    for s, k in SIDES:
        p.add(f'Wing_{s}_Arm', 0, -k * (1.6 + 1.6 * sin(2 * WI * t - .5)), 0)
        p.turn(f'Wing_{s}_Hand', turn(PLANE[s], k * 1.6 * sin(3 * WI * t + k)))
        p.turn(f'Wing_{s}_Hand_Low', turn(PLANE[s], k * 1.8 * sin(3 * WI * t + 1 + k)))
    for i, c in enumerate(TAIL):
        p.add(c[0], 8 if i == 0 else 0)
        wave(p, c, t / TI, 3.0, (2, 1, 3)[i], .8, 'z', i * 2.1, .5)
        wave(p, c, t / TI, 2.0, (1, 2, 2)[i], .8, 'x', i * 1.3, .5)
    stand(p)
    return p


def idle(t):
    p = idle0(t)
    blink(p, 'Eyelids', t, (.85, 2.3, 2.52, 4.1))
    burn(p, t, TI)
    p.size('Fire_Breath', .62 + .16 * sin(3 * WI * t) + .08 * sin(7 * WI * t))
    stream(p, BREATH, t, TI, lambda q: idle0(q).point('Head', BEAK), (0, -.75, .55), 1.35, 1.15, 3, (.15, .15, .15), -.3, per=2)
    stream(p, EMBER, t, TI, lambda q: V((0, .5, 2.6)), lambda j: (1.1 * cos(j * 2.4), .9 * sin(j * 2.4), .8), 1.9, 1.0, 5, (.3, .3, .3), -.4, align=True)
    hide(p, TRAIL + BURST)
    return p


TF = 1.6


def fly0(t):
    p = Pose()
    w, b = 2 * pi * t / TF, 4 * pi * t / TF
    up = lambda lag: cos(b - lag + .35 * sin(b - lag))          # quick on the way down
    p.add(BODY, 14 + 2.5 * cos(b - 1.1), 2.5 * sin(w), 1.5 * sin(w + 1), (.10 * sin(w), 0, 2.6 - .30 * sin(b - .5)))
    p.add('Neck', 6 - 2.5 * cos(b - 1.5), 0, 0)
    p.add('Head', -17 - 2.5 * cos(b - 1.9), -2 * sin(w), 4 * sin(w + 2))
    p.add('Flame_Crest', -14 + 4 * sin(2 * b), 0, 4 * sin(b + 1))
    p.add('Beak_Lower', 8 + 3 * sin(2 * w))
    for s, k in SIDES:
        p.add(f'Wing_{s}_Arm', 50 + 12 * sin(b - .1), -k * (-22 + 40 * up(0)), -k * 7 * sin(b))
        p.add(f'Wing_{s}_Forearm', 6 * sin(b - .7), -k * (-8 + 18 * up(.75)), 0)
        p.add(f'Wing_{s}_Hand', 8 * sin(b - 1.1), -k * (-6 + 20 * up(1.25)), 0)
        p.add(f'Wing_{s}_Hand_Low', 8 * sin(b - 1.0), -k * (-4 + 13 * up(1.1)), 0)
        q = 3 * sin(b - 1 + k)
        for j, x in zip(LEGS[s], (26, 38, 14, 52)):
            p.add(j, x + q, 0, 0)
    for i, c in enumerate(TAIL):
        for n in c:
            p.add(n, -4, 0, (4, 0, -4)[i] * .5)
        wave(p, c, t / TF, 6.5, 2, .9, 'x', -.8 - i * .55, .35)
        wave(p, c, t / TF, 5.0, 1, .8, 'z', i * 2.1, .4)
    return p


def fly(t):
    p = fly0(t)
    p.size('Eyelids', 0)
    burn(p, t, TF, 1.6)
    p.size('Fire_Breath', .85 + .15 * sin(8 * pi * t / TF))
    stream(p, BREATH, t, TF, lambda q: fly0(q).point('Head', BEAK), (0, 2.2, .7), .55, 1.2, 3, (.3, .3, .3), -.5)
    src = [('Tail_Plume_01_Tip', (-1.1, 7.0, 1.4)), ('Tail_Plume_02_Tip', (0, 8.4, 2.7)), ('Tail_Plume_03_Tip', (1.4, 7.0, 3.1)), ('Wing_Left_Hand_Low', (4.0, 1.5, 3.8)), ('Tail_Plume_02_Middle', (0, 5.5, 2.6)), ('Wing_Right_Hand_Low', (-4.0, 1.5, 3.8))]
    for j, n in enumerate(TRAIL):
        a, b = src[j % 6]
        stream(p, [n], (t - j * TF / 12) % TF, TF, lambda q: fly0((q + j * TF / 12) % TF).point(a, b), (0, 6.5, 0), .62, 1.5 if j % 6 not in (3, 5) else 1.0, 10 + j, (.5, .8, .5), per=2, align=-1)
    for j, n in enumerate(EMBER):
        a, b = src[(j * 5 + 1) % 6]
        stream(p, [n], (t - j * TF / 14) % TF, TF, lambda q: fly0((q + j * TF / 14) % TF).point(a, b), (0, 5.0, .6), .75, 1.3, 40 + j, (1.2, 1.0, 1.2), 2., per=2, align=True)
    hide(p, BURST)
    return p


TA = .75


def attack0(t):
    p = blend(IDLE, Pose(), 0, MOVES)
    e = pulse(t, 0, .10, .55, TA)
    lean = track(t, (0, 0), (.13, -9), (.27, 13), (.44, 11), (TA, 0))
    p.add(BODY, lean, 0, 0, (0, track(t, (0, 0), (.13, .20), (.27, -.42), (.44, -.34), (TA, 0)), track(t, (0, 0), (.13, .02), (.27, -.10), (TA, 0))))
    p.add('Neck', track(t, (0, 0), (.13, -22), (.27, 16), (.44, 12), (TA, 0)))
    p.add('Head', track(t, (0, 0), (.13, 10), (.27, -24), (.44, -20), (TA, 0)))
    p.add('Flame_Crest', track(t, (0, 0), (.14, 12), (.30, -22), (.5, -6), (TA, 0)))
    p.add('Beak_Lower', track(t, (0, 0), (.14, 8), (.24, 40), (.46, 36), (.64, 0), (TA, 0)))
    p.add('Beak_Upper', track(t, (0, 0), (.14, 0), (.24, -12), (.46, -10), (.64, 0), (TA, 0)))
    o = track(t, (0, 0), (.14, .10), (.30, .34), (.46, .28), (TA, 0))
    for s, k in SIDES:
        for j, a in (('Arm', -72), ('Forearm', 118), ('Hand', -124), ('Hand_Low', -62)):
            p[f'Wing_{s}_{j}'] = (p[f'Wing_{s}_{j}'][0], p[f'Wing_{s}_{j}'][1] @ turn(PLANE[s], -k * a * o), 1)
        p.add(f'Wing_{s}_Arm', 0, -k * 26 * o, -k * 60 * o)
    for i, c in enumerate(TAIL):
        for j, n in enumerate(c):
            p.add(n, track(t - .03 * j - .015 * i, (0, 0), (.14, 5), (.30, -8 - 2 * i), (.48, 4), (.64, 0)), 0, 0)
    stand(p)
    return p


def attack(t):
    p = attack0(t)
    hide(p, EMBER + TRAIL + BREATH)
    p.size('Eyelids', 0)
    k = pulse(t, .16, .30, .42, .70)
    for n in ('Body_Flames', 'White_Belly_Feathers'):
        s = IDLE[n][2]
        p.size(n, s + .05 * k)
    p.size('Fire_Breath', IDLE['Fire_Breath'][2] * (1 - pulse(t, .08, .16, .52, .74)))
    a, q = p.world('Head')
    m = a + q @ (BEAK - AT['Head'])
    f = q @ V((0, -1, 0))
    r = V((0, -1, 0)).rotation_difference(f).to_matrix()
    c = track(t, (.20, 0), (.30, 1.55), (.40, 1.9), (.56, 0))
    p['Burst_Core'] = (m + f * .75 - AT['Burst_Core'], r @ rot(0, 220 * t, 0), c)
    c = track(t, (.23, 0), (.34, 1.7), (.45, 2.35), (.60, 0))
    p['Burst_Outer'] = (m + f * 1.0 - AT['Burst_Outer'], r @ rot(0, -160 * t, 0), c)
    burst(p, EMBER, t, .25, m + f * .9, lambda j, z: r @ V((z.uniform(-7, 7), z.uniform(-7, 0), z.uniform(-5, 8))), .42, 1.7, 4, 5, 5)
    burst(p, BREATH, t, .36, m + f * .9, lambda j, z: V((z.uniform(-3, 3), z.uniform(-3, 0), z.uniform(1, 4))), .34, 1.9, 5, 0, 5, False)
    return p


IDLE = idle(0)
result = make_actions('Fenix', [('1_Phoenix_Idle', idle, TI, True), ('2_Phoenix_Fly', fly, TF, True), ('3_Phoenix_Attack', attack, TA, False)], MOVES, SCALED)
FEET = ['Left_Foot', 'Right_Foot']
result['ground'] = [ground(FEET, '1_Phoenix_Idle', 12), ground(FEET, '3_Phoenix_Attack', 4), ground([c[2] for c in TAIL] + [c[1] for c in TAIL], '1_Phoenix_Idle', 12)]
usar('1_Phoenix_Idle')
