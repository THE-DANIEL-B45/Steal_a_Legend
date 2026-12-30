"""Animations of Baihu. 1_Baihu_Idle, 7 s loop: looks left, then right, crouches, raises the head and roars rings of blue light.
2_Baihu_Run, 0.8 s loop, on the ground: bounding run, hind paws first, then the front ones; each paw that lands makes a ripple (markers Paw_BL...).
3_Baihu_Attack, 0.75 s: 0.15 opening the mouth, 0.25 burst (marker MouthBurst), 0.15 spreading, 0.20 back."""
import numpy as np
FPS = 60
KIT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\_Kit\animation_kit.py"
exec(open(KIT, encoding="utf-8").read())
exec(open(KIT.replace('animation_kit', 'motion_kit'), encoding="utf-8").read())
names = lambda *b: sorted(o.name for o in bpy.data.objects if o.name.startswith(b) and o.type == 'MESH')
BODY, SIDES, K = 'Anim_Corpo', (('L', 1), ('R', -1)), .0395
Q = lambda x, y, z: V((x * K, y * K, z * K))
TAIL = ['Tail_Base', 'Tail_01', 'Tail_02', 'Tail_03', 'Tail_Tip']
SMOKE, NEB = names('Cosmic_Smoke_'), names('Nebula_', 'Galaxy_Fragment_')
STAR, DUST, PUFF, RIP = names('Cosmic_Star_'), names('Cosmic_Dust_'), names('Puff_'), names('Ripple_')
RING, BST, BDU, BSK, BNE = names('Roar_Ring_'), names('Burst_Star_'), names('Burst_Dust_'), names('Burst_Streak_'), names('Burst_Nebula_')
BURST = RING + BST + BDU + BSK + BNE + ['Mouth_Glow']
MOVES = [BODY, 'Hips', 'Spine', 'Chest', 'Neck', 'Head_Main', 'Jaw_Lower', 'Tongue', 'Ear_L', 'Ear_R', 'Cheek_Fur_L', 'Cheek_Fur_R', 'Eye_Wisp_L', 'Eye_Wisp_R'] + TAIL
for s, _ in SIDES:
    MOVES += [n + s for n in ('Shoulder_F', 'UpperLeg_F', 'LowerLeg_F', 'Paw_F', 'UpperLeg_B', 'Knee_B', 'LowerLeg_B', 'Paw_B')]
SCALED = ['Eyelids'] + SMOKE + NEB + STAR + DUST + PUFF + RIP + BURST
clear_animations()
joints(*(MOVES + SCALED))
MOUTH = Q(0, -56, 80)
TOE = {'F': (-27, 11), 'B': (27, 11)}                           # tip of the toes and heel, along y


def paw_at(p, k, s, d, foot, pitch=0., meta=0.):
    """k: F or B; foot: how far the paw is from its rest place; pitch: toes down; meta: lean of the long bone of the hind foot"""
    n = k + s
    m = rot(pitch)
    pv = Q(d * 18.5, TOE[k][0] if pitch >= 0 else (-4 if k == 'F' else 50), 0)
    a = pv + V(foot) + m @ (AT['Paw_' + n] - pv)
    if k == 'F':
        limb(p, 'UpperLeg_' + n, 'LowerLeg_' + n, 'Paw_' + n, a, m, (d * .12, 1, 0), .85)
        return
    h = rot(meta)
    limb(p, 'UpperLeg_' + n, 'Knee_' + n, 'LowerLeg_' + n, a + h @ (AT['LowerLeg_' + n] - AT['Paw_' + n]), h, (d * .15, -1, .1), .85)
    p['Paw_' + n] = (V(), h.transposed() @ m, 1)


def fx(p, ns):
    """these pieces were placed in the world: takes the movement of the body out of them"""
    a, q = p.world(BODY)
    for n in ns:
        l, r, s = p[n]
        p[n] = (q.transposed() @ (AT[n] + l - a) + AT[BODY] - AT[n], q.transposed() @ r, s)


def turned(n):
    return V(bpy.data.objects[n].get('axis', (0, -1, .3))).normalized()


AXIS = {}
for n in NEB:                                                   # the axis each galaxy turns on: the direction its flat mesh faces
    v = np.array([q.co for q in bpy.data.objects[n].data.vertices])
    AXIS[n] = V(np.linalg.svd(v - v.mean(0), full_matrices=False)[2][2].tolist())


def aura(p, t, T, k=1., back=0., turns=1, flow=2):
    """the universe keeps moving: ribbons sway, galaxies turn, stars twinkle and curls of smoke run round the body"""
    w = 2 * pi / T
    r = max(1, round(T / 3.5))
    for i, n in enumerate(SMOKE):
        f = 1.7 * i
        g = .4 if 'Floor' in n else 1.
        p.add(n, k * g * 5 * sin(w * r * t + f), k * g * 6 * sin(w * r * t + f + 1.6), k * (22 if 'Floor' in n else 8) * sin(w * r * t + f + .8), V((.10 * sin(w * r * t + f), .14 * sin(w * r * t + f + 2) + back, .10 * sin(w * 2 * r * t + f))) * g * k)
        p.size(n, V((1 + .07 * sin(w * r * t + f), 1 + .10 * sin(w * r * t + f + 1.2) + abs(back) * .4, 1 + .08 * sin(w * r * t + f + 2.4))))
    for i, n in enumerate(NEB):
        p[n] = (V((.08 * sin(w * r * t + i), .10 * cos(w * r * t + 2 * i) + back, .12 * sin(w * r * t + 1.3 * i))), turn(AXIS[n], (120 if 'Nebula' in n else 180) * turns * (2 if T > 2 else 1) * t / T * (-1) ** i), 1 + .12 * sin(w * r * t + 2 * i))
    for i, n in enumerate(STAR):
        q = max(1, round(T / 2)) + i % 2
        p[n] = (V((.12 * sin(w * t * r + i), .12 * cos(w * t * r + i) + back, .20 * sin(w * t * r + 2 * i))), rot(0, 45 * sin(w * r * t + i), 0), .25 + .85 * (.5 + .5 * sin(w * q * t + 2.4 * i)) ** 1.5)
    for i, n in enumerate(DUST):
        q = (t / T * max(1, round(T / 2.4)) + i * .29) % 1
        p[n] = (V((.18 * sin(2 * pi * q + i), .1 * cos(2 * pi * q), (q - .4) * .9)), ID, 1.3 * sin(pi * q))
    for i, n in enumerate(PUFF):
        q = (t / T * flow + i / len(PUFF)) % 1

        def at(q):
            a = 2 * pi * (1.15 * q + .5 * (i % 2)) + .6
            return Q(sin(a) * 34, -34 + 92 * q, 62 + cos(a) * 34)
        c, d = at(q), (at(q + .02) - at(q - .02)).normalized()
        p[n] = (c - AT[n], V((0, 1, 0)).rotation_difference(d).to_matrix(), .95 * sin(pi * q) ** .8)


def tail(p, t, T, beats, amp=1., lift=0.):
    w = 2 * pi * beats / T
    for i, n in enumerate(TAIL):
        p.add(n, lift * (1, .8, .3, .2, .1)[i] + amp * (1.5 + i) * sin(w * t - .8 * i + 1), 0, amp * (4 + 2.2 * i) * sin(w * t - .75 * i))


def light(p, t, a, b, size=1.):
    """the glow of the mouth: a, b = when it starts and ends"""
    m = p.point('Jaw_Lower', Q(0, -52, 79)).lerp(p.point('Head_Main', Q(0, -52, 81)), .5)
    s = size * pulse(t, a, a + .1, b - .15, b) * (1 + .12 * sin(70 * t))
    p['Mouth_Glow'] = (m - AT['Mouth_Glow'], p.world('Head_Main')[1] @ rot(0, 300 * t, 0), max(0, s))
    return m


def rings(p, t, t0, step, m, d, speed, life, s0, s1, ns):
    """waves of the roar: born in the mouth, they grow as they go"""
    q = V((0, -1, 0)).rotation_difference(d).to_matrix()
    for i, n in enumerate(ns):
        x = (t - t0 - step * i) / life
        if 0 < x < 1:
            p[n] = (m + d * speed * life * (1 - (1 - x) ** 1.6) - AT[n], q @ rot(0, 60 * x * (-1) ** i, 0), (s0 + (s1 - s0) * x ** .8) * ease(0, .08, x) * (1 - ease(.78, 1, x)))
        else:
            p[n] = (V(), ID, 0)


TI = 7.


def idle0(t, fxs=True):
    p = Pose()
    w = 2 * pi / TI
    br = sin(w * 3 * t)
    down = track(t, (0, 0), (3.15, 0), (3.85, 1), (4.05, 1), (4.45, .28), (5.35, .25), (6.35, 0), (TI, 0))
    up = track(t, (0, 0), (3.95, 0), (4.35, 1), (5.25, 1), (6.2, 0), (TI, 0))
    shake = up * (1.1 * sin(52 * t))
    p.add(BODY, 0, 0, 0, (0, .10 * down - .05 * up, -.012 + .012 * br - .30 * down))
    p.add('Hips', -2 * down, 0, 0)
    p.add('Spine', 1.0 * br * .5 + 1.5 * down, 0, 0)
    p.add('Chest', 5 * down - 7 * up + .5 * br, 0, 0)
    yaw = track(t, (0, 0), (.35, 0), (1.05, 32), (1.65, 30), (2.45, -32), (3.0, -29), (3.6, 0), (TI, 0))
    p.add('Neck', 9 * down - 13 * up - .6 * br, 0, .42 * yaw)
    p.add('Head_Main', 8 * down - 17 * up + shake + .8 * sin(w * 3 * t - 1), .10 * yaw, .58 * yaw + shake * .5)
    p.add('Jaw_Lower', 37 * track(t, (0, 0), (4.0, 0), (4.3, 1), (5.15, .94), (5.75, 0), (TI, 0)) + shake, 0, 0)
    p.add('Tongue', -9 * up + 3 * shake, 0, 0)
    blink(p, 'Eyelids', t, (.62, 2.0, 6.1), .12)
    for s, d in SIDES:
        tw = 9 * pulse(t, 1.2 + .2 * d, 1.28 + .2 * d, 1.32 + .2 * d, 1.45 + .2 * d) + 9 * pulse(t, 2.7, 2.78, 2.82, 2.95) * (d < 0)
        p.add('Ear_' + s, 22 * up * -1 + 6 * down, d * (6 * up + tw), d * tw)
        p.add('Cheek_Fur_' + s, 0, 0, d * (6 * up + 1.2 * br))
        p.add('Eye_Wisp_' + s, 6 * sin(w * 5 * t + d), d * 6 * sin(w * 5 * t), 0)
        p.add('Shoulder_F' + s, -5 * down, 0, 0, (0, 0, .05 * down))
        paw_at(p, 'F', s, d, (0, 0, 0))
        paw_at(p, 'B', s, d, (0, 0, 0), 0, -7 * down)
    tail(p, t, TI, 3, .8 + 0 * up, 4 * up)
    aura(p, t, TI)
    hide(p, RIP + BURST)
    if not fxs:
        return p
    m = light(p, t, 4.08, 5.6, 1.1)
    d = (p.world('Head_Main')[1] @ V((0, -1, .02))).normalized()
    rings(p, t, 4.22, .17, m, d, 5.2, .85, .55, 2.9, RING)
    f = frame(d)
    cone = lambda lo, hi, a: lambda j, r: f @ V((math.tan(rad(r.uniform(-a, a))), 1, math.tan(rad(r.uniform(-a, a))))) * r.uniform(lo, hi)
    for j in range(3):
        burst(p, BST[j::3], t, 4.22 + .24 * j, m, cone(4, 9, 38), .85, 1.15, 3 + j, 0., 2.2, align=False)
        burst(p, BDU[j::3], t, 4.22 + .24 * j, m, cone(4, 10, 32), .75, 1.2, 13 + j, 0., 2.4)
        burst(p, BNE[j::3], t, 4.30 + .22 * j, m, cone(3, 6, 26), .95, .95, 23 + j, 0., 2.0, align=False)
    for i, n in enumerate(BNE):
        l, _, s = p[n]
        p[n] = (l, rot(0, 260 * t + 40 * i, 0), s)
    fx(p, BURST)
    return p


TR, ALT, HOLD, SPEED = .8, 0., .32, 6.2
HITS = {'BL': .0, 'BR': .10, 'FL': .38, 'FR': .50}              # when each paw lands (part of the cycle)
SPAN = SPEED * HOLD * TR
AHEAD = {'F': -.86, 'B': -.70}
GROUND = {'FL': (18.5, -19), 'FR': (-18.5, -19), 'BL': (18, 35), 'BR': (-18, 35)}


def run0(t):
    p = Pose()
    f0 = t / TR
    w = 2 * pi * f0
    flex = cos(w - .25)                                         # + gathered, - stretched
    p.add(BODY, -3.5 * sin(w + .3), 0, 0, (0, 0, ALT - .36 + .16 * sin(w - .9) - .13 * cos(2 * w - 1.1)))
    p.add('Hips', -10 * flex, 0, 0)
    p.add('Spine', 11 * flex, 0, 0)
    p.add('Chest', 7 * flex, 0, 0)
    p.add('Neck', -4 * flex + 2.5 * sin(w + .3) + 8, 0, 0)
    p.add('Head_Main', -4 * flex + 1 * sin(w + .3) - 8, 0, 0)
    p.add('Jaw_Lower', 4 + 2 * sin(w), 0, 0)
    p['Eyelids'] = (V(), ID, 0)
    for s, d in SIDES:
        p.add('Ear_' + s, 16 + 4 * sin(w - 1), 0, d * 6)
        p.add('Cheek_Fur_' + s, 0, 0, -d * (5 + 3 * sin(w - 1)))
        p.add('Eye_Wisp_' + s, 0, 0, -d * (8 + 5 * sin(2 * w)))
        for k in 'FB':
            q = (f0 - HITS[k + s]) % 1
            y0, y1 = AHEAD[k], AHEAD[k] + SPAN
            if q <= HOLD:
                g = q / HOLD
                foot, pitch, meta = V((0, y0 + SPAN * g, ALT)), 30 * ease(.6, 1, g), -14 * sin(pi * g) + 40 * ease(.5, 1, g) if k == 'B' else 0
            else:
                g = (q - HOLD) / (1 - HOLD)
                h = 1 if k == 'F' else .55
                foot = V((0, track(g, (0, y1), (.16, y1 + (.38 if k == 'F' else .26)), (.80, y0 - (.10 if k == 'F' else .06)), (1, y0)), ALT + h * track(g, (0, 0), (.45, .70), (.80, .46), (1, 0))))
                pitch = track(g, (0, 30), (.25, 62), (.62, 34), (.85, -8), (1, 0))
                meta = track(g, (0, 40), (.25, 60), (.65, 12), (1, 0))
            foot.z += .0022 * max(0, pitch)                     # the claws do not go into the ground
            if k == 'F':
                p.add('Shoulder_F' + s, -9 * (foot.y / .8) * -1, 0, 0)
            paw_at(p, k, s, d, foot, pitch, meta)
    for i, n in enumerate(TAIL):
        p.add(n, (62, 18, -14, -18, -8)[i] + (5, 7, 9, 10, 10)[i] * sin(w - .8 * i - .6), 0, (2, 3, 4, 5, 5)[i] * sin(w - .7 * i))
    aura(p, t, TR, .8, .25 + .10 * sin(w), 1, 1)
    p['Cosmic_Smoke_Floor'] = (V(), ID, 0)
    for n in SMOKE:                                             # the body is lower than when he stands
        p.add(n, 0, 0, 0, (0, 0, .38 if 'Tail' in n else .12))
    hide(p, BURST)
    air = V((0, SPEED, 0))
    for i, (k, h) in enumerate(HITS.items()):                   # the place he stepped on stays behind
        dt = ((f0 - h) % 1) * TR
        g = V((GROUND[k][0] * K, GROUND[k][1] * K + AHEAD[k[0]], ALT + .05))
        x = dt / .50
        n = 'Ripple_' + k
        p[n] = (g + air * dt - AT[n], rot(0, 0, 90 * x), (.35 + 1.15 * x ** .6) * ease(0, .10, x) * (1 - ease(.70, 1, x)) if x < 1 else 0)
        r = random.Random(40 + i)
        for j, n in enumerate(BST[i * 5:i * 5 + 5] + BDU[i * 4:i * 4 + 4]):
            a = 2 * pi * (j + r.random()) / 9
            v = V((sin(a), cos(a), 0)) * r.uniform(1.4, 3.0) + V((0, 0, r.uniform(.2, 1.6)))
            life = r.uniform(.34, .58)
            x = dt / life
            p[n] = (g + (air * .85 + v * (1 - .4 * x)) * dt - AT[n], rot(0, 200 * dt, 0), r.uniform(.7, 1.05) * ease(0, .12, x) * (1 - ease(.45, 1, x)) if x < 1 else 0)
    src = (Q(0, 50, 76), Q(20, 30, 60), Q(-20, 30, 60), Q(0, 60, 60))
    for j in range(4):
        at = lambda q, j=j: src[j] + V((0, 0, ALT))
        stream(p, PUFF[j::4], t, TR, at, (0, 4.6, 0), .72, 1.35, 5 + j, (.4, .5, .5), 0, .18)
        stream(p, STAR[j:12:4], t, TR, at, (0, 4.8, .1), .70, 1.25, 15 + j, (.9, .8, .9), 0, .12, spin=200)
        stream(p, DUST[j::4], t, TR, at, (0, 5.2, 0), .60, 1.6, 25 + j, (1.1, .9, 1.1), 0, .12, align=True)
    fx(p, RIP + BST + BDU + PUFF + STAR[:12] + DUST)
    return p


TA, HIT = .75, .15


def attack0(t):
    p = idle0(0, False)
    k = track(t, (0, 0), (HIT, 1), (.55, .9), (TA, 0))
    kick = pulse(t, HIT - .02, HIT + .05, .30, .55)
    a = Pose()
    for n in MOVES:
        if n in p:
            a[n] = p[n]
    a.add(BODY, 0, 0, 0, (0, -.16, -.10))
    a.add('Chest', 5, 0, 0)
    a.add('Neck', 6, 0, 0)
    a.add('Head_Main', -5, 0, 0)
    for s, d in SIDES:
        a.add('Ear_' + s, -20, d * 6, 0)
        a.add('Cheek_Fur_' + s, 0, 0, d * 8)
    q = blend(p, a, k, MOVES)
    for n in MOVES:
        p[n] = q[n]
    p.add(BODY, 0, 0, 0, (0, .07 * kick, 0))
    p.add('Neck', -5 * kick, 0, 0)
    p.add('Head_Main', -4 * kick + 1.2 * k * sin(90 * t), 0, 0)
    p.add('Jaw_Lower', 40 * track(t, (0, 0), (.03, .06), (HIT, .82), (.22, 1), (.50, .92), (.70, 0), (TA, 0)), 0, 0)
    p.add('Tongue', -8 * k, 0, 0)
    for i, n in enumerate(TAIL):
        p.add(n, 7 * k - 5 * kick, 0, 3 * sin(9 * t - i) * k)
    for s, d in SIDES:
        paw_at(p, 'F', s, d, (0, 0, 0))
        paw_at(p, 'B', s, d, (0, 0, 0))
    aura(p, t, TA, 1., 0., 1, 1)
    base = idle0(0, False)
    e = min(1, t / .08, (TA - t) / .08)                         # the aura leaves the idle and comes back to it
    for n in PUFF + DUST + STAR:
        p[n] = (p[n][0], p[n][1], p[n][2] * ease(0, 1, e) + base[n][2] * (1 - ease(0, 1, e)))
    m = light(p, t, .04, .68, 1.55)
    d = (p.world('Head_Main')[1] @ V((0, -1, -.05))).normalized()
    rings(p, t, HIT, .085, m, d, 8.5, .42, .5, 2.4, RING[:3])
    f = frame(d)
    cone = lambda lo, hi, w: lambda j, r: f @ V((math.tan(rad(r.uniform(-w, w))), 1, math.tan(rad(r.uniform(-w, w))))) * r.uniform(lo, hi)
    for j, t0 in enumerate((HIT, .20, .26)):
        burst(p, BST[j::3], t, t0, m, cone(8, 20, 26), .44, 1.5, 3 + j, 0., 4.0, align=False)
        burst(p, BDU[j::3], t, t0, m, cone(9, 22, 20), .40, 1.6, 13 + j, 0., 4.2)
        burst(p, BSK[j::3], t, t0, m, cone(14, 24, 15), .32, 1.15, 23 + j, 0., 4.0)
        burst(p, BNE[j::3], t, t0 + .02, m, cone(8, 14, 13), .46, 1.5, 33 + j, 0., 4.0, align=False)
    for i, n in enumerate(BNE):
        l, _, s = p[n]
        p[n] = (l, rot(0, 700 * t + 40 * i, 0), s)
    if t < HIT:                                                 # stars gather round the muzzle first
        for i, n in enumerate(RING[3:] + BST[:8]):
            if n in BST:
                g = t / HIT
                a = i * 2.4 + 5 * g
                p[n] = (m + d * .12 + (f @ V((cos(a), 0, sin(a)))) * 1.0 * (1 - g) - AT[n], ID, .9 * sin(pi * g))
    p['Eyelids'] = (V(), ID, 0)
    fx(p, [n for n in BURST])
    return p


result = make_actions('Baihu', [('1_Baihu_Idle', idle0, TI, True), ('2_Baihu_Run', run0, TR, True), ('3_Baihu_Attack', attack0, TA, False)], MOVES, SCALED)
for a, k in (('3_Baihu_Attack', (('MouthBurst', HIT), ('BurstEnd', .40))), ('1_Baihu_Idle', (('Roar', 4.22), ('RoarEnd', 5.2))), ('2_Baihu_Run', [('Paw_' + n, h * TR) for n, h in HITS.items()])):
    for n, x in k:
        bpy.data.actions[a].pose_markers.new(n).frame = int(round(x * FPS)) + 1
result['low'] = {a: ground(names('Paw_'), a, 1) for a in ('1_Baihu_Idle', '2_Baihu_Run', '3_Baihu_Attack')}
usar('1_Baihu_Idle')
