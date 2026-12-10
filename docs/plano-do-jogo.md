# Plano do jogo (ideias do José, 2026-12-10)

Para retomar com qualquer IA: ler `AGENTS.md`, depois este arquivo e `pedidos-pendentes.md`.
Marcado com (sugestão) = ideia da IA, o José ainda não decidiu. Para as decisões mais recentes de controles, progressão e equipamentos, leia [Direção de armas e classes](direcao-armas-e-classes.md).

## Hoje
Personagem 3D, arco completo na opinião dele (Q prende, E carregada, F veneno, R chuva), atributos ao
subir de nível, lobos até o nível 10. Ele gostou bastante; no nível 9 ficou fácil demais.

## Começo do jogo
- Nasce no meio da cidade. A história é contada ali (futuro).
- Antes de sair, vai no **armeiro** e pega **uma arma emprestada**: espada, adagas (assassino),
  cajado (mago) ou arco.

## Menu no Tab (com o boneco aparecendo)
- **Personagem:** capacete, colete, luvas, acessórios e mascote. Dão buffs (futuro).
- **Evolução:** os atributos.
- **Armas:** árvore de maestria. A maestria sobe usando a arma e desbloqueia outras.

| Família | Começa com | Desbloqueia |
|---|---|---|
| Arco | arco | besta, arco longo, mosquete (arma de caçador) |
| Espada | espada | espada longa, espadas duplas |
| Adagas | adagas | a definir |
| Cajado | cajado | a definir |

Cada arma: 4 habilidades + ult na roda, mobilidade própria no Shift (o rolamento é do arco).

## Raridade das armas
Iniciais são **comuns**. **Incomum** ganha habilidade diferenciada (ex.: gelo). Acima disso:
raro, épico, lendário (sugestão).

## Moedas e itens
- Lobo dá XP **e moeda**. Com moeda se compra.
- Itens que caem ou se compram, a começar por uma capa.

## Lobos
- **Quem te mata ganha nome**, fica mais forte e continua lá.
- Chance **bem rara** de nascer um lobo muito forte (sugestão: 1%, 5 níveis acima).

## Chefe da toca: lobisomem
- Nível **15** (o lobo comum vai até 10), junto com os 2 lobos alfa roxos.
- Garra dupla; invoca lobos; poder de pedra que prende ou deixa vulnerável.
- (sugestão) Fases: na metade da vida chama a matilha; no fim fica mais rápido.

## Ordem sugerida (sugestão)
1. Salvar progresso, acertar a dificuldade, menu no Tab.
2. Lobo com nome e o lobisomem: é o que tira a cara de jogo genérico.
3. Moedas, itens e os espaços de equipamento.
4. Armeiro e **espada** (a próxima arma: é a mais diferente do arco, a biblioteca de animações
   já traz golpe de espada, e as adagas reaproveitam o combate corpo a corpo).
5. Árvore de maestria e raridade. Depois adagas, cajado.
6. Multiplayer (quanto mais coisa antes, mais caro) e história.

## Se for gerar imagem ou modelo em outra IA
- Modelo 3D em **GLB**. Personagem precisa de esqueleto humanoide; o jogo usa os ossos da
  Universal Animation Library (Quaternius). Esqueleto diferente exige adaptar as animações.
- Textura até 1024 px, pro PC não pesar. Imagem de referência vai em `referencias/`.
- Anotar a origem e a licença em `assets/3d/LICENCAS.txt`.

## Perguntas pra quando voltar
- Confirma a espada como próxima arma?
- Armas de longe do arco (mosquete): pólvora cabe no teu mundo?

