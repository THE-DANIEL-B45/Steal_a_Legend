"""Animations of Lapner. 1_Lapner_Idle, 6 s loop: breathes, looks to both sides, one front leg raised (it paws the ground twice).
2_Lapner_Run, 0.8 s loop: eight-legged gallop, the four pairs landing one after the other. 3_Lapner_Attack, 0.75 s: charge and a blow with both front hooves."""
FPS = 60
KIT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\_Kit\animation_kit.py"
exec(open(KIT, encoding="utf-8").read())
exec(open(KIT.replace('animation_kit', 'motion_kit'), encoding="utf-8").read())
BODY, SIDES = 'Anim_Corpo', (('Right', -1), ('Left', 1))
PAIRS = ('Front', 'MidFront', 'MidRear', 'Hind')
LEG = {(p, s): [f'{p}_{s}_{j}' for j in ('Upper', 'Lower', 'Hoof')] for p in PAIRS for s, _ in SIDES}
MANE, TAIL = ([f'{n}_{i:02}' for i in range(1, 5)] for n in ('Mane', 'Tail'))
SPARK, RUNE, TRAIL = ([f'{n}_{i:02}' for i in range(1, m + 1)] for n, m in (('Gold_Spark', 14), ('Rune_Fragment', 8), ('Gold_Trail', 8)))
FLASH = {(p, s): f'Hoof_Flash_{p}_{s}' for p in PAIRS for s, _ in SIDES}
BLAST = ['Impact_Flash', 'Impact_Ring', 'Ground_Cracks']
MOVES = [BODY, 'Body', 'Chest', 'Neck', 'Head', 'Ear_Left', 'Ear_Right', 'Divine_Halo'] + MANE + TAIL + sum(LEG.values(), [])
SCALED = ['Eyelids'] + SPARK + RUNE + TRAIL + list(FLASH.values()) + BLAST
clear_animations()
joints(*(MOVES + SCALED))


def plant(p, move):
    """puts the eight hooves. move(pair, side number) -> (offset of the hoof, pitch in degrees; positive points the toe down)"""
    for (pr, s), chain in LEG.items():
        o, a = move(pr, 1 if s == 'Left' else -1)
        limb(p, *chain, AT[chain[2]] + V(o), rot(a, 0, 0))


TI = 6.
WI = 2 * pi / TI


def raised(h):
    """the front right leg held up, as in the reference. h: 1 up, 0 on the ground"""
    return V((0, -.34 * h, .66 * h)), 46 * h


def idle0(t):
    p = Pose()
    br = sin(3 * WI * t)
    sway = sin(WI * t)
    paw = pulse(t, 2.7, 2.95, 3.05, 3.35) + pulse(t, 3.45, 3.7, 3.8, 4.2)
    lift = 1 - paw
    p.add(BODY, .5 * br, .7 * sway, 0, (.035 * sway + .04 * lift, .02 * sin(2 * WI * t), -.035 + .03 * br - .03 * paw))
    p.add('Chest', .9 * br)
    yaw = track(t, (0, 0), (.3, 0), (1.0, 19), (1.6, 18), (2.4, -16), (3.0, -17), (4.0, 0), (TI, 0))
    nod = track(t, (0, 0), (1.0, -3), (1.6, 3), (2.4, -2), (3.3, 6), (4.4, 0), (TI, 0))
    p.add('Neck', nod * .6 - 1.2 * br + 1.0 * sin(2 * WI * t), yaw * -.05, yaw * .55)
    p.add('Head', nod * .6 + 1.5 * sin(3 * WI * t - .9), -yaw * .15, yaw * .55)
    for s, k in SIDES:
        f = max(pulse(t, a, a + .10, a + .16, a + .34) for a in ((.7, 1.95, 4.9) if k > 0 else (1.35, 3.4, 5.15)))
        p.add('Ear_' + s, 9 * f, 0, k * (-22 * f + 3 * sin(2 * WI * t + k)))
    for i, n in enumerate(MANE):
        p.add(n, (1.6 + .6 * i) * sin(3 * WI * t - .7 * i), 0, (2.0 + .8 * i) * sin(2 * WI * t - .6 * i) - yaw * (.10 if i else 0))
    wave(p, TAIL, t / TI, 5.0, 2, .65, 'z', 0., .30)
    wave(p, TAIL, t / TI, 2.0, 3, .7, 'x', 1.2, .25)
    p.add('Divine_Halo', 0, 0, 0, (0, .02 * sin(2 * WI * t), .04 * sin(2 * WI * t + 1)))

    def feet(pr, k):
        if pr == 'Front' and k < 0:
            o, a = raised(lift)
            return o + V((0, .02 * br, .035 * br)) * lift, a + 3 * br * lift
        g = pulse(t, *{('Hind', -1): (4.6, 4.85, 4.95, 5.2), ('MidRear', 1): (.9, 1.1, 1.15, 1.35)}.get((pr, k), (9, 10, 11, 12)))
        return (0, 0, .13 * g), 16 * g                        # two other legs shift their weight
    plant(p, feet)
    return p


def idle(t):
    p = idle0(t)
    blink(p, 'Eyelids', t, (.6, 2.0, 3.9, 5.4))
    hide(p, RUNE + TRAIL + BLAST + list(FLASH.values()) + SPARK)
    stream(p, SPARK[:10], t, TI, lambda q: V((0, .3, 2.6)), lambda j: (.75 * cos(j * 2.4), .95 * sin(j * 2.4), .35), 2.2, 1.0, 5, (.25, .4, .25), -.15, spin=50)
    stream(p, RUNE[:4], t, TI, lambda q: V((0, .2, 3.4)), lambda j: (.9 * cos(j * 2.9 + .4), 1.0 * sin(j * 2.9 + .4), .30), 2.4, .9, 9, (.2, .3, .15), -.1)
    return p


TF = .8
STAND, REACH = .32, .58
PHASE = {'Hind': 0., 'MidRear': .17, 'MidFront': .36, 'Front': .53}
LEAD = {'Hind': .07, 'MidRear': -.06, 'MidFront': .07, 'Front': -.06}


def stride(u):
    """hoof along its cycle: on the ground from 0 to STAND, moving back at the speed of the ground"""
    u %= 1
    if u < STAND:
        q = u / STAND
        return V((0, -REACH + 2 * REACH * q, .03 * ease(.75, 1, q))), 14 * ease(.75, 1, q)
    q = (u - STAND) / (1 - STAND)
    v = 2 * REACH * (1 - STAND) / STAND                       # leaves and arrives at the speed of the ground
    h = lambda a, b, c, d: (2 * q ** 3 - 3 * q * q + 1) * a + (q ** 3 - 2 * q * q + q) * c + (3 * q * q - 2 * q ** 3) * b + (q ** 3 - q * q) * d
    return V((0, h(REACH, -REACH, v * .55, v * .30), .92 * sin(pi * q) ** 1.25 * (1.12 - .25 * q) + .03 * (1 - ease(0, .25, q)))), 14 * (1 - ease(0, .2, q)) + 74 * sin(pi * q) * (1 - .6 * q) - 10 * ease(.7, .9, q) * (1 - ease(.9, 1, q))


def beat(t, pr, k):
    return (t / TF - PHASE[pr] - k * LEAD[pr]) % 1


def run0(t):
    p = Pose()
    b = 2 * pi * t / TF
    p.add(BODY, 3.5 * sin(b + .5), 0, 0, (0, 0, .10 + .13 * sin(b - .6 + pi)))
    p.add('Chest', -2.5 * sin(b + .2))
    p.add('Neck', 13 - 4.5 * sin(b - .2))
    p.add('Head', -9 + 2.5 * sin(b - .5))
    for s, k in SIDES:
        p.add('Ear_' + s, 26 + 5 * sin(b - 1), 0, 0)
    for i, n in enumerate(MANE):
        p.add(n, -(8 + 2 * i) + (5 + i) * sin(b - .7 - .6 * i), 0, 2.5 * sin(b - .8 * i))
    p.add('Tail_01', 26)
    p.add('Tail_02', 24)
    p.add('Tail_03', 10)
    wave(p, TAIL, t / TF, 6.0, 1, .75, 'x', .4, .30)
    wave(p, TAIL, t / TF, 3.5, 1, .8, 'z', 1.4, .30)
    p.add('Divine_Halo', 0, 0, 0, (0, .05 * sin(b - 1), .05 * sin(b - 1.4)))
    plant(p, lambda pr, k: stride(beat(t, pr, k)))
    return p


def run(t):
    p = run0(t)
    p.size('Eyelids', 0)
    hide(p, BLAST)
    v = 2 * REACH / (STAND * TF)
    for (pr, s), n in FLASH.items():                          # a flash of gold where each hoof lands
        u = beat(t, pr, 1 if s == 'Left' else -1) * TF
        a = AT[LEG[pr, s][2]]
        p[n] = (V((a.x, a.y - REACH + v * u, .05)) - AT[n], rot(0, 0, 40), 0 if u > .17 else track(u, (0, .3), (.06, 1.05), (.17, 0)))
    for j, n in enumerate(SPARK):
        pr, s = list(FLASH)[j % 8]
        k = 1 if s == 'Left' else -1
        t0 = (PHASE[pr] + k * LEAD[pr]) * TF + .05
        a = AT[LEG[pr, s][2]]
        z = random.Random(j)
        dt = (t - t0) % TF
        life = .55
        at = V((a.x + z.uniform(-.5, .5) * dt, a.y - REACH + v * .05 + 4.2 * dt, .12 + z.uniform(1.6, 3.0) * dt - 3.2 * dt * dt))
        p[n] = (at - AT[n], rot(0, 0, 200 * dt), 0 if dt > life else z.uniform(.8, 1.2) * ease(0, .06, dt) * (1 - ease(.25, life, dt)) * ease(.06, .20, at.z))
    for j, n in enumerate(RUNE):
        d = j * TF / 8
        z = random.Random(20 + j)
        src = V((z.uniform(-.7, .7), z.uniform(-.6, 1.6), z.uniform(1.6, 3.8)))
        dt = (t - d) % TF
        p[n] = (src + V((0, 3.6 * dt, .4 * dt)) - AT[n], rot(0, 60 * dt * (-1) ** j, 0), 0 if (j % 2 or dt > .7) else .95 * ease(0, .12, dt) * (1 - ease(.35, .7, dt)))
    for j, n in enumerate(TRAIL):
        z = random.Random(50 + j)
        src = [V((.55, 1.2, 1.3)), V((-.55, 1.3, 1.9)), V((.35, 2.6, 3.2)), V((-.35, 2.4, 2.5)), V((.6, .8, 2.6)), V((-.6, 1.0, .9)), V((0, 2.7, 1.8)), V((.2, 2.5, 3.8))][j]
        dt = (t - j * 3 % 8 * TF / 8) % TF
        p[n] = (src + V((0, 5.0 * dt, 0)) - AT[n], rot(-90, 0, 0), 0 if dt > .5 else 1.3 * ease(0, .1, dt) * (1 - ease(.2, .5, dt)))
    return p


TA, HIT = .75, .42
GO = -1.25


def attack0(t):
    p = blend(IDLE, Pose(), 0, MOVES)
    go = track(t, (0, 0), (.10, .16), (HIT - .02, GO), (.50, GO), (.74, 0), (TA, 0))
    lean = track(t, (0, 0), (.10, 5), (.20, 2), (.32, -17), (HIT + .02, 9), (.52, 6), (TA, 0))
    p.add(BODY, lean, 0, 0, (0, go, track(t, (0, 0), (.10, -.26), (.22, .05), (.33, .42), (HIT + .02, -.16), (.55, -.05), (TA, 0))))
    p.add('Chest', track(t, (0, 0), (.10, 3), (.32, -6), (HIT + .02, 5), (TA, 0)))
    p.add('Neck', track(t, (0, 0), (.10, 17), (.22, 16), (.33, -8), (HIT + .03, 20), (.54, 12), (TA, 0)))
    p.add('Head', track(t, (0, 0), (.10, 10), (.24, -6), (.34, 8), (HIT + .04, 6), (.56, -2), (TA, 0)))
    for s, k in SIDES:
        p.add('Ear_' + s, track(t, (0, 0), (.12, 28), (.52, 24), (TA, 0)))
    for i, n in enumerate(MANE):
        q = t - .025 * i
        p.add(n, track(q, (0, 0), (.10, 5), (.26, -15 - 2 * i), (.36, -8), (HIT + .05, 10 + 2 * i), (.58, -4), (TA - .08, 0)))
    for i, n in enumerate(TAIL):
        q = t - .025 * i
        p.add(n, track(q, (0, 0), (.10, -4), (.28, 26 - 4 * i), (HIT, 14), (.52, -5), (TA - .08, 0)))

    def feet(pr, k):
        d = .010 * (k + 1)
        if pr == 'Front':                                     # rise and come down together, ahead of the chest
            y = track(t - d, (0, 0), (.08, .05), (.30, GO - .62), (HIT, GO - .74), (.53, GO - .74), (.70, 0))
            z = track(t - d, (0, 0), (.05, .03), (.10, .07), (.31, 1.95), (.345, 1.95), (HIT, 0), (.53, 0), (.61, .38), (.70, 0))
            o, u = raised((1 - ease(.02, .16, t) + ease(.60, .74, t)) if k < 0 else 0)
            return V((0, y, z)) + o, u + track(t - d, (0, 0), (.12, 10), (.28, 62), (.36, 10), (HIT, 0), (.55, 0), (.62, 28), (.70, 0))
        a, b, c, e = {'MidFront': (.12, .30, .54, .70), 'MidRear': (.15, .34, .51, .68), 'Hind': (.18, .39, .49, .66)}[pr]
        y = GO * (ease(a, b, t - d) - ease(c, e, t - d))
        h = lambda m, n: sin(pi * max(0, min(1, (t - d - m) / (n - m))))
        return (0, y + .10 * pulse(t, 0, .10, .10, .2) * 0, .48 * h(a, b) + .34 * h(c, e)), 48 * h(a, b) + 26 * h(c, e)
    plant(p, feet)
    return p


def attack(t):
    p = attack0(t)
    p.size('Eyelids', 0)
    hide(p, SPARK + RUNE + TRAIL + BLAST + list(FLASH.values()))
    for j, n in enumerate(TRAIL):
        t0 = .15 + .022 * j
        dt = t - t0
        if 0 < dt < .26:
            z = random.Random(j)
            c = V((z.uniform(-.7, .7), 1.5 + attack0(t0)[BODY][0].y, z.uniform(.7, 3.6)))
            p[n] = (c + V((0, 1.8 * dt, 0)) - AT[n], rot(-90, 0, 0), 1.7 * ease(0, .05, dt) * (1 - ease(.11, .26, dt)))
    for (pr, s), n in FLASH.items():
        if pr != 'Front':
            t0 = {'MidFront': .30, 'MidRear': .34, 'Hind': .39}[pr]
            a = AT[LEG[pr, s][2]]
            p[n] = (V((a.x, a.y + GO, .05)) - AT[n], ID, track(t - t0, (0, 0), (.05, .9), (.16, 0)))
    c = AT['Front_Left_Hoof'] * .5 + AT['Front_Right_Hoof'] * .5
    c = V((0, c.y + GO - .85, .06))
    k = t - HIT
    p['Impact_Flash'] = (c + V((0, 0, .10)) - AT['Impact_Flash'], rot(0, 0, 90 * k), track(k, (-.02, 0), (.04, 1.35), (.08, 1.25), (.20, 0)))
    p['Impact_Ring'] = (c - AT['Impact_Ring'], ID, track(k, (0, 0), (.02, .4), (.14, 1.7), (.17, 1.75), (.25, 0)))
    p['Ground_Cracks'] = (c + V((0, 0, -.02)) - AT['Ground_Cracks'], ID, track(k, (-.01, 0), (.05, 1.3), (.18, 1.3), (.30, 0)))
    burst(p, SPARK, t, HIT, c, lambda j, z: (z.uniform(-6, 6), z.uniform(-6, 3), z.uniform(3, 10)), .32, 1.6, 4, 12, 4, False)
    burst(p, RUNE, t, HIT, c, lambda j, z: (z.uniform(-5, 5), z.uniform(-5, 1), z.uniform(3, 9)), .32, 1.25, 8, 10, 4, False)
    return p


IDLE = idle(0)
result = make_actions('Lapner', [('1_Lapner_Idle', idle, TI, True), ('2_Lapner_Run', run, TF, True), ('3_Lapner_Attack', attack, TA, False)], MOVES, SCALED)
bpy.data.actions['3_Lapner_Attack'].pose_markers.new('HoofImpact').frame = 1 + round(HIT * FPS)
HOOVES = [c[2] for c in LEG.values()]
result['ground'] = [ground(HOOVES, a, s) for a, s in (('1_Lapner_Idle', 12), ('2_Lapner_Run', 2), ('3_Lapner_Attack', 2))]


def apart(fn, T):
    """smallest distance between the hooves of one side that share a lane: (studs, pair, pair, second)"""
    best = (9,)
    for i in range(int(T * 30)):
        p = fn(i / 30)
        for s, _ in SIDES:
            for a, b in (('Front', 'MidRear'), ('MidFront', 'Hind')):
                d = (p.world(LEG[a, s][2])[0] - p.world(LEG[b, s][2])[0]).length
                best = min(best, (round(d, 2), a, b, round(i / 30, 2)))
    return best


result['apart'] = [apart(run0, TF), apart(attack0, TA)]
usar('1_Lapner_Idle')