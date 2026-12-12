# Organização do projeto: uma coisa, um lugar

Regra do José (12/12/2026), **vale pra todo assistente** (Claude Code, Claude no chat, qualquer outro): tudo que for feito tem uma pasta própria
do assunto. Cidade é uma pasta. Mapa é outra. Interface é outra. Nada de arquivo solto, nada de assunto misturado.
**Antes de criar ou mexer em qualquer coisa: ache a pasta do assunto. Se não existe, crie a pasta (com um `LEIA-ME.md`) e anote no `docs/CONTROLE.md`.**

## Quem faz o quê (pra um não pisar no outro)
| | Claude Code (no computador do José) | Claude no chat |
| --- | --- | --- |
| Faz | código Godot, cenas, testes, scripts do Blender, importar e ligar no jogo, fotos de conferência, commit e push | conceito e desenho, pesquisa (animações, referências), textos, nomes, história, estudo de animação, prompts |
| Entrega em | `scripts/`, `assets/`, `tests/`, `tools/` | **`entregas/<assunto>/`** (caixa de entrada, o Godot não importa) e `docs/<assunto>/` |
| Nunca | desfazer o que o outro decidiu sem avisar | mexer direto em `scripts/` ou `assets/` (manda pra `entregas/`) |
O Claude Code pega o que está em `entregas/`, integra no jogo, move o arquivo pro lugar certo e registra no `docs/CONTROLE.md`.

## As pastas
```
docs/                      texto, decisões, conceito, desenho de referência (o Godot não importa)
  ORGANIZACAO.md  CONTROLE.md
  jogo/                    visão do jogo, auditoria e plano, motor
  mapa/                    o mapa do mundo
  cidades/<cidade>/        UMA PASTA POR CIDADE: ficha.md (lugar, gente, missões, estilo) e desenhos/ (conceitos e prints)
  masmorras/               D01 a D08, guildas, licenças
  inimigos/                bestiário, níveis, modelos
  armas-e-classes/         famílias de arma, classes, maestria
  itens/                   raridades, poderes, texturas, forja
  efeitos/                 efeitos visuais e VFX
  interface/               Tab, HUD, tema, tooltips (diretriz do José)
  animacoes/               estudo e plano de animação (o chat escreve aqui)
  assets/                  onde conseguir e licenças
  v2/                      o pacote que o José mandou do Drive (não mexer, é fonte)
entregas/                  caixa de entrada: o que sai do chat, em subpastas por assunto (ex.: entregas/animacoes/, entregas/cidades/ironford/)
assets/                    o que ENTRA no jogo (modelos GLB, texturas, sons, ícones)
  cidades/<cidade>/        modelos e texturas próprias de cada cidade
  3d/armas, 3d/inimigos, 3d/heroi, 3d/natureza, 3d/construcao ...   (o que já existe)
  interface/               ícones e molduras
scripts/<assunto>/         código (mundo/, mundo/regioes/<lugar>.gd, mundo/masmorras/, jogador/, inimigos/, interface/, itens/, dev/ ...)
tools/                     geradores e auditoria (tools/blender/ pro Blender)
tests/                     testes
```

## Regras curtas
1. **Cidade = pasta.** Oakhaven, Ironford, Mistwatch e Montanhas dos Anões têm cada uma `docs/cidades/<cidade>/` (ficha + desenhos) e, quando tiver arte
   própria pro jogo, `assets/cidades/<cidade>/`. Cidade nova = pasta nova nos dois lugares. O código de cada lugar fica em `scripts/mundo/regioes/<lugar>.gd`.
2. **Desenho e conceito** ficam em `docs/<assunto>/.../desenhos/`. O que vai pro jogo (GLB, PNG final) fica em `assets/`. Nunca o mesmo arquivo nos dois.
3. **Nome do arquivo diz o assunto e a versão** (`ironford_taverna_conceito_v2.png`). Sem "novo", "final", "copia".
4. **Nada de ZIP, rascunho ou captura de tela no repositório** (o Git guarda o histórico). Capturas vão pra `screenshots/` (fora do Git).
5. **Mudou de lugar, atualiza a referência** e roda `python tools/auditar_projeto.py --verificar` (tem de dar 0 problemas).
6. **Toda entrega, de quem for, entra no `docs/CONTROLE.md`** (data, quem, assunto, pasta, o que é).
7. Dúvida sobre onde guardar? Pergunta pro José em vez de inventar uma pasta nova.
