# Everbloom Stag, traced from the reference sheet.
# Units while modelling are pixels of the reference: (X, sx, sy), where X is the distance from the
# centre line, sx goes from muzzle to tail in the SIDE view and sy goes down. P() converts to metres.
# Running it again rebuilds the model. It only defines and builds; render with sheet() and hero().
import bpy, bmesh, math, os
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree

FOLDER = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\Everbloom_Stag"
K = 1 / 160.0
GROUND = 655.0
CENTER = 880.0


def P(X, sx, sy):
    return Vector((X * K, (sx - CENTER) * K, (GROUND - sy) * K))


scene = bpy.context.scene

# ---------------------------------------------------------------- clean only what this script made before
old = bpy.data.collections.get("Everbloom_Stag")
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


COL = collection("Everbloom_Stag", scene.collection)
MODEL = collection("Everbloom_Stag_Model", COL)
CAMERAS = collection("Cameras", COL)
LIGHTING = collection("Lighting", COL)

# ---------------------------------------------------------------- one palette, one material
PALETTE = [
    ("white", "F8F5EE"), ("ivory", "EFEAE0"), ("shade", "E0D8CA"), ("antler", "F3EDE1"), ("antler_dark", "E2D8C6"), ("ear", "DCC3AE"),
    ("gold", "DDA62F"), ("gold_light", "F0C75A"), ("gold_dark", "AE7A1C"), ("gold_soft", "DDBB6A"), ("magenta", "C4176C"), ("fuchsia", "E0408A"),
    ("burgundy", "7A0B35"), ("crimson", "A30F48"), ("purple", "7B45B0"), ("purple_dark", "592C8C"), ("pollen", "F4AE45"), ("pollen_dark", "DC7F26"),
    ("leaf", "8FB074"), ("leaf_dark", "62894F"), ("coral", "F2A890"), ("brown", "3B1D10"), ("nose", "33292A"), ("nose_light", "54474A"),
    ("amber", "CF8A0E"), ("iris", "F2B21A"), ("iris_light", "FFDB3D"), ("shine", "FFFFFF"), ("ear_light", "EAD7C6"), ("blush", "F6DDD5"), ("iris_deep", "E29E14"), ("iris_mid", "F9C82B")]
INDEX = {n: i for i, (n, _) in enumerate(PALETTE)}
CELL, GRID = 16, 6


def srgb(hx):
    return [int(hx[i:i + 2], 16) / 255 for i in (0, 2, 4)]


def lin(c):
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


img = bpy.data.images.get("Everbloom_Stag_Palette")
if img:
    bpy.data.images.remove(img)
img = bpy.data.images.new("Everbloom_Stag_Palette", CELL * GRID, CELL * GRID)
px = np.ones((CELL * GRID, CELL * GRID, 4), dtype=np.float32)
for i, (_, hx) in enumerate(PALETTE):
    r, c = divmod(i, GRID)
    px[r * CELL:(r + 1) * CELL, c * CELL:(c + 1) * CELL, :3] = srgb(hx)
img.pixels = px.ravel()
img.filepath_raw = os.path.join(FOLDER, "Everbloom_Stag_Palette.png")
img.file_format = 'PNG'
img.save()

MAT = bpy.data.materials.new("M_Everbloom_Stag")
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


# ---------------------------------------------------------------- body, chest and neck
BODY = [(790, 462, 540, 46), (806, 450, 554, 57), (835, 446, 559, 60), (870, 449, 558, 59), (905, 450, 556, 58), (935, 450, 555, 59),
        (958, 456, 552, 57), (975, 468, 542, 47), (985, 484, 526, 30)]
bm = bmesh.new()
skin(bm, [body_ring(*r) for r in BODY])
commit(bm, "Main_Body", "white", bevel=1.4, angle=22, paint=under)
bm = bmesh.new()
skin(bm, upright([(440, 768, 872, 40), (452, 758, 884, 51), (474, 751, 886, 58), (500, 749, 880, 61), (524, 755, 870, 59), (544, 767, 862, 49), (558, 785, 850, 32)], .85))
commit(bm, "Chest", "white", bevel=1.3, angle=20, paint=under)
bm = bmesh.new()
skin(bm, upright([(372, 790, 834, 30), (392, 776, 845, 40), (412, 768, 854, 45), (432, 762, 866, 49), (452, 762, 880, 50), (468, 772, 876, 46)], .85))
commit(bm, "Neck", "white", bevel=1.2, angle=20)
T_BODY, T_CHEST, T_NECK = tree("Main_Body"), tree("Chest"), tree("Neck")

# bib: rows of large tufts, like shingles, from the bottom row to the top one
AX = (0, 815)
tuft("Chest", T_CHEST, AX, 0, 518, 569, 20, 3, "ivory", thick=8)
for th, y0, y1, w in ((24, 514, 557, 17), (47, 512, 549, 15)):
    for s in (1, -1):
        tuft("Chest", T_CHEST, AX, th, y0, y1, w, 4, "ivory", s, 7)
tuft("Chest", T_CHEST, AX, 0, 490, 545, 21, 7, "white", thick=9)
for th, y0, y1, w in ((19, 490, 538, 16), (40, 488, 531, 16), (62, 486, 526, 15), (84, 484, 519, 14)):
    for s in (1, -1):
        tuft("Chest", T_CHEST, AX, th, y0, y1, w, 6, "white" if th in (40, 84) else "ivory", s, 7)
tuft("Chest", T_CHEST + T_NECK, AX, 0, 456, 515, 21, 11, "white", thick=10)
for th, y0, y1, w in ((22, 456, 504, 16), (46, 456, 500, 16), (71, 456, 497, 15), (95, 458, 490, 14)):
    for s in (1, -1):
        tuft("Chest", T_CHEST + T_NECK, AX, th, y0, y1, w, 8, "ivory" if th in (22, 71) else "white", s, 7)
tuft("Neck", T_CHEST + T_NECK, AX, 0, 434, 484, 14, 9, "white", thick=7)
for th, y0, y1, w in ((17, 436, 480, 14), (36, 434, 478, 14), (60, 430, 474, 14), (84, 428, 470, 13)):
    for s in (1, -1):
        tuft("Neck", T_CHEST + T_NECK, AX, th, y0, y1, w, 7, "white", s, 6)
# back of the neck
AN = (0, 806)
for th, y0, y1, w, lift in ((180, 436, 464, 14, 4), (156, 432, 460, 13, 4), (132, 428, 458, 13, 4), (108, 424, 455, 13, 4), (168, 412, 441, 13, 5), (144, 408, 438, 13, 5),
                            (119, 404, 434, 13, 5), (180, 392, 422, 13, 6), (156, 388, 418, 13, 5), (131, 384, 414, 13, 5), (168, 372, 399, 12, 5), (144, 370, 398, 12, 5)):
    for s in ((1, -1) if th != 180 else (1,)):
        tuft("Neck", T_NECK, AN, th, y0, y1, w, lift, "white" if th in (180, 156, 132, 131, 108) else "ivory", s, 5)

for s in (1, -1):                      # flank and belly fringe
    for a, b, w in (((858, 532), (883, 566), 9), ((874, 532), (900, 565), 9), ((890, 531), (917, 562), 9)):
        side_tuft(T_BODY, s, a, b, w, 6, "ivory", 4)
    for a, b, w in (((854, 500), (880, 533), 9), ((870, 502), (897, 534), 9), ((886, 499), (914, 528), 9)):
        side_tuft(T_BODY, s, a, b, w, 6, "white", 4)
blade("Main_Body", "white", P(0, 884, 451), P(0, 912, 447.5), 9, (0, 0, 1), 4)
blade("Main_Body", "white", P(0, 908, 451), P(0, 934, 447.5), 9, (0, 0, 1), 4)

# ---------------------------------------------------------------- legs, in links: leg, lower leg, hoof
def hoof(part, s, sx0, sx1, X0, X1, toe):
    """cloven: two toes with a gap between them"""
    mid = (X0 + X1) / 2
    for a, b, out in ((X0, mid - 1, 0), (mid + 1, X1, 1)):
        rows = [(638, sx0 + 1, sx1 - 2, a + 1.5, b - 1.5), (644, sx0 - toe * .5, sx1 - .5, a + .4, b - .4), (652, sx0 - toe, sx1, a, b), (655, sx0 - toe + 1.5, sx1 - 1.5, a + 1.5, b - 1.5)]
        rings = column(s, rows, 4)
        bm = bmesh.new()
        skin(bm, rings)
        commit(bm, part, "gold", bevel=.9, angle=35, paint=lambda n, c: "gold_light" if n.z > .3 else "gold_dark" if n.y > .6 or n.z < -.5 else None)


def cuff(part, trees, s, axis, top, bot, peak):
    """engraved bracelet; peak: how far the front points up and down"""
    N = 16
    rings = []
    for k in range(N):
        th = 360 * k / N
        p = peak * max(0, 1 - abs((th + 180) % 360 - 180) / 50)
        t, b = top - p, bot + p * .4
        ring = []
        for sy, out in ((t, 1), (t, 4.4), (t + 4, 4.4), (t + 5, 2.7), (b - 5, 2.7), (b - 4, 4.4), (b, 4.4), (b, 1)):
            hit, D = polar(trees, axis, min(sy, 634), th, s)
            q = hit + D * out * K
            q.z = P(0, 0, sy).z
            ring.append(q)
        rings.append(ring)
    bm = bmesh.new()
    skin(bm, rings, closed=True)
    lo, hi = P(0, 0, bot - 5.2).z, P(0, 0, top + 5.2).z
    flatness = lambda n, c: "gold_dark" if abs(n.z) < .3 and lo - peak * .2 * K < c.z < hi + peak * .5 * K else golden(n, c)
    commit(bm, part, "gold", paint=flatness)
    mid = (top + bot) / 2
    for th in (0, 90, 180, 270):                      # diamonds in the engraved band, larger in front
        k = 1 if th else 1.5
        hit, D = polar(trees, axis, mid, th, s)
        gem(part, "gold", hit + D * 3 * K, 3.6 * k, 5 * k, 2.2, D.cross(Vector((0, 0, 1))), (0, 0, 1), D)
        for d in ((22, -22) if th else (24, -24)):
            A, D1 = polar(trees, axis, mid + 4, th + d * .55, s)
            B, D2 = polar(trees, axis, mid - 4, th + d * 1.35, s)
            blade(part, "gold_light", A + D1 * 2.6 * K, B + D2 * 2.8 * K, 1.9, D1, 1.8, LEAF)


def band(part, trees, s, axis, height, wide=2.4):
    N = 18
    rings = []
    for k in range(N):
        th = 360 * k / N
        sy = height(math.cos(math.radians(th)))
        ring = []
        for dy, out in ((-wide, .2), (-wide * .8, 3), (wide * .8, 3), (wide, .2)):
            hit, D = polar(trees, axis, sy + dy, th, s)
            q = hit + D * out * K
            q.z = P(0, 0, sy + dy).z
            ring.append(q)
        rings.append(ring)
    bm = bmesh.new()
    skin(bm, rings, closed=True)
    commit(bm, part, "gold", paint=golden)


def pendant(part, trees, s, axis, th, sy):
    hit, D = polar(trees, axis, sy + 4, th, s)
    S = D.cross(Vector((0, 0, 1)))
    c = hit + D * 3.4 * K
    gem(part, "gold", c + Vector((0, 0, 5 * K)), 3, 3, 2.4, S, (0, 0, 1), D)
    gem(part, "gold", c - Vector((0, 0, 1.5 * K)), 1.2, 3.5, 1.2, S, (0, 0, 1), D)
    gem(part, "gold", c - Vector((0, 0, 8.5 * K)), 3.4, 5.8, 2.6, S, (0, 0, 1), D)


FRONT_AX, HIND_AX, HIND_LOW = (33, 829), (42, 950), (36, 969)
TREES = {}
for s, side in ((1, "Left"), (-1, "Right")):
    leg, low = "Front_%s_Leg" % side, "Front_%s_Lower_Leg" % side
    bm = bmesh.new()
    skin(bm, column(s, [(474, 814, 838, 38, 53), (488, 803, 850, 32, 62.5), (512, 799, 856, 24, 66), (536, 801, 856, 17, 64.5), (558, 808, 853, 14, 57), (580, 814, 850, 14.5, 51.5), (590, 818, 847, 18, 48)], 10))
    commit(bm, leg, "white", bevel=1.2, angle=22, paint=under)
    bm = bmesh.new()
    skin(bm, column(s, [(574, 820, 845, 20, 46), (588, 816.5, 848.5, 16, 50), (606, 816, 848, 16, 49.5), (628, 815, 847.5, 16, 49.5), (641, 812, 846, 17, 49)], 7))
    commit(bm, low, "white", bevel=1.0, angle=30)
    TREES[leg], TREES[low] = tree(leg), tree(low)
    hoof("Front_%s_Hoof" % side, s, 810, 842, 16, 50, 5)
    cuff(low, TREES[low], s, FRONT_AX, 604, 626, 9)
    band(leg, TREES[leg], s, FRONT_AX, lambda c: 547 + 9 * c)
    pendant(leg, TREES[leg], s, FRONT_AX, 0, 559)
    pendant(leg, TREES[leg], s, FRONT_AX, 78, 550)
    for th, y0, y1 in ((178, 548, 575), (160, 562, 588), (196, 560, 586)):
        tuft(leg, TREES[leg], FRONT_AX, th, y0, y1, 8, 7, "white", s, 4)
    for k in range(8):
        tuft(low, TREES[low], FRONT_AX, 45 * k + 12, 625, 642 + (k % 3) * 1.7, 8.5, 3.5, "white" if k % 2 else "ivory", s, 3)

    leg, low = "Hind_%s_Leg" % side, "Hind_%s_Lower_Leg" % side
    bm = bmesh.new()
    skin(bm, column(s, [(470, 936, 962, 38, 52), (484, 922, 976, 31, 62), (508, 914, 985, 24, 66), (534, 915, 984, 18, 65), (552, 920, 981, 16.5, 60), (568, 932, 985, 17, 55), (582, 944, 986, 19, 51)], 11))
    commit(bm, leg, "white", bevel=1.2, angle=22, paint=under)
    bm = bmesh.new()
    skin(bm, column(s, [(562, 948, 982, 22, 48), (574, 944, 989, 18.5, 52), (590, 951, 988, 18.5, 51.5), (606, 954, 984.5, 19, 51.5), (628, 953, 984, 19, 51.5), (641, 950, 983, 20, 51)], 8))
    commit(bm, low, "white", bevel=1.0, angle=30)
    TREES[leg], TREES[low] = tree(leg), tree(low)
    hoof("Hind_%s_Hoof" % side, s, 949, 980, 19.5, 52, 5)
    cuff(low, TREES[low], s, HIND_LOW, 604, 626, 3)
    band(leg, TREES[leg], s, HIND_AX, lambda c: 550 + 9 * c)
    for th, y0, y1, w in ((180, 512, 542, 11), (150, 508, 536, 11), (208, 508, 536, 11), (165, 488, 520, 11), (135, 484, 514, 11), (195, 486, 518, 11)):
        tuft(leg, TREES[leg], HIND_AX, th, y0, y1, w, 6, "white" if y0 < 500 else "ivory", s, 5)
    for k in range(8):
        tuft(low, TREES[low], HIND_LOW, 45 * k + 12, 625, 642 + (k % 3) * 1.7, 8.5, 3.5, "white" if k % 2 else "ivory", s, 3)
    root = P(s * 55, 977, 619)                        # little wings on the hind bracelets
    for tip, w, c in (((63, 1002, 586), 5, "gold_light"), ((62, 1003, 602), 4.6, "gold"), ((60, 997, 615), 4, "gold_light")):
        blade(low, c, root, P(s * tip[0], tip[1], tip[2]), w, (s, -.25, 0), 3.4, ((0, .5), (.45, 1), (.8, .7), (1, 0)), bend=1.5)
    gem(low, "gold", root + Vector((s * 1.5 * K, 0, 0)), 5.5, 5.5, 3.5, (0, 1, 0), (0, 0, 1), (s, 0, 0))

# ---------------------------------------------------------------- tail
TAIL = [(962, 474, 11, 13), (976, 480, 20, 21), (990, 481, 23, 26), (1003, 473, 19, 26), (1009, 460, 13, 21), (1009, 446, 7.5, 12), (1006, 431, 1, 1.4)]
rings = []
for i, (sx, sy, h, w) in enumerate(TAIL):
    a, b = TAIL[max(i - 1, 0)], TAIL[min(i + 1, len(TAIL) - 1)]
    d = Vector((b[0] - a[0], b[1] - a[1])).normalized()
    n = Vector((d.y, -d.x))
    rings.append([P(w * math.sin(q), sx + n.x * h * math.cos(q), sy + n.y * h * math.cos(q)) for q in (2 * math.pi * (k + .5) / 10 for k in range(10))])
bm = bmesh.new()
skin(bm, rings)
commit(bm, "Tail", "white", bevel=1.1, angle=26, paint=under)
blade("Tail", "white", P(0, 990, 502), P(0, 1027, 468), 21, (0, .7, -.7), 8, bend=7)
blade("Tail", "white", P(0, 968, 466), P(0, 992, 441), 12, (0, -.6, .8), 6)
for s in (1, -1):
    blade("Tail", "ivory", P(s * 15, 980, 497), P(s * 17, 1013, 493), 11, (s * .5, .3, -.8), 6, bend=4)
    blade("Tail", "white", P(s * 20, 982, 474), P(s * 15, 1012, 452), 12, (s, .2, .1), 6, bend=4)

# ---------------------------------------------------------------- head: sections from the muzzle to the nape
HEAD = [
    [(0, 712, 417), (7, 712, 417.5), (12, 713, 421), (14, 713, 425), (15, 713.5, 430), (12, 714, 435), (7, 714.5, 438), (0, 714.5, 438.5)],
    [(0, 722, 411), (9, 722, 411.5), (16, 723, 416), (19, 723, 421), (21, 724, 428), (19, 724, 437), (12, 724, 442), (0, 724, 443.5)],
    [(0, 731, 402), (10, 731, 402.5), (16, 733, 409), (20, 733, 418), (28, 734, 427), (28, 735, 438), (18, 735, 444), (0, 735, 446)],
    [(0, 736, 381), (11, 736.5, 382), (15, 743, 383.5), (15, 743, 418.5), (36, 747, 428), (38, 748, 439), (25, 747, 446), (0, 747, 448)],
    [(0, 751, 362), (24, 756, 365), (55, 773, 383.5), (55, 773, 418.5), (58, 773, 428), (51, 775, 440), (34, 771, 446.5), (0, 769, 448.5)],
    [(0, 774, 350), (27, 778, 353), (54, 796, 374), (59, 798, 402), (60, 797, 425), (53, 795, 439), (36, 790, 446), (0, 788, 447)],
    [(0, 800, 352), (25, 802, 355), (47, 812, 372), (53, 814, 400), (53, 814, 420), (45, 812, 434), (30, 808, 441), (0, 806, 442)],
    [(0, 820, 364), (16, 820, 366), (30, 824, 380), (34, 825, 400), (33, 825, 415), (28, 824, 426), (18, 822, 432), (0, 820, 433)]]
bm = bmesh.new()
rings = [[P(*p) for p in r] + [P(-p[0], p[1], p[2]) for p in reversed(r[1:-1])] for r in HEAD]
vr = skin(bm, rings, caps=(False, False))
for ring in (vr[0], vr[-1]):
    n = len(ring)
    for i in range(n // 2):
        vs = list(dict.fromkeys((ring[i], ring[i + 1], ring[-(i + 1) % n], ring[-i % n])))
        if len(vs) > 2:
            bm.faces.new(vs)
bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
EYE_A, EYE_B = 20.0, 15.4
SOCKET = {}
for s in (1, -1):
    ids = {vr[3][2 * s], vr[3][3 * s], vr[4][2 * s], vr[4][3 * s]}
    f = next(f for f in bm.faces if set(f.verts) == ids)
    N = f.normal.normalized()
    U = Vector((0, -1, 0))
    U = (U - N * U.dot(N)).normalized()          # towards the muzzle
    V = (Vector((0, 0, 1)) - N * N.z).normalized()
    SOCKET[s] = (f.calc_center_median() - U * .5 * K, N, U, V)
commit(bm, "Stag_Head", "white", bevel=1.5, angle=18, paint=under)
T_HEAD = tree("Stag_Head")
HT = T_HEAD[0][1]


def on_face(X, sy, lift=0.0, spread=1.0):
    """point of the face as seen in the FRONT view; spread > 0 looks from a little outside"""
    A, B = P(X * (1 + spread), 640, sy), P(X, 730, sy)
    D = (B - A).normalized()
    hit, n, _, _ = HT.ray_cast(A, D)
    return hit + n * lift * K, n


# nose and mouth
bm = bmesh.new()
NOSE = [(-7, 415.5), (7, 415.5), (12.2, 418.5), (11.2, 423), (4, 429), (-4, 429), (-11.2, 423), (-12.2, 418.5)]
skin(bm, [[P(x * k, sx, 421 + (y - 421) * k) for x, y in NOSE] for sx, k in ((708.5, .72), (711, 1), (720, .96))])
commit(bm, "Nose", "nose", bevel=.8, angle=30, paint=lambda n, c: "nose_light" if n.z > .5 else None)
tube("Mouth", "brown", [(on_face(0, y, .2)[0], .9) for y in (428, 431.5, 434.6)], 4)
for s in (1, -1):
    pts = [on_face(s * x, y, .2)[0] for x, y in ((0, 434.4), (5, 436.6), (11, 436.6), (17, 434.8), (22, 432), (26, 428.5))]
    tube("Mouth", "brown", [(p, r) for p, r in zip(pts, (.9, 1, 1, 1, .9, .4))], 4)

# eyes: discs laid on a flat side of the head
def disc(part, color, o, U, V, N, cu, cv, ru, rv, lift, seg=20, cut=None):
    bm = bmesh.new()
    pts = [(cu + ru * math.cos(a), cv + rv * math.sin(a)) for a in (2 * math.pi * k / seg for k in range(seg))]
    if cut:                      # keeps only the band between two heights
        band = []
        for (u0, v0), (u1, v1) in zip(pts, pts[1:] + pts[:1]):
            if cut[0] <= v0 <= cut[1]:
                band.append((u0, v0))
            for h in sorted(cut, reverse=v1 < v0):
                if min(v0, v1) < h < max(v0, v1):
                    band.append((u0 + (u1 - u0) * (h - v0) / (v1 - v0), h))
        pts = band
    f = bm.faces.new([bm.verts.new(o + U * u * K + V * v * K + N * lift * K) for u, v in pts])
    f.normal_update()
    if f.normal.dot(N) < 0:
        f.normal_flip()
    f.material_index = INDEX[color]
    bmesh.ops.triangulate(bm, faces=[f])
    add(bm, part)


for s, side in ((1, "Left"), (-1, "Right")):
    c, N, U, V = SOCKET[s]
    a, b = EYE_A, EYE_B
    part = "%s_Eye" % side
    for color, cu, cv, ru, rv, lift, cut in (
            ("brown", 0, 0, 1, 1, .5, None), ("shine", -.03, -.12, .93, .84, 1.0, None), ("brown", .13, -.09, .79, .87, 1.5, None),
            ("amber", .13, -.11, .74, .82, 2.0, (.45, 1)), ("iris_deep", .13, -.11, .74, .82, 2.0, (.20, .45)), ("iris", .13, -.11, .74, .82, 2.0, (-.08, .20)),
            ("iris_mid", .13, -.11, .74, .82, 2.0, (-.36, -.08)), ("iris_light", .13, -.11, .74, .82, 2.0, (-1, -.36)),
            ("shine", .36, .33, .20, .25, 2.7, None), ("shine", -.12, -.52, .08, .10, 2.7, None)):
        disc(part, color, c, U, V, N, cu * a, cv * b, ru * a, rv * b, lift, cut=cut and (cut[0] * b, cut[1] * b))
    for (u0, v0), (u1, v1), w in (((-.84, .5), (-1.26, .42), 2.6), ((-.72, .68), (-1.12, .82), 2.0)):      # lashes
        blade(part, "brown", c + U * u0 * a * K + V * v0 * b * K + N * .8 * K, c + U * u1 * a * K + V * v1 * b * K + N * 1.2 * K, w, N, 1.6, ((0, 1), (.5, .7), (1, 0)))

# cheek tufts
for s in (1, -1):
    for a, b, w, t in (((53, 797, 386), (70, 823, 407), 8, 4), ((55, 794, 401), (73, 825, 426), 9, 4.5), ((54, 787, 417), (69, 815, 441), 9, 4.5),
                       ((47, 777, 429), (58, 799, 451), 8, 4), ((46, 810, 376), (60, 831, 394), 8, 4)):
        blade("Stag_Head", "white", P(s * a[0], *a[1:]), P(s * b[0], *b[1:]), w, (s, -.45, -.1), t, SPIKE)

# golden marks on the forehead
A, n = on_face(0, 377, .3)
blade("Head_Gold", "gold_soft", on_face(0, 392, .5)[0], A, 3.0, n, 1.4, ((0, .1), (.72, 1), (1, .3)))
for s in (1, -1):
    for a, b, w in (((4.5, 379), (15.5, 375), 2.2), ((5, 373.5), (12.5, 368.5), 2.0)):
        A, n = on_face(s * a[0], a[1], .5, .1)
        blade("Head_Gold", "gold_soft", A, on_face(s * b[0], b[1], .7, .1)[0], w, n, 1.4, LEAF)

# ---------------------------------------------------------------- ears
for s, side in ((1, "Left"), (-1, "Right")):
    out = [P(s * x, 805 + (x - 50) * .95, sy) for x, sy in ((46, 374), (55, 357), (74, 347.5), (104, 345), (103.5, 356), (93, 376), (80, 386), (60, 386))]
    N = Vector((s * .69, -.72, 0)).normalized()
    mid = sum(out, Vector()) / len(out)
    out = [p - N * (p - mid).dot(N) for p in out]
    m, nn = mid.copy(), N.copy()
    bm = bmesh.new()
    skin(bm, [[mid.lerp(p, .55) - N * 11 * K for p in out], [mid.lerp(p, .92) - N * 6 * K for p in out], [p + N * 1.5 * K for p in out],
              [mid.lerp(p, .80) + N * 1.5 * K for p in out], [mid.lerp(p, .62) - N * 4.5 * K for p in out]])
    commit(bm, "%s_Ear" % side, "white", bevel=.9, angle=78,
           paint=lambda n, c: "ear" if -5 * K < (c - m).dot(nn) < 1.0 * K and (n.dot(nn) > .15 or n.dot(c - m) < 0) else None)
    U = (out[3] - out[0]).normalized()
    blade("%s_Ear" % side, "ear_light", mid - U * 17 * K - N * 3.6 * K, mid + U * 15 * K - N * 3.6 * K, 5.5, N, 2.6, LEAF)

# ---------------------------------------------------------------- antlers
BEAM = [(14, 792, 354, 9), (27, 797, 339, 8.6), (52, 812, 328, 8.2), (76, 829, 320, 8), (95, 850, 310, 7.8), (107, 874, 302, 7), (115, 902, 303, 6.4), (123, 935, 308, 5.4), (131, 966, 301, 4), (137, 989, 279, 1.1)]
TINES = [
    [(34, 796, 335, 6.5), (40, 772, 324, 6.2), (42, 757, 307, 4.6), (37, 754, 285, 1.2)],
    [(60, 817, 326, 6.2), (71, 810, 309, 5.6), (73, 805, 293, 4), (69, 804, 275, 1.2)],
    [(92, 846, 312, 7.2), (102, 855, 290, 7.4), (105, 862, 268, 7), (99, 871, 240, 5.6), (88, 875, 218, 3.8), (74, 868, 197, 1.2)],
    [(104, 861, 264, 5.2), (92, 850, 256, 4.6), (78, 842, 246, 3.4), (65, 837, 230, 1.1)],
    [(104, 861, 274, 5.2), (114, 879, 264, 4.6), (121, 893, 248, 3.4), (122, 900, 225, 1.1)],
    [(117, 908, 304, 5.6), (124, 924, 284, 4.8), (123, 931, 260, 3.7), (113, 926, 229, 1.1)],
    [(120, 922, 307, 5.8), (128, 944, 285, 5.4), (128, 958, 260, 4.4), (122, 958, 238, 3.2), (113, 946, 213, 1.1)],
    [(128, 953, 269, 3.8), (131, 965, 265, 3), (133, 975, 252, 1)],
    [(125, 938, 309, 3.6), (128, 948, 317, 2.7), (131, 959, 326, .9)],
    [(127, 950, 306, 3.4), (126, 957, 297, 2.6), (124, 963, 286, .9)]]


def opened(p):
    return (p[0] + max(0, p[0] - 100) * .6 * min(1, max(0, (p[1] - 870) / 50)),) + tuple(p[1:])


for s, side in ((1, "Left"), (-1, "Right")):
    part = "%s_Antler" % side
    for pts in [BEAM] + TINES:
        c = curve([(p[0] * s,) + p[1:] for p in map(opened, pts)], 2)
        tube(part, "antler", [(P(*p[:3]), max(p[3], .8)) for p in c], 7, lambda n, c: "antler_dark" if n.z < -.45 else None)

# ---------------------------------------------------------------- flowers
KINDS = {"magenta": ("magenta", "fuchsia"), "fuchsia": ("fuchsia", "magenta"), "burgundy": ("burgundy", "crimson"), "mix": ("burgundy", "magenta"),
         "crimson": ("crimson", "magenta"), "purple": ("purple", "purple_dark"), "coral": ("coral", "coral")}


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


def leaf(part, a, b, w, N, color="leaf"):
    blade(part, color, a, b, w, N, 2.4, LEAF, bend=1.5, ridge=.7)


CROWN = "Flower_Crown"
flower(CROWN, P(0, 751, 350), (0, -.86, .5), 23, "magenta", math.pi / 6)
for s in (1, -1):
    flower(CROWN, P(s * 35, 767, 357), flip((.62, -.68, .38), s), 18, "mix" if s < 0 else "magenta", .3 * s)
    flower(CROWN, P(s * 55, 793, 368), flip((.86, -.32, .38), s), 11.5, "purple", .2)
    flower(CROWN, P(s * 41, 812, 357), flip((.62, .5, .6), s), 11, "burgundy", .4)
    flower(CROWN, P(s * 21, 814, 353), flip((.15, .62, .76), s), 10, "fuchsia", .1)
    for a, b, w, n in (((10, 760, 346), (21, 764, 325), 6, (.1, -1, .3)), ((12, 751, 358), (27, 750, 369), 5.5, (.3, -.9, .3)), ((50, 782, 366), (58, 789, 392), 7, (.85, -.5, .1)),
                       ((57, 797, 366), (66, 806, 388), 6, (.9, -.3, .1)), ((52, 786, 360), (66, 792, 353), 5, (.5, -.6, .6)), ((8, 806, 351), (12, 826, 354), 7, (.1, .3, 1)), ((30, 812, 354), (34, 830, 362), 6, (.3, .5, .8))):
        leaf(CROWN, P(s * a[0], *a[1:]), P(s * b[0], *b[1:]), w, flip(n, s), "leaf" if w > 5.6 else "leaf_dark")

for s, side in ((1, "Left"), (-1, "Right")):
    part = "%s_Antler_Flowers" % side
    for pos, n, r, kind, roll in (
            ((88, 829, 318), (.66, -.74, .1), 20, "mix" if s < 0 else "crimson", .1), ((109, 858, 249), (.72, -.68, .12), 17.5, "magenta" if s > 0 else "mix", .35),
            ((95, 852, 276), (-.35, -.93, .1), 11, "burgundy", 0), ((114, 878, 272), (.93, -.36, .05), 11, "burgundy" if s > 0 else "purple", .3),
            ((109, 852, 295), (.75, -.65, .1), 10.5, "fuchsia", .2), ((121, 903, 301), (.95, -.25, .15), 13, "burgundy", .5),
            ((131, 934, 283), (.95, -.2, .2), 11.5, "fuchsia", 0), ((116, 884, 310), (.9, -.2, -.38), 10, "purple", .2),
            ((49, 802, 327), (.15, -.95, .3), 9.5, "fuchsia", 0), ((52, 821, 326), (0, .95, .3), 9.5, "fuchsia", .3), ((99, 868, 312), (.1, .85, -.5), 12, "burgundy", .2),
            ((107, 874, 250), (.3, .95, .1), 11, "crimson", .1)):
        pos = opened(pos)
        flower(part, P(s * pos[0], *pos[1:]), flip(n, s), r, kind, roll * s)
    for a, b, w, n in (((84, 836, 308), (80, 832, 283), 6, (.3, -.95, .1)), ((98, 846, 324), (112, 858, 339), 7, (.6, -.6, .5)), ((76, 830, 326), (68, 838, 342), 6.5, (.3, -.8, .5)),
                       ((104, 858, 318), (120, 876, 330), 6.5, (.6, -.5, .6)), ((104, 868, 240), (112, 892, 220), 6.5, (.8, -.3, .3)), ((112, 866, 256), (128, 870, 266), 5.5, (.4, -.8, .4)),
                       ((98, 872, 252), (96, 884, 234), 6.5, (0, 1, .2)), ((92, 838, 330), (92, 838, 346), 6, (.6, -.8, 0))):
        leaf(part, P(s * a[0], *a[1:]), P(s * b[0], *b[1:]), w, flip(n, s), "leaf" if w > 6.2 else "leaf_dark")

# ---------------------------------------------------------------- flowers and gold on the body (each goes to the part it lies on)
for s, side in ((1, "Left"), (-1, "Right")):
    front, hind = "Front_%s_Leg" % side, "Hind_%s_Leg" % side
    T = tree("Main_Body", "Chest", "Neck", front, hind)
    F = {"Main_Body": "Body_Flowers", "Chest": "Chest_Flowers", "Neck": "Neck_Flowers", front: front, hind: hind}
    for sx, sy, r, kind, lift, tilt, target in (
            (832, 415, 8.5, "crimson", 5, 0, "Neck_Flowers"), (842, 458, 17.5, "magenta", 7, .1, "Chest_Flowers"), (814, 483, 11.5, "mix", 6.5, 0, "Chest_Flowers"),
            (781, 501, 9.5, "crimson", 8, 0, "Chest_Flowers"), (882, 466, 10.5, "crimson", 2, .2, "Body_Flowers"), (860, 487, 9, "coral", 2, 0, "Body_Flowers")):
        c, n, _ = on_side(T, s, sx, sy, lift)
        n = (n + Vector((s * .5, -.1, tilt))).normalized()
        flower(target, c, n, r, kind, .15, .2)
    for a, b, w in (((886, 470), (904, 464), 5), ((878, 474), (884, 486), 5.5)):
        A, n, _ = on_side(T, s, *a, 1.5)
        leaf("Body_Flowers", A, on_side(T, s, *b, 2.5)[0], w, n, "leaf")

    def lay(points, lift=1.0):
        return [on_side(T, s, sx, sy, lift) for sx, sy in points]

    def wire(points, r=.9, color="gold", part=None):
        L = lay(points)
        tube(part or L[len(L) // 2][2], color, [(p, r if i < len(L) - 1 else r * .6) for i, (p, _, _) in enumerate(L)], 4)

    def sprig(a, b, w, color="gold", part=None):
        (A, n, own), (B, _, _) = lay((a, b), 1.2)
        blade(part or own, color, A, B, w, n, 2.2, LEAF)

    # vine on the back
    wire(((893, 472), (904, 475), (916, 476.5), (928, 476), (938, 473), (946, 468), (953, 463), (960, 460)), .9, "gold_soft", "Body_Gold")
    for a, b, w in (((908, 476), (920, 486), 2.6), ((922, 476.5), (936, 481), 2.4), ((928, 475), (935, 465), 2.6), ((938, 473), (951, 472), 2.2), ((946, 468), (950, 461), 2)):
        sprig(a, b, w, "gold_soft", "Body_Gold")
    # stars
    for cx, cy, r in ((828, 521, 11), (956, 494, 10)):
        ring = [(cx + rr * k * math.sin(math.pi * i / 5), cy - rr * k * math.cos(math.pi * i / 5)) for k in (1, .62) for i, rr in ((i, r if i % 2 == 0 else r * .5) for i in range(10))]
        L = lay(ring, .9)
        bm = bmesh.new()
        v = [bm.verts.new(p) for p, _, _ in L]
        for i in range(10):
            f = bm.faces.new((v[i], v[(i + 1) % 10], v[10 + (i + 1) % 10], v[10 + i]))
            f.normal_update()
            if f.normal.x * s < 0:
                f.normal_flip()
            f.material_index = INDEX["gold_soft"]
        add(bm, L[0][2])
    # crest above the hind band
    c, n, _ = on_side(T, s, 950, 545, 3.4)
    gem(hind, "gold", c, 7, 8.5, 3, (0, 1, 0), (0, 0, 1), n)
    wire(((948, 538), (945, 528), (941, 518)), 1.1, "gold", hind)
    for a, b, w in (((942, 520), (937, 505), 3.2), ((944, 527), (933, 519), 2.6), ((946, 528), (953, 516), 2.8), ((946, 533), (958, 524), 2.4)):
        sprig(a, b, w, "gold_light", hind)
    for d in (1, -1):
        wire([(947 + d * x, y) for x, y in ((2, 538), (8, 532), (14, 532), (15.5, 536.5), (12, 538.5), (10, 536))], 1.1, "gold", hind)
    # knot on the front band
    wire(((818, 546), (822, 549), (832, 552), (840, 547)), 1.1, "gold", front)
    wire(((826, 556), (833, 548), (841, 541), (849, 539)), 1.2, "gold", front)
    c, n, _ = on_side(T, s, 819, 545, 1.5)
    gem(front, "gold", c, 3, 3, 2, (0, 1, 0), (0, 0, 1), n)

# ---------------------------------------------------------------- parts become objects
ROOT = bpy.data.objects.new("Everbloom_Stag_Root", None)
ROOT.empty_display_size = 0.3
MODEL.objects.link(ROOT)
PARENT = {n: "Stag_Head" for n in ("Nose", "Mouth", "Left_Eye", "Right_Eye", "Left_Ear", "Right_Ear", "Left_Antler", "Right_Antler", "Flower_Crown", "Head_Gold")}
PARENT.update({"Stag_Head": "Neck", "Neck_Flowers": "Neck", "Chest_Flowers": "Chest", "Body_Flowers": "Main_Body", "Body_Gold": "Main_Body"})
for side in ("Left", "Right"):
    PARENT["%s_Antler_Flowers" % side] = "%s_Antler" % side
    for end in ("Front", "Hind"):
        PARENT["%s_%s_Lower_Leg" % (end, side)] = "%s_%s_Leg" % (end, side)
        PARENT["%s_%s_Hoof" % (end, side)] = "%s_%s_Lower_Leg" % (end, side)
OBJ, INFO = {}, {}
for name, bm in PARTS.items():
    uv = bm.loops.layers.uv.new("UVMap")
    for f in bm.faces:
        r, c = divmod(f.material_index, GRID)
        mid = f.calc_center_median()
        ax = f.normal.orthogonal().normalized()
        ay = f.normal.cross(ax)
        for l in f.loops:
            d = l.vert.co - mid
            l[uv].uv = ((c + .5) / GRID + max(-0.04, min(0.04, d.dot(ax) * .1)), (r + .5) / GRID + max(-0.04, min(0.04, d.dot(ay) * .1)))
        f.material_index = 0
        f.smooth = False
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    me.materials.append(MAT)
    o = OBJ[name] = bpy.data.objects.new(name, me)
    MODEL.objects.link(o)
    INFO[name] = sum(len(p.vertices) - 2 for p in me.polygons)
for name, o in OBJ.items():
    p = PARENT.get(name)
    o.parent = OBJ[p] if p else ROOT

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
world = bpy.data.worlds.get("Everbloom_Stag_World") or bpy.data.worlds.new("Everbloom_Stag_World")
scene.world = world
world.use_nodes = True
bg = world.node_tree.nodes["Background"]
bg.inputs["Color"].default_value = (1, .985, .965, 1)
bg.inputs["Strength"].default_value = 0.42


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
sun.energy, sun.angle = 2.0, 0.8
KEY = bpy.data.objects.new("Key_Sun", sun)
LIGHTING.objects.link(KEY)
SPAN = 500 * K                                    # 500 reference pixels in every orthographic view
MIDY, MIDZ = (865 - CENTER) * K, (GROUND - 425) * K
CAMS = {"HERO": cam("CAM_HERO", (6.7, -9.3, 2.9), (0.05, 0.0, 1.40), lens=122),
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
    bpy.ops.render.render(write_still=True)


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
    F1, F2 = r"C:\Windows\Fonts\ariblk.ttf", r"C:\Windows\Fonts\arialbd.ttf"
    TITLE = "EVERBLOOM STAG"
    write(TITLE, 6.72, .96, .72, F1, flat("E89A2C", "FFE08A", -1.22, -.70), 0, .3, 1.06)
    write("LEGENDARY PET", 6.72, 1.55, .26, F2, flat("B5761F"))
    for n, x in (("HERO", 2.14), ("FRONT", 5.46), ("SIDE", 8.80), ("BACK", 11.68)):
        write(n, x, 6.95, .32, F2, flat("3E3F45"))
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


def outlined(text):
    """round outline of the title, grown from the letters: dark, gold, and a dark step below"""
    a = text[:, :, 3].copy()
    a[:int(a.shape[0] * .815)] = 0                   # only the title, at the top of the sheet

    def grow(m, rad, down=0):
        out = np.zeros_like(m)
        for dy in range(-rad, rad + 1):
            w = int(math.sqrt(rad * rad - dy * dy))
            row = m.copy()
            for dx in range(1, w + 1):
                row[:, dx:] = np.maximum(row[:, dx:], m[:, :-dx])
                row[:, :-dx] = np.maximum(row[:, :-dx], m[:, dx:])
            out = np.maximum(out, np.roll(row, dy - down, 0))
        return out
    res = np.zeros_like(text)
    for rad, down, hx in ((14, 10, "8A4B12"), (13, 0, "D9892B"), (5, 0, "8A4B12")):
        m = grow(a, rad, down)[:, :, None]
        res[:, :, :3] = res[:, :, :3] * (1 - m) + np.array(srgb(hx), np.float32) * m
        res[:, :, 3:] = np.maximum(res[:, :, 3:], m)
    return res


def sheet(tmp, path, samples=64):
    base = backdrop(2688, 1512)
    for view, w, h, cx, cy in (("BACK", 1000, 1000, 1170, 425), ("SIDE", 1000, 1000, 872, 425), ("FRONT", 1000, 1000, 546, 425),
                               ("HERO", 1000, 1000, 208, 418)):
        p = os.path.join(tmp, "sheet_%s.png" % view)
        shoot(view, p, w, h, samples)
        over(base, faded(pixels(p)), int(cx * 2 - w / 2), int(1512 - cy * 2 - h / 2))
    p = os.path.join(tmp, "sheet_text.png")
    text_layer(p)
    text = pixels(p)
    over(base, outlined(text), 0, 0)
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
    for o in MODEL.objects:
        o.select_set(True)
    bpy.context.view_layer.objects.active = ROOT
    bpy.ops.export_scene.fbx(filepath=path, use_selection=True, object_types={'EMPTY', 'MESH'}, apply_scale_options='FBX_SCALE_ALL',
                             mesh_smooth_type='FACE', use_mesh_modifiers=True, add_leaf_bones=False, bake_anim=False,
                             path_mode='COPY', embed_textures=True)
    bpy.ops.object.select_all(action='DESELECT')
