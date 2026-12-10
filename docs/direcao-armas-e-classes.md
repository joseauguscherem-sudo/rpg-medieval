# Direção do RPG: armas, classes e equipamento

## O que o José decidiu

O personagem nasce na vila. O armeiro fica no mundo e só inicia conversa quando o jogador se aproxima e segura E. Ele conta que, para erguer seu próprio império, o aventureiro precisa aprender a lutar e ganhar dinheiro. Empresta uma espada, uma adaga, um arco ou um cajado. A escolha inicial define o estilo de luta, e trocar a arma permite explorar outra família.

A progressão é pelo uso da arma. A arma básica cresce em dano e pode liberar uma habilidade especial. A maestria abre ramificações com movimentos e funções próprios. Guardar o progresso por família e por arma é a direção de design. Valores de XP, tetos e requisitos exatos ainda estão em aberto.

| Família de origem | Evoluções para explorar |
| --- | --- |
| Espada · Guerreiro | Cavaleiro robusto com espada e escudo, duas espadas, machado ou escudo como arma principal |
| Adaga · Assassino | Adagas duplas, envenenadas e das sombras. Depois, correntes e gancho. Bandido, Mestre Assassino, Mestre das Sombras, Assassino Supremo e Demônio da Noite são ideias de especialização ou título |
| Cajado · Mago | Iniciante com fogo, gelo, vento e raio. Depois, mago das sombras, necromante e outras especializações |
| Arco · Arqueiro | Arco tradicional, besta, caçador com mosquete, arqueiro ancestral e druida com poderes ligados a animais |

O equipamento funciona por peça e é independente da família de arma. Um assassino pode usar um colete pesado de cavaleiro para ganhar proteção ao custo de velocidade e combinar com uma capa de arqueiro ou assassino que dá agilidade. Projetar cada peça com seu efeito e seu custo. A referência é a liberdade de combinar equipamentos no Albion Online. A referência para evolução de armas é a ideia descrita pelo José, inspirada em Skyrim.

## Controles e mobilidade

| Entrada | Função |
| --- | --- |
| C | Agachar ou levantar. A câmera, o corpo e a colisão abaixam juntos |
| Tab | Ficha do personagem e descrição das habilidades |
| Ctrl | Correr enquanto segura |
| E | Habilidade em combate. Perto do armeiro, segura para conversar |
| Shift · Arco | Rolamento no chão e segundo pulo no ar |
| Shift · Adaga | Marca sombria no chão. Pode retornar com outro Shift em até 6 s, a até 15 m |
| Shift · Espada | Investida curta para a frente com a espada |
| Shift · Cajado | Passo arcano curto |

## Ideias do assassino e pontos de partida para balancear

A armadilha de fios, os clones e a invisibilidade são propostas de habilidades futuras. Usar nomes, arte e animações originais. O clima que o José quer é o de um assassino que usa sombras e fios, inspirado em Demon Slayer e Solo Leveling.

| Mecânica | Proposta para o primeiro teste |
| --- | --- |
| Clones | 2 sombras por 5 s seguindo e atacando o mesmo alvo; dano de cada sombra em torno de 20% do ataque básico; recarga inicial de 24 s. Uma evolução pode levar a 3 sombras ou 8 s, medindo o ganho antes de combinar os dois. Sombras desaparecem quando o dono cai. |
| Invisibilidade | Até 3 s. O primeiro ataque encerra o efeito e é crítico. A build pode aumentar o dano crítico por atributo ou equipamento, com teto a definir. Dano recebido revela. Ponto inicial de recarga: 16 s. |
| Armadilha de fios | Uma ativa por jogador, dura 9 s ou até disparar. Inimigos presos por 1,5 s. Dar aviso visual, permitir contornar e aplicar resistência temporária em inimigos grandes. Ponto inicial de recarga: 14 s. |
| Marca sombria | Já está no Shift para teste. Serve para preparar retirada ou reposicionamento. O retorno só acontece se houver espaço no ponto salvo. |

O cajado inicial deve continuar fácil de ler: fogo causa dano em área, gelo prende, vento repele e raio cobre magia ofensiva. O arco e as matilhas já foram aprovados como ponto de partida. O caminho para o pântano segue no ramal da direita no fim da floresta.

## Handoff

Começar pela branch [codex/testes](https://github.com/joseauguscherem-sudo/rpg-medieval/tree/codex/testes), conferir o que já existe no código e alinhar antes de juntar na master. As ideias antigas em outros documentos precedem esta decisão e podem mencionar classes fixas, atalhos antigos ou outra ordem de implementação. Usar este arquivo para os controles, o vínculo entre arma e classe, a direção de equipamento e as propostas do assassino.
