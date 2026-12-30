"""Animations of the Yuki-Onna; the hands stay clasped in all of them and the kimono hides everything below.
1_YukiOnna_Idle, 3.5 s loop: breathes, and every breath out leaves a small cold cloud (marker FrostBreathIdle).
2_YukiOnna_Run, 1 s loop: glides over the ground in two soft waves. 3_YukiOnna_Attack, 0.7 s: breathes in and blows a small blizzard (marker FrostBreath)."""
FPS = 60
KIT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\_Kit\animation_kit.py"
exec(open(KIT, encoding="utf-8").read())
exec(open(KIT.replace('animation_kit', 'motion_kit'), encoding="utf-8").read())
names = lambda *b: sorted(o.name for o in bpy.data.objects if o.name.startswith(b))
BODY, UPPER, LOWER, HEAD, SIDES = 'Body_Root', 'Kimono_Upper', 'Kimono_Lower', 'Head', (('R', -1), ('L', 1))
NAME_ = {'L': 'Hair_Left', 'R': 'Hair_Right'}
LIDS = ['Eyelid_L', 'Eyelid_R']
MOVES = [BODY, UPPER, LOWER, HEAD, 'Neck', 'Clasp_Control', 'Hair_Back', 'Hair_Back_Tips', 'Kimono_Back', 'Sleeve_L', 'Sleeve_R', 'Eyebrow_L', 'Eyebrow_R'] + [a + s for a in ('Kimono_Front_', 'Kimono_Side_', 'Hair_Tips_') for s in 'LR'] + [n + x for n in NAME_.values() for x in ('', '_Mid')]
STREAM, PUFF, SNOWF, ICE = names('Frost_Stream_'), names('Frost_Puff_'), names('Snowflake_'), names('Ice_Crystal_')
FX = STREAM + PUFF + SNOWF + ICE + ['Breath_Plume']
SCALED = LIDS + ['Mouth_Open', 'Mouth_Closed', UPPER] + FX
MOVES.remove(UPPER)
clear_animations()
joints(*(MOVES + SCALED))
K = .0125
P = lambda dx, sx, gy: V((dx * K, (sx - 950) * K, (552 - gy) * K))
LIPS = P(0, 876, 290)


def flow(p, f, hair, robe, back=0., rise=0.):
    """hair and cloth follow with a delay. f(delay): about -1 to 1; back: how much the wind of the run carries them"""
    p.add('Hair_Back', back * .8 + hair * f(.10))
    p.add('Hair_Back_Tips', back * .9 + 1.3 * hair * f(.24))
    for s, k in SIDES:
        n = NAME_[s]
        p.add(n, back * .35 + .7 * hair * f(.10), -k * (.5 * hair * f(.14) + back * .12), 0)
        p.add(n + '_Mid', back * .7 + hair * f(.18), -k * (.8 * hair * f(.22) + back * .2), 0)
        p.add('Hair_Tips_' + s, back * 1.0 + 1.3 * hair * f(.28), -k * (1.1 * hair * f(.30) + back * .25), 0)
        p.add('Sleeve_' + s, back * .12 + .5 * robe * f(.12), -k * (.6 * robe * f(.16) + .6 * rise), 0)
        p.add('Kimono_Side_' + s, 0, -k * (.9 + .8 * robe * f(.16) + rise), 0)
        p.add('Kimono_Front_' + s, -(.5 + .5 * robe * f(.12) + .5 * rise), 0, 0)
    p.add('Kimono_Back', .8 + back * .25 + .9 * robe * f(.20) + rise)


def mouth(p, k):
    p.size('Mouth_Open', k)
    p.size('Mouth_Closed', max(0, 1 - 3 * k))


def drift(p, n, o, r, t, t0, life, far, side, s0, s1, spin=0.):
    """one bit of the frozen breath: leaves the mouth, slows down in the air and vanishes. side: (x, z) at the end"""
    x = (t - t0) / life
    if not 0 < x < 1:
        p[n] = (V(), ID, 0)
        return
    e = 1 - (1 - x) ** 1.8
    q = V((side[0] * e ** 1.3, -far * e, side[1] * e ** 1.3))
    s = (s0 + (s1 - s0) * e) * ease(0, .16, x) * (1 - ease(.55, 1, x))
    p[n] = (o + r @ q - AT[n], r @ rot(0, spin * x, 25 * sin(spin * x * .03)), s if s > .01 else 0)


TI = 3.5
OUT0 = 1.62                                                  # when the breath starts to go out


def breath(t):
    """1 = full of air"""
    return track(t % TI, (0, 0), (1.25, 1), (1.55, 1), (2.85, -.22), (TI, 0))


def idle0(t):
    p, w = Pose(), 2 * pi * t / TI
    h = breath(t)
    p.add(BODY, .35 * sin(w), .5 * sin(w + 1), .8 * sin(w), (.008 * sin(w), 0, .045 + .045 * h))
    p.add(UPPER, -1.5 * h, 0, 0, (0, 0, .020 * h))
    p[UPPER] = (p[UPPER][0], p[UPPER][1], 1 + .013 * h)
    p.add(LOWER, .4 * h)
    p.add(HEAD, 2.4 * breath(t - .12) - 2.6 * pulse(t % TI, 1.6, 2.1, 2.5, 3.2), 1.0 * sin(w - .6), 1.8 * sin(w - .3))
    p.add('Clasp_Control', .8 * breath(t - .1))
    flow(p, lambda d: breath(t - 1.6 * d) - .4 + .25 * sin(2 * w - 3 * d), 1.1, 1.0)
    return p


def idle(t):
    p = idle0(t)
    for n in LIDS:
        blink(p, n, t, (.72, 3.05), .14)
    hide(p, FX)
    mouth(p, .62 * pulse(t, 1.50, 1.72, 2.25, 2.62))
    o, r = p.point(HEAD, LIPS), rot(5, 0, 0)
    g, e = ease(OUT0, 2.15, t), ease(2.2, 2.85, t)           # the plume grows, lets go of the mouth and fades
    s = V((.55 + .45 * g, g, .55 + .45 * g)) * (1 - e)
    if g > .02 and e < .98:
        p['Breath_Plume'] = (o + r @ V((0, -.45 * e, .10 * e)) - AT['Breath_Plume'], r @ rot(0, 14 * sin(4 * (t - OUT0)), 0), s)
    for j, (a, far, side) in enumerate(((1.75, 1.15, (.12, .16)), (1.95, 1.35, (-.18, .05)), (2.12, 1.05, (.04, .30)))):
        drift(p, PUFF[j], o, r, t, a, 1.05, far, side, .15, .72, 40)
    for j, (a, far, side) in enumerate(((1.72, 1.5, (.34, .36)), (1.86, 1.35, (-.36, .28)), (1.98, 1.65, (.16, -.24)), (2.10, 1.3, (-.14, .46)))):
        drift(p, SNOWF[j], o, r, t, a, 1.15, far, side, .35, .72, 150 * (-1) ** j)
    return p


TR = 1.


def run0(t):
    p, w = Pose(), 2 * pi * t / TR
    b = -cos(2 * w)                                          # two soft waves per loop
    p.add(BODY, 7 + 1.0 * sin(2 * w - .6), 1.8 * sin(w), 2.4 * sin(w - .4), (.035 * sin(w), 0, .27 + .085 * b))
    p.add(UPPER, 1.0 * sin(2 * w - 1.0), 0, -1.2 * sin(w - .4))
    p.add(LOWER, 5 + 2.0 * sin(2 * w - 1.6), -1.4 * sin(w - .7), 0)
    p.add(HEAD, -5.5 - 1.2 * sin(2 * w - 1.1), -1.4 * sin(w - .2), -1.2 * sin(w - .4), (0, 0, .012 * sin(2 * w - 1.4)))
    p.add('Clasp_Control', .8 * sin(2 * w - 1.4))
    flow(p, lambda d: sin(2 * w - 1.4 - 2 * pi * 1.3 * d) + .3 * sin(w - 4 * d), 2.4, 1.7, 9, 1.6 + 1.1 * sin(2 * w - 2.2))
    return p


def run(t):
    p = run0(t)
    for n in LIDS:
        blink(p, n, t, (.62,), .14)
    hide(p, FX)
    mouth(p, 0)
    return p


TA, GO = .70, .12
SR = random.Random(5)
SHOT = [(n, GO + .015 + i * .026, .32, SR.uniform(2.6, 3.8), (SR.uniform(-.85, .85), SR.uniform(-.55, .95)), .45, SR.uniform(1.6, 2.4), 60) for i, n in enumerate(PUFF)]
SHOT += [(n, GO + .005 + i * .025, .29, SR.uniform(3.0, 4.6), (1.15 * cos(i * 2.4), .2 + .95 * sin(i * 2.4)), .55, SR.uniform(1.0, 1.5), 240 * (-1) ** i) for i, n in enumerate(SNOWF)]
SHOT += [(n, GO + .01 + i * .038, .25, SR.uniform(3.4, 4.6), (.75 * cos(i * 2.1 + 1), .1 + .6 * sin(i * 2.1 + 1)), .7, 1.25, 300) for i, n in enumerate(ICE)]


def attack0(t):
    if t <= 0 or t >= TA:
        return idle0(0)
    p = idle0(0)
    q = lambda *v: track(t, (0, 0), *v, (TA, 0))
    shake = pulse(t, .13, .18, .36, .44) * sin(2 * pi * 14 * t)
    p.add(BODY, q((.11, -3.5), (.21, 6.0), (.40, 5.0)), 0, 0, (0, q((.11, .05), (.21, -.13), (.40, -.11)), q((.10, .065), (.22, .055), (.40, .05))))
    p.add(UPPER, q((.11, -4.5), (.21, 5.0), (.40, 4.0)), 0, 0, (0, 0, q((.10, .03), (.21, -.01), (.40, 0))))
    p[UPPER] = (p[UPPER][0], p[UPPER][1], 1 + q((.10, .035), (.24, -.012), (.40, -.015)))
    p.add(LOWER, q((.11, 2.5), (.21, -5.0), (.40, -4.0)))
    p.add(HEAD, q((.11, -7.0), (.21, 2.5), (.40, 1.0)) + .35 * shake, .3 * shake, 0)
    f = lambda z: track(z, (0, 0), (.13, -.6), (.27, 1.5), (.40, .9), (.52, -.35), (.60, 0))
    g = lambda d: f(t - .35 * d)
    flow(p, g, 3.2, 1.6, 0, .6 * pulse(t, .12, .24, .36, .58))
    for s, k in SIDES:
        p.add('Eyebrow_' + s, 0, k * 4 * pulse(t, .08, .16, .38, .60))
    return p


def attack(t):
    p = attack0(t)
    for n in LIDS:
        p.size(n, 0)
    hide(p, FX)
    mouth(p, track(t, (0, 0), (.10, .45), (.17, 1.12), (.38, 1.05), (.52, 0), (TA, 0)))
    o, r = p.point(HEAD, LIPS), rot(3, 0, 0)
    for j, n in enumerate(STREAM):
        a = GO - .005 + .012 * j
        g, e = 1 - (1 - max(0, min(1, (t - a) / .13))) ** 2, ease(.37 + .012 * j, .60 + .012 * j, t)
        if g < .03 or e > .97:
            continue
        w = (.65 + .55 * g) * (1 + .10 * sin(2 * pi * 9 * t + 1.7 * j)) * (1 - e)
        p[n] = (o + r @ V((0, -1.1 * e, .15 * e)) - AT[n], r @ rot(0, (150 * (t - GO) + 26 * sin(2 * pi * 4 * t + j)) * (-1) ** j * .5, 0), V((w, g * (1 - .75 * e), w)))
    if GO - .08 < t < GO + .05:                              # vapour at the lips before the breath
        drift(p, PUFF[0], o, r, t, GO - .08, .13, .22, (0, .05), .2, .5)
    for n, a, life, far, side, s0, s1, spin in SHOT:
        if t > a and not (n == PUFF[0] and t < GO + .05):
            drift(p, n, o, r, t, a + (.04 if n == PUFF[0] else 0), life, far, side, s0, s1, spin)
    return p


result = make_actions('Yuki-Onna', [('1_YukiOnna_Idle', idle, TI, True), ('2_YukiOnna_Run', run, TR, True), ('3_YukiOnna_Attack', attack, TA, False)], MOVES, SCALED)
bpy.data.actions['1_YukiOnna_Idle'].pose_markers.new('FrostBreathIdle').frame = 1 + round(OUT0 * FPS)
bpy.data.actions['3_YukiOnna_Attack'].pose_markers.new('FrostBreath').frame = 1 + round(GO * FPS)
ROBES = names('Kimono_')
result['ground'] = [ground(ROBES, a, s) for a, s in (('1_YukiOnna_Idle', 6), ('2_YukiOnna_Run', 2), ('3_YukiOnna_Attack', 1))]
usar('1_YukiOnna_Idle')