"""Animations of the Sacred Egyptian Cat. 1_..._Idle, 5 s loop: sitting, looks around and swats at an insect with one paw.
2_..._Run, 1 s loop with two gallop strides. 3_..._Attack, 0.75 s, strikes with both front paws (marker PawStrike)."""
FPS = 60
KIT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\_Kit\animation_kit.py"
exec(open(KIT, encoding="utf-8").read())
exec(open(KIT.replace('animation_kit', 'motion_kit'), encoding="utf-8").read())
BODY, SIDES = 'Anim_Corpo', (('R', -1), ('L', 1))
FRONT = {s: [f'FrontLeg_{s}_Upper', f'FrontLeg_{s}_Lower', f'FrontPaw_{s}'] for s, _ in SIDES}
REAR = {s: [f'RearLeg_{s}_Upper', f'RearLeg_{s}_Lower', f'RearPaw_{s}', f'RearToes_{s}'] for s, _ in SIDES}
TAIL = ['Tail_Base', 'Tail_01', 'Tail_02', 'Tail_03', 'Tail_04', 'Tail_Tip']
MOVES = [BODY, 'Hips', 'Spine', 'Chest', 'Neck', 'Egyptian_Collar', 'Head', 'Ear_R', 'Ear_L', 'Earring_R', 'Earring_L', 'Pupil_R', 'Pupil_L'] + sum(FRONT.values(), []) + sum(REAR.values(), []) + TAIL
SCALED = ['Eyelids', 'Claws_R', 'Claws_L']
clear_animations()
joints(*(MOVES + SCALED))


def front(p, s, wrist, a=0., yaw=0., pw=.75):
    d = V(wrist) - p.point('Chest', AT[FRONT[s][0]])        # the elbow stays behind the leg, or below it when it reaches forward
    limb(p, *FRONT[s], wrist, rot(a, 0, yaw), (0, -d.z, d.y), pw)


def rear(p, s, ball, a=0., toe=0., yaw=0., out=0.):
    """ball of the foot at a point; a = turn of the metatarsal, toe = turn of the toes, both seen from the ground"""
    u, l, h, b = REAR[s]
    m = rot(a, 0, yaw)
    limb(p, u, l, h, V(ball) + m @ (AT[h] - AT[b]), m, (out, -1, .15), .85)
    p[b] = (V(), m.transposed() @ rot(toe, 0, yaw), 1)


def eyes(p, x, z):
    """x = towards the creature's left, z = up, from -1 to 1"""
    for s, d in SIDES:
        p.add('Pupil_' + s, 0, 0, 0, (.045 * x, .010 * d * x, .028 * z))


def ears(p, back=0., r=0., l=0.):
    p.add('Ear_R', -back, 0, r)
    p.add('Ear_L', -back, 0, l)


SEAT = V((0, -.66, -1.42))
PAWS = {s: AT[FRONT[s][2]] + V((-d * .09, .02, 0)) for s, d in SIDES}
BALLS = {s: V((d * .60, -.02, AT[REAR[s][3]].z)) for s, d in SIDES}


def sit(p, y=0., z=0., pitch=0., yaw=0., bend=0.):
    """seated body; the legs come afterwards"""
    p.add(BODY, -50 + pitch, 0, yaw, SEAT + V((0, y, z)))
    p.add('Spine', 8 + bend, 0, 0)
    p.add('Chest', 5 + bend, 0, 0)


def haunches(p, heel=0.):
    for s, d in SIDES:
        rear(p, s, BALLS[s], -62 + heel, 0, d * 9, d * .35)


def seated_tail(p, w, k=1., up=0.):
    """rests behind the cat, with the tip up, and sways"""
    for i, (n, x) in enumerate(zip(TAIL, (-34, -9, 8, 20, 26, 22))):
        p.add(n, x + up + k * 1.6 * sin(2 * w - .5 * i), k * (6 + 1.8 * i) * sin(w - .55 * i), 0)


TI = 5.


def head(p, pitch, yaw, roll=0.):
    """head levelled whatever the body does; the neck takes part of the turn"""
    p.add('Neck', 0, 0, 0)
    p.add('Egyptian_Collar', 6, 0, yaw * .05)
    base = p.world('Chest')[1]
    want = rot(pitch * .3, 0, yaw * .35) @ rot(6, 0, 0)
    q = base.to_quaternion().slerp(want.to_quaternion(), .72).to_matrix()
    p['Neck'] = (V(), base.transposed() @ q, 1)
    p['Head'] = (V(), q.transposed() @ rot(pitch, roll, yaw), 1)


def idle0(t):
    p = Pose()
    w = 2 * pi * t / TI
    br = sin(3 * w)
    hunt = pulse(t, 2.0, 2.45, 4.0, 4.55)
    bug = track(t, (0, 0), (2.0, 0), (2.3, 14), (2.6, 24), (2.85, 14), (3.1, 20), (3.45, 8), (3.75, 18), (4.05, 8), (4.6, 0), (TI, 0))
    yaw = track(t, (0, 0), (.12, 0), (.65, 26), (1.0, 25), (1.55, -27), (1.95, -25), (2.3, 0), (TI, 0)) + bug
    pit = track(t, (0, 0), (2.0, 0), (2.4, -15), (2.75, -9), (3.05, -16), (3.4, -4), (3.7, -12), (4.0, -4), (4.6, 0), (TI, 0))
    tap = track(t, (0, 0), (3.02, 0), (3.20, 1), (3.40, .1), (3.62, .9), (3.85, 0), (TI, 0))
    sit(p, -.05 * tap, .012 * br, -.8 * br + 2.5 * hunt + 3 * tap, track(t, (0, 0), (.7, 2), (1.6, -2), (2.4, 0), (TI, 0)))
    p.add('Chest', -.9 * br, -3 * hunt, 0)
    haunches(p)
    front(p, 'R', PAWS['R'])
    up = track(t, (0, 0), (2.0, 0), (2.6, 1), (3.9, 1), (4.6, 0), (TI, 0))
    held = V((.42, -1.62, 2.02))
    reach = V((.40, -2.30, 2.42)) if t < 3.4 else V((.62, -2.22, 2.10))
    q = PAWS['L'].lerp(held, up) + (reach - held) * tap + V((0, -.30 * sin(pi * up), 0))
    front(p, 'L', q, track(t, (0, 0), (2.0, 0), (2.25, 34), (2.65, 20), (3.02, 8), (3.14, -28), (3.24, 30), (3.42, 6), (3.55, -24), (3.68, 34), (3.95, 20), (4.3, 26), (4.6, 0), (TI, 0)), 0)
    head(p, pit + .8 * br, yaw, track(t, (0, 0), (2.1, 0), (2.6, 7), (3.2, -5), (3.7, 6), (4.4, 0), (TI, 0)))
    eyes(p, track(t, (0, 0), (.1, 0), (.35, 1), (1.05, .7), (1.35, -1), (1.95, -.7), (2.15, .9), (2.5, 1), (2.8, .1), (3.1, .8), (3.4, -.4), (3.75, .9), (4.1, 0), (TI, 0)), track(t, (0, 0), (2.0, 0), (2.2, 1), (2.7, .4), (3.05, 1), (3.4, -.4), (3.7, .8), (4.2, 0), (TI, 0)))
    tw = lambda *a: sum(pulse(t, x, x + .06, x + .09, x + .22) for x in a)
    ears(p, -5 * hunt, 14 * tw(1.15, 1.4, 4.2), -14 * tw(1.25, 2.1))
    for s, d in SIDES:
        p.add('Earring_' + s, 5 * sin(3 * w - 1), 4 * sin(2 * w), 0)
    seated_tail(p, 2 * w)
    p['Claws_R'], p['Claws_L'] = (V(), ID, 0), (V(), ID, .8 * pulse(t, 2.9, 3.05, 3.75, 3.95))
    return p


def idle(t):
    p = idle0(t)
    blink(p, 'Eyelids', t, (.45, 1.28, 1.95, 4.35), .12)
    return p


TS, STRIDES = 1., 2


def foot(u, a, b, st, lift):
    """gallop stride of one paw: on the ground from a to b during st, then through the air. Gives y, z, share of the swing"""
    if u < st:
        return a + (b - a) * u / st, 0., 0.
    q = (u - st) / (1 - st)
    return track(q, (0, b), (.12, b + .10), (.75, a - .14), (1, a)), lift * sin(pi * q) ** .8, q


def run0(t):
    p = Pose()
    c = STRIDES * t / TS
    w = 2 * pi * c
    g = cos(w - 2 * pi * .92)                               # +1 gathered, -1 stretched
    p.add(BODY, -9 * g + 2, 1.2 * sin(w), 0, (0, -.10 * g, -.10 + .11 * cos(w - 2 * pi * .42)))
    p.add('Spine', 15 * g, 0, 1.5 * sin(w))
    p.add('Chest', 4 * g - 2, 0, -1.5 * sin(w))
    for s, d in SIDES:
        y, z, q = foot((c - (0 if d > 0 else .09)) % 1, -.72, .86, .34, .50)
        up = q > 0
        a = track(q, (0, 38), (.2, 66), (.55, 14), (.85, -14), (1, -8)) if up else track((c - (0 if d > 0 else .09)) % 1 / .34, (0, -8), (.4, 2), (1, 38))
        toe = track(q, (0, 24), (.2, 74), (.6, 34), (.9, -8), (1, 0)) if up else track((c - (0 if d > 0 else .09)) % 1 / .34, (0, 0), (.7, 0), (1, 24))
        b = AT[REAR[s][3]]
        rear(p, s, b + V((-d * .06, y - .10, z + .42 * max(0, sin(rad(toe))) - .02 * 0)), a, toe)
        u = (c - (.46 if d > 0 else .56)) % 1
        y, z, q = foot(u, -.92, .66, .34, .56)
        a = track(q, (0, 26), (.28, 70), (.6, 44), (.88, -10), (1, 0)) if q else track(u / .34, (0, 0), (.7, 0), (1, 26))
        front(p, s, AT[FRONT[s][2]] + V((-d * .06, y + .05, z + .46 * max(0, sin(rad(a))))), a)
    head(p, 3 + 2 * sin(w - .8), 1.2 * sin(w))
    eyes(p, 0, 0)
    ears(p, 20 + 3 * sin(w - 1), 5, -5)
    for s, d in SIDES:
        p.add('Earring_' + s, -10 + 7 * sin(w - 1.4), 0, 0)
    for i, (n, x) in enumerate(zip(TAIL, (-26, -14, -4, 6, 10, 10))):
        p.add(n, x + (3.5 + 1.2 * i) * sin(w - 1.2 - .5 * i), 3.5 * sin(2 * pi * t / TS - .5 * i), 0)
    hide(p, ['Claws_R', 'Claws_L'])
    return p


def run(t):
    p = run0(t)
    blink(p, 'Eyelids', t, (.55,), .11)
    return p


TA, HIT = .75, .35


def attack0(t):
    p = Pose()
    q = lambda *v: track(t, (0, 0), *v, (TA, 0))
    sit(p, q((.12, .16), (.17, .14), (HIT, -.42), (.43, -.38), (.60, -.08)), q((.12, -.10), (.20, -.04), (HIT, .12), (.45, .08), (.60, 0)), q((.12, -5), (.18, -7), (HIT, 19), (.43, 17), (.60, 3)), 0, q((.12, 3), (HIT, 1), (.60, 0)))
    haunches(p, q((.18, 0), (HIT, 30), (.43, 27), (.60, 4)))
    for s, d in SIDES:
        r = PAWS[s]
        way = track(t, (0, r), (.12, V((d * .34, -1.45, 1.62))), (.19, V((d * .38, -1.30, 2.32))), (.27, V((d * .30, -2.30, 2.40))), (HIT, V((d * .24, -3.02, 1.92))), (.45, V((d * .24, -2.92, 1.74))), (.58, V((d * .32, -1.70, .95))), (.69, r), (TA, r))
        front(p, s, way, track(t, (0, 0), (.12, 40), (.19, 8), (.27, -34), (HIT, -8), (.45, 14), (.58, 34), (.69, 0), (TA, 0)))
        p['Claws_' + s] = (V(), ID, 1.35 * pulse(t, .08, .20, .46, .60))
        p.add('Earring_' + s, 5 * sin(-1) + 22 * sin(2 * pi * t / TA * 2) * sin(pi * t / TA) ** 2, 0, 0)
    head(p, q((.12, 7), (.20, 4), (HIT, 9), (.45, 6), (.62, 0)), 0)
    eyes(p, 0, 0)
    ears(p, 26 * pulse(t, .03, .14, .46, .66), 6 * pulse(t, .03, .14, .46, .66), -6 * pulse(t, .03, .14, .46, .66))
    seated_tail(p, 0, 1, q((.12, 6), (.20, 6), (HIT, 7), (.47, 4), (.62, -1)))
    return p


def attack(t):
    p = attack0(t)
    blink(p, 'Eyelids', t, (.55,), .11)
    return p


N = 'Sacred_Cat'
result = make_actions('Sacred Cat', [(f'1_{N}_Idle', idle, TI, True), (f'2_{N}_Run', run, TS, True), (f'3_{N}_Attack', attack, TA, False)], MOVES, SCALED)
bpy.data.actions[f'3_{N}_Attack'].pose_markers.new('PawStrike').frame = 1 + round(HIT * FPS)
FEET = [FRONT[s][2] for s, _ in SIDES] + [REAR[s][k] for s, _ in SIDES for k in (2, 3)] + ['Hips'] + TAIL
result['ground'] = [ground(FEET, f'1_{N}_Idle', 6), ground(FEET, f'2_{N}_Run', 2), ground(FEET, f'3_{N}_Attack', 1)]
usar(f'1_{N}_Idle')