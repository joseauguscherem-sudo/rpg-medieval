class_name Classes
## A arma é a família; cada família tem caminhos (ver docs/arvore-de-classes.md).
## [id, nome, arma, maestria da família que libera, já dá pra jogar]
const CAMINHOS := {
	"cajado": [["elemental", "Elemental", "Quatro Ventos", 1, true], ["glacial", "Glacial", "Cetro da Geada", 8, true],
		["piromante", "Piromante", "Cajado do Vulcão", 8, false], ["umbramante", "Umbramante", "Cajado do Eclipse", 16, false],
		["necromante", "Necromante", "Cetro do Ossário", 16, false], ["guardiao", "Guardião Ancestral", "Bastão da Vigília", 16, false],
		["trovoante", "Trovoante", "Bastão do Trovão", 24, false], ["cronomante", "Cronomante", "Ampulheta do Tempo", 24, false]],
	"arco": [["arqueiro", "Arqueiro", "arco de caça", 1, true], ["franco", "Franco-atirador", "arco longo", 8, false],
		["besteiro", "Besteiro", "besta", 8, false], ["feras", "Caçador de Feras", "arco de rastreio", 16, false],
		["polvora", "Caçador de Pólvora", "mosquete", 16, false], ["druida", "Arqueiro Druida", "arco de galho vivo", 24, false]],
	"adaga": [["assassino", "Assassino", "adagas curtas", 1, true], ["bandido", "Bandido", "adagas duplas", 8, false],
		["venenista", "Venenista", "adaga envenenada", 8, false], ["tecelao", "Tecelão", "lâmina e fios", 16, false],
		["sombras", "Mestre das Sombras", "adaga umbral", 16, false], ["demonio", "Demônio da Noite", "correntes", 24, false]],
	"espada": [["guerreiro", "Guerreiro", "espada curta", 1, true], ["duelista", "Duelista", "florete", 8, false],
		["escudo", "Porta-Escudo", "espada e escudo", 8, false], ["machado", "Machadeiro", "machado", 8, false],
		["dupla", "Esgrimista Duplo", "duas espadas", 16, false], ["bastiao", "Bastião", "escudo pesado", 16, false],
		["lanca", "Lanceiro", "lança", 16, false], ["martelo", "Quebra-Cerco", "martelo", 16, false],
		["campeao", "Campeão", "espada longa", 24, false], ["juramentado", "Guardião Juramentado", "maça e escudo", 24, false]],
}

## Q, E, F, R, Shift dos caminhos que não são o inicial.
const HABILIDADES := {
	"glacial": [["Linha de espinhos", "Espinhos de gelo correm à frente e deixam lento."],
		["Barreira de gelo", "Ergue uma parede que bloqueia por 6 s."],
		["Estilhaçar", "Explode as tuas barreiras e os inimigos congelados."],
		["Prisão glacial", "Congela tudo num círculo grande no ponto mirado."],
		["Patins de gelo", "Desliza rápido numa trilha de gelo, com curva limitada."]],
}


static func achar(familia: String, id: String) -> Array:
	for c: Array in CAMINHOS[familia]:
		if c[0] == id:
			return c
	return CAMINHOS[familia][0]


static func disponiveis(familia: String, maestria: int) -> Array:
	return CAMINHOS[familia].filter(func(c): return c[4] and maestria >= c[3])
