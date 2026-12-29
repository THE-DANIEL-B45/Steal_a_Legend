"""Animations of the Arcane Merman (Triton). 1_..._Idle, 5 s loop: looks to both sides and taps the trident once (marker StaffTap, 3.7 s).
2_..._Run, 1 s loop. 3_..._Attack, 0.75 s: a thrust of the trident (marker TridentImpact)."""
FPS = 60
KIT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\_Kit\animation_kit.py"
exec(open(KIT, encoding="utf-8").read())
exec(open(KIT.replace('animation_kit', 'motion_kit'), encoding="utf-8").read())
names = lambda *b: sorted(o.name for o in bpy.data.objects if o.name.startswith(b))
BODY, SIDES = 'Anim_Corpo', (('R', -1), ('L', 1))
ARM = {s: [f'{n}_{s}' for n in ('UpperArm', 'LowerArm', 'Hand')] for s, _ in SIDES}
LEG = {s: [f'{n}_{s}' for n in ('UpperLeg', 'LowerLeg', 'Foot')] for s, _ in SIDES}
TAIL = ['Tail_Base', 'Tail_01', 'Tail_02', 'Tail_03', 'Tail_04', 'Tail_Fin']
HAIR = [[f'Hair_{r}_{c}' for r in ('Upper', 'Middle', 'Lower')] for c in range(1, 6)]
SIDE = names('Hair_Side_')
SMALL = names('Ear_Fin_', 'Earring_', 'Skirt_') + ['Waist_Ornament']
BUB, DROP = names('Bubble_'), names('Water_Drop_')
MOVES = [BODY, 'Hips', 'Chest', 'Head', 'Eyebrows'] + sum(ARM.values(), []) + sum(LEG.values(), []) + TAIL + sum(HAIR, []) + SIDE + SMALL
SCALED = ['Eyelids', 'Trident_Impact', 'Thrust_Trail', 'Staff_Ring'] + BUB + DROP
clear_animations()
joints(*(MOVES + SCALED))
ELBOW = V((-1, .15, -.15))
PLANT = V((0, 0, -.095))                                    # the foot of the trident on the ground


def hair(p, t, T, beats, k=1., back=0., lag=0.):
    """the hair floats all the time: a wave runs down each column, one column after the other"""
    w = 2 * pi * beats / T
    for c, col in enumerate(HAIR):
        for i, n in enumerate(col):
            a = w * t - .8 * i - .55 * c
            p.add(n, k * (2.6 + 1.5 * i) * sin(a) + back * (1, .6, .45)[i], k * (2.0 + 1.2 * i) * sin(a * 1 - 1.1), lag * (1, .7, .5)[i])
    for i, n in enumerate(SIDE):
        p.add(n, k * 4 * sin(w * t - .4 - i) + back * .7, k * 3 * sin(w * t - 1.4 - i), lag)
    for i, n in enumerate(SMALL):
        d = 1 if n.endswith('_L') else -1
        a = w * t - .7 * i
        if n[:3] == 'Ear' and 'Fin' in n:
            p.add(n, 0, 0, d * 7 * k * sin(a) + d * back * .4)
        elif 'Skirt' in n:
            p.add(n, 1.2 * k * sin(a), 0, 0)
        else:
            p.add(n, 3 * k * sin(a), 2 * k * sin(a - 1), 0)


def tail(p, t, T, beats, k=1., up=0.):
    w = 2 * pi * beats / T
    for i, n in enumerate(TAIL):
        a = w * t - .6 * i
        p.add(n, k * 1.5 * sin(2 * a) + up * (1 if i < 2 else 0), 0, k * (3 + 1.6 * i) * sin(a))


def stand(p, off=None, turn=None):
    for s, l in LEG.items():
        limb(p, *l, AT[l[2]] + V((off or {}).get(s, (0, 0, 0))), (turn or {}).get(s, ID), (0, -1, 0), .5)


TI, TAP = 5., 3.70


def idle0(t):
    p = Pose()
    w = 2 * pi * t / TI
    br = sin(2 * w)
    p.add(BODY, 0, 0, 1.0 * sin(w), (.05 * sin(w), 0, -.05 + .018 * br))
    p.add('Chest', -1.0 * br, 0, 1.5 * sin(w - .3), (0, 0, .015 * br))
    look = lambda x: track(x % TI, (0, 0), (.9, 0), (1.45, 28), (1.95, 26), (2.55, -26), (3.05, -24), (3.6, -6), (4.4, 0), (TI, 0))
    yaw = look(t)
    p.add('Head', track(t, (0, 0), (1.5, -3), (2.5, -2), (3.5, 4), (3.8, 6), (4.6, 0), (TI, 0)) + .8 * sin(2 * w - .6), yaw * -.12, yaw)
    p.add('Eyebrows', 0, 0, 0, (0, 0, .022 * (pulse(t, 1.1, 1.5, 1.8, 2.1) + pulse(t, 3.2, 3.5, 3.9, 4.2))))
    stand(p)
    lift = track(t, (0, 0), (3.05, 0), (3.48, .46), (TAP - .06, .34), (TAP, 0), (TAP + .06, .045), (TAP + .13, 0), (TI, 0))
    limb(p, *ARM['R'], AT['Hand_R'] + PLANT + V((0, 0, lift)), ID, ELBOW, .6)
    p.add('UpperArm_L', 2 * sin(2 * w - .7), 0, 0)
    p.add('LowerArm_L', -6 + 3 * sin(2 * w - 1.2), 0, 0)
    p.add('Hand_L', 3 * sin(2 * w - 1.7), 0, 0)
    hair(p, t, TI, 2, 1., 3, (look(t - .22) - yaw) * .35)
    tail(p, t, TI, 2)
    return p


def idle(t):
    p = idle0(t)
    blink(p, 'Eyelids', t, (.55, 1.62, 2.75, 4.5), .10)
    stream(p, BUB, t, TI, lambda q: V((1.9 * sin(9.7 * q), .5 + 1.4 * cos(7.3 * q), 1.5)), (0, 0, 1.0), 2.8, .95, 3, (.15, .15, .2), -.1)
    hide(p, DROP + ['Trident_Impact', 'Thrust_Trail'])
    g = track(t, (TAP - .01, 0), (TAP + .10, .55), (TAP + .30, .95), (TAP + .31, 0)) if t > TAP - .01 else 0
    f = 1 - ease(TAP + .08, TAP + .30, t)
    p['Staff_Ring'] = (V((AT['Trident'].x, AT['Trident'].y, .05)) - AT['Staff_Ring'] if False else V((TRI.x, TRI.y, .05)), ID, V((g, g, g * max(f, .02))))
    return p


TRI = bpy.data.objects['Trident'].matrix_world.translation.copy()
TS = 1.


def step(u):
    """path of a foot in one stride, u 0 to 1: contact in front, push to the back, swing. Gives y, z, pitch"""
    if u < .40:
        q = u / .40
        return -.72 + 1.50 * q, 0., track(q, (0, -8), (.25, 0), (.65, 0), (1, 26))
    q = (u - .40) / .60
    return track(q, (0, .78), (.45, .15), (.85, -.86), (1, -.72)), .78 * sin(pi * min(1, q * 1.04)) ** .9 if q < .96 else 0., track(q, (0, 26), (.3, 58), (.75, 8), (1, -8))


def run0(t):
    p = Pose()
    c = t / TS * 2                                          # two strides per loop
    w = 2 * pi * c
    p.add(BODY, 13, 0, 7 * sin(w), (.05 * sin(w), 0, -.20 + .10 * abs(sin(w + .5)) ** 1.0 if False else -.20 + .06 * (1 + sin(2 * w + .9))))
    p.add('Chest', 3 + 2 * sin(2 * w), 2 * sin(w), -13 * sin(w))
    p.add('Head', -11 - 2 * sin(2 * w - .6), 0, 6 * sin(w))
    for s, l in LEG.items():
        y, z, a = step((c + (0 if s == 'L' else .5)) % 1)
        limb(p, *l, V((AT[l[2]].x * .8, AT[l[2]].y + y, AT[l[2]].z + z)) + V((0, 0, .5 * abs(sin(rad(a))) - .57 * (1 - cos(rad(a))))), rot(a, 0, 0), (0, -1, .1), 1)
    ch, cq = p.world('Chest')
    at = ch + cq @ (AT['Hand_R'] - AT['Chest'] + V((.16, .12 + .30 * sin(w), .10 + .05 * sin(2 * w))))
    limb(p, *ARM['R'], at, rot(52 + 6 * sin(w - .5), 0, 4 * sin(w)), ELBOW, 1)
    p.add('UpperArm_L', 8 - 46 * sin(w) * -1, 0, 0)
    p.add('LowerArm_L', -62 - 16 * sin(w), 0, 0)
    p.add('Hand_L', -4, 0, 0)
    hair(p, t, TS, 2, 1.3, 24)
    tail(p, t, TS, 2, 1.7, 14)
    p.add('Skirt_L', 9 + 5 * sin(2 * w), 0, 0)
    p.add('Skirt_R', 9 + 5 * sin(2 * w), 0, 0)
    p.add('Waist_Ornament', -4 + 8 * sin(2 * w), 5 * sin(w), 0)
    return p


def run(t):
    p = run0(t)
    p.size('Eyelids', 0)
    stream(p, BUB, t, TS, lambda q: V((1.0 * sin(40 * q), .9, 2.8 + 1.4 * cos(31 * q))), (0, 5, .5), .8, 1.0, 5, (.4, .4, .4), -1.0)
    hide(p, DROP + ['Trident_Impact', 'Thrust_Trail', 'Staff_Ring'])
    return p


TA, HIT = .75, .34


def attack0(t):
    p = blend(IDLE, Pose(), 0, MOVES)
    q = lambda *v: track(t, (0, 0), *v, (TA, 0))
    p.add(BODY, q((.12, -5), (HIT, 9), (.45, 8)), 0, q((.12, -16), (HIT, 10), (.45, 9)), (0, q((.12, .30), (HIT, -.85), (.45, -.80)), q((.12, -.10), (HIT, -.20), (.45, -.20))))
    p.add('Chest', q((.12, -4), (HIT, 7), (.45, 6)), 0, q((.12, -24), (HIT, 28), (.45, 26)))
    p.add('Head', q((.12, 5), (HIT, -14), (.45, -12)), 0, q((.12, 34), (HIT, -32), (.45, -30)))
    fl = track(t, (0, 0), (.06, 0), (.26, -.95), (.50, -.95), (.68, 0), (TA, 0))
    fz = .22 * (pulse(t, .06, .14, .17, .26) + pulse(t, .50, .57, .60, .68))
    br = track(t, (0, 0), (.14, 0), (.30, .28), (.50, .28), (.70, 0), (TA, 0))
    a = 24 * pulse(t, .16, .30, .46, .66)
    stand(p, {'L': (-.05 * fl, fl, fz), 'R': (-.17 * br, br, .5 * sin(rad(a)) - .57 * (1 - cos(rad(a))))}, {'R': rot(a, 0, 0)})
    k = track(t, (0, 0), (.12, 78), (.18, 90), (.48, 90), (.68, 0), (TA, 0))
    base = AT['Hand_R'] + PLANT
    o = path(t, (0, (0, 0, 0)), (.12, (.02, .90, .12)), (.17, (.06, .88, .12)), (HIT, (.95, -1.50, .22)), (.44, (.92, -1.42, .22)), (.60, (.20, -.40, .30)), (TA, (0, 0, 0)))
    limb(p, *ARM['R'], base + o, rot(k, 0, 0), ELBOW, .6 + .4 * pulse(t, 0, .08, .60, .74))
    p.add('UpperArm_L', q((.12, -52), (HIT, 48), (.45, 44)), 0, 0)
    p.add('LowerArm_L', q((.12, -48), (HIT, -22), (.45, -26)), 0, 0)
    for c, col in enumerate(HAIR):
        for i, n in enumerate(col):
            p.add(n, track(t - .02 * i - .006 * c, (0, 0), (.12, -5), (.28, 24 - 5 * i), (HIT + .06, 12), (.54, -5), (TA - .08, 0)), 0, 0)
    for n in SIDE:
        p.add(n, q((.12, -8), (.28, 24), (.48, -6)), 0, 0)
    for i, n in enumerate(TAIL):
        p.add(n, q((.12, 4), (HIT, 8 if i < 2 else 2)), 0, track(t - .015 * i, (0, 0), (.12, 9), (.28, -11), (.46, 5), (TA - .09, 0)))
    for n in ('Skirt_L', 'Skirt_R'):
        p.add(n, q((.12, -2), (.30, 12), (.50, 3)), 0, 0)
    p.add('Waist_Ornament', q((.12, 8), (.28, -6), (.44, 10)), 0, 0)
    return p


def tip(t):
    p = attack0(t)
    h, q = p.world('Hand_R')
    return h + q @ (TRI + V((0, 0, 3.26)) - AT['Hand_R'])


def attack(t):
    p = attack0(t)
    p.size('Eyelids', 0)
    hide(p, ['Staff_Ring'])
    at = tip(HIT)
    now = tip(t)
    g = track(t, (HIT - .02, 0), (HIT + .06, .95), (HIT + .17, 1.55), (HIT + .18, 0))
    f = 1 - ease(HIT + .07, HIT + .17, t)
    p['Trident_Impact'] = (at + V((0, -.1, 0)), rot(0, 60 * t, 0), V((g * max(f, .02), g * f, g * max(f, .02))))
    s = track(t, (.18, 0), (.27, 1.2), (HIT, 1.2), (.46, 0)) if t > .18 else 0
    p['Thrust_Trail'] = (V((now.x, now.y + .7, now.z)), ID, V((max(s, 0) ** .3 if s > 0 else 0, s, max(s, 0) ** .3 if s > 0 else 0)))
    burst(p, DROP, t, HIT - .01, at, lambda j, z: (z.uniform(-7, 7), z.uniform(-6, 1), z.uniform(-4, 7)), .34, 1.5, 4, 10, 3)
    burst(p, BUB, t, HIT, at, lambda j, z: (z.uniform(-4, 4), z.uniform(-3, 1), z.uniform(-.5, 4)), .37, 1.2, 6, -3, 2, align=False)
    return p


IDLE = idle(0)
N = 'Arcane_Merman'
result = make_actions('Arcane Merman', [(f'1_{N}_Idle', idle, TI, True), (f'2_{N}_Run', run, TS, True), (f'3_{N}_Attack', attack, TA, False)], MOVES, SCALED)
bpy.data.actions[f'1_{N}_Idle'].pose_markers.new('StaffTap').frame = 1 + round(TAP * FPS)
bpy.data.actions[f'3_{N}_Attack'].pose_markers.new('TridentImpact').frame = 1 + round(HIT * FPS)
FEET = ['Foot_R', 'Foot_L']
result['ground'] = [ground(FEET + ['Trident'], f'1_{N}_Idle', 6), ground(FEET + ['Trident'], f'2_{N}_Run', 2), ground(FEET, f'3_{N}_Attack', 2), ground(['Tail_02', 'Tail_03', 'Tail_04', 'Tail_Fin'], f'1_{N}_Idle', 12), ground(['Trident', 'Tail_03', 'Tail_04', 'Tail_Fin'], f'3_{N}_Attack', 2)]
usar(f'1_{N}_Idle')