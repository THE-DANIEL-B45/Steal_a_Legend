# Moonveil Stag, Legendary Forest Guardian, traced from the reference sheet.
# Units while modelling are pixels of the reference: (X, sx, sy), where X is the distance from the
# centre line, sx goes from muzzle to tail in the SIDE view and sy goes down. P() converts to metres.
# Running it again rebuilds the model. It only defines and builds; render with sheet() and hero().
import bpy, bmesh, math, os
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree

FOLDER = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\Moonveil_Stag"
K = 1 / 160.0
GROUND = 585.0
CENTER = 880.0


def P(X, sx, sy):
    return Vector((X * K, (sx - CENTER) * K, (GROUND - sy) * K))


scene = bpy.context.scene

# ---------------------------------------------------------------- clean only what this script made before
old = bpy.data.collections.get("Moonveil_Stag")
if old:
    for o in list(old.all_objects):
        bpy.data.objects.remove(o, do_unlink=True)
    for c in list(old.children_recursive):
        bpy.data.collections.remove(c)
    bpy.data.collections.remove(old)
for block in (bpy.data.meshes, bpy.data.cameras, bpy.data.lights, bpy.data.materials, bpy.data.curves):
    for d in list(block):
        if d.users == 0:
            block.remove(d)


def collection(name, parent):
    c = bpy.data.collections.new(name)
    parent.children.link(c)
    return c


COL = collection("Moonveil_Stag", scene.collection)
CAMERAS = collection("Cameras", COL)
LIGHTING = collection("Lighting", COL)

# ---------------------------------------------------------------- one palette, one material
PALETTE = [
    ("white", "F6F0DD"), ("ivory", "ECE3CC"), ("cream", "D3C9AF"), ("moss", "98A664"), ("moss_dark", "7B8850"), ("moss_light", "B6BF86"), ("pale", "CFDCA2"),
    ("leaf_light", "A8C07C"), ("leaf", "88A663"), ("leaf_dark", "66874E"), ("forest", "506D42"), ("forest_dark", "3B5234"), ("olive", "6B7549"), ("olive_dark", "4E5935"),
    ("bark", "86624A"), ("bark_light", "9B7458"), ("bark_dark", "553B2C"), ("wood", "705744"), ("wood_light", "8D7055"), ("wood_dark", "4B392B"), ("tan", "CDAF7E"),
    ("tan_dark", "A98B5D"), ("gold", "C69B4C"), ("gold_light", "E8CB7C"), ("gold_dark", "8A6733"), ("bronze", "A98A57"), ("bird", "6E7B80"), ("bird_light", "879498"),
    ("bird_dark", "566165"), ("ink", "20241F"), ("iris", "B9D94C"), ("iris_light", "F3FCAE"), ("iris_deep", "7E9E33"), ("iris_glow", "DDF07A"), ("ear", "EDD6C2"), ("ear_pink", "DDB79F"),
    ("petal", "F8F0D8"), ("petal_dark", "EBDDB8"), ("pollen", "F2AE42"), ("pollen_dark", "D98B2B"), ("nose", "5A4A40"), ("nose_light", "7A6858")]
INDEX = {n: i for i, (n, _) in enumerate(PALETTE)}
CELL, GRID = 16, 7


def srgb(hx):
    return [int(hx[i:i + 2], 16) / 255 for i in (0, 2, 4)]


def lin(c):
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


img = bpy.data.images.get("Moonveil_Stag_Palette")
if img:
    bpy.data.images.remove(img)
img = bpy.data.images.new("Moonveil_Stag_Palette", CELL * GRID, CELL * GRID)
px = np.ones((CELL * GRID, CELL * GRID, 4), dtype=np.float32)
for i, (_, hx) in enumerate(PALETTE):
    r, c = divmod(i, GRID)
    px[r * CELL:(r + 1) * CELL, c * CELL:(c + 1) * CELL, :3] = srgb(hx)
img.pixels = px.ravel()
img.filepath_raw = os.path.join(FOLDER, "Moonveil_Stag_Palette.png")
img.file_format = 'PNG'
img.save()

MAT = bpy.data.materials.new("M_Moonveil_Stag")
MAT.use_nodes = True
nt = MAT.node_tree
bsdf = nt.nodes["Principled BSDF"]
bsdf.inputs["Roughness"].default_value = 0.8
bsdf.inputs["Specular IOR Level"].default_value = 0.2
tex = nt.nodes.new("ShaderNodeTexImage")
tex.image = img
tex.interpolation = 'Closest'
tex.location = (-320, 200)
nt.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
GOLD = MAT.copy()                      # same palette, slightly metallic
GOLD.name = "M_Moonveil_Stag_Gold"
shader = GOLD.node_tree.nodes["Principled BSDF"]
shader.inputs["Metallic"].default_value = 0.35
shader.inputs["Roughness"].default_value = 0.45

# ---------------------------------------------------------------- mesh helpers
PARTS = {}


def add(bm, part):
    me = bpy.data.meshes.new("tmp")
    bm.to_mesh(me)
    bm.free()
    PARTS.setdefault(part, bmesh.new()).from_mesh(me)
    bpy.data.meshes.remove(me)


def commit(bm, part, color, bevel=0.0, angle=30, paint=None):
    """closes one solid, colours its faces and adds it to a part"""
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    for f in bm.faces:
        f.material_index = INDEX[color]
        if paint:
            c = paint(f.normal, f.calc_center_median())
            if c:
                f.material_index = INDEX[c]
    if bevel:
        edges = [e for e in bm.edges if len(e.link_faces) == 2 and e.calc_face_angle(0) > math.radians(angle)]
        bmesh.ops.bevel(bm, geom=edges, offset=bevel * K, offset_type='OFFSET', segments=1, profile=0.5,
                        affect='EDGES', clamp_overlap=True, material=-1)
        bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=0.1 * K)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4], ngon_method='EAR_CLIP')
    bmesh.ops.dissolve_degenerate(bm, dist=0.02 * K, edges=bm.edges[:])
    add(bm, part)


def skin(bm, rings, caps=(True, True), closed=False):
    vr = [[bm.verts.new(p) for p in r] for r in rings]
    n = len(vr[0])
    for a, b in zip(vr, vr[1:] + (vr[:1] if closed else [])):
        for k in range(n):
            bm.faces.new((a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]))
    if caps[0] and not closed:
        bm.faces.new(vr[0])
    if caps[1] and not closed:
        bm.faces.new(vr[-1])
    return vr


def octagon(x0, x1, y0, y1, ch):
    c = min(ch, (x1 - x0) * 0.45, (y1 - y0) * 0.45)
    return [(x0 + c, y0), (x1 - c, y0), (x1, y0 + c), (x1, y1 - c), (x1 - c, y1), (x0 + c, y1), (x0, y1 - c), (x0, y0 + c)]


def column(s, rows, ch):
    """rows: sy, sx0, sx1, X0, X1 -> horizontal sections"""
    return [[P(s * x, sx, r[0]) for sx, x in octagon(r[1], r[2], r[3], r[4], ch)] for r in rows]


def upright(rows, power, n=12):
    """rows: sy, front, back, half width -> horizontal rings"""
    out = []
    for sy, front, back, w in rows:
        ring = []
        for k in range(n):
            q = 2 * math.pi * (k + 0.5) / n
            c, s = math.cos(q), math.sin(q)
            c, s = math.copysign(abs(c) ** power, c), math.copysign(abs(s) ** power, s)
            ring.append(P(w * s, (front + back) / 2 - (back - front) / 2 * c, sy))
        out.append(ring)
    return out


def body_ring(sx, top, bot, w, n=12, power=0.72):
    out = []
    for i in range(n):
        a = 2 * math.pi * (i + 0.5) / n
        c, s = math.cos(a), math.sin(a)
        c, s = math.copysign(abs(c) ** power, c), math.copysign(abs(s) ** power, s)
        out.append(P(w * s, sx, (top + bot) / 2 - (bot - top) / 2 * c))
    return out


def tree(*parts):
    out = []
    for part in parts:
        tmp = PARTS[part].copy()
        bmesh.ops.triangulate(tmp, faces=tmp.faces[:])
        out.append((part, BVHTree.FromBMesh(tmp)))
        tmp.free()
    return out


def flip(v, s):
    return Vector((v[0] * s, v[1], v[2]))


TUFT = ((0, .62), (.38, 1), (.74, .66), (1, 0))
SPIKE = ((0, .8), (.3, 1), (1, 0))
LEAF = ((0, .15), (.4, 1), (1, 0))
PETAL = ((0, .3), (.55, 1), (.86, .72), (1, .22))
PETAL_SMALL = ((0, .35), (.62, 1), (1, .35))


def blade(part, color, A, B, w, N, thick=4.0, prof=TUFT, bend=0.0, ridge=.8, back=.5, paint=None):
    """pointed solid from A to B: fur tuft, leaf, petal or feather. N is its outer side; ridge < 0 makes a groove"""
    D = (B - A).normalized()
    N = Vector(N)
    N = (N - D * N.dot(D)).normalized()
    S = D.cross(N)
    bm = bmesh.new()
    rings = []
    for t, f in prof:
        c = A.lerp(B, t) + N * bend * 4 * t * (1 - t) * K
        if f == 0:
            rings.append([bm.verts.new(c)])
        else:
            h = thick * (.5 + .5 * f) * K
            rings.append([bm.verts.new(p) for p in (c - S * w * f * K, c + N * h * ridge, c + S * w * f * K, c - N * h * back)])
    for a, b in zip(rings, rings[1:]):
        for k in range(4):
            if len(b) == 1:
                bm.faces.new((a[k], a[(k + 1) % 4], b[0]))
            else:
                bm.faces.new((a[k], a[(k + 1) % 4], b[(k + 1) % 4], b[k]))
    bm.faces.new(rings[0])
    if len(rings[-1]) == 4:
        bm.faces.new(rings[-1])
    commit(bm, part, color, paint=paint)


def tube(part, color, pts, sides=7, paint=None):
    """pts: (point, radius); the last radius may be tiny to end in a tip"""
    C = [p for p, _ in pts]
    N = None
    rings = []
    for i, (c, r) in enumerate(pts):
        D = (C[min(i + 1, len(C) - 1)] - C[max(i - 1, 0)]).normalized()
        N = D.orthogonal() if N is None else N
        N = (N - D * N.dot(D)).normalized()
        B = D.cross(N)
        rings.append([c + (N * math.cos(q) + B * math.sin(q)) * r * K for q in (2 * math.pi * k / sides for k in range(sides))])
    bm = bmesh.new()
    skin(bm, rings)
    commit(bm, part, color, paint=paint)


def curve(points, steps):
    """Catmull-Rom through (X, sx, sy, radius)"""
    pts = [Vector(p) for p in points]
    pts = [pts[0] * 2 - pts[1]] + pts + [pts[-1] * 2 - pts[-2]]
    out = []
    for i in range(1, len(pts) - 2):
        a, b, c, d = pts[i - 1:i + 3]
        for k in range(steps):
            t = k / steps
            out.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return out + [pts[-2]]


def gem(part, color, c, a, b, d, U, V, N):
    """stretched octahedron"""
    bm = bmesh.new()
    U, V, N = (Vector(v).normalized() * K for v in (U, V, N))
    p = [bm.verts.new(c + v) for v in (U * a, V * b, -U * a, -V * b)]
    for tip in (bm.verts.new(c + N * d), bm.verts.new(c - N * d)):
        for k in range(4):
            bm.faces.new((p[k], p[(k + 1) % 4], tip))
    commit(bm, part, color, paint=lambda n, c: "gold_light" if color == "gold" and n.z > .35 else None)


def polar(trees, axis, sy, th, s=1):
    """surface around a vertical axis (X, sx): th 0 is the front, 90 the outer side, 180 the back"""
    q = math.radians(th)
    D = Vector((s * math.sin(q), -math.cos(q), 0))
    O = P(s * axis[0], axis[1], sy)
    best = None
    for _, t in trees:
        hit = t.ray_cast(O, D)
        if hit[0] and (best is None or hit[3] > best[1]):
            best = (hit[0], hit[3])
    return (best[0] if best else None), D


def tuft(part, trees, axis, th, y0, y1, w, lift=4, color="white", s=1, thick=5, drift=0, bend=1.5):
    A, D = polar(trees, axis, y0, th, s)
    while A is None:                         # starts above the rim
        y0 += 1
        A, D = polar(trees, axis, y0, th, s)
    B, D2 = polar(trees, axis, y1, th + drift, s)
    if B is None or (B - A).dot(D) < -(y1 - y0) * .5 * K:
        B = A.copy()
        B.z = P(0, 0, y1).z
        B -= D * (y1 - y0) * .18 * K
    blade(part, color, A - D * 1.5 * K, B + D2 * lift * K, w, D, thick, bend=bend)


def on_side(trees, s, sx, sy, lift=0.0):
    """point on the surface as seen in the SIDE view: position, normal, part"""
    best = None
    for part, t in trees:
        hit = t.ray_cast(P(s * 260, sx, sy), Vector((-s, 0, 0)))
        if hit[0] and (best is None or hit[3] < best[0]):
            best = (hit[3], hit[0], hit[1], part)
    n = best[2] if best[2].x * s > 0 else -best[2]
    return best[1] + n * lift * K, n, best[3]


def side_tuft(trees, s, a, b, w, lift=4, color="white", thick=4):
    A, n, part = on_side(trees, s, *a, -1.2)
    try:
        B = on_side(trees, s, *b, lift)[0]
    except TypeError:
        B = P(0, *b)
        B.x = A.x
    blade(part, color, A, B, w, n, thick, SPIKE)


def under(n, c):                      # faces that look down are a tone darker
    return "ivory" if n.z < -0.5 else None


def golden(n, c):
    return "gold_light" if n.z > .45 else "gold_dark" if n.z < -.5 else None


# ---------------------------------------------------------------- shapes used only by this creature
BIG_LEAF = ((0, .15), (.35, 1), (.7, .68), (1, 0))


def Y(c):
    return GROUND - c.z / K


def SX(c):
    return c.y / K + CENTER


def duo(part, a, b, A, B, w, N, thick=3.0, prof=BIG_LEAF, bend=1.5, ridge=.8, back=.5):
    """leaf with one tone on each side of its rib"""
    D = (B - A).normalized()
    n = Vector(N)
    S = D.cross((n - D * n.dot(D)).normalized())
    blade(part, a, A, B, w, N, thick, prof, bend, ridge, back, paint=lambda n, c: b if n.dot(S) > 0 else None)


def lathe(part, color, c, profile, n=8, paint=None):
    """profile: (radius, px below c)"""
    bm = bmesh.new()
    skin(bm, [[c + Vector((r * math.cos(q), r * math.sin(q), -y)) * K for q in (2 * math.pi * (k + .5) / n for k in range(n))] for r, y in profile])
    commit(bm, part, color, paint=paint)


def ball(part, color, c, r, sub=1, paint=None):
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=r * K)
    bmesh.ops.translate(bm, verts=bm.verts[:], vec=c)
    commit(bm, part, color, paint=paint)


def crescent(part, color, c, r, U, V, N, wide=.5, h=.16, a0=35, a1=325, steps=12, paint=None):
    """moon whose opening looks along U"""
    U, V, N = (Vector(v).normalized() for v in (U, V, N))
    rings = []
    for i in range(steps + 1):
        t = i / steps
        q = math.radians(a0 + (a1 - a0) * t)
        f = max(.06, math.sin(math.pi * t) ** .8)
        D = U * math.cos(q) + V * math.sin(q)
        m = r * (1 - wide * f * .5)
        rings.append([c + p * K for p in (D * r, D * m + N * r * h * f, D * (r - wide * r * f), D * m - N * r * h * f)])
    bm = bmesh.new()
    skin(bm, rings)
    commit(bm, part, color, paint=paint)


def ring(part, color, c, r, thick, U, V, seg=14, paint=None):
    U, V = Vector(U).normalized(), Vector(V).normalized()
    N = U.cross(V)
    bm = bmesh.new()
    skin(bm, [[c + ((U * math.cos(q) + V * math.sin(q)) * (r + a) + N * b) * K for a, b in ((thick, 0), (0, thick), (-thick, 0), (0, -thick))]
              for q in (2 * math.pi * i / seg for i in range(seg))], closed=True)
    commit(bm, part, color, paint=paint)


def by_height(limit, high, low, dark):
    return lambda n, c: high if Y(c) < limit else dark if n.z < -.5 else low


LOCK = ((0, .42), (.2, .84), (.45, 1), (.72, .68), (1, 0))
LEAFY = ((0, .16), (.2, .78), (.42, 1), (.7, .66), (1, 0))


def lock(part, tones, pts, w, N, thick=4.0, prof=LOCK, ridge=.9, back=.45):
    """blade that follows a curve. tones: left of the rib, right of the rib, underside. N: outer side, one or one per point"""
    path = curve([tuple(p) + (0,) for p in pts], 5)
    path = [Vector(p[:3]) for p in path]
    size = [0]
    for a, b in zip(path, path[1:]):
        size.append(size[-1] + (b - a).length)

    def at(t):
        d = t * size[-1]
        i = min(next((k for k in range(1, len(size)) if size[k] >= d - 1e-9), len(size) - 1), len(size) - 1)
        f = (d - size[i - 1]) / max(1e-9, size[i] - size[i - 1])
        return path[i - 1].lerp(path[i], f), (path[i] - path[i - 1]).normalized()

    bm = bmesh.new()
    rings = []
    for t, f in prof:
        c, D = at(t)
        n = Vector(N)
        n = (n - D * n.dot(D)).normalized()
        S = D.cross(n)
        if f == 0:
            rings.append([bm.verts.new(c)])
        else:
            h = thick * (.45 + .55 * f) * K
            rings.append([bm.verts.new(p) for p in (c - S * w * f * K, c + n * h * ridge, c + S * w * f * K, c - n * h * back)])
    tone = [INDEX[tones[0]], INDEX[tones[1]], INDEX[tones[2]], INDEX[tones[2]]]
    for a, b in zip(rings, rings[1:]):
        for k in range(4):
            f = bm.faces.new((a[k], a[(k + 1) % 4], b[0]) if len(b) == 1 else (a[k], a[(k + 1) % 4], b[(k + 1) % 4], b[k]))
            f.material_index = tone[k]
    bm.faces.new(rings[0]).material_index = tone[2]
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    add(bm, part)


def outside(trees, kind, v, sy, s, front=800, rear=958):
    """outermost surface around the long body. kind: f = angle around the chest, s = sx on the side, r = angle around the rump"""
    C = P(0, front if kind == "f" else rear if kind == "r" else v, sy)
    q = math.radians(v if kind != "s" else 90)
    D = Vector((s * math.sin(q), -math.cos(q), 0))
    best = None
    for _, tr in trees:
        hit = tr.ray_cast(C + D * 260 * K, -D)
        if hit[0] and (hit[0] - C).dot(D) > 0 and (best is None or hit[3] < best[1]):
            best = (hit[0], hit[3])
    return (best[0] if best else None), D


def coat(part, trees, stations, top, lift, paint, ridge=2.0, rows=(0, .35, .7, 1), front=800, whole=True, taut=0):
    """fur draped over the body, with a ragged hem. stations: kind, value, height of the hem, from the front centre to the back"""
    seq = [(1, i) for i in range(len(stations))]
    if whole:
        seq = [(-1, i) for i in range(len(stations) - 1, 0, -1)] + seq
    bm = bmesh.new()
    cols, rear = [], 958
    for s, i in seq:
        kind, v, hem = stations[i]
        near = [stations[k][2] for k in (i - 1, i + 1) if 0 <= k < len(stations)]
        tip = all(hem > h for h in near)
        col, last = [], None
        for t in rows:
            y = top + (hem - top) * t
            hit, D = outside(trees, kind, v, y, s, front)
            if hit is None or (last is not None and (last - hit).dot(D) > 14 * K):       # below the body: hangs
                hit = last - D * 2.2 * K
            hit = hit.copy()
            hit.z = P(0, 0, y).z
            last = hit
            col.append(hit + D * (lift * min(1, .1 + 1.3 * t) + (ridge * t if tip else 0)) * K)
        cols.append([col, D, lift + ridge * tip + 1.5, P(0, front if kind == "f" else rear if kind == "r" else v, 0)])
    for _ in range(taut):
        for k in range(len(rows)):
            far = [(c[0][k] - c[3]).dot(c[1]) for c in cols]
            for i in range(1, len(cols) - 1):
                grow = (far[i - 1] + far[i + 1]) / 2 - far[i]
                if grow > 0:
                    cols[i][0][k] = cols[i][0][k] + cols[i][1] * grow
    for _ in range(5 if taut else 0):          # and without pleats
        for k in range(len(rows)):
            far = [(c[0][k] - c[3]).dot(c[1]) for c in cols]
            for i in range(1, len(cols) - 1):
                cols[i][0][k] = cols[i][0][k] + cols[i][1] * ((far[i - 1] + far[i + 1]) / 4 - far[i] / 2 + .12 * K)
    for i, (col, D, back, _) in enumerate(cols):
        col += [q - D * min(back, 3) * K + Vector((0, 0, 1.2 * K if k == len(col) - 1 else 0)) for k, q in reversed(list(enumerate(col)))]
        cols[i] = ([bm.verts.new(p) for p in col], D)
    for (a, da), (b, db) in zip(cols, cols[1:]):
        for k in range(len(a)):
            e = (k + 1) % len(a)
            quad = (a[k], b[k], b[e], a[e])
            # the diagonal follows the rib of the tip
            tris = ((quad[0], quad[1], quad[2]), (quad[0], quad[2], quad[3])) if a[e].co.z > b[e].co.z else ((quad[0], quad[1], quad[3]), (quad[1], quad[2], quad[3]))
            for tri in tris:
                f = bm.faces.new(tri)
                f.normal_update()
                want = (da + db) if k < len(rows) - 1 else Vector((0, 0, -1)) if k == len(rows) - 1 else -(da + db) if e else Vector((0, 0, 1))
                if f.normal.dot(want) < 0:
                    f.normal_flip()
                    f.normal_update()
                f.material_index = INDEX[paint(f.normal, min(k, len(rows) - 1), len(rows) - 1)]
    for (col, _), away in ((cols[0], cols[1]), (cols[-1], cols[-2])):
        f = bm.faces.new(col)
        f.normal_update()
        if f.normal.dot(col[0].co - away[0][0].co) < 0:
            f.normal_flip()
        f.material_index = INDEX[paint(f.normal, len(rows) - 1, len(rows) - 1)]
        bmesh.ops.triangulate(bm, faces=[f])
    add(bm, part)


# ---------------------------------------------------------------- body, chest and neck
BODY = [(782, 352, 438, 38), (800, 341, 448, 49), (828, 336, 449, 53), (860, 335, 445, 51), (892, 337, 437, 48), (922, 336, 432, 49),
        (948, 340, 430, 51), (970, 348, 424, 47), (985, 361, 410, 33)]
bm = bmesh.new()
skin(bm, [body_ring(*r) for r in BODY])
commit(bm, "Main_Torso", "ivory", bevel=1.4, angle=22, paint=lambda n, c: "moss" if Y(c) < 381 else "cream" if n.z < -.5 else None)
bm = bmesh.new()
skin(bm, upright([(336, 768, 850, 34), (352, 757, 856, 45), (375, 751, 858, 53), (400, 751, 856, 55), (420, 756, 852, 52), (436, 768, 846, 44), (450, 784, 836, 28)], .85))
commit(bm, "Chest", "ivory", bevel=1.3, angle=20, paint=by_height(381, "moss", None, "cream"))
bm = bmesh.new()
skin(bm, upright([(276, 758, 796, 18), (296, 756, 806, 21.5), (316, 755, 822, 24), (336, 752, 836, 29), (352, 753, 838, 32), (364, 764, 832, 28)], .85))
commit(bm, "Neck", "ivory", bevel=1.2, angle=20)
T_BODY, T_CHEST, T_NECK = tree("Main_Torso"), tree("Chest"), tree("Neck")
AX = (0, 803)
CH = T_CHEST + T_NECK
fluff = lambda n, k, m: "cream" if k == m or n.z < -.35 else "ivory"
snow = lambda n, k, m: "cream" if k == m else "ivory" if n.z < -.25 else "white"
coat("Chest", T_CHEST, [("f", 0, 461), ("f", 17, 438), ("f", 27, 449), ("f", 42, 430), ("f", 58, 440), ("f", 80, 414)], 398, 2.4, fluff, 2.5)
coat("Chest", T_CHEST, [("f", 0, 440), ("f", 15, 416), ("f", 26, 431), ("f", 40, 408), ("f", 66, 404)], 385, 3.4, fluff, 2.5)
coat("Chest", CH, [("f", 0, 390), ("f", 12, 365), ("f", 20, 377), ("f", 30, 357), ("f", 43, 366), ("f", 64, 338)], 324, 6.5, snow, 4)
coat("Neck", CH, [("f", 0, 354), ("f", 13, 332), ("f", 24, 343), ("f", 37, 322), ("f", 62, 314)], 300, 5.0, snow, 3)

# ---------------------------------------------------------------- legs, in links: leg, lower leg, hoof
def hoof(part, s, sx0, sx1, X0, X1, toe):
    """cloven: two toes with a gap between them"""
    mid = (X0 + X1) / 2
    for a, b, out in ((X0, mid - 1, 0), (mid + 1, X1, 1)):
        rows = [(GROUND - 18, sx0 + 1, sx1 - 2, a + 1.5, b - 1.5), (GROUND - 11, sx0 - toe * .5, sx1 - .5, a + .4, b - .4), (GROUND - 3, sx0 - toe, sx1, a, b), (GROUND, sx0 - toe + 1.5, sx1 - 1.5, a + 1.5, b - 1.5)]
        rings = column(s, rows, 4)
        bm = bmesh.new()
        skin(bm, rings)
        commit(bm, part, "gold", bevel=.9, angle=35, paint=lambda n, c: "gold_light" if n.z > .3 else "gold_dark" if n.y > .6 or n.z < -.5 else None)


def cuff_leaves(part, trees, s, axis, y, ups, downs):
    """crown of leaves around the leg, held by a bronze ring. ups, downs: angle, length, width, flare"""
    for group, way in ((ups, -1), (downs, 1)):
        for i, (th, size, w, flare) in enumerate(group):
            A, D = polar(trees, axis, y - way * 4, th, s)
            pts = [A + D * 1.0 * K]
            for t, out in ((.38, .28), (.72, .55), (1, 1)):
                p, _ = polar(trees, axis, y + way * size * min(t, .6), th, s)
                p = (p or A) + D * (1.0 + flare * out) * K
                p.z = P(0, 0, y + way * size * t).z
                pts.append(p)
            tones = (("leaf_dark", "forest", "forest_dark"), ("forest", "leaf_dark", "forest_dark"))[i % 2]
            lock(part, tones, pts, w, D, 3.4, ((0, .55), (.25, .85), (.52, 1), (.8, .62), (1, 0)))


def bronze_ring(part, trees, s, axis, height, out=5.2, wide=2.6):
    rings = []
    for k in range(18):
        th = 360 * k / 18
        sy = height(math.cos(math.radians(th)))
        hit, D = polar(trees, axis, sy, th, s)
        c = hit + D * out * K
        rings.append([c + (D * math.cos(q) + Vector((0, 0, 1)) * math.sin(q)) * wide * K for q in (2 * math.pi * (i + .5) / 6 for i in range(6))])
    bm = bmesh.new()
    skin(bm, rings, closed=True)
    commit(bm, part, "bronze", paint=lambda n, c: "gold_light" if n.z > .4 else "gold_dark" if n.z < -.4 else None)


def hoof(part, s, sx0, sx1, X0, X1, toe):
    """block with a sloping front and a slit in the middle"""
    a, b, m = X0 - .5, X1 + .5, (X0 + X1) / 2
    rows = [(GROUND - 19, sx0 + 1.5, sx1 - 1, 2.6), (GROUND - 17, sx0 - 1, sx1 + .5, 1.6), (GROUND - 2.5, sx0 - toe - 2.5, sx1 + 1, 0), (GROUND, sx0 - toe - 1, sx1, .8)]
    rings = []
    for sy, f, r, k in rows:
        l, h, d = a + k, b - k, 6.5
        rings.append([P(s * x, sx, sy) for x, sx in ((l, f + 4), (l + 3.5, f), (m - 1.7, f), (m - .5, f + d), (m + .5, f + d), (m + 1.7, f), (h - 3.5, f), (h, f + 4), (h, r - 3), (h - 3, r), (l + 3, r), (l, r - 3))])
    bm = bmesh.new()
    skin(bm, rings)
    commit(bm, part, "gold", bevel=.5, angle=50, paint=lambda n, c: "gold_dark" if abs(c.x * s / K - m) < 1.8 and n.y < .2 and abs(n.x) > .5 else "gold_light" if n.z > .3 or n.x < -.6 else "gold_dark" if n.y > .6 or n.z < -.5 else None)


FRONT_AX, FRONT_LOW, HIND_AX, HIND_LOW = (30, 824), (28.5, 818), (36, 942), (32, 976)
TREES = {}
for s, side in ((1, "Left"), (-1, "Right")):
    leg, low, leaves = ("Front_%s_%s" % (side, n) for n in ("Leg", "Lower_Leg", "Leaf_Cuff"))
    bm = bmesh.new()
    skin(bm, column(s, [(366, 812, 836, 33, 46), (382, 800, 849, 24, 54), (408, 797, 851, 17, 56), (434, 801, 847, 12, 51), (460, 804, 842, 13, 45.5), (482, 806, 837, 14.5, 42.5), (494, 809, 834, 18, 39)], 10))
    commit(bm, leg, "ivory", bevel=1.2, angle=22, paint=by_height(388, "moss", None, "cream"))
    bm = bmesh.new()
    skin(bm, column(s, [(476, 811, 833, 19, 38), (492, 807, 836, 15, 42), (520, 807, 833, 16, 41), (546, 803, 829, 17, 40), (560, 799, 826, 17, 40), (570, 795, 823, 16, 41)], 7))
    commit(bm, low, "ivory", bevel=1.0, angle=30)
    TREES[leg], TREES[low] = tree(leg), tree(low)
    hoof("Front_%s_Hoof" % side, s, 794, 824, 14.5, 42.5, 5)
    cuff_leaves(leaves, TREES[low] + TREES[leg], s, FRONT_LOW, 531,
                ((0, 36, 10.5, 3), (47, 44, 10.5, 14), (97, 38, 9.5, 8), (138, 44, 11.5, 13), (188, 33, 10.5, 9), (236, 42, 11.5, 11), (312, 42, 10.5, 13)),
                ((40, 30, 10.5, 9), (110, 32, 10.5, 12), (180, 27, 10.5, 13), (250, 32, 10.5, 12), (320, 30, 10.5, 9)))
    bronze_ring(leaves, TREES[low], s, FRONT_LOW, lambda c: 532 - 9 * c, 4.6, 3.5)
    for th, y0, y1 in ((176, 426, 452), (150, 432, 456)):
        tuft(leg, TREES[leg], FRONT_AX, th, y0, y1, 8, 7, "ivory", s, 4)

    leg, low, leaves = ("Hind_%s_%s" % (side, n) for n in ("Leg", "Lower_Leg", "Leaf_Cuff"))
    bm = bmesh.new()
    skin(bm, column(s, [(350, 934, 956, 33, 43), (366, 917, 972, 26, 51), (392, 907, 981, 20, 54.5), (414, 909, 981, 17, 54), (434, 918, 979, 16, 51), (452, 934, 980, 17, 47.5), (468, 952, 986, 19, 45), (480, 962, 988, 21, 43)], 11))
    commit(bm, leg, "ivory", bevel=1.2, angle=22, paint=by_height(381, "moss", None, "cream"))
    bm = bmesh.new()
    skin(bm, column(s, [(460, 960, 982, 23, 41), (472, 962, 989, 19, 45), (490, 965, 989, 19, 44.5), (520, 966, 987, 20, 43.5), (546, 963, 985, 20, 43.5), (560, 960, 984, 20, 43.5), (570, 956, 982, 19, 45)], 7))
    commit(bm, low, "ivory", bevel=1.0, angle=30)
    TREES[leg], TREES[low] = tree(leg), tree(low)
    hoof("Hind_%s_Hoof" % side, s, 955, 983, 18, 46, 5)
    cuff_leaves(leaves, TREES[low] + TREES[leg], s, HIND_LOW, 528,
                ((0, 36, 10.5, 4), (47, 42, 10.5, 13), (97, 39, 9.5, 8), (138, 46, 11.5, 13), (180, 64, 12, 10), (232, 43, 11.5, 11), (312, 41, 10.5, 12)),
                ((40, 30, 10.5, 9), (110, 32, 10.5, 12), (180, 30, 11, 12), (250, 32, 10.5, 12), (320, 30, 10.5, 9)))
    bronze_ring(leaves, TREES[low], s, HIND_LOW, lambda c: 530 - 9 * c, 4.6, 3.5)
    tuft(leg, TREES[leg], HIND_AX, 176, 402, 430, 9, 6, "ivory", s, 4)

# green coat: one drape over chest, shoulders and haunches, with a ragged hem
ALL = T_BODY + T_CHEST + [x for k in TREES if "Lower" not in k for x in TREES[k]]
HEM = [("f", 0, 420), ("f", 18, 388), ("f", 26, 400), ("f", 35, 385), ("f", 50, 405), ("f", 63, 390), ("f", 78, 420), ("f", 89, 402), ("s", 808, 402), ("s", 821, 440), ("s", 831, 404), ("s", 838, 414), ("s", 853, 387), ("s", 868, 396),
       ("s", 884, 390), ("s", 903, 395), ("s", 922, 386), ("s", 942, 414), ("s", 952, 407), ("s", 962, 421), ("r", 102, 397), ("r", 118, 411), ("r", 136, 392), ("r", 150, 378)]


def denser(stations, step):
    out = []
    for a, b in zip(stations, stations[1:]):
        n = max(1, math.ceil(abs(b[1] - a[1]) / step)) if a[0] == b[0] else 1
        out += [(a[0], a[1] + (b[1] - a[1]) * k / n, a[2] + (b[2] - a[2]) * k / n) for k in range(n)]
    return out + [stations[-1]]


coat("Green_Coat", ALL, denser(HEM, 7), 352, 3.6, lambda n, k, m: "moss_dark" if k == m or n.z < -.35 else "moss_light" if n.z > .72 else "moss", 1.4, (0, .22, .44, .64, .82, 1), taut=30)


# ---------------------------------------------------------------- tail
TAIL = [(964, 356, 9, 11), (978, 359, 16, 18), (994, 359, 19, 24), (1008, 350, 16, 22), (1016, 336, 11, 16), (1021, 320, 6, 8), (1022, 305, 1, 1.3)]
rings = []
for i, (sx, sy, h, w) in enumerate(TAIL):
    a, b = TAIL[max(i - 1, 0)], TAIL[min(i + 1, len(TAIL) - 1)]
    d = Vector((b[0] - a[0], b[1] - a[1])).normalized()
    n = Vector((d.y, -d.x))
    rings.append([P(w * math.sin(q), sx + n.x * h * math.cos(q), sy + n.y * h * math.cos(q)) for q in (2 * math.pi * (k + .5) / 10 for k in range(10))])
bm = bmesh.new()
skin(bm, rings)
commit(bm, "Tail", "ivory", bevel=1.1, angle=26, paint=lambda n, c: "pale" if Y(c) < 326 else "cream" if n.z < -.5 else None)
blade("Tail", "white", P(0, 990, 381), P(0, 1034, 341), 20, (0, .7, -.7), 8, bend=8)
duo("Tail_Leaves", "leaf", "pale", P(0, 984, 343), P(0, 1012, 306), 15, (0, -.8, .55), 6)
for s in (1, -1):
    blade("Tail", "ivory", P(s * 15, 982, 377), P(s * 18, 1022, 372), 12, (s * .6, .3, -.7), 6, bend=4)
    blade("Tail", "white", P(s * 20, 990, 368), P(s * 21, 1027, 350), 11, (s, .2, -.1), 6, bend=4)
    duo("Tail_Leaves", "forest", "leaf_dark", P(s * 11, 970, 351), P(s * 19, 1000, 323), 13, (s * .8, -.4, .5), 6, bend=5)
    duo("Tail_Leaves", "leaf_dark", "leaf", P(s * 14, 972, 360), P(s * 27, 1012, 350), 13, (s, 0, .15), 6, bend=6)
    duo("Tail_Leaves", "leaf", "pale", P(s * 14, 990, 345), P(s * 15, 1014, 322), 9, (s, -.2, .3), 5, bend=4)
duo("Tail_Leaves", "leaf_dark", "leaf", P(0, 971, 351), P(0, 962, 319), 9, (0, -1, .1), 4)

# ---------------------------------------------------------------- head: sections from the muzzle to the nape
HEAD = [
    [(0, 709, 281), (5, 709, 281.5), (8.5, 710, 284), (9.5, 711, 288), (9.5, 711, 291), (8, 711.5, 294.5), (5, 712, 297), (0, 712, 297.5)],
    [(0, 719, 276.5), (6, 719, 277), (10, 720, 281), (12, 721, 285), (13.5, 721, 290), (12, 721, 296), (7, 722, 299.5), (0, 722, 300.5)],
    [(0, 728, 262), (6, 729, 263), (10, 732, 268), (12.5, 734, 279), (18, 736, 285), (17, 737, 294), (11, 738, 298.5), (0, 738, 299.5)],
    [(0, 734, 250), (7, 735.5, 251), (11, 739, 254), (12, 740, 276), (23, 746, 284), (21, 749, 292.5), (14, 750, 298), (0, 750, 299)],
    [(0, 745, 237), (13, 750, 239), (28, 762, 254), (29.5, 762, 276), (31.5, 764, 283), (28, 766, 290.5), (18, 766, 296), (0, 766, 297)],
    [(0, 764, 231), (14, 768, 233), (29, 778, 246), (32, 780, 266), (31.5, 780, 277), (27, 779, 286), (17, 777, 292), (0, 776, 293)],
    [(0, 784, 238), (10, 785, 240), (19, 788, 251), (22, 790, 266), (21, 790, 275), (17, 789, 282), (10, 787, 287), (0, 786, 288)]]
bm = bmesh.new()
rings = [[P(*p) for p in r] + [P(-p[0], p[1], p[2]) for p in reversed(r[1:-1])] for r in HEAD]
vr = skin(bm, rings, caps=(False, False))
for r in (vr[0], vr[-1]):
    n = len(r)
    for i in range(n // 2):
        vs = list(dict.fromkeys((r[i], r[i + 1], r[-(i + 1) % n], r[-i % n])))
        if len(vs) > 2:
            bm.faces.new(vs)
bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
SOCKET = {}
for s in (1, -1):
    ids = {vr[3][2 * s], vr[3][3 * s], vr[4][2 * s], vr[4][3 * s]}
    f = next(f for f in bm.faces if set(f.verts) == ids)
    N = f.normal.normalized()
    U = Vector((0, -1, 0))
    U = (U - N * U.dot(N)).normalized()          # towards the muzzle
    V = (Vector((0, 0, 1)) - N * N.z).normalized()
    SOCKET[s] = (f.calc_center_median(), N, U, V)
commit(bm, "Head", "ivory", bevel=1.3, angle=18, paint=lambda n, c: "moss" if Y(c) < 246 or SX(c) > 771 else "cream" if n.z < -.5 else None)
T_HEAD = tree("Head")
HT = T_HEAD[0][1]


def on_face(X, sy, lift=0.0, spread=1.0):
    """point of the face as seen in the FRONT view; spread > 0 looks from a little outside"""
    A, B = P(X * (1 + spread), 640, sy), P(X, 730, sy)
    D = (B - A).normalized()
    hit, n, _, _ = HT.ray_cast(A, D)
    return hit + n * lift * K, n


# nose and mouth
bm = bmesh.new()
NOSE = [(-4.5, 280.5), (4.5, 280.5), (7.6, 282.3), (7, 285), (2.4, 289.2), (-2.4, 289.2), (-7, 285), (-7.6, 282.3)]
skin(bm, [[P(x * k, sx, 284 + (y - 284) * k) for x, y in NOSE] for sx, k in ((706.5, .72), (708.5, 1), (715, .96))])
commit(bm, "Muzzle_Nose", "nose", bevel=.6, angle=30, paint=lambda n, c: "nose_light" if n.z > .5 else None)
tube("Mouth", "nose", [(on_face(0, y, .1)[0], .6) for y in (288.5, 291, 293.4)], 4)
for s in (1, -1):
    tube("Mouth", "nose", [(on_face(s * x, y, .5)[0], r) for x, y, r in ((0, 293.4, .8), (3, 293.3, .8), (6, 293.6, .8), (9, 294.2, .8), (12, 293.8, .8), (15, 291.8, .4))], 4)


def poly(part, color, o, U, V, N, pts, lift):
    bm = bmesh.new()
    f = bm.faces.new([bm.verts.new(o + U * u * K + V * v * K + N * lift * K) for u, v in pts])
    f.normal_update()
    if f.normal.dot(N) < 0:
        f.normal_flip()
    f.material_index = INDEX[color]
    bmesh.ops.triangulate(bm, faces=[f])
    add(bm, part)


def oval(cu, cv, ru, rv, n=12):
    return [(cu + ru * math.cos(2 * math.pi * k / n), cv + rv * math.sin(2 * math.pi * k / n)) for k in range(n)]


def rounded(pts, steps=3):
    n = len(pts)
    out = []
    for i in range(n):
        a, b, c, d = (Vector(pts[(i + k) % n]) for k in (-1, 0, 1, 2))
        for k in range(steps):
            t = k / steps
            p = .5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3)
            out.append((p.x, p.y))
    return out


def inside(pts, cx, cy, k):
    return [(cx + (u - cx) * k, cy + (v - cy) * k) for u, v in pts]


LID = rounded([(14, -5.4), (10.5, 2.4), (3.5, 7.6), (-5, 8.4), (-12, 5.6), (-16.5, 2.6), (-12.5, -1.6), (-6.5, -5.8), (2, -7.8), (9, -7.4)])
WHITE = rounded([(11.6, -4.8), (9, .8), (3.2, 4.8), (-4.5, 5.6), (-12.6, 3.8), (-8.5, -2.2), (-3, -5.6), (4, -6.5)])
IRIS = rounded([(9, -5), (8, .4), (3, 4.4), (-3.5, 4.7), (-7.6, 1.6), (-6.4, -3), (-2, -5.8), (4, -6.4)])
for s, side in ((1, "Left"), (-1, "Right")):
    c, N, U, V = SOCKET[s]
    part = "%s_Eye" % side
    e = .80
    small = lambda pts: [(u * e - .5, v * e - .5) for u, v in pts]
    for color, pts, lift in (("ink", LID, .5), ("iris_deep", WHITE, .9), ("iris", inside(WHITE, 0, -.6, .88), 1.3), ("iris_glow", inside(IRIS, .6, -1, .92), 1.7), ("iris_light", inside(IRIS, .8, -1.6, .62), 2.1), ("white", oval(3.2, 1.2, 1.3, 1.3, 8), 2.5)):
        poly(part, color, c, U, V, N, small(pts), lift)
    lid = [c + U * (u * e - .5) * K + V * (v * e - .5) * K + N * 1.0 * K for u, v in ((13, -2.4), (9.5, 4.4), (3, 9), (-6, 9.6), (-13, 6.4), (-17, 3.6))]
    tube("Face_Markings", "ink", [(p, r) for p, r in zip(lid, (.4, 1.1, 1.4, 1.4, 1.2, .3))], 5)
    # green mask around the eye, joined to the hair
    low = [(14, -10.5), (13.2, -3), (9, 5), (2, 7.8), (-6, 7.8), (-14, 4.5), (-20, 2)]
    high = [(15.4, -9), (16.8, 0), (14, 10.5), (6, 15.5), (-4, 16.5), (-14, 14.5), (-21, 10)]
    bm = bmesh.new()
    vs = []
    for (u0, v0), (u1, v1) in zip(low, high):
        col = []
        for k in range(4):
            p = c + U * (u0 + (u1 - u0) * k / 3) * K + V * (v0 + (v1 - v0) * k / 3) * K
            hit = HT.ray_cast(p + N * 30 * K, -N)
            col.append(bm.verts.new((hit[0] if hit[0] else p) + N * .9 * K))
        vs.append(col)
    for a, b in zip(vs, vs[1:]):
        for k in range(3):
            for tri in ((a[k], b[k], b[k + 1]), (a[k], b[k + 1], a[k + 1])):
                fc = bm.faces.new(tri)
                fc.normal_update()
                if fc.normal.dot(N) < 0:
                    fc.normal_flip()
                fc.material_index = INDEX["moss"]
    add(bm, "Face_Markings")
    for a, b, w, col in (((27, 768, 262), (39, 792, 282), 8, "pale"), ((27, 766, 274), (37, 788, 295), 8, "pale"), ((23, 762, 283), (30, 779, 303), 7, "ivory")):
        blade("Head", col, P(s * a[0], *a[1:]), P(s * b[0], *b[1:]), w, (s, -.45, -.1), 4, SPIKE)
A, n = on_face(0, 249, .2)
blade("Face_Markings", "moss", A, on_face(0, 264, .3)[0], 6, n, 1.6, ((0, 1), (.4, .7), (1, 0)))
A, n = on_face(0, 246, 1.2)
Vv = (Vector((0, 0, 1)) - n * n.z).normalized()
crescent("Forehead_Moon", "white", A, 7, Vv, Vv.cross(n), n, .55, .14)
# leaf crest between the antlers
duo("Leaf_Crest", "forest", "forest_dark", P(0, 778, 226), P(0, 743, 242), 13, (0, -.5, .85), 8, ((0, .5), (.45, 1), (.8, .6), (1, 0)), bend=9)
for s in (1, -1):
    duo("Leaf_Crest", "forest_dark", "forest", P(s * 5, 780, 228), P(s * 14, 753, 236), 9, (s * .4, -.4, .8), 6, bend=6)

# ---------------------------------------------------------------- ears
for s, side in ((1, "Left"), (-1, "Right")):
    out = [P(s * x, 777 + (x - 28) * .72, sy) for x, sy in ((26, 247), (32, 238), (46, 231.5), (71, 227), (69, 237), (61, 249.5), (50, 257.5), (33, 257))]
    N = Vector((s * .58, -.81, 0)).normalized()
    mid = sum(out, Vector()) / len(out)
    out = [p - N * (p - mid).dot(N) for p in out]
    m, nn = mid.copy(), N.copy()
    bm = bmesh.new()
    skin(bm, [[mid.lerp(p, .55) - N * 8 * K for p in out], [mid.lerp(p, .92) - N * 4.5 * K for p in out], [p + N * 1.2 * K for p in out],
              [mid.lerp(p, .85) + N * 1.2 * K for p in out], [mid.lerp(p, .62) - N * 3.2 * K for p in out]])
    commit(bm, "%s_Ear" % side, "moss", bevel=.7, angle=78,
           paint=lambda n, c: ("ear_pink" if (c - m).dot(nn) < -2.6 * K else "ear") if -3.8 * K < (c - m).dot(nn) < .7 * K and (n.dot(nn) > .15 or n.dot(c - m) < 0) else None)
    U = (out[3] - out[0]).normalized()
    blade("%s_Ear" % side, "white", mid - U * 17 * K - N * 2.4 * K, mid + U * 6 * K - N * 2.4 * K, 6, N, 2.6, LEAF)

# ---------------------------------------------------------------- mane and braids
bm = bmesh.new()
skin(bm, upright([(233, 770, 794, 17), (245, 776, 808, 29), (262, 783, 817, 35), (282, 785, 826, 38), (302, 786, 833, 40), (318, 792, 838, 37)], .85))
commit(bm, "Mane", "moss", bevel=1.1, angle=22)
T_MANE = tree("Mane")
AM = (0, 789)
for th, y0, y1, w, lift, tones in (
        (180, 284, 322, 16, 13, ("moss_light", "pale", "moss")), (152, 282, 325, 16, 20, ("pale", "moss_light", "moss")), (124, 280, 324, 16, 22, ("moss_light", "pale", "moss")), (97, 278, 318, 15, 19, ("pale", "moss_light", "moss")),
        (166, 262, 305, 17, 20, ("pale", "moss_light", "moss")), (138, 260, 304, 17, 23, ("moss_light", "pale", "moss")), (110, 257, 300, 16, 20, ("moss", "moss_light", "leaf_dark")), (85, 254, 294, 13, 14, ("leaf_dark", "leaf", "forest")),
        (180, 243, 285, 17, 17, ("pale", "white", "moss_light")), (152, 242, 283, 17, 20, ("white", "pale", "moss_light")), (125, 240, 279, 16, 18, ("moss", "moss_light", "leaf_dark")), (99, 240, 276, 15, 14, ("leaf", "moss", "leaf_dark")),
        (166, 234, 262, 16, 12, ("moss", "moss_light", "moss_dark")), (138, 234, 262, 16, 13, ("moss_light", "moss", "moss_dark")), (110, 235, 260, 14, 10, ("moss", "leaf", "moss_dark"))):
    for s in ((1, -1) if th != 180 else (1,)):
        pts = []
        for t, out in ((0, -1.5), (.35, 3.5), (.7, .42 * lift + 2), (1, lift)):
            y = y0 + (y1 - y0) * t
            hit, D = polar(T_MANE, AM, max(236, min(y, 303)), th, s)
            p = hit + D * out * K
            p.z = P(0, 0, y).z
            pts.append(p)
        lock("Mane", tones, pts, w, D, 5)

for s, side in ((1, "Left"), (-1, "Right")):
    part = "%s_Braid" % side
    tube(part, "forest", [(P(s * 33, 780, 262), 5), (P(s * 36, 776, 285), 5), (P(s * 38, 769, 312), 5), (P(s * 39, 760, 342), 5)], 6)
    for y0, y1, sx0, sx1, x, w in ((250, 290, 781, 774, 35.5, 7.5), (278, 319, 776, 766, 37.5, 9.6), (306, 348, 768, 757, 39, 10.4)):
        for d, a, b in ((1, "leaf_dark", "leaf"), (-1, "forest", "leaf_dark")):
            duo(part, a, b, P(s * (x + d * 8.5), sx0, y0 + 4), P(s * (x + d * .3), sx1 - 5, y1), w, (s * d * .5, -.9, 0), 9, ((0, .15), (.4, 1), (.75, .7), (1, 0)), bend=5.5)
            duo(part, a, b, P(s * (x + d * 8.5), sx0 + 5, y0 + 4), P(s * (x + d * .3), sx1 + 7, y1), w, (s * d * .6, .8, 0), 8, ((0, .15), (.4, 1), (.75, .7), (1, 0)), bend=4.5)
    # bell with leaves
    part = "%s_Bell" % side
    c = P(s * 39.5, 757, 357)
    dome = lambda n, c: "gold_light" if n.z > .35 else "gold_dark" if n.z < -.65 else None
    lathe(part, "gold", c, [(5, -17), (7.5, -16), (7.5, -13.5), (5, -12.5), (9.5, -9.5), (12.6, -4), (13, -.8), (14.4, -.4), (14.4, 1.4), (13, 1.8), (12.2, 5), (9, 9.6), (4, 12.5)], 10, dome)
    lathe(part, "gold", c, [(3, 11), (3.4, 15), (6, 17), (6.2, 21), (4, 23), (5.4, 24), (5.4, 27), (3, 28)], 8, dome)
    N = Vector((s * .25, -1, 0)).normalized()
    blade(part, "ink", c + N * 12.6 * K - Vector((0, 0, 2 * K)), c + N * 9.6 * K - Vector((0, 0, 10 * K)), 2.2, N, 1.2, ((0, 1), (.35, .55), (1, .25)))
    ball(part, "ink", c + N * 12.4 * K - Vector((0, 0, 3 * K)), 2.5)
    for dx, y0, y1, w, n, a, b in ((0, 382, 442, 11, (0, -1, 0), "leaf_dark", "leaf"), (11, 381, 414, 6.5, (.6, -1, 0), "leaf", "leaf_dark"), (-11, 381, 418, 6.5, (-.6, -1, 0), "leaf", "leaf_dark")):
        duo("%s_Bell_Leaves" % side, a, b, P(s * (39.5 + dx * .25), 756, y0), P(s * (39.5 + dx), 750 + abs(dx) * .2, y1), w, (n[0] * s, n[1], 0), 5, BIG_LEAF, bend=3)

# ---------------------------------------------------------------- cloak of bark feathers
CLOAK = [(812, 317, 34, 346), (822, 312, 44, 360), (834, 310, 51, 371), (848, 312, 56, 376), (864, 318, 58, 377), (880, 324, 58, 376), (896, 328, 57, 374), (912, 329, 56, 371), (926, 328.5, 54, 366), (940, 330, 49, 358), (952, 333, 41, 350), (962, 340, 25, 348)]


def cloak(sx, a, out=0.0):
    """point of the cloak: a = 0 on the spine, 90 at the hem"""
    i = max(0, min(len(CLOAK) - 2, next((k for k in range(len(CLOAK) - 1) if sx <= CLOAK[k + 1][0]), len(CLOAK) - 2)))
    p, q = CLOAK[i], CLOAK[i + 1]
    t = (sx - p[0]) / (q[0] - p[0])
    top, w, hem = (p[k] + (q[k] - p[k]) * t for k in (1, 2, 3))
    r = math.radians(a)
    x = math.copysign(abs(math.sin(r)) ** .8, a) * (w + out)
    return P(x, sx, hem - (hem - top + out) * max(0, math.cos(r)) ** .8)


def outward(a):
    r = math.radians(a)
    return Vector((math.sin(r), 0, max(.05, math.cos(r))))


bm = bmesh.new()
angles = [-90, -74, -56, -37, -18, 0, 18, 37, 56, 74, 90]
skin(bm, [[cloak(r[0], a) for a in angles] + [cloak(r[0], a, -3.5) for a in reversed(angles)] for r in CLOAK])
commit(bm, "Bark_Cloak", "bark", bevel=0, paint=lambda n, c: "bark_dark" if n.z < -.2 else "bark_light" if n.z > .45 else None)
BARK = (("bark_light", "bark", "bark_dark"), ("bark", "bark_light", "bark_dark"))


def feather(sx0, a0, sx1, a1, w, lift, i=0, thick=5.5, start=0):
    pts = [cloak(sx0 + (sx1 - sx0) * t, a0 + (a1 - a0) * t, start + lift * t ** 1.4) for t in (0, .35, .7, 1)]
    lock("Bark_Cloak", BARK[i % 2], pts, w, outward((a0 + a1) / 2), thick, ((0, .6), (.3, 1), (.68, .8), (1, 0)))


for sx0, sx1, group, w, lift in ((838, 896, (0, 34, 62), 17, 4), (822, 876, (17, 48, 76), 17, 7), (806, 858, (0, 32, 62), 17, 10)):
    for i, a in enumerate(group):
        for s in ((1, -1) if a else (1,)):
            feather(sx0, s * a, sx1, s * (a * 1.1 + (3 if a else 0)), w, lift, i + (s < 0), 4.5)
for s in (1, -1):                        # broad feathers of the hem
    for i, (a, b, w) in enumerate((((874, 70), (63, 920, 370), 11), ((848, 68), (71, 888, 383), 14), ((832, 68), (76, 864, 394), 14), ((820, 66), (75, 842, 401), 13), ((811, 62), (68, 822, 392), 11))):
        A = cloak(a[0], s * a[1], -1)
        B = P(s * b[0], b[1], b[2])
        mid = A.lerp(B, .5) + Vector((s * (3 + i), 0, 1.5)) * K
        lock("Bark_Cloak", BARK[i % 2], [A, mid, B], w, (s, .05, .35), 4.5, ((0, .7), (.35, 1), (.7, .74), (1, 0)))

# tassels hanging from the hem
for s, side in ((1, "Left"), (-1, "Right")):
    part = "%s_Side_Tassel" % side
    x, sx = s * 66, 884
    tube(part, "olive", [(P(s * 60, sx, 368), 2.6), (P(s * 65, sx, 376), 3.2), (P(x, sx, 384), 2.2)], 6)
    c = P(x, sx, 393)
    ring(part, "gold", c, 9, 1.9, (0, 1, 0), (0, 0, 1), paint=golden)
    ball(part, "moss_light", c, 5.6, 2)
    lathe(part, "gold", P(x, sx, 403), [(2.5, -1), (4.6, .5), (4.6, 3.5), (3, 4.5)], 8, golden)
    lathe(part, "olive", P(x, sx, 407), [(3, 0), (4.8, 3), (7, 15), (8.6, 23), (4, 27)], 8, lambda n, c: "olive_dark" if n.y > .3 or n.z < -.4 else None)
    for d in (1, -1):
        blade(part, "olive", P(x, sx + d * 3, 410), P(x, sx + d * 12, 430), 3.6, (s, 0, 0), 5, LEAF)

# ---------------------------------------------------------------- branches
def Q(X, sx, sy):
    """the reference sweeps back only in the side view; opened a little so both antlers show in the 3/4 view"""
    return P(X * 1.07, 766 + (sx - 766) * .74, sy)


BEAM = [(17, 766, 243, 8.4), (20, 768, 232, 8), (30, 772, 222, 7.4), (46, 781, 216, 6.8), (65, 799, 208, 6.4), (82, 826, 200, 6.2), (91, 844, 185, 5.8), (94, 852, 168, 5), (91, 853, 150, 3.4)]
TINES = [
    [(27, 771, 226, 6), (25, 761, 214, 5.2), (22, 755, 203, 3.8), (18.5, 754, 190, 1)],
    [(93, 852, 165, 4), (85, 847, 156, 3), (77, 841, 151, 2.2), (69, 836, 146, .8)],
    [(76, 816, 204, 4.4), (87, 836, 207, 3.8), (95, 850, 206.5, 3.2), (101, 861, 203, 2)],
    [(92, 848, 184, 3.6), (97, 857, 178, 2.6), (101, 864, 172, 1.6)],
    [(37, 776, 220, 4.4), (35, 781, 207, 3.6), (36, 783, 196, 2.8), (39, 782, 187, 1.5)],
    [(35, 781, 206, 2.6), (32, 785, 198, 2), (28, 787, 190, .8)],
    [(74, 812, 204, 2.8), (76, 822, 197, 2), (76, 826, 190, 1.2)]]
for s, side in ((1, "Left"), (-1, "Right")):
    part, foliage = "%s_Antler" % side, "%s_Antler_Leaves" % side
    for pts in [BEAM] + TINES:
        c = curve([(p[0] * s,) + p[1:] for p in pts], 2)
        tube(part, "wood", [(Q(*p[:3]), max(p[3] * (1.14 if k % 2 == 0 else 1.04), .8)) for k, p in enumerate(c)], 8, lambda n, c: "wood_dark" if n.z < -.45 else "wood_light" if n.z > .7 or n.y < -.8 else None)
    for a, b, w, n in (((12, 757, 236), (14, 749, 248), 5.5, (-.3, -1, .3)), ((20, 756, 234), (22, 751, 248), 6.5, (.3, -1, .3)), ((26, 764, 236), (29, 760, 248), 6, (1, -.4, .3))):
        blade(part, "tan", Q(s * a[0], *a[1:]), Q(s * b[0], *b[1:]), w, flip(n, s), 5, ((0, .8), (.5, 1), (1, .2)), paint=lambda n, c: "tan_dark" if n.z < -.2 else None)
    for a, b, w, n, tones in (
            ((91, 853, 152), (72, 838, 117), 10, (.35, -.8, .3), 1), ((101, 864, 173), (110, 879, 147), 7.5, (.5, -.8, .2), 1), ((100, 860, 204), (124, 884, 186), 9, (.3, -.7, .6), 0),
            ((99, 859, 203), (110, 872, 183), 6, (.3, -.8, .3), 1), ((39, 782, 189), (36, 779, 162), 7, (.3, -.95, 0), 1), ((76, 826, 192), (70, 823, 177), 4, (.4, -.9, .1), 0),
            ((76, 826, 192), (82, 832, 175), 4.5, (.4, -.9, .1), 1), ((72, 812, 210), (90, 822, 224), 7, (.3, -.8, .5), 0), ((44, 780, 220), (56, 792, 229), 6, (.3, -.8, .4), 0), ((66, 802, 212), (70, 818, 226), 5.5, (.6, -.5, .5), 0)):
        A, B, n = Q(s * a[0], *a[1:]), Q(s * b[0], *b[1:]), flip(n, s).normalized()
        B = A + (B - A) * 1.12
        lock(foliage, ("leaf", "leaf_light", "leaf_dark") if tones else ("leaf_dark", "leaf", "forest"), [A, A.lerp(B, .5) + n * 3 * K, B], w * 1.36, n, 3.4, LEAFY)

KINDS = {"blossom": ("petal", "petal_dark")}


def flower(part, c, N, r, kind, roll=0.0, cup=.32):
    """six petals when large, five when small; the first colour is on the upper petals"""
    N = Vector(N).normalized()
    up = Vector((0, 0, 1)) if abs(N.z) < .9 else Vector((0, -1, 0))
    V = (up - N * up.dot(N)).normalized()
    U = V.cross(N)
    big = r > 13
    n = 6 if big else 5
    a, b = KINDS[kind]
    for k in range(n):
        q = 2 * math.pi * k / n + roll
        D = U * math.sin(q) + V * math.cos(q)
        color = a if math.cos(q) > -.1 else b
        if kind in ("magenta", "fuchsia") and big:
            color = a if k % 2 else b if math.cos(q) < 0 else a
        lift = N * ((k % 2) * .05 * r) * K             # neighbours overlap instead of crossing
        blade(part, color, c + D * r * .12 * K + lift, c + (D + N * cup).normalized() * r * K + lift, r * (.40 if big else .42), N, r * .11, PETAL if big else PETAL_SMALL, bend=-r * .07, ridge=-.1, back=.9)
    m = 8 if big else 6
    h = r * .26
    bm = bmesh.new()
    rings = [[c + (U * math.cos(q) + V * math.sin(q)) * rr * K + N * z * K for q in (2 * math.pi * i / m for i in range(m))]
             for rr, z in ((h * 1.1, 0), (h * 1.15, h * .5), (h * .65, h * 1.05))]
    skin(bm, rings)
    commit(bm, part, "pollen", paint=lambda n, c: "pollen_dark" if n.dot(N) < .5 else None)

for s, side in ((1, "Left"), (-1, "Right")):
    flower("%s_Antler_Flowers" % side, Q(s * 43, 771, 210), flip((.25, -.93, .3), s), 9.5, "blossom", .2)
    flower("%s_Antler_Flowers" % side, Q(s * 88, 836, 202), flip((.5, -.85, .1), s), 6.5, "blossom", .5)

# ---------------------------------------------------------------- birds, perched on the branches and looking to the front
for s, side in ((1, "Left"), (-1, "Right")):
    part = "%s_Bird" % side
    o = Q(s * 63, 803, 182.5)
    F = Vector((-s * .62, -.78, 0)).normalized()
    R = F.cross(Vector((0, 0, 1)))
    at = lambda f, r, z: o + (F * f * 1.12 + R * r * 1.3 + Vector((0, 0, z * 1.2))) * K
    bm = bmesh.new()
    skin(bm, [[at(f, w * math.cos(q), z + h * math.sin(q)) for q in (2 * math.pi * (k + .5) / 8 for k in range(8))]
              for f, z, w, h in ((-27, -11, 3.4, 1), (-17, -6, 4, 2.6), (-10, -2, 7.6, 7.5), (-1, 0, 10, 11.5), (6, 3, 9.6, 11.5), (10.5, 6, 6, 7))])
    commit(bm, part, "bird", bevel=.8, angle=25, paint=lambda n, c: "bird_dark" if n.z < -.45 else None)
    ball(part, "bird", at(6.5, 0, 14), 10.6, 2, lambda n, c: "bird_light" if n.z > .7 else None)
    blade(part, "bird_dark", at(14, 0, 13.5), at(21, 0, 11.5), 3.0, (0, 0, 1), 3.6, ((0, 1), (.5, .6), (1, .1)), back=.8)
    for d in (1, -1):
        ball(part, "ink", at(12, d * 5.7, 15.4), 1.9)
        blade(part, "bird_dark", at(6, d * 8.5, 5), at(-20, d * 5, -7), 7.5, R * d + Vector((0, 0, .25)), 4, ((0, .5), (.35, 1), (.75, .55), (1, 0)), bend=2.5)
        foot = Q(s * (63 + d * 3.2), 803 + d * 2.6, 203)
        tube(part, "ink", [(at(1, d * 3.6, -9), 1.1), (foot, .9)], 4)
        blade(part, "ink", foot - F * 2 * K, foot + F * 5 * K, 1.6, (0, 0, 1), 1.6, LEAF)

# ---------------------------------------------------------------- moon pendants
for s, side in ((1, "Left"), (-1, "Right")):
    part = "%s_Moon_Pendant" % side
    x, sx = 95 * s, 850
    ring(part, "leaf_dark", Q(x, sx, 206.5), 4.4, 1.3, (0, 1, 0), (0, 0, 1), 8)
    tube(part, "leaf_dark", [(Q(x, sx, 209), 1.5), (Q(x, sx, 230), 1.3)], 5)
    ball(part, "leaf", Q(x, sx, 232), 3.8, 1)
    ball(part, "gold", Q(x, sx, 239), 2.6, 1, golden)
    tube(part, "gold", [(Q(x, sx, 240), .8), (Q(x, sx, 247), .8)], 4)
    U = Vector((s * .8, .6, .35))
    N = Vector((s * .6, -.8, 0))
    U = (U - N * U.dot(N)).normalized()
    r = 12.5 if s > 0 else 9.5
    crescent(part, "gold", Q(x, sx, 246 + r), r, U, N.cross(U), N, .52, .2, paint=golden)
    if s < 0:                             # the right one ends in a bead and a tassel, as in the reference
        tube(part, "gold", [(Q(x, sx, 264), .8), (Q(x, sx, 270), .8)], 4)
        ball(part, "leaf", Q(x, sx, 271), 4, 1)
        lathe(part, "tan", Q(x, sx, 274), [(2.4, 0), (3.6, 2), (4.6, 13), (6, 23), (3, 25)], 8, lambda n, c: "tan_dark" if n.z < -.4 else None)

# ---------------------------------------------------------------- moon and sprig on the haunch
for s, side in ((1, "Left"), (-1, "Right")):
    hind = "Hind_%s_Leg" % side
    T = tree(hind, "Main_Torso", "Green_Coat")
    part = "%s_Haunch_Moon" % side

    def lay(sx, sy, lift=1.2):
        return on_side(T, s, sx, sy, lift)

    cx, cy, r = 944, 385, 17.5
    rows = []
    for i in range(15):
        t = i / 14
        q = math.radians(28 + 304 * t)
        w = max(.03, math.sin(math.pi * t) ** .8) * .56
        rows.append([lay(cx + math.cos(q) * r * (1 - w * f), cy + math.sin(q) * r * (1 - w * f), 1.5)[0] for f in (0, .33, .66, 1)])
    bm = bmesh.new()
    vs = [[bm.verts.new(p) for p in row] for row in rows]
    for a, b in zip(vs, vs[1:]):
        for k in range(3):
            f = bm.faces.new((a[k], a[k + 1], b[k + 1], b[k]))
            f.normal_update()
            if f.normal.x * s < 0:
                f.normal_flip()
            f.material_index = INDEX["white"]
    add(bm, part)
    c, n, _ = lay(952, 383, 1.0)
    V = (Vector((0, 0, 1)) - n * n.z).normalized()
    U = V.cross(n)
    for k in range(4):                    # four-pointed star
        q = math.pi / 2 * k
        blade(part, "white", c, c + (U * math.sin(q) + V * math.cos(q)) * (7.5 if k % 2 == 0 else 5.5) * K, 2.2, n, 1.4, ((0, .8), (.25, 1), (1, 0)))
    tube(part, "moss_dark", [(lay(x, y, 1.2)[0], 1.25) for x, y in ((949, 410), (950.5, 416), (952, 421), (953.5, 426), (955.5, 431), (957.5, 436), (959.5, 442))], 4)
    for a, b, w in (((952, 421), (940, 417), 3.4), ((953.5, 426), (966, 418), 3.6), ((955.5, 431), (943, 431), 3.4), ((957.5, 436), (969, 430), 3.4), ((959.5, 440), (962, 456), 3.8)):
        A, n, _ = lay(*a, .8)
        blade(part, "moss_dark", A, lay(*b, 1.2)[0], w, n, 1.8, LEAF)

# ---------------------------------------------------------------- parts become objects, each with its origin on the joint that moves it
GROUPS = {"Body": ("Main_Torso", "Chest", "Tail", "Green_Coat"), "Neck_And_Head": ("Neck", "Head", "Mane", "Left_Ear", "Right_Ear", "Left_Braid", "Right_Braid"),
          "Antlers": ("Left_Antler", "Right_Antler"), "Facial_Details": ("Left_Eye", "Right_Eye", "Muzzle_Nose", "Mouth", "Face_Markings", "Forehead_Moon")}
COLS = {n: collection(n, COL) for n in ("Body", "Neck_And_Head", "Legs", "Hooves", "Antlers", "Leaves", "Flowers", "Forest_Ornaments", "Facial_Details")}


def group_of(name):
    for g, names in GROUPS.items():
        if name in names:
            return g
    for key, g in (("Hoof", "Hooves"), ("Flowers", "Flowers"), ("Leaves", "Leaves"), ("Leaf", "Leaves"), ("Leg", "Legs")):
        if key in name:
            return g
    return "Forest_Ornaments"


PARENT = {n: "Head" for n in ("Muzzle_Nose", "Mouth", "Left_Eye", "Right_Eye", "Face_Markings", "Forehead_Moon", "Leaf_Crest", "Left_Ear", "Right_Ear", "Left_Antler", "Right_Antler", "Mane")}
PARENT.update({"Head": "Neck", "Neck": "Chest", "Chest": "Main_Torso", "Tail": "Main_Torso", "Tail_Leaves": "Tail", "Bark_Cloak": "Main_Torso", "Green_Coat": "Main_Torso"})
ORIGIN = {"Main_Torso": P(0, 880, 390), "Chest": P(0, 830, 395), "Neck": P(0, 800, 352), "Head": P(0, 776, 284), "Tail": P(0, 970, 355), "Bark_Cloak": P(0, 850, 325), "Mane": P(0, 780, 250)}
for s, side in ((1, "Left"), (-1, "Right")):
    PARENT.update({"%s_Antler_Leaves" % side: "%s_Antler" % side, "%s_Antler_Flowers" % side: "%s_Antler" % side, "%s_Bird" % side: "%s_Antler" % side, "%s_Moon_Pendant" % side: "%s_Antler" % side,
                   "%s_Braid" % side: "Head", "%s_Bell" % side: "%s_Braid" % side, "%s_Bell_Leaves" % side: "%s_Bell" % side, "%s_Side_Tassel" % side: "Bark_Cloak"})
    ORIGIN.update({"%s_Antler" % side: Q(s * 17, 766, 242), "%s_Ear" % side: P(s * 28, 778, 248), "%s_Bird" % side: Q(s * 63, 803, 203), "%s_Moon_Pendant" % side: Q(s * 95, 850, 206),
                   "%s_Braid" % side: P(s * 34, 780, 264), "%s_Bell" % side: P(s * 39.5, 758, 341), "%s_Bell_Leaves" % side: P(s * 39.5, 757, 381), "%s_Side_Tassel" % side: P(s * 62, 884, 370),
                   "%s_Eye" % side: SOCKET[s][0]})
    PARENT["%s_Haunch_Moon" % side] = "Hind_%s_Leg" % side
    for end, hip, knee, foot in (("Front", (31, 825, 385), (28, 822, 484), (28.5, 811, 562)), ("Hind", (36, 945, 385), (32, 974, 470), (32, 971, 562))):
        leg, low, hf, cf = ("%s_%s_%s" % (end, side, n) for n in ("Leg", "Lower_Leg", "Hoof", "Leaf_Cuff"))
        PARENT.update({leg: "Main_Torso", low: leg, hf: low, cf: low})
        ORIGIN.update({leg: P(s * hip[0], *hip[1:]), low: P(s * knee[0], *knee[1:]), hf: P(s * foot[0], *foot[1:])})


def origin(name):
    while name not in ORIGIN:
        name = PARENT[name]
    return ORIGIN[name]


ROOT = bpy.data.objects.new("Moonveil_Stag_Root", None)
ROOT.empty_display_size = 0.3
COL.objects.link(ROOT)
METAL = {INDEX[n] for n in ("gold", "gold_light", "gold_dark", "bronze")}
OBJ, INFO = {}, {}
for name, bm in PARTS.items():
    uv = bm.loops.layers.uv.new("UVMap")
    used = {f.material_index in METAL for f in bm.faces}
    for f in bm.faces:
        r, c = divmod(f.material_index, GRID)
        mid = f.calc_center_median()
        ax = f.normal.orthogonal().normalized()
        ay = f.normal.cross(ax)
        for l in f.loops:
            d = l.vert.co - mid
            l[uv].uv = ((c + .5) / GRID + max(-0.04, min(0.04, d.dot(ax) * .1)), (r + .5) / GRID + max(-0.04, min(0.04, d.dot(ay) * .1)))
        f.material_index = 1 if len(used) == 2 and f.material_index in METAL else 0
        f.smooth = False
    bmesh.ops.translate(bm, verts=bm.verts[:], vec=-origin(name))
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    for m in ((MAT, GOLD) if len(used) == 2 else (GOLD,) if True in used else (MAT,)):
        me.materials.append(m)
    o = OBJ[name] = bpy.data.objects.new(name, me)
    COLS[group_of(name)].objects.link(o)
    INFO[name] = sum(len(p.vertices) - 2 for p in me.polygons)
for name, o in OBJ.items():
    p = PARENT.get(name)
    o.parent = OBJ[p] if p else ROOT
    o.location = origin(name) - (origin(p) if p else Vector())

# ---------------------------------------------------------------- studio
me = bpy.data.meshes.new("Studio_Floor")
me.from_pydata([(-20, -20, 0), (20, -20, 0), (20, 20, 0), (-20, 20, 0)], [], [(0, 1, 2, 3)])
fm = bpy.data.materials.new("M_Studio_Floor")
fm.use_nodes = True
fm.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (.7, .72, .75, 1)
me.materials.append(fm)
floor = bpy.data.objects.new("Studio_Floor", me)
floor.is_shadow_catcher = True
LIGHTING.objects.link(floor)
world = bpy.data.worlds.get("Moonveil_Stag_World") or bpy.data.worlds.new("Moonveil_Stag_World")
scene.world = world
world.use_nodes = True
bg = world.node_tree.nodes["Background"]
bg.inputs["Color"].default_value = (1, .985, .965, 1)
bg.inputs["Strength"].default_value = 0.40


def aim(o, loc, target):
    o.location = Vector(loc)
    o.rotation_euler = (Vector(target) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()


def cam(name, loc, target, ortho=None, lens=70):
    c = bpy.data.cameras.new(name)
    if ortho:
        c.type, c.ortho_scale = 'ORTHO', ortho
    else:
        c.lens = lens
    o = bpy.data.objects.new(name, c)
    CAMERAS.objects.link(o)
    aim(o, loc, target)
    return o


sun = bpy.data.lights.new("Key_Sun", 'SUN')
sun.energy, sun.angle, sun.color = 2.35, 0.55, (1, .965, .9)
KEY = bpy.data.objects.new("Key_Sun", sun)
LIGHTING.objects.link(KEY)
rim = bpy.data.lights.new("Rim_Sun", 'SUN')
rim.energy, rim.angle, rim.color = 1.5, 0.4, (.86, .94, 1)
RIM = bpy.data.objects.new("Rim_Sun", rim)
LIGHTING.objects.link(RIM)
SPAN = 500 * K                                    # 500 reference pixels in every orthographic view
MIDY, MIDZ = (872 - CENTER) * K, (GROUND - 346) * K
CAMS = {"HERO": cam("CAM_HERO", (13.10, -14.30, 3.05), (-0.17, 0.0, 1.46), lens=212),
        "FRONT": cam("CAM_FRONT", (0, -12, MIDZ + .5), (0, 0, MIDZ), SPAN),
        "SIDE": cam("CAM_SIDE", (12, MIDY, MIDZ + .5), (0, MIDY, MIDZ), SPAN),
        "BACK": cam("CAM_BACK", (0, 12, MIDZ + .5), (0, 0, MIDZ), SPAN)}
scene.camera = CAMS["HERO"]


def light_for(view):
    """the key light follows the viewer, so the four views are lit alike"""
    T = Vector((0, 0.1, 1))
    d = CAMS[view].location - T
    d.z = 0
    d.normalize()
    left = d.cross(Vector((0, 0, 1)))
    aim(KEY, T + d * 2.6 + left * 3.0 + Vector((0, 0, 4.2)), T)
    aim(RIM, T - d * 3.2 - left * 2.6 + Vector((0, 0, 3.0)), T)


def look_at_viewer(on):
    a = math.radians(1 if on else 0)
    for name, deg in (("Neck", 13), ("Head", 23), ("Left_Braid", -30), ("Right_Braid", -30)):
        OBJ[name].rotation_euler.z = a * deg
    OBJ['Left_Braid'].rotation_euler.x, OBJ['Left_Braid'].rotation_euler.y = -13 * a, -5 * a
    bpy.context.view_layer.update()


def shoot(view, path, w=800, h=800, samples=32):
    light_for(view)
    scene.camera = CAMS[view]
    c = CAMS[view].data
    if c.type == 'ORTHO':
        c.ortho_scale = SPAN * max(1, w / h)
    r = scene.render
    r.engine = 'CYCLES'
    scene.cycles.samples = samples
    scene.cycles.use_denoising = True
    r.resolution_x, r.resolution_y, r.resolution_percentage = w, h, 100
    r.film_transparent = True
    r.image_settings.file_format = 'PNG'
    r.image_settings.color_mode = 'RGBA'
    scene.view_settings.view_transform = 'Standard'
    r.filepath = path
    look_at_viewer(view == 'HERO')
    bpy.ops.render.render(write_still=True)
    look_at_viewer(False)


def pixels(path):
    im = bpy.data.images.load(path, check_existing=False)
    w, h = im.size
    a = np.array(im.pixels[:], dtype=np.float32).reshape(h, w, 4)
    bpy.data.images.remove(im)
    return a


def save_pixels(a, path):
    h, w = a.shape[:2]
    im = bpy.data.images.new("tmp_out", w, h)
    im.pixels = a.astype(np.float32).ravel()
    im.filepath_raw, im.file_format = path, 'PNG'
    im.save()
    bpy.data.images.remove(im)


def backdrop(w, h):
    y = np.linspace(0, 1, h, dtype=np.float32)[:, None, None]
    lo, hi = np.array([.885, .895, .912], np.float32), np.array([.845, .858, .878], np.float32)
    return np.dstack([np.broadcast_to(lo + (hi - lo) * y, (h, w, 3)), np.ones((h, w), np.float32)]).copy()


def over(base, top, x, y):
    """top's lower left corner at (x, y); straight alpha"""
    h, w = top.shape[:2]
    H, W = base.shape[:2]
    x0, y0, x1, y1 = max(x, 0), max(y, 0), min(x + w, W), min(y + h, H)
    t = top[y0 - y:y1 - y, x0 - x:x1 - x]
    a = t[:, :, 3:]
    base[y0:y1, x0:x1, :3] = base[y0:y1, x0:x1, :3] * (1 - a) + t[:, :, :3] * a


INFO["TOTAL"] = sum(INFO.values())


# ---------------------------------------------------------------- presentation sheet, in reference pixels x 2
def text_layer(path, w=2688, h=1512):
    """title and labels, rendered in a scene that is removed afterwards"""
    sc = bpy.data.scenes.new("tmp_text")
    made = []

    def flat(hx, hx2=None, y0=0, y1=1):
        m = bpy.data.materials.new("tmp_text")
        m.use_nodes = True
        n = m.node_tree
        n.nodes.clear()
        e, o = n.nodes.new("ShaderNodeEmission"), n.nodes.new("ShaderNodeOutputMaterial")
        n.links.new(e.outputs[0], o.inputs[0])
        a = [lin(c) for c in srgb(hx)] + [1]
        e.inputs[0].default_value = a
        if hx2:
            g, sep, mr, mix = (n.nodes.new(k) for k in ("ShaderNodeNewGeometry", "ShaderNodeSeparateXYZ", "ShaderNodeMapRange", "ShaderNodeValToRGB"))
            n.links.new(g.outputs["Position"], sep.inputs[0])
            n.links.new(sep.outputs["Y"], mr.inputs[0])
            mr.inputs[1].default_value, mr.inputs[2].default_value = y0, y1
            n.links.new(mr.outputs[0], mix.inputs[0])
            mix.color_ramp.elements[0].color = a
            mix.color_ramp.elements[1].color = [lin(c) for c in srgb(hx2)] + [1]
            n.links.new(mix.outputs[0], e.inputs[0])
        return m

    def write(body, x, y, size, font, m, off=0.0, z=0.0, space=1.0):
        c = bpy.data.curves.new("tmp_text", 'FONT')
        c.body, c.size, c.offset, c.space_character = body, size, off, space
        c.font = bpy.data.fonts.load(font, check_existing=True)
        c.align_x, c.align_y = 'CENTER', 'CENTER'
        c.materials.append(m)
        o = bpy.data.objects.new("tmp_text", c)
        o.location = (x, -y, z)
        sc.collection.objects.link(o)
        made.append(o)
    F1, F2 = r"C:\Windows\Fonts\georgiab.ttf", r"C:\Windows\Fonts\arial.ttf"
    write("MOONVEIL STAG", 6.72, .78, .56, F1, flat("2F4148"), 0, .3, 1.04)
    write("LEGENDARY FOREST GUARDIAN", 6.72, 1.19, .22, F2, flat("2F4148"), 0, .3, 1.05)
    for n, x in (("HERO", 2.28), ("FRONT", 5.42), ("SIDE", 8.80), ("BACK", 11.87)):
        write(n, x, 6.72, .25, F2, flat("2F4148"))
    c = bpy.data.cameras.new("tmp_text")
    c.type, c.ortho_scale = 'ORTHO', 13.44
    o = bpy.data.objects.new("tmp_text", c)
    o.location = (6.72, -3.78, 5)
    sc.collection.objects.link(o)
    made.append(o)
    sc.camera = o
    r = sc.render
    r.engine = 'CYCLES'
    sc.cycles.samples = 32
    r.film_transparent, r.resolution_x, r.resolution_y, r.filepath = True, w, h, path
    r.image_settings.file_format, r.image_settings.color_mode = 'PNG', 'RGBA'
    sc.view_settings.view_transform = 'Standard'
    bpy.ops.render.render(write_still=True, scene=sc.name)
    mats = {m for o in made if o.type == 'FONT' for m in o.data.materials}
    for o in made:
        d = o.data
        bpy.data.objects.remove(o)
        (bpy.data.curves if isinstance(d, bpy.types.Curve) else bpy.data.cameras).remove(d)
    for m in mats:
        bpy.data.materials.remove(m)
    for f in list(bpy.data.fonts):
        if f.users == 0:
            bpy.data.fonts.remove(f)
    bpy.data.scenes.remove(sc)


def faded(a, m=90):
    """shadows fade out before the border of each render"""
    h, w = a.shape[:2]
    x = np.minimum(np.arange(w), np.arange(w)[::-1]) / m
    y = np.minimum(np.arange(h), np.arange(h)[::-1]) / m
    f = np.clip(np.minimum(x[None, :], y[:, None]), 0, 1)
    dark = a[:, :, :3].max(2) < 0.02            # pure shadow pixels only, never the creature
    a[:, :, 3] = np.where(dark, a[:, :, 3] * f * f * (3 - 2 * f) * 0.65, a[:, :, 3])
    return a


def sheet(tmp, path, samples=64):
    base = backdrop(2688, 1512)
    for view, w, h, cx, cy in (("BACK", 1000, 1000, 1187, 392), ("SIDE", 1000, 1000, 872, 392), ("FRONT", 1000, 1000, 542, 392),
                               ("HERO", 1000, 1000, 226, 388)):
        p = os.path.join(tmp, "sheet_%s.png" % view)
        shoot(view, p, w, h, samples)
        over(base, faded(pixels(p)), int(cx * 2 - w / 2), int(1512 - cy * 2 - h / 2))
    p = os.path.join(tmp, "sheet_text.png")
    text_layer(p)
    text = pixels(p)
    over(base, text, 0, 0)
    save_pixels(base, path)


def hero(tmp, path, w=1920, h=1920, samples=128):
    p = os.path.join(tmp, "hero.png")
    shoot("HERO", p, w, h, samples)
    base = backdrop(w, h)
    over(base, faded(pixels(p), 160), 0, 0)
    save_pixels(base, path)


def export_fbx(path):
    bpy.ops.object.select_all(action='DESELECT')
    for o in [ROOT] + list(OBJ.values()):
        o.select_set(True)
    bpy.context.view_layer.objects.active = ROOT
    bpy.ops.export_scene.fbx(filepath=path, use_selection=True, object_types={'EMPTY', 'MESH'}, apply_scale_options='FBX_SCALE_ALL',
                             mesh_smooth_type='FACE', use_mesh_modifiers=True, add_leaf_bones=False, bake_anim=False,
                             path_mode='COPY', embed_textures=True)
    bpy.ops.object.select_all(action='DESELECT')
