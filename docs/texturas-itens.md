# Textura de itens e armas (12/12/2026)

O José pediu pra começar a pensar na textura dos itens e das armas.

## Como estava
Os 70 modelos de `assets/3d/forja/` e `assets/3d/cajados/` (feitos pra este jogo) vieram com **cor lisa**:
nenhum mapa de cor, relevo ou rugosidade, de 250 a 2.400 triângulos cada. Parte das superfícies nem tem UV.
As armas feitas por código (espada, adaga...) também usam cor lisa.

## 1º passo (feito)
- `tools/gerar_texturas_itens.py` gera 8 materiais sem emenda, 512 px, cada um com cor + relevo + rugosidade:
  aço, ferro, ouro, couro, tecido, madeira, osso e gema (`assets/texturas/itens/`).
- `scripts/itens/acabamento.gd` olha cada material do modelo (metal? cor? rugosidade? em que peça está?), escolhe
  o papel certo e troca por um material com a textura **triplanar** (gruda no objeto sem precisar de UV).
  A cor original continua mandando na tinta. Vale pra qualquer modelo novo, é só carregar com `Forja.modelo`
  ou `ArmasIniciais.modelo`.
- Já vale pra todos os itens da Forja, pros cajados e pras armas feitas por código.
- Teste: `_testa_acabamento` em `tests/teste_jogo.gd`.

## O que ainda dá pra melhorar (em ordem)
1. **Texturas de foto (CC0)** no lugar das feitas por código: ambientCG e Poly Haven têm aço, couro, tecido e
   madeira de graça, sem pedir crédito. Baixar de lá precisa do OK do José (é download da internet).
2. **Desgaste nas quinas e sujeira nas frestas** (mapa de oclusão): precisa de UV bom; dá pra assar no Blender
   ou usar um shader que escurece pela curvatura.
3. **Brilho das divindades**: item abençoado ou amaldiçoado com contorno/pulso da cor da divindade.
4. **Detalhe pintado à mão** nas armas importantes (runas, gravuras): decalques em cima da textura.
5. **Roupa do herói e dos NPCs**: o pacote Quaternius já tem textura, mas as peças que o jogo monta por código
   (`vestimenta.gd`) ainda são lisas. Mesmo `Acabamento` resolve a maior parte.
6. **Modelos melhores** (mais triângulos, UV de verdade). Os atuais são baixos; textura ajuda, mas
   forma só muda com modelo novo.

## Como ver o resultado
`scratchpad` não vai pro repositório; pra comparar antes e depois, monte uma cena com o modelo e chame
`Acabamento.aplicar(no, "armas")` em uma das cópias.
