class_name Povoador
extends Node
## Cada região nasce só os seus inimigos, e só na primeira vez que o jogador chega perto
## (assim o começo do jogo continua leve). Cidades, anões e terrenos não têm inimigo.

const PERTO := 95.0

## Bando: centro, raio em que acorda e [espécie, nível mín, nível máx, posição].
const BANDOS := {
	"acampamento": {"centro": Vector3(-76, 0, -190), "raio": 15.0, "inimigos": [
		["bandido_espada", 12, 13, Vector3(5, 0, 3)], ["bandido_espada", 12, 14, Vector3(6, 0, -4)],
		["bandido_espada", 13, 14, Vector3(-3, 0, -6)], ["bandido_espada", 13, 15, Vector3(11, 0, 1)],
		["bandido_arco", 12, 14, Vector3(-9, 0, 8)], ["bandido_arco", 13, 14, Vector3(-8, 0, -3)],
		["bandido_arco", 13, 15, Vector3(1, 0, 11)], ["capitao", 16, 16, Vector3(-4, 0, 2)]]},
	"pantano": {"centro": Vector3(60, 0, -178), "raio": 20.0, "inimigos": [
		["sapo", 7, 8, Vector3(-20, 0, 9)], ["sapo", 8, 9, Vector3(18, 0, 14)], ["sapo", 8, 9, Vector3(-4, 0, -19)],
		["espirito_agua", 8, 10, Vector3(23, 0, -7)], ["espirito_agua", 9, 11, Vector3(5, 0, 19)],
		["arvore_ancia", 12, 13, Vector3(26, 0, -22)]]},
	"elfos": {"centro": Vector3(200, 0, -300), "raio": 90.0, "inimigos": [
		["elfo_assassino", 18, 19, Vector3(-40, 0, 62)], ["elfo_arcanista", 18, 20, Vector3(-60, 0, 40)],
		["elfo_assassino", 19, 20, Vector3(40, 0, 55)], ["elfo_assassino", 19, 21, Vector3(-45, 0, 0)],
		["elfo_arcanista", 20, 21, Vector3(48, 0, 22)], ["elfo_assassino", 20, 22, Vector3(-62, 0, -45)],
		["elfo_arcanista", 21, 22, Vector3(-25, 0, -62)], ["elfo_assassino", 21, 23, Vector3(38, 0, -52)],
		["elfo_arcanista", 22, 23, Vector3(45, 0, -15)], ["elfo_assassino", 23, 23, Vector3(58, 0, -28)]]},
	"ogros": {"centro": Vector3(175, 0, -470), "raio": 85.0, "inimigos": [
		["ogro_esmagador", 24, 25, Vector3(-5, 0, 40)], ["ogro_arremessador", 24, 26, Vector3(30, 0, 22)],
		["ogro_esmagador", 25, 27, Vector3(-45, 0, 8)], ["ogro_arremessador", 26, 27, Vector3(-38, 0, -34)],
		["ogro_esmagador", 26, 28, Vector3(32, 0, -32)], ["ogro_arremessador", 27, 29, Vector3(88, 0, 16)],
		["ogro_esmagador", 30, 30, Vector3(80, 0, 0)]]},
	"dragoes": {"centro": Vector3(-55, 0, -575), "raio": 90.0, "inimigos": [
		["dragao_fogo", 32, 32, Vector3(-75, 0, 40)], ["dragao_gelo", 34, 34, Vector3(-75, 0, -50)],
		["dragao_raio", 36, 36, Vector3(75, 0, -50)], ["dragao_veneno", 38, 38, Vector3(75, 0, 40)]]},
}

var jogador: Jogador
var _nascidos := {}


func _process(_delta: float) -> void:
	if jogador == null:
		return
	for id: String in BANDOS:
		if _nascidos.has(id):
			continue
		var bando: Dictionary = BANDOS[id]
		var plano: Vector3 = jogador.global_position - bando["centro"]
		if Vector2(plano.x, plano.z).length() < PERTO + bando["raio"]:
			nascer(id)


func nascer(id: String) -> void:
	_nascidos[id] = true
	var bando: Dictionary = BANDOS[id]
	for i: Array in bando["inimigos"]:
		criar(get_parent(), jogador, i[0], randi_range(i[1], i[2]), bando["centro"] + i[3] + Vector3(0, 0.05, 0))


## Um inimigo no mundo, com a chance de vir abençoado ou amaldiçoado.
static func criar(pai: Node, quem: Jogador, especie: String, nivel: int, onde: Vector3, abencoar := true) -> Monstro:
	var m := Monstro.new()
	m.id_especie = especie
	m.jogador = quem
	m.nivel = nivel
	m.position = onde
	m.renasce_em = 150.0 if Especies.achar(especie)["papel"] == "chefe" else 70.0
	pai.add_child(m)
	if abencoar:
		Divindades.sortear(m, Especies.achar(especie)["magico"])
	return m
