# Parâmetros do MVP

**Status:** valores já configurados em `src/shared/Config`, que é o que o jogo usa. Ao mudar um valor lá, atualize este arquivo.

**Origem de cada valor:**
- **GDD:** decisão fechada no GDD.
- **GDD [TESTAR]:** valor de exemplo do GDD, a balancear.
- **Provisório:** o GDD não define; escolhi um valor para o teste.

Medidas em studs. Um personagem padrão tem cerca de 5 studs de altura.

## 1. Jogador (`PlayerConfig`)

| Parâmetro | Valor | Origem |
|---|---|---|
| Jogadores por servidor | 7 (era 8); o limite do Creator Hub precisa ser o mesmo | Pedido do dono (30/12/2026) |
| Dinheiro inicial | 0 | GDD |
| Velocidade inicial | 5 | GDD |
| Velocidade de movimento base | 16 studs/s | Provisório (padrão do Roblox) |
| Ovos carregados por vez | 1 | GDD |
| Limite da mochila | 100 itens; cheio, não pega ovo | Provisório |

## 2. Mundo (`WorldConfig`)

| Parâmetro | Valor | Origem |
|---|---|---|
| Praça (largura × profundidade) | 430 × 184 (era 376 × 165) | O maior templo termina uns 3 studs antes da parede |
| Tamanho do templo e do pátio (`templeWidthScale` e `templeScale`) | 1,75x de largura e 1,5x de altura e comprimento em relação ao arquivo da artista (era 1,25x em tudo); a esteira fica em 1x e os slots, em 1,4x | Pedido do dono: 40% maior, principalmente na largura (30/12/2026) [TESTAR] |
| Lugar das bases | Uma no meio e três de cada lado | Pedido do dono (30/12/2026) |
| Largura da base de cada jogador | 45,5 | 26 do arquivo × 1,75 |
| Centro das bases | 114,5 da linha segura, com o pátio começando em 70 (era 40): espaço livre para lojas | Pedido do dono (29/12/2026) [TESTAR] |
| Largura do corredor | 168 | Pedido do dono, 40% a mais (era 120) (29/12/2026) [TESTAR] |
| Comprimento de cada região | 144 | Pedido do dono, 60% a mais (era 90) (29/12/2026) [TESTAR] |
| Trecho de enfeites (`decorLength`) | 90, repetido até o fim da região (`shared/Stretches`) | Pedido do dono: replicar a decoração que já existe |
| Espaço entre bases vizinhas, de centro a centro | 61 (era 46) | O maior templo tem 55,7 de largura |
| Altura da parede da noite | 30 | Provisório |
| Distância do meio do corredor ao guardião | 36 (era 42), virado 20° para o meio | Pedido do dono (30/12/2026) [TESTAR] |
| Distância do começo da região ao guardião | 90 (era 58) | Provisório |
| Distância do guardião a cada ovo | 28 (era 14), em arco de 120° (era 200°) na frente dele; o do tutorial, a 34 | Pedido do dono: guardiões maiores e nenhum ovo escondendo o outro (30/12/2026) [TESTAR] |
| Espaço livre atrás do guardião | 54 | Provisório |
| Distância da linha segura aos ovos da região 1 | 62 a 85, lado esquerdo | Provisório |
| Distância da linha segura aos ovos da região 2 | 206 a 229, lado direito | Provisório |
| Distância da linha segura aos ovos da região 3 | 350 a 373, lado esquerdo | Provisório |
| Distância da linha segura aos ovos da região 4 | 494 a 517, lado direito | Provisório |
| Distância da linha segura aos ovos da região 5 | 638 a 661, lado esquerdo | Provisório |
| Distância da linha segura aos ovos da região 6 | 782 a 805, lado direito | Provisório |
| Distância da linha segura aos ovos da região 7 | 926 a 949, lado esquerdo | Provisório |

Medido no Studio: do ovo mais distante da região 1, andando a 16 studs/s, a fuga até a linha leva 6 s.

Com 7 regiões de 144 studs e movimento de 5x, ir e voltar pelo corredor inteiro leva cerca de 25 s, abaixo da meta de 1 minuto do GDD, que está marcada como [TESTAR].

## 3. Regiões (`RegionConfig`)

| Parâmetro | Região 1 | Região 2 | Região 3 | Região 4 | Região 5 | Região 6 | Região 7 | Origem |
|---|---|---|---|---|---|---|---|---|
| Guardião | Ent Ancestral | Minotauro | Ciclope | Kraken | Jörmungandr | Esfinge | Oni | GDD |
| Requisito de Velocidade, já com a criatura | 5 | 300 | 1.800 | 12.500 | 90.000 | 550.000 | 3.500.000 | GDD [TESTAR] |
| Multiplicador de Velocidade da criatura Comum | 1,2 | 1,5 | 2 | 2,6 | 3,4 | 4,5 | 6 | GDD [TESTAR] |
| Renda base por segundo (5x a cada região) | 10 | 50 | 250 | 1.250 | 6.250 | 31.250 | 156.250 | GDD [TESTAR] |
| Ovos | 6 | 6 | 6 | 6 | 6 | 6 | 6 | GDD |

O multiplicador da criatura vem só da renda dela (`Formulas.speedMultiplier`), como o dano, por decisão do dono (01/01/2027): a que mais rende é a melhor em tudo. A Comum de cada região dá o valor da tabela; entre uma e outra, a curva é contínua, em logaritmo; a Mítica da região 7 dá x10 (`FollowerConfig.maxMultiplier`), que é o teto. Qualidade e modificador contam. Antes vinha da região e da raridade, e em 33% das mochilas simuladas a mais rápida não era a mais forte; agora, em nenhuma. De Incomum a Mítica, sem modificador e de qualidade Normal, a maioria perdeu um pouco (Medusa: x2,5 → x2,2; Corvo Mágico: x5,7 → x4,9). As exclusivas nunca podem perder, e um teste confere.

Minuto de chegada à região 7 na simulação, antes e depois: casual 262 → 252, ativo 167 → 160, com 2x 144 → 139 e muito bom 96 → 90.

Os requisitos subiram junto (eram 200, 1.000, 5.000, 25.000, 120.000 e 600.000), para o jogo não acelerar. Na simulação, a região 7 chega no minuto 167; antes da mudança, na mesma simulação, 169.

## 4. Ovos (`EggConfig`)

### Raridade (GDD [TESTAR])
| Raridade | Multiplicador | Chance |
|---|---|---|
| Comum | 1 | 48% |
| Incomum | 1,5 | 25% |
| Raro | 2 | 15% |
| Épico | 3,5 | 7% |
| Lendário | 5 | 4% |
| Mítico | 8 | 1% |

Chances de raridade, modificador e qualidade aumentadas em 28/12/2026, a pedido do dono, porque os testadores acharam difícil demais. Mítico, Lendário, Secreto, Diamante, Divino e Normal são valores dele; os outros completam a conta [TESTAR]. Em média, um ovo rende 43% mais que antes. As simulações de ritmo deste documento são anteriores a isso, menos a da seção 8.2.

### O que sai de cada ovo (`EggConfig.contents`, pedido do dono em 29/12/2026) [TESTAR]
Inspirado no "Roube um Animal de Estimação". A tabela acima é a chance de cada ovo aparecer no ninho.

Regiões 1 e 2:

| Ovo | Comum | Incomum | Raro | Épico | Lendário | Mítico |
|---|---|---|---|---|---|---|
| Comum | 55% | 30% | 12% | 2,9% | 0,1% | – |
| Incomum | 25% | 50% | 20% | 4,8% | 0,2% | – |
| Raro | 8% | 30% | 45% | 16,5% | 0,5% | – |
| Épico | – | 6% | 30% | 60% | 3,9% | 0,1% |
| Lendário | – | – | 6% | 30% | 60% | 4% |
| Mítico | – | – | – | 10% | 30% | 60% |

Regiões 3 e 4:

| Ovo | Comum | Incomum | Raro | Épico | Lendário | Mítico |
|---|---|---|---|---|---|---|
| Comum | 62% | 26% | 10% | 1,92% | 0,08% | – |
| Incomum | 35% | 45% | 16% | 3,85% | 0,15% | – |
| Raro | 14% | 36% | 37% | 12,6% | 0,4% | – |
| Épico | – | 13% | 39% | 45% | 2,93% | 0,07% |
| Lendário | – | – | 13% | 39% | 45% | 3% |
| Mítico | – | – | – | 17% | 38% | 45% |

Regiões 5 a 7 (o teto):

| Ovo | Comum | Incomum | Raro | Épico | Lendário | Mítico |
|---|---|---|---|---|---|---|
| Comum | 70% | 22% | 7% | 0,95% | 0,05% | – |
| Incomum | 45% | 38% | 14% | 2,9% | 0,1% | – |
| Raro | 20% | 40% | 30% | 9,7% | 0,3% | – |
| Épico | – | 20% | 47% | 30% | 2,95% | 0,05% |
| Lendário | – | – | 20% | 48% | 30% | 2% |
| Mítico | – | – | – | 25% | 45% | 30% |

A renda média por ovo muda +7% nas regiões 1 e 2, 0% nas 3 e 4 e -7% nas 5 a 7, mas a de um ovo Mítico cai 17%, 24% e 31%. O tempo de choque segue a raridade do ovo.

### Peso do "1 em X" (`RegionConfig.oddsScale`, 29/12/2026) [TESTAR]
| Região | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
|---|---|---|---|---|---|---|---|
| Peso | 1 | 5 | 25 | 150 | 1.000 | 7.500 | 50.000 |
| Comum, Bom | 24 | 60 | 249 | 1,492 | 8,444 | 63,000 | 420,000 |
| Mítico, Normal | 316 | 1,580 | 10,000 | 63,000 | 630,000 | 4,700,000 | 31,000,000 |

Só muda o número mostrado. De 10.000 para cima, `Format.odds` deixa os dois primeiros algarismos, para baixo. O quadro do ovo (`EggCard`) fica na tela enquanto o mouse está em cima; no celular, 5 s ao pegá-lo na mão.

### Tempo para chocar (`EggConfig.hatchSeconds`, GDD [TESTAR])
| Região | Comum | Incomum | Raro | Épico | Lendário | Mítico (máximo) |
|---|---|---|---|---|---|---|
| 1 | 10 s | 15 s | 20 s | 30 s | 45 s | 1 min |
| 2 | 15 s | 30 s | 45 s | 1 min 30 s | 2 min | 3 min |
| 3 | 30 s | 1 min | 2 min | 4 min | 5 min | 8 min |
| 4 | 1 min | 2 min | 4 min | 8 min | 12 min | 20 min |
| 5 | 2 min | 4 min | 8 min | 15 min | 30 min | 45 min |
| 6 | 3 min | 6 min | 15 min | 30 min | 1 h | 1 h 30 min |
| 7 | 5 min | 10 min | 30 min | 1 h | 2 h | 3 h |

Na simulação, o ritmo até a região 7 não mudou: cerca de 3 horas (minuto 175).

### Modificador
| Modificador | Multiplicador (GDD [TESTAR]) | Chance (GDD [TESTAR]) | Tempo de choque (Provisório) |
|---|---|---|---|
| Nenhum | 1x | 82,5% (restante) | × 1 |
| Secreto | 2x | 10% | × 1,25 |
| Diamante | 3x | 5% | × 1,5 |
| Cósmico | 5x | 2% | × 2 |
| Divino | 10x | 0,5% | × 3 |

O tempo com modificador nunca passa do máximo da região.

Cada ovo recebe no máximo um modificador (Provisório).

### Qualidade (GDD [TESTAR])
| Qualidade | Multiplicador | Chance |
|---|---|---|
| Normal | 1x | 50% |
| Bom | 1,25x | 30% |
| Ótimo | 1,5x | 13% |
| Perfeito | 2x | 5% |
| Imaculado | 4x | 2% |

Garantia de sorte (`EggConfig.luck`), pedida pelo dono em 28/12/2026: a cada 10 ovos abertos, o décimo vem Ótimo (65%), Perfeito (25%) ou Imaculado (10%). Conta todo ovo aberto, inclusive o do tutorial; criaturas dadas como prêmio não contam. A posição fica salva (`luck`, versão 11 do save). A barra fica 3,5 s na tela [TESTAR].

Renda = base da região × raridade × modificador × qualidade. Na simulação, já com os caixotes por região, um jogador ativo chega à região 7 em cerca de 2 h 50 min (minuto 170).

### Outros
| Parâmetro | Valor | Origem |
|---|---|---|
| Tempo do ovo caído no chão | 10 s | GDD |
| Quedas que um ovo aguenta (`maxDrops`) | 5, somando todos os jogadores; na 6ª ele racha e some até a noite. A conta zera quando ele volta ao ninho | Pedido do dono, 28/12/2026 |
| Tempo segurando o botão para pegar um ovo | 1,5 s | GDD |
| Distância para pegar um ovo | 10 | Provisório |
| Folga do servidor nessa distância, por causa da latência | 4 | Provisório |
| Distância do ovo caído até as bordas do corredor | 4 | Provisório |
| O choque continua com o jogador offline | Sim | Provisório |

### Aparência dos ovos (`EggLookConfig`)

Provisório. Tamanho 1 = casca de 2,8 studs, sem os enfeites.

| | Comum | Incomum | Raro | Épico | Lendário | Mítico |
|---|---|---|---|---|---|---|
| Tamanho no ninho e no chão | 1,25 | 1,35 | 1,5 | 1,65 | 1,72 | 1,8 |
| Tamanho na mão e no templo | 1,05 | 1,1 | 1,15 | 1,2 | 1,22 | 1,25 |
| Altura do feixe de luz (studs) | – | – | – | 9 | 20 | 45 |

O ninho some a mais de 190 studs da câmera, e a aura a mais de 150.

## 5. Criaturas (`CreatureConfig`)

Os nomes vêm do GDD. São as listas finais do dono (28 e 30/12/2026). Com duas criaturas na mesma raridade, o ovo sorteia meio a meio. Renda mostrada sem modificador e com qualidade Normal.

| Raridade | Região 1 | Renda | Região 2 | Renda | Região 3 | Renda | Região 4 | Renda | Região 5 | Renda | Região 6 | Renda | Região 7 | Renda |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Comum | Fada, Centauro | 10/s | Sátiro | 50/s | Elemental de Lava | 250/s | Hipocampo | 1.250/s | Gigante de Gelo | 6.250/s | Gato Sagrado | 31.250/s | Tanuki | 156.250/s |
| Incomum | Basilisco, Mantícora | 15/s | Quimera | 75/s | Inseto das Fornalhas | 375/s | Sereia | 1.875/s | Fenrir | 9.375/s | Escaravelho Gigante | 46.875/s | Kappa | 234.375/s |
| Raro | Grifo | 20/s | Harpia | 100/s | Touro de Bronze | 500/s | Megalodon | 2.500/s | Sleipnir | 12.500/s | Ammit | 62.500/s | Tengu | 312.500/s |
| Épico | Pégaso | 35/s | Cérbero | 175/s | Dragão de Fogo | 875/s | Tritão | 4.375/s | Valquíria | 21.875/s | Djinn | 109.375/s | Yuki-onna | 546.875/s |
| Lendário | Unicórnio | 50/s | Hidra | 250/s | Fênix | 1.250/s | Dragão Aquático | 6.250/s | Dragão de Gelo | 31.250/s | Anúbis | 156.250/s | Kirin | 781.250/s |
| Mítico | Fada das Trevas | 80/s | Medusa | 400/s | Ifrit | 2.000/s | Leviatã | 10.000/s | Corvo Mágico | 50.000/s | Serpente Apep | 250.000/s | Dragão Oriental | 1.250.000/s |

**Criatura que mudou ou saiu do jogo** (`Formulas.replaceCreature`; as que saíram ficam em `RetiredCreatureConfig`: Peixe Abissal, Serpente Marinha, Kitsune, Salamandra, Cão Infernal, Ratatoskr, Troll e Fênix Celestial, que vira Thunderbird): ao entrar, quem a tinha recebe outra da mesma região, uma raridade acima da antiga, com o mesmo modificador, qualidade e slot. Uma Mítica sobe a qualidade ou, se já for Imaculado, o modificador.

**Fórmula (GDD):** renda = base da região × (raridade + modificador + qualidade).

## 6. Guardiões (`GuardianConfig`)

| Parâmetro | Valor | Origem |
|---|---|---|
| Altura | 15 (3× o jogador) | Exemplo do GDD |
| Tempo para acordar | 1 s | Provisório |
| Velocidade quando o jogador atinge o requisito | 95% do movimento do jogador | Provisório |
| Alcance do golpe | 5 | Provisório |
| Velocidade extra máxima abaixo do requisito | 120% | Provisório |
| Velocidade extra mínima abaixo do requisito | 5% | Provisório |
| Distância atrás do ladrão ao alcançá-lo de longe | 1,25 s do movimento dele (20 studs a 1x, 100 a 5x) | Provisório |
| Velocidade ao voltar ao ninho ou alcançar um ladrão distante | 150 studs/s | Provisório |
| Distância do guardião até as paredes | 3 | Provisório |
| Tempo do jogador caído | 1,5 s | Provisório |
| Golpes para o ovo voltar ao ninho | 2 | GDD |

**Fórmula provisória, abaixo do requisito:**
velocidade do guardião = movimento do jogador × (1 + maior valor entre 5% e 120% × (1 − Velocidade ÷ requisito))

A Velocidade da fórmula já vem multiplicada pela criatura. Na conta, dá para escapar em linha reta com 92% do requisito na região 2 e de 83% a 86% nas outras, segundo a simulação em `tests/run.luau`, se o jogador correr no instante em que pega o ovo. No teste no Studio, com o requisito exato da região 2, um pequeno atraso já bastou para a investida acertar quem corre reto; quem desvia escapa.

### Investida do Minotauro
| Parâmetro | Valor | Origem |
|---|---|---|
| Do começo da perseguição até a primeira | 2 s | Provisório |
| Intervalo entre o fim de uma e a próxima | 6 s | Provisório |
| Aviso antes do ataque | 1 s | Provisório |
| Velocidade | 2,8× o movimento do jogador | Provisório |
| Duração | 1,2 s | Provisório |
| Pausa depois de correr | 0,5 s | Provisório |
| Largura do acerto | 6 | Provisório |

A direção é travada no começo do aviso, e uma faixa vermelha no chão mostra onde ela vai passar. Quem já atingiu o requisito também pode ser atingido se correr reto dentro da faixa.

### Pedras do Ciclope
| Parâmetro | Valor | Origem |
|---|---|---|
| Do começo da perseguição até o primeiro arremesso | 2 s | Provisório |
| De um arremesso até o próximo | 3,5 s | GDD |
| Do começo da animação até as pedras saírem da mão | 0,88 s | Da animação |
| Voo das pedras, com o aviso no chão | 1 s | GDD |
| Altura do arco do voo | 7% da distância, de 4 a 12 studs | Provisório |
| Pedras por arremesso | até 4 | Provisório |
| Tamanho | 8 de largura, 10 de altura (o dobro do jogador) | GDD |
| Folga do acerto além do círculo | 1 | Provisório |
| Espalhadas em | raio de 20, com o centro 6 à frente do jogador | Provisório |
| Espaço mínimo entre duas | 5 | Provisório |

Só o jogador perseguido pode ser atingido. O servidor compara a posição dele com o atraso de rede, como na cauda da Medusa.

### Tentáculos do Kraken
| Parâmetro | Valor | Origem |
|---|---|---|
| Do começo da perseguição até os primeiros | 2 s | Provisório |
| De um ataque até o próximo | 5 s | Provisório |
| Aviso no chão | 1 s | GDD |
| Tempo na superfície | 3 s | GDD |
| Tempo preso | 1,5 s, sem contar como golpe | GDD |
| Tentáculos por ataque | 3 a 5 | GDD |
| Tamanho | 5 de largura, 14,6 de altura | Modelo da artista [TESTAR] |
| Modelo do tentáculo | asset 99521806386738, textura 132407194175991 | Enviado em 30/12/2026 |
| Lugar de quem fica preso (`holdOffset`, `holdHeight`) | 1,8 do centro e 6,9 de altura, dentro da volta do tentáculo | Pedido do dono [TESTAR] |
| Folga do toque além da borda | 1,2 | Provisório |
| Onde brotam | até 30 à frente do jogador e 20 para cada lado | Provisório |
| Espaço mínimo entre dois | 6 | Provisório |

O primeiro sempre brota onde o jogador vai estar se continuar reto. Cada tentáculo prende uma vez só.

### Veneno de Jörmungandr
| Parâmetro | Valor | Origem |
|---|---|---|
| Do começo da perseguição até a primeira linha | 2 s | Provisório |
| De uma linha até a próxima | 4 s | Provisório |
| Aviso no chão | 1 s | Provisório |
| Tempo das poças no chão | 4 s | Provisório |
| Chegada de quem corre reto | 0,5 s depois de o veneno cair | Provisório |
| Distância da linha a quem está parado | 12 | Provisório |
| Largura de cada poça | 6,4 (era 4), com até 1 de desvio para cada lado da linha, uma a cada 4,8 studs | Pedido do dono (29/12/2026) [TESTAR] |
| Abertura | 12, em lugar sorteado | Provisório |
| Altura dos pés que passa por cima | mais de 1 | Provisório |

A linha atravessa o corredor de parede a parede. A abertura fica a no máximo 40 studs do jogador, para os lados; mesmo assim pode não dar tempo, e aí é preciso pular.

### Portais da Esfinge
| Parâmetro | Valor | Origem |
|---|---|---|
| Do começo da perseguição até os primeiros | 2 s | Provisório |
| De um grupo até o próximo | 5 s | GDD |
| Portais por grupo | 3, um deles azul | GDD |
| Quem corre reto chega neles em | 2 s, em qualquer velocidade | Provisório |
| Tempo abertos | 4 s; quem não passou é pego | Provisório |
| Tamanho de cada portal | 9 de largura, 10 de altura | Provisório |
| Distância entre os centros | 11 | Provisório |
| Muro entre eles (`wallHeight`) | 9 de altura, de parede a parede; atravessá-lo é um golpe na hora | Pedido do dono (01/01/2027); altura [TESTAR] |
| Folga do azul além da borda | 1 | Provisório |
| Distância mínima da linha segura | 6 | Provisório |

Não há outro aviso no chão: os próprios portais e o muro sobem 2 s antes, com som. Eles não têm colisão, e descem assim que o perseguido atravessa, para não tapar a câmera.

Som de erro da esteira (`beatMiss`), 01/01/2027: era uma campainha de uns 1.850 Hz, e virou a mesma nota dos acertos, mais grave (uns 350 Hz). No segundo erro seguido toca com 70% do volume, e do terceiro em diante com 45%, até o próximo acerto [TESTAR]. Uma primeira versão, com uma batida grave, não se ouvia: abaixo de uns 250 Hz, caixas pequenas quase não tocam.

### Desfile dos Cem Demônios, do Oni (`parade`)
Tudo provisório [TESTAR]. O círculo e a emboscada se revezam até o fim da perseguição.

| Parâmetro | Valor |
|---|---|
| Do começo da perseguição até o primeiro círculo | 0,5 s |
| Pausa entre um ataque e o outro | 1 s |
| Círculo: corre junto com o jogador, sem acertar | 1,5 s |
| Círculo: solto, até fechar | 2 s, avançando para a saída a 50% do movimento do jogador |
| Círculo: raio | 0,55 s de corrida, de 16 a 44 studs |
| Círculo: abertura | 64°, de 45° a 65° da direção da saída quando trava; desliza 10° por segundo para longe dela |
| Círculo: perto de uma parede (`sideRoom`, `turnSeconds`) | A abertura troca de lado se não couber no corredor com 4 studs de folga, e o círculo só trava 0,7 s depois da troca |
| Círculo: yokais | 22 |
| Emboscada: ondas | 4, uma a cada 0,8 s, com 3 yokais cada |
| Emboscada: aviso / tempo que acerta | 1,1 s / 0,25 s |
| Emboscada: largura de cada um / espaço mínimo entre dois | 9, com 0,5 de folga / 10 |

A primeira versão ficou difícil demais no teste do dono do jogo: a 5x, sobrava 0,42 s até bater no círculo. Agora são 0,75 s.

A 5x, a fuga dura uns 8 s: cabem um círculo e uma emboscada inteira. Mais devagar, ou depois de um golpe, o ciclo se repete.

## 7. Velocidade e esteira (`SpeedConfig`)

Movimento conforme a Velocidade do jogador, sem a criatura (`walkPoints`); entre dois pontos, sobe aos poucos. Tudo [TESTAR]:

| Velocidade | 5 | 200 | 1.000 | 5.000 | 25.000 | 120.000 | 600.000 ou mais |
|---|---|---|---|---|---|---|---|
| Movimento | 1x | 1,5x | 2x | 2,7x | 3,4x | 4,2x | 5x |
| Studs por segundo | 16 | 24 | 32 | 43 | 54 | 67 | 80 |

Dentro de qualquer templo, da escada ao fundo, o máximo é 1x (`templeWalkMultiplier`), por decisão do dono do jogo.

| Nível | Ganho por segundo | Preço |
|---|---|---|
| 1 | 1 | Grátis |
| 2 | 2 | 500 |
| 3 | 3 | 5.000 |
| 4 | 5 | 2.000.000 |
| 5 | 8 | 60.000.000 |
| 6 | 14 | 2.000.000.000 |
| 7 | 30 | 10.000.000.000 |

O ganho é multiplicado pelo rebirth (seção 8.1).

Todos os níveis são provisórios. Do 3 em diante, cada nível serve para treinar até o requisito da região de mesmo número, e o preço sobe junto com a renda, já com os rebirths.

| Até a região | Nível | Rebirths feitos | Tempo, sem o jogo de ritmo |
|---|---|---|---|
| 3 | 3 | 0 | 4 min |
| 4 | 4 | 1 | 7 min |
| 5 | 5 | 2 | 10 min |
| 6 | 6 | 2 | 28 min |
| 7 | 7 | 3 | 33 min |

| Parâmetro | Valor | Origem |
|---|---|---|
| Níveis do ritmo (`RhythmConfig`) | Bom 1,2x, Craque 1,5x, Perfeito 2x, Perfeitíssimo 3x, Divino 5x | Pedido do dono; do 2x ao 3x, [TESTAR] |
| Modo automático (`autoMultiplier`) | 1x, sempre | Pedido do dono; o valor é [TESTAR] |
| Onde cada nível começa na barra | 12%, 32%, 53%, 74% e 95% | [TESTAR] |
| Tempo até o Divino | cerca de 28 s só com "NA MOSCA!"; um "BOA!" enche 75% disso | Pedido do dono (30 s) |
| Tempo entre dois tênis | de 1 s a 0,55 s, conforme a barra; no fim, não acelera mais | [TESTAR] |
| Queda de cada tênis | de 1,9 s a 1,25 s | [TESTAR] |
| Margem do toque | 0,075 s para "NA MOSCA!" e 0,17 s para "BOA!" | [TESTAR] |
| Cada erro tira | 7% da barra | [TESTAR] |
| Sair da esteira andando | 0,3 s segurando para andar | [TESTAR] |
| Cor do texto do ganho (`TreadmillGainConfig`) | muda em 4, 12, 30, 70, 150 e 300 por segundo | [TESTAR] |
| Números que saltam | até 4 por segundo; 7 com o ritmo ou o bônus de 2x | [TESTAR] |

Os tempos acima são de quem só fica parado na esteira: no Divino, caem para um quinto.

No nível 1 e sem o jogo de ritmo, ir de 5 a 200 de Velocidade leva cerca de 3 min 15 s.

## 8. Templo e economia (`EconomyConfig`)

| Parâmetro | Valor | Origem |
|---|---|---|
| Slots iniciais | 2 | GDD |
| Destaque na frente do templo | criatura 1,1x maior que no slot (era 1,25x, com os slots menores), em um pedestal 1,25x maior (`pedestalScale`); troca 11,5 s depois, mais o tempo do ovo rachando, para não estragar a revelação | [TESTAR] |
| Ovo de presente dos novatos (`GiftConfig`) | Mítico Divino, da região que o jogador alcançou na hora de pegar | Pedido do dono |
| Espera do ovo de presente | 24 h desde a primeira entrada, também fora do jogo | Pedido do dono |
| Tamanho do ovo de presente | 1,15x o do slot | [TESTAR] |
| Distância para pegar o ovo de presente | 10 studs, mais 4 de folga no servidor | [TESTAR] |
| Texto acima do ovo de presente | 9 studs de largura, visto a até 90 | [TESTAR] |
| Primeiro upgrade | 4 slots | GDD |
| Preço do primeiro upgrade | 300 | Provisório |
| Preço de 4 para 6 slots | 25.000 | GDD [TESTAR] |
| Preço de 6 para 8 slots | 1.000.000 | GDD [TESTAR] |
| Preço de 8 para 10 slots | 40.000.000 | GDD [TESTAR] |
| Preço de 10 para 12 slots | 3.000.000.000 | GDD [TESTAR] |
| Máximo de slots | 12, mais 2 com o passe | GDD |
| Minuto de cada compra na simulação (6, 8, 10 e 12 slots) | 5, 16, 45 e 123; a região 7 chega no minuto 169 | Medido |
| Tempo segurando o botão para substituir ou guardar | 1,5 s | Provisório |
| Distância para usar um slot do templo | 12 | Provisório |
| Folga do servidor nessa distância | 4 | Provisório |
| Valor de venda | 5× a renda por segundo, arredondado; ovo conta como qualidade Normal | GDD |
| Distância para vender na loja | 14, com folga de 4 no servidor | Provisório |
| Ganho offline | Ver seção 12 | GDD |

### 8.1 Rebirth (`RebirthConfig`)

| Rebirth | Preço | Dinheiro | Esteira |
|---|---|---|---|
| 1 | 500.000 | 2x | 2x |
| 2 | 15.000.000 | 4x | 4x |
| 3 | 400.000.000 | 8x | 8x |

Quantidade: GDD. Preços e multiplicadores: provisórios.

**Ritmo em uma simulação de jogador ativo** (mediana de 21 partidas; estimativa, não teste com jogadores). Ele rouba ou treina o tempo todo, acerta 80% das fugas e compra sempre o mais barato:

| Chega à região | 2 | 3 | 4 | 5 | 6 | 7 |
|---|---|---|---|---|---|---|
| Com os rebirths, no minuto | 3 | 10 | 27 | 60 | 106 | 172 |
| Sem nenhum rebirth, no minuto | 3 | 10 | 29 | 83 | 238 | mais de 600 |

| Rebirth | Feito no minuto | Recupera a Velocidade que tinha em |
|---|---|---|
| 1 | 15 | 7 min |
| 2 | 45 | 12 min |
| 3 | 83 | 13 min |

### 8.2 Ritmo com as chances novas (28/12/2026)

Minuto em que cada jogador chega à região (mediana de 41 partidas, `tools/simular_ritmo.luau`). É uma estimativa, não um teste com jogadores.

| Jogador | 2 | 3 | 4 | 5 | 6 | 7 |
|---|---|---|---|---|---|---|
| Criança casual: 55% das fugas, 60% do tempo jogando | 4 | 25 | 52 | 93 | 160 | 244 |
| Ativo, sem o jogo de ritmo | 3 | 10 | 27 | 54 | 100 | 161 |
| Ativo, com 2x em média no jogo de ritmo | 3 | 9 | 24 | 44 | 85 | 134 |
| Muito bom, com 4x | 2 | 5 | 14 | 30 | 50 | 88 |

Com as chances por ovo (29/12/2026), na mesma simulação rodada antes e depois, o minuto de chegada à região 7 quase não muda: casual de 261 para 268, ativo de 162 para 167, com 2x de 145 para 144 e muito bom de 96 para 95.

Com as chances antigas e a esteira 7 ainda a 50 bilhões, o casual chegaria à região 7 no minuto 300 e o ativo no 184. A garantia de sorte quase não muda o ritmo.

Maior espera sem região, compra ou rebirth, em minutos:

| Jogador | 1 | 2 | 3 | 4 | 5 | 6 |
|---|---|---|---|---|---|---|
| Casual | 2 | 11 | 18 | 20 | 31 | 44 |
| Ativo, sem o jogo de ritmo | 1 | 5 | 7 | 9 | 24 | 28 |

O nível 7 da esteira custava 50 bilhões e só era comprado depois de chegar à região 7. O dono aprovou baixar para 10 bilhões: a maior espera na região 6 caiu de 94 para 44 min no casual e de 58 para 28 no ativo, e a chegada à região 7, dos minutos 270 e 172 para 244 e 161.

O rebirth não mexe no templo. Quando ele ainda zerava os slots, a região 7 chegava no minuto 174: a diferença é pequena.

## 9. Bastão (`CombatConfig`)

| Parâmetro | Valor | Origem |
|---|---|---|
| Recarga: Madeira / Prata / Ouro / Divino (0 a 3 rebirths) | 3 / 2,5 / 2 / 1,5 s | GDD [TESTAR] |
| Alcance | 9 studs na horizontal, entre os centros dos corpos (era 7); até 7 de diferença de altura | [TESTAR] |
| Direção do golpe | tudo, menos 60° para cada lado de trás; a até 4 studs, qualquer direção | [TESTAR] |
| Tempo em que o golpe acerta | 0,4 s, enquanto o arco de luz está na tela (era só o instante do clique) | [TESTAR] |
| Quem decide | a tela de quem bate; o servidor confere se o alvo passou a até 14 studs (9 + 5 de folga) nos últimos 0,6 s | [TESTAR] |
| Tempo do alvo caído | 1,5 s | Provisório |
| Proteção contra o bastão ao se levantar | 2 s | GDD [TESTAR] |
| Empurrão: velocidade horizontal / vertical | 18 / 14 studs/s, desloca cerca de 7 studs | Provisório |
| Empurrão: duração | 0,2 s | Provisório |
| Empurrão: giro do corpo | 5 rad/s | Provisório |
| Empurrão: aceleração máxima | 2.000 studs/s², para não vencer uma parede | Provisório |
| Uso na zona segura | Proibido | GDD |
| Parry: duração da defesa | 0,5 s | GDD [TESTAR] |
| Parry: recarga, separada da do golpe | 3 s | GDD [TESTAR] |
| Parry: clique direito mais longo gira só a câmera | 0,25 s | Provisório |

## 10. Noite (`NightConfig`)

| Parâmetro | Valor | Origem |
|---|---|---|
| Intervalo | 5 min | GDD |
| Duração do paredão | 10 s | GDD |
| Aviso no HUD, e tempo que o céu leva para escurecer | Últimos 30 s | GDD |
| Tempo para amanhecer | 6 s | GDD [TESTAR] |

Luz do dia (sol, sombras azuladas, céu, brilho e saturação das cores): tudo em `LightingConfig` [TESTAR]. A cor da noite fica em `client/World/Sky`; a da Fúria e a do Eclipse, em `EventSceneConfig.lights`. A grama é ajustada por `grassTint`, em `SceneryConfig`.

## 11. Salvamento (`DataConfig`)

| Parâmetro | Valor | Origem |
|---|---|---|
| Salvamento automático | 60 s, e ao sair | Provisório |
| Tentativas em caso de falha | 5, com espera crescente | Provisório |
| Validade da trava de sessão | 180 s sem renovação | Provisório |
| Versão do formato | 18 | Provisório |

**Estatísticas do Creator Hub (`StatsConfig`)**, pedido do dono (01/01/2027)

| Parâmetro | Valor |
|---|---|
| Envio somado (renda, vendas e caixotes) | a cada 60 s, e ao sair |
| Limite do Roblox | 120 eventos por minuto + 20 por jogador online |
| Funil do tutorial | 9 passos, de "Entrou no jogo" a "Terminou o tutorial" |
| Funil "Regioes" | o fim do tutorial e o primeiro ovo de cada região, da 2 à 7, levado à base |
| Evento "Minutos jogados ate chegar" | tempo jogado até o fim do tutorial e até cada região, só de quem começou depois desta versão |

## 12. Prêmios (`RewardConfig`)

Todo prêmio vale alguns segundos do ganho do jogador, nunca uma parte do saldo (GDD).

| Parâmetro | Valor | Origem |
|---|---|---|
| Renda mínima considerada no cálculo | 10/s | Provisório |
| Índice: prêmio por criatura nova | 15 s de renda (mínimo $150) | GDD |
| Índice: prêmio por completar a região, da 1 à 7 | 25, 50, 90, 150, 220, 300 e 400 diamantes, uma vez cada | [TESTAR] |
| Aviso de começo da Fúria e do Eclipse | os cartões chegam em 0,9 s, ficam mais 2 s e saem (eram 5 s no total); depois, um lembrete no topo até o fim (430 x 56, metade disso no celular) | Pedido do dono (29/12/2026) |
| Bônus temporário | 2x dinheiro e Velocidade | GDD |
| Virada do dia dos prêmios | 03:00 UTC (meia-noite em Brasília) | Provisório |

**Por tempo jogado (`PlaytimeConfig`).** Tempos e tipos: GDD. Tamanhos: provisórios.

| Minutos | Prêmio |
|---|---|
| 1 | 20 s de renda |
| 3 | 60 s de esteira |
| 5 | 30 diamantes (pedido do dono, 01/01/2027) |
| 10 | Criatura Épica |
| 20 | 100 diamantes (pedido do dono, 01/01/2027) |
| 30 | Bônus 2x por 600 s |

**Diário (`DailyConfig`).** Tipos: GDD. Tamanhos: provisórios.

| Dia | Prêmio |
|---|---|
| 1 | 180 s de renda |
| 2 | 200 diamantes (pedido do dono, 01/01/2027) |
| 3 | Ovo Épico |
| 4 | 300 s de esteira |
| 5 | Ovo Lendário |
| 6 | 1.000 diamantes (pedido do dono, 01/01/2027) |
| 7 | Ovo Mítico + 1.200 s de renda + 600 s de esteira |

**Rebalanceamento de 26/12/2026** (histórico: os upgrades de slots agora são de 2 em 2, seção 8). Os prêmios de dinheiro caíram e os slots 5 a 8 subiram, porque dava para comprar todos os slots em cerca de 5 minutos. Minuto de cada compra em uma simulação de jogador ativo (mediana de 60 partidas; é uma estimativa, não um teste com jogadores):

| Slot | Antes | Agora | Antes, sem nenhum prêmio |
|---|---|---|---|
| 5º | 2 | 5 | 4 |
| 6º | 3 | 10 | 6 |
| 7º | 5 | 16 | 8 |
| 8º | 6 | 29 | 11 |

A última coluna mostra que só cortar os prêmios não resolveria: os preços também eram baixos.

**Segundo ajuste, no mesmo dia.** Meta do dono do jogo: 3 horas de jogo ativo até a região 7, sem contar o rebirth. Subiram os slots 7 e 8 e os níveis 5 a 7 da esteira, e os níveis 6 e 7 passaram a dar menos Velocidade. Mesma simulação:

| Chega à região | 2 | 3 | 4 | 5 | 6 | 7 |
|---|---|---|---|---|---|---|
| Antes, no minuto | 3 | 9 | 19 | 38 | 58 | 110 |
| Agora, no minuto | 3 | 9 | 19 | 43 | 91 | 180 |

A última compra (nível 7 da esteira) passou do minuto 46 para o 130. A simulação supõe que o jogador rouba ou treina o tempo todo e acerta 80% das fugas. Estes valores já foram trocados pelos da seção 8.1, com o rebirth.

**Ganho offline (`OfflineConfig`)**

| Parâmetro | Valor | Origem |
|---|---|---|
| Parte da renda gerada | 10% | GDD |
| Limite | 8 horas | GDD |
| Tempo mínimo fora | 5 minutos | GDD |
| Com o VIP | 20%, por até 12 horas | GDD |

**Compras com Robux (`StoreConfig`)**

Preços e "à venda" ficam no Creator Hub, não no código. Os 5 passes e os 21 produtos estão à venda desde 30/12/2026.

| Produto | Robux | Valor no jogo | Id |
|---|---|---|---|
| 2x Dinheiro | 149 | 2x, multiplicado pelo rebirth + Cervo Celestial | 2133731177 |
| VIP | 199 | esteira 1,2x | 2134008620 |
| +2 Slots | 149 | 2 | 2133994681 |
| Coleta Automática | 49 [TESTAR] | coleta a cada 1 s | 2134021403 |
| Pacote Inicial | 99 | 300 s de renda + 10 min de 2x + Thunderbird | 3753159555 |
| Choco Rápido (passe) | 199 | ovos chocam em metade do tempo (`hatchScale`) | 2134848817 |
| Pacote da Região | 149 | 60 min de renda + 30 min de esteira + 150 a 500 diamantes; 1 por região alcançada | 3754831494 |
| 2x por 10 / 30 minutos | 15 / 39 | 600 / 1.800 s | 3754831764 / 3753159573 |
| Festa do Servidor 15 / 45 min | 79 / 179 [TESTAR] | 2x para todos; soma com o 2x pessoal (3x) | 3754831769 / 3754831772 |
| Dinheiro | 9 / 49 / 99 / 199 / 399 / 799 | 5 min / 30 min / 70 min / 3 h / 7 h / 16 h de renda | 3754831775 / 3753159558 / 3753159563 / 3753159568 / 3754831782 / 3754831793 |
| Diamantes | 9 / 49 / 99 / 199 / 399 / 799 | 20 / 120 / 300 / 750 / 1.700 / 3.800 | 3754831800 / 3753235242 / 3753235246 / 3753235250 / 3754831807 / 3754831810 |
| Velocidade | 19 / 49 / 99 | 10 / 30 / 70 min de esteira | 3754831815 / 3754831819 / 3754831825 |

Um produto com `id = 0` no código aparece como "Em breve".

Na simulação, um pacote de 16 h quase não muda a chegada às regiões, porque o rebirth zera o dinheiro: três deles levam o jogador ativo à região 7 aos 113 min, em vez de 133. Um de 70 min de Velocidade adianta no máximo uma região (133 → 97 min).

**O que se compra com diamantes**

| Parâmetro | Valor | Origem |
|---|---|---|
| Polir (`polishPrices`) | Normal 20, Bom 50, Ótimo 125, Perfeito 300 (metade dos anteriores): sobe um nível, sempre | Pedido do dono (29/12/2026) [TESTAR] |
| Acelerar ovo (`hurry`) | 1,6 × minutos^0,85, mínimo 2 (59 min = 52) | [TESTAR] |
| Rastros (`TrailConfig`) | 16, de 50 a 3.000; só visual; cada um com as suas partículas (de 3 a 18 por segundo, até 1,5x para quem corre rápido, por 0,35 a 1,1 s) e cauda de 0,25 a 0,6 s | Pedido do dono [TESTAR] |

O Thunderbird é, no `CreatureConfig`, um Comum Perfeito da região 3, só para render $500/s e dar x2.2 de Velocidade (era x2). Recibos guardados no save: os 100 últimos.

**Círculos do spawn (`OfferSpotConfig`)**

| Parâmetro | Valor | Origem |
|---|---|---|
| Baihu | $350/s e x2.1, era x2 (no `CreatureConfig`, um Épico Perfeito da região 2) | Pedido do dono, 30/12/2026 [TESTAR] |
| Lugar | X -62 (Baihu) e 62 (Thunderbird), Z 17 | Pedido do dono [TESTAR] |
| Raio do círculo e tamanho da criatura | 7,5 studs; 1,35x o do templo | Provisório |
| Espera depois do primeiro toque no like | 30 s | Pedido do dono |
| Comunidade | 565714699 | Pedido do dono |

**Cervo Celestial (`DeerConfig`)**

| Parâmetro | Valor | Origem |
|---|---|---|
| Libera a chegada | ovo da região 2 ou mais distante, entregue na base | Pedido do dono |
| Tempo com ele | 600 s, só dentro do jogo | Pedido do dono |
| Dinheiro nesse tempo | 2x, fora dos prêmios | Pedido do dono |
| Renda e Velocidade | $750/s e x2.4, era x2.2 (no `CreatureConfig`, um Incomum Perfeito da região 3) | [TESTAR] |
| Distância de um evento para começar uma cena | 60 s | Provisório |
| Cena interrompida | tenta de novo depois de 10 s; na 3ª vez, vale como vista | Provisório |
| Tela da despedida | espera 120 s pela resposta | Provisório |
| Distância do carinho e da fruta | 5,9 e 2,7 studs do meio do cervo | [TESTAR] Medida com o modelo da artista |
| Passo (`gait`) | meio passo de 0,24 a 0,38 unidade do Blender; galope só no céu | Feito por nós [TESTAR] |

Na simulação, o teste com $750/s e x2.2 adianta o primeiro rebirth (19 → 10 min para a criança casual; 12 → 8 min para o jogador ativo) e não muda a chegada à região 7. Com $2.5K/s o primeiro rebirth cairia para 5 a 7 min.

Minutos até a região 7 na simulação: 174 sem comprar; 150 com 2x Dinheiro; 157 com o VIP; 174 com os slots; 135 com os três passes; 158 com um pacote de 3 horas.

**Diamantes (`DiamondConfig`) e amuletos (`AmuletConfig`)**

| Parâmetro | Valor | Origem |
|---|---|---|
| Chance por criatura em slot, por minuto | 10% de 1 diamante | GDD [TESTAR] |
| Caixote | 20% de 2 diamantes | GDD [TESTAR] |
| Aro das três lojas (`EconomyConfig`) | Raio de 5,5, com folga de 8 no servidor; entrar abre, sair fecha | Pedido do dono (29/12/2026) |
| Amuletos, iguais para os quatro tipos (esteira, dinheiro, diamantes, incubar) | 1,25x / 1,5x / 1,75x / 2x / 2,5x | Pedido do dono (29/12/2026) [TESTAR] |
| Preço em diamantes | 75 / 250 / 750 / 1.700 / 3.800 | Pedido do dono (29/12/2026) [TESTAR] |

Os amuletos de 29/12/2026 ainda não passaram por uma simulação: `tools/simular_ritmo.luau` não os inclui. A conta abaixo é da versão antiga, com dois tipos e até 2x.

Na simulação, alternando os dois tipos do mais barato ao mais caro: 1º amuleto aos 78 min, 2º aos 137, 3º em 4 h 37 min e 4º em 7 h. A região 7 vem aos 164 min com amuletos e aos 169 sem. Os 5 de um tipo somam 3.565 diamantes, cerca de 48 h com 12 slots.

**Máquina de fusão:** sem valores próprios. Segue a ordem dos modificadores e das qualidades do `EggConfig` e usa a distância da loja do spawn (14 studs, folga de 4).

Cena da fusão (`FusionShowConfig`), pedida pelo dono em 28/12/2026, números [TESTAR]: fotos entram em 0,35 s, tremem por 1,9 s (um "tim" a cada 0,24 s no começo e 0,07 s no fim, com o tom de 0,8 a 2,2), recuam por 0,16 s e se batem em 0,1 s. A chance sobe em 0,9 s mais 0,15 s por zero, até 2,2 s, e o resultado fica 2 s (tempo do dono). Elogio pelo modificador: Secreto "Que legal!", Diamante "Ótimo!", Cósmico "Parabéns!", Divino "Inacreditável!".

**Caixotes (`CrateConfig`)**

| Parâmetro | Valor | Origem |
|---|---|---|
| Ativos por região | 2 | GDD |
| Intervalo entre quedas, por região | 60 a 90 s | GDD [TESTAR] |
| Dano por segundo | 10% da renda da criatura | GDD [TESTAR] |
| Tempo de uma Comum da região, sozinha | 15 s (vida: 15, 75 e 375 nas regiões 1, 2 e 3) | GDD [TESTAR] |
| Prêmio | 78 s (era 60) de renda (50%) ou de esteira (50%) de um jogador típico da região, vezes o rebirth e os passes de quem ganha | GDD [TESTAR] |
| Renda típica (`typicalCommons`) | 8 Comuns da região: $6.240 na região 1, $31,2 mil na 2, $156 mil na 3, $780 mil na 4, $3,9 mi na 5, $19,5 mi na 6 e $97,5 mi na 7 | GDD [TESTAR] |
| Esteira típica | o nível de mesmo número da região: 78, 156, 234, 390, 624, 1.092 e 2.340 de Velocidade | GDD [TESTAR] |
| Participação mínima para ganhar | 15% do dano | GDD [TESTAR] |
| Distância para escolher "Atacar" | 14 | Provisório |
| Distância em que o ataque para | 25 | Provisório |
| Distância mínima do guardião | 28 | Provisório |
| Distância mínima da linha entre a entrada e a placa da região | 12 | [TESTAR] |
| Distância mínima entre caixotes | 24 (era 14: os novos têm anéis em volta) | Provisório |
| Distância das bordas da região | 11 (era 8) | Provisório |
| Lado do caixote, sem os enfeites | 4,4 / 4,8 / 5,2 / 5,6 / 6 / 6,5 / 7,2 studs, da região 1 à 7 | Provisório |
| Criatura que consegue quebrar | a que causa pelo menos o dano de uma Comum da região do caixote, sem bônus (antes: ser da região dele ou de uma mais avançada) | Dono, 01/01/2027 |
| Balões do prêmio (`CratePrizes`) | sobem 6 studs em 2,8 s | Provisório |
| Placa em cima do caixote (`CrateSignConfig`) | até 210 pixels (era 290) ou 20% da tela; encolhe a partir de 40 studs, até 60% do tamanho; some a 90 studs (era 200); só no caixote mais próximo na tela | Dono, 31/12/2026: menor e sem aparecer de longe; medidas [TESTAR] |
| Aviso de que não dá para atacar (`CrateRefusal`) | gaveta vermelha no alto da tela, com som: criatura fraca 2,5 s, sem criatura 4 s, no tutorial 3 s | Dono, 28 e 31/12/2026 (tempos provisórios) |

**Trocas (`TradeConfig`)**

| Parâmetro | Valor | Origem |
|---|---|---|
| Criaturas de cada lado | até 6 | GDD |
| Regiões à frente da alcançada | 1 | GDD |
| Contagem | 5 s (eram 10) | GDD |
| Distância do pedido | 10 studs, segurando E por 0,5 s | Provisório |
| Tempo para responder | 15 s | Provisório |
| Novo pedido a quem recusou | 30 s depois | Provisório |

**Eventos (`EventConfig`)**

| Parâmetro | Valor | Origem |
|---|---|---|
| Espera: Fúria / Eclipse | 20 / 20 min (eram 5) | Playtest, pedido do dono (29/12/2026) |
| Eclipse | fora do sorteio (`enabled = false`), pela classificação indicativa; só a Fúria acontece, a cada 20 min | Pedido do dono (30/12/2026) |
| Medusa Colossal | fora do sorteio (`enabled = false`), até ficar pronta; a espera dela é de 15 min | Pedido do dono (29/12/2026) |
| Duração da Fúria e do Eclipse | 90 s (eram 60) | Playtest, pedido do dono (29/12/2026) |
| Raios | um por vez em cada região, a cada 0,5 a 1,8 s, com aviso de 1,5 s | Provisório |
| Círculo do raio | 10 studs, com 8 livres até o próximo | Provisório |
| Contador em destaque | últimos 30 s | Provisório |
| Cena de abertura da Fúria e do Eclipse | 14 s, mais 0,9 s do paredão caindo e 1 s da câmera voltando | [TESTAR] |
| Noite depois da Fúria ou do Eclipse | o evento vale como uma noite: a próxima vem 5 min depois de o corredor reabrir, e nunca a menos de 30 s do fim (`nightGapSeconds`) | Pedido do dono (01/01/2027) |
| Aviso dos ovos novos na Fúria e no Eclipse | 5,5 s depois do começo (`renewedSeconds`), quando o aviso do evento já saiu | [TESTAR] |
| Óleo da lanterna | dura 15,5 s (era 11,5; o corredor cresceu); enche em 0,8 s | Medido [TESTAR] |
| Postes de óleo | X = 17, Z = -202 (região 2) e X = -22, Z = -486 (região 4), a 24 studs ou mais de qualquer caixote; alcance de 10 studs | Medido [TESTAR] |
| Vampiros | 2 por região, até 3 atrás do mesmo jogador, visão de 75 studs | [TESTAR] |
| Vampiro: velocidade | 7 passeando; perseguindo, 1,15x a do jogador, no mínimo 18,5 studs por segundo | [TESTAR] |
| Vampiro: susto | a 12 studs da lanterna; recua 16 studs por 1,5 s | [TESTAR] |
| Vampiro: pancada | a 3,5 studs; acerta em 0,3 s; renasce 2 s depois | [TESTAR] |

Óleo que sobra ao voltar à luz com o ovo mais distante de cada região, na Velocidade esperada (`walkPoints`), jogando perfeito. Só a conta: o corredor cresceu em 29/12/2026 e falta medir de novo no Studio. `tests/run.luau` confere que nunca fica abaixo de 2 s.

| Região | Velocidade | Usa poste | Conta |
|---|---|---|---|
| 1 | 16 studs/s | não | 2,4 s |
| 2 | 24 | 1º | 10,5 s |
| 3 | 32 | 1º | 2,5 s |
| 4 | 43,2 | 2º | 10,4 s |
| 5 | 54,4 | 2º | 7,5 s |
| 6 | 67,2 | 2º | 4,3 s |
| 7 | 80 | 2º | 2,4 s |

As regiões 2, 4 e 5 sobram mais porque os postes ficam perto delas: o dono preferiu os postes no meio do corredor.

Avisos grandes na tela (`AnnouncementConfig`) [TESTAR]: até 5 ovos com modificador depois da noite, por 7 s (no celular deitado, um de cada vez, 1,8 s cada: `shortEggSeconds`); faixa da região por 3 s, com texto de 32 (`Announcements`); emoji e cores de cada região.

Textos em cima das criaturas e dos ovos (letra, tamanhos, contorno e os degradês de cada raridade, qualidade e modificador): tudo em `NameTagConfig` [TESTAR].

Ovo rachando (`EggOpenConfig`) [TESTAR], definido por Claude em 28/12/2026: do toque até a criatura sair, 1,5 s no Comum, 2,2 no Incomum, 3 no Raro, 3,9 no Épico, 4,9 no Lendário e 7 no Mítico. O tremor da tela vai de 0 a 0,8 stud e o clarão, de 0 a 0,6 (só do Épico em diante). Os pedaços somem em 1,15 s. O corpo do jogador fica 80% transparente quando tapa o ovo. Sons em `SoundConfig` (`hatchCrack` a `hatchFanfare`): o dono escolheu a rachadura, a casca e o "plim" em 28/12/2026; os outros foram escolhidos por medida.

Revelação da criatura (`HatchShowConfig`) [TESTAR]: salto de 0,55 s, de 0,1 ao tamanho normal; contagem da chance de 1,1 a 3,6 s, maior para as raras; roleta de 4,6 s; resultado na tela por 2,8 s ou até apertar Continuar. Sons (`SoundConfig`, nomes `hatch...`), escolhidos pelo dono em 27/12/2026: brilho quando a criatura salta, tique que fica mais agudo na contagem (no máximo um a cada 0,085 s), "pop" a cada raridade, sino no número final, clique por faixa da roleta (no máximo um a cada 0,045 s) e acorde no resultado, com volume de 0,8 (Normal) a 1,3 (Imaculado) vezes o padrão. São da biblioteca oficial, menos o do resultado, que é de outro usuário e pode sair do ar.

Sons do jogo (`SoundConfig`), escolhidos pelo dono em 27/12/2026, todos da biblioteca oficial: clique em qualquer botão da interface, resgate ao voltar, resgate de recompensas (Índice, Diário e Recompensas), compra (Robux e amuletos), coleta de dinheiro, passos na esteira (um a cada 0,3 s), fanfarra no rebirth, upgrade da base, venda, fusão, golpe no caixote e caixote quebrando. Notas de dinheiro na coleta (`MoneyBurst`): 6, mais 1 por segundo de renda coletada, até 45.

Contagem (`countdown`): um sino por segundo nos últimos 10 s antes da noite, da Fúria e do Eclipse, em três tons. Anoitecer (`nightfall`): vinheta de harpa. Escolhidos pelo dono em 27/12/2026.

Aviso de evento (`event`): vinheta de suspense, no começo da Fúria e do Eclipse. Sons do Eclipse, escolhidos pelo Claude por medição, falta o dono aprovar de ouvido: `oilOut` (acabou o óleo), `oilFull` (encheu) e, no mundo, `vampireHiss`, `vampireScared` e `vampireHit`.

Cenas de abertura: tempos, câmera, cores e luz ficam no `EventSceneConfig` [TESTAR]. Músicas (`SoundConfig.events`), da cena até o fim do evento: "Forces Of Nature B" na Fúria e "Possessed Souls" no Eclipse, da biblioteca oficial da Roblox (APM). Escolhidas pelo Claude por medição, falta o dono aprovar de ouvido.

Raio da Fúria (`lightning`): vento e impacto, ouvido até 90 studs. O som começa 0,23 s antes, para o impacto cair junto com o raio.

Sons dos guardiões (`SoundConfig.guardians`), escolhidos pelo dono em 27/12/2026: os sete. O ronco se ouve até 70 studs e o resto, até 180 [TESTAR]. A música entra em 0,4 s, sai em 1,5 s e continua de onde parou se a perseguição recomeçar em até 12 s [TESTAR]. Os passos do Ciclope ficaram 40% mais baixos que na opção ouvida, a pedido do dono.

Música e ambiente de cada lugar (`SoundConfig.places` e `ambience`), escolhidos pelo dono em 27/12/2026: música e ambiente das regiões 1 a 6, só música na Floresta dos Yokais (os grilos e a flauta saíram em 28/12/2026, depois do teste com amigos), música da luta com a Medusa e, na zona segura, só música. Troca em 1,5 s, som solto a cada 12 a 28 s, 4 studs para dentro da região antes de trocar [TESTAR]. No jogo, tocam mais baixo que no painel de escolha.

Configurações de som: música, efeitos e ambiente, de 0% a 100% em passos de 5%; começam em 100% e ficam salvas (`volumes`, versão 10 do save). O volume real é a posição da barra ao quadrado (`SoundConfig.volumeCurve` = 2) [TESTAR]. Com a barra em 100%, a música e o ambiente tocam a 75% e os efeitos a 100% (`SoundConfig.groupVolume`, pedido do dono em 29/12/2026).

Níveis de qualidade (`QualityConfig`, 29/12/2026) [TESTAR]. Só mudam enfeites:

| Nível | Bichos do cenário | Partículas do cenário e do clima | Sombras | Tufos e pedrinhas | Brilho e raios de sol |
|---|---|---|---|---|---|
| 1 Leve | nenhum | 30% | não | não | não |
| 2 Média | 30% | 60% | não | sim | sim |
| 3 Alta | 60% | 100% | sim | sim | sim |
| 4 Máxima | todos | 100% | sim | sim | sim |

No automático (o padrão), o computador abre em Máxima e o celular em Leve, subindo sozinho até Alta. Janelas de 5 s: 3 seguidas com 55 FPS ou mais sobem um nível; 2 seguidas abaixo de 45 descem um, e a nova tentativa de subir espera 180 s, o dobro a cada descida.

Medido no Studio, no PC do dono, com o Roblox na qualidade 21 e os 60 FPS travados pelo Studio, em milissegundos por quadro (quanto menor, melhor):

| Nível | Praça: desenho / placa de vídeo / scripts do cenário | Floresta | Atlântida |
|---|---|---|---|
| 4 Máxima | 8,6 / 3,5 / 1,1 | 7,7 / 2,6 / 1,3 | 8,0 / 2,3 / 2,1 |
| 3 Alta | 8,5 / 3,5 / 0,7 | 7,6 / 2,5 / 0,6 | 8,3 / 2,4 / 1,0 |
| 2 Média | 7,5 / 2,3 / 0,5 | 6,7 / 1,9 / 0,5 | 7,0 / 1,9 / 0,9 |
| 1 Leve | 7,2 / 2,2 / 0,4 | 6,6 / 1,9 / 0,2 | 6,9 / 1,9 / 0,3 |

Os guardiões da artista, dormindo a mais de 70 studs da câmera, são animados 12 vezes por segundo em vez de a cada quadro: de cerca de 0,76 para 0,07 ms por quadro na praça.

Clima (`WeatherConfig`) [TESTAR], visto a até 140 studs da região: neve nos Reinos Nórdicos, areia ao vento no Deserto Egípcio, com rajada de 3,5 s a cada 6 a 12 s, e pétalas de cerejeira na Floresta dos Yokais, 10 delas de verdade, que pousam no chão por 4 s. Em 28/12/2026, depois do teste com amigos, as partículas da neve, das pétalas e das folhas da Floresta Encantada (`Places/Forest`, `leaves`) caíram cerca de 60% e, a pedido do dono, mais 30% sobre o que restava, duas vezes: ficou perto de 20% do original.

Aparência dos modificadores (cores, brilho, luz, contorno, partículas e auréola): tudo em `ModifierLookConfig` [TESTAR]. As luzes são fracas porque se somam com os 12 slots cheios.

**Chefe (`BossConfig`)**

| Parâmetro | Valor | Origem |
|---|---|---|
| Inscrição / aviso | 3 min / 30 s antes | GDD |
| Convite na tela | 20 s; depois vira o botão pequeno | Provisório |
| Duração máxima | 180 s | GDD |
| Vida | o que o grupo causa em 60 s sem parar | GDD; era 120 s, os jogadores acharam muito |
| Divisão do dano | 25% pet, 75% estilingue | Provisório |
| Dano do pet | 10% da renda da criatura por segundo, como nos caixotes | Provisório |
| Tempo mínimo atirando para vencer | uns 11% da luta toda | Resultado dos valores acima |
| Entre tiros | 0,5 s | Provisório |
| Dano por golpe / vida do jogador | 15 / 100, com 1 por segundo de recuperação (padrão do Roblox) | GDD |
| Cauda | aviso de 1,5 s, volta em 6 s, 3 studs de altura | Provisório |
| Rochas | 5 a 8 (vivos + 2), de 8 x 5,5 x 4 studs, em pontos sorteados da arena: a 32 ou mais do centro, 12 da parede e 20 uma da outra, com uma a no máximo 90 de qualquer lugar, menos os cantos | Tamanho: GDD |
| Raio | 6,5 s depois do aviso; as rochas caem em 2 s | Provisório |
| Pedra | 4 s | GDD |
| Serpentes | 4 por jogador, 2 tiros cada | GDD |
| Serpentes: movimento / mordida | 11 studs/s / no máximo uma a cada 1,5 s, sem derrubar | Provisório |
| Arena | 196 x 196 studs, 8 spawns | 5 s andando: GDD |
| Prêmio máximo | 240 s de renda + 240 s de esteira, em degraus de 20% | GDD |
| Ovo da vitória | Épico; entra mesmo com a mochila cheia | GDD |

**Placares (`LeaderboardConfig`)**

| Parâmetro | Valor | Origem |
|---|---|---|
| Bônus com um amigo no servidor (`FriendConfig`) | 1,1x em dinheiro e esteira, sem acumular | GDD [TESTAR] |
| Atualização do quadro, do pódio e do placar da tela | 1 s | Provisório |
| Pódio (`PodiumConfig`): altura dos pilares do 1º, 2º e 3º | 9,4, 7,7 e 6,3 studs | Provisório [TESTAR] |
| Pódio: sequência de poses do 1º, 2º e 3º | 6,4 s, 9 s e 8 s | Provisório [TESTAR] |
| Placar da tela: cores do dinheiro/s | mudam em 10K, 1M e 1B | Provisório |
| Placar da tela: cores da Velocidade | mudam em 25K e 600K (regiões 5 e 7) | Provisório |
| Gravação do placar global | A cada 120 s, na entrada e na saída | Provisório |
| Nome do placar global no Creator Hub | `GlobalVelocidade` | Definido |

## 13. Tutorial (`TutorialConfig`)

| Parâmetro | Valor | Origem |
|---|---|---|
| Região do ovo do tutorial | 1 | GDD |
| Tempo máximo de choque | 5 s | GDD [TESTAR] |
| Velocidade a ganhar na esteira para terminar | 5 | Provisório |
| Ovo do tutorial | Sempre Comum, sem modificador, visível só para o dono | GDD |
| Distância do guardião ao ovo do tutorial (`WorldConfig`) | 20, na frente dele | Provisório |

Trilha de setinhas (`TutorialTrailConfig`), pedida pelo dono em 29/12/2026. Medidas em studs, tudo [TESTAR]:

| Parâmetro | Valor |
|---|---|
| Distância entre as setinhas | 4,5 |
| Até onde a trilha aparece | 75 |
| Velocidade das setinhas | 7 por segundo; 14 na fuga |
| Seta aos pés do jogador | a 3 dele, 1,25 vez o tamanho das outras |
| Começo e fim da trilha | a 5,5 do jogador e a 3,5 do destino |
| Seta em cima do destino | a 7 de altura |
| Letras do passo de seguir (`hint`) | a 14 do slot; até 460 pixels ou 36% da tela, e no mínimo 55% disso de longe; entre 15% e 60% da altura, até 74% da largura |

## Tela de carregamento (`src/first/Loading.client.luau`)

| Parâmetro | Valor | Origem |
|---|---|---|
| Espera máxima pelos modelos das criaturas | 15 s (o progresso não tem limite) | Provisório |
| Aviso de demora | 20 s | Provisório |
| Quanto da barra cada etapa ocupa | mapa 35%, progresso 15%, criaturas 50% | [TESTAR] |
| Troca de dica | a cada 5 s | [TESTAR] |
| Espera pela logo antes do nome escrito | 1,5 s | [TESTAR] |
| Tamanho de referência | 900 x 520; a escala vai de 0,4 a 1,7 | [TESTAR] |
| Logo | asset 127682420587223, 1024 x 502 | Logo do dono, enviada em 30/12/2026 |
| Nuvens do fundo | asset 96715631480714, 1280 x 720 | Primeiro quadro do vídeo do dono, enviado em 30/12/2026 |
| Vídeo no fundo | não tem | Decisão do dono: enviar um vídeo custa 2.000 Robux |

## Modelos 3D da artista (`CreatureMeshConfig`)

| Parâmetro | Valor | Origem |
|---|---|---|
| Modelo da Fada | asset 133535091303237, textura 113701078148640 | Enviado em 27/12/2026 |
| Tamanho da Fada | 2,8 studs por unidade do Blender, 4,3 de altura | [TESTAR] |
| Modelo do Centauro | asset 121865049482454, textura 91359792235875 | Enviado em 27/12/2026 |
| Tamanho do Centauro | 0,7 stud por unidade do Blender, 5 de altura | [TESTAR] |
| Centauro no slot do templo | 1,35x: 6,7 studs de altura | Pedido da artista [TESTAR] |
| Modelo do Basilisco | asset 84560655834896, textura 96394275968931 | Enviado em 28/12/2026 |
| Tamanho do Basilisco | 0,95 stud por unidade do Blender, 5 de altura | [TESTAR] |
| Veneno do ataque do Basilisco (`VenomBite`) | 9 gotas, 0,33 s depois do começo do bote | [TESTAR] |
| Modelo da Mantícora | asset 125613687616207, textura 111508813477084 | Enviado em 28/12/2026 |
| Tamanho da Mantícora | 0,85 stud por unidade do Blender, 4,4 de altura e 7,4 de comprimento, com a cauda | [TESTAR] |
| Garras do ataque da Mantícora (`ClawSlash`) | 3 riscos, 0,27 s depois do começo da patada | [TESTAR] |
| Modelo do Grifo | asset 138944653562410, textura 91291466646598 | Enviado em 28/12/2026 |
| Tamanho do Grifo | 2,2 studs por unidade do Blender, 5 de altura e 7 de asa a asa | [TESTAR] |
| Altura do voo do Grifo (`flyHeight`) | 1 stud, mais 1,2 da animação; as outras voam a 3 | [TESTAR] |
| Ataque do Grifo (`TalonStrike`) | 3 riscos aos 0,36 s e 8 penas aos 0,42 s | [TESTAR] |
| Modelo do Pégaso | asset 123304325805739, textura 113687232407689 | Enviado em 28/12/2026 |
| Tamanho do Pégaso | 2,1 studs por unidade do Blender, 4,8 de altura | [TESTAR] |
| Altura do voo do Pégaso (`flyHeight`) | 1 stud, mais 1,4 da animação | [TESTAR] |
| Ataque do Pégaso (`SkyCharge`) | Anel de vento e 8 penas aos 0,36 s | [TESTAR] |
| Modelo do Unicórnio | asset 136306865233767, textura 124210475415552 | Enviado em 28/12/2026 |
| Tamanho do Unicórnio | 2,1 studs por unidade do Blender, 4,9 de altura | [TESTAR] |
| Ataque do Unicórnio (`HornMagic`) | Tamanho e caminho da bola vêm da animação; 12 estilhaços em 6 cores | Arquivo da artista; os estilhaços são [TESTAR] |
| Modelo da Fada das Trevas | asset 121051171175156, textura 87198631740660 | Enviado em 28/12/2026 |
| Tamanho da Fada das Trevas | 2,8 studs por unidade do Blender, 4,3 de altura, como a Fada | [TESTAR] |
| Fumaça da Fada das Trevas (`particles`) | 9 por segundo, 2 studs, 2 s | [TESTAR] |
| Ataque da Fada das Trevas (`DarkOrb`) | Tamanho e caminho da bola e da onda vêm da animação; 9 cacos | Arquivo da artista; os cacos são [TESTAR] |
| Modelo do Sátiro | asset 74066354225573, textura 95901529350652 | Enviado em 28/12/2026 |
| Tamanho do Sátiro | 1,1 stud por unidade do Blender, 4,7 de altura | [TESTAR] |
| Ataque do Sátiro (`EarthStomp`) | Anel de terra e torrões aos 0,375 s | [TESTAR] |
| Modelo da Quimera | asset 105865345463654, textura 77970869089461 | Enviado em 28/12/2026 |
| Tamanho da Quimera | 0,9 stud por unidade do Blender, 4,5 de altura | [TESTAR] |
| Ataque da Quimera (`ChimeraSlash`) | 3 riscos verdes aos 0,38 s | [TESTAR] |
| Modelo da Harpia | asset 100502233637172, textura 82614409061999 | Enviado em 28/12/2026 |
| Tamanho da Harpia | 2,9 studs por unidade do Blender, 4,6 de altura | [TESTAR] |
| Altura do voo da Harpia (`flyHeight`) | 1 stud, mais a da animação | [TESTAR] |
| Aura da Harpia (`particles`) | 14 chamas roxas e 7 faíscas por segundo | Arquivo da artista, feito com partículas [TESTAR] |
| Ataque da Harpia (`TalonRake`) | 3 riscos por pé, aos 0,27 s e 0,4 s | Tempo e lugar do arquivo da artista |
| Modelo do Cérbero | asset 110086780934416, textura 75748860177947 | Enviado em 30/12/2026 |
| Tamanho do Cérbero | 1 stud por unidade do Blender, 5 de altura e 6 de comprimento, com a cauda | [TESTAR] |
| Ataque do Cérbero (`HoundClaws`) | 3 riscos vermelhos por pata, aos 0,31 s e 0,45 s | Tempo do arquivo da artista; os riscos são [TESTAR] |
| Modelo da Hidra | asset 127380374075494, textura 116298560789642 | Enviado em 30/12/2026 |
| Tamanho da Hidra | 0,75 stud por unidade do Blender, 5,5 de altura e 7 de comprimento, com a cauda | [TESTAR] |
| Ataque da Hidra (`TripleBite`) | 3 mordidas com jato azul, aos 0,23 s, 0,48 s e 0,75 s | A animação de 1,3 s toca em 1 s, o tempo de um golpe; o jato é [TESTAR] |
| Modelo da Medusa | asset 70370597090171, textura 108498622332496 | Enviado em 30/12/2026 |
| Tamanho da Medusa | 0,85 stud por unidade do Blender, 5,7 de altura | [TESTAR] |
| Ataque da Medusa (`CompanionBite`) | A cobra dos braços morde aos 0,33 s, com veneno verde | Tempo do arquivo da artista; o veneno é [TESTAR] |
| Modelo do Hipocampo | asset 136039448950549, textura 115099689683580 | Enviado em 30/12/2026 |
| Tamanho do Hipocampo | 0,75 stud por unidade do Blender, 5 de altura e 8 de comprimento | [TESTAR] |
| Ataque do Hipocampo (`HoofSplash`) | Coice aos 0,30 s, com água | Tempo e lugar do arquivo da artista; cores e tamanho do efeito são [TESTAR] |
| Modelo da Sereia | asset 88323809407271, textura 137623662307032 | Enviado em 30/12/2026 |
| Tamanho da Sereia | 0,8 stud por unidade do Blender, 5,5 de altura | [TESTAR] |
| Ataque da Sereia (`MermaidSpin`) | Giro com a cauda aos 0,32 s | Tempo e lugar do arquivo da artista; cores e tamanho do efeito são [TESTAR] |
| Modelo do Megalodon | asset 123014096758576, textura 134332337275949 | Enviado em 30/12/2026 |
| Tamanho do Megalodon | 0,75 stud por unidade do Blender, 3,5 de altura e 7,5 de comprimento; solta uma névoa azul, como as chamas do arquivo | [TESTAR] |
| Ataque do Megalodon (`RuneBite`) | Mordida aos 0,30 s, com a energia das runas | Tempo e lugar do arquivo da artista; cores e tamanho do efeito são [TESTAR] |
| Modelo do Tritão | asset 117991237257333, textura 123997125866159 | Enviado em 30/12/2026 |
| Tamanho do Tritão | 0,85 stud por unidade do Blender, 5,5 de altura | [TESTAR] |
| Ataque do Tritão (`TridentThrust`) | Estocada do tridente aos 0,33 s | Tempo e lugar do arquivo da artista; cores e tamanho do efeito são [TESTAR] |
| Modelo do Dragão Aquático | asset 77278119877680, textura 79815677262572 | Enviado em 30/12/2026 |
| Tamanho do Dragão Aquático | 0,8 stud por unidade do Blender, 5 de altura e 6,5 de comprimento | [TESTAR] |
| Ataque do Dragão Aquático (`AbyssWhip`) | Chicotada da cauda aos 0,38 s | Tempo e lugar do arquivo da artista; cores e tamanho do efeito são [TESTAR] |
| Modelo do Leviatã | asset 124439131063523, textura 111011617308407 | Enviado em 30/12/2026 |
| Tamanho do Leviatã | 0,8 stud por unidade do Blender, 6 de altura e 7,5 de comprimento | [TESTAR] |
| Ataque do Leviatã (`LeviathanBite`) | Mordida aos 0,37 s, com água | Tempo e lugar do arquivo da artista; cores e tamanho do efeito são [TESTAR] |
| Modelo do Tanuki | asset 110213495337871, textura 107063290409901 | Enviado em 30/12/2026 |
| Tamanho do Tanuki | 0,85 stud por unidade do Blender, 4 de altura | [TESTAR] |
| Ataque do Tanuki (`PotSlam`) | A cauda bate no chão aos 0,48 s, com terra | Tempo e lugar do arquivo da artista; cores e tamanho do efeito são [TESTAR] |
| Modelo do Kappa | asset 127236602514554, textura 114625064523171 | Enviado em 30/12/2026 |
| Tamanho do Kappa | 1,1 studs por unidade do Blender, 4,3 de altura | [TESTAR] |
| Ataque do Kappa (`LeafSlap`) | Tapa com a vitória-régia aos 0,33 s, com água | Tempo e lugar do arquivo da artista; cores e tamanho do efeito são [TESTAR] |
| Modelo do Tengu | asset 126886753115268, textura 75287297083561 | Enviado em 30/12/2026 |
| Tamanho do Tengu | 0,8 stud por unidade do Blender, 4,5 de altura | [TESTAR] |
| Ataque do Tengu (`KaratePunch`) | Soco aos 0,30 s | Tempo e lugar do arquivo da artista; cores e tamanho do efeito são [TESTAR] |
| Modelo da Yuki-onna | asset 132780384593152, textura 86129440300602 | Enviado em 30/12/2026 |
| Tamanho da Yuki-onna | 0,9 stud por unidade do Blender, 5 de altura; solta flocos de neve | [TESTAR] |
| Ataque da Yuki-onna (`FrostBreath`) | Sopro de neve dos 0,12 s aos 0,52 s | Tempo e lugar do arquivo da artista; cores e tamanho do efeito são [TESTAR] |
| Modelo do Kirin | asset 101237937794296, textura 101009992080529 | Enviado em 30/12/2026 |
| Tamanho do Kirin | 0,85 stud por unidade do Blender, 5,5 de altura; solta fagulhas | [TESTAR] |
| Ataque do Kirin (`FireBreath`) | Sopro de fogo dos 0,05 s aos 0,30 s | Tempo e lugar do arquivo da artista; cores e tamanho do efeito são [TESTAR] |
| Modelo do Dragão Oriental | asset 86872080531693, textura 122577431438103 | Enviado em 30/12/2026 |
| Tamanho do Dragão Oriental | 0,9 stud por unidade do Blender, 6 de altura; solta névoa clara | [TESTAR] |
| Ataque do Dragão Oriental (`DragonWhip`) | Chicotada aos 0,43 s | Tempo e lugar do arquivo da artista; cores e tamanho do efeito são [TESTAR] |
| Modelo do Cervo Celestial (`Moonveil_Stag`) | asset 120979958337099, textura 76908177794964 | Enviado em 28/12/2026 |
| Tamanho do Cervo Celestial | 2,1 studs por unidade do Blender, 6,3 de altura com os chifres; 1,75x nas cenas | [TESTAR] |
| Ataque do Cervo Celestial (`AntlerCharge`) | Anel verde e folhas aos 0,29 s | [TESTAR] |
| Modelo do Ent Ancestral (guardião da região 1) | asset 122489434848513, textura 74677421394023 | Enviado em 28/12/2026 |
| Tamanho do Ent Ancestral | 5,73 studs por unidade do Blender (era 4,3), 20 de altura | Pedido do dono, 1,33x (30/12/2026) [TESTAR] |
| Cama do Ent Ancestral | Ninho de folhas, 7,7 studs de raio (`guardianNest` em `shared/Eggs/Forest`) | Pedido do dono; os outros guardiões ainda não têm |
| Nome dos guardiões (`NameTagConfig`) | 2,6 studs de altura, visível a até 150 studs; cores por região em `guardians` | [TESTAR] |
| Parada do Ent Ancestral depois do golpe (`attackSeconds`) | 0,6 s | [TESTAR] Para a animação do golpe terminar |
| Passada do Ent Ancestral (`GuardianView`) | Ritmo da artista a 37 studs/s, de 0,8x a 1,7x | [TESTAR] |
| Golpe do Ent Ancestral (`RootSlam`) | Caminho das folhas vem da animação; o anel de terra é nosso | O anel é [TESTAR] |
| Modelo do Minotauro (guardião da região 2) | asset 105972336876193, textura 97570903136172 | Enviado em 29/12/2026 |
| Tamanho do Minotauro | 6,73 studs por unidade do Blender (era 5,05), 20 de altura | Pedido do dono, 1,33x (30/12/2026) [TESTAR] |
| Parada do Minotauro depois do golpe (`attackSeconds`) | 0,6 s, a mesma do Ent Ancestral | [TESTAR] Antes, com o modelo de blocos, não parava |
| Passada do Minotauro (`GuardianView`) | Ritmo da artista a 32 studs/s correndo e a 40 na investida, de 0,8x a 1,7x | [TESTAR] |
| Preparo da investida do Minotauro | A animação de 1,83 s toca em 1 s, o tempo do aviso (`warningSeconds`) | O aviso não mudou |
| Modelos dos guardiões das regiões 3 a 7 | Ciclope 136802293907646, Kraken 90668156225929, Jörmungandr 131643132224681, Esfinge 95547746877917, Oni 134318384425950 | Enviados em 30/12/2026 |
| Tamanho deles, em studs por unidade do Blender | Ciclope 4,89 (1,5x); Kraken 7 (2x); Jörmungandr 4,52 (2x); Esfinge 6,4 (2x); Oni 3,7 (2x) | Pedido do dono (30/12/2026) [TESTAR] |
| Alcance do golpe por região (`hitDistances`) | 7; 7; 7,5; 10; 15; 10; 10 (era 5 em todas) | Acompanha o tamanho de cada um [TESTAR] |
| Folga do guardião até as bordas do corredor | 5 (era 3) | Menor que o menor alcance |
| Largura da investida do Minotauro | 8 (era 6) | Acompanha o tamanho dele [TESTAR] |
| Distância do guardião ao caixote | 42 (era 28) | Os ovos ficaram mais longe [TESTAR] |
| Golpes deles (`Strikes`) | `ClubSlam`, `KrakenSlam`, `SerpentBite`, `SphinxPaw`, `KanaboSlam` | O tempo é da artista; os efeitos são [TESTAR] |
| Chifrada do Minotauro (`HornGore`) e poeira dos cascos | Anel laranja e poeira na ponta dos chifres; poeira na investida e ao raspar o chão | [TESTAR] Os efeitos são nossos |
| Tamanho da criatura que segue o jogador (`FollowerConfig.scale`) | 0,8 do tamanho no slot (era 0,6); a distância do ataque cresce junto | Testadores, pedido do dono (30/12/2026) [TESTAR] |
| Distância extra ao atacar (`attackGap`), medida com a escala 0,6 | Centauro 0,8; Basilisco 3; Mantícora e Grifo 2,4; Pégaso 1,5; Unicórnio 0,8; Cervo Celestial 1,4; Sátiro e Quimera 0,9; Harpia 0,4; Cérbero 1,6; Hidra 2,8; Medusa 0,8; Hipocampo 2,4; Sereia 0,9; Megalodon 2; Tritão 2,4; Dragão Aquático 4,5; Leviatã 2,9; Tanuki 2; Kappa 3; Tengu 0,6; Yuki-onna 2,2; Kirin 1,6; Dragão Oriental 3 | [TESTAR] Para o golpe não sair dentro do caixote |
| Transparência das asas | 0,1 | Arquivo da artista |
| Cor e brilho do modificador na textura (`ModifierLookConfig`) | `textureTint`, `glowColor` e `glowStrength` | [TESTAR] |

## Cenário da artista (`SceneryConfig`)

| Parâmetro | Valor | Origem |
|---|---|---|
| Lojas, slots, 6 templos e 7 esteiras | 17 modelos; os números estão em `SceneryConfig.assets` | Enviados em 27/12/2026 |
| Tamanho | 1 unidade do Blender = 1 stud | Arquivo da artista |
| Lado do templo que tapa a câmera | 80% transparente, em 0,2 s | [TESTAR] |
| Lona da esteira | 3 studs/s vazia, 14 com alguém correndo | [TESTAR] |
| Animações das esteiras (`TreadmillMotionConfig`) | ciclo de 2,5 s, o do arquivo da artista; 2x mais rápidas com alguém correndo; paradas a mais de 170 studs da câmera | [TESTAR] |
| Lugar dos slots | no comprimento, o do arquivo × 1,5, por estágio; na largura, 10,8 do meio (`slotSideOffset`), perto das colunas: 13 studs livres no tapete | Pedido do dono (30/12/2026) [TESTAR] |
| Tamanho dos slots (`slotScale`) | 1,4x o da artista: 8,4 studs (eram 6), com a criatura e o ovo 1,4x maiores juntos. Entre dois slots sobram uns 6 studs (eram uns 9); com o passe, de 0,2 (templos 1 e 2) a 4. Mais que 1,4x, o templo inicial não cabe com o passe. A mão e a seguidora não mudam | Pedido do dono (30/12/2026) [TESTAR] |
| Espaço mínimo entre slots com o passe | 6,2 de centro a centro | Provisório |
| Imagem da grama da zona segura | 105130767125228, repetida a cada 40 studs | Molde da artista [TESTAR] |
| Penhascos (degraus) | `CliffConfig`: topos em 13, 29 e 41 studs, recuos de 0, 6 e 13, para fora do mapa | Pedido do dono [TESTAR] |
| Cascatas da praça | X = -122 e 148, 10 studs de largura | [TESTAR] |
| Cores, chão e plantas de cada lugar | `Config/Places`, um arquivo por lugar, em `cliff` | Vídeo de referência do dono [TESTAR] |
| Pedras da praça | 20 grupos (eram 46), 5x o tamanho do molde | Abre espaço para o cenário vivo [TESTAR] |
| Enfeites, bichos e céu | `Config/Places`, um arquivo por lugar | Vídeo de referência do dono [TESTAR] |
| Alcance do cenário vivo (`LifeConfig`) | bichos e partículas a até 130 studs da região; enfeites pequenos a até 190 | [TESTAR] |
| Aparelho lento (`LifeConfig`) | abaixo de 40 quadros por segundo, os bichos se mexem 24 vezes por segundo; abaixo de 24, 12 vezes; tenta de novo o completo após 15 s | [TESTAR] |
| Brilho de chamas, cristais e luzes | 1 | [TESTAR] |
| Distância da lona para subir na esteira | 1,2 stud | [TESTAR] |
| Velocidade da animação de corrida | 1,1x | [TESTAR] |

**Multiplicador de dinheiro na tela (`MultiplierLookConfig`), 29/12/2026**

| De onde vem | Valor |
|---|---|
| Rebirth 1 / 2 / 3 | x2 / x4 / x8 |
| Amuleto de Dinheiro | x1,25 a x2,5 |
| Passe 2x Dinheiro, ou o teste do Cervo Celestial (nunca os dois) | x2 |
| Amigo no servidor | x1,1 |
| Bônus de 2x com tempo | x2 |
| Festa do Servidor | x2; com o bônus de 2x, os dois juntos dão x3 |
| **Máximo, tudo junto** | **x105,6** (aparece x106) |

Cores do selo: branco até 3, amarelo de 3, laranja de 6, vermelho de 12, rosa de 24, roxo de 48 e arco-íris só no máximo [TESTAR].

Aura da esteira (`AuraConfig`): as chamas são desenhadas 3 studs atrás do corpo, 45% transparentes no ponto mais forte, para a skin aparecer [TESTAR].

## 14. Pontos para observar no teste

1. **O Ent só alcança quem para ou erra o caminho.** Todos começam com 5 de Velocidade, que já é o requisito da região 1. Isso garante a primeira fuga para quem continua correndo.
2. **Ovos das últimas regiões demoram.** Para testá-los no Studio, use `hatchSlot` (`Comandos_de_Teste.md`).

Animações do personagem (`AnimationConfig`), 27/12/2026: corrida 616117076, caminhada 616122287, pulo 18537367238, queda 616108001 e parado 18537376492 e 18537371272, todas oficiais do Roblox. Golpes do bastão de 0,36 a 0,58 s, mais 0,22 s para voltar; travada de 0,07 s ao acertar [TESTAR].

Cena de entrada (`EntranceConfig`), 27/12/2026: cerca de 12 s (`seconds`, uma duração por parte), rasgo de 120 x 62 studs a 92 studs de altura, céu do paraíso 300 studs atrás dele, mão de Zeus em escala 1,4, queda de 1,1 s, 2 s de pose enquanto a energia sai do corpo, explosão de 34 studs, marca preta de 17 studs que fica 9 s e some em 4 s [TESTAR]. Sons (`entrance*`, em `SoundConfig`): harpa da APM Music e efeitos da Pro Sound Effects. Em 28/12/2026, a pedido dos testadores, os efeitos baixaram para 30% a 58% do volume (valem também nas cenas da Fúria e do Eclipse), e a câmera passou a mostrar o rasgo inteiro: chega só até 86 studs dele, com campo de visão fixo de 70.

## Placas de upgrade e botão de coletar (31/12/2026)

| O quê | Valor | De onde veio |
|---|---|---|
| Placa da esteira | X -21,7 e Z -23 na base (era -21 e -21,5) | Pedido do dono: mais para a frente |
| Placa do templo | 2,1 studs mais alta (`TEMPLE_SIGN_LIFT`) | Pedido do dono: os arbustos entravam nela |
| Botão de coletar | 3 studs mais para a frente (`COLLECT_OFFSET`) | Pedido do dono: longe da placa |
| Texto do botão de coletar | altura 11,4 (era 9,8) | Para não tapar a placa mais alta |
| Modelos `templo1` a `templo6` | assets novos em `SceneryConfig` | Enviados em 31/12/2026 |
