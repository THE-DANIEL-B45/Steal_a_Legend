"""Builds the Mystic Satyr. 1 unit = 1 stud, faces -Y, character's left = +X.
Running it again replaces only the Mystic_Satyr collection."""
import bpy, bmesh, math, os, random
from mathutils import Vector as V
from mathutils.bvhtree import BVHTree

OUT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\Mystic_Satyr"
NAME = "Mystic_Satyr"
HEIGHT = 4.2
R = random.Random(11)

# ---------------------------------------------------------------- palette
PAL = {  # 4 shades each: 0 dark .. 3 light
    'skin':  ('b98559', 'c69264', 'ce9b6e', 'd6a578'),
    'inner': ('ad6e50', 'ba7b5b', 'c68867', 'd09572'),
    'nose':  ('84503a', '935c44', 'a0684e', 'ad7458'),
    'hair':  ('342019', '43291f', '503327', '5e3e30'),
    'horn':  ('3f3229', '5a4838', '695443', '776150'),
    'green': ('2a552e', '346838', '3d7741', '48864b'),
    'belt':  ('4a2a1c', '5e3725', '6d422d', '7b4e37'),
    'gold':  ('8a6a2a', 'a88538', 'ba974a', 'cbaa5e'),
    'fur':   ('5f3a22', '78492a', '885633', '98643d'),
    'hoof':  ('241d1a', '312824', '3c322c', '483c35'),
    'cream': ('a4876a', 'b99b7b', 'c8ab8a', 'd5bb9b'),
    'white': ('d9d4cc', 'ece8e2', 'f7f4ef', 'ffffff'),
    'eye':   ('140d0a', '2a1911', '4a2e1f', '6a452f'),
}
MAT = {'skin': 'MS_Skin', 'inner': 'MS_Skin_Inner_Ear', 'nose': 'MS_Skin_Inner_Ear', 'hair': 'MS_Hair', 'horn': 'MS_Horn',
       'green': 'MS_Tunic_Green', 'belt': 'MS_Leather', 'gold': 'MS_Buckle_Gold', 'fur': 'MS_Goat_Fur', 'hoof': 'MS_Hoof',
       'cream': 'MS_Tail_Tuft', 'white': 'MS_Eyes', 'eye': 'MS_Eyes'}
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
            if b.users == 0 or (b.name.startswith('MS_') and b.name != 'MS_Shadow_Floor'):
                blocks.remove(b)


def make_materials():
    img = bpy.data.images.new('MS_Palette', W, H)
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
        b.inputs['Roughness'].default_value = .9
        b.inputs['Specular IOR Level'].default_value = .15


# ---------------------------------------------------------------- parts
PARTS = {}


class Part:
    """One mesh object; its origin is the joint it would rotate on."""
    def __init__(self, name, group, origin=(0, 0, 0), parent=None, bevel=0):
        self.name, self.group, self.origin, self.parent, self.bevel = name, group, V(origin), parent, bevel
        self.v, self.f, self.c = [], [], []
        PARTS[name] = self

    def add(self, verts, faces, cols):
        o = len(self.v)
        self.v += [V(p) for p in verts]
        self.f += [[i + o for i in f] for f in faces]
        self.c += cols if isinstance(cols, list) else [cols] * len(faces)


def sh(lo=1, hi=3):
    return R.randint(lo, hi)


def shape(n, c):
    """Unit rounded rectangle, starting at the front: 8, 12 or 16 points. c = chamfer 0..1."""
    q = 1 - c
    m = 1 - c * .32
    side = {8: [(-q, -1), (q, -1)], 12: [(-q, -1), (0, -1), (q, -1)], 16: [(-q, -1), (0, -1), (q, -1), (m, -m)]}[n]
    out = []
    for k in range(4):
        for x, y in side:
            for _ in range(k):
                x, y = -y, x
            out.append((x, y))
    return out


def ring(cx, hw, yf, yb, zf, zb=None, n=12, c=.35):
    """Section of a vertical volume; zf / zb = height at the front and at the back."""
    zb = zf if zb is None else zb
    return [V((cx + x * hw, (yf + yb) / 2 + y * (yb - yf) / 2, zf + (zb - zf) * (y + 1) / 2)) for x, y in shape(n, c)]


def loft(P, rings, col, shades=(1, 3), jit=0., caps=True):
    """Joins sections of the same size. shades: (lo, hi) or one such pair per band."""
    n = len(rings[0])
    v = [p + V((R.uniform(-jit, jit), R.uniform(-jit, jit), R.uniform(-jit, jit) * .7)) if jit else p for r in rings for p in r]
    f, c = [], []
    base = [R.random() for _ in range(n)]
    for i in range(len(rings) - 1):
        lo, hi = shades[i] if isinstance(shades[0], (tuple, list)) else shades
        for k in range(n):
            l = (k + 1) % n
            f.append([i * n + k, i * n + l, (i + 1) * n + l, (i + 1) * n + k])
            c.append((col, lo + round(base[k] * (hi - lo)) if R.random() < .93 else sh(lo, hi)))
    if caps:
        f += [list(range(n))[::-1], [(len(rings) - 1) * n + k for k in range(n)]]
        c += [(col, 1), (col, 1)]
    P.add(v, f, c)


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


def lock(P, pts, w, t, nrm, col='hair', base=None, n=1):
    """Chunky pointed tuft with a ridge: w = half width, t = height of the ridge, nrm = the side it faces."""
    pts = smooth(pts, n) if n > 1 else [V(p) for p in pts]
    m = len(pts)
    nrm = V(nrm).normalized()
    base = sh(0, 2) if base is None else base
    prof = [.7, 1, .8, .45] if m == 5 else [.8, 1, .55] if m == 4 else [.9, .85] if m == 3 else [1]
    v, f, c = [], [], []
    for i in range(m - 1):
        d = (pts[min(i + 1, m - 1)] - pts[max(i - 1, 0)]).normalized()
        u = (nrm - d * nrm.dot(d)).normalized()
        s = d.cross(u)
        k = prof[min(i, len(prof) - 1)]
        v += [pts[i] - s * w * k, pts[i] + u * t * k, pts[i] + s * w * k, pts[i] - u * t * .7 * k]
    v.append(pts[-1])
    shd = [base + 1, base, max(base - 1, 0), max(base - 1, 0)]
    for i in range(m - 2):
        for k in range(4):
            l = (k + 1) % 4
            f.append([i * 4 + k, i * 4 + l, i * 4 + 4 + l, i * 4 + 4 + k])
            c.append((col, shd[k]))
    e = (m - 2) * 4
    for k in range(4):
        f.append([e + k, e + (k + 1) % 4, len(v) - 1])
        c.append((col, shd[k]))
    f.append([3, 2, 1, 0])
    c.append((col, 0))
    P.add(v, f, c)


def slab(P, pts, d, col, s=2, edge=None, back=None):
    """Extruded polygon: pts = outline, d = extrusion vector."""
    pts = [V(p) for p in pts]
    n = len(pts)
    v = pts + [p + V(d) for p in pts]
    f = [list(range(n)), list(range(n, 2 * n))[::-1]] + [[k, (k + 1) % n, (k + 1) % n + n, k + n] for k in range(n)]
    e = s if edge is None else edge
    P.add(v, f, [(col, s), (col, s if back is None else back)] + [(col, e if isinstance(e, int) else sh(*e)) for _ in range(n)])


def box(P, a, b, col, s=2):
    x0, y0, z0 = a
    x1, y1, z1 = b
    slab(P, [(x0, y0, z0), (x1, y0, z0), (x1, y0, z1), (x0, y0, z1)], (0, y1 - y0, 0), col, s, (max(s - 1, 0), s))


def sheet(P, grid, th, col, shades, closed=True):
    """Closed thick cloth from rows x columns of points. shades(i, j) = shade."""
    nr, nc = len(grid), len(grid[0])
    N = []
    for i in range(nr):
        for j in range(nc):
            a, b = grid[i][(j + 1) % nc], grid[i][(j - 1) % nc]
            c = grid[min(i + 1, nr - 1)][j] - grid[max(i - 1, 0)][j]
            n = (a - b).cross(c)
            n = n.normalized() if n.length > 1e-9 else V((0, 0, 1))
            p = grid[i][j]
            if n.dot(p - V((0, .03, p.z - .25))) < 0:
                n = -n
            N.append(n)
    out = [p for r in grid for p in r]
    m = nr * nc
    f, c = [], []
    for i in range(nr - 1):
        for j in range(nc):
            k = (j + 1) % nc
            q = [i * nc + j, i * nc + k, (i + 1) * nc + k, (i + 1) * nc + j]
            f += [q, [x + m for x in q[::-1]]]
            c += [(col, shades(i, j)), (col, 0)]
    for j in range(nc):
        k = (j + 1) % nc
        b = (nr - 1) * nc
        f += [[j, j + m, k + m, k], [b + j, b + k, b + k + m, b + j + m]]
        c += [(col, 1), (col, 0)]
    P.add(out + [p - n * th for p, n in zip(out, N)], f, c)


# ---------------------------------------------------------------- character
def build():
    # ---- skin torso, pelvis
    P = Part('Torso', 'Torso', (0, 0, 1.95))
    loft(P, [ring(0, .43, -.32, .32, 1.95), ring(0, .43, -.34, .33, 2.45), ring(0, .37, -.325, .31, 2.70), ring(0, .28, -.275, .25, 2.83),
             ring(0, .235, -.19, .21, 2.90), ring(0, .215, -.165, .19, 3.08)], 'skin', (2, 3))
    P = Part('Pelvis', 'Goat_Legs', (0, 0, 1.9), 'Torso')
    loft(P, [ring(0, .30, -.22, .24, 1.43), ring(0, .42, -.29, .30, 1.62), ring(0, .44, -.31, .33, 1.97)], 'fur', (0, 1))

    # ---- tunic, top half (columns of the left side, front to back)
    half = [((0, -.352, 2.61), (0, -.372, 2.56), (0, -.390, 2.50)),
            ((.075, -.345, 2.79), (.095, -.368, 2.66), (.11, -.392, 2.505)),
            ((.225, -.300, 2.82), (.245, -.345, 2.71), (.26, -.385, 2.51)),
            ((.278, -.190, 2.955), (.37, -.300, 2.84), (.41, -.350, 2.515)),
            ((.290, -.060, 2.975), (.495, -.185, 2.925), (.51, -.235, 2.52)),
            ((.290, .070, 2.980), (.520, .060, 2.945), (.522, .050, 2.52)),
            ((.275, .190, 2.970), (.495, .250, 2.925), (.51, .280, 2.52)),
            ((.170, .245, 2.955), (.330, .345, 2.82), (.37, .375, 2.52)),
            ((0, .260, 2.945), (0, .365, 2.79), (0, .390, 2.52))]
    low = [(1.0, 2.29, .000), (1.0, 2.15, .0), (.955, 2.045, 0)]
    cols = []
    for i, c in enumerate(half):
        c = [V(p) for p in c]
        b = c[2]
        c.append(V((b.x * .945, b.y * .975 + (-.012 if i < 3 else 0), 2.29 + (.03 if i % 2 else -.02))))
        c.append(V((b.x * .975, b.y * .99, 2.155 + (.035 if i % 2 else -.02))))
        c.append(V((b.x * .93, b.y * .925, 2.05)))
        cols.append(c)
    full = cols + [[V((-p.x, p.y, p.z)) for p in c] for c in cols[-2:0:-1]]
    grid = [[c[i] for c in full] for i in range(6)]
    band = [(2, 3), (2, 3), (1, 1), (1, 2), (0, 2)]
    P = Part('Tunic_Top', 'Tunic', (0, 0, 2.0), 'Torso')
    sheet(P, grid, .03, 'green', lambda i, j: sh(*band[i]))

    # ---- tunic, leaf hem
    front = [(-.60, 1.565), (-.44, 1.555), (-.35, 1.70), (-.31, 1.475), (-.185, 1.57), (-.135, 1.41), (0, 1.31), (.14, 1.415),
             (.158, 1.545), (.20, 1.435), (.305, 1.475), (.34, 1.70), (.44, 1.565), (.60, 1.56)]
    back = [(.60, 1.55), (.48, 1.515), (.36, 1.62), (.27, 1.43), (.10, 1.36), (0, 1.355), (-.17, 1.40), (-.20, 1.51), (-.235, 1.42),
            (-.31, 1.45), (-.367, 1.61), (-.47, 1.515), (-.60, 1.56)]
    side = [(-.20, 1.60), (-.05, 1.53), (.10, 1.60), (.20, 1.50)]

    def flare(z):
        d = 1.95 - z
        return .475 + d * .34, -.355 - d * .10, .36 + d * .12

    def skirt(kind, val, z):
        hw, yf, yb = flare(z)
        if kind in 'LR':
            return V(((hw if kind == 'L' else -hw), val, z))
        x = val / .60 * hw if abs(val) > .44 else val * min(1, hw / .53)
        ch = max(0, abs(x) - (hw - .13)) / .13
        y = yf + ch * .13 if kind == 'F' else yb - ch * .13
        return V((x, y, z))
    col = [('F', x, z) for x, z in front] + [('L', y, z) for y, z in side] + [('B', x, z) for x, z in back] + [('R', y, z) for y, z in side[::-1]]
    P = Part('Tunic_Leaf_Hem', 'Tunic', (0, 0, 1.95), 'Torso')
    grid = [[skirt(k, a, 1.95) for k, a, z in col], [skirt(k, a, 1.79 + (.02 if i % 3 else -.02)) for i, (k, a, z) in enumerate(col)], [skirt(k, a, z) for k, a, z in col]]
    S = [sh(1, 3) for _ in col]
    sheet(P, grid, .028, 'green', lambda i, j: S[j] if i else sh(2, 3))

    # ---- belt
    P = Part('Belt', 'Belt_And_Accessories', (0, 0, 1.99), 'Torso', bevel=.012)
    loft(P, [ring(0, .512, -.395, .395, z, n=12, c=.27) for z in (1.89, 2.09)], 'belt', (1, 2))
    slab(P, [(.10, -.392, 1.905), (.335, -.392, 1.905), (.378, -.392, 1.94), (.378, -.392, 2.01), (.335, -.392, 2.07), (.10, -.392, 2.07)], (0, -.022, 0), 'belt', 3, (1, 2), 3)
    box(P, (-.265, -.400, 1.98), (-.235, -.392, 2.01), 'eye', 0)
    P = Part('Belt_Buckle', 'Belt_And_Accessories', (0, -.40, 1.985), 'Belt', bevel=.008)
    o, i, zc = (.142, .118), (.102, .078), 1.985
    q = lambda r: [(-r[0], -.45, zc - r[1]), (r[0], -.45, zc - r[1]), (r[0], -.45, zc + r[1]), (-r[0], -.45, zc + r[1])]
    a, b = [V(p) for p in q(o)], [V(p) for p in q(i)]
    d = V((0, .06, 0))
    v = a + b + [p + d for p in a] + [p + d for p in b]
    f, c = [], []
    for k in range(4):
        l = (k + 1) % 4
        f += [[k, l, 4 + l, 4 + k], [8 + k, 12 + k, 12 + l, 8 + l], [k, 8 + k, 8 + l, l], [4 + k, 4 + l, 12 + l, 12 + k]]
        c += [('gold', 2), ('gold', 0), ('gold', 1), ('gold', 1)]
    P.add(v, f, c)
    box(P, (-.138, -.468, 1.97), (-.015, -.42, 2.006), 'gold', 3)

    # ---- pouch on the left side
    P = Part('Belt_Pouch', 'Belt_And_Accessories', (.5, -.2, 2.08), 'Belt', bevel=.014)
    yz = lambda pts, x: [(x, y, z) for y, z in pts]
    slab(P, yz([(-.355, 1.76), (-.33, 1.73), (-.09, 1.73), (-.065, 1.76), (-.075, 2.08), (-.345, 2.08)], .49), (.145, 0, 0), 'belt', 1, (0, 1), 1)
    slab(P, yz([(-.36, 2.115), (-.36, 1.975), (-.30, 1.945), (-.21, 1.895), (-.12, 1.945), (-.06, 1.975), (-.06, 2.115)], .475), (.185, 0, 0), 'belt', 3, (1, 2), 3)
    slab(P, yz([(-.235, 1.965), (-.21, 1.94), (-.185, 1.965), (-.185, 1.995), (-.235, 1.995)], .65), (.022, 0, 0), 'gold', 3, 1)

    # ---- neck is part of the torso; head
    P = Part('Head', 'Head_And_Face', (0, .02, 2.98), 'Torso')
    c = .2
    loft(P, [ring(0, .235, -.27, .17, 2.955, 2.965, 16, .3), ring(0, .30, -.335, .22, 2.99, 3.01, 16, .3), ring(0, .345, -.378, .27, 3.065, 3.09, 16, c),
             ring(0, .355, -.392, .29, 3.27, 3.27, 16, c), ring(0, .35, -.388, .30, 3.64, 3.64, 16, c), ring(0, .30, -.31, .28, 3.82, 3.82, 16, c)],
         'skin', [(1, 1), (1, 2), (2, 3), (2, 3), (2, 3)])
    for k, q in enumerate(P.v):      # the two halves of the face fall back towards the ears
        q.y += {0: .085, 2: .085, 3: .12, 15: .12, 4: .14, 14: .14}.get(k % 16, 0)
    head = P
    tree = BVHTree.FromPolygons(head.v, head.f)

    def on(x, z, o=0.):
        h = tree.ray_cast(V((x, -2, z)), V((0, 1, 0)))[0]
        return V((x, h.y - o, z))

    def decal(P, pts, o, th, col, s):
        slab(P, [on(x, z, o) for x, z in pts], (0, th, 0), col, s, s)

    def oval(cx, cz, rx, rz, n=16):
        return [(cx + rx * math.cos(2 * math.pi * (k + .5) / n), cz + rz * math.sin(2 * math.pi * (k + .5) / n)) for k in range(n)]
    # snout ridge and nose
    P = Part('Nose', 'Head_And_Face', (0, -.39, 3.27), 'Head')
    y = -.39
    P.add([(-.055, y + .025, 3.57), (.055, y + .025, 3.57), (.05, y - .012, 3.50), (-.05, y - .012, 3.50), (.052, y - .036, 3.262), (-.052, y - .036, 3.262),
           (.095, y + .05, 3.25), (-.095, y + .05, 3.25)],
          [[0, 1, 2, 3], [3, 2, 4, 5], [1, 6, 4, 2], [0, 3, 5, 7], [5, 4, 6, 7], [0, 7, 6, 1]],
          [('skin', 2), ('skin', 3), ('skin', 1), ('skin', 1), ('skin', 1), ('skin', 1)])
    P.add([(-.076, y - .018, 3.266), (.076, y - .018, 3.266), (.05, y - .046, 3.258), (-.05, y - .046, 3.258), (.022, y - .034, 3.208), (-.022, y - .034, 3.208),
           (.022, y + .02, 3.205), (-.022, y + .02, 3.205), (.07, y + .04, 3.262), (-.07, y + .04, 3.262)],
          [[0, 3, 2, 1], [3, 5, 4, 2], [1, 2, 4], [0, 5, 3], [5, 7, 6, 4], [1, 4, 6, 8], [0, 9, 7, 5], [0, 1, 8, 9], [9, 8, 6, 7]], [('nose', 3), ('nose', 2)] + [('nose', 1)] * 7)
    # mouth
    P = Part('Mouth', 'Head_And_Face', (0, -.39, 3.14), 'Head')
    M = [(-.142, 3.176), (-.128, 3.158), (-.09, 3.140), (-.045, 3.133), (0, 3.131), (.045, 3.133), (.09, 3.140), (.128, 3.158), (.142, 3.176)]
    t = [.003, .006, .0065, .007, .007, .007, .0065, .006, .003]
    decal(P, [(x, z + k) for (x, z), k in zip(M, t)] + [(x, z - k) for (x, z), k in list(zip(M, t))[::-1]], .007, .02, 'eye', 1)
    decal(P, [(-.004, 3.135), (.004, 3.135), (.004, 3.215), (-.004, 3.215)], .006, .02, 'nose', 0)
    decal(P, [(-.034, 3.078), (0, 3.084), (.034, 3.078), (0, 3.090)], .005, .02, 'nose', 2)
    # eyes and brows
    for s, nm in ((-1, 'Right'), (1, 'Left')):
        P = Part(f'{nm}_Eye', 'Head_And_Face', (s * .176, -.39, 3.385), 'Head')
        cx, cz = s * .178, 3.385
        lid = [(cx + s * dx, cz + dz) for dx, dz in ((-.083, .012), (-.076, .052), (-.045, .086), (0, .097), (.045, .088), (.078, .058), (.094, .018), (.082, -.012), (.0, -.02), (-.07, -.012))]
        decal(P, lid, .005, .02, 'eye', 0)
        decal(P, oval(cx, cz - .003, .075, .083), .009, .02, 'white', 2)
        ix = s * .160
        decal(P, oval(ix, cz - .001, .054, .080), .013, .02, 'eye', 1)
        decal(P, oval(ix, cz - .038, .036, .036, 12), .016, .02, 'eye', 2)
        decal(P, oval(ix, cz + .004, .034, .050, 12), .019, .02, 'eye', 0)
        decal(P, oval(ix - .018, cz + .031, .016, .017, 10), .023, .02, 'white', 3)
        P = Part(f'{nm}_Eyebrow', 'Head_And_Face', (s * .18, -.39, 3.52), 'Head')
        b = [(.078, 3.492), (.074, 3.545), (.15, 3.556), (.235, 3.552), (.268, 3.528), (.292, 3.488), (.235, 3.507), (.15, 3.506)]
        pts = [on(s * x, z, .022) for x, z in b]
        slab(P, pts, (0, .05, 0), 'hair', 2, 1)

    # ---- ears
    for s, nm in ((-1, 'Right'), (1, 'Left')):
        P = Part(f'{nm}_Ear', 'Ears', (s * .35, .05, 3.40), 'Head')
        m = lambda p: V((s * p[0], p[1], p[2]))
        rim = [V(p) for p in ((.33, .02, 3.495), (.49, .09, 3.545), (.64, .215, 3.578), (.775, .35, 3.565), (.68, .255, 3.435), (.565, .14, 3.335), (.44, .06, 3.292), (.33, .02, 3.30))]
        n = V((.62, -.78, .05)).normalized()
        ctr = V((.50, .105, 3.435))
        inn = [ctr + (p - ctr) * (.74 if k != 3 else .80) + n * .004 for k, p in enumerate(rim)]
        bk = [ctr + (p - ctr) * .72 - n * .085 for p in rim]
        val = [ctr - n * .048]
        v = [m(p) for p in rim + inn + bk + val]
        f, c = [], []
        for k in range(8):
            l = (k + 1) % 8
            f += [[k, l, 8 + l, 8 + k], [8 + k, 8 + l, 24], [l, k, 16 + k, 16 + l]]
            c += [('skin', 3 if k < 3 else 2), ('inner', 0 if k < 3 else 2 if k < 6 else 1), ('skin', 1 + k % 2)]
        f.append(list(range(16, 24))[::-1])
        c.append(('skin', 1))
        P.add(v, f, c)

    # ---- hair: base volumes
    P = Part('Hair_Base', 'Hair', (0, .1, 3.6), 'Head')
    loft(P, [ring(0, .385, -.395, .415, 3.70, 3.66, 12, .42), ring(0, .40, -.415, .43, 3.77, 3.74, 12, .42), ring(0, .335, -.33, .37, 3.88, 3.87, 12, .42), ring(0, .15, -.13, .19, 3.945, 3.955, 12, .42)],
         'hair', (1, 2), .014)
    loft(P, [ring(0, .345, .06, .35, 3.075, n=12, c=.42), ring(0, .385, .03, .40, 3.28, n=12, c=.42), ring(0, .41, -.02, .445, 3.52, n=12, c=.42), ring(0, .395, -.10, .43, 3.76, n=12, c=.42)],
         'hair', [(0, 1), (1, 2), (1, 2)], .014)
    # ---- bangs and side locks: path, half width, ridge, facing
    P = Part('Hair_Front', 'Hair', (0, -.3, 3.8), 'Head')
    for pts, w, t, n, b in (
            (((.10, -.24, 3.90), (-.10, -.41, 3.86), (-.27, -.445, 3.745), (-.40, -.37, 3.63), (-.445, -.27, 3.52)), .15, .10, (-.35, -1, .35), 2),
            (((-.02, -.22, 3.92), (-.20, -.38, 3.89), (-.37, -.36, 3.79), (-.48, -.26, 3.67)), .095, .085, (-.4, -1, .7), 1),
            (((.12, -.26, 3.90), (.02, -.42, 3.84), (-.035, -.475, 3.72), (-.052, -.455, 3.555)), .115, .095, (0, -1, .25), 1),
            (((.02, -.25, 3.92), (.13, -.40, 3.84), (.205, -.455, 3.73), (.245, -.43, 3.585)), .105, .09, (.1, -1, .3), 2),
            (((.16, -.22, 3.90), (.29, -.36, 3.80), (.36, -.385, 3.70), (.375, -.34, 3.56)), .10, .08, (.5, -1, .3), 0),
            (((.26, -.24, 3.82), (.38, -.27, 3.74), (.45, -.22, 3.66), (.455, -.13, 3.55)), .10, .06, (1, -.6, .4), 1),
            (((.33, -.12, 3.80), (.42, -.12, 3.735), (.505, -.10, 3.645)), .07, .045, (.8, -.6, .8), 0),
            (((-.32, -.10, 3.82), (-.42, -.12, 3.755), (-.51, -.12, 3.745)), .06, .045, (-.4, -.8, .8), 1),
            (((-.33, -.16, 3.75), (-.42, -.18, 3.675), (-.495, -.17, 3.645)), .06, .045, (-.4, -.8, .8), 0)):
        lock(P, pts, w, t, n, base=b)
    P = Part('Hair_Top_Tuft', 'Hair', (.08, -.1, 3.9), 'Head')
    lock(P, [(.17, -.05, 3.86), (.08, -.10, 3.95), (-.03, -.12, 3.965), (-.105, -.11, 4.035)], .085, .06, (0, -.5, 1), base=1)
    lock(P, [(.02, .0, 3.90), (.09, -.13, 3.95), (.16, -.24, 3.92), (.17, -.30, 3.85)], .08, .05, (.2, -.4, 1), base=2)
    P = Part('Hair_Sides', 'Hair', (0, .0, 3.6), 'Head')
    for s in (-1, 1):
        for pts, w, t, n, b in (
                (((.33, -.16, 3.74), (.375, -.12, 3.58), (.382, -.105, 3.42), (.375, -.075, 3.235)), .105, .04, (1, -.1, 0), 1),
                (((.36, .02, 3.76), (.425, .08, 3.66), (.45, .20, 3.57), (.46, .34, 3.46)), .10, .05, (1, 0, .5), 2),
                (((.36, .16, 3.42), (.40, .20, 3.31), (.425, .19, 3.22), (.475, .16, 3.155)), .075, .045, (1, -.1, 0), 1),
                (((.33, .22, 3.36), (.365, .25, 3.22), (.36, .26, 3.13), (.375, .24, 3.035)), .085, .045, (1, .2, 0), 0),
                (((.36, .30, 3.55), (.42, .33, 3.40), (.43, .36, 3.30), (.455, .37, 3.20)), .085, .05, (1, .5, 0), 1)):
            lock(P, [(s * p[0], p[1], p[2]) for p in pts], w, t, (s * n[0], n[1], n[2]), base=b)
    P = Part('Hair_Back', 'Hair', (0, .4, 3.6), 'Head')
    for x, y, zt, w, b in ((-.30, .33, 2.985, .10, 2), (-.155, .39, 2.99, .11, 0), (0, .415, 2.945, .125, 1), (.155, .39, 2.98, .11, 0), (.30, .33, 2.99, .10, 2)):   # nape
        lock(P, [(x * 1.02, y + .01, 3.50), (x * 1.04, y + .035, 3.32), (x * 1.02, y + .015, 3.12), (x * 1.03, y - .005, zt)], w, .05, (x * 1.6, 1, 0), base=b)
    for x, y, zt, w, b in ((-.34, .33, 3.36, .10, 1), (-.19, .425, 3.34, .11, 2), (.0, .455, 3.28, .12, 1), (.19, .425, 3.36, .11, 2), (.34, .33, 3.34, .10, 1)):   # crown layer
        lock(P, [(x * .55, y * .62, 3.90), (x * .95, y - .02, 3.74), (x * 1.04, y + .01, 3.56), (x * 1.06, y + .055, zt)], w, .05, (x * 1.6, 1, .25), base=b)

    # ---- horns: overlapping segments with dark grooves
    for s, nm in ((-1, 'Right'), (1, 'Left')):
        P = Part(f'{nm}_Horn', 'Horns', (s * .23, -.10, 3.72), 'Head')
        path = smooth([(.215, -.135, 3.72), (.275, -.045, 3.94), (.355, .11, 4.065), (.445, .285, 4.085), (.535, .45, 4.02), (.605, .585, 3.895)], 5)
        L = [0]
        for a, b in zip(path, path[1:]):
            L.append(L[-1] + (b - a).length)

        def at(t):
            d = t * L[-1]
            k = max(0, min(next((i for i in range(len(L) - 1) if L[i + 1] >= d), len(L) - 2), len(L) - 2))
            return path[k].lerp(path[k + 1], (d - L[k]) / (L[k + 1] - L[k]))
        rad = lambda t: .150 * (1 - t) ** .74 + .012

        def sec(t, k):
            d = (at(min(t + .03, 1)) - at(max(t - .03, 0))).normalized()
            u = V((1, -.45, 0))
            u = (u - d * u.dot(d)).normalized()
            w = d.cross(u)
            return [at(t) + (u * x * .88 + w * y) * rad(t) * k for x, y in shape(8, .5)]
        ts = [0, .15, .28, .40, .51, .61, .70, .78]
        rings, col = [], []
        for a, b in zip(ts, ts[1:]):
            rings += [sec(a, .985), sec(a + .007, 1.03), sec(b - .007, 1.03)]
            col += [0, None, 0]
        rings += [sec(.78, .985), sec(.79, 1.02), sec(.90, .95), sec(1, .25)]
        col += [0, None, None]
        n = 8
        side = [2, 2, 3, 2, 1, 1, 2, 1]
        f, c = [], []
        for i in range(len(rings) - 1):
            for k in range(n):
                l = (k + 1) % n
                f.append([i * n + k, i * n + l, (i + 1) * n + l, (i + 1) * n + k])
                c.append(('horn', 0 if col[i] == 0 else max(1, min(3, side[k] + R.choice((0, 0, -1)))) if i < len(rings) - 3 else 1))
        f += [list(range(n))[::-1], [(len(rings) - 1) * n + k for k in range(n)]]
        c += [('horn', 0), ('horn', 1)]
        P.add([V((s * p.x, p.y, p.z)) for r in rings for p in r], f, c)

    # ---- arms
    def tilt(c, hx, hy, ax, n=8, ch=.38):
        ax = V(ax).normalized()
        w = V((0, 1, 0))
        w = (w - ax * w.dot(ax)).normalized()
        u = w.cross(ax).normalized()
        return [V(c) + u * x * hx + w * y * hy for x, y in shape(n, ch)]
    for s, nm in ((-1, 'Right'), (1, 'Left')):
        mir = lambda rs: [[V((s * p.x, p.y, p.z)) for p in r] for r in rs]
        P = Part(f'{nm}_Upper_Arm', 'Arms_And_Hands', (s * .60, .06, 2.80), 'Torso', bevel=.014)
        ax = (.24, .12, -.96)
        loft(P, mir([tilt((.625, .06, 2.90), .09, .13, (.35, 0, -1)), tilt((.635, .062, 2.85), .135, .19, (.30, 0, -1)), tilt((.665, .075, 2.70), .152, .212, ax),
                     tilt((.727, .105, 2.51), .16, .212, ax), tilt((.79, .135, 2.32), .160, .205, (.22, .0, -.97))]), 'skin', [(2, 3), (2, 3), (1, 2), (1, 2)])
        P = Part(f'{nm}_Forearm', 'Arms_And_Hands', (s * .79, .135, 2.32), f'{nm}_Upper_Arm', bevel=.016)
        loft(P, mir([tilt((.765, .125, 2.40), .13, .17, ax), tilt((.79, .135, 2.325), .163, .208, (.22, 0, -.97)), tilt((.845, .085, 2.10), .172, .204, (.2, -.22, -.95)),
                     tilt((.892, .035, 1.895), .180, .196, (.16, -.2, -.97))]), 'skin', [(2, 2), (2, 3), (2, 3)])
        P = Part(f'{nm}_Hand', 'Arms_And_Hands', (s * .895, .02, 1.89), f'{nm}_Forearm', bevel=.022)
        loft(P, mir([tilt((.89, .03, 1.95), .10, .12, (0, 0, -1)), tilt((.91, -.02, 1.80), .105, .12, (0, 0, -1))]), 'skin', (1, 2))
        px = [(100, 1192), (178, 1192), (215, 1228), (232, 1290), (222, 1345), (188, 1345), (165, 1302), (163, 1250), (92, 1284), (97, 1312), (127, 1365), (125, 1400), (97, 1415), (50, 1385), (26, 1312), (31, 1250), (58, 1213)]
        slab(P, [(s * (583 - x) / 498, -.225, (2136 - z) / 498) for x, z in px], (0, .375, 0), 'skin', 2, (2, 3), 2)

    # ---- goat legs
    for s, nm in ((-1, 'Right'), (1, 'Left')):
        rr = lambda cx, hw, yf, yb, zf, zb, n=12, c=.42: ring(s * cx, hw, yf, yb, zf, zb, n, c)
        P = Part(f'{nm}_Thigh', 'Goat_Legs', (s * .34, .0, 1.62), 'Torso')
        loft(P, [rr(.33, .19, -.28, .27, 1.74, 1.74), rr(.355, .215, -.325, .26, 1.55, 1.52), rr(.385, .232, -.365, .20, 1.34, 1.34), rr(.40, .232, -.395, .145, 1.13, 1.19), rr(.40, .205, -.355, .20, .985, 1.09)],
             'fur', [(1, 2), (1, 3), (1, 3), (1, 2)], .012)
        for x, y, z, n, w in ((.575, -.10, 1.46, (1, -.2, 0), .10), (.58, .08, 1.44, (1, .3, 0), .10), 
                              (.45, .20, 1.44, (.2, 1, 0), .11), (.30, .18, 1.42, (-.2, 1, 0), .10)):
            n = V(n).normalized()
            q = V((x, y, z))
            pts = [q - n * .02, q + n * .012 + V((0, 0, -.12)), q + n * (.055 if abs(n.x) > .5 else .035 if n.y < 0 else .02) + V((0, -.03 if n.y < -.5 else -.04 if n.y > .5 else 0, -.25))]
            lock(P, [(s * p.x, p.y, p.z) for p in pts], w, .035, (s * n.x, n.y, n.z), 'fur', sh(1, 2))
        for x, z in ((.485, .0), (.325, -.04)):
            lock(P, [(s * x, -.325, 1.44 + z), (s * x, -.378, 1.31 + z), (s * x, -.412, 1.13 + z)], .10, .014, (0, -1, 0), 'fur', 1)
        P = Part(f'{nm}_Shank', 'Goat_Legs', (s * .40, -.18, 1.06), f'{nm}_Thigh')
        loft(P, [rr(.40, .185, -.33, .12, 1.08, 1.19), rr(.40, .208, -.352, .215, .975, 1.085), rr(.385, .185, -.17, .335, .855, .985), rr(.365, .165, .03, .415, .735, .885)],
             'fur', [(1, 2), (0, 2), (0, 1)], .008)
        P = Part(f'{nm}_Cannon', 'Goat_Legs', (s * .365, .24, .83), f'{nm}_Shank')
        zig = [(.225 if k % 2 else .315) + R.uniform(-.012, .012) for k in range(16)]
        hem = rr(.42, .232, -.20, .285, 0, 0, 16)
        low = [V((p.x, p.y, z)) for p, z in zip(hem, zig)]
        loft(P, [rr(.365, .145, .06, .385, .80, .90, 16), rr(.360, .160, .015, .375, .69, .77, 16), rr(.375, .172, -.055, .315, .52, .56, 16), rr(.40, .20, -.13, .285, .40, .41, 16), low, rr(.42, .19, -.15, .24, .345, .345, 16)],
             'fur', [(1, 2), (1, 2), (1, 3), (2, 3), (0, 0)], .007)
        for pts, w in ((((.365, .37, .97), (.365, .425, .88), (.365, .43, .74)), .085), (((.29, .34, .93), (.285, .39, .85), (.28, .39, .77)), .055), (((.45, .34, .93), (.455, .39, .85), (.46, .39, .765)), .055)):
            lock(P, [(s * x, y, z) for x, y, z in pts], w, .04, (0, 1, .1), 'fur', 2)
        P = Part(f'{nm}_Hoof', 'Hooves', (s * .42, .05, .33), f'{nm}_Cannon', bevel=.01)
        loft(P, [ring(s * .425, .14, -.06, .16, .36, n=8, c=.4), ring(s * .43, .188, -.10, .205, .25, n=8, c=.4), ring(s * .445, .222, -.10, .215, .12, n=8, c=.4), ring(s * .45, .235, -.10, .225, 0, n=8, c=.4)], 'hoof', (0, 2))
        for e in (-1, 1):   # two toes
            rs = []
            for z, g, w, yf in ((.36, .003, .14, -.08), (.26, .008, .19, -.19), (.12, .028, .222, -.29), (0, .045, .236, -.335)):
                rs.append([V((s * (.425 + .025 * (1 - z / .36)) + e * x, y, z)) for x, y in ((g, yf + .008), (g + (w - g) * .55, yf), (w, yf + .13), (w - .004, .06), (g, .06))])
            f = [[4, 3, 2, 1, 0], [15, 16, 17, 18, 19]] + [[i * 5 + k, i * 5 + (k + 1) % 5, i * 5 + 5 + (k + 1) % 5, i * 5 + 5 + k] for i in range(3) for k in range(5)]
            P.add([p for r in rs for p in r], f, [('hoof', 1), ('hoof', 0)] + [('hoof', (1 + i, 1 + i // 2, 1, 0, 0)[k]) for i in (2, 1, 0) for k in range(5)])

    # ---- tail
    P = Part('Tail', 'Tail', (0, .36, 1.82), 'Torso')
    kite = lambda y, hw, z0, z1, k=.45: [V((0, y, z1)), V((hw * .62, y, z0 + (z1 - z0) * .78)), V((hw, y, z0 + (z1 - z0) * k)), V((0, y, z0)), V((-hw, y, z0 + (z1 - z0) * k)), V((-hw * .62, y, z0 + (z1 - z0) * .78))]
    loft(P, [kite(.33, .07, 1.74, 1.90), kite(.47, .135, 1.69, 1.885), kite(.62, .145, 1.735, 1.905), kite(.72, .075, 1.83, 1.94), kite(.81, .006, 1.972, 1.985)], 'fur', (0, 2))
    loft(P, [kite(.38, .05, 1.65, 1.76, .6), kite(.52, .13, 1.595, 1.80, .6), kite(.655, .125, 1.60, 1.83, .6), kite(.73, .07, 1.70, 1.84, .6), kite(.79, .006, 1.80, 1.81, .6)], 'cream', (1, 3))
    for s in (-1, 1):
        lock(P, [(s * .09, .42, 1.80), (s * .145, .56, 1.755), (s * .15, .70, 1.71)], .06, .03, (s, .1, .3), 'fur', 1)
        lock(P, [(s * .06, .55, 1.86), (s * .11, .66, 1.835), (s * .085, .77, 1.835)], .05, .03, (s, .2, .5), 'fur', 1)
        lock(P, [(s * .08, .52, 1.70), (s * .115, .62, 1.655), (s * .11, .72, 1.63)], .05, .03, (s, .2, -.3), 'cream', 1)
    for q in P.v:
        q.x *= 1.25
        q.z = 1.80 + (q.z - 1.80) * (1.12 if q.z < 1.80 else 1)


# ---------------------------------------------------------------- to Blender
GROUPS = ['Head_And_Face', 'Hair', 'Horns', 'Ears', 'Torso', 'Arms_And_Hands', 'Tunic', 'Belt_And_Accessories', 'Goat_Legs', 'Hooves', 'Tail']


def finish():
    top = bpy.data.collections.new(NAME)
    bpy.context.scene.collection.children.link(top)
    cols = {}
    for g in GROUPS:
        cols[g] = bpy.data.collections.new('MS_' + g)
        top.children.link(cols[g])
    root = bpy.data.objects.new(NAME + '_Root', None)
    root.empty_display_size = .4
    top.objects.link(root)
    objs = {root.name: root}
    zs = [v.z for p in PARTS.values() for v in p.v]
    k = HEIGHT / (max(zs) - min(zs))
    z0 = min(zs)
    fix = lambda q: V((q.x * k, q.y * k, (q.z - z0) * k))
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
        if p.bevel:
            es = [e for e in bm.edges if len(e.link_faces) == 2 and e.calc_face_angle(0) > math.radians(52)]
            bmesh.ops.bevel(bm, geom=es, offset=p.bevel, segments=1, profile=.5, affect='EDGES', clamp_overlap=True, material=-1)
        bmesh.ops.triangulate(bm, faces=bm.faces[:], quad_method='SHORT_EDGE')
        bmesh.ops.dissolve_degenerate(bm, dist=1e-5, edges=bm.edges[:])
        bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 3])
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
        uv = bm.loops.layers.uv.new('UVMap')
        code = bm.faces.layers.int['code']
        for face in bm.faces:
            r, s = divmod(face[code], 4)
            face.material_index = mats.index(MAT[KEYS[r]])
            for l in face.loops:
                l[uv].uv = ((s + .5) / 4, (r + .5) / len(KEYS))
        bm.faces.layers.int.remove(code)
        bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context='VERTS')
        bm.to_mesh(me)
        bm.free()
        me.shade_flat()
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
result = {'tris': sum(tris.values()), 'objects': len(tris), 'top': sorted(tris.items(), key=lambda x: -x[1])[:10]}
