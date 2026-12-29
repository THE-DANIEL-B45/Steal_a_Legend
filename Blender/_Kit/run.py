"""Builds, animates and finishes a creature in the open Blender: exec this file, then make('Hydra', ...)."""
import bpy, os

B = r"C:\Users\ray83\Downloads\robloxgame\Steal_a_Legend\Blender"
CREATURES = {
    'hydra': dict(folder='Hydra', build='build_hydra.py', animate='animate_hydra.py', name='Ancient_Neon_Hydra', idle='1_Hydra_Idle',
                  studio=dict(TARGET=(0, .75, 3.4), WIDE=9.2, HERO_AZ=-38, SIDE_AZ=270, HERO_UP=.16)),
    'medusa': dict(folder='Medusa', build='build_medusa.py', animate='animate_medusa.py', name='The_Serpent_Queen_Medusa', idle='1_Medusa_Idle',
                   studio=dict(TARGET=(.0, .35, 3.25), WIDE=7.2, HERO_AZ=-32, HERO_UP=.10)),
    'lava': dict(folder=r'_Region3\Lava Elemental', build='build_lava.py', animate='animate_lava.py', name='Lava_Elemental', idle='1_LavaElemental_Idle',
                 studio=dict(TARGET=(0, .1, 3.1), WIDE=8.2, HERO_AZ=-30, HERO_UP=.12)),
    'pirausta': dict(folder=r'_Region3\Pyrausta', build='build_pirausta.py', animate='animate_pirausta.py', name='Pirausta', idle='1_Pirausta_Idle',
                     studio=dict(TARGET=(0, .5, 2.2), WIDE=8.4, HERO_AZ=-30, HERO_UP=.16)),
    'cerberus': dict(folder='Cerberus', build='build_cerberus.py', animate='animate_cerberus.py', name='Cerberus', idle='1_Cerberus_Idle',
                     studio=dict(TARGET=(0, .30, 2.45), WIDE=6.7, WORLD=.55, KEY=3.2, HERO_AZ=46, HERO_UP=.16,
                                 HERO_POSE={'Neck_Right': 46, 'Head_Right': -14, 'Head_Center': 16, 'Neck_Center': 8, 'Neck_Left': -34, 'Head_Left': 34, 'Tail_Base': -50})),
    'fenrir': dict(folder='Fenrir', build='build_fenrir.py', animate='animate_fenrir.py', name='Fenrir', idle='1_Fenrir_Idle',
                   studio=dict(TARGET=(0, 1.0, 5.9), WIDE=16.6, WORLD=.5, KEY=2.5, HERO_AZ=48, HERO_UP=.12, HERO_POSE={'Head': 24})),
}


def run(path, **k):
    g = dict(k)
    exec(compile(open(os.path.join(B, path), encoding='utf-8').read(), path, 'exec'), g)
    return g


def others():
    """collections of other creatures in the open file. Start each creature in an empty scene: bpy.ops.wm.read_homefile(use_empty=True)"""
    return [c.name for c in bpy.context.scene.collection.children if c.name in {x['name'] for x in CREATURES.values()}]


def make(key, dest, animate=True, engine='CYCLES', res=1400, samples=40, render=True):
    """renders the rest pose first, then adds the animations"""
    c = CREATURES[key]
    assert not set(others()) - {c['name']}, 'another creature is open: start from an empty scene'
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
