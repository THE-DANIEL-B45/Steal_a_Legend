# Griffin, traced from the reference sheet.
# Units while modelling are pixels of the reference: (X, sx, sy), where X is the distance from the
# centre line, sx goes from beak to tail in the SIDE view and sy goes down. P() converts to metres.
# Running it again rebuilds the model and removes its pivots: run animate_griffin.py afterwards.
import bpy, bmesh, math, os
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree

FOLDER = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\Griffin"
K = 1 / 150.0
GROUND = 594.0
CENTER = 868.0


def P(X, sx, sy):
    return Vector((X * K, (sx - CENTER) * K, (GROUND - sy) * K))


scene = bpy.context.scene

# ---------------------------------------------------------------- clean only what this script made before
old = bpy.data.collections.get("Griffin")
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


COL = collection("Griffin", scene.collection)
MODEL = collection("Griffin_Model", COL)
CAMERAS = collection("Cameras", COL)
LIGHTING = collection("Lighting", COL)

# ---------------------------------------------------------------- one palette, one material
PALETTE = [
    ("wing", "FFFFFF"), ("white", "F5F4EF"), ("ivory", "EEECE5"), ("soft", "E9E5DC"), ("grey", "D6D5D0"),
    ("tan", "AB7A4E"), ("brown", "95613D"), ("chestnut", "795033"), ("deep", "543927"), ("beak", "E8B52F"),
    ("leg", "DDAF36"), ("ochre", "C9952F"), ("mouth", "7A4E22"), ("talon", "563A2C"), ("black", "15130F"),
    ("iris", "5E594E")]
INDEX = {n: i for i, (n, _) in enumerate(PALETTE)}
CELL = 16


def srgb(hx):
    return [int(hx[i:i + 2], 16) / 255 for i in (0, 2, 4)]


def lin(c):
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


img = bpy.data.images.get("Griffin_Palette")
if img:
    bpy.data.images.remove(img)
img = bpy.data.images.new("Griffin_Palette", CELL * 4, CELL * 4)
px = np.ones((CELL * 4, CELL * 4, 4), dtype=np.float32)
for i, (_, hx) in enumerate(PALETTE):
    r, c = divmod(i, 4)
    px[r * CELL:(r + 1) * CELL, c * CELL:(c + 1) * CELL, :3] = srgb(hx)
img.pixels = px.ravel()
img.filepath_raw = os.path.join(FOLDER, "Griffin_Palette.png")
img.file_format = 'PNG'
img.save()

MAT = bpy.data.materials.new("M_Griffin")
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


# ---------------------------------------------------------------- lion body
def body_ring(sx, top, bot, w, n=12, power=0.72):
    out = []
    for i in range(n):
        a = 2 * math.pi * (i + 0.5) / n
        c, s = math.cos(a), math.sin(a)
        c = math.copysign(abs(c) ** power, c)
        s = math.copysign(abs(s) ** power, s)
        out.append(P(w * s, sx, (top + bot) / 2 - (bot - top) / 2 * c))
    return out


BODY = [(772, 446, 482, 28), (780, 428, 499, 42), (797, 405, 513, 51), (822, 396, 521, 54), (862, 401, 522.5, 54),
        (902, 410, 516, 53), (940, 417, 511, 53), (962, 424, 499, 50), (974, 437, 480, 38)]
bm = bmesh.new()
skin(bm, [body_ring(*r) for r in BODY])


def body_paint(n, c):
    if n.z < -0.45 or (n.y < -0.35 and c.z < P(0, 0, 462).z):
        return "tan"


commit(bm, "Main_Lion_Body", "brown", paint=body_paint)

# ---------------------------------------------------------------- front legs
for s, side in ((1, "Left"), (-1, "Right")):
    leg = "Front_%s_Eagle_Leg" % side
    # brown shoulder, ending in a ragged fur edge
    rows = [(451, 818, 832, 44, 57), (460, 807, 843, 36, 66), (477, 800.5, 851, 30, 70), (505, 801, 851.5, 29, 69.5),
            (524, 803.5, 849.5, 29.5, 66.5)]
    bm = bmesh.new()
    vr = skin(bm, column(s, rows, 9), caps=(True, False))
    top = vr[-1]
    low = [P(s * x, sx, 532.5) for sx, x in octagon(804.5, 848.5, 29.5, 65, 8)]
    loop = []
    for k in range(8):
        a, b = low[k], low[(k + 1) % 8]
        teeth = 3 if k % 2 == 0 else 1
        first = bm.verts.new(a + Vector((0, 0, 0)))
        seg = [first]
        for t in range(teeth):
            seg.append(bm.verts.new(a.lerp(b, (t + 0.5) / teeth) - Vector((0, 0, (8 if teeth > 1 else 4) * K))))
            if t < teeth - 1:
                seg.append(bm.verts.new(a.lerp(b, (t + 1) / teeth)))
        loop.append(seg)
    for k in range(8):
        nxt = loop[(k + 1) % 8][0]
        bm.faces.new([top[(k + 1) % 8], top[k]] + loop[k] + [nxt])
    flat = [v for seg in loop for v in seg]
    mid = sum((v.co for v in flat), Vector()) / len(flat)
    inner = [bm.verts.new(mid.lerp(Vector((v.co.x, v.co.y, mid.z)), 0.86) + Vector((0, 0, 3 * K))) for v in flat]
    for k in range(len(flat)):
        bm.faces.new((flat[k], flat[(k + 1) % len(flat)], inner[(k + 1) % len(flat)], inner[k]))
    bm.faces.new(inner)
    commit(bm, leg, "brown", paint=lambda n, c: "chestnut" if n.z < -0.6 else None)
    # yellow shin with two scale grooves
    foot, shin = "Front_%s_Foot" % side, "Front_%s_Shin" % side
    rows = [(516, 813, 835, 37, 55)]          # starts inside the fur, so the knee can bend
    for y0, y1, g in ((530, 547, 0), (547, 559.5, 0.4), (559.5, 577, 0.8)):
        rows += [(y0 + 0.5, 807 - g, 841 + g, 32 - g, 60 + g), (y1 - 0.5, 807 - g, 840.5 + g, 32 - g, 60 + g)]
        if y1 < 570:
            rows.append((y1, 808.3, 839.5, 33.4, 58.6))
    bm = bmesh.new()
    skin(bm, column(s, rows, 6))

    def shin_paint(n, c):
        sy = GROUND - c.z / K
        return "mouth" if min(abs(sy - 547), abs(sy - 559.5)) < 0.45 else None
    commit(bm, shin, "leg", paint=shin_paint)
    # palm, three toes and the back spur
    bm = bmesh.new()
    skin(bm, beam(s, [(799, 573, 594, 46, 16), (812, 569, 594, 46, 18), (838, 573, 594, 45.5, 17), (847, 577, 593, 45.5, 13)], 5))
    commit(bm, foot, "leg")
    for cx, back, front in ((28, 34, 0), (49, 48, -3), (68.5, 60, 0)):
        bm = bmesh.new()
        skin(bm, [[P(s * x, r[0] + front, sy) for x, sy in octagon(r[3] - r[4], r[3] + r[4], r[1], r[2], 4.2)] for r in (
            (822, 571, 594, back, 7), (803, 567, 594, back + (cx - back) * 0.7, 8.3), (792, 570, 594, cx, 8.5), (786, 577, 594, cx, 7.2))])
        commit(bm, foot, "leg")
        bm = bmesh.new()
        skin(bm, [[P(s * x, r[0] + front, sy) for x, sy in octagon(cx - r[3], cx + r[3], r[1], r[2], 2.6)] for r in (
            (790, 577, 594, 5.8), (784, 578, 594, 5.6), (780.5, 583, 594, 4.4), (777.5, 590, 594, 2.2))])
        commit(bm, "%s_Eagle_Talons" % side, "talon")
    bm = bmesh.new()
    skin(bm, beam(s, [(842, 575, 592, 45.5, 6.5), (849, 577, 592.5, 45.5, 5.5), (853, 583, 593, 45.5, 4), (856, 590, 593.5, 45.5, 1.6)], 2.6))
    commit(bm, "%s_Eagle_Talons" % side, "talon")

    # ------------------------------------------------------------ hind legs
    leg = "Hind_%s_Lion_Leg" % side
    rows = [(444, 930, 957, 36, 53), (457, 912, 969, 30, 63), (477, 904, 975, 27, 70), (500, 903, 973, 26, 71),
            (517, 910, 967, 26, 69.5), (533, 926, 977.5, 26.5, 67), (541, 938, 973, 32, 61)]
    shank = [(518, 940, 968, 34, 59), (532, 934, 976.5, 28, 65.5), (543, 941, 978, 27, 66), (566, 943, 975.5, 27, 67),
             (575, 946, 971, 31, 64), (584, 950, 966, 38, 58)]          # ends inside the paw, so the ankle can bend
    bm = bmesh.new()
    skin(bm, column(s, rows, 8))
    commit(bm, leg, "brown", paint=lambda n, c: "chestnut" if n.z < -0.35 else None)
    bm = bmesh.new()
    skin(bm, column(s, shank, 8))
    commit(bm, "Hind_%s_Lion_Shank" % side, "brown", paint=lambda n, c: "chestnut" if n.z < -0.6 else None)
    paw = "Hind_%s_Lion_Paw" % side
    bm = bmesh.new()
    skin(bm, beam(s, [(931, 569, 594, 50, 20), (946, 565, 594, 50, 22), (964, 566, 594, 49, 21.5), (974, 567.5, 592, 48, 20.5)], 5))
    commit(bm, paw, "brown")
    for cx in (35.6, 50, 64.4):
        f = -2 if cx == 50 else 0
        bm = bmesh.new()
        skin(bm, [[P(s * x, r[0] + f, sy) for x, sy in octagon(cx - r[3], cx + r[3], r[1], r[2], 4)] for r in (
            (944, 566, 594, 7), (930, 566, 594, 7.3), (922, 570, 594, 7.3), (917.5, 579, 592, 5.6))])
        commit(bm, paw, "brown")
        bm = bmesh.new()
        skin(bm, [[P(s * x, r[0] + f, sy) for x, sy in octagon(cx - r[3], cx + r[3], r[1], r[2], 1)] for r in (
            (921, 584, 591, 2.6), (916, 585.5, 591.5, 2.3), (913.5, 589.5, 592.5, 0.9))])
        commit(bm, "%s_Lion_Claws" % side, "talon")

# ---------------------------------------------------------------- tail
PATH = [(955, 430, 11, 14), (972, 432, 10.5, 13.5), (985, 444, 9.5, 13), (993.5, 462, 9, 12), (998, 482, 8.8, 11.5),
        (1001.5, 500, 8.6, 11.2), (1008.5, 517, 8.2, 10.6), (1018, 530, 7.6, 9.6)]
rings = []
for i, (sx, sy, r, rx) in enumerate(PATH):
    a, b = PATH[max(i - 1, 0)], PATH[min(i + 1, len(PATH) - 1)]
    t = Vector((b[0] - a[0], b[1] - a[1])).normalized()
    n = Vector((t.y, -t.x))
    rings.append([P(rx * 1.12 * math.cos(q), sx + n.x * r * math.sin(q), sy + n.y * r * math.sin(q))
                  for q in (2 * math.pi * (k + 0.5) / 8 for k in range(8))])


def closed(i, step):
    """a smaller ring past the joint, so a bent link never shows a gap"""
    j = i + step
    c, d = (sum(rings[k], Vector()) / 8 for k in (i, j))
    return [c + (p - c) * 0.72 + (d - c).normalized() * 5 * K for p in rings[i]]


for n, (a, b) in enumerate(((0, 3), (3, 5), (5, 7)), 1):
    bm = bmesh.new()
    skin(bm, ([closed(a, -1)] if a else []) + rings[a:b + 1] + ([closed(b, 1)] if b < 7 else []))
    commit(bm, "Tail_%d" % n, "brown")


# ---------------------------------------------------------------- free feathers: folded blades along a path
def blade(part, color, pts, up, thick=5.0, ridge=2.0, s=1, edge="grey"):
    """pts: (X, sx, sy, half width); the last one is the tip. up: outward normal in (x, y, z)"""
    up = Vector((up[0] * s, up[1], up[2]))
    C = [P(s * p[0], p[1], p[2]) for p in pts]
    top, bot = [], []
    bm = bmesh.new()
    for i, p in enumerate(pts):
        T = (C[min(i + 1, len(C) - 1)] - C[max(i - 1, 0)]).normalized()
        N = (up - T * up.dot(T)).normalized()
        B = T.cross(N)
        w = p[3] * K
        if i == len(pts) - 1:
            a, b = bm.verts.new(C[i] + N * 0.8 * K), bm.verts.new(C[i] - N * 0.8 * K)
            top.append([a]), bot.append([b])
        else:
            top.append([bm.verts.new(C[i] + B * w * u + N * (thick / 2 + (ridge if u == 0 else 0)) * K) for u in (-1, 0, 1)])
            bot.append([bm.verts.new(C[i] + B * w * u - N * thick / 2 * K) for u in (-1, 1)])
    for i in range(len(pts) - 2):
        a, b, c, d = top[i], top[i + 1], bot[i], bot[i + 1]
        bm.faces.new((a[0], a[1], b[1], b[0]))
        bm.faces.new((a[1], a[2], b[2], b[1]))
        bm.faces.new((c[0], d[0], d[1], c[1]))
        bm.faces.new((a[0], b[0], d[0], c[0]))
        bm.faces.new((a[2], c[1], d[1], b[2]))
    a, b, c, d = top[-2], top[-1][0], bot[-2], bot[-1][0]
    bm.faces.new((a[0], a[1], b))
    bm.faces.new((a[1], a[2], b))
    bm.faces.new((c[0], d, c[1]))
    bm.faces.new((a[0], b, d, c[0]))
    bm.faces.new((a[2], c[1], d, b))
    a, c = top[0], bot[0]
    bm.faces.new((a[0], c[0], c[1], a[2], a[1]))
    commit(bm, part, color)


# tail tuft: a faceted core with loose tips
bm = bmesh.new()
core = [(1011, 526, 8, 9.5), (1021, 531, 13.5, 16), (1036, 535, 16, 18.5), (1050, 536, 13, 15), (1064, 532, 6.5, 8)]
skin(bm, [[P(rx * math.cos(q), sx, sy + r * math.sin(q)) for q in (2 * math.pi * k / 8 for k in range(8))] for sx, sy, r, rx in core])
commit(bm, "Tail_Feather_Tuft", "white")
TUFT = "Tail_Feather_Tuft"
blade(TUFT, "white", [(0, 1022, 525, 12), (0, 1043, 527, 16), (0, 1060, 529, 13), (0, 1078, 524, 0)], (0, -.2, 1), 10, 4)
blade(TUFT, "ivory", [(0, 1014, 521, 7), (0, 1026, 516, 10), (0, 1042, 516, 9), (0, 1057, 517, 0)], (0, -.2, 1), 5)
blade(TUFT, "ivory", [(0, 1016, 537, 8), (0, 1028, 547, 11), (0, 1040, 552, 9), (0, 1052, 556, 0)], (0, -.3, -1), 5)
for s in (1, -1):
    blade(TUFT, "white", [(8, 1014, 530, 7), (16, 1028, 536, 10), (17.5, 1046, 541, 10), (8, 1067, 545, 0)], (1, 0, -.2), 5, s=s)
    blade(TUFT, "ivory", [(7, 1014, 523, 6), (13, 1027, 523, 9), (14.5, 1043, 524, 9), (6, 1064, 520, 0)], (.8, 0, .6), 5, s=s)

# ---------------------------------------------------------------- eagle head
HEAD = [
    [(0, 766, 402), (20, 767, 401), (38, 780, 397), (47, 802, 392), (45, 830, 387), (0, 850, 385)],
    [(0, 745, 391), (13, 747, 390), (45, 772, 385), (58, 799, 379), (56, 836, 373), (0, 862, 372)],
    [(0, 741, 366), (11, 742, 366), (55, 786, 365), (61, 806, 360), (59, 840, 352), (0, 865, 350)],
    [(0, 741, 320), (11, 742, 320), (54, 785, 316), (59, 806, 311), (56, 838, 310), (0, 860, 310)],
    [(0, 757, 300), (20, 760, 300), (41, 781, 299), (48, 801, 297), (46, 834, 296), (0, 853, 294)],
    [(0, 781, 284), (17, 783, 285), (32, 793, 287.5), (37, 806, 288), (33, 830, 289), (0, 842, 286)]]
bm = bmesh.new()
rings = [[P(*p) for p in r] + [P(-p[0], p[1], p[2]) for p in reversed(r[1:-1])] for r in HEAD]
vr = skin(bm, rings, caps=(False, False))
for ring, dz in ((vr[0], 0), (vr[-1], 0)):        # fold the caps along the centre line
    n = len(ring)
    for i in range(n // 2):
        a, b, c, d = ring[i], ring[i + 1], ring[-(i + 1) % n], ring[-i % n]
        vs = list(dict.fromkeys((a, b, c, d)))
        if len(vs) > 2:
            bm.faces.new(vs)
bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
# eye sockets: the two diagonal planes of the face
SOCKET = {}
for s in (1, -1):
    ids = {vr[2][1 if s > 0 else -1], vr[2][2 if s > 0 else -2], vr[3][1 if s > 0 else -1], vr[3][2 if s > 0 else -2]}
    f = next(f for f in bm.faces if set(f.verts) == ids)
    N = f.normal.normalized()
    U = Vector((-s, 0, 0))
    U = (U - N * U.dot(N)).normalized()          # towards the beak
    V = (Vector((0, 0, 1)) - N * N.z).normalized()
    c = f.calc_center_median() - U * 4.0 * K
    rim = list(f.edges)
    bm.faces.remove(f)
    ring = [[bm.verts.new(c + U * a * math.cos(q) * K + V * b * math.sin(q) * K - N * d * K)
             for q in (2 * math.pi * (k + .5) / 16 for k in range(16))] for a, b, d in ((24, 21.6, 0), (21.2, 18.9, 1.5))]
    loop = [bm.edges.new((ring[0][k], ring[0][(k + 1) % 16])) for k in range(16)]
    bmesh.ops.triangle_fill(bm, edges=rim + loop, use_beauty=True)
    for f in [f for f in bm.faces if all(v in ring[0] for v in f.verts)]:
        bm.faces.remove(f)
    for k in range(16):
        bm.faces.new((ring[0][k], ring[0][(k + 1) % 16], ring[1][(k + 1) % 16], ring[1][k]))
    bm.faces.new(ring[1])
    SOCKET[s] = (c - N * 1.5 * K, N, U, V)
commit(bm, "Eagle_Head", "white", bevel=1.6, angle=22)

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
    a, b = 19.5, 17.2
    for color, cu, cv, ru, rv, lift in (
            ("black", 0, 0, 1, 1, .6), ("wing", -.035, -.05, .90, .90, 1.2), ("black", .17, -.03, .82, .95, 1.8),
            ("iris", .18, -.34, .60, .56, 2.4), ("black", .18, -.13, .56, .58, 3.0), ("wing", .36, .34, .235, .27, 3.6)):
        disc("%s_Eye" % side, color, c, U, V, N, cu * a, cv * b, ru * a, rv * b, lift)

# ---------------------------------------------------------------- beak
UP = [[(0, 745, 336), (14, 747, 341), (26, 758, 361), (37, 766, 371)],
      [(0, 728, 339.5), (13, 731, 346), (21, 741, 362), (28.5, 750, 374.5)],
      [(0, 714, 349), (10.5, 717, 356), (16.5, 725, 367), (19.5, 734, 378)],
      [(0, 706.5, 364), (7.5, 709, 369), (11, 715, 375), (13, 722, 382.5)],
      [(0, 706, 379), (5, 708.5, 382), (7, 712.5, 385), (7.5, 718, 387.5)],
      [(0, 710.5, 391), (2.4, 711.5, 392), (3, 713.5, 393), (2.6, 717, 393)]]
bm = bmesh.new()
rings = [[P(*p) for p in r] + [P(-p[0], p[1], p[2]) for p in reversed(r[1:])] for r in UP]
vr = skin(bm, rings, caps=(True, False))
tip = bm.verts.new(P(0, 714.5, 397))
for k in range(7):
    bm.faces.new((vr[-1][k], vr[-1][(k + 1) % 7], tip))
commit(bm, "Beak", "beak", paint=lambda n, c: "mouth" if n.z < -0.5 and c.y > P(0, 716, 0).y else None)
bm = bmesh.new()                 # back of the mouth, seen only when the beak opens
skin(bm, [[P(X, sx, y0), P(X, sx, y1), P(X * .97, sx + 4, y1), P(X * .97, sx + 4, y0)] for X, sx, y0, y1 in (
    (-33, 763.5, 372.2, 375), (-12, 740.5, 371, 386), (12, 740.5, 371, 386), (33, 763.5, 372.2, 375))])
commit(bm, "Beak", "mouth")
LOW = [[(34.5, 766, 372), (25, 759, 387), (0, 756, 392)], [(26.5, 750, 375), (19.5, 743, 387), (0, 741, 391)],
       [(17.5, 734, 379), (12, 730, 387.5), (0, 728, 389.5)], [(9, 722, 383.5), (5, 720.5, 387), (0, 719.5, 387.5)]]
bm = bmesh.new()
skin(bm, [[P(*p) for p in r] + [P(-p[0], p[1], p[2]) for p in reversed(r[:-1])] for r in LOW])
commit(bm, "Beak_Lower", "ochre", paint=lambda n, c: "mouth" if n.z > 0.7 else None)
bm = bmesh.new()                 # throat: goes down with the lower beak, so the white chin never shows in the open mouth
skin(bm, [[P(X, sx, y0), P(X, sx, y1), P(X, sx + 4, y1), P(X, sx + 4, y0)] for X, sx, y0, y1 in (
    (-23, 749, 370, 378.5), (-12, 738, 368, 384), (12, 738, 368, 384), (23, 749, 370, 378.5))])
commit(bm, "Beak_Lower", "mouth")
# mouth line and nostrils
for s in (1, -1):
    edge = [P(s * r[3][0], r[3][1], r[3][2]) for r in UP[:4]]
    bm = bmesh.new()
    rows = []
    for i, e in enumerate(edge):
        o = Vector((s * 0.5, -0.45, 0)) * K
        w = (0.75 if i < 3 else 0.35) * K
        rows.append([bm.verts.new(e + o + Vector((0, 0, w))), bm.verts.new(e + o - Vector((0, 0, w))), bm.verts.new(e - o * 5)])
    for a, b in zip(rows, rows[1:]):
        for k in range(3):
            bm.faces.new((a[k], a[(k + 1) % 3], b[(k + 1) % 3], b[k]))
    bm.faces.new(rows[0]), bm.faces.new(rows[-1])
    commit(bm, "Beak", "mouth")
tmp = PARTS["Beak"].copy()
bmesh.ops.triangulate(tmp, faces=tmp.faces[:])
BT = BVHTree.FromBMesh(tmp)
tmp.free()
for s in (1, -1):
    bm = bmesh.new()
    pts = []
    for sx, sy in ((729.5, 349.5), (733, 347), (736.5, 347.5), (737, 351), (733.5, 352.5)):
        hit, n, _, _ = BT.ray_cast(P(s * 80, sx, sy), Vector((-s, 0, 0)))
        pts.append(hit + n * 0.35 * K)
    f = bm.faces.new([bm.verts.new(p) for p in pts])
    f.normal_update()
    if f.normal.x * s < 0:
        f.normal_flip()
    f.material_index = INDEX["mouth"]
    bmesh.ops.triangulate(bm, faces=[f])
    me = bpy.data.meshes.new("tmp")
    bm.to_mesh(me)
    bm.free()
    PARTS["Beak"].from_mesh(me)
    bpy.data.meshes.remove(me)

# ---------------------------------------------------------------- crown, ear and cheek feathers
HF = "Head_Feathers"
blade(HF, "white", [(0, 768, 295, 9), (0, 784, 287, 14.5), (0, 799, 281.5, 14), (0, 815, 271.5, 0)], (0, -.4, 1), 7, 3)


# traced plates: outline in the side view, placed on a leaning plane, cut in layers
def plate(part, color, poly, xfun, lay, thick, s, bevel=1.3):
    bm = bmesh.new()
    skin(bm, [[P(s * (xfun(a, b) - lay - t), a, b) for a, b in poly] for t in (0, thick)])
    commit(bm, part, color, bevel=bevel, angle=50)


EARS = [("white", 2.5, 9, [(790, 300), (800, 288), (818, 279), (836, 270), (848, 264), (852, 265.5), (851, 278), (846, 290), (838, 297),
                         (826, 303), (822, 313), (808, 316), (796, 311)]),
        ("ivory", 3.5, 7, [(815, 303), (835, 297.5), (850, 291), (859, 288), (858, 297), (851, 306), (842, 312), (820, 318)]),
        ("white", 5.5, 7, [(810, 310), (838, 310), (852, 311), (845, 319), (834, 326), (822, 327.5), (810, 322)]),
        ("white", -3.5, 6, [(811, 305), (822, 297.5), (831, 295.5), (829.5, 303), (824, 309), (813, 312)]),
        ("ivory", -3, 6, [(813, 312), (829.5, 309), (829, 314), (821, 320), (814, 319)])]
ear_x = lambda a, b: 47 + (a - 805) * 0.62 + (b - 290) * 0.15
for s in (1, -1):
    blade(HF, "ivory", [(21, 778, 296, 9), (24, 793, 290.5, 11.5), (26, 808, 287, 10.5), (27, 823, 279.5, 0)], (.35, -.35, 1), 7, 2.5, s=s)
    for color, lay, thick, poly in EARS:
        plate(HF, color, poly, ear_x, lay, thick, s)
    for F, T, tip, B in (((806, 350), (819, 341), (68, 834.5, 349), (823, 357)), ((808, 366), (823, 354.5), (72.5, 839, 365), (822, 375)),
                         ((800, 383), (815, 374), (68, 826, 386), (814, 390))):
        bm = bmesh.new()
        f, t, b = P(s * 59, *F), P(s * 60, *T), P(s * 58, *B)
        r = P(s * 66.5, (T[0] + B[0]) / 2 - 3, (T[1] + B[1]) / 2)
        k = P(s * 50, 814, (T[1] + B[1]) / 2)
        f, t, b, r, k, q = (bm.verts.new(v) for v in (f, t, b, r, k, P(s * tip[0], tip[1], tip[2])))
        for tri in ((f, t, r), (t, q, r), (q, b, r), (b, f, r), (f, k, t), (t, k, q), (q, k, b), (b, k, f)):
            bm.faces.new(tri)
        commit(bm, HF, "white")

# ---------------------------------------------------------------- neck: a carrier surface for the feather rows
CARRIER = [  # sy, front, back, half width
    (282, 775, 828, 34), (300, 775, 844, 46), (320, 775, 859, 50), (356, 775, 870, 52), (386, 772, 869, 52), (410, 769, 857, 53),
    (425, 764, 852, 55), (440, 761, 846, 56), (465, 764, 840, 53), (480, 769, 836, 49), (500, 779, 832, 44)]


def neck(theta, sy, off=0.0):
    ys = [r[0] for r in CARRIER]
    f, b, w = (float(np.interp(sy, ys, [r[i] for r in CARRIER])) for i in (1, 2, 3))
    c, s = math.cos(math.radians(theta)), math.sin(math.radians(theta))
    c, s = math.copysign(abs(c) ** 0.86, c), math.copysign(abs(s) ** 0.86, s)
    return P((w + off) * s, (f + b) / 2 - ((b - f) / 2 + off) * c, sy)


bm = bmesh.new()
skin(bm, [[neck(360 * k / 14, sy, 1.5 if sy < 400 else -2 if sy < 420 else -9) for k in range(14)] for sy in (290, 320, 356, 386, 410, 440, 470)])
commit(bm, "Neck", "ivory")


def feather(part, color, theta, hw, y0, y1, lift=8.0, thick=6.0, ridge=2.0, seat=0.0, lean=0.0):
    if abs(theta) > 110 and seat > 2.5:          # the nape feathers stand out more
        lift += 4
    sh = y1 - 0.95 * hw
    rows = [(y0, 0.9, 0.0), (y0 + (sh - y0) * 0.55, 1.0, 0.45), (sh, 1.0, 0.85), (y1, 0.0, 1.0)]
    speed = ((neck(theta + 4, sh) - neck(theta - 4, sh)).length / K) / 8
    d = hw / speed
    top, bot = [], []
    bm = bmesh.new()
    for y, w, t in rows:
        off = seat + lift * t - 1.5
        th = theta + lean * t
        us = (-1, 0, 1) if w else (0,)
        top.append([bm.verts.new(neck(th + d * w * u, y, off + thick * (0.8 if not w else 1) + (ridge if u == 0 and w else 0))) for u in us])
        bot.append([bm.verts.new(neck(th + d * w * u, y, off)) for u in ((-1, 1) if w else (0,))])
    for i in range(2):
        a, b, c, e = top[i], top[i + 1], bot[i], bot[i + 1]
        bm.faces.new((a[0], a[1], b[1], b[0]))
        bm.faces.new((a[1], a[2], b[2], b[1]))
        bm.faces.new((c[0], e[0], e[1], c[1]))
        bm.faces.new((a[0], b[0], e[0], c[0]))
        bm.faces.new((a[2], c[1], e[1], b[2]))
    a, q, c, e = top[2], top[3][0], bot[2], bot[3][0]
    bm.faces.new((a[0], a[1], q))
    bm.faces.new((a[1], a[2], q))
    bm.faces.new((c[0], e, c[1]))
    bm.faces.new((a[0], q, e, c[0]))
    bm.faces.new((a[2], c[1], e, q))
    bm.faces.new((top[0][0], bot[0][0], bot[0][1], top[0][2], top[0][1]))
    lowz = P(0, 0, sh).z

    def paint(n, c):              # the cut edges are a tone darker, so the rows read without shadows
        return "grey" if n.z < -0.25 and c.z < lowz + 3 * K else None
    commit(bm, part, color, paint=paint)


CH, NK = "Chest_Feathers", "Neck_Feathers"
# lower rows first; each upper row sits higher
feather(CH, "white", 0, 21, 440, 499, seat=0)
feather(CH, "white", 0, 22, 420, 475, seat=2)
feather(CH, "white", 0, 22.5, 392, 448, seat=4)
for s in (1, -1):
    feather(CH, "ivory", 34 * s, 14.5, 438, 487, seat=-.6)
    feather(CH, "white", 34 * s, 15, 418, 465, seat=1.4)
    feather(CH, "ivory", 34 * s, 15.5, 390, 441, seat=3.4)
    feather(CH, "white", 68 * s, 14.5, 415, 462, seat=.6)
    feather(CH, "white", 68 * s, 15, 385, 432, seat=2.6)
    feather(NK, "ivory", 101 * s, 14.5, 400, 444, seat=0)
    feather(NK, "white", 101 * s, 15, 375, 420, seat=2)
    feather(NK, "white", 130 * s, 14, 390, 430, seat=.6)
    feather(NK, "ivory", 132 * s, 14, 370, 411, seat=2.6)
    feather(NK, "white", 117 * s, 16, 340, 387, seat=4)
    feather(NK, "ivory", 117 * s, 16, 308, 353, seat=5.4)
    feather(NK, "white", 150 * s, 16, 372, 411, seat=1.4)
    feather(NK, "ivory", 149 * s, 16.5, 342, 389, seat=3.4)
    feather(NK, "white", 149 * s, 16.5, 306, 358, seat=5)
    feather(NK, "white", 150 * s, 16, 284, 318, seat=6)
feather(NK, "white", 180, 17.5, 372, 411, seat=.8)
feather(NK, "white", 180, 17.5, 340, 390, seat=2.8)
feather(NK, "ivory", 180, 17.5, 304, 359, seat=4.4)
feather(NK, "white", 180, 17.5, 284, 321, seat=5.4)

# ---------------------------------------------------------------- wings: traced plates on a leaning plane
WINGS = [  # group, colour, layer, thickness, outline
    ("", "wing", 0, 13, [(842, 430), (850, 452), (858, 457), (867, 455.5), (868.5, 449), (865, 441), (877, 443), (885, 441), (887, 436),
                         (881, 428.5), (892, 431), (899, 430), (902, 424), (897, 417), (907, 416.5), (912, 412), (914.5, 404), (897, 399),
                         (880, 397.5), (866, 403.5)]),
    ("Secondary", "ivory", 4.5, 9, [(895, 402), (941, 407.5), (936, 416), (929, 422), (912, 420), (890, 414)]),
    ("Secondary", "white", 4.0, 9, [(888, 411), (920, 419), (932, 432), (929, 438), (920, 441), (903, 438), (880, 430)]),
    ("Secondary", "ivory", 4.5, 9, [(876, 424), (900, 437), (912, 452), (908, 457), (899, 457), (885, 451), (870, 441)]),
    ("Secondary", "white", 4.0, 9, [(858, 434), (880, 447), (892, 461), (890, 467), (880, 468), (858, 457.5), (854, 450)]),
    ("Primary", "wing", 6.5, 10, [(920, 408), (992, 411), (986, 420), (976, 429), (955, 433), (918, 432)]),
    ("Primary", "white", 6.0, 10, [(912, 422), (945, 427), (978.5, 437), (970, 446), (960, 451), (944, 449), (912, 441)]),
    ("Primary", "wing", 6.5, 10, [(893, 437), (925, 444), (954, 458.5), (946, 465), (935, 467.5), (915, 464), (890, 455)]),
    ("Primary", "white", 6.0, 10, [(866, 446), (900, 456), (919.5, 470.5), (912, 475), (901, 475.5), (885, 471), (862, 460)])]

WING_SCALE = 1.4                  # 1 = the size in the reference; grows from the shoulder
# the same layers on both faces, because the open wing is seen from both sides: group -> depth, thickness
LAYERS = {"": (0, 20), "Secondary": (3.4, 13.2), "Primary": (6, 8)}
WINGS = [(g, c, LAYERS[g][0] + (0.5 if i % 2 else 0), LAYERS[g][1] - (1 if i % 2 else 0),
          [(848 + (a - 848) * WING_SCALE, 422 + (b - 422) * WING_SCALE) for a, b in poly])
         for i, (g, c, lay, th, poly) in enumerate(WINGS)]


def wing_x(a, b):
    return 64 + (b - 398) * 0.33


for s, side in ((1, "Left"), (-1, "Right")):
    for i, (group, color, lay, thick, poly) in enumerate(WINGS):      # four rays, each with a short and a long feather
        plate("%s_Wing%s" % (side, "_Feathers_%d" % ((i - 1) % 4 + 1) if group else ""), color, poly, wing_x, lay, thick, s,
              bevel=1.5 if group else 2.6)
    # upper arm: hidden between the wing and the body when folded, it comes out of the shoulder when the wing opens
    arm = [(24, 838, 414, 13, 9), (34, 850, 416, 18, 11), (46, 868, 420, 18, 10), (56, 886, 424, 14, 8), (60, 894, 425, 9, 5)]
    d = Vector((36, 56)).normalized()                                 # its direction seen from above: X, sx
    bm = bmesh.new()
    skin(bm, [[P(s * (X - d.y * b * math.sin(q)), sx + d.x * b * math.sin(q), sy - a * math.cos(q))
               for q in (2 * math.pi * (k + .5) / 8 for k in range(8))] for X, sx, sy, a, b in arm])
    commit(bm, side + "_Upper_Arm", "white")
    for X, sx, dx in ((38, 854, 0), (48, 868, 3)):                       # two coverts hang behind the arm
        blade(side + "_Upper_Arm", "ivory", [(X, sx, 424, 10), (X + 2, sx + 5 + dx, 440, 11), (X + 4, sx + 10 + dx, 458, 0)],
              (1, -.5, 0), 7, 2, s=s)

# ---------------------------------------------------------------- parts become objects
ROOT = bpy.data.objects.new("Griffin_Root", None)
ROOT.empty_display_size = 0.3
MODEL.objects.link(ROOT)
PARENT = {"Beak": "Eagle_Head", "Left_Eye": "Eagle_Head", "Right_Eye": "Eagle_Head", "Head_Feathers": "Eagle_Head",
          "Neck_Feathers": "Neck", "Chest_Feathers": "Neck", "Tail_Feather_Tuft": "Tail_3", "Tail_2": "Tail_1", "Tail_3": "Tail_2", "Beak_Lower": "Eagle_Head"}
for side in ("Left", "Right"):
    PARENT[side + "_Wing"] = side + "_Upper_Arm"
    for n in range(1, 5):
        PARENT["%s_Wing_Feathers_%d" % (side, n)] = side + "_Wing"
    PARENT[side + "_Eagle_Talons"] = "Front_%s_Foot" % side
    PARENT["Front_%s_Foot" % side] = "Front_%s_Shin" % side
    PARENT["Front_%s_Shin" % side] = "Front_%s_Eagle_Leg" % side
    PARENT["Hind_%s_Lion_Paw" % side] = "Hind_%s_Lion_Shank" % side
    PARENT["Hind_%s_Lion_Shank" % side] = "Hind_%s_Lion_Leg" % side
    PARENT[side + "_Lion_Claws"] = "Hind_%s_Lion_Paw" % side
OBJ, INFO = {}, {}
for name, bm in PARTS.items():
    uv = bm.loops.layers.uv.new("UVMap")
    for f in bm.faces:
        r, c = divmod(f.material_index, 4)
        mid = f.calc_center_median()
        ax = f.normal.orthogonal().normalized()
        ay = f.normal.cross(ax)
        for l in f.loops:
            d = l.vert.co - mid
            l[uv].uv = ((c + .5) / 4 + max(-.05, min(.05, d.dot(ax) * .15)), (r + .5) / 4 + max(-.05, min(.05, d.dot(ay) * .15)))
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
    o.parent = OBJ[PARENT[name]] if name in PARENT else ROOT
b = OBJ["Main_Lion_Body"]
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
world = bpy.data.worlds.get("Griffin_World") or bpy.data.worlds.new("Griffin_World")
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
CAMS = {"HERO": cam("CAM_HERO", (5.5, -4.75, 2.2), (0.0, 0.22, 1.05), lens=98),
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
    F1, F2 = r"C:\Windows\Fonts\arialbd.ttf", r"C:\Windows\Fonts\arialbd.ttf"
    for hx, hx2, off, dy, z in (("6E3A14", None, .06, .05, 0), ("A2602A", None, .045, 0, .1), ("7A4218", None, .022, 0, .2),
                                ("D58A3C", "F2B566", .0, 0, .3)):
        write("GRIFFIN", 6.72, 1.08 + dy, 1.08, F1, flat(hx, hx2, -1.4, -.8), off, z, 1.16)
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


def sheet(tmp, path, samples=64):
    base = backdrop(2688, 1512)
    for view, w, h, cx, cy in (("BACK", 1000, 800, 1182, 430), ("SIDE", 1000, 800, 890, 430), ("FRONT", 1000, 800, 561, 430),
                               ("HERO", 1000, 1000, 246, 412)):
        p = os.path.join(tmp, "sheet_%s.png" % view)
        shoot(view, p, w, h, samples)
        over(base, faded(pixels(p)), int(cx * 2 - w / 2), int(1512 - cy * 2 - h / 2))
    p = os.path.join(tmp, "sheet_text.png")
    text_layer(p)
    over(base, pixels(p), 0, 0)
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
