"""Builds, animates and finishes a creature in the open Blender: exec this file, then make('Hydra', ...)."""
import bpy, os

B = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
CREATURES = {
    'hydra': dict(folder='Hydra', build='build_hydra.py', animate='animate_hydra.py', name='Ancient_Neon_Hydra', idle='1_Hydra_Idle',
                  studio=dict(TARGET=(0, .75, 3.4), WIDE=9.2, HERO_AZ=-38, SIDE_AZ=270, HERO_UP=.16)),
}


def run(path, **k):
    g = dict(k)
    exec(compile(open(os.path.join(B, path), encoding='utf-8').read(), path, 'exec'), g)
    return g


def make(key, dest, animate=True, engine='CYCLES', res=1400, samples=40, render=True):
    """renders the rest pose first, then adds the animations"""
    c = CREATURES[key]
    r = {'model': run(os.path.join(c['folder'], c['build'])).get('result')}
    run(r'_Kit\studio.py', NAME=c['name'], DEST=dest, RES=res, SAMPLES=samples, ENGINE=engine, RENDER=render, **c['studio'])
    g = run(os.path.join(c['folder'], c['animate'])) if animate else {}
    r['animations'] = g.get('result')
    return r, g


def finish(key):
    """static FBX of the model and the .blend, on frame 1 of the idle"""
    c = CREATURES[key]
    out = os.path.join(B, c['folder'], c['name'])
    bpy.ops.object.select_all(action='DESELECT')
    objs = [o for o in bpy.data.collections[c['name']].all_objects]
    for o in objs:
        o.select_set(True)
    bpy.ops.export_scene.fbx(filepath=out + '.fbx', use_selection=True, object_types={'EMPTY', 'MESH'}, bake_anim=False, path_mode='COPY', embed_textures=True)
    bpy.ops.object.select_all(action='DESELECT')
    for blocks in (bpy.data.meshes, bpy.data.materials, bpy.data.images):
        for b in list(blocks):
            if b.users == 0:
                blocks.remove(b)
    bpy.ops.wm.save_as_mainfile(filepath=out + '.blend')
    return {'saved': bpy.data.filepath, 'actions': [(a.name, int(a.frame_end)) for a in bpy.data.actions], 'fbx': os.path.getsize(out + '.fbx')}
