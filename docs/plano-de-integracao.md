# Plano de integração: o que o José mandou em 10/12/2026

Originais em `docs/recebido/2026-12-10/` (a Godot ignora a pasta). **Marque aqui o que ficar pronto**,
pra qualquer assistente saber onde parou.

## Pedidos diretos do José (11/12)
- [x] Organizar a pasta do projeto
- [x] Ult do assassino: 3 a 4 clones que atacam por 16 s (no lugar da Dança de lâminas)
- [x] Lobos de gelo, veneno e trovão com golpes próprios (hoje não se nota diferença)
- [x] Balancear o nível dos inimigos
- [x] Cada golpe de inimigo com animação própria, sem repetir
- [x] Modelos de inimigos: procurar na internet, no mesmo estilo de arte, com licença livre
- [ ] Melhorar a imagem (iluminação, texturas, pós-processamento): combinar o rumo com ele

## Mundo
- [ ] Mapa do M com estradas, cidades, florestas e marcos
- [ ] Ativar regiões por distância e repetir objetos com MultiMesh (60 fps)
- [ ] **Oakhaven**, vila viking (a vila atual): salão, hidromel, forja, doca e barcos, paliçada e portão
- [ ] **Ironford**, castelo: muralhas, torre de menagem, quartel e armaria, pátio e ponte levadiça
- [ ] **Mistwatch**, cidade das águas: palafitas, torres e pontes, doca arcana, faróis, santuário
- [ ] Florestas: sul (carvalhos), central (lobos e toca), norte (pinheiros), leste (lago e pântano), nordeste (elfos negros)
- [ ] Acampamento dos bandidos: tendas, fogueiras, torre de vigia, paliçada, carroças
- [ ] Terras dos ogros: cabanas de tronco, totens, arena e fossos
- [ ] Montanhas e anões: trilhas pra subir a pé, vila anã amigável, forja nos portões da rocha
- [ ] Caverna e ruínas dos dragões: cidade destruída e nichos de fogo, gelo, raio e veneno
- [ ] 3 terrenos compráveis, planos e sem monstros (compra no nível 40+, depois)

## Inimigos
- [ ] IA: flanqueio, distância por papel, giro suave, aviso antes do golpe, escolha do golpe
- [ ] Cada região só nasce os seus; cidades, anões e terrenos sem inimigo
- [ ] 6 divindades (abençoado ou amaldiçoado, com aura): Korgar, Vaelith, Zephyra, Mystral, Solon, Aetherion

| Inimigo | Região | Golpes | Feito |
| --- | --- | --- | --- |
| Lobo | floresta central | mordida ágil, bote rasteiro, arranhão duplo | [ ] |
| Lobo alfa | floresta central | presada que sangra, uivo comandante, investida | [ ] |
| Lobisomem | floresta central | frenesi de garras, salto lunar, rugido | [ ] |
| Sapo gigante | pântano | língua que puxa, salto de lama, cuspe ácido | [ ] |
| Espírito das águas | pântano | jato, prisão de redemoinho, forma líquida | [ ] |
| Árvore anciã | pântano | esmagamento de galho, raízes, esporos | [ ] |
| Bandido espadachim | acampamento | corte sujo, estocada | [ ] |
| Bandido arqueiro | acampamento | tiro marcado, flecha incendiária | [ ] |
| Capitão dos bandidos | acampamento | bomba de fumaça, armadilha, combo | [ ] |
| Elfo negro assassino | nordeste | passo das sombras, lâminas envenenadas | [ ] |
| Elfo negro arcanista | nordeste | cristal sombrio, domo de escuridão | [ ] |
| Ogro esmagador | ogros | clava sísmica, investida cega | [ ] |
| Ogro arremessador | ogros | pedregulho, pisão | [ ] |
| Dragão de fogo | caverna | sopro, cauda, chuva de brasas | [ ] |
| Dragão de gelo | caverna | nevasca, estalactites | [ ] |
| Dragão de raio | caverna | relâmpago em linha, rasante elétrico | [ ] |
| Dragão de veneno | caverna | baforada ácida, poças tóxicas | [ ] |

## Sistemas de RPG
- [x] Histórico na tela de quem tu matou e quem te matou (avisa se foi um inimigo invisível)
- [ ] NPC ferreiro (forja e melhoria) e alquimista (poções de vida, foco, resistência, velocidade)
- [ ] Subclasses e famílias futuras (armas de fogo, clérigo, espiralista, ninja)

## O que muda em relação ao que veio, e por quê
1. **Os scripts de inimigo são a especificação, não o código final.** Trazem nome, alcance, recarga e
   descrição dos golpes; o gancho de animação e dano veio vazio.
2. **A IA entra na base de inimigo que já existe** (`lobo.gd`), em vez de substituir: a nossa já tem vida,
   XP, saque, matilha, efeitos de status e testes.
3. **As construções usam o desenho e o conteúdo deles, com os nossos materiais.** O código recebido monta
   blocos de cor lisa, sem textura; a vila atual é melhor que isso.
4. **As posições do mapa deles são ajustadas ao nosso**, que já tem vila ao sul, floresta ao norte, lago a
   leste, acampamento a oeste e toca no fundo.
5. **A árvore de subclasses continua a de `docs/arvore-de-classes.md`** (os itens da Forja já usam os
   nomes dela). Os nomes novos do catálogo recebido ficam como ideias futuras.
6. **Os níveis são rebalanceados** (ver tabela abaixo): os recebidos pulavam do 26 ao 35 sem conteúdo.
