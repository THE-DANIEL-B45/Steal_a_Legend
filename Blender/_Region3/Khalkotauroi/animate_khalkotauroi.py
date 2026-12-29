"""Animations of Khalkotauroi. 1_Khalkotauroi_Idle, 4.8 s loop: the gear turns, it looks to both sides.
2_Khalkotauroi_Run, 0.6 s loop: gallop with fire left on the ground. 3_Khalkotauroi_Attack, 0.75 s: one blow with both horns."""
FPS = 60
KIT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\_Kit\animation_kit.py"
exec(open(KIT, encoding="utf-8").read())
exec(open(KIT.replace('animation_kit', 'motion_kit'), encoding="utf-8").read())
BODY = 'Anim_Corpo'
LEGS = {(n, s): [f'{n}_{s}_{j}' for j in ('Upper', 'Lower', 'Hoof')] for n in ('Front', 'Rear') for s in ('Right', 'Left')}
names = lambda *b: sorted(o.name for o in bpy.data.objects if o.name.startswith(b))
TAIL, RUNES = [f'Tail_{i}' for i in range(1, 6)], names('Rune_')
FIRE, EMBER, TRAIL = names('Hoof_Fire_', 'Tail_Fire_'), names('Ember_'), names('Fire_Trail_')
MOVES = [BODY, 'Torso', 'Neck', 'Head', 'Nose_Ring', 'Main_Gear'] + sum(LEGS.values(), []) + TAIL
SCALED = ['Eyelids', 'Horn_Impact'] + RUNES + FIRE + EMBER + TRAIL
clear_animations()
joints(*(MOVES + SCALED))
TIP = AT['Tail_5'] + V((0, 1.6, .3))


def glow(p, t, T, beats=1, k=1.):
    """fire that flickers and runes that breathe. Every speed is a whole number of turns per loop"""
    w = 2 * pi / T
    m = max(1, round(T / .6))
    for i, n in enumerate(FIRE):
        a = 1.7 * i
        z = 1 + k * (.13 * sin(w * 2 * m * t + a) + .07 * sin(w * 3 * m * t + 2.3 * a))
        x = 1 + k * .07 * sin(w * 2 * m * t + a + 2)
        if n.startswith('Tail'):
            p[n] = (V(), rot(6 * sin(w * 2 * m * t + a), 0, 7 * sin(w * m * t + a)), V((x, z, x)))
        else:
            p[n] = (V(), rot(0, 0, 16 * sin(w * m * t + a)), V((x, x, z)))
    for i, n in enumerate(RUNES):
        p.size(n, 1.04 + .10 * k * sin(w * beats * t - .5 * i))


def stand(p, off=None):
    for key, l in LEGS.items():
        limb(p, *l, AT[l[2]] + (off or {}).get(key, V()), ID)


TI = 4.8
WI = 2 * pi / TI


def idle0(t):
    p = Pose()
    br = sin(2 * WI * t)
    p.add(BODY, .6 * br, .6 * sin(WI * t), 0, (.05 * sin(WI * t), 0, -.05 + .05 * br))
    yaw = lambda q: track(q % TI, (0, 0), (.35, 0), (1.1, 24), (1.95, 23), (2.8, -23), (3.7, -24), (4.5, 0), (TI, 0))
    nod = track(t, (0, 0), (1.0, 6), (1.8, -2), (2.7, 5), (3.6, -3), (4.5, 0), (TI, 0))
    p.add('Neck', nod * .4 + 1.3 * sin(2 * WI * t - .4), 0, yaw(t) * .42)
    p.add('Head', nod * .6 + 1.0 * sin(2 * WI * t - .8), -yaw(t) * .12, yaw(t) * .58)
    p.add('Nose_Ring', 5 * sin(4 * WI * t), 0, 0)
    p.add('Nose_Ring', 0, (yaw(t + .12) - yaw(t - .12)) * 1.6, 0)
    p.add('Main_Gear', -360 * t / TI, 0, 0)
    wave(p, TAIL, t / TI, 6, 1, .55, 'z', 0, .25)
    wave(p, TAIL, t / TI, 2, 2, .6, 'x', .5, .1)
    lift = lambda a, h: h * sin(pi * ease(a, a + .45, t))
    stand(p, {('Front', 'Right'): V((0, -.06 * sin(pi * ease(2.0, 2.45, t)), lift(2.0, .16))), ('Rear', 'Left'): V((0, 0, lift(3.8, .12)))})
    return p


def idle(t):
    p = idle0(t)
    glow(p, t, TI, 2)
    blink(p, 'Eyelids', t, (.8, 2.3, 2.52, 4.1))
    stream(p, EMBER, t, TI, lambda q: idle0(q).point('Tail_5', TIP), (0, .9, 1.3), 1.3, 1.1, 3, (.5, .5, .4), -.3, per=2, align=True)
    hide(p, TRAIL + ['Horn_Impact'])
    return p


TR = .6
SPEED = 15.                                                 # studs per second of the ground under the bull
LAND = {('Rear', 'Right'): .00, ('Rear', 'Left'): .10, ('Front', 'Right'): .38, ('Front', 'Left'): .49}
HOLD = .26                                                  # part of the loop that a hoof stays on the ground


def hoof(n, s, u):
    """place of a hoof and how much it folds. u: 0..1 since it landed"""
    a = AT[f'{n}_{s}_Hoof']
    reach = SPEED * TR * HOLD
    y0 = a.y - reach * (.62 if n == 'Front' else .52)
    if u < HOLD:
        k = u / HOLD
        return V((a.x, y0 + reach * k, a.z + .36 * ease(.70, 1, k))), track(k, (0, -4), (.3, 0), (.7, 0), (1, 34))
    k = (u - HOLD) / (1 - HOLD)
    y = track(k, (0, y0 + reach), (.22, y0 + reach * 1.12), (.80, y0 - .28), (1, y0))
    z = track(k, (0, .36), (.35, 1.15 if n == 'Front' else .95), (.70, .75), (1, 0))
    return V((a.x * .97, y, a.z + z)), track(k, (0, 34), (.3, 70), (.62, 34), (.85, -14), (1, -4))


def run0(t):
    p = Pose()
    u = t / TR
    w = 2 * pi * u
    pitch = 5 + 6.5 * sin(w + .3)                           # nose up when the hind legs push
    p.add(BODY, pitch, 1.5 * sin(w + 1), 1.5 * sin(w), (0, .12 * sin(w), .02 + .17 * sin(2 * w - .4) + .06 * sin(w - 1)))
    p.add('Neck', 7 - .55 * (pitch - 5) + 3 * sin(w - .8))
    p.add('Head', 5 - .45 * (pitch - 5) + 3 * sin(w - 1.4))
    p.add('Nose_Ring', -24 + 26 * sin(w - 1.2) + 8 * sin(2 * w), 6 * sin(w), 0)
    p.add('Main_Gear', -360 * u, 0, 0)
    for i, n in enumerate(TAIL):
        p.add(n, 3 + (6 + 3 * i) * sin(w - .7 * i), 0, 2 * sin(w - .5 * i))
    for (n, s), l in LEGS.items():
        at, fold = hoof(n, s, (u - LAND[n, s]) % 1)
        limb(p, *l, at, rot(fold), (0, 1, .25) if n == 'Rear' else (0, .9, .3) if fold < 30 else (0, -.6, .8), .0 if fold < 30 else .25 * ease(30, 60, fold))
    return p


def run(t):
    p = run0(t)
    p.size('Eyelids', 0)
    glow(p, t, TR, 1, 1.5)
    stream(p, EMBER, t, TR, lambda q: run0(q).point('Tail_5', TIP), (0, 9, 1.2), .36, 1.5, 3, (1, 1, 1), 0, per=1, align=True)
    keys = list(LAND)
    for j, n in enumerate(TRAIL):                           # a flame is born under each hoof, stays on the ground and dies
        key, g = keys[j % 4], j // 4
        a = AT['%s_%s_Hoof' % key]
        born = LAND[key] + HOLD * (.25 + .3 * g)
        age = (t / TR - born) % 1
        y = a.y - SPEED * TR * HOLD * (.62 if key[0] == 'Front' else .52) + SPEED * TR * (born - LAND[key]) + SPEED * TR * age
        s = 1.25 * ease(0, .10, age) * (1 - ease(.25, .92, age))
        p[n] = (V((a.x + .12 * (g - 1), y, .0)) - AT[n], rot(0, 0, 40 * j), V((s, s, s * (1 + .2 * sin(20 * age + j)))))
    p.size('Horn_Impact', 0)
    return p


TA = .75


def attack0(t):
    p = blend(IDLE, Pose(), 0, MOVES)
    q = lambda *v: track(t, (0, 0), *v, (TA, 0))
    p.add(BODY, q((.13, -3), (.27, 8), (.40, 6)), 0, 0, (0, q((.13, .55), (.27, -1.25), (.42, -1.05)), q((.13, -.20), (.27, -.10), (.42, -.12))))
    p.add('Neck', q((.13, 13), (.27, 10), (.42, 8)), 0, 0, (0, q((.13, .22), (.27, -.30), (.42, -.22)), q((.13, -.12), (.27, 0))))
    p.add('Head', q((.13, 30), (.22, 26), (.28, 12), (.35, 5), (.45, 10)))
    p.add('Nose_Ring', q((.12, -30), (.25, 48), (.36, -46), (.48, 20), (.60, -8)))
    p.add('Main_Gear', -120 * ease(0, TA, t) - 0)
    for j, n in enumerate(TAIL):
        p.add(n, track(t - .025 * j, (0, 0), (.14, -5), (.30, 9), (.45, -4), (.62, 0)))
    for (n, s), l in LEGS.items():
        a = AT[l[2]]
        if n == 'Front':                                    # a short step that holds the weight
            f = q((.13, 0), (.25, -.75 if s == 'Left' else -.35), (.45, -.75 if s == 'Left' else -.35), (.66, 0))
            z = .30 * pulse(t, .10, .17, .18, .26) + .22 * pulse(t, .46, .54, .56, .66)
            limb(p, *l, a + V((0, f, z)), ID)
        else:
            limb(p, *l, a + V((0, 0, .16 * pulse(t, .18, .27, .38, .55))), rot(18 * pulse(t, .18, .27, .38, .55)))
    return p


def attack(t):
    p = attack0(t)
    glow(p, t, TA)
    k = pulse(t, 0, .1, .6, TA)
    for n in FIRE + RUNES:                                  # starts and ends like the first frame of the idle
        a, b = IDLE[n], p[n]
        sa, sb = [V((x, x, x)) if not hasattr(x, '__len__') else V(x) for x in (a[2], b[2])]
        p[n] = (V(), a[1].to_quaternion().slerp(b[1].to_quaternion(), k).to_matrix(), sa.lerp(sb, k) * (1 + .22 * pulse(t, .2, .28, .36, .6)))
    p.size('Eyelids', 0)
    hide(p, TRAIL)
    at = V((0, -6.6, 3.0))
    s = track(t, (.24, 0), (.31, 1.1), (.37, 1.25), (.50, 0))
    p['Horn_Impact'] = (at - AT['Horn_Impact'], rot(0, 40 * t, 0), s)
    burst(p, EMBER, t, .26, at, lambda j, z: (z.uniform(-6, 6), z.uniform(-7, 1), z.uniform(-1, 7)), .36, 1.8, 4, 16, 3)
    return p


IDLE = idle(0)
result = make_actions('Khalkotauroi', [('1_Khalkotauroi_Idle', idle, TI, True), ('2_Khalkotauroi_Run', run, TR, True), ('3_Khalkotauroi_Attack', attack, TA, False)], MOVES, SCALED)
FEET = [l[2] for l in LEGS.values()]
result['ground'] = [ground(FEET, '1_Khalkotauroi_Idle', 12), ground(FEET, '2_Khalkotauroi_Run', 1), ground(FEET, '3_Khalkotauroi_Attack', 4)]
usar('1_Khalkotauroi_Idle')
