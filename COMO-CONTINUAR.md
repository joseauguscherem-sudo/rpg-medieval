# Como continuar o jogo sem o Claude

## Jogar e testar (sem nenhuma IA)
Dê dois cliques:
- **JOGAR.bat** abre o jogo.
- **EDITAR.bat** abre o editor da Godot.
- **TESTAR.bat** confere se está tudo funcionando (tem de aparecer "0 falha(s)").

## Continuar com outra IA
1. Abra o **VS Code** e vá em **Arquivo → Abrir Pasta → Área de Trabalho → rpg**.
2. Escolha uma ferramenta:
   - **GitHub Copilot** (já aparece instalado no teu PC): abra o chat dele no modo agente.
   - **Codex** (da conta do ChatGPT; há uso no plano grátis).
   - **Antigravity** (do Google, tem cota grátis semanal).
3. Escreva: *"Leia o AGENTS.md e a docs/lista-melhorias.md. Quero fazer: ..."*
4. No fim de cada mudança, peça: *"Rode os testes e me mostre uma foto do jogo."*

Os limites grátis mudam com frequência; confira no site de cada um.

## Se algo quebrar (voltar atrás)
O projeto tem histórico de versões (git). Peça pra IA: *"desfaça as mudanças e volte pra última versão que funcionava"*.
Antes de mexer muito, peça: *"salve uma versão com o git"*.

## Quando voltar pro Claude Code
Abra a pasta `rpg` e diga "continua o RPG". Ele lê o AGENTS.md.

## O que não vai junto automaticamente
- O **PixelLab** (gerar desenhos) precisa ser configurado em cada ferramenta nova, com a tua chave.
  A chave não está em nenhum arquivo do projeto. Como ela apareceu numa conversa, gere uma nova no site quando puder.

## Salvar no GitHub
Dois cliques em `SALVAR-NO-GITHUB.bat` (cria um repositório privado na primeira vez).
O que falta fazer está em `docs/pedidos-pendentes.md`.
