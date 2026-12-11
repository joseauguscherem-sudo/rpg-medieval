# DIARIO DE ATUALIZACOES DO PROJETO — PARA O CLAUDE INTEGRAR

Ola Claude! Este pacote (`.zip`) reune **todas as atualizacoes e modulos** planejados pelo Jose nesta sessao para o **RPG Medieval (Godot 4.7.2, GDScript, 3D, meta 60 FPS)**.

## Instrucao principal do Jose
> "Adicione tudo que esta nesse .zip, todos, e faca todos eles serem compativeis com aquela versao que a gente estava fazendo anteriormente."

## Regras do projeto (ja existentes no `AGENTS.md`)
- **Engine:** Godot 4.7.2 (GDScript), mundo 3D, camera atras do ombro, co-op ate 4 jogadores.
- **Desempenho:** Meta **60 FPS travados** (PC com historico de travamentos). Manter texturas em **1K**, usar `MultiMeshInstance3D` para repeticoes e ativar detalhes por distancia.
- **Camadas de colisao:** `1` = mundo, `2` = vegetacao, `4` = inimigos, `8` = jogador, `16` = area de acerto.
- **Validacao obrigatoria apos integrar:** rodar `--headless --import --path .`, depois `TESTAR.bat` (`0 falha(s)`) e gerar captura de tela para o Jose ver.

---

## O que esta dentro deste `.zip` (3 grandes frentes)

### 1. `Construcoes RPG/` — Mapas, 3 Cidades, Florestas Diferentes e Regioes D&D (SEM inimigos aqui)
- **`_mapa_geral/mundo_mapa_controller.gd`**: controla ativacao por distancia (`160m`) para manter 60 FPS e registra todas as regioes do mundo.
- **`_mapa_geral/mapa_m_overlay.gd`**: substitui/atualiza o mapa da tecla **`M`** com estradas, cidades, florestas e marcos.
- **`_otimizacao_60fps/otimizador_mapa.gd`**: utilitario de `MultiMeshInstance3D` e colisao leve.
- **`_texturas_e_assets_guia/guia_texturas_e_construcoes.md`**: guia de texturas PBR 1K (Poly Haven / ambientCG / Quaternius / Meshy).
- **`cidades/`** (3 cidades em ingles com arquiteturas completamente diferentes):
  1. `01_oakhaven_vila_viking/` (Cidade inicial — estilo Viking: longhouse, salao de hidromel, forja, doca e barcos, palicada e portao).
  2. `02_ironford_fortaleza_castelo/` (Fortaleza/Castelo de pedra: muralhas e ameias, torre de menagem, quartel e armaria, pateo e ponte levadica).
  3. `03_mistwatch_cidade_das_aguas_e_arcanos/` (Cidade sobre as aguas/nevoa: casas sobre palafitas, torres e pontes, doca arcana e farois, santuario da nevoa).
- **`florestas/`** (5 florestas distintas por direcao/bioma):
  1. `01_floresta_sul_oakhaven_bosque_claro/` (carvalhos claros e trilhas).
  2. `02_floresta_central_lobos_e_toca/` (arvores retorcidas, clareira e **caverna/toca dos lobos**).
  3. `03_floresta_norte_mata_funda_pinheiros_altos/` (pinheiros altos e nevoa fria).
  4. `04_floresta_leste_beira_do_lago_e_pantano/` (separa o **Lago Cristalino** do **Pantano Sombrio** com passarelas).
  5. `05_floresta_nordeste_elfos_negros_underdark/` (estilo Underdark: cogumelos gigantes, arcos de pedra escura, templo drow e cristais).
- **`regioes/`**:
  1. `01_acampamento_bandidos/` (constroi o acampamento onde antes so havia pinos vazios: tendas, fogueiras, torre de vigia, palicada quebrada, carrocas e barricadas).
  2. `02_terras_dos_ogros/` (vizinha aos elfos negros: cabanas brutas de tronco, totens de ossos/rochas, arena e fossos).
  3. `03_montanhas_e_anoes/` (elevacao escalavel a pe com trilhas, construcoes no alto e assentamento amigavel dos **anoes** com forja e portoes na rocha).
  4. `04_caverna_e_ruinas_dos_dragoes/` (mega caverna abobadada com cidade antiga destruida e nichos elementais de fogo, gelo, raio e veneno).
  5. `05_terrenos_compraveis_base_futuro/` (3 lotes planos do tamanho de uma cidade, longe de monstros, prontos para o futuro sistema de compra/governo no nivel 40+).

### 2. `inimigos/` — IA Corrigida, Spawns por Regiao, Variacoes de Lobos e 6 Divindades
- **`_nucleo_ia_e_spawns/inimigo_ia_base.gd`**: corrige movimentacao em linha reta; usa flanqueio lateral, distancia por papel (`CORPO_AGIL`, `TANQUE_PESADO`, `DISTANCIA_MAGICO`, `CHEFE_ELITE`), giro suave, telegrafia antes do impacto e escolha tatica de habilidades.
  - *Nota de integracao:* garantir que o no do jogador esteja no grupo `"jogadores"` para deteccao no co-op, e conectar `_ao_disparar_habilidade` as animacoes/hitboxes existentes.
- **`_nucleo_ia_e_spawns/gerenciador_spawn_regional.gd`**: trava quais inimigos podem nascer em cada regiao (ex.: lobo nunca nasce nos dragoes; cidades, anoes e terrenos compraveis tem spawn vazio).
- **`_bencaos_e_maldicoes_divinas/sistema_bencao_divina.gd`**: sistema de **Abencoado** ou **Amaldicoado** por 6 divindades proprias estilo D&D (`Korgar` forca, `Vaelith` critico, `Zephyra` velocidade/cooldown, `Mystral` poder magico exclusivo de inimigos magicos, `Solon` inteligencia tatica da IA, `Aetherion` hibrido), cada uma com aura visual leve no chao.
- **Pastas individuais por inimigo e variacao:**
  - `01_floresta_central_lobos/lobos/`: `01_lobo_comum`, `02_lobo_alfa`, `03_lobisomem` (cada um com kit proprio).
  - `02_lago_e_pantano_leste/`: `sapo_gigante`, `espirito_de_agua`, `arvore_ancia` (kits novos no lugar dos genericos).
  - `03_acampamento_bandidos/bandidos/`: `01_bandido_espadachim`, `02_bandido_arqueiro`, `03_lider_bandido`.
  - `04_elfos_negros_nordeste/`: `elfo_negro_assassino`, `elfo_negro_arcanista`.
  - `05_terras_dos_ogros/`: `ogro_esmagador`, `ogro_arremessador`.
  - `06_caverna_ruinas_dragoes/`: `dragao_fogo`, `dragao_gelo`, `dragao_raio`, `dragao_veneno`.

### 3. `sistemas_rpg/` — Historico de Abates/Mortes, NPCs (Forja e Pocoes) e Catalogo de Armas/Subclasses
- **`01_historico_combate_e_morte/historico_combate_hud.gd`**: HUD superior que registra quem o jogador matou e por quem morreu (incluindo alerta `[POSSIVEL BUG: INIMIGO INVISIVEL/SEM VISAO]` caso morra para inimigo invisivel). Conectar ao evento de morte do jogador (`jogador.gd`) e morte de inimigo.
- **`02_npcs_forja_e_pocoes/sistema_forja_e_pocoes.gd`**: logica base para NPC Ferreiro (forja/upgrade de equipamento) e NPC Alquimista (pocoes de vida, foco/mana, resistencia e velocidade).
- **`03_armas_e_subclasses_dnd/catalogo_armas_subclasses.gd`**: estrutura de 6 subclasses distintas por arma atual (`espada`, `faca`, `arco`, `cajado`) + expansoes futuras (`cacador_armas_de_fogo` com mosquete/doze/granada, `clerigo`, `espiralista`, `ninja`).

---

## Ordem sugerida para o Claude integrar sem quebrar nada
1. **Passo 1 (HUD + Compatibilidade):** Integrar `historico_combate_hud.gd` no `hud.gd` e conectar sinais de abate/morte para ja rastrear qualquer inimigo invisivel.
2. **Passo 2 (Mapa e Construcoes):** Encaixar `Construcoes RPG/` com `main.gd`, `cidade.gd`, `floresta.gd` e `mapa.gd` (tecla `M`), mantendo a vila atual mapeada para `Oakhaven` e expandindo as regioes.
3. **Passo 3 (Inimigos e Divindades):** Migrar `lobo.gd` e os monstros do lago/pantano para herdar de `InimigoIABase` + `SistemaBencaoDivina`, respeitando `GerenciadorSpawnRegional`.
4. **Passo 4 (NPCs e Subclasses):** Conectar `SistemaForjaEPocoes` aos NPCs das cidades e usar `CatalogoArmasESubclasses` como referencia para a arvore de armas/habilidades.
5. **Passo 5 (Validacao):** Rodar `TESTAR.bat` e tirar capturas de tela de cada regiao para o Jose revisar.
