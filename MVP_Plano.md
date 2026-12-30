# Plano do MVP: Roube uma Lenda

**Status:** etapas 1 a 4 concluídas e testadas no Studio, com salvamento real e 2 jogadores simulados. A etapa 5 (testes finais) e os próximos sistemas continuam em `Fase2_Plano.md`.
**Fonte das regras:** `Roube_uma_Lenda_GDD.md`. **Números:** `MVP_Parametros.md`.

## 1. Objetivo

Testar, com o menor esforço possível, se o loop central é divertido:

> Roubar um ovo → fugir do guardião → chocar no templo → ganhar dinheiro → melhorar e treinar → alcançar a região 2.

Sem VFX, SFX ou arte final. O cenário é feito de blocos, a UI é a mais simples possível e os modelos são pequenos, montados com peças básicas.

## 2. O que será feito

### Mundo
- Praça retangular com 7 bases lado a lado (uma no meio e três de cada lado), de frente para o corredor. O templo tem formato de celeiro, com os slots dentro, em pares, um de cada lado. A esteira e o botão verde de coleta ficam na frente.
- Loja de venda perto da entrada do corredor e linha no chão marcando a zona segura.
- Corredor com as regiões 1 (Floresta Encantada) e 2 (Labirinto de Creta), diferenciadas só por cor.
- Paredão que fecha o corredor à noite.

### Ovos
- 6 por região, no final dela. A cor indica bioma e raridade, sem revelar a criatura.
- Raridade e modificador são sorteados quando os ovos são renovados; a qualidade, quando o ovo racha.
- Segurar o botão por 1,5 s pega o ovo. O jogador carrega um ovo roubado por vez e, ao entrar na zona segura, ele vai para a mochila do Roblox (hotbar).
- Com o item equipado, chegar perto de um slot mostra a opção de colocar (um toque) ou substituir (segurar 1,5 s).

### Criaturas
Uma por raridade em cada região: 6 por região, 12 no total. A raridade de cada uma é provisória.

| Raridade | Região 1 | Região 2 |
|---|---|---|
| Comum | Fada | Sátiro |
| Incomum | Centauro | Harpia |
| Raro | Basilisco | Cérbero |
| Épico | Grifo | Quimera |
| Lendário | Pégaso | Medusa |
| Mítico | Unicórnio | Hidra |

### Guardiões
- Ent Ancestral (região 1), sem habilidade, porque o GDD ainda não a define.
- Minotauro (região 2), com investida em linha reta e aviso visual simples antes do ataque.
- Perseguem um jogador por vez, com velocidade relativa à do jogador e ao requisito de Velocidade.
- Primeiro golpe derruba o ovo por 10 s; o segundo devolve o ovo ao ninho.

### Base e economia
- Colocar ovo ou criatura em um slot, esperar, chocar e ver a qualidade sorteada.
- Renda por segundo, coleta no botão verde e venda de criaturas do inventário.
- Upgrade do templo de 2 para 4 slots e compra de slots extras com dinheiro, em placas com botão na base. A esteira tem a placa dela.
- Uma criatura seguidora, que aplica o multiplicador de movimento e continua gerando renda no slot.

### Velocidade
- Esteira com ganho por segundo, níveis de upgrade e bolha 2x clicável.

### Disputa e noite
- Bastão na tecla 1 da mochila. Derruba o jogador mais próximo à frente, só no corredor, com recarga de 3 s.
- Noite a cada 5 minutos: quem está no corredor volta à base, ovos carregados são perdidos e todos os ovos são renovados.

### Salvamento
- Dinheiro, Velocidade, criaturas, ovos, slots, nível da esteira e seguidor.

### UI básica
- HUD: dinheiro, Velocidade, contador da noite e alerta de perseguição.
- Telas: criaturas (renda, seguidor, guardar e "Equipar melhores"), venda, resultado do choque e probabilidades.
- Botões grandes, que funcionem no celular.

## 3. O que fica para depois

Chefe, caixotes, Índice, rebirth, ganho offline, compras com Robux, placares, recompensas diárias e por tempo, regiões 3 a 7, tutorial guiado com seta, zoom e roleta animada no choque, criaturas especiais, VFX, SFX, modelos finais e UI final.

## 4. Arquitetura

O código fica em arquivos Luau nesta pasta e é enviado ao Studio pelo Rojo. O Git guarda o histórico.

```
src/
  shared/   Config/, Types, Remotes, Formulas
  server/   World/, Data/, Base/, Chase/
  client/   UI/, Input/
```

### Quem é dono de cada dado
| Serviço | Único responsável por |
|---|---|
| DataService | Perfil do jogador, carregar e salvar |
| EconomyService | Dinheiro, renda, preços e venda |
| TempleService | Slots, choque e seguidor |
| SpeedService | Velocidade, esteira e velocidade de movimento |
| EggService | Ovos no ninho, na mão e no chão |
| GuardianService | Estado e perseguição dos guardiões |
| CombatService | Bastão, knockback e queda |
| NightService | Ciclo da noite e renovação dos ovos |

### Regras do código
- O servidor decide dinheiro, ovos, golpes, compras e sorteios. O cliente só envia pedidos, e o servidor valida tipo, distância, posse e frequência.
- Um serviço nunca altera o dado de outro diretamente; chama a função do dono.
- Nenhum número de balanceamento fora de `shared/Config`.
- Renda, perseguição e sorteios são funções puras em `Formulas`, testáveis sem abrir uma partida.
- Cada ovo e criatura tem um ID único, para evitar duplicação.
- Se o save não carregar, o jogador não joga com dados vazios nem sobrescreve o progresso.
- Conexões e objetos de um jogador são limpos quando ele sai.

## 5. Agentes: 1 mestre + 3 subagentes

| Agente | Área | Pode editar |
|---|---|---|
| **Mestre** | Contratos, configs, integração, testes no Studio e commits | `src/shared` e inicialização |
| **A: Mundo e UI** | Mapa em blocos, modelos simples (ModelService) e telas | `src/server/World`, `src/client` |
| **B: Base e economia** | Dados, economia, templo e Velocidade | `src/server/Data`, `src/server/Base` |
| **C: Fuga** | Ovos, guardiões, bastão e noite | `src/server/Chase` |

- O mestre escreve os contratos antes de os outros começarem.
- Se um subagente precisar mudar algo fora da própria área, ele pede ao mestre.
- Só o mestre usa o Studio, para dois agentes não mexerem no mesmo lugar ao mesmo tempo.

## 6. Etapas

1. **Preparação (mestre):** Git, Rojo, conexão com o Studio, configs, tipos e remotes.
   *Pronto quando* um script de teste chega ao Studio e roda.
2. **Mapa em blocos (A):** praça, bases, corredor e regiões.
   *Pronto quando* o percurso foi medido. **Pausa para você aprovar o espaço.**
3. **Loop da região 1 (A, B e C em paralelo):** ovo, fuga, slot, choque, renda, coleta, esteira e save.
   *Pronto quando* o loop completo funciona e continua certo depois de sair e voltar.
4. **Restante do MVP (A, B e C em paralelo):** região 2, investida, seguidor, bastão, noite, venda e upgrades.
5. **Testes finais (mestre):** lista abaixo, com correção do que falhar.
6. **Você joga:** ajustamos os números e decidimos o próximo passo.

Cada etapa termina com teste no Studio e um commit.

## 7. Testes

- [x] Renda bate com o exemplo do GDD: base 10, Raro + Diamante + Ótimo = 35/s.
- [x] As chances de cada sorteio somam 100% e batem em uma simulação grande.
- [x] Com o requisito de Velocidade, o guardião não alcança quem corre, mas alcança quem para; abaixo dele, alcança os dois.
- [x] O multiplicador do seguidor não muda o resultado da perseguição.
- [x] Primeiro golpe, recuperação, segundo golpe e contador zerado seguem o GDD.
- [x] A contagem de golpes zera quando o ovo muda de dono, e o bastão não conta.
- [x] Dois jogadores tentando pegar o mesmo ovo: só um consegue.
- [x] Sair carregando um ovo devolve o ovo ao ninho.
- [x] Noite durante uma fuga, com ovo na mão e com ovo no chão.
- [x] Sair e voltar mantém tudo, sem perder nem duplicar itens.
- [x] Pedidos inválidos do cliente são recusados.
- [x] Uma sessão completa sem erros no Output.

## 8. O que preciso de você

- Aprovar a instalação do Rojo e ativar o plugin dele no Studio.
- Ativar o MCP do Studio, para eu testar o jogo diretamente.
- Publicar o jogo como privado e liberar o acesso do Studio à API, para testar o salvamento.
- Aprovar o mapa em blocos no fim da etapa 2.
