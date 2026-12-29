"""Shapes shared by the newer creatures: feathers, flames, plates over a body, flat panels, eyes, claws. Run after creature_kit.py."""
from mathutils.geometry import tessellate_polygon


def tone(name, lo=0, hi=3, mid=1.5, k=1.1, var=.3):
    """like lit, with the middle shade and the strength of the light chosen"""
    return lambda i, c, n: (name, max(lo, min(hi, int(round(mid + k * n.z + R.uniform(-var, var))))))


class Same(dict):
    """one gradient value for a whole face: (name, Same(.5))"""
    def __init__(self, v):
        self.v = max(0., min(1., v))

    def __missing__(self, k):
        return self.v


def mix(*v):
    """sum of (weight, vector)"""
    return sum((V(b) * a for a, b in v), V())


def feather(part, root, tip, w, th, nrm, col, v0=0., v1=1., bend=0., side=0., jag=.0, shape=((0, .45), (.22, .9), (.48, 1), (.74, .72), (.9, .36))):
    """leaf shaped plate with a ridge on both faces: flame feather, scale, fin ray, lock of hair or leaf.
    col: gradient name (v0 at the root, v1 at the tip; the two halves differ a little) or a colour function.
    bend curves it along nrm, side along its width; jag makes a notch in the edge"""
    root, tip = V(root), V(tip)
    d = tip - root
    L = d.length
    t = d / L
    n = V(nrm)
    n = n - t * n.dot(t)
    n = n.normalized() if n.length > 1e-4 else t.orthogonal().normalized()
    s = t.cross(n)
    v, val = [], []
    for k, (x, q) in enumerate(shape):
        c = root + d * x + n * bend * sin(pi * x) * L + s * side * sin(pi * x) * L
        a, b = q, q
        if jag and x > .3:
            a, b = (q * (1 + jag), q * (1 - jag * .5)) if k % 2 else (q * (1 - jag * .5), q * (1 + jag))
        for p in (s * w * a, n * th * (.35 + .65 * q), -s * w * b, -n * th * (.35 + .65 * q)):
            v.append(c + p)
            val.append(x)
    v.append(tip)
    val.append(1)
    m = len(shape)
    f = [[i * 4 + k, i * 4 + (k + 1) % 4, i * 4 + 4 + (k + 1) % 4, i * 4 + 4 + k] for i in range(m - 1) for k in range(4)]
    f += [[(m - 1) * 4 + k, (m - 1) * 4 + (k + 1) % 4, m * 4] for k in range(4)] + [[0, 1, 2, 3]]
    if isinstance(col, str):
        j = R.uniform(-.04, .04)
        g = [{i: v0 + (v1 - v0) * x + j + o for i, x in enumerate(val)} for o in (-.05, .04)]
        part.solid(v, f, lambda i, c, nn: (col, g[(c - root).dot(s) > 0]))
    else:
        part.solid(v, f, col)


def flame(part, base, up, h, w, col, v0=0., v1=1., side=None, wave=.18, n=5):
    """curling tongue of fire, round section, narrow at the foot and pointed"""
    up = V(up).normalized()
    s = V(side) if side else up.orthogonal()
    s = (s - up * s.dot(up)).normalized()
    pts = [V(base) + up * h * x + s * h * wave * y for x, y in ((0, 0), (.3, .55), (.62, -.25), (1, .75))]
    xs = (0, .16, .38, .62, .84, 1)
    tube(part, Curve(pts, s, 6), [(x, w * q, w * q * .8) for x, q in zip(xs, (.55, .95, 1, .62, .30, .02))], rows_grad(col, [v0 + (v1 - v0) * x for x in xs], n), n) if isinstance(col, str) else \
        tube(part, Curve(pts, s, 6), [(x, w * q, w * q * .8) for x, q in zip(xs, (.55, .95, 1, .62, .30, .02))], col, n)


class Skin:
    """surface of a tube: rows (x, half height, half width) along a curve, to stand plates, spots and spikes on it"""
    def __init__(self, curve, rows, p=1.):
        self.c, self.r, self.p = curve, rows, p

    def size(self, x):
        xs = [q[0] for q in self.r]
        return float(np.interp(x, xs, [q[1] for q in self.r])), float(np.interp(x, xs, [q[2] for q in self.r]))

    def at(self, x, deg):
        """point, normal, tangent. deg: 0 on top, 90 on the creature's left, 180 below"""
        c, t, u, s = self.c.at(x)
        h, w = self.size(x)
        a, b = sq(rad(deg), self.p)
        n = (u * a / max(h, 1e-3) + s * b / max(w, 1e-3)).normalized()
        return c + u * a * h + s * b * w, n, t


def plates(part, skin, spots, L, w, th, col, lift=.18, sink=.03, back=1, **k):
    """overlapping feathers or scales. spots: (x, degrees). L, w and col may be functions of (x, degrees);
    col gives (gradient, v0, v1) or a colour function"""
    for x, a in spots:
        p, n, t = skin.at(x, a)
        l = L(x, a) if callable(L) else L
        ww = w(x, a) if callable(w) else w
        c = col(x, a) if getattr(col, 'spots', False) else col
        g = dict(col=c[0], v0=c[1], v1=c[2]) if isinstance(c, tuple) else dict(col=c)
        d = (t * back + n * lift).normalized()
        feather(part, p - n * sink, p - n * sink + d * l, ww, th, n, **g, **k)


def spots(f):
    """marks a colour function of (x, degrees) for plates"""
    f.spots = True
    return f


def grid(xs, step, lo=-180, hi=180, half=True):
    """rows of spots, every other row shifted by half a step"""
    out = []
    for j, x in enumerate(xs):
        a = lo + (step / 2 if half and j % 2 else 0)
        while a < hi - 1e-6:
            out.append((x, a))
            a += step
    return out


def panel(part, pts, th, nrm, col, vals=None):
    """flat piece with any outline (points in space, about one plane) and thickness; vals: gradient value of each point"""
    pts = [V(p) for p in pts]
    n = len(pts)
    m = V(nrm).normalized() * th / 2
    a = m.orthogonal().normalized()
    b = m.cross(a).normalized()
    tri = [list(t) for t in tessellate_polygon([[V((p.dot(a), p.dot(b), 0)) for p in pts]])]
    f = tri + [[i + n for i in t] for t in tri] + [[i, (i + 1) % n, (i + 1) % n + n, i + n] for i in range(n)]
    part.solid([p + m for p in pts] + [p - m for p in pts], f, (col, {i: vals[i % n] for i in range(2 * n)}) if vals else col)


def box(part, c, size, col, turn=None, bevel=.18):
    """bevelled block; size = full sides"""
    m = turn or Matrix.Identity(3)
    h = [x / 2 for x in size]
    b = min(h) * bevel
    pts = []
    for x in (-1, 1):
        for y in (-1, 1):
            for z in (-1, 1):
                for k in range(3):
                    q = [h[0] - b, h[1] - b, h[2] - b]
                    q[k] += b
                    pts.append(V(c) + m @ V((x * q[0], y * q[1], z * q[2])))
    hull(part, pts, col, 2)


def ray(part, p, d):
    """where a line from p along d meets the part: point, normal"""
    t = BVHTree.FromPolygons([tuple(v) for v in part.v], part.f)
    q = t.ray_cast(V(p), V(d).normalized())
    return (q[0], q[1] if q[1].dot(V(d)) < 0 else -q[1]) if q[0] else (None, None)


def almond(rx, ry, slant=0., n=14, sharp=.35, outer=1):
    """outline of an eye in (right, up): sharp corners, raised outer corner by slant"""
    out = []
    for k in range(n):
        a = 2 * pi * k / n
        x, y = cos(a), sin(a)
        out.append((x * rx, y * abs(y) ** sharp * ry + slant * x * outer * rx))
    return out


def flatdisc(part, c, d, outline, depth, back, col, up=(0, 0, 1), dome=0.):
    """plate with a 2D outline facing d; front at depth, back at -back; dome lifts the middle"""
    d = V(d).normalized()
    a = V(up).cross(d).normalized()
    b = d.cross(a)
    n = len(outline)
    q = [V(c) + a * x + b * y for x, y in outline]
    m = sum(q, V()) / n
    v = [p - d * back for p in q] + [p + d * depth for p in q] + [m + d * (depth + dome)]
    f = [[k, (k + 1) % n, n + (k + 1) % n, n + k] for k in range(n)] + [list(range(n))] + [[n + k, n + (k + 1) % n, 2 * n] for k in range(n)]
    part.solid(v, f, col)


def claw(part, root, tip, w, col, bend=.16, up=(0, 0, 1)):
    """curved talon"""
    root, tip = V(root), V(tip)
    m = (root + tip) / 2 + V(up).normalized() * (tip - root).length * bend
    tube(part, Curve([root, m, tip], (0.01, 0, 1), 4), [(0, w, w * .85), (.35, w * .9, w * .75), (.72, w * .5, w * .42), (1, .008, .008)], col, 5)


def band(part, c, axis, r, h, w, col, n=12, ref=None):
    """wide ring (bracelet, belt): r may be (a, b); h = height along the axis, w = thickness"""
    axis = V(axis).normalized()
    a = V(ref) if ref else (V((0, 1, 0)) if abs(axis.y) < .9 else V((1, 0, 0)))
    a = (a - axis * a.dot(axis)).normalized()
    b = axis.cross(a)
    ra, rb = r if isinstance(r, tuple) else (r, r)
    v = []
    for k in range(n):
        q = 2 * pi * k / n
        o = (a * cos(q) / ra + b * sin(q) / rb).normalized()
        e = V(c) + a * cos(q) * ra + b * sin(q) * rb
        for x, y in ((0, -.5), (1, -.42), (1, .42), (0, .5)):
            v.append(e + o * w * x + axis * h * y)
    f = [[k * 4 + j, k * 4 + (j + 1) % 4, (k + 1) % n * 4 + (j + 1) % 4, (k + 1) % n * 4 + j] for k in range(n) for j in range(4)]
    part.solid(v, f, col)


def drop(part, r, col, val=.8, tail=1.6):
    """ember or water drop centred on the part's joint, tail along +Z"""
    o = part.origin
    xs = (0, .18, .42, .72, 1)
    c = Curve([o - V((0, 0, r)), o, o + V((0, 0, r * tail))], (0, -1, 0), 3)
    tube(part, c, [(x, r * q, r * q) for x, q in zip(xs, (.35, .95, .85, .4, .04))], rows_grad(col, [val * (1 - .55 * x) for x in xs], 6) if isinstance(col, str) else col, 6)


def mirror(*pts):
    """points and their mirror across X = 0"""
    return [V(p) for p in pts] + [V((-p[0], p[1], p[2])) for p in pts if abs(p[0]) > 1e-6]


def shell(part, skin, x0, x1, a0, a1, l0, l1, col, n=6, th=.05, peak=0.):
    """curved plate over a skin, from x0 to x1 and between two angles; l0 and l1 lift its two ends, so rows overlap.
    peak moves the middle of the far edge along the body, which gives a pointed plate"""
    v = []
    for d in (0, -th):
        for x, l in ((x0, l0), ((x0 + x1) / 2, (l0 + l1) * .5 + th * .4), (x1, l1)):
            for k in range(n + 1):
                q = k / n
                e = 1 - abs(2 * q - 1)
                p, nn, t = skin.at(x + (peak * e if x == x1 else peak * e * .5 if x != x0 else 0), a0 + (a1 - a0) * q)
                v.append(p + nn * (l + d - (.6 * th if k in (0, n) else 0)))
    m = n + 1
    f = []
    for i in range(2):
        for k in range(n):
            f.append([i * m + k, i * m + k + 1, i * m + m + k + 1, i * m + m + k])
            f.append([3 * m + j for j in (i * m + k, i * m + k + 1, i * m + m + k + 1, i * m + m + k)])
    rim = list(range(m)) + [m + n, 2 * m + n] + [2 * m + k for k in range(n - 1, -1, -1)] + [m]
    f += [[a, b, b + 3 * m, a + 3 * m] for a, b in zip(rim, rim[1:] + rim[:1])]
    part.solid(v, f, col)


def chain(names, group, curve, rows, cuts, col, parent, n=10, p=1., steps=4, lap=.02):
    """a tube cut in joints: names and the places where each one starts (cuts has one more, the end). Returns the parts and the skin"""
    sk, out = Skin(curve, rows, p), []
    for j, nm in enumerate(names):
        a, b = cuts[j], cuts[j + 1]
        q = Part(nm, group, curve.at(a)[0], parent)
        xs = [a - lap] * (j > 0) + [a + (b - a) * k / steps for k in range(steps + 1)]
        rr = []
        for k, x in enumerate(xs):
            h, w = sk.size(max(0, x))
            s = .93 if j and k == 0 else 1
            rr.append((x, h * s, w * s))
        tube(q, curve, rr, col, n, p)
        out.append(q)
        parent = nm
    return out, sk


def seg(part, a, b, rows, col, bow=(0, 0, 0), up=(0, -1, 0), n=8, p=1.):
    """one piece of a limb from a to b; rows as in tube (h = along up, w = sideways); bow pushes its middle"""
    a, b = V(a), V(b)
    c = Curve([a, (a + b) / 2 + V(bow), b], up, 6)
    tube(part, c, rows, col, n, p)
    return Skin(c, rows, p)


def paw(part, ankle, toe, w, h, toes, col, claws=None, cl=.2, spread=1.25, deep=.55, r=None):
    """foot that stands on the ground (the z of toe): block from the ankle, toes with knuckles and claws. w = half width"""
    ankle, toe = V(ankle), V(toe)
    z = toe.z
    d = V((toe.x - ankle.x, toe.y - ankle.y, 0))
    L = d.length
    d = d.normalized()
    s = V((-d.y, d.x, 0))
    base = V((ankle.x, ankle.y, z))
    r = r or w * .85
    pts = [ankle + (d * cos(a) + s * sin(a)) * r for a in (0, pi / 3, 2 * pi / 3, pi, 4 * pi / 3, 5 * pi / 3)]
    pts += [base - d * w * .75 + s * w * q + V((0, 0, u)) for q in (-.7, .7) for u in (0, h * .5)]
    pts += [base + d * L * deep + s * w * q * 1.05 + V((0, 0, u)) for q in (-1, 1) for u in (0, h * .62)] + [base + d * L * deep + V((0, 0, h * .95))]
    hull(part, pts, col, 5)
    tw = w * 1.05 / toes
    for i in range(toes):
        q = (i + .5) / toes * 2 - 1
        a = base + d * L * deep * .75 + s * w * q * .9
        b = base + d * (L - abs(q) * L * .10) + s * w * q * spread
        m = a.lerp(b, .55)
        tube(part, Curve([V((a.x, a.y, z + h * .5)), V((m.x, m.y, z + h * .62)), V((b.x, b.y, z + tw * .72))], (0, 0, 1), 5),
             [(0, h * .42, tw * 1.05), (.5, h * .40, tw * 1.12), (.85, h * .30, tw), (1, tw * .62, tw * .72)], col, 6)
        if claws:
            e = (b - a).normalized()
            claw(part, V((b.x, b.y, z + tw * .72)) - e * tw * .3, V((b.x + e.x * cl, b.y + e.y * cl, z + .01)), tw * .62, claws, .25)


def around(c, d, up=(0, 0, 1)):
    """axes of a face: right, up, out"""
    d = V(d).normalized()
    a = V(up).cross(d)
    a = a.normalized() if a.length > 1e-4 else d.orthogonal().normalized()
    return a, d.cross(a), d


def poly(n, rx, ry=None, turn=0., cut=()):
    """regular outline; cut: factors that pull some corners in or out"""
    ry = ry or rx
    return [(cos(2 * pi * (k + turn) / n) * rx * (cut[k % len(cut)] if cut else 1), sin(2 * pi * (k + turn) / n) * ry * (cut[k % len(cut)] if cut else 1)) for k in range(n)]


def armor(part, c, d, outline, depth, back, col, up=(0, 0, 1), inset=.2):
    """thick plate with a wide bevel, facing d; the flat face is depth in front of c"""
    a, b, d = around(c, d, up)
    n = len(outline)
    v = [V(c) + a * x * k + b * y * k + d * h for k, h in ((.92, -back), (1, depth * .35), (1 - inset, depth)) for x, y in outline]
    f = [[i * n + k, i * n + (k + 1) % n, i * n + n + (k + 1) % n, i * n + n + k] for i in (0, 1) for k in range(n)]
    f += [list(range(n)), [2 * n + k for k in range(n)]]
    part.solid(v, f, col)


def rune(part, c, d, lines, size, w, up=(0, 0, 1), col='rune', lift=.02, th=.05, v0=.55, v1=1.):
    """engraved sign: lines = lists of (right, up) in -1..1, drawn as strips of width w on the face at c"""
    a, b, d = around(c, d, up)
    for ln in lines:
        q = [V((x * size, y * size)) for x, y in ln]
        closed = (q[0] - q[-1]).length < 1e-6
        rows = []
        for i, p in enumerate(q):
            e = (p - q[i - 1]).normalized() if i else ((q[-1] - q[-2]).normalized() if closed else (q[1] - p).normalized())
            g = (q[i + 1] - p).normalized() if i < len(q) - 1 else ((q[1] - q[0]).normalized() if closed else e)
            m = e + g
            m = m.normalized() if m.length > .2 else e
            o = V((-m.y, m.x)) * w / 2 / max(.45, abs(m.dot(e)))
            rows.append([V(c) + a * k.x + b * k.y + d * lift for k in (p + o, p - o)])
        for i, (r, s) in enumerate(zip(rows, rows[1:])):
            t = [v0 + (v1 - v0) * abs(sin(pi * (i + j) / (len(rows) - 1) * (1 if not closed else 2))) for j in (0, 1)]
            panel(part, [r[0], r[1], s[1], s[0]], th, d, col, [t[0], t[0], t[1], t[1]])


RUNES = {
    'diamond': [[(0, 1), (.55, 0), (0, -1), (-.55, 0), (0, 1)]],
    'hook': [[(-.55, .75), (.35, .95), (.55, .35), (-.05, -.05), (.25, -.45), (-.15, -.95)]],
    'flag': [[(-.25, -1), (-.25, 1), (.5, .5), (-.25, .05)]],
    'key': [[(.75, -.55), (.3, .1), (-.2, -.25), (-.75, .15), (-.6, .8), (.7, .75), (.75, .3)], [(-.35, -.8), (.2, -.75)]],
    'vee': [[(.45, .9), (-.45, .1), (.35, -.9)]],
    'arrow': [[(-.5, -.8), (0, .8), (.5, -.8)], [(-.28, -.1), (.28, -.1)]],
    'dash': [[(-.5, -.6), (.5, .6)]],
    'cee': [[(.6, .75), (-.35, .8), (-.7, 0), (-.35, -.8), (.2, -.9)]],
    'zig': [[(-.5, .9), (.4, .5), (-.35, 0), (.45, -.45), (-.2, -.95)]],
}


def drum(part, c, axis, r, h, col, n=10, bev=.18, up=(0, 0, 1), turn=.5):
    """cylinder with bevelled ends, centred on c; r may be (a, b)"""
    a, b, d = around(c, axis, up)
    ra, rb = r if isinstance(r, tuple) else (r, r)
    q = min(ra, rb, h) * bev
    rr = [[V(c) + a * cos(2 * pi * (k + turn) / n) * (ra - i) + b * sin(2 * pi * (k + turn) / n) * (rb - i) + d * z for k in range(n)]
          for i, z in ((q, -h / 2), (0, -h / 2 + q), (0, h / 2 - q), (q, h / 2))]
    loft(part, rr, col)


def fire_ring(part, c, r, h, n, col='blaze', w=.2, out=.35, v0=1., v1=.1, turn=0., jit=.25):
    """crown of flame tongues round a vertical axis"""
    for k in range(n):
        a = 2 * pi * (k + turn) / n
        o = V((cos(a), sin(a), 0))
        g = h * R.uniform(1 - jit, 1 + jit)
        b = V(c) + o * r
        feather(part, b, b + o * out * g + V((-o.y, o.x, 0)) * R.uniform(-.2, .2) * g + V((0, 0, g)), w * R.uniform(.85, 1.15), w * .35, o, col, v0, v1, R.choice((-.12, .1)), R.uniform(-.1, .1), .18,
                shape=((0, .7), (.2, 1), (.45, .8), (.7, .46), (.88, .18)))


LEAF = ((0, .30), (.14, .62), (.32, .92), (.40, .78), (.58, .88), (.66, .66), (.82, .46), (.92, .22))


def leaf(part, root, tip, w, th, nrm, col, vals=(.12, .60, 1.), bend=0., side=0., edge=.22, shape=LEAF, fade=.15):
    """fin or petal with a coloured rim: gradient vals at the rib, just before the rim and on the rim. shape: (place, half width);
    dips in it make the notches. bend curves it along nrm, side along its width"""
    root, tip = V(root), V(tip)
    d = tip - root
    L = d.length
    t = d / L
    n = V(nrm)
    n = n - t * n.dot(t)
    n = n.normalized() if n.length > 1e-4 else t.orthogonal().normalized()
    s = t.cross(n)
    v, val = [], []
    for x, q in shape:
        c = root + d * x + n * bend * sin(pi * x) * L + s * side * sin(pi * x) * L
        i = max(q - edge, q * .45)
        h = th * (1 - .6 * x)
        a, b, r = vals[0] + fade * x, vals[1], vals[2] if x > .02 else vals[1]
        for y, z, g in ((q, 0, r), (i, .45, b), (0, 1, a), (-i, .45, b), (-q, 0, r), (-i, -.45, b), (0, -1, a), (i, -.45, b)):
            v.append(c + s * w * y + n * h * z)
            val.append(g)
    v.append(tip)
    val.append(vals[2])
    m = len(shape)
    f = [[i * 8 + k, i * 8 + (k + 1) % 8, i * 8 + 8 + (k + 1) % 8, i * 8 + 8 + k] for i in range(m - 1) for k in range(8)]
    f += [[(m - 1) * 8 + k, (m - 1) * 8 + (k + 1) % 8, m * 8] for k in range(8)] + [list(range(8))]
    part.solid(v, f, (col, dict(enumerate(val))))


def dot(part, target, p, d, rx, ry, col, up=(0, 0, 1), n=6, lift=.02, sink=.05):
    """small glowing spot on the surface of target, where a line from p along d meets it"""
    c, nn = ray(target, p, d)
    if c:
        disc(part, c + nn * lift, nn, rx, ry, col, lift + sink, V(up), n)


def ball(part, c, r, col, n=8, m=5):
    """low sphere"""
    r = r if hasattr(r, '__len__') else (r, r, r)
    rr = [[V(c) + V((cos(2 * pi * k / n) * sin(pi * a) * r[0], sin(2 * pi * k / n) * sin(pi * a) * r[1], -cos(pi * a) * r[2])) for k in range(n)] for a in [(i + .35) / (m - .3) for i in range(m)]]
    loft(part, rr, col)


SOFT = ((0, .34), (.18, .78), (.42, 1), (.66, .80), (.86, .42))


def lock(part, pts, w, th, col, v0=0., v1=1., up=(0, 0, 1), n=6, shape=((0, .55), (.16, .90), (.34, 1), (.50, .92), (.64, .76), (.76, .56), (.86, .37), (.94, .19), (1, .03))):
    """flowing lock of hair along points: wide, flat, pointed. col: gradient name (v0 at the root, v1 at the tip) or a colour function"""
    c = Curve(pts, up, 6)
    rows = [(x, th * (.4 + .6 * q), w * q) for x, q in shape]
    tube(part, c, rows, rows_grad(col, [v0 + (v1 - v0) * x for x, _ in shape], n) if isinstance(col, str) else col, n)
    return Skin(c, rows)


def stripe(part, skin, path, w, col, th=.05, n=4):
    """painted mark that follows a skin: path = [(x, degrees)], pointed at both ends"""
    q = [skin.at(x, a) for x, a in path]
    c = Curve([p + nn * .012 for p, nn, _ in q], q[0][1], 5)
    tube(part, c, [(x, th * k, w * k) for x, k in ((0, .1), (.2, .75), (.5, 1), (.8, .6), (1, .06))], col, n)


def eye(part, lid, c, d, r, s, slant, layers, lidcol, up=(0, 0, 1), back=.25, lift=.03, step=.016):
    """layers: (size, colour, shift right, shift up) or (size, colour, shift right, shift up, (rx, ry)); r = (rx, ry). The lid is a separate part, hidden until it blinks"""
    z = lift
    for i, (k, col, u, v, *o) in enumerate(layers):
        rx, ry = o[0] if o else r
        flatdisc(part, c, d, [(x + u, y + v) for x, y in almond(rx * k, ry * k, slant if not o else 0, 12, .3, -s)], z, back if i == 0 else .04, col, up)
        z += step
    flatdisc(lid, c, d, almond(r[0] * layers[0][0] * .97, r[1] * layers[0][0] * .97, slant, 12, .3, -s), z + .01, .03, lidcol, up)


def slab(part, skin, x0, x1, a0, a1, h, col, n=1, bx=.12, sink=.04, wide=.10):
    """thick stone plate with bevelled edges over a skin, from x0 to x1 and between two angles; h = how much it stands out"""
    xs = [(x0, -sink), (x0 + (x1 - x0) * bx, h), (x1 - (x1 - x0) * bx, h), (x1, -sink)]
    ang = [(a0, -sink)] + [(a0 + (a1 - a0) * (wide + (1 - 2 * wide) * k / n), h) for k in range(n + 1)] + [(a1, -sink)]
    v = []
    for x, l in xs:
        for a, m in ang:
            p, nn, t = skin.at(x, a)
            v.append(p + nn * min(l, m))
    m = len(ang)
    f = [[i * m + k, i * m + k + 1, i * m + m + k + 1, i * m + m + k] for i in range(3) for k in range(m - 1)]
    f.append(list(range(m)) + [2 * m - 1, 3 * m - 1] + [3 * m + k for k in range(m - 1, -1, -1)] + [2 * m, m])
    part.solid(v, f, col)


def horn(part, base, tip, r, col, flat=1., up=(0, 1, 0)):
    """faceted spike with a square foot; flat narrows it sideways"""
    base, tip = V(base), V(tip)
    d = (tip - base).normalized()
    b = V(up) - d * V(up).dot(d)
    b = b.normalized() if b.length > 1e-3 else d.orthogonal().normalized()
    a = b.cross(d)
    m = base.lerp(tip, .42)
    hull(part, [base + b * r * i + a * r * flat * j for i, j in ((1, .7), (1, -.7), (-1, .7), (-1, -.7), (0, 1), (0, -1))] + [m + b * r * .62 * i + a * r * .62 * flat * j for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1))] + [tip], col, 2)


def blade(part, l0, t0, l1, t1, n, h0, h1, col, edge=.12):
    """block of a fin between two sections: l = front edge, t = back edge, n = normal, h = half thickness"""
    n = V(n).normalized()
    pts = []
    for l, t, h in ((V(l0), V(t0), h0), (V(l1), V(t1), h1)):
        pts += [l + n * h * edge * 2, l - n * h * edge * 2, t + n * h * edge * 2, t - n * h * edge * 2]
        pts += [l.lerp(t, q) + n * h * s for q in (.28, .68) for s in (1, -1)]
    hull(part, pts, col, 3)


def rune_on(part, target, p, d, key, size, w, up=(0, 0, 1), col='rune', **k):
    """rune on the surface of target where a line from p along d meets it"""
    c, nn = ray(target, p, d)
    if c:
        rune(part, c, nn, RUNES[key], size, w, up, col, **k)

def web(part, roots, tips, cols, raycol=None, th=.04, sag=.25, rw=.045, nrm=None, rings=(0, .45, .78, 1)):
    """webbed fin: a membrane from the roots to the tips (one root for all, or one for each tip), with a dip between the tips and a ray to each.
    cols: one colour for each ring, from the root outwards"""
    tips = [V(p) for p in tips]
    roots = [V(p) for p in roots] if hasattr(roots[0], '__len__') else [V(roots)] * len(tips)
    for i in range(len(tips) - 1):
        a, b, r0, r1 = tips[i], tips[i + 1], roots[i], roots[i + 1]
        r = (r0 + r1) / 2
        m = ((a + b) / 2).lerp(r, sag)
        n = V(nrm) if nrm else (a - r).cross(b - r)
        n = n.normalized() * th / 2
        for k, (f, g) in enumerate(zip(rings, rings[1:])):
            f = max(f, .001)
            q = [r0.lerp(a, f), r.lerp(m, f), r1.lerp(b, f), r1.lerp(b, g), r.lerp(m, g), r0.lerp(a, g)]
            v = [p + n for p in q] + [p - n for p in q]
            part.solid(v, [[0, 1, 4, 5], [1, 2, 3, 4], [6, 7, 10, 11], [7, 8, 9, 10]] + [[j, (j + 1) % 6, (j + 1) % 6 + 6, j + 6] for j in range(6)], cols[min(k, len(cols) - 1)])
    if raycol:
        for a, r in zip(tips, roots):
            d = (a - r)
            tube(part, Curve([r, r + d * .5, r + d * 1.03], d.orthogonal(), 3), [(0, rw, rw), (.5, rw * .7, rw * .7), (1, .006, .006)], raycol, 5)


def pearls(part, pts, r, col, step=1.9, n=6, m=4):
    """string of beads along points"""
    c = Curve(pts, (0, 0, 1), 8)
    L = sum((V(a) - V(b)).length for a, b in zip([c.at(i / 20)[0] for i in range(20)], [c.at((i + 1) / 20)[0] for i in range(20)]))
    k = max(2, int(L / (r * step)))
    for i in range(k + 1):
        ball(part, c.at(i / k)[0], r, col, n, m)


def block_hand(part, wrist, d, side, w, col, L=1.):
    """hand of a Roblox figure, open like a C. d: direction of the fingers, side: towards the thumb, w: half width"""
    d, a = V(d).normalized(), V(side).normalized()
    b = d.cross(a)
    o = V(wrist)
    q = lambda x, y, z: o + a * x * w + b * y * w + d * z * w * L
    hull(part, [q(x, y, z) for x, y, z in ((-.8, -.7, 0), (-.8, .7, 0), (.8, .7, 0), (.8, -.7, 0), (-1, -.8, .4), (-1, .8, .4), (1, .8, .4), (1, -.8, .4), (-1, -.8, 1.1), (-1, .8, 1.1), (1, .8, 1.05), (1, -.8, 1.05))], col, 4)
    hull(part, [q(x, y, z) for x, y, z in ((-1, -.8, .9), (-1, .8, .9), (-.35, .8, .9), (-.35, -.8, .9), (-1, -.8, 1.9), (-1, .8, 1.9), (-.75, -.75, 2.1), (-.75, .75, 2.1), (-.1, -.75, 2.1), (-.1, .75, 2.1), (-.1, .7, 1.75), (-.1, -.7, 1.75))], col, 4)
    hull(part, [q(x, y, z) for x, y, z in ((1, -.8, .9), (1, .8, .9), (.5, .8, .9), (.5, -.8, .9), (.95, -.7, 1.65), (.95, .7, 1.65), (.45, -.7, 1.75), (.45, .7, 1.75))], col, 4)

def usekh(part, inner, outer, n, cols, th=.06, rings=(0, .1, .48, .57, .9, 1), gold='gold', gap=1):
    """broad Egyptian collar. inner(a) and outer(a) give a point for the angle a (0 = front, degrees); cols: colours of the beads, by turns"""
    G = []
    for f in rings:
        row = [V(inner(360 * k / n)).lerp(V(outer(360 * k / n)), f) for k in range(n)]
        G.append(row + [row[0].copy()])

    def paint(i, k, side):
        if side == 2 or i % 2 == 0:
            return gold, R.choice((1, 2, 2))
        c = cols[(k // gap + i // 2) % len(cols)]
        return c if isinstance(c, tuple) else c(i, V((0, 0, 0)), V((0, 0, .3)))
    sheet(part, G, th, paint)
    for j, w in ((0, .7), (-1, 1)):
        ring = G[j][:-1]
        torus_path(part, ring, th * w, (gold, 2))


def torus_path(part, pts, r, col, m=5):
    """closed tube through points"""
    n = len(pts)
    c = sum((V(p) for p in pts), V()) / n
    v = []
    for k in range(n):
        p = V(pts[k])
        t = (V(pts[(k + 1) % n]) - V(pts[k - 1])).normalized()
        o = (p - c)
        o = (o - t * o.dot(t)).normalized()
        b = t.cross(o)
        v += [p + o * r * cos(2 * pi * j / m) + b * r * sin(2 * pi * j / m) for j in range(m)]
    part.solid(v, [[k * m + j, k * m + (j + 1) % m, (k + 1) % n * m + (j + 1) % m, (k + 1) % n * m + j] for k in range(n) for j in range(m)], col)


def cuff(part, a, b, r, col, line=None, n=12, p=.9, up=(0, -1, 0), marks=0):
    """bracelet from a to b with raised edges, over a limb; r = (depth, width); marks: zigzag triangles in the colour line"""
    a, b = V(a), V(b)
    k = [(0, .97), (.04, 1.10), (.20, 1.10), (.24, 1.0), (.76, 1.0), (.80, 1.10), (.96, 1.10), (1, .97)]
    sk = seg(part, a, b, [(x, r[0] * q, r[1] * q) for x, q in k], col, up=up, n=n, p=p)
    for i in range(marks):
        g = 360 * (i + .5) / marks
        w = 150 / marks
        q = [sk.at(x, g + o) for x, o in ((.29, -w), (.29, w), (.71, 0))]
        nn = q[2][1]
        panel(part, [c + m * .015 for c, m, _ in q], .02, nn, line)


def star4(part, r, col, th=.25):
    """four-pointed sparkle centred on the part's joint, facing the front"""
    o = part.origin
    v = [o + V((cos(a) * k, 0, sin(a) * k)) for a, k in [(pi / 4 * i, r if i % 2 == 0 else r * .28) for i in range(8)]] + [o + V((0, r * th, 0)), o - V((0, r * th, 0))]
    part.solid(v, [[i, (i + 1) % 8, 8] for i in range(8)] + [[(i + 1) % 8, i, 9] for i in range(8)], col)


SIGNS = {
    'ankh': [[(0, -1), (0, .05), (-.38, .45), (-.3, .85), (0, 1), (.3, .85), (.38, .45), (0, .05)], [(-.5, .02), (.5, .02)]],
    'eye': [[(-.9, .1), (-.3, .5), (.3, .5), (.9, .05), (.3, -.25), (-.3, -.25), (-.9, .1)], [(.1, -.25), (.15, -.9)], [(-.3, -.25), (-.75, -.7), (-.4, -.8)], [(-.12, .12), (.12, .12)]],
    'wave': [[(-1, 0), (-.6, .45), (-.2, 0), (.2, .45), (.6, 0), (1, .45)], [(-1, -.55), (-.6, -.1), (-.2, -.55), (.2, -.1), (.6, -.55), (1, -.1)]],
    'sun': [[(cos(pi * i / 4) * .6, sin(pi * i / 4) * .6) for i in range(9)], [(-1, -.9), (1, -.9)]],
}