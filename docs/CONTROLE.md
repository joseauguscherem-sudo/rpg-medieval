# Controle: quem fez o quê

Registro compartilhado entre os assistentes. **Linha nova a cada entrega**, a mais recente em cima. Quem entrega escreve; quem integra marca "integrado".

| Data | Quem | Assunto | Pasta | O que é | Estado |
| --- | --- | --- | --- | --- | --- |
| 13/12 | Claude Code | monstros afundando no chão e pele errada | `tools/blender/integrar_modelo.py`, `scripts/inimigos/lobos/lobo3d.gd` | achado: o Blender não atualiza a caixa de medida depois de escalar o modelo (`bound_box`), então todos os modelos do Meshy eram encaixados fora do lugar (afundados, descentrados, pesos de pele errados). Corrigido (caixa pelos vértices) e todos os 28 modelos refeitos; o corpo se levanta o quanto o clipe afundaria (`compensacao_do_chao`); lobisomem refeito com pesos por calor | feito, falta ele ver jogando |
| 12/12 | Claude Code | javali novo (Meshy) | `tools/meshy/integrar_tudo.py`, `assets/3d/inimigos/javali/javali_meshy.glb` | outro Javali de Ardósia (texto → imagem → 3D, ~33 créditos), no esqueleto e nos clipes do antigo; o antigo fica de reserva | feito, falta ele ver jogando |
| 12/12 | Claude Code | pé que desliza + brilho de aviso | `scripts/inimigos/lobos/lobo3d.gd`, `scripts/nucleo/efeitos.gd` | o ritmo do andar/corrida agora é medido no próprio clipe (velocidade do pé no chão) e escolhe andar ou correr conforme a velocidade; brilho de aviso/veneno/gelo só na borda do corpo (sem mancha chapada) | feito, falta ele ver jogando |
| 12/12 | Claude Code | 24 monstros via Meshy | `tools/meshy/`, `tools/blender/integrar_modelo.py`, `assets/3d/inimigos/` | modelos gerados a partir das pranchas do bestiário e integrados nos esqueletos existentes | feito, falta ele ver |
| 12/12 | Claude Code | bandidos (Blender) | `tools/blender/criaturas/bandidos.py`, `assets/3d/inimigos/bandidos/` | peças novas no esqueleto do herói: Espadachim, Atirador, Escudeiro (novo) e Capitão | feito, falta ele ver jogando |
| 12/12 | Claude Code | monstros novos (Blender) | `tools/blender/criaturas/`, `assets/3d/inimigos/{javali,cervo,urso,roedor,corvo}/` | fábrica de criaturas (modelo, esqueleto, cor, clipes, GLB) + 5 monstros da região 1 no jogo; golpes dos monstros soltam o corte de energia | feito, falta ele ver jogando |
| 12/12 | Claude Code | árvore de maestria | `scripts/classes/arvore.gd`, `scripts/interface/arvore_maestria.gd` | árvore grande por arma com zoom e arrastar, mochila equipável, F12 abre a arena | feito |
| 12/12 | Claude Code | organização | `docs/` | regra de pastas (`ORGANIZACAO.md`), pastas das cidades, caixa `entregas/`, docs agrupados por assunto | feito |
| 12/12 | Claude Code | interface | `scripts/interface/`, `docs/interface/` | Tab novo, tooltip universal, inventário com filtros, mochila equipável | feito |
| 12/12 | Claude Code | arcos | `assets/3d/armas/`, `tools/blender/` | arcos de Carvalho e do Caçador, câmera de mira de lado | feito |
| 12/12 | Claude Code | masmorra D01 | `scripts/mundo/masmorras/` | Toca dos Lobos por dentro, Lobisomem nível 25 só à noite | feito |
| 12/12 | Claude Code | arena de testes | `scripts/dev/` | Arena DEV (F12 no jogo, ou `ARENA.bat`) | feito |
| (a preencher) | Claude chat | animações | `entregas/animacoes/` | estudo de animação por arma e inimigo | aguardando |
