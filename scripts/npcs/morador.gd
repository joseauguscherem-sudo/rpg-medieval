class_name Morador
extends Node3D
## Uma pessoa da cidade: o corpo, o nome, o sinal de missão e, pra quem tem rota, o passeio.

const PASSO := 1.15                   # metros por segundo andando
const VER_ATE := 70.0
const HEROI := "res://assets/3d/heroi/"

var id := ""
var dados: Dictionary
var ocupado := false                  # está conversando: para e olha

var _corpo: CorpoHumano
var _sinal: Label3D
var _alvo_da_rota := 0
var _sentido := 1
var _espera := 0.0
var _ligado := true


func _ready() -> void:
	position = dados["pos"]
	_corpo = CorpoHumano.new()
	_corpo.pecas = _roupa()
	_corpo.arma = dados.get("arma", "")
	var anao: bool = dados.get("roupa", "") == "anao"
	_corpo.altura = 0.72 if anao else dados.get("altura", 1.0)
	if anao:
		_corpo.scale = Vector3(1.28, 1.0, 1.28)
	_corpo.rotation.y = dados.get("giro", 0.0)
	add_child(_corpo)
	if anao:
		_barba(dados.get("cabelo", Color("#8a4a22")))
	_letreiro(dados["nome"], 1.55 if anao else 2.12, 34, Color("#e9ca8a") if dados.has("titulo") else Color("#d8d2c4"), 16.0)
	_sinal = _letreiro("", 2.05 if anao else 2.62, 110, Color("#ffd23a"), 55.0)
	if not dados.has("rota"):
		var solido := StaticBody3D.new()
		solido.collision_layer = Jogador.CAMADA_VEGETACAO      # não empurra a câmera
		solido.collision_mask = 0
		var forma := CollisionShape3D.new()
		forma.shape = MundoBase.forma_cilindro(0.38, 1.7)
		forma.position.y = 0.85
		solido.add_child(forma)
		add_child(solido)


func _roupa() -> Array:
	var tom: Color = dados.get("tom", Color(0.75, 0.65, 0.5))
	var cabelo: Color = dados.get("cabelo", Color(0.5, 0.32, 0.18))
	var pecas: Array = []
	match dados.get("roupa", "campones"):
		"viajante":
			pecas = [[Especies.RANGER_H, {"sem": ["Pauldron", "Hood"], "tinta": tom}], [Especies.CABECA, {}]]
		"guarda":
			pecas = [[Especies.RANGER_H, {"tinta": tom}], [Especies.CABECA, {}]]
		"mulher":
			pecas = [[Especies.RANGER_M, {"sem": ["Pauldron", "Hood"], "tinta": tom}], [Especies.CABECA, {}]]
		"maga":
			pecas = [[Especies.RANGER_M, {"sem": ["Pauldron"], "tinta": tom}], [Especies.CABECA, {}]]
		_:
			pecas = [[HEROI + "roupa.gltf", {"tinta": tom}], [Especies.CABECA, {}]]
	if dados.get("roupa", "") != "maga" and not dados.get("careca", false):
		pecas.append([HEROI + "cabelo.gltf", {"tinta": cabelo * 1.9}])
	pecas.append([HEROI + "sobrancelha.gltf", {"tinta": cabelo * 1.9}])
	return pecas


func _barba(cor_da_barba: Color) -> void:
	var barba := MeshInstance3D.new()
	barba.mesh = MundoBase.cilindro_mesh(0.14, 0.02, 0.36, 7)
	barba.material_override = MundoBase.cor(cor_da_barba)
	barba.position = Vector3(0, 0.99, -0.13)
	barba.visibility_range_end = 60.0
	_corpo.add_child(barba)


func _letreiro(texto: String, alto: float, tamanho: int, cor: Color, longe: float) -> Label3D:
	var l := Label3D.new()
	l.text = texto
	l.position.y = alto
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.font_size = tamanho
	l.pixel_size = 0.005
	l.outline_size = 12
	l.modulate = cor
	l.visibility_range_end = longe
	add_child(l)
	return l


## "!" missão nova, "?" pra entregar, "…" em andamento.
func sinalizar(qual: String) -> void:
	_sinal.text = qual
	_sinal.modulate = Color("#bfb8a8") if qual == "…" else Color("#ffd23a")


func olhar_para(onde: Vector3, delta: float) -> void:
	var d := onde - global_position
	d.y = 0.0
	if d.length() > 0.2:
		_corpo.rotation.y = lerp_angle(_corpo.rotation.y, atan2(-d.x, -d.z), minf(1.0, 7.0 * delta))


## Chamado por Povo a cada quadro.
func viver(delta: float, jogador: Jogador) -> void:
	var longe := global_position.distance_to(jogador.global_position)
	var perto := longe < VER_ATE
	if perto != _ligado:
		_ligado = perto
		visible = perto
		_corpo.ligar(perto)
	if not perto:
		return
	if ocupado or longe < 2.2:
		_corpo.tocar("Idle")
		olhar_para(jogador.global_position, delta)
		return
	if not dados.has("rota"):
		if dados.has("giro"):
			_corpo.rotation.y = lerp_angle(_corpo.rotation.y, dados["giro"], minf(1.0, 3.0 * delta))
		_corpo.tocar("Idle")
		return
	var rota: Array = dados["rota"]
	if _espera > 0.0:
		_espera -= delta
		_corpo.tocar("Idle")
		return
	var destino: Vector3 = rota[_alvo_da_rota]
	var falta := destino - global_position
	falta.y = 0.0
	if falta.length() < 0.15:
		_espera = randf_range(1.5, 4.5)
		if _alvo_da_rota + _sentido < 0 or _alvo_da_rota + _sentido >= rota.size():
			_sentido = -_sentido
		_alvo_da_rota += _sentido
		return
	_corpo.tocar("Walk")
	olhar_para(destino, delta)
	global_position += falta.normalized() * minf(falta.length(), PASSO * delta)
