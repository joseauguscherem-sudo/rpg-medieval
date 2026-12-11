class_name CombateVenenista
extends CombateAdaga
## Venenista (adagas envenenadas): cada golpe deixa dose; as doses vão comendo a vida.
## Q dardo que atrasa · E dose corrosiva · F nuvem que espalha · R colheita (estoura as doses) ·
## Shift esquiva que deixa poça.

const VERDE := Color("#9fe06a")
const DANO_DA_DOSE := 1.5             # por dose, por segundo
const TETO_DE_DOSES := 8


func cor() -> Color:
	return VERDE


func recargas_base() -> Array:
	return [5.0, 6.0, 9.0]


func recarga_do_shift() -> float:
	return 4.0


func _dosar(alvo: Lobo, quantas: int) -> void:
	alvo.acumular("dose", quantas, 6.0, DANO_DA_DOSE * jogador.multiplicador_dano(), TETO_DE_DOSES)


func basico() -> void:
	_combo = (_combo + 1) % 4 if Time.get_ticks_msec() < _fim_combo else 0
	_fim_combo = Time.get_ticks_msec() + 900
	var estilo: String = ["estocada", "fisgada", "talho", "tesoura"][_combo]
	preparar(estilo, _picar.bind(2.2, 9.0 if estilo == "tesoura" else 5.0, 0.2, 2 if estilo == "tesoura" else 1), VERDE)


func _picar(alcance: float, dano: float, cone: float, doses: int) -> Array[Lobo]:
	var alvos := alvos_perto(alcance, cone)
	for alvo in alvos:
		golpear_alvo(alvo, dano, VERDE, 0.03, 0.05)
		if alvo._vivo():
			_dosar(alvo, doses)
	ferir_treino(jogador.global_position, alcance, cone, dano)
	return alvos


func especial(n: int) -> bool:
	match n:
		0: preparar("arremesso", _dardo, VERDE)
		1: preparar("veneno", _corrosiva, VERDE)
		2: preparar("giro", _espalhar, VERDE)
		3: return _colher()
	return true


func _dardo() -> void:
	var de := jogador.global_position + Vector3.UP * 1.35 + frente() * 0.5
	var rumo := jogador.ponto_mirado() - de
	if rumo.length() < 0.5:
		rumo = frente()
	var p := ProjetilJogador.new()
	p.combate = self
	p.tipo = "dardo"
	p.velocidade = rumo.normalized() * 34.0
	p.alcance = 28.0
	p.dano = 14.0
	p.cor = VERDE
	p.ao_acertar = func(alvo: Lobo):
		_dosar(alvo, 2)
		alvo.lento = maxf(alvo.lento, 4.0)
	p.position = de
	jogador.get_parent().add_child(p)
	Som.tocar(jogador, "arco_soltar", -8.0)


func _corrosiva() -> void:
	for alvo in _picar(2.8, 18.0, 0.15, 3):
		if alvo._vivo():
			alvo.marcar_presa(6.0, 0.2)
			Efeitos.numero(jogador.get_parent(), alvo.global_position + Vector3.UP * 2.1, "CORROÍDO", VERDE)


func _espalhar() -> void:
	var mundo := jogador.get_parent()
	var perto := Alvos.perto(mundo, jogador.global_position, 5.2)
	var maior := 0
	for alvo in perto:
		maior = maxi(maior, alvo.cargas["dose"])
	for alvo in perto:
		# quem tiver menos fica com o mesmo tanto do mais envenenado, mais duas
		golpear_alvo(alvo, 10.0, VERDE, 0.0, 0.05)
		if alvo._vivo():
			_dosar(alvo, maior - alvo.cargas["dose"] + 2)
	ferir_treino(jogador.global_position, 5.2, -1.0, 10.0)
	Efeitos.onda(mundo, jogador.global_position + Vector3.UP * 0.8, Vector3.UP, VERDE, 5.2, 0.5)
	for i in 6:
		var a := TAU * i / 6.0
		Efeitos.explosao(mundo, jogador.global_position + Vector3(cos(a) * 3.0, 0.8, sin(a) * 3.0), VERDE, 18, 1.8, false)


func _colher() -> bool:
	var mundo := jogador.get_parent()
	var marcados: Array[Lobo] = []
	for alvo: Lobo in Alvos.perto(mundo, jogador.global_position, 16.0):
		if alvo.cargas["dose"] > 0:
			marcados.append(alvo)
	if marcados.is_empty():
		jogador.avisar.emit("Ninguém envenenado por perto: dosa primeiro", Color(0.85, 0.85, 0.8))
		return false
	preparar("explodir", _estourar.bind(marcados), VERDE)
	return true


func _estourar(marcados: Array) -> void:
	var mundo := jogador.get_parent()
	for alvo: Variant in marcados:
		if not is_instance_valid(alvo) or not alvo._vivo():
			continue
		var doses: int = alvo.consumir("dose")
		var onde: Vector3 = alvo.global_position
		golpear_alvo(alvo, 20.0 + 13.0 * doses, VERDE, 0.0, 0.0)
		Efeitos.onda(mundo, onde + Vector3.UP * 0.8, Vector3.UP, VERDE, 2.6, 0.35)
		Efeitos.explosao(mundo, onde + Vector3.UP, VERDE, 14 + doses * 5, 4.5, false)
		_poca(onde, 2.0, 3.0)
	Som.no_mundo(mundo, "explosao", jogador.global_position, -3.0)
	jogador.tremer(0.1)


func _poca(onde: Vector3, raio: float, dura: float) -> void:
	var zona := ZonaJogador.new()
	zona.combate = self
	zona.raio = raio
	zona.duracao = dura
	zona.intervalo = 0.6
	zona.cor = Color("#5fae35")
	zona.ao_pulsar = func(_z: ZonaJogador, dentro: Array[Lobo]):
		for alvo in dentro:
			_dosar(alvo, 1)
	zona.position = Vector3(onde.x, onde.y, onde.z)
	jogador.get_parent().add_child(zona)


func mobilidade(dir: Vector3) -> bool:
	if jogador.vigor < 12.0:
		return true
	cancelar()
	jogador.vigor -= 12.0
	jogador.recarga_dash = 4.0
	var rumo := dir if dir.length() > 0.1 else -frente()
	_poca(jogador.global_position, 2.3, 5.0)
	jogador.boneco.rolar(jogador.visual.global_basis.inverse() * rumo.normalized())
	jogador.impulsionar(rumo, 5.0, 0.34, true, true)
	Som.tocar(jogador, "dash", -4.0)
	return true
