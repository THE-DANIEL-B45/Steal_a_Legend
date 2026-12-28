"""Emerald aura around the Mythical Chimera. Run after build_mythical_chimera.py; running it again replaces only the aura.
Two soft shells around each animal (lion, goat, serpent). Only their far side is drawn, so the light stays behind the silhouette
and never covers the model. The aura is outside Mythical_Chimera_Model, so the FBX does not include it."""
import bpy, bmesh
from mathutils import Vector as V

SHELLS = (('Aura_Inner', .18, .72, 1.3, '3dffae'), ('Aura_Outer', .46, .50, 1.7, '17d987'))   # name, distance, opacity, softness, colour
LIGHTS = (('Aura_Light_Left', (2.6, .4, 1.5), 16), ('Aura_Light_Right', (-2.6, .4, 1.5), 16), ('Aura_Light_Back', (0, 3.4, 2.6), 16), ('Aura_Light_Floor', (0, .3, .35), 22))

root = bpy.data.objects['Mythical_Chimera_Root']
old = bpy.data.collections.get('Mythical_Chimera_Aura')
if old:
    for o in list(old.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    bpy.data.collections.remove(old)
for blocks in (bpy.data.meshes, bpy.data.materials, bpy.data.lights):
    for b in list(blocks):
        if b.name.startswith('MC_Aura'):
            blocks.remove(b)
col = bpy.data.collections.new('Mythical_Chimera_Aura')
bpy.data.collections['Mythical_Chimera'].children.link(col)


def lin(h):
    c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return [x / 12.92 if x <= .04045 else ((x + .055) / 1.055) ** 2.4 for x in c] + [1]


def material(name, opacity, soft, colour):
    m = bpy.data.materials.new('MC_' + name)
    if not m.node_tree:
        m.use_nodes = True
    n, l = m.node_tree.nodes, m.node_tree.links
    n.clear()
    new = lambda k, x, y: (lambda q: (setattr(q, 'location', (x, y)), q)[1])(n.new(k))
    geo, dot, ab, pw, op, back, light = (new('ShaderNodeNewGeometry', -900, 0), new('ShaderNodeVectorMath', -700, 0), new('ShaderNodeMath', -520, 0),
                                         new('ShaderNodeMath', -360, 0), new('ShaderNodeMath', -200, 0), new('ShaderNodeMath', -40, 0), new('ShaderNodeLightPath', -200, -220))
    dot.operation, ab.operation, pw.operation, op.operation, back.operation = 'DOT_PRODUCT', 'ABSOLUTE', 'POWER', 'MULTIPLY', 'MULTIPLY'
    cam = new('ShaderNodeMath', 120, -80)
    cam.operation = 'MULTIPLY'
    pw.inputs[1].default_value, op.inputs[1].default_value = soft, opacity
    l.new(geo.outputs['Normal'], dot.inputs[0])
    l.new(geo.outputs['Incoming'], dot.inputs[1])
    l.new(dot.outputs['Value'], ab.inputs[0])
    l.new(ab.outputs[0], pw.inputs[0])                       # 0 at the outer border, 1 near the creature
    l.new(pw.outputs[0], op.inputs[0])
    l.new(op.outputs[0], back.inputs[0])
    l.new(geo.outputs['Backfacing'], back.inputs[1])         # far side only
    sep, fade, low = new('ShaderNodeSeparateXYZ', -700, -400), new('ShaderNodeMapRange', -520, -400), new('ShaderNodeMath', 40, -300)
    fade.interpolation_type, low.operation = 'SMOOTHSTEP', 'MULTIPLY'
    fade.inputs['From Min'].default_value, fade.inputs['From Max'].default_value = -.05, 1.0      # dissolves near the floor
    l.new(geo.outputs['Position'], sep.inputs[0])
    l.new(sep.outputs['Z'], fade.inputs['Value'])
    l.new(back.outputs[0], low.inputs[0])
    l.new(fade.outputs[0], low.inputs[1])
    l.new(low.outputs[0], cam.inputs[0])
    l.new(light.outputs['Is Camera Ray'], cam.inputs[1])
    clear, em, mix, out = new('ShaderNodeBsdfTransparent', 120, 160), new('ShaderNodeEmission', 120, 60), new('ShaderNodeMixShader', 320, 60), new('ShaderNodeOutputMaterial', 500, 60)
    em.inputs[0].default_value = lin(colour)
    em.inputs[1].default_value = 1.05
    l.new(cam.outputs[0], mix.inputs[0])
    l.new(clear.outputs[0], mix.inputs[1])
    l.new(em.outputs[0], mix.inputs[2])
    l.new(mix.outputs[0], out.inputs[0])
    if hasattr(m, 'surface_render_method'):
        m.surface_render_method = 'BLENDED'
    m.use_backface_culling = False
    return m


# one mesh per animal: a single shell would tear between the tail and the legs when the snake rises
def animal(o):
    while o:
        if o.name in ('Serpent_Tail_1', 'Goat_Neck'):
            return 'Serpent' if o.name == 'Serpent_Tail_1' else 'Goat'
        o = o.parent
    return 'Lion'


ANIMALS, whole = ('Lion', 'Goat', 'Serpent'), {}
for a in ANIMALS:
    bm = bmesh.new()
    for o in list(bpy.data.collections['Mythical_Chimera_Model'].all_objects):
        if o.type == 'MESH' and not o.name.startswith('Runes_') and animal(o) == a:
            me = o.data.copy()
            me.transform(o.matrix_world)
            bm.from_mesh(me)
            bpy.data.meshes.remove(me)
    whole[a] = bpy.data.meshes.new('MC_Aura_Source_' + a)
    bm.to_mesh(whole[a])
    bm.free()
tris, mats = {}, {s[0]: material(s[0], *s[2:]) for s in SHELLS}
for shell, dist, a in [(s[0], s[1], a) for s in SHELLS for a in ANIMALS]:
    name = shell + '_' + a
    ob = bpy.data.objects.new(name, whole[a].copy())
    col.objects.link(ob)
    for kind, args in (('REMESH', {'mode': 'VOXEL', 'voxel_size': .07}), ('DISPLACE', {'strength': dist, 'mid_level': 0}),
                       ('REMESH', {'mode': 'VOXEL', 'voxel_size': .08}), ('SMOOTH', {'factor': .6, 'iterations': 14}), ('DECIMATE', {'ratio': .22})):
        q = ob.modifiers.new(kind, kind)
        for k, x in args.items():
            setattr(q, k, x)
    bpy.context.view_layer.update()
    me = bpy.data.meshes.new_from_object(ob.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    ob.modifiers.clear()
    ob.data = me
    me.name = 'MC_' + name
    me.materials.clear()
    me.materials.append(mats[shell])
    for p in me.polygons:
        p.use_smooth, p.material_index = True, 0
    ob.parent = root
    ob.visible_shadow = False
    tris[name] = sum(len(p.vertices) - 2 for p in me.polygons)
for b in [b for b in bpy.data.meshes if b.users == 0 and b.name.startswith('MC_Aura')]:
    bpy.data.meshes.remove(b)
for name, at, watts in LIGHTS:                               # green light on the fur and on the floor
    d = bpy.data.lights.new('MC_' + name, 'POINT')
    d.energy, d.color, d.shadow_soft_size = watts, lin('35f2a8')[:3], .8
    ob = bpy.data.objects.new(name, d)
    ob.location = V(at)
    ob.parent = root
    col.objects.link(ob)

# ---- the aura follows the creature: one bone per joint, each copying its piece, and soft weights between them
from mathutils.kdtree import KDTree
JOINTS = ['Lion_Body', 'Lion_Head', 'Goat_Neck', 'Goat_Head'] + ['Serpent_Tail_%d' % i for i in range(1, 14)] + ['Serpent_Head']
groups = {'Anim_Corpo': [], **{j: [] for j in JOINTS}}
for o in list(bpy.data.collections['Mythical_Chimera_Model'].all_objects):
    if o.type == 'MESH':
        owner = o
        while owner.name not in groups:
            owner = owner.parent
        groups[owner.name] += [o.matrix_world @ v.co for v in o.data.vertices]
trees = {}
for j, pts in groups.items():
    trees[j] = KDTree(len(pts))
    for i, p in enumerate(pts):
        trees[j].insert(p, i)
    trees[j].balance()
for a in list(bpy.data.armatures):
    if a.name.startswith('MC_Aura'):
        bpy.data.armatures.remove(a)
arm = bpy.data.armatures.new('MC_Aura_Rig')
rig = bpy.data.objects.new('Aura_Rig', arm)
col.objects.link(rig)
bpy.context.view_layer.objects.active = rig
bpy.ops.object.mode_set(mode='EDIT')
for j in groups:
    b = arm.edit_bones.new(j)
    b.head, b.tail = (0, 0, 0), (0, .2, 0)                    # identity axes, like the pieces
    b.matrix = bpy.data.objects[j].matrix_world.copy()
bpy.ops.object.mode_set(mode='OBJECT')
for j in groups:
    c = rig.pose.bones[j].constraints.new('COPY_TRANSFORMS')
    c.target = bpy.data.objects[j]
rig.hide_render = True
rig.hide_viewport = True
for name, a in [(s[0] + '_' + a, a) for s in SHELLS for a in ANIMALS]:
    ob = bpy.data.objects[name]
    soft = .30 if a == 'Serpent' else .06                     # the snake bends a lot, so its joints blend more
    mine = [j for j in groups if (animal(bpy.data.objects[j]) == a)]
    vg = {j: ob.vertex_groups.new(name=j) for j in mine}
    for v in ob.data.vertices:
        d = {j: t.find(v.co)[2] for j, t in trees.items() if j in vg}
        low = min(d.values())
        w = {j: (soft / (x - low + soft)) ** 3 for j, x in d.items()}
        total = sum(w.values())
        for j, x in w.items():
            if x / total > .01:
                vg[j].add([v.index], x / total, 'REPLACE')
    m = ob.modifiers.new('Aura_Rig', 'ARMATURE')
    m.object = rig
    if a == 'Serpent':                                        # irons out the inside of the curve
        q = ob.modifiers.new('Aura_Smooth', 'SMOOTH')
        q.factor, q.iterations = .5, 14
result = tris
