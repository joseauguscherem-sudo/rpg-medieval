
Mapa e Dungeons
Plano de expansão e primeira entrega ao Claude

Base. A posição dos lugares e o trajeto das estradas vêm do mapa real. O desenho acima é um estudo de acabamento, não é uma textura para substituir o mapa ou uma planta de colisões.
O que pode mudar. Conservar Oakhaven, Ironford, Mistwatch, Lago das Brumas, estradas e biomas. Ajustes leves podem recuar uma nova entrada ou trocar o lado do caminho de um acampamento, desde que o trajeto continue reconhecível no print. Nenhum deslocamento está aprovado por este documento.
Interface e borda. Na tecla M, manter círculo, norte, jogador e nomes. Dungeons começam escondidas e ganham marcador só ao chegar à entrada. O aro do M não é uma parede: a futura névoa, o mar com monstros e as cristas entram como perigos naturais com sinais visíveis e rota de recuo. Não abrir mar no mapa de hoje.

Entradas de dungeon
Pontos relativos ao print, sem inventar coordenadas X/Z. Na Godot, confirme cada encaixe no terreno caminhando da estrada até o acesso e voltando. D01 é a única que entra no primeiro teste.
D01  Toca dos Lobos  ·  Protótipo 1
Entrada. Floresta dos Lobos: encosta fora da trilha principal, a norte de Oakhaven. Manter a Toca existente como referência.
Uso. Antecâmara noturna com Lobisomem nível 25. Câmara profunda reservada para chefe secreto; gatilho não definido.
D02  Galeria de Mistwatch  ·  Reservar entrada
Entrada. Margem sul do Lago das Brumas, atrás de Mistwatch. A entrada fica na margem, não no meio da água.
Uso. Diques, passagens inundadas e sinos. A divindade do lago continua um encontro separado no santuário.
D03  Raízes dos Elfos Negros  ·  Reservar entrada
Entrada. Borda sudeste da Floresta Mal-Assombrada, recuada da trilha para o Ermo dos Ogros.
Uso. Raízes, teias de fadas e sala de eco; borda acessível, ala funda para o chefe do santuário.
D04  Galerias da Cratera  ·  Reservar entrada
Entrada. Flanco sul do vulcão, entre a subida e a arena, sem encostar o portal no marcador de Ignarok.
Uso. Salamandra, Cultista e Brutamontes na rota. Ignarok e a arena permanecem no topo.
D05  Passagem da Geleira  ·  Reservar entrada
Entrada. Ombro nordeste dos Picos Gelados, entrando pelo caminho que vem dos Campos, abaixo do cume.
Uso. Frio, vento e cobertura. A toca do Lobisomem Branco fica num desvio; o Dragão do Gelo fica no cume.
D06  Pedreira dos Ogros  ·  Reserva opcional
Entrada. No lado interno do Ermo dos Ogros, com trilha curta visível da estrada, sem bloquear a passagem principal.
Uso. Arena de desníveis baixos e marcos de pedra; dá espaço aos dois tipos de ogro.
D07  Galeria do Charco  ·  Reserva opcional
Entrada. Na borda seca entre o Charco Venenoso e o desvio de Ironford, antes da névoa externa.
Uso. Bacia, comportas e rotas secas; manter acesso de fuga e não ligar à sala de Mistwatch.
D08  Abóbada das Tempestades  ·  Reserva opcional
Entrada. Abaixo do acesso ao Planalto das Tempestades, no lado voltado aos Campos de Oakhaven.
Uso. Pontes sob vento, torres e abrigo. O Dragão do Raio conserva arena própria acima.

Espaço para o que vier depois
E01 · noroeste. Mantenha um vale livre entre as Montanhas dos Anões e a subida do vulcão. Uma trilha curta pode virar futura mina ou região de montanha.
E02 · sul. Deixe livre o corredor entre os Picos Gelados e o Planalto das Tempestades. Não o preencha agora com acampamentos ou paredes de rocha.
E03 · leste. Reserve a faixa atrás do Ermo, sem esticar o lago nem mover Mistwatch. Se depois existir costa, ligue por uma rota nova e autorizada, sem apagar o terreno atual.
E04 · oeste. Deixe um corredor de recuo antes da névoa externa. Uma futura travessia pelo Charco pode abrir por missão ou ferramenta, sem mudar o círculo da UI.
Como cadastrar novas coisas. Guarde no projeto uma ficha por novo inimigo ou dungeon: ID, região, nível, papel, condição de spawn, perfil de rig, animações, ataques, efeito e estado de aprovação. Separe famílias de inimigos e tabelas de spawn; não ponha novas criaturas só como camadas de cor no mesmo arquivo.
Cuidados. Na primeira rodada, dungeons de reserva ficam como pontos desativados sem ícone público. Não colocar a saída de uma dungeon em cima de outra, de um spawn forte ou de um corredor de retirada.

Prompt para colar no Claude
Anexe este arquivo e o Bestiário Mestre. Se o Claude não tiver acesso ao Blender ou à Godot, peça scripts e instruções de execução local; ele deve dizer claramente o que não executou.
Leia os dois documentos anexos e abra o checkout autorizado. Primeiro confirme a cena inicial, a exportação Godot, o desenho do mapa M e os nomes reais de cenas e scripts. Não adivinhe caminhos, IDs ou versão. Antes de editar, faça uma cópia de trabalho ou branch local e preserve mudanças já existentes. Não publique nem instale plugins pagos. Implemente só a fatia D01 em cenas isoladas: blockout da entrada/antecâmara/câmara reservada, retorno à trilha e marcador no M que aparece depois de descobrir a entrada. Mantenha os lugares e rotas atuais. Lobisomem da Toca nível 25: só nasce à noite; combate já em andamento pode terminar ao amanhecer. Chefe secreto não aparece automaticamente; condições seguem em aberto. No Blender, reutilize o .blend atual da Espada de Aprendiz se estiver disponível; faça somente o modelo virtual de teste, encaixe na mão e deixe o original intacto. Prepare um Lobo Grandão de teste com malha editável, rig e clipes idle, walk, run, aviso, bote, recuperação e reação. Exporte GLB. No Godot, importe, alinhe os pivôs e teste o ataque com colisão, janela de acerto e poeira separados. Um golpe por vez: compare a cadência na câmera do jogo antes de polir efeitos ou aplicar o padrão aos demais itens. Reserve D02–D08 e E01–E04 como pontos não ativos. Não mude a geografia nem o elenco inteiro nesta rodada. Entregue .blend/.glb, cenas de teste, lista de arquivos tocados, capturas do mapa antes/depois, e o resultado dos testes: percurso de ida/volta, M abre/fecha e entrada não revelada, spawn dia/noite, leitura de aviso/impacto/recuperação. Marque como pendente tudo que não conseguiu executar.
