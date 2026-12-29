"""3_Correndo: gallop in place, 15 frames (0.63 s) in a loop. Hind paws, a stretched flight, front paws, a gathered flight.
Run after animate_chimera.py. Running it again replaces only this animation."""
import bpy, math
from mathutils import Vector as V, Quaternion as Q

HERE = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\Chimera"
exec(open(HERE + r"\animate_chimera.py", encoding='utf-8').read().split('\nresult = main()')[0])

NAME, FRAMES = '3_Correndo', 15
STRIDES = 4                                     # the same stride repeated, so nobody blinks at every step
SPEED = 4.4                                     # ground covered in one cycle
LOW = -.06                                      # height of the body beside the standing pose
GRAVITY = 26
CYCLE = FRAMES / FPS
# leg: touch-down phase, share of the cycle on the ground, where the ankle lands (y), how high it swings, fold of the paw
LEGS = {('Hind', 'Right'): (.00, .25, 1.30, .22, 40), ('Hind', 'Left'): (.07, .25, 1.30, .22, 40),
        ('Front', 'Right'): (.44, .22, -1.08, .19, 46), ('Front', 'Left'): (.52, .22, -1.08, .19, 46)}
BONES = ('Leg', 'Lower_Leg', 'Paw')
BEND = {'Front': -1, 'Hind': 1}                 # the wrist folds forward, the hock backward


def periodic(force, n=600):
    """height curve of a mass pushed by this force: free fall whenever no paw is down"""
    dt = CYCLE / n
    a = [force(i / n) for i in range(n)]
    for _ in range(2):
        m = sum(a) / n
        out, x = [], 0.
        for q in a:
            x += (q - m) * dt
            out.append(x)
        a = out
    m = sum(a) / n
    return lambda p: a[int(round((p % 1) * n)) % n] - m


def push(kind):
    def f(p):
        out = 0
        for (k, _), (start, share, *_) in LEGS.items():
            u = ((p - start) % 1) / share
            if k == kind and u < 1:
                out += math.sin(math.pi * u) * math.pi / 2 / share / 4        # each paw carries a quarter of the weight
        return out
    return f


hind, front = push('Hind'), push('Front')
height = periodic(lambda p: GRAVITY * (hind(p) + front(p)))
tilt_raw = periodic(lambda p: hind(p) - front(p))
TILT = rad(5.5) / max(abs(tilt_raw(i / 60)) for i in range(60))
tilt = lambda p: tilt_raw(p) * TILT             # positive = nose down


def ankle(leg, p, toe):
    """(y, z, paw angle) of the ankle. On the ground the paw goes back with the floor, then rolls over the toes."""
    start, share, land, lift, fold = LEGS[leg]
    u = ((p - start) % 1) / share
    end = land + SPEED * share
    off = 28
    if u < 1:
        y, up, ang = land + SPEED * share * u, 0, off * ss((u - .5) / .5) ** 1.3
    else:
        w = ((p - start) % 1 - share) / (1 - share)
        m = SPEED * (1 - share) * .22
        y = (2 * w**3 - 3 * w**2 + 1) * end + (w**3 - 2 * w**2 + w) * m + (3 * w**2 - 2 * w**3) * land + (w**3 - w**2) * m
        up = lift * math.sin(math.pi * w ** .9) ** 1.15
        ang = keyed(w, ((0, off), (.32, fold), (.80, -8), (1, 0)))
    a = rad(ang)
    # ankle position that keeps the toes where they are while the paw turns
    ty, tz = toe
    return y + ty - (ty * math.cos(a) - tz * math.sin(a)), -tz + up + tz - (ty * math.sin(a) + tz * math.cos(a)), a


def run():
    usar('1_Parada')
    sc.frame_set(1)
    bpy.context.view_layer.update()
    at = {o.name: o.matrix_world.translation.copy() for o in sc.objects}
    toes = {}
    for k, s in LEGS:
        o = O['%s_%s_Paw' % (k, s)]
        pts = [o.matrix_world @ v.co for v in o.data.vertices]
        toes[k, s] = (min(q.y for q in pts if q.z < .06) + .06 - at[o.name].y, -at[o.name].z)
    global PITCH, YAW
    PITCH = (0, 8, 16, 24, 32, 38, 40, 36, 28, 18, 8, 2)
    YAW = (0, 4, 16, 38, 60, 76, 84, 92, 104, 124, 150, 174)
    raised = tail_targets()
    body = O['Anim_Corpo']
    base = {o: o.location.copy() for o in (body, O['Main_Lion_Body'], O['Lion_Head'])}
    repouso(body, 'location')
    for n in ('Mane_Rear', 'Mane_Back', 'Mane_Middle', 'Goat_Ears', 'Goat_Beard'):
        repouso(O[n], 'rotation_euler')
    for a in list(animacoes()):
        if a.name == NAME:
            bpy.data.actions.remove(a)
    nova(NAME, FRAMES * STRIDES)
    phases = [f % FRAMES / FRAMES for f in range(FRAMES * STRIDES)]
    for who, start in (('Lion', 9), ('Goat', 27), ('Snake', 44)):
        blink(who, [start], FRAMES * STRIDES)
    osc = lambda p, ph=0.: math.sin(2 * math.pi * (p - ph))

    def euler(o, fx=None, fy=None, fz=None):
        for i, f in enumerate((fx, fy, fz)):
            chaves(o, 'rotation_euler', i, [f(p) if f else 0. for p in phases])

    def place(o, fz=None):
        for i in range(3):
            chaves(o, 'location', i, [base[o][i] + (fz(p) if fz and i == 2 else 0.) for p in phases])

    # body and legs
    dz = lambda p: LOW + height(p)
    place(body, dz)
    euler(body, tilt)
    place(O['Main_Lion_Body'])
    euler(O['Main_Lion_Body'], None, lambda p: rad(1.1) * osc(p, .1))
    origin = (at['Anim_Corpo'].y, at['Anim_Corpo'].z)
    folds = {}
    for leg in LEGS:
        k, s = leg
        joints = [O['%s_%s_%s' % (k, s, b)] for b in BONES]
        a, b, c = [(at[o.name].y, at[o.name].z) for o in joints]
        out = []
        for p in phases:
            y, z, ang = ankle(leg, p, toes[leg])
            out.append(pata(a, b, c, (y, z), (0, dz(p), tilt(p)), origin, BEND[k], ang))
        folds['%s_%s' % leg] = [round(math.degrees(q[1])) for q in out]
        for i, o in enumerate(joints):
            chaves(o, 'rotation_euler', 0, [q[i] for q in out])

    # lion head: stays level and looks ahead, ears flat, mouth panting
    place(O['Lion_Head'])
    euler(O['Lion_Head'], lambda p: -.75 * tilt(p - .04) + rad(1.5), None, lambda p: rad(.8) * osc(p))
    euler(O['Lion_Jaw'], lambda p: rad(3 + 3 * osc(p, .2)))
    ear = lambda p: rad(-14 + 7 * osc(p, .18))
    euler(O['Lion_Ear_Left'], ear, lambda p: rad(6), lambda p: rad(12))
    euler(O['Lion_Ear_Right'], ear, lambda p: rad(-6), lambda p: rad(-12))
    for n, k, lag in (('Mane_Rear', 2.0, .32), ('Mane_Back', 1.8, .28), ('Mane_Middle', 1.0, .20)):
        euler(O[n], lambda p: rad(k) * osc(p, lag))

    # goat: looks ahead, neck absorbing the bounce
    euler(O['Goat_Neck'], lambda p: rad(-3) - .7 * tilt(p - .06) + rad(2.5) * osc(p, .22), None, lambda p: rad(-10))
    nod = lambda p: rad(2 + 4 * osc(p, .34))
    euler(O['Goat_Head'], lambda p: GL.x * nod(p), lambda p: GL.y * nod(p), lambda p: rad(-30))
    euler(O['Goat_Ears'], lambda p: GL.x * rad(5) * osc(p, .45), lambda p: GL.y * rad(5) * osc(p, .45))
    euler(O['Goat_Beard'], lambda p: GL.x * rad(9 + 8 * osc(p, .5)), lambda p: GL.y * rad(9 + 8 * osc(p, .5)))

    # snake: a wave runs along it, the head stays steady looking ahead
    tracks, head = [[] for _ in TAIL], []
    for p in phases:
        w = Q((1, 0, 0), tilt(p))
        for i, q in enumerate(raised):
            lag = .035 * i
            x = Q((1, 0, 0), rad(2.6) * osc(p, .15 + lag)) @ Q((0, 0, 1), rad(2.4) * osc(p, .4 + lag * 2)) @ q
            tracks[i].append(x)
            w = w @ x
        aim = frame(heading(180, -3 + 2 * osc(p, .5))) @ HEAD_REST.transposed()
        head.append(w.inverted() @ aim.to_quaternion())
    for o, qs in zip(TAIL, tracks):
        quats(o, qs)
    quats(SNAKE, head)
    completar()

    # checks: lowest point of each paw, and how far the ankle stays from where it should be
    report = {}
    for leg in LEGS:
        start, share, *_ = LEGS[leg]
        paw = O['%s_%s_Paw' % leg]
        rows = []
        for f in range(FRAMES):
            sc.frame_set(f + 1)
            pts = [paw.matrix_world @ v.co for v in paw.data.vertices]
            u = ((f / FRAMES - start) % 1) / share
            want = ankle(leg, f / FRAMES, toes[leg])
            miss = math.dist(want[:2], (paw.matrix_world.translation.y, paw.matrix_world.translation.z))
            rows.append((u < 1, min(q.z for q in pts), miss))
        report['%s_%s' % leg] = {'ground': [round(z, 3) for d, z, _ in rows if d], 'air_min': round(min(z for d, z, _ in rows if not d), 3),
                                 'miss': round(max(m for *_, m in rows), 4), 'fold': folds['%s_%s' % leg]}
    sc.frame_set(1)
    return {'paws': report, 'height': [round(height(p), 3) for p in phases], 'tilt': [round(math.degrees(tilt(p)), 1) for p in phases],
            'check': conferir(), 'panel': instalar_painel('Chimera'), 'loop': loop_gap()}


result = run()
