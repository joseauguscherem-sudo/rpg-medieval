# Árvore de classes do RPG Medieval

A arma equipada define como tu lutas e qual família ganha experiência. A roupa e os acessórios continuam livres para combinar entre famílias. São **30 caminhos contando os quatro iniciais**: 8 de Mago, 6 de Arqueiro, 6 de Assassino e 10 de Cavaleiro.

A referência de *Dungeons & Dragons* é a separação entre uma classe que dá a identidade e uma subclasse que muda o jeito de jogar. Evocação, ilusão, proteção, caçadores, ladinos e combatentes dão matéria-prima. Os nomes, kits e condições de desbloqueio abaixo são propostas próprias para o jogo.

> **Como está no jogo hoje (11/12/2026):** cada nível da arma dá 1 ponto na aba **Maestria** (Tab). Cinco
> pontos completam a trilha da arma e abrem a escolha entre 2 subclasses. Troca de arma e de subclasse é só
> no Tab, nunca com NPC. Os tiers abaixo ficam como desenho para o futuro. Mago não tem habilidade de perto.
>
> **Jogáveis:** Elemental, Glacial, Piromante, Arqueiro, Franco-atirador, Besteiro, Assassino, Bandido,
> Venenista, Guerreiro, Duelista e Porta-Escudo. O que mudou em relação à tabela, e por quê:
> - Piromante, Q: o "jato curto" virou **Serpente de fogo** (linha de 17 m), porque mago não luta de perto.
> - Porta-Escudo, F: "protege aliado próximo" virou **Juramento** (círculo que protege e cura), pra
>   funcionar sozinho; no co-op protege quem entrar nele.
> - Finta, aparo e revanche viraram golpes com efeito direto (salto no alvo, janela de 1,2 s, cura), pra
>   não depender de reflexo apertado.

## Como subir e trocar

| Tier | Maestria da família | O que desbloqueia |
| --- | ---: | --- |
| T0 · Início | 1 | O kit que o armeiro empresta. Cada família começa com uma arma. |
| T1 · Especialização | 8 | Primeiras alternativas de estilo. Desbloqueia uma prova curta para obter a arma. |
| T2 · Mestre | 16 | Armas com mecânicas mais específicas, como invocação, magia defensiva e equipamentos duplos. |
| T3 · Ancestral | 24 | Caminhos com provas ligadas ao tema, como acertar uma sequência em movimento ou defender um aliado. |

- Os níveis são **pontos de partida para testar**. O tier indica quando o jogador pode experimentar o kit e quanta mecânica ele precisa aprender. Armas de T3 ganham identidade e opções. Os quatro kits iniciais continuam viáveis.
- A **maestria da família** abre ramos. A **maestria da arma** aprimora aquele kit. No protótipo, usar três marcos por arma: kit funcional ao equipar, um modificador intermediário e uma variante avançada. Exemplo: o Cetro da Geada aprende a fazer a barreira estilhaçar em vez de simplesmente ganhar mais dano.
- O progresso fica por arma e família. Trocar de cajado mantém a maestria do Mago, e voltar a um cajado recupera a maestria daquele cajado. Roupa, capa e acessórios preservam seus efeitos e visuais.
- Combate e objetivos dão experiência por contribuição. Apoiar recebeu crédito quando uma barreira absorve dano, uma cura recupera vida perdida ou um controle impede uma ameaça. Em co-op, dividir crédito por participação evita premiar só o último golpe.
- **Q/E/F** são três habilidades, **R** é o golpe especial e **Shift** é a ação exclusiva de mobilidade ou postura. **Alt** continua sendo a esquiva comum. O clique básico tem papel próprio em cada kit. Armas com área forte devem abrir mão de alcance, frequência ou mobilidade.

## Mago · 8 cajados

Os nomes das armas correspondem aos oito arquivos GLB do pacote. Os kits especializados abaixo são ideias para implementar depois. O Elemental parte dos poderes que já existem na versão de testes.

| Tier | Caminho e arma | Clique básico | Q · E · F | R | Shift |
| --- | --- | --- | --- | --- | --- |
| T0 | **Elemental** · 01 Quatro Ventos | Raio arcano de alvo único | Gelo prende · orbe de fogo explode · vento repele | Tempestade de elementos no ponto mirado | Nuvem de vento com subida e descida |
| T1 | **Glacial** · 02 Cetro da Geada | Estilhaço acumula frio em um alvo | Linha de espinhos · barreira de gelo · estilhaça o próprio gelo | Prisão glacial com área bem marcada | Patina numa faixa de gelo, com curva limitada |
| T1 | **Piromante** · 08 Cajado do Vulcão | Brasa que se fortalece contra alvo já em chama | Jato curto · poça de magma · consome queimaduras para explodir | Erupção em círculos sucessivos | Impulso curto sobre chão baixo, deixando rastro quente |
| T2 | **Umbramante** · 04 Cajado do Eclipse | Orbe que marca um inimigo com sombra | Névoa que reduz visão · falso conjurador atrai atenção · dreno consome marca | Eclipse cobre uma pequena área e fortalece as marcas | Escorrega por dentro da própria névoa. A sombra inimiga não serve como atalho |
| T2 | **Necromante** · 05 Cetro do Ossário | Projétil espectral gera uma essência por alvo, com intervalo | Erguer um sentinela · direcionar a criatura · consumir essência para escudo | Procissão curta de espectros em linha | Âncora o espírito e move o corpo por um corredor seguro, sem atravessar paredes |
| T2 | **Guardião Ancestral** · 06 Bastão da Vigília | Pulso rúnico. Cada terceiro acerto carrega proteção | Totem de proteção · barreira direcional · devolve parte do dano absorvido | Cúpula que reduz dano para quem fica dentro | Crava o cajado e assume postura firme, reduzindo empurrões |
| T3 | **Trovoante Ancestral** · 03 Bastão do Trovão | Faísca salta para um segundo alvo próximo | Marca condutora · descarga em cadeia · raio demorado com aviso no chão | Tempestade se concentra nos alvos marcados | Salto elétrico entre dois pontos visíveis, com uma passagem |
| T3 | **Cronomante** · 07 Ampulheta do Tempo | Projétil que registra um fragmento temporal | Atrasa área pequena · acelera a própria próxima conjuração · guarda posição por poucos segundos | Eco temporal repete parte do próprio dano recente | Retorna à posição salva quando houver espaço. Vida, inventário e recargas seguem o estado atual |

**Ordem sugerida de protótipo:** Elemental → Glacial → Trovoante → Cronomante. Primeiro validar que o jogador bate o olho no cajado equipado e entende qual kit está usando. Depois testar uma alteração por vez: gelo muda o terreno, raio recompensa grupos de inimigos e tempo muda ritmo e posição. Necromante e sombras entram depois porque precisam de lógica própria de invocação e atenção dos inimigos.

## Arqueiro · 6 caminhos

| Tier | Caminho e arma | Clique básico | Q · E · F | R | Shift |
| --- | --- | --- | --- | --- | --- |
| T0 | **Arqueiro** · arco de caça | Tiro com arco de cadência média | Flecha que prende · tiro carregado · veneno em área | Chuva de flechas | Rola no chão e dá segundo pulo no ar |
| T1 | **Franco-atirador** · arco longo | Tiro com bônus após firmar a mira | Flecha perfurante · marca a distância · tiro de cobertura | Disparo que atravessa uma linha | Firma os pés por alguns segundos para mirar com estabilidade |
| T1 | **Besteiro** · besta de manivela | Virote forte com recarga visível | Virote pesado · recolhe a manivela para antecipar recarga · armadilha de pressão | Três virotes pesados consecutivos | Passo lateral curto sem perder a recarga em andamento |
| T2 | **Caçador de Feras** · arco de rastreio | Flecha marca a presa para o companheiro | Marca faro · manda o companheiro cercar · assobio de retorno | Ataque coordenado contra a presa | Salto de corrida que atravessa terreno baixo aberto |
| T2 | **Caçador de Pólvora** · mosquete | Um tiro preciso, seguido por recarga longa | Tiro de impacto · nuvem de fumaça · tiro de ricochete controlado | Tiro preparado com faixa clara no chão | Recuo curto disparado pela coronha, sem invulnerabilidade |
| T3 | **Arqueiro Druida Ancestral** · arco de galho vivo | Flecha de sementes que prepara terreno | Broto que dá cobertura · espírito de ave denuncia alvos · liana no chão | Bosque breve com cobertura e rotas alternadas | Puxa o personagem até uma raiz visível dentro do alcance |

## Assassino · 6 caminhos

| Tier | Caminho e arma | Clique básico | Q · E · F | R | Shift |
| --- | --- | --- | --- | --- | --- |
| T0 | **Assassino** · adaga curta | Estocada rápida em alvo único | Emboscada no flanco · corte envenenado · leque de lâminas | Dança de lâminas | Teleporte com silhueta e escolha de destino |
| T1 | **Bandido** · adagas duplas | Alterna as mãos e acelera contra alvo isolado | Finta · corte cruzado · poeira de distração | Sequência que termina em desarme breve contra inimigos leves | Passa pela lateral de um alvo sem teleportar |
| T1 | **Venenista** · adaga envenenada | Acertos acumulam doses limitadas | Dose lenta · dose corrosiva · espalha uma dose em área curta | Consome doses para causar dano gradual na área | Esquiva que deixa uma poça pequena com aviso no chão |
| T2 | **Tecelão** · lâmina e fios | Talho curto que ganha alcance contra alvo amarrado | Coloca dois pontos de fio · puxa inimigo leve · corta o próprio fio para liberar passagem | Rede cria rotas estreitas com aviso visual | Gancho prende em pontos de cenário indicados |
| T2 | **Mestre das Sombras** · adaga umbral | Ataque por trás carrega sombra | Invisibilidade até 3 s · ataque de emboscada · isca falsa | Dois clones copiam ataques contra o mesmo alvo por 5 s | Troca de posição com a própria isca se o ponto estiver livre |
| T3 | **Demônio da Noite** · correntes umbrais | Chicote curto com alcance variável | Puxa marca próxima · golpe de corrente baixa · abre brecha em guarda | Três silhuetas cercam um alvo por tempo limitado | Gancho longo em superfície visível, com trajetória bloqueada por cenário |

**Ponto de partida de balanceamento:** clones causam cerca de 20% do ataque básico cada e somem quando o jogador cai. O primeiro ataque quebra a invisibilidade e pode usar um crítico garantido no kit do Mestre das Sombras. A armadilha de fios tem preparação visível, uma ativa por jogador e resistência temporária em alvos grandes. Os números são hipóteses de playtest.

## Cavaleiro · 10 caminhos

| Tier | Caminho e arma | Clique básico | Q · E · F | R | Shift |
| --- | --- | --- | --- | --- | --- |
| T0 | **Guerreiro** · espada curta | Três cortes com ritmos diferentes | Giro · golpe pesado · guarda com resposta | Ruptura à frente | Investida curta de espada |
| T1 | **Duelista** · florete | Estocada de ponta e recuo | Finta · aparo preciso · revanche frontal | Sequência de três estocadas num alvo marcado | Passo lateral curto com troca de direção |
| T1 | **Porta-Escudo** · espada e escudo | Corte protegido de cadência média | Golpe de escudo · guarda alta · protege aliado próximo | Avanço em linha de guarda | Marcha protegida lenta, sem interromper a formação |
| T1 | **Machadeiro** · machado de guerra | Golpe pesado com arco lateral | Derruba defesa · varre em arco · machado de arremesso único | Giro de execução com preparação visível | Arrancada curta que termina com o machado no chão |
| T2 | **Esgrimista Duplo** · duas espadas | Alterna cortes laterais | Cruzamento · chuva de cortes curtos · aparo com duas lâminas | Redemoinho com avanço controlado | Desliza de lado e troca a mão que lidera o combo |
| T2 | **Bastião** · escudo pesado | Pancada de escudo desloca alvo leve | Bate no chão · planta cobertura · avança empurrando | Muralha temporária para o grupo | Crava o escudo e ganha resistência a empurrão |
| T2 | **Lanceiro** · lança longa | Estocada que recompensa acertar com a ponta | Mantém distância · golpe baixo · prepara ponta contra investida | Sequência de estocadas em cone estreito | Salto curto com apoio da lança e aterrissagem lenta |
| T2 | **Quebra-Cerco** · martelo | Pancada vertical com recuperação longa | Abala terreno · golpe no escudo · batida de interrupção | Sismo em faixa com aviso antes do impacto | Arranca com o martelo apoiado e para no primeiro obstáculo |
| T3 | **Campeão** · espada longa de duas mãos | Combo amplo que muda se atingir dois alvos | Aparar pesado · corte ascendente · trocar postura | Grande arco frontal, com zona mais forte na ponta | Avança em dois passos e finca a espada para frear |
| T3 | **Guardião Juramentado** · maça e escudo rúnico | Golpes alternam dano e carga de proteção | Selo em aliado · golpe de luz · limpa um controle leve | Juramento divide parte do dano entre o guardião e sua proteção | Interpõe-se entre um aliado e a ameaça, se houver passagem |

## Equipamento visível

O problema relatado é que o item altera estatísticas e some visualmente. O teste de implementação deve partir **do mesmo comando de equipar** que já mexe nos atributos.

| Slot | Representação no personagem |
| --- | --- |
| Arma principal e secundária | Modelo rígido preso ao ponto da mão ou à aljava/bainha conforme a postura. A pose vem da animação do personagem. |
| Cabeça e acessórios pequenos | Peças rígidas ligadas ao osso correspondente. As variantes podem ocultar cabelo que atravessa o capacete. |
| Colete e luvas | Malha ajustada ao esqueleto e às proporções do personagem. Substituir a camada correspondente da roupa base. |
| Capa | Malha própria com pontos de ancoragem nas costas. Animação ou simulação de pano pode entrar depois da troca básica funcionar. |

**Contrato para o Claude:** cada item precisa de identificador estável, slot, cena visual, ponto de montagem, ajuste de rotação e escala, região da roupa base que deve ocultar e atributos. Disparar o mesmo estado de equipamento para o boneco do mundo e para a prévia da ficha. Equipar, trocar, desequipar, morrer/renascer, salvar e recarregar devem reconstituir as duas aparências. Se algum item antigo ficar sem cena, manter os atributos e mostrar um modelo padrão até completar a migração.

**Primeiro teste visual:** colete pesado + capa leve + troca entre Quatro Ventos e Geada. Deve ser possível reconhecer as três peças andando, atacando e abrindo a ficha, com os respectivos efeitos ainda corretos. Conferir perfis de frente e lado e procurar arma duplicada, peça atravessando a roupa ou item que some ao carregar o jogo.

## Handoff para o Claude

- Cópia isolada: [codex/classes-e-cajados](https://github.com/joseauguscherem-sudo/rpg-medieval/tree/codex/classes-e-cajados), criada no commit [0d5c741](https://github.com/joseauguscherem-sudo/rpg-medieval/commit/0d5c7416bdb4e17d97ef003e2273eeea110ba45a) da master, identificado como o último commit remoto do Claude consultado nesta etapa. Mudanças que estiverem apenas no computador do José ainda precisam ser trazidas para essa base.
- Esta etapa entrega o desenho de progressão e os modelos. Abrir primeiro o sistema de equipamento presente na versão que o José está jogando e confirmar o ponto de montagem. Depois integrar um cajado e um colete no mesmo fluxo de equipar antes de cadastrar as outras 29 rotas.
- Nos GLB, o eixo vertical é +Y e a origem fica no centro da empunhadura. Importar como cenas e prender o modelo ao osso da mão com o mecanismo do personagem ou com `BoneAttachment3D`. Ajustar o encaixe por arma na cena de integração, sem deslocar o pivô no arquivo de origem.

## Referências

- [D&D Beyond · Regras básicas e classes](https://www.dndbeyond.com/sources/dnd/br-2024/character-classes)
- [D&D Beyond · Escolas arcanas e subclasses no Livro do Jogador de 2024](https://www.dndbeyond.com/posts/1810-updates-in-the-players-handbook-2024)
- [Godot · Formatos 3D e GLB](https://docs.godotengine.org/pt-br/4.x/tutorials/assets_pipeline/importing_3d_scenes/available_formats.html)
- [Godot · BoneAttachment3D](https://docs.godotengine.org/en/stable/classes/class_boneattachment3d.html)
