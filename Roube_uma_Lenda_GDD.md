# Roube uma Lenda — Game Design Document

**Plataforma:** Roblox · **Jogadores por servidor:** 7 · **Status:** MVP jogável com as 7 regiões, mais tutorial, Índice, recompensas, Diário, placares, caixotes, ganho offline, chefe, rebirth e compras com Robux; próximos sistemas em `Fase3_Plano.md`

**Legenda:** texto sem marca é decisão fechada · **[TESTAR]** valor de exemplo, precisa de balanceamento · **[PROPOSTA]** sugestão ainda não aprovada · **[DECIDIR]** em aberto · **[FASE 3]** decidido, mas ainda não está no jogo (etapas em `Fase3_Plano.md`)

---

## 1. Visão geral

**O jogo em duas frases:** roube ovos de guardiões lendários, fuja até a zona segura e choque criaturas que geram dinheiro no seu templo. Use o dinheiro e a velocidade conquistados para alcançar regiões mais perigosas e lendas mais valiosas.

### Pilares
- **Tensão na fuga:** cada guardião persegue de um jeito próprio e outros jogadores podem derrubar você.
- **Coleção:** criaturas de várias mitologias, com raridades, qualidades e modificadores.
- **Progressão visível:** o templo fica mais bonito, o jogador fica mais rápido e a renda cresce.
- **Encontro coletivo:** um chefe gigante que o servidor enfrenta junto.

### Identidade
O tema central é **mitologia e fantasia**. Ícones conhecidos de terror e cultura popular aparecem como **criaturas especiais** dentro de algumas regiões, nunca como tema de uma região inteira.

## 2. Loop principal

1. Entrar no corredor e escolher uma região.
2. Roubar um ovo, o que acorda o guardião.
3. Fugir até a zona segura.
4. Colocar o ovo no templo, esperar e chocar.
5. Coletar o dinheiro gerado pelas criaturas.
6. Melhorar o templo e a esteira.
7. Treinar velocidade e avançar para a próxima região.

## 3. Mundo

### Spawn (zona segura)
- Praça retangular com **7 templos** lado a lado, um no meio e três de cada lado, de frente para o corredor, um por jogador. O jogador nasce em frente ao seu.
- Cada base tem templo, slots, esteira e botão verde de coleta. O jogador nasce no círculo do pátio, entre a esteira e o botão.
- **Destaque:** na frente do pátio, do lado do botão de coleta (à direita de quem sai do templo), um slot roxo sem número mostra a criatura de **maior sorte** do dono, com o título "Maior sorte" (a de maior "1 em X", de qualquer região, do templo ou da mochila), com o mesmo texto dos slots. É só para ver: ninguém interage com ela. As exclusivas, que não têm a ver com sorte, nunca aparecem ali.
- **Ovo de presente dos novatos:** do outro lado (à esquerda de quem sai do templo), um pedestal com um **ovo Mítico Divino** da região a que o jogador já chegou. O ovo muda conforme ele chega a outras regiões; vale a região da hora em que ele pega. Em cima, o tempo que falta para 24 horas desde a primeira entrada, contadas também fora do jogo, e o texto "Volte amanhã" com as letras em onda. Antes disso dá para ver, mas não para pegar. Depois, o texto vira "Pegue seu ovo!". Só uma vez: o pedestal some e nunca mais aparece. Quem já tinha terminado o tutorial antes desta novidade não o recebe.
- **O templo muda de aparência a cada upgrade de slots:** são 6, de ruína a templo grego de mármore.
- **O templo nunca segura a câmera:** o lado que fica entre ela e o jogador (colunas, paredes ou telhado) fica transparente.
- Perto da entrada do corredor fica a loja do spawn. Ao lado dela ficam a **loja de amuletos** e a **máquina de fusão**. A loja é uma barraca medieval; a de amuletos, uma barraca de rituais. Na frente de cada uma há um **aro brilhante** no chão: entrar nele abre a loja, e sair (ou o X) fecha. Não há tecla.
- Na linha da zona segura, no meio, está escrito **ZONA SEGURA** no chão, em uma moldura grega. O texto é fixo, para ser lido da praça.
- **O idioma de origem do jogo é o inglês:** todos os textos da tela são escritos em inglês e traduzidos pelo Roblox. Se uma tradução falhar, aparece o inglês. Este documento usa os nomes em português.
- **Nenhum modelo 3D tem texto em português:** ele não pode ser traduzido. O que é essencial está em inglês (máquina de fusão, nome do templo), e o nome de cada loja é um texto do jogo, acima dela.
- Do outro lado da entrada ficam o quadro de Velocidade e, na frente dele, o pódio dos três maiores velocistas (seção 12).
- A foto e o nome do dono ficam na fachada da base ocupada, para todos verem. Sem dono, não aparece nada.
- O chão é de grama com flores e pedras azuis, conforme o molde da artista. As paredes são penhascos de terra em três degraus, com grama pendurada, árvores, arbustos, pedras e duas cascatas. No corredor, cada região tem os seus penhascos, com cores e plantas próprias.
- Uma linha no chão separa o spawn do corredor.
- Ninguém pode roubar nada de ninguém aqui, e os templos nunca podem ser roubados.

### Corredor
- Um corredor gigante com as regiões em sequência, cada uma com tema próprio.
- Os ovos ficam no final de cada região, alternando entre o lado esquerdo e o direito.
- O guardião dorme atrás dos ovos, que ficam em um arco aberto na frente dele, virado para quem chega, para nenhum ovo esconder o outro. Atrás dele não há ovos.
- Caixotes caem do céu nas regiões (seção 11).

### Cenário vivo
Só visual: não colide, não dá prêmio e não muda a fuga. Os enfeites ficam nas laterais, e o meio do corredor fica livre.

- **Zona segura:** coelhos que fogem do jogador, pombas, cisnes, pavão e o carneiro dourado; fontes, lagos, jardins, Zeus no trono e postes que acendem ao anoitecer.
- **Floresta Encantada:** cervos, sapos, borboletas, vaga-lumes e um alce do tamanho de um morro; moinhos, cogumelos gigantes, cachoeira e folhas caindo.
- **Labirinto de Creta:** cabras, corujas, andorinhas, abelhas e o voo de Dédalo e Ícaro; palácios e bustos de touro.
- **Forja Vulcânica:** caranguejos de magma, peixes de lava, aves do Estínfalo e a tartaruga-vulcão; vulcões que cospem fogo e rios de lava.
- **Atlântida:** golfinhos, águas-vivas de neon, cardumes, gaivotas, tartarugas e arraia; piscinas e templos.
- **Reinos Nórdicos:** corvos, focas, ursos-polares, narvais e Sleipnir com a aurora; castelos e barcos vikings.
- **Deserto Egípcio:** camelos, hipopótamo azul, suricatos, falcões e a Barca de Rá; pirâmides, Anúbis e oásis.
- **Floresta dos Yokais:** dragão Ryūjin, carpas, garças, macacos e lanternas flutuantes; torii gigante, pagodes e lagos.
- **Céu:** bando de gansos, pégasos, arraias, a baleia Ceto com o filhote e, à noite, meteoros e constelações.

### Arena do chefe
- Fica longe do mapa principal. Só se chega nela pelo teleporte do evento (seção 10).
- Ninguém pode usar o bastão contra outro jogador lá.

### Tempo de percurso
| Meta                                               | Valor                          |
| -------------------------------------------------- | ------------------------------ |
| Ida e volta à última região, com a Velocidade adequada     | cerca de 20 segundos **[TESTAR]** |
| Limite máximo aceitável                            | 2 minutos **[TESTAR]**         |

O comprimento do corredor e o movimento de cada Velocidade devem ser calibrados juntos para cumprir essa meta.

## 4. Ovos

### Regras
- Cada região tem **6 ovos**.
- A aparência do ovo indica **bioma e raridade**. Ele nunca revela a criatura.
- Cada região tem o seu ovo e o seu ninho, no tema dela. O ninho é igual para todos os ovos da região. A cada raridade o ovo fica maior, mais enfeitado e com mais aura, do Comum simples ao Mítico absurdo. Pedras na cor da raridade, iguais em todas as regiões, ajudam a reconhecê-la.
- A raridade do ovo é só a **chance**: a criatura pode vir pior ou melhor que ele ("O que sai de cada ovo", abaixo), sempre daquele bioma. Entre as da mesma raridade, a chance é igual.
- Para pegar um ovo, no ninho ou caído no chão, o jogador segura o botão por **1,5 s**.
- Durante a fuga, o jogador carrega **um ovo roubado por vez**, na mão.
- Ao entrar na zona segura, o ovo vai para o **inventário padrão do Roblox** (a mochila). Não existe uma tela de inventário própria.
- **Barra de itens:** fica embaixo, no lugar da do Roblox. Cada item mostra a sua foto na cor da raridade, e o nome aparece ao pegá-lo na mão. O que não cabe fica em uma grade, aberta pelo botão "+N".
- Para usar um ovo ou uma criatura do inventário, o jogador o equipa na mão e chega perto de um slot do templo. Aparece a opção de **colocar**, se o slot estiver vazio, ou de **substituir**, se houver uma criatura nele. Colocar é um toque; substituir e guardar exigem **segurar o botão**. Um ovo que ainda está chocando não pode ser substituído.
- **Teclas no slot:** cada tecla faz sempre a mesma coisa, porque muitas crianças não leem o aviso. **E** = o item do slot: colocar, rachar o ovo quando está pronto, substituir ou, com a mão vazia, guardar a criatura na mochila. **F** = seguir ou parar de seguir.
- Os ovos só reaparecem quando cai a noite.

### Raridades
| Raridade | Multiplicador de renda **[TESTAR]** | Chance do ovo no ninho **[TESTAR]** |
|---|---|---|
| Comum | 1 | 48% |
| Incomum | 1,5 | 25% |
| Raro | 2 | 15% |
| Épico | 3,5 | 7% |
| Lendário | 5 | 4% |
| Mítico | 8 | 1% |

### O que sai de cada ovo **[TESTAR]**
Mais generoso nas primeiras regiões e mais difícil nas últimas, até um teto. O ovo do tutorial (Comum) e o de presente (Mítico) dão sempre a própria raridade, e uma criatura dada como prêmio também.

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

- **Quadro do ovo:** só enquanto o mouse está em cima dele na barra de itens, ou, no celular, por 5 segundos ao pegá-lo na mão, aparecem as chances e o tempo para abrir.

### Tempo para chocar **[TESTAR]**
Depende da região e da raridade: rápido no começo, para o jogador novo não desistir, e longo no fim.

| Região | Comum | Incomum | Raro | Épico | Lendário | Mítico (máximo) |
|---|---|---|---|---|---|---|
| 1 | 10 s | 15 s | 20 s | 30 s | 45 s | 1 min |
| 2 | 15 s | 30 s | 45 s | 1 min 30 s | 2 min | 3 min |
| 3 | 30 s | 1 min | 2 min | 4 min | 5 min | 8 min |
| 4 | 1 min | 2 min | 4 min | 8 min | 12 min | 20 min |
| 5 | 2 min | 4 min | 8 min | 15 min | 30 min | 45 min |
| 6 | 3 min | 6 min | 15 min | 30 min | 1 h | 1 h 30 min |
| 7 | 5 min | 10 min | 30 min | 1 h | 2 h | 3 h |

Os modificadores aumentam o tempo, mas nunca além do máximo da região. O choque continua com o jogador fora.

### Modificadores
Atributos especiais que aparecem em poucos ovos. Não criam criaturas novas: **multiplicam** a renda e alteram o tempo de choque. O ovo já mostra o mesmo efeito da criatura. Cada um é mais especial que o anterior **[TESTAR]**:
- **Secreto:** tom azul-noite, fumaça escura e pequenas faíscas.
- **Diamante:** azul-gelo brilhante, com contorno, luz fraca e faíscas.
- **Cósmico:** contorno, brilho e luz que mudam entre roxo, rosa e azul, com faíscas e névoa coloridas.
- **Divino:** dourado, com auréola, a luz mais forte e muitas faíscas douradas.

| Modificador | Multiplicador da renda **[TESTAR]** | Chance **[TESTAR]** |
| ----------- | ------------------------- | ------------------- |
| Secreto     | 2x                        | 10%                 |
| Diamante    | 3x                        | 5%                  |
| Cósmico     | 5x                        | 2%                  |
| Divino      | 10x                       | 0,5%                |

**Máquina de fusão:** fica ao lado da loja de amuletos.
- Duas criaturas iguais, com o mesmo modificador, viram uma com o próximo: Nenhum → Secreto → Diamante → Cósmico → Divino. Um Divino custa 16 criaturas iguais sem modificador.
- Valem as da mochila e as dos slots. É de graça, e a nova fica com a melhor qualidade das duas.
- A nova vai sempre para a **mão do jogador**, mesmo que as duas estivessem em slots, que ficam vazios. Se uma delas seguia o jogador, deixa de seguir. Com as duas em slots e a mochila cheia, a fusão é recusada.
- A janela junta as criaturas iguais, propõe a de melhor com a de pior qualidade e mostra o resultado e as rendas antes de confirmar. As criaturas exclusivas não podem ser fundidas.
- Ao fundir, a janela se limpa e mostra a cena: as fotos das duas tremem com um som cada vez mais agudo, se batem e viram a nova, com partículas, o nome, a chance subindo de 1 até a dela e um elogio conforme o modificador. Depois de 2 segundos, a lista volta com a criatura nova no alto. Um toque adianta a cena.
- Fundir é uma escolha. Por slot sempre rende mais, mas as duas somadas às vezes rendiam mais: dois Secretos somam 4x e viram um Diamante de 3x.

### Qualidade
Sorteada quando o ovo racha.

| Qualidade | Multiplicador da renda **[TESTAR]** | Chance **[TESTAR]** |
| --------- | ------------------------- | ------------------- |
| Normal    | 1x                        | 50%                 |
| Bom       | 1,25x                     | 30%                 |
| Ótimo     | 1,5x                      | 13%                 |
| Perfeito  | 2x                        | 5%                  |
| Imaculado | 4x                        | 2%                  |

- **Garantia de sorte:** a cada **10 ovos abertos**, o décimo vem **Ótimo, Perfeito ou Imaculado**. A cada ovo, uma barra desce do alto da tela, sobe um passo e mostra quantos faltam. No décimo, a roleta passa só por essas três. Criaturas dadas como prêmio não contam.

### Cálculo da renda
Tudo **se multiplica**, porque modificadores e qualidades são difíceis de conseguir e precisam valer a pena:

> Renda por segundo = Base do bioma × raridade × modificador × qualidade

Exemplo: base 10/s, Raro (2x), Diamante (3x) e Ótimo (1,5x) = 10 × 2 × 3 × 1,5 = **90/s**.

Renda na região 1, com qualidade Normal (multiplicar pela qualidade, e por 5 a cada região seguinte):

| Raridade | Nenhum | Secreto | Diamante | Cósmico | Divino |
|---|---|---|---|---|---|
| Comum | 10 | 20 | 30 | 50 | 100 |
| Incomum | 15 | 30 | 45 | 75 | 150 |
| Raro | 20 | 40 | 60 | 100 | 200 |
| Épico | 35 | 70 | 105 | 175 | 350 |
| Lendário | 50 | 100 | 150 | 250 | 500 |
| Mítico | 80 | 160 | 240 | 400 | 800 |

A base de cada bioma é **5 vezes** a do anterior, começando em 10/s **[TESTAR]**. Os multiplicadores são os mesmos em todos.

### Chocar

1. O ovo fica no slot durante o tempo de choque.
2. Quando pronto, um **"Pronto!"** grande pulsa em cima dele, e o jogador precisa ir até ele e interagir.
3. O ovo racha (abaixo), e a criatura salta do slot e gira, enquanto a **chance dela** sobe de "1 em 1" até o valor real, ainda sem a qualidade.
4. A câmera dá zoom na criatura e uma **roleta de qualidade** aparece ao lado, com uma ilustração por qualidade (ruínas, louros, nuvens, asas douradas e cristais) e o multiplicador da renda. Dá para pular. Uma moldura dourada fica aberta enquanto a roleta gira e fecha de uma vez na qualidade sorteada, com um "tchim". O resultado mostra a chance da qualidade e tem anéis, confetes e um elogio, maiores nas qualidades raras.
5. A criatura volta para o slot. Só quem chocou vê a revelação.
6. Se for nova, a criatura entra no Índice e libera uma recompensa, resgatada na tela do Índice.

**O ovo racha** antes de a criatura sair, com uma animação por raridade, igual em todas as regiões e cada uma mais absurda que a anterior **[TESTAR]**:
- **Comum:** três bicadas de dentro, a tampa cai e a casca desmorona.
- **Incomum:** quica cada vez mais alto, a tampa estoura como uma rolha e a casca abre em pétalas.
- **Raro:** gira como um pião, e a casca se desenrola em um redemoinho.
- **Épico:** raios abrem a casca no ar, um buraco negro suga tudo e tudo volta em uma explosão.
- **Lendário:** vira ouro, solta feixes de sol, é atingido por três raios do céu e termina em fogos de artifício.
- **Mítico:** três batidas de coração, a explosão congela no ar, os pedaços viram uma fênix, que bate as asas, se fecha e explode.

A animação nunca dá pista da criatura nem da qualidade.

As chances de cada ovo ficam no quadro dele. A tela com todas as probabilidades (raridade, modificador e qualidade) está pronta, mas **desligada**, por decisão do dono.

## 5. Guardiões

### Perseguição
- Há **um guardião por região**, que acorda quando um ovo é roubado.
- Ele persegue um jogador por vez. Outros podem roubar enquanto ele está ocupado.
- Ele só persegue quem está com um ovo na mão. Se o ovo cai, ele não fica esperando: vai atrás de outro ladrão ou volta ao ninho.
- Ao terminar, volta rapidamente ao ninho e vai atrás do próximo ladrão.
- Se o próximo ladrão já estiver longe, o guardião acelera até ficar um pouco atrás dele, deixando chance de fuga.
- Quando o jogador chega à zona segura, o guardião desiste e o ovo é dele.

### O que acontece ao ser atingido
| Situação                              | Resultado                                                                                           |
| ------------------------------------- | --------------------------------------------------------------------------------------------------- |
| Primeiro golpe (ataque ou habilidade) | Empurrão curto e queda. O ovo fica no chão com um contador de 10 s e o jogador se levanta praticamente no mesmo lugar. O guardião vai atrás de outro ladrão ou volta ao ninho. |
| Recuperou o ovo | A fuga continua. O guardião volta a persegui-lo e avança quase instantaneamente até um pouco atrás dele. Se estiver atrás de outro ladrão, termina essa perseguição antes. |
| Segundo golpe do guardião | O mesmo empurrão e queda do primeiro. O ovo volta ao ninho e o guardião retorna rapidamente. |
| Contador chega a zero                 | O ovo volta ao ninho.                                                                               |

A contagem de golpes zera quando o ovo volta ao ninho ou muda de dono. Golpes de bastão não contam.

### Habilidades
| Região | Guardião | Habilidade |
|---|---|---|
| 1 | Ent Ancestral | Nenhuma. É a região de aprendizado: o jogador só precisa aprender a roubar e fugir. |
| 2 | Minotauro | Investida em linha reta, mais rápida que o normal e sem fazer curvas. O jogador desvia para o lado. Uma faixa com setas vermelhas que correm para a frente mostra o caminho 1 s antes, e ela acerta até quem atingiu o requisito, se não desviar. |
| 3 | Ciclope | A cada 3,5 s, sem parar de correr, ele arranca um punhado de pedras do chão, ergue acima da cabeça e arremessa. Elas saem da mão dele e voam até o lugar onde caem, com o dobro do tamanho do jogador, espalhadas ao acaso em volta dele e um pouco à frente. Círculos vermelhos no chão avisam 1 s antes, e uma delas sempre mira onde ele vai estar se continuar reto. As pedras quebram ao bater no chão. Ser atingido conta como um golpe do guardião. O Ciclope continua correndo enquanto arremessa. |
| 4 | Kraken | Persegue enquanto 3 a 5 tentáculos por vez brotam do chão à frente do jogador, em lugares aleatórios. Círculos vermelhos avisam 1 s antes, e os tentáculos ficam 3 s. Encostar em um faz ele agarrar o jogador, que fica erguido dentro da volta do tentáculo por 1,5 s e depois é solto, sem contar como golpe: o golpe só vem se o Kraken alcançar. |
| 5 | Jörmungandr | A cada 4 s, cospe veneno, que forma uma linha de poças atravessando o caminho do jogador. Círculos vermelhos avisam 1 s antes, e as poças ficam 4 s. Cada linha tem uma abertura, e a posição das poças e da abertura é sempre aleatória. As poças são largas: quem corre reto quase sempre é pego. O jogador pula por cima da linha ou passa pela abertura. Pisar em uma poça conta como um golpe do guardião. |
| 6 | Esfinge | A cada 5 s, três portais aparecem lado a lado na frente do jogador, no caminho da saída: um azul e dois vermelhos, com o azul em posição sorteada. Passar pelo azul é seguro. Passar por um vermelho causa knockback e conta como um golpe do guardião. Um **muro de pedra** fecha o resto do corredor, de parede a parede: dá para atravessá-lo, mas conta como um golpe na hora, igual ao portal vermelho, para ninguém achar que os portais são opcionais (decisão do dono, 01/01/2027). Se ele demorar, a Esfinge salta sobre ele, o que também conta como golpe. |
| 7 | Oni | **Desfile dos Cem Demônios:** invoca um exército de yokais (almas penadas, lanternas e guarda-chuvas assombrados), que repete dois ataques até o fim da fuga. **Círculo:** eles cercam o jogador e correm junto com ele por 1,5 s, sem acertar; então o círculo se solta dele, fica vermelho e fecha em 2 s, ainda avançando para a saída na metade da velocidade do jogador, para dar tempo de reagir. Só há uma abertura, sempre para um lado e marcada por uma faixa azul-clara no chão; perto de uma parede ela troca para o lado livre, para haver sempre uma saída, e sair por qualquer outro ponto ou ficar dentro conta como um golpe. **Emboscada:** pouco depois, yokais brotam do chão em 4 ondas, com círculos vermelhos avisando 1,1 s antes; um deles sempre onde o jogador vai estar se correr reto. É de propósito o ataque mais difícil do jogo **[TESTAR]**. |

Toda habilidade deve ter um aviso visual e sonoro antes de acertar, para o erro parecer justo. 

## 6. Velocidade

A **Velocidade** vem da esteira e das recompensas e faz duas coisas:

| Efeito | De onde vem | Para que serve |
|---|---|---|
| **Movimento** | Só a Velocidade do jogador | Quanto o personagem anda de verdade: de 1x no começo a 5x na última região, que é o máximo. |
| **Velocidade contra os guardiões** | Velocidade do jogador × criatura que está seguindo | Define se o guardião é mais rápido ou mais lento que o jogador na fuga. |

**Dentro dos templos**, da escada ao fundo, todos andam a 1x, para ninguém ficar desenfreado lá.

A criatura seguidora **não** muda o andar. A tela mostra a Velocidade já multiplicada, em laranja, e ao lado, menor e em branco, a que sobra sem ela: "6M (600K)". Sem seguidora, só a Velocidade, em branco. O multiplicador vem só da renda da criatura, como o dano: **a que mais rende é a melhor em tudo** (decisão do dono, 01/01/2027; antes, a mais rápida podia não ser a mais forte). Raridade, modificador e qualidade contam. Vai de x1.2 (Fada) a x10 (Dragão Oriental, e quem render mais que ele).

### Regra da perseguição
- O guardião não tem uma velocidade fixa: cada um exige um **requisito de Velocidade**, comparado com a Velocidade já multiplicada pela criatura.
- Uma placa em cada região, no meio do lado oposto ao do guardião e longe da parede, mostra o requisito dele, com um ícone de tênis e uma moldura no estilo da região: **verde** para quem já tem a Velocidade, contando a criatura, e **vermelho**, com cadeado, para quem não tem. Cada jogador vê a sua cor. Não tapa os ovos, e nenhum caixote cai na frente dela.
- **Atingiu o requisito:** o guardião corre um pouco mais devagar que o jogador. Não alcança quem continua fugindo, mas alcança e golpeia quem para ou perde tempo.
- **Abaixo do requisito:** o guardião se aproxima, e quanto maior a diferença, mais rápido ele chega.

Calcular a velocidade do guardião em relação à velocidade de movimento atual do jogador. Assim andar mais rápido encurta o percurso, e quem decide a perseguição continua sendo o requisito.

### Valores de referência **[TESTAR]**
| Região | Requisito | Velocidade do jogador ao chegar (com uma criatura Incomum da região anterior) | Movimento | Criatura da região: Comum a Mítica |
|---|---|---|---|---|
| 1 | 5 | 5 | 1x | x1.2 a x2 |
| 2 | 300 | 230 | 1,5x | x1.5 a x2.5 |
| 3 | 1.800 | 1.060 | 2x | x2 a x3.3 |
| 4 | 12.500 | 5.700 | 2,8x | x2.6 a x4.3 |
| 5 | 90.000 | 31.000 | 3,5x | x3.4 a x5.7 |
| 6 | 550.000 | 149.000 | 4,3x | x4.5 a x7.5 |
| 7 | 3.500.000 | 700.000 | 5x | x6 a x10 |

### Esteira
- Cada base tem uma. Em cima dela, o jogador ganha Velocidade por segundo.
- **As esteiras têm vida própria:** a lona rola devagar mesmo vazia, e cada modelo tem as suas animações (a gárgula e o unicórnio batem as asas, o dragão mexe a cabeça, o relógio e as engrenagens giram). Com alguém correndo, tudo acelera e saem partículas da lona.
- **Quem chega perto sobe sozinho** e corre no lugar, de frente para o corredor, sem parar. Para sair, há um **botão "Sair"** na tela, que faz o personagem pular para fora, ou basta **andar por um instante**. Pular é o toque do jogo de ritmo; no modo automático, também sai.
- Pode ser usada AFK.
- Cada um dos 7 níveis tem o próprio modelo: madeira, ouro, diamante, vulcânica, arco-íris, dragão de jade e galáxia.
- **Ganho visível:** quem corre vê a Velocidade saltar do corpo em números que, somados, dão o ganho real. Uma placa em cima da esteira mostra o ganho por segundo e o bônus ativo. Quanto maior o ganho, mais bonito o texto, nas cores das raridades. Só o dono vê.
- **Jogo de ritmo** (substituiu as bolhas de 2x): enquanto o jogador corre, tênis caem por uma linha branca até uma moldura vazada, um pouco abaixo do meio da tela. Ele aperta espaço, F, clica ou toca na tela quando o tênis entra na moldura.
  - Cada acerto toca uma nota e enche a **barra de perfeição**, em pé ao lado: Bom (1,2x), Craque (1,5x), Perfeito (2x), Perfeitíssimo (3x) e **Divino (5x)**. Acertando sem parar, chega-se ao Divino em uns 30 segundos.
  - O ritmo acelera com a barra, até um limite. Um erro tira só um pouco dela e deixa o ritmo mais calmo: o objetivo é manter o jogador no ritmo, não fazê-lo perder.
  - **Aura:** o corpo de quem joga pega fogo, e todos veem. Cresce a cada nível: fogo pequeno, fogo no corpo todo, fogo roxo, fogo rosa com raios e, no Divino, fogo dourado com feixes de luz e auréola. O fogo fica atrás do corpo: a skin sempre aparece.
  - Quem não aperta nada treina normalmente, sem avisos de erro. Fora da esteira, a barra zera.
- **Modo automático:** um botão desliga o jogo de ritmo. Nada mais cai na tela, e o ganho é sempre **1x** **[TESTAR]**. O mesmo botão volta para o jogo, que vai até 5x. Quem erra vários seguidos sem apertar nada vê o botão pulsar.
- Upgrades aumentam o ganho por segundo. São comprados em uma **placa com botão ao lado da esteira**.
- Tempo de esteira até cada região, com o nível feito para ela e sem o jogo de ritmo **[TESTAR]**: 3 min até a região 3, 8 min até a 4, 22 min até a 5, 40 min até a 6 e 1 h até a 7.

## 7. Disputa entre jogadores

- O jogador tem um **bastão** para derrubar quem estiver perto durante a fuga. Ele fica sempre na tecla 1 da barra de itens.
- **Um bastão por rebirth:** cada rebirth troca o bastão por um melhor, que bate mais rápido:

  | Rebirths | Bastão | Recarga |
  |---|---|---|
  | 0 | Madeira | 3 s |
  | 1 | Prata, com pedras azuis | 2,5 s **[TESTAR]** |
  | 2 | Ouro, com rubis acesos e coroa | 2 s **[TESTAR]** |
  | 3 | Divino: mármore e ouro, com auréola, asas e runas de luz | 1,5 s **[TESTAR]** |

  O Divino é sempre o último. O golpe deixa um arco de luz, e o acerto, uma explosão, nas cores do bastão.
- **Alcance justo:** o golpe acerta quem o arco de luz toca na tela de quem bate, durante todo o arco, mesmo com os dois correndo **[TESTAR]**.
- O alvo sofre o mesmo knockback do guardião, fica caído por um instante e solta o ovo. ovos caidos voltam ao ninho após 10 s.
- Um ovo aguenta **5 quedas**, somando todos os jogadores. Na sexta ele racha: um balão vermelho com uma carinha triste avisa "O ovo rachou!", e o ninho fica vazio até a noite. Isso impede que jogadores levem um ovo até a base passando de mão em mão. A conta zera se o ovo voltar ao ninho, e o ovo do tutorial não racha.
- O atacante pode pegar o ovo. O guardião passa a persegui-lo e chega rapidamente.
- Proibido na zona segura. Templos nunca podem ser roubados.
- A recarga do bastão existe para evitar que alguém fique sendo derrubado sem parar.
- Quem está caído não pode ser golpeado. Ao se levantar, fica protegido do bastão por **2 s** **[TESTAR]**.

### Parry
- Com o bastão na mão, um **clique rápido do botão direito** defende, mesmo carregando um ovo. O esquerdo continua batendo. Segurar o direito continua girando a câmera.
- Um botão "Parry" na tela faz o mesmo no celular e mostra a recarga. No controle, é o L2.
- **Ao pegar um ovo, o bastão vai para a mão sozinho.** O ovo fica na outra mão, e dá para bater e defender durante a fuga. No tutorial isso não acontece.
- A defesa dura **0,5 s** e tem recarga própria de **3 s** **[TESTAR]**, com efeito visual. O som entra junto com os outros sons do jogo.
- Quem bater nesse instante é derrubado no lugar do alvo e solta o ovo, se tiver um.
- Só vale contra jogadores. Não defende do guardião nem do chefe.

## 8. Noite

- Acontece a cada **5 minutos**.
- Todos voltam para a base. Quem já está na praça fica onde está, para não interromper a esteira AFK. Quem estiver carregando um ovo roubado o perde.
- Um paredão fecha e esconde o corredor por **10 segundos**.
- Todos os ovos são renovados, com raridades e modificadores sorteados.
- A noite pode coincidir com o evento de chefe sem problema: quem está na arena continua na luta.
- Mostrar um contador no HUD e avisar nos últimos 30 segundos.
- Quando o corredor reabre, aparece no meio da tela "TODOS OS OVOS RENASCERAM!" e uma linha para cada ovo com modificador, com a raridade, o modificador e a região: "💎 Um Ovo Lendário DIAMANTE surgiu na Floresta dos Yokais!". São até 5 linhas **[TESTAR]**, dos mais especiais para os menos; os outros viram "E mais 2 ovos especiais!". Some em 7 segundos **[TESTAR]**. No celular, a lista taparia a tela: fica só o título, menor, e uma linha embaixo, em que os ovos passam um de cada vez, 1,8 s cada **[TESTAR]** e não aparece para quem está na luta com o chefe.
- Escurece de verdade: o céu escurece aos poucos nos 30 segundos de aviso, fica escuro com o corredor fechado e amanhece em 6 segundos **[TESTAR]**.

## 9. Criaturas e templo

### Slots
- O templo começa com **2 slots** e tem **5 upgrades**, de 2 em 2: **4, 6, 8, 10 e 12**. São comprados em uma **placa com botão ao lado dele**. Não existe um menu de upgrades.
- Um passe de Robux dá mais 2 slots, até 14. Eles não mudam o templo: são **roxo claro**, ficam no fundo, e as fileiras se apertam para caber mais uma. Do segundo em diante, cada upgrade custa alguns minutos da renda das regiões 1, 3, 4 e 6, nessa ordem e já com os rebirths, para o templo acompanhar o avanço no corredor.

  | Upgrade | Slots | Preço **[TESTAR]** |
  |---|---|---|
  | 1 | 2 → 4 | $300 |
  | 2 | 4 → 6 | $25.000 |
  | 3 | 6 → 8 | $1.000.000 |
  | 4 | 8 → 10 | $40.000.000 |
  | 5 | 10 → 12 | $3.000.000.000 |

- Cada upgrade deixa o templo mais bonito e místico.

### Renda e coleta
- Criaturas em slots animam e geram dinheiro por segundo.
- O dinheiro é coletado no botão verde da base. Em cima dele, o dono vê o dinheiro, o multiplicador e os diamantes que esperam.
- **Coleta Automática:** com esse passe, dinheiro e diamantes vão direto para o jogador, onde ele estiver. O botão fica azul e mostra a renda. Quem não tem o passe vê uma plaquinha de compra ao lado do botão. No tutorial, só começa a valer depois do passo de coletar.
- Criaturas no inventário não geram dinheiro e podem ser vendidas na loja do spawn por 5x o valor que ela gera por segundo.
- A loja do spawn tem as abas **Vender** e **Comprar** (rastros). Em Vender, há **Criaturas** e **Ovos**. Um ovo da mochila vale 5x a renda que a criatura dele teria com qualidade Normal. Toda venda pede confirmação. **Vender tudo** vende de uma vez o que está na aba aberta, menos as exclusivas, também com confirmação. As criaturas **exclusivas** da loja de Robux podem ficar na mochila e aparecem ali, mas com o aviso "Exclusiva: não pode ser vendida" no lugar do preço.

### Substituição
Colocar um ovo ou outra criatura em um slot ocupado envia a criatura anterior para o inventário. Se ela estiver seguindo o jogador, deixa de seguir.

### Seguidor
- Só **uma** criatura segue o jogador por vez. Ela aparece com 80% do tamanho que tem no slot **[TESTAR]**.
- O jogador escolhe o seguidor no menu Criaturas ou chegando perto dela no slot e apertando **F**.
- Ela continua no slot, marcada como "Seguindo", e continua gerando dinheiro.
- Multiplica a Velocidade contra os guardiões (seção 6), quebra caixotes e luta no evento de chefe.
- **Melhor seguidor:** um botão na janela Criaturas escolhe a que mais rende, que é também a mais forte e a mais rápida. Se ela está na mochila, vai para um slot vazio ou troca de lugar com a de menor renda.
- Anda solto do jogador, no chão ou voando: demora um instante para segui-lo e passeia em volta quando ele para. O giro e o empurrão do jogador não o afetam.
- **Voam** as criaturas com asas e o Djinn: Fada, Fada das Trevas, Grifo, Pégaso, Harpia, Inseto das Fornalhas, Fênix, Dragão de Fogo, Dragão de Gelo, Corvo Mágico e Thunderbird. Ficam a uns 3 studs do chão **[TESTAR]**, também ao atacar um caixote ou o chefe. É só visual: não muda a velocidade nem o dano.

## 10. Eventos

### Sorteio dos eventos
- Existem três eventos: **Medusa Colossal**, **Fúria dos Deuses** e **Eclipse**. Quando um termina, o jogo sorteia o próximo, que **nunca é igual ao anterior** (a não ser que só um esteja ligado).
- **Por enquanto a Medusa está fora do sorteio**, porque ainda não está pronta.
- **O Eclipse também está fora do sorteio** desde 30/12/2026, pela classificação indicativa (terror), por decisão do dono e da equipe. Ele não foi apagado e pode voltar. Por enquanto só acontece a **Fúria dos Deuses**, a cada 20 min.
- O jogo sorteia um evento, espera o tempo dele e só então ele acontece: Medusa 15 min, Fúria 20 min e Eclipse 20 min. Quando acaba, sorteia outro e mostra o tempo dele.
- O HUD mostra o próximo evento e quanto falta.
- **A Fúria e o Eclipse valem como uma noite:** na cena de abertura, todos os ovos renascem, e a contagem da noite recomeça do zero (5 min a partir da reabertura do corredor). Por isso a noite nunca cai durante eles. Com a Medusa ela pode coincidir.

- **Cena de abertura:** só os eventos que mudam o mapa (Fúria e Eclipse, não a Medusa). Todos voltam para a própria base, **menos quem está na esteira**, que continua nela e ganhando Velocidade. Quem está com um ovo na mão o perde, e o paredão da noite fecha o corredor com o nome do evento. Durante **14 s [TESTAR]** a câmera mostra o céu sobre o corredor, com música dramática, que continua até o evento acabar. Depois o paredão cai, a câmera volta para trás do jogador e o evento começa.
  - **Eclipse:** escurece e uma lua gigante brilha no céu. Uma sombra a cobre aos poucos até sobrar um anel fino. No eclipse total, um estrondo derruba o paredão.
  - **Fúria dos Deuses:** o céu se rasga, muito maior que na cena de entrada, ao som da harpa, e dentro só se vê luz. Zeus rosna, e só a mão dele aparece, lançando raios. O último derruba o paredão.
  - Se for noite, a cena espera o corredor reabrir. Quem entra no jogo no meio da cena vê só o paredão fechado.
- **Aviso de começo:** quando a cena da Fúria ou do Eclipse acaba, um aviso grande mostra o nome, o que mudou nos ovos, o perigo e "Pegue enquanto dá tempo!". Depois, um lembrete pequeno, de uma linha só ("Ovos com +1 raridade!"), fica no topo até o evento acabar.
- **Fim:** todos os ovos voltam ao que eram antes do evento, e um aviso no topo diz isso. O ovo que está com um jogador ou caído no chão continua melhorado: se for entregue, fica assim para sempre; se voltar ao ninho, volta ao normal.
- **É noite durante todo o evento**, para os raios e as luzes do mapa brilharem mais.

### Fúria dos Deuses
- Dura **1 minuto e meio**. Caem raios em pontos sorteados do corredor inteiro, um de cada vez em cada região, com 0,5 a 1,8 s entre um e outro **[TESTAR]**. Um círculo no chão mostra cada ponto 1,5 segundo antes **[TESTAR]**, e sempre sobra chão livre entre os círculos para desviar.
- Um raio vale como um golpe de guardião: derruba e solta o ovo, e o **segundo golpe devolve o ovo ao ninho**, somando raios e guardião. Quem está caído, acabou de se levantar (2 s) ou está no tutorial não é atingido.
- No começo, todos os ovos nos ninhos sobem **1 raridade**, só até o evento acabar. Mítico não sobe.

### Eclipse
- **Desligado por enquanto** (veja "Sorteio dos eventos").
- Dura **1 minuto e meio**. É noite, mas dá para ver o mapa, e a lua do eclipse, com o anel vermelho, fica no céu até o fim.
- **Lanterna:** cada jogador ganha uma lanterna que flutua atrás dele. O óleo dura **11,5 s [TESTAR]** e aparece em uma barra acima da barra de itens. Ele enche sozinho na zona segura e perto dos dois **postes de óleo**, que brotam perto do meio do corredor, um pouco à direita na 2ª região e um pouco à esquerda na 4ª, e somem no fim. Cada um tem um círculo de luz no chão, que mostra até onde protege, e a placa "Recarregue a lanterna aqui!" em cima. Quem está no tutorial não tem lanterna, nem é perseguido.
- **Regra do óleo:** com a Velocidade esperada em cada região, quem joga perfeito busca o ovo mais distante e volta à luz com **pelo menos 2 s de sobra**. O novato faz isso na região 1 sem usar poste; da 2 em diante, é preciso passar por um.
- **Vampiros:** 2 em cada região **[TESTAR]**. Vão sempre atrás dos jogadores, no máximo 3 por jogador. Quando chegam perto da luz de uma lanterna acesa ou de um poste, se assustam ("AAAH!") e recuam. Não morrem e não entram na zona segura.
- **Sem óleo**, um aviso no topo manda voltar para a base ou reabastecer. Os vampiros são um pouco mais rápidos que o jogador **[TESTAR]**. O que alcança dá **uma pancada**: o jogador cai e renasce na base, e o ovo que ele carregava volta ao ninho. Sem mordida, sangue ou tela vermelha, por causa da classificação de idade (decisão do dono).
- No começo, todos os ovos nos ninhos sobem **1 modificador**, só até o evento acabar. Divino não sobe.


### Chefe

**Agenda**
- Acontece **15 minutos** depois de ser sorteada. Faltando 3 minutos, um convite aparece no topo da tela, com "Participar" e "Recusar". Quem recusa, ou não responde em 20 segundos **[TESTAR]**, fica com um botão pequeno no mesmo lugar para entrar depois.
- Quem se inscreveu recebe um aviso faltando 30 segundos.
- Quem está no tutorial ou não tem criatura não pode se inscrever, e uma mensagem explica o motivo. Não é preciso ter uma criatura seguindo.
- Dá para cancelar a inscrição até a luta começar, no mesmo botão pequeno. Sem nenhum inscrito, a luta é pulada e outro evento é sorteado.
- Um ovo roubado que o jogador esteja carregando volta ao ninho na hora do teleporte, e outro jogador pode pegá-lo.
- As criaturas nos slots continuam gerando dinheiro durante a luta.

**Arena e chefe**
- O chefe é a **Medusa Colossal**, maior e diferente da criatura Medusa. Tem a altura de 10 personagens e fica no centro de uma arena quadrada.
- Os spawns ficam nas bordas, a uns 5 segundos andando dela.
- A luta dura no máximo **3 minutos**. A vida dela soma a força dos inscritos: o grupo vence em cerca de 1 minuto se não parar de atirar.

**Jogador**
- Todos têm 100 de vida, perdem 15 por golpe e recuperam 1 por segundo, em qualquer nível.
- Na arena é sempre dia, mesmo com noite no mapa.
- Cada um recebe um **estilingue** de ouro e mármore, que atira esferas de energia de longe. O bastão não afeta a Medusa.
- A criatura que mais causa dano entra sozinha na luta e ataca assim que o jogador sai do spawn.
- Quem morre para de causar dano, junto com a criatura, e assiste aos outros até o fim.

**Sair do jogo no meio da luta**
- Para os outros, nada muda: a luta segue, com a mesma vida total da Medusa. Se não sobrar ninguém, ela acaba.
- Quem saiu **perde o prêmio** daquela luta, mesmo que volte antes do fim.
- Ao voltar, nasce no spawn normal, fora da luta, e pode se inscrever no próximo evento.

**Ataques, em sequência**
1. **Cauda:** se desenrola e dá uma volta na arena, em sentido anti-horário. Causa dano e empurra; dá para pular.
2. **Olhar de pedra:** ela abaixa a cabeça e uma zona verde mostra o alcance do raio. Rochas caem nos pontos vermelhos, em lugares sorteados a cada vez, mas sempre com uma ao alcance de quem não está em um canto da arena, e a sombra delas corta a zona verde. Quem não tem nada entre si e a Medusa sofre dano e vira pedra por 4 segundos. Outros jogadores também servem de escudo. Depois, as rochas somem.
3. **Serpentes:** 4 por jogador, que morrem com 2 tiros cada. A mordida tira vida, mas não derruba.

Depois das serpentes, a sequência recomeça.

**Prêmio**
- Sobe a cada **20%** da vida tirada pelo grupo, até 4 minutos de renda e 4 minutos de esteira. Abaixo de 20%, não há prêmio.
- Cada um recebe pelo próprio ganho, como nos caixotes.
- Derrotar a Medusa dá também um **Ovo Épico** da região mais distante das criaturas do jogador. Ele entra mesmo com a mochila cheia.
- Vale para todos que ficaram até o fim, vivos ou não.
- No fim, todos voltam à base e um popup mostra o que ganharam.

## 11. Caixotes

- Cai um novo a cada **60 a 90 segundos** **[TESTAR]** em cada região, com no máximo **2 ativos por região**. Nunca em cima dos ovos ou do guardião.
- **Só quebra quem é forte:** a criatura seguidora precisa causar pelo menos o dano de uma Comum da região do caixote, sem modificador e de qualidade Normal. Vale a força, e não a região: um Corvo Mágico quebra os do Egito. Se for mais fraca, o ataque nem começa, e uma gaveta pequena desce do alto da tela com a foto dela e "Criatura fraca demais!", sem tampar o jogo de quem está fugindo. Antes, os jogadores ficavam batendo nos caixotes das regiões avançadas só pelo prêmio.
- **Sem criatura:** quem tenta atacar sem uma criatura seguindo, ou no tutorial, vê a mesma gaveta vermelha, com o motivo e um som curto de "não dá". O aviso escuro de baixo passava despercebido.
- **Aparência:** um caixote por região, cada um maior e mais imponente que o anterior: baú vivo com raízes (Floresta), templo com chifres (Creta), vulcão acorrentado (Forja), concha nos braços do Kraken (Atlantis), dragões e Mjölnir (Nórdicos), tesouro com as asas de Ísis (Egito) e santuário do Oni com nove caudas (Yokais).
- **Placa:** em cima de cada caixote no chão, uma placa laranja com um martelo batendo, "Quebre este caixote!", os prêmios possíveis e uma seta. Existe porque os jogadores confundiam o caixote com o mapa. Vê-se através do cenário, mas só de perto (90 studs **[TESTAR]**) e só no caixote mais próximo: várias ao mesmo tempo poluíam a tela. Some para quem já está atacando aquele caixote, e durante o tutorial.
- **Quebra aos poucos:** ele racha, treme e perde pedaços conforme o dano, e a energia de dentro aparece. No fim, explode em pedaços.
- O jogador chega perto, escolhe "Atacar", e o seguidor vai até o caixote. Se o jogador se afastar, trocar de seguidor ou escolher outro caixote, o ataque é interrompido. O caixote guarda o dano já sofrido. Basta apertar uma vez: enquanto o seguidor ataca, o botão daquele caixote some para o dono dele.
- O dano é proporcional à renda da criatura: 1.000/s causa 100 de dano por segundo **[TESTAR]**.
- **Vida:** uma criatura Comum da região, sem bônus, leva cerca de **15 segundos** **[TESTAR]** sozinha. As mais fortes quebram mais rápido.
- **Recompensa:** dinheiro ou Velocidade, sorteado meio a meio. O prêmio depende da **região do caixote**: **78 segundos** **[TESTAR]** (30% a mais que antes, porque os testadores acharam pouco) da renda, ou da esteira, de um jogador típico dali (a renda de 8 criaturas Comuns da região). O rebirth e os outros multiplicadores de cada jogador continuam valendo. Antes, todas as regiões pagavam igual, e ninguém tinha motivo para avançar. Em dinheiro, a região 5 paga 625 vezes a região 1.
- Também há **20%** **[TESTAR]** de chance de vir 2 diamantes.
- O que o jogador ganhou sai de dentro do caixote em balões que sobem e somem, sem aviso na tela. Cada um vê só os seus.
- A cada golpe, o dano salta para fora do caixote ("-250"). Todos por perto veem.
- **Vários jogadores:** quem causou pelo menos **15% do dano** **[TESTAR]** ganha o prêmio inteiro, sem dividir. Quem ficou abaixo recebe um aviso. Se ninguém chegar a 15%, por haver muita gente no mesmo caixote, todos que ajudaram ganham.
- Bloqueado durante o tutorial. Os caixotes continuam no lugar depois da noite.

## 12. Economia e progressão

### Regra das recompensas
Chefe, Índice e outras recompensas são calculados pelo **ganho por segundo** do jogador, nunca pelo saldo. Os caixotes usam o ganho típico da região em que caem (seção 11). Gastar antes de um prêmio não prejudica ninguém.

- Dinheiro: baseado no dinheiro gerado por segundo.
- Velocidade: baseada no ganho por segundo da esteira.

### Fontes e gastos
| Ganha dinheiro com                                                  | Gasta dinheiro em      |
| ------------------------------------------------------------------- | ---------------------- |
| Criaturas, caixotes, chefe, Índice, venda de criaturas, recompensas | Slots, templo, esteira |


### Diamantes e amuletos
**Diamantes**
- Cada criatura em um slot tem **10% de chance por minuto** de gerar 1 diamante **[TESTAR]**, só com o jogador no jogo. São coletados no botão verde, junto com o dinheiro.
- Caixotes têm 20% de chance de dar 2. Com 8 slots, são cerca de 50 por hora; com 12, cerca de 75.
- Também são vendidos em pacotes por Robux (seção 13).

**Amuletos:** comprados e equipados na loja "Amuletos", no spawn. São anéis, em quatro tipos, com 5 de cada: **esteira** (ganho de Velocidade), **dinheiro** (renda), **diamantes** (chance de cada criatura dar um) e **incubar** (ovos chocam mais rápido: 2x = metade do tempo). Os desenhos ficam mais absurdos a cada nível. O anel em uso aparece onde ele age: na placa da esteira, no botão de coletar e no tempo do ovo.

| Amuleto | Multiplicador **[TESTAR]** | Diamantes **[TESTAR]** |
|---|---|---|
| 1, Mortal | 1,25x | 75 |
| 2, Herói | 1,5x | 250 |
| 3, Titã | 1,75x | 750 |
| 4, Olimpo | 2x | 1.700 |
| 5, Caos Primordial | 2,5x | 3.800 |

- Um de cada tipo equipado por vez. Ao comprar um melhor que o atual, ele já entra equipado. Pode-se comprar em qualquer ordem.
- **Multiplicam** com o rebirth e os passes: 8x de rebirth com um amuleto de 2x dá 16x.
- O de incubar vale para os ovos colocados com ele no dedo. Na compra, também encurta os que já estão chocando.
- O rebirth não tira diamantes nem amuletos.

### Bônus de amigo
- **+10%** **[TESTAR]** de dinheiro e de esteira enquanto houver um amigo do Roblox no mesmo servidor. Vale para os dois, multiplica com o resto e não acumula por amigo.
- Um botão abaixo do dinheiro convida amigos e mostra se o bônus está ativo.

### Trocas entre jogadores
- Só na zona segura e depois do tutorial. Perto de outro jogador, segurar **E** envia o pedido, e ele tem 15 segundos **[TESTAR]** para aceitar ou recusar. Quem recusou só pode receber outro pedido da mesma pessoa 30 segundos depois **[TESTAR]**.
- A tela mostra os dois nomes, 6 espaços de cada lado e todas as criaturas do jogador, da base e da mochila. Cada oferta mostra foto, modificador, qualidade e a renda somada. As criaturas que não podem ir ficam no fim da lista, com o motivo.
- Dá para dar sem receber nada; a tela avisa quando o outro não está oferecendo nada.
- Sair da zona segura, sair do jogo ou fechar a tela cancela a troca, e nada muda.
- Os dois confirmam. Começa uma contagem de **5 segundos** com o aviso "Cuidado: a troca é irreversível" e um botão de cancelar. Qualquer mudança na oferta desfaz as confirmações.
- **Limite de região:** só dá para receber criaturas de até **1 região à frente** da mais distante que o jogador já alcançou, mesmo que tenha feito rebirth depois. Região alcançada é a mais distante de onde ele já **levou um ovo até a base**.
- Ficam fora: ovos, diamantes e as criaturas exclusivas. Uma criatura recebida em troca não dá o prêmio do Índice.
- O servidor confere tudo de novo no fim e salva os dois jogadores juntos.

### Longo prazo
- **Índice:** criaturas por região. Descobertas aparecem com foto, as demais como silhuetas pretas. Modificadores não formam uma coleção separada.
  - **Prêmio:** cada criatura nova vale **15 segundos da renda** **[TESTAR]** do jogador, com mínimo de $150 para quem está começando. O valor usa a renda do momento do resgate.
  - **Resgate manual:** o jogador abre o Índice e toca em "Resgatar" em cada criatura. O botão do Índice mostra quantos prêmios esperam.
  - **Resgatar tudo:** um botão no topo resgata de uma vez todos os prêmios que esperam.
  - **Região completa:** descobrir todas as criaturas de uma região dá diamantes, uma vez: 25 na primeira, até 400 na sétima **[TESTAR]**. As exclusivas da loja não contam.
  - **Total:** embaixo, quantas criaturas do jogo todo o jogador já descobriu.
  - Criaturas não descobertas mostram silhueta, "???" e a raridade.
  - O resgate só é liberado depois do tutorial.
- **Recompensas por tempo jogado:** contam o tempo do dia, somando todas as entradas. O jogador resgata cada uma na tela, no mesmo dia; à meia-noite (horário de Brasília) todas recomeçam.

  | Tempo | Prêmio |
  |---|---|
  | 1 min | Dinheiro: 20 s de renda **[TESTAR]** |
  | 3 min | Velocidade: 1 min de esteira **[TESTAR]** |
  | 5 min | 30 diamantes **[TESTAR]** |
  | 10 min | **Criatura Épica aleatória**, já chocada, direto na mochila |
  | 20 min | 100 diamantes **[TESTAR]** |
  | 30 min | **2x dinheiro e Velocidade por 10 min** |

- **Diário:** um prêmio por dia, em um ciclo de 7. Quem falta **continua de onde parou**, sem voltar ao dia 1.

  | Dia | Prêmio |
  |---|---|
  | 1 | Dinheiro: 3 min de renda **[TESTAR]** |
  | 2 | 200 diamantes **[TESTAR]** |
  | 3 | Ovo Épico aleatório |
  | 4 | Velocidade: 5 min de esteira **[TESTAR]** |
  | 5 | Ovo Lendário aleatório |
  | 6 | 1.000 diamantes **[TESTAR]** |
  | 7 | Ovo Mítico aleatório + dinheiro (20 min de renda) + Velocidade (10 min de esteira) **[TESTAR]** |

- **Região dos ovos e criaturas dados como prêmio:** a mais distante entre as criaturas que o jogador tem; sem criaturas, a região 1. Vêm sem modificador, e a qualidade é sorteada como em qualquer ovo.
- **Bônus de 2x:** o tempo só corre com o jogador no jogo. Soma com o jogo de ritmo da esteira (o Divino e ele juntos dão 6x) e não aumenta o valor dos outros prêmios.
- Com a mochila cheia, prêmios com ovo ou criatura esperam o jogador liberar espaço. O Ovo Épico do chefe é a exceção. Nenhum prêmio é resgatado durante o tutorial.
- **Placares:** para os jogadores verem até onde podem chegar.
  - **Quadro no mapa**, na parede da entrada do corredor: maiores Velocidades. Mostra **somente os jogadores daquele servidor**, do maior para o menor.
  - **Pódio**, na frente do quadro: os avatares do 1º, 2º e 3º do servidor, com a aparência que estão usando, em cima de pilares gregos de ouro, prata e bronze. O 1º segura um raio, em pose de arremesso; o 2º, um cálice de vinho, em pose arrogante; o 3º, uma moeda, em pose gananciosa.
  - **Placar na tela**, no canto de cima à direita, no lugar da lista de jogadores do Roblox: dinheiro por segundo, Velocidade e rebirths de quem está no servidor. Primeiro quem fez mais rebirths; no empate, quem tem mais Velocidade. O nome do próprio jogador fica em amarelo, e os ícones mudam de cor conforme o valor **[TESTAR]**. O troféu do topo e a tecla Tab mostram e escondem; no celular, começa escondido.
- **Ganho offline:** com o jogador fora, suas criaturas geram **10% da renda normal, por até 8 horas**. Com o VIP, 20% por até 12 horas.
  - Ao entrar, uma janela mostra o valor, com o botão "Resgatar". Só conta a partir de 5 minutos fora.
  - Quem fechar sem resgatar não perde: o valor fica guardado, soma com o da próxima ausência, e a janela volta na visita seguinte.
  - O bônus temporário de 2x não conta, e o resgate só é liberado depois do tutorial.
- **Rebirth:** acontece durante a progressão, não no fim do jogo. É a saída para quem travou porque tudo ficou caro, e os preços do jogo contam com ele. São **3**:

  | Rebirth | Preço | Dinheiro e esteira |
  |---|---|---|
  | 1 | $500.000 **[TESTAR]** | 2x **[TESTAR]** |
  | 2 | $15.000.000 **[TESTAR]** | 4x **[TESTAR]** |
  | 3 | $400.000.000 **[TESTAR]** | 8x **[TESTAR]** |

  - Cada rebirth dá também um **bastão novo**, no lugar do antigo (ver a tabela dos bastões).
  - Os multiplicadores são permanentes, e cada um substitui o anterior. O de dinheiro vale para a renda das criaturas e para tudo que é medido nela: prêmios e ganho offline. O valor de venda não muda.
  - **Perde:** todo o dinheiro (inclusive o não coletado e o offline não resgatado), a Velocidade e o nível da esteira.
  - **Mantém:** o templo inteiro (slots, criaturas e ovos, que continuam chocando sem perder tempo), a mochila, o Índice, as recompensas e as compras com Robux.
  - Fica em um botão na tela, que fica **amarelo** quando dá para fazer. A janela mostra o que se ganha, o que se perde e o que se mantém, e pede confirmação.
  - Não funciona no tutorial, com um ovo roubado nem na luta do chefe.
- **Ritmo:** um jogador ativo chega à região 7 em cerca de 3 horas, com os 3 rebirths. **[TESTAR]**

## 13. Monetização

Preços pesquisados em jogos parecidos em 26/12/2026. **[TESTAR]**

| Produto | Tipo | Robux | Conteúdo |
|---|---|---|---|
| 2x Dinheiro | Passe | 149 | Dobra a renda para sempre. Multiplica junto com o rebirth (8x vira 16x). |
| VIP | Passe | 199 | Nome dourado com etiqueta VIP, também no chat; +20% na esteira; ganho offline de 20% da renda por até 12 horas. |
| +2 Slots | Passe | 149 | Dois slots além dos comprados com dinheiro. |
| Coleta Automática | Passe | 49 **[TESTAR]** | Dinheiro e diamantes coletados sozinhos. Também à venda na plaquinha ao lado do botão. |
| Pacote Inicial | Uma vez por jogador | 99 | Thunderbird, 5 minutos de renda em dinheiro e 10 minutos de 2x. |
| Choco Rápido | Passe | 199 | Todos os ovos chocam na metade do tempo. |
| Pacote da Região | Uma vez por região alcançada | 149 | Dinheiro, Velocidade e diamantes em boa quantidade para aquela região. |
| Dinheiro | Pacotes | 9 / 49 / 99 / 199 / 399 / 799 | 5 min, 30 min, 70 min, 3 h, 7 h ou 16 h da renda do jogador. |
| Diamantes | Pacotes | 9 / 49 / 99 / 199 / 399 / 799 | 20, 120, 300, 750, 1.700 ou 3.800 diamantes. |
| Velocidade | Pacotes | 19 / 49 / 99 | 10, 30 ou 70 minutos de esteira. |
| 2x por 10 ou 30 minutos | Pacote | 15 / 39 | Dobra dinheiro e Velocidade. Só corre com o jogador no jogo. |
| Festa do Servidor | Pacote | 79 / 179 | 2x dinheiro e Velocidade para todos por 15 ou 45 minutos, com a foto e o nome de quem deu. |

**Diamantes servem para:** amuletos; **polir** uma criatura na máquina de fusão (sobe um nível de qualidade, sempre com sucesso; exclusivas não); **acelerar** um ovo no slot, pelo tempo que falta; e **rastros**, só visuais, na aba Comprar da loja do spawn. Uma criatura polida não pode ser trocada se o país de um dos dois jogadores não permite trocar itens pagos. Quando falta dinheiro ou diamante, um aviso mostra quanto falta e leva à loja.

- **Thunderbird:** exclusivo do Pacote Inicial, no lugar da antiga Fênix Celestial (quem a tinha recebe ele). Ave de penas azuis, brancas e vermelhas, com raios azuis em volta do corpo e um rastro de faíscas por onde passa. Fica à mostra em um círculo azul no spawn, à direita, perto da linha segura, com "ÓTIMA OFERTA!" e "PACOTE INICIAL"; entrar no círculo abre a tela da oferta, sem cena. O círculo some para quem já comprou. Vem sempre Perfeito e rende **$500/s**, tudo mostrado antes da compra. Não sai de ovos, não pode ser vendida, não conta para a "região mais distante" dos prêmios e tem uma seção própria no Índice.
- **Celestial Tiger Baihu:** o tigre branco celestial, exclusivo e **grátis**. Fica em um círculo roxo com aura de galáxia, à esquerda, perto da linha segura e dos placares, com "RECOMPENSA GRÁTIS!". Entrar no círculo abre a tela com três tarefas: dar like no jogo, favoritar e entrar na comunidade. Com as três feitas, o jogador pega o Baihu, e o círculo some para ele. Vem Perfeito, rende **$350/s** (como um Épico da região 2) e dá x2.1 de Velocidade **[TESTAR]**.
  - O Roblox não conta a um jogo quem deu like: o primeiro toque avisa que falta o like e bloqueia por 30 segundos; o seguinte vale. O favorito é a resposta da tela do Roblox; quem já tinha favoritado toca em "Sim" e também vale. A comunidade é conferida de verdade.
  - Os dois círculos só aparecem depois do tutorial.
- **Cervo Celestial, da deusa Ártemis:** exclusivo do passe 2x Dinheiro, de bônus, sem aumentar o preço. Verde e branco, com folhas no corpo, luas de Ártemis no pelo, cascos dourados e passarinhos nos chifres de galho. Impõe respeito pelo poder e pela luz, nunca pelo medo. Como toda exclusiva, não pode ser vendido, trocado nem fundido. Vem Perfeito, rende **$750/s** e dá x2.4 de Velocidade **[TESTAR]**.
  - **Chegada:** quem leva à base um ovo da região 2 (ou de uma mais distante) e sai da base é parado na frente dela. O cervo vem trotando pelo céu, com rastro verde e folhas caindo, desce em espiral e para diante do jogador, que faz carinho e o doma por **10 minutos**. Ele vai para a mochila, e o dinheiro fica em dobro nesse tempo. Os minutos só contam dentro do jogo.
  - **Despedida:** acabado o tempo, na zona segura, o jogador aparece na frente da base e o cervo, que já mora ali, vem do templo: passa ao lado da câmera, recebe carinho e tenta ir embora, e o jogador pede para ele ficar. Uma tela oferece o passe 2x Dinheiro, com o preço do Roblox e o botão "Deixar ele ir" sempre à vista.
  - Se compra, joga uma fruta, o cervo come, volta para o lado dele, e o jogador faz joinha para a câmera. Se não, o cervo sobe para as nuvens e sai da mochila ou do slot.
  - Cada cena acontece uma vez. Quem já tem o passe não vê nenhuma e recebe o cervo direto. Quem compra durante os 10 minutos fica com ele, sem somar outro 2x e sem despedida.
- **Visual da loja:** viva, com textos coloridos que se mexem, raios e brilho atrás de cada imagem. O 2x Dinheiro com o Cervo Celestial tem um banner grande só dele, no topo, com "SUPER OFERTA!"; o Pacote Inicial vem logo abaixo. Depois de comprados, os dois vão para o fim.
- A loja fica em um botão na tela. Mostra o preço que o Roblox cobra daquele jogador e avisa que o rebirth zera o dinheiro. Só vende depois do tutorial.
- Uma compra só é confirmada ao Roblox depois de entregue e salva, e nunca é entregue duas vezes.
- **Nada de sorte paga:** não há caixas de sorte, ovos nem sorte vendidos por Robux ou por dinheiro do jogo.

## 14. Primeiros 5 minutos

O jogador começa com **5 de Velocidade** e **0 de dinheiro**. Uma trilha de setinhas no chão, que andam até o destino, guia cada passo e aparece assim que ele entra. Uma seta maior fica aos pés do jogador, sempre virada para o destino, e outra pula em cima dele. Na fuga, a trilha fica verde e mais rápida. O passo atual fica em um cartão no canto esquerdo, com o número dele, como "2/8", e um ícone da ação. O texto diz o que fazer, nunca qual botão apertar. A cada passo concluído, o cartão sai pela esquerda e outro entra, com um som e faíscas. A trilha some enquanto o ovo racha.

1. Ir até o primeiro ovo da região 1.
2. Pegar o ovo e fugir.
3. Levar ao templo e colocar no slot.
4. O ovo racha **automaticamente** e mostra a criatura e sua qualidade.
5. Fazer a criatura seguir o jogador. É obrigatório, porque poucos jogos do gênero têm isso: letras grandes e uma seta em cima da criatura pedem e dizem o motivo ("Ela aumenta sua Velocidade!"), só a opção de seguir aparece, e um aviso confirma. Até o fim do tutorial não dá para mandar ela parar.
6. Coletar o dinheiro no botão verde.
7. Comprar o primeiro upgrade (de 2 para 4 slots). O jogo garante dinheiro suficiente.
8. Ir até a esteira e ganhar Velocidade.
9. Fim do tutorial. Jogo livre, com possível popup do pacote inicial **[DECIDIR]**.

Proteções do tutorial:
- não dá para se inscrever no chefe, e o convite não aparece;
- cada novato tem o próprio ovo do tutorial, **sempre Comum**, além dos 6 da região. Só ele vê esse ovo, e é o único que ele pode pegar até terminar o tutorial. Os outros jogadores não veem nada;
- esse ovo choca em até 5 s **[TESTAR]**;
- **bastão desligado:** outros jogadores não podem derrubar o novato, e ele não pode usar o bastão;
- **o guardião golpeia o novato normalmente**, para não ficar preso em alguém parado enquanto outros roubam. No primeiro golpe, o tutorial manda recuperar o ovo caído; no segundo, manda pegar o ovo de novo no ninho;
- a primeira fuga é vencível com 5 de Velocidade.

## 15. Interface

### HUD
Textos com contorno e ícones, soltos sobre o jogo, sem painéis. As medidas encolhem junto com a tela.
- **Embaixo à esquerda:** bônus de amigo com o botão de convidar (depois do tutorial), diamantes, Velocidade e dinheiro. Ao lado do dinheiro, um selo com tudo o que o multiplica junto ("x8"), de cor mais forte quanto maior (branco, amarelo, laranja, vermelho, rosa, roxo e, no máximo possível do jogo, arco-íris), e a renda por segundo; embaixo, quanto há a coletar. Acima dos recursos, os bônus que acabam (2x, Cervo e Festa), com o tempo de cada um.
- **Embaixo à direita:** uma lua e o tempo até a noite. No celular fica no topo, ao lado do troféu, porque o de baixo é do botão de pular.
- **No topo, no centro:** o próximo evento e quanto falta, pequeno. Abaixo, só o que exige atenção, como a perseguição (vermelho), em um cartão com ícone.
- **No canto esquerdo, acima dos bônus e recursos:** o passo do tutorial (azul) e, embaixo dele, a noite caindo (laranja). Entram deslizando da esquerda, como uma gaveta, e saem de volta. Nunca ficam no meio da tela. Embaixo deles vêm a Festa do Servidor, em uma linha só dela, e depois os outros bônus com tempo; se tudo aparecer junto, a coluna encolhe para caber.

Ao entrar em uma região, uma faixa mostra o nome dela e um emoji por 3 segundos **[TESTAR]**. Na luta, o contador do chefe vira a barra de vida dele, com o tempo restante. No celular, aparece o botão "Atirar".

### Botões
Cada um é um ícone com o nome embaixo. Um círculo verde mostra quantos prêmios esperam nele, ou "!" quando dá para fazer o rebirth. Os 6 ficam à **direita**, em 2 colunas de 3: Rebirth, Loja e Diário na primeira; Recompensas, Criaturas e Índice na segunda. No celular, encolhem para caber acima do botão de pular. O lado esquerdo fica só para avisos, bônus e recursos. O chefe não tem botão: usa o convite no topo.

| Botão | Função |
|---|---|
| Recompensas | Prêmios por tempo jogado no dia, com contador e botão de resgatar. |
| Criaturas | Mostra cada slot: criatura, ovo (com o tempo que falta) ou vazio. Permite escolher o seguidor, guardar uma criatura na mochila e "Equipar melhores". Mostra também as criaturas da mochila. |
| Índice | Coleção por região, com botão para resgatar o prêmio de cada descoberta. |
| Diário | Os 7 prêmios do ciclo, com botão de resgatar o do dia. |
| Chances | Tela com todas as probabilidades. Desligada. |
| Rebirth | Preço, o que se ganha, o que se perde e o que se mantém. O botão ganha um "!" quando dá para fazer. |
| Loja | Itens pagos com Robux (seção 13). |

O atalho "2x Dinheiro" fica abaixo dos botões da direita, com o preço. Abre a Loja, e só aparece com o passe à venda e para quem ainda não o tem.

### Outras telas
Loja do spawn (venda), revelação do ovo, ganho offline, convite do chefe, tela de quem morreu na luta (mostra a quem está assistindo) e popup "Fim da luta", com o que o jogador ganhou.

### Diretrizes
- Dinheiro, renda e Velocidade aparecem abreviados em inglês, com até 3 algarismos: 950, 1.23K, 405K, 3.45M, 54B. As porcentagens também usam ponto (2.5%).
- **Texto em cima das criaturas** no templo, em letra arredondada com contorno escuro: o modificador em maiúsculas, se houver; o nome, em um degradê da cor da raridade; a renda, em verde; e a qualidade com a chance, na cor da qualidade ("Ótimo · 1 em 6,250"). A que segue o jogador mostra só o nome, no mesmo degradê.
- **Texto em cima dos ovos**, no mesmo estilo: o nome ("Ovo Lendário") no degradê da raridade e, se houver, o modificador em maiúsculas acima dele, na cor do modificador. Aparece nos ninhos, no chão e no templo, onde também mostra o tempo que falta. Na mão não aparece.
- **Chance da criatura ("1 em X"):** a de um ovo qualquer da região dela dar aquela criatura, com aquele modificador e aquela qualidade, multiplicada pelo **peso da região** (1, 5, 25, 150, 1.000, 7.500 e 50.000) **[TESTAR]**, para os números impressionarem mais a cada região. Por decisão do dono, continua escrito "1 em X", por extenso; de 10.000 para cima, só com os dois primeiros algarismos (31,000,000). O peso não muda sorteio nem renda. Uma criatura da loja mostra "Exclusiva".
- Criar a interface como um **kit único** de botões, janelas, fontes e cores.
- **Tela de carregamento:** ao entrar, cobre o jogo até o mapa, o progresso salvo do jogador e os modelos das criaturas chegarem. Mostra a etapa atual, uma barra e uma dica. Só abre depois que o progresso chegou; se demorar mais de 20 s, avisa.
- **Cena de entrada**, toda vez que alguém entra no jogo (não ao renascer), com uns 12 segundos **[TESTAR]**: a câmera sobe para o céu, sempre de dia, e ele racha e se rasga. Do outro lado aparece o paraíso dos deuses gregos, com profundidade, e a câmera se aproxima um pouco, sempre com a rachadura inteira na tela: um mar de nuvens, uma pérgula com cachos de uva, a escadaria de um templo, ilhas flutuantes com cascatas e montanhas ao longe, com música de harpa. De uma nuvem escura sai a mão gigante de Zeus com um raio; ela treme de raiva e o lança, como se expulsasse o jogador do paraíso. **O jogador é o raio:** cai dentro dele, tomado pela energia, e os dois batem juntos no círculo da base, em um impacto só. A explosão levanta pedras, faíscas e poeira e deixa uma marca preta rachada, que some depois. Ele fica em pose de herói, com a câmera na frente e na mesma altura, enquanto a energia deixa o corpo; depois se levanta, a câmera vai para trás dele e o jogo começa, virado para o corredor. Cada um vê só a própria cena.
- **Animações do personagem:** todos usam as mesmas, no lugar das do próprio avatar: corrida de verdade, com joelhos altos e braços dobrados (nada que lembre patinação, a pedido do dono), pose parada neutra, que sirva para qualquer personagem, e pulo com cambalhota. O bastão descansa no ombro, e os golpes se alternam em três: tacada com o corpo todo, giro completo e pancada de cima com um salto **[TESTAR]**.
- Priorizar o celular: botões grandes e telas com poucos toques.

## 16. Arte

**Estilo:** *Stylized Faceted Low-Poly / Chunky Geometric 3D*, inspirado nos voxels populares do Roblox.

- Formas grandes, facetadas, com chanfros e silhueta legível.
- Cores sólidas e foscas, geralmente 3 a 6 principais por criatura.
- Evitar milhares de cubinhos, aparência de Minecraft, ruído e fotorrealismo.
- **Outline** aplicado dentro do jogo (`Highlight` ou malha de contorno). As imagens de referência e os modelos são feitos **sem** contorno pintado.
- O `Highlight` tem limite de 255 instâncias visíveis. Usar só em criaturas, guardiões e ovos.
- Usar o personagem padrão do Roblox como régua. Exemplo: guardião com 4x a 6x a altura do jogador.

Os prompts de criaturas e mapas seguem o arquivo `Guia_Gerador_de_Prompts_3D.md`, com quatro vistas por referência.

**Thumbnail e ícone:** chamativos, com várias versões para testar. São prioridade, pois atraem novos jogadores.

**Modelos da artista no jogo:** todas as criaturas da região 1 (**Fada**, **Centauro**, **Basilisco**, **Mantícora**, **Grifo**, **Pégaso**, **Unicórnio** e **Fada das Trevas**) já usam os modelos 3D e as animações deles. As das outras seis regiões também.
- **Parada:** no slot do templo e quando segue o jogador e ele está parado. O Basilisco tem uma para cada caso: enrolado no slot e, ao seguir, esticado e olhando em volta. A Mantícora, ao parar de correr, freia e se senta. O Grifo e o Pégaso ficam de pé no slot e, ao seguir, sempre voando. O Unicórnio empina de vez em quando no slot. A Fada das Trevas solta sempre uma fumaça preta e roxa.
- **Voando ou andando:** quando a criatura se move.
- **Atacando:** uma vez por segundo, enquanto ataca o caixote ou o chefe. A Fada lança uma bola de magia; o Centauro empina e pisa, levantando terra; o Basilisco dá um bote e espirra veneno; a Mantícora se ergue e desce as patas, com três riscos de garra; o Grifo se ergue no ar e desce as garras da frente, soltando penas; o Pégaso investe com a cabeça, abrindo um anel de vento e soltando penas; o Unicórnio junta magia na ponta do chifre e golpeia com ela, com estilhaços nas cores do arco-íris; a Fada das Trevas lança uma bola preta e roxa, com uma onda.
- Na base, o Centauro é um pouco maior que o jogador; ao seguir, continua pequeno.
- **Guardião da região 1 (Ent Ancestral):** também usa o modelo e as animações da artista. Dorme encolhido no ninho, desperta e fica de pé quando roubam um ovo, corre na perseguição e golpeia com um braço de árvore que cresce e bate no chão, levantando terra e folhas. Depois do golpe, fica 0,6 s parado **[TESTAR]**.
- **Guardião da região 2 (Minotauro):** também usa o modelo e as animações da artista. Dorme de pé, de braços cruzados, desperta quando roubam um ovo e corre na perseguição. No aviso da investida, para, abaixa a cabeça e raspa o casco no chão; na investida, corre reto de cabeça baixa, levantando poeira. Golpeia com uma chifrada e, como o Ent Ancestral, fica 0,6 s parado depois dela.
- **Guardiões das regiões 3 a 7:** também usam os modelos e as animações da artista: dormem, despertam, correm e golpeiam. O Ciclope bate com a clava, o Kraken com os tentáculos, Jörmungandr dá um bote, a Esfinge desce a pata e o Oni bate com o tacape.
- **Tentáculo do Kraken:** também é da artista. Fica curvado enquanto ninguém encosta e se enrola em quem agarra.
- **Nome e cama dos guardiões:** cada guardião tem o nome em cima, nas suas cores, e o nome anda com ele. O Ent Ancestral dorme em um ninho de folhas; as camas dos outros vêm depois.
- O modificador muda a cor e o brilho da textura do modelo. Se o modelo não carregar, aparece a versão de blocos.

## 17. Som e feedback

Toda ação precisa de uma reação visual e sonora.

| Ação | Feedback **[PROPOSTA]** |
|---|---|
| Pegar ovo | Som de impacto e brilho na cor da raridade |
| Guardião acorda | Rugido, tremor de câmera e música de perseguição |
| Ser derrubado | Som de pancada, vibração e contador sobre o ovo |
| Chegar à zona segura | Fanfarra curta |
| Chocar | O ovo racha de um jeito diferente em cada raridade, com som de casca e um "plim"; depois, a criatura e a roleta |
| Coletar dinheiro | Moedas voando e número na tela |
| Noite | Sino, escurecimento e paredão |
| Parry | O jogador cruza o bastão na frente do rosto, com as duas mãos, sem parar de correr; bolha azul em volta. Ao defender, o corpo recua e empurra de volta, com brilho dourado, faíscas e som de metal |
| Vampiro do Eclipse | Capa voando na perseguição, chiado; susto com balão "AAAH!" diante da luz; pancada com um clarão e um som curto |
| Raio da Fúria dos Deuses | Círculo no chão, clarão e trovão |
| Fusão | Na janela, as duas fotos tremem ("tim, tim, tim"), se batem ("pum") e viram a nova, com confete e a chance subindo |

A biblioteca de áudio gratuita do Roblox pode ser usada.

## 18. Regiões e criaturas

Raridades da região 1: Fada e Centauro (Comum), Basilisco e Mantícora (Incomum), Grifo (Raro), Pégaso (Épico), Unicórnio (Lendário) e Fada das Trevas (Mítico). Região 2: Sátiro (Comum), Quimera (Incomum), Harpia (Raro), Cérbero (Épico), Hidra (Lendário) e Medusa (Mítico). Região 3: Elemental de Lava (Comum), Inseto das Fornalhas, o Pyrausta (Incomum), Touro de Bronze (Raro), Dragão de Fogo (Épico), Fênix (Lendário) e Ifrit (Mítico). Região 4: Hipocampo (Comum), Sereia (Incomum), Megalodon (Raro), Tritão (Épico), Dragão Aquático (Lendário) e Leviatã (Mítico). Região 5: Gigante de Gelo (Comum), Fenrir (Incomum), Sleipnir (Raro), Valquíria (Épico), Dragão de Gelo (Lendário) e Corvo Mágico (Mítico). Região 6: Gato Sagrado (Comum), Escaravelho Gigante (Incomum), Ammit (Raro), Djinn (Épico), Anúbis (Lendário) e Serpente Apep (Mítico). Região 7: Tanuki (Comum), Kappa (Incomum), Tengu (Raro), Yuki-onna (Épico), Kirin (Lendário) e Dragão Oriental (Mítico). As listas das 7 regiões são finais: não entra mais nenhuma criatura nelas. Várias criaturas do mesmo bioma podem ter a mesma raridade, mas todas as raridades sorteáveis precisam ter ao menos uma criatura.

**Quando uma criatura muda de raridade ou de região, ou sai do jogo**, quem já a tinha recebe sempre uma melhor no lugar, no mesmo slot. Ao voltar ao jogo, depois da janela do ganho com ele fora, o jogador vê o que mudou e o que ganhou.

| #   | Região              | Guardião      | Criaturas                                                                                                      |
| --- | ------------------- | ------------- | -------------------------------------------------------------------------------------------------------------- |
| 1   | Floresta Encantada  | Ent Ancestral | Unicórnio, Fada, Pégaso, Grifo, Basilisco, Centauro, Fada das Trevas, Mantícora                                |
| 2   | Labirinto de Creta  | Minotauro     | Hidra, Cérbero, Harpia, Quimera, Medusa, Sátiro                                                                |
| 3   | Forja Vulcânica     | Ciclope       | Elemental de Lava, Inseto das Fornalhas, Touro de Bronze, Dragão de Fogo, Fênix, Ifrit |
| 4   | Atlantis            | Kraken        | Hipocampo, Sereia, Megalodon, Tritão, Dragão Aquático, Leviatã                                                 |
| 5   | Reinos Nórdicos     | Jörmungandr   | Gigante de Gelo, Fenrir, Sleipnir, Valquíria, Dragão de Gelo, Corvo Mágico |
| 6   | Deserto Egípcio     | Esfinge       | Gato Sagrado, Escaravelho Gigante, Ammit, Djinn, Anúbis, Serpente Apep |
| 7   | Floresta dos Yokais | Oni           | Tanuki, Kappa, Tengu, Yuki-onna, Kirin, Dragão Oriental                                                        |

### Criaturas especiais
Homenagens a ícones conhecidos (referências: Verity, Poppy Playtime, Sonic amaldiçoado, SCPs, Grinch), com o mesmo clima, mas com **nome, silhueta, cores e detalhes próprios**. Exemplo: um ladrão de presentes peludo, inspirado no Grinch, nos Reinos Nórdicos. Semelhança forte demais pode causar a remoção do jogo por direitos autorais.

## 19. Técnico e produção

### Requisitos
- **Salvamento de progresso é prioridade máxima:** criaturas, ovos, slots, dinheiro, Velocidade, Índice e compras.
- Dinheiro, ovos, roubos e sorteios são validados no servidor.
- Todos os números em scripts de configuração, separados por grupo (ovos, guardiões, economia, eventos).
- Quatro níveis de qualidade nas configurações, que só tiram enfeites (bichos do cenário, sombras, partículas). No automático, o computador abre no mais alto e o celular no mais leve, subindo se o aparelho aguentar.
- Placares de Velocidade e de renda (seção 12).

### Como trabalhar com IA
- Manter um arquivo de regras e estilo, lido no início de cada conversa e atualizado no final.
- Pedir uma coisa por vez, informando local, tamanho e imagens de referência.
- Montar primeiro o mapa em blocos para medir o espaço, depois decorar.
- Descrever exatamente o que está quebrado.
- Pedir que a IA teste o jogo, e conferir o resultado.
- Salvar uma versão antes de cada grande mudança (histórico de versões do Roblox).
- Com vários agentes, definir a área de cada um e um agente coordenador.

**Estatísticas:** o jogo conta ao Creator Hub de onde vêm o dinheiro e os diamantes, em que são gastos, em que passo do tutorial e em que região os jogadores param, e quantos minutos jogados levam até cada região. Nada disso aparece para o jogador.

## 20. Escopo de lançamento

A primeira versão sai com as **7 regiões** e todos os sistemas já prontos. Antes dela, faltam as artes e uma nova lista de itens, ainda a definir.

**Atualizações seguintes:** criaturas especiais e o restante das 55 criaturas.

## 21. Pendências

- [x] Ent: sem habilidade, por ser a região de aprendizado
- [x] Jörmungandr: linhas de poças de veneno, com abertura
- [x] Esfinge: três portais, um azul e dois vermelhos
- [x] Oni: exército de yokais, com o círculo que fecha e a emboscada
- [x] Raridade de cada criatura
- [x] Balanceamento: velocidade, esteira, renda, preços, chances, tempos e dificuldade do chefe
- [x] Renda de 5x por região mantida; o ritmo foi ajustado pelos preços
- [x] Ritmo revisto com o rebirth
- [x] Rebirth: 3, na tela, com preços do jogo ajustados para eles
- [x] Ganho offline: 10% da renda, por até 8 horas
- [x] Chefe: Medusa Colossal, até 3 minutos, vida pela força dos inscritos
- [x] Benefícios do VIP e conteúdo do pacote inicial
- [x] Compra de sorte com dinheiro: cortada
- [x] Sereia e Sirena parecem repetidas: diferenciar ou trocar uma
- [x] Escopo da primeira versão: as 7 regiões
