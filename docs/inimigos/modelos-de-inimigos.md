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
(e depois `godot --headless --import` pro jogo ver o GLB novo).

| Inimigo (bestiário V5) | Script | Clipes além dos básicos (Idle, Walk, Gallop, Death, reações) | Golpes no jogo |
| --- | --- | --- | --- |
| Javali de Ardósia (nv 9) | `javali.py` | Aviso_Arado, Ataque_Tranco | Arado de Raiz (investida, fica tonto), Tranco de Presa (meia-lua) |
| Roedor de Raiz (nv 14) | `roedor.py` | Cavar, Saida_Tunel, Dentes, Arranque | Saída do Túnel (salto), Arranque dos Incisivos (investida curta) |
| Corvo de Campanário (nv 12) | `corvo.py` | Voo, Voo_Rapido, Pousado, Aviso/Rasante, Aviso/Ataque_Cortina | Rasante do Sino (investida), Cortina de Penas (cone que cega) |
| Cervo de Chifres Partidos (nv 23) | `cervo.py` | Aviso/Ataque_Foice, Aviso/Ataque_Coice | Foice de Galhada (varredura), Coice de Tronco (área; falta o cone traseiro) |
| Urso da Casca (nv 38) | `urso.py` | Aviso/Ataque_Patas, Aviso/Ataque_Abraco | Duas Patas na Casca (2 batidas), Abraço de Casca (prende) |

Pendentes na região 1: Lenhador Oco (humanoide, precisa de esqueleto humano), Lobo Grandão e Lobisomem (já existem, outro modelo),
Chefe da Matilha (o bestiário diz que o visual ainda não foi aprovado). Os conceitos novos estão marcados "ainda não aprovado" no
bestiário: são blockouts. As animações são procedurais (poses por código); as de verdade o José faz com o chat.
