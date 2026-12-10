# Balanceamento e progressão — Fase 1 (Arqueiro × 3 lobos)

Data: 2026-12-10
Status: proposta inicial, validada só por simulação. Aguardando a aprovação do José.
Relacionado: [desenho geral](2026-12-10-rpg-coop-design.md). Simulador: `tools/balance/balance_sim.py`.

## Resumo

- O jogador **começa fraco** e fica forte jogando: sobe de nível, pega itens melhores e, por volta do **nível 6**, os lobos viram brincadeira.
- A primeira luta é **3 lobos contra o Arqueiro nível 1**. Um jogador comum vence em cerca de **59%** das tentativas. Um jogador bom vence em 95%. Quem fica parado só vence em 9%.
- A primeira matilha derrubada **já sobe o jogador pro nível 2** (60 XP), pra recompensa vir logo.
- Do nível 1 ao 20 são cerca de **3h40 de jogo** (estimativa), e ao nível 10 chega-se em **~1h**.
- Itens importam, mas **a habilidade do jogador importa mais**: um conjunto raro no nível 1 leva o jogador comum de 59% para 98% de vitória.

## O que a pesquisa disse e como usei

Foram buscas na web; as fontes são artigos de designers, wikis e fóruns, não manuais oficiais. Por isso os números abaixo são **ponto de partida**, não verdade.

| Ideia encontrada | Fonte | Como usei |
|---|---|---|
| A curva de XP deve ser desenhada de trás pra frente: "quantas lutas por nível" × "XP por luta" | [Davide Aversa](https://davideaversa.it/blog/gamedesign-math-rpg-level-based-progression/), [Pathfinder (Paizo)](https://paizo.com/threads/rzs2t7pu) | XP pra subir = encontros por nível × XP por encontro |
| Medir força em "golpes pra matar" (hits-to-kill), não em vida bruta | [PC Gamer sobre a Obsidian](https://www.pcgamer.com/games/rpg/no-matter-what-we-changed-somebody-was-going-to-get-mad-after-hearing-what-an-obsidian-dev-went-through-to-get-rpg-difficulty-right-i-get-why-nobodys-ever-gotten-rpg-difficulty-right) | Lobo tem 36 de vida = 3 flechas cheias no nível 1 |
| Monstro comum no começo: 3 a 5 golpes pra matar | [Guia de progressão (rpgcore)](https://rpgcore.readthedocs.io/en/latest/content/progression-guide/) | Lobo cai em 3 flechas |
| Redução de dano da armadura: `armadura / (armadura + K)` | [Ask Mr. Robot (WoW)](https://blog.askmrrobot.com/?p=19399) | Mesma fórmula, com K crescendo com o nível do atacante |
| Loot em raridades, com tabelas de pesos e proteção contra azar | [Game Developer: loot tables](https://www.gamedeveloper.com/design/defining-loot-tables-in-arpg-game-design), [O'Reilly: pesos](https://www.oreilly.com/library/view/practical-game-design/9781787121799/5e681823-ac5b-4b58-8ab2-216369a41986.xhtml) | Tabela de raridades por peso + garantia de Raro+ |
| Diminuir o XP de monstros muito abaixo do seu nível | [Davide Aversa](https://davideaversa.it/blog/gamedesign-math-rpg-level-based-progression/) | Cada nível acima do monstro tira 20% do XP; zera em 5 níveis |

## O lobo (monstro nível 1)

O lobo **não escala com o nível do jogador**. É isso que faz o jogador sentir que ficou mais forte.

| Atributo | Valor | Por quê |
|---|---|---|
| Vida | 36 | 3 flechas cheias no nível 1 |
| Dano da mordida | 6 | Uma matilha inteira (18 por segundo) mata o Arqueiro nível 1 em ~3 s |
| Ciclo de ataque | 1,0 s | |
| Aviso antes da 1ª mordida | 0,4 s | O jogador precisa conseguir ler o golpe |
| Velocidade | 7 m/s | Mais rápido que o Arqueiro correndo, então não dá pra fugir só correndo |
| Distância em que percebe o jogador | 28 m | |
| Chegada na luta | um a cada 0,4 s | Os lobos não chegam todos juntos |
| XP | 20 por lobo (60 a matilha) | |
| Chance de largar item | 30% por lobo (0,9 item por matilha) | |
| Flecha que acerta | atrasa a próxima mordida desse lobo em 0,3 s | |

## O Arqueiro nível 1 e como cresce

Base (da tabela de atributos do desenho): vida 5, vigor 7, velocidade 6, força 4, **visão 10**, **mira 10**.

| Regra | Valor |
|---|---|
| Vida no nível 1 | 50 (vida × 10) |
| Dano da flecha cheia no nível 1 | 12 |
| Tempo por flecha cheia | 1,4 s (1,0 s puxando + 0,4 s recuperando) |
| Chance de acertar | 95% (mira 10) para um jogador bom; menos para quem erra a mira |
| Mordida que acerta o Arqueiro | atrasa o próximo tiro em 0,3 s |
| Vida por nível | +15% da base |
| Dano por nível | +10% da base |
| **Visão 10** | 40 m de alcance de identificação: sobram 12 m de vantagem sobre os 28 m dos lobos, o que dá **2 tiros grátis** antes da matilha te perceber. É o valor prático da visão. |

| Nível | Vida | Dano da flecha cheia | Flechas pra matar 1 lobo | Tempo pra matar a matilha |
|---|---|---|---|---|
| 1 | 50 | 12,0 | 3 | ~12,6 s |
| 2 | 57 | 13,2 | 3 | ~12,6 s |
| 3 | 65 | 14,4 | 3 | ~12,6 s |
| 5 | 80 | 16,8 | 3 | ~12,6 s |
| 6 | 87 | 18,0 | **2** | ~8,4 s |
| 10 | 117 | 22,8 | 2 | ~8,4 s |
| 20 | 192 | 34,8 | 2 | ~8,4 s |

**Degrau no nível 6:** nesse nível o dano chega a 18 e o lobo passa a morrer com 2 flechas. Nos níveis 1 a 5 só a vida cresce; no 6 há um salto grande de poder. Pelo desenho, isso é bom (é o "agora sim estou forte"), mas veja os pontos de atenção.

## Curva de XP

Regra: **XP pra subir de nível = encontros por nível × XP por encontro do mesmo nível.**

- Encontros por nível: 1 no nível 1 (a primeira matilha já recompensa), depois `3 + nível ÷ 4` (arredondado pra baixo).
- XP por encontro: `60 × nível^1,1`.
- Tempo estimado: 1,5 min por encontro no início, chegando a 3 min no nível 20 (luta + caminhar + pegar loot).

| Nível | Encontros pra subir | XP por encontro | XP pra subir | XP acumulado | Tempo acumulado |
|---|---|---|---|---|---|
| 1 → 2 | 1 | 60 | 60 | 60 | ~2 min |
| 2 → 3 | 3 | 129 | 387 | 447 | ~6 min |
| 3 → 4 | 3 | 201 | 603 | 1.050 | ~11 min |
| 4 → 5 | 4 | 276 | 1.104 | 2.154 | ~18 min |
| 5 → 6 | 4 | 352 | 1.408 | 3.562 | ~25 min |
| 6 → 7 | 4 | 431 | 1.724 | 5.286 | ~33 min |
| 7 → 8 | 4 | 510 | 2.040 | 7.326 | ~41 min |
| 8 → 9 | 5 | 591 | 2.955 | 10.281 | ~51 min |
| 9 → 10 | 5 | 673 | 3.365 | 13.646 | ~62 min |
| 10 → 11 | 5 | 755 | 3.775 | 17.421 | ~73 min |
| 11 → 12 | 5 | 839 | 4.195 | 21.616 | ~84 min |
| 12 → 13 | 6 | 923 | 5.538 | 27.154 | ~99 min |
| 13 → 14 | 6 | 1.008 | 6.048 | 33.202 | ~113 min |
| 14 → 15 | 6 | 1.094 | 6.564 | 39.766 | ~128 min |
| 15 → 16 | 6 | 1.180 | 7.080 | 46.846 | ~144 min |
| 16 → 17 | 7 | 1.267 | 8.869 | 55.715 | ~163 min |
| 17 → 18 | 7 | 1.354 | 9.478 | 65.193 | ~182 min |
| 18 → 19 | 7 | 1.442 | 10.094 | 75.287 | ~202 min |
| 19 → 20 | 7 | 1.530 | 10.710 | 85.997 | ~222 min |

**XP do lobo conforme o nível do jogador** (lobo vale 20 XP no nível 1):

| Seu nível | XP por lobo | XP da matilha |
|---|---|---|
| 1 | 20 | 60 |
| 2 | 16 | 48 |
| 3 | 12 | 36 |
| 4 | 8 | 24 |
| 5 | 4 | 12 |
| 6 | 0 | 0 |

Isso impede ficar farmando lobo pra sempre: a partir do nível 6, lobo não dá mais XP e o jogador precisa ir atrás de monstros mais fortes.

## Resultado da simulação: chance de vencer a matilha

4.000 lutas simuladas por célula. "Habilidade" é a chance de desviar de uma mordida (rolar na hora certa): 0% = fica parado, 30% = jogador comum, 50% = jogador bom.

| Nível | Fica parado (0%) | Comum (30%) | Bom (50%) | Vida que sobra (comum) |
|---|---|---|---|---|
| 1 | 9% | **59%** | 95% | 36% |
| 2 | 10% | 67% | 97% | 40% |
| 3 | 11% | 74% | 98% | 44% |
| 4 | 21% | 83% | 100% | 45% |
| 5 | 21% | 87% | 100% | 47% |
| 6 | 89% | 100% | 100% | 88% |
| 7 | 89% | 100% | 100% | 89% |
| 8 | 91% | 100% | 100% | 90% |

Leitura: no nível 1 o jogador comum vence pouco mais da metade das vezes e termina a luta com cerca de um terço da vida, ou seja, é uma luta de verdade. Cada nível melhora um pouco. No nível 6 os lobos deixam de ser ameaça.

**Itens no nível 1 (jogador comum, 30%):**

| Itens | Chance de vencer |
|---|---|
| nenhum | 59% |
| 2 peças comuns (armadura 12) | 66% |
| só arma incomum (+10% dano) | 60% |
| arma incomum (+10% dano, +8% cadência) | 72% |
| arma incomum + 2 peças comuns | 78% |
| conjunto raro (armadura 30, +25% dano, +15% vida, +15% cadência) | 98% |

**Descoberta importante:** bônus de dano pequeno **não faz nada** enquanto não muda o número de flechas pra matar (12 → 13,2 de dano continua em 3 flechas). Por isso os itens **não podem dar só dano**: precisam dar também bônus que valem sempre (cadência, vida, armadura, visão, mira, velocidade).

## Itens

**Peças (5):** Arma, Elmo, Peitoral, Botas e Anel.

| Peça | Bônus possíveis |
|---|---|
| Arma | dano, cadência (puxar o arco mais rápido), mira |
| Elmo | vida, visão |
| Peitoral | armadura, vida |
| Botas | velocidade, vigor, armadura |
| Anel | visão, mira, bônus de habilidade |

**Raridades:** o poder sobe com a raridade, mas o que muda de verdade é a quantidade de bônus extras, e o lendário ganha um efeito único.

| Raridade | Peso | Chance por drop | Poder | Bônus extras |
|---|---|---|---|---|
| Comum | 600 | 60,0% | ×1,00 | 0 |
| Incomum | 280 | 28,0% | ×1,10 | 1 |
| Raro | 90 | 9,0% | ×1,25 | 2 |
| Épico | 25 | 2,5% | ×1,45 | 3 |
| Lendário | 5 | 0,5% | ×1,70 | 4 + efeito único |

**Proteção contra azar (pity):** depois de 12 drops sem Raro ou melhor, o 13º é garantido Raro+. Sem a proteção, esse azar aconteceria em 21,6% das vezes.

**Nível do item:** o item nasce com o nível do monstro que o largou (nível do item = nível da zona/monstro). Quanto maior, mais bônus.

**Armadura (fórmula):** `redução = armadura ÷ (armadura + K)`, com `K = 40 + 20 × nível do atacante`, limitada a 75%.

- Cada peça de armadura dá `6 × nível do item` de armadura.
- Com as 4 peças de armadura do nível certo, a redução contra monstro do mesmo nível fica assim:

| Nível | Comum | Raro | Lendário |
|---|---|---|---|
| 1 | 29% | 33% | 40% |
| 5 | 46% | 52% | 59% |
| 10 | 50% | 56% | 63% |
| 20 | 52% | 58% | 65% |

A armadura cresce rápido no começo e depois achata. É de propósito, pra não virar invulnerável.

**Orçamento de bônus por peça (proposta, ainda não simulada acima do nível 8):** `(6% + 1% × nível do item) × poder da raridade`; a arma vale o dobro. No nível 1, um conjunto raro completo dá ~50% de bônus, que bate com o teste acima (98% de vitória).

## Habilidades liberadas por nível (proposta nova)

Pra reforçar que o jogador começa fraco, o Arqueiro nasce só com ataque básico e rolamento, e ganha as habilidades subindo de nível. **Isso é uma extensão do desenho aprovado e não foi simulado.**

| Nível | Libera |
|---|---|
| 1 | Flecha, rolamento, mira com zoom |
| 2 | Q: Tiro certeiro |
| 3 | F: Salto pra trás |
| 5 | E: Flecha de fogo |
| 8 | R: Armadilha |

## Pontos de atenção (o que ainda não está resolvido)

1. **A simulação é simplificada.** Ela sabe contar flechas, mordidas e rolamentos, mas não sabe como a câmera, o controle e a mira vão realmente *sentir*. O número final só sai jogando.
2. **Níveis de 6 pra cima só têm sentido com monstros novos.** Com lobo, o XP acaba no nível 5. Pra passar do nível 2 ao 3 só com lobos seriam ~8 matilhas (48 XP cada); na Fase 1 isso é aceitável (é um teste), mas o jogo de verdade precisa de monstros de níveis 2 a 5 já no começo.
3. **Degrau no nível 6.** A mudança de 3 pra 2 flechas é um salto grande. Se parecer brusca jogando, dá pra suavizar com crítico ou tiro na cabeça.
4. **Os níveis 8 a 20 não foram testados**, porque ainda não existem monstros para eles. Os valores dessa faixa (crescimento de vida e dano, orçamento dos itens, tempo por encontro) são chute educado.
5. **O tempo de 3h40 supõe encontros do seu nível sempre à mão**, sem tempo perdido. Na prática vai demorar mais.
6. **Co-op (4 jogadores) ainda não entra na conta.** Em grupo, os monstros precisam de mais vida ou em maior número, senão ficam fáceis demais. Isso é da etapa de multiplayer.
7. **Arqueiro tem a maior soma de atributos (42)**, contra Cavaleiro 34, Curandeiro 33 e Ladino 41. Hoje compensa porque o Arqueiro tem pouca vida, mas isso precisa ser reavaliado quando as outras classes entrarem.

## Como mexer nos números

Abra `tools/balance/balance_sim.py`, altere a seção **PARÂMETROS** (vida e dano do lobo, crescimento por nível, curva de XP, pesos de loot) e rode `python tools/balance/balance_sim.py`. Ele reimprime todas as tabelas deste documento.
