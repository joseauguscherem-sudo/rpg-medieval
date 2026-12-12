# Onde conseguir modelos, texturas e efeitos (pesquisa de 12/12/2026)

Regra do projeto: o repositório é privado e só entra o que a licença deixa usar num jogo comercial (Steam). Cada pacote usado fica anotado em `assets/3d/LICENCAS.txt`.

## Já em uso (grátis)
| Origem | O que veio | Licença |
| --- | --- | --- |
| Quaternius (quaternius.itch.io) | herói, roupas, aderecos, vila, natureza, animais, dragão, animações | CC0 (elfos/orcs: licença própria, não pode repassar os arquivos) |
| Binbun3D (binbun3d.itch.io) | efeitos 3D de impacto, golpe, magia de fogo/sombra/raio, projéteis (versões grátis) | CC0 |
| Tennessippi Studios | árvore viva (treant) | CC0 |

## Grátis que ainda dá pra pegar
- **Binbun3D**: os pacotes `Hit FX`, `Magic Projectiles`, `Elemental Magic FX`, `Dark Magic FX`, `Electric FX`, `Status FX`, `Battle FX` e `Beam VFX` têm versão grátis (já baixei e testei). Os pacotes completos (gelo, fogo, impacto, coleções) são pagos no itch.io.
- **ambientCG / Poly Haven**: texturas de foto (pedra, couro, metal, madeira) em CC0. Serve pra melhorar as armas e itens (precisa só do OK dele pra baixar de novo, já tem o baixador).
- **Kenney** (kenney.nl): vários pacotes CC0. Estilo mais "caixinha", bom pra interface e partículas.
- **Mixamo** (Adobe): animações grátis com conta Adobe. Dá pra usar em jogo, mas o arquivo não pode ser vendido sozinho.

## Pago e barato (opções, sem comprar nada ainda)
| Onde | Preço (visto na pesquisa) | Licença para Godot | Pra que serve |
| --- | --- | --- | --- |
| Kenney All-in-1 | US$ 19,95 | CC0 | 60 mil arquivos 2D/3D; estilo simples |
| itch.io (pacotes de US$ 5 a 10, bundles de ~US$ 40) | variado | cada pacote traz a sua | modelos low poly de fantasia, efeitos, ícones |
| Fab (Epic) | variado, muita coisa grátis por mês | licença Standard vale em qualquer engine (conferir cada item: evitar "Reference Only") | personagens, monstros, vila, efeitos |
| Synty (syntystore.com) | US$ 30 a 100 por pacote | oficialmente só Unity/Unreal; dá pra usar no Godot mas sem suporte, ler a licença antes | estilo low poly bonito e consistente, muito conteúdo |
| Meshy / Tripo (IA que gera modelo 3D) | em torno de US$ 10 a 20 por mês | uso comercial só nos planos pagos (plano grátis pede crédito) | monstros e itens sob medida, com esqueleto e animação |

## Minha recomendação
1. **Agora (grátis):** terminar de usar os efeitos Binbun e as texturas de foto (ambientCG).
2. **Se ele quiser gastar pouco:** os pacotes completos de efeitos do Binbun (gelo, fogo, impacto) e um pacote de monstros no itch.io ou Fab, escolhidos juntos antes de comprar.
3. **Se quiser monstros e itens únicos:** assinar um mês de Meshy ou Tripo, gerar, e cancelar.

Nada disso é comprado sem ele dizer sim.

## Links que o José mandou em 12/12 (ainda sem comprar nada)
- **ParticleFX Studio** (https://particlefx.studio/pt/effects): biblioteca de **efeitos 2D** (folhas de sprites/flipbooks). Há um plugin dele na
  biblioteca do Godot (asset 5543) que navega 650+ efeitos grátis dentro do editor; precisa de conta grátis e de uma **chave de API** que quem usa cola
  no próprio editor (a chave nunca vai pro projeto). A página diz que dá pra usar em jogo comercial, mas **não achei o texto da licença dos efeitos**:
  conferir os termos do site antes de entregar o jogo. Uso possível: flipbook em quadro (billboard) no 3D, pra fumaça, faíscas, runas no chão.
  Não substitui os efeitos 3D do Binbun (corte, explosão), que já estão no jogo.
- **Meshy** (https://www.meshy.ai/pt-BR/tags/weapon): gerador de modelo 3D por IA. Plano grátis: ~100 créditos por mês, licença **CC BY 4.0**
  (pode usar em jogo vendido, mas **tem de dar crédito ao Meshy**), downloads limitados; o Pro custa ~US$ 20 por mês e tira a exigência do crédito.
  Exporta GLB. Armas de IA costumam vir com malha bagunçada e textura com a luz "assada", e cada uma sai com estilo diferente: serve pra peça única
  (relíquia, chefe), não pro catálogo modular de 156 armas, que sai melhor dos geradores do Blender (`tools/blender/`). Decisão: ficar com o Blender
  e só usar o Meshy, se o José quiser pagar um mês, nas peças únicas.

## Fontes
- https://binbun3d.itch.io (licença CC0 dentro de cada pacote)
- https://syntystore.com/community/faq
- https://dev.epicgames.com/documentation/fab/licenses-and-pricing-in-fab
- https://docs.meshy.ai/webapp/pricing
- https://www.tripo3d.ai/blog/commercial-use-ai-3d-models
- https://godotengine.org/asset-library/asset/5543 (plugin ParticleFX Studio)
- https://intercom.help/meshy/en/articles/16102098-can-i-use-meshy-assets-commercially
