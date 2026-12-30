"""Animations of the Ancient Frost Serpent. 1_FrostSerpent_Sleep, 5 s loop: the neck coiled on top of the body, the head resting on it, eyes closed, breathing.
2_FrostSerpent_Wake, 2.1 s: opens the eyes, lifts the head, uncoils (the head goes once round while it rises), roars and settles. It starts on frame 1 of the sleep and ends in the pose of the model.
3_FrostSerpent_Bite, 0.75 s: stops running, pulls back, strikes at the height of a player and bites. The body stays stretched on the ground: it starts and ends on frame 1 of the run.
4_FrostSerpent_Run, 0.6 s loop: the coil opens and the body runs behind in waves, the neck leaning forward; it stays in place.
The neck is drawn as a line in the world: every pose gives a direction to each piece, and the pieces turn from one pose to the next, so the body stays on the ground."""
FPS = 60
KIT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\_Kit\animation_kit.py"
exec(open(KIT, encoding="utf-8").read())
exec(open(KIT.replace('animation_kit', 'motion_kit'), encoding="utf-8").read())
BODY, K = 'Anim_Corpo', .0135
NECK = ['Neck_%02d' % i for i in range(1, 13)]               # 1 = at the ground
COIL = ['Body_%02d' % i for i in range(1, 15)]
TAIL = ['Tail_%02d' % i for i in range(1, 11)]
BEARD = sorted(o.name for o in O if o.name.startswith('Beard_') and o.type == 'MESH')
WHISK = ['Whisker_Left', 'Whisker_Right']
MOVES = [BODY] + NECK + COIL + TAIL + ['Head', 'Jaw'] + BEARD + WHISK
SCALED = ['Eyelids']
clear_animations()
joints(*(MOVES + SCALED))
END = {n: V(O[n]['end']) for n in NECK}
LEN = [(END[n] - AT[n]).length for n in NECK]
RF = [frame(END[n] - AT[n], O[n]['back']) for n in NECK]


def Q(dx, sx, h):
    """pixels of the reference, h = height over the ground"""
    return V((dx * K, (sx - 850) * K, h * K))


# ================================================================ poses of the neck: one world rotation for each piece
def spline(pts, n=16):
    p = [V(q) for q in pts]
    p = [p[0] * 2 - p[1]] + p + [p[-1] * 2 - p[-2]]
    out = []
    for i in range(1, len(p) - 2):
        a, b, c, d = p[i - 1:i + 3]
        for k in range(n):
            t = k / n
            out.append(.5 * ((2 * b) + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return out + [p[-2], p[-2] + (p[-2] - p[-3]).normalized() * 4]


def lay(pts, flat=False):
    """turns the pieces along a line from the ground to the head. flat: the back looks up; otherwise the line is on the plane X = 0"""
    line, at, i, out = spline(pts), AT[NECK[0]].copy(), 0, []
    for L, rf in zip(LEN, RF):
        while i < len(line) - 2 and (line[i + 1] - at).length < L:
            i += 1
        a, b, lo, hi = line[i], line[i + 1], 0., 1.
        for _ in range(24):
            m = (lo + hi) / 2
            lo, hi = (m, hi) if (a.lerp(b, m) - at).length < L else (lo, m)
        d = (a.lerp(b, lo) - at).normalized()
        out.append((frame(d, (0, 0, 1) if flat else (0, d.z, -d.y)) @ rf.transposed()).to_quaternion())
        at = at + d * L
    return out


REST = [ID.to_quaternion() for _ in NECK]
SPIRAL = []
for a, r, h in ((-88, 96, 45), (-66, 94, 60), (-42, 92, 84), (-15, 88, 104), (15, 84, 114), (45, 82, 119), (75, 81, 122), (105, 80, 124), (135, 80, 127), (165, 80, 134), (195, 82, 145), (218, 86, 152), (232, 92, 154)):
    SPIRAL.append(Q(r * cos(rad(a)), 885 + r * sin(rad(a)), h))
COILED = lay(SPIRAL, True)
SPRING = lay([Q(0, *q) for q in ((792, 45), (766, 70), (764, 114), (790, 156), (840, 188), (892, 222), (924, 266), (924, 312), (902, 346), (870, 360), (836, 360))])
LUNGE = lay([Q(0, *q) for q in ((792, 45), (754, 70), (724, 130), (682, 186), (612, 222), (532, 236), (446, 230), (380, 222))])
PROUD = lay([Q(0, *q) for q in ((792, 45), (766, 72), (758, 118), (774, 164), (810, 210), (850, 256), (878, 305), (884, 352), (872, 396), (846, 424), (812, 434))])


def angles(w):
    """turn round Z (without jumps along the chain) and rise of each piece: 0 = level, 90 = up, more = leans back"""
    yaw, up, last = [], [], 0.
    for q, rf in zip(w, RF):
        d = q @ rf.col[1]
        if abs(d.x) < 1e-5:
            a, b = 0., math.degrees(math.atan2(d.z, -d.y))
        else:
            a, b = math.degrees(math.atan2(d.x, -d.y)), math.degrees(math.asin(max(-1, min(1, d.z))))
        a += 360 * round((last - a) / 360)
        yaw.append(a)
        up.append(b)
        last = a
    return yaw, up


C_YAW, C_UP = angles(COILED)                                 # the coil is almost a full turn: it can only open by going back round
R_UP, P_UP = angles(REST)[1], angles(PROUD)[1]
C_FIX = [(rot(0, 0, a) @ rot(r - u)).to_quaternion().inverted() @ q for a, r, u, q in zip(C_YAW, R_UP, C_UP, COILED)]      # what the two angles leave out


def neck(p, w, head):
    """w: list of rotations in the world; head: rotation of the head in the world"""
    old = ID
    for n, q in zip(NECK, w):
        m = q.to_matrix()
        p.turn(n, old.transposed() @ m)
        old = m
    p.turn('Head', old.transposed() @ head)


def mixed(a, b, k):
    """k: one value for each piece"""
    return [x.slerp(y, q) if x.dot(y) >= 0 else x.slerp(-y, q) for x, y, q in zip(a, b, k)]


def hang(p, swing=(0, 0), k=1., yaw=0.):
    """beard and whiskers hang from the head by their weight. swing: degrees backwards and to the left; k: how much they follow the weight"""
    for names, par in ((BEARD, 'Jaw'), (WHISK, 'Head')):
        w = p.world(par)[1]
        for i, n in enumerate(names):
            z = .8 + .4 * ((i * 7) % 5) / 4
            free = w.transposed() @ rot(swing[0] * z, swing[1] * z, 0) @ rot(0, 0, yaw)
            q = ID.to_quaternion().slerp(free.to_quaternion(), k)
            p.turn(n, q.to_matrix())


# ================================================================ sleep
TS = 5.
YAW = 38.


def drape():
    """how each tendril lies while the head rests: spread to its side, over the coil"""
    out = {}
    for n in BEARD + WHISK:
        s = 1 if 'Left' in n else -1 if 'Right' in n else 0
        i = int(n[-1]) if n[-1].isdigit() else 0
        out[n] = rot({0: 24, 1: 12, 2: 26, 3: 20, 4: 26, 5: 10, 6: 0, 7: 0, 8: 24, 9: 20}[i], -(s or -1) * {0: 52, 1: 14, 2: 24, 3: 58, 4: 50, 5: 62, 6: 60, 7: 52, 8: 44, 9: 34}[i], 0)
    return out


DRAPE = drape()


def lying(p, k):
    for n, m in DRAPE.items():
        p.turn(n, ID.to_quaternion().slerp(m.to_quaternion(), k).to_matrix())


def sleep(t):
    p = Pose()
    w = 2 * pi * t / TS
    br = .5 - .5 * cos(w + .35 * sin(w))                      # in, a short pause, out
    lift = [turn(COILED[i].to_matrix().col[0], a * br).to_quaternion() @ q for i, (q, a) in enumerate(zip(COILED, (0, .8, 1.6, 1.8, 1.2, .4, 0, -.4, -.8, -.8, -.6, -.2)))]
    neck(p, lift, rot(0, 0, YAW) @ rot(-9 - 1.8 * br, 3, 0))
    p.add('Jaw', -1 + 2.6 * br)
    lying(p, 1)
    for n in BEARD:
        p.add(n, 1.2 * sin(w - .7 - .3 * (len(n) % 3)))
    wave(p, TAIL[-6:], t / TS, .8, 1, .5, 'z', 0, .30)
    p.size('Eyelids', 1)
    return p


# ================================================================ wake
TW = 4.                                                      # the scene is written in 4 s and played in WAKE seconds
WAKE = 2.1
PACE = ((-1, -1), (0, 0), (.20, .52), (.44, 1.08), (1.22, 2.62), (1.42, 2.95), (1.70, 3.28), (WAKE, TW), (WAKE + 1, TW + 1))      # (seconds played, seconds of the scene): the eyes and the lifting of the head are the shortest


def fast_wake(t):
    if t <= 0 or t >= WAKE:
        return wake(0 if t <= 0 else TW)
    r = .07 * min(1, t / .07, (WAKE - t) / .07)              # average of the moments around, so the pace never changes at once
    at = lambda x: next(a[1] + (b[1] - a[1]) * (x - a[0]) / (b[0] - a[0]) for a, b in zip(PACE, PACE[1:]) if x <= b[0])
    return wake(sum(at(t + r * k / 4) for k in range(-4, 5)) / 9)


def wake(t):
    if t <= 0:
        return sleep(0)
    p = Pose()
    tall = pulse(t, 2.50, 2.90, 3.20, 3.90)
    w = []
    for i in range(12):
        look = ease(.55, 1.05, t) * (1 - ease(1.2, 1.8, t)) * (0, 0, 0, 0, 0, 0, 3, 6, 9, 11, 13, 14)[i]      # the head comes up before the neck
        a = C_YAW[i] * (1 - ease(1.05 + .012 * i, 2.62 + .012 * i, t))
        u = C_UP[i] + look + (R_UP[i] - C_UP[i]) * ease(1.15, 2.60, t)
        u += (P_UP[i] - u) * tall * min(1, i / 5)          # the foot of the neck stays, so the belly does not open
        w.append((rot(0, 0, a) @ rot(R_UP[i] - u)).to_quaternion() @ C_FIX[i].slerp(REST[i], ease(1.1, 2.6, t)))
    gape = pulse(t, 2.62, 2.92, 3.24, 3.55)
    roar = pulse(t, 2.85, 2.93, 3.17, 3.36) * sin(2 * pi * 13 * t)
    yaw = (YAW + 360) * (1 - ease(1.05, 2.70, t)) - 24 * pulse(t, .60, 1.0, 1.1, 1.7)
    pitch = track(t, (0, -9), (.45, -9), (.95, -20), (1.5, -4), (2.45, 6), (2.92, -24), (3.2, -22), (3.65, 4), (TW, 0))
    spin = pulse(t, 1.2, 1.7, 2.1, 2.7)
    neck(p, w, rot(0, 0, yaw + 2.2 * roar) @ rot(pitch, 3 * (1 - ease(.5, 1, t)) + 1.2 * roar + 9 * spin, 0))
    p.add('Jaw', track(t, (0, -1), (.5, 0), (1, 5), (1.4, 0), (TW, 0)) + 40 * gape + 1.5 * roar)
    down = ease(.60, 1.35, t)
    q = rot(0, 0, yaw) @ V((-20 * spin, 0, 0))               # the beard stays behind while the head goes round
    sw = 9 * sin(2 * pi * 1.3 * (t - 2.5)) * pulse(t, 2.4, 2.7, 3.2, 3.9)
    hang(p, (sw + 14 * gape - q.y, 5 * roar - q.x), down * (1 - ease(3.45, TW, t)), yaw)
    lying(p, 1 - down)
    for n in BEARD:
        p.add(n, 1.2 * sin(-.7 - .3 * (len(n) % 3)) * (1 - down))
    wave(p, TAIL[-6:], 0, .8 * (1 - ease(.8, 1.6, t)), 1, .5, 'z', 0, .30)
    wave(p, TAIL[-7:], t, 3 * pulse(t, 1.1, 1.6, 3.0, 3.9), 1.2, .5, 'z', 0, .15)
    # two slow blinks before the eyes stay open
    p.size('Eyelids', max(1 - ease(.18, .30, t), pulse(t, .48, .56, .66, .76), pulse(t, 1.10, 1.14, 1.17, 1.22)))
    return p


# ================================================================ run
TR = .6
LOW = COIL + TAIL
B_LEN = {n: (V(O[n]['end']) - AT[n]).length for n in LOW}
B_RF = {n: frame(V(O[n]['end']) - AT[n], O[n]['back']) for n in LOW}
B_TH = {n: O[n]['thick'] for n in LOW}
WAVE, AMP = 5.0, .85                                         # length and half width of the wave on the ground
RUNNER = lay([Q(0, *q) for q in ((792, 49), (756, 66), (734, 108), (736, 158), (754, 206), (768, 252), (760, 298), (730, 328), (690, 338), (640, 332))])


TAIL_Y = [0.]


def ground_body(p, t, amp=1., ahead=0.):
    """the body stretched on the ground in waves, on a track that stays still while the body goes along it.
    amp: size of the waves; ahead: how far the foot of the neck moves forward. TAIL_Y keeps how far back the tail ends"""
    w = 2 * pi * t / TR
    a0 = AT[COIL[0]] - V((0, ahead, 0))
    kx = 2 * pi / WAVE
    side = lambda y: amp * AMP * (.20 + .80 * ease(0, 2.6, y)) * sin(kx * y - w) * (1 - .30 * ease(7, 11, y))
    p.add(BODY, 0, 0, 0, (side(0) - a0.x, -ahead, 0))
    y, P0, old = 0., V((side(0), a0.y, a0.z)), ID
    for n in LOW:
        h = B_TH[n] * 1.06 + .06
        z = lambda y: h + (a0.z - h) * (1 - ease(-.2, 1.5, y))
        lo, hi = 0, B_LEN[n]
        at = lambda q: V((side(y + q), a0.y + y + q, z(y + q)))
        for _ in range(22):
            m = (lo + hi) / 2
            lo, hi = (m, hi) if (at(m) - P0).length < B_LEN[n] else (lo, m)
        d = (at(lo) - P0).normalized()
        new = frame(d) @ B_RF[n].transposed()
        p.turn(n, old.transposed() @ new)
        old, y, P0 = new, y + lo, P0 + d * B_LEN[n]
    TAIL_Y[0] = P0.y


def running(t):
    """neck, head, jaw and swing of the beard while it runs"""
    w = 2 * pi * t / TR
    ws = []
    for i, q in enumerate(RUNNER):                           # the wave climbs the neck and dies before the head
        k = 1 - i / 13
        ws.append((rot(1.6 * sin(2 * w - .25 * i), 0, 13 * k * sin(w + .9 + .32 * i)) @ q.to_matrix()).to_quaternion())
    return ws, rot(3 + 2.0 * sin(2 * w - 2.6), 2.5 * sin(w + 1.2), 3 * sin(w + 4.2)), 9 + 3 * sin(2 * w - 1.2), (34 + 7 * sin(2 * w - 1.6), 7 * sin(w + 2.2))


def flutter(p, t, k=1.):
    """the wind shakes each tendril at its own moment"""
    w = 2 * pi * t / TR
    for i, n in enumerate(BEARD + WHISK):
        p.add(n, 5 * k * sin(2 * w - 1.7 * i), 0, 4 * k * sin(w - 1.1 * i))


def run(t):
    """the coil opens and the body runs behind in waves; the head stays steady"""
    p = Pose()
    ground_body(p, t)
    ws, head, jaw, swing = running(t)
    neck(p, ws, head)
    p.add('Jaw', jaw)
    hang(p, swing)
    flutter(p, t)
    return p


# ================================================================ bite
TA = .75
HIT = .36


def strike(t):
    """it stops running and strikes: the body stays stretched on the ground, its waves open and push the neck, the tail stays where it is"""
    p = Pose()
    k = lambda i, *q: track(t - .0022 * i * pulse(t, .02, .10, .55, .70), *q)
    back = [k(i, (0, 0), (.19, 1), (.225, 1), (.33, 0), (TA, 0)) for i in range(12)]
    hit = [k(i, (0, 0), (.215, 0), (.345, 1), (.46, .97), (TA, 0)) for i in range(12)]
    gape = track(t, (.03, 0), (.21, .60), (.30, 1), (.335, 1), (HIT + .015, .10), (.47, .10), (.62, 0))
    shake = pulse(t, HIT + .01, HIT + .03, .45, .55) * sin(2 * pi * 10 * (t - HIT))
    amp = 1 + .12 * back[0] - .38 * hit[0]
    ground_body(Pose(), 0)
    end = TAIL_Y[0]
    ground_body(Pose(), 0, amp)
    ground_body(p, 0, amp, TAIL_Y[0] - end)
    ws, h0, jaw, _ = running(0)
    w = mixed(mixed(ws, SPRING, [.9 * x for x in back]), LUNGE, hit)
    m = max(back[0], hit[0])                                 # the turn of the head while running fades during the blow
    h0 = h0.to_quaternion().slerp(ID.to_quaternion(), m).to_matrix()
    neck(p, w, rot(0, 0, 5 * shake) @ rot(6 * back[0] * (1 - gape) - 20 * gape * (1 - .2 * back[0]) + 7 * hit[0] * (1 - gape), 0, 0) @ h0)
    p.add('Jaw', jaw * (1 - m) + 46 * gape)
    return p


def bite(t):
    p = strike(t)
    v = p.world('Head')[0] - strike(max(0, t - .085)).world('Head')[0]
    calm = pulse(t, 0, .14, .55, TA)                         # 0 = the beard of the run
    sx, sy = running(0)[3]
    hang(p, (sx + (max(-22, min(48, -13 * v.y)) - sx) * calm, sy * (1 - calm)))
    flutter(p, 0, 1 - calm)
    p.size('Eyelids', 0)
    return p


result = make_actions('Ancient Frost Serpent', [('1_FrostSerpent_Sleep', sleep, TS, True), ('2_FrostSerpent_Wake', fast_wake, WAKE, False), ('3_FrostSerpent_Bite', bite, TA, False), ('4_FrostSerpent_Run', run, TR, True)], MOVES, SCALED)
model = Pose()
model.size('Eyelids', 0)
result['seam 2_FrostSerpent_Wake'] = (seam(sleep(0), fast_wake(0), MOVES), seam(model, fast_wake(WAKE), MOVES), 'sleep, then the model')
result['seam 3_FrostSerpent_Bite'] = (seam(run(0), bite(0), MOVES), seam(run(0), bite(TA), MOVES), 'with the run')
bpy.data.actions['3_FrostSerpent_Bite'].pose_markers.new('BiteImpact').frame = 1 + round(HIT * FPS)
bpy.data.actions['2_FrostSerpent_Wake'].pose_markers.new('Roar').frame = 1 + round(1.41 * FPS)
usar('1_FrostSerpent_Sleep')
