class_name Saque
extends Node3D
## Item caído no chão: uma pedra girando com um facho da cor da raridade. Passar em cima pega.

const ALCANCE := 1.5
const TEMPO := 150.0

var item: Dictionary
var jogador: Jogador
var _pedra: MeshInstance3D
var _t := 0.0


static func soltar(mundo: Node, onde: Vector3, quem: Jogador, peca: Dictionary) -> Saque:
	var s := Saque.new()
	s.item = peca
	s.jogador = quem
	s.position = Vector3(onde.x + randf_range(-0.5, 0.5), maxf(0.0, onde.y), onde.z + randf_range(-0.5, 0.5))
	mundo.add_child.call_deferred(s)
	return s


func _ready() -> void:
	add_to_group("saques")
	var cor: Color = Itens.CORES[item["raridade"]]
	_pedra = MeshInstance3D.new()
	var malha := SphereMesh.new()
	malha.radius = 0.17
	malha.height = 0.44
	malha.radial_segments = 4
	malha.rings = 1
	_pedra.mesh = malha
	_pedra.material_override = Efeitos.material_luz(cor)
	add_child(_pedra)
	var facho := MeshInstance3D.new()
	var altura: float = 1.6 + 0.55 * item["raridade"]
	facho.mesh = MundoBase.cilindro_mesh(0.02, 0.11, altura, 8)
	facho.material_override = Efeitos.material_luz(cor, 0.35, true)
	facho.position.y = altura / 2.0
	facho.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(facho)
	var anel := Efeitos.anel(0.5, 0.05, cor, 0.7)
	anel.position.y = 0.07
	add_child(anel)


func _physics_process(delta: float) -> void:
	_t += delta
	_pedra.position.y = 0.55 + sin(_t * 3.0) * 0.09
	_pedra.rotation.y = _t * 2.2
	if _t > TEMPO:
		queue_free()
		return
	# meio segundo de espera, pra dar pra ver o que caiu
	if _t < 0.5 or jogador.morto:
		return
	var d := jogador.global_position - global_position
	if Vector2(d.x, d.z).length() < ALCANCE * jogador.alcance_de_pegar() and absf(d.y) < 2.0:
		jogador.pegar_item(item)
		Efeitos.explosao(get_parent(), global_position + Vector3.UP * 0.6, Itens.CORES[item["raridade"]], 18, 2.6, false)
		Som.tocar(jogador, "carga_pronta", -8.0, 0.1)
		queue_free()
