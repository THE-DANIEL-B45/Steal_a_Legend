"""Animations of the Sacred Egyptian Cat. 1_..._Idle, 8 s loop: sitting, sways slowly from side to side and licks one paw.
2_..._Run, 1 s loop with two gallop strides. 3_..._Attack, 0.75 s, strikes with the left front paw only, the claws out on that paw (marker PawStrike)."""
FPS = 60
KIT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\_Kit\animation_kit.py"
exec(open(KIT, encoding="utf-8").read())
exec(open(KIT.replace('animation_kit', 'motion_kit'), encoding="utf-8").read())
BODY, SIDES = 'Anim_Corpo', (('R', -1), ('L', 1))
FRONT = {s: [f'FrontLeg_{s}_Upper', f'FrontLeg_{s}_Lower', f'FrontPaw_{s}'] for s, _ in SIDES}
REAR = {s: [f'RearLeg_{s}_Upper', f'RearLeg_{s}_Lower', f'RearPaw_{s}', f'RearToes_{s}'] for s, _ in SIDES}
TAIL = ['Tail_Base', 'Tail_01', 'Tail_02', 'Tail_03', 'Tail_04', 'Tail_Tip']
MOVES = [BODY, 'Hips', 'Spine', 'Chest', 'Neck', 'Egyptian_Collar', 'Head', 'Ear_R', 'Ear_L', 'Earring_R', 'Earring_L', 'Pupil_R', 'Pupil_L'] + sum(FRONT.values(), []) + sum(REAR.values(), []) + TAIL
SCALED = ['Eyelid_R', 'Eyelid_L', 'Claws_R', 'Claws_L', 'Tongue']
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
        p.add('Pupil_' + s, 0, 0, 0, (.045 * x, .020 * d * x, .028 * z))


def wink(p, t, times, d=.12, hold=.03, half=0.):
    """the lids come down from the top of the eyes; half = how closed they rest"""
    f = max([half] + [pulse(t, a, a + d * .4, a + d * .4 + hold, a + d + hold) for a in times])
    for s, _ in SIDES:
        p['Eyelid_' + s] = (V(), ID, V((1, 1, f)) if f > .02 else 0)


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


TI = 8.                                                     # two slow sways, and one bout of licking
LICK, LICKS, STROKE = 2.2, 6, .6                            # start, how many, seconds of each


def head(p, pitch, yaw, roll=0.):
    """head levelled whatever the body does; the neck takes part of the turn"""
    p.add('Neck', 0, 0, 0)
    p['Egyptian_Collar'] = (V(), rot(6, 0, yaw * .05), 1)
    base = p.world('Chest')[1]
    want = rot(pitch * .3, 0, yaw * .35) @ rot(6, 0, 0)
    q = base.to_quaternion().slerp(want.to_quaternion(), .72).to_matrix()
    p['Neck'] = (V(), base.transposed() @ q, 1)
    p['Head'] = (V(), q.transposed() @ rot(pitch, roll, yaw), 1)


def sway(p, x):
    """leans the seated body to one side, with the paws planted; x from -1 (right) to 1 (left)"""
    p.add(BODY, 0, 7.5 * x, 0, (.15 * x, 0, -.03 * x * x))
    p.add('Spine', 0, 3.5 * x, 0)
    p.add('Chest', 0, 2 * x, 0)


def idle0(t):
    p = Pose()
    w = 2 * pi * t / TI
    br = sin(4 * w)
    end = LICK + LICKS * STROKE
    up = pulse(t, LICK - 1., LICK - .05, end, end + 1.05)                # the paw is at the mouth
    busy = pulse(t, LICK - .8, LICK, end - .1, end + .7)
    u = (t - LICK) / STROKE
    on = LICK <= t <= end
    out = track(u % 1, (0, 0), (.22, 1), (.62, 1), (.90, 0), (1, 0)) if on else 0
    nod = track(u % 1, (0, 0), (.24, 5), (.68, -5), (1, 0)) if on else 0
    slip = track(u % 1, (0, 0), (.22, -1), (.66, 1), (1, 0)) if on else 0    # the tongue runs from the middle of the paw to the toes
    side = sin(2 * w)
    sit(p, 0, .012 * br, -.8 * br + 2 * up)
    sway(p, side * (1 - .25 * up) - .35 * up)
    p.add('Chest', -.9 * br, 0, 0)
    haunches(p)
    front(p, 'R', PAWS['R'])
    yaw, pit, roll = 13 * side * (1 - busy), 17 * busy, 4 * side * (1 - busy)
    yaw, roll = yaw + 13 * busy, roll + 9 * busy
    head(p, pit + .6 * br + nod, yaw, roll)
    m, q = p.point('Head', AT['Tongue']), p.world('Head')[1]
    a = track(t, (0, 0), (LICK - 1., 0), (LICK - .6, 34), (LICK - .05, -42), (end, -42), (end + .55, 30), (end + 1.05, 0), (TI, 0))
    turn_ = rot(a, 0, 8 * up)
    held = m + q @ V((.02, -.40, -.16)) - turn_ @ V((0, -.26 - .11 * slip, -.09 - .04 * slip - .10 * max(0, slip)))     # the top of the toes under the tongue
    front(p, 'L', PAWS['L'].lerp(held, up) + V((0, -.45 * sin(pi * up), 0)), a, 8 * up)
    eyes(p, .9 * side * (1 - busy) + .5 * busy, -.8 * busy)
    tw = lambda *a: sum(pulse(t, x, x + .06, x + .09, x + .22) for x in a)
    ears(p, 5 * busy, 14 * tw(.8, 3.3, 7.0), -14 * tw(1.0, 4.6, 7.2))
    for s, d in SIDES:
        p.add('Earring_' + s, 4 * sin(4 * w - 1), -5 * side, 0)
    seated_tail(p, 2 * w, up=.6)
    p['Claws_R'] = p['Claws_L'] = (V(), ID, 0)
    p['Tongue'] = (V(), rot(6 - 10 * out, 0, 0), V((1, out, 1)) if out > .03 else 0)
    p.half = .36 * busy
    return p


def idle(t):
    p = idle0(t)
    wink(p, t, (.55, 1.5, 3.55, 6.9), .14, half=p.half)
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
    hide(p, ['Claws_R', 'Claws_L', 'Tongue'])
    return p


def run(t):
    p = run0(t)
    wink(p, t, (.55,), .11)
    return p


TA, HIT = .75, .35


def attack0(t):
    p = Pose()
    q = lambda *v: track(t, (0, 0), *v, (TA, 0))
    sit(p, q((.12, .16), (.17, .14), (HIT, -.42), (.43, -.38), (.60, -.08)), q((.12, -.10), (.20, -.04), (HIT, .02), (.45, .0), (.60, 0)), q((.12, -5), (.18, -7), (HIT, 17), (.43, 15), (.60, 3)), q((.10, 5), (.20, 9), (HIT, -9), (.44, -10), (.60, -2)), q((.12, 3), (HIT, 1), (.60, 0)))
    p.add('Chest', 0, q((.20, -5), (HIT, 5), (.60, 0)), q((.20, 8), (HIT, -9), (.44, -8), (.60, 0)))
    haunches(p, q((.18, 0), (HIT, 30), (.43, 27), (.60, 4)))
    front(p, 'R', PAWS['R'])
    r = PAWS['L']
    way = track(t, (0, r), (.10, V((.62, -1.25, 1.45))), (.20, V((.98, -1.25, 2.55))), (.27, V((.80, -2.40, 2.65))), (HIT, V((.14, -3.38, 1.92))), (.44, V((-.16, -3.05, 1.20))), (.58, V((.20, -1.70, .72))), (.70, r), (TA, r))
    front(p, 'L', way, track(t, (0, 0), (.10, 36), (.20, -14), (.27, -36), (HIT, -4), (.44, 26), (.58, 30), (.70, 0), (TA, 0)))
    hide(p, ['Claws_R', 'Tongue'])
    p['Claws_L'] = (V(), ID, 1.5 * pulse(t, .06, .17, .47, .60))
    for s, d in SIDES:
        p.add('Earring_' + s, 4 * sin(-1) + 22 * sin(2 * pi * t / TA * 2) * sin(pi * t / TA) ** 2, 0, 0)
    head(p, q((.12, 7), (.20, 4), (HIT, 9), (.45, 6), (.62, 0)), 0)
    eyes(p, 0, 0)
    ears(p, 26 * pulse(t, .03, .14, .46, .66), 6 * pulse(t, .03, .14, .46, .66), -6 * pulse(t, .03, .14, .46, .66))
    seated_tail(p, 0, 1, .6 + q((.12, 9), (.20, 8), (HIT, 7), (.47, 4), (.62, 1)))
    return p


def attack(t):
    p = attack0(t)
    wink(p, t, (.55,), .11)
    return p


N = 'Sacred_Cat'
result = make_actions('Sacred Cat', [(f'1_{N}_Idle', idle, TI, True), (f'2_{N}_Run', run, TS, True), (f'3_{N}_Attack', attack, TA, False)], MOVES, SCALED)
bpy.data.actions[f'3_{N}_Attack'].pose_markers.new('PawStrike').frame = 1 + round(HIT * FPS)
FEET = [FRONT[s][2] for s, _ in SIDES] + [REAR[s][k] for s, _ in SIDES for k in (2, 3)] + ['Hips'] + TAIL
result['ground'] = [ground(FEET, f'1_{N}_Idle', 6), ground(FEET, f'2_{N}_Run', 2), ground(FEET, f'3_{N}_Attack', 1)]
usar(f'1_{N}_Idle')