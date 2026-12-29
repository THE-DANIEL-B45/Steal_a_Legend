"""Animations of the Lava Elemental. Run inside Blender with Lava_Elemental.blend open; it replaces the three of them.
1_LavaElemental_Idle, 4 s loop: heavy breathing, weight from one foot to the other, lava drops and pebbles fall.
2_LavaElemental_Run, 0.83 s loop: clumsy, uneven run in place; the right step is longer than the left one.
3_LavaElemental_DoublePunch, 0.75 s: right punch, then left punch. Starts and ends on frame 1 of the idle.
Drops and pebbles are baked meshes (scale 0 while hidden)."""
KIT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\_Kit\animation_kit.py"
exec(open(KIT, encoding="utf-8").read())
import random

BODY = 'Anim_Corpo'
SIDES = (('Right', -1), ('Left', 1))
ARM = {s: [f'{s}_Upper_Arm', f'{s}_Forearm', f'{s}_Hand', f'{s}_Fingers', f'{s}_Thumb'] for s, _ in SIDES}
LEG = {s: (f'{s}_Upper_Leg', f'{s}_Lower_Leg', f'{s}_Foot') for s, _ in SIDES}
FLAMES = [f'Flame_Shoulder_{i}' for i in range(1, 5)] + ['Flame_Right_Forearm', 'Flame_Left_Forearm']
FLOAT = [f'Floating_{i}' for i in range(1, 5)]
DROPS, FLAKES = [f'Lava_Drop_{i:02}' for i in range(1, 13)], [f'Rock_Flake_{i:02}' for i in range(1, 11)]
FX = DROPS + FLAKES
MOVES = [BODY, 'Pelvis', 'Torso', 'Neck', 'Head', 'Jaw'] + sum(ARM.values(), []) + [x for l in LEG.values() for x in l] + FLAMES + FLOAT
BONES = MOVES + FX
clear_animations()
joints(*BONES)
PX = .0069
P3 = lambda fx, sx, gy: V(((fx - 872) * PX, (sx - 960) * PX, (1311 - gy) * PX))
# where the lava lets go: (joint, place at rest)
TIPS = {}
for s, k in SIDES:
    X = lambda x: 872 + k * (872 - x)
    TIPS[s] = [(ARM[s][0], P3(X(625), 945, 880)), (ARM[s][1], P3(X(566), 1000, 950)), (ARM[s][3], P3(X(438), 875, 1228)), (ARM[s][4], P3(X(541), 856, 1138)), (LEG[s][0], P3(X(818), 1000, 1120))]
CHIN, BELLY = ('Jaw', P3(842, 636, 758)), ('Torso', P3(792, 880, 975))


def plant(p, off=None):
    for s, k in SIDES:
        o, tw = (off or {}).get(s, (V(), ID))
        limb(p, *LEG[s], AT[LEG[s][2]] + o, tw, V((k * .35, -1, 0)))


def flames(p, t, w, back=0):
    """w: turns per second of the loop, whole numbers of them"""
    for i, n in enumerate(FLAMES):
        a = i * 1.9
        p.add(n, back + 7 * sin(3 * w * t + a), 9 * sin(2 * w * t + 1.7 * a) + 4 * sin(5 * w * t + a), 14 * sin(2 * w * t + a))


def floating(p, t, w, back=0.):
    for i, n in enumerate(FLOAT):
        a = i * 2.1
        p.add(n, 20 * sin(w * t + a), 24 * sin(w * t + 1.4 * a), 30 * sin(w * t + a + 1), (.05 * sin(w * t + a), back + .05 * cos(w * t + a), .11 * sin(w * t + 1.7 * a)))


def falling(pose, name, src, t, t0, T, grow=.3, v=(0, 0, 0), g=15., spin=None, size=1.):
    """a drop swells on its tip, lets go at t0 and disappears on the ground. pose: function that gives the pose at a time"""
    dt = (t - t0 + grow) % T - grow
    bone, at = src
    rest = AT[name]
    if dt < 0:
        q, s = pose(t).point(bone, at), size * (1 + dt / grow) ** .7
        if spin:
            return (q - rest, ID, 0)                 # stones do not grow, they break off
        return (q - rest, ID, s)
    a = pose(t0).point(bone, at)
    v = V(v)
    q = a + v * dt - V((0, 0, .5 * g * dt * dt))
    if q.z < .06:
        return (V((q.x, q.y, .06)) - rest, ID, 0)
    if spin:
        r = turn(spin, 420 * dt)
    else:
        now = v - V((0, 0, g * dt + .01))
        r = V((0, 0, 1)).rotation_difference(-now).to_matrix() if v.length > .1 else ID
    return (q - rest, r, size * min(1, .35 + (q.z - .06) / .25))


# ---------------------------------------------------------------- idle
TI = 4.
WI = 2 * pi / TI


def idle(t):
    p = Pose()
    b = sin(2 * WI * t)                              # breath: in is quicker than out
    b = sin(2 * WI * t + .35 * b)
    sh = sin(WI * t)                                 # weight
    p.add(BODY, 0, 0, 0, (.13 * sh, .02 * b, -.10 + .045 * b))
    p.add('Pelvis', .8 * b, 2.4 * sh, 1.8 * sh)
    p.add('Torso', -3.4 * b, -3.6 * sin(WI * t - .3), -2.6 * sin(WI * t - .25), (0, 0, .055 * b))
    p.add('Neck', 1.6 * sin(2 * WI * t - .5), 0, 3 * sin(WI * t + .6), (0, 0, .03 * b))
    look = track(t, (0, 0), (.6, 0), (1.2, 11), (2.0, 9), (2.7, -11), (3.4, -8), (4, 0))
    p.add('Head', 2.2 * sin(2 * WI * t - .9), 1.8 * sin(WI * t - .8), look)
    p.add('Jaw', 3.5 + 4.5 * sin(2 * WI * t - .4))
    for s, k in SIDES:
        d = 0 if k < 0 else .35
        up, fo, ha, fi, th = ARM[s]
        q = sin(2 * WI * t - .45 - d)
        p.add(up, 2.6 * q, -k * (2.4 * b + 1.0), 0, (k * .02 * b, 0, .06 * sin(2 * WI * t - .2)))
        p.add(fo, -4 - 3.0 * sin(2 * WI * t - .9 - d), 0, 0)
        p.add(ha, 3 * sin(2 * WI * t - 1.3 - d), k * 3 * sin(WI * t - 1 - d), 0)
        p.add(fi, 0, k * (4 + 6 * sin(2 * WI * t - 1.7 - d)), 0)
        p.add(th, 0, -k * (2 + 4 * sin(2 * WI * t - 1.9 - d)), 0)
    plant(p)
    flames(p, t, WI * 2)
    floating(p, t, WI)
    return p


def idle_fx(t, p):
    src = [TIPS['Right'][2], TIPS['Left'][0], TIPS['Right'][0], TIPS['Left'][3], CHIN, TIPS['Left'][4], TIPS['Right'][1], TIPS['Left'][2], BELLY, TIPS['Right'][3], TIPS['Left'][1], TIPS['Right'][4]]
    for j, n in enumerate(DROPS):
        p[n] = falling(idle, n, src[j], t, (.45 + j * TI / 12 * 5) % TI, TI, .45)
    stones = [('Torso', (-1.15, -.7, 5.0)), ('Left_Upper_Arm', (2.6, -.2, 4.5)), ('Right_Forearm', (-3.5, .2, 3.0)), ('Torso', (.7, 1.45, 4.9)), ('Left_Forearm', (3.6, .3, 2.6)), ('Torso', (-.9, -1.3, 3.8))]
    for j, n in enumerate(FLAKES):
        p[n] = (V(), ID, 0) if j >= len(stones) else falling(idle, n, stones[j], t, (.9 + j * TI / 6) % TI, TI, .05, V((stones[j][1][0] * .22, stones[j][1][1] * .3, .9)), 15, (1, j % 3 - 1, .4))


# ---------------------------------------------------------------- run
NR = 20
TR = NR / FPS
SPEED = 4.5
DUTY = {'Right': .58, 'Left': .48}
PH = {'Right': 0., 'Left': .53}                      # not exactly half: one step comes late


def step(s, u):
    """foot of one leg: u = 0..1 from the moment it lands"""
    d, k = DUTY[s], (-1 if s == 'Right' else 1)
    S = SPEED * d * TR
    x = k * (.10 if k < 0 else .02)
    c = .05 - AT[LEG[s][2]].y + .02
    if u < d:
        return V((x, c - S / 2 + S * u / d, 0)), ID
    q = (u - d) / (1 - d)
    y = c + S / 2 - S * (q * q * (3 - 2 * q))
    lift = (.78 if k < 0 else .55) * sin(pi * q) ** .8
    a = track(q, (0, 0), (.3, 26 if k < 0 else 18), (.75, -16), (1, 0))
    return V((x + k * .16 * sin(pi * q), y, lift + .25 * abs(sin(rad(a))))), rot(a, 0, k * 10 * sin(pi * q))


def running(t):
    p = Pose()
    w = 2 * pi / TR
    u = t / TR
    # low just after each landing; the landing of the long step is heavier
    bob = -.12 * cos(2 * w * t - 1.0) - .05 * cos(w * t - .6)
    p.add(BODY, 0, 0, 0, (-.17 * cos(w * t - .9), -.05 * sin(2 * w * t), -.42 + bob))
    p.add('Pelvis', 7 + 2 * sin(2 * w * t), 6.5 * cos(w * t - .9), 9 * sin(w * t + 1.2))
    p.add('Torso', 9 + 4.5 * cos(2 * w * t - 1.9) + 2 * sin(w * t), -11 * cos(w * t - 1.3) - 2.5, -17 * sin(w * t + 1.0) + 2)
    p.add('Neck', -8 - 2.5 * cos(2 * w * t - 2.4), 3.5 * cos(w * t - 1.9), 7 * sin(w * t + .7))
    p.add('Head', -7 - 4.5 * cos(2 * w * t - 2.9), 5 * cos(w * t - 2.3), 5 * sin(w * t + .4))
    p.add('Jaw', 8 + 6 * cos(2 * w * t - 3.3))
    for s, k in SIDES:
        up, fo, ha, fi, th = ARM[s]
        a = w * t + (pi if k < 0 else .25)           # opposite to the leg on the same side
        big = 34 if k < 0 else 25
        p.add(up, -4 + big * cos(a), -k * (10 + 7 * sin(2 * w * t + .6 * k)), 0, (0, 0, .07 * cos(2 * w * t - 2)))
        p.add(fo, -30 + (20 if k < 0 else 15) * cos(a - .7), 0, 0)
        p.add(ha, 12 * cos(a - 1.3), k * 6 * sin(2 * w * t), 0)
        p.add(fi, 0, k * (14 + 9 * cos(a - 1.8)), 0)
        p.add(th, 0, -k * (4 + 6 * cos(a - 1.9)), 0)
    plant(p, {s: step(s, (u - PH[s]) % 1) for s, _ in SIDES})
    flames(p, t, w, -24)
    floating(p, t, w, .28)
    return p


def run_fx(t, p):
    src = [TIPS['Right'][2], TIPS['Left'][0], TIPS['Right'][0], TIPS['Left'][2], CHIN, TIPS['Left'][4], TIPS['Right'][1], TIPS['Left'][3], BELLY, TIPS['Right'][3], TIPS['Left'][1], TIPS['Right'][4]]
    q = random.Random(4)
    for j, n in enumerate(DROPS):
        p[n] = falling(running, n, src[j], t, (.1 + j * TR / 12 * 5) % TR, TR, .10, (q.uniform(-.6, .6), 2.6, .8), 19)
    stones = [('Torso', (-1.0, 1.4, 4.6)), ('Torso', (.9, 1.5, 4.9)), ('Left_Upper_Arm', (2.4, .7, 4.7)), ('Right_Upper_Arm', (-2.4, .7, 4.7)), ('Pelvis', (.5, 1.5, 2.2)), ('Pelvis', (-.6, 1.5, 2.0)), ('Left_Forearm', (3.4, .6, 3)), ('Right_Forearm', (-3.4, .6, 3))]
    for j, n in enumerate(FLAKES):
        p[n] = (V(), ID, 0) if j >= len(stones) else falling(running, n, stones[j], t, (.05 + j * TR / 8 * 3) % TR, TR, .03, (stones[j][1][0] * .3, 3.0, 1.6), 19, (1, q.uniform(-1, 1), .3))


# ---------------------------------------------------------------- double punch
FIST = {'Right': V((-.95, -4.75, 3.45)), 'Left': V((.90, -5.15, 3.25))}
HIT = {'Right': 5.2, 'Left': 10.2}


def punching(f):
    """f = 0..17"""
    p = Pose()
    p.update(IDLE0)
    for l in LEG.values():
        for x in l:
            p.pop(x, None)
    tw = track(f, (0, 0), (2.4, -22), (5.2, 30), (6.2, 28), (10.2, -31), (11.4, -28), (17, 0))
    lean = track(f, (0, 0), (2.4, -6), (5.2, 13), (7.3, 7), (10.2, 17), (11.6, 15), (17, 0))
    roll = track(f, (0, 0), (2.4, 4), (5.2, -7), (10.2, 9), (12, 7), (17, 0))
    p.add(BODY, 0, 0, 0, (track(f, (0, 0), (5.2, .10), (10.2, -.12), (17, 0)), track(f, (0, 0), (2.4, .18), (5.2, -.52), (7.4, -.55), (10.2, -.95), (12, -.88), (17, 0)),
                          track(f, (0, 0), (2.4, -.10), (5.2, -.32), (7.4, -.24), (10.2, -.40), (12, -.34), (17, 0))))
    p.add('Pelvis', lean * .3, roll * .3, tw * .35)
    p.add('Torso', lean * .7, roll * .7, tw * .75)
    p.add('Neck', -lean * .4, -roll * .3, -tw * .45)
    p.add('Head', -lean * .35 + track(f, (0, 0), (3, -4), (6, 5), (8, -2), (11, 6), (17, 0)), -roll * .3, -tw * .45)
    p.add('Jaw', track(f, (0, 0), (2, -4), (5, 15), (7.6, 5), (10, 18), (13, 6), (17, 0)))
    plant(p, {'Right': (V((-.05, 0, 0)) * 0 + V((0, track(f, (0, 0), (1, 0), (4.4, -.42), (11.5, -.42), (14.6, 0), (17, 0)), .30 * (sin(pi * ease(1, 4.4, f)) + sin(pi * ease(11.5, 14.6, f))))), ID),
              'Left': (V((0, track(f, (0, 0), (5.6, 0), (9.4, -1.55), (12.4, -1.55), (16.6, 0)), .42 * (sin(pi * ease(5.6, 9.4, f)) + sin(pi * ease(12.4, 16.6, f))))), ID)})
    for s, k in SIDES:
        names = ARM[s]
        h = HIT[s]
        home = p.world('Torso')[0] + p.world('Torso')[1] @ IDLE0.world('Torso')[1].transposed() @ (IDLE0.world(names[2])[0] - IDLE0.world('Torso')[0])
        cock = p.world('Torso')[0] + p.world('Torso')[1] @ V((k * 2.5, .55, .35))
        if s == 'Right':
            keys = ((0, home), (2.4, cock), (h - .1, FIST[s]), (h + .9, FIST[s] + V((.35, .12, -.12))), (10.5, home + V((0, .3, .5))), (15, home))
        else:                                        # hangs back as a counterweight, then swings round
            keys = ((0, home), (3.2, home + V((.3, .1, .2))), (h - 3.0, cock), (h - .1, FIST[s]), (h + 1.0, FIST[s] + V((-.5, .15, -.2))), (16.2, home))
        at = track(f, *keys)
        out = track(f, *(((0, 0), (2.4, .5), (h, 1), (h + 1, 1), (12, 0)) if s == 'Right' else ((0, 0), (3, 0), (h - 3, .5), (h, 1), (h + 1, 1), (16.2, 0))))
        idle_local = {n: p[n] for n in names}
        fist = IDLE0.world(names[2])[1].to_quaternion().slerp(rot(-88, 0, k * -6).to_quaternion(), out).to_matrix()
        limb(p, *names[:3], at, fist, V((k * .9, .55, -.35)))
        w = ease(0, 2, f) * (1 - ease(11.5 if s == 'Right' else 13.5, 17, f))
        for n in names[:3]:
            l, r, _ = idle_local[n]
            p[n] = (l, r.to_quaternion().slerp(p[n][1].to_quaternion(), w).to_matrix(), 1)
        p.add(names[3], 0, k * 42 * max(out, .8 * w), 0)
        p.add(names[4], 0, -k * -14 * out, 0)
    for i, n in enumerate(FLAMES):
        p.add(n, track(f - i * .3, (0, 0), (3, 10), (6, -22), (8, 6), (11, -24), (15, 0)), 14 * sin(f * 1.8 + i) * sin(pi * f / 17), 0)
    for i, n in enumerate(FLOAT):
        p.add(n, 0, 0, 0, V((.12 * (1, -1)[i % 2], .22, .16)) * sin(pi * ease(2, 17, f)))
    return p


def punch_fx(f, p):
    """lava whipped forward at each hit; everything is gone at the last frame"""
    q = random.Random(9)
    for j, n in enumerate(DROPS + FLAKES):
        stone = n in FLAKES
        s = ('Right', 'Left')[j % 2]
        k = -1 if s == 'Right' else 1
        f0 = HIT[s] - q.uniform(.2, 1.1)
        dt = (f - f0) / FPS
        life = (5.6 if stone else 5.2) / FPS
        v = V((k * -.5 + q.uniform(-2.8, 2.8), -q.uniform(3.5, 7.5), q.uniform(1.0, 5.2)))
        axis = (q.uniform(-1, 1), 1, q.uniform(-1, 1))
        if not 0 <= dt < life or f in (0, 17):
            p[n] = (V(), ID, 0)
            continue
        a = punching(f0).point(ARM[s][2], AT[ARM[s][2]] + V((0, 0, -.55)) + V((q.uniform(-.3, .3), 0, q.uniform(-.2, .2))))
        at = a + v * dt - V((0, 0, 9 * dt * dt))
        now = v - V((0, 0, 18 * dt))
        r = turn(axis, 900 * dt) if stone else V((0, 0, 1)).rotation_difference(-now).to_matrix()
        p[n] = (at - AT[n], r, (1.3 if stone else 1.7) * (1 - (dt / life) ** 3))


IDLE0 = idle(0)
NI = int(TI * FPS)
I, F, A = [idle(i / FPS) for i in range(NI + 1)], [running(i / FPS) for i in range(NR + 1)], [punching(i) for i in range(18)]
for i, p in enumerate(I):
    idle_fx(i / FPS, p)
for i, p in enumerate(F):
    run_fx(i / FPS, p)
for i, p in enumerate(A):
    punch_fx(i, p)
# the punch leaves and returns to the first frame of the idle, falling drops included
for n in FX:
    A[0][n] = I[0][n]
    A[17][n] = I[0][n]
result = {'1_LavaElemental_Idle': bake('1_LavaElemental_Idle', I[:NI], BONES, FX), '2_LavaElemental_Run': bake('2_LavaElemental_Run', F[:NR], BONES, FX),
          '3_LavaElemental_DoublePunch': bake('3_LavaElemental_DoublePunch', A, BONES, FX),
          'seams (studs, degrees)': [seam(I[0], I[NI], BONES), seam(F[0], F[NR], BONES), seam(I[0], A[0], BONES), seam(I[0], A[17], BONES)]}
FEET = [l[2] for l in LEG.values()]
for n, fr in (('1_LavaElemental_Idle', (1, 30, 60, 80)), ('2_LavaElemental_Run', range(1, 21, 2)), ('3_LavaElemental_DoublePunch', range(1, 19, 2))):
    usar(n)
    result['feet ' + n] = lowest(FEET, fr)
usar('1_LavaElemental_Idle')
result['conferir'], result['panel'] = conferir(), instalar_painel("Lava")
