"""Animations of The Serpent Queen (Medusa). Run inside Blender with The_Serpent_Queen_Medusa.blend open; it replaces the three of them.
1_Medusa_Idle, 5 s loop: breathes, looks to both sides, every hair snake moves on its own, the companion undulates on her arms.
2_Medusa_Run, 1 s loop: slithers in place; a wave travels down the stretched tail, hair thrown back.
3_Medusa_Attack, 0.75 s: twists, throws the right arm forward and the companion strikes and bites. Starts and ends on frame 1 of the idle."""
KIT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\_Kit\animation_kit.py"
exec(open(KIT, encoding="utf-8").read())
from bisect import bisect

BODY = 'Anim_Corpo'
TAIL = [f'Serpent_Tail_{i + 1:02}' for i in range(21)]
NECK = [f'Companion_Neck_{i + 1:02}' for i in range(9)]
BACK = [f'Companion_Back_{i + 1:02}' for i in range(12)]
HAIR = []
for k in range(1, 17):
    n = [f'Snake_{k:02}_{j}' for j in range(1, 5) if f'Snake_{k:02}_{j}' in O]
    HAIR.append(n + [f'Snake_{k:02}_Head'])
ARMS = [f'{s}_{x}' for s in ('Right', 'Left') for x in ('Upper_Arm', 'Forearm', 'Hand')]
BONES = [BODY, 'Torso', 'Neck', 'Head', 'Skirt', 'Eyelids', 'Companion_Head', 'Companion_Jaw', 'Companion_Tongue'] + ARMS + TAIL + NECK + BACK + sum(HAIR, [])
clear_animations()
joints(*BONES)
END = {n: V(O[n]['end']) for n in TAIL + NECK + BACK}
UP = {n: V(O[n]['up']) for n in TAIL + NECK + BACK}


def lay(p, chain, pts, ups):
    """puts a chain along world points, one far end per piece, with the back of each piece towards ups"""
    for n, q, u in zip(chain, pts, ups):
        par = O[n].parent.name
        pp, pq = p.world(par)
        a = pp + pq @ (AT[n] - AT[par])
        r = basis(V(q) - a, V(u)) @ basis(END[n] - AT[n], UP[n]).transposed()
        p[n] = (V(), pq.transposed() @ r, 1)


def rest_tail(p, off=V(), sway=0):
    """the coil stays on the floor; only the column follows the hips"""
    pts = [END[n] + V(off) * max(0, 1 - (i + 1) / 6) ** 1.3 for i, n in enumerate(TAIL)]
    lay(p, TAIL, pts, [UP[n] for n in TAIL])
    for i, n in enumerate(TAIL[17:]):
        p.add(n, 0, sway * (1 + .3 * i), sway * .5)


def hair(p, wave, back=0, lag=None):
    """wave(k, j) -> (x, y, z) of joint j of snake k; back: degrees thrown towards +Y, whatever the way the snake points"""
    for k, ch in enumerate(HAIR):
        for j, n in enumerate(ch):
            if j:
                p.add(n, *wave(k, j))
            b = lag(k, j) if lag else back
            if b:
                far = AT[ch[j + 1]] if j + 1 < len(ch) else AT[n] + (AT[n] - AT[ch[j - 1]])
                d = far - AT[n]
                axis = d.cross(V((0, 1, 0)))
                if axis.length > 1e-3:
                    p.turn(n, turn(axis, b * (.12 if j == 0 else 1)))


W5 = 2 * pi / 5


def idle(t):
    p = Pose()
    br = sin(2 * W5 * t)
    off = V((.05 * sin(W5 * t), 0, -.02 + .02 * br))
    p.add(BODY, 0, 1.0 * sin(W5 * t), 1.5 * sin(W5 * t + .6), off)
    rest_tail(p, off, 3 * sin(W5 * t - .8))
    p.add('Torso', -1.6 * br, 1.2 * sin(W5 * t + .5), 1.4 * sin(W5 * t + 1), (0, 0, .018 * br))
    p.add('Skirt', .8 * sin(2 * W5 * t - .8), .8 * sin(W5 * t - .7))
    yaw = track(t, (0, 0), (.35, 0), (.95, 27), (1.8, 25), (2.6, -27), (3.7, -25), (4.6, 0), (5, 0))
    p.add('Neck', .5 * br, 0, yaw * .35)
    p.add('Head', track(t, (0, 0), (1, -3), (1.9, 2), (2.8, -2), (3.7, 3), (5, 0)) + .8 * sin(2 * W5 * t - .6), track(t, (0, 0), (1, 4), (1.8, 4), (2.7, -4), (3.7, -4), (4.7, 0)), yaw * .65)
    p.size('Eyelids', 1 if any(a <= t <= a + .10 for a in (.55, 2.2, 4.1)) else 0)
    for s, k, d in (('Right', 1, 0), ('Left', -1, .7)):
        lift = 2.6 * sin(W5 * t - d) + .8 * br
        p.add(s + '_Upper_Arm', -1.5 * br, k * lift, 0)
        p.add(s + '_Forearm', -3 - 2.5 * sin(W5 * t - d - .5), k * 1.5 * sin(2 * W5 * t - 1 - d), 0)
        p.add(s + '_Hand', 2.5 * sin(2 * W5 * t - 1.6 - d), 0, k * 5 * sin(W5 * t - 1.5 - d))

    def wave(k, j):
        f, g, a = 1 + k % 2, 1 + (k // 2) % 3, k * 2.399          # whole turns in the loop, each snake its own
        q = 1.15 if j == len(HAIR[k]) - 1 else .8
        side = 1 if k < 9 else .8
        return (q * side * 5 * sin(f * W5 * t + a - j * .8) - q * side * 5 * sin(a - j * .8) * 0, q * 5.5 * sin(g * W5 * t + 1.7 * a - j * .9), q * 7 * sin(f * W5 * t + 2.3 * a - j * .8))
    hair(p, wave)
    for i, n in enumerate(NECK):                  # hardly moves on the arm, more towards the head
        q = max(0, i - 2) / 6
        p.add(n, q * 2.6 * sin(W5 * t - i * .55), q * 1.6 * sin(2 * W5 * t - i * .5), q * 3.2 * sin(W5 * t - i * .5 + 1))
    p.add('Companion_Head', 3 * sin(2 * W5 * t - 2), 4 * sin(W5 * t - 2.4), track(t, (0, 0), (.8, 4), (1.7, -16), (2.7, -14), (3.6, 18), (4.3, 16), (5, 0)))
    flick = max(0, sin(W5 * t * 2 + .5)) ** 2
    p.add('Companion_Jaw', 2.5 * flick)
    p.add('Companion_Tongue', 9 * flick * sin(12 * W5 * t))
    for i, n in enumerate(BACK):
        q = max(0, i - 3) / 8
        p.add(n, q * 3 * sin(W5 * t - i * .5 + 2), q * 1.8 * sin(2 * W5 * t - i * .45), q * 3 * sin(W5 * t - i * .5 + .5))
    return p


# ---------------------------------------------------------------- slither
LEN = [(END[n] - AT[n]).length for n in TAIL]
RAD = [O[n]['r'] for n in TAIL]
TOTAL = sum(LEN)


def along(fn, start, lengths, step=.004, far=16):
    """points of a curve fn(s) separated by the length of each piece"""
    pts, a, s = [], V(start), 0
    for L in lengths:
        b = a
        while (b - a).length < L and s < far:
            s += step
            b = fn(s)
        a = a + (b - a).normalized() * L
        pts.append(a)
    return pts


def running(t):
    """1 s"""
    p = Pose()
    w = 2 * pi * t
    hip = V((.20 * sin(w), -.10 + .05 * sin(2 * w), -.18 + .05 * cos(2 * w)))
    p.add(BODY, 5, 3.0 * sin(w + .3), 7 * cos(w), hip)
    start = p.world(TAIL[0])[0]
    height = [(0, start.z), (.8, start.z - .76), (1.5, 1.58), (2.2, 1.02), (3.0, .62), (4, .44)]
    ys = [(0, start.y), (.8, start.y + .06), (1.5, start.y + .28), (2.2, start.y + .70), (3.0, start.y + 1.35), (3.6, start.y + 1.9)]

    def lin(x, tab):
        for (a, u), (b, v) in zip(tab, tab[1:]):
            if x <= b:
                k = (x - a) / (b - a)
                return u + (v - u) * k
        return tab[-1][1]

    def curve(s):
        amp = min(1, max(0, (s - 1.3) / 4)) * .92
        x = start.x * max(0, 1 - s / 2) + amp * sin(w - 1.9 * max(0, s - .3) * .85)
        far = max(0, s - 3.6)
        i, q = 0, 0
        while i < 20 and q + LEN[i] < s:
            q += LEN[i]
            i += 1
        floor = RAD[i] * .96 if s > 3.4 else 0
        return V((x, lin(s, ys) + far * .72, max(floor, lin(min(s, 4), height) if s < 3.6 else floor)))
    pts = along(curve, start, LEN)
    ups = []
    for i in range(21):
        z = pts[i].z
        k = max(0, min(1, (1.9 - z) / 1.2))
        ups.append(V((0, 1, 0)).lerp(V((0, 0, 1)), k))
    for i in (18, 19, 20):                        # the tip stays off the ground
        pts[i] = pts[i] + V((0, 0, (i - 17) ** 2 * .05))
    lay(p, TAIL, pts, ups)
    p.add('Torso', 15 + 2.5 * cos(2 * w - .5), -2.5 * sin(w), -8 * cos(w - .3))
    p.add('Skirt', 6 + 3 * cos(2 * w - 1), 3 * sin(w - .7), -2 * cos(w))
    p.add('Neck', -7, 0, -1.5 * cos(w))
    p.add('Head', -11 - 2 * cos(2 * w - 1), 2.5 * sin(w - .4), 1.5 * cos(w - .4))
    p.size('Eyelids', 0)
    for s, k, d in (('Right', 1, 0), ('Left', -1, pi)):
        p.add(s + '_Upper_Arm', 10 + 6 * cos(w + d), k * (8 + 3 * sin(2 * w + d)), 0)
        p.add(s + '_Forearm', -24 + 6 * cos(w + d - .6), k * 3, 0)
        p.add(s + '_Hand', 6 * cos(w + d - 1.2), 0, 0)

    def wave(k, j):
        a = k * 2.399
        return (4 * sin(2 * w + a - j * .9), 4 * sin(w + 1.7 * a - j * .9), 5 * sin(2 * w + 2.3 * a - j * .9))

    def lag(k, j):
        back = k >= 9                              # those that already hang behind lift a little
        return (9 if back else 21) + (4 if back else 5) * sin(2 * w - j * .8 - k * .5) - 8 * (j == len(HAIR[k]) - 1)
    hair(p, wave, lag=lag)
    for i, n in enumerate(NECK):
        q = max(0, i - 1) / 7
        p.add(n, q * (-1.8 + 2.6 * sin(2 * w - i * .5)), 0, q * 3.2 * sin(w - i * .5))
    p.add('Companion_Head', -4 + 4 * sin(2 * w - 4.5), 0, 5 * sin(w - 4))
    p.add('Companion_Jaw', 3 + 3 * sin(w))
    p.add('Companion_Tongue', 8 * sin(3 * w))
    for i, n in enumerate(BACK):
        q = max(0, i - 3) / 8
        p.add(n, q * (4 + 3.5 * sin(2 * w - i * .5)), 0, q * 4 * sin(w - i * .5 + 1))
    return p


# ---------------------------------------------------------------- strike
def attack(f):
    """f = 0..17"""
    p = Pose()
    p.update(IDLE0)
    for n in TAIL + NECK:
        p.pop(n, None)
    twist = track(f, (0, 0), (3.5, -20), (7.5, 27), (10, 25), (17, 0))
    lean = track(f, (0, 0), (3.5, -7), (7.5, 12), (10, 11), (17, 0))
    push = track(f, (0, 0), (3.5, .22), (7.5, -.42), (10, -.40), (17, 0))
    off = V((track(f, (0, 0), (7.5, .06), (17, 0)), push, track(f, (0, 0), (3.5, -.10), (7.5, -.06), (17, 0))))
    r0 = IDLE0[BODY]
    p.add(BODY, lean * .25, 0, twist * .35, off)
    rest_tail(p, r0[0] + off, 3 * sin(-.8) + track(f, (0, 0), (4, -8), (9, 14), (17, 0)))
    p.add('Torso', lean * .75, 0, twist * .65)
    p.add('Skirt', -lean * .3, 0, -twist * .15)
    p.add('Neck', -lean * .4, 0, -twist * .4)
    p.add('Head', -lean * .4 + track(f, (0, 0), (8, 4), (17, 0)), 0, -twist * .45)
    # her right arm: back, then straight ahead with the hand open towards the target
    a = track(f, (0, 0), (3.5, 24), (7.2, -84), (10, -80), (16.5, 0))
    p.add('Right_Upper_Arm', a, track(f, (0, 0), (3.5, 10), (7.2, 4), (10, 4), (16.5, 0)), track(f, (0, 0), (3.5, 0), (7.2, -30), (10, -30), (16.5, 0)))
    p.add('Right_Forearm', track(f, (0, 0), (3.5, -48), (7.6, -20), (10, -20), (16.5, 0)), track(f, (0, 0), (7.5, -18), (10, -18), (16.5, 0)), 0)
    p.add('Right_Hand', track(f, (0, 0), (4, 14), (8, -12), (16.5, 0)), 0, 0)
    p.add('Left_Upper_Arm', track(f, (0, 0), (3.5, -14), (8, 26), (17, 0)), track(f, (0, 0), (8, -10), (17, 0)), 0)
    p.add('Left_Forearm', track(f, (0, 0), (8.5, -26), (17, 0)), 0, 0)
    # the companion coils back, shoots over the arm and bites
    pull = track(f, (0, 0), (3.6, 1), (6.4, 0))
    k = track(f, (3.6, 0), (7.2, 1), (9.6, 1), (15.6, 0))
    base = [IDLE0.world(n)[0] + IDLE0.world(n)[1] @ (END[n] - AT[n]) for n in NECK]
    ups0 = [IDLE0.world(n)[1] @ UP[n] for n in NECK]
    tp, tq = p.world('Torso')
    ip, iq = IDLE0.world('Torso')
    carry = lambda q: tp + tq @ iq.transposed() @ (q - ip)      # stays with the shoulders
    reach = [V(q) for q in ((-.58, .92, 2.95), (-.98, .45, 3.02), (-1.08, -.12, 3.10), (-1.04, -.72, 3.18), (-.95, -1.32, 3.26), (-.84, -1.92, 3.32), (-.72, -2.52, 3.36), (-.60, -3.12, 3.38), (-.48, -3.72, 3.38))]
    pts, ups = [], []
    for i in range(9):
        q = carry(base[i])
        h = max(0, i - 3) / 5
        q = q + V((-.10 * h, .75 * h * h, .28 * h)) * pull
        ki = max(0, min(1, k * (1.0 + .10 * (8 - i) / 8)))
        pts.append(q.lerp(reach[i], ki))
        ups.append((tq @ iq.transposed() @ ups0[i]).lerp(V((0, .25 * (1 - i / 8), 1)), ki))
    lay(p, NECK, pts, ups)
    # the head looks ahead whatever the neck does
    _, nq = p.world(NECK[-1])
    want = IDLE0.world('Companion_Head')[1].to_quaternion().slerp(rot(track(f, (0, 0), (5, -22), (7.4, -14), (8.8, 6), (17, 0)), 0, 8).to_quaternion(), max(k, pull * .8)).to_matrix()
    p['Companion_Head'] = (V(), nq.transposed() @ want, 1)
    p.add('Companion_Jaw', track(f, (0, 0), (2.5, 8), (5.6, 58), (7.4, 60), (8.5, 0), (10, 0), (11, 6), (17, 0)))
    p.add('Companion_Tongue', track(f, (0, 0), (6, -16), (9, 0), (17, 0)))
    for i, n in enumerate(BACK):
        g = track(f - i * .15, (0, 0), (4, -1), (8.5, 1.4), (15.3, 0))
        p.add(n, 2.4 * g * (i > 2), 0, -2.0 * g * (i > 2))
    for q, ch in enumerate(HAIR):
        for j, n in enumerate(ch[1:], 1):
            g = track(f - j * .35 - (q % 3) * .15, (0, 0), (4, 1), (8.5, -1), (12, .3), (15.5, 0))
            p.add(n, -7 * g, 0, 6 * g * (1 if q % 2 else .6))
    return p


IDLE0 = idle(0)
I = [idle(i / FPS) for i in range(121)]
F = [running(i / FPS) for i in range(25)]
A = [attack(i) for i in range(18)]
S = ('Eyelids',)
B1 = [b for b in BONES if b != 'Eyelids']
result = {'1_Medusa_Idle': bake('1_Medusa_Idle', I[:120], BONES, S), '2_Medusa_Run': bake('2_Medusa_Run', F[:24], BONES, S), '3_Medusa_Attack': bake('3_Medusa_Attack', A, BONES, S),
          'seams (studs, degrees)': [seam(I[0], I[120], B1), seam(F[0], F[24], B1), seam(I[0], A[0], B1), seam(I[0], A[17], B1)]}
for n, fr in (('1_Medusa_Idle', (1, 40, 80)), ('2_Medusa_Run', (1, 7, 13, 19)), ('3_Medusa_Attack', (1, 5, 9, 14))):
    usar(n)
    result['floor ' + n] = {k: min(v) for k, v in lowest(TAIL[3:], fr).items()}
usar('1_Medusa_Idle')
result['conferir'], result['panel'] = conferir(), instalar_painel("Medusa")
