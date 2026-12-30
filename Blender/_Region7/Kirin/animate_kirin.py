"""Animations of the Kirin. 1_Kirin_Idle, 3 s loop: stands still while mane, whiskers, tail and small flames float.
2_Kirin_Run, 0.9 s loop: gallop on four legs, the flames trailing. 3_Kirin_Attack, 0.25 s (the time asked for): opens the mouth and
breathes one short burst of fire (marker KirinFireBreath)."""
FPS = 60
KIT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\_Kit\animation_kit.py"
exec(open(KIT, encoding="utf-8").read())
exec(open(KIT.replace('animation_kit', 'motion_kit'), encoding="utf-8").read())
names = lambda *b: sorted(o.name for o in bpy.data.objects if o.name.startswith(b))
BODY, SIDES = 'Anim_Corpo', (('R', -1), ('L', 1))
LEG = {(p, s): [f'{p}{j}_{s}' for j in ('UpperLeg', 'LowerLeg', 'Hoof')] for p in ('Front', 'Hind') for s, _ in SIDES}
TAIL = ['Tail_Base', 'Tail_Mid', 'Tail_End', 'Tail_Tip']
WHISK = {s: [f'Whisker_{s}_01', f'Whisker_{s}_02'] for s, _ in SIDES}
MANE = ['Mane_Front', 'Mane_Left', 'Mane_Right', 'Mane_Back_01', 'Mane_Back_02', 'Mane_Back_03', 'Mane_Tip_01', 'Mane_Tip_02']
RIB, FIN, CURL = names('Flame_Ribbon_'), names('Spine_Flames_'), names('FrontLegFlame_', 'HindLegFlame_')
WISP, EMBER = names('Flame_Wisp_'), names('Ember_')
MOVES = [BODY, 'Pelvis', 'Chest', 'Neck_01', 'Neck_02', 'Head', 'Jaw', 'Ear_R', 'Ear_L'] + sum(LEG.values(), []) + TAIL + sum(WHISK.values(), []) + MANE + RIB + FIN + CURL
FX = WISP + EMBER + ['Fire_Core', 'Fire_Outer']
SCALED = ['Eyelids'] + FX
clear_animations()
joints(*(MOVES + SCALED))
K = .0125
P = lambda dx, sx, gy: V((dx * K, (sx - 850) * K, (654 - gy) * K))


def plant(p, move):
    """move(pair, side number) -> (offset of the hoof, pitch in degrees; positive points the toe down)"""
    for (pr, s), c in LEG.items():
        o, a = move(pr, 1 if s == 'L' else -1)
        limb(p, *c, AT[c[2]] + V(o), rot(a, 0, 0))


def float_(p, w, n, a, back=0., lag=0.):
    """mane, whiskers, tail tips and flames in the wind. w: phase, n: waves per loop, a: how much, back: how far the wind bends them backwards"""
    for i, m in enumerate(MANE):
        k = 1 if m.endswith(('Left', '01')) and 'Back' not in m else -1 if m.endswith(('Right', 'Tip_02')) else 0
        q = n * w - .55 * i - lag
        p.add(m, a * (1.6 * sin(q) + .7 * sin(2 * n * w - i)) - back * (.5 if m == 'Mane_Front' else .25), 0, a * (1.5 * sin(q - .8 + k) + 1.2 * k * sin(n * w - 1.1)))
    for s, k in SIDES:
        q = n * w - .9 * (k > 0) - lag
        x, y = WHISK[s]
        p.add(x, a * 2.0 * sin(q) - back * .15, 0, k * (a * 2.4 * sin(q - .6) - back * .9))
        p.add(y, a * 3.4 * sin(q - 1.1) - back * .3, 0, k * (a * 4.0 * sin(q - 1.6) - back * 1.1))
    for i, r in enumerate(RIB):
        p.add(r, a * 1.7 * sin(n * w - .4 - i) - back * .35, 0, a * 1.8 * sin(n * w - 1.3 + 1.7 * i))
    for i, r in enumerate(CURL):
        p.add(r, a * 1.6 * sin(n * w - i) - back * .3, 0, a * 1.4 * sin(n * w - 1 - 1.4 * i))


PLACES = (('Head', (0, 800, 205)), ('Chest', (62, 850, 372)), ('Pelvis', (10, 900, 366)), ('Tail_Tip', (0, 1050, 400)), ('Head', (-40, 850, 250)), ('Chest', (-62, 850, 372)), ('Pelvis', (-10, 960, 376)), ('Tail_Tip', (6, 1080, 440)))


def wisps(p, t, T, pose, wind, life, size, per):
    """small ribbons of flame that leave the mane, the shoulders, the back and the tail, swing sideways and fade"""
    for j, n in enumerate(WISP):
        bone, at = PLACES[j % 8]
        z = random.Random(j)
        L = T / per
        t0 = (j * 7 % 16) / 16 * L
        dt = (t - t0) % L
        if dt > life:
            p[n] = (V(), ID, 0)
            continue
        src = pose((t - dt) % T).point(bone, P(*at))
        f, ph = z.uniform(4.0, 5.5) * (1 + wind * .12), z.uniform(0, 6.3)
        go = lambda d: V((.24 * (sin(f * d + ph) - sin(ph)) + .10 * d * (1 if at[0] > 0 else -1 if at[0] < 0 else 0), (.5 + wind) * d, (.55 + .1 * wind) * d + .07 * sin(f * .8 * d)))
        v = go(dt + .02) - go(dt - .02)
        q = dt / life
        s = size * z.uniform(.8, 1.2) * ease(0, .25, q) * (1 - ease(.5, 1, q))
        p[n] = (src + go(dt) - AT[n], V((0, 1, 0)).rotation_difference(-v).to_matrix() @ rot(0, 60 * sin(f * dt), 0), V((s, s * (.8 + .7 * q), s)) if s > .01 else 0)


TI = 3.
WI = 2 * pi / TI


def idle0(t):
    p = Pose()
    b, w = sin(2 * WI * t), WI * t
    p.add(BODY, .35 * b, .5 * sin(w), 0, (.028 * sin(w), .012 * sin(w), -.030 + .022 * b))
    p.add('Chest', .8 * b)
    p.add('Neck_01', -.9 * b + 1.2 * sin(w), 0, 2.5 * sin(w - .4))
    p.add('Neck_02', .8 * sin(2 * w - .5), 0, 3.0 * sin(w - .7))
    p.add('Head', 1.6 * sin(2 * w - 1.0) + 1.2 * sin(w + .6), 1.5 * sin(w - 1), 4.0 * sin(w - 1.0))
    p.add('Jaw', .6 * b)
    for s, k in SIDES:
        f = pulse(t, *((.9, 1.0, 1.06, 1.22) if k > 0 else (2.2, 2.3, 2.36, 2.52)))
        p.add('Ear_' + s, 8 * f, 0, k * (-16 * f + 2 * sin(w + k)))
    float_(p, w, 2, 1.8)
    wave(p, TAIL, t / TI, 5.5, 1, .7, 'z', 0., .32)
    wave(p, TAIL, t / TI, 2.2, 2, .8, 'x', 1.0, .30)
    plant(p, lambda pr, k: ((0, 0, 0), 0))
    return p


def idle(t):
    p = idle0(t)
    blink(p, 'Eyelids', t, (.55, 2.05), .10)
    hide(p, EMBER + ['Fire_Core', 'Fire_Outer'])
    wisps(p, t, TI, idle0, 0, 1.25, 1.0, 2)
    return p


TF = .9
STAND, REACH = .27, .70
PHASE = {('Hind', -1): 0., ('Hind', 1): .11, ('Front', -1): .40, ('Front', 1): .53}


def stride(u):
    """hoof along its cycle: on the ground from 0 to STAND, moving back at the speed of the ground"""
    u %= 1
    if u < STAND:
        q = u / STAND
        return V((0, -REACH + 2 * REACH * q, 0)), 12 * ease(.75, 1, q)
    q = (u - STAND) / (1 - STAND)
    v = 2 * REACH * (1 - STAND) / STAND
    h = lambda a, b, c, d: (2 * q ** 3 - 3 * q * q + 1) * a + (q ** 3 - 2 * q * q + q) * c + (3 * q * q - 2 * q ** 3) * b + (q ** 3 - q * q) * d
    return V((0, h(REACH, -REACH, v * .5, v * .28), .95 * sin(pi * q) ** 1.25 * (1.12 - .25 * q))), 12 * (1 - ease(0, .2, q)) + 72 * sin(pi * q) * (1 - .6 * q) - 10 * ease(.7, .9, q) * (1 - ease(.9, 1, q))


def run0(t):
    p = Pose()
    b = 2 * pi * t / TF
    p.add(BODY, 4.2 * sin(b + .4), 0, 0, (0, 0, .03 + .13 * sin(b - .7 + pi)))
    p.add('Chest', -4.0 * sin(b + .1))
    p.add('Neck_01', 9 - 3.0 * sin(b - .1))
    p.add('Neck_02', 6 + 2.0 * sin(b - .3))
    p.add('Head', -10 + 2.6 * sin(b - .4))
    for s, k in SIDES:
        p.add('Ear_' + s, -4 + 4 * sin(b - 1), 0, k * 14)
    float_(p, b, 1, 2.6, 16, .6)
    p.add('Tail_Base', 24)
    p.add('Tail_Mid', 14)
    wave(p, TAIL, t / TF, 6.0, 1, .8, 'x', .4, .28)
    wave(p, TAIL, t / TF, 4.0, 1, .9, 'z', 1.4, .30)
    for i, n in enumerate(FIN):
        p.add(n, 1.2 * sin(b - 1 - i))
    plant(p, lambda pr, k: stride(t / TF - PHASE[pr, k]))
    return p


def run(t):
    p = run0(t)
    p.size('Eyelids', 0)
    hide(p, EMBER + ['Fire_Core', 'Fire_Outer'])
    wisps(p, t, TF, run0, 3.6, .52, 1.25, 1)
    return p


TA, HIT = .25, .05
MOUTH = P(0, 690, 306)                                       # FireBreathOrigin, just in front of the lips


def attack0(t):
    p = idle0(0)
    q = lambda *v: track(t, (0, 0), *v, (TA, 0))
    o = q((.055, 1), (.165, .92))
    p.add('Jaw', 34 * o)
    p.add(BODY, 0, 0, 0, (0, q((.06, -.05), (.10, .03), (.17, .02)), q((.06, -.03), (.17, -.02))))
    p.add('Neck_01', q((.05, 5), (.10, 2), (.17, 3)))
    p.add('Neck_02', q((.05, 5), (.10, 2), (.17, 3)))
    p.add('Head', q((.05, -7), (.10, -11), (.17, -9)))
    for s, k in SIDES:
        p.add('Ear_' + s, 0, 0, k * 14 * o)
        p.add(WHISK[s][0], -6 * o, 0, -k * 10 * o)
        p.add(WHISK[s][1], q((.07, -4), (.13, -12), (.20, -4)), 0, -k * 8 * o)
    for i, m in enumerate(MANE):
        p.add(m, q((.06, 3), (.12, -5), (.19, -2)))
    p.add('Tail_Base', q((.07, 4), (.16, -2)))
    p.add('Tail_Tip', q((.10, 6), (.18, -2)))
    plant(p, lambda pr, k: ((0, 0, 0), 0))
    return p


def attack(t):
    p = attack0(t)
    p.size('Eyelids', 0)
    hide(p, WISP)
    m = p.point('Head', MOUTH)
    g = ease(HIT - .012, HIT + .045, t)
    out = 1 - ease(.165, .235, t)
    drift = V((0, -2.2 * max(0, t - .15), 0))
    aim = rot(-3, 0, 0)
    a, b = g * (1 + .10 * sin(t * 190)) * out ** .7, g * (1 - .08 * sin(t * 190)) * out ** .8
    p['Fire_Core'] = (m + drift - AT['Fire_Core'], aim, V((a, max(.01, g * (.6 + .4 * out)), a)) if a > .01 else 0)
    p['Fire_Outer'] = (m + drift - AT['Fire_Outer'], aim @ rot(0, 260 * t, 0), V((b, max(.01, g * (.7 + .3 * out)), b)) if b > .01 else 0)
    burst(p, EMBER, t, HIT, m, lambda j, z: (z.uniform(-3, 3), z.uniform(-26, -13), z.uniform(-1.5, 4)), .17, 1.3, 4, 3, 3)
    return p


N = 16 / 60                                                  # frames 1 to 16: 15 steps of 1/60 = 0.25 s
result = make_actions('Kirin', [('1_Kirin_Idle', idle, TI, True), ('2_Kirin_Run', run, TF, True), ('3_Kirin_Attack', lambda t: attack(t * TA / N), N, False)], MOVES, SCALED)
bpy.data.actions['3_Kirin_Attack'].pose_markers.new('KirinFireBreath').frame = 1 + round(HIT * FPS)
HOOVES = [c[2] for c in LEG.values()]
result['ground'] = [ground(HOOVES, a, s) for a, s in (('1_Kirin_Idle', 12), ('2_Kirin_Run', 1), ('3_Kirin_Attack', 1))]
usar('1_Kirin_Idle')