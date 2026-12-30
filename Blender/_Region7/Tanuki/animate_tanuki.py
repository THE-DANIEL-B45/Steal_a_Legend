"""Animations of the Pot Tanuki. 1_PotTanuki_Idle, 3.2 s loop: the pot rocks gently and the tanuki looks to both sides.
2_PotTanuki_Run, 0.8 s loop: hops with the whole pot. 3_PotTanuki_Attack, 1.1 s: jumps and slams the big tail on the ground (marker TailImpact)."""
FPS = 60
KIT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\_Kit\animation_kit.py"
exec(open(KIT, encoding="utf-8").read())
exec(open(KIT.replace('animation_kit', 'motion_kit'), encoding="utf-8").read())
names = lambda *b: sorted(o.name for o in bpy.data.objects if o.name.startswith(b))
BODY, SIDES = 'Anim_Corpo', (('R', -1), ('L', 1))
TAIL = ['Tail_Base', 'Tail_01', 'Tail_02', 'Tail_03', 'Tail_04', 'Tail_05', 'Tail_Tip']
LEAVES = ['Lid_Leaf', 'Leaf_01', 'Leaf_02', 'Leaf_03']
MOVES = [BODY, 'Tanuki_UpperBody', 'Tanuki_Head', 'Tanuki_Ear_R', 'Tanuki_Ear_L', 'Lid_Hat', 'Tanuki_Paw_R', 'Tanuki_Paw_L', 'Bow_Center', 'Bow_Right', 'Bow_Left', 'Tanuki_Muzzle'] + LEAVES + TAIL
DUST, SOIL = names('Dust_0', 'Dust_1'), names('Soil_')
FX = DUST + SOIL + ['Dust_Ring', 'Shock_Ring', 'Ground_Crack']
SCALED = ['Eyelids', 'Anim_Corpo'] + FX
clear_animations()
joints(*(MOVES + SCALED))
K = .0115
P = lambda dx, sx, gy: V((dx * K, (sx - 941) * K, (752 - gy) * K))
FOOT = 62 * K                                                # radius of the bottom of the pot


def tilt(p, x, y, z=0, loc=(0, 0, 0), squash=0.):
    """leans the whole pot over the edge of its bottom, which stays on the ground. squash: 0.05 = 5% shorter"""
    a = math.hypot(x, y)
    p.turn(BODY, rot(x, y, 0) @ rot(0, 0, z), V(loc) + V((0, 0, FOOT * sin(rad(a)))))
    p.size(BODY, V((1 + squash * .5, 1 + squash * .5, 1 - squash)))


def shake(p, f, lid=1.):
    """leaves, bow, ears and lid follow with a delay; f(delay) = push, about -1 to 1"""
    p.add('Lid_Hat', 1.6 * lid * f(.10), 1.2 * lid * f(.14))
    p.add('Lid_Leaf', 7 * f(.16), 5 * f(.20))
    p.add('Leaf_01', 6 * f(.12), 7 * f(.16))
    p.add('Leaf_02', 6 * f(.13), -7 * f(.17))
    p.add('Leaf_03', 7 * f(.15), -6 * f(.13))
    p.add('Bow_Center', 2.5 * f(.10))
    p.add('Bow_Left', 0, 4 * f(.13), 2 * f(.16))
    p.add('Bow_Right', 0, -4 * f(.13), -2 * f(.16))
    for s, k in SIDES:
        p.add('Tanuki_Ear_' + s, 3 * f(.12), k * 2.5 * f(.15))


TI = 3.2
WI = 2 * pi / TI


def idle0(t):
    p, w = Pose(), WI * t
    r = sin(w) + .16 * sin(3 * w)                            # stops for a moment at each side
    tilt(p, .8 * sin(2 * w + .6), 5.2 * r, 1.5 * sin(w - .5), (.10 * r, 0, 0), .010 * sin(2 * w))
    look = track(t % TI, (0, 0), (.45, 24), (1.05, 24), (1.5, 0), (1.9, -24), (2.55, -24), (3.05, 0), (3.2, 0))
    p.add('Tanuki_UpperBody', 0, -2.0 * sin(w - .3), look * .10, (0, 0, .018 * sin(2 * w)))
    p.add('Tanuki_Head', 1.6 * sin(2 * w - .4) - .08 * abs(look), -2.6 * sin(w - .4) + look * .10, look)
    p.add('Tanuki_Muzzle', 1.2 * pulse(t, 2.05, 2.12, 2.14, 2.24) + 1.2 * pulse(t, 2.24, 2.31, 2.33, 2.45))
    shake(p, lambda d: .45 * sin(2 * WI * (t - d)) + .35 * sin(WI * (t - d)))
    for s, k in SIDES:
        q = pulse(t, *((.70, .78, .82, .96) if k > 0 else (2.2, 2.28, 2.32, 2.46)))
        p.add('Tanuki_Ear_' + s, 10 * q, 0, k * -8 * q)
        z = pulse(t, *((1.45, 1.55, 1.62, 1.75) if k > 0 else (2.75, 2.85, 2.92, 3.05)))
        p.add('Tanuki_Paw_' + s, -9 * z + 1.0 * sin(2 * w + k), 0, k * 1.5 * sin(w - .6))
    wave(p, TAIL, t / TI, 3.6, 1, .38, 'z', -.5, .16)
    wave(p, TAIL, t / TI, 1.4, 2, .35, 'x', .4, .16)
    return p


def idle(t):
    p = idle0(t)
    blink(p, 'Eyelids', t, (.30, 1.42, 1.62, 2.72), .11)
    hide(p, FX)
    return p


TF = .8
UPS, LAND = .15, .65                                         # leaves the ground and lands
G = 26.


def air(t, a, b, g):
    """free fall between two moments"""
    x = max(0, min(b - a, t - a))
    return .5 * g * x * (b - a - x)


def hop0(t):
    p = Pose()
    u = t % TF
    h = air(u, UPS, LAND, G)
    c = track(u, (0, .10), (.05, .085), (.13, -.05), (.24, -.045), (.40, 0), (.62, -.035), (.68, .10), (.74, .125), (.8, .10))
    lean = track(u, (0, 3), (.10, 6), (.22, -7), (.42, 0), (.62, 7), (.70, 5), (.8, 3))
    tilt(p, lean, 0, 0, (0, 0, h), c)
    lag = lambda d: track((u - d) % TF, (0, .6), (.10, .9), (.24, -.9), (.42, -.2), (.60, .6), (.70, 1.4), (.8, .6))
    p.add('Tanuki_UpperBody', .5 * lean, 0, 0, (0, 0, track((u - .02) % TF, (0, -.05), (.10, -.06), (.24, .03), (.45, .06), (.63, .02), (.72, -.075), (.8, -.05))))
    p.add('Tanuki_Head', -3 - 4.5 * lag(.02), 0, 0, (0, 0, .025 * -lag(.03)))
    shake(p, lambda d: 1.5 * lag(d), .9)
    for s, k in SIDES:
        p.add('Tanuki_Paw_' + s, 3 * lag(.04))
        p.add('Tanuki_Ear_' + s, 6 * lag(.08))
    for i, n in enumerate(TAIL):
        z = track((u - .035 * i) % TF, (0, 3), (.12, 5.5), (.30, 1), (.48, -7), (.64, -4), (.74, 5), (.8, 3))
        p.add(n, -z * (.75 + .1 * i), 0, 1.6 * sin(2 * pi * (u / TF) - .5 * i))
    return p


def run(t):
    p = hop0(t)
    p.size('Eyelids', 0)
    hide(p, FX)
    u = t % TF
    for j, n in enumerate(DUST):                             # a puff on each side at every landing
        z = random.Random(j)
        dt = (u - LAND) % TF
        a = 2 * pi * (j + .5) / len(DUST)
        q = dt / .42
        if q < 1:
            d = V((cos(a), sin(a), 0))
            s = .62 * z.uniform(.7, 1.1) * ease(0, .18, q) * (1 - ease(.4, 1, q))
            p[n] = (d * (.72 + 1.0 * (1 - math.exp(-5 * dt))) + V((0, .8 * dt, .14 + .45 * dt)) - AT[n], ID, s if s > .01 else 0)
    return p


TA, OFF_, DOWN, HIT = 1.1, .24, .60, .60


def attack0(t):
    k = 1 - pulse(t, 0, .12, .92, TA)                        # the idle pose fades out and back in
    q0 = idle0(0)
    p = Pose()
    h = air(t, OFF_, DOWN, 54.)
    c = track(t, (0, 0), (.13, .10), (.20, .115), (.27, -.06), (.42, -.02), (.58, -.05), (.635, .155), (.70, .13), (.84, -.025), (.95, .008), (TA, 0))
    lean = track(t, (0, .8 * sin(.6)), (.15, 9), (.22, 9), (.34, 12), (.46, 6), (.58, -11), (.64, -9), (.72, -7), (.90, 1.5), (TA, .8 * sin(.6)))
    tilt(p, lean, 0, 1.5 * sin(-.5) * k, (0, 0, h), c)
    p.add('Tanuki_UpperBody', track(t, (0, 0), (.16, 7), (.40, 5), (.60, -3), (.68, 3), (.9, 0)), -2.0 * sin(-.3) * k, 0, (0, 0, track(t, (0, 0), (.18, -.07), (.38, .06), (.58, .05), (.65, -.09), (.86, .02), (TA, 0))))
    p.add('Tanuki_Head', track(t, (0, 1.6 * sin(-.4)), (.16, 3), (.40, -4), (.58, -2), (.66, 13), (.75, 9), (.92, -3), (TA, 1.6 * sin(-.4))), -2.6 * sin(-.4) * k, track(t, (0, 0), (.18, 9), (.45, 14), (.62, 5), (.9, 0)))
    f = lambda x: track(x, (0, 0), (.14, .8), (.28, -1.4), (.46, .2), (.58, -.6), (.67, 2.2), (.76, -1.0), (.83, .4), (.89, 0))
    shake(p, lambda d: f(t - d) + (.45 * sin(-2 * WI * d) + .35 * sin(-WI * d)) * k, .9)
    for s, z in SIDES:
        p.add('Tanuki_Paw_' + s, 3 * f(t - .03) + 1.0 * sin(z) * k, 0, z * 1.5 * sin(-.6) * k)
        p.add('Tanuki_Ear_' + s, track(t, (0, 0), (.2, -12), (.55, -10), (.68, 12), (.85, -3), (TA, 0)))
    for i, n in enumerate(TAIL):
        l = .012 * i
        # up over the back, then down like a whip: the root leads and the tip closes the blow
        a = track(t - l, (0, 0), (.16, 9), (.26, 13), (.44, 15), (.50, 12), (HIT - .072, STRIKE[i]), (.70, STRIKE[i]), (.86, STRIKE[i] * .45), (.98, 3), (1.028, 0))
        lz = track(t - l, (0, 0), (.3, -LEAN[i]), (HIT - .07, -LEAN[i] * .4), (.72, -LEAN[i] * .4), (1.0, 0))
        r = q0[n][1]
        p.turn(n, rot(a, 0, lz) @ ID.lerp(r, k).to_quaternion().to_matrix() if 0 < k < 1 else rot(a, 0, lz) @ (r if k == 1 else ID))
    return p


STRIKE = [-26, -16, -13, -10, -8, -6, -4]
LEAN = [6, 6, 5, 5, 4, 3, 3]


def tail_low(p):
    """lowest point of the tail in this pose, and where it is"""
    s = p[BODY][2]
    best = None
    for n in TAIL[2:]:
        o = O[n]
        c, q = p.world(n)
        for v in o.data.vertices:
            x = c + q @ v.co
            if best is None or x.z < best.z:
                best = x
    return best


HOLD = tail_low(attack0(HIT + .03))
TI_ = V((HOLD.x, HOLD.y, 0))                                 # TailImpactOrigin


def attack(t):
    p = attack0(t)
    p.size('Eyelids', .0)
    hide(p, FX)
    x = t - HIT
    if x > 0:
        r = lambda T, a, b: a + (b - a) * (1 - (1 - min(1, x / T)) ** 2.4)
        s = r(.34, .35, 1.75)
        g = (1 - ease(.16, .36, x))
        zz = max(.02, min(.9 * s, 1.4) * g)
        p['Dust_Ring'] = (TI_ + V((0, 0, .10 * zz)) - AT['Dust_Ring'], rot(0, 0, 20), V((s, s, zz)) if g > .02 else 0)
        s = r(.24, .3, 2.25)
        g = 1 - ease(.12, .26, x)
        p['Shock_Ring'] = (TI_ - AT['Shock_Ring'], ID, V((s, s, g)) if g > .02 else 0)
        g = ease(0, .05, x) * (1 - ease(.32, .46, x))
        p['Ground_Crack'] = (TI_ - AT['Ground_Crack'], ID, V((1.25 * g, 1.25 * g, 1)) if g > .02 else 0)
        burst(p, DUST, t, HIT, TI_ + V((0, 0, .15)), lambda j, z: (4.6 * cos(.63 * j), 4.6 * sin(.63 * j), z.uniform(1.2, 2.6)), .42, 1.15, 5, .5, 4.5, False, .2)
        burst(p, SOIL, t, HIT, TI_ + V((0, 0, .1)), lambda j, z: (z.uniform(1.6, 3.4) * cos(.52 * j), z.uniform(1.6, 3.4) * sin(.52 * j), z.uniform(4.5, 7.5)), .44, 1.25, 7, 24, .6, True, .08)
    return p


# lets the tail reach the ground: the strike is turned until its lowest point is at z = 0
def reach():
    lo, hi = -14., 14.
    base = STRIKE[:]
    for _ in range(18):
        m = (lo + hi) / 2
        STRIKE[:] = [b + m for b in base]
        if tail_low(attack0(HIT + .03)).z > .0:
            hi = m
        else:
            lo = m
    return round(m, 2)


TURN = reach()
HOLD = tail_low(attack0(HIT + .03))
TI_ = V((HOLD.x, HOLD.y, 0))
result = make_actions('Tanuki', [('1_PotTanuki_Idle', idle, TI, True), ('2_PotTanuki_Run', run, TF, True), ('3_PotTanuki_Attack', attack, TA, False)], MOVES, SCALED)
bpy.data.actions['3_PotTanuki_Attack'].pose_markers.new('TailImpact').frame = 1 + round(HIT * FPS)
result['ground'] = [ground(['Pot_Body'], a, s) for a, s in (('1_PotTanuki_Idle', 6), ('2_PotTanuki_Run', 1), ('3_PotTanuki_Attack', 1))]
result['tail'] = [ground(TAIL, a, s) for a, s in (('1_PotTanuki_Idle', 6), ('2_PotTanuki_Run', 1), ('3_PotTanuki_Attack', 1))]
result['impact'] = (TURN, [round(x, 2) for x in HOLD])
usar('1_PotTanuki_Idle')