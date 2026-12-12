# Guildas e masmorras (rascunho pra aprovar)

> **Atualização (12/12, depois do pacote V2 do José):** as masmorras agora são as **D01 a D08** de `docs/v2/mapa-e-dungeons.md`
> (Toca dos Lobos, Galeria de Mistwatch, Raízes dos Elfos Negros, Galerias da Cratera, Passagem da Geleira, Pedreira dos Ogros,
> Galeria do Charco, Abóbada das Tempestades). Só a D01 está pronta (`scripts/mundo/masmorras/`); as outras são pontos reservados.
> A entrada fica no mapa e o interior é uma cena isolada. **Ainda sem resposta dele:** os nomes das guildas e qual guilda cuida de qual
> masmorra (o documento dele não fala de guildas), e se os guardas são poucos e fortes ou muitos e fracos. A regra "entrar sem licença
> da guilda = ser caçado" só entra depois disso.

Pedido do José (12/12): baú qualquer um abre (**já feito**: a licença de baú saiu). A licença passa a servir pra **masmorra**:
- A masmorra é cuidada por uma **guilda**. Quem tem a licença daquela guilda entra em paz.
- Quem não tem pode entrar, mas é **caçado** pelos guardas da guilda e pelos monstros.
- Várias guildas; cada uma cuida de alguns lugares.

## O que já está no jogo
- `itens/licencas.gd`: só a **Licença de Caçador** (Guilda dos Caçadores de Oakhaven, 150 moedas, nível 3), vendida pela Iara.
- Falta: as masmorras e a regra de entrada.

## Proposta de guildas (ajustar à vontade)
| Guilda | Sede | Licença | Masmorras que cuida | Estilo |
| --- | --- | --- | --- | --- |
| Guilda dos Caçadores | Oakhaven (Iara) | Caçador | Toca dos Lobos, Acampamento dos Bandidos, Terras dos Ogros | caça: lobos, bandidos, ogros |
| Ordem do Ferro | Ironford | Soldado do Ferro | Forja subterrânea e minas dos anões, quartel velho | guerra e minério |
| Círculo da Névoa | Mistwatch | Arcana | Templo dos elfos negros, santuário da névoa, torres flutuantes | magia e segredos |
| Pacto das Brasas | Montanhas dos Anões | Domador | Caverna e ruínas dos dragões | o fim do jogo |

## Regras propostas
1. **Entrada**: cada masmorra tem uma porta com a guilda dona. Com a licença: porta abre, guardas amigáveis, entrada livre. Sem a licença: porta abre do mesmo jeito, mas o personagem fica **Procurado** naquela masmorra.
2. **Procurado**: os guardas da guilda (inimigos novos, com o visual de soldado da guilda) nascem na entrada e perseguem; os monstros da masmorra ficam mais alertas. Sair da masmorra tira o "Procurado" depois de uns segundos.
3. **Licença**: comprada na sede da guilda (nível mínimo e preço crescente: 150, 400, 900, 2500). Uma guilda pode pedir missão em vez de moedas na licença mais cara.
4. **Recompensa**: baús melhores e chefe próprio em cada masmorra; a Guilda dos Caçadores paga por cabeça de monstro (missão de caça diária).
5. **Co-op**: licença é por jogador; amigo sem licença que entra junto atrai os guardas pro grupo.

## O que preciso do José
1. Os nomes e os lugares das guildas acima servem? Quer mais alguma (ladrões, mercadores)?
2. As masmorras: aproveito as regiões que já existem no mapa (toca, templo, caverna dos dragões) com portão e interior, ou prefere masmorras novas só de interior (escadas, salas, chefe)?
3. O "caçado": guardas fortes e poucos (pra dar medo) ou muitos e fracos?
