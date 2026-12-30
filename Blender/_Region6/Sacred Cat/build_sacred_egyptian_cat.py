"""Builds the Sacred Egyptian Cat: a black cat of large facets with painted golden eyes, large ears, tufts on the cheeks and tail, a broad collar, hoop earrings and gold bracelets. 1 unit = 1 stud, faces -Y.
P(dx, sx, gy): pixels of the reference: dx from the middle of the FRONT view, sx across the SIDE view (front to back), gy down.
It rests standing on four legs, as in the reference; the idle makes it sit."""
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = BL + r"\_Region6\Sacred Cat", 'Sacred_Egyptian_Cat', 'SC_', 'Sacred_Cat_Root'
PAL = {
    'ink':    ('08080a', '0e0e11', '16161a', '222228'),
    'gold':   ('8a5e1c', 'b8862e', 'dcb04c', 'f8dc8c'),
    'eyes':   ('b87808', 'e8a818', 'fcd02c', 'fff0a0'),
    'nose':   ('8a2010', 'c03418', 'e85a30', 'ff8a5c'),
    'navy':   ('141a5a', '1e2a86', '2e3eb0', '5464d0'),
    'turq':   ('0e6a6a', '189494', '30bab0', '74dcd0'),
    'claw':   ('b0a890', 'd4ccb4', 'ece6d2', 'fffaec'),
    'tongue': ('b4505e', 'dc7480', 'f0929c', 'ffbcc2'),
}
MATERIAL = {'ink': 'SC_Pupil_Ink', 'gold': 'SC_Gold', 'eyes': 'SC_Eye_Texture', 'nose': 'SC_Nose', 'navy': 'SC_Collar_Navy', 'turq': 'SC_Collar_Turquoise', 'claw': 'SC_Claws', 'tongue': 'SC_Tongue'}
GLOW = {}
GRAD = {'fur': ('SC_Black_Fur', [(0, '151416'), (.35, '2a292b'), (.7, '464447'), (1, '6e6b70')], (2, 3)),
        'inner': ('SC_Ear_Inner', [(0, '1f1416'), (.5, '4a2f32'), (1, '7a5254')], (2, 3))}
for kit in ('creature_kit', 'shapes_kit', 'organic_kit'):
    exec(open(BL + r"\_Kit\%s.py" % kit, encoding="utf-8").read())
DOME = (42, 76)
SIZE = 512                                                  # a larger palette: the eye is painted in the free corner
K = .0105


def P(dx, sx, gy):
    return V((dx * K, (sx - 860) * K, (637 - gy) * K))


def E3(x, y, g, rx, ry, rz):
    return ('e', P(x, y, g), (rx * K, ry * K, rz * K))


def C3(a, b, ra, rb):
    return ('c', P(*a), P(*b), ra * K, rb * K)


def fur(i, c, n):
    return 'fur', Same(.46 + .26 * n.z - .10 * n.y + R.uniform(-.10, .10))


GOLD = tone('gold', 1, 3, 1.9, .8, .2)
SIDES = ((-1, 'R'), (1, 'L'))
F, UP = V((0, -1, 0)), V((0, 0, 1))
EMPTIES.append(('Anim_Corpo', P(0, 972, 425), ROOT))

# ================================================================ the painted eye
EW, EH = 17.5, 12.2                                         # half sizes, in pixels of the reference
BOX, SPAN = (16, 200, 384, 272), (20., 14.2)                # place in the palette (x, y, width, height) and what it shows


def lidline(a, k=1.):
    """outline of the eye at an angle: 0 = outer corner, 90 = top"""
    x, y = cos(a), sin(a)
    return x * EW * k, (y * abs(y) ** .22 * EH * (1 if y > 0 else .92) + .13 * x * EW) * k


def paint_eye():
    x0, y0, w, h = BOX
    X, Y = np.meshgrid((np.arange(w) + .5) / w * 2 - 1, (np.arange(h) + .5) / h * 2 - 1)
    X, Y = X * SPAN[0], Y * SPAN[1]
    q = np.array([lidline(2 * pi * i / 720) for i in range(720)])
    an = np.unwrap(np.arctan2(q[:, 1], q[:, 0]))
    A = np.arctan2(Y, X)
    A = np.where(A < an[0], A + 2 * pi, A)
    rim = np.hypot(X, Y) / np.interp(A, np.append(an, an[0] + 2 * pi), np.append(np.hypot(*q.T), np.hypot(*q[0])))
    step = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
    r = np.hypot(X / 1.12, Y)
    th = np.arctan2(Y, X)
    rnd = random.Random(3)
    fib = sum(np.sin(th * m + rnd.uniform(0, 6.3) + .10 * m ** .5 * np.sin(r * .9 + m)) * g for m, g in ((23, .5), (37, .6), (58, .55), (91, .4), (7, .4)))
    c = np.stack([np.interp(r, (2, 5, 8, 11, 14, 18), [rgb(z)[j] for z in ('fff0a0', 'ffdf6a', 'f9c22e', 'e79c14', 'b8680c', '7a3c08')]) for j in range(3)], -1)
    c *= (1 + .10 * fib * step(3, 7, r))[..., None]
    c += (np.exp(-((r - 5.2) / 1.1) ** 2) * .10)[..., None] * np.array((1, .9, .5))                     # light collar round the pupil
    c += (np.exp(-((X / 9) ** 2 + ((Y + 7.2) / 3.0) ** 2)) * .30)[..., None] * np.array((1, .85, .35))   # light gathered below
    c *= (1 - .62 * step(1.5, 10.5, Y - .13 * X))[..., None]                                           # shadow of the upper lid
    ink = step(.84, .93, rim - .05 * np.clip(Y / EH, -1, 1))[..., None]
    return np.clip(c * (1 - ink) + rgb('0b090a') * ink, 0, 1)


flat_uv, plain_materials = uv_of, make_materials


def uv_of(c, n):
    if c[0] == 'eyes' and isinstance(c[1], list):
        x0, y0, w, h = BOX
        return [((x0 + (x / SPAN[0] + 1) / 2 * w) / SIZE, (y0 + (y / SPAN[1] + 1) / 2 * h) / SIZE) for x, y in c[1]], MATERIAL['eyes']
    return flat_uv(c, n)


def make_materials():
    plain_materials()
    im = bpy.data.images[PRE + 'Palette']
    a = np.empty(SIZE * SIZE * 4, np.float32)
    im.pixels.foreach_get(a)
    a = a.reshape(SIZE, SIZE, 4)
    x0, y0, w, h = BOX
    a[y0:y0 + h, x0:x0 + w, :3] = paint_eye()
    im.pixels.foreach_set(a.ravel())
    im.update()
    im.save()
    with open(im.filepath_raw, 'rb') as q:                  # pack() alone keeps the first copy, without the eye
        q = q.read()
    im.pack(data=q, data_len=len(q))
    for q in bpy.data.materials['SC_Black_Fur'].node_tree.nodes:      # black that mirrors nothing takes no colour from the light around it
        if q.type == 'BSDF_PRINCIPLED':
            q.inputs['Roughness'].default_value, q.inputs['Specular IOR Level'].default_value = 1, 0
    nt = bpy.data.materials[MATERIAL['eyes']].node_tree
    for q in nt.nodes:
        if q.type == 'TEX_IMAGE':
            q.interpolation = 'Linear'
        if q.type == 'BSDF_PRINCIPLED':
            q.inputs['Roughness'].default_value, q.inputs['Specular IOR Level'].default_value = .22, .5


# ================================================================ body: one form, cut in three pieces
TC = Curve([P(0, 1026, 412), P(0, 975, 418), P(0, 900, 427), P(0, 840, 432), P(0, 780, 430), P(0, 730, 424)], UP, 20)
TRUNK = field([(E3(0, 984, 414, 49, 45, 48), 1), (E3(0, 915, 421, 49, 80, 58), 24 * K), (E3(0, 832, 428, 56, 78, 65), 24 * K), (E3(0, 768, 420, 47, 47, 55), 22 * K), (E3(0, 796, 386, 49, 42, 43), 20 * K)])
par = 'Anim_Corpo'
for nm, o, y0, y1, m in (('Hips', 0, 1020, 926, 4), ('Spine', .30, 942, 838, 4), ('Chest', .60, 856, 730, 5)):
    q = Part(nm, 'Body', TC.at(o)[0], par)
    rr = []
    for i in range(m + 1):
        y = y0 + (y1 - y0) * i / m
        g = float(np.interp(y, (730, 780, 840, 900, 975, 1026), (418, 418, 424, 422, 416, 413)))
        r = ring(TRUNK, P(0, y, g), F, UP, 12, 1.6, .5 * (i % 2))
        if (i == 0 and nm != 'Hips') or (i == m and nm != 'Chest'):      # tucked under the next piece
            r = [P(0, y, g) + (p - P(0, y, g)) * .955 for p in r]
        rr.append(r)
    domed(q, rr, fur, deep=.35)
    par = nm
NK = Part('Neck', 'Body', P(0, 775, 385), 'Chest')
NC = Curve([P(0, 788, 404), P(0, 766, 356), P(0, 742, 310)], F, 8)
pipe(NK, NC, 0, 1, lambda x: (np.interp(x, (0, .45, 1), (46, 40, 37)) * K, np.interp(x, (0, .45, 1), (49, 42, 39)) * K), 10, fur, 3)

# ================================================================ head
HD = Part('Head', 'Head', P(0, 748, 325), 'Neck')
FACE = [(E3(0, 738, 291, 61, 48, 50), 1), (E3(30, 722, 311, 32, 38, 31), 18 * K), (E3(-30, 722, 311, 32, 38, 31), 18 * K), (E3(0, 708, 284, 42, 30, 32), 18 * K),
        (C3((0, 700, 296), (0, 669, 319), 14, 8), 14 * K), (E3(0, 684, 331, 21, 23, 15), 14 * K), (E3(10, 670, 331, 12.5, 13, 10.5), 5 * K), (E3(-10, 670, 331, 12.5, 13, 10.5), 5 * K), (E3(0, 679, 341, 13, 13, 7), 7 * K)]
FINE = Part('fine', 'Head', HD.origin)
blob(FINE, P(0, 726, 306), (62 * K, 60 * K, 54 * K), FACE, 12, ('ink', 0))
SKULL = BVHTree.FromPolygons([tuple(v) for v in FINE.v], FINE.f)
del PARTS['fine']
blob(HD, P(0, 732, 300), (62 * K, 54 * K, 52 * K), FACE[:5], 5, fur, wob=.22)
blob(HD, P(0, 688, 328), (24 * K, 30 * K, 18 * K), FACE[4:], 3, fur, wob=.12)

def on(p, d, l=0.):
    """point of the head behind p, looking along d, lifted by l"""
    q = SKULL.ray_cast(V(p) - V(d) * 1.5, V(d))
    return (q[0] if q[0] else V(p)) - V(d) * (l + .006)


def line(part, pts, w, col, up=F, n=6):
    """thin round line through points; w = radii along it"""
    m = 3 * (len(pts) - 1) if len(pts) > 4 else len(pts) - 1
    tube(part, Curve(pts, up, 8), [(i / m, r, r) for i, r in enumerate(np.interp(np.linspace(0, 1, m + 1), np.linspace(0, 1, len(w)), w))], col, n)


fr = lambda x, g, l=.006: on(P(x, 640, g), -F, l)
blob(HD, P(0, 660, 321), (6 * K, 5 * K, 5 * K), [(E3(3.2, 660, 319.5, 4, 4.4, 3), 1), (E3(-3.2, 660, 319.5, 4, 4.4, 3), 3.5 * K), (E3(0, 660, 323.5, 2.8, 4.4, 4.2), 3.5 * K)], 2, tone('nose', 0, 2, 1., .9, .1))
line(HD, [fr(0, 328), fr(0, 332), fr(0, 336)], (.010, .011, .010), ('ink', 0))
for s, side in SIDES:
    line(HD, [fr(s * .3, 335.5), fr(s * 5, 339.5), fr(s * 12, 340.5), fr(s * 19, 337.5), fr(s * 25, 332)], (.010, .012, .012, .009, .003), ('ink', 0))

# tongue: comes out between the lips when it is scaled along Y; hidden at rest
TG = Part('Tongue', 'Face', P(0, 684, 338), 'Head')
rr = []
for y, g, w, h in ((684, 338, 5.5, 2.6), (664, 338.5, 6.4, 2.8), (650, 340, 6.8, 2.6), (640, 343, 5.8, 2.2), (634, 346, 3.0, 1.4)):
    rr.append([P(x * w, y, g + z * h) for x, z in ((-1, 0), (-.6, -1), (0, -.55), (.6, -1), (1, 0), (.55, 1), (-.55, 1))])
loft(TG, rr, tone('tongue', 1, 3, 1.9, .8, .1))

EY = Part('Eyes', 'Eyes', HD.origin, 'Head')
for s, side in SIDES:
    d = V((s * .44, -.89, .08)).normalized()
    a = UP.cross(d).normalized() * s                        # towards the outer corner
    b = d.cross(a) * s
    c = on(P(s * 33.5, 690, 297.5), -d)
    skin = lambda x, y, l=0.: on(c + a * x * K + b * y * K, -d, l)

    def dome(part, k, h, l, col, rings=(0, .3, .55, .78, .93, 1), n=28, keep=None, back=.03):
        """almond plate that follows the head: h = height of its middle, l = lift of its edge"""
        v, uv = [], {}
        for j, f in enumerate(rings[1:]):
            for i in range(n):
                x, y = lidline(2 * pi * i / n, k * f)
                v.append(skin(x, y, l + h * (1 - f * f)))
                uv[len(v) - 1] = (x, y)
        v.append(skin(0, 0, l + h))
        uv[len(v) - 1] = (0, 0)
        m, z = len(rings) - 1, len(v) - 1
        f = [[z, i, (i + 1) % n] for i in range(n)] + [[j * n + i, j * n + (i + 1) % n, j * n + n + (i + 1) % n, j * n + n + i] for j in range(m - 1) for i in range(n)]
        o = len(v)
        for i in range(n):
            v.append(v[(m - 1) * n + i] - d * back)
            uv[len(v) - 1] = uv[(m - 1) * n + i]
        f += [[(m - 1) * n + i, (m - 1) * n + (i + 1) % n, o + (i + 1) % n, o + i] for i in range(n)] + [[o + i for i in range(n)]]
        part.solid(v, f, ('eyes', uv) if col is None else col)
    dome(EY, 1, .045, .012, None)
    top = lambda x, y, l=0.: skin(x, y, .012 + .045 * max(0, 1 - (x / EW) ** 2 - (y / EH) ** 2) + l)
    PU = Part('Pupil_' + side, 'Eyes', top(0, 0), 'Eyes')

    def drop_on(part, x0, y0, rx, ry, l, col, sharp=0., n=14):
        """small flat mark over the eye"""
        o = [(cos(2 * pi * i / n) * rx * (abs(cos(2 * pi * i / n)) ** sharp), sin(2 * pi * i / n) * ry) for i in range(n)]
        v = [top(x0 + x * s, y0 + y, l) for x, y in o] + [top(x0 + x * s, y0 + y, l - .02) for x, y in o] + [top(x0, y0, l + .004)]
        part.solid(v, [[i, (i + 1) % n, 2 * n] for i in range(n)] + [[i, (i + 1) % n, (i + 1) % n + n, i + n] for i in range(n)] + [[n + i for i in range(n)]], col)
    drop_on(PU, 0, -.2, 3.9, 9.4, .010, ('ink', 0), .45, 18)
    drop_on(EY, -4.0 * s, 4.2, 2.1, 2.4, .017, ('claw', 3))
    drop_on(EY, 4.2 * s, -4.6, 1.0, 1.2, .016, ('claw', 3), 0, 10)
    # golden line round the eye, with the Egyptian tail
    rim = lambda g, k=1.05: skin(*lidline(rad(g), k), .012)
    line(EY, [skin(-23.5, -8, .002), skin(-20.2, -4.6, .010), rim(163), rim(130), rim(98), rim(66), rim(38), skin(20.5, 5.8, .012), skin(27, 6.3, .010), skin(35.5, 9.8, .002)], (.003, .013, .019, .023, .025, .026, .026, .023, .015, .003), ('gold', 2), d)
    line(EY, [rim(192), rim(218), rim(250), rim(285), rim(320), rim(350), rim(368)], (.010, .012, .012, .012, .013, .014, .010), ('gold', 2), d)
    LD = Part('Eyelid_' + side, 'Face', skin(0, EH * 1.05, .02), 'Head')
    dome(LD, 1.0, .066, .046, ('fur', Same(.46)), (0, .5, .82, 1), 14, back=.05)        # clear of the pupil and of the sparkles
    line(LD, [skin(x, -EH * .80 * (1 - (x / EW) ** 2) ** .5 + .13 * x, .058) for x in (-15.5, -10, 0, 10, 15.5)], (.006, .013, .015, .013, .006), ('ink', 0), d)

    # ---------------------------------------------------------------- ears: a cup with a round back
    E = Part('Ear_' + side, 'Ears', P(s * 47, 738, 256), 'Head')
    tip, ri, ro = P(s * 74, 737, 150), P(s * 17, 727, 250), P(s * 61, 735, 286)
    nn = (ri - tip).cross(ro - tip).normalized()
    nn = -nn if nn.y < 0 else nn                            # towards the back
    rr, m = [], 5
    for v in (-.06, .18, .42, .66, .87, 1.0):
        q = max(0, 1 - v)
        bow = sin(pi * max(0, min(1, v))) * 15 * K
        p0, p1 = ri.lerp(tip, v), ro.lerp(tip, v)
        x = (p1 - p0).normalized()
        w = max((p1 - p0).length / 2 + bow, 2.2 * K)
        mid = (p0 + p1) / 2 + nn * 3 * K * sin(pi * max(0, v))
        us = (-1, -.76, 0, .76, 1)
        fr_ = [mid + x * w * u + nn * (13 * K * q ** .7 * max(0, 1 - (u / .86) ** 2) if abs(u) < .86 else 0) for u in us]
        bk_ = [mid + x * w * u * .98 + nn * (5 * K + 38 * K * q ** .8 * (1 - u * u) ** .6) for u in us[::-1]]
        rr.append(fr_ + bk_)
    nring = 2 * m
    loft(E, rr, lambda i, c, n: ('inner', Same(.40 + .10 * (i // nring) + (.12 if i % nring == 1 else 0))) if 1 <= i % nring <= 2 and i // nring < 4 else fur(i, c, n))
    # ---------------------------------------------------------------- tufts of the cheek
    for x, y, g, dx, dy, dz, L_, w in ((50, 740, 299, 1, .62, .06, 30, 11), (51, 732, 311, 1, .55, -.22, 40, 14), (47, 725, 324, 1, .50, -.52, 38, 14), (39, 718, 335, .8, .42, -.80, 28, 11), (42, 758, 318, .75, 1, -.30, 32, 13)):
        e, q = V((s * dx, dy, dz)).normalized(), P(s * x, y, g)
        feather(HD, q - e * 6 * K, q + e * L_ * K, w * K, 6.5 * K, F, fur, side=.10 * s, shape=((0, .8), (.35, 1), (.70, .60)))
    g = Part('Earring_' + side, 'Earrings', P(s * 63, 744, 262), E.name)
    torus(g, P(s * 65, 744, 275), (1, -.35 * s, 0), 13 * K, 2.5 * K, GOLD, 14, 6)
# golden triangle
FO = Part('Forehead_Ornament', 'Face', fr(0, 262), 'Head')


def tri(k, l, m=5):
    q = [(-15 * k, 8.5 * k), (15 * k, 8.5 * k), (0, -12.5 * k)]
    out = []
    for i in range(3):
        for j in range(m):
            x, y = [q[i][z] + (q[(i + 1) % 3][z] - q[i][z]) * j / m for z in (0, 1)]
            out.append(fr(x, 262 - y, l))
    return out


torus_path(FO, tri(1, .012), .024, ('gold', 2), 8)
q = tri(.97, .026)
panel(FO, q, .03, F, ('gold', 1))
q = tri(.46, .036)
torus_path(FO, q, .012, ('gold', 3), 6)
panel(FO, q, .03, F, ('gold', 3))

# ================================================================ collar: gold with stones set in it
CO = Part('Egyptian_Collar', 'Collar', P(0, 776, 380), 'Chest')


OPEN = {}


def edge(a):
    """outer edge of the collar: free in front, lying on the shoulders at the sides and behind"""
    if a not in OPEN:
        s_, c_ = sin(rad(a)), cos(rad(a))
        p, o = P(67 * s_, 768 - 58 * c_, 396 + 46 * c_ + 9 * max(0, c_) ** 10), P(0, 775, 402)
        q = V(hit(TRUNK, np.array([o]), np.array([(p - o).normalized()]), 1.6)[0]) + (p - o).normalized() * .05
        OPEN[a] = p.lerp(q, .9 * min(1, (1 - c_) / 1.15))
    return OPEN[a]


def cloth(a, f, l=0.):
    """point of the collar: angle from the front, f from the neck to the edge, l = height over it"""
    s_, c_ = sin(rad(a)), cos(rad(a))
    p = P(48 * s_, 762 - 45 * c_, 354 + 27 * c_).lerp(edge(a), f)
    return p + (V((s_, -c_, .35)).normalized()) * (3.2 * K * sin(pi * f) + l)


N = 32
sheet(CO, [[cloth(360 * k / N, f) for k in range(N + 1)] for f in (0, .16, .33, .5, .67, .84, 1)], .045, lambda i, k, sd: ('gold', 1))
torus_path(CO, [cloth(360 * k / N, 0) for k in range(N)], .046, GOLD, 5)
torus_path(CO, [cloth(360 * k / N, 1) for k in range(N)], .054, GOLD, 5)
torus_path(CO, [cloth(360 * k / N, .49, .015) for k in range(N)], .028, GOLD, 5)
COLS = 16
for row, (f0, f1) in enumerate(((.10, .43), (.55, .91))):
    for i in range(COLS):
        w = 360 / COLS
        a0, a1 = w * (i - .5) + 1.7, w * (i + .5) - 1.7
        g = [[a0 + (a1 - a0) * x for x in (0, .12, .5, .88, 1)], [f0 + (f1 - f0) * y for y in (0, .10, .90, 1)]]
        v = [cloth(x, y, (.018 if ix in (0, 4) or iy in (0, 3) else .050 if ix != 2 else .062)) for iy, y in enumerate(g[1]) for ix, x in enumerate(g[0])]
        o = len(v)
        v += [cloth(x, y, -.01) for y in (g[1][0], g[1][3]) for x in (g[0][0], g[0][4])]
        f = [[r * 5 + k, r * 5 + k + 1, r * 5 + k + 6, r * 5 + k + 5] for r in range(3) for k in range(4)]
        f += [[0, 1, 2, 3, 4, o + 1, o], [15, 16, 17, 18, 19, o + 3, o + 2], [0, 5, 10, 15, o + 2, o], [4, 9, 14, 19, o + 3, o + 1], [o, o + 1, o + 3, o + 2]]
        nm = ('navy', 'turq')[(i + row + 1) % 2]
        CO.solid(v, f, lambda k, c, n, nm=nm: (nm, 1 + (k % 4 > 1) if k < 12 else 1))


# ================================================================ legs
def foot(W, C, x, y, front, w):
    """round paw with four toes; y = its middle, front = tip of the toes"""
    blob(W, P(x, y, 621), (w * K, 24 * K, 15 * K), [(E3(x, y + 9, 618, w * .90, 17, 18), 1), (E3(x, y - 6, 623, w * 1.04, 20, 17), 10 * K)], 3, fur, 0)
    for i in range(4):
        u = i - 1.5
        q = x + u * w * .50
        t = front + abs(u) ** 1.6 * 1.8
        blob(W, P(q, t + 9, 628), (5.6 * K, 11 * K, 8.5 * K), [(E3(q, t + 7.2, 627.5, 6.4, 7.6, 9.5), 1), (E3(q, t + 15, 624, 6, 11, 10), 5 * K)], 2, fur, 0)
        if C:
            claw(C, P(q, t + 4, 628), P(q, t - 13, 634), 2.7 * K, tone('claw', 1, 3, 2, 1.))


for s, side in SIDES:
    a, b, c = P(s * 33, 797, 428), P(s * 34, 803, 522), P(s * 33, 785, 604)
    ARM = field([(E3(s * 34, 800, 438, 37, 38, 46), 1), (C3((s * 34, 801, 466), (s * 34, 802, 520), 32, 24), 16 * K), (C3((s * 34, 802, 520), (s * 33, 786, 600), 24, 20), 8 * K)], (s * 34 * K, .80))
    U = Part(f'FrontLeg_{side}_Upper', 'Legs', a, 'Chest')
    bone(U, ARM, [a + V((-s * .13, 0, .06)), a.lerp(b, .5), b], 4, 8, fur, 1.1)
    L = Part(f'FrontLeg_{side}_Lower', 'Legs', b, U.name)
    bone(L, ARM, [b, b.lerp(c, .5), c], 3, 8, fur, 1., tuck=.92)
    G = Part('Bracelet_' + side, 'Bracelets', b.lerp(c, .70), L.name)
    cuff(G, b.lerp(c, .50), b.lerp(c, .88), (24.5 * K, 22 * K), GOLD, None, 10, 1.)
    W = Part('FrontPaw_' + side, 'Paws', c, L.name)
    C = Part('Claws_' + side, 'Paws', P(s * 33, 752, 628), W.name)
    foot(W, C, s * 33, 773, 741, 18.5)
    h, k, o, m = P(s * 36, 974, 428), P(s * 47, 942, 512), P(s * 45, 1019, 562), P(s * 45, 999, 620)
    LEG = field([(E3(s * 37, 976, 440, 38, 45, 52), 1), (C3((s * 41, 964, 470), (s * 45, 945, 511), 37, 26), 18 * K)], (s * 38 * K, .72))
    U = Part(f'RearLeg_{side}_Upper', 'Legs', h, 'Hips')
    bone(U, LEG, [h + V((-s * .20, 0, .10)), h.lerp(k, .5) + V((0, .03, 0)), k], 4, 9, fur, 1.2)
    SHIN = field([(C3((s * 47, 943, 512), (s * 46, 975, 533), 28, 23), 1), (C3((s * 46, 975, 533), (s * 45, 1018, 561), 23, 17), 6 * K)], (s * 46 * K, .84))
    L = Part(f'RearLeg_{side}_Lower', 'Legs', k, U.name)
    bone(L, SHIN, [k, k.lerp(o, .5), o], 3, 8, fur, 1., tuck=.94)
    HOCK = field([(C3((s * 45, 1018, 562), (s * 45, 1000, 616), 17, 16.5), 1)])
    W = Part('RearPaw_' + side, 'Paws', o, L.name)
    bone(W, HOCK, [o, o.lerp(m, .5), m], 2, 8, fur, .8, tuck=.94)
    T = Part('RearToes_' + side, 'Paws', m, W.name)
    foot(T, None, s * 45, 989, 956, 18)

# ================================================================ tail
TT = Curve([P(0, 1000, 396), P(0, 1030, 372), P(0, 1051, 340), P(0, 1052, 300), P(0, 1041, 255), P(0, 1050, 215), P(0, 1088, 192)], F, 24)
WX = (0, .15, .4, .56, .64, .78, .92, 1)                    # slim up to the bracelet, then it opens into a brush
WR = (24, 21, 18, 16.5, 17.5, 22, 20, 12)
wide = lambda x: [float(np.interp(x, WX, WR)) * K] * 2
BRUSH = Skin(TT, [(x, r * K, r * K) for x, r in zip(WX, WR)])
HAIR = {'Tail_04': [(.70, a, 32) for a in range(0, 360, 60)] + [(.78, a + 30, 38) for a in range(0, 360, 60)],
        'Tail_Tip': [(.87, a, 38) for a in range(0, 360, 60)] + [(.94, a + 36, 40) for a in range(0, 360, 72)]}
par, CUT = 'Hips', (0, .15, .32, .50, .67, .84, .975)
for j, nm in enumerate(('Tail_Base', 'Tail_01', 'Tail_02', 'Tail_03', 'Tail_04', 'Tail_Tip')):
    q = Part(nm, 'Tail', TT.at(CUT[j])[0], par)
    pipe(q, TT, CUT[j], CUT[j + 1], wide, 8, fur, 2)
    for x, g, L_ in HAIR.get(nm, ()):
        plates(q, BRUSH, [(x, g)], L_ * R.uniform(.9, 1.15) * K, 12 * K, 6 * K, fur, lift=.40 if x < .9 else .16, sink=.06, shape=((0, .8), (.35, 1), (.70, .60)))
    par = nm
G = Part('Bracelet_Tail', 'Bracelets', TT.at(.56)[0], 'Tail_03')
cuff(G, TT.at(.505)[0], TT.at(.625)[0], (20.5 * K, 20 * K), GOLD, None, 10, 1.)
BIG = 1.20                                                  # the head a little larger, as in the pets of Roblox
for p in PARTS.values():
    if p.group in ('Head', 'Eyes', 'Face', 'Ears', 'Earrings'):
        p.v = [HD.origin + (v - HD.origin) * BIG for v in p.v]
        p.origin = HD.origin + (p.origin - HD.origin) * BIG
result = build(['Eyelid_R', 'Eyelid_L', 'Claws_R', 'Claws_L', 'Tongue'])
soften({'SC_Eye_Texture': (1, 60)}, (0, 1))                   # flat facets everywhere but on the eyes
