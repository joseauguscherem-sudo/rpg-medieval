# Raridades, poderes e classes de item

Pedido do José (12/12): item não pode ter habilidade em tudo; a raridade é que dá o poder. Os números ficam em `scripts/itens/itens.gd` e `scripts/itens/dons.gd` (um lugar só pra ajustar).

## Raridades (6)
| Raridade | Cor | Peso no sorteio | Força dos números | Dom único | Classe divina/amaldiçoada |
| --- | --- | --- | --- | --- | --- |
| Comum | cinza | 62 | x1,0 | nunca | nunca |
| Incomum | verde | 25 | x1,5 | nunca | nunca |
| Raro | azul | 9 | x2,1 | nunca | nunca |
| Épico | roxo | 3,2 | x2,9 | 35% das peças que aceitam, dom fraco | 6% |
| Lendário | laranja | 0,8 | x4,0 | 80%, dom forte | 18% |
| Mítico | vermelho | 0,12 | x5,5 | 50%, dom mais forte de todos | 40% |

A sorte do personagem puxa o sorteio pras raridades altas (como antes). Baús e monstros fortes já garantem raridade mínima.

## Dom único
- Só em anel, brincos, acessório e capa. Passivo: vale ao vestir, sem tecla e sem recarga.
- Os 12 dons continuam (ver `Dons.TODOS`). Os que mudam o jogo (dash infinito, fôlego infinito, segunda chance) só saem de Lendário pra cima; os outros saem de Épico.
- A força do dom por raridade: Épico 1,2 · Lendário 2,0 · Mítico 3,0.

## Classe da peça (divina ou amaldiçoada)
- Vale pra qualquer peça (capacete, colete, luvas, capa, botas, anel, brinco, escudo, acessório), de Épico pra cima.
- **Divina** (abençoada por uma das 6 divindades): bônus extra da divindade + alcance e tamanho dos ataques maiores.
- **Amaldiçoada**: bônus bem maior, alcance e tamanho ainda maiores, mas cobra um preço (perde vida, fôlego, defesa, velocidade ou crítico, conforme a divindade).
- Alcance: +5% (divina) ou +10% (amaldiçoada) por peça, multiplicado pela força da raridade e do nível. Teto de 30% por peça, 60% no total.
- Tamanho dos ataques: +7% ou +14%, teto de 45% por peça, 80% no total.
- Onde vale: alcance do golpe da espada e da adaga, da magia e da flecha (velocidade); tamanho das áreas (giro da espada, zonas do cajado, veneno e chuva do arco).
- "Entre outras classes": a tabela `Dons.CLASSES` aceita mais entradas (ex.: ancestral, abissal). Falta o José dizer quais e o que cada uma faz.

## Em aberto (perguntar pro José)
1. Mítico com poder em só metade das peças (como ele pediu) e Lendário em quase todas: confirmar que é isso mesmo, ou se o Mítico deveria ter mais.
2. Quais outras classes além da divina e da amaldiçoada, e que poder cada uma dá.
3. Peças da Forja (catálogo em `data/`) ainda não têm classe nem dom: entram numa próxima.
