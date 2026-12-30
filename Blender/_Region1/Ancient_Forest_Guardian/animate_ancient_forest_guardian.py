"""Animations of the Ancient Forest Guardian, all in the same model (one Action each).
Only moves and rotates pieces (no scale, no shape keys), which is what the game's rig accepts.
Run inside Blender with Ancient_Forest_Guardian.blend open."""
import bpy, os, math
from mathutils import Vector as V, Matrix as M, Euler

D = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend"
P = D + r"\.claude\skills\animacoes-no-mesmo-modelo\scripts"
exec(open(P + r"\animacoes.py", encoding="utf-8").read())
C = bpy.data.collections['Ancient_Forest_Guardian']
ROOT = bpy.data.objects['Ancient_Forest_Guardian_Root']
O = {o.name: o for o in C.all_objects}

# ---------------------------------------------------------------- extra pieces: eyelids and falling leaves
src = open(D + r"\Blender\Ancient_Forest_Guardian\build_ancient_forest_guardian.py", encoding="utf-8").read()
B = {'__name__': 'afg_lib'}
exec(compile(src[:src.index("\nclean()\n")], 'afg_lib', 'exec'), B)


def piece(part, parent, coll):
    """Part of the build script -> object at its origin (which is in final studs)."""
    import bmesh
    me = bpy.data.meshes.new(part.name)
    mats = list(dict.fromkeys(B['MAT'][c[0]] for c in part.c))
    for m in mats:
        me.materials.append(bpy.data.materials[m])
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new('UVMap')
    vs = [bm.verts.new(v - part.origin) for v in part.v]
    for f, (col, s) in zip(part.f, part.c):
        face = bm.faces.new([vs[i] for i in f])
        face.material_index = mats.index(B['MAT'][col])
        for l in face.loops:
            l[uv].uv = ((min(s, 3) + .5) / 4, (B['KEYS'].index(col) + .5) / len(B['KEYS']))
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    bm.to_mesh(me)
    bm.free()
    me.shade_flat()
    ob = bpy.data.objects.new(part.name, me)
    coll.objects.link(ob)
    ob.parent = parent
    ob.location = part.origin - REST_W.get(parent.name, V())
    O[ob.name] = ob
    return ob


# rest pose = rotation zero, location = offset of the joints
def rest_world():
    r = {}
    for n, o in O.items():
        p, x = V(), o
        while x and x != ROOT:
            p += V(x['rest']) if 'rest' in x else x.location
            x = x.parent
        r[n] = p
    return r


for o in O.values():
    if 'rest' not in o and o != ROOT:
        o['rest'] = tuple(o.location)
REST_W = rest_world()
eyes = bpy.data.collections['AFG_Wooden_Mask_And_Eyes']
for s, nm in ((-1, 'Right'), (1, 'Left')):
    if 'Eyelid_' + nm in O:
        continue
    pt = B['Part']('Eyelid_' + nm, '', REST_W['Eye_' + nm])
    line = [(-1.15, -.05), (-.7, .72), (.1, 1.1), (.9, .9), (1.15, .1), (.65, -.85), (-.35, -1.05)]
    fr = [V((s * (.105 + x * .078), -.596 + .55 * x * .078, 2.60 + z * .060 + .18 * x * .078)) for x, z in line]
    m = len(fr)
    pt.add(fr + [p + V((0, .05, 0)) for p in fr] + [V((s * .105, -.632, 2.603))],
           [[k, (k + 1) % m, 2 * m] for k in range(m)] + [[k, k + m, (k + 1) % m + m, (k + 1) % m] for k in range(m)] + [[m + k for k in range(m)][::-1]],
           [('mask', (2, 3, 3, 2, 1, 1, 2)[k]) for k in range(m)] + [('mask', 0)] * (m + 1))
    arc = []
    for x in (-1.1, -.6, 0, .6, 1.15):
        arc.append(V((s * (.105 + x * .074), -.634 + .30 * abs(x) * .074 + .28 * x * .074, 2.600 - .030 * (1 - x * x) + .18 * x * .074)))
    B['tube'](pt, arc, [.004, .010, .012, .010, .004], 'void', 5)
    piece(pt, O['Wooden_Mask'], eyes)
for s, nm in ((-1, 'Right'), (1, 'Left')):       # angry brows, hidden inside the mask in the other animations
    if 'Angry_Brow_' + nm in O:
        continue
    pt = B['Part']('Angry_Brow_' + nm, '', V((s * .105, -.64, 2.655)))
    B['tube'](pt, [(s * .012, -.672, 2.612), (s * .055, -.676, 2.634), (s * .115, -.655, 2.666), (s * .178, -.605, 2.695)],
              [.022, .032, .030, .012], 'mask', 5, jit=.05, lo=2, hi=3)
    piece(pt, O['Wooden_Mask'], eyes)
fx = bpy.data.collections.get('AFG_Falling_Leaves') or bpy.data.collections.new('AFG_Falling_Leaves')
if fx.name not in C.children:
    C.children.link(fx)
LEAVES = 8
for k in range(1, LEAVES + 1):
    if f'Falling_Leaf_{k}' in O:
        continue
    pt = B['Part'](f'Falling_Leaf_{k}', '', (0, 0, 1.9))      # at rest it waits hidden inside the chest
    B['leaf'](pt, (0, .10, 1.9), (0, -1, 0), (0, 0, 1), .21, .55, th=.018)
    piece(pt, ROOT, fx)
# giant tree hand of the attack: logs nested in each other inside the chest, which slide out like a telescope.
# Every piece points to +Z from its joint; palm to -Y, thumb to +X.
PACK = V((0, 0, 1.60))
LOG, SEG = .54, (.43, .37, .37)
th = bpy.data.collections.get('AFG_Tree_Hand') or bpy.data.collections.new('AFG_Tree_Hand')
if th.name not in C.children:
    C.children.link(th)


def trunk(name, parent, L, radii, bend=(0, 0), strands=2, leaves=(), twig=None, moss=0):
    if name in O:
        return
    R = B['R']
    pt = B['Part'](name, '', PACK)
    x, y = bend
    B['limb'](pt, [PACK, PACK + V((x, y, L * .5)), PACK + V((0, 0, L))], radii, 'wood', strands, 2, 1.5, 7, .38)
    for z, a, l in leaves:
        a = math.radians(a)          # 0 = back of the hand
        d = V((math.sin(a), math.cos(a), 0))
        k = min(int(z * (len(radii) - 1)), len(radii) - 1)
        B['leaf'](pt, PACK + V((0, 0, L * z)) + d * radii[k] * .7, d + V((0, 0, .8)), V((-d.x, -d.y, 1)), l, .55, th=.018)
    if twig:
        a, z, l = twig
        d = V((math.sin(math.radians(a)), math.cos(math.radians(a)), 0))
        b = PACK + V((0, 0, L * z))
        e = b + d * l * .75 + V((0, 0, l * .7))
        B['tube'](pt, [b, b + d * l * .5 + V((0, 0, l * .25)), e], [.035, .028, .010], 'wood', 5, jit=.08)
        for q in (-60, 0, 60):
            B['leaf'](pt, e - V((0, 0, .02)), M.Rotation(math.radians(q), 3, 'Z') @ d + V((0, 0, .7)), V((0, 0, 1)), .15, .55, th=.016)
    for k in range(moss):
        a = R.uniform(-1.0, 1.0)
        z = L * (k + .6) / (moss + .2)
        r = lerp_r(radii, z / L)
        c = PACK + V((math.sin(a) * r * .8, math.cos(a) * r * .8, z))
        B['lathe'](pt, c, (math.sin(a), math.cos(a), .2), [(.085, 0), (.075, .035), (.035, .06)], 'moss', 7, .15)
    piece(pt, O[parent], th)
    REST_W[name] = PACK.copy()


def lerp_r(radii, z):
    k = min(int(z * (len(radii) - 1)), len(radii) - 2)
    return radii[k] + (radii[k + 1] - radii[k]) * (z * (len(radii) - 1) - k)


trunk('Tree_Upper_Arm', 'Torso', .44, [.13, .155, .15], strands=3)
trunk('Tree_Forearm', 'Torso', .47, [.15, .175, .19], strands=3, moss=2, leaves=((.3, 60, .15), (.6, -70, .16)))
trunk('Tree_Wrist', 'Torso', .30, [.19, .215, .20], strands=3, moss=1)
LOGS = ((-.195, -13, .96), (-.066, -4.5, 1.05), (.066, 4, 1.05), (.195, 12, .98))      # x at the wrist, fan angle, length
for i, (x, a, l) in enumerate(LOGS, 1):
    trunk(f'Tree_Palm_{i}', 'Tree_Wrist', LOG * l, [.13, .155, .16, .145], (0, .015), moss=1 + i % 2, leaves=((.9, (-50, 0, 20, 60)[i - 1], .20), (.6, (-85, -20, 30, 85)[i - 1], .18)),
          twig={1: (-80, .45, .24), 4: (75, .5, .20)}.get(i))
    trunk(f'Tree_Finger_{i}_1', f'Tree_Palm_{i}', SEG[0] * l, [.138, .12, .128], leaves=((.75, (-60, 30, -30, 50)[i - 1], .20), (.5, (-95, 95, -95, 95)[i - 1], .19)))
    trunk(f'Tree_Finger_{i}_2', f'Tree_Finger_{i}_1', SEG[1] * l, [.122, .102, .108], leaves=((.5, 40, .19), (.7, -50, .20)), twig=((-75, 70, -70, 75)[i - 1], .40, .22))
    trunk(f'Tree_Finger_{i}_3', f'Tree_Finger_{i}_2', SEG[2] * l, [.100, .080, .056, .016], (0, -.02),
          leaves=((.12, 80, .22), (.25, -85, .23), (.40, 20, .22), (.55, 100, .21), (.62, -100, .21), (.75, -30, .20), (.88, 60, .19), (.92, -60, .18)))
trunk('Tree_Thumb_1', 'Tree_Wrist', .42, [.14, .135, .128], moss=1)
trunk('Tree_Thumb_2', 'Tree_Thumb_1', .36, [.125, .105, .10], leaves=((.6, 30, .20), (.4, 90, .18)))
trunk('Tree_Thumb_3', 'Tree_Thumb_2', .32, [.096, .072, .016], leaves=((.2, 80, .20), (.4, -70, .21), (.6, 10, .20), (.8, 70, .18)))
TREE = [n for n in O if n.startswith('Tree_')]
for o in O.values():
    if 'rest' not in o and o != ROOT:
        o['rest'] = tuple(o.location)
REST_W = rest_world()
for o in O.values():
    o.rotation_mode = 'XYZ'

ANIMATED = ['Torso', 'Hood', 'Antler_Left', 'Antler_Right', 'Eye_Left', 'Eye_Right', 'Eyelid_Left', 'Eyelid_Right', 'Angry_Brow_Left', 'Angry_Brow_Right',
            'Left_Upper_Arm', 'Left_Forearm', 'Left_Hand', 'Right_Upper_Arm', 'Right_Forearm', 'Right_Hand',
            'Left_Thigh', 'Left_Shin', 'Left_Root_Foot', 'Right_Thigh', 'Right_Shin', 'Right_Root_Foot',
            'Cloak_Back', 'Cloak_Shoulders', 'Cloak_Back_Fold', 'Cloak_Cowl', 'Center_Panel', 'Robe_Green', 'Robe_Black', 'Belt', 'Lantern',
            *[f'Falling_Leaf_{k}' for k in range(1, LEAVES + 1)], *TREE]


def lowest(*names):
    return min((REST_W[n] + v.co).z for n in names for v in O[n].data.vertices)


def rx(deg):
    return M.Rotation(math.radians(deg), 4, 'X')


def ry(deg):
    return M.Rotation(math.radians(deg), 4, 'Y')


def rz(deg):
    return M.Rotation(math.radians(deg), 4, 'Z')


T = M.Translation


class Pose:
    """World matrices of one frame; every piece not set follows its parent."""
    def __init__(self):
        self.w = {ROOT.name: M()}

    def parent(self, n):
        return self.world(O[n].parent.name)

    def world(self, n):
        if n not in self.w:
            # eyelids and angry brows wait inside the mask
            self.w[n] = self.parent(n) @ T(V(O[n]['rest']) + V((0, .13 if n.startswith(('Eyelid', 'Angry_Brow')) else 0, 0)))
        return self.w[n]

    def local(self, n, rot=M(), move=(0, 0, 0)):
        self.w[n] = self.parent(n) @ T(V(O[n]['rest']) + V(move)) @ rot

    def set(self, n, pos, rot=M()):
        self.w[n] = T(V(pos)) @ rot

    def reach(self, a, b, c, target, pole, rot=M(), start=None):
        """Two-bone reach: a (shoulder/hip), b (elbow/knee), c (wrist/ankle) lands on target."""
        p = V(start) if start is not None else self.parent(a) @ V(O[a]['rest'])
        r1, r2 = V(O[b]['rest']), V(O[c]['rest'])
        l1, l2 = r1.length, r2.length
        t = V(target)
        d = min((t - p).length, (l1 + l2) * .999)
        u = (t - p).normalized()
        x = (l1 * l1 + d * d - l2 * l2) / (2 * d)
        q = V(pole)
        q = (q - u * q.dot(u)).normalized()
        k = p + u * x + q * math.sqrt(max(0, l1 * l1 - x * x))
        self.set(a, p, r1.rotation_difference(k - p).to_matrix().to_4x4())
        self.set(b, k, r2.rotation_difference(p + u * d - k).to_matrix().to_4x4())
        self.set(c, p + u * d, rot)


GLOW = {'AFG_Lantern_Glow': .75, 'AFG_Mushroom_Glow': .22, 'AFG_Eye_Glow': .7}      # strength in the original form


def write(name, seconds, fn, glow=lambda m, t: GLOW[m], loop=True):
    """Creates the Action and stores one key per frame. fn(phase 0..1) -> Pose

    Without loop, the last frame is exactly phase 1."""
    n = round(seconds * bpy.context.scene.render.fps)
    if name in bpy.data.actions:
        bpy.data.actions.remove(bpy.data.actions[name])
    act = _criar(name, 1, n)
    last = n if loop else n - 1

    def curve(kind, slot, path, i, values):
        f = _bag(act, kind, slot).fcurves.new(path, index=i)
        for q, v in enumerate(values, 1):
            _por(f, q, v, 'LINEAR')
        f.update()
    val = {k: [[] for _ in range(6)] for k in ANIMATED}
    for q in range(n):
        ps = fn(q / last)
        for k in ANIMATED:
            m = ps.parent(k).inverted() @ ps.world(k)
            e = m.to_euler('XYZ')
            if q:
                e.make_compatible(Euler([val[k][3 + i][-1] for i in range(3)]))
            for i in range(3):
                val[k][i].append(m.translation[i])
                val[k][3 + i].append(e[i])
    for k in ANIMATED:
        for i in range(3):
            curve('OBJECT', k, 'location', i, val[k][i])
            curve('OBJECT', k, 'rotation_euler', i, val[k][3 + i])
    for m in GLOW:       # Blender only
        nd = next(x for x in bpy.data.materials[m].node_tree.nodes if x.type == 'BSDF_PRINCIPLED')
        curve('NODETREE', m, nd.inputs['Emission Strength'].path_from_id('default_value'), 0, [glow(m, q / last) for q in range(n)])
    usar(name)


# ================================================================ 1_Dormindo
def smooth(a, b, x):
    x = max(0, min(1, (x - a) / (b - a)))
    return x * x * (3 - 2 * x)


SKIRT = -lowest('Robe_Black')                    # hem on the ground
LANT = -lowest('Lantern', 'Lantern_Light')       # lantern standing on the ground
FINGERS = REST_W['Right_Hand'].z - lowest('Right_Hand')
DROP = -.74
PANEL = .13        # the front panel sinks a little more, or its top shows behind the bowed head


def breath(t):
    """Two breaths per loop: breathes in a little faster than it breathes out."""
    x = (2 * t) % 1
    return smooth(0, .42, x) if x < .42 else 1 - smooth(.42, .95, x)


def nod(t):
    """Head slips slowly, wakes itself up with a small jolt and settles again. Degrees."""
    return 11 * smooth(.50, .79, t) - 15 * smooth(.79, .825, t) + 4 * smooth(.835, .96, t)


def sleeping(t):
    p = Pose()
    b, lag, lag2 = breath(t), breath((t - .035) % 1), breath((t - .07) % 1)
    nd, nd2 = nod(t), nod((t - .018) % 1)
    jolt = smooth(.79, .82, t) - smooth(.82, .90, t)
    p.local('Torso', rx(13 - 2.2 * b - 1.2 * jolt), (0, .06, DROP + .030 * b))
    p.local('Cloak_Shoulders', rx(-1.6 * b), (0, 0, .032 * b))
    p.local('Cloak_Cowl', M(), (0, 0, .024 * b))
    p.local('Cloak_Back_Fold', rx(9 - 1.6 * lag), (0, -.11, .05 + .014 * lag))
    p.local('Cloak_Back', rx(-12 + 2.0 * lag), (0, 0, .11 + .008 * lag))
    # skirt closed on the ground like a stump, it doesn't breathe
    for n in ('Robe_Black', 'Robe_Green', 'Center_Panel', 'Belt'):
        p.set(n, REST_W[n] + V((0, .02, SKIRT - (PANEL if n == 'Center_Panel' else 0))))
    p.local('Hood', rx(25 + 2.6 * lag + nd) @ rz(4) @ ry(5))
    # antlers stay up like dry branches
    for n, s, k in (('Antler_Left', 1, .02), ('Antler_Right', -1, .05)):
        sw = math.sin(2 * math.pi * (2 * t + k))
        p.local(n, rx(-24 - .9 * nd2 - 1.6 * lag2) @ ry(s * (3 + .7 * sw)))
    for n in ('Left', 'Right'):
        p.local('Eye_' + n, move=(0, .13, 0))
        p.local('Eyelid_' + n)
    # left hand asleep on the lantern, right hand on the ground like a root
    lp = V((.97, -.74, 0))
    lantern = V((lp.x, lp.y, REST_W['Lantern'].z + LANT))
    p.reach('Left_Upper_Arm', 'Left_Forearm', 'Left_Hand', lantern - V(O['Lantern']['rest']), (.8, .5, -1))
    p.local('Lantern')
    p.reach('Right_Upper_Arm', 'Right_Forearm', 'Right_Hand', (-.76, -.14, FINGERS * .985 + .012), (-1, .5, 0), rx(8) @ ry(4))
    for s, n in ((1, 'Left'), (-1, 'Right')):
        p.set(n + '_Thigh', REST_W[n + '_Thigh'])     # legs stay rooted like trunks; the body settles down over them
    # leaves shaken loose by the jolt: they fall, lie on the ground, then sink into the grass
    for k, x0, y0, z0, st, side in ((1, -.62, -.78, 2.36, .80, 1), (2, .66, -.72, 2.30, .835, -1)):
        u = (t - st) % 1
        if u < .30:
            f = u / .30
            sw = math.sin(f * math.pi * 5) * (1 - f * .5)
            p.set(f'Falling_Leaf_{k}', (x0 + side * .16 * sw - side * .10 * f, y0 - .22 * f, z0 + (.02 - z0) * (f ** 1.15)),
                  rz(side * 200 * f) @ ry(28 * math.cos(f * math.pi * 5) * (1 - f)) @ rx(20 * (1 - f)))
        elif u < .80:
            p.set(f'Falling_Leaf_{k}', (x0 - side * .10, y0 - .22, .02 - .06 * smooth(.62, .80, u)), rz(side * 200))
    return p


def ember(m, t):
    """Lantern and mushrooms glow softly with the breathing."""
    lo, hi = {'AFG_Lantern_Glow': (.08, .45), 'AFG_Mushroom_Glow': (.08, .30), 'AFG_Eye_Glow': (.7, .7)}[m]
    return lo + (hi - lo) * breath(t)


# ================================================================ 2_Despertando
WAKE = .75
# real seconds -> time of the keys below: short scare, more frames for the leap, quick settle
WAKE_MAP = ((0, 0), (.085, .30), (.20, .70), (.375, .95), (.50, 1.18), (.75, 1.70))


def wake_time(phase):
    r = phase * WAKE
    for (a, x), (b, y) in zip(WAKE_MAP, WAKE_MAP[1:]):
        if r <= b:
            return x + (y - x) * (r - a) / (b - a)
    return WAKE_MAP[-1][1]


def kf(t, *keys):
    """Eased value between (seconds, value) keys; values may be numbers or tuples."""
    if t <= keys[0][0]:
        r = keys[0][1]
    elif t >= keys[-1][0]:
        r = keys[-1][1]
    else:
        for (a, x), (b, y) in zip(keys, keys[1:]):
            if t <= b:
                k = smooth(a, b, t)
                r = V(x).lerp(V(y), k) if isinstance(x, (tuple, V)) else x + (y - x) * k
                break
    return V(r) if isinstance(r, tuple) else r


def waking(phase):
    """Eyes snap open, he crouches, bursts up, stomps and settles in the original form (key times in WAKE_MAP)."""
    t = wake_time(phase)
    s0 = sleeping(0)
    p = Pose()
    yaw = 0
    shiver = math.sin(t * 75) * (smooth(.45, .55, t) - smooth(.66, .72, t))
    p.local('Torso', rz(yaw) @ rx(kf(t, (0, 13), (.22, 13), (.30, 11), (.45, 11.5), (.70, 16), (.93, -11), (1.18, 7), (1.42, -1.5), (1.65, 0)) + .7 * shiver),
            kf(t, (0, (0, .06, DROP)), (.45, (0, .06, DROP)), (.70, (0, .06, DROP - .045)), (.93, (0, .02, .11)), (1.10, (0, 0, .03)), (1.20, (0, -.02, -.085)), (1.42, (0, 0, .015)), (1.65, (0, 0, 0))))
    # clothes follow late
    p.local('Cloak_Shoulders', rx(kf(t, (.70, 0), (.90, 3), (1.08, -4), (1.28, 2), (1.5, 0))), (0, 0, kf(t, (.70, 0), (.88, -.035), (1.06, .05), (1.24, -.02), (1.45, 0))))
    p.local('Cloak_Cowl', M(), (0, 0, kf(t, (.72, 0), (.90, -.02), (1.08, .025), (1.3, 0))))
    k = kf(t, (.68, 1), (.92, 0))
    p.local('Cloak_Back_Fold', rx(9 * k + kf(t, (.75, 0), (.95, -3), (1.12, 9), (1.32, -1), (1.55, 0))), (0, -.11 * k, .05 * k))
    p.local('Cloak_Back', rx(kf(t, (0, -12), (.45, -12), (.70, -11), (.93, 4), (1.12, 15), (1.34, 2), (1.52, 4), (1.70, 0))),
            (0, 0, kf(t, (0, .11), (.45, .11), (.70, .165), (.92, 0))))
    # skirt opens again as the body rises, with a small bounce
    sk = V((0, kf(t, (.72, .02), (.95, 0)), kf(t, (.70, SKIRT), (.96, .06), (1.14, .02), (1.24, -.05), (1.42, .01), (1.6, 0))))
    turn = rz(yaw * .55)
    for n, d in (('Robe_Black', .0), ('Robe_Green', .0), ('Center_Panel', 1.), ('Belt', .0)):
        swing = d * kf(t, (.45, 0), (.70, 7), (.93, 6), (1.08, -13), (1.26, -2), (1.42, -6), (1.7, 0))
        p.w[n] = turn @ T(REST_W[n] + sk - V((0, 0, d * PANEL * kf(t, (.72, 1), (.95, 0))))) @ rx(swing)
    # head: opens the eyes still bowed, then whips up
    k = kf(t, (.70, 1), (.90, 0))
    p.local('Hood', rx(kf(t, (0, 25), (.22, 25), (.30, 15), (.45, 14), (.70, 24), (.94, -20), (1.18, 11), (1.40, -2), (1.66, 0)) + 1.0 * shiver) @ rz(4 * k) @ ry(5 * k))
    for n, s in (('Antler_Left', 1), ('Antler_Right', -1)):
        p.local(n, rx(kf(t, (0, -24), (.70, -26), (.90, 2), (1.04, 10), (1.24, -8), (1.42, 3), (1.62, 0))) @ ry(s * 3 * k))
    # eyes snap open in two frames
    o = smooth(.20, .29, t)
    for n in ('Left', 'Right'):
        p.local('Eye_' + n, move=(0, .13 * (1 - o), 0))
        p.local('Eyelid_' + n, move=(0, .13 * o, 0))
    # arms: claws open wide, then back to the body
    body = p.world('Torso') @ T(-REST_W['Torso'])
    own = kf(t, (.95, 0), (1.45, 1))
    lw0, rw0 = s0.world('Left_Hand').translation, s0.world('Right_Hand').translation
    lt = kf(t, (.68, lw0), (.80, (1.02, -.72, 1.35)), (.96, (1.12, -.50, 1.98)), (1.08, (1.10, -.52, 1.90)), (1.45, REST_W['Left_Hand']))
    rt = kf(t, (.68, rw0), (.78, (-1.02, -.40, 1.05)), (.95, (-1.26, -.48, 2.02)), (1.08, (-1.24, -.46, 1.95)), (1.45, REST_W['Right_Hand']))
    lt, rt = lt.lerp(body @ lt, own), rt.lerp(body @ rt, own)
    br = body.to_3x3()
    pl = kf(t, (.68, V((.8, .5, -1)).normalized()), (.95, V((.5, .6, -.8)).normalized()), (1.45, V(O['Left_Forearm']['rest']).normalized()))
    pr = kf(t, (.68, V((-1, .5, 0)).normalized()), (.95, V((-.5, .6, -.8)).normalized()), (1.45, V(O['Right_Forearm']['rest']).normalized()))
    face = lambda r: M.Identity(4).lerp(body.to_3x3().to_4x4(), own) @ r
    p.reach('Left_Upper_Arm', 'Left_Forearm', 'Left_Hand', lt, br @ pl, face(rx(kf(t, (.70, 0), (.95, -14), (1.45, 0)))))
    p.reach('Right_Upper_Arm', 'Right_Forearm', 'Right_Hand', rt, br @ pr,
            face(rx(kf(t, (.68, 8), (.80, 20), (.96, -115), (1.10, -105), (1.45, 0))) @ ry(kf(t, (.68, 4), (.95, 18), (1.45, 0)))))
    # lantern is yanked off the ground and swings until it settles
    u = max(0, t - .80)
    env = smooth(0, .14, u) * math.exp(-1.9 * u) * (1 - smooth(.40, .88, u))
    keep = p.world('Left_Hand').to_3x3().inverted().to_4x4()
    p.local('Lantern', keep @ rx(46 * env * math.sin(9.5 * u)) @ ry(26 * env * math.sin(9.5 * u + 1.1)))
    # legs: planted; the right foot is torn off the ground and stomps
    for n in ('Left', 'Right'):
        a, b, c = n + '_Thigh', n + '_Shin', n + '_Root_Foot'
        own2 = kf(t, (.80, 0), (1.10, 1))
        hip = REST_W[a].lerp(p.parent(a) @ V(O[a]['rest']), own2)
        f = REST_W[c].copy()
        tilt = 0
        if n == 'Right':
            f += V((-.03, -.14, .33)) * kf(t, (.84, 0), (1.04, 1), (1.17, 0))
            tilt = kf(t, (.84, 0), (.96, 16), (1.06, -12), (1.17, 0))
        p.reach(a, b, c, f, V(O[b]['rest']) + V((0, -.25 * kf(t, (.84, 0), (1.0, 1), (1.4, 0)), 0)), rx(tilt), hip)
    # every leaf is blown away by the leap and shoots into the grass before the end
    r = phase * WAKE
    for k in range(1, LEAVES + 1):
        n = f'Falling_Leaf_{k}'
        st = .235 + .012 * (k % 4)
        u, end = max(0, r - st), WAKE - .042 - st
        if phase >= 1 or (k > 2 and u <= 0):
            continue
        an = math.radians((-40, 45, -150, -80, -15, 20, 95, 155)[k - 1])
        out_d = V((math.sin(an), -math.cos(an), 0))
        if k <= 2:        # still in the air from the sleep
            m = s0.world(n)
            a, turn0 = m.translation.copy(), m.to_quaternion().to_matrix().to_4x4()
        else:
            a, turn0 = out_d * .45 + V((0, 0, (1.75, 1.45, 1.95, 1.6, 1.85, 1.5)[k - 3])), M()
        f = u / end
        g = 14.0
        up = (-.07 - a.z + g * end * end / 2) / end
        pos = a + out_d * 1.25 * (1 - (1 - f) ** 1.6) + V((0, 0, up * u - g * u * u / 2))
        side = 1 if k % 2 else -1
        p.set(n, pos, rz(side * 300 * f) @ ry(150 * f * (1 - f) * side) @ rx(120 * f * (1 - f)) @ turn0)
    # exact start on the first frame of the sleep, exact end on the original form
    out = Pose()
    if phase >= 1:
        return out
    w = smooth(0, .12, t)
    for n in ANIMATED:
        b = p.parent(n).inverted() @ p.world(n)
        if w < 1 and not n.startswith('Falling'):
            b = (s0.parent(n).inverted() @ s0.world(n)).lerp(b, w)
        out.w[n] = out.parent(n) @ b
    return out


def flare(m, phase):
    t = wake_time(phase)
    lo = ember(m, 0)
    return {'AFG_Eye_Glow': lambda: kf(t, (0, .7), (.20, .7), (.29, 2.6), (.60, 1.3), (.80, 1.3), (.95, 3.2), (1.35, 1.4), (1.70, .7)),
            'AFG_Lantern_Glow': lambda: kf(t, (0, lo), (.72, lo), (.90, 2.2), (1.05, .5), (1.18, 1.5), (1.40, .75)),
            'AFG_Mushroom_Glow': lambda: kf(t, (0, lo), (.74, lo), (.95, 1.0), (1.70, .22))}[m]()


# ================================================================ 3_Correndo
RUN = 14 / 24          # seconds per cycle (two steps)
STANCE, STRIDE = .40, .47


def foot(u):
    """(y, height, pitch) of a running foot. u = 0 when it lands in front."""
    u %= 1
    if u < STANCE:
        return -STRIDE + 2 * STRIDE * u / STANCE, 0, 0
    v = (u - STANCE) / (1 - STANCE)
    m = 2 * STRIDE * (1 - STANCE) / STANCE            # keeps the ground speed at both ends
    y = (2 * v ** 3 - 3 * v * v + 1) * STRIDE + (v ** 3 - 2 * v * v + v) * m - (3 * v * v - 2 * v ** 3) * STRIDE + (v ** 3 - v * v) * m
    return y, .36 * math.sin(math.pi * v ** .85), 42 * math.sin(math.pi * min(1, v / .62)) ** 1 - 16 * math.sin(math.pi * max(0, (v - .62) / .38))


def running(f):
    """Heavy run in place, leaning forward, cloak and lantern dragged by the wind."""
    p = Pose()
    w = 2 * math.pi
    c, s1 = math.cos(w * f), math.sin(w * f)                       # once per cycle: left foot lands at f = 0
    two = lambda lag: math.cos(2 * w * (f - .20 - lag))            # twice per cycle: 1 = lowest, on the supporting leg
    dz = -.180 - .050 * two(0)
    p.local('Torso', rz(9 * c) @ ry(-3.5 * math.sin(w * (f + .05))) @ rx(17 + 3 * two(.03)), (0, -.02, dz))
    p.local('Cloak_Shoulders', rx(-2.5 * two(.10)), (0, 0, -.022 * two(.10)))
    p.local('Cloak_Cowl', M(), (0, 0, -.012 * two(.08)))
    p.local('Cloak_Back_Fold', rx(5 + 4 * two(.16)), (0, 0, .01))
    p.local('Cloak_Back', rz(-6 * math.cos(w * (f - .08))) @ rx(27 + 8 * two(.20)) @ ry(4 * math.sin(w * (f - .1))))
    # skirt drags behind, so the knees come out through the opening
    hips = rz(-6 * c)
    for n, a, b, lag in (('Robe_Black', 20, 5, .14), ('Robe_Green', 18, 4, .11), ('Center_Panel', 9, 9, .16), ('Belt', 9, 1.5, .03)):
        p.w[n] = T(REST_W[n] + V((0, -.02, dz + .04))) @ hips @ rx(a + b * two(lag))
    # head fixed on the target, chin slightly down
    p.local('Hood', rx(-9 - 3.5 * two(.09)) @ ry(2.5 * s1) @ rz(-8 * math.cos(w * (f - .03))))
    for n, s in (('Antler_Left', 1), ('Antler_Right', -1)):
        p.local(n, rx(3 + 2.6 * two(.18)) @ ry(s * .8 * two(.22)))
    # anger: brows down over eyes turned inwards
    for s, n in ((1, 'Left'), (-1, 'Right')):
        p.local('Angry_Brow_' + n, ry(s * 1.5 * two(.05)), (0, 0, -.003 * two(.05)))
        p.local('Eye_' + n, ry(-s * 9), (0, 0, -.004))
    # right claw pumps against the right leg, left arm holds the lantern away from the body
    body = p.world('Torso') @ T(-REST_W['Torso'])
    br = body.to_3x3()
    c2 = math.cos(w * (f - .03))
    rt = V((-.90 + .04 * c2, -.12 - .52 * c2, 1.52 + .20 * c2 + .10 * c2 * c2))
    lt = V((1.00, -.40 + .15 * c2, 1.56 - .025 * two(.12)))
    p.reach('Right_Upper_Arm', 'Right_Forearm', 'Right_Hand', body @ rt, br @ V((-.45, .8, -.5)), br.to_4x4() @ rx(-38 - 40 * c2) @ ry(8))
    p.reach('Left_Upper_Arm', 'Left_Forearm', 'Left_Hand', body @ lt, br @ V((.5, .7, -.7)), rz(5 * c) @ rx(6))
    keep = p.world('Left_Hand').to_3x3().inverted().to_4x4()
    p.local('Lantern', keep @ rx(20 + 9 * two(.24)) @ ry(9 * math.sin(w * (f - .15))))
    # legs
    for s, n, u in ((1, 'Left', f), (-1, 'Right', f + .5)):
        y, z, pitch = foot(u)
        a = REST_W[n + '_Root_Foot']
        p.reach(n + '_Thigh', n + '_Shin', n + '_Root_Foot', (s * (.33 - .05 * z), y, a.z + z), (s * .12, -1, .15), rx(pitch))
    return p


# ================================================================ 4_Ataque
HIT = 1.0                        # real seconds; the slap lands at 0.57 s
WIND, SLAP = 1.50, 1.7324        # end of the wind-up and moment of the slap, in the time of the keys (0 to 3)
HIT_MAP = ((0, 0), (9 / 23, WIND), (13 / 23, SLAP), (16 / 23, 2.10), (1, 3.0))      # phase -> time of the keys


def hit_time(phase):
    for (a, x), (b, y) in zip(HIT_MAP, HIT_MAP[1:]):
        if phase <= b:
            return x + (y - x) * (phase - a) / (b - a)
    return HIT_MAP[-1][1]


def strike(t, pre, post, power=2.0):
    """Eased keys before the slap and after it; between them it only accelerates."""
    if t <= WIND:
        return kf(t, *pre)
    if t >= SLAP:
        return kf(t, *post)
    a, b, k = kf(WIND, *pre), kf(SLAP, *post), ((t - WIND) / (SLAP - WIND)) ** power
    return a.lerp(b, k) if isinstance(a, V) else a + (b - a) * k


def slap_body(p, t):
    """Torso of the attack. Returns yaw, lean."""
    yaw = strike(t, [(0, 0), (.32, 7), (.90, -20), (1.50, -30)], [(SLAP, 26), (2.12, 24), (2.70, 0)], 1.5)
    lean = strike(t, [(0, 0), (.32, 9), (.90, -7), (1.30, -10), (1.50, -15)], [(SLAP, 48), (1.84, 43), (1.98, 46), (2.15, 45), (2.62, -3), (2.88, 0)], 1.5)
    roll = strike(t, [(0, 0), (.32, -4), (.90, 7), (1.50, 11)], [(SLAP, -12), (2.12, -11), (2.65, 0)], 1.5)
    shiver = .6 * math.sin(t * 70) * (smooth(.62, .75, t) - smooth(1.44, 1.52, t))
    mv = strike(t, [(0, (0, 0, 0)), (.32, (0, .02, -.09)), (.90, (0, .03, -.06)), (1.50, (0, .05, -.07))],
                [(SLAP, (0, -.32, -.53)), (1.84, (0, -.32, -.48)), (1.98, (0, -.32, -.515)), (2.15, (0, -.31, -.51)), (2.62, (0, 0, -.03)), (2.88, (0, 0, 0))], 1.5)
    p.local('Torso', rz(yaw) @ rx(lean + shiver) @ ry(roll), mv)
    return yaw, lean, mv


def grown(t, a, b, c, d):
    """0 hidden, 1 grown: grows from a to b, shrinks from c to d."""
    return smooth(a, b, t) - smooth(c, d, t)


def along(points, g):
    """Point at g (0..1) of a path."""
    x = g * (len(points) - 1)
    k = min(int(x), len(points) - 2)
    return points[k].lerp(points[k + 1], x - k)


def point_z(d):
    return V((0, 0, 1)).rotation_difference(d)


def slap_wrist():
    """Where the giant hand lies on the ground: wrist position and how much the palm slopes (degrees)."""
    p = Pose()
    slap_body(p, SLAP)
    w = p.world('Torso') @ V(O['Right_Upper_Arm']['rest']) + V((.06, -.46, -.90)).normalized() * .90
    return w, math.degrees(math.asin(max(-1, min(1, (w.z - .135) / (LOG + .12)))))


def slapping(phase):
    """Times of the keys: 0-.3 gathers, .3-.9 raises the arm, .6-1.35 the hand grows into a tree, 1.5 wound up, 1.74 slap, 2.1-2.7 wood goes back."""
    t = hit_time(phase)
    p = Pose()
    if phase <= 0 or phase >= 1:
        return p
    yaw, lean, mv = slap_body(p, t)
    after = max(0, t - SLAP)
    ring = math.exp(-7 * after) * math.sin(26 * after) if t > SLAP else 0
    # clothes
    p.local('Cloak_Shoulders', rx(strike(t, [(0, 0), (.9, -2), (1.5, -3)], [(SLAP, 3), (1.86, -4), (2.05, 0)])), (0, 0, .03 * ring))
    p.local('Cloak_Back_Fold', rx(strike(t, [(0, 0), (.9, 1), (1.5, 2)], [(SLAP, 3), (1.90, 8), (2.15, 4), (2.6, 3), (2.9, 0)])))
    p.local('Cloak_Back', rx(strike(t, [(0, 0), (.32, 3), (.9, 9), (1.5, 15)], [(SLAP, 16), (1.90, -4), (2.10, -9), (2.35, 6), (2.62, 12), (2.92, 0)])))
    sk = V((mv.x, mv.y * .75, max(SKIRT, mv.z * .55)))
    for n, a, lag in (('Robe_Black', .16, .04), ('Robe_Green', .13, .03), ('Belt', .10, 0), ('Center_Panel', -.10, .06)):
        l2 = slap_body(Pose(), max(0, t - lag))[1]
        p.w[n] = T(REST_W[n] + sk) @ rz(yaw * .45) @ rx(l2 * a)
    # bent over, the front panel goes with the chest, or its top would show behind the neck
    p.w['Center_Panel'] = p.w['Center_Panel'].lerp(p.world('Torso') @ T(O['Center_Panel']['rest']), smooth(5, 38, lean))
    # head keeps staring at the target
    p.local('Hood', ry(strike(t, [(0, 0), (.9, 3), (1.5, 10)], [(SLAP, 0), (3, 0)], 3)) @ rz(-yaw * .75) @ rx(-lean * .52 + strike(t, [(0, 0), (.32, 4), (.9, 6), (1.5, 5)], [(SLAP, 2), (1.82, 9), (2.0, 2), (2.6, 4), (2.9, 0)])))
    for n, s in (('Antler_Left', 1), ('Antler_Right', -1)):
        p.local(n, rx(strike(t, [(0, 0), (.9, 3), (1.5, 4)], [(SLAP, 8), (1.82, -9), (1.94, 4), (2.10, -1), (2.45, 3), (2.7, 0)])))
    # anger
    an = grown(t, .10, .28, 2.55, 2.85)
    for s, n in ((1, 'Left'), (-1, 'Right')):
        p.local('Angry_Brow_' + n, move=(0, .13 * (1 - an), 0))
        p.local('Eye_' + n, ry(-s * 9 * an), (0, 0, -.004 * an))
    # left arm balances with the lantern, which stays upright and swings
    lt = strike(t, [(0, REST_W['Left_Hand']), (.32, (.90, -.44, 1.46)), (.90, (1.02, -.46, 1.58)), (1.50, (1.04, -.50, 1.66))],
                [(SLAP, (1.20, -.36, 1.36)), (1.86, (1.21, -.32, 1.30)), (2.12, (1.20, -.34, 1.33)), (2.75, REST_W['Left_Hand'])], 1.4)
    k = grown(t, 0, .3, 2.3, 2.85)
    p.reach('Left_Upper_Arm', 'Left_Forearm', 'Left_Hand', lt, V(O['Left_Forearm']['rest']).normalized().lerp(V((.6, .5, -.6)), k), rz(yaw * .35))
    env = math.exp(-2.4 * after) * (1 - smooth(.75, 1.2, after)) * (t > SLAP)
    p.local('Lantern', rz(-yaw * .35) @ rx(strike(t, [(0, 0), (.9, -6), (1.5, -4)], [(SLAP, 14), (2.0, 0)]) - 30 * env * math.sin(7.5 * after)) @ ry(14 * env * math.sin(7.5 * after + .6)))

    # right arm: up to the side, then an overhead arc to the ground
    sh = p.world('Torso') @ V(O['Right_Upper_Arm']['rest'])
    ground, slope = slap_wrist()
    up = V((-.80, .10, .62)).normalized()
    rest = REST_W['Right_Hand']
    if t <= .90:
        wr = kf(t, (0, rest), (.32, (-.88, .10, 1.24)), (.60, (-1.32, -.02, 1.80)), (.90, sh + up * .90))
    elif t <= WIND:
        wr = sh + up * .90
    elif t <= SLAP:
        u = ((t - WIND) / (SLAP - WIND)) ** 1.8
        a, m, b = up, V((-.55, -.95, .75)), (ground - sh).normalized()
        wr = sh + (a * (1 - u) ** 2 + m * 2 * u * (1 - u) + b * u * u).normalized() * (.90 + ((ground - sh).length - .90) * u)
    else:
        wr = kf(t, (2.10, ground), (2.46, (-1.14, -.58, 1.34)), (2.86, rest))
    pole = kf(t, (0, V(O['Right_Forearm']['rest']).normalized()), (.6, V((-.3, .6, -.8)).normalized()), (WIND, V((-.3, .7, -.6)).normalized()),
              (SLAP, V((-.9, .3, .3)).normalized()), (2.15, V((-.9, .3, .3)).normalized()), (2.86, V(O['Right_Forearm']['rest']).normalized()))
    flip = ry(180).to_quaternion()
    wound = (rz(-14) @ rx(-20) @ ry(-32)).to_quaternion()
    raised = (rz(-6) @ rx(-6) @ ry(-24)).to_quaternion()
    flat = (rz(12) @ rx(90 + slope)).to_quaternion()
    if t <= .85:
        H = rx(10 * grown(t, 0, .32, .32, .7)).to_quaternion() @ (ry(kf(t, (0, 0), (.30, 4), (.85, 156))) @ ry(-180)).to_quaternion()
        H = H.slerp(raised, smooth(.6, .85, t))
    elif t <= WIND:
        H = raised.slerp(wound, smooth(1.15, WIND, t))
    elif t <= SLAP:
        k = ((t - WIND) / (SLAP - WIND)) ** 1.9        # over the shoulder, not around it
        over = (rz(4) @ rx(38) @ ry(-18)).to_quaternion()
        H = wound.slerp(over, k).slerp(over.slerp(flat, k), k)
    else:
        q0 = ry(-180).to_quaternion()
        if q0.dot(flat) < 0:
            q0.negate()
        H = flat.slerp(q0, smooth(2.12, 2.80, t))
    H = H.to_matrix().to_4x4()
    p.reach('Right_Upper_Arm', 'Right_Forearm', 'Right_Hand', wr, pole, H @ ry(180))
    wr = p.w['Right_Hand'].translation.copy()
    el = p.w['Right_Forearm'].translation.copy()

    # ---- the wood runs down the arm and unfolds
    body = p.world('Torso')
    chest = body @ V(O['Tree_Wrist']['rest'])
    bq = body.to_quaternion()

    def ride(n, g, path, rot):
        if g > 0:
            # lies along the upper arm before it leaves the chest, then turns to its own direction
            q = bq.slerp(point_z(el - sh), smooth(0, .8 / len(path), g)).slerp(rot, smooth(.98 / len(path), 1, g))
            p.w[n] = T(along([chest] + path, g)) @ q.to_matrix().to_4x4()
    ride('Tree_Upper_Arm', grown(t, .50, .72, 2.52, 2.72), [sh], point_z(el - sh))
    ride('Tree_Forearm', grown(t, .55, .82, 2.48, 2.72), [sh, el], point_z(wr - el))
    ride('Tree_Wrist', grown(t, .60, .92, 2.42, 2.70), [sh, el, wr - H.to_3x3() @ V((0, 0, .05))], H.to_quaternion())
    # curl of the fingers: closed while they grow, burst open, trail behind the slap, flat on the ground
    for i, (x, a, l) in enumerate(LOGS, 1):
        d = .018 * (i - 1)
        g = [grown(t, .86 + d, 1.06 + d, 2.28 - d, 2.46 - d), grown(t, .97 + d, 1.16 + d, 2.20 - d, 2.38 - d),
             grown(t, 1.05 + d, 1.24 + d, 2.13 - d, 2.31 - d), grown(t, 1.12 + d, 1.32 + d, 2.06 - d, 2.24 - d)]
        low = 6 if i in (1, 4) else 2       # the outer fingers start higher
        c1 = strike(t, [(.9, 55), (1.12 + d, 50), (1.30 + d, -14), (1.42, 8), (1.50, 4)], [(SLAP, low - slope), (1.80, low - slope - 3), (1.90, low - slope), (2.10, low - slope), (2.35, 10)], 2)
        c2 = strike(t, [(.9, 65), (1.16 + d, 60), (1.34 + d, -8), (1.45, 14), (1.50, 10)], [(SLAP, 3), (2.10, 3), (2.35, 10)], 2)
        drag = -16 * math.sin(math.pi * max(0, min(1, (t - WIND) / (SLAP - WIND)))) - 3 * abs(ring)
        fan = 1 + .25 * strike(t, [(1.3, 1), (1.5, 0)], [(SLAP, 1.2), (2.2, 0)], 2)
        p.w[f'Tree_Palm_{i}'] = p.world('Tree_Wrist') @ T(V((x, 0, .10 + .03 * (i in (2, 3)))) * g[0]) @ ry(a * fan * g[0])
        for j, (L, c) in enumerate(((LOG * l, c1), (SEG[0] * l, c2), (SEG[1] * l, c2 * .8)), 1):
            up_n = f'Tree_Palm_{i}' if j == 1 else f'Tree_Finger_{i}_{j - 1}'
            k = g[j]
            p.w[f'Tree_Finger_{i}_{j}'] = p.world(up_n) @ T((0, 0, (L - .05) * k)) @ rx((c + drag * (.5, .8, 1)[j - 1]) * k)
    g = [grown(t, .92, 1.12, 2.26, 2.44), grown(t, 1.04, 1.24, 2.16, 2.34), grown(t, 1.12, 1.32, 2.08, 2.26)]
    c = strike(t, [(1.0, 45), (1.2, 40), (1.36, -8), (1.5, 10)], [(SLAP, 0), (2.1, 0), (2.3, 15)], 2)
    p.w['Tree_Thumb_1'] = p.world('Tree_Wrist') @ T(V((.17, -.03, .10)) * g[0]) @ ry((52 - 30 * math.sin(math.pi * max(0, min(1, (t - 1.44) / (SLAP - 1.44))))) * g[0]) @ rx(c * .4 * g[0])
    p.w['Tree_Thumb_2'] = p.world('Tree_Thumb_1') @ T((0, 0, .38 * g[1])) @ ry(-14 * g[1]) @ rx((c + drag * .5) * g[1])
    p.w['Tree_Thumb_3'] = p.world('Tree_Thumb_2') @ T((0, 0, .32 * g[2])) @ ry(-10 * g[2]) @ rx((c + drag * .5) * g[2])

    # legs: right foot rooted, left foot steps into the slap
    for s, n in ((1, 'Left'), (-1, 'Right')):
        f = REST_W[n + '_Root_Foot'].copy()
        tilt = 0
        if s == 1:
            st = grown(t, 1.52, 1.72, 2.26, 2.54)
            lift = math.sin(math.pi * smooth(1.50, 1.72, t)) * .17 + math.sin(math.pi * smooth(2.26, 2.54, t)) * .13
            f += V((.05 * st, -.42 * st, lift))
            tilt = -40 * lift
        p.reach(n + '_Thigh', n + '_Shin', n + '_Root_Foot', f, V(O[n + '_Shin']['rest']).lerp(V((s * .25, -1, .1)), grown(t, 0, .3, 2.5, 2.85)), rx(tilt))

    # leaves travel nested in the wood and burst out from under the slap
    if t > .62:
        for k in range(1, LEAVES + 1):
            n = f'Falling_Leaf_{k}'
            u = t - SLAP
            if u <= 0:
                p.w[n] = p.world('Tree_Wrist') @ T((0, 0, .16)) @ rx(90)
                continue
            an = math.radians(k * 45 + 14)
            o = V((math.sin(an), -math.cos(an), 0))
            c0 = ground + V((.13, -.62, 0))
            v0 = 1.9 + .25 * (k % 3)
            end = 2 * v0 / 5.2
            w = min(u, end)
            pos = V((c0.x, c0.y, .12)) + o * (.25 + 1.15 * (1 - math.exp(-2.6 * w))) + V((0, 0, v0 * w - 2.6 * w * w - .10 * min(1, w / end)))
            pos.z -= .10 * smooth(2.70, 2.95, t)
            air = 1 - smooth(.6 * end, end, w)
            p.w[n] = T(pos) @ rz(300 * w * (1 if k % 2 else -1) + 40 * k) @ ry(air * 60 * math.sin(u * 9 + k)) @ rx(air * 50 * math.sin(u * 8 + 2 * k))
    return p


def slap_glow(m, phase):
    t = hit_time(phase)
    return {'AFG_Eye_Glow': lambda: kf(t, (0, .7), (.3, 1.5), (1.4, 2.0), (SLAP, 3.0), (2.1, 1.4), (3, .7)),
            'AFG_Lantern_Glow': lambda: kf(t, (0, .75), (.6, .75), (1.3, 1.1), (1.70, 1.1), (SLAP + .04, 2.0), (2.2, .75)),
            'AFG_Mushroom_Glow': lambda: kf(t, (0, .22), (.6, .22), (1.3, .9), (1.8, 1.0), (2.6, .22))}[m]()


if __name__ != 'afg_test':
    write('0_Original', 2, lambda t: Pose())        # the standing form, also the neutral pose of the others
    write('1_Dormindo', 10, sleeping, ember)
    write('2_Despertando', WAKE, waking, flare, loop=False)
    write('3_Correndo', RUN, running, lambda m, f: {'AFG_Lantern_Glow': .95, 'AFG_Mushroom_Glow': .22, 'AFG_Eye_Glow': 1.5}[m])
    write('4_Ataque', HIT, slapping, slap_glow, loop=False)
    result = {'conferir': conferir(), 'animacoes': [a.name for a in animacoes()]}
