"""Builds the Volcanic Cyclops: huge faceted cyclops, magma cracks, skull necklace, belt, loincloth, wraps and a spiked club.
Faces -Y, +X is the right side of the front view (its left, the hand with the club), 5 units tall.
Places are in pixels of the reference enlarged 3 times: dx from the middle of the FRONT view, sx across the SIDE view, gz down.
Run in an EMPTY scene: it only makes the model and its collections; render_volcanic_cyclops.py makes cameras, lights and images."""
import openvdb
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = BL + r"\_Region2\Volcanic Cyclops", 'Volcanic_Cyclops', 'VC_', 'Volcanic_Cyclops_Rig_Root'
PAL = {
    'skin':  ('86502f', '98603d', 'a76d48', 'b37853'),
    'sand':  ('b27c54', 'bb865d', 'c49067', 'cd9b73'),
    'line':  ('3a1410', '5a2018', '7c3022', '9a4530'),
    'lip':   ('7c3e2a', '944c36', 'a85c42', 'b86c50'),
    'tongue': ('5c1c22', '7c2a30', '96383c', 'aa4a4a'),
    'red':   ('431a19', '552321', '672c28', '783731'),
    'rock':  ('1c1c1e', '2a2a2c', '39393c', '4b4b4f'),
    'ink':   ('0c0a0a', '141010', '1c1716', '262020'),
    'bone':  ('9c8866', 'c4b48e', 'd9cba8', 'e8ddc0'),
    'tusk':  ('a48c66', 'c0a880', 'd6c29c', 'e6d6b6'),
    'wrap':  ('351719', '431d1f', '522527', '612e2f'),
    'belt':  ('38261e', '463027', '543a2f', '624638'),
    'cloth': ('32271f', '3f3128', '4c3c31', '58473a'),
    'coal':  ('2a2624', '35302d', '413b37', '4c4541'),
    'wood':  ('4e3020', '65402a', '7a5036', '8e6244'),
    'cut':   ('6a4428', '8a5c38', 'a2714a', 'b4845a'),
    'metal': ('1f1f22', '2d2d31', '3c3c41', '505056'),
    'amber': ('e0560a', 'f08010', 'ffa820', 'ffc848'),
}
M = {'Volcanic_Brown_Skin': 'skin', 'Light_Sandstone_Skin': 'sand', 'Dark_Reddish_Brown_Detail': 'line lip tongue red', 'Charcoal_Volcanic_Rock': 'rock ink',
     'Beige_Bone': 'bone tusk', 'Dark_Leather_Cloth': 'wrap belt cloth coal', 'Club_Wood': 'wood cut', 'Dark_Volcanic_Metal': 'metal', 'Amber_Eye': 'amber'}
MATERIAL = {k: PRE + n for n, ks in M.items() for k in ks.split()}
MATERIAL = {k: MATERIAL[k] for k in PAL}
GLOW = {'amber': .62}
GRAD = {'magma': (PRE + 'Magma_Orange', ((0, '4a1208'), (.30, '8c1e08'), (.52, 'e0400a'), (.72, 'ff7414'), (1, 'ffb43c')), (.22, .75))}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
exec(open(BL + r"\_Kit\shapes_kit.py", encoding="utf-8").read())
K = 5 / 1528
SIDES = ((1, 'L'), (-1, 'R'))
F, UP = V((0, -1, 0)), V((0, 0, 1))


def P(dx, sx, gz):
    return V((dx * K, (sx - 534) * K, (1570 - gz) * K))


# ================================================================ sculpting: solids melted together, then reduced to large facets
def dist(form, p):
    """form: list of (shape, softness[, 'cut']); shapes in pixels: ('e', centre, radii[, turn]), ('c', a, b, ra, rb), ('b', centre, half sizes, round[, turn])"""
    out = None
    for s, k, *cut in form:
        if s[0] == 'c':
            a, b = np.array(s[1], float), np.array(s[2], float)
            t = np.clip((p - a) @ (b - a) / max(1e-9, (b - a) @ (b - a)), 0, 1)
            d = np.linalg.norm(p - a - t[..., None] * (b - a), axis=-1) - (s[3] + (s[4] - s[3]) * t)
        else:
            q = p - np.array(s[1], float)
            turn = s[3] if s[0] == 'e' and len(s) > 3 else s[4] if s[0] == 'b' and len(s) > 4 else None
            if turn:
                q = q @ np.array(turn.to_matrix() if hasattr(turn, 'to_matrix') else turn)
            r = np.array(s[2], float)
            if s[0] == 'e':
                a = np.linalg.norm(q / r, axis=-1)
                d = np.where(a < 1e-4, -r.min(), a * (a - 1) / np.maximum(np.linalg.norm(q / r ** 2, axis=-1), 1e-6))
            else:
                w = np.abs(q) - r + s[3]
                d = np.linalg.norm(np.maximum(w, 0), axis=-1) + np.minimum(w.max(-1), 0) - s[3]
        k = max(k, 1e-3)
        if out is None:
            out = d
        elif cut:
            d = -d
            out = np.maximum(out, d) + np.maximum(k - np.abs(out - d), 0) ** 2 / (4 * k)
        else:
            out = np.minimum(out, d) - np.maximum(k - np.abs(out - d), 0) ** 2 / (4 * k)
    return out


def rot(ax, deg):
    return Matrix.Rotation(rad(deg), 3, ax)


def carve(form, lo, hi, tris, vox=6., sym=False, planes=(), flat=6., wob=0.):
    """mesh of a form inside a box of pixels. planes: (axis, limit, sign) flat cuts; keeps the creases between muscles"""
    n = [int(math.ceil((h - l) / vox)) + 5 for l, h in zip(lo, hi)]
    o = np.array([l - 2 * vox for l in lo], float)
    if sym:
        h = int(math.ceil(hi[0] / vox)) + 2
        n[0], o[0] = 2 * h + 1, -h * vox
    g = np.stack(np.meshgrid(*[o[i] + np.arange(n[i]) * vox for i in range(3)], indexing='ij'), -1)
    d = dist(form, g)
    if wob:                                                  # soft bumps, so the facets are uneven
        x = np.abs(g[..., 0]) if sym else g[..., 0]
        d = d + wob * np.sin(x * .061 + 1.3) * np.sin(g[..., 1] * .057 + .4) * np.sin(g[..., 2] * .066)
    for ax, lim, s in planes:
        d = np.maximum(d, (g[..., ax] - lim) * s)
    gr = openvdb.FloatGrid(1000.)
    gr.copyFromArray((d / vox).astype(np.float32))
    pts, quads = gr.convertToQuads(0.)
    pts = o + np.asarray(pts, float) * vox
    me = bpy.data.meshes.new('tmp')
    me.from_pydata([tuple(p) for p in pts], [], [tuple(int(i) for i in q) for q in quads])
    ob = bpy.data.objects.new('tmp', me)
    bpy.context.scene.collection.objects.link(ob)
    m = ob.modifiers.new('d', 'DECIMATE')
    m.ratio = min(1, tris / (2 * len(quads)))
    m.use_symmetry, m.symmetry_axis = sym, 'X'
    dg = bpy.context.evaluated_depsgraph_get()
    ev = ob.evaluated_get(dg).to_mesh()
    bm = bmesh.new()
    bm.from_mesh(ev)
    bpy.data.objects.remove(ob, do_unlink=True)
    bpy.data.meshes.remove(me)
    bmesh.ops.dissolve_degenerate(bm, dist=.8, edges=bm.edges[:])
    if flat:
        bmesh.ops.dissolve_limit(bm, angle_limit=rad(flat), verts=bm.verts[:], edges=bm.edges[:])
    bm.verts.index_update()
    v, f = [tuple(q.co) for q in bm.verts], [[q.index for q in x.verts] for x in bm.faces if len(x.verts) > 2]
    bm.free()
    seen = {}                                                # thin slivers may leave the same face twice
    for x in f:
        seen.setdefault(frozenset(x), x)
    return v, [x for s, x in seen.items() if len(s) == len(x)]


def put(part, mesh, col, s=1):
    part.solid([P(x * s, y, min(z, 1570)) for x, y, z in mesh[0]], mesh[1], col)


def pair(*shapes):
    """shapes and their mirror"""
    out = []
    for e in shapes:
        out.append(e)
        s = list(e[0])
        s[1] = (-s[1][0], *s[1][1:])
        if s[0] == 'c':
            s[2] = (-s[2][0], *s[2][1:])
        elif s[-1].__class__ is Matrix:
            m = s[-1].copy()
            for i, j in ((0, 1), (0, 2), (1, 0), (2, 0)):
                m[i][j] = -m[i][j]
            s[-1] = m
        out.append((tuple(s), *e[1:]))
    return out


def flesh(light=.26, bias=0.):
    """volcanic brown, with some planes of light sandstone where the light falls"""
    def f(i, c, n):
        x, y, z = abs(c.x) / K, c.y / K, c.z / K
        patch = sin(x * .043 + 1) * sin(z * .047 + .7) + .6 * sin(y * .05 + z * .02) + R.uniform(-.25, .25)
        if n.z > -.05 and patch > 1.1 - 2.2 * light:             # wide patches, not single facets
            return 'sand', max(0, min(3, int(round(1.1 + n.z + R.uniform(-.45, .45)))))
        return 'skin', max(0, min(3, int(round(1.6 + .9 * n.z + bias + R.uniform(-.5, .5)))))
    return f


SKIN = flesh()
E = lambda *a: ('e', *a)
C = lambda *a: ('c', *a)
B = lambda *a: ('b', *a)

# ================================================================ body
PE = Part('Pelvis', 'Body', P(0, 545, 950), ROOT)
put(PE, carve([(E((0, 545, 945), (214, 184, 105)), 0)] + pair((E((95, 560, 1000), (105, 130, 80)), 20)), (-230, 340, 850), (230, 740, 1090), 260, 8, True), SKIN)
TO = Part('Torso', 'Body', P(0, 545, 900), 'Pelvis')
form = [(E((0, 560, 560), (238, 190, 215)), 0), (E((0, 548, 800), (212, 190, 270)), 34)]
form += pair((E((125, 662, 500), (150, 128, 150), rot('Y', 8)), 46),               # upper back
             (E((158, 640, 680), (98, 112, 150), rot('Y', 10)), 8),                # lats
             (C((50, 660, 700), (46, 690, 880), 50, 40), 16),                       # beside the spine
             (C((66, 575, 325), (250, 622, 442), 80, 92), 40),                      # traps
             (C((60, 452, 474), (236, 492, 506), 66, 70), 30),                      # collar bones
             (C((150, 442, 548), (238, 486, 548), 62, 62), 26),                     # from the chest to the shoulder
             (E((122, 432, 602), (134, 98, 104), rot('Y', -12)), 16),                # chest
             (E((172, 480, 738), (60, 92, 46), rot('Y', 24)), 8),                   # ribs
             (E((164, 492, 822), (52, 88, 50), rot('Y', 14)), 8))
form += [(C((0, 545, 420), (0, 520, 300), 105, 92), 24), (C((0, 768, 380), (0, 746, 900), 36, 34), 14, 'cut')]
TORSO = carve(form, (-330, 320, 210), (330, 830, 930), 1650, 6, True, [(2, 925, 1)], 6, 2.5)
put(TO, TORSO, SKIN)
for s, _ in SIDES:                                           # abdomen: six wide angular plates that grow out of the belly
    for z, y, out in ((750, 364, ((4, 20), (34, 38), (90, 26), (112, -4), (92, -27), (4, -28))), (812, 362, ((4, 30), (88, 30), (106, 4), (92, -28), (4, -31))), (879, 364, ((4, 31), (90, 33), (98, 4), (76, -38), (4, -42)))):
        armor(TO, P(s * 48, y, z), V((s * .20, -1, .05 if z < 800 else 0)), [((a - 48) * s * K, b * K) for a, b in out], 15 * K, 50 * K, SKIN, inset=.24)

# ================================================================ head
HD = Part('Head', 'Head', P(0, 520, 330), 'Torso')
form = [(E((0, 440, 252), (103, 128, 108)), 0), (E((0, 408, 335), (110, 100, 96)), 26), (C((0, 500, 300), (0, 520, 380), 85, 90), 30)]
form += pair((C((14, 338, 214), (66, 356, 206), 21, 24), 10), (E((70, 366, 300), (40, 48, 28), rot('Y', -14)), 8), (C((94, 440, 340), (92, 395, 425), 24, 22), 14))
form += [(E((0, 362, 306), (56, 54, 20)), 8)]
form += [(E((0, 300, 256), (60, 40, 42)), 8, 'cut'), (B((0, 330, 385), (73, 84, 64), 16), 5, 'cut')]
put(HD, carve(form, (-140, 290, 130), (140, 640, 470), 820, 4, True, [(2, 445, 1)], 8, 1.5),
    lambda i, c, n: ('line', R.choice((0, 1))) if abs(c.x) < 76 * K and P(0, 0, 318).z > c.z > P(0, 0, 446).z and c.y > P(0, 326, 0).y and (n.y < -.3 and c.y > P(0, 395, 0).y or n.z < -.35 or abs(n.x) > .5 and n.x * c.x < 0) else SKIN(i, c, n))
JA = Part('Jaw', 'Head', P(0, 455, 372), 'Head')
form = [(C((-62, 346, 432), (62, 346, 432), 33, 33), 0), (B((0, 400, 440), (88, 66, 27), 20), 14), (E((0, 328, 440), (50, 26, 24)), 10)]
form += pair((C((62, 348, 430), (98, 430, 405), 33, 28), 12), (C((98, 430, 405), (97, 462, 370), 28, 22), 12))
form += [(B((0, 395, 396), (66, 50, 18), 8), 4, 'cut')]
put(JA, carve(form, (-140, 295, 330), (140, 510, 480), 460, 4, True, (), 5, .8), SKIN)

EY = Part('Eye', 'Facial_Details', P(0, 340, 254), 'Head')
oval = lambda rx, ry, n=16, p=1.: [(cos(2 * pi * (k + .5) / n) * rx * K, sin(2 * pi * (k + .5) / n) * ry * K) for k in range(n)]
c = P(0, 323, 254)
flatdisc(EY, c, F, oval(56, 39), 4 * K, 18 * K, tone('lip', 0, 2, .9, .8, .2), dome=2 * K)
flatdisc(EY, c, F, oval(48, 32), 7 * K, 4 * K, ('amber', 0), dome=5 * K)
flatdisc(EY, c, F, oval(41, 29), 9.5 * K, 2 * K, lambda i, c, n: ('amber', 2 if c.z < P(0, 0, 256).z else 1), dome=6 * K)
flatdisc(EY, c, F, oval(24, 25, 12), 13.5 * K, 2 * K, ('amber', 3), dome=4 * K)
flatdisc(EY, c, F, [(x * K, y * K) for x, y in ((0, 26), (5.5, 13), (7.5, 0), (5.5, -13), (0, -26), (-5.5, -13), (-7.5, 0), (-5.5, 13))], 18 * K, 3 * K, ('ink', 1), dome=1.5 * K)
BR = Part('Eyebrow', 'Facial_Details', P(0, 330, 215), 'Head')
for s in (1, -1):                                            # thick angular brow: low in the middle
    hull(BR, [P(s * x, y, z) for x, y, z in ((-1, 314, 206), (-1, 303, 218), (-1, 308, 233), (-1, 345, 200), (-1, 345, 230), (30, 303, 208), (32, 308, 226), (30, 322, 192), (56, 311, 203), (62, 318, 221), (54, 326, 188), (76, 334, 212), (80, 345, 236), (72, 350, 194), (76, 375, 214))], tone('skin', 1, 3, 1.9, 1.0, .25), 4)
LP = Part('Upper_Lip', 'Facial_Details', P(0, 330, 318), 'Head')
tube(LP, Curve([P(x, y, z) for x, y, z in ((-79, 356, 372), (-74, 336, 336), (-52, 316, 318), (-24, 309, 316), (0, 307, 321), (24, 309, 316), (52, 316, 318), (74, 336, 336), (79, 356, 372))], F, 3), [(i / 14, 9 * K * q, 8 * K * q) for i, q in enumerate([.4, .8] + [1] * 11 + [.8, .4])], tone('lip', 0, 3, 1.6, 1, .3), 6)
LL = Part('Lower_Lip', 'Facial_Details', P(0, 330, 410), 'Jaw')
tube(LL, Curve([P(x, y, z) for x, y, z in ((-94, 366, 396), (-74, 330, 404), (-40, 312, 409), (0, 307, 407), (40, 312, 409), (74, 330, 404), (94, 366, 396))], F, 3), [(i / 12, 10 * K * q, 10 * K * q) for i, q in enumerate([.4, .8] + [1] * 9 + [.8, .4])], tone('lip', 0, 3, 1.8, 1, .3), 6)
MO = Part('Mouth_Interior', 'Facial_Details', P(0, 405, 370), 'Head')
hull(MO, [P(x, y, z) for x in (-78, 78) for y in (404, 420) for z in (322, 432)], ('ink', 0), 2)
TG = Part('Tongue', 'Facial_Details', P(0, 405, 400), 'Jaw')
hull(TG, [P(x, y, z) for x, y, z in ((-36, 410, 376), (36, 410, 376), (0, 410, 372), (-40, 370, 384), (40, 370, 384), (0, 360, 386), (-26, 344, 396), (26, 344, 396), (0, 338, 398), (-40, 410, 412), (40, 410, 412), (-26, 345, 412), (26, 345, 412))], tone('tongue', 1, 3, 2, .8, .3), 4)
TH = Part('Upper_Teeth', 'Facial_Details', P(0, 330, 325), 'Head')
for x, y, w, l in ((42, 326, 12, 34), (17, 318, 11, 17), (63, 340, 9, 20)):
    for s in (1, -1):
        horn(TH, P(s * x, y, 318), P(s * x, y - 1, 324 + l), w * K, tone('tusk', 1, 3, 2.3, .6, .3))
TL = Part('Lower_Teeth', 'Facial_Details', P(0, 330, 405), 'Jaw')
for x, y, w, l in ((40, 326, 12, 33), (14, 320, 10, 20)):
    for s in (1, -1):
        horn(TL, P(s * x, y, 408), P(s * x, y - 2, 404 - l), w * K, tone('tusk', 1, 3, 2.3, .6, .3))
for s, side in SIDES:
    q = Part('Tusk_' + side, 'Facial_Details', P(s * 66, 335, 408), 'Jaw')
    tube(q, Curve([P(s * x, y, z) for x, y, z in ((60, 340, 412), (74, 322, 398), (92, 318, 364), (98, 334, 312))], F, 5), [(x, r * K, r * K) for x, r in ((0, 15), (.2, 21), (.45, 18), (.72, 11.5), (.9, 6), (1, 1))], tone('tusk', 0, 3, 1.9, .9, .35), 7)
    q = Part('Ear_' + side, 'Facial_Details', P(s * 96, 485, 262), 'Head')
    rim = [(92, 462, 240), (128, 484, 214), (158, 520, 192), (142, 516, 232), (122, 502, 276), (98, 486, 306), (90, 466, 292)]
    hull(q, [P(s * x, y, z) for x, y, z in rim] + [P(s * (x * .86), y + 24, z + 2) for x, y, z in rim if x != 158], SKIN, 5)
    m = [sum(p[i] for p in rim) / 7 for i in range(3)]
    a = [V([m[i] + (p[i] - m[i]) * .72 for i in range(3)]) for p in rim]
    nn = (P(s * 128, 484, 214) - P(s * 98, 486, 306)).cross(P(s * 158, 520, 192) - P(s * 90, 466, 292)).normalized()
    nn = nn if nn.y < 0 else -nn
    hull(q, [P(s * p.x, p.y, p.z) + nn * h * K for p in a for h in (-8, 9)], tone('lip', 0, 2, 1.0, .8, .4), 5)
q = Part('Earring', 'Facial_Details', P(-134, 508, 250), 'Ear_R')
torus(q, P(-138, 506, 246), V((1, .3, .3)), 11 * K, 3.6 * K, ('rock', 2), 8, 4)


def shard(part, a, b, w, d, seed=0):
    """block of volcanic rock: wide at the middle, pointed; w across X, d along Y"""
    q = random.Random(seed)
    a, b = P(*a), P(*b)
    pts = [b]
    for t, k in ((-.12, .75), (.34, 1.), (.68, .66)):
        for j in range(6):
            g = 2 * pi * (j + .5 * (t > .5)) / 6 + q.uniform(-.2, .2)
            r = k * q.uniform(.88, 1.08)
            pts.append(a.lerp(b, t) + V((cos(g) * w * r * K, sin(g) * d * r * K, q.uniform(-7, 7) * K)))
    hull(part, pts, tone('rock', 0, 3, 1.5, 1.2, .5), 6)


CR = Part('Volcanic_Crest', 'Head', P(0, 450, 160), 'Head')
for i, (a, b, w, d) in enumerate((((0, 432, 160), (4, 464, 42), 34, 42), ((0, 362, 172), (0, 356, 96), 24, 22), ((0, 510, 166), (0, 548, 90), 29, 30), ((0, 548, 200), (0, 586, 148), 25, 20),
                                  ((48, 440, 172), (60, 452, 96), 20, 27), ((-48, 440, 172), (-60, 452, 94), 20, 27), ((44, 496, 178), (56, 520, 116), 17, 21), ((-44, 496, 178), (-56, 520, 118), 17, 21))):
    shard(CR, a, b, w * 1.14, d * 1.2, i + 3)

# ================================================================ arms, hands
up_ = carve([(B((298, 628, 528), (106, 126, 112), 84, rot('Y', -16)), 0), (C((325, 640, 600), (362, 645, 770), 92, 80), 10), (E((318, 575, 690), (80, 66, 92), rot('Y', -10)), 8), (E((368, 704, 672), (84, 76, 118), rot('Y', -10)), 8), (E((420, 640, 690), (34, 60, 80)), 6)],
            (160, 460, 380), (480, 810, 890), 430, 6, flat=8, wob=2.5)
fo_ = carve([(C((365, 645, 775), (411, 600, 1015), 79, 74), 0), (E((418, 632, 835), (70, 96, 98), rot('Y', -10)), 10), (E((342, 622, 850), (62, 84, 88), rot('Y', -6)), 10)], (220, 490, 670), (520, 770, 1110), 240, 6, flat=8, wob=2)
def finger(pts, side, w, h):
    """thick finger in straight blocks: points along it, side = across it, w and h = half width and half thickness at each point (pixels)"""
    pts, side = [V(p) for p in pts], V(side).normalized()
    v = []
    for i, p in enumerate(pts):
        a, b = (p - pts[i - 1]).normalized() if i else None, (pts[i + 1] - p).normalized() if i < len(pts) - 1 else None
        d = ((a or b) + (b or a)).normalized()
        o = d.cross(side).normalized() / (max(.6, d.dot(a)) if a else 1)
        for x, y in ((1, .45), (.55, 1), (-.55, 1), (-1, .45), (-1, -.45), (-.55, -1), (.55, -1), (1, -.45)):
            v.append(tuple(p + side * x * w[i] + o * y * h[i]))
    n = len(pts)
    return v, [[i * 8 + k, i * 8 + (k + 1) % 8, i * 8 + 8 + (k + 1) % 8, i * 8 + 8 + k] for i in range(n - 1) for k in range(8)] + [list(range(8)), [n * 8 - 8 + k for k in range(8)]]


op_ = [carve([(B((420, 592, 1078), (62, 90, 72), 34), 0), (C((411, 600, 1000), (414, 596, 1060), 70, 72), 16), (C((400, 530, 1040), (376, 502, 1092), 40, 34), 12)], (270, 430, 930), (520, 720, 1200), 300, 5, flat=8, wob=1.5)]
for i in range(4):
    y, k = 523 + 46 * i, (1, 1.04, 1, .9)[i]
    op_.append(finger([(432, y, 1090), (456, y, 1136), (468, y + 2, 1188 * k ** .2), (436, y, 1230 * k ** .2), (386, y - 5, 1242 * k ** .2), (346, y - 8, 1226 * k ** .2)], (0, 1, 0), [21, 22, 22, 21.5, 20, 13], [26 * k, 29 * k, 27 * k, 26 * k, 23 * k, 12]))
op_.append(finger([(396, 520, 1050), (366, 494, 1096), (336, 484, 1140), (312, 480, 1176)], (.35, 1, .2), [30, 30, 27, 15], [34, 31, 26, 13]))
CA, CB = V((106, 70, 1346)), V((536, 795, 1080))            # club: from the head to the end of the handle, in pixels
ax = (CB - CA).normalized()
nu = V((0, 0, -1))
nu = (nu - ax * nu.dot(ax)).normalized()                     # up, across the handle
no = V((1, 0, 0))
no = (no - ax * no.dot(ax) - nu * no.dot(nu)).normalized()   # outwards
GR = CA + (CB - CA) * .69
wrap_ = lambda t, deg, r: tuple(GR + ax * t + (nu * cos(rad(deg)) + no * sin(rad(deg))) * r)
m = Matrix((no, ax, nu)).transposed()
fi_ = [carve([(B(tuple(GR + nu * 92 + no * 14), (68, 92, 50), 30, m), 0), (C((411, 600, 1000), tuple(GR + nu * 104 + no * 8), 70, 72), 22), (C(wrap_(-70, 0, 104), wrap_(-92, -40, 94), 36, 32), 12)], (270, 410, 930), (550, 750, 1300), 320, 5, flat=8, wob=1.5)]
for i in range(4):
    e, k = -71 + 47 * i, (1, 1.04, 1, .92)[i]
    fi_.append(finger([wrap_(e, g, o * k) for g, o in ((28, 82), (62, 92), (108, 84), (152, 78), (200, 76), (238, 74))], ax, [21, 22, 22, 21.5, 20, 13], [25, 28, 26, 24, 22, 12]))
fi_.append(finger([wrap_(-84, -20, 92), wrap_(-98, -62, 86), wrap_(-100, -100, 80), wrap_(-96, -130, 76)], ax, [29, 29, 26, 15], [30, 28, 24, 12]))
for s, side in SIDES:
    put(Part('UpperArm_' + side, 'Arms', P(s * 285, 625, 510), 'Torso'), up_, SKIN, s)
    put(Part('Forearm_' + side, 'Arms', P(s * 365, 645, 775), 'UpperArm_' + side), fo_, SKIN, s)
    q = Part('Hand_' + side, 'Hands', P(s * 411, 600, 1012), 'Forearm_' + side)
    for me_ in fi_ if s > 0 else op_:
        put(q, me_, flesh(.18), s)

# ================================================================ legs, feet
th_ = carve([(C((132, 575, 985), (166, 580, 1190), 88, 80), 0), (E((178, 530, 1105), (68, 72, 100), rot('Y', -6)), 6), (E((118, 535, 1110), (55, 66, 95)), 6), (E((166, 518, 1215), (62, 46, 44)), 6), (E((150, 608, 1110), (70, 50, 100)), 8)], (40, 430, 860), (290, 730, 1300), 300, 6, flat=8, wob=2)
sh_ = carve([(C((167, 580, 1225), (168, 582, 1450), 78, 74), 0), (E((190, 606, 1284), (60, 66, 62)), 6), (E((136, 604, 1288), (58, 64, 60)), 6)], (50, 470, 1130), (290, 710, 1540), 220, 6, flat=8, wob=1.5)
ft_ = [carve([(E((178, 628, 1512), (74, 64, 70)), 0), (C((170, 585, 1445), (186, 500, 1510), 72, 58), 26), (C((140, 474, 1530), (250, 484, 1536), 46, 36), 16), (B((182, 560, 1545), (66, 100, 34), 22), 16)], (70, 340, 1360), (350, 710, 1590), 340, 5, flat=8, wob=1.5, planes=[(2, 1570, 1)])]
nails = []
for x, tip, k in ((122, 368, 31), (177, 356, 23), (223, 366, 21.5), (265, 386, 20), (303, 412, 18)):
    b = 172 + (x - 172) * .82
    ft_.append(finger([(b, 500, 1570 - k * 1.05), (x, tip + 58, 1570 - k * 1.05), (x, tip + 18, 1570 - k * .86), (x, tip, 1570 - k * .62)], (1, 0, 0), [k * .95, k, k * .97, k * .78], [k * 1.05, k * 1.05, k * .86, k * .55]))
    nails.append((x, tip, k))
for s, side in SIDES:
    put(Part('Thigh_' + side, 'Legs', P(s * 160, 575, 985), 'Pelvis'), th_, SKIN, s)
    put(Part('Shin_' + side, 'Legs', P(s * 167, 575, 1215), 'Thigh_' + side), sh_, SKIN, s)
    q = Part('Foot_' + side, 'Feet', P(s * 170, 590, 1455), 'Shin_' + side)
    for me_ in ft_:
        put(q, me_, flesh(.2), s)
    for x, tip, k in nails:
        hull(q, [P(s * (x + a * k * .52), tip + y, 1570 - k * z) for a in (-1, 1) for y, z in ((3, 1.22), (3, 1.0), (22, 1.76), (22, 1.5))], ('sand', 2), 2)


# ================================================================ skulls, necklace
def skull_mesh():
    f = [(E((0, 8, -30), (100, 98, 84)), 0), (B((0, -44, 42), (56, 46, 46), 16), 14)]
    f += pair((E((62, -46, 32), (30, 36, 15), rot('Y', -8)), 9), (E((42, -66, -40), (38, 24, 12), rot('Y', 14)), 10))
    f += pair((E((41, -100, -1), (35, 62, 31), rot('Y', 12)), 1.5, 'cut')) + [(C((0, -96, 26), (0, -96, 46), 8, 17), 1, 'cut')]
    return carve(f, (-110, -110, -130), (110, 120, 105), 480, 4, True, (), 9)


SK = skull_mesh()


def skull(part, c, face, size, up=UP, teeth=((-36, 26), (-12, 17), (12, 17), (36, 26)), w=11):
    """bone skull: size = half width; the sockets are closed by dark plates inside them"""
    a, b, d = around(c, face, up)
    k = size / 100
    at = lambda x, y, z: V(c) + (a * x - b * z - d * y) * k
    part.solid([at(*p) for p in SK[0]], SK[1], tone('bone', 1, 3, 2.2, .8, .3))
    for s in (1, -1):
        disc(part, at(s * 41, -70, -1), d, 37 * k, 32 * k, ('ink', 0), 4 * k, b, 8)
    disc(part, at(0, -86, 37), d, 20 * k, 26 * k, ('ink', 0), 4 * k, b, 6)
    for x, l in teeth:
        hull(part, [at(x + a * w * q, -74 + b * w * .8 * q, z) for a in (-1, 1) for b in (-1, 1) for z, q in ((74, .95), (84 + l * .55, 1), (84 + l, .4 if l > 20 else .75))], tone('bone', 1, 3, 2.2, .6, .3), 2)


def bone(part, a, b, r):
    a, b = V(a), V(b)
    d = (b - a).normalized()
    s = d.cross(F).normalized()
    tube(part, Curve([a, (a + b) / 2, b], F, 3), [(0, r, r), (.3, r * .72, r * .72), (.7, r * .72, r * .72), (1, r, r)], tone('bone', 1, 3, 2, .8, .3), 6)
    for e in (a, b):
        for q in (1, -1):
            rock(part, e + s * q * r * .85, (r * 1.15,) * 3, tone('bone', 1, 3, 2.2, .8, .3), 12, q + 2)


q = Part('Necklace_Cord', 'Skull_Necklace', P(0, 600, 300), 'Torso')
bvh = BVHTree.FromPolygons([tuple(v) for v in TO.v], TO.f)
def out_of(p, lift):
    """moves a point to the skin of the torso, lifted from it"""
    c, n, i, d = bvh.find_nearest(p)
    n = n if (c - P(0, 545, 600)).dot(n) > 0 else -n
    return c + n * lift * K, n
half = [out_of(P(x, y, z), 11)[0] for x, y, z in ((0, 640, 272), (62, 632, 276), (112, 600, 292), (140, 545, 330), (150, 490, 385), (146, 440, 440), (128, 410, 478), (70, 370, 525), (0, 350, 545))]
loop = half + [V((-p.x, p.y, p.z)) for p in half[-2:0:-1]]
cv = Curve(loop + [loop[0]], UP, 5)
def lifted(p, l):
    e, n = out_of(p, l)
    return e if (p - e).dot(n) < 0 else p


cv = Curve([lifted(cv.at(i / 40)[0], 13) for i in range(41)], UP, 1)
tube(q, cv, [(i / 40, 5.5 * K, 5.5 * K) for i in range(41)], ('belt', 1), 4)
nb = 34
for i in range(nb):
    c, t, *_ = cv.at((i + .5) / nb)
    if P(0, 0, 455).z < c.z:
        drum(q, c, t, (12 if i % 2 else 10.5) * K, cv.len / nb * .84, tone('bone', 0, 1, .55, .7, .35), 6, .25)
for nm, x, z, face, r, tilt in (('Center', 0, 560, (0, -1, -.05), 57, 0), ('L', 122, 498, (.52, -1, .04), 53, -.16), ('R', -122, 498, (-.52, -1, .04), 53, .16)):
    c, n = ray(TO, P(x, 100, z), V((0, 1, 0)))
    d = V(face).normalized()
    c = c + d * 46 * K
    skull(Part('Necklace_Skull_' + nm, 'Skull_Necklace', c + UP * 40 * K, 'Torso'), c, d, r * K, V((tilt, 0, 1)))
BO = Part('Necklace_Bones', 'Skull_Necklace', P(0, 380, 500), 'Torso')
for s in (1, -1):
    for a, b, l in (((66, 512), (84, 578), 16), ((132, 418), (186, 446), 15)):
        e = [ray(TO, P(s * x, 100, z), V((0, 1, 0)))[0] + F * l * K for x, z in (a, b)]
        bone(BO, e[0], e[1], 11 * K)

# ================================================================ belt, loincloth
HC, HR = 543, (232, 200)                                     # centre and radii of the belt


def on(deg, gz, l=0., r=HR):
    """place round the hips: 0 in front, 90 on its left; l = pixels out"""
    return P(sin(rad(deg)) * (r[0] + l), HC - cos(rad(deg)) * (r[1] + l), gz)


BE = Part('Belt', 'Waist_Belt', P(0, HC, 912), 'Pelvis')
N = 20
loft_rows = [(972, -14), (972, 5), (960, 9), (866, 9), (856, 5), (856, -14)]
v = [on(360 * (k + .5) / N, z, l) for z, l in loft_rows for k in range(N)]
f = [[i * N + k, i * N + (k + 1) % N, (i + 1) % 6 * N + (k + 1) % N, (i + 1) % 6 * N + k] for i in range(6) for k in range(N)]
BE.solid(v, f, tone('belt', 0, 3, 1.5, 1.2, .45))
for g in (18, 54, 90, 126, 162, 198, 234, 270, 306, 342):    # seams between the wide segments
    if 30 < g < 330:
        hull(BE, [on(g + o, z, l) for o in (-.8, .8) for z in (868, 960) for l in (4, 11.5)], ('belt', 0), 1)
ST = Part('Belt_Studs', 'Waist_Belt', BE.origin, 'Belt')
for g in (36, 72, 108, 144, 180, 216, 252, 288, 324):
    c, d = on(g, 913, 6), (on(g, 913, 40) - on(g, 913)).normalized()
    a, b, d = around(c, d)
    hull(ST, [c + (a * cos(pi * k / 3) + b * sin(pi * k / 3)) * r * K + d * h * K for k in range(6) for r, h in ((23, -4), (22, 7), (12, 18))] + [c + d * 21 * K], tone('metal', 1, 3, 2.2, .9, .4), 3)
c = P(0, 322, 938)
skull(Part('Belt_Skull', 'Waist_Belt', c, 'Belt'), c, V((0, -1, .02)), 76 * K, teeth=((-38, 34), (-13, 18), (13, 18), (38, 34)), w=13)


def cloth(part, z0, l0, zig, l1, col, th=7):
    """hanging layer with a jagged edge. zig: [(degrees, gz)] of tips and notches by turns; l0, l1 = distance from the hips at the top and at gz 1110"""
    g = []
    for t in (0, .5, 1):
        row = []
        for d, z in zig:
            y = z0 + (z - z0) * t
            q = (y - z0) / (1110 - z0)
            row.append(on(d, y, l0 + (l1 - l0) * min(q, 1.05) ** .8))
        g.append(row)
    sheet(part, g, th * K, col)


def zigzag(tips, dip):
    """tips (degrees, gz) -> tips and the notches between them"""
    out = []
    for (a, z), (b, y) in zip(tips, tips[1:]):
        out += [(a, z), ((a + b) / 2, min(z, y) - dip)]
    return out + [tips[-1]]


mirr = lambda t: [(-a, z) for a, z in t[::-1] if a > 0] + t
back = lambda t: [(180 - a, z) for a, z in t[::-1] if a > 0] + [(180 + a, z) for a, z in t]
GRAY = lambda i, j, s: (('cloth', 'coal', 'cloth')[(j // 2) % 3], max(0, min(3, 1 + (j % 2) + (i == 0) - (s == 2))))
REDC = lambda i, j, s: ('red', max(0, min(3, 1 + (j % 2) + (i == 0) - (s == 2) + (j // 2 % 3 == 0))))
t = mirr([(0, 1286), (13.5, 1232), (28, 1158), (44, 1150), (61, 1128), (78, 1148), (96, 1170)])
cloth(Part('Loincloth_Dark_Front', 'Loincloth', P(0, 345, 975), 'Pelvis'), 958, -8, zigzag(t, 48), 24, GRAY)
t = back([(0, 1275), (13, 1222), (30, 1168), (47, 1146), (64, 1150), (84, 1185)])
cloth(Part('Loincloth_Dark_Back', 'Loincloth', P(0, 741, 975), 'Pelvis'), 958, -8, zigzag(t, 48), 24, GRAY)
t = mirr([(0, 1162), (15, 1108), (29, 1040), (45, 1036), (62, 1026), (79, 1030), (96, 1024)])
cloth(Part('Loincloth_Red_Front', 'Loincloth', P(0, 340, 970), 'Pelvis'), 960, 2, zigzag(t, 28), 33, REDC)
t = back([(0, 1104), (17, 1078), (33, 1046), (49, 1034), (65, 1028), (84, 1024)])
cloth(Part('Loincloth_Red_Back', 'Loincloth', P(0, 746, 970), 'Pelvis'), 960, 2, zigzag(t, 28), 33, REDC)
TR = Part('Loincloth_Trim', 'Loincloth', P(0, HC, 880), 'Pelvis')
n = 44
sheet(TR, [[on(360 * k / n, 885, -6) for k in range(n + 1)], [on(360 * k / n, (858 if k % 2 else 826) + 6 * sin(k * 2.1), 0 if k % 2 else 5) for k in range(n + 1)]], 7 * K, lambda i, j, s: ('red', 1 + j % 2))


# ================================================================ wraps
def wraps(part, a, b, rows, s, seed):
    """wide leather strips round a limb from a to b: (place 0..1, half sizes across X and Y, height, tilt sideways, tilt forwards)"""
    q = random.Random(seed)
    a, b = P(s * a[0], *a[1:]), P(s * b[0], *b[1:])
    d = (b - a).normalized()
    for t, rx, ry, h, ts, tf in rows:
        ax_ = (d + V((s * ts, tf, 0))).normalized()
        m = q.randrange(3)
        band(part, a.lerp(b, t), ax_, ((ry - 24) * K, (rx - 24) * K), h * K, 35 * K, lambda i, c, n: ('wrap', max(0, min(3, int(round(1.4 + .8 * n.z + R.uniform(-.45, .45)))))), 12)


for s, side in SIDES:
    q = Part('Wrist_Wrap_' + side, 'Wrist_Armor', P(s * 390, 622, 915), 'Forearm_' + side)
    wraps(q, (377, 634, 832), (411, 601, 1006), [(.02, 118, 110, 50, .04, -.10), (.32, 114, 108, 46, -.10, .13), (.50, 104, 100, 34, .22, -.16), (.68, 98, 96, 46, .0, .10), (.98, 86, 88, 48, .05, -.04)], s, 2)
    q = Part('Ankle_Wrap_' + side, 'Ankle_Armor', P(s * 167, 581, 1380), 'Shin_' + side)
    wraps(q, (167, 584, 1334), (168, 582, 1428), [(0, 94, 98, 46, .05, .06), (.42, 88, 92, 40, -.10, -.08), (.60, 86, 90, 30, .12, .1), (1, 86, 88, 44, .0, .02)], s, 5)


# ================================================================ magma cracks, cut on the facets of the skin
def crack(name, target, d, lines, halo=6.):
    """lines: lists of (dx, sx, gz, width) in pixels, seen from the direction d; pointed ends"""
    T = PARTS[target]
    q = Part(name, 'Volcanic_Markings', T.origin, target)
    d = V(d).normalized()
    u = V((0, 0, 1)).cross(d).normalized()
    w = u.cross(d)
    w = -w if w.z < 0 else w
    skin_ = BVHTree.FromPolygons([tuple(v) for v in T.v], T.f)
    seen = type('Seen', (), {'v': T.v, 'f': [], 'c': []})    # only what is not behind another muscle
    for f, c in zip(T.f, T.c):
        m = sum((T.v[i] for i in f), V()) / len(f)
        if skin_.ray_cast(m + d * .012, d)[0] is None:
            seen.f.append(f)
            seen.c.append(c)
    for j, ln in enumerate(lines):
        near = [(skin_.find_nearest(P(x, y, z))[0], h) for x, y, z, h in ln]
        pts = [(p.dot(u), p.dot(w), h * K) for p, h in near]
        decal(q, seen, stroke(pts, halo * K), d, u, 'magma', .010 if j == 0 or not name.startswith('Magma_Back') else .005, .10)


for s, side in SIDES:
    D = (s * .40, -.78, .45)
    crack('Magma_Chest_' + side, 'Torso', D, [[(s * 262, 486, 500, 12), (s * 228, 456, 528, 16), (s * 190, 420, 588, 14), (s * 158, 398, 600, 10), (s * 126, 372, 630, 1)]])
    crack('Magma_Trap_' + side, 'Torso', (s * .5, -.45, .75), [[(s * 212, 660, 336, 1), (s * 204, 600, 350, 13), (s * 190, 560, 372, 15), (s * 186, 530, 400, 9), (s * 182, 505, 424, 1)]])
    crack('Magma_Shoulder_' + side, 'UpperArm_' + side, (s * .85, -.45, .35), [
        [(s * 330, 745, 440, 1), (s * 348, 690, 432, 13), (s * 350, 640, 436, 19), (s * 330, 585, 456, 20), (s * 300, 535, 480, 18), (s * 272, 508, 512, 18), (s * 236, 480, 532, 12)],
        [(s * 392, 715, 496, 1), (s * 402, 665, 508, 15), (s * 404, 612, 540, 21), (s * 392, 565, 526, 17), (s * 376, 530, 552, 12), (s * 356, 505, 560, 1)]])
    crack('Magma_Arm_' + side, 'UpperArm_' + side, (s * .85, -.5, .1), [[(s * 440, 735, 622, 1), (s * 436, 690, 640, 15), (s * 432, 640, 662, 18), (s * 414, 590, 690, 16), (s * 376, 545, 686, 13), (s * 352, 520, 694, 9), (s * 322, 506, 716, 1)]])
    crack('Magma_Forearm_' + side, 'Forearm_' + side, (s * .85, -.5, .1), [[(s * 470, 660, 744, 1), (s * 474, 640, 768, 12), (s * 464, 616, 784, 7)]])
BK = (0, 1, .12)
crack('Magma_Back_L', 'Torso', BK, [[(-200, 720, 345, 8), (-184, 760, 396, 16), (-152, 780, 446, 17), (-112, 780, 484, 21), (-108, 780, 540, 20), (-106, 780, 592, 20), (-134, 780, 628, 11), (-156, 780, 662, 1)], [(-106, 780, 590, 17), (-78, 780, 616, 13), (-60, 780, 658, 1)]])
crack('Magma_Back_R', 'Torso', BK, [[(200, 780, 342, 10), (194, 780, 392, 18), (196, 780, 434, 19), (130, 780, 480, 22), (126, 780, 540, 21), (118, 780, 592, 20), (76, 780, 632, 13), (20, 780, 690, 1)], [(118, 780, 590, 17), (138, 780, 612, 11), (152, 780, 638, 1)]])

# ================================================================ club
CW = Part('Club_Wood', 'Weapon_Club', P(*GR), 'Hand_L')
at = lambda t, r=0., g=0.: P(*(CA + (CB - CA) * t + (nu * cos(rad(g)) + no * sin(rad(g))) * r))
L = (CB - CA).length
sec = ((0, 68), (.018, 76), (.16, 77), (.34, 69), (.50, 55), (.66, 49), (.86, 45), (.975, 47), (1, 40))
q = random.Random(4)
nw = 11
v = [at(t, r * q.uniform(.95, 1.05), 360 * (k + q.uniform(-.12, .12)) / nw) for t, r in sec for k in range(nw)]
f = [[i * nw + k, i * nw + (k + 1) % nw, (i + 1) * nw + (k + 1) % nw, (i + 1) * nw + k] for i in range(len(sec) - 1) for k in range(nw)]
stripe_ = [R.choice((0, 1, 1, 2, 2, 3)) for _ in range(nw)]
CW.solid(v, f + [list(range(nw)), [(len(sec) - 1) * nw + k for k in range(nw)]], lambda i, c, n: ('cut', 2) if i >= len(f) else ('wood', max(0, min(3, stripe_[i % nw] + R.choice((-1, 0, 0, 0, 1))))))
dn = (P(*CA) - P(*CB)).normalized()
for r, c in ((56, ('cut', 1)), (51, ('cut', 3)), (35, ('cut', 1)), (31, ('cut', 2)), (16, ('cut', 1)), (12, ('cut', 3))):     # growth rings
    disc(CW, at(0) + dn * (70 - r) * .055 * K, dn, r * K, r * K, c, 2 * K, UP, 12)
for g in (15, 80, 150, 215, 290):                            # splits in the cut end
    a, b, c = at(0, 69, g), at(0, 34, g + 3), at(.03, 74, g)
    w = (at(0, 60, g + 90) - at(0)).normalized()
    hull(CW, [a + w * 6 * K + dn * 4 * K, a - w * 6 * K + dn * 4 * K, b + dn * 4.5 * K, c + w * 4 * K, c - w * 4 * K, at(.02, 50, g)], ('wood', 0), 1)
rad_at = lambda t: float(np.interp(t, [x for x, _ in sec], [y for _, y in sec]))
for t0, t1, g in ((.40, .60, 30), (.42, .56, 100), (.37, .52, 170), (.41, .60, 250), (.37, .50, 320), (.82, .97, 60), (.80, .95, 140), (.84, .98, 300), (.70, .84, 215)):   # grooves along the grain
    m_ = (t0 + t1) / 2
    hull(CW, [at(t0, rad_at(t0) + 1, g), at(t1, rad_at(t1) + 1, g), at(m_, rad_at(m_) + 1.5, g - 5), at(m_, rad_at(m_) + 1.5, g + 5), at(m_, rad_at(m_) - 8, g)], ('wood', 0), 1)
for j, (t, r, w_) in enumerate(((.115, 77, 80), (.315, 71, 76))):
    q = Part('Club_Band_%d' % (j + 1), 'Weapon_Club', at(t), 'Club_Wood')
    rows = [(-.5, -8), (-.5, 9), (-.36, 14), (.36, 14), (.5, 9), (.5, -8)]
    v = [at(t + a * w_ / L, r + b, 360 * (k + .5) / 10) for a, b in rows for k in range(10)]
    q.solid(v, [[i * 10 + k, i * 10 + (k + 1) % 10, (i + 1) % 6 * 10 + (k + 1) % 10, (i + 1) % 6 * 10 + k] for i in range(6) for k in range(10)], tone('metal', 0, 3, 1.4, 1.1, .5))
    q = Part('Club_Spikes_%d' % (j + 1), 'Weapon_Club', at(t), 'Club_Band_%d' % (j + 1))
    for k in range(5):
        g = 72 * k + (8 if j else 20)
        horn(q, at(t, r + 8, g), at(t, r + 84, g), 27 * K, tone('metal', 0, 3, 1.3, 1.3, .3), up=dn)

result = build()


# ================================================================ collections and materials as asked
def arrange():
    top = bpy.data.collections[NAME]
    mod = bpy.data.collections[NAME + '_Model']
    top.name = 'Volcanic_Cyclops_Root'
    for c in list(mod.children):
        mod.children.unlink(c)
    root = bpy.data.objects[ROOT]
    mod.objects.unlink(root)
    top.objects.link(root)
    bpy.data.collections.remove(mod)
    for n in ('Body', 'Head', 'Facial_Details', 'Arms', 'Hands', 'Legs', 'Feet', 'Skull_Necklace', 'Waist_Belt', 'Loincloth', 'Wrist_Armor', 'Ankle_Armor', 'Volcanic_Markings', 'Weapon_Club', 'Materials', 'Cameras', 'Lighting'):
        top.children.link(bpy.data.collections.get(n) or bpy.data.collections.new(n))
    root.location = (0, 0, 0)
    mats = [m for m in bpy.data.materials if m.name.startswith(PRE)]
    first = {}
    for k, m in MATERIAL.items():
        first.setdefault(m, k)
    for i, m in enumerate(mats):                             # one small cube of each material, only to pick them from
        b = next(x for x in m.node_tree.nodes if x.type == 'BSDF_PRINCIPLED')
        b.inputs['Roughness'].default_value = .62 if 'Metal' in m.name else .55 if 'Eye' in m.name else .8
        b.inputs['Metallic'].default_value = .25 if 'Metal' in m.name else 0
        b.inputs['Specular IOR Level'].default_value = .25
        b.inputs['Emission Strength'].default_value = 1.15 if 'Magma' in m.name else .8 if 'Eye' in m.name else 0
        me = bpy.data.meshes.new('Swatch_' + m.name)
        h = .12
        me.from_pydata([(x, y, z) for x in (-h, h) for y in (-h, h) for z in (-h, h)], [], [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)])
        uv = me.uv_layers.new(name='UVMap')
        for poly in me.polygons:
            pts, _ = uv_of((first[m.name], 2) if m.name in first else ('magma', [.75] * 4), 4)
            for li, p in zip(poly.loop_indices, pts):
                uv.data[li].uv = p
        me.materials.append(m)
        o = bpy.data.objects.new('Swatch_' + m.name, me)
        o.location = (-1.6 + i * .36, 4, .12)
        o.hide_render = True
        o.hide_set(False)
        bpy.data.collections['Materials'].objects.link(o)
    lc = bpy.context.view_layer.layer_collection.children['Volcanic_Cyclops_Root'].children['Materials']
    lc.hide_viewport = True
    bpy.context.view_layer.update()


arrange()
