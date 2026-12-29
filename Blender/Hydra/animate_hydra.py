"""Animations of the Ancient Neon Hydra. Run inside Blender with Ancient_Neon_Hydra.blend open; it replaces the three of them.
1_Hydra_Idle, 5 s loop: breathes, each head looks around on its own; at 2.5 s the central head snaps at a tiny fly.
2_Hydra_Flying, 2 s loop: two heavy wing beats, legs hanging, necks and tail react late.
3_Hydra_Attack, 0.75 s: rears up and crushes the target with both front claws. Starts and ends on frame 1 of the idle."""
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


def wing(p, s, lift, sweep=0, hand=0, tip=0, tilt=0):
    """lift, hand and tip in degrees, positive = up and open; sweep positive = forward"""
    k = 1 if s == 'Left' else -1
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
    """2 s, two wing beats"""
    p = Pose()
    w = 2 * pi * t
    slow = pi * t

    def up(lag):
        a = w - lag
        return cos(a + .32 * sin(a))             # quick on the way down
    push = -sin(w - .35)
    p.add(BODY, 7 + 2.6 * cos(w - .9), 2.2 * sin(slow), 1.2 * sin(slow + .8), (.05 * sin(slow), -.06 * push, 1.25 + .22 * push))
    for s, d in (('Left', 0), ('Right', .06)):
        wing(p, s, -13 + 40 * up(d), 8 + 9 * sin(w - d), 26 + 22 * up(.95 + d), 16 + 24 * up(1.5 + d), -8 * sin(w - d))
    for j, (s, ch) in enumerate(NECK.items()):
        lag = (.7, 1.15, 1.75)[j]
        n = len(ch)
        for i, c in enumerate(ch):
            wave = (14, 11, 12)[j] / n
            base = (17 if i < n * .55 else -20) / n * (1, .9, .75)[j]
            p.add(c, base + wave * cos(w - lag - i * .28), 0, (0, 2, -2)[j] / n + (5, 9, 7)[j] / n * sin(slow + (0, 2.1, 4.0)[j] - i * .3))
        p.add('Head_' + s, -4 - 7 * cos(w - lag - 2.6), 3 * sin(slow + j * 2), (4, 7, -6)[j] * sin(slow + (0, 1.4, 3.3)[j]))
        jaw(p, s, (.5, .35, .7)[j] + (.12, .2, .15)[j] * sin(w + j * 2.2), 8 * sin(w - 1 - j))
    for i, c in enumerate(TAIL):
        p.add(c, (-2.6 if i < 6 else 1.6) + 1.7 * cos(w - 1.2 - i * .33), 0, 4.2 * sin(slow - .5 - i * .32))
    p.add('Tail_Blades', 6 * cos(w - 5), 0, 9 * sin(slow - 4))
    for j, (a, b, c) in enumerate(LEGS):
        k = 3.5 * cos(w - 1.1 - .5 * j) + 2 * sin(slow + 1.6 * j)
        if j < 2:
            p.add(a, 34 + k, 0, 0)
            p.add(b, -62 - 1.4 * k + 3 * cos(w - 2 - j), 0, 0)
            p.add(c, 58 + 5 * cos(w - 2.6 - j), 0, 0)
        else:
            p.add(a, 24 + k, 0, 0)
            p.add(b, 14 + 1.3 * k, 0, 0)
            p.add(c, 34 + 5 * cos(w - 2.6 - j), 0, 0)
    return p


def attack(f):
    """f = 0..17"""
    p = Pose()
    p.update(IDLE0)
    for l in LEGS:
        for x in l:
            p.pop(x, None)
    pitch = track(f, (0, 0), (2, 7), (6.5, -25), (9.5, 13), (11.5, 11), (17, 0))
    twist = track(f, (0, 0), (2, 5), (6, -10), (9.5, 7), (12, 4), (17, 0))
    p.add(BODY, pitch, track(f, (0, 0), (6, -4), (9.5, 4), (17, 0)), twist,
          (0, track(f, (0, 0), (2, .10), (6.5, -.55), (9.5, -1.15), (11.5, -1.10), (17, 0)), track(f, (0, 0), (2, -.22), (6.5, .52), (9.5, -.42), (11.5, -.36), (17, 0))))
    hit = track(f, (0, 0), (3, -1), (7, -.8), (10, 1), (12, .7), (17, 0))
    for j, (s, ch) in enumerate(NECK.items()):
        g = track(f - (0, .5, .8)[j], (0, 0), (3, -1), (7, -.9), (10, 1), (12, .75), (16, 0))
        bend(p, ch[:len(ch) // 2], 22 * g)
        bend(p, ch[len(ch) // 2:], -19 * g - .55 * pitch, 0, -twist * .5)
        p.add('Head_' + s, -5 * g - .25 * pitch)
        jaw(p, s, track(f, (0, 0), (4, -.85), (10, -1.15), (12.5, -.5), (17, 0)), track(f, (0, 0), (9, -12), (12, 8), (17, 0)))
    for s in ('Left', 'Right'):
        wing(p, s, track(f, (0, 0), (2, -8), (6.5, 30), (10, -26), (12, -18), (17, 0)), track(f, (0, 0), (6, -10), (10, 14), (17, 0)),
             track(f, (0, 0), (3, -8), (7.5, 28), (11, -6), (17, 0)), track(f, (0, 0), (4, -6), (8.5, 26), (12, -8), (17, 0)))
    for i, c in enumerate(TAIL):
        g = f - i * .22
        p.add(c, track(g, (0, 0), (3, -1.2), (7, 2.8), (10.5, -4), (14.4, 0)), 0, track(g, (0, 0), (5, 2.4), (10, -2.8), (14.4, 0)))
    hold = {}
    for s, k in (('Left', 1), ('Right', -1)):
        d = .4 if k < 0 else 0                    # a hair later, so it is not mechanical
        y = track(f - d, (0, 0), (1.5, .05), (6, -1.55), (8, -2.05), (9.4, -1.75), (12, -1.70), (16.6, 0))
        zz = track(f - d, (0, 0), (1.2, 0), (6, 2.5), (7.4, 2.45), (9.4, 0), (12, 0), (14.2, .35), (16.6, 0))
        tip = track(f - d, (0, 0), (5, -38), (7.4, -48), (9.4, 0), (12, 0), (14.2, 22), (16.6, 0))
        hold[f'Front_{s}_Foot'] = (V((-k * .16 * track(f, (0, 0), (8, 1), (12, 1), (17, 0)), y, zz)), rot(tip, 0, 0))
    plant(p, hold)
    return p


def frames_of(fn, n):
    return [fn(i / FPS) for i in range(n)]


# where the mouth is when it closes: the fly waits there
GOAL = idle(BITE).point('Head_Center', MOUTH)
I = frames_of(idle, 121)
for i, p in enumerate(I):
    fly(i / FPS, p)
IDLE0 = I[0]
F = frames_of(flying, 49)
A = [attack(i) for i in range(18)]
result = {'1_Hydra_Idle': bake('1_Hydra_Idle', I[:120], BONES, ('Tiny_Fly',)), '2_Hydra_Flying': bake('2_Hydra_Flying', F[:48], BONES, ('Tiny_Fly',)),
          '3_Hydra_Attack': bake('3_Hydra_Attack', A, BONES, ('Tiny_Fly',)),
          'seams (studs, degrees)': [seam(I[0], I[120], BONES[:-1]), seam(F[0], F[48], BONES[:-1]), seam(I[0], A[0], BONES[:-1]), seam(I[0], A[17], BONES[:-1])]}
FEET = [l[2] for l in LEGS]
usar('1_Hydra_Idle')
result['idle feet'] = lowest(FEET, (1, 40, 80))
usar('3_Hydra_Attack')
result['attack feet'] = lowest(FEET, range(1, 19, 2))
usar('1_Hydra_Idle')
result['conferir'], result['panel'] = conferir(), instalar_painel("Hydra")
