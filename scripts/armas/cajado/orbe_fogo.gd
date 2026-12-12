class_name OrbeFogo
extends Node3D

const VELOCIDADE := 23.0
const COR := Color("#ff9a55")
var jogador: Jogador
var direcao := Vector3.FORWARD
var dano := 22.0
var _restante := 30.0


func _ready() -> void:
	# a bola de fogo pronta (luz, cauda e fagulhas); se o efeito faltar, cai na bolinha simples
	var fogo := Vfx.anexar(self, "fogo_bola", Vector3.ZERO, Color(0, 0, 0, 0), 0.9)
	if fogo != null:
		if direcao.length() > 0.1:
			look_at(global_position + direcao, Vector3.RIGHT if absf(direcao.normalized().y) > 0.97 else Vector3.UP)
		return
	var esfera := MeshInstance3D.new()
	var malha := SphereMesh.new()
	malha.radius = 0.19
	malha.height = 0.38
	malha.radial_segments = 10
	malha.rings = 5
	esfera.mesh = malha
	esfera.material_override = MundoBase.cor(COR, true)
	add_child(esfera)
	var rastro := Efeitos.particulas(Color("#ea5330"), 22, 0.38, 0.75, 0.12, false)
	rastro.gravity = Vector3(0, 0.2, 0)
	add_child(rastro)
	rastro.emitting = true


func _physics_process(delta: float) -> void:
	var passo := minf(_restante, VELOCIDADE * delta)
	var inicio := global_position
	var fim := inicio + direcao * passo
	var q := PhysicsRayQueryParameters3D.create(inicio, fim, Acerto.CAMADA | Jogador.CAMADA_MUNDO | Jogador.CAMADA_VEGETACAO)
	q.collide_with_areas = true
	var batida := get_world_3d().direct_space_state.intersect_ray(q)
	if not batida.is_empty():
		_explodir(batida.position)
		return
	global_position = fim
	_restante -= passo
	if _restante <= 0.0:
		_explodir(fim)


func _explodir(onde: Vector3) -> void:
	var mundo := get_parent()
	Efeitos.explosao(mundo, onde, COR, 24, 3.6, false)
	Efeitos.onda(mundo, onde, Vector3.UP, COR, 2.7, 0.45)
	Vfx.tocar(mundo, "explosao2", onde + Vector3.UP * 0.4, Color(1.0, 0.55, 0.2), 1.5)
	Vfx.tocar(mundo, "fogo_area", Vector3(onde.x, onde.y + 0.05, onde.z), Color(0, 0, 0, 0), 0.75, 1.3)
	for alvo: Lobo in Alvos.perto(mundo, onde, 2.7):
		alvo.dano_area(dano, COR, true)
		if is_instance_valid(jogador) and jogador.arma == "cajado":
			jogador.foco = minf(1.0, jogador.foco + 0.06)
	for alvo: Alvo in get_tree().get_nodes_in_group("treino"):
		if alvo.global_position.distance_to(Vector3(onde.x, alvo.global_position.y, onde.z)) <= 2.7:
			alvo.receber_flecha(dano, onde)
	queue_free()
