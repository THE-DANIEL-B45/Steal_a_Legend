# Fotografa o Cervo Celestial da artista, com fundo transparente, para a imagem do passe (tools/desenhar_loja.mjs):
#   blender -b --disable-autoexec Blender/Moonveil_Stag/Moonveil_Stag.blend --python tools/foto_cervo.py -- tools/cervo.png
import os
import sys

import bpy
from mathutils import Vector

scene = bpy.context.scene
for image in bpy.data.images:
    path = bpy.path.abspath("//" + os.path.basename(image.filepath.replace("\\", "/")))
    if image.filepath and os.path.exists(path):
        image.filepath = path
        image.reload()
action = bpy.data.actions["1_Parada"]
slots = {slot.name_display: slot for slot in action.slots}
for owner in bpy.data.objects:
    if owner.name in slots:
        data = owner.animation_data or owner.animation_data_create()
        data.action, data.action_slot = action, slots[owner.name]
    if owner.name.startswith("Falling_Leaf") or owner.name == "Studio_Floor":
        owner.hide_render = True
scene.frame_set(1)

camera = bpy.data.objects.new("Foto", bpy.data.cameras.new("Foto"))
scene.collection.objects.link(camera)
scene.camera = camera
target = Vector((0, -0.75, 2.02))
camera.location = target + Vector((2.6, -8, 0.5))
camera.rotation_euler = (target - camera.location).to_track_quat("-Z", "Y").to_euler()
camera.data.type, camera.data.ortho_scale = "ORTHO", 2.0
scene.render.film_transparent = True
scene.render.resolution_x = scene.render.resolution_y = 640
scene.render.resolution_percentage = 100
scene.view_settings.view_transform = "Standard"
scene.render.image_settings.file_format, scene.render.image_settings.color_mode = "PNG", "RGBA"
scene.render.filepath = os.path.abspath(sys.argv[-1])
bpy.ops.render.render(write_still=True)
