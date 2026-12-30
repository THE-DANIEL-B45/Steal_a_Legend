# Fase 3: o que falta antes do lançamento

São 14 itens: os 13 da lista (havia dois números 11) e a renda multiplicada. Faço uma etapa por vez, com teste no Studio, documentos, GitHub e pausa para o seu feedback. Todos os números abaixo são ajustáveis.

## Andamento

| Etapa | Conteúdo | Estado |
|---|---|---|
| 0 | Documentos: GDD e plano de testes | Feito |
| 1 | Renda multiplicada e correções rápidas | Feito, aguardando feedback |
| 2 | Parry | Feito, aguardando feedback |
| 3 | Spawn e noite | Feito |
| 4 | Diamantes e amuletos | Feito |
| 5 | Máquina de fusão | Feito |
| 6 | Eventos sorteados, e cor dos modificadores | Feito |
| 7 | Trocas | Feito, aguardando feedback |

No começo de cada etapa: resumo do que será feito e perguntas. No fim: testes, documentos, commit e envio ao GitHub, e pausa para o feedback.
**Regras:** `Roube_uma_Lenda_GDD.md` (marca **[FASE 3]**). **Testes:** `Plano_de_Testes.md`. **Números:** `MVP_Parametros.md`.

## Etapa 0: documentos, antes de qualquer código
- **GDD:** entra tudo deste plano, com as suas decisões e as novas tabelas. Cada etapa atualiza o que mudar no caminho.
- **`Plano_de_Testes.md` (novo):** passo a passo do que testar em cada etapa, separado em "testo eu no Studio", "testa você" e "precisa de 2 ou mais jogadores", com caixas para marcar.

## Etapa 1: renda multiplicada e correções rápidas
- **Renda = base da região × raridade × modificador × qualidade.** As raridades não mudam: 1 / 1,5 / 2 / 3,5 / 5 / 8.
- **Modificadores:** Secreto 2x, Diamante 3x, Cósmico 5x, Divino 10x (hoje somam 0,5 / 1 / 3 / 4).
- **Qualidades:** Normal 1x, Bom 1,25x, Ótimo 1,5x, Perfeito 2x, Imaculado 4x (hoje somam 0 / 0,25 / 0,5 / 1 / 2).
- **Exemplos na região 1:** Raro Diamante Ótimo vai de $35/s para $90/s. Mítico Divino Perfeito vai de $130/s para $1.600/s. A exclusiva do Pacote Inicial (hoje o Thunderbird) continua em $500/s.
- **Ritmo:** simulei valores bem próximos destes, e a região 7 fica em cerca de 2 h 50 min (hoje, 2 h 54 min). A conta ainda não inclui fusão, amuletos nem eventos; refaço quando eles entrarem.
- Vale também para as criaturas que os jogadores já têm. Nenhuma passa a render menos.
- **Caixotes:** o prêmio passa a depender da região do caixote: 60 s da renda, ou da esteira, de um jogador típico dali (8 criaturas Comuns da região). Em dinheiro, a região 5 paga 625x a região 1. O rebirth de cada um continua multiplicando.
- **Loja do spawn:** abas "Criaturas" e "Ovos". Ovo vale 5 s da renda da criatura com qualidade Normal, com confirmação.
- **Slots:** **E** = seguir ou parar de seguir (e chocar, se o ovo está pronto). **F** = colocar, substituir ou, com a mão vazia, guardar. Substituir continua sendo segurar o botão.
- **Bastão em quem está caído:** o código já impede. O provável problema é apanhar logo ao levantar: dou 2 s de proteção e testo com 2 jogadores.

## Etapa 2: parry
- Ao pegar um ovo, o bastão vai para a mão sozinho.
- Clique rápido do botão direito, com o bastão na mão, mesmo carregando um ovo. No celular, um botão "Parry". Janela de 0,5 s e recarga própria de 3 s, com efeito visual.
- Quem bateu é derrubado e solta o ovo, se tiver um. Vale só contra jogadores, nunca contra o guardião.

## Etapa 3: spawn e noite
- **Foto** e nome do dono flutuando em cima de cada base ocupada.
- **Placar:** sai o de renda. Na frente do de Velocidade, um pódio "Maiores velocistas" com os avatares do 1º, 2º e 3º do servidor.
- **Amigo:** +10% de dinheiro e esteira com um amigo no mesmo servidor (não acumula por amigo) e um botão "Convidar".
- **Noite de verdade:** escurece aos poucos nos 30 s de aviso, fica escuro com o corredor fechado e amanhece.

## Etapa 4: diamantes e amuletos (save novo)
- Cada criatura em slot tem 10% de chance por minuto de dar 1 diamante, só com o jogador online; coleta no botão verde. Caixote: 20% de chance de dar 2.
- Com 8 slots são uns 50 por hora (com 12, uns 75): o primeiro amuleto (75) sai por volta de 1 h 20 min de jogo.
- 5 amuletos de dinheiro e 5 de velocidade: 1,2x / 1,4x / 1,6x / 1,8x / 2x, por 75 / 190 / 450 / 950 / 1.900. Um de cada tipo equipado por vez. **Multiplicam** com rebirth e passes: 8x com amuleto de 2x dá 16x.
- Loja "Amuletos" no spawn, onde se compra e equipa. Rebirth não tira diamantes nem amuletos.
- **Pacotes de Robux, criados fora de venda:** 120 diamantes por 49, 300 por 99 e 750 por 199. Depois de criar, mando a lista com nome, preço e id de cada um.
- Refaço a simulação de ritmo antes de fechar os preços dos amuletos.

## Etapa 5: máquina de fusão, ao lado dos amuletos
- 2 criaturas iguais, com o mesmo modificador, viram 1 com o próximo: Nenhum → Secreto → Diamante → Cósmico → Divino. Um Divino custa 16 criaturas comuns iguais.
- As da mochila e as dos slots, de graça, ficando com a melhor qualidade das duas. A janela mostra o resultado antes de confirmar.

## Etapa 6: eventos sorteados
- Um sorteador escolhe o próximo evento, nunca igual ao anterior. A espera é a do evento sorteado e começa quando o anterior termina: Medusa 15 min, Fúria 4 min, Eclipse 6 min. A Medusa fica mais rara que hoje.
- **Fúria dos Deuses (1 min):** raios no corredor inteiro, com aviso no chão. Acertam como golpe de guardião. Os ovos nos ninhos sobem 1 raridade até o fim do evento.
- **Eclipse (1 min):** de noite, com uma lanterna a óleo que afasta os vampiros (refeito em 28/12/2026, a pedido do dono; antes eram cegueira e morcegos). Os ovos nos ninhos sobem 1 modificador até o fim do evento.
- A noite espera a Fúria e o Eclipse: vem 30 s depois do fim.

## Etapa 7: trocas (por último, é a mais arriscada)
- Na zona segura, **E** perto de um jogador envia o pedido, e ele aceita. A tela mostra os dois nomes, 6 espaços de cada lado e todas as suas criaturas, da base e da mochila.
- Os dois confirmam; 10 s de contagem com "Cuidado: a troca é irreversível" e botão de cancelar. Qualquer mudança na oferta desfaz as confirmações.
- O servidor confere tudo de novo e salva os dois jogadores na hora, para nada sumir nem duplicar.
- Só dá para receber criaturas de até **1 região à frente** da mais distante que o jogador já alcançou. O save passa a guardar essa região, para o rebirth não a apagar. As bloqueadas aparecem com o motivo. Conta a região de onde ele já levou um ovo até a base.
- Ficam fora: ovos, diamantes e as criaturas exclusivas (o Roblox tem regras próprias para trocar itens comprados). Criatura recebida em troca não dá prêmio do Índice.

## Decidido por você
- Amuletos, modificadores e qualidades multiplicam. Parry só contra jogadores. Trocas com até 1 região à frente. Pacotes de diamantes podem ser criados na sua conta, fora de venda.

## Para a artista
- Peças novas no spawn: loja de amuletos, máquina de fusão e pódio. Passo as medidas quando os blocos estiverem no lugar, nas etapas 3 a 5.
