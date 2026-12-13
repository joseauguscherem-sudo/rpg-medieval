# Atualização V2 (12/12/2026) — o jogo vai mudar muito

O José mandou uma pasta do Drive ("atualizações 12/12 blander") com o plano da grande atualização.
Tudo está aqui, copiado do que ele mandou. **A V2 vale sobre instruções antigas** (palavra dele e do plano).
Onde a V2 conflita com decisão antiga do `AGENTS.md`, o item está marcado "a confirmar": fazer a fatia, não decidir o número final sozinho.

## Arquivos
| Arquivo | O que é |
| --- | --- |
| `producao/` | O pacote RPG_Producao_V2 (plano consolidado, prompt mestre, direção de arte, catálogo, materiais PBR, animações, VFX, maestria, integração Godot, arena DEV, equipamentos). Os nomes dos arquivos têm a pasta de origem (`05_VFX__PLANO.md`). As pranchas PNG não foram copiadas. |
| `mapa-e-dungeons.md` | "Mapa, Dungeons e Plano para o Claude": 8 dungeons (D01 a D08), espaços de expansão E01–E04, prompt da primeira fatia. |
| `bestiario.json` | Bestiário Mestre V5 já em dados: 6 regiões, **49 inimigos**, 121 ataques nomeados (aviso, como esquivar), anatomia, prompts. É a fonte da "troca inteira das habilidades" dos inimigos. |
| `producao/02_Catalogo__catalogo.csv` | Catálogo: 4 famílias de arma (espada ESP, adaga ADG, arco ARC, cajado CAJ) × 39 vagas, por raridade: Inicial 1, Comum 3, Incomum 3, Raro 6, Muito raro 8, Épico 4, Lendário 5, Mítico 2, Amaldiçoado 3, Divino 3, Único 1 (= 156). Provavelmente é o "documento das classes de item" que ele falou. |

## O que muda (e o que está a confirmar)
- Raridades do catálogo: Inicial, Comum, Incomum, Raro, **Muito raro**, Épico, Lendário, Mítico, **Amaldiçoado, Divino, Único** (hoje o jogo tem Comum a Mítico + classe divina/amaldiçoada como bônus). *A confirmar como encaixar.*
- Nível máximo do personagem **150** e maestria por arma **80** (hoje 50 e 100). *A confirmar.*
- Sem subclasses fixas: árvore de maestria por arma, interligada, e ascensão por relíquias (hoje 2 subclasses por arma). *Fase posterior.*
- Inimigos: 49 fichas com nível local fixo, ataques com aviso legível (`bestiario.json`). Níveis de 5 a 150 por região.
- Inventário espacial, mochilas equipáveis, missões em pergaminho: fases posteriores (`producao/09_Referencias__RPG_Medieval_Direcao_2.md`).

## Como se trabalha (regras do plano)
- Blender 5.3.1 instalado (winget). Roda em linha de comando: `blender --background --python tools/blender/<gerador>.py`.
  Geradores em `tools/blender/` (`rpg_blender.py` é a biblioteca: seções, UV por região de atlas, texturas em numpy, material PBR, GLB, render de conferência com AgX e exposição −0,7).
  O `.blend` editável vai em `tools/blender/fontes/`; o GLB vai pra `assets/3d/armas/`.
- Não comprar nada. Não sobrescrever original. Efeito/arma: conferir **foto no jogo** antes de dizer que ficou bom.
- Um golpe por vez, comparar a cadência na câmera do jogo.

Diretriz de interface do José (prioritária): `docs/interface/diretriz-interface.md`. Regra de pastas: `docs/ORGANIZACAO.md`.

## Ordem e estado
| Passo | Estado |
| --- | --- |
| Pipeline Blender → GLB → Godot, arma piloto **ESP-001 Espada do Aprendiz** (aço, ferro, couro com textura real) | feito, na mão do personagem |
| Cores dos efeitos (material compartilhado pintava todas as cópias; corte estourava pra branco) | corrigido |
| Primeira fatia, **D01 Toca dos Lobos** por dentro (túnel, antecâmara, passagem soterrada, câmara funda reservada), entrada pela toca do mundo, Lobisomem nível 25 só à noite | feito, testado (`d01_toca.gd`, `masmorras.gd`, `transicao.gd`) |
| Primeira fatia, **Lobo Grandão** (nível 5: aviso 0,7 s, salto de ~5 m, recuperação 0,9 s) | feito e medido em teste (aviso 0,68 s, salto 5,0 m, aberto 0,9 s) |
| ESP-001, ADG-001 e CAJ-001 (espada, adagas e cajado do aprendiz) feitos no Blender, com textura | feito, na mão do personagem |
| Arena DEV (cena isolada, invocar qualquer inimigo nv 1–150, arma, vida infinita, cooldown zero, congelar IA, velocidade, hora, FPS, dano e DPS) | feito, testado (`ARENA.bat`) |
| Círculo rúnico de aviso (Decal, estilo Retro Runic) nos golpes grandes dos monstros | feito (`circulo_runico.gd`), falta conferir em foto no ataque de um monstro e nos chefes |
| **Arcos** ARC-002 Carvalho (arco longo, o que está no jogo) e ARC-003 Caçador (recurvo, pronto em `assets/3d/armas/arco_cacador.glb`, ainda sem loja/drop) feitos no Blender, com corda dinâmica; câmera de mira de lado (gira ~45° e a mira na tela vai onde a flecha cai) | feito, testado |
| **Tab novo** (diretriz de interface): tema, personagem central, tooltips universais, inventário com filtros e ordenação | feito em parte, ver `docs/interface/diretriz-interface.md` (falta a árvore de maestria) |
| **Os 24 monstros das pranchas via Meshy** (gerados a partir das pranchas, integrados nos esqueletos e animações existentes, no jogo) | feito 12/12 noite, aguardando o José ver; próxima leva: os outros 25 do bestiário V5 e NPCs |
| **Monstros novos no Blender** (fábrica de criaturas em `tools/blender/criaturas/`): região 1 com Javali, Roedor, Corvo, Cervo e Urso no jogo, com os 2 golpes do bestiário cada | feito (ver `docs/inimigos/modelos-de-inimigos.md`); bandidos (4 variantes) e Lenhador Oco (peças no esqueleto do herói) também feitos; texturas das pranchas do bestiário aplicadas (40 zonas em `assets/3d/texturas/bestiario/`), lobo novo maior, gigantes (Ogros e Brutamontes) refeitos; dragões e Ignarok refeitos; Javali de Ardósia trocado por um novo do Meshy; auras de abençoado/amaldiçoado (`aura_rpg.gd`); faltam Sapo, Lobisomem, Espírito, Árvore, Salamandra, elfos, Cultista e as regiões novas 2 a 6 |
| Troca das habilidades dos inimigos pelas 121 do bestiário, com aviso no chão | a fazer, por região |
| Troca das habilidades das armas, efeitos grandes (círculos rúnicos, pilares) | a fazer |
| Catálogo de 156 armas (geradores modulares) | depois dos pilotos |
