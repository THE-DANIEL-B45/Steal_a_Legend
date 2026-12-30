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
    'ifrit': dict(folder=r'_Region3\Ifrit', build='build_ifrit.py', animate='animate_ifrit.py', name='Ifrit', idle='1_Ifrit_Idle',
                  studio=dict(TARGET=(0, .4, 2.62), WIDE=6.2, WORLD=.6, KEY=2.2, HERO_AZ=-32, HERO_UP=.10, HERO_ZOOM=.92)),
    'baihu': dict(folder=r'_Exclusives\Baihu', build='build_baihu.py', animate='animate_baihu.py', name='Baihu', idle='1_Baihu_Idle',
                  studio=dict(TARGET=(0, .62, 2.6), WIDE=7.4, WORLD=.6, KEY=1.9, HERO_AZ=-38, HERO_UP=.14, HERO_ZOOM=.92)),
    'thunder': dict(folder=r'_Exclusives\ThunderBird', build='build_thunderbird.py', animate='animate_thunderbird.py', name='Thunderbird', idle='1_Thunderbird_Idle',
                    studio=dict(TARGET=(0, .2, 3.35), WIDE=12.6, WORLD=.6, KEY=2.1, HERO_AZ=-34, HERO_UP=.08, HERO_ZOOM=.95)),
    'pirausta': dict(folder=r'_Region3\Pyrausta', build='build_pirausta.py', animate='animate_pirausta.py', name='Pirausta', idle='1_Pirausta_Idle',
                     studio=dict(TARGET=(0, .5, 2.2), WIDE=8.4, HERO_AZ=-30, HERO_UP=.16)),
    'cerberus': dict(folder='Cerberus', build='build_cerberus.py', animate='animate_cerberus.py', name='Cerberus', idle='1_Cerberus_Idle',
                     studio=dict(TARGET=(0, .30, 2.45), WIDE=6.7, WORLD=.55, KEY=3.2, HERO_AZ=46, HERO_UP=.16,
                                 HERO_POSE={'Neck_Right': 46, 'Head_Right': -14, 'Head_Center': 16, 'Neck_Center': 8, 'Neck_Left': -34, 'Head_Left': 34, 'Tail_Base': -50})),
    'fenrir': dict(folder='Fenrir', build='build_fenrir.py', animate='animate_fenrir.py', name='Fenrir', idle='1_Fenrir_Idle',
                   studio=dict(TARGET=(0, 1.0, 5.9), WIDE=16.6, WORLD=.5, KEY=2.5, HERO_AZ=48, HERO_UP=.12, HERO_POSE={'Head': 24})),
    'phoenix': dict(folder=r'_Region3\Fenix', build='build_phoenix.py', animate='animate_phoenix.py', name='Phoenix', idle='1_Phoenix_Idle',
                    studio=dict(TARGET=(0, 3.2, 3.2), WIDE=14.2, WORLD=.55, HERO_AZ=38, HERO_UP=.12)),
    'firedragon': dict(folder=r'_Region3\Fire Dragon', build='build_fire_dragon.py', animate='animate_fire_dragon.py', name='Fire_Dragon', idle='1_Fire_Dragon_Idle',
                       studio=dict(TARGET=(0, 1.9, 2.8), WIDE=13.4, WORLD=.55, HERO_AZ=42, HERO_UP=.14)),
    'khalko': dict(folder=r'_Region3\Khalkotauroi', build='build_khalkotauroi.py', animate='animate_khalkotauroi.py', name='Khalkotauroi', idle='1_Khalkotauroi_Idle',
                   studio=dict(TARGET=(0, 1.75, 2.9), WIDE=14.6, WORLD=.55, HERO_AZ=40, HERO_UP=.14)),
    'abyssal': dict(folder=r'_Region4\Aquatic Dragon', build='build_abyssal_night_dragon.py', animate='animate_abyssal_night_dragon.py', name='Abyssal_Night_Dragon', idle='1_Abyssal_Night_Dragon_Idle',
                    studio=dict(TARGET=(.3, 1.0, 2.8), WIDE=9.4, WORLD=.75, HERO_AZ=36, HERO_UP=.20)),
    'hippocampus': dict(folder=r'_Region4\Hippocampus', build='build_hippocampus.py', animate='animate_hippocampus.py', name='Hippocampus', idle='1_Hippocampus_Idle',
                        studio=dict(TARGET=(0, 1.9, 2.8), WIDE=11.8, WORLD=.6, HERO_AZ=42, HERO_UP=.12)),
    'leviathan': dict(folder=r'_Region4\Leviathan', build='build_abyssal_leviathan.py', animate='animate_abyssal_leviathan.py', name='Abyssal_Leviathan', idle='1_Abyssal_Leviathan_Idle',
                      studio=dict(TARGET=(0, 1.0, 3.7), WIDE=10.6, WORLD=.65, HERO_AZ=42, HERO_UP=.10)),
    'megalodon': dict(folder=r'_Region4\Megalodon', build='build_mystic_megalodon.py', animate='animate_mystic_megalodon.py', name='Mystic_Megalodon', idle='1_Mystic_Megalodon_Idle',
                      studio=dict(TARGET=(0, .75, 2.5), WIDE=10.4, WORLD=.62, HERO_AZ=52, HERO_UP=.10)),
    'mermaid': dict(folder=r'_Region4\Mermaid', build='build_mermaid.py', animate='animate_mermaid.py', name='Mermaid', idle='1_Mermaid_Idle',
                    studio=dict(TARGET=(0, .15, 3.1), WIDE=7.0, WORLD=.55, HERO_AZ=36, HERO_UP=.06)),
    'triton': dict(folder=r'_Region4\Triton', build='build_arcane_merman.py', animate='animate_arcane_merman.py', name='Arcane_Merman', idle='1_Arcane_Merman_Idle',
                   studio=dict(TARGET=(-.2, .2, 3.1), WIDE=7.2, WORLD=.6, HERO_AZ=36, HERO_UP=.06)),
    'ammit': dict(folder=r'_Region6\Ammit', build='build_ammit.py', animate='animate_ammit.py', name='Ammit', idle='1_Ammit_Idle',
                  studio=dict(TARGET=(0, .3, 2.75), WIDE=6.4, WORLD=.6, HERO_AZ=36, HERO_UP=.08)),
    'anubis': dict(folder=r'_Region6\Anubis', build='build_anubis_pet.py', animate='animate_anubis_pet.py', name='Anubis_Pet', idle='1_Anubis_Idle',
                   studio=dict(TARGET=(0, .15, 2.4), WIDE=5.6, WORLD=.6, HERO_AZ=30, HERO_UP=.10)),
    'djinn': dict(folder=r'_Region6\Djinn', build='build_ancient_djinn.py', animate='animate_ancient_djinn.py', name='Ancient_Djinn', idle='1_Ancient_Djinn_Idle',
                  studio=dict(TARGET=(0, .1, 3.8), WIDE=8.4, WORLD=.6, HERO_AZ=28, HERO_UP=.06)),
    'scarab': dict(folder=r'_Region6\Giant Scarab', build='build_giant_scarab.py', animate='animate_giant_scarab.py', name='Giant_Scarab', idle='1_Giant_Scarab_Idle',
                   studio=dict(TARGET=(0, .05, 2.75), WIDE=7.7, WORLD=.6, HERO_AZ=36, HERO_UP=.16)),
    'cat': dict(folder=r'_Region6\Sacred Cat', build='build_sacred_egyptian_cat.py', animate='animate_sacred_egyptian_cat.py', name='Sacred_Egyptian_Cat', idle='1_Sacred_Cat_Idle',
                studio=dict(TARGET=(0, .1, 2.75), WIDE=6.7, WORLD=.6, HERO_AZ=32, HERO_UP=.08)),
    'golem': dict(folder=r'_Region5\Ice Golem', build='build_frost_titan.py', animate='animate_frost_titan.py', name='Frost_Titan', idle='1_FrostTitan_Idle',
                  studio=dict(TARGET=(0, .0, 4.3), WIDE=9.6, WORLD=.6, HERO_AZ=-28, HERO_UP=.06)),
    'raven': dict(folder=r'_Region5\Magic Raven', build='build_runic_raven.py', animate='animate_runic_raven.py', name='Runic_Raven', idle='1_Raven_Idle',
                  studio=dict(TARGET=(0, .9, 3.1), WIDE=8.7, WORLD=.75, HERO_AZ=-24, HERO_UP=.10)),
    'lapner': dict(folder=r'_Region5\Sleipnir', build='build_lapner.py', animate='animate_lapner.py', name='Lapner', idle='1_Lapner_Idle',
                   studio=dict(TARGET=(0, .3, 3.2), WIDE=8.0, WORLD=.8, HERO_AZ=40, HERO_UP=.12)),
    'wyrm': dict(folder=r'_Region5\Ice Dragon', build='build_frost_wyrm.py', animate='animate_frost_wyrm.py', name='Frost_Wyrm', idle='1_FrostWyrm_Idle',
                 studio=dict(TARGET=(0, 1.2, 3.1), WIDE=10.2, WORLD=.7, HERO_AZ=-42, HERO_UP=.10)),
    'valkyrie': dict(folder=r'_Region5\Valkyrie', build='build_valkyrie.py', animate='animate_valkyrie.py', name='Valkyrie', idle='1_Valkyrie_Idle',
                     studio=dict(TARGET=(0, .1, 3.15), WIDE=7.6, WORLD=.8, HERO_AZ=-28, HERO_UP=.08)),
    'kappa': dict(folder=r'_Region7\Kappa', build='build_kappa.py', animate='animate_kappa.py', name='Kappa', idle='1_Kappa_Idle',
                  studio=dict(TARGET=(0, .15, 1.9), WIDE=5.0, WORLD=.8, HERO_AZ=-35, HERO_UP=.08)),
    'kirin': dict(folder=r'_Region7\Kirin', build='build_kirin.py', animate='animate_kirin.py', name='Kirin', idle='1_Kirin_Idle',
                  studio=dict(TARGET=(0, .2, 3.1), WIDE=7.6, WORLD=.8, HERO_AZ=-38, HERO_UP=.08)),
    'orient': dict(folder=r'_Region7\Oriental Dragon', build='build_oriental_dragon.py', animate='animate_oriental_dragon.py', name='Oriental_Dragon', idle='1_OrientalDragon_Idle',
                  studio=dict(TARGET=(0, -.1, 3.6), WIDE=7.8, WORLD=.8, HERO_AZ=-38, HERO_UP=.08)),
    'tanuki': dict(folder=r'_Region7\Tanuki', build='build_tanuki.py', animate='animate_tanuki.py', name='Tanuki', idle='1_PotTanuki_Idle',
                  studio=dict(TARGET=(0, .5, 2.4), WIDE=5.8, WORLD=.8, HERO_AZ=-32, HERO_UP=.10)),
    'tengu': dict(folder=r'_Region7\Tengu', build='build_tengu.py', animate='animate_tengu.py', name='Tengu', idle='1_Tengu_Idle',
                  studio=dict(TARGET=(0, -.1, 2.8), WIDE=6.6, WORLD=.8, HERO_AZ=-32, HERO_UP=.10)),
    'yuki': dict(folder=r'_Region7\Yuki-Onna', build='build_yuki_onna.py', animate='animate_yuki_onna.py', name='Yuki_Onna', idle='1_YukiOnna_Idle',
                 studio=dict(TARGET=(0, .3, 2.6), WIDE=6.4, WORLD=.8, HERO_AZ=-36, HERO_UP=.10)),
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
    with bpy.context.temp_override(window=bpy.context.window_manager.windows[0]):       # there is no window right after opening an empty scene
        bpy.ops.export_scene.fbx(filepath=out + '.fbx', use_selection=True, object_types={'EMPTY', 'MESH'}, bake_anim=False, path_mode='COPY', embed_textures=True)
    bpy.ops.object.select_all(action='DESELECT')
    for blocks in (bpy.data.meshes, bpy.data.materials, bpy.data.images):
        for b in list(blocks):
            if b.users == 0:
                blocks.remove(b)
    bpy.ops.wm.save_as_mainfile(filepath=out + '.blend')
    return {'saved': bpy.data.filepath, 'actions': [(a.name, int(a.frame_end)) for a in bpy.data.actions], 'fbx': os.path.getsize(out + '.fbx')}


def preview(path, res=720, views=('HERO', 'FRONT', 'SIDE', 'BACK')):
    """the four views in one quick image, to look at while building"""
    import numpy as np, tempfile, math
    sc, r = bpy.context.scene, bpy.context.scene.render
    old = r.engine, r.film_transparent, r.resolution_x, r.resolution_y, sc.camera, r.filepath
    r.engine, r.film_transparent, r.resolution_x, r.resolution_y = 'BLENDER_EEVEE', False, res, res
    az, out = {'HERO': 0, 'FRONT': 0, 'SIDE': 90, 'BACK': 180}, []
    for v in views:
        sc.camera = bpy.data.objects['CAM_' + v]
        bpy.data.objects['Light_Rig'].rotation_euler = (0, 0, math.radians(az[v]))
        r.filepath = os.path.join(tempfile.gettempdir(), 'pv_%s.png' % v)
        bpy.ops.render.render(write_still=True)
        i = bpy.data.images.load(r.filepath)
        a = np.empty(res * res * 4, np.float32)
        i.pixels.foreach_get(a)
        bpy.data.images.remove(i)
        out.append(a.reshape(res, res, 4))
    rows = [np.concatenate(out[k:k + 2], 1) for k in range(0, len(out), 2)][::-1]
    a = np.concatenate(rows, 0)
    i = bpy.data.images.new('pv', a.shape[1], a.shape[0])
    i.pixels.foreach_set(a.ravel())
    i.filepath_raw, i.file_format = path, 'PNG'
    i.save()
    bpy.data.images.remove(i)
    bpy.data.objects['Light_Rig'].rotation_euler = (0, 0, 0)
    r.engine, r.film_transparent, r.resolution_x, r.resolution_y, sc.camera, r.filepath = old


def look(key, path, animate=False):
    """quick build: model, studio without renders and the preview image"""
    if set(others()) - {CREATURES[key]['name']} or 'Cube' in bpy.data.objects:
        bpy.ops.wm.read_homefile(use_empty=True)
    r, g = make(key, os.path.dirname(path), animate, render=False)
    if path:
        preview(path)
    return r, g