"""Animations of the Ancient Djinn. 1_..._Idle, 5 s loop: six hands, each with its own gesture. 2_..._Levitate, 1.2 s loop.
3_..._Attack, 0.75 s: the three right palms burst (marker RightHandBurst), then the three left ones (LeftHandBurst)."""
FPS = 60
KIT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\_Kit\animation_kit.py"
exec(open(KIT, encoding="utf-8").read())
exec(open(KIT.replace('animation_kit', 'motion_kit'), encoding="utf-8").read())
names = lambda *b: sorted(o.name for o in bpy.data.objects if o.name.startswith(b))
BODY, SIDES = 'Anim_Corpo', (('Right', -1), ('Left', 1))
ARMS = [(s, d, j) for s, d in SIDES for j in (1, 2, 3)]
ARM = {(s, j): [f'Arm_{s}_Upper_{j:02}', f'Arm_{s}_Lower_{j:02}', f'Hand_{s}_{j:02}'] for s, _, j in ARMS}
FING = {(s, j): [f'{s}_{j:02}_{n}' for n in ('Thumb', 'Index', 'Middle', 'Ring', 'Little')] for s, _, j in ARMS}
SMOKE = ['Smoke_Base', 'Smoke_Mid', 'Smoke_Lower', 'Smoke_Tip']
PUFF = names('Smoke_Puff_')
PART = names('Magic_Particle_')
FX = names('Burst_', 'Ring_')
MOVES = [BODY, 'Spine', 'Chest', 'Head', 'Eye_Main', 'Upper_Lid', 'Eyebrow', 'Feather_Base', 'Feather_Tip', 'Earring_Right', 'Earring_Left', 'Lamp_Control', 'Lamp_Lid'] + sum(ARM.values(), []) + sum(FING.values(), []) + SMOKE + PUFF
SCALED = ['Eyelids'] + PART + FX
clear_animations()
joints(*(MOVES + SCALED))
DN = {k: V(bpy.data.objects[a[2]]['along']) for k, a in ARM.items()}
PL = {k: V(bpy.data.objects[a[2]]['palm']) for k, a in ARM.items()}
END = AT['Lamp_Lid'] + V((0, 0, .35))                       # where the smoke leaves the lamp


def fingers(p, k, curls, spread=0.):
    """curls: degrees towards the palm, from the thumb to the little finger; spread: degrees between the fingers"""
    ax = DN[k].cross(PL[k]).normalized()
    for i, n in enumerate(FING[k]):
        fan = (2.2, 1.2, .3, -.6, -1.6)[i] * spread
        th = Matrix.Rotation(rad(fan) * (1 if PL[k].cross(DN[k]).dot(V((0, -1, 0))) < 0 else -1), 3, PL[k])
        p.turn(n, th @ Matrix.Rotation(rad(curls[i]), 3, ax))


def smoke(p, t, T, beats, k=1., back=0.):
    w = 2 * pi * beats / T
    for i, n in enumerate(SMOKE):
        a = w * t - .95 * i
        p.add(n, k * 3.0 * sin(a + .6) + back * (.6, 1, 1, .5)[i], k * (2.5 + 1.8 * i) * sin(a), k * 5 * sin(a - .4))
    for i, n in enumerate(PUFF):
        a = 2 * pi * t / T + 1.7 * i
        p.add(n, 20 * sin(a), 0, 25 * cos(a), (.10 * sin(a), .08 * cos(a) + back * .035, .12 * sin(a + 1) + p[BODY][0].z))


def lamp(p, tilt=(0, 0, 0), dz=0.):
    """the lamp hangs from the end of the smoke, wherever it goes"""
    p['Lamp_Control'] = (V(), rot(*tilt), 1)
    e = p.point('Smoke_Tip', END)
    r = rot(*tilt)
    p['Lamp_Control'] = (e - (AT['Lamp_Control'] + r @ (END - AT['Lamp_Control'])) + V((0, 0, dz)), r, 1)


TI, FLOAT = 5., .34


def idle0(t):
    p = Pose()
    w = 2 * pi * t / TI
    p.add(BODY, 1.2 * sin(w), 1.4 * sin(w + 1), 2 * sin(w), (.05 * sin(w), 0, FLOAT + .10 * sin(2 * w)))
    p.add('Spine', 1.2 * sin(2 * w - .4), 0, 0)
    p.add('Chest', -1.5 * sin(2 * w - .7), 0, 1.5 * sin(w - .4), (0, 0, .015 * sin(2 * w)))
    yaw = track(t, (0, 0), (1.0, 17), (1.7, 16), (2.9, -18), (3.7, -16), (TI, 0))
    p.add('Head', 2 * sin(2 * w - 1), track(t, (0, 0), (1.1, 7), (1.8, 6), (3.0, -6), (3.7, -5), (TI, 0)), yaw)
    look = track((t + .18) % TI, (0, 0), (.8, .075), (1.7, .07), (2.6, -.08), (3.7, -.07), (4.8, 0), (TI, 0))
    p.add('Eye_Main', 0, 0, 0, (look, 0, -.012))
    p.add('Upper_Lid', 0, 0, 0, (0, 0, -.022 + .012 * sin(w)))
    p.add('Eyebrow', 0, 0, 0, (0, 0, .035 * pulse(t, 2.5, 2.9, 3.4, 3.8)))
    p.add('Feather_Base', 3 * sin(2 * w), 3 * sin(3 * w), 0)
    p.add('Feather_Tip', 5 * sin(2 * w - .8), 4 * sin(3 * w - .8), 0)
    for i, n in enumerate(('Earring_Right', 'Earring_Left')):
        p.add(n, 6 * sin(2 * w - 1 - i), 5 * sin(3 * w - i), 0)
    #        upper: forward, out     lower: bend       hand
    G = {('Left', 1): ((-14, 10), -38, 1), ('Left', 2): ((-14, 0), -36, 2), ('Left', 3): ((4, 3), -20, 1),
         ('Right', 1): ((-22, 14), -44, 2), ('Right', 2): ((-12, 0), -34, 1), ('Right', 3): ((-2, 4), -26, 2)}
    for m, (s, d, j) in enumerate(ARMS):
        (fw, out), bend, b = G[s, j]
        a = b * w + 1.3 * m
        u, l, h = ARM[s, j]
        p.add(u, fw + 4 * sin(a), -d * (out + 2.5 * sin(a - .5)), 0)
        p.add(l, bend + 6 * sin(a - .7), 0, d * 4 * sin(a))
        p.add(h, 5 * sin(a - 1.3), 0, 0)
    up = pulse(t, .5, 1.5, 2.3, 3.4)
    p.add(ARM['Left', 1][0], -16 * up, -8 * up, 0)          # left 1: rises, the hand opens and closes
    p.add(ARM['Left', 1][1], -26 * up, 0, 0)
    c = 22 + 26 * sin(2 * w)
    fingers(p, ('Left', 1), [c * .6] + [c + 5 * i for i in range(4)], 1)
    p.add(ARM['Left', 2][2], 16 * sin(3 * w), 0, 16 * cos(3 * w))        # left 2: the wrist draws circles, fingers spread
    fingers(p, ('Left', 2), [-8, -4 + 6 * sin(w), -6, -4, -2 + 6 * sin(w + 2)], 7 + 3 * sin(w))
    fingers(p, ('Left', 3), [12] + [18 + 20 * max(0, sin(2 * w - .8 * i)) for i in range(4)], 1)          # left 3: ripples
    c = 30 - 34 * cos(3 * w)
    fingers(p, ('Right', 1), [c * .7] + [c] * 4, 3 - 2 * cos(3 * w))     # right 1: opens and closes the palm
    two = pulse(t, 1.2, 1.7, 2.6, 3.2)
    fingers(p, ('Right', 2), [30, 34 - 44 * two, 36 - 44 * two, 42 + 8 * two, 46 + 8 * two], 1 + 2 * two)     # right 2: raises two fingers
    p.add(ARM['Right', 3][2], 0, 0, 22 * sin(2 * w + 1))    # right 3: sways from side to side
    fingers(p, ('Right', 3), [10] + [26 + 14 * sin(2 * w + 1 - .5 * i) for i in range(4)], 2)
    smoke(p, t, TI, 2)
    lamp(p, (2 * sin(w), 5 * sin(w + .8), 4 * sin(w)), .0)
    return p


def idle(t):
    p = idle0(t)
    blink(p, 'Eyelids', t, (.45, 2.35, 4.3), .13)
    stream(p, PART, t, TI, lambda q: V((2.0 * sin(9.7 * q), .9 * cos(7.3 * q), 2.6 + 1.0 * sin(5 * q))), (0, 0, .5), 2.6, .8, 3, (.1, .1, .12), -.02, spin=60)
    hide(p, FX)
    return p


TS = 1.2


def fly(t):
    p = Pose()
    w = 2 * pi * t / TS
    p.add(BODY, 24 + 2 * sin(w), 2.5 * sin(w + .6), 0, (0, -.35, .42 + .13 * sin(w)))
    p.add('Spine', 3 * sin(w - .5), 0, 0)
    p.add('Chest', 3 + 2 * sin(w - .8), 0, 3 * sin(w))
    p.add('Head', -23 - 3 * sin(w - .9), -2 * sin(w), 0)
    p.add('Eye_Main', 0, 0, 0, (0, 0, -.01))
    p.add('Upper_Lid', 0, 0, 0, (0, 0, -.015))
    p.add('Feather_Base', -14 + 4 * sin(w - .6), 3 * sin(w), 0)
    p.add('Feather_Tip', -13 + 7 * sin(w - 1.3), 4 * sin(w - .6), 0)
    for i, n in enumerate(('Earring_Right', 'Earring_Left')):
        p.add(n, 20 + 8 * sin(w - 1 - .3 * i), 0, 0)
    for m, (s, d, j) in enumerate(ARMS):
        a = w - .55 * j - (.5 if d > 0 else 0)
        u, l, h = ARM[s, j]
        p.add(u, (26, 14, 20)[j - 1] + 6 * sin(a), -d * ((16, 9, 6)[j - 1] + 3 * sin(a - .4)), 0)
        p.add(l, -(24, 30, 18)[j - 1] + 7 * sin(a - .7), 0, 0)
        p.add(h, 12 + 8 * sin(a - 1.3), 0, 0)
        fingers(p, (s, j), [8] + [14 + 5 * i + 9 * sin(a - 1.6 - .4 * i) for i in range(4)], 3)
    smoke(p, t, TS, 1, 1.7, 15)
    lamp(p, (24 + 8 * sin(w - 1.8), 5 * sin(w), 0), 0)
    blink(p, 'Eyelids', t, (.75,), .12)
    stream(p, PART, t, TS, lambda q: V((1.4 * sin(40 * q), 1.4, 2.2 + 1.2 * cos(31 * q))), (0, 3, .2), .7, .9, 5, (.4, .4, .4), 0, spin=90)
    hide(p, FX)
    return p


TA, HR, HL = .75, .24, .44
#          drawn back             extended, from the chest at rest
AIM = {1: ((1.50, -.10, 5.25), (1.50, -1.18, 5.15)), 2: ((1.30, -.20, 4.35), (.98, -1.42, 4.42)), 3: ((1.20, .10, 3.75), (1.28, -.62, 3.48))}


def reach(base, which):
    """copy of a pose with the six arms aimed, palms to the target"""
    p = Pose(base)
    for s, d, j in ARMS:
        q = AIM[j][which]
        at = p.point('Chest', V((q[0] * d, q[1], q[2])))
        k = (s, j)
        up = V((d * (.30, .05, .45)[j - 1], .10 if which else -.25, 1)).normalized()
        f = V((0, -1, .10)) if which else V((d * .2, -.8, -.5))
        R = basis(up, f) @ basis(DN[k], PL[k]).transposed()
        limb(p, *ARM[k], at, R, (d, .45, -.55), .9)
        for n in FING[k]:
            p[n] = (V(), ID, 1)
        fingers(p, k, [-14, -12, -10, -12, -14] if which else [16, 24, 26, 28, 30], 6 if which else 2)
    return p


def attack0(t):
    p = Pose(IDLE)
    for n in [BODY, 'Spine', 'Chest', 'Head'] + SMOKE:
        p[n] = IDLE.get(n, (V(), ID, 1))
    q = lambda *v: track(t, (0, 0), *v, (TA, 0))
    p.add(BODY, q((.10, -7), (HR, 7), (HL, 8), (.52, 6)), 0, q((.10, -5), (HR, 13), (.30, 12), (HL, -13), (.52, -11)), (0, q((.10, .14), (HR, -.16), (HL, -.20)), q((.10, -.05), (HR, .02), (HL, .03))))
    p.add('Chest', q((.10, -5), (HR, 4), (HL, 4)), 0, q((.10, -5), (HR, 12), (.30, 11), (HL, -12), (.52, -10)))
    p.add('Head', q((.10, 6), (HR, -9), (HL, -9), (.55, -6)), 0, q((.10, 8), (HR, -22), (.30, -20), (HL, 22), (.52, 18)))
    p.add('Eyebrow', 0, 0, 0, (0, 0, q((.12, -.03), (.5, -.03))))
    p.add('Feather_Base', q((.12, -6), (.28, 12), (.42, -6), (.54, 6)), 0, 0)
    p.add('Feather_Tip', q((.15, -8), (.32, 16), (.46, -10), (.58, 8)), 0, 0)
    for n in ('Earring_Right', 'Earring_Left'):
        p.add(n, q((.12, -10), (.30, 18), (.48, -8)), 0, 0)
    for i, n in enumerate(SMOKE):
        p.add(n, q((.12 + .01 * i, 5), (HR + .02 * i, -7), (.46, -5)), q((.18, 5), (.34, -8), (.52, 5)), 0)
    back, out = reach(p, 0), reach(p, 1)
    for s, d, j in ARMS:
        h = HR if s == 'Right' else HL
        w0 = track(t, (0, 0), (.09, 1), (h - .11, 1), (h, 1), (h + .07, 1), (TA - (.10 if d < 0 else .02), 0), (TA, 0))
        w1 = track(t, (0, 0), (h - .11, 0), (h, 1), (h + .09, 1), (min(h + .24, .70), .15), (TA - .02, 0), (TA, 0))
        for n in ARM[s, j] + FING[s, j]:
            z = (V(), ID, 1)
            a, b, c = (x.get(n, z)[1].to_quaternion() for x in (IDLE, back, out))
            r = a.slerp(b, w0).slerp(c, w1)
            p[n] = (V(), r.to_matrix(), 1)
    k = p[BODY][0].z - FLOAT
    for n in PUFF:
        p[n] = (p[n][0] + V((0, 0, k)), p[n][1], 1)
    lamp(p, (q((.14, 6), (.30, -8), (.50, -5)) + 2 * 0, 5 * sin(.8) + q((.22, -6), (.46, 7)), 0), 0)
    return p


def palm(p, s, j):
    k = (s, j)
    return p.point(ARM[k][2], AT[ARM[k][2]] + DN[k] * .24 + PL[k] * .12)


def attack(t):
    p = attack0(t)
    p.size('Eyelids', 0)
    for s, d, j in ARMS:
        h = HR if s == 'Right' else HL
        at = palm(p, s, j) + V((0, -.30, 0))
        dt = t - h
        live = -.10 < dt < .20
        g = track(dt, (-.10, 0), (-.03, .16), (0, .30), (.04, .62), (.09, .55), (.16, 0)) if live else 0
        p[f'Burst_{s}_{j:02}'] = (at, rot(0, 200 * t, 0), g)
        r = track(dt, (-.005, 0), (.08, .52), (.18, .80), (.19, 0)) if 0 < dt < .19 else 0
        f = 1 - ease(.08, .18, dt)
        p[f'Ring_{s}_{j:02}'] = (at + V((0, -.03, 0)), ID, V((r, r * max(f, .02), r)))
    for s, h, group in (('Right', HR, PART[:6]), ('Left', HL, PART[6:])):
        for j in (1, 2, 3):
            at = palm(attack0(h), s, j) + V((0, -.3, 0))
            burst(p, group[2 * j - 2:2 * j], t, h, at, lambda i, z: (z.uniform(-5, 5), z.uniform(-4, 1), z.uniform(-3, 5)), .28, 1.4, 4 + j, 2, 3.5, align=False)
    return p


IDLE = idle(0)
N = 'Ancient_Djinn'
result = make_actions('Ancient Djinn', [(f'1_{N}_Idle', idle, TI, True), (f'2_{N}_Levitate', fly, TS, True), (f'3_{N}_Attack', attack, TA, False)], MOVES, SCALED)
for n, h in (('RightHandBurst', HR), ('LeftHandBurst', HL)):
    bpy.data.actions[f'3_{N}_Attack'].pose_markers.new(n).frame = 1 + round(h * FPS)
result['ground'] = [ground(['Lamp_Control'], a.name, 4) for a in sorted(bpy.data.actions, key=lambda a: a.name)]
usar(f'1_{N}_Idle')