---
name: godot-testar
description: Como testar o RPG sem jogar - checar erros, rodar os testes automáticos e tirar capturas de tela. Use depois de qualquer mudança no código ou nos assets do jogo.
---

# Testar o jogo

Exe: `tools/godot-4.7.2/Godot_v4.7.2-stable_win64_console.exe` (chame de `$G`).

1. **Importar** depois de criar script, `class_name`, textura ou sprite novo:
   `$G --headless --import --path .`
2. **Testes** (todos têm de dar OK; o código de saída é o número de falhas):
   `$G --headless --fixed-fps 60 --path . --script res://tests/teste_jogo.gd`
   Sem `--fixed-fps 60` os testes rodam em tempo real e demoram.
3. **Captura de tela** (abre uma janela por alguns segundos):
   `$G --path . --resolution 1280x720 --windowed -- --captura=screenshots/x.png`
   Opções: a lista completa está no topo de `scripts/main.gd` (`--pos`, `--angulo`, `--camera`, `--quadros`, `--medir`, `--arma`, `--povo`, `--monstro`...).
   Norte é -Z; yaw em graus, pitch em radianos. `--medir` imprime fps, nós, memória e tempo de script. Sempre **olhe** a imagem antes de avisar que está pronto.
4. **Abrir pro José jogar**: `Start-Process` no `.exe` sem console. Feche só a janela que você abriu (pelo id).
5. **Higiene**: `python tools/auditar_projeto.py` (o que sobrou sem uso) e `--verificar` (referência quebrada, órfão).

## Armadilhas já encontradas
- Cena de teste sem colisão no chão: o personagem cai e a câmera vai parar embaixo do mapa.
- `_ready` de nós adicionados dentro de `_initialize` de um SceneTree ainda não rodou.
- No teste, zere `_combate`, `vigor` e `exausto` entre casos.
