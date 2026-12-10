---
name: godot-desempenho
description: Como manter o RPG leve - o que já é feito para não desenhar o que não se vê e como medir. Use ao adicionar cenário, muitos objetos, partículas ou inimigos.
---

# Jogo leve

Meta: 60 quadros por segundo travados (`run/max_fps=60`). O PC do José tem histórico de travamentos: não passe disso.

- A Godot já não desenha o que está fora da câmera.
- Casas têm `OccluderInstance3D` (o que está atrás delas não é desenhado).
- Muitas cópias iguais: `MundoBase.copias()` (MultiMesh em pedaços de 24 m, com distância máxima).
- Peças pequenas: `visibility_range_end` (parâmetro `longe` de `malha()`), sombra desligada.
- Névoa esconde o horizonte; sombras só até 55 m.
- Lobos a mais de 80 m não processam.
- Folhagem some perto da câmera com faixa **estreita** (faixa larga deixa pontinhos soltos na tela).

## Medir
Captura com `--medir --quadros=360` (os primeiros segundos são mais lentos e enganam), ou F3 dentro do jogo.
