"""Animations of the Ancient Neon Hydra. Run inside Blender with Ancient_Neon_Hydra.blend open; it replaces the three of them.
1_Hydra_Idle, 5 s loop: breathes, each head looks around on its own; at 2.5 s the central head snaps at a tiny fly.
2_Hydra_Flying, 2 s loop: four wing beats, legs hanging, necks and tail react late.
3_Hydra_Attack, 1.3 s: three bites in a row, one per head: left, right, centre. Starts and ends on frame 1 of the idle.
This file runs at 60 fps: at 24 the wings and the bites were not fluid."""
FPS = 60
KIT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\_Kit\animation_kit.py"
exec(open(KIT, encoding="utf-8").read())

NECK = {s: [f'Neck_{s}_{i + 1:02}' for i in range(n)] for s, n in (('Center', 9), ('Left', 7), ('Right', 7))}
TAIL = [f'Tail_{i + 1:02}' for i in range(11)]
LEGS = [(f'{a}_{s}_Upper_Leg', f'{a}_{s}_Lower_Leg', f'{a}_{s}_Foot') for a in ('Front', 'Hind') for s in ('Left', 'Right')]
BODY = 'Anim_Corpo'
BONES = [BODY] + sum(NECK.values(), []) + ['Head_' + s for s in NECK] + ['Jaw_' + s for s in NECK] + ['Tongue_' + s for s in NECK] + TAIL + ['Tail_Blades'] + \
        [x for l in LEGS for x in l] + [f'Wing_{s}{x}' for s in ('Left', 'Right') for x in ('', '_Hand', '_Tip')] + ['Tiny_Fly']
clear_animations()
joints(*BONES)
HINGE = {}
for s in ('Left', 'Right'):
    w = AT[f'Wing_{s}_Hand']
    f3, f2 = V(O['Wing_' + s]['finger3']), V(O['Wing_' + s]['finger2'])
    k = 1 if s == 'Left' else -1
    a, b = (f3 - w).normalized(), (f2 - w).normalized()
    a = a if a.cross(f2 - w).dot(V((k, 0, .6))) > 0 else -a
    b = b if b.cross(V(O['Wing_' + s]['finger1']) - w).dot(V((k, 0, .6))) > 0 else -b
    HINGE[s] = (a, b)


def wing(p, s, lift, sweep=0, hand=0, tip=0, tilt=0, flat=0):
    """lift, hand and tip in degrees, positive = up and open; sweep positive = forward.
    flat turns the arm on its own axis, so the membrane lies back instead of hanging"""
    k = 1 if s == 'Left' else -1
    p.turn('Wing_' + s, turn(AT[f'Wing_{s}_Hand'] - AT['Wing_' + s], k * flat))
    p.add('Wing_' + s, tilt, -k * lift, -k * sweep)
    p.turn(f'Wing_{s}_Hand', turn(HINGE[s][0], hand))
    p.turn(f'Wing_{s}_Tip', turn(HINGE[s][1], tip))


def jaw(p, s, close, tongue=0):
    """close: 0 = open as modelled, 1 = shut, below 0 = wider"""
    j = O['Jaw_' + s]
    p.turn('Jaw_' + s, turn(j['axis'], -j['gape'] * close))
    p.turn('Tongue_' + s, turn(j['axis'], tongue + 9 * max(0, close)))


def plant(p, hold=None, feet=LEGS):
    """keeps the feet on the ground whatever the body does"""
    for l in feet:
        off, tw = (hold or {}).get(l[2], (V(), ID))
        limb(p, *l, AT[l[2]] + off, tw)


W5 = 2 * pi / 5


def idle(t):
    p = Pose()
    br = sin(2 * W5 * t)
    p.add(BODY, .7 * sin(2 * W5 * t - .5), .9 * sin(W5 * t), .7 * sin(W5 * t + 1), (.03 * sin(W5 * t), 0, -.035 + .035 * br))
    look = {  # yaw and pitch of each head: they hold, then move on
        'Left': (track(t, (0, 0), (.7, 26), (1.7, 24), (2.5, -10), (3.4, -13), (4.2, 12), (5, 0)), track(t, (0, 0), (.8, -7), (1.8, -9), (2.6, 9), (3.5, 7), (5, 0))),
        'Right': (track(t, (0, 0), (.5, 8), (1.2, 10), (2.1, -26), (3.2, -23), (4.1, 6), (5, 0)), track(t, (0, 0), (1.1, 8), (2.2, -8), (3.3, -4), (4.3, 6), (5, 0))),
        'Center': (track(t, (0, 0), (1.0, -7), (2.05, -4), (2.28, 30), (2.62, 32), (2.74, 36), (3.1, 30), (3.8, 4), (5, 0)),
                   track(t, (0, 0), (1.0, 3), (2.05, 0), (2.3, -10), (2.62, -15), (2.75, 7), (3.0, 1), (3.8, 2), (5, 0)))}
    for j, (s, ch) in enumerate(NECK.items()):
        yaw, pitch = look[s]
        n = len(ch)
        for i, c in enumerate(ch):
            k = i / n
            p.add(c, 1.15 * sin(2 * W5 * t - i * .55 - j * 1.9), 0, 1.5 * sin(W5 * t * (1 + (j == 1)) - i * .5 + j * 2.1))
        bend(p, ch[n // 3:], pitch * .55, 0, yaw * .62)
        p.add('Head_' + s, pitch * .45 + 1.5 * sin(2 * W5 * t - 2 - j), 2.5 * sin(W5 * t + j * 2), yaw * .38)
    # the bite: the neck pulls back, then shoots at the fly
    lunge = track(t, (2.28, 0), (2.58, -13), (2.74, 17), (2.95, 9), (3.7, 0))
    bend(p, NECK['Center'][:5], lunge)
    bend(p, NECK['Center'][5:], -lunge * .7)
    jaw(p, 'Center', track(t, (0, .55), (1, .48), (2.2, .55), (2.62, -.35), (2.70, -.35), (2.78, 1), (2.98, 1), (3.10, .72), (3.22, 1), (3.36, .74), (3.48, 1), (4.1, .45), (5, .55)), 3 * sin(2 * W5 * t))
    jaw(p, 'Left', .55 + .14 * sin(2 * W5 * t + .6) + .3 * ease(3.0, 3.3, t) * (1 - ease(3.9, 4.3, t)), 4 * sin(3 * W5 * t))
    jaw(p, 'Right', .55 + .14 * sin(2 * W5 * t + 2.6) - .45 * ease(3.8, 4.1, t) * (1 - ease(4.3, 4.7, t)), 4 * sin(3 * W5 * t + 2))
    for i, c in enumerate(TAIL):
        p.add(c, .8 * sin(2 * W5 * t - i * .5), 0, 2.6 * sin(W5 * t - i * .42))
    p.add('Tail_Blades', 3 * sin(2 * W5 * t - 5), 0, 5 * sin(W5 * t - 5))
    shake = track(t, (.9, 0), (1.15, 1), (1.4, .1), (1.65, .7), (2.1, 0)) if t < 2.1 else track(t, (3.7, 0), (4.05, .8), (4.7, 0))
    for s, d in (('Left', 0), ('Right', .5)):
        wing(p, s, 2.2 * sin(2 * W5 * t - .8 - d) + 7 * shake, 2 * sin(W5 * t + d) - 2 * shake, 3 * sin(2 * W5 * t - 1.6 - d) - 9 * shake, 4 * sin(2 * W5 * t - 2.3 - d) - 10 * shake)
    plant(p)
    return p


BITE = 2.76
MOUTH = V(O['Jaw_Center']['mouth'])


def fly(t, p):
    """the insect: buzzes in from the side, disappears in the bite"""
    q = p.point('Head_Center', MOUTH) if t > BITE - .03 else GOAL
    k = 1 - ease(1.5, BITE, t)
    buzz = V((sin(t * 23), cos(t * 17), sin(t * 29))) * (.05 + .10 * k)
    at = GOAL + V((1.5 * k + .5 * sin(t * 5) * k, -.7 * k, 1.0 * k + .35 * sin(t * 7) * k)) + (buzz if t < BITE - .05 else V())
    size = ease(1.45, 1.75, t) * (1 if t < BITE else 0)
    p['Tiny_Fly'] = (at - AT['Tiny_Fly'], rot(12 * sin(t * 20), 14 * cos(t * 15), 200 + 30 * sin(t * 6)), size)


def flying(t):
    """2 s, four wing beats"""
    p = Pose()
    w = 4 * pi * t
    slow = pi * t

    def up(lag):
        a = w - lag
        return cos(a + .25 * sin(a))             # a little quicker on the way down
    push = -sin(w - .35)
    p.add(BODY, 7 + 1.7 * cos(w - .9), 2.2 * sin(slow), 1.2 * sin(slow + .8), (.05 * sin(slow), -.04 * push, 1.25 + .16 * push + .05 * sin(2 * slow)))
    for s, d in (('Left', 0), ('Right', .06)):
        # a wave from the shoulder to the tip: flat while it pushes down, the tip a little late; it hangs loose while it rises
        wing(p, s, -24 + 45 * up(d), 6 + 10 * sin(w - d), 10 + 21 * up(1.9 + d), 8 + 20 * up(2.5 + d), -4 * sin(w - d), 14 + 20 * up(2.4 + d))
    for j, (s, ch) in enumerate(NECK.items()):
        lag = (.7, 1.15, 1.75)[j]
        n = len(ch)
        for i, c in enumerate(ch):
            wave = (7, 5.5, 6)[j] / n
            base = (17 if i < n * .55 else -20) / n * (1, .9, .75)[j]
            p.add(c, base + wave * cos(w - lag - i * .28) + (4, 5, 4.5)[j] / n * sin(2 * slow + j * 1.9 - i * .25), 0, (0, 2, -2)[j] / n + (5, 9, 7)[j] / n * sin(slow + (0, 2.1, 4.0)[j] - i * .3))
        p.add('Head_' + s, -4 - 3.5 * cos(w - lag - 2.6), 3 * sin(slow + j * 2), (4, 7, -6)[j] * sin(slow + (0, 1.4, 3.3)[j]))
        jaw(p, s, (.5, .35, .7)[j] + (.12, .2, .15)[j] * sin(2 * slow + j * 2.2), 8 * sin(2 * slow - 1 - j))
    for i, c in enumerate(TAIL):
        p.add(c, (-2.6 if i < 6 else 1.6) + 1.1 * cos(w - 1.2 - i * .4), 0, 4.2 * sin(slow - .5 - i * .32))
    p.add('Tail_Blades', 4 * cos(w - 5.6), 0, 9 * sin(slow - 4))
    for j, (a, b, c) in enumerate(LEGS):
        k = 2.2 * cos(w - 1.1 - .5 * j) + 2.5 * sin(slow + 1.6 * j)
        if j < 2:
            p.add(a, 34 + k, 0, 0)
            p.add(b, -62 - 1.4 * k + 2 * cos(w - 2 - j), 0, 0)
            p.add(c, 58 + 3 * cos(w - 2.6 - j), 0, 0)
        else:
            p.add(a, 24 + k, 0, 0)
            p.add(b, 14 + 1.3 * k, 0, 0)
            p.add(c, 34 + 3 * cos(w - 2.6 - j), 0, 0)
    return p


# ---------------------------------------------------------------- three bites
SNAP = {'Left': .30, 'Right': .63, 'Center': .98}       # second in which each mouth shuts


def stretched(s):
    """joint rotations of a neck shot forward, straight at a target in front of the chest"""
    p, ch = Pose(), NECK[s] + ['Head_' + s]
    k = {'Left': 1, 'Right': -1, 'Center': 0}[s]
    mouth = V(O['Jaw_' + s]['mouth'])
    at, pts = AT[ch[0]].copy(), [AT[ch[0]].copy()]
    n = len(ch)
    for i, c in enumerate(ch):
        x = i / (n - 1)
        d = V((k * (.30 - .62 * x), -1, track(x, (0, .85), (.45, .12), (.85, -.32), (1, -.42)) - (.10 if k == 0 else 0))).normalized()
        L = ((AT[ch[i + 1]] if i + 1 < n else mouth) - AT[c]).length
        at = at + d * L
        pts.append(at.copy())
    follow(p, ch, pts, mouth)
    return {c: p[c][1].to_quaternion() for c in ch}


def strike(t, h):
    """(coil, reach) of a head that bites at second h"""
    coil = track(t, (h - .30, 0), (h - .14, 1), (h - .10, 1), (h - .01, 0))
    reach = track(t, (h - .11, 0), (h - .005, 1), (h + .09, .96), (h + .295, 0))
    return coil, reach


def attack(t):
    """t = 0..1.283; the left head bites first, then the right one, and the centre one ends it with the longest reach"""
    p = Pose()
    p.update(IDLE0)
    for l in LEGS:
        for x in l:
            p.pop(x, None)
    g = {s: strike(t, h) for s, h in SNAP.items()}
    L, R, C = (g[s][1] for s in ('Left', 'Right', 'Center'))
    cl, cr, cc = (g[s][0] for s in ('Left', 'Right', 'Center'))
    pitch = 7 * L + 7 * R + 11 * C - 4 * cl - 3 * cr - 5.5 * cc
    p.add(BODY, pitch, 3 * (R - L), 7 * (R - L) + 4 * (cl - cr), (0, -.38 * L - .38 * R - .70 * C + .12 * cl + .17 * cc, -.13 * (L + R) - .22 * C - .02 * cc))
    for s, ch in NECK.items():
        coil, reach = g[s]
        k = {'Left': 1, 'Right': -1, 'Center': 0}[s]
        rest = max(0, 1 - coil - reach) * max(L, R, C)      # the heads that wait lean out of the way
        bend(p, ch[:len(ch) // 2], -30 * coil - 7 * rest, 0, k * 6 * rest)
        bend(p, ch[len(ch) // 2:], 32 * coil + 7 * rest - .5 * pitch * (1 - reach), 0, k * 5 * rest)
        p.add('Head_' + s, -10 * coil)
        for c in ch + ['Head_' + s]:
            l, r, z = p.get(c, (V(), ID, 1))
            p[c] = (l, r.to_quaternion().slerp(STRETCH[s][c], reach).to_matrix(), z)
        h = SNAP[s]
        jaw(p, s, track(t, (h - .30, 0), (h - .11, -1.2), (h - .028, -1.3), (h + .008, .45), (h + .14, .45), (h + .28, 0)), track(t, (h - .30, 0), (h - .06, -10), (h + .01, 0)))
    flare = track(t, (0, 0), (.18, 1), (.30, -.7), (.50, .8), (.63, -.7), (.85, 1.2), (.98, -1.2), (1.12, -.3), (1.27, 0))
    late = track(t - .045, (0, 0), (.18, 1), (.30, -.7), (.50, .8), (.63, -.7), (.85, 1.2), (.98, -1.2), (1.12, -.3), (1.23, 0))
    for s in ('Left', 'Right'):
        wing(p, s, 13 * flare, -7 * flare, 13 * late, 15 * late)
    for i, c in enumerate(TAIL):
        q = t - i * .015
        side = track(q, (0, 0), (.30, 1), (.63, -1), (.98, .3), (1.13, 0))
        p.add(c, track(q, (0, 0), (.82, 0), (.98, -2.6), (1.13, 0)), 0, 3.4 * side)
    plant(p)
    return p

def frames_of(fn, n):
    return [fn(i / FPS) for i in range(n)]


# where the mouth is when it closes: the fly waits there
GOAL = idle(BITE).point('Head_Center', MOUTH)
N5, N2, NA = 5 * FPS, 2 * FPS, round(1.3 * FPS)
I = frames_of(idle, N5 + 1)
for i, p in enumerate(I):
    fly(i / FPS, p)
IDLE0 = I[0]
F = frames_of(flying, N2 + 1)
STRETCH = {s: stretched(s) for s in NECK}
A = frames_of(attack, NA)
result = {'1_Hydra_Idle': bake('1_Hydra_Idle', I[:N5], BONES, ('Tiny_Fly',)), '2_Hydra_Flying': bake('2_Hydra_Flying', F[:N2], BONES, ('Tiny_Fly',)),
          '3_Hydra_Attack': bake('3_Hydra_Attack', A, BONES, ('Tiny_Fly',)),
          'seams (studs, degrees)': [seam(I[0], I[N5], BONES[:-1]), seam(F[0], F[N2], BONES[:-1]), seam(I[0], A[0], BONES[:-1]), seam(I[0], A[-1], BONES[:-1])]}
FEET = [l[2] for l in LEGS]
usar('1_Hydra_Idle')
result['idle feet'] = lowest(FEET, (1, 100, 200))
usar('3_Hydra_Attack')
result['attack feet'] = lowest(FEET, range(1, NA + 1, 6))
usar('1_Hydra_Idle')
result['conferir'], result['panel'] = conferir(), instalar_painel("Hydra")
