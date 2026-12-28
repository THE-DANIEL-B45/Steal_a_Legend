# Pivots and animations of the Griffin. Run after build_griffin.py, in the same Blender.
# Only rigid pivots (position and rotation), so the game can use the same movement.
import bpy, math
from mathutils import Matrix, Vector

P = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\.claude\skills\animacoes-no-mesmo-modelo\scripts"
exec(open(P + r"\animacoes.py", encoding="utf-8").read())
K = 1 / 150.0
FPS = 24


def at(X, sx, sy):
    """reference pixels -> metres, as in build_griffin.py"""
    return Vector((X * K, (sx - 868) * K, (594 - sy) * K))


O = bpy.data.objects
if "Anim_Corpo" not in O:
    root = O["Griffin_Root"]
    # height of the flight, then everything that flies, then the body, which breathes without moving the legs
    V = {"Anim_Altura": pivo("Anim_Altura", at(0, 870, 470), root)}

    def joint(name, place, parent, *pieces):
        V[name] = pivo(name, place, V[parent])
        for p in pieces:
            prender(O[p], V[name])

    joint("Anim_Tudo", at(0, 870, 470), "Anim_Altura")
    joint("Anim_Corpo", at(0, 870, 470), "Anim_Tudo", "Main_Lion_Body")
    joint("Pivo_Pescoco", at(0, 818, 432), "Anim_Corpo", "Neck", "Neck_Feathers")
    joint("Pivo_Peito", at(0, 790, 405), "Pivo_Pescoco", "Chest_Feathers")
    joint("Pivo_Cabeca", at(0, 818, 388), "Pivo_Pescoco", "Eagle_Head")
    joint("Pivo_Bico", at(0, 766, 372), "Pivo_Cabeca", "Beak_Lower")
    for s, c, side in ((1, "L", "Left"), (-1, "R", "Right")):
        joint("Pivo_Asa_" + c, at(34 * s, 850, 416), "Anim_Corpo", side + "_Upper_Arm")
        joint("Pivo_Cotovelo_" + c, at(56 * s, 884, 424), "Pivo_Asa_" + c, side + "_Wing")
        for n, (sx, sy) in enumerate(((898, 408), (886, 422), (872, 434), (858, 446)), 1):   # scaled as WING_SCALE
            joint("Pivo_Penas%d_%s" % (n, c), at(62 * s, 848 + (sx - 848) * 1.4, 422 + (sy - 422) * 1.4), "Pivo_Cotovelo_" + c,
                  "%s_Wing_Feathers_%d" % (side, n))
    for s, c, side in ((1, "L", "Left"), (-1, "R", "Right")):
        joint("Pivo_Quadril_F" + c, at(48 * s, 828, 474), "Anim_Tudo", "Front_%s_Eagle_Leg" % side)
        joint("Pivo_Joelho_F" + c, at(46 * s, 824, 525), "Pivo_Quadril_F" + c, "Front_%s_Shin" % side)
        joint("Pivo_Pata_F" + c, at(46 * s, 825, 573), "Pivo_Joelho_F" + c, "Front_%s_Foot" % side)
        joint("Pivo_Quadril_R" + c, at(48 * s, 940, 478), "Anim_Tudo", "Hind_%s_Lion_Leg" % side)
        joint("Pivo_Joelho_R" + c, at(47 * s, 955, 530), "Pivo_Quadril_R" + c, "Hind_%s_Lion_Shank" % side)
        joint("Pivo_Pata_R" + c, at(48 * s, 958, 574), "Pivo_Joelho_R" + c, "Hind_%s_Lion_Paw" % side)
    joint("Pivo_Cauda_1", at(0, 968, 431), "Anim_Corpo", "Tail_1")
    joint("Pivo_Cauda_2", at(0, 993.5, 462), "Pivo_Cauda_1", "Tail_2")
    joint("Pivo_Cauda_3", at(0, 1001.5, 500), "Pivo_Cauda_2", "Tail_3")
    joint("Pivo_Cauda_4", at(0, 1013, 525), "Pivo_Cauda_3", "Tail_Feather_Tuft")

PIVOTS = [o for o in O if o.name.startswith(("Pivo_", "Anim_"))]
TAU = 2 * math.pi
TIMES = {"1_Parada": 8 * FPS, "2_Voando": 5 * FPS, "3_Voando_Parado": 8 * FPS, "4_Ataque": 18}
REST = {}
for o in PIVOTS:                 # everything back to the rest pose before the actions are made again
    if o.animation_data:
        o.animation_data.action = None
    REST[o.name] = o["rest"] = tuple(o.get("rest", o.location))
    o.location, o.rotation_euler = REST[o.name], (0, 0, 0)
for name, end in TIMES.items():
    if name in bpy.data.actions:
        bpy.data.actions.remove(bpy.data.actions[name])
    _criar(name, 1, end)
for o in PIVOTS:
    repouso(o, "location", "rotation_euler")
# ================================================================ 1_Parada
END = TIMES["1_Parada"]
usar("1_Parada")


def move(name, axis, f, base=0.0):
    chaves(O[name], "location", axis, [REST[name][axis] + base + f(q / FPS) * K for q in range(END)])


def turn(name, axis, f):
    chaves(O[name], "rotation_euler", axis, [math.radians(f(q / FPS)) for q in range(END)])


def wave(t, period, delay=0.0):
    return math.sin(TAU * (t - delay) / period)


def breath(t, delay=0.0):
    """0 empty, 1 full; 4 s: breathes in for 1.7 s and lets go slowly"""
    p = ((t - delay) % 4.0) / 4.0
    k = 0.425
    return 0.5 - 0.5 * math.cos(math.pi * p / k) if p < k else 0.5 + 0.5 * math.cos(math.pi * (p - k) / (1 - k))


def smooth(x):
    x = max(0.0, min(1.0, x))
    return x * x * x * (x * (6 * x - 15) + 10)


# wings: folded, open to the sides, BEATS slow beats, fold again
OPEN, START, BEAT, BEATS, FOLD = 0.5, 1.75, 1.2, 4, 1.25
STOP = START + BEAT * BEATS


def spread(t, late=0.0):
    """0 folded, 1 open. The arm goes first and the feathers last; to fold, the feathers close first"""
    return smooth((t - OPEN - late) / (START - OPEN - 0.3)) * (1 - smooth((t - STOP + late * 0.5) / (FOLD - 0.1)))


def stroke(t):
    """1 wing up, 0 wing down; the way down is faster. Up while opening and folding"""
    if t <= START or t >= STOP:
        return 1.0
    p, k = ((t - START) % BEAT) / BEAT, 0.44
    return 0.5 + 0.5 * math.cos(math.pi * p / k) if p < k else 0.5 - 0.5 * math.cos(math.pi * (p - k) / (1 - k))


def rising(t):
    """how fast the wing is going up, 0 to 1: the elbow bends on the way up and stretches on the way down"""
    return max(0.0, stroke(t + 0.05) - stroke(t - 0.05)) / 0.24


R = lambda d, a: Matrix.Rotation(math.radians(d), 3, a)


def arm_pose(t):
    o = spread(t)
    return R(-(-14 + 40 * stroke(t)) * o, 'Y') @ R(-46 * o, 'Z') @ R(16 * o, 'Y')


def hand_pose(t):
    """in the space of the body: tilt around its length, turn outwards, beat around the length of the body"""
    o, u, up = spread(t, 0.12), stroke(t - 0.09), rising(t - 0.05)
    return R(-(-27 + 62 * u) * o, 'Y') @ R(-(78 - 20 * up) * o, 'Z') @ R((22 + 18 * (1 - u)) * o, 'Y')


# breathing: the body swells upwards, the neck and the chest feathers follow, the head answers late
move("Anim_Corpo", 2, lambda t: 3.2 * breath(t) + 2.4 * spread(t) * (0.5 - stroke(max(0, t - 0.08))))
turn("Anim_Corpo", 0, lambda t: -1.1 * breath(t))
turn("Pivo_Pescoco", 0, lambda t: -2.0 * breath(t, 0.08))
move("Pivo_Peito", 1, lambda t: -4.0 * breath(t, 0.05))
move("Pivo_Peito", 2, lambda t: 2.0 * breath(t, 0.05))
turn("Pivo_Peito", 0, lambda t: 3.0 * breath(t, 0.05))
move("Pivo_Cabeca", 2, lambda t: 1.5 * breath(t, 0.2))
turn("Pivo_Cabeca", 0, lambda t: -2.6 * breath(t, 0.25) + 0.8)
turn("Pivo_Cabeca", 2, lambda t: 3.5 * wave(t, 8))
turn("Pivo_Cabeca", 1, lambda t: 1.5 * wave(t, 8, 0.4))
# the beak opens slowly while the air comes in
turn("Pivo_Bico", 0, lambda t: 22 * breath(t, 0.25) ** 1.3)
# wings
def bake(name, pose):
    e, rows = None, []
    for q in range(END):
        e = pose(q / FPS).to_euler('XYZ', e) if e else pose(q / FPS).to_euler('XYZ')
        rows.append(tuple(e))
    for s, c in ((1, "L"), (-1, "R")):
        for axis in range(3):
            chaves(O[name + c], "rotation_euler", axis, [r[axis] * (s if axis else 1) for r in rows])


bake("Pivo_Asa_", arm_pose)
bake("Pivo_Cotovelo_", lambda t: arm_pose(t).inverted() @ hand_pose(t))
# the feathers fan out as the wing opens, close a little on the way up and bend late
for c in "LR":
    for n, fan in enumerate((8, 0, -10, -23), 1):
        turn("Pivo_Penas%d_%s" % (n, c), 0, lambda t: (fan + (0, 0, 7, 30)[n - 1] * (1 - stroke(t - 0.09))) * spread(t, 0.25) * (1 - 0.35 * rising(t))
             + (17 - 2 * n) * spread(t, 0.12) * (stroke(t - 0.21) - stroke(t - 0.09)))
# tail: one wave that runs down to the tuft
turn("Pivo_Cauda_1", 2, lambda t: 10 * wave(t, 4))
turn("Pivo_Cauda_1", 0, lambda t: 3 * wave(t, 4, 0.6))
turn("Pivo_Cauda_2", 1, lambda t: 9 * wave(t, 4, 0.3))
turn("Pivo_Cauda_3", 1, lambda t: 10 * wave(t, 4, 0.6))
turn("Pivo_Cauda_4", 2, lambda t: 15 * wave(t, 4, 0.9))
turn("Pivo_Cauda_4", 0, lambda t: 5 * wave(t, 4, 1.2))
# ================================================================ 2_Voando
END = TIMES["2_Voando"]
usar("2_Voando")
WING = 12 / FPS                  # one beat; 10 beats in the loop. The loop must hold an even number of beats
AIR = 2.5
Q = WING * FPS / 20              # the delays below were set for a beat of 20 frames
HEIGHT = 110                     # the game has its own height for creatures that fly: this one is only in Anim_Altura


def flap(t):
    p, k = (t % WING) / WING, 0.44
    return 0.5 + 0.5 * math.cos(math.pi * p / k) if p < k else 0.5 - 0.5 * math.cos(math.pi * (p - k) / (1 - k))


def flap_up(t):
    return max(0.0, flap(t + Q * (0.04)) - flap(t - Q * (0.04))) / 0.27


def fly_arm(t):
    return R(18 - 50 * flap(t), 'Y') @ R(-46, 'Z') @ R(16, 'Y')


def fly_hand(t):
    u, up = flap(t - Q * (0.07)), flap_up(t - Q * (0.04))
    return R(32 - 74 * u, 'Y') @ R(-(80 - 24 * up), 'Z') @ R(20 + 20 * (1 - u), 'Y')


def air(t):
    """0 empty, 1 full; AIR seconds"""
    return 0.5 - 0.5 * math.cos(TAU * t / AIR)


# lean of each joint in degrees: leaning back in the flight, hanging down when it stays in place
FLIGHT = {"Quadril_F": 26, "Joelho_F": 17, "Pata_F": 24, "Quadril_R": 28, "Joelho_R": 17, "Pata_R": 26,
          "1": 34, "2": 22, "3": 2, "4": -44}
HOVER = {"Quadril_F": 7, "Joelho_F": 9, "Pata_F": 22, "Quadril_R": 0, "Joelho_R": 10, "Pata_R": 24,
         "1": 12, "2": 8, "3": 4, "4": -10}


def fly_common(pose, hang=lambda t: 0.0):
    """what every flight shares: height, breath, wings, legs and tail"""
    move("Anim_Altura", 2, lambda t: HEIGHT)
    move("Anim_Corpo", 2, lambda t: 1.5 * air(t))
    turn("Pivo_Peito", 0, lambda t: 2.5 * air(t) + 3 * (0.5 - flap(t - Q * (0.2))))
    move("Pivo_Peito", 1, lambda t: -2.5 * air(t))
    turn("Pivo_Bico", 0, lambda t: 12 * air(t - 0.2))
    bake("Pivo_Asa_", fly_arm)
    bake("Pivo_Cotovelo_", lambda t: fly_arm(t).inverted() @ fly_hand(t))
    for c in "LR":
        for n, fan in enumerate((8, 0, -10, -23), 1):
            turn("Pivo_Penas%d_%s" % (n, c), 0, lambda t: (fan + (0, 0, 7, 32)[n - 1] * (1 - flap(t - Q * (0.07)))) * (1 - 0.35 * flap_up(t))
                 + (17 - 2 * n) * (flap(t - Q * (0.17)) - flap(t - Q * (0.07))))
    # legs: relaxed and leaning back, each one sways a little late
    for c, late in (("L", 0.0), ("R", 0.07)):
        for name, lean, sway, d in (("Quadril_F", pose["Quadril_F"], 3, 0.10), ("Joelho_F", pose["Joelho_F"], 4, 0.17), ("Pata_F", pose["Pata_F"], 5, 0.24),
                                    ("Quadril_R", pose["Quadril_R"], 3, 0.14), ("Joelho_R", pose["Joelho_R"], 4, 0.21), ("Pata_R", pose["Pata_R"], 5, 0.28)):
            turn("Pivo_" + name + c, 0, lambda t: lean + (hang(t) if "Quadril" in name else 0) + sway * 2 * (0.5 - flap(t - Q * (d - late))))
    # tail: streams behind, with a wave that runs down to the tuft
    W2 = WING * 2
    for name, up, bob, d in (("1", pose["1"], 3, .15), ("2", pose["2"], 4, .25), ("3", pose["3"], 5, .35), ("4", pose["4"], 7, .45)):
        turn("Pivo_Cauda_" + name, 0, lambda t: up + bob * 2 * (flap(t - Q * (d)) - 0.5))
    turn("Pivo_Cauda_1", 2, lambda t: 6 * wave(t, W2))
    turn("Pivo_Cauda_2", 1, lambda t: 8 * wave(t, W2, Q * .15))
    turn("Pivo_Cauda_3", 1, lambda t: 9 * wave(t, W2, Q * .30))
    turn("Pivo_Cauda_4", 2, lambda t: 12 * wave(t, W2, Q * .45))


fly_common(FLIGHT)
# the body is pushed up by each beat and sinks while the wings rise
move("Anim_Tudo", 2, lambda t: 9 * (0.5 - flap(t - Q * (0.14))) + 3 * wave(t, 5))
turn("Anim_Tudo", 0, lambda t: 6 + 4 * (0.5 - flap(t - Q * (0.05))))
turn("Anim_Tudo", 1, lambda t: 2 * wave(t, 5))
turn("Pivo_Pescoco", 0, lambda t: 3 - 2.5 * (0.5 - flap(t - Q * (0.1))))
turn("Pivo_Cabeca", 0, lambda t: -9 - 2 * (0.5 - flap(t - Q * (0.05))))     # keeps the eyes level
turn("Pivo_Cabeca", 2, lambda t: 4 * wave(t, 5, 0.5))
# ================================================================ 3_Voando_Parado
END = TIMES["3_Voando_Parado"]
usar("3_Voando_Parado")
WING = 16 / FPS                  # calmer than the flight; 12 beats in the loop
Q = WING * FPS / 20
AIR = 4.0


def look(t):
    """1 looks to its left, -1 to its right, with a pause on each side"""
    return smooth((t - 0.4) / 1.3) - 2 * smooth((t - 3.1) / 1.7) + smooth((t - 6.5) / 1.3)


def tilt(t):
    """1 leaning up (first half), -1 leaning down (second half)"""
    return wave(t, 8)


fly_common(HOVER, lambda t: 8 * tilt(t - 0.1))      # the legs hang straight while the body leans
move("Anim_Tudo", 2, lambda t: 9 * (0.5 - flap(t - Q * 0.14)) + 5 * wave(t, 8, 0.4))
turn("Anim_Tudo", 0, lambda t: -7 - 8 * tilt(t) + 4 * (0.5 - flap(t - Q * 0.05)))
turn("Anim_Tudo", 1, lambda t: 2 * look(t - 0.2))
turn("Pivo_Pescoco", 0, lambda t: 5 + 3 * tilt(t - 0.1) - 2.5 * (0.5 - flap(t - Q * 0.1)))
turn("Pivo_Pescoco", 2, lambda t: 6 * look(t - 0.1))
turn("Pivo_Cabeca", 0, lambda t: 1 + 2 * tilt(t - 0.2) - 2 * (0.5 - flap(t - Q * 0.05)))
turn("Pivo_Cabeca", 1, lambda t: 4 * look(t))
turn("Pivo_Cabeca", 2, lambda t: 30 * look(t))
# ================================================================ 4_Ataque
# in the air: climbs with the wings high, throws the claws forward, rips down and bites.
# Starts and ends in the first pose of 3_Voando_Parado
END = TIMES["4_Ataque"]
usar("3_Voando_Parado")
bpy.context.scene.frame_set(1)
FROM = {o.name: (tuple(o.location), tuple(o.rotation_euler)) for o in PIVOTS}
usar("4_Ataque")


def keys(*points):
    """value at each frame, stopping softly at every key; a third item "hit" makes that stretch only accelerate"""
    def f(t):
        q = t * FPS + 1
        if q <= points[0][0]:
            return points[0][1]
        for a, b in zip(points, points[1:]):
            if q <= b[0]:
                x = (q - a[0]) / (b[0] - a[0])
                x = x ** 1.8 if len(b) > 2 else x * x * (3 - 2 * x)
                return a[1] + (b[1] - a[1]) * x
        return points[-1][1]
    return f


def later(f, d):
    return lambda t: f(max(0.0, min((END - 1) / FPS, t - d / FPS)))


def fit(name, path, axis, rows):
    """meets the first pose exactly at both ends"""
    want = FROM[name][0 if path == "location" else 1][axis]
    a, b = want - rows[0], want - rows[-1]
    chaves(O[name], path, axis, [v + a * max(0, 1 - q / 3) + b * max(0, 1 - (END - 1 - q) / 3) for q, v in enumerate(rows)])


for o in PIVOTS:                 # everything holds the first pose; what moves is written over it
    for axis in range(3):
        fit(o.name, "location", axis, [FROM[o.name][0][axis]] * END)
        fit(o.name, "rotation_euler", axis, [FROM[o.name][1][axis]] * END)


def add(name, axis, f):
    base = FROM[name][1][axis]
    fit(name, "rotation_euler", axis, [base + math.radians(f(q / FPS)) for q in range(END)])


def shift(name, axis, f):
    fit(name, "location", axis, [FROM[name][0][axis] + f(q / FPS) * K for q in range(END)])


# the whole body: back and up, then thrown forward and down
shift("Anim_Tudo", 1, keys((1, 0), (4, 14), (8, 2), (9.5, -8), (12, -62, "hit"), (13.5, -64), (18, 0)))
shift("Anim_Tudo", 2, keys((1, 0), (4, 14), (8, 32), (9.5, 32), (12, -12, "hit"), (13.5, -14), (18, 0)))
add("Anim_Tudo", 0, keys((1, 0), (4, -12), (8, -26), (9.5, -28), (12, 17, "hit"), (13.5, 16), (18, 0)))
# front legs: tucked, stretched forward with the claws open, then ripping down
for c, late in (("L", 0.0), ("R", 0.7)):                  # one claw comes just after the other
    add("Pivo_Quadril_F" + c, 0, later(keys((1, 0), (4, -28), (8, -68), (9.5, -74), (12, -20, "hit"), (13.5, 12), (17.3, 0)), late))
    add("Pivo_Joelho_F" + c, 0, later(keys((1, 0), (4, 48), (8, 12), (9.5, -4), (12, 12, "hit"), (13.5, 20), (17.3, 0)), late))
    add("Pivo_Pata_F" + c, 0, later(keys((1, 0), (4, 14), (8, 18), (9.5, 14), (12, 8, "hit"), (13.5, 18), (17.3, 0)), late))
    add("Pivo_Quadril_R" + c, 0, later(keys((1, 0), (4, -8), (9.5, -10), (12, 30, "hit"), (14, 30), (17.3, 0)), late))
    add("Pivo_Joelho_R" + c, 0, later(keys((1, 0), (4, 14), (9.5, 18), (12.5, 12), (17.3, 0)), late))
    add("Pivo_Pata_R" + c, 0, later(keys((1, 0), (9.5, 6), (12.5, 12), (17.3, 0)), late))
# neck and head: pulled back, then thrown forward; the beak snaps shut on the hit.
# The head turns back at most 8 degrees, or the top of the neck shows through the forehead
add("Pivo_Pescoco", 0, keys((1, 0), (4, -6), (8, 6), (9.5, 4), (12, 18, "hit"), (13.5, 16), (18, 0)))
add("Pivo_Cabeca", 0, keys((1, 0), (4, -3), (8, 12), (9.5, 8), (11, -6), (12, -5), (13.5, -4), (18, 0)))
add("Pivo_Peito", 0, keys((1, 0), (4.5, 5), (9, -5), (12, 9), (14.5, -3), (18, 0)))
add("Pivo_Bico", 0, keys((1, 0), (4, 6), (8, 25), (11, 27), (12, 0, "hit"), (18, 0)))
# wings: held high while it climbs, beaten down with the blow. fly_arm and fly_hand read the beat from flap
flap = keys((1, 1), (4, 0.9), (8, 1.15), (9.5, 1.15), (12, -0.1, "hit"), (13.2, -0.1), (17, 1), (18, 1))
flap_up = lambda t: min(1.0, max(0.0, flap(t + 0.04) - flap(t - 0.04)) / 0.5)
for name, pose in (("Pivo_Asa_", fly_arm), ("Pivo_Cotovelo_", lambda t: fly_arm(t).inverted() @ fly_hand(t))):
    e, rows = None, []
    for q in range(END):
        e = pose(q / FPS).to_euler('XYZ', e) if e else pose(q / FPS).to_euler('XYZ')
        rows.append(tuple(e))
    for side, c in ((1, "L"), (-1, "R")):
        for axis in range(3):
            fit(name + c, "rotation_euler", axis, [v[axis] * (side if axis else 1) for v in rows])
for c in "LR":
    for n, fan in enumerate((8, 0, -10, -23), 1):
        fit("Pivo_Penas%d_%s" % (n, c), "rotation_euler", 0, [math.radians(
            (fan + (0, 0, 7, 32)[n - 1] * (1 - flap(t - Q * 0.07))) * (1 - 0.35 * flap_up(t))
            + (17 - 2 * n) * (flap(t - Q * 0.17) - flap(t - Q * 0.07))) for t in (q / FPS for q in range(END))])
# tail: drops while it climbs and streams behind the blow
whip = keys((1, 0), (4, -4), (9, 6), (12.5, 26), (18, 0))
for name, k, d in (("1", 1.0, 0), ("2", 0.7, 0.7), ("3", 0.4, 1.2), ("4", -0.9, 1.6)):
    add("Pivo_Cauda_" + name, 0, lambda t: k * later(whip, d)(t))
bpy.context.scene.frame_set(1)
usar("4_Ataque")
instalar_painel("Grifo")
