# Armas e progressão

Data: 2026-12-10 · **Proposta, esperando o José aprovar.** Substitui a ideia de classes.

## A ideia em uma frase
Não existe classe: tu nasce com roupa simples, escolhe uma arma, e **o que tu usa é o que fica forte**.

## Começo do jogo
1. Boneco com roupa básica, sem defesa e sem arma.
2. Escolhe **uma** das quatro armas básicas: **espada, faca, arco ou cajado**.
3. As outras três básicas liberam no **nível 5** do personagem. As avançadas liberam usando as básicas.

## Três níveis separados

| O quê | Máximo | Como sobe | O que dá |
|---|---|---|---|
| Personagem | 50 | derrotando inimigos | +vida, +dano, libera armas |
| Arma | 100 | usando aquela arma | +1% de dano por nível, libera habilidades, muda o visual a cada 25 |
| Habilidade | 20 | com pontos que a arma dá | fica mais forte; a cada 5 muda de comportamento e de efeito |

- XP do personagem (como é hoje): `40 + 35·(n−1) + 5·(n−1)²`, cerca de 233 mil até o 50.
- XP da arma: `20 + 10·(n−1) + 0,6·(n−1)²`, cerca de 242 mil até o 100. Usando uma arma só, ela chega
  no 100 junto com o personagem no 50. Quem varia tem várias armas medianas.
- A arma ganha o mesmo XP do inimigo, dividido conforme o dano que cada arma deu nele.
- Pontos: 1 no começo e +1 a cada 2 níveis da arma (51 no total). Cada habilidade já chega no nível 1;
  levar as quatro ao 20 pede 76 pontos, então **tem que escolher**. Redistribuir é de graça na cidade.
- O progresso passa a ser **salvo no PC** (hoje zera quando fecha o jogo).

## Barras
Vida e vigor (correr e dash) pra todo mundo, mais **uma barra da arma**, que enche e é gasta na ult:

| Arma | Barra | Como enche |
|---|---|---|
| Arco | Foco | com o tempo; mais rápido parado e acertando de longe |
| Cajado | Mana | com o tempo |
| Faca | Furtividade | longe da vista do inimigo e acertando pelas costas |
| Espada | Fúria | batendo e apanhando; esvazia fora da luta |

Q e E continuam só com tempo de recarga.

## Habilidades
Libera pelo nível da arma: ataque normal e **E** no 1, **Q** no 5, **R** (ult) no 20.

| Arma | Clique | E | Q | R (ult) | Shift |
|---|---|---|---|---|---|
| Arco | tiro | flecha carregada ✔ | disparo múltiplo ✔ | chuva de flechas | salto das folhas ✔ |
| Espada | combo de 3 golpes | investida | giro | rachar o chão | bloqueio com avanço |
| Faca | facadas rápidas | arremesso de facas | passo nas sombras | dança das lâminas | rolamento |
| Cajado | raio arcano | bola de fogo | prisão de gelo | meteoro | teleporte curto |

✔ = já funciona hoje.

### O arco, nível por nível

| Habilidade | Nv 1 | Nv 5 | Nv 10 | Nv 15 | Nv 20 |
|---|---|---|---|---|---|
| Flecha carregada | até 3× o dano | puxa mais rápido | raízes prendem 2 s | explosão maior | três explosões em sequência |
| Disparo múltiplo | 3 flechas | 4 flechas | 5 flechas | atravessam um inimigo | cada flecha estoura em folhas |
| Chuva de flechas | círculo de 4 m, 3 s | círculo de 6 m | deixa os inimigos lentos | enche o Foco mais rápido | termina com uma flecha gigante |

Entre um marco e outro, cada nível dá +5% de dano. A chuva é mirada no chão e tem carga mais longa que o E.

## Armas avançadas

| Arma | Libera com |
|---|---|
| Espada e escudo (cavaleiro) | Espada 15 |
| Espada grande (cavaleiro pesado) | Espada 30 |
| Duas espadas | Espada 20 + Faca 10 |
| Duas adagas | Faca 15 |
| Arco longo | Arco 20 |
| Besta | Arco 30 |
| Arco druida | Arco 40 |
| Grimório | Cajado 20 |

## Menus (Tab abre; não pausa, porque vai ser co-op)

```
 [ ARMAS ]  [ habilidades ]
  > Arco        nv 12  ####----   Foco      equipada
    Espada      nv  1  --------   Fúria
    Faca        libera no nível 5
    Arco longo  precisa de Arco 20

 [ armas ]  [ HABILIDADES ]            Arco · pontos livres: 2
    E  Flecha carregada   nv 4   próximo (5): puxa mais rápido   [+]
    Q  Disparo múltiplo   nv 3   próximo (5): 4 flechas          [+]
    R  Chuva de flechas   libera com Arco 20
```

## O boneco novo
Um boneco só, de roupa simples, com **a arma como peça trocável** por cima. O PixelLab tem uma
ferramenta pra isso (marcada como experimental: testar com uma arma antes de fazer todas).

- Teste grátis: restam 14 gerações, não cobre o boneco com todas as animações.
- Plano pago: US$ 12 por mês, 2.000 gerações. Estimativa do PixelLab pra um boneco com 7 animações
  em 64 px: cerca de 60. Dá pra assinar um mês e cancelar.
- De graça: sprites prontos de outros autores, com estilo diferente do resto.

O arqueiro de folhas de hoje vira skin do arco.

## Ordem de construção (cada fase termina jogável)
1. Base: arma como dado, os três níveis e salvar o progresso.
2. Menus de armas e habilidades, funcionando com o arco.
3. Foco e chuva de flechas.
4. **Multiplayer** (jogar com os amigos). Quanto mais armas existirem antes, mais caro fica fazer depois.
5. Boneco de roupa básica com a arma na mão.
6. Espada, depois faca, depois cajado: uma completa por vez.
7. Regiões e inimigos novos. Hoje o lobo mais forte é nível 10; passar muito disso precisa deles.
