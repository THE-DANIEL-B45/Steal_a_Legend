"""Animation tools shared by the newer creatures: particles, waves, baking of the three animations and checks. Run after animation_kit.py."""
import random


def pulse(t, a, b, c, d):
    """0 before a, 1 between b and c, 0 after d"""
    return ease(a, b, t) * (1 - ease(c, d, t))


def wave(p, chain, t, amp, freq=1, lag=.5, axis='x', phase=0., grow=.35):
    """wave that runs down a chain of joints. t: 0..1 of the loop, freq: whole number of beats per loop"""
    for i, n in enumerate(chain):
        a = amp * (1 + grow * i) * sin(2 * pi * freq * t - lag * i + phase)
        p.add(n, *((a, 0, 0) if axis == 'x' else (0, a, 0) if axis == 'y' else (0, 0, a)))


def blink(p, name, t, times, d=.09, hold=.03):
    """eyelids are scaled from 0 to 1, for a moment"""
    p.size(name, max([pulse(t, a, a + d * .4, a + d * .4 + hold, a + d + hold) for a in times] + [0]))


def stream(p, names, t, T, source, vel, life, size, seed=1, spread=(.3, .3, .3), grav=0., grow=.25, per=1, align=False, drag=0., spin=0.):
    """looping particles, each sent `per` times per loop of T seconds. source(time) gives where one is born; vel is studs per second.
    align points the piece (its +Z) backwards along the movement, -1 forwards"""
    r = random.Random(seed)
    m = len(names)
    for j, n in enumerate(names):
        t0 = (j + r.uniform(-.2, .2)) / m * T / per
        v = V(vel(j) if callable(vel) else vel) + V([r.uniform(-s, s) for s in spread])
        li, sz = life * r.uniform(.8, 1.1), size * r.uniform(.75, 1.2)
        dt = (t - t0) % (T / per)
        if dt >= li:
            p[n] = (V(), ID, 0)
            continue
        born = source((t - dt) % T)
        k = (1 - math.exp(-drag * dt)) / drag if drag else dt
        at = born + v * k + V((0, 0, -.5 * grav * dt * dt))
        now = v * math.exp(-drag * dt) - V((0, 0, grav * dt))
        q = dt / li
        s = sz * ease(0, grow, q) * (1 - ease(.45, 1, q))
        m3 = V((0, 0, 1)).rotation_difference(now * (1 if align == -1 else -1)).to_matrix() if align and now.length > 1e-3 else rot(0, 0, spin * dt + 40 * j)
        p[n] = (at - AT[n], m3, s)


def burst(p, names, t, t0, at, vel, life, size, seed=2, grav=0., drag=4., align=True, grow=.12):
    """one shot of particles from a point. vel(j, random) gives the speed of each"""
    r = random.Random(seed)
    for j, n in enumerate(names):
        v = V(vel(j, r))
        li, sz = life * r.uniform(.75, 1.1), size * r.uniform(.7, 1.2)
        dt = t - t0 - r.uniform(0, .03)
        if dt <= 0 or dt >= li:
            p[n] = (V(), ID, 0)
            continue
        k = (1 - math.exp(-drag * dt)) / drag
        now = v * math.exp(-drag * dt) - V((0, 0, grav * dt))
        q = dt / li
        p[n] = (V(at) + v * k - V((0, 0, .5 * grav * dt * dt)) - AT[n], V((0, 0, 1)).rotation_difference(-now).to_matrix() if align else ID, sz * ease(0, grow, q) * (1 - ease(.4, 1, q)))


def hide(p, names):
    for n in names:
        p[n] = (V(), ID, 0)


def blend(a, b, k, bones):
    """pose between two poses, joint by joint"""
    zero = (V(), ID, 1)
    p = Pose()
    for n in bones:
        (l, r, s), (l2, r2, s2) = a.get(n, zero), b.get(n, zero)
        q = r.to_quaternion().slerp(r2.to_quaternion(), k)
        p[n] = (l.lerp(l2, k), q.to_matrix(), s + (s2 - s) * k if not hasattr(s, '__len__') and not hasattr(s2, '__len__') else s)
    return p


def make_actions(title, clips, moves, scaled, idle0=None, start=1):
    """clips: [(name, function(seconds) -> pose, seconds, loops)]. The one-shot clips must start and end like frame 1 of the first loop"""
    out, first = {}, None
    bones = moves + [s for s in scaled if s not in moves]
    for name, fn, T, loops in clips:
        N = int(round(T * FPS))
        fr = [fn(i / FPS) for i in range(N + 1)]
        if loops:
            out[name] = bake(name, fr[:N], bones, scaled)
            out['seam ' + name] = seam(fr[0], fr[N], moves)
            first = first or fr[0]
        else:
            fr = [fn(i * T / (N - 1)) for i in range(N)]        # N frames in all, the last one is the end pose
            out[name] = bake(name, fr, bones, scaled)
            out['seam ' + name] = (seam(first, fr[0], moves), seam(first, fr[-1], moves))
        out['jump ' + name] = jumps(fr, moves)
    usar(clips[0][0])
    out['conferir'], out['panel'] = conferir(), instalar_painel(title)
    return out


def jumps(frames, bones):
    """largest turn of one joint between two frames: (degrees, joint, frame)"""
    zero, best = (V(), ID, 1), (0, '', 0)
    for i, (a, b) in enumerate(zip(frames, frames[1:])):
        for n in bones:
            g = math.degrees((a.get(n, zero)[1].transposed() @ b.get(n, zero)[1]).to_quaternion().angle) % 360
            g = min(g, 360 - g)
            if g > best[0]:
                best = (round(g, 1), n, i + 1)
    return best


def ground(objects, name, step=3):
    """lowest point of the meshes in an animation: (height, mesh, frame)"""
    usar(name)
    N = int(bpy.data.actions[name].frame_end)
    low = lowest(objects, range(1, N + 1, step))
    return min((min(v), objects[v.index(min(v))], f) for f, v in low.items())


def heading(yaw, pitch=0.):
    """direction in space: yaw 0 = straight back (+Y), 90 = creature's left; pitch 90 = up"""
    y, q = math.radians(yaw), math.radians(pitch)
    return V((math.sin(y) * math.cos(q), math.cos(y) * math.cos(q), math.sin(q)))


def frame(d, up=(0, 0, 1)):
    d = V(d).normalized()
    s = d.cross(V(up)).normalized()
    return Matrix((s, d, s.cross(d))).transposed()


def rest_dirs(names, tip):
    """direction of each piece of a chain in the rest pose; tip: where the last one ends"""
    q = [AT[n] for n in names] + [V(tip)]
    return [(b - a).normalized() for a, b in zip(q, q[1:])]


def aim(p, names, rest, dirs, base=None):
    """points every piece of a chain along dirs (in the space of the chain's parent, or of the world when base is its rotation)"""
    old = base or ID
    for n, a, b in zip(names, rest, dirs):
        new = frame(b) @ frame(a).transposed()
        p.turn(n, old.transposed() @ new)
        old = new


def point_to(p, names, rest, dirs):
    """turns a limb so that each piece points along dirs (space of the limb's parent), with the least twist from the rest pose"""
    old = ID
    for n, a, b in zip(names, rest, dirs):
        new = V(a).rotation_difference(V(b).normalized()).to_matrix()
        l, _, s = p.get(n, (V(), ID, 1))
        p[n] = (l, old.transposed() @ new, s)
        old = new


def path(t, *keys):
    """vector that goes through keys (time, vector), eased between them"""
    return V([track(t, *[(k[0], k[1][i]) for k in keys]) for i in range(3)])


def loop_path(u, *vs):
    """closed smooth curve through evenly spaced vectors; u: 0 to 1"""
    n = len(vs)
    i, f = int(u * n) % n, u * n % 1
    a, b, c, d = (V(vs[(i + k) % n]) for k in (-1, 0, 1, 2))
    return .5 * (2 * b + (c - a) * f + (2 * a - 5 * b + 4 * c - d) * f * f + (3 * b - a - 3 * c + d) * f ** 3)