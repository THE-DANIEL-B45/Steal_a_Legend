"""Builds the Chimera. 1 unit = 1 stud, faces -Y, creature's left = +X.
Running it again replaces only the Chimera collection.
P(x, gx, gy): gx, gy are pixels of the SIDE view of the reference enlarged 3x (gx nose to tail, gy down)."""
import bpy, bmesh, math, os, random
import numpy as np
from mathutils import Vector as V
from mathutils.bvhtree import BVHTree

OUT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\Chimera"
NAME = "Chimera"
K = 4.8 / 868
R = random.Random(7)


def P(x, gx, gy):
    return V((x, (gx - 560) * K, (906 - gy) * K))


# ---------------------------------------------------------------- palette
PAL = {  # 4 shades each: 0 dark .. 3 light
    'body':   ('95613D', 'a87140', 'B98243', 'cc9650'),
    'belly':  ('8b7050', '9f8360', 'b39670', 'c4a881'),
    'face':   ('b98240', 'ca9449', 'D8A653', 'e6b966'),
    'muzzle': ('c4a878', 'd6bc8e', 'E7D0A4', 'f1deb9'),
    'dark':   ('140b09', '2a1914', '493023', '5d3f2f'),
    'mouth':  ('2a0e0c', '4d1a17', '7d3329', '9c4438'),
    'tooth':  ('d8c6a4', 'e8dabd', 'f4ead2', 'fff8e8'),
    'mane':   ('452019', '6e3627', '87432f', '9f543a'),
    'ear':    ('68452F', '7d5334', '95613D', 'ab7446'),
    'goat':   ('5f4029', '7d5636', '93683f', 'A8794D'),
    'gmuz':   ('b08a6c', 'c49d7e', 'd4af90', 'e0c0a3'),
    'horn':   ('2b211b', '3a2b22', '49352A', '584336'),
    'snake':  ('065a3f', '087B55', '1d8f63', '35a273'),
    'sbelly': ('3fae76', '5cc78a', '8ad79c', 'b2e3a8'),
    'amber':  ('b86a12', 'dc8c1e', 'f3ab34', 'ffd070'),
    'iris':   ('2a150c', '4a2714', '68391d', '8a5029'),
    'white':  ('e6dcc4', 'f1e9d6', 'fbf6ea', 'ffffff'),
    'tint':   ('3a6b40', '427646', '4b814d', '568c56'),
}
MATERIAL = {'body': 'CH_Lion_Fur', 'belly': 'CH_Lion_Fur', 'face': 'CH_Lion_Fur', 'muzzle': 'CH_Lion_Fur', 'ear': 'CH_Lion_Fur',
            'dark': 'CH_Details', 'mouth': 'CH_Details', 'tooth': 'CH_Details', 'iris': 'CH_Details', 'white': 'CH_Details', 'amber': 'CH_Details',
            'mane': 'CH_Mane', 'goat': 'CH_Goat', 'gmuz': 'CH_Goat', 'horn': 'CH_Goat', 'snake': 'CH_Serpent', 'sbelly': 'CH_Serpent', 'tint': 'CH_Emerald_Glow'}
KEYS = list(PAL)
# gradient strips: (material, colour stops, emission from 0 to 1 along the strip)
GRAD = {}
for i in range(4):
    GRAD['body%d' % i] = ('CH_Emerald_Glow', [(0, PAL['body'][i]), (.35, '8fa552'), (.60, '24E8A0'), (.78, '4df5b8'), (1, '76FFD0')], (.25, .75))
GRAD['glow'] = ('CH_Emerald_Glow', [(0, '087B55'), (.4, '24E8A0'), (.75, '4df5b8'), (1, '76FFD0')], (-.15, .7))
GRAD['horn'] = ('CH_Emerald_Glow', [(0, PAL['horn'][1]), (.35, '1f6b4c'), (.65, '24E8A0'), (1, '76FFD0')], (.2, .8))
SIZE, CELL = 256, 16
COLORS_PER_ROW = 4


def clean():
    c = bpy.data.collections.get(NAME)
    if c:
        for o in list(c.all_objects):
            bpy.data.objects.remove(o, do_unlink=True)
        for k in list(c.children_recursive):
            bpy.data.collections.remove(k)
        bpy.data.collections.remove(c)
    for blocks in (bpy.data.meshes, bpy.data.materials, bpy.data.images):
        for b in list(blocks):
            if b.name.startswith('CH_') or (b.users == 0 and blocks == bpy.data.meshes):
                blocks.remove(b)


def rgb(h):
    return np.array([int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)])


def make_materials():
    base, glow = np.zeros((SIZE, SIZE, 4), np.float32), np.zeros((SIZE, SIZE, 4), np.float32)
    base[..., 3] = glow[..., 3] = 1
    for i, k in enumerate(KEYS):
        r, c = divmod(i, COLORS_PER_ROW)
        for s in range(4):
            x = (c * 4 + s) * CELL
            base[r * CELL:(r + 1) * CELL, x:x + CELL, :3] = rgb(PAL[k][s])
            if k == 'amber':
                glow[r * CELL:(r + 1) * CELL, x:x + CELL, :3] = rgb(PAL[k][s]) * .25
            if k == 'sbelly':
                glow[r * CELL:(r + 1) * CELL, x:x + CELL, :3] = rgb(PAL[k][s]) * .3
    t = np.clip((np.arange(SIZE) - 8) / (SIZE - 16), 0, 1)
    for i, (k, (_, stops, (e0, e1))) in enumerate(GRAD.items()):
        y = 128 + i * 8
        col = np.stack([np.interp(t, [s[0] for s in stops], [rgb(s[1])[j] for s in stops]) for j in range(3)], 1)
        em = np.clip((t - e0) / (e1 - e0), 0, 1)
        base[y:y + 8, :, :3] = col * (1 - .4 * em[:, None])
        glow[y:y + 8, :, :3] = col * em[:, None]
    imgs = []
    for n, a in (('Palette', base), ('Glow', glow)):
        im = bpy.data.images.new('CH_' + n, SIZE, SIZE)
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
            q.image, q.location = im, (-350, y)
            nt.links.new(q.outputs['Color'], b.inputs[sock])
        b.inputs['Roughness'].default_value = .85
        b.inputs['Specular IOR Level'].default_value = .18
        b.inputs['Emission Strength'].default_value = .8


# ---------------------------------------------------------------- parts
PARTS = {}


class Part:
    """One mesh object; its origin is the joint it turns on. Faces are kept with their colour:
    (colour, shade) or (gradient, [value of each corner])."""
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
            c = col(i, f.calc_center_median(), f.normal.copy()) if callable(col) else col
            tris = [ids]
            if len(ids) == 4:
                a, b, d, e = (verts[k] for k in ids)
                if abs((b - a).cross(d - a).normalized().dot(e - a)) > .004:
                    tris = [[ids[0], ids[1], ids[2]], [ids[0], ids[2], ids[3]]] if (a - d).length < (b - e).length else \
                           [[ids[0], ids[1], ids[3]], [ids[1], ids[2], ids[3]]]
            elif len(ids) > 4:
                tris = [[ids[0], ids[k], ids[k + 1]] for k in range(1, len(ids) - 1)]
            for j, t in enumerate(tris):
                of.append(t)
                if isinstance(c[1], dict):
                    oc.append((c[0], [c[1][k] for k in t]))
                else:
                    s = c[1]
                    oc.append((c[0], max(0, min(3, s))))
        bm.free()
        self.raw(verts, of, oc)


def loft(part, rings, col, caps=(True, True)):
    n = len(rings[0])
    v = [p for r in rings for p in r]
    f = [[i * n + k, i * n + (k + 1) % n, (i + 1) * n + (k + 1) % n, (i + 1) * n + k] for i in range(len(rings) - 1) for k in range(n)]
    if caps[0]:
        f.append(list(range(n)))
    if caps[1]:
        f.append([(len(rings) - 1) * n + k for k in range(n)])
    part.solid(v, f, col)


def facets(part, rings, col):
    """like loft, for rings turned half a step from one to the next: angular triangles instead of rows of squares"""
    n = len(rings[0])
    v = [p for r in rings for p in r]
    f = []
    for i in range(len(rings) - 1):
        a, b = i * n, i * n + n
        for k in range(n):
            l = (k + 1) % n
            f += [[a + k, a + l, b + k], [b + k, a + l, b + l]] if i % 2 == 0 else [[a + k, b + l, b + k], [a + k, a + l, b + l]]
    part.solid(v, f + [list(range(n)), [(len(rings) - 1) * n + k for k in range(n)]], col)


def hull(part, pts, col):
    bm = bmesh.new()
    for p in pts:
        bm.verts.new(p)
    bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=1e-4)
    r = bmesh.ops.convex_hull(bm, input=bm.verts[:])
    junk = [g for g in set(r['geom_interior'] + r['geom_unused']) if isinstance(g, bmesh.types.BMVert)]
    bmesh.ops.delete(bm, geom=junk, context='VERTS')
    bmesh.ops.dissolve_limit(bm, angle_limit=math.radians(4), verts=bm.verts[:], edges=bm.edges[:])
    bm.verts.index_update()
    part.solid([v.co.copy() for v in bm.verts], [[v.index for v in f.verts] for f in bm.faces], col)
    bm.free()


def lit(name, lo=0, hi=3, bias=0.):
    """shade from the direction of the face, with a little variation: up is light, down is dark"""
    def f(i, c, n):
        s = 1.55 + 1.3 * n.z + bias + R.uniform(-.22, .22)
        return name, max(lo, min(hi, int(round(s))))
    return f


def sq(a, p=.8):
    c, s = math.cos(a), math.sin(a)
    return math.copysign(abs(c) ** p, c), math.copysign(abs(s) ** p, s)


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


# ---------------------------------------------------------------- decals cut on the facets below them
def halo_of(c):
    """gradient that starts in the colour of the face under the rune; its border lies flush with the skin"""
    return '%s%d' % (c[0] if c[0] in ('body',) else 'body', c[1] if not isinstance(c[1], list) else 1)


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
                    pts.append(u * q[0] + w * q[1] + d * (h + (lift if col is not halo_of else .002 + (lift + .004) * min(1, q[2] / .5))))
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




def ribbon(part, f, path, w, rad, closed=False, off=.018, vals=(.35, 1, .35)):
    """glowing line wrapped round a limb. path = [(angle, height)], f(angle, height, off) = point on the skin, rad turns angles into studs"""
    n = len(path)
    pts = []
    for i, (a, h) in enumerate(path):
        p0 = path[i - 1] if i else ((path[-2][0] - 2 * math.pi, path[-2][1]) if closed else path[0])
        p1 = path[i + 1] if i < n - 1 else ((path[1][0] + 2 * math.pi, path[1][1]) if closed else path[-1])
        d0, d1 = V(((a - p0[0]) * rad, h - p0[1])), V(((p1[0] - a) * rad, p1[1] - h))
        d0 = d0.normalized() if d0.length > 1e-6 else d1.normalized()
        d1 = d1.normalized() if d1.length > 1e-6 else d0
        m = d0 + d1
        m = m.normalized() if m.length > .1 else d0
        nn = V((-m.y, m.x))
        k = min(1.6, 1 / max(.4, abs(nn.dot(V((-d1.y, d1.x))))))
        for s in (-1, 0, 1):
            pts.append(f(a + nn.x * s * w / 2 * k / rad, h + nn.y * s * w / 2 * k, off * (1 if s == 0 else .55)))
    fs, cs = [], []
    mid = sum(pts, V()) / len(pts)
    for i in range(n - 1):
        for j in (0, 1):
            q = [i * 3 + j, i * 3 + j + 1, i * 3 + j + 4, i * 3 + j + 3]
            nrm = (pts[q[1]] - pts[q[0]]).cross(pts[q[3]] - pts[q[0]])
            c = [vals[j], vals[j + 1], vals[j + 1], vals[j]]
            if nrm.dot(pts[q[0]] - f(path[i][0], path[i][1], -.2)) < 0:
                q.reverse()
                c.reverse()
            fs.append(q)
            cs.append(('glow', c))
    part.raw(pts, fs, cs)


def skin(target, c, n, e1, mid=0., span=.35):
    """function that finds the skin of a limb round the axis (c, n)"""
    tree = BVHTree.FromPolygons([tuple(v) for v in target.v], target.f)
    n = V(n).normalized()
    e1 = (V(e1) - n * V(e1).dot(n)).normalized()
    e2 = n.cross(e1)

    def f(a, h, off):
        d = e1 * math.cos(a) + e2 * math.sin(a)
        o = c + n * h
        hit = tree.ray_cast(o + d * 1.5, -d)[0]
        return (hit if hit else o + d * .3) + d * off
    # the bands bend exactly at the edges of the limb
    q = [v - c for v in target.v]
    a = sorted({round(math.atan2(p.dot(e2), p.dot(e1)) % (2 * math.pi), 2) for p in q if abs(p.dot(n) - mid) < span})
    ring = [0.]
    for x in a + [2 * math.pi]:
        while x - ring[-1] > .30:
            ring.append(ring[-1] + min(.26, (x - ring[-1]) / 2))
        if x - ring[-1] > .07 or x == 2 * math.pi:
            ring.append(x)
    f.ring = ring
    return f


def bracelet(part, f, rad, h0, h1, zig=10, w=.045, tint=True):
    """two bright lines, with a zigzag between them on a darker green strip"""
    ring = f.ring
    N0 = len(ring) - 1
    if tint:
        pts = [f(a, h, .012) for a in ring for h in (h0, h1)]
        fs = []
        for i in range(N0):
            q = [i * 2, i * 2 + 2, i * 2 + 3, i * 2 + 1]
            if (pts[q[1]] - pts[q[0]]).cross(pts[q[3]] - pts[q[0]]).dot(pts[q[0]] - f(ring[i], h0, -.2)) < 0:
                q.reverse()
            fs.append(q)
        part.raw(pts, fs, [('tint', R.randint(0, 2)) for _ in fs])
        m = (h1 - h0) * .22
        zz = [(math.pi * k / zig / 2, (h0 + h1) / 2 + (0 if k % 2 else (h1 - h0) / 2 - m if k % 4 else m - (h1 - h0) / 2)) for k in range(4 * zig + 1)]
        ribbon(part, f, zz, w * .62, rad, True, .030)
    for h in (h0, h1):
        ribbon(part, f, [(a, h) for a in ring], w, rad, True, .026)


# ================================================================ lion body
BODY = Part('Main_Lion_Body', 'Main_Lion_Body', P(0, 640, 560), 'Anim_Corpo')
rows = [(320, 480, 690, .55), (400, 425, 735, .84), (480, 398, 742, .97), (570, 386, 738, 1.0), (660, 380, 728, 1.0), (750, 378, 712, 1.0),
        (830, 384, 696, .98), (895, 408, 672, .86), (938, 455, 632, .62), (953, 505, 585, .34)]
rings = []
for i, (gx, t, b, w) in enumerate(rows):
    rings.append([P(w * sq(2 * math.pi * k / 12, .84)[1], gx, (t + b) / 2 - (b - t) / 2 * sq(2 * math.pi * k / 12, .84)[0]) for k in range(12)])
loft(BODY, rings, lit('body', 0, 3, .3))
CHEST = Part('Chest', 'Main_Lion_Body', P(0, 400, 600), 'Main_Lion_Body')
loft(CHEST, [[P(w * sq(2 * math.pi * k / 10)[1], gx, (t + b) / 2 - (b - t) / 2 * sq(2 * math.pi * k / 10)[0]) for k in range(10)]
             for gx, t, b, w in ((275, 540, 690, .42), (320, 500, 735, .66), (400, 480, 752, .74), (470, 520, 750, .62))], lit('body', 0, 2, 0))
BELLY = Part('Belly', 'Main_Lion_Body', P(0, 640, 700), 'Main_Lion_Body')
loft(BELLY, [[P(w * sq(2 * math.pi * k / 10)[1], gx, (t + b) / 2 - (b - t) / 2 * sq(2 * math.pi * k / 10)[0]) for k in range(10)]
             for gx, t, b, w in ((470, 650, 735, .60), (540, 645, 748, .84), (640, 640, 744, .86), (720, 630, 722, .80), (790, 620, 690, .55))],
     lambda i, c, n: ('belly', 2 if n.z > -.3 else 1))


def column(part, s, rows, col, n=10, p=.74):
    """rows: gy, gx front, gx back, inner x, outer x"""
    rr = []
    for gy, g0, g1, x0, x1 in rows:
        r = []
        for k in range(n):
            c, q = sq(2 * math.pi * (k + .5) / n, p)
            r.append(P(s * ((x0 + x1) / 2 + (x1 - x0) / 2 * q), (g0 + g1) / 2 - (g1 - g0) / 2 * c, gy))
        rr.append(r)
    loft(part, rr, col)


def shard(part, name, root, tip, w, nrm, th=.05, lo=0, hi=2):
    """pointed lock"""
    root, tip, nrm = V(root), V(tip), V(nrm).normalized()
    d = tip - root
    s = d.normalized().cross(nrm).normalized()
    v = []
    for t, q in ((0, .8), (.45, 1)):
        c = root + d * t
        v += [c + s * w * q, c + nrm * th, c - s * w * q, c - nrm * th]
    v.append(tip)
    f = [[k, (k + 1) % 4, 4 + (k + 1) % 4, 4 + k] for k in range(4)] + [[4 + k, 4 + (k + 1) % 4, 8] for k in range(4)] + [[0, 1, 2, 3]]
    part.solid(v, f, lambda i, c, n: (name, R.randint(lo, hi)))


def claw(part, x, gx):
    """chunky green nail lying on the front of the toe"""
    v, val = [], {}
    for g, y, r, t in ((gx + 9, 868, .030, .35), (gx - 3, 876, .052, .7), (gx - 8, 890, .050, 1.), (gx - 5, 904, .026, .8)):
        for k in range(6):
            a = 2 * math.pi * k / 6
            v.append(P(x, g, y) + V((math.cos(a) * r, math.sin(a) * r * .75, 0)))
            val[len(v) - 1] = t
    f = [[i * 6 + k, i * 6 + (k + 1) % 6, i * 6 + 6 + (k + 1) % 6, i * 6 + 6 + k] for i in range(3) for k in range(6)] + [list(range(6)), list(range(18, 24))]
    part.solid(v, f, ('glow', val))


def paw(part, claws, s, dx, xc):
    def sec(x, gx, t, b, w, n, p):
        return [P(s * (x + w * sq(2 * math.pi * (k + .5) / n, p)[1]), gx + dx, (t + b) / 2 - (b - t) / 2 * sq(2 * math.pi * (k + .5) / n, p)[0]) for k in range(n)]
    loft(part, [sec(xc, *r, 10, .6) for r in ((372, 846, 906, .36), (395, 834, 906, .385), (440, 832, 906, .38), (470, 842, 906, .34), (483, 862, 902, .27))], lit('body', 1, 3, .35))
    for j, x in enumerate((-.295, -.100, .100, .295)):
        f = 0 if j in (1, 2) else 9
        loft(part, [sec(xc + x, gx + f, t, b, w, 8, .72) for gx, t, b, w in
                    ((385, 838, 906, .088), (352, 840, 906, .098), (330, 853, 906, .096), (319, 874, 904, .070))], lit('body', 1, 3, .5))
        claw(claws, s * (xc + x), 322 + f + dx)


for s, side in ((1, 'Left'), (-1, 'Right')):
    up = Part('Front_%s_Leg' % side, 'Front_Legs', P(s * .68, 455, 560), 'Anim_Corpo')
    column(up, s, [(488, 420, 505, .45, .82), (545, 380, 532, .30, 1.03), (620, 357, 537, .24, 1.12), (695, 370, 532, .24, 1.11), (758, 384, 516, .31, 1.03), (775, 394, 505, .38, .96)],
           lit('body', 0, 3, .2))
    lo = Part('Front_%s_Lower_Leg' % side, 'Front_Legs', P(s * .67, 445, 752), up.name)
    column(lo, s, [(738, 396, 505, .38, .96), (764, 384, 512, .315, 1.025), (845, 384, 500, .325, 1.015), (872, 394, 490, .38, .96)], lit('body', 0, 3, .15))
    pw = Part('Front_%s_Paw' % side, 'Lion_Paws', P(s * .69, 440, 846), lo.name)
    cl = Part('Front_%s_Claws' % side, 'Lion_Claws', pw.origin, pw.name)
    paw(pw, cl, s, 0, .69)
    el = Part('Elbow_Fur_%s' % side, 'Lion_Mane', P(s * .7, 520, 690), up.name)
    for x, g, y, tg, ty, w, k in ((1.0, 505, 655, 566, 712, .10, 1), (.92, 505, 690, 552, 760, .11, 0), (.78, 500, 700, 545, 772, .11, 1)):
        shard(el, 'mane', P(s * x, g, y), P(s * (x + .02), tg, ty), w, (s, .2, .2), .06, 0, k)

    th = Part('Hind_%s_Leg' % side, 'Hind_Legs', P(s * .62, 860, 520), 'Anim_Corpo')
    column(th, s, [(425, 815, 895, .40, .78), (480, 772, 938, .28, 1.02), (560, 748, 956, .20, 1.13), (640, 750, 960, .20, 1.14), (705, 782, 964, .25, 1.09),
                   (755, 838, 967, .30, 1.0), (775, 860, 955, .38, .92)], lit('body', 0, 3, .2))
    sk = Part('Hind_%s_Lower_Leg' % side, 'Hind_Legs', P(s * .65, 905, 755), th.name)
    column(sk, s, [(738, 865, 955, .38, .92), (768, 850, 963, .315, .985), (848, 848, 950, .325, .975), (872, 858, 940, .38, .92)], lit('body', 0, 3, .15))
    pw = Part('Hind_%s_Paw' % side, 'Lion_Paws', P(s * .66, 895, 846), sk.name)
    cl = Part('Hind_%s_Claws' % side, 'Lion_Claws', pw.origin, pw.name)
    paw(pw, cl, s, 455, .66)
    for leg, gx, h0, h1, zig in ((lo, 444, 838, 772, 1), (sk, 902, 832, 785, 0)):
        bp = Part('Leg_Bands_%s' % leg.name.replace('_Lower_Leg', ''), 'Green_Leg_Markings', leg.origin, leg.name)
        c = P(s * (.67 if zig else .65), gx, 906)
        f = skin(leg, c, (0, 0, 1), (0, -1, 0), (906 - 805) * K, .30)
        bracelet(bp, f, .33, (906 - h0) * K, (906 - h1) * K, 10, .055, bool(zig))

# ================================================================ lion head
HEAD = Part('Lion_Head', 'Lion_Head', P(0, 300, 400), 'Main_Lion_Body')


def face_mesh(part, rows, col):
    """rows of half sections, centre line first; mirrored and closed at the back"""
    rr = [[P(*p) for p in r] + [P(-p[0], p[1], p[2]) for p in reversed(r[1:])] for r in rows]
    loft(part, rr, col)


F = [  # x, gx, gy
    [(0, 176, 206), (.16, 178, 206), (.32, 188, 210), (.46, 206, 218), (.54, 240, 224), (.54, 300, 224)],
    [(0, 134, 240), (.20, 134, 240), (.42, 144, 242), (.60, 170, 248), (.73, 215, 256), (.73, 300, 256)],
    [(0, 116, 276), (.20, 111, 272), (.45, 117, 270), (.66, 145, 276), (.83, 205, 290), (.83, 300, 290)],
    [(0, 106, 300), (.20, 107, 300), (.45, 126, 296), (.67, 156, 302), (.86, 208, 316), (.86, 300, 316)],
    [(0, 84, 352), (.17, 90, 354), (.31, 120, 362), (.62, 154, 366), (.90, 206, 366), (.90, 300, 366)],
    [(0, 48, 374), (.20, 56, 376), (.36, 96, 384), (.60, 146, 390), (.91, 200, 392), (.91, 300, 392)],
    [(0, 54, 410), (.24, 58, 412), (.41, 88, 414), (.58, 138, 414), (.86, 195, 418), (.86, 300, 418)],
    [(0, 64, 434), (.19, 66, 438), (.36, 92, 438), (.48, 138, 428), (.80, 192, 440), (.80, 300, 440)],
    [(0, 78, 437), (.17, 82, 441), (.32, 102, 441), (.45, 142, 431), (.72, 192, 458), (.72, 300, 458)]]


def face_col(i, c, n):
    r, k = divmod(i, 11)
    if i == 89:                                # roof of the mouth
        return 'mouth', 0
    if i == 88:
        return 'face', 1
    a = abs(c.x)
    if r == 7 and a < .40 and c.y < P(0, 150, 0).y:
        return 'dark', 1
    if r >= 5 and a < .42 and c.y < P(0, 112, 0).y:
        return 'muzzle', max(0, min(3, int(round(2 + .9 * n.z + R.uniform(-.12, .12)))))
    if a > .42 and c.y > P(0, 118, 0).y and r > 2:
        return 'face', 2 if r < 5 else 1       # calm cheeks
    return 'face', max(0, min(3, int(round(1.8 + 1.2 * n.z - .4 * (a > .6) + R.uniform(-.12, .12)))))


face_mesh(HEAD, F, face_col)
JAW = Part('Lion_Jaw', 'Lion_Head', P(0, 200, 440), 'Lion_Head')
J = [[(0, 108, 486), (.15, 110, 485), (.27, 118, 466), (.42, 146, 435), (.70, 194, 462), (.70, 300, 462)],
     [(0, 92, 482), (.17, 95, 481), (.31, 108, 462), (.47, 142, 431), (.79, 192, 446), (.79, 300, 446)],
     [(0, 88, 494), (.18, 91, 493), (.34, 105, 476), (.51, 141, 450), (.76, 190, 474), (.76, 300, 476)],
     [(0, 92, 516), (.18, 97, 514), (.32, 114, 504), (.42, 148, 490), (.56, 192, 504), (.56, 300, 506)],
     [(0, 112, 528), (.11, 115, 526), (.21, 130, 518), (.31, 158, 510), (.40, 195, 516), (.40, 300, 518)]]


def jaw_col(i, c, n):
    r, k = divmod(i, 11)
    a = abs(c.x)
    if i == 44:
        return 'mouth', 1
    if i == 45:
        return 'muzzle', 0
    if r == 0 and a < .45:
        return 'dark', 1
    front = c.y < P(0, 150, 0).y
    return 'muzzle' if front else 'face', max(0, min(3, int(round(1.8 + 1.1 * n.z + R.uniform(-.12, .12)))))


face_mesh(JAW, J, jaw_col)
for x, g, y, l in ((0, 104, 512, 24), (.13, 112, 508, 20), (-.13, 112, 508, 20), (.25, 130, 500, 18), (-.25, 130, 500, 18)):     # chin fur
    shard(JAW, 'muzzle', P(x, g, y), P(x * 1.06, g - 5, y + l + 5), .105, (x, -1, 0), .045, 1, 1)
MOUTH = Part('Lion_Mouth', 'Lion_Head', JAW.origin, 'Lion_Head')
hull(MOUTH, [P(x, g, y) for x in (-.36, .36) for g, y in ((142, 440), (230, 440), (150, 488), (230, 488))], ('mouth', 0))
TONGUE = Part('Lion_Tongue', 'Lion_Head', P(0, 200, 470), 'Lion_Jaw')
hull(TONGUE, [P(x * q, g, y) for x in (-.17, .17) for g, y, q in ((104, 484, .75), (110, 476, .7), (150, 466, 1), (200, 462, 1), (200, 486, 1))], ('mouth', 2))
TEETH = {}
for nm, par in (('Lion_Upper_Teeth', HEAD), ('Lion_Lower_Teeth', JAW)):
    TEETH[nm] = Part(nm, 'Lion_Head', par.origin, par.name)


def tooth(part, x, gx, gy, gy2, r):
    """small rounded fang"""
    v = []
    for t, q in ((0, 1), (.55, .85), (1, .32)):
        v += [P(x, gx, gy + (gy2 - gy) * t) + V((r * q * math.cos(a), r * q * math.sin(a), 0)) for a in (2 * math.pi * (k + .5) / 6 for k in range(6))]
    part.solid(v, [[i * 6 + k, i * 6 + (k + 1) % 6, i * 6 + 6 + (k + 1) % 6, i * 6 + 6 + k] for i in (0, 1) for k in range(6)] + [list(range(6)), list(range(12, 18))],
               lambda i, c, n: ('tooth', 3 if n.y < 0 else 2))


for s in (1, -1):
    tooth(TEETH['Lion_Upper_Teeth'], s * .235, 94, 436, 458, .042)
    tooth(TEETH['Lion_Lower_Teeth'], s * .175, 103, 486, 467, .036)


def disc(part, c, d, rx, ry, col, h=.02, up=V((0, 0, 1)), n=14):
    """flat round plate facing d, its front at c, h thick"""
    d = V(d).normalized()
    a = up.cross(d).normalized()
    b = d.cross(a)
    ring = [a * math.cos(q) * rx + b * math.sin(q) * ry for q in (2 * math.pi * (k + .5) / n for k in range(n))]
    v = [c + p - d * h for p in ring] + [c + p for p in ring]
    f = [[k, (k + 1) % n, n + (k + 1) % n, n + k] for k in range(n)] + [list(range(n)), [n + k for k in range(n)]]
    part.solid(v, f, lambda i, cc, nn: col)


def eye(part, c, d, r, side, white=1., depth=.10):
    """big friendly eye: dark rim, white on the outer side, brown iris, black pupil and two lights"""
    d = V(d).normalized()
    a = V((0, 0, 1)).cross(d).normalized()
    b = d.cross(a)
    o = a * side                               # towards the outer corner
    disc(part, c + b * r * .05, d, r * 1.13, r * 1.13, ('dark', 0), depth)
    disc(part, c + d * .008 + o * r * .03, d, r * 1.0, r * .98, ('white', 1), .02)
    i = c - o * r * .13 * white
    disc(part, i + d * .015, d, r * .87, r * .96, ('dark', 0), .02)
    disc(part, i + d * .021 - b * r * .03, d, r * .79, r * .88, ('iris', 2), .02)
    disc(part, i + d * .026 - b * r * .40, d, r * .50, r * .40, ('iris', 3), .02)
    disc(part, i + d * .031 + b * r * .12, d, r * .70, r * .74, ('dark', 0), .02)
    k = 1 if a.x > 0 or abs(a.x) < .3 else -1
    disc(part, i + d * .037 + b * r * .44 - a * k * r * .20, d, r * .24, r * .24, ('white', 3), .02, n=9)
    disc(part, i + d * .037 - b * r * .12 + a * k * r * .36, d, r * .09, r * .09, ('white', 2), .02, n=7)


NOSE = Part('Lion_Nose', 'Lion_Head', HEAD.origin, 'Lion_Head')
hull(NOSE, [P(x * s, g, y) for s in (1, -1) for x, g, y in
            ((0, 36, 370), (.14, 38, 368), (.245, 54, 373), (.225, 50, 383), (.10, 40, 400), (0, 40, 408), (0, 74, 366), (.20, 84, 372), (.06, 64, 408))],
     lambda i, c, n: ('dark', 3 if n.z > .4 else 2 if n.y < -.8 else 1))
zz = lambda gy: (906 - gy) * K
decal(NOSE, HEAD, [[(-.012, zz(437), 0), (.012, zz(437), 0), (.016, zz(404), 0), (-.016, zz(404), 0)]], (0, -1, 0), (1, 0, 0), ('dark', 1), .012)
EYES = Part('Lion_Eyes', 'Lion_Head', HEAD.origin, 'Lion_Head')
for s in (1, -1):
    eye(EYES, P(s * .475, 122, 330), V((s * .44, -.90, .05)), .212, s)

for s in (1, -1):                              # big round ears
    EARS = Part('Lion_Ear_%s' % ('Left' if s > 0 else 'Right'), 'Lion_Head', P(s * .84, 246, 262), 'Lion_Head')
    c = P(s * 1.03, 200, 232)
    fw = V((s * .36, -.93, .02)).normalized()
    u = V((s * .93, .36, .10)).normalized()
    u = (u - fw * u.dot(fw)).normalized()
    w = fw.cross(u)
    w = w if w.z > 0 else -w
    out, inn, back, mid = [], [], [], []
    for k in range(10):
        a = 2 * math.pi * (k + .5) / 10
        q = u * math.cos(a) * .25 + w * math.sin(a) * .31 + u * math.sin(a) * .05
        back.append(c + q * .70 - fw * .38)
        mid.append(c + q - fw * .07)
        out.append(c + q * .96 + fw * .05)
        inn.append(c + q * .70 + fw * .03)
    v = back + mid + out + inn + [c - w * .06 - fw * .04]
    f = [list(range(10))]
    for i in range(3):
        f += [[i * 10 + k, i * 10 + (k + 1) % 10, i * 10 + 10 + (k + 1) % 10, i * 10 + 10 + k] for k in range(10)]
    f += [[30 + k, 30 + (k + 1) % 10, 40] for k in range(10)]
    EARS.solid(v, f, lambda i, cc, n: ('ear', 1 if n.z > 0 else 2) if i >= 31 else ('face', max(0, min(3, int(round(1.7 + 1.1 * n.z + R.uniform(-.12, .12)))))))

# ================================================================ mane
CTRL = [  # s, half width, gy top, gy bottom, gx top, gx side, gx bottom
    (0.0, .84, 220, 500, 200, 226, 176), (0.3, 1.10, 138, 604, 196, 262, 178), (0.65, 1.27, 124, 700, 322, 340, 248), (1.0, 1.13, 200, 738, 462, 428, 330),
    (1.3, .78, 320, 660, 540, 505, 420)]


def env0(th, s):
    k = 0
    while k < len(CTRL) - 2 and s > CTRL[k + 1][0]:
        k += 1
    a, b = CTRL[k], CTRL[k + 1]
    t = max(0, (s - a[0]) / (b[0] - a[0]))
    w, zt, zb, gt, gs, gb = (a[i] + (b[i] - a[i]) * t for i in range(1, 7))
    r = math.radians(th)
    c, q = sq(r, .86)
    g = gs + (gt - gs) * max(0, c) + (gb - gs) * max(0, -c)
    return P(w * q, g, (zt + zb) / 2 - (zb - zt) / 2 * c)


def env(th, s, off=0.):
    p = env0(th, s)
    if not off:
        return p
    a = env0(th + 4, s) - env0(th - 4, s)
    b = env0(th, s + .05) - env0(th, max(0, s - .05))
    n = a.cross(b)
    n.normalize()
    if n.dot(p - P(0, 340, 430)) < 0:
        n = -n
    return p + n * off


MB = Part('Mane_Base', 'Lion_Mane', HEAD.origin, 'Lion_Head')
loft(MB, [[env(360 * k / 16, s, .02) for k in range(16)] for s in (.02, .3, .65, 1., 1.3)], lambda i, c, n: ('mane', 0 if n.y > 0 else 1))


def lock(part, th, s0, s1, w, l0, l1, thick, shade, lean=0.):
    """broad kite-shaped lock with a ridge, lying on the mane; th in degrees from the top"""
    v = []
    for t, q in ((0, .72), (.38, 1.08), (.72, .66), (1, 0)):
        s = s0 + (s1 - s0) * t
        a = th + lean * t
        off = l0 + (l1 - l0) * t ** 1.5
        speed = (env0(a + 3, s) - env0(a - 3, s)).length / 6
        if t == 1:
            v.append(env(a, s, off))
        else:
            d = w * q / max(speed, .006)
            for x, o in ((-1, -thick * .1), (0, thick * (1 if t else .5)), (1, -thick * .1), (0, -thick * .9)):
                v.append(env(a + d * x, s, off + o))
    f = [[i * 4 + k, i * 4 + (k + 1) % 4, i * 4 + 4 + (k + 1) % 4, i * 4 + 4 + k] for i in range(2) for k in range(4)]
    f += [[8 + k, 8 + (k + 1) % 4, 12] for k in range(4)] + [[0, 1, 2, 3]]

    def col(i, c, n):
        k = i % 4                              # one clean fold: the side turned up is lighter
        return 'mane', max(0, min(3, shade + (-1 if k > 1 else 1 if k == (0 if th <= 180 else 1) else 0)))
    part.solid(v, f, col)


M4, M3, M2, M1 = (Part('Mane_%s' % n, 'Lion_Mane', HEAD.origin, 'Lion_Head') for n in ('Rear', 'Back', 'Middle', 'Front'))
sym = lambda a: [(a, 1)] if a in (0, 180) else [(a, 1), (360 - a, -1)]
#            angle, start, end, half width, shade, lean
for part, l0, l1, thick, rows in (
        (M4, .02, .10, .13, ((14, .96, 1.42, .28, 1, 0), (42, .96, 1.42, .28, 1, 4), (70, .94, 1.30, .28, 0, 6), (98, .90, 1.16, .26, 0, 6))),
        (M3, .03, .17, .15, ((0, .62, 1.16, .31, 2, 0), (27, .62, 1.16, .30, 1, 4), (53, .62, 1.16, .30, 1, 8), (78, .60, 1.07, .30, 1, 12), (103, .60, 1.03, .29, 0, 10),
                             (128, .58, 1.02, .28, 0, 6), (153, .56, 1.02, .27, 0, 3), (180, .54, 1.10, .28, -1, 0))),
        (M2, .06, .22, .16, ((14, .27, .84, .30, 2, 4), (44, .34, .84, .30, 1, 6), (66, .27, .84, .29, 1, 10), (91, .27, .84, .29, 1, 12), (117, .26, .82, .28, 1, 8),
                             (143, .24, .80, .27, 1, 4), (166, .24, .78, .25, 0, 2), (180, .26, .72, .28, 1, 0))),
        (M1, .02, .19, .15, ((0, -.02, .50, .28, 2, 0), (27, -.01, .46, .28, 2, 2), (76, .02, .47, .26, 2, 12), (101, .0, .48, .27, 2, 10),
                             (125, .0, .48, .27, 2, 7), (152, .0, .47, .27, 2, 3), (180, .02, .50, .30, 2, 0)))):
    for a, s0, s1, w, sh, ln in rows:
        for b, m in sym(a):
            lock(part, b, s0, s1, w, l0, l1, thick, sh, ln * m)

# ================================================================ goat
AZ = math.radians(73)                          # the goat looks to the creature's left, a little forward
GF, GL = V((math.sin(AZ), -math.cos(AZ), 0)), V((math.cos(AZ), math.sin(AZ), 0))
GO = V((1.20, (655 - 560) * K, 0))


def G(u, l, z):
    return GO + GF * u + GL * l + V((0, 0, z))


NECK = Part('Goat_Neck', 'Goat', P(.52, 595, 400), 'Main_Lion_Body')
path = [(P(.42, 590, 455), .40, .42), (P(.52, 592, 400), .37, .40), (P(.73, 602, 335), .31, .35), (P(.97, 622, 280), .275, .31), (P(1.10, 640, 235), .26, .29), (P(1.15, 648, 195), .20, .22)]
rr = []
for (c, a, b), t in zip(path, (4, 18, 34, 34, 24, 10)):
    q = math.radians(t)
    e1 = V((math.cos(q), 0, -math.sin(q)))
    rr.append([c + e1 * a * math.cos(x) + V((0, 1, 0)) * b * math.sin(x) for x in (2 * math.pi * (k + .5) / 10 for k in range(10))])
loft(NECK, rr, lit('goat', 0, 2, -.1))
FUR = Part('Goat_Neck_Fur', 'Goat', NECK.origin, 'Goat_Neck')
for x, g, y0, tx, ty, w in ((.90, 556, 385, 1.00, 440, .12), (.90, 600, 392, 1.04, 474, .17), (.90, 645, 385, 1.00, 440, .12)):   # over the left shoulder
    shard(FUR, 'goat', P(x, g, y0), P(tx, g + 3, ty), w, (1, 0, .3), .08, 0, 1)
for g, w in ((560, .14), (605, .16), (650, .14)):                                                                                 # over the back
    shard(FUR, 'goat', P(.16, g, 378), P(-.10, g, 384), w, (-.2, 0, 1), .07, 0, 1)
for x, w in ((.30, .14), (.58, .15)):
    shard(FUR, 'goat', P(x, 655, 385), P(x + .03, 700, 392 + x * 12), w, (0, .3, 1), .07, 0, 1)
COLLAR = Part('Goat_Collar', 'Green_Neck_Markings', NECK.origin, 'Goat_Neck')
f = skin(NECK, P(.73, 602, 336), (.64, .16, .75), (0, -1, 0))
bracelet(COLLAR, f, .36, -.155, .155, 11, .055)

GH = Part('Goat_Head', 'Goat', G(-.06, 0, 3.75), 'Goat_Neck')
S = [((-.34, 4.02), (-.30, 3.62), .22), ((-.22, 4.22), (-.22, 3.46), .325), ((.00, 4.30), (-.04, 3.37), .385), ((.19, 4.20), (.12, 3.34), .385), ((.33, 3.98), (.26, 3.32), .315),
     ((.45, 3.73), (.40, 3.31), .235), ((.56, 3.66), (.53, 3.32), .215), ((.625, 3.57), (.605, 3.39), .15)]
rr = []
for (du, dz), (vu, vz), w in S:
    r = []
    for k in range(10):
        c, q = sq(2 * math.pi * k / 10, .80)
        r.append(G((du + vu) / 2 + (du - vu) / 2 * c, w * q * (1 if c > -.3 else .86), (dz + vz) / 2 + (dz - vz) / 2 * c))
    rr.append(r)
goat_lit = lit('goat', 0, 3, .55)
loft(GH, rr, lambda i, c, n: ('gmuz', max(0, min(3, int(round(1.7 + n.z + R.uniform(-.25, .25)))))) if i // 10 >= 5 or i == 71 else goat_lit(i, c, n))
GD = Part('Goat_Face_Details', 'Goat', GH.origin, 'Goat_Head')
o_l = GO.dot(GL)


def gline(pts, w):
    """dark line on the muzzle, drawn from the front"""
    out = []
    for a, b in zip(pts, pts[1:]):
        d = (V(b) - V(a)).normalized()
        n = V((-d.y, d.x)) * w / 2
        q = [V(a) - n - d * w * .2, V(b) - n + d * w * .2, V(b) + n + d * w * .2, V(a) + n - d * w * .2]
        out.append([(o_l + p.x, p.y, 0) for p in q])
    return out


decal(GD, GH, gline([(-.195, 3.475), (-.13, 3.430), (0, 3.420), (.13, 3.430), (.195, 3.475)], .020) + gline([(0, 3.420), (0, 3.52)], .018), GF, GL, ('dark', 1), .010, .05)
decal(GD, GH, [[(o_l + s * x, z, 0) for x, z in ((.03, 3.535), (.115, 3.585), (.125, 3.555), (.05, 3.515))][::s] for s in (1, -1)], GF, GL, ('dark', 2), .012, .05)
hull(GD, [G(u, l * s, z) for s in (1, -1) for u, l, z in ((.60, .02, 3.51), (.628, .085, 3.575), (.56, .10, 3.665), (.625, .02, 3.60), (.56, .02, 3.67))], ('gmuz', 0))
GEM = Part('Goat_Forehead_Gem', 'Green_Neck_Markings', GH.origin, 'Goat_Head')
gd = (GF + V((0, 0, .55))).normalized()
gm = G(.268, 0, 4.085)
gu = GL
gw = gu.cross(gd)
gw = gw if gw.z > 0 else -gw
v = [gm + gd * .065] + [gm + gu * x + gw * y - gd * .005 for x, y in ((0, .20), (.125, .03), (0, -.20), (-.125, .03))] + [gm - gd * .12]
GEM.solid(v, [[0, 1, 2], [0, 2, 3], [0, 3, 4], [0, 4, 1], [5, 1, 2], [5, 2, 3], [5, 3, 4], [5, 4, 1]], ('glow', {0: 1, 1: .75, 2: .45, 3: .6, 4: .5, 5: .3}))
GE = Part('Goat_Eyes', 'Goat', GH.origin, 'Goat_Head')
EAR = Part('Goat_Ears', 'Goat', GH.origin, 'Goat_Head')
for s in (1, -1):
    eye(GE, G(.215, .345 * s, 3.88), (GL * s * .66 + GF * .74 + V((0, 0, .08))), .128, s, .5, .13)
    r0 = G(-.08, .28 * s, 4.08)                # ears: folded leaves
    e1 = (GL * s + V((0, 0, .22)) - GF * .10).normalized()
    fwd = (GF * .92 + V((0, 0, .15))).normalized()
    fwd = (fwd - e1 * fwd.dot(e1)).normalized()
    e2 = e1.cross(fwd)
    e2 = e2 if e2.z > 0 else -e2
    v = []
    for t, w in ((0, .07), (.17, .145), (.33, .125)):
        c = r0 + e1 * t
        v += [c + e2 * w, c - fwd * (.04 + w * .3), c - e2 * w, c - e2 * w * .70 + fwd * .025, c - fwd * .015 * (t > 0), c + e2 * w * .70 + fwd * .025]
    v.append(r0 + e1 * .56 + e2 * .06)
    f = [[i * 6 + k, i * 6 + (k + 1) % 6, i * 6 + 6 + (k + 1) % 6, i * 6 + 6 + k] for i in (0, 1) for k in range(6)]
    f += [[12 + k, 12 + (k + 1) % 6, 18] for k in range(6)] + [list(range(6))]
    EAR.solid(v, f, lambda i, c, n: ('goat', 0) if i < 18 and i % 6 in (3, 4) else ('goat', 2 if n.z > 0 else 1))
    # horns: dark segments split by glowing rings, dark tip
    horn = Part('Goat_Horn_%s' % ('Left' if s > 0 else 'Right'), 'Goat', G(-.02, .16 * s, 4.22), 'Goat_Head')
    pts = smooth([G(.01, .155 * s, 4.16), G(-.02, .195 * s, 4.42), G(-.12, .26 * s, 4.62), G(-.30, .35 * s, 4.735), G(-.52, .44 * s, 4.735), G(-.76, .52 * s, 4.63)], 8)
    L = [0]
    for a, b in zip(pts, pts[1:]):
        L.append(L[-1] + (b - a).length)

    def at(x):
        x = max(0, min(L[-1], x * L[-1]))
        i = max(0, min(len(L) - 2, int(np.searchsorted(L, x)) - 1))
        return pts[i].lerp(pts[i + 1], (x - L[i]) / (L[i + 1] - L[i]))
    rows = [(0, 1, 0)]                         # position, radius factor, gradient value
    for a in (.16, .30, .43, .55, .66):
        rows += [(a - .022, 1, 0), (a - .007, 1.05, 1), (a + .007, 1.05, 1), (a + .022, 1, 0)]
    rows += [(.82, 1, 0)]
    v, val = [], {}
    for x, q, g in rows:
        t = (at(x + .01) - at(x - .01)).normalized()
        a = (GL - t * GL.dot(t)).normalized()
        b = t.cross(a)
        rad = (.138 * (1 - x) ** .55 + .006) * q
        for k in range(8):
            an = 2 * math.pi * k / 8
            v.append(at(x) + (a * math.cos(an) + b * math.sin(an)) * rad)
            val[len(v) - 1] = g
    v.append(at(1))
    n = len(rows)
    val[n * 8] = 0
    f = [[i * 8 + k, i * 8 + (k + 1) % 8, i * 8 + 8 + (k + 1) % 8, i * 8 + 8 + k] for i in range(n - 1) for k in range(8)]
    f += [[(n - 1) * 8 + k, (n - 1) * 8 + (k + 1) % 8, n * 8] for k in range(8)] + [list(range(8))]

    def horn_col(i, c, nn):
        r = i // 8
        if r >= n - 1 or (rows[r][2] == 0 and rows[r + 1][2] == 0):
            return 'horn', max(0, min(3, int(round(1.6 + 1.2 * nn.z))))
        return 'horn_g', val
    horn.solid(v, f, horn_col)
BEARD = Part('Goat_Beard', 'Goat', G(.34, 0, 3.36), 'Goat_Head')
for l, u, z, w in ((0, .36, 2.95, .10), (.08, .32, 3.06, .07), (-.08, .32, 3.06, .07), (0, .27, 3.08, .08)):
    shard(BEARD, 'goat', G(u, l * .8, 3.36), G(u - .01, l, z), w, GF, .065, 0, 1)

# ================================================================ crystals along the back
SPK = Part('Back_Spikes', 'Green_Body_Markings', P(0, 820, 385), 'Main_Lion_Body')
for g0, g1, tg, ty, w in ((698, 738, 738, 334, .09), (742, 815, 846, 292, .14), (812, 878, 910, 346, .12), (878, 928, 952, 392, .10)):
    top = lambda g: float(np.interp(g, (660, 750, 830, 895, 938), (380, 378, 384, 408, 455)))
    a, b, m = P(0, g0, top(g0) + 10), P(0, g1, top(g1) + 10), P(0, (g0 * .45 + g1 * .55), top((g0 + g1) / 2) + 8)
    h = P(0, tg, ty)
    q = m.lerp(h, .45)
    v = [a, m + V((w, 0, 0)), b, m - V((w, 0, 0)), a.lerp(h, .50) + V((0, -.02, .02)), q + V((w * .62, 0, 0)), b.lerp(h, .45), q - V((w * .62, 0, 0)), h]
    f = [[k, (k + 1) % 4, 4 + (k + 1) % 4, 4 + k] for k in range(4)] + [[4 + k, 4 + (k + 1) % 4, 8] for k in range(4)] + [[0, 1, 2, 3]]
    SPK.solid(v, f, lambda i, c, n, val={0: .3, 1: .38, 2: .28, 3: .38, 4: .8, 5: .62, 6: .55, 7: .62, 8: 1}: ('glow', {k: x * (1 if n.y < 0 else .72) for k, x in val.items()}))

# ================================================================ serpent tail
TP = smooth([P(0, 895, 432), P(0, 945, 446), P(0, 988, 500), P(0, 1012, 580), P(.05, 1042, 658), P(.24, 1088, 704), P(.54, 1136, 712), P(.80, 1172, 694), P(.95, 1196, 680)], 8)
TL = [0]
for a, b in zip(TP, TP[1:]):
    TL.append(TL[-1] + (b - a).length)
TU = []                                        # dorsal direction carried along the tail without twisting
u = V((0, .5, 1))
for i in range(len(TP)):
    t = (TP[min(i + 1, len(TP) - 1)] - TP[max(i - 1, 0)]).normalized()
    u = (u - t * u.dot(t)).normalized()
    TU.append((t, u.copy()))


def tail_pt(x, a, grow=1.):
    """x 0..1 along the tail, a = angle from the dorsal ridge"""
    d = max(0, min(TL[-1], x * TL[-1]))
    i = max(0, min(len(TL) - 2, int(np.searchsorted(TL, d)) - 1))
    k = (d - TL[i]) / (TL[i + 1] - TL[i])
    c = TP[i].lerp(TP[i + 1], k)
    t, u = TU[i][0].lerp(TU[i + 1][0], k).normalized(), TU[i][1].lerp(TU[i + 1][1], k)
    u = (u - t * u.dot(t)).normalized()
    q = max(0, (x - .55) / .45)                # near the head the back of the snake turns up
    up = V((0, 0, 1)) - t * t.z
    u = u.lerp(up.normalized(), q * q * (3 - 2 * q)).normalized()
    r = float(np.interp(x, (0, .12, .5, .8, 1), (.235, .225, .195, .165, .150))) * grow
    return c + (u * math.cos(a) + t.cross(u) * math.sin(a)) * r


N = 12
tail_parent = 'Main_Lion_Body'
for ci in range(N):                            # one joint per ring: the snake can bend without opening gaps
    T = Part('Serpent_Tail_%02d' % (ci + 1), 'Serpent_Tail', tail_pt(ci / N, 0, 0), tail_parent)
    tail_parent = T.name
    rows = [(0, 1, 0)] if ci == 0 else [(ci / N - .024, .62, 0), (ci / N - .012, .92, 0), (ci / N + .004, .985, 0)]
    x = (ci + 1) / N
    rows += [(1., .95, 0)] if ci == N - 1 else [(x - .013, 1, 0), (x - .0045, 1.035, 1), (x + .0045, 1.035, 1), (x + .013, 1, 0)]
    v, val = [], {}
    for x, q, g in rows:
        for k in range(8):
            a = 2 * math.pi * k / 8
            v.append(tail_pt(x - .022 * math.cos(a) * (0 if x in (0, 1.) else 1), a, q))
            val[len(v) - 1] = .22 + .78 * g
    n = len(rows)
    f = [[i * 8 + k, i * 8 + (k + 1) % 8, i * 8 + 8 + (k + 1) % 8, i * 8 + 8 + k] for i in range(n - 1) for k in range(8)]
    f += [list(range(8)), [(n - 1) * 8 + k for k in range(8)]]

    def tail_col(i, c, nn):
        r, k = divmod(i, 8)
        if i >= (n - 1) * 8:
            return 'snake', 0
        if rows[r][2] or rows[r + 1][2]:
            return 'glow', val
        if k in (3, 4):
            return 'sbelly', 1
        return 'snake', 2 if k in (0, 7) else 1 if k in (1, 6) else 0
    T.solid(v, f, tail_col)
    if ci < N - 1:                             # glowing scale on the back of each ring
        m = (ci + .5) / N - .016
        SC = Part('Serpent_Scale_%02d' % (ci + 1), 'Green_Tail_Markings', T.origin, T.name)
        h = .024 if ci else .018
        v = [tail_pt(m, 0, 1.10), tail_pt(m - h, 0, .97), tail_pt(m, .42, .97), tail_pt(m + h, 0, .97), tail_pt(m, -.42, .97), tail_pt(m, 0, .7)]
        SC.solid(v, [[0, 1, 2], [0, 2, 3], [0, 3, 4], [0, 4, 1], [5, 1, 2], [5, 2, 3], [5, 3, 4], [5, 4, 1]], ('glow', {0: 1, 1: .55, 2: .5, 3: .55, 4: .5, 5: .3}))

SD = V((.72, .69, .02)).normalized()
SL = V((0, 0, 1)).cross(SD).normalized()
SU = SD.cross(SL)
SO = TP[-1] - SD * .08
SH = Part('Snake_Head', 'Snake_Head', SO, tail_parent)
SJ = Part('Snake_Jaw', 'Snake_Head', SO + SD * .20 - SU * .05, 'Snake_Head')      # opens in the bite
H = [(-.03, .145, .145, -.135), (.14, .215, .195, -.15), (.31, .270, .235, -.155), (.50, .245, .235, -.15), (.68, .180, .175, -.135), (.84, .130, .115, -.115), (.92, .080, .060, -.085)]
for kind in ('up', 'low'):
    rr = []
    for t, w, top, bot in H:
        prof = [(0, top), (.55, top * .86), (1, .02), (.93, -.045), (-.93, -.045), (-1, .02), (-.55, top * .86)] if kind == 'up' else \
               [(.90, -.04), (.90, -.07), (.5, bot), (-.5, bot), (-.90, -.07), (-.90, -.04)]
        rr.append([SO + SD * (t if kind == 'up' else t * .955) + SL * l * w + SU * z for l, z in prof])
    if kind == 'up':
        skin_col = lit('snake', 0, 3, .4)
        loft(SH, rr, lambda i, c, n: ('mouth', 2) if i < 42 and i % 7 == 3 else skin_col(i, c, n))
    else:
        loft(SJ, rr, lambda i, c, n: ('mouth', 2) if i < 36 and i % 6 == 5 else ('sbelly', 2 if n.z > -.6 else 1))
for s in (1, -1):                              # two fangs, hidden while the mouth is closed
    b = SO + SD * .80 + SL * s * .072 - SU * .04
    v = [b + SD * x + SL * y for x, y in ((.026, 0), (0, .022), (-.026, 0), (0, -.022))] + [b - SU * .085 - SD * .012]
    SH.solid(v, [[0, 1, 4], [1, 2, 4], [2, 3, 4], [3, 0, 4], [0, 1, 2, 3]], ('tooth', 3))
SE = Part('Snake_Eyes', 'Snake_Head', SO, 'Snake_Head')
for s in (1, -1):
    d = (SL * s + SU * .30 + SD * .25).normalized()
    c = SO + SD * .53 + SL * s * .222 + SU * .105
    b = SU
    disc(SE, c, d, .080, .080, ('dark', 0), .07, SU, 12)
    disc(SE, c + d * .007, d, .062, .062, ('amber', 2), .02, SU, 12)
    disc(SE, c + d * .013, d, .026, .056, ('dark', 0), .02, SU, 8)
    disc(SE, c + d * .018 + SU * .026 + SD * .016, d, .013, .013, ('white', 3), .02, SU, 6)
    decal(SE, SH, fan(circle((SO + SD * .82).dot(SD), 0, .018, .014, 6)), SU, SD, ('dark', 0), .006)
    decal(SE, SH, fan(circle((SO + SD * .86).dot(SD), SO.z + .05, .018, .013, 6)), SL * s + SD * .3, SD, ('dark', 0), .008, .05)

# ================================================================ eyelids: two rigid pieces per creature, half and fully closed.
# They stay hidden (scale 0) and the animations show one or the other.
def eyelids(name, group, origin, parent, eyes, skin, ahead):
    for state in ('Half', 'Closed'):
        part = Part('%s_Lids_%s' % (name, state), group, origin, parent)
        for c, d, r, up in eyes:
            d = V(d).normalized()
            a = up.cross(d).normalized()
            b = d.cross(a)
            at = lambda x, y, h: c + a * x * r + b * y * r + d * h

            def slab(pts, h0, h1, col):
                n = len(pts)
                part.solid([at(x, y, h) for h in (h0, h1) for x, y in pts],
                           [[k, (k + 1) % n, n + (k + 1) % n, n + k] for k in range(n)] + [list(range(n)), [n + k for k in range(n)]], col)
            R1, low = 1.07, (.02 if state == 'Half' else -1.07)
            x0 = math.sqrt(max(0, R1 * R1 - low * low))
            a0 = math.atan2(low, x0) if state == 'Half' else -math.pi / 2
            arc = [(R1 * math.cos(q), R1 * math.sin(q)) for q in (a0 + (math.pi - 2 * a0) * k / 14 for k in range(15))]
            slab(arc if state == 'Half' else arc[:-1], -.01, ahead, (skin, 2))
            xs = [-1.02 + 2.04 * k / 8 for k in range(9)]
            if state == 'Half':                    # dark lashes on the edge
                curve = [(x, .03) for x in xs]
            else:                                  # a closed, smiling eye
                curve = [(x * .86, -.42 + .36 * x * x) for x in xs]
            for p, q in zip(curve, curve[1:]):
                w = .075
                slab([(p[0], p[1] - w), (q[0], q[1] - w), (q[0], q[1] + w), (p[0], p[1] + w)], ahead - .01, ahead + .010, ('dark', 0))


UP = V((0, 0, 1))
eyelids('Lion', 'Lion_Head', HEAD.origin, 'Lion_Head', [(P(s * .475, 122, 330), V((s * .44, -.90, .05)), .212, UP) for s in (1, -1)], 'face', .046)
eyelids('Goat', 'Goat', GH.origin, 'Goat_Head', [(G(.215, .345 * s, 3.88), GL * s * .66 + GF * .74 + V((0, 0, .08)), .128, UP) for s in (1, -1)], 'goat', .046)
eyelids('Snake', 'Snake_Head', SO, 'Snake_Head', [(SO + SD * .53 + SL * s * .222 + SU * .105, SL * s + SU * .30 + SD * .25, .080, SU) for s in (1, -1)], 'snake', .036)

# ================================================================ emerald runes
FLANK = [[(518, 460, 2), (566, 498, 13), (642, 500, 15), (664, 556, 15), (626, 642, 0)],
         [(600, 580, 8), (566, 580, 10), (568, 540, 11), (614, 542, 13), (618, 594, 14), (570, 648, 0)],
         [(672, 472, 0), (712, 522, 14), (694, 570, 0)],
         [(774, 402, 0), (716, 408, 10), (694, 440, 11), (736, 448, 11), (756, 424, 8)],
         [(800, 416, 4), (846, 432, 14), (906, 456, 0)], [(852, 434, 10), (800, 452, 12), (764, 502, 0)]]
THIGH = [[(862, 480, 0), (796, 550, 15), (838, 624, 0)], [(840, 558, 9), (872, 530, 13), (884, 582, 16), (828, 664, 0)], [(888, 486, 0), (904, 508, 10), (920, 544, 0)],
         [(762, 614, 0), (796, 640, 13), (803, 692, 0)], [(924, 598, 0), (900, 640, 10), (866, 660, 11), (878, 706, 11), (896, 674, 0)]]
RUNES = {
    'Main_Lion_Body': FLANK,
    'Front_%s_Leg': [[(506, 572, 3), (452, 534, 14), (402, 606, 15), (464, 666, 15), (500, 616, 13), (458, 590, 12), (440, 616, 9), (460, 632, 7)],
                     [(468, 660, 10), (446, 694, 13), (462, 732, 12), (486, 704, 0)]],
    'Hind_%s_Leg': FLANK[4:] + THIGH,
}
for tgt, strokes in RUNES.items():
    for s, side in ((1, 'Left'), (-1, 'Right')):
        t = PARTS[tgt % side if '%s' in tgt else tgt]
        rp = Part('Runes_%s' % (t.name if '%s' in tgt else 'Flank_' + side), 'Green_Body_Markings', t.origin, t.name)
        for i, st in enumerate(strokes):
            decal(rp, t, stroke([((g - 560) * K, (906 - y) * K, w * K) for g, y, w in st], .05), (s, 0, 0), (0, 1, 0), halo_of, .010 + .003 * (i % 4), .08)
        if tgt == 'Hind_%s_Leg':               # seen from behind
            for i, st in enumerate(([(.70, 2.36, 0), (.745, 2.15, .05), (.72, 2.0, 0)], [(.72, 1.72, 0), (.82, 1.52, .05), (.92, 1.36, 0)], [(.80, 1.34, 0), (.86, 1.20, .045), (.93, 1.12, 0)])):
                decal(rp, t, stroke([(s * x, z, w) for x, z, w in st], .045), (0, 1, 0), (1, 0, 0), halo_of, .012, .1)
        if tgt == 'Main_Lion_Body':
            decal(rp, t, stroke([(s * .52, 2.80, .02), (s * .36, 2.74, .05), (s * .40, 2.62, .055), (s * .54, 2.42, 0)], .045), (0, .8, .6), (1, 0, 0), halo_of, .012, .1)


# ================================================================ objects
def uv_of(c, n):
    if isinstance(c[1], (list, tuple)):
        name = 'horn' if c[0] == 'horn_g' else c[0]
        y = (128 + list(GRAD).index(name) * 8 + 4) / SIZE
        return [((8 + max(0, min(1, t)) * (SIZE - 16)) / SIZE, y + (.004 if k % 2 else -.004)) for k, t in enumerate(c[1])], GRAD[name][0]
    r, q = divmod(KEYS.index(c[0]), COLORS_PER_ROW)
    x, y = ((q * 4 + c[1]) * CELL + 8) / SIZE, (r * CELL + 8) / SIZE
    return [(x + .012 * math.cos(6.283 * k / n), y + .012 * math.sin(6.283 * k / n)) for k in range(n)], MATERIAL[c[0]]


def build():
    clean()
    make_materials()
    root_col = bpy.data.collections.new(NAME)
    bpy.context.scene.collection.children.link(root_col)
    model = bpy.data.collections.new(NAME + '_Model')
    root_col.children.link(model)
    root = bpy.data.objects.new(NAME + '_Root', None)
    root.empty_display_size = .5
    model.objects.link(root)
    groups, objs, tris = {}, {}, {}
    body = objs['Anim_Corpo'] = bpy.data.objects.new('Anim_Corpo', None)      # moves the whole creature
    body.empty_display_size, body.parent, body.location = .3, root, BODY.origin
    model.objects.link(body)
    at = {p.name: p.origin for p in PARTS.values()}
    at['Anim_Corpo'] = BODY.origin
    for p in PARTS.values():
        me = bpy.data.meshes.new('CH_' + p.name)
        me.from_pydata([v - p.origin for v in p.v], [], p.f)
        uv = me.uv_layers.new(name='UVMap')
        mats = {}
        for poly, c in zip(me.polygons, p.c):
            pts, m = uv_of(c, poly.loop_total)
            if m not in mats:
                mats[m] = len(mats)
                me.materials.append(bpy.data.materials[m])
            poly.material_index = mats[m]
            poly.use_smooth = False
            for li, q in zip(poly.loop_indices, pts):
                uv.data[li].uv = q
        bm = bmesh.new()
        bm.from_mesh(me)
        bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4])
        bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=5e-5)
        bmesh.ops.dissolve_degenerate(bm, dist=2e-5, edges=bm.edges[:])
        bm.to_mesh(me)
        bm.free()
        o = objs[p.name] = bpy.data.objects.new(p.name, me)
        if '_Lids_' in p.name:
            o.scale = (0, 0, 0)
        if p.group not in groups:
            groups[p.group] = bpy.data.collections.new(p.group)
            model.children.link(groups[p.group])
        groups[p.group].objects.link(o)
        tris[p.name] = sum(len(f.vertices) - 2 for f in me.polygons)
    for p in PARTS.values():
        o = objs[p.name]
        o.parent = objs[p.parent] if p.parent else root
        o.location = p.origin - (at[p.parent] if p.parent else V())
    bpy.context.view_layer.update()
    pts = [v for p in PARTS.values() for v in p.v]
    return {'tris': sum(tris.values()), 'parts': len(objs), 'top': sorted(tris.items(), key=lambda t: -t[1])[:8],
            'min': [round(min(p[i] for p in pts), 3) for i in range(3)], 'max': [round(max(p[i] for p in pts), 3) for i in range(3)]}


result = build()
