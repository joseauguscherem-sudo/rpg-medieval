# RPG Co-op Medieval — Desenho do jogo

Data: 2026-12-10
Status: partes 1 a 4 aprovadas (parte 4 aprovada em 2026-12-10 com o pedido de instalar).

## O que é

Um RPG medieval em 3D, jogado em grupo de até 4 amigos, cada um com uma classe diferente, enfrentando monstros juntos (co-op). Cada classe tem atributos e habilidades próprias. Atributos como **visão** e **mira** mudam de verdade a jogabilidade (por exemplo, o alcance do zoom para mirar de longe). Referência visual: Going Medieval (castelos, neve, bonecos medievais), em estilo low-poly.

## Decisões já tomadas

| Tema | Decisão |
|---|---|
| Formato | 3D de verdade, instalado no PC |
| Engine | Godot 4 (gratuita, scripts em GDScript) |
| Objetivo | Co-op contra monstros/inimigos controlados pelo jogo |
| Câmera | Terceira pessoa, atrás do ombro |
| Classes da v1 | Cavaleiro, Arqueiro, Curandeiro, Ladino |
| Bonecos | Desenhos 2D em pixel art (PixelLab), 8 direções, dentro do mundo 3D (mudado em 2026-12-10; antes eram pacotes low-poly) |
| Cenário | Cidadezinha medieval com texturas pixel art geradas por código |
| Como os amigos entram | Rede virtual (Tailscale ou Radmin VPN); um é o anfitrião |
| Abordagem | Modo solo primeiro, multiplayer depois |
| Progressão | Jogador começa fraco; sobe do nível 1 ao 20 e acha itens por raridade. Números em [balanceamento](2026-12-10-balanceamento-design.md) (proposta, aguardando aprovação) |

Sobre a abordagem: o multiplayer só entra depois do modo solo funcionando. Para não virar reescrita, o código segue as três regras da parte 1.

## Parte 1 — Estrutura do projeto

Pasta do projeto: `C:\Users\José\rpg`

- `scenes/`: boneco, arena, monstros, interface.
- `scripts/`: a lógica do jogo.
- `data/classes/`: **cada classe é um arquivo de dados** (Cavaleiro, Arqueiro, Curandeiro, Ladino) com atributos e a lista de habilidades. Criar uma classe nova é criar outro arquivo.
- `data/skills/`: cada habilidade é um script pequeno com custo de vigor, recarga e o efeito.
- `assets/`: bonecos e cenários gratuitos.

Atributos de cada classe:

- **Vida** e **vigor**
- **Velocidade**
- **Força**
- **Visão**: alcance do zoom da mira e distância em que você enxerga e identifica inimigos
- **Mira**: precisão e espalhamento dos tiros

Três regras para facilitar o multiplayer depois:

1. O que o jogador quer fazer (teclas e mouse) fica separado do que de fato acontece no jogo.
2. Todo dano passa por um único ponto do código.
3. A classe nunca fica fixa dentro do código do boneco; é sempre lida do arquivo de dados.

## Parte 2 — Boneco, câmera e mira

Controles:

(Atualizado em 2026-12-10, a pedido do José.)

- **WASD** anda, **mouse** gira a câmera, **Shift** dá o dash e, segurando, corre (gasta vigor).
- **Cada classe tem um dash diferente** (dados na ClassData). Arqueiro: "Salto das Folhas", que sem direção pula pra trás.
- **Espaço** pula.
- **Botão esquerdo** ataca (um clique já puxa e solta); **botão direito** dá zoom; **M** mapa.
- **E** (Arqueiro): flecha carregada em 1,2 s, faíscas a partir de 50%, verde no máximo (3× de dano, atravessa), recarga 4,5 s.
- **Q, R, F**: habilidades futuras, depois do visual.
- Casas, árvores, pedras e objetos são sólidos; a taverna tem porta aberta.

Câmera: fica atrás do ombro direito e não atravessa paredes. Ao segurar o botão direito, ela chega mais perto e dá zoom.

Como visão e mira aparecem na prática:

- **Visão** define até onde o zoom chega. O Arqueiro (visão alta) dá zoom forte; o Cavaleiro quase não aproxima. A visão também define a distância em que você vê a barra de vida e o marcador dos monstros. Com visão baixa, você só os identifica de perto.
- **Mira** define o espalhamento do tiro. Parado e mirando, a flecha vai quase reta. Correndo, espalha mais. Mira alta reduz o espalhamento.
- A flecha é um projétil que cai com a distância (gravidade) e voa mais longe quanto mais tempo o arco fica puxado.
- O Cavaleiro ataca corpo a corpo numa área em arco à frente; o botão direito levanta o escudo.

Cada boneco usa o modelo e as animações do pacote gratuito (andar, correr, atacar, mirar, rolar).

## Parte 3 — Classes e monstros

Atributos iniciais (escala de 1 a 10; serão ajustados jogando):

| Classe | Vida | Vigor | Veloc. | Força | Visão | Mira |
|---|---|---|---|---|---|---|
| Cavaleiro | 10 | 6 | 4 | 8 | 3 | 3 |
| Arqueiro | 5 | 7 | 6 | 4 | 10 | 10 |
| Curandeiro | 6 | 8 | 5 | 3 | 6 | 5 |
| Ladino | 4 | 9 | 10 | 7 | 5 | 6 |

Habilidades (Q, E, R, F):

- **Cavaleiro**: Provocar (puxa os monstros próximos), Escudada (atordoa), Grito de guerra (reduz o dano recebido), Investida.
- **Arqueiro**: Tiro certeiro (carrega devagar, mira perfeita), Flecha de fogo (queima o alvo), Armadilha, Salto pra trás.
- **Curandeiro**: Cura em área, Bênção (aumenta o dano), Escudo de luz, Reviver um aliado caído.
- **Ladino**: Invisibilidade, Facada pelas costas (dano triplo), Veneno, Passo sombrio (teleporte curto).

No modo solo, as habilidades de grupo (cura, grito, reviver) funcionam em você. O valor completo delas aparece com o multiplayer.

Monstros da primeira versão:

- **Lobo**: rápido, corpo a corpo, vem em matilha.
- **Esqueleto arqueiro**: atira de longe; é ele que dá sentido à visão do Arqueiro.
- **Brutamontes**: lento, muita vida, dano forte.

Um chefe fica para a etapa do mundo.

Ordem de construção das classes: Arqueiro (prova visão e mira), Cavaleiro, Ladino, Curandeiro (só brilha com aliados).

## Parte 4 — Fase 1, testes e erros

**Etapas do projeto inteiro** (cada uma tem seu próprio plano e só começa quando a anterior está jogável):

1. Base: boneco em 3ª pessoa, câmera e mira numa arena simples.
2. Classes e atributos, com habilidades.
3. Monstros com IA, dano e morte.
4. Multiplayer: anfitrião e até 4 jogadores.
5. Mundo: mapa com acampamentos, chefe, loot e evolução.

**O que entra na Fase 1** (a primeira coisa que você vai jogar):

- Arena plana com um cenário medieval simples.
- O Arqueiro andando, correndo, rolando, mirando com zoom e atirando flecha com queda.
- Barras de vida e vigor na tela.
- Uma matilha de **3 lobos** que ataca e morre (ficha do lobo e chances de vitória no [balanceamento](2026-12-10-balanceamento-design.md)).

Pronto quando: você abre o Godot, aperta play, derruba 3 lobos com o Arqueiro e sente a diferença do zoom e da visão.

**Como testamos:**

- Eu rodo a checagem automática de erros de script do Godot a cada mudança, e contas como dano e atributos têm testes simples.
- O que é "sentir" (mira, câmera, velocidade) só se testa jogando: você joga e me diz o que está estranho.

**Se algo quebrar:** o Godot mostra o erro num console; eu leio e corrijo. O projeto fica num repositório git para podermos voltar atrás.

**Instalação:** baixo o Godot 4 estável do site oficial e os pacotes de bonecos gratuitos, cada um numa pasta própria. Nada é instalado no Windows além disso.
