class_name CombateCajado
extends CombateArmas

var _combo := 0
var _fim_combo := 0


func basico() -> void:
	_combo = (_combo + 1) % 3 if Time.get_ticks_msec() < _fim_combo else 0
	_fim_combo = Time.get_ticks_msec() + 1300
	var estilo: String = ["raio", "raio_ponta", "raio_varre"][_combo]
	preparar(estilo, _magia.bind("raio", 10.0 + _combo * 2.0, estilo))


func especial(n: int) -> bool:
	match n:
		0: preparar("gelo", _magia.bind("gelo", 8.0))
		1: preparar("fogo", _magia.bind("fogo", 22.0))
		2: preparar("repulsao", _no_ponto.bind("redemoinho", 4.5))
		3: preparar("tempestade", _magia.bind("tempestade", 38.0))
	return true


## Ponto mirado no chão, até o alcance da magia.
func _ponto_no_chao(alcance := 25.0) -> Vector3:
	var plano := jogador.ponto_mirado() - jogador.global_position
	plano.y = 0.0
	var onde := jogador.global_position + plano.limit_length(alcance)
	onde.y = Relevo.altura(onde.x, onde.z)
	return onde


func _no_ponto(tipo: String, raio: float) -> void:
	var zona := ZonaMagica.new()
	zona.combate = self
	zona.tipo = tipo
	zona.raio = raio * jogador.evolucao()
	zona.position = _ponto_no_chao()
	jogador.get_parent().add_child(zona)


func _onda(onde: Vector3, raio: float) -> void:
	Efeitos.onda(jogador.get_parent(), onde + Vector3.UP * 0.12, Vector3.UP, CORES["cajado"], raio, 0.32)

func _magia(tipo: String, dano: float, gesto := "") -> void:
	# o primeiro clique e o orbe de fogo saem da mão esquerda; o resto, da pedra do cajado
	var origem := jogador.boneco.origem_magia(gesto == "raio" or tipo == "fogo")
	var vetor := (jogador.ponto_mirado() - origem).limit_length(29.0 * jogador.alcance_mult())
	if vetor.length() < 0.5:
		return
	if tipo == "fogo":
		var bola := OrbeFogo.new()
		bola.position = origem
		bola.direcao = vetor.normalized()
		bola.jogador = jogador
		bola.dano = dano * jogador.multiplicador_dano()
		jogador.get_parent().add_child(bola)
		return
	var raio := 0.75 if tipo == "raio" else (2.7 if tipo != "tempestade" else 5.0) * jogador.evolucao()
	var q :=PhysicsRayQueryParameters3D.create(origem, origem + vetor + vetor.normalized() * 0.38, Acerto.CAMADA | Jogador.CAMADA_MUNDO | Jogador.CAMADA_VEGETACAO)
	q.collide_with_areas = true
	var batida := jogador.get_world_3d().direct_space_state.intersect_ray(q)
	var alvo_direto: Lobo
	var fim := origem + vetor
	if not batida.is_empty():
		fim = batida.position
		if batida.collider is Acerto and batida.collider.dono is Lobo:
			alvo_direto = batida.collider.dono
	# o tiro de verdade é instantâneo; o desenho é uma magia que cruza o caminho em um instante
	var mundo := jogador.get_parent()
	var visual: Array = {"raio": ["orbe2", 0.7, Color(0, 0, 0, 0)], "raio_ponta": ["lanca2", 0.8, Color(0, 0, 0, 0)],
		"raio_varre": ["onda2", 0.9, Color(0, 0, 0, 0)], "gelo": ["orbe2", 1.1, Color(0.45, 0.8, 1.0)],
		"tempestade": ["orbe3", 1.3, Color(0, 0, 0, 0)]}.get(gesto if tipo == "raio" else tipo, ["orbe2", 0.8, Color(0, 0, 0, 0)])
	Vfx.viajar(mundo, visual[0], origem, fim, clampf(origem.distance_to(fim) / 60.0, 0.06, 0.4), visual[2], visual[1])
	if tipo == "gelo":
		_cristais(fim, raio)
		Vfx.tocar(mundo, "estilhaco", fim, Color(0.55, 0.85, 1.0), 1.4)
	elif tipo == "tempestade":
		for n in 5:
			var angulo := TAU * n / 5.0
			var pos := fim + Vector3(cos(angulo) * raio * 0.67, 0, sin(angulo) * raio * 0.67)
			Efeitos.onda(jogador.get_parent(), Vector3(pos.x, Relevo.altura(pos.x, pos.z) + 0.1, pos.z), Vector3.UP, Color("#9cafff"), 1.7, 0.52)
	_onda(Vector3(fim.x, Relevo.altura(fim.x, fim.z) + 0.12, fim.z), raio)
	Efeitos.onda(jogador.get_parent(), fim, -vetor.normalized(), CORES["cajado"], raio * 0.8, 0.3)
	# o raio do clique só pega quem ele atravessa; as outras magias pegam a área
	var alvos: Array[Lobo] = []
	if tipo != "raio":
		alvos = Alvos.perto(jogador.get_parent(), fim, raio)
	if alvo_direto and not alvos.has(alvo_direto):
		alvos.append(alvo_direto)
	for alvo: Lobo in alvos:
		acertar(alvo, dano, CORES["cajado"], 0.0)
		if tipo == "gelo":
			alvo.imobilizar(2.4, true, false)
		jogador.foco = minf(1.0, jogador.foco + 0.06)
	if tipo == "tempestade":
		jogador.tremer(0.1)
	# alvos de treino: o que o raio atravessa, ou os da área
	if not batida.is_empty() and batida.collider is Alvo:
		batida.collider.receber_flecha(dano * jogador.multiplicador_dano(), fim)
	elif tipo != "raio":
		ferir_treino(fim, raio, -1.0, dano)



func _cristais(centro: Vector3, raio: float) -> void:
	var mat := MundoBase.cor(Color("#93e7ff"), true)
	var mundo := jogador.get_parent()
	for i in 9:
		var angulo := i * TAU / 9.0
		var cristal := MeshInstance3D.new()
		var altura := 0.34 + (i % 3) * 0.19
		cristal.mesh = MundoBase.cilindro_mesh(0.0, 0.16, altura, 5)
		cristal.material_override = mat
		cristal.position = Vector3(centro.x, altura * 0.5, centro.z) + Vector3(cos(angulo), 0, sin(angulo)) * (raio * 0.43)
		cristal.rotation.z = sin(angulo) * 0.42
		cristal.rotation.x = cos(angulo) * 0.42
		mundo.add_child(cristal)
		var t := cristal.create_tween()
		cristal.scale = Vector3.ONE * 0.2
		t.tween_property(cristal, "scale", Vector3.ONE, 0.16)
		t.tween_interval(0.76)
		t.tween_property(cristal, "transparency", 1.0, 0.33)
		t.tween_callback(cristal.queue_free)
