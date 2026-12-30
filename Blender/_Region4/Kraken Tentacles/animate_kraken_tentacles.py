"""1_Tentacle_Curl, 5 s loop: the tentacle starts upright, curls its tip towards the side of the cups, holds for a moment and
straightens again, while it leans gently to the left and to the right. The first piece stays still, planted on the ground.
2_Tentacle_Grab, 4 s, starts and ends like frame 1 of the curl: draws back, reaches to the side, climbs winding round something
invisible that stands upright (marker GrabClosed), squeezes and lifts it, then lets go (marker Release)."""
FPS = 60
KIT = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\_Kit\animation_kit.py"
exec(open(KIT, encoding="utf-8").read())
exec(open(KIT.replace('animation_kit', 'motion_kit'), encoding="utf-8").read())
from mathutils import Quaternion
CHAIN = sorted(o.name for o in bpy.data.objects if o.name.startswith('Tentacle_'))
clear_animations()
joints(*CHAIN)
T = 5.
CURL = 190.                                                  # degrees of the whole curl: raise it for a tighter one
SWAY = 13.                                                   # degrees the tip leans to each side
LAG = 1.3                                                    # delay of the sway from the ground to the tip, in radians
AXIS = V((0, 0, 1)).cross(V((.80, -.60, 0)))                 # the curl goes to the side of the cups


def curl(t):
    p, w = Pose(), 2 * pi * 2 * t / T
    n = len(CHAIN) - 1
    for i, name in enumerate(CHAIN[1:]):
        q = i / (n - 1)                                      # 0 near the ground, 1 at the tip
        late = .45 * (1 - q)                                 # the tip curls first; the body follows
        k = pulse(t, .35 + late, 1.75 + late, 2.45 + late, 4.05 + late)
        p.turn(name, turn(AXIS, CURL * (.12 + 1.76 * q) / n * k))
        p.add(name, 0, SWAY * (.7 + .6 * q) / n * sin(w - LAG * q), 0)
    return p


TG, CLOSED, RELEASE = 4., 1.45, 2.75
HELD, GRIP = .30, 1.30                                       # radius of the invisible thing, in studs, and how tight it winds
D_ = V((.80, -.60, 0))                                       # where the cups look
S_ = V((.60, .80, 0))                                        # the side it goes to
STEM = 6                                                     # the pieces before this one bend to the side; from it on they wind
CLIMB = (90, 90, 83, 64, 45, 32, 27, 25)                     # degrees over the ground of each piece; the last value serves the rest
THICK = [max(v.co.dot(D_) for v in O[n].data.vertices if abs(v.co.z) < .12) for n in CHAIN]      # from the middle to the cups' side
LONG = [(AT[b] - AT[a]).length for a, b in zip(CHAIN, CHAIN[1:])]
LONG.append(LONG[-1])


def wound():
    """turn of each piece from the one below, when it holds an upright thing: it goes to the side and climbs round it, cups inwards"""
    rest = Matrix((D_, V((0, 0, 1)).cross(D_), V((0, 0, 1)))).transposed()
    old, out, a = ID, [], 0.
    for i in range(len(CHAIN)):
        e = rad(CLIMB[min(i, len(CLIMB) - 1)])
        if i >= STEM - 2:
            a += LONG[i] * cos(e) / (HELD + THICK[i]) * GRIP * min(1, (i - STEM + 3) / 3)
        up = (S_ * cos(a) + D_ * sin(a)) * cos(e) + V((0, 0, sin(e)))
        cups = D_ * cos(a) - S_ * sin(a)
        new = Matrix((cups, up.cross(cups), up)).transposed() @ rest.transposed()
        out.append((old.transposed() @ new).to_quaternion())
        old = new
    return out, math.degrees(a)


WOUND, TURN = wound()


def grab(t):
    if t <= 0 or t >= TG:
        return curl(0)
    p, n = Pose(), len(CHAIN) - 1
    back = pulse(t, 0, .32, .36, .66)                        # draws back, to the other side
    lift = pulse(t, CLOSED + .05, CLOSED + .45, RELEASE - .2, RELEASE + .25)
    tight = pulse(t, CLOSED - .1, CLOSED + .12, RELEASE - .15, RELEASE) * (.6 + .4 * sin(2 * pi * 1.7 * (t - CLOSED)))
    rest = 1 - pulse(t, 0, .4, 3.4, TG)
    for i, name in enumerate(CHAIN[1:], 1):
        q = (i - 1) / (n - 1)
        if i < STEM:
            k = pulse(t, .34, .92, RELEASE + .25, 3.8) * (1 - .10 * lift)
        else:                                                # winds from the body to the tip, unwinds from the tip
            u = (i - STEM) / (n - STEM)
            k = pulse(t, .56 + .40 * u, 1.0 + .45 * u, RELEASE + .22 * (1 - u), 3.35 + .3 * (1 - u)) * (1 + .03 * tight)
        p.turn(name, Quaternion().slerp(WOUND[i], k).to_matrix() if k <= 1 else Matrix.Rotation(WOUND[i].angle * k, 3, WOUND[i].axis))
        p.turn(name, turn(V((0, 0, 1)).cross(S_), -34 / n * back * q))
        p.add(name, 0, SWAY * (.7 + .6 * q) / n * sin(-LAG * q) * rest, 0)
    return p


result = make_actions('Kraken Tentacles', [('1_Tentacle_Curl', curl, T, True), ('2_Tentacle_Grab', grab, TG, False)], CHAIN, [])
for name, at in (('GrabClosed', CLOSED), ('Release', RELEASE)):
    bpy.data.actions['2_Tentacle_Grab'].pose_markers.new(name).frame = 1 + round(at * FPS)
