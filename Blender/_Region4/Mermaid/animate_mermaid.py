"""Animations of the Mermaid. 1_Mermaid_Idle, 4 s loop: floats, looks to both sides. 2_Mermaid_Swim, 1.6 s loop: leans forward, tail in an S,
breaststroke. 3_Mermaid_Attack, 0.75 s: a full spin with a slap of the tail (marker TailImpact)."""
FPS = 60
KIT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\_Kit\animation_kit.py"
exec(open(KIT, encoding="utf-8").read())
exec(open(KIT.replace('animation_kit', 'motion_kit'), encoding="utf-8").read())
names = lambda *b: sorted(o.name for o in bpy.data.objects if o.name.startswith(b))
BODY, SIDES = 'Anim_Corpo', (('R', -1), ('L', 1))
TAIL = [f'Tail_{i}' for i in range(1, 7)]
ARM = {s: [f'{n}_{s}' for n in ('Upper_Arm', 'Forearm', 'Hand')] for s, _ in SIDES}
LOCKS, EARS, FINS = names('Lock_'), names('Ear_Fin'), names('Hip_Fin') + ['Dorsal_Fin']
PEARL, FLUKE = names('Pearls_'), names('Fluke_')
DROP, BUB = names('Water_Drop'), names('Bubble_')
MOVES = [BODY, 'Torso', 'Head', 'Eyebrows'] + sum(ARM.values(), []) + TAIL + LOCKS + EARS + FINS + PEARL + FLUKE
SCALED = ['Eyelids', 'Tail_Slash'] + DROP + BUB
clear_animations()
joints(*(MOVES + SCALED))
REST = {s: rest_dirs(ARM[s][:2], AT[ARM[s][2]]) for s, _ in SIDES}


def soft(p, t, T, beats, k=1., back=0.):
    """hair, fins and pearls follow the water"""
    w = 2 * pi * beats / T
    for i, n in enumerate(LOCKS):
        d = 1 if n.endswith('_L') else -1 if n.endswith('_R') else 0
        f = 'Front' in n
        a = w * t - .6 * i
        p.add(n, k * 4 * sin(a) + back * (.5 if f else 1), 0, k * 3 * sin(a - .8))
        p.add(n, 0, -d * k * (2 + 2 * sin(a - .4)), 0)
    for i, n in enumerate(EARS + FINS):
        d = 1 if n.endswith('_L') else -1
        p.add(n, 3 * k * sin(w * t - .7 * i), 0, (d if n[0] != 'D' else 1) * 7 * k * sin(w * t - .5 * i))
    for i, n in enumerate(PEARL):
        p.add(n, 1.6 * k * sin(w * t - 1.2 - i), 0, 0)


TI = 4.


def idle0(t):
    p = Pose()
    w = 2 * pi * t / TI
    p.add(BODY, 2 + 1.2 * sin(2 * w - .7), 1.5 * sin(w), 2.5 * sin(w - .5), (.04 * sin(w), 0, .28 + .13 * sin(2 * w)))
    p.add('Torso', 1.2 * sin(2 * w - 1.2), 0, 1.5 * sin(w - .8))
    yaw = track(t, (0, 0), (.25, 0), (.95, 26), (1.6, 24), (2.4, -24), (3.2, -26), (3.85, 0), (TI, 0))
    p.add('Head', -2 + 1.5 * sin(2 * w - 1.6), -yaw * .15, yaw)
    p.add('Eyebrows', 0, 0, 0, (0, 0, .03 * (pulse(t, .5, .9, 1.3, 1.7) + pulse(t, 2.2, 2.6, 3.0, 3.4))))
    wave(p, TAIL, t / TI, 3.2, 2, .65, 'x', -.6, .16)
    wave(p, TAIL, t / TI, 1.8, 1, .5, 'y', 0, .1)
    for n in FLUKE:
        p.add(n, 7 * sin(2 * w - 4.6), 0, 0)
    for s, d in SIDES:
        a = 2 * w - (.7 if d > 0 else 0)
        point_to(p, ARM[s][:2], REST[s], [(d * (.42 + .06 * sin(a)), -.10 + .06 * sin(a - .5), -.9), (d * (.34 + .08 * sin(a - .7)), -.42 + .07 * sin(a - 1), -.85)])
        p.add(ARM[s][2], 5 * sin(a - 1.4), 0, 0)
    soft(p, t, TI, 2)
    return p


def idle(t):
    p = idle0(t)
    blink(p, 'Eyelids', t, (.6, 2.0, 2.22, 3.5), .10)
    stream(p, BUB, t, TI, lambda q: AT['Torso'] + V((1.2 * sin(9.7 * q), -.2 + .8 * cos(7.3 * q), -1.2)), (0, 0, .9), 2.6, .95, 3, (.15, .15, .2), -.1)
    hide(p, DROP + ['Tail_Slash'])
    return p


TS = 1.6


def swim0(t):
    p = Pose()
    w = 2 * pi * t / TS
    b = 2 * w                                               # two beats of the tail for one stroke of the arms
    p.add(BODY, 62 + 4 * sin(b - .3), 0, 0, (0, 0, .15 + .10 * sin(b)))
    p.add('Torso', -4 - 4 * sin(b - .9))
    p.add('Head', -47 - 2 * sin(b - .5))
    for i, n in enumerate(TAIL):
        p.add(n, 1.5 + (7 + 2.0 * i) * sin(b - 1.3 - .62 * i), 0, 0)
    for n in FLUKE:
        p.add(n, 22 * sin(b - 5.4), 0, 0)
    for s, d in SIDES:
        u = t / TS % 1
        up = loop_path(u, (d * .22, -.30, .93), (d * .62, -.35, .70), (d * .95, -.15, .05), (d * .60, .05, -.80), (d * .42, -.45, -.75), (d * .34, -.85, .10))
        lo = loop_path(u, (d * .02, -.25, .97), (d * .45, -.45, .77), (d * .80, -.55, -.10), (d * .30, -.25, -.92), (-d * .10, -.95, -.20), (-d * .12, -.65, .75))
        point_to(p, ARM[s][:2], REST[s], [up, lo])
        p.add(ARM[s][2], 14 * sin(w - 1.5), 0, 0)
    soft(p, t, TS, 2, 1.4, 24)
    return p


def swim(t):
    p = swim0(t)
    blink(p, 'Eyelids', t, (.9,), .10)
    stream(p, BUB, t, TS, lambda q: swim0(q).point('Torso', AT['Torso'] + V((.8 * sin(40 * q), -.3, .5 * cos(31 * q)))), (0, 4.5, .6), .9, 1.0, 5, (.4, .4, .4), -.8)
    hide(p, DROP + ['Tail_Slash'])
    return p


TA, HIT = .75, .31


def spin(t):
    return track(t, (0, 0), (.13, -34), (.46, 366), (.56, 360), (TA, 360))


def attack0(t):
    p = blend(IDLE, Pose(), 0, MOVES)
    q = lambda *v: track(t, (0, 0), *v, (TA, 0))
    l, r, s = p[BODY]
    up = q((.13, 0), (.26, 1), (.38, 1))
    p[BODY] = (l + V((0, q((.13, .25), (HIT, -.55), (.44, -.35)), q((.13, -.12), (HIT, .55), (.44, .25)))), rot(0, 0, spin(t)) @ rot(q((.13, -8), (.27, 40), (.38, 36)), 0, 0) @ r, 1)
    p.add('Torso', q((.13, 5), (.28, -10), (.40, -8)), 0, q((.13, -16), (.30, 14), (.45, 4)))
    p.add('Head', q((.13, 4), (.28, -20), (.40, -14)), 0, q((.13, 26), (.24, 30), (.40, 0)))
    for i, n in enumerate(TAIL):
        k = track(t - .010 * i, (0, 0), (.13, -5), (.27, 13), (.38, 11), (.56, -2), (TA - .07, 0))
        p.add(n, k, 0, 0)
        p.add(n, 0, 0, track(t - .010 * i, (0, 0), (.13, 3), (.24, -8), (.34, 3), (.48, 2), (TA - .07, 0)))
    for n in FLUKE:
        p.add(n, q((.13, -14), (.26, 16), (HIT + .05, -20), (.52, 6)))
    k = pulse(t, .02, .13, .42, .66)
    for s, d in SIDES:                                      # arms out for the balance of the spin
        m = [AT[ARM[s][1]] - AT[ARM[s][0]], AT[ARM[s][2]] - AT[ARM[s][1]]]
        a = [(d * (.42 + 0), -.13, -.9), (d * .29, -.48, -.85)]
        b = [(d * .92, .10 * d, -.10), (d * .85, -.25, .25)]
        w = 0
        base = p[ARM[s][2]]
        old = {n: p[n] for n in ARM[s][:2]}
        z = Pose()
        point_to(z, ARM[s][:2], REST[s], b)
        for n in ARM[s][:2]:
            p[n] = (V(), old[n][1].to_quaternion().slerp(z[n][1].to_quaternion(), k).to_matrix(), 1)
    k = pulse(t, .14, .26, .42, .66)
    for i, n in enumerate(LOCKS):
        d = 1 if n.endswith('_L') else -1 if n.endswith('_R') else 0
        p.add(n, (12 if 'Front' not in n else -4) * k, 0, 0)
        p.add(n, 0, -16 * k - (4 * d * k), 0)
    for n in EARS + FINS:
        p.add(n, 0, 0, (-10 if n.endswith('_L') else 10) * k)
    return p


def attack(t):
    p = attack0(t)
    p.size('Eyelids', 0)
    now = p.point('Tail_6', AT['Tail_6'])
    c = p.point(BODY, AT[BODY])
    a = math.degrees(math.atan2(now.x - c.x, -(now.y - c.y)))
    g = track(t, (.19, 0), (.25, 1.0), (.36, 1.22), (.45, 0)) if t > .19 else 0
    p['Tail_Slash'] = (V((c.x, c.y, now.z)) - AT['Tail_Slash'], rot(0, 0, a - 36), V((g, g, max(g, 0))))
    hit = attack0(HIT).point('Tail_6', AT['Tail_6'] + V((0, .2, -.4)))
    burst(p, DROP, t, HIT - .02, hit, lambda j, z: (z.uniform(1, 9), z.uniform(-7, 1), z.uniform(-1, 6)), .36, 1.5, 4, 12, 3)
    burst(p, BUB, t, HIT, hit, lambda j, z: (z.uniform(-1, 5), z.uniform(-4, 1), z.uniform(.3, 3)), .36, 1.3, 6, -3, 2, align=False)
    return p


IDLE = idle(0)
result = make_actions('Mermaid', [('1_Mermaid_Idle', idle, TI, True), ('2_Mermaid_Swim', swim, TS, True), ('3_Mermaid_Attack', attack, TA, False)], MOVES, SCALED)
bpy.data.actions['3_Mermaid_Attack'].pose_markers.new('TailImpact').frame = 1 + round(HIT * FPS)
result['ground'] = [ground(FLUKE + ['Tail_6'], '1_Mermaid_Idle', 12), ground(FLUKE + ['Tail_6'], '2_Mermaid_Swim', 3), ground(FLUKE + ['Tail_6'], '3_Mermaid_Attack', 2)]
usar('1_Mermaid_Idle')