# RPG medieval co-op — instruções para qualquer assistente de código

**Antes de implementar:** ler [a direção atual de armas, classes e equipamento](docs/direcao-armas-e-classes.md). Ela registra as decisões mais recentes do José e o handoff da branch de testes.

Jogo do José para jogar com amigos (até 4). **Godot 4.7.2** (GDScript), mundo e personagens 3D
(modelos CC0), câmera atrás do ombro. Pasta na Área de Trabalho (`C:\Users\José\Desktop\rpg`; o
caminho antigo `C:\Users\José\rpg` é um atalho que aponta pra ela).

## Como falar com o José
- Português, direto, informal ("tu"). Costuma ditar por voz.
- Quer **ver**: confira por captura de tela e abra a janela do jogo a cada etapa.
- Não esconda texto importante atrás de caixas de pergunta.
- Prefere soluções gratuitas; peça antes de gastar dinheiro ou créditos pagos.

## Rodar e testar
- Jogar: `JOGAR.bat`. Editor: `EDITAR.bat`. Testes: `TESTAR.bat`.
- Godot: `tools/godot-4.7.2/` (o `_console.exe` mostra erros).
- Depois de criar script, `class_name`, textura, sprite ou som: `--headless --import --path .`
- Testes: `--headless --fixed-fps 60 --path . --script res://tests/teste_jogo.gd` (todos OK; código de saída = falhas).
- Captura: `--path . -- --captura=screenshots/x.png [--mirar --atirar --carregar --mapa --medir] [--pos=x,z] [--angulo=yaw,pitch] [--quadros=n]`

## Onde está cada coisa
Organização por assunto (11/12/2026). `scripts/main.gd` monta o mundo; o resto fica em subpastas:
- `scripts/jogador/` jogador (movimento, câmera, vida, XP), boneco 3D, poses, golpes, rastro, roupa.
- `scripts/armas/` combate comum e uma pasta por arma. `scripts/classes/` árvore de classes e maestria.
- `scripts/inimigos/`: `lobos/lobo.gd` é a base de todos; `lobos/poder_raro.gd` os golpes dos lobos;
  `especies.gd` ficha e golpes dos outros; `monstro.gd` a cabeça deles; `corpos/` humanoide e criatura;
  `povoador.gd` onde cada região nasce; `divindades.gd`; `ninhos.gd` os lobos da floresta.
- `scripts/mundo/` o mundo (redondo, vila no centro, raio jogável 622 m; ver `docs/mapa-novo.md`):
  `relevo.gd` é a planta (onde fica cada lugar, altura do chão em qualquer ponto, estradas, biomas, zona segura);
  `terreno.gd` faz o chão com colisão, água, lava e a parede invisível da borda; `vegetacao.gd` árvores/pedras/capim
  por bioma; `obra.gd` monta construções com as peças do kit (`assets/3d/construcao/`); `cidade.gd` Oakhaven;
  `floresta.gd` a toca e detalhes; `regioes/` uma classe por lugar (ironford, mistwatch, anoes, fogo, gelo...);
  `mundo_aberto.gd` junta tudo; `atmosfera.gd` o clima por bioma; `shaders/`.
  **Tudo que anda ou nasce usa `Relevo.altura(x, z)` / `Relevo.no_chao(x, z)` pra y.** Cache do relevo e das cores
  em `%APPDATA%\Godot\app_userdata\RPG Medieval\` (`relevo.cache`, `cores.cache`; refaz sozinho se o código mudar).
- Novos em 12/12: `inimigos/ecologia.gd` (bichos soltos em volta do jogador, nível pela distância da vila);
  `itens/baus.gd` + `bau.gd` (32 baús e lugares de inspeção, janela de "vasculhar" segurando E; baú pede licença);
  `itens/licencas.gd` (Guilda de Oakhaven, NPC Iara); `itens/dons.gd` (dom único passivo nos anéis, brincos, acessórios e capas, e bênção/maldição das divindades; sem tecla).
- Mais em 12/12: `jogador/montaria.gd` + `mundo/bicho.gd` (animais Quaternius em `assets/3d/animais/`; G monta/desce;
  estábulo em `mundo/regioes/estabulo.gd`); `mundo/terrenos.gd` + `regioes/lote.gd` (terrenos à venda pela Iara, casa,
  fogueira de descanso); `inimigos/tracos.gd` (jeitos de lutar por espécie, lista em `Especies.TRACOS`);
  `itens/acabamento.gd` (textura de itens e armas, ver `docs/texturas-itens.md`).
- `scripts/interface/` HUD, ficha do Tab, aba Maestria, roda, mapa. `scripts/itens/` itens, saque e Forja.
- `scripts/npcs/` armeiro, comerciantes (ferreiro, alquimista), `povo.gd` (moradores das 4 cidades e a conversa) e
  `morador.gd` (corpo e passeio). `scripts/missoes/missoes.gd` as missões e regras (morador novo = uma linha em
  `Povo.GENTE`; missão nova = uma entrada em `Missoes.TODAS`). `scripts/nucleo/` entradas, save, som, efeitos.
- Foto de cidade/conversa: `--povo=cidade`, `--falar=pessoa`, `--missoes=a,b`, `--ficha=missoes`.
- Golpe de inimigo novo: uma entrada em `especies.gd` (o teste força todos, um por um).
- Foto de inimigos: `--monstro=id,nivel,metros;id,nivel,metros`. Sem os bandos: `--sem-bandos`.
- Foto de qualquer lugar: `--camera=x,y,z,ax,ay,az` (câmera livre, sem HUD), `--semnevoa` (sem névoa, vista do alto),
  `--mapa` (abre o M). Peças 3D: `assets/3d/construcao/` e `assets/3d/natureza/` (Quaternius, CC0).
- Os testes rodam num campo plano em (3000, 0, 0), fora da grade do relevo, mais o mundo de verdade montado.
- **O repositório fica privado** (há modelos com licença que proíbe repassar: ver `assets/3d/LICENCAS.txt`).
- `data/` dados. `assets/` modelos, texturas, sons. `tools/` geradores. `tests/` testes.
- `docs/plano-de-integracao.md` **o que está sendo construído agora** (marcar o que ficar pronto);
  `docs/recebido/` material original do José (a Godot ignora).
- Pra ver golpes na captura: `--lobo=nivel,metros`; arma e subclasse: `--arma=cajado --caminho=glacial`.

## Regras do código
- O que o jogador quer (`_ler_intencao`) fica separado do que acontece (`_aplicar`), pro multiplayer.
- Classe/arma é dado, não código fixo.
- Tudo sólido precisa de colisão. Camadas: 1 mundo, 2 vegetação, 4 inimigos, 8 jogador, 16 área de acerto.
- Meta: 60 quadros travados. O PC tem histórico de travamentos.
- Nunca grave chave de API em arquivo do projeto.

## Direção do jogo (decidida pelo José em 2026-12-10)
- **A arma define a família de classe**, sem prender o personagem a ela. Todos começam com roupa básica e escolhem entre espada, adaga, arco e cajado com o armeiro.
- Três níveis separados, com teto: personagem 50, arma 100 (sobe usando), habilidade 20.
- Barra extra por arma: arco = foco, cajado = mana, faca = furtividade (espada = fúria é sugestão).
- Menus de armas e de habilidades. Ult do arqueiro: chuva de flechas localizada, carga mais longa.
- O arqueiro de folhas atual segue no jogo por enquanto e pode virar **skin** no futuro.
- Desenho completo: `docs/superpowers/specs/2026-12-10-armas-e-progressao-design.md`
  (**proposta: confira com o José se já foi aprovada antes de construir**).
- Referências: Blox Fruits (sem frutos) e sorte de RPG de mesa.

## Números atuais
- Controles em `codex/testes`: WASD move, C agacha, Ctrl corre, Alt esquiva, Shift aciona a mobilidade da arma, Espaço pula, Tab abre a ficha e M o mapa.
- Segurar E perto do armeiro abre diálogo no mundo. Em combate, Q/E/F/R são habilidades da arma usada.
- Subir de nível dá 2 pontos; progresso salvo (`progresso.gd`) (não há mais vida/dano automáticos por nível).
- **Ler primeiro: `docs/plano-do-jogo.md` (ideias e ordem) e `docs/pedidos-pendentes.md`.**
- GitHub (privado): https://github.com/joseauguscherem-sudo/rpg-medieval. Ferramenta portátil em `tools/gh/` (fora do git).
- XP pro próximo nível: `40 + 35·(n−1) + 5·(n−1)²`. XP do lobo: `(8 + 6·nível) × 0,85–1,2` (alfa ×1,5),
  ajustado em ±10% por nível de diferença (entre 25% e 150%).
- Lobo: vida `15 + 6·nível` (alfa ×1,5), dano `3 + 1,4·nível`. Garra a partir do nível 4, sangramento do 6,
  uivo que apressa a matilha do 8 e no alfa.
- 24 lobos sorteados pela floresta (`scripts/inimigos/ninhos.gd`): nível 3–4 perto da cidade até 10 na toca.
- Nível e vida do lobo só aparecem depois de ele tomar dano. Cor pela diferença de nível pro jogador:
  verde (até 2), amarelo-alaranjado (3+), laranja (10+), vermelho (15+), preto (100+), cinza (bem abaixo).

## Modelos 3D (trocados em 2026-12-10)
- O José achou o 2D com cara de foto e travado, e **reprovou personagem cabeçudo/de brinquedo** (KayKit).
  Quer adulto, bonito, com animação solta.
- Boneco: `assets/3d/heroi/` (Quaternius: corpo, roupa de camponês e animações, CC0). Montagem em
  `scripts/jogador/boneco3d.gd`; a puxada do arco é feita nos ossos em `scripts/armas/arco/pose_arco.gd`. Texturas em 1K.
- Lobo: `assets/3d/lobo/` (Quaternius, CC0), `scripts/inimigos/lobos/lobo3d.gd`.
- Roda de habilidades no canto: `scripts/interface/roda.gd` (Q, E, F vazio, Shift em volta; R = ult no meio).
- `assets/2d/` é o visual antigo, sem uso.

## O que o José pediu e ainda falta
- Menus de armas e habilidades, itens que deixam mais forte, os três níveis e salvar o progresso.
- 4 habilidades + ult por arma, **cada arma com mistura diferente** (ataque, defesa, mobilidade).
- Refazer o disparo múltiplo (ele achou ruim). Chuva de flechas na ult.

## Sistemas novos (10/12/2026, à noite)
- `scripts/jogador/golpes.gd`: cada golpe é um recorte de animação pronta com o ritmo refeito. É a única fonte
  dos tempos (animação, dano, trava e rastro). Golpe novo = uma linha na tabela + `preparar("nome", ...)`.
- `scripts/jogador/rastro.gd` risco da lâmina; `scripts/jogador/pose_armas.gd` só cajado em pé e guarda.
- Nível por arma (até 100, +2% de dano cada, +1 ponto de maestria); golpes maiores no 10 e 20.
  Personagem até 50.
- Itens: `scripts/itens/itens.gd` (raridades e bônus), `scripts/itens/saque.gd` (no chão). Armeiro vende e compra.
- Chefe: `scripts/inimigos/lobos/lobisomem.gd`, corpo em `scripts/inimigos/lobos/modelo_lobisomem.gd`. Lobos raros têm poder próprio.
- Falta: modelo melhor de lobisomem e dos bichos do pântano (o José está vendo no meshy.ai), mais golpes
  (a Universal Animation Library 2 já está em `assets/3d/heroi/animacoes2.glb`; sobram animações sem uso, ver `docs/auditoria-e-plano.md`), multiplayer.
- Antes de dizer que funciona: `tests/teste_jogo.gd` usa todas as habilidades das quatro armas.

## Estado em 10/12/2026 (noite)
- **Salvar no GitHub a cada etapa** (pedido do José): commit + `git push origin master`.
- Visão do jogo em `docs/visao-do-jogo.md`; time de agentes em `docs/agentes.md`; recomendações em `docs/estudos/`.
- Mapa: refeito em 12/12 (redondo, relevo, vila no centro, dificuldade por anel); ver `docs/mapa-novo.md`.
  Interface: `scripts/interface/hud.gd`, `roda.gd`, `estilo.gd`, `mapa.gd` (mapa M redondo só com nomes).
- Magias do cajado e a tesoura das adagas são poses em `scripts/jogador/pose_armas.gd` (`MAGIAS`); adaga é dupla.
- A nuvem ataca: carregada dá +25% de dano por 14 s.
- Próximo: evoluções por arma (4 estágios), cidade com lojas, monstros melhores, acampamento de bandidos.


## Árvore de classes (docs/arvore-de-classes.md)
- `scripts/classes/classes.gd`: famílias e caminhos; `feito` = jogável. Prontos: os quatro iniciais e as 8 subclasses
  da Maestria. Cada subclasse é um arquivo em `scripts/armas/<arma>/` que herda o combate da arma; o que vários
  usam fica em `armas/comum/` (projétil e área no chão). O que o inimigo sofre (marca, atordoar, queimar, dose)
  está em `lobos/lobo.gd`. Ícones: `python tools/gerar_icones.py`. `scripts/jogador/vestimenta.gd`: peças no boneco.
- **Maestria** (`scripts/classes/maestria.gd`, `aba_maestria.gd`): cada nível da arma dá 1 ponto; trilha de 5 passos
  por arma libera Q, F e R e dá bônus; completa, abre 2 subclasses. Troca de arma e subclasse **só no Tab**
  (o armeiro só empresta a primeira arma, vende e compra). Não voltar a trocar classe com NPC.
- **Mago é de média e longa distância** (pedido do José): nenhuma habilidade de perto.
- Cajados em GLB vão em `assets/3d/cajados/<id>.glb` (ex.: `geada.glb`); sem o arquivo, vale o modelo por código.
  Até 10/12 os GLB do outro chat **não** estavam no repositório.
- Moradores e missões entraram em 11/12. Próximos: dragões (o José quer ver depois) e as evoluções por arma.
  Não usar subagentes sem o José pedir.
