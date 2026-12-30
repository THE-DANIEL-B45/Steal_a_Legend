"""Animations of the Abyssal Leviathan. 1_..._Idle, 5 s loop. 2_..._Swim, 1.5 s loop: the wings push, the tail helps.
3_..._Attack, 0.75 s: lunge and one bite; the jaw snaps shut at 0.36 s (marker BiteImpact)."""
FPS = 60
KIT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\_Kit\animation_kit.py"
exec(open(KIT, encoding="utf-8").read())
exec(open(KIT.replace('animation_kit', 'motion_kit'), encoding="utf-8").read())
BODY, SIDES = 'Anim_Corpo', (('R', -1), ('L', 1))
TAIL = ['Body_Mid', 'Body_Rear', 'Tail_Base', 'Tail_01', 'Tail_02', 'Tail_03']
FINS = {s: [f'Fin_{s}_{j}' for j in ('Base', 'Mid', 'Tip')] for s, _ in SIDES}
TEN = {(s, i): [f'Tendril_{s}_{i:02}_{j}' for j in ('Base', 'Mid', 'Tip')] for s, _ in SIDES for i in range(1, 7)}
SMALL = [f'{n}_{s}' for n in ('Flipper', 'Rear_Fin') for s, _ in SIDES] + ['Dorsal_Fin']
FLUKE = ['Tail_Fluke_R', 'Tail_Fluke_L']
BUB, DROP = [f'Bubble_{i:02}' for i in range(1, 11)], [f'Water_Drop_{i:02}' for i in range(1, 11)]
MOVES = [BODY, 'Body_Front', 'Head', 'Jaw_Lower'] + TAIL + sum(FINS.values(), []) + sum(TEN.values(), []) + SMALL + FLUKE
SCALED = ['Eyelids', 'Bite_Impact'] + BUB + DROP
clear_animations()
joints(*(MOVES + SCALED))


def tendrils(p, t, T, beats, k=1., back=0.):
    """each one floats a little later than the one before; back lays them behind"""
    w = 2 * pi * beats / T
    for (s, i), l in TEN.items():
        d = 1 if s == 'L' else -1
        g = .45 if i == 1 else 1
        for j, n in enumerate(l):
            a = w * t - .7 * i - .75 * j + (.5 if d > 0 else 0)
            lift = back * (1, .35, .1)[j] * (0 if i in (1, 2) else .5 if i == 3 else 1)
            p.add(n, g * k * (3.5 + 2.5 * j) * sin(a) + lift, 0, g * k * d * (3 + 2.5 * j) * sin(a - 1.1))


def loose(p, jaw):
    """the roots go with the jaw, but the tendrils do not turn with it; jaw = the degrees it has just been given"""
    r = rot(-jaw, 0, 0)
    for (s, i), l in TEN.items():
        if i > 1:
            a, b, c = p[l[0]]
            p[l[0]] = (a, r @ b, c)


def wings(p, base, mid, tip, twist=0., sweep=0.):
    """degrees upwards of each piece; twist lowers the front edge, sweep takes the wing back"""
    for s, d in SIDES:
        for n, a, q in zip(FINS[s], (base, mid, tip), (1, .5, .3)):
            p.add(n, twist * q, -d * a, -d * sweep * q)


TI = 5.


def idle0(t):
    p = Pose()
    w = 2 * pi * t / TI
    p.add(BODY, 1.6 * sin(w - .9), 1.2 * sin(w + .6), 1.5 * sin(w), (.05 * sin(w), 0, .22 + .20 * sin(w)))
    p.add('Head', 1.4 * sin(w - .3), 0, 5 * sin(w))
    p.add('Jaw_Lower', -8 + 3.5 * sin(2 * w - .5))
    a = 2 * w
    wings(p, -5 - 10 * sin(a), 1 - 7 * sin(a - .8), 1 - 7 * sin(a - 1.5), 2.5 * cos(a))
    wave(p, TAIL, t / TI, 2.0, 2, .55, 'x', -.6, .22)
    for n in FLUKE:
        p.add(n, 6 * sin(a - 4.0), 0, 0)
    for i, n in enumerate(SMALL):
        d = 1 if n.endswith('_L') else -1
        p.add(n, 4 * sin(a - .5 * i), d * 6 * sin(a - .9), 0)
    tendrils(p, t, TI, 2)
    loose(p, -8 + 3.5 * sin(2 * w - .5))
    return p


def idle(t):
    p = idle0(t)
    blink(p, 'Eyelids', t, (1.2, 3.6), .13)
    stream(p, BUB, t, TI, lambda q: idle0(q).point('Head', V((.9 * sin(9.7 * q), -3.0 + .5 * cos(7 * q), 3.1))), (0, .1, 1.2), 2.5, .95, 3, (.25, .2, .2), -.1)
    hide(p, DROP + ['Bite_Impact'])
    return p


TS = 1.5


def swim0(t):
    p = Pose()
    b = 2 * pi * t / TS
    up = lambda lag: cos(b - lag + .30 * sin(b - lag))      # quick downwards, soft on the way up
    p.add(BODY, 3 + 3.5 * sin(b - .4), 1.5 * sin(b), 0, (0, .10 * sin(b), .25 - .30 * sin(b - .35)))
    p.add('Head', -3 - 3.0 * sin(b - .7))
    p.add('Jaw_Lower', -7 + 2 * sin(b))
    wings(p, -20 + 29 * up(0), 3 + 17 * up(.75), 2 + 17 * up(1.35), 9 * sin(b), 7)
    for i, n in enumerate(TAIL):
        p.add(n, 2.2 + (3.2 + 1.5 * i) * sin(b - 1.2 - .5 * i))
    for n in FLUKE:
        p.add(n, 15 * sin(b - 4.6))
    for i, n in enumerate(SMALL):
        d = 1 if n.endswith('_L') else -1
        p.add(n, -4 + 6 * sin(b - .5 * i), d * 10 * sin(b - .9), 0)
    tendrils(p, t, TS, 1, 1.5, 15)
    loose(p, -7 + 2 * sin(b))
    return p


def swim(t):
    p = swim0(t)
    p.size('Eyelids', 0)
    stream(p, BUB, t, TS, lambda q: swim0(q).point('Head', V((1.0 * sin(40 * q), -1.4, 3.0 + .4 * cos(31 * q)))), (0, 5.5, .5), 1.1, 1.0, 5, (.6, .5, .5), -1.0)
    hide(p, DROP + ['Bite_Impact'])
    return p


TA, HIT = .75, .36


def attack0(t):
    p = blend(IDLE, Pose(), 0, MOVES)
    q = lambda *v: track(t, (0, 0), *v, (TA, 0))
    p.add(BODY, q((.12, -8), (.30, 5), (HIT, 9), (.48, 4)), 0, 0, (0, q((.12, .75), (.32, -2.1), (HIT, -2.2), (.46, -1.9)), q((.12, .35), (.32, .45), (.46, .25))))
    p.add('Head', q((.12, -7), (.29, -15), (HIT, 9), (.44, 6)))
    jaw = track(t, (0, 0), (.12, 14), (.28, 34), (.31, 34), (HIT, -9), (.45, -8), (TA, 0))
    p.add('Jaw_Lower', jaw)
    wings(p, q((.12, 27), (.30, -52), (.45, -30)), track(t - .03, (0, 0), (.12, 12), (.30, -10), (.45, 14), (TA - .03, 0)), track(t - .06, (0, 0), (.12, 8), (.27, 20), (.45, -10), (TA - .06, 0)), q((.12, -6), (.24, 14), (.45, 0)), q((.12, -8), (.30, 16)))
    for i, n in enumerate(TAIL):
        p.add(n, track(t - .014 * i, (0, 0), (.12, 5), (.27, -4), (.42, 5), (.56, -1.5), (TA - .08, 0)))
    for n in FLUKE:
        p.add(n, q((.14, -14), (.30, 22), (.46, -6)))
    for n in SMALL:
        d = 1 if n.endswith('_L') else -1
        p.add(n, q((.12, 6), (.30, -14)), d * q((.12, -12), (.30, 16)), 0)
    for (s, i), l in TEN.items():
        d = 1 if s == 'L' else -1
        for j, n in enumerate(l):
            g = (0, .3, .4, .75, 1, 1, .9)[i] * (1, .5, .4)[j]
            p.add(n, g * track(t - .025 * j, (0, 0), (.13, -10), (.30, 25), (HIT + .05, 9), (.55, -5), (TA - .06, 0)), 0, g * d * track(t - .025 * j, (0, 0), (.13, 9), (.32, -9), (.50, 5), (TA - .06, 0)))
    loose(p, jaw)
    return p


def attack(t):
    p = attack0(t)
    p.size('Eyelids', 0)
    at = attack0(HIT).point('Head', V((0, -4.05, 2.85)))
    g = track(t, (HIT - .02, 0), (HIT + .06, .95), (HIT + .17, 1.5), (HIT + .18, 0))
    f = 1 - ease(HIT + .07, HIT + .17, t)
    p['Bite_Impact'] = (at - AT['Bite_Impact'], rot(0, 60 * t, 0), V((g * max(f, .02), g * f, g * max(f, .02))))
    burst(p, DROP, t, HIT - .01, at, lambda j, z: (z.uniform(-8, 8), z.uniform(-6, 2), z.uniform(-4, 7)), .34, 1.4, 4, 8, 3)
    burst(p, BUB, t, HIT, at, lambda j, z: (z.uniform(-4, 4), z.uniform(-3, 1), z.uniform(-.5, 4)), .37, 1.2, 6, -3, 2, align=False)
    return p


IDLE = idle(0)
N = 'Abyssal_Leviathan'
result = make_actions('Abyssal Leviathan', [(f'1_{N}_Idle', idle, TI, True), (f'2_{N}_Swim', swim, TS, True), (f'3_{N}_Attack', attack, TA, False)], MOVES, SCALED)
bpy.data.actions[f'3_{N}_Attack'].pose_markers.new('BiteImpact').frame = 1 + round(HIT * FPS)
ALL = FLUKE + [l[2] for l in TEN.values()] + ['Fin_L_Tip', 'Fin_R_Tip']
result['ground'] = [ground(ALL, f'1_{N}_Idle', 12), ground(ALL, f'2_{N}_Swim', 3), ground(ALL, f'3_{N}_Attack', 3)]
usar(f'1_{N}_Idle')
