"""Animations of the Fire Dragon. 1_Fire_Dragon_Idle, 4.8 s loop: folded wings, looks to both sides.
2_Fire_Dragon_Fly, 1.6 s loop: two wing beats. 3_Fire_Dragon_Attack, 0.75 s: both front claws strike down together."""
FPS = 60
KIT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\_Kit\animation_kit.py"
exec(open(KIT, encoding="utf-8").read())
exec(open(KIT.replace('animation_kit', 'motion_kit'), encoding="utf-8").read())
BODY, SIDES = 'Anim_Corpo', (('Right', -1), ('Left', 1))
LEGS = {(n, s): [f'{n}_{s}_{j}' for j in ('Upper', 'Lower', 'Foot')] for n in ('Front', 'Rear') for s, _ in SIDES}
WING = [f'Wing_{s}_{j}' for s, _ in SIDES for j in ('Arm', 'Finger_1', 'Finger_2', 'Finger_3')]
TAIL = [f'Tail_{i}' for i in range(1, 6)]
EMBER = [f'Ember_{i:02}' for i in range(1, 11)]
SLASH = ['Claw_Slash_Right', 'Claw_Slash_Left']
MOVES = [BODY, 'Torso', 'Neck_Base', 'Neck_Upper', 'Head', 'Jaw'] + sum(LEGS.values(), []) + WING + TAIL
SCALED = ['Eyelids', 'Tail_Flame'] + EMBER + SLASH
clear_animations()
joints(*(MOVES + SCALED))
K = .02
PT = lambda s, q: V((s * q[0] * K, (q[1] - 680) * K, (932 - q[2]) * K))
FAN = {s: ((PT(k, (200, 896, 724)) - PT(k, (108, 630, 684))).cross(PT(k, (126, 758, 812)) - PT(k, (108, 630, 684)))).normalized() for s, k in SIDES}
FLAME = V((0, 6.6, 2.3))


def fold(p, f):
    """1 = the wing closes like a fan and rests against the flank"""
    for s, k in SIDES:
        for j, a in ((1, 34), (2, 17), (3, 2)):
            p.turn(f'Wing_{s}_Finger_{j}', turn(FAN[s], a * f))
        p.turn(f'Wing_{s}_Arm', rot(0, 0, k * 13 * f) @ rot(0, -k * 26 * f, 0) @ rot(-20 * f), (0, .1 * f, .02 * f))


def stand(p, off=None):
    for key, l in LEGS.items():
        limb(p, *l, AT[l[2]] + (off or {}).get(key, V()), ID)


TI = 4.8
WI = 2 * pi / TI


def idle0(t):
    p = Pose()
    br = sin(2 * WI * t)
    p.add(BODY, .5 * br, .8 * sin(WI * t), .8 * sin(WI * t), (.05 * sin(WI * t), 0, -.04 + .05 * br))
    yaw = track(t, (0, 0), (.3, 0), (1.05, 30), (1.8, 28), (2.65, -28), (3.6, -30), (4.4, 0), (TI, 0))
    nod = track(t, (0, 0), (1.0, 5), (1.7, -4), (2.7, 4), (3.5, -3), (4.4, 0), (TI, 0))
    p.add('Neck_Base', nod * .3 + 1.2 * br, 0, yaw * .28)
    p.add('Neck_Upper', nod * .4 + 1.0 * sin(2 * WI * t - .6), 0, yaw * .32)
    p.add('Head', nod * .5, -yaw * .15, yaw * .42)
    p.add('Jaw', -7 + 3.5 * sin(2 * WI * t - .4))
    fold(p, 1)
    for s, k in SIDES:
        q = sin(2 * WI * t - .5)
        p.add(f'Wing_{s}_Arm', 0, -k * (2.6 + 2.6 * q), 0)
        for j in (1, 2, 3):
            p.turn(f'Wing_{s}_Finger_{j}', turn(FAN[s], -(1.2 + 1.2 * sin(2 * WI * t - .9)) * (4 - j) * .5))
    wave(p, TAIL, t / TI, 5.5, 1, .55, 'z', 0, .2)
    wave(p, TAIL, t / TI, 1.6, 2, .6, 'x', .5, .1)
    lift = lambda a, h: h * sin(pi * ease(a, a + .45, t))
    stand(p, {('Front', 'Left'): V((0, 0, lift(2.0, .14))), ('Rear', 'Right'): V((0, 0, lift(3.7, .10)))})
    return p


def flame(p, t, T, k=1.):
    w = 2 * pi / T
    a = 1 + k * (.08 * sin(4 * w * t) + .05 * sin(7 * w * t + 1))
    p.size('Tail_Flame', V((a, 1 + k * .12 * sin(5 * w * t + 2), a)))


def idle(t):
    p = idle0(t)
    blink(p, 'Eyelids', t, (.75, 2.25, 2.48, 4.0))
    flame(p, t, TI)
    stream(p, EMBER, t, TI, lambda q: idle0(q).point('Tail_5', FLAME), (0, .5, 1.3), 1.4, 1.0, 3, (.4, .4, .3), -.3, align=True)
    hide(p, SLASH)
    return p


TF = 1.6


def fly0(t):
    p = Pose()
    w, b = 2 * pi * t / TF, 4 * pi * t / TF
    up = lambda lag: cos(b - lag + .35 * sin(b - lag))
    p.add(BODY, 9 + 2.5 * cos(b - 1.1), 2.2 * sin(w), 1.2 * sin(w + 1), (.10 * sin(w), 0, 2.2 - .32 * sin(b - .5)))
    p.add('Neck_Base', -4 - 1.8 * cos(b - 1.5))
    p.add('Neck_Upper', -3 - 1.8 * cos(b - 1.8), 0, 2 * sin(w))
    p.add('Head', 1 - 1.6 * cos(b - 2.1), -2 * sin(w), 3 * sin(w + 1))
    p.add('Jaw', -7 + 3 * sin(b))
    for s, k in SIDES:                                      # the wing opens outwards and beats round the shoulder
        p.add(f'Wing_{s}_Arm', 14 + 9 * sin(b - .2), -k * (-4 + 34 * up(0)), -k * (34 + 6 * sin(b)))
        for j, (a, l) in enumerate(((13, .9), (11, 1.05), (8, 1.2)), 1):
            p.turn(f'Wing_{s}_Finger_{j}', turn(FAN[s], (-4 + 5 * sin(b - .8)) * (3 - j) * .5) @ rot(0, -k * a * up(l), 0))
    for (n, s), l in LEGS.items():
        q = 3 * sin(b - 1 + (1 if s == 'Left' else 0)) + 2 * sin(w)
        for j, x in zip(l, (34, -62, 48) if n == 'Front' else (38, 26, 34)):
            p.add(j, x + q, 0, 0)
    wave(p, TAIL, t / TF, 6, 1, .7, 'z', 0, .2)
    wave(p, TAIL, t / TF, 2.6, 2, .8, 'x', -1, .15)
    return p


def fly(t):
    p = fly0(t)
    p.size('Eyelids', 0)
    flame(p, t, TF, 1.3)
    stream(p, EMBER, t, TF, lambda q: fly0(q).point('Tail_5', FLAME), (0, 5, .3), .6, 1.4, 3, (.6, .5, .6), 1., per=2, align=True)
    hide(p, SLASH)
    return p


TA = .75


def attack0(t):
    p = blend(IDLE, Pose(), 0, MOVES)
    p.add(BODY, track(t, (0, 0), (.15, -15), (.31, 15), (.44, 11), (TA, 0)), 0, 0,
          (0, track(t, (0, 0), (.14, .22), (.31, -.68), (.45, -.60), (TA, 0)), track(t, (0, 0), (.15, .30), (.31, -.22), (.45, -.18), (TA, 0))))
    p.add('Neck_Base', track(t, (0, 0), (.15, -5), (.31, -5), (.5, -4), (TA, 0)))
    p.add('Neck_Upper', track(t, (0, 0), (.15, 5), (.31, -5), (.5, -4), (TA, 0)))
    p.add('Head', track(t, (0, 0), (.15, 8), (.32, -8), (.5, -4), (TA, 0)))
    p.add('Jaw', track(t, (0, 0), (.16, 6), (.32, 12), (.48, 6), (TA, 0)))
    o = track(t, (0, 0), (.15, .42), (.33, .25), (.48, .22), (TA, 0))
    for s, k in SIDES:
        for j, a in ((1, 34), (2, 17)):
            n = f'Wing_{s}_Finger_{j}'
            p[n] = (p[n][0], p[n][1] @ turn(FAN[s], -a * o), 1)
        p.add(f'Wing_{s}_Arm', 0, -k * 48 * o, -k * 30 * o)
    for j, n in enumerate(TAIL):
        p.add(n, track(t - .025 * j, (0, 0), (.15, 5), (.32, -6), (.48, 3), (.62, 0)))
    for (n, s), l in LEGS.items():
        k = 1 if s == 'Left' else -1
        a = AT[l[2]]
        if n == 'Rear':
            limb(p, *l, a, ID)
            continue
        up, hit = a + V((-k * .15, -1.35, 2.2)), a + V((-k * .30, -2.35, .85))
        at = track(t, (0, a), (.03, a), (.17, up), (.24, up + V((0, -.9, .1))), (.33, hit), (.42, hit + V((0, .15, -.15))), (.62, a), (TA, a))
        p.add(l[0], 0, 0, 0, (0, -.18 * pulse(t, .05, .2, .42, .62), .10 * pulse(t, .05, .2, .42, .62)))
        limb(p, *l, at, rot(track(t, (0, 0), (.05, 0), (.17, -62), (.25, -48), (.34, 22), (.44, 16), (.60, 0), (TA, 0))), (0, 1, -.6), pulse(t, 0, .12, .45, .66))
    return p


def attack(t):
    p = attack0(t)
    p.size('Eyelids', 0)
    a, b = IDLE['Tail_Flame'][2], 1 + .25 * pulse(t, .1, .3, .4, .7)
    p.size('Tail_Flame', a * b)
    m = AT['Front_Left_Foot'] + V((0, -3.7, .55))
    for s, k in SIDES:
        n = f'Claw_Slash_{s}'
        q = track(t, (.24, 0), (.35, 1.15), (.42, 1.2), (.56, 0))
        z = track(t, (.24, 1.5), (.36, .3), (.56, -.25))
        p[n] = (V((k * .85, m.y, m.z + z)) - AT[n], ID, V((q, q, q * track(t, (.24, .4), (.36, 1.15), (.56, .8)))))
    burst(p, EMBER, t, .33, V((0, m.y - .1, .7)), lambda j, z: (z.uniform(-6, 6), z.uniform(-5, 1), z.uniform(1, 8)), .36, 1.7, 4, 16, 3)
    return p


IDLE = idle(0)
result = make_actions('Fire Dragon', [('1_Fire_Dragon_Idle', idle, TI, True), ('2_Fire_Dragon_Fly', fly, TF, True), ('3_Fire_Dragon_Attack', attack, TA, False)], MOVES, SCALED)
FEET = [l[2] for l in LEGS.values()]
result['ground'] = [ground(FEET, '1_Fire_Dragon_Idle', 12), ground(FEET, '3_Fire_Dragon_Attack', 4)]
usar('1_Fire_Dragon_Idle')
