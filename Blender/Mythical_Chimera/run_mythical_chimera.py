"""3_Correndo: gallop in place, 15 frames (0.63 s) in a loop. Rear paws, a stretched flight, front paws, a gathered flight.
Run after animate_mythical_chimera.py. Running it again replaces only this animation."""
import bpy, math
from mathutils import Vector as V, Quaternion as Q

HERE = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\Mythical_Chimera"
exec(open(HERE + r"\animate_mythical_chimera.py", encoding='utf-8').read().split('\nresult = main()')[0])

NAME, FRAMES = '3_Correndo', 15
SPEED = 7.6                                     # ground covered in one cycle
LOW = -.20                                      # the body runs lower than it stands
GRAVITY = 32
CYCLE = FRAMES / FPS
# leg: touch-down phase, share of the cycle on the ground, where the ankle lands (y), how high it swings, fold of the paw
LEGS = {('Rear', 'Right'): (.00, .24, .62, .62, 62), ('Rear', 'Left'): (.07, .24, .62, .62, 62),
        ('Front', 'Right'): (.44, .21, -1.66, .72, 78), ('Front', 'Left'): (.52, .21, -1.66, .72, 78)}
BONES = {'Front': ('Upper_Leg', 'Lower_Leg', 'Paw'), 'Rear': ('Thigh', 'Shank', 'Paw')}


def periodic(force, n=600):
    """height curve of a mass pushed by this force: free fall whenever no paw is down"""
    dt = CYCLE / n
    a = [force(i / n) for i in range(n)]
    m = sum(a) / n
    vel, x = [], 0.
    for q in a:
        x += (q - m) * dt
        vel.append(x)
    m = sum(vel) / n
    pos, x = [], 0.
    for q in vel:
        x += (q - m) * dt
        pos.append(x)
    m = sum(pos) / n
    return lambda p: pos[int(round((p % 1) * n)) % n] - m


def push(kind):
    def f(p):
        out = 0
        for (k, _), (start, share, *_) in LEGS.items():
            u = ((p - start) % 1) / share
            if k == kind and u < 1:
                out += math.sin(math.pi * u) * math.pi / 2 / share / 4        # each paw carries a quarter of the weight
        return out
    return f


rear, front = push('Rear'), push('Front')
height = periodic(lambda p: GRAVITY * (rear(p) + front(p)))
tilt_raw = periodic(lambda p: rear(p) - front(p))
TILT = rad(5.5) / max(abs(tilt_raw(i / 60)) for i in range(60))
tilt = lambda p: tilt_raw(p) * TILT             # positive = nose down


def ankle(leg, p, toe):
    """(y, z, paw angle) of the ankle. On the ground the paw goes back with the floor, then rolls over the toes."""
    start, share, land, lift, fold = LEGS[leg]
    u = ((p - start) % 1) / share
    end = land + SPEED * share
    off = 38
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
    PITCH = (-6, 0, 8, 18, 30, 42, 52, 58, 55, 45, 30, 14, 4)
    YAW = (0, 0, 0, 0, 5, 16, 36, 66, 100, 130, 155, 170, 178)
    raised = tail_targets()
    body = O['Anim_Corpo']
    base = {o: o.location.copy() for o in (body, O['Lion_Body'], O['Lion_Head'])}
    repouso(body, 'location')
    for n in ('Mane_Back', 'Mane_Middle', 'Goat_Ears'):
        repouso(O[n], 'rotation_euler')
    for a in list(animacoes()):
        if a.name == NAME:
            bpy.data.actions.remove(a)
    nova(NAME, FRAMES)
    phases = [f / FRAMES for f in range(FRAMES)]
    osc = lambda p, ph=0.: math.sin(2 * math.pi * (p - ph))

    def euler(o, fx=None, fy=None, fz=None):
        for i, f in enumerate((fx, fy, fz)):
            chaves(o, 'rotation_euler', i, [f(p) if f else 0. for p in phases])

    def place(o, dy=0., fz=None):
        for i, f in enumerate((0, dy, 0)):
            chaves(o, 'location', i, [base[o][i] + f + (fz(p) if fz and i == 2 else 0.) for p in phases])

    # body and legs
    dz = lambda p: LOW + height(p)
    place(body, 0, dz)
    euler(body, tilt)
    place(O['Lion_Body'])
    euler(O['Lion_Body'], None, lambda p: rad(1.1) * osc(p, .1))
    origin = (at['Anim_Corpo'].y, at['Anim_Corpo'].z)
    short = 0
    for leg in LEGS:
        k, s = leg
        joints = [O['%s_%s_%s' % (k, s, b)] for b in BONES[k]]
        a, b, c = [(at[o.name].y, at[o.name].z) for o in joints]
        out = []
        for p in phases:
            y, z, ang = ankle(leg, p, toes[leg])
            out.append(pata(a, b, c, (y, z), (0, dz(p), tilt(p)), origin, 1, ang))
        for i, o in enumerate(joints):
            chaves(o, 'rotation_euler', 0, [q[i] for q in out])

    # lion head: stays level and looks ahead, ears flat, mouth panting
    place(O['Lion_Head'])
    euler(O['Lion_Head'], lambda p: -.75 * tilt(p - .04) + rad(1.5), None, lambda p: rad(.8) * osc(p))
    euler(O['Lion_Jaw'], lambda p: rad(4 + 3 * osc(p, .2)))
    ear = lambda p: rad(-20 + 7 * osc(p, .18))
    euler(O['Lion_Ear_Left'], ear, lambda p: rad(7), lambda p: rad(16))
    euler(O['Lion_Ear_Right'], ear, lambda p: rad(-7), lambda p: rad(-16))
    euler(O['Mane_Back'], lambda p: rad(1.8) * osc(p, .28))
    euler(O['Mane_Middle'], lambda p: rad(1.0) * osc(p, .20))

    # goat: looks ahead, neck absorbing the bounce
    euler(O['Goat_Neck'], lambda p: rad(-3) - .7 * tilt(p - .06) + rad(2.5) * osc(p, .22), None, lambda p: rad(-10))
    nod = lambda p: rad(2 + 4 * osc(p, .34))
    euler(O['Goat_Head'], lambda p: GL.x * nod(p), lambda p: GL.y * nod(p), lambda p: rad(-34))
    euler(O['Goat_Ears'], lambda p: GL.x * rad(5) * osc(p, .45), lambda p: GL.y * rad(5) * osc(p, .45))
    axis = GF.cross(V((0, 0, -1))).normalized()
    quats(O['Goat_Jaw'], [Q(axis, rad(12 + 4 * osc(p, .4))) for p in phases])

    # snake: leans back with the speed, a wave runs along it, the head stays steady looking ahead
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

    # checks: lowest point of each paw, and how far it slips over the moving floor while it is down
    report = {}
    for leg in LEGS:
        k, s = leg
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
                                 'miss': round(max(m for *_, m in rows), 4)}
    sc.frame_set(1)
    return {'paws': report, 'height': [round(height(p), 3) for p in phases], 'tilt': [round(math.degrees(tilt(p)), 1) for p in phases],
            'check': conferir(), 'panel': instalar_painel('Quimera'), 'loop': loop_gap()}


result = run()
