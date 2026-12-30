"""Builds the Crimson Oni: a huge, heavy red demon with two horns, a white mane, tattoos, a tiger cloth and a spiked kanabo.
1 unit = 1 stud, faces -Y, +X is the creature's left (right side of the FRONT view).
P(dx, sx, gy): pixels of the reference enlarged twice: dx from the middle of the FRONT view, sx across the SIDE view (front to back), gy down.
The tattoos and the tiger stripes are painted in the palette image (1024 px), facet by facet, with the shades of the faces below them: see painted()."""
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = globals().get('OUT_DIR', BL + r"\_Region7\Crimson Oni"), 'Crimson_Oni', 'Oni_', 'Crimson_Oni_Root'
PAL = {
    'skin':   ('7e1720', 'a0232b', 'bb2f35', 'cf4447'),
    'deep':   ('5e1119', '7d1a22', '96242b', 'ac3238'),
    'horn':   ('6d141c', '93202a', 'b42e36', 'c8434a'),
    'horntip': ('4c0e15', '6a151d', '861f27', '9c2d34'),
    'cyan':   ('2b5f7a', '3b7c98', '5297b1', '74b3c8'),
    'hair':   ('a39b8b', 'c2baaa', 'd9d3c5', 'ebe6da'),
    'ink':    ('1c1013', '28171a', '352022', '442b2c'),
    'eye':    ('d97a08', 'f7a814', 'ffcf33', 'fff0a0'),
    'tooth':  ('b9ab8c', 'd8ccb0', 'ece3cc', 'f9f4e6'),
    'mouth':  ('14070a', '210c10', '32141a', '4a1f26'),
    'pants':  ('1a1a19', '282826', '363532', '464540'),
    'tiger':  ('7c4314', 'a05a1b', 'bb6e24', 'cf8536'),
    'stripe': ('24140c', '332012', '43291a', '553723'),
    'sash':   ('978a74', 'b5a993', 'cdc2ad', 'dfd7c6'),
    'bead':   ('17305c', '22457c', '31609f', '5286bf'),
    'gold':   ('6f4c1c', '947029', 'b8903c', 'd6b25e'),
    'metal':  ('2a2829', '3b393a', '4e4b4c', '666263'),
    'grip':   ('241a17', '33261f', '43332a', '564337'),
    'nail':   ('1b1517', '2a2123', '3b3032', '4d4143'),
}
MATERIAL = {'skin': 'Oni_Crimson_Skin', 'deep': 'Oni_Dark_Crimson_Shadow', 'horn': 'Oni_Horn_Deep_Red', 'horntip': 'Oni_Horn_Dark_Tip', 'cyan': 'Oni_Cyan_Accent', 'hair': 'Oni_Hair_Ivory_White', 'ink': 'Oni_Tattoo_Ink', 'eye': 'Oni_Eye_Golden', 'tooth': 'Oni_Teeth_Ivory',
            'mouth': 'Oni_Mouth_Dark', 'pants': 'Oni_Trousers_Charcoal', 'tiger': 'Oni_Tiger_Cloth', 'stripe': 'Oni_Tiger_Stripe', 'sash': 'Oni_Sash_Ivory', 'bead': 'Oni_Necklace_Blue', 'gold': 'Oni_Antique_Gold', 'metal': 'Oni_Kanabo_Metal', 'grip': 'Oni_Kanabo_Grip', 'nail': 'Oni_Claws'}
GLOW = {'eye': .7}
GRAD = {}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
exec(open(BL + r"\_Kit\shapes_kit.py", encoding="utf-8").read())
SIZE = 1024
K = .0075
SIDES = ((-1, 'Right'), (1, 'Left'))
UP, F, X = V((0, 0, 1)), V((0, -1, 0)), V((1, 0, 0))


def P(dx, sx, gy):
    return V((dx * K, (sx - 310) * K, (1090 - gy) * K))


SKIN, DEEP, HORN, HAIR = tone('skin', 0, 3, 1.75, .95, .28), tone('deep', 0, 3, 1.6, .9, .25), tone('horn', 0, 3, 1.6, 1., .25), tone('hair', 0, 3, 1.75, 1.1, .35)
BSKIN = lambda i, c, n: ('skin', max(0, min(3, int(round(1.45 + 1.15 * n.z - .55 * n.y - .35 * abs(n.x) + R.uniform(-.10, .10))))))
PANTS, SASH, METAL, GRIP = tone('pants', 0, 3, 1.35, 1.3, .35), tone('sash', 0, 3, 1.9, .9, .3), tone('metal', 0, 3, 1.3, 1.2, .3), tone('grip', 0, 3, 1.4, 1., .3)
GOLD, BEAD, TOOTH, NAIL, TIGER = tone('gold', 0, 3, 1.7, 1., .3), tone('bead', 0, 3, 1.6, 1.2, .3), tone('tooth', 1, 3, 2.1, .7, .2), tone('nail', 0, 3, 1.4, 1., .3), tone('tiger', 0, 3, 1.6, .9, .25)

# ================================================================ painted surfaces
PAINT = []                                                   # (rectangle, rows, columns, shades [row][column][2], points, pattern)
PAINTED = {'tattoo': 'Oni_Tribal_Tattoos', 'tigerpaint': 'Oni_Tiger_Pattern'}
SS = 2                                                       # samples per pixel and side


def painted(part, grid_, rect, key, pattern, col, centre=None):
    """surface from a grid of points [row][column] (the last column closes the turn), whose image is drawn in rect (x, y, width, height)
    by pattern(u, v, points) -> colour name index; each facet keeps its own shade. centre: list of points inside, one per row, to turn the faces out"""
    nr, nc = len(grid_) - 1, len(grid_[0]) - 1
    x0, y0, w, h = rect
    uv = lambda i, j: ((x0 + 2 + (w - 4) * j / nc) / SIZE, (y0 + 2 + (h - 4) * i / nr) / SIZE)
    sh = np.zeros((nr, nc, 2), int)
    verts, faces, cols = [p for r in grid_ for p in r], [], []
    m = nc + 1
    for i in range(nr):
        for j in range(nc):
            for t, c in enumerate((((i, j), (i, j + 1), (i + 1, j + 1)), ((i, j), (i + 1, j + 1), (i + 1, j)))):
                q = [grid_[a][b] for a, b in c]
                n = (q[1] - q[0]).cross(q[2] - q[0])
                if n.length < 1e-9:
                    continue
                n.normalize()
                ce = sum(q, V()) / 3
                if n.dot(ce - (centre[i] + centre[i + 1]) / 2) < 0:
                    n, c = -n, c[::-1]
                sh[i, j, t] = col(0, ce, n)[1]
                faces.append([a * m + b for a, b in c])
                cols.append((key, [uv(a, b) for a, b in c]))
    part.raw(verts, faces, cols)
    PAINT.append((rect, nr, nc, sh, np.array([[list(p) for p in r] for r in grid_]), pattern))


def draw(base):
    for (x0, y0, w, h), nr, nc, sh, pts, pattern in PAINT:
        W, H = w * SS, h * SS
        u = np.clip(((np.arange(W) + .5) / SS - 2) / (w - 4), 0, 1 - 1e-6)
        v = np.clip(((np.arange(H) + .5) / SS - 2) / (h - 4), 0, 1 - 1e-6)
        U, Q = np.meshgrid(u, v)
        a, b = U * nc, Q * nr
        j, i = a.astype(int), b.astype(int)
        fx, fy = (a - j)[..., None], (b - i)[..., None]
        p = (pts[i, j] * (1 - fx) + pts[i, j + 1] * fx) * (1 - fy) + (pts[i + 1, j] * (1 - fx) + pts[i + 1, j + 1] * fx) * fy
        s = sh[i, j, (fy[..., 0] > fx[..., 0]).astype(int)]
        names, idx = pattern(U, Q, p)
        table = np.array([[rgb(c) for c in PAL[n]] for n in names])
        c = table[idx, s]
        base[y0:y0 + h, x0:x0 + w, :3] = c.reshape(h, SS, w, SS, 3).mean((1, 3))


kit_materials, kit_uv = make_materials, uv_of


def make_materials():
    keys = list(PAL)
    base, glow = np.zeros((SIZE, SIZE, 4), np.float32), np.zeros((SIZE, SIZE, 4), np.float32)
    base[..., 3] = glow[..., 3] = 1
    for i, k in enumerate(keys):
        r, c = divmod(i, 4)
        for s in range(4):
            x = (c * 4 + s) * CELL
            base[r * CELL:(r + 1) * CELL, x:x + CELL, :3] = rgb(PAL[k][s]) * (1 - .45 * GLOW.get(k, 0))
            glow[r * CELL:(r + 1) * CELL, x:x + CELL, :3] = rgb(PAL[k][s]) * GLOW.get(k, 0)
    draw(base)
    imgs = []
    for n, a in (('Palette', base), ('Glow', glow)):
        im = bpy.data.images.new(PRE + n, SIZE, SIZE)
        im.pixels.foreach_set(a.ravel())
        im.filepath_raw, im.file_format = os.path.join(OUT, '%s_%s.png' % (NAME, n)), 'PNG'
        im.save()
        im.pack()
        imgs.append(im)
    for n in list(MATERIAL.values()) + list(PAINTED.values()):
        m = bpy.data.materials.new(n)
        if not m.node_tree:
            m.use_nodes = True
        nt = m.node_tree
        b = next(x for x in nt.nodes if x.type == 'BSDF_PRINCIPLED')
        for im, sock, y in ((imgs[0], 'Base Color', 200), (imgs[1], 'Emission Color', -150)):
            q = nt.nodes.new('ShaderNodeTexImage')
            q.image, q.location, q.interpolation = im, (-350, y), 'Linear' if n in PAINTED.values() else 'Closest'
            nt.links.new(q.outputs['Color'], b.inputs[sock])
        metal = 'Gold' in n or 'Metal' in n
        b.inputs['Roughness'].default_value = .5 if metal else .8
        b.inputs['Metallic'].default_value = .3 if metal else 0
        b.inputs['Specular IOR Level'].default_value = .4 if metal else .22
        b.inputs['Emission Strength'].default_value = 1.0


def uv_of(c, n):
    if c[0] in PAINTED:
        return c[1], PAINTED[c[0]]
    r, q = divmod(list(PAL).index(c[0]), 4)
    x, y = ((q * 4 + c[1]) * CELL + 8) / SIZE, (r * CELL + 8) / SIZE
    return [(x + 3 / SIZE * cos(6.283 * k / n), y + 3 / SIZE * sin(6.283 * k / n)) for k in range(n)], MATERIAL[c[0]]


# ---------------------------------------------------------------- strokes of the patterns, in pixels of the reference
class Ink:
    """a drawing over two coordinates: 0 = skin, 1 = ink"""
    def __init__(self, s, t, period=None):
        self.s, self.t, self.period = s, t, period
        self.a = np.zeros(s.shape, int)

    def near(self, cx, cy):
        dx = self.s - cx
        if self.period:
            dx = (dx + self.period / 2) % self.period - self.period / 2
        return dx, self.t - cy

    def put(self, mask, v):
        self.a[mask] = v

    def area(self, pts, v):
        """inside of an outline"""
        x, y = self.near(sum(p[0] for p in pts) / len(pts), sum(p[1] for p in pts) / len(pts))
        cx, cy = sum(p[0] for p in pts) / len(pts), sum(p[1] for p in pts) / len(pts)
        q = [(a[0] - cx, a[1] - cy) for a in smooth([(p[0], p[1], 0) for p in pts + pts[:1]], 5)]
        ins = np.zeros(self.s.shape, bool)
        for (x0, y0), (x1, y1) in zip(q, q[1:]):
            c = (y0 > y) != (y1 > y)
            with np.errstate(divide='ignore', invalid='ignore'):
                ins ^= c & (x < (x1 - x0) * (y - y0) / ((y1 - y0) or 1e-9) + x0)
        self.put(ins, v)

    def line(self, pts, w, v=0, ends=(.35, .15)):
        """curved stroke that narrows at both ends"""
        cx, cy = pts[0]
        x, y = self.near(cx, cy)
        q = [(a[0] - cx, a[1] - cy) for a in smooth([(p[0], p[1], 0) for p in pts], 7)]
        m = np.zeros(self.s.shape, bool)
        N = len(q) - 1
        for i in range(N):
            (x0, y0), (x1, y1) = q[i], q[i + 1]
            box_ = (x > min(x0, x1) - w) & (x < max(x0, x1) + w) & (y > min(y0, y1) - w) & (y < max(y0, y1) + w)
            if not box_.any():
                continue
            a, b = x[box_], y[box_]
            L = (x1 - x0) ** 2 + (y1 - y0) ** 2 + 1e-9
            k = np.clip(((a - x0) * (x1 - x0) + (b - y0) * (y1 - y0)) / L, 0, 1)
            z = (i + k) / N
            ww = w * .52 * np.minimum(1, np.minimum(ends[0] + z * 5, ends[1] + (1 - z) * 5))
            m[box_] |= np.hypot(a - x0 - (x1 - x0) * k, b - y0 - (y1 - y0) * k) < ww
        self.put(m, v)

    def spiral(self, cx, cy, r, w, d=1, rot=0., turns=1.6, tail=None):
        q = []
        for i in range(15):
            z = i / 14
            a = rad(rot) + d * 2 * pi * turns * z
            q.append((cx + cos(a) * r * (.10 + .90 * z), cy + sin(a) * r * (.10 + .90 * z)))
        self.line(q + list(tail or ()), w, 0, (.9, .3))

    def flower(self, cx, cy, r, rot=0.):
        x, y = self.near(cx, cy)
        d, a = np.hypot(x, y), np.arctan2(y, x) - rad(rot)
        z = np.abs(np.cos(2.5 * a))
        R_ = r * (.62 + .38 * z ** .55)
        self.put(d < R_ + 5, 1)
        self.put(d < R_, 0)
        g = (a + pi / 5 + .35 * (d / r) + pi / 5) % (2 * pi / 5) - pi / 5         # lines that bend from the middle to the notches
        self.put((d < R_) & (d > r * .10) & (np.abs(np.sin(g) * d) < 1.7), 1)
        self.put(np.abs(d - r * .17) < 1.4, 1)

    def tomoe(self, cx, cy, r):
        x, y = self.near(cx, cy)
        d = np.hypot(x, y)
        self.put(d < r + 7, 0)
        self.put(d < r, 1)
        for k in range(3):
            a = 2 * pi * k / 3 - .5
            hx, hy = cos(a) * r * .42, sin(a) * r * .42
            self.put(np.hypot(x - hx, y - hy) < r * .27, 0)
            q = [(cx + cos(a + .9 * z) * r * (.42 + .42 * z ** .7), cy + sin(a + .9 * z) * r * (.42 + .42 * z ** .7)) for z in (0, .25, .5, .75, 1, 1.35)]
            self.line(q, r * .34, 0, (1, .02))


# ================================================================ torso
BODY = [(320, 58, 236, 366), (334, 104, 224, 396), (350, 140, 206, 414), (372, 157, 189, 425), (396, 162, 178, 431), (420, 162, 169, 434), (442, 160, 166, 433), (456, 159, 184, 431), (476, 157, 158, 428), (504, 164, 132, 424), (534, 171, 117, 418), (564, 175, 109, 412), (594, 174, 110, 408), (622, 168, 120, 406), (648, 158, 136, 404), (672, 150, 152, 400)]
size = lambda gy: [float(np.interp(gy, [r[0] for r in BODY], [r[i] for r in BODY])) for i in (1, 2, 3)]
YC = 305


def body(deg, gy, out=0.):
    """point of the skin; deg: 0 in front, 90 on the creature's left"""
    w, f, b = size(gy)
    a, c = sq(rad(deg), .84)[::-1]
    return P(a * (w + out), YC - c * (YC - f + out) if c > 0 else YC - c * (b - YC + out), gy)


def chest(deg, gy):
    """the skin with chest muscles, shoulder blades and spine"""
    p = body(deg, gy)
    x, fr_ = abs(p.x / K), cos(rad(deg))
    if fr_ > .1:
        k = min(1, max(0, (gy - 395) / 35)) * min(1, max(0, (482 - gy) / 16))
        p.z -= k * K * float(np.interp(x, (0, 35, 95, 130, 160), (-14, 2, 16, 9, -4)))       # the lower edge of the chest hangs outwards
        g = min(1, max(0, (gy - 350) / 40)) * min(1, max(0, (470 - gy) / 12))
        p.y += g * K * float(np.interp(x, (0, 18, 60, 105, 150), (22, 2, -17, -13, 2)))
        if gy > 480:
            p.y += K * float(np.interp(gy, (480, 505, 560), (9, 4, 0))) * float(np.interp(x, (0, 30), (1, 0)))
    elif fr_ < -.1:
        g = min(1, max(0, (gy - 335) / 30)) * min(1, max(0, (600 - gy) / 80))
        p.y += g * K * float(np.interp(x, (0, 20, 70, 115, 155), (-20, -4, 10, 6, -4)))
    return p


NC = 30
AN = [180 + 360 * k / NC for k in range(NC + 1)]
HALF = lambda j: 180 / NC * (j % 2)                          # every other row turns half a facet: triangles instead of squares
EMPTIES.append(('Anim_Corpo', P(0, 310, 700), ROOT))
HP = Part('Hips', 'Main_Body', P(0, 310, 700), 'Anim_Corpo')
BE = Part('Belly', 'Belly', P(0, 330, 640), 'Hips')
UT = Part('Upper_Torso', 'Upper_Torso', P(0, 330, 500), 'Belly')


def chest_ink(u, v, p):
    x, g, y = np.abs(p[..., 0]) / K, 1090 - p[..., 2] / K, p[..., 1] / K + 310
    front = y < 318
    a = Ink(x, g)
    a.area([(72, 392), (84, 362), (104, 338), (140, 322), (190, 330), (200, 430), (160, 428), (128, 436), (92, 424)], 1)
    a.line([(70, 372), (86, 372), (100, 352), (92, 336)], 7)
    a.flower(150, 366, 31, 20)
    a.spiral(108, 408, 20, 7, -1, 40, 1.5, [(140, 400), (170, 404)])
    a.line([(84, 398), (90, 380), (108, 374), (122, 384)], 6)
    b = Ink(x, g)
    b.area([(70, 350), (110, 324), (190, 326), (196, 460), (158, 452), (126, 440), (96, 412), (84, 380)], 1)      # behind the shoulders
    b.line([(104, 372), (130, 368), (150, 350), (160, 328)], 7)
    b.line([(122, 398), (146, 390), (164, 366), (172, 340)], 7)
    b.line([(140, 420), (160, 408), (176, 384)], 6)
    b.spiral(112, 392, 17, 6, 1, 0, 1.5)
    b.line([(96, 420), (126, 424), (150, 438), (180, 440)], 6)
    return ('skin', 'ink'), np.where(front, a.a, b.a)


ur = [320, 334, 350, 372, 396, 420, 442, 456, 476]
G_ = [[chest(a, g) for a in AN] for g in ur]
painted(UT, G_, (0, 100, 1024, 256), 'tattoo', chest_ink, BSKIN, [P(0, 305, g) for g in ur])
loft(UT, [[chest(a, 476) for a in AN[:-1]], [body(a, 500, -30) for a in AN[:-1]]], SKIN, (False, True))         # goes on inside the belly
bl = [476, 504, 534, 564, 594, 622, 648, 672]
loft(BE, [[chest(a + HALF(j), g) for a in AN[:-1]] for j, g in enumerate(bl)], BSKIN, (True, False))
loft(HP, [[body(a, 655, -6) for a in AN[:-1:2]], [body(a, 672, 4) for a in AN[:-1:2]], [P(sin(rad(a)) * 165, 308 - cos(rad(a)) * 120, 740) for a in AN[:-1:2]], [P(sin(rad(a)) * 120, 308 - cos(rad(a)) * 95, 800) for a in AN[:-1:2]]], PANTS)
loft(UT, [[P(sin(2 * pi * k / 14) * w, c - cos(2 * pi * k / 14) * d, g) for k in range(14)] for g, w, c, d in ((286, 52, 300, 62), (306, 57, 299, 66), (326, 66, 300, 74), (344, 84, 302, 82))], SKIN)      # neck


def patch(part, target, c, d, outline, col, lift=.03, sink=.05, up=UP, rings=(0, .5, 1)):
    """mark with any outline laid over the surface of target, seen from the direction d"""
    d = V(d).normalized()
    a = up.cross(d).normalized()
    b = d.cross(a)
    t = BVHTree.FromPolygons([tuple(v) for v in target.v], target.f)
    n = len(outline)
    m = V((sum(q[0] for q in outline) / n, sum(q[1] for q in outline) / n))

    def at(x, y, l):
        o = V(c) + a * x + b * y
        q = t.ray_cast(o + d * 4, -d)
        return (q[0] if q[0] else o) + d * l
    mid = lambda q, k: (m.x + (q[0] - m.x) * k, m.y + (q[1] - m.y) * k)
    v = [at(m.x, m.y, lift)] + [at(*mid(q, k), lift) for k in rings[1:] for q in outline] + [at(*q, -sink) for q in outline]
    f = [[0, 1 + k, 1 + (k + 1) % n] for k in range(n)]
    for j in range(len(rings) - 1):
        f += [[1 + j * n + k, 1 + j * n + n + k, 1 + j * n + n + (k + 1) % n, 1 + j * n + (k + 1) % n] for k in range(n)]
    f.append([1 + (len(rings) - 1) * n + k for k in range(n)])
    part.solid(v, f, col)


oval = lambda rx, ry, n=8: [(cos(2 * pi * (k + .5) / n) * rx * K, sin(2 * pi * (k + .5) / n) * ry * K) for k in range(n)]
for s, _ in SIDES:
    patch(UT, UT, P(s * 114, 200, 447), (s * .35, -1, 0), oval(8, 7), ('deep', 2), .02)
patch(BE, BE, P(0, 150, 598), F, [(x * K, y * K) for x, y in ((-15, 2), (-6, 7), (6, 7), (15, 2), (8, -5), (-8, -5))], ('deep', 0), .012)
patch(BE, BE, P(0, 150, 598), F, [(x * K, y * K) for x, y in ((-20, 5), (-8, 12), (8, 12), (20, 5), (8, 8), (-8, 8))], ('skin', 3), .02)


# ================================================================ arms
def arm(part, pts, rows, up, side, rect, key_t, pattern, n=14, p=.92):
    """painted limb. rows: (place, half depth, half width). Turn 0 looks along up, 90 to the outside. key_t: places of its start and end along the arm, in pixels"""
    c = Curve(pts, up, 8)
    g, ce = [], []
    for x, h, w in rows:
        o, t, u, e = c.at(x)
        e = e if e.x * side + (.3 * e.z if abs(e.x) < .3 else 0) > 0 else -e
        r = []
        for k in range(n + 1):
            a, b = sq(rad(180 + 360 * k / n), p)
            r.append(o + u * a * h * K + e * b * w * K)
        g.append(r)
        ce.append(o)
    xs = [r[0] for r in rows]

    def pat(U, Q, q):
        x = np.interp(Q * (len(rows) - 1), range(len(rows)), xs)
        return pattern(180 + 360 * U, key_t[0] + (key_t[1] - key_t[0]) * x)
    painted(part, g, rect, 'tattoo', pat, SKIN, ce)
    for r, o in ((g[0], ce[0]), (g[-1], ce[-1])):
        part.solid(r[:-1] + [o], [[k, (k + 1) % n, n] for k in range(n)], ('skin', 1))
    return c


TURN = 400.                                                  # one turn of the arm, in pixels of the drawing


def upper_ink(deg, t):
    """0 in front, 100 outside, 200 behind, 300 inside; t = 60 on top of the shoulder, 232 at the elbow"""
    a = Ink(deg / 360 * TURN % TURN, t, TURN)
    a.put(t < 400, 1)
    a.area([(178, 170), (215, 158), (262, 168), (300, 190), (300, 262), (250, 262), (205, 232), (178, 205)], 0)       # bare skin behind and inside the elbow
    a.area([(338, 186), (372, 176), (398, 196), (404, 240), (380, 262), (330, 262), (318, 220)], 0)
    a.tomoe(100, 92, 40)
    a.flower(26, 112, 31, 10)
    a.flower(192, 130, 31, 0)
    a.flower(64, 186, 31, 30)
    a.flower(8, 190, 28, 50)
    a.line([(150, 52), (166, 80), (160, 116), (146, 142), (120, 154)], 7)
    a.line([(172, 50), (194, 74), (222, 84), (252, 74)], 7)
    a.line([(236, 108), (262, 118), (284, 146), (290, 174)], 7)
    a.line([(50, 58), (40, 80), (56, 132), (82, 146), (110, 150)], 6)
    a.spiral(128, 190, 20, 7, 1, 0, 1.5, [(146, 214), (120, 236), (88, 232)])
    a.spiral(340, 122, 24, 7, -1, 90, 1.6, [(322, 160), (296, 150)])
    a.line([(34, 154), (30, 170), (38, 216), (70, 232)], 6)
    a.line([(380, 70), (366, 96), (384, 140), (398, 160)], 6)
    return ('skin', 'ink'), a.a


def fore_ink(deg, t):
    """t from 225 at the elbow to 385 at the wrist"""
    a = Ink(deg / 360 * TURN % TURN, t, TURN)
    a.put((t > 236 + 9 * np.sin(deg / 360 * 2 * pi * 3)) & (t < 372), 1)
    a.area([(200, 215), (232, 236), (250, 268), (238, 300), (212, 282), (196, 250)], 0)
    a.flower(20, 276, 33, 15)
    a.flower(106, 268, 32, 40)
    a.spiral(64, 332, 20, 7, 1, 0, 1.6, [(84, 352), (118, 352), (140, 330)])
    a.spiral(152, 306, 21, 7, -1, 180, 1.5, [(180, 296), (198, 318), (190, 350)])
    a.spiral(338, 318, 25, 7, 1, 90, 1.6, [(320, 350), (290, 346)])
    a.line([(62, 238), (70, 262), (62, 296), (40, 316), (14, 322)], 7)
    a.line([(150, 240), (146, 262), (156, 276), (184, 280)], 7)
    a.line([(222, 316), (246, 330), (276, 320), (300, 286), (330, 268), (372, 270)], 7)
    a.line([(100, 306), (112, 322), (106, 334)], 7)
    a.line([(0, 344), (24, 356), (44, 354)], 6)
    a.put(np.abs(t - 361) < 3, 0)
    return ('skin', 'ink'), a.a


SH, EL, WR = {}, {}, {}
for s, side in SIDES:
    x0 = 0 if s > 0 else 388
    SH[s] = P(s * 172, 350, 372)
    EL[s] = P(238, 382, 512) if s > 0 else P(-248, 350, 520)
    WR[s] = P(279, 336, 644) if s > 0 else P(-287, 194, 522)
    U = Part('UpperArm_' + side, 'Arm_' + side, SH[s], 'Upper_Torso')
    e = EL[s]
    k = e - SH[s]
    arm(U, [P(s * 98, 336, 354), P(s * 170, 346, 360), SH[s].lerp(e, .45) + V((s * .10, 0, .10)), e], [(0, 48, 36), (.14, 68, 50), (.27, 78, 62), (.40, 81, 71), (.54, 76, 69), (.68, 68, 62), (.84, 61, 57), (1.0, 57, 55), (1.10, 40, 38)],
        F, s, (x0, 604, 384, 210), (0, 232), upper_ink)
    L = Part('Forearm_' + side, 'Arm_' + side, e, U.name)
    w = WR[s]
    arm(L, [e - (w - e).normalized() * .10, e.lerp(w, .45) + V((s * .05, .04 if s > 0 else 0, 0 if s > 0 else -.05)), w], [(0, 40, 36), (.07, 57, 54), (.24, 67, 62), (.42, 66, 62), (.62, 59, 56), (.82, 50, 47), (1, 45, 42)],
        F if s > 0 else UP, s, (x0, 818, 384, 200), (222, 388), fore_ink)


def finger(part, pts, r, nail=True, n=7, cl=16):
    """two knuckles, a blunt end and a dark claw"""
    c = Curve(pts, (.02, .03, 1) if abs((V(pts[1]) - V(pts[0])).normalized().z) < .8 else F, 5)
    r *= K
    tube(part, c, [(0, r * .85, r * .9), (.14, r * 1.02, r * 1.04), (.44, r * .92, r * .95), (.54, r * 1.02, r), (.86, r * .84, r * .84), (1, r * .48, r * .5)], SKIN, n)
    if nail:
        o, t, u, e = c.at(.93)
        out = (V(pts[0]) + V(pts[-1])) / 2 - V(pts[len(pts) // 2])
        out = -(out - t * out.dot(t))
        out = out.normalized() if out.length > 1e-3 else u
        spike(part, o + out * r * .45 - t * r * .5, o + t * cl * K + out * r * .15, r * .62, r * .42, out, NAIL)


HL = Part('Hand_Left', 'Hand_Left', WR[1], 'Forearm_Left')
hull(HL, [P(*q) for q in ((258, 300, 634), (300, 300, 634), (304, 372, 640), (262, 374, 640), (256, 268, 668), (308, 262, 676), (314, 366, 676), (258, 376, 676), (262, 256, 718), (312, 254, 718), (316, 368, 724), (268, 370, 724), (322, 312, 690))], SKIN, 5)
for i, (sx, a, b, r) in enumerate(((266, 764, 796, 18.5), (299, 770, 806, 19.5), (331, 768, 801, 19), (360, 757, 785, 16.5))):
    finger(HL, [P(292, sx, 704), P(306, sx - 3, 738), P(296, sx - 6, a), P(268, sx - 9, b)], r)
finger(HL, [P(272, 276, 672), P(254, 254, 696), P(238, 243, 722), P(232, 240, 750)], 18)
KX, KY = -291, 122                                           # the axis of the kanabo
HR = Part('Hand_Right', 'Hand_Right', WR[-1], 'Forearm_Right')
hull(HR, [P(*q) for q in ((-262, 206, 484), (-262, 206, 560), (-322, 206, 486), (-326, 206, 560), (-258, 160, 470), (-262, 158, 568), (-330, 176, 472), (-332, 174, 566), (-330, 138, 474), (-330, 138, 564), (-316, 128, 472), (-316, 128, 566), (-268, 146, 474), (-272, 146, 566))], SKIN, 5)
for i, (gy, r) in enumerate(((481, 15.5), (508, 16), (535, 15.5), (560, 14))):
    q = [P(KX + cos(rad(a)) * 38, KY + sin(rad(a)) * 37, gy + (a - 180) * .03) for a in (170, 215, 260, 305, 345)]
    finger(HR, q, r, True, 7, 9)
finger(HR, [P(-264, 168, 486), P(-250, 142, 478), P(-250, 112, 480), P(-262, 88, 486)], 14.5, True, 7, 10)

# ================================================================ kanabo
KB = Part('Kanabo_Club', 'Kanabo_Weapon', P(KX, KY, 515), 'Hand_Right')
KH = Part('Kanabo_Handle', 'Kanabo_Weapon', P(KX, KY, 515), 'Kanabo_Club')
KS = Part('Kanabo_Spikes', 'Kanabo_Weapon', P(KX, KY, 515), 'Kanabo_Club')


def octo(rows, n=8, turn=.5):
    return [[P(KX + sin(2 * pi * (k + turn) / n) * r, KY - cos(2 * pi * (k + turn) / n) * r, g) for k in range(n)] for g, r in rows]


rad_ = lambda g: float(np.interp(g, (632, 1062), (34, 46)))
loft(KB, octo([(606, 20), (610, 26), (622, 28), (626, 33), (634, 35), (700, 36.5), (780, 38.5), (860, 40.5), (940, 43), (1010, 45), (1064, 46.5), (1072, 45), (1089, 34)]), METAL)
loft(KB, octo([(284, 14), (287, 21), (302, 22), (306, 17)]), METAL)
torus(KB, P(KX, KY, 266), F, 26 * K, 5.6 * K, METAL, 14, 6)
rows, g = [], 304
while g < 612:                                               # wrapping: rings with a groove between them
    rows += [(g, 15.5), (g + 4, 18.5), (g + 15, 18.5), (g + 18, 15.5)]
    g += 19
loft(KH, octo(rows, 8), GRIP)
for i in range(7):
    g = 684 + 60 * i
    for k in range(8):
        a = 2 * pi * k / 8
        o = V((sin(a), -cos(a), 0))
        r = rad_(g) * cos(pi / 8)
        gg = g + (0 if k % 2 == 0 else 30)
        if gg > 1052:
            continue
        c = P(KX, KY, gg) + o * (rad_(gg) * cos(pi / 8) - 2) * K
        e = V((-o.y, o.x, 0))
        w = 12.5 if k % 2 == 0 else 10
        v = [c + e * w * K + UP * w * K, c - e * w * K + UP * w * K, c - e * w * K - UP * w * K, c + e * w * K - UP * w * K, c + o * 21 * K]
        KS.solid(v, [[0, 1, 4], [1, 2, 4], [2, 3, 4], [3, 0, 4], [3, 2, 1, 0]], tone('metal', 0, 3, 1.9, 1.4, .3))

# ================================================================ legs and feet
for s, side in SIDES:
    TH = Part('Thigh_' + side, 'Trousers', P(s * 92, 312, 752), 'Hips')
    z = random.Random(5)

    def folds(part, rows, n=12):
        """baggy cloth: rings whose corners go in and out"""
        rr = []
        for j, (g, x, w, y, d) in enumerate(rows):
            r = []
            for k in range(n):
                a, b = sq(2 * pi * (k + .5 * (j % 2)) / n, .9)
                q = z.uniform(.93, 1.05)
                r.append(P(s * (x + b * w * q), y - a * d * q, g + z.uniform(-7, 7)))
            rr.append(r)
        loft(part, rr, PANTS)
    folds(TH, [(728, 84, 66, 308, 84), (768, 98, 82, 306, 100), (808, 110, 84, 304, 104), (846, 117, 86, 302, 106), (872, 119, 84, 304, 104), (892, 120, 66, 306, 84)])
    SN = Part('Shin_' + side, 'Trousers', P(s * 119, 308, 868), TH.name)
    folds(SN, [(838, 118, 74, 304, 92), (868, 120, 87, 303, 107), (894, 122, 89, 305, 106), (918, 122, 82, 311, 95), (938, 122, 68, 318, 78), (954, 122, 54, 324, 62)])
    rows = []
    for g in (948, 963, 978, 993):                           # ribbed cuff
        rows += [(g, 46), (g + 3, 53 - (g - 948) * .07), (g + 12, 52 - (g - 948) * .07), (g + 14, 46)]
    loft(SN, [[P(s * (122 + sin(2 * pi * k / 12) * r), 326 - cos(2 * pi * k / 12) * r * 1.08, g + 3 * sin(2 * pi * k / 12 + j // 4 * 2)) for k in range(12)] for j, (g, r) in enumerate(rows)], PANTS)
    FT = Part('Foot_' + side, 'Feet', P(s * 122, 328, 1012), SN.name)
    d = V((s * .30, -1, 0)).normalized()
    e = V((-d.y * s, d.x * s, 0)) if False else V((abs(d.y) * s, abs(d.x), 0))        # outwards
    o = P(s * 122, 330, 1090)
    q = lambda l, w, h: o + d * l * K + e * w * K + UP * h * K
    hull(FT, [q(*v) for v in ((-24, -32, 104), (-24, 30, 104), (24, 30, 104), (24, -32, 104), (-34, -18, 100), (-34, 18, 100), (-46, -30, 40), (-46, 28, 40), (34, -34, 62), (34, 28, 58), (-54, -16, 20), (-54, 16, 20))], SKIN, 5)      # ankle
    hull(FT, [q(*v) for v in ((-54, -32, 0), (-54, 30, 0), (-60, -18, 24), (-60, 18, 24), (0, -44, 0), (0, 42, 0), (-10, -44, 34), (-10, 42, 32), (30, -42, 62), (30, 24, 58), (100, -52, 0), (88, 56, 0), (98, -52, 28), (86, 56, 22), (76, -26, 48), (74, 18, 40))], SKIN, 5)
    for l, w, r, h in ((138, -36, 21, 34), (138, -5, 15.5, 27), (131, 17, 14.5, 25), (121, 37, 14, 23), (108, 55, 13, 21)):
        tube(FT, Curve([q(l - 48, w * .92, h * .75), q(l - 16, w, h * .62), q(l, w * 1.02, h * .42)], UP, 4), [(0, h * .55 * K, r * .9 * K), (.45, h * .62 * K, r * K), (.8, h * .5 * K, r * K), (1, h * .26 * K, r * .62 * K)], SKIN, 8)
        hull(FT, [q(l + a, w * 1.02 + b * r * .62, c) for a, b, c in ((-5, -.8, h * .80), (-5, .8, h * .80), (5, -.8, h * .56), (5, .8, h * .56), (9, 0, h * .34), (-3, 0, h * .90), (3, -.6, h * .36), (3, .6, h * .36))], NAIL, 3)

# ================================================================ tiger cloth
FW = lambda a: max(0., cos(rad(a))) ** 1.4                   # 1 in front, 0 from the sides back


def waist(deg, gy, out=0., flare=0.):
    """the cloth: over the body above, wider below"""
    f = max(0, (gy - 650) / 160)
    w, fr_, b = size(min(gy, 650))
    a, c = sq(rad(deg), .84)[::-1]
    w, fr_, b = w + 8 + 42 * f + out, fr_ + 12 * f - out, b + 34 * f + out
    return P(a * w, YC - c * (YC - fr_) if c > 0 else YC - c * (b - YC), gy)


GARM = Part('Tiger_Waistband', 'Tiger_Waist_Garment', P(0, 310, 650), 'Hips')
n, G0 = 36, []
z = random.Random(3)
jag = [z.uniform(-5, 5) for _ in range(n)]
for l, g, o in ((-3, 30, 0), (6, -4, 1), (15, -8, 1), (13, 14, .4), (9, 60, 0)):
    G0.append([waist(360 * k / n, 600 + 46 * FW(360 * k / n) + g + jag[k] * o, l) for k in range(n)])
loft(GARM, G0, lambda i, c, nn: ('stripe', 1) if (i % n) % 5 == 1 and i // n in (1, 2, 3) else TIGER(i, c, nn))


def tiger(s, t, edge, z, rows_, wide, seed):
    """stripes: long lenses with a wave, thicker in the middle; edge = distance to the lower rim, which is bare hide"""
    a = np.zeros(s.shape, int)
    q = random.Random(seed)
    for r in range(rows_):
        c = z[0] + q.uniform(0, 60) + (r % 2) * 45
        while c < z[1]:
            L, th, sl = q.uniform(50, 84), q.uniform(8, 12), q.uniform(-.28, .28)
            y0 = r * wide + q.uniform(-6, 6) + 12
            x = (s - c) / L
            m = np.abs(x) < 1
            y = t - y0 - sl * (s - c) - 9 * np.sin(x * 3.6 + r)
            a[m & (np.abs(y) < th * (1 - np.minimum(1, np.abs(x)) ** 1.7) * (1 + .25 * np.sin(x * 9)))] = 1
            c += L * 2 + q.uniform(-14, 10)
    a[edge < 13 + 4 * np.sin(s * .16) + 3 * np.sin(s * .37)] = 2
    return ('tiger', 'stripe', 'tooth'), a


def cloth(part, pts, rect, pattern, th=.05, col=TIGER):
    """painted outside, plain inside, with a rim"""
    nr, nc = len(pts), len(pts[0])
    mid = P(0, 310, 740)
    ce = [V((mid.x, mid.y, r[0].z)) for r in pts]
    painted(part, pts, rect, 'tigerpaint', pattern, col, ce)
    inn = []
    for r in pts:
        row = []
        for p in r:
            d = V((p.x - mid.x, p.y - mid.y, 0)).normalized()
            row.append(p - d * th)
        inn.append(row)
    m = nr * nc
    v = [p for r in pts for p in r] + [p for r in inn for p in r]
    f = [[m + i * nc + j, m + i * nc + j + 1, m + (i + 1) * nc + j + 1, m + (i + 1) * nc + j] for i in range(nr - 1) for j in range(nc - 1)]
    rim = [(nr - 1) * nc + j for j in range(nc)]
    f2 = [[a, b, b + m, a + m] for a, b in zip(rim, rim[1:])]
    for j in (0, nc - 1):
        f2 += [[i * nc + j, (i + 1) * nc + j, (i + 1) * nc + j + m, i * nc + j + m] for i in range(nr - 1)]
    used = lambda fs: None
    part.raw(v, f[:], [('tiger', 0)] * len(f))
    part.raw(v, f2, [('tooth', 1)] * len(f2))


SK = Part('Tiger_Skirt', 'Tiger_Waist_Garment', P(0, 310, 670), 'Hips')
A0, A1, NS = 34, 326, 44
low = []
z = random.Random(11)
for k in range(NS + 1):
    a = A0 + (A1 - A0) * k / NS
    b = float(np.interp(min(a, 360 - a), (34, 48, 70, 95, 130, 160, 180), (752, 786, 808, 806, 812, 826, 846)))
    low.append(b + ((13 if k % 2 else -11) + z.uniform(-5, 5)) * (.4 if k in (0, NS) else 1))
rows = []
for j in range(6):
    r = []
    for k in range(NS + 1):
        a = A0 + (A1 - A0) * k / NS
        top = 640 + 34 * FW(a)
        g = top + (low[k] - top) * j / 5
        r.append(waist(a, g, 5 + (2.5 if k % 4 in (1, 2) else -2) * j / 5 * 1.6))
    rows.append(r)


def skirt_ink(u, v, p):
    g = 1090 - p[..., 2] / K
    k = u * NS
    lo = np.interp(k, range(NS + 1), low)
    return tiger(u * 1150, g - 660, (lo - g), (0, 1150), 5, 38, 21)


cloth(SK, rows, (0, 360, 1024, 240), skirt_ink)
AP = Part('Tiger_Apron', 'Tiger_Waist_Garment', P(0, 150, 690), 'Hips')
NA = 12
lowa = [842, 868, 850, 884, 868, 902, 922, 900, 872, 886, 848, 866, 838]
rows = []
for j in range(8):
    r = []
    for k in range(NA + 1):
        q = k / NA * 2 - 1
        g = 672 + (lowa[k] - 672) * j / 7
        w = float(np.interp(j / 7, (0, 1), (90, 80)))
        r.append(P(q * w, 144 + 20 * q * q + 14 * j / 7 + (3 if k % 3 == 1 else -2) * j / 7, g))
    rows.append(r)
cloth(AP, rows, (780, 604, 240, 300), lambda u, v, p: tiger(p[..., 0] / K + 90, 1090 - p[..., 2] / K - 690, np.interp(u * NA, range(NA + 1), lowa) - (1090 - p[..., 2] / K), (-40, 220), 6, 38, 8))


# ================================================================ ivory sash
def belt(part, g0, sag, h, out, tilt=0., n=36, seed=0):
    """wide band round the cloth, lower in front"""
    rr = []
    for l, y in ((-6, -.5), (out * .8, -.46), (out, -.1), (out * .92, .3), (out * .55, .5), (-6, .5)):
        rr.append([waist(360 * k / n, g0 + sag * FW(360 * k / n) + tilt * sin(rad(360 * k / n)) + y * h, l) for k in range(n)])
    loft(part, rr, SASH, (False, False))


SA = Part('Sash_Band', 'Ivory_Sash', P(0, 310, 660), 'Hips')
belt(SA, 634, 36, 42, 19, 6)
belt(SA, 654, 36, 38, 16, -9)
KN = Part('Sash_Knot', 'Ivory_Sash', P(0, 120, 684), 'Hips')
FS = waist(0, 684, 16).y / K + 310
hull(KN, [P(x, FS + y, g) for x, y, g in ((-24, -8, 660), (22, -8, 657), (34, -10, 676), (30, -14, 697), (6, -20, 708), (-22, -14, 702), (-34, -10, 682), (0, -26, 676), (-8, -24, 692), (0, 12, 664), (-28, 12, 692), (28, 12, 690), (12, -22, 664))], SASH, 4)
for s in (-1, 1):
    hull(KN, [P(s * x, FS + y, g) for x, y, g in ((18, -12, 662), (18, -14, 696), (58, -4, 664), (66, 2, 682), (56, -4, 700), (40, -14, 680), (18, 8, 664), (60, 14, 682), (18, 8, 696))], SASH, 4)


def strip(name, pts, w, th=.05):
    """hanging piece of cloth along points, flat to the front"""
    q = Part(name, 'Ivory_Sash', pts[0], 'Hips')
    c = Curve(pts, F, 5)
    rr = []
    for i in range(6):
        o, t, u, e = c.at(i / 5)
        a = w * K * (.72 + .28 * i / 5)
        k = .10 if i == 5 else 0
        rr.append([o - e * a - t * k, o - e * a * .3 + u * th * 1.6, o + e * a + t * k, o + e * a - u * th + t * k, o - e * a - u * th - t * k])
    loft(q, rr, SASH)


strip('Sash_Strip_Right', [P(-14, FS - 14, 694), P(-34, FS - 12, 738), P(-46, FS - 6, 782), P(-54, FS + 2, 824)], 21)
strip('Sash_Strip_Left', [P(16, FS - 14, 694), P(38, FS - 12, 738), P(50, FS - 6, 782), P(58, FS + 2, 820)], 21)
for s, side in SIDES:                                        # folded paper streamers
    q = Part('Shide_' + side, 'Ivory_Sash', P(s * 112, 180, 676), 'Hips')
    for i, (x, g) in enumerate(((112, 706), (123, 752), (134, 798))):
        a = float(np.degrees(np.arctan2(x / 190, .70)))
        d = V((s * .52, -.85, 0)).normalized()
        c, nn = ray(SK, P(s * x, 60, min(g, 750)), (0, 1, 0))
        if not c:
            c = P(s * x, 178, g)
        c = V((c.x, c.y, (1090 - g) * K)) + d * (.09 + .02 * i)
        e = V((-d.y, d.x, 0)) * s                            # outwards along the cloth
        o = [c + e * u * K + UP * v * K for u, v in ((-24, 12), (6, 31), (24, -10), (-6, -30))] if i % 2 == 0 else [c + e * u * K + UP * v * K for u, v in ((-26, 8), (4, 30), (26, -8), (-4, -30))]
        panel(q, o, .045, d, SASH)

# ================================================================ head
HD = Part('Head', 'Head', P(0, 300, 305), 'Upper_Torso')


def face(gy, w, f, b, p=.78, n=20):
    r = []
    for k in range(n):
        a, c = sq(2 * pi * k / n, p)[::-1]
        r.append(P(a * w, 285 - c * (285 - f) if c > 0 else 285 - c * (b - 285), gy))
    return r


loft(HD, [face(*q) for q in ((144, 28, 240, 330), (156, 46, 218, 350), (174, 58, 204, 362), (196, 64, 200, 366), (214, 66, 206, 366), (236, 68, 204, 362), (258, 66, 206, 354), (282, 60, 212, 340), (304, 50, 222, 322), (312, 36, 236, 308))], SKIN)


def both(part, pts, col, flat=3):
    for s in (-1, 1):
        hull(part, [P(s * a, b, c) for a, b, c in pts], col, flat)


FC = Part('Face_Planes', 'Face', HD.origin, 'Head')
hull(FC, [P(s * a, b, c) for s in (-1, 1) for a, b, c in ((8, 194, 204), (10, 200, 184), (7, 183, 226), (12, 176, 240), (8, 173, 248), (23, 186, 249), (20, 184, 257), (6, 178, 258), (16, 200, 220), (27, 200, 252), (0, 171, 244))], SKIN, 3)       # nose
for s in (-1, 1):
    hull(FC, [P(s * a, b, c) for a, b, c in ((9, 179, 257), (17, 182, 257), (12, 178, 251), (17, 184, 252), (12, 190, 258))], ('deep', 0), 2)       # nostrils
both(FC, ((24, 194, 236), (40, 190, 232), (60, 204, 230), (68, 222, 236), (66, 222, 252), (52, 198, 256), (34, 191, 248), (26, 192, 246), (50, 194, 240)), SKIN)          # cheekbones
both(FC, ((6, 184, 256), (22, 182, 250), (40, 189, 253), (56, 200, 262), (60, 212, 276), (52, 201, 276), (43, 193, 264), (26, 187, 260), (8, 184, 262), (30, 200, 262)), SKIN)      # upper lip
both(FC, ((3, 190, 204), (12, 184, 214), (34, 187, 206), (58, 202, 192), (64, 216, 184), (54, 204, 180), (30, 194, 188), (8, 194, 194), (62, 222, 194), (20, 200, 214)), SKIN)      # brow bone
hull(FC, [P(s * a, b, c) for s in (-1, 1) for a, b, c in ((4, 198, 172), (16, 200, 176), (6, 190, 196), (0, 194, 180), (12, 196, 192))], tone('skin', 1, 3, 2.3, .7, .2), 3)
MO = Part('Mouth_Inside', 'Face', HD.origin, 'Head')
hull(MO, [P(s * a, b, c) for s in (-1, 1) for a, b, c in ((10, 192, 256), (38, 196, 258), (46, 206, 270), (44, 206, 290), (20, 196, 294), (40, 240, 262), (40, 240, 290))], ('mouth', 1), 3)
JW = Part('Jaw', 'Face', P(0, 272, 274), 'Head')
hull(JW, [P(s * a, b, c) for s in (-1, 1) for a, b, c in ((8, 186, 285), (32, 189, 284), (52, 202, 277), (62, 226, 272), (62, 262, 268), (56, 262, 296), (50, 212, 303), (30, 196, 319), (12, 192, 322), (24, 216, 325), (40, 250, 318), (34, 187, 296), (10, 183, 295))], SKIN, 4)
hull(JW, [P(s * a, b, c) for s in (-1, 1) for a, b, c in ((8, 181, 287), (30, 184, 285), (47, 194, 279), (50, 200, 286), (32, 184, 294), (8, 180, 295), (20, 200, 288))], tone('deep', 1, 3, 2.4, .8, .2), 3)       # lower lip
hull(JW, [P(s * a, b, c) for s in (-1, 1) for a, b, c in ((8, 186, 304), (24, 188, 304), (26, 192, 318), (10, 188, 322), (16, 183, 311))], SKIN, 3)      # chin
TU, TD = Part('Teeth_Upper', 'Teeth', HD.origin, 'Head'), Part('Teeth_Lower', 'Teeth', JW.origin, 'Jaw')
for s in (-1, 1):
    for x, y, g0, g1, w in ((5, 184, 258, 268, 4.6), (14.5, 185, 258, 268, 4.6), (25, 187, 257, 281, 6.4)):
        spike(TU, P(s * x, y + 2, g0), P(s * x, y, g1), w * K, w * .8 * K, F, TOOTH)
    for x, y, g0, g1, w in ((0 if s > 0 else 9, 185, 289, 276, 5), (9 if s > 0 else 18, 186, 289, 275, 5), (18 if s > 0 else 27, 187, 288, 274, 5)):
        spike(TD, P(s * x, y + 2, g0), P(s * x, y, g1), w * K, w * .8 * K, F, TOOTH)
    tube(TD, Curve([P(s * 34, 187, 290), P(s * 41, 181, 273), P(s * 42, 180, 258), P(s * 38, 181, 244)], F, 5), [(0, 7.5 * K, 8.5 * K), (.3, 7.5 * K, 8.5 * K), (.65, 5 * K, 6 * K), (1, .6 * K, .6 * K)], TOOTH, 7)       # tusks
for s, side in SIDES:
    d = V((s * .28, -1, .02)).normalized()
    c = P(s * 33, 199, 220)
    E = Part('Eye_' + side, 'Eye_' + side, c, 'Head')
    shp = ((-17, -5), (-10, -8), (4, -7.5), (15, -1), (18, 7), (6, 4.5), (-8, -.5))       # (outwards, up): slants down to the nose
    o = lambda k, u=0., v=0.: [((x * k + u) * K * s, (y * k + v) * K) for x, y in shp][::s]
    flatdisc(E, c, d, o(1.42), .035, .12, ('deep', 0))
    flatdisc(E, c, d, o(1.0), .055, .1, ('eye', 0), dome=.01)
    flatdisc(E, c, d, o(.82), .070, .1, ('eye', 1), dome=.01)
    flatdisc(E, c, d, o(.52, 0, -.4), .084, .08, ('eye', 2), dome=.008)
    LI = Part('Eyelid_' + side, 'Face', c, 'Head')
    flatdisc(LI, c, d, o(1.12), .118, .02, tone('skin', 1, 3, 1.9, .6, .1), dome=.01)
    BW = Part('Brow_' + side, 'Hair', P(s * 32, 190, 200), 'Head')
    lock(BW, [P(s * 9, 182, 213), P(s * 30, 184, 205), P(s * 52, 196, 193), P(s * 74, 218, 176)], 8 * K, 5.5 * K, HAIR, up=V((s * .3, -1, .25)), n=6, shape=((0, .35), (.12, .85), (.4, 1), (.7, .7), (.9, .3), (1, .04)))
    lock(BW, [P(s * 30, 186, 200), P(s * 48, 194, 188), P(s * 62, 206, 176)], 7 * K, 5 * K, HAIR, up=V((s * .3, -1, .35)), n=6, shape=((0, .3), (.3, 1), (.7, .7), (1, .04)))
    patch(FC, FC, P(s * 50, 192, 240), V((s * .75, -1, .1)), [(x * K * s, y * K) for x, y in ((-13, -1), (-2, 4), (9, 9), (11, 3), (4, -4), (-6, -6))][::s], tone('cyan', 1, 3, 2.1, .6, .2), .012, .03)
    ER = Part('Ear_' + side, 'Ears', P(s * 64, 285, 232), 'Head')
    m = lambda *p: [P(s * a, b, c) for a, b, c in p]
    hull(ER, m((60, 272, 214), (60, 300, 212), (62, 296, 246), (62, 276, 248), (78, 276, 204), (84, 302, 200), (76, 292, 240), (110, 318, 176), (74, 272, 228)), SKIN, 3)
    hull(ER, m((70, 270, 220), (84, 277, 203), (74, 275, 236), (98, 300, 190), (80, 286, 222)), DEEP, 3)
    torus(ER, P(s * 84, 274, 258), V((1, -.45 * s, 0)), 14 * K, 4.2 * K, BEAD, 12, 5)
    H = Part('Horn_' + side, 'Horn_' + side, P(s * 46, 222, 172), 'Head')
    c = Curve([P(s * 40, 236, 182), P(s * 56, 212, 158), P(s * 80, 192, 122), P(s * 86, 186, 84), P(s * 79, 190, 50), P(s * 66, 199, 20)], F, 8)
    HRW = [(0, 25), (.10, 25.5), (.22, 23.5), (.36, 21), (.46, 19), (.50, 18.6), (.535, 18), (.555, 17.6), (.61, 16.6), (.63, 16.2), (.665, 15.4), (.76, 12), (.88, 7), (1, .6)]
    n = 9
    blue = (5, 6, 8, 9) if False else (5, 8, 9)
    tube(H, c, [(x, r * K * (1.03 if j in (5, 6, 8, 9) else 1), r * K * (1.03 if j in (5, 6, 8, 9) else 1)) for j, (x, r) in enumerate(HRW)],
         lambda i, q, nn: tone('cyan', 0, 3, 1.4, .8, .25)(i, q, nn) if i // n in (5, 8) and i < n * 13 else tone('horntip', 0, 3, 2.3, .8, .2)(i, q, nn) if i // n < 2 or i // n > 11 else HORN(i, q, nn), n)

# ================================================================ hair
HA = Part('Hair_Mass', 'Hair', P(0, 330, 190), 'Head')


def mane(gy, w, f, b, n=16):
    return [P(sin(2 * pi * k / n) * w * (1 + .04 * (-1) ** k), (f + b) / 2 - cos(2 * pi * k / n) * (b - f) / 2 * (1 + .04 * (-1) ** k), gy) for k in range(n)]


loft(HA, [mane(*q) for q in ((118, 34, 262, 330), (132, 56, 238, 364), (154, 70, 232, 388), (182, 80, 262, 402), (214, 88, 296, 414), (250, 96, 306, 424), (290, 100, 330, 434), (330, 94, 372, 444), (372, 74, 404, 452), (404, 48, 420, 450))], HAIR)
LK = ((0, .55), (.14, .86), (.34, 1), (.56, .84), (.76, .54), (.90, .25), (1, .02))


def tuft(part, pts, w, t, up, k=LK):
    lock(part, [P(*p) for p in pts], w * K, t * K, HAIR, up=V(up), n=6, shape=k)


TOP = Part('Hair_Crown', 'Hair', P(0, 270, 140), 'Head')
tuft(TOP, [(0, 206, 166), (0, 212, 142), (0, 240, 118), (0, 292, 102)], 19, 11, (0, -1, .5))
for s in (-1, 1):
    tuft(TOP, [(s * 14, 214, 160), (s * 20, 224, 136), (s * 26, 250, 116), (s * 32, 296, 108)], 18, 10, (s * .2, -1, .7))
    tuft(TOP, [(s * 32, 240, 152), (s * 44, 252, 132), (s * 54, 280, 120), (s * 62, 326, 122)], 20, 11, (s * .5, -.6, .8))
    tuft(TOP, [(s * 58, 258, 178), (s * 72, 268, 156), (s * 84, 292, 144), (s * 98, 334, 150)], 20, 11, (s * .9, -.3, .6))
    tuft(TOP, [(s * 22, 270, 122), (s * 26, 310, 108), (s * 30, 350, 112), (s * 36, 392, 128)], 24, 11, (s * .3, .1, 1))
tuft(TOP, [(0, 262, 118), (0, 306, 102), (0, 352, 110), (0, 394, 134)], 25, 12, (0, .1, 1))
for s, side in SIDES:                                        # the sides: rows of tips that point out and back
    q = Part('Hair_Side_' + side, 'Hair', P(s * 78, 330, 200), 'Head')
    for pts, w in (([(56, 300, 140), (78, 336, 146), (96, 372, 152), (104, 420, 170)], 24), ([(66, 320, 172), (94, 352, 178), (116, 384, 186), (126, 432, 204)], 26), ([(74, 326, 204), (104, 352, 214), (130, 376, 226), (150, 420, 246)], 27),
                   ([(80, 326, 236), (110, 346, 252), (132, 372, 270), (150, 412, 298)], 27), ([(74, 312, 186), (92, 318, 208), (108, 326, 230), (126, 344, 250)], 18), ([(78, 316, 234), (98, 326, 262), (116, 336, 284), (136, 356, 302)], 22),
                   ([(80, 344, 270), (106, 366, 300), (122, 392, 334), (132, 420, 378)], 27)):
        tuft(q, [(s * a, b, c) for a, b, c in pts], w, 12, (s, .2, .35))
    q = Part('Hair_Front_Lock_' + side, 'Hair', P(s * 72, 268, 215), 'Head')         # in front of the ears, down to the chest
    WL = ((0, .45), (.12, .75), (.30, .92), (.50, 1), (.70, .80), (.88, .40), (1, .03))
    tuft(q, [(s * 64, 300, 206), (s * 78, 292, 250), (s * 88, 262, 296), (s * 92, 222, 340), (s * 82, 186, 390)], 21, 11, (s * .75, -.65, 0), WL)
    tuft(q, [(s * 68, 312, 214), (s * 90, 306, 256), (s * 106, 280, 300), (s * 114, 240, 338), (s * 104, 212, 374)], 17, 10, (s * .9, -.45, 0), WL)
BK = Part('Hair_Back', 'Hair', P(0, 400, 200), 'Head')
for s in (-1, 1):
    for pts, w in (([(40, 356, 134), (56, 394, 150), (64, 424, 172), (72, 452, 206)], 26), ([(52, 384, 170), (74, 420, 200), (88, 446, 232), (100, 480, 268)], 28), ([(56, 396, 220), (78, 430, 256), (92, 454, 296), (104, 482, 342)], 29),
                   ([(22, 392, 180), (32, 432, 212), (38, 456, 246), (42, 486, 290)], 28), ([(26, 416, 240), (38, 446, 286), (44, 464, 326), (48, 490, 372)], 30), ([(62, 416, 290), (76, 438, 334), (74, 450, 384), (66, 468, 452)], 30),
                   ([(84, 392, 270), (102, 414, 314), (110, 426, 348), (118, 446, 392)], 27)):
        tuft(BK, [(s * a, b, c) for a, b, c in pts], w, 12, (s * .45, 1, .25))
tuft(BK, [(0, 340, 112), (0, 390, 124), (0, 426, 152), (0, 456, 200)], 30, 13, (0, 1, .5))
tuft(BK, [(-4, 412, 190), (0, 446, 230), (4, 466, 274), (8, 496, 326)], 32, 13, (0, 1, .2))
tuft(BK, [(0, 430, 280), (0, 456, 340), (-4, 466, 400), (-10, 480, 492)], 44, 15, (0, 1, .1), ((0, .5), (.15, .85), (.38, 1), (.58, .92), (.78, .60), (.92, .24), (1, .02)))

# ================================================================ necklace
NK = Part('Necklace', 'Necklace', P(0, 200, 380), 'Upper_Torso')


def on_chest(x, gy, out):
    c, nn = ray(UT, P(x, 20, gy), (0, 1, 0))
    return c + nn * out * K if c else P(x, 200, gy)


line = [on_chest(x, g, 6) for x, g in ((0, 392), (28, 389), (54, 380), (78, 362), (92, 340))] + [P(102, 262, 322), P(106, 300, 312), P(98, 350, 308), P(60, 392, 312), P(0, 404, 316)]
cv = {s: Curve([V((p.x * s, p.y, p.z)) for p in line], F, 8) for s in (-1, 1)}
for s in (-1, 1):
    tube(NK, cv[s], [(i / 14, 3 * K, 3 * K) for i in range(15)], ('gold', 0), 5)
    for x, r, col in ((.075, 6.5, GOLD), (.215, 6, GOLD), (.27, 6.5, tone('skin', 1, 3, 2, 1, .2)), (.33, 9, GOLD), (.40, 9.5, BEAD), (.465, 8, tone('cyan', 0, 3, 1.4, 1, .2)), (.52, 8.5, GOLD), (.58, 10.5, BEAD), (.65, 8.5, GOLD), (.72, 9.5, BEAD), (.80, 8, GOLD), (.88, 9.5, BEAD), (.96, 8, GOLD)):
        ball(NK, cv[s].at(x)[0], r * K, col, 7, 5)
    c = on_chest(s * 48, 381, 9)
    ball(NK, c, 15 * K, BEAD, 9, 6)
    torus(NK, c + F * 7 * K, F, 11.5 * K, 1.6 * K, tone('cyan', 0, 3, 1.7, 1, .2), 10, 4)
    spike(NK, on_chest(s * 54, 392, 7), on_chest(s * 58, 420, 6), 6.5 * K, 5.5 * K, F, GOLD)
c = on_chest(0, 397, 11)
ball(NK, c, 19 * K, BEAD, 11, 7)
torus(NK, c + F * 9 * K, F, 15 * K, 1.9 * K, tone('cyan', 0, 3, 1.7, 1, .2), 12, 4)
torus(NK, c + F * 16 * K, F, 7 * K, 1.8 * K, tone('cyan', 0, 3, 2.1, 1, .2), 8, 4)

HIDE = ['Eyelid_Left', 'Eyelid_Right']
result = build(HIDE)
