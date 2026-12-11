class_name PoderesDaForja
extends RefCounted

const RUNA := Color("#7ddeed")
const ALCANCE := 16.0
const FAIXA := 0.86
const TINTA := Color(0.22, 0.72, 0.92, 0.86)

var recargas: Dictionary = {}
var carga_dos_touros := 0.0


func passar_tempo(delta: float) -> void:
	for id in recargas.keys():
		recargas[id] -= delta
		if recargas[id] <= 0.0:
			recargas.erase(id)
	carga_dos_touros = maxf(0.0, carga_dos_touros - delta)


func peca_trocada(id: String) -> void:
	if id == Forja.ESCUDO:
		carga_dos_touros = 0.0


func esquiva(j: Jogador, recarga_normal: float) -> float:
	if not _ativar(j, "botas", Forja.BOTAS, 15.0):
		return recarga_normal
	j.avisar.emit("Passo Fantasma", RUNA)
	Efeitos.onda(j.get_parent(), j.global_position + Vector3.UP * 0.1, Vector3.UP, RUNA, 1.3, 0.3)
	return maxf(0.25, recarga_normal * 0.1)


func reduzir_dano(j: Jogador, dano: float, bloqueou: bool, atacava: bool, sorteio: float) -> float:
	if bloqueou:
		if sorteio < 0.15 and _ativar(j, "escudo", Forja.ESCUDO, 18.0):
			carga_dos_touros = 5.0
			j.avisar.emit("Touros preparados · acerta um ataque básico", RUNA)
			Efeitos.explosao(j.get_parent(), j.global_position + Vector3.UP, RUNA, 18, 2.6, false)
			return dano * 0.7
	elif atacava and sorteio < 0.20 and _ativar(j, "capacete", Forja.ELMO, 10.0):
		j.avisar.emit("Guarda Instintiva", RUNA)
		Efeitos.explosao(j.get_parent(), j.global_position + Vector3.UP * 1.55, RUNA, 12, 2.2, false)
		return dano * 0.4
	return dano


func _ativar(j: Jogador, espaco: String, id: String, recarga: float) -> bool:
	if recargas.has(id) or j.equipamento.get(espaco, {}).get("id") != id:
		return false
	recargas[id] = recarga
	return true


func soltar_touros(j: Jogador, dano_basico: float) -> void:
	if carga_dos_touros <= 0.0 or j.equipamento.get("escudo", {}).get("id") != Forja.ESCUDO:
		return
	carga_dos_touros = 0.0
	var frente := Vector3.FORWARD.rotated(Vector3.UP, j._yaw)
	var direita := frente.cross(Vector3.UP)
	var inicio := j.global_position + Vector3.UP * 0.75
	var atingidos := {}
	var candidatos := Alvos.perto(j.get_parent(), j.global_position, ALCANCE + 1.0)
	for lado: float in [-1.0, 1.0]:
		var de := inicio + direita * lado * FAIXA
		var ate := de + frente * ALCANCE
		var consulta := PhysicsRayQueryParameters3D.create(de, ate, Jogador.CAMADA_MUNDO | Jogador.CAMADA_VEGETACAO)
		var parede := j.get_world_3d().direct_space_state.intersect_ray(consulta)
		if not parede.is_empty():
			ate = parede["position"]
		_animar_touro(j.get_parent(), de, ate, frente)
		var distancia := de.distance_to(ate)
		for alvo in candidatos:
			if atingidos.has(alvo) or not alvo._vivo():
				continue
			var dif := alvo.global_position + Vector3.UP * 0.75 - de
			var a_frente := dif.dot(frente)
			if a_frente >= 0.0 and a_frente <= distancia and absf(dif.dot(direita)) <= 1.12 and absf(dif.y) <= 1.5:
				atingidos[alvo] = true
				alvo.dano_area(dano_basico * 0.45 * j.multiplicador_dano(), RUNA, true)


func _animar_touro(mundo: Node, de: Vector3, ate: Vector3, frente: Vector3) -> void:
	if de.distance_squared_to(ate) < 0.05:
		return
	var touro := Node3D.new()
	touro.name = "TouroRunico"
	mundo.add_child(touro)
	touro.global_transform = Transform3D(Basis.looking_at(frente, Vector3.UP), de)
	var material := Efeitos.material_luz(TINTA, 0.9)
	_parte(touro, material, Vector3(0, 0.10, 0.34), Vector3(0.85, 0.83, 1.43))
	_parte(touro, material, Vector3(0, 0.20, -0.58), Vector3(0.64, 0.63, 0.67))
	_parte(touro, material, Vector3(0, 0.02, -0.86), Vector3(0.54, 0.34, 0.48))
	for lado: float in [-1.0, 1.0]:
		var chifre := MeshInstance3D.new()
		chifre.mesh = MundoBase.cilindro_mesh(0.0, 0.075, 0.42, 5)
		chifre.material_override = material
		chifre.position = Vector3(lado * 0.30, 0.45, -0.61)
		chifre.rotation.z = -lado * 0.59
		touro.add_child(chifre)
		for z in [-0.10, 0.79]:
			_parte(touro, material, Vector3(lado * 0.27, -0.46, z), Vector3(0.23, 0.79, 0.28))
	var corrida := touro.create_tween()
	corrida.tween_property(touro, "global_position", ate, maxf(0.06, de.distance_to(ate) / 33.0))
	corrida.tween_callback(touro.queue_free)


func _parte(touro: Node3D, mat: Material, pos: Vector3, tamanho: Vector3) -> void:
	var parte := MeshInstance3D.new()
	var esfera := SphereMesh.new()
	esfera.radial_segments = 8
	esfera.rings = 3
	parte.mesh = esfera
	parte.material_override = mat
	parte.position = pos
	parte.scale = tamanho
	touro.add_child(parte)
