# Exporta o cenário da artista (lojas, templos, slots e esteiras), sem salvar nada no .blend:
#   blender -b --disable-autoexec <arquivo.blend> --python tools/exportar_cenario.py -- <raiz do projeto> <lojas|templos|esteiras|mapa>
# Gera build/fada/<id>.glb (a pasta é a liberada no Studio para envio) e src/server/World/Scenery/<id>.luau
# (lugar e tamanho de cada peça, e as caixas de colisão). O mapa também gera as imagens da grama e da parede.
#
# Cada modelo vira poucas malhas, com uma textura só, a paleta. O nome da malha diz o que ela é:
# Solid (comum), Glow (brilha), Clear34 (vidro com 34% de opacidade), Image (tem imagem própria),
# Belt (lona da esteira), as peças de MOVING (as que brilham começam com Glow), os grupos de GROUPS e WallLeft, WallRight, WallFront e WallBack (ver SEE_THROUGH).
import colorsys
import math
import os
import re
import sys

import bmesh
import bpy
import numpy
from mathutils import Matrix, Vector

ROOT, FILE = sys.argv[-2:]
FILE, _, ONLY = FILE.partition(":")  # "esteiras:4" exporta só a 4: dá para rodar várias ao mesmo tempo
MAX_TRIANGLES = 12000  # por malha; o Roblox recusa acima de 20 mil
GLOW = 0.6  # emissão a partir da qual o material brilha no jogo
FONT = "C:/Windows/Fonts/ariblk.ttf"  # a mesma dos letreiros da artista
TILE = 8  # pixels de cada cor na paleta

SHOPS = {
    "loja": ["Stall", "Decor", "Medieval_Items"],
    "amuletos": ["2_Loja_Rituais"],
    "fusao": ["3_Loja_Fusao"],
}
# Nada de texto em português dentro do modelo: ele não pode ser traduzido.
SKIP = r"^Sign_Loja_Counter$"
# objeto, material, área (x mínimo, x máximo, z mínimo, z máximo) e o texto novo.
TEXTS = [
    ("Fusion_Panel_Front", "Fus_Txt_Cyan", (0.35, 1.6, 5.69, 6.0), "INSERT"),
    ("Fusion_Panel_Front", "Fus_Txt_Cyan", (0.35, 1.6, 5.4, 5.69), "2 ITEMS"),
    ("Fusion_Panel_Front", "Fus_Txt_Green", (2.2, 4.0, 5.5, 5.9), "READY!"),
    ("Fusion_Panel_Front", "Fus_Txt_Cyan", (0.8, 3.4, 4.45, 4.9), "FUSION 100%!"),
    ("Fusion_Core", "Fus_Txt_Cyan", (-1, 1, 7.9, 8.4), "CORE"),
    ("Fusion_Output", "Fus_Brown", (0.2, 3.4, 3.2, 3.6), "FINAL PRODUCT"),
]
# Partes do templo que o jogo move ou trata à parte.
GROUPS = {
    "SignTreadmill": r"Upgrade_Sign_R$",
    "SignTemple": r"Upgrade_Sign_L$",
    "CollectButton": r"Cash_Button$",
    "Roof": r"(Roof|Roof_Crest|Pediments|Pediment_Relief|Palmette|Pegasus|Victory_..|Griffin_..)$",
}
# As molduras douradas das placas e do botão estão neste objeto, junto com as do resto do templo: cada uma vai com a sua peça.
TRIMS = r"Gold_Trims$"
SIGN_LIFT = 1.4  # a placa do templo sobe com os pés esticados, para os arbustos não a taparem; TEMPLE_SIGN_LIFT em WorldService
# Do piso para cima. Separadas por lado: no jogo, o lado que tapa a câmera fica transparente (client/World/TempleFade).
SEE_THROUGH = r"^(?!Fallen).*(Column|Wall|Entablature|Curtains|Drapes|Banner|Banners|Main_Sign|Sign_Post|Gold_Trims)(_|$)"
TEMPLE_SKIP = r"(Conveyor|Slot_\d+)$"  # a esteira e os slots são modelos à parte
TEMPLE_BOXES = r"(Column_\w+|Fallen_Column_[1-4]|Sign_Post_[LR]|Wall_\w+|Pedestal_[LR]|Fountain_\w+|Brazier_[LR]|Upgrade_Sign_L)$"

# Peças que se mexem nas esteiras: (grupo, objeto, teste da peça solta, eixo no arquivo da artista).
# O teste recebe o centro, o canto baixo, o canto alto, o número de faces e o material; None pega o objeto inteiro.
# Sem eixo, vale a origem do objeto. O movimento de cada grupo fica em src/shared/Config/TreadmillMotionConfig.luau.
FEATHERS = ("Pearl", "Pearl_Blue", "Pearl_Pink", "Cloud")


def is_needle(x):
    return lambda c, low, high, faces, material: (
        faces == 5 and material == "Gold_Light" and 3.7 < low.y and high.y < 3.81 and abs(c.x - x) < 0.3 and 7.5 < c.z < 8)


def on_side(side):
    return lambda c, *_: c.x * side > 0


def is_gargoyle_wing(side):
    return lambda c, low, high, faces, material: c.x * side > 0.3 and low.y > 4.6 and low.z > 8.2


def is_wing_lava(side):
    return lambda c, low, high, faces, material: c.x * side > 1.2 and low.y > 4.75 and low.z > 8.2


def is_feather(near):
    return lambda c, low, high, faces, material: (
        faces in (9, 14) and material in FEATHERS and low.z > 9.4 and high.z > 9.95 and (c.y < 3.75) == near)


MOVING = [
    ("Handles", r"^Treadmill_Handles$", None, (0, 4.4, 1.9)),
    *((f"Needle{i + 1}", r"^Treadmill2_Console$", is_needle(x), (x, 3.79, z))
      for i, (x, z) in enumerate(((-0.92, 7.67), (0, 7.77), (0.92, 7.67)))),
    ("PegasusRight", r"^Treadmill[23]_Pegasus$", on_side(-1), (-2.55, 1.2, 6.4)),
    ("PegasusLeft", r"^Treadmill[23]_Pegasus$", on_side(1), (2.55, 1.2, 6.4)),
    ("Bolt", r"^Treadmill3_Gods_Top$", lambda c, low, high, faces, material: material == "Bolt_Glow", None),
    ("WingRight", r"^Treadmill4_Gargoyle$", is_gargoyle_wing(-1), (-0.45, 4.9, 9.4)),
    ("WingLeft", r"^Treadmill4_Gargoyle$", is_gargoyle_wing(1), (0.45, 4.9, 9.4)),
    ("WingRight", r"^Treadmill4_Lava$", is_wing_lava(-1), (-0.45, 4.9, 9.4)),
    ("WingLeft", r"^Treadmill4_Lava$", is_wing_lava(1), (0.45, 4.9, 9.4)),
    ("WingRight", r"^Treadmill5_Unicorn$", is_feather(True), (-0.05, 3.45, 9.9)),
    ("WingLeft", r"^Treadmill5_Unicorn$", is_feather(False), (0.05, 4.45, 9.95)),
    ("Unicorn", r"^Treadmill5_Unicorn$", None, (-1.1, 4.05, 6.8)),
    ("FoalRight", r"^Treadmill5_Unicorns_Small$", on_side(-1), (-2.2, 4.2, 6.75)),
    ("FoalLeft", r"^Treadmill5_Unicorns_Small$", on_side(1), (2.2, 4.2, 6.75)),
    ("Rainbow", r"^Treadmill5_Rainbow$", None, None),
    ("Head", r"^Treadmill6_Dragon$", lambda c, low, high, faces, material: low.z > 10.6 and faces < 600, (0.1, 2.6, 11.2)),
    ("Orb", r"^Treadmill6_Orb$", None, None),
    ("Mist", r"^Treadmill6_Clouds$", None, None),
    *((f"Energy{i}", rf"^Treadmill6_Energy_{i}$", None, None) for i in range(1, 5)),
    ("Hand", r"^Treadmill7_Clock_Hand$", None, None),
    ("Pendulum", r"^Treadmill7_Pendulum$", None, None),
    *((f"Gear{i}", rf"^Treadmill7_Gear_{i}$", None, None) for i in range(1, 9)),
    *((f"NovaRing{i}", rf"^Treadmill7_Nova_Ring_{i}$", None, None) for i in (1, 2)),
    *((f"Orbit{i}", rf"^Treadmill7_Orbit_{i}$", None, None) for i in (1, 2, 3)),
]
# Um grupo por chave de forma: as estrelas que piscam e as faíscas. As gotas de lava caem de alturas diferentes: uma peça cada.
MOVING_KEYS = {r"_Sparkles$": "Sparkle", r"^Treadmill4_Sparks$": "Spark", r"^Treadmill4_Drops$": "Drop"}
MOVING_SKIP = r"^Treadmill4_Smoke$"  # vira partículas no jogo

scene = bpy.context.scene
objects = bpy.data.objects
# Blender (frente -Y, cima Z) para Roblox (frente -Z, cima Y).
AXES = Matrix(((-1, 0, 0, 0), (0, 0, 1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))
TURN = Matrix.Rotation(math.pi, 4, "Z")  # o exportador glTF já troca os eixos; falta virar a frente


def reveal(layer):
    layer.exclude = layer.hide_viewport = layer.collection.hide_viewport = False
    for child in layer.children:
        reveal(child)


reveal(bpy.context.view_layer.layer_collection)
for o in objects:
    o.hide_viewport = False
# As chaves de forma na posição inicial: quem as anima é o jogo.
if FILE == "esteiras":
    for o in objects:
        if o.type == "MESH" and o.data.shape_keys:
            o.data.shape_keys.animation_data_clear()
            for key in o.data.shape_keys.key_blocks:
                key.value = 0
scene.frame_set(1)
bpy.context.view_layer.update()
graph = bpy.context.evaluated_depsgraph_get()


def fmt(value):
    text = f"{value:.3f}".rstrip("0").rstrip(".")
    return "0" if text in ("-0", "") else text


def row(values):
    return "{ " + ", ".join(fmt(v) for v in values) + " }"


def shader(material):
    return next(n for n in material.node_tree.nodes if n.type == "BSDF_PRINCIPLED")


def image_of(material, channel="Base Color"):
    link = shader(material).inputs[channel].links
    node = link[0].from_node if link else None
    while node and node.type != "TEX_IMAGE":
        node = next((s.links[0].from_node for s in node.inputs if s.links), None)
    return node and node.image


def kind(material):
    if image_of(material):
        return "Belt" if material.name.startswith("Belt_Tile") else "Image_" + material.name
    node = shader(material)
    alpha = node.inputs["Alpha"].default_value
    if alpha < 1:
        return f"Clear{round(alpha * 100)}"
    return "Glow" if node.inputs["Emission Strength"].default_value >= GLOW else "Solid"


def srgb(value):
    return value * 12.92 if value <= 0.0031308 else 1.055 * value ** (1 / 2.4) - 0.055


# Em alguns materiais que brilham (lava, brasas), a cor comum é preta e a de verdade está só na emissão.
def color_of(material):
    channel = "Emission Color" if kind(material) == "Glow" else "Base Color"
    return shader(material).inputs[channel].default_value[:3]


# A imagem do material já somada à do brilho dela: no jogo só existe uma.
def lit_image(material):
    image, glow = image_of(material), image_of(material, "Emission Color")
    strength = shader(material).inputs["Emission Strength"].default_value
    if not glow or strength <= 0:
        return image
    def linear(source):
        pixels = numpy.array(source.pixels[:]).reshape(source.size[1], source.size[0], 4)[:, :, :3]
        return numpy.where(pixels <= 0.04045, pixels / 12.92, ((pixels + 0.055) / 1.055) ** 2.4)
    base, light = linear(image), linear(glow)
    if base.shape != light.shape:
        rows = numpy.arange(base.shape[0]) * light.shape[0] // base.shape[0]
        columns = numpy.arange(base.shape[1]) * light.shape[1] // base.shape[1]
        light = light[rows][:, columns]
    total = numpy.clip(base + light * strength, 0, 1)
    total = numpy.where(total <= 0.0031308, total * 12.92, 1.055 * total ** (1 / 2.4) - 0.055)
    lit = bpy.data.images.new(material.name + "_lit", image.size[0], image.size[1])
    lit.pixels = numpy.dstack([total, numpy.ones(total.shape[:2])]).astype(numpy.float32).ravel()
    lit.pack()
    return lit


# Lista de cores do modelo; cada uma vira um quadrado da textura.
class Palette:
    def __init__(self, name):
        self.name, self.colors = name, []

    def uv(self, material):
        return self.place(tuple(round(srgb(max(0, c)), 3) for c in color_of(material)))

    def place(self, color):
        if color not in self.colors:
            self.colors.append(color)
        index = self.colors.index(color)
        return ((index % 16 + 0.5) / 16, (index // 16 + 0.5) / 16)

    # Uma cópia da malha com os azuis trocados por roxo claro.
    def purple(self, mesh):
        copy = mesh.copy()
        layer = copy.uv_layers[0]
        for loop in layer.data:
            color = self.colors[int(loop.uv.x * 16) + int(loop.uv.y * 16) * 16]
            hue, saturation, value = colorsys.rgb_to_hsv(*color)
            if saturation > 0.12 and 0.45 < hue < 0.72:
                color = tuple(round(c, 3) for c in colorsys.hsv_to_rgb(0.76, saturation * 0.6, min(1, value * 1.3)))
                loop.uv = self.place(color)
        return copy

    def material(self):
        assert len(self.colors) <= 256
        size = 16 * TILE
        image = bpy.data.images.new(self.name + "_palette", size, size)
        pixels = []
        for y in range(size):
            for x in range(size):
                index = y // TILE * 16 + x // TILE
                pixels += (*(self.colors[index] if index < len(self.colors) else (1, 1, 1)), 1)
        image.pixels = pixels
        image.pack()
        return textured(self.name, image)


def textured(name, image):
    material = bpy.data.materials.new(name + "_game")
    material.use_nodes = True
    texture = material.node_tree.nodes.new("ShaderNodeTexImage")
    texture.image = image
    material.node_tree.links.new(texture.outputs["Color"], shader(material).inputs["Base Color"])
    return material


def world_mesh(source):
    mesh = bpy.data.meshes.new_from_object(source.evaluated_get(graph), depsgraph=graph)
    mesh.transform(source.matrix_world)
    if source.matrix_world.determinant() < 0:
        mesh.flip_normals()
    return mesh


def bounds(mesh):
    points = [AXES @ v.co for v in mesh.vertices]
    return [min(p[i] for p in points) for i in range(3)], [max(p[i] for p in points) for i in range(3)]


def triangles(mesh):
    return sum(len(p.vertices) - 2 for p in mesh.polygons)


# Só as faces escolhidas por `keep(face)`; None se não sobrar nenhuma.
def part_of(mesh, keep):
    data = bmesh.new()
    data.from_mesh(mesh)
    bmesh.ops.delete(data, geom=[f for f in data.faces if not keep(f)], context="FACES")
    if not data.faces:
        data.free()
        return None
    copy = mesh.copy()
    data.to_mesh(copy)
    data.free()
    return copy


def replace_text(mesh, name):
    for owner, material_name, (x0, x1, z0, z1), text in TEXTS:
        if owner != name:
            continue
        slot = mesh.materials.find(material_name)
        old = [
            p for p in mesh.polygons
            if p.material_index == slot and x0 <= p.center.x <= x1 and z0 <= p.center.z <= z1
        ]
        assert old, text
        # A frente do letreiro é a direção com mais área.
        areas = {}
        for p in old:
            key = tuple(round(c, 1) for c in p.normal)
            areas[key] = areas.get(key, 0) + p.area
        front = max((k for k in areas if k[1] < 0), key=areas.get)
        front = next(p.normal.copy() for p in old if tuple(round(c, 1) for c in p.normal) == front)
        right = Vector((1, 0, 0))
        up = front.cross(right).normalized()
        if up.z < 0:
            up = -up
        points = [mesh.vertices[i].co for p in old for i in p.vertices]
        span = [(min(p.dot(a) for p in points), max(p.dot(a) for p in points)) for a in (right, up, front)]
        # A altura da primeira letra: o til e o acento aumentariam a do conjunto.
        first = [p for p in points if p.dot(right) < span[0][0] + 0.12]
        bottom = min(p.dot(up) for p in first)
        height = max(p.dot(up) for p in first) - bottom

        curve = bpy.data.curves.new("Text", "FONT")
        curve.font = bpy.data.fonts.load(FONT, check_existing=True)
        curve.body = text
        curve.resolution_u = 2
        curve.extrude = 0.1
        maker = objects.new("Text", curve)
        scene.collection.objects.link(maker)
        bpy.context.view_layer.update()
        letters = bpy.data.meshes.new_from_object(maker.evaluated_get(bpy.context.evaluated_depsgraph_get()))
        low = [min(v.co[i] for v in letters.vertices) for i in range(3)]
        high = [max(v.co[i] for v in letters.vertices) for i in range(3)]
        cap = high[1] - low[1]
        width = min((high[0] - low[0]) * height / cap, (span[0][1] - span[0][0]) * 1.06)
        middle = (span[0][0] + span[0][1]) / 2
        for v in letters.vertices:
            x = middle + ((v.co.x - low[0]) / (high[0] - low[0]) - 0.5) * width
            y = bottom + (v.co.y - low[1]) / cap * height
            z = span[2][0] + (v.co.z - low[2]) / (high[2] - low[2]) * (span[2][1] - span[2][0])
            v.co = right * x + up * y + front * z
        letters.materials.clear()
        for m in mesh.materials:
            letters.materials.append(m)
        letters.polygons.foreach_set("material_index", [slot] * len(letters.polygons))
        print("TEXT", text, "altura", round(height, 2), "largura", round(width, 2))

        gone = {p.index for p in old}
        data = bmesh.new()
        data.from_mesh(mesh)
        data.faces.ensure_lookup_table()
        bmesh.ops.delete(data, geom=[data.faces[i] for i in gone], context="FACES")
        data.from_mesh(letters)
        data.to_mesh(mesh)
        data.free()


# parts: { grupo: [malhas no lugar] }. Junta cada grupo em malhas de até MAX_TRIANGLES e grava os arquivos.
# `motion`: { grupo: (eixo, percurso) }, nos eixos do Roblox.
def export(name, parts, palette, extra, motion={}):
    base = palette.material()
    exported, pieces = [], []
    for group in sorted(parts):
        meshes = sorted(parts[group], key=lambda m: sum(v.co.y for v in m.vertices) / len(m.vertices))
        bins, total = [[]], 0
        for mesh in meshes:
            if bins[-1] and total + triangles(mesh) > MAX_TRIANGLES:
                bins.append([])
                total = 0
            bins[-1].append(mesh)
            total += triangles(mesh)
        for index, chosen in enumerate(bins):
            data = bmesh.new()
            for mesh in chosen:
                data.from_mesh(mesh)
            joined = bpy.data.meshes.new(group)
            data.to_mesh(joined)
            data.free()
            joined.materials.clear()
            image = lit_image(chosen[0].materials[0]) if group == "Belt" or group.startswith("Image") else None
            joined.materials.append(textured(group, image) if image else base)
            joined.polygons.foreach_set("material_index", [0] * len(joined.polygons))
            low, high = bounds(joined)
            piece = f"{group}_{index + 1}" if len(bins) > 1 else group
            for used in (objects.get(piece), bpy.data.meshes.get(piece)):
                if used:
                    used.name = piece + "_artista"
            joined.name = piece
            holder = objects.new(piece, joined)
            holder.matrix_world = TURN
            scene.collection.objects.link(holder)
            exported.append(holder)
            center, size = [(a + b) / 2 for a, b in zip(low, high)], [max(0.05, b - a) for a, b in zip(low, high)]
            pivot, travel = motion.get(re.sub("^Glow(?=.)", "", group), (None, None))
            moves = f", pivot = {row(pivot)}" if pivot else ""
            moves += f", travel = {row(travel)}" if travel else ""
            pieces.append(f'\t\t{{ name = "{piece}", center = {row(center)}, size = {row(size)}{moves} }},')
            print("PIECE", name, piece, triangles(joined), [round(s, 1) for s in size])

    bpy.context.view_layer.update()
    for o in scene.objects:
        o.select_set(False)
    for o in exported:
        o.select_set(True)
    os.makedirs(f"{ROOT}/build/fada", exist_ok=True)
    bpy.ops.export_scene.gltf(filepath=f"{ROOT}/build/fada/{name}.glb", export_format="GLB", use_selection=True,
                              export_animations=False, export_yup=True, export_apply=False, export_morph=False)
    lines = [
        "--!strict",
        "-- Gerado por tools/exportar_cenario.py a partir do .blend da artista; não edite à mão.",
        "-- Em studs, nos eixos do Roblox, com a frente em -Z e a origem do arquivo da artista.",
        "return {",
        "\tpieces = {",
        *pieces,
        "\t},",
        *extra,
        "}",
        "",
    ]
    os.makedirs(f"{ROOT}/src/server/World/Scenery", exist_ok=True)
    with open(f"{ROOT}/src/server/World/Scenery/{name}.luau", "w", encoding="utf-8", newline="\n") as file:
        file.write("\n".join(lines))
    for o in exported:
        objects.remove(o)


def add(parts, palette, mesh, group=None, glow_too=False):
    kinds = {}
    for index, material in enumerate(mesh.materials):
        kinds.setdefault(kind(material), set()).add(index)
    for name, indices in kinds.items():
        piece = part_of(mesh, lambda f: f.material_index in indices)
        if not piece:
            continue
        if name != "Belt" and not name.startswith("Image"):
            layer = piece.uv_layers.active or piece.uv_layers.new(name="UVMap")
            for polygon in piece.polygons:
                uv = palette.uv(mesh.materials[polygon.material_index])
                for loop in polygon.loop_indices:
                    layer.data[loop].uv = uv
            while len(piece.uv_layers) > 1:
                piece.uv_layers.remove(next(l for l in piece.uv_layers if l != piece.uv_layers.active))
            piece.uv_layers[0].name = "UVMap"
        else:
            used = next(iter(indices))
            for m in list(piece.materials):
                pass
            keep = piece.materials[used]
            piece.materials.clear()
            piece.materials.append(keep)
        if group and name == "Glow" and glow_too:
            name = "Glow" + group
        elif group and name == "Solid":
            name = group
        parts.setdefault(name, []).append(piece)


def meshes_in(collection):
    for o in sorted(collection.objects, key=lambda o: o.name):
        # Escala zero: raios que só aparecem durante a prévia.
        if o.type == "MESH" and o.matrix_world.to_scale().length > 0.01:
            yield o


def box_line(low, high, shrink=0):
    size = [b - a - (shrink if i != 1 else 0) for i, (a, b) in enumerate(zip(low, high))]
    return f"\t\t{{ center = {row([(a + b) / 2 for a, b in zip(low, high)])}, size = {row(size)} }},"


def export_shops():
    for name, collections in SHOPS.items():
        parts, palette = {}, Palette(name)
        for collection in collections:
            for o in meshes_in(bpy.data.collections[collection]):
                if not re.search(SKIP, o.name):
                    mesh = world_mesh(o)
                    replace_text(mesh, o.name)
                    add(parts, palette, mesh)
        export(name, parts, palette, [])


def split_moving(o, mesh):
    """Devolve [(grupo, malha, eixo, percurso)]; o grupo None é o que fica parado."""
    keys = next((group for pattern, group in MOVING_KEYS.items() if re.search(pattern, o.name)), None)
    found = {}
    if keys:
        blocks = o.data.shape_keys.key_blocks[1:]
        for island in islands(mesh):
            used = {i for f in island for i in mesh.polygons[f].vertices}
            def shift(block):
                return sum(((block.data[i].co - block.relative_key.data[i].co) for i in used), Vector()) / len(used)
            def reach(block):
                return max((block.data[i].co - block.relative_key.data[i].co).length for i in used)
            # As chaves seguintes repetem o movimento das anteriores: vale a primeira que mexe na peça.
            index = next(i for i in range(len(blocks)) if reach(blocks[i]) > 1e-4)
            name = f"{keys}{index + 1}"
            if keys == "Drop":
                name += "abcdefgh"[sum(1 for n in found if n.startswith(name))]
            faces, shifts = found.setdefault(name, ([], []))
            faces.extend(island)
            shifts.append(shift(blocks[index]))
        result = []
        for name, (faces, shifts) in found.items():
            chosen = set(faces)
            travel = None if keys == "Sparkle" else AXES @ (sum(shifts, Vector()) / len(shifts))
            result.append((name, part_of(mesh, lambda f: f.index in chosen), None, travel))
        return result

    rules = [rule for rule in MOVING if re.search(rule[1], o.name)]
    if not rules:
        return [(None, mesh, None, None)]
    for island in islands(mesh):
        points = [mesh.vertices[i].co for f in island for i in mesh.polygons[f].vertices]
        low, high = (Vector([pick(p[i] for p in points) for i in range(3)]) for pick in (min, max))
        material = mesh.materials[mesh.polygons[island[0]].material_index].name
        for index, (_, _, test, _) in enumerate(rules):
            if test is None or test((low + high) / 2, low, high, len(island), material):
                break
        else:
            index = None
        found.setdefault(index, []).extend(island)
    result = []
    for index, faces in found.items():
        chosen = set(faces)
        piece = part_of(mesh, lambda f: f.index in chosen)
        if index is None:
            result.append((None, piece, None, None))
        else:
            pivot = rules[index][3] or o.evaluated_get(graph).matrix_world.translation
            result.append((rules[index][0], piece, AXES @ Vector(pivot), None))
    return result


def export_treadmills():
    for collection in bpy.data.collections:
        found = re.match(r"(\d)_Esteira", collection.name)
        if not found or ONLY not in ("", found[1]):
            continue
        name = f"esteira{found[1]}"
        parts, palette, extra, motion = {}, Palette(name), [], {}
        for o in meshes_in(collection):
            mesh = world_mesh(o)
            # O modelo inteiro primeiro: mantém a ordem das cores na paleta, já enviada ao Roblox.
            add({}, palette, mesh)
            if re.search(MOVING_SKIP, o.name):
                print("SMOKE", bounds(mesh))
                continue
            for group, piece, pivot, travel in split_moving(o, mesh):
                add(parts, palette, piece, group, glow_too=True)
                if group:
                    motion[group] = (pivot, travel)
            if o.name.endswith("Belt_Surface"):
                tile = next(p for p in mesh.polygons if kind(mesh.materials[p.material_index]) == "Belt")
                uv = [mesh.uv_layers.active.data[i].uv for i in tile.loop_indices]
                at = [mesh.vertices[i].co for i in tile.vertices]
                studs = []
                for axis, side in ((0, 0), (1, 1)):
                    distance = max(p[side] for p in at) - min(p[side] for p in at)
                    turns = max(p[axis] for p in uv) - min(p[axis] for p in uv)
                    studs.append(distance / turns if turns else 0)
                extra = [f"\tbeltTile = {row(studs)}, -- studs de cada repetição da imagem, na largura e no comprimento"]
        export(name, parts, palette, extra, motion)


def export_temples():
    stages = sorted((c for c in bpy.data.collections if re.match(r"\d_Templo", c.name)), key=lambda c: c.name)
    slot_parts, slot_palette = {}, Palette("slots")
    for collection in stages:
        stage = int(collection.name[0])
        name = f"templo{stage}"
        parts, palette = {}, Palette(name)
        boxes, slots, walls = [], {}, []
        depth = 0
        for o in meshes_in(collection):
            mesh = world_mesh(o)
            if re.search(GROUPS["SignTemple"], o.name):
                lift_sign(mesh)
            low, high = bounds(mesh)
            slot = re.search(r"Slot_(\d+)$", o.name)
            if slot:
                slots[int(slot[1])] = [(a + b) / 2 for a, b in zip(low, high)]
                if int(slot[1]) == 1 or stage == len(stages):
                    export_slot(slot_parts, slot_palette, mesh, stage, int(slot[1]))
            if re.search(TEMPLE_SKIP, o.name):
                continue
            if re.search(TEMPLE_BOXES, o.name):
                boxes.append(box_line(low, high, 0.3))
            if re.search(r"Temple_Foundation$", o.name):
                depth = high[2]
            group = next((g for g, pattern in GROUPS.items() if re.search(pattern, o.name)), None)
            if group or not re.search(SEE_THROUGH, o.name):
                add(parts, palette, mesh, group)
            else:
                walls.append((o.name, mesh))
        for owner, mesh in walls:
            if re.search(TRIMS, owner):
                # O objeto inteiro primeiro: mantém a ordem das cores na paleta, já enviada ao Roblox.
                for piece in split_sides(mesh, depth).values():
                    add({}, palette, piece)
                for group in ("SignTreadmill", "SignTemple", "CollectButton"):
                    piece = part_of(mesh, lambda f: trim_group(f.calc_center_bounds()) == group)
                    if piece:
                        if group == "SignTemple":
                            lift_sign(piece)
                        add(parts, palette, piece, group)
                mesh = part_of(mesh, lambda f: trim_group(f.calc_center_bounds()) is None)
            for side, piece in split_sides(mesh, depth).items():
                add(parts, palette, piece, side)
        extra = [f"\tbackZ = {fmt(depth)}, -- fundo do templo", "\tslots = { -- centro de cada um, no chão do templo"]
        extra += [f"\t\t{row((slots[i][0], 3, slots[i][2]))}," for i in sorted(slots)]
        extra += ["\t},", "\tboxes = { -- colisão", *boxes, "\t},"]
        export(name, parts, palette, extra)
    # Do 13º e do 14º slot, que são os do passe: o 1 do "12" com o 3 e o 4, no tamanho do 2.
    one, two = split_digits(slot_parts["Number12"][0])
    for number, source in ((13, 3), (14, 4)):
        digit = slot_parts[f"Number{source}"][0].copy()
        fit(digit, two)
        slot_parts[f"Number{number}"] = [one.copy(), digit]
    # Os do passe são roxos. São sempre os últimos, então o primeiro deles é o 3.
    for name in [n for n in slot_parts if n not in ("Number1", "Number2")]:
        slot_parts["Pass" + name] = [slot_palette.purple(m) for m in slot_parts[name]]
    export("slots", slot_parts, slot_palette, [])


def lift_sign(mesh):
    for v in mesh.vertices:
        if v.co.z > 0.3:  # as bases dos pés ficam no chão
            v.co.z += SIGN_LIFT


# De qual peça de GROUPS é a moldura dourada nesse ponto; None para as do próprio templo.
def trim_group(point):
    side = abs(point.x)
    if not 5.8 < side < 12.2:
        return None
    if -12.6 < point.y < -11.5 and 1.6 < point.z < 5.4:
        return "SignTreadmill" if point.x > 0 else "SignTemple"
    if point.x < 0 and -21.3 < point.y < -14.7 and 0 < point.z < 0.9:
        return "CollectButton"
    return None


# { lado: malha }. Uma peça pequena, como uma coluna, vai inteira para um lado; as compridas são cortadas.
def split_sides(mesh, depth):
    def side(point):
        if point.y < -5:
            return "WallFront"
        if point.y > depth - 6:
            return "WallBack"
        return "WallRight" if point.x < 0 else "WallLeft"

    low, high = ([pick(v.co[i] for v in mesh.vertices) for i in range(3)] for pick in (min, max))
    if high[0] - low[0] < 4 and high[1] - low[1] < 4:
        return {side((Vector(low) + Vector(high)) / 2): mesh}

    def place(face):
        center = face.calc_center_bounds()
        if center.z < 3.05:
            return "Solid"
        return "Roof" if center.z > 14 else side(center)

    found = {}
    for name in ("Solid", "Roof", "WallFront", "WallBack", "WallLeft", "WallRight"):
        piece = part_of(mesh, lambda f: place(f) == name)
        if piece:
            found[name] = piece
    return found


# Um slot vira a moldura do estágio e, no último estágio, também o número.
def export_slot(parts, palette, mesh, stage, number):
    low, high = bounds(mesh)
    center = Vector((-(low[0] + high[0]) / 2, (low[2] + high[2]) / 2, low[1]))
    mesh.transform(Matrix.Translation(-center))
    light = mesh.materials.find("Slot_Light")
    data = bmesh.new()
    data.from_mesh(mesh)
    digits, seen = set(), set()
    for face in data.faces:
        if face in seen or face.material_index != light:
            continue
        stack, island = [face], []
        seen.add(face)
        while stack:
            current = stack.pop()
            island.append(current)
            for near in (f for v in current.verts for f in v.link_faces if f.material_index == light and f not in seen):
                if near not in seen:
                    seen.add(near)
                    stack.append(near)
        reach = max(math.hypot(v.co.x, v.co.y) for f in island for v in f.verts)
        if reach < 1.6:
            digits.update(f.index for f in island)
    data.free()
    assert digits, number
    if number == 1:
        add({}, palette, mesh)
        frame = {}
        add(frame, palette, part_of(mesh, lambda f: f.index not in digits))
        parts[f"Frame{stage}"] = [m for group in frame.values() for m in group]
    if stage == 6:
        text = {}
        add(text, palette, part_of(mesh, lambda f: f.index in digits))
        parts[f"Number{number}"] = [m for group in text.values() for m in group]


def split_digits(mesh):
    middle = (min(v.co.x for v in mesh.vertices) + max(v.co.x for v in mesh.vertices)) / 2
    # O 1 é bem mais estreito que o 2: procura o vão entre os dois.
    xs = sorted({round(v.co.x, 3) for v in mesh.vertices})
    gap = max(range(len(xs) - 1), key=lambda i: (xs[i + 1] - xs[i]) if abs(xs[i] - middle) < 0.4 else 0)
    cut = (xs[gap] + xs[gap + 1]) / 2
    return (part_of(mesh, lambda f: f.calc_center_median().x < cut),
            part_of(mesh, lambda f: f.calc_center_median().x > cut))


def fit(mesh, target):
    def box(m):
        return [(min(v.co[i] for v in m.vertices), max(v.co[i] for v in m.vertices)) for i in range(2)]

    own, wanted = box(mesh), box(target)
    scale = (wanted[1][1] - wanted[1][0]) / (own[1][1] - own[1][0])
    for v in mesh.vertices:
        for i in range(2):
            v.co[i] = (wanted[i][0] + wanted[i][1]) / 2 + (v.co[i] - (own[i][0] + own[i][1]) / 2) * scale


def save_image(name, pixels):
    height, width = pixels.shape[:2]
    image = bpy.data.images.new(name, width, height)
    image.pixels = numpy.dstack([pixels, numpy.ones((height, width))]).astype(numpy.float32).ravel()
    image.filepath_raw = f"{ROOT}/build/fada/{name}.png"
    image.file_format = "PNG"
    image.save()


# As faces de cada peça solta de uma malha.
def islands(mesh):
    data = bmesh.new()
    data.from_mesh(mesh)
    seen, found = set(), []
    for face in data.faces:
        if face in seen:
            continue
        stack, island = [face], []
        seen.add(face)
        while stack:
            current = stack.pop()
            island.append(current.index)
            for near in (f for e in current.edges for f in e.link_faces):
                if near not in seen:
                    seen.add(near)
                    stack.append(near)
        found.append(island)
    data.free()
    return found


# O molde da zona segura: grama, parede de azulejos e pedras. O tamanho do mapa é o do jogo, não o do arquivo.
def export_map():
    grass = bpy.data.images["Textura_Grama_Flores"]
    pixels = numpy.array(grass.pixels[:]).reshape(grass.size[1], grass.size[0], 4)[:, :, :3]
    rows = numpy.linspace(0, pixels.shape[0] - 1, 1024).round().astype(int)
    columns = numpy.linspace(0, pixels.shape[1] - 1, 1024).round().astype(int)
    save_image("chao_grama", pixels[rows][:, columns])

    # 16 x 8 azulejos copiados da parede do fundo: um número par nas duas direções mantém o xadrez ao repetir.
    wall = world_mesh(bpy.data.objects["Parede_Fundo"])
    tiles = []
    for island in islands(wall):
        points = [wall.vertices[i].co for f in island for i in wall.polygons[f].vertices]
        low, high = (Vector([pick(p[i] for p in points) for i in range(3)]) for pick in (min, max))
        if high.x - low.x < 1 and low.y < 10 - 0.001:  # só o lado de dentro
            tiles.append((low, high, wall.materials[wall.polygons[island[0]].material_index]))
    tiles.sort(key=lambda t: (round(t[0].z, 1), t[0].x))
    per_row = len(tiles) // 8
    size = 64
    grout = [srgb(c) for c in shader(bpy.data.materials["Rejunte"]).inputs["Base Color"].default_value[:3]]
    picture = numpy.zeros((8 * size, 16 * size, 3)) + grout
    for row_index in range(8):
        for column in range(16):
            color = shader(tiles[row_index * per_row + column][2]).inputs["Base Color"].default_value
            square = numpy.zeros((size - 4, size - 4, 3)) + [srgb(c) for c in color[:3]]
            # O chanfro do azulejo: claro em cima e à esquerda, escuro embaixo e à direita.
            square[-3:, :] *= 1.18
            square[:, :3] *= 1.1
            square[:3, :] *= 0.75
            square[:, -3:] *= 0.82
            y, x = row_index * size + 2, column * size + 2
            picture[y:y + size - 4, x:x + size - 4] = square
    save_image("parede_azulejos", numpy.clip(picture, 0, 1))
    print("WALL", len(tiles), "azulejos,", per_row, "por fileira")

    # Pedras próximas viram um grupo só, com a base no chão e no centro.
    stones = world_mesh(bpy.data.objects["Pedras"])
    groups = []
    for island in islands(stones):
        points = [stones.vertices[i].co for f in island for i in stones.polygons[f].vertices]
        center = sum(points, Vector()) / len(points)
        near = [g for g in groups if any((center - c).length < 0.9 for c in g[1])]
        merged = (list(island), [center])
        for g in near:
            merged[0].extend(g[0])
            merged[1].extend(g[1])
            groups.remove(g)
        groups.append(merged)
    parts, palette = {}, Palette("pedras")
    for index, (faces, centers) in enumerate(groups):
        chosen = set(faces)
        mesh = part_of(stones, lambda f: f.index in chosen)
        middle = sum(centers, Vector()) / len(centers)
        mesh.transform(Matrix.Translation((-middle.x, -middle.y, 0)))
        add(parts, palette, mesh, f"Rock{index + 1}")
    export("pedras", parts, palette, [])


{"mapa": export_map, "lojas": export_shops, "templos": export_temples, "esteiras": export_treadmills}[FILE]()
