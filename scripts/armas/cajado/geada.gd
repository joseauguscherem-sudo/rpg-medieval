class_name CombateGeada
extends CombateCajado
## Mago Glacial: tudo de média e longa distância. Três estilhaços congelam; o resto cai do céu
## ou voa até o inimigo (ver zona_magica.gd).

const GELO := Color("#9fe6ff")


func basico() -> void:
	preparar("raio_ponta", _estilhaco)


func especial(n: int) -> bool:
	match n:
		0: preparar("repulsao", _no_ponto.bind("espinhos", 3.6))
		1: preparar("fogo", _lanca)
		2: preparar("gelo", _no_ponto.bind("nevasca", 4.2))
		3: preparar("tempestade", _no_ponto.bind("cometa", 5.0))
	return true


func _ferir_gelo(alvo: Lobo, dano: float) -> void:
	acertar(alvo, dano, GELO, 0.0)
	jogador.foco = minf(1.0, jogador.foco + 0.05)


func cristal(onde: Vector3, altura: float, raio: float, dura: float, atraso := 0.0, pai: Node = null) -> void:
	var m := MeshInstance3D.new()
	m.mesh = MundoBase.cilindro_mesh(0.0, raio, altura, 5)
	m.material_override = Efeitos.material_luz(GELO, 0.78)
	var mundo := pai if pai else jogador.get_parent()
	mundo.add_child(m)
	m.global_position = onde + Vector3.UP * altura * 0.45
	m.rotation = Vector3(randf_range(-0.28, 0.28), randf() * TAU, randf_range(-0.28, 0.28))
	m.scale = Vector3(1.0, 0.01, 1.0)
	var t := m.create_tween()
	t.tween_interval(atraso)
	t.tween_property(m, "scale", Vector3.ONE, 0.12).set_trans(Tween.TRANS_BACK)
	t.tween_interval(dura)
	t.tween_property(m, "transparency", 1.0, 0.35)
	t.tween_callback(m.queue_free)


func _estilhaco() -> void:
	var origem := jogador.boneco.origem_magia()
	var mascara := Acerto.CAMADA | Jogador.CAMADA_MUNDO | Jogador.CAMADA_VEGETACAO
	var vetor := (jogador.ponto_mirado(mascara) - origem).limit_length(29.0)
	if vetor.length() < 0.5:
		return
	var q := PhysicsRayQueryParameters3D.create(origem, origem + vetor + vetor.normalized() * 0.62, mascara)
	q.collide_with_areas = true
	var batida := jogador.get_world_3d().direct_space_state.intersect_ray(q)
	var fim := origem + vetor
	if not batida.is_empty():
		fim = batida.position
		if batida.collider is Acerto and batida.collider.dono is Lobo:
			var alvo: Lobo = batida.collider.dono
			_ferir_gelo(alvo, 9.0)
			alvo.resfriar()
		elif batida.collider is Alvo:
			batida.collider.receber_flecha(9.0 * jogador.multiplicador_dano(), fim)
	var lasca := MeshInstance3D.new()
	lasca.mesh = MundoBase.cilindro_mesh(0.0, 0.07, 0.55, 4)
	lasca.material_override = Efeitos.material_luz(GELO, 0.95)
	jogador.get_parent().add_child(lasca)
	lasca.global_position = origem
	lasca.quaternion = Quaternion(Vector3.UP, (fim - origem).normalized())
	var t := lasca.create_tween()
	t.tween_property(lasca, "global_position", fim, 0.09)
	t.tween_callback(lasca.queue_free)
	Efeitos.explosao(jogador.get_parent(), fim, GELO, 8, 2.0, false)


func _lanca() -> void:
	var origem := jogador.boneco.origem_magia()
	var vetor := jogador.ponto_mirado() - origem
	if vetor.length() < 0.5:
		return
	var lanca := ZonaMagica.new()
	lanca.combate = self
	lanca.tipo = "lanca"
	lanca.direcao = vetor.normalized()
	lanca.position = origem
	jogador.get_parent().add_child(lanca)
