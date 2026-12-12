# Efeitos visuais: o que o José quer e como a gente faz

## O que ele pediu (12/12)
- Ataques **grandes, chamativos, bonitos**, tanto os do jogador quanto os dos inimigos. Nada de ataque pequeno.
- Estilo que ele curte (prints que mandou, todos do Binbun3D): **Stylized Battle FX**, **Stylized Electric FX**, **Stylized Dark Magic FX**, **Retro Runic FX** (círculos rúnicos no chão, estilo pixel) e **Retro Digital FX**.
- Se der pra **replicar de graça**, replica. Se não, baixa algo barato. Ele não quer pagar US$ 25 por pacote.
- Inspiração de poderes: **V Rising** (ele vai ver o que tem público/livre).

## Preços que apareceram no vídeo dele (itch.io, Binbun3D)
- Pacotes avulsos (Impact, Fire, Magic Area, Magic Orbs, Portal, Projectiles, Smoke, Ice, Poison, Muzzle Flash...): **~US$ 4,49 cada** (US$ 5,99 sem promoção).
- Coleções "Binbun Effects Collection Vol. 1 e Vol. 2": **US$ 24,99 cada**.
- **"Godot VFX Bundle, mais de 700 recursos": US$ 35,00 pelo conjunto de 27 pacotes.** É o jeito mais barato de ter tudo.
- As versões grátis (já no projeto) trazem todos os shaders e scripts; o pago traz as predefinições prontas (formas e cores a mais).

## O que já está no jogo (grátis, CC0)
`assets/BinbunVFX*` + `scripts/nucleo/vfx.gd`. Cada efeito é uma cena que toca sozinha e aceita cor, tamanho, direção e inclinação (`Vfx.tocar(pai, nome, onde, cor, escala, duracao, rumo, rolagem)`).

Já ligados: faísca em todo acerto, bola de fogo e explosão, tiros e raios do mago, **arco de luz da espada** (corte e giro), **riscos da adaga** (garra), garra dos lobos e do lobisomem, explosão dos golpes em área dos monstros.

## Lições do que testei
- `corte` é um arco **deitado** (corte de lado). Inclinando (`rolagem`) vira diagonal. Dois arcos opostos fecham um giro.
- `garra` são 3 riscos curvos: serve pra adaga, lobos, dragões, orcs.
- `investida` (bola) e `escudo` (cacos) precisam de mais ajuste de tempo.
- Cada efeito pinta de qualquer cor (mostrei branco, roxo, laranja, verde, azul): a cor é um parâmetro. Uma cor por classe: guerreiro aço e brasa, assassino roxo e verde, mago por elemento, arqueiro verde.

## O que falta fazer (replicar o estilo sozinho)
1. **Círculo rúnico no chão** (Retro Runic): textura de runas feita por código + shader que gira e pulsa. Serve de aviso dos golpes grandes dos inimigos e de base das magias em área.
2. **Pilar de luz** e **onda de choque** com shader (impacto de chefe, tempestade).
3. **Raio em cadeia** entre alvos (Electric FX), usando o `raio` que já existe.
4. Ligar tudo nos ataques que faltam: arco (flecha carregada, chuva, veneno), habilidades Q/F/R de cada arma, e os ataques dos inimigos grandes (ogro, dragões, elfos).
5. Se depois de tudo isso ainda faltar beleza: o bundle de US$ 35 resolve de uma vez (ele decide).

Blender não é necessário pra isso: os efeitos são shaders e partículas do próprio Godot.
