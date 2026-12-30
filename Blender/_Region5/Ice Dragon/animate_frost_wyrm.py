"""Animations of the Frost Wyrm. 1_FrostWyrm_Idle, 7 s loop: rests with folded wings, looks to both sides, opens and shakes the wings, cold breath.
2_FrostWyrm_Fly, 1.5 s loop: two wing beats with a trail of ice. 3_FrostWyrm_Attack, 0.75 s: ice breath without ever leaving the flight;
it starts and ends on the first frame of the flight, not of the idle."""
FPS = 60
KIT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\_Kit\animation_kit.py"
exec(open(KIT, encoding="utf-8").read())
exec(open(KIT.replace('animation_kit', 'motion_kit'), encoding="utf-8").read())
BODY, SIDES = 'Anim_Corpo', (('R', -1), ('L', 1))
LEGS = {(n, s): [f'{n}Leg_{s}_{j}' for j in ('Upper', 'Lower', 'Foot')] for n in ('Front', 'Rear') for s, _ in SIDES}
WJ = ('Root', '01', 'Tip', '02', '03')
WING = [f'Wing_{s}_{j}' for s, _ in SIDES for j in WJ]
TAIL, NECK = [f'Tail_0{i}' for i in range(1, 7)], [f'Neck_0{i}' for i in (1, 2, 3)]
FRAG, MIST, SPARK, TRAIL = ([f'{n}_{i:02}' for i in range(1, m + 1)] for n, m in (('Ice_Fragment', 14), ('Cold_Mist', 10), ('Ice_Spark', 10), ('Frost_Trail', 6)))
BREATH = ['Breath_Core', 'Breath_Shards', 'Breath_Impact', 'Mouth_Glow']
MOVES = [BODY, 'Body', 'Chest', 'Head', 'Jaw_Lower', 'Horn_L', 'Horn_R'] + NECK + sum(LEGS.values(), []) + WING + TAIL
SCALED = ['Eyelids'] + FRAG + MIST + SPARK + TRAIL + BREATH
clear_animations()
joints(*(MOVES + SCALED + ['IceBreath_Attachment']))
K = .0195
PT = lambda k, q: V((k * q[0] * K, (q[1] - 1035) * K, (497 - q[2]) * K))
FAN = {s: ((PT(k, (112, 1172, 166)) - PT(k, (88, 1002, 238))).cross(PT(k, (116, 1184, 354)) - PT(k, (88, 1002, 238)))).normalized() for s, k in SIDES}
MOUTH = AT['IceBreath_Attachment']
CLOSED = -21.                                                # the jaw is modelled open


def fold(p, f):
    """1 = the wing closes like a fan and rests against the flank"""
    for s, k in SIDES:
        for j, a in (('Tip', 32), ('02', 14), ('03', -3)):
            p.turn(f'Wing_{s}_{j}', turn(FAN[s], a * f))
        p.turn(f'Wing_{s}_01', rot(-16 * f, 0, 0))
        p.turn(f'Wing_{s}_Root', rot(0, 0, k * 10 * f) @ rot(0, -k * 17 * f, 0) @ rot(-25 * f, 0, 0))


def stand(p, off=None):
    for key, l in LEGS.items():
        limb(p, *l, AT[l[2]] + (off or {}).get(key, V()), ID)


TI = 7.
WI = 2 * pi / TI
REST = {('Rear', s): V((k * .12, -.55, 0)) for s, k in SIDES}


def spread(t):
    return track(t % TI, (0, 0), (3.9, 0), (4.8, 1), (5.45, .94), (6.6, 0), (TI, 0))


def idle0(t):
    p = Pose()
    br, o = sin(3 * WI * t), spread(t)
    p.add(BODY, -9 + .6 * br - 2.5 * o, .6 * sin(WI * t), 0, (.03 * sin(WI * t), .10, -.62 + .04 * br + .12 * o))
    p.add('Chest', -1.2 * br)
    yaw = track(t, (0, 0), (.4, 0), (1.3, 31), (2.0, 30), (2.9, -29), (3.5, -30), (4.4, 0), (TI, 0))
    nod = track(t, (0, 0), (1.3, 4), (2.0, -3), (2.9, 4), (3.6, -2), (4.6, -5), (5.5, -2), (6.6, 0), (TI, 0))
    p.add('Neck_01', 5 + 1.2 * br + nod * .3, 0, yaw * .22)
    p.add('Neck_02', 3 + 1.4 * sin(3 * WI * t - .5) + nod * .3, 0, yaw * .24)
    p.add('Neck_03', nod * .3, 0, yaw * .22)
    p.add('Head', 1 + nod * .4 + 1.2 * sin(3 * WI * t - 1), -yaw * .14, yaw * .32)
    p.add('Jaw_Lower', CLOSED + 9 + 4.5 * sin(3 * WI * t + .6) + 6 * o)
    env = pulse(t, 4.65, 4.9, 5.25, 5.6)
    fold(p, 1 - .78 * o)
    for s, k in SIDES:
        q = sin(3 * WI * t - .5)
        sh = lambda l: env * sin(2 * pi * 6 * (t - 4.65) - l)
        p.add(f'Wing_{s}_Root', 0, -k * (1.6 * q + 12 * o + 3.0 * sh(0)), 0)
        p.add(f'Wing_{s}_01', 0, -k * 2.6 * sh(.5), 0)
        for j, l in (('Tip', 1.3), ('02', 1.1), ('03', .9)):
            p.turn(f'Wing_{s}_{j}', turn(FAN[s], -1.2 * sin(3 * WI * t - .9) - 2.0 * sh(l)))
            p.add(f'Wing_{s}_{j}', 0, -k * 3.4 * sh(l), 0)
        p.add('Horn_' + s, 1.0 * sin(2 * WI * t + k), 0, 0)
    p.add('Tail_01', 14.5)
    p.add('Tail_02', 8)
    p.add('Tail_03', 1)
    p.add('Tail_04', -3)
    p.add('Tail_05', 2)
    wave(p, TAIL, t / TI, 5.0, 2, .55, 'z', 0, .15)
    wave(p, TAIL, t / TI, .7, 3, .6, 'x', .5, .1)
    stand(p, REST)
    return p


EDGES = [('Wing_L_02', (124, 1150, 250)), ('Dorsal_Crystals', (0, 1010, 330)), ('Wing_R_02', (-124, 1150, 250)), ('Tail_06', (0, 1280, 430)), ('Wing_L_03', (110, 1160, 320)), ('Chest', (-46, 985, 345)), ('Wing_R_03', (-110, 1160, 320)), ('Dorsal_Crystals_Back', (0, 1075, 345))]
SRC = [(n, V((q[0] * K, (q[1] - 1035) * K, (497 - q[2]) * K))) for n, q in EDGES]
for n, _ in SRC:
    AT.setdefault(n, O[n].matrix_world.translation.copy())


def idle(t):
    p = idle0(t)
    blink(p, 'Eyelids', t, (.9, 2.4, 3.9, 5.9))
    hide(p, TRAIL + BREATH + SPARK + FRAG)
    for j, n in enumerate(FRAG[:10]):                         # splinters fall and vanish before the ground
        a, b = SRC[j % 8]
        t0 = (4.95 + .06 * j) if j % 2 == 0 else TI * j / 10 * .62
        dt = (t - t0) % TI
        if dt > 1.2:
            continue
        c = idle0(t0).point(a, b)
        fall = math.sqrt(max(.1, c.z - .15) / 3.2)
        life = min(1.1, fall)
        k = 1 if b.x >= 0 else -1
        p[n] = (c + V((k * .25 * dt, .10 * dt, -3.2 * dt * dt)) - AT[n], rot(160 * dt, 90 * dt * k, 0), 0 if dt > life else ease(0, .08, dt) * (1 - ease(life * .6, life, dt)))
    out = lambda q: idle0(q).point('Head', MOUTH + V((0, -.25, 0)))
    stream(p, MIST, t, TI, out, (0, -.95, -.10), 1.5, 1.0, 3, (.18, .18, .16), -.22, per=2, spin=20)
    stream(p, SPARK[:5], t, TI, out, (0, -1.0, 0), 1.3, .8, 8, (.35, .25, .3), .2, per=2, spin=60)
    return p


TF = 1.5


def fly0(t, slow=1):
    """slow: sways of the body for each cycle of two beats"""
    p = Pose()
    w, b = 2 * pi * slow * t / TF, 4 * pi * t / TF
    up = lambda lag: cos(b - lag + .35 * sin(b - lag))
    p.add(BODY, 8 + 2.5 * cos(b - 1.1), 1.8 * sin(w), 0, (.08 * sin(w), 0, 2.0 - .30 * sin(b - .5)))
    p.add('Chest', -3 + 1.5 * cos(b - 1.3))
    p.add('Neck_01', 13 - 1.6 * cos(b - 1.4))
    p.add('Neck_02', 9 - 1.4 * cos(b - 1.6), 0, 1.5 * sin(w))
    p.add('Neck_03', -7 - 1.0 * cos(b - 1.8))
    p.add('Head', -17 - 1.2 * cos(b - 2.0), -1.6 * sin(w), 0)
    p.add('Jaw_Lower', CLOSED + 7 + 2.5 * sin(b))
    for s, k in SIDES:
        p.add('Horn_' + s, 1.2 * sin(b - 1), 0, 0)
        p.add(f'Wing_{s}_Root', 8 + 9 * sin(b - .2), -k * (-7 + 30 * up(0)), -k * (30 + 6 * sin(b)))
        p.add(f'Wing_{s}_01', 0, -k * (1 + 10 * up(.55)), -k * 5 * sin(b - .5))
        for j, a, l, q in (('Tip', 12, .95, 1), ('02', 11, 1.1, .5), ('03', 8, 1.25, 0)):
            p.turn(f'Wing_{s}_{j}', turn(FAN[s], (-3 + 5 * sin(b - .8)) * q) @ rot(0, -k * a * up(l), 0))
    for (n, s), l in LEGS.items():
        q = 3 * sin(b - 1 + (.8 if s == 'L' else 0))
        for j, x in zip(l, (30, -58, 46) if n == 'Front' else (46, -40, 52)):
            p.add(j, x + q, 0, 0)
    p.add('Tail_01', 5)
    wave(p, TAIL, t / TF, 5.0, slow, .6, 'z', 0, .15)
    wave(p, TAIL, t / TF, 2.4, 2, .7, 'x', -1, .12)
    return p


def fly(t):
    p = fly0(t)
    p.size('Eyelids', 0)
    hide(p, BREATH)
    lag = lambda d, e: (lambda q: fly0((q + d) % TF).point(*e))
    for j, n in enumerate(FRAG):
        d = (j * 5 % 14) * TF / 14
        stream(p, [n], (t - d) % TF, TF, lag(d, SRC[j % 8]), (0, 3.4, -.6), .85, 1.0 if j % 4 else 1.5, 10 + j, (.5, .5, .4), 2.0, per=1 if j % 4 == 0 else 2 if j % 3 else 1, spin=240)
    for j, n in enumerate(MIST):
        d = (j * 3 % 10) * TF / 10
        stream(p, [n], (t - d) % TF, TF, lag(d, SRC[(3, 1, 7)[j % 3]]), (0, 3.0, 0), .85, .95, 30 + j, (.4, .4, .3), -.2, spin=30)
    for j, n in enumerate(SPARK):
        d = (j * 7 % 10) * TF / 10
        stream(p, [n], (t - d) % TF, TF, lag(d, SRC[(j * 3 + 2) % 8]), (0, 4.2, 0), .7, 1.1, 50 + j, (.7, .6, .6), 0, per=2, spin=160)
    for j, n in enumerate(TRAIL):
        d = j * TF / 6
        stream(p, [n], (t - d) % TF, TF, lag(d, SRC[(3, 0, 2, 3, 4, 6)[j]]), (0, 6.0, 0), .5, 1.4, 70 + j, (.1, .4, .1), 0, per=2, align=True)
    return p


TA = .75


def attack0(t):
    p = fly0(t, 2)                                           # the wings keep the rhythm of the flight: exactly one beat
    op = track(t, (0, 0), (.10, 1), (.45, 1), (.56, 0), (TA, 0))
    push = track(t, (0, 0), (.10, 1), (.42, .85), (.66, 0), (TA, 0))
    shake = op * sin(2 * pi * 17 * t) * .7
    p.add(BODY, -3 * push, 0, 0, (0, -.30 * push + .16 * pulse(t, .10, .2, .45, .7), 0))
    p.add('Neck_01', 7 * push)
    p.add('Neck_02', 4 * push)
    p.add('Neck_03', -4 * push + shake)
    p.add('Head', -9 * push + shake)
    p.add('Jaw_Lower', op * (27 + 1.5 * sin(2 * pi * 13 * t)))
    return p


def attack(t):
    p = attack0(t)
    p.size('Eyelids', 0)
    hide(p, FRAG + MIST + SPARK + TRAIL + BREATH)
    a, q = p.world('Head')
    m = a + q @ (MOUTH + V((0, .05, .02)) - AT['Head'])
    f = V((0, -1, -.16)).normalized()
    r = V((0, -1, 0)).rotation_difference(f).to_matrix()
    glow = pulse(t, .02, .10, .45, .56)
    p['Mouth_Glow'] = (m + V((0, .12, 0)) - AT['Mouth_Glow'], r, 1.15 * glow)
    L = track(t, (.08, 0), (.20, 1.0), (.42, 1.05), (.54, .25))
    W = track(t, (.08, 0), (.18, 1.0), (.44, 1.0), (.53, 0)) * (1 + .09 * sin(2 * pi * 15 * t))
    on = W > .08
    p['Breath_Core'] = (m + f * (0 if t < .42 else 34 * (t - .42)) - AT['Breath_Core'], r, V((W, L, W)) if on else 0)
    p['Breath_Shards'] = (m + f * (0 if t < .42 else 36 * (t - .42)) - AT['Breath_Shards'], r @ rot(0, 420 * t, 0), V((W * 1.05, L * 1.03, W * 1.05)) if on else 0)
    end = m + f * 5.3
    p['Breath_Impact'] = (end - AT['Breath_Impact'], r @ rot(0, -260 * t, 0), track(t, (.18, 0), (.26, 1.15), (.44, 1.3), (.53, .7), (.58, 0)))
    for i, (names, t0, life, v, spread, size) in enumerate(((MIST, .10, .36, 14, 3.2, 1.8), (SPARK, .10, .28, 18, 4.0, 1.9), (FRAG, .12, .34, 16, 4.2, 1.6))):
        for j, n in enumerate(names):
            z = random.Random(100 * i + j)
            dt = t - (t0 + .32 * j / len(names))
            if 0 < dt < life:
                d = f * v * z.uniform(.8, 1.1) + V((z.uniform(-1, 1) * spread, 0, z.uniform(-1, 1) * spread))
                p[n] = (m + d * dt - AT[n], rot(200 * dt * (-1) ** j, 260 * dt, 0), size * z.uniform(.7, 1.1) * ease(0, .10, dt) * (1 - ease(life * .55, life, dt)))
    return p


result = make_actions('Frost Wyrm', [('1_FrostWyrm_Idle', idle, TI, True), ('2_FrostWyrm_Fly', fly, TF, True), ('3_FrostWyrm_Attack', attack, TA, False)], MOVES, SCALED)
result['seam 3_FrostWyrm_Attack'] = (seam(fly0(0), attack0(0), MOVES), seam(fly0(0), attack0(TA), MOVES), 'with the flight')
bpy.data.actions['3_FrostWyrm_Attack'].pose_markers.new('IceBreathStart').frame = 1 + round(.10 * FPS)
bpy.data.actions['3_FrostWyrm_Attack'].pose_markers.new('IceBreathEnd').frame = 1 + round(.45 * FPS)
LOW = [l[2] for l in LEGS.values()] + ['Tail_Crystal'] + TAIL + [n for n in WING if n[-1] in '23' or n.endswith('Tip')]
result['low'] = [ground([x], '1_FrostWyrm_Idle', 20) for x in ('Tail_Crystal', 'Wing_L_Tip', 'Wing_L_02', 'Wing_L_03')]
result['ground'] = [ground(LOW, '1_FrostWyrm_Idle', 12), ground(LOW, '2_FrostWyrm_Fly', 6), ground(LOW, '3_FrostWyrm_Attack', 6)]
usar('1_FrostWyrm_Idle')