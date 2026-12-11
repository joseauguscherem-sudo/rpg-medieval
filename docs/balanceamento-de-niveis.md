# Balanceamento de níveis (11/12/2026)

Personagem vai até o 50. Cada região tem uma faixa; o jogador deve sempre ter uma região um pouco
acima dele pra ir. **Inimigo não sobe junto com o jogador.**

| Região | Nível dos inimigos | Hoje no jogo? |
| --- | --- | --- |
| Vila (Oakhaven) | sem inimigo | sim |
| Bosque da entrada | 1 a 4 | sim |
| Mata fechada | 4 a 7 | sim |
| Mata funda | 7 a 10 | sim |
| Arredores da toca | 9 a 12 | sim |
| Lago e pântano | 7 a 13 | sim (sapo 7–9, espírito 8–11, árvore 12–13) |
| Acampamento dos bandidos | 12 a 16 (capitão 16) | sim |
| Lobisomem (chefe) | 15 | sim |
| Floresta dos elfos negros | 18 a 23 | sim |
| Terras dos ogros | 24 a 30 | sim |
| Caverna dos dragões | 32, 34, 36 e 38 | sim |
| Cidades, anões, terrenos | sem inimigo | |

Mudou em relação ao material recebido: bandidos eram 8 e 12 (ficariam abaixo de quem já chegou lá);
ogros eram 22 e dragões 35 e 36, com um buraco grande entre os dois.

## Contas atuais (lobo comum)
- Vida: `15 + 6·n + 6·max(0, n−5)` (alfa ×1,5). Dano: `3 + 1,4·n` (alfa ×1,1).
- XP: `(8 + 6·n) × 0,85 a 1,2` (alfa ×1,5), ajustado em 10% por nível de diferença (25% a 150%).
- XP pro próximo nível: `40 + 35·(n−1) + 5·(n−1)²`. Dá uns 15 inimigos do teu nível no 15, 24 no 25
  e 32 no 35: chefes e elites precisam render bem mais.
