"""Animations of the Giant Scarab. 1_..._Idle, 5 s loop, wings folded. 2_..._Fly, 1 s loop with six wing beats.
3_..._Attack, 0.75 s, all in the air: leans back, charges and strikes with both horns (marker HornImpact). Starts and ends on frame 1 of the flight.
It replaces the three of them, or only one if ONLY holds its name."""
FPS = 60
KIT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\_Kit\animation_kit.py"
exec(open(KIT, encoding="utf-8").read())
exec(open(KIT.replace('animation_kit', 'motion_kit'), encoding="utf-8").read())
names = lambda *b: sorted(o.name for o in bpy.data.objects if o.name.startswith(b))
BODY, SIDES = 'Anim_Corpo', (('R', -1), ('L', 1))
LEGS = [(n, s, d) for n in ('Front', 'Middle', 'Rear') for s, d in SIDES]
LEG = {(n, s): [f'Leg_{n}_{s}_{q}' for q in ('Upper', 'Lower', 'Foot')] for n, s, _ in LEGS}
WING = {s: [f'Wing_{s}_{q}' for q in ('Base', 'Mid', 'Tip')] for s, _ in SIDES}
GOLD = names('Gold_Particle_')
MOVES = [BODY, 'Body_Main', 'Thorax', 'Abdomen', 'Head', 'Mandible_R', 'Mandible_L', 'Carapace_R', 'Carapace_L'] + sum(LEG.values(), []) + sum(WING.values(), [])
SCALED = ['Aura_Ring', 'Horn_Flash', 'Shockwave', 'Horn_Trail_R', 'Horn_Trail_L'] + GOLD
ONLY = globals().get('ONLY')
if ONLY:                                                # keeps the other animations as they are in the file
    if ONLY in bpy.data.actions:
        bpy.data.actions.remove(bpy.data.actions[ONLY])
    for _, i in alvos():
        if i.animation_data:
            i.animation_data.action = None
    for o in O:
        if 'rest_loc' in o:
            o.location, o.rotation_euler = o['rest_loc'], (0, 0, 0)
else:
    clear_animations()
joints(*(MOVES + SCALED))
ALONG = {s: V(bpy.data.objects[WING[s][0]]['along']) for s, _ in SIDES}
LEAD = {s: V(bpy.data.objects[WING[s][0]]['lead']) for s, _ in SIDES}
HORN = V((0, (730 - 860) * .0175, (542 - 298) * .0175))     # between the two tips


def wing(p, s, along, lead, bend=0.):
    """points a wing; bend curves the two outer pieces (degrees, + = the tip goes down)"""
    p.turn(WING[s][0], basis(V(along), V(lead)) @ basis(ALONG[s], LEAD[s]).transposed())
    ax = ALONG[s].cross(LEAD[s]).normalized().cross(ALONG[s])
    side = 1 if s == 'L' else -1
    for n, k in ((WING[s][1], .45), (WING[s][2], .75)):
        p.turn(n, Matrix.Rotation(rad(bend * k * side), 3, ax))


def folded(p, s, d, twitch=0.):
    wing(p, s, (d * (.10 + .10 * twitch), 1, -.17 + .10 * twitch), (d, 0, -.42), 0)


def stand(p, off=None):
    """feet planted on the ground, plus an offset for each one"""
    for n, s, d in LEGS:
        o = (off or {}).get((n, s), (0, 0, 0))
        limb(p, *LEG[n, s], AT[LEG[n, s][2]] + V(o), ID, (d * .4, 0, 1), .7)


def aura(p, k, spin):
    p['Aura_Ring'] = (V(), rot(0, 0, spin), k)


TI = 5.


def idle0(t):
    p = Pose()
    w = 2 * pi * t / TI
    br = sin(2 * w)
    p.add(BODY, .8 * sin(w), .7 * sin(w + 1), 0, (.03 * sin(w), 0, -.03 + .035 * br))
    p.add('Abdomen', 1.3 * sin(2 * w - .7), 0, 0)
    p.add('Thorax', -.8 * br, 0, track(t, (0, 0), (.9, 4), (1.8, 4), (2.8, -4), (3.8, -4), (TI, 0)))
    p.add('Head', 1.5 * sin(2 * w - .5) + 3 * pulse(t, 4.0, 4.2, 4.3, 4.6), track(t, (0, 0), (.95, 5), (1.8, 5), (2.85, -5), (3.8, -5), (TI, 0)), track(t, (0, 0), (.85, 17), (1.75, 16), (2.75, -17), (3.75, -16), (4.7, 0), (TI, 0)))
    for s, d in SIDES:
        p.add('Mandible_' + s, 0, 0, d * 6 * (1 + sin(4 * w + (1 if d > 0 else 0))))
        tw = sum(pulse(t, a, a + .05, a + .06, a + .13) for a in ((1.35, 1.5, 3.3) if d > 0 else (1.42, 4.35, 4.5)))
        folded(p, s, d, .8 * tw)
        p.add('Carapace_' + s, .5 * br + 2.5 * tw, 0, -d * 2 * tw)
    up = lambda a, h, fwd=0., out=0.: (0, 0, 0) if not a < t < a + .62 else (out * pulse(t, a, a + .22, a + .36, a + .62), fwd * pulse(t, a, a + .22, a + .36, a + .62), h * pulse(t, a, a + .2, a + .34, a + .6))
    stand(p, {('Front', 'L'): up(.5, .42, -.22), ('Rear', 'R'): up(1.5, .2, .10), ('Middle', 'L'): up(2.3, .24, 0, .12), ('Front', 'R'): up(3.0, .36, -.18), ('Rear', 'L'): up(3.9, .2, .10), ('Middle', 'R'): up(4.35, .2, 0, -.1)})
    return p


def idle(t):
    p = idle0(t)
    aura(p, .97 + .03 * sin(2 * pi * t / TI * 2), 45 * t / TI)
    stream(p, GOLD, t, TI, lambda q: V((2.5 * sin(9.7 * q), 2.4 * cos(7.3 * q), .5)), (0, 0, .8), 2.8, .8, 3, (.1, .1, .15), -.02, spin=60)
    hide(p, ['Horn_Flash', 'Shockwave', 'Horn_Trail_R', 'Horn_Trail_L'])
    return p


TS, BEATS = 1., 6


def flap(p, w, amp=44, back=0.):
    """one wing beat, w = phase: up at 0, down at pi. back sweeps the wings backwards"""
    for s, d in SIDES:
        a = 20 + amp * cos(w)
        v = sin(w - .55)
        al = V((d * cos(rad(a)), .34 - .10 * sin(w) + back, sin(rad(a)))).normalized()
        wing(p, s, al, (-.12 * d, -1, .30 * sin(w)), -26 * v)


def fly(t):
    p = Pose()
    w = 2 * pi * t / TS
    b = BEATS * w
    p.add(BODY, 13 + 1.5 * sin(w), 2 * sin(w + .5), 0, (.05 * sin(w), 0, 1.15 + .10 * sin(w) + .045 * cos(b + 2.4)))
    p.add('Abdomen', 4 + 2.5 * sin(w - .8), 0, 0)
    p.add('Thorax', -2, 0, 0)
    p.add('Head', -9 - 1.5 * sin(w - .5), 0, 0)
    flap(p, b)
    for s, d in SIDES:
        p.add('Mandible_' + s, 0, 0, d * 6)
        p.add('Carapace_' + s, 27 + 1.5 * cos(b), 0, -d * 25)
    for i, (n, s, d) in enumerate(LEGS):
        a = w + 1.1 * i
        y = {'Front': .16, 'Middle': .40, 'Rear': .52}[n]
        at = p.point('Body_Main', AT[LEG[n, s][2]]) + V((-d * .30, y + .08 * sin(a), .30 + .08 * cos(a)))
        limb(p, *LEG[n, s], at, rot({'Front': 24, 'Middle': 32, 'Rear': 40}[n] + 7 * sin(a - .6), 0, 0), (d * .5, 0, 1), .7)
    aura(p, 0, 0)
    stream(p, GOLD, t, TS, lambda q: V(((3.4 if int(q * 14) % 2 else -3.4) * (.75 + .25 * cos(31 * q)), 1.0, 3.9 + .8 * sin(40 * q))), (0, 3.6, -.3), .6, 1.0, 5, (.3, .5, .4), 0, spin=90)
    hide(p, ['Horn_Flash', 'Shockwave', 'Horn_Trail_R', 'Horn_Trail_L'])
    return p


TA, HIT = .75, .34
FLY0 = fly(0)
# phase of the wings: a quick beat, the great stroke of the charge (down just before the blow), then two beats back to the flight
BEAT = ((0, 0), (.15, 2 * pi), (.19, 2.25 * pi), (.31, 3.1 * pi), (.43, 4 * pi), (.59, 6 * pi), (TA, 8 * pi))


def phase(t):
    """goes through BEAT without stopping at the keys"""
    d = [(y - x) / (b - a) for (a, x), (b, y) in zip(BEAT, BEAT[1:])]
    m = [d[0]] + [2 * p * q / (p + q) for p, q in zip(d, d[1:])] + [d[-1]]
    for i, ((a, x), (b, y)) in enumerate(zip(BEAT, BEAT[1:])):
        if t <= b or i == len(d) - 1:
            h = b - a
            u = min(1, (t - a) / h)
            return (1 + 2 * u) * (1 - u) ** 2 * x + u * (1 - u) ** 2 * h * m[i] + u * u * (3 - 2 * u) * y + u * u * (u - 1) * h * m[i + 1]


def attack0(t):
    """the pose of the flight, plus the charge. It never touches the ground"""
    p = Pose()
    for n in [BODY, 'Thorax', 'Abdomen', 'Head', 'Mandible_R', 'Mandible_L', 'Carapace_R', 'Carapace_L']:
        p[n] = FLY0[n]
    q = lambda *v: track(t, (0, 0), *v, (TA, 0))
    y, z = q((.13, .75), (.18, .72), (HIT, -1.75), (.43, -1.65), (.62, -.25)), q((.15, .95), (.20, .98), (HIT, .30), (.44, .28), (.58, .22))
    p.add(BODY, q((.13, -25), (.18, -23), (HIT, 4), (.43, -5), (.60, -2)), 0, 0, (0, y, z))
    p.add('Head', q((.13, 28), (.20, 30), (HIT, 27), (.39, 34), (.47, 16), (.62, 0)), 0, 0)
    p.add('Thorax', q((.13, 4), (HIT, 6), (.43, 3)), 0, 0)
    p.add('Abdomen', q((.13, -6), (.26, 9), (HIT, 7), (.42, -7), (.58, 3)), 0, 0)
    w, k = phase(t), pulse(t, .10, .18, .36, .50)
    flap(p, w, 44 + 14 * k, .45 * pulse(t, .20, .31, .37, .50))
    for s, d in SIDES:
        p.add('Carapace_' + s, 1.5 * (cos(w) - 1) + 6 * k, 0, -d * 5 * k)
        p.add('Mandible_' + s, 0, 0, d * 12 * pulse(t, .1, .2, .4, .6))
    # legs: hanging as in the flight; they fall behind in the charge and swing forward when it stops
    lag = q((.13, -.16), (.27, .42), (HIT, .30), (.45, -.24), (.60, .06))
    for i, (n, s, d) in enumerate(LEGS):
        a = 1.1 * i
        g = lag * {'Front': .8, 'Middle': 1, 'Rear': 1}[n]
        at = p.point('Body_Main', AT[LEG[n, s][2]]) + V((-d * .30, {'Front': .16, 'Middle': .40, 'Rear': .52}[n] + .08 * sin(a), .30 + .08 * cos(a))) + V((0, g, .25 * abs(g)))
        limb(p, *LEG[n, s], at, rot({'Front': 24, 'Middle': 32, 'Rear': 40}[n] + 7 * sin(a - .6) + 45 * g, 0, 0), (d * .5, 0, 1), .7)
    return p


def tips(t):
    return attack0(t).point('Head', HORN)


def attack(t):
    p = attack0(t)
    hit = tips(HIT) + V((0, -.30, 0))
    now = tips(t)
    aura(p, 0, 0)                                           # the ring lies on the ground
    g = track(t, (HIT - .015, 0), (HIT + .04, 1.2), (HIT + .09, 1.0), (HIT + .16, 0)) if HIT - .015 < t < HIT + .16 else 0
    p['Horn_Flash'] = (hit, rot(0, 120 * t, 0), g)
    r = track(t, (HIT, 0), (HIT + .10, 1.25), (HIT + .22, 1.9), (HIT + .23, 0)) if HIT < t < HIT + .23 else 0
    f = 1 - ease(HIT + .09, HIT + .22, t)
    p['Shockwave'] = (hit + V((0, .1, 0)), ID, V((r, r * max(f, .02), r)))
    l = pulse(t, .19, .28, HIT, .46)
    for s, d in SIDES:
        p['Horn_Trail_' + s] = (now + V((d * .58, .12, -.05)), ID, V((l ** .4, l, l ** .4)) if l > .01 else 0)
    if t < .10 or t > .64:                                  # the sparks of the flight
        z = fly(t % TA if t < .10 else (t - TA) % TS)
        for n in GOLD:
            l, m, k = z[n]
            p[n] = (l, m, k * (1 - ease(.02, .10, t) if t < .10 else ease(.64, TA, t)))
    elif t < HIT - .02:                                     # they rush to the horns
        z = random.Random(3)
        for n in GOLD:
            e = V((z.uniform(-1, 1), z.uniform(-1, 1), z.uniform(-1, 1))).normalized()
            t0 = z.uniform(.10, .15)
            q = ease(t0, t0 + .16, t)
            p[n] = (now + e * 1.8 * (1 - q) - AT[n], rot(0, 300 * t, 0), pulse(t, t0, t0 + .05, t0 + .12, t0 + .17))
    else:
        burst(p, GOLD, t, HIT - .02, hit, lambda j, z: (z.uniform(-10, 10), z.uniform(-6, 2), z.uniform(-7, 9)), .25, 1.9, 4, 4, 3.5, align=False)
    return p


N = 'Giant_Scarab'
CLIPS = [(f'1_{N}_Idle', idle, TI, True), (f'2_{N}_Fly', fly, TS, True), (f'3_{N}_Attack', attack, TA, False)]
if ONLY:
    name, fn, T, loops = next(c for c in CLIPS if c[0] == ONLY)
    m = int(round(T * FPS))
    fr = [fn(i / FPS if loops else i * T / (m - 1)) for i in range(m)]
    result = {name: bake(name, fr, MOVES + SCALED, SCALED), 'jump': jumps(fr, MOVES), 'conferir': conferir(), 'panel': instalar_painel('Giant Scarab')}
else:
    result = make_actions('Giant Scarab', CLIPS, MOVES, SCALED)
result['seam flight-attack'] = [seam(FLY0, attack(x), MOVES + SCALED) for x in (0, TA)]
if ONLY in (None, f'3_{N}_Attack'):
    bpy.data.actions[f'3_{N}_Attack'].pose_markers.new('HornImpact').frame = 1 + round(HIT * FPS)
result['ground'] = ground([v[2] for v in LEG.values()], f'3_{N}_Attack', 1)
usar(ONLY or f'1_{N}_Idle')
