# Ferramentas para guardar varias animacoes no mesmo modelo do Blender.
# Uso: defina P com a pasta scripts e rode exec(open(P + "/animacoes.py").read()).
# Feito e testado no Blender 5.2 (Actions com slots).
import bpy
import os

_painel = open(os.path.join(P, "painel.py"), encoding="utf-8").read()
_lib = {"__name__": "animacoes_lib"}
exec(_painel, _lib)
animacoes, alvos, usar = _lib["animacoes"], _lib["alvos"], _lib["usar"]


def _bags(act):
    for l in act.layers:
        for st in l.strips:
            for cb in st.channelbags:
                yield cb


def _chave(slot):
    return slot.target_id_type, slot.name_display


def _criar(nome, ini, fim):
    if nome in bpy.data.actions:
        raise ValueError(f"Ja existe uma animacao chamada {nome}")
    if not nome.split("_")[0].isdigit() or "_" not in nome:
        raise ValueError("Use um nome numerado, como 2_Voando")
    act = bpy.data.actions.new(nome)
    act.layers.new("Camada").strips.new(type="KEYFRAME")
    act.use_fake_user = True
    act.use_frame_range = True
    act.frame_start, act.frame_end = ini, fim
    return act


def _bag(act, tipo, nome):
    """Channelbag da peca nessa Action, criando o slot se faltar."""
    slot = next((s for s in act.slots if _chave(s) == (tipo, nome)), None)
    slot = slot or act.slots.new(tipo, nome)
    return act.layers[0].strips[0].channelbag(slot, ensure=True)


def _por(fc, quadro, valor, interp="BEZIER"):
    k = fc.keyframe_points.insert(quadro, valor)
    k.interpolation = interp
    k.handle_left_type = k.handle_right_type = "AUTO_CLAMPED"


def _soltas():
    """Pecas animadas por uma Action que nao e uma animacao numerada."""
    nossas = {a.name for a in animacoes()}
    for n, i in alvos():
        ad = i.animation_data
        if ad and ad.action and ad.action.name not in nossas:
            yield n, i


def canais(peca):
    """FCurves da peca na animacao ativa, para inserir chaves."""
    ad = peca.animation_data
    return ad.action.layers[0].strips[0].channelbag(ad.action_slot, ensure=True).fcurves


def listar():
    fps = bpy.context.scene.render.fps / bpy.context.scene.render.fps_base
    ativas = {i.animation_data.action.name for _, i in alvos() if i.animation_data and i.animation_data.action}
    seq = bpy.context.scene.sequence_editor
    return {
        "arquivo": bpy.data.filepath,
        "nao_salvo": bpy.data.is_dirty,
        "fps": fps,
        "animacoes": [{"nome": a.name, "quadros": [a.frame_start, a.frame_end],
                       "segundos": round((a.frame_end - a.frame_start + 1) / fps, 2),
                       "pecas": len(a.slots), "ativa": a.name in ativas} for a in animacoes()],
        "actions_soltas": {n: i.animation_data.action.name for n, i in _soltas()},
        "com_nla": [n for n, i in alvos() if i.animation_data and len(i.animation_data.nla_tracks)],
        "sons": [(x.name, x.get("animacao")) for x in seq.strips_all if x.type == "SOUND"] if seq else [],
    }


def juntar(nome, ini, fim):
    """Une as Actions soltas em uma so, com um slot por peca, sem mudar o movimento."""
    pecas = list(_soltas())
    if not pecas:
        raise ValueError("Nao ha Actions soltas para juntar")
    if any(len(i.animation_data.nla_tracks) for _, i in pecas):
        raise ValueError("Ha faixas NLA: resolva com a pessoa antes de juntar")
    act = _criar(nome, ini, fim)
    antigas, erro = set(), 0.0
    for n, i in pecas:
        ad = i.animation_data
        antigas.add(ad.action)
        origem = [cb for cb in _bags(ad.action) if cb.slot == ad.action_slot]
        destino = _bag(act, i.id_type, n)
        for cb in origem:
            for f in cb.fcurves:
                novo = destino.fcurves.new_from_fcurve(f)
                erro = max([erro] + [abs(f.evaluate(q / 2) - novo.evaluate(q / 2)) for q in range(ini * 2, fim * 2 + 1)])
    if erro > 1e-5:
        bpy.data.actions.remove(act)
        raise RuntimeError(f"A copia ficou diferente ({erro}); nada foi alterado")
    usar(nome)
    # So apaga as que ninguem mais usa; as outras podem servir a outro objeto.
    apagadas = [a.name for a in antigas if a.users - int(a.use_fake_user) == 0]
    for n in apagadas:
        bpy.data.actions.remove(bpy.data.actions[n])
    return {"animacao": nome, "pecas": len(pecas), "diferenca": erro, "removidas": apagadas}


def recortar(origem, nome, ini, fim):
    """Nova animacao com um trecho de outra. Grava uma chave por quadro."""
    fonte = bpy.data.actions[origem]
    act = _criar(nome, 1, fim - ini + 1)
    for cb in _bags(fonte):
        destino = _bag(act, *_chave(cb.slot))
        for f in cb.fcurves:
            novo = destino.fcurves.new(f.data_path, index=f.array_index)
            for q in range(ini, fim + 1):
                _por(novo, q - ini + 1, f.evaluate(q), "LINEAR")
            novo.update()
    return {"animacao": nome, "quadros": fim - ini + 1}


def _todos_canais():
    """(tipo, peca, caminho, indice) -> valor neutro, do quadro 1 da primeira que tem."""
    todos = {}
    for a in animacoes():
        for cb in _bags(a):
            for f in cb.fcurves:
                todos.setdefault((*_chave(cb.slot), f.data_path, f.array_index), f.evaluate(a.frame_start))
    return todos


def completar():
    """Da a cada animacao os canais que so as outras tem, com o valor neutro."""
    todos, feitos = _todos_canais(), {}
    for a in animacoes():
        for (tipo, n, caminho, idx), valor in todos.items():
            fcs = _bag(a, tipo, n).fcurves
            if fcs.find(caminho, index=idx) is None:
                f = fcs.new(caminho, index=idx)
                _por(f, a.frame_start, valor)
                _por(f, a.frame_end, valor)
                f.update()
                feitos.setdefault(a.name, []).append(f"{n}.{caminho}[{idx}] = {valor:.4g}")
    return feitos


def repouso(peca, *caminhos):
    """Grava o valor atual da peca nas animacoes que ainda nao tem esses canais.

    Use com a peca em repouso, ANTES de anima-la, para as animacoes antigas nao
    herdarem a pose da nova."""
    nome = next(n for n, i in alvos() if i == peca)
    for a in animacoes():
        fcs = _bag(a, peca.id_type, nome).fcurves
        for caminho in caminhos:
            v = peca.path_resolve(caminho)
            for idx, valor in enumerate(v if hasattr(v, "__len__") else [v]):
                if fcs.find(caminho, index=idx) is None:
                    f = fcs.new(caminho, index=idx)
                    _por(f, a.frame_start, valor)
                    _por(f, a.frame_end, valor)
                    f.update()


def nova(nome, fim):
    """Animacao nova, com todas as pecas na pose neutra, ja ativa."""
    _criar(nome, 1, fim)
    completar()
    usar(nome)
    return {"animacao": nome, "pecas": len(bpy.data.actions[nome].slots)}


def som_da(nome, som):
    bpy.data.actions[nome]
    bpy.context.scene.sequence_editor.strips_all[som]["animacao"] = nome


def conferir():
    problemas = []
    todos = _todos_canais()
    existentes = {(i.id_type, n): i for n, i in alvos()}
    modos = {}
    for a in animacoes():
        if not a.use_fake_user:
            problemas.append(f"{a.name}: sem fake user, pode sumir ao salvar")
        if not a.use_frame_range:
            problemas.append(f"{a.name}: sem intervalo proprio")
        tem = set()
        for cb in _bags(a):
            tipo, n = _chave(cb.slot)
            peca = existentes.get((tipo, n))
            if peca is None:
                problemas.append(f"{a.name}: a peca {n} nao existe mais (renomeada?)")
            for f in cb.fcurves:
                tem.add((tipo, n, f.data_path, f.array_index))
                if f.data_path in ("rotation_euler", "rotation_quaternion"):
                    modos.setdefault(n, set()).add(f.data_path)
                    if tipo == "OBJECT" and peca and (peca.rotation_mode == "QUATERNION") != (f.data_path == "rotation_quaternion"):
                        problemas.append(f"{a.name}: {n} usa {f.data_path}, mas o objeto esta em {peca.rotation_mode}")
        faltam = sorted({k[1] for k in todos if k not in tem})
        if faltam:
            problemas.append(f"{a.name}: faltam canais de {', '.join(faltam)} (rode completar)")
    problemas += [f"{n}: mistura Euler e quaternion" for n, m in modos.items() if len(m) > 1]
    problemas += [f"{n}: ainda usa a Action solta {i.animation_data.action.name}" for n, i in _soltas()]
    return sorted(set(problemas))


# --- pivos ---

def pivo(nome, lugar, pai):
    """Empty novo, preso ao pai, em um lugar do mundo. Use com o modelo em repouso."""
    from mathutils import Vector
    e = bpy.data.objects.new(nome, None)
    e.empty_display_size = .15
    pai.users_collection[0].objects.link(e)
    e.parent = pai
    e.matrix_parent_inverse = pai.matrix_world.inverted()
    e.location = Vector(lugar)
    bpy.context.view_layer.update()
    return e


def prender(peca, novo_pai):
    """Troca o pai sem mover a peca nem estragar as chaves que ela ja tem."""
    from mathutils import Matrix
    velho = peca.parent.matrix_world if peca.parent else Matrix()
    m = novo_pai.matrix_world.inverted() @ velho @ peca.matrix_parent_inverse
    peca.parent = novo_pai
    peca.matrix_parent_inverse = m
    bpy.context.view_layer.update()


def pata(quadril, joelho, tornozelo, alvo, corpo=(0, 0, 0), origem=(0, 0), dobra=-1, casco=0):
    """Angulos X (coxa, joelho, casco) que levam o tornozelo ate o alvo.

    Pontos em (y, z) do mundo, na pose de repouso. corpo = (dy, dz, giro) do pivo do
    corpo, que em repouso fica em origem. dobra: -1 joelho para -Y, +1 para +Y.
    casco = giro do casco em relacao ao chao. Esticada demais, a pata nao alcanca o alvo."""
    from math import sin, cos, pi, atan2, acos, dist
    ang = lambda a, b: atan2(b[1] - a[1], b[0] - a[0])
    volta = lambda a: (a + pi) % (2 * pi) - pi
    dy, dz, g = corpo
    a0, b0 = quadril[0] - origem[0], quadril[1] - origem[1]
    q = (origem[0] + dy + a0 * cos(g) - b0 * sin(g), origem[1] + dz + a0 * sin(g) + b0 * cos(g))
    l1, l2 = dist(quadril, joelho), dist(joelho, tornozelo)
    d = min(dist(q, alvo), (l1 + l2) * .9999)
    a = ang(q, alvo)
    b = acos(max(-1, min(1, (l1 * l1 + d * d - l2 * l2) / (2 * l1 * d))))
    k = max([(q[0] + l1 * cos(a + s * b), q[1] + l1 * sin(a + s * b)) for s in (1, -1)], key=lambda c: dobra * c[0])
    coxa = volta(ang(q, k) - ang(quadril, joelho))
    canela = volta(ang(k, alvo) - ang(joelho, tornozelo))
    return coxa - g, canela - coxa, casco - canela


def chaves(peca, caminho, indice, valores):
    """Grava uma lista de valores, um por quadro a partir do 1, na animacao ativa."""
    fcs = canais(peca)
    f = fcs.find(caminho, index=indice) or fcs.new(caminho, index=indice)
    f.keyframe_points.clear()
    for q, v in enumerate(valores, 1):
        _por(f, q, v, "LINEAR")
    f.update()


def ritmo(nome, mapa):
    """Muda o tempo. mapa = [(quadro novo, quadro antigo), ...], do comeco ao fim.

    Permite encurtar mais uma parte que outra. Ex.: [(1, 1), (12, 26), (18, 46)]."""
    act = bpy.data.actions[nome]
    fim = mapa[-1][0]

    def antigo(q):
        for (a0, b0), (a1, b1) in zip(mapa, mapa[1:]):
            if q <= a1:
                return b0 + (b1 - b0) * (q - a0) / (a1 - a0)
    for cb in _bags(act):
        for f in cb.fcurves:
            v = [f.evaluate(antigo(q)) for q in range(1, fim + 1)]
            f.keyframe_points.clear()
            for q, x in enumerate(v, 1):
                _por(f, q, x, "LINEAR")
            f.update()
    act.frame_start, act.frame_end = 1, fim
    usar(nome)


# --- conferencia ---

def _estado(quadro):
    s = bpy.context.scene
    s.frame_set(quadro)
    dg = bpy.context.evaluated_depsgraph_get()
    r = {}
    for o in s.objects:
        e = o.evaluated_get(dg)
        r[o.name] = [x for l in e.matrix_world for x in l]
        if o.type == "MESH" and o.data.shape_keys:
            me = e.to_mesh()
            r[o.name] += [c for v in me.vertices for c in v.co]
            e.to_mesh_clear()
    return r


def fotografar(arquivo, passo=4):
    """Guarda como estao todas as animacoes, antes de mexer no modelo."""
    import json
    tudo = {}
    for a in animacoes():
        usar(a.name)
        tudo[a.name] = {q: _estado(q) for q in range(int(a.frame_start), int(a.frame_end) + 1, passo)}
    json.dump(tudo, open(arquivo, "w"))


def comparar(arquivo):
    """Maior diferenca de cada animacao antiga desde fotografar. Deve dar quase 0."""
    import json
    r = {}
    for nome, quadros in json.load(open(arquivo)).items():
        if nome not in bpy.data.actions:
            r[nome] = "nao existe mais"
            continue
        usar(nome)
        pior = (0, "")
        for q, d in quadros.items():
            agora = _estado(int(q))
            for n, v in d.items():
                if n in agora:
                    pior = max(pior, (max(abs(a - b) for a, b in zip(v, agora[n])), n))
        r[nome] = pior
    return r


def emenda(a, qa, b, qb):
    """Maior diferenca entre o quadro qa de a e o qb de b (0 = passa sem pulo)."""
    usar(a)
    x = _estado(qa)
    usar(b)
    y = _estado(qb)
    # peca com escala 0 esta escondida: o lugar dela nao importa
    visivel = lambda m: any(abs(m[i]) > 1e-6 for i in (0, 1, 2, 4, 5, 6, 8, 9, 10))
    return max((max(abs(i - j) for i, j in zip(x[n], y[n])), n) for n in x if visivel(x[n]) or visivel(y[n]))


def folha(arquivo, linhas, tamanho=(480, 560)):
    """Imagem com varios quadros. linhas = [(animacao, camera, [quadros]), ...]"""
    import tempfile
    import numpy as np
    s, r = bpy.context.scene, bpy.context.scene.render
    antes = (r.engine, r.resolution_x, r.resolution_y, r.filepath, r.image_settings.file_format, s.camera)
    tmp, partes = os.path.join(tempfile.gettempdir(), "folha_tmp.png"), []
    try:
        r.engine = "BLENDER_EEVEE"
        r.resolution_x, r.resolution_y = tamanho
        r.image_settings.file_format = "PNG"
        for nome, camera, quadros in linhas:
            usar(nome)
            s.camera = bpy.data.objects[camera]
            fila = []
            for q in quadros:
                s.frame_set(q)
                r.filepath = tmp
                bpy.ops.render.render(write_still=True)
                im = bpy.data.images.load(tmp, check_existing=False)
                w, h = im.size
                fila.append(np.array(im.pixels[:], dtype=np.float32).reshape(h, w, 4))
                bpy.data.images.remove(im)
            partes.append(np.hstack(fila))
    finally:
        r.engine, r.resolution_x, r.resolution_y, r.filepath, r.image_settings.file_format, s.camera = antes
    junto = np.vstack(partes[::-1])
    im = bpy.data.images.new("folha_tmp", junto.shape[1], junto.shape[0])
    im.pixels = junto.ravel().tolist()
    im.filepath_raw, im.file_format = arquivo, "PNG"
    im.save()
    bpy.data.images.remove(im)


def instalar_painel(titulo):
    codigo = _painel.replace('TITULO = "Animacoes"', f"TITULO = {titulo!r}", 1)
    t = bpy.data.texts.get("Trocar_Animacao.py") or bpy.data.texts.new("Trocar_Animacao.py")
    t.clear()
    t.write(codigo)
    t.use_module = True
    exec(compile(codigo, t.name, "exec"), {"__name__": "painel_animacoes"})
    return {"painel": titulo, "animacoes": [a.name for a in animacoes()]}
