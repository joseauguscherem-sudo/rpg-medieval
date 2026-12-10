# Agente 7: otimização — 10/12/2026 (leitura de código; medir antes e depois)

1. **Folhagem:** árvore completa até ~55 m e versão simples opaca além; fora das bordas só a simples, sem sombra.
2. **Minimapa:** redesenha até 2100 árvores 20x por segundo; desenhar só as próximas.
3. **Engasgo em golpes:** `efeitos.gd` cria material novo a cada efeito; guardar em `static` e pré-aquecer na carga.
4. **Ritmo:** ligar interpolação de física (câmera e sombra com cuidado).
5. **Sombras:** distância 55 → 40; filtro suave 1.
6. **Abertura:** texturas geradas em GDScript no `_ready`; tela de carregamento ou salvar em `user://`.
Não priorizar: capim, física/animação, mais oclusores. Opção: escala 3D 0,77 com FSR em tela cheia.
