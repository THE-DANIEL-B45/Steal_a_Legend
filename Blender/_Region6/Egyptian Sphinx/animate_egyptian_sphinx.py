"""Animations of the Egyptian Sphinx, one Action each, over the rigid pieces of the model (only movement and rotation, no scale).
1_Sphinx_Sleep, 5 s loop: lying as it was modelled, eyes closed. 2_Sphinx_WakeUp, 0.7 s: opens its eyes and gets up; ends standing.
3_Sphinx_Run, 0.6 s loop, in place: gallop. 4_Sphinx_Attack, 0.75 s: slap with the left front paw (marker PawStrike), starts and ends standing.
Distances in pixels of the reference, like the build script. Run inside Blender with the model open. It replaces these four Actions."""
FPS = 60
KIT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\_Kit\animation_kit.py"
exec(open(KIT, encoding="utf-8").read())
exec(open(KIT.replace('animation_kit', 'motion_kit'), encoding="utf-8").read())
K_ = 3.7 / 1305
SIDES = (('Left', 1), ('Right', -1))
LEGS = {(e, s): ('%s_Leg_%s' % (e, s), ('Front_Forearm_' if e == 'Front' else 'Rear_Foot_') + s, '%s_Paw_%s' % (e, s)) for e in ('Front', 'Rear') for s, _ in SIDES}
TAIL = ['Tail_%02d' % i for i in range(1, 6)] + ['Tail_Tuft']
HEAD = ['Human_Pharaoh_Head', 'Nemes_Tail', 'Ceremonial_Beard'] + ['%s_%s' % (n, s) for n in ('Nemes_Lappet', 'Eyelid', 'Eyebrow') for s, _ in SIDES]
MOVES = ['Main_Lion_Torso', 'Chest_And_Shoulders'] + HEAD + [n for l in LEGS.values() for n in l] + TAIL
clear_animations()
joints(*MOVES)
D = lambda x=0, y=0, z=0: V((x * K_, y * K_, z * K_))              # pixels to the scene: side, back, up
P_ = lambda dx, sx, up: D(dx, sx - 760, up)
PAW = {k: AT[l[2]] for k, l in LEGS.items()}
TIP = P_(438, 1085, 24)
REST_TAIL = rest_dirs(TAIL, TIP)


def flow(t, *k):
    """smooth path through (time, value) without stopping at every key. Numbers or vectors"""
    if hasattr(k[0][1], '__len__'):
        return V([flow(t, *[(a, x[i]) for a, x in k]) for i in range(len(k[0][1]))])
    if t <= k[0][0]:
        return k[0][1]
    if t >= k[-1][0]:
        return k[-1][1]
    d = [(y - x) / (b - a) for (a, x), (b, y) in zip(k, k[1:])]
    m = [0] + [0 if p * q <= 0 else 2 * p * q / (p + q) for p, q in zip(d, d[1:])] + [0]
    for i, ((a, x), (b, y)) in enumerate(zip(k, k[1:])):
        if t <= b:
            h = b - a
            u = (t - a) / h
            return (1 + 2 * u) * (1 - u) ** 2 * x + u * (1 - u) ** 2 * h * m[i] + u * u * (3 - 2 * u) * y + u * u * (u - 1) * h * m[i + 1]


# ================================================================ a pose = numbers of the body + four paws + tail
ZERO = dict(pos=(0, 0, 0), turn=(0, 0, 0), chest=(0, 0, 0), head=(0, 0, 0), cloth=0, beard=0, lid=0, brow=0, frown=0)


def core(**c):
    """pos in pixels (side, back, up). turn = whole body, chest = the front half over it. cloth = swing of the ends of the nemes"""
    c = {**ZERO, **c}
    p = Pose()
    p.add('Main_Lion_Torso', *c['turn'], D(*c['pos']))
    p.add('Chest_And_Shoulders', *c['chest'])
    p.add('Human_Pharaoh_Head', *c['head'])
    back_ = rot(*[.92 * x for x in c['head']]).transposed()       # the cloth lies on the chest and does not turn with the head
    for s, m in SIDES:
        p.turn('Nemes_Lappet_' + s, rot(min(0, c['cloth']), 0, 0) @ back_)
        p.add('Eyelid_' + s, -38 * c['lid'], 0, 0, (0, -.045 * c['lid'], 0))
        p.add('Eyebrow_' + s, 0, m * c['frown'], 0, D(0, 0, c['brow']))
    p.turn('Nemes_Tail', rot(max(0, c['cloth']) * .8, 0, 0) @ back_)
    p.add('Ceremonial_Beard', c['beard'])
    return p


def legs(p, paws, hold=0.):
    """paws: {leg: (place of the ankle, turn of the paw)}. hold = 1 keeps the root of the leg where it lies on the ground, whatever the body does"""
    for k, (a, b, e) in LEGS.items():
        to, tw = paws[k]
        par = O[a].parent.name
        pp, pq = p.world(par)
        h = hold[k] if isinstance(hold, dict) else hold
        l = (pq.transposed() @ (AT[a] - pp) - (AT[a] - AT[par])) * h
        p[a] = (l, ID, 1)
        limb(p, a, b, e, to, tw)
    return p


def hold_tail(p):
    pp, pq = p.world('Main_Lion_Torso')
    p['Tail_01'] = (pq.transposed() @ (AT['Tail_01'] - pp) - (AT['Tail_01'] - AT['Main_Lion_Torso']), pq.transposed(), 1)
    return p


def lift_tail(p, dirs):
    """dirs: (yaw, pitch) of each piece; 0, 0 = straight back"""
    aim(p, TAIL, REST_TAIL, [heading(*d) for d in dirs])
    return p


LYING = {k: (v, ID) for k, v in PAW.items()}
OFF = {'Front': D(0, -150, -40), 'Rear': D(0, -130, -40)}           # from the ankle to the tip of the toes, on the ground


def paw(k, y, z=0, pitch=0, dx=0):
    """ankle and turn of a paw whose toes are at height z; pitch lifts the heel and keeps the toes there"""
    r = rot(pitch)
    toe = V((PAW[k].x + dx * K_, 0, 0)) + D(0, y - 760, z + 40) + OFF[k[0]]
    return toe - r @ OFF[k[0]], r


# ================================================================ standing
UP, FWD, TILT = 270, -60, -3.5                                  # TILT: the chest stands higher than the back
HANG = [(0, -38), (0, -62), (3, -52), (8, -14), (12, 22), (14, 40)]
FEET = {'Front': 590, 'Rear': 1238}
STANDING = {k: paw(k, FEET[k[0]] + (14 if k[1] == 'Left' else -14)) for k in LEGS}


def stand():
    return lift_tail(legs(core(pos=(0, FWD, UP), turn=(TILT, 0, 0), head=(-TILT, 0, 0)), STANDING), HANG)


# ================================================================ 1: asleep, lying as modelled
TS = 5.


def breath(t):
    """two breaths per loop: in a little faster than out"""
    x = (2 * t / TS) % 1
    return ease(0, .42, x) if x < .42 else 1 - ease(.46, .97, x)


def sleep_body(t):
    t %= TS
    b, l = breath(t), breath((t - .16) % TS)
    nod = 5 * ease(2.7, 4.2, t) - 7 * ease(4.2, 4.42, t) + 2 * ease(4.5, 4.95, t)      # the head falls slowly, comes back at once
    return dict(pos=(0, 0, -7 + 10 * b), turn=(-.4 * b, 0, 0), chest=(1.6 - 2.2 * b, 0, 0), head=(9.5 - 2.4 * l + nod, 4 + .3 * nod, 0), beard=.25 * nod, lid=1, brow=-2 + 1.5 * b, frown=3)


def sleeping(t):
    t %= TS
    p = hold_tail(legs(core(**sleep_body(t)), LYING, 1))
    w = pulse(t, 1.2, 1.5, 1.6, 2.1) + .7 * pulse(t, 3.3, 3.55, 3.6, 4.0)               # the tail sweeps the ground
    p.add('Tail_04', 0, 0, 4 * w)
    p.add('Tail_05', 0, 0, 7 * w)
    p.add('Tail_Tuft', 0, 0, 12 * w)
    return p


# ================================================================ 2: opens its eyes and gets up at once
TW = .70


def wake(t):
    s = sleep_body(0)
    c = dict(pos=flow(t, (0, s['pos']), (.08, (0, 14, -16)), (.36, (0, FWD - 14, UP + 8)), (.50, (0, FWD + 2, UP - 16)), (.64, (0, FWD, UP)), (TW, (0, FWD, UP))),
             turn=flow(t, (0, s['turn']), (.07, (1, 0, 0)), (.22, (-12, 0, 0)), (.42, (0, 0, 0)), (.58, (TILT, 0, 0)), (TW, (TILT, 0, 0))),
             chest=flow(t, (0, s['chest']), (.07, (3, 0, 0)), (.24, (-6, 0, 0)), (.44, (3, 0, 0)), (.62, (0, 0, 0)), (TW, (0, 0, 0))),
             head=flow(t, (0, s['head']), (.05, s['head']), (.17, (-6, -2, 0)), (.32, (7, 0, 0)), (.48, (0, 0, 0)), (.64, (-TILT, 0, 0)), (TW, (-TILT, 0, 0))),
             cloth=flow(t, (0, 0), (.20, -3), (.34, -11), (.48, 5), (.60, -2), (TW, 0)), beard=flow(t, (0, 0), (.2, 5), (.36, -8), (.5, 4), (TW, 0)),
             lid=flow(t, (0, 1), (.03, 1), (.09, 0), (TW, 0)), brow=flow(t, (0, s['brow']), (.10, 7), (.34, 5), (.55, 0), (TW, 0)), frown=flow(t, (0, s['frown']), (.12, 6), (.5, 0), (TW, 0)))
    paws = {}
    for k in LEGS:
        a = {('Front', 'Left'): .10, ('Front', 'Right'): .17, ('Rear', 'Left'): .24, ('Rear', 'Right'): .30}[k]
        q = max(0, min(1, (t - a) / .19))
        y0, y1 = PAW[k].y / K_ + 760, STANDING[k][0].y / K_ + 760
        paws[k] = paw(k, y0 + (y1 - y0) * ease(0, 1, q), (85 if k[0] == 'Front' else 55) * sin(pi * q) ** 1.2, 28 * sin(pi * q))
    p = legs(core(**c), paws, {k: 1 - ease(.04, .20 if k[0] == 'Front' else .26, t) for k in LEGS})
    low, high = Pose(p), Pose(p)
    hold_tail(low)
    lift_tail(high, HANG)
    for i, n in enumerate(TAIL):
        k = ease(.10 + .02 * i, .48 + .03 * i, t)
        a, b = low.get(n, (V(), ID, 1)), high[n]
        p[n] = (a[0] * (1 - ease(.04, .26, t)), a[1].to_quaternion().slerp(b[1].to_quaternion(), k).to_matrix(), 1)
    return p


# ================================================================ 3: gallop. Hind paws, front paws, then a moment in the air
TR, DUTY, STR = .60, .30, 430
STEP = {('Rear', 'Right'): 0., ('Rear', 'Left'): .08, ('Front', 'Right'): .44, ('Front', 'Left'): .53}
MID = {'Front': 580, 'Rear': 1236}


def gallop(k, u):
    u = (u - STEP[k]) % 1
    fr = k[0] == 'Front'
    if u < DUTY:                                                   # holds the ground, which goes backwards
        q = u / DUTY
        return paw(k, MID[k[0]] - STR / 2 + STR * q, 0, 26 * ease(.62, 1, q))
    q = (u - DUTY) / (1 - DUTY)
    v, h = STR * (1 - DUTY) / DUTY * .8, STR / 2
    y = (2 * q ** 3 - 3 * q * q + 1) * h + (q ** 3 - 2 * q * q + q) * v - (3 * q * q - 2 * q ** 3) * h + (q ** 3 - q * q) * v
    return paw(k, MID[k[0]] + y, (165 if fr else 130) * sin(pi * q ** .85) ** 1.25, flow(q, (0, 26), (.30, 72 if fr else 58), (.72, 14), (.9, -6), (1, 0)))


def running(t):
    u = (t / TR) % 1
    c = lambda at, n=1: cos(2 * pi * n * (u - at))                 # 1 at that moment of the stride
    pitch, bend_ = -6.5 * c(.34), 7 * c(.93)                       # front up after the hind paws push; back rounded while the paws gather
    p = core(pos=(0, FWD + 10 * c(.5), 224 - 17 * c(.19, 2) + 8 * c(.95)), turn=(pitch - .45 * bend_, 1.2 * c(.1), 1.5 * c(.05)), chest=(bend_, 0, -1.5 * c(.05)),
             head=(5 - .85 * (pitch + .55 * bend_) + 1.5 * c(.75), 0, 0), cloth=4 + 9 * c(.55), beard=-5 + 6 * c(.6), brow=-3, frown=-5)
    p['Nemes_Tail'] = (V(), rot(-14 - 9 * c(.7)), 1)               # flies behind
    for s, _ in SIDES:
        p['Nemes_Lappet_' + s] = (V(), rot(-5 - 5 * c(.62)) @ rot(-.92 * (5 - .85 * (pitch + .55 * bend_))), 1)
    legs(p, {k: gallop(k, u) for k in LEGS})
    return lift_tail(p, [(6 * sin(2 * pi * u - .7 * i), (-22, -20, -8, 4, 12, 16)[i] + (7 + 3 * i) * cos(2 * pi * (u - .30) - .75 * i)) for i in range(6)])


# ================================================================ 4: slap with the left front paw
TA, WIND, HIT = .75, .27, .37
F_ = ('Front', 'Left')


def attack(t):
    if t <= 1e-6 or t >= TA - 1e-6:
        return stand()
    z, tz, hz = (0, 0, 0), (TILT, 0, 0), (-TILT, 0, 0)
    c = dict(pos=flow(t, (0, (0, FWD, UP)), (WIND, (-30, FWD + 62, UP - 34)), (HIT, (-8, FWD - 74, UP - 26)), (.46, (0, FWD - 66, UP - 34)), (TA, (0, FWD, UP))),
             turn=flow(t, (0, tz), (WIND, (-10, 0, 5)), (HIT, (2, 0, -6)), (.46, (3, 0, -7)), (TA, tz)),
             chest=flow(t, (0, z), (WIND, (-9, -5, 9)), (HIT, (6, 3, -11)), (.46, (7, 3, -12)), (TA, z)),
             head=flow(t, (0, hz), (WIND, (13, 0, -10)), (HIT, (-3, 0, 12)), (.46, (-4, 0, 13)), (TA, hz)),
             cloth=flow(t, (0, 0), (WIND, -5), (HIT, -13), (.50, 5), (.62, -2), (TA, 0)), beard=flow(t, (0, 0), (WIND, 5), (HIT + .02, -10), (.52, 5), (TA, 0)),
             brow=flow(t, (0, 0), (.1, -4), (.5, -4), (TA, 0)), frown=flow(t, (0, 0), (.1, -7), (.5, -7), (TA, 0)))
    p = core(**c)
    paws = dict(STANDING)
    a = STANDING[F_][0]
    at = flow(t, (0, a), (.08, a + D(16, -20, 90)), (WIND, P_(395, 300, 830)), (HIT, P_(70, -50, 470)), (.44, P_(-70, 60, 250)), (.52, P_(20, 250, 150)), (.63, a + D(0, -40, 60)), (.71, a), (TA, a))
    r = flow(t, (0, z), (.10, (35, 0, 0)), (WIND, (-52, 0, 20)), (HIT, (14, 30, -30)), (.44, (52, 24, -34)), (.54, (45, 6, -10)), (.66, (12, 0, 0)), (.71, z), (TA, z))
    paws[F_] = (at, rot(*r))
    legs(p, paws)
    w = flow(t, (0, 0), (WIND, 1), (HIT + .03, -1.2), (.56, .4), (TA, 0))
    return lift_tail(p, [(y + 9 * w * (i + 1) / 3, q + 9 * abs(w)) for i, (y, q) in enumerate(HANG)])


CLIPS = [('1_Sphinx_Sleep', sleeping, TS, True), ('2_Sphinx_WakeUp', wake, TW, False), ('3_Sphinx_Run', running, TR, True), ('4_Sphinx_Attack', attack, TA, False)]
if globals().get('BAKE', True):
    result = make_actions('Egyptian Sphinx', CLIPS, MOVES, [])
    for n, k, t in (('4_Sphinx_Attack', 'PawStrike', HIT), ('2_Sphinx_WakeUp', 'EyesOpen', .09)):
        bpy.data.actions[n].pose_markers.new(k).frame = 1 + round(t * FPS)