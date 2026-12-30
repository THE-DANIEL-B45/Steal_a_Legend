"""Cameras, studio lights and the four views of the Chimera. Set VIEWS / RES / DEST / SAMPLES before exec to change them."""
import bpy, math, os
from mathutils import Vector as V

G = globals()
VIEWS = G.get('VIEWS', ('HERO', 'FRONT', 'SIDE', 'BACK'))      # () only rebuilds the studio
RES = G.get('RES') or 1400
DEST = G.get('DEST') or r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender\Chimera\Renders"
sc = bpy.context.scene
top = bpy.data.collections['Chimera']
for n in ('Cameras', 'Lighting'):
    old = bpy.data.collections.get(n)
    if old:
        for o in list(old.objects):
            bpy.data.objects.remove(o, do_unlink=True)
        bpy.data.collections.remove(old)
for blocks in (bpy.data.cameras, bpy.data.lights, bpy.data.meshes):
    for b in list(blocks):
        if b.users == 0 and b.name.startswith('CH_'):
            blocks.remove(b)
st, li = bpy.data.collections.new('Cameras'), bpy.data.collections.new('Lighting')
top.children.link(st)
top.children.link(li)

SPAN = {'FRONT': 5.7, 'SIDE': 7.9, 'BACK': 5.7}
AZ = {'HERO': 38, 'FRONT': 0, 'SIDE': 90, 'BACK': 180}
MID = {'HERO': V((.25, .35, 2.2)), 'FRONT': V((.25, 0, 2.35)), 'SIDE': V((0, .72, 2.35)), 'BACK': V((.25, 0, 2.35))}
cams = {}
for n, az in AZ.items():
    a = math.radians(az)
    d = V((math.sin(a), -math.cos(a), .17 if n == 'HERO' else 0)).normalized()
    cd = bpy.data.cameras.new('CH_CAM_' + n)
    cam = bpy.data.objects.new('CAM_' + n, cd)
    st.objects.link(cam)
    cam.location = MID[n] + d * 17
    cam.rotation_euler = (-d).to_track_quat('-Z', 'Y').to_euler()
    if n == 'HERO':
        cd.lens = 84
    else:
        cd.type = 'ORTHO'
        cd.ortho_scale = SPAN[n]
    cams[n] = cam

rig = bpy.data.objects.new('Light_Rig', None)
li.objects.link(rig)
for n, e, rot, ang in (('Key', 2.6, (48, 0, -32), 12), ('Fill', .7, (62, 0, 48), 40), ('Rim', 1.1, (-55, 0, 20), 20)):
    ld = bpy.data.lights.new('CH_' + n, 'SUN')
    ld.energy = e
    ld.angle = math.radians(ang)
    ob = bpy.data.objects.new('Light_' + n, ld)
    ob.rotation_euler = [math.radians(x) for x in rot]
    ob.parent = rig
    li.objects.link(ob)

gm = bpy.data.meshes.new('CH_Shadow_Floor')
gm.from_pydata([(-9, -9, 0), (9, -9, 0), (9, 9, 0), (-9, 9, 0)], [], [(0, 1, 2, 3)])
fl = bpy.data.objects.new('Shadow_Floor', gm)
fl.is_shadow_catcher = True
fl.hide_select = True
li.objects.link(fl)

w = bpy.data.worlds.get('CH_World') or bpy.data.worlds.new('CH_World')
sc.world = w
if not w.node_tree:
    w.use_nodes = True
bg = next(n for n in w.node_tree.nodes if n.type == 'BACKGROUND')
bg.inputs[0].default_value = (.84, .87, .93, 1)
bg.inputs[1].default_value = .55

sc.render.engine = 'CYCLES'
sc.cycles.samples = G.get('SAMPLES') or 64
sc.cycles.use_denoising = True
sc.view_settings.view_transform = 'Standard'
sc.view_settings.look = 'None'
sc.render.film_transparent = True
sc.render.image_settings.file_format = 'PNG'
sc.render.image_settings.color_mode = 'RGBA'
sc.render.resolution_x = sc.render.resolution_y = RES
sc.render.resolution_percentage = 100
for n in VIEWS:
    os.makedirs(DEST, exist_ok=True)
    sc.camera = cams[n]
    rig.rotation_euler = (0, 0, math.radians(AZ[n]))
    sc.render.filepath = os.path.join(DEST, 'Chimera_%s.png' % n)
    bpy.ops.render.render(write_still=True)
rig.rotation_euler = (0, 0, math.radians(AZ['HERO']))
sc.camera = cams['HERO']
result = {'rendered': list(VIEWS)}
