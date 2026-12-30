"""Animations of the Valkyrie. 1_Valkyrie_Idle, 5 s loop: looks to both sides, lifts the axe to check it (2 to 3 s) and rests it again.
2_Valkyrie_Fly, 1.5 s loop: two wing beats. 3_Valkyrie_Attack, 0.75 s: diagonal cut without leaving the flight (marker AxeImpact);
it starts and ends on the first frame of the flight, not of the idle."""
FPS = 60
KIT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\_Kit\animation_kit.py"
exec(open(KIT, encoding="utf-8").read())
exec(open(KIT.replace('animation_kit', 'motion_kit'), encoding="utf-8").read())
names = lambda *b: sorted(o.name for o in bpy.data.objects if o.name.startswith(b))
from mathutils import Matrix
BODY, SIDES = 'Anim_Corpo', (('R', -1), ('L', 1))
ARM = {s: [f'{n}_{s}' for n in ('UpperArm', 'Forearm', 'Hand')] for s, _ in SIDES}
LEG = {s: [f'{n}_{s}' for n in ('Thigh', 'LowerLeg', 'Foot')] for s, _ in SIDES}
BRAID = {s: [f'Braid_{s}_0{i}' for i in (1, 2, 3)] for s, _ in SIDES}
FANS = ('02', '03', 'Tip')
WING = [f'Wing_{s}_{j}' for s, _ in SIDES for j in ('Root', '01') + FANS]
SKIRT, STRAP, HAIR = names('Skirt_Control_'), names('Strap_'), names('Hair_Strand_')
PLUME, SPARK, ARC = names('Loose_Feather_'), names('Gold_Spark_'), names('Axe_Arc_')
MOVES = [BODY, 'Hips', 'Chest', 'Head', 'Eyebrows', 'Necklace', 'Pauldron_L'] + sum(ARM.values(), []) + sum(LEG.values(), []) + sum(BRAID.values(), []) + WING + SKIRT + STRAP + HAIR
SCALED = ['Eyelids', 'Impact_Flash'] + PLUME + SPARK + ARC
clear_animations()
joints(*(MOVES + SCALED + ['Battle_Axe']))
PLANE = {s: V((.53 * k, -1, 0)).normalized() for s, k in SIDES}
GRIP = AT['Battle_Axe']
K = .0096
AXU = V((-36 * K, -49 * K, 555 * K)).normalized()            # along the handle, up
ELBOW = V((-.9, .6, -.5))
R0 = rot(0, 0, 0)


def stand(p):
    for s, l in LEG.items():
        limb(p, *l, AT[l[2]], ID, (0, -1, 0), .5)


def fan(p, s, k, up, open_, lag=None):
    """wing: up = degrees round the spine (beat), open_: 0 folded, 1 spread"""
    p.turn(f'Wing_{s}_Root', rot(0, 0, k * up) @ turn(PLANE[s], k * 8 * open_))
    p.turn(f'Wing_{s}_01', turn(PLANE[s], k * 29 * open_))
    for j, a in (('02', 8), ('03', 30), ('Tip', 17)):
        p.turn(f'Wing_{s}_{j}', turn(PLANE[s], k * a * open_) @ rot(0, 0, k * (lag(j) if lag else 0)))


TI = 5.


def hold(t):
    return track(t % TI, (0, 0), (1.95, 0), (2.5, 1), (2.95, 1), (3.75, 0), (TI, 0))


FRONT = V((-1.0, -1.28, 3.45))                               # where the hand presents the axe


def idle0(t):
    p = Pose()
    w = 2 * pi * t / TI
    br, h = sin(2 * w), hold(t)
    p.add(BODY, 0, 0, .8 * sin(w), (.03 * sin(w), 0, -.03 + .015 * br))
    p.add('Chest', -1.1 * br - 2 * h, 0, 1.0 * sin(w - .3) + 6 * h, (0, 0, .012 * br))
    look = lambda x: track(x % TI, (0, 0), (.85, 0), (1.35, 26), (1.6, 24), (2.15, -22), (2.9, -20), (3.6, 0), (TI, 0))
    yaw = look(t)
    p.add('Head', .8 * sin(2 * w - .6) + 7 * hold(t - .08), yaw * -.10, yaw)
    p.add('Eyebrows', 0, 0, 0, (0, 0, .016 * (pulse(t, 1.0, 1.3, 1.6, 1.9) + pulse(t, 2.4, 2.6, 2.9, 3.2))))
    stand(p)
    lift = h
    base = AT['Hand_R'] + V((0, 0, .035 * (1 if h > 0 else 0) * min(1, h * 20)))
    way = base.lerp(FRONT, lift) + V((-.12, -.25, .25)) * sin(pi * lift)
    limb(p, *ARM['R'], way, rot(20 * h, 0, 0) @ rot(0, -12 * h, 0) @ rot(0, 0, 26 * h), ELBOW, .7)
    p.add('UpperArm_L', 2 * sin(2 * w - .7) + 9 * hold(t - .1), -5 * hold(t - .1), 0)
    p.add('Forearm_L', -4 + 2 * sin(2 * w - 1.2) - 12 * hold(t - .14), 0, 0)
    p.add('Hand_L', 3 * sin(2 * w - 1.7), 0, 0)
    adj = pulse(t, 3.1, 3.45, 3.6, 4.2)
    for s, k in SIDES:
        q = sin(2 * w - .5)
        fan(p, s, k, -1.5 * q - 5 * adj, .05 * (1 + q) + .13 * adj, lambda j: 1.5 * sin(2 * w - {'02': .8, '03': 1.1, 'Tip': 1.5}[j]) + 4 * (pulse(t, 3.15, 3.4, 3.5, 3.9) - adj))
        d = look(t - .16) - yaw
        for i, n in enumerate(BRAID[s]):
            p.add(n, -1.2 - (1.1 + .5 * i) * sin(2 * w - .5 * i - .4 * k), (1.0 + .6 * i) * sin(w - .6 * i + k), d * .10)
        p.add('Strap_' + s, 1.6 * sin(2 * w - .9), .8 * sin(w + k), 0)
        p.add('Hair_Strand_' + s, 2 * sin(2 * w - 1 + .4 * k), 2 * sin(w), 0)
    for i, n in enumerate(SKIRT):
        p.add(n, .9 * sin(2 * w - .5 * i), .5 * sin(w + i), 0)
    p.add('Necklace', .6 * sin(2 * w - .5), 0, 0)
    return p


def idle(t):
    p = idle0(t)
    blink(p, 'Eyelids', t, (.5, 1.85, 3.3, 4.6), .10)
    hide(p, PLUME + SPARK + ARC + ['Impact_Flash'])
    return p


TF = 1.5
LEAN = 62


def fly0(t, slow=1):
    """slow: sways for each cycle of two beats"""
    p = Pose()
    w, b = 2 * pi * slow * t / TF, 4 * pi * t / TF
    up = lambda lag: cos(b - lag + .35 * sin(b - lag))
    p.add(BODY, LEAN + 2.0 * cos(b - 1.1), 2 * sin(w), 0, (.05 * sin(w), .25, .55 - .16 * sin(b - .5)))
    p.add('Chest', -7 + 1.5 * cos(b - 1.3))
    p.add('Head', -45 - 1.5 * cos(b - 1.7), 0, 1.5 * sin(w))
    for s, k in SIDES:
        fan(p, s, k, -20 + 37 * up(0), 1, lambda j: {'02': 7, '03': 12, 'Tip': 17}[j] * up({'02': .6, '03': .9, 'Tip': 1.15}[j]))
        q = 3 * sin(b - 1 + .8 * k) + 1.5 * sin(w)
        p.add(LEG[s][0], 9 + q + (5 if s == 'L' else 0), -k * 1.5, 0)
        p.add(LEG[s][1], 17 + 1.6 * q + (16 if s == 'L' else 0), 0, 0)
        p.add(LEG[s][2], 34 + q, 0, 0)
        for i, n in enumerate(BRAID[s]):                     # the wind carries them over the shoulder, backwards
            a = b - .8 * i - .4 * k
            p.add(n, (44, 10, 6)[i] + (2.5 + 2 * i) * sin(a), -k * ((9, 4, 3)[i] + (2 + 1.5 * i) * sin(a - .7)), 0)
        p.add('Strap_' + s, 3 + 3 * sin(b - 1.2 + k), 2 * sin(w + k), 0)
        p.add('Hair_Strand_' + s, 10 + 5 * sin(b - .9 + k), -k * 6, 0)
    for i, n in enumerate(SKIRT):
        p.add(n, (3 if '04' not in n else 2) + 2.2 * sin(b - .8 - .5 * i), 0, 0)
    p.add('Necklace', 1.2 * sin(b), 0, 0)
    arm(p, REST + V((0, .02 * sin(b), .03 * sin(b - .6))), AXE_REST)
    p.add('UpperArm_L', -34 + 4 * sin(b - .8), -30 + 5 * sin(w), 0)
    p.add('Forearm_L', -24 + 4 * sin(b - 1.3), 0, 0)
    p.add('Hand_L', 6 * sin(b - 1.8), 0, 0)
    return p


def axis_to(d, roll=0.):
    """turn that takes the handle of the axe to the direction d (space of the chest), then rolls it round itself"""
    d = V(d).normalized()
    return turn(d, roll) @ AXU.rotation_difference(d).to_matrix()


def arm(p, at, tw):
    """right hand at a point and with a turn given in the space of the chest, so that the axe rides with the body"""
    c, q = p.world('Chest')
    limb(p, *ARM['R'], c + q @ (V(at) - AT['Chest']), q @ tw, c + q @ ELBOW - c, .8)


REST = REST0 = V((-1.30, -.55, 3.05))                                # chest space: beside the hip, axe trailing outwards and back
AXE_REST = axis_to((-.62, -.52, .58), -30)


def fly(t):
    p = fly0(t)
    p.size('Eyelids', 0)
    hide(p, SPARK + ARC + ['Impact_Flash'])
    tips = [('Wing_L_03', (1.6, 1.1, 3.2)), ('Wing_R_Tip', (-1.9, 1.2, 3.1)), ('Wing_R_03', (-1.5, 1.1, 3.2)), ('Wing_L_Tip', (1.9, 1.2, 3.1))]
    for j, n in enumerate(PLUME):
        d = (j * 3 % 8) * TF / 8
        stream(p, [n], (t - d) % TF, TF, lambda q, e=tips[j % 4]: fly0((q + d) % TF).point(*e), (0, 3.0, -.4), 1.1, .95, 10 + j, (.5, .4, .4), 1.2, align=True)
    return p


TA, HIT = .75, .27


def held(u, edge_):
    """turn of the axe with the handle along u and the edge towards edge_ (space of the chest)"""
    def base(a, b):
        a = V(a).normalized()
        b = (V(b) - a * a.dot(V(b))).normalized()
        return Matrix((a, b, a.cross(b))).transposed()
    return (base(u, edge_) @ base(AXU, (-.72, -.69, 0)).transposed()).to_quaternion()


Q0 = AXE_REST.to_quaternion()
QS = [held((-.42, .55, .75), (.25, -.75, .62)), held((.05, -.95, .30), (.50, -.25, -.83)), held((.66, -.42, -.62), (.45, .85, -.10))]


def swing(t):
    """wind up, one curved cut from the first pose to the third, close to the second, and back"""
    if t < .15:
        return Q0.slerp(QS[0], ease(0, .15, t)).to_matrix()
    if t < .40:
        x = (t - .15) / .25
        x = x * x * (3 - 2 * x) * .6 + x * .4
        return QS[0].slerp(QS[1], x).slerp(QS[1].slerp(QS[2], x), x).to_matrix()
    return QS[2].slerp(Q0, ease(.42, .73, t)).to_matrix()


def attack0(t):
    p = fly0(t, 2)
    q = lambda *v: track(t, (0, 0), *v, (TA, 0))
    p.add(BODY, q((.14, -5), (.30, 6), (.45, 4)), 0, q((.14, -9), (.32, 9), (.45, 7)), (0, q((.14, .12), (.30, -.32), (.45, -.24)), q((.14, .10), (.30, -.05))))
    p.add('Chest', q((.14, -5), (.31, 7), (.45, 5)), 0, q((.14, -24), (.33, 30), (.45, 26)))
    p.add('Head', q((.14, 6), (.31, -8), (.45, -6)), 0, q((.14, 26), (.33, -26), (.45, -22)))
    REST = REST0 + V((0, .02 * sin(4 * pi * t / TF), .03 * sin(4 * pi * t / TF - .6)))
    at = path(t, (0, REST), (.14, (-1.15, -.45, 4.75)), (.20, (-1.15, -1.15, 4.75)), (HIT, (-.55, -1.75, 3.9)), (.34, (.30, -1.45, 2.95)), (.44, (.38, -1.30, 2.85)), (.60, (-.75, -1.10, 2.95)), (TA, REST))
    arm(p, at, swing(t))
    p.add('UpperArm_L', q((.14, -24), (.31, 26), (.45, 22)), q((.14, 8), (.31, -8)), 0)
    p.add('Forearm_L', q((.14, -10), (.31, -14), (.45, -12)), 0, 0)
    for s, kk in SIDES:
        for i, n in enumerate(BRAID[s]):
            p.add(n, track(t - .02 * i, (0, 0), (.14, 6), (.31, -8), (.46, 3), (TA - .06, 0)), track(t - .02 * i, (0, 0), (.14, -7), (.31, 9), (.46, -3), (TA - .06, 0)), 0)
        p.add(LEG[s][0], q((.14, -kk * 6), (.32, kk * 8), (.46, kk * 6)), 0, 0)
        p.add('Strap_' + s, q((.14, 4), (.31, -5), (.45, 3)), 0, 0)
    for n in SKIRT:
        p.add(n, q((.14, 3), (.31, -3), (.45, 2)), 0, 0)
    return p


HEADP = GRIP + AXU * 1.80 + V((-.72, -.69, 0)) * .72          # middle of the edge


def edge(t):
    p = attack0(t)
    a, q = p.world('Hand_R')
    return a + q @ (HEADP - AT['Hand_R'])


T0, T1 = .165, .375
CUT = [edge(T0 + (T1 - T0) * i / 24) for i in range(25)]


def cut(x):
    x = max(0, min(1, x)) * 24
    i = min(23, int(x))
    return CUT[i].lerp(CUT[i + 1], x - i)


CEN = sum(CUT, V()) / 25


def attack(t):
    p = attack0(t)
    p.size('Eyelids', 0)
    hide(p, PLUME)
    for j, n in enumerate(ARC):                              # each piece stays where the edge went through, and fades
        x = (j + .5) / len(ARC)
        a, b = cut(x - .5 / len(ARC)), cut(x + .5 / len(ARC))
        z = (b - a).normalized()
        o = cut(x) - CEN
        o = (o - z * o.dot(z)).normalized()
        m = V((o.x, o.y, o.z)), z.cross(o)
        r = Matrix((m[0], m[1], z)).transposed()
        dt = t - (T0 + (T1 - T0) * x)
        s = ease(-.005, .02, dt) * (1 - ease(.06, .19, dt))
        w = sin(pi * (.12 + .80 * x))
        p[n] = (cut(x) - AT[n], r, V((s * w * 1.1, max(s, 0) * .9, (b - a).length / 1.24 * 1.55 * (1 if s > 0 else 0))) if s > 1e-3 else 0)
    at = cut(.55)
    g = track(t, (HIT - .02, 0), (HIT + .04, 1.15), (HIT + .12, .9), (HIT + .15, 0))
    p['Impact_Flash'] = (at - AT['Impact_Flash'], rot(0, 160 * t, 0), g)
    burst(p, SPARK, t, HIT - .02, at, lambda j, z: (z.uniform(-6, 7), z.uniform(-7, 0), z.uniform(-6, 5)), .36, 1.4, 4, 3, 3)
    burst(p, PLUME[:5], t, HIT, at + V((0, .6, .2)), lambda j, z: (z.uniform(-4, 4), z.uniform(-1, 4), z.uniform(-1, 3)), .42, 1.0, 6, 3, 3)
    return p


result = make_actions('Valkyrie', [('1_Valkyrie_Idle', idle, TI, True), ('2_Valkyrie_Fly', fly, TF, True), ('3_Valkyrie_Attack', attack, TA, False)], MOVES, SCALED)
result['seam 3_Valkyrie_Attack'] = (seam(fly0(0), attack0(0), MOVES), seam(fly0(0), attack0(TA), MOVES), 'with the flight')
bpy.data.actions['3_Valkyrie_Attack'].pose_markers.new('AxeImpact').frame = 1 + round(HIT * FPS)
FEET = ['Foot_R', 'Foot_L']
result['ground'] = [ground(FEET, '1_Valkyrie_Idle', 6), ground(['Battle_Axe'], '1_Valkyrie_Idle', 6), ground(FEET + ['Battle_Axe'], '2_Valkyrie_Fly', 4), ground(FEET + ['Battle_Axe'], '3_Valkyrie_Attack', 2)]
usar('1_Valkyrie_Idle')