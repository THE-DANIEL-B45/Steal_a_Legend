"""Builds one short, chubby tentacle that comes out of the ground, with the section, colours and suction cups of the Abyssal Kraken.
Faces -Y, 1 unit = 1 stud, ground at Z = 0. It hangs from the empty Tentacle: move, turn or scale it there.
It is a chain of rigid pieces with the origin at the joint; the cups are in the mesh of their piece."""
BL = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
OUT, NAME, PRE, ROOT = BL + r"\_Region4\Kraken Tentacles", 'Kraken_Tentacles', 'KT_', 'Kraken_Tentacles_Root'
PAL = {                                                      # the colours of build_abyssal_kraken.py
    'royal': ('3f2362', '503078', '623e8c', '754f9c'),
    'deep':  ('24143c', '321d50', '412763', '513274'),
    'mid':   ('573880', '6c4994', '825ca4', '9672b0'),
    'lav':   ('765690', '8a6aa2', '9e80b4', 'b298c4'),
    'under': ('8464a4', '9a7ab8', 'b092ca', 'c4aada'),
    'cup':   ('6c9cda', '88bcec', 'a2d6f8', 'bce8ff'),
    'cyan':  ('1c86d8', '2cb4f2', '54d4ff', 'a4f2ff'),
}
MATERIAL = {'royal': PRE + 'Deep_Royal_Purple_Skin', 'deep': PRE + 'Dark_Violet_Skin', 'mid': PRE + 'Medium_Purple_Facets', 'lav': PRE + 'Light_Lavender_Plates',
            'under': PRE + 'Lavender_Underside', 'cup': PRE + 'Suction_Cup_Rim', 'cyan': PRE + 'Suction_Cup_Cyan'}
GLOW = {'cyan': .72, 'cup': .30}
GRAD = {'blue': (PRE + 'Underside_Blue_Glow', ((0, '9a7ab8'), (.30, '7268c4'), (.62, '3f78d6'), (.85, '4cb4f0'), (1, '96eaff')), (.15, 1.))}
exec(open(BL + r"\_Kit\creature_kit.py", encoding="utf-8").read())
exec(open(BL + r"\_Kit\shapes_kit.py", encoding="utf-8").read())

SEC = ((1, -.40), (1, .40), (.34, 1), (-.52, .96), (-1, .62), (-1, -.62), (-.52, -.96), (.34, -1))   # (out, sideways): top, bevels, sides, flat underside
FLAT = .88                                                   # thickness for the width
# place on the ground, direction the tip hooks to (the cups are on that side), pieces, rows, middle line: (along that direction, height, half width)
TENT = {                                                     # upright, with a slight wave: the animation curls it
    'A': ((0, 0), (.80, -.60), 14, 28, [(0, 0, 1.30), (-.08, .7, 1.14), (-.13, 1.4, .98), (-.10, 2.1, .82), (-.02, 2.8, .67), (.06, 3.5, .53), (.10, 4.1, .41), (.08, 4.7, .29), (.02, 5.2, .18), (-.03, 5.6, .015)]),
}
COUNT = {}


def tentacle(key, place, d, nseg, nrow, ctrl):
    d = V((*d, 0)).normalized()
    base = V((*place, 0))
    root = 'Tentacle'
    EMPTIES.append((root, base, ROOT))
    cv = Curve([base + d * r + V((0, 0, z)) for r, z, _ in ctrl], -d, 8)
    xs = [cv.l[i * 8] / cv.len for i in range(len(ctrl))]
    size = lambda x: float(np.interp(x, xs, [p[2] for p in ctrl]))
    rows = [(k / nrow) ** .94 if k else 0 for k in range(nrow + 1)]

    def sect(x, q=1.):
        c, t, u, w = cv.at(x)
        a = size(x)
        r = [c + u * i * a * FLAT * q + w * j * a * q for i, j in SEC]
        if x == 0:
            for p in r:
                p.z = 0                                      # stands flat on the ground
        return r
    cuts = [round(k * nrow / nseg) for k in range(nseg + 1)]
    pat = random.Random(ord(key) * 31)
    light = [pat.choice((-.5, 0, 0, .5)) for _ in range(nrow)]
    for k in (3, 8, 9, 14, 19):                              # pale plates
        if k < nrow:
            light[k] = 1.2
    pieces, parent = [], root
    for j in range(nseg):
        a, b = cuts[j], cuts[j + 1]
        q = Part('%s_%02d' % (root, j + 1), root, cv.at(rows[a])[0], parent)
        rr, own = [], []
        if j:                                                # the start of this piece hides inside the one before: no hole when it bends
            for m_, (back, q_) in enumerate(((.88, .47), (.55, .83), (.22, .97))):    # a ball round the joint
                rr.append(sect(max(.002 * (m_ + 1), rows[a] - back * size(rows[a]) * FLAT / cv.len), q_))
                own.append(a)
            for p in (p for ring in rr for p in ring):
                p.z = max(p.z, .06)                          # never under the ground
        for k in range(a, b + 1):
            rr.append(sect(rows[k]))
            own.append(k)

        def col(i, c, n, own=own, m=len(rr)):
            if i >= (m - 1) * 8:
                return 'deep', 1
            k, e = own[i // 8], i % 8
            fade = {r * 8 + v: max(0, .74 - 2.5 * rows[min(w, nrow)] - off) for off in (0 if e == 4 else .16,) for r, w in enumerate(own) for v in range(8)}
            glow = max(fade[i], fade[min(i + 8, len(fade) - 1)])   # blue light under it, near the ground, that fades upwards
            if e == 4:
                return ('blue', fade) if glow > 0 else ('under', max(0, min(3, int(round(1.6 + .8 * n.z + R.uniform(-.3, .3))))))
            if e in (3, 5):
                return ('blue', fade) if glow > 0 else ('under', max(0, min(2, int(round(1.0 + .8 * n.z)))))
            l = light[min(k, nrow - 1)]
            if l > 1 and e in (0, 1, 7):
                return 'lav' if e == 0 else 'mid', max(0, min(2, int(round(1.1 + .8 * n.z))))
            if e == 0:
                return 'mid', max(0, min(3, int(round(1.3 + .9 * n.z + l))))
            if e in (1, 7):
                return 'royal', max(0, min(3, int(round(1.7 + 1.0 * n.z + l * .8))))
            return 'deep', max(0, min(3, int(round(1.9 + 1.0 * n.z + l * .6))))
        loft(q, rr, col)
        pieces.append((q, rows[a], rows[b]))
        parent = q.name
    x, n = .085, 0                                           # suction cups along the underside
    while x < .955:
        w = size(x)
        r = w * .41
        c, t, u, sd = cv.at(x)
        q = next(p for p in pieces if p[1] <= x <= p[2] + 1e-6)[0]
        o, m = c - u * w * FLAT, 8
        prof = ((1.0, -.12), (1.06, .34), (.84, .52), (.60, .48), (.50, .32))   # tall enough to stay whole when the skin folds
        vs = [o + (t * cos(2 * pi * (k + .5) / m) * .92 + sd * sin(2 * pi * (k + .5) / m)) * r * a - u * r * b for a, b in prof for k in range(m)]
        q.solid(vs, [[i * m + k, i * m + (k + 1) % m, i * m + m + (k + 1) % m, i * m + m + k] for i in range(4) for k in range(m)] + [list(range(m)), list(range(4 * m, 5 * m))],
                lambda i, c, n: ('cyan', 2) if i == 33 else ('cyan', 1) if i >= 24 else ('cup', 3 if i >= 16 else 2) if i >= 8 else ('under', 2))
        n += 1
        x += w * 1.15 / cv.len
    COUNT[root] = n


for key, a in TENT.items():
    tentacle(key, *a)
result = build()
result['cups'] = COUNT
