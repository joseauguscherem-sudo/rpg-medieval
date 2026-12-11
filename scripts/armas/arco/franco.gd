class_name CombateFranco
extends CombateArmas
## Franco-atirador (arco longo): quem fica firme bate muito mais forte e atravessa.
## Q flecha perfurante · E marca do caçador · F tiro de cobertura · R disparo de linha ·
## Shift firma os pés.

const FOLHA := Color("#b8f08a")
const FIRME := 0.9                    # parado esse tanto, o tiro fica firme
const POSTURA := 6.0

var _t := -1.0                        # relógio da puxada (-1 = sem puxar)
var _duracao := 0.45
var _soltar := Callable()
var _forte := false
var _parado := 0.0
var _postura := 0.0


func cor() -> Color:
	return FOLHA


func recargas_base() -> Array:
	return [7.0, 8.0, 10.0]


func recarga_do_shift() -> float:
	return 10.0


func velocidade_mult() -> float:
	return 0.35 if _postura > 0.0 else 1.0


func pode_correr() -> bool:
	return _postura <= 0.0


func zoom() -> float:
	return 48.0 if _postura > 0.0 else 0.0


func firme() -> bool:
	return _postura > 0.0 or _parado >= FIRME


func passar_tempo(delta: float) -> void:
	super(delta)
	var plano := Vector2(jogador.velocity.x, jogador.velocity.z).length()
	_parado = _parado + delta if plano < 0.6 and jogador.is_on_floor() else 0.0
	if _postura > 0.0:
		_postura -= delta
		if _postura <= 0.0:
			jogador.recarga_dash = 10.0
	_puxar_corda(delta)


func _puxar_corda(delta: float) -> void:
	if _t < 0.0:
		return
	_t += delta
	if _soltar.is_valid():
		var f := minf(1.0, _t / _duracao)
		if _forte:
			jogador.carregando = true
			jogador.carga = f
		else:
			jogador._t_tiro = f * (Jogador.TIRO_PUXAR - Jogador.TIRO_TENSAO)
		if f < 1.0:
			return
		var acao := _soltar
		_soltar = Callable()
		_t = 0.0
		jogador.carregando = false
		jogador.carga = 0.0
		jogador._soltou = true
		jogador._t_tiro = Jogador.TIRO_PUXAR
		jogador._soltando = 0.22
		acao.call()
	elif _t >= 0.22:
		_largar()
	else:
		jogador._t_tiro = Jogador.TIRO_PUXAR + _t
		jogador._soltando = maxf(0.0, 0.22 - _t)


func _largar() -> void:
	_t = -1.0
	_soltar = Callable()
	jogador._t_tiro = -1.0
	jogador._soltando = 0.0
	jogador.atirando = false
	jogador.carregando = false
	jogador.carga = 0.0


func cancelar() -> void:
	super()
	_largar()


func encerrar() -> void:
	super()
	_postura = 0.0
	_largar()


func _puxar(duracao: float, acao: Callable, forte := false) -> void:
	_duracao = duracao * (0.72 if _postura > 0.0 else 1.0) / (1.0 + 0.03 * jogador.atributos["mira"])
	_t = 0.0
	_forte = forte
	_soltar = acao
	_recuperacao = _duracao + 0.18
	jogador._soltou = false
	jogador.atirando = true
	jogador.visual.rotation.y = jogador._yaw
	Som.tocar(jogador, "arco_puxar", -6.0)


func atualizar(i: Dictionary, delta: float) -> void:
	super(i, delta)
	if _t >= 0.0:
		jogador.atirando = true
		jogador.visual.rotation.y = jogador._yaw


func basico() -> void:
	_puxar(0.45, _tiro)


func especial(n: int) -> bool:
	match n:
		0: _puxar(0.4, _perfurante)
		1: return _marcar()
		2: _puxar(0.35, _cobertura)
		3: _puxar(1.0, _linha, true)
	return true


func mobilidade(_dir: Vector3) -> bool:
	if _postura > 0.0:
		_postura = 0.0
		jogador.recarga_dash = 4.0
		return true
	_postura = POSTURA
	Efeitos.recado(jogador.get_parent(), jogador.global_position + Vector3.UP * 2.15, "FIRME", FOLHA)
	Efeitos.onda(jogador.get_parent(), jogador.global_position + Vector3.UP * 0.15, Vector3.UP, FOLHA, 1.2, 0.3)
	return true


func _saida() -> Vector3:
	if jogador.mirando:
		return jogador.camera.global_transform * Vector3(-0.05, -0.12, -0.75)
	var direita := Basis(Vector3.UP, jogador._yaw) * Vector3.RIGHT
	return jogador.global_position + Vector3(0, 1.4, 0) + frente() * 0.6 + direita * 0.12


func _flecha(base: float, ate: Vector3, velocidade := 62.0, tipo := "flecha") -> ProjetilJogador:
	var de := _saida()
	var rumo := ate - de
	if rumo.length() < 0.5:
		rumo = frente()
	var p := ProjetilJogador.new()
	p.combate = self
	p.tipo = tipo
	p.velocidade = rumo.normalized() * velocidade
	p.alcance = 60.0
	p.dano = base
	p.cor = FOLHA
	p.bonus_longe = jogador.bonus("longe")
	p.position = de
	jogador.get_parent().add_child(p)
	jogador.flechas_disparadas += 1
	return p


func _tiro() -> void:
	var cheio := firme()
	var p := _flecha(18.0 * (1.8 if cheio else 1.0), jogador.ponto_mirado())
	if cheio:
		p.perfura = 2
		p.cor = Color("#eaffd0")
		jogador.tremer(0.035)
	Som.tocar(jogador, "arco_soltar", -2.0 if cheio else -6.0, 0.1)


func _perfurante() -> void:
	var p := _flecha(40.0 * (1.4 if firme() else 1.0), jogador.ponto_mirado(), 75.0)
	p.perfura = 99
	p.cor = Color("#eaffd0")
	Efeitos.onda(jogador.get_parent(), _saida() + frente() * 0.4, frente(), FOLHA, 0.9, 0.2)
	Som.tocar(jogador, "arco_soltar", 0.0)
	jogador.tremer(0.05)


func _marcar() -> bool:
	var alvo := alvo_mirado(45.0)
	if alvo == null:
		jogador.avisar.emit("Mira num inimigo pra marcar", Color(0.85, 0.85, 0.8))
		return false
	alvo.marcar_presa(10.0, 0.4)
	preparar("apontar", func(): pass)
	Efeitos.numero(jogador.get_parent(), alvo.global_position + Vector3.UP * 2.4, "MARCADO +40%", Color("#ff8a7a"))
	Efeitos.onda(jogador.get_parent(), alvo.global_position + Vector3.UP, Vector3.UP, Color("#ff5a4a"), 1.6, 0.5)
	Som.tocar(jogador, "arco_puxar", -2.0)
	return true


func _cobertura() -> void:
	var meio := ponto_no_chao(32.0)
	Efeitos.onda(jogador.get_parent(), meio + Vector3.UP * 0.12, Vector3.UP, FOLHA, 4.2, 0.6)
	for n in 9:
		agendar(0.06 * n, _flecha_de_cobertura.bind(meio, n))


func _flecha_de_cobertura(meio: Vector3, n: int) -> void:
	var a := n * 2.4
	var r := 3.8 * sqrt(n / 9.0)
	var p := _flecha(10.0, meio + Vector3(cos(a) * r, 0.7, sin(a) * r), 55.0)
	p.ao_acertar = func(alvo: Lobo): alvo.lento = maxf(alvo.lento, 3.0)
	Som.tocar(jogador, "arco_soltar", -10.0, 0.2)


func _linha() -> void:
	var p := _flecha(150.0, jogador.ponto_mirado(), 95.0, "linha")
	p.largura = 1.4
	p.perfura = 99
	p.cor = Color("#9dff8a")
	Efeitos.onda(jogador.get_parent(), _saida() + frente() * 0.6, frente(), p.cor, 2.4, 0.4)
	Som.tocar(jogador, "arco_soltar", 4.0)
	Som.tocar(jogador, "explosao", -6.0)
	jogador.tremer(0.14)
	jogador._soco = 8.0


## Anel que fecha enquanto firma os pés; dourado quando o tiro está firme.
func desenhar_mira(mira: Control, c: Vector2) -> bool:
	var cheio := firme()
	var cor_da_mira := Color("#ffe08a") if cheio else Color(1, 1, 1, 0.8)
	mira.draw_circle(c, 2.0, cor_da_mira)
	mira.draw_arc(c, 13.0, 0, TAU, 40, Color(cor_da_mira, 0.35), 1.5, true)
	var parte := 1.0 if _postura > 0.0 else clampf(_parado / FIRME, 0.0, 1.0)
	mira.draw_arc(c, 13.0, -PI / 2.0, -PI / 2.0 + TAU * parte, 40, cor_da_mira, 2.5, true)
	if cheio:
		for d in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
			mira.draw_line(c + d * 16.0, c + d * 24.0, cor_da_mira, 2.0, true)
	return true
