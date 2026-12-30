"""Cameras, studio lights and the four views. Set VIEWS / RES / DEST before exec to change them."""
import bpy, math, os
from mathutils import Vector as V

G = globals()
VIEWS = G.get('VIEWS') or ('HERO', 'FRONT', 'SIDE', 'BACK')
RES = G.get('RES') or 1000
DEST = G.get('DEST') or r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\Harpy_Humanoid\Renders"
os.makedirs(DEST, exist_ok=True)
sc = bpy.context.scene

old = bpy.data.collections.get('HH_Studio')
if old:
    for o in list(old.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    bpy.data.collections.remove(old)
st = bpy.data.collections.new('HH_Studio')
sc.collection.children.link(st)

T = V((0, .06, .75))
AZ = {'HERO': 21, 'FRONT': 0, 'SIDE': 90, 'BACK': 180}
cams = {}
for n, az in AZ.items():
    a = math.radians(az)
    d = V((math.sin(a), -math.cos(a), .10 if n == 'HERO' else 0)).normalized()
    cd = bpy.data.cameras.new('HH_CAM_' + n)
    cam = bpy.data.objects.new('CAM_' + n, cd)
    st.objects.link(cam)
    cam.location = T + d * 5
    cam.rotation_euler = (-d).to_track_quat('-Z', 'Y').to_euler()
    if n == 'HERO':
        cd.lens = 100
    else:
        cd.type = 'ORTHO'
        cd.ortho_scale = 1.7
    cams[n] = cam

rig = bpy.data.objects.new('Light_Rig', None)
st.objects.link(rig)
for n, e, rot, ang in (('Key', 2.5, (46, 0, -30), 18), ('Fill', .8, (62, 0, 48), 40), ('Rim', 1.3, (-55, 0, 20), 20)):
    ld = bpy.data.lights.new('HH_' + n, 'SUN')
    ld.energy = e
    ld.angle = math.radians(ang)
    ob = bpy.data.objects.new('Light_' + n, ld)
    ob.rotation_euler = [math.radians(x) for x in rot]
    ob.parent = rig
    st.objects.link(ob)

gm = bpy.data.meshes.new('HH_Shadow_Floor')
gm.from_pydata([(-3, -3, -.2), (3, -3, -.2), (3, 3, -.2), (-3, 3, -.2)], [], [(0, 1, 2, 3)])
fl = bpy.data.objects.new('Shadow_Floor', gm)
fl.is_shadow_catcher = True
fl.hide_select = True
st.objects.link(fl)

w = bpy.data.worlds.get('HH_World') or bpy.data.worlds.new('HH_World')
sc.world = w
if not w.node_tree:
    w.use_nodes = True
bg = next(n for n in w.node_tree.nodes if n.type == 'BACKGROUND')
bg.inputs[0].default_value = (.90, .88, .92, 1)
bg.inputs[1].default_value = .62

sc.render.engine = 'CYCLES'
try:
    pr = bpy.context.preferences.addons['cycles'].preferences
    if pr.compute_device_type != 'NONE':
        sc.cycles.device = 'GPU'
except Exception:
    pass
sc.cycles.samples = G.get('SAMPLES') or 48
sc.cycles.use_denoising = True
sc.view_settings.view_transform = 'Standard'
sc.view_settings.look = 'None'
sc.render.film_transparent = True
sc.render.image_settings.file_format = 'PNG'
sc.render.image_settings.color_mode = 'RGBA'
sc.render.resolution_x = sc.render.resolution_y = RES
sc.render.resolution_percentage = 100
for n in VIEWS:
    sc.camera = cams[n]
    rig.rotation_euler = (0, 0, math.radians(AZ[n]))
    fl.hide_render = True   # the sheet script draws a soft ground shadow
    sc.render.filepath = os.path.join(DEST, f'Harpy_Humanoid_{n}.png')
    bpy.ops.render.render(write_still=True)
rig.rotation_euler = (0, 0, 0)
sc.camera = cams['HERO']
result = {'rendered': list(VIEWS)}
