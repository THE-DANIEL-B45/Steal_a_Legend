"""Animations of Fenrir. Run inside Blender with Fenrir.blend open; it replaces the three of them.
1_Fenrir_Idle, 6 s loop: stands on the base, pants like a dog and wags the tail; in the middle it shuts the mouth, listens and pants again.
2_Fenrir_Run, 3.6 s loop: eight gallops of 0.45 s in place (long, so that the blinks are not at every gallop).
3_Fenrir_Attack, 0.75 s: leans back on the hind legs, jumps forward and bites. Starts and ends on frame 1 of the idle."""
FPS = 60
KIT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\_Kit\animation_kit.py"
exec(open(KIT, encoding="utf-8").read())

K = 12 / 1271
TAIL = ['Tail_Base', 'Tail_Middle', 'Tail_Upper', 'Tail_Tip']
LEGS = {(a, s): (f'{a}_{s}_Upper_Leg', f'{a}_{s}_Lower_Leg', f'{a}_{s}_Paw') for a in ('Front', 'Hind') for s in ('Left', 'Right')}
SCALED = ['Tongue_Tip', 'Belly_Fur', 'Chest']
BONES = ['Main_Body', 'Belly_Fur', 'Shoulder_Mane', 'Neck', 'Mane', 'Chest', 'Head', 'Jaw', 'Tongue', 'Tongue_Tip', 'Ear_Left', 'Ear_Right', 'Eyelid_Left', 'Eyelid_Right'] + TAIL + [x for l in LEGS.values() for x in l]
clear_animations()
joints(*BONES)


def mouth(p, gape, out=0., lick=0., side=0.):
    """gape: degrees the jaw opens. out: 0 = tongue inside, 1 = hanging over the front teeth"""
    p.add('Jaw', gape)
    p.add('Tongue', 0, 0, side * .5, (0, -44 * K * out, 5 * K * out))
    p.add('Tongue_Tip', (46 + lick) * out, 0, side)
    p.size('Tongue_Tip', 1 + .45 * out)


def pant(p, a, k=1.):
    """dog breath. a = phase, k = 0 shuts the mouth. The jaw beats, the tongue follows a little late, chest and belly fill"""
    mouth(p, k * (17 + 4.5 * sin(a)), k, 9 * sin(a - .9), 4 * k * sin(a * .4))
    p.add('Head', k * (-3 + 1.2 * sin(a - .4)))
    p.size('Belly_Fur', 1 + .022 * (.3 + .7 * k) * sin(a))
    p.add('Belly_Fur', loc=(0, 0, -.05 * (.3 + .7 * k) * sin(a)))
    p.size('Chest', 1.012 + .018 * (.3 + .7 * k) * sin(a))
    p.add('Mane', .7 * k * sin(a - .8))
    p.add('Shoulder_Mane', .5 * k * sin(a - .5))


def ears(p, back=0., out=0., left=0., right=0.):
    p.add('Ear_Left', -back - left, out)
    p.add('Ear_Right', -back - right, -out)


def lids(p, c):
    """c: 0 = open, 1 = shut. The lid comes out of the socket with the top first"""
    c = max(0, min(1, c))
    top, low = (30 + 5 * (1 - c)) * min(1, c / .35), 30 * max(0, (c - .12) / .88)
    for e, j in (('Left', 1), ('Right', -1)):
        d = V((j * .62, -1, .12)).normalized()
        p.turn('Eyelid_' + e, turn(V((0, 0, 1)).cross(d), math.degrees(math.atan((top - low) / 48))), d * (top + low) / 2 * K)


def blink(t, *starts):
    """a blink of 0.17 s at each time"""
    return max(track(t, (a, 0), (a + .05, 1), (a + .08, 1), (a + .17, 0)) for a in starts)


def wag(p, a, k, lift=0.):
    for i, c in enumerate(TAIL):
        p.add(c, -lift * (1, .5, .3, .2)[i], 0, k * (1, .5, .5, .5)[i] * sin(a - i * .55))


SOLE = {n: [v.co.copy() for v in O[n].data.vertices] for l in LEGS.values() for n in l[1:]}
MISS = [0]


def plant(p, off=None):
    for key, l in LEGS.items():
        o, tw = (off or {}).get(key, (V(), ID))
        for _ in range(5):                                      # if the shin would touch the ground, the heel rises
            dip = shin(p, l, o, tw)
            if dip > -.01:
                break
            tw = rot(-55 * dip) @ tw


def shin(p, l, o, tw):
    low = min((tw @ v).z for v in SOLE[l[2]]) + AT[l[2]].z + o.z          # a tilted paw never goes into the ground
    goal = AT[l[2]] + o + V((0, 0, max(0, -low)))
    pp, pq = p.world('Main_Body')
    H, A = AT[l[0]], AT[l[2]]
    rest = A - H
    elbow = (AT[l[1]] - H) - rest * ((AT[l[1]] - H).dot(rest) / rest.length_squared)
    q = (pq @ rest).rotation_difference(goal - (pp + pq @ (H - AT['Main_Body'])))
    limb(p, *l, goal, tw, q @ (pq @ elbow))
    MISS[0] = max(MISS[0], (p.world(l[2])[0] - goal).length)              # how far a stretched leg is from its place
    a, q = p.world(l[1])
    return min((q @ v).z for v in SOLE[l[1]]) + a.z


# ================================================================ idle
T1 = 6.


def idle(t):
    p = Pose()
    w = 2 * pi / T1
    br = 2 * pi * 2.5 * t                                       # 2.5 breaths a second
    hear = track(t, (2.55, 0), (2.8, 1), (4.0, 1), (4.35, 0))   # something moved: mouth shut, ears up, head tilted
    k = 1 - hear
    look = track(t, (0, 0), (.9, 13), (1.7, 11), (2.5, -3), (2.85, -20), (3.9, -21), (4.6, 4), (6, 0))
    p.add('Main_Body', .5 * sin(br) * (.3 + .7 * k), .9 * sin(w * t), 1.1 * sin(2 * pi * 2 * t - .6) * (.4 + .6 * k), (.07 * sin(w * t), 0, -.15 + .035 * sin(br) * (.3 + .7 * k)))
    p.add('Neck', 1.6 * sin(2 * w * t) - 4 * hear, 0, .35 * look, (0, 0, .05 * hear))
    p.add('Head', 0, 0, .65 * look)
    p.add('Head', 1 * hear, track(t, (0, 0), (.9, 4), (2.6, 0), (2.95, 13), (3.4, 12), (3.65, -10), (4.0, -9), (4.5, 3), (6, 0)), 0)
    pant(p, br, k)
    flick = lambda a: track(t, (a, 0), (a + .06, 1), (a + .12, .2), (a + .18, .9), (a + .32, 0))
    ears(p, 5 * k + 1.8 * k * sin(br - 1) - 6 * hear, 4 * k - 3 * hear, 20 * flick(1.35), 20 * flick(4.75))
    wag(p, 2 * pi * 2 * t, 24 * (1 - .72 * hear), 5 + 5 * hear)
    lids(p, blink(t, .55, 2.6, 3.62, 5.1, 5.34))
    plant(p)
    return p


# ================================================================ run
T2, GALLOPS = .45, 8
LOOP2 = T2 * GALLOPS
STEP = {('Hind', 'Left'): .0, ('Hind', 'Right'): .10, ('Front', 'Right'): .44, ('Front', 'Left'): .54}


def stride(u, front):
    """paw during one gallop: (offset, twist). It pushes the ground back at even speed, then swings forward"""
    S = .27
    a, b = (-1.45, 1.35) if front else (-1.65, 1.15)
    if u < S:
        k = u / S
        return V((0, a + (b - a) * k, 0)), rot(16 * ease(.7, 1, k))
    k = (u - S) / (1 - S)
    v = (b - a) / S * (1 - S)
    h = (2 * k ** 3 - 3 * k * k + 1) * b + (k ** 3 - 2 * k * k + k) * v * .55 + (-2 * k ** 3 + 3 * k * k) * a + (k ** 3 - k * k) * v * .55
    return V((0, h, (1.35 if front else 1.1) * sin(pi * k) ** 1.2)), rot(16 + (20 if front else 46) * sin(pi * min(1, k * 1.15)) - 16 * ease(.55, 1, k))


def running(t):
    p = Pose()
    a = 2 * pi * t / T2
    f = lambda c, d=0.: cos(a - 2 * pi * c - d)                 # 1 when the phase is c
    p.add('Main_Body', 6 * f(.62) + 1, 1.2 * sin(a), 1.2 * sin(a + .6), (0, .14 * f(.2), -.62 + .20 * f(.91) + .06 * cos(2 * a - 4 * pi * .91)))
    p.add('Neck', -4.5 * f(.72) + 9, 0, 1.2 * sin(a), (0, 0, .04 * f(1.0)))
    b = 2 * pi * 11 * t / LOOP2
    mouth(p, 19 + 5 * sin(b), 1, -4 + 14 * f(.95) + 5 * sin(b - .9), 9 * sin(a + .5))
    p.add('Head', -3.5 * f(.78) - 9, 2.2 * sin(a), 0)
    ears(p, 20 + 11 * f(1.01), 5 * f(1.07))
    p.add('Mane', 2.4 * f(.98))
    p.add('Shoulder_Mane', 1.6 * f(1.02))
    p.add('Belly_Fur', 0, 0, 0, (0, 0, .05 * f(1.05)))
    wag(p, 2 * pi * 12 * t / LOOP2, 13, 12 + 9 * f(.4))
    lids(p, blink(t, .7, 2.3, 2.95))
    plant(p, {l: stride((t / T2 - c) % 1, l[0] == 'Front') for l, c in STEP.items()})
    return p


# ================================================================ attack
T3 = .75
END = T3 - 1 / FPS


def attack(t):
    p = Pose()
    for n, v in IDLE0.items():                                  # the pose of the idle fades out and comes back
        k = 1 - ease(0, .12, t) + ease(.56, END, t)
        l, r, s = v
        p[n] = (l * k, ID.to_quaternion().slerp(r.to_quaternion(), k).to_matrix(), 1 + (s - 1) * k)
    for l in LEGS.values():
        for x in l:
            p.pop(x, None)
    back = track(t, (0, 0), (.17, 1), (.26, 1.12), (.36, 0))    # weight on the hind legs
    go = track(t, (.26, 0), (.375, 1), (.50, .92), (END, 0))    # the jump
    shake = track(t, (.40, 0), (.44, 1), (.54, .7), (.62, 0)) * sin(2 * pi * 8 * (t - .40))
    p.add('Main_Body', -7.5 * back + 5 * go, 0, 2.5 * shake, (0, 1.75 * back - 2.0 * go, -1.05 * back - .50 * go))
    p.add('Neck', 13 * back + 6 * go, 0, 5 * shake, (0, .22 * back - .38 * go, -.10 * back))
    # the nose rises as the mouth opens and comes down with the bite
    p.add('Head', track(t, (0, 0), (.17, -4), (.26, -7), (.345, -24), (.405, 9), (.50, 6), (END, 0)), 7 * shake, 9 * shake)
    growl = sin(2 * pi * 15 * t) * back
    mouth(p, track(t, (0, 0), (.15, 7), (.26, 12), (.345, 44), (.375, 41), (.405, 1), (.56, 2), (END, 0)) + 1.2 * growl)
    ears(p, 28 * max(min(1, back), go), 4 * back)
    p.add('Mane', -4 * back + 3 * go)
    p.add('Shoulder_Mane', -2 * back + 1.5 * go)
    wag(p, 2 * pi * 3 * t, 6 * max(back, go), -7 * back + 17 * go)
    lids(p, max(.34 * min(1, back), blink(t, .56)))
    off = {}
    for s, d in (('Left', 0), ('Right', .02)):
        far = track(t, (.25 + d, 0), (.365 + d, 1), (.545 + d, 1), (.70 + d, 0))
        up = .75 * sin(pi * ease(.25 + d, .365 + d, t)) + .5 * sin(pi * ease(.545 + d, .70 + d, t))
        off['Front', s] = V((0, -1.55 * far, up)), rot(10 * sin(pi * ease(.25 + d, .365 + d, t)) + 8 * sin(pi * ease(.545 + d, .70 + d, t)))
        off['Hind', s] = V(), rot(20 * go)                      # the heels push
    plant(p, off)
    return p


def frames_of(fn, n):
    MISS[0] = 0
    r = [fn(i / FPS) for i in range(n)]
    return r, round(MISS[0], 3)


N1, N2, N3 = round(T1 * FPS), round(LOOP2 * FPS), round(T3 * FPS)
I, m1 = frames_of(idle, N1 + 1)
IDLE0 = I[0]
R, m2 = frames_of(running, N2 + 1)
A, m3 = frames_of(attack, N3)


def jump(frames):
    """largest turn of a joint between two frames: (degrees, joint, frame)"""
    zero = (V(), ID, 1)
    return max((round(math.degrees((a.get(n, zero)[1].transposed() @ b.get(n, zero)[1]).to_quaternion().angle), 1), n, i + 2) for i, (a, b) in enumerate(zip(frames, frames[1:])) for n in BONES)


result = {'baked': [bake('1_Fenrir_Idle', I[:N1], BONES, SCALED), bake('2_Fenrir_Run', R[:N2], BONES, SCALED), bake('3_Fenrir_Attack', A, BONES, SCALED)],
          'seams (studs, degrees)': [seam(I[0], I[N1], BONES), seam(R[0], R[N2], BONES), seam(I[0], A[0], BONES), seam(I[0], A[-1], BONES)],
          'paw misses': (m1, m2, m3), 'jumps': [jump(x) for x in (I, R, A)]}
PAWS, LOWER = [l[2] for l in LEGS.values()], [l[1] for l in LEGS.values()]
for a, n, step in (('1_Fenrir_Idle', N1, 30), ('2_Fenrir_Run', 27, 2), ('3_Fenrir_Attack', N3, 3)):
    usar(a)
    z = lowest(PAWS + LOWER, range(1, n + 1, step))
    result['lowest ' + a] = min((min(v), f) for f, v in z.items())
usar('1_Fenrir_Idle')
bpy.context.scene.frame_set(1)
result['conferir'], result['panel'] = conferir(), instalar_painel("Fenrir")
