"""Animations of the Mystic Satyr. Run inside Blender with Mystic_Satyr.blend open.
Only location and rotation, one key per frame.
1_Parada, 10 s: drags the right hoof back -> looks at his hands -> tilts the head and flicks the ears -> breathes.
2_Olhando, 8 s: standing still, looks to one side and to the other.
3_Correndo, 14 frames: two strides, in place.
4_Ataque, 18 frames (0.75 s): stomps with the right hoof; the hit is on frame 10. Starts and ends on frame 1 of 1_Parada.
Rebuilds only the animations named in ONLY (default: all), so hand edits in the others survive."""
import bpy, math
from mathutils import Vector as V, Matrix, Quaternion, Euler

P = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\.claude\skills\animacoes-no-mesmo-modelo\scripts"
exec(open(P + r"\animacoes.py", encoding="utf-8").read())
ONLY = globals().get("ONLY")
FPS = bpy.context.scene.render.fps
O = bpy.data.objects
sin, cos, pi, rad = math.sin, math.cos, math.pi, math.radians

BONES = ['Torso', 'Head', 'Left_Ear', 'Right_Ear', 'Tail'] + [f'{s}_{b}' for s in ('Left', 'Right') for b in ('Upper_Arm', 'Forearm', 'Hand', 'Thigh', 'Shank', 'Cannon', 'Hoof')]
# rest = rotation zero; a joint's rest position is the sum of the offsets, kept on the object so a second run is safe
for b in BONES:
    if 'rest_loc' not in O[b]:
        O[b]['rest_loc'] = tuple(O[b].location)
LOC = {b: V(O[b]['rest_loc']) for b in BONES}
PAR = {b: O[b].parent.name for b in BONES}


def rest(b):
    return LOC[b] + (rest(PAR[b]) if PAR[b] in LOC else V())


J = {b: rest(b) for b in BONES}
HOOF = {s: [v.co.copy() for v in O[f'{s}_Hoof'].data.vertices] for s in ('Left', 'Right')}
hsole = {s: min(v.z for v in HOOF[s]) for s in HOOF}


def ease(a, b, t):
    x = max(0, min(1, (t - a) / (b - a)))
    return x * x * x * (x * (6 * x - 15) + 10)


def hold(a, b, c, d, t):
    """0 -> 1 between a and b, back to 0 between c and d."""
    return ease(a, b, t) * (1 - ease(c, d, t))


def keys(t, *k):
    """Eased path through (time, value)."""
    if t <= k[0][0]:
        return k[0][1]
    for (a, x), (b, y) in zip(k, k[1:]):
        if t <= b:
            return x + (y - x) * ease(a, b, t)
    return k[-1][1]


def twitch(t, t0, d=.30):
    """Quick flick there and back, with a small rebound."""
    x = (t - t0) / d
    if x <= 0 or x >= 2:
        return 0
    return sin(pi * x) if x < 1 else .28 * sin(pi * x) * (2 - x)


def rot(x=0, y=0, z=0):
    return Euler((rad(x), rad(y), rad(z)), 'XYZ').to_matrix()


def bend(root, l1, l2, target, pole):
    """Middle joint of a two-bone chain."""
    d = target - root
    L = min(d.length, (l1 + l2) * .999)
    n = d.normalized()
    a = (l1 * l1 + L * L - l2 * l2) / (2 * L)
    h = math.sqrt(max(0, l1 * l1 - a * a))
    p = pole - n * pole.dot(n)
    return root + n * a + p.normalized() * h, root + n * L


def leg(w, p, nm, g, R, ca):
    """Hoof at g with rotation R, hock from the tilt ca of the cannon (degrees), knee from the two bones."""
    th, sk, cn, hf = (f'{nm}_{b}' for b in ('Thigh', 'Shank', 'Cannon', 'Hoof'))
    w[hf], p[hf] = R, g
    W = w['Torso']
    hip = p['Torso'] + W @ LOC[th]
    # solve in the torso's frame: sideways swing on Y, then the chain in the leg's own plane
    inv = W.transposed()
    d = inv @ (g - hip)
    ox = J[hf].x - J[th].x
    z = -math.sqrt(d.x ** 2 + d.z ** 2 - ox ** 2)
    a = math.atan2(d.x, d.z) - math.atan2(ox, z)
    S = W @ Matrix.Rotation(a, 3, 'Y')
    flat = V((0, d.y, z))
    c = rot(ca) @ (J[hf] - J[cn])
    hock = flat - V((0, c.y, c.z))
    r1, r2 = J[sk] - J[th], J[cn] - J[sk]
    r1, r2 = V((0, r1.y, r1.z)), V((0, r2.y, r2.z))
    kn, hk = bend(V(), r1.length, r2.length, hock, V((0, -1, 0)))
    ang = lambda u, v: math.atan2(u.y * v.z - u.z * v.y, u.y * v.y + u.z * v.z)
    w[th] = S @ Matrix.Rotation(ang(r1, kn), 3, 'X')
    w[sk] = S @ Matrix.Rotation(ang(r2, hk - kn), 3, 'X')
    w[cn] = S @ rot(ca)
    p[th] = hip
    for b in (sk, cn):
        p[b] = p[PAR[b]] + w[PAR[b]] @ LOC[b]
    p[hf] = p[cn] + w[cn] @ LOC[hf]
    leg.miss = max(leg.miss, (p[hf] - g).length)


leg.miss = 0


def pose(t):
    """World rotation and position of every joint at t seconds."""
    w, p = {}, {}
    br = (1 - cos(2 * pi * t / 2.5)) / 2                    # breath: 4 whole cycles in the loop
    late = (1 - cos(2 * pi * (t - .22) / 2.5)) / 2
    back = hold(.95, 1.85, 7.45, 8.00, t)                    # right hoof behind
    lean = keys(t, (.35, 0), (.95, 1), (2.0, .75), (7.1, .75), (7.45, 1), (8.4, 0))
    hands = hold(2.2, 3.1, 5.0, 5.85, t)
    tilt = hold(5.6, 6.1, 7.1, 7.7, t)
    # torso, on the hips
    drag = hold(.7, 1.3, 1.5, 2.1, t)
    w['Torso'] = rot(2.5 * drag + 2.5 * hands - 1.6 * br, 1.6 * lean, 2.5 * back - 2 * drag)
    p['Torso'] = J['Torso'] + V((.075 * lean, .02 * back, -.022 + .020 * br - .022 * back))

    def child(b, r=None, off=V()):
        q = PAR[b]
        p[b] = p[q] + w[q] @ (LOC[b] + off)
        w[b] = w[q] @ r if r is not None else w[q].copy()
    # head
    look = keys(t, (2.75, 0), (3.20, 1), (3.75, 1), (4.20, -1), (4.75, -1), (5.20, 0))
    foot = hold(.55, 1.0, 1.75, 2.25, t)                     # glances at the hoof
    child('Head', rot(20 * hands + 7 * foot - 2.5 * tilt + 1.4 * late, 14 * tilt - 1.0 * lean + 3 * look * hands, 12 * look * hands - 9 * foot + 5 * tilt), V((0, 0, .012 * late + .045 * tilt + .035 * hands)))
    # ears: left = up / down on Y, forward / back on Z
    fl = twitch(t, 6.20) + .8 * twitch(t, 6.60) + .35 * twitch(t, 1.35)
    fr = twitch(t, 6.32) + .8 * twitch(t, 6.72) + .5 * twitch(t, 8.75)
    droop = 7 * hands + 2 * late
    child('Left_Ear', rot(0, droop - 24 * fl - 4 * tilt, 16 * fl))
    child('Right_Ear', rot(0, -droop + 24 * fr + 4 * tilt, -16 * fr))
    wag = hold(5.9, 6.3, 7.0, 7.6, t)
    child('Tail', rot(-5 * late + 3 * drag, 0, 6 * sin(2 * pi * t / 5) + 13 * wag * sin(2 * pi * (t - 5.9) / .55)))
    # arms: the wrist follows a path, the elbow comes from it
    for s, nm in ((1, 'Left'), (-1, 'Right')):
        ua, fa, ha = f'{nm}_Upper_Arm', f'{nm}_Forearm', f'{nm}_Hand'
        dt = .0 if s > 0 else .10
        k = hold(2.2 + dt, 3.1 + dt, 5.0 + dt, 5.85 + dt, t)
        p[ua] = p['Torso'] + w['Torso'] @ (LOC[ua] + V((0, 0, .022 * late)))
        a, m, b = J[ha] + V((s * .012 * late, -.015 * late, .018 * late)), V((s * .93, -.45, 2.05)), V((s * .47, -.62, 2.36 + .02 * late))
        own = max(0, look * s) * hands                       # the hand he is looking at comes up a little
        b += V((0, -.03, .07)) * own
        q = a * (1 - k) ** 2 + m * 2 * k * (1 - k) + b * k * k
        q = p['Torso'] + w['Torso'] @ (q - J['Torso'])
        r1, r2 = J[fa] - J[ua], J[ha] - J[fa]
        pole = w['Torso'] @ (J[fa] - (J[ua] + J[ha]) / 2).normalized().lerp(V((s * .55, .35, -.8)), k)
        el, q = bend(p[ua], r1.length, r2.length, q, pole)
        tq = w['Torso'].to_quaternion()
        qu = (tq @ r1).rotation_difference(el - p[ua]) @ tq
        qf = (qu @ r2).rotation_difference(q - el) @ qu
        # shows the back, then the palm, of the hand he is looking at; the other one moves less
        turn = keys(t, (2.4, 0), (3.10, 25), (3.35, 25), (4.00, -40), (4.6, -10), (5.1, -10), (5.9, 0)) if s > 0 else keys(t, (2.5, 0), (3.2, -10), (3.7, -10), (4.25, 25), (4.95, -40), (5.9, 0))
        qh = Quaternion((q - el).normalized(), rad(-s * turn)) @ Quaternion(w['Torso'] @ V((1, 0, 0)), rad(-42 * k - 10 * own)) @ qf
        w[ua], w[fa], w[ha] = qu.to_matrix(), qf.to_matrix(), qh.to_matrix()
        p[fa], p[ha] = el, q
    # legs: hoof first, then the hock, then the knee
    for nm in ('Left', 'Right'):
        th, sk, cn, hf = (f'{nm}_{b}' for b in ('Thigh', 'Shank', 'Cannon', 'Hoof'))
        g = J[hf].copy()
        tip, air, ca = 0, 0, 0
        if nm == 'Right':
            g.y += .36 * back
            # heel up while it drags and rests on the toe; comes back through the air
            tip = 24 * ease(.65, 1.05, t) * (1 - ease(7.65, 8.00, t))
            air = .10 * math.sin(pi * max(0, min(1, (t - 7.4) / .62))) ** 2
            ca = 26 * back + 6 * hold(.65, 1.0, 1.1, 1.8, t)
        R = rot(tip)
        g.z = air - min((R @ v).z for v in HOOF[nm])
        leg(w, p, nm, g, R, ca)
    return w, p




def path(u, *k):
    """Periodic curve through (phase, value) or (phase, value, slope), phase 0..1."""
    n = len(k)
    u %= 1
    i = max((j for j in range(n) if k[j][0] <= u), default=n - 1)

    def at(j):
        return k[j % n][0] + j // n, k[j % n][1]

    def slope(j):
        if len(k[j % n]) > 2:
            return k[j % n][2]
        (a, x), (b, y) = at(j - 1), at(j + 1)
        return (y - x) / (b - a)
    (a, x), (b, y) = at(i), at(i + 1)
    h = b - a
    q = (u - a) / h
    return (x * (1 + 2 * q) * (1 - q) ** 2 + y * q * q * (3 - 2 * q) + h * (slope(i) * q * (1 - q) ** 2 - slope(i + 1) * q * q * (1 - q)))


def looking(t):
    """Plain idle: feet planted, slow breathing, a look to his left and one to his right."""
    w, p = {}, {}
    br = (1 - cos(2 * pi * t / (8 / 3))) / 2
    late = (1 - cos(2 * pi * (t - .25) / (8 / 3))) / 2
    K = ((1.1, 0), (1.75, 1), (3.05, 1), (3.75, 0), (4.15, 0), (4.8, -1), (6.1, -1), (6.8, 0))
    look = keys(t, *K)                                       # the head leads, the body follows
    body = keys(t - .14, *K)
    turning = sum(hold(a, a + .32, a + .33, a + .65, t) for a in (1.1, 3.07, 4.15, 6.12))
    w['Torso'] = rot(-1.3 * br, .8 * body, 5 * body)
    p['Torso'] = J['Torso'] + V((.03 * body, 0, -.020 + .018 * br))

    def child(b, r, off=V()):
        q = PAR[b]
        p[b] = p[q] + w[q] @ (LOC[b] + off)
        w[b] = w[q] @ r
    child('Head', rot(1.2 * late + 4 * turning, 2.0 * look, 34 * look), V((0, 0, .012 * late + .012 * abs(look))))
    fl, fr = .7 * twitch(t, 2.35), .7 * twitch(t, 5.45)
    child('Left_Ear', rot(0, 2 * late + 3 * turning - 20 * fl, 5 * look + 14 * fl))
    child('Right_Ear', rot(0, -2 * late - 3 * turning + 20 * fr, 5 * look - 14 * fr))
    child('Tail', rot(-4 * late, 0, 7 * sin(2 * pi * t / 4) - 4 * body))
    for s, nm in ((1, 'Left'), (-1, 'Right')):               # arms hang loose and drift with the breath
        child(f'{nm}_Upper_Arm', rot(1.5 - 3 * late - 2.5 * s * body, -s * 1.8 * late, 0), V((0, 0, .018 * late)))
        child(f'{nm}_Forearm', rot(-3 - 3 * late, 0, 0))
        child(f'{nm}_Hand', rot(-2 * late, 0, 0))
        g = J[f'{nm}_Hoof'].copy()
        g.z = -hsole[nm]
        leg(w, p, nm, g, rot(), 0)
    return w, p


def curve(f, *k):
    """Smooth curve through (frame, value) or (frame, value, slope): rests at the ends and at every peak."""
    if f <= k[0][0]:
        return k[0][1]
    if f >= k[-1][0]:
        return k[-1][1]

    def slope(j):
        if len(k[j]) > 2:
            return k[j][2]
        if j in (0, len(k) - 1):
            return 0
        a = (k[j][1] - k[j - 1][1]) / (k[j][0] - k[j - 1][0])
        b = (k[j + 1][1] - k[j][1]) / (k[j + 1][0] - k[j][0])
        return 2 * a * b / (a + b) if a * b > 0 else 0
    i = max(j for j in range(len(k)) if k[j][0] <= f)
    (a, x), (b, y) = k[i][:2], k[i + 1][:2]
    h = b - a
    q = (f - a) / h
    return x * (1 + 2 * q) * (1 - q) ** 2 + y * q * q * (3 - 2 * q) + h * (slope(i) * q * (1 - q) ** 2 - slope(i + 1) * q * q * (1 - q))


HIT = 9                                                      # frame of the stomp, counted from 0


def stomp(f):
    """f = 0..17. Dips, raises the right knee, holds, slams the hoof down in front and settles back."""
    if f in (0, 17):
        return pose(0)
    w, p = {}, {}
    c = lambda *k: curve(f, *k)
    w['Torso'] = rot(c((0, 0), (2, 6), (6.5, -9), (HIT, 9), (10.4, 15), (13, 6), (17, 0)),
                     c((0, 0), (3, 3), (6.5, 4), (HIT, -1), (10.4, -2), (17, 0)),
                     c((0, 0), (2, -3), (6.5, 9), (HIT, 6), (12, 5), (17, 0)))
    p['Torso'] = J['Torso'] + V((c((0, 0), (3, .09), (6.5, .11), (HIT, .02), (10.4, -.02), (17, 0)),
                                 c((0, 0), (2, .02), (6.5, .04), (HIT, -.07), (10.4, -.11), (17, 0)),
                                 c((0, -.022), (2, -.09), (6.5, .05), (HIT, -.10, -.09), (10.4, -.20), (13, -.09), (17, -.022))))

    def child(b, r, off=V()):
        q = PAR[b]
        p[b] = p[q] + w[q] @ (LOC[b] + off)
        w[b] = w[q] @ r
    child('Head', rot(c((0, 0), (2.5, 7), (6.8, 3), (HIT, 1), (11, 15), (13.5, 3), (17, 0)), 0, c((0, 0), (6.5, -7), (HIT, -5), (12, -4), (17, 0))),
          V((0, 0, c((0, 0), (2.5, .01), (6.8, .02), (HIT, .03), (11, .025), (17, 0)))))
    ear = c((0, 0), (3, 6), (7, -10), (HIT, -14), (11, 20), (13, -7), (15, 3), (17, 0))
    fold = c((0, 0), (6.5, 12), (HIT, 16), (12, 4), (17, 0))
    child('Left_Ear', rot(0, ear, fold))
    child('Right_Ear', rot(0, -ear, -fold))
    child('Tail', rot(c((0, 0), (3, 6), (7, -14), (HIT, 4), (10.8, 24), (13, -8), (15, 3), (17, 0)), 0, 0))
    for s, nm in ((1, 'Left'), (-1, 'Right')):               # fists go up with the knee and come down with the hoof
        child(f'{nm}_Upper_Arm', rot(c((0, 0), (2, 12), (6.6, -34), (HIT, 8), (10.6, 26), (13.5, 6), (17, 0)),
                                     -s * c((0, 0), (6.6, 24), (HIT, 12), (10.6, 18), (17, 0)), 0),
              V((0, 0, c((0, 0), (6.6, .03), (HIT, 0), (10.6, -.02), (17, 0)))))
        child(f'{nm}_Forearm', rot(c((0, 0), (2, -14), (6.6, -78), (HIT, -42), (10.8, -22), (17, 0)), 0, 0))
        child(f'{nm}_Hand', rot(c((0, 0), (6.6, -14), (HIT, 8), (11, -6), (17, 0)), 0, s * c((0, 0), (6.6, 35), (10.6, 20), (17, 0))))
        g = J[f'{nm}_Hoof'].copy()
        tip = air = ca = 0
        if nm == 'Right':
            g.y += c((0, 0), (1.5, .05), (6.5, -.60), (HIT, -.36, .02), (12, -.36), (16.2, 0))
            g.x += c((0, 0), (6.5, .02), (HIT, 0))
            air = c((0, 0), (1.2, 0), (6, .47), (7, .50), (HIT, 0, -.34)) if f < HIT else c((12, 0), (14, .07), (16.2, 0))
            tip = c((0, 0), (2, 16), (4, 20), (6.6, -10), (HIT, 0), (12, 0), (14, 9), (16.2, 0))
            ca = c((0, 0), (3, 26), (6.6, 22), (HIT, -8), (10.4, -10), (14, 6), (17, 0))
        R = rot(tip)
        g.z = air - min((R @ x).z for x in HOOF[nm])
        leg(w, p, nm, g, R, ca)
    return w, p


STANCE, FRONT, BACK = .36, -.46, .60


def run(u):
    """One run cycle, u = 0..1. The left hoof lands at 0 and the right one at .5; both are in the air in between."""
    w, p = {}, {}
    c = lambda a, k=1: cos(2 * pi * k * (u - a))
    up = c(.43, 2)                                           # 1 in the middle of each flight, -1 on the loaded leg
    w['Torso'] = rot(13 - 1.5 * c(.05, 2), -2 * c(.18), 7 * c(.93))
    p['Torso'] = J['Torso'] + V((.03 * c(.18), -.03, -.075 + .055 * up))

    def child(b, r, off=V()):
        q = PAR[b]
        p[b] = p[q] + w[q] @ (LOC[b] + off)
        w[b] = w[q] @ r
    lag = c(.48, 2)
    child('Head', rot(-9 + 2.5 * lag, 1.6 * c(.20), -6 * c(.94)), V((0, 0, .02 - .01 * lag)))
    for s, nm in ((1, 'Left'), (-1, 'Right')):               # ears swept back, flapping
        child(f'{nm}_Ear', rot(0, s * (4 + 9 * c(.55, 2)), s * (20 + 4 * lag)))
    child('Tail', rot(16 + 11 * c(.54, 2), 0, 9 * c(.0)))
    for s, nm, o in ((1, 'Left', 0), (-1, 'Right', .5)):
        v = u - o
        back = cos(2 * pi * (v - .93))                       # opposite to the leg of the same side
        late = cos(2 * pi * (v - .98))
        child(f'{nm}_Upper_Arm', rot(-1 + 37 * back, s * (4 - 3 * back), 0), V((0, 0, .01 * lag)))
        child(f'{nm}_Forearm', rot(-80 + 12 * late, 0, -s * (12 - 9 * back)))
        child(f'{nm}_Hand', rot(-6 - 8 * late, 0, s * 55))
        g = J[f'{nm}_Hoof'].copy()
        g.x = s * .35
        k = (BACK - FRONT) / STANCE                          # constant speed on the floor
        g.y = .05 + path(v, (0, FRONT, k), (STANCE, BACK, k), (.47, .78), (.60, .46), (.75, -.12), (.88, -.52))
        air = path(v, (0, 0, 0), (STANCE, 0, 0), (.47, .20), (.60, .34), (.75, .27), (.88, .13))
        if v % 1 <= STANCE:
            g.y, air = .05 + FRONT + k * (v % 1), 0
        tip = path(v, (0, -8, 60), (.08, 0, 0), (.22, 5), (STANCE, 38), (.47, 62), (.60, 58), (.75, 22), (.88, -10))
        ca = path(v, (0, -14), (.18, 2), (STANCE, 28), (.47, 54), (.60, 62), (.75, 26), (.88, -6))
        R = rot(tip)
        g.z = air - min((R @ x).z for x in HOOF[nm])
        leg(w, p, nm, g, R, ca)
    return w, p


def animate(NAME, N, frame):
    for b in BONES:
        O[b].rotation_mode = 'XYZ'
        O[b].location, O[b].rotation_euler = LOC[b], (0, 0, 0)
    if NAME in bpy.data.actions:
        for _, i in alvos():
            if i.animation_data and i.animation_data.action and i.animation_data.action.name == NAME:
                i.animation_data.action = None
        bpy.data.actions.remove(bpy.data.actions[NAME])
    act = _criar(NAME, 1, N)
    for b in BONES:
        _bag(act, 'OBJECT', b)
    usar(NAME)
    out = {b: ([], []) for b in BONES}
    last = {}
    for f in range(N):
        w, p = frame(f)
        for b in BONES:
            q = PAR[b]
            if q in w:
                m = w[q].transposed()
                l, r = m @ (p[b] - p[q]), m @ w[b]
            else:
                l, r = p[b], w[b]
            e = r.to_euler('XYZ', last[b]) if b in last else r.to_euler('XYZ')
            last[b] = e
            out[b][0].append(tuple(l))
            out[b][1].append(tuple(e))
    for b in BONES:
        for i in range(3):
            chaves(O[b], 'location', i, [x[i] for x in out[b][0]])
            chaves(O[b], 'rotation_euler', i, [x[i] for x in out[b][1]])
    sc = bpy.context.scene
    sc.frame_start, sc.frame_end = 1, N
    return out


def check(out):
    """Biggest step between frames, the step over the seam, and how the hooves touch the floor."""
    N = len(out[BONES[0]][0])
    step = {b: max(max(abs(x - y) for x, y in zip(out[b][1][f - 1], out[b][1][f])) for f in range(1, N)) for b in BONES}
    seam = max(max(abs(x - y) for x, y in zip(out[b][k][-1], out[b][k][0])) for b in BONES for k in (0, 1))
    sc, res = bpy.context.scene, {}
    low, slip = {'Left': [], 'Right': []}, []
    first = None
    for f in range(1, N + 1):
        sc.frame_set(f)
        for s in low:
            m = O[f'{s}_Hoof'].matrix_world
            low[s].append(min((m @ v).z for v in HOOF[s]))
        q = O['Left_Hoof'].matrix_world.translation.copy()
        first = first or q
        slip.append((q - first).length)
    sc.frame_set(1)
    return {'seam': round(seam, 5), 'ik_miss': round(leg.miss, 5), 'left_hoof_slip': round(max(slip), 5),
            'floor': {s: [round(min(v), 4), round(max(v), 4)] for s, v in low.items()},
            'fastest_deg_per_frame': {b: round(math.degrees(v), 1) for b, v in sorted(step.items(), key=lambda x: -x[1])[:6]}}


ALL = {'1_Parada': (10 * FPS, lambda f: pose(f / FPS)),
       '2_Olhando': (8 * FPS, lambda f: looking(f / FPS)),
       '3_Correndo': (round(.6 * FPS), lambda f: run(f / round(.6 * FPS))),
       '4_Ataque': (18, lambda f: stomp(f))}
result = {}
for name, (n, frame) in ALL.items():
    if not ONLY or name in ONLY:
        leg.miss = 0
        result[name] = {'frames': n, **check(animate(name, n, frame))}
completar()
result['conferir'], result['panel'] = conferir(), instalar_painel("Satiro")
