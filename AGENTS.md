# RPG medieval co-op — instruções para qualquer assistente de código

Jogo do José para jogar com amigos (até 4). **Godot 4.7.2** (GDScript), mundo 3D, personagens em
pixel art 2D, câmera atrás do ombro. Pasta na Área de Trabalho (`C:\Users\José\Desktop\rpg`; o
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
- `scripts/jogador.gd` movimento, câmera, arco, E, vida, XP. `scripts/lobo.gd` inimigos e habilidades.
- `scripts/arco_na_mao.gd` mãos e arco da mira. `scripts/flecha.gd`. `scripts/efeitos.gd`, `scripts/som.gd`.
- `scripts/cidade.gd`, `scripts/floresta.gd` (mundo). `scripts/hud.gd`, `mapa.gd`, `bussola.gd`. `scripts/main.gd` (lobos e posições).
- `data/classes/arqueiro.tres` atributos e dash. `assets/` desenhos, texturas, sons. `tools/` geradores.
- `docs/lista-melhorias.md` o que falta. `docs/superpowers/` desenho, balanceamento e planos.

## Regras do código
- O que o jogador quer (`_ler_intencao`) fica separado do que acontece (`_aplicar`), pro multiplayer.
- Classe/arma é dado, não código fixo.
- Tudo sólido precisa de colisão. Camadas: 1 mundo, 2 vegetação, 4 inimigos, 8 jogador, 16 área de acerto.
- Meta: 60 quadros travados. O PC tem histórico de travamentos.
- Nunca grave chave de API em arquivo do projeto.

## Direção do jogo (decidida pelo José em 2026-12-10)
- Todos começam **com roupa básica, sem classe**. A arma escolhida abre uma **árvore de habilidades**:
  espada → cavaleiro, cavaleiro pesado, duas espadas; arco → arqueiro, arqueiro druida, besta, arco longo.
- O arqueiro de folhas atual segue no jogo por enquanto e pode virar **skin** no futuro.
- Ordem: personagens → mapa → inimigos → skills → história → NPCs e itens.
- Referências: Blox Fruits (sem frutos) e sorte de RPG de mesa.

## Números atuais
- Controles: WASD; Shift dash (segurando corre); Espaço pula; clique atira; botão direito mira (rodinha = zoom);
  E segurado = flecha carregada (1,2 s; recarga 4,5 s; máximo 3× dano e atravessa); M mapa.
- XP pro próximo nível: `40 + 35·(n−1) + 5·(n−1)²`. XP do lobo: `(8 + 6·nível) × 0,85–1,2` (alfa ×1,5),
  ajustado em ±10% por nível de diferença (entre 25% e 150%).
- Lobo: vida `15 + 6·nível` (alfa ×1,5), dano `3 + 1,4·nível`. Arranhão a partir do nível 4, salto do 8, uivo no alfa.
- Jogador: vida +15% e dano +10% por nível.

## Desenhos (PixelLab)
Arqueiro `08120893-05ce-4b3d-bf23-df0f4c5a8bab`, lobo `763608aa-b12e-49a0-829d-c49b6b8968eb`.
Detalhes em `.claude/skills/rpg-animacoes/SKILL.md`.
