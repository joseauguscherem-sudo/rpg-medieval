# Diretriz prioritária — interface (Tab), 12/12/2026

Colada pelo José no meio da sessão. **Vale sobre instruções anteriores de interface.** Resumo do que ela pede e o andamento.

## O que pede
- O **personagem 3D é o centro do Tab**, com os equipamentos realmente vestidos; espaços de equipamento em volta; atributos compactos;
  **embaixo, ícones das habilidades ativas, da suprema e das passivas equipadas**. Nada de descrição de habilidade aberta o tempo todo.
- **Tooltip universal** reutilizável (habilidades, supremas, passivas, talentos, armas e armaduras, relíquias, consumíveis, efeitos): perto do cursor,
  dentro da tela, some quando o mouse sai, só o que importa, e **compara equipamento com o vestido**.
- **Inventário**: grade visual, categorias, filtros, ordenação, capacidade que cresce com mochilas. Ícones (depois, renderizados do Blender), não texto.
- **Árvore de maestria** por arma: extensa, ramos interligados, **zoom e arrastar**; dá pra combinar habilidades de subclasses diferentes (inclusive supremas)
  cumprindo requisitos; pontos pra fechar ~2 ramos e investir parcialmente em outros; subclasses podem exigir relíquias, equipamento, descobertas,
  missões, chefes; **celestial e demoníaca ficam reservadas pra ascensão**; tooltips em vez de texto longo.
- **Arte**: fantasia medieval sombria, elegante e legível; textura discreta, molduras trabalhadas, ícones próprios, cor por elemento e raridade;
  evitar excesso de dourado, brilho exagerado e cara de aplicativo administrativo (referências: Diablo, Dark Souls, Path of Exile, sem copiar).
- **Godot**: Theme compartilhado, componentes, slots, tooltips, painéis; Resources alimentando ícones, atributos, habilidades e descrições;
  SubViewport pro personagem; **dados reais**, nada de imagem estática; reaproveitar componentes; registrar o progresso; preservar o que funciona.

## Andamento (ordem de execução da diretriz)
| # | Passo | Estado |
| --- | --- | --- |
| 1 | Auditar a interface existente | feito: `ficha.gd` (Tab), `aba_maestria.gd` (anel + trilha de 5 passos + subclasses, ainda com estilo próprio marrom), `hud.gd`, `roda.gd`, `mapa.gd`; `estilo.gd` (HUD, tons quentes) |
| 2 | Reconstruir a estrutura visual do Tab | feito: `TemaRpg` (ardósia, aço, marfim), abas Personagem · Inventário · Maestria · Talentos · Missões, Q/E passam as abas |
| 3 | Tela do personagem | feito: personagem 3D central com as peças vestidas, slots em volta, atributos compactos, barra de habilidades e passivas embaixo |
| 4 | Sistema universal de tooltips | feito: `TooltipRpg` (componente) + `DadosTooltip` (conteúdo a partir dos dados reais); `TooltipRpg.ligar(controle, gerador)` serve pra qualquer coisa |
| 5 | Inventário | feito: grade com casas vazias, filtro (Todas/Armaduras/Acessórios), ordenação (Poder/Raridade/Nível/Chegada), barra de capacidade, tooltip com comparação, **mochila equipável** (espaço novo; capacidade por raridade, teto 60; não deixa tirar nem trocar se os itens não couberem). Falta: mais categorias (consumíveis, materiais), ícones renderizados do Blender, modelo 3D da mochila nas costas |
| 6 | Árvore de maestria | **feito** (aba "Árvore", `classes/arvore.gd` + `interface/arvore_maestria.gd`): por arma, 5 a 8 ramos de 7 nós, ramos vizinhos ligados, **zoom (roda do mouse) e arrastar**, tooltip em cada nó, clique aprende. Pontos = os mesmos da trilha (1 por nível); orçamento não compra tudo. Nós pequenos e médios dão bônus reais; **habilidades ativas e supremas aparecem como "em desenvolvimento"**; ramos de luz, sombras, escuridão, abismo e bênçãos **reservados pra ascensão**. Falta: as habilidades de cada ramo, requisitos de relíquia, missão e chefe, combinar subclasses (hoje as subclasses continuam na aba Maestria) |
| 7 | Integrar habilidades e passivas equipadas | feito na tela do personagem; as passivas são as 2 da trilha + o dom de cada acessório vestido |
| 8 | Testar na arena DEV | **F12** no jogo abre a arena (de novo volta), com o Tab e a árvore; falta uma bateria de fotos lá |

Outros arquivos: `scripts/interface/tema_rpg.gd`, `tooltip_rpg.gd`, `dados_de_tooltip.gd`; fotos de conferência com
`-- --ficha[=inventario|maestria] --detalhe=capa|hab3|passiva|mochila0`.

## Pendências de arte (ele pediu mais identidade)
Molduras trabalhadas com cantoneiras, ícones próprios das habilidades do arco (hoje são letras: o arco clássico não tem arte), fundo com textura discreta,
cor por elemento nos ícones, HUD com o mesmo tema (`estilo.gd` ainda é o marrom antigo).

## Reorganização do Tab (pedido do José, 13/12)
O Tab agora tem 4 abas: **Personagem** (personagem 3D, equipamento, atributos, missões como pergaminhos, mochila com filtro e ordenação e a barra de habilidades:
personagem e inventário são uma tela só), **Talentos**, **Maestria** (a árvore grande; a Maestria velha foi absorvida: o *tronco* é a trilha de 5 passos
com as habilidades Q, F e R e as passivas, e termina nas subclasses, que se escolhem no fim do tronco sem gastar ponto; clicar numa arma já equipa) e **Missões**
(um cartão por missão). A aba Inventário e a aba Árvore separadas deixaram de existir; `aba_maestria.gd` foi apagado.
