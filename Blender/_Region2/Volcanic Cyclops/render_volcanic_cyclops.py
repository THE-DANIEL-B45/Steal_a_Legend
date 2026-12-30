"""blender -b --factory-startup -P render_volcanic_cyclops.py -- <folder> <resolution> <samples> [save] [clear] [views=HERO,FRONT,SIDE,BACK]
Builds the model in an empty scene, makes the four cameras and the studio, and renders the views into the folder.
save: writes Volcanic_Cyclops.blend beside this script. clear: also renders with a transparent background, for the sheet."""
import bpy, sys, os, math
from mathutils import Vector as V
HERE = os.path.dirname(os.path.abspath(__file__))
A = sys.argv[sys.argv.index('--') + 1:]
DEST, RES, SAMPLES = A[0], int(A[1]), int(A[2])
VIEWS = next((a[6:].split(',') for a in A if a.startswith('views=')), ['HERO', 'FRONT', 'SIDE', 'BACK'])
bpy.ops.wm.read_homefile(use_empty=True)
g = {}
exec(compile(open(os.path.join(HERE, 'build_volcanic_cyclops.py'), encoding='utf-8').read(), 'build', 'exec'), g)
print('BUILD', g['result'])
sc = bpy.context.scene
cams, lights = bpy.data.collections['Cameras'], bpy.data.collections['Lighting']
T, W = V((0, -.12, 2.44)), 5.7
AZ = {'HERO': 40, 'FRONT': 0, 'SIDE': 90, 'BACK': 180}
for n, az in AZ.items():
    a = math.radians(az)
    d = V((math.sin(a), -math.cos(a), .13 if n == 'HERO' else 0)).normalized()
    cd = bpy.data.cameras.new('CAM_' + n)
    cam = bpy.data.objects.new('CAM_' + n, cd)
    cams.objects.link(cam)
    t = T if n != 'SIDE' else V((0, -.30, 2.44))
    cam.location = t + d * 17
    cam.rotation_euler = (-d).to_track_quat('-Z', 'Y').to_euler()
    cd.clip_end = 200
    if n == 'HERO':
        cd.lens = 100
    else:
        cd.type, cd.ortho_scale = 'ORTHO', W
rig = bpy.data.objects.new('Light_Rig', None)
lights.objects.link(rig)
for n, e, rot, ang in (('Key', 2.3, (48, 0, -36), 14), ('Fill', .5, (64, 0, 50), 45), ('Rim', 1.0, (-58, 0, 24), 25)):
    ld = bpy.data.lights.new('Light_' + n, 'SUN')
    ld.energy, ld.angle = e, math.radians(ang)
    ob = bpy.data.objects.new('Light_' + n, ld)
    ob.rotation_euler = [math.radians(x) for x in rot]
    ob.parent = rig
    lights.objects.link(ob)
me = bpy.data.meshes.new('Studio_Floor')
me.from_pydata([(math.cos(k * math.pi / 32) * 60, math.sin(k * math.pi / 32) * 60, 0) for k in range(64)], [], [list(range(64))])
m = bpy.data.materials.new('Studio_Gray')
if not m.node_tree:
    m.use_nodes = True
b = next(x for x in m.node_tree.nodes if x.type == 'BSDF_PRINCIPLED')
b.inputs['Base Color'].default_value, b.inputs['Roughness'].default_value, b.inputs['Specular IOR Level'].default_value = (.50, .50, .51, 1), .95, .1
nt = m.node_tree                                              # the floor fades into the background, so there is no horizon
co, le, mr, tr, mx = [nt.nodes.new('ShaderNode' + k) for k in ('TexCoord', 'VectorMath', 'MapRange', 'BsdfTransparent', 'MixShader')]
le.operation = 'LENGTH'
nt.links.new(co.outputs['Object'], le.inputs[0])
nt.links.new(le.outputs['Value'], mr.inputs['Value'])
mr.interpolation_type = 'SMOOTHSTEP'
mr.inputs['From Min'].default_value, mr.inputs['From Max'].default_value = 2.5, 11
nt.links.new(mr.outputs[0], mx.inputs[0])
nt.links.new(b.outputs[0], mx.inputs[1])
nt.links.new(tr.outputs[0], mx.inputs[2])
nt.links.new(mx.outputs[0], next(x for x in nt.nodes if x.type == 'OUTPUT_MATERIAL').inputs['Surface'])
me.materials.append(m)
floor = bpy.data.objects.new('Studio_Floor', me)
lights.objects.link(floor)
w = bpy.data.worlds.new('Studio_World')
sc.world = w
if not w.node_tree:
    w.use_nodes = True
bg = next(n for n in w.node_tree.nodes if n.type == 'BACKGROUND')
bg.inputs[0].default_value, bg.inputs[1].default_value = (.76, .76, .77, 1), .84
sc.view_settings.view_transform, sc.view_settings.look = 'Standard', 'None'
sc.render.engine = 'CYCLES'
sc.cycles.samples, sc.cycles.use_denoising = SAMPLES, True
sc.render.resolution_x = sc.render.resolution_y = RES
sc.render.image_settings.file_format, sc.render.image_settings.color_mode = 'PNG', 'RGBA'
os.makedirs(DEST, exist_ok=True)


def shoot(folder):
    for n in (v for v in VIEWS if v in AZ):
        az = AZ[n]
        sc.camera = bpy.data.objects['CAM_' + n]
        rig.rotation_euler = (0, 0, math.radians(az))        # the light follows the camera: front, high, from the left
        sc.render.filepath = os.path.join(folder, 'Volcanic_Cyclops_%s.png' % n)
        bpy.ops.render.render(write_still=True)
    rig.rotation_euler = (0, 0, 0)
    sc.camera = bpy.data.objects['CAM_HERO']


shoot(DEST)
if 'clear' in A:
    sc.render.film_transparent, floor.hide_render = True, True
    shoot(os.path.join(DEST, 'clear'))
    sc.render.film_transparent, floor.hide_render = False, False
if 'save' in A:
    for blocks in (bpy.data.meshes, bpy.data.materials, bpy.data.images):
        for b in list(blocks):
            if b.users == 0:
                blocks.remove(b)
    sc.render.filepath = '//'
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE, 'Volcanic_Cyclops.blend'))
    print('SAVED', bpy.data.filepath, os.path.getsize(bpy.data.filepath))
