"""Animations of the Humanoid Harpy. Run inside Blender with Harpy_Humanoid.blend open.
Only location, rotation and scale, one key per frame (no shape keys, so it can go to Roblox).
1_Idle_na_base, 6 s loop: hovers beating the wings once per second, blinks once, and three small feathers fall.
2_Voando, 2 s loop: flies in place, body and head leaning forward, four frantic wing beats per second.
3_Atacando, 0.75 s: throws the body back and rakes the air with the right foot, then the left. Starts and ends on frame 1 of the idle.
In all of them she blinks, dark and purple flames rise from her back, and the wing feathers twinkle.
The aura and the glow use their own shining materials (HH_Aura, HH_Aura_Dark, HH_Glow), not the palette.
The eyelids and the falling feathers are made here if they are missing, and are hidden with scale 0.
Rebuilds only the animations named in ONLY (default: all), so hand edits in the others survive."""
import bpy, math
from mathutils import Vector as V, Matrix
from mathutils.bvhtree import BVHTree

P = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\.claude\skills\animacoes-no-mesmo-modelo\scripts"
exec(open(P + r"\animacoes.py", encoding="utf-8").read())
ONLY = globals().get("ONLY")
FPS = bpy.context.scene.render.fps
O = bpy.data.objects
BUILD = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\Harpy_Humanoid\build_harpy_humanoid.py"
sin, cos, pi, rad = math.sin, math.cos, math.pi, math.radians
K = .375                                                     # studs per unit of the build script

BONES = ['Torso', 'Head', 'Tail', 'Hip_Feathers', 'Hair_Cowlick'] + [f'{s}_{b}' for s in ('Left', 'Right') for b in
         ('Upper_Arm', 'Forearm', 'Hand', 'Thigh', 'Shin', 'Foot', 'Head_Tuft')]
LIDS = ['Left_Eyelid', 'Right_Eyelid']
SLASH = ['Claw_Slash_Right', 'Claw_Slash_Left']
# flames of the aura: where they start on the back (x, y, z from the torso's joint), size, moment of the cycle, dark or purple
WISPS = [(x * .001, y * .001, z * .001, size, phase, dark) for x, y, z, size, phase, dark in (
    (-60, 105, 60, 1.00, .00, 1), (60, 105, 80, 1.00, .50, 1), (0, 115, 190, 1.15, .28, 1), (-150, 120, 200, .95, .66, 1), (150, 120, 200, .95, .14, 1),
    (-105, 135, 150, 1.10, .36, 0), (105, 135, 130, 1.10, .86, 0), (-215, 135, 250, 1.00, .08, 0), (215, 135, 250, 1.00, .58, 0), (0, 140, 90, 1.10, .74, 0),
    (-35, 140, 260, 1.05, .46, 0), (45, 140, 240, 1.05, .94, 0),
    (-235, 125, 150, 1.25, .40, 1), (235, 125, 150, 1.25, .90, 1), (-170, 145, 60, 1.05, .20, 0), (170, 145, 60, 1.05, .70, 0),
    (-250, 140, 90, .95, .82, 0), (250, 140, 90, .95, .32, 0))]
AURA = [f'Aura_Flame_{i + 1:02}' for i in range(len(WISPS))]
SPARKS = [f'{s}_Wing_Spark_{i}' for s in ('Left', 'Right') for i in (1, 2, 3, 4, 5)]
VEINS = ['Left_Wing_Hand_Glow', 'Left_Wing_Forearm_Glow', 'Right_Wing_Hand_Glow', 'Right_Wing_Forearm_Glow']
FALL = ['Falling_Feather_1', 'Falling_Feather_2', 'Falling_Feather_3']


# ---------------------------------------------------------------- extra pieces
def mesh_object(name, verts, faces, uvs, mats, index, col, parent, loc):
    old = O.get(name)
    if old:
        me = old.data
        O.remove(old)
        bpy.data.meshes.remove(me)
    me = bpy.data.meshes.new(name)
    me.from_pydata([tuple(v) for v in verts], [], faces)
    for m in mats:
        me.materials.append(m)
    layer = me.uv_layers.new(name='UVMap')
    for p, i in zip(me.polygons, index):
        p.material_index = i
        p.use_smooth = True
        for l in p.loop_indices:
            layer.data[l].uv = uvs[p.index]
    ob = O.new(name, me)
    col.objects.link(ob)
    ob.parent = parent
    ob.location = loc
    return ob


def uv_of(ob, test):
    """Palette place of the first face of ob that passes the test."""
    me = ob.data
    p = next(p for p in me.polygons if test(p))
    return tuple(me.uv_layers[0].data[p.loop_start].uv)


def table(tab, x):
    for (a, p), (b, q) in zip(tab, tab[1:]):
        if x <= b:
            return p + (q - p) * max(0, (x - a) / (b - a))
    return tab[-1][1]


def make_lids():
    """Skin that covers the whole eye, with the dark line of the lashes. It hangs from its top edge: scale Z closes it."""
    head = O['Head']
    hv = [v.co.copy() for v in head.data.vertices]
    tree = BVHTree.FromPolygons(hv, [tuple(p.vertices) for p in head.data.polygons])
    top = [(-.140, .03), (-.10, .110), (-.055, .147), (0, .167), (.055, .179), (.14, .190), (.19, .190), (.214, .14)]
    low = [(-.140, -.03), (-.088, -.096), (-.01, -.137), (.08, -.150), (.115, -.152), (.158, -.105), (.19, .0), (.214, .09)]
    line = [(-.115, -.018), (-.07, -.052), (0, -.078), (.06, -.080), (.12, -.058), (.165, -.012), (.198, .030)]
    n, ROWS = 14, (0, .05, .25, .5, .75, .95, 1)
    m = len(ROWS)
    for s, nm in ((1, 'Left'), (-1, 'Right')):
        eye = O[f'{nm}_Eye']
        base = eye.location                                  # in the head, at (.272, -.55, 2.695) of the build script
        black = uv_of(eye, lambda p: eye.data.materials[p.material_index].name == 'HH_Eyes')
        hinge = V((base.x, base.y, base.z + .19 * K))

        def on(x, z, o):
            """Point of the face at the eye's (x, z), pushed out by o."""
            q = V((s * min(x + .272, .480) * K, -1, base.z + z * K))
            h, d, i, _ = tree.ray_cast(q, V((0, 1, 0)))
            d = d if d.y < 0 else -d
            return h + (d + V((0, -.5, 0))).normalized() * o * K - hinge, i
        verts, faces, uvs, index = [], [], [], []
        xs = [-.140 + .354 * i / n for i in range(n + 1)]
        for x in xs:
            a, b = table(top, x) + .008, table(low, x) - .016
            for j, k in enumerate(ROWS):          # the first and last rows are close to the rim, so the eye never shows through
                edge = k in (0, 1) or x in (xs[0], xs[-1])
                verts.append(on(x, a + (b - a) * k, -.004 if edge else .040)[0])
        me = head.data
        for i in range(n):
            for j in range(m - 1):
                f = [i * m + j, i * m + j + 1, i * m + j + m + 1, i * m + j + m]
                faces.append(f if s > 0 else f[::-1])
                hit = on(xs[i] + .012, 0, 0)[1]
                uvs.append(tuple(me.uv_layers[0].data[me.polygons[hit].loop_start].uv))
                index.append(0)
        k = len(verts)
        lx = [-.115 + .313 * i / 12 for i in range(13)]
        for i, x in enumerate(lx):
            w = .004 + .013 * sin(pi * min(1, .15 + i / 13)) ** .7
            verts += [on(x, table(line, x) + w, .047)[0], on(x, table(line, x) - w, .047)[0]]
        for i in range(12):
            f = [k + 2 * i, k + 2 * i + 1, k + 2 * i + 3, k + 2 * i + 2]
            faces.append(f if s > 0 else f[::-1])
            uvs.append(black)
            index.append(1)
        mesh_object(f'{nm}_Eyelid', verts, faces, uvs, [bpy.data.materials['HH_Skin'], bpy.data.materials['HH_Eyes']], index,
                    bpy.data.collections['HH_Head_And_Face'], head, hinge)


def make_nape():
    """Dark hair over the back of the head: when she leans forward, the nape shows under the locks."""
    head, hair = O['Head'], O['Hair_Back']
    me, uv = head.data, hair.data.uv_layers[0].data
    dark = min((tuple(uv[l].uv) for p in hair.data.polygons if hair.data.materials[p.material_index].name == 'HH_Hair' for l in p.loop_indices), key=lambda c: c[0])
    use = [p for p in me.polygons if p.center.z < .40 and (p.center.y > .035 or p.center.y > -.09 and p.normal.z < -.45)]
    ids = {i: n for n, i in enumerate(sorted({i for p in use for i in p.vertices}))}
    verts = [me.vertices[i].co + me.vertices[i].normal * .004 for i in ids]
    mesh_object('Hair_Nape', verts, [[ids[i] for i in p.vertices] for p in use], [dark] * len(use), [bpy.data.materials['HH_Hair']],
                [0] * len(use), bpy.data.collections['HH_Hair'], head, (0, 0, 0))


def make_feathers():
    """Three small feathers in the wing's colours: pale quill, purple blade, dark tip."""
    top = bpy.data.collections['Harpy_Humanoid']
    col = bpy.data.collections.get('HH_Falling_Feathers')
    if not col:
        col = bpy.data.collections.new('HH_Falling_Feathers')
        top.children.link(col)
    wing = O['Left_Wing_Hand']
    uv = wing.data.uv_layers[0].data
    rows = sorted({round(uv[p.loop_start].uv.y, 4) for p in wing.data.polygons})     # the two feather rows of the palette
    best = lambda y: max((tuple(uv[p.loop_start].uv) for p in wing.data.polygons if abs(uv[p.loop_start].uv.y - y) < .001), key=lambda c: c[0])
    cnt = lambda y: sum(abs(uv[p.loop_start].uv.y - y) < .001 for p in wing.data.polygons)
    img = bpy.data.images['HH_Palette']
    px, W, H = img.pixels[:], *img.size

    def sat(y):
        x = int(best(y)[0] * W)
        c = px[(int(y * H) * W + x) * 4:][:3]
        return max(c) - min(c)
    rows.sort(key=sat)
    dark, blade = best(rows[0]), best(rows[-1])
    L, B = .125, .030
    prof = [(-.5, .10), (-.34, .10), (-.30, .55), (-.10, .95), (.10, 1), (.26, .82), (.38, .48), (.5, 0)]
    for n, name in enumerate(FALL):
        g = 1 - .10 * n
        verts, faces, uvs = [], [], []
        for x, w in prof:
            z = -.10 * (x * L) ** 2 / L * 4                  # gentle arch along the quill
            verts += [V((x * L, -w * B, z)) * g, V((x * L, 0, z + .007 * (w > 0))) * g, V((x * L, w * B, z)) * g, V((x * L, 0, z - .004 * (w > 0))) * g]
        for i in range(len(prof) - 1):
            for j in range(4):
                a, b = i * 4 + j, i * 4 + (j + 1) % 4
                f = [a, a + 4, b + 4, b] if i < len(prof) - 2 else [a, len(verts) - 1, b]
                faces.append(f)
                uvs.append(dark if i >= 5 else blade)
        ob = mesh_object(name, verts, faces, uvs, [bpy.data.materials['HH_Feathers']], [0] * len(faces), col, O['Harpy_Root'], (0, 0, 0))
        import bmesh
        bm = bmesh.new()
        bm.from_mesh(ob.data)
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-6)
        bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context='VERTS')
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
        bmesh.ops.triangulate(bm, faces=bm.faces[:])
        bm.to_mesh(ob.data)
        bm.free()
        ob.data.set_sharp_from_angle(angle=rad(24))


def glow_material(name, colour, strength, alpha):
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    if not m.node_tree:
        m.use_nodes = True
    nt = m.node_tree
    nt.nodes.clear()
    out, mix = nt.nodes.new('ShaderNodeOutputMaterial'), nt.nodes.new('ShaderNodeMixShader')
    clear, em = nt.nodes.new('ShaderNodeBsdfTransparent'), nt.nodes.new('ShaderNodeEmission')
    em.inputs['Color'].default_value, em.inputs['Strength'].default_value = (*colour, 1), strength
    nt.links.new(clear.outputs[0], mix.inputs[1])
    nt.links.new(em.outputs[0], mix.inputs[2])
    nt.links.new(mix.outputs[0], out.inputs['Surface'])
    mix.inputs[0].default_value = alpha
    m.surface_render_method = 'BLENDED' if alpha < 1 else 'DITHERED'
    m.use_backface_culling = True
    m.diffuse_color = (*colour, alpha)
    return m


def make_aura():
    top = bpy.data.collections['Harpy_Humanoid']
    col = bpy.data.collections.get('HH_Aura')
    if not col:
        col = bpy.data.collections.new('HH_Aura')
        top.children.link(col)
    root = O['Harpy_Root']
    dark = glow_material('HH_Aura_Dark', (.014, .002, .040), 1, .86)
    purple = glow_material('HH_Aura', (.30, .035, .95), 1.6, .62)
    shine = glow_material('HH_Glow', (.50, .16, 1.0), 1.7, 1)
    # flames: a teardrop with a bent tip
    prof = [(0, .25), (.10, .72), (.26, 1), (.45, .86), (.64, .55), (.82, .26), (1, 0)]
    for name, (x, y, z, size, phase, isdark) in zip(AURA, WISPS):
        s = -1 if x < 0 else 1
        verts, faces, m = [], [], 6
        for h, w in prof:
            c = V((s * .045 * sin(pi * 1.3 * h), 0, h * .40))
            verts += [c + V((cos(2 * pi * j / m) * w * .066, sin(2 * pi * j / m) * w * .034, 0)) for j in range(m)]
        faces = [[i * m + j, i * m + (j + 1) % m, i * m + m + (j + 1) % m, i * m + m + j] for i in range(len(prof) - 1) for j in range(m)] + [list(range(m))[::-1]]
        tidy(mesh_object(name, verts, faces, [(0, 0)] * len(faces), [dark if isdark else purple], [0] * len(faces), col, root, (0, 0, 0)), 24)

    # the wing: same curves as the feathers of the build script, read from its functions only (nothing is rebuilt)
    src = open(bpy.path.abspath('//build_harpy_humanoid.py') if bpy.data.filepath and os.path.exists(bpy.path.abspath('//build_harpy_humanoid.py')) else BUILD, encoding='utf-8').read()
    g = {'__name__': 'parts'}
    exec(compile(src[:src.index('\nclean()\nmake_materials()')], 'build', 'exec'), g)
    F_, W_, bone, wn, on, curve = g['FLIGHT'], g['WING'], g['bone_z'], g['wing_n'], g['on_wing'], g['curve']
    for s, nm in ((1, 'Left'), (-1, 'Right')):
        M = lambda p: V((s * p[0], p[1], p[2]))
        for part, origin in (('Hand', g['ARM'][-1]), ('Forearm', g['ARM'][g['ELBOW']])):
            verts, faces = [], []
            for i, (rx, tip) in enumerate(F_[:9]):
                if (rx > .88) != (part == 'Hand'):
                    continue
                b = V((rx, 0, bone(rx)))
                e = b.lerp(V((tip[0], 0, tip[1])), W_)
                d = e - b
                side = V((d.z, 0, -d.x)) * .05 * g['lerp'](-1, 1, g['step'](3.0, 2.3, e.z))
                o = -.012 - .004 * (i % 2)
                path = [V((p.x, o, p.z)) for p in (b, b + d * .33 - side, b + d * .67 - side, e)]
                ts = [.58 + .36 * q / 8 for q in range(9)]
                for face, lift in ((1, .024), (-1, .014)):
                    start = len(verts)
                    for q, p in enumerate(curve(path, ts)):
                        w = .011 * sin(pi * (q + .35) / 8.7) ** .8
                        nn = wn(p.x)
                        low = 1 - .55 * max(0, (ts[q] - .70) / .30)            # the ridge gets lower towards the tip
                        c = on(p.x, p.z, o + face * lift * low)
                        across = V((d.z, 0, -d.x)).normalized() * w
                        verts += [(M(c - across - nn * face * .004) - M(origin)) * K, (M(c + nn * face * .003) - M(origin)) * K, (M(c + across - nn * face * .004) - M(origin)) * K]
                    for q in range(8):
                        for h in (0, 1):
                            f = [start + q * 3 + h, start + q * 3 + h + 1, start + q * 3 + h + 4, start + q * 3 + h + 3]
                            va, vb, vc = (verts[j] for j in f[:3])
                            faces.append(f if (vb - va).cross(vc - va).dot(M(wn(p.x)) * face) > 0 else f[::-1])
            mesh_object(f'{nm}_Wing_{part}_Glow', verts, faces, [(0, 0)] * len(faces), [shine], [0] * len(faces), col, O[f'{nm}_Wing_{part}'], (0, 0, 0))
        # stars that twinkle near the tips, one face to each side
        for n, (i, far, size) in enumerate(((0, .80, .050), (2, .90, .062), (4, .72, .048), (6, .90, .055), (3, .50, .040)), 1):
            rx, tip = F_[i]
            b = V((rx, 0, bone(rx)))
            c = b + (V((tip[0], 0, tip[1])) - b) * W_ * far
            part, origin = ('Hand', g['ARM'][-1]) if rx > .88 else ('Forearm', g['ARM'][g['ELBOW']])
            nn, verts, faces = M(wn(c.x)), [], []
            right = nn.cross(V((0, 0, 1))).normalized()
            for face in (1, -1):
                st = len(verts)
                verts.append(nn * face * .026)
                for q in range(8):
                    r = size * ((1 if q % 4 == 0 else .72) if q % 2 == 0 else .17)
                    verts.append(nn * face * .018 + right * r * sin(pi * q / 4) + V((0, 0, 1)) * r * cos(pi * q / 4))
                for q in range(8):
                    f = [st, st + 1 + q, st + 1 + (q + 1) % 8]
                    va, vb, vc = (verts[j] for j in f)
                    faces.append(f if (vb - va).cross(vc - va).dot(nn * face) > 0 else f[::-1])
            mesh_object(f'{nm}_Wing_Spark_{n}', verts, faces, [(0, 0)] * len(faces), [shine], [0] * len(faces), col, O[f'{nm}_Wing_{part}'], (M(on(c.x, c.z)) - M(origin)) * K)
    for n in AURA + SPARKS + VEINS:
        O[n].visible_shadow = False


def tidy(ob, sharp):
    import bmesh
    bm = bmesh.new()
    bm.from_mesh(ob.data)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-6)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    bm.to_mesh(ob.data)
    bm.free()
    ob.data.set_sharp_from_angle(angle=rad(sharp))


# ---------------------------------------------------------------- movement
def ease(a, b, t):
    x = max(0, min(1, (t - a) / (b - a)))
    return x * x * (3 - 2 * x)


def idle(t):
    """{piece: (offset, degrees)} at t seconds. Everything repeats every 6 s."""
    beat = 2 * pi * t                                        # one wing beat per second

    def up(lag):
        """+1 wings up, -1 wings down; the way down is quicker than the way up."""
        a = beat - lag
        return cos(a + .30 * sin(a))
    slow = 2 * pi * t / 6
    p = {}
    # the body rises after each push of the wings and sinks while they come up again
    p['Torso'] = (V((.010 * sin(slow), 0, .035 - .030 * sin(beat - .15))), (3 + 1.6 * cos(beat - .5), 1.2 * sin(slow), 0))
    blink = ease(2.25, 2.45, t) * (1 - ease(2.60, 2.95, t))
    p['Head'] = (V((0, 0, 0)), (-2.5 - 1.8 * cos(beat - .9) + 2.0 * blink, 2.5 * sin(slow + .6), 4 * sin(slow)))
    for s, nm in ((1, 'Left'), (-1, 'Right')):
        push = sin(beat)                                     # wings go forward while they push down
        p[f'{nm}_Upper_Arm'] = (V((0, 0, .006 * up(.1))), (0, s * (9 - 15 * up(0)), -s * (2 + 5 * push)))
        p[f'{nm}_Forearm'] = (V(), (0, s * (5 - 15 * up(.55)), -s * (2 + 5 * sin(beat - .5))))
        p[f'{nm}_Hand'] = (V(), (0, s * (3 - 15 * up(1.05)), -s * 5 * sin(beat - 1.0)))
        lag = .9 + .25 * (s < 0)
        p[f'{nm}_Thigh'] = (V(), (3 * cos(beat - lag), 0, 0))
        p[f'{nm}_Shin'] = (V(), (5 * cos(beat - lag - .6), 0, 0))
        p[f'{nm}_Foot'] = (V(), (6 * cos(beat - lag - 1.2), 0, 0))
        p[f'{nm}_Head_Tuft'] = (V(), (2.5 * cos(beat - 1.5), s * 2.5 * cos(beat - 1.3), 0))
    p['Tail'] = (V(), (6 * cos(beat - 1.3), 0, 4 * sin(slow * 2)))
    p['Hip_Feathers'] = (V(), (1.0 * cos(beat - 1.0), 0, 0))
    p['Hair_Cowlick'] = (V(), (4 * cos(beat - 1.4), 3 * sin(beat - 1.4), 0))
    return p


BLINK = {56: .50, 57: 1, 58: 1, 59: 1, 60: .72, 61: .38, 62: .12}          # frame: how closed (2.3 s)
# when it lets go, how long it falls, where from (x, y, z), side it swings to first, turn
DROPS = [(.45, 2.5, (.42, -.02, .70), 1, 20), (1.95, 2.4, (-.36, -.06, .68), -1, -35), (3.35, 2.4, (.30, -.10, .62), -1, 60)]


def drop(n, t):
    """Location, rotation (degrees) and scale of a falling feather."""
    t0, T, (x, y, z), s, yaw = DROPS[n]
    u = min(1, max(0, (t - t0) / T))
    a = 2 * pi * 1.5 * u
    grow = ease(0, .07, u) * (1 - ease(.86, 1, u))
    way = u * u / (.24 * 1) if u < .12 else (u - .06)        # speeds up at first, then falls at a constant rate
    loc = (x + s * .085 * sin(a) * ease(0, .2, u), y - .05 * sin(a * .5), z - (z - .02) * way / .94 - .012 * (1 - cos(2 * a)) / 2)
    r = (52 + 10 * sin(a * .7), s * 34 * cos(a) - 8 * s, yaw + 70 * s * u)
    return loc, r, grow if 0 < u < 1 else 0


def rot(axis, a):
    return Matrix.Rotation(rad(a), 3, axis)


def fly(t):
    """{piece: (offset, degrees)} at t seconds. Everything repeats every 2 s."""
    beat, slow = 2 * pi * 4 * t, pi * t

    def up(lag):
        a = beat - lag
        return cos(a + .25 * sin(a))
    p = {}
    lean = 52 + 2 * cos(beat - .6) + 2 * sin(slow)
    roll = 4 * sin(slow)
    body = rot('Y', roll) @ rot('X', lean)
    deg = lambda m: tuple(math.degrees(a) for a in m.to_euler('XYZ'))
    p['Torso'] = (V((.018 * sin(slow), 0, .10 - .022 * sin(beat - .2) + .012 * sin(2 * slow))), deg(body))
    # the head leans too, but less than the body, so she looks where she is going
    p['Head'] = (V(), (-22 - 2.5 * cos(beat - 1.0), -.6 * roll, 3 * sin(slow + .5)))
    for s, nm in ((1, 'Left'), (-1, 'Right')):
        # the wings lie almost flat and beat up and down in the world, whatever the lean of the body
        flat = rot('X', 74 - 10 * sin(beat)) @ rot('Y', s * 30)
        a1 = -11 + 31 * up(0)                                # not higher, or the wings hide behind the head
        a2 = a1 + 15 * up(.75)
        a3 = a2 + 17 * up(1.45)
        w1, w2, w3 = (rot('Y', roll - s * a) @ flat for a in (a1, a2, a3))
        p[f'{nm}_Upper_Arm'] = (V(), deg(body.transposed() @ w1))
        p[f'{nm}_Forearm'] = (V(), deg(w1.transposed() @ w2))
        p[f'{nm}_Hand'] = (V(), deg(w2.transposed() @ w3))
        kick = 2 * slow + (0 if s > 0 else 2.2)              # legs trail behind and swing a little
        p[f'{nm}_Thigh'] = (V(), (12 + 5 * sin(kick) + 2 * cos(beat - 1.2), 0, 0))
        p[f'{nm}_Shin'] = (V(), (-8 + 6 * sin(kick - .8) + 3 * cos(beat - 1.8), 0, 0))
        p[f'{nm}_Foot'] = (V(), (14 + 6 * sin(kick - 1.5) + 3 * cos(beat - 2.4), 0, 0))
        p[f'{nm}_Head_Tuft'] = (V(), (-9 + 3.5 * cos(beat - 1.6), s * 3 * cos(beat - 1.4), 0))
    p['Tail'] = (V(), (-8 + 6 * cos(beat - 1.5), 0, 6 * sin(slow - .6)))
    p['Hip_Feathers'] = (V(), (1.2 * cos(beat - 1.0), 0, 0))
    p['Hair_Cowlick'] = (V(), (-10 + 6 * cos(beat - 1.5), 0, 0))
    return p


def track(f, *k):
    """Smooth path through (frame, value)."""
    for (a, x), (b, y) in zip(k, k[1:]):
        if f <= b:
            return x + (y - x) * ease(a, b, f)
    return k[-1][1]


HITS = (6, 9)                                                # frames where the right and the left foot start to rake


def attack(t):
    """{piece: (offset, degrees)}: the first frame of the idle plus what the attack adds. Frames 0 to 17."""
    f = min(t * FPS, 17)
    p = idle(0)

    def add(b, x=0, y=0, z=0, loc=(0, 0, 0)):
        o, r = p[b]
        p[b] = (o + V(loc), (r[0] + x, r[1] + y, r[2] + z))
    back = track(f, (0, 0), (2, 7), (6, -27), (11, -30), (17, 0))
    turn = track(f, (0, 0), (5, -13), (8, 9), (9, 13), (12, -9), (17, 0))
    add('Torso', back, 0, turn, (0, track(f, (0, 0), (2.5, .05), (7, -.10), (11, -.13), (17, 0)), track(f, (0, 0), (2, -.02), (6, .12), (11, .10), (17, 0))))
    add('Head', -.75 * back + track(f, (0, 0), (6, 4), (12, 6), (17, 0)), 0, -.8 * turn)
    for s, nm, h in ((-1, 'Right', HITS[0]), (1, 'Left', HITS[1])):
        # knee up, foot thrown forward with the toes open, then it rakes down with the toes closing
        w = h - 2.2
        thigh = track(f, (0, 0), (w, -78), (h, -92), (h + 2, -48), (h + 4, -20), (17, 0))
        shin = track(f, (0, 0), (w, 34), (h, -52), (h + 2, -40), (h + 4, 8), (17, 0))
        foot = track(f, (0, 0), (w, -20), (h, -42), (h + 2, 30), (h + 4, 24), (17, 0))
        cross = track(f, (0, 0), (h, 1), (h + 2, -1), (17, 0))         # from the outside to the middle
        add(f'{nm}_Thigh', thigh, 0, s * 9 * cross)
        add(f'{nm}_Shin', shin)
        add(f'{nm}_Foot', foot)
        # one hard wing beat for each foot
        beat = lambda d: track(f, (0, 0), (3 + d, -.25), (6.5 + d, 1), (8.5 + d, .25), (11 + d, 1), (17, 0))
        add(f'{nm}_Upper_Arm', 0, -s * 30 * -beat(0), s * track(f, (0, 0), (6, 16), (12, 14), (17, 0)))
        add(f'{nm}_Forearm', 0, s * 20 * beat(.7))
        add(f'{nm}_Hand', 0, s * 20 * beat(1.3))
        add(f'{nm}_Head_Tuft', track(f, (0, 0), (3, -5), (7, 9), (12, 6), (17, 0)))
    add('Tail', track(f, (0, 0), (3, 8), (7, -20), (12, -14), (17, 0)), 0, -turn)
    add('Hair_Cowlick', track(f, (0, 0), (3, -8), (7, 12), (12, -4), (17, 0)))
    return p


def make_slashes(NAME, N):
    """Three pale scratches in the air for each foot, drawn over the path that the claws really make."""
    sc = bpy.context.scene
    eye = O['Left_Eye']
    layer = eye.data.uv_layers[0].data
    img = bpy.data.images['HH_Palette']
    px, W, H = img.pixels[:], *img.size
    light = lambda c: sum(px[(min(H - 1, int(c[1] * H)) * W + min(W - 1, int(c[0] * W))) * 4:][:3])
    white = max((tuple(l.uv) for l in layer), key=light)
    for name, nm, h in zip(SLASH, ('Right', 'Left'), HITS):
        co = [v.co.copy() for v in O[f'{nm}_Talons'].data.vertices]
        front = sorted((c for c in co if c.y < min(c.y for c in co) + .6 * (max(c.y for c in co) - min(c.y for c in co))), key=lambda c: c.x)
        a, b = front[0].x, front[-1].x
        tips = [min((c for c in front if a + (b - a) * i / 3 - 1e-6 <= c.x <= a + (b - a) * (i + 1) / 3 + 1e-6), key=lambda c: c.z) for i in range(3)]
        n, paths = 13, [[], [], []]
        for i in range(n):
            q = h + 1 - .3 + 3.0 * i / (n - 1)               # frame 1 is f = 0
            sc.frame_set(int(q), subframe=q % 1)
            m = O[f'{nm}_Talons'].matrix_world
            for path, tip in zip(paths, tips):
                path.append(m @ tip)
        mid = sum((p for path in paths for p in path), V()) / (3 * n)
        verts, faces = [], []
        for j, path in enumerate(paths):
            size = .017 if j == 1 else .013
            o = len(verts)
            for i, p in enumerate(path):
                d = (path[min(i + 1, n - 1)] - path[max(i - 1, 0)]).normalized()
                k = size * sin(pi * i / (n - 1)) ** .7 if 0 < i < n - 1 else 0
                side = V((1, 0, 0)) - d * d.x
                side.normalize()
                out = d.cross(side)
                verts += [p - mid + side * k, p - mid + out * k * .9, p - mid - side * k, p - mid - out * k * .9]
            faces += [[o + i * 4 + e, o + i * 4 + (e + 1) % 4, o + i * 4 + 4 + (e + 1) % 4, o + i * 4 + 4 + e] for i in range(n - 1) for e in range(4)]
        ob = mesh_object(name, verts, faces, [white] * len(faces), [bpy.data.materials['HH_Eyes']], [0] * len(faces),
                         bpy.data.collections['HH_Legs'], O['Harpy_Root'], mid)
        import bmesh
        bm = bmesh.new()
        bm.from_mesh(ob.data)
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-6)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
        bmesh.ops.triangulate(bm, faces=bm.faces[:])
        bm.to_mesh(ob.data)
        bm.free()
        ob.scale = (0, 0, 0)
        repouso(ob, 'location', 'scale')
        usar(NAME)
        show = {h + 1: .75, h + 2: 1, h + 3: 1.04, h + 4: .7}
        put(name, 'scale', [[show.get(f, 0)] * 3 for f in range(N)])
    sc.frame_set(1)


def hidden(n, t):
    """The falling feather while another animation plays: at its starting place, scale 0."""
    return DROPS[n][2], (0, 0, 0), 0


def aura(p, u, flames, twinkles, wind):
    """{piece: (location, rotation matrix, scale)}. p = pose, u = 0 to 1 along the animation, wind = where the flames go."""
    T = V(O['Torso']['rest_loc']) + p['Torso'][0]
    r = p['Torso'][1]
    R = rot('Z', r[2]) @ rot('Y', r[1]) @ rot('X', r[0])
    wind = V(wind).normalized()
    tilt = Matrix.Rotation(-math.atan2(wind.y, wind.z), 3, 'X')
    out = {}
    for n, (x, y, z, size, phase, _) in zip(AURA, WISPS):
        v = (flames * u + phase) % 1
        sway = sin(2 * pi * v + 9 * phase)
        turn = tilt @ rot('Y', 115 * x + 9 * sway)            # they open like a fan
        k = size * sin(pi * min(1, v * 1.02)) ** .75 if v < .98 else 0
        clear = V((0, .045 * (abs(x) > .14) + (.30 if abs(x) > .14 else .10) * min(1, max(0, -r[0]) / 15), 0))     # behind the wings, also when she throws them back
        out[n] = (T + R @ V((x, y, z)) + clear + turn @ V((0, 0, .20 * v - .05)), turn, V((k * (1 - .45 * v), k * (1 - .45 * v), k * (.75 + .5 * v))))
    for i, n in enumerate(SPARKS):
        v = (twinkles * u + i * .37) % 1
        k = sin(pi * v / .55) ** 2 if v < .55 else 0          # shines, then rests
        out[n] = (None, rot('Y', 50 * (v - .27)), V((k, k, k)))
    return out


# ---------------------------------------------------------------- keys
def rest():
    for b in BONES + LIDS + FALL:
        o = O[b]
        o.rotation_mode = 'XYZ'
        if 'rest_loc' not in o:
            o['rest_loc'] = tuple(o.location)
        o.location, o.rotation_euler = o['rest_loc'], (0, 0, 0)
        if b in LIDS + FALL:
            o.scale = (0, 0, 0)


def put(b, path, rows):
    for i in range(3):
        chaves(O[b], path, i, [r[i] for r in rows])


def animate(NAME, N, pose, blink, drops, flames, twinkles, wind, last=0):
    if NAME in bpy.data.actions:
        for _, i in alvos():
            if i.animation_data and i.animation_data.action and i.animation_data.action.name == NAME:
                i.animation_data.action = None
        bpy.data.actions.remove(bpy.data.actions[NAME])
    rest()
    act = _criar(NAME, 1, N)
    for b in BONES + LIDS + FALL + AURA + SPARKS:
        O[b].rotation_mode = 'XYZ'
        _bag(act, 'OBJECT', b)
    usar(NAME)
    frames = [pose(f / FPS) for f in range(N + 1)]           # one more, to measure the seam
    for b in BONES:
        put(b, 'location', [V(O[b]['rest_loc']) + p[b][0] for p in frames[:N]])
        put(b, 'rotation_euler', [[rad(x) for x in p[b][1]] for p in frames[:N]])
    for b in LIDS:
        k = [blink.get(f + 1, 0) for f in range(N)]
        put(b, 'scale', [(1, 1, x) if x else (0, 0, 0) for x in k])
    for n, b in enumerate(FALL):
        d = [drops(n, f / FPS) for f in range(N)]
        put(b, 'location', [x[0] for x in d])
        put(b, 'rotation_euler', [[rad(a) for a in x[1]] for x in d])
        put(b, 'scale', [[x[2]] * 3 for x in d])
    shine = [aura(frames[f], f / (N - last), flames, twinkles, wind) for f in range(N)]
    for b in AURA + SPARKS:
        if b in AURA:
            put(b, 'location', [x[b][0] for x in shine])
        e, rows = None, []
        for x in shine:
            e = x[b][1].to_euler('XYZ', e) if e else x[b][1].to_euler('XYZ')
            rows.append(tuple(e))
        put(b, 'rotation_euler', rows)
        put(b, 'scale', [x[b][2] for x in shine])
    act['seam'] = max(max((frames[N][b][0] - frames[0][b][0]).length, max(abs(x - y) for x, y in zip(frames[N][b][1], frames[0][b][1]))) for b in BONES)
    return {'frames': N, 'seconds': N / FPS, 'seam': round(act['seam'], 6)}


if not all(n in O for n in LIDS) or globals().get('REMAKE'):
    make_lids()
if 'Hair_Nape' not in O or globals().get('REMAKE'):
    make_nape()
if not all(n in O for n in FALL) or globals().get('REMAKE'):
    make_feathers()
if not all(n in O for n in AURA + SPARKS + VEINS) or globals().get('REMAKE'):
    make_aura()
# frames, pose, blink {frame: how closed}, falling feathers, cycles of the flames and of the twinkles, wind, frames that repeat the first
ALL = {'1_Idle_na_base': (6 * FPS, idle, BLINK, drop, 5, 3, (0, .30, 1)),
       '2_Voando': (2 * FPS, fly, {27: .5, 28: 1, 29: 1, 30: .7, 31: .3}, hidden, 3, 2, (0, 1, .45)),
       '3_Atacando': (round(.75 * FPS), attack, {13: .5, 14: 1, 15: 1, 16: .4}, hidden, 1, 1, (0, .30, 1), 1)}
result = {}
for name, args in ALL.items():
    if not ONLY or name in ONLY:
        result[name] = animate(name, *args)
        if name == '3_Atacando':
            make_slashes(name, args[0])
completar()
usar(ONLY[-1] if ONLY else '1_Idle_na_base')
result['conferir'], result['panel'] = conferir(), instalar_painel("Harpia")
