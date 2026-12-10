class_name CombateGeada
extends CombateCajado
## Mago Glacial: o gelo muda o terreno. Três estilhaços congelam; as barreiras bloqueiam e estouram.

const GELO := Color("#9fe6ff")


func basico() -> void:
	preparar("raio_ponta", _estilhaco)


func especial(n: int) -> bool:
	match n:
		0: preparar("gelo", _espinhos)
		1: preparar("raio_varre", _barreira)
		2: preparar("repulsao", _estilhacar)
		3: preparar("tempestade", _prisao)
	return true


func _frente() -> Vector3:
	return Vector3.FORWARD.rotated(Vector3.UP, jogador._yaw)


func _ferir_gelo(alvo: Lobo, dano: float) -> void:
	acertar(alvo, dano, GELO, 0.0)
	jogador.foco = minf(1.0, jogador.foco + 0.05)


func _cristal(onde: Vector3, altura: float, raio: float, dura: float, atraso := 0.0, pai: Node = null) -> void:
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


func _espinhos() -> void:
	var de := jogador.global_position
	var frente := _frente()
	var atingidos := {}
	var passos := roundi(7 * jogador.evolucao())
	for i in range(1, passos + 1):
		var p := de + frente * (i * 1.35)
		p.y = 0.0
		for k in 3:
			_cristal(p + frente.cross(Vector3.UP) * (k - 1) * 0.45, 0.9 if k == 1 else 0.55, 0.2, 0.9, i * 0.04)
		for alvo: Lobo in Alvos.perto(jogador.get_parent(), p, 1.3):
			if not atingidos.has(alvo):
				atingidos[alvo] = true
				_ferir_gelo(alvo, 16.0)
				alvo.lento = maxf(alvo.lento, 3.0)
		ferir_treino(p, 1.0, -1.0, 16.0)


func _barreira() -> void:
	var frente := _frente()
	var lado := frente.cross(Vector3.UP).normalized()
	var meio := jogador.global_position + frente * 3.0
	meio.y = 0.0
	var parede := StaticBody3D.new()
	parede.collision_layer = Jogador.CAMADA_MUNDO
	parede.collision_mask = 0
	var forma := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = Vector3(4.8, 1.9, 0.5)
	forma.shape = caixa
	forma.position.y = 0.95
	parede.add_child(forma)
	parede.add_to_group("barreiras_de_gelo")
	jogador.get_parent().add_child(parede)
	parede.global_position = meio
	parede.rotation.y = jogador._yaw
	for i in 9:
		_cristal(meio + lado * (i - 4) * 0.55, randf_range(1.5, 2.3), 0.34, 5.6, absi(i - 4) * 0.025, parede)
	for alvo: Lobo in Alvos.perto(jogador.get_parent(), meio, 2.6):
		_ferir_gelo(alvo, 10.0)
		alvo.repelir(frente * 6.0)
	parede.create_tween().tween_callback(parede.queue_free).set_delay(6.0)


func _estourar(onde: Vector3, raio: float, dano: float, atingidos: Dictionary) -> void:
	Efeitos.onda(jogador.get_parent(), onde + Vector3.UP * 0.2, Vector3.UP, GELO, raio, 0.35)
	Efeitos.explosao(jogador.get_parent(), onde + Vector3.UP * 0.8, GELO, 30, 5.0, false)
	for alvo: Lobo in Alvos.perto(jogador.get_parent(), onde, raio):
		if not atingidos.has(alvo):
			atingidos[alvo] = true
			_ferir_gelo(alvo, dano)
	ferir_treino(onde, raio, -1.0, dano)


func _estilhacar() -> void:
	var atingidos := {}
	for parede: Node3D in jogador.get_tree().get_nodes_in_group("barreiras_de_gelo"):
		_estourar(parede.global_position, 3.6, 28.0, atingidos)
		parede.queue_free()
	for alvo: Lobo in Alvos.perto(jogador.get_parent(), jogador.global_position, 18.0):
		if alvo.preso > 0.0 and not atingidos.has(alvo):
			alvo.preso = 0.0
			_estourar(alvo.global_position, 1.8, 26.0, atingidos)
	_estourar(jogador.global_position, 3.4 * jogador.evolucao(), 12.0, atingidos)
	jogador.tremer(0.07)


func _prisao() -> void:
	var onde := jogador.ponto_mirado() - jogador.global_position
	onde.y = 0.0
	onde = jogador.global_position + onde.limit_length(18.0)
	onde.y = 0.0
	var raio := 4.5 * jogador.evolucao()
	for i in 16:
		var a := TAU * i / 16.0
		_cristal(onde + Vector3(cos(a), 0, sin(a)) * raio, randf_range(1.4, 2.6), 0.36, 3.0, i * 0.012)
	Efeitos.onda(jogador.get_parent(), onde + Vector3.UP * 0.15, Vector3.UP, GELO, raio, 0.6)
	for alvo: Lobo in Alvos.perto(jogador.get_parent(), onde, raio):
		_ferir_gelo(alvo, 30.0)
		alvo.imobilizar(3.5, true, false)
	ferir_treino(onde, raio, -1.0, 30.0)
	jogador.tremer(0.09)
