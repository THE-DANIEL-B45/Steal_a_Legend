"""Animations of Ammit. 1_Ammit_Idle, 5 s loop: looks to both sides, then at the palm of the right hand. 2_Ammit_Walk, 1.2 s loop.
3_Ammit_Attack, 0.75 s: golden magic bursts in front of the right palm (marker MagicBurst)."""
FPS = 60
KIT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\_Kit\animation_kit.py"
exec(open(KIT, encoding="utf-8").read())
exec(open(KIT.replace('animation_kit', 'motion_kit'), encoding="utf-8").read())
BODY, SIDES = 'Anim_Corpo', (('R', -1), ('L', 1))
ARM = {s: [f'{n}_{s}' for n in ('UpperArm', 'LowerArm', 'Hand')] for s, _ in SIDES}
LEG = {s: [f'{n}_{s}' for n in ('UpperLeg', 'LowerLeg', 'Foot')] for s, _ in SIDES}
TAIL = ['Tail_Base', 'Tail_01', 'Tail_02', 'Tail_03', 'Tail_Tip']
MANE = ['Mane_Top', 'Mane_Left', 'Mane_Right', 'Mane_Back', 'Mane_Beard']
GOLD = [f'Gold_Particle_{i:02}' for i in range(1, 15)]
MOVES = [BODY, 'Hips', 'Chest', 'Head', 'Jaw_Lower', 'Egyptian_Collar', 'Scarab_Jewel'] + sum(ARM.values(), []) + sum(LEG.values(), []) + TAIL + MANE + ['Bracelet_R', 'Bracelet_L']
SCALED = ['Eyelids', 'Magic_Burst', 'Magic_Ring'] + GOLD
clear_animations()
joints(*(MOVES + SCALED))
REST = {s: rest_dirs(ARM[s][:2], AT[ARM[s][2]]) for s, _ in SIDES}


def arm(p, s, k, up, lo, hand=(0, 0, 0)):
    """takes an arm from where it is to a pose, by k"""
    z = Pose()
    point_to(z, ARM[s][:2], REST[s], (up, lo))
    z[ARM[s][2]] = (V(), rot(*hand), 1)
    for n in ARM[s]:
        a = p.get(n, (V(), ID, 1))
        p[n] = (a[0], a[1].to_quaternion().slerp(z[n][1].to_quaternion(), k).to_matrix(), 1)


def stand(p, off=None, turn=None):
    for s, l in LEG.items():
        limb(p, *l, AT[l[2]] + V((off or {}).get(s, (0, 0, 0))), (turn or {}).get(s, ID), (0, -1, 0), .6)


def mane(p, t, T, beats, k=1., lag=0., back=0.):
    w = 2 * pi * beats / T
    for i, n in enumerate(MANE):
        a = w * t - .7 * i
        if n == 'Mane_Beard':
            p.add(n, k * 2.2 * sin(a) + back * .5, 0, lag * .8)
        else:
            p.add(n, k * 1.8 * sin(a) + back, k * 1.5 * sin(a - 1), lag)


def tail(p, t, T, beats, k=1.):
    w = 2 * pi * beats / T
    for i, n in enumerate(TAIL):
        p.add(n, k * 1.0 * sin(2 * w * t - .5 * i), 0, k * (3.5 + 2.2 * i) * sin(w * t - .65 * i))


TI = 5.


def idle0(t):
    p = Pose()
    w = 2 * pi * t / TI
    br = sin(3 * w)
    shift = track(t, (0, 0), (2.9, 0), (3.3, 1), (3.75, -1), (4.3, 0), (TI, 0))
    p.add(BODY, 0, 1.6 * shift, 0, (.09 * shift, 0, -.03 + .018 * br - .02 * abs(shift)))
    p.add('Chest', -1.2 * br, -1.2 * shift, 1.2 * sin(w), (0, 0, .015 * br))
    see = pulse(t, 1.95, 2.35, 2.9, 3.35)
    look = lambda x: track(x % TI, (0, 0), (.15, 0), (.65, 24), (.95, 24), (1.5, -26), (1.9, -26), (2.4, -22), (2.9, -20), (3.6, 0), (TI, 0))
    yaw = look(t)
    p.add('Head', 1.2 * sin(3 * w - .5) + 12 * see, track(t, (0, 0), (1.1, 0), (1.55, 9), (1.95, 8), (2.4, -5), (3.0, -4), (3.6, 0), (TI, 0)), yaw)
    p.add('Jaw_Lower', -5 + 2 * sin(3 * w - .8) + 4 * see)
    stand(p)
    for s, d in SIDES:
        a = 3 * w - (.6 if d > 0 else 0)
        p.add(ARM[s][0], 2 * sin(a), -d * (1.5 + 1.2 * sin(a - .4)), 0)
        p.add(ARM[s][1], -5 + 2.5 * sin(a - .8), 0, 0)
        p.add(ARM[s][2], 3 * sin(a - 1.4), 0, 0)
    arm(p, 'R', see, (-.50, -.62, -.62), (.42, -.72, .58), (-14 + 6 * sin(4 * w), 0, 38))
    mane(p, t, TI, 3, 1, (look(t - .15) - yaw) * .3)
    tail(p, t, TI, 2)
    p.add('Scarab_Jewel', 2 * sin(3 * w - 1), 1.5 * sin(2 * w), 0)
    p.add('Egyptian_Collar', -.8 * br, 0, 0)
    return p


def idle(t):
    p = idle0(t)
    blink(p, 'Eyelids', t, (.4, 2.25, 4.45), .11)
    stream(p, GOLD, t, TI, lambda q: V((2.1 * sin(9.7 * q), -.2 + 1.5 * cos(7.3 * q), 1.4 + .8 * sin(5 * q))), (0, 0, .55), 2.6, .8, 3, (.12, .12, .15), -.02, spin=60)
    hide(p, ['Magic_Burst', 'Magic_Ring'])
    return p


TS = 1.2


def step(u):
    """a foot in one stride: contact, push to the back, swing. Gives y, z, pitch"""
    if u < .54:
        q = u / .54
        return -.40 + .80 * q, 0., track(q, (0, -10), (.2, 0), (.75, 0), (1, 20))
    q = (u - .54) / .46
    return track(q, (0, .40), (.5, -.05), (.9, -.44), (1, -.40)), .34 * sin(pi * q), track(q, (0, 20), (.35, 24), (.8, -10), (1, -10))


def walk0(t):
    p = Pose()
    c = t / TS
    w = 2 * pi * c
    # the left foot lands at 0 and the right one half a loop later
    p.add(BODY, 3, 3.2 * sin(w + .3), 5 * cos(w), (.10 * sin(w + .3), 0, -.10 + .055 * sin(2 * w - .6)))
    p.add('Chest', 1.5 * sin(2 * w), -2.2 * sin(w + .3), -9 * cos(w))
    p.add('Head', -3 + 1.5 * sin(2 * w - .6), -1.5 * sin(w), 4 * cos(w - .2))
    p.add('Jaw_Lower', -5 + 2.5 * sin(2 * w))
    for s, l in LEG.items():
        y, z, a = step((c + (0 if s == 'L' else .5)) % 1)
        up = max(.88 * sin(rad(a)), -.36 * sin(rad(a))) - .34 * (1 - cos(rad(a)))
        limb(p, *l, AT[l[2]] + V((0, y, z + up)), rot(a, 0, 0), (0, -1, 0), .8)
    for s, d in SIDES:
        g = d * cos(w)
        p.add(ARM[s][0], 4 + 30 * g, -d * 4, 0)
        p.add(ARM[s][1], -18 + 9 * g, 0, 0)
        p.add(ARM[s][2], 7 * sin(w * 1 + (0 if d > 0 else pi) - .6), 0, 0)
    mane(p, t, TS, 2, 1.3, 0, 3)
    w1 = w
    for i, n in enumerate(TAIL):
        p.add(n, 2 + 1.5 * sin(2 * w - .5 * i), 0, -(5 + 2.6 * i) * cos(w1 - .5 - .6 * i))
    p.add('Scarab_Jewel', 5 * sin(2 * w - 1), 3 * sin(w), 0)
    p.add('Egyptian_Collar', 1.2 * sin(2 * w - .5), 0, 0)
    return p


def walk(t):
    p = walk0(t)
    blink(p, 'Eyelids', t, (.7,), .11)
    stream(p, GOLD, t, TS, lambda q: V((1.6 * sin(40 * q), 1.0, 1.0 + 1.6 * abs(cos(31 * q)))), (0, 1.6, .3), .8, .75, 5, (.3, .3, .2), 0, spin=90)
    hide(p, ['Magic_Burst', 'Magic_Ring'])
    return p


TA, HIT = .75, .30


def attack0(t):
    p = blend(IDLE, Pose(), 0, MOVES)
    q = lambda *v: track(t, (0, 0), *v, (TA, 0))
    p.add(BODY, q((.12, -7), (HIT, 6), (.45, 5)), 0, q((.12, -8), (HIT, 9), (.45, 8)), (0, q((.12, .22), (HIT, -.36), (.45, -.32)), q((.12, -.17), (HIT, -.10), (.45, -.09))))
    p.add('Chest', q((.12, -5), (HIT, 5), (.45, 4)), 0, q((.12, -18), (HIT, 20), (.45, 18)))
    p.add('Head', q((.12, 5), (HIT, -9), (.45, -7)), 0, q((.12, 24), (HIT, -26), (.45, -23)))
    p.add('Jaw_Lower', q((.12, -4), (HIT, 15), (.45, 12)))
    fy = track(t, (0, 0), (.08, 0), (.25, -.42), (.52, -.42), (.68, 0), (TA, 0))
    fz = .16 * (pulse(t, .08, .15, .18, .26) + pulse(t, .52, .58, .62, .69))
    stand(p, {'R': (0, fy, fz)})
    arm(p, 'R', pulse(t, 0, .11, .13, .24), (-.80, .20, .05), (-.30, -.55, .78), (-10, 0, 0))
    arm(p, 'R', pulse(t, .13, HIT - .02, .46, .72), (-.10, -1, .04), (.12, -1, .06), (-78, 0, 0))
    arm(p, 'L', pulse(t, .02, .16, .42, .72), (.80, .55, -.35), (.55, -.25, -.80), (12, 0, 0))
    k = lambda d: track(t - d, (0, 0), (.12, -6), (.28, 12), (.44, 3), (.56, -3), (TA - .08, 0))
    for i, n in enumerate(MANE):
        p.add(n, k(.01 * i), 0, 0)
    for i, n in enumerate(TAIL):
        p.add(n, q((.12, 3), (HIT, 5), (.5, 1)), 0, track(t - .015 * i, (0, 0), (.12, 10), (.28, -12), (.46, 5), (TA - .09, 0)))
    p.add('Scarab_Jewel', q((.14, -6), (.30, 12), (.48, -4)), 0, 0)
    return p


def palm(t):
    return attack0(t).point('Hand_R', AT['Hand_R'] + V((0, -.12, -.30)))


def attack(t):
    p = attack0(t)
    p.size('Eyelids', 0)
    now, at = palm(t), palm(HIT) + V((0, -.75, 0))
    g = track(t, (HIT - .02, 0), (HIT + .04, 1.0), (HIT + .10, 1.15), (HIT + .17, 0)) if t < HIT + .17 else 0
    p['Magic_Burst'] = (at, rot(0, 90 * t, 0), V((g, g, g)))
    r = track(t, (HIT - .01, 0), (HIT + .09, .95), (HIT + .22, 1.35), (HIT + .23, 0)) if HIT - .01 < t < HIT + .23 else 0
    f = 1 - ease(HIT + .10, HIT + .22, t)
    p['Magic_Ring'] = (at + V((0, -.05, 0)), rot(0, -160 * t, 0), V((r, r * max(f, .02), r)))
    if t < HIT - .02:                                       # sparks gather in the palm
        z = random.Random(3)
        for j, n in enumerate(GOLD):
            d = V((z.uniform(-1, 1), z.uniform(-1, 1), z.uniform(-1, 1))).normalized()
            t0 = z.uniform(0, .08)
            q = ease(t0, t0 + .20, t)
            s = pulse(t, t0, t0 + .06, t0 + .16, t0 + .22)
            p[n] = (now + d * 1.1 * (1 - q) - AT[n], rot(0, 300 * t, 0), s * .9)
    else:
        burst(p, GOLD, t, HIT - .02, at, lambda j, z: (z.uniform(-7, 7), z.uniform(-5, 1), z.uniform(-5, 7)), .40, 1.7, 4, 3, 3.5, align=False)
    return p


IDLE = idle(0)
result = make_actions('Ammit', [('1_Ammit_Idle', idle, TI, True), ('2_Ammit_Walk', walk, TS, True), ('3_Ammit_Attack', attack, TA, False)], MOVES, SCALED)
bpy.data.actions['3_Ammit_Attack'].pose_markers.new('MagicBurst').frame = 1 + round(HIT * FPS)
FEET = ['Foot_R', 'Foot_L']
result['ground'] = [ground(FEET, '1_Ammit_Idle', 6), ground(FEET, '2_Ammit_Walk', 1), ground(FEET, '3_Ammit_Attack', 2), ground(TAIL, '2_Ammit_Walk', 3), ground(TAIL, '3_Ammit_Attack', 2)]
usar('1_Ammit_Idle')