"""Animations of the Ifrit. 1_Ifrit_Idle, 6 s loop: warming up on the spot, weight from hoof to hoof, looking left then right.
2_Ifrit_Run, 0.6 s loop: goat hops with both legs, on the spot. 3_Ifrit_Attack, 0.75 s: the right hand rises (0.15), sparks burst from
its palm (0.30, marker PalmBurst) and it comes back (0.30)."""
FPS = 60
KIT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\_Kit\animation_kit.py"
exec(open(KIT, encoding="utf-8").read())
exec(open(KIT.replace('animation_kit', 'motion_kit'), encoding="utf-8").read())
names = lambda *b: sorted(o.name for o in bpy.data.objects if o.name.startswith(b) and o.type == 'MESH')
BODY, SIDES, K = 'Anim_Corpo', (('R', -1), ('L', 1)), .0121
FINGERS = ('Index_', 'Middle_', 'Ring_', 'Little_')
FLAME = names('Flame_')
EMB, SPARK, STREAK, FRAG, TRAIL, GLOW = names('Ember_'), names('Spark_'), names('Streak_'), names('Fragment_'), names('Trail_'), names('Palm_Glow_')
MOVES = [BODY, 'Hips', 'Spine', 'Chest', 'Neck', 'Head', 'Hair_Front', 'Beard_Main', 'Beard_01', 'Beard_02', 'Beard_03', 'Cloth_Front', 'Cloth_Back_01', 'Cloth_Back_02', 'Cloth_Back_03']
for s, _ in SIDES:
    MOVES += [n + s for n in ('Thigh_', 'Shin_', 'Hock_', 'Hoof_', 'Shoulder_', 'UpperArm_', 'Forearm_', 'Hand_', 'Thumb_', 'Ear_', 'Earring_', 'Hair_Side_', 'Skirt_Front_', 'Skirt_Back_') + FINGERS]
SCALED = ['Eyelids'] + FLAME + EMB + SPARK + STREAK + FRAG + TRAIL + GLOW
clear_animations()
joints(*(MOVES + SCALED))
TOE = {s: V((d * 33 * K, -24 * K, 0)) for s, d in SIDES}
HEEL = {s: V((d * 33 * K, 17 * K, 0)) for s, d in SIDES}
PALM = V((-86 * K, -6 * K, 122 * K))


def leg(p, s, d, foot=(0, 0, 0), pitch=0., hock=0.):
    """foot: how far the hoof is from its rest place; pitch: toe down; hock: lean of the cannon bone. The hoof turns over its toe or its heel"""
    m, pv = rot(pitch), (TOE if pitch >= 0 else HEEL)[s]
    a = pv + V(foot) + m @ (AT['Hoof_' + s] - pv)
    h = rot(hock)
    limb(p, 'Thigh_' + s, 'Shin_' + s, 'Hock_' + s, a + h @ (AT['Hock_' + s] - AT['Hoof_' + s]), h, (d * .25, -1, .1), .8)
    p['Hoof_' + s] = (V(), h.transposed() @ m, 1)
    _, q = p.world('Thigh_' + s)
    v = q @ (AT['Shin_' + s] - AT['Thigh_' + s])
    lift = math.degrees(math.atan2(-v.y, -v.z)) - 33            # how far the thigh rises in front, more than at rest
    p.add('Skirt_Front_' + s, -4 - 1.0 * max(0, lift) - .1 * min(0, lift), d * -3, 0)
    return lift


def fire(p, t, T, k=1., back=0., rate=2.4):
    """every group of flames flickers on its own; back: degrees blown backwards"""
    for i, n in enumerate(FLAME):
        a, b = 2 * pi * round(T * (rate + .55 * (i % 4))) / T, 2 * pi * round(T * (rate * 1.7 + .4 * (i % 3))) / T
        f = 1.9 * i
        g = .55 if 'Head' in n or 'Back_01' in n else 1.
        bk = back * (.55 if 'Palm' in n or 'Cloth' in n or 'Shoulder' in n else .45 if 'Back' in n else 1)
        p.add(n, k * g * 5 * sin(a * t + f) - bk, k * g * 6 * sin(b * t + 2 * f), k * g * 4 * sin(a * t + 3 * f))
        u = k * (.07 * sin(b * t + f) + .04 * sin(a * t + 2 * f))
        p.size(n, V((1 - .5 * u, 1 - .5 * u + .010 * bk, 1 + u)))


def embers(p, t, T, k=1.):
    """each ember rises, swings and fades around its place"""
    for i, n in enumerate(EMB):
        q = (t / T * k + i * .381) % 1
        p[n] = (V((.10 * sin(2 * pi * q + i), .06 * cos(2 * pi * q + i), (q - .5) * .95)), rot(0, 0, 360 * q), 1.15 * min(1, 3.2 * sin(pi * q)))


def fx(p, ns):
    """these pieces were placed in the world: takes the movement of the body out of them"""
    a, q = p.world(BODY)
    for n in ns:
        l, r, s = p[n]
        p[n] = (q.transposed() @ (AT[n] + l - a) + AT[BODY] - AT[n], q.transposed() @ r, s)


def hair(p, w, k=1., back=0.):
    """w: phase of the sway"""
    p.add('Beard_Main', 1.6 * k * sin(w) + back * .25, 0, 0)
    for i, n in enumerate(('Beard_01', 'Beard_02', 'Beard_03')):
        p.add(n, k * 4 * sin(w - .7 - .3 * i) + back, 0, k * 2 * sin(w - i))
    p.add('Hair_Front', k * 1.2 * sin(w - .4), 0, 0)
    for s, d in SIDES:
        p.add('Hair_Side_' + s, k * 2 * sin(w - .6), d * k * 2.5 * sin(w - .5), 0)
        p.add('Ear_' + s, 0, d * k * 5 * sin(w - .3), 0)
        p.add('Earring_' + s, k * 13 * sin(w - 1.1) + back * .5, 0, 0)


def scarf(p, w, k=1., lift=0.):
    for i in range(3):
        p.add('Cloth_Back_%02d' % (i + 1), lift * (1, .5, .4)[i] + k * (3, 5, 7)[i] * sin(w - .9 * i), 0, k * (2, 4, 6)[i] * sin(w - .9 * i + 1))


def hand(p, s, d, curl=0., spread=0.):
    """curl: degrees towards the palm"""
    for i, n in enumerate(FINGERS):
        p.add(n + s, (1.5, .5, -.5, -1.5)[i] * -spread, -d * -curl * (1 + .12 * i), 0)
    p.add('Thumb_' + s, -spread * .8, d * -curl * .5, 0)


TI, STEP = 6., .5


def idle0(t):
    p = Pose()
    i, u = int(t / STEP + 1e-9), (t / STEP) % 1
    A = 1 + .9 * pulse(t, 3.0, 3.5, 4.5, 5.0)                   # the stronger hops
    up = sin(pi * u) ** 2
    sway = sin(pi * t / STEP)                                   # + = over the left leg
    w = 2 * pi * t / STEP
    p.add(BODY, 0, 0, 0, (.115 * sway, 0, -.115 + .085 * A * up))
    p.add('Hips', 3 + 1.5 * sin(w), -3.0 * sway, 3 * sway)
    p.add('Spine', 5 + 2.0 * sin(w - .5) + 2 * (A - 1), 2.5 * sway, -2 * sway)
    p.add('Chest', 2 + 1.6 * sin(w - .9), 2.0 * sway, -4 * sway)
    yaw = track(t, (0, 0), (.45, 0), (.85, 34), (1.35, 32), (1.95, -34), (2.5, -32), (3.0, 0), (TI, 0))
    p.add('Neck', 0, 0, .35 * yaw)
    p.add('Head', -5 + 1.8 * sin(w - 1.3), -2.5 * sway + .10 * yaw, .65 * yaw + 2 * sway)
    blink(p, 'Eyelids', t, (.55, 1.65, 4.2))
    for s, d in SIDES:
        lifted = (i % 2 == 0) == (s == 'R')
        z = sin(pi * ease(.10, .92, u)) if lifted else 0.
        hop = max(0, A - 1.35) * .16 * sin(pi * ease(.2, .8, u))        # in the strong hops the other hoof leaves the ground too
        leg(p, s, d, (0, -.10 * z, .20 * A * z + hop * (not lifted)), 26 * z, 26 * z - 4)
        o = d * sway                                            # the arm goes forward with the opposite leg
        p.add('Shoulder_' + s, 0, -d * (3 + 5 * up * A * .6), 0)
        p.add('UpperArm_' + s, -8 - 13 * o * A * .8, -d * (3 + 4 * up), 0)
        p.add('Forearm_' + s, -34 - 9 * o - 6 * up, 0, 0)
        p.add('Hand_' + s, 4 * sin(w - 1), 0, 0)
        hand(p, s, d, 5 + 5 * sin(w - .5 + d))
        p.add('Skirt_Back_' + s, -2 * sin(w - .6), 0, 0)
    p.add('Cloth_Front', -9 - 4 * sin(w - .7), 0, 3 * sway)
    scarf(p, 2 * pi * t / (2 * STEP), 1., -3)
    hair(p, w, .8 * A)
    fire(p, t, TI)
    embers(p, t, TI, 3)
    hide(p, SPARK + STREAK + FRAG + TRAIL + GLOW)
    return p


TR, TC = .6, .22                                                # one hop; time on the ground
DIP = .30
GR = DIP * pi / TC * 2 / (TR - TC)


def run0(t):
    p = Pose()
    w = 2 * pi * t / TR
    c = t / TC
    f = (t - TC) / (TR - TC)
    z = -DIP * sin(pi * c) if c <= 1 else .5 * GR * (t - TC) * (TR - t)
    air = sin(pi * f) if c > 1 else 0.
    load = sin(pi * c) if c <= 1 else 0.
    p.add(BODY, 0, 0, 0, (0, 0, -.06 + z))
    lean = track(t, (0, 14), (TC * .55, 24), (TC, 20), (TC + .16, 10), (TR, 14))
    p.add('Hips', lean * .5, 0, 0)
    p.add('Spine', lean * .55 + 5 * load, 0, 0)
    p.add('Chest', lean * .45 + 5 * load, 0, 0)
    p.add('Neck', -lean * .5, 0, 0)
    p.add('Head', -lean * .75 - 6 * load + 3 * sin(w - 1), 0, 0)
    for s, d in SIDES:
        o = .018 * d                                            # the left hoof lands a moment before the right one
        q = (t + o) % TR
        if q <= TC:
            g = q / TC
            foot, pitch, hock = V((0, -.38 + .95 * g, 0)), 42 * ease(.62, 1, g), -16 * sin(pi * min(1, g * 1.15)) + 34 * ease(.6, 1, g)
        else:
            g = (q - TC) / (TR - TC)
            foot = V((0, track(g, (0, .57), (.18, .74), (.72, -.30), (1, -.38)), track(g, (0, 0), (.38, .72), (.62, .72), (1, 0))))
            pitch = track(g, (0, 42), (.25, 78), (.6, 40), (1, 0))
            hock = track(g, (0, 34), (.25, 62), (.6, 34), (1, 0))
        leg(p, s, d, foot, pitch, hock)
        sw = track(t, (0, -26), (TC * .5, 22), (TC, 34), (TC + .17, -30), (TR, -26))          # arms thrown forward and up in the air
        p.add('Shoulder_' + s, 0, -d * (6 + 12 * air), 0)
        p.add('UpperArm_' + s, sw, -d * (10 + 10 * air), 0)
        p.add('Forearm_' + s, -42 - 16 * air + 10 * load, 0, 0)
        p.add('Hand_' + s, 8 * sin(w - 1.4), 0, 0)
        hand(p, s, d, 4 - 12 * air + 8 * load, 3 * air)
        p.add('Skirt_Back_' + s, 8 + 9 * sin(w - 2.6), 0, 0)
    p.add('Cloth_Front', -18 + 14 * sin(w - 2.2), 0, 0)
    scarf(p, w - 1.2, 1.1, 14)
    hair(p, w - 1.6, 1.2, 9)
    p['Eyelids'] = (V(), ID, 0)
    fire(p, t, TR, 1., 27 + 6 * sin(w - 1.5), 3.4)
    src = [('Head', V((0, .45, 3.7))), ('Hand_R', PALM), ('Hand_L', V((-PALM.x, PALM.y, PALM.z))), ('Chest', V((0, .3, 2.1)))]
    for j, (n0, pt) in enumerate(src):
        at = lambda q, n0=n0, pt=pt: SRC[n0][int(round((q % TR) * FPS)) % int(TR * FPS)] if SRC else pt
        stream(p, TRAIL[j::4], t, TR, at, (0, 4.6, .5), .46, 1.9, 5 + j, (.35, .8, .5), 0, .15, align=True)
        stream(p, EMB[j::4], t, TR, at, (0, 4.2, .8), .54, 1.5, 15 + j, (.8, .9, .8), .8, .12, spin=500)
        stream(p, SPARK[j:12:4], t, TR, at, (0, 5.0, 1.0), .44, 1.0, 25 + j, (1.1, 1.0, 1.1), 1., .12, spin=700)
    hide(p, SPARK[12:] + STREAK + FRAG + GLOW)
    if SRC:
        fx(p, TRAIL + EMB + SPARK[:12])
    return p


SRC = {}
tmp = {n: [] for n in ('Head', 'Hand_R', 'Hand_L', 'Chest')}
for f in range(int(TR * FPS)):                                  # where the fire is in each frame of the hop, for its trail
    q = run0(f / FPS)
    for n, pt in (('Head', V((0, .45, 3.7))), ('Hand_R', PALM), ('Hand_L', V((-PALM.x, PALM.y, PALM.z))), ('Chest', V((0, .3, 2.1)))):
        tmp[n].append(q.point(n, pt))
SRC = tmp
TA, HIT = .75, .15
OPEN = rot(-6) @ Matrix(((0, -1, 0), (-1, 0, 0), (0, 0, -1)))   # palm to the front, fingers up


def attack0(t):
    p = idle0(0)
    k = track(t, (0, 0), (HIT, 1), (.45, 1), (TA, 0))
    kick = pulse(t, HIT - .01, HIT + .04, HIT + .05, .34)       # recoil
    a = Pose(p)
    a.add(BODY, 0, 0, 0, (0, -.05, -.05))
    a.add('Spine', 2, 0, 10)
    a.add('Chest', 0, 0, 17)
    a.add('Neck', 0, 0, -9)
    a.add('Head', -3, -4, -16)
    a.add('UpperArm_L', 22, -8, 0)
    a.add('Forearm_L', -18, 0, 0)
    p = blend(p, a, k, MOVES)
    p.add(BODY, 0, 0, 0, (0, .05 * kick, .02 * kick))
    p.add('Spine', -5 * kick, 0, 0)
    p.add('Head', 4 * kick, 0, 0)
    q = Pose(p)
    limb(q, 'UpperArm_R', 'Forearm_R', 'Hand_R', (-.92, -.74 + .12 * kick, 2.04 + .05 * kick), OPEN, (-.8, .2, -1), 1.)
    for i, n in enumerate(FINGERS):
        q.turn(n + 'R', rot((14, 5, -5, -15)[i], 24, 0))
    q.turn('Thumb_R', rot(26, 10, 0))
    arm = ['UpperArm_R', 'Forearm_R', 'Hand_R', 'Thumb_R'] + [n + 'R' for n in FINGERS]
    m = blend(p, q, k, arm)
    for n in arm:
        p[n] = m[n]
    for s, d in SIDES:
        leg(p, s, d, hock=-4)
        p['Skirt_Front_' + s] = idle0(0)['Skirt_Front_' + s]
    late = track(t, (0, 0), (HIT, .3), (.26, 1), (TA, 0))
    p.add('Beard_01', -9 * late, 0, 0)
    p.add('Beard_02', -7 * late, 0, 0)
    p.add('Beard_03', -7 * late, 0, 0)
    for n in FLAME:
        p[n] = (V(), ID, 1)
    fire(p, t, TA, 1., 12 * late, 2.4)
    embers(p, t, TA, 1)
    P = p.point('Hand_R', PALM) + V((0, -.03, 0))
    for n in GLOW:
        p[n] = (V(), ID, 0)
    p['Palm_Glow_R'] = (P - AT['Palm_Glow_R'], rot(0, 500 * t, 0), track(t, (0, 0), (.05, .15), (HIT, 1.0), (HIT + .05, 1.45), (.40, .75), (.62, 0), (TA, 0)))
    cone = lambda lo, hi, w: lambda j, r: V((math.tan(rad(r.uniform(-w, w))), -1, math.tan(rad(r.uniform(-w * .8, w))) + .12)) * r.uniform(lo, hi)
    for j, t0 in enumerate((HIT, .20, .27)):
        burst(p, SPARK[j::3], t, t0, P, cone(6, 15, 44), .42, 1.75, 3 + j, 3., 4.6, align=False)
        burst(p, STREAK[j::3], t, t0, P, cone(9, 17, 36), .32, 1.5, 13 + j, 1., 5.0, align=True)
        burst(p, FRAG[j::3], t, t0, P, cone(4, 10, 40), .44, 1.7, 23 + j, 6., 4.4, align=False)
    hide(p, TRAIL)
    fx(p, SPARK + STREAK + FRAG + ['Palm_Glow_R'])
    p['Eyelids'] = (V(), ID, 0)
    return p


result = make_actions('Ifrit', [('1_Ifrit_Idle', idle0, TI, True), ('2_Ifrit_Run', run0, TR, True), ('3_Ifrit_Attack', attack0, TA, False)], MOVES, SCALED)
for a, k in (('3_Ifrit_Attack', (('PalmBurst', HIT), ('SparksEnd', .45))), ('2_Ifrit_Run', (('HoofStrike', 0), ('TakeOff', TC)))):
    for n, x in k:
        bpy.data.actions[a].pose_markers.new(n).frame = int(round(x * FPS)) + 1
result['low'] = {a: ground(names('Hoof_'), a, 1) for a in ('1_Ifrit_Idle', '2_Ifrit_Run', '3_Ifrit_Attack')}
usar('1_Ifrit_Idle')
