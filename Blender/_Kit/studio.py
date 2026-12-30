"""Cameras, studio lights and renders shared by the creatures. Set before exec: NAME, TARGET (point the cameras look at),
WIDE (studs shown), and optionally HERO_AZ, HERO_UP, HERO_POSE ({part: degrees round Z}, only while HERO is rendered), WORLD and KEY (light), VIEWS, RES, DEST, SAMPLES, ENGINE, RENDER (False = only make the studio)."""
import bpy, math, os
from mathutils import Vector as V

G = globals()
VIEWS, RES = G.get('VIEWS') or ('HERO', 'FRONT', 'SIDE', 'BACK'), G.get('RES') or 1000
sc = bpy.context.scene
for n in ('Cube', 'Light', 'Camera'):                    # the start-up scene of Blender
    if n in bpy.data.objects and not bpy.data.objects[n].get('keep') and bpy.data.objects[n].users_collection[:1] == (bpy.data.collections.get('Collection'),):
        bpy.data.objects.remove(bpy.data.objects[n], do_unlink=True)
if bpy.data.collections.get('Collection') and not bpy.data.collections['Collection'].all_objects:
    bpy.data.collections.remove(bpy.data.collections['Collection'])
old = bpy.data.collections.get('Studio')
if old:
    for o in list(old.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    bpy.data.collections.remove(old)
for blocks in (bpy.data.cameras, bpy.data.lights):
    for b in list(blocks):
        if b.users == 0:
            blocks.remove(b)
st = bpy.data.collections.new('Studio')
sc.collection.children.link(st)
T, W = V(TARGET), WIDE
AZ = {'HERO': G.get('HERO_AZ', 35), 'FRONT': 0, 'SIDE': G.get('SIDE_AZ', 90), 'BACK': 180}
cams = {}
for n, az in AZ.items():
    a = math.radians(az)
    d = V((math.sin(a), -math.cos(a), G.get('HERO_UP', .20) if n == 'HERO' else 0)).normalized()
    cd = bpy.data.cameras.new('CAM_' + n)
    cam = cams[n] = bpy.data.objects.new('CAM_' + n, cd)
    st.objects.link(cam)
    cam.location = T + d * W * 3
    cam.rotation_euler = (-d).to_track_quat('-Z', 'Y').to_euler()
    cd.clip_end = W * 20
    if n == 'HERO':
        cd.lens = 36 * 3 * G.get('HERO_ZOOM', 1)
    else:
        cd.type, cd.ortho_scale = 'ORTHO', W
rig = bpy.data.objects.new('Light_Rig', None)
st.objects.link(rig)
for n, e, rot, ang in (('Key', G.get('KEY', 2.6), (46, 0, -32), 18), ('Fill', .9, (62, 0, 48), 40), ('Rim', 1.5, (-55, 0, 20), 20)):
    ld = bpy.data.lights.new('Light_' + n, 'SUN')
    ld.energy, ld.angle = e, math.radians(ang)
    ob = bpy.data.objects.new('Light_' + n, ld)
    ob.rotation_euler = [math.radians(x) for x in rot]
    ob.parent = rig
    st.objects.link(ob)
w = bpy.data.worlds.get('Studio_World') or bpy.data.worlds.new('Studio_World')
sc.world = w
if not w.node_tree:
    w.use_nodes = True
bg = next(n for n in w.node_tree.nodes if n.type == 'BACKGROUND')
bg.inputs[0].default_value, bg.inputs[1].default_value = (.88, .90, .94, 1), G.get('WORLD', .62)
sc.view_settings.view_transform, sc.view_settings.look = 'Standard', 'None'
sc.render.film_transparent = True
sc.render.image_settings.file_format, sc.render.image_settings.color_mode = 'PNG', 'RGBA'
sc.render.resolution_x = sc.render.resolution_y = RES
sc.render.resolution_percentage = 100
sc.render.fps = 24
sc.cycles.samples, sc.cycles.use_denoising = G.get('SAMPLES') or 48, True
sc.render.engine = G.get('ENGINE') or 'CYCLES'
sc.camera = cams['HERO']
if G.get('RENDER', True):
    os.makedirs(DEST, exist_ok=True)
    for n in VIEWS:
        sc.camera = cams[n]
        rig.rotation_euler = (0, 0, math.radians(AZ[n]))
        for o, z in (G.get('HERO_POSE') or {}).items():
            bpy.data.objects[o].rotation_euler = (0, 0, math.radians(z) if n == 'HERO' else 0)
        sc.render.filepath = os.path.join(DEST, f'{NAME}_{n}.png')
        bpy.ops.render.render(write_still=True)
    rig.rotation_euler = (0, 0, 0)
    for o in G.get('HERO_POSE') or {}:
        bpy.data.objects[o].rotation_euler = (0, 0, 0)
    sc.camera = cams['HERO']
for area in (a for win in bpy.context.window_manager.windows for a in win.screen.areas if a.type == 'VIEW_3D'):
    area.spaces[0].shading.type = 'MATERIAL'
    area.spaces[0].shading.studio_light = 'studio.exr'       # neutral: the default forest tints dark models green
result = {'rendered': list(VIEWS) if G.get('RENDER', True) else []}
