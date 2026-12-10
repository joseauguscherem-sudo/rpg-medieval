---
name: rpg-animacoes
description: Como gerar e instalar animações 2D do RPG com o PixelLab - ids dos personagens, o que funcionou e o que falhou, pastas e custos. Use antes de gerar qualquer animação ou personagem.
---

# Animações

- Arqueiro: `08120893-05ce-4b3d-bf23-df0f4c5a8bab`. Lobo: `763608aa-b12e-49a0-829d-c49b6b8968eb`.
- Conta de teste: 40 gerações, **um trabalho por vez**. Confira `get_balance` antes.
- Quadros em `assets/2d/<personagem>/<andar|correr|parado|pular|atirar>/<direção>/frame_000.png`.
  Baixar: `tools/baixar_animacao.ps1 -Url ".../{i}.png?t=..." -Destino "assets\2d\..."`.
- Direção que falta usa o lado espelhado ou o vizinho (o jogo faz sozinho). O jogo também alinha os pés por animação.

## O que funcionou
- `pixminimax` (1 geração por direção), sempre com a `palette` do próprio personagem, senão a roupa clareia.
- Respiração: `template_animation_id="breathing-idle"`.
- Descrever o que o arco faz ("held low and steady, never raised") corrigiu o arco pulando na corrida.

## O que falhou
- Corrida por esqueleto (`running-8-frames`) no arqueiro: capa dura, arco sumindo, aljava trocando de lado.
- `create_character_state` custa 10 a 25 gerações; para retoque pequeno, edite os pixels com Python (PIL).
