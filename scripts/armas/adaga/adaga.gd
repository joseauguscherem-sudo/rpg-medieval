class_name CombateAdaga
extends CombateArmas

const SOMBRA := Color("#8f57ca")
const LAMINA := Color("#e0adff")
const VENENO := Color("#9ad16a")


func basico() -> void:
	preparar("estocada", 0.075, 0.24, _corte.bind(2.12, 7.0, 0.26))


func especial(n: int) -> bool:
	match n:
		0:
			var alvo := jogador.alvo_em_foco()
			if alvo == null:
				alvo = jogador.buscar_alvo(20.0)
			if alvo == null or jogador.global_position.distance_to(alvo.global_position) > 20.0 or not linha_livre(jogador.global_position, alvo.global_position):
				return false
			var destino: Variant = _flanco(alvo)
			if destino == null:
				return false
			jogador.fixar_alvo(alvo)
			_puff(jogador.global_position)
			jogador.teletransportar(destino)
			jogador.virar_para(alvo.global_position)
			_puff(jogador.global_position)
			preparar("emboscada", 0.1, 0.40, _emboscada.bind(alvo))
		1: preparar("estocada", 0.075, 0.29, _corte.bind(2.5, 10.0, 0.14, true))
		2: preparar("leque", 0.09, 0.31, _lancar_adagas)
		3: preparar("danca", 0.16, 0.56, _danca)
	return true


func _flanco(alvo: Lobo) -> Variant:
	var centro := alvo.global_position
	var frente := Vector3(0, 0, -1).rotated(Vector3.UP, alvo._modelo.rotation.y)
	var lado := frente.cross(Vector3.UP)
	for direcao: Vector3 in [-frente, lado, -lado]:
		var p := centro + direcao * (0.86 + alvo._escala * 0.52)
		var solo: Variant = jogador.superficie_segura(p + Vector3.UP * 1.2, p - Vector3.UP * 1.65)
		if solo != null:
			return solo
	return null


func _emboscada(alvo: Lobo) -> void:
	if not is_instance_valid(alvo) or not alvo._vivo() or jogador.global_position.distance_to(alvo.global_position) > 2.85:
		return
	if not linha_livre(jogador.global_position, alvo.global_position):
		return
	var critico := randf() < minf(0.83, 0.62 + jogador.atributos["sorte"] * 0.025)
	var dano := 18.0 * jogador.multiplicador_dano() * (1.95 if critico else 1.0)
	_trilha(LAMINA, 0.48, 0.74)
	alvo.dano_area(dano, LAMINA)
	if critico:
		Efeitos.numero(jogador.get_parent(), alvo.global_position + Vector3.UP * 1.65, "CRÍTICO", Color("#f7d491"))
	jogador.foco = minf(1.0, jogador.foco + 0.12)


func _corte(alcance: float, dano: float, cone: float, veneno := false) -> void:
	_trilha(VENENO if veneno else LAMINA, 0.61, 0.74)
	for alvo in alvos_perto(alcance, cone):
		alvo.dano_area(dano * jogador.multiplicador_dano(), VENENO if veneno else LAMINA)
		if veneno:
			alvo.envenenar(3.0, 2.4)
		jogador.foco = minf(1.0, jogador.foco + 0.065)


func _danca() -> void:
	_trilha(LAMINA, 0.89, -0.60)
	_trilha(LAMINA, 0.97, 0.62, 0.07)
	_puff(jogador.global_position)
	for alvo in alvos_perto(3.65, -1.0):
		alvo.dano_area(29.0 * jogador.multiplicador_dano(), LAMINA)
		alvo.envenenar(2.5, 2.0)


func _trilha(cor: Color, raio: float, rolagem: float, atraso := 0.0) -> void:
	var frente := Vector3.FORWARD.rotated(Vector3.UP, jogador._yaw)
	var base := Basis.looking_at(frente, Vector3.UP) * Basis(Vector3.BACK, rolagem)
	var p := jogador.global_position + frente * 0.65 + Vector3.UP * 0.93
	Efeitos._corte(jogador.get_parent(), Transform3D(base, p), Efeitos.lua_mesh(raio, 0.085), cor, atraso)


func _puff(onde: Vector3) -> void:
	Efeitos.explosao(jogador.get_parent(), onde + Vector3.UP * 0.55, SOMBRA, 14, 1.55, false)


func _lancar_adagas() -> void:
	var de := jogador.global_position + Vector3.UP * 1.05
	for giro in [-0.26, 0.0, 0.26]:
		var dir := Vector3.FORWARD.rotated(Vector3.UP, jogador._yaw + giro)
		var proje := LaminaArremessada.new()
		proje.position = de
		proje.velocidade = dir * 34.0
		proje.dano = 13.0 * jogador.multiplicador_dano()
		proje.dono = jogador.get_rid()
		jogador.get_parent().add_child(proje)
