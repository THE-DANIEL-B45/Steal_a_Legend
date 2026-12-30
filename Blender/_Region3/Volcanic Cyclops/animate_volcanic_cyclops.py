"""Animations of the Volcanic Cyclops, one Action each, over the rigid pivots of the model (only movement and rotation, no scale).
1_Cyclops_Sleep, 6 s loop: sits asleep, snores. 2_Cyclops_WakeUp, 2.4 s: from the first frame of the sleep to the original pose.
3_Cyclops_Run, 0.7 s loop, in place. 4_Cyclops_Attack, 0.75 s: overhead club smash (marker ClubImpact), starts and ends in the original pose.
Run inside Blender with Volcanic_Cyclops.blend open. It replaces these four Actions; it adds the piece Eyelid once."""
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
            club=CLUB, ck=0, hand=(0, 0, 0), front=0, back=0, neck=0)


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
        limb(p, *ARM[s], to, ID, q @ V(c['e' + s]), c['ek'])
        f = p.world('Forearm_' + s)[1]
        if s == 'L':                                            # the club decides how the hand turns
            aim_ = (f @ CLUB).rotation_difference(V(c['club'])).to_matrix() @ f
            h = f.to_quaternion().slerp(aim_.to_quaternion(), c['ck']).to_matrix()
            p['Hand_L'] = (V(), f.transposed() @ h, 1)
        else:
            p['Hand_R'] = (V(), rot(*c['hand']), 1)
    return p


# ================================================================ 1: asleep, sitting
TS = 6.
TOES = {'L': (-26, 0, 16), 'R': (-20, 0, -20)}
SEAT = {s: V((k * .74, -.93 - .07 * (s == 'L'), sole(s, rot(*TOES[s])))) for s, k in SIDES}


def breath(t):
    """two breaths per loop: in a little faster than out"""
    x = (2 * t / TS) % 1
    return ease(0, .42, x) if x < .42 else 1 - ease(.46, .97, x)


def nod(t):
    """the head slips slowly, jolts and settles"""
    return 8 * ease(3.0, 4.75, t) - 11 * ease(4.75, 4.97, t) + 3 * ease(5.05, 5.8, t)


def asleep(t):
    b, l, l2, n = breath(t), breath(t - .16), breath(t - .32), nod(t)
    return dict(pl=(0, .47, -1.545), pr=(-9 - .8 * b, 0, 0), tr=(31 - 4.6 * b, 3, 0), hr=(10 + 3.2 * l + n, 7, -5),
                jaw=-13 + 9 * (1 - l2) * ease(0, .2, 1 - l2), lid=1, brow=-.012 + .006 * b, ear=-13 + 2 * l,
                earL=16 * (pulse(t, 1.5, 1.56, 1.58, 1.66) + pulse(t, 1.70, 1.76, 1.78, 1.9)),
                fL=SEAT['L'], fR=SEAT['R'], fLr=TOES['L'], fRr=TOES['R'], knee=1, splay=.45,
                wL=V((1.40, .04, .89)), wR=V((-.98, -.50, 1.17 + .012 * b)), mL=0, mR=0, eL=(1, .5, .1), eR=(-1, .55, .1), ek=1,
                club=(.21, -.98, .02), ck=1, hand=(-30, 0, 0), front=100, back=84, neck=-22 + 2.5 * b)


def sleep(t):
    return body(**asleep(t % TS))


# ================================================================ 2: waking up
TW = 2.4


def wake(t):
    s, r, c = asleep(0), REST, {}
    k = lambda name, *keys: c.__setitem__(name, flow(t, (0, s[name] if name in s else r[name]), *keys))
    if t >= TW - 1e-6:
        return body()
    k('lid', (.20, 1), (.26, .0), (.42, .0), (.47, 1), (.50, 1), (.56, 0))
    k('brow', (.18, s['brow']), (.27, .035), (.70, .02), (1.0, -.02), (1.50, -.03), (2.1, -.02), (TW, 0))
    k('ear', (.16, s['ear']), (.28, 12), (.8, 4), (1.5, -14), (2.0, -10), (TW, 0))
    k('jaw', (.18, -10), (.30, -16), (1.30, -15), (1.60, 11), (1.92, 10), (2.15, -5), (TW, 0))
    k('hr', (.14, (13, 7, -5)), (.30, (-6, 0, 0)), (.40, (-3, 0, 6)), (.56, (-2, 2, 30)), (.64, (-2, 2, 30)), (.86, (2, -2, -28)), (.96, (4, -2, -24)),
      (1.18, (-14, 0, 0)), (1.42, (4, 0, 0)), (1.62, (-22, 0, -4)), (1.88, (-20, 0, 4)), (2.12, (5, 0, 0)), (TW, (0, 0, 0)))
    k('look', (.40, 0), (.50, .018), (.68, .018), (.80, -.018), (.98, -.018), (1.1, 0))
    k('tr', (.16, (31, 3, 0)), (.32, (20, 0, 0)), (.90, (22, -2, 0)), (1.16, (50, 0, 4)), (1.36, (34, 0, 2)), (1.62, (-11, 0, 0)), (1.86, (-9, 0, 0)), (2.12, (5, 0, 0)), (TW, (0, 0, 0)))
    k('pr', (.30, (-7, 0, 0)), (.86, (-7, 0, 0)), (1.16, (18, 0, 0)), (1.36, (14, 0, 0)), (1.62, (-3, 0, 0)), (2.0, (0, 0, 0)), (TW, (0, 0, 0)))
    k('pl', (.30, (0, .47, -1.545)), (.80, (0, .47, -1.545)), (1.00, (0, .32, -1.42)), (1.18, (0, -.06, -1.02)), (1.40, (0, -.10, -.42)), (1.60, (0, -.05, -.10)), (1.72, (0, -.02, -.15)),
      (1.90, (0, 0, -.06)), (2.12, (0, 0, -.09)), (TW, (0, 0, 0)))
    k('knee', (1.5, 1), (2.2, 0))
    k('splay', (1.2, .5), (1.8, .3))
    for q, a, b in (('L', .66, .86), ('R', .80, 1.0)):          # the feet are pulled in, one at a time
        near = V((SEAT[q].x * .92, -.42 if q == 'L' else -.50, ANKLE[q].z))
        u = ease(a, b, t)
        c['f' + q + 'r'] = V(TOES[q]) * (1 - u)
        g = V(SEAT[q]).lerp(near, u)
        g.z = sole(q, rot(*c['f' + q + 'r'])) + .16 * sin(pi * u)
        x, y, h = (1.30, 1.48, .16) if q == 'L' else (1.50, 1.72, .38)        # back to their places: the second is a stomp
        w = ease(x, y, t)
        u2 = max(0, min(1, (t - x) / (y - x)))
        g = g.lerp(ANKLE[q], w) + V((0, 0, h * sin(pi * u2 ** 1.4)))
        tip = (10 if q == 'L' else 18) * sin(pi * u2)
        c['f' + q + 'r'] = c['f' + q + 'r'] + V((tip, 0, 0))
        c['f' + q] = g
    k('front', (.70, 100), (1.18, 62), (1.45, 18), (1.62, 4), (1.76, 12), (1.95, 2), (TW, 0))
    k('back', (.86, 78), (1.18, 40), (1.45, 12), (1.62, 16), (1.78, 3), (1.98, 6), (TW, 0))
    k('neck', (.2, -20), (.36, -8), (1.16, -40), (1.45, -18), (1.66, 8), (1.85, -4), (2.1, 3), (TW, 0))
    # left hand leans on the club, then opens wide in the roar; right hand pushes the knee
    k('wL', (.9, s['wL']), (1.02, (1.42, -.10, 1.02)), (1.18, (1.46, -.34, 1.16)), (1.6, (1.6, -.3, 1.5)))
    k('mL', (1.12, 0), (1.42, 1))
    c['tL'] = flow(t, (1.10, (1.40, -.10, 1.95)), (1.60, (1.98, .05, 2.75)), (1.88, (1.95, .02, 2.70)), (2.14, (1.42, .10, 1.86)), (TW, WRIST['L']))
    k('wR', (.18, s['wR']), (.32, (-1.0, -.50, 1.30)), (.84, (-1.02, -.54, 1.28)), (1.0, (-1.34, -.74, 1.46)), (1.20, (-1.42, -.70, 1.62)), (1.5, (-1.42, -.6, 1.75)))
    k('mR', (1.16, 0), (1.42, 1))
    c['tR'] = flow(t, (1.10, (-1.40, -.10, 1.95)), (1.60, (-2.02, -.02, 2.70)), (1.88, (-1.98, -.05, 2.65)), (2.14, (-1.42, .10, 1.86)), (TW, WRIST['R']))
    k('hand', (1.12, (-30, 0, 0)), (1.6, (-30, 0, -10)), (1.88, (-26, 0, -10)), (2.2, (0, 0, 0)))
    k('ek', (1.9, 1), (2.36, 0))
    k('eL', (1.2, (1, .5, .1)), (1.6, (.5, .8, -.5)), (TW, (.5, .8, -.5)))
    k('eR', (1.2, (-1, .55, .1)), (1.6, (-.5, .8, -.5)), (TW, (-.5, .8, -.5)))
    k('club', (.95, s['club']), (1.20, (.22, -.97, -.10)), (1.60, (.50, -.62, .60)), (1.88, (.50, -.66, .55)), (2.16, (-.35, -.88, -.32)), (TW, CLUB))
    k('ck', (1.95, 1), (2.36, 0))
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


def run_(t):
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
    return body(**c)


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


CLIPS = [('1_Cyclops_Sleep', sleep, TS, True), ('2_Cyclops_WakeUp', wake, TW, False), ('3_Cyclops_Run', run_, TR, True), ('4_Cyclops_Attack', attack, TA, False)]
if globals().get('BAKE', True):
    result = make_actions('Volcanic Cyclops', CLIPS, MOVES, [])
    bpy.data.actions['4_Cyclops_Attack'].pose_markers.new('ClubImpact').frame = 1 + round(HIT * FPS)
    bpy.data.actions['2_Cyclops_WakeUp'].pose_markers.new('FootStomp').frame = 1 + round(1.72 * FPS)
    bpy.data.actions['2_Cyclops_WakeUp'].pose_markers.new('Roar').frame = 1 + round(1.60 * FPS)
    usar('1_Cyclops_Sleep')
