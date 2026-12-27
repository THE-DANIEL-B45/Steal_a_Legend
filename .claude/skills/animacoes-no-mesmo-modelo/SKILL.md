---
name: animacoes-no-mesmo-modelo
description: Cria e guarda todas as animações de uma criatura (parada, correndo, ataque, voando...) no mesmo modelo e no mesmo arquivo do Blender, sem duplicar o modelo nem criar outro .blend, com um painel de botões para trocar de uma para outra. Use sempre que a pessoa pedir uma animação para um modelo do Blender, quiser juntar, separar, acelerar, excluir, organizar ou trocar animações, pedir "igual à fada" ou "igual ao centauro", ou reclamar de cópias do modelo, mesmo que não cite Actions nem esta skill.
---

# Várias animações no mesmo modelo do Blender

Exemplos prontos, para consultar: a Fada (`Blender/Enchanted_Fairy_Pet/Enchanted_Fairy_Pet.blend`) e o Centauro (`Blender/Brown_Centaur_NPC/Brown_Centaur_NPC_Animado.blend`).

## A ideia

- **Um modelo, um arquivo.** As peças nunca são duplicadas por causa de uma animação.
- **Uma Action por animação**, com nome numerado: `1_Parada`, `3_Correndo`, `4_Ataque`. O número dá a ordem no painel; pode haver buracos.
- **Um slot por peça animada** dentro da Action: pivôs, efeitos, luzes, materiais. Assim, uma única Action move o modelo inteiro.
- **Toda animação contém todos os canais**, inclusive os que ela não usa. Se só o ataque mostra a poeira, as outras guardam a poeira escondida (escala 0). Sem isso, ao trocar, a peça fica como a animação anterior a deixou.
- **Fake user ligado**, senão o Blender apaga ao salvar as animações que não estão em uso.
- **Intervalo próprio** em cada Action, para o painel ajustar o começo e o fim da linha do tempo.

## Tempos combinados

| Animação | Duração |
|---|---|
| Parada | no máximo 10 s, em loop |
| Correndo | cerca de 0,6 s por ciclo, em loop, sem sair do lugar |
| Ataque | 0,75 s, começando e terminando na pose inicial da parada |

Conte em segundos e converta pelo fps do arquivo, que varia: a Fada usa 60 e o Centauro, 24. Se a pessoa pedir outro tempo, vale o dela.

## Antes de mexer

1. Veja qual arquivo está aberto e se há alterações não salvas. Nunca abra outro arquivo por cima delas.
2. Guarde o estado atual com `bpy.ops.wm.save_as_mainfile(filepath=..., copy=True)`, em uma pasta temporária.
3. Rode `fotografar(arquivo)`, para provar no final que as animações antigas não mudaram.
4. Salve o arquivo da pessoa só quando ela pedir. Ela assiste primeiro. Até lá, lembre em uma linha que falta salvar.

## Ferramentas

Carregue no Blender aberto, pelo `execute_blender_code`. Cada chamada começa do zero, então repita estas linhas em todas:

```python
P = r"<pasta desta skill>\scripts"
exec(open(P + r"\animacoes.py", encoding="utf-8").read())
```

| Função | O que faz |
|---|---|
| `listar()` | Animações, tempos, qual está ativa, e Actions soltas (uma por peça) |
| `juntar("1_Parada", 1, 48)` | Une as Actions soltas em uma só. Compara os valores e só então remove as antigas |
| `recortar("1_Parada", "2_Batida", 1, 48)` | Cria outra animação com um trecho da primeira |
| `pivo(nome, lugar, pai)`, `prender(peca, pai)` | Articulação nova, sem mover nada |
| `repouso(objeto, "rotation_euler")` | Grava a pose de repouso nas animações que não têm esse canal |
| `nova("4_Ataque", 18)` | Cria uma animação na pose neutra e a ativa |
| `chaves(objeto, "rotation_euler", 0, valores)` | Grava um valor por quadro na animação ativa |
| `pata(...)` | Calcula os ângulos para o casco ou pé ficar em um ponto |
| `ritmo("4_Ataque", [(1, 1), (12, 26), (18, 46)])` | Muda o tempo, encurtando mais uma parte que outra |
| `completar()` | Dá a cada animação os canais que só as outras têm |
| `usar("1_Parada")` | Troca a animação ativa |
| `som_da("1_Parada", "Buf")` | Liga um som a uma animação; nas outras, ele fica mudo |
| `conferir()` | Lista os problemas. Vazio significa tudo certo |
| `comparar(arquivo)` | Diferença desde `fotografar`. Tem de dar quase 0 |
| `emenda("1_Parada", 1, "4_Ataque", 1)` | Diferença entre dois quadros. 0 = sem pulo |
| `folha(arquivo, [("4_Ataque", "SIDE", [3, 7, 12])])` | Imagem com vários quadros, para olhar |
| `instalar_painel("Centauro")` | Cria a aba com os botões (tecla N) |

## Passo a passo

1. `listar()`. **Se houver Actions soltas**, use `juntar`: é o que acontece quando se anima direto nas peças.
2. **Articulações que faltam:** com a parada no quadro 1, crie com `pivo` e `prender`. Uma malha que cobre os dois lados (sardas, linhas dos braços) precisa ser dividida em esquerda e direita; esconda a original. Depois rode `repouso` em cada canal que vai animar, **antes** de `nova`. Sem isso, a animação antiga herda a pose da nova.
3. **Efeitos** (poeira, brilho): crie uma vez, na coleção `Efeito_Ataque`, com escala 0, e rode `repouso` em `location` e `scale`.
4. `nova`, e anime calculando um valor por quadro com `chaves`.
5. Olhe com `folha`, de lado e de frente, e corrija.
6. `instalar_painel`, `conferir`, `comparar` e `emenda`.

Para **excluir** uma animação, guarde antes uma cópia do arquivo, ative outra com `usar` e remova a Action.

## O que faz a animação convencer

- **Patas firmes.** Durante o apoio, o casco não escorrega nem afunda. Use `pata` e confira o ponto mais baixo de cada casco: 0 no apoio, em todos os quadros.
- **Peso.** Corpo subindo e descendo em seno parece gravidade zero. No ar, use queda livre (`G * t² / 2`), com G proporcional ao tamanho: cerca de 32 unidades/s² para o Centauro, que tem 7 de altura. No apoio, as pernas dobram e empurram de volta. Pouco tempo no ar.
- **Galope:** traseiras, depois dianteiras, depois as quatro no ar por um instante. **Passo:** uma pata por vez, com três ou mais apoios somados ao longo do ciclo, sem nunca saltar.
- **Ataque:** preparação curta, subida, um instante parado na pose mais forte, descida acelerando, impacto e volta. Para encurtar, use `ritmo`: tire tempo da preparação e da volta, não da pose nem da batida.
- **Partes atrasadas:** cabeça, cauda e orelhas reagem um pouco depois do corpo.
- **Loop:** o quadro seguinte ao último tem de ser igual ao primeiro.

## Defeitos que já aconteceram

- **Couro cabeludo aparecendo:** o cabelo do Centauro só aguenta cerca de 2° de giro próprio.
- **Mecha solta:** `Horse_Mane` ficava presa ao corpo, não à cabeça. Peça que deveria acompanhar outra precisa segui-la em todas as animações.
- **Junta dobrada por shape key encolhe no meio do caminho.** O cotovelo usa duas formas (`Cotovelo_Meio` e `Cotovelo`) por isso.
- **Propriedade com driver parada:** depois de criá-la, chame `objeto.update_tag()`. Anime a propriedade, nunca o valor controlado pelo driver.
- **Curva antiga mudando:** uma chave nova logo depois da última altera a curva antes dela. Repita o valor no quadro seguinte.
- **Troca quebrada:** o slot encontra a peça pelo nome. Renomear um objeto depois quebra a troca.
- **Euler e quaternion misturados:** cada pivô usa um só modo em todas as animações.
- **Painel sumiu ao reabrir:** o Blender bloqueia scripts de arquivos. A pessoa abre o texto `Trocar_Animacao.py` no Text Editor e aperta Run Script. Não mude a preferência de segurança dela.

## Roblox

O Roblox não importa shape keys. Respiração e dobra de cotovelo feitas assim funcionam no Blender e em vídeo, mas no jogo precisam de ossos. Avise uma vez.

## Ao terminar

Diga em linguagem simples o que acontece em cada trecho, quantos segundos dura, onde estão os botões (tecla N, aba com o nome do modelo) e se falta salvar. Se só olhou imagens, diga que não viu o movimento em tempo real.
