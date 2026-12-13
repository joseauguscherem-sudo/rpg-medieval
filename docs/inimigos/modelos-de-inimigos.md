# Modelos de inimigos (baixados em 11/12/2026)

Licenças em `assets/3d/LICENCAS.txt`. **O repositório tem de continuar privado**: elfos e orcs usam a
Quaternius Asset License (usar no jogo pode; repassar os arquivos, não).

| Inimigo | Modelo | Licença |
| --- | --- | --- |
| Bandidos | Quaternius, roupa de patrulheiro no esqueleto do herói | CC0 |
| Elfos negros | Quaternius, Fantasy Races (elfos) + roupa tingida | QAL |
| Ogros | Quaternius, Fantasy Races (orc) ampliado, clava feita por código | QAL |
| Espírito das águas | corpo de elfa com material de água | QAL |
| Sapo | Quaternius, "Frog" | CC0 |
| Árvore anciã | Tennessippi, Treant Pack (3 ataques próprios) | CC0 |
| Dragões | Quaternius, LowPoly Animated Monsters, pintado em 4 cores | CC0 |
| Lobos e lobisomem | os que já havia | CC0 |

Animações dos humanoides: Universal Animation Library 1 e 2 (Quaternius, CC0).
Pra baixar outro pacote grátis do itch.io: o botão "Download" do site (não precisa de conta).

## Feitos no Blender (a partir de 12/12/2026)

Modelos novos, feitos por código em `tools/blender/criaturas/` (biblioteca `lib.py`: elipsoides, tubos e cones, esqueleto,
pesos por distância, cor nos vértices, clipes e exportação). Cada script gera o GLB animado em `assets/3d/inimigos/<nome>/`,
o `.blend` editável em `tools/blender/fontes/criaturas/` e as fotos de conferência em `screenshots/v2/blender/`.
Rodar: `"C:/Program Files/Blender Foundation/Blender 5.3/blender.exe" --background --python tools/blender/criaturas/javali.py`

> **Cuidado ao integrar modelo do Meshy (`integrar_modelo.py`):** nunca medir com `obj.bound_box` depois de `data.transform()` — o Blender não atualiza a caixa e o modelo vai parar no lugar errado (afundado no chão, pesos de pele trocados). A função `caixa()` já mede pelos vértices. Se um modelo novo aparecer afundado, rodar `chao.gd`-style (menor Y da malha deformada em cada clipe) antes de culpar a animação.
(e depois `godot --headless --import` pro jogo ver o GLB novo).

| Inimigo (bestiário V5) | Script | Clipes além dos básicos (Idle, Walk, Gallop, Death, reações) | Golpes no jogo |
| --- | --- | --- | --- |
| Javali de Ardósia (nv 9) — **corpo novo do Meshy** (`javali_meshy.glb`, texto → imagem → 3D, no esqueleto do `javali.py`) | `javali.py` | Aviso_Arado, Ataque_Tranco | Arado de Raiz (investida, fica tonto), Tranco de Presa (meia-lua) |
| Roedor de Raiz (nv 14) | `roedor.py` | Cavar, Saida_Tunel, Dentes, Arranque | Saída do Túnel (salto), Arranque dos Incisivos (investida curta) |
| Corvo de Campanário (nv 12) | `corvo.py` | Voo, Voo_Rapido, Pousado, Aviso/Rasante, Aviso/Ataque_Cortina | Rasante do Sino (investida), Cortina de Penas (cone que cega) |
| Cervo de Chifres Partidos (nv 23) | `cervo.py` | Aviso/Ataque_Foice, Aviso/Ataque_Coice | Foice de Galhada (varredura), Coice de Tronco (área; falta o cone traseiro) |
| Urso da Casca (nv 38) | `urso.py` | Aviso/Ataque_Patas, Aviso/Ataque_Abraco | Duas Patas na Casca (2 batidas), Abraço de Casca (prende) |

Pendentes na região 1: Lobo Grandão e Lobisomem (já existem, outro modelo),
Chefe da Matilha (o bestiário diz que o visual ainda não foi aprovado). Os conceitos novos estão marcados "ainda não aprovado" no
bestiário: são blockouts. As animações são procedurais (poses por código); as de verdade o José faz com o chat.

### Humanoides (peças no esqueleto do herói)

Os humanoides do jogo usam o esqueleto do herói e as animações dele (Universal Animation Library), então o Blender só faz **peças novas**
ligadas a esse esqueleto (`humanoide.py`: abre a roupa base `Male_Ranger` só pra conferir; `bandidos.py` cria e exporta). No jogo, a
espécie lista o GLB das peças em `pecas`, e a roupa base perde o que não vale (`sem`: capuz, ombreira). Cor vai nos vértices.

| Inimigo | Peças (GLB em `assets/3d/inimigos/bandidos/`) |
| --- | --- |
| Bandido Espadachim (nv 15) | máscara costurada, bandana, ombreira de metal só no esquerdo, bandoleira, cinto com fivela, bainha |
| Bandido Atirador (nv 20) | capuz pontudo carvão, lenço, aljava com flechas, braçadeiras |
| Bandido do Escudo (nv 30, **novo**) | elmo com nasal, escudo quadrado no antebraço, tabardo gasto |
| Capitão dos Bandidos (nv 48) | máscara lisa de ferro, capuz, manto assimétrico, ombreira de ferro, argola com chaves grandes |
| Lenhador Oco (nv 60) | `lenhador.py`: lascas de casca em volta do tronco com vão escuro e brasas, antebraços grossos de casca, raízes nos calcanhares, máscara de nó e galhos com musgo; machado separado em `assets/3d/armas/machado_oco.glb` (prop na mão, `arma: "machado"`) |

Rodar: `blender --background --python tools/blender/criaturas/bandidos.py` (um só: `... -- capitao`). Falta: Armadura Vazia,
Esqueleto dos Sinos, Cultista, Vigia de Vidro Fosco, Vigia do Sino Rachado e os elfos (mesmo caminho).

## Texturas do bestiário (a partir de 12/12/2026, noite)

O José mandou as 24 pranchas do bestiário (arte de pele, pelo, ferrugem, pano rasgado, pedra, escama) e pediu **a textura delas** nos monstros.
Referência em `docs/inimigos/bestiario-pranchas/`. Como funciona:

1. `tools/texturas/candidatas.py` acha, em cada prancha, recortes só de bicho (sem o fundo liso). `candidatas_pranchas.json` guarda as caixas.
2. `tools/texturas/bestiario.py` (tabela ZONAS) escolhe um recorte por zona, tira o fundo que sobrou, tira a luz pintada na prancha, deixa a textura
   **repetível** (256 px) e gera o relevo (`_n.png`). Saída em `assets/3d/texturas/bestiario/` (40 zonas + `texturas.json`).
3. A fábrica (`lib.py`) dá UV por projeção de caixa em metros (`ladrilho` da zona), um material por zona e tinta por zona (`c.tingir`). Cada
   script de monstro chama `c.mapear({prefixo_da_peça: zona}, padrao=zona)`; peça sem zona fica só com a cor dos vértices (olho, dente).
4. No jogo, `CorpoCriatura`/`CorpoHumano`/`Lobo3D` desligam a cor dos vértices nas superfícies com textura.

Já com textura do bestiário: Javali, Roedor, Corvo, Cervo, Urso, Lenhador Oco, os 4 bandidos, o **Lobo** novo (`lobo.py`, `lobo_bestiario.glb`,
em metros; o jogo usa este agora, bem maior que o antigo; os raros e o alfa trocam só a textura: Geada, Peçonha, Trovão, Alfa) e os 3 gigantes
(`ogros.py`: Ogro Esmagador, Arremessador e Brutamontes de Brasa, corpo inteiro no esqueleto do herói). Os 4 dragões e o Ignarok
(`dragoes.py`: esqueleto com asas, membrana de dupla face, chifres e espinhos próprios de cada prancha) também. **Clima de terror**: as texturas
são escurecidas, com mais contraste e sujeira nas frestas, e os olhos brilham (zona `luz:#cor` da fábrica = emissão no Godot).
Ainda com o modelo antigo (cor lisa): Sapo, Lobisomem, Espírito das Águas, Árvore Anciã, Salamandra, os 2 elfos e o Cultista das Chamas.

## Auras de abençoado e amaldiçoado (`scripts/nucleo/aura_rpg.gd`)

Inspirada nas "Auras" do ParticleFX Studio (particlefx.studio/effects). Quem recebe bênção ou maldição de uma divindade (`Divindades.aplicar` → `Lobo.coroar`)
ganha em volta do corpo, na cor da divindade: **abençoado** = raios de luz, halo girando na cabeça, luz e penas subindo, dois anéis nos pés;
**amaldiçoado** = fumaça escura subindo, brasas, anel rachado e sombra pulsando no chão. Feito por código (sem arquivo).
Se o José baixar uma folha de quadros do ParticleFX Studio e colocar em `assets/efeitos/auras/sagrada.png` ou `amaldicoada.png` (com um `.json`
`{"colunas": 8, "linhas": 8, "quadros": 64, "fps": 30}`), ela passa a valer no lugar dos raios/sombra. O site libera uso comercial (inclusive jogo na
Steam, sem crédito); baixar exige conta, e os efeitos novos (Aura Sagrada até 25/12) são só pra assinantes ($7,99/mês). Nada foi comprado.

## Caminho pra qualidade das pranchas: modelo gerado fora + integração (12/12 noite)

O José achou os modelos feitos por código "iguais" e quer cada monstro com o estilo da prancha dele. Formas simples feitas por código não chegam
lá, então: o modelo bonito é gerado fora (imagem-para-3D a partir da prancha) e entregue em `entregas/inimigos/`; `tools/blender/integrar_modelo.py`
encaixa o modelo no esqueleto de um monstro "doador", copia os pesos de pele e exporta o GLB animado. Testado com 3 tipos de doador (esqueleto
próprio, GLB antigo do sapo e corpo humano) usando um modelo de mentira. Passo a passo e tabela de doadores em `entregas/inimigos/LEIA-ME.md`.

### Primeiro modelo do Meshy no jogo: Sapo Gigante (12/12 noite)
Gerado pela API v2 do Meshy a partir do recorte da prancha 01 (`tools/meshy/gerar.py`, ~30 créditos, meshy-7.5 + textura PBR 2K, 30 mil faces),
integrado no esqueleto e nas animações do sapo antigo (`tools/blender/integrar_modelo.py`, texturas reduzidas a 1024 em JPEG: 14 MB -> 2,5 MB) e ligado
em `especies.gd` (`SAPO_BESTIARIO`). O GLB cru do Meshy fica só no PC (`entregas/inimigos/*.glb` está no `.gitignore`). A salamandra ainda usa o sapo antigo.
Aprendido: na v2 a leitura da tarefa é `GET /openapi/v2/tasks/{id}`; esqueleto doador com escala própria (em cm) precisa de `matrix_parent_inverse`.

## Os 24 das pranchas via Meshy (12/12 noite) — concluído, aguardando o José ver
Os 24 monstros das pranchas foram gerados no Meshy (API v2, ~690 créditos, textura PBR 2K, humanoides em T-pose) e integrados no jogo:
Sapo, Salamandra, Lobo, Lobo Alfa, Lobo da Geada, Lobo da Peçonha, Lobo do Trovão, Lobisomem, os 4 dragões + Ignarok, Espírito das Águas, Árvore Anciã,
3 bandidos (Espadachim, Atirador, Capitão), 2 elfos, Cultista, 2 ogros e o Brutamontes de Brasa. Cada GLB do jogo tem ~2,5 MB (texturas em 1024).
Onde mora cada um: lobos `assets/3d/lobo/lobo_*.glb`; dragões `.../dragoes/meshy_*.glb`; humanoides `.../bandidos|elfos|cultista|ogros|espirito_agua/`;
Lobisomem em `.../lobisomem/`; Árvore `.../arvore/arvore_meshy.glb`; Sapo `.../sapo/sapo_bestiario.glb`; Salamandra `.../salamandra/`.
O jogo usa cada um se o arquivo existir (senão cai no modelo feito por código): ver `especies.gd` (MESHY_HUMANOS, dragões, salamandra, árvore),
`lobo3d.gd` (variantes) e `modelo_lobisomem.gd`. Como refazer: `python tools/meshy/gerar.py <id>` (chave em MESHY_API_KEY, nunca em arquivo) e
`python tools/meshy/integrar_tudo.py <id> --refazer`. Os GLB crus ficam só no PC (`entregas/inimigos/*.glb`, fora do git): são o que custou crédito.
Sem prancha ainda: Bandido do Escudo, Lenhador Oco e os outros do bestiário V5 (49 no total) — próxima leva, depois do OK dele.
Tamanho: cada espécie tem `altura` no `especies.gd` (ogros grandes, lobos robustos, sapo médio/grande): ajustar vendo em jogo.

## Dragões: chefão, comum e filhote (12/12 noite)
Decisão do José: **o chefão de cada território é grande**; os modelos das pranchas (que ele não gostou como chefão) viram **filhotes** em volta do chefe;
e uns **dragões comuns** (o primeiro formato, feito por código no Blender) andam pelo território.
- **Chefão** (`chefe_dragao_*.glb`, `chefe_ignarok.glb`): estilo do dragão do gelo que o José fez no Meshy (texto -> imagem -> 3D, `tools/meshy/gerar_via_imagem.py`;
  o do gelo é o dele mesmo, reduzido de 3,1 milhões pra 40 mil faces). Tamanho 2,6x (Ignarok 3x), mais vida e golpes com alcance na mesma proporção.
  Nome: "... Ancestral" (Dragão do Fogo/Gelo/Raio/Veneno Ancestral).
- **Comum** (`dragao_<tipo>_comum`, Ignarok: `dragao_cinzento`): modelo de `dragoes.py`, tamanho de antes, ~40% da vida do chefão. 2 por território.
- **Filhote** (`filhote_<tipo>`): modelos das pranchas (`filhote_dragao_*.glb`), pequenos, 2 golpes leves, 3 em volta de cada chefe.
Onde: `povoador.gd` (bandos "gelo", "tempestade", "veneno", "dragao_do_fogo" novo, e "cratera" com Ignarok). As áreas desses bandos ficaram ~2,3x maiores.
**Territórios maiores:** só os bandos cresceram. O mapa em si (formato do terreno, montanhas da borda em `relevo.gd`, estradas, minimapa) não: os territórios dos
dragões ficam colados na borda (raio 622), então ampliar de verdade pede aumentar o mundo. Ver o aviso no relatório.
