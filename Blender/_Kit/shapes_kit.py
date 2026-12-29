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
