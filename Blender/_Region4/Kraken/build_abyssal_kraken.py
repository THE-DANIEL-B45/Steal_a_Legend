"""Builds the Abyssal Kraken: armoured cephalopod head with a pointed hood, two cyan eyes, side fins and eight tentacles with suction cups.
Faces -Y, +X is the right side of the front view (its left), 3.7 units tall, standing on the ground (Z = 0).
Places are in pixels of the reference enlarged 4 times: dx from the middle of the FRONT view, sx across the SIDE view, gz down.
Each tentacle is a chain of rigid pieces, ready to be animated by turning them.
Run in an EMPTY scene: it only makes the model and its collections; render_abyssal_kraken.py makes cameras, lights and images."""
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = BL + r"\_Region4\Kraken", 'Abyssal_Kraken', 'AK_', 'Abyssal_Kraken_Rig_Root'
PAL = {
    'royal': ('3f2362', '503078', '623e8c', '754f9c'),
    'deep':  ('24143c', '321d50', '412763', '513274'),
    'mid':   ('573880', '6c4994', '825ca4', '9672b0'),
    'lav':   ('765690', '8a6aa2', '9e80b4', 'b298c4'),
    'fin':   ('7c5492', '966ca8', 'ae86bc', 'c29ece'),
    'under': ('8464a4', '9a7ab8', 'b092ca', 'c4aada'),
    'plum':  ('120a1e', '1c1030', '281842', '342152'),
    'mark':  ('9684de', 'ab9cec', 'bcb0f6', 'cdc4fc'),
    'cup':   ('6c9cda', '88bcec', 'a2d6f8', 'bce8ff'),
    'cyan':  ('1c86d8', '2cb4f2', '54d4ff', 'a4f2ff'),
    'pupil': ('061428', '0a1e38', '10294a', '18365c'),
}
M = {'Deep_Royal_Purple_Skin': 'royal', 'Dark_Violet_Skin': 'deep', 'Medium_Purple_Facets': 'mid', 'Light_Lavender_Raised': 'lav fin under mark',
     'Dark_Plum_Shadow': 'plum', 'Cyan_Blue_Eye': 'cyan', 'Suction_Cup_Rim': 'cup', 'Dark_Pupil': 'pupil'}
MATERIAL = {k: PRE + n for n, ks in M.items() for k in ks.split()}
MATERIAL = {k: MATERIAL[k] for k in PAL}
GLOW = {'cyan': .72, 'cup': .30, 'mark': .14}
GRAD = {'blue': (PRE + 'Underside_Blue_Glow', ((0, '4a2e74'), (.30, '35379c'), (.60, '2f78d8'), (.82, '4cc0f4'), (1, '96eaff')), (.15, 1.))}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
exec(open(BL + r"\_Kit\shapes_kit.py", encoding="utf-8").read())
K = 5.2 / 1660
GROUND = 1232
SIDES = ((1, 'Left'), (-1, 'Right'))
AXIS = {}


def P(dx, sx, gz):
    return V((dx * K, (sx - 520) * K, (GROUND - gz) * K))


def pick(*names):
    """shade by the light, one of the names at random"""
    fs = [tone(n, 0, 3, m, 1.0, .5) for n, m in names]
    return lambda i, c, n: R.choice(fs)(i, c, n)


# ================================================================ head
BO = Part('Central_Body', 'Central_Body', P(0, 480, 900), ROOT)
HD = Part('Main_Head', 'Main_Head', P(0, 500, 790), 'Central_Body')
N = 16


def ring(gz, w, f, b, p=.86, tilt=0.):
    """level of the head: half width, front and back in sx"""
    out = []
    for k in range(N):
        x, y = sq(2 * pi * (k + .5) / N, p)
        out.append(P(x * w, (f + b) / 2 + y * (b - f) / 2, gz + tilt * y))
    return out


loft(HD, [ring(*r) for r in ((430, 190, 350, 760), (540, 226, 296, 730), (640, 226, 270, 705), (720, 214, 266, 680), (790, 196, 272, 655), (850, 190, 280, 650))], pick(('royal', 1.6), ('deep', 2.2)))
loft(BO, [ring(*r) for r in ((770, 180, 286, 640), (840, 200, 262, 655), (905, 204, 268, 680), (965, 150, 320, 660))], pick(('royal', 1.4), ('deep', 2)), (True, False))
v = ring(965, 150, 320, 660) + ring(990, 95, 370, 610)      # underside, lit by the blue glow
BO.solid(v, [[k, (k + 1) % N, N + (k + 1) % N, N + k] for k in range(N)] + [[N + k for k in range(N)], list(range(N))], lambda i, c, n: ('blue', Same(.45 if i < N else .8)))

MA = Part('Mantle', 'Main_Head', P(0, 640, 600), 'Main_Head')  # big round sack behind
rows = ((196, 60, 60), (236, 170, 170), (320, 262, 255), (440, 292, 288), (575, 272, 262), (680, 205, 185), (738, 120, 95))
rr = [[P(sin(pi * k / 6) * w, 742 + (0 if gz < 600 else (gz - 600) * .12) + cos(pi * k / 6) * d, gz + (14 if (k + j) % 2 and 0 < j < 6 else 0)) for k in range(12)] for j, (gz, w, d) in enumerate(rows)]
loft(MA, rr, lambda i, c, n: ('deep' if c.z < P(0, 0, 500).z else R.choice(('deep', 'royal')), max(0, min(3, int(round(1.8 + 1.1 * n.z + R.uniform(-.6, .6)))))))

# hood: the armoured forehead that ends in a point over the mantle. Rows from the brow to the tip, columns from the ridge to the side
G = [[(0, 262, 585), (72, 272, 562), (150, 300, 540), (214, 370, 520), (240, 478, 545)],
     [(0, 284, 430), (85, 300, 426), (160, 338, 432), (230, 425, 440), (260, 552, 442)],
     [(0, 336, 322), (86, 355, 322), (166, 402, 318), (242, 505, 345), (274, 640, 382)],
     [(0, 455, 212), (84, 470, 218), (164, 520, 240), (246, 612, 275), (281, 716, 352)],
     [(0, 600, 145), (82, 612, 158), (164, 650, 188), (240, 715, 235), (277, 792, 318)],
     [(0, 745, 105), (76, 756, 117), (154, 782, 146), (224, 815, 195), (264, 856, 278)],
     [(0, 900, 74), (66, 902, 88), (134, 905, 120), (194, 908, 166), (232, 905, 246)],
     [(0, 1012, 48), (58, 988, 72), (118, 966, 112), (170, 948, 162), (200, 930, 220)]]
end = [(0, 926, 206), (56, 924, 210), (112, 918, 224), (158, 908, 244), (190, 896, 266)]
full = lambda r: [(-x, y, z) for x, y, z in r[:0:-1]] + list(r)
inner = []
for i, r in enumerate(G):
    c = (0, r[4][1] + 20, r[4][2] + 15)
    inner.append(end if i == 7 else [tuple(c[k] + (p[k] - c[k]) * .80 for k in range(3)) for p in r])
top_, bot = [full(r) for r in G], [full(r) for r in inner]
n8, m9 = len(G), 9
vv = [P(*p) for g in (top_, bot) for r in g for p in r]
o = n8 * m9
ff = [[i * m9 + j, i * m9 + j + 1, (i + 1) * m9 + j + 1, (i + 1) * m9 + j] for i in range(n8 - 1) for j in range(8)]
ntop = len(ff)
ff += [[q + o for q in f] for f in ff]
rim = [j for j in range(m9)] + [i * m9 + 8 for i in range(1, n8)] + [(n8 - 1) * m9 + j for j in range(7, -1, -1)] + [i * m9 for i in range(n8 - 2, 0, -1)]
ff += [[a, b, b + o, a + o] for a, b in zip(rim, rim[1:] + rim[:1])]
PANEL = {}


def hoodcol(i, c, n):
    if i >= ntop:
        return 'deep', R.choice((1, 2)) if n.z > -.2 else 1
    r, j = i // 8, abs(i % 8 - 3.5)                            # j: .5 beside the ridge ... 3.5 at the side
    key = (r, j, c.x > 0)
    PANEL.setdefault((r, j), R.uniform(-.6, .6))               # the two halves match
    b = PANEL[(r, j)]
    if j < 2 and 0 < r < 3:
        return 'lav', max(0, min(3, int(round(1.0 + .9 * n.z + b))))
    if j < 3:
        return ('mid', max(0, min(3, int(round(.9 + 1.1 * n.z + b))))) if (r + int(j)) % 3 else ('royal', max(1, min(3, int(round(2.1 + n.z + b)))))
    return ('mid', 1 if b < .2 else 2) if r in (3, 4) else ('royal', max(0, min(3, int(round(1.6 + n.z + b)))))


HO = Part('Forehead_Hood', 'Main_Head', P(0, 560, 480), 'Main_Head')
HO.solid(vv, ff, hoodcol)


def on_hood(i, j, s=1):
    """place on the hood by row and column (with decimals)"""
    a, b = min(int(i), n8 - 2), min(int(j), 3)
    p = [V(G[a + y][b + x]) for y in (0, 1) for x in (0, 1)]
    q = p[0].lerp(p[1], j - b).lerp(p[2].lerp(p[3], j - b), i - a)
    return P(s * q.x, q.y, q.z)


hood_bvh = BVHTree.FromPolygons([tuple(p) for p in HO.v], HO.f)


def ridge(part, path, h=11, sub=5):
    """raised strip over the hood. path: (row, column, half width in pixels, side)"""
    q = []
    for (a, b, w, s), (a2, b2, w2, s2) in zip(path, path[1:]):
        for k in range(sub):
            t = k / sub
            x = b * s + (b2 * s2 - b * s) * t
            q.append((a + (a2 - a) * t, abs(x), w + (w2 - w) * t, 1 if x >= 0 else -1))
    q.append(path[-1])
    pts = []
    for a, b, w, s in q:
        c, n, *_ = hood_bvh.find_nearest(on_hood(a, b, s))
        n = n if (c - P(0, 700, 600)).dot(n) > 0 else -n
        pts.append((c, n, w))
    vs = []
    for k, (c, n, w) in enumerate(pts):
        n = sum((pts[max(0, min(len(pts) - 1, k + d))][1] for d in (-1, 0, 1)), V()).normalized()
        t = (pts[min(k + 1, len(pts) - 1)][0] - pts[max(k - 1, 0)][0]).normalized()
        e = t.cross(n).normalized()
        g = min(1, .35 + w / 12)
        vs += [c + e * w * K - n * 10 * K, c + e * w * .72 * K + n * h * g * K, c - e * w * .72 * K + n * h * g * K, c - e * w * K - n * 10 * K]
    m = len(pts)
    part.solid(vs, [[i * 4 + j, i * 4 + (j + 1) % 4, i * 4 + 4 + (j + 1) % 4, i * 4 + 4 + j] for i in range(m - 1) for j in range(4)] + [[0, 1, 2, 3], [4 * m - 4 + j for j in range(4)]],
               lambda i, c, n: ('mark', max(0, min(3, int(round(1.6 + n.z + R.uniform(-.3, .3)))))))


for k, (a, arm) in enumerate(((1.04, ((.86, .45, 11), (.45, 1.02, 1.5))), (2.02, ((1.72, .55, 13), (1.42, 1.2, 9), (1.02, 1.92, 1.5))), (3.02, ((2.72, .6, 13), (2.36, 1.3, 10), (1.84, 2.0, 1.5))),
                              (4.0, ((3.72, .7, 11), (3.46, 1.25, 8), (2.95, 2.0, 1.5))), (5.0, ((4.75, .75, 10), (4.5, 1.4, 7), (4.05, 2.2, 1.5))))):
    q = Part('Forehead_Ridge_%d' % (k + 1), 'Forehead_Ridges', on_hood(a, 0), 'Forehead_Hood')
    ridge(q, [(i, j, w, -1) for i, j, w in arm[::-1]] + [(a, 0, 17, 1)] + [(i, j, w, 1) for i, j, w in arm])
for s, side in SIDES:
    ridge(Part('Forehead_Ridge_' + side, 'Forehead_Ridges', on_hood(.9, 2, s), 'Forehead_Hood'), [(1.72, 2.25, 1.5, s), (1.2, 2.08, 10, s), (.88, 1.95, 10, s), (.45, 1.5, 9, s), (.05, .95, 1.5, s)])

# ================================================================ eyes: housing, brow, socket, iris, pupil
for s, side in SIDES:
    g = 'Eye_' + side
    c0 = V((152, 316, 672))
    n_ = V((.643, -.766, .0))
    at = lambda u, v, d=0.: P(s * (c0.x + u * .766 + n_.x * d), c0.y + u * .643 + n_.y * d, c0.z - v)
    H = Part('Eye_Socket_' + side, g, at(0, 0), 'Main_Head')
    o1 = [(-128, 4), (-86, 62), (18, 92), (112, 72), (150, 4), (118, -68), (22, -110), (-72, -74)]
    o2 = [(-100, -4), (-66, 44), (14, 66), (82, 52), (106, 0), (84, -50), (14, -78), (-60, -58)]
    o3 = [(-78, -26), (-54, 14), (4, 40), (56, 46), (72, 16), (56, -26), (6, -54), (-48, -50)]
    vs = [at(u * 1.0, v, -62) for u, v in o1] + [at(u, v, 6) for u, v in o1] + [at(u, v, 34) for u, v in o2] + [at(u, v, 14) for u, v in o3]
    f = [[i * 8 + k, i * 8 + (k + 1) % 8, i * 8 + 8 + (k + 1) % 8, i * 8 + 8 + k] for i in range(3) for k in range(8)] + [list(range(8)), list(range(24, 32))]
    H.solid(vs, f, lambda i, c, n: ('plum', 1 if i == 25 else 0) if i >= 24 else ('plum', 3 if n.z > 0 else 2) if i >= 16 else ('mid', max(0, min(3, int(round(1.2 + 1.2 * n.z))))) if i >= 8 else ('royal', max(0, min(3, int(round(1.5 + 1.2 * n.z))))))
    e = Part('Eye_Iris_' + side, g, at(0, 0, 10), 'Main_Head')

    def lens(part, out, d, h, col, dome=0.):
        m = [sum(p[i] for p in out) / len(out) for i in (0, 1)]
        k = len(out)
        part.solid([at(u, v, d - 8) for u, v in out] + [at(u, v, d + h) for u, v in out] + [at(*m, d + h + dome)],
                   [[i, (i + 1) % k, k + (i + 1) % k, k + i] for i in range(k)] + [list(range(k))] + [[k + i, k + (i + 1) % k, 2 * k] for i in range(k)], col)
    shape = [(-56, -26), (-6, 3), (42, 27), (49, 6), (39, -15), (8, -32), (-28, -34)]
    lens(e, [(u * 1.08, v * 1.12) for u, v in shape], 14, 3, ('cyan', 0))
    lens(e, shape, 17, 4, ('cyan', 2), 7)
    lens(e, [(12 + u * .52, v * .62 - 1) for u, v in shape], 25, 3, ('cyan', 3), 3)
    lens(Part('Eye_Pupil_' + side, g, at(8, -4, 30), 'Eye_Iris_' + side), [(8 + x, -4 + y) for x, y in ((0, 17), (4.5, 0), (0, -17), (-4.5, 0))], 36, 3, ('pupil', 1))
    LD = Part('Eyelid_' + side, g, at(0, 0, -4), 'Main_Head')    # turns on the line between the corners of the eye; at rest it waits inside the brow
    OPEN, RL, nl = 112, 57, 7
    LA = (-52, -32, -17, -11, 8, 28, 50)
    vs = []
    for rad_ in (RL, RL - 9):
        for u, fu in ((-68, .45), (-58, .88), (-30, 1), (10, 1), (50, .88), (62, .45)):    # rounded ends, so the corners of the eye do not show
            for k in range(nl):
                w = rad(LA[k] + OPEN)
                q = rad_ * fu
                vs.append(at(u, q * sin(w), -4 + q * cos(w)))
    o_ = 6 * nl
    f = [[i * nl + k, i * nl + k + 1, (i + 1) * nl + k + 1, (i + 1) * nl + k] for i in range(5) for k in range(nl - 1)]
    lash = [(('mid', 0), ('mid', 0), ('plum', 0), ('mid', 1), ('mid', 1), ('mid', 0))[i % (nl - 1)] for i in range(len(f))]    # the dark line is where the lids meet
    f += [[x + o_ for x in q] for q in f]
    rim_ = list(range(nl)) + [i * nl + nl - 1 for i in range(1, 6)] + [5 * nl + k for k in range(nl - 2, -1, -1)] + [i * nl for i in (4, 3, 2, 1)]
    f += [[a, b, b + o_, a + o_] for a, b in zip(rim_, rim_[1:] + rim_[:1])]
    LD.solid(vs, f, lambda i, c, n: lash[i] if i < len(lash) else ('plum', 1))
    AXIS[LD.name] = tuple(s * x if j == 0 else x for j, x in enumerate((.766, .643, 0)))
    B = Part('Eye_Brow_' + side, g, P(s * 120, 280, 600), 'Main_Head')
    S = [((26, 268, 604), (28, 232, 624), (36, 232, 656), (40, 300, 660)), ((84, 272, 566), (86, 226, 592), (92, 226, 648), (96, 300, 660)), ((146, 290, 536), (150, 242, 562), (154, 240, 622), (150, 320, 640)),
         ((200, 320, 524), (216, 282, 552), (214, 278, 600), (190, 345, 620)), ((238, 372, 540), (262, 350, 562), (256, 346, 596), (215, 400, 610))]
    vs = [P(s * x, y, z) for r in S for x, y, z in r]
    f = [[i * 4 + k, i * 4 + (k + 1) % 4, i * 4 + 4 + (k + 1) % 4, i * 4 + 4 + k] for i in range(4) for k in range(4)] + [[0, 1, 2, 3], [16, 17, 18, 19]]
    B.solid(vs, f, lambda i, c, n: ('lav', (2, 3, 2, 2)[i // 4] if i % 4 == 0 else (0, 1, 1, 0)[i // 4]) if i < 16 and i % 4 < 2 else ('deep', 1))
    for a, b, r in (((204, 322, 548), (214, 392, 505), 22), ((232, 350, 566), (270, 446, 552), 24), ((222, 340, 556), (246, 420, 522), 20)):
        horn(B, P(s * a[0], *a[1:]), P(s * b[0], *b[1:]), r * K, tone('lav', 0, 3, 1.2, 1, .3))

    # ============================================================ side fins, spike, siphon
    g = 'Lateral_Extension_' + side
    F_ = Part('Lateral_Fin_' + side, g, P(s * 240, 540, 560), 'Main_Head')
    root = [(236, 492, 566), (250, 545, 492), (262, 600, 440), (270, 660, 402), (274, 722, 372), (272, 786, 334)]
    edge = [(248, 506, 606), (286, 592, 572), (322, 680, 540), (352, 760, 506), (380, 852, 446), (386, 958, 352)]
    dip = [(-6, 10), (-26, 18), (-10, 6), (-28, 20), (-12, 8), (-26, 46)]
    grid_ = []
    for a, b, (dx, dz) in zip(root, edge, dip):
        q = [V(a).lerp(V(b), t) for t in (0, .38, .72, 1)]
        q = [(p.x + dx * w, p.y, p.z + dz * w) for p, w in zip(q, (0, 1, .8, 0))]
        grid_.append([P(s * p[0], p[1], p[2]) for p in q])
    n0 = (grid_[3][1] - grid_[1][1]).cross(grid_[2][2] - grid_[2][0])
    FACE = 0 if n0.z > 0 else 1
    sheet(F_, grid_, 14 * K, lambda i, j, k: ('royal', 1) if k == 2 else ('fin', max(0, min(3, (2, 1, 3, 1, 2)[i] - (j == 0)))) if k == FACE else ('royal', 1 + i % 2))
    cv = Curve([P(s * x, y, z) for x, y, z in [(238, 470, 622)] + edge], (0, 0, 1), 4)
    tube(F_, cv, [(0, 10 * K, 12 * K), (.14, 24 * K, 22 * K), (.32, 24 * K, 21 * K), (.5, 22 * K, 20 * K), (.68, 19 * K, 18 * K), (.84, 12 * K, 13 * K), (1, 1.5 * K, 1.5 * K)], pick(('royal', 2), ('mid', .8)), 6)
    for j in (1, 3):                                           # rays of the fin
        q = [p + V((0, 0, 5 * K)) for p in [grid_[j][0].lerp(grid_[j][1], .45)] + grid_[j][1:]]
        tube(F_, Curve(q, (0, 0, 1), 2), [(0, 7 * K, 8 * K), (.5, 6 * K, 6 * K), (1, 3 * K, 3 * K)], ('fin', 3), 4)
    q = Part('Lateral_Spike_' + side, g, P(s * 225, 590, 640), 'Main_Head')
    hull(q, [P(s * x, y, z) for x, y, z in ((205, 540, 640), (222, 580, 606), (240, 640, 592), (228, 590, 662), (205, 660, 668), (205, 640, 600), (324, 735, 624))], tone('royal', 0, 3, 1.6, 1.2, .3), 3)
    q = Part('Siphon_' + side, g, P(s * 200, 575, 728), 'Main_Head')
    d = V((s * .93, .30, -.08)).normalized()
    c = P(s * 200, 566, 726)
    a, b, d = around(c, d)
    L = [(66, -40), (62, 6), (50, 40), (30, 40), (22, 14)]
    vs = [c + (a * cos(pi * (k + .5) / 4) + b * sin(pi * (k + .5) / 4)) * r * K + d * h * K for r, h in L for k in range(8)]
    q.solid(vs, [[i * 8 + k, i * 8 + (k + 1) % 8, i * 8 + 8 + (k + 1) % 8, i * 8 + 8 + k] for i in range(4) for k in range(8)] + [list(range(8)), list(range(32, 40))],
            lambda i, c, n: ('plum', 0) if i >= 24 else ('mid' if i >= 8 else 'royal', max(0, min(3, int(round(1.2 + 1.2 * n.z))))))

NO = Part('Nose_Bridge', 'Main_Head', P(0, 270, 700), 'Main_Head')
hull(NO, [P(*p) for p in ((-38, 250, 680), (38, 250, 680), (0, 236, 686), (-70, 222, 800), (70, 222, 800), (0, 200, 812), (-52, 300, 672), (52, 300, 672), (-92, 300, 820), (92, 300, 820), (-62, 214, 868), (62, 214, 868), (0, 214, 836))], tone('mid', 1, 3, 1.6, 1, .5), 3)

# ================================================================ tentacles: (dx, sx, gz, half width, half thickness) along the middle
TENT = {
    'Primary_Tentacle_%s': ((.10, -1, 0), 8, 20, [(46, 330, 760, 40, 40), (56, 256, 846, 58, 48), (74, 196, 935, 63, 54), (92, 130, 1030, 60, 55), (108, 52, 1115, 55, 52), (117, -40, 1168, 50, 47), (106, -130, 1181, 45, 40), (84, -212, 1190, 39, 34), (76, -285, 1197, 32, 28), (92, -350, 1204, 26, 22), (112, -405, 1210, 18, 16), (104, -458, 1206, 2, 2)]),
    'Front_Side_Tentacle_%s': ((.45, -1, 0), 8, 20, [(118, 390, 790, 50, 44), (158, 318, 880, 62, 54), (200, 272, 980, 58, 54), (240, 214, 1080, 52, 50), (280, 140, 1150, 47, 45), (314, 60, 1179, 43, 41), (326, -20, 1186, 39, 37), (304, -92, 1192, 34, 32), (266, -142, 1198, 29, 27), (238, -196, 1204, 24, 22), (246, -250, 1210, 18, 17), (284, -272, 1217, 12, 11), (318, -250, 1220, 2, 2)]),
    'Lateral_Tentacle_%s': ((.5, 0, 1), 8, 20, [(110, 450, 790, 66, 54), (186, 462, 880, 74, 58), (260, 480, 996, 66, 54), (330, 500, 1110, 52, 46), (412, 526, 1180, 47, 42), (498, 548, 1172, 43, 38), (554, 556, 1110, 39, 35), (566, 556, 1040, 36, 32), (545, 552, 966, 33, 29), (524, 548, 908, 28, 25), (536, 546, 866, 22, 20), (578, 546, 860, 15, 14), (620, 546, 896, 2, 2)]),
    'Rear_Tentacle_%s': ((.3, .5, 1), 8, 20, [(84, 580, 780, 74, 56), (122, 636, 880, 78, 60), (180, 700, 1000, 68, 56), (246, 770, 1110, 53, 47), (320, 850, 1180, 48, 42), (392, 930, 1168, 44, 38), (432, 972, 1100, 41, 36), (432, 972, 1020, 39, 34), (410, 948, 940, 36, 32), (396, 930, 868, 32, 28), (410, 946, 806, 26, 23), (450, 992, 786, 20, 18), (482, 1028, 822, 13, 12), (486, 1034, 886, 2, 2)]),
}
SEC = ((1, -.40), (1, .40), (.34, 1), (-.52, .96), (-1, .62), (-1, -.62), (-.52, -.96), (.34, -1))   # (out, sideways): top, bevels, sides, flat underside
COUNT, CTRL = {}, {}


def tentacle(name, side, s, up, nseg, nrow, ctrl, first):
    cv = Curve([P(s * p[0], p[1], p[2]) for p in ctrl], (s * up[0], up[1], up[2]), 8)
    for i, (tt, u) in enumerate(cv.f):                         # where it lies on the ground, the cups look straight down
        g = V((0, 0, 1)) - tt * tt.z
        k = max(0, min(1, (.42 - cv.p[i].z) / .22)) * max(0, min(1, (.80 - abs(tt.z)) / .3))
        cv.f[i] = (tt, (u + g * 3 * k * k).normalized())
    xs = [cv.l[i * 8] / cv.len for i in range(len(ctrl))]
    size = lambda x: (float(np.interp(x, xs, [p[3] for p in ctrl])) * K, float(np.interp(x, xs, [p[4] for p in ctrl])) * K)
    rows = [((k / nrow) ** .94 if k else 0) for k in range(nrow + 1)]

    def sect(x, q=1.):
        c, t, u, w = cv.at(x)
        a, b = size(x)
        return [c + u * i * b * q + w * j * a * q for i, j in SEC]
    cuts = [round(k * nrow / nseg) for k in range(nseg + 1)]
    group = 'Primary_Tentacle_0%d' % (1 if s > 0 else 2) if first else 'Rear_Tentacles' if name.startswith('Rear') else 'Secondary_Tentacles'
    parent = 'Central_Body'
    base = name % side
    pat = random.Random(len(name) * 31)                        # both sides get the same pattern
    light = [pat.choice((-.5, 0, 0, .5)) for _ in range(nrow)]
    for k in (3, 8, 9, 14):                                    # pale plates at the shoulder and where it bends
        light[k] = 1.2
    dark = base.startswith('Rear')
    pieces = []
    for j in range(nseg):
        a, b = cuts[j], cuts[j + 1]
        q = Part('%s_%02d' % (base, j + 1), group, cv.at(rows[a])[0], parent)
        rr, own = [], []
        if j:                                                  # the end of the last piece goes into this one: no hole when it bends
            for back, q_ in ((.85, .74), (.35, .95)):
                rr.append(sect(max(rows[a - 1] + .004 / back, rows[a] - back * size(rows[a])[1] / cv.len), q_))
                own.append(a)
        for k in range(a, b + 1):
            rr.append(sect(rows[k]))
            own.append(k)

        def col(i, c, n, own=own, m=len(rr)):
            if i >= (m - 1) * 8:
                return 'deep', 1
            k, e = own[i // 8], i % 8
            x = rows[min(k, nrow)]
            glow = (.86 - .5 * x if first or name.startswith('Front') else .95 - 2.6 * x)
            if e == 4:
                return ('blue', Same(glow)) if glow > .32 else ('under', max(0, min(3, int(round(1.6 + .8 * n.z + R.uniform(-.3, .3))))))
            if e in (3, 5):
                return ('blue', Same(glow - .22)) if glow > .50 else ('under', max(0, min(2, int(round(1.0 + .8 * n.z)))))
            l = light[min(k, nrow - 1)]
            if l > 1 and e in (0, 1, 7):
                return 'lav' if e == 0 or dark else 'mid', max(0, min(2, int(round((.6 if dark else 1.1) + .8 * n.z))))
            if e == 0:
                return ('mid' if not dark else 'royal', max(0, min(3, int(round((1.3 if not dark else 2.0) + .9 * n.z + l)))))
            if e in (1, 7):
                return ('royal', max(0, min(3, int(round((1.6 if not dark else .9) + 1.0 * n.z + l * .8)))))
            return ('deep', max(0, min(3, int(round(1.5 + 1.0 * n.z + l * .6)))))
        loft(q, rr, col)
        pieces.append((q, rows[a], rows[b]))
        parent = q.name
    x, n = .13, 0                                              # suction cups along the underside
    while x < .95:
        w, h = size(x)
        r = w * .56
        c, t, u, sd = cv.at(x)
        q, *_ = next(p for p in pieces if p[1] <= x <= p[2] + 1e-6)
        nm = q.name + '_Cups'
        cp = PARTS.get(nm) or Part(nm, 'Suction_Cups', q.origin, q.name)
        o, m = c - u * h, 8
        prof = ((1.0, -.12), (1.06, .20), (.84, .36), (.60, .32), (.50, .14))
        vs = [o + (t * cos(2 * pi * (k + .5) / m) * .92 + sd * sin(2 * pi * (k + .5) / m)) * r * a - u * r * b for a, b in prof for k in range(m)]
        cp.solid(vs, [[i * m + k, i * m + (k + 1) % m, i * m + m + (k + 1) % m, i * m + m + k] for i in range(4) for k in range(m)] + [list(range(m)), list(range(4 * m, 5 * m))],
                 lambda i, c, n: ('cyan', 2) if i == 33 else ('cyan', 1) if i >= 24 else ('cup', 3 if i >= 16 else 2) if i >= 8 else ('under', 2))
        n += 1
        x += w * 1.62 / cv.len
    COUNT[base] = n
    CTRL[pieces[0][0].name] = [x for p in ctrl for x in (*P(s * p[0], p[1], p[2]), p[3] * K, p[4] * K)]


for name, (up, nseg, nrow, ctrl) in TENT.items():
    for s, side in SIDES:
        tentacle(name, side, s, up, nseg, nrow, ctrl, name.startswith('Primary'))

result = build()
for n, c in AXIS.items():
    bpy.data.objects[n]['axis'] = c
for n, c in CTRL.items():                                       # the middle line of each tentacle, for the animations
    bpy.data.objects[n]['line'] = c
result['tentacles'], result['cups'] = len(COUNT), sum(COUNT.values())


# ================================================================ collections and materials as asked
def arrange():
    top = bpy.data.collections[NAME]
    mod = bpy.data.collections[NAME + '_Model']
    top.name = 'Abyssal_Kraken_Root'
    for c in list(mod.children):
        mod.children.unlink(c)
    root = bpy.data.objects[ROOT]
    mod.objects.unlink(root)
    top.objects.link(root)
    bpy.data.collections.remove(mod)
    for n in ('Main_Head', 'Central_Body', 'Forehead_Ridges', 'Lateral_Extension_Left', 'Lateral_Extension_Right', 'Eye_Left', 'Eye_Right', 'Primary_Tentacle_01', 'Primary_Tentacle_02',
              'Secondary_Tentacles', 'Rear_Tentacles', 'Suction_Cups', 'Materials', 'Cameras', 'Lighting'):
        top.children.link(bpy.data.collections.get(n) or bpy.data.collections.new(n))
    first = {}
    for k, m in MATERIAL.items():
        first.setdefault(m, k)
    for i, m in enumerate([m for m in bpy.data.materials if m.name.startswith(PRE)]):   # one small cube of each material, only to pick them from
        b = next(x for x in m.node_tree.nodes if x.type == 'BSDF_PRINCIPLED')
        glow = any(k in m.name for k in ('Eye', 'Cup', 'Glow', 'Lavender'))
        b.inputs['Roughness'].default_value = .5 if 'Eye' in m.name else .78
        b.inputs['Metallic'].default_value = 0
        b.inputs['Specular IOR Level'].default_value = .25
        b.inputs['Emission Strength'].default_value = 1.0 if glow else 0
        me = bpy.data.meshes.new('Swatch_' + m.name)
        h = .12
        me.from_pydata([(x, y, z) for x in (-h, h) for y in (-h, h) for z in (-h, h)], [], [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)])
        uv = me.uv_layers.new(name='UVMap')
        for poly in me.polygons:
            pts, _ = uv_of((first[m.name], 2) if m.name in first else ('blue', [.75] * 4), 4)
            for li, p in zip(poly.loop_indices, pts):
                uv.data[li].uv = p
        me.materials.append(m)
        ob = bpy.data.objects.new('Swatch_' + m.name, me)
        ob.location = (-1.6 + i * .36, 4, .12)
        ob.hide_render = True
        bpy.data.collections['Materials'].objects.link(ob)
    bpy.context.view_layer.layer_collection.children['Abyssal_Kraken_Root'].children['Materials'].hide_viewport = True
    bpy.context.view_layer.update()


arrange()
