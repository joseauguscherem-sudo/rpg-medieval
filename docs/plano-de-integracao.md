# Plano de integração: o que o José mandou em 10/12/2026

Originais em `docs/recebido/2026-12-10/` (a Godot ignora a pasta). **Marque aqui o que ficar pronto**,
pra qualquer assistente saber onde parou.

## Pedidos diretos do José (11/12)
- [x] Organizar a pasta do projeto
- [x] Ult do assassino: 3 a 4 clones que atacam por 16 s
- [x] Lobos de gelo, veneno e trovão com golpes próprios
- [x] Balancear o nível dos inimigos (primeira passada; falta jogar e ajustar)
- [x] Cada golpe de inimigo com animação própria
- [x] Modelos de inimigos baixados, com licença livre (ver `modelos-de-inimigos.md`)
- [ ] Melhorar a imagem: **feito o 1º degrau** (céu, névoa e luz por região; cor mais viva). Faltam
      texturas melhores e modelos novos de casas e árvores; combinar o rumo com ele.

## Mundo
- [x] Mapa do M com estradas, regiões, passagens e níveis
- [x] Regiões só desenham perto do jogador; objetos repetidos com MultiMesh
- [x] Oakhaven (a vila): salão, casa de hidromel, ferreiro, doca com barcos, paliçada e portão
- [x] Ironford, Mistwatch, montanhas dos anões, elfos negros, terras dos ogros, ruínas dos dragões
- [x] Acampamento dos bandidos, passarelas do pântano, 3 terrenos
- [x] **Mapa refeito em 12/12** (pedido do José): mundo redondo, vila no centro, relevo e montanhas, dificuldade
      por anel, cidades espalhadas, construções do kit Medieval Village, mapa M redondo só com nomes. Ver `mapa-novo.md`.
      Dragão grande de fogo (Ignarok) na cratera do vulcão, com cultistas, salamandras e brutos de brasa;
      dragões de gelo, raio e veneno espalhados. Falta: ele jogar e dizer o que ajustar.

## Inimigos
- [x] IA por papel (ágil, tanque, à distância, chefe), aviso antes do golpe, flanqueio e recuo
- [x] Cada região só nasce os seus; cidades, anões e terrenos sem inimigo
- [x] 6 divindades (abençoado ou amaldiçoado, com aura)
- [x] Os 18 do material: lobo, alfa, lobisomem, sapo, espírito das águas, árvore anciã, 3 bandidos,
      2 elfos negros, 2 ogros, 4 dragões

## Sistemas de RPG
- [x] Histórico na tela de quem tu matou e quem te matou
- [x] Ferreiro (melhora peças com moedas e minério) e alquimista (4 poções, teclas 1 a 4)
- [ ] Subclasses novas e famílias futuras (armas de fogo, clérigo, espiralista, ninja): só registradas

## O que está simples e pode crescer
- ~~Cidades e vila anã sem moradores, falas nem missões.~~ 22 moradores e 19 missões, 4 delas repetíveis (11/12). Os dragões não
  têm missão: o José quer resolver essa parte depois.
- Terrenos: o espaço está lá; a compra e a construção não existem.
- Os 4 dragões são o mesmo modelo pintado; os 3 sapos, o mesmo sapo.
- ~~Só o Mago Glacial é subclasse jogável.~~ As 8 subclasses da aba Maestria jogam (11/12).
- Números dos inimigos novos não foram testados por uma pessoa jogando.

## O que muda em relação ao que veio, e por quê
1. **Os scripts de inimigo são a especificação, não o código final.** Trazem nome, alcance, recarga e
   descrição dos golpes; o gancho de animação e dano veio vazio.
2. **A IA entra na base de inimigo que já existe** (`lobo.gd`), em vez de substituir: a nossa já tem vida,
   XP, saque, matilha, efeitos de status e testes.
3. **As construções usam o desenho e o conteúdo deles, com os nossos materiais.** O código recebido monta
   blocos de cor lisa, sem textura; a vila atual é melhor que isso.
4. **As posições do mapa deles são ajustadas ao nosso** (desde 12/12 o mundo é redondo, com a vila no centro;
   a planta está em `scripts/mundo/relevo.gd`).
5. **A árvore de subclasses continua a de `docs/arvore-de-classes.md`** (os itens da Forja já usam os
   nomes dela). Os nomes novos do catálogo recebido ficam como ideias futuras.
6. **Os níveis são rebalanceados** (ver tabela abaixo): os recebidos pulavam do 26 ao 35 sem conteúdo.
