# Agente 4a: espada — 10/12/2026

**Por que parece repetido:** os 8 golpes usam só 2 gestos (6 deles são o mesmo trecho do `Sword_Attack`).
Estágios pelo nível da arma: I no desbloqueio (E 1, Q 3, F 5, R 8), II 25, III 50, IV 75.

| Tecla | Habilidade | Estágios |
|---|---|---|
| Clique | Mestre de armas: talho, revés, estocada | 3 golpes · 4º em salto · meia-lua que voa 7 m · eco espectral |
| Q | Redemoinho (agacha, lâmina deitada, corpo gira) | 1 volta · segurar andando · puxa e arremessa · espadas fantasmas |
| E | Quebra-chão (salta, ergue no ar, crava na queda) | salto curto · salto de 6 m que atordoa · rachaduras em brasa · cratera em chamas |
| F | Aparar (bloqueio e coronhada) | reduz 75% · tempo certo zera e responde · cúpula protege aliados · devolve o dano em anel |
| R | Julgamento (ergue a espada e crava) | fenda · três fendas · espada de luz do céu · 8 s de fúria |
| Shift | Investida em lança | curta · atravessa cortando · segunda em rolamento · três em triângulo |

**Código novo:** `golpes.gd` aceitar vários clipes por golpe; pose por golpe nos ossos e curva do corpo;
trocar `evolucao()` por estágios 1–4; meia-lua, fantasmas e queimadura.
**Pacote 2 grátis (CC0):** combos de espada (maior ganho no clique), avanço, gancho, guarda com escudo.
**Ordem:** vários clipes e poses → clique e E → pacote 2 e o resto. Clipes não conferidos em vídeo.
