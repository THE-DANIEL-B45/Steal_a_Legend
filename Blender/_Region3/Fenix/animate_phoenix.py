"""Animations of the Phoenix (second version). 1_Phoenix_Idle, 4.8 s loop, in the air: climbs in slow motion with light beats, looks to both sides.
2_Phoenix_Fly, 1.6 s loop: two wing beats, stretched on the way down and loose on the way up, plumes streaming, trail of fire.
3_Phoenix_Attack, 0.75 s, in the air: wings up, then a burst of fire that stays in front of the beak. Starts and ends on frame 1 of the flight."""
FPS = 60
KIT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\_Kit\animation_kit.py"
exec(open(KIT, encoding="utf-8").read())
exec(open(KIT.replace('animation_kit', 'motion_kit'), encoding="utf-8").read())
BODY, SIDES = 'Anim_Corpo', (('Right', -1), ('Left', 1))
WJ = ('Arm', 'Forearm', 'Hand', 'Hand_Low')
WING = [f'Wing_{s}_{j}' for s, _ in SIDES for j in WJ]
LEGS = {s: [f'{s}_{j}' for j in ('Thigh', 'Shank', 'Tarsus', 'Foot')] for s, _ in SIDES}
TAIL = [[f'Tail_Plume_0{i}_{j}' for j in ('Base', 'Middle', 'Tip')] for i in (1, 2, 3)]
BREATH, EMBER, TRAIL, TUFT = ([f'{n}_{i:02}' for i in range(1, m + 1)] for n, m in (('Breath', 8), ('Ember', 14), ('Trail', 12), ('Burst', 16)))
BURST = TUFT + ['Burst_Core']
MOVES = [BODY, 'Torso', 'Neck', 'Neck_Upper', 'Head', 'Flame_Crest', 'Flame_Crest_Back', 'Beak_Upper', 'Beak_Lower'] + WING + sum(LEGS.values(), []) + sum(TAIL, [])
SCALED = ['Eyelids'] + BREATH + EMBER + TRAIL + BURST
clear_animations()
joints(*(MOVES + SCALED))
K, WS, SWEEP = .026, 1.22, .62


def PT(dx, sx, gy):
    return V((dx * K, (sx - 490) * K, (792 - gy) * K))


def WP(k, dx, gy):
    d = (dx - 20) * WS
    return PT(k * (17 + d), 462 + d * SWEEP, 652 + (gy - 650) * WS)


BEAK = PT(0, 394, 627)
PLANE = {s: V((SWEEP * k, -1, 0)).normalized() for s, k in SIDES}
SPREAD, HINGE = {}, {}
for s, k in SIDES:
    e = V((k, SWEEP, 0)).normalized()
    a = e * cos(rad(27)) + V((0, 0, sin(rad(27))))
    b = e * sin(rad(27)) - V((0, 0, cos(rad(27))))
    SPREAD[s] = basis(V((k, .06, 0)), V((0, 1, 0))) @ basis(a, b).transposed()      # rest wing -> open to the side, flat
    HINGE[s] = SPREAD[s].transposed() @ V((0, k, 0))                              # positive = the outer part hangs


def flap(p, s, k, hang, open_):
    """hang: bend of forearm and hand up and down; open_: turn in the plane of the wing (positive = raises the hand)"""
    for j, h, o in zip(WJ[1:], hang, open_):
        p.turn(f'Wing_{s}_{j}', turn(HINGE[s], h) @ turn(PLANE[s], k * o))


SRC = [('Tail_Plume_01_Tip', PT(-54, 712, 732)), ('Tail_Plume_02_Tip', PT(0, 800, 697)), ('Tail_Plume_03_Tip', PT(60, 754, 657)), ('Wing_Left_Hand', WP(1, 160, 606)), ('Tail_Plume_02_Middle', PT(0, 676, 735)), ('Wing_Right_Hand', WP(-1, 160, 606))]


# ================================================================ idle: hovers and climbs in slow motion
TI = 4.8
WI = 2 * pi / TI


def idle0(t):
    """two slow and light beats per loop; each one lifts the body, that sinks a little before the next"""
    p = Pose()
    w, b = WI * t, 2 * WI * t
    p.add(BODY, -20 - 2.5 * sin(b - .5), 1.5 * sin(w), 1.5 * sin(w + 1), (.10 * sin(w), .06 * cos(b), 3.45 - .38 * sin(b + .5)))
    yaw = track(t, (0, 0), (.3, 0), (1.05, 26), (1.85, 24), (2.7, -24), (3.6, -26), (4.45, 0), (TI, 0))
    p.add('Neck', 5 + 1.8 * sin(b - .9), 0, yaw * .22)
    p.add('Neck_Upper', 5 + 1.8 * sin(b - 1.3), 0, yaw * .30)
    p.add('Head', 8 + 1.6 * sin(b - 1.7), -yaw * .14, yaw * .48)
    late = track(t, (0, 0), (.35, 0), (.72, 1), (1.15, 0), (1.9, 0), (2.3, -1), (2.8, 0), (3.65, 0), (4.05, 1), (4.5, 0), (TI, 0))
    p.add('Flame_Crest', 3 * sin(b - 2) + 1.5 * sin(5 * w), 0, 2.5 * sin(3 * w) - 5 * late)      # the crest follows late
    p.add('Flame_Crest_Back', 4 * sin(b - 2.6) + 1.5 * sin(5 * w - .8), 0, 3 * sin(3 * w - .8) - 7 * late)
    p.add('Beak_Lower', 1 + 3 * sin(b))
    c = b - .22 * sin(b)
    lag = lambda d: sin(c - d)                              # > 0 on the way down, < 0 on the way up
    for s, k in SIDES:
        m = rot(0, -k * (17 + 21 * cos(c)), 0) @ rot(0, 0, k * (-4 - 6 * lag(.2))) @ rot(12 + 7 * lag(.1)) @ SPREAD[s]
        p.turn(f'Wing_{s}_Arm', m)
        flap(p, s, k, (6 - 9 * lag(.4), 5 - 13 * lag(.9), 4 - 11 * lag(1.1)), (-6 + 4 * lag(.4), -10 + 6 * lag(.6), -3 + 3 * lag(.7)))
        q = 4 * sin(b - 1.2 + .7 * k) + 1.5 * sin(w + k)
        for j, x in zip(LEGS[s], (24 + 5 * k, 6, 16, 26)):  # loose legs, one a little further back
            p.add(j, x + q, 0, 0)
    for i, l in enumerate(TAIL):
        wave(p, l, t / TI, 4.0, (2, 1, 1)[i], .8, 'z', i * 2.1, .4)
        for j, n in enumerate(l):
            p.add(n, (1, 0, -1)[i] + 4.5 * (1 + .35 * j) * sin(b - 1.2 - .75 * j - .5 * i))
    return p


def idle(t):
    p = idle0(t)
    blink(p, 'Eyelids', t, (.62, 2.2, 2.42, 4.0), .11, .04)
    stream(p, BREATH, t, TI, lambda q: idle0(q).point('Head', BEAK), (0, -.60, .55), 1.0, 1.3, 3, (.15, .15, .15), -.4, per=2, align=True)
    for l, z in ((EMBER, 1.1), (TRAIL, .55)):               # slow fire that falls from the tail and the wing tips while it climbs
        for j, n in enumerate(l):
            a, b = SRC[(j * 5 + (z < 1)) % 6]
            d = j * TI / len(l)
            stream(p, [n], (t - d) % TI, TI, lambda q: idle0((q + d) % TI).point(a, b), (0, .7, -.9), 1.5 if z > 1 else 1.0, z, 60 + j, (.35, .3, .3), -.3, per=2, align=1 if z > 1 else -1)
    hide(p, BURST)
    return p


# ================================================================ flight
TF = 1.6


def beat(p, b, power=1.):
    """one wing beat, b = 0 to 2 pi. 0: wings up; down to pi, stretched; then up again, loose, tips last"""
    c = b - .35 * sin(b)                                    # quicker on the way down
    lag = lambda d: sin(c - d)                              # > 0 on the way down, < 0 on the way up
    for s, k in SIDES:
        up = 16 + 40 * cos(c) * power
        m = rot(0, -k * up, 0) @ rot(0, 0, k * (4 - 10 * lag(.2))) @ rot(6 + 11 * lag(.1)) @ SPREAD[s]
        p.turn(f'Wing_{s}_Arm', m)
        flap(p, s, k, (11 - 15 * lag(.35), 9 - 20 * lag(.8), 8 - 16 * lag(.95)), (-10 + 6 * lag(.3), -16 + 9 * lag(.5), -4 + 4 * lag(.6)))


def flight(w, b):
    """body in the air; w = slow sway, b = wing beat"""
    p = Pose()
    p.add(BODY, 15 - 3 * sin(b - .4), 2 * sin(w), 1.2 * sin(w + 1), (.10 * sin(w), .10 * cos(b), 2.5 - .32 * sin(b - .15)))
    p.add('Neck', 14 + 2.2 * sin(b - .9))
    p.add('Neck_Upper', 8 + 2.2 * sin(b - 1.2), 0, 2 * sin(w))
    p.add('Head', -28 - 2.2 * sin(b - 1.1), -2 * sin(w), 3 * sin(w + 1))
    p.add('Flame_Crest', -12 + 4 * sin(b - 1.6), 0, 3 * sin(b + 1))
    p.add('Flame_Crest_Back', -8 + 5 * sin(b - 2.2), 0, 4 * sin(b + .2))
    p.add('Beak_Lower', 4 + 4 * sin(b))
    for s, k in SIDES:
        q = 3 * sin(b - 1 + (.8 if k > 0 else 0)) + 1.5 * sin(w)
        for j, x in zip(LEGS[s], (38, 18, 48, 14)):
            p.add(j, x + q, 0, 0)
    for i, c in enumerate(TAIL):
        wave(p, c, w / (2 * pi), 4.5, 1, .8, 'z', i * 2.1, .4)
        for j, n in enumerate(c):
            p.add(n, (-2, -5, -5)[i] + 4.5 * (1 + .3 * j) * sin(b - 1.0 - .75 * j - .5 * i))
    return p


def fly0(t):
    w = 2 * pi * t / TF
    p = flight(w, 2 * w)
    beat(p, 2 * w)
    return p


def trail(p, t):
    """fire that stays behind: tail, wing tips and beak"""
    stream(p, BREATH, t, TF, lambda q: fly0(q).point('Head', BEAK), (0, 3.0, .7), .5, 1.4, 3, (.3, .3, .3), -.5, align=True)
    for j, n in enumerate(TRAIL):
        a, b = SRC[j % 6]
        d = j * TF / 12
        stream(p, [n], (t - d) % TF, TF, lambda q: fly0((q + d) % TF).point(a, b), (0, 6.5, 0), .55, 1.0 if j % 6 not in (3, 5) else .6, 10 + j, (.5, .8, .5), per=2, align=-1)
    for j, n in enumerate(EMBER):
        a, b = SRC[(j * 5 + 1) % 6]
        d = j * TF / 14
        stream(p, [n], (t - d) % TF, TF, lambda q: fly0((q + d) % TF).point(a, b), (0, 5.0, .6), .75, 1.2, 40 + j, (1.2, 1.0, 1.2), 2., per=2, align=True)


def fly(t):
    p = fly0(t)
    p.size('Eyelids', 0)
    trail(p, t)
    hide(p, BURST)
    return p


# ================================================================ attack: a burst of fire that does not travel
TA, HIT = .75, .27


def attack0(t):
    b = track(t, (0, 0), (.16, -.25), (.38, pi * .92), (.52, pi * 1.08), (TA, 2 * pi))
    p = flight(0, b)
    beat(p, b, 1 + .15 * pulse(t, .02, .15, .25, .45))
    inh, hit = pulse(t, 0, .16, .18, HIT), pulse(t, .17, HIT, .50, .73)
    shake = sin(t * 95) * pulse(t, HIT - .02, HIT + .02, .42, .54)
    p.add(BODY, -20 * inh + 3 * hit, 0, 0, (0, .55 * inh - .75 * hit, .40 * inh - .35 * hit))
    p.add('Neck', -24 * inh + 12 * hit)
    p.add('Neck_Upper', -20 * inh + 10 * hit + .5 * shake)
    p.add('Head', 30 * inh - 14 * hit + .8 * shake)
    p.add('Beak_Lower', 34 * hit + 1.2 * shake)
    p.add('Beak_Upper', -14 * hit)
    p.add('Flame_Crest', 12 * inh - 22 * pulse(t, .20, .31, .46, .72))
    p.add('Flame_Crest_Back', 14 * inh - 18 * pulse(t, .22, .34, .48, .73))
    for i, c in enumerate(TAIL):
        for j, n in enumerate(c):
            q = t - .03 * j - .015 * i
            p.add(n, 7 * pulse(q, 0, .14, .17, .3) - (8 + i) * pulse(q, .2, .33, .43, .60))
    for s, k in SIDES:                                      # the talons come forward with the blow
        p.add(LEGS[s][0], -10 * inh - 34 * hit)
        p.add(LEGS[s][1], -12 * hit)
        p.add(LEGS[s][3], -24 * hit)
    return p


def attack(t):
    p = attack0(t)
    p.size('Eyelids', 0)
    q = attack0(HIT + .05)                                  # the place of the burst is fixed: it never leaves the beak
    o = q.point('Head', BEAK)
    f = (q.world('Head')[1] @ V((0, -1, -.30))).normalized()
    side = f.cross(V((0, 0, 1))).normalized()
    up = side.cross(f)
    r = V((0, -1, 0)).rotation_difference(f).to_matrix()
    at = o + f * 1.25
    c = track(t, (HIT - .03, 0), (HIT + .05, 1.35), (.40, 1.55), (.53, 0))
    p['Burst_Core'] = (at - AT['Burst_Core'], r @ rot(0, 230 * t, 0), c)
    g = random.Random(9)
    for j, n in enumerate(TUFT):                            # tongues that open like a flower around the core and stop
        a = 2.39996 * j
        z = 1 - 1.25 * (j + .5) / len(TUFT)
        e = math.sqrt(1 - z * z)
        d = (f * (z * .9 + .1) + side * cos(a) * e + up * sin(a) * e).normalized()
        t0, li, sz = HIT + .10 * g.random(), g.uniform(.25, .31), g.uniform(1.15, 1.6)
        x = (t - t0) / li
        if x <= 0 or x >= 1:
            p[n] = (V(), ID, 0)
            continue
        out = g.uniform(.75, 1.15) * (1 - (1 - x) ** 3)
        p[n] = (at + d * out + V((0, 0, .5 * x * x)) - AT[n], V((0, 0, 1)).rotation_difference(d).to_matrix() @ rot(0, 0, 57 * j + 120 * x), sz * ease(0, .22, x) * (1 - ease(.5, 1, x)))
    hide(p, TRAIL + BREATH)
    burst(p, EMBER, t, HIT + .02, at, lambda j, z: r @ V((z.uniform(-14, 14), z.uniform(-11, 0), z.uniform(-10, 13))), .36, 1.8, 4, 6, 5)
    burst(p, BREATH, t, .37, at, lambda j, z: r @ V((z.uniform(-6, 6), z.uniform(-3, 1), z.uniform(0, 7))), .28, 2.6, 5, -4, 5)
    e = Pose()                                              # the trail of the flight dies out at the start and is back at the end
    trail(e, t if t < .4 else t - TA + TF)
    k = 1 - ease(.10, .24, t) if t < .4 else ease(.66, TA, t)
    for n in TRAIL + (EMBER + BREATH if t < .26 or t > .69 else []):
        p[n] = (e[n][0], e[n][1], e[n][2] * k)
    return p


CLIPS = [('1_Phoenix_Idle', idle, TI, True), ('2_Phoenix_Fly', fly, TF, True), ('3_Phoenix_Attack', attack, TA, False)]
result = make_actions('Fenix', CLIPS, MOVES, SCALED)
a = fly(0)
result['attack from the flight'] = [seam(a, attack(x), MOVES + EMBER + TRAIL + BREATH) for x in (0, TA)]
m = bpy.data.actions['3_Phoenix_Attack'].pose_markers.new('FireBurst')
m.frame = int(round(HIT * FPS)) + 1
usar('1_Phoenix_Idle')
