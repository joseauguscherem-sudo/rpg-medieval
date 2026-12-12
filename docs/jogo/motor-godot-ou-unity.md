# Trocar o Godot pelo Unity? (12/12/2026)

O José viu vídeos dizendo que o Unity "escuta mais a IA" e é melhor pra animação, e pediu pra ver se vale
trocar, se é grátis e, se der, levar o jogo pra lá. **Não instalei nada.** A pesquisa na web foi cancelada
por ele; o que está abaixo vem do que eu já sei e da experiência neste projeto. Números de licença do
Unity merecem conferência no site oficial antes de qualquer decisão.

## Resposta curta
Ficar no Godot. Trocar custaria semanas e não resolveria nenhum dos problemas que ele apontou.

## Por quê
- **Custo.** ~20 mil linhas de GDScript, todos os shaders, a interface e os 359 testes teriam de ser
  reescritos em C# (outra linguagem, outro motor). Os modelos (glTF) passam, o resto não.
- **Ganho.** Nenhum dos problemas do jogo é do motor: pouca habilidade no começo, inimigos parecidos,
  falta de animação própria, de montaria e de baús. São conteúdo e desenho. Seriam os mesmos no Unity.
- **Animação.** O motor não é o limite; são os arquivos de animação. Os dois motores importam os mesmos
  arquivos (glTF, FBX, Mixamo). Os pacotes grátis da Quaternius (como a UAL 2, que já está aqui) valem nos dois.
- **Fluxo com IA.** O Godot é um executável de ~100 MB, roda sem janela, tira foto da tela e roda os testes
  tudo pela linha de comando; as cenas são texto. É por isso que consigo conferir o que faço (359 verificações
  automáticas, fotos de cada lugar). O Unity precisa do Editor (vários GB) aberto, de login numa conta Unity
  para ativar a licença (isso só ele pode fazer) e boa parte da configuração é feita em janelas.
  Existem ferramentas da comunidade que ligam IA ao Unity, mas acrescentam peças que podem quebrar.
- **Preço.** Godot é grátis pra sempre (licença MIT, sem limite de faturamento). O Unity Personal é grátis
  abaixo de um teto de faturamento (conferir o valor atual) e as ferramentas de IA do Unity, pelo que sei,
  gastam créditos pagos. O AGENTS.md pede pra perguntar antes de gastar.

## Quando valeria reconsiderar
Se um dia precisarmos de algo que o Godot não faz bem (console, rede muito grande, uma ferramenta que só existe
no Unity). Aí dá pra fazer um protótipo pequeno (uma sala) pra comparar, e os documentos de desenho passam
direto. Nada do que está em `docs/` depende do motor.
