"""4_Ataque: 18 frames (0.75 s), from the first pose of 1_Parada back to it.
The lion crouches, rears and slams both front paws, almost together, while the snake strikes forward and bites.
Run after animate_chimera.py and run_chimera.py. Running it again replaces only this animation."""
import bpy, math
from mathutils import Vector as V, Quaternion as Q

HERE = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\Chimera"
exec(open(HERE + r"\animate_chimera.py", encoding='utf-8').read().split('\nresult = main()')[0])

NAME, FRAMES = '4_Ataque', 18
LAST = FRAMES - 1
BONES = ('Leg', 'Lower_Leg', 'Paw')
IN, OUT, BOTH, LINE = (lambda x: x * x), (lambda x: 1 - (1 - x) ** 2), ss, (lambda x: x)


def track(q, keys):
    """keys = (frame, value, ease used to arrive there); frames count from 0"""
    for (a, x, _), (b, y, e) in zip(keys, keys[1:]):
        if q <= b:
            k = e((q - a) / (b - a))
            return tuple(i + (j - i) * k for i, j in zip(x, y)) if isinstance(x, tuple) else x + (y - x) * k
    return keys[-1][1]


# the body: tilt in degrees (negative = rearing), height of the hips and advance
TILT = ((0, 0, LINE), (3, 4, BOTH), (7.5, -21, OUT), (9, -19, LINE), (11, 7, IN), (13, 5, OUT), (LAST, 0, BOTH))
HIPS = ((0, 0, LINE), (3, -.26, BOTH), (7.5, -.02, OUT), (9, -.02, LINE), (11, -.20, IN), (13, -.17, OUT), (LAST, 0, BOTH))
MOVE = ((0, 0, LINE), (3, .16, BOTH), (7.5, -.05, BOTH), (9, -.10, LINE), (11, -.45, IN), (13.5, -.42, OUT), (LAST, 0, BOTH))
# front paws: ankle (y, z), angle of the paw, opening to the side
REST = (-.664, .332)


def swipe(late, reach):
    return ((0, (*REST, 0, 0), LINE), (2.5, (*REST, 0, 0), LINE), (7 + late, (-1.35, 2.05, -30, 34), OUT), (9 + late, (-1.95, 2.10, -48, 30), BOTH),
            (11 + late, (reach, .332, 0, 0), IN), (13.5 + late, (reach, .332, 0, 0), LINE), (15.3 + late * .5, ((reach - .664) / 2, .52, 16, 0), BOTH), (LAST, (*REST, 0, 0), BOTH))


PAWS = {'Left': swipe(0, -1.78), 'Right': swipe(.35, -1.62)}
# snake: raised and ready, then stretched forward beside the goat
READY = ((0, 8, 22, 36, 46, 52, 52, 46, 36, 24, 12, 4), (10, 30, 52, 70, 80, 84, 80, 76, 84, 110, 142, 170))
STRIKE = ((4, 12, 16, 16, 14, 10, 6, 2, -2, -5, -6, -6), (28, 62, 76, 82, 86, 96, 120, 148, 168, 178, 181, 181))


def attack():
    global PITCH, YAW
    usar('1_Parada')
    sc.frame_set(1)
    jaw = O['Snake_Jaw']
    jaw.rotation_mode, jaw.rotation_quaternion = 'QUATERNION', Q()
    bpy.context.view_layer.update()
    at = {o.name: o.matrix_world.translation.copy() for o in sc.objects}
    PITCH, YAW = READY
    ready = tail_targets()
    PITCH, YAW = STRIKE
    strike = tail_targets()
    first = {o: (o.location.copy(), o.rotation_euler.copy()) for o in sc.objects}
    repouso(jaw, 'rotation_quaternion')
    for a in list(animacoes()):
        if a.name == NAME:
            bpy.data.actions.remove(a)
    nova(NAME, FRAMES)
    frames = range(FRAMES)
    for who, start in (('Lion', 11), ('Goat', 12), ('Snake', 2)):      # lion and goat shut their eyes on the impact
        blink(who, [start], FRAMES)

    def euler(o, fx=None, fy=None, fz=None):       # added to the first pose of the idle
        for i, f in enumerate((fx, fy, fz)):
            chaves(o, 'rotation_euler', i, [first[o][1][i] + (rad(f(q)) if f else 0.) for q in frames])

    def place(o, fy=None, fz=None):
        for i, f in enumerate((None, fy, fz)):
            chaves(o, 'location', i, [first[o][0][i] + (f(q) if f else 0.) for q in frames])

    body = O['Anim_Corpo']
    oy, oz = at['Anim_Corpo'].y, at['Anim_Corpo'].z
    hy, hz = at['Hind_Left_Leg'].y - oy, at['Hind_Left_Leg'].z - oz
    tilt = lambda q: track(q, TILT)
    # the hips set the height, so the hind legs always reach the floor
    dz = lambda q: hz + track(q, HIPS) - (hy * math.sin(rad(tilt(q))) + hz * math.cos(rad(tilt(q))))
    dy = lambda q: track(q, MOVE)
    place(body, dy, dz)
    euler(body, tilt)
    for s in ('Left', 'Right'):
        for k in ('Front', 'Hind'):
            joints = [O['%s_%s_%s' % (k, s, b)] for b in BONES]
            a, b, c = [(at[o.name].y, at[o.name].z) for o in joints]
            out = []
            for q in frames:
                y, z, ang, side = track(q, PAWS[s]) if k == 'Front' else (*c, 0, 0)
                out.append((*pata(a, b, c, (y, z), (dy(q), dz(q), rad(tilt(q))), (oy, oz), -1 if k == 'Front' else 1, rad(ang)), rad(side) * (1 if s == 'Left' else -1)))
            for q in (0, LAST):                    # exactly the first pose of the idle
                out[q] = (*(first[o][1].x for o in joints), first[joints[0]][1].z)
            for i, o in enumerate(joints):
                chaves(o, 'rotation_euler', 0, [r[i] for r in out])
            chaves(joints[0], 'rotation_euler', 2, [r[3] for r in out])

    # lion: looks at the target all the time, roars while rearing and snaps on the impact
    euler(O['Lion_Head'], lambda q: track(q, ((0, 0, LINE), (3, 3, BOTH), (7.5, 13, OUT), (9, 13, LINE), (11.5, 3, IN), (13, -3, OUT), (LAST, 0, BOTH))))
    place(O['Lion_Head'], lambda q: track(q, ((0, 0, LINE), (3, .06, BOTH), (9, 0, BOTH), (11.3, -.12, IN), (13.5, -.08, OUT), (LAST, 0, BOTH))))
    euler(O['Lion_Jaw'], lambda q: track(q, ((0, 0, LINE), (3, 0, LINE), (7, 13, OUT), (11, 15, LINE), (13, 6, BOTH), (LAST, 0, BOTH))))
    ears = lambda q: track(q, ((0, 0, LINE), (4, 1, OUT), (12, 1, LINE), (LAST, 0, BOTH)))
    for s, m in (('Left', 1), ('Right', -1)):
        euler(O['Lion_Ear_' + s], lambda q: -16 * ears(q), lambda q: 6 * m * ears(q), lambda q: 14 * m * ears(q))
    swing = lambda q: track(q, ((0, 0, LINE), (4, 1, BOTH), (8.5, -1.2, BOTH), (12, 2.2, IN), (14.5, -.8, BOTH), (LAST, 0, BOTH)))
    for n, k in (('Mane_Rear', 2.0), ('Mane_Back', 1.7), ('Mane_Middle', 1.)):
        euler(O[n], lambda q: k * swing(q - .5 if 0 < q < LAST else q))

    # goat: turns ahead, leans back with the jump and nods on the impact
    ahead = lambda q: track(q, ((0, 0, LINE), (4, 1, BOTH), (13, 1, LINE), (LAST, 0, BOTH)))
    euler(O['Goat_Neck'], lambda q: track(q, ((0, 0, LINE), (3.5, -4, BOTH), (8, 9, BOTH), (12, 7, IN), (14, -2, BOTH), (LAST, 0, BOTH))), None, lambda q: -8 * ahead(q))
    nod = lambda q: track(q, ((0, 0, LINE), (4, -3, BOTH), (9, 4, BOTH), (12, 11, IN), (14.5, -3, BOTH), (LAST, 0, BOTH)))
    euler(O['Goat_Head'], lambda q: GL.x * nod(q), lambda q: GL.y * nod(q), lambda q: -26 * ahead(q))
    euler(O['Goat_Ears'], lambda q: -GL.x * nod(q - 1 if 1 < q < LAST else 0), lambda q: -GL.y * nod(q - 1 if 1 < q < LAST else 0))

    # snake: rises while the lion rears, shoots forward with the slam and bites
    n = len(TAIL)
    tracks, head = [[] for _ in TAIL], []
    for q in frames:
        w = Q((1, 0, 0), first[body][1].x + rad(tilt(q)))
        for i, (a, b) in enumerate(zip(ready, strike)):
            d = .12 * i
            up = track(q, ((0, 0, LINE), (1 + d * .5, 0, LINE), (6.4 + d, 1, BOTH), (99, 1, LINE)))
            go = track(q, ((0, 0, LINE), (8.4 + .05 * i, 0, LINE), (11 + .05 * i, 1, IN), (99, 1, LINE)))
            back = track(q, ((0, 0, LINE), (13 + .06 * (n - i), 0, LINE), (LAST, 1, BOTH)))
            x = Q().slerp(a, up).slerp(b, go).slerp(Q(), back)
            tracks[i].append(x)
            w = w @ x
        up = track(q, ((0, 0, LINE), (1.5, 0, LINE), (6.5, 1, BOTH), (13.4, 1, LINE), (LAST, 0, BOTH)))
        lift = track(q, ((0, 0, LINE), (6, 6, BOTH), (9, 14, BOTH), (11, 12, LINE), (12, -8, IN), (13.4, -5, OUT), (LAST, 0, BOTH)))
        aim = frame(heading(180, lift)) @ HEAD_REST.transposed()
        head.append(Q().slerp(w.inverted() @ aim.to_quaternion(), up))
    for o, qs in zip(TAIL, tracks):
        quats(o, qs)
    quats(SNAKE, head)
    side = V((0, 0, 1)).cross(V((.72, .69, .02))).normalized()
    gape = lambda q: track(q, ((0, 0, LINE), (6, 0, LINE), (9, 34, BOTH), (11, 46, LINE), (12, 0, IN), (LAST, 0, LINE)))
    quats(jaw, [Q(side, rad(gape(q))) for q in frames])
    completar()

    report = {}
    for k in ('Front', 'Hind'):
        for s in ('Left', 'Right'):
            paw, low = O['%s_%s_Paw' % (k, s)], []
            for q in frames:
                sc.frame_set(q + 1)
                low.append(round(min((paw.matrix_world @ v.co).z for v in paw.data.vertices), 3))
            report['%s_%s' % (k, s)] = low
    sc.frame_set(1)
    return {'low': report, 'check': conferir(), 'panel': instalar_painel('Chimera')}


result = attack()
