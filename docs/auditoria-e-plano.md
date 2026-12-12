# Auditoria "se estivesse na Steam" e plano (12/12/2026)

Pedido do José: olhar o jogo inteiro como um jogador novo e dizer sem enfeite o que faria ele largar,
depois consertar. Isto é o resultado e o que sobra por fazer. **Marque aqui o que ficar pronto.**

## Veredito honesto
Hoje o jogo tem boas peças (mundo bonito e grande, 8 subclasses, ~24 tipos de inimigo, missões, testes),
mas os 10 primeiros minutos são fracos. Quem baixa um jogo na Steam decide nesses minutos.

## O que faria o jogador largar (do pior pro menos pior)
1. **Começo vazio de ação.** Personagem novo só tem o ataque básico e o dash. Q, F e R só abrem depois de
   gastar pontos na aba Maestria (Tab): 1 ponto por nível da arma, e as habilidades são o 2º, 4º e 5º passo
   (nível 3, 5 e 6). Quem não abre o Tab fica apertando um botão só.
   O José pediu no mínimo 8 habilidades; cada arma tem 5 botões (Q E F R Shift).
2. **Pouca gente no mundo.** Eram ~55 inimigos fixos num mapa de 1,2 km². Entre os bandos, nada.
   → feito em 12/12: `scripts/inimigos/ecologia.gd` (grupos soltos em volta do jogador, mais fortes
   quanto mais longe da vila, somem e voltam).
3. **Inimigos parecem iguais.** 18 espécies + lobos, mas vários usam o mesmo corpo pintado de outra cor
   (4 dragões, sapos, humanos). Todos seguem a mesma IA por papel (ágil, tanque, à distância, chefe).
   O que muda é vida e dano. Falta: comportamento próprio por espécie (fugir ferido, chamar reforço,
   emboscada, bando que cerca, curandeiro, escudo) e modelos de verdade diferentes.
4. **Morrer é caro e feio.** Era a câmera colada no corpo e corte seco. → feito: câmera sobe, mostra o
   corpo, tela escurece e volta devagar (12/12). Falta suavizar a dificuldade do começo.
5. **Andar demais.** O mapa é grande de propósito (pedido dele), mas não há montaria nem atalho.
6. **Sem objetivo de longo prazo.** Falta: baús e lugares pra revirar, acessórios com habilidade,
   montarias, um canto pra chamar de seu (os 3 terrenos existem mas não dá pra comprar nem construir).
7. **Animações.** O herói usa a Universal Animation Library 1 (Quaternius). Habilidades têm pose por código
   e efeito, mas pouca animação própria. A UAL 2 **já está no projeto** (`heroi/animacoes2.glb`, 43 animações); sobram sem uso
   `Chest_Open`, `Consume` (beber poção), `Interact`, `PickUp_Table`, `Melee_Hook`, `Shield_Dash`, `Hit_Knockback`, `Idle_Shield`, `Slide`, `Sword_Regular_A/B/C`, `Sword_Heavy_Combo`.
8. **Textura.** Mundo novo tem textura (kit de construção, natureza). Roupa do herói e dos NPCs ainda é lisa.
9. **Texto em português de Portugal** ("derrotaste", "caíste", "queres"). → corrigido nas frases do jogador,
   do armeiro e da missão do lobisomem. Ainda há falas de NPC pra revisar.

## Pedidos novos dele (12/12) e como entram
| Pedido | Plano | Estado |
| --- | --- | --- |
| Mundo vivo, spawn de monstros | `Ecologia` | feito, testado |
| Morte sem ver o personagem torto | câmera de morte + fade | feito |
| Ver embaixo do chão | rede de segurança no jogador (volta pra cima do relevo) | feito |
| Habilidade única nos acessórios | refeito a pedido dele: sem tecla, vale ao vestir. 12 dons (`itens/dons.gd`): dash infinito, fôlego infinito, salto duplo, segunda chance, regeneração, sede de sangue, fortuna, pele de pedra, passo de vento, sombra, olho certeiro, olhos do caçador. Peça pode vir abençoada ou amaldiçoada por uma divindade | feito, testado |
| Mostrar os dons | Tab mostra dom e bênção/maldição abaixo de cada peça; HUD lista os dons ativos; aviso ao pegar | feito |
| Montarias | cavalo (350) e zebra (900) no estábulo de Oakhaven (Dalen); G monta e desce; sem fôlego, sem arma (`jogador/montaria.gd`, `mundo/bicho.gd`) | feito, testado |
| Baús e "vasculhar" | segurar E: quadradinhos enchem e revelam item por item (`itens/baus.gd`, 32 baús no mapa) | feito, testado |
| Licenças | Arrombador (120), Explorador (260), Mestre (900), vendidas pela Iara, escrivã da Guilda em Oakhaven | feito, testado |
| Cidade própria (sem virar jogo de gerenciamento) | 3 terrenos à venda pela Iara; casa, fogueira de descanso (cura e é onde tu volta), arca, horta, +12 de mochila (`mundo/terrenos.gd`, `regioes/lote.gd`) | feito, testado |
| Animações | UAL 2 já baixada: ligar as sem uso (vasculhar baú, beber poção, golpes de espada) | a fazer |
| Textura de itens e armas | ver `docs/texturas-itens.md` (1º passo feito: textura por código em todos os modelos) | em andamento |
| Textura da roupa do herói e dos NPCs | pacote Quaternius tem textura; as peças feitas por código ainda são lisas | a fazer |
| Arco visto de lado | na mira a câmera vai por cima do ombro direito (2,5 m, FOV 56) e mostra o personagem puxando o arco; a flecha sai do arco e vai pro centro da mira (`jogador.gd`: `DIST_CAMERA_MIRA`, `OMBRO_MIRA`, `FOV_MIRA`) | feito, falta ele sentir jogando |
| Efeitos de ataque e magia | pacotes grátis CC0 do Binbun3D (`assets/BinbunVFX*`, `scripts/nucleo/vfx.gd`): faísca em todo acerto, bola de fogo com luz e explosão, tiros de magia do cajado, raios da tempestade | mago feito; espada, adaga e arco por fazer |
| Raridades e poderes | 6 raridades (entra o Mítico); poder só de Épico pra cima; classe divina e amaldiçoada aumentam alcance e tamanho dos ataques. Ver `docs/raridades-e-poderes.md` | feito, testado |
| Onde conseguir assets | pesquisa de sites grátis e pagos baratos em `docs/onde-conseguir-assets.md` | feito, falta ele escolher se compra algo |
| Faxina e desempenho (12/12) | tirado o que não existe mais no jogo (assets de 952 para ~500 arquivos, sprites 2D, referências, docs velhos, ferramentas antigas); texturas comprimidas na placa de vídeo; checagem automática (`tools/auditar_projeto.py`, roda no `TESTAR.bat`) | feito, testado |
| Inimigos com IA e habilidades diferentes | 7 jeitos de lutar por espécie (enfurece, chama reforço, foge, regenera, cura aliados, explode, esporos) + tamanho diferente em cada indivíduo (`inimigos/tracos.gd`). Falta: modelos novos e espécies novas | em andamento |

## Ordem sugerida
1. Começo do jogo: abrir Q/F/R mais cedo (nível 2, 4, 6), tutorial curto, lobos do começo mais mansos.
2. Baús + vasculhar + licenças (dá motivo pra explorar o mapa novo).
3. Acessórios com habilidade (passa de 8).
4. Montaria e estábulo (feito).
5. Terreno próprio (feito).
6. IA por espécie (feito, 1ª passada) e inimigos/modelos novos.
7. Animações sem uso e texturas (itens e armas: feito o 1º passo).

## Motor: Godot ou Unity
Ver `docs/motor-godot-ou-unity.md`. Resumo: ficar no Godot.

## Higiene do projeto (não deixar lixo acumular)
- `python tools/auditar_projeto.py` — resumo do que ninguém usa mais (assets, scripts, funções mortas, duplicados). `--tudo` lista cada item. `--verificar` falha se achar referência quebrada, `.import` órfão, `class_name` repetido ou skills fora de sincronia (roda sozinho no `TESTAR.bat` e no teste `_testa_organizacao`).
- `python tools/auditar_projeto.py --sincronizar` — copia `.agents/skills` para `.claude/skills`.
- `python tools/otimizar_texturas.py` — texturas novas entram comprimidas (VRAM) e com mipmap; rodar depois de colocar PNG em `assets/` e reimportar (`--import`).
- `--medir` no jogo imprime `RECURSOS` (tempo de abertura, nós, memória, textura, vídeo) para comparar antes/depois de qualquer mudança pesada.
- Pastas `screenshots/`, `tools/` e `docs/` têm `.gdignore` (o Godot não importa nada delas). `screenshots/` não vai pro Git.
- Regra: apagou uma ideia do jogo, apaga junto o código, o asset e o texto dela (o Git guarda o histórico).
