# Exporta a fada da artista para o jogo, sem salvar nada no .blend:
#   blender -b --disable-autoexec Blender/Enchanted_Fairy_Pet/Enchanted_Fairy_Pet.blend --python tools/exportar_fada.py -- <raiz do projeto>
# Gera build/fada/Fada.glb (uma malha por pivô) e src/shared/Animations/fada.luau (movimento dos pivôs).
import os
import sys

import bpy
from mathutils import Matrix, Vector

ROOT = sys.argv[-1]
FPS = 60
STEP = 2  # uma amostra a cada 2 quadros
# Pivô no Blender: (nome no jogo, pivô de que depende). Pais antes dos filhos.
PIVOTS = {
    "Anim_Corpo": ("Body", None),
    "Pivo_Cabeca": ("Head", "Body"),
    "Pivo_Braco_PosX": ("ArmLeft", "Body"),
    "Pivo_Braco_NegX": ("ArmRight", "Body"),
    "Pivo_Asa_PosX": ("WingLeft", "Body"),
    "Pivo_Asa_NegX": ("WingRight", "Body"),
}
ACTIONS = {"1_Parada_Giradinha": ("idle", True), "2_Voando": ("move", True), "3_Ataque": ("attack", False)}
# Blender (frente -Y, cima Z) para Roblox (frente -Z, cima Y).
AXES = Matrix(((-1, 0, 0, 0), (0, 0, 1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))
# O exportador glTF já troca os eixos; falta só virar a frente.
TURN = Matrix.Rotation(3.141592653589793, 4, "Z")

scene = bpy.context.scene
objects = bpy.data.objects


def use_action(name):
    action = bpy.data.actions[name]
    slots = {(s.target_id_type, s.name_display): s for s in action.slots}
    owners = [(o.name, o) for o in objects] + [(m.name, m.node_tree) for m in bpy.data.materials if m.node_tree]
    for owner_name, owner in owners:
        slot = slots.get((owner.id_type, owner_name))
        if slot:
            data = owner.animation_data or owner.animation_data_create()
            data.action = action
            data.action_slot = slot
    return int(action.frame_range[1])


def local(name):
    pivot = objects[name]
    parent = PIVOTS[name][1]
    if parent is None:
        return pivot.matrix_world.copy()
    return objects["Anim_Corpo"].matrix_world.inverted() @ pivot.matrix_world


def fmt(value):
    text = f"{value:.4f}".rstrip("0").rstrip(".")
    return "0" if text in ("-0", "") else text


def row(values):
    return "{ " + ", ".join(fmt(v) for v in values) + " }"


lines = []
for action_name, (name, looped) in ACTIONS.items():
    last = use_action(action_name)
    tracks = {game: [] for game, _ in PIVOTS.values()}
    orb, wave = [], []
    for frame in range(1, last + 1, STEP):
        scene.frame_set(frame)
        for pivot, (game, _) in PIVOTS.items():
            at, rotation, scale = (AXES @ local(pivot) @ AXES.inverted()).decompose()
            assert (scale - Vector((1, 1, 1))).length < 1e-3, pivot
            tracks[game].append((*at, rotation.x, rotation.y, rotation.z, rotation.w))
        if name == "attack":
            body = objects["Orbe_Brilho"].matrix_world
            at = AXES @ body.translation
            orb.append((*at, body.to_scale().x))
            wave_matrix = objects["Onda_Choque"].matrix_world
            wave.append((*(AXES @ wave_matrix.translation), wave_matrix.to_scale().x))
    lines.append(f"\t{name} = {{\n\t\tlooped = {str(looped).lower()},\n\t\ttracks = {{")
    for game, samples in tracks.items():
        # Um pivô parado guarda uma amostra só.
        still = all(max(abs(a - b) for a, b in zip(s, samples[0])) < 1e-4 for s in samples)
        lines.append(f"\t\t\t{game} = {{")
        lines += [f"\t\t\t\t{row(s)}," for s in (samples[:1] if still else samples)]
        lines.append("\t\t\t},")
    lines.append("\t\t},")
    for key, samples in (("orb", orb), ("wave", wave)):
        if samples:
            lines.append(f"\t\t{key} = {{ -- x, y, z, escala")
            lines += [f"\t\t\t{row(s)}," for s in samples]
            lines.append("\t\t},")
    lines.append("\t},")

# Pose de repouso: cada pivô no lugar, sem rotação.
rest = {}
for pivot, (game, parent) in PIVOTS.items():
    rest[game] = local(pivot).translation + (rest[parent] if parent else Vector())

graph = bpy.context.evaluated_depsgraph_get()
centers, exported = {}, []
for pivot, (game, _) in PIVOTS.items():
    pieces = []
    for child in objects[pivot].children_recursive:
        owner = child.parent
        while owner.name not in PIVOTS:
            owner = owner.parent
        if child.type != "MESH" or child.hide_render or owner.name != pivot:
            continue
        mesh = bpy.data.meshes.new_from_object(child.evaluated_get(graph), depsgraph=graph)
        mesh.transform(objects[pivot].matrix_world.inverted() @ child.matrix_world)
        piece = objects.new(child.name + "_export", mesh)
        scene.collection.objects.link(piece)
        pieces.append(piece)
    with bpy.context.temp_override(active_object=pieces[0], selected_editable_objects=pieces, selected_objects=pieces):
        bpy.ops.object.join()
    joined = pieces[0]
    # Todos os materiais usam a mesma paleta; com um só, cada pivô vira uma única MeshPart.
    images = {n.image.name for m in joined.data.materials for n in m.node_tree.nodes if n.type == "TEX_IMAGE"}
    assert len(images) == 1, images
    joined.data.polygons.foreach_set("material_index", [0] * len(joined.data.polygons))
    while len(joined.data.materials) > 1:
        joined.data.materials.pop()
    for used in (objects.get(game), bpy.data.meshes.get(game)):
        if used:
            used.name = game + "_artista"
    joined.name = joined.data.name = game
    points = [AXES @ v.co for v in joined.data.vertices]
    low = [min(p[i] for p in points) for i in range(3)]
    high = [max(p[i] for p in points) for i in range(3)]
    centers[game] = ([(a + b) / 2 for a, b in zip(low, high)], [b - a for a, b in zip(low, high)])
    joined.matrix_world = TURN @ Matrix.Translation(rest[game])
    triangles = sum(len(p.vertices) - 2 for p in joined.data.polygons)
    print("PIECE", game, "triangles", triangles, "size", [round(v, 3) for v in centers[game][1]],
          "materials", [m.name for m in joined.data.materials], "uv", [u.name for u in joined.data.uv_layers])
    exported.append(joined)

for o in scene.objects:
    o.select_set(False)
for o in exported:
    o.select_set(True)
os.makedirs(f"{ROOT}/build/fada", exist_ok=True)
bpy.ops.export_scene.gltf(filepath=f"{ROOT}/build/fada/Fada.glb", export_format="GLB", use_selection=True,
                          export_animations=False, export_yup=True, export_apply=False)

header = [
    "--!strict",
    "-- Gerado por tools/exportar_fada.py a partir do .blend da artista; não edite à mão.",
    "-- Unidades do Blender, já nos eixos do Roblox. Cada amostra: x, y, z e quaternion, em relação ao pivô pai.",
    "return {",
    f"\tsampleRate = {FPS // STEP},",
    "\tpieces = { -- centro da malha em relação ao pivô, e tamanho dela",
]
for game, parent in PIVOTS.values():
    center, size = centers[game]
    link = f'parent = "{parent}", ' if parent else ""
    header.append(f"\t\t{game} = {{ {link}center = {row(center)}, size = {row(size)} }},")
header += ["\t},", *lines, "}", ""]
os.makedirs(f"{ROOT}/src/shared/Animations", exist_ok=True)
with open(f"{ROOT}/src/shared/Animations/fada.luau", "w", encoding="utf-8", newline="\n") as file:
    file.write("\n".join(header))
