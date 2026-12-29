"""Animations of Pirausta. Run inside Blender with Pirausta.blend open; it replaces the three of them.
1_Pirausta_Idle, 5 s loop: starts with the wings partly folded, opens and shows them, folds them again; looks to both sides.
2_Pirausta_Fly, 1 s loop: four wing beats, legs hanging, antennae blown back, lava droplets falling behind.
3_Pirausta_Attack, 0.75 s: leans, launches forward and strikes with both front legs. Starts and ends on frame 1 of the idle.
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


# ---------------------------------------------------------------- strike
def attack(f):
    """f = 0..17; the blow lands at f = 7"""
    p = Pose()
    p.update(IDLE0)
    for l in LEG.values():
        for x in l:
            p.pop(x, None)
    for x in WING:
        p.pop(x, None)
    pitch = track(f, (0, 0), (2.4, 15), (4.6, 21), (7, -9), (9, -4), (11, 8), (17, 0))
    y = track(f, (0, 0), (2.2, .30), (7, -2.05), (8.8, -1.95), (16.4, 0), (17, 0))
    z = track(f, (0, 0), (2.4, -.20), (5.2, .50), (7.4, .42), (10.5, .04), (13, .22), (16.4, 0), (17, 0))
    p.add(BODY, pitch, 0, 0, (0, y, z))
    p.add('Head', -.75 * pitch + track(f, (0, 0), (7, -6), (8.5, 9), (12, 0), (17, 0)), 0, 0, (0, track(f, (0, 0), (5, 0), (7, .10), (9, .08), (12, 0)), 0))
    for i, n in enumerate(ABD):
        g = f - i * .28
        p.add(n, track(g, (0, 0), (3, 4), (6, -5), (9, 5.5), (12.5, -1.5), (15.6, 0)))
    for s, k in SIDES:
        open_ = track(f, (0, 0), (3, .95), (12, .95), (16.8, 0))
        lift = track(f, (0, 0), (3.2, 46), (6.2, -32), (8.6, 20), (11.5, 4), (16.5, 0))
        late = track(f - 1.1, (0, 0), (3.2, 46), (6.2, -32), (8.6, 20), (11.5, 4), (15.6, 0))
        wing(p, s, open_, IDLE0_LIFT[s] + lift, track(f, (0, 0), (3, 10), (6.4, -16), (10, 4), (17, 0)), track(f, (0, 0), (4, 8), (7, -8), (12, 0)), IDLE0_LOW[s][0], IDLE0_LOW[s][1] + .30 * (late - lift), IDLE0_EMB[s])
        back = [track(f - .6 * j, (0, 0), (2.4, 5), (5.6, -20 - 4 * j), (8.6, 14 + 4 * j), (11.5, -4), (15.6, 0)) for j in range(3)]
        antenna(p, s, (back[0], 0), (back[1], 0), (back[2], k * .25 * back[2]))
    off = {}
    for (nm, s) in LEG:
        if nm == 'Front':
            continue
        d = .4 if nm == 'Rear' else 0
        g = track(f - d, (0, 0), (3.4, 0), (7.2, -1.45), (10.4, -1.45), (14.8, 0), (16.6, 0))
        h = .42 * sin(pi * ease(3.4, 7.2, f - d)) + .26 * sin(pi * ease(10.4, 14.8, f - d))
        off[(nm, s)] = V((0, g, h))
    plant(p, off, list(off))
    for s, k in SIDES:                                  # both front legs together
        key = ('Front', s)
        u = LEG[key][0]
        reach = track(f, (0, 0), (3, 0), (6.6, 1), (8.6, 1), (13.5, 0))
        p.add(u, 0, 0, 0, (-k * .10 * reach, -.42 * reach, .10 * reach))
        rest = AT[LEG[key][2]]
        far = V((k * .34, -4.75, 1.62))
        carry = rest + V((0, y, max(0, z) * .9 + .30 * sin(pi * ease(1.5, 5, f))))
        home = rest + V((0, 0, .30 * sin(pi * ease(12, 16.4, f))))
        at = home if f <= 1.2 or f >= 16.4 else track(f, (0, rest), (1.2, rest), (3.6, carry + V((0, .25, .55))), (6.8, far), (8.6, far + V((0, .05, -.10))), (12.4, rest + V((0, y, .5))), (16.4, rest))
        a = track(f, (0, 0), (3, 25), (6.6, -72), (8.6, -66), (13, 0), (17, 0))
        limb(p, *LEG[key], at, rot(a, 0, 0))
    return p


def attack_fx(f, p):
    r = random.Random(3)
    for j, n in enumerate(DROPS):
        dt, life = (f - 6.6 - .12 * (j % 4)) / FPS, 5.4 / FPS
        v = V((r.uniform(-3.4, 3.4), r.uniform(-3.5, .2), r.uniform(-.5, 4.2)))
        if not 0 <= dt < life or f in (0, 17):
            p[n] = (V(), ID, 0)
            continue
        now = v - V((0, 0, 16 * dt))
        p[n] = (V((r.uniform(-.35, .35), -4.75, 1.65)) + v * dt - V((0, 0, 8 * dt * dt)) - AT[n], V((0, 0, 1)).rotation_difference(-now).to_matrix(), 1.5 * (1 - (dt / life) ** 2))


IDLE0 = idle(0)
# what the idle adds to the folded wings on its first frame, so the attack leaves from exactly there
IDLE0_LIFT = {s: 0. for s, _ in SIDES}
IDLE0_LOW = {s: (0., 0.) for s, _ in SIDES}
IDLE0_EMB = {s: 5 * sin(KS[s]) for s, _ in SIDES}
I, F, A = [idle(i / FPS) for i in range(121)], [flying(i / FPS) for i in range(25)], [attack(i) for i in range(18)]
for i, p in enumerate(F):
    fly_fx(i / FPS, p)
for i, p in enumerate(A):
    attack_fx(i, p)
SC = ['Eyelids'] + DROPS
result = {'1_Pirausta_Idle': bake('1_Pirausta_Idle', I[:120], BONES, SC), '2_Pirausta_Fly': bake('2_Pirausta_Fly', F[:24], BONES, SC), '3_Pirausta_Attack': bake('3_Pirausta_Attack', A, BONES, SC),
          'seams (studs, degrees)': [seam(I[0], I[120], MOVES), seam(F[0], F[24], MOVES + DROPS), seam(I[0], A[0], MOVES), seam(I[0], A[17], MOVES)]}
FEET = [l[2] for l in LEG.values()]
for n, fr in (('1_Pirausta_Idle', (1, 30, 55, 90)), ('3_Pirausta_Attack', range(1, 19, 2))):
    usar(n)
    result['feet ' + n] = lowest(FEET, fr)
    result['wings ' + n] = {k: min(v) for k, v in lowest([x for x in WING if 'Embers' not in x], fr).items()}
usar('1_Pirausta_Idle')
result['conferir'], result['panel'] = conferir(), instalar_painel("Pirausta")
