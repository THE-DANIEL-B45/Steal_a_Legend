# Thunderbird: notas para o Roblox

Nada foi enviado nem testado no Roblox. Isto é o que o arquivo tem e os valores de partida para os efeitos.

## O que está no arquivo

- `Thunderbird.blend`: o modelo e as três animações, a 60 quadros por segundo. No Blender, tecla N, aba "Thunderbird", para trocar.
- `Thunderbird.fbx`: só o modelo parado, com as asas abertas e retas. As animações do jogo saem do `.blend`, por `tools/exportar_criatura.py`.
- Peças rígidas presas umas às outras, sem ossos, como as outras criaturas do jogo. Cada asa tem cinco partes (`Wing_L_Root`, `01`, `02`, `03`, `Tip`) e 16 penas grandes, cada uma com sua articulação: azul por fora (`Feather_*`, `Coverts_*`) e branca por dentro (`Inner_*`).

| Animação | Duração | Repete | Marcas |
|---|---|---|---|
| `1_Thunderbird_Idle` | 8 s | sim | `WingsOpen` 4,1 s, `Discharge` 4,45 s, `DischargeEnd` 5,2 s |
| `2_Thunderbird_Fly` | 1,2 s | sim, sem sair do lugar | `DownBeat` 0,15 s |
| `3_Thunderbird_Attack` | 0,75 s | não | `TalonBolts` 0,35 s, `BoltsAway` 0,45 s |

O ataque começa e termina no primeiro quadro do voo, sempre no ar. No voo o corpo já fica cerca de 1,15 stud acima da altura de pé: desconte isso da altura de voo do jogo.

## Pontos para os efeitos

`Lightning_Head`, `Lightning_Chest`, `Lightning_Wing_L`, `Lightning_Wing_R`, `Lightning_Wing_Root_L`, `Lightning_Wing_Root_R`, `Lightning_Tail`, `Lightning_Talon_L`, `Lightning_Talon_R`.

## Efeitos: valores de partida

| Efeito | Como | Valores |
|---|---|---|
| Corrente nas asas | Beam de `Lightning_Wing_Root_*` a `Lightning_Wing_*` | Width 0,15, textura de raio com TextureSpeed 2, LightEmission 1, ligado no voo |
| Faíscas do corpo | ParticleEmitter em `Lightning_Chest`, `Lightning_Head` | Rate 5, Lifetime 0,2 a 0,4, Speed 1 a 3, ciano para branco |
| Descarga da parada | Beams curtos das asas, da cabeça e do peito para fora | na marca `Discharge`, 3 clarões de 0,2 s; mais Emit(30), Speed 7 a 15, SpreadAngle (180, 180) em `Lightning_Chest` |
| Rastro do voo | Trail ou ParticleEmitter em `Lightning_Tail`, `Lightning_Wing_*` | Rate 14, Lifetime 0,5 a 0,8, Speed 0, some aos poucos |
| Raios das garras | um projétil por garra, de `Lightning_Talon_L` e `Lightning_Talon_R` | na marca `TalonBolts`, 15 studs/s ou mais, Beam de núcleo branco e bordas azuis |
| Impacto | no alvo | Emit(25), Lifetime 0,2 a 0,35, Speed 8 a 16, e um PointLight ciano por 0,1 s |

No Blender os raios são peças separadas (`Discharge_*`, `Wing_Arc_*`, `Head_Arc_*`, `Chest_Arc_*`, `Trail_Bolt_*`, `Talon_Bolt_*`, `Spark_*`), escondidas com tamanho zero quando não aparecem. O jogo não usa tamanho nas animações: lá eles devem ser efeitos do Roblox.
