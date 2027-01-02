# Exporta uma criatura da artista para o jogo, sem salvar nada no .blend:
#   blender -b --disable-autoexec <arquivo.blend> --python tools/exportar_criatura.py -- <raiz do projeto> <id>
# Gera build/fada/<id>.glb (uma malha por pivô; a pasta é a liberada no Studio para envio) e
# src/shared/Animations/<id>.luau (movimento dos pivôs).
from fnmatch import fnmatchcase
import os
import sys

import bmesh
import bpy
from mathutils import Color, Matrix, Vector

ROOT, CREATURE = sys.argv[-2:]


def lion_legs(side, name):
    front, rear = f"Front{name}", f"Rear{name}"
    return {
        f"Pivo_Ombro_{side}": (f"Leg{front}", "Body"),
        f"Pivo_Cotovelo_{side}": (f"Shin{front}", f"Leg{front}"),
        f"Pivo_Pata_F{side}": (f"Paw{front}", f"Shin{front}"),
        f"Pivo_Quadril_{side}": (f"Leg{rear}", "Body"),
        f"Pivo_Joelho_{side}": (f"Shin{rear}", f"Leg{rear}"),
        f"Pivo_Jarrete_{side}": (f"Foot{rear}", f"Shin{rear}"),
        f"Pivo_Pata_R{side}": (f"Paw{rear}", f"Foot{rear}"),
    }


def griffin_leg(code, name):
    return {
        f"Pivo_Quadril_{code}": (f"Leg{name}", "Body"),
        f"Pivo_Joelho_{code}": (f"Shin{name}", f"Leg{name}"),
        f"Pivo_Pata_{code}": (f"Paw{name}", f"Shin{name}"),
    }


def griffin_wing(side, name):
    return {
        f"Pivo_Asa_{side}": (f"Arm{name}", "Body"),
        f"Pivo_Cotovelo_{side}": (f"Wing{name}", f"Arm{name}"),
        **{f"Pivo_Penas{i}_{side}": (f"Feathers{i}{name}", f"Wing{name}") for i in range(1, 5)},
    }


def pegasus_leg(code, name):
    return {f"Piv_Quadril_{code}": (f"Leg{name}", "Body"), f"Piv_Joelho_{code}": (f"Shin{name}", f"Leg{name}")}


def pegasus_wing(name):
    return {
        f"Piv_Asa_{name}": (f"Wing{name}", "Body"),
        f"Piv_Penas_{name}": (f"Feathers{name}", f"Wing{name}"),
        f"Piv_Ponta_{name}": (f"Tip{name}", f"Wing{name}"),
    }


def horse_leg(code, name):
    return {
        f"Pivo_Quadril_{code}": (f"Leg{name}", "Body"),
        f"Pivo_Joelho_{code}": (f"Shin{name}", f"Leg{name}"),
        f"Pivo_Casco_{code}": (f"Hoof{name}", f"Shin{name}"),
    }


def chimera_leg(code, name):
    return {
        f"{code}_Leg": (f"Leg{name}", "Body"),
        f"{code}_Lower_Leg": (f"Shin{name}", f"Leg{name}"),
        f"{code}_Paw": (f"Paw{name}", f"Shin{name}"),
    }


# Pivôs que são as próprias malhas: o nome no jogo é o do Blender sem os "_".
def mesh_pivots(tree, parent=None):
    pivots = {}
    for name, children in tree.items():
        game = name.replace("_", "")
        pivots[name] = (game, parent)
        pivots.update(mesh_pivots(children, game))
    return pivots


# O braço de árvore do ataque fica recolhido dentro do corpo no resto do tempo.
def guardian_tree():
    limb = lambda *names: {names[0]: limb(*names[1:])} if names else {}
    body = {name: {} for name in ("Belt", "Center_Panel", "Cloak_Back", "Cloak_Back_Fold", "Cloak_Cowl",
                                  "Cloak_Shoulders", "Robe_Black", "Robe_Green", "Tree_Upper_Arm", "Tree_Forearm")}
    body["Hood"] = {f"{part}_{side}": {} for side in ("Left", "Right")
                    for part in ("Antler", "Eye", "Eyelid", "Angry_Brow")}
    for side in ("Left", "Right"):
        body.update(limb(f"{side}_Thigh", f"{side}_Shin", f"{side}_Root_Foot"))
        body.update(limb(f"{side}_Upper_Arm", f"{side}_Forearm", f"{side}_Hand", *(["Lantern"] if side == "Left" else [])))
    body["Tree_Wrist"] = limb("Tree_Thumb_1", "Tree_Thumb_2", "Tree_Thumb_3")
    for i in range(1, 5):
        body["Tree_Wrist"].update(limb(f"Tree_Palm_{i}", *(f"Tree_Finger_{i}_{j}" for j in range(1, 4))))
    return {"Torso": body}


def minotaur_tree():
    limb = lambda *names: {names[0]: limb(*names[1:])} if names else {}
    abdomen = {**limb("Tail_1", "Tail_2", "Tail_3"), **{f"Skirt_{part}": {} for part in (
        "Back", "Center_Panel", "Side_Left", "Side_Right")}}
    head = {"Nose_Ring": {}, **{f"{part}_{side}": {} for side in ("Left", "Right") for part in ("Ear", "Brow", "Eyelid")}}
    body = {"Abdomen": abdomen, "Head": head}
    for side in ("Left", "Right"):
        body.update(limb(f"{side}_Thigh", f"{side}_Shin", f"{side}_Foot", f"{side}_Hoof"))
        body.update(limb(f"{side}_Upper_Arm", f"{side}_Forearm", f"{side}_Hand"))
    return {"Torso": body}


def limb(*names):
    return {names[0]: limb(*names[1:])} if names else {}


def cerberus_tree():
    body = limb("Tail_Base", "Tail_Middle", "Tail_Upper", "Tail_Tip")
    for side in ("Center", "Left", "Right"):
        body[f"Neck_{side}"] = {f"Head_{side}": {
            **limb(f"Jaw_{side}", f"Tongue_{side}"),
            **{f"{part}_{eye}_{side}": {} for part in ("Ear", "Eyelid") for eye in ("Left", "Right")},
        }}
    body["Neck_Center"]["Skull_Pendant"] = {}
    for end in ("Front", "Hind"):
        for side in ("Left", "Right"):
            body.update(limb(*(f"{end}_{side}_{part}" for part in ("Upper_Leg", "Lower_Leg", "Paw"))))
    return body


def hydra_tree():
    body = limb(*(f"Tail_{i:02}" for i in range(1, 12)), "Tail_Blades")
    for side, joints in (("Center", 9), ("Left", 7), ("Right", 7)):
        body.update(limb(*(f"Neck_{side}_{i:02}" for i in range(1, joints + 1)),
                         f"Head_{side}", f"Jaw_{side}", f"Tongue_{side}"))
    for side in ("Left", "Right"):
        body.update(limb(f"Wing_{side}", f"Wing_{side}_Hand", f"Wing_{side}_Tip"))
        for end in ("Front", "Hind"):
            body.update(limb(*(f"{end}_{side}_{part}" for part in ("Upper_Leg", "Lower_Leg", "Foot"))))
    return body


def medusa_tree():
    head = {"Lid": {}}
    for i in range(1, 17):
        joints = {1: 2, 5: 3, 9: 3}.get(i, 4)
        head.update(limb(*(f"Snake_{i:02}_{j}" for j in range(1, joints + 1)), f"Snake_{i:02}_Head"))
    torso = {
        "Neck": {"Head": head},
        **limb(*(f"Companion_Neck_{i:02}" for i in range(1, 10)), "Companion_Head", "Companion_Jaw", "Companion_Tongue"),
        **limb(*(f"Companion_Back_{i:02}" for i in range(1, 13))),
    }
    for side in ("Left", "Right"):
        torso.update(limb(f"{side}_Upper_Arm", f"{side}_Forearm", f"{side}_Hand"))
    return torso


def stag_leg(code, name):
    return {
        f"{code}_Leg": (f"Leg{name}", "Body"),
        f"{code}_Lower_Leg": (f"Shin{name}", f"Leg{name}"),
        f"{code}_Hoof": (f"Hoof{name}", f"Shin{name}"),
    }


# Chifre, orelha, trança e passarinho de um lado da cabeça do cervo.
def stag_side(side):
    bird, wing = f"Bird{side}", f"{side}_Bird_Wing"
    return {
        f"{side}_Ear": (f"Ear{side}", "Head"),
        f"{side}_Braid": (f"Braid{side}", "Head"),
        f"{side}_Bell": (f"Bell{side}", f"Braid{side}"),
        f"{side}_Moon_Pendant": (f"Pendant{side}", "Head"),
        f"{side}_Bird": (bird, "Head"),
        f"{side}_Bird_Head": (f"{bird}Head", bird),
        **{f"{wing}_{part}": (f"{bird}Wing{part}", bird) for part in ("Outer", "Inner")},
        **{f"{wing}_{part}_Feather_{i}": (f"{bird}Feather{part}{i}", f"{bird}Wing{part}")
           for part in ("Outer", "Inner") for i in (1, 2)},
    }


# pivots: pivô no Blender -> (nome no jogo, pivô pai no jogo), com os pais antes dos filhos.
# actions: ação -> (nome no jogo, repete, quadros entre amostras). "idle" é a da base; "look", opcional, é a de
# quem segue o jogador e está parado; "stop", opcional, toca uma vez entre "move" e a parada;
# "wake" é a do guardião que acorda; "windup" e "charge", as da investida: o preparo, parado, e a corrida.
# still: animação de uma pose só -> (ação, quadro).
# O .luau precisa ficar abaixo de 200 mil caracteres, o limite de um script: aumente os quadros entre amostras.
# palette: o modelo só tem cores nos materiais; o exportador cria a imagem da paleta (build/fada/<id>_paleta.png).
# glow: imagem de brilho a ignorar; no jogo cada criatura tem uma textura só.
# effects: objeto do ataque -> nome no jogo. Só a posição e a escala; o cliente desenha.
# elbows: pivô do cotovelo -> pivô do ombro. A malha do braço, que dobra, é cortada na altura do cotovelo.
# lids: pálpebra que o exportador cria -> (objeto no Blender, lado que fica ou None, lugar dentro da cabeça onde se
# esconde). No Blender elas somem com escala zero, que o jogo não tem. Vão com uma amostra por quadro (rates).
# glow: imagem do brilho, somada à paleta (build/fada/<id>_paleta.png).
# hides: pivô que some com escala zero -> lugar do modelo onde se esconde (eixos do Blender).
# fast: outros pivôs que precisam de uma amostra por quadro, como asas batendo.
# skip: malhas que ficam de fora, como faíscas que só mudam de tamanho.
# flat: material sem imagem -> cor (0 a 255); ganha uma faixa na paleta (build/fada/<id>_paleta.png).
# compact: para modelos com muitas peças. Uma linha por peça, e o lugar que não muda sai uma vez só ("at").
# shrinks: peça que encolhe na animação, como a língua que entra na boca. O jogo não tem escala: ela recua até a
# ponta ficar no mesmo lugar.
# fast_step: quadros entre as amostras das peças de fast; padrão 1. Só vale nas ações com um múltiplo dele.
# fit: ação -> segundos que ela dura no jogo. O golpe precisa caber em 1 s (ATTACK_PERIOD, em CreatureAnimator).
# split: para as maiores: uma pasta em Shared/Animations, com um script por animação.
# auto: (raiz, peça do corpo). Para os modelos feitos com Blender/_Kit: os pivôs são as malhas abaixo da raiz, sem
# precisar escrevê-los. Malha que nunca se mexe em relação à de cima vira parte dela; a que some com escala zero
# (pálpebra, boca) se esconde no meio dela; a que estica ganha uma lista em `sizes`, que CreatureRig aplica.
# Os efeitos do ataque ficam de fora: o exportador só mostra onde e quando aparecem (linhas FX).
# freeze: malha que só pulsa -> escala fixa com que ela sai, presa à peça de cima.
# solid: peça que no arquivo some por engano (escala zero) e no jogo aparece, como as mãos do Kappa parado.
# `steps`: de quantos em quantos quadros cada animação é amostrada (arquivos de 60 e de 24 por segundo).
def scripted(root, body, prefix, names, glow, attack_step=2, steps=(6, 3), **options):
    actions = {f"{i}_{prefix}_{name}": game for i, (name, game) in enumerate(zip(names, (
        ("idle", True, steps[0]), ("move", True, steps[1]), ("attack", False, attack_step))), 1)}
    return {"auto": (root, body), "pivots": {}, "actions": actions, "effects": {}, "elbows": {}, "glow": glow,
            "fast_step": 2, "compact": True, "split": True, **options}


# Guardião feito por script: "look", de pé, é o último quadro de quando ele acorda.
def guardian(root, body, prefix, names, glow, wake_end, **options):
    sleep, wake, *others = names
    return {"auto": (root, body), "pivots": {}, "effects": {}, "elbows": {}, "glow": glow, "fast_step": 2,
            "compact": True, "split": True, "still": {"look": (f"{prefix}_{wake}".replace("#", "2"), wake_end)},
            "actions": {f"{prefix}_{sleep}".replace("#", "1"): ("idle", True, 10),
                        f"{prefix}_{wake}".replace("#", "2"): ("wake", False, 2),
                        **{f"{prefix}_{name}".replace("#", number): (game, looped, 2)
                           for number, name, game, looped in others}}, **options}


SWIM, RUN, FLY = (("Idle", move, "Attack") for move in ("Swim", "Run", "Fly"))
CREATURES = {
    "fada": {
        "pivots": {
            "Anim_Corpo": ("Body", None),
            "Pivo_Cabeca": ("Head", "Body"),
            "Pivo_Braco_PosX": ("ArmLeft", "Body"),
            "Pivo_Braco_NegX": ("ArmRight", "Body"),
            "Pivo_Asa_PosX": ("WingLeft", "Body"),
            "Pivo_Asa_NegX": ("WingRight", "Body"),
        },
        "actions": {
            "1_Parada_Giradinha": ("idle", True, 2),
            "2_Voando": ("move", True, 2),
            "3_Ataque": ("attack", False, 2),
        },
        "effects": {"Orbe_Brilho": "orb", "Onda_Choque": "wave"},
        "elbows": {},
    },
    "centauro": {
        "pivots": {
            "Anim_Corpo": ("Body", None),
            "Anim_TorsoSuperior": ("Torso", "Body"),
            "Pivo_Cabeca": ("Head", "Torso"),
            "Pivo_Cabelo": ("Hair", "Head"),
            "Pivo_Orelha_L": ("EarLeft", "Head"),
            "Pivo_Orelha_R": ("EarRight", "Head"),
            "Pivo_Ombro_L": ("ArmLeft", "Torso"),
            "Pivo_Cotovelo_L": ("ForearmLeft", "ArmLeft"),
            "Pivo_Ombro_R": ("ArmRight", "Torso"),
            "Pivo_Cotovelo_R": ("ForearmRight", "ArmRight"),
            "Pivo_Cauda": ("Tail", "Body"),
            "Pivo_Crina": ("Mane", "Body"),
            **horse_leg("FL", "FrontLeft"),
            **horse_leg("FR", "FrontRight"),
            **horse_leg("RL", "RearLeft"),
            **horse_leg("RR", "RearRight"),
        },
        "actions": {
            "1_Parada": ("idle", True, 4),
            "3_Correndo": ("move", True, 1),
            "4_Ataque": ("attack", False, 1),
        },
        "effects": {"Onda_Impacto": "wave", **{f"Poeira_{i}": f"dust{i}" for i in range(1, 13)}},
        "elbows": {"Pivo_Cotovelo_L": "Pivo_Ombro_L", "Pivo_Cotovelo_R": "Pivo_Ombro_R"},
    },
    "basilisco": {
        "pivots": {
            "Anim_Corpo": ("Body", None),
            "Pivo_Peito": ("Chest", "Body"),
            "Pivo_Pescoco": ("Neck", "Body"),
            "Pivo_Capelo": ("Hood", "Neck"),
            "Pivo_Cabeca": ("Head", "Hood"),
            "Pivo_Bochecha": ("Cheek", "Head"),
            "Pivo_Mandibula": ("Jaw", "Head"),
            "Pivo_Lingua_1": ("Tongue1", "Jaw"),
            "Pivo_Lingua_2": ("Tongue2", "Tongue1"),
            **{f"Pivo_Espiral_{i:02}": (f"Coil{i}", "Body") for i in range(2, 20)},
            **{f"Pivo_Cauda_{i}": (f"Tail{i}", f"Tail{i - 1}" if i else "Body") for i in range(9)},
        },
        "actions": {
            "1_Parada": ("idle", True, 6),
            "2_Rastejando": ("move", True, 1),
            "3_Ataque": ("attack", False, 1),
            "4_Olhando": ("look", True, 4),
        },
        "effects": {},
        "elbows": {},
        "palette": True,
    },
    "manticora": {
        "pivots": {
            "Anim_Corpo": ("Body", None),
            "Pivo_Cabeca": ("Head", "Body"),
            "Pivo_Mandibula": ("Jaw", "Head"),
            "Pivo_Palpebras": ("Eyelids", "Head"),
            "Pivo_Asa_L": ("WingLeft", "Body"),
            "Pivo_Asa_R": ("WingRight", "Body"),
            **lion_legs("L", "Left"),
            **lion_legs("R", "Right"),
            **{f"Pivo_Cauda_{i}": (f"Tail{i}", f"Tail{i - 1}" if i > 1 else "Body") for i in range(1, 7)},
        },
        "actions": {
            "1_Parada": ("idle", True, 4),
            "3_Correndo": ("move", True, 1),
            "4_Parando": ("stop", False, 1),
            "5_Ataque": ("attack", False, 1),
        },
        "effects": {},
        "elbows": {},
    },
    "grifo": {
        "pivots": {
            "Anim_Corpo": ("Body", None),
            "Pivo_Pescoco": ("Neck", "Body"),
            "Pivo_Peito": ("Chest", "Neck"),
            "Pivo_Cabeca": ("Head", "Neck"),
            "Pivo_Bico": ("Beak", "Head"),
            **griffin_wing("L", "Left"),
            **griffin_wing("R", "Right"),
            **{f"Pivo_Cauda_{i}": (f"Tail{i}", f"Tail{i - 1}" if i > 1 else "Body") for i in range(1, 5)},
            **griffin_leg("FL", "FrontLeft"),
            **griffin_leg("FR", "FrontRight"),
            **griffin_leg("RL", "RearLeft"),
            **griffin_leg("RR", "RearRight"),
        },
        "actions": {
            "1_Parada": ("idle", True, 6),
            "2_Voando": ("move", True, 1),
            "3_Voando_Parado": ("look", True, 2),
            "4_Ataque": ("attack", False, 1),
        },
        "effects": {},
        "elbows": {},
    },
    "quimera": {
        "pivots": {
            "Main_Lion_Body": ("Body", None),
            "Lion_Head": ("Head", "Body"),
            "Lion_Jaw": ("Jaw", "Head"),
            "Lion_Ear_Left": ("EarLeft", "Head"),
            "Lion_Ear_Right": ("EarRight", "Head"),
            "Lion_Lids": ("Eyelids", "Head"),
            "Goat_Neck": ("GoatNeck", "Body"),
            "Goat_Head": ("GoatHead", "GoatNeck"),
            "Goat_Lid_L": ("GoatEyelidLeft", "GoatHead"),
            "Goat_Lid_R": ("GoatEyelidRight", "GoatHead"),
            **{f"Serpent_Tail_{i:02}": (f"Tail{i}", f"Tail{i - 1}" if i > 1 else "Body") for i in range(1, 13)},
            "Snake_Head": ("SnakeHead", "Tail12"),
            "Snake_Jaw": ("SnakeJaw", "SnakeHead"),
            "Snake_Lid_L": ("SnakeEyelidLeft", "SnakeHead"),
            "Snake_Lid_R": ("SnakeEyelidRight", "SnakeHead"),
            **chimera_leg("Front_Left", "FrontLeft"),
            **chimera_leg("Front_Right", "FrontRight"),
            **chimera_leg("Hind_Left", "RearLeft"),
            **chimera_leg("Hind_Right", "RearRight"),
        },
        "actions": {
            "1_Parada": ("idle", True, 4),
            "3_Correndo": ("move", True, 1),
            "4_Ataque": ("attack", False, 1),
        },
        "effects": {},
        "elbows": {},
        "lids": {
            "Lion_Lids": ("Lion_Lids_Closed", None, (0, 0.8, 0.2)),
            "Goat_Lid_L": ("Goat_Lids_Closed", (0.292, 0.956, 0), (-0.064, -0.21, 0)),
            "Goat_Lid_R": ("Goat_Lids_Closed", (-0.292, -0.956, 0), (0.064, 0.21, 0)),
            "Snake_Lid_L": ("Snake_Lids_Closed", (-0.692, 0.722, 0), (0.152, -0.159, -0.06)),
            "Snake_Lid_R": ("Snake_Lids_Closed", (0.692, -0.722, 0), (-0.152, 0.159, -0.06)),
        },
        "glow": "CH_Glow",
    },
    "pegaso": {
        "pivots": {
            "Piv_Corpo": ("Body", None),
            "Piv_Cabeca": ("Head", "Body"),
            "Piv_Orelha_Left": ("EarLeft", "Head"),
            "Piv_Orelha_Right": ("EarRight", "Head"),
            "Piv_Cauda": ("Tail", "Body"),
            **pegasus_wing("Left"),
            **pegasus_wing("Right"),
            **pegasus_leg("Front_Left", "FrontLeft"),
            **pegasus_leg("Front_Right", "FrontRight"),
            **pegasus_leg("Hind_Left", "RearLeft"),
            **pegasus_leg("Hind_Right", "RearRight"),
        },
        "actions": {
            "1_Parada": ("idle", True, 4),
            "2_Voando": ("move", True, 1),
            "3_Pairando": ("look", True, 2),
            "4_Ataque": ("attack", False, 1),
        },
        "effects": {},
        "elbows": {},
        "palette": True,
    },
    "unicornio": {
        "pivots": {
            "Anim_Corpo": ("Body", None),
            "Pivo_Respiracao": ("Chest", "Body"),
            "Pivo_Pescoco": ("Neck", "Body"),
            "Pivo_Cabeca": ("Head", "Neck"),
            "Pivo_Mandibula": ("Jaw", "Head"),
            "Pivo_Orelha_L": ("EarLeft", "Head"),
            "Pivo_Orelha_R": ("EarRight", "Head"),
            "Pivo_Crina": ("Mane", "Neck"),
            "Pivo_Cauda": ("Tail", "Body"),
            **horse_leg("FL", "FrontLeft"),
            **horse_leg("FR", "FrontRight"),
            **horse_leg("RL", "RearLeft"),
            **horse_leg("RR", "RearRight"),
        },
        "actions": {
            "2_Idle_na_Base": ("idle", True, 4),
            "1_Idle": ("look", True, 4),
            "3_Correndo": ("move", True, 1),
            "4_Ataque": ("attack", False, 1),
        },
        "effects": {"Orbe_Brilho": "orb"},
        "elbows": {},
    },
    "fada_das_trevas": {
        "pivots": {
            "Anim_Corpo": ("Body", None),
            "Pivo_Cabeca": ("Head", "Body"),
            "Pivo_Braco_PosX": ("ArmLeft", "Body"),
            "Pivo_Braco_NegX": ("ArmRight", "Body"),
            "Pivo_Asa_PosX": ("WingLeft", "Body"),
            "Pivo_Asa_NegX": ("WingRight", "Body"),
        },
        "actions": {
            "1_Idle_na_Base": ("idle", True, 3),
            "2_Voando": ("move", True, 3),
            "3_Idle_Parada": ("look", True, 3),
            "4_Ataque": ("attack", False, 2),
        },
        "effects": {"Orbe_Negro": "orb", "Onda_Sombria": "wave"},
        "elbows": {},
        "glow": "Dark_Mystic_Fairy_Glow",
    },
    "cervo_celestial": {
        "pivots": {
            "Main_Torso": ("Body", None),
            "Chest": ("Chest", "Body"),
            "Green_Coat": ("Coat", "Body"),
            "Bark_Cloak": ("Cloak", "Body"),
            "Left_Side_Tassel": ("TasselLeft", "Cloak"),
            "Right_Side_Tassel": ("TasselRight", "Cloak"),
            "Tail": ("Tail", "Body"),
            "Neck": ("Neck", "Chest"),
            "Head": ("Head", "Neck"),
            "Mane": ("Mane", "Head"),
            **stag_side("Left"),
            **stag_side("Right"),
            **stag_leg("Front_Left", "FrontLeft"),
            **stag_leg("Front_Right", "FrontRight"),
            **stag_leg("Hind_Left", "RearLeft"),
            **stag_leg("Hind_Right", "RearRight"),
            **{f"Falling_Leaf_{i}": (f"Leaf{i}", None) for i in (1, 2, 3)},
        },
        "actions": {
            "1_Parada": ("idle", True, 4),
            "2_Correndo": ("move", True, 1),
            "3_Ataque": ("attack", False, 1),
        },
        "effects": {},
        "elbows": {},
        "hides": {f"Falling_Leaf_{i}": (0, 0, 1.25) for i in (1, 2, 3)},
        "fast": [f"{side}_Bird_Wing_{part}" for side in ("Left", "Right") for part in ("Outer", "Inner")],
        "compact": True,
    },
    "satiro": {
        "pivots": {
            "Torso": ("Body", None),
            **mesh_pivots({
                "Head": {"Left_Ear": {}, "Right_Ear": {}},
                "Tail": {},
                **{f"{side}_Upper_Arm": {f"{side}_Forearm": {f"{side}_Hand": {}}} for side in ("Left", "Right")},
                **{f"{side}_Thigh": {f"{side}_Shank": {f"{side}_Cannon": {f"{side}_Hoof": {}}}}
                   for side in ("Left", "Right")},
            }, "Body"),
        },
        "actions": {
            "1_Parada": ("idle", True, 4),
            "2_Olhando": ("look", True, 4),
            "3_Correndo": ("move", True, 1),
            "4_Ataque": ("attack", False, 1),
        },
        "effects": {},
        "elbows": {},
        "compact": True,
    },
    "harpia": {
        "pivots": {
            "Torso": ("Body", None),
            **mesh_pivots({
                "Head": {"Hair_Cowlick": {}, "Left_Head_Tuft": {}, "Right_Head_Tuft": {}},
                "Tail": {},
                "Hip_Feathers": {},
                **{f"{side}_Upper_Arm": {f"{side}_Forearm": {f"{side}_Hand": {}}} for side in ("Left", "Right")},
                **{f"{side}_Thigh": {f"{side}_Shin": {f"{side}_Foot": {}}} for side in ("Left", "Right")},
            }, "Body"),
            "Lid_Left": ("EyelidLeft", "Head"),
            "Lid_Right": ("EyelidRight", "Head"),
            **{f"Falling_Feather_{i}": (f"Feather{i}", None) for i in (1, 2, 3)},
        },
        "actions": {
            "1_Idle_na_base": ("idle", True, 3),
            "2_Voando": ("move", True, 1),
            "3_Atacando": ("attack", False, 1),
        },
        "effects": {},
        "elbows": {},
        "lids": {f"Lid_{side}": (f"{side}_Eyelid", None, (0, 0.1, 0)) for side in ("Left", "Right")},
        "hides": {f"Falling_Feather_{i}": (0, 0, 0.62) for i in (1, 2, 3)},
        "skip": [f"{side}_Wing_Spark_{i}" for side in ("Left", "Right") for i in range(1, 6)],
        "flat": {"HH_Glow": (176, 92, 255)},
        "compact": True,
    },
    "cerbero": {
        "pivots": {"Body": ("Body", None), **mesh_pivots(cerberus_tree(), "Body")},
        "actions": {
            "1_Cerberus_Idle": ("idle", True, 6),
            "2_Cerberus_Run": ("move", True, 2),
            "3_Cerberus_Attack": ("attack", False, 1),
        },
        "effects": {},
        "elbows": {},
        "shrinks": [f"Tongue_{side}" for side in ("Center", "Left", "Right")],
        "fast": [f"Eyelid_{eye}_{side}" for side in ("Center", "Left", "Right") for eye in ("Left", "Right")],
        "fast_step": 2,
        "glow": "CB_Glow",
        "compact": True,
        "split": True,
    },
    "hidra": {
        "pivots": {
            "Anim_Corpo": ("Body", None),
            **mesh_pivots(hydra_tree(), "Body"),
            "Tiny_Fly": ("Fly", None),
        },
        "actions": {
            "1_Hydra_Idle": ("idle", True, 6),
            "2_Hydra_Flying": ("move", True, 3),
            "3_Hydra_Attack": ("attack", False, 2),
        },
        "effects": {},
        "elbows": {},
        "hides": {"Tiny_Fly": (0, 0, 2.15)},
        "fast": ["Jaw_Center"],
        "fast_step": 2,
        "fit": {"attack": 1},
        "glow": "NH_Glow",
        "compact": True,
        "split": True,
    },
    "medusa": {
        "pivots": {
            "Torso": ("Body", None),
            **mesh_pivots(medusa_tree(), "Body"),
            **mesh_pivots({"Skirt": {}, **limb(*(f"Serpent_Tail_{i:02}" for i in range(1, 22)))}),
            "Lid": ("Eyelids", "Head"),
        },
        "actions": {
            "1_Medusa_Idle": ("idle", True, 4),
            "2_Medusa_Run": ("move", True, 1),
            "3_Medusa_Attack": ("attack", False, 1),
        },
        "effects": {},
        "elbows": {},
        "lids": {"Lid": ("Eyelids", None, (0, 0.3, 0))},
        "glow": "MD_Glow",
        "compact": True,
        "split": True,
    },
    "hipocampo": scripted("Anim_Corpo", "Torso", "Hippocampus", SWIM, "HC_Glow"),
    "sereia": scripted("Anim_Corpo", "Torso", "Mermaid", SWIM, "ME_Glow"),
    "megalodon": scripted("Anim_Corpo", "Spine_01", "Mystic_Megalodon", SWIM, "MM_Glow",
                          skip=[f"Mouth_Energy_{i}" for i in (1, 2, 3)],
                          freeze={name: 1.3 for name in ("Fin_Energy_L", "Fin_Energy_R", "Belly_Energy_L",
                                                         "Belly_Energy_R", "Dorsal_Energy", "Rear_Energy", "Tail_Energy")}),
    "tritao": scripted("Anim_Corpo", "Hips", "Arcane_Merman", RUN, "AM_Glow"),
    "dragao_aquatico": scripted("Anim_Corpo", "Spine_01", "Abyssal_Night_Dragon", SWIM, "AN_Glow"),
    "leviata": scripted("Anim_Corpo", "Body_Front", "Abyssal_Leviathan", SWIM, "AL_Glow"),
    "tanuki": scripted("Anim_Corpo", "Pot_Body", "PotTanuki", RUN, "Tanuki_Glow", fit={"attack": 1}),
    "kappa": scripted("Anim_Corpo", "Kappa_Torso", "Kappa", RUN, "KP_Glow", solid=["Hand_L", "Hand_R"]),
    "tengu": scripted("Anim_Corpo", "Torso", "Tengu", RUN, "Tengu_Glow"),
    "yuki_onna": scripted("Body_Root", "Kimono_Lower", "YukiOnna", RUN, "YukiOnna_Glow", skip=["FrostBreathOrigin"]),
    "kirin": scripted("Anim_Corpo", "Pelvis", "Kirin", RUN, "Kirin_Glow", attack_step=1),
    "dragao_oriental": scripted("Anim_Corpo", "Spine_08", "OrientalDragon", RUN, "Dragon_Glow"),
    "elemental_lava": scripted("Anim_Corpo", "Pelvis", "LavaElemental", ("Idle", "Run", "DoublePunch"), "LE_Glow", 1, (2, 1)),
    "pyrausta": scripted("Anim_Corpo", "Thorax", "Pirausta", FLY, "PI_Glow", 1, (2, 1)),
    "touro_bronze": scripted("Anim_Corpo", "Torso", "Khalkotauroi", RUN, "KT_Glow"),
    "dragao_fogo": scripted("Anim_Corpo", "Torso", "Fire_Dragon", FLY, "FD_Glow"),
    "fenix": scripted("Anim_Corpo", "Torso", "Phoenix", FLY, "PX_Glow"),
    "ifrit": scripted("Anim_Corpo", "Hips", "Ifrit", RUN, "IF_Glow",
                      skip=["Ember_*", "Fragment_*", "Palm_Glow_*", "Spark_*", "Streak_*", "Trail_*"]),
    "gigante_gelo": scripted("Anim_Corpo", "Pelvis", "FrostTitan", RUN, "FT_Glow"),
    "fenrir": scripted("Fenrir_Root", "Main_Body", "Fenrir", RUN, "FN_Glow", solid=["Chest"]),
    "sleipnir": scripted("Anim_Corpo", "Body", "Lapner", RUN, "Lapner_Glow"),
    "valquiria": scripted("Anim_Corpo", "Hips", "Valkyrie", FLY, "VK_Glow", skip=["Axe_Grip"]),
    "dragao_gelo": scripted("Anim_Corpo", "Body", "FrostWyrm", FLY, "Frostwyrm_Glow",
                            skip=["IceBreath_Attachment"]),
    "corvo_magico": scripted("Anim_Corpo", "Body", "Raven", FLY, "RR_Glow"),
    "gato_sagrado": scripted("Anim_Corpo", "Hips", "Sacred_Cat", RUN, "SC_Glow"),
    "escaravelho_gigante": scripted("Anim_Corpo", "Body_Main", "Giant_Scarab", FLY, "GS_Glow"),
    "ammit": scripted("Anim_Corpo", "Hips", "Ammit", ("Idle", "Walk", "Attack"), "AT_Glow"),
    "djinn": scripted("Djinn_Root", "Spine", "Ancient_Djinn", ("Idle", "Levitate", "Attack"), "DJ_Glow",
                      skip=["Magic_Particle_*", "Smoke_Puff_*", "Burst_*", "Ring_*"]),
    "anubis": scripted("Anubis_Root", "Hips", "Anubis", ("Idle", "Cloud_Ride", "Snap"), "AN_Glow",
                       skip=["Gold_Particle_*", "Snap_*"]),
    "serpente_apep": scripted("Anim_Corpo", "Body_Coil_01", "PharaohCobra", ("Idle", "Slither", "Bite"), "GPC_Glow"),
    "baihu": scripted("Baihu_Root", "Hips", "Baihu", RUN, "BH_Glow",
                      skip=["Burst_*", "Cosmic_Dust_*", "Cosmic_Star_*", "Galaxy_Fragment_*", "Nebula_*", "Mouth_Glow",
                            "Puff_*", "Ripple_*", "Roar_Ring_*"]),
    "thunderbird": scripted("Anim_Corpo", "Body", "Thunderbird", FLY, "TB_Glow", steps=(8, 3),
                            skip=["*_Arc_*", "Discharge_*", "Flash", "Shock_Ring_*", "Spark_*", "Talon_Bolt_*",
                                  "Talon_Flash_*", "Trail_Bolt_*"]),
    "ent_ancestral": {
        "pivots": mesh_pivots(guardian_tree()),
        "actions": {
            "1_Dormindo": ("idle", True, 8),
            "0_Original": ("look", True, 48),
            "2_Despertando": ("wake", False, 1),
            "3_Correndo": ("move", True, 1),
            "4_Ataque": ("attack", False, 1),
        },
        "effects": {f"Falling_Leaf_{i}": f"leaf{i}" for i in range(1, 9)},
        "elbows": {},
    },
    "minotauro": {
        "pivots": mesh_pivots(minotaur_tree()),
        "actions": {
            "1_Dormindo": ("idle", True, 8),
            "4_Despertando": ("wake", False, 1),
            "2_Correndo": ("move", True, 1),
            "3_Chifrada": ("attack", False, 1),
            "5_Abaixando": ("windup", False, 1),
            "6_Correndo_Abaixado": ("charge", True, 1),
        },
        "still": {"look": ("4_Despertando", 18)},
        "compact": True,
        "effects": {},
        "elbows": {},
    },
    "ciclope": guardian("Volcanic_Cyclops_Rig_Root", "Pelvis", "#_Cyclops",
                        ("Sleep", "WakeUp", ("3", "Run", "move", True), ("4", "Attack", "attack", False),
                         ("5", "Throw", "throw", False)), "VC_Glow", 45),
    "kraken": guardian("Abyssal_Kraken_Rig_Root", "Central_Body", "#_Kraken",
                       ("Sleep", "WakeUp", ("3", "Run", "move", True), ("4", "Attack", "attack", False)), "AK_Glow", 48),
    "jormungandr": guardian("Ancient_Frost_Serpent_Root", "Body_01", "#_FrostSerpent",
                            ("Sleep", "Wake", ("4", "Run", "move", True), ("3", "Bite", "attack", False)), "AFS_Glow", 126),
    "esfinge": guardian("Egyptian_Sphinx_Rig_Root", "Main_Lion_Torso", "#_Sphinx",
                        ("Sleep", "WakeUp", ("3", "Run", "move", True), ("4", "Attack", "attack", False)), "ES_Glow", 42),
    "oni": guardian("Crimson_Oni_Root", "Hips", "#_CrimsonOni",
                    ("Sleep", "Wake", ("4", "Run", "move", True), ("3", "Attack", "attack", False)), "Oni_Glow", 54),
    # O que brota do chão no ataque do Kraken. "grab" fecha em 1,45 s e começa a soltar em 2,75 s.
    "tentaculo": {
        "auto": ("Kraken_Tentacles_Root", "Tentacle_01"), "pivots": {}, "effects": {}, "elbows": {}, "glow": "KT_Glow",
        "compact": True, "split": True,
        "actions": {"1_Tentacle_Curl": ("idle", True, 6), "2_Tentacle_Grab": ("grab", False, 3)},
    },
}
CONFIG = CREATURES[CREATURE]
PIVOTS = CONFIG["pivots"]
# Blender (frente -Y, cima Z) para Roblox (frente -Z, cima Y).
AXES = Matrix(((-1, 0, 0, 0), (0, 0, 1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))
# O exportador glTF já troca os eixos; falta só virar a frente.
TURN = Matrix.Rotation(3.141592653589793, 4, "Z")

scene = bpy.context.scene
objects = bpy.data.objects
HIDES = CONFIG.get("hides", {})
CONFIG["skip"] = {o.name for o in objects if any(fnmatchcase(o.name, name) for name in CONFIG.get("skip", ()))}
COMPACT = CONFIG.get("compact", False)

# Imagem com o caminho do computador da artista: vale a que está ao lado do .blend, uma só.
found = {}
for image in list(bpy.data.images):
    path = bpy.path.abspath("//" + image.filepath.replace("\\", "/").split("/")[-1])
    if image.filepath and not image.packed_file and not os.path.exists(bpy.path.abspath(image.filepath)):
        assert os.path.exists(path), path
        if path in found:
            image.user_remap(found[path])
        else:
            found[path] = image
            image.filepath = path
            image.reload()


# Cada pálpebra vira um objeto próprio, sem escala.
LIDS = CONFIG.get("lids", {})
for lid, (source, side, _) in LIDS.items():
    source = objects[source]
    piece = objects.new(lid, source.data.copy())
    scene.collection.objects.link(piece)
    piece.parent, piece.matrix_parent_inverse = source.parent, source.matrix_parent_inverse.copy()
    piece.location = source.location
    if side:
        data = bmesh.new()
        data.from_mesh(piece.data)
        away = [f for f in data.faces if f.calc_center_median().dot(Vector(side)) < 0]
        bmesh.ops.delete(data, geom=away, context="FACES")
        data.to_mesh(piece.data)
        data.free()


TUCKS = {}  # peça que some -> onde ela fica escondida, em relação à de cima
STRETCHES = set()


# Monta PIVOTS a partir do próprio arquivo: ver `auto`.
def find_pivots(root, body):
    skip = CONFIG.get("skip", ())
    pieces = []

    def walk(owner):
        for child in sorted(owner.children, key=lambda o: o.name):
            if child.name in skip:
                continue
            if child.type == "MESH":
                pieces.append(child)
            walk(child)

    walk(objects[root])
    frozen, solid = CONFIG.get("freeze", {}), CONFIG.get("solid", ())
    first, moved, small, big = {}, set(), {}, {}
    for action in CONFIG["actions"]:
        for frame in range(1, use_action(action) + 1):
            scene.frame_set(frame)
            for piece in pieces:
                size = piece.matrix_world.to_scale()
                small[piece] = min(small.get(piece, 1), *size)
                big[piece] = max(big.get(piece, 1), *size)
                if piece.name in frozen:
                    continue
                if min(piece.parent.matrix_world.to_scale()) < 0.05 or min(size) < 0.05:
                    moved.add(piece)
                    continue
                now = piece.parent.matrix_world.inverted() @ piece.matrix_world
                was = first.setdefault(piece, now)
                # Até 1 grau e 0,02 de distância ninguém nota.
                if max(abs(a - b) for x, y in zip(now, was) for a, b in zip(x, y)) > 0.02:
                    moved.add(piece)
    for piece in pieces:
        if piece.parent.type == "MESH" and piece not in moved:
            continue
        owner = piece.parent
        while owner.name not in PIVOTS and owner != objects[root]:
            owner = owner.parent
        game = "Body" if piece.name == body else piece.name.replace("_", "")
        game = "Trunk" if game == "Body" and piece.name != body else game
        assert game not in [g for g, _ in PIVOTS.values()], game
        PIVOTS[piece.name] = (game, PIVOTS[owner.name][0] if owner.name in PIVOTS else None)
        middle = lambda o: sum((Vector(c) for c in o.bound_box), Vector()) / 8
        if small[piece] < 0.05 and piece.name not in solid:
            TUCKS[piece.name] = middle(owner) - middle(piece)
        elif max(big[piece] - 1, 1 - small[piece]) > 0.035:
            STRETCHES.add(piece.name)
    print("AUTO", len(pieces), "malhas,", len(PIVOTS), "peças; escondem:", sorted(TUCKS), "esticam:", sorted(STRETCHES))


# Os efeitos soltos do ataque, no maior tamanho deles: segundos no jogo e lugar nos eixos do Roblox.
def show_effects(root):
    name = next((a for a, (game, *_) in CONFIG["actions"].items() if game == "attack"), None)
    if not name:
        return
    last, best = use_action(name), {}
    fit = CONFIG.get("fit", {}).get("attack")
    seconds = lambda frame: (frame - 1) * (fit / (last - 1) if fit else 1 / scene.render.fps)
    for frame in range(1, last + 1):
        scene.frame_set(frame)
        for o in (*(objects[root].parent or objects[root]).children, *objects["Anim_Corpo"].children) if "Anim_Corpo" in objects else ():
            size = max(o.matrix_world.to_scale())
            if o.type == "MESH" and size > best.get(o.name, (0.05,))[0]:
                points = [AXES @ (o.matrix_world @ Vector(c)) for c in o.bound_box]
                best[o.name] = (size, frame, AXES @ o.matrix_world.translation,
                                [max(p[i] for p in points) - min(p[i] for p in points) for i in range(3)])
    for effect, (_, frame, at, size) in sorted(best.items()):
        print("FX", effect, f"{seconds(frame):.2f}s", [round(v, 2) for v in at], "tamanho", [round(v, 2) for v in size])
    for mark in bpy.data.actions[name].pose_markers:
        print("FX marca", mark.name, f"{seconds(mark.frame):.2f}s")


# Peça que encolhe -> a ponta dela, o vértice mais longe do pivô.
SHRINKS = {name: max((v.co.copy() for v in objects[name].data.vertices), key=lambda co: co.length)
           for name in CONFIG.get("shrinks", ())}


def use_action(name):
    action = bpy.data.actions[name]
    slots = {(s.target_id_type, s.name_display): s for s in action.slots}
    for owner in objects:
        slot = slots.get((owner.id_type, owner.name))
        if slot:
            data = owner.animation_data or owner.animation_data_create()
            data.action = action
            data.action_slot = slot
    return int(action.frame_range[1])


def unscaled(matrix):
    at, rotation, _ = matrix.decompose()
    return Matrix.LocRotScale(at, rotation.normalized(), None)


def local(name):
    pivot = objects[name]
    parent = PIVOTS[name][1]
    if CONFIG.get("auto"):
        over = unscaled(objects[BLENDER_NAME[parent]].matrix_world) if parent else Matrix()
        if name in TUCKS and min(pivot.matrix_world.to_scale()) < 0.5:
            return Matrix.Translation((over.inverted() @ pivot.matrix_world).translation + TUCKS[name])
        if min(pivot.matrix_world.to_scale()) < 0.05:  # sem escala não há giro: vale o que está escrito na peça
            return Matrix.LocRotScale((over.inverted() @ pivot.matrix_world).translation, pivot.rotation_euler, None)
        return over.inverted() @ unscaled(pivot.matrix_world)
    if name in HIDES:
        at, rotation, scale = pivot.matrix_world.decompose()
        return Matrix.Translation(HIDES[name]) if scale.x < 0.5 else Matrix.LocRotScale(at, rotation, None)
    if parent is None:
        return pivot.matrix_world.copy()
    matrix = objects[BLENDER_NAME[parent]].matrix_world.inverted() @ pivot.matrix_world
    if name in SHRINKS:
        at, rotation, scale = matrix.decompose()
        return Matrix.LocRotScale(at + rotation @ (SHRINKS[name] * (scale.x - 1)), rotation, None)
    if name in LIDS and objects[LIDS[name][0]].scale.x < 0.5:
        matrix = matrix @ Matrix.Translation(LIDS[name][2])
    return matrix


if CONFIG.get("auto"):
    show_effects(CONFIG["auto"][0])
    find_pivots(*CONFIG["auto"])
BLENDER_NAME = {game: pivot for pivot, (game, _) in PIVOTS.items()}
FAST = {*LIDS, *HIDES, *TUCKS, *CONFIG.get("fast", ())}


def fmt(value):
    text = f"{value:.4f}".rstrip("0").rstrip(".")
    return "0" if text in ("-0", "") else text


def row(values):
    if COMPACT:
        return "{" + ",".join(fmt(v).replace("0.", ".", 1) if abs(v) < 1 else fmt(v) for v in values) + "}"
    return "{ " + ", ".join(fmt(v) for v in values) + " }"


# As linhas de uma peça no .luau.
def track(game, samples):
    if not COMPACT:
        return [f"\t\t\t{game} = {{", *(f"\t\t\t\t{row(s)}," for s in samples), "\t\t\t},"]
    still = all(max(abs(a - b) for a, b in zip(s[:3], samples[0][:3])) < 1e-4 for s in samples)
    at = f"at={row(samples[0][:3])}," if still else ""
    return [f"\t\t\t{game} = {{{at}{','.join(row(s[3:] if still else s) for s in samples)}}},"]


# Só o primeiro ciclo de uma peça que se repete dentro da ação, como as asas; parada, uma amostra só.
def one_cycle(samples, looped):
    def close(a, b, limit):
        return max(abs(x - y) for x, y in zip(a, b)) < limit

    if all(close(s, samples[0], 1e-4) for s in samples):
        return samples[:1]
    count = len(samples)
    for size in range(2, count // 2 + 1) if looped else ():
        if count % size == 0 and all(close(s, samples[i % size], 2e-3) for i, s in enumerate(samples)):
            return samples[:size]
    return samples


lines = []
starts = {}  # animação -> onde ela começa em lines
for action_name, (name, looped, step) in CONFIG["actions"].items():
    last = use_action(action_name)
    starts[name] = len(lines)
    fast_step = CONFIG.get("fast_step", 1)
    fast_step = fast_step if step % fast_step == 0 else step
    tracks = {game: [] for game, _ in PIVOTS.values()}
    sizes = {PIVOTS[pivot][0]: [] for pivot in PIVOTS if pivot in STRETCHES}
    effects = {game: [] for game in CONFIG["effects"].values()} if name == "attack" else {}
    for frame in range(1, last + 1):
        sampled = (frame - 1) % step == 0
        sampled_fast = (frame - 1) % fast_step == 0
        if not sampled and not (FAST and sampled_fast):
            continue
        scene.frame_set(frame)
        for pivot, (game, _) in PIVOTS.items():
            if not (sampled_fast if pivot in FAST else sampled):
                continue
            at, rotation, scale = (AXES @ local(pivot) @ AXES.inverted()).decompose()
            assert (scale - Vector((1, 1, 1))).length < 1e-3, pivot
            tracks[game].append((*at, rotation.x, rotation.y, rotation.z, rotation.w))
        for pivot in STRETCHES if sampled else ():
            x, y, z = objects[pivot].matrix_world.to_scale()
            sizes[PIVOTS[pivot][0]].append((x, z, y) if min(x, y, z) > 0.05 else (1, 1, 1))
        for source, game in CONFIG["effects"].items() if effects and sampled else ():
            matrix = objects[source].matrix_world
            effects[game].append((*(AXES @ matrix.translation), matrix.to_scale().x))
    lines.append(f"\t{name} = {{\n\t\tlooped = {str(looped).lower()},")
    fit = CONFIG.get("fit", {}).get(name)
    rate = ((last - 1) // step) / fit if fit else scene.render.fps / step
    lines.append(f"\t\tsampleRate = {fmt(rate)},\n\t\ttracks = {{")
    for game, samples in tracks.items():
        lines += track(game, one_cycle(samples, looped))
    lines.append("\t\t},")
    sizes = {game: s for game, s in sizes.items() if max(abs(v - 1) for row in s for v in row)
             > (0.08 if name == "idle" else 0.035)}  # parada, a base está cheia: só o que se nota
    if sizes:
        lines.append("\t\tsizes = { -- vezes o tamanho da peça")
        lines += [f"\t\t\t{game} = {{{','.join(row(s) for s in one_cycle(samples, looped))}}},"
                  for game, samples in sizes.items()]
        lines.append("\t\t},")
    if FAST and step > fast_step:
        rates = ", ".join(f"{game} = {step // fast_step}" for pivot, (game, _) in PIVOTS.items() if pivot in FAST)
        lines.append(f"\t\trates = {{ {rates} }}, -- amostras a mais dessas peças")
    if effects:
        lines.append("\t\teffects = { -- x, y, z, escala")
        for game, samples in effects.items():
            lines.append(f"\t\t\t{game} = {{")
            lines += [f"\t\t\t\t{row(s)}," for s in samples]
            lines.append("\t\t\t},")
        lines.append("\t\t},")
    lines.append("\t},")

for name, (action_name, frame) in CONFIG.get("still", {}).items():
    use_action(action_name)
    scene.frame_set(frame)
    starts[name] = len(lines)
    lines.append(f"\t{name} = {{\n\t\tlooped = true,")
    lines.append("\t\tsampleRate = 1,\n\t\ttracks = {")
    for pivot, (game, _) in PIVOTS.items():
        at, rotation, _ = (AXES @ local(pivot) @ AXES.inverted()).decompose()
        lines += track(game, [(*at, rotation.x, rotation.y, rotation.z, rotation.w)])
    lines += ["\t\t},", "\t},"]

# As malhas saem da ação parada, no primeiro quadro.
use_action(next(iter(CONFIG["actions"])))
scene.frame_set(1)
graph = bpy.context.evaluated_depsgraph_get()

# Pose de repouso: cada pivô no lugar, sem rotação.
rest = {}
for pivot, (game, parent) in PIVOTS.items():
    rest[game] = local(pivot).translation + (rest[parent] if parent else Vector())


# Uma coluna da imagem por cor.
def create_palette():
    colors = {}
    for material in bpy.data.materials:
        node = material.node_tree and material.node_tree.nodes.get("Principled BSDF")
        if node:
            colors[material.name] = tuple(node.inputs["Base Color"].default_value[:3])
    unique = sorted(set(colors.values()))
    cell = 16
    image = bpy.data.images.new(CREATURE + "_paleta", len(unique) * cell, cell)
    row = [v for color in unique for v in (*Color(color).from_scene_linear_to_srgb(), 1) * cell]
    image.pixels = row * cell
    image.filepath_raw, image.file_format = f"{ROOT}/build/fada/{CREATURE}_paleta.png", "PNG"
    image.save()
    material = bpy.data.materials.new(CREATURE)
    material.use_nodes = True
    texture = material.node_tree.nodes.new("ShaderNodeTexImage")
    texture.image = image
    shader = material.node_tree.nodes["Principled BSDF"]
    material.node_tree.links.new(texture.outputs["Color"], shader.inputs["Base Color"])
    return material, {name: (unique.index(color) + 0.5) / len(unique) for name, color in colors.items()}


os.makedirs(f"{ROOT}/build/fada", exist_ok=True)


# A imagem da artista com uma faixa a mais em cima por cor lisa.
def add_flat_colors(flat):
    source = next(n.image for m in bpy.data.materials if m.node_tree for n in m.node_tree.nodes
                  if n.type == "TEX_IMAGE" and n.image)
    width, height = source.size
    total = height + STRIP * len(flat)
    image = bpy.data.images.new(CREATURE + "_paleta", width, total)
    pixels = list(source.pixels)
    for color in flat.values():
        pixels += [*(c / 255 for c in color), 1] * (width * STRIP)
    image.pixels = pixels
    image.filepath_raw, image.file_format = f"{ROOT}/build/fada/{CREATURE}_paleta.png", "PNG"
    image.save()
    for material in bpy.data.materials:
        for node in material.node_tree.nodes if material.node_tree else ():
            if node.type == "TEX_IMAGE" and node.image == source:
                node.image = image
    return height / total, {name: (height + STRIP * (i + 0.5)) / total for i, name in enumerate(flat)}


STRIP = 8  # altura de cada faixa, em pixels
FLAT_SCALE, FLAT_ROWS = add_flat_colors(CONFIG["flat"]) if CONFIG.get("flat") else (1, {})
PALETTE, COLUMNS = create_palette() if CONFIG.get("palette") else (None, {})


# O brilho entra na cor: o jogo usa uma imagem só.
def add_glow(glow_name):
    glow = bpy.data.images[glow_name]
    result = None
    for material in bpy.data.materials:
        nodes = material.node_tree.nodes if material.node_tree else []
        if not any(n.type == "TEX_IMAGE" and n.image == glow for n in nodes):
            continue
        for node in [n for n in nodes if n.type == "TEX_IMAGE"]:
            if node.image == glow:
                nodes.remove(node)
                shader = next(n for n in nodes if n.type == "BSDF_PRINCIPLED")
                shader.inputs["Emission Strength"].default_value = 0
                continue
            if not result:
                pixels = [min(1, a + b * 0.4) for a, b in zip(node.image.pixels[:], glow.pixels[:])]
                result = bpy.data.images.new(CREATURE + "_paleta", *glow.size)
                result.pixels = pixels
                result.filepath_raw, result.file_format = f"{ROOT}/build/fada/{CREATURE}_paleta.png", "PNG"
                result.save()
            node.image = result


if CONFIG.get("glow"):
    add_glow(CONFIG["glow"])


def paint(mesh):
    columns = [COLUMNS[m.name] for m in mesh.materials]
    while mesh.uv_layers:
        mesh.uv_layers.remove(mesh.uv_layers[0])
    layer = mesh.uv_layers.new(name="UVMap")
    for face in mesh.polygons:
        for loop in face.loop_indices:
            layer.data[loop].uv = (columns[face.material_index], 0.5)
    mesh.polygons.foreach_set("material_index", [0] * len(mesh.polygons))
    mesh.materials.clear()
    mesh.materials.append(PALETTE)


# As cores da imagem descem para dar lugar às faixas; as faces de cor lisa vão para a delas.
def paint_flat(mesh):
    row = FLAT_ROWS.get(mesh.materials[0].name)
    layer = mesh.uv_layers[0] if mesh.uv_layers else mesh.uv_layers.new(name="UVMap")
    for loop in layer.data:
        loop.uv = (0.5, row) if row else (loop.uv.x, loop.uv.y * FLAT_SCALE)
    if row:
        textured = next(m for m in bpy.data.materials if m.node_tree and m.name not in CONFIG["flat"]
                        and any(n.type == "TEX_IMAGE" for n in m.node_tree.nodes))
        mesh.materials.clear()
        mesh.materials.append(textured)


def copy_mesh(source, pivot):
    mesh = bpy.data.meshes.new_from_object(source.evaluated_get(graph), depsgraph=graph)
    if PALETTE:
        paint(mesh)
    if FLAT_ROWS:
        paint_flat(mesh)
    if source != objects[pivot]:
        matrix = objects[pivot].matrix_world.inverted() @ source.matrix_world
        if source.name in CONFIG.get("freeze", {}):
            matrix = unscaled(matrix) @ Matrix.Scale(CONFIG["freeze"][source.name], 4)
        mesh.transform(matrix)
    return mesh


def cut(mesh, height, keep_below):
    data = bmesh.new()
    data.from_mesh(mesh)
    away = [f for f in data.faces if (f.calc_center_median().z < height) != keep_below]
    bmesh.ops.delete(data, geom=away, context="FACES")
    data.to_mesh(mesh)
    data.free()
    return mesh


# Bola na junta do cotovelo, com a cor da pele, para o corte não aparecer quando o braço dobra.
def joint(mesh, center):
    ring = [v.co - center for v in mesh.vertices if abs(v.co.z - center.z) < 0.12]
    middle = sum(ring, Vector()) / len(ring)
    size = [max(abs(v[i] - middle[i]) for v in ring) for i in range(2)]
    color = mesh.uv_layers[0].data[0].uv.copy()
    data = bmesh.new()
    bmesh.ops.create_icosphere(data, subdivisions=2, radius=1)
    ball = bpy.data.meshes.new("Joint")
    data.to_mesh(ball)
    data.free()
    ball.transform(Matrix.Translation(center + middle * 0.5) @ Matrix.Diagonal((size[0], size[1], min(size), 1)))
    layer = ball.uv_layers.new(name=mesh.uv_layers[0].name)
    for loop in layer.data:
        loop.uv = color
    ball.materials.append(mesh.materials[0])
    return ball


def add_piece(pieces, mesh):
    if len(mesh.polygons) > 0:
        piece = objects.new("Export", mesh)
        scene.collection.objects.link(piece)
        pieces.append(piece)


for material in bpy.data.materials if CONFIG.get("glow") else ():
    for node in list(material.node_tree.nodes) if material.node_tree else ():
        if node.type == "TEX_IMAGE" and node.image and node.image.name == CONFIG["glow"]:
            material.node_tree.nodes.remove(node)

meshes = {pivot: [] for pivot in PIVOTS}
for source in list(objects):
    owner = source  # um pivô pode ser a própria malha
    while owner and owner.name not in PIVOTS:
        owner = owner.parent
    # Escala zero: efeitos que só aparecem durante a animação.
    if source.type != "MESH" or source.hide_render or not owner or source.name in CONFIG.get("skip", ()):
        continue
    if source.matrix_world.to_scale().x < 0.5 and source.name not in HIDES and source.name not in TUCKS:
        continue
    elbow = next((e for e, shoulder in CONFIG["elbows"].items() if shoulder == owner.name), None)
    if not elbow:
        add_piece(meshes[owner.name], copy_mesh(source, owner.name))
        continue
    center = objects[owner.name].matrix_world.inverted() @ objects[elbow].matrix_world.translation
    upper = copy_mesh(source, owner.name)
    if any(v.co.z < center.z - 0.2 for v in upper.vertices):
        add_piece(meshes[owner.name], joint(upper, center))
    add_piece(meshes[owner.name], cut(upper, center.z, False))
    add_piece(meshes[elbow], cut(copy_mesh(source, elbow), 0, True))

centers, exported = {}, []
for pivot, (game, _) in PIVOTS.items():
    pieces = meshes[pivot]
    with bpy.context.temp_override(active_object=pieces[0], selected_editable_objects=pieces, selected_objects=pieces):
        bpy.ops.object.join()
    joined = pieces[0]
    # Todos os materiais usam a mesma paleta; com um só, cada pivô vira uma única MeshPart.
    images = {n.image.name for m in joined.data.materials for n in m.node_tree.nodes if n.type == "TEX_IMAGE"}
    assert len(images) == 1, images
    joined.data.polygons.foreach_set("material_index", [0] * len(joined.data.polygons))
    while len(joined.data.materials) > 1:
        joined.data.materials.pop()
    for used in (objects.get(game), bpy.data.meshes.get(game)):
        if used:
            used.name = game + "_artista"
    joined.name = joined.data.name = game
    points = [AXES @ v.co for v in joined.data.vertices]
    low = [min(p[i] for p in points) for i in range(3)]
    high = [max(p[i] for p in points) for i in range(3)]
    centers[game] = ([(a + b) / 2 for a, b in zip(low, high)], [b - a for a, b in zip(low, high)])
    joined.matrix_world = TURN @ Matrix.Translation(rest[game])
    triangles = sum(len(p.vertices) - 2 for p in joined.data.polygons)
    print("PIECE", game, "triangles", triangles, "size", [round(v, 3) for v in centers[game][1]], images)
    exported.append(joined)

for o in scene.objects:
    o.select_set(False)
for o in exported:
    o.hide_set(False)
    o.select_set(True)
bpy.ops.export_scene.gltf(filepath=f"{ROOT}/build/fada/{CREATURE}.glb", export_format="GLB", use_selection=True,
                          export_animations=False, export_yup=True, export_apply=False, export_morph=False)

header = [
    "--!strict",
    "-- Gerado por tools/exportar_criatura.py a partir do .blend da artista; não edite à mão.",
    "-- Unidades do Blender, já nos eixos do Roblox. Cada amostra: x, y, z e quaternion, em relação ao pivô pai.",
    "return {",
    "\tpieces = { -- centro da malha em relação ao pivô, e tamanho dela; pais antes dos filhos",
]
for game, parent in PIVOTS.values():
    center, size = centers[game]
    link = f'parent = "{parent}", ' if parent else ""
    header.append(f'\t\t{{ name = "{game}", {link}center = {row(center)}, size = {row(size)} }},')


def write(path, content):
    text = "\n".join([*content, ""])
    assert len(text) < 200_000, f"{path}: {len(text)} caracteres"
    with open(f"{ROOT}/src/shared/Animations/{path}.luau", "w", encoding="utf-8", newline="\n") as file:
        file.write(text)


if CONFIG.get("split"):
    os.makedirs(f"{ROOT}/src/shared/Animations/{CREATURE}", exist_ok=True)
    ends = [*starts.values(), len(lines)][1:]
    for (name, first), end in zip(starts.items(), ends):
        content = [line.replace("\n\t", "\n").removeprefix("\t") for line in lines[first + 1:end - 1]]
        opening = lines[first].split("\n")[1].removeprefix("\t")
        write(f"{CREATURE}/{name}", [*header[:2], "return {", opening, *content, "}"])
        header_line = f'\t{name} = require(script:WaitForChild("{name}")),'
        lines[first] = header_line
    header += ["\t},", *(lines[first] for first in starts.values()), "}"]
    write(f"{CREATURE}/init", header)
else:
    write(CREATURE, [*header, "\t},", *lines, "}"])
