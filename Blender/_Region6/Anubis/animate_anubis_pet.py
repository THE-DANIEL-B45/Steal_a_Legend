"""Animations of the Anubis pet. 1_Anubis_Idle, 5 s loop: lies half asleep on its cloud. 2_Anubis_Cloud_Ride, 1.5 s loop: sits and rides.
3_Anubis_Snap, 0.75 s: gets up on one paw and snaps its fingers (marker FingerSnap). Starts and ends lying, like the idle."""
FPS = 60
KIT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\_Kit\animation_kit.py"
exec(open(KIT, encoding="utf-8").read())
exec(open(KIT.replace('animation_kit', 'motion_kit'), encoding="utf-8").read())
names = lambda *b: sorted(o.name for o in bpy.data.objects if o.name.startswith(b))
BODY, SIDES = 'Anim_Corpo', (('R', -1), ('L', 1))
ARM = {s: [f'{n}_{s}' for n in ('UpperArm', 'ForeArm', 'ForePaw')] for s, _ in SIDES}
LEG = {s: [f'{n}_{s}' for n in ('HindLeg', 'HindFoot')] for s, _ in SIDES}
TAIL = ['Tail_Base', 'Tail_01', 'Tail_02', 'Tail_Tip']
SKIRT = ['Skirt_Back', 'Skirt_R', 'Skirt_L', 'Skirt_Apron']
CLOUD = names('Cloud_Core', 'Cloud_Puff_')
GOLD = names('Gold_Particle_')
MOVES = [BODY, 'Cloud_Control', 'Hips', 'Chest', 'Head', 'Ear_R', 'Ear_L', 'Eyebrow_R', 'Eyebrow_L', 'Pupil_R', 'Pupil_L', 'Digit_R', 'Thumb_R', 'Digit_L', 'Thumb_L'] + sum(ARM.values(), []) + sum(LEG.values(), []) + TAIL + SKIRT
SCALED = ['ForePaw_R', 'Digit_R', 'Thumb_R', 'Lash_R', 'Lash_L', 'Snap_Flash', 'Snap_Ring'] + GOLD + CLOUD + names('Eyelid_')
clear_animations()
joints(*(MOVES + SCALED))
REST = {s: rest_dirs(ARM[s][:2], AT[ARM[s][2]]) for s, _ in SIDES}
LIDS = names('Eyelid_')
WAY = {s: list(bpy.data.objects['Lash_' + s]['way']) for s, _ in SIDES}
UP = .22                                                    # everything floats this much above the ground


def arm(p, s, up, lo, hand=(0, 0, 0)):
    """points an arm along two directions, in the space of the chest"""
    point_to(p, ARM[s][:2], REST[s], (up, lo))
    p[ARM[s][2]] = (V(), rot(*hand), 1)


def cloud(p, t, T, beats, z, k=1., tilt=(0, 0, 0)):
    """the cloud bobs and its puffs breathe, each at its own time"""
    w = 2 * pi / T
    p.add('Cloud_Control', *tilt, loc=(0, 0, z + UP))
    for i, n in enumerate(CLOUD):
        a = w * beats * t + 1.9 * i
        s = 1 + .045 * k * sin(a)
        p[n] = (V((.03 * k * sin(a + 1), .03 * k * cos(a), .035 * k * sin(a + 2))), rot(0, 0, 3 * k * sin(a)), V((s, s, 1 + .06 * k * sin(a + 1.4))))


TI = 5.


def lying(t):
    p = Pose()
    w = 2 * pi * t / TI
    br = sin(2 * w)
    bob = .07 * sin(w)
    cloud(p, t, TI, 1, bob, 1, (1.0 * sin(w - .5), 1.2 * sin(w + .8), 0))
    # lies on its belly: the body turns forwards and the head keeps looking ahead
    p.add(BODY, 72, 1.0 * sin(w + .8), 0, (0, .62, .52 + UP + bob))
    p.add('Chest', 4 - 1.2 * br, 0, 0, (0, 0, .012 * br))
    nod = track(t, (0, 0), (1.2, 4), (1.9, 8), (2.15, -1), (2.9, 0), (3.9, 6), (TI, 0))
    p.add('Head', -66 + nod + .8 * sin(2 * w - .5), 8 + 4 * sin(w - .4), 9 + 5 * sin(w), (0, .0, .02))
    arm(p, 'R', (-.62, -.10, .78), (.52, -.30, .80), (-20, 0, -25))
    arm(p, 'L', (.62, -.10, .78), (-.52, -.34, .80), (-20, 0, 25))
    p.add('HindLeg_R', 12 + 2 * sin(w), 0, -10)
    p.add('HindLeg_L', 8 + 2 * sin(w + 1), 0, 12)
    p.add('HindFoot_R', 42, 0, 0)
    p.add('HindFoot_L', 46 + 4 * sin(2 * w), 0, 0)
    tw = lambda *k: sum(pulse(t, a, a + .06, a + .08, a + .18) for a in k)
    p.add('Ear_R', -6 + 3 * sin(w - .6), -5 - 12 * tw(1.0, 1.2), 0)
    p.add('Ear_L', -6 + 3 * sin(w - .9), 5 + 12 * tw(1.45, 3.4), 0)
    for i, n in enumerate(TAIL):
        p.add(n, -16 - 4 * i + 2 * sin(2 * w - .6 * i), 0, (7 + 5 * i) * sin(2 * w - .75 * i))
    for i, n in enumerate(SKIRT):
        p.add(n, 1.2 * sin(2 * w - i), 0, 0)
    for s, d in SIDES:
        p.add('Pupil_' + s, 0, 0, 0, (0, 0, -.02))
        p.add('Eyebrow_' + s, 0, -d * 5, 0, (0, 0, -.02))
    p.add('Digit_R', 4 * sin(w), 0, 0)
    return p


def drowsy(t):
    """how closed the eyes are, 0 to 1: heavy most of the time, open for a moment"""
    return track(t, (0, .42), (.7, .47), (1.0, 1), (1.25, 1), (1.5, .44), (1.75, .58), (1.95, 1), (2.1, 1), (2.25, 0), (2.9, .10), (3.4, .44), (3.8, .50), (4.0, 1), (4.25, 1), (4.5, .42), (TI, .42))


def lids(p, k):
    """k = 0 open, 1 shut: the bands unroll from the top of the eye, one after the other, and the dark edge goes with them"""
    for j, n in enumerate(LIDS):
        f = max(0, min(1, k * len(LIDS) - j))
        p[n] = (V(), ID, V((1, 1, f)) if f > .02 else 0)
    y = max(-.62, 1 - 1.97 * k)                             # a shut eye keeps its line
    out = .045 * ease(.78, .95, k)                          # and there it lies over the lid
    for s, d in SIDES:
        r = [WAY[s][i:i + 5] for i in range(0, len(WAY[s]), 5)]
        q = max(0, min(len(r) - 1.001, (r[0][0] - y) / (r[0][0] - r[1][0])))
        a, b, u = r[int(q)], r[int(q) + 1], q % 1
        x, yy, z, w = [m + (n - m) * u for m, n in zip(a[1:], b[1:])]
        p['Lash_' + s] = (V((x + d * out * .36, yy - out * .93, z)), ID, V((w, w, 1)) if k > .03 else 0)

def idle(t):
    p = lying(t)
    lids(p, drowsy(t))
    stream(p, GOLD, t, TI, lambda q: V((2.0 * sin(9.7 * q), .1 + 1.7 * cos(7.3 * q), .5)), (0, 0, .42), 2.8, .8, 3, (.1, .1, .12), -.02, spin=60)
    hide(p, ['Snap_Flash', 'Snap_Ring'])
    return p


TS = 1.5


def ride0(t):
    p = Pose()
    w = 2 * pi * t / TS
    bob = .11 * sin(w) + .035 * sin(2 * w + .6)
    late = .11 * sin(w - .35) + .035 * sin(2 * w + .2)
    cloud(p, t, TS, 1, bob, 1.6, (6 + 2.5 * cos(w), 2.5 * sin(w + .7), 0))
    p.add(BODY, 13 + 2 * cos(w - .3), 2.0 * sin(w + .4), 0, (0, .30, .62 + UP + late))
    p.add('Chest', 5 + 2 * cos(w - .6), 0, 3 * sin(w))
    p.add('Head', -13 - 3 * cos(w - .8), 7 + 3 * sin(w - .5), 3 * sin(w - .3))
    for s, d in SIDES:
        a = w - (.5 if d > 0 else 0)
        p.add('HindLeg_' + s, -83 + 4 * sin(a), 0, d * 11)
        p.add('HindFoot_' + s, 18 + 8 * sin(a - .5), 0, 0)
        arm(p, s, (d * .62, .18, -.78), (-d * .10, -.80, -.42 + .06 * sin(a)), (-10 + 5 * sin(a - .6), 0, 0))
        p.add('Ear_' + s, 13 + 5 * sin(w - .9 - (.2 if d > 0 else 0)), d * 5, 0)
        p.add('Eyebrow_' + s, 0, d * 22, 0, (d * -.03, 0, -.055 if d < 0 else .03))
        p.add('Pupil_' + s, 0, 0, 0, (d * -.0, 0, .01))
        p.add('Skirt_' + s, -68 + 3 * sin(a), 0, d * 6)
    p.add('Skirt_Apron', -74 + 3 * sin(w - .5), 0, 0)
    p.add('Skirt_Back', 4 + 3 * sin(w - .8), 0, 0)
    for i, n in enumerate(TAIL):
        p.add(n, 6 + 4 * sin(w - .5 * i), 0, (6 + 4 * i) * sin(w - .7 * i))
    return p


def ride(t):
    p = ride0(t)
    lids(p, max(.20, pulse(t, .62, .70, .74, .84)))
    stream(p, GOLD, t, TS, lambda q: V((1.3 * sin(40 * q), 1.5, .5 + .5 * abs(cos(31 * q)))), (0, 2.4, .15), .8, .95, 5, (.3, .3, .2), 0, spin=90)
    hide(p, ['Snap_Flash', 'Snap_Ring'])
    return p


TA, HIT = .75, .22


def attack0(t):
    up = track(t, (0, 0), (.13, 1), (.44, 1), (.70, 0), (TA, 0))
    a, b = lying(0), Pose()
    b.add(BODY, 40, 0, 6, (0, .60, .56 + UP))
    b.add('Chest', -4, 0, 4)
    b.add('Head', -37, 6, -8)
    arm(b, 'L', (.50, -.62, -.32), (.02, -.80, -.30), (-44, 0, 0))
    arm(b, 'R', (-.86, -.42, -.05), (-.46, -.42, .80), (-138, 0, 14))
    b.add('HindLeg_R', 44, 0, -14)
    b.add('HindLeg_L', 40, 0, 16)
    b.add('HindFoot_R', 40)
    b.add('HindFoot_L', 42)
    b.add('Ear_R', -10, -4, 0)
    b.add('Ear_L', -10, 4, 0)
    b.add('Eyebrow_R', 0, -16, 0, (0, 0, .03))
    b.add('Eyebrow_L', 0, 16, 0, (0, 0, -.04))
    for i, n in enumerate(TAIL):
        b.add(n, -4 + 3 * i, 0, 10 - 6 * i)
    b.add('Skirt_Back', 12)
    b.add('Skirt_R', 26)
    b.add('Skirt_L', 26)
    b.add('Skirt_Apron', 30)
    p = blend(a, b, up, MOVES)
    for n in CLOUD:
        p[n] = a[n]
    snap = track(t, (0, 0), (.10, 0), (HIT, 1), (TA, 1))
    kick = pulse(t, HIT - .03, HIT + .02, HIT + .05, HIT + .17)
    p.add('ForePaw_R', -22 * pulse(t, .06, .15, .17, HIT + .01) + 26 * kick, 0, 10 * kick)
    # the digit presses against the thumb, slips and hits the palm
    press = track(t, (0, 0), (.12, 1), (HIT - .03, 1), (HIT + .01, 0), (TA, 0))
    slap = track(t, (0, 0), (HIT - .03, 0), (HIT + .01, 1), (.46, 1), (.62, 0), (TA, 0))
    p.add('Digit_R', 38 * press + 112 * slap, 14 * press, 0)
    p.add('Thumb_R', 44 * press + 6 * slap, 50 * press - 34 * slap, 0)
    big = 1 + .32 * pulse(t, .02, .12, .40, .62)            # cartoon: the paw grows a little, so the snap reads from far
    for n, k in (('ForePaw_R', big), ('Digit_R', 1 + (big - 1) * .8), ('Thumb_R', 1 + (big - 1) * .8)):
        p[n] = (p[n][0], p[n][1], k)
    p.add('Head', 5 * kick, 0, 0)
    return p


def tip(t):
    p = attack0(t)
    return p.point('ForePaw_R', AT['Digit_R'] + V((0, -.12, -.16)))


def attack(t):
    p = attack0(t)
    lids(p, track(t, (0, .42), (.10, .14), (.46, .14), (.68, .42), (TA, .42)))
    at = tip(HIT) + V((0, -.42, .10))
    g = track(t, (HIT - .015, 0), (HIT + .035, 1.15), (HIT + .09, 1.0), (HIT + .17, 0)) if HIT - .015 < t < HIT + .17 else 0
    p['Snap_Flash'] = (at, rot(0, 160 * t, 0), g)
    r = track(t, (HIT, 0), (HIT + .10, .85), (HIT + .22, 1.15), (HIT + .23, 0)) if HIT < t < HIT + .23 else 0
    f = 1 - ease(HIT + .10, HIT + .22, t)
    p['Snap_Ring'] = (at + V((0, -.04, 0)), rot(0, -120 * t, 0), V((r, r * max(f, .02), r)))
    burst(p, GOLD, t, HIT, at, lambda j, z: (z.uniform(-6, 6), z.uniform(-4, 1), z.uniform(-4, 6)), .42, 1.5, 4, 3, 3.5, align=False)
    return p


IDLE = idle(0)
result = make_actions('Anubis', [('1_Anubis_Idle', idle, TI, True), ('2_Anubis_Cloud_Ride', ride, TS, True), ('3_Anubis_Snap', attack, TA, False)], MOVES, SCALED)
bpy.data.actions['3_Anubis_Snap'].pose_markers.new('FingerSnap').frame = 1 + round(HIT * FPS)
result['ground'] = [ground(['Cloud_Core', 'Cloud_Puff_9', 'Cloud_Puff_10'], a, 6) for a in ('1_Anubis_Idle', '2_Anubis_Cloud_Ride', '3_Anubis_Snap')]
usar('1_Anubis_Idle')