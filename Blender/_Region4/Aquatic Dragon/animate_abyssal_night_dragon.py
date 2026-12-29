"""Animations of the Abyssal Night Dragon. 1_..._Idle, 4.5 s loop. 2_..._Swim, 1.5 s loop: the body waves like a snake and the four legs paddle.
3_..._Attack, 0.75 s: a full spin, the tail whips the front at 0.38 s (marker TailImpact)."""
FPS = 60
KIT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\_Kit\animation_kit.py"
exec(open(KIT, encoding="utf-8").read())
exec(open(KIT.replace('animation_kit', 'motion_kit'), encoding="utf-8").read())
BODY, SIDES = 'Anim_Corpo', (('R', -1), ('L', 1))
LEGS = {(n, s): [f'{n}Leg_{s}_Upper', f'{n}Leg_{s}_Lower', f'{n}Foot_{s}'] for n in ('Front', 'Rear') for s, _ in SIDES}
SPINE = ['Spine_01', 'Spine_02', 'Spine_03']
TAIL = ['Tail_Base'] + [f'Tail_{i:02}' for i in range(1, 6)] + ['Tail_Fin']
GILLS = [f'Gill_{s}_{i:02}' for s, _ in SIDES for i in (1, 2, 3)]
SAIL = [f'Dorsal_Fin_{i:02}' for i in range(1, 6)]
BUB, SPK = [f'Bubble_{i:02}' for i in range(1, 11)], [f'Spark_{i:02}' for i in range(1, 11)]
MOVES = [BODY] + SPINE + ['Neck_Base', 'Neck', 'Head', 'Jaw'] + sum(LEGS.values(), []) + TAIL + GILLS + SAIL
SCALED = ['Eyelids', 'Tail_Slash', 'Shockwave'] + BUB + SPK
clear_animations()
joints(*(MOVES + SCALED))
REST = rest_dirs(TAIL, AT['Tail_Fin'] + V((.55, -1.1, .3)))


def fins(p, t, T, beats, k=1.):
    """gills and sail wave with the water. beats: whole number of waves per loop"""
    w = 2 * pi * beats / T
    for s, d in SIDES:
        for i in (1, 2, 3):
            a = w * t - .7 * i + (.5 if d > 0 else 0)
            p.add(f'Gill_{s}_{i:02}', 5 * k * sin(a), 4 * k * sin(a - .8) * d, 7 * k * sin(a - .4) * d)
    for i, n in enumerate(SAIL):
        p.add(n, 0, 6 * k * sin(w * t - .7 * i), 0)


def stand(p, off=None):
    for key, l in LEGS.items():
        limb(p, *l, AT[l[2]] + (off or {}).get(key, V()), ID)


TI = 4.5
WI = 2 * pi / TI


def idle0(t):
    p = Pose()
    br = sin(2 * WI * t)
    p.add(BODY, .5 * br, 1.0 * sin(WI * t), .8 * sin(WI * t), (.06 * sin(WI * t), 0, -.05 + .05 * br))
    yaw = track(t, (0, 0), (.25, 0), (1.0, 30), (1.75, 28), (2.6, -28), (3.4, -30), (4.15, 0), (TI, 0))
    nod = track(t, (0, 0), (1.0, 5), (1.6, -3), (2.6, 4), (3.3, -4), (4.15, 0), (TI, 0))
    p.add('Spine_01', .8 * br)
    p.add('Neck_Base', nod * .3 + 1.2 * br, 0, yaw * .25)
    p.add('Neck', nod * .3 + 1.0 * sin(2 * WI * t - .6), 0, yaw * .35)
    p.add('Head', nod * .4, -yaw * .22, yaw * .40)
    p.add('Jaw', 1.2 + 1.2 * sin(2 * WI * t - .4))
    fins(p, t, TI, 2)
    wave(p, TAIL, t / TI, 4.5, 1, .55, 'z', 0, .22)
    stand(p)
    return p


def idle(t):
    p = idle0(t)
    blink(p, 'Eyelids', t, (.62, 2.1, 2.32, 3.75))
    stream(p, BUB, t, TI, lambda q: AT['Head'] + V((1.7 * sin(9.7 * q), 1.4 + 2.2 * cos(7.3 * q), -1.2)), (0, 0, 1.1), 2.6, 1.0, 3, (.15, .15, .2), -.1)
    hide(p, SPK + ['Tail_Slash', 'Shockwave'])
    return p


TS = 1.5


def swim0(t):
    p = Pose()
    w = 2 * pi * t / TS
    side = lambda lag: sin(w - lag)
    p.add(BODY, 3 + 2 * sin(2 * w), 3.5 * side(.6), 7 * side(0), (-.10 * side(.5), 0, 1.5 + .12 * sin(2 * w - .6)))
    p.add('Spine_01', 0, 0, 0)
    p.add('Spine_02', 0, 0, -9 * side(.7) - 7 * side(0) * .2)
    p.add('Spine_03', 0, 0, -11 * side(1.4))
    p.add('Neck_Base', 13 + 1.5 * sin(2 * w - .5), 0, -4.5 * side(.2))        # the neck leans forward, the head keeps its aim
    p.add('Neck', 9 + 1.5 * sin(2 * w - .9), 0, -3 * side(.4))
    p.add('Head', -22 - 2 * sin(2 * w - .9), 2 * side(.4), 1.5 * side(.6))
    p.add('Jaw', 1 + 1 * sin(2 * w))
    fins(p, t, TS, 1, 1.7)
    for n in GILLS:
        p.add(n, -9, 0, 0)
    base = rot(3) @ rot(0, 0, 7 * side(0) - 9 * side(.7) - 11 * side(1.4))
    dirs = [heading(-(8 + 6.2 * i) * side(1.9 + .62 * i), track(i, (0, -16), (2, -3), (6, 5)) + 3 * sin(2 * w - .5 * i)) for i in range(7)]
    aim(p, TAIL, REST, dirs, base)
    for (n, s), l in LEGS.items():                          # each leg pulls back stretched and comes forward folded, one after the other
        ph = {('Front', 'L'): 0, ('Rear', 'R'): .9, ('Front', 'R'): pi, ('Rear', 'L'): pi + .9}[n, s]
        a = w - ph
        k = 1 if s == 'L' else -1
        up, fwd = max(0, cos(a)), sin(a)
        if n == 'Front':
            x = (6 - 38 * fwd, -26 - 34 * up, 40 + 34 * fwd + 14 * up)
        else:
            x = (32 + 30 * -fwd, 16 + 34 * up, 34 - 22 * fwd)
        p.add(l[0], x[0], -k * (8 + 5 * fwd), 0)
        p.add(l[1], x[1])
        p.add(l[2], x[2])
    return p


def swim(t):
    p = swim0(t)
    p.size('Eyelids', 0)
    at = [AT['Head'] + V((0, -.9, .6)), AT['Spine_03'] + V((.9, 0, .2)), AT['Spine_01'] + V((-.9, -.5, -.6))]
    stream(p, BUB, t, TS, lambda q: swim0(q).point('Spine_02', at[int(q * 13) % 3]), (0, 4.4, .9), .95, 1.1, 5, (.6, .5, .4), -1.2, per=1)
    hide(p, SPK + ['Tail_Slash', 'Shockwave'])
    return p


TA, HIT = .75, .38
C0 = AT[BODY]


def spin(t):
    return track(t, (0, 0), (.11, -28), (.24, 95), (HIT, 196), (.50, 275), (.66, 360), (TA, 360))


def attack0(t):
    p = blend(IDLE, Pose(), 0, MOVES)
    a = spin(t)
    v = (spin(t + .01) - spin(t - .01)) / .02 if .01 < t < TA - .01 else 0         # degrees per second
    k = pulse(t, .06, .22, .46, .66)
    low = pulse(t, 0, .10, .13, .22)
    p[BODY] = (p[BODY][0] + V((0, 0, .42 * k - .22 * low)), rot(0, 0, a) @ rot(-3 * k) @ p[BODY][1], 1)
    p.add('Spine_02', 0, 0, -v * .006)                       # the hind part stays behind the turn, then overtakes it
    p.add('Spine_03', 0, 0, -v * .008)
    p.add('Neck_Base', 6 * k, 0, v * .008)
    p.add('Neck', 0, 0, v * .008)
    p.add('Head', -4 * k, 0, v * .010)
    p.add('Jaw', 5 * k)
    cur = {n: p[n][1].copy() for n in TAIL}
    late = track(t, (0, 0), (.11, 9), (.24, -20), (.33, -9), (HIT + .02, 7), (.50, 8), (.66, -3), (TA, 0))
    lift = track(t, (0, 0), (.12, 8), (HIT, 4), (.6, 2), (TA, 0))
    aim(p, TAIL, REST, [heading(late * (i + 1) * .62, lift * (2 if i < 3 else .6)) for i in range(7)])
    for n in TAIL:
        q = cur[n].to_quaternion().slerp(p[n][1].to_quaternion(), track(t, (0, 0), (.15, 1), (.47, 1), (.73, 0), (TA, 0)))
        p[n] = (V(), q.to_matrix(), 1)
    for s, d in SIDES:
        for i in (1, 2, 3):
            p.add(f'Gill_{s}_{i:02}', 6 * k, 0, -v * .022)
    for i, n in enumerate(SAIL):
        p.add(n, 0, v * .02, 0)
    m = rot(0, 0, a)
    for key, l in LEGS.items():                             # the feet turn with the body, in a small jump
        foot = AT[l[2]]
        o = V((foot.x - C0.x, foot.y - C0.y, 0))
        at = V((C0.x, C0.y, foot.z + .55 * k)) + m @ (o * (1 + .12 * k))
        limb(p, *l, at, m @ rot(14 * k))
    return p


def attack(t):
    p = attack0(t)
    p.size('Eyelids', 0)
    a = spin(t)
    tip = attack0(HIT).point('Tail_Fin', AT['Tail_Fin'] + V((.9, -1.6, .5)))
    s = pulse(t, .20, .30, .40, .60)
    p['Tail_Slash'] = (V((C0.x, C0.y, 2.25)) - AT['Tail_Slash'], rot(0, 0, a + 90 + 6), s * (.80 + .12 * ease(.2, .5, t)))
    g = track(t, (HIT - .03, 0), (HIT + .06, 1.0), (HIT + .20, 1.7), (HIT + .21, 0))
    f = 1 - ease(HIT + .08, HIT + .20, t)
    q = V((0, tip.y - .1, 2.2))
    p['Shockwave'] = (q - AT['Shockwave'], rot(0, 50 * t, 0), V((g * max(f, .02), g * f, g * max(f, .02))))
    burst(p, SPK, t, HIT - .01, q, lambda j, z: (z.uniform(-8, 8), z.uniform(-7, 1), z.uniform(-3, 8)), .34, 1.5, 4, 8, 3)
    burst(p, BUB, t, HIT, q, lambda j, z: (z.uniform(-3.5, 3.5), z.uniform(-3, 1), z.uniform(.5, 4)), .36, 1.3, 6, -3, 2, align=False)
    return p


IDLE = idle(0)
N = 'Abyssal_Night_Dragon'
result = make_actions('Abyssal Night Dragon', [(f'1_{N}_Idle', idle, TI, True), (f'2_{N}_Swim', swim, TS, True), (f'3_{N}_Attack', attack, TA, False)], MOVES, SCALED)
bpy.data.actions[f'3_{N}_Attack'].pose_markers.new('TailImpact').frame = 1 + round(HIT * FPS)
FEET = [l[2] for l in LEGS.values()]
result['ground'] = [ground(FEET + TAIL, f'1_{N}_Idle', 12), ground(FEET + TAIL, f'3_{N}_Attack', 3)]
usar(f'1_{N}_Idle')
