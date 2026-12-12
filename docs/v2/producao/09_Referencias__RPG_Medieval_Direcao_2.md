# RPG Medieval — Reformulação 2.0
## Documento de direção criativa e implementação para Claude
Godot 4 · RPG 3D · Fantasia medieval estilizada

### 1. Decisões do projeto
Substituir a interface beta. Eliminar as três subclasses fixas e a troca de variação por botão. Cada categoria de arma possui uma árvore interligada própria. O jogador constrói sua identidade por talentos, equipamentos, exploração e relíquias. Manter missões em pergaminhos com rastreamento opcional na HUD. Mochilas equipáveis ampliam o inventário. A direção de cores anterior foi rejeitada; aprovar mockups antes de consolidar o Theme.

### 2. Progressão
Separar XP geral, XP por categoria de arma, coleção de modelos de armas e ascensão. Atribuir XP de arma pela contribuição efetiva no combate, não pela arma equipada no último instante. Pontos independentes por categoria. Trocar equipamento não apaga progresso. A coleção registra descobertas únicas; não exigir destruir ou sacrificar itens sem decisão explícita. Migrar saves antigos com backup e versão de esquema; não apagar progresso automaticamente.

### 3. Maestria
Arco, espada, adagas e cajado possuem grafos próprios, com nós pequenos (atributos), médios (mecânicas), grandes (habilidades) e secretos (relíquias). Sem subclasses fixas. Usar coordenadas de layout alinhadas, caminhos cruzados legíveis, zoom, pan, tooltip, busca e pré-requisitos. Mostrar XP, pontos e arma selecionada discretamente. Arco: cadência, precisão, furtividade, arcano, elementos, escuridão, bênçãos e destruição. Espada: defesa, duelos, impacto, sangramento, magia, luz e sombras. Adagas: velocidade, veneno, furtividade, execução, ilusões e sombras. Cajado: elementos, controle, invocação, arcano, luz e abismo. Regiões são combináveis, não modos exclusivos.

Exemplos provisórios: +3 pontos percentuais de crítico; +5% de cadência; 8% de chance de flecha adicional; 10% de chance de eco de habilidade; crítico que causa explosão; execução de alvo enfraquecido; ataques furtivos; maldições e bênçãos. Definir coeficientes, limites, recargas internas e regras de empilhamento. Ecos não geram novos ecos; impedir ciclos de efeitos e duplicação de XP. Distinguir chance crítica de dano crítico. Separar efeitos ativos, passivos e gatilhos. Permitir configurar habilidades nos atalhos existentes sem quebrar o combate.

### 4. Ascensão
A ascensão é uma conquista de longo prazo, não apenas nível alto. Exigir combinação configurável de maestria, talentos, descoberta de armas únicas, relíquias e desafios de guardiões. Exemplo: Fragmento do Eclipse revela nós abissais; relíquia celestial revela bênçãos. Ascensão abre poderes extraordinários e mudanças visuais, sem impor troca de classe. Requisitos e nomes são propostas; não implementar balanceamento definitivo antes da aprovação. Criar registro de descobertas e pistas de exploração. Não tornar todas as builds dependentes de um único caminho.

### 5. Talentos pessoais
Reformular atributos beta em talentos universais: vitalidade, poder, agilidade, espírito, fortitude e instinto. Combinar melhorias pequenas com mudanças de comportamento. Mira e cadência específicas ficam na maestria. Evitar bônus infinitos e duplicação de modificadores. Preservar pontos antigos via migração ou reembolso autorizado.

### 6. Interface e inventário
Quatro áreas: Personagem, Inventário, Talentos, Maestria. Personagem 3D em SubViewport com rotação e iluminação, slots de equipamentos e comparação de atributos. Inventário inspirado na organização espacial de Resident Evil 4, qualidade de itens de Diablo IV, informações de Baldur’s Gate 3 e mochilas de Outward; não copiar assets. Proposta: grade espacial com itens de dimensões diferentes, rotação, arrastar, empilhar, filtros, ordenar, comparar e equipar. Validar se a complexidade espacial é desejada antes de implementar. Mochilas equipáveis com capacidades provisórias 16/28/48/80 células, modelo nas costas e possíveis bônus. Impedir troca para mochila menor se itens não couberem, sem perda silenciosa. Pergaminhos em compartimento separado. Ícones renderizados dos modelos reais; placeholders substituíveis.

### 7. Missões
Ao aceitar missão, receber pergaminho protegido. Abrir mostra NPC, história, objetivos, progresso, entrega e recompensas. Rastreamento opcional no canto superior esquerdo. Ao entregar, arquivar ou retirar da lista ativa; impedir recompensa duplicada. Preservar Brenna, Tobias e missões existentes. Não ocupar células comuns.

### 8. Direção artística proposta (aguarda aprovação)
Testar interface de fantasia medieval com ardósia azul-acinzentada, aço escurecido, marfim e acentos luminosos seletivos. Evitar fundo verde-preto e excesso de bronze da versão rejeitada. Criar mockups em 1920×1080 de maestria, personagem e inventário antes de implementar o Theme. Árvore deve ocupar a maior área da tela, com conexões alinhadas, ícones pictóricos, contraste de estados e painel de detalhes lateral. Inventário deve parecer parte do mundo, não uma planilha. Tipografia de títulos com personalidade e texto funcional legível. Cores de raridade nas bordas, acompanhadas de símbolos para acessibilidade.

### 9. Blender e VFX
Fluxo: conceito aprovado → modelo ou textura → materiais → teste de escala e rig → exportação GLB → integração Godot → ícone renderizado. Usar Blender para armas, mochilas, armaduras, relíquias e fragmentos; Godot para partículas, shaders, luzes e lógica. VFX realista estilizado, explosões expressivas, rastros, ondas de choque e destruição seletiva. Separar destruição visual de objetos físicos destrutíveis. Evitar deformação de terreno na primeira etapa. Aproveitar assets existentes após verificar licença e compatibilidade. Não comprar pacotes nesta fase. Não presumir conexão direta do ChatGPT com Blender; scripts bpy podem ser executados localmente.

### 10. Arquitetura e ordem de execução
Claude: analisar primeiro o ZIP real, scripts, cenas, saves e dependências. Criar backup/branch. Propor Resources para WeaponMastery, TalentNode, ItemDefinition, BackpackDefinition, RelicDefinition e QuestDefinition; nomes são sugestões, adaptar à arquitetura existente. Separar dados, lógica e UI; usar sinais, IDs estáveis, validação de pré-requisitos e persistência versionada. Se multiplayer existir, autoridade do servidor para XP, talentos, itens e recompensas. Não reescrever combate funcional.

Fase 1: aprovar mockups e implementar somente navegação e Theme. Fase 2: personagem, inventário e mochilas. Fase 3: grafo funcional do arco e migração. Fase 4: demais armas e talentos pessoais. Fase 5: pergaminhos e rastreamento. Fase 6: relíquias, coleção e ascensão. Fase 7: produção de assets e VFX. Testar cada fase antes da próxima: troca de armas, saves, mochila cheia, desbloqueios, efeitos encadeados, recompensas, resoluções e desempenho. Não executar tudo de uma vez. Apresentar arquivos alterados, riscos e testes realizados.

### 11. Estado deste documento
Baseado nas decisões da conversa e nos cinco prints do menu. O HTML anexado foi aberto, mas contém a estrutura de uma página do ChatGPT em carregamento, sem a árvore de referência visível. Os exemplos numéricos, nomes, regiões, capacidades e direção visual são propostas, não decisões finais. Nenhuma alteração no projeto ou teste em Godot/Blender foi realizado nesta etapa.
