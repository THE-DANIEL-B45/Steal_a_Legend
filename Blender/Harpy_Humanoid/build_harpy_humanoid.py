"""Builds the Humanoid Harpy. Faces -Y, character's left = +X, 1.5 studs tall.
Modelled in units of 100 px of the reference sheet and scaled at the end.
Running it again replaces only the Harpy_Humanoid collection."""
import bpy, bmesh, math, os, random
from mathutils import Vector as V
from mathutils.bvhtree import BVHTree

OUT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\Harpy_Humanoid"
NAME = 'Harpy_Humanoid'
ROOT = 'Harpy_Root'
HEIGHT = 1.5
LEAN = .07          # forward lean of everything above the hips
R = random.Random(7)

# ---------------------------------------------------------------- palette
PAL = {  # 4 shades each: 0 dark .. 3 light
    'skin':  ('9b7db2', 'ad90c2', 'bda2d0', 'c9b0da'),
    'foot':  ('6d5085', '7c5e95', '8a6ca3', '987ab0'),
    'hair':  ('33214a', '3f2a58', '4a3266', '573d74'),
    'body':  ('311f47', '3d2857', '493065', '563a73'),
    'mid':   ('412a5b', '4f346b', '5d3f7b', '6b4b8a'),
    'tuft':  ('4a3166', '583b76', '674887', '765697'),
    'tip':   ('1d1728', '272034', '312941', '3c334e'),
    'claw':  ('15111c', '1f1929', '2a2336', '393047'),
    'eye':   ('0e0a14', '17101f', '3a2150', '6d4a86'),
    'gold':  ('b36a00', 'e39a00', 'ffc21a', 'ffe06a'),
    'white': ('d9d4e4', 'ece8f2', 'f7f4fb', 'ffffff'),
}
MAT = {'skin': 'HH_Skin', 'foot': 'HH_Skin', 'hair': 'HH_Hair', 'body': 'HH_Feathers', 'mid': 'HH_Feathers', 'tuft': 'HH_Feathers',
       'tip': 'HH_Feathers', 'claw': 'HH_Talons', 'eye': 'HH_Eyes', 'gold': 'HH_Eyes', 'white': 'HH_Eyes'}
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
    for blocks in (bpy.data.meshes, bpy.data.materials, bpy.data.images):
        for b in list(blocks):
            if b.users == 0 and b.name.startswith(('HH_', 'Left_', 'Right_')) or b.name.startswith('HH_') and b.name != 'HH_Shadow_Floor':
                blocks.remove(b)


def make_materials():
    img = bpy.data.images.new('HH_Palette', W, H)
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
        b.inputs['Roughness'].default_value = .85
        b.inputs['Specular IOR Level'].default_value = .2


# ---------------------------------------------------------------- helpers
PARTS = {}


class Part:
    """One mesh object; its origin is the joint it rotates on."""
    def __init__(self, name, group, origin=(0, 0, 0), parent=None, smooth=False):
        self.name, self.group, self.origin, self.parent, self.smooth = name, group, V(origin), parent, smooth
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
    p = [V(q) for q in pts]
    p = [p[0] * 2 - p[1]] + p + [p[-1] * 2 - p[-2]]
    out = []
    for i in range(1, len(p) - 2):
        a, b, c, d = p[i - 1:i + 3]
        for k in range(n):
            t = k / n
            out.append(.5 * ((2 * b) + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return out + [p[-2]]


def table(tab, z):
    """Linear interpolation in rows (z, a, b, c...) sorted by z."""
    if z <= tab[0][0]:
        return tab[0][1:]
    for a, b in zip(tab, tab[1:]):
        if z <= b[0]:
            t = (z - a[0]) / (b[0] - a[0])
            return [x + (y - x) * t for x, y in zip(a[1:], b[1:])]
    return tab[-1][1:]


def loft(P, rings, col, shades=(1, 1)):
    """Joins rings with the same number of points and closes the ends. shades: one pair, or one per band."""
    n = len(rings[0])
    f, c = [], []
    for i in range(len(rings) - 1):
        lo, hi = shades[i] if isinstance(shades[0], (tuple, list)) else shades
        for k in range(n):
            l = (k + 1) % n
            f.append([i * n + k, i * n + l, (i + 1) * n + l, (i + 1) * n + k])
            c.append((col, sh(lo, hi)))
    f += [list(range(n))[::-1], [(len(rings) - 1) * n + k for k in range(n)]]
    a = shades[0] if isinstance(shades[0], (tuple, list)) else shades
    c += [(col, a[0])] * 2
    P.add([p for r in rings for p in r], f, c)


def egg_ring(z, hw, yf, yb, n=16, e=2.0):
    out = []
    for k in range(n):
        a = 2 * math.pi * k / n
        s, c = math.sin(a), -math.cos(a)
        x = math.copysign(abs(s) ** (2 / e), s)
        y = math.copysign(abs(c) ** (2 / e), c)
        out.append(V((x * hw, (yf + yb) / 2 + y * (yb - yf) / 2, z)))
    return out


def tube(P, pts, radii, col, n=8, shades=(1, 1), up=(0, 0, 1), flat=1.):
    """radii per point; flat squeezes the section along the second axis."""
    pts = [V(p) for p in pts]
    u = None
    rings = []
    for i, (p, r) in enumerate(zip(pts, radii)):
        d = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
        u = V(up) if u is None else u
        u = u - d * u.dot(d)
        if u.length < 1e-4:
            u = d.orthogonal()
        u.normalize()
        w = d.cross(u)
        rings.append([p + (u * math.cos(2 * math.pi * (k + .5) / n) * flat + w * math.sin(2 * math.pi * (k + .5) / n)) * r for k in range(n)])
    loft(P, rings, col, shades)


def blade(P, pts, w, t, nrm, col, base=1, prof=None, dark=None):
    """Pointed strand or feather: a ridge in the middle, a diamond section and a sharp end.
    w = half width, t = ridge height, nrm = the side it faces, dark = index of the first dark section."""
    pts = [V(p) for p in pts]
    m = len(pts)
    prof = prof or {3: [.75, 1], 4: [.6, 1, .8], 5: [.55, .95, 1, .7], 6: [.5, .9, 1, .92, .6], 7: [.4, .8, 1, 1, .85, .5]}[m]
    v, f, c = [], [], []
    nrm = nrm if isinstance(nrm, list) else [V(nrm)] * m
    for i in range(m - 1):
        d = (pts[i + 1] - pts[max(i - 1, 0)]).normalized()
        u = (nrm[i] - d * nrm[i].dot(d)).normalized()
        s = d.cross(u)
        k = prof[i]
        v += [pts[i] - s * w * k, pts[i] + u * t * k, pts[i] + s * w * k, pts[i] - u * t * .5 * k]
    v.append(pts[-1])
    shd = [min(base + 1, 3), base, max(base - 1, 0), max(base - 1, 0)]
    key = lambda i, k: ('tip', shd[k]) if dark is not None and i >= dark else (col, shd[k])
    for i in range(m - 1):
        for k in range(4):
            l = (k + 1) % 4
            f.append([i * 4 + k, i * 4 + l, i * 4 + 4 + l, i * 4 + 4 + k] if i < m - 2 else [i * 4 + k, i * 4 + l, len(v) - 1])
            c.append(key(i, k))
    f.append([3, 2, 1, 0])
    c.append((col, 0))
    P.add(v, f, c)


def scale(P, base, d, n, L, w, lift, col, s):
    """Small body feather: kite with a raised centre. d = where it points, n = outwards."""
    d, n = V(d).normalized(), V(n).normalized()
    n = (n - d * n.dot(d)).normalized()
    e = d.cross(n)
    b = V(base)
    v = [b - e * w * .6 - n * .02, b + e * w * .6 - n * .02, b + d * L * .5 + e * w + n * lift * .3, b + d * L + n * lift, b + d * L * .5 - e * w + n * lift * .3,
         b + d * L * .48 + n * (lift * .5 + .022)]
    P.add(v, [[0, 1, 5], [1, 2, 5], [2, 3, 5], [3, 4, 5], [4, 0, 5], [4, 3, 2, 1, 0]],
          [(col, s), (col, max(s - 1, 0)), (col, max(s - 1, 0)), (col, min(s + 1, 3)), (col, s), (col, 0)])


# ---------------------------------------------------------------- measures
TORSO = [(1.00, .28, -.20, .25), (1.18, .37, -.27, .30), (1.36, .335, -.25, .27), (1.54, .245, -.215, .225), (1.74, .29, -.28, .235), (1.90, .325, -.30, .25),
         (2.02, .30, -.26, .24), (2.10, .19, -.19, .17), (2.18, .13, -.17, .11), (2.34, .13, -.17, .11)]
HC = V((0, .03, 2.98))            # hair ellipsoid
HR = V((.66, .76, .69))
GRIP = .98                        # where along X the hand holds the wing


def torso_at(a, z):
    hw, yf, yb = table(TORSO, z)
    p = V((hw * math.sin(a), (yf + yb) / 2 - (yb - yf) / 2 * math.cos(a), z))
    return p, V((math.sin(a) / hw, -math.cos(a) / ((yb - yf) / 2), 0)).normalized()


def hair_at(az, th, out=0.):
    a = math.radians(az)
    if th <= 90:
        t = math.radians(th)
        r, z = math.sin(t), math.cos(t)
    else:
        k = math.radians(th - 90)
        r, z = 1 - .11 * k * k, -k
    n = V((math.sin(a), -math.cos(a), 0))
    return HC + V((HR.x * r * n.x, HR.y * r * n.y, HR.z * z)) + n * out


def wing_y(x):
    k = x - .15
    return .25 + .30 * k + .15 * k * k


def wing_n(x):
    return V((.30 + .30 * (x - .15), -1, 0)).normalized()     # towards the front


BONE = [(.10, 1.90), (.40, 2.06), (.70, 2.22), (.98, 2.42), (1.20, 2.60), (1.36, 2.74)]


def bone_z(x):
    return table(BONE, x)[0]


def on_wing(x, z, o=0.):
    return V((x, wing_y(x), z)) + wing_n(x) * o


# ---------------------------------------------------------------- character
def build():
    # ---- torso: body volume, then rows of feathers
    P = Part('Torso', 'Torso', (0, .02, 1.30))
    loft(P, [egg_ring(z, a, b, c, 14, 2.2) for z, a, b, c in TORSO[:8]], 'body', (0, 1))
    P = Part('Neck', 'Torso', (0, -.02, 2.10), 'Torso', True)
    loft(P, [egg_ring(z, a, b, c, 10) for z, a, b, c in ((2.04, .14, -.17, .12), (2.36, .13, -.18, .11))], 'skin', (1, 1))
    P = Part('Body_Feathers', 'Torso', (0, .02, 1.30), 'Torso')
    for r, (z, n, L, w, lift, col) in enumerate(((1.68, 11, .25, .115, .012, 'body'), (1.86, 11, .27, .125, .018, 'body'),
                                                 (2.02, 11, .26, .115, .022, 'mid'))):
        for k in range(n):
            a = 2 * math.pi * (k + (r % 2) / 2) / n
            p, nn = torso_at(a, z)
            q, _ = torso_at(a, z - L)
            scale(P, p, q - p, nn, L, w, lift, col, sh(1, 2))
    # collar: lighter feathers falling over the chest, small ones hugging the neck
    for k in range(12):
        a = 2 * math.pi * k / 12
        p, nn = torso_at(a, 2.13)
        scale(P, p, nn * .75 + V((0, 0, -.55)), nn + V((0, 0, 1)), .21 if abs(math.cos(a)) < .9 else .25, .075, .02, 'tuft' if math.cos(a) > .4 else 'mid', sh(0, 2))
    for k in range(10):
        a = 2 * math.pi * (k + .5) / 10
        d = V((math.sin(a), -math.cos(a), 0))
        scale(P, V((0, -.03, 2.10)) + d * .13, d * .22 + V((0, 0, 1)), d, .13, .06, .02, 'body', sh(0, 1))

    # ---- hip feathers
    P = Part('Hip_Feathers', 'Torso', (0, .02, 1.40), 'Torso')
    for r, (z, n, L, w, out, col) in enumerate(((1.31, 12, .30, .125, .11, 'body'), (1.44, 12, .28, .12, .115, 'mid'), (1.54, 11, .22, .105, .05, 'body'))):
        for k in range(n):
            a = 2 * math.pi * (k + (r % 2) / 2) / n
            p, nn = torso_at(a, z)
            f = .55 if abs(math.sin(a)) < .45 else 1
            scale(P, p, V((0, 0, -L)) + nn * out * f * 1.25, nn, L * (1 + .12 * (k % 2)), w, .02, col, sh(1, 2) if r else sh(0, 2))

    head()
    hair()
    for s, nm in ((-1, 'Right'), (1, 'Left')):
        wing(s, nm)
        arm(s, nm)
        leg(s, nm)

    # ---- tail fan
    P = Part('Tail', 'Tail', (0, .24, 1.40), 'Torso')
    for r, (cnt, L, spread, w, off, col) in enumerate(((7, 1.0, 27, .10, 0, 'body'), (6, .66, 22, .10, .035, 'mid'), (5, .42, 20, .09, .065, 'body'))):
        for k in range(cnt):
            u = (k - (cnt - 1) / 2) / ((cnt - 1) / 2)
            a = math.radians(spread) * u
            d = V((math.sin(a), math.cos(a) * .82, -math.cos(a) * .57)).normalized()
            n = V((0, .57, .82))
            b = V((.13 * u, .20, 1.42)) + n * (off - .012 * abs(u) + .006 * (k % 2))
            ln = L * (1 - .10 * abs(u))
            pts = [b, b + d * ln * .3 + n * .02, b + d * ln * .72 + n * .015, b + d * ln * .87, b + d * ln - n * .02]
            blade(P, pts, w, .022, n, col, sh(1, 2), dark=2 if r == 0 else None)


def head():
    P = Part('Head', 'Head_And_Face', (0, 0, 2.20), 'Torso', True)
    loft(P, [egg_ring(z, a, b, c, 24, 2.25) for z, a, b, c in (
        (2.165, .06, -.47, -.30), (2.195, .15, -.535, -.17), (2.26, .255, -.575, -.02), (2.37, .36, -.60, .16), (2.52, .43, -.612, .34), (2.68, .465, -.62, .50),
        (2.86, .475, -.615, .52), (3.05, .465, -.60, .52), (3.25, .41, -.52, .46), (3.42, .27, -.34, .32))], 'skin', (2, 2))
    tree = BVHTree.FromPolygons(P.v, P.f)

    def on(x, z, o=0.):
        h, n = tree.ray_cast(V((x, -2, z)), V((0, 1, 0)))[:2]
        return h + V((0, -o, 0))

    def patch(P, pts, o, col, s):
        """Outline filled with rings towards its centre, all of them lying on the face."""
        n = len(pts)
        cx, cz = sum(p[0] for p in pts) / n, sum(p[1] for p in pts) / n
        v = [on(cx + (x - cx) * 1.0, cz + (z - cz) * 1.0, -.012) for x, z in pts]
        for k in (1, .5):
            v += [on(cx + (x - cx) * k, cz + (z - cz) * k, o) for x, z in pts]
        v.append(on(cx, cz, o))
        f = []
        for i in range(n):
            j = (i + 1) % n
            f += [[i, j, n + j, n + i], [n + i, n + j, 2 * n + j, 2 * n + i], [2 * n + i, 2 * n + j, 3 * n]]
        P.add(v, f, (col, s))

    oval = lambda cx, cz, rx, rz, n=16: [(cx + rx * math.cos(2 * math.pi * k / n), cz + rz * math.sin(2 * math.pi * k / n)) for k in range(n)]
    P = Part('Nose', 'Head_And_Face', (0, -.62, 2.54), 'Head', True)
    y = -.618
    P.add([(0, y + .012, 2.66), (-.032, y + .03, 2.525), (.032, y + .03, 2.525), (0, y - .055, 2.535), (0, y + .02, 2.50)],
          [[0, 1, 3], [0, 3, 2], [1, 4, 3], [3, 4, 2], [0, 2, 4, 1]], [('skin', 2), ('skin', 2), ('skin', 1), ('skin', 1), ('skin', 1)])
    P = Part('Mouth', 'Head_And_Face', (0, -.6, 2.38), 'Head', True)
    m = [(-.085, 2.392), (-.05, 2.384), (0, 2.387), (.05, 2.384), (.085, 2.392)]
    patch(P, [(x, z + .007) for x, z in m] + [(x, z - .007) for x, z in m[::-1]], .006, 'eye', 2)

    for s, nm in ((-1, 'Right'), (1, 'Left')):
        cx, cz = .235, 2.68
        P = Part(f'{nm}_Eye', 'Head_And_Face', (s * cx, -.58, cz), 'Head', True)
        # dark eye with a heavy upper lid and two lashes
        lid = [(-.150, -.015), (-.135, .06), (-.095, .125), (-.03, .165), (.045, .165), (.11, .135), (.178, .128), (.145, .075), (.190, .050), (.150, .01),
               (.150, -.05), (.115, -.115), (.055, -.155), (-.02, -.158), (-.085, -.125), (-.125, -.075)]
        patch(P, [(s * (cx + x), cz + z) for x, z in lid], .008, 'eye', 0)
        ix, iz = s * (cx - .005), cz - .015
        patch(P, oval(ix, iz, .108, .125), .013, 'gold', 1)
        patch(P, oval(ix, iz - .022, .090, .096), .017, 'gold', 2)
        patch(P, oval(ix, iz + .008, .050, .066, 12), .022, 'eye', 0)
        patch(P, oval(ix - .042, iz + .045, .030, .034, 10), .032, 'white', 3)
        patch(P, oval(ix + .045, iz - .062, .013, .014, 8), .024, 'gold', 3)
        patch(P, [(s * (cx + x), cz + z) for x, z in ((-.135, .055), (-.095, .122), (-.03, .160), (.045, .160), (.11, .130), (.150, .110), (.125, .058), (.07, .088), (0, .098), (-.07, .083))], .030, 'eye', 0)
        P = Part(f'{nm}_Eyebrow', 'Head_And_Face', (s * .22, -.59, 2.91), 'Head')
        patch(P, [(s * x, z) for x, z in ((.075, 2.865), (.09, 2.905), (.18, 2.945), (.29, 2.965), (.375, 2.945), (.28, 2.925), (.18, 2.895))], .022, 'hair', 1)
        P = Part(f'{nm}_Ear', 'Head_And_Face', (s * .45, .02, 2.64), 'Head')
        o = [(.44, -.04, 2.52), (.50, .08, 2.47), (.585, .17, 2.62), (.70, .22, 2.86), (.50, -.03, 2.76)]
        q = [V((s * a, b, c)) for a, b, c in o]
        n = V((s * .5, -.85, .1))
        ctr = sum(q, V()) / 5
        P.add(q + [ctr - n * .02, ctr - n * .10], [[k, (k + 1) % 5, 5] for k in range(5)] + [[(k + 1) % 5, k, 6] for k in range(5)],
              [('skin', 0)] * 5 + [('skin', 2)] * 5)


def hair():
    P = Part('Hair_Base', 'Hair', (0, .05, 3.0), 'Head')
    n = 16
    rings = []
    for th in (8, 28, 48, 62, 74):
        rings.append([HC + (hair_at(360 * k / n, th) - HC) * .95 for k in range(n)])
    # hem: rises above the forehead and falls behind the ears
    rings.append([HC + (V((HR.x * math.sin(a), -HR.y * math.cos(a), 0))) * (.86 if math.cos(a) > .3 else .74) + V((0, 0, .17 if math.cos(a) > .3 else .04 if math.cos(a) > -.2 else -.46)) for a in (2 * math.pi * k / n for k in range(n))])
    rings.append([V((p.x * .72, p.y * .72, p.z)) for p in rings[-1]])
    loft(P, rings, 'hair', [(1, 2), (1, 2), (0, 2), (0, 1), (0, 1), (0, 0)])

    def strand(P, az, t0, t1, w, tip=0., turn=0., t=.05, base=None, m=6, out=.02):
        """Follows the skull from polar angle t0 to t1; tip = how far the end flares, turn = sideways drift in degrees."""
        pts, nr = [], []
        for i in range(m):
            k = i / (m - 1)
            a = az + turn * k * k
            pts.append(hair_at(a, t0 + (t1 - t0) * k, out + tip * max(0, k - .55) ** 1.5 * 3.3))
            r = math.radians(a)
            nr.append(V((math.sin(r), -math.cos(r), .9 * max(0, 1 - (t0 + (t1 - t0) * k) / 90))))
        blade(P, pts, w, t, nr, 'hair', sh(0, 2) if base is None else base)

    P = Part('Hair_Bangs', 'Hair', (0, -.4, 3.4), 'Head')
    for az, t1, w, turn, out, base in ((-60, 114, .18, -6, .03, 1), (-44, 100, .19, 9, .065, 2), (-24, 95, .16, -9, .03, 0), (-7, 108, .165, 9, .07, 2), (15, 97, .17, -8, .03, 1),
                                       (31, 104, .18, 9, .065, 2), (49, 98, .16, -7, .03, 0), (63, 114, .17, 7, .05, 1)):
        strand(P, az, 10, t1, w, .03, turn, .055, base, 6, out)
    P = Part('Hair_Sides', 'Hair', (0, 0, 3.2), 'Head')
    for s in (-1, 1):
        for az, t0, t1, w, tip, turn, out, base in ((69, 45, 153, .13, -.08, -8, .02, 1), (76, 16, 106, .20, .17, 24, .08, 2), (100, 16, 100, .20, .20, 18, .075, 1), (86, 35, 121, .18, .17, 22, .045, 0),
                                                    (108, 30, 126, .19, .18, 14, .045, 2), (116, 40, 148, .17, .12, 8, .015, 1), (106, 60, 152, .12, .04, 5, -.02, 0)):
            strand(P, s * az, t0, t1, w, tip, s * turn, .055, base, 6, out)
    P = Part('Hair_Back', 'Hair', (0, .5, 3.2), 'Head')
    for az, t0, t1, w, tip, base in ((180, 35, 166, .19, -.16, 1), (160, 40, 152, .17, -.08, 0), (200, 40, 152, .17, -.08, 0), (140, 40, 158, .16, -.02, 1), (220, 40, 158, .16, -.02, 1),
                                     (124, 40, 146, .16, .06, 0), (236, 40, 146, .16, .06, 0)):
        strand(P, az, t0, t1, w, tip, 0, .05, base, 6, .0)
    for az, t1, w, tip, turn, base in ((180, 128, .22, .08, 0, 2), (153, 116, .20, .14, -5, 1), (207, 116, .20, .14, 5, 1), (128, 104, .20, .20, -5, 2), (232, 104, .20, .20, 5, 2)):
        strand(P, az, 10, t1, w, tip, turn, .06, base, 6, .04)
    P = Part('Hair_Cowlick', 'Hair', (0, -.08, 3.64), 'Head')
    blade(P, smooth([(-.06, -.02, 3.60), (-.07, -.12, 3.74), (.03, -.20, 3.84), (.18, -.22, 3.83)], 2), .055, .035, (-.5, -.6, .7), 'hair', 2)
    blade(P, smooth([(.02, -.02, 3.62), (.06, -.10, 3.70), (.15, -.14, 3.72)], 2), .045, .03, (-.3, -.5, .8), 'hair', 1)

    # ---- owl tufts
    for s, nm in ((-1, 'Right'), (1, 'Left')):
        P = Part(f'{nm}_Head_Tuft', 'Head_Tufts', (s * .42, -.02, 3.40), 'Head')
        for tip, w, off, base in (((.76, .40, 4.02), .125, 0, 1), ((.60, .22, 3.86), .10, -.05, 0), ((.85, .44, 3.80), .11, .04, 2), ((.86, .36, 3.60), .10, .075, 1)):
            b = V((.40 + off * .6, -.08, 3.34 - off * .8))
            d = V(tip) - b
            n = V((.72, -.62, .05))
            pts = [b, b + d * .28 + V((.03, 0, -.015)), b + d * .55 + V((.035, 0, -.02)), V(tip)]
            blade(P, [(s * (p.x + off * .5), p.y - off * .5, p.z) for p in pts], w, .045, (s * n.x, n.y, n.z), 'tuft', base, [.45, 1, .85])


FLIGHT = [((1.34, 2.72), (1.70, 3.12)), ((1.32, 2.70), (1.79, 2.95)), ((1.28, 2.67), (1.81, 2.75)), ((1.23, 2.62), (1.77, 2.55)), ((1.17, 2.57), (1.69, 2.36)), ((1.10, 2.51), (1.58, 2.18)),
          ((1.02, 2.45), (1.45, 2.02)), ((.92, 2.37), (1.31, 1.88)), ((.81, 2.29), (1.16, 1.76)), ((.70, 2.21), (1.01, 1.66)), ((.58, 2.15), (.86, 1.59)), ((.46, 2.09), (.71, 1.54)), ((.34, 2.02), (.56, 1.52))]


def wing(s, nm):
    """The support runs from the back to the wing tip; the hand closes around it at x = GRIP."""
    M = lambda p: V((s * p.x, p.y, p.z))
    inner = Part(f'{nm}_Wing', 'Wings', (s * .14, wing_y(.14), 1.90), 'Torso')
    outer = Part(f'{nm}_Wing_Tip', 'Wings', M(on_wing(GRIP, bone_z(GRIP))), f'{nm}_Wing')
    path = [on_wing(x, bone_z(x)) for x in (.10, .25, .40, .55, .70, .84, GRIP, 1.10)]
    tube(inner, [M(p) for p in path], [.085, .085, .08, .072, .065, .060, .056, .054], 'mid', 8, (1, 2))
    path = [on_wing(x, bone_z(x)) for x in (GRIP + .02, 1.10, 1.22, 1.30, 1.36)]
    tube(outer, [M(p) for p in path], [.054, .056, .052, .042, .02], 'mid', 8, (1, 2))

    def feather(P, b, t, w, o, col, base, dark, face, rows):
        """b, t = (x, z) of the root and of the tip; o = distance from the wing's surface towards the front."""
        b, t = V((b[0], 0, b[1])), V((t[0], 0, t[1]))
        d = t - b
        side = V((d.z, 0, -d.x)).normalized() * d.length * .05       # gentle downward curve
        pts, nr = [], []
        for k in rows:
            p = b + d * k - side * math.sin(math.pi * k) * (1 if s else 1)
            pts.append(M(on_wing(p.x, p.z, o)))
            q = wing_n(p.x) * face
            nr.append(V((s * q.x, q.y, q.z)))
        blade(P, pts, w, .020, nr, col, base, None, dark)
    N = len(FLIGHT)
    for i, (b, t) in enumerate(FLIGHT):
        P = outer if b[0] > GRIP + .02 else inner
        feather(P, b, t, .085 if i > 1 else .072, -.012 + .003 * i, 'body', 1 + i % 2, 2, 1, (0, .3, .66, .82, 1))
    for i in range(N - 1):
        (b0, t0), (b1, t1) = FLIGHT[i], FLIGHT[i + 1]
        b = V(b0).lerp(V(b1), .5)
        t = V(t0).lerp(V(t1), .5)
        P = outer if b.x > GRIP + .02 else inner
        for face, o in ((1, .026), (-1, -.040)):
            feather(P, b, b.lerp(t, .50), .085, o + face * .002 * i, 'mid', 1 + (i + 1) % 2, None, face, (0, .45, .8, 1))
            if .06 < abs(b.x - GRIP) or face < 0:
                feather(P, b, b.lerp(t, .28), .080, o + face * (.026 + .002 * i), 'body' if i % 3 else 'mid', 1 + i % 2, None, face, (0, .5, 1))
    # shoulder of the wing, hides the joint with the back
    for x, z, L in ((.16, 1.98, .26), (.28, 2.03, .26), (.22, 1.90, .28), (.40, 2.06, .24)):
        scale(inner, M(on_wing(x, z, -.07)), (s * .35, .15, -1), (s * .1, 1, .2), L, .09, .03, 'mid', sh(1, 2))


def arm(s, nm):
    M = lambda p: V((s * p[0], p[1], p[2]))
    d = (on_wing(GRIP + .05, bone_z(GRIP + .05)) - on_wing(GRIP - .05, bone_z(GRIP - .05))).normalized()   # along the support
    f = V((0, -1, 0))
    f = (f - d * f.dot(d)).normalized()      # front of the support
    u = f.cross(d)
    u = u if u.z > 0 else -u                 # top of the support
    c = on_wing(GRIP, bone_z(GRIP))
    at = lambda ang, r, k: c + d * k + (f * math.cos(math.radians(ang)) + u * math.sin(math.radians(ang))) * r
    sho, elb, wri = V((.27, -.02, 1.97)), V((.63, .12, 1.98)), at(-52, .165, -.10)

    P = Part(f'{nm}_Upper_Arm', 'Arms_And_Hands', M(sho), 'Torso', True)
    tube(P, [M(sho), M(sho.lerp(elb, .3) + V((0, 0, .012))), M(sho.lerp(elb, .7)), M(elb), M(elb + V((.045, .035, .02)))], [.115, .118, .104, .094, .07], 'skin', 10, (2, 2))
    for x, y, z, dr, L in ((.27, -.10, 2.06, (.9, -.35, -.55), .22), (.27, .02, 2.09, (1, .05, -.25), .24), (.27, .12, 2.05, (.9, .4, -.5), .22),
                           (.28, -.13, 1.98, (.75, -.3, -.8), .20), (.30, -.05, 2.08, (1, -.25, -.35), .22)):
        scale(P, M((x, y, z)), M(dr), M((.35, y * 3, .9)), L, .085, .015, 'mid', sh(1, 2))
    P = Part(f'{nm}_Forearm', 'Arms_And_Hands', M(elb), f'{nm}_Upper_Arm', True)
    tube(P, [M(elb - V((.03, .02, .01))), M(elb), M(elb.lerp(wri, .35)), M(elb.lerp(wri, .75)), M(wri)], [.07, .094, .097, .080, .070], 'skin', 10, (2, 2))

    # ---- closed hand: palm below and in front of the support, fingers over it, thumb across them
    P = Part(f'{nm}_Hand', 'Arms_And_Hands', M(wri), f'{nm}_Forearm', True)
    tube(P, [M(wri - (at(-48, .11, .0) - wri) * .25), M(at(-52, .13, -.075)), M(at(-46, .108, .02)), M(at(-44, .10, .125))], [.064, .076, .080, .058], 'skin', 8, (2, 2))
    for k, (pos, r) in enumerate(((-.090, .037), (-.022, .040), (.046, .039), (.110, .034))):
        tube(P, [M(at(a, q, pos)) for a, q in ((-40, .085), (0, .100), (45, .104), (90, .098), (140, .092), (185, .088))], [r * .95, r, r, r * .95, r * .88, r * .6], 'skin', 6, (1, 2) if k % 2 else (2, 2), M(d))
    tube(P, [M(at(-75, .12, -.12)), M(at(-35, .150, -.125)), M(at(5, .152, -.085)), M(at(28, .148, -.025)), M(at(34, .142, .02))], [.04, .043, .039, .034, .02], 'skin', 6, (2, 2), M(d))


def leg(s, nm):
    M = lambda p: V((s * p[0], p[1], p[2]))
    P = Part(f'{nm}_Thigh', 'Legs', M((.20, .02, 1.18)), 'Torso')
    ax = [(1.24, .20, .03, .19), (1.10, .245, .0, .225), (.94, .26, -.01, .215), (.80, .25, .035, .165), (.70, .24, .08, .10)]
    loft(P, [[V((s * (cx + r * math.sin(2 * math.pi * k / 10)), cy - r * 1.02 * math.cos(2 * math.pi * k / 10), z)) for k in range(10)] for z, cx, cy, r in ax], 'body', (0, 1))
    tab = [a for a in ax[::-1]]
    for r, (z, n, L, w, out, col) in enumerate(((.84, 8, .23, .095, .015, 'body'), (1.00, 9, .25, .11, .005, 'mid'), (1.15, 9, .25, .11, .02, 'body'))):
        for k in range(n):
            a = 2 * math.pi * (k + r % 2 / 2) / n
            cx, cy, rad = table(tab, z)
            cx2, cy2, rad2 = table(tab, z - L * .8)
            e = V((math.sin(a), -math.cos(a), 0))
            p = V((cx, cy, z)) + e * rad
            q = V((cx2, cy2, z - L)) + e * (rad2 + .035 + out)
            scale(P, M(p), M(q - p), M(e), (q - p).length * (1 + .1 * (k % 2)), w, .03, col, sh(1, 2) if r else sh(0, 1))

    P = Part(f'{nm}_Shin', 'Legs', M((.24, .07, .76)), f'{nm}_Thigh')
    kn, he = V((.24, .07, .78)), V((.235, .37, .50))
    tube(P, [M(kn), M(kn.lerp(he, .4)), M(kn.lerp(he, .8)), M(he)], [.085, .078, .072, .078], 'foot', 8, [(0, 1), (1, 2), (1, 2)])
    P = Part(f'{nm}_Foot', 'Legs', M(he), f'{nm}_Shin')
    pad = V((.235, .27, .235))
    tube(P, [M(he + V((0, .02, .045))), M(he + V((0, .005, -.01))), M(he.lerp(pad, .5)), M(pad), M(pad + V((0, -.02, -.055)))], [.045, .080, .072, .088, .055], 'foot', 8, [(2, 2), (2, 3), (1, 3), (1, 2)])
    C = Part(f'{nm}_Talons', 'Legs', M(he), f'{nm}_Foot')
    for a, L in ((-30, .92), (0, 1.0), (30, .92)):
        x = math.sin(math.radians(a))
        g = lambda k, y, z: pad + V((x * k, y, z))
        tube(P, [M(g(.05, .0, .02)), M(g(.13, -.06, -.055 * L)), M(g(.21, -.085, -.115 * L)), M(g(.255, -.075, -.158 * L))], [.050, .047, .044, .036], 'foot', 6, (1, 3))
        q = [g(.24, -.078, -.135 * L), g(.285, -.085, -.185 * L), g(.30, -.055, -.230 * L), g(.30, -.0, -.262 * L)]
        blade(C, [M(p) for p in q], .034, .034, M((x * .4, -1, .2)), 'claw', 2, [1, .85, .55])
    tube(P, [M(he + V((0, .0, .0))), M(he + V((0, .085, .012))), M(he + V((0, .135, .02)))], [.055, .046, .036], 'foot', 6, (1, 2))
    blade(C, [M(he + V((0, y, z))) for y, z in ((.12, .02), (.18, .035), (.225, .02), (.255, -.025))], .033, .033, (0, .2, 1), 'claw', 2, [1, .85, .55])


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
    lean = lambda q: V((q.x, q.y - LEAN * max(0, q.z - 1.2), q.z))
    zs = [v.z for p in PARTS.values() for v in p.v]
    k, z0 = HEIGHT / (max(zs) - min(zs)), min(zs)
    fix = lambda q: V((q.x * k, lean(q).y * k, (q.z - z0) * k))
    for p in PARTS.values():
        o0 = fix(p.origin)
        me = bpy.data.meshes.new(p.name)
        mats = list(dict.fromkeys(MAT[c[0]] for c in p.c))
        for m in mats:
            me.materials.append(bpy.data.materials[m])
        bm = bmesh.new()
        code = bm.faces.layers.int.new('code')
        vs = [bm.verts.new(fix(v) - o0) for v in p.v]
        for f, (col, s) in zip(p.f, p.c):
            try:
                face = bm.faces.new([vs[i] for i in f])
            except ValueError:
                continue
            face[code] = KEYS.index(col) * 4 + max(0, min(s, 3))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
        if p.name in ('Mouth',) or p.name.endswith(('_Eye', '_Eyebrow')):    # open patches: always look forwards
            bmesh.ops.reverse_faces(bm, faces=[f for f in bm.faces if f.normal.y > 0 and abs(f.normal.y) > .3])
        bmesh.ops.triangulate(bm, faces=bm.faces[:], quad_method='SHORT_EDGE')
        uv = bm.loops.layers.uv.new('UVMap')
        code = bm.faces.layers.int['code']
        for face in bm.faces:
            r, s = divmod(face[code], 4)
            face.material_index = mats.index(MAT[KEYS[r]])
            face.smooth = p.smooth and KEYS[r] not in ('mid', 'body')
            for l in face.loops:
                l[uv].uv = ((s + .5) / 4, (r + .5) / len(KEYS))
        bm.faces.layers.int.remove(code)
        bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context='VERTS')
        bm.to_mesh(me)
        bm.free()
        if p.smooth:
            me.set_sharp_from_angle(angle=math.radians(60))
        ob = bpy.data.objects.new(p.name, me)
        cols[p.group].objects.link(ob)
        objs[p.name] = ob
    for p in PARTS.values():
        par = PARTS.get(p.parent)
        objs[p.name].parent = objs[p.parent] if par else root
        objs[p.name].location = fix(p.origin) - (fix(par.origin) if par else V())
    # targets for animation: the point of each wing the hand must stay on
    for s, nm in ((-1, 'Right'), (1, 'Left')):
        g = bpy.data.objects.new(f'{nm}_Wing_Grip', None)
        g.empty_display_size = .05
        g.empty_display_type = 'SPHERE'
        cols['Wings'].objects.link(g)
        g.parent = objs[f'{nm}_Wing']
        c = on_wing(GRIP, bone_z(GRIP))
        g.location = fix(V((s * c.x, c.y, c.z))) - fix(PARTS[f'{nm}_Wing'].origin)
        objs[g.name] = g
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
