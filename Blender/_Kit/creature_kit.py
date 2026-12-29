"""Shared tools for the creature scripts: faceted meshes, one palette, joints, studio and animation helpers.
A build script sets NAME, PRE (material prefix), ROOT, OUT, PAL, MATERIAL, GRAD and GLOW, then runs this file with exec.
Every Part is one mesh whose origin is the joint it turns on; joints have no rest rotation, so all axes are the world's.
-Y is the front, +X the creature's left (right side of the front view), Z up."""
import bpy, bmesh, math, os, random
import numpy as np
from mathutils import Vector as V, Matrix, Quaternion
from mathutils.bvhtree import BVHTree

sin, cos, pi, rad = math.sin, math.cos, math.pi, math.radians
R = random.Random(7)
SIZE, CELL = 256, 16
PARTS, EMPTIES = {}, []


# ---------------------------------------------------------------- palette
def rgb(h):
    return np.array([int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)])


def make_materials():
    """PAL: key -> 4 shades, dark to light. GRAD: key -> (material, colour stops, (glow starts, glow full)). GLOW: key -> glow 0..1"""
    keys = list(PAL)
    base, glow = np.zeros((SIZE, SIZE, 4), np.float32), np.zeros((SIZE, SIZE, 4), np.float32)
    base[..., 3] = glow[..., 3] = 1
    for i, k in enumerate(keys):
        r, c = divmod(i, 4)
        for s in range(4):
            x = (c * 4 + s) * CELL
            base[r * CELL:(r + 1) * CELL, x:x + CELL, :3] = rgb(PAL[k][s]) * (1 - .45 * GLOW.get(k, 0))
            glow[r * CELL:(r + 1) * CELL, x:x + CELL, :3] = rgb(PAL[k][s]) * GLOW.get(k, 0)
    t = np.clip((np.arange(SIZE) - 8) / (SIZE - 16), 0, 1)
    for i, (k, (_, stops, (e0, e1))) in enumerate(GRAD.items()):
        y = 128 + i * 8
        col = np.stack([np.interp(t, [s[0] for s in stops], [rgb(s[1])[j] for s in stops]) for j in range(3)], 1)
        em = np.clip((t - e0) / (e1 - e0), 0, 1)
        base[y:y + 8, :, :3] = col * (1 - .45 * em[:, None])
        glow[y:y + 8, :, :3] = col * em[:, None]
    imgs = []
    for n, a in (('Palette', base), ('Glow', glow)):
        im = bpy.data.images.new(PRE + n, SIZE, SIZE)
        im.pixels.foreach_set(a.ravel())
        im.filepath_raw = os.path.join(OUT, '%s_%s.png' % (NAME, n))
        im.file_format = 'PNG'
        im.save()
        im.pack()
        imgs.append(im)
    for n in dict.fromkeys(list(MATERIAL.values()) + [g[0] for g in GRAD.values()]):
        m = bpy.data.materials.new(n)
        if not m.node_tree:
            m.use_nodes = True
        nt = m.node_tree
        b = next(x for x in nt.nodes if x.type == 'BSDF_PRINCIPLED')
        for im, sock, y in ((imgs[0], 'Base Color', 200), (imgs[1], 'Emission Color', -150)):
            q = nt.nodes.new('ShaderNodeTexImage')
            q.image, q.location, q.interpolation = im, (-350, y), 'Closest' if n not in [g[0] for g in GRAD.values()] else 'Linear'
            nt.links.new(q.outputs['Color'], b.inputs[sock])
        metal = 'Gold' in n or 'Metal' in n
        b.inputs['Roughness'].default_value = .38 if metal else .82
        b.inputs['Metallic'].default_value = .35 if metal else 0
        b.inputs['Specular IOR Level'].default_value = .4 if metal else .2
        b.inputs['Emission Strength'].default_value = 1.0


def clean():
    c = bpy.data.collections.get(NAME)
    if c:
        for o in list(c.all_objects):
            bpy.data.objects.remove(o, do_unlink=True)
        for k in list(c.children_recursive):
            bpy.data.collections.remove(k)
        bpy.data.collections.remove(c)
    for a in list(bpy.data.actions):
        bpy.data.actions.remove(a)
    for blocks in (bpy.data.meshes, bpy.data.materials, bpy.data.images):
        for b in list(blocks):
            if b.name.startswith(PRE):
                blocks.remove(b)


# ---------------------------------------------------------------- parts
class Part:
    """Faces are kept with their colour: (colour, shade) or (gradient, [value of each corner])."""
    def __init__(self, name, group, origin, parent=None):
        self.name, self.group, self.origin, self.parent = name, group, V(origin), parent
        self.v, self.f, self.c = [], [], []
        PARTS[name] = self

    def raw(self, verts, faces, cols):
        o = len(self.v)
        self.v += [V(p) for p in verts]
        self.f += [[i + o for i in f] for f in faces]
        self.c += cols

    def solid(self, verts, faces, col):
        """closed piece: normals out, bent faces split in triangles. col(i, centre, normal) or a fixed colour.
        A gradient colour is (name, {vertex: value})."""
        verts = [V(p) for p in verts]
        bm = bmesh.new()
        bv = [bm.verts.new(p) for p in verts]
        bm.verts.index_update()
        bf = [bm.faces.new([bv[i] for i in f]) for f in faces]
        bmesh.ops.recalc_face_normals(bm, faces=bf)
        of, oc = [], []
        for i, f in enumerate(bf):
            f.normal_update()
            ids = [v.index for v in f.verts]
            tris = [ids]
            if len(ids) == 4:
                a, b, d, e = (verts[k] for k in ids)
                if abs((b - a).cross(d - a).normalized().dot(e - a)) > .004:
                    tris = [[ids[0], ids[1], ids[2]], [ids[0], ids[2], ids[3]]] if (a - d).length < (b - e).length else \
                           [[ids[0], ids[1], ids[3]], [ids[1], ids[2], ids[3]]]
            elif len(ids) > 4:
                tris = [[ids[0], ids[k], ids[k + 1]] for k in range(1, len(ids) - 1)]
            flat = callable(col) and len(ids) > 4
            c0 = col(i, f.calc_center_median(), f.normal.copy()) if flat else None
            for t in tris:
                if callable(col) and not flat:
                    p = [verts[k] for k in t]
                    nn = (p[1] - p[0]).cross(p[2] - p[0])
                    c = col(i, sum(p, V()) / len(p), nn.normalized() if nn.length > 1e-9 else f.normal.copy())
                else:
                    c = c0 if flat else col
                of.append(t)
                oc.append((c[0], [c[1][k] for k in t]) if isinstance(c[1], dict) else (c[0], max(0, min(3, int(c[1])))))
        bm.free()
        self.raw(verts, of, oc)


def lit(name, lo=0, hi=3, bias=0., var=.3):
    """shade from the direction of the face, with a little variation: up is light, down is dark"""
    def f(i, c, n):
        return name, max(lo, min(hi, int(round(1.5 + 1.15 * n.z + bias + R.uniform(-var, var)))))
    return f


def sq(a, p=.8):
    c, s = cos(a), sin(a)
    return math.copysign(abs(c) ** p, c), math.copysign(abs(s) ** p, s)


def loft(part, rings, col, caps=(True, True)):
    n = len(rings[0])
    v = [p for r in rings for p in r]
    f = [[i * n + k, i * n + (k + 1) % n, (i + 1) * n + (k + 1) % n, (i + 1) * n + k] for i in range(len(rings) - 1) for k in range(n)]
    if caps[0]:
        f.append(list(range(n)))
    if caps[1]:
        f.append([(len(rings) - 1) * n + k for k in range(n)])
    part.solid(v, f, col)


def hull(part, pts, col, flat=4):
    bm = bmesh.new()
    for p in pts:
        bm.verts.new(p)
    bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=1e-4)
    r = bmesh.ops.convex_hull(bm, input=bm.verts[:])
    junk = [g for g in set(r['geom_interior'] + r['geom_unused']) if isinstance(g, bmesh.types.BMVert)]
    bmesh.ops.delete(bm, geom=junk, context='VERTS')
    bmesh.ops.dissolve_limit(bm, angle_limit=rad(flat), verts=bm.verts[:], edges=bm.edges[:])
    bm.verts.index_update()
    part.solid([v.co.copy() for v in bm.verts], [[v.index for v in f.verts] for f in bm.faces], col)
    bm.free()


def rock(part, c, r, col, n=14, seed=0, turn=None, p=1.0):
    """chunky faceted stone or muscle: hull of n points spread over an ellipsoid"""
    q = random.Random(seed * 7919 + n)
    m = turn or Matrix.Identity(3)
    pts = []
    for i in range(n):
        z = 1 - 2 * (i + .5) / n
        a = i * 2.39996 + q.uniform(-.25, .25)
        s = math.sqrt(max(0, 1 - z * z))
        k = q.uniform(.90, 1.06) * p
        pts.append(V(c) + m @ V((cos(a) * s * r[0] * k, sin(a) * s * r[1] * k, z * r[2] * k)))
    hull(part, pts, col, 9)


def smooth(pts, n):
    p = [V(q) for q in pts]
    p = [p[0] * 2 - p[1]] + p + [p[-1] * 2 - p[-2]]
    out = []
    for i in range(1, len(p) - 2):
        a, b, c, d = p[i - 1:i + 3]
        for k in range(n):
            t = k / n
            out.append(.5 * ((2 * b) + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return out + [p[-2]]


class Curve:
    """smooth line with even speed and a side direction that never twists: at(x) -> point, tangent, up, side"""
    def __init__(self, pts, up=(0, 0, 1), n=14):
        self.p = smooth(pts, n)
        self.l = [0.]
        for a, b in zip(self.p, self.p[1:]):
            self.l.append(self.l[-1] + (b - a).length)
        self.len = self.l[-1]
        u, self.f = V(up), []
        for i in range(len(self.p)):
            t = (self.p[min(i + 1, len(self.p) - 1)] - self.p[max(i - 1, 0)]).normalized()
            u = (u - t * u.dot(t)).normalized()
            self.f.append((t, u.copy()))

    def at(self, x):
        d = max(0, min(self.len, x * self.len))
        i = max(0, min(len(self.l) - 2, int(np.searchsorted(self.l, d)) - 1))
        k = (d - self.l[i]) / (self.l[i + 1] - self.l[i])
        t = self.f[i][0].lerp(self.f[i + 1][0], k).normalized()
        u = self.f[i][1].lerp(self.f[i + 1][1], k)
        u = (u - t * u.dot(t)).normalized()
        c = self.p[i].lerp(self.p[i + 1], k)
        if x < 0 or x > 1:
            c = c + t * (x - max(0, min(1, x))) * self.len
        return c, t, u, t.cross(u)


def tube(part, curve, rows, col, n=8, p=1., turn=0.):
    """rows: (x along the curve, half height, half width). Face i = row * n + side; side 0 starts at the top"""
    rr = []
    for x, h, w in rows:
        c, t, u, s = curve.at(x)
        r = []
        for k in range(n):
            a, b = sq(2 * pi * (k + turn) / n, p)
            r.append(c + u * a * h + s * b * w)
        rr.append(r)
    loft(part, rr, col)


def rows_grad(name, vals, n):
    """gradient that follows the rows of a tube"""
    return name, {i * n + k: v for i, v in enumerate(vals) for k in range(n)}


def spike(part, root, tip, w, th, up, col, bend=0., m=4):
    """tapered horn, claw or lock with a diamond section. col may be a gradient name: 0 at the root, 1 at the tip"""
    root, tip = V(root), V(tip)
    d = tip - root
    up = V(up)
    up = (up - d.normalized() * up.dot(d.normalized())).normalized()
    s = d.normalized().cross(up)
    v, val = [], {}
    for t, q in ((0, 1), (.42, .84), (.76, .45)):
        c = root + d * t + up * bend * sin(pi * t)
        for k in range(m):
            a = 2 * pi * k / m
            v.append(c + s * cos(a) * w * q + up * sin(a) * th * q)
            val[len(v) - 1] = t
    v.append(tip)
    val[len(v) - 1] = 1
    f = [[i * m + k, i * m + (k + 1) % m, i * m + m + (k + 1) % m, i * m + m + k] for i in (0, 1) for k in range(m)]
    f += [[2 * m + k, 2 * m + (k + 1) % m, 3 * m] for k in range(m)] + [list(range(m))]
    part.solid(v, f, (col, val) if isinstance(col, str) else col)


def crystal(part, root, tip, w, col, nrm=(0, 0, 1)):
    """gem that grows out of the skin: narrow at the root, widest near the base, pointed"""
    root, tip = V(root), V(tip)
    d = (tip - root).normalized()
    a = d.cross(V(nrm))
    a = a.normalized() if a.length > .1 else d.cross(V((1, 0, 0))).normalized()
    b = d.cross(a)
    L = (tip - root).length
    v, val = [], {}
    for t, q in ((-.15, .7), (.34, 1)):
        for k in range(5):
            an = 2 * pi * k / 5
            v.append(root + d * L * t + (a * cos(an) + b * sin(an) * .8) * w * q)
            val[len(v) - 1] = .15 if t < 0 else .55 + .25 * (k % 2)
    v.append(tip)
    val[len(v) - 1] = 1
    f = [[k, (k + 1) % 5, 5 + (k + 1) % 5, 5 + k] for k in range(5)] + [[5 + k, 5 + (k + 1) % 5, 10] for k in range(5)] + [list(range(5))]
    part.solid(v, f, (col, val))


def torus(part, c, axis, r, w, col, n=12, m=4, h=None, ref=None):
    """ring round an axis; r may be (a, b) for an oval, a along ref"""
    axis = V(axis).normalized()
    a = V(ref) if ref else (V((0, 0, 1)) if abs(axis.z) < .9 else V((1, 0, 0)))
    a = (a - axis * a.dot(axis)).normalized()
    b = axis.cross(a)
    ra, rb = r if isinstance(r, tuple) else (r, r)
    h = h or w
    v = []
    for k in range(n):
        q = 2 * pi * k / n
        d = a * cos(q) * ra + b * sin(q) * rb
        o = d.normalized()
        for j in range(m):
            t = 2 * pi * (j + .5) / m
            v.append(V(c) + d + o * cos(t) * w * 1.3 + axis * sin(t) * h * 1.3)
    f = [[k * m + j, k * m + (j + 1) % m, (k + 1) % n * m + (j + 1) % m, (k + 1) % n * m + j] for k in range(n) for j in range(m)]
    part.solid(v, f, col)


def disc(part, c, d, rx, ry, col, h=.02, up=V((0, 0, 1)), n=12, pinch=0.):
    """flat plate facing d, its front at c, h thick; pinch makes it almond shaped"""
    d = V(d).normalized()
    a = V(up).cross(d).normalized()
    b = d.cross(a)
    ring = []
    for k in range(n):
        q = 2 * pi * k / n
        y = sin(q) * (1 - pinch * abs(cos(q)))
        ring.append(a * cos(q) * rx + b * y * ry)
    v = [V(c) + p - d * h for p in ring] + [V(c) + p for p in ring]
    f = [[k, (k + 1) % n, n + (k + 1) % n, n + k] for k in range(n)] + [list(range(n)), [n + k for k in range(n)]]
    part.solid(v, f, col)


def sheet(part, grid, th, col, back=None):
    """membrane or cloth with real thickness from a grid of points [row][column]. col(row, column, side) -> colour,
    or a gradient name with vals through back = {(row, column): value}"""
    nr, nc = len(grid), len(grid[0])
    nm = []
    for i in range(nr):
        for j in range(nc):
            a = grid[min(i + 1, nr - 1)][j] - grid[max(i - 1, 0)][j]
            b = grid[i][min(j + 1, nc - 1)] - grid[i][max(j - 1, 0)]
            q = a.cross(b)
            nm.append(q.normalized() if q.length > 1e-7 else V((0, 0, 0)))
    flat = [p for r in grid for p in r]
    v = [p + n * th / 2 for p, n in zip(flat, nm)] + [p - n * th / 2 for p, n in zip(flat, nm)]
    N = nr * nc
    f, own = [], []
    for i in range(nr - 1):
        for j in range(nc - 1):
            q = [i * nc + j, i * nc + j + 1, (i + 1) * nc + j + 1, (i + 1) * nc + j]
            f.append(q)
            own.append((i, j, 0))
            f.append([k + N for k in q])
            own.append((i, j, 1))
    rim = [j for j in range(nc)] + [i * nc + nc - 1 for i in range(1, nr)] + [(nr - 1) * nc + j for j in range(nc - 2, -1, -1)] + [i * nc for i in range(nr - 2, 0, -1)]
    for a, b in zip(rim, rim[1:] + rim[:1]):
        f.append([a, b, b + N, a + N])
        own.append((min(a // nc, nr - 2), min(a % nc, nc - 2), 2))
    if back:
        val = {i * nc + j + s: x for (i, j), x in back.items() for s in (0, N)}
        part.solid(v, f, lambda i, c, n: (col(*own[i]), val))
    else:
        part.solid(v, f, lambda i, c, n: col(*own[i]))


# ---------------------------------------------------------------- decals cut on the facets below them
def clip(poly, a, b, c):
    """convex polygon [(u, v, t)] cut by the triangle a, b, c"""
    if (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0]) < 0:
        b, c = c, b
    for p, q in ((a, b), (b, c), (c, a)):
        side = [(q[0] - p[0]) * (w[1] - p[1]) - (q[1] - p[1]) * (w[0] - p[0]) for w in poly]
        out = []
        for i in range(len(poly)):
            j = (i + 1) % len(poly)
            if side[i] >= 0:
                out.append(poly[i])
            if (side[i] >= 0) != (side[j] >= 0):
                k = side[i] / (side[i] - side[j])
                out.append(tuple(poly[i][m] + (poly[j][m] - poly[i][m]) * k for m in range(3)))
        poly = out
        if len(poly) < 3:
            return []
    return poly



def decal(part, target, polys, d, u, col, lift=.008, facing=.12):
    """polys: convex, in (u, v) with v = up of the projection. col: fixed colour, or a function of the target face's colour."""
    d, u = V(d).normalized(), V(u).normalized()
    w = u.cross(d)
    if w.z < 0 or (abs(w.z) < 1e-6 and w.y > 0):
        w = -w
    for f, c in list(zip(target.f, target.c)):
        t = [target.v[i] for i in f]
        n = (t[1] - t[0]).cross(t[2] - t[0])
        if n.length < 1e-9 or n.normalized().dot(d) < facing:
            continue
        n.normalize()
        for k in range(1, len(t) - 1):
            tri = [(p.dot(u), p.dot(w)) for p in (t[0], t[k], t[k + 1])]
            lo, hi = [min(q[i] for q in tri) for i in (0, 1)], [max(q[i] for q in tri) for i in (0, 1)]
            for poly in polys:
                if any(max(q[i] for q in poly) < lo[i] or min(q[i] for q in poly) > hi[i] for i in (0, 1)):
                    continue
                cut = clip(list(poly), *tri)
                vs = []
                for q in cut:
                    if not vs or math.hypot(q[0] - vs[-1][0], q[1] - vs[-1][1]) > 1e-4:
                        vs.append(q)
                if len(vs) > 2 and math.hypot(vs[0][0] - vs[-1][0], vs[0][1] - vs[-1][1]) < 1e-4:
                    vs.pop()
                area = sum(vs[i][0] * vs[(i + 1) % len(vs)][1] - vs[(i + 1) % len(vs)][0] * vs[i][1] for i in range(len(vs))) if vs else 0
                if len(vs) < 3 or abs(area) < 2e-6:
                    continue
                pts = []
                for q in vs:
                    h = (t[0].dot(n) - (u * q[0] + w * q[1]).dot(n)) / d.dot(n)
                    pts.append(u * q[0] + w * q[1] + d * (h + lift))
                if (pts[1] - pts[0]).cross(pts[2] - pts[0]).dot(d) < 0:
                    pts.reverse()
                    vs.reverse()
                cc = col(c) if callable(col) else col
                part.raw(pts, [list(range(len(pts)))], [(cc, [q[2] for q in vs]) if isinstance(cc, str) else cc])


def fan(outline):
    n = len(outline)
    c = [sum(p[i] for p in outline) / n for i in (0, 1)]
    return [[(c[0], c[1], 0), (*outline[i], 0), (*outline[(i + 1) % n], 0)] for i in range(n)]


def inside(poly, outline):
    """the part of a convex polygon inside another convex one"""
    out = []
    for tri in fan(outline):
        q = clip([(*p, 0) for p in poly], *[t[:2] for t in tri])
        if q:
            out.append(q)
    return out


def circle(cx, cy, rx, ry, n=12):
    return [(cx + rx * math.cos(2 * math.pi * (k + .5) / n), cy + ry * math.sin(2 * math.pi * (k + .5) / n)) for k in range(n)]


def stroke(pts, halo=.055):
    """rune line [(u, v, width)]: bright centre, green edge and a halo that fades into the body colour"""
    q = [V((p[0], p[1])) for p in pts]
    row = []
    for i, p in enumerate(q):
        a = (p - q[i - 1]).normalized() if i else (q[1] - p).normalized()
        b = (q[i + 1] - p).normalized() if i < len(q) - 1 else a
        m = (a + b)
        m = m.normalized() if m.length > .2 else a
        nrm = V((-m.y, m.x))
        k = min(1.9, 1 / max(.35, abs(nrm.dot(V((-b.y, b.x))))))
        w = pts[i][2] / 2 * k
        h = w + halo * min(1, pts[i][2] / .03) * min(k, 1.3)
        row.append((p, nrm, w, h, .75 + .25 * min(1, pts[i][2] / .03)))
    out = []
    for (p, n, w, h, t), (p2, n2, w2, h2, t2) in zip(row, row[1:]):
        for s in (1, -1):
            quad = [(*p, t), (*p2, t2), (*(p2 + n2 * w2 * s), .68), (*(p + n * w * s), .68)]
            ring = [(*(p + n * w * s), .5), (*(p2 + n2 * w2 * s), .5), (*(p2 + n2 * h2 * s), 0), (*(p + n * h * s), 0)]
            for f in (quad, ring):
                out += [[f[0], f[1], f[2]], [f[0], f[2], f[3]]]
    return out

# ---------------------------------------------------------------- objects
def uv_of(c, n):
    if isinstance(c[1], (list, tuple)):
        y = (128 + list(GRAD).index(c[0]) * 8 + 4) / SIZE
        return [((8 + max(0, min(1, t)) * (SIZE - 16)) / SIZE, y + (.004 if k % 2 else -.004)) for k, t in enumerate(c[1])], GRAD[c[0]][0]
    r, q = divmod(list(PAL).index(c[0]), 4)
    x, y = ((q * 4 + c[1]) * CELL + 8) / SIZE, (r * CELL + 8) / SIZE
    return [(x + .012 * cos(6.283 * k / n), y + .012 * sin(6.283 * k / n)) for k in range(n)], MATERIAL[c[0]]


def build(hidden=()):
    """makes the objects. Parts whose parent is not a part hang from an empty of that name (EMPTIES: name, place, parent)"""
    clean()
    make_materials()
    top = bpy.data.collections.new(NAME)
    bpy.context.scene.collection.children.link(top)
    model = bpy.data.collections.new(NAME + '_Model')
    top.children.link(model)
    root = bpy.data.objects.new(ROOT, None)
    root.empty_display_size = .5
    model.objects.link(root)
    groups, objs, tris, at = {}, {ROOT: root}, {}, {ROOT: V()}
    for n, place, par in EMPTIES:
        e = objs[n] = bpy.data.objects.new(n, None)
        e.empty_display_size, e.parent, e.location = .25, objs[par], V(place) - at[par]
        at[n] = V(place)
        model.objects.link(e)
    for p in PARTS.values():
        at[p.name] = p.origin
    for p in PARTS.values():
        me = bpy.data.meshes.new(PRE + p.name)
        me.from_pydata([v - p.origin for v in p.v], [], p.f)
        uv = me.uv_layers.new(name='UVMap')
        mats = {}
        for poly, c in zip(me.polygons, p.c):
            pts, m = uv_of(c, poly.loop_total)
            if m not in mats:
                mats[m] = len(mats)
                me.materials.append(bpy.data.materials[m])
            poly.material_index = mats[m]
            for li, q in zip(poly.loop_indices, pts):
                uv.data[li].uv = q
        bm = bmesh.new()
        bm.from_mesh(me)
        bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4])
        bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=5e-5)
        bmesh.ops.dissolve_degenerate(bm, dist=2e-5, edges=bm.edges[:])
        for f in bm.faces:
            f.smooth = False
        bm.to_mesh(me)
        bm.free()
        o = objs[p.name] = bpy.data.objects.new(p.name, me)
        if p.name in hidden:
            o.scale = (0, 0, 0)
        if p.group not in groups:
            groups[p.group] = bpy.data.collections.new(p.group)
            model.children.link(groups[p.group])
        groups[p.group].objects.link(o)
        tris[p.name] = sum(len(f.vertices) - 2 for f in me.polygons)
    for p in PARTS.values():
        objs[p.name].parent = objs[p.parent or ROOT]
        objs[p.name].location = p.origin - at[p.parent or ROOT]
    bpy.context.view_layer.update()
    pts = [v for p in PARTS.values() if p.name not in hidden for v in p.v]
    return {'tris': sum(tris.values()), 'parts': len(objs), 'top': sorted(tris.items(), key=lambda t: -t[1])[:8],
            'min': [round(min(p[i] for p in pts), 2) for i in range(3)], 'max': [round(max(p[i] for p in pts), 2) for i in range(3)]}