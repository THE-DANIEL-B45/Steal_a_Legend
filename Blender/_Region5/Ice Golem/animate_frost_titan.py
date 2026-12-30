"""Animations of the Frost Titan. 1_FrostTitan_Idle, 6 s loop: breathes, looks to both sides, then strikes the ground with the foot of the spear.
2_FrostTitan_Run, 0.8 s loop: heavy, clumsy run, the spear leaning back. 3_FrostTitan_Attack, 0.75 s: spear thrust (marker IceImpact at 0.30 s).
The spear is a child of the right hand in all of them; chips of ice fall from the body the whole time."""
FPS = 60
KIT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\_Kit\animation_kit.py"
exec(open(KIT, encoding="utf-8").read())
exec(open(KIT.replace('animation_kit', 'motion_kit'), encoding="utf-8").read())
names = lambda *b: sorted(o.name for o in bpy.data.objects if o.name.startswith(b))
BODY, SIDES = 'Anim_Corpo', (('R', -1), ('L', 1))
ARM = {s: [f'UpperArm_{s}', f'Forearm_{s}', f'Hand_{s}'] for s, _ in SIDES}
LEG = {s: [f'Thigh_{s}', f'LowerLeg_{s}', f'Foot_{s}'] for s, _ in SIDES}
BEARD, FLOAT, SHARD = ['Beard_Center', 'Beard_L', 'Beard_R'], names('Float_'), names('Ice_Shard_')
CLOTH = ['Cloth_Front', 'Cloth_Front_Low', 'Cloth_Back', 'Cloth_Back_Low']
MOVES = [BODY, 'Pelvis', 'Body', 'Chest', 'Neck', 'Head', 'Shoulder_R', 'Shoulder_L', 'Elbow_R', 'Elbow_L', 'Knee_R', 'Knee_L', 'Fingers_L', 'FingerTips_L', 'Thumb_L', 'Back_Crystal_Control',
         'Shoulder_Crystal_Control_L', 'Shoulder_Crystal_Control_R', 'Spear_Grip'] + sum(ARM.values(), []) + sum(LEG.values(), []) + BEARD + CLOTH + FLOAT
FX = ['Ice_Burst', 'Ice_Ring', 'Impact_Flash', 'Impact_Ring', 'Thrust_Trail']
SCALED = ['Eyelids', 'Spear_Crystal'] + SHARD + FX
clear_animations()
joints(*(MOVES + SCALED))
HAND = AT['Hand_R'].copy()
GRIP = AT['Spear_Grip'].copy()
FOOT = V((GRIP.x, GRIP.y, 0))                               # foot of the spear on the ground
TIP = GRIP + V((0, 0, 4.16))


def spear(p, grip, r, pole=None, pw=0.):
    """right arm that holds the spear: where the grip is and how the shaft is turned (world)"""
    limb(p, *ARM['R'], V(grip) + r @ (HAND - GRIP), r, pole and V(pole), pw)


def legs(p, off=None):
    for s, k in SIDES:
        o, tw = (off or {}).get(s, (V(), ID))
        limb(p, *LEG[s], AT[LEG[s][2]] + V(o), tw, (k * .35, -1, 0), .7)
        half(p, 'Knee_' + s, LEG[s][1])


def floor(p, list_, z=.10):
    """chips shrink to nothing as they reach the ground, so none goes through it"""
    for n in list_:
        if n in p:
            o, q, s = p[n]
            p[n] = o, q, s * max(0., min(1., (AT[n].z + o.z - z) / .25)) if not hasattr(s, '__len__') else V(s) * max(0., min(1., (AT[n].z + o.z - z) / .25))


def half(p, joint, lower):
    p[joint] = (V(), ID.to_quaternion().slerp(p[lower][1].to_quaternion(), .5).to_matrix(), 1)


def loose(p, t, T, beats, k=1.):
    """crystals, beard and floating pieces answer to the body a little late"""
    w = 2 * pi * beats / T
    p.add('Back_Crystal_Control', 1.6 * k * sin(w * t - 1), 0, 0)
    for s, d in SIDES:
        p.add('Shoulder_Crystal_Control_' + s, 1.6 * k * sin(w * t - 1.2), d * 1.8 * k * sin(w * t - 1.5), 0)
    for i, n in enumerate(BEARD):
        p.add(n, -2 * k - 2.6 * k * sin(w * t - 1.3 - .3 * i), 1.5 * k * sin(w * t - 1.8 - i), 0)
    for i, n in enumerate(FLOAT):
        a = 2 * pi * t / T + 2.1 * i
        p.add(n, 0, 0, 30 * sin(a), (.06 * sin(a + 1), .06 * cos(a), .14 * sin(a + 2)))


CACHE = {}


def crumble(p, list_, pose, tag, src, t, T, vel, size, g=16., grow=.05):
    """chips that break off the ice, tumble down and vanish on the ground; looping. src: (joint, place at rest)"""
    r = random.Random(len(tag))
    for j, n in enumerate(list_):
        t0 = (j * .618 % 1) * T
        dt = (t - t0) % T
        joint, at = src[j % len(src)]
        key = tag, j
        if key not in CACHE:
            CACHE[key] = pose(t0).point(joint, at)
        v = V(vel) + V((r.uniform(-.5, .5) + at[0] * .25, r.uniform(-.4, .4), r.uniform(.2, .9)))
        q = CACHE[key] + v * dt - V((0, 0, .5 * g * dt * dt))
        ax, sz = (r.uniform(-1, 1), 1, r.uniform(-1, 1)), size * r.uniform(.7, 1.2)
        p[n] = (q - AT[n], turn(ax, 380 * dt), sz * ease(0, grow, dt) * min(1, .2 + q.z / .4)) if q.z > .05 else (V(), ID, 0)


CHIPS = [('Shoulder_L', (1.7, -.5, 4.6)), ('Chest', (-.6, .95, 4.7)), ('Shoulder_R', (-1.7, .4, 4.6)), ('Forearm_L', (2.1, .1, 3.7)), ('Back_Crystal_Control', (.4, 1.1, 4.1)), ('Forearm_R', (-1.9, .1, 3.9)),
         ('LowerLeg_L', (1.4, -.4, 2.0)), ('LowerLeg_R', (-1.2, -.4, 2.0))]
TI, SLAM = 6., 5.0


def shaft(t):
    """height and tilt of the spear while idle"""
    up = track(t, (0, 0), (4.15, 0), (4.72, 1), (4.88, 1.06), (SLAM, 0), (TI, 0)) if t < SLAM - .12 else 1.06 * (1 - ((t - SLAM + .12) / .12) ** 2) if t < SLAM else 0
    return up


def idle0(t):
    p = Pose()
    w = 2 * pi * t / TI
    b = sin(2 * w + .3 * sin(2 * w))
    up = shaft(t)
    hit = track(t, (SLAM - .02, 0), (SLAM + .06, 1), (SLAM + .22, .55), (TI - .05, 0))
    lift = track(t, (4.1, 0), (4.8, 1), (SLAM, 0), (TI, 0))
    sh = sin(w)
    p.add(BODY, 0, 0, 0, (.09 * sh, 0, -.09 + .03 * b - .10 * hit + .04 * lift))
    p.add('Pelvis', .8 * b, 1.6 * sh, 1.5 * sh)
    p.add('Body', 1.5 + 3 * hit - 2 * lift, -1.4 * sh, 0)
    p.add('Chest', 2 - 2.6 * b + 4 * hit - 4 * lift, -1.0 * sin(w - .3), 5 * lift - 5 * hit, (0, 0, .045 * b))
    look = track(t, (0, 0), (.5, 0), (1.3, 27), (1.9, 25), (2.9, -26), (3.6, -24), (4.4, -8), (SLAM, -10), (TI, 0))
    p.add('Neck', 0, 0, .35 * look)
    p.add('Head', 1.5 * sin(2 * w - .8) + 5 * hit, 0, .65 * look)
    for s, k in SIDES:
        p.add('Shoulder_' + s, 0, -k * 1.6 * b, 0, (k * .015 * b, 0, .05 * sin(2 * w - .3)))
    p.add('Shoulder_R', 0, 7 * lift, 0, (0, 0, .10 * lift))
    q = sin(2 * w - .8)
    fid = pulse(t, 1.5, 1.9, 2.3, 2.8)
    p.add('UpperArm_L', 2 * q - 6 * lift, -3 - 2 * b - 4 * lift, 0)
    p.add('Forearm_L', -4 + 3 * q - 10 * fid - 8 * lift, 0, 0)
    p.add('Hand_L', 3 * q, 0, 6 * fid)
    p.add('Fingers_L', 0, 6 + 5 * sin(2 * w - 1.4) - 24 * fid * abs(sin(6 * w)) + 10 * lift, 0)
    p.add('FingerTips_L', 0, 6 + 5 * sin(2 * w - 1.8) - 20 * fid * abs(sin(6 * w)) + 10 * lift, 0)
    p.add('Thumb_L', 0, -4 - 4 * sin(2 * w - 1.6), 0)
    half(p, 'Elbow_L', 'Forearm_L')
    tilt = rot(-3.5 * lift, -3 * lift, 0)
    spear(p, FOOT + V((0, 0, .85 * up)) + tilt @ (GRIP - FOOT), tilt)
    half(p, 'Elbow_R', 'Forearm_R')
    legs(p)
    loose(p, t, TI, 2, 1)
    for i, n in enumerate(CLOTH):
        p.add(n, (1 if i < 2 else -1) * -1.5 + 2 * sin(2 * w - .5 * i) + 4 * hit, 0, 0)
    return p


def idle(t):
    p = idle0(t)
    blink(p, 'Eyelids', t, (.9, 3.3, 5.55), .14)
    p.size('Spear_Crystal', 1 + .05 * pulse(t, 4.6, 4.95, 5.05, 5.6))
    crumble(p, SHARD[:8], idle0, 'idle', CHIPS, t, TI, (0, 0, 0), .8, 14)
    hide(p, FX)
    d = t - SLAM
    burst(p, SHARD[8:], t, SLAM - .01, FOOT + V((0, 0, .1)), lambda j, z: (3.0 * cos(j * .7), 3.0 * sin(j * .7), z.uniform(3.2, 5.5)), .75, 1.15, 4, 15, .8, align=False)
    floor(p, SHARD[8:])
    if 0 < d < .95:
        g = track(d, (0, 0), (.07, 1), (.45, .95), (.85, 0))
        p['Ice_Burst'] = (FOOT - AT['Ice_Burst'], rot(0, 0, 20), V((.7 + .3 * g, .7 + .3 * g, max(g, .01))))
    if 0 < d < .5:
        r = 2.2 * ease(-.2, .5, d)
        p['Ice_Ring'] = (FOOT + V((0, 0, .06)), ID, V((r, r, max(.01, 1 - d / .5))))
    return p


TS, DUTY, STR = .8, .54, 2.15


def step(s, k, u):
    """foot of one leg, u = 0..1 from the moment it lands"""
    a = AT[LEG[s][2]]
    x = -k * .30
    if u < DUTY:
        return V((x, -STR / 2 + STR * u / DUTY - a.y - .15, 0)), ID
    q = (u - DUTY) / (1 - DUTY)
    y = STR / 2 - STR * q * q * (3 - 2 * q)
    f = track(q, (0, 0), (.35, 34), (.8, -14), (1, 0))
    return V((x + k * .12 * sin(pi * q), y - a.y - .15, .80 * sin(pi * q) ** .85 + .42 * abs(sin(rad(f))))), rot(f)


def run0(t):
    p = Pose()
    w = 2 * pi / TS
    u = t / TS
    bob = -.14 * cos(2 * w * t - 1.0) - .04 * cos(w * t)
    side = cos(w * t - 2 * pi * DUTY / 2)                    # 1 while the right foot carries the weight
    p.add(BODY, 0, 0, 0, (-.20 * side, 0, -.34 + bob))
    p.add('Pelvis', 7, 5 * side, 8 * sin(w * t + .4))
    p.add('Body', 5 + 2.5 * cos(2 * w * t - 1.6), -4 * side, 0)
    p.add('Chest', 5 + 3 * cos(2 * w * t - 1.9), -5 * side, -15 * sin(w * t + .3))
    p.add('Neck', -8, 2 * side, 5 * sin(w * t + .3))
    p.add('Head', -8 - 3.5 * cos(2 * w * t - 2.4), 2.5 * side, 4 * sin(w * t + .2))
    for s, k in SIDES:
        p.add('Shoulder_' + s, 0, -k * 5 * cos(2 * w * t - 1.8), 0, (0, 0, .09 * cos(2 * w * t - 1.8)))
    a = w * t                                               # left arm goes with the right leg
    p.add('UpperArm_L', 4 - 26 * cos(a), -11 - 4 * sin(2 * a), 0)
    p.add('Forearm_L', -34 - 15 * cos(a - .6), 0, 0)
    p.add('Hand_L', 6 * cos(a - 1.2), 0, 0)
    p.add('Fingers_L', 0, 16 + 5 * cos(a - 1.4), 0)
    p.add('FingerTips_L', 0, 16 + 5 * cos(a - 1.7), 0)
    p.add('Thumb_L', 0, -10, 0)
    half(p, 'Elbow_L', 'Forearm_L')
    m, q = p.world('Chest')
    at = m + V((-2.24, .10, -.12)) + V((0, .16 * cos(a), .05 * cos(2 * a - 2))) - (m - AT['Chest']) * .15
    spear(p, at, rot(-43 + 3 * cos(a - .5), -2 + 1.5 * side, 0), (-.6, 1, -.2), .8)
    half(p, 'Elbow_R', 'Forearm_R')
    legs(p, {s: step(s, k, (u + (0 if s == 'R' else .5)) % 1) for s, k in SIDES})
    loose(p, t, TS, 2, 2.2)
    for i, n in enumerate(BEARD):
        p.add(n, 9, 0, 0)
    for i, n in enumerate(CLOTH):
        back = i > 1
        p.add(n, ((17, 5) if back else (-20, 6))[i % 2] + 8 * sin(2 * w * t - .9 * i), 4 * sin(w * t - i), 0)
    for i, n in enumerate(FLOAT):
        p.add(n, 0, 0, 0, (0, .35, .1))
    return p


def run_(t):
    p = run0(t)
    p.size('Eyelids', pulse(t, .30, .34, .37, .42))
    p.size('Spear_Crystal', 1)
    crumble(p, SHARD[:10], run0, 'run', CHIPS + [('Chest', (.6, .95, 4.6)), ('Knee_L', (1.2, -.5, 2.2))], t, TS, (0, 2.6, .3), .95, 19)
    hide(p, SHARD[10:] + FX)
    for i, (s, k) in enumerate(SIDES):                      # ice thrown up by each footfall
        d = (t - i * TS / 2) % TS
        spot = AT[LEG[s][2]] + step(s, k, 0)[0]
        burst(p, SHARD[10 + 4 * i:14 + 4 * i], d, -.031, V((spot.x, spot.y - .3, .12)), lambda j, z: ((-1.6, 1.6, -.7, .8)[j], z.uniform(-1, 1.5), z.uniform(1.8, 3)), .34, .85, 6 + i, 12, 1, align=False, grow=.05)
    floor(p, SHARD[10:])
    return p


TA, HIT = .75, .30
NEAR, FAR = V((-1.95, .70, 3.35)), V((-1.35, -2.10, 3.72))


def attack0(t):
    p = Pose()
    q = lambda *v: track(t, (0, 0), *v, (.72, 0), (TA, 0))
    i0 = IDLE0
    for n in [BODY, 'Pelvis', 'Body', 'Chest', 'Neck', 'Head', 'Shoulder_R', 'Shoulder_L', 'UpperArm_L', 'Forearm_L', 'Hand_L', 'Fingers_L', 'FingerTips_L', 'Thumb_L', 'Back_Crystal_Control'] + ['Shoulder_Crystal_Control_' + s for s, _ in SIDES] + BEARD + CLOTH + FLOAT:
        p[n] = i0.get(n, (V(), ID, 1))
    p.add(BODY, 0, 0, 0, (0, q((.11, .22), (HIT, -.62), (.40, -.60)), q((.11, -.22), (HIT, -.42), (.40, -.40))))
    p.add('Pelvis', q((.11, -2), (HIT, 9), (.40, 8)), 0, q((.11, -10), (HIT, 14), (.40, 13)))
    p.add('Body', q((.11, -3), (HIT, 8), (.40, 8)), 0, q((.11, -8), (HIT, 9), (.40, 8)))
    p.add('Chest', q((.11, -4), (HIT, 9), (.40, 8)), q((.11, 3), (HIT, -4), (.40, -4)), q((.11, -17), (HIT, 19), (.40, 17)))
    p.add('Neck', q((.11, 3), (HIT, -9), (.40, -8)), 0, q((.11, 14), (HIT, -18), (.40, -16)))
    p.add('Head', q((.11, 4), (HIT, -13), (.40, -10)), 0, q((.11, 18), (HIT, -22), (.40, -20)))
    p.add('Shoulder_R', q((.11, 8), (HIT, -14), (.40, -12)), 0, 0, (0, q((.11, .12), (HIT, -.16), (.40, -.14)), 0))
    p.add('UpperArm_L', q((.12, -34), (HIT, 26), (.42, 24)), q((.12, -8), (HIT, -26), (.42, -24)), 0)
    p.add('Forearm_L', q((.12, -30), (HIT, -26), (.42, -28)), 0, 0)
    p.add('Fingers_L', 0, q((.12, -8), (HIT, 18)), 0)
    p.add('FingerTips_L', 0, q((.12, -8), (HIT, 18)), 0)
    half(p, 'Elbow_L', 'Forearm_L')
    p.add('Back_Crystal_Control', q((.14, 4), (HIT + .04, -7), (.46, 3)), 0, 0)
    for s, k in SIDES:
        p.add('Shoulder_Crystal_Control_' + s, q((.14, 4), (HIT + .04, -8), (.46, 3)), 0, 0)
    for i, n in enumerate(BEARD):
        p.add(n, q((.13, 8), (.25, -14), (HIT + .06, 22), (.48, -6)), 0, 0)
    for i, n in enumerate(CLOTH):
        p.add(n, q((.13, -8), (.27, 14), (HIT + .08, -16 if i < 2 else 12), (.52, 6)), 0, 0)
    tilt = q((.12, 70), (.20, 84), (HIT, 87), (.41, 86), (.56, 40))
    at = track(t, (0, GRIP), (.018, GRIP + V((0, 0, .05))), (.13, NEAR), (HIT, FAR), (.40, FAR + V((0, .06, 0))), (.56, GRIP + V((-.12, .15, .45))), (.72, GRIP), (TA, GRIP))
    k = track(t, (0, 0), (.10, 1), (.44, 1), (.68, 0), (TA, 0))
    spear(p, at, rot(tilt, 0, q((.12, 0), (HIT, 4), (.42, 4))), (-.55, .75, .35), k)
    half(p, 'Elbow_R', 'Forearm_R')
    f = track(t, (0, 0), (.12, 0), (HIT - .02, 1), (.46, 1), (.68, 0), (TA, 0))
    legs(p, {'L': (V((0, -.55 * f, .22 * (pulse(t, .12, .2, .21, HIT - .02) + pulse(t, .46, .56, .57, .68)))), ID)})
    return p


def attack(t):
    p = attack0(t)
    p.size('Eyelids', 0)
    p.size('Spear_Crystal', 1 + .16 * pulse(t, .02, .14, .36, .60))
    hide(p, FX)
    at = attack0(HIT).point('Spear_Grip', TIP) + V((0, -.12, 0))
    g = track(t, (HIT - .02, 0), (HIT + .03, 1.25), (HIT + .10, 1.1), (HIT + .19, 0)) if HIT - .02 < t < HIT + .19 else 0
    p['Impact_Flash'] = (at, rot(0, 170 * t, 0), g)
    d = t - HIT
    if 0 < d < .24:
        r = 1.7 * ease(-.1, .24, d)
        p['Impact_Ring'] = (at, ID, V((r, max(.02, 1 - d / .24), r)))
    if .15 < t < HIT + .10:
        e = attack0(t)
        k = pulse(t, .15, .24, HIT, HIT + .10)
        p['Thrust_Trail'] = (e.point('Spear_Grip', TIP - V((0, 0, 1.1))), ID, V((1, max(k, .01), 1)))
    burst(p, SHARD, t, HIT, at, lambda j, z: (z.uniform(-6, 6), z.uniform(-6, 2), z.uniform(-3, 6)), .40, 1.35, 4, 10, 2.5, align=False)
    return p


IDLE0 = idle0(0)
result = make_actions('Frost Titan', [('1_FrostTitan_Idle', idle, TI, True), ('2_FrostTitan_Run', run_, TS, True), ('3_FrostTitan_Attack', attack, TA, False)], MOVES, SCALED)
bpy.data.actions['3_FrostTitan_Attack'].pose_markers.new('IceImpact').frame = 1 + round(HIT * FPS)
bpy.data.actions['1_FrostTitan_Idle'].pose_markers.new('SpearGroundHit').frame = 1 + round(SLAM * FPS)
result['ground'] = [ground(['Foot_R', 'Foot_L', 'Ice_Spear', 'Cloth_Back_Low'], a.name, 2) for a in sorted(bpy.data.actions, key=lambda a: a.name)]
usar('1_FrostTitan_Idle')