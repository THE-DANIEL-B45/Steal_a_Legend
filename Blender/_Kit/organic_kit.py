"""Rounded shapes for the creatures: solids that melt into one another, limbs with round ends and soft normals. Run after shapes_kit.py.
A form is a list of (shape, softness); shapes: ('e', centre, radii) ellipsoid, ('c', a, b, ra, rb) cone with round ends."""


DOME = (32, 60, 82)                                         # steps of the round ends; fewer = larger facets


def field(form, squash=None):
    """distance to a form. squash = (x centre, factor) narrows it sideways"""
    def f(p):
        p = np.asarray(p, float)
        if squash:
            p = p.copy()
            p[:, 0] = squash[0] + (p[:, 0] - squash[0]) / squash[1]
        out = None
        for s, k in form:
            if s[0] == 'e':
                r = np.array(s[2], float)
                q = p - np.array(s[1])
                a = np.linalg.norm(q / r, axis=1)
                d = a * (a - 1) / np.maximum(np.linalg.norm(q / r ** 2, axis=1), 1e-6)
                d = np.where(a < 1e-4, -r.min(), d)
            else:
                a, b = np.array(s[1]), np.array(s[2])
                t = np.clip((p - a) @ (b - a) / max(1e-9, (b - a) @ (b - a)), 0, 1)
                d = np.linalg.norm(p - a - t[:, None] * (b - a), axis=1) - (s[3] + (s[4] - s[3]) * t)
            out = d if out is None else np.minimum(out, d) - np.maximum(k - np.abs(out - d), 0) ** 2 / (4 * k)
        return out * (squash[1] if squash else 1)
    return f


def hit(f, o, d, far):
    """outer surface seen from far away, along lines that leave the points o in the directions d"""
    o, d = np.asarray(o, float), np.asarray(d, float)
    t = np.full(len(d), float(far))
    for _ in range(90):
        t = np.maximum(t - f(o + d * t[:, None]) * .8, 0)
    return o + d * t[:, None]


def geodesic(n):
    """even triangles over a sphere, the same on the left and on the right: 20 * n * n faces"""
    g = (1 + 5 ** .5) / 2
    c = [V(p).normalized() for a in (-1, 1) for b in (-g, g) for p in ((0, a, b), (a, b, 0), (b, 0, a))]
    e = min((p - c[0]).length for p in c[1:]) * 1.01
    key, v, f = {}, [], []

    def at(p):
        p = p.normalized()
        k = tuple(round(x, 4) + 0. for x in p)
        if k not in key:
            key[k] = len(v)
            v.append(p)
        return key[k]
    for i in range(12):
        for j in range(i):
            for k in range(j):
                a, b, d = c[i], c[j], c[k]
                if max((a - b).length, (b - d).length, (a - d).length) < e:
                    q = {(x, y): at(a * (n - x - y) + b * x + d * y) for x in range(n + 1) for y in range(n + 1 - x)}
                    for x in range(n):
                        for y in range(n - x):
                            f.append([q[x, y], q[x + 1, y], q[x, y + 1]])
                            if x + y < n - 1:
                                f.append([q[x + 1, y], q[x + 1, y + 1], q[x, y + 1]])
    return v, f


def blob(part, centre, reach, form, n, col, floor=None, squash=None, wob=0.):
    """closed skin over a form, seen from its centre; reach = rough half sizes, so the triangles stay even; wob makes them uneven, the same on both sides"""
    v, f = geodesic(n)
    if wob:
        q = []
        for p in v:
            z = random.Random('%.3f %.3f %.3f' % (abs(p.x), p.y + 0., p.z + 0.))
            o = V((z.uniform(-1, 1) * (abs(p.x) > .02) * (1 if p.x > 0 else -1), z.uniform(-1, 1), z.uniform(-1, 1))) * wob * 1.1 / n
            q.append((p + o).normalized())
        v = q
    d = np.array([[a * b for a, b in zip(p, reach)] for p in v])
    d /= np.linalg.norm(d, axis=1)[:, None]
    p = hit(field(form, squash), np.tile(np.array(centre, float), (len(d), 1)), d, max(reach) * 3)
    if floor is not None:
        p[:, 2] = np.maximum(p[:, 2], floor)
    part.solid([V(q) for q in p], f, col)


def ring(f, c, t, up, n, far, turn=0.):
    """section of a form round c, across t"""
    t = V(t).normalized()
    u = V(up) - t * V(up).dot(t)
    u.normalize()
    s = t.cross(u)
    d = [u * cos(2 * pi * (k + turn) / n) + s * sin(2 * pi * (k + turn) / n) for k in range(n)]
    return [V(p) for p in hit(f, np.tile(np.array(c, float), (n, 1)), np.array(d), far)]


def domed(part, rings, col, ends=(True, True), deep=1.):
    """loft closed with round ends, so a joint stays full when it bends"""
    def cap(r, inner):
        c = sum(r, V()) / len(r)
        o = c - sum(inner, V()) / len(inner)
        w = sum((p - c).length for p in r) / len(r) * deep
        o = o.normalized() * w
        return [[c + (p - c) * cos(rad(a)) + o * sin(rad(a)) for p in r] for a in DOME]
    a = cap(rings[0], rings[1])[::-1] if ends[0] else []
    b = cap(rings[-1], rings[-2]) if ends[1] else []
    loft(part, a + list(rings) + b, col)


def pipe(part, curve, x0, x1, size, n, col, steps=4, ends=(True, True)):
    """piece of a round tail or neck; size(x) = (half height, half width)"""
    rr = []
    for i in range(steps + 1):
        x = x0 + (x1 - x0) * i / steps
        c, t, u, s = curve.at(x)
        h, w = size(x)
        rr.append([c + u * cos(2 * pi * (k + .5 * (i % 2)) / n) * h + s * sin(2 * pi * (k + .5 * (i % 2)) / n) * w for k in range(n)])
    domed(part, rr, col, ends)


def bone(part, f, pts, steps, n, col, far, up=(0, -1, 0), ends=(True, True), tuck=1.):
    """piece of a limb cut out of a form, along points; tuck < 1 slips its first end under the piece before it"""
    c = Curve(pts, up, 6)
    rr = []
    for i in range(steps + 1):
        p, t, u, _ = c.at(i / steps)
        r = ring(f, p, t, u, n, far, .5 * (i % 2))
        rr.append(r if i else [p + (q - p) * tuck for q in r])
    domed(part, rr, col, ends)


def soften(rules, default=(.7, 60)):
    """normals between flat and smooth, by material: (share of smooth, largest angle joined). Keeps a hint of the facets"""
    for p in PARTS.values():
        me = bpy.data.objects[p.name].data
        fn = [q.normal.copy() for q in me.polygons]
        ar = [q.area for q in me.polygons]
        by = {}
        for q in me.polygons:
            for i in q.vertices:
                by.setdefault(i, []).append(q.index)
        out = [None] * len(me.loops)
        for q in me.polygons:
            k, a = rules.get(me.materials[q.material_index].name, default)
            m = cos(rad(a))
            for li, i in zip(q.loop_indices, q.vertices):
                s = sum((fn[j] * ar[j] for j in by[i] if fn[j].dot(fn[q.index]) > m), V())
                w = fn[q.index].lerp(s.normalized(), k) if s.length > 1e-12 else fn[q.index]
                out[li] = w.normalized() if w.length > 1e-6 else V((0, 0, 1))
            q.use_smooth = True
        me.normals_split_custom_set(out)
        me.update()
