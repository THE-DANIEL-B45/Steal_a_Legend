# Fotografa o Thunderbird da artista em voo, com fundo transparente, para a imagem do Pacote Inicial (tools/desenhar_loja.mjs):
#   blender -b --disable-autoexec Blender/_Exclusives/ThunderBird/Thunderbird.blend --python tools/foto_thunderbird.py -- tools/thunderbird.png
import os
import sys

import bpy
from mathutils import Vector

scene = bpy.context.scene
print("ACTIONS", [a.name for a in bpy.data.actions])
action = next(a for a in bpy.data.actions if "fly" in a.name.lower() or "voo" in a.name.lower() or "voa" in a.name.lower())
slots = {slot.name_display: slot for slot in action.slots}
for owner in bpy.data.objects:
    if owner.name in slots:
        data = owner.animation_data or owner.animation_data_create()
        data.action, data.action_slot = action, slots[owner.name]
scene.frame_set(int(sys.argv[-2]) if sys.argv[-2].isdigit() else 1)
bpy.context.view_layer.update()

points = []
for thing in bpy.data.objects:
    if thing.type != "MESH":
        continue
    name = thing.name.lower()
    # O chão do estúdio e os raios dos ataques ficam fora.
    if any(word in name for word in ("floor", "ground", "studio", "backdrop", "bolt", "fx", "spark")) or max(thing.dimensions) > 30:
        thing.hide_render = True
    elif not thing.hide_render and max(abs(value) for value in thing.matrix_world.to_scale()) > 0.05:
        points += [thing.matrix_world @ Vector(corner) for corner in thing.bound_box]

camera = bpy.data.objects.new("Foto", bpy.data.cameras.new("Foto"))
scene.collection.objects.link(camera)
scene.camera = camera
low = Vector([min(p[i] for p in points) for i in range(3)])
high = Vector([max(p[i] for p in points) for i in range(3)])
target = (low + high) / 2
camera.location = target + Vector((9, -26, 7))
camera.rotation_euler = (target - camera.location).to_track_quat("-Z", "Y").to_euler()
bpy.context.view_layer.update()
inverse = camera.matrix_world.inverted()
seen = [inverse @ p for p in points]
width = max(p.x for p in seen) - min(p.x for p in seen)
height = max(p.y for p in seen) - min(p.y for p in seen)
camera.data.type, camera.data.ortho_scale = "ORTHO", max(width, height) * 0.96
scene.render.film_transparent = True
scene.render.resolution_x = scene.render.resolution_y = 640
scene.render.resolution_percentage = 100
scene.view_settings.view_transform = "Standard"
scene.render.image_settings.file_format, scene.render.image_settings.color_mode = "PNG", "RGBA"
scene.render.filepath = os.path.abspath(sys.argv[-1])
bpy.ops.render.render(write_still=True)
