"""Animations of the Fire Dragon (second version). 1_Fire_Dragon_Idle, 4.8 s loop: wings folded, looks to both sides.
2_Fire_Dragon_Fly, 1.6 s loop: two wing beats; the wing is stretched on the way down and folds on the way up.
3_Fire_Dragon_Attack, 0.75 s, in the air: breathes in with the wings up, then spits fire while they come down. Starts and ends on frame 1 of the flight."""
FPS = 60
KIT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\_Kit\animation_kit.py"
exec(open(KIT, encoding="utf-8").read())
exec(open(KIT.replace('animation_kit', 'motion_kit'), encoding="utf-8").read())
BODY, SIDES = 'Anim_Corpo', (('Right', -1), ('Left', 1))
LEGS = {(n, s): [f'{n}_{s}_{j}' for j in ('Upper', 'Lower', 'Foot')] for n in ('Front', 'Rear') for s, _ in SIDES}
WING = [f'Wing_{s}_{j}' for s, _ in SIDES for j in ('Arm', 'Forearm', 'Finger_2', 'Finger_1')]
TAIL = [f'Tail_{i}' for i in range(1, 6)]
EMBER = [f'Ember_{i:02}' for i in range(1, 11)]
FIRE = [f'Fire_Breath_{i:02}' for i in range(1, 17)]
MOVES = [BODY, 'Torso', 'Neck_Base', 'Neck_Upper', 'Head', 'Jaw'] + sum(LEGS.values(), []) + WING + TAIL
SCALED = ['Eyelids', 'Tail_Flame', 'Throat_Fire'] + EMBER + FIRE
clear_animations()
joints(*(MOVES + SCALED))
K = .023
PT = lambda s, q: V((s * q[0] * K, (q[1] - 1000) * K, (452 - q[2]) * K))
SH, EL, T1, T3 = (24, 976, 292), (62, 1026, 253), (121, 1222, 256), (98, 1082, 324)
FLAME, MOUTH, THROAT = PT(1, (0, 1244, 372)), PT(1, (0, 882, 279)), PT(1, (0, 912, 262))
SPREAD, HINGE = {}, {}
for s, k in SIDES:
    a, b = PT(k, T1) - PT(k, SH), PT(k, T3) - PT(k, SH)
    SPREAD[s] = basis(V((k, .22, .04)), V((0, 1, -.06))) @ basis(a, b).transposed()      # rest wing -> open to the side, almost flat
    up = SPREAD[s].transposed() @ V((0, 0, 1))
    for j in ('Forearm', 'Finger_2', 'Finger_1'):
        x = V(O[f'Wing_{s}_{j}']['axis'])
        HINGE[s, j] = x * (-1 if x.cross(PT(k, T1) - AT[f'Wing_{s}_{j}']).dot(up) > 0 else 1)      # positive = the outer part hangs


def flex(p, s, fore, f2, f1):
    for j, a in (('Forearm', fore), ('Finger_2', f2), ('Finger_1', f1)):
        p.turn(f'Wing_{s}_{j}', turn(HINGE[s, j], a))


def flame(p, t, T, k=1.):
    w = 2 * pi / T
    a = 1 + k * (.08 * sin(4 * w * t) + .05 * sin(7 * w * t + 1))
    p.size('Tail_Flame', V((a, 1 + k * .12 * sin(5 * w * t + 2), a)))


# ================================================================ idle
TI = 4.8
WI = 2 * pi / TI
FOLD = globals().get('FOLD', dict(arm=(-14, 0, -4), flex=(62, -118, 112)))


def idle0(t):
    p = Pose()
    br = sin(2 * WI * t)
    p.add(BODY, .5 * br, .8 * sin(WI * t), .8 * sin(WI * t), (.05 * sin(WI * t), 0, -.05 + .05 * br))
    yaw = track(t, (0, 0), (.3, 0), (1.05, 32), (1.8, 30), (2.65, -30), (3.6, -32), (4.4, 0), (TI, 0))
    nod = track(t, (0, 0), (1.0, 5), (1.7, -3), (2.7, 4), (3.5, -3), (4.4, 0), (TI, 0))
    p.add('Neck_Base', nod * .3 + 1.2 * br, 0, yaw * .28)
    p.add('Neck_Upper', nod * .4 + 1.0 * sin(2 * WI * t - .6), 0, yaw * .32)
    p.add('Head', 4 + nod * .5, -yaw * .15, yaw * .42)
    p.add('Jaw', -15 + 4 * sin(2 * WI * t - .4))
    for s, k in SIDES:
        q, h = sin(2 * WI * t - .5), sin(2 * WI * t - .9)
        x, y, z = FOLD['arm']
        p.turn(f'Wing_{s}_Arm', rot(x, -k * (y + 2.5 + 2.5 * q), k * z))
        a, b, c = FOLD['flex']
        flex(p, s, a - 2.5 * h, b + 4 * h, c - 4 * h)
    wave(p, TAIL, t / TI, 5.5, 1, .55, 'z', 0, .2)
    wave(p, TAIL, t / TI, 1.6, 2, .6, 'x', .5, .1)
    lift = lambda a, h: h * sin(pi * ease(a, a + .45, t))
    off = {('Front', 'Left'): V((0, 0, lift(2.0, .14))), ('Rear', 'Right'): V((0, 0, lift(3.7, .10)))}
    for key, l in LEGS.items():
        limb(p, *l, AT[l[2]] + off.get(key, V()), ID)
    return p


def idle(t):
    p = idle0(t)
    blink(p, 'Eyelids', t, (.75, 2.25, 2.48, 4.0))
    flame(p, t, TI)
    stream(p, EMBER, t, TI, lambda q: idle0(q).point('Tail_5', FLAME), (0, .5, 1.3), 1.4, 1.0, 3, (.4, .4, .3), -.3, align=True)
    hide(p, FIRE + ['Throat_Fire'])
    return p


# ================================================================ flight
TF = 1.6


def beat(p, b, power=1., glide=0.):
    """one wing beat, b = 0 to 2 pi. 0: wings up; down to pi, stretched; then up again, folded, tips last.
    power = strength; glide 1 = wings open and still"""
    c = b - .35 * sin(b)                                    # quicker on the way down
    lag = lambda d: sin(c - d)                              # > 0 on the way down, < 0 on the way up
    for s, k in SIDES:
        up = 20 + 38 * cos(c) * power
        pitch = -17 + 9 * lag(.1)                                # front edge low on the way down, high on the way up
        sweep = 5 - 9 * lag(.2)                             # reaches forward on the way down, drawn back on the way up
        m = rot(0, -k * (up * (1 - glide) + 10 * glide), 0) @ rot(0, 0, k * sweep) @ rot(pitch) @ SPREAD[s]
        p.turn(f'Wing_{s}_Arm', m)
        g = 1 - glide
        flex(p, s, (22 - 18 * lag(.35)) * g, (9 - 21 * lag(.75)) * g, (7 - 18 * lag(1.1)) * g)


def flight(w, b):
    """body in the air; w = slow sway, b = wing beat"""
    p = Pose()
    p.add(BODY, 7 - 3 * sin(b - .4), 2 * sin(w), 1.2 * sin(w + 1), (.10 * sin(w), .10 * cos(b), 2.4 - .30 * sin(b - .15)))
    p.add('Neck_Base', 14 + 2.2 * sin(b - .9))
    p.add('Neck_Upper', 12 + 2.4 * sin(b - 1.2), 0, 2 * sin(w))
    p.add('Head', -26 - 2.2 * sin(b - 1.1), -2 * sin(w), 3 * sin(w + 1))
    p.add('Jaw', -16 + 3 * sin(b))
    for (n, s), l in LEGS.items():
        q = 3 * sin(b - 1 + (.8 if s == 'Left' else 0)) + 2 * sin(w)
        for j, x in zip(l, (30, -58, 50) if n == 'Front' else (34, 30, 38)):
            p.add(j, x + q, 0, 0)
    wave(p, TAIL, w / (2 * pi), 5.5, 1, .7, 'z', 0, .2)
    for i, n in enumerate(TAIL):
        p.add(n, -3 + 2.6 * (1 + .15 * i) * sin(b - 1.2 - .7 * i))
    return p


def fly0(t):
    w = 2 * pi * t / TF
    p = flight(w, 2 * w)
    beat(p, 2 * w)
    return p


def trail(p, t):
    stream(p, EMBER, t, TF, lambda q: fly0(q).point('Tail_5', FLAME), (0, 5, .3), .6, 1.4, 3, (.6, .5, .6), 1., per=2, align=True)


def fly(t):
    p = fly0(t)
    p.size('Eyelids', 0)
    flame(p, t, TF, 1.3)
    trail(p, t)
    hide(p, FIRE + ['Throat_Fire'])
    return p


# ================================================================ attack: fire from the mouth
TA, FIRE0, FIRE1 = .75, .265, .49


def attack0(t):
    b = track(t, (0, 0), (.17, -.25), (.40, pi * .92), (.52, pi * 1.08), (TA, 2 * pi))
    p = flight(0, b)
    beat(p, b, 1 + .12 * pulse(t, .02, .15, .25, .45))
    inh, hit = pulse(t, 0, .17, .18, .27), pulse(t, .17, .27, .53, .74)
    shake = sin(t * 95) * pulse(t, FIRE0, FIRE0 + .03, .46, .54)
    p.add(BODY, -13 * inh + 5 * hit, 0, 0, (0, .55 * inh - .75 * hit, .35 * inh - .45 * hit))
    p.add('Neck_Base', -20 * inh + 9 * hit)
    p.add('Neck_Upper', -22 * inh + 10 * hit + .5 * shake)
    p.add('Head', 26 * inh - 21 * hit + .8 * shake)
    p.add('Jaw', -9 * inh + 34 * hit + 1.2 * shake)
    for j, n in enumerate(TAIL):
        q = t - .03 * j
        p.add(n, 6 * pulse(q, 0, .15, .18, .3) - 6 * pulse(q, .2, .34, .46, .62))
    for (n, s), l in LEGS.items():
        if n == 'Front':
            p.add(l[0], 14 * inh - 26 * hit)
            p.add(l[2], -18 * hit)
        else:
            p.add(l[0], -8 * inh + 8 * hit)
    return p


def breath(t):
    """where the fire leaves the mouth, and its direction"""
    p = attack0(t)
    a, r = p.world('Head')
    return a + r @ (MOUTH - AT['Head']), (r @ V((0, -.90, -.42))).normalized()


def attack(t):
    p = attack0(t)
    p.size('Eyelids', 0)
    flame(p, 0, TF, 1.3)
    l, r, z = p['Tail_Flame']
    p['Tail_Flame'] = (l, r, z * (1 + .30 * pulse(t, .1, .3, .45, .72)))
    p.size('Throat_Fire', .9 * pulse(t, .07, .22, .46, .56) * (1 + .12 * sin(t * 80)))
    g = random.Random(5)
    for j, n in enumerate(FIRE):                            # the breath: tufts that leave the mouth small and open into a cone
        t0 = FIRE0 + (FIRE1 - FIRE0) * j / len(FIRE)
        q, li = [g.uniform(-1, 1) for _ in range(3)], .235 * g.uniform(.92, 1.06)
        x = (t - t0) / li
        if x <= 0 or x >= 1:
            p[n] = (V(), ID, 0)
            continue
        o, d = breath(t0)
        side = d.cross(V((0, 0, 1))).normalized()
        now = d * 34 + side * q[0] * 3.4 + side.cross(d) * q[1] * 3.0
        dt = x * li
        at = o + now * dt * (1 - .22 * x) + V((0, 0, 1.1 * x * x))
        size = (.24 + 1.95 * x ** .8) * (1 - ease(.72, 1, x)) * (1 + .15 * q[2])
        p[n] = (at - AT[n], V((0, 0, 1)).rotation_difference(-now).to_matrix() @ rot(0, 0, 57 * j + 260 * dt), size)
    o, d = breath(.36)                                      # sparks where the fire arrives; the tail's own sparks before and after
    burst(p, EMBER, t, .36, o + d * 6.2, lambda j, z: d * 5 + V((z.uniform(-9, 9), z.uniform(-6, 3), z.uniform(0, 9))), .30, 2.0, 4, 14, 3)
    for n in EMBER:
        l, r3, z = p[n]
        p[n] = (V((l.x, l.y, max(l.z, .1 - AT[n].z))), r3, z)
    if t < .30 or t > .66:
        e = Pose()
        trail(e, t if t < .3 else t - TA + TF)
        k = 1 - ease(.12, .28, t) if t < .3 else ease(.66, TA, t)
        for n in EMBER:
            p[n] = (e[n][0], e[n][1], e[n][2] * k)
    return p


MARK = 'FireBreath'
CLIPS = [('1_Fire_Dragon_Idle', idle, TI, True), ('2_Fire_Dragon_Fly', fly, TF, True), ('3_Fire_Dragon_Attack', attack, TA, False)]
result = make_actions('Fire Dragon', CLIPS, MOVES, SCALED)
a, b = fly(0), [attack(x) for x in (0, TA)]
result['attack from the flight'] = [seam(a, q, MOVES + ['Tail_Flame'] + EMBER) for q in b]
m = bpy.data.actions['3_Fire_Dragon_Attack'].pose_markers.new(MARK)
m.frame = int(round((FIRE0 + .06) * FPS)) + 1
result['ground'] = [ground([l[2] for l in LEGS.values()], '1_Fire_Dragon_Idle', 12)]
usar('1_Fire_Dragon_Idle')
