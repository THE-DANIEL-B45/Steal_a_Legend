"""Animations of the Crimson Oni.
1_CrimsonOni_Sleep, 5 s loop: sleeps on his feet, leaning on the kanabo that stands in front of him.
2_CrimsonOni_Wake, 0.9 s: wakes with a start, hops back, spins the kanabo in his hand, roars (marker Roar) and ends in the ready pose.
3_CrimsonOni_Attack, 0.8 s: raises the kanabo and slams it on the ground in front of him (marker ClubImpact). Starts and ends in the ready pose.
4_CrimsonOni_Run, 0.5 s loop: heavy strides, in place.
Asleep, he holds the kanabo with the club below the fist; awake, with the club above it: the piece Kanabo_Club turns inside the hand."""
FPS = 60
KIT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\_Kit\animation_kit.py"
exec(open(KIT, encoding="utf-8").read())
exec(open(KIT.replace('animation_kit', 'motion_kit'), encoding="utf-8").read())
import numpy as np
BODY, BELLY, TORSO, HEAD, CLUB = 'Anim_Corpo', 'Belly', 'Upper_Torso', 'Head', 'Kanabo_Club'
SIDES = (('Right', -1), ('Left', 1))
ARM = {s: [f'{n}_{s}' for n in ('UpperArm', 'Forearm', 'Hand')] for s, _ in SIDES}
LEG = {s: [f'{n}_{s}' for n in ('Thigh', 'Shin', 'Foot')] for s, _ in SIDES}
HAIR = ['Hair_Back', 'Hair_Side_Right', 'Hair_Side_Left', 'Hair_Front_Lock_Right', 'Hair_Front_Lock_Left']
CLOTH = ['Tiger_Skirt', 'Tiger_Apron', 'Sash_Strip_Right', 'Sash_Strip_Left', 'Shide_Right', 'Shide_Left']
LIDS = ['Eyelid_Right', 'Eyelid_Left']
MOVES = [BODY, 'Hips', BELLY, TORSO, HEAD, 'Jaw', 'Brow_Right', 'Brow_Left', 'Ear_Right', 'Ear_Left', 'Necklace', CLUB] + sum(ARM.values(), []) + sum(LEG.values(), []) + HAIR + CLOTH
clear_animations()
joints(*(MOVES + LIDS))
K = .0075
P = lambda dx, sx, gy: V((dx * K, (sx - 310) * K, (1090 - gy) * K))
GRIP_R = AT[CLUB] - AT['Hand_Right']                         # from the wrist to the middle of the handle
GRIP_L = P(238, 310, 735) - AT['Hand_Left']                  # where the left hand closes
SOLE = {s: np.array([list(v.co) for v in O['Foot_' + s].data.vertices]) for s, _ in SIDES}
LEN = (AT[ARM['Right'][1]] - AT[ARM['Right'][0]]).length + (AT[ARM['Right'][2]] - AT[ARM['Right'][1]]).length
SLIDE = .9                                                   # awake he holds the handle nearer to its end


def frame3(c, a):
    """axes from the direction of the handle and the one of the forearm"""
    c = V(c).normalized()
    a = V(a) - c * V(a).dot(c)
    a.normalize()
    return Matrix((c, a, c.cross(a))).transposed()


REST = frame3((0, 0, 1), (0, -1, 0)).transposed()


def right(p, grip, c, spin, pole=(-.8, .6, -.6), fall=None):
    """right hand: grip = place of the handle in the world, c = direction of the thumb side of the handle, spin = 0 club below the fist, 1 above"""
    c = V(c).normalized()
    ref = V(fall) if fall else V((.2, c.y * 0 - c.z, c.y))       # a quarter of a turn ahead of the club: it never lines up with it
    ref = (ref - c * ref.dot(c)).normalized()
    a = ref
    for _ in range(4):
        m = frame3(c, a) @ REST
        limb(p, *ARM['Right'], V(grip) - m @ GRIP_R, m, pole, 1)
        d = p.world('Hand_Right')[0] - p.world('Forearm_Right')[0]
        d.normalize()
        a = ref + (d - c * d.dot(c)) * .6                    # the wrist gives in towards the forearm
    p[CLUB] = (V((0, 0, SLIDE * spin)), rot(-180 * spin), 1)


def left(p, at, m, pole=(.8, .6, -.6), grip=False):
    limb(p, *ARM['Left'], V(at) - (m @ GRIP_L if grip else V()), m, pole, 1)


def foot(p, s, x, y, h=0., pitch=0., yaw=0., out=.18):
    """sole over the ground at height h whatever its tilt; x, y = place of the ankle"""
    k = 1 if s == 'Left' else -1
    m = rot(pitch, 0, k * yaw)
    low = float((SOLE[s] @ np.array(m).T)[:, 2].min())
    limb(p, *LEG[s], V((k * x, y, h - low)), m, (k * out, -1, .1), 1)


def lift_club(phi, side=0.):
    """direction of the club: phi 0 = up, 90 = forward, -90 = back"""
    return V((side, -sin(rad(phi)), cos(rad(phi))))


def soft(p, f, a=1.):
    """hair, cloth and necklace follow with a delay; f(delay): about -1 to 1, positive = pushed back"""
    p.add('Hair_Back', 2.6 * a * f(.07), 0, 1.0 * a * f(.13))
    for s, k in SIDES:
        p.add('Hair_Side_' + s, 1.2 * a * f(.05), k * -1.4 * a * f(.08))
        p.add('Hair_Front_Lock_' + s, 3.0 * a * f(.07), k * 1.0 * a * f(.10))
        p.add('Sash_Strip_' + s, -abs(4.0 * a * f(.08)), k * 1.5 * a * f(.12))
        p.add('Shide_' + s, 2.0 * a * f(.10))
    p.add('Tiger_Apron', -abs(2.4 * a * f(.06)))
    p.add('Tiger_Skirt', .9 * a * f(.08))
    p.add('Necklace', .7 * a * f(.04))


FR, FL = AT['Foot_Right'], AT['Foot_Left']
# ================================================================ sleep
TS = 5.
NOD, TIP = 9, 7                                           # how the head hangs: forward and to the side
BASE = V((-1.0, -2.75, 0))                                   # the kanabo stands here
TOP = V((-1.0, -2.62, 6.3))
AXIS = (TOP - BASE).normalized()
H_R, H_L = 4.25, 4.9                                        # height of each hand along the kanabo
TILT = V((0, 0, 1)).rotation_difference(AXIS).to_matrix()
FOOT_CLUB = min((TILT @ v.co).z for v in O[CLUB].data.vertices) + (AXIS * H_R).z     # so the lower edge touches the ground
BASE.z = -FOOT_CLUB
LS = lambda: TILT @ rot(0, 0, -34) @ rot(-90)


def sleep0(t):
    p, w = Pose(), 2 * pi * t / TS
    b = sin(w)                                               # breath
    nod = sin(w - .7)
    p.add(BODY, 7 + .5 * nod, -3.0 + .4 * sin(w + 1), -5, (-.10, -.20, -.10 + .012 * b))
    p.add(BELLY, 3.5 - 1.2 * b)
    p.add(TORSO, 7 - .9 * b + .5 * nod, -3)
    p.add(HEAD, NOD + 2.4 * nod, TIP + .8 * sin(w + .6), 10)
    p.add('Jaw', 3 + 3 * ease(-.2, 1, b))
    foot(p, 'Right', -FR.x, FR.y)
    foot(p, 'Left', FL.x, FL.y)
    right(p, BASE + AXIS * H_R, AXIS, 0, (-1, .3, -.7), (.45, -.9, 0))
    left(p, BASE + AXIS * H_L, LS(), (1, .3, -.7), True)
    for s, k in SIDES:
        p.add('Brow_' + s, 0, k * 5)
        p.add('Ear_' + s, 0, k * (5 + 1.5 * nod))
    soft(p, lambda d: .5 * sin(w - 2 * pi * d * 3 - .8))
    for s, k in SIDES:                                       # the locks hang straight while he leans
        p.add('Hair_Front_Lock_' + s, -16)
        p.add('Sash_Strip_' + s, -8)
    p.add('Tiger_Apron', -7)
    p.add('Hair_Back', -9)
    return p


def sleep(t):
    p = sleep0(t)
    for n in LIDS:
        p.size(n, 1)
    return p


# ================================================================ ready: how he stands awake, between one blow and the next
RG, RPHI, RSIDE = V((-2.42, -.92, 3.85)), -24, -.20
LG, LR = V((2.12, -.62, 3.75)), (-52, 0, -14)
RF = {'Right': (1.02, .42, 0), 'Left': (1.0, -.12, 0)}


def ready():
    p = Pose()
    p.add(BODY, 4, 0, -7, (0, -.03, -.17))
    p.add(BELLY, 1)
    p.add(TORSO, 3, 0, -3)
    p.add(HEAD, -4, 0, 9)
    p.add('Jaw', 3)
    for s, _ in SIDES:
        foot(p, s, RF[s][0], RF[s][1], yaw=8)
    right(p, RG, lift_club(RPHI, RSIDE), 1)
    left(p, LG, rot(*LR))
    for n in LIDS:
        p.size(n, 0)
    return p


# ================================================================ wake
TW, JUMP, ROAR = 1.5, .16, .84                              # the times below are written for 1.5 s
WAKE = .9                                                    # what it really lasts


def wake(t):
    if t <= 0:
        return sleep(0)
    if t >= TW:
        return ready()
    p = Pose()
    s0, s1 = sleep0(0), ready()
    go = lambda a, b: ease(a, b, t)
    air = 4 * max(0, (t - JUMP) / .22) * max(0, 1 - (t - JUMP) / .22) * .22        # hop of fright
    land = pulse(t, .36, .43, .45, .62)
    roar = pulse(t, .74, .84, 1.10, 1.32)
    sh = roar * sin(2 * pi * 14 * t)
    p.add(BODY, track(t, (0, 6.7), (.10, 8.5), (.22, -11), (.42, 6), (.62, 4), (.74, 7), (ROAR, -5), (1.10, -4), (1.34, 6), (TW, 4)) + .4 * sh,
          track(t, (0, -3 + .4 * sin(1)), (.2, 2), (.4, 0)), track(t, (0, -5), (.24, -5), (.5, -12), (.74, -7), (TW, -7)),
          (track(t, (0, -.10), (.3, 0)), track(t, (0, -.20), (.09, -.24), (.30, .16), (.6, .02), (TW, -.03)), track(t, (0, -.10), (.09, -.17), (.20, -.02), (.36, -.12), (.44, -.34), (.62, -.16), (.74, -.24), (ROAR, -.10), (1.10, -.11), (1.34, -.20), (TW, -.17)) + air))
    p.add(BELLY, track(t, (0, 3.5), (.2, -4), (.44, 4), (.62, 1), (ROAR, -5), (1.10, -5), (TW, 1)))
    p.add(TORSO, track(t, (0, 6.65), (.09, 8), (.22, -9), (.44, 6), (.62, 2), (.74, 6), (ROAR, -8), (1.10, -7), (1.34, 5), (TW, 3)) + .5 * sh, track(t, (0, -3), (.2, 0)), track(t, (0, 0), (.45, -8), (.7, -3), (TW, -3)))
    p.add(HEAD, track(t, (0, NOD + 2.4 * sin(-.7)), (.10, NOD + 2), (.19, -14), (.30, -9), (.44, 3), (.74, 6), (ROAR, -19), (1.10, -17), (1.34, -2), (TW, -4)) + .8 * sh,
          track(t, (0, TIP + .8 * sin(.6)), (.18, 5), (.34, 0)), track(t, (0, 10), (.18, 2), (.30, 24), (.46, 22), (.62, 2), (.74, 9), (TW, 9)) + 1.2 * sh)
    p.add('Jaw', track(t, (0, s0_jaw), (.12, 2), (.21, 26), (.36, 16), (.62, 3), (.74, 4), (ROAR, 34), (1.10, 32), (1.34, 5), (TW, 3)) + 1.4 * sh)
    step_ = go(JUMP + .01, .37)
    for s, k in SIDES:
        a = -FR.x if k < 0 else FL.x
        y0 = FR.y if k < 0 else FL.y
        foot(p, s, a + (RF[s][0] - a) * step_, y0 + (RF[s][1] - y0) * step_, max(0, air * 1.05), 26 * pulse(t, .12, .19, .24, .35), 8 * step_)
    # the kanabo: pulled up, spun in the hand, over the shoulder
    spin = go(.30, .56)
    g0 = BASE + AXIS * H_R
    q = path(t, (0, g0), (.10, g0), (.34, (-1.75, -2.0, 5.1)), (.52, (-2.25, -1.55, 5.0)), (.72, (-2.42, -.95, 4.0)), (ROAR, (-2.62, -.72, 4.35)), (1.10, (-2.62, -.72, 4.35)), (TW, RG))
    c0 = AXIS
    c = c0.lerp(lift_club(track(t, (.10, -7), (.34, -10), (.54, 12), (.74, -28), (ROAR, -34), (1.10, -34), (TW, RPHI)), track(t, (.1, 0), (.5, -.12), (TW, RSIDE))), go(.10, .34))
    k_ = go(.10, .40)
    right(p, q, c, spin, V((-1, .3, -.7)).lerp(V((-.8, .6, -.6)), k_), V((.45, -.9, 0)).lerp(V((.2, -1, 0)), k_) if t < .10 else V((.45, -.9, 0)).lerp(V((.2, -c.z, c.y)), k_))
    m = LS().to_quaternion().slerp(rot(*LR).to_quaternion(), go(.10, .42)).to_matrix()
    w0 = BASE + AXIS * H_L - LS() @ GRIP_L
    left(p, path(t, (0, w0), (.09, w0), (.27, (1.75, -1.55, 4.9)), (.46, (2.45, -.75, 4.5)), (.70, (2.25, -.85, 4.1)), (ROAR, (2.75, -.25, 4.15)), (1.10, (2.75, -.25, 4.15)), (TW, LG)), m, V((1, .3, -.7)).lerp(V((.8, .6, -.6)), k_))
    f = lambda z: track(z, (0, 0), (.12, -.6), (.22, 2.6), (.34, -2.8), (.46, 2.2), (.62, -1), (.78, 1.4), (.90, -2.4), (1.12, -1.6), (1.32, 1.4), (TW, 0))
    e = lambda d: .5 * sin(-2 * pi * d * 3 - .8) * (1 - go(0, .3))
    end = go(1.25, TW)
    soft(p, lambda d: f(t - d) * (1 - end) + e(d), 1.5 - .5 * (1 - go(0, .1)))
    down = 1 - go(.08, .30)
    for s, k in SIDES:
        p.add('Hair_Front_Lock_' + s, -16 * down + 9 * land)
        p.add('Sash_Strip_' + s, -8 * down)
        p.add('Brow_' + s, 0, k * track(t, (0, 5), (.10, 5), (.18, 13), (.34, 9), (.60, -5), (1.1, -7), (TW, 0)), 0, (0, 0, .05 * pulse(t, .12, .18, .32, .5)))
        p.add('Ear_' + s, 0, k * track(t, (0, 5 + 1.5 * sin(-.7)), (.10, 5), (.18, -14), (.5, -4), (ROAR, 8), (TW, 0)))
    p.add('Tiger_Apron', -7 * down)
    p.add('Hair_Back', -9 * down)
    for n in LIDS:
        p.size(n, 1 - ease(.10, .15, t))
    return p


s0_jaw = 3 + 3 * ease(-.2, 1, 0)

# ================================================================ blow
TA, HIT = .8, .36


def attack(t):
    if t <= 0 or t >= TA:
        return ready()
    p = Pose()
    q = lambda a, *v: track(t, (0, a), *v, (TA, a))
    p.add(BODY, q(4, (.17, -9), (.23, -9), (HIT, 20), (.47, 19)), 0, q(-7, (.18, -30), (.23, -30), (HIT, 22), (.47, 20)), (q(0, (.2, -.10), (HIT, .10), (.47, .10)), q(-.03, (.18, .22), (HIT, -.62), (.47, -.60)), q(-.17, (.18, -.12), (.25, -.08), (HIT, -.50), (.42, -.54), (.50, -.48))))
    p.add(BELLY, q(1, (.18, -5), (HIT, 8), (.47, 7)))
    p.add(TORSO, q(3, (.18, -8), (.23, -9), (HIT, 14), (.47, 12)), 0, q(-3, (.18, -13), (.23, -13), (HIT, 12), (.47, 11)))
    r = p.world(TORSO)[1]                                    # the eyes stay on the target
    p.turn(HEAD, r.transposed() @ rot(q(4, (.18, -4), (HIT, 14), (.47, 12)), 0, q(-1, (.18, -10), (HIT, 4), (.47, 4))))
    p.add('Jaw', q(3, (.16, 10), (.26, 30), (HIT, 34), (.48, 20)))
    up = sin(pi * ease(.14, HIT - .02, t)) if t < HIT else sin(pi * ease(.50, .76, t))
    st = pulse(t, .14, HIT - .02, .50, .76)                  # the left foot stomps ahead
    foot(p, 'Left', RF['Left'][0], RF['Left'][1] - .75 * st, .42 * up if t < HIT else .16 * up, -14 * up if t < HIT else 8 * up, 8)
    foot(p, 'Right', RF['Right'][0], RF['Right'][1], 0, 24 * pulse(t, .24, HIT, .47, .70), 8 + 10 * pulse(t, .05, .2, .5, .75))
    swing = ease(.225, HIT, t) ** 1.25
    phi = track(t, (0, RPHI), (.18, -98), (.225, -102)) if t < .225 else -102 + 222 * swing if t < HIT else track(t, (HIT, 120), (.40, 118), (.48, 120), (.68, 10), (TA, RPHI))
    a, b, c_, d = V((-2.05, .05, 6.75)), V((-1.95, -1.9, 7.0)), V((-1.65, -3.5, 5.0)), HITG
    x = swing
    bez = a * (1 - x) ** 3 + b * 3 * x * (1 - x) ** 2 + c_ * 3 * x * x * (1 - x) + d * x ** 3
    g = path(t, (0, RG), (.10, (-2.75, -.55, 5.2)), (.19, a), (.225, a)) if t < .225 else bez if t < HIT else path(t, (HIT, d), (.40, d + V((0, 0, .03))), (.48, d), (.64, (-2.0, -1.7, 3.6)), (TA, RG))
    side = q(RSIDE, (.18, -.10), (HIT, .10), (.48, .10))
    fold = pulse(t, .03, .18, .22, HIT)
    right(p, g, lift_club(phi, side), 1, V((-.8, .6, -.6)).lerp(V((-1, .1, .1)), fold))
    left(p, path(t, (0, LG), (.18, (1.75, -1.75, 4.7)), (.24, (1.75, -1.75, 4.7)), (HIT, (2.55, .15, 3.5)), (.48, (2.55, .15, 3.4)), (TA, LG)), rot(q(LR[0], (.18, -80), (HIT, -20), (.48, -20)), 0, LR[2]))
    f = lambda z: track(z, (0, 0), (.14, -1.6), (.26, 2.2), (.36, 2.6), (.46, -2.8), (.58, 1.3), (.70, 0))
    soft(p, lambda d: f(t - d * .8), 1.7)
    p.add('Tiger_Apron', -14 * pulse(t, .2, HIT, .48, .72))
    for s, k in SIDES:
        p.add('Sash_Strip_' + s, -16 * pulse(t, .2, HIT, .48, .72))
        p.add('Brow_' + s, 0, k * -7 * pulse(t, .02, .15, .48, .74))
    for n in LIDS:
        p.size(n, 0)
    return p


HITG = V((-1.55, -3.45, 2.79))

# ================================================================ run
TR, ST, STRIDE = .5, .36, 1.75


def step(x):
    """foot along the run: (back, height, pitch); x = 0 when it lands"""
    x %= 1
    if x < ST:
        q = x / ST
        return -.5 * STRIDE + STRIDE * q, 0, -10 * (1 - ease(0, .22, q)) + 24 * ease(.55, 1, q)
    q = (x - ST) / (1 - ST)
    v = STRIDE * (1 - ST) / ST
    h = (2 * q ** 3 - 3 * q * q + 1) * .5 * STRIDE + (q ** 3 - 2 * q * q + q) * v * .4 - (3 * q * q - 2 * q ** 3) * .5 * STRIDE + (q ** 3 - q * q) * v * .3
    return h, .52 * sin(pi * q) ** 1.3, 24 * (1 - ease(0, .3, q)) + 34 * sin(pi * min(1, q * 1.5)) ** 2 * (q < .67) - 10 * ease(.7, 1, q)


def run(t):
    p = Pose()
    x = t / TR
    w = 2 * pi * x
    b = cos(2 * w - 2 * pi * ST)                             # 1 in the middle of each step, when he sinks
    p.add(BODY, 11 + 1.2 * b, 3.0 * cos(w - .9), 7 * sin(w + .3), (-.07 * cos(w - .9), -.10, -.27 - .085 * b))
    p.add(BELLY, 2 + 2.0 * cos(2 * w - 2 * pi * ST - .9), -1.0 * cos(w - 1.3))
    p.add(TORSO, 4 + 1.4 * cos(2 * w - 2 * pi * ST - .5), -1.6 * cos(w - 1.2), -12 * sin(w + .3))
    r = p.world(TORSO)[1]
    p.turn(HEAD, r.transposed() @ rot(5 + 2.0 * cos(2 * w - 2 * pi * ST - .8), 1.2 * cos(w - 1.2), 2 * sin(w)))
    p.add('Jaw', 11 + 5 * cos(2 * w - 2.6))
    for s, k in SIDES:
        f, h, pit = step(x + (0 if k > 0 else .5))
        foot(p, s, .80, .02 + f, h, pit, 6, .22)
        p.add('Ear_' + s, 0, k * (7 + 2 * cos(2 * w - 2.5)))
        p.add('Brow_' + s, 0, k * -4)
    a, m = p.world(TORSO)
    here = lambda v: a + m @ (V(v) - AT[TORSO])
    g = sin(w + .15)                                         # arms against the legs
    right(p, here((-2.42, -.88 - .30 * g, 4.05 + .10 * g)) + V((0, 0, -.05 * b)), lift_club(-30 + 9 * g + 3 * sin(2 * w - 1), -.22 + .03 * sin(w)), 1)
    left(p, here((2.18 - .10 * abs(g), -.62 + .85 * g, 3.95 - .32 * g)), rot(-62 + 26 * g, 0, -16), (.7, 1, -.3))
    soft(p, lambda d: cos(2 * w - 2 * pi * ST - 2 * pi * 2 * d / TR - 1), 1.5)
    p.add('Hair_Back', 9)
    for s, k in SIDES:
        p.add('Hair_Side_' + s, 4)
        p.add('Hair_Front_Lock_' + s, 3)
        p.add('Sash_Strip_' + s, -20 - 7 * sin(w + (0 if k > 0 else pi) + 1.0))
        p.add('Shide_' + s, -13 - 7 * sin(w + (0 if k > 0 else pi) + 1.0))
    p.add('Tiger_Apron', -20 + 3 * cos(2 * w), 0, 4 * sin(w + .6))
    p.add('Tiger_Skirt', -3, 0, 3 * sin(w))
    for n in LIDS:
        p.size(n, 0)
    return p


S_, W_, A_, R_ = '1_CrimsonOni_Sleep', '2_CrimsonOni_Wake', '3_CrimsonOni_Attack', '4_CrimsonOni_Run'
result = make_actions('Crimson Oni', [(S_, sleep, TS, True), (W_, lambda t: wake(t * TW / WAKE), WAKE, False), (A_, attack, TA, False), (R_, run, TR, True)], MOVES, LIDS)
result['seam ' + W_] = (seam(sleep(0), wake(0), MOVES), seam(ready(), wake(TW), MOVES), 'sleep, then ready')
result['seam ' + A_] = (seam(ready(), attack(0), MOVES), seam(ready(), attack(TA), MOVES), 'ready')
bpy.data.actions[W_].pose_markers.new('Roar').frame = 1 + round(ROAR * WAKE / TW * FPS)
bpy.data.actions[A_].pose_markers.new('ClubImpact').frame = 1 + round(HIT * FPS)
usar(S_)
