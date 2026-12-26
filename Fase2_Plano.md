# Fase 2: sistemas que faltam

Continua o `MVP_Plano.md`. Só sistema e código: sem arte final, SFX ou VFX.
**Regras:** `Roube_uma_Lenda_GDD.md`. **Números:** `MVP_Parametros.md`.

## Como trabalhamos
- Um tópico por vez. Cada um é uma implementação separada, conversada antes de começar.
- Um tópico termina com: teste das regras puras, teste no Studio, documentos atualizados, commit e envio ao GitHub.
- Depois de cada tópico, pausa para o seu feedback.

## Andamento

| # | Tópico | Estado |
|---|---|---|
| 1 | Atualizar os documentos | Feito, aguardando feedback |
| 2 | Fechar o MVP: testes finais | Testes feitos; falta você jogar |
| 3 | Base para os novos sistemas | Feito, aguardando feedback |
| 4 | Tutorial | Feito |
| 5 | Índice | Feito |
| 6 | Recompensas por tempo e Diário | Feito |
| 7 | Placares | Feito; falta cadastrar no site do Roblox |
| 8 | Caixotes | Feito |
| 9 | Ganho offline | Feito, aguardando feedback |
| 10 | Chefe | Feito, aguardando feedback |
| 11 | Regiões 3 a 7 | Feito, com o ritmo revisado |
| 12 | Compras com Robux | Feito; falta pôr à venda e testar uma compra real |
| 13 | Rebirth | Feito antes do 12, aguardando feedback |

## Tópicos

### 1. Atualizar os documentos
GDD, parâmetros, plano do MVP e `CLAUDE.md` iguais ao que o jogo faz hoje.

### 2. Fechar o MVP: testes finais
Rodar a lista da seção 7 do `MVP_Plano.md`, inclusive com 2 jogadores, e corrigir o que falhar.

### 3. Base para os novos sistemas
- **Save versão 2**, com migração que preserva o progresso atual. Guarda o passo do tutorial, as criaturas já descobertas (para o Índice) e a última visita (para o ganho offline). Os campos dos prêmios por tempo e Diário entram no tópico 6, depois de decidir as regras.
- **RewardService:** único lugar que calcula prêmios, pela renda ou pelo ganho da esteira por segundo, nunca pelo saldo, com um mínimo para quem ainda tem renda 0.

### 4. Tutorial
- Os passos da seção 14 do GDD, controlados pelo servidor, com seta simples. Continua de onde parou se o jogador sair.
- Choque automático em até 5 s, sem bastão e com dinheiro garantido para o primeiro upgrade.
- Quem já tinha progresso não faz o tutorial.

**Mudanças depois do seu feedback (25/12/2026):**
- O novato tem o próprio ovo, sempre Comum, que só ele vê e é o único que ele pega. Antes, ele podia pegar qualquer ovo da região 1.
- O guardião voltou a golpear o novato. Antes, um novato parado prendia o guardião, e os outros roubavam sem perseguição.
- Passo novo: recuperar o ovo caído.
- Segundo golpe logo após recuperar o ovo perto do ninho: avaliado como justo, sem mudança.

**Testes com 2 jogadores:**
- [x] O novato vê só o próprio ovo do tutorial, e não consegue pegar os outros nem forçando a opção.
- [x] Os outros jogadores não veem esse ovo no ninho, na mão nem no chão.
- [x] Novato parado é golpeado, o guardião fica livre e vai atrás do próximo ladrão.
- [x] Primeiro golpe: o tutorial manda recuperar. Segundo golpe ou 10 s no chão: manda pegar de novo.
- [x] O bastão de outro jogador não derruba o novato.
- [x] Noite com o ovo do tutorial na mão: ele o perde e ganha outro no ninho.
- [x] O ovo entregue é sempre Comum e sem modificador.

### 5. Índice
Registra cada criatura descoberta, por região, e paga um prêmio por descoberta, contando as que o jogador já tem.

**Decidido (25/12/2026):** 60 segundos de renda por criatura nova, mínimo de $600, com botão "Resgatar" em vez de entrega automática. Criaturas já descobertas também ficam para resgatar.

**Como ficou:**
- Botão "Índice" na direita, laranja e com o número de prêmios quando há algo a resgatar.
- Foto e nome das descobertas; silhueta, "???" e raridade das demais; contagem por região.
- Ao chocar uma criatura inédita, a tela mostra "Nova no Índice!".
- Resgate bloqueado durante o tutorial, para o dinheiro não pular o passo de coletar.
- Save versão 3, com migração.

**Testes:**
- [x] Prêmio de $600 sem renda e de $2.100 com $35/s.
- [x] Cinco pedidos ao mesmo tempo pagam uma vez só.
- [x] O servidor recusa criatura não descoberta, inexistente, pedido inválido e resgate no tutorial.
- [x] Chocar uma criatura inédita avisa e aumenta o número no botão.
- [x] O save real passou para a versão 3 sem perder nada.
- [x] Os textos dos botões cabem em janelas de largura de celular.
- [ ] Resgatar, sair e entrar de novo: o prêmio continua como "Resgatado".
- [ ] Celular de verdade.

### 6. Recompensas por tempo e Diário
Prêmios por tempo jogado e por entrar a cada dia.

**Decidido (25/12/2026):** as tabelas de prêmios estão na seção 12 do GDD. Quem perde um dia continua de onde parou.

**Como ficou:**
- Botões "Recompensas" e "Diário", com o número de prêmios prontos. O menu da direita passou a ter duas colunas.
- Aviso com o tempo restante do bônus 2x; a renda do HUD já aparece dobrada.
- Os prêmios são listas em `PlaytimeConfig` e `DailyConfig`; um só lugar (`RewardService.claimPrize`) entrega qualquer um.
- Save versão 4, com migração.

**Testes:**
- [x] Cada prêmio por tempo só sai depois do tempo e uma vez; os 7 dias entregam o previsto e o ciclo recomeça.
- [x] Quatro pedidos do Diário ao mesmo tempo pagam um só.
- [x] Com criatura da região 2, ovos e valores vêm da região 2.
- [x] Mochila cheia: recusa sem gastar o prêmio.
- [x] Bônus: renda de $50/s vira $100/s, esteira de 1/s vira 2/s, e volta ao normal no fim.
- [x] Virada do dia zera o tempo e os resgates. No tutorial, nada é entregue.
- [x] O save real passou para a versão 4 sem perder nada, e o tempo jogado continua ao voltar.
- [ ] Resgatar, sair e entrar de novo: continua "Resgatado".
- [ ] Sair com o bônus 2x ativo e voltar: continua com o tempo que restava.
- [ ] Celular de verdade.

### 7. Placares
**Decidido (25/12/2026):** dois quadros no mapa, renda e Velocidade, só com os jogadores do servidor. Na aba do Roblox, só a Velocidade.

**Testes:**
- [x] Com 2 jogadores: ordem certa, valores atualizados e quem sai some do quadro.
- [x] A lista do Roblox recebe a Velocidade.
- [x] O valor é gravado no placar global; dados de teste não são.
- [ ] Abas Amigos e Global, depois de publicar e cadastrar.
- [ ] Servidor cheio: ver se a lista de jogadores do Roblox cobre os botões da direita.

**No site do Roblox, por você:**
- [x] Criar o placar no Creator Hub com o ordered data store `GlobalVelocidade`.
- [x] Limite de 8 jogadores por servidor. Conferido no site; no Studio, `Players.MaxPlayers` mostra 60 mesmo assim.
- [ ] Enviar a versão atual com File > Publish, mantendo o jogo privado, para testar as abas no app do Roblox.

### 8. Caixotes
**Decidido (25/12/2026):** um novo a cada 60 a 90 s por região, 15 s para uma Comum quebrar, prêmio de 1 minuto de renda ou de esteira, inteiro para todos que causaram pelo menos 15% do dano.

**Testes com 2 jogadores:**
- [x] No máximo 2 por região, longe do guardião e entre si; caem sozinhos nas duas regiões.
- [x] Uma Comum quebra em 15 s; em dupla é mais rápido.
- [x] Cada um recebe pela própria renda: $25/s ganhou $1.500 e $50/s ganhou $3.000 no mesmo caixote. Quem não ajudou não recebe.
- [x] Prêmio de Velocidade também sai.
- [x] Quem entrou no fim e ficou abaixo de 15% recebeu só o aviso; quem passou de 15% ganhou.
- [x] Afastar-se ou trocar de criatura interrompe, e o dano fica. Voltar continua de onde parou.
- [x] Sem seguidor ou no tutorial, nada acontece com o caixote.
- [x] Jogador que sai no meio não deixa nada para trás.
- [ ] Celular de verdade.

### 9. Ganho offline
**Decidido (25/12/2026):** 10% da renda por até 8 horas, em uma janela com "Resgatar", a partir de 5 minutos fora. Save versão 5.

**Testes:**
- [x] Abaixo de 5 min não dá nada; 1 hora e o limite de 8 horas dão o valor certo ($50/s: $18.000 e $144.000).
- [x] Resgatar paga uma vez só; repetir o pedido não paga de novo.
- [x] No tutorial, a janela não abre e o servidor recusa.
- [x] No save real: calculado na entrada, guardado ao sair sem resgatar e não somado de novo.
- [ ] Celular de verdade.

### 10. Chefe
**Decidido (26/12/2026):** Medusa Colossal, com 3 ataques em sequência, estilingue no lugar do bastão e prêmio em degraus de 20%. As regras estão na seção 10 do GDD.

**Mudanças que vieram junto:**
- O pet deixou de ser preso ao corpo do jogador. Isso corrige o pet flutuando no knockback.
- A mordida das serpentes tira vida, mas não derruba: com 4 por jogador, ele não conseguiria mais reagir.

**Testes:**
- [x] Pet: demora um instante para seguir, passeia com o jogador parado e fica de pé no chão durante o knockback.
- [x] Inscrição pelo popup, contagem e teleporte com a melhor criatura, sem nenhuma seguindo.
- [x] Vitória sozinho em 2:30, atirando sem parar e desviando: 4 min de renda e de esteira e o Ovo Épico.
- [x] Jogador parado morre em 43 s; com 6% de dano, não há prêmio.
- [x] Cauda: pular 0,2 a 0,35 s antes escapa, com compensação do atraso de rede.
- [x] Com 2 jogadores: quem estava atrás do outro não virou pedra; a pedra passa em 4 s.
- [x] Com 2 jogadores: quem morre assiste ao outro; 46% de dano paga o degrau de 40%, pela renda de cada um.
- [x] Ovo caído no chão na hora do teleporte: não é entregue.
- [x] Ovo na mão na hora do teleporte: volta ao ninho, disponível para outro, e não é entregue.
- [x] Recusa no tutorial (com ou sem criatura) e sem criatura, com a mensagem na tela.
- [x] Sair no meio, com 3 jogadores: a luta segue igual e o pet de quem saiu some. Quem ficou recebe o prêmio.
- [x] Entrar com a luta em andamento: nasce no spawn normal, não atira, não se inscreve e não recebe prêmio.
- [x] O único jogador sai: a luta acaba sem deixar nada para trás, e outra pode começar.
- [ ] Sair e voltar com a mesma conta, no jogo publicado (o Studio cria outra conta ao voltar).
- [ ] Botão "Atirar" no celular e tiro no controle.
- [ ] Servidor cheio, com 8 jogadores.

### 11. Regiões 3 a 7
Uma de cada vez: criaturas, requisito, renda base e habilidade do guardião.

**Decidido (26/12/2026):**
- Cada região entra com 6 criaturas, uma por raridade, só para teste. As raridades definitivas ficam para depois de todos os sistemas.
- A renda base continua 5x a da região anterior. Rever a dificuldade quando tudo estiver pronto.
- O Ent fica sem habilidade, por ser a região de aprendizado.
- Esteira com níveis até a região 7; os preços dos níveis 4 e 5 subiram.
- **Jörmungandr (região 5):** linhas de poças de veneno no caminho, em posições aleatórias. O jogador pula por cima ou passa pela abertura. Pisar conta como golpe.

**Região 3, Forja Vulcânica (Ciclope). Testes:**
- [x] Correr reto: a pedra acerta e o ovo cai, nas 2 tentativas.
- [x] Desviar dos círculos com 1.000 de Velocidade: escapou nas 5 tentativas, uma delas com criatura de 1,4x.
- [x] Com 300 de Velocidade, o Ciclope alcança.
- [x] Ovo da região 3 choca, a criatura rende $250/s e entra no Índice.
- [x] Caixote da região 3 quebra em 15 s com uma Comum, com o pet solto indo até ele e voltando.
- [x] A cauda da Medusa ainda pode ser pulada (o cálculo do atraso de rede agora é compartilhado).
- [ ] Segundo golpe por pedra (mesmo código do golpe comum).
- [ ] Vários jogadores na região 3 ao mesmo tempo.

**Região 4, Atlantis (Kraken).** Só a Sereia por enquanto; a Sirena fica para depois. **Testes:**
- [x] Correr reto: o tentáculo prende por 1,5 s com o ovo na mão, e depois o Kraken alcança.
- [x] Desviar com 5.000 de Velocidade: escapou nas 3 tentativas, sem ser preso.
- [x] Com 1.000 de Velocidade, o Kraken alcança.
- [x] A noite solta quem está preso e leva para a base; depois ele anda e pula normalmente.
- [x] Ovo da região 4 choca, entra no Índice, e o prêmio paga 15 s de renda. Os slots cobram os preços novos.
- [ ] Vários jogadores na região 4 ao mesmo tempo.
- [ ] Celular de verdade.

**Região 5, Reinos Nórdicos (Jörmungandr). Testes:**
- [x] Correr reto: a linha acerta e o ovo cai.
- [x] Pular: passou pelas 27 linhas em 5 fugas, pulando de 0,2 a 0,34 s antes e com movimento de 1x e 1,8x.
- [x] Passar pela abertura, quando dá para alcançá-la: 5 de 5.
- [x] Com 5.000 de Velocidade, Jörmungandr alcança.
- [x] Ovo da região 5 choca e entra no Índice.
- [x] O veneno some da tela quando a perseguição acaba.
- [x] Ciclope e Kraken continuam funcionando depois da mudança no código compartilhado.
- [ ] Vários jogadores na região 5 ao mesmo tempo.
- [ ] Celular de verdade.

**Região 6, Deserto Egípcio (Esfinge).** Decidido: portais a cada 5 s; vermelho e não passar por nenhum contam como golpe. **Testes:**
- [x] Passar pelo azul: seguro nas 18 vezes, em 4 fugas, com movimento de 1x e 2x. Uma delas correndo encostado na parede.
- [x] Passar pelo vermelho: knockback e o ovo cai.
- [x] Dar a volta por fora, ou demorar 4 s sem passar: a Esfinge salta e o ovo cai.
- [x] Com 25.000 de Velocidade, a Esfinge alcança.
- [x] Ovo da região 6 choca e entra no Índice.
- [x] Os portais e o veneno somem da tela quando a perseguição acaba.
- [ ] Vários jogadores na região 6 ao mesmo tempo.
- [ ] Celular de verdade.

**Região 7, Floresta dos Yokais (Oni).** Decidido: três rastros; só se escapa indo para o lado; conta como golpe. **Testes:**
- [x] Desviar para o lado: escapou das 26 pancadas, em 4 fugas, com movimento de 1x e 2,2x.
- [x] Correr reto: o rastro alcança e o ovo cai.
- [x] Pular em cima do rastro: acerta do mesmo jeito.
- [x] Com 120.000 de Velocidade, o Oni alcança.
- [x] Ovo da região 7 choca e entra no Índice.
- [x] Os rastros somem da tela quando a perseguição acaba.
- [ ] Vários jogadores na região 7 ao mesmo tempo.
- [ ] Celular de verdade.

**Ritmo revisado (26/12/2026):** meta de 3 horas de jogo ativo até a região 7. A renda de 5x por região ficou; subiram os preços dos últimos slots e níveis da esteira. Simulação em `MVP_Parametros.md`.

**Rebalanceamento (26/12/2026):** prêmios de dinheiro menores (tempo jogado, Diário e Índice) e slots 5 a 8 mais caros. Valores e simulação em `MVP_Parametros.md`.

### 12. Compras com Robux
**Decidido (26/12/2026):** 3 passes e 5 produtos, descritos na seção 13 do GDD. Criados no Creator Hub **fora de venda**. Save versão 7.

**Testes no Studio, sem cobrança:**
- [x] Compra durante o tutorial espera ele terminar.
- [x] Recibo repetido não entrega de novo.
- [x] Gravação que falha não confirma a compra; a segunda tentativa confirma sem duplicar.
- [x] 2x Dinheiro com 3 rebirths dá 16x; VIP dá +20% na esteira, já com o rebirth.
- [x] Offline de 20 h: 12 h a 20% com VIP, 8 h a 10% sem.
- [x] +2 Slots: 10 slots no celeiro; sem o passe, as criaturas dos slots 9 e 10 voltam para a mochila.
- [x] Rebirth mantém o Pacote Inicial e os 2 slots.
- [x] Fora de venda, a loja mostra "Em breve".
- [ ] Compra real no jogo publicado, com os produtos à venda.
- [ ] Etiqueta VIP no chat, com outro jogador.
- [ ] Celular de verdade.

### 13. Rebirth
**Decidido (26/12/2026):** 3 rebirths durante a progressão, em um botão na tela que fica amarelo quando dá para fazer. Regras na seção 12 do GDD; preços e ritmo na seção 8.1 de `MVP_Parametros.md`. Save versão 6.

**Mudado a pedido, em seguida:** o rebirth não reinicia mais o templo. Slots, criaturas e ovos chocando ficam como estão.

**Testes:**
- [x] Botão azul sem dinheiro e amarelo com dinheiro; janela com ganha, perde e mantém.
- [x] Confirmação em dois toques, que expira em 4 s.
- [x] Zera dinheiro (coletado, a coletar e offline), Velocidade e esteira.
- [x] Slots, criaturas, seguidora e ovos chocando não mudam.
- [x] 2x, 4x e 8x na renda; esteira multiplicada, também na placa.
- [x] Recusas: tutorial, sem dinheiro, ovo roubado, luta do chefe e depois do terceiro.
- [x] Save da versão 5 convertido sem perder nada.
- [ ] Sair e voltar ao jogo publicado depois de um rebirth.
- [ ] Celular de verdade.

## Decisões gerais em aberto
- **Primeira versão:** lançar com as regiões 1 e 2 depois do tutorial? Sugestão: sim, incluindo o Índice.
- **Bastão na tecla 1:** já funciona assim; o GDD ainda marca como proposta. Sugestão: fechar.
- **Sorte comprada com dinheiro:** cortada. Com pacotes de dinheiro em Robux, viraria item aleatório pago, que tem regras próprias no Roblox.
