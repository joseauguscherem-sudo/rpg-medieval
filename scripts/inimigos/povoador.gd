class_name Povoador
extends Node
## Cada região nasce só os seus inimigos, e só na primeira vez que o jogador chega perto
## (assim o começo do jogo continua leve). Cidades, anões e terrenos não têm inimigo.

const PERTO := 95.0

## Bando: centro, raio em que acorda e [espécie, nível mín, nível máx, posição].
const BANDOS := {
	"acampamento": {"centro": Vector3(-238, 0, 172), "raio": 18.0, "inimigos": [
		["bandido_espada", 12, 13, Vector3(5, 0, -4)], ["bandido_espada", 12, 14, Vector3(7, 0, 7)],
		["bandido_espada", 13, 14, Vector3(-2, 0, -10)], ["bandido_espada", 13, 15, Vector3(10, 0, 0)],
		["bandido_arco", 12, 14, Vector3(-4, 0, 9)], ["bandido_arco", 13, 14, Vector3(-4, 0, -4)],
		["bandido_arco", 13, 15, Vector3(3, 0, 13)], ["capitao", 16, 16, Vector3(1, 0, 2)]]},
	"estrada_velha": {"centro": Vector3(-156, 0, -104), "raio": 10.0, "inimigos": [
		["bandido_espada", 10, 11, Vector3(2, 0, 2)], ["bandido_arco", 10, 11, Vector3(-3, 0, -1)]]},
	# o brejo fica do lado da vila; as poças rasas dele são em (104,-32), (100,10) e (120,-56), longe da água funda do lago
	"pantano": {"centro": Vector3(104, 0, -18), "raio": 40.0, "inimigos": [
		["sapo", 7, 8, Vector3(0, 0, -16)], ["sapo", 8, 9, Vector3(-4, 0, 28)], ["sapo", 8, 9, Vector3(4, 0, -8)],
		["espirito_agua", 8, 10, Vector3(-4, 0, -12)], ["espirito_agua", 9, 11, Vector3(-4, 0, 32)],
		["arvore_ancia", 12, 13, Vector3(-12, 0, 2)]]},
	"elfos": {"centro": Vector3(270, 0, -208), "raio": 95.0, "inimigos": [
		["elfo_assassino", 18, 19, Vector3(-52, 0, 34)], ["elfo_arcanista", 18, 20, Vector3(-44, 0, -6)],
		["elfo_assassino", 19, 20, Vector3(-14, 0, 30)], ["elfo_assassino", 19, 21, Vector3(-6, 0, -48)],
		["elfo_arcanista", 20, 21, Vector3(26, 0, -30)], ["elfo_assassino", 20, 22, Vector3(44, 0, 6)],
		["elfo_arcanista", 21, 22, Vector3(10, 0, 52)], ["elfo_assassino", 21, 23, Vector3(56, 0, -34)],
		["elfo_arcanista", 22, 23, Vector3(2, 0, -26)], ["elfo_assassino", 23, 23, Vector3(70, 0, 34)]]},
	"elfos_ruina": {"centro": Vector3(166, 0, -112), "raio": 12.0, "inimigos": [
		["elfo_assassino", 18, 18, Vector3(5, 0, 3)], ["elfo_arcanista", 18, 18, Vector3(-3, 0, -6)]]},
	"ogros": {"centro": Vector3(445, 0, -92), "raio": 75.0, "inimigos": [
		["ogro_esmagador", 24, 25, Vector3(-36, 0, 6)], ["ogro_arremessador", 24, 26, Vector3(-12, 0, 14)],
		["ogro_esmagador", 25, 27, Vector3(10, 0, -10)], ["ogro_arremessador", 26, 27, Vector3(-4, 0, -48)],
		["ogro_esmagador", 26, 28, Vector3(8, 0, 44)], ["ogro_arremessador", 27, 29, Vector3(42, 0, 28)],
		["ogro_esmagador", 30, 30, Vector3(44, 0, -30)]]},
	"cinzas": {"centro": Vector3(34, 0, -362), "raio": 60.0, "inimigos": [
		["cultista", 32, 33, Vector3(-30, 0, 20)], ["salamandra", 32, 33, Vector3(18, 0, 26)],
		["salamandra", 33, 34, Vector3(-34, 0, -22)], ["brasa_bruto", 34, 35, Vector3(26, 0, -18)],
		["cultista", 34, 35, Vector3(52, 0, 6)], ["salamandra", 33, 34, Vector3(-62, 0, 4)],
		["brasa_bruto", 35, 36, Vector3(-18, 0, -48)]]},
	"cratera": {"centro": Vector3(44, 0, -515), "raio": 55.0, "inimigos": [
		["cultista", 37, 38, Vector3(-12, 0, 40)], ["cultista", 37, 38, Vector3(14, 0, 38)],
		["brasa_bruto", 38, 39, Vector3(-34, 0, 4)], ["brasa_bruto", 38, 39, Vector3(34, 0, 2)],
		["salamandra", 37, 38, Vector3(-22, 0, -26)], ["salamandra", 37, 38, Vector3(26, 0, -24)],
		["ignarok", 45, 45, Vector3(0, 0, -12)], ["filhote_ignarok", 42, 43, Vector3(14, 0, -2)], ["filhote_ignarok", 42, 43, Vector3(-16, 0, 0)],
		["filhote_ignarok", 43, 44, Vector3(0, 0, 14)], ["dragao_cinzento", 41, 42, Vector3(-44, 0, -30)], ["dragao_cinzento", 41, 42, Vector3(46, 0, -32)]]},
	# TERRITÓRIOS DOS DRAGÕES: o chefão (grande) no meio, os filhotes dele em volta e uns dragões comuns pelo território
	"gelo": {"centro": Vector3(-200, 0, 412), "raio": 95.0, "inimigos": [
		["dragao_gelo", 34, 34, Vector3(0, 0, 6)], ["filhote_gelo", 30, 31, Vector3(16, 0, 12)], ["filhote_gelo", 30, 31, Vector3(-14, 0, 16)],
		["filhote_gelo", 31, 32, Vector3(8, 0, -18)], ["dragao_gelo_comum", 32, 33, Vector3(64, 0, -34)], ["dragao_gelo_comum", 32, 33, Vector3(-70, 0, 30)]]},
	"tempestade": {"centro": Vector3(265, 0, 408), "raio": 105.0, "inimigos": [
		["dragao_raio", 36, 36, Vector3(6, 0, 4)], ["filhote_raio", 32, 33, Vector3(18, 0, 10)], ["filhote_raio", 32, 33, Vector3(-16, 0, 14)],
		["filhote_raio", 33, 34, Vector3(4, 0, -20)], ["dragao_raio_comum", 34, 35, Vector3(70, 0, 36)], ["dragao_raio_comum", 34, 35, Vector3(-74, 0, -30)]]},
	"veneno": {"centro": Vector3(-485, 0, -142), "raio": 90.0, "inimigos": [
		["dragao_veneno", 38, 38, Vector3(-8, 0, 0)], ["filhote_veneno", 34, 35, Vector3(10, 0, 16)], ["filhote_veneno", 34, 35, Vector3(-22, 0, 12)],
		["filhote_veneno", 35, 36, Vector3(2, 0, -20)], ["dragao_veneno_comum", 36, 37, Vector3(58, 0, -30)], ["dragao_veneno_comum", 36, 37, Vector3(-64, 0, 40)],
		["sapo", 34, 35, Vector3(18, 0, 22)], ["sapo", 34, 35, Vector3(20, 0, -24)], ["arvore_ancia", 35, 36, Vector3(-34, 0, 18)]]},
	"dragao_do_fogo": {"centro": Vector3(126, 0, -470), "raio": 95.0, "inimigos": [
		["dragao_fogo", 40, 40, Vector3(0, 0, 0)], ["filhote_fogo", 36, 37, Vector3(16, 0, 12)], ["filhote_fogo", 36, 37, Vector3(-14, 0, 14)],
		["filhote_fogo", 37, 38, Vector3(4, 0, -18)], ["dragao_fogo_comum", 38, 39, Vector3(66, 0, -30)], ["dragao_fogo_comum", 38, 39, Vector3(-62, 0, 36)]]},
}

var jogador: Jogador
var _nascidos := {}
var _guardados: Array[Resource] = []
var _fila: Array = []             # [bando, inimigo] esperando a vez de nascer
var _quadro := 0


## Carrega os modelos já na abertura, pra não engasgar quando o primeiro bando nasce.
func _ready() -> void:
	var arquivos := {CorpoHumano.EXTRA: true}
	for ficha: Dictionary in Especies.todas().values():
		if ficha["corpo"] == "criatura":
			arquivos[ficha["arquivo"]] = true
		else:
			for peca: Array in ficha["pecas"]:
				arquivos[peca[0]] = true
	for arquivo: String in arquivos:
		_guardados.append(load(arquivo))


func _process(_delta: float) -> void:
	if jogador == null:
		return
	for id: String in BANDOS:
		if _nascidos.has(id):
			continue
		var bando: Dictionary = BANDOS[id]
		var plano: Vector3 = jogador.global_position - bando["centro"]
		if Vector2(plano.x, plano.z).length() < PERTO + bando["raio"]:
			_nascidos[id] = true
			for i: Array in bando["inimigos"]:
				_fila.append([bando, i])
	# um de cada vez: criar o bando inteiro no mesmo quadro engasga o jogo
	_quadro += 1
	if not _fila.is_empty() and _quadro % 6 == 0:
		var vez: Array = _fila.pop_front()
		_do_bando(vez[0], vez[1])


## O bando inteiro de uma vez (testes).
func nascer(id: String) -> void:
	_nascidos[id] = true
	var bando: Dictionary = BANDOS[id]
	for i: Array in bando["inimigos"]:
		_do_bando(bando, i)


func _do_bando(bando: Dictionary, i: Array) -> void:
	var p: Vector3 = bando["centro"] + i[3]
	criar(get_parent(), jogador, i[0], randi_range(i[1], i[2]), Relevo.no_chao(p.x, p.z, 0.1))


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
