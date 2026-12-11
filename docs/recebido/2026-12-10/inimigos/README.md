# Inimigos RPG (Organizado por Regiao, Inimigo, Variacoes e Divindades)

Pasta modular para o projeto **RPG Medieval** (Godot 4.7.2 / GDScript, meta 60 FPS).
Cada inimigo e cada variacao tem sua propria pasta e script detalhado, separados por regiao de spawn para que nenhum inimigo nasca fora do seu bioma (ex.: lobo nao nasce no terreno dos dragoes).

## Estrutura
- `_nucleo_ia_e_spawns/`:
  - `inimigo_ia_base.gd`: movimentacao inteligente (flanqueio, distancia por papel, giro suave, cooldowns e escolha tatica de habilidades).
  - `gerenciador_spawn_regional.gd`: trava os inimigos permitidos por regiao/bioma.
- `_bencaos_e_maldicoes_divinas/`:
  - Sistema de **Bencao Divina** e **Maldicao Divina** (6 divindades inspiradas em D&D / mitologias, sem misturar religioes reais), com auras visuais distintas e aumento de inteligencia tatica na divindade da sabedoria/estrategia.
- `01_floresta_central_lobos/lobos/`:
  - `01_lobo_comum/`: bote rapido, rasgo agil e recuo lateral.
  - `02_lobo_alfa/`: uivo comandante, mordida dilacerante com sangramento e investida coordenada de matilha.
  - `03_lobisomem/`: forma bipede/brutal com combo de garras freneticas, salto predatorio e rugido aterrorizante.
- `02_lago_e_pantano_leste/`: `sapo_gigante`, `espirito_de_agua`, `arvore_ancia`.
- `03_acampamento_bandidos/bandidos/`: `01_bandido_espadachim`, `02_bandido_arqueiro`, `03_lider_bandido`.
- `04_elfos_negros_nordeste/`: `elfo_negro_assassino`, `elfo_negro_arcanista`.
- `05_terras_dos_ogros/`: `ogro_esmagador`, `ogro_arremessador`.
- `06_caverna_ruinas_dragoes/`: `dragao_fogo`, `dragao_gelo`, `dragao_raio`, `dragao_veneno`.
