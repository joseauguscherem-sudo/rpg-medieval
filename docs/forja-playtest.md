# Teste privado da Forja

Base do GitHub: `32141dc7b81b114d74abe476743ef06f8cded639`, com árvore de classes e Mago Glacial.

## Abrir no Godot

Importa o `project.godot` na versão 4.7.2 e usa F6 na cena principal ou F5 para jogar a campanha. No primeiro mapa, o armeiro e os monstros distribuem só comuns e incomuns iniciais. Os caminhos jogáveis continuam os quatro originais e o Mago Glacial. O catálogo já carrega os modelos e os requisitos dos ramos futuros.

Para começar com as peças mágicas equipadas, executa `TESTAR-FORJA.bat` se o Godot estiver no mesmo local do projeto original ou no PATH. Também funciona pelo terminal com `godot --path . -- --forja`. Esse teste começa no nível 36, com maestria de espada 16, sem gravar progresso. A campanha usa o mesmo save de sempre: a junção na `master` tirou a pasta separada do teste, senão o progresso do José sumia (o modo `--forja` já não grava nada).

- **Tab** abre a ficha. Passa o mouse sobre uma peça para ler seus requisitos e seu poder. Clica numa peça equipada para guardá-la.
- **Alt** aciona a esquiva comum. Com a bota pronta, o intervalo dessa esquiva cai para 0,25 s. A bota leva 15 s para recarregar.
- **F** prepara a guarda da espada. Com o escudo equipado, cada bloqueio físico tem chance de preparar os touros. Acerta um ataque básico dentro de 5 s para soltá-los.
- **Elmo** pode reduzir um golpe físico direto recebido durante um ataque de espada ou adaga. A recarga aparece na tela. Efeitos periódicos ficam fora do gatilho.

O escudo volta para a mochila ao equipar uma arma incompatível. Os três efeitos são hipóteses de balanceamento. O projeto mantém o teto atual de nível 50. O loot avançado precisa de regiões ou recompensas próprias antes de entrar na campanha.

## Arquivos

`data/forja/catalogo.json` tem os 68 itens do catálogo e três protótipos. As peças de arma reservadas já têm arte, enquanto seus kits continuam vinculados à futura implementação de cada caminho. Os oito cajados ficam em `assets/3d/cajados/`. O Elemental e o Glacial já carregam as malhas GLB automaticamente. Os 24 ícones do Quaternius são CC0. Confira a procedência em `assets/3d/LICENCAS.txt`.
