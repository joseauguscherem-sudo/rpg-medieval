# entregas/inimigos — modelos gerados fora (imagem-para-3D) para os monstros

Aqui entra o **modelo 3D bonito** de cada monstro, gerado fora do jogo a partir da prancha do bestiário. Quem integra é o Claude Code
(`tools/blender/integrar_modelo.py`). Veja também `entregas/README.md` e `docs/ORGANIZACAO.md`.

## Por que assim
Os modelos que o Claude Code faz por código (Blender, formas simples) não chegam na qualidade das pranchas. Uma ferramenta de
imagem-para-3D chega muito mais perto. O que ela não faz é esqueleto e animação: isso o Claude Code já tem (os monstros atuais servem de
"doador": esqueleto, clipes e pesos de pele). O script copia os pesos do doador pro modelo novo e exporta o GLB animado.

## O que gerar
1. Pegar a prancha (`docs/inimigos/bestiario-pranchas/NN-nome.jpg`; os originais de 1536x1024 estão nos zips "Bestiário 1/2/3").
2. Recortar só o personagem grande da frente, de preferência em pose neutra, fundo liso, sem o desenho de perfil ao lado.
3. Gerar em imagem-para-3D **com textura** e exportar **GLB**: um objeto só, 10 a 40 mil triângulos, olhando pra frente.
4. Salvar aqui com o id do monstro: `sapo.glb`, `lobo.glb`, `lobisomem.glb`, `dragao_fogo.glb`, `dragao_gelo.glb`, `dragao_raio.glb`,
   `dragao_veneno.glb`, `ignarok.glb`, `espirito_agua.glb`, `arvore_ancia.glb`, `salamandra.glb`, `elfo_assassino.glb`, `elfo_arcanista.glb`,
   `cultista.glb`, `ogro_esmagador.glb`, `ogro_arremessador.glb`, `brasa_bruto.glb`, `bandido_espada.glb`, `bandido_arco.glb`,
   `bandido_escudo.glb`, `capitao.glb`.

## Doadores (quem empresta esqueleto e animação)
| Monstro | Doador | Observação |
| --- | --- | --- |
| Lobo e variantes (Alfa, Geada, Peçonha, Trovão) | `lobo` | clipes que o jogo usa já prontos |
| Dragões e Ignarok | `dragao_fogo`, `dragao_gelo`, `dragao_raio`, `dragao_veneno`, `dragao_ignarok` | asas e cauda mexem |
| Javali, Cervo, Urso, Roedor, Corvo | o próprio nome | |
| Sapo, Salamandra | `assets/3d/inimigos/sapo/sapo.glb` (o antigo, com os clipes Frog_*) | caminho do arquivo |
| Humanoides (bandidos, elfos, cultista, lenhador, ogros, espírito) | `ogro_arremessador` (magro), `ogro_esmagador`, `brutamontes` | `sem_anim=1`: o jogo usa as animações do herói |
| Lobisomem, Árvore Anciã | ainda sem doador pronto | a fazer (a Árvore é FBX) |

## Comando (o Claude Code roda)
```
blender --background --python tools/blender/integrar_modelo.py -- entregas/inimigos/sapo.glb <doador> assets/3d/inimigos/sapo/sapo_bestiario.glb [giro=0] [sem_anim=1]
```
Depois liga o GLB na espécie (`scripts/inimigos/especies.gd`), confere em foto na Arena (F12) e roda a suíte de testes.

## Limites (honestos)
- A forma do modelo novo precisa lembrar a do doador (quadrúpede com quadrúpede, humanoide com humanoide). Asas, caudas e pescoços muito
  diferentes podem esticar estranho: aí se ajusta o doador.
- A animação é a do doador (feita por código); a animação de verdade vem do chat/Atlas depois, no mesmo esqueleto.
- **Licença:** pra jogo vendido na Steam, os planos pagos do Meshy e do Tripo dizem permitir uso comercial; os planos grátis têm
  restrições (CC BY com crédito, ou modelos públicos) e as fontes divergem, então confira os termos atuais antes de usar. A Steam
  também pede que o desenvolvedor declare conteúdo gerado por IA na página do jogo (confira as regras atuais). Nada foi comprado.

## Automático pela API do Meshy (opcional)
`tools/meshy/recortar.py` já separou o personagem principal de cada prancha em `entregas/inimigos/recortes/<id>.jpg`.
`tools/meshy/gerar.py` manda cada recorte pro Meshy (API v2, imagem-para-3D com textura PBR 2K, ~30 créditos por modelo), espera ficar pronto
e baixa o GLB em `entregas/inimigos/<id>.glb`. A chave vem **só** da variável de ambiente `MESHY_API_KEY` (nunca em arquivo; apague a chave no
site do Meshy quando terminar). Começa por um monstro de teste, mostra o resultado, e só então o resto, com teto de créditos (`--max-creditos`).
Depois cada GLB passa por `tools/blender/integrar_modelo.py`.
