# Tentáculo do Kraken: resumo

Um tentáculo só, gordinho, em pé, que sai do chão, com a forma facetada, as cores e as ventosas do Abyssal Kraken. 1.848 triângulos, 14 peças, 8 ventosas. Em pé tem 5,6 studs de altura, com base de cerca de 2,6 de largura. Chão em Z = 0, frente para -Y.

- Para mover, girar, copiar ou mudar o tamanho, use o ponto vazio `Tentacle`.
- Peças rígidas em sequência, com o eixo na dobra, sem ossos. As ventosas fazem parte da malha de cada peça.

## Animação (60 quadros por segundo)

`1_Tentacle_Curl`: 5 s, em loop. Começa em pé, curva a ponta para o lado das ventosas, segura um instante e volta a ficar em pé, balançando de leve para a esquerda e para a direita. A primeira peça fica parada no chão.

`2_Tentacle_Grab`: 4 s. Recua, vai para o lado, se enrola subindo em volta de um objeto invisível em pé (quase uma volta), aperta e levanta um pouco, e depois solta. Começa e termina na pose do quadro 1 da outra. Marcadores: `GrabClosed` (quadro 88, 1,45 s, fechou) e `Release` (quadro 166, 2,75 s, começa a soltar). O objeto tem cerca de 0,3 stud de raio, com o centro perto de (0,7, -0,1, 2,7).

No `animate_kraken_tentacles.py`: `CURL` é o tamanho da curva, `SWAY` a força do balanço e `T` a duração (os tempos da curva estão em `curl`). No agarrar, `HELD` é o raio do objeto, `GRIP` o aperto, `S_` o lado para onde vai e `CLIMB` a inclinação de cada peça (números menores vão mais para o lado e sobem menos).

## Limitações

- Sem FBX ou GLB, e não foi testado no Roblox.
- O ataque de tentáculos do jogo usa 12 studs de altura e 5 de largura (`GuardianConfig.tentacles`); este é menor.
- Construir de novo com o script apaga mudanças feitas à mão.
