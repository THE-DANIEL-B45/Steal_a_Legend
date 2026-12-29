"""Animations of the Hippocampus. 1_Hippocampus_Idle, 4.8 s loop: floats, looks to both sides. 2_Hippocampus_Swim, 2 s loop: the tail pushes,
the legs paddle by turns. 3_Hippocampus_Attack, 0.75 s: a lunge and one blow with both front hooves."""
FPS = 60
KIT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\_Kit\animation_kit.py"
exec(open(KIT, encoding="utf-8").read())
exec(open(KIT.replace('animation_kit', 'motion_kit'), encoding="utf-8").read())
BODY = 'Anim_Corpo'
names = lambda *b: sorted(o.name for o in bpy.data.objects if o.name.startswith(b))
LEGS = {s: [f'Front_{s}_{j}' for j in ('Upper', 'Lower', 'Hoof')] for s in ('Right', 'Left')}
TAIL = [f'Tail_{i}' for i in range(1, 6)]
MANE, DORSAL, FAN = names('Mane_'), names('Dorsal_Fin_'), names('Tail_Fin_')
SMALL = names('Ear_Fin_', 'Leg_Fin_', 'Side_Fin_')
BUB, DROP, SPLASH = names('Bubble_'), names('Water_Drop_'), names('Hoof_Splash_')
MOVES = [BODY, 'Torso', 'Body_Rear', 'Neck_Base', 'Neck', 'Head'] + sum(LEGS.values(), []) + TAIL + MANE + DORSAL + FAN + SMALL
SCALED = ['Eyelids'] + BUB + DROP + SPLASH
clear_animations()
joints(*(MOVES + SCALED))


def soft(p, t, T, beats, k=1., back=0.):
    """mane and fins in the water. beats: whole waves per loop; back lifts the hair and lays it behind"""
    w = 2 * pi * beats / T
    for i, n in enumerate(MANE):
        d = 1 if AT[n].x > .01 else -1 if AT[n].x < -.01 else 0
        a = w * t - .55 * i
        crest = i < 3
        g = .35 if crest else 1
        p.add(n, g * (3.2 * k * sin(a) + (0 if crest else back * (.6 if d == 0 else 1))), g * 2.5 * k * sin(a - .9), g * (3.4 * k * sin(a - .5) + d * back * .10))
    for i, n in enumerate(DORSAL):
        p.add(n, 3 * k * sin(w * t - .5 * i), 8 * k * sin(w * t - .7 * i), 0)
    for i, n in enumerate(FAN):
        p.add(n, 3.5 * k * sin(w * t - .8 * i), 0, 8 * k * sin(w * t - 2.2 - .5 * i))
    for i, n in enumerate(SMALL):
        d = 1 if n.endswith('Left') else -1
        p.add(n, 6 * k * sin(w * t - .6 * i), 0, d * 8 * k * sin(w * t - 1 - .4 * i))


TI = 4.8
WI = 2 * pi / TI


def idle0(t):
    p = Pose()
    w = 2 * WI * t
    p.add(BODY, -1.5 + 1.6 * sin(w - .6), 1.0 * sin(WI * t), 1.2 * sin(WI * t), (.06 * sin(WI * t), 0, .42 + .16 * sin(w)))
    yaw = track(t, (0, 0), (.3, 0), (1.1, 27), (1.9, 25), (2.8, -25), (3.6, -27), (4.5, 0), (TI, 0))
    nod = track(t, (0, 0), (1.1, 5), (1.8, -3), (2.8, 4), (3.6, -4), (4.5, 0), (TI, 0))
    p.add('Neck_Base', nod * .3 + 1.2 * sin(w - .9), 0, yaw * .25)
    p.add('Neck', nod * .3 + 1.0 * sin(w - 1.2), 0, yaw * .30)
    p.add('Head', nod * .4 + 1.0 * sin(w - 1.5), -yaw * .20, yaw * .45)
    p.add('Body_Rear', 1.0 * sin(w - 1.0), 0, 2.0 * sin(w / 2 - .5))
    wave(p, TAIL, t / TI, 4.2, 1, .6, 'z', -.8, .22)
    wave(p, TAIL, t / TI, 1.6, 2, .7, 'x', -1.5, .2)
    for s, l in LEGS.items():
        a = w - (0 if s == 'Left' else 1.3)
        p.add(l[0], -5 + 6 * sin(a), 0, 0)
        p.add(l[1], 13 + 7 * sin(a - .7), 0, 0)
        p.add(l[2], 10 + 6 * sin(a - 1.2), 0, 0)
    soft(p, t, TI, 2)
    return p


def idle(t):
    p = idle0(t)
    blink(p, 'Eyelids', t, (.75, 2.35, 2.58, 4.1))
    stream(p, BUB, t, TI, lambda q: AT['Torso'] + V((1.8 * sin(9.7 * q), 1.6 + 2.4 * cos(7.3 * q), -.8)), (0, 0, 1.1), 2.7, .95, 3, (.15, .15, .2), -.1)
    hide(p, DROP + SPLASH)
    return p


TS = 2.


def swim0(t):
    p = Pose()
    w = 2 * pi * t / TS * 2                                 # two beats of the tail per loop
    h = w / 2
    p.add(BODY, 9 + 2 * sin(2 * w - .5), 2.5 * sin(w - .4), 4.5 * sin(w), (-.10 * sin(w - .5), 0, 1.15 + .14 * sin(w / 2)))
    p.add('Neck_Base', 9 + 1.2 * sin(2 * w - .9), 0, -2.0 * sin(w - .2))
    p.add('Neck', 6 + 1.0 * sin(2 * w - 1.3), 0, -1.5 * sin(w - .4))
    p.add('Head', -17 - 1.5 * sin(2 * w - 1.3), 1.5 * sin(w - .4), 0)
    p.add('Body_Rear', -2, 0, -8 * sin(w - .7))
    for i, n in enumerate(TAIL):
        p.add(n, -2.5 + 1.2 * sin(2 * w - .6 * i), 0, -(9 + 2.2 * i) * sin(w - 1.4 - .62 * i))
    for s, l in LEGS.items():
        a = h * 2 - (0 if s == 'Left' else pi)
        f, up = sin(a), max(0, cos(a))
        p.add(l[0], -26 - 28 * f, 0, 0)
        p.add(l[1], 34 + 30 * up + 14 * f, 0, 0)
        p.add(l[2], 24 + 14 * sin(a - 1.0), 0, 0)
    soft(p, t, TS, 2, 1.8, 15)
    return p


def swim(t):
    p = swim0(t)
    blink(p, 'Eyelids', t, (1.1,))
    stream(p, BUB, t, TS, lambda q: swim0(q).point('Torso', AT['Torso'] + V((1.1 * sin(40 * q), 0, .6 * cos(31 * q)))), (0, 5, .7), 1.1, 1.0, 5, (.5, .5, .4), -1.0)
    hide(p, DROP + SPLASH)
    return p


TA, HIT = .75, .30


def attack0(t):
    p = blend(IDLE, Pose(), 0, MOVES)
    q = lambda *v: track(t, (0, 0), *v, (TA, 0))
    p.add(BODY, q((.13, -17), (HIT, 10), (.42, 7)), 0, 0, (0, q((.13, .75), (HIT, -1.75), (.42, -1.5)), q((.13, .72), (HIT, .32), (.42, .26))))
    p.add('Neck_Base', q((.13, 4), (HIT, 9), (.42, 7)))
    p.add('Neck', q((.13, 5), (HIT, 4), (.42, 3)))
    p.add('Head', q((.13, 9), (HIT, -15), (.42, -10)))
    kick = lambda d: track(t - d, (0, 0), (.10, 15), (.22, -20), (.34, 9), (.48, -3), (.60, 0))
    p.add('Body_Rear', 0, 0, kick(0) * .7)
    for i, n in enumerate(TAIL):
        p.add(n, q((.13, 3), (HIT, -3)), 0, kick(.018 * (i + 1)) * (.8 + .12 * i))
    for s, l in LEGS.items():
        d = 0 if s == 'Left' else .012                      # together, with a hair of difference
        g = lambda *v: track(t - d, (0, 0), *v, (TA - .03, 0))
        p.add(l[0], g((.14, -38), (HIT - .02, -84), (.40, -80)), 0, 0)
        p.add(l[1], g((.14, 74), (HIT - .02, -8), (.40, 0)), 0, 0)
        p.add(l[2], g((.14, 34), (HIT - .02, -34), (.40, -24)), 0, 0)
    k = pulse(t, .14, .28, .38, .64)
    for i, n in enumerate(MANE):
        if i > 2:
            p.add(n, 18 * k - 7 * pulse(t, .40, .50, .54, .70), 0, 0)
    for i, n in enumerate(DORSAL):
        p.add(n, -8 * k, 10 * k * sin(20 * t - i), 0)
    for i, n in enumerate(FAN):
        p.add(n, (7 if i < 2 else -6) * k, 0, 0)
    for n in SMALL:
        p.add(n, 0, 0, (-14 if n.endswith('Left') else 14) * k)
    return p


def attack(t):
    p = attack0(t)
    p.size('Eyelids', 0)
    pose = attack0(HIT)
    for n in SPLASH:
        s = n.split('_')[-1]
        at = pose.point(f'Front_{s}_Hoof', AT[f'Front_{s}_Hoof'] + V((0, -.05, -.42))) + V((0, -.10, 0))
        g = track(t, (HIT - .03, 0), (HIT + .05, .9), (HIT + .16, 1.35), (HIT + .17, 0))
        f = 1 - ease(HIT + .06, HIT + .16, t)
        p[n] = (at - AT[n], rot(0, 60 * t, 0), V((g * max(f, .02), g * f, g * max(f, .02))))
    at = V((0, at.y, at.z))
    burst(p, DROP, t, HIT - .01, at, lambda j, z: (z.uniform(-7, 7), z.uniform(-6, 1), z.uniform(-1, 7)), .36, 1.3, 4, 14, 3)
    burst(p, BUB, t, HIT, at, lambda j, z: (z.uniform(-3.5, 3.5), z.uniform(-3, 1), z.uniform(.3, 4)), .38, 1.2, 6, -3, 2, align=False)
    return p


IDLE = idle(0)
result = make_actions('Hippocampus', [('1_Hippocampus_Idle', idle, TI, True), ('2_Hippocampus_Swim', swim, TS, True), ('3_Hippocampus_Attack', attack, TA, False)], MOVES, SCALED)
ALL = [l[2] for l in LEGS.values()] + FAN
result['ground'] = [ground(ALL, '1_Hippocampus_Idle', 12), ground(ALL, '3_Hippocampus_Attack', 3)]
usar('1_Hippocampus_Idle')
