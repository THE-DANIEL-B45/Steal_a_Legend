"""Animation helpers shared by the creatures. Every joint is an object with no rest rotation, so angles are in world axes at rest.
A pose is {object: (offset, rotation matrix, scale)}. One key per frame; only location, rotation and scale (ready for Roblox).
Front is -Y: +X rotation leans forward, +Z turns to the creature's left, +Y tips to its left."""
import bpy, math, os
from mathutils import Vector as V, Matrix

P = os.path.join(os.path.dirname(KIT), '..', '..', '.claude', 'skills', 'animacoes-no-mesmo-modelo', 'scripts')
exec(open(os.path.join(P, "animacoes.py"), encoding="utf-8").read())
O, sin, cos, pi, rad = bpy.data.objects, math.sin, math.cos, math.pi, math.radians
bpy.context.scene.render.fps = FPS = globals().get('FPS', 24)       # set FPS before running this file to use another rate
ID = Matrix.Identity(3)


def clear_animations():
    """back to the rest pose, so the script can run again"""
    for _, i in alvos():
        if i.animation_data:
            i.animation_data_clear()
    for a in list(bpy.data.actions):
        bpy.data.actions.remove(a)
    for o in O:
        if 'rest_loc' in o:
            o.location, o.rotation_euler = o['rest_loc'], (0, 0, 0)
    bpy.context.view_layer.update()


def rot(x=0, y=0, z=0):
    return Matrix.Rotation(rad(z), 3, 'Z') @ Matrix.Rotation(rad(y), 3, 'Y') @ Matrix.Rotation(rad(x), 3, 'X')


def turn(axis, a):
    return Matrix.Rotation(rad(a), 3, V(axis).normalized())


def ease(a, b, t):
    x = max(0, min(1, (t - a) / (b - a)))
    return x * x * (3 - 2 * x)


def track(t, *k):
    """smooth path through (time, value); value may be a vector"""
    if t <= k[0][0]:
        return k[0][1]
    for (a, x), (b, y) in zip(k, k[1:]):
        if t <= b:
            return x + (y - x) * ease(a, b, t)
    return k[-1][1]


class Pose(dict):
    """pose.add(name, x, y, z degrees, loc) or pose.turn(name, matrix); later rotations are applied over the earlier ones"""
    def add(self, n, x=0, y=0, z=0, loc=(0, 0, 0)):
        return self.turn(n, rot(x, y, z), loc)

    def turn(self, n, m, loc=(0, 0, 0)):
        l, r, s = self.get(n, (V(), ID, 1))
        self[n] = (l + V(loc), m @ r, s)

    def size(self, n, s):
        l, r, _ = self.get(n, (V(), ID, 1))
        self[n] = (l, r, s)

    def world(self, n):
        """(position, rotation) of a joint in this pose"""
        l, r, _ = self.get(n, (V(), ID, 1))
        o = O[n]
        if not o.parent:
            return AT[n] + l, r
        p, q = self.world(o.parent.name)
        return p + q @ (AT[n] - AT[o.parent.name] + l), q @ r

    def point(self, n, p):
        """where a point that rests at p (world) goes when it is fixed to the joint n"""
        a, q = self.world(n)
        return a + q @ (V(p) - AT[n])


AT = {}


def joints(*names):
    """reads the rest places. Call once, with the model at rest"""
    bpy.context.view_layer.update()
    for o in O:
        if o.type in ('MESH', 'EMPTY'):
            AT[o.name] = o.matrix_world.translation.copy()
    for n in names:
        O[n].rotation_mode = 'XYZ'
        O[n]['rest_loc'] = tuple(O[n].location)


def basis(a, b):
    a = a.normalized()
    n = a.cross(b).normalized()
    return Matrix((a, n.cross(a), n)).transposed()


def limb(p, upper, lower, end, target, twist=ID, pole=None, pw=1.):
    """bends two pieces so that the joint `end` reaches target (world); end keeps the world rotation `twist`"""
    H, K, A = AT[upper], AT[lower], AT[end]
    par = O[upper].parent.name
    pp, pq = p.world(par)
    l = p.get(upper, (V(), ID, 1))[0]
    h = pp + pq @ (H - AT[par] + l)
    l1, l2 = (K - H).length, (A - K).length
    d = V(target) - h
    dist = max(abs(l1 - l2) + 1e-4, min(d.length, (l1 + l2) * .9995))
    d.normalize()
    rest_bend = (K - H) - (A - H) * ((K - H).dot(A - H) / (A - H).length_squared)
    q = pq @ rest_bend                                  # pole: where the knee points; pw = how much of it, 0 to 1
    if pole:
        q = q.normalized().lerp(V(pole).normalized(), pw)
    q = (q - d * q.dot(d)).normalized()
    ca = max(-1, min(1, (l1 * l1 + dist * dist - l2 * l2) / (2 * l1 * dist)))
    k = h + d * l1 * ca + q * l1 * math.sqrt(1 - ca * ca)
    e = h + d * dist
    n, m = d.cross(q), (A - H).cross(rest_bend)          # normal of the bend: never lines up with a piece, so nothing flips
    R1 = basis(k - h, n) @ basis(K - H, m).transposed()
    R2 = basis(e - k, n) @ basis(A - K, m).transposed()
    p[upper] = (l, pq.transposed() @ R1, 1)
    p[lower] = (p.get(lower, (V(), ID, 1))[0], R1.transposed() @ R2, 1)
    p[end] = (V(), R2.transposed() @ twist, 1)


def follow(p, chain, pts, ends):
    """lays a chain of joints along world points (one per joint, plus the end), turning each piece without twisting.
    ends = rest place of the far end of the last piece"""
    for i, n in enumerate(chain):
        rest = (AT[chain[i + 1]] if i + 1 < len(chain) else V(ends)) - AT[n]
        par = O[n].parent.name
        pp, pq = p.world(par)
        a = pp + pq @ (AT[n] - AT[par] + p.get(n, (V(), ID, 1))[0])
        want = (V(pts[i + 1]) - a)
        r = (pq @ rest).rotation_difference(want).to_matrix() @ pq
        p[n] = (p.get(n, (V(), ID, 1))[0], pq.transposed() @ r, 1)


def bend(p, chain, x=0, y=0, z=0):
    """spreads a turn over the whole chain"""
    n = len(chain)
    for c in chain:
        p.add(c, x / n, y / n, z / n)


def bake(name, frames, bones, scaled=(), loop=True):
    """frames: list of poses, one per frame"""
    N = len(frames)
    act = _criar(name, 1, N)
    for b in bones:
        _bag(act, 'OBJECT', b)
    usar(name)

    def put(fcs, path, i, v):
        f = fcs.find(path, index=i) or fcs.new(path, index=i)
        still = max(v) - min(v) < 1e-6
        pts = [(1, v[0]), (N, v[0])] if still else list(enumerate(v, 1))
        f.keyframe_points.add(len(pts))
        f.keyframe_points.foreach_set('co', [c for q in pts for c in q])
        for k in f.keyframe_points:
            k.interpolation = 'LINEAR'
        f.update()
    for b in bones:
        fcs = canais(O[b])
        rest, e = V(O[b]['rest_loc']), None
        loc, eul, siz = [], [], []
        for p in frames:
            l, r, s = p.get(b, (V(), ID, 1 if b not in scaled else 0))
            e = r.to_euler('XYZ', e) if e else r.to_euler('XYZ')
            loc.append(rest + l)
            eul.append(e.copy())
            siz.append(s)
        for i in range(3):
            put(fcs, 'location', i, [x[i] for x in loc])
            put(fcs, 'rotation_euler', i, [x[i] for x in eul])
            if b in scaled:
                put(fcs, 'scale', i, [x if not hasattr(x, '__len__') else x[i] for x in siz])
    return {'frames': N, 'seconds': round(N / FPS, 3)}


def seam(a, b, bones):
    """largest jump between two poses: studs and degrees"""
    zero = (V(), ID, 1)
    m = max((a.get(n, zero)[0] - b.get(n, zero)[0]).length for n in bones)
    g = max(math.degrees((a.get(n, zero)[1].transposed() @ b.get(n, zero)[1]).to_quaternion().angle) % 360 for n in bones)
    return round(m, 5), round(min(g, 360 - g), 4)


def lowest(objects, frames):
    """lowest point of some meshes in some frames of the active animation, to check the feet"""
    sc, out = bpy.context.scene, {}
    for f in frames:
        sc.frame_set(f)
        dg = bpy.context.evaluated_depsgraph_get()
        out[f] = [round(min((O[n].evaluated_get(dg).matrix_world @ v.co).z for v in O[n].data.vertices), 3) for n in objects]
    return out
