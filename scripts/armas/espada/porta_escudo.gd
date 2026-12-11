class_name CombatePortaEscudo
extends CombateEspada
## Porta-Escudo (espada e escudo): o que aguenta a pancada. De frente já leva 25% menos.
## Q golpe de escudo (atordoa) · E guarda alta (absorve e devolve) · F juramento (círculo que
## protege e cura) · R avanço de muralha · Shift marcha protegida.

const OURO := Color("#ffd27a")
const TEMPO_DA_GUARDA := 2.1

var _marcha := false
var _alta := 0.0
var _absorvido := 0.0
var _intocavel := 0.0
var _circulo: ZonaJogador
var _arrastados: Array = []


func cor() -> Color:
	return OURO


func recargas_base() -> Array:
	return [6.0, 9.0, 14.0]


func recarga_do_shift() -> float:
	return 0.6


func cancelar_recuperacao(habilidade: int) -> bool:
	return habilidade == 1


func velocidade_mult() -> float:
	if _alta > 0.0:
		return 0.12
	return 0.62 if _marcha else 1.0


func pode_correr() -> bool:
	return not _marcha and _alta <= 0.0


func passar_tempo(delta: float) -> void:
	super(delta)
	_alta = maxf(0.0, _alta - delta)
	_intocavel = maxf(0.0, _intocavel - delta)
	jogador.boneco.erguer_escudo(_marcha or _alta > 0.0 or _intocavel > 0.0)


func cancelar() -> void:
	super()
	_alta = 0.0


func encerrar() -> void:
	super()
	_marcha = false
	_alta = 0.0
	jogador.boneco.erguer_escudo(false)
	if is_instance_valid(_circulo):
		_circulo.queue_free()


func basico() -> void:
	_combo = (_combo + 1) % 3 if Time.get_ticks_msec() < _fim_combo else 0
	_fim_combo = Time.get_ticks_msec() + 1250
	var estilo: String = ["corte_alto", "corte_volta", "pesado"][_combo]
	preparar(estilo, _corte.bind(2.75, [12.0, 13.0, 19.0][_combo], 0.2, 0.06, true))


func especial(n: int) -> bool:
	match n:
		0: preparar("escudada", _escudada)
		1:
			_alta = TEMPO_DA_GUARDA
			_absorvido = 0.0
			preparar("guarda_alta", _devolver, OURO)
		2: preparar("juramento", _jurar, OURO)
		3: _avancar()
	return true


func mobilidade(_dir: Vector3) -> bool:
	_marcha = not _marcha
	jogador.recarga_dash = 0.6
	Som.tocar(jogador, "acerto", -12.0, 0.2)
	Efeitos.recado(jogador.get_parent(), jogador.global_position + Vector3.UP * 2.15,
		"GUARDA ERGUIDA" if _marcha else "GUARDA BAIXA", OURO)
	return true


func _de_frente(quem: Node3D) -> bool:
	if quem == null or quem == jogador:
		return true
	var rumo := quem.global_position - jogador.global_position
	rumo.y = 0.0
	return rumo.length() < 0.1 or frente().dot(rumo.normalized()) > 0.2


func proteger(dano: float, quem: Node3D) -> float:
	if _intocavel > 0.0:
		return 0.0
	if is_instance_valid(_circulo) and _circulo.global_position.distance_to(jogador.global_position) < _circulo.raio:
		dano *= 0.6
	if _alta > 0.0:
		_absorvido += dano * 0.9
		Efeitos.explosao(jogador.get_parent(), jogador.global_position + Vector3.UP * 1.2 + frente() * 0.6, OURO, 14, 2.6, false)
		return dano * 0.1
	if _de_frente(quem):
		var parte := 0.3 if _marcha else 0.75
		if _marcha:
			Efeitos.explosao(jogador.get_parent(), jogador.global_position + Vector3.UP * 1.2 + frente() * 0.6, OURO, 8, 2.0, false)
		return dano * parte
	return dano


func _escudada() -> void:
	var alvos := alvos_perto(3.1, 0.35)
	for alvo in alvos:
		golpear_alvo(alvo, 18.0, OURO, 0.09, 0.08)
		if alvo._vivo():
			var rumo := alvo.global_position - jogador.global_position
			rumo.y = 0.0
			alvo.repelir(rumo.normalized() * 8.0)
			alvo.atordoar(2.0)
	ferir_treino(jogador.global_position, 3.1, 0.35, 18.0)
	Efeitos.onda(jogador.get_parent(), jogador.global_position + frente() * 1.4 + Vector3.UP, frente(), OURO, 1.8, 0.3)
	Som.no_mundo(jogador.get_parent(), "explosao", jogador.global_position, -8.0)
	jogador.tremer(0.06)


func _devolver() -> void:
	_alta = 0.0
	var forca := 20.0 + minf(90.0, _absorvido * 2.0)
	for alvo: Lobo in Alvos.perto(jogador.get_parent(), jogador.global_position, 4.6):
		golpear_alvo(alvo, forca, OURO, 0.0, 0.08)
		if alvo._vivo():
			var rumo := alvo.global_position - jogador.global_position
			rumo.y = 0.0
			alvo.repelir(rumo.normalized() * 7.0)
	ferir_treino(jogador.global_position, 4.6, -1.0, forca)
	var mundo := jogador.get_parent()
	Efeitos.onda(mundo, jogador.global_position + Vector3.UP * 0.2, Vector3.UP, OURO, 4.6, 0.45)
	Efeitos.explosao(mundo, jogador.global_position + Vector3.UP * 0.8, OURO, 36, 6.0, false)
	if _absorvido > 1.0:
		Efeitos.recado(mundo, jogador.global_position + Vector3.UP * 2.15, "DEVOLVIDO: %d" % roundi(forca), OURO)
	jogador.tremer(0.1)


func _jurar() -> void:
	if is_instance_valid(_circulo):
		_circulo.queue_free()
	_circulo = ZonaJogador.new()
	_circulo.combate = self
	_circulo.aspecto = "guarda"
	_circulo.raio = 4.5
	_circulo.duracao = 8.0
	_circulo.cor = OURO
	_circulo.ao_pulsar = _pulso_do_juramento
	_circulo.position = jogador.global_position
	jogador.get_parent().add_child(_circulo)
	Efeitos.onda(jogador.get_parent(), jogador.global_position + Vector3.UP * 0.2, Vector3.UP, OURO, 4.5, 0.4)


func _pulso_do_juramento(zona: ZonaJogador, dentro: Array[Lobo]) -> void:
	for alvo in dentro:
		alvo.lento = maxf(alvo.lento, 0.7)
	if zona.global_position.distance_to(jogador.global_position) < zona.raio and jogador.vida < jogador.vida_max:
		var cura := jogador.vida_max * 0.02
		jogador.vida = minf(jogador.vida_max, jogador.vida + cura)
		Efeitos.recado(jogador.get_parent(), jogador.global_position + Vector3.UP * 2.15, "+%d" % maxi(1, roundi(cura)), Color("#8fe08f"))


func _avancar() -> void:
	preparar("avanco", func(): pass, OURO)
	_intocavel = 0.95
	_arrastados.clear()
	jogador.impulsionar(frente(), 12.0, 0.8, true, true)
	for i in 9:
		agendar(0.05 + 0.09 * i, _arrastar)
	agendar(0.88, _derrubar)
	Som.tocar(jogador, "dash", -2.0)


func _arrastar() -> void:
	var ponta := jogador.global_position + frente() * 1.2
	for alvo: Lobo in Alvos.perto(jogador.get_parent(), ponta, 2.3):
		if not _arrastados.has(alvo):
			_arrastados.append(alvo)
			golpear_alvo(alvo, 42.0, OURO, 0.0, 0.0)
		if alvo._vivo():
			alvo.repelir(frente() * 13.0)
	ferir_treino(ponta, 1.6, -1.0, 12.0)
	Efeitos.explosao(jogador.get_parent(), jogador.global_position + Vector3.UP * 0.3, Color("#c8b89a"), 12, 2.6, false)


func _derrubar() -> void:
	for alvo: Variant in _arrastados:
		if is_instance_valid(alvo) and alvo._vivo():
			alvo.atordoar(2.5)
	_arrastados.clear()
	Efeitos.onda(jogador.get_parent(), jogador.global_position + frente() * 1.5 + Vector3.UP * 0.2, Vector3.UP, OURO, 3.0, 0.35)
	jogador.tremer(0.09)
