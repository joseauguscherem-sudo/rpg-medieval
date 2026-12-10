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
	var lado := 1.0 if _combo != 1 else -1.0
	preparar(["corte", "reves", "pesado"][_combo], [0.12, 0.12, 0.20][_combo], [0.37, 0.39, 0.56][_combo],
		_corte.bind(2.85, 12.0 + _combo * 3.0, 0.05, lado))


func especial(n: int) -> bool:
	match n:
		0: preparar("giro", 0.24, 0.62, _girar)
		1: preparar("pesado", 0.21, 0.55, _corte.bind(3.35, 28.0, 0.60, 0.0))
		2:
			guarda = 1.65
			jogador.boneco.mostrar_guarda(guarda)
			_recuperacao = 0.17
		3: preparar("ruptura", 0.31, 0.76, _ruptura)
	return true


func bloquear(dano: float) -> float:
	if guarda <= 0.0:
		return dano
	guarda = 0.0
	jogador.boneco.mostrar_guarda(0.0)
	Efeitos.explosao(jogador.get_parent(), jogador.global_position + Vector3.UP * 1.10, ACO, 10, 2.1, false)
	preparar("reves", 0.12, 0.34, _corte.bind(2.65, 13.0, -0.24, -1.0))
	return dano * 0.25


func concluir_investida() -> void:
	_corte(2.65, 12.0, 0.54, 0.0)


func _corte(alcance: float, dano: float, cone: float, lado: float) -> void:
	var frente := Vector3.FORWARD.rotated(Vector3.UP, jogador._yaw)
	var de := jogador.global_position + Vector3.UP * 1.01
	var base := Basis.looking_at(frente, Vector3.UP) * Basis(Vector3.BACK, -0.52 * lado if lado != 0.0 else 1.21)
	Efeitos._corte(jogador.get_parent(), Transform3D(base, de + frente * 1.1), Efeitos.lua_mesh(1.18, 0.15), ACO, 0.0)
	_ferir(alvos_perto(alcance, cone), dano)


func _girar() -> void:
	var de := jogador.global_position + Vector3.UP * 0.83
	var mundo := jogador.get_parent()
	for i in 4:
		var frente := Vector3.FORWARD.rotated(Vector3.UP, jogador._yaw + i * PI / 2.0)
		var base := Basis.looking_at(frente, Vector3.UP) * Basis(Vector3.RIGHT, PI / 2.0)
		Efeitos._corte(mundo, Transform3D(base, de + frente * 0.79), Efeitos.lua_mesh(1.25, 0.16), ACO, i * 0.028)
	_ferir(alvos_perto(3.15, -1.0), 17.0)


func _ruptura() -> void:
	var de := jogador.global_position
	var frente := Vector3.FORWARD.rotated(Vector3.UP, jogador._yaw)
	for i in range(1, 6):
		var p := de + frente * (i * 0.8) + Vector3.UP * 0.12
		Efeitos.explosao(jogador.get_parent(), p, BRASA, 8, 2.4, false)
		Efeitos._corte(jogador.get_parent(), Transform3D(Basis.looking_at(frente, Vector3.UP), p),
			Efeitos.risco_mesh(0.38, 0.09 * (-1 if i % 2 == 0 else 1)), BRASA, i * 0.025)
	_ferir(alvos_perto(4.75, 0.36), 38.0)


func _ferir(alvos: Array[Lobo], dano: float) -> void:
	for alvo in alvos:
		alvo.receber_impacto(dano * jogador.multiplicador_dano(), alvo.global_position + Vector3.UP * 0.67)
		# Impacto e recuo, sem aplicar raízes ou veneno.
		if alvo._vivo():
			var plano := alvo.global_position - jogador.global_position
			plano.y = 0.0
			alvo.repelir(plano.normalized() * (4.8 if dano > 25.0 else 1.9))
		jogador.foco = minf(1.0, jogador.foco + 0.065)
	if not alvos.is_empty():
		jogador.tremer(0.032 if dano < 25.0 else 0.065)
