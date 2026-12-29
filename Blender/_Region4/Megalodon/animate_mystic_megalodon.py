"""Animations of the Mystic Megalodon. 1_..._Idle, 3 s loop: floats and looks to both sides. 2_..._Swim, 1.2 s loop: the tail beats from side to
side, mouth open. 3_..._Attack, 0.75 s: one bite, the jaws shut at 0.30 s (marker BiteImpact)."""
FPS = 60
KIT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\_Kit\animation_kit.py"
exec(open(KIT, encoding="utf-8").read())
exec(open(KIT.replace('animation_kit', 'motion_kit'), encoding="utf-8").read())
BODY, SIDES = 'Anim_Corpo', (('R', -1), ('L', 1))
SPINE = ['Spine_01', 'Spine_02', 'Spine_03', 'Tail_01', 'Tail_02', 'Tail_03', 'Tail_04']
TF = ['Tail_Fin_Upper', 'Tail_Fin_Upper_Tip', 'Tail_Fin_Lower']
FIN = {s: ['Pectoral_Fin_' + s, 'Pectoral_Fin_Tip_' + s, 'Pelvic_Fin_' + s] for s, _ in SIDES}
MOUTH = ['Mouth_Energy_1', 'Mouth_Energy_2', 'Mouth_Energy_3']
AURA = ['Dorsal_Energy', 'Tail_Energy', 'Rear_Energy', 'Fin_Energy_R', 'Fin_Energy_L', 'Belly_Energy_R', 'Belly_Energy_L']
EN = [f'Energy_{i:02}' for i in range(1, 13)]
MOVES = [BODY] + SPINE + TF + ['Dorsal_Fin', 'Anal_Fin', 'Head', 'Jaw_Lower'] + sum(FIN.values(), [])
SCALED = MOUTH + AURA + ['Eyelids', 'Bite_Shock', 'Bite_Slash'] + EN
clear_animations()
joints(*(MOVES + SCALED))
SHUT = -39.


def fire(p, t, T, k=1., m=1., stretch=0.):
    """the tongues of energy flicker: whole cycles only, so the loop closes"""
    n = max(1, round(T / .5))
    for i, nm in enumerate(MOUTH + AURA):
        a = 2 * pi * n * t / T + 1.9 * i
        g = (m if nm in MOUTH else k) * (1 + .16 * sin(a) + .08 * sin(2 * a + 1))
        p[nm] = (V(), rot(7 * sin(a - .8), 0, 9 * sin(a + .6)), V((g, g * (1 + stretch + .14 * sin(a + 1.2)), g)))


TI = 3.


def idle0(t):
    p = Pose()
    w = 2 * pi * t / TI
    p.add(BODY, 1.5 * sin(w - .7), 1.8 * sin(w), 0, (.04 * sin(w), 0, .12 + .15 * sin(w)))
    yaw = 15 * sin(w)
    p.add('Head', 1.5 * sin(2 * w), -yaw * .15, yaw * .8)
    p.add('Spine_01', 0, 0, yaw * .2)
    p.add('Jaw_Lower', -21 + 11 * sin(w - 1.2))
    for i, n in enumerate(SPINE[2:]):
        p.add(n, (1.0 + .55 * i) * sin(w - .5 - .5 * i), 0, -yaw * .09 + 1.0 * sin(w - .8 - .4 * i))
    for i, n in enumerate(TF):
        p.add(n, 3 * sin(w - 3.2 - .4 * i), 0, 3 * sin(w - 3.0))
    for s, d in SIDES:
        a = w - (.5 if d > 0 else 0)
        p.add(FIN[s][0], 4 * sin(a), d * 6 * sin(a - .4), d * 4 * sin(a))
        p.add(FIN[s][1], 0, d * 6 * sin(a - 1.2), 0)
        p.add(FIN[s][2], 4 * sin(a - 1), d * 6 * sin(a - 1.4), 0)
    p.add('Anal_Fin', 0, 0, 4 * sin(w - 1.5))
    return p


def idle(t):
    p = idle0(t)
    fire(p, t, TI, .9, .62)
    blink(p, 'Eyelids', t, (1.45,), .14)
    hide(p, EN + ['Bite_Shock', 'Bite_Slash'])
    return p


TS = 1.2


def swim0(t):
    p = Pose()
    w = 2 * pi * t / TS * 2
    p.add(BODY, 3 + 1.0 * sin(2 * w), 5 * sin(w - .3), 4 * sin(w), (-.10 * sin(w - .2), 0, .18 + .05 * sin(2 * w)))
    p.add('Spine_01', 0, 0, -1.5 * sin(w - .2))
    p.add('Head', -3, 0, -3.0 * sin(w - .1))
    p.add('Jaw_Lower', -6 + 4 * sin(w - .5))
    for i, n in enumerate(SPINE[1:]):
        p.add(n, 0, 0, -(3.2 + 2.0 * i) * sin(w - .8 - .48 * i))
    for i, n in enumerate(TF):
        p.add(n, 2 * sin(2 * w - i), 0, (-13, -8, -11)[i] * sin(w - 4.1 - .4 * (i == 1)))
    p.add('Dorsal_Fin', 0, 3 * sin(w - 1), 0)
    p.add('Anal_Fin', 0, 0, -7 * sin(w - 2.6))
    for s, d in SIDES:
        p.add(FIN[s][0], 4 * sin(w + .5), d * (-6 + 6 * sin(w - .3) * d), -d * 14)
        p.add(FIN[s][1], 0, 6 * sin(w - 1.1), -d * 8)
        p.add(FIN[s][2], 0, 7 * sin(w - 2.2), -d * 6)
    return p


def swim(t):
    p = swim0(t)
    fire(p, t, TS, 1.25, 1.0, .35)
    p.size('Eyelids', 0)
    stream(p, EN, t, TS, lambda q: swim0(q).point('Spine_03', AT['Spine_03'] + V((.9 * sin(40 * q), .3, .8 * cos(31 * q)))), (0, 7, 0), .75, 1.1, 5, (.6, .5, .6))
    hide(p, ['Bite_Shock', 'Bite_Slash'])
    return p


TA, HIT = .75, .30


def attack0(t):
    p = blend(IDLE, Pose(), 0, MOVES)
    J = -21 + 11 * sin(-1.2)
    q = lambda *v: track(t, (0, 0), *v, (TA, 0))
    p.add(BODY, q((.13, -5), (HIT, 4), (.42, 3)), 0, 0, (0, q((.13, .38), (HIT, -1.05), (.44, -.95)), q((.13, .05), (HIT, 0))))
    p.add('Head', q((.13, -8), (.22, -10), (HIT, 8), (.36, 5), (.45, 5)))
    p.add('Jaw_Lower', track(t, (0, 0), (.13, 4 - J), (.21, 7 - J), (HIT, SHUT - J), (.34, SHUT + 1.5 - J), (.38, SHUT - J), (.46, SHUT - J), (.66, 3), (TA, 0)))
    for i, n in enumerate(SPINE[2:]):
        p.add(n, 0, 0, track(t - .012 * i, (0, 0), (.11, 5), (.23, -9), (.36, 5), (.50, -2), (TA - .08, 0)))
    for i, n in enumerate(TF):
        p.add(n, 0, 0, track(t - .06, (0, 0), (.11, 9), (.23, -16), (.36, 9), (.50, -3), (TA - .08, 0)))
    for s, d in SIDES:
        p.add(FIN[s][0], 0, d * q((.13, -14), (HIT, 12), (.45, 4)), -d * q((.13, -6), (HIT, 16)))
        p.add(FIN[s][1], 0, d * q((.16, -10), (HIT + .03, 10), (.48, 2)), 0)
    return p


def attack(t):
    p = attack0(t)
    fire(p, t, TA, 1.0, 1.0)
    m = track(t, (0, 0), (.13, .45), (.24, .5), (HIT - .01, -.6), (.46, -.6), (.70, 0))
    for n in MOUTH:
        l, r, s = p[n]
        g = max(0., .62 + m)
        p[n] = (l, r, s * g)
    for n in AURA:
        l, r, s = p[n]
        p[n] = (l, r, s * (.9 + .5 * pulse(t, .2, HIT, .42, .7)))
    p.size('Eyelids', 0)
    at = attack0(HIT).point('Head', V((0, -4.05, 1.75)))
    g = track(t, (HIT - .02, 0), (HIT + .05, .85), (HIT + .17, 1.55), (HIT + .18, 0))
    f = 1 - ease(HIT + .06, HIT + .17, t)
    p['Bite_Shock'] = (at - AT['Bite_Shock'], rot(0, 60 * t, 0), V((g * max(f, .02), g * f, g * max(f, .02))))
    h = track(t, (HIT - .05, 0), (HIT + .02, 1.05), (HIT + .10, 1.3), (HIT + .15, 0))
    p['Bite_Slash'] = (at + V((0, -.25, .1)) - AT['Bite_Slash'], rot(track(t, (HIT - .05, -35), (HIT + .12, 20)), 0, 0), V((h, h, h)))
    burst(p, EN, t, HIT - .01, at, lambda j, z: (z.uniform(-8, 8), z.uniform(-6, 1), z.uniform(-6, 7)), .34, 1.5, 4, 5, 3)
    return p


IDLE = idle(0)
N = 'Mystic_Megalodon'
result = make_actions('Mystic Megalodon', [(f'1_{N}_Idle', idle, TI, True), (f'2_{N}_Swim', swim, TS, True), (f'3_{N}_Attack', attack, TA, False)], MOVES, SCALED)
bpy.data.actions[f'3_{N}_Attack'].pose_markers.new('BiteImpact').frame = 1 + round(HIT * FPS)
ALL = ['Jaw_Lower', 'Pectoral_Fin_Tip_R', 'Pectoral_Fin_Tip_L', 'Tail_Fin_Lower']
result['ground'] = [ground(ALL, f'1_{N}_Idle', 12), ground(ALL, f'2_{N}_Swim', 3), ground(ALL, f'3_{N}_Attack', 3)]
usar(f'1_{N}_Idle')