# Comandos de teste

Funcionam só no Studio. No jogo publicado eles não existem.

## Como usar
1. Aperte **Play** e espere o personagem aparecer.
2. Mude a visão para o **servidor**: botão "Client/Server" (Cliente/Servidor) na barra de teste do Studio.
3. Cole o comando na **barra de comandos**, troque o número e aperte Enter. Se ela não aparece, ative a "Command Bar" no Studio.
4. Volte para a visão do cliente para jogar.

> **Atenção:** os comandos mudam o seu save de verdade. Para testar sem salvar, veja "Testar sem mexer no save".

## Comandos

### Escolher o próximo evento
Troca o evento que está na contagem. Nomes: `fury` (Fúria dos Deuses), `eclipse` e `medusa`. O número é em quantos segundos começa. Não funciona enquanto um evento está acontecendo.
```lua
game.ServerStorage.Dev:Invoke("eventIn", "fury", 5)
```

### Começar a luta do chefe
O número é em quantos segundos a luta começa. Dentro desse tempo, entre na luta pelo aviso na tela. É preciso ter terminado o tutorial e ter uma criatura.
```lua
game.ServerStorage.Dev:Invoke("bossIn", 15)
```

### Ganhar dinheiro
Soma ao que você já tem. Escreva o número sem pontos.
```lua
game.ServerStorage.Dev:Invoke("giveMoney", game.Players:GetPlayers()[1], 1000000)
```

### Ganhar diamantes
Soma aos que você já tem.
```lua
game.ServerStorage.Dev:Invoke("giveDiamonds", game.Players:GetPlayers()[1], 500)
```

### Ganhar Velocidade
Soma à que você já tem.
```lua
game.ServerStorage.Dev:Invoke("giveVelocidade", game.Players:GetPlayers()[1], 5000)
```

### Abrir o ovo de um slot
O número é o slot do templo, de 1 a 8. O ovo precisa já estar no slot. Os outros ovos não mudam.
```lua
game.ServerStorage.Dev:Invoke("hatchSlot", game.Players:GetPlayers()[1], 1)
```

### Mudar quantos rebirths você tem

```lua
game.ServerStorage.Dev:Invoke("setData", game.Players:GetPlayers()[1], "rebirths", 0)
```

De 0 a 3. Muda o multiplicador e o bastão, sem zerar nada. Para testar o rebirth completo, ganhe dinheiro e use o botão **Rebirth** na tela.

### Receber um item da loja sem pagar
Nomes: `starter` (Pacote Inicial), `regionPack` (Pacote da Região), `boost10`, `boost`, `party15`, `party45` (Festa do Servidor), `money5`, `money30`, `money70`, `money180`, `money420`, `money960`, `diamonds20`, `diamonds120`, `diamonds300`, `diamonds750`, `diamonds1700`, `diamonds3800`, `velocidade10`, `velocidade30` e `velocidade70`.
```lua
game.ServerStorage.Dev:Invoke("buyProduct", game.Players:GetPlayers()[1], "starter")
```

### Ligar ou desligar um passe
Nomes: `doubleMoney`, `vip`, `fastHatch` (Choco Rápido), `extraSlots` e `autoCollect`. Vale só até sair. Você é o criador, então o Roblox já lhe dá todos os passes: para jogar sem eles, use o modo sem save abaixo, em que todo mundo entra sem passes.
```lua
game.ServerStorage.Dev:Invoke("setPass", game.Players:GetPlayers()[1], "vip", true)
```

### Cervo Celestial
Termine o tutorial antes. Use no modo sem save abaixo, para começar sem o passe. `arrive` mostra a chegada e `leave` a despedida:
```lua
game.ServerStorage.Dev:Invoke("deer", game.Players:GetPlayers()[1], "arrive")
```
Para deixar só 20 segundos com ele, e ver a despedida chegar sozinha:
```lua
game.ServerStorage.Dev:Invoke("deer", game.Players:GetPlayers()[1], "trial", 20)
```
Para simular a compra, ligue o passe `doubleMoney` com o comando acima enquanto a tela da despedida está aberta.

### Ovo de presente dos novatos
Põe o ovo de volta no pedestal. O número é quantos segundos faltam para poder pegar; `86400` são 24 horas. Termine o tutorial para conseguir pegar.
```lua
game.ServerStorage.Dev:Invoke("gift", game.Players:GetPlayers()[1], 20)
```

## Testar sem mexer no save
Com o jogo **parado**, antes do Play, cole:
```lua
game.ServerStorage:SetAttribute("TestData", true)
```
Você entra como jogador novo, e nada é salvo. Para voltar ao normal, pare o jogo e cole:
```lua
game.ServerStorage:SetAttribute("TestData", nil)
```

## Códigos para os testadores
Diferente dos comandos acima, funcionam também no jogo publicado, para qualquer jogador que terminou o tutorial. O botão **Cheat** fica no canto de baixo, à direita.

| Código | O que faz |
|---|---|
| `dinheiro 1M` | Soma dinheiro |
| `velocidade 5000` | Soma Velocidade |
| `diamantes 100` | Soma diamantes |
| `rachar 2` | Racha o ovo do seu slot 2 |
| `rachar 2 Nome` | Racha o ovo do slot 2 de outro jogador, se ele também estiver no modo de teste |

Os números aceitam `1000000`, `1.000.000`, `1M` e `1.5M`.

O primeiro código põe o jogador no **modo de teste**, com um aviso ao lado do troféu. O save fica como estava naquele momento, e nada depois disso é salvo até ele sair. Nesse modo não dá para trocar criaturas nem comprar com Robux.

> **Antes do lançamento:** em `src/shared/Config/PlaytestConfig.luau`, mude `cheats = true` para `false`. O botão some e os códigos param de funcionar.

## Se der erro
| Mensagem | O que fazer |
|---|---|
| `Dev is not a valid member of ServerStorage` | Você está na visão do cliente, ou o jogo está parado. Aperte Play e mude para o servidor. |
| `não há ovo no slot` | Coloque um ovo nesse slot antes, ou confira o número. |

Com mais de um jogador no teste, `GetPlayers()[1]` é o primeiro que entrou. Para outro, use `game.Players.NomeDoJogador` no lugar.
