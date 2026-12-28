"""Builds the Humanoid Harpy. Faces -Y, character's left = +X, 1.5 studs tall.
Modelled in units of 100 px of the reference sheet (measured on it) and scaled at the end.
Colours: one small texture with a gradient per row; every vertex carries its place in the gradient.
Running it again replaces only the Harpy_Humanoid collection."""
import bpy, bmesh, math, os, random
from mathutils import Vector as V
from mathutils.bvhtree import BVHTree

OUT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\Harpy_Humanoid"
NAME = 'Harpy_Humanoid'
ROOT = 'Harpy_Root'
HEIGHT = 1.5
R = random.Random(5)

# ---------------------------------------------------------------- palette: gradient stops from dark to light
PAL = {
    'skin':    ('75488a', 'a077b2', 'c79dcd', 'e0c0e2'),
    'foot':    ('4e3166', '734c8b', '9468a8', 'b185c0'),
    'hair':    ('1c1828', '35204c', '53306d', '846099'),
    'feather': ('1f182d', '382152', '56317a', '85569f'),
    'slate':   ('191723', '2a2638', '40384f', '5d5069'),
    'claw':    ('0f0d15', '1c1826', '2e283c', '4c4460'),
    'eye':     ('07060a', '0c0a10', '15111c', '3a2150'),
    'gold':    ('1a0e02', 'a86400', 'f0a90c', 'ffdc55'),
    'white':   ('e8e4ee', 'f4f1f8', 'ffffff', 'ffffff'),
}
MAT = {'skin': 'HH_Skin', 'foot': 'HH_Skin', 'hair': 'HH_Hair', 'feather': 'HH_Feathers', 'slate': 'HH_Feathers', 'claw': 'HH_Talons',
       'eye': 'HH_Eyes', 'gold': 'HH_Eyes', 'white': 'HH_Eyes'}
KEYS = list(PAL)
PX, W = 8, 128
H = len(KEYS) * PX


def clean():
    c = bpy.data.collections.get(NAME)
    if c:
        for o in list(c.all_objects):
            bpy.data.objects.remove(o, do_unlink=True)
        for k in list(c.children_recursive):
            bpy.data.collections.remove(k)
        bpy.data.collections.remove(c)
    for m in list(bpy.data.meshes):
        if m.users == 0:
            bpy.data.meshes.remove(m)
    for blocks in (bpy.data.materials, bpy.data.images):
        for b in list(blocks):
            if b.name.startswith('HH_'):
                blocks.remove(b)


def make_materials():
    img = bpy.data.images.new('HH_Palette', W, H)
    px = [0.0] * (W * H * 4)
    for r, k in enumerate(KEYS):
        st = [[int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)] for h in PAL[k]]
        for x in range(W):
            t = min(max((x - 4) / (W - 9), 0), 1) * 3
            i = min(int(t), 2)
            c = [a + (b - a) * (t - i) for a, b in zip(st[i], st[i + 1])] + [1.0]
            for y in range(r * PX, r * PX + PX):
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
        t.location = (-350, 200)
        nt.links.new(t.outputs['Color'], b.inputs['Base Color'])
        b.inputs['Roughness'].default_value = {'HH_Eyes': .45, 'HH_Talons': .4}.get(n, .72)
        b.inputs['Specular IOR Level'].default_value = .25


# ---------------------------------------------------------------- helpers
PARTS = {}


class Part:
    """One mesh object; its origin is the joint it rotates on. sharp = angle above which edges stay hard."""
    def __init__(self, name, group, origin=(0, 0, 0), parent=None, sharp=24):
        self.name, self.group, self.origin, self.parent, self.sharp = name, group, V(origin), parent, sharp
        self.v, self.u, self.f, self.c, self.n = [], [], [], [], {}
        PARTS[name] = self

    def add(self, verts, us, faces, rows, jit=0.):
        """us = place of each vertex in the gradient; rows = palette row, one or one per face."""
        o = len(self.v)
        self.v += [V(p) for p in verts]
        self.u += us if isinstance(us, list) else [us] * len(verts)
        self.f += [[i + o for i in f] for f in faces]
        rows = rows if isinstance(rows, list) else [rows] * len(faces)
        self.c += [(r, R.uniform(-jit, jit)) for r in rows]


def lerp(a, b, t):
    return a + (b - a) * t


def step(a, b, x):
    t = min(max((x - a) / (b - a), 0), 1)
    return t * t * (3 - 2 * t)


def table(tab, z):
    """Linear interpolation in rows (z, a, b, c...) sorted by z."""
    if z <= tab[0][0]:
        return list(tab[0][1:])
    for a, b in zip(tab, tab[1:]):
        if z <= b[0]:
            t = (z - a[0]) / (b[0] - a[0])
            return [lerp(x, y, t) for x, y in zip(a[1:], b[1:])]
    return list(tab[-1][1:])


def curve(pts, ts):
    """Catmull-Rom through pts, read at the fractions ts."""
    p = [V(q) for q in pts]
    if len(p) == 2:
        return [p[0].lerp(p[1], t) for t in ts]
    p = [p[0] * 2 - p[1]] + p + [p[-1] * 2 - p[-2]]
    n = len(p) - 3
    out = []
    for x in ts:
        i = min(int(x * n), n - 1)
        t = x * n - i
        a, b, c, d = p[i:i + 4]
        out.append(.5 * ((2 * b) + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return out


def loft(P, rings, us, row, jit=0., caps=(True, True)):
    n, m = len(rings[0]), len(rings)
    f = [[i * n + k, i * n + (k + 1) % n, (i + 1) * n + (k + 1) % n, (i + 1) * n + k] for i in range(m - 1) for k in range(n)]
    if caps[0]:
        f.append(list(range(n))[::-1])
    if caps[1]:
        f.append([(m - 1) * n + k for k in range(n)])
    u = [x for r in us for x in (r if isinstance(r, list) else [r] * n)]
    P.add([p for r in rings for p in r], u, f, row, jit)


def oval(z, hw, yf, yb, n=16, e=2.0, cx=0.):
    out = []
    for k in range(n):
        a = 2 * math.pi * k / n
        s, c = math.sin(a), -math.cos(a)
        out.append(V((cx + math.copysign(abs(s) ** (2 / e), s) * hw, (yf + yb) / 2 + math.copysign(abs(c) ** (2 / e), c) * (yb - yf) / 2, z)))
    return out


def tube(P, pts, radii, row, us, n=8, up=(0, 0, 1), flat=1., m=None, limb=None, jit=0.):
    """m = resample along a smooth curve; limb = (first, last) rings to use of a longer limb, with round normals to the very end."""
    if m:
        ts = [i / (m - 1) for i in range(m)]
        k = len(radii) - 1
        tab = [(i / k, r) for i, r in enumerate(radii)]
        ut = [(i / (len(us) - 1), u) for i, u in enumerate(us)] if isinstance(us, list) else None
        us = [table(ut, t)[0] for t in ts] if ut else us
        pts, radii = curve(pts, ts), [table(tab, t)[0] for t in ts]
    pts = [V(p) for p in pts]
    u, rings = V(up), []
    for i, (p, r) in enumerate(zip(pts, radii)):
        d = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
        u = u - d * u.dot(d)
        u = u.normalized() if u.length > 1e-4 else d.orthogonal().normalized()
        w = d.cross(u)
        rings.append([p + (u * math.cos(2 * math.pi * (k + .5) / n) * flat + w * math.sin(2 * math.pi * (k + .5) / n)) * r for k in range(n)])
    if limb:
        o = len(P.v)
        us = us if isinstance(us, list) else [us] * len(rings)
        rings, pts, us = rings[limb[0]:limb[1]], pts[limb[0]:limb[1]], us[limb[0]:limb[1]]
        P.n.update({o + i * n + k: (q - pts[i]).normalized() for i, r in enumerate(rings) for k, q in enumerate(r)})
    loft(P, rings, us if isinstance(us, list) else [us] * len(rings), row, jit)


HAIRP = [(0, .50), (.2, .82), (.42, 1), (.62, .92), (.78, .64), (.90, .33), (1, 0)]
LEAFP = [(0, .42), (.2, .74), (.42, .94), (.62, 1), (.76, .88), (.89, .48), (1, 0)]


def leaf(P, pts, w, t, nrm, row='feather', u=.6, tipu=0., back=None, backu=None, band=None, prof=LEAFP, ts=None, wrap=0., wide=False, jit=.045, edge=.13, drop=0.):
    """A strand of hair or a feather along a smooth curve: ridge in the middle, rounded outline, sharp tip.
    w = half width, t = height of the ridge, nrm = side it faces (vector or function of the point),
    u = shade, tipu = how much darker the tip gets, back = row of the underside, band = (row, from t) for the tip,
    wrap = 1 / radius of the surface it lies on, wide = two more edges across (hair)."""
    ts = ts or [p[0] for p in prof]
    pts = curve(pts, ts)
    m = len(pts)
    cs = [(-1, 0), (-.55, .72), (0, 1), (.55, .72), (1, 0), (0, -.45)] if wide else [(-1, 0), (0, 1), (1, 0), (0, -.45)]
    n, top = len(cs), len(cs) - 2
    v, us, f, rows = [], [], [], []
    bu = u - .15 if backu is None else backu
    for i in range(m - 1):
        d = (pts[i + 1] - pts[max(i - 1, 0)]).normalized()
        q = V(nrm(pts[i])) if callable(nrm) else V(nrm)
        q = (q - d * q.dot(d)).normalized()
        s = d.cross(q)
        k = table(prof, ts[i])[0]
        dark = tipu * step(.45, 1, ts[i])
        for a, b in cs:
            v.append(pts[i] + s * a * w * k + q * (b * t * (.35 + .65 * k) - wrap * (a * w * k) ** 2 / 2 - drop * a * a * min(1, 2 * k)))
            us.append((bu if b < 0 else u + (.08 if b == 1 else 0) - edge * abs(a) ** 2) - dark)
    v.append(pts[-1])
    us.append(u - tipu - edge * .5)
    for i in range(m - 1):
        on = band and ts[i] >= band[1] - 1e-6
        for k in range(n):
            l = (k + 1) % n
            f.append([i * n + k, i * n + l, (i + 1) * n + l, (i + 1) * n + k] if i < m - 2 else [i * n + k, i * n + l, len(v) - 1])
            rows.append((back or row) if k >= top else band[0] if on else row)
    f.append(list(range(n))[::-1])
    rows.append(row)
    P.add(v, us, f, rows, jit)


def shell(P, n, ztop, notch, tip, rad, out, row, u, light=.20, side=.22, dark=.0, phase=0., th=.03):
    """A layer of plumage: smooth cloth whose hem is cut in n leaves.
    notch, tip = heights of the hem (numbers or functions of the angle), rad(a, z) = point and normal of the body."""
    g = lambda x, a: x(a) if callable(x) else x
    cols = 4 * n
    cut = (0, .66, 1, .66)
    grid, us = [[] for _ in range(4)], [[] for _ in range(4)]
    for c in range(cols):
        a = 2 * math.pi * (c / 4 + phase) / n
        k = cut[c % 4]
        hem = lerp(g(notch, a), g(tip, a), k)
        shade = u - side * math.sin(a / 1) ** 2 * (1 if math.cos(a) > 0 else .6) - (.06 if math.cos(a) < 0 else 0)
        for r in range(3):
            t = r / 2
            z = lerp(ztop, hem, t)
            p, nn = rad(a, z)
            grid[r].append(p + nn * (lerp(out[0], out[1], t) + .012 * (k == 1) * (r > 0)))
            us[r].append(shade + light * (k - .5) * t - dark * t * t)
        p, nn = rad(a, hem + th)
        grid[3].append(p + nn * (out[1] - th * .9))
        us[3].append(shade - .35)
    loft(P, grid, us, row, .04, (False, False))


# ---------------------------------------------------------------- measures taken on the reference
TORSO = [(.96, .16, -.13, .18), (1.06, .29, -.21, .27), (1.20, .345, -.26, .31), (1.35, .318, -.262, .290), (1.50, .262, -.248, .240), (1.62, .250, -.258, .215), (1.75, .285, -.315, .218),
         (1.88, .302, -.325, .230), (2.00, .292, -.270, .230), (2.08, .235, -.215, .190), (2.15, .165, -.175, .145), (2.34, .135, -.165, .115)]
HC, HR = V((0, .0, 2.98)), V((.67, .755, .69))      # hair volume
WING = 1.22       # length of the feathers


def torso_at(a, z):
    hw, yf, yb = table(TORSO, z)
    c = math.cos(a)
    p = V((hw * math.sin(a), (yf + yb) / 2 - (yb - yf) / 2 * c, z))
    return p, V((math.sin(a) / hw, -c / ((yb - yf) / 2), 0)).normalized()


def hair_at(az, z, out=0.):
    a = math.radians(az)
    k = (z - HC.z) / HR.z
    r = math.sqrt(max(0, 1 - k * k)) if k > 0 else 1 - .13 * k * k
    n = V((math.sin(a), -math.cos(a), 0))
    return V((HC.x + HR.x * r * n.x, HC.y + HR.y * r * n.y, z)) + n * out


def hair_n(p):
    q = p - HC
    return V((q.x / HR.x ** 2, q.y / HR.y ** 2, max(q.z, 0) / HR.z ** 2 + .05)).normalized()


def wing_y(x):
    k = x - .255
    return .02 + .30 * k + .33 * k * k


def wing_n(x):
    return V((.30 + .66 * (x - .255), -1, 0)).normalized()     # towards the front


def on_wing(x, z, o=0.):
    """Point of the wing's surface; the arm lies on it. o = distance towards the front."""
    return V((x, wing_y(x), z)) + wing_n(x) * o


# the arm is the bone of the wing: shoulder, elbow, wrist, knuckles (x, z)
BONE = [(.255, 1.985), (.60, 2.035), (.885, 2.36), (.965, 2.475)]
_line = curve([(.155, 0, 1.965)] + [(x, 0, z) for x, z in BONE[:3]] + [(.99, 0, 2.51)], [i / 24 for i in range(25)])
ARM = [on_wing(p.x, p.z) for p in _line[5:19]]
ELBOW = 7


def bone_z(x):
    return table([(p.x, p.z) for p in ARM] + [(BONE[3][0], BONE[3][1]), (1.03, 2.565)], x)[0]


# ---------------------------------------------------------------- character
def build():
    # ---- torso: dark body under three layers of plumage
    P = Part('Torso', 'Torso', (0, .02, 1.30))
    loft(P, [oval(z, a, b, c, 18, 2.15) for z, a, b, c in TORSO[:11]], [.30, .30, .32, .32, .34, .36, .38, .38, .36, .30, .25], 'feather')
    P = Part('Neck', 'Torso', (0, -.02, 2.12), 'Torso', 60)
    loft(P, [oval(z, a, b, c, 12) for z, a, b, c in ((2.05, .155, -.18, .13), (2.17, .135, -.165, .115), (2.32, .12, -.16, .09))], [.10, .12, .14], 'feather')
    P = Part('Body_Feathers', 'Torso', (0, .02, 1.30), 'Torso', 30)
    front = lambda a: max(0, math.cos(a)) ** 2
    shell(P, 11, 1.72, lambda a: 1.41 - .03 * front(a), lambda a: 1.335 - .065 * front(a), torso_at, (.004, .050), 'feather', .62, .16, .20)
    shell(P, 12, 1.95, lambda a: 1.655 - .04 * front(a), lambda a: 1.585 - .055 * front(a), torso_at, (.006, .034), 'feather', .58, .14, .20, phase=.5)
    shell(P, 9, 2.10, lambda a: 1.99 - .02 * front(a), lambda a: 1.88 - .03 * front(a), torso_at, (.006, .036), 'feather', .76, .20, .16)
    # dark ruff that opens under the chin
    ruff = lambda a, z: (V((.0, -.02, z)) + V((math.sin(a) * 1.08, -math.cos(a), 0)) * lerp(.145, .30, step(2.22, 2.07, z)), V((math.sin(a), -math.cos(a), .5)).normalized())
    shell(P, 11, 2.235, 2.125, 2.065, ruff, (0, .012), 'feather', .24, .10, .04, th=.02)

    # ---- hips: long leaves on the sides, short ones over them
    P = Part('Hip_Feathers', 'Torso', (0, .02, 1.42), 'Torso')
    for s in (-1, 1):
        for az, z0, z1, out, w, u in ((42, 1.43, 1.20, .055, .085, .58), (64, 1.44, 1.165, .13, .095, .66), (88, 1.45, 1.17, .175, .095, .56), (112, 1.45, 1.18, .17, .095, .50), (138, 1.45, 1.17, .13, .095, .56),
                                      (54, 1.56, 1.385, .06, .062, .64), (74, 1.575, 1.37, .11, .070, .56), (96, 1.58, 1.375, .14, .072, .50), (120, 1.58, 1.38, .125, .072, .54), (146, 1.58, 1.36, .09, .075, .56)):
            a = math.radians(az) * s
            p, n = torso_at(a, z0)
            q, m = torso_at(a, z1)
            c, _ = torso_at(a, (z0 + z1) / 2)
            leaf(P, [p - n * .015, c + n * out * .42, q + m * out], w, .022, n + V((0, 0, .25)), 'feather', u, .18, ts=[0, .3, .6, .82, 1])

    head()
    hair()
    for s, nm in ((-1, 'Right'), (1, 'Left')):
        wing(s, nm)
        arm(s, nm)
        leg(s, nm)
    tail()


def tail():
    P = Part('Tail', 'Tail', (0, .24, 1.40), 'Torso')
    for k in (0, 8, 1, 7, 2, 6, 3, 5, 4):
        u = (k - 4) / 4
        b = V((.13 * u, .20, 1.42 - .02 * abs(u)))
        t = V((.57 * u, 1.13 - .30 * u * u, .80 + .10 * u * u))
        n = V((.55 * u, .48, .85)).normalized()
        o = n * (.016 * (4 - abs(k - 4)) * .5)
        mid = b.lerp(t, .5) + n * .035
        leaf(P, [b + o, mid + o, t + o], .095, .018, n, 'feather', .60 + .05 * (k % 2), .0, 'slate', .45, ('slate', .74), ts=[0, .3, .6, .74, .89, 1])
    for u, L, w in ((-.8, .42, .085), (.8, .42, .085), (-.42, .46, .09), (.42, .46, .09), (0, .50, .10)):       # coverts over the root
        n = V((.5 * u, .5, .85)).normalized()
        d = (V((.57 * u, 1.13 - .3 * u * u, .80)) - V((.13 * u, .20, 1.42))).normalized()
        b = V((.15 * u, .185, 1.475)) + n * (.045 - .02 * abs(u))
        leaf(P, [b, b + d * L * .5 + n * .02, b + d * L], w, .02, n, 'feather', .56, .12, ts=[0, .35, .65, .85, 1])


def head():
    P = Part('Head', 'Head_And_Face', (0, 0, 2.22), 'Torso', 80)
    prof = [(2.215, .05, -.42, -.26), (2.225, .13, -.485, -.20), (2.255, .215, -.535, -.12), (2.31, .305, -.567, -.02), (2.39, .388, -.588, .12), (2.49, .448, -.597, .26), (2.60, .485, -.602, .36),
            (2.72, .502, -.604, .43), (2.86, .505, -.602, .47), (3.02, .490, -.585, .48), (3.20, .44, -.53, .45), (3.38, .33, -.40, .36), (3.50, .17, -.22, .22)]
    n = 28
    loft(P, [oval(z, a, b, c, n, 2.12) for z, a, b, c in prof], [[(.56 if z < 2.24 else .70) + .06 * math.cos(2 * math.pi * k / n) for k in range(n)] for z, *_ in prof], 'skin')
    tree = BVHTree.FromPolygons(P.v, P.f)

    def on(x, z, o=0.):
        x = max(-.482, min(.482, x))
        h, m = tree.ray_cast(V((x, -2, z)), V((0, 1, 0)))[:2]
        m = m if m.y < 0 else -m
        return h + (m + V((0, -.5, 0))).normalized() * o

    def patch(P, pts, o, row, u, ks=(1, .5)):
        """Outline filled with rings towards its centre, all of them lying on the face. u = shade or function of (x, z)."""
        n = len(pts)
        cx, cz = sum(p[0] for p in pts) / n, sum(p[1] for p in pts) / n
        g = u if callable(u) else lambda x, z: u
        v, us = [on(x, z, -.012) for x, z in pts], [g(x, z) for x, z in pts]
        for k in ks:
            for x, z in pts:
                a, b = cx + (x - cx) * k, cz + (z - cz) * k
                v.append(on(a, b, o))
                us.append(g(a, b))
        v.append(on(cx, cz, o))
        us.append(g(cx, cz))
        f = []
        for i in range(n):
            j = (i + 1) % n
            f += [[r * n + i, r * n + j, r * n + n + j, r * n + n + i] for r in range(len(ks))] + [[len(ks) * n + i, len(ks) * n + j, len(v) - 1]]
        P.add(v, us, f, row)
    ell = lambda cx, cz, rx, rz, n=18: [(cx + rx * math.cos(2 * math.pi * k / n), cz + rz * math.sin(2 * math.pi * k / n)) for k in range(n)]

    # small nose that melts into the face
    P = Part('Nose', 'Head_And_Face', (0, -.6, 2.52), 'Head', 80)
    xs, zs = [-.075, -.045, -.022, 0, .022, .045, .075], [2.445, 2.475, 2.498, 2.522, 2.55, 2.60, 2.66, 2.73]
    v, us = [], []
    for z in zs:
        h = {2.445: 0, 2.475: .012, 2.498: .040, 2.522: .058, 2.55: .046, 2.60: .026, 2.66: .012, 2.73: 0}[z]
        for x in xs:
            g = math.exp(-(x / (.030 if z < 2.54 else .026)) ** 2)
            v.append(on(x, z, 0) + V((0, -h * g + (.004 if abs(x) > .07 or h == 0 else -.001), 0)))
            us.append(.76 + .10 * g * (h > .02) - (.16 * g if z < 2.51 else 0))
    n = len(xs)
    P.add(v, us, [[i * n + k, i * n + k + 1, i * n + n + k + 1, i * n + n + k] for i in range(len(zs) - 1) for k in range(n - 1)], 'skin')

    P = Part('Mouth', 'Head_And_Face', (0, -.6, 2.40), 'Head', 80)
    m = [(-.100, 2.404, .001), (-.07, 2.399, .005), (-.035, 2.3965, .0065), (0, 2.398, .006), (.035, 2.3965, .0065), (.07, 2.399, .005), (.100, 2.404, .001)]
    patch(P, [(x, z + h) for x, z, h in m] + [(x, z - h) for x, z, h in m[::-1]], .006, 'foot', .16)
    patch(P, [(-.04, 2.362), (0, 2.357), (.04, 2.362), (0, 2.368)], .004, 'skin', .52)

    for s, nm in ((-1, 'Right'), (1, 'Left')):
        cx, cz = .272, 2.695
        P = Part(f'{nm}_Eye', 'Head_And_Face', (s * cx, -.55, cz), 'Head', 80)
        lid = [(-.112, -.042), (-.130, -.005), (-.128, .040), (-.100, .095), (-.055, .132), (-.005, .152), (.055, .164), (.105, .160), (.140, .150), (.182, .180), (.170, .138), (.208, .118), (.182, .066),
               (.172, .020), (.150, -.020), (.124, -.066), (.150, -.092), (.112, -.104), (.108, -.142), (.080, -.108), (.036, -.122), (-.010, -.125), (-.050, -.112), (-.088, -.084)]
        patch(P, [(s * (cx + x), cz + z) for x, z in lid], .010, 'eye', .3, (1, .82, .6, .3))
        ix, iz = s * cx, cz - .016
        patch(P, ell(ix, iz, .094, .104), .016, 'gold', lambda x, z: .98 - .92 * step(iz - .055, iz + .098, z), (1, .75, .5, .25))
        patch(P, ell(ix, iz + .030, .037, .056, 14), .021, 'eye', 0)
        patch(P, ell(ix - .054, iz + .052, .025, .029, 12), .027, 'white', 1)
        patch(P, ell(ix + .040, iz - .058, .012, .012, 8), .022, 'white', 0)
        c = [(-.125, .118, .001), (-.085, .160, .004), (-.03, .188, .005), (.04, .203, .005), (.10, .204, .003), (.14, .198, .001)]       # crease above the lid
        k = len(c)
        v = [on(s * (cx + x), cz + z + h, .007) for x, z, h in c] + [on(s * (cx + x), cz + z - h, .007) for x, z, h in c]
        P.add(v, .26, [[i, i + 1, k + i + 1, k + i] for i in range(k - 1)], 'skin')
        P = Part(f'{nm}_Eyebrow', 'Head_And_Face', (s * .27, -.58, 2.94), 'Head', 80)
        patch(P, [(s * x, z) for x, z in ((.125, 2.890), (.128, 2.925), (.17, 2.955), (.24, 2.980), (.32, 2.990), (.40, 2.982), (.46, 2.955), (.40, 2.958), (.32, 2.957), (.24, 2.942), (.17, 2.913))], .014, 'hair', .48, (1, .6))
        # ear: rounded shell with a soft point
        P = Part(f'{nm}_Ear', 'Head_And_Face', (s * .47, .08, 2.66), 'Head', 80)
        rim = [(-.045, -.10), (-.005, -.145), (.050, -.130), (.095, -.065), (.125, .02), (.130, .10), (.105, .165), (.055, .150), (.0, .105), (-.045, .04)]
        Q = lambda y, z, o: V((s * (.505 + .12 * step(-.05, .13, y) + o), .075 + y, 2.665 + z))
        k = len(rim)
        v = [Q(y * .9, z * .95, -.07) for y, z in rim] + [Q(y, z, .0) for y, z in rim] + [Q(lerp(.035, y, .80), lerp(.0, z, .82), .012) for y, z in rim] + [Q(lerp(.035, y, .5), lerp(0, z, .55), -.022) for y, z in rim] + [Q(.03, 0, -.028)]
        us = [.55] * k + [.72] * k + [.80] * k + [.40] * k + [.34]
        P.add(v, us, [[r * k + i, r * k + (i + 1) % k, r * k + k + (i + 1) % k, r * k + k + i] for r in range(3) for i in range(k)] + [[3 * k + i, 3 * k + (i + 1) % k, 4 * k] for i in range(k)], 'skin')


def hair():
    P = Part('Hair_Base', 'Hair', (0, .05, 3.0), 'Head', 13)
    n = 18
    rings = [[HC + (hair_at(360 * k / n, z) - HC) * .97 for k in range(n)] for z in (3.655, 3.56, 3.40, 3.22)]
    for f, s, b in (((.80, .27), (.86, .10), (.92, -.05)), ((.62, .27), (.76, -.10), (.88, -.30)), ((.50, .27), (.60, -.12), (.70, -.52))):
        r = []
        for k in range(n):
            a = 2 * math.pi * k / n
            c = math.cos(a)
            q, h = f if c > .25 else s if c > -.25 else b
            r.append(HC + V((HR.x * math.sin(a) * q, -HR.y * c * q, h)))
        rings.append(r)
    loft(P, rings, [.5, .46, .40, .36, .32, .28, .22], 'hair')

    def strand(P, pts, w, u, tipu=.12, t=.05):
        """pts = (azimuth from the front, height, distance from the skull)."""
        leaf(P, [hair_at(*p) for p in pts], w, t, hair_n, 'hair', u, tipu, 'hair', max(.12, u - .22), None, HAIRP, None, 1.3, True, .13, .15, .045)

    def sweep(P, s, pts, w, u, face, tipu=.18, t=.055):
        """Wide lock given by points in space; from the middle on it turns its side to 'face', so its tip opens like a leaf."""
        z0, z1 = pts[0][2], pts[-1][2]
        fc = V(face).normalized()

        def nrm(p):
            k = step(z0, lerp(z0, z1, .6), p.z)
            return hair_n(p).lerp(V((s * fc.x, fc.y, fc.z)), k * .85)
        leaf(P, [(s * x, y, z) for x, y, z in pts], w, t, nrm, 'hair', u, tipu, 'hair', max(.12, u - .16), None, HAIRP, [0, .16, .32, .48, .64, .78, .9, 1], .6, True, .13, .15, .04)

    P = Part('Hair_Bangs', 'Hair', (0, -.4, 3.4), 'Head', 13)
    strand(P, [(-32, 3.66, .02), (-34, 3.46, .03), (-37, 3.16, .035), (-36, 2.90, .02)], .115, .66)
    strand(P, [(38, 3.66, .02), (24, 3.50, .03), (22, 3.20, .035), (36, 2.92, .02)], .135, .62)
    strand(P, [(14, 3.66, .01), (12, 3.48, .02), (12, 3.20, .025), (9, 2.94, .015)], .085, .70)
    strand(P, [(-26, 3.60, .01), (-22, 3.40, .02), (-14, 3.10, .02), (-5, 2.845, .02)], .085, .52)
    strand(P, [(-20, 3.67, .025), (-14, 3.50, .045), (-10, 3.18, .050), (8, 2.775, .02)], .185, .66)
    P = Part('Hair_Sides', 'Hair', (0, 0, 3.2), 'Head', 13)
    for s in (-1, 1):
        S = lambda pts, w, u, *a: strand(P, [(s * a_, z, o) for a_, z, o in pts], w, u, *a)
        S([(136, 3.45, .0), (132, 3.0, .0), (130, 2.62, .01), (128, 2.36, -.02), (122, 2.15, -.10)], .15, .40, .12)
        S([(116, 3.0, .0), (114, 2.70, -.03), (112, 2.42, -.10), (104, 2.19, -.17)], .12, .32, .10)             # behind the ear
        S([(74, 3.40, -.02), (76, 3.1, -.01), (80, 2.92, .0), (84, 2.80, .01)], .19, .42, .10)                                       # fills the temple
        S([(98, 3.45, -.01), (100, 3.15, .0), (104, 2.95, .01), (110, 2.80, .02)], .19, .40, .10)
        S([(76, 3.36, -.09), (76, 3.0, -.085), (73, 2.64, -.045), (63, 2.34, -.07), (45, 2.09, -.17)], .125, .54, .20)                 # long lock beside the face
        S([(64, 3.30, -.10), (64, 2.95, -.095), (61, 2.70, -.085), (50, 2.42, -.09)], .060, .46, .12)
        sweep(P, s, [(.56, .38, 3.35), (.60, .46, 2.98), (.58, .52, 2.76), (.60, .60, 2.65), (.70, .74, 2.60)], .16, .46, (.8, -.3, .1))
        sweep(P, s, [(.62, .10, 3.25), (.67, .18, 2.95), (.66, .27, 2.72), (.68, .33, 2.59), (.82, .44, 2.53)], .15, .48, (.75, -.65, .1))   # low flick
        sweep(P, s, [(.28, -.02, 3.63), (.60, .02, 3.38), (.68, .08, 3.06), (.72, .18, 2.88), (.87, .36, 2.80)], .175, .56, (.7, -.7, .15))
        sweep(P, s, [(.26, .02, 3.64), (.55, .10, 3.48), (.67, .19, 3.32), (.74, .28, 3.18), (.91, .46, 3.125)], .150, .54, (.6, -.7, .4))  # high flick
        sweep(P, s, [(.20, -.20, 3.64), (.47, -.40, 3.39), (.59, -.41, 3.10), (.67, -.29, 2.89), (.92, -.07, 2.80)], .185, .64, (.62, -.75, .15))   # big sweep in front of the ear
    P = Part('Hair_Back', 'Hair', (0, .5, 3.2), 'Head', 13)
    for s in (-1, 1):
        S = lambda pts, w, u, *a: strand(P, [(180 - s * a_, z, o) for a_, z, o in pts], w, u, *a)
        S([(60, 3.2, -.03), (56, 2.75, -.05), (54, 2.42, -.10), (52, 2.17, -.18)], .14, .38, .15)
        S([(38, 3.2, -.02), (37, 2.75, -.04), (36, 2.42, -.10), (37, 2.16, -.20)], .14, .46, .15)
        S([(18, 3.2, -.02), (18, 2.75, -.03), (18, 2.42, -.10), (21, 2.18, -.20)], .14, .38, .15)
        S([(52, 3.62, .01), (50, 3.40, .035), (48, 3.04, .05), (52, 2.80, .07), (60, 2.66, .15)], .175, .50, .25)
        S([(76, 3.62, .01), (73, 3.38, .035), (70, 3.05, .05), (70, 2.84, .07), (76, 2.70, .13)], .175, .54, .22)
        S([(26, 3.65, .02), (27, 3.42, .045), (26, 3.05, .055), (28, 2.78, .06), (36, 2.63, .13)], .175, .58, .22)
    strand(P, [(180, 3.2, .0), (180, 2.75, -.01), (180, 2.40, -.08), (180, 2.07, -.21)], .17, .52, .15)
    strand(P, [(180, 3.665, .03), (180, 3.42, .065), (180, 2.98, .075), (180, 2.59, .03)], .185, .60, .1, .06)
    P = Part('Hair_Cowlick', 'Hair', (0, -.10, 3.62), 'Head')
    leaf(P, [(-.02, -.08, 3.58), (-.035, -.10, 3.73), (.05, -.06, 3.86), (.21, .02, 3.90)], .072, .035, (-.55, -.75, .5), 'hair', .55, .2, prof=[(0, .75), (.2, .95), (.42, 1), (.62, .85), (.78, .6), (.9, .33), (1, 0)], wide=True)

    # ---- owl tufts: leaves opening from one root, like a small wing
    for s, nm in ((-1, 'Right'), (1, 'Left')):
        P = Part(f'{nm}_Head_Tuft', 'Head_Tufts', (s * .42, -.18, 3.42), 'Head')
        n = V((.62, -.72, .30)).normalized()
        for tip, b, w, u, o, bend in (((.74, .39, 4.02), (.42, -.17, 3.44), .108, .74, 0, .035), ((.83, .34, 3.72), (.46, -.16, 3.42), .062, .56, .018, -.03), ((.765, .17, 3.49), (.46, -.17, 3.39), .055, .50, .030, -.03),
                                      ((.54, .04, 3.81), (.40, -.20, 3.46), .055, .60, .022, .02), ((.70, .13, 3.72), (.44, -.21, 3.40), .060, .70, .042, .0), ((.60, -.02, 3.60), (.44, -.23, 3.38), .048, .62, .058, -.01)):
            b, t = V(b), V(tip)
            d = t - b
            side = d.normalized().cross(n)
            pts = [b, b + d * .5 - side * bend, t]
            leaf(P, [(s * (p.x + n.x * o), p.y + n.y * o, p.z + n.z * o) for p in pts], w, .028, (s * n.x, n.y, n.z), 'feather', u, .10, 'feather', .30, jit=.08)


# long feathers: x of the root on the arm and tip (x, z), from the hand to the shoulder
FLIGHT = [(1.000, (1.33, 3.20)), (.990, (1.50, 3.04)), (.975, (1.595, 2.81)), (.950, (1.59, 2.555)), (.915, (1.50, 2.315)), (.860, (1.365, 2.10)), (.790, (1.21, 1.925)), (.715, (1.05, 1.795)),
          (.640, (.90, 1.705)), (.560, (.76, 1.65)), (.480, (.635, 1.62)), (.400, (.525, 1.61)), (.330, (.425, 1.63))]


def wing(s, nm):
    """Feathers that grow from the arm itself: the long ones from the hand, the rest from the forearm and the upper arm."""
    M = lambda p: V((s * p.x, p.y, p.z))
    tipP = Part(f'{nm}_Wing_Hand', 'Wings', M(ARM[-1]), f'{nm}_Hand')
    midP = Part(f'{nm}_Wing_Forearm', 'Wings', M(ARM[ELBOW]), f'{nm}_Forearm')
    topP = Part(f'{nm}_Wing_Shoulder', 'Wings', M(ARM[0]), f'{nm}_Upper_Arm')
    part = lambda x: tipP if x > .88 else midP if x > ARM[ELBOW].x else topP

    def feather(P, b, tip, w, o, face, row, u, sag=.05, band=None, back=None, backu=None, tipu=.0, ts=None, o1=None):
        """b, tip = (x, z); o, o1 = distance from the wing's surface at the root and at the tip."""
        b, e = V((b[0], 0, b[1])), V((tip[0], 0, tip[1]))
        d = e - b
        side = V((d.z, 0, -d.x)) * sag * lerp(-1, 1, step(3.0, 2.3, tip[1]))
        o1 = o if o1 is None else o1
        pts = [M(on_wing(p.x, p.z, lerp(o, o1, k))) for p, k in ((b, 0), (b + d * .33 - side, .5), (b + d * .67 - side, 1), (e, 1))]
        leaf(P, pts, w * (1 + .5 * (WING - 1)), .018, lambda p: M(wing_n(abs(p.x)) * face), row, u, tipu, back, backu, band, ts=ts)
    # sleeve: plumage over the back half of the arm; its front half stays inside the arm
    m = len(ARM)
    back = [M(p - wing_n(p.x) * .034) for p in ARM]
    ring = [.112, .116, .116, .113, .108, .102, .098, .097, .097, .094, .088, .083, .080, .078]
    us = [.62 + .05 * (i % 2) for i in range(m)]
    e = ELBOW          # faceted like the feathers; the halves overlap at the elbow
    tube(topP, back[:e + 2], ring[:e + 2], 'feather', us[:e + 2], 12)
    tube(midP, back[e:], ring[e:], 'feather', us[e:], 12)
    w, k = ARM[-1], V((BONE[3][0], 0, BONE[3][1]))
    ax = V((k.x - w.x, 0, k.z - w.z)).normalized()
    hand = [V((w.x, 0, w.z)) - ax * .03, V((w.x, 0, w.z)) + ax * .03, k, k + ax * .05, k + ax * .09]
    tube(tipP, [M(on_wing(p.x, p.z, -.036)) for p in hand], [.070, .080, .086, .062, .02], 'feather', [.62, .64, .66, .64, .60], 12)
    root = lambda i: V((FLIGHT[i][0], 0, bone_z(FLIGHT[i][0])))
    far = lambda i: root(i).lerp(V((FLIGHT[i][1][0], 0, FLIGHT[i][1][1])), WING)
    n = len(FLIGHT)
    for i in range(n):
        b, e = root(i), far(i)
        feather(part(b.x), (b.x, b.z), (e.x, e.z), .086 if i < 7 else .078, -.012 - .004 * (i % 2), 1, 'feather', .50 + .05 * (i % 2), band=('slate', .76), back='slate', backu=.62 + .08 * (i % 2))
    for i in range(n - 1):
        b, e = root(i).lerp(root(i + 1), .5), far(i).lerp(far(i + 1), .5)
        P, d = part(b.x), (e - b).normalized()
        q = b.lerp(e, .52)
        # front: two layers that come out from under the arm, so the skin ends in feathers
        feather(P, (b.x, b.z), (q.x, q.z), .070, .012, 1, 'feather', .58 - .04 * (i % 2), tipu=.06, back='feather', backu=.3, ts=[0, .35, .65, .87, 1])
        q = b.lerp(e, .30) if i > 3 else b + d * .30
        feather(P, (b.x, b.z), (q.x, q.z), .064, .052, 1, 'feather', .70 - .06 * (i % 2), tipu=.10, back='feather', backu=.3, ts=[0, .4, .7, .88, 1], o1=.030)
        # back: three layers that also cover the arm
        q = b.lerp(e, .55)
        feather(P, (b.x, b.z), (q.x, q.z), .074, -.042, -1, 'feather', .66 - .04 * (i % 2), tipu=.06, back='feather', backu=.3, ts=[0, .35, .65, .87, 1])
        q = b.lerp(e, .34)
        feather(P, (b.x, b.z), (q.x, q.z), .074, -.075, -1, 'feather', .74 - .04 * (i % 2), tipu=.06, back='feather', backu=.3, ts=[0, .4, .7, .88, 1], o1=-.055)


def arm(s, nm):
    M = lambda p: V((s * p[0], p[1], p[2]))
    ring = [.112, .116, .116, .113, .108, .102, .098, .097, .097, .094, .088, .081, .075, .072]
    m = len(ARM)
    P = Part(f'{nm}_Upper_Arm', 'Arms_And_Hands', M(ARM[0]), 'Torso', 80)
    tube(P, [M(p) for p in ARM], ring, 'skin', [.60, .64, .68] + [.70] * (m - 3), 12, limb=(0, ELBOW + 1))
    P = Part(f'{nm}_Forearm', 'Arms_And_Hands', M(ARM[ELBOW]), f'{nm}_Upper_Arm', 80)
    e, h = ARM[ELBOW], (ARM[ELBOW + 1] - ARM[ELBOW]).normalized() * .093
    tube(P, [M(e - h), M(e - h * .7), M(e), M(e + h * .7)], [.02, .066, .093, .066], 'skin', .70, 10)          # ball inside the joint
    tube(P, [M(p) for p in ARM], ring, 'skin', [.70] * m, 12, limb=(ELBOW, m))
    a = (ARM[-1] - ARM[-2]).normalized()
    tube(P, [M(ARM[-1] - a * .004), M(ARM[-1] + a * .028), M(ARM[-1] + a * .052), M(ARM[-1] + a * .062)], [.0715, .066, .046, .02], 'skin', .70, 12)

    # ---- hand: a plain ball at the front edge, where the long feathers start
    P = Part(f'{nm}_Hand', 'Arms_And_Hands', M(ARM[-1]), f'{nm}_Forearm', 80)
    w, k = ARM[-1], V((BONE[3][0], 0, BONE[3][1]))
    ax = V((k.x - w.x, 0, k.z - w.z)).normalized()
    c, R, n = V((w.x, 0, w.z)) + ax * .080, .122, 10
    a = [math.pi * i / n for i in range(n + 1)]
    tube(P, [M(on_wing(p.x, p.z, .040)) for p in (c - ax * R * math.cos(x) for x in a)], [max(.004, R * math.sin(x)) for x in a], 'skin', .72, 16)


def leg(s, nm):
    M = lambda p: V((s * p[0], p[1], p[2]))
    T = [(.60, .235, .075, .085), (.70, .240, .025, .125), (.79, .245, -.010, .170), (.90, .245, -.035, .192), (1.04, .235, -.015, .212), (1.18, .200, .025, .200), (1.27, .17, .03, .15)]

    def thigh(a, z):
        cx, cy, r = table(T, z)
        n = V((math.sin(a), -math.cos(a), 0))
        return M(V((cx, cy, z)) + V((n.x * r, n.y * r * 1.05, 0))), M(n)
    P = Part(f'{nm}_Thigh', 'Legs', M((.20, .02, 1.18)), 'Torso', 30)
    loft(P, [[thigh(2 * math.pi * k / 14, z)[0] for k in range(14)] for z, *_ in T[1:]], [.10, .20, .32, .38, .38, .34], 'feather')
    shell(P, 8, 1.00, .765, .625, thigh, (.004, .046), 'feather', .52, .20, .10, .26)
    shell(P, 7, 1.20, .985, .875, thigh, (-.01, .030), 'feather', .58, .18, .14, .04, .5)

    P = Part(f'{nm}_Shin', 'Legs', M((.235, .06, .72)), f'{nm}_Thigh', 45)
    kn, he = V((.235, .05, .76)), V((.215, .315, .50))
    tube(P, [M(kn), M((.235, .16, .69)), M((.225, .25, .60)), M(he)], [.100, .092, .084, .082], 'foot', [.36, .52, .58, .62], 10, m=7)
    P = Part(f'{nm}_Foot', 'Legs', M(he), f'{nm}_Shin', 45)
    pad = V((.225, .285, .335))
    tube(P, [M(he + V((0, -.035, .050))), M(he + V((0, .01, .02))), M(he + V((0, .005, -.06))), M(he.lerp(pad, .55)), M(pad + V((0, 0, .02))), M(pad + V((0, -.005, -.05)))], [.074, .082, .080, .080, .092, .066], 'foot', [.55, .62, .62, .66, .70, .62], 10, (1, 0, 0), 1.12)
    C = Part(f'{nm}_Talons', 'Legs', M(he), f'{nm}_Foot', 45)
    for a, L in ((-1, .82), (0, 1.0), (1, .82)):
        x = a * .150
        g = lambda k, y, z: pad + V((x * k, y, z))
        tube(P, [M(g(.30, .0, .01)), M(g(.62, -.025, -.07)), M(g(.95, -.05, -.150 * L)), M(g(1.08, -.050, -.205 * L)), M(g(1.09, -.046, -.220 * L))], [.054, .050, .047, .050, .036], 'foot', [.60, .70, .76, .82, .74], 8)
        q = [g(1.08, -.050, -.195 * L), g(1.15, -.062, -.245 * L), g(1.18, -.048, -.295 * L), g(1.17, -.005, -.335 * L)]
        tube(C, [M(p) for p in q], [.041, .039, .025, .003], 'claw', [.62, .50, .36, .25], 8, m=6)
    tube(P, [M(he + V((0, y, z))) for y, z in ((.02, -.01), (.10, .035), (.165, .062), (.205, .070), (.215, .070))], [.064, .054, .049, .047, .030], 'foot', [.60, .62, .66, .70, .62], 8)
    tube(C, [M(he + V((0, y, z))) for y, z in ((.19, .068), (.24, .076), (.285, .062), (.318, .020))], [.038, .036, .023, .003], 'claw', [.62, .50, .36, .25], 8, m=6)


# ---------------------------------------------------------------- to Blender
GROUPS = ['Head_And_Face', 'Hair', 'Head_Tufts', 'Torso', 'Arms_And_Hands', 'Wings', 'Legs', 'Tail']


def finish():
    top = bpy.data.collections.new(NAME)
    bpy.context.scene.collection.children.link(top)
    cols = {}
    for g in GROUPS:
        cols[g] = bpy.data.collections.new('HH_' + g)
        top.children.link(cols[g])
    root = bpy.data.objects.new(ROOT, None)
    root.empty_display_size = .15
    top.objects.link(root)
    objs = {ROOT: root}
    zs = [v.z for p in PARTS.values() for v in p.v]
    k, z0 = HEIGHT / (max(zs) - min(zs)), min(zs)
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
        for f, (row, du) in zip(p.f, p.c):
            try:
                face = bm.faces.new([vs[i] for i in f])
            except ValueError:
                continue
            face.material_index = mats.index(MAT[row])
            face.smooth = True
            for l, i in zip(face.loops, f):
                l[uv].uv = ((4.5 + min(max(p.u[i] + du, 0), 1) * (W - 9)) / W, (KEYS.index(row) + .5) / len(KEYS))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
        if p.name in ('Mouth', 'Nose') or p.name.endswith(('_Eye', '_Eyebrow')):    # open patches: always look forwards
            bmesh.ops.reverse_faces(bm, faces=[f for f in bm.faces if f.normal.y > .3])
        bmesh.ops.triangulate(bm, faces=bm.faces[:], quad_method='SHORT_EDGE')
        bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context='VERTS')
        bm.to_mesh(me)
        bm.free()
        me.set_sharp_from_angle(angle=math.radians(p.sharp))
        if p.n:
            me.normals_split_custom_set_from_vertices([tuple(p.n.get(i, (0, 0, 0))) for i in range(len(me.vertices))])
        ob = bpy.data.objects.new(p.name, me)
        cols[p.group].objects.link(ob)
        objs[p.name] = ob
    for p in PARTS.values():
        par = PARTS.get(p.parent)
        objs[p.name].parent = objs[p.parent] if par else root
        objs[p.name].location = fix(p.origin) - (fix(par.origin) if par else V())
    bpy.context.view_layer.update()
    return objs


def export_fbx():
    bpy.ops.object.select_all(action='DESELECT')
    for o in bpy.data.collections[NAME].all_objects:
        o.select_set(True)
    bpy.context.view_layer.objects.active = bpy.data.objects[ROOT]
    bpy.ops.export_scene.fbx(filepath=os.path.join(OUT, NAME + '.fbx'), use_selection=True, object_types={'EMPTY', 'MESH'},
                             axis_forward='-Z', axis_up='Y', apply_scale_options='FBX_SCALE_ALL', mesh_smooth_type='FACE',
                             use_mesh_modifiers=True, bake_anim=False, path_mode='COPY', embed_textures=True)
    bpy.ops.object.select_all(action='DESELECT')


clean()
make_materials()
build()
OBJS = finish()
tris = {n: len(o.data.polygons) for n, o in OBJS.items() if o.type == 'MESH'}
co = [o.matrix_world @ V(c) for o in OBJS.values() if o.type == 'MESH' for c in o.bound_box]
result = {'tris': sum(tris.values()), 'objects': len(tris), 'top': sorted(tris.items(), key=lambda x: -x[1])[:8],
          'min': [round(min(c[i] for c in co), 3) for i in range(3)], 'max': [round(max(c[i] for c in co), 3) for i in range(3)]}
