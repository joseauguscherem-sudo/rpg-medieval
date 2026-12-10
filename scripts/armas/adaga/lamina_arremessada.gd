class_name LaminaArremessada
extends Node3D

var velocidade := Vector3.ZERO
var dono := RID()
var dano := 13.0
var _tempo := 0.0
var _visual: Node3D


func _ready() -> void:
	_visual = ArmasIniciais.modelo("adaga")
	_visual.scale = Vector3.ONE * 0.78
	add_child(_visual)
	look_at(global_position + velocidade.normalized(), Vector3.UP)


func _physics_process(delta: float) -> void:
	var ate := global_position + velocidade * delta
	var q := PhysicsRayQueryParameters3D.create(global_position, ate,
		Jogador.CAMADA_MUNDO | Jogador.CAMADA_VEGETACAO | Acerto.CAMADA, [dono])
	q.collide_with_areas = true
	var batida := get_world_3d().direct_space_state.intersect_ray(q)
	if not batida.is_empty():
		var alvo: Object = batida.collider
		if alvo is Acerto and alvo.dono is Lobo:
			alvo.dono.dano_area(dano, CombateAdaga.LAMINA, true)
		elif alvo is Alvo:
			alvo.receber_flecha(dano, batida.position)
		Efeitos.explosao(get_parent(), batida.position, CombateAdaga.LAMINA, 5, 1.0, false)
		queue_free()
		return
	_tempo += delta
	_visual.rotation.x = _tempo * 23.0
	global_position = ate
	if _tempo >= 0.85:
		queue_free()
