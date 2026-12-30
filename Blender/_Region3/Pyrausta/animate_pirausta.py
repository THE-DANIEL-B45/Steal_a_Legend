"""Animations of Pirausta. Run inside Blender with Pirausta.blend open; it replaces the three of them, or only one if ONLY holds its name.
1_Pirausta_Idle, 5 s loop: starts with the wings partly folded, opens and shows them, folds them again; looks to both sides.
2_Pirausta_Fly, 1 s loop: four wing beats, legs hanging, antennae blown back, lava droplets falling behind.
3_Pirausta_Attack, 0.75 s, all in the air: raises the wings, dives forward and strikes with both wings and both front legs.
Starts and ends on frame 1 of the flight.
The droplets are baked meshes (scale 0 while hidden)."""
KIT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\_Kit\animation_kit.py"
exec(open(KIT, encoding="utf-8").read())
import random

BODY = 'Anim_Corpo'
SIDES = (('Right', -1), ('Left', 1))
ABD = [f'Abdomen_{i}' for i in range(1, 6)]
ANT = {s: [f'Antenna_{s}_{x}' for x in ('Base', 'Middle', 'Flame_Tip')] for s, _ in SIDES}
LEG = {(n, s): (f'{n}_{s}_Upper_Leg', f'{n}_{s}_Lower_Leg', f'{n}_{s}_Foot') for n in ('Front', 'Middle', 'Rear') for s, _ in SIDES}
WING = [x for s, _ in SIDES for x in (f'Wing_{s}', f'Wing_{s}_Lower_Lobe', f'Wing_{s}_Embers')]
DROPS = [f'Lava_Drop_{i:02}' for i in range(1, 15)]
MOVES = [BODY, 'Thorax', 'Head'] + ABD + sum(ANT.values(), []) + [x for l in LEG.values() for x in l] + WING
BONES = MOVES + ['Eyelids'] + DROPS
ONLY = globals().get('ONLY')
if ONLY:                                                # keeps the other animations as they are in the file
    if ONLY in bpy.data.actions:
        bpy.data.actions.remove(bpy.data.actions[ONLY])
    for _, i in alvos():
        if i.animation_data:
            i.animation_data.action = None
    for o in O:
        if 'rest_loc' in o:
            o.location, o.rotation_euler = o['rest_loc'], (0, 0, 0)
else:
    clear_animations()
joints(*BONES)
KS = {'Right': -1, 'Left': 1}


def wing(p, s, open_, lift=0., sweep=0., twist=0., lower=0., lower_lift=0., ember=0.):
    """open_: 0 = partly folded over the back, 1 = spread as modelled. lift up, sweep forward, in degrees.
    lower: how far the lower lobe closes behind the upper one"""
    k, f = KS[s], 1 - open_
    n = f'Wing_{s}'
    p.add(n, -9 * f + twist, -k * (lift - 5 * f), k * (36 * f - sweep))
    p.add(n + '_Lower_Lobe', 7 * f, -k * lower_lift, k * (6 * f + lower))
    p.add(n + '_Embers', 0, -k * ember * .5, k * ember * .4, (0, 0, .02 * ember / 5))


def plant(p, off=None, legs=LEG):
    for key in legs:
        limb(p, *LEG[key], AT[LEG[key][2]] + (off or {}).get(key, V()), ID)


def antenna(p, s, a, b, c):
    """bend of the three joints: (x back is negative, y sideways)"""
    for n, (x, y) in zip(ANT[s], (a, b, c)):
        p.add(n, x, y, 0)


W5 = 2 * pi / 5


def idle(t):
    p = Pose()
    br = sin(3 * W5 * t)
    o = track(t, (0, 0), (.45, 0), (1.75, 1.03), (2.0, 1), (3.05, 1), (4.35, -.03), (4.6, 0), (5, 0))
    show = max(0, min(1, o))
    p.add(BODY, -2.5 * show + .8 * sin(3 * W5 * t), 1.0 * sin(W5 * t), 1.2 * sin(W5 * t + .5) - 1.2 * sin(.5), (.03 * sin(W5 * t), 0, .028 * br + .05 * show))
    p.add('Thorax', -1.0 * br)
    yaw = track(t, (0, 0), (.35, 0), (.85, 25), (1.55, 23), (2.15, -4), (2.6, -27), (3.4, -25), (4.0, 3), (4.5, 0), (5, 0))
    tip = track(t, (0, 0), (.85, 9), (1.55, 8), (2.6, -10), (3.4, -9), (4.2, 0), (5, 0))      # curious tilt
    p.add('Head', 1.2 * sin(3 * W5 * t - .7) + track(t, (0, 0), (.9, -5), (1.7, 2), (2.7, 4), (3.5, -3), (4.4, 0), (5, 0)), tip, yaw)
    p.size('Eyelids', 1 if any(a <= t <= a + .10 for a in (.60, 2.30, 2.55, 4.45)) else 0)
    for i, n in enumerate(ABD):
        p.add(n, .9 * sin(3 * W5 * t - .5 - i * .4) + (-1.0 * show if i > 1 else 0), 0, 1.7 * sin(W5 * t - i * .45))
    flut = show * sin(8 * W5 * t)                       # tiny quiver while they are open
    for s, k in SIDES:
        d = 0 if k < 0 else .10
        o2 = track(t - d, (0, 0), (.45, 0), (1.75, 1.03), (2.0, 1), (3.05, 1), (4.35, -.03), (4.6, 0), (5, 0))
        late = track(t - d - .16, (0, 0), (.45, 0), (1.75, 1.05), (2.05, 1), (3.05, 1), (4.35, -.05), (4.6, 0), (5, 0))
        wing(p, s, o2, show * (7 + 2.2 * sin(2 * W5 * t + d)) + 1.2 * flut + .8 * br, 0, .8 * flut, 14 * (o2 - late) * 1.2, 5 * (o2 - late) + 1.5 * flut, 5 * sin(3 * W5 * t + k))
        a = 0 if k < 0 else 2.1
        antenna(p, s, (3.5 * sin(2 * W5 * t + a), k * 3.5 * sin(3 * W5 * t + 1.3 * a)), (4.5 * sin((2 if k < 0 else 3) * W5 * t + a - .7), k * 5 * sin((3 if k < 0 else 2) * W5 * t + a - .8)),
                (7 * sin((2 if k < 0 else 3) * W5 * t + a - 1.5), k * 8 * sin((3 if k < 0 else 2) * W5 * t + a - 1.6)))
    tap = lambda a, h: h * sin(pi * ease(a, a + .32, t))
    plant(p, {('Front', 'Left'): V((0, -.06 * sin(pi * ease(2.05, 3.0, t)) ** 2, tap(2.05, .13) + tap(2.45, .10))), ('Middle', 'Right'): V((0, 0, tap(3.55, .10))), ('Rear', 'Left'): V((0, 0, tap(1.0, .08)))})
    return p


# ---------------------------------------------------------------- flight
def flying(t):
    p = Pose()
    w, b = 2 * pi * t, 2 * pi * 4 * t                   # slow drift, wing beat

    def up(lag):
        a = b - lag
        return cos(a + .35 * sin(a))                    # quick on the way down
    push = -sin(b - .5)
    p.add(BODY, 13 + 2.2 * cos(b - .9), 3.0 * sin(w), 2.2 * sin(w + .8), (.10 * sin(w), .05 * sin(2 * w), 1.25 + .11 * push + .07 * sin(w + 1)))
    p.add('Thorax', 1.5 * cos(b - 1.2))
    p.add('Head', -10 - 2.4 * cos(b - 1.6), -2.5 * sin(w - .5), 3.5 * sin(w + 2))
    p.size('Eyelids', 0)
    for s, k in SIDES:
        d = .05 if k > 0 else 0
        wing(p, s, 1.0, 8 + 47 * up(d), 6 + 11 * sin(b - d), -11 * sin(b - d), 5 * cos(b - 1.0), 15 * up(1.1 + d) - 2, 8 * sin(b))
        a = 0 if k < 0 else 1.7
        antenna(p, s, (-15 + 3 * sin(b - .8 + a) + 3 * sin(w + a), k * (5 + 4 * sin(2 * w + a))), (-15 + 5 * sin(b - 1.5 + a), k * (5 + 6 * sin(2 * w + a - .7))),
                (-17 + 8 * sin(b - 2.3 + a) + 3 * sin(w + a), k * (6 + 8 * sin(2 * w + a - 1.4))))
    for i, n in enumerate(ABD):
        p.add(n, (2.5 if i < 2 else 1.5) + 2.4 * cos(b - 1.4 - i * .45), 0, 2.6 * sin(w - .5 - i * .5))
    for j, ((nm, s), (u, l, f)) in enumerate(LEG.items()):
        k = KS[s]
        q = 3 * sin(b - 1 - .5 * j) + 3 * sin(w + 1.3 * j)
        p.add(u, (22, 14, 10)[j // 2] + q, k * ((14, 26, 24)[j // 2] + q * .5), 0)
        p.add(l, (30, 26, 28)[j // 2] + 1.4 * q, k * -10, 0)
        p.add(f, 12 + q, 0, 0)
    return p


def fly_fx(t, p):
    r = random.Random(5)
    for j, n in enumerate(DROPS):
        t0 = (j * 5 % 14) / 14
        src = [('Abdomen_2', V((0, 1.2, 1.0))), ('Thorax', V((0, 0, .35))), ('Abdomen_4', V((0, 2.2, .55))), ('Thorax', V((.4, .3, .5))), ('Abdomen_3', V((.25, 1.7, .8))), ('Thorax', V((-.4, .2, .5))), ('Abdomen_5', V((0, 2.75, .55)))][j % 7]
        v = V((r.uniform(-.5, .5), r.uniform(1.6, 2.6), .2))
        life, grow = r.uniform(.42, .60), .12
        dt = (t - t0 + grow) % 1. - grow
        if dt < 0:
            p[n] = (flying(t).point(*src) - AT[n], ID, 1.1 * (1 + dt / grow))
        elif dt < life:
            a = flying(t0).point(*src)
            now = v - V((0, 0, 13 * dt))
            at = a + v * dt - V((0, 0, 6.5 * dt * dt))
            p[n] = (at - AT[n], V((0, 0, 1)).rotation_difference(-now).to_matrix(), 1.1 * (1 - ease(.55 * life, life, dt)) * (1 if at.z > .05 else 0))
        else:
            p[n] = (V(), ID, 0)


# ---------------------------------------------------------------- strike, in the air
BLOW = 7
FLY0 = flying(0)


def fly_wing(d):
    """numbers of a wing on the first frame of the flight: lift, sweep, twist, lower, lower_lift, ember"""
    up = lambda lag: cos(-lag + .35 * sin(-lag))
    return 8 + 47 * up(d), 6 + 11 * sin(-d), -11 * sin(-d), 5 * cos(-1.0), 15 * up(1.1 + d) - 2, 0


def attack(f):
    """f = 0..17; the blow lands at f = 7. It never touches the ground: three wing beats, and the second one, thrown forward, is the blow"""
    p = Pose()
    p.update(FLY0)
    pitch = track(f, (0, 0), (3.4, -17), (5.4, 6), (BLOW, -15), (8.6, -12), (12, 5), (17, 0))
    y = track(f, (0, 0), (3.2, .55), (BLOW, -2.05), (8.6, -2.15), (16, 0), (17, 0))
    z = track(f, (0, 0), (2, .16), (4.2, .46), (BLOW, -.10), (8.6, -.04), (10.4, -.12), (13.4, .16), (17, 0))
    p.add(BODY, pitch, 0, 0, (0, y, z))
    p.add('Head', -.7 * pitch + track(f, (0, 0), (BLOW, -4), (8.5, 7), (12, 0), (17, 0)))
    for i, n in enumerate(ABD):
        p.add(n, track(f - i * .28, (0, 0), (3.2, 5), (6, -5), (8.8, 7), (12, -2), (15.4, 0)))
    for s, k in SIDES:
        n0 = fly_wing(.05 if k > 0 else 0)
        beat = lambda i, *m: track(f, (0, n0[i]), *m, (17, n0[i]))
        lift = lambda g: track(g, (0, n0[0]), (1.9, -12), (4.7, 54), (BLOW, -26), (8.2, -34), (10.8, 50), (13.7, -36), (17, n0[0]))
        lag = lift(f - .8 * ease(0, 2, f) * (1 - ease(14.5, 17, f))) - lift(f)
        for x in ('', '_Lower_Lobe', '_Embers'):
            p.pop(f'Wing_{s}' + x)
        wing(p, s, 1., lift(f), beat(1, (1.9, 14), (4.5, -20), (BLOW, 58), (8.4, 62), (10.8, 2), (13.7, 14)), beat(2, (1.9, -6), (4.5, 12), (BLOW, -16), (8.4, -10), (11, 6), (13.7, -8)),
             beat(3, (4.5, 2), (BLOW, -4), (11, 3)), beat(4, (4.5, 4), (BLOW, 0), (11, 2)) + .30 * lag, beat(5, (4.5, 6), (BLOW, -7), (10, 7), (13, -5)))
        for j, n in enumerate(ANT[s]):
            back = track(f - .5 * j, (0, 0), (3, 7), (5.8, -10 - 4 * j), (8.4, 24 + 5 * j), (11.4, -4), (15.4, 0))
            p.add(n, back, k * .2 * back)
    trail = track(f, (0, 0), (3.2, -10), (6, 22), (8.6, -26), (12, 8), (16.4, 0))         # the legs in the air follow the body late
    for (nm, s), (u, l, e) in LEG.items():
        if nm != 'Front':
            p.add(u, trail * (.8 if nm == 'Middle' else 1))
            p.add(l, .6 * trail)
            continue
        w, k = track(f, (0, 0), (1.5, 0), (4.6, 1), (8.8, 1), (15.2, 0)), KS[s]           # both front legs strike together with the wings
        reach = track(f, (0, 0), (4.4, 0), (BLOW - .3, 1), (8.6, 1), (15.2, .5))
        if w:
            a, q = p.world('Thorax')
            shoulder = a + q @ (AT[u] - AT['Thorax'])
            g = Pose(p)
            g[u] = (V((-k * .10, -.42, .10)) * reach, ID, 1)
            near, far = shoulder + V((k * .10, -.75, -.45)), shoulder + V((-k * .14, -2.4, -.10))
            limb(g, u, l, e, near.lerp(far, reach), rot(20 - 92 * reach))
            for n in (u, l, e):
                p[n] = (p[n][0].lerp(g[n][0], w), p[n][1].to_quaternion().slerp(g[n][1].to_quaternion(), w).to_matrix(), 1)
    return p


def paws(f):
    p = attack(f)
    return sum((p.world(LEG['Front', s][2])[0] for s, _ in SIDES), V()) / 2 + V((0, -.45, 0))


def attack_fx(f, p):
    """the drops of the flight finish falling, sparks jump out of the blow, and the drops of the flight come back at the end"""
    if f <= 5 or f >= 13:
        t = f / FPS if f <= 5 else 1 + (f - 17) / FPS
        fly_fx(t % 1, p)
        k = 1 - ease(3, 6, f) if f <= 5 else ease(12, 17, f)
        for n in DROPS:
            l, r, s = p[n]
            p[n] = (l, r, s * k)
        return
    r, at = random.Random(3), paws(BLOW)
    for j, n in enumerate(DROPS):
        dt, life = (f - BLOW + .4 - .12 * (j % 4)) / FPS, 5.4 / FPS
        v = V((r.uniform(-3.8, 3.8), r.uniform(-3.5, .2), r.uniform(-1.5, 4.2)))
        if not 0 <= dt < life:
            p[n] = (V(), ID, 0)
            continue
        now = v - V((0, 0, 16 * dt))
        p[n] = (at + V((r.uniform(-.35, .35), 0, 0)) + v * dt - V((0, 0, 8 * dt * dt)) - AT[n], V((0, 0, 1)).rotation_difference(-now).to_matrix(), 1.5 * (1 - (dt / life) ** 2))

I, F, A = [idle(i / FPS) for i in range(121)], [flying(i / FPS) for i in range(25)], [attack(i) for i in range(18)]
for i, p in enumerate(F):
    fly_fx(i / FPS, p)
for i, p in enumerate(A):
    attack_fx(i, p)
SC = ['Eyelids'] + DROPS
CLIPS = {'1_Pirausta_Idle': I[:120], '2_Pirausta_Fly': F[:24], '3_Pirausta_Attack': A}
result = {n: bake(n, c, BONES, SC) for n, c in CLIPS.items() if ONLY in (None, n)}
result['seams (studs, degrees)'] = [seam(I[0], I[120], MOVES), seam(F[0], F[24], MOVES + DROPS), seam(F[0], A[0], MOVES + DROPS), seam(F[0], A[17], MOVES + DROPS)]
FEET = [l[2] for l in LEG.values()]
usar('1_Pirausta_Idle')
result['feet 1_Pirausta_Idle'] = lowest(FEET, (1, 30, 55, 90))
usar(ONLY or '1_Pirausta_Idle')
result['conferir'], result['panel'] = conferir(), instalar_painel("Pirausta")
