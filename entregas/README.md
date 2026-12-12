# Caixa de entrada (`entregas/`)

Aqui o **Claude do chat** (ou qualquer assistente que não mexe no código) deixa o que produziu. O Godot **não importa** esta pasta (tem `.gdignore`).
O **Claude Code** pega, integra no jogo, move o arquivo pro lugar certo (`assets/`, `docs/`) e marca "integrado" no `docs/CONTROLE.md`.

- Uma subpasta por assunto: `entregas/animacoes/`, `entregas/cidades/ironford/`, `entregas/interface/`, `entregas/inimigos/`...
- Cada entrega vem com um `LEIA-ME.md` curto dizendo: o que é, pra onde vai, o que falta.
- Nome de arquivo com assunto e versão (`ironford_taverna_conceito_v2.png`).
- Não coloque aqui nada que já esteja em uso no jogo.
