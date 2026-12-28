# Celestial Pegasus, traced from the reference sheet.
# Units while modelling are pixels of the 4x crop of the SIDE view: (X, cx, cz), where X is the
# distance from the centre line, cx goes from muzzle to tail and cz goes down. P() converts to metres.
import bpy, bmesh, math
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree

K = 1 / 600.0
GROUND = 1412.0

def P(X, cx, cz):
    return Vector((X * K, (cx - 700) * K, (GROUND - cz) * K))

scene = bpy.context.scene
ROOT = "Celestial_Pegasus_Root"

# ---- clean only what this script made before ----
old = bpy.data.collections.get("Celestial_Pegasus")
if old:
    for o in list(old.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    bpy.data.collections.remove(old)
for coll in (bpy.data.meshes, bpy.data.cameras, bpy.data.lights, bpy.data.materials):
    for d in list(coll):
        if d.users == 0:
            coll.remove(d)
col = bpy.data.collections.new("Celestial_Pegasus")
scene.collection.children.link(col)

# ---- materials ----
def lin(c):
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4

def mat(name, hx, rough=0.65):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    p = m.node_tree.nodes["Principled BSDF"]
    c = [lin(int(hx[i:i + 2], 16) / 255) for i in (0, 2, 4)] + [1.0]
    p.inputs["Base Color"].default_value = c
    p.inputs["Roughness"].default_value = rough
    m.diffuse_color = c
    return m

M = {
    "white": mat("Body_White", "F5F5F5"),
    "shade": mat("Face_Shade", "AEB5C0"),
    "line": mat("Mouth_Line", "7E8794"),
    "mane": mat("Mane_White", "FFFFFF"),
    "ice": mat("Ice_Blue", "B8DDF2"),
    "sky": mat("Sky_Blue", "78BCE8"),
    "deep": mat("Accent_Blue", "7CA4DE"),
    "navy": mat("Eye_Navy", "1F5578", 0.4),
    "eyeblack": mat("Eye_Black", "101317", 0.4),
    "eyewhite": mat("Eye_White", "FFFFFF", 0.4),
    "hoof": mat("Hoof_Black", "17191E", 0.6),
}

# ---- hierarchy ----
def empty(name, parent=None):
    o = bpy.data.objects.new(name, None)
    o.empty_display_size = 0.1
    col.objects.link(o)
    o.parent = parent
    return o

root = empty(ROOT)
G = {n: empty(n, root) for n in (
    "Main_Body", "Horse_Head", "Left_Eye", "Right_Eye", "Left_Ear", "Right_Ear", "Nostrils",
    "Forelock", "Neck_Mane", "Blue_Mane_Details", "Tail", "Front_Left_Leg", "Front_Right_Leg",
    "Hind_Left_Leg", "Hind_Right_Leg", "Black_Hooves", "Left_Wing", "Right_Wing", "Cameras", "Lighting")}
G["Tail_Hair_Sections"] = empty("Tail_Hair_Sections", G["Tail"])
for side in ("Left", "Right"):
    for c in ("White", "Blue"):
        G[side + c] = empty("%s_%s_Feathers" % (side, c), G[side + "_Wing"])

def finish(bm, name, key, parent, bevel=0.0, smooth=False):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    if bevel:
        edges = [e for e in bm.edges if len(e.link_faces) == 2 and e.calc_face_angle(0) > math.radians(38)]
        bmesh.ops.bevel(bm, geom=edges, offset=bevel, offset_type='OFFSET', segments=1,
                        profile=0.5, affect='EDGES', clamp_overlap=True)
        bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=0.0004)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    for p in me.polygons:
        p.use_smooth = smooth
    me.materials.append(M[key] if isinstance(key, str) else M[key[0]])
    o = bpy.data.objects.new(name, me)
    col.objects.link(o)
    o.parent = G[parent]
    return o

def skin(bm, rings, close=True):
    vr = [[bm.verts.new(p) for p in r] for r in rings]
    n = len(vr[0])
    for a, b in zip(vr, vr[1:]):
        for k in range(n):
            bm.faces.new((a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]))
    if close:
        bm.faces.new(vr[0])
        bm.faces.new(vr[-1])
    return vr

# ---------------------------------------------------------------- body + neck (one closed mesh)
def body_ring(top, bot, w, n=12, power=0.76):
    out = []
    for i in range(n):
        a = 2 * math.pi * i / n
        c, s = math.cos(a), math.sin(a)
        c = math.copysign(abs(c) ** power, c)
        s = math.copysign(abs(s) ** power, s)
        cx = (top[0] + bot[0]) / 2 + (top[0] - bot[0]) / 2 * c
        cz = (top[1] + bot[1]) / 2 + (top[1] - bot[1]) / 2 * c
        out.append(P(w * s, cx, cz))
    return out

BODY = [
    ((1093, 850), (1093, 950), 105), ((1070, 785), (1068, 1020), 176), ((1005, 735), (990, 1066), 214),
    ((880, 722), (850, 1088), 224), ((740, 716), (690, 1105), 226), ((655, 690), (560, 1104), 226),
    ((625, 645), (440, 1082), 226), ((618, 600), (350, 1020), 224), ((620, 555), (298, 930), 218),
    ((625, 500), (297, 830), 206), ((625, 430), (312, 715), 182), ((610, 360), (326, 620), 158),
    ((580, 310), (380, 560), 125)]
bm = bmesh.new()
skin(bm, [body_ring(*r) for r in BODY])
body = finish(bm, "Body", "white", "Main_Body")
for gname, test in (("Neck", lambda v: v.z > 1.18), ("Chest", lambda v: v.y < -0.35 and v.z <= 1.18),
                    ("Belly", lambda v: v.z < 0.62)):
    vg = body.vertex_groups.new(name=gname)
    vg.add([v.index for v in body.data.vertices if test(v.co)], 1.0, 'REPLACE')

# ---------------------------------------------------------------- head + muzzle (one closed mesh)
SECT = [(0.44, 0.0), (0.80, 0.16), (1.0, 0.42), (1.0, 0.74), (0.84, 0.93), (0.45, 1.0)]
def head_ring(top, bot, w):
    half = [(u, v) for u, v in SECT]
    pts = half + [(-u, v) for u, v in reversed(half)]
    return [P(u * w, top[0] + (bot[0] - top[0]) * v, top[1] + (bot[1] - top[1]) * v) for u, v in pts]

HEAD = [
    ((46, 502), (60, 606), 108), ((58, 478), (84, 636), 127), ((102, 436), (140, 658), 134),
    ((156, 374), (210, 647), 137), ((222, 300), (276, 620), 143), ((292, 252), (348, 624), 184),
    ((360, 216), (420, 618), 218), ((445, 198), (492, 588), 218), ((535, 196), (545, 545), 200),
    ((605, 238), (595, 485), 156), ((638, 310), (625, 420), 92)]
bm = bmesh.new()
skin(bm, [head_ring(*r) for r in HEAD])
head = finish(bm, "Head", "white", "Horse_Head")
vg = head.vertex_groups.new(name="Muzzle")
vg.add([v.index for v in head.data.vertices if v.co.y < P(0, 180, 0).y], 1.0, 'REPLACE')
hb = bmesh.new()
hb.from_mesh(head.data)
HT = BVHTree.FromBMesh(hb)
hb.free()

# ---------------------------------------------------------------- face decals, wrapped on the head
def decal(name, key, parent, origin, U, V, N, cu, cv, ru, rv, lift, seg=20, rings=3, inner=0.0):
    bm = bmesh.new()
    def pt(r, a):
        q = origin + U * ((cu + ru * r * math.cos(a)) * K) + V * ((cv + rv * r * math.sin(a)) * K)
        hit = HT.ray_cast(q + N * 0.5, -N)[0]
        return (hit if hit else q) + N * lift
    vs = [[bm.verts.new(pt((i + 1) / rings, 2 * math.pi * k / seg)) for k in range(seg)] for i in range(rings)]
    c = bm.verts.new(pt(0, 0))
    for k in range(seg):
        bm.faces.new((c, vs[0][k], vs[0][(k + 1) % seg]))
        for i in range(rings - 1):
            bm.faces.new((vs[i][k], vs[i + 1][k], vs[i + 1][(k + 1) % seg], vs[i][(k + 1) % seg]))
    bm.normal_update()
    if sum((f.normal for f in bm.faces), Vector()).dot(N) < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces[:])
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    for p in me.polygons:
        p.use_smooth = True
    me.materials.append(M[key])
    o = bpy.data.objects.new(name, me)
    col.objects.link(o)
    o.parent = G[parent]

for s, side in ((1, "Left"), (-1, "Right")):   # the animal faces -Y, so its left is +X
    N = Vector((0.74 * s, -0.67, 0.10)).normalized()
    V = (Vector((0, 0, 1)) - N * N.z).normalized()
    U = V.cross(N) * s
    if U.y < 0:
        U = -U
    o0 = P(0, 297, 400)
    hit = HT.ray_cast(o0 + Vector((s * 2, 0, 0)), Vector((-s, 0, 0)))[0]
    e = side + "_Eye"
    f = 1.12
    for nm, key, cx, cz, rx, rz, lift in (
            ("Lid", "eyeblack", 297, 398, 58, 61, .003), ("Sclera", "eyewhite", 293, 406, 56, 57, .006),
            ("Pupil", "eyeblack", 283, 402, 45, 58, .009), ("Iris", "navy", 285, 424, 34, 32, .012),
            ("Pupil_Center", "eyeblack", 283, 406, 31, 32, .015), ("Shine", "eyewhite", 268, 380, 15, 17, .018)):
        decal("%s_%s" % (e, nm), key, e, hit, U, V, N, (cx - 297) * f, 400 - cz, rx * f, rz, lift)
    # nostril
    N2 = Vector((0.40 * s, -0.92, 0.0)).normalized()
    V2 = Vector((0, 0, 1))
    U2 = V2.cross(N2)
    decal(side + "_Nostril", "shade", "Nostrils", P(72 * s, 62, 528), U2, V2, N2, 0, 0, 10, 20, .004, seg=8, rings=2)

mouth = [(-142, 190, 566), (-136, 146, 594), (-122, 96, 610), (-96, 72, 622), (-50, 62, 633), (0, 60, 637),
         (50, 62, 633), (96, 72, 622), (122, 96, 610), (136, 146, 594), (142, 190, 566)]
mouth = [tuple(a[k] + (b[k] - a[k]) * q / 4 for k in range(3)) for a, b in zip(mouth, mouth[1:]) for q in range(4)] + [mouth[-1]]
bm = bmesh.new()
rows = []
for i, m in enumerate(mouth):
    loc, nor, _, _ = HT.find_nearest(P(*m))
    t = 0.7 if i in (0, len(mouth) - 1) else 3.6
    rows.append([bm.verts.new(loc + nor * .008 + Vector((0, 0, q * t * K))) for q in (1, -1)])
for a, b in zip(rows, rows[1:]):
    bm.faces.new((a[0], a[1], b[1], b[0]))
finish(bm, "Mouth", "line", "Horse_Head")

# ---------------------------------------------------------------- ears
def ear(s, side):
    N = Vector((0.60 * s, -0.80, 0.05)).normalized()
    Z = (Vector((0, 0, 1)) - N * N.z).normalized()
    U = Z.cross(N)
    if U.x * s < 0:
        U = -U
    c = P(180 * s, 460, 163)
    out = [(18, 122), (36, 104), (62, 0), (18, -118), (-34, -84), (-68, 2), (-52, 40)]
    def ring(sc, depth, oy=0.0):
        cu = sum(p[0] for p in out) / len(out)
        cv = sum(p[1] for p in out) / len(out)
        return [c + U * ((cu + (p[0] - cu) * sc) * K) + Z * ((cv + (p[1] - cv) * sc + oy) * K) - N * (depth * K) for p in out]
    bm = bmesh.new()
    vr = skin(bm, [ring(0.66, 14), ring(0.70, 0), ring(1.0, 0), ring(1.03, 34), ring(0.74, 72)], close=False)
    bm.faces.new(vr[-1])
    finish(bm, side + "_Ear_Shell", "white", side + "_Ear", bevel=0.006)
    bm = bmesh.new()
    bm.faces.new([bm.verts.new(p) for p in ring(0.70, 11)])
    bm.normal_update()
    o = finish(bm, side + "_Ear_Inner", "ice", side + "_Ear")
    if o.data.polygons[0].normal.dot(N) < 0:
        o.data.flip_normals()
ear(1, "Left")
ear(-1, "Right")

# ---------------------------------------------------------------- hair: chunky bent bands
def band(name, key, parent, pts, thick=36, bevel=0.007):
    """pts: (X, cx, cz, half width, outward normal in (x, y, z) world axes)"""
    C = [P(*p[:3]) for p in pts]
    bm = bmesh.new()
    rings = []
    for i, p in enumerate(pts):
        T = (C[min(i + 1, len(C) - 1)] - C[max(i - 1, 0)]).normalized()
        N = Vector(p[4])
        N = (N - T * N.dot(T)).normalized()
        B = T.cross(N)
        w, t = p[3] * K, thick * K / 2
        if len(p) > 5:
            t *= p[5]
        elif i == len(pts) - 1:
            t *= 0.5
        rings.append([C[i] + B * (w * u) + N * (t * v) for u, v in
                      ((-1, -1), (-1, 0.25), (-0.62, 1), (0.62, 1), (1, 0.25), (1, -1))])
    skin(bm, rings)
    return finish(bm, name, key, parent, bevel=bevel)

UP, BK, LF, RT = (0, 0, 1), (0, 1, 0), (1, 0, 0), (-1, 0, 0)
# forelock
band("Forelock_Blue", "deep", "Forelock", [
    (0, 425, 134, 52, UP), (-50, 338, 146, 64, (-.2, -.1, 1)), (-112, 268, 182, 68, (-.5, -.5, 1)),
    (-162, 222, 238, 56, (-.6, -.8, .7)), (-220, 190, 292, 14, (-.6, -.8, .6))], 52)
band("Forelock_White_1", "mane", "Forelock", [
    (46, 430, 148, 48, UP), (26, 325, 150, 64, (0, -.2, 1)), (-8, 248, 196, 68, (0, -.7, 1)),
    (-50, 200, 256, 56, (0, -.9, .7)), (-98, 156, 306, 18, (0, -.9, .6))], 56)
band("Forelock_White_2", "mane", "Forelock", [
    (98, 445, 186, 46, (.3, 0, 1)), (98, 340, 194, 56, (.4, -.2, 1)), (92, 278, 236, 54, (.4, -.6, 1)),
    (84, 222, 298, 16, (.3, -.8, .7))], 50)
# neck mane
band("Mane_Crest", "ice", "Blue_Mane_Details", [
    (0, 388, 120, 54, UP), (0, 470, 126, 57, UP), (0, 560, 156, 57, (0, .4, 1)), (0, 634, 212, 56, (0, .8, .8))], 52)
band("Mane_Back_Blue", "deep", "Blue_Mane_Details", [
    (0, 616, 206, 50, (0, .8, .8)), (0, 662, 258, 57, (0, .9, .5)), (4, 696, 330, 57, (0, 1, .3)),
    (12, 722, 396, 46, (0, 1, .6)), (28, 784, 430, 14, (0, .5, 1))], 58)
band("Mane_White_Side", "mane", "Neck_Mane", [
    (96, 512, 180, 46, (.5, .2, 1)), (156, 560, 236, 62, (1, .4, .5)), (202, 588, 330, 64, (1, .4, .1)),
    (222, 566, 408, 56, (1, .3, 0)), (230, 518, 464, 22, (1, .2, 0))], 48)
band("Mane_Ice_Side", "ice", "Blue_Mane_Details", [
    (62, 590, 206, 58, (.4, .6, .8)), (122, 634, 300, 68, (1, .8, .2)), (174, 646, 410, 64, (1, .6, .1)),
    (194, 598, 510, 66, (1, .3, 0)), (204, 548, 592, 50, (1, .1, 0)), (204, 528, 668, 24, (1, 0, 0))], 48)
band("Mane_Blue_Side", "deep", "Blue_Mane_Details", [
    (48, 668, 330, 52, (.4, 1, .3)), (112, 690, 450, 62, (1, .7, .1)), (160, 662, 570, 64, (1, .5, .1)),
    (194, 616, 660, 58, (1, .2, .2)), (222, 582, 730, 42, (1, 0, .3)), (238, 592, 796, 10, (1, 0, .3))], 50)
band("Mane_Ice_Low", "ice", "Blue_Mane_Details", [
    (-6, 664, 390, 50, (0, 1, .1)), (0, 700, 500, 62, (0, 1, .1)), (26, 712, 600, 60, (.2, 1, .1)),
    (62, 694, 688, 26, (.4, 1, .2))], 48)
band("Mane_Ice_Right", "ice", "Blue_Mane_Details", [
    (-60, 556, 176, 44, (-.4, .4, 1)), (-112, 620, 262, 50, (-.8, .8, .4)), (-142, 648, 356, 48, (-.9, .8, .1)),
    (-154, 658, 450, 22, (-1, .8, 0))], 44)
band("Mane_White_Right", "mane", "Neck_Mane", [
    (-96, 512, 186, 42, (-.5, .2, 1)), (-164, 566, 262, 54, (-1, .4, .4)), (-196, 588, 350, 52, (-1, .4, .1)),
    (-204, 572, 436, 20, (-1, .3, 0))], 44)
# ---------------------------------------------------------------- tail
band("Tail_Ice_Top", "ice", "Tail_Hair_Sections", [
    (0, 1030, 742, 40, UP), (0, 1105, 708, 44, (0, .1, 1)), (0, 1190, 706, 46, (0, .3, 1)), (0, 1264, 752, 46, (0, .8, .8)),
    (0, 1312, 836, 46, (0, 1, .3)), (0, 1326, 912, 40, (0, 1, .3)), (0, 1368, 968, 26, (0, .7, .8))], 40)
band("Tail_Ice_Low", "ice", "Tail_Hair_Sections", [
    (0, 1292, 850, 38, (0, 1, .2)), (0, 1306, 950, 42, (0, 1, .1)), (0, 1312, 1040, 42, (0, 1, .1)),
    (0, 1338, 1086, 36, (0, .8, .6)), (0, 1386, 1108, 20, (0, .5, 1))], 34)
band("Tail_White", "mane", "Tail_Hair_Sections", [
    (0, 1040, 778, 42, UP), (0, 1118, 758, 44, (0, .1, 1)), (0, 1200, 772, 46, (0, .5, 1)), (0, 1258, 840, 46, (0, 1, .5)),
    (0, 1266, 960, 46, (0, 1, 0)), (0, 1256, 1070, 46, (0, 1, 0)), (0, 1300, 1156, 44, (0, .8, .7)),
    (0, 1364, 1172, 40, (0, .2, 1)), (0, 1438, 1148, 18, (0, -.3, 1), .5)], 82)
band("Tail_Sky_Upper", "sky", "Tail_Hair_Sections", [
    (0, 1052, 812, 74, UP), (0, 1122, 804, 88, (0, .4, 1)), (0, 1178, 862, 98, (0, 1, .4)),
    (0, 1182, 985, 100, (0, 1, 0), 1.0)], 76)
band("Tail_Blue_Lower", "deep", "Tail_Hair_Sections", [
    (0, 1182, 985, 100, (0, 1, 0)), (0, 1170, 1078, 98, (0, 1, .1)), (0, 1224, 1174, 88, (0, .8, .6)),
    (0, 1332, 1216, 60, (0, .3, 1), .6)], 76)

# ---------------------------------------------------------------- legs + hooves
def leg_ring(s, cz, y0, y1, x0, x1, tilt=0.0, ch=0.26):
    out = []
    for u, v in ((ch, 0), (1 - ch, 0), (1, ch), (1, 1 - ch), (1 - ch, 1), (ch, 1), (0, 1 - ch), (0, ch)):
        cx = y0 + (y1 - y0) * u
        out.append(P(s * (x0 + (x1 - x0) * v), cx, cz + tilt * (u - 0.5)))
    return out

def leg(name, s, parent, rows, bevel=0.008):
    bm = bmesh.new()
    skin(bm, [leg_ring(s, *r) for r in rows])
    return finish(bm, name, "white" if "Hoof" not in name else "hoof", parent, bevel=bevel)

def plate(name, s, parent, poly, xs):
    """shoulder / thigh: outline traced in the side view, flat outer face with a wide chamfer.
    xs: outer X"""
    mx = sum(q[0] for q in poly) / len(poly)
    mz = sum(q[1] for q in poly) / len(poly)
    top = min(q[1] for q in poly)
    def ring(sc, dx, fixed=None, lean=0):
        r = []
        for cx, cz in poly:
            a, b = mx + (cx - mx) * sc, mz + (cz - mz) * (1 - (1 - sc) * 0.7)
            r.append(P(s * (fixed if fixed is not None else xs + dx - lean * max(0.0, 1 - (b - top) / 130)), a, b))
        return r
    bm = bmesh.new()
    skin(bm, [ring(0.88, 0, 92), ring(1.0, 0, 112), ring(1.0, -52, lean=62), ring(0.94, -16, lean=48), ring(0.80, 0, lean=22)])
    return finish(bm, name, "white", parent)

for s, side in ((1, "Left"), (-1, "Right")):
    g = "Front_%s_Leg" % side
    plate(g + "_Shoulder", s, g, [
        (400, 900), (434, 860), (484, 840), (540, 848), (572, 882), (593, 942), (578, 1050), (566, 1130),
        (546, 1190), (524, 1208), (455, 1208), (440, 1186), (420, 1180), (397, 1110), (386, 1000), (386, 940)],
        266)
    leg(g + "_Lower", s, g, [(1150, 424, 542, 112, 242, 0, .16), (1190, 406, 551, 106, 248, 0, .16),
                             (1332, 394, 553, 97, 254, 26, .16)])
    leg("Front_%s_Hoof" % side, s, "Black_Hooves", [
        (1330, 397, 551, 94, 257, 26, .13), (1386, 363, 549, 86, 262, 8, .13), (1412, 372, 544, 90, 258, 0, .13)])
    bm = bmesh.new()
    skin(bm, [leg_ring(s, 1158, 398, 440, 134, 214, 0, .05), leg_ring(s, 1204, 396, 440, 134, 214, 0, .05)])
    finish(bm, g + "_Knee", "white", g, bevel=0.007)
    g = "Hind_%s_Leg" % side
    plate(g + "_Thigh", s, g, [
        (850, 872), (918, 836), (1000, 830), (1042, 866), (1066, 938), (1060, 1040), (1052, 1104), (1000, 1146),
        (942, 1188), (890, 1156), (850, 1120), (822, 1060), (814, 1000), (815, 938)],
        280)
    leg(g + "_Lower", s, g, [(1085, 925, 1040, 116, 250, 0, .16), (1150, 912, 1088, 104, 262, 0, .16),
                             (1210, 910, 1082, 100, 262, 0, .16), (1328, 893, 1062, 95, 264, 26, .16)])
    leg("Hind_%s_Hoof" % side, s, "Black_Hooves", [
        (1328, 892, 1060, 92, 267, 26, .13), (1386, 865, 1058, 86, 272, 8, .13), (1412, 874, 1052, 90, 268, 0, .13)])

# ---------------------------------------------------------------- wings: feathers traced from the side view
def wing_x(cx, cz):
    x = -223 + 0.571 * cx + 0.078 * cz
    d = math.hypot(cx - 680, cz - 790)
    return x - 62 * max(0.0, 1 - d / 230)

FEATHERS = [  # name, colour, layer (0 = outermost), outline
    ("Arm", "white", 0, [(640, 738), (700, 690), (738, 612), (782, 542), (830, 516), (960, 478), (950, 550), (812, 610),
                         (772, 690), (712, 760), (716, 826), (676, 820)]),
    ("Long", "white", 1, [(800, 560), (930, 500), (1062, 425), (1142, 401), (1156, 406), (1148, 458), (1100, 506),
                          (960, 566), (800, 616)]),
    ("Mid_1", "white", 1, [(770, 640), (820, 612), (952, 610), (946, 652), (908, 682), (838, 692), (740, 752), (716, 756)]),
    ("Mid_2", "white", 1.6, [(730, 730), (800, 692), (893, 712), (882, 744), (850, 762), (770, 758), (716, 776)]),
    ("Mid_3", "white", 1.0, [(706, 752), (770, 755), (820, 786), (806, 816), (726, 822), (704, 810)]),
    ("Ice_1", "ice", 2.2, [(820, 625), (960, 566), (1080, 540), (1136, 537), (1114, 592), (1080, 616), (950, 662), (820, 665)]),
    ("Blue", "deep", 2.6, [(800, 690), (920, 672), (1068, 650), (1079, 662), (1036, 718), (960, 736), (810, 735)]),
    ("Ice_2", "ice", 2.9, [(750, 752), (880, 742), (988, 737), (1001, 752), (950, 802), (880, 802), (760, 785)]),
    ("Ice_3", "ice", 2.4, [(710, 800), (820, 788), (886, 810), (888, 824), (850, 849), (790, 842), (712, 824)]),
]
for s, side in ((1, "Left"), (-1, "Right")):
    n = Vector((s, -0.571, 0.078)).normalized()
    for nm, key, layer, poly in FEATHERS:
        t = 42 if nm != "Arm" else 54
        out = []
        for q in (0, 1):
            off = -(layer * 13 + q * t) * K
            out.append([P(s * wing_x(cx, cz), cx, cz) + n * off for cx, cz in poly])
        bm = bmesh.new()
        skin(bm, out)
        # outline faces are concave: triangulate them so every exporter reads them the same way
        big = [f for f in bm.faces if len(f.verts) > 4]
        for f in big:
            f.normal_update()
        finish(bm, "%s_Wing_%s" % (side, nm), key, side + ("White" if key == "white" else "Blue"), bevel=0.009)

# ---------------------------------------------------------------- triangulate n-gons, UV-free, transforms stay identity
tris = 0
for o in col.objects:
    if o.type == 'MESH':
        bm = bmesh.new()
        bm.from_mesh(o.data)
        ng = [f for f in bm.faces if len(f.verts) > 4]
        bmesh.ops.triangulate(bm, faces=ng, ngon_method='EAR_CLIP')
        bm.to_mesh(o.data)
        bm.free()
        tris += sum(len(p.vertices) - 2 for p in o.data.polygons)

# ---------------------------------------------------------------- studio: shadow floor, lights, cameras
import numpy as np

def link(o, parent):
    col.objects.link(o)
    o.parent = G[parent]
    return o

me = bpy.data.meshes.new("Studio_Floor")
me.from_pydata([(-20, -20, 0), (20, -20, 0), (20, 20, 0), (-20, 20, 0)], [], [(0, 1, 2, 3)])
me.materials.append(mat("Studio_Grey", "DDE1E7", 0.9))
floor = link(bpy.data.objects.new("Studio_Floor", me), "Lighting")
floor.is_shadow_catcher = True

w = bpy.data.worlds.get("Pegasus_World") or bpy.data.worlds.new("Pegasus_World")
scene.world = w
w.use_nodes = True
bg = w.node_tree.nodes["Background"]
bg.inputs["Color"].default_value = (lin(.96), lin(.96), lin(.97), 1)
bg.inputs["Strength"].default_value = 0.46

def aim(o, loc, target):
    o.location = Vector(loc)
    o.rotation_euler = (Vector(target) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()

def cam(name, loc, target, ortho=None, lens=70):
    c = bpy.data.cameras.new(name)
    if ortho:
        c.type, c.ortho_scale = 'ORTHO', ortho
    else:
        c.lens = lens
    o = link(bpy.data.objects.new(name, c), "Cameras")
    aim(o, loc, target)
    return o

sl = bpy.data.lights.new("Key_Sun", 'SUN')
sl.energy, sl.angle = 1.8, 0.8
key = link(bpy.data.objects.new("Key_Sun", sl), "Lighting")

T = Vector((0, 0.12, 1.1))
CAMS = {
    "Hero": cam("Hero_Camera", (4.35, -2.7, 1.8), (0, 0.10, 1.08), lens=66),
    "Front": cam("Front_Camera", (0, -9, 1.75), (0, 0, 1.12), ortho=2.467),
    "Side": cam("Side_Camera", (9, 0.067, 1.75), (0, 0.067, 1.12), ortho=2.467),
    "Back": cam("Back_Camera", (0, 9, 1.75), (0, 0, 1.12), ortho=2.467),
}
scene.camera = CAMS["Hero"]

def light_for(view):
    """the key light follows the viewer, so the four views are lit alike"""
    d = CAMS[view].location - T
    d.z = 0
    d.normalize()
    left = d.cross(Vector((0, 0, 1)))
    aim(key, T + d * 2.0 + left * 1.9 + Vector((0, 0, 5.0)), T)

def shoot(view, path, res=900, samples=48, backdrop=True):
    light_for(view)
    scene.camera = CAMS[view]
    r = scene.render
    r.engine = 'CYCLES'
    scene.cycles.samples = samples
    scene.cycles.use_denoising = True
    r.resolution_x = r.resolution_y = res
    r.resolution_percentage = 100
    r.film_transparent = True
    r.image_settings.file_format = 'PNG'
    r.image_settings.color_mode = 'RGBA'
    scene.view_settings.view_transform = 'Standard'
    r.filepath = path
    bpy.ops.render.render(write_still=True)
    if backdrop:      # neutral light grey behind the transparent render
        im = bpy.data.images.load(path, check_existing=False)
        a = np.array(im.pixels[:], dtype=np.float32).reshape(res, res, 4)
        g = np.array([0.863, 0.878, 0.898], dtype=np.float32)
        a[:, :, :3] = a[:, :, :3] * a[:, :, 3:] + g * (1 - a[:, :, 3:])
        a[:, :, 3] = 1
        im.pixels = a.ravel()
        im.save()
        bpy.data.images.remove(im)

INFO = {"meshes": len([o for o in col.objects if o.type == 'MESH']) - 1, "tris": tris}