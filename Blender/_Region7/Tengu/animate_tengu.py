"""Animations of the Tengu. 1_Tengu_Idle, 3 s loop: balances on the left leg while both fists draw slow circles.
2_Tengu_Run, 0.8 s loop: short quick steps, fists in guard. 3_Tengu_Attack, 0.7 s: pivots and gives one straight right punch (marker KarateStrike)."""
FPS = 60
KIT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\_Kit\animation_kit.py"
exec(open(KIT, encoding="utf-8").read())
exec(open(KIT.replace('animation_kit', 'motion_kit'), encoding="utf-8").read())
names = lambda *b: sorted(o.name for o in bpy.data.objects if o.name.startswith(b))
BODY, TORSO, HEAD, SIDES = 'Anim_Corpo', 'Torso', 'Head', (('R', -1), ('L', 1))
ARM = {s: [f'{n}_{s}' for n in ('UpperArm', 'Forearm', 'Hand')] for s, _ in SIDES}
LEG = {s: [f'{n}_{s}' for n in ('Thigh', 'Shin', 'Foot')] for s, _ in SIDES}
PANEL = {'R': 'Right_Vest_Panel', 'L': 'Left_Vest_Panel'}
HAIR, STREAK = ['Hair_01', 'Hair_02', 'Hair_03', 'Hair_04'], names('Punch_Streak_')
LIDS = ['Eyelid_L', 'Eyelid_R']
MOVES = [BODY, 'Hips', TORSO, HEAD, 'Beard', 'Vest_Skirt', 'Wing_L', 'Wing_R', 'White_Cord_L', 'White_Cord_R', 'Eyebrow_L', 'Eyebrow_R', 'Mustache_L', 'Mustache_R'] + list(PANEL.values()) + sum(ARM.values(), []) + sum(LEG.values(), []) + HAIR
FX = STREAK + ['Punch_Ring']
SCALED = LIDS + ['UpperArm_R', 'UpperArm_L', 'Hand_R', 'Hand_L'] + FX
clear_animations()
joints(*(MOVES + SCALED))
K = .0115
P = lambda dx, sx, gy: V((dx * K, (sx - 985) * K, (753 - gy) * K))


def axes(d, u):
    d = V(d).normalized()
    u = V(u) - d * V(u).dot(d)
    u.normalize()
    return Matrix((d, u, d.cross(u))).transposed()


def fist(s, d, u=(0, 0, 1)):
    """turn of a hand so that the fist points along d and the thumb looks towards u"""
    return axes(d, u) @ axes(AT[ARM[s][2]] - AT[ARM[s][1]], (0, -1, 0)).transposed()


def arm(p, s, k, at, d, u=(0, 0, 1), pole=(.8, .5, -.5)):
    """fist to a point; at, d, u and the elbow are in the space of the torso. The arm stretches a little when the point is far"""
    a, r = p.world(TORSO)
    up, low, hand = ARM[s]
    base = a + r @ (AT[up] - AT[TORSO])
    to = a + r @ (V(at) - AT[TORSO])
    big = max(1, (to - base).length / (((AT[low] - AT[up]).length + (AT[hand] - AT[low]).length) * .985))
    limb(p, up, low, hand, base + (to - base) / big, r @ fist(s, d, u), r @ V((k * pole[0], pole[1], pole[2])), 1)
    p[up] = (p[up][0], p[up][1], big)
    p[hand] = (p[hand][0], p[hand][1], 1 / big)


def leg(p, s, at, m=ID, out=.12):
    limb(p, *LEG[s], V(at), m, (out * (1 if s == 'L' else -1), -1, .1), 1)


def soft(p, f, a=1.):
    """cords, vest, wings, beard and hair follow with a delay. f(delay): about -1 to 1"""
    p.add('Vest_Skirt', 1.5 * a * f(.08))
    for s, k in SIDES:
        p.add('White_Cord_' + s, 2.5 * a * f(.10), 0, k * 1.5 * a * f(.14))
        p.add(PANEL[s], 2.5 * a * f(.08))
        p.add('Wing_' + s, 1.5 * a * f(.10), 0, k * 2.5 * a * f(.12))
        p.add('Mustache_' + s, 1.2 * a * f(.08), k * 1.2 * a * f(.12))
    p.add('Beard', 2.0 * a * f(.10))
    for i, n in enumerate(HAIR):
        p.add(n, 1.0 * a * f(.08 + .03 * i))


L0, R0 = AT[LEG['L'][2]], AT[LEG['R'][2]]
STANCE = V((.30, .0, L0.z))                                  # the foot that holds the weight
KNEE = V((-.56, -.62, 1.12))                                 # the raised one
TI = 3.
WI = 2 * pi / TI


def circle(k, a):
    """fist on its circle, in front of the chest"""
    return V((k * (.80 + .27 * cos(a)), -1.10 - .10 * sin(a), 2.56 + .33 * sin(a)))


def idle0(t):
    p, w = Pose(), WI * t
    b = sin(2 * w)
    p.add(BODY, -1.0 + .6 * b, 3.5 + 1.1 * sin(w + .5), -4 + 1.5 * sin(w), (.20 + .022 * sin(w + .5), .02 + .012 * sin(2 * w), -.045 + .018 * b))
    p.add('Hips', 0, .8 * sin(w + .4), 0)
    p.add(TORSO, 1.2 * sin(2 * w - .5), -2.4 - .9 * sin(w + .2), 5 * sin(w - .3))
    look = track(t % TI, (0, 0), (.9, 0), (1.25, 17), (1.95, 17), (2.35, 0), (TI, 0))
    p.add(HEAD, 1.5 + 1.2 * sin(2 * w - .9), -1.0 - .6 * sin(w - .4), 4 - 5 * sin(w - .3) + look)
    for s, k in SIDES:
        p.add('Eyebrow_' + s, 0, k * -1.2 * pulse(t, 1.1, 1.3, 1.8, 2.1))
    leg(p, 'L', STANCE, rot(0, 0, 8))
    leg(p, 'R', KNEE + V((.012 * sin(w), .02 * sin(w - .6), .035 * sin(2 * w - .4))), rot(20 + 3 * sin(2 * w - .8), 0, -6), .25)
    p.add('Right_Vest_Panel', -24)
    for s, k in SIDES:
        a = w + (0 if k > 0 else pi) + .4
        c = circle(k, a if k > 0 else -a + pi)
        arm(p, s, k, c, (-k * .30, -1, .25 + .2 * sin(a)), (k * .15, .2, 1), (.9, .25, -.55))
    soft(p, lambda d: .55 * sin(2 * w - 2 * WI * d) + .3 * sin(w - WI * d))
    return p


def idle(t):
    p = idle0(t)
    for n in LIDS:
        blink(p, n, t, (.55, 2.12), .10)
    hide(p, FX)
    return p


TR, ST = .8 / 2 * 2, .30
STRIDE = .80


def step(x):
    """foot along the run: (back, height, pitch); x = 0 when it lands"""
    x %= 1
    if x < ST:
        q = x / ST
        return -.5 * STRIDE + STRIDE * q, 0, 14 * ease(.6, 1, q)
    q = (x - ST) / (1 - ST)
    v = STRIDE * (1 - ST) / ST
    h = lambda a, b, c, d: (2 * q ** 3 - 3 * q * q + 1) * a + (q ** 3 - 2 * q * q + q) * c + (3 * q * q - 2 * q ** 3) * b + (q ** 3 - q * q) * d
    return h(.5 * STRIDE, -.5 * STRIDE, v * .35, v * .25), .20 * sin(pi * q) ** 1.2 * (1.1 - .2 * q), 14 * (1 - ease(0, .2, q)) + 52 * sin(pi * q) * (1 - .55 * q) - 9 * ease(.75, .92, q) * (1 - ease(.92, 1, q))


def run0(t):
    p = Pose()
    x = t / TR
    w = 2 * pi * x
    b = cos(2 * w - 2 * pi * ST + pi)                        # lowest in the middle of each step
    p.add(BODY, 13, 2.0 * cos(w - .9), 5 * sin(w + .3), (.03 * cos(w - .9), -.04, -.055 + .055 * b))
    p.add(TORSO, 1.4 * cos(2 * w - 2.6), 0, -9 * sin(w + .3))
    p.add(HEAD, -11 - 1.0 * cos(2 * w - 2.9), -1.2 * cos(w - .9), 4 * sin(w + .3))
    for s, k in SIDES:
        f, h, pit = step(x + (0 if k > 0 else .5))
        c = AT[LEG[s][2]]
        r = abs(sin(rad(pit))) * (.62 if pit > 0 else .45)
        leg(p, s, V((k * .42, c.y + f - .06, c.z + h + r)), rot(pit, 0, k * 5), .1)
        g = -k * sin(w + .1)                                 # arm forwards with the opposite foot
        arm(p, s, k, V((k * (.74 - .10 * g), -.98 - .24 * g, 2.42 + .16 * g)), (-k * .35, -1, .45 + .15 * g), (k * .1, .3, 1), (.9, .5, -.4))
        p.add(PANEL[s], -9 + 9 * sin(w + (0 if k > 0 else pi) + 1.2))
    soft(p, lambda d: cos(2 * w - 2.2 - 2 * pi * 2 * d / TR), 1.5)
    p.add('Vest_Skirt', 7)
    p.add('Beard', 5)
    for s, k in SIDES:
        p.add('White_Cord_' + s, 5)
    return p


def run(t):
    p = run0(t)
    for n in LIDS:
        p.size(n, 0)
    hide(p, FX)
    return p


TA, HIT = .70, .30
PLANT = V((-.62, -.02, R0.z))
GUARD = {s: circle(k, (.4 if k > 0 else -(pi + .4) + pi)) for s, k in SIDES}


def attack0(t):
    if t <= 0 or t >= TA:
        return idle0(0)
    q = lambda a, *v: track(t, (0, a), *v, (TA, a))
    p = Pose()
    s0 = sin(.5)
    p.add(BODY, q(-1.0, (.10, -3), (.17, 0), (HIT, 9), (.46, 8), (.60, -1)), q(3.5 + 1.1 * s0, (.10, 0), (.5, 0)), q(-4, (.10, -24), (.16, -20), (HIT - .02, 20), (.36, 22), (.47, 20)), (q(.20 + .022 * s0, (.10, .02), (.45, .0)), q(.02, (.10, .15), (HIT, -.27), (.36, -.28), (.46, -.25)), q(-.045, (.09, -.16), (.17, -.13), (HIT, -.19), (.46, -.18), (.60, -.08))))
    p.add('Hips', 0, q(.8 * sin(.4), (.1, 0), (.5, 0)), 0)
    p.add(TORSO, q(1.2 * sin(-.5), (.10, -2), (HIT, 3), (.46, 3)), q(-2.4 - .9 * sin(.2), (.1, 0), (.5, 0)), q(5 * sin(-.3), (.11, -20), (.17, -18), (HIT - .01, 20), (.36, 22), (.47, 20)))
    # the eyes stay on the target
    a, r = p.world(TORSO)
    want = rot(q(1, (.12, 2), (HIT, 4), (.46, 3)), 0, q(2, (.12, -5), (HIT, 5), (.46, 5)))
    p.turn(HEAD, r.transposed() @ want)
    lift = 1 - pulse(t, .0, .10, .48, .67)
    c = PLANT.lerp(KNEE + V((0, .02 * sin(-.6), .035 * sin(-.4))), lift) + V((0, 0, .10 * sin(pi * lift)))
    c.z = max(c.z, PLANT.z)
    leg(p, 'R', c, rot((20 + 3 * sin(-.8)) * lift, 0, q(-6, (.10, -30), (.17, -30), (HIT, -8), (.47, -8))), .25)
    leg(p, 'L', STANCE, rot(0, 0, q(8, (.10, -10), (.17, -8), (HIT, 14), (.47, 14))), .12)
    p.add('Right_Vest_Panel', -24 * lift)
    # right fist: hip, then straight to the target
    gr, gl = GUARD['R'], GUARD['L']
    side = V((-.98, -.12, 2.02))
    here = lambda v: AT[TORSO] + r.transposed() @ (V(v) - a)   # place in the world, seen from the torso
    far = here((-.16, -2.36, 2.62))
    fwd = r.transposed() @ V((.03, -1, .02))
    x = ease(.155, HIT, t)
    x = x ** 1.35
    at = path(t, (0, gr), (.11, side), (.155, side)) if t < .155 else side.lerp(far, x) if t < HIT else path(t, (HIT, far), (.36, far + V((.02, -.05, 0))), (.47, far), (.60, V((-.86, -1.05, 2.35))), (TA, gr))
    up = path(t, (0, (-.15, .2, 1)), (.11, (-1, 0, .1)), (.16, (-1, 0, .1)), (HIT, (.98, 0, .35)), (.47, (.98, 0, .35)), (TA, (-.15, .2, 1))) if not .155 < t < HIT else V((-cos(pi * x) * 1, 0, .1 + sin(pi * x) + .25 * x))
    d0 = V((.30, -1, .25 + .2 * sin(pi + .4)))
    arm(p, 'R', -1, at, path(t, (0, d0), (.11, (.12, -1, .1)), (.16, (.12, -1, .1)), (HIT, fwd), (.47, fwd), (TA, d0)), up, path(t, (0, (.9, .25, -.55)), (.11, (.5, 1, -.1)), (.2, (.6, .8, -.3)), (HIT, (.7, .3, -.7)), (.47, (.7, .3, -.7)), (TA, (.9, .25, -.55))))
    d1 = V((-.30, -1, .25 + .2 * sin(.4)))
    arm(p, 'L', 1, path(t, (0, gl), (.11, V((.52, -1.42, 2.62))), (.16, V((.52, -1.42, 2.62))), (HIT, V((.72, -.98, 2.40))), (.47, V((.72, -.98, 2.40))), (TA, gl)), path(t, (0, d1), (.11, (-.45, -1, .55)), (HIT, (-.55, -.9, .7)), (.47, (-.55, -.9, .7)), (TA, d1)), (.15, .2, 1), (.9, .25, -.55))
    f = lambda z: track(z, (0, 0), (.10, .8), (.22, -.3), (.33, -1.8), (.42, 1.0), (.52, -.4), (.60, 0))
    e = lambda d: .55 * sin(-2 * WI * d) + .3 * sin(-WI * d)
    soft(p, lambda d: f(t - d * .6) + e(d), 1.)
    for s, k in SIDES:
        p.add('Eyebrow_' + s, 0, k * 3.5 * pulse(t, .02, .12, .45, .66))
    return p


def attack(t):
    p = attack0(t)
    for n in LIDS:
        p.size(n, 0)
    hide(p, FX)
    c, r = p.world('Hand_R')
    c = p.point('Hand_R', AT['Hand_R'] + (AT['Hand_R'] - AT['Forearm_R']).normalized() * 40 * K)
    g = pulse(t, .20, .27, .30, .40)
    for j, n in enumerate(STREAK):                           # short lines behind the fist
        a = 2 * pi * j / 5 + .5
        o = V((cos(a) * .36, .30 + .12 * (j % 2), sin(a) * .36))
        L = (1.0 + .25 * (j % 3)) * g
        p[n] = (c + o - AT[n], ID, V((g, L, g)) if g > .02 else 0)
    x = (t - HIT + .01) / .14
    s = .35 + .75 * (1 - (1 - max(0, min(1, x))) ** 2)
    z = 1 - ease(.45, 1, x) if x > 0 else 0
    p['Punch_Ring'] = (V((c.x, HITY - .10, c.z)) - AT['Punch_Ring'], ID, V((s, max(.02, z), s)) if z > .02 else 0)
    return p


HITY = attack0(HIT).point('Hand_R', AT['Hand_R'] + (AT['Hand_R'] - AT['Forearm_R']).normalized() * 40 * K).y
result = make_actions('Tengu', [('1_Tengu_Idle', idle, TI, True), ('2_Tengu_Run', run, TR, True), ('3_Tengu_Attack', attack, TA, False)], MOVES, SCALED)
bpy.data.actions['3_Tengu_Attack'].pose_markers.new('KarateStrike').frame = 1 + round(HIT * FPS)
result['ground'] = [ground(['Sandal_L', 'Sandal_R'], a, s) for a, s in (('1_Tengu_Idle', 6), ('2_Tengu_Run', 1), ('3_Tengu_Attack', 1))]
result['fist'] = round(HITY, 2)
usar('1_Tengu_Idle')