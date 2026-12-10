# Agente 4c: arco (patrulheiro-druida: prender, semear, colher) — 10/12/2026

**Base primeiro:** tabela de gestos (puxada, duração, elevação, inclinação) e `PoseArco` com `elevacao`/`deitar`,
pra cada tecla ter silhueta própria (hoje o arco só aponta na horizontal).

| Tecla | Habilidade | Evoluções (nível da arma) |
|---|---|---|
| Clique | Compasso do Caçador: em pé, deitado, ancorado no rosto | 10 flechas que se cruzam · 25 tempo certo +25% · 50 salta em 2 · 80 falcão de folhas |
| E | Flecha carregada (como está) | 15 soltura perfeita · 35 caminho brota raízes · 65 chifres arrastam · 95 flecha fantasma |
| Q | Laço de Cipó (rasante, arco deitado) | 18 puxa os lobos · 45 armadilha · 75 árvore-gaiola |
| F | Esporos (vagem em parábola) | 22 cogumelos que detonam · 55 contágio · 85 florada |
| R | Chuva (ajoelha, 3 ondas) | 30 área segue a mira · 60 flechas viram raízes · 100 gavião ancestral |
| Shift | Rolamento e pulo duplo (como está) | 12 tiro ao levantar · 40 pairar atirando · 70 gancho até a flecha |

**Fluidez:** em F e R, apertar de novo lança (hoje cancela); Q, E e Shift não zeram o combo.
**Achados no código:** o Q evolui pelo nível do personagem e não da arma (`jogador.gd`, `flecha.enredar = nivel`);
o aviso "golpes maiores" aparece pro arco, que não usa; `Engine.time_scale` em `flecha.gd` afeta o jogo todo
(trocar antes do co-op); a curva de XP deixa o nível 100 quase impossível (~2 mil lobos fortes).
