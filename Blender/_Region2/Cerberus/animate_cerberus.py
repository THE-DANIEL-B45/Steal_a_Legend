"""Animations of Cerberus. Run inside Blender with Cerberus.blend open; it replaces the three of them.
1_Cerberus_Idle, 6 s loop: all pant and wag the tail. The head on the right of the picture (Left, the creature's left) nips the ear
  of the middle one, who struggles and gets free, while the other one watches.
2_Cerberus_Run, 3.2 s loop: eight gallops of 0.4 s in place, tongues out, panting, tail wagging (long, so that the blinks are not at every gallop).
3_Cerberus_Attack, 0.75 s: crouches and growls, then scratches with the right paw and with the left one. Starts and ends on frame 1 of the idle.
They blink in all of them, each head at its own time."""
FPS = 60
KIT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\_Kit\animation_kit.py"
exec(open(KIT, encoding="utf-8").read())

HEADS = ('Center', 'Left', 'Right')
K = .0034
PLACE = {'Center': (V((0, 350 - 750, 1515 - 460)) * K, 1., ID), 'Left': (V((458, 700 - 750, 1515 - 511)) * K, .885, rot(0, 0, 27) @ rot(0, 9, 0)),
         'Right': (V((-458, 700 - 750, 1515 - 511)) * K, .885, rot(0, 0, -27) @ rot(0, -9, 0))}
TAIL = ['Tail_Base', 'Tail_Middle', 'Tail_Upper', 'Tail_Tip']
LEGS = {(a, s): (f'{a}_{s}_Upper_Leg', f'{a}_{s}_Lower_Leg', f'{a}_{s}_Paw') for a in ('Front', 'Hind') for s in ('Left', 'Right')}
EARS = [f'Ear_{e}_{s}' for s in HEADS for e in ('Left', 'Right')]
TONGUES = ['Tongue_' + s for s in HEADS]
LIDS = [f'Eyelid_{e}_{s}' for s in HEADS for e in ('Left', 'Right')]
BONES = LIDS + ['Body'] + [f'{j}_{s}' for s in HEADS for j in ('Neck', 'Head', 'Jaw')] + TONGUES + EARS + ['Skull_Pendant'] + TAIL + [x for l in LEGS.values() for x in l]
clear_animations()
joints(*BONES)


def spot(s, x, y, z):
    """a place of the head, in the pixels of the build script, in the world at rest"""
    at, k, m = PLACE[s]
    return at + m @ (V((x, y, z)) * K * k)


def nod(p, s, a, name='Head_'):
    """a > 0 lowers the nose of a head, whatever way it faces"""
    p.turn(name + s, turn(PLACE[s][2] @ V((1, 0, 0)), a))


def tilt(p, s, a):
    """a > 0 tips the head to the creature's left, round the line of its nose"""
    p.turn('Head_' + s, turn(PLACE[s][2] @ V((0, 1, 0)), a))


def mouth(p, s, gape, lick=0., side=0., tongue=1.):
    """gape: degrees from the open mouth of the model, -26 = shut. lick: degrees the tongue goes down. tongue: 1 = out, 0 = inside"""
    m = PLACE[s][2]
    p.turn('Jaw_' + s, turn(m @ V((1, 0, 0)), gape))
    p.turn('Tongue_' + s, turn(m @ V((1, 0, 0)), lick) @ turn(m @ V((0, 0, 1)), side), m @ V((0, 1, 0)) * .42 * (1 - tongue) + V((0, 0, .02)) * (1 - tongue))
    p.size('Tongue_' + s, .55 + .45 * tongue)


def pant(p, s, a, k=1., out=1.):
    """dog breath: the jaw beats, the tongue follows a little late, the head shakes with it. a = phase"""
    mouth(p, s, 1 + 5.5 * k * sin(a), 7 * k * sin(a - .9), 2.5 * k * sin(a * .4), out)
    nod(p, s, 1.3 * k * sin(a - .4))


def ears(p, s, back=0., out=0.):
    m = PLACE[s][2]
    for e, k in (('Left', 1), ('Right', -1)):
        p.turn(f'Ear_{e}_{s}', turn(m @ V((1, 0, 0)), -back) @ turn(m @ V((0, 1, 0)), k * out))


def lids(p, s, c):
    """c: 0 = open, 1 = shut. The lid leaves the socket with the top first and only moves and turns, never changes size"""
    c = max(0, min(1, c))
    top, low = (33 + 18 * (1 - c)) * min(1, c / .3), 33 * max(0, (c - .12) / .88)
    k = K * PLACE[s][1]
    for e, j in (('Left', 1), ('Right', -1)):
        d = V((j * .42, -1, .03)).normalized()
        m = PLACE[s][2]
        p.turn(f'Eyelid_{e}_{s}', turn(m @ V((0, 0, 1)).cross(d), math.degrees(math.atan((top - low) / 136))),
               m @ d * (top + low) / 2 * k)


def blink(t, *starts):
    """a blink of 0.17 s at each time: quick to shut, a little slower to open"""
    return max(track(t, (a, 0), (a + .05, 1), (a + .08, 1), (a + .17, 0)) for a in starts)


def wag(p, a, k, lift=0.):
    for i, c in enumerate(TAIL):
        p.add(c, -lift * (1, .5, .3, .2)[i], 0, k * (1, .55, .5, .5)[i] * sin(a - i * .55))


def hold(p, hub, x=0, y=0, z=0, loc=(0, 0, 0)):
    """turns the body round a point other than its centre"""
    m = rot(x, y, z)
    d = V(hub) - AT['Body']
    p.turn('Body', m, V(loc) + d - m @ d)


SOLE = {n: [v.co.copy() for v in O[n].data.vertices] for l in LEGS.values() for n in l[1:]}


def plant(p, off=None):
    for key, l in LEGS.items():
        o, tw = (off or {}).get(key, (V(), ID))
        for _ in range(5):                                      # if the fur of the shin would touch the ground, the heel rises
            dip = shin(p, l, o, tw)
            if dip > -.005:
                break
            tw = rot(-130 * dip) @ tw


def shin(p, l, o, tw):
        low = min((tw @ v).z for v in SOLE[l[2]]) + AT[l[2]].z + o.z      # a tilted paw never goes into the ground
        goal = AT[l[2]] + o + V((0, 0, max(0, -low)))
        # the elbow turns together with the leg, so it never flips from one frame to the next
        pp, pq = p.world('Body')
        H, A = AT[l[0]], AT[l[2]]
        rest = A - H
        elbow = (AT[l[1]] - H) - rest * ((AT[l[1]] - H).dot(rest) / rest.length_squared)
        q = (pq @ rest).rotation_difference(goal - (pp + pq @ (H - AT['Body'])))
        limb(p, *l, goal, tw, q @ (pq @ elbow))
        a, q = p.world(l[1])
        return min((q @ v).z for v in SOLE[l[1]]) + a.z


# ================================================================ idle
T1 = 6.
EAR = spot('Center', 250, 20, 265)                          # where the tooth holds the ear
LIPS = spot('Left', 0, -262, -222)


STRETCH = V((.12, 0, .30))                                  # the neck rises out of the shoulder a little


def latch(p, target, roll):
    """turns the left neck and head so that the closed mouth reaches target, without leaving the neck: (neck, head) rotations"""
    n, j = AT['Neck_Left'], AT['Head_Left']
    pp, pq = p.world('Body')
    a = pp + pq @ (n - AT['Body'] + STRETCH)
    r0, up = LIPS - j, j - n
    d = target - a
    R1, R2 = up.length, r0.length
    D = min(d.length, (R1 + R2) * .995)
    u = d.normalized()
    x = (R1 * R1 - R2 * R2 + D * D) / (2 * D)
    h = math.sqrt(max(0, R1 * R1 - x * x))
    side = V((1.0, .25, 1.1))                                # the head stays outside, behind and high, so it does not cross the middle one
    side = (side - u * side.dot(u)).normalized()
    at = a + u * x + side * h
    neck = up.rotation_difference(at - a).to_matrix()
    want = target - at
    yaw0, el0 = math.atan2(r0.x, -r0.y), math.asin(r0.z / r0.length)
    yaw, el = math.atan2(want.x, -want.y), math.asin(want.z / want.length)
    side = V((cos(yaw), sin(yaw), 0))
    r = turn(want, roll) @ turn(side, -math.degrees(el - el0)) @ rot(0, 0, math.degrees(yaw - yaw0))
    return pq.transposed() @ neck, neck.transposed() @ r


def mix(p, n, m, k):
    l, r, s = p.get(n, (V(), ID, 1))
    p[n] = (l, r.to_quaternion().slerp(m.to_quaternion(), k).to_matrix(), s)

def idle(t):
    p = Pose()
    w = 2 * pi / T1
    br = 2 * pi * 2.5 * t                                    # 2.5 breaths a second
    bite = track(t, (1.22, 0), (1.72, 1), (3.86, 1), (4.28, 0))
    tug = 0 if t < 1.74 else track(t, (1.74, 0), (1.92, 1), (2.22, .15), (2.5, 1.1), (2.82, .2), (3.08, 1.15), (3.3, .5), (3.86, 1.45), (4.02, .5), (4.4, 0))
    p.add('Body', .5 * sin(br / 2.5), .8 * sin(w * t) - 1.6 * tug * bite, 1.2 * sin(2 * pi * 2 * t - .6), (-.035 * tug * bite, 0, -.02 + .012 * sin(br)))
    wag(p, 2 * pi * 2 * t, 24, 4)
    # ---- the middle head: minds its own business, is caught, pulls three times, gets free, shakes and complains
    caught = track(t, (1.70, 0), (1.80, 1), (3.86, 1), (4.05, 0))
    give = track(t, (1.70, 0), (1.86, 1), (3.80, 1), (4.0, 0))
    shake = track(t, (3.95, 0), (4.05, 1), (4.45, .8), (4.75, 0)) * sin(2 * pi * 5 * (t - 3.95))
    look = track(t, (0, 0), (.7, -10), (1.55, -8), (1.72, 0), (4.6, 0), (4.95, 24), (5.4, 22), (6, 0))
    p.add('Neck_Center', 1.5 * sin(2 * w * t), -7 * tug * caught, .25 * look, (-.10 * give, 0, -.10 * give))
    p.add('Head_Center', 4 * caught - 5 * tug * caught + 3 * track(t, (4.6, 0), (4.95, 1), (5.4, 1), (6, 0)), 0, .75 * look + 4 * shake - 9 * tug * caught + 2.2 * caught * sin(2 * pi * 4 * t))
    tilt(p, 'Center', 27 * give - 15 * tug * caught + 11 * shake)
    pant(p, 'Center', br, 1 - .55 * caught)
    p.turn('Jaw_Center', rot(-9 * caught + 5 * tug * caught))
    ears(p, 'Center', 5 * caught + 14 * track(t, (4.0, 0), (4.1, 1), (4.7, 0)) + 6 * shake + 1.5 * sin(br - 1), 3 * shake)
    p.turn('Ear_Left_Center', rot(0, 36 * give + 9 * tug * caught, 0))      # the ear is pulled
    # ---- the one that watches: turns, tilts the head to one side and then to the other
    see = track(t, (0, 0), (1.05, 0), (1.95, 1), (4.7, 1), (5.7, 0))
    p.add('Neck_Right', 2 * sin(w * t), 0, 16 * see)
    p.add('Head_Right', -4 * see, 0, 22 * see + 3 * sin(2 * w * t) * (1 - see))
    tilt(p, 'Right', track(t, (2.0, 0), (2.35, 15), (3.05, 14), (3.4, -13), (3.95, -12), (4.25, 6), (4.8, 0)))
    pant(p, 'Right', br + 2.1)
    ears(p, 'Right', -7 * see + 2 * sin(br + 1), 5 * see)
    # ---- the one that bites
    aim = track(t, (.55, 0), (1.1, 1), (1.3, 1), (1.72, 0))
    glad = track(t, (4.0, 0), (4.25, 1), (5.2, .8), (6, 0))
    p.add('Neck_Left', 6 * glad, 0, -8 * aim + 4 * glad)
    p.add('Head_Left', -7 * aim - 6 * glad, 0, -18 * aim + 5 * glad * sin(2 * pi * 1.5 * t))
    tilt(p, 'Left', 9 * aim + 9 * glad)
    if bite > 0:
        neck, head = latch(p, p.point('Ear_Left_Center', EAR), 5 * sin(2 * pi * 2.6 * t) * caught)
        p.add('Neck_Left', loc=STRETCH * bite)
        mix(p, 'Neck_Left', neck, bite)
        mix(p, 'Head_Left', head, bite)
    nip = track(t, (1.35, 0), (1.62, 1), (1.66, 1), (1.74, 0))
    shut = track(t, (1.64, 0), (1.74, 1), (3.84, 1), (3.92, 0))
    inside = track(t, (1.2, 0), (1.5, 1), (4.05, 1), (4.35, 0))
    pant(p, 'Left', br + 4.0, 1 - shut, 1 - inside)
    nod(p, 'Left', 7 * nip - 17 * shut + 1.5 * shut * sin(2 * pi * 5 * t), 'Jaw_')
    ears(p, 'Left', 8 * bite + 2 * sin(br), 4 * glad)
    lids(p, 'Center', max(blink(t, .45, 2.42, 4.52, 4.76), .5 * caught * min(1, tug)))
    lids(p, 'Left', max(blink(t, .85, 3.0, 4.9), .3 * shut))
    lids(p, 'Right', blink(t, 1.45, 3.22, 5.3, 5.53))
    p.add('Skull_Pendant', 3 * sin(2 * w * t), 0, 0)
    p.add('Skull_Pendant', 0, 8 * tug * caught + 5 * shake, 0)
    plant(p)
    return p


# ================================================================ run
T2, GALLOPS = .4, 8
LOOP2 = T2 * GALLOPS
STEP = {('Hind', 'Left'): .0, ('Hind', 'Right'): .10, ('Front', 'Right'): .44, ('Front', 'Left'): .54}


def stride(u, front):
    """paw during one gallop: (offset, twist). It pushes the ground back at even speed, then swings forward"""
    S = .27
    a, b = (-.52, .50) if front else (-.62, .44)
    if u < S:
        k = u / S
        return V((0, a + (b - a) * k, 0)), rot(16 * ease(.7, 1, k))
    k = (u - S) / (1 - S)
    v = (b - a) / S * (1 - S)
    h = (2 * k ** 3 - 3 * k * k + 1) * b + (k ** 3 - 2 * k * k + k) * v * .55 + (-2 * k ** 3 + 3 * k * k) * a + (k ** 3 - k * k) * v * .55
    return V((0, h, (.42 if front else .36) * sin(pi * k) ** 1.2)), rot(16 + (52 if front else 44) * sin(pi * min(1, k * 1.15)) - 16 * ease(.55, 1, k)) if k < 1 else ID


def running(t):
    p = Pose()
    a = 2 * pi * t / T2
    f = lambda c, d=0.: cos(a - 2 * pi * c - d)              # 1 when the phase is c
    p.add('Body', 6.5 * f(.62) + 1, 1.2 * sin(a), 1.5 * sin(a + .6), (0, .05 * f(.2), -.10 + .075 * f(.91) + .03 * cos(2 * a - 4 * pi * .91)))
    for i, s in enumerate(HEADS):
        lag = (.10, .16, .20)[i]
        k = (0, 1, -1)[i]
        p.add('Neck_' + s, -4.5 * f(.62 + lag) + 5, 0, 2.5 * k * f(.3 + lag), (0, 0, .02 * f(.91 + lag)))
        nod(p, s, -4.5 * f(.62 + lag + .06) - 6)
        tilt(p, s, 3.5 * sin(a + i * 2.1))
        b = 2 * pi * 11 * t / LOOP2 + i * 1.7                # 3.4 breaths a second
        mouth(p, s, 5 + 5 * sin(b), -7 + 11 * f(.62 + lag + .22) + 5 * sin(b - .9), 9 * sin(a + i * 2.0))
        ears(p, s, 15 + 13 * f(.91 + lag + .1), 6 * f(.91 + lag + .16))
        lids(p, s, blink(t, *((.55, 2.15), (1.0, 2.75), (.25, 1.65))[i]))
    p.add('Skull_Pendant', -13 * f(.62, .9) - 8, 5 * sin(a), 0)
    wag(p, 2 * pi * 13 * t / LOOP2, 23, 9 + 6 * f(.4))
    plant(p, {l: stride((t / T2 - c) % 1, l[0] == 'Front') for l, c in STEP.items()})
    return p


# ================================================================ attack
T3 = 1.6
HIPS = (0, 1.35, 1.2)


# the movement was drawn in 1.6 s; this is where each moment falls in the 0.75 s of the game
RHYTHM = ((0, 0), (.08, .20), (.165, .60), (.31, .85), (.375, .985), (.455, 1.09), (.525, 1.225), (.60, 1.34), (.75 - 1 / FPS, T3 - 1 / FPS))


def drawn(t):
    for (a, x), (b, y) in zip(RHYTHM, RHYTHM[1:]):
        if t <= b:
            return x + (y - x) * (t - a) / (b - a)
    return RHYTHM[-1][1]


def attack(real):
    t = drawn(real)
    p = Pose()
    for n, v in IDLE0.items():                               # the pose of the idle fades out and comes back
        k = 1 - ease(0, .16, t) + ease(1.38, T3 - 1 / FPS, t)
        l, r, s = v
        p[n] = (l * k, ID.to_quaternion().slerp(r.to_quaternion(), k).to_matrix(), 1 + (s - 1) * k)
    for l in LEGS.values():
        for x in l:
            p.pop(x, None)
    body = p.pop('Body')
    growl = track(t, (0, 0), (.20, 1), (.64, 1), (.78, 0))
    shiver = growl * sin(2 * pi * 15 * real)
    pitch = track(t, (0, 0), (.20, 5), (.60, 7), (.80, -17), (.90, -15), (.99, -8), (1.08, -13), (1.24, 1), (1.34, 5), (T3 - 1 / FPS, 0))
    ahead = track(t, (0, 0), (.20, .16), (.60, .24), (.82, -.28), (.98, -.50), (1.20, -.62), (1.34, -.45), (T3 - 1 / FPS, 0))
    down = track(t, (0, 0), (.20, -.09), (.60, -.12), (.80, -.03), (1.20, -.08), (1.33, -.11), (T3 - 1 / FPS, 0))
    right = track(t, (.62, 0), (.82, 1), (.87, 1), (.99, 0))             # paw lifted and ready
    left = track(t, (.90, 0), (1.07, 1), (1.11, 1), (1.23, 0))
    twist = track(t, (.60, 0), (.84, -11), (.98, 12), (1.10, 12), (1.23, -12), (1.34, -5), (T3 - 1 / FPS, 0))
    hold(p, HIPS, pitch, .28 * twist, twist, (0, ahead, down))
    l, r, s = p['Body']
    p['Body'] = (l + body[0], r @ body[1], s)
    roar = max(track(t, (.70, 0), (.84, 1), (1.02, .75), (1.16, 1), (1.30, 0)), 0)
    for i, s in enumerate(HEADS):
        k = (0, 1, -1)[i]
        p.add('Neck_' + s, 9 * growl - 6 * roar + .5 * shiver, 0, -7 * k * growl, (0, -.06 * growl, -.05 * growl))
        nod(p, s, -.6 * pitch - 5 * growl + (.7 + .3 * i) * shiver * (1, -1, 1)[i])
        p.add('Head_' + s, 0, 0, -.55 * twist - 9 * k * (growl + roar * .6))
        tilt(p, s, (0, -6, 6)[i] * growl)
        l, r, z = p['Tongue_' + s]
        inside = track(t, (0, 0), (.14, 1), (1.32, 1), (1.52, 0))
        mouth(p, s, -17 * growl + 1.8 * shiver + 11 * roar, 0, 0, 1 - inside)
        ears(p, s, 26 * max(growl, roar))
        lids(p, s, max(.42 * growl, blink(real, (.55, .535, .56)[i])))      # eyes half shut while it growls
    wag(p, 2 * pi * 4 * real, 7 * max(growl, roar), 13 * max(growl, roar))
    p.add('Skull_Pendant', -.8 * pitch, .8 * twist, 0)
    off = {}
    for s, k, a0, a1, a2, a3, a4 in (('Right', -1, .62, .83, .87, .985, 1.33), ('Left', 1, .74, 1.07, 1.11, 1.225, 1.36)):
        home = AT[f'Front_{s}_Paw']
        # up and back, a sweep across the front of the chest, and down to the ground a little ahead
        ready, cut, end = V((k * 1.55, -1.95, 2.55)), V((k * .95, -2.95, 2.0)), V((-k * .15, -2.6, 1.05))
        ground = home + V((0, -.30, 0))
        if s == 'Left':
            path = track(t, (a0, home), (.90, home + V((0, -.55, .62))), (a1, ready), (a2, ready), (a2 + .055, cut), (a3, end), (a4, ground), (1.44, ground), (T3 - 1 / FPS, home))
        else:
            path = track(t, (a0, home), (a1, ready), (a2, ready), (a2 + .055, cut), (a3, end), (1.12, home + V((.08, -.75, .50))), (a4, ground), (1.44, ground), (T3 - 1 / FPS, home))
        step = .16 * sin(pi * ease(1.44, T3 - 1 / FPS, t))
        claw = track(t, (a0, 0), (a1, -58), (a2, -62), (a3, 34), (a3 + .1, 20), (a4, 0))
        off['Front', s] = (path - home + V((0, 0, step)), rot(0, 0, k * -14 * track(t, (a1, 0), (a3, 1), (a4, 0))) @ rot(claw))
    plant(p, off)
    return p


def frames_of(fn, n):
    return [fn(i / FPS) for i in range(n)]


N1, N2, N3 = round(T1 * FPS), round(LOOP2 * FPS), round(.75 * FPS)
I = frames_of(idle, N1 + 1)
IDLE0 = I[0]
F = frames_of(running, N2 + 1)
A = frames_of(attack, N3)
result = {'1_Cerberus_Idle': bake('1_Cerberus_Idle', I[:N1], BONES, TONGUES), '2_Cerberus_Run': bake('2_Cerberus_Run', F[:N2], BONES, TONGUES),
          '3_Cerberus_Attack': bake('3_Cerberus_Attack', A, BONES, TONGUES),
          'seams (studs, degrees)': [seam(I[0], I[N1], BONES), seam(F[0], F[N2], BONES), seam(I[0], A[0], BONES), seam(I[0], A[-1], BONES)]}
PAWS = [l[2] for l in LEGS.values()]
usar('1_Cerberus_Idle')
result['idle paws'] = lowest(PAWS, range(1, N1 + 1, 45))
usar('2_Cerberus_Run')
result['run paws'] = lowest(PAWS, range(1, 25, 3))
usar('3_Cerberus_Attack')
result['attack paws'] = lowest(PAWS, range(1, N3 + 1, 5))
usar('1_Cerberus_Idle')
bpy.context.scene.frame_set(1)
result['conferir'], result['panel'] = conferir(), instalar_painel("Cerberus")
LOWER = [l[1] for l in LEGS.values()]
for a, n in (('1_Cerberus_Idle', N1), ('2_Cerberus_Run', N2), ('3_Cerberus_Attack', N3)):
    usar(a)
    z = lowest(LOWER, range(1, n + 1, 3))
    result['shins ' + a] = min((min(v), f) for f, v in z.items())
usar('1_Cerberus_Idle')
bpy.context.scene.frame_set(1)
