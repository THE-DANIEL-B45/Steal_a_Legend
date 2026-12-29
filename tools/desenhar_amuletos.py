# Modela e fotografa os anéis da loja de amuletos (AmuletConfig), com fundo transparente.
# Quem chama é tools/desenhar_amuletos.mjs, que depois põe o contorno:
#   blender -b --factory-startup --python tools/desenhar_amuletos.py -- <pasta> [treadmill1 money5 ...]
# O anel fica em pé no plano XZ, com o furo para a câmera (-Y). Cada nível soma peças ao anterior.
import math
import os
import random
import sys

import bmesh
import bpy
from mathutils import Euler, Matrix, Vector

args = sys.argv[sys.argv.index("--") + 1:]
OUT, ONLY = os.path.abspath(args[0]), args[1:]
SIZE = 640
KINDS = ("treadmill", "money", "diamonds", "hatch")


def rgb(text):
    """Cor de tela (sRGB) para a do Blender (linear)."""
    values = [int(text[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return tuple(v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4 for v in values) + (1,)


# Quatro tons por pedra: cada faceta sorteia um.
GEMS = {
    "treadmill": ("ffd34a", "ff9a1f", "ff6a12", "e23c08"),
    "money": ("a6ff8a", "45e06a", "17b552", "0a7f3e"),
    "diamonds": ("d8fbff", "7fe6ff", "35b9ff", "1a7ff0"),
    "hatch": ("ffd9f4", "ff8fdc", "f04fc0", "b82a9c"),
}
CHAOS = ("1a0836", "3c10a0", "8a2bff", "ff4fd8", "3fe0ff")
METALS = {  # claro, escuro, aspereza
    1: ("d98a4e", "9c5426", 0.42),
    2: ("e6ecf5", "9aa6bb", 0.28),
    3: ("ffc93a", "d98a10", 0.25),
    4: ("fff3cf", "ffb91f", 0.2),
    5: ("2a2140", "110a22", 0.22),
}

scene = bpy.context.scene
materials = {}


def material(color, metal=0.0, rough=0.4, glow=0.0):
    key = (color, metal, rough, glow)
    if key not in materials:
        item = bpy.data.materials.new(str(key))
        item.use_nodes = True
        shader = next(node for node in item.node_tree.nodes if node.type == "BSDF_PRINCIPLED")
        shader.inputs["Base Color"].default_value = rgb(color)
        shader.inputs["Metallic"].default_value = metal
        shader.inputs["Roughness"].default_value = rough
        shader.inputs["Emission Color"].default_value = rgb(color)
        shader.inputs["Emission Strength"].default_value = glow
        materials[key] = item
    return materials[key]


class Ring:
    def __init__(self, kind, level):
        self.kind, self.level = kind, level
        self.random = random.Random(KINDS.index(kind) * 10 + level)
        self.root = bpy.data.objects.new("Ring", None)
        scene.collection.objects.link(self.root)
        light, dark, rough = METALS[level]
        self.light, self.dark = material(light, 0.75, rough), material(dark, 0.8, rough + 0.08)
        self.trim = material("ffc42e", 0.8, 0.25) if level != 3 else material("fff0b8", 0.7, 0.25)
        shades = CHAOS if level == 5 else GEMS[kind]
        self.gem = [material(color, 0.0, 0.08, 0.5 if level == 5 else 0.1) for color in shades]
        self.kindGem = [material(color, 0.0, 0.08, 0.12) for color in GEMS[kind]]
        self.energy = material(GEMS[kind][1], 0, 0.4, 1.3)
        self.violet = material("a14bff", 0, 0.4, 1.5)

    def mesh(self, name, build, mats, matrix=Matrix(), shuffle=False, parent=True):
        bm = bmesh.new()
        build(bm)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        mats = mats if isinstance(mats, (list, tuple)) else [mats]
        if shuffle:
            for face in bm.faces:
                # A luz vem de cima, à esquerda: as facetas viradas para lá pegam os tons claros.
                facing = face.normal.dot(Vector((-0.45, -0.45, 0.77)))
                place = (1 - facing) / 2 * len(mats) + self.random.uniform(-0.7, 0.7)
                face.material_index = max(0, min(len(mats) - 1, int(place)))
        data = bpy.data.meshes.new(name)
        bm.to_mesh(data)
        bm.free()
        for item in mats:
            data.materials.append(item)
        thing = bpy.data.objects.new(name, data)
        scene.collection.objects.link(thing)
        thing.matrix_world = matrix
        if parent:
            thing.parent = self.root
        return thing

    def hull(self, points, mats, matrix=Matrix(), shuffle=False, parent=True):
        def build(bm):
            made = [bm.verts.new(point) for point in points]
            result = bmesh.ops.convex_hull(bm, input=made)
            loose = [item for item in result["geom_interior"] + result["geom_unused"] if isinstance(item, bmesh.types.BMVert)]
            bmesh.ops.delete(bm, geom=list(set(loose)), context="VERTS")
            bmesh.ops.dissolve_limit(bm, angle_limit=0.02, verts=bm.verts, edges=bm.edges)
        return self.mesh("Hull", build, mats, matrix, shuffle, parent)

    def prism(self, outline, depth, mats, matrix=Matrix(), parent=True):
        """Contorno (x, z) com espessura em Y; aceita formas côncavas."""
        def build(bm):
            front = [bm.verts.new((x, -depth / 2, z)) for x, z in outline]
            back = [bm.verts.new((x, depth / 2, z)) for x, z in outline]
            bm.faces.new(front)
            bm.faces.new(back[::-1])
            for i in range(len(outline)):
                j = (i + 1) % len(outline)
                bm.faces.new((front[i], back[i], back[j], front[j]))
        return self.mesh("Prism", build, mats, matrix, False, parent)

    def torus(self, radius, thick, mats, matrix=Matrix(), sides=6, steps=40, flat=1.0):
        """No plano XZ, de frente para a câmera."""
        def build(bm):
            loops = []
            for i in range(steps):
                a = 2 * math.pi * i / steps
                loops.append([bm.verts.new((
                    math.sin(a) * (radius + math.cos(b) * thick), math.sin(b) * thick * flat, math.cos(a) * (radius + math.cos(b) * thick),
                )) for b in (2 * math.pi * k / sides for k in range(sides))])
            for i in range(steps):
                one, two = loops[i], loops[(i + 1) % steps]
                for k in range(sides):
                    bm.faces.new((one[k], one[(k + 1) % sides], two[(k + 1) % sides], two[k]))
        return self.mesh("Torus", build, mats, matrix)

    def spike(self, at, direction, length, width, mats, flat=0.6, parent=True):
        """Ponta facetada, mais larga perto da base."""
        turn = Vector(direction).to_track_quat("Z", "Y").to_matrix().to_4x4()
        points = [(0, 0, length), (0, 0, -length * 0.12)]
        for k in range(4):
            a = math.pi / 2 * k
            points.append((math.cos(a) * width, math.sin(a) * width * flat, length * 0.28))
        return self.hull(points, mats, Matrix.Translation(at) @ turn, False, parent)

    # ---- partes do anel ----

    def band(self):
        level = self.level

        def build(bm):
            steps, loops = 44, []
            for i in range(steps):
                a = 2 * math.pi * i / steps
                top = max(0, math.cos(a)) ** 2
                inner, outer = 0.84, 1.02 + 0.03 * level + 0.12 * top
                wide = 0.17 + 0.02 * level + (0.1 + 0.02 * level) * top
                profile = [(inner, -wide * 0.8), (inner, wide * 0.8), (inner + 0.07, wide), (outer - 0.07, wide), (outer, wide * 0.55),
                           (outer, -wide * 0.55), (outer - 0.07, -wide), (inner + 0.07, -wide)]
                loops.append([bm.verts.new((math.sin(a) * r, y, math.cos(a) * r)) for r, y in profile])
            for i in range(steps):
                one, two = loops[i], loops[(i + 1) % steps]
                for k in range(8):
                    face = bm.faces.new((one[k], one[(k + 1) % 8], two[(k + 1) % 8], two[k]))
                    face.material_index = 1 if k in (0, 7) or (k in (5, 6, 3) and i % 4 == 0 and level >= 2) else 0
        self.mesh("Band", build, [self.light, self.dark])
        if level >= 2:  # filetes dos dois lados da faixa
            for side in (-1, 1):
                self.torus(1.0 + 0.03 * level, 0.035, self.trim, Matrix.Translation((0, side * (0.2 + 0.02 * level), 0)))
        if level >= 3:  # pedrinhas descendo pela faixa
            for side in (-1, 1):
                for k in range(1, level + 1):
                    a = side * (0.62 + k * 0.33)
                    at = Vector((math.sin(a), 0, math.cos(a))) * (1.06 + 0.03 * level)
                    self.brilliant(at + Vector((0, -0.13 - 0.02 * level, 0)), 0.115 - 0.008 * k, self.kindGem)
        if level == 5:  # rachaduras de energia
            for k in range(26):
                a = 0.75 + k * (2 * math.pi - 1.5) / 25
                r = (0.93, 1.03, 0.98)[k % 3]
                at = Vector((math.sin(a) * r, -0.275 - 0.2 * max(0, math.cos(a)) ** 2, math.cos(a) * r))
                lean = 0.9 if k % 2 else -0.6
                self.spike(at, (math.sin(a + lean), 0, math.cos(a + lean)), 0.24, 0.05, self.energy if k % 3 else self.violet)

    def brilliant(self, at, size, mats, face=(0, -1, 0.15), parent=True):
        """Lapidação redonda, com a mesa virada para `face`."""
        points = [(0, 0, -0.75)]
        for k in range(8):
            a = math.pi / 4 * k
            points.append((math.cos(a) * 0.55, math.sin(a) * 0.55, 0.42))
            points.append((math.cos(a + math.pi / 8), math.sin(a + math.pi / 8), 0.08))
            points.append((math.cos(a + math.pi / 8) * 0.98, math.sin(a + math.pi / 8) * 0.98, -0.05))
        turn = Vector(face).to_track_quat("Z", "Y").to_matrix().to_4x4()
        return self.hull(points, mats, Matrix.Translation(at) @ turn @ Matrix.Scale(size, 4), True, parent)

    def diamond(self, at, size, mats, turn=(0, 0, 0), parent=True):
        """De lado, como o ícone de diamante."""
        points = [(0, 0, -1.05)]
        for k in range(8):
            a = math.pi / 4 * k + math.pi / 8
            points.append((math.cos(a) * 0.62, math.sin(a) * 0.62, 0.55))
            points.append((math.cos(a), math.sin(a), 0.12))
        return self.hull(points, mats, Matrix.Translation(at) @ Euler(turn).to_matrix().to_4x4() @ Matrix.Scale(size, 4), True, parent)

    def egg(self, at, size, mats, turn=(0, 0, 0), parent=True, spots=None):
        points, steps, rows = [], 10, 7
        for row in range(rows + 1):
            t = math.pi * row / rows
            z, r = -math.cos(t), math.sin(t)
            r *= 0.86 - 0.17 * z
            for k in range(steps):
                a = 2 * math.pi * (k + row % 2 / 2) / steps
                points.append((math.cos(a) * r, math.sin(a) * r, z * 1.08))
        matrix = Matrix.Translation(at) @ Euler(turn).to_matrix().to_4x4() @ Matrix.Scale(size, 4)
        thing = self.hull(points, mats, matrix, True, parent)
        for x, z, r in ((-0.34, 0.4, 0.15), (0.12, 0.62, 0.12), (0.4, 0.1, 0.2), (-0.12, -0.05, 0.24), (-0.5, -0.32, 0.14), (0.22, -0.55, 0.17)) if spots else ():
            y = -math.sqrt(max(0, 1 - (z / 1.08) ** 2)) * (0.86 - 0.17 * z)
            y *= math.sqrt(max(0.05, 1 - (x / 0.86) ** 2))
            normal = Vector((x, y, z))
            place = matrix @ Matrix.Translation(normal) @ normal.to_track_quat("Z", "Y").to_matrix().to_4x4()
            disc = [(math.cos(k * math.pi / 3) * r, math.sin(k * math.pi / 3) * r, h) for k in range(6) for h in (-0.05, 0.05)]
            self.hull(disc, spots, place, False, parent)
        return thing

    BOLT = ((0.1, 1), (-0.62, -0.12), (-0.1, -0.12), (-0.3, -1), (0.62, 0.22), (0.08, 0.22), (0.5, 1))

    def bolt(self, at, size, mats, turn=(0, 0, 0), parent=True):
        matrix = Matrix.Translation(at) @ Euler(turn).to_matrix().to_4x4() @ Matrix.Scale(size, 4)
        return self.prism(self.BOLT, 0.42, mats, matrix, parent)

    def stone(self):
        """A pedra do meio, com a forma do tipo, e o que a segura."""
        level, kind = self.level, self.kind
        size = (0.5, 0.55, 0.6, 0.65, 0.7)[level - 1]
        center = Vector((0, -0.16, 1.16 + size * 0.42))
        back = center + Vector((0, 0.14, 0))
        tall = {"treadmill": 1.18, "money": 0.92, "diamonds": 1.0, "hatch": 1.14}[kind]
        # Base de metal atrás e duas molduras
        plate = [(math.cos(k * math.pi / 6) * size * 1.16, y, math.sin(k * math.pi / 6) * size * 1.16 * tall) for k in range(12) for y in (-0.12, 0.12)]
        self.hull(plate, self.dark, Matrix.Translation(back))
        shape = Matrix.Translation(center + Vector((0, 0.02, 0))) @ Matrix.Diagonal((1, 1, tall, 1))
        self.torus(size * 1.14, 0.075, self.light if level != 5 else self.trim, shape, steps=24)
        if level >= 4:
            self.torus(size * 1.34, 0.045, self.trim, shape, steps=24)
        if kind == "treadmill":
            points = []
            for k in range(10):
                a = 2 * math.pi * k / 10
                points += [(math.cos(a) * 0.98, 0.0, math.sin(a) * 1.12), (math.cos(a) * 0.68, -0.4, math.sin(a) * 0.8), (math.cos(a) * 0.6, 0.35, math.sin(a) * 0.7)]
            self.hull(points, self.gem, Matrix.Translation(center) @ Matrix.Scale(size, 4), True)
            self.bolt(center + Vector((0, -size * 0.44, 0)), size * 0.72, material("fff6b0", 0, 0.3, 0.7))
        elif kind == "money":
            points = []
            for x, z in ((0.98, 0.5), (0.62, 0.86)):
                for sx in (-1, 1):
                    for sz in (-1, 1):
                        points += [(sx * x, 0, sz * z), (sx * x * 0.66, -0.42, sz * z * 0.62), (sx * x * 0.7, 0.35, sz * z * 0.7)]
            self.hull(points, self.gem, Matrix.Translation(center) @ Matrix.Scale(size, 4), True)
            self.dollar(center + Vector((0, -size * 0.45, 0)), size * 0.42)
        elif kind == "diamonds":
            self.diamond(center + Vector((0, -size * 0.12, 0)), size * 0.98, self.gem, (0.25, 0, 0.2))
        else:
            self.egg(center + Vector((0, -0.05, 0)), size * 0.98, self.gem)
        # Garras
        for k in range(4 if level < 3 else 6):
            a = math.pi / 4 + k * math.pi / 2 if level < 3 else math.pi / 6 + k * math.pi / 3
            out = Vector((math.cos(a), 0, math.sin(a) * tall))
            self.spike(center + out * size * 1.16 + Vector((0, -0.05, 0)), -out + Vector((0, -0.7, 0)), size * 0.5, size * 0.15, self.trim, 1)
        return center, size, tall

    def dollar(self, at, size):
        gold = material("fff3a0", 0.1, 0.3, 0.5)
        s = ((0.62, 0.72), (0.62, 0.95), (-0.62, 0.95), (-0.62, -0.12), (0.34, -0.12), (0.34, -0.68), (-0.62, -0.68), (-0.62, -0.95), (0.62, -0.95), (0.62, 0.14), (-0.34, 0.14), (-0.34, 0.72))
        matrix = Matrix.Translation(at) @ Matrix.Scale(size, 4)
        self.prism(s, 0.3, gold, matrix)
        self.prism(((-0.13, -1.3), (0.13, -1.3), (0.13, 1.3), (-0.13, 1.3)), 0.24, gold, matrix)

    def crown(self, center, size, tall):
        level = self.level
        if level >= 2:  # folhas de louro dos dois lados
            for side in (-1, 1):
                for k in range(3 + (level >= 3)):
                    a = 0.42 + k * 0.24
                    at = Vector((side * math.sin(a) * 1.16, -0.2, math.cos(a) * 1.16))
                    self.spike(at, (side * math.cos(a - 0.7), -0.25, 0.55 - math.sin(a) * 0.5), 0.4 - 0.05 * k, 0.11, self.trim if k % 2 else self.light)
                self.brilliant(center + Vector((side * size * 1.42, -0.06, -size * 0.78)), 0.13 + 0.012 * level, self.kindGem)
        if level >= 3:  # raios em leque
            count = {3: 7, 4: 11, 5: 13}[level]
            for k in range(count):
                a = math.pi * (0.06 + 0.88 * k / (count - 1))
                out = Vector((math.cos(a), 0.12, math.sin(a) * tall))
                long = size * ((0.62 if k % 2 == 0 else 0.4) + (0.14 if level >= 4 else 0) + 0.2 * math.sin(a))
                mats = self.trim if k % 2 == 0 else (self.energy if level == 5 else self.light)
                self.spike(center + out * size * 1.18, out, long, size * 0.17, mats)
        if level >= 4:  # asas
            for side in (-1, 1):
                for k in range(5):
                    a = 0.62 - k * 0.27
                    direction = Vector((side * math.cos(a), 0.1, math.sin(a)))
                    at = center + Vector((side * size * 1.2, 0.1 + k * 0.03, -size * 0.12 * k))
                    long = (1.2 if level == 4 else 1.32) - k * 0.13
                    mats = (self.light if k % 2 == 0 else self.trim) if level == 4 else ((self.dark, self.energy, self.light, self.violet, self.dark)[k])
                    self.spike(at, direction, long, 0.24, mats, 0.4)
        if level == 5:  # órbitas e estilhaços no ar
            for radius, turn, mats in ((1.5, (0.25, 0.35, 0), self.violet), (1.78, (-0.2, -0.5, 0), self.energy)):
                tilt = Matrix.Translation((0, 0, 0.55)) @ Euler((math.radians(72) + turn[0], turn[1], 0)).to_matrix().to_4x4()
                self.torus(radius, 0.035, mats, tilt, steps=64)
            for k in range(14):
                a = 2 * math.pi * k / 14 + self.random.uniform(-0.12, 0.12)
                r = self.random.uniform(1.72, 2.02)
                at = Vector((math.cos(a) * r, self.random.uniform(-0.5, 0.4), 0.4 + math.sin(a) * r * 0.98))
                self.diamond(at, self.random.uniform(0.05, 0.12), self.gem[2:], (self.random.random() * 3, self.random.random() * 3, 0))

    # ---- o que ele dá ----

    def gift(self, at, size, turn):
        kind = self.kind
        if kind == "diamonds":
            self.diamond(at, size, [material(c, 0, 0.1, 0.3) for c in GEMS["diamonds"]], (0.12, turn, 0), False)
        elif kind == "treadmill":
            self.bolt(at, size * 1.15, [material("ffe23a", 0.1, 0.3, 0.5)], (0.1, turn, 0.35), False)
        elif kind == "hatch":
            shell = [material(c, 0, 0.35, 0.1) for c in ("fffaf0", "fff0dc", "f3dcc4", "dcbfa8")]
            self.egg(at, size * 0.92, shell, (0.1, turn, 0), False, material(self.random.choice(("ff6fcb", "57c8ff", "ffb92e", "7be05a")), 0, 0.4, 0.2))
        elif self.random.random() < 0.45:
            matrix = Matrix.Translation(at) @ Euler((0.25, turn, 0.3)).to_matrix().to_4x4() @ Matrix.Scale(size, 4)
            for radius, depth, color in ((1, 0.3, "ffb81c"), (0.72, 0.38, "ffe25a")):
                outline = [(math.cos(k * math.pi / 8) * radius, math.sin(k * math.pi / 8) * radius) for k in range(16)]
                self.prism(outline, depth, material(color, 0.45, 0.3, 0.12), matrix, False)
        else:
            matrix = Matrix.Translation(at) @ Euler((0.5, turn, 0.45)).to_matrix().to_4x4() @ Matrix.Scale(size, 4)

            def box(x, y, z, color):
                self.hull([(a * x, b * y, c * z) for a in (-1, 1) for b in (-1, 1) for c in (-1, 1)], material(color, 0, 0.5, 0.12), matrix, False, False)
            box(1.25, 0.72, 0.34, "3fd35c")
            box(1.1, 0.6, 0.37, "86f57a")
            box(0.32, 0.75, 0.4, "fff2a8")

    def gifts(self):
        """Mais e maiores a cada nível: no primeiro, um só; no último, um monte."""
        low = [(1.12, -1.12, 0.3, 0.2), (-1.14, -1.14, 0.29, -0.25), (0.45, -1.42, 0.27, -0.1), (-0.5, -1.42, 0.27, 0.3),
               (1.56, -0.62, 0.23, -0.4), (-1.58, -0.6, 0.23, 0.45), (1.62, -1.38, 0.28, 0.5), (-1.62, -1.38, 0.28, -0.5),
               (0.0, -1.3, 0.3, 0.12), (0.95, -1.62, 0.24, -0.35), (-0.98, -1.62, 0.24, 0.35), (1.74, -0.02, 0.17, 0.3), (-1.76, -0.02, 0.17, -0.3)]
        for x, z, size, turn in low[:(2, 4, 6, 9, 13)[self.level - 1]]:
            grow = 1.3 if self.level == 1 else 1.12 if self.level == 2 else 1
            self.gift(Vector((x, -0.95 - 0.12 * (z < -1.5), z + 0.12)), size * grow, turn)


def setup():
    for thing in list(bpy.data.objects):
        bpy.data.objects.remove(thing)
    camera = bpy.data.objects.new("Camera", bpy.data.cameras.new("Camera"))
    scene.collection.objects.link(camera)
    scene.camera = camera
    camera.data.type, camera.data.ortho_scale = "ORTHO", 4.35
    target = Vector((0, 0, 0.4))
    camera.location = target + Vector((0, -10, 1.6))
    camera.rotation_euler = (target - camera.location).to_track_quat("-Z", "Y").to_euler()
    for place, energy, size, color in (((-4, -6, 7), 330, 3, (1, 0.96, 0.88)), ((5, -5, 2), 130, 4, (0.75, 0.85, 1)), ((0, 5, 5), 380, 3, (1, 0.9, 1)), ((0, -7, -4), 60, 4, (1, 0.8, 0.7))):
        data = bpy.data.lights.new("Area", "AREA")
        data.energy, data.size, data.color = energy, size, color
        lamp = bpy.data.objects.new("Area", data)
        lamp.location = place
        lamp.rotation_euler = (target - Vector(place)).to_track_quat("-Z", "Y").to_euler()
        scene.collection.objects.link(lamp)
    # O metal reflete um céu claro em cima e um chão escuro.
    world = bpy.data.worlds.new("World")
    scene.world = world
    world.use_nodes = True
    nodes, links = world.node_tree.nodes, world.node_tree.links
    nodes.clear()
    out, back = nodes.new("ShaderNodeOutputWorld"), nodes.new("ShaderNodeBackground")
    ramp, split, coords = nodes.new("ShaderNodeValToRGB"), nodes.new("ShaderNodeSeparateXYZ"), nodes.new("ShaderNodeTexCoord")
    ramp.color_ramp.elements[0].position, ramp.color_ramp.elements[0].color = 0.3, (0.10, 0.08, 0.16, 1)
    ramp.color_ramp.elements[1].position, ramp.color_ramp.elements[1].color = 0.8, (0.8, 0.78, 0.76, 1)
    scale = nodes.new("ShaderNodeMath")
    scale.operation = "MULTIPLY_ADD"
    scale.inputs[1].default_value, scale.inputs[2].default_value = 0.5, 0.5
    links.new(coords.outputs["Generated"], split.inputs[0])
    links.new(split.outputs["Z"], scale.inputs[0])
    links.new(scale.outputs[0], ramp.inputs[0])
    links.new(ramp.outputs[0], back.inputs[0])
    links.new(back.outputs[0], out.inputs[0])
    scene.render.engine = "CYCLES"
    scene.cycles.samples = 48
    # Placa de vídeo, se houver.
    options = bpy.context.preferences.addons["cycles"].preferences
    try:
        options.compute_device_type = "OPTIX"
        options.get_devices()
        for device in options.devices:
            device.use = device.type == "OPTIX"
        scene.cycles.device = "GPU"
    except TypeError:
        pass
    scene.cycles.use_denoising = True
    scene.render.film_transparent = True
    scene.render.resolution_x = scene.render.resolution_y = SIZE
    scene.render.resolution_percentage = 100
    scene.view_settings.view_transform = "Standard"
    scene.render.image_settings.file_format, scene.render.image_settings.color_mode = "PNG", "RGBA"


setup()
fixed = set(bpy.data.objects)
for kind in KINDS:
    for level in range(1, 6):
        name = f"{kind}{level}"
        if ONLY and name not in ONLY:
            continue
        ring = Ring(kind, level)
        ring.band()
        ring.crown(*ring.stone())
        ring.gifts()
        ring.root.rotation_euler = (math.radians(6), 0, math.radians(-20))
        shrink = (1.12, 1.08, 1.0, 0.94, 0.9)[level - 1]
        ring.root.scale = (shrink,) * 3
        scene.render.filepath = os.path.join(OUT, f"3d_{name}.png")
        bpy.ops.render.render(write_still=True)
        for thing in set(bpy.data.objects) - fixed:
            bpy.data.objects.remove(thing)
