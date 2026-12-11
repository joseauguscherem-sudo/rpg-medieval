class_name CombatePiromante
extends CombateCajado
## Piromante (cajado do vulcão): fogo de média e longa distância (mago não luta de perto).
## Q serpente de fogo · E poça de magma · F consome as chamas · R erupção · Shift rastro quente.

const FOGO := Color("#ff8a3a")
const MIOLO := Color("#ffd27a")
const DANO_DA_CHAMA := 2.0            # por carga, por segundo
const TETO_DE_CHAMAS := 6


func cor() -> Color:
	return FOGO


func recargas_base() -> Array:
	return [6.0, 9.0, 7.0]


func recarga_do_shift() -> float:
	return 8.0


func _queimar(alvo: Lobo, cargas: int) -> void:
	alvo.acumular("fogo", cargas, 4.0, DANO_DA_CHAMA * jogador.multiplicador_dano(), TETO_DE_CHAMAS)


func basico() -> void:
	preparar("raio_ponta", _brasa)


func especial(n: int) -> bool:
	match n:
		0: preparar("gelo", _serpente)
		1: preparar("fogo", _magma)
		2: preparar("repulsao", _consumir)
		3: preparar("tempestade", _erupcao)
	return true


func _brasa() -> void:
	var de := jogador.boneco.origem_magia()
	var rumo := jogador.ponto_mirado() - de
	if rumo.length() < 0.5:
		return
	var p := ProjetilJogador.new()
	p.combate = self
	p.tipo = "brasa"
	p.velocidade = rumo.normalized() * 34.0
	p.alcance = 32.0
	p.dano = 11.0
	p.cor = FOGO
	p.reforco_em_chama = 0.5
	p.ao_acertar = _queimar.bind(1)
	p.position = de
	jogador.get_parent().add_child(p)


## Uma linha de fogo que corre pelo chão pra frente.
func _serpente() -> void:
	var rumo := frente()
	var de := jogador.global_position
	var ja := {}
	for i in 14:
		var onde := de + rumo * (1.8 + 1.15 * i) + rumo.cross(Vector3.UP) * sin(i * 0.9) * 0.7
		agendar(0.035 * i, _labareda.bind(onde, ja))


func _labareda(onde: Vector3, ja: Dictionary) -> void:
	var mundo := jogador.get_parent()
	Efeitos.explosao(mundo, onde + Vector3.UP * 0.4, FOGO, 18, 2.6, false)
	var chama := MeshInstance3D.new()
	chama.mesh = MundoBase.cilindro_mesh(0.0, 0.42, 1.5, 6)
	chama.material_override = Efeitos.material_luz(FOGO, 0.8)
	chama.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mundo.add_child(chama)
	chama.global_position = onde + Vector3.UP * 0.7
	var t := chama.create_tween()
	t.tween_property(chama, "scale", Vector3(0.4, 0.1, 0.4), 0.45)
	t.tween_callback(chama.queue_free)
	for alvo: Lobo in Alvos.perto(mundo, onde, 1.6):
		if not ja.has(alvo):
			ja[alvo] = true
			golpear_alvo(alvo, 24.0, FOGO, 0.0, 0.07)
			if alvo._vivo():
				_queimar(alvo, 2)
	ferir_treino(onde, 1.2, -1.0, 6.0)


func _magma() -> void:
	var zona := ZonaJogador.new()
	zona.combate = self
	zona.aspecto = "magma"
	zona.raio = 3.3 * jogador.evolucao()
	zona.duracao = 6.0
	zona.cor = Color("#ff5a1f")
	zona.ao_pulsar = _queimar_a_poca
	zona.position = ponto_no_chao(25.0)
	jogador.get_parent().add_child(zona)
	Efeitos.explosao(jogador.get_parent(), zona.position + Vector3.UP * 0.5, FOGO, 40, 5.0, false)
	Som.no_mundo(jogador.get_parent(), "explosao", zona.position, -6.0)


func _queimar_a_poca(zona: ZonaJogador, dentro: Array[Lobo]) -> void:
	for alvo in dentro:
		alvo.dano_area(6.0 * jogador.multiplicador_dano(), FOGO)
		if alvo._vivo():
			_queimar(alvo, 1)
			alvo.lento = maxf(alvo.lento, 0.8)
		jogador.foco = minf(1.0, jogador.foco + 0.008)
	ferir_treino(zona.global_position, zona.raio, -1.0, 6.0)


## Estoura o que está queimando perto do ponto mirado: quanto mais chama, mais forte.
func _consumir() -> void:
	var mundo := jogador.get_parent()
	var meio := ponto_no_chao(28.0)
	Efeitos.onda(mundo, meio + Vector3.UP * 0.15, Vector3.UP, MIOLO, 3.2, 0.35)
	var ja := {}
	var estouros: Array = []
	for alvo: Lobo in Alvos.perto(mundo, meio, 10.0):
		var quantas: int = alvo.consumir("fogo")
		if quantas > 0:
			estouros.append([alvo, quantas, alvo.global_position])
			ja[alvo] = true
	for item: Array in estouros:
		var onde: Vector3 = item[2]
		golpear_alvo(item[0], 12.0 + 15.0 * item[1], MIOLO, 0.0, 0.0)
		Efeitos.onda(mundo, onde + Vector3.UP * 0.9, Vector3.UP, FOGO, 2.8, 0.35)
		Efeitos.explosao(mundo, onde + Vector3.UP, MIOLO, 16 + int(item[1]) * 6, 5.5, false)
		for vizinho: Lobo in Alvos.perto(mundo, onde, 2.8):
			if not ja.has(vizinho):
				golpear_alvo(vizinho, 14.0, FOGO, 0.0, 0.0)
	# o ponto mirado estoura mesmo sem ninguém queimando
	for alvo: Lobo in Alvos.perto(mundo, meio, 3.2):
		if not ja.has(alvo):
			golpear_alvo(alvo, 18.0, FOGO, 0.0, 0.05)
	ferir_treino(meio, 3.2, -1.0, 18.0)
	Efeitos.explosao(mundo, meio + Vector3.UP * 0.6, FOGO, 30, 5.0, false)
	Som.no_mundo(mundo, "explosao", meio, -2.0)
	jogador.tremer(0.08)


## Três círculos que se abrem um depois do outro: o meio apanha dos três.
func _erupcao() -> void:
	var meio := ponto_no_chao(28.0)
	var aviso := Efeitos.anel(6.8 * jogador.evolucao(), 0.09, MIOLO, 0.7)
	jogador.get_parent().add_child(aviso)
	aviso.global_position = meio + Vector3.UP * 0.1
	aviso.create_tween().tween_callback(aviso.queue_free).set_delay(1.2)
	for i in 3:
		agendar(0.4 * i, _circulo_de_lava.bind(meio, (2.6 + 2.1 * i) * jogador.evolucao(), i))


func _circulo_de_lava(meio: Vector3, raio: float, n: int) -> void:
	var mundo := jogador.get_parent()
	Efeitos.onda(mundo, meio + Vector3.UP * 0.2, Vector3.UP, FOGO, raio, 0.4)
	var colunas := 6 + n * 4
	for i in colunas:
		var a := TAU * i / colunas + n * 0.4
		var onde := meio + Vector3(cos(a), 0, sin(a)) * raio * 0.82
		var coluna := MeshInstance3D.new()
		coluna.mesh = MundoBase.cilindro_mesh(0.12, 0.5, 2.6, 6)
		coluna.material_override = Efeitos.material_luz(FOGO if i % 2 == 0 else MIOLO, 0.85)
		coluna.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mundo.add_child(coluna)
		coluna.global_position = onde + Vector3.UP * 0.2
		coluna.scale = Vector3(1, 0.1, 1)
		var t := coluna.create_tween()
		t.tween_property(coluna, "scale", Vector3(1, 1.15, 1), 0.12).set_trans(Tween.TRANS_BACK)
		t.tween_property(coluna, "scale", Vector3(0.2, 0.05, 0.2), 0.4)
		t.tween_callback(coluna.queue_free)
	Efeitos.explosao(mundo, meio + Vector3.UP * 0.6, FOGO, 34 + n * 14, 6.0, false)
	for alvo: Lobo in Alvos.perto(mundo, meio, raio):
		golpear_alvo(alvo, 30.0, FOGO, 0.0, 0.0)
		if alvo._vivo():
			_queimar(alvo, 2)
			alvo.atordoar(0.5)
	ferir_treino(meio, raio, -1.0, 30.0)
	Som.no_mundo(mundo, "explosao", meio, 0.0)
	jogador.tremer(0.12)


func mobilidade(dir: Vector3) -> bool:
	if jogador.vigor < 14.0:
		return true
	cancelar()
	jogador.vigor -= 14.0
	jogador.recarga_dash = 8.0
	var rumo := dir if dir.length() > 0.1 else frente()
	jogador.impulsionar(rumo, 8.0, 0.32, true, true)
	var de := jogador.global_position
	for i in 6:
		agendar(0.05 * i, _chao_quente.bind(de + rumo.normalized() * (0.6 + 1.35 * i)))
	Som.tocar(jogador, "dash", -2.0)
	return true


func _chao_quente(onde: Vector3) -> void:
	var zona := ZonaJogador.new()
	zona.combate = self
	zona.aspecto = "magma"
	zona.raio = 1.15
	zona.duracao = 3.0
	zona.cor = Color("#ff6a1f")
	zona.ao_pulsar = _queimar_a_poca
	zona.position = onde
	jogador.get_parent().add_child(zona)
	Efeitos.explosao(jogador.get_parent(), onde + Vector3.UP * 0.3, FOGO, 12, 2.4, false)
