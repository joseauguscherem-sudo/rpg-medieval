class_name Maestria
## Pontos de evolução por arma: cada nível da arma dá 1 ponto. A trilha tem 5 passos em ordem;
## completando, abrem as duas subclasses (ver classes.gd). Tudo na aba Maestria do Tab.

const PASSOS := 5

## Passo: [nome, o que faz, bônus, habilidade que libera]. Nos passos que liberam habilidade,
## o nome mostrado é o da habilidade do caminho atual.
const TRILHAS := {
	"espada": {"tema": "Resistência e golpe firme", "passos": [
		["Pele de ferro", "+20 de vida", {"vida": 20.0}, ""],
		["", "", {}, "prender"],
		["Golpe firme", "+8% de dano", {"dano": 0.08}, ""],
		["", "", {}, "veneno"],
		["", "", {}, "chuva"],
	]},
	"adaga": {"tema": "Velocidade e golpe crítico", "passos": [
		["Mão leve", "+6% de golpe crítico", {"critico": 0.06}, ""],
		["", "", {}, "prender"],
		["Passo rápido", "+8% de velocidade", {"velocidade": 0.08}, ""],
		["", "", {}, "veneno"],
		["", "", {}, "chuva"],
	]},
	"arco": {"tema": "Agilidade e tiro de longe", "passos": [
		["Olho de longe", "+12% de dano da flecha a mais de 12 m", {"longe": 0.12}, ""],
		["", "", {}, "prender"],
		["Pés leves", "+8% de velocidade", {"velocidade": 0.08}, ""],
		["", "", {}, "veneno"],
		["", "", {}, "chuva"],
	]},
	"cajado": {"tema": "Magia de média e longa distância", "passos": [
		["Mente afiada", "+8% de dano", {"dano": 0.08}, ""],
		["", "", {}, "prender"],
		["Concentração", "as magias voltam 15% mais rápido", {"recarga": 0.15}, ""],
		["", "", {}, "veneno"],
		["", "", {}, "chuva"],
	]},
}


## Soma do bônus "chave" nos primeiros "feitos" passos da trilha da arma.
static func bonus(arma: String, feitos: int, chave: String) -> float:
	var total := 0.0
	var passos: Array = TRILHAS[arma]["passos"]
	for i in mini(feitos, passos.size()):
		total += passos[i][2].get(chave, 0.0)
	return total


## As duas subclasses que a trilha completa abre.
static func subclasses(arma: String) -> Array:
	return Classes.CAMINHOS[arma].slice(1, 3)
