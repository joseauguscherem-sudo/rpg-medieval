class_name Classes
## A arma é a família; cada família tem caminhos (ver docs/armas-e-classes/arvore-de-classes.md).
## [id, nome, arma, tier (maestria sugerida no desenho), já dá pra jogar]
const CAMINHOS := {
	"cajado": [["elemental", "Elemental", "Quatro Ventos", 1, true], ["glacial", "Glacial", "Cetro da Geada", 8, true],
		["piromante", "Piromante", "Cajado do Vulcão", 8, true], ["umbramante", "Umbramante", "Cajado do Eclipse", 16, false],
		["necromante", "Necromante", "Cetro do Ossário", 16, false], ["guardiao", "Guardião Ancestral", "Bastão da Vigília", 16, false],
		["trovoante", "Trovoante", "Bastão do Trovão", 24, false], ["cronomante", "Cronomante", "Ampulheta do Tempo", 24, false]],
	"arco": [["arqueiro", "Arqueiro", "arco de caça", 1, true], ["franco", "Franco-atirador", "arco longo", 8, true],
		["besteiro", "Besteiro", "besta", 8, true], ["feras", "Caçador de Feras", "arco de rastreio", 16, false],
		["polvora", "Caçador de Pólvora", "mosquete", 16, false], ["druida", "Arqueiro Druida", "arco de galho vivo", 24, false]],
	"adaga": [["assassino", "Assassino", "adagas curtas", 1, true], ["bandido", "Bandido", "adagas duplas", 8, true],
		["venenista", "Venenista", "adaga envenenada", 8, true], ["tecelao", "Tecelão", "lâmina e fios", 16, false],
		["sombras", "Mestre das Sombras", "adaga umbral", 16, false], ["demonio", "Demônio da Noite", "correntes", 24, false]],
	"espada": [["guerreiro", "Guerreiro", "espada curta", 1, true], ["duelista", "Duelista", "florete", 8, true],
		["escudo", "Porta-Escudo", "espada e escudo", 8, true], ["machado", "Machadeiro", "machado", 8, false],
		["dupla", "Esgrimista Duplo", "duas espadas", 16, false], ["bastiao", "Bastião", "escudo pesado", 16, false],
		["lanca", "Lanceiro", "lança", 16, false], ["martelo", "Quebra-Cerco", "martelo", 16, false],
		["campeao", "Campeão", "espada longa", 24, false], ["juramentado", "Guardião Juramentado", "maça e escudo", 24, false]],
}

## Q, E, F, R, Shift dos caminhos que não são o inicial.
const HABILIDADES := {
	"glacial": [["Chuva de espinhos", "Espinhos de gelo caem do céu no ponto mirado e deixam lento."],
		["Lança de gelo", "Voa longe e atravessa todos os inimigos em linha."],
		["Nevasca", "Tempestade de neve no ponto mirado: dói, atrasa e congela quem fica dentro."],
		["Cometa de gelo", "Um bloco gigante despenca do céu e congela a área."],
		["Patins de gelo", "Desliza rápido numa trilha de gelo, com curva limitada."]],
	"duelista": [["Finta", "Salta no alvo mirado (até 10 m), espeta e marca: ele apanha 25% a mais por 6 s."],
		["Aparo", "Por 1,2 s o próximo golpe não te acerta, atordoa quem bateu e tu revidas."],
		["Revanche", "Cinco estocadas à frente; cada uma que acerta recupera vida."],
		["Três estocadas", "Ult: no alvo mirado, três golpes sem poder ser ferido. Mais forte em quem está quase caindo."],
		["Passo lateral", "Passo curto e rápido; o golpe seguinte bate 50% mais."]],
	"escudo": [["Golpe de escudo", "Pancada à frente que empurra e atordoa por 2 s."],
		["Guarda alta", "Firma o escudo por 2 s, leva 10% do dano e devolve o resto numa explosão."],
		["Juramento", "Círculo de 8 s: dentro dele tu leva 40% menos dano e recupera vida."],
		["Avanço de muralha", "Ult: investida de 12 m que arrasta, machuca e atordoa quem estiver na frente."],
		["Marcha protegida", "Liga e desliga: anda devagar e leva 70% menos dano de frente."]],
	"bandido": [["Finta", "Vai pras costas do alvo, atordoa e marca (+30% de dano)."],
		["Corte cruzado", "Corte em X, forte, que deixa sangrando."],
		["Poeira nos olhos", "Cega e para os inimigos à frente por 2,5 s; tu fica mais rápido."],
		["Desarme", "Ult: sequência de cortes que termina deixando os inimigos sem atacar por 4 s."],
		["Pela lateral", "Passa correndo através do inimigo."]],
	"venenista": [["Dardo lento", "Lâmina arremessada que dosa e atrasa."],
		["Dose corrosiva", "Golpe com 3 doses; o alvo corroído apanha 20% a mais."],
		["Nuvem tóxica", "Espalha as doses: todos em volta ficam como o mais envenenado, e mais duas."],
		["Colheita", "Ult: estoura todas as doses por perto. Quanto mais dose, maior o dano."],
		["Esquiva venenosa", "Rola e deixa uma poça que envenena quem pisar."]],
	"franco": [["Flecha perfurante", "Atravessa todos os inimigos em linha."],
		["Marca do caçador", "Marca o alvo mirado: ele apanha 40% a mais por 10 s."],
		["Cobertura", "Saraivada num ponto, que machuca e atrasa."],
		["Disparo de linha", "Ult: um tiro gigante que atravessa tudo no caminho."],
		["Firmar os pés", "6 s com zoom e tiro sempre firme (bem mais forte e atravessando); quase não anda."]],
	"besteiro": [["Virote pesado", "Virote que empurra longe e atordoa."],
		["Manivela", "Recarrega na hora e fica 6 s recarregando rápido."],
		["Armadilha", "Deixa no ponto mirado (até 3); quem pisar leva dano e fica preso."],
		["Três virotes", "Ult: três virotes que explodem."],
		["Passo lateral", "Sai do caminho sem perder a recarga."]],
	"piromante": [["Serpente de fogo", "Uma linha de fogo corre 17 m pelo chão e põe fogo."],
		["Poça de magma", "Lava no ponto mirado por 6 s: queima e atrasa."],
		["Consumir chamas", "Estoura quem está queimando perto da mira. Quanto mais fogo, mais forte."],
		["Erupção", "Ult: três círculos de lava que se abrem um depois do outro."],
		["Rastro quente", "Impulso pra frente que deixa o chão em chamas."]],
}

## Uma linha sobre cada subclasse, pra aba Maestria.
const RESUMO := {
	"elemental": "Gelo, fogo e vento; voa na nuvem.",
	"glacial": "Controle: espinhos, nevasca e cometa, tudo de longe.",
	"piromante": "Dano em área: põe fogo e depois estoura.",
	"arqueiro": "Flechas, veneno e chuva; rola e pula duas vezes.",
	"franco": "Tiro de longe: parado ele bate muito mais.",
	"besteiro": "Virote forte, recarga, armadilhas e explosões.",
	"assassino": "Emboscada, veneno e clones; salto sombrio.",
	"bandido": "Briga suja: atordoa, desarma e castiga quem está sozinho.",
	"venenista": "Acumula doses e depois estoura todas.",
	"guerreiro": "Corte amplo, guarda e ruptura.",
	"duelista": "Um alvo por vez: aparo, marca e estocadas que curam.",
	"escudo": "O que aguenta: bloqueia, atordoa e avança.",
}


static func achar(familia: String, id: String) -> Array:
	for c: Array in CAMINHOS[familia]:
		if c[0] == id:
			return c
	return CAMINHOS[familia][0]


