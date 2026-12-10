class_name MiraSombra
extends Node3D

const RAIO := 30.0
const COR := Color("#b889f5")

var jogador: Jogador
var destino: Variant
var _corpo: Node3D


func _ready() -> void:
	_corpo = Node3D.new()
	add_child(_corpo)
	_corpo.add_child(Efeitos.anel(0.76, 0.10, COR, 0.9))
	var mist := MundoBase.cor(Color("#4d2668"), true)
	var brilho := MundoBase.cor(COR, true)
	for peca in [
		[Vector3(0, 0.93, 0), 0.22, 0.47, mist],
		[Vector3(0, 1.49, 0), 0.113, 0.16, brilho],
		[Vector3(-0.13, 0.43, 0), 0.078, 0.84, mist],
		[Vector3(0.13, 0.43, 0), 0.078, 0.84, mist],
	]:
		var m := MeshInstance3D.new()
		m.position = peca[0]
		m.mesh = MundoBase.cilindro_mesh(peca[1] * 0.8, peca[1], peca[2], 7)
		m.material_override = peca[3]
		m.transparency = 0.28
		_corpo.add_child(m)
	_corpo.hide()


func marcar() -> void:
	var centro := jogador.get_viewport().get_visible_rect().size / 2.0
	var de := jogador.camera.project_ray_origin(centro)
	var dir := jogador.camera.project_ray_normal(centro)
	var consulta := PhysicsRayQueryParameters3D.create(de, de + dir * 36.0,
		Jogador.CAMADA_MUNDO | Jogador.CAMADA_VEGETACAO)
	var batida := jogador.get_world_3d().direct_space_state.intersect_ray(consulta)
	destino = null
	if not batida.is_empty():
		var p: Vector3 = batida.position
		if batida.normal.y > 0.55:
			destino = jogador.superficie_segura(p + Vector3.UP * 0.35, p - Vector3.UP * 0.28)
		else:
			destino = jogador.superficie_segura(p + Vector3.UP * 2.9 - dir * 0.24,
				p + Vector3.UP * 0.22 + dir * 0.64)
	else:
		var p := jogador.global_position + dir * (RAIO - 0.65)
		destino = jogador.superficie_segura(p + Vector3.UP * 3.2, p - Vector3.UP * 9.0)
	if destino != null and jogador.global_position.distance_to(destino) > RAIO:
		destino = null
	_corpo.visible = destino != null
	if _corpo.visible:
		global_position = destino
		_corpo.rotation.y = jogador._yaw
