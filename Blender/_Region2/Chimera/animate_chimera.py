"""1_Parada: 8 s loop. The lion flicks its ears, the snake rises over the hip and looks ahead,
the goat looks from side to side, and all three breathe, each at its own pace.
Run after build_chimera.py, with the model at rest. Running it again replaces the animation."""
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
TAIL = [O['Serpent_Tail_%02d' % i] for i in range(1, 13)]
SCALES = [O['Serpent_Scale_%02d' % i] for i in range(1, 12)]
SNAKE = O['Snake_Head']
GAZ = rad(73)                                   # where the goat looks at rest, as in the build script
GL = V((math.cos(GAZ), math.sin(GAZ), 0))


def ss(x):
    x = max(0., min(1., x))
    return x * x * (3 - 2 * x)


def keyed(t, keys):
    """eases between (time, value) pairs"""
    for (a, x), (b, y) in zip(keys, keys[1:]):
        if t <= b:
            return x + (y - x) * ss((t - a) / (b - a))
    return keys[-1][1]


def breath(t, n=3):
    """n breaths in the loop: in, a longer out, a short rest"""
    p = (t % SECONDS) / SECONDS * n % 1
    return ss(p / .40) if p < .45 else 1 - ss((p - .45) / .47)


def flick(t, *starts):
    """quick ear flicks: fast out, slower back, a small rebound"""
    out = 0
    for a in starts:
        x = t - a
        if 0 < x < .5:
            out += ss(x / .08) if x < .08 else math.exp(-(x - .08) * 9) * math.cos((x - .08) * 14) * (1 - ss((x - .35) / .15))
    return out


def blink(who, starts, frames):
    """half, closed, closed, half: four frames from each start (counted from 0)"""
    for state, shown in (('Half', (0, 3)), ('Closed', (1, 2))):
        o = O['%s_Lids_%s' % (who, state)]
        on = {s + k for s in starts for k in shown}
        for i in range(3):
            chaves(o, 'scale', i, [1. if f in on else 0. for f in range(frames)])
            for k in canais(o).find('scale', index=i).keyframe_points:
                k.interpolation = 'CONSTANT'


LIDS = ['%s_Lids_%s' % (w, s) for w in ('Lion', 'Goat', 'Snake') for s in ('Half', 'Closed')]
MOUTH_SHUT = -19                                # jaw angle that closes the lion's mouth


# ---------------------------------------------------------------- shape: the bodies fill with air
def lion_air(p):
    w = math.exp(-((p.y - .25) / .85) ** 2)
    return V((p.x * .085 * w, 0, (.035 if p.z > 1.9 else -.055) * w * min(1, abs(p.z - 1.9) / .6)))


NECK_AXIS = (V((.42, .166, 2.49)), V((.73, .232, 3.16)), V((.97, .343, 3.46)))


def goat_air(p):
    a, b = NECK_AXIS[:2] if p.z < 3.16 else NECK_AXIS[1:]
    d = b - a
    c = a + d * max(-.2, min(1, (p - a).dot(d) / d.length_squared))
    return (p - c) * .10 * ss((3.65 - p.z) / .45)


def snake_air(o):
    """each ring swells round the line that joins its joint to the next"""
    i = int(o.name[-2:]) - 1
    a, b = [x.matrix_world.translation.copy() for x in (TAIL + [SNAKE])[i:i + 2]]
    d = b - a
    return lambda p: (p - a - d * ((p - a).dot(d) / d.length_squared)) * .11


def add_breath_shape(o, air):
    if o.data.shape_keys:
        o.shape_key_clear()
    o.shape_key_add(name='Repouso', from_mix=False)
    k = o.shape_key_add(name='Respirar', from_mix=False)
    o.data.shape_keys.name = 'Respirar_' + o.name
    m = o.matrix_world.copy()
    for i, v in enumerate(o.data.vertices):
        k.data[i].co = v.co + air(m @ v.co)
    return o.data.shape_keys


# ---------------------------------------------------------------- snake: target pose
def frame(t, u=V((0, 0, 1))):
    t = t.normalized()
    u = (u - t * u.dot(t)).normalized()
    return Matrix((t, u, t.cross(u))).transposed()


PITCH = (0, 8, 17, 26, 36, 45, 50, 46, 36, 24, 12, 4)
YAW = (6, 22, 44, 64, 77, 83, 86, 90, 100, 120, 148, 172)      # 0 back, 90 creature's left, 180 ahead


def heading(yaw, pitch):
    a, b = rad(yaw), rad(pitch)
    return V((math.sin(a) * math.cos(b), math.cos(a) * math.cos(b), math.sin(b)))


def tail_targets():
    at = [o.matrix_world.translation.copy() for o in TAIL + [SNAKE]]
    world = [frame(heading(y, p)) @ frame(b - a).transposed() for a, b, y, p in zip(at, at[1:], YAW, PITCH)]
    return [(a.transposed() @ b).to_quaternion() for a, b in zip([Matrix.Identity(3)] + world, world)]


HEAD_REST = frame(V((.72, .69, .02)))


def main():
    for a in list(animacoes()):
        if a.name == NAME:
            bpy.data.actions.remove(a)
    lion = [add_breath_shape(O[n], lion_air) for n in ('Main_Lion_Body', 'Belly', 'Back_Spikes', 'Runes_Flank_Left', 'Runes_Flank_Right')]
    goat = [add_breath_shape(O[n], goat_air) for n in ('Goat_Neck', 'Goat_Neck_Fur', 'Goat_Collar')]
    snake = [(add_breath_shape(o, snake_air(o)), int(o.name[-2:])) for o in TAIL + SCALES]
    keys = lion + goat + [k for k, _ in snake]
    for o in TAIL + [SNAKE]:
        o.rotation_mode = 'QUATERNION'
        o.rotation_quaternion = Q()
    bpy.context.view_layer.update()
    raised = tail_targets()
    base = {o: o.location.copy() for o in (O['Main_Lion_Body'], O['Lion_Head'], O['Chest'])}

    act = _criar(NAME, 1, FRAMES)
    # a slot for every piece that moves, and for the leg joints, so later animations can leave them clean
    legs = [O['%s_%s_%s' % (a, s, b)] for a in ('Front', 'Hind') for s in ('Left', 'Right') for b in ('Leg', 'Lower_Leg', 'Paw')]
    moving = [O[n] for n in ('Anim_Corpo', 'Main_Lion_Body', 'Chest', 'Lion_Head', 'Lion_Jaw', 'Lion_Ear_Left', 'Lion_Ear_Right', 'Goat_Neck', 'Goat_Head', *LIDS)] + legs
    for o in moving + TAIL + [SNAKE]:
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

    def fill(k, f):
        chaves(k, 'key_blocks["Respirar"].value', 0, [f(t) for t in times])

    # lion: the torso rises between the legs, the head follows a moment later
    late = lambda t, d: breath(t - d)
    place(O['Main_Lion_Body'], None, lambda t: .045 * breath(t))
    euler(O['Main_Lion_Body'], lambda t: -.7 * breath(t))
    place(O['Chest'], lambda t: -.05 * breath(t), lambda t: -.02 * breath(t))
    place(O['Lion_Head'], lambda t: -.02 * late(t, .12), lambda t: .035 * late(t, .12))
    euler(O['Lion_Head'], lambda t: -2.6 * late(t, .18) + .5 * wave(t, 1), lambda t: .8 * wave(t, 1), lambda t: 3.2 * wave(t, 1))
    # mouth: closes for a moment and opens again, a little wider at first
    shut = lambda t: keyed(t, ((0, 0), (1.7, 0), (2.1, 1), (2.9, 1), (3.3, -.22), (3.8, 0), (5.7, 0), (6.1, 1), (6.8, 1), (7.2, -.22), (7.7, 0), (8, 0)))
    euler(O['Lion_Jaw'], lambda t: MOUTH_SHUT * shut(t) + (1 - max(0, shut(t))) * 3.6 * max(0., late(t, .55) - late(t, .1) * .6))
    blink('Lion', [int(t * FPS) for t in (.9, 3.35, 4.9, 5.2, 7.25)], FRAMES)
    blink('Goat', [int(t * FPS) for t in (.45, 2.55, 4.1, 5.75)], FRAMES)
    blink('Snake', [int(t * FPS) for t in (1.35, 3.0, 4.55, 6.5)], FRAMES)
    left, right = lambda t: flick(t, 1.0, 1.28, 5.3, 6.9), lambda t: flick(t, 3.1, 3.36, 5.42)
    euler(O['Lion_Ear_Left'], lambda t: -10 * left(t) - 1.5 * late(t, .25), lambda t: 13 * left(t), lambda t: 30 * left(t))
    euler(O['Lion_Ear_Right'], lambda t: -10 * right(t) - 1.5 * late(t, .25), lambda t: -13 * right(t), lambda t: -30 * right(t))
    for o in [O['Anim_Corpo']] + legs:
        euler(o)

    # breathing: the lion slowly, the goat and the snake a little faster; in the snake the air runs from the head to the hip
    for k in lion:
        fill(k, breath)
    for k in goat:
        fill(k, lambda t: breath(t - .5, 4))
    for k, i in snake:
        fill(k, lambda t: breath(t - .3 - .05 * (12 - i), 4))

    # goat: ahead, hold, behind, hold, and back; the neck leads and the chin dips on the way
    look = ((0, 0), (.15, 0), (1.05, -40), (2.5, -36), (3.7, 38), (5.2, 34), (6.2, -14), (6.8, -12), (7.8, 0), (8, 0))
    turn = lambda t: keyed(t % SECONDS, look)
    speed = lambda t: abs(turn(t + .06) - turn(t - .06)) / .12
    euler(O['Goat_Neck'], lambda t: .8 * wave(t, 2), lambda t: -1.8 * breath(t - .6, 4), lambda t: .24 * turn(min(t + .10, SECONDS)))
    nod = lambda t: 3.5 * min(1, speed(t) / 70) - 2.4 * breath(t - .7, 4)
    euler(O['Goat_Head'], lambda t: GL.x * nod(t), lambda t: GL.y * nod(t), lambda t: .80 * turn(t))

    # snake: a wave runs from the hip to the head, both going up and coming down
    n = len(TAIL)
    tracks, head = [[] for _ in TAIL], []
    for t in times:
        w = Q()
        for i, q in enumerate(raised):
            up = ss((t - .5 - .045 * i) / 1.45) - ss((t - 6.0 - .045 * (n - 1 - i) * .6) / 1.35)
            over = .06 * math.sin(max(0, min(1, (t - 1.9 - .045 * i) / .8)) * math.pi)           # settles after rising
            sway = Q((0, 0, 1), rad((.5 + 1.5 * up) * wave(t, 3, 0) * math.sin(i * .55 + .6))) @ Q((1, 0, 0), rad(1.1 * up * wave(t, 2) * math.cos(i * .5)))
            x = Q().slerp(q, up)
            if over > 0:
                x = x @ Q().slerp(q, over)
            x = sway @ x
            tracks[i].append(x)
            w = w @ x
        up = ss((t - .95) / 1.5) - ss((t - 6.0) / 1.4)
        glance = keyed(t, ((0, 0), (3.3, 0), (3.8, -14), (4.4, -12), (4.9, 4), (5.5, 3), (6.0, 0), (8, 0)))
        aim = frame(heading(180 + glance, -6 + 4 * breath(t - .3, 4))) @ HEAD_REST.transposed()
        head.append(Q().slerp(w.inverted() @ aim.to_quaternion(), up))
    for o, qs in zip(TAIL, tracks):
        quats(o, qs)
    quats(SNAKE, head)
    sc.frame_set(1)
    return {'conferir': conferir(), 'painel': instalar_painel('Chimera'), 'loop': loop_gap()}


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
