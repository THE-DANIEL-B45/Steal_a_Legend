"""Animations of the Volcanic Cyclops, one Action each, over the rigid pivots of the model (only movement and rotation, no scale).
1_Cyclops_Sleep, 6 s loop: asleep on his feet, leaning on the club. 2_Cyclops_WakeUp, 0.75 s: a short scare that ends in the first frame of the run.
3_Cyclops_Run, 0.7 s loop, in place. 4_Cyclops_Attack, 0.75 s: overhead club smash (marker ClubImpact), starts and ends in the original pose.
5_Cyclops_Throw, 1.35 s: over the run, rips rocks off the ground (marker RockGrab) and hurls them (marker RockRelease).
Run inside Blender with Volcanic_Cyclops.blend open. It replaces these Actions; it adds the piece Eyelid once."""
FPS = 60
KIT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\_Kit\animation_kit.py"
exec(open(KIT, encoding="utf-8").read())
exec(open(KIT.replace('animation_kit', 'motion_kit'), encoding="utf-8").read())
SIDES = (('R', -1), ('L', 1))
ARM = {s: ['UpperArm_' + s, 'Forearm_' + s, 'Hand_' + s] for s, _ in SIDES}
LEG = {s: ['Thigh_' + s, 'Shin_' + s, 'Foot_' + s] for s, _ in SIDES}
FRONT, BACK = ['Loincloth_Dark_Front', 'Loincloth_Red_Front'], ['Loincloth_Dark_Back', 'Loincloth_Red_Back']
MOVES = ['Pelvis', 'Torso', 'Head', 'Jaw', 'Eyebrow', 'Eyelid', 'Eye', 'Ear_L', 'Ear_R', 'Belt_Skull', 'Necklace_Skull_Center', 'Necklace_Skull_L', 'Necklace_Skull_R',
         'Volcanic_Crest'] + sum(ARM.values(), []) + sum(LEG.values(), []) + FRONT + BACK
clear_animations()


# ================================================================ eyelid: waits hidden inside the forehead, slides out over the eye
SHUT = V((0, -.13, -.15))


def tones(name, material):
    """palette spots already used by a mesh, dark to light"""
    me = O[name].data
    k = [m.name for m in me.materials].index(material)
    im = next(n.image for n in me.materials[k].node_tree.nodes if n.type == 'TEX_IMAGE' and 'Glow' not in n.image.name)
    w, h = im.size
    px, uv, seen = im.pixels[:], me.uv_layers.active.data, {}
    for f in me.polygons:
        if f.material_index == k:
            u = sum((uv[i].uv for i in f.loop_indices), V((0, 0))) / f.loop_total
            j = 4 * (min(h - 1, int(u.y * h)) * w + min(w - 1, int(u.x * w)))
            seen[tuple(round(c, 3) for c in u)] = sum(px[j:j + 3])
    return [V(u) for u, _ in sorted(seen.items(), key=lambda q: q[1])]


def eyelid():
    if 'Eyelid' in O:
        return
    c, rx_, rz_, deep = V((0, -.62, 4.300)), .196, .140, .165
    n, rings, v, f, col = 14, (0, .38, .70, .92, 1.), [], [], []
    for i, r in enumerate(rings):
        for k in range(1 if i == 0 else n):
            a = 2 * pi * (k + .5) / n
            v.append(c + V((r * rx_ * cos(a), -deep * math.sqrt(max(0, 1 - r * r)) + (.02 if i == 4 else 0), r * rz_ * sin(a))))
    at = lambda i, k: 0 if i == 0 else 1 + (i - 1) * n + k % n
    for i in range(4):
        for k in range(n):
            f.append((at(0, 0), at(1, k), at(1, k + 1)) if i == 0 else (at(i, k), at(i + 1, k), at(i + 1, k + 1), at(i, k + 1)))
            up = sin(2 * pi * (k + 1) / n)
            col.append(('skin', .30 + .22 * up + .10 * (k % 2)))
    f.append([at(4, k) for k in range(n)][::-1])
    col.append(('skin', .2))
    m, b = 9, len(v)                                            # closed line: a dark lip that sags in the middle
    for k in range(m):
        x = -1 + 2 * k / (m - 1)
        X, Z = x * .185, -.028 - .052 * (1 - x * x)
        y = c.y - deep * math.sqrt(max(.02, 1 - (X / rx_) ** 2 - (Z / rz_) ** 2))
        t = .013 * (1 - .75 * x * x)
        v += [V((X, y + .012, c.z + Z + t)), V((X, y - .014, c.z + Z)), V((X, y + .012, c.z + Z - t))]
    for k in range(m - 1):
        q = b + 3 * k
        f += [(q, q + 1, q + 4, q + 3), (q + 1, q + 2, q + 5, q + 4)]
        col += [('line', .1), ('line', 0)]
    pivot = c - SHUT                                            # original pose = open = hidden
    me = bpy.data.meshes.new('Eyelid')
    me.from_pydata([p - c for p in v], [], f)
    skin, dark = 'VC_Volcanic_Brown_Skin', 'VC_Dark_Reddish_Brown_Detail'
    me.materials.append(bpy.data.materials[skin])
    me.materials.append(bpy.data.materials[dark])
    T_ = {'skin': tones('Eyebrow', skin), 'line': tones('Head', dark)}
    uv = me.uv_layers.new(name='UVMap').data
    for g, (key, tone) in zip(me.polygons, col):
        g.material_index = key == 'line'
        g.use_smooth = False
        for i in g.loop_indices:
            uv[i].uv = T_[key][min(len(T_[key]) - 1, int(tone * len(T_[key])))]
    import bmesh
    bm = bmesh.new()
    bm.from_mesh(me)
    skins = [g for g in bm.faces if g.material_index == 0]
    bmesh.ops.recalc_face_normals(bm, faces=skins)
    for g in bm.faces:
        if g.material_index and g.normal.y > 0:
            g.normal_flip()
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new('Eyelid', me)
    for k in O['Eyebrow'].users_collection:
        k.objects.link(ob)
    ob.parent = O['Head']
    ob.location = pivot - O['Head'].matrix_world.translation
    bpy.context.view_layer.update()


eyelid()
joints(*MOVES)
WRIST = {s: AT['Hand_' + s].copy() for s, _ in SIDES}
ANKLE = {s: AT['Foot_' + s].copy() for s, _ in SIDES}
CLUB = V((-1.407, -2.372, -.870)).normalized()                  # from the handle to the head, in the original pose
GRIP = AT['Hand_L'] + V((-.02, -.10, -.50))                     # middle of the handle inside the hand
REACH = 1.996                                                   # from there to the end of the head
FOOT = {s: [v.co.copy() for v in O['Foot_' + s].data.vertices] for s, _ in SIDES}


def flow(t, *k):
    """smooth path through (time, value) without stopping at every key; still where the value turns back. Numbers or vectors"""
    if hasattr(k[0][1], '__len__'):
        return V([flow(t, *[(a, x[i]) for a, x in k]) for i in range(len(k[0][1]))])
    if t <= k[0][0]:
        return k[0][1]
    if t >= k[-1][0]:
        return k[-1][1]
    d = [(y - x) / (b - a) for (a, x), (b, y) in zip(k, k[1:])]
    m = [0] + [0 if p * q <= 0 else 2 * p * q / (p + q) for p, q in zip(d, d[1:])] + [0]
    for i, ((a, x), (b, y)) in enumerate(zip(k, k[1:])):
        if t <= b:
            h = b - a
            u = (t - a) / h
            return (1 + 2 * u) * (1 - u) ** 2 * x + u * (1 - u) ** 2 * h * m[i] + u * u * (3 - 2 * u) * y + u * u * (u - 1) * h * m[i + 1]


def sole(s, r):
    """height of the ankle that leaves the lowest point of the turned foot on the ground"""
    return -min((r @ v).z for v in FOOT[s])


# original pose; every animation only changes these numbers. h* = wrist: w in the world, t fixed to the torso, m = 0 world to 1 torso
REST = dict(pl=(0, 0, 0), pr=(0, 0, 0), tr=(0, 0, 0), hr=(0, 0, 0), jaw=0, lid=0, brow=0, ear=0, earL=0, look=0,
            fL=ANKLE['L'], fR=ANKLE['R'], fLr=(0, 0, 0), fRr=(0, 0, 0), knee=0, splay=.3,
            wL=WRIST['L'], wR=WRIST['R'], tL=WRIST['L'], tR=WRIST['R'], mL=1, mR=1, eL=(.6, .6, -.4), eR=(-.6, .6, -.4), ek=0,
            club=CLUB, ck=0, grip=(0, 0, 0), gk=0, hand=(0, 0, 0), front=0, back=0, neck=0)


def body(**c):
    c = {**REST, **c}
    p = Pose()
    p.add('Pelvis', *c['pr'], c['pl'])
    p.add('Torso', *c['tr'])
    p.add('Head', *c['hr'])
    p.add('Jaw', c['jaw'])
    p.add('Eyelid', 0, 0, 0, (0, SHUT.y * min(1, 2.5 * c['lid']), SHUT.z * c['lid']))      # out first, then down
    p.add('Eyebrow', 0, 0, 0, (0, 0, c['brow']))
    p.add('Eye', 0, 0, 0, (c['look'], 0, 0))
    p.add('Ear_L', -c['ear'], 0, c['ear'] * .6 + c['earL'])
    p.add('Ear_R', -c['ear'], 0, -c['ear'] * .6)
    p.add('Volcanic_Crest', c['neck'] * .25)
    for i, n in enumerate(('Necklace_Skull_Center', 'Necklace_Skull_L', 'Necklace_Skull_R')):
        p.add(n, c['neck'] * (1, .8, .8)[i])
    p.add('Belt_Skull', c['neck'] * .4)
    for i in (0, 1):
        p.add(FRONT[i], -c['front'] * (1, 1.02)[i])
        p.add(BACK[i], c['back'] * (1, 1.02)[i])
    for s, k in SIDES:
        limb(p, *LEG[s], c['f' + s], rot(*c['f' + s + 'r']), (k * c['splay'], -1, .15), c['knee'])
        to = V(c['w' + s]).lerp(p.point('Torso', c['t' + s]), c['m' + s])
        q = p.world('Torso')[1]
        for i in range(40 if s == 'L' and c['gk'] else 1):       # gk = 1: the handle stays at `grip` in the world, and the arm follows it
            limb(p, *ARM[s], to, ID, q @ V(c['e' + s]), c['ek'])
            f = p.world('Forearm_' + s)[1]
            if s == 'R':
                p['Hand_R'] = (V(), rot(*c['hand']), 1)
                break
            aim_ = (f @ CLUB).rotation_difference(V(c['club'])).to_matrix() @ f          # the club decides how the hand turns
            h = f.to_quaternion().slerp(aim_.to_quaternion(), c['ck']).to_matrix()
            p['Hand_L'] = (V(), f.transposed() @ h, 1)
            if i == 0:
                free = to
            new = free.lerp(V(c['grip']) - h @ (GRIP - AT['Hand_L']), c['gk'])
            if (new - to).length < 1e-6:
                break
            to = to.lerp(new, .7)
    return p


# ================================================================ 1: asleep on his feet, the club is his cane
TS = 6.
CANE = V((-.05, -.05, -1)).normalized()
PLANT = V((1.12, -1.50, .02)) - CANE * REACH                    # the head of the club never leaves its place on the ground


def breath(t):
    """two breaths per loop: in a little faster than out"""
    x = (2 * t / TS) % 1
    return ease(0, .42, x) if x < .42 else 1 - ease(.46, .97, x)


def nod(t):
    """the head slips slowly, jolts and settles"""
    return 8 * ease(3.0, 4.75, t) - 11 * ease(4.75, 4.97, t) + 3 * ease(5.05, 5.8, t)


def asleep(t):
    b, l, l2, n = breath(t), breath(t - .16), breath(t - .32), nod(t)
    sway = sin(2 * pi * t / TS)
    return dict(pl=(.10 + .025 * sway, -.06, -.13 + .012 * b - .0025 * n), pr=(5, 3 + .6 * sway, 4), tr=(19 - 3.2 * b + .25 * n, 6 + .5 * sway, 5), hr=(5 + 2.6 * l + n, 17 + .25 * n, 9),
                jaw=-13 + 9 * (1 - l2) * ease(0, .2, 1 - l2), lid=1, brow=-.012 + .006 * b, ear=-13 + 2 * l,
                earL=16 * (pulse(t, 1.5, 1.56, 1.58, 1.66) + pulse(t, 1.70, 1.76, 1.78, 1.9)),
                knee=1, splay=.35, tL=(1.40, -.75, 2.45), tR=V((-1.26, -.36 - .02 * sway, 1.96 + .02 * b)), eR=(-.7, .6, -.3), eL=(1, .35, -.25), ek=1,
                club=CANE, ck=1, grip=PLANT, gk=1, hand=(-4, 0, 0), front=5 + .5 * b, back=7, neck=-22 + 2.5 * b)


def sleep(t):
    return body(**asleep(t % TS))


# ================================================================ 2: a short scare, and off he goes
TW = .75


def wake(t):
    s, r, c = asleep(0), REST, {}
    k = lambda name, *keys: c.__setitem__(name, flow(t, (0, s[name] if name in s else r[name]), *keys))
    k('lid', (.05, 1), (.10, 0))
    k('brow', (.04, s['brow']), (.12, .04), (.34, .03), (.50, -.03))
    k('ear', (.04, s['ear']), (.13, 16), (.40, 4), (.60, -18))
    k('jaw', (.04, s['jaw']), (.13, 8), (.30, 6), (.46, -8))
    k('hr', (.03, s['hr']), (.14, (-19, -5, -6)), (.28, (3, 0, 0)), (.40, (-6, 0, 0)), (.60, (-14, 0, 6)))
    k('tr', (.03, s['tr']), (.15, (-12, -2, -4)), (.29, (15, 0, 0)), (.42, (16, 0, 6)), (.62, (14, 0, -10)))
    k('pr', (.04, s['pr']), (.15, (-4, 0, 0)), (.29, (8, 0, 0)), (.62, (11, 0, 4)))
    k('pl', (.04, s['pl']), (.09, (.08, .0, -.10)), (.16, (.02, .10, .10)), (.27, (0, .08, -.26)), (.36, (0, .03, -.30)), (.60, (0, -.05, -.30)))
    k('knee', (TW, 1))
    k('splay', (.6, .25))
    for q, side in SIDES:                                       # little hop backwards
        u = max(0, min(1, (t - .09) / .15))
        g = ANKLE[q] + V((side * .04 * u, .12 * ease(0, 1, u), 0))
        tip = 14 * sin(pi * u)
        g.z = sole(q, rot(tip)) + .15 * sin(pi * u)
        c['f' + q], c['f' + q + 'r'] = g, V((tip, 0, 0))
    k('front', (.08, 5), (.16, -2), (.27, 24), (.40, 14), (.60, 28))
    k('back', (.08, 7), (.17, -2), (.27, 22), (.40, 12), (.60, 24))
    k('neck', (.05, s['neck']), (.15, -30), (.22, 18), (.34, -20), (.5, -10))
    k('grip', (.03, PLANT), (.12, PLANT + V((.10, .25, .45))))                      # the club jumps off the ground with him
    k('gk', (.06, 1), (.22, 0))
    c['tL'] = flow(t, (0, s['tL']), (.12, (1.42, -.75, 2.55)), (.30, (1.62, -.62, 2.62)), (.55, (1.76, -.48, 2.80)))
    c['club'] = V(flow(t, (0, CANE), (.08, CANE), (.20, (.20, -.62, -.75)), (.32, (.42, -.86, .10)), (.44, (.50, -.42, .74)), (.60, (.44, .30, .82)))).normalized()
    c['ck'] = 1
    k('eL', (.4, (.9, .5, -.6)))
    k('ek', (TW, 1))
    k('tR', (.04, s['tR']), (.16, (-1.78, -.42, 2.72)), (.30, (-1.55, -.55, 2.25)), (.45, (-1.45, -.60, 2.30)))
    k('eR', (.5, (-.55, .9, -.3)))
    k('hand', (.16, (-24, 0, 0)), (.4, (-12, 0, 0)))
    go = ease(.40, .72, t)                                      # melts into the steps of the run, which is already moving
    w = {**REST, **running((t - TW) % TR)}
    c = {**REST, **c}
    for n, x in c.items():
        a, b = (V(x), V(w[n])) if hasattr(x, '__len__') else (x, w[n])
        c[n] = a + (b - a) * go
    c['club'] = c['club'].normalized()
    for q, _ in SIDES:
        c['f' + q].z = max(c['f' + q].z, sole(q, rot(*c['f' + q + 'r'])))
    return body(**c)


# ================================================================ 3: heavy run in place, club up on the shoulder
TR, DUTY, STR = .70, .52, 1.75


def step(s, k, u):
    """foot of one leg, u = 0..1 from the moment it lands"""
    u %= 1
    y0 = -.10
    if u < DUTY:
        q = u / DUTY
        r = rot(-10 * (1 - ease(0, .18, q)) + 24 * ease(.70, 1, q))
        z, y = sole(s, r), -STR / 2 + STR * q
    else:
        q = (u - DUTY) / (1 - DUTY)
        m = STR * (1 - DUTY) / DUTY                            # leaves and lands at the speed of the ground
        a = STR / 2
        y = (2 * q ** 3 - 3 * q * q + 1) * a + (q ** 3 - 2 * q * q + q) * m - (3 * q * q - 2 * q ** 3) * a + (q ** 3 - q * q) * m
        r = rot(flow(q, (0, 24), (.32, 50), (.78, -14), (1, -10)))
        z = sole(s, r) + .46 * sin(pi * q ** .9) ** 1.2
    return V((k * .42, y0 + y, z)), r


def running(t):
    w = 2 * pi / TR
    a, u = w * t, t / TR                                        # the right foot lands at 0
    low = cos(2 * a - 4 * pi * .17)                             # 1 = body at its lowest, just after a landing
    late = lambda q: cos(2 * a - 4 * pi * (.17 + q))
    side = cos(a - pi * DUTY)                                   # 1 = weight on the right foot
    c = dict(pl=(-.10 * side, -.05, -.30 - .075 * low), pr=(11, 3.5 * side, 9 * cos(a)), tr=(13 + 3 * late(.03), -4 * side, -20 * cos(a)),
             hr=(-17 - 3 * late(.08), 1.5 * side, 11 * cos(a)), jaw=-3 + 4 * late(.10), brow=-.03, ear=-20 + 5 * late(.14),
             knee=1, splay=.22, ek=1, eL=(.9, .5, -.6), eR=(-.55, .9, -.3),
             front=31 + 6 * late(.12), back=24 + 9 * late(.16), neck=-14 + 11 * late(.13))
    for s, k in SIDES:
        c['f' + s], r = step(s, k, u + (0 if s == 'R' else .5))
        c['f' + s + 'r'] = [math.degrees(x) for x in r.to_euler()]
    sw = cos(a - .25)                                           # right arm swings against the right leg
    c['tR'] = V((-1.50 - .06 * sw, -.30 + .62 * sw, 2.32 - .10 * sw + .22 * sw * sw))
    c['hand'] = (-14 + 10 * cos(a - .9), 0, 0)
    c['tL'] = V((1.76, -.46 - .12 * sw, 2.80 + .05 * late(.08)))
    c['club'] = V((.42, .40 + .06 * late(.12), .80)).normalized()
    c['ck'] = 1
    return c


def run_(t):
    return body(**running(t))


# ================================================================ 4: overhead smash with the club
TA, WIND, HIT, DOWN = .75, .27, .385, .42


def strike(t, a, b, *after, power=1.9):
    """a = path until the wind-up, then only accelerates to b at the ground, then the rest"""
    v = lambda x: V(x) if hasattr(x, '__len__') else x
    if t <= WIND:
        return flow(t, *a)
    if t >= DOWN:
        return flow(t, (DOWN, b), *after)
    q = ((t - WIND) / (DOWN - WIND)) ** power
    return v(a[-1][1]) * (1 - q) + v(b) * q


def attack(t):
    if t <= 1e-6 or t >= TA - 1e-6:
        return body()
    o, E = (0, 0, 0), TA
    c = {}
    c['pl'] = strike(t, [(0, o), (.09, (0, .02, -.16)), (WIND, (.05, .12, -.05))], (-.04, -.44, -.42), (.49, (-.04, -.43, -.40)), (.55, (-.03, -.38, -.35)), (E, o))
    c['pr'] = strike(t, [(0, o), (WIND, (-6, 0, 12))], (17, 0, -12), (.54, (16, 0, -11)), (E, o))
    c['tr'] = strike(t, [(0, o), (.08, (8, 0, 4)), (WIND, (-17, -5, 20))], (35, 4, -17), (.47, (31, 4, -16)), (.54, (30, 3, -14)), (E, o), power=1.5)
    c['hr'] = strike(t, [(0, o), (.08, (-4, 0, -4)), (WIND, (17, 4, -27))], (-27, -3, 24), (.47, (-20, -3, 23)), (.54, (-22, -2, 20)), (E, o), power=1.4)
    c['jaw'] = strike(t, [(0, 0), (WIND, -13)], 11, (.54, 8), (E, 0))
    c['brow'] = flow(t, (0, 0), (.10, -.03), (.60, -.03), (E, 0))
    c['ear'] = flow(t, (0, 0), (WIND, 8), (DOWN, -20), (.52, 6), (E, 0))
    c['neck'] = flow(t, (0, 0), (.12, -8), (WIND + .03, 14), (DOWN + .02, -42), (.50, -18), (.58, -30), (E, 0))
    c['front'] = flow(t, (0, 0), (.10, 8), (WIND, 2), (DOWN, 36), (.55, 30), (.66, 6), (E, 0))
    c['back'] = flow(t, (0, 0), (WIND, 5), (DOWN, 24), (.50, 8), (.62, 14), (E, 0))
    c['knee'] = flow(t, (0, 0), (.09, 1), (.58, 1), (E, 0))
    # club arm: up and back over the shoulder, then a big arc over the head down to the ground
    c['ek'] = flow(t, (0, 0), (.10, 1), (.58, 1), (E, 0))
    c['eL'] = flow(t, (0, (.8, .6, -.3)), (WIND, (.8, -.3, .3)), (DOWN, (1, .3, .2)), (E, (.8, .6, -.3)))
    c['tL'] = flow(t, (0, WRIST['L']), (.10, (1.62, -.30, 2.55)), (.19, (1.52, .10, 3.95)), (WIND, (1.42, .42, 4.42)), (.315, (1.34, .10, 4.72)), (.35, (1.12, -.72, 4.46)),
                   (HIT, (1.00, -1.12, 3.76)), (DOWN, (.92, -1.14, 3.34)), (.50, (.92, -1.14, 3.20)), (.56, (.98, -1.08, 3.02)), (.66, (1.30, -.40, 2.05)), (E, WRIST['L']))
    d = flow(t, (0, CLUB), (.10, (-.05, -.80, .60)), (.19, (.50, -.02, .86)), (WIND, (.36, .90, .22)), (.315, (.20, .75, .62)), (.35, (-.08, -.30, .95)),
             (HIT, (-.20, -.96, .16)), (DOWN, (-.36, -.84, -.38)), (.46, (-.36, -.86, -.31)), (.50, (-.36, -.84, -.37)), (.56, (-.36, -.88, -.28)), (.66, (-.45, -.86, -.22)), (E, CLUB))
    c['club'] = V(d).normalized()
    c['ck'] = flow(t, (0, 0), (.08, 1), (.64, 1), (E, 0))
    # free arm: points at the target, then is thrown back for balance
    c['tR'] = strike(t, [(0, WRIST['R']), (WIND, (-1.12, -1.02, 2.95))], (-1.72, .42, 2.45), (.52, (-1.70, .40, 2.42)), (E, WRIST['R']))
    c['eR'] = flow(t, (0, (-.8, .5, -.3)), (DOWN, (-.5, .8, -.3)), (E, (-.8, .5, -.3)))
    c['hand'] = flow(t, (0, o), (WIND, (-24, 0, 0)), (DOWN, (10, 0, 0)), (E, o))
    # the right foot steps into the blow
    f = ease(.25, .39, t) * (1 - ease(.56, .72, t))
    up = .24 * sin(pi * max(0, min(1, (t - .24) / .15))) + .14 * sin(pi * max(0, min(1, (t - .56) / .16)))
    r = rot(-14 * sin(pi * max(0, min(1, (t - .24) / .15))))
    c['fR'] = V((ANKLE['R'].x, ANKLE['R'].y - .72 * f, sole('R', r) + up)) if t > .2 else ANKLE['R']
    c['fRr'] = [math.degrees(x) for x in r.to_euler()]
    h = flow(t, (0, 0), (.30, 0), (DOWN, 20), (.54, 18), (.68, 0), (E, 0))          # left heel comes off
    c['fLr'] = (h, 0, 0)
    c['fL'] = V((ANKLE['L'].x, ANKLE['L'].y, sole('L', rot(h))))
    return body(**c)


# ================================================================ 5: rips rocks off the ground and hurls them, without stopping the run
# The game plays only the pieces from the Torso up, over the run: the legs and the Pelvis are here just to watch it in Blender.
TH, GRAB, LIFT, COCK, LET_GO = 1.35, .26, .60, .80, .92
RELEASE = .88                                                   # the rocks leave the hand still high: GuardianConfig.rocks.releaseSeconds


def throw(t):
    a = {**REST, **running(t % TR)}
    c = dict(a)
    k = lambda name, *keys: flow(t, (0, r[name]), *keys, (TH, r[name]))
    r = {**a, 'tr': V((13, 0, 0)), 'hr': V((-17, 0, 0)), 'tR': V((-1.50, -.30, 2.32)), 'tL': V((1.76, -.46, 2.80)), 'eR': V((-.55, .9, -.3)), 'hand': V((-14, 0, 0)),
         'jaw': -3, 'brow': -.03, 'ear': -20, 'neck': -14, 'club': V((.42, .40, .80))}
    c['tr'] = k('tr', (GRAB, (42, -14, 16)), (GRAB + .08, (42, -14, 17)), (LIFT, (-12, 5, -20)), (COCK, (-22, 6, -32)), (LET_GO, (18, -4, 16)), (1.02, (38, -8, 30)), (1.14, (33, -6, 24)))
    c['hr'] = k('hr', (GRAB, (-30, 6, -12)), (LIFT, (4, -4, 16)), (COCK, (10, -5, 26)), (LET_GO, (-20, 3, -13)), (1.02, (-32, 5, -24)), (1.14, (-28, 4, -18)))
    c['tR'] = k('tR', (.12, (-1.62, -.55, 2.25)), (GRAB, (-1.20, -.78, 1.92)), (GRAB + .08, (-1.20, -.74, 1.95)), (.47, (-1.95, -.45, 3.60)), (LIFT, (-1.50, .10, 4.95)),
                (COCK, (-1.28, .78, 4.92)), (.87, (-1.15, .10, 5.20)), (LET_GO, (-1.02, -.80, 4.85)), (1.02, (-.62, -1.35, 3.35)), (1.14, (-.62, -1.05, 2.55)))
    c['eR'] = k('eR', (GRAB, (-.9, .6, .2)), (LIFT, (-1, -.2, -.1)), (COCK, (-.9, -.5, .1)), (LET_GO, (-.9, -.2, -.3)), (1.02, (-.8, .5, -.2)))
    c['hand'] = k('hand', (GRAB, (22, 0, 0)), (LIFT, (-8, 0, 0)), (COCK, (-34, 0, 0)), (LET_GO, (16, 0, 0)), (1.02, (42, 0, 0)), (1.14, (20, 0, 0)))
    c['tL'] = k('tL', (GRAB, (1.80, -.15, 2.85)), (LIFT, (1.72, -.72, 2.95)), (COCK, (1.66, -.95, 3.10)), (LET_GO, (1.82, -.30, 2.80)), (1.02, (1.86, -.10, 2.72)))
    c['club'] = k('club', (GRAB, (.55, .12, .80)), (COCK, (.40, .62, .70)), (1.02, (.60, .10, .78))).normalized()
    c['jaw'] = k('jaw', (GRAB, 2), (LIFT, -6), (COCK, -20), (LET_GO, -18), (1.14, -6))
    c['brow'] = k('brow', (GRAB, -.03), (COCK, .02), (LET_GO, -.03))
    c['ear'] = k('ear', (GRAB, -4), (LIFT, 6), (LET_GO, -24), (1.14, -6))
    c['neck'] = k('neck', (GRAB, -34), (LIFT, 10), (COCK, 16), (1.02, -40), (1.14, -20))
    return body(**c)


CLIPS = [('1_Cyclops_Sleep', sleep, TS, True), ('2_Cyclops_WakeUp', wake, TW, False), ('3_Cyclops_Run', run_, TR, True), ('4_Cyclops_Attack', attack, TA, False),
         ('5_Cyclops_Throw', throw, TH, False)]
if globals().get('BAKE', True):
    result = make_actions('Volcanic Cyclops', CLIPS, MOVES, [])
    bpy.data.actions['4_Cyclops_Attack'].pose_markers.new('ClubImpact').frame = 1 + round(HIT * FPS)
    bpy.data.actions['2_Cyclops_WakeUp'].pose_markers.new('Scare').frame = 1 + round(.10 * FPS)
    bpy.data.actions['5_Cyclops_Throw'].pose_markers.new('RockGrab').frame = 1 + round(GRAB * FPS)
    bpy.data.actions['5_Cyclops_Throw'].pose_markers.new('RockRelease').frame = 1 + round(RELEASE * FPS)
    usar('1_Cyclops_Sleep')
