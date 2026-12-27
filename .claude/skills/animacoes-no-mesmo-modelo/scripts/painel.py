# Painel para trocar de animacao no mesmo modelo.
# Fica salvo dentro do .blend. Se a aba sumir, aperte Run Script.
import bpy
import re

TITULO = "Animacoes"


def animacoes():
    """Actions com nome numerado (1_Parada, 2_Voando...), em ordem."""
    achadas = [a for a in bpy.data.actions if re.match(r"\d+_", a.name)]
    return sorted(achadas, key=lambda a: (int(a.name.split("_")[0]), a.name))


def alvos():
    """Tudo que pode ter um slot: (nome usado no slot, dado animado)."""
    for grupo in (bpy.data.objects, bpy.data.lights, bpy.data.cameras, bpy.data.shape_keys):
        for i in grupo:
            yield i.name, i
    for m in bpy.data.materials:
        yield m.name, m
        if m.node_tree:
            yield m.name, m.node_tree


def usar(nome):
    act = bpy.data.actions[nome]
    slots = {(s.target_id_type, s.name_display): s for s in act.slots}
    nomes = {a.name for a in animacoes()}
    for n, i in alvos():
        s = slots.get((i.id_type, n))
        ad = i.animation_data
        if s:
            ad = ad or i.animation_data_create()
            ad.action = act
            ad.action_slot = s
        elif ad and ad.action and ad.action.name in nomes:
            ad.action = None
    sc = bpy.context.scene
    sc.frame_start, sc.frame_end = int(act.frame_start), int(act.frame_end)
    if sc.sequence_editor:
        for x in sc.sequence_editor.strips_all:
            if "animacao" in x:
                x.mute = x["animacao"] != nome
    sc.frame_set(sc.frame_start)


class ANIM_OT_usar(bpy.types.Operator):
    bl_idname = "anim_modelo.usar"
    bl_label = "Usar animacao"
    bl_options = {"REGISTER", "UNDO"}
    nome: bpy.props.StringProperty()

    def execute(self, context):
        usar(self.nome)
        return {"FINISHED"}


class ANIM_PT_painel(bpy.types.Panel):
    bl_label = "Animacoes: " + TITULO
    bl_space_type = "VIEW_3D"
    bl_region_type = "UI"
    bl_category = TITULO

    def draw(self, context):
        fps = context.scene.render.fps / context.scene.render.fps_base
        for a in animacoes():
            seg = (a.frame_end - a.frame_start + 1) / fps
            texto = a.name.split("_", 1)[1].replace("_", " ")
            ativa = any(o.animation_data and o.animation_data.action == a for o in context.scene.objects)
            self.layout.operator("anim_modelo.usar", text=f"{texto} ({seg:.1f} s)", depress=ativa).nome = a.name


def register():
    for c in (ANIM_OT_usar, ANIM_PT_painel):
        antiga = getattr(bpy.types, c.__name__, None)
        if antiga:
            bpy.utils.unregister_class(antiga)
        bpy.utils.register_class(c)


if __name__ != "animacoes_lib":
    register()
