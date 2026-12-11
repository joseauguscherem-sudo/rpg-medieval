class_name CombateBandido
extends CombateAdaga
## Bandido (adagas duplas longas): briga suja. Bate mais forte em quem está sozinho.
## Q finta (vai pras costas e atordoa) · E corte cruzado (sangra) · F poeira nos olhos ·
## R desarme (sequência) · Shift passa pela lateral.

const LARANJA := Color("#ff9a6a")
const SOZINHO := 6.0                  # sem outro inimigo por perto


func cor() -> Color:
	return LARANJA


func recargas_base() -> Array:
	return [6.0, 5.0, 9.0]


func recarga_do_shift() -> float:
	return 2.5


func basico() -> void:
	_combo = (_combo + 1) % 4 if Time.get_ticks_msec() < _fim_combo else 0
	_fim_combo = Time.get_ticks_msec() + 900
	var estilo: String = ["estocada", "fisgada", "talho", "tesoura"][_combo]
	preparar(estilo, _lamina.bind(2.3, [7.0, 7.0, 9.0, 13.0][_combo], 0.2), LARANJA)


func _isolado(alvo: Lobo) -> bool:
	return Alvos.perto(jogador.get_parent(), alvo.global_position, SOZINHO).size() <= 1


func _lamina(alcance: float, dano: float, cone: float) -> Array[Lobo]:
	var alvos := alvos_perto(alcance, cone)
	for alvo in alvos:
		golpear_alvo(alvo, dano * (1.3 if _isolado(alvo) else 1.0), LARANJA, 0.035, 0.065)
	if not alvos.is_empty():
		jogador.tremer(0.02)
	ferir_treino(jogador.global_position, alcance, cone, dano)
	return alvos


func especial(n: int) -> bool:
	match n:
		0: return _finta()
		1: preparar("tesoura", _cruzado, LARANJA)
		2: preparar("arremesso", _poeira)
		3: _desarme()
	return true


func _finta() -> bool:
	var alvo := alvo_mirado(10.0)
	if alvo == null:
		jogador.avisar.emit("Mira num inimigo pra fintar", Color(0.85, 0.85, 0.8))
		return false
	var destino: Variant = _flanco(alvo)
	if destino == null:
		return false
	var rumo: Vector3 = destino - jogador.global_position
	rumo.y = 0.0
	_puff(jogador.global_position)
	jogador.impulsionar(rumo, rumo.length(), 0.2, true, true)
	jogador.fixar_alvo(alvo)
	preparar("talho", _abrir_guarda.bind(alvo), LARANJA)
	_tempo_impacto = 0.24
	return true


func _abrir_guarda(alvo: Variant) -> void:
	if not is_instance_valid(alvo) or not alvo._vivo():
		return
	jogador.virar_para(alvo.global_position)
	if jogador.global_position.distance_to(alvo.global_position) > 3.4:
		return
	alvo.marcar_presa(4.0, 0.3)
	golpear_alvo(alvo, 14.0, LARANJA, 0.08, 0.08)
	if alvo._vivo():
		alvo.atordoar(1.5)


func _cruzado() -> void:
	for alvo in _lamina(3.0, 30.0, 0.15):
		if alvo._vivo():
			alvo.acumular("sangue", 4, 4.0, 1.8 * jogador.multiplicador_dano(), 8)
	var p := jogador.global_position + frente() * 1.1 + Vector3.UP * 1.1
	var base := Basis.looking_at(frente(), Vector3.UP)
	for giro in [0.75, -0.75]:
		Efeitos._corte(jogador.get_parent(), Transform3D(base * Basis(Vector3.BACK, giro), p),
			Efeitos.lua_mesh(1.25, 0.14), LARANJA, 0.0)


func _poeira() -> void:
	var meio := jogador.global_position + frente() * 3.0
	var mundo := jogador.get_parent()
	for i in 4:
		var onde := meio + Vector3(randf_range(-2.0, 2.0), 0.7, randf_range(-2.0, 2.0))
		Efeitos.explosao(mundo, onde, Color("#cdb98e"), 40, 3.2, false)
	Efeitos.onda(mundo, meio + Vector3.UP * 0.2, Vector3.UP, Color("#cdb98e"), 4.5, 0.5)
	for alvo: Lobo in Alvos.perto(mundo, meio, 4.5):
		alvo.atordoar(2.5)
	jogador._ligeiro = maxf(jogador._ligeiro, 4.0)       # some no meio da poeira
	Som.no_mundo(mundo, "dash", meio, 0.0)


func _desarme() -> void:
	preparar("estocada", _lamina.bind(3.0, 9.0, 0.1), LARANJA)
	_recuperacao = 1.25
	for i in range(1, 8):
		agendar(0.12 * i, _corte_da_sequencia.bind(i))
	agendar(0.98, _desarmar)


func _corte_da_sequencia(i: int) -> void:
	jogador.boneco.golpear(["estocada", "fisgada"][i % 2], LARANJA)
	_lamina(3.0, 9.0, 0.1)
	_trilha(LARANJA, 0.7, -0.7 if i % 2 == 0 else 0.7)


func _desarmar() -> void:
	jogador.boneco.golpear("tesoura", LARANJA)
	for alvo in _lamina(3.2, 22.0, 0.0):
		if alvo._vivo():
			alvo.atordoar(4.0)
			Efeitos.numero(jogador.get_parent(), alvo.global_position + Vector3.UP * 2.3, "DESARMADO", LARANJA)
	jogador.tremer(0.09)


func mobilidade(dir: Vector3) -> bool:
	if jogador.vigor < 12.0:
		return true
	cancelar()
	jogador.vigor -= 12.0
	jogador.recarga_dash = 2.5
	var rumo := dir if dir.length() > 0.1 else frente()
	_puff(jogador.global_position)
	jogador.impulsionar(rumo, 5.0, 0.24, true, true)
	jogador.boneco.golpear("deslize", LARANJA)
	Som.tocar(jogador, "dash", -4.0)
	return true
