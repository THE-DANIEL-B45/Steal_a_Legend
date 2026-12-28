"""1_Parada: 8 s loop. The lion breathes and flicks its ears, the snake rises over the hip and looks ahead,
the goat looks from side to side with its mouth slightly open.
Run after build_mythical_chimera.py and aura_mythical_chimera.py, with the model at rest. Running it again replaces the animation."""
import bpy, math, os
from mathutils import Vector as V, Matrix, Quaternion as Q

P = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\.claude\skills\animacoes-no-mesmo-modelo\scripts"
exec(open(os.path.join(P, "animacoes.py"), encoding="utf-8").read())

NAME, FPS, SECONDS = "1_Parada", 24, 8
FRAMES = FPS * SECONDS
sc = bpy.context.scene
sc.render.fps = FPS
O = bpy.data.objects
rad = math.radians
TAIL = [O['Serpent_Tail_%d' % i] for i in range(1, 14)]
SNAKE = O['Serpent_Head']
GAZ = rad(77)                                   # where the goat looks at rest, as in the build script
GF, GL = V((math.sin(GAZ), -math.cos(GAZ), 0)), V((math.cos(GAZ), math.sin(GAZ), 0))


def ss(x):
    x = max(0., min(1., x))
    return x * x * (3 - 2 * x)


def keyed(t, keys):
    """eases between (time, value) pairs"""
    for (a, x), (b, y) in zip(keys, keys[1:]):
        if t <= b:
            return x + (y - x) * ss((t - a) / (b - a))
    return keys[-1][1]


def breath(t):
    """three breaths: in, a longer out, a short rest"""
    p = (t % SECONDS) / SECONDS * 3 % 1
    return ss(p / .40) if p < .45 else 1 - ss((p - .45) / .47)


def flick(t, *starts):
    """quick ear flicks: fast out, slower back, a small rebound"""
    out = 0
    for a in starts:
        x = t - a
        if 0 < x < .5:
            out += ss(x / .08) if x < .08 else math.exp(-(x - .08) * 9) * math.cos((x - .08) * 14) * (1 - ss((x - .35) / .15))
    return out


# ---------------------------------------------------------------- shape: the chest fills with air
def add_breath_shape(o):
    if o.data.shape_keys:
        o.shape_key_clear()
    o.shape_key_add(name='Repouso', from_mix=False)
    k = o.shape_key_add(name='Respirar', from_mix=False)
    o.data.shape_keys.name = 'Respirar_' + o.name
    m = o.matrix_world
    for i, v in enumerate(o.data.vertices):
        p = m @ v.co
        w = math.exp(-((p.y + .15) / 1.05) ** 2)
        k.data[i].co = v.co + V((p.x * .075 * w, 0, (.030 if p.z > 2.4 else -.045) * w * min(1, abs(p.z - 2.4) / .5)))
    return o.data.shape_keys


# ---------------------------------------------------------------- snake: target pose
def frame(t, u=V((0, 0, 1))):
    t = t.normalized()
    u = (u - t * u.dot(t)).normalized()
    return Matrix((t, u, t.cross(u))).transposed()


PITCH = (-8, 5, 22, 40, 55, 62, 60, 52, 42, 32, 20, 10, 3)
YAW = (0, 0, 0, 5, 16, 38, 68, 98, 124, 145, 160, 172, 178)      # 0 back, 90 creature's left, 180 ahead


def heading(yaw, pitch):
    a, b = rad(yaw), rad(pitch)
    return V((math.sin(a) * math.cos(b), math.cos(a) * math.cos(b), math.sin(b)))


def tail_targets():
    at = [o.matrix_world.translation.copy() for o in TAIL + [SNAKE]]
    world = [frame(heading(y, p)) @ frame(b - a).transposed() for a, b, y, p in zip(at, at[1:], YAW, PITCH)]
    local = [(a.transposed() @ b).to_quaternion() for a, b in zip([Matrix.Identity(3)] + world, world)]
    return local


HEAD_REST = frame(V((.74, .67, .06)))


def main():
    for a in list(animacoes()):
        if a.name == NAME:
            bpy.data.actions.remove(a)
    keys = [add_breath_shape(O[n]) for n in ('Lion_Body', 'Runes_Flank_Left', 'Runes_Flank_Right', 'Runes_Back')]
    for o in TAIL + [SNAKE, O['Goat_Jaw']]:
        o.rotation_mode = 'QUATERNION'
        o.rotation_quaternion = Q()
    bpy.context.view_layer.update()
    raised = tail_targets()
    base = {o: o.location.copy() for o in (O['Lion_Body'], O['Lion_Head'])}

    act = _criar(NAME, 1, FRAMES)
    # a slot for every piece that moves, and for the leg joints, so later animations can leave them clean
    legs = [O['%s_%s_%s' % (a, s, b)] for a, bs in (('Front', ('Upper_Leg', 'Lower_Leg', 'Paw')), ('Rear', ('Thigh', 'Shank', 'Paw')))
            for s in ('Left', 'Right') for b in bs]
    moving = [O[n] for n in ('Anim_Corpo', 'Lion_Body', 'Lion_Head', 'Lion_Jaw', 'Lion_Ear_Left', 'Lion_Ear_Right', 'Goat_Neck', 'Goat_Head')] + legs
    for o in moving + TAIL + [SNAKE, O['Goat_Jaw']]:
        _bag(act, 'OBJECT', o.name)
    for k in keys:
        _bag(act, 'KEY', k.name)
    usar(NAME)

    times = [f / FPS for f in range(FRAMES)]
    wave = lambda t, n, ph=0.: math.sin(2 * math.pi * (n * t / SECONDS) + ph)

    def euler(o, fx=None, fy=None, fz=None):
        for i, f in enumerate((fx, fy, fz)):
            chaves(o, 'rotation_euler', i, [rad(f(t)) if f else 0. for t in times])

    def place(o, fy=None, fz=None):
        for i, f in enumerate((None, fy, fz)):
            chaves(o, 'location', i, [base[o][i] + (f(t) if f else 0.) for t in times])

    # lion: the torso rises between the legs, the head follows a moment later
    late = lambda t, d: breath(t - d)
    place(O['Lion_Body'], None, lambda t: .035 * breath(t))
    euler(O['Lion_Body'], lambda t: -.7 * breath(t))
    place(O['Lion_Head'], lambda t: -.02 * late(t, .12), lambda t: .035 * late(t, .12))
    euler(O['Lion_Head'], lambda t: -2.6 * late(t, .18) + .5 * wave(t, 1), lambda t: .8 * wave(t, 1), lambda t: 3.2 * wave(t, 1))
    euler(O['Lion_Jaw'], lambda t: 3.6 * max(0., late(t, .55) - late(t, .1) * .6))
    for k in keys:
        chaves(k, 'key_blocks["Respirar"].value', 0, [breath(t) for t in times])
    left, right = lambda t: flick(t, 1.0, 1.28, 5.3, 6.9), lambda t: flick(t, 3.1, 3.36, 5.42)
    euler(O['Lion_Ear_Left'], lambda t: -10 * left(t) - 1.5 * late(t, .25), lambda t: 13 * left(t), lambda t: 30 * left(t))
    euler(O['Lion_Ear_Right'], lambda t: -10 * right(t) - 1.5 * late(t, .25), lambda t: -13 * right(t), lambda t: -30 * right(t))
    for o in [O['Anim_Corpo']] + legs:
        euler(o)

    # goat: ahead, hold, behind, hold, and back; the neck leads and the chin dips on the way
    look = ((0, 0), (.15, 0), (1.05, -40), (2.5, -36), (3.7, 38), (5.2, 34), (6.2, -14), (6.8, -12), (7.8, 0), (8, 0))
    turn = lambda t: keyed(t % SECONDS, look)
    speed = lambda t: abs(turn(t + .06) - turn(t - .06)) / .12
    euler(O['Goat_Neck'], lambda t: .8 * wave(t, 2), lambda t: 1.2 * late(t, .1), lambda t: .24 * turn(min(t + .10, SECONDS)))
    dip = lambda t: 3.5 * min(1, speed(t) / 70)
    euler(O['Goat_Head'], lambda t: GL.x * (dip(t) - 1.5 * late(t, .2)), lambda t: GL.y * (dip(t) - 1.5 * late(t, .2)), lambda t: .80 * turn(t))
    jaw_axis = GF.cross(V((0, 0, -1))).normalized()
    quats(O['Goat_Jaw'], [Q(jaw_axis, rad(11 + 2.5 * wave(t, 3) + 1.5 * wave(t, 5))) for t in times])

    # snake: a wave runs from the hip to the head, both going up and coming down
    n = len(TAIL)
    tracks, head = [[] for _ in TAIL], []
    for t in times:
        w = Q()
        for i, q in enumerate(raised):
            up = ss((t - .5 - .045 * i) / 1.45) - ss((t - 6.0 - .045 * (n - 1 - i) * .6) / 1.35)
            over = .06 * math.sin(max(0, min(1, (t - 1.9 - .045 * i) / .8)) * math.pi)           # settles after rising
            sway = Q((0, 0, 1), rad((.5 + 1.5 * up) * wave(t, 3, 0) * math.sin(i * .55 + .6))) @ Q((1, 0, 0), rad(1.1 * up * wave(t, 2) * math.cos(i * .5)))
            x = Q().slerp(q, min(1.1, up)) if up <= 1 else q
            if over > 0:
                x = x @ Q().slerp(q, over)
            x = sway @ x
            tracks[i].append(x)
            w = w @ x
        up = ss((t - .95) / 1.5) - ss((t - 6.0) / 1.4)
        glance = keyed(t, ((0, 0), (3.3, 0), (3.8, 14), (4.4, 12), (4.9, -10), (5.5, -8), (6.0, 0), (8, 0)))
        aim = frame(heading(180 + glance, -4 + 2 * wave(t, 3))) @ HEAD_REST.transposed()
        head.append(Q().slerp(w.inverted() @ aim.to_quaternion(), up))
    for o, qs in zip(TAIL, tracks):
        quats(o, qs)
    quats(SNAKE, head)
    sc.frame_set(1)
    return {'conferir': conferir(), 'painel': instalar_painel('Quimera'), 'loop': loop_gap()}


def quats(o, qs):
    out = [qs[0].copy()]
    for q in qs[1:]:
        q = q.copy()
        if q.dot(out[-1]) < 0:
            q.negate()
        out.append(q)
    for i in range(4):
        chaves(o, 'rotation_quaternion', i, [q[i] for q in out])


def loop_gap():
    """step from the last frame to the first, beside the biggest step inside the loop"""
    def pose(f):
        sc.frame_set(f)
        return {o.name: o.matrix_world.translation.copy() for o in sc.objects}
    a, first, big = pose(1), pose(1), 0
    for f in range(2, FRAMES + 1):
        b = pose(f)
        big = max(big, max((b[k] - a[k]).length for k in a))
        a = b
    sc.frame_set(1)
    return {'last_to_first': round(max((first[k] - a[k]).length for k in a), 4), 'biggest_step': round(big, 4)}


result = main()
