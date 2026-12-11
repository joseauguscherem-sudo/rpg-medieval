class_name CombateBesteiro
extends CombateArmas
## Besteiro (besta de manivela): um virote forte por vez, com recarga que dá pra ver.
## Q virote pesado · E gira a manivela (recarga rápida) · F armadilha · R três virotes
## explosivos · Shift passo lateral (a recarga continua).

const BRASA := Color("#ffb36a")
const RECARGA := 1.15
const RECARGA_RAPIDA := 0.35
const MAXIMO_DE_ARMADILHAS := 3

var _carregando_virote := 0.0         # quanto falta pra besta ficar pronta
var _total := RECARGA
var _rapido := 0.0
var _armadilhas: Array = []


func cor() -> Color:
	return BRASA


func recargas_base() -> Array:
	return [7.0, 12.0, 6.0]


func recarga_do_shift() -> float:
	return 2.0


func zoom() -> float:
	return 48.0 if Input.is_action_pressed("mirar") and not jogador.em_menu else 0.0


func passar_tempo(delta: float) -> void:
	super(delta)
	_carregando_virote = maxf(0.0, _carregando_virote - delta)
	_rapido = maxf(0.0, _rapido - delta)


func pronta() -> bool:
	return _carregando_virote <= 0.0


func _virote(base: float, ate: Vector3, velocidade := 58.0) -> ProjetilJogador:
	var direita := Basis(Vector3.UP, jogador._yaw) * Vector3.RIGHT
	var de := jogador.global_position + Vector3(0, 1.38, 0) + frente() * 0.75 + direita * 0.2
	var rumo := ate - de
	if rumo.length() < 0.5:
		rumo = frente()
	var p := ProjetilJogador.new()
	p.combate = self
	p.tipo = "virote"
	p.velocidade = rumo.normalized() * velocidade
	p.alcance = 45.0
	p.dano = base
	p.cor = BRASA
	p.bonus_longe = jogador.bonus("longe")
	p.empurrao = 3.0
	p.position = de
	jogador.get_parent().add_child(p)
	jogador.flechas_disparadas += 1
	jogador.visual.rotation.y = jogador._yaw
	jogador.boneco.apontar_besta(1.4)
	jogador.tremer(0.03)
	Som.tocar(jogador, "arco_soltar", 2.0, 0.08)
	return p


func basico() -> void:
	if not pronta():
		return
	jogador.boneco.apontar_besta(1.6)
	preparar("besta_tiro", func(): pass)
	_virote(30.0, jogador.ponto_mirado())
	_total = RECARGA_RAPIDA if _rapido > 0.0 else RECARGA
	_carregando_virote = _total
	_recuperacao = 0.2
	agendar(0.2, _girar_manivela)


func _girar_manivela() -> void:
	if not pronta():
		jogador.boneco.golpear("besta_recarga_rapida" if _total < 0.5 else "besta_recarga")
		Som.tocar(jogador, "arco_puxar", -8.0)


func especial(n: int) -> bool:
	match n:
		0:
			preparar("besta_tiro", func(): pass)
			var p := _virote(52.0, jogador.ponto_mirado(), 66.0)
			p.empurrao = 10.0
			p.atordoa = 1.5
			p.perfura = 1
			p.cor = Color("#ffe0a8")
		1:
			_carregando_virote = 0.0
			_rapido = 6.0
			jogador.boneco.golpear("besta_recarga_rapida")
			Efeitos.recado(jogador.get_parent(), jogador.global_position + Vector3.UP * 2.15, "MANIVELA!", BRASA)
			Efeitos.onda(jogador.get_parent(), jogador.global_position + Vector3.UP, Vector3.UP, BRASA, 1.2, 0.3)
		2: preparar("armar", _armar)
		3:
			_recuperacao = 0.85
			for i in 3:
				agendar(0.05 + 0.27 * i, _virote_explosivo)
	return true


func _virote_explosivo() -> void:
	jogador.boneco.golpear("besta_tiro")
	var p := _virote(55.0, jogador.ponto_mirado(), 52.0)
	p.raio_explosao = 3.2
	p.empurrao = 6.0
	p.cor = Color("#ff7a3a")
	p.carga_da_ult = 0.0


func _armar() -> void:
	_armadilhas = _armadilhas.filter(func(a): return is_instance_valid(a) and not a.is_queued_for_deletion())
	while _armadilhas.size() >= MAXIMO_DE_ARMADILHAS:
		_armadilhas.pop_front().queue_free()
	var zona := ZonaJogador.new()
	zona.combate = self
	zona.aspecto = "armadilha"
	zona.raio = 2.0
	zona.duracao = 40.0
	zona.cor = BRASA
	zona.ao_disparar = _estourar_armadilha
	zona.position = ponto_no_chao(14.0)
	jogador.get_parent().add_child(zona)
	_armadilhas.append(zona)


func _estourar_armadilha(zona: ZonaJogador) -> void:
	var mundo := jogador.get_parent()
	var onde := zona.global_position
	for alvo: Lobo in Alvos.perto(mundo, onde, 2.8):
		golpear_alvo(alvo, 35.0, BRASA, 0.0, 0.05)
		if alvo._vivo():
			alvo.imobilizar(3.0, true, false)
			Efeitos.numero(mundo, alvo.global_position + Vector3.UP * 1.9, "PRESO", BRASA)
	Efeitos.onda(mundo, onde + Vector3.UP * 0.2, Vector3.UP, BRASA, 2.8, 0.35)
	Efeitos.explosao(mundo, onde + Vector3.UP * 0.4, BRASA, 30, 5.0, false)
	Som.no_mundo(mundo, "explosao", onde, -2.0)


func mobilidade(dir: Vector3) -> bool:
	if jogador.vigor < 10.0:
		return true
	jogador.vigor -= 10.0
	jogador.recarga_dash = 2.0
	var rumo := dir if dir.length() > 0.1 else frente().rotated(Vector3.UP, -PI / 2.0)
	jogador.impulsionar(rumo, 3.8, 0.2, true, true)
	Efeitos.explosao(jogador.get_parent(), jogador.global_position + Vector3.UP * 0.2, Color("#c8b89a"), 10, 1.4, false)
	Som.tocar(jogador, "dash", -6.0)
	return true


## Retículo com o arco da recarga em volta.
func desenhar_mira(mira: Control, c: Vector2) -> bool:
	var tinta := Color("#ffe0a8") if pronta() else Color(1, 1, 1, 0.45)
	mira.draw_circle(c, 2.0, tinta)
	for d in [Vector2.LEFT, Vector2.RIGHT, Vector2.DOWN]:
		mira.draw_line(c + d * 7.0, c + d * 15.0, tinta, 2.0, true)
	if not pronta():
		var parte := 1.0 - _carregando_virote / _total
		mira.draw_arc(c, 21.0, -PI / 2.0, -PI / 2.0 + TAU * parte, 40, BRASA, 3.0, true)
	return true
