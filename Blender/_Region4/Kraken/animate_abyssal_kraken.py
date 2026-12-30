"""Animations of the Abyssal Kraken, one Action each, over the rigid pieces of the model (only movement and rotation, no scale).
1_Kraken_Sleep, 6 s loop: sitting on the ground, eyes closed, tentacles curled around it. 2_Kraken_WakeUp, 0.8 s: a scare that ends in the first frame of the run.
3_Kraken_Run, 0.8 s loop, in place: the eight tentacles step in turns. 4_Kraken_Attack, 0.8 s: the front tentacles slam the ground (marker TentacleImpact), starts and ends in the original pose.
Each tentacle is a line in the world; its pieces are laid along the line, resting on the ground where the line touches it.
Run inside Blender with Abyssal_Kraken.blend open. It replaces these four Actions."""
import numpy as np
FPS = 60
KIT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\_Kit\animation_kit.py"
exec(open(KIT, encoding="utf-8").read())
exec(open(KIT.replace('animation_kit', 'motion_kit'), encoding="utf-8").read())
SIDES = (('Left', 1), ('Right', -1))
KINDS = ('Primary', 'Front_Side', 'Lateral', 'Rear')
K_ = 5.2 / 1660
ARMS = [(k, s, m) for k in KINDS for s, m in SIDES]
NAME_ = lambda k, s: ['%s_Tentacle_%s_%02d' % (k, s, j + 1) for j in range(8)]
MOVES = ['Central_Body', 'Main_Head', 'Mantle', 'Forehead_Hood', 'Nose_Bridge'] + ['%s_%s' % (n, s) for n in ('Lateral_Fin', 'Lateral_Spike', 'Siphon', 'Eye_Brow', 'Eyelid') for s, _ in SIDES] + sum([NAME_(k, s) for k, s, _ in ARMS], [])
clear_animations()
joints(*MOVES)
UP = V((0, 0, 1))
M_ = 90                                                         # points of each line


def flow(t, *k):
    """smooth path through (time, value) without stopping at every key. Numbers or vectors"""
    if hasattr(k[0][1], '__len__'):
        return V([flow(t, *[(a, x[i]) for a, x in k]) for i in range(len(k[0][1]))])
    if t <= k[0][0]:
        return k[0][1]
    if t >= k[-1][0]:
        return k[-1][1]
    d = [(y - x) / (b - a) for (a, x), (b, y) in zip(k, k[1:])]
    m = [0] + [0 if p * q <= 0 else 2 * p * q / (p + q) for p, q in zip(d, d[1:])] + [0]
    for i, ((a, x), (b, y)) in enumerate(zip(k, k[1:])):
        if t <= b:
            h = b - a
            u = (t - a) / h
            return (1 + 2 * u) * (1 - u) ** 2 * x + u * (1 - u) ** 2 * h * m[i] + u * u * (3 - 2 * u) * y + u * u * (u - 1) * h * m[i + 1]


# ================================================================ lines
def line(ctrl, n=M_):
    """smooth line through points, as n points at even distances"""
    p = np.array([tuple(q) for q in ctrl], float)
    p = np.vstack([2 * p[0] - p[1], p, 2 * p[-1] - p[-2]])
    out = []
    for i in range(1, len(p) - 2):
        a, b, c, d = p[i - 1:i + 3]
        t = np.arange(10)[:, None] / 10
        out.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return even(np.vstack(out + [p[-2:-1]]), n)


def even(q, n=M_):
    l = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(q, axis=0), axis=1))])
    x = np.linspace(0, l[-1], n)
    return np.stack([np.interp(x, l, q[:, i]) for i in range(3)], 1)


class Arm:
    def __init__(self, kind, side, m):
        self.kind, self.side, self.m, self.names = kind, side, m, NAME_(kind, side)
        c = list(O[self.names[0]]['line'])
        c = np.array(c).reshape(-1, 5)
        self.rest = line([V(q[:3]) for q in c])
        self.len = float(np.linalg.norm(np.diff(self.rest, axis=0), axis=1).sum())
        l = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(c[:, :3], axis=0), axis=1))]) / self.len
        self.rx, self.rr = l, c[:, 4] + .2 * c[:, 3] + .016      # room it needs over the ground, along its length
        a = [AT[n] for n in self.names]
        self.L = [(q - p).length for p, q in zip(a, a[1:])]
        tip = V(c[-1, :3])
        self.L.append((tip - a[-1]).length)
        self.V = [q - p for p, q in zip(a, a[1:] + [tip])]
        self.skin = [np.array([tuple(x.matrix_world @ v.co - AT[n]) for x in (O[n], *O[n].children) if x.type == 'MESH' and (x.name == n or x.name not in self.names) for v in x.data.vertices]) for n in self.names]
        self.low = min(float((k[:, 2]).min() + q.z) for k, q in zip(self.skin, a))
        self.side0 = None
        self.set_rest()

    def lift(self, q):
        """keeps the line on the ground, with a little more line after its end for the last piece"""
        d = q[-1] - q[-6]
        d[2] = min(d[2], 0) * .3 if q[-1][2] < .25 else d[2]
        d = d / max(np.linalg.norm(d), 1e-6)
        q = np.vstack([q, q[-1] + d * np.arange(1, 16)[:, None] * .06])
        l = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(q, axis=0), axis=1))]) / self.len
        r = np.interp(l, self.rx, self.rr)
        d = q[:, 2] - r                                          # soft floor, so nothing stops dead when it lands
        w = .06
        q[:, 2] = r + np.where(d > w, d, np.where(d < -w, 0, (d + w) ** 2 / (4 * w)))
        return q

    def frames(self, q, side0):
        """places, directions and tops of the eight pieces laid along the line"""
        t = np.diff(q, axis=0)
        t /= np.maximum(np.linalg.norm(t, axis=1)[:, None], 1e-9)
        u = np.cross(side0, t[0])
        us = []
        for i in range(len(t)):
            u = u - t[i] * u.dot(t[i])
            u /= max(np.linalg.norm(u), 1e-9)
            k = max(0, min(1, (.42 - q[i][2]) / .22)) * max(0, min(1, (.80 - abs(t[i][2])) / .3))
            if k > 0:
                g = np.array((0, 0, 1.)) - t[i] * t[i][2]
                u = u + g * .8 * k * k
                u /= np.linalg.norm(u)
            us.append(u)
        out, p, i, x = [], q[0].copy(), 0, 0
        for L in self.L:
            a, j = p, i
            while j < len(q) - 1 and np.linalg.norm(q[j + 1] - a) < L:
                j += 1
            if j >= len(q) - 1:
                b = a + (t[-1] if np.linalg.norm(q[-1] - a) < 1e-3 or i >= len(q) - 2 else (q[-1] - a) / np.linalg.norm(q[-1] - a)) * L
                j = len(q) - 2
            else:
                s, e = q[j] if j > i or True else a, q[j + 1] - q[j]
                f = s - a
                A, B, C = e.dot(e), 2 * f.dot(e), f.dot(f) - L * L
                b = s + e * max(0, min(1, (-B + math.sqrt(max(0, B * B - 4 * A * C))) / (2 * A)))
            mid = min(len(us) - 1, (i + j) // 2)
            uu = us[mid] if j > i else us[min(j, len(us) - 1)]
            uu = (us[max(0, mid - 1)] + uu + us[min(len(us) - 1, mid + 1)])
            out.append((V(a), V(b - a), V(uu)))
            p, i = b, j
        return out

    def set_rest(self):
        d = self.rest[1] - self.rest[0]
        if self.kind in ('Primary', 'Front_Side'):
            u = np.array((self.m * (.10 if self.kind == 'Primary' else .45), -1, 0))
        else:
            u = np.array((self.m * .5, 0, 1)) if self.kind == 'Lateral' else np.array((self.m * .3, .5, 1))
        s = np.cross(d, u)
        self.side0 = s / np.linalg.norm(s)
        self.R0 = [basis(d, u) for _, d, u in self.frames(self.lift(self.rest), self.side0)]

    def put(self, p, q):
        """lays the tentacle along the line q; its root stays in the body"""
        bp, br = p.world('Central_Body')
        old = br
        side = np.array(br @ V(self.side0))
        for n, R0, (a, d, u) in zip(self.names, self.R0, self.frames(q, side)):
            R = basis(d, u) @ R0.transposed()
            p[n] = (V(), old.transposed() @ R, 1)
            old = R


    def settle(self, p):
        """last touch: lifts whatever is still under the ground, piece by piece, measuring the real mesh"""
        bp, br = p.world('Central_Body')
        a0 = p.world(self.names[0])[0]
        R, old = [], br
        for n in self.names:
            old = old @ p[n][1]
            R.append(old)
        moved = False
        for _ in range(8):
            P = [a0]
            for q, v in zip(R, self.V):
                P.append(P[-1] + q @ v)
            need = [max(0, min(self.low, 0) - 1e-4 - float((k @ np.array(q)[2]).min()) - a.z) for k, q, a in zip(self.skin, R, P)]
            if max(need) < 5e-4:
                break
            moved, a = True, a0
            for i in range(8):
                T_ = P[i + 1] + UP * max(need[i], need[i + 1] if i < 7 else 0)
                d = (R[i] @ self.V[i]).rotation_difference(T_ - a).to_matrix()
                R[i] = d @ R[i]
                a = a + R[i] @ self.V[i]
        if moved:
            old = br
            for n, q in zip(self.names, R):
                p[n] = (V(), old.transposed() @ q, 1)
                old = q


A = {(k, s): Arm(k, s, m) for k, s, m in ARMS}
PIN = np.array([1 - min(1, i / (M_ * .24)) for i in range(M_)])
PIN = (PIN * PIN * (3 - 2 * PIN))[:, None]                      # how much the start of a line belongs to the body


# ================================================================ a pose = numbers of the body + eight lines
ZERO = dict(pos=(0, 0, 0), turn=(0, 0, 0), head=(0, 0, 0), mantle=(0, 0, 0), hood=0, fin=0, spike=0, lid=0, brow=0, frown=0)
HINGE = {s: V(O['Eyelid_' + s]['axis']) for s, _ in SIDES}


def core(c):
    p = Pose()
    p.add('Central_Body', *c['turn'], c['pos'])
    p.add('Main_Head', *c['head'])
    p.add('Mantle', *c['mantle'])
    p.add('Forehead_Hood', c['hood'])
    p.add('Nose_Bridge', -.6 * c['head'][0])
    for s, m in SIDES:
        p.add('Lateral_Fin_' + s, 0, -m * c['fin'], m * c['fin'] * .5)
        p.add('Lateral_Spike_' + s, 0, -m * c['spike'], 0)
        p.add('Siphon_' + s, 0, 0, m * c['fin'] * .3)
        p.add('Eye_Brow_' + s, 0, m * c['frown'], 0, (0, 0, c['brow']))
        p.turn('Eyelid_' + s, turn(HINGE[s], m * 112 * c['lid']))   # 1 = closed
    return p


def state(lines, **c):
    """lines: {(kind, side): line}. The first part of each one follows the body"""
    c = {**ZERO, **{k: (tuple(v) if hasattr(v, '__len__') else v) for k, v in c.items()}}
    return c, lines


def lay(c, lines, carried=False):
    """pose of the body with the tentacles along lines; carried = the lines move with the body"""
    p = core(c)
    bp, br = p.world('Central_Body')
    m, o, z = np.array(br), np.array(bp), np.array(AT['Central_Body'])
    for k, a in A.items():
        if k in lines:
            own = (a.rest - z) @ m.T + o                         # where the body would carry the original line
            q = (lines[k] - z) @ m.T + o if carried else lines[k]
            q = q * (1 - PIN) + own * PIN
            q[0] = own[0]
            a.put(p, a.lift(q))
    return p


def settle(p):
    for a in A.values():
        a.settle(p)
    return p


def planted(c):
    """original pose of the tentacles, with the feet kept in place while the body moves"""
    p = core(c)
    bp, br = p.world('Central_Body')
    for a in A.values():
        old, q = br, p.world(a.names[0])[0]
        P = [AT[n] for n in a.names]
        P.append(P[-1] + a.V[-1])
        for i, n in enumerate(a.names):
            k = 1 - ease(.5, 4.5, i + 1)                         # how much this joint goes with the body
            to = P[i + 1].lerp(bp + br @ (P[i + 1] - AT['Central_Body']), k)
            R = a.V[i].rotation_difference(to - q).to_matrix()
            p[n] = (V(), old.transposed() @ R, 1)
            old, q = R, q + R @ a.V[i]
    return p


def body(c, lines):
    return settle(lay(c, lines))


def toward(p, q, arms, k):
    """turns each piece of p towards q; k(j) = how much, for the piece j = 0 (root) to 7 (end). Never flips a piece"""
    for g in arms:
        for j, n in enumerate(A[g].names):
            p[n] = (V(), p[n][1].to_quaternion().slerp(q[n][1].to_quaternion(), k(j)).to_matrix(), 1)
    return p


def px(m, pts):
    """control points in pixels of the reference (dx, sx, height over the ground)"""
    return [V((m * x * K_, (y - 520) * K_, z * K_)) for x, y, z in pts]


# ================================================================ 1: asleep, sitting on the ground
TS, SIT = 6., -.62


def breath(t):
    """two breaths per loop: in a little faster than out"""
    x = (2 * t / TS) % 1
    return ease(0, .42, x) if x < .42 else 1 - ease(.46, .97, x)


CURL = {
    'Primary': [(46, 330, 260), (60, 235, 175), (90, 145, 90), (130, 60, 50), (150, -35, 45), (130, -130, 38), (85, -215, 32), (70, -310, 26), (105, -400, 20), (180, -455, 14), (270, -460, 10), (345, -420, 8)],
    'Front_Side': [(118, 390, 240), (185, 325, 160), (270, 275, 85), (365, 235, 52), (460, 190, 45), (540, 125, 40), (585, 40, 34), (575, -50, 28), (515, -120, 20), (435, -150, 14), (355, -135, 10)],
    'Lateral': [(110, 450, 240), (210, 455, 150), (320, 455, 72), (430, 450, 50), (535, 465, 45), (630, 510, 42), (695, 585, 38), (710, 680, 32), (665, 765, 24), (580, 805, 16), (490, 800, 10)],
    'Rear': [(84, 580, 250), (150, 665, 160), (215, 760, 78), (290, 850, 52), (385, 915, 48), (490, 950, 43), (600, 950, 40), (705, 920, 36), (795, 855, 31), (840, 770, 25), (850, 680, 18), (820, 595, 12)],
}


def sleeping(t):
    t %= TS
    b, l, l2 = breath(t), breath((t - .18) % TS), breath((t - .36) % TS)
    w = 2 * pi / TS
    nod = 6 * ease(2.9, 4.7, t) - 8.5 * ease(4.7, 4.92, t) + 2.5 * ease(5.0, 5.8, t)
    lines = {}
    for i, (k, s, m) in enumerate(ARMS):
        q = px(m, CURL[k])
        n = len(q)
        tw = pulse(t, 1.35, 1.5, 1.55, 1.8) - .6 * pulse(t, 1.75, 1.9, 1.95, 2.3) if (k, s) == ('Primary', 'Right') else pulse(t, 3.3, 3.45, 3.5, 3.9) if (k, s) == ('Lateral', 'Left') else 0
        for j in range(n):
            g = max(0, (j - 3) / (n - 4))
            side = sin(w * t + i * 1.7 - 1.6 * g)                # slow drift of the ends, and a twitch now and then
            q[j] += V((m * .035 * g * side, .05 * g * cos(w * t + i - 1.2 * g), 0))
            q[j] += V((m * .10, -.05, .16)) * tw * g * g
        lines[k, s] = line(q)
    return state(lines, pos=(0, .04, SIT + .035 * b), turn=(3 - 1.0 * b, 0, 0), head=(7 - 2.2 * l + nod, 5 + .25 * nod, -4), mantle=(-3.2 * l2 + 1.2 - .25 * nod, 0, 0), hood=-1.6 * l + .5,
                 fin=-9 + 6 * l2, spike=-6 + 4 * l2, lid=1, brow=-.02 + .012 * b, frown=-5)


# ================================================================ 3: run. Each tentacle: root, knee, foot on the ground, tail
TR, DUTY, STR = .80, .54, 1.05
FEET = {'Primary': ((.42, -1.38), 0.), 'Front_Side': ((1.28, -.80), .5), 'Lateral': ((1.42, .12), .06), 'Rear': ((.98, 1.02), .56)}
TAIL = {'Primary': 40, 'Front_Side': 78, 'Lateral': 112, 'Rear': 150}  # where the tail points: 0 = front, 90 = its side, 180 = back


def running(t):
    u0, w = (t / TR) % 1, 2 * pi / TR
    a = w * t
    beat = lambda lag=0.: cos(2 * a - 4 * pi * (.20 + lag))      # 1 = body at its lowest
    lines = {}
    for k, s, m in ARMS:
        (fx, fy), ph = FEET[k]
        u = (u0 + ph + (.5 if m < 0 else 0)) % 1
        if u < DUTY:                                             # holds the ground, which goes backwards
            y, z, sw = -STR / 2 + STR * u / DUTY, 0, 0
        else:
            q = (u - DUTY) / (1 - DUTY)
            v = STR * (1 - DUTY) / DUTY
            h = STR / 2
            y = (2 * q ** 3 - 3 * q * q + 1) * h + (q ** 3 - 2 * q * q + q) * v - (3 * q * q - 2 * q ** 3) * h + (q ** 3 - q * q) * v
            z, sw = .62 * sin(pi * q ** .85) ** 1.3, sin(pi * q)
        F = V((m * (fx + .10 * sw), fy + y, .10 + z))
        B = A[k, s].rest[0]
        B = V(B) + V((0, 0, -.12))
        out = V((F.x - B.x, F.y - B.y, 0))
        kn = B.lerp(F, .52) + V((0, 0, .34 + .24 * sw)) + out * .10
        sh = B.lerp(F, .84) + V((0, 0, .10 + .10 * sw)) + out * .05
        swing = lambda lag: cos(2 * pi * (u - lag))              # the tail comes late, like a whip
        lines_ = [B, B.lerp(kn, .5) + V((0, 0, .08)), kn, sh, F]
        g, at = TAIL[k], F
        for j, (L, zz) in enumerate(((.42, 0), (.42, .05), (.40, .24), (.34, .52), (.28, .74), (.24, .78))):
            e = rad(g + (26 + 7 * j) * swing(.30 + .07 * j) * (1 if k in ('Primary', 'Front_Side') else .8) - (0, 0, 4, 16, 44, 90)[j] * (1 if k != 'Rear' else -.6))
            at = at + V((m * sin(e), -cos(e), 0)) * L
            lines_.append(V((at.x, at.y, .08 + zz * (.75 + .25 * swing(.45 + .05 * j)) + z * (.75 - .1 * j))))
        lines[k, s] = line(lines_)
    sd = cos(a - pi * DUTY)
    return state(lines, pos=(.05 * sd, -.05, .02 - .085 * beat()), turn=(9 + 1.5 * beat(.05), 2.5 * sd, 4 * cos(a)), head=(-4 - 3 * beat(.10), -2 * sd, -4 * cos(a - .3)), mantle=(4 * beat(.17), 2.5 * cos(a - 1.9), 0),
                 hood=1.6 * beat(.2), fin=6 + 13 * beat(.22), spike=8 * beat(.26), lid=.06, brow=-.02, frown=4)


# ================================================================ 2: the scare, and off it goes
TW = .80
JUMP = {
    'Primary': [(46, 330, 540), (66, 215, 480), (100, 95, 480), (145, -15, 540), (185, -100, 640), (215, -150, 760), (235, -165, 880), (245, -140, 990), (245, -80, 1070), (240, -10, 1100)],
    'Front_Side': [(118, 390, 520), (195, 300, 440), (290, 215, 430), (385, 140, 490), (470, 80, 590), (535, 50, 710), (570, 50, 830), (575, 85, 940), (550, 130, 1020)],
    'Lateral': [(110, 450, 510), (215, 450, 420), (330, 450, 400), (445, 450, 450), (540, 452, 540), (605, 456, 650), (635, 460, 770), (625, 465, 880), (580, 470, 960), (520, 475, 1000)],
    'Rear': [(84, 580, 520), (150, 660, 420), (230, 760, 380), (320, 860, 400), (400, 945, 470), (460, 1010, 570), (490, 1045, 690), (485, 1045, 805), (455, 1015, 900), (410, 970, 960)],
}


def wake(t):
    s0, r = sleeping(0), running((t - TW) % TR)
    c = {n: s0[0][n] for n in ZERO}
    f = lambda n, *keys: c.__setitem__(n, flow(t, (0, s0[0][n]), *keys))
    f('lid', (.04, 1), (.10, -.0), (.5, 0))
    f('brow', (.04, s0[0]['brow']), (.12, .075), (.32, .05), (.46, -.02))
    f('frown', (.04, -5), (.12, -12), (.34, -8), (.48, 4))
    f('pos', (.05, V(s0[0]['pos']) + V((0, 0, -.03))), (.20, (0, .16, .36)), (.36, (0, .10, -.24)), (.50, (0, .02, -.06)))
    f('turn', (.04, s0[0]['turn']), (.17, (-11, 0, 0)), (.36, (7, 0, 0)), (.52, (8, 0, 0)))
    f('head', (.04, s0[0]['head']), (.15, (-10, -3, 2)), (.36, (8, 0, 0)), (.52, (-5, 0, 0)))
    f('mantle', (.08, s0[0]['mantle']), (.24, (9, 0, 0)), (.41, (-9, 0, 0)), (.55, (3, 0, 0)))
    f('hood', (.08, s0[0]['hood']), (.20, -3), (.40, 3), (.56, 0))
    f('fin', (.05, s0[0]['fin']), (.15, 30), (.32, 10), (.42, -8), (.56, 8))
    f('spike', (.05, s0[0]['spike']), (.16, 18), (.40, -6), (.56, 4))
    go = ease(.42, .76, t)
    for n in ZERO:
        a, b = c[n], r[0][n]
        c[n] = tuple(p + (q - p) * go for p, q in zip(a, b)) if hasattr(a, '__len__') else a + (b - a) * go
    p = lay(c, s0[1])
    toward(p, lay(c, {(k, s): line(px(m, JUMP[k])) for k, s, m in ARMS}, True), A, lambda j: .85 * ease(.05 + .010 * j, .21 + .010 * j, t))     # the ends come after the roots
    toward(p, planted(c), A, lambda j: ease(.21 + .012 * j, .38 + .012 * j, t))
    toward(p, lay(c, r[1]), A, lambda j: ease(.42, .75, t))
    return settle(p)


# ================================================================ 4: slams the ground with the front tentacles
TA, WIND, HIT = .80, .28, .42
SLAM = {                                                         # raised, on the ground
    'Primary': ([(46, 330, 540), (74, 200, 530), (130, 95, 620), (178, 60, 740), (205, 80, 860), (215, 140, 970), (215, 225, 1060), (212, 320, 1110), (208, 420, 1110), (205, 500, 1070)],
                [(46, 330, 430), (60, 215, 385), (76, 90, 270), (88, -40, 130), (98, -170, 50), (106, -300, 44), (112, -430, 36), (118, -550, 28), (122, -650, 20), (124, -740, 12)]),
    'Front_Side': ([(118, 390, 500), (215, 290, 480), (330, 215, 560), (420, 190, 680), (480, 210, 800), (505, 260, 910), (500, 330, 990), (480, 410, 1020), (460, 480, 1000), (450, 530, 950)],
                   [(118, 390, 420), (178, 290, 350), (240, 185, 225), (300, 80, 100), (355, -20, 48), (408, -125, 42), (458, -225, 34), (505, -320, 26), (545, -400, 18), (575, -465, 12)]),
}


def attack(t):
    if t <= 1e-6 or t >= TA - 1e-6:
        return Pose()
    c = dict(pos=flow(t, (0, (0, 0, 0)), (.08, (0, .03, -.10)), (WIND, (0, .34, .26)), (HIT, (0, -.34, -.26)), (.50, (0, -.32, -.16)), (.58, (0, -.24, -.14)), (TA, (0, 0, 0))),
             turn=flow(t, (0, (0, 0, 0)), (WIND, (-15, 0, 0)), (HIT, (15, 0, 0)), (.52, (11, 0, 0)), (TA, (0, 0, 0))),
             head=flow(t, (0, (0, 0, 0)), (.09, (4, 0, 0)), (WIND + .02, (-9, 0, 0)), (HIT + .02, (10, 0, 0)), (.55, (3, 0, 0)), (TA, (0, 0, 0))),
             mantle=flow(t, (0, (0, 0, 0)), (.12, (-4, 0, 0)), (WIND + .05, (7, 0, 0)), (HIT + .04, (-12, 0, 0)), (.55, (6, 0, 0)), (.66, (-2, 0, 0)), (TA, (0, 0, 0))),
             hood=flow(t, (0, 0), (WIND, -3), (HIT + .03, 4), (.56, -1), (TA, 0)), fin=flow(t, (0, 0), (WIND, 28), (HIT + .02, -16), (.54, 14), (.66, -3), (TA, 0)),
             spike=flow(t, (0, 0), (WIND, 14), (HIT + .02, -10), (.54, 8), (TA, 0)), lid=flow(t, (0, 0), (HIT - .03, .0), (HIT + .02, .30), (.52, .05), (TA, 0)),
             brow=flow(t, (0, 0), (.10, -.02), (.6, -.02), (TA, 0)), frown=flow(t, (0, 0), (.12, 5), (.6, 5), (TA, 0)))
    c = state(None, **c)[0]
    front = [k for k in A if k[0] in SLAM]
    x = np.linspace(0, 1, M_)[:, None]
    up, low = ({(k, s): line(px(m, SLAM[k][i])) for k, s, m in ARMS if k in SLAM} for i in (0, 1))
    hop = .20 * sin(pi * min(1, max(0, (t - HIT - .02) / .10)))  # bounces after the blow
    low = {k: q + np.array((0, 0, 1.)) * hop * np.sin(pi * np.clip(x * 1.25 - .2, 0, 1)) for k, q in low.items()}
    p = planted(c)
    home = {k: p[k] for k in p}
    toward(p, lay(c, up, True), front, lambda j: ease(.01 + .008 * j, WIND - .06 + .008 * j, t))
    toward(p, lay(c, low), front, lambda j: max(0, min(1, (t - WIND - .004 * j) / (HIT - WIND - .028))) ** 1.7)      # only gets faster, the ends last
    toward(p, home, front, lambda j: ease(.53, TA - .04 + .005 * j, t))
    wd = flow(t, (0, 0), (WIND, 1), (HIT, -1.0), (.52, .5), (.62, -.2), (TA, 0))
    for k, s, m in ARMS:                                         # the others brace, and shake with the blow
        if k not in SLAM:
            for j, n in enumerate(NAME_(k, s)[4:]):
                p.add(n, (2.5 if k == 'Rear' else 0) * wd, 4.5 * m * wd, 0)
    return settle(p)


sleep, run_, wake_ = (lambda t: body(*sleeping(t))), (lambda t: body(*running(t))), wake


CLIPS = [('1_Kraken_Sleep', sleep, TS, True), ('2_Kraken_WakeUp', wake_, TW, False), ('3_Kraken_Run', run_, TR, True), ('4_Kraken_Attack', attack, TA, False)]
CLIPS = [c for c in CLIPS if c[0][0] in globals().get('ONLY', '1234')]
if globals().get('BAKE', True):
    result = make_actions('Abyssal Kraken', CLIPS, MOVES, [])
    for n, k, t in (('4_Kraken_Attack', 'TentacleImpact', HIT), ('2_Kraken_WakeUp', 'Scare', .12)):
        if n in bpy.data.actions:
            bpy.data.actions[n].pose_markers.new(k).frame = 1 + round(t * FPS)
