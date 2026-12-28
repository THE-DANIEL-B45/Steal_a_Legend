"""Builds the Ancient Forest Guardian. 1 unit = 1 stud, faces -Y, character's left = +X.
Running it again replaces only the Ancient_Forest_Guardian collection."""
import bpy, bmesh, math, os, random
from mathutils import Vector as V, Matrix

OUT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\Ancient_Forest_Guardian"
NAME = "Ancient_Forest_Guardian"
R = random.Random(7)

# ---------------------------------------------------------------- palette
PAL = {  # 4 shades each: 0 dark .. 3 light
    'burgundy': ('3d1b24', '4c232e', '592a36', '673340'),
    'void':     ('0d090a', '110c0d', '150f0f', '1a1212'),
    'green':    ('1c2a20', '25352a', '2d3f30', '364a38'),
    'black':    ('191c1a', '222420', '2b2a26', '35322b'),
    'blue':     ('1f2531', '282f3c', '323a48', '3e4756'),
    'wood':     ('3b2919', '57402c', '6b4f37', '806145'),
    'antler':   ('3b2a1c', '543c29', '664a33', '795b41'),
    'mask':     ('2e2013', '4d3825', '614831', '755a3f'),
    'rope':     ('3f2e1f', '55402b', '675036', '796044'),
    'moss':     ('3f4a20', '505c28', '626d32', '757f3f'),
    'vine':     ('454f22', '55602b', '647034', '74803e'),
    'leaf':     ('506a2e', '5f7a37', '6e8a42', '80994f'),
    'f_red':    ('9c2c26', 'b83a30', 'cb4c3e', 'da624f'),
    'f_yellow': ('c48a22', 'd9a332', 'e6b848', 'efca68'),
    'f_blue':   ('345b9a', '4673b4', '5a88c8', '749fd6'),
    'f_pink':   ('c65a86', 'd9749c', 'e68fb1', 'f0aac5'),
    'metal':    ('2b272b', '3b3639', '4a4445', '5a5351'),
    'eye':      ('f0a21e', 'fcc445', 'ffe07a', 'fff3c4'),
    'glow':     ('e09a45', 'f3c06c', 'f9d891', 'ffe9b8'),
    'mush':     ('6fb0c9', '8ac8de', 'a5dbeb', 'c4ebf5'),
    'stem':     ('8fbccc', 'a5cedb', 'bcdfe8', 'd2ecf2'),
}
MAT = {'burgundy': 'AFG_Cloak_Burgundy', 'void': 'AFG_Hood_Void', 'green': 'AFG_Cloth_Green',
       'black': 'AFG_Cloth_Black', 'blue': 'AFG_Cloth_BlueGray', 'wood': 'AFG_Wood', 'antler': 'AFG_Antler_Wood',
       'mask': 'AFG_Mask_Wood', 'rope': 'AFG_Rope', 'moss': 'AFG_Moss', 'vine': 'AFG_Vine', 'leaf': 'AFG_Leaf',
       'f_red': 'AFG_Flowers', 'f_yellow': 'AFG_Flowers', 'f_blue': 'AFG_Flowers', 'f_pink': 'AFG_Flowers',
       'metal': 'AFG_Lantern_Metal', 'eye': 'AFG_Eye_Glow', 'glow': 'AFG_Lantern_Glow',
       'mush': 'AFG_Mushroom_Glow', 'stem': 'AFG_Mushroom_Glow'}
EMIT = {'AFG_Eye_Glow': .7, 'AFG_Lantern_Glow': .75, 'AFG_Mushroom_Glow': .22}
KEYS = list(PAL)
PX = 8
W, H = 4 * PX, len(KEYS) * PX


def clean():
    c = bpy.data.collections.get(NAME)
    if c:
        for o in list(c.all_objects):
            bpy.data.objects.remove(o, do_unlink=True)
        for k in list(c.children_recursive):
            bpy.data.collections.remove(k)
        bpy.data.collections.remove(c)
    for blocks in (bpy.data.meshes, bpy.data.materials, bpy.data.images, bpy.data.cameras, bpy.data.lights):
        for b in list(blocks):
            if b.users == 0 or b.name.startswith('AFG_'):
                blocks.remove(b)


def make_materials():
    img = bpy.data.images.new('AFG_Palette', W, H)
    px = [0.0] * (W * H * 4)
    for r, k in enumerate(KEYS):
        for s in range(4):
            c = [int(PAL[k][s][i:i + 2], 16) / 255 for i in (0, 2, 4)] + [1.0]
            for y in range(r * PX, r * PX + PX):
                for x in range(s * PX, s * PX + PX):
                    px[(y * W + x) * 4:(y * W + x) * 4 + 4] = c
    img.pixels = px
    img.filepath_raw = os.path.join(OUT, NAME + '_Palette.png')
    img.file_format = 'PNG'
    img.save()
    img.pack()
    for n in dict.fromkeys(MAT.values()):
        m = bpy.data.materials.new(n)
        if not m.node_tree:
            m.use_nodes = True
        nt = m.node_tree
        b = next(x for x in nt.nodes if x.type == 'BSDF_PRINCIPLED')
        t = nt.nodes.new('ShaderNodeTexImage')
        t.image = img
        t.interpolation = 'Closest'
        t.location = (-350, 200)
        nt.links.new(t.outputs['Color'], b.inputs['Base Color'])
        b.inputs['Roughness'].default_value = .55 if 'Metal' in n else .9
        b.inputs['Specular IOR Level'].default_value = .4 if 'Metal' in n else .15
        if n in EMIT:
            nt.links.new(t.outputs['Color'], b.inputs['Emission Color'])
            b.inputs['Emission Strength'].default_value = EMIT[n]


# ---------------------------------------------------------------- parts
PARTS = {}


class Part:
    """One mesh object; its origin is the joint it would rotate on."""
    def __init__(self, name, group, origin=(0, 0, 0), parent=None):
        self.name, self.group, self.origin, self.parent = name, group, V(origin), parent
        self.v, self.f, self.c = [], [], []
        PARTS[name] = self

    def add(self, verts, faces, cols):
        o = len(self.v)
        self.v += [V(p) for p in verts]
        self.f += [[i + o for i in f] for f in faces]
        self.c += cols if isinstance(cols, list) else [cols] * len(faces)


def sh(lo=1, hi=3):
    return R.randint(lo, hi)


def smooth(pts, n):
    """Catmull-Rom through the points, n steps per span."""
    p = [V(q) for q in pts]
    p = [p[0] * 2 - p[1]] + p + [p[-1] * 2 - p[-2]]
    out = []
    for i in range(1, len(p) - 2):
        a, b, c, d = p[i - 1:i + 3]
        for k in range(n):
            t = k / n
            out.append(.5 * ((2 * b) + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return out + [p[-2]]


def lerp_list(vals, n):
    out = []
    for i in range(n):
        x = i / (n - 1) * (len(vals) - 1)
        k = min(int(x), len(vals) - 2)
        out.append(vals[k] + (vals[k + 1] - vals[k]) * (x - k))
    return out


def frames(pts, closed=False, up=None):
    n = len(pts)
    tan = []
    for i in range(n):
        a = pts[(i - 1) % n] if (closed or i) else pts[i]
        b = pts[(i + 1) % n] if (closed or i < n - 1) else pts[i]
        tan.append((b - a).normalized())
    u = V(up) if up else (V((0, 0, 1)) if abs(tan[0].z) < .8 else V((0, -1, 0)))
    res = []
    for t in tan:
        u = V(up) if (up and closed) else u
        u = (u - t * u.dot(t)).normalized()
        res.append((t, u, t.cross(u)))
    return res


def tube(P, pts, radii, col, sides=6, ridge=0., jit=0., closed=False, flat=(1, 1), up=None, floor=None, lo=1, hi=3):
    pts = [V(p) for p in pts]
    n = len(pts)
    if not isinstance(radii, (list, tuple)):
        radii = [radii] * n
    if len(radii) != n:
        radii = lerp_list(list(radii), n)
    fr = frames(pts, closed, up)
    verts, faces, cols = [], [], []
    base = [(R.choice((lo - 1, lo, lo)) if k % 2 else R.choice((hi - 1, hi, hi))) if ridge > .12 else sh(lo, hi) for k in range(sides)]
    base = [max(0, b) for b in base]
    for i in range(n):
        for k in range(sides):
            a = 2 * math.pi * (k + .5) / sides
            r = radii[i] * (1 - (ridge if k % 2 else 0)) * (1 + R.uniform(-jit, jit))
            q = pts[i] + fr[i][1] * math.cos(a) * r * flat[0] + fr[i][2] * math.sin(a) * r * flat[1]
            if floor is not None and q.z < floor:
                q.z = floor
            verts.append(q)
    for i in range(n if closed else n - 1):
        j = (i + 1) % n
        for k in range(sides):
            l = (k + 1) % sides
            faces.append([i * sides + k, i * sides + l, j * sides + l, j * sides + k])
            cols.append((col, base[k] if R.random() < .75 else sh(lo, hi)))
    if not closed:
        faces += [list(range(sides))[::-1], [(n - 1) * sides + k for k in range(sides)]]
        cols += [(col, lo), (col, hi)]
    P.add(verts, faces, cols)


def limb(P, pts, radii, col='wood', strands=3, n=3, twist=1.9, sides=8, sr=.36):
    """Bark limb: ridged tube with a few thick strands twisted around it."""
    s = smooth(pts, n)
    rr = lerp_list(radii, len(s))
    tube(P, s, rr, col, sides, ridge=.15, jit=.07)
    fr = frames(s)
    for k in range(strands):
        a0 = 2 * math.pi * k / strands + R.uniform(-.4, .4)
        path, rad = [], []
        for i in range(len(s)):
            t = i / (len(s) - 1)
            a = a0 + twist * t
            path.append(s[i] + (fr[i][1] * math.cos(a) + fr[i][2] * math.sin(a)) * rr[i] * .82)
            rad.append(rr[i] * sr * (.45 + .75 * math.sin(math.pi * (.12 + .76 * t))))
        tube(P, path, rad, col, 5, jit=.12)


def leaf(P, pos, d, nrm, L=.13, w=.4, col='leaf', th=.012):
    d = V(d).normalized()
    nrm = V(nrm)
    nrm = (nrm - d * nrm.dot(d))
    if nrm.length < 1e-3:
        nrm = d.orthogonal()
    nrm.normalize()
    s = d.cross(nrm)
    pos = V(pos)
    m = pos + d * L * .45
    v = [pos, pos + d * L, m + s * L * w * .5 - nrm * th * .4, m - s * L * w * .5 - nrm * th * .4, m + nrm * th * 1.3, m - nrm * th]
    a = sh(0, 2)
    P.add(v, [[0, 2, 4], [2, 1, 4], [1, 3, 4], [3, 0, 4], [2, 0, 5], [1, 2, 5], [3, 1, 5], [0, 3, 5]],
          [(col, a), (col, a), (col, a + 1), (col, a + 1)] + [(col, a)] * 4)


def flower(P, pos, n, r=.075, col='f_red'):
    n = V(n).normalized()
    u = n.orthogonal().normalized()
    w = n.cross(u)
    pos = V(pos)
    v, f, c = [pos + n * .02, pos - n * .015], [], []
    off = R.random()
    for k in range(15):
        a = 2 * math.pi * (k // 3 + (0, .2, .8)[k % 3]) / 5 + off
        q = r * .55 if k % 3 == 0 else r
        v.append(pos + (u * math.cos(a) + w * math.sin(a)) * q + n * (.004 if k % 3 == 0 else .026))
    for k in range(15):
        a, b = 2 + k, 2 + (k + 1) % 15
        f += [[0, a, b], [1, b, a]]
        c += [(col, 1 + (k // 3) % 3), (col, 0)]
    P.add(v, f, c)
    ctr = 'f_yellow' if col != 'f_yellow' else 'f_red'
    tube(P, [pos + n * .005, pos + n * .045], [r * .34, r * .22], ctr, 5, lo=0, hi=2)


def lathe(P, base, axis, prof, col, sides=8, jit=0., shades=None):
    axis = V(axis).normalized()
    u = axis.orthogonal().normalized()
    w = axis.cross(u)
    base = V(base)
    v, f, c = [], [], []
    for r, h in prof:
        for k in range(sides):
            a = 2 * math.pi * k / sides
            q = r * (1 + R.uniform(-jit, jit))
            v.append(base + axis * h + (u * math.cos(a) + w * math.sin(a)) * q)
    for i in range(len(prof) - 1):
        for k in range(sides):
            l = (k + 1) % sides
            f.append([i * sides + k, i * sides + l, (i + 1) * sides + l, (i + 1) * sides + k])
            c.append((col, shades[i] if shades else sh(1, 3)))
    f += [list(range(sides))[::-1], [(len(prof) - 1) * sides + k for k in range(sides)]]
    c += [(col, 0), (col, 3)]
    P.add(v, f, c)


# ---------------------------------------------------------------- cloth
class Loft:
    """Elliptical surface. a in degrees: 0 front, 90 character's left, 180 back. t: 0 top, 1 hem."""
    def __init__(self, *rings):
        self.r = rings   # (z, cy, rx, ry)

    def at(self, a, t):
        x = t * (len(self.r) - 1)
        k = max(0, min(int(x), len(self.r) - 2))
        q = [p + (s - p) * (x - k) for p, s in zip(self.r[k], self.r[k + 1])]
        a = math.radians(a)
        return V((q[2] * math.sin(a), q[1] - q[3] * math.cos(a), q[0]))

    def nrm(self, a, t):
        da = self.at(a + 3, t) - self.at(a - 3, t)
        dt = self.at(a, t + .03) - self.at(a, t - .03)
        n = dt.cross(da).normalized()
        o = self.at(a, t)
        c = V((0, sum(r[1] for r in self.r) / len(self.r), o.z))
        return n if n.dot(o - c) >= 0 else -n


def sheet(P, grid, th, col, ctr, closed=False, inner=None, lo=0, hi=3):
    """Thick faceted panel from a grid of points (rows x columns). ctr(p) = a point on its inner side."""
    nr, nc = len(grid), len(grid[0])
    N = []
    for i in range(nr):
        for j in range(nc):
            a = grid[i][(j + 1) % nc] if (closed or j < nc - 1) else grid[i][j]
            b = grid[i][(j - 1) % nc] if (closed or j) else grid[i][j]
            c = grid[min(i + 1, nr - 1)][j] - grid[max(i - 1, 0)][j]
            n = (a - b).cross(c)
            n = n.normalized() if n.length > 1e-9 else V((0, 0, 1))
            if n.dot(grid[i][j] - V(ctr(grid[i][j]))) < 0:
                n = -n
            N.append(n)
    out = [p for row in grid for p in row]
    v = out + [p - n * th for p, n in zip(out, N)]
    m = nr * nc
    f, c = [], []
    inner = inner or col
    colsh = [sh(lo, hi) for _ in range(nc)]
    for i in range(nr - 1):
        for j in range(nc if closed else nc - 1):
            k = (j + 1) % nc
            q = [i * nc + j, i * nc + k, (i + 1) * nc + k, (i + 1) * nc + j]
            f += [q, [x + m for x in q[::-1]]]
            c += [(col, colsh[j] if R.random() < .85 else sh(lo, hi)), (inner, 0)]
    for j in range(nc if closed else nc - 1):
        k = (j + 1) % nc
        f += [[j, j + m, k + m, k], [(nr - 1) * nc + j, (nr - 1) * nc + k, (nr - 1) * nc + k + m, (nr - 1) * nc + j + m]]
        c += [(col, 1), (col, 0)]
    if not closed:
        for j in (0, nc - 1):
            for i in range(nr - 1):
                f.append([i * nc + j, (i + 1) * nc + j, (i + 1) * nc + j + m, i * nc + j + m])
                c.append((col, 1))
    P.add(v, f, c)


def drape(P, S, col, a0, a1, cols, rows, hem, fold=.02, th=.03, closed=False, off=0., hemf=None, vrows=False, **kw):
    """Cloth on a Loft with folds and a ragged hem. a0/a1: angle at the top and at the hem."""
    F = [R.uniform(.3, 1) * (1 if j % 2 else -1) for j in range(cols)]
    tips = [(hem[1] if j % 2 else hem[0]) * R.uniform(.55, 1.15) for j in range(cols)]
    g = []
    for i in range(rows):
        t = i / (rows - 1)
        row = []
        for j in range(cols):
            u = j / (cols if closed else cols - 1)
            lo = a0[0] + (a0[1] - a0[0]) * t
            hi = a1[0] + (a1[1] - a1[0]) * t
            a = lo + (hi - lo) * u
            p = S.at(a, t) + S.nrm(a, min(t, .97)) * (off + F[j] * fold * (.25 + t))
            if vrows and i < rows - 1:
                p.z -= hemf(a) * t
            elif i == rows - 1:
                p.z -= tips[j] + (hemf(a) if hemf else 0)
            elif i == rows - 2 and hemf:
                p.z -= hemf(a) * .5
            row.append(p)
        g.append(row)
    cy = sum(r[1] for r in S.r) / len(S.r)
    sheet(P, g, th, col, lambda p: (0, cy, p.z), closed, **kw)


def moss(P, S, a, t, da, dt, off=.02, bulge=.05, tufts=8, seg=9, L=.072):
    """Moss cushion that follows the cloth, with leafy tufts around it."""
    v, f, c = [], [], []
    v.append(S.at(a, t) + S.nrm(a, t) * (off + bulge))
    prof = ((.55, bulge * .85), (.95, bulge * .35), (1., -.05))
    jit = [R.uniform(.72, 1.2) for _ in range(seg)]
    for q, h in prof:
        for k in range(seg):
            w = 2 * math.pi * k / seg
            aa, tt = a + da * q * jit[k] * math.cos(w), t + dt * q * jit[k] * math.sin(w)
            v.append(S.at(aa, tt) + S.nrm(aa, tt) * (off + h * R.uniform(.7, 1.25)))
    v.append(S.at(a, t) - S.nrm(a, t) * .05)
    for k in range(seg):
        l = (k + 1) % seg
        f.append([0, 1 + k, 1 + l]); c.append(('moss', sh(2, 3)))
        for i in range(2):
            f.append([1 + i * seg + k, 1 + (i + 1) * seg + k, 1 + (i + 1) * seg + l, 1 + i * seg + l])
            c.append(('moss', sh(1, 3) if i == 0 else sh(0, 2)))
        f.append([len(v) - 1, 1 + 2 * seg + l, 1 + 2 * seg + k]); c.append(('moss', 0))
    P.add(v, f, c)
    for k in range(tufts):
        w = 2 * math.pi * (k + R.random() * .6) / tufts
        q = R.uniform(.6, .95)
        aa, tt = a + da * q * math.cos(w), t + dt * q * math.sin(w)
        n = S.nrm(aa, tt)
        p = S.at(aa, tt)
        d = (S.at(a + da * 1.6 * math.cos(w), t + dt * 1.6 * math.sin(w)) - p).normalized() + n * .75
        leaf(P, p - n * .02, d, n, L * R.uniform(1.1, 1.65), .5, 'moss' if R.random() < .6 else 'leaf')


def vine(P, pts, r=.02, n=3, leaves=4, L=.1, out=None, start=.1):
    s = smooth(pts, n)
    tube(P, s, [r, r, r * .85, r * .35], 'vine', 5, jit=.08)
    for k in range(leaves):
        i = int((start + (1 - start) * (k + .7) / leaves) * (len(s) - 1))
        i = max(0, min(i, len(s) - 2))
        t = (s[i + 1] - s[i]).normalized()
        o = V(out) if out else V((0, -1, 0))
        side = t.cross(o).normalized() * (1 if k % 2 else -1)
        leaf(P, s[i], side + t * .5 + o * .35, o, L * R.uniform(.85, 1.2), .52)


def wrap(P, pts, radii, turns, r=.022, n=14, phase=0., leaves=3, L=.1, span=(0, 1), end=None):
    """Vine coiled around a limb."""
    s = smooth(pts, 6)
    rr = lerp_list(radii, len(s))
    fr = frames(s)
    path = []
    for i in range(n):
        t = span[0] + (span[1] - span[0]) * i / (n - 1)
        k = min(int(t * (len(s) - 1)), len(s) - 1)
        a = phase + 2 * math.pi * turns * i / (n - 1)
        d = fr[k][1] * math.cos(a) + fr[k][2] * math.sin(a)
        path.append((s[k] + d * (rr[k] * 1.03 + r * .4), d))
    q = [p for p, _ in path]
    tube(P, q + ([V(e) for e in end] if end else []), [r * .5] + [r] * 8 + [r * .4], 'vine', 5, jit=.1)
    for k in range(leaves):
        i = int((k + .5) / leaves * (n - 1))
        p, d = path[i]
        t = (q[min(i + 1, n - 1)] - q[max(i - 1, 0)]).normalized()
        leaf(P, p, d + V((0, 0, .7)) + t * .4, t.cross(d), L * R.uniform(.85, 1.25), .5)


def mushroom(P, S, a, t, h=.12, r=.1):
    """Mushroom rooted inside the cloth: the stem leaves the surface and bends up."""
    p, n = S.at(a, t), S.nrm(a, t)
    axis = V((n.x * .35, n.y * .35, 1)).normalized()
    top = p + n * (.05 + r * .62) + axis * h
    tube(P, [p - n * .05, p + n * (.03 + r * .4) + axis * h * .25, top + axis * .03], [.03, .022, .026], 'stem', 6)
    lathe(P, top, axis, [(r * .5, .0), (r, -.012), (r * .95, .025), (r * .68, .068), (r * .28, .092)],
          'mush', 9, .05, shades=[0, 1, 2, 3])


# ================================================================ BUILD
def build():
    ROOT = NAME + '_Root'
    # ---- surfaces
    tunic = Loft((2.25, .0, .34, .27), (1.85, .0, .36, .28), (1.5, .0, .33, .27))
    robe = Loft((1.52, .0, .34, .29), (1.25, .02, .44, .36), (.95, .04, .54, .44), (.66, .06, .63, .52))
    under = Loft((1.48, .0, .31, .26), (1.1, .03, .44, .37), (.75, .06, .57, .48), (.42, .08, .66, .56))
    mantle = Loft((2.47, -.13, .24, .25), (2.39, -.05, .46, .36), (2.24, .0, .69, .43), (1.97, .01, .86, .47))
    cape = Loft((2.40, .02, .42, .36), (2.1, .04, .58, .46), (1.75, .06, .60, .50), (1.4, .08, .60, .54), (1.18, .1, .58, .57))
    backs = [Loft((2.47, -.12, .27, .28), (2.37, .02, .44, .41), (z, .05, .54, .50)) for z in (2.20, 2.29, 2.37)]

    # ---- torso and inner clothing
    P = Part('Torso', 'Torso_And_Clothing', (0, 0, 1.5), ROOT)
    drape(P, tunic, 'green', (0, 0), (360, 360), 12, 4, (0, 0), .012, .05, True, inner='black', hi=2)
    P = Part('Belt', 'Torso_And_Clothing', (0, 0, 1.5), 'Torso')
    for dz, tilt, r in ((.055, .03, .03), (.0, -.035, .034), (-.055, .02, .03)):
        path = []
        for k in range(16):
            a = 2 * math.pi * k / 16
            path.append(V((math.sin(a) * .385, -math.cos(a) * .345, 1.5 + dz + tilt * math.sin(a) + tilt * .6 * math.cos(2 * a))))
        tube(P, path, r, 'rope', 6, jit=.08, closed=True, up=(0, 0, 1))
    tube(P, [(-.17, -.36, 1.57), (-.12, -.40, 1.52), (-.07, -.375, 1.46)], [.03, .055, .03], 'rope', 6)
    for x, z in ((-.155, 1.24), (-.075, 1.2)):
        tube(P, [(-.12, -.385, 1.5), ((x - .12) / 2, -.41, 1.38), (x, -.415, z)], [.026, .024, .03], 'rope', 5)

    P = Part('Center_Panel', 'Inner_Clothing', (0, -.3, 1.5), 'Torso')
    g = []
    for z, y, w in ((2.16, -.29, .13), (1.8, -.315, .165), (1.5, -.325, .165), (1.2, -.385, .17), (.85, -.43, .158), (.56, -.455, .135)):
        row = []
        for j, u in enumerate((-1, -.76, -.5, -.24, 0, .26, .5, .77, 1)):
            q = V((u * w, y + (.022 if j % 2 else -.012) + .035 * u * u, z))
            if z < .6:
                q.z += (.14, -.02, .10, -.10, .04, -.19, .0, -.07, .13)[j]
            row.append(q)
        g.append(row)
    sheet(P, g, .035, 'blue', lambda p: (0, 0, p.z))
    P = Part('Robe_Green', 'Inner_Clothing', (0, 0, 1.5), 'Torso')
    drape(P, robe, 'green', (17, 50), (343, 310), 20, 5, (-.07, .19), .034, .035, inner='black', hi=3)
    P = Part('Robe_Black', 'Inner_Clothing', (0, 0, 1.45), 'Torso')
    drape(P, under, 'black', (24, 57), (336, 303), 22, 5, (-.08, .17), .034, .035, inner='black',
          hemf=lambda a: .08 * max(0, 1 - abs(a - 180) / 50))

    # ---- outer cloak
    P = Part('Cloak_Back', 'Outer_Cloak', (0, .2, 2.35), 'Torso')
    drape(P, cape, 'burgundy', (78, 118), (282, 242), 17, 6, (-.10, .20), .04, .035,
          hemf=lambda a: .42 * max(0, 1 - abs(a - 180) / 55))
    P = Part('Cloak_Shoulders', 'Outer_Cloak', (0, 0, 2.35), 'Torso')
    drape(P, mantle, 'burgundy', (0, 0), (360, 360), 34, 5, (-.05, .18), .03, .035, True,
          hemf=lambda a: .17 * max(0, 1 - min(a, 360 - a) / 50))
    P = Part('Cloak_Back_Fold', 'Outer_Cloak', (0, .2, 2.4), 'Torso')
    for S, off, w, d in zip(backs, (.085, .115, .145), (66, 60, 54), (.40, .30, .20)):
        drape(P, S, 'burgundy', (180 - w * .9, 180 - w), (180 + w * .9, 180 + w), 9, 5, (0, .025), .012, .03, off=off, vrows=True,
              hemf=lambda a, w=w, d=d: d * max(0, 1 - abs(a - 180) / w))
    P = Part('Cloak_Cowl', 'Outer_Cloak', (0, -.1, 2.4), 'Torso')
    for rx, ry, cy, z, df, db, r in ((.29, .30, -.20, 2.40, .28, .0, .055), (.345, .345, -.15, 2.37, .33, .05, .06),
                                     (.40, .39, -.10, 2.34, .39, .12, .062), (.45, .42, -.06, 2.30, .45, .22, .055)):
        path = []
        for k in range(18):
            a = 2 * math.pi * k / 18
            c = math.cos(a)
            path.append(V((math.sin(a) * rx, cy - c * ry - .03 * max(0, c) ** 4, z - df * max(0, 1 - min(k, 18 - k) / 4.6) - db * max(0, 1 - abs(k - 9) / 4.6) + R.uniform(-.008, .008))))
        tube(P, path, r, 'burgundy', 6, jit=.10, closed=True, up=(0, 0, 1), flat=(1.1, .75), lo=0)

    # ---- hood
    P = Part('Hood', 'Head_And_Hood', (0, -.15, 2.35), 'Torso')
    arch = [(-.55, 0), (-.90, .2), (-1, .46), (-.74, .74), (-.34, .91), (0, 1), (.34, .91), (.74, .74), (1, .46), (.90, .2), (.55, 0)]
    g = []
    for n_, (yt, zt, yb, zb, w) in enumerate(((-.72, 2.83, -.57, 2.20, .285), (-.61, 2.96, -.47, 2.18, .345), (-.43, 3.0, -.34, 2.17, .375),
                              (-.22, 2.91, -.18, 2.17, .365), (.0, 2.76, -.02, 2.17, .31), (.10, 2.56, .10, 2.17, .25), (.24, 2.40, .20, 2.17, .17))):
        g.append([V((x * w * (1 + R.uniform(-.03, .03) * (j not in (0, 5, 10))), yb + (yt - yb) * h + (.36, .24, .1, 0, 0, 0, 0)[n_] * (1 - h) * h, zb + (zt - zb) * h))
                  for j, (x, h) in enumerate(arch)])
    sheet(P, g, .045, 'burgundy', lambda p: (0, -.3, 2.52), inner='void')
    # folded rim around the face
    rim = [p + V((0, -.005, 0)) for p in g[0]]
    tube(P, rim, [.02, .026, .028, .028, .032, .042, .032, .028, .028, .026, .02], 'burgundy', 5, jit=.08, flat=(1, .9), up=(0, -1, 0), lo=0)
    P = Part('Hood_Inner_Shadow', 'Head_And_Hood', (0, -.3, 2.35), 'Hood')
    lathe(P, (0, -.29, 2.2), (0, 0, 1), [(.17, 0), (.23, .15), (.25, .38), (.18, .55), (.06, .64)], 'void', 10)
    lathe(P, (0, -.27, 2.02), (0, 0, 1), [(.20, 0), (.225, .12), (.21, .28)], 'void', 10)

    # ---- mask
    P = Part('Wooden_Mask', 'Wooden_Mask_And_Eyes', (0, -.5, 2.55), 'Hood')
    xs = (-1, -.72, -.34, 0, .34, .72, 1)
    rows = ((2.86, .14, -.56), (2.75, .20, -.61), (2.665, .215, -.645), (2.60, .21, -.595), (2.53, .195, -.62), (2.41, .15, -.625), (2.27, .085, -.61))
    v, f, c = [], [], []
    for i, (z, w, y) in enumerate(rows):
        for j, u in enumerate(xs):
            dep = .10 * abs(u) ** 1.7 - (.025 if j == 3 else 0)
            if i == 3 and j in (2, 4):
                dep += .015
            v.append(V((u * w, y + dep, z + (.03 * abs(u) if i in (1, 2) else 0) + (.035 * abs(u) if i == 6 else 0))))
    n = len(v)
    v += [p + V((0, .06, 0)) for p in v]
    nr, nc = len(rows), len(xs)
    for i in range(nr - 1):
        for j in range(nc - 1):
            q = [i * nc + j, (i + 1) * nc + j, (i + 1) * nc + j + 1, i * nc + j + 1]
            f += [q, [x + n for x in q[::-1]]]
            c += [('mask', (1, 2, 3, 2, 3, 1)[j] if i not in (2,) else 1), ('mask', 0)]
    edge = [j for j in range(nc)] + [i * nc + nc - 1 for i in range(1, nr)] + [(nr - 1) * nc + j for j in range(nc - 2, -1, -1)] + [i * nc for i in range(nr - 2, 0, -1)]
    for a, b in zip(edge, edge[1:] + edge[:1]):
        f.append([a, b, b + n, a + n]); c.append(('mask', 1))
    P.add(v, f, c)
    # carved cracks and brow
    for x0, x1, z0, z1 in ((-.075, -.05, 2.50, 2.31), (.075, .05, 2.50, 2.31), (.0, .0, 2.44, 2.29), (.04, .06, 2.83, 2.72), (-.09, -.07, 2.82, 2.71)):
        ym = lambda x, z: -.655 + 1.15 * abs(x) + (.045 if z > 2.7 else .012)
        tube(P, [(x0, ym(x0, z0), z0), ((x0 + x1) / 2, ym(x0, z0) - .004, (z0 + z1) / 2), (x1, ym(x1, z1), z1)], [.004, .010, .005], 'void', 4)
    for s in (-1, 1):
        tube(P, [(s * .015, -.655, 2.645), (s * .10, -.645, 2.678), (s * .20, -.565, 2.705)], [.026, .032, .018], 'mask', 5, jit=.05)
    for s, nm in ((-1, 'Right'), (1, 'Left')):
        P = Part(f'Eye_{nm}', 'Wooden_Mask_And_Eyes', (s * .105, -.6, 2.6), 'Wooden_Mask')
        def disc(rx, rz, y, th, col, sd):
            pts = [(-1, -.1), (-.55, .62), (.2, .95), (.85, .75), (1, .1), (.55, -.7), (-.3, -.85)]
            fr = [V((s * (.105 + px * rx), y + .55 * px * rx, 2.603 + pz * rz + .18 * px * rx)) for px, pz in pts]
            m = len(fr)
            ctr = V((s * .105, y - .012, 2.605))
            P.add(fr + [p + V((0, th, 0)) for p in fr] + [ctr],
                  [[k, (k + 1) % m, 2 * m] for k in range(m)] + [[k, k + m, (k + 1) % m + m, (k + 1) % m] for k in range(m)] + [[m + k for k in range(m)][::-1]],
                  (col, sd))
        disc(.078, .060, -.592, .05, 'void', 0)
        disc(.060, .044, -.604, .04, 'eye', 1)
        disc(.032, .024, -.617, .03, 'eye', 3)

    # ---- antlers
    def branch(P, pts, rad, n=2):
        s = smooth(pts, n)
        tube(P, s, rad, 'antler', 6, ridge=.10, jit=.07)

    P = Part('Antler_Right', 'Antlers', (-.25, -.32, 2.82), 'Hood')
    branch(P, [(-.20, -.34, 2.78), (-.40, -.33, 2.89), (-.57, -.30, 2.97), (-.67, -.25, 3.14), (-.64, -.22, 3.31), (-.54, -.20, 3.50)], [.085, .08, .07, .056, .038, .010])
    branch(P, [(-.55, -.31, 2.96), (-.70, -.37, 2.99), (-.79, -.40, 3.09), (-.845, -.42, 3.23)], [.052, .044, .032, .009])
    branch(P, [(-.655, -.25, 3.12), (-.75, -.20, 3.22), (-.775, -.16, 3.37)], [.04, .03, .009])
    branch(P, [(-.38, -.33, 2.90), (-.36, -.38, 3.03), (-.405, -.42, 3.16)], [.046, .034, .010])
    branch(P, [(-.65, -.22, 3.28), (-.71, -.27, 3.36), (-.70, -.30, 3.45)], [.028, .02, .008], 1)
    P = Part('Antler_Left', 'Antlers', (.25, -.32, 2.82), 'Hood')
    branch(P, [(.20, -.34, 2.78), (.38, -.32, 2.90), (.56, -.27, 2.98), (.68, -.20, 3.11), (.67, -.15, 3.28), (.56, -.12, 3.49)], [.085, .08, .068, .055, .037, .010])
    branch(P, [(.53, -.28, 2.97), (.69, -.32, 2.96), (.82, -.34, 3.04), (.90, -.33, 3.17)], [.05, .042, .03, .009])
    branch(P, [(.67, -.20, 3.10), (.77, -.12, 3.19), (.81, -.06, 3.34)], [.04, .03, .009])
    branch(P, [(.35, -.33, 2.89), (.36, -.40, 3.02), (.31, -.46, 3.13)], [.046, .034, .010])
    branch(P, [(.655, -.15, 3.25), (.72, -.19, 3.35), (.745, -.21, 3.43)], [.028, .02, .008], 1)

    P = Part('Antler_Vines_Right', 'Vines_And_Moss', (-.25, -.32, 2.82), 'Antler_Right')
    vine(P, [(-.74, -.40, 3.03), (-.72, -.41, 2.86), (-.60, -.39, 2.78), (-.47, -.38, 2.82), (-.42, -.38, 2.95)], .02, leaves=4, L=.08)
    for x, y, z, l in ((-.72, -.41, 2.96, .27), (-.60, -.35, 2.91, .19), (-.50, -.36, 2.88, .30), (-.64, -.39, 2.84, .22)):
        vine(P, [(x, y, z), (x + .012, y - .02, z - l * .5), (x - .012, y, z - l)], .02, 2, 2, .07)
    wrap(P, [(-.30, -.335, 2.835), (-.57, -.30, 2.97)], [.08, .066], 1.6, .018, 9, leaves=0)
    P = Part('Antler_Vines_Left', 'Vines_And_Moss', (.25, -.32, 2.82), 'Antler_Left')
    vine(P, [(.76, -.35, 2.99), (.72, -.38, 2.84), (.60, -.36, 2.77), (.47, -.36, 2.82), (.41, -.37, 2.95)], .02, leaves=4, L=.08)
    for x, y, z, l in ((.75, -.35, 2.95, .28), (.62, -.33, 2.92, .20), (.51, -.34, 2.88, .22), (.68, -.37, 2.84, .24)):
        vine(P, [(x, y, z), (x - .012, y - .02, z - l * .5), (x + .012, y, z - l)], .02, 2, 2, .07)
    wrap(P, [(.30, -.33, 2.845), (.56, -.27, 2.98)], [.08, .066], 1.6, .018, 9, leaves=0)
    P = Part('Antler_Leaves_Right', 'Leaves_And_Flowers', (-.25, -.32, 2.82), 'Antler_Right')
    for p, d in (((-.84, -.42, 3.2), (-1, -.3, .5)), ((-.60, -.21, 3.38), (.9, -.2, .5)), ((-.77, -.16, 3.34), (-.8, 0, .7)), ((-.40, -.42, 3.13), (.8, -.3, .6)),
                 ((-.665, -.24, 3.2), (.8, -.4, .5)), ((-.76, -.39, 3.05), (-1, -.2, -.1)), ((-.40, -.41, 3.12), (-.8, -.2, .7))):
        leaf(P, p, d, (0, -1, .3), .13, .5)
    P = Part('Antler_Leaves_Left', 'Leaves_And_Flowers', (.25, -.32, 2.82), 'Antler_Left')
    for p, d in (((.885, -.33, 3.13), (1, -.2, .4)), ((.61, -.13, 3.38), (-.9, -.2, .5)), ((.80, -.07, 3.31), (.9, 0, .6)), ((.32, -.45, 3.1), (-.8, -.3, .6)),
                 ((.68, -.18, 3.18), (-.8, -.3, .4)), ((.79, -.34, 3.02), (.8, -.3, -.5)), ((.74, -.2, 3.42), (.8, -.2, .6))):
        leaf(P, p, d, (0, -1, .3), .13, .5)

    # ---- right arm (hangs)
    sR, eR, wR = (-.52, .02, 2.16), (-.71, .05, 1.72), (-.80, -.06, 1.26)
    P = Part('Right_Upper_Arm', 'Right_Arm_And_Hand', sR, 'Torso')
    limb(P, [sR, (-.65, .05, 1.95), eR], [.115, .115, .105])
    P = Part('Right_Forearm', 'Right_Arm_And_Hand', eR, 'Right_Upper_Arm')
    limb(P, [(-.70, .055, 1.78), (-.765, .02, 1.56), wR], [.115, .135, .08], twist=2.4)
    tube(P, [(-.70, .10, 1.80), (-.735, .16, 1.70), (-.74, .13, 1.58)], [.03, .055, .02], 'wood', 5, jit=.1)
    for a, b, c, r in (((-.77, .01, 1.50), (-.835, .02, 1.66), (-.84, .05, 1.86), .055), ((-.70, .11, 1.52), (-.74, .17, 1.66), (-.75, .19, 1.84), .05), ((-.80, -.07, 1.42), (-.83, -.10, 1.56), (-.80, -.11, 1.72), .045)):   # bark flaring at the elbow
        tube(P, [a, b, c], [r * .7, r, .012], 'wood', 5, jit=.08)
    P = Part('Right_Hand', 'Right_Arm_And_Hand', wR, 'Right_Forearm')
    tube(P, [(-.798, -.055, 1.30), (-.805, -.08, 1.17), (-.80, -.10, 1.03)], [.078, .105, .10], 'wood', 8, ridge=.08, jit=.05, flat=(.72, 1.12), up=(0, -1, 0))
    for x, dx, l in ((-.885, -.035, .27), (-.825, -.012, .31), (-.765, .012, .30), (-.712, .03, .25)):
        z = 1.05
        tube(P, [(x, -.10, z), (x + dx, -.125, z - l * .4), (x + dx * 1.3, -.165, z - l * .72), (x + dx * .7, -.215, z - l)], [.036, .038, .032, .013], 'wood', 6, jit=.07)
    tube(P, [(-.73, -.10, 1.17), (-.655, -.15, 1.09), (-.635, -.19, .99), (-.655, -.22, .90)], [.045, .042, .034, .013], 'wood', 6, jit=.07)
    P = Part('Right_Arm_Vines', 'Vines_And_Moss', eR, 'Right_Forearm')
    wrap(P, [(-.70, .055, 1.78), (-.765, .02, 1.56), wR], [.13, .15, .095], 1.9, .024, 24, .5, 4, .12, (.05, .95))
    vine(P, [(-.80, -.17, 1.36), (-.86, -.19, 1.27), (-.87, -.17, 1.13)], .018, 2, 3, .08)
    P = Part('Right_Upper_Arm_Sprouts', 'Leaves_And_Flowers', sR, 'Right_Upper_Arm')
    for p, d in (((-.80, .02, 1.83), (-.8, -.2, .9)), ((-.79, .06, 1.80), (-.9, .2, .1))):
        leaf(P, p, d, (0, -1, .2), .15, .5)
    tube(P, [(-.70, .03, 1.78), (-.80, .02, 1.85)], [.018, .01], 'vine', 4)

    # ---- left arm (reaches forward with the lantern)
    LX, LY = .86, -.66
    sL, eL, wL = (.52, .02, 2.16), (.70, .08, 1.76), (LX - .01, LY + .20, 1.53)
    P = Part('Left_Upper_Arm', 'Left_Arm_And_Hand', sL, 'Torso')
    limb(P, [sL, (.65, .07, 1.96), eL], [.115, .115, .11])
    P = Part('Left_Forearm', 'Left_Arm_And_Hand', eL, 'Left_Upper_Arm')
    limb(P, [(.69, .10, 1.79), (.77, -.14, 1.69), wL], [.12, .135, .08], twist=2.4)
    tube(P, [(.68, .12, 1.88), (.70, .20, 1.78), (.72, .10, 1.67)], [.03, .06, .025], 'wood', 5, jit=.1)
    for a, b, c, r in (((.80, -.12, 1.66), (.85, .02, 1.75), (.83, .16, 1.88), .055), ((.72, -.05, 1.62), (.74, .10, 1.62), (.74, .26, 1.68), .05), ((.74, -.20, 1.76), (.75, -.04, 1.84), (.72, .08, 1.94), .045)):   # bark flaring at the elbow
        tube(P, [a, b, c], [r * .7, r, .012], 'wood', 5, jit=.08)
    P = Part('Left_Hand', 'Left_Arm_And_Hand', wL, 'Left_Forearm')
    tube(P, [(LX - .01, LY + .22, 1.535), (LX, LY + .11, 1.53), (LX, LY - .015, 1.515)], [.078, .10, .10], 'wood', 8, ridge=.08, jit=.05, flat=(.72, 1.18), up=(0, 0, 1))
    for i, dx in enumerate((-.095, -.032, .032, .095)):
        x = LX + dx
        tube(P, [(x, LY + .03, 1.545), (x, LY - .085, 1.525), (x, LY - .105, 1.42), (x, LY - .03, 1.352), (x, LY + .055, 1.375)],
             [.038, .043, .041, .036, .022], 'wood', 6, jit=.06)
    tube(P, [(LX - .09, LY + .13, 1.51), (LX - .125, LY + .05, 1.42), (LX - .07, LY + .02, 1.345), (LX + .0, LY + .0, 1.335)], [.045, .044, .038, .018], 'wood', 6, jit=.06)
    P = Part('Left_Arm_Vines', 'Vines_And_Moss', eL, 'Left_Forearm')
    wrap(P, [(.69, .10, 1.79), (.77, -.14, 1.69), wL], [.135, .15, .095], 2.0, .024, 24, .2, 4, .11, (.1, .97))
    for x, y, z, l in ((.74, -.10, 1.60, .22), (.82, -.32, 1.52, .16)):
        vine(P, [(x, y, z), (x + .015, y - .02, z - l * .5), (x, y, z - l)], .018, 2, 3, .07)
    P = Part('Left_Upper_Arm_Sprouts', 'Leaves_And_Flowers', sL, 'Left_Upper_Arm')
    tube(P, [(.72, .03, 1.85), (.80, .0, 1.93)], [.018, .01], 'vine', 4)
    leaf(P, (.80, .0, 1.92), (.6, -.2, 1), (0, -1, .2), .14, .5)
    leaf(P, (.80, .0, 1.91), (1, -.1, .1), (0, -1, .4), .12, .5)

    # ---- legs and root feet
    for s, nm in ((-1, 'Right'), (1, 'Left')):
        hip, knee, ank = (s * .17, .02, 1.36), (s * .27, -.06, .82), (s * .385, .0, .26)
        P = Part(f'{nm}_Thigh', 'Wooden_Legs_And_Roots', hip, 'Torso')
        limb(P, [hip, (s * .21, -.06, 1.1), knee], [.15, .16, .12], twist=s * 1.6)
        P = Part(f'{nm}_Shin', 'Wooden_Legs_And_Roots', knee, f'{nm}_Thigh')
        limb(P, [(s * .26, -.05, .88), (s * .325, -.04, .56), ank], [.125, .14, .125], twist=s * 1.8, strands=4)
        P = Part(f'{nm}_Root_Foot', 'Wooden_Legs_And_Roots', ank, f'{nm}_Shin')
        ax = V(ank)
        tube(P, [ax + V((0, 0, .10)), ax + V((0, 0, -.08)), ax + V((0, 0, -.26))], [.125, .15, .19], 'wood', 9, ridge=.14, jit=.06, floor=0)
        for k, (ang, L, r) in enumerate(((0, .35, .075), (42, .33, .07), (88, .33, .072), (135, .27, .06), (180, .30, .066), (228, .28, .06), (272, .27, .062), (318, .33, .07))):
            a = math.radians(ang + R.uniform(-9, 9))
            d = V((math.sin(a) * s, -math.cos(a), 0))
            bend = V((d.y, -d.x, 0)) * R.uniform(-.06, .06)
            L *= R.uniform(.92, 1.1)
            tube(P, [ax + d * .06 + V((0, 0, .06)), ax + d * .125 + V((0, 0, -.09)), ax + d * .21 + bend * .5 + V((0, 0, -.185)), ax + d * L + bend + V((0, 0, -.235))],
                 [r * .75, r, r * .85, .016], 'wood', 6, ridge=.1, jit=.07, floor=0)
            if k % 2 == 0:
                e = (d + V((d.y, -d.x, 0)) * .8 * (1 if k % 4 else -1)).normalized()
                q = ax + d * .2 + bend * .5 + V((0, 0, -.2))
                tube(P, [q, q + e * .10 + V((0, 0, -.02)), q + e * .18 + V((0, 0, -.045))], [.045, .034, .012], 'wood', 5, jit=.06, floor=0)
        P = Part(f'{nm}_Leg_Vines', 'Vines_And_Moss', knee, f'{nm}_Shin')
        for sg, ph, z0 in ((1, 2.2, .30), (-1, .4, .42)):   # two vines crossing on the shin
            wrap(P, [(s * .26, -.05, .88), (s * .325, -.04, .56), ank, (s * .39, 0, .10)], [.14, .155, .15, .235], s * sg * .95, .024, 14, ph * s, 2, .09, (z0, 1))

    # ---- shoulder moss, flowers, sprigs (follow the mantle)
    P = Part('Shoulder_Moss', 'Vines_And_Moss', (0, 0, 2.35), 'Cloak_Shoulders')
    for s in (-1, 1):
        for a, t, da, dt, b in ((86, .52, 36, .25, .06), (56, .64, 20, .22, .05), (40, .80, 14, .17, .042), (27, .94, 9, .14, .035), (122, .55, 20, .20, .045)):
            moss(P, mantle, s * a, t, da, dt, .03, b, 9)
        for a, t in ((95, .42), (80, .36), (110, .45), (68, .45)):
            p = mantle.at(s * a, t)
            for k in range(3):
                leaf(P, p + V((0, 0, .06)), V((s * R.uniform(.1, .9), R.uniform(-.5, .5), 1.1)), (0, -1, 0), R.uniform(.11, .17), .32, 'leaf' if k else 'moss')
    P = Part('Shoulder_Flowers', 'Leaves_And_Flowers', (0, 0, 2.35), 'Cloak_Shoulders')
    for a, t, r, col, o in ((-84, .50, .085, 'f_red', .11), (-62, .64, .082, 'f_yellow', .10), (-47, .80, .062, 'f_blue', .08), (-37, .88, .075, 'f_yellow', .08), (-56, .84, .05, 'f_blue', .06),
                            (80, .46, .062, 'f_yellow', .11), (66, .60, .078, 'f_red', .10), (52, .76, .082, 'f_blue', .09), (37, .88, .072, 'f_yellow', .08), (94, .68, .058, 'f_yellow', .10),
                            (108, .60, .06, 'f_blue', .09), (-108, .60, .066, 'f_red', .09), (72, .78, .045, 'f_pink', .07), (-74, .76, .045, 'f_pink', .07)):
        flower(P, mantle.at(a, t) + mantle.nrm(a, t) * o, mantle.nrm(a, t) + V((0, -.25, .15)), r * .88, col)
    for x, y, h in ((.50, .02, .10), (.56, .06, .13), (.45, .08, .08), (-.55, .08, .10)):   # red-tipped sprigs
        p = V((x, y, 2.36))
        q = p + V((x * .12, 0, h))
        tube(P, [p, q], [.013, .009], 'vine', 4)
        lathe(P, q - V((0, 0, .01)), (0, 0, 1), [(.012, 0), (.026, .02), (.01, .048)], 'f_red', 5)

    P = Part('Cloak_Back_Vines', 'Vines_And_Moss', (0, .2, 2.35), 'Cloak_Back')
    def on_cape(a, t, o=.055):
        return cape.at(a, t) + cape.nrm(a, t) * o
    def on_mantle(a, t, o=.06):
        return mantle.at(a, t) + mantle.nrm(a, t) * o
    vine(P, [on_mantle(-132, .65), on_mantle(-140, .95), on_cape(-148, .42), on_cape(-142, .52), on_cape(-151, .66), on_cape(-147, .78)], .02, 3, 10, .105, (0, 1, 0), .1)
    vine(P, [on_mantle(130, .7), on_mantle(138, 1.0), on_cape(143, .43), on_cape(139, .52)], .02, 3, 6, .10, (0, 1, 0), .1)
    moss(P, cape, 149, .66, 9, .10, .02, .035, 9)
    moss(P, cape, 146, .80, 6, .07, .02, .03, 6)
    moss(P, cape, 118, .74, 7, .10, .02, .035, 7)

    P = Part('Robe_Moss', 'Vines_And_Moss', (0, 0, 1.5), 'Robe_Green')
    for a, t, da, dt, b in ((-46, .30, 17, .15, .045), (-34, .14, 13, .11, .035), (42, .10, 15, .13, .045), (77, .56, 24, .13, .045), (60, .27, 14, .10, .04), (-54, .71, 12, .10, .04)):
        moss(P, robe, a, t, da, dt, .03, b, 9)
    vine(P, [robe.at(-24, .05) + V((0, -.09, 0)), robe.at(-28, .2) + V((0, -.09, 0)), robe.at(-36, .42) + V((0, -.08, 0))], .02, 3, 4, .09)
    vine(P, [robe.at(30, .02) + V((0, -.09, .05)), robe.at(34, .25) + V((0, -.07, 0)), robe.at(40, .45) + V((0, -.07, 0))], .02, 3, 4, .09)
    P = Part('Robe_Flowers', 'Leaves_And_Flowers', (0, 0, 1.5), 'Robe_Green')
    for a, t, r, col in ((38, .06, .066, 'f_blue'), (50, .13, .05, 'f_red'), (30, .17, .045, 'f_yellow')):
        flower(P, robe.at(a, t) + robe.nrm(a, t) * .095, robe.nrm(a, t) + V((0, -.2, .1)), r, col)

    # ---- mushrooms (stems start inside the cloth)
    P = Part('Mushrooms_Right', 'Mushrooms', (-.4, -.2, 1.3), 'Robe_Green')
    for a, t, h, r in ((-52, .27, .13, .105), (-38, .36, .07, .062), (-62, .39, .07, .06), (-53, .73, .10, .08), (-45, .64, .05, .05)):
        mushroom(P, robe, a, t, h, r)
    P = Part('Mushrooms_Left', 'Mushrooms', (.45, -.1, 1.1), 'Robe_Green')
    for a, t, h, r in ((76, .50, .16, .115), (93, .60, .09, .08), (61, .61, .08, .07)):
        mushroom(P, robe, a, t, h, r)

    # ---- lantern (own object, pivots on the bar inside the fist)
    C = V((LX, LY, 0))
    up = (0, 0, 1)
    P = Part('Lantern', 'Lantern', (LX, LY, 1.42), 'Left_Hand')
    tube(P, [C + V((-.135, 0, 1.42)), C + V((.135, 0, 1.42))], .018, 'metal', 6)
    for s in (-1, 1):
        tube(P, [C + V((s * .125, 0, 1.425)), C + V((s * .125, 0, 1.33)), C + V((s * .05, 0, 1.215))], .018, 'metal', 6)
    lathe(P, C, up, [(.045, 1.15), (.06, 1.17), (.06, 1.20), (.035, 1.235)], 'metal', 6)
    lathe(P, C, up, [(.165, 1.015), (.185, 1.03), (.18, 1.06), (.10, 1.125), (.055, 1.165)], 'metal', 6)
    lathe(P, C, up, [(.10, .575), (.13, .585), (.165, .625), (.165, .66), (.13, .68)], 'metal', 6)
    u = V(up).orthogonal().normalized()
    w = V(up).cross(u)
    for k in range(6):
        a = 2 * math.pi * k / 6
        d = u * math.cos(a) + w * math.sin(a)
        tube(P, [C + d * .125 + V((0, 0, .66)), C + d * .152 + V((0, 0, 1.03))], [.018, .018], 'metal', 4)
    P = Part('Lantern_Light', 'Lantern', (LX, LY, 1.42), 'Lantern')
    lathe(P, C, up, [(.112, .67), (.120, .76), (.127, .85), (.133, .94), (.140, 1.02)], 'glow', 6, shades=[1, 2, 2, 1])
    P = Part('Lantern_Vine', 'Vines_And_Moss', (LX, LY, 1.42), 'Lantern')
    wrap(P, [C + V((0, 0, 1.17)), C + V((0, 0, 1.03)), C + V((0, 0, .85)), C + V((0, 0, .66))], [.10, .175, .15, .16], 1.0, .018, 14, 2.4, 5, .085, (.05, 1),
         [C + V((.17, -.07, .60)), C + V((.16, -.08, .47))])
    vine(P, [C + V((.14, -.10, 1.05)), C + V((.175, -.12, .90)), C + V((.155, -.13, .74)), C + V((.17, -.11, .55))], .016, 2, 6, .08)


# ---------------------------------------------------------------- to Blender
GROUPS = ['Head_And_Hood', 'Wooden_Mask_And_Eyes', 'Antlers', 'Torso_And_Clothing', 'Left_Arm_And_Hand', 'Right_Arm_And_Hand',
          'Wooden_Legs_And_Roots', 'Outer_Cloak', 'Inner_Clothing', 'Vines_And_Moss', 'Leaves_And_Flowers', 'Mushrooms', 'Lantern']


def finish():
    top = bpy.data.collections.new(NAME)
    bpy.context.scene.collection.children.link(top)
    cols = {}
    for g in GROUPS:
        cols[g] = bpy.data.collections.new('AFG_' + g)
        top.children.link(cols[g])
    root = bpy.data.objects.new(NAME + '_Root', None)
    root.empty_display_size = .4
    top.objects.link(root)
    objs = {root.name: root}
    # exactly 3.5 studs tall, feet at zero
    zs = [v.z for p in PARTS.values() for v in p.v]
    k = 3.5 / (max(zs) - min(zs))
    z0 = min(zs)
    fix = lambda q: V((q.x * k, q.y * k, (q.z - z0) * k))
    for p in PARTS.values():
        o0 = fix(p.origin)
        me = bpy.data.meshes.new(p.name)
        mats = list(dict.fromkeys(MAT[c[0]] for c in p.c))
        for m in mats:
            me.materials.append(bpy.data.materials[m])
        bm = bmesh.new()
        uv = bm.loops.layers.uv.new('UVMap')
        vs = [bm.verts.new(fix(v) - o0) for v in p.v]
        for f, (col, s) in zip(p.f, p.c):
            try:
                face = bm.faces.new([vs[i] for i in f])
            except ValueError:
                continue
            face.material_index = mats.index(MAT[col])
            q = ((min(s, 3) + .5) / 4, (KEYS.index(col) + .5) / len(KEYS))
            for l in face.loops:
                l[uv].uv = q
        bm.normal_update()
        bmesh.ops.triangulate(bm, faces=bm.faces[:], quad_method='SHORT_EDGE')
        bmesh.ops.dissolve_degenerate(bm, dist=1e-5, edges=bm.edges[:])
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
        loose = [v for v in bm.verts if not v.link_faces]
        bmesh.ops.delete(bm, geom=loose, context='VERTS')
        bm.to_mesh(me)
        bm.free()
        me.shade_flat()
        ob = bpy.data.objects.new(p.name, me)
        cols[p.group].objects.link(ob)
        ob['_o'] = tuple(o0)
        objs[p.name] = ob
    for p in PARTS.values():
        ob = objs[p.name]
        par = objs[p.parent]
        ob.parent = par
        ob.location = V(ob['_o']) - (V(par['_o']) if '_o' in par else V())
    for ob in objs.values():
        if '_o' in ob:
            del ob['_o']
    bpy.context.view_layer.update()
    return objs


def export_fbx():
    bpy.ops.object.select_all(action='DESELECT')
    for o in bpy.data.collections[NAME].all_objects:
        o.select_set(True)
    bpy.context.view_layer.objects.active = bpy.data.objects[NAME + '_Root']
    bpy.ops.export_scene.fbx(filepath=os.path.join(OUT, NAME + '.fbx'), use_selection=True, object_types={'EMPTY', 'MESH'},
                             axis_forward='-Z', axis_up='Y', apply_scale_options='FBX_SCALE_ALL', mesh_smooth_type='FACE',
                             use_mesh_modifiers=True, bake_anim=False, path_mode='COPY', embed_textures=True)
    bpy.ops.object.select_all(action='DESELECT')


clean()
make_materials()
build()
OBJS = finish()
tris = {n: len(o.data.polygons) for n, o in OBJS.items() if o.type == 'MESH'}
result = {'tris': sum(tris.values()), 'objects': len(tris), 'top': sorted(tris.items(), key=lambda x: -x[1])[:12]}
