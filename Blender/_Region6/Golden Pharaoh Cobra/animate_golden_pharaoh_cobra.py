"""Animations of the Golden Pharaoh Cobra. 1_PharaohCobra_Idle, 8 s loop: coiled, looks slowly to one side and to the other, showing the hood.
2_PharaohCobra_Slither, 0.8 s loop: the coil opens and the body runs behind in waves, with the head up; it stays in place.
3_PharaohCobra_Bite, 0.75 s: pulls back, strikes and bites. The body stays stretched on the ground:
it starts and ends on the first frame of the slither, not of the idle."""
FPS = 60
KIT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\_Kit\animation_kit.py"
exec(open(KIT, encoding="utf-8").read())
exec(open(KIT.replace('animation_kit', 'motion_kit'), encoding="utf-8").read())
BODY, SIDES, K = 'Anim_Corpo', (('Right', -1), ('Left', 1)), .0135
NECK = [f'Raised_Neck_{i}' for i in range(1, 6)]             # 1 = at the ground
COIL = [f'Body_Coil_{i:02}' for i in range(1, 29)]
MOVES = [BODY, 'Head', 'Jaw', 'Fang_Left', 'Fang_Right', 'Tongue', 'Hood_Left', 'Hood_Right'] + NECK + COIL
SCALED = ['Eyelids']
clear_animations()
joints(*(MOVES + SCALED))
END = {n: V(O[n]['end']) for n in COIL}
LEN = {n: (END[n] - AT[n]).length for n in COIL}
RF = {n: frame(END[n] - AT[n], O[n]['back']) for n in COIL}
TH = {n: O[n]['thick'] for n in COIL}


def hood(p, a):
    """a > 0 opens it wider, a < 0 folds it back a little"""
    for s, k in SIDES:
        p.add('Hood_' + s, 0, 0, k * a)


def mouth(p, a, fang=None):
    p.add('Jaw', a)
    for s, _ in SIDES:
        p.add('Fang_' + s, -(min(80, a * 2.6) if fang is None else fang))


def tongue(p, t, times):
    k = max([pulse(t, a, a + .09, a + .30, a + .42) for a in times] + [0])
    fl = sum(sin(2 * pi * 7 * (t - a)) for a in times if a < t < a + .42)
    p.add('Tongue', 5 * fl * k, 0, 0, (0, -.46 * k, 0))
    p.add('Jaw', 5 * k)


# ================================================================ idle
TI = 8.
WI = 2 * pi / TI


def idle(t):
    p = Pose()
    br = sin(3 * WI * t)
    look = lambda d: track((t - d) % TI, (0, 0), (.5, 0), (1.8, 1), (3.0, .96), (4.9, -1), (6.2, -.96), (7.4, 0), (TI, 0))
    rise = track(t, (0, 0), (1.8, 1), (3.0, .8), (3.9, .1), (4.9, 1), (6.2, .8), (7.4, 0), (TI, 0))
    for n, x, y, z, d in (('Raised_Neck_1', .5, 1.5, 4, .10), ('Raised_Neck_2', .7, 1.0, 5, .08), ('Raised_Neck_3', -.8, 0, 7, .05), ('Raised_Neck_4', -.9, 0, 9, .02), ('Raised_Neck_5', .5, 0, 10, 0)):
        p.add(n, x * br - 1.6 * rise * (1 if n[-1] in '34' else 0), y * look(d), z * look(d))
    p.add('Head', -.8 * br + 3.2 * rise, -4 * look(0), 21 * look(0))
    hood(p, 2.2 * br + 6 * rise)
    tongue(p, t, (2.2, 5.3))
    wave(p, COIL[-7:], t / TI, 1.6, 2, .5, 'z', 0, .12)
    blink(p, 'Eyelids', t, (.75, 3.7, 7.3))
    return p


# ================================================================ slither
TS = .8
TAIL_Y = [0]
WAVE, AMP = 4.6, .72                                         # length and half width of the wave on the ground


def slither(t, amp=1., ahead=0.):
    """amp: size of the waves of the body; ahead: how far the neck moves forward. Returns the pose; TAIL_Y keeps how far back the tail ends"""
    p = Pose()
    w = 2 * pi * t / TS
    base = V((0, AT[COIL[0]].y - .1 - ahead, AT[COIL[0]].z - .30))
    kx = 2 * pi / WAVE
    side = lambda y: amp * AMP * (.16 + .84 * ease(0, 2.6, y)) * sin(kx * y - w) * (1 - .25 * ease(7, 11, y))
    p.add(BODY, 0, 0, 0, (side(0), -.1 - ahead, -.30))
    y, P0, old = 0., base + V((side(0), 0, 0)), ID
    down = lambda y, h: h + (base.z - h) * (1 - ease(-.35, 1.9, y))
    for n in COIL:                                           # each joint lies on the track, which stays still on the ground
        h = TH[n] * 1.03 + .075
        lo, hi = 0, LEN[n]
        at = lambda q: V((side(y + q), base.y + y + q, down(y + q, h)))
        for _ in range(22):
            m = (lo + hi) / 2
            if (at(m) - P0).length < LEN[n]:
                lo = m
            else:
                hi = m
        P1 = at(lo)
        new = frame(P1 - P0, (0, 0, 1)) @ RF[n].transposed()
        p.turn(n, old.transposed() @ new)
        old, y, P0 = new, y + lo, P0 + (P1 - P0).normalized() * LEN[n]
    TAIL_Y[0] = P0.y
    sw = lambda l: sin(w + l)
    p.add('Raised_Neck_1', 9 + 1.2 * sin(2 * w), -2.4 * sw(0), 5 * sw(.3))
    p.add('Raised_Neck_2', 5, -1.6 * sw(.4), 3 * sw(.6))
    p.add('Raised_Neck_3', 2, 1.5 * sw(.6), -2.4 * sw(.6))
    p.add('Raised_Neck_4', -5 - .8 * sin(2 * w - .6), 1.5 * sw(.6), -2.6 * sw(.6))
    p.add('Raised_Neck_5', -5, 0, -1.6 * sw(.5))
    p.add('Head', -5 - .8 * sin(2 * w - 1), 0, -1.4 * sw(.4))
    hood(p, -7 + 1.8 * sin(2 * w - .8))
    p.size('Eyelids', 0)
    return p


# ================================================================ bite
TA = .75


def bite(t):
    back = track(t, (0, 0), (.19, 1), (.33, 0), (TA, 0))
    hit = track(t, (0, 0), (.20, 0), (.335, 1), (.42, .97), (TA, 0))
    gape = track(t, (.02, 0), (.20, .75), (.29, 1), (.345, 1), (.39, .10), (.47, .10), (.62, 0))
    shake = pulse(t, .37, .39, .44, .54) * sin(2 * pi * 11 * (t - .37))
    amp = 1 + .10 * back - .34 * hit                         # the waves of the body open and push the neck; the tail stays where it is
    slither(0)
    end = TAIL_Y[0]
    slither(0, amp)
    p = slither(0, amp, TAIL_Y[0] - end)
    for n, b, h in (('Raised_Neck_1', -13, 22), ('Raised_Neck_2', -7, 26), ('Raised_Neck_3', -7, 18), ('Raised_Neck_4', 5, -8), ('Raised_Neck_5', 8, -22)):
        p.add(n, b * back + h * hit, 0, (1.4 * shake if n[-1] in '45' else 0))
    p.add('Head', 2 * back - 27 * hit - 15 * gape * (1 - .3 * back), 0, 3.5 * shake)
    mouth(p, 47 * gape, 84 * ease(.05, .5, gape))
    hood(p, 18 * back + 10 * hit)
    p.size('Eyelids', 0)
    return p


result = make_actions('Golden Pharaoh Cobra', [('1_PharaohCobra_Idle', idle, TI, True), ('2_PharaohCobra_Slither', slither, TS, True), ('3_PharaohCobra_Bite', bite, TA, False)], MOVES, SCALED)
result['seam 3_PharaohCobra_Bite'] = (seam(slither(0), bite(0), MOVES), seam(slither(0), bite(TA), MOVES), 'with the slither')
bpy.data.actions['3_PharaohCobra_Bite'].pose_markers.new('BiteImpact').frame = 1 + round(.36 * FPS)
usar('1_PharaohCobra_Idle')
