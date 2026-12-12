# Mapa novo (pedido do José, 11/12/2026)

## O que ele pediu
- Mundo **arredondado**, maior; nada de regiões quadradas nem paredões retos.
- A vila (onde nasce) **no meio**; quanto mais longe, mais difícil. Cidades perto do meio em várias
  direções, uma ou outra mais pro canto, nunca encostada na borda.
- Floresta maior. **Relevo**: morros, montanhas, coisas altas.
- Mapa do M **só com o nome dos lugares**.
- Um **dragão de fogo grandão** com inimigos de fogo; os dragões elementais **espalhados**.
- **Todas as construções refeitas**; mundo inteiro remodelado, com criatividade (Skyrim, D&D...).

## Princípios usados (pesquisa)
- *Regra do triângulo* (Zelda BotW, CEDEC 2017): morros e montanhas de tamanhos diferentes escondem e
  revelam o que vem depois; os grandes são pontos de referência, os médios escondem rotas, os pequenos
  dão ritmo.
- Ponto de referência alto visível de longe (vulcão com fumaça, torres, moinho, picos de neve).
- Algo interessante a cada ~30 s de caminhada (acampamento, ruína, torre, ponte, santuário) — Skyrim
  fica por volta de 60 s.
- Estradas ligam a vila às cidades; sair da estrada leva a segredos e perigo.

## Planta
Centro do mundo = vila (0, -15). Raio jogável ~620 m; montanhas fecham a borda em círculo.
Direção: 0° = norte (-z), 90° = leste (+x).

| Lugar | Direção / distância | Nível | Relevo |
| --- | --- | --- | --- |
| Oakhaven (vila) | centro | 0 | plano |
| Campos de Oakhaven (fazendas, moinho) | sul, 80–220 | 1–4 | suave |
| Floresta dos Lobos (grande, com a toca) | norte/noroeste, 60–320 | 1–11 | morros |
| Lago das Brumas, Mistwatch e Pântano | leste, 140–300 | 7–13 | bacia com água |
| Ironford (fortaleza) | oeste, 230 | 0 | platô |
| Acampamento dos Corvos (bandidos) | sudoeste, 300 | 12–16 | entre pedras |
| Montanhas dos Anões | noroeste, 360 | 0 | montanha alta com terraço |
| Floresta Mal-Assombrada (elfos negros) | nordeste, 330 | 18–23 | morros, névoa roxa |
| Ermo dos Ogros | leste, 450 | 24–30 | terraços de rocha |
| Montanha do Dragão de Fogo | norte, 500 | 32–45 | vulcão com cratera |
| Picos Gelados (dragão de gelo) | sul-sudoeste, 470 | 34 | picos nevados |
| Planalto das Tempestades (dragão de raio) | sul-sudeste, 500 | 36 | platô alto |
| Charco Venenoso (dragão de veneno) | oeste-noroeste, 500 | 38 | brejo |

## Andamento
- [x] Planta e relevo (`scripts/mundo/relevo.gd`)
- [x] Terreno com colisão, água e lava (`terreno.gd`)
- [x] Jogo seguindo o chão (jogador, inimigos, efeitos, nascimentos)
- [x] Vegetação por bioma e floresta maior (Stylized Nature MegaKit)
- [x] Construções refeitas (Medieval Village MegaKit): vila, cidades, acampamentos, ruínas, marcos
- [x] Inimigos nos lugares novos, inimigos de fogo e dragão grande
- [x] Mapa do M redondo só com nomes; minimapa; bússola; clima
- [x] Missões e falas com as direções novas
- [ ] Testes, fotos e desempenho
- Depois (ele disse): moradores com mais fala; ajustar missões.
