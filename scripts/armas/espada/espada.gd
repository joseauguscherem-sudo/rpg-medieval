class_name CombateEspada
extends CombateArmas

const ACO := Color("#e8e9da")
const BRASA := Color("#ebad62")
var _combo := 0
var _fim_combo := 0


func cancelar_recuperacao(habilidade: int) -> bool:
	return habilidade == 2


func basico() -> void:
	_combo = (_combo + 1) % 3 if Time.get_ticks_msec() < _fim_combo else 0
	_fim_combo = Time.get_ticks_msec() + 1250
	var estilo: String = ["corte", "reves", "final"][_combo]
	preparar(estilo, _corte.bind(2.85, 12.0 + _combo * 3.0, 0.05, 0.09 if _combo == 2 else 0.05, true, [-0.7, 0.7, 0.0][_combo]))


func especial(n: int) -> bool:
	match n:
		0: preparar("giro", _girar)
		1: preparar("pesado", _pesado, BRASA)
		2:
			guarda = 1.65
			jogador.boneco.mostrar_guarda(guarda)
			_recuperacao = 0.17
		3: preparar("ruptura", _ruptura, BRASA)
	return true


func bloquear(dano: float) -> float:
	if guarda <= 0.0:
		return dano
	guarda = 0.0
	jogador.boneco.mostrar_guarda(0.0)
	Efeitos.explosao(jogador.get_parent(), jogador.global_position + Vector3.UP * 1.10, ACO, 14, 2.6, false)
	preparar("contra", _corte.bind(2.65, 13.0, -0.24, 0.07))
	return dano * 0.25


func concluir_investida() -> void:
	_corte(2.65, 12.0, 0.54, 0.07)


func _corte(alcance: float, dano: float, cone: float, pausa: float, basico_confirmavel := false, rolagem := 0.0, cor := Color("#9fd2ff")) -> void:
	var frente := Vector3.FORWARD.rotated(Vector3.UP, jogador._yaw)
	var final_do_combo := basico_confirmavel and rolagem == 0.0
	if final_do_combo:
		cor = Color("#ffe3a6")                       # o terceiro golpe sai quente e maior
	# o corte de energia sai da lâmina, voa pra frente freando e se desfaz; uma cópia mais fraca vai atrás (rastro)
	var onde := jogador.global_position + Vector3.UP * 1.05 + frente * 0.55
	var raio := alcance * (0.6 if final_do_combo else 0.5)
	var duracao := 0.4 if final_do_combo else 0.3
	OndaDeCorte.lancar(jogador.get_parent(), onde, frente, cor, raio, alcance * 1.0, duracao, rolagem, 0.0, 1.15 if final_do_combo else 1.0)
	OndaDeCorte.lancar(jogador.get_parent(), onde, frente, cor, raio * 0.88, alcance * 0.9, duracao, rolagem, 0.05, 0.5)
	var alvos := alvos_perto(alcance, cone)
	_ferir(alvos, dano, pausa)
	var treino := ferir_treino(jogador.global_position, alcance, cone, dano)
	if basico_confirmavel and (not alvos.is_empty() or treino > 0):
		jogador.poderes_da_forja.soltar_touros(jogador, dano)


func _pesado() -> void:
	var evolucao := jogador.evolucao()
	var frente := Vector3.FORWARD.rotated(Vector3.UP, jogador._yaw)
	var onde := jogador.global_position + frente * 1.7
	Efeitos.onda(jogador.get_parent(), onde + Vector3.UP * 0.1, Vector3.UP, BRASA, 1.9 * evolucao, 0.3)
	Efeitos.explosao(jogador.get_parent(), onde + Vector3.UP * 0.15, Color("#b9925f"), 16, 3.0, false)
	Vfx.tocar(jogador.get_parent(), "impacto2", onde + Vector3.UP * 0.3, BRASA, 0.9 * evolucao)
	_corte(3.35 * evolucao, 28.0, 0.60, 0.11, false, 0.0, Color("#ffb867"))


func _girar() -> void:
	var raio := 3.15 * jogador.evolucao()
	Efeitos.onda(jogador.get_parent(), jogador.global_position + Vector3.UP * 0.9, Vector3.UP, ACO, raio, 0.28)
	OndaDeCorte.girar(jogador.get_parent(), jogador.global_position + Vector3.UP * 0.95, raio, Color("#9fd2ff"))      # dois cortes girando em volta
	_ferir(alvos_perto(raio, -1.0), 17.0, 0.07)
	ferir_treino(jogador.global_position, raio, -1.0, 17.0)


func _ruptura() -> void:
	var de := jogador.global_position
	var frente := Vector3.FORWARD.rotated(Vector3.UP, jogador._yaw)
	var passos := roundi(5 * jogador.evolucao())
	for i in range(1, passos + 1):
		var p := de + frente * (i * 0.8) + Vector3.UP * 0.12
		Efeitos.explosao(jogador.get_parent(), p, BRASA, 10, 3.2, false)
		Efeitos._corte(jogador.get_parent(), Transform3D(Basis.looking_at(frente, Vector3.UP), p),
			Efeitos.risco_mesh(0.38, 0.09 * (-1 if i % 2 == 0 else 1)), BRASA, i * 0.025)
	var alcance := 0.8 * passos + 0.75
	_ferir(alvos_perto(alcance, 0.36), 38.0, 0.12)
	ferir_treino(de, alcance, 0.36, 38.0)
	jogador.tremer(0.1)


func _ferir(alvos: Array[Lobo], dano: float, pausa: float) -> void:
	for alvo in alvos:
		acertar(alvo, dano, ACO, pausa)
		# Impacto e recuo, sem aplicar raízes ou veneno.
		if alvo._vivo():
			var plano := alvo.global_position - jogador.global_position
			plano.y = 0.0
			alvo.repelir(plano.normalized() * (4.8 if dano > 25.0 else 1.9))
		jogador.foco = minf(1.0, jogador.foco + 0.065)
	if not alvos.is_empty():
		jogador.tremer(0.035 if dano < 25.0 else 0.08)
