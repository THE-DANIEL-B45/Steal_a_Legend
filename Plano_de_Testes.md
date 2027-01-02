# Plano de testes da Fase 3

O que conferir em cada etapa do `Fase3_Plano.md`. Cada item diz quem testa:

- **[Claude]** teste automático ou no Studio, feito antes de entregar a etapa.
- **[Você]** precisa de alguém jogando: sensação, visual, celular.
- **[2+]** precisa de 2 ou mais jogadores no jogo publicado.

Marque com `x` o que passou. Se algo falhar, escreva ao lado o que aconteceu.
Os comandos para facilitar os testes (dinheiro, criaturas, noite) estão em `Comandos_de_Teste.md`.

## Em toda etapa
- [ ] [Claude] Os testes das regras passam e o projeto compila.
- [ ] [Claude] Uma sessão no Studio sem erros no Output.
- [ ] [Claude] O save antigo abre sem perder nada.
- [ ] [Você] Os botões e textos novos cabem na tela do celular.

## Etapa 1: renda multiplicada e correções
**Renda**
- [x] [Claude] Raro + Diamante + Ótimo na região 1 rende $90/s.
- [x] [Claude] Nenhuma combinação rende menos que antes.
- [x] [Claude] A exclusiva do Pacote Inicial continua em $500/s.
- [x] [Claude] O ritmo simulado até a região 7 continua perto de 3 horas.

**Caixotes**
- [x] [Claude] O prêmio muda com a região do caixote e não com a renda do jogador.
- [x] [Claude] O rebirth multiplica o prêmio.
- [ ] [Você] Um caixote de uma região nova parece valer a viagem.

**Venda de ovos**
- [x] [Claude] O ovo sai da mochila e paga o valor mostrado, uma vez só.
- [x] [Claude] Não dá para vender um ovo que está no slot, nem longe da loja.
- [ ] [Você] As abas "Criaturas" e "Ovos" são fáceis de entender. Cancelar mantém o ovo.

**Teclas nos slots**
- [x] [Claude] E segue e para de seguir; F coloca, substitui e guarda.
- [x] [Claude] Com ovo pronto, E choca. Ovo chocando não é substituído.
- [x] [Claude] Com a mochila cheia, F com a mão vazia avisa e não perde a criatura.
- [ ] [Você] Os botões na tela funcionam no celular.

**Bastão em quem está caído**
- [x] [Claude] Quem está caído, ou levantou há menos de 2 s, não é golpeado.
- [x] [Claude] Depois dos 2 s, volta a poder ser golpeado.
- [ ] [2+] Dois jogadores batendo no mesmo não conseguem prendê-lo no chão.

**Upgrades do templo (4, 6, 8, 10 e 12 slots)**
- [x] [Claude] Os 5 upgrades são comprados em ordem, com o preço da placa.
- [x] [Claude] Os 14 slots cabem no celeiro, sem encostar nas paredes, na esteira nem no botão verde.
- [x] [Claude] Dá para usar o último par de slots, e ele continua ocupado depois de sair e voltar.
- [ ] [Você] O celeiro mais comprido continua agradável de percorrer.

## Etapa 2: parry
- [x] [Claude] Golpe dentro da janela de 0,5 s: quem bateu cai, e o alvo não.
- [x] [Claude] Golpe fora da janela: o alvo cai normalmente.
- [x] [Claude] Quem bateu carregando um ovo solta o ovo.
- [x] [Claude] Funciona carregando um ovo; a recarga de 3 s é respeitada.
- [x] [Claude] Não defende do guardião, e não funciona no tutorial nem na zona segura.
- [x] [Claude] Pegar um ovo põe o bastão na mão, com o ovo na outra.
- [x] [Claude] Segurar o botão direito gira a câmera sem gastar o parry.
- [ ] [2+] A defesa é justa com a demora normal da internet.
- [ ] [Você] O botão "Parry" no celular é fácil de alcançar.

## Etapa 3: spawn e noite
- [x] [Claude] Foto e nome aparecem na base ocupada e somem quando o dono sai.
- [x] [Claude] O pódio troca quando a ordem muda e funciona com 1, 2 ou nenhum jogador.
- [x] [Claude] O quadro de renda não existe mais.
- [x] [Claude] O bônus é 10% com 1 ou 2 amigos, some quando eles saem e multiplica com o rebirth (amizade simulada).
- [ ] [2+] Um amigo de verdade no servidor dá +10%; dois amigos também dão +10%; sem amigo, some.
- [ ] [Você] O botão "Convidar" abre a tela de convite do Roblox.
- [ ] [2+] Os avatares do pódio são os dos jogadores certos.
- [ ] [Você] A noite fica escura de verdade, mas ainda dá para enxergar a praça.
- [x] [Claude] A luz volta ao normal depois da noite, também para quem entra durante ela.

## Etapa 4: diamantes e amuletos
- [x] [Claude] O save da versão anterior abre com 0 diamantes e o resto igual.
- [x] [Claude] Em muitos sorteios, sai cerca de 1 diamante a cada 10 minutos por criatura.
- [ ] [Claude] Com o jogador fora não gera diamante (conferido só no código).
- [x] [Claude] O botão verde entrega os diamantes uma vez só.
- [x] [Claude] Caixote dá 2 diamantes em cerca de 20% das vezes.
- [x] [Claude] Sem diamantes suficientes, a compra é recusada. Um amuleto não é comprado duas vezes.
- [x] [Claude] Só um amuleto de cada tipo fica equipado, e o multiplicador entra certo com rebirth e passes.
- [x] [Claude] O rebirth mantém diamantes e amuletos.
- [x] [Claude] Pacotes de Robux: entregues uma vez e só confirmados depois de salvos.
- [x] [Claude] Ritmo refeito com os amuletos.
- [ ] [Você] A loja de amuletos no celular.
- [ ] [Você] Uma compra real de um pacote, quando estiverem à venda.

## Etapa 5: máquina de fusão
- [x] [Claude] 2 iguais viram 1 com o próximo modificador e a melhor qualidade das duas.
- [x] [Claude] As duas originais somem, e um pedido duplo só funde uma vez.
- [ ] [Claude] Nada se perde se o jogador sair no meio (conferido só no código: a troca não tem pausa).
- [x] [Claude] Recusa: criaturas diferentes, modificadores diferentes, Divino, Fênix, a mesma criatura duas vezes.
- [x] [Claude] Com nenhuma, uma ou duas em slots, a nova vai para a mão, somem só as duas usadas e nada é duplicado.
- [x] [Claude] A criatura fundida rende mais que cada uma das duas usadas. Somar menos que as duas é aceito: decisão do dono.
- [ ] [Você] A janela deixa claro o que se perde e o que se ganha.

## Etapa 6: eventos sorteados
- [x] [Claude] Em muitos sorteios, um evento nunca repete o anterior, e os três aparecem.
- [x] [Claude] A espera é a do evento sorteado e começa no fim do anterior.
- [x] [Claude] Fúria: os ovos nos ninhos sobem 1 raridade e voltam ao normal no fim.
- [x] [Claude] Eclipse: os ovos nos ninhos sobem 1 modificador e voltam ao normal no fim.
- [x] [Claude] Ovo na mão no fim do evento: entregue, continua melhorado; de volta ao ninho, volta ao normal.
- [x] [Claude] O ovo do tutorial não muda.
- [ ] [Claude] Ovos carregados e caídos não mudam (conferido só no código).
- [x] [Claude] A noite que cairia no evento vem 30 s depois do fim.
- [x] [Claude] O raio respeita o aviso no chão e conta como golpe de guardião.
- [x] [Claude] O segundo raio devolve o ovo ao ninho. Quem está fora do círculo não é atingido.
- [x] [Claude] A Medusa abre inscrição, luta e, no fim, outro evento é sorteado.
- [ ] [Você] A cor de cada modificador deixa clara a diferença.
- [ ] [Você] Dá para fugir dos raios, e a noite dos dois eventos está clara o bastante.
- [x] [Claude] Os raios caem em momentos diferentes, e o espaço entre os círculos se mantém.
- [x] [Claude] Eclipse: os vampiros se assustam com a luz e, sem óleo, dão uma pancada no jogador, que cai e renasce na base.
- [x] [Claude] Nas 7 regiões, dá para buscar o ovo mais distante e voltar à luz com 2 s de óleo de sobra (guardiões parados).
- [x] [Claude] No fim do Eclipse, a luz volta ao normal, e a lua, os vampiros, os postes e as lanternas somem.
- [x] [Claude] Abertura da Fúria e do Eclipse: todos voltam à base, o ovo na mão se perde sem ser entregue, o paredão fecha com o nome do evento e cai no fim.
- [x] [Claude] O aviso do evento só aparece depois da cena. A noite não cai durante ela, e a cena espera a noite acabar.
- [ ] [Você] As duas cenas de abertura: ritmo, música e sons.
- [ ] [Você] As cenas no celular: travam? Cabem na tela?
- [ ] [2+] Todos veem a mesma cena ao mesmo tempo, e quem entra no meio dela vê o paredão fechado.
- [ ] [Você] O óleo, a velocidade e o número de vampiros estão na medida, no computador e no celular.
- [ ] [Você] Os sons dos vampiros e da lanterna.
- [ ] [2+] Cada jogador vê os mesmos vampiros, a lanterna dos outros e a pancada em outro jogador.
- [ ] [2+] O chefe continua funcionando com o novo sorteio.

## Etapa 7: trocas
- [x] [Claude] As criaturas trocam de dono sem sumir nem duplicar.
- [x] [Claude] Se um dos dois sair em qualquer momento antes do fim, nada muda.
- [x] [Claude] Se o save falhar, nenhum dos dois perde nem duplica criaturas.
- [x] [Claude] Mudar a oferta desfaz as confirmações e a contagem.
- [x] [Claude] Cancelar durante a contagem funciona para os dois.
- [x] [Claude] Recusa: mais de 6, ovos, Fênix, criatura de outro jogador, criatura vendida ou fundida no meio, mochila sem espaço.
- [x] [Claude] Criatura 2 ou mais regiões à frente é bloqueada, com o motivo na tela.
- [x] [Claude] Criatura recebida não dá o prêmio do Índice.
- [x] [Claude] Falha, queda do servidor ou saída em cada gravação da troca (simulado): cada criatura continua com um só dono.
- [x] [Claude] Uma troca interrompida é resolvida ao entrar de novo.
- [x] [Claude] Entrar em uma região não conta; levar o ovo dela até a base conta.
- [x] [Claude] Saves antigos ganham a região alcançada sem perder nada.
- [x] [Claude] Uma criatura do slot que está seguindo pode ser trocada, e some do templo.
- [ ] [2+] Uma troca completa entre duas contas reais; as duas saem, voltam e conferem.
- [ ] [Você] Fica claro quem oferece o quê, e a contagem dá tempo de desistir.

## Tela de carregamento
- [x] [Claude] A tela aparece antes de tudo e só some depois que o progresso chega.
- [x] [Claude] Ao abrir, o dinheiro, a Velocidade e o tutorial já estão na tela.
- [x] [Claude] A barra só anda pelo que já chegou e termina em 100%.
- [x] [Claude] A logo, a barra e a dica cabem no computador, no iPhone 13 e no Galaxy A06.
- [x] [Claude] A cena de entrada começa sem falha quando a tela some.
- [x] [Claude] Sem a logo e sem as nuvens, o nome escrito aparece e o jogo abre.
- [ ] [Você] No celular, o texto cabe e nada é apertado por baixo dela.
- [ ] [Você] No jogo publicado, com o seu progresso de verdade.

## Fada da artista
- [x] [Claude] Parada no slot, batendo as asas.
- [x] [Claude] Seguindo: voa inclinada quando se move e volta à animação parada quando para.
- [x] [Claude] Ataque com a bola de magia, uma vez por segundo.
- [x] [Claude] Na mão, nas fotos e com os quatro modificadores.
- [ ] [Você] Atacando um caixote e a Medusa em uma partida normal.
- [ ] [Você] O tamanho dela e a força das cores dos modificadores estão bons.
- [ ] [Você] No celular, sem travar com várias fadas na base.
- [ ] [Você] Aparece certa no jogo publicado.

## Centauro da artista
- [x] [Claude] Parado no slot, galopando ao seguir e atacando um caixote de verdade.
- [x] [Claude] Pisão com anel e terra no chão; cotovelos dobram sem buraco.
- [x] [Claude] Com os quatro modificadores; a Fada continua igual.
- [ ] [Você] Tamanho e ataque em uma partida normal, e contra a Medusa.
- [ ] [Você] No celular, sem travar com várias criaturas da artista na base.

## Aparência dos modificadores
- [x] [Claude] Os quatro na Fada, no Centauro e em uma criatura de blocos; nenhum fica escuro demais.
- [x] [Claude] Divino na mão, no slot, seguindo e na fusão, com a auréola acompanhando a cabeça.
- [x] [Claude] 12 Divinos na mesma base sem estourar a luz, a 60 quadros por segundo no PC.
- [ ] [Você] Cada modificador parece mais especial que o anterior.
- [ ] [Você] No celular, com várias bases cheias, sem travar.

## Lojas, templos e esteiras da artista
- [x] [Claude] As três lojas no lugar, sem a placa "Vender" e com a máquina de fusão em inglês.
- [x] [Claude] Os 6 templos, comprando um a um; as criaturas vão junto quando os slots mudam de lugar.
- [x] [Claude] Os slots do passe cabem em todos os templos (regra testada nos 6; vistos no jogo no 1º, no 4º e no 6º).
- [x] [Claude] Nascer no círculo, subir a escada e andar até o fundo do último templo.
- [x] [Claude] As 7 esteiras, a compra em cima da esteira e a volta ao nível 1 no rebirth.
- [x] [Claude] Subir na esteira ao chegar perto, ficar nela com uma tecla de andar apertada, sair com o pulo e soltar no teleporte.
- [x] [Claude] A lona rola para trás de quem corre, e as 7 esteiras têm as cores e o brilho do arquivo (lava acesa na 4ª).
- [ ] [Você] A grama, as paredes e as pedras da zona segura estão como no molde.
- [ ] [Você] A distância em que a esteira puxa o jogador está boa, sem puxar quem só queria passar.
- [ ] [Você] Entrar na esteira e pular dela no celular.
- [ ] [Você] Abrir as três lojas, vender e fundir em uma partida normal.
- [x] [Claude] Ver outro jogador correndo na esteira dele, chegando andando (2 jogadores no Studio).
- [ ] [2+] Várias bases com o último templo, no celular, sem travar.
- [ ] [Você] Aparece tudo certo no jogo publicado.

## Correções do teste com amigos (27/12/2026)
- [x] [Claude] Templo 25% maior: subir a escada, andar até o fundo e subir na esteira no lugar novo.
- [x] [Claude] A câmera a 30 studs não bate em nada dentro do último templo, e só o lado que a tapa some.
- [x] [Claude] Slots do passe roxos e no fundo, nos 6 templos; sem o passe, não aparecem.
- [x] [Claude] E coloca com um toque e só guarda segurando; F faz seguir.
- [ ] [Você] Substituir segurando E, e as teclas no celular e no controle.
- [ ] [2+] Uma luta inteira contra a Medusa com metade da vida (só a regra foi testada).
- [ ] [Você] O tamanho do templo e a transparência estão bons jogando.

## Velocidade muda o andar (27/12/2026)
- [x] [Claude] O andar sobe com a Velocidade, de 16 a 80 studs/s, e a criatura não o muda.
- [x] [Claude] A tela mostra o multiplicador da criatura ("600K x10").
- [x] [Claude] Regiões 3 a 7, com a Velocidade típica: com uma criatura Incomum da região anterior escapa; sem ela é alcançado.
- [x] [Claude] Pedras, tentáculos, veneno, portais e a antiga pancada do Oni continuam desviáveis nas velocidades novas.
- [x] [Claude] Dentro do templo (escada incluída) o andar fica em 1x, e volta a 5x ao sair.
- [ ] [Você] Controlar o personagem a 5x, no corredor e na praça, no computador e no celular.
- [ ] [2+] Ver outro jogador andando a 5x, com a criatura atrás dele.

## Exército de yokais do Oni (27/12/2026)
- [x] [Claude] Quem corre reto é pego pelo círculo; quem vai para a abertura sai.
- [x] [Claude] O círculo e a emboscada se repetem, e nada sobra na tela quando a fuga acaba.
- [x] [Você] A dificuldade está boa.
- [ ] [Você] Fugir do Oni no celular.
- [ ] [2+] Ver de fora outro jogador fugindo do Oni.

## Janelas novas e aviso dos eventos (27/12/2026)
- [x] [Claude] Loja, Rebirth, Índice, Diário, Recompensas, Criaturas, Chances, Vender, Amuletos, Fusão e "Você voltou!" abrem sem erro.
- [x] [Claude] Resgatar o Diário, comprar amuleto, equipar melhores, fundir, vender e renascer pelos botões novos.
- [x] [Claude] "Resgatar tudo" do Índice paga as criaturas e a região completa de uma vez, e só uma vez.
- [x] [Claude] O aviso da Fúria e o do Eclipse aparecem por cima das janelas; o lembrete fica no topo.
- [ ] [Você] Ler e tocar em tudo no celular.
- [ ] [Você] Ver os preços na Loja quando os passes e pacotes estiverem à venda no Creator Hub.
- [x] [Você] O som do aviso dos eventos.
- [ ] [2+] A janela de troca com o visual novo.

## Coleta automática, nome do seguidor e dia na arena (27/12/2026)
- [x] [Claude] O nome do Ifrit fica em cima dele, seguindo o jogador e no templo.
- [x] [Claude] Com noite no mapa, a arena continua de dia; quem sai da luta volta a ver a noite.
- [x] [Claude] O texto em cima do botão mostra dinheiro, multiplicador e diamantes, no 1º e no 6º templo.
- [x] [Claude] Com o passe, tudo é coletado sozinho e o botão fica azul; sem ele, volta ao verde com a plaquinha.
- [ ] [Você] Comprar pela plaquinha e pela Loja, quando o passe estiver à venda.
- [ ] [2+] Um jogador na luta (dia) e outro no mapa (noite) ao mesmo tempo.

## Placa de Velocidade dos guardiões (27/12/2026)
- [x] [Claude] As 7 placas mostram o requisito e mudam de cor com a Velocidade e com a criatura que segue.
- [ ] [Você] Ler as placas no celular.

## Barra de itens com fotos, bastão e estilingue (27/12/2026)
- [x] [Claude] Fotos de criaturas, ovos, bastão e estilingue; toque e teclas põem e tiram da mão; a grade do "+N" troca o item para a barra.
- [x] [Claude] A barra volta depois de renascer e some com uma janela aberta.
- [x] [Claude] Com 2 jogadores, o golpe e o acerto do bastão aparecem nas duas telas.
- [x] [Claude] O estilingue atira na luta e tira vida da Medusa.
- [ ] [Você] A barra no celular: tamanho dos slots e se não atrapalha o botão de pular.
- [ ] [Você] Os sons do bastão e do estilingue.

## Um bastão por rebirth (27/12/2026)
- [x] [Claude] O rebirth troca o bastão na hora, também na mão, e o novo continua depois de renascer.
- [x] [Claude] Os 4 bastões, a recarga de cada um e a janela de Rebirth com as fotos.
- [ ] [Você] Bater com cada bastão e ver se a recarga está boa.

## Músicas, ambientes e clima (27/12/2026)
- [x] [Claude] Cada lugar troca de música aos poucos; na perseguição, a do lugar para e depois volta.
- [x] [Claude] Os lobos e o trovão tocam em horários sorteados.
- [x] [Claude] Neve, areia com rajada e pétalas aparecem na região certa, a 60 quadros por segundo no computador.
- [ ] [Você] O volume das músicas junto com os outros sons.
- [ ] [Você] A neve, a areia e as pétalas no celular, sem travar.

## Configurações de som (27/12/2026)
- [x] [Claude] O botão fica na linha dos ícones do Roblox, no computador e em um iPhone simulado.
- [x] [Claude] Arrastar, tocar na barra e silenciar mudam o volume certo, com mouse e com toque.
- [x] [Claude] O servidor guarda os volumes, e um save antigo começa em 100%.
- [ ] [Você] Mudar os volumes, sair, entrar de novo e conferir que ficaram.
- [ ] [Você] Ver o botão em um celular de verdade.

## Cena de entrada (27/12/2026)
- [x] [Claude] A cena inteira: rasgo, paraíso, mão de Zeus, queda dentro do raio, impacto único, energia saindo do corpo e câmera atrás do jogador, a 60 quadros por segundo no computador.
- [x] [Claude] O paraíso com profundidade: a câmera entra no rasgo, e o braço de Zeus não atravessa nada.
- [x] [Claude] Entrar durante a noite: a cena fica de dia, e a noite volta no fim.
- [x] [Claude] No fim, câmera, tela e botões voltam, e a marca preta some.
- [x] [Claude] Quem nasce antes de o chão chegar volta para a base, e a cena acontece.
- [x] [Claude] A janela "Você voltou!" só abre depois da cena.
- [ ] [Você] Os sons: céu rachando, harpa, raiva de Zeus, lançamento e impacto.
- [ ] [Você] A cena no celular: quadros por segundo e enquadramento, deitado e em pé.
- [ ] [2+] Entrar em um servidor com outros jogadores, e durante o Eclipse.

## Animações do personagem (27/12/2026)
- [x] [Claude] Corrida, pulo e os três golpes em sequência, parado e correndo.
- [x] [Claude] Com 2 jogadores: o outro vê o golpe, e quem apanha cai e se levanta.
- [x] [Você] Os golpes e o pulo.
- [x] [Você] A corrida nova, no lugar da que parecia patinação.
- [ ] [Você] A pose parada neutra.
- [ ] [Você] A corrida com a Velocidade no máximo (5x).
- [ ] [Você] O golpe com um ovo na outra mão.

## Cenário vivo (28/12/2026)
- [x] [Claude] Os 9 lugares (praça, 7 regiões e céu) montam sem erro no jogo.
- [x] [Claude] No computador, 60 quadros por segundo correndo pelas 7 regiões.
- [x] [Claude] Os coelhos fogem do jogador e se escondem.
- [x] [Claude] Noite: postes, vaga-lumes, constelações e meteoros.
- [x] [Claude] A cena de entrada termina com a câmera no lugar e o cenário montado.
- [ ] [Você] A aparência de cada região, da praça e do céu, de dia e de noite.
- [ ] [Você] No celular: quadros por segundo e tempo para abrir o jogo.
- [ ] [Você] Roubar e fugir em cada região: nenhum enfeite atrapalha a visão do ovo ou do guardião.
- [ ] [Você] A Fúria dos Deuses com o cenário novo.
- [ ] [2+] Dois jogadores perto dos mesmos bichos.

## Ajustes do teste com amigos (28/12/2026)
- [x] [Claude] Os três pilares, com as poses e os objetos na mão (2º e 3º com cópias do avatar).
- [x] [Claude] Menos partículas na Floresta Encantada, nos Reinos Nórdicos e na Floresta dos Yokais.
- [x] [Claude] Na Floresta dos Yokais só toca a música.
- [x] [Claude] Cena da fusão na janela: fotos tremendo, batida, chance subindo, elogio, e a lista volta com a criatura nova.
- [x] [Claude] Adiantar a cena com toques e fechar a janela no meio: nada se perde, e a janela reabre normal.
- [x] [Claude] A roleta do ovo continua com os anéis, brilhos e confete.
- [x] [Claude] Os 7 caixotes novos: rachaduras, pedaços caindo, quebra e balões com dinheiro, Velocidade e diamantes.
- [x] [Claude] Criatura de região anterior não causa dano e abre o aviso; a da região e a de uma mais avançada quebram.
- [x] [Claude] Com 14 caixotes no mapa, 60 quadros por segundo no computador.
- [x] [Claude] Prêmio do caixote 30% maior em dinheiro e Velocidade, com os mesmos diamantes.
- [x] [Claude] "Melhor seguidor" tira a melhor da mochila, põe no slot e ela passa a seguir.
- [x] [Claude] Dano nas janelas Criaturas, Índice e Troca, e fotos na lista da Troca.
- [ ] [Você] A gaveta de criatura fraca durante uma fuga, e o som dela.
- [ ] [Você] A aparência dos 7 caixotes e os sons deles.
- [ ] [Você] Os caixotes no celular: quadros por segundo e tamanho dos balões.
- [ ] [2+] Dois jogadores no mesmo caixote: os dois veem as rachaduras, e cada um só os seus balões.
- [ ] [Você] Os sons e o ritmo da cena da fusão, e a cena no celular.
- [ ] [Você] As poses do pódio e a quantidade de partículas.
- [ ] [2+] O pódio com três jogadores de verdade, com avatares de tamanhos diferentes.

## Pedidos dos testadores (28/12/2026)
- [x] [Claude] Bastão com 2 jogadores: distâncias, lados e corrida a 43 e 80 studs/s.
- [x] [Claude] Códigos do playtest, com o save parado no momento do primeiro código.
- [x] [Claude] No modo de teste, a troca aberta fecha, as novas são recusadas e uma compra só é entregue na próxima visita.
- [x] [Claude] A troca acontece 5 segundos depois de os dois confirmarem.
- [x] [Claude] O dano salta do caixote a cada golpe.
- [ ] [2+] O bastão está justo para quem bate e para quem apanha, pela internet.

## Bastão, esteira e destaque (28/12/2026)
- [x] [Claude] A barra de recarga do bastão só aparece depois do golpe, fica abaixo da barra da lanterna e some quando enche.
- [x] [Claude] Ritmo da esteira: acertando tudo, o Divino chega em 28 segundos; errar ou apertar sem parar derruba a barra.
- [x] [Claude] O servidor recusa acertos mais rápidos que o ritmo.
- [x] [Claude] O destaque troca quando a criatura mais rara muda e esvazia quando não há nenhuma.
- [x] [Claude] Defesa: o bastão cruza na frente do rosto, parado e correndo, com as pernas no passo.
- [ ] [2+] Defesa: levar um golpe de verdade e ver o corpo recuar e devolver.
- [x] [Claude] Coleta Automática no tutorial: o botão só fica azul depois do passo de coletar, já coletando sozinho.
- [x] [Claude] Botão de defender: escudo, dica do mouse e relógio da recarga.
- [x] [Claude] Aura da esteira: cinco níveis, vista pelos dois jogadores, some ao zerar.
- [ ] [Você] Aura e botão de defender no celular: aparência e fluidez.
- [ ] [Você] Ritmo: dificuldade, sons e aparência, com alguém jogando de verdade.
- [ ] [Você] Ritmo no celular: tocar na tela, o botão de pular e sair andando.
- [ ] [2+] O destaque de um jogador visto por outro.

## Ovo rachado, cenários e portais (28/12/2026)
- [x] [Claude] O ovo aguenta 5 quedas e racha na sexta, com o balão vermelho; o ninho fica vazio.
- [ ] [2+] O ovo racha com quedas de jogadores diferentes, e os dois veem o balão.
- [ ] [Claude] A conta de quedas zera quando o ovo volta ao ninho.
- [ ] [Claude] O balão dos prêmios do caixote continua igual.
- [x] [Claude] Índice com o cenário atrás do nome de cada região; Criaturas com o cenário e o nome da região.
- [x] [Claude] Placar da tela com "/s"; mural novo; portais no lugar das faixas com o nome.
- [ ] [2+] O mural com vários jogadores: fotos, nomes e medalhas.
- [ ] [Você] Portais, mural e janelas no celular: aparência e fluidez.
- [ ] [Você] O som do ovo rachando.

## Ovos e ninhos das regiões (28/12/2026)
- [x] [Claude] Os 7 ninhos e os 42 ovos (7 regiões, 6 raridades) aparecem no corredor, maiores e mais enfeitados a cada raridade.
- [x] [Claude] Pegar, derrubar e devolver ao ninho; o ovo na mão, na barra de itens e no templo, com a aura.
- [x] [Claude] A noite renova os ovos e o ovo do templo choca normalmente.
- [x] [Claude] Os caixotes continuam rachando e quebrando.
- [x] [Claude] Fúria e Eclipse: os ovos melhorados trocam de aparência e voltam ao normal no fim.
- [ ] [Você] Aparência de cada ovo e ninho.
- [ ] [Você] Fluidez no celular, com um templo cheio de ovos raros.
- [ ] [2+] O ovo na mão de um jogador, visto por outro correndo.

## Modificador nos ovos e chances maiores (28/12/2026)
- [x] [Claude] O ovo com modificador tem o mesmo efeito da criatura, sem a pedra em cima, no ninho, na mão, na barra de itens e no templo.
- [x] [Claude] A janela Chances mostra os valores novos.
- [x] [Claude] `luau tests/run.luau` com as chances novas.
- [ ] [Você] Aparência dos ovos com modificador.
- [ ] [Você] Ritmo do jogo com as chances novas.

## Volume e câmera das cenas (28/12/2026)
- [x] [Claude] Cena de entrada: a rachadura inteira na tela, do começo ao lançamento do raio.
- [x] [Claude] Sons da entrada e da Fúria no nível dos outros sons do jogo, medidos no Studio.
- [ ] [Você] Ouvir as duas cenas: volume bom?

## Garantia de sorte, placas dos guardiões e ritmo (28/12/2026)
- [x] [Claude] A barra desce a cada ovo e sobe de 1 a 10; o décimo só dá Ótimo ou melhor, e a roleta só mostra essas três.
- [x] [Claude] Criatura dada como prêmio não mexe na barra; um save antigo começa do zero sem perder nada.
- [x] [Claude] A barra em um iPhone simulado e a regra na janela Chances.
- [x] [Claude] As 7 placas novas, do lado oposto ao guardião, sem tapar os ovos, verdes ou vermelhas com cadeado.
- [x] [Claude] Ritmo simulado com as chances novas, para quatro tipos de jogador.
- [ ] [Você] Aparência e som da barra; aparência das placas.
- [x] [Você] Esteira 7 a 10 bilhões (`MVP_Parametros.md`, seção 8.2).

## Basilisco da artista e lista nova da região 1 (28/12/2026)
- [x] [Claude] Basilisco: enrolado na base, rastejando, olhando em volta ao seguir, bote com veneno ao atacar, na mão, na barra de itens e no Índice.
- [x] [Claude] Os cinco modificadores no Basilisco.
- [x] [Claude] A troca das criaturas que mudaram, em cópias dos saves reais, sem gravar: nada se perde, tudo fica melhor e não se repete.
- [x] [Claude] Ao voltar: a janela do ganho fora do jogo e, depois dela, a das criaturas trocadas.
- [x] [Claude] Índice com 8 criaturas na região 1.
- [ ] [Você] Aparência, tamanho e animações do Basilisco.
- [ ] [Você] Entrar com o seu save e receber as criaturas novas.

## Mantícora da artista (28/12/2026)
- [x] [Claude] Sentada na base, com quatro modificadores e no pedestal; correndo, freando e se sentando ao seguir; patada ao atacar.
- [x] [Claude] Os riscos de garra à frente dela; a Mantícora na mão, na barra de itens e no Índice; o veneno do Basilisco verde.
- [ ] [Você] Aparência, tamanho e animações da Mantícora.

## Grifo da artista (28/12/2026)
- [x] [Claude] De pé na base, com os quatro modificadores; voando ao seguir e parado no ar; garras e penas ao atacar; na mão, na barra de itens e no Índice.
- [x] [Claude] Centauro, Basilisco, Mantícora e Grifo param à distância do próprio golpe, sem entrar num bloco do tamanho do caixote.
- [ ] [Você] Aparência, tamanho, altura do voo e animações do Grifo.
- [ ] [Você] O ataque das criaturas num caixote de verdade e no chefe.

## Pégaso da artista (28/12/2026)
- [x] [Claude] De pé na base, com os quatro modificadores; voando ao seguir; investida com anel de vento, encostando num bloco do tamanho do caixote; na mão, na barra de itens e no Índice.
- [ ] [Você] Aparência, tamanho, altura do voo e animações do Pégaso.

## Unicórnio da artista (28/12/2026)
- [x] [Claude] Na base, com os quatro modificadores; correndo ao seguir; magia do chifre, encostando num bloco do tamanho do caixote; na mão e na barra de itens.
- [ ] [Você] Aparência, tamanho e animações do Unicórnio.

## Fada das Trevas da artista (28/12/2026)
- [x] [Claude] Na base, com os quatro modificadores; voando ao seguir; bola negra com onda, encostando num bloco do tamanho do caixote; fumaça; na mão, na barra de itens e no Índice.
- [ ] [Você] Aparência, tamanho, fumaça e animações da Fada das Trevas.

## Ent Ancestral da artista (28/12/2026)
- [x] [Claude] Dormindo no ninho, despertando, correndo atrás do ladrão, golpeando, voltando e dormindo de novo.
- [x] [Claude] Sem o quadrado vermelho nas 7 regiões; ninho de folhas do Ent; nome nos 7 guardiões, e o do Ent andando com ele.
- [ ] [Você] O ninho de folhas e as cores dos nomes.
- [ ] [Você] Aparência, tamanho, passadas e golpe do Ent Ancestral, e se a parada de 0,6 s depois do golpe deixa a região fácil demais.
- [ ] [Você] O segundo golpe, a noite no meio da perseguição e o Ent Ancestral no celular.
- [ ] [2+] Dois ladrões seguidos na região 1.

## Criatura gigante ao nascer (28/12/2026)
- [x] [Claude] Com peças chegando atrasadas do servidor, a criatura nasce do tamanho certo.
- [ ] [Você] Chocar vários ovos no jogo publicado, sem nenhuma criatura gigante.

## Cervo Celestial (28/12/2026)
- [x] [Claude] Exclusivas na loja do spawn com o aviso, e venda recusada pelo servidor.
- [x] [Claude] Chegada ao sair da base (região 2 marcada por comando); cervo na mochila, contador na tela e renda em dobro.
- [x] [Claude] Despedida quando o tempo acaba: recusando, ele sai da mochila, do slot e de seguidor, e o 2x acaba.
- [x] [Claude] Com o passe ligado por comando: na despedida, a cena da fruta e do joinha; durante o teste, sem duplicar o cervo nem o 2x.
- [x] [Claude] Na despedida, o cervo vem do templo, por trás da câmera, com ele no slot e sem aparecer dois.
- [x] [Claude] Fúria no meio da cena: a câmera, os controles e a tela voltam ao normal. Leitura de saves antigos e estragados.
- [x] [Claude] Telas do cervo com raios e brilho centrados nele; banner grande do 2x Dinheiro na loja; textos coloridos em movimento. Banner comprado vai para o fim. Janela da loja reduzida ao tamanho de um celular.
- [ ] [Você] A loja nova e as telas do cervo em um celular de verdade (leitura e fluidez).
- [ ] [Você] Com os itens à venda: preço nos botões, que pulsam e brilham.
- [ ] [Você] As duas cenas, o ritmo delas, os textos e o preço, no computador e no celular.
- [ ] [Você] Roubar mesmo um ovo da região 2 e ver a chegada.
- [ ] [Você] Pôr o passe 2x Dinheiro à venda e comprar de verdade na tela da despedida.
- [ ] [Você] Sair no meio dos 10 minutos e voltar: o tempo continua de onde parou.

## Ovo rachando no slot, por raridade (28/12/2026)
- [x] [Claude] E coloca e racha o ovo; F só faz seguir.
- [x] [Claude] As 6 animações vistas por capturas, com ovos das 7 regiões e com os modificadores Cósmico e Divino.
- [x] [Claude] Depois do ovo, a criatura, a contagem e a roleta seguem iguais, e a tela volta ao normal.
- [x] [Claude] Ir para longe, morrer ou a Fúria começar no meio: a criatura aparece no slot, sem efeito nem som sobrando.
- [x] [Claude] Dois ovos seguidos, ovo aberto de longe (janela) e o ovo automático do tutorial.
- [x] [Você] Escolher os sons da rachadura, da casca e do "plim".
- [ ] [Você] O ritmo de cada raridade, e se a do Mítico (7 s) não é longa demais.
- [ ] [Você] A fluidez no celular.

## Cervo Celestial da artista (28/12/2026)
- [x] [Claude] Modelo novo no slot, no pedestal, na mão, seguindo, na barra de itens, na janela de Criaturas, na loja e nas telas do cervo.
- [x] [Claude] Chegada inteira: galope no céu, espiral, passos com os cascos no chão, cabeça baixa no carinho.
- [x] [Claude] Despedida pelos dois caminhos: ele vai embora voando e sai da mochila; com o passe ligado por comando, come a fruta e fica.
- [x] [Claude] Cabeçada contra um caixote da região 1: os chifres encostam nele.
- [ ] [Você] O tamanho do cervo e as três animações feitas por nós: andar, baixar a cabeça e comer.
- [ ] [Você] As cenas em um celular de verdade (fluidez).

## Criaturas da região 2 da artista (28/12/2026)
- [x] [Claude] Raridades da lista: Sátiro Comum, Quimera Incomum, Harpia Rara, Cérbero Épico, Hidra Lendária, Medusa Mítica.
- [x] [Claude] Quem já tinha uma que mudou recebe outra melhor, no mesmo slot.
- [x] [Claude] Sátiro, Quimera e Harpia no slot, seguindo o jogador, no Índice e atacando um caixote da região 2.
- [ ] [Você] O tamanho das três, a aura da Harpia e o pisão do Sátiro.
- [ ] [Você] A fluidez no celular com várias Harpias na base (20 mil triângulos cada).

## Cérbero, Hidra e Medusa da artista (30/12/2026)
- [x] [Claude] Os três no slot, na barra de itens e no Índice; a Medusa também no pedestal.
- [x] [Claude] Poses de cada animação: bocas fechadas sem a língua aparecer, pálpebras, corrida e voo.
- [x] [Claude] Golpe dos três na frente de um caixote da região 2; o Cérbero também tirando vida dele.
- [x] [Claude] Modelos antigos de blocos da região 2 retirados.
- [ ] [Você] O tamanho dos três e o efeito de cada ataque.
- [ ] [Você] A Hidra andando: voa baixo e pousa ao parar.
- [ ] [Você] A fluidez no celular com Medusas na base (132 peças cada, a mais pesada até agora).

## Regiões 4 e 7 da artista (30/12/2026)
- [x] [Claude] As 12 criaturas no lugar dos blocos: paradas, andando e atacando, com as cores do arquivo.
- [x] [Claude] Nos slots do templo (8 delas), na vitrine e no Índice (6 de 6 em cada região).
- [x] [Claude] As 12 atacando um bloco do tamanho do caixote da região 4: a distância e os efeitos certos, que somem no fim, a 60 FPS no computador.
- [x] [Claude] Um save com Peixe Abissal, Serpente Marinha, Kitsune e raridades antigas: cada uma vira outra melhor, no mesmo slot, e a janela da troca mostra os nomes antigos.
- [ ] [Você] O tamanho e os efeitos do ataque de cada uma agradam?
- [ ] [Você] As mãos do Kappa: no arquivo da artista elas somem na animação parada; no jogo ficam visíveis.
- [ ] [Você] Uma base cheia delas em um celular de verdade.
- [ ] [Você] Enviar `Traducao/textos.csv` de novo ao Creator Hub: há nomes novos.

## Loja nova, rastros, polir e festa (28/12/2026)
- [x] [Claude] Cada pacote entrega o que promete; o Pacote da Região vai da região mais distante para a primeira.
- [x] [Claude] Festa do Servidor: banner, confete, foto, nome e tempo na tela; soma com o 2x pessoal (3x).
- [x] [Claude] Comprar, equipar e tirar um rastro; ver o rastro correndo.
- [x] [Claude] Polir uma criatura no templo, acelerar um ovo e o Choco Rápido.
- [x] [Claude] Sem diamantes: o aviso aparece e leva à parte certa da loja.
- [ ] [Claude] Com os itens criados: preço e selo de "+%" nos botões.
- [ ] [2+] A festa e o rastro vistos por outro jogador, e a mensagem no chat.
- [ ] [2+] Troca de uma criatura polida.
- [ ] [Você] O visual e a fluidez da loja no celular.
- [x] [Claude] Rastros novos: bola grudada no corpo, partículas de cada tema e cauda na velocidade máxima; loja abre em Comprar, com as imagens.
- [ ] [Você] Os 16 rastros: quais ficaram bons.

## Ovo de presente dos novatos (29/12/2026)
- [x] [Claude] Jogador novo vê o ovo Mítico Divino da região 1, com o tempo correndo e "Volte amanhã" em onda.
- [x] [Claude] O ovo muda quando o jogador chega a outra região.
- [x] [Claude] O servidor recusa: antes da hora, de longe, no tutorial e com a mochila cheia.
- [x] [Claude] Com a espera zerada pelo comando de teste, a tecla E entrega o ovo certo e o pedestal some.
- [x] [Claude] Com o save gravado e lido de novo, o pedestal não volta.
- [ ] [Você] O tamanho do ovo, os textos e o visual em cada região.
- [ ] [Você] No jogo publicado, sair, voltar no dia seguinte e pegar o ovo.
- [ ] [2+] Outro jogador vê o ovo, mas não o texto nem a opção de pegar.

## Medusa fora do sorteio (29/12/2026)
- [x] [Claude] Só a Fúria e o Eclipse são sorteados, cada um com 20 minutos de espera.

## Setinhas do tutorial (29/12/2026)

- [x] [Claude] Os 7 passos do começo ao fim, com a trilha indo até cada destino e subindo a escada do templo.
- [x] [Claude] As setinhas andam em direção ao destino; na fuga ficam verdes.
- [x] [Claude] Com o destino às costas, a seta aos pés do jogador aponta para trás.
- [x] [Claude] A trilha some enquanto o ovo racha e depois do último passo.
- [x] [Claude] Ovo caído na fuga e volta ao passo 1, e a trilha a partir das bases das pontas.
- [x] [Claude] Cartões do tutorial e da noite no canto esquerdo: um embaixo do outro, e a cada passo um sai e outro entra, também depois do ovo rachar.
- [x] [Claude] Sem altura acima dos botões (simulado), os cartões ficam ao lado deles.
- [ ] [Você] Jogar o tutorial no celular: a trilha se entende sem ler o texto? Os sons agradam?

## Correções depois da publicação (31/12/2026)

- [x] [Claude] Tutorial com 8 passos: depois do ovo rachar, pede para a criatura seguir o jogador, e só avança quando ela segue (tecla F de verdade).
- [x] [Claude] Letras e seta do passo de seguir no computador e no Galaxy A06 (simulador), sem cobrir o placar nem os botões.
- [x] [Claude] Baihu: quem já tinha favoritado toca em "Sim" e a tarefa vale; "Não" continua recusando.
- [x] [Claude] "Maior sorte": a maior "1 em X", de qualquer região; ganhar uma exclusiva não muda o pedestal.
- [x] [Claude] Loja: "Exclusiva: não pode ser vendida" é achada pela tradução (tabela temporária no Studio).
- [ ] [Você] Enviar o Traducao/textos.csv no Creator Hub e ver em português: loja, nome do Baihu, "Maior sorte" e o passo novo.
- [ ] [Você] Sua namorada consegue pegar o Baihu no jogo publicado.

## Antes do lançamento
- [ ] [Você] Decidir se a Medusa volta ao sorteio: `enabled = true` em `EventConfig`.
- [x] [Claude] Os códigos do playtest foram apagados do jogo (29/12/2026).
Ficou pendente das fases anteriores:
- [ ] [Você] Uma compra real de um passe e de um pacote.
- [ ] [2+] A etiqueta VIP no chat, vista por outro jogador.
- [ ] [Você] Uma sessão inteira no celular.
- [ ] [2+] Um servidor com 7 jogadores.
- [ ] [Você] Entrar no jogo publicado depois de um rebirth e conferir que está tudo lá.

## Minotauro da artista (29/12/2026)
- [x] [Claude] Dormindo, despertando, perseguindo, chifrada com efeito e a volta, sem erros no console.
- [x] [Claude] Investida: para, abaixa a cabeça e raspa o casco durante o aviso de 1 s; corre reto de cabeça baixa; volta à corrida normal.
- [x] [Claude] O Ent Ancestral, que usa o mesmo código, continua despertando, perseguindo e golpeando.
- [ ] [Você] Aparência, tamanho, passadas e poeira do Minotauro, e se a parada de 0,6 s depois do golpe deixa a região fácil demais.
- [ ] [Você] O segundo golpe, a noite no meio da investida e o Minotauro no celular.

## Pedidos dos playtesters (29/12/2026)
- [x] [Claude] Aura da esteira nos níveis PERFEITO, PERFEITÍSSIMO e DIVINO: a skin aparece inteira de frente, de lado e de costas.
- [x] [Claude] Fúria e Eclipse: 20 min de espera e 90 s de duração, medidos no jogo; o aviso fica 3,2 s na tela.
- [x] [Claude] Selo do multiplicador de x1,4 a x106, igual à conta do servidor, com a cor de cada nível e o arco-íris no máximo.
- [x] [Claude] Velocidade com a seguidora em laranja e a base ao lado; sem ela, só a base em branco.
- [x] [Claude] Bônus de 2x, Cervo e Festa ao mesmo tempo cabem na tela do celular (simulador).
- [x] [Claude] Janela da criatura ganha, com foto, renda e dano.
- [x] [Claude] Avisos de baixo com a cor e o ícone do ganho (dinheiro, diamantes, ovo, 2x, vários juntos); os que não são ganho seguem escuros.
- [ ] [Você] A aura no celular e com a sua skin. As cores do selo agradam?
- [ ] [Você] O aviso do evento, agora mais curto, dá tempo de ler?
- [ ] [Você] Enviar `Traducao/textos.csv` de novo ao Creator Hub: há textos novos.

## Tela do celular mais limpa (29/12/2026)
- [x] [Claude] iPhone 13 e Galaxy A06 (simulador), com tutorial, Festa, 2x e Cervo juntos: tudo na coluna da esquerda, nada no meio da tela.
- [x] [Claude] Lembrete do evento menor e em uma linha.
- [x] [Claude] Ovos renascendo depois da noite no celular: título e uma linha, um ovo de cada vez.
- [x] [Claude] No PC, a lista completa dos ovos e o cartão acima dos botões continuam; a Festa fica acima dos outros bônus.
- [ ] [Você] Em um celular de verdade: dá para ler cada ovo em 1,8 s?

## Níveis de qualidade e volume (29/12/2026)
- [x] [Claude] Os 4 níveis no PC: bichos, sombras, partículas e detalhes mudam na hora, sem erros; custo de cada um em `MVP_Parametros.md`.
- [x] [Claude] No celular (simulador) abre em Leve e sobe até Alta; com os quadros travados de propósito em 27 FPS, volta a Leve e espera antes de tentar de novo.
- [x] [Claude] A janela cabe no Galaxy A06, e a escolha chega aos dados do jogador.
- [x] [Claude] Música e ambiente a 75%, efeitos a 100%.
- [ ] [Você] Escolher um nível, sair, entrar de novo e conferir que ficou.
- [ ] [Você] Em um celular de verdade, melhor ainda se for fraco: em que nível o automático para? O jogo fica liso?
- [ ] [Você] O novo volume da música e do ambiente.
- [ ] [Você] Enviar `Traducao/textos.csv` de novo ao Creator Hub: há textos novos.

## Lojas com aro, amuletos novos e ataques (29/12/2026)
- [x] [Claude] Os três aros abrem a loja certa, sair fecha, e o X deixa fechada enquanto o jogador está no aro.
- [x] [Claude] Vender tudo: o primeiro toque pergunta, o segundo vende as 4 criaturas e soma o dinheiro.
- [x] [Claude] Amuletos: comprar, entrar equipado, recusar repetido; ganho na placa da esteira e "(2x)" no tempo do ovo. A janela no PC e no iPhone 13 simulado.
- [x] [Claude] "ZONA SEGURA" fixa: lida da praça, não gira quando a câmera vira.
- [x] [Claude] O ovo de presente de outra base (simulada) some; o próprio continua.
- [ ] [2+] O ovo de presente com dois jogadores de verdade.
- [x] [Claude] Oni: colado na parede e correndo para a parede, a abertura fica no lado livre, e dá para sair.
- [x] [Claude] Veneno: em 4 fugas em linha reta, 3 foram pegas. Setas do Minotauro e portais novos aparecem e somem.
- [x] [Claude] A janela com as imagens dos anéis e as abas coloridas, com o anel e o multiplicador em uso.
- [ ] [Você] Preço e força dos amuletos, principalmente o último.
- [ ] [Você] O veneno ficou justo? E os rastros mais curtos?

## Chances por ovo e peso das regiões (29/12/2026)
- [x] [Claude] As chances de cada ovo somam 100% e o sorteio as respeita (testes).
- [x] [Claude] Um ovo Mítico da região 7 e um Épico da 4 abertos no Studio: saíram um Épico e um Raro, e o número subiu até 870,000 com os algarismos arredondados.
- [x] [Claude] O quadro do ovo aparece com o mouse em cima e some quando ele sai, mesmo com o ovo na mão; em um Galaxy A06 simulado, aparece ao pegá-lo.
- [x] [Claude] Os 6 botões ficam à direita, em 2 colunas de 3, sem cobrir o placar, o botão de pular nem o de parry, no computador e em um Galaxy A06 simulado.
- [ ] [Dono] Os 6 botões da direita são fáceis de tocar em um celular de verdade.
- [ ] [Você] O ovo do tutorial dá sempre Comum, e o de presente, sempre Mítico.
- [ ] [Você] Os testadores acham os números das últimas regiões mais empolgantes, e o ovo Mítico não frustra.

## Regiões 3, 5 e 6, Baihu e Thunderbird (30/12/2026)
- [x] [Claude] As 18 criaturas e as 2 exclusivas no lugar dos blocos: paradas e atacando um bloco do tamanho do caixote, com os efeitos.
- [x] [Claude] No templo (8 delas) e no Índice (6 de 6 em cada região, e as 3 exclusivas).
- [x] [Claude] Um save antigo: Fênix Celestial vira Thunderbird, e Salamandra, Cão Infernal, Troll e Ratatoskr viram outra melhor.
- [x] [Claude] Baihu: aviso do like, 30 s de espera, erro do favorito, comunidade conferida, pegar uma vez só, e o círculo some.
- [x] [Claude] Pacote Inicial: a compra simulada entrega o Thunderbird e o círculo some.
- [x] [Claude] As duas telas no computador e em um Galaxy A06 simulado.
- [ ] [Você] No jogo publicado: a tela de favoritar do Roblox abre e a tarefa conta? No Studio ela não abre em um lugar sem publicar.
- [ ] [Você] No jogo publicado: a tela de entrar na comunidade, com uma conta que não está nela.
- [ ] [Você] O tamanho e os efeitos do ataque de cada uma agradam?
- [ ] [Você] $350/s para o Baihu é pouco ou muito?
- [ ] [Você] Enviar `Traducao/textos.csv` de novo ao Creator Hub: há textos novos.

## Textos em inglês, criatura maior e Eclipse desligado (30/12/2026)
- [x] [Claude] Textos em inglês na tela principal, nas janelas, nos avisos e na revelação do ovo.
- [x] [Claude] As 742 linhas da tabela saem certas em português no tradutor do Roblox (testado no Studio).
- [x] [Claude] A criatura que segue o jogador está maior, e o ataque ao caixote continua do lado de fora dele (Leviatã).
- [x] [Claude] Depois de uma Fúria, o próximo evento é outra Fúria, em 20 minutos.
- [x] [Claude] Os textos em inglês cabem em um Galaxy A06 simulado (tela principal e janelas; Troca, Fusão, Criaturas e Amuletos só vazias).
- [ ] [Você] No Creator Hub: mudar o idioma de origem para inglês, apagar a tabela antiga e enviar `Traducao/textos.csv`.
- [ ] [Você] O tamanho da criatura que segue agrada?

## Guardiões das regiões 3 a 7, tentáculo e templos maiores (30/12/2026)
- [x] [Claude] Ciclope, Kraken, Jörmungandr, Esfinge e Oni com o modelo da artista: dormindo, de pé, correndo e golpeando.
- [x] [Claude] O tentáculo ergue o jogador, prende dentro da volta por 1,5 s e solta.
- [x] [Claude] Sete bases, uma no meio; templos dos 6 estágios, com os slots junto às colunas e o tapete livre.
- [x] [Claude] Subir a escada, atravessar o templo e voltar; placas, esteira, botão de coleta e pedestais no lugar.
- [x] [Claude] Cena de entrada, Cervo Celestial e Fúria com a praça nova; tela de um Galaxy A06 simulado.
- [ ] [Você] No Creator Hub: baixar o limite de jogadores por servidor de 8 para 7.
- [ ] [Você] O tamanho dos templos, a largura do tapete e o tamanho dos guardiões agradam?
- [ ] [Você] Roubar um ovo do Kraken e ser pego pelo tentáculo: dá para entender o que aconteceu?
- [ ] [2+] Dois jogadores: um vê o outro preso no tentáculo.

## Guardiões maiores e arco dos ovos aberto (30/12/2026)
- [x] [Claude] Os 7 dormindo atrás dos ovos, com os 6 ovos à vista de quem entra na região.
- [x] [Claude] Os 7 perseguem e golpeiam quem para; quem tem o requisito e corre escapa do Minotauro.
- [x] [Claude] A faixa da investida acompanha o Minotauro, e os caixotes não caem sobre os ovos.
- [ ] [Você] O tamanho de cada um agrada? Jörmungandr, Minotauro e Ente Ancestral foram diminuídos em 1,5x a seu pedido.
- [ ] [Você] A fuga continua justa com o alcance maior dos golpes?

## Slots e criaturas maiores no templo (30/12/2026)
- [x] [Claude] Os slots cabem nos 6 templos, com e sem o passe, sem encostar em colunas (teste automático).
- [x] [Claude] No maior templo com o passe, as criaturas de asa larga não encostam nas vizinhas.
- [x] [Claude] O ovo racha no tamanho novo e a revelação enquadra a criatura.
- [ ] [Você] O tamanho dos slots e o espaço entre eles agradam?

## Itens da loja à venda (30/12/2026)
- [x] [Claude] Os 26 itens à venda, com o preço da tabela, no Creator Hub e nos botões da loja.
- [x] [Claude] Os 21 produtos entregam o valor exato, e o mesmo recibo nunca entrega duas vezes.
- [x] [Claude] Os 5 passes: renda 2x e Cervo; VIP (esteira, etiqueta, ganho offline); choque pela metade; 2 slots usáveis; coleta automática de dinheiro e diamantes.
- [x] [Claude] Compra simulada do Studio, do botão ao recibo: 2x por 10 minutos e Pacote Inicial.
- [x] [Claude] O 2x por tempo diz "dinheiro e Velocidade", e não mais "tudo".
- [ ] [Você] No jogo publicado, comprar um passe e um pacote barato com outra conta (o criador já tem todos os passes).

## Tela deitada no celular e placas de upgrade novas (31/12/2026)
- [x] [Claude] Em um iPhone 13 simulado, em pé, o jogo entra e vira sozinho para deitado.
- [x] [Claude] Placas do templo e da esteira: sem dinheiro (a barra enche), com dinheiro (mão e seta) e no máximo.
- [x] [Claude] Tocar na placa ou no botão compra; sem dinheiro, o botão abre o aviso de quanto falta.
- [ ] [Você] Depois de publicar, entrar com o celular em pé: a tela vira?
- [ ] [Você] As placas novas agradam, e um jogador novo entende que é para apertar?

## Modo automático da esteira, botão de sair e o "E" dos caixotes (31/12/2026)
- [x] [Claude] Trocar de modo e voltar: no automático nada cai, o ganho é 1x e o servidor recusa toques.
- [x] [Claude] Sair pelo botão e, no automático, pulando: o personagem vai para o círculo. Subir pulando não o expulsa.
- [x] [Claude] Os botões cabem em cima da barra de itens no computador e no celular mais baixo (Galaxy A06).
- [x] [Claude] O "E" do caixote some ao mandar atacar e volta quando o ataque para.
- [ ] [Você] Os botões, os textos e o ganho de 1x no automático agradam?
- [ ] [Você] No celular de verdade: trocar de modo e sair com o dedo.
- [ ] [2+] Dois jogadores: o "E" do caixote continua para quem não está atacando.

## Placas de upgrade e botão de coletar (31/12/2026)
- [x] [Claude] Os 6 templos novos carregam, com a placa, o botão e a área que coleta no mesmo lugar.
- [x] [Claude] Nada entra nas placas, e nenhuma das 7 esteiras encosta na dela.
- [x] [Claude] Coletar funciona no lugar novo, e o botão azul da Coleta Automática cobre o verde.
- [ ] [Você] As distâncias e as alturas agradam?

## Placa em cima dos caixotes (31/12/2026)
- [x] [Claude] Aparece de perto e de longe, em cima dos enfeites do caixote (regiões 1, 3, 4, 5 e 7), no computador e no celular mais baixo (Galaxy A06) simulado.
- [x] [Claude] Escondida no tutorial e no caixote marcado como atacado pelo jogador; volta depois, e sai quando ele quebra.
- [x] [Claude] Menor, e com 14 caixotes no mapa: no máximo uma placa por vez, e nenhuma a mais de 90 studs.
- [ ] [Você] Jogadores novos encontram os caixotes? A placa agrada?
- [ ] [Você] No celular de verdade: o tamanho está bom?

## Aviso vermelho ao atacar o caixote sem criatura (31/12/2026)
- [x] [Claude] Sem criatura, no tutorial e com criatura fraca: gaveta vermelha no alto, com som, e ela se fecha sozinha.
- [ ] [Você] O som e o texto agradam? Os jogadores agora entendem?

## Fúria sem tirar da esteira e valendo como noite (01/01/2027)
- [x] [Claude] Na esteira, no jogo de ritmo e no automático: o jogador não sai do lugar e ganha Velocidade durante a cena e depois.
- [x] [Claude] Fora da esteira, volta à base; com um ovo na mão, perde o ovo sem ele ser entregue.
- [x] [Claude] Todos os ovos são trocados na cena, e a contagem da noite recomeça em 5 min.
- [x] [Claude] O aviso dos ovos novos aparece depois do aviso da Fúria, sem um cobrir o outro.
- [ ] [Você] Deixar o jogo na esteira durante uma Fúria de verdade.

## Melhor seguidor é o melhor em tudo (01/01/2027)
- [x] [Claude] Com todas as combinações de região, raridade, modificador e qualidade, quem rende mais nunca perde em dano, Velocidade ou caixote.
- [x] [Claude] "Best follower" escolhe o Corvo Mágico em vez do Gato Sagrado, e ele quebra um caixote do Egito.
- [x] [Claude] Com as criaturas do testador, escolhe o Elemental de Lava Divino, que ataca um caixote de Atlântida; a Medusa é recusada lá.
- [x] [Claude] Nenhuma exclusiva perde renda nem Velocidade.
- [ ] [Você] Os testadores ainda acham o "Best follower" esquisito?

## Muro da Esfinge e som de erro da esteira (01/01/2027)
- [x] [Claude] O muro e os portais fecham o corredor de parede a parede, sem fresta, em qualquer posição.
- [x] [Claude] Em uma perseguição: atravessar o muro derruba o jogador e solta o ovo na hora; pelo azul, a fuga continua.
- [x] [Claude] O som de erro toca no minigame em cada erro, mais baixo a cada um seguido, e em um tom que caixas pequenas reproduzem.
- [ ] [Você] Os testadores entendem que precisam passar pelo portal azul? O visual agrada?
- [ ] [Você] O som de erro da esteira se ouve e está sutil o bastante?
- [ ] [Você] No celular de verdade: o jogo não trava quando o muro sobe?

## Diamantes no Diário e nas Recompensas (01/01/2027)
- [x] [Claude] Dias 2 e 6 do Diário entregam 200 e 1.000 diamantes; 5 e 20 min das Recompensas entregam 30 e 100.
- [x] [Claude] Os cartões das duas janelas mostram o diamante e a quantidade certa.
- [ ] [Você] Os testadores gostaram? As vendas de diamantes com Robux caíram?

## Estatísticas do Creator Hub (01/01/2027)
- [x] [Claude] Ganhos menos gastos enviados dão exatamente o saldo de dinheiro e de diamantes, passando por quase todas as origens e todos os gastos.
- [x] [Claude] O tutorial e a chegada a uma região nova enviam os passos e o tempo; repetir a região não envia de novo.
- [x] [Claude] Um save antigo carrega sem perder nada e fica fora dos funis.
- [ ] [Você] Publicar e reiniciar os servidores, jogar um pouco e conferir em "Ver eventos" se os eventos chegaram.
- [ ] [Você] No dia seguinte, os gráficos de Economia, Funis e Explorar têm dados.

## Roleta presa depois da Fúria (01/01/2027)
- [x] [Claude] A Fúria começa com a roleta aberta: depois da cena, a roleta não volta e a tela fica normal.
- [x] [Claude] A Fúria começa com a loja aberta: depois da cena, a tela não fica escura.
- [x] [Claude] Sem evento, a roleta abre e fecha como antes, também depois de uma Fúria.
- [ ] [Você] Publicar e pedir ao amigo para chocar um ovo perto da hora da Fúria.

## Ciclope arremessa as pedras (01/01/2027)
- [x] [Claude] Ele arranca as pedras do chão, ergue e arremessa sem parar de correr; elas saem da mão e caem nos círculos.
- [x] [Claude] Quem corre reto continua sendo atingido, e o golpe conta como antes.
- [x] [Claude] O ovo cai no meio do gesto: as pedras somem da mão e nenhuma é lançada.
- [ ] [Você] Os testadores entendem de onde vêm as pedras? Os sons do arremesso e da queda agradam?
