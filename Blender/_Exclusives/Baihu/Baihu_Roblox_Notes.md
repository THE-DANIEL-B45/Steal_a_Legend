# Baihu: notas para o Roblox

Nada foi enviado nem testado no Roblox. Isto é o que o arquivo tem e os valores de partida para os efeitos.

## O que está no arquivo

- `Baihu.blend`: o modelo e as três animações, a 60 quadros por segundo. No Blender, tecla N, aba "Baihu", para trocar.
- `Baihu.fbx`: só o modelo parado. As animações do jogo saem do `.blend`, por `tools/exportar_criatura.py`.
- Peças rígidas presas umas às outras, sem ossos, como as outras criaturas do jogo.

| Animação | Duração | Repete | Marcas |
|---|---|---|---|
| `1_Baihu_Idle` | 7 s | sim | `Roar` 4,22 s, `RoarEnd` 5,2 s |
| `2_Baihu_Run` | 0,8 s | sim, sem sair do lugar | `Paw_BL` 0 s, `Paw_BR` 0,06 s, `Paw_FL` 0,34 s, `Paw_FR` 0,40 s |
| `3_Baihu_Attack` | 0,75 s | não | `MouthBurst` 0,15 s, `BurstEnd` 0,40 s |

Na corrida ele nunca toca o chão: as patas pisam em plataformas invisíveis a 1,25 stud de altura. O ritmo combina com 9 studs/s vezes a escala do modelo; em outra velocidade, acelere a animação na mesma proporção.

## Pontos para os efeitos

`Cosmic_Paw_FL`, `Cosmic_Paw_FR`, `Cosmic_Paw_BL`, `Cosmic_Paw_BR`, `Cosmic_Mouth_Attachment`, `Cosmic_Tail_Attachment`, `Cosmic_Back_Attachment`.

## ParticleEmitter: valores de partida

| Efeito | Ponto | Rate / Emit | Lifetime | Speed | Outros |
|---|---|---|---|---|---|
| Estrelas em volta | `Cosmic_Back_Attachment` | Rate 6 | 1,2 a 2 | 0,3 a 0,8 | LightEmission 1, branco para ciano, Size 0,3 para 0 |
| Fumaça de galáxia | `Cosmic_Back_Attachment`, `Cosmic_Tail_Attachment` | Rate 5 | 1 a 1,6 | 0,5 | Transparency 0,5 para 1, azul para roxo, RotSpeed 40 |
| Onda da pata | `Cosmic_Paw_*` | Emit(1) na marca da pata | 0,45 | 0 | anel, Size 0,6 para 2,6, Orientation VelocityPerpendicular |
| Poeira da pata | `Cosmic_Paw_*` | Emit(8) na marca da pata | 0,3 a 0,6 | 1,5 a 3 | SpreadAngle (180, 20), LockedToPart falso |
| Rugido | `Cosmic_Mouth_Attachment` | Emit(1) a cada 0,17 s, 5 vezes, no `Roar` | 0,85 | 5 | anel, Size 1 para 5 |
| Explosão do ataque | `Cosmic_Mouth_Attachment` | Emit(45) no `MouthBurst` | 0,3 a 0,45 | 14 a 26 | SpreadAngle (22, 22), Drag 4, LightEmission 1 |

No Blender os efeitos são peças pequenas (`Roar_Ring_*`, `Ripple_*`, `Burst_*`, `Puff_*`, `Mouth_Glow`), escondidas com tamanho zero quando não aparecem.

## Listras e brilho

As listras prateadas (`Silver_Stripes_*`) e as azuis (`Blue_Stripes_*`) são peças separadas, com materiais próprios, presas à parte do corpo que cobrem. As azuis podem pulsar no jogo pelo brilho do material: no Blender a luz delas é fixa. O jogo não usa tamanho nas animações, então as fitas de fumaça só balançam lá.
