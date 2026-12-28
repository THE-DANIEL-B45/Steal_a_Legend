"""Builds the Mythical Chimera. 1 unit = 1 stud, faces -Y, character's left = +X.
Running it again replaces only the Mythical_Chimera collection.
Side measures (gx, gy) are pixels of the SIDE view of the reference enlarged 4x: gx grows from nose to tail, gy goes down."""
import bpy, bmesh, math, os, random
import numpy as np
from mathutils import Vector as V

OUT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\Mythical_Chimera"
NAME = "Mythical_Chimera"
K = 4.8 / 1232
R = random.Random(11)


def P(x, gx, gy):
    return V((x, (gx - 800) * K, (1305 - gy) * K))


# ---------------------------------------------------------------- palette
PAL = {  # 4 shades each: 0 dark .. 3 light
    'body':   ('9a5f26', 'b1732f', 'c2843a', 'd1974a'),
    'belly':  ('86674a', '977857', 'a68763', 'b39470'),
    'face':   ('b98238', 'cc9747', 'dcaa58', 'e8bc6e'),
    'muzzle': ('c9a670', 'd8b984', 'e4c998', 'eed7ac'),
    'paw':    ('a8702f', 'bd863d', 'ce994c', 'dbab5f'),
    'dark':   ('1a0f0d', '24150f', '341f18', '452a20'),
    'mouth':  ('3a1210', '4d1a17', '67261f', '7d3329'),
    'tooth':  ('d8c6a4', 'e8dabd', 'f4ead2', 'fff8e8'),
    'mane':   ('3f1b17', '5a2820', '75382a', '8d4835'),
    'ear':    ('5e3520', '774629', '8f5834', 'a86c40'),
    'goat':   ('54301f', '6b3f2b', '804f38', '946046'),
    'gmuz':   ('9c735c', 'b38a72', 'c49d86', 'd2ae98'),
    'horn':   ('2c2420', '392e28', '473a31', '55473c'),
    'snake':  ('1d4a31', '27603f', '32764d', '40895b'),
    'sbelly': ('2f9c62', '41b374', '5cc78a', '7ad8a0'),
    'amber':  ('b86a12', 'dc8c1e', 'f3ab34', 'ffd070'),
    'white':  ('e6dcc4', 'f1e9d6', 'fbf6ea', 'ffffff'),
}
MATERIAL = {'body': 'MC_Lion_Body', 'belly': 'MC_Lion_Body', 'face': 'MC_Lion_Face', 'muzzle': 'MC_Lion_Face', 'paw': 'MC_Paws',
            'dark': 'MC_Dark_Details', 'mouth': 'MC_Dark_Details', 'tooth': 'MC_Teeth', 'white': 'MC_Teeth', 'mane': 'MC_Lion_Mane',
            'ear': 'MC_Lion_Face', 'goat': 'MC_Goat', 'gmuz': 'MC_Goat', 'horn': 'MC_Goat_Horns', 'snake': 'MC_Serpent',
            'sbelly': 'MC_Serpent', 'amber': 'MC_Eyes'}
KEYS = list(PAL)
# gradient strips: (material, colour stops, emission from 0 to 1 along the strip)
GLOW = ('12704b', '1fc083', '35f2a8', '8effd2')
RUNE = ('4fd96f', '86ff9d', 'd9ffd0')
GRAD = {}
for i in range(4):
    GRAD['mane%d' % i] = ('MC_Lion_Mane', [(0, PAL['mane'][i]), (.30, '2c4a37'), (.55, '1c9a6a'), (.8, '2fdc9a'), (1, '84fcca')], (.22, .85))
for k in ('body', 'paw'):
    for i in range(4):
        GRAD['%s%d' % (k, i)] = ('MC_Emerald_Runes', [(0, PAL[k][i]), (.35, 'bdb552'), (.60, '7fe07c'), (.78, RUNE[1]), (1, RUNE[2])], (.30, .75))
GRAD['glow'] = ('MC_Emerald_Glow', [(0, GLOW[0]), (.4, GLOW[1]), (.75, GLOW[2]), (1, GLOW[3])], (-.25, .8))
GRAD['horn'] = ('MC_Emerald_Glow', [(0, PAL['horn'][1]), (.35, '1f6b4c'), (.65, '2fdc9b'), (1, 'b6ffdc')], (.2, .8))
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
            if b.name.startswith('MC_') or (b.users == 0 and blocks == bpy.data.meshes):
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
        im = bpy.data.images.new('MC_' + n, SIZE, SIZE)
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
                    s = c[1] + (R.choice((0, 0, 1, -1)) if len(tris) == 2 and j else 0)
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
        s = 1.55 + 1.3 * n.z + bias + R.uniform(-.55, .55)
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
    return '%s%d' % (c[0] if c[0] in ('body', 'paw') else 'body', c[1] if not isinstance(c[1], list) else 1)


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


# ================================================================ lion body
BODY = Part('Lion_Body', 'Main_Body', P(0, 860, 700), 'Anim_Corpo')      # breathes apart from the legs, so the paws stay still
rows = [(455, 690, 860, .34), (490, 600, 930, .60), (560, 530, 952, .76), (660, 497, 950, .82), (780, 503, 946, .82), (900, 513, 918, .79),
        (1010, 512, 878, .75), (1110, 498, 856, .76), (1210, 520, 850, .74), (1285, 568, 840, .60), (1322, 640, 800, .36)]
rings = []
for i, (gx, t, b, w) in enumerate(rows):
    ring = []
    for k in range(12):
        c, s = sq(2 * math.pi * (k + .5 * (i % 2)) / 12, .82)
        ring.append(P(w * s, gx + (R.uniform(-16, 16) if 0 < i < 10 else 0), (t + b) / 2 - (b - t) / 2 * c))
    for k in range(12):                        # both sides alike
        m = (12 - k - i % 2) % 12
        if k <= m:
            ring[m] = V((-ring[k].x if m != k else 0, ring[k].y, ring[k].z))
    rings.append(ring)
body_lit = lit('body', bias=.3)
facets(BODY, rings, lambda i, c, n: ('belly', R.randint(1, 3)) if n.z < -.55 else body_lit(i, c, n))


def column(part, s, rows, col, n=9, p=.80):
    """rows: gy, gx front, gx back, inner x, outer x"""
    rr = []
    for i, (gy, g0, g1, x0, x1) in enumerate(rows):
        r = []
        for k in range(n):
            c, q = sq(2 * math.pi * (k + .5 * (i % 2)) / n, p)
            r.append(P(s * ((x0 + x1) / 2 + (x1 - x0) / 2 * q), (g0 + g1) / 2 - (g1 - g0) / 2 * c,
                       gy + (12 * math.sin(k * 2.4 + i * 1.7) if 0 < i < len(rows) - 1 else 0)))
        rr.append(r)
    facets(part, rr, col)


def claw(part, base, tip, r, d=V((0, -1, 0))):
    """curved talon with a bright tip"""
    base, tip = V(base), V(tip)
    mid = base.lerp(tip, .5) + V((0, 0, r * .55)) + d * r * .5
    v, val = [], {}
    for j, (c, q, t) in enumerate(((base - d * .05, 1., .1), (base + d * .01, 1.05, .5), (mid, .72, .85))):
        for k in range(5):
            a = 2 * math.pi * (k + .25) / 5
            v.append(c + V((math.cos(a) * r * q, 0, math.sin(a) * r * q * 1.1)))
            val[len(v) - 1] = t
    v.append(tip)
    val[15] = 1.
    f = [[i * 5 + k, i * 5 + (k + 1) % 5, i * 5 + 5 + (k + 1) % 5, i * 5 + 5 + k] for i in (0, 1) for k in range(5)]
    f += [[10 + k, 10 + (k + 1) % 5, 15] for k in range(5)] + [[0, 1, 2, 3, 4]]
    part.solid(v, f, ('glow', val))


def paw(part, claws, s, dx, xc, front_top=1214):
    rr = []
    for gx, t, b, w in ((498, 1226, 1305, .27), (530, front_top, 1305, .315), (580, front_top - 4, 1305, .31), (606, 1222, 1303, .27), (616, 1245, 1296, .22)):
        rr.append([P(s * (xc + w * sq(2 * math.pi * (k + .5) / 10, .55)[1]), gx + dx, (t + b) / 2 - (b - t) / 2 * sq(2 * math.pi * (k + .5) / 10, .55)[0])
                   for k in range(10)])
    loft(part, rr, lit('paw', bias=.2))
    for j, x in enumerate((-.255, -.086, .086, .255)):
        f = -9 if j in (1, 2) else (4 if j == 3 else 0)
        rr = []
        for gx, t, b, w in ((525, 1222, 1305, .078), (488, 1220, 1305, .088), (462, 1230, 1305, .09), (446, 1252, 1303, .078), (438, 1276, 1299, .05)):
            rr.append([P(s * (xc + x * (1 if gx < 500 else .92) + w * sq(2 * math.pi * (k + .5) / 8, .7)[1]), gx + dx + f,
                         (t + b) / 2 - (b - t) / 2 * sq(2 * math.pi * (k + .5) / 8, .7)[0]) for k in range(8)])
        loft(part, rr, lit('paw', 1, 3, .5))
        claw(claws, P(s * (xc + x), 447 + dx + f, 1268), P(s * (xc + x), 420 + dx + f, 1303), .05)


def tuft(part, root, tip, w, nrm, shade=1, th=.05):
    """free lock of fur: a rhombus section that narrows to a glowing tip"""
    root, tip, nrm = V(root), V(tip), V(nrm).normalized()
    d = (tip - root)
    s = d.normalized().cross(nrm).normalized()
    v, val = [], {}
    for t, q, g in ((0, .6, 0), (.4, 1, .05), (.72, .62, .55)):
        c = root + d * t + nrm * th * math.sin(t * 2.6) * .6
        for off, e in ((s * w * q, .15), (nrm * th * q, 0), (-s * w * q, .15), (-nrm * th * q, 0)):
            v.append(c + off)
            val[len(v) - 1] = g + (e if g else 0)
    v.append(tip)
    val[12] = 1.
    f = [[i * 4 + k, i * 4 + (k + 1) % 4, i * 4 + 4 + (k + 1) % 4, i * 4 + 4 + k] for i in (0, 1) for k in range(4)]
    f += [[8 + k, 8 + (k + 1) % 4, 12] for k in range(4)] + [[0, 1, 2, 3]]
    part.solid(v, f, ('mane%d' % shade, val))


for s, side in ((1, 'Left'), (-1, 'Right')):
    up = Part('Front_%s_Upper_Leg' % side, 'Front_Legs', P(s * .6, 590, 720), 'Anim_Corpo')
    column(up, s, [(556, 565, 650, .30, .70), (640, 520, 690, .22, .90), (730, 478, 704, .18, 1.0), (805, 456, 700, .16, 1.03),
                   (865, 482, 694, .18, .99), (925, 522, 686, .24, .92), (960, 532, 676, .30, .86)], lit('body', bias=.2))
    lo = Part('Front_%s_Lower_Leg' % side, 'Front_Legs', P(s * .58, 600, 930), up.name)
    column(lo, s, [(890, 562, 648, .36, .79), (940, 516, 692, .22, .95), (1030, 524, 678, .26, .91), (1120, 532, 650, .33, .84),
                   (1190, 524, 632, .36, .83), (1240, 546, 606, .44, .78)], lit('body', bias=.1))
    pw = Part('Front_%s_Paw' % side, 'Front_Legs', P(s * .64, 580, 1225), lo.name)
    cl = Part('Front_%s_Claws' % side, 'Glowing_Accents', P(s * .64, 580, 1225), pw.name)
    paw(pw, cl, s, 0, .645)
    el = Part('Front_%s_Elbow_Fur' % side, 'Glowing_Accents', P(s * .6, 670, 900), up.name)
    tuft(el, P(s * .84, 660, 850), P(s * .96, 742, 935), .075, (s, .3, .2), 0)
    tuft(el, P(s * .74, 660, 885), P(s * .82, 736, 978), .08, (s, .3, .2), 1)
    tuft(el, P(s * .60, 655, 910), P(s * .64, 716, 1002), .08, (s, .3, .2), 0)
    tuft(cl, P(s * .60, 612, 1165), P(s * .62, 645, 1212), .045, (s, .3, .1), 0, .03)

    th = Part('Rear_%s_Thigh' % side, 'Rear_Legs', P(s * .5, 1200, 660), 'Anim_Corpo')
    column(th, s, [(548, 1110, 1270, .16, .50), (590, 1085, 1300, .12, .69), (660, 1066, 1324, .10, .81), (740, 1064, 1334, .10, .86),
                   (820, 1072, 1330, .12, .86), (885, 1092, 1318, .16, .83), (945, 1135, 1318, .22, .79), (1010, 1194, 1342, .27, .76),
                   (1045, 1258, 1318, .40, .64)], lit('body', bias=.2))
    sk = Part('Rear_%s_Shank' % side, 'Rear_Legs', P(s * .53, 1290, 1020), th.name)
    column(sk, s, [(985, 1254, 1322, .38, .66), (1025, 1212, 1366, .27, .775), (1062, 1244, 1390, .27, .79), (1120, 1272, 1380, .31, .79),
                   (1180, 1274, 1364, .33, .81), (1236, 1290, 1336, .44, .75)], lit('body', bias=0))
    pw = Part('Rear_%s_Paw' % side, 'Rear_Legs', P(s * .6, 1310, 1225), sk.name)
    cl = Part('Rear_%s_Claws' % side, 'Glowing_Accents', P(s * .6, 1310, 1225), pw.name)
    paw(pw, cl, s, 732, .60)

# ================================================================ lion head
HEAD = Part('Lion_Head', 'Lion_Head', P(0, 380, 480), 'Lion_Body')


def face_mesh(part, rows, col):
    """rows of half sections, centre line first; mirrored and closed at the back"""
    rr = [[P(*p) for p in r] + [P(-p[0], p[1], p[2]) for p in reversed(r[1:])] for r in rows]
    loft(part, rr, col)


F = [  # x, gx, gy
    [(0, 236, 338), (.14, 240, 334), (.30, 250, 340), (.42, 268, 352), (.48, 300, 362), (.48, 380, 362)],
    [(0, 176, 372), (.13, 172, 368), (.31, 182, 372), (.46, 218, 384), (.55, 268, 392), (.55, 380, 392)],
    [(0, 154, 408), (.10, 146, 406), (.29, 152, 402), (.48, 196, 404), (.59, 262, 415), (.60, 380, 415)],
    [(0, 142, 424), (.11, 148, 428), (.21, 180, 424), (.46, 212, 420), (.60, 266, 440), (.62, 380, 440)],
    [(0, 116, 452), (.115, 124, 456), (.19, 172, 462), (.42, 200, 462), (.60, 262, 478), (.62, 380, 478)],
    [(0, 70, 490), (.14, 80, 492), (.235, 134, 500), (.40, 184, 512), (.57, 254, 520), (.60, 380, 520)],
    [(0, 64, 520), (.18, 76, 526), (.345, 112, 532), (.42, 172, 552), (.53, 246, 560), (.57, 380, 560)],
    [(0, 80, 556), (.20, 84, 560), (.375, 116, 562), (.41, 170, 582), (.48, 240, 600), (.53, 380, 600)],
    [(0, 90, 562), (.18, 92, 569), (.335, 124, 572), (.365, 176, 592), (.44, 238, 632), (.48, 380, 632)]]


def face_col(i, c, n):
    r, k = divmod(i, 11)
    if i == 89:                                # roof of the mouth
        return 'mouth', 0
    if i == 88:
        return 'face', 1
    a = abs(c.x)
    if r == 7 and a < .36 and c.y < P(0, 185, 0).y:
        return 'dark', 1
    if r >= 5 and a < .40 and c.y < P(0, 165, 0).y:
        return 'muzzle', max(0, min(3, int(round(2 + n.z + R.uniform(-.5, .8)))))
    if r == 4 and a < .1:
        return 'face', 2
    return 'face', max(0, min(3, int(round(1.75 + 1.3 * n.z - .6 * (a > .45) - .8 * (r in (3, 4) and .1 < a < .2) + R.uniform(-.55, .55)))))


face_mesh(HEAD, F, face_col)
JAW = Part('Lion_Jaw', 'Lion_Head', P(0, 270, 590), 'Lion_Head')
J = [[(0, 146, 636), (.13, 148, 634), (.25, 172, 622), (.325, 216, 598), (.40, 270, 590), (.42, 360, 590)],
     [(0, 126, 638), (.15, 130, 636), (.285, 166, 624), (.36, 212, 600), (.43, 262, 594), (.45, 360, 594)],
     [(0, 126, 648), (.15, 130, 648), (.285, 168, 640), (.36, 216, 624), (.43, 262, 620), (.45, 360, 620)],
     [(0, 122, 664), (.15, 128, 664), (.25, 168, 662), (.32, 218, 654), (.38, 262, 650), (.40, 360, 650)],
     [(0, 140, 690), (.11, 146, 684), (.18, 176, 684), (.23, 222, 676), (.27, 262, 672), (.28, 360, 672)],
     [(0, 164, 708), (.06, 168, 700), (.10, 186, 694), (.13, 222, 688), (.15, 262, 684), (.15, 360, 684)]]


def jaw_col(i, c, n):
    r, k = divmod(i, 11)
    if i == 55:
        return 'mouth', 1
    if i == 56 or r > 4:
        return 'muzzle', 0
    if r == 0 or (r == 1 and c.y < P(0, 208, 0).y):
        return 'dark', 1
    return 'muzzle' if c.y < P(0, 205, 0).y else 'face', max(0, min(3, int(round(1.9 + n.z + R.uniform(-.5, .5)))))


face_mesh(JAW, J, jaw_col)
# inside of the mouth, tongue and teeth
MOUTH = Part('Lion_Mouth', 'Lion_Head', P(0, 270, 590), 'Lion_Head')
hull(MOUTH, [P(x, g, y) for x in (-.33, .33) for g, y in ((196, 580), (300, 580), (210, 640), (300, 640))], ('mouth', 0))
TONGUE = Part('Lion_Tongue', 'Lion_Head', P(0, 270, 620), 'Lion_Jaw')
hull(TONGUE, [P(x * q, g, y) for x in (-.15, .15) for g, y, q in ((160, 632, .7), (165, 626, .5), (220, 610, 1), (260, 604, 1), (260, 630, 1))], ('mouth', 3))


def tooth(part, x, gx, gy, gy2, r, lean=0):
    b = [P(x + r * math.cos(a), gx, gy) + V((0, r * math.sin(a), 0)) for a in (2 * math.pi * (k + .5) / 6 for k in range(6))]
    v = b + [P(x + lean, gx + 3, gy2)]
    part.solid(v, [[k, (k + 1) % 6, 6] for k in range(6)] + [list(range(6))], lambda i, c, n: ('tooth', 3 if n.y < 0 else 2))


UT, LT = Part('Lion_Upper_Teeth', 'Lion_Head', HEAD.origin, 'Lion_Head'), Part('Lion_Lower_Teeth', 'Lion_Head', JAW.origin, 'Lion_Jaw')
for s in (1, -1):
    tooth(UT, s * .205, 112, 572, 616, .05, -s * .012)
    tooth(LT, s * .185, 156, 642, 598, .042, s * .01)
    tooth(UT, s * .115, 106, 568, 584, .026)
    for x, g in ((.04, 146), (.105, 148)):
        tooth(LT, s * x, g, 640, 624, .025)
    for x, g in ((.31, 150),):
        tooth(UT, s * x, g, 578, 598, .024)

# nose, lip line and eyes
FD = Part('Lion_Face_Details', 'Lion_Head', HEAD.origin, 'Lion_Head')
hull(FD, [P(x * s, g, y) for s in (1, -1) for x, g, y in
          ((0, 55, 494), (.13, 58, 493), (.20, 74, 499), (.185, 70, 508), (.09, 60, 527), (0, 58, 536), (0, 90, 494), (.18, 100, 505), (.05, 80, 536))],
     lambda i, c, n: ('dark', 2 if n.z > .4 else 1))
zz = lambda gy: (1305 - gy) * K
decal(FD, HEAD, [[(-.012, zz(570), 0), (.012, zz(570), 0), (.018, zz(526), 0), (-.018, zz(526), 0)]], (0, -1, 0), (1, 0, 0), ('dark', 1), .01)
EYES = Part('Lion_Eyes', 'Lion_Head', HEAD.origin, 'Lion_Head')
for s in (1, -1):
    m = lambda pts: [(s * a, b) for a, b in pts]
    lid = m([(.150, 3.335), (.175, 3.395), (.245, 3.475), (.35, 3.522), (.462, 3.525), (.405, 3.435), (.33, 3.372), (.23, 3.350)])
    ball = m([(.182, 3.368), (.25, 3.442), (.35, 3.488), (.425, 3.496), (.385, 3.430), (.32, 3.385), (.24, 3.364)])
    decal(EYES, HEAD, fan(lid), (0, -1, 0), (1, 0, 0), ('dark', 0), .010)
    decal(EYES, HEAD, fan(ball), (0, -1, 0), (1, 0, 0), ('white', 1), .016)
    for r, c, l in ((.062, ('amber', 0), .021), (.050, ('amber', 2), .025), (.024, ('dark', 0), .029)):
        decal(EYES, HEAD, inside(circle(s * .305, 3.432, r, r), ball), (0, -1, 0), (1, 0, 0), c, l)
    decal(EYES, HEAD, fan(circle(s * .305 + .018, 3.452, .012, .012, 6)), (0, -1, 0), (1, 0, 0), ('white', 3), .034)

# ears
for s in (1, -1):
    EARS = Part('Lion_Ear_%s' % ('Left' if s > 0 else 'Right'), 'Lion_Head', P(s * .60, 312, 372), 'Lion_Head')
    c = P(s * .70, 292, 335)
    fw = V((s * .42, -.90, .05)).normalized()
    u = V((s * .92, .38, .0)).normalized()
    w = V((-s * .28, 0, .96)).normalized()
    out, inn, back = [], [], []
    for k in range(9):
        a = 2 * math.pi * (k + .5) / 9
        q = u * math.cos(a) * .185 + w * math.sin(a) * .235
        out.append(c + q)
        inn.append(c + q * .70 + fw * .012)
        back.append(c + q * .75 - fw * .13)
    rim = [p + fw * .035 for p in (c + (x - c) * .9 for x in out)]
    v = back + out + rim + inn + [c - fw * .05]
    f = [list(range(9))]
    for i in range(3):
        f += [[i * 9 + k, i * 9 + (k + 1) % 9, i * 9 + 9 + (k + 1) % 9, i * 9 + 9 + k] for k in range(9)]
    f += [[27 + k, 27 + (k + 1) % 9, 36] for k in range(9)]
    EARS.solid(v, f, lambda i, cc, n: ('ear', R.randint(0, 2)) if i >= 28 else ('ear', 3) if i >= 19 else ('face', max(0, min(3, int(1.7 + n.z + R.uniform(-.4, .6))))))

# ================================================================ mane
CTRL = [  # s, half width, gy top, gy bottom, gx top, gx side, gx bottom
    (0.0, .52, 342, 676, 236, 292, 226), (0.3, .82, 236, 792, 262, 330, 236), (0.62, .98, 216, 902, 432, 452, 336), (1.0, .90, 420, 968, 664, 590, 468)]


def env0(th, s):
    k = 0
    while k < len(CTRL) - 2 and s > CTRL[k + 1][0]:
        k += 1
    a, b = CTRL[k], CTRL[k + 1]
    t = (s - a[0]) / (b[0] - a[0])
    if t < 0:
        t = 0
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
    if n.dot(p - P(0, 440, 600)) < 0:
        n = -n
    return p + n * off


MB = Part('Mane_Base', 'Lion_Mane', HEAD.origin, 'Lion_Head')
loft(MB, [[env(360 * k / 16, s, .025) for k in range(16)] for s in (.03, .3, .62, 1.)], lambda i, c, n: ('mane', R.choice((0, 0, 1))))


def lock(part, th, s0, s1, w, l0, l1, thick, shade, green=1., lean=0.):
    """layered lock lying on the mane; th in degrees from the top. green: how far the energy climbs from the tip"""
    ts = (0, .30, .60, .84, 1)
    ww = (.70, 1.18, .72, .30, 0)
    ge = (0, 0, .30, .80, 1)
    gc = (0, 0, 0, .50, 1)
    v, vl = [], {}
    for t, q, e, g in zip(ts, ww, ge, gc):
        s = s0 + (s1 - s0) * t
        a = th + lean * t
        off = l0 + (l1 - l0) * t ** 1.6
        speed = (env0(a + 3, min(s, 1)) - env0(a - 3, min(s, 1))).length / 6
        if t == 1:
            v.append(env(a, s, off))
            vl[len(v) - 1] = (0, 1.)
        else:
            d = w * q / max(speed, .004)
            for x, o, gg in ((-1, 0, e), (0, thick * (1 if t else .5), g), (1, 0, e), (0, -thick * .8, e)):
                v.append(env(a + d * x, s, off + o))
                vl[len(v) - 1] = gg
    vl[len(v) - 1] = 1.
    vl = {k: x * green for k, x in vl.items()}
    f = [[i * 4 + k, i * 4 + (k + 1) % 4, i * 4 + 4 + (k + 1) % 4, i * 4 + 4 + k] for i in range(3) for k in range(4)]
    f += [[12 + k, 12 + (k + 1) % 4, 16] for k in range(4)] + [[0, 1, 2, 3]]

    def col(i, c, n):
        k = i % 4 if i < 16 else 3
        return 'mane%d' % max(0, min(3, shade + (0 if k == 0 else -1 if k > 1 else R.choice((-1, 0, 0))))), vl
    part.solid(v, f, col)


M3, M2, M1 = (Part('Mane_%s' % n, 'Lion_Mane', HEAD.origin, 'Lion_Head') for n in ('Back', 'Middle', 'Front'))
sym = lambda a: [(a, 1)] if a in (0, 180) else [(a, 1), (360 - a, -1)]
for a, s0, s1, w, sh, g in ((0, .66, 1.12, .27, 2, 1), (32, .64, 1.10, .27, 2, 1), (62, .64, 1.10, .27, 1, 1), (90, .64, 1.10, .26, 1, 1),
                            (116, .62, 1.10, .25, 1, 1), (140, .62, 1.10, .24, 0, 1), (161, .62, 1.08, .20, 1, 1), (180, .62, 1.13, .22, 0, 1)):
    for b, m in sym(a):
        lock(M3, b, s0, s1, w, .02, .13, .10, sh, g)
for a, s0, s1, w, sh, g in ((16, .34, .86, .24, 2, 1), (46, .36, .84, .25, 2, 1), (74, .36, .82, .25, 2, 1), (100, .34, .80, .25, 1, 1),
                            (126, .32, .80, .25, 1, 1), (150, .30, .80, .22, 1, 1), (170, .32, .84, .15, 1, .0), (180, .28, .74, .22, 2, 1)):
    for b, m in sym(a):
        lock(M2, b, s0, s1, w, .06, .17, .11, sh, g)
for a, s0, s1, w, sh, g in ((0, -.0, .50, .19, 3, 1), (22, 0, .52, .19, 3, 1), (41, 0, .52, .16, 3, 1), (76, .02, .40, .19, 3, 0), (91, .02, .50, .17, 2, 1),
                            (104, .02, .50, .21, 3, 1), (126, .02, .50, .21, 2, 1), (148, .02, .50, .20, 3, 1), (166, .02, .46, .17, 2, 0), (180, .04, .44, .17, 3, 0)):
    for b, m in sym(a):
        lock(M1, b, s0, s1, w, .02, .16, .10, sh, g)

# ================================================================ goat
AZ = math.radians(77)                          # the goat looks to the creature's left, a little forward
GF, GL = V((math.sin(AZ), -math.cos(AZ), 0)), V((math.cos(AZ), math.sin(AZ), 0))
GO = V((1.02, (838 - 800) * K, 0))


def G(u, l, z):
    return GO + GF * u + GL * l + V((0, 0, z))


NECK = Part('Goat_Neck', 'Goat', P(.42, 765, 560), 'Lion_Body')
path = [(P(.36, 758, 600), .40, .44), (P(.44, 756, 545), .37, .43), (P(.58, 758, 470), .30, .36), (P(.76, 780, 395), .235, .285), (P(.90, 806, 330), .21, .25),
        (P(1.0, 830, 280), .19, .21)]
tilt = [0, 8, 24, 34, 36, 30]
rr = []
for (c, a, b), t in zip(path, tilt):
    q = math.radians(t)
    e1 = V((math.cos(q), 0, -math.sin(q)))
    rr.append([c + e1 * a * math.cos(x) + V((0, 1, 0)) * b * math.sin(x) for x in (2 * math.pi * (k + .5) / 9 for k in range(9))])
loft(NECK, rr, lit('goat', bias=0))


def shard(part, name, root, tip, w, nrm, th=.05, lo=0, hi=2):
    """pointed lock without glow"""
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


for g, y, w in ((680, 585, .10), (712, 612, .13), (765, 645, .15), (815, 612, .12), (842, 575, .09)):    # over the left shoulder
    shard(NECK, 'goat', P(.72 - abs(g - 765) * .002, g, 500), P(.96 - abs(g - 765) * .0010, g + 2, y), w, (1, 0, .35), .08, 0, 2)
for g, y, w in ((700, 520, .14), (760, 525, .15), (820, 522, .14)):                                       # over the back
    shard(NECK, 'goat', P(.12, g, 470), P(-.16, g, 498), w, (-.35, 0, 1), .07, 1, 2)
for x, w in ((.18, .13), (.42, .15), (.62, .12)):
    shard(NECK, 'goat', P(x, 830, 505), P(x + .05, 888, 522 + max(0, x - .3) * 90), w, (0, .4, 1), .07, 1, 2)

GH = Part('Goat_Head', 'Goat', G(-.08, 0, 3.86), 'Goat_Neck')
S = [((-.24, 4.14), (-.24, 3.80), .15), ((-.12, 4.27), (-.17, 3.64), .225), ((.06, 4.31), (-.06, 3.50), .26), ((.235, 4.18), (.09, 3.48), .262),
     ((.36, 3.96), (.245, 3.505), .195), ((.455, 3.74), (.345, 3.462), .155), ((.53, 3.60), (.435, 3.426), .165), ((.575, 3.49), (.51, 3.402), .125)]
rr = []
for (du, dz), (vu, vz), w in S:
    r = []
    for k in range(10):
        c, q = sq(2 * math.pi * k / 10, .80)
        k5 = 1 if c > -.3 else .85
        if len(rr) >= 4 and c < -.3:                       # flat palate, as wide as the jaw
            c, k5 = max(c, -.98) if c < -.95 else -.93, 1.3
        r.append(G((du + vu) / 2 + (du - vu) / 2 * c, w * q * k5, (dz + vz) / 2 + (dz - vz) / 2 * c))
    rr.append(r)
goat_lit = lit('goat', bias=.55)
loft(GH, rr, lambda i, c, n: ('mouth', 1) if 4 <= i // 10 < 7 and i % 10 in (4, 5) else ('gmuz', max(0, min(3, int(1.8 + n.z + R.uniform(-.5, .5))))) if i // 10 >= 5 else goat_lit(i, c, n))
# lower jaw, on its own joint
GJ = Part('Goat_Jaw', 'Goat', G(.08, 0, 3.53), 'Goat_Head')
rr = []
for (tu, tz), (bu, bz), w in (((.13, 3.525), (.07, 3.44), .19), ((.24, 3.500), (.19, 3.40), .185), ((.345, 3.455), (.31, 3.365), .15),
                              ((.435, 3.419), (.39, 3.325), .152), ((.500, 3.395), (.462, 3.338), .108)):
    rr.append([G(tu + (bu - tu) * d, l * w, tz + (bz - tz) * d) for l, d in ((-.92, 0), (.92, 0), (1, .35), (.62, 1), (-.62, 1), (-1, .35))])
loft(GJ, rr, lambda i, c, n: ('mouth', 1) if i < 24 and i % 6 == 0 else ('goat', R.randint(0, 2)) if i < 12 or i == 24 else ('gmuz', R.randint(0, 2)))
hull(GJ, [G(u, l, z) for l in (-.06, .06) for u, z in ((.22, 3.50), (.44, 3.418), (.43, 3.438), (.24, 3.525))], ('mouth', 3))
GD = Part('Goat_Face_Details', 'Goat', GH.origin, 'Goat_Head')
GE = Part('Goat_Eyes', 'Goat', GH.origin, 'Goat_Head')
for s in (1, -1):
    d = (GL * s * .80 + GF * .60).normalized()
    u = V((-d.y, d.x, 0)) * (1 if V((-d.y, d.x, 0)).dot(GF) > 0 else -1)       # towards the nose
    e = G(.15, .235 * s, 4.03)
    eu, ez = e.dot(u), e.z
    lid = [(eu + a, ez + b) for a, b in ((-.088, .012), (-.045, .056), (.026, .058), (.078, .008), (.105, -.045), (.026, -.046), (-.045, -.036))]
    ball = [(eu + a, ez + b) for a, b in ((-.068, .010), (-.038, .040), (.022, .041), (.060, .0), (.022, -.035), (-.038, -.026))]
    decal(GE, GH, fan(lid), d, u, ('dark', 0), .008)
    decal(GE, GH, fan(ball), d, u, ('amber', 0), .014)
    decal(GE, GH, inside(circle(eu, ez + .004, .037, .037), ball), d, u, ('amber', 2), .018)
    decal(GE, GH, inside(circle(eu, ez + .004, .021, .017), ball), d, u, ('dark', 0), .022)
    decal(GE, GH, fan(circle(eu - .014, ez + .022, .010, .010, 6)), d, u, ('white', 3), .027)
    # nostril
    d2, u2 = (GL * s * .55 + GF * .84).normalized(), None
    u2 = V((-d2.y, d2.x, 0)) * (1 if V((-d2.y, d2.x, 0)).dot(GF) > 0 else -1)
    n0 = G(.535, .075 * s, 3.535)
    a, b = n0.dot(u2), n0.z
    decal(GD, GH, fan([(a - .055, b + .02), (a - .01, b + .032), (a + .035, b - .008), (a + .012, b - .028), (a - .02, b - .008)]), d2, u2, ('dark', 1), .008)
    # ears: folded leaves
    ear = PARTS.get('Goat_Ears') or Part('Goat_Ears', 'Goat', GH.origin, 'Goat_Head')
    r0 = G(-.06, .19 * s, 4.10)
    e1 = (GL * s + V((0, 0, .26)) - GF * .10).normalized()
    fwd = (GF * .92 + V((0, 0, .38)) * .4).normalized()
    fwd = (fwd - e1 * fwd.dot(e1)).normalized()
    e2 = e1.cross(fwd)
    e2 = e2 if e2.z > 0 else -e2
    v = []
    for t, w in ((0, .055), (.16, .125), (.32, .115)):
        c = r0 + e1 * t
        v += [c + e2 * w, c - fwd * (.035 + w * .25), c - e2 * w, c - e2 * w * .72 + fwd * .022, c - fwd * .012 * (t > 0), c + e2 * w * .72 + fwd * .022]
    v.append(r0 + e1 * .54 + e2 * .035)
    f = [[i * 6 + k, i * 6 + (k + 1) % 6, i * 6 + 6 + (k + 1) % 6, i * 6 + 6 + k] for i in (0, 1) for k in range(6)]
    f += [[12 + k, 12 + (k + 1) % 6, 18] for k in range(6)] + [list(range(6))]
    ear.solid(v, f, lambda i, c, n: ('goat', 0) if i < 18 and i % 6 in (3, 4) else ('goat', R.randint(1, 3)))
    # horns: dark segments split by glowing rings, bright tip
    horn = Part('Goat_Horn_%s' % ('Left' if s > 0 else 'Right'), 'Goat', G(-.02, .12 * s, 4.24), 'Goat_Head')
    pts = smooth([G(.02, .115 * s, 4.18), G(-.02, .150 * s, 4.42), G(-.14, .200 * s, 4.615), G(-.34, .265 * s, 4.715), G(-.58, .330 * s, 4.70), G(-.80, .385 * s, 4.585)], 8)
    L = [0]
    for a, b in zip(pts, pts[1:]):
        L.append(L[-1] + (b - a).length)

    def at(x):
        x = max(0, min(L[-1], x * L[-1]))
        i = max(0, min(len(L) - 2, int(np.searchsorted(L, x)) - 1))
        return pts[i].lerp(pts[i + 1], (x - L[i]) / (L[i + 1] - L[i]))
    rows = []                                  # position, radius factor, gradient value
    cuts = (0, .20, .34, .47, .59, .70)
    for i, a in enumerate(cuts):
        if i:
            rows += [(a - .020, 1, .0), (a - .006, 1.05, 1.), (a + .006, 1.05, 1.), (a + .020, 1, .0)]
        else:
            rows.append((0, 1, 0))
    rows += [(.80, 1, .45), (.90, 1, .8)]
    v, val = [], {}
    for x, q, g in rows:
        t = (at(x + .01) - at(x - .01)).normalized()
        a = (GL - t * GL.dot(t)).normalized()
        b = t.cross(a)
        rad = (.118 * (1 - x) ** .62 + .006) * q
        for k in range(7):
            an = 2 * math.pi * k / 7
            v.append(at(x) + (a * math.cos(an) + b * math.sin(an)) * rad)
            val[len(v) - 1] = g
    v.append(at(1))
    n = len(rows)
    val[n * 7] = 1.
    f = [[i * 7 + k, i * 7 + (k + 1) % 7, i * 7 + 7 + (k + 1) % 7, i * 7 + 7 + k] for i in range(n - 1) for k in range(7)]
    f += [[(n - 1) * 7 + k, (n - 1) * 7 + (k + 1) % 7, n * 7] for k in range(7)] + [list(range(7))]

    def horn_col(i, c, nn):
        r = i // 7
        if r < n - 1 and rows[r][2] == 0 and rows[r + 1][2] == 0:
            return 'horn', R.randint(0, 3)
        return 'horn_g', val
    horn.solid(v, f, horn_col)
for l, u, z, w in ((0, .33, 3.05, .085), (.06, .27, 3.12, .06), (-.06, .27, 3.14, .06), (0, .22, 3.17, .07)):
    shard(GJ, 'goat', G(u + .02, l * .8, 3.40), G(u + .03, l, z), w, GF, .055, 0, 1)

# ================================================================ serpent tail
TP = smooth([P(0, 1190, 592), P(0, 1296, 612), P(0, 1376, 706), P(.03, 1420, 835), P(.14, 1470, 945), P(.42, 1545, 1005), P(.80, 1625, 1008), P(1.10, 1690, 965), P(1.24, 1722, 945)], 8)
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
    # near the head the back of the snake turns up
    q = max(0, (x - .55) / .45)
    up = V((0, 0, 1)) - t * t.z
    u = u.lerp(up.normalized(), q * q * (3 - 2 * q)).normalized()
    r = float(np.interp(x, (0, .12, .5, .8, 1), (.235, .215, .185, .150, .125))) * grow
    return c + (u * math.cos(a) + t.cross(u) * math.sin(a)) * r


N = 13
chunks = [(i, i + 1) for i in range(N)]        # one joint per ring: the snake can rise without opening gaps
tail_parent = 'Lion_Body'
for ci, (a0, a1) in enumerate(chunks, 1):
    T = Part('Serpent_Tail_%d' % ci, 'Serpent_Tail', tail_pt(a0 / N, 0, 0), tail_parent)
    tail_parent = T.name
    rows = [(0, 1, 0)] if ci == 1 else [(a0 / N - .024, .62, 0), (a0 / N - .012, .92, 0), (a0 / N + .004, .985, 0)]
    for i in range(a0, a1):
        x = (i + 1) / N
        if i == N - 1:
            rows += [(1., .95, 0)]
        else:
            rows += [(x - .012, 1, 0), (x - .0035, 1.035, 1), (x + .0035, 1.035, 1), (x + .012, 1, 0)]
    v, val = [], {}
    for x, q, g in rows:
        for k in range(8):
            a = 2 * math.pi * k / 8
            chev = -.020 * math.cos(a) * (0 if x in (0, 1.) else 1)
            v.append(tail_pt(x + chev, a, q))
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
            return 'sbelly', R.randint(0, 2)
        return 'snake', (2 if k in (0, 7) else 1) + R.choice((0, 0, 1))
    T.solid(v, f, tail_col)

SD = V((.74, .67, .06)).normalized()
SL = V((0, 0, 1)).cross(SD).normalized()
SU = SD.cross(SL)
SO = TP[-1] - SD * .05
SH = Part('Serpent_Head', 'Serpent_Head', SO, tail_parent)
H = [(-.03, .115, .11, -.10), (.09, .165, .145, -.115), (.21, .205, .175, -.12), (.35, .180, .175, -.115), (.48, .125, .125, -.105), (.60, .085, .075, -.09), (.65, .05, .04, -.07)]
for part_kind in ('up', 'low'):
    rr = []
    for t, w, top, bot in H:
        if part_kind == 'up':
            prof = [(0, top), (.55, top * .86), (1, .02), (.93, -.035), (-.93, -.035), (-1, .02), (-.55, top * .86)]
        else:
            t2 = t * .955
            prof = [(.90, -.03), (.90, -.055), (.5, bot), (-.5, bot), (-.90, -.055), (-.90, -.03)]
        rr.append([SO + SD * (t if part_kind == 'up' else t2) + SL * l * w + SU * z for l, z in prof])
    loft(SH, rr, lit('snake', 0, 3, .4) if part_kind == 'up' else (lambda i, c, n: ('sbelly', R.randint(1, 3))))
SE = Part('Serpent_Eyes', 'Serpent_Head', SO, 'Serpent_Head')
for s in (1, -1):
    d = (SL * s + SU * .35).normalized()
    c = SO + SD * .40
    w = SD.cross(d)
    w = w if w.z > 0 else -w
    eu, ev = c.dot(SD), (SO + SD * .40 + SL * s * .13 + SU * .085).dot(w)
    decal(SE, SH, fan(circle(eu, ev, .060, .050, 10)), d, SD, ('dark', 0), .007)
    decal(SE, SH, fan(circle(eu, ev, .046, .037, 10)), d, SD, ('amber', 3), .012)
    decal(SE, SH, fan(circle(eu, ev, .011, .034, 8)), d, SD, ('dark', 0), .017)
    n = SO + SD * .585 + SU * .02
    decal(SE, SH, fan(circle(n.dot(SD), n.dot(w), .013, .010, 6)), d, SD, ('dark', 0), .006)

# ================================================================ emerald runes
W = K * 1.0
RUNES = {
    'Lion_Body': [[(792, 676, 0), (822, 694, 9), (852, 711, 15), (810, 748, 12), (762, 780, 0)],
                  [(862, 628, 0), (918, 646, 10), (966, 668, 15), (944, 700, 12), (914, 744, 0)], [(962, 668, 9), (990, 660, 7), (1020, 652, 0)],
                  [(1000, 536, 4), (935, 578, 13), (866, 612, 0)]],
    'Front_%s_Upper_Leg': [[(641, 612, 0), (626, 668, 13), (572, 728, 15), (541, 776, 14), (592, 842, 14), (623, 796, 11), (604, 764, 5)]],
    'Rear_%s_Thigh': [[(1216, 613, 0), (1156, 676, 15), (1132, 738, 17), (1160, 802, 0)],
                      [(1180, 732, 5), (1221, 690, 13), (1254, 748, 18), (1186, 832, 14), (1175, 900, 0)]],
    'Front_%s_Lower_Leg': [[(654, 962, 0), (612, 1000, 14), (566, 1040, 15), (546, 1108, 0)], [(636, 1048, 0), (589, 1090, 12), (586, 1148, 13), (633, 1106, 0)]],
    'Rear_%s_Shank': [[(1330, 1040, 0), (1322, 1078, 11), (1292, 1112, 0)], [(1322, 1140, 0), (1312, 1172, 11), (1286, 1206, 0)]],
}
for tgt, strokes in RUNES.items():
    for s, side in ((1, 'Left'), (-1, 'Right')):
        t = PARTS[tgt % side if '%s' in tgt else tgt]
        rp = Part('Runes_%s' % (t.name if '%s' in tgt else 'Flank_' + side), 'Emerald_Markings', t.origin, t.name)
        for i, st in enumerate(strokes):
            decal(rp, t, stroke([((g - 800) * K, (1305 - y) * K, w * W) for g, y, w in st]), (s, 0, 0), (0, 1, 0), halo_of, .008 + .003 * i, .05)
        if tgt == 'Front_%s_Lower_Leg':        # claw-like marks on the front of the shin
            decal(rp, t, stroke([(s * .84, 1.26, 0), (s * .73, 1.10, .05), (s * .645, .93, .045), (s * .60, .74, 0)]), (0, -1, 0), (1, 0, 0), halo_of, .014, .1)
        if tgt == 'Rear_%s_Thigh':             # arcs seen from behind
            decal(rp, t, stroke([(s * .42, 2.75, 0), (s * .60, 2.40, .03), (s * .69, 2.00, .035), (s * .64, 1.62, 0)]), (0, 1, 0), (1, 0, 0), halo_of, .014, .1)
SP = Part('Runes_Back', 'Emerald_Markings', BODY.origin, 'Lion_Body')
for s in (1, -1):                              # energy line along both sides of the spine
    decal(SP, BODY, stroke([(s * .10, (920 - 800) * K, 0), (s * .22, (1000 - 800) * K, .04), (s * .30, (1110 - 800) * K, .05), (s * .27, (1200 - 800) * K, .04), (s * .20, (1262 - 800) * K, 0)]),
          (0, 0, 1), (1, 0, 0), halo_of, .012, .1)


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
        me = bpy.data.meshes.new('MC_' + p.name)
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
        if p.group not in groups:
            groups[p.group] = bpy.data.collections.new('MC_' + p.group)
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
