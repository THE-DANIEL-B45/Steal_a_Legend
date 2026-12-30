# Ancient Frost Serpent: resumo

18.899 triângulos, 179 malhas (mais dois pontos vazios: a raiz e `Anim_Corpo`), 1 paleta de 256 px, 14 materiais foscos. Altura de 6,6 studs, frente para -Y, chão em Z = 0.

## Partes (coleções)

| Coleção | O que tem |
|---|---|
| Main_Serpentine_Body | `Neck_01` (no chão) a `Neck_12` (na cabeça) e `Body_01` a `Body_14` |
| Tail | `Tail_01` a `Tail_10` |
| Dorsal_Scales | escamas verdes, uma malha por trecho do corpo |
| Ventral_Belly_Plates | placas da barriga, uma malha por trecho |
| Snow_White_Dorsal_Region | escamas de neve, crista de gelo e crista da cabeça |
| Main_Head | crânio e escamas da cabeça |
| Facial_Structure | mandíbula, boca, dentes, placas do rosto e pálpebras |
| Brow_Ridges, Eye_Left, Eye_Right | sobrancelhas e os dois olhos |
| Head_Projections | chifres e espinhos de gelo do rosto |
| Beard_Tendrils | 19 fios da barba e 2 bigodes |
| Cameras, Lighting | 4 câmeras (HERO, FRONT, SIDE, BACK) e as luzes |

Os materiais não são objetos, então não têm coleção: todos começam com `AFS_`.

## Animações (60 quadros por segundo, `animate_ancient_frost_serpent.py`)

| Nome | Duração | O que acontece |
|---|---|---|
| 1_FrostSerpent_Sleep | 5 s, em loop | pescoço enrolado sobre o corpo, cabeça apoiada, respirando |
| 2_FrostSerpent_Wake | 2,1 s | começa no sono, abre os olhos, desenrola dando a volta, ruge (marca `Roar`) e termina na pose do modelo |
| 3_FrostSerpent_Bite | 0,75 s | para de correr com o corpo esticado no chão, recua, morde aos 0,36 s (marca `BiteImpact`) e volta; começa e termina no quadro 1 da corrida |
| 4_FrostSerpent_Run | 0,6 s, em loop | corpo esticado serpenteando atrás, pescoço inclinado para a frente, sem sair do lugar (cerca de 8,3 studs por segundo) |

## Limitações

- O corpo é uma corrente de 36 peças rígidas que se sobrepõem, sem ossos, porque o exportador do jogo só aceita peças rígidas. Parece contínuo, mas não é uma malha única.
- Ainda não tem FBX nem GLB, e não foi testado no Roblox.
- A vista HERO da referência mostra uma volta do corpo à esquerda da serpente que não existe nas vistas FRONT, SIDE e BACK. O modelo segue essas três.
- `Eyelids` é a pálpebra: fica com escala zero e só aparece no sono e nas piscadas do despertar.
- Construir de novo com `build_ancient_frost_serpent.py` substitui o modelo e apaga mudanças feitas à mão e todas as Actions do arquivo aberto.
- O estúdio foi montado com `_Kit/studio.py`: TARGET=(.08, .05, 3.12), WIDE=7.5, WORLD=.6, KEY=1.8, HERO_AZ=40, HERO_UP=.16, HERO_ZOOM=.9.
