"""Animations of the Runic Raven. 1_Raven_Idle, 6 s loop: hovers with half-closed wings, looks to both sides, opens and shakes the wings.
2_Raven_Fly, 1.1 s loop: one wing beat, mantle streaming, feathers and a cyan trail. 3_Raven_Attack, 0.75 s: dash and a strike with both claws."""
FPS = 60
KIT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\_Kit\animation_kit.py"
exec(open(KIT, encoding="utf-8").read())
exec(open(KIT.replace('animation_kit', 'motion_kit'), encoding="utf-8").read())
BODY, SIDES = 'Anim_Corpo', (('R', -1), ('L', 1))
JOINTS = ('Arm', 'Forearm', 'Primary', 'Primary_Low', 'Secondary')
WING = [f'Wing_{s}_{j}' for s, _ in SIDES for j in JOINTS]
LEGS = [f'{j}_{s}' for s, _ in SIDES for j in ('Thigh', 'Leg', 'Foot')]
TOES = [f'Toe_{s}_{i}' for s, _ in SIDES for i in (1, 2, 3, 4)]
TAIL = ['Tail_0'] + [f'Tail_{i}_{s}' for i in (1, 2, 3, 4) for s, _ in SIDES]
MAIN = {s: [f'Mantle_Main_{s}_{i}' for i in range(1, 7)] for s, _ in SIDES}
LOW = {s: [f'Mantle_Low_{s}_{i}' for i in range(1, 5)] for s, _ in SIDES}
FEATHER, SPARK, TRAIL = ([f'Magic_{n}_{i:02}' for i in range(1, m + 1)] for n, m in (('Feather', 12), ('Spark', 12), ('Trail', 8)))
BLAST = ['Impact_Flash', 'Impact_Ring', 'Claw_Slash']
MOVES = [BODY, 'Body', 'Chest', 'Neck', 'Head', 'Beak_Lower', 'Brow_L', 'Brow_R', 'Tail', 'Mantle_Collar_L', 'Mantle_Collar_R'] + WING + LEGS + TOES + TAIL + sum(MAIN.values(), []) + sum(LOW.values(), [])
SCALED = ['Eyelids'] + FEATHER + SPARK + TRAIL + BLAST
clear_animations()
joints(*(MOVES + SCALED))
PLANE = {s: V((.80 * k, -1, 0)).normalized() for s, k in SIDES}
KP = .0165
END_MAIN = {s: V((k * 112, 1330 - 1140, 772 - 668)) * KP for s, k in SIDES}
END_LOW = {s: V((k * 126, 1290 - 1140, 772 - 652)) * KP for s, k in SIDES}
REST_MAIN = {s: rest_dirs(MAIN[s], END_MAIN[s]) for s, _ in SIDES}
REST_LOW = {s: rest_dirs(LOW[s], END_LOW[s]) for s, _ in SIDES}
FOLD = {'Arm': -46, 'Forearm': 26, 'Primary': -62, 'Primary_Low': -50, 'Secondary': -12}


def wings(p, f, flick=lambda s, j: 0.):
    """f: 1 = half closed, 0 = as modelled. flick: extra degrees up in each group"""
    for s, k in SIDES:
        for j in JOINTS:
            n = f'Wing_{s}_{j}'
            p[n] = (V(), turn(PLANE[s], k * (FOLD[j] * f + flick(s, j))), 1)
        p.turn(f'Wing_{s}_Arm', rot(0, 0, k * 30 * f))


def curl(p, a, b=None):
    """toes: positive closes the claws"""
    for s, _ in SIDES:
        for i in (1, 2, 3, 4):
            p.add(f'Toe_{s}_{i}', a if i < 4 else -(a if b is None else b), 0, 0)


TI = 6.
WI = 2 * pi / TI


def open_(t):
    return track(t % TI, (0, 0), (2.7, 0), (3.7, 1), (4.45, .95), (5.6, 0), (TI, 0))


def idle0(t):
    p = Pose()
    br, bob = sin(3 * WI * t), sin(2 * WI * t)
    o = open_(t)
    p.add(BODY, 1.0 * bob - 3 * o, 0, 1.5 * sin(WI * t), (.03 * sin(WI * t), 0, .22 + .07 * bob + .10 * open_(t - .1)))
    p.add('Chest', 1.4 * br - 4 * o)
    yaw = track(t, (0, 0), (.25, 0), (.85, 34), (1.35, 32), (2.05, -32), (2.65, -34), (3.3, 0), (TI, 0))
    nod = track(t, (0, 0), (.85, -5), (1.3, 3), (2.05, -4), (2.6, 3), (3.3, 0), (3.75, -8), (4.5, -3), (5.5, 0), (TI, 0))
    p.add('Neck', -.8 * br + nod * .4 + 3 * o, 0, yaw * .4)
    p.add('Head', nod + 3 * o, yaw * -.16, yaw * .7)
    p.add('Beak_Lower', track(t, (0, 0), (3.6, 0), (3.85, 13), (4.3, 9), (4.6, 0), (TI, 0)))
    env = pulse(t, 3.55, 3.8, 4.2, 4.55)
    for s, k in SIDES:
        p.add('Brow_' + s, 1.5 * sin(4 * WI * t + k) - nod * .25, 0, k * 2 * o)
    lag = {'Arm': 0, 'Forearm': .5, 'Primary': 1.4, 'Primary_Low': 1.9, 'Secondary': 1.1}
    amp = {'Arm': 3.5, 'Forearm': 3, 'Primary': 7, 'Primary_Low': 7, 'Secondary': 6}
    wings(p, 1 - .86 * o, lambda s, j: env * amp[j] * sin(2 * pi * 7 * (t - 3.55) - lag[j]) + 1.2 * sin(3 * WI * t) + 6 * (open_(t) - open_(t - .10)) * (j not in ('Arm', 'Forearm')) * -2)
    for s, k in SIDES:
        i = -4 + 2.5 * sin(2 * WI * t - .8 + .4 * k)
        p.add('Thigh_' + s, i, 0, 0)
        p.add('Leg_' + s, 3 * sin(2 * WI * t - 1.2 + .4 * k), 0, 0)
        p.add('Foot_' + s, 3 * sin(2 * WI * t - 1.6), 0, 0)
        gust = lambda q: 26 * (open_(t - q) - open_(t - q - .30))
        for j, n in enumerate(MAIN[s]):
            p.add(n, 0, -k * gust(.10 + .07 * j) * .55, k * 3 * sin(WI * t))
        for j, n in enumerate(LOW[s]):
            p.add(n, 0, -k * gust(.16 + .08 * j) * .6, 0)
        wave(p, MAIN[s], t / TI, 3.4, 3, .75, 'y', k * .5, .25)
        wave(p, MAIN[s], t / TI, 3.0, 2, .7, 'z', 1.2 * k, .25)
        wave(p, LOW[s], t / TI, 4.0, 3, .8, 'y', 1.9 + k * .4, .3)
        wave(p, LOW[s], t / TI, 3.0, 2, .8, 'x', .6 * k, .3)
    p.add('Tail', 2 * sin(2 * WI * t - .9) + 3 * open_(t - .1))
    for n in TAIL:
        i, k = int(n[5]), {'R': -1, 'L': 1}.get(n[-1], 0)
        p.add(n, 1.4 * sin(3 * WI * t - .5 * i), -k * i * (1.8 * open_(t - .15) + env * .8 * sin(2 * pi * 7 * t - i)), 0)
    curl(p, 3 + 3 * sin(2 * WI * t))
    return p


SRC = [('Wing_L_Primary_Low', (2.4, 1.5, 4.6)), ('Tail_2_R', (-1.0, 1.8, .8)), ('Wing_R_Primary_Low', (-2.4, 1.5, 4.6)), ('Tail_2_L', (1.0, 1.8, .8)), ('Wing_L_Primary', (2.7, 1.8, 5.6)), ('Wing_R_Primary', (-2.7, 1.8, 5.6))]


def idle(t):
    p = idle0(t)
    blink(p, 'Eyelids', t, (.55, 1.70, 3.2, 5.2))
    hide(p, FEATHER + SPARK + TRAIL + BLAST)
    for j, (n, t0, (a, b)) in enumerate(zip(FEATHER, (3.85, 4.05, 4.25, 1.2), (SRC[0], SRC[2], SRC[4], SRC[1]))):
        dt = (t - t0) % TI                                  # a few feathers let go while the wings shake
        life = 1.7
        if dt < life:
            c = idle0(t0).point(a, b)
            k = 1 if b[0] > 0 else -1
            at = c + V((k * (.35 * dt + .16 * sin(4 * dt)), .15 * dt, -.62 * dt - .12 * dt * dt))
            p[n] = (at - AT[n], rot(28 * sin(4 * dt + j), 40 * dt * k, 90 * dt * k), 1.0 * ease(0, .12, dt) * (1 - ease(.9, life, dt)))
    stream(p, SPARK[:6], t, TI, lambda q: V((0, .4, 2.2)), lambda j: (.9 * cos(j * 2.1), .7 * sin(j * 2.1), .5), 1.8, .9, 6, (.3, .3, .3), -.2, spin=60)
    return p


TF = 1.1


def fly0(t):
    p = Pose()
    b = 2 * pi * t / TF
    up = lambda lag: cos(b - lag + .38 * sin(b - lag))          # quick on the way down
    p.add(BODY, 40 + 3 * cos(b - 1.1), 0, 0, (0, 0, .45 - .17 * sin(b - .5)))
    p.add('Chest', -5 + 2.5 * cos(b - 1.3))
    p.add('Neck', -8 - 2.5 * cos(b - 1.4))
    p.add('Head', -22 - 2.5 * cos(b - 1.5), 0, 1.5 * sin(b))
    for s, k in SIDES:
        p.add('Brow_' + s, -8 + 3 * sin(b - 1.8), 0, 0)
        p.add(f'Wing_{s}_Arm', 17 + 11 * sin(b - .1), -k * (-24 + 41 * up(0)), -k * (20 + 6 * sin(b)))
        p.add(f'Wing_{s}_Forearm', 5 * sin(b - .7), -k * (-6 + 17 * up(.7)), 0)
        p.add(f'Wing_{s}_Primary', 7 * sin(b - 1.1), -k * (-5 + 21 * up(1.2)), 0)
        p.add(f'Wing_{s}_Primary_Low', 7 * sin(b - 1.0), -k * (-4 + 15 * up(1.05)), 0)
        p.add(f'Wing_{s}_Secondary', 7 * sin(b - .9), -k * (-3 + 12 * up(.9)), 0)
        q = 3 * sin(b - 1 + .4 * k)
        for j, x in zip(('Thigh_', 'Leg_', 'Foot_'), (6, 22, 34)):
            p.add(j + s, x + q)
        stretch(p, s, k, b)
    curl(p, 24 + 4 * sin(b))
    p.add('Tail', -6 + 5 * sin(b - 1.2))
    for n in TAIL:
        i, k = int(n[5]), {'R': -1, 'L': 1}.get(n[-1], 0)
        p.add(n, 2.5 * sin(b - 1.6 - .25 * i), -k * i * (2.2 + 1.8 * sin(b - .6)), 0)
    return p


def stretch(p, s, k, b, calm=1.):
    """the ribbons run behind the body, each with its own delay"""
    base = p.world('Chest')[1]
    aim(p, MAIN[s], REST_MAIN[s], [heading(k * (y + calm * 9 * sin(b - .8 * i + .5 * k)), -4 + calm * (6 + 3 * i) * sin(b - .85 * i - .6 - .5 * k)) for i, y in enumerate((52, 44, 26, 14, 8, 4))], base)
    aim(p, LOW[s], REST_LOW[s], [heading(k * (y + calm * 8 * sin(b - .9 * i + 2 + .7 * k)), -14 + 3 * i + calm * (7 + 3 * i) * sin(b - .9 * i + 1.5 - .6 * k)) for i, y in enumerate((38, 24, 12, 6))], base)


def fly(t):
    p = fly0(t)
    p.size('Eyelids', 0)
    hide(p, BLAST)
    at = lambda e: (lambda q: fly0(q % TF).point(*e))
    for j, n in enumerate(FEATHER):
        d = j * TF / 12
        if j % 2 == 0:
            stream(p, [n], (t - d) % TF, TF, lambda q, d=d, e=SRC[j // 2 % 6]: at(e)(q + d), (0, 3.6, -.3), .95, .95, 10 + j, (.5, .5, .4), .5, spin=220)
        else:
            p[n] = (V(), ID, 0)
    for j, n in enumerate(SPARK):
        d = (j * 5 % 12) * TF / 12
        stream(p, [n], (t - d) % TF, TF, lambda q, d=d, e=SRC[(j * 5 + 1) % 6]: at(e)(q + d), (0, 4.6, 0), .75, 1.15, 40 + j, (.7, .7, .6), 0., spin=160)
    for j, n in enumerate(TRAIL):
        d = j * TF / 8
        stream(p, [n], (t - d) % TF, TF, lambda q, d=d, e=SRC[(1, 0, 3, 2, 1, 4, 3, 5)[j]]: at(e)(q + d), (0, 6.0, 0), .55, 1.35, 60 + j, (.15, .5, .15), 0., per=1, align=True)
    return p


TA, HIT = .75, .36


def attack0(t):
    p = blend(IDLE, Pose(), 0, MOVES)
    go = track(t, (0, 0), (.10, .22), (HIT, -1.30), (.44, -1.25), (TA, 0))
    p.add(BODY, track(t, (0, 0), (.10, 6), (.22, 30), (HIT, -20), (.46, -15), (TA, 0)), 0, 0, (0, go, track(t, (0, 0), (.10, .10), (.24, .02), (HIT, .30), (.46, .26), (TA, 0))))
    p.add('Chest', track(t, (0, 0), (.10, 5), (.24, -4), (HIT, 9), (.46, 6), (TA, 0)))
    p.add('Neck', track(t, (0, 0), (.10, 4), (.24, -8), (HIT, 10), (TA, 0)))
    p.add('Head', track(t, (0, 0), (.10, 2), (.24, -18), (HIT, 12), (.48, 8), (TA, 0)))
    p.add('Beak_Lower', track(t, (0, 0), (.14, 4), (.30, 24), (.46, 20), (.64, 0), (TA, 0)))
    f = track(t, (0, 1), (.10, 1.18), (.24, .92), (HIT + .02, .02), (.48, .06), (TA, 1))
    fl = track(t, (0, 0), (.24, 0), (HIT + .03, 14), (.50, -8), (.62, 3), (TA, 0))
    wings(p, f, lambda s, j: fl * {'Arm': .5, 'Forearm': .4}.get(j, 1))
    back = track(t, (0, 0), (.10, 0), (.24, 24), (HIT, -14), (.50, -6), (TA, 0))
    for s, k in SIDES:
        p.add(f'Wing_{s}_Arm', 0, 0, k * back)
        p.add('Thigh_' + s, track(t, (0, 0), (.10, -24), (.24, -12), (HIT, -52), (.46, -42), (TA, 0)), 0, k * track(t, (0, 0), (HIT, 5), (TA, 0)))
        p.add('Leg_' + s, track(t, (0, 0), (.10, 16), (.24, 34), (HIT, -4), (.46, 4), (TA, 0)))
        p.add('Foot_' + s, track(t, (0, 0), (.10, -18), (.24, -10), (HIT, 4), (.46, 10), (TA, 0)))
        p.add('Brow_' + s, track(t - .03, (0, 0), (.24, -12), (HIT, 10), (TA - .05, 0)))
    curl(p, track(t, (0, 0), (.12, -30), (HIT - .06, -36), (HIT + .03, 26), (.48, 20), (TA, 0)))
    p.add('Tail', track(t, (0, 0), (.24, -8), (HIT + .02, 26), (.50, 18), (TA, 0)))
    for n in TAIL:
        i, k = int(n[5]), {'R': -1, 'L': 1}.get(n[-1], 0)
        p.add(n, 0, -k * i * track(t, (0, 0), (.22, -3), (HIT + .04, 6), (TA, 0)), 0)
    m = track(t, (0, 0), (.10, .1), (.28, 1), (HIT + .03, .9), (TA - .02, 0), (TA, 0))
    if m > 0:
        q = Pose(p)
        for s, k in SIDES:
            stretch(q, s, k, 2 * pi * t / .5, .6)
            for n in MAIN[s] + LOW[s]:
                p[n] = blend({n: p[n]}, {n: q[n]}, m, [n])[n]
    return p


def attack(t):
    p = attack0(t)
    hide(p, FEATHER + SPARK + TRAIL + BLAST)
    p.size('Eyelids', 0)
    for j, n in enumerate(TRAIL):                           # light behind the dash
        t0 = .13 + .025 * j
        dt = t - t0
        if 0 < dt < .24:
            a, b = SRC[(0, 2, 1, 3, 4, 5, 1, 3)[j]]
            c = attack0(t0).point(a, b)
            p[n] = (c + V((0, .5 + 1.5 * dt, 0)) - AT[n], rot(90, 0, 0), 1.7 * ease(0, .05, dt) * (1 - ease(.10, .24, dt)))
    tip = lambda q: sum((attack0(q).point(f'Toe_{s}_2', AT[f'Toe_{s}_2'] + V((0, -.40, -.36))) for s, _ in SIDES), V()) / 2
    c = tip(HIT)
    k = t - HIT
    p['Impact_Flash'] = (c - AT['Impact_Flash'], rot(0, 160 * k, 0), track(k, (-.02, 0), (.03, 1.25), (.07, 1.1), (.16, 0)))
    p['Impact_Ring'] = (c - AT['Impact_Ring'], ID, 0 if k < 0 or k > .22 else V((1, .7 + 0 * k, 1)) * track(k, (0, .2), (.12, 1.25), (.22, 1.5)))
    if 0 <= k <= .22:
        s = track(k, (0, .2), (.12, 1.25), (.22, 1.5)) * (1 - ease(.17, .22, k))
        p.size('Impact_Ring', s)
    p['Claw_Slash'] = (c + V((0, -.12, 0)) - AT['Claw_Slash'], rot(0, 14, 0), track(k, (-.03, 0), (.02, 1.15), (.10, 1.2), (.20, 0)))
    burst(p, SPARK, t, HIT, c, lambda j, z: (z.uniform(-7, 7), z.uniform(-6, 2), z.uniform(-5, 7)), .34, 1.5, 4, 4, 5, False)
    burst(p, FEATHER[:7], t, HIT + .01, c, lambda j, z: (z.uniform(-4.5, 4.5), z.uniform(-3, 2), z.uniform(-1, 5)), .36, 1.0, 7, 7, 4, True)
    return p


IDLE = idle(0)
result = make_actions('Corvo', [('1_Raven_Idle', idle, TI, True), ('2_Raven_Fly', fly, TF, True), ('3_Raven_Attack', attack, TA, False)], MOVES, SCALED)
bpy.data.actions['3_Raven_Attack'].pose_markers.new('ClawImpact').frame = 1 + round(HIT * FPS)
result['ground'] = [ground(TAIL + TOES, a, s) for a, s in (('1_Raven_Idle', 12), ('2_Raven_Fly', 4), ('3_Raven_Attack', 3))]
usar('1_Raven_Idle')