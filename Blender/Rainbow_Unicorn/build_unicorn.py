# Rainbow Unicorn, traced from the reference sheet.
# Units while modelling are pixels of the reference: (X, sx, sy), where X is the distance from the
# centre line, sx goes from muzzle to tail in the SIDE view and sy goes down. P() converts to metres.
# Running it again rebuilds the model and removes its pivots.
import bpy, bmesh, math, os
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree

FOLDER = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\Rainbow_Unicorn"
K = 1 / 160.0
GROUND = 594.0
CENTER = 872.0


def P(X, sx, sy):
    return Vector((X * K, (sx - CENTER) * K, (GROUND - sy) * K))


scene = bpy.context.scene

# ---------------------------------------------------------------- clean only what this script made before
old = bpy.data.collections.get("Rainbow_Unicorn")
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


COL = collection("Rainbow_Unicorn", scene.collection)
MODEL = collection("Rainbow_Unicorn_Model", COL)
CAMERAS = collection("Cameras", COL)
LIGHTING = collection("Lighting", COL)

# ---------------------------------------------------------------- one palette, one material
PALETTE = [
    ("white", "F8F8F5"), ("ivory", "E9E7E2"), ("shade", "D5D2CD"), ("ear", "DCCFCC"), ("red", "EF5350"),
    ("orange", "FF9F43"), ("yellow", "FFD54F"), ("green", "66BB6A"), ("blue", "42A5F5"), ("indigo", "536DFE"),
    ("violet", "AB47BC"), ("horn", "E8D19A"), ("horn_line", "D3AC5C"), ("hoof", "E3BC66"), ("black", "120E1C"),
    ("night", "2B1D52"), ("iris", "49346F"), ("violet_eye", "8A5AD0"), ("shine", "FFFFFF"), ("mouth", "B98F92"), ("nostril", "9A938D")]
INDEX = {n: i for i, (n, _) in enumerate(PALETTE)}
CELL, GRID = 16, 5


def srgb(hx):
    return [int(hx[i:i + 2], 16) / 255 for i in (0, 2, 4)]


def lin(c):
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


img = bpy.data.images.get("Rainbow_Unicorn_Palette")
if img:
    bpy.data.images.remove(img)
img = bpy.data.images.new("Rainbow_Unicorn_Palette", CELL * GRID, CELL * GRID)
px = np.ones((CELL * GRID, CELL * GRID, 4), dtype=np.float32)
for i, (_, hx) in enumerate(PALETTE):
    r, c = divmod(i, GRID)
    px[r * CELL:(r + 1) * CELL, c * CELL:(c + 1) * CELL, :3] = srgb(hx)
img.pixels = px.ravel()
img.filepath_raw = os.path.join(FOLDER, "Rainbow_Unicorn_Palette.png")
img.file_format = 'PNG'
img.save()

MAT = bpy.data.materials.new("M_Rainbow_Unicorn")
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


def commit(bm, part, color, bevel=0.0, angle=30, paint=None):
    """closes one solid, colours its faces and adds it to a part"""
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    for f in bm.faces:
        f.material_index = INDEX[color]
    if paint:
        for f in bm.faces:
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
    me = bpy.data.meshes.new("tmp")
    bm.to_mesh(me)
    bm.free()
    PARTS.setdefault(part, bmesh.new()).from_mesh(me)
    bpy.data.meshes.remove(me)


def skin(bm, rings, caps=(True, True)):
    vr = [[bm.verts.new(p) for p in r] for r in rings]
    n = len(vr[0])
    for a, b in zip(vr, vr[1:]):
        for k in range(n):
            bm.faces.new((a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]))
    if caps[0]:
        bm.faces.new(vr[0])
    if caps[1]:
        bm.faces.new(vr[-1])
    return vr


def octagon(x0, x1, y0, y1, ch):
    """box section with cut corners, as (x, y) pairs; ch in pixels"""
    c = min(ch, (x1 - x0) * 0.45, (y1 - y0) * 0.45)
    return [(x0 + c, y0), (x1 - c, y0), (x1, y0 + c), (x1, y1 - c), (x1 - c, y1), (x0 + c, y1), (x0, y1 - c), (x0, y0 + c)]


def column(s, rows, ch):
    """rows: sy, sx0, sx1, X0, X1 -> horizontal sections"""
    return [[P(s * x, sx, r[0]) for sx, x in octagon(r[1], r[2], r[3], r[4], ch)] for r in rows]


def beam(s, rows, ch):
    """rows: sx, sy0, sy1, X centre, X half width -> sections across the length of the body"""
    return [[P(s * x, r[0], sy) for x, sy in octagon(r[3] - r[4], r[3] + r[4], r[1], r[2], ch)] for r in rows]


# ---------------------------------------------------------------- horse body
def body_ring(sx, top, bot, w, n=12, power=0.72):
    out = []
    for i in range(n):
        a = 2 * math.pi * (i + 0.5) / n
        c, s = math.cos(a), math.sin(a)
        c = math.copysign(abs(c) ** power, c)
        s = math.copysign(abs(s) ** power, s)
        out.append(P(w * s, sx, (top + bot) / 2 - (bot - top) / 2 * c))
    return out


def under(n, c):                      # faces that look down are a tone darker
    return "ivory" if n.z < -0.5 else None


BODY = [(797, 432, 492, 34), (815, 414, 511, 54), (850, 414, 516, 54.5),
        (886, 414.5, 515.5, 54.5), (925, 412, 510, 54), (950, 420, 503, 52), (964, 432, 494, 45), (972, 447, 482, 32)]
bm = bmesh.new()
skin(bm, [body_ring(*r) for r in BODY])
commit(bm, "Main_Body", "white", bevel=1.4, angle=24, paint=under)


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


bm = bmesh.new()
skin(bm, upright([(408, 789, 822, 31), (420, 777.5, 828, 43), (434, 774, 836, 50), (446, 773, 846, 53), (471, 773.5, 854, 53.5), (488, 780, 852, 51),
                  (502, 792, 850, 43), (511, 806, 846, 29)], .85))
commit(bm, "Chest", "white", bevel=1.3, angle=20, paint=under)

# neck: starts inside the head and ends inside the body
bm = bmesh.new()
skin(bm, upright([(348, 796, 836, 32), (375, 787, 846, 37), (396, 781, 856, 39.5), (414, 780, 868, 41.5), (430, 786, 884, 42), (448, 796, 880, 40)], .8))
commit(bm, "Neck", "white", bevel=1.2, angle=22)

# ---------------------------------------------------------------- legs, in links: leg, lower leg, hoof
def hoof(part, s, sx0, sx1, X0, X1, y0, y1, toe):
    """y0, y1: height of the rim in front and behind; toe: how far the front leans out"""
    rows = [(y0, sx0, sx1, X0 + 1.5, X1 - 1.5), (590.5, sx0 - toe, sx1 + .5, X0, X1), (594, sx0 - toe + 1.5, sx1 - 1, X0 + 1.5, X1 - 1.5)]
    rings = column(s, rows, 6)
    for v in rings[0]:
        t = (v.y / K + CENTER - sx0) / (sx1 - sx0)
        v.z = P(0, 0, y0 + (y1 - y0) * t).z
    bm = bmesh.new()
    skin(bm, rings)
    commit(bm, part, "hoof", bevel=1.0, angle=40)


for s, side in ((1, "Left"), (-1, "Right")):
    bm = bmesh.new()
    skin(bm, column(s, [(451, 813, 830, 40, 56), (459, 801, 841, 34, 63), (480, 796, 847, 28, 67.5), (502, 798.5, 845.5, 26, 67.5),
                        (525, 803, 841, 25.5, 66), (541, 805.5, 839, 26, 65)], 9))
    commit(bm, "Front_%s_Leg" % side, "white", bevel=1.2, angle=24, paint=under)
    low = "Front_%s_Lower_Leg" % side
    bm = bmesh.new()
    skin(bm, column(s, [(526, 810, 832, 33, 58), (538, 806, 837, 28.5, 62.5), (556, 801.5, 837.5, 26.5, 63.5), (572, 800, 837, 26, 64), (581, 803, 834, 30, 60)], 6))
    commit(bm, low, "white", bevel=1.0, angle=30)
    bm = bmesh.new()                                 # knee cap
    skin(bm, [[P(s * x, sx, sy) for x, sy in octagon(33, 56, 531, 545, 2)] for sx in (801.5, 812)])
    commit(bm, low, "white", bevel=.8, angle=40)
    hoof("Front_%s_Hoof" % side, s, 798.5, 838.5, 23, 67, 567.5, 575.5, 8)

    bm = bmesh.new()
    skin(bm, column(s, [(449, 928, 945, 38, 56), (457, 912, 957, 33, 64), (478, 904, 965, 28, 70), (492, 903, 966, 27, 71),
                        (512, 909, 963, 27, 70.5), (528, 921, 962, 29, 69), (539, 931, 959, 32, 66)], 9))
    commit(bm, "Hind_%s_Leg" % side, "white", bevel=1.2, angle=24, paint=under)
    bm = bmesh.new()
    skin(bm, column(s, [(516, 942, 963, 38, 60), (527, 936, 971, 31.5, 67), (541, 930, 970.5, 31, 67.5), (562, 925, 967, 30.5, 68), (572, 925, 965, 30.5, 68), (581, 929, 962, 34, 64)], 7))
    commit(bm, "Hind_%s_Lower_Leg" % side, "white", bevel=1.0, angle=30)
    hoof("Hind_%s_Hoof" % side, s, 924.5, 965.5, 27.5, 71, 566, 575.5, 8)

# ---------------------------------------------------------------- horse head: sections from the muzzle to the nape
HEAD = [
    [(0, 710, 366), (16, 711, 366.5), (25, 713, 371), (27.5, 714, 381), (26, 715, 389), (17, 715.5, 393.5), (0, 715, 394)],
    [(0, 720, 354.5), (17, 721, 356), (27, 722, 366), (32, 724, 380), (32, 725, 388), (22, 725, 394), (0, 725, 395)],
    [(0, 738, 337.5), (16.5, 739, 339), (24.5, 742, 351), (31.5, 743, 371), (34, 745, 383), (25, 746, 389), (0, 746, 390)],
    [(0, 751, 317), (14, 752, 317.5), (21.5, 754, 322), (30.5, 754, 361), (37, 757, 380), (28, 762, 393), (0, 764, 395)],
    [(0, 785, 297), (27, 787, 299), (50, 796, 311), (56, 796, 361), (52, 795, 380), (34, 795, 395), (0, 795, 396.5)],
    [(0, 815, 291), (27, 816, 292), (47, 820, 303), (54, 826, 340), (51, 822, 374), (32, 817, 388), (0, 816, 390)],
    [(0, 838, 300), (20, 838, 302), (34, 841, 312), (38, 843, 340), (34, 838, 366), (20, 832, 377), (0, 830, 379)]]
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
EYE_A, EYE_B = 17.4, 16.6
SOCKET = {}
for s in (1, -1):
    i = 2 * s
    j = 3 * s
    ids = {vr[3][i], vr[3][j], vr[4][i], vr[4][j]}
    f = next(f for f in bm.faces if set(f.verts) == ids)
    N = f.normal.normalized()
    U = Vector((0, -1, 0))
    U = (U - N * U.dot(N)).normalized()          # towards the muzzle
    V = (Vector((0, 0, 1)) - N * N.z).normalized()
    c = f.calc_center_median() + U * 0.5 * K + V * 0.5 * K
    rim = list(f.edges)
    bm.faces.remove(f)
    ring = [[bm.verts.new(c + U * a * math.cos(q) * K + V * b * math.sin(q) * K - N * d * K)
             for q in (2 * math.pi * (k + .5) / 16 for k in range(16))] for a, b, d in ((EYE_A + 2.2, EYE_B + 2.0, 0), (EYE_A + .8, EYE_B + .8, 1.0))]
    loop = [bm.edges.new((ring[0][k], ring[0][(k + 1) % 16])) for k in range(16)]
    bmesh.ops.triangle_fill(bm, edges=rim + loop, use_beauty=True)
    for f in [f for f in bm.faces if all(v in ring[0] for v in f.verts)]:
        bm.faces.remove(f)
    for k in range(16):
        bm.faces.new((ring[0][k], ring[0][(k + 1) % 16], ring[1][(k + 1) % 16], ring[1][k]))
    bm.faces.new(ring[1])
    SOCKET[s] = (c - N * 1.0 * K, N, U, V)
commit(bm, "Horse_Head", "white", bevel=1.6, angle=20, paint=under)

# lower jaw: its own piece, so the mouth can open
JAW = [(718.5, 393, 400, 19), (728, 390, 405, 25), (741, 387, 407, 28), (754, 385, 403.5, 28), (768, 384, 396, 28)]
bm = bmesh.new()
skin(bm, [[P(x, sx, sy) for x, sy in ((-w, a), (w, a), (w, a + (b - a) * .45), (w * .62, b), (-w * .62, b), (-w, a + (b - a) * .45))] for sx, a, b, w in JAW])
commit(bm, "Lower_Jaw", "white", bevel=1.2, angle=30, paint=lambda n, c: "mouth" if n.z > .8 else under(n, c))

# ---------------------------------------------------------------- decals laid on the surface
def tree(part):
    tmp = PARTS[part].copy()
    bmesh.ops.triangulate(tmp, faces=tmp.faces[:])
    t = BVHTree.FromBMesh(tmp)
    tmp.free()
    return t


def flat(part, color, points):
    bm = bmesh.new()
    f = bm.faces.new([bm.verts.new(p) for p in points])
    f.normal_update()
    f.material_index = INDEX[color]
    bmesh.ops.triangulate(bm, faces=[f])
    me = bpy.data.meshes.new("tmp")
    bm.to_mesh(me)
    bm.free()
    PARTS.setdefault(part, bmesh.new()).from_mesh(me)
    bpy.data.meshes.remove(me)


HT = tree("Horse_Head")
for s in (1, -1):                      # nostrils, seen from the front and a little from the side
    D = Vector((-s * .62, .78, .05)).normalized()
    side = Vector((s * .78, .62, 0)).normalized()
    c = P(s * 19, 713, 376.5)
    for color, a, b, dx, lift in (("shade", 3.6, 5.6, 0, .3), ("nostril", 2.2, 4.0, .5, .6)):
        pts = []
        for k in range(8):
            q = 2 * math.pi * (k + .5) / 8
            hit, n, _, _ = HT.ray_cast(c + side * (a * math.cos(q) + dx) * K + Vector((0, 0, b * math.sin(q) * K)) - D * 60 * K, D)
            pts.append(hit - D * lift * K)
        if s < 0:
            pts.reverse()
        flat("Nostrils", color, pts)
# mouth line: a thin strip under the lip that climbs to the corner of the smile
for s in (1, -1):
    row = []
    for sx, sy in ((721, 393.6), (725, 392.8), (729, 391.6), (733, 390), (737, 388), (741, 385.8), (745, 383), (748.5, 379.8)):
        hit, n, _, _ = HT.ray_cast(P(s * 90, sx, sy), Vector((-s, 0, 0)))
        row.append(hit)
    row = [P(0, 714.8, 394.2), P(s * 17.2, 715.3, 393.8)] + row
    bm = bmesh.new()
    vs = []
    for i, p in enumerate(row):
        w = (.9 if i < len(row) - 1 else .3) * K
        o = Vector((s * (.9 if i else 0), -.7, 0)) * K
        vs.append([bm.verts.new(p + o + Vector((0, 0, w))), bm.verts.new(p + o - Vector((0, 0, w))), bm.verts.new(p - o * 5)])
    for a, b in zip(vs, vs[1:]):
        for k in range(3):
            bm.faces.new((a[k], a[(k + 1) % 3], b[(k + 1) % 3], b[k]))
    bm.faces.new(vs[0]), bm.faces.new(vs[-1])
    commit(bm, "Horse_Head", "nostril")

# ---------------------------------------------------------------- eyes
def disc(part, color, o, U, V, N, cu, cv, ru, rv, lift, seg=20):
    bm = bmesh.new()
    vs = [bm.verts.new(o + U * (cu + ru * math.cos(a)) * K + V * (cv + rv * math.sin(a)) * K + N * lift * K)
          for a in (2 * math.pi * k / seg for k in range(seg))]
    f = bm.faces.new(vs)
    f.normal_update()
    if f.normal.dot(N) < 0:
        f.normal_flip()
    f.material_index = INDEX[color]
    bmesh.ops.triangulate(bm, faces=[f])
    me = bpy.data.meshes.new("tmp")
    bm.to_mesh(me)
    bm.free()
    PARTS.setdefault(part, bmesh.new()).from_mesh(me)
    bpy.data.meshes.remove(me)


for s, side in ((1, "Left"), (-1, "Right")):
    c, N, U, V = SOCKET[s]
    a, b = EYE_A, EYE_B
    for color, cu, cv, ru, rv, lift in (
            ("black", 0, 0, 1, 1, .5), ("shine", -.045, -.07, .90, .90, 1.0), ("night", .20, -.04, .79, .94, 1.5),
            ("iris", .20, -.06, .70, .84, 2.0), ("violet_eye", .20, -.42, .56, .43, 2.4), ("night", .20, .08, .66, .68, 2.8), ("black", .20, .06, .42, .46, 3.2),
            ("shine", .42, .40, .22, .26, 3.7), ("shine", .02, -.42, .09, .11, 3.7)):
        disc("%s_Eye" % side, color, c, U, V, N, cu * a, cv * b, ru * a, rv * b, lift)

# ---------------------------------------------------------------- ears
for s, side in ((1, "Left"), (-1, "Right")):
    out = [P(s * x, sx, sy) for x, sx, sy in ((29, 804, 296), (28, 803, 281), (48, 810, 254.5), (53, 814, 254.5), (62, 830, 280), (56, 828, 304), (42, 813, 311))]
    N = Vector((s * .65, -.76, 0)).normalized()
    mid = sum(out, Vector()) / len(out)
    out = [p - N * (p - mid).dot(N) for p in out]                   # flat rim
    ring1 = [p + N * 1.5 * K for p in out]
    ring2 = [mid.lerp(p, .70) + N * 1.5 * K for p in out]
    ring3 = [mid.lerp(p, .56) - N * 4.0 * K for p in out]
    back = [mid.lerp(p, .92) - N * 6 * K for p in out]
    back2 = [mid.lerp(p, .6) - N * 11 * K for p in out]
    bm = bmesh.new()
    skin(bm, [back2, back, ring1, ring2, ring3])
    m3, n3 = mid.copy(), N.copy()
    commit(bm, "%s_Ear" % side, "white", bevel=.9, angle=78,
           paint=lambda n, c: "ear" if -4.5 * K < (c - m3).dot(n3) < 1.0 * K and (n.dot(n3) > .15 or n.dot(c - m3) < 0) else None)

# ---------------------------------------------------------------- horn: one spiral groove
A, B = P(0, 771, 305), P(0, 727, 240.5)
T = (B - A).normalized()
S = Vector((1, 0, 0))
W = T.cross(S)
SIDES, TURNS = 10, 5.5
PROFILE = ((0, .80), (.15, .97), (.5, 1.04), (.85, .97))          # one turn: groove, swelling, back to the groove
ROWS = int(TURNS * 4)
bm = bmesh.new()


def horn_point(i, k):
    turn, step = divmod(i, 4)
    t = (turn + PROFILE[step][0] + k / SIDES) / (TURNS + 1.25)      # the rows climb with the angle, so they follow the groove
    q = 2 * math.pi * k / SIDES
    return A + (B - A) * t + (S * math.cos(q) + W * math.sin(q)) * (14.6 * (1 - t) ** .95 + .6) * PROFILE[step][1] * K


grid = {(i, k): bm.verts.new(horn_point(i, k)) for i in range(ROWS + 1) for k in range(SIDES)}
for i in range(ROWS - 3, ROWS + 1):                               # the last turn closes on the start of the next one
    grid[(i + 4, 0)] = bm.verts.new(horn_point(i + 4, 0))
for i in range(ROWS + 1):
    grid[(i, SIDES)] = grid[(i + 4, 0)]
groove = set()
for i in range(ROWS):
    for k in range(SIDES):
        f = bm.faces.new((grid[(i, k)], grid[(i, k + 1)], grid[(i + 1, k + 1)], grid[(i + 1, k)]))
        if i % 4 in (0, 3):
            groove.add(tuple(round(x, 5) for x in f.calc_center_median()))
tip = bm.verts.new(B)
for e in [e for e in bm.edges if len(e.link_faces) == 1]:
    if min((v.co - A).dot(T) for v in e.verts) > (B - A).length * .5:
        bm.faces.new((e.verts[0], e.verts[1], tip))
bmesh.ops.holes_fill(bm, edges=[e for e in bm.edges if len(e.link_faces) == 1], sides=0)
commit(bm, "Unicorn_Horn", "horn", paint=lambda n, c: "horn_line" if tuple(round(x, 5) for x in c) in groove else None)

# ---------------------------------------------------------------- hair: chunky locks swept along a path
def lock(part, color, pts, up=None, thick=9.0, cut=2.6):
    """pts: (X, sx, sy, half width); up: outward normal, one for the whole lock or one per point; None: tail, outside of the curve"""
    C = [P(*p[:3]) for p in pts]
    rings = []
    for i, p in enumerate(pts):
        D = (C[min(i + 1, len(C) - 1)] - C[max(i - 1, 0)]).normalized()
        N = Vector((1, 0, 0)).cross(D) if up is None else Vector(up[i] if isinstance(up, list) else up)
        N = (N - D * N.dot(D)).normalized()
        B = D.cross(N)
        w, t = p[3], thick * (p[4] if len(p) > 4 else 1)
        c = min(cut, t * .4)
        e = min(w * .45, c * 1.5)
        rings.append([C[i] + (B * u + N * v) * K for u, v in (
            (-w + e * .5, -t / 2), (-w, -t / 2 + c * .6), (-w, t / 2 - c), (-w + e, t / 2), (w - e, t / 2), (w, t / 2 - c), (w, -t / 2 + c * .6), (w - e * .5, -t / 2))])
    bm = bmesh.new()
    skin(bm, rings)
    commit(bm, part, color)


FR = "Rainbow_Fringe"
lock(FR, "blue", [(-15, 818, 285, 9), (-16, 796, 277, 11), (-19, 775, 283, 10), (-24, 764, 296, 5)], (-.3, -.1, 1), 9)
lock(FR, "violet", [(-13, 800, 284, 10), (-20, 779, 285, 13), (-30, 762, 296, 13), (-41, 752, 306, 10), (-52, 748, 312, 3, .7)],
     [(-.3, 0, 1), (-.4, -.3, .9), (-.45, -.6, .7), (-.45, -.7, .6), (-.4, -.7, .6)], 10)
lock(FR, "yellow", [(19, 812, 284, 9), (25, 790, 286, 11), (27, 773, 295, 11), (24, 762, 306, 8), (20, 756, 313, 2.5, .7)],
     [(.4, 0, 1), (.5, -.3, .9), (.5, -.6, .7), (.5, -.7, .6), (.5, -.7, .6)], 13)
lock(FR, "red", [(4, 812, 281, 11), (7, 788, 280, 13), (6, 766, 290, 14), (-2, 752, 304, 13), (-13, 743, 313, 10), (-24, 739, 317, 3, .7)],
     [(.05, 0, 1), (.05, -.3, 1), (.05, -.7, .8), (0, -.85, .6), (0, -.9, .5), (0, -.9, .5)], 10)
lock(FR, "red", [(0, 797, 270, 7), (0, 806, 270, 10.5), (0, 822, 274, 11.5), (0, 838, 286, 9)], (0, .3, 1), 9)

lock("Yellow_Hair", "yellow", [(9, 822, 281, 8), (15, 840, 283, 12), (23, 856, 294, 13), (28, 864, 316, 12.5), (31, 864, 338, 10), (34, 868, 355, 4, .7)],
     [(.2, .2, 1), (.3, .6, .8), (.4, .9, .4), (.45, .9, 0), (.45, .9, 0), (.45, .9, 0)], 10)
lock("Red_Hair", "red", [(-14, 830, 284, 8), (-24, 846, 291, 12), (-31, 855, 310, 12.5), (-34, 856, 332, 11), (-39, 861, 355, 4, .7)],
     [(-.4, .3, .9), (-.6, .7, .5), (-.65, .8, .1), (-.65, .8, 0), (-.65, .8, 0)], 10)
lock("Blue_Hair", "blue", [(0, 836, 289, 8), (0, 851, 292, 12), (0, 866, 304, 13), (1, 875, 322, 12.5), (4, 880, 341, 10), (9, 890, 353, 4, .7)],
     [(0, .3, 1), (0, .6, .8), (0, .9, .4), (0, 1, .15), (0, 1, .15), (0, 1, .4)], 16, 3)
lock("Orange_Hair", "orange", [(35, 831, 286, 7), (43, 843, 298, 11), (49, 849, 318, 12), (52, 846, 337, 11.5), (52, 837, 350, 9), (51, 827, 357, 3.5, .7)],
     [(.8, .2, .5), (1, .3, .2), (1, .3, 0), (1, .25, 0), (1, .1, 0), (1, 0, 0)], 11)
lock("Green_Hair", "green", [(33, 850, 306, 6), (39, 861, 325, 12.5), (44, 864, 346, 14), (48, 853, 368, 14), (50, 840, 386, 12), (50, 832, 407, 4, .7)],
     [(.8, .6, .2), (.9, .5, 0), (1, .4, 0), (1, .3, 0), (1, .2, 0), (1, .1, 0)], 11)
lock("Indigo_Hair", "indigo", [(24, 860, 334, 9), (32, 870, 354, 13), (39, 869, 376, 14), (46, 859, 397, 14), (52, 849, 418, 11), (56, 847, 440, 3.5, .7)],
     [(.6, .8, 0), (.7, .7, 0), (.8, .6, .1), (.9, .4, .2), (1, .3, .25), (1, .2, .3)], 11)
lock("Violet_Hair", "violet", [(-3, 862, 336, 9), (-5, 873, 354, 12.5), (-5, 880, 376, 13), (0, 884, 394, 11), (10, 896, 409, 3.5, .7)],
     [(0, 1, .2), (0, 1, .15), (0, 1, .1), (0, 1, .3), (0, .8, .6)], 15, 3)
lock("Violet_Hair", "violet", [(18, 866, 358, 8), (26, 876, 380, 11), (34, 878, 400, 11.5), (42, 872, 420, 9), (47, 870, 438, 3.5, .7)],
     [(.4, .9, 0), (.5, .85, .1), (.6, .8, .3), (.7, .6, .5), (.8, .5, .5)], 10)

# tail: the upper half and the tips are two pieces, so it can bend
TA, TB = "Rainbow_Tail", "Rainbow_Tail_Tips"
for x, k in ((12.5, 0), (-12.5, 1)):          # two locks side by side, the right one a little shorter
    lock(TA, "yellow", [(x * .55, 955, 434, 7), (x * .8, 966, 430, 9.5), (x, 981, 428, 12), (x, 1000, 432, 12.5), (x, 1012, 446, 12.5), (x, 1015, 467, 12.5), (x, 1014.5, 489, 12.5)], None, 19 - k, 3)
    lock(TB, "green", [(x, 1014.5, 484, 10.5, .85), (x, 1014.5, 489.2, 12.4), (x, 1014, 506 - k * 3, 12.4), (x, 1022 - k * 2, 522 - k * 6, 12), (x * 1.05, 1038 - k * 4, 532 - k * 7, 9.5, .8), (x * 1.1, 1058 - k * 7, 528 - k * 8, 3, .4)], None, 19 - k, 3)
    x *= .82
    lock(TA, "blue", [(x * .6, 957, 440, 7), (x, 970, 441, 9), (x, 984, 443, 10.2), (x, 994, 453, 10.2), (x, 996.5, 470, 10.2), (x, 996, 488, 10.2)], None, 21, 3)
    lock(TB, "indigo", [(x, 996, 483, 8.5, .85), (x, 996, 488.2, 10.1), (x, 995, 507 - k * 2, 10.1), (x, 1002, 525 - k * 5, 9.5), (x, 1014 - k * 2, 541 - k * 7, 3, .5)], None, 21, 3)
lock(TA, "violet", [(0, 962, 447, 7), (0, 976, 451, 9), (0, 984, 462, 10), (0, 985.5, 488, 10)], None, 14, 2.5)
lock(TB, "violet", [(0, 985.5, 483, 8, .8), (0, 985.5, 488.2, 9.9), (0, 985, 508, 10), (0, 993, 526, 10), (0, 1008, 541, 9), (0, 1032, 548, 3.5, .7)], None, 14, 2.5)
lock(TA, "orange", [(0, 1010, 430, 8), (0, 1022, 445, 10), (0, 1027, 466, 10), (0, 1028, 486, 9.5)], None, 13, 2.6)
lock(TB, "orange", [(0, 1028, 481, 7.5, .8), (0, 1028, 486.2, 9.4), (0, 1032, 502, 8.5), (0, 1047, 517, 3, .5)], None, 13, 2.6)
lock(TA, "red", [(0, 951, 424, 8), (0, 964, 416, 10.5), (0, 978, 414, 11.5), (0, 996, 415, 11.5), (0, 1013, 423, 11.5), (0, 1026, 441, 11.5), (0, 1032, 462, 10.5), (0, 1044, 483, 3.5, .4)], None, 17, 3)

# ---------------------------------------------------------------- parts become objects
ROOT = bpy.data.objects.new("Rainbow_Unicorn_Root", None)
ROOT.empty_display_size = 0.3
MODEL.objects.link(ROOT)
PARENT = {n: "Horse_Head" for n in ("Lower_Jaw", "Nostrils", "Left_Eye", "Right_Eye", "Left_Ear", "Right_Ear", "Unicorn_Horn", "Rainbow_Fringe")}
PARENT["Rainbow_Tail_Tips"] = "Rainbow_Tail"
for n in ("Red", "Orange", "Yellow", "Green", "Blue", "Indigo", "Violet"):
    PARENT[n + "_Hair"] = "Rainbow_Mane"
for side in ("Left", "Right"):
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
MANE = bpy.data.objects.new("Rainbow_Mane", None)       # the seven colours of the mane hang from here
MANE.empty_display_size = 0.15
MODEL.objects.link(MANE)
MANE.parent = ROOT
for name, o in OBJ.items():
    p = PARENT.get(name)
    o.parent = MANE if p == "Rainbow_Mane" else OBJ[p] if p else ROOT
b = OBJ["Main_Body"]
for name, test in (("Chest", lambda v: v.y < P(0, 800, 0).y), ("Belly", lambda v: v.z < P(0, 0, 500).z)):
    b.vertex_groups.new(name=name).add([v.index for v in b.data.vertices if test(v.co)], 1.0, 'REPLACE')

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
world = bpy.data.worlds.get("Rainbow_Unicorn_World") or bpy.data.worlds.new("Rainbow_Unicorn_World")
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
sun.energy, sun.angle = 1.75, 0.8
KEY = bpy.data.objects.new("Key_Sun", sun)
LIGHTING.objects.link(KEY)
SPAN = 400 * K                                    # 400 reference pixels in every orthographic view
MIDY, MIDZ = (890 - CENTER) * K, (GROUND - 430) * K
CAMS = {"HERO": cam("CAM_HERO", (6.25, -4.0, 2.2), (0.0, 0.18, 1.05), lens=104),
        "FRONT": cam("CAM_FRONT", (0, -12, MIDZ + .84), (0, 0, MIDZ), SPAN),
        "SIDE": cam("CAM_SIDE", (12, MIDY, MIDZ + .84), (0, MIDY, MIDZ), SPAN),
        "BACK": cam("CAM_BACK", (0, 12, MIDZ + .84), (0, 0, MIDZ), SPAN)}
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
    TITLE = "RAINBOW UNICORN"
    ink = ("EF5350", "FF7A3D", "FFA53A", "FFC93F", "A5CB4B", "66BB6A", "4CAF50", "FFFFFF", "42B4F0", "42A5F5", "4A8DF6", "536DFE", "5B5FF0", "8455E0", "AB47BC")
    write(TITLE, 6.72, 1.08, .92, F1, flat(ink[0]), 0, .3, 1.12)
    f = made[-1].data
    for hx in ink[1:]:
        f.materials.append(flat(hx))
    for n in range(len(TITLE)):
        f.body_format[n].material_index = n
    for n, x in (("HERO", 2.22), ("FRONT", 5.61), ("SIDE", 8.72), ("BACK", 11.82)):
        write(n, x, 6.71, .37, F2, flat("3E3F45"))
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
    a[:int(a.shape[0] * .7)] = 0                    # only the title, at the top of the sheet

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
    for view, w, h, cx, cy in (("BACK", 1000, 800, 1182, 430), ("SIDE", 1000, 800, 890, 430), ("FRONT", 1000, 800, 561, 430),
                               ("HERO", 1000, 1000, 246, 412)):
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
