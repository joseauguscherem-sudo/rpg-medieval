class_name CombateAdaga
extends CombateArmas

const SOMBRA := Color("#8f57ca")
const LAMINA := Color("#e0adff")
const VENENO := Color("#9ad16a")
var _combo := 0
var _fim_combo := 0


## Direita, esquerda, talho de volta e as duas em X.
func basico() -> void:
	_combo = (_combo + 1) % 4 if Time.get_ticks_msec() < _fim_combo else 0
	_fim_combo = Time.get_ticks_msec() + 900
	var estilo: String = ["estocada", "fisgada", "talho", "tesoura"][_combo]
	if estilo == "tesoura":
		preparar(estilo, _corte.bind(2.35, 13.0, 0.12))
	else:
		preparar(estilo, _corte.bind(2.12, 6.0, 0.26))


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
			preparar("emboscada", _emboscada.bind(alvo), LAMINA)
		1: preparar("veneno", _corte.bind(2.5, 10.0, 0.14, true), VENENO)
		2: preparar("leque", _lancar_adagas)
		3: preparar("danca", _chamar_clones)
	return true


## Um lugar livre nas costas do inimigo (se não der, de um dos lados).
func _flanco(alvo: Lobo) -> Variant:
	var centro := alvo.global_position
	# o lobo gira a carcaça; os bichos do pântano giram o modelo
	var rumo := alvo._carcaca.rotation.y + alvo._modelo.rotation.y
	var frente := Vector3(0, 0, -1).rotated(Vector3.UP, rumo)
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
	alvo.dano_area(dano, LAMINA, true)
	jogador.boneco.parar(0.1)
	jogador.tremer(0.06)
	if critico:
		Efeitos.numero(jogador.get_parent(), alvo.global_position + Vector3.UP * 1.65, "CRÍTICO", Color("#f7d491"))
		Vfx.tocar(jogador.get_parent(), "explosao2", alvo.global_position + Vector3.UP * 1.1, LAMINA, 1.0)
	jogador.foco = minf(1.0, jogador.foco + 0.12)


func _corte(alcance: float, dano: float, cone: float, veneno := false) -> void:
	var frente := Vector3.FORWARD.rotated(Vector3.UP, jogador._yaw)
	# três riscos rápidos em volta do alvo, na cor da lâmina (verde se for o corte envenenado)
	# três cortes de energia curtos e rápidos, em leque, que saem da lâmina e se desfazem
	var cor := VENENO if veneno else LAMINA
	var lado := frente.cross(Vector3.UP)
	var base := randf_range(-0.9, 0.9)
	for i in 3:
		OndaDeCorte.lancar(jogador.get_parent(), jogador.global_position + Vector3.UP * 1.0 + frente * 0.5 + lado * (i - 1) * 0.16, frente, cor,
			0.55 + alcance * 0.12, alcance * 0.85, 0.2, base + (i - 1) * 0.4, i * 0.025, 0.9)
	var alvos := alvos_perto(alcance, cone)
	for alvo in alvos:
		acertar(alvo, dano, VENENO if veneno else LAMINA, 0.035)
		if veneno:
			alvo.envenenar(3.0, 2.4 * jogador.multiplicador_dano())
		jogador.foco = minf(1.0, jogador.foco + 0.065)
	if not alvos.is_empty():
		jogador.tremer(0.018)
	ferir_treino(jogador.global_position, alcance, cone, dano)


## Ult: três cópias de sombra (quatro a partir do nível 10 da adaga) caçam por 16 s.
func _chamar_clones() -> void:
	jogador.get_tree().call_group("clones_da_sombra", "sumir")
	var quantos := 3 if jogador.nivel_arma() < 10 else 4
	for i in quantos:
		var clone := CloneSombra.new()
		clone.jogador = jogador
		clone.indice = i
		clone.total = quantos
		var angulo := TAU * i / quantos + jogador._yaw + PI / quantos
		clone.position = jogador.global_position + Vector3(cos(angulo), 0, sin(angulo)) * 1.4
		jogador.get_parent().add_child(clone)
	_trilha(LAMINA, 0.89, -0.60)
	_puff(jogador.global_position)
	jogador.tremer(0.05)


func _trilha(cor: Color, raio: float, rolagem: float, atraso := 0.0) -> void:
	var frente := Vector3.FORWARD.rotated(Vector3.UP, jogador._yaw)
	var base := Basis.looking_at(frente, Vector3.UP) * Basis(Vector3.BACK, rolagem)
	var p := jogador.global_position + frente * 0.65 + Vector3.UP * 0.93
	Efeitos._corte(jogador.get_parent(), Transform3D(base, p), Efeitos.lua_mesh(raio, 0.085), cor, atraso)


func _puff(onde: Vector3) -> void:
	Efeitos.explosao(jogador.get_parent(), onde + Vector3.UP * 0.55, SOMBRA, 14, 1.55, false)
	Vfx.tocar(jogador.get_parent(), "impacto", onde + Vector3.UP * 0.8, SOMBRA, 1.1)


func _lancar_adagas() -> void:
	var de := jogador.global_position + Vector3.UP * 1.05
	# a partir do nível 10 da adaga o leque abre em cinco
	var angulos := [-0.26, 0.0, 0.26] if jogador.nivel_arma() < 10 else [-0.44, -0.22, 0.0, 0.22, 0.44]
	for giro: float in angulos:
		var dir := Vector3.FORWARD.rotated(Vector3.UP, jogador._yaw + giro)
		var proje := LaminaArremessada.new()
		proje.position = de
		proje.velocidade = dir * 34.0
		proje.dano = 13.0 * jogador.multiplicador_dano()
		proje.dono = jogador.get_rid()
		jogador.get_parent().add_child(proje)
