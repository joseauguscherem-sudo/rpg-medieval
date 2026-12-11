class_name CombateDuelista
extends CombateEspada
## Duelista (florete): alcance, aparo e marca. Rápido e preciso, um alvo de cada vez.
## Q finta (salta no alvo e marca) · E aparo (anula e revida) · F revanche (cinco estocadas
## que curam) · R três estocadas · Shift passo lateral.

const FIO := Color("#bfd8ff")
const TEMPO_DO_APARO := 1.2

var _aparando := 0.0
var _afiado := 0.0                 # depois do passo lateral o próximo golpe bate mais forte
var _intocavel := 0.0


func cor() -> Color:
	return FIO


func recargas_base() -> Array:
	return [5.0, 6.0, 9.0]


func recarga_do_shift() -> float:
	return 1.6


func cancelar_recuperacao(habilidade: int) -> bool:
	return habilidade == 1                      # o aparo sai na hora que tu quiser


func passar_tempo(delta: float) -> void:
	super(delta)
	_aparando = maxf(0.0, _aparando - delta)
	_afiado = maxf(0.0, _afiado - delta)
	_intocavel = maxf(0.0, _intocavel - delta)


func basico() -> void:
	_combo = (_combo + 1) % 3 if Time.get_ticks_msec() < _fim_combo else 0
	_fim_combo = Time.get_ticks_msec() + 1200
	var estilo: String = ["estoque", "estoque2", "corte_volta"][_combo]
	preparar(estilo, _estocar.bind(3.3, [11.0, 11.0, 17.0][_combo], 0.55), FIO)


func especial(n: int) -> bool:
	match n:
		0: _finta()
		1:
			_aparando = TEMPO_DO_APARO
			preparar("aparo", func(): pass, FIO)
			Efeitos.onda(jogador.get_parent(), jogador.global_position + Vector3.UP * 1.1, frente(), FIO, 0.9, 0.3)
		2:
			preparar("rajada", func(): pass, FIO)
			for i in 5:
				agendar(0.08 + 0.14 * i, _revanche)
		3: return _tres_estocadas()
	return true


func mobilidade(dir: Vector3) -> bool:
	if jogador.vigor < 10.0:
		return true
	var rumo := dir if dir.length() > 0.1 else frente().rotated(Vector3.UP, -PI / 2.0)
	cancelar()
	jogador.vigor -= 10.0
	jogador.recarga_dash = 1.6
	jogador.impulsionar(rumo, 4.0, 0.18, true, true)
	_afiado = 2.0
	# inclina o corpo pro lado do passo
	var lado := 1.0 if rumo.dot(frente().rotated(Vector3.UP, PI / 2.0)) > 0.0 else -1.0
	var t := jogador.boneco.create_tween()
	t.tween_property(jogador.boneco, "rotation:z", 0.3 * lado, 0.08)
	t.tween_property(jogador.boneco, "rotation:z", 0.0, 0.16)
	Efeitos.explosao(jogador.get_parent(), jogador.global_position + Vector3.UP * 0.2, Color("#c8b89a"), 10, 1.4, false)
	Som.tocar(jogador, "dash", -6.0)
	return true


func proteger(dano: float, quem: Node3D) -> float:
	if _intocavel > 0.0:
		return 0.0
	if _aparando <= 0.0:
		return dano
	_aparando = 0.0
	recargas[1] = minf(recargas[1], 2.0)            # aparou: volta logo
	var mundo := jogador.get_parent()
	Efeitos.recado(mundo, jogador.global_position + Vector3.UP * 2.15, "APAROU!", FIO)
	Efeitos.explosao(mundo, jogador.global_position + Vector3.UP * 1.2 + frente() * 0.5, Color.WHITE, 20, 3.5, false)
	Som.no_mundo(mundo, "acerto", jogador.global_position + Vector3.UP, 4.0)
	if quem is Lobo and quem.global_position.distance_to(jogador.global_position) < 8.0:
		quem.atordoar(2.0)
		jogador.virar_para(quem.global_position)
		preparar("corte_alto", _revidar, FIO)
	return 0.0


func _revidar() -> void:
	var alvos := alvos_perto(3.4, 0.2)
	for alvo in alvos:
		golpear_alvo(alvo, 30.0, FIO, 0.1, 0.1)
	jogador.tremer(0.06)


func _estocar(alcance: float, dano: float, cone: float) -> void:
	if _afiado > 0.0:
		dano *= 1.5
		_afiado = 0.0
		Efeitos.recado(jogador.get_parent(), jogador.global_position + Vector3.UP * 2.15, "NA PONTA!", FIO)
	var alvos := alvos_perto(alcance, cone)
	for alvo in alvos:
		golpear_alvo(alvo, dano, FIO, 0.05, 0.065)
		if alvo._vivo():
			alvo.repelir(frente() * 1.6)
	ferir_treino(jogador.global_position, alcance, cone, dano)
	_risco(alcance)


## Fio de luz reto, pra estocada ser lida como estocada.
func _risco(alcance: float) -> void:
	var rumo := frente()
	var p := jogador.global_position + rumo * (alcance * 0.45) + Vector3.UP * 1.15
	Efeitos._corte(jogador.get_parent(), Transform3D(Basis.looking_at(rumo, Vector3.UP), p),
		Efeitos.risco_mesh(alcance * 0.24, 0.03), FIO, 0.0)


func _finta() -> void:
	var alvo := alvo_mirado(10.0)
	var rumo := frente()
	var distancia := 5.0
	if alvo:
		rumo = alvo.global_position - jogador.global_position
		rumo.y = 0.0
		distancia = maxf(0.0, rumo.length() - 1.7)
		jogador.virar_para(alvo.global_position)
	jogador.impulsionar(rumo, distancia, 0.2, true, true)
	preparar("finta", _espetar, FIO)
	Som.tocar(jogador, "dash", -5.0)


func _espetar() -> void:
	for alvo in alvos_perto(3.2, 0.35):
		alvo.marcar_presa(6.0, 0.25)
		golpear_alvo(alvo, 22.0, FIO, 0.08, 0.08)
	ferir_treino(jogador.global_position, 3.2, 0.35, 22.0)
	_risco(3.4)


func _revanche() -> void:
	var alvos := alvos_perto(3.4, 0.45)
	for alvo in alvos:
		golpear_alvo(alvo, 8.0, FIO, 0.0, 0.03)
	ferir_treino(jogador.global_position, 3.4, 0.45, 8.0)
	_risco(3.2)
	if not alvos.is_empty():
		var cura := jogador.vida_max * 0.03
		jogador.vida = minf(jogador.vida_max, jogador.vida + cura)
		Efeitos.recado(jogador.get_parent(), jogador.global_position + Vector3.UP * 2.15, "+%d" % roundi(cura), Color("#8fe08f"))


func _tres_estocadas() -> bool:
	var alvo := alvo_mirado(14.0)
	if alvo == null:
		jogador.avisar.emit("Mira num inimigo pra usar as Três estocadas", Color(0.85, 0.85, 0.8))
		return false
	_intocavel = 1.4
	jogador.fixar_alvo(alvo)
	preparar("misericordia", func(): pass, FIO)
	_recuperacao = 1.2
	_chegar(alvo)
	for i in 3:
		agendar(0.24 + 0.33 * i, _estocada_final.bind(alvo, i))
	return true


func _chegar(alvo: Lobo) -> void:
	var rumo := alvo.global_position - jogador.global_position
	rumo.y = 0.0
	jogador.virar_para(alvo.global_position)
	if rumo.length() > 2.0:
		jogador.impulsionar(rumo, rumo.length() - 1.7, 0.2, true, true)


## Sem tipo de propósito: o inimigo pode morrer (e sumir) no meio da sequência.
func _estocada_final(alvo: Variant, n: int) -> void:
	if not is_instance_valid(alvo) or not alvo._vivo():
		return
	_chegar(alvo)
	var dano: float = [26.0, 26.0, 46.0][n]
	if n == 0:
		alvo.marcar_presa(6.0, 0.25)
	if n == 2 and alvo.vida < alvo.vida_max * 0.35:
		dano *= 1.5
		Efeitos.numero(jogador.get_parent(), alvo.global_position + Vector3.UP * 2.2, "MISERICÓRDIA", FIO)
	golpear_alvo(alvo, dano, FIO, 0.08, 0.0)
	_risco(3.6)
	Efeitos.onda(jogador.get_parent(), alvo.global_position + Vector3.UP, frente(), FIO, 1.1 + n * 0.3, 0.25)
	jogador.tremer(0.04 + n * 0.03)
