# Arena de desenvolvimento — especificação
## MVP
Cena separada (nome e caminho adaptados ao projeto), chão simples, boneco de treino, ponto de spawn, menu DEV, seleção de item/habilidade/inimigo, reset. Acesso apenas em build de desenvolvimento ou flag explícita; não expor em release. Usar estado de teste isolado, sem XP, loot, conquistas ou gravação no save da campanha. Ao sair, restaurar estado anterior. Não depender de mapa principal.
## Setores posteriores
Arsenal e estúdio (equipamentos, câmera, iluminação); combate (inimigos e bosses); magia (área ampla com marcações de distância); destruição (caixas, pedras, árvores e paredes preparadas); desempenho (ondas de inimigos e efeitos simultâneos).
## Controles
Selecionar item por ID, raridade, nível 1–150, maestria configurável (80 provisório), atributos, habilidade e alvo; invocar quantidade limitada de inimigos, selecionar nível e fase de boss; vida infinita, cooldown zero, congelar IA, hitboxes, dano, status, horário, clima, velocidade 0,25–2x, reset e limpar efeitos. Registrar dano, DPS, FPS, tempo de quadro, contagem de inimigos e corpos físicos. Limites de spawn e confirmação para testes pesados. Reutilizar sistemas reais de combate, não simulações desconectadas.
## Testes de aceite
Entrar/sair sem modificar save; equipar e trocar item; spawn e reset sem órfãos; verificar dano apenas na janela ativa; testar animação e VFX de vários ângulos; destruir objetos preparados e restaurá-los; medir desempenho com configuração registrada; confirmar menu DEV inacessível na release. Registrar evidências e falhas. Não considerar implementado até executar na Godot.
