# Ifrit: notas para o Roblox

Nada foi enviado nem testado no Roblox. Isto é o que o arquivo tem e os valores de partida para os efeitos.

## O que está no arquivo

- `Ifrit.blend`: o modelo e as três animações, a 60 quadros por segundo. No Blender, tecla N, aba "Ifrit", para trocar.
- `Ifrit.fbx`: só o modelo parado. As animações do jogo saem do `.blend`, por `tools/exportar_criatura.py`.
- Peças rígidas presas umas às outras, sem ossos, como as outras criaturas do jogo.

| Animação | Duração | Repete | Marcas |
|---|---|---|---|
| `1_Ifrit_Idle` | 6 s | sim | |
| `2_Ifrit_Run` | 0,6 s | sim, sem sair do lugar | `HoofStrike` 0 s, `TakeOff` 0,22 s |
| `3_Ifrit_Attack` | 0,75 s | não | `PalmBurst` 0,15 s, `SparksEnd` 0,45 s |

A corrida cobre cerca de 2,6 studs por pulo: a velocidade de andar deve ser perto de 4,3 studs/s vezes a escala do modelo, ou a animação deve ser acelerada na mesma proporção.

## Pontos para os efeitos

`FirePalm_R`, `FirePalm_L`, `Flame_Head`, `Flame_Chest_Point`, `Flame_Back`. (O ponto do peito tem outro nome porque `Flame_Chest` já é a chama do peito.)

## ParticleEmitter: valores de partida

| Efeito | Ponto | Rate / Emit | Lifetime | Speed | Outros |
|---|---|---|---|---|---|
| Brasas | `Flame_Head`, `Flame_Back` | Rate 6 | 0,8 a 1,4 | 1 a 2 | Acceleration (0, 2, 0), LightEmission 1, laranja para vermelho |
| Fogo das mãos | `FirePalm_L`, `FirePalm_R` | Rate 10 | 0,3 a 0,5 | 1 | Size 0,5 para 0 |
| Faíscas do ataque | `FirePalm_R` | Emit(40) no `PalmBurst` | 0,3 a 0,45 | 14 a 24 | SpreadAngle (40, 40), Drag 5, Acceleration (0, -8, 0), amarelo para laranja |
| Riscos do ataque | `FirePalm_R` | Emit(14) no `PalmBurst` | 0,2 a 0,3 | 20 a 30 | Orientation VelocityParallel, Squash negativo |
| Rastro da corrida | `Flame_Head`, `Flame_Back` | Rate 18, só andando | 0,3 a 0,5 | 0 a 1 | os fragmentos ficam para trás sozinhos |

No Blender os efeitos são peças pequenas (`Spark_*`, `Streak_*`, `Fragment_*`, `Trail_*`, `Ember_*`), escondidas com tamanho zero quando não aparecem.

## Chamas

As peças `Flame_*` balançam por rotação e mudam um pouco de tamanho. O jogo não usa tamanho nas animações: lá elas só balançam.
