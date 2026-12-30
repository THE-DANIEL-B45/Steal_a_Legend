"""Animations of the Oriental Serpent Dragon. 1_OrientalDragon_Idle, 4 s loop: the S floats, a slow wave runs down it, the head looks to both sides.
2_OrientalDragon_Run, 1.1 s loop: the S opens and swims through the air, the wave going from head to tail.
3_OrientalDragon_Attack, 0.75 s: the body coils, then the rear half and the tail swing round the side to the front like a whip (marker WhipImpact)."""
FPS = 60
KIT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\_Kit\animation_kit.py"
exec(open(KIT, encoding="utf-8").read())
exec(open(KIT.replace('animation_kit', 'motion_kit'), encoding="utf-8").read())
names = lambda *b: sorted(o.name for o in bpy.data.objects if o.name.startswith(b))
BODY, SIDES = 'Anim_Corpo', (('R', -1), ('L', 1))
FN = ['Spine_%02d' % i for i in range(7, 0, -1)] + ['Neck_03', 'Neck_02', 'Neck_01']
RN = ['Spine_%02d' % i for i in range(8, 17)] + ['Tail_01', 'Tail_02', 'Tail_03', 'Tail_Tip']
SEQ = FN[::-1] + RN                                          # from the neck to the tip of the tail
M, MIDDLE = len(SEQ), len(FN)
FL = {s: [f'FrontLimb_{s}', f'FrontForearm_{s}', f'FrontClaw_{s}'] for s, _ in SIDES}
RL = {s: [f'RearLimb_{s}', f'RearShin_{s}', f'RearClaw_{s}'] for s, _ in SIDES}
WHISK = {s: [f'Whisker_{s}_01', f'Whisker_{s}_02'] for s, _ in SIDES}
CLOUD, RIB, PUFF, SPARK = names('Smoke_Cloud_'), names('Energy_Ribbon_'), names('Impact_Smoke_'), names('Teal_Spark_')
MOVES = [BODY] + SEQ + ['Head', 'Jaw', 'Beard', 'Ear_R', 'Ear_L', 'Mane_R', 'Mane_L', 'Mane_Crest'] + sum(FL.values(), []) + sum(RL.values(), []) + sum(WHISK.values(), [])
FX = CLOUD + RIB + PUFF + SPARK + ['Impact_Flash', 'Impact_Ring']
SCALED = ['Eyelids'] + FX
clear_animations()
joints(*(MOVES + SCALED))
K = .0125
P = lambda dx, sx, gy: V((dx * K, (sx - 880) * K, (690 - gy) * K))
TIP = P(-70, 845, 620)

# direction of each piece at rest, as an angle in the side view: 0 = towards the back, +90 = up, counted without jumps from the head
line = [AT['Head']] + [AT[n] for n in FN[::-1]] + [AT[n] for n in RN[1:]] + [P(-26, 895, 627)]
REST = []
for a, b in zip(line, line[1:]):
    g = math.degrees(math.atan2(b.z - a.z, b.y - a.y))
    while REST and g - REST[-1] > 180:
        g -= 360
    while REST and g - REST[-1] < -180:
        g += 360
    REST.append(g)
S = [i / (M - 1) for i in range(M)]


def serpent(p, pitch, yaw, roll=lambda i: 0):
    """turn in space of every piece: pitch(i) is added to its angle at rest, then yaw(i) swings it sideways"""
    R_ = [rot(0, 0, yaw(i)) @ rot(pitch(i), roll(i), 0) for i in range(M)]
    for i, n in enumerate(SEQ):
        if i < MIDDLE:
            old = R_[i + 1]                                  # the front half hangs from Spine_08
        else:
            old = R_[i - 1] if i > MIDDLE else ID
        l, _, s = p.get(n, (V(), ID, 1))
        p[n] = (l, old.transposed() @ R_[i], s)
    p['Head'] = (V(), R_[0].transposed(), 1)                 # the head keeps its own direction, whatever the neck does


def places(p):
    """(middle line, direction to the tail, direction of the back) of every piece in this pose"""
    out = []
    for i, n in enumerate(SEQ):
        c, q = p.world(n)
        a = rad(REST[i])
        out.append((c, q @ V((0, cos(a), sin(a))), q @ V((0, -sin(a), cos(a)))))
    return out


def soft(p, w, n, a, back=0.):
    """beard, whiskers, mane and ears in the wind"""
    p.add('Beard', a * 1.8 * sin(n * w - 1.2) + back * .8, 0, a * 1.8 * sin(n * w - .5))
    p.add('Mane_Crest', a * 1.0 * sin(n * w - .8) + back * .3)
    for s, k in SIDES:
        q = n * w - .8 * (k > 0)
        x, y = WHISK[s]
        p.add(x, a * 2.4 * sin(q), 0, k * (a * 2.2 * sin(q - .6) - back * .9))
        p.add(y, a * 4.6 * sin(q - 1.1), 0, k * (a * 4.4 * sin(q - 1.6) - back * 1.3))
        p.add('Mane_' + s, a * 1.1 * sin(q - .9), 0, k * (a * 1.4 * sin(q - 1.3) - back * .5))
        p.add('Ear_' + s, 0, 0, k * (a * .8 * sin(q) - back * .5))


def ribbons(p, u, size, life=.86, off=.52, amp=.10):
    """energy that runs along the back, from the neck to the tail. u: 0 to 1 of the loop"""
    pl = places(p)
    for j, n in enumerate(RIB):
        q = (u + j / len(RIB)) % 1
        k = min(1, q / life)
        x = (.10 + .84 * k) * (M - 1)
        i, f = min(M - 2, int(x)), x - min(M - 2, int(x))
        c, t, b = (pl[i][m].lerp(pl[i + 1][m], f) for m in range(3))
        sd = t.cross(b)
        z = 1 if j % 2 else -1
        g = 1 - .45 * k
        at = c + b.normalized() * off * g * (1.05 + .12 * sin(6.28 * 2 * q + j)) + sd * z * (.40 * g + amp * sin(6.28 * 3 * q + j))
        s = size * ease(0, .12, k) * (1 - ease(.82, 1, k)) * (.85 + .3 * (j % 3) / 2) * g
        p[n] = (at - AT[n], V((0, 1, 0)).rotation_difference(t).to_matrix() @ rot(0, 50 * sin(6.28 * 2 * q + j), 0), s if s > .01 else 0)


NEAR = [((-1.75, 1.35, 5.0), .80), ((1.65, -.9, 3.1), .78), ((1.9, 1.5, 3.9), .66), ((-1.7, -.5, 1.5), .70), ((1.2, 1.9, 1.0), .55)]


def clouds(p, w, out=0., size=1.):
    """each one drifts slowly from side to side round the body"""
    for j, n in enumerate(CLOUD):
        c, s = NEAR[j]
        d = V((c[0], c[1], 0)).normalized() * out
        p[n] = (V(c) + d + V((.22 * sin(w + 1.3 * j), .55 * sin(w + 2.1 * j), .13 * sin(2 * w + j))) - AT[n], rot(3 * sin(w + j), 0, (0, 180, 10, 170, 0)[j] + 5 * sin(w + 1.7 * j)), s * size * (1 + .05 * sin(2 * w + j)))


TI = 4.
WI = 2 * pi / TI
SHUT = -17


def idle0(t):
    p, w = Pose(), WI * t
    p.add(BODY, 0, 1.2 * sin(w + .5), 6 * sin(w - .6), (.07 * sin(w), .05 * sin(w - 1), .11 * sin(w) + .04 * sin(2 * w)))
    serpent(p, lambda i: 5.0 * (1 + .5 * S[i]) * sin(w - 4.2 * S[i]), lambda i: 9.0 * (1 + .8 * S[i]) * sin(w - 1.0 - 5.0 * S[i]) + 2.0 * sin(2 * w - 6 * S[i]))
    p.add('Head', 3.5 * sin(w + 1.1) + 1.2 * sin(2 * w), 2.5 * sin(w - .7), 17 * sin(w - .1))
    p.add('Jaw', SHUT + 1.0 * sin(2 * w))
    soft(p, w, 2, 1.7)
    for s, k in SIDES:
        a, b, c = FL[s]
        q = w * 2 + (1.1 if k > 0 else 0)
        p.add(a, 3.5 * sin(q), k * 2.5 * sin(q - .5), 0)
        p.add(b, 3.5 * sin(q - .7))
        p.add(c, 5 * sin(q - 1.3))
        a, b, c = RL[s]
        p.add(a, 3.5 * sin(q - 1), k * 2.0 * sin(q - 1.4), 0)
        p.add(b, 4 * sin(q - 1.8))
        p.add(c, 5 * sin(q - 2.4))
    return p


def idle(t):
    p = idle0(t)
    blink(p, 'Eyelids', t, (.9, 2.9), .11)
    ribbons(p, t / TI, .62)
    clouds(p, WI * t)
    hide(p, PUFF + SPARK + ['Impact_Flash', 'Impact_Ring'])
    return p


TF = 1.1
OPEN = [track(s, (0, .55), (.42, .46), (.62, .34), (1, .10)) for s in S]          # how much of the S is left while it swims


def swim(t, off=V()):
    p, w = Pose(), 2 * pi * t / TF
    p.add(BODY, 0, 3 * sin(w - 1.6), 0, off + V((.10 * sin(w - 1.2), 0, .10 * sin(w + .6))))
    serpent(p, lambda i: REST[i] * (OPEN[i] - 1) + (5 + 15 * S[i]) * sin(w - 7.2 * S[i]) - 4, lambda i: (9 + 21 * S[i]) * sin(w - .8 - 6.6 * S[i]), lambda i: 5 * sin(w - 6.6 * S[i]))
    p.add('Head', 3 + 2.0 * sin(w - .3), 2.5 * sin(w - .4), 4 * sin(w - .5))
    p.add('Jaw', SHUT)
    soft(p, w, 1, 2.6, 13)
    for s, k in SIDES:
        q = w + (pi if k > 0 else 0)
        a, b, c = FL[s]
        p.add(a, 20 + 12 * sin(q), 0, k * 6)
        p.add(b, 24 + 10 * sin(q - .8))
        p.add(c, 26 + 14 * sin(q - 1.5))
        a, b, c = RL[s]
        p.add(a, 46 + 11 * sin(q - 2), 0, k * 4)
        p.add(b, 14 + 10 * sin(q - 2.8))
        p.add(c, 30 + 14 * sin(q - 3.4))
    return p


TOTAL = [places(swim(TF * i / 8)) for i in range(8)]
OFF = V((0, sum(min(c[0].y for c in x) + max(c[0].y for c in x) for x in TOTAL) / -16 + .35, 4.05 - sum(min(c[0].z for c in x) + max(c[0].z for c in x) for x in TOTAL) / 16))


def run0(t):
    return swim(t, OFF)


def run(t):
    p = run0(t)
    p.size('Eyelids', 0)
    ribbons(p, t / TF, .92, .9, .56, .16)
    for j, n in enumerate(CLOUD):                            # clouds left behind, on both sides of the tail
        q = (t / TF + j / len(CLOUD)) % 1
        x, z = ((-1.25, .6), (1.3, -.3), (-.7, -1.0), (1.0, 1.0), (-1.4, .0))[j]
        s = .72 * ease(0, .22, q) * (1 - ease(.55, 1, q))
        p[n] = (V((x * (1 + .5 * q), .2 + 6.2 * q, 3.4 + z + .25 * sin(5 * q + j))) - AT[n], rot(6 * sin(6 * q), 0, 8 * sin(5 * q + j)), V((s, s * (1 + .6 * q), s)) if s > .01 else 0)
    hide(p, PUFF + SPARK + ['Impact_Flash', 'Impact_Ring'])
    return p


TA, HIT, BACK = .75, .44, .53
ARC = [ease(MIDDLE + 1.5, MIDDLE + 6.5, i) for i in range(M)]                      # how much of the swing each piece takes


def whip(t):
    """coil and lash, without the way back"""
    p = idle0(0)
    q = lambda *v: track(t, (0, 0), *v)
    coil = q((.15, 1), (.30, 0))
    lash = q((.15, 0), (.40, 1), (.48, .8))
    w0 = lambda i: (5.0 * (1 + .5 * S[i]) * sin(-4.2 * S[i]), 9.0 * (1 + .8 * S[i]) * sin(-1.0 - 5.0 * S[i]) + 2.0 * sin(-6 * S[i]))
    keep = 1 - ease(0, .2, t)

    def swing(i):
        lag = .075 * max(0, i - MIDDLE - 2) / 10             # the tip arrives last, and fastest
        x = t - lag
        a = track(x, (0, 0), (.13, 42), (.20, 34), (.27, -45), (HIT - .075, -176), (.46, -200), (.60, -206))
        return a * ARC[i]

    def flat(i):
        k = track(t - .02 * ARC[i], (0, 0), (.17, .72), (.32, 1))
        return k * ARC[i] * (-4 - REST[i]) + coil * 10 * sin(5.5 * S[i])
    front = lambda i: coil * 13 * sin(pi * S[i] / .45) * (S[i] < .45) - lash * 11 * sin(pi * S[i] / .45) * (S[i] < .45)
    serpent(p, lambda i: w0(i)[0] * keep + flat(i) + front(i), lambda i: w0(i)[1] * keep + swing(i) + (1 - ARC[i]) * (q((.15, -9), (.36, 12), (.48, 9))))
    r = idle0(0)
    p.turn('Head', r.world(BODY)[1].transposed() @ r.world('Head')[1])
    p.add('Head', q((.15, -6), (.38, 7), (.50, 4)), 0, q((.15, 10), (.36, -9), (.5, -5)))
    p.add('Jaw', q((.16, 6), (.36, 24), (.50, 18)))
    p.add(BODY, 0, q((.15, -4), (.36, 6), (.50, 4)), q((.15, 9), (.38, -14), (.50, -16)), (0, q((.15, .30), (.38, -.25), (.50, -.18)), q((.13, 1.45), (.19, 1.35), (.36, .42), (.50, .34))))
    p.add('Beard', q((.15, -6), (.38, 12), (.52, -4)))
    for s, k in SIDES:
        p.add(WHISK[s][0], q((.15, 5), (.36, -8), (.50, 5)), 0, k * q((.17, 5), (.38, -12), (.52, 4)))
        p.add(WHISK[s][1], q((.18, 8), (.40, -14), (.53, 8)), 0, k * q((.20, 6), (.41, -14), (.53, 6)))
        p.add('Mane_' + s, 0, 0, k * q((.16, 4), (.38, -9), (.52, 3)))
        p.add(FL[s][0], q((.15, 14), (.38, -10), (.52, -4)), 0, 0)
        p.add(FL[s][1], q((.15, 18), (.38, 4)))
        p.add(RL[s][0], q((.15, -16), (.36, 14), (.52, 8)), 0, 0)
        p.add(RL[s][1], q((.15, 20), (.36, 22), (.52, 12)))
    return p


def attack0(t):
    if t <= BACK:
        return whip(t)
    p = blend(whip(t), idle0(0), ease(BACK, TA, t), MOVES)
    p.add(BODY, loc=(0, 0, 1.1 * pulse(t, BACK, .62, .64, TA)))               # rises a little, so the tail never touches the ground
    return p


CONTACT = attack0(HIT).point('Tail_Tip', TIP)                # WhipImpactOrigin


def attack(t):
    p = attack0(t)
    p.size('Eyelids', 0)
    away = track(t, (0, 0), (.20, .15), (.46, .75), (TA, 0))
    ribbons(p, 0, .62 * (1 - .85 * pulse(t, .02, .16, .56, TA)))
    clouds(p, 0, away, 1 - .25 * pulse(t, .1, .3, .5, TA))
    c = CONTACT
    f = ease(HIT - .012, HIT + .045, t) * (1 - ease(HIT + .08, HIT + .19, t))
    p['Impact_Flash'] = (c - AT['Impact_Flash'], rot(0, 70 * (t - HIT) * 3, 0), 1.15 * f if f > .01 else 0)
    x = (t - HIT) / .22
    r = (.25 + 1.25 * (1 - (1 - max(0, min(1, x))) ** 2.4)) * (1 - ease(.6, 1, x)) if 0 < x < 1 else 0
    p['Impact_Ring'] = (c + V((0, -.12, 0)) - AT['Impact_Ring'], rot(0, 0, 0), V((r, max(.01, r * .6), r)) if r > .01 else 0)
    burst(p, PUFF, t, HIT, c, lambda j, z: (4.6 * cos(1.05 * j + .4), z.uniform(-1.6, 1.2), 4.0 * sin(1.05 * j + .4)), .27, 1.15, 5, -1, 5, False, .25)
    burst(p, SPARK, t, HIT, c, lambda j, z: (9 * cos(.63 * j), z.uniform(-5, 2), 9 * sin(.63 * j)), .25, 1.4, 6, 8, 4)
    return p


result = make_actions('Dragao Oriental', [('1_OrientalDragon_Idle', idle, TI, True), ('2_OrientalDragon_Run', run, TF, True), ('3_OrientalDragon_Attack', attack, TA, False)], MOVES, SCALED)
bpy.data.actions['3_OrientalDragon_Attack'].pose_markers.new('WhipImpact').frame = 1 + round(HIT * FPS)
SOLID = SEQ + sum(FL.values(), []) + sum(RL.values(), [])
result['ground'] = [ground(SOLID, a, s) for a, s in (('1_OrientalDragon_Idle', 12), ('2_OrientalDragon_Run', 3), ('3_OrientalDragon_Attack', 2))]
result['contact'] = [round(x, 2) for x in CONTACT]
usar('1_OrientalDragon_Idle')