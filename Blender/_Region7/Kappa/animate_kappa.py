"""Animations of the Kappa. 1_Kappa_Idle, 3 s loop: hands on the hips, looks to both sides and bounces.
2_Kappa_Run, 0.85 s loop: hops from foot to foot; each landing splashes (markers LeftFootSplash and RightFootSplash).
3_Kappa_Attack, 0.75 s: takes the leaf off by its front edge, slaps with it over the top and puts it back (marker VictoriaRegiaHit)."""
FPS = 60
KIT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\_Kit\animation_kit.py"
exec(open(KIT, encoding="utf-8").read())
exec(open(KIT.replace('animation_kit', 'motion_kit'), encoding="utf-8").read())
names = lambda *b: sorted(o.name for o in bpy.data.objects if o.name.startswith(b))
BODY, TORSO, HEAD, LEAF, SIDES = 'Anim_Corpo', 'Kappa_Torso', 'Kappa_Head', 'VictoriaRegia_Root', (('R', -1), ('L', 1))
ARM = {s: [f'{n}_{s}' for n in ('UpperArm', 'Forearm', 'Hand')] for s, _ in SIDES}
LEG = {s: [f'{n}_{s}' for n in ('Leg', 'LowerLeg', 'Foot')] for s, _ in SIDES}
HAIR, IRIS, WET = names('Hair_0'), names('Kappa_Iris_'), names('WaterDroplet_') + ['VictoriaRegia_Water']
DROP, CROWN, RING = names('Splash_Drop_'), names('Splash_Crown_'), names('Ripple_')
MOVES = [BODY, TORSO, HEAD, 'Tail', LEAF] + sum(ARM.values(), []) + sum(LEG.values(), []) + HAIR + IRIS + WET
FX = DROP + CROWN + RING + ['Hit_Splash', 'Hit_Ring', 'Water_Arc']
SCALED = ['Eyelids', 'UpperArm_R', 'UpperArm_L', 'Hand_R', 'Hand_L'] + FX
clear_animations()
joints(*(MOVES + SCALED))
K = .0115
P = lambda dx, sx, gy: V((dx * K, (sx - 930) * K, (519 - gy) * K))
_o = O[LEAF]
GRIP = {s: min((_o.matrix_world @ v.co for v in _o.data.vertices), key=lambda q: (q - P(k * 68, 840, 255)).length).copy() for s, k in SIDES}


def stand(p):
    for s, l in LEG.items():
        limb(p, *l, AT[l[2]], ID, (0, -1, 0), .5)


def hairdo(p, w, a, lag=0.):
    for i, n in enumerate(HAIR):
        p.add(n, a * sin(w - .6 - .5 * i - lag), .7 * a * sin(w - 1 - .7 * i), 0)


def wet(p, w, a):
    for i, n in enumerate(WET):
        p.add(n, 0, 0, 0, (a * .5 * sin(w + 1.3 * i), a * .5 * cos(w + 2 * i), a * .25 * sin(2 * w + i)))


TI = 3.


def idle0(t):
    p = Pose()
    w = 2 * pi * t / TI
    b = sin(2 * w)
    p.add(BODY, 0, 1.6 * sin(w), 1.5 * sin(w), (.035 * sin(w), 0, -.045 + .035 * b))
    p.add(TORSO, -1.4 * b, 0, 0, (0, 0, .012 * b))
    look = lambda x: track(x % TI, (0, 0), (.28, 0), (.62, 27), (1.02, 25), (1.38, 0), (1.58, 0), (1.92, -27), (2.34, -25), (2.75, 0), (TI, 0))
    y = look(t)
    p.add(HEAD, 1.6 * sin(2 * w - .7), 1.8 * sin(w - .5) - y * .13, y, (0, 0, .012 * sin(2 * w - .5)))
    e = look(t + .10)
    for n in IRIS:
        p.add(n, 0, 0, 0, (e / 27 * .030, 0, .006 * b))
    stand(p)
    for s, k in SIDES:
        p.add(ARM[s][0], 1.4 * sin(2 * w - .6), k * 1.2 * b, 0)
        p.add(ARM[s][1], 1.0 * sin(2 * w - .9), 0, 0)
    p.add('Tail', 3 * sin(2 * w - .8), 0, 9 * sin(2 * w - .4))
    p.add(LEAF, 1.8 * sin(2 * w - 1.1), 2.0 * sin(w - 1.1) - (look(t - .10) - y) * .10, (look(t - .09) - y) * .30, (0, 0, .008 + .008 * sin(2 * w - 1.2)))
    hairdo(p, 2 * w, 1.4)
    wet(p, 2 * w, .012)
    return p


def idle(t):
    p = idle0(t)
    blink(p, 'Eyelids', t, (.35, 1.48, 2.62), .10)
    hide(p, FX)
    return p


TR, ST = .85, .30                                            # ST: part of the cycle that each foot stays on the ground
STRIDE = 31 * K
VG = STRIDE / (ST * TR)                                      # speed of the ground under the run


def step(x):
    """foot along the run: (forward, height, pitch); x = 0 when it lands"""
    x %= 1
    if x < ST:
        return .5 * STRIDE - STRIDE * x / ST, 0, 0
    q = (x - ST) / (1 - ST)
    e = q * q * (3 - 2 * q)
    return -.5 * STRIDE + STRIDE * e, 25 * K * sin(pi * q) ** 1.2, 38 * sin(2 * pi * q) * (1 - q) - 14 * sin(pi * q) * q


def run0(t):
    p = Pose()
    x = t / TR
    w = 2 * pi * x
    q = (x % .5) / ST                                        # below 1: on one foot; above: in the air
    if q < 1:
        z = -9 - 4.5 * sin(pi * q)
    else:
        a = (q - 1) / (.5 / ST - 1)
        z = -9 + 4 * 17 * a * (1 - a)
    s1, b = cos(w - .9), cos(2 * w - 1.6)
    p.add(BODY, 9, 4.5 * s1, 4 * sin(w), (.05 * s1, 0, z * K))
    p.add(TORSO, 2.2 * b, 0, -7 * cos(w), (0, 0, 0))
    p.add(HEAD, -7 - 3 * cos(2 * w - 2.4), -5.0 * cos(w - 1.2), 4 * cos(w), (0, 0, .02 * cos(2 * w - 2.6)))
    for s, k in SIDES:
        f, h, pit = step(x + (0 if k > 0 else .5))
        c = AT[LEG[s][2]]
        limb(p, *LEG[s], V((c.x * .85, c.y - f - .02, c.z + h + abs(sin(rad(pit))) * 22 * K)), rot(pit, 0, 0), (0, -1, 0), .8)
        g = cos(w) * k                                       # the arm opposite to the foot in front goes forwards
        a, r = p.world(TORSO)
        at = P(k * (60 - 4 * g), 925 + 34 * g, 428 - 12 * abs(g))
        limb(p, *ARM[s], a + r @ (at - AT[TORSO]), r @ rot(-28 + 25 * g, 0, 0), a + r @ V((k * .9, .8, -.2)) - a, .8)
    p.add('Tail', 7 * cos(2 * w - 2.2), 0, 14 * sin(w - .6))
    p.add(LEAF, 3.4 * cos(2 * w - 2.9), 3.0 * cos(w - 1.9), 0, (0, 0, .028 + .028 * cos(2 * w - 2.9)))
    hairdo(p, 2 * w, 3.6, 1.6)
    wet(p, 2 * w, .02)
    return p


def splash(p, t, foot, crown, ring, drops, k, seed):
    """water thrown by a landing at dt = 0, carried backwards by the ground"""
    dt = t % TR
    c = AT[foot]
    at = V((c.x * .85, c.y - .5 * STRIDE - .12 + VG * dt, 0))
    q = ease(0, .10, dt) * (1 - ease(.14, .30, dt))
    p[crown] = (at - AT[crown], rot(0, 0, 25 * k), V((.55 + .75 * ease(0, .24, dt), .55 + .75 * ease(0, .24, dt), 1.0)) * q if q > .01 else 0)
    q = ease(0, .04, dt) * (1 - ease(.24, .42, dt))
    p[ring] = (at - AT[ring], ID, V((.35 + 1.0 * ease(0, .42, dt),) * 2 + (1,)) * q if q > .01 else 0)
    r = random.Random(seed)
    for j, n in enumerate(drops):
        a = 2 * pi * (j + r.uniform(-.2, .2)) / len(drops)
        v = V((cos(a) * r.uniform(1.0, 1.9), sin(a) * r.uniform(.8, 1.6) + VG * .5, r.uniform(2.6, 4.3)))
        d = dt - .01
        z = v.z * d - 7.5 * d * d
        if d <= 0 or z < -.02 or d > .62:
            p[n] = (V(), ID, 0)
            continue
        now = V((v.x, v.y, v.z - 15 * d))
        p[n] = (at + V((v.x * d, v.y * d, .05 + z)) - AT[n], V((0, 0, 1)).rotation_difference(-now).to_matrix(), r.uniform(.7, 1.15) * ease(0, .05, d) * (1 - ease(.36, .6, d)))


def run(t):
    p = run0(t)
    blink(p, 'Eyelids', t, (.40,), .12)
    hide(p, ['Hit_Splash', 'Hit_Ring', 'Water_Arc'])
    splash(p, t, 'Foot_L', CROWN[0], RING[0], DROP[:8], 1, 4)
    splash(p, t - TR / 2, 'Foot_R', CROWN[1], RING[1], DROP[8:], -1, 9)
    return p


TA, HIT = .75, .34
MID = (GRIP['R'] + GRIP['L']) / 2                            # between the two hands, on the front edge of the leaf


def reach(p, s, k, target, tw, on):
    """arm to a point; the short arm stretches (scale big) and the shoulder goes along, so that it gets to the leaf"""
    up, low, hand = ARM[s]
    a, r = p.world(TORSO)
    sh = a + r @ (AT[up] - AT[TORSO])
    d = (V(target) - sh).normalized() * 18 * K * on
    base = sh + d
    l = r.transposed() @ d
    big = max(1, (V(target) - base).length / ((AT[low] - AT[up]).length + (AT[hand] - AT[low]).length) * (1 + .24 * on))
    q = Pose(p)
    q[up] = (l, ID, 1)
    limb(q, *ARM[s], base + (V(target) - base) / big, tw, a + r @ V((k * 1., -.6, -.3)) - a, on)
    p[up] = (l, q[up][1], big)
    p[low] = q[low]
    p[hand] = (q[hand][0], q[hand][1], 1 / big)


def leaf_at(t):
    """(middle of the grip in the space of the torso, pitch of the leaf round it): back to front over the top"""
    th = track(t, (.10, 0), (.23, 58), (.25, 60)) if t < .25 else None
    if th is None:
        if t < .42:
            x = min(1, (t - .235) / (.365 - .235))
            th = 58 + (199 - 58) * (x ** 1.25 * (1.25 - .25 * x) if x < 1 else 1) - 6 * ease(.37, .42, t)
        else:
            th = 193 * (1 - ease(.41, .635, t))
    a = path(t, (0, MID), (.10, MID), (.23, MID + V((0, -.16, .14))), (.30, MID + V((0, -.34, -.20))), (.36, P(0, 806, 352)), (.43, P(0, 808, 350)), (.51, MID + V((0, -.32, -.12))), (.575, MID + V((0, -.12, .12))), (.635, MID), (TA, MID))
    return a, th


def attack0(t):
    p = idle0(0)
    q = lambda *v: track(t, (0, 0), *v, (TA, 0))
    p.add(BODY, q((.10, 3), (.23, -8), (.36, 12), (.45, 10), (.60, -2)), 0, 0, (0, q((.10, 0), (.23, .10), (.36, -.16), (.45, -.14)), q((.09, -.11), (.22, .05), (.36, -.13), (.45, -.11), (.58, .01), (.64, -.05))))
    p.add(HEAD, q((.09, 4), (.23, -6), (.36, -9), (.45, -8), (.62, 3)), 0, 0, (0, 0, q((.09, -.13), (.17, -.10), (.28, 0), (.50, 0), (.60, -.13), (.65, -.12))))
    stand(p)
    a, r = p.world(TORSO)
    off = ease(.085, .125, t) * (1 - ease(.60, .635, t))     # 0: the leaf goes with the head, 1: with the hands
    c, th = leaf_at(t)
    hp, hr = p.world(HEAD)
    l0, r0, _ = p[LEAF]
    on_head = (hp + hr @ (AT[LEAF] - AT[HEAD] + l0), hr @ r0)
    rl = r @ rot(th, 0, 0)
    in_hand = (a + r @ (c - AT[TORSO]) + rl @ (AT[LEAF] - MID), rl)
    pos = on_head[0].lerp(in_hand[0], off)
    rl = on_head[1].to_quaternion().slerp(in_hand[1].to_quaternion(), off).to_matrix()
    p[LEAF] = (hr.transposed() @ (pos - hp) - (AT[LEAF] - AT[HEAD]), hr.transposed() @ rl, 1)
    g = ease(0, .10, t) * (1 - ease(.625, .74, t))
    for s, k in SIDES:
        n0 = {n: p.get(n, (V(), ID, 1)) for n in ARM[s]}
        ha, hq = p.world(ARM[s][2])
        grip = pos + rl @ (GRIP[s] - AT[LEAF] + V((k * .02, 0, -.07)))
        at = ha.lerp(grip, g) + a - a + r @ V((k * .30, -.55, 0)) * sin(pi * g)
        tw = hq.to_quaternion().slerp((r @ rot(-105 + .55 * th, 0, 0)).to_quaternion(), g).to_matrix()
        if g > 1e-4:
            reach(p, s, k, at, tw, g)
    p.add('Tail', q((.12, 14), (.36, -16), (.48, 6)), 0, 0)
    for i, n in enumerate(HAIR):
        p.add(n, track(t - .02 * i, (0, 0), (.12, 4), (.24, -5), (.36, 7), (.48, -3), (.64, 0)), 0, 0)
    return p


FAR = P(0, 1070, 262)                                        # back part of the leaf: the end that hits


def tip(t):
    p = attack0(t)
    a, q = p.world(LEAF)
    return a + q @ (FAR - AT[LEAF])


SPOT = tip(HIT)


def attack(t):
    p = attack0(t)
    p.size('Eyelids', 0)
    hide(p, CROWN + RING[1:])
    s = track(t, (HIT - .03, 0), (HIT + .05, 1.15), (HIT + .12, 1.0), (HIT + .20, 0))
    p['Hit_Splash'] = (SPOT - AT['Hit_Splash'], rot(0, 40 * t, 0), s)
    s = track(t, (HIT - .02, 0), (HIT + .14, 1.25), (HIT + .22, 1.5)) * (1 - ease(HIT + .10, HIT + .22, t))
    p['Hit_Ring'] = (SPOT - AT['Hit_Ring'], ID, s)
    s = track(t, (HIT - .02, 0), (HIT + .20, 1.5)) * (1 - ease(HIT + .16, HIT + .30, t))
    p[RING[0]] = (V((SPOT.x, SPOT.y, .01)) - AT[RING[0]], ID, s)
    m = attack0(min(max(t, .25), .40))
    a, q = m.world(LEAF)
    c = a + q @ (MID - AT[LEAF])
    s = ease(.27, .31, t) * (1 - ease(.37, .47, t))
    p['Water_Arc'] = (c - AT['Water_Arc'], rot(track(t, (.27, -45), (.36, 0), (.47, 8)), 0, 0), V((1.6, 2.35, 2.35)) * s if s > .01 else 0)
    burst(p, DROP, t, HIT - .02, SPOT, lambda j, z: (z.uniform(-6, 6), z.uniform(-7, 2), z.uniform(1, 7)), .36, 1.25, 4, 16, 3)
    return p


result = make_actions('Kappa', [('1_Kappa_Idle', idle, TI, True), ('2_Kappa_Run', run, TR, True), ('3_Kappa_Attack', attack, TA, False)], MOVES, SCALED)
m = bpy.data.actions['2_Kappa_Run'].pose_markers
m.new('LeftFootSplash').frame = 1
m.new('RightFootSplash').frame = 1 + round(TR / 2 * FPS)
bpy.data.actions['3_Kappa_Attack'].pose_markers.new('VictoriaRegiaHit').frame = 1 + round(HIT * FPS)
FEET = ['Foot_R', 'Foot_L']
result['ground'] = [ground(FEET, '1_Kappa_Idle', 6), ground(FEET, '2_Kappa_Run', 1), ground(FEET + [LEAF], '3_Kappa_Attack', 1)]
usar('1_Kappa_Idle')