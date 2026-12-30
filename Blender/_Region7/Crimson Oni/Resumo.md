# Crimson Oni: resumo

18.994 triângulos, 51 malhas (mais dois pontos vazios: `Crimson_Oni_Root` e `Anim_Corpo`), 20 materiais foscos em uso, 1 imagem de cores de 1024 px. Altura de 8 studs até a ponta dos chifres, frente para -Y, chão em Z = 0. Arquivo feito por `build_crimson_oni.py`.

## Coleções

| Coleção | O que tem |
|---|---|
| Main_Body, Belly, Upper_Torso | quadril, barriga, e peito com costas e pescoço |
| Arm_Left/Right, Hand_Left/Right | braço, antebraço e mão de cada lado |
| Trousers, Feet | coxas e canelas com as faixas do tornozelo, pés |
| Head, Face, Teeth, Ears | crânio, rosto, mandíbula, pálpebras, dentes, orelhas com brincos |
| Eye_Left/Right, Horn_Left/Right | olhos e chifres |
| Hair | sobrancelhas, massa do cabelo e mechas |
| Tiger_Waist_Garment, Ivory_Sash, Necklace | saia de tigre, faixa com nó e tiras, colar |
| Kanabo_Weapon | clava, cabo e espinhos, presos à mão direita |
| Cameras, Lighting | 4 câmeras (HERO, FRONT, SIDE, BACK) e as luzes |

## Animações (60 quadros por segundo, feitas por `animate_crimson_oni.py`)

| Animação | Duração | O que acontece |
|---|---|---|
| 1_CrimsonOni_Sleep | 5 s, em loop | dorme em pé, com as duas mãos no kanabo apoiado no chão |
| 2_CrimsonOni_Wake | 0,9 s | leva um susto, pula para trás, gira o kanabo na mão e ruge (marcador `Roar`, quadro 31) |
| 3_CrimsonOni_Attack | 0,8 s | ergue o kanabo e bate no chão (marcador `ClubImpact`, quadro 23, a 0,36 s) |
| 4_CrimsonOni_Run | 0,5 s, em loop | corre no lugar com o kanabo no ombro |

- `Wake` começa na pose de `Sleep` e termina na pose de pronto; `Attack` começa e termina nessa pose.
- Peças rígidas com o ponto de giro na junta, sem ossos. A `Jaw` abre a boca; `Eyelid_Left` e `Eyelid_Right` têm escala 1 para fechar os olhos e 0 para abrir.
- `Kanabo_Club` gira dentro da mão: dormindo, a clava fica embaixo; acordado, em cima.
- Na corrida, o joelho passa pela saia de tigre, que é uma peça só.

## Limitações

- As tatuagens e as listras de tigre são pintadas em `Crimson_Oni_Palette.png`, não são malhas. Por isso não há coleção `Tattoos`; os materiais são `Oni_Tribal_Tattoos` e `Oni_Tiger_Pattern`.
- Os materiais não são objetos, então também não há coleção `Materials`: todos começam com `Oni_`.
- Sem FBX ou GLB, e não foi testado no Roblox.
- Construir de novo com o script substitui o modelo e apaga mudanças feitas à mão.
- Estúdio (`_Kit/studio.py`): TARGET=(-.12, 0, 4.0), WIDE=8.7, WORLD=.58, KEY=1.75, HERO_AZ=-27, HERO_UP=.07, HERO_ZOOM=.93.
