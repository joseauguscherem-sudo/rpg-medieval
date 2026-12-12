# RPG medieval co-op — instruções para qualquer assistente de código

Jogo do José pra jogar com amigos (até 4). **Godot 4.7.2** (GDScript), mundo e personagens 3D (modelos CC0),
câmera atrás do ombro. Pasta oficial: `C:\Users\José\Desktop\rpg`. GitHub **privado**:
https://github.com/joseauguscherem-sudo/rpg-medieval (o repositório fica privado: há modelos com licença que
proíbe repassar, ver `assets/3d/LICENCAS.txt`).

## Como falar com o José
- Português do Brasil, direto, informal ("tu"). Costuma ditar por voz, então esperar palavras trocadas.
  Frases do jogo também em português do Brasil ("Você derrotou", nunca "derrotaste").
- Quer **ver**: confira por captura de tela a cada etapa. Não esconda texto importante atrás de caixas de pergunta.
- Prefere soluções gratuitas; peça antes de gastar dinheiro ou créditos pagos. Nunca grave chave de API no projeto.
- **Salvar no GitHub a cada etapa**: commit + `git push origin master`.
- Não usar subagentes sem ele pedir. Quando um pedido tem várias partes, entregar todas (ele cobra o que fica de fora).
- Ele reprova habilidade desenhada sem perguntar: partir das ideias dele.

## Rodar, testar, fotografar
- Jogar `JOGAR.bat`, editor `EDITAR.bat`, testes `TESTAR.bat` (precisa terminar com "0 falha(s)"). Godot em `tools/godot-4.7.2/`
  (o `_console.exe` mostra erros).
- Depois de criar script, `class_name`, textura ou som: `Godot --headless --import --path .`
- Testes: `Godot --headless --fixed-fps 60 --path . --script res://tests/teste_jogo.gd` (código de saída = número de falhas).
- Foto: `Godot --path . -- --captura=screenshots/x.png [opções]`. A **lista completa de opções está no topo de
  `scripts/main.gd`** (`--pos`, `--angulo`, `--camera`, `--quadros`, `--medir`, `--arma`, `--povo`, `--monstro`, `--montado`...).
  `--medir` imprime fps, nós, memória e tempo de script. As fotos vão pra `screenshots/` (fora do git, apague quando quiser).
- Os testes rodam num campo plano em (3000, 0, 0), fora da grade do relevo, mais o mundo de verdade montado.
- Higiene: `python tools/auditar_projeto.py` lista o que sobrou sem uso (assets, scripts, duplicados, arquivos órfãos).
  `python tools/auditar_projeto.py --verificar` falha se há referência quebrada ou órfão (o `TESTAR.bat` roda).

## Onde está cada coisa
`scripts/main.gd` monta o mundo; o resto fica em subpastas por assunto:
- `jogador/` jogador (movimento, câmera, vida, XP, montaria, dons), boneco 3D, poses, golpes, rastro, roupa.
- `armas/` combate comum e uma pasta por arma. `classes/` árvore de classes e maestria (`docs/armas-e-classes/arvore-de-classes.md`).
- `inimigos/`: `lobos/lobo.gd` é a base de todos; `especies.gd` ficha e golpes dos outros (`TRACOS` = jeitos de lutar,
  `tracos.gd`); `monstro.gd` a cabeça deles; `corpos/` humanoide e criatura; `povoador.gd` bandos fixos por região;
  `ecologia.gd` bichos soltos em volta do jogador; `ninhos.gd` lobos da floresta; `divindades.gd` bênção/maldição.
- `mundo/` o mundo (redondo, vila no centro, raio jogável 622 m; `docs/mapa/mapa-novo.md`): `relevo.gd` é a planta (lugares,
  altura do chão em qualquer ponto, estradas, biomas, zona segura); `terreno.gd` chão, água, lava e borda;
  `vegetacao.gd`; `obra.gd` monta construções com o kit `assets/3d/construcao/`; `cidade.gd` Oakhaven; `floresta.gd`;
  `regioes/` uma classe por lugar (ironford, mistwatch, anoes, estabulo, lote...); `terrenos.gd` terrenos à venda;
  `bicho.gd` animais; `mundo_aberto.gd` junta tudo; `atmosfera.gd` clima; `shaders/`.
  **Tudo que anda ou nasce usa `Relevo.altura(x, z)` / `Relevo.no_chao(x, z)` pra y.** Cache do relevo e das cores em
  `%APPDATA%\Godot\app_userdata\RPG Medieval\` (refaz sozinho se o código mudar).
- `itens/`: `itens.gd` 6 raridades (Comum a Mítico) e bônus; `dons.gd` poderes por raridade: dom único passivo (Épico pra cima, só acessórios) e classe divina/amaldiçoada (alcance e tamanho dos ataques; `docs/itens/raridades-e-poderes.md`); `baus.gd`/`bau.gd`
  baús e "vasculhar"; `licencas.gd` Guilda; `acabamento.gd` textura de itens e armas (`docs/itens/texturas-itens.md`); `forja.gd`.
- `interface/` HUD, ficha do Tab, aba Maestria, roda de habilidades, mapa. `npcs/` armeiro, comerciantes, `povo.gd`
  (moradores e conversa; morador novo = uma linha em `Povo.GENTE`). `missoes/missoes.gd` (missão nova = uma entrada
  em `Missoes.TODAS`). `nucleo/` entradas, save, som, efeitos; `vfx.gd` efeitos prontos (`assets/BinbunVFX*`, CC0): `Vfx.tocar/anexar/viajar/acerto`, galeria de teste `--vfx=`.
- `mundo/masmorras/`: `masmorras.gd` registro D01 a D08 (só a D01 ativa; o resto é reserva sem coordenada), `d01_toca.gd` a Toca dos Lobos por dentro
  (interior isolado em x=5000, entra pela passagem no fundo da toca do mundo, Lobisomem nv 25 só à noite), `transicao.gd` tela escura.
- `dev/arena_dev.gd`: Arena DEV (`ARENA.bat` ou `-- --arena[=id,nivel,quantos] [--painel]`, F2 abre o painel; só em build de desenvolvimento, não grava save).
- `nucleo/circulo_runico.gd`: círculo rúnico de aviso no chão (Decal; texturas de `tools/gerar_runas.py`). Os monstros usam nos golpes com raio ≥ 2,5 m.
- `tools/blender/`: Blender 5.3 em linha de comando (`blender --background --python tools/blender/<gerador>.py`). `rpg_blender.py` é a biblioteca;
  geradores `espada_aprendiz.py`, `adaga_aprendiz.py`, `cajado_aprendiz.py`, `arco_conceito.py`; `.blend` editáveis em `tools/blender/fontes/`;
  GLB em `assets/3d/armas/` (`ArmasIniciais.MODELOS_DO_BLENDER` liga o arquivo à arma; esses modelos já têm textura e não passam pelo `Acabamento`).
- `data/` dados. `assets/` modelos, texturas, sons. `tools/` geradores e auditoria. `tests/` testes. `docs/` ver abaixo.
- Golpe de inimigo novo: uma entrada em `especies.gd` (o teste força todos, um por um).

## Regras do código
- O que o jogador quer (`_ler_intencao`) fica separado do que acontece (`_aplicar`), pro multiplayer.
- Classe/arma/espécie/dom é dado, não código fixo. Tudo sólido precisa de colisão.
  Camadas: 1 mundo, 2 vegetação, 4 inimigos, 8 jogador, 16 área de acerto.
- Meta: 60 quadros travados (o PC tem histórico de travamentos). Texturas em 1K, `MultiMesh` pra repetição,
  `visibility_range_end` nas peças pequenas (`.agents/skills/godot-desempenho`).
- Antes de dizer que funciona: rodar os testes e olhar uma foto. Teste novo junto de toda funcionalidade nova.
- Asset novo: anotar origem e licença em `assets/3d/LICENCAS.txt`, modelo em GLB, textura até 1024 px.
  Nada de rascunho, ZIP ou foto dentro do repositório (o git guarda o histórico; apague o que sair do jogo).

## Organização (regra do José, vale pra todo assistente)
**Uma coisa, um lugar.** Antes de criar ou mexer, ache a pasta do assunto; não existe? cria com `LEIA-ME.md`. **Cidade é uma pasta**
(`docs/cidades/<cidade>/` com ficha e desenhos; `assets/cidades/<cidade>/` pra arte do jogo). O Claude do chat não mexe em `scripts/` nem `assets/`:
entrega em `entregas/<assunto>/` e o Claude Code integra. Toda entrega entra em `docs/CONTROLE.md`. Mapa completo e regras: **`docs/ORGANIZACAO.md`**.

## Decisões do José (não desfazer sem perguntar)
- **A arma define a família** (espada, adaga, arco, cajado); troca de arma e de subclasse só no Tab, aba **Maestria**
  (cada nível da arma dá 1 ponto; trilha de 5 passos: Q no 1º, F no 3º, R no 5º; completa, abre 2 subclasses).
  Classe não se troca com NPC. **Mago é de média e longa distância.**
- Três níveis com teto: personagem 50, arma 100 (sobe usando), habilidade 20.
- **Acessórios não têm tecla**: cada anel, brinco, acessório e capa traz um dom único que vale ao vestir, e pode vir
  abençoado ou amaldiçoado por uma das 6 divindades.
- Mundo grande e redondo, vila no centro, dificuldade sobe com a distância. Mapa M mostra só nomes.
- Os dragões e as missões deles ele quer ver depois. Falas dos moradores e ajuste das missões também.
- Ele reprovou personagem cabeçudo/de brinquedo: quer adulto, bonito, com animação solta.

## Números que valem (o resto está no código)
- XP pro próximo nível: `40 + 35·(n−1) + 5·(n−1)²`. Lobo: vida `15 + 6·nível`, dano `3 + 1,4·nível`.
  Nível e vida do inimigo só aparecem depois de ele tomar dano; cor pela diferença de nível pro jogador.
- Controles: WASD anda, Ctrl corre, C agacha, Alt esquiva, Shift mobilidade da arma, Espaço pula, Q/E/F/R habilidades,
  segurar E perto de NPC/baú/fogueira interage, G monta e desce, Tab ficha (Q e E passam as abas), M mapa, H ajuda, F3 desempenho, **F12 arena de testes** (só em desenvolvimento; F12 de novo volta).

## Documentos (`docs/`, uma pasta por assunto; regra em `docs/ORGANIZACAO.md`)
- **`v2/LEIA-ME.md` a grande atualização de 12/12 (Blender, bestiário de 49 inimigos, catálogo de 156 armas, dungeons): estado e próximos passos.**
- `jogo/`: `visao-do-jogo.md` palavras do José · `auditoria-e-plano.md` **o que falta e a ordem do que fazer** (marcar o que ficar pronto) · `motor-godot-ou-unity.md`.
- `mapa/mapa-novo.md` planta do mundo · `cidades/<cidade>/` ficha e desenhos de cada cidade · `masmorras/guildas-e-masmorras.md`.
- `armas-e-classes/`: `direcao-armas-e-classes.md`, `arvore-de-classes.md` · `itens/`: `raridades-e-poderes.md`, `texturas-itens.md`, `forja-playtest.md`.
- `inimigos/`: `modelos-de-inimigos.md`, `balanceamento-de-niveis.md` · `efeitos/efeitos-visuais.md` · `interface/diretriz-interface.md` · `animacoes/` · `assets/onde-conseguir-assets.md`.
- `CONTROLE.md` quem fez o quê (linha nova a cada entrega) · `entregas/` caixa de entrada do Claude do chat.
