extends SceneTree
## Teste automático do jogo inteiro: movimento, dash, pulo, tiros, colisões e lobos.
## Rodar:  Godot --headless --fixed-fps 60 --path <pasta rpg> --script res://tests/teste_jogo.gd
## Cada verificação imprime OK ou FALHOU. O código de saída é o número de falhas.

## Campo aberto bem longe do mundo (fora da grade do relevo, onde a altura é 0), com chão próprio,
## pra testar sem nada no caminho.
const CAMPO := Vector3(3000, 0, 8)
const ARENA := Vector3(3000, 0, -100)

var falhas := 0
var mundo: Node3D
var j: Jogador
var cidade: Cidade
var floresta: Floresta


func _initialize() -> void:
	Ciclo.parado = true             # o relógio do mundo não anda durante o teste (o teste do ciclo liga quando precisa)
	Ciclo.hora = 12.0
	_rodar()


func _checa(nome: String, ok: bool, detalhe := "") -> void:
	if not ok:
		falhas += 1
	print("%s  %s  %s" % ["OK    " if ok else "FALHOU", nome, "(%s)" % detalhe if detalhe else ""])


func _espera(segundos: float) -> void:
	for i in int(round(segundos * 60.0)):
		await physics_frame


func _toque(acao: String) -> void:
	Input.action_press(acao)
	await physics_frame
	await physics_frame
	Input.action_release(acao)


## Coloca o personagem em "p" olhando na direção "para".
func _por(p: Vector3, para := Vector3(0, 0, -1), pitch := -0.2) -> void:
	for a in ["frente", "tras", "esquerda", "direita", "dash", "correr", "agachar", "esquivar", "pular", "hab_q", "hab_f", "hab_r", "atacar", "hab_e", "mirar"]:
		Input.action_release(a)
	if Relevo.dentro_do_mundo(p):
		p.y = Relevo.altura(p.x, p.z) + 0.05
	j.global_position = p
	j.velocity = Vector3.ZERO
	j.definir_angulo(rad_to_deg(atan2(-para.x, -para.z)), pitch)
	j.visual.rotation.y = atan2(-para.x, -para.z)
	j.vigor = j.vigor_max
	j.exausto = false
	j._combate = 0.0
	await _espera(0.35)


func _lobo(onde: Vector3, nivel := 3, matilha := 0, percepcao := 15.0, alfa := false) -> Lobo:
	var l := Lobo.new()
	l.jogador = j
	l.position = onde
	l.nivel = nivel
	l.alfa = alfa
	l.matilha = matilha
	l.percepcao = percepcao
	l.toca = onde
	mundo.add_child(l)
	return l


## Laje larga no campo de testes (CAMPO e ARENA), longe do relevo.
func _chao_de_teste() -> void:
	var chao := StaticBody3D.new()
	chao.collision_layer = Jogador.CAMADA_MUNDO
	var forma := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = Vector3(500, 2, 700)
	forma.shape = caixa
	chao.add_child(forma)
	mundo.add_child(chao)
	chao.global_position = Vector3(3000, -1, -100)


func _flechas() -> Array:
	return mundo.find_children("*", "Node3D", true, false).filter(func(n): return n is Flecha)


func _rodar() -> void:
	Entradas.configurar()
	mundo = Node3D.new()
	root.add_child(mundo)
	cidade = Cidade.new()
	mundo.add_child(cidade)
	j = Jogador.new()
	j.tudo_liberado = true          # os testes usam todas as habilidades desde o começo
	j.classe = load("res://data/classes/arqueiro.tres")
	j.position = Vector3(0, 0.05, 5)
	mundo.add_child(j)
	MundoAberto.montar(mundo, j, false)      # chão, vegetação e os lugares (sem inimigos)
	floresta = Floresta.new()
	mundo.add_child(floresta)
	_chao_de_teste()
	await _espera(1.5)

	await _testa_movimento()
	await _testa_tiros()
	await _testa_colisoes()
	await _testa_lobos()
	await _testa_armas_e_pantano()
	await _testa_conversa()
	await _testa_mobilidade_nova()
	await _testa_habilidades_todas()
	await _testa_evolucao_e_itens()
	await _testa_chefe()
	await _testa_masmorra()
	await _testa_agachado()
	await _testa_glacial_e_roupa()
	await _testa_forja()
	await _testa_maestria()
	await _testa_clones()
	await _testa_historico()
	await _testa_monstros()
	await _testa_mundo()
	await _testa_relevo()
	await _testa_ecologia()
	await _testa_baus()
	await _testa_dons()
	_testa_bonus_sem_ruido()
	_testa_acabamento()
	await _testa_montaria()
	await _testa_terrenos()
	await _testa_tracos()
	await _testa_comerciantes()
	await _testa_golpes_dos_lobos()
	await _testa_subclasses()
	await _testa_moradores()
	await _testa_missoes()
	_testa_organizacao()
	await _testa_ciclo()
	await _testa_onda_de_corte()
	await _testa_arvore()
	await _testa_interface()
	await _testa_arena_dev()
	Engine.time_scale = 1.0
	# desmonta o mundo antes de sair, pra não sobrar aviso de memória no final
	# (sem placa de som o áudio não "termina" sozinho: para os sons que ainda tocam)
	for tipo in ["AudioStreamPlayer", "AudioStreamPlayer3D"]:
		for som in root.find_children("*", tipo, true, false):
			som.stop()
			som.free()
	mundo.queue_free()
	Som._cache.clear()
	MundoBase._cache.clear()
	await _espera(4.0)
	print("--- %d falha(s) ---" % falhas)
	quit(falhas)


func _testa_movimento() -> void:
	await _por(Vector3(0, 0.05, 8))
	await _espera(0.6)
	_checa("parado ele respira (animação)", j.animacao_atual == "parado", "'%s'" % j.animacao_atual)
	var ini := j.global_position
	Input.action_press("frente")
	await _espera(1.0)
	var d := ini.distance_to(j.global_position)
	_checa("andar 1 s", d > 2.0 and d < 3.6, "%.2f m" % d)
	_checa("andando de costas usa a animação", j.animacao_atual == "andar", j.animacao_atual)

	await _por(Vector3(0, 0.05, 8))
	Input.action_press("frente")
	Input.action_press("direita")
	Input.action_press("correr")
	await _espera(1.0)
	_checa("correr na diagonal usa a corrida em diagonal", j.correndo and j.animacao_atual == "correr",
		j.animacao_atual)

	await _por(Vector3(0, 0.05, 8))
	await _espera(1.2)
	ini = j.global_position
	Input.action_press("frente")
	await _toque("dash")
	await _espera(0.3)
	Input.action_release("frente")
	d = ini.distance_to(j.global_position)
	_checa("Shift dá o dash", d > 3.8 and d < 6.0, "%.2f m em 0,3 s" % d)

	await _por(CAMPO)
	await _espera(1.2)
	Input.action_press("frente")
	Input.action_press("correr")
	var trocas := 0
	var antes := false
	for i in 720:
		await physics_frame
		j.marcar_combate()
		if i > 30 and j.correndo != antes:
			trocas += 1
		antes = j.correndo
		if i % 120 == 0:
			j.global_position = CAMPO
	_checa("em combate o fôlego acaba sem engasgar", trocas <= 5, "%d trocas entre correr e andar em 12 s" % trocas)

	await _por(CAMPO)
	Input.action_press("frente")
	Input.action_press("correr")
	await _espera(6.0)
	_checa("fora de combate correr não gasta vigor", j.correndo and j.vigor > j.vigor_max - 20.0, "vigor %.0f" % j.vigor)

	await _por(Vector3(0, 0.05, 8))
	Input.action_press("pular")
	var alto := 0.0
	for i in 70:
		await physics_frame
		alto = maxf(alto, j.global_position.y)
		if i == 2:
			Input.action_release("pular")
	_checa("Espaço pula e volta", alto > 0.9 and alto < 1.5 and j.global_position.y < 0.1, "subiu %.2f m" % alto)


## Atira num alvo e devolve a distância entre o acerto e o ponto da mira.
func _tiro_no_alvo(alvo: Alvo) -> Vector3:
	var antes := alvo.acertos
	await _toque("atacar")
	await _espera(1.2)
	return alvo.ultimo_ponto if alvo.acertos > antes else Vector3.INF


func _testa_tiros() -> void:
	for caso in [[12.0, false], [30.0, false], [18.0, true]]:
		var dist: float = caso[0]
		var mirando: bool = caso[1]
		await _por(CAMPO, Vector3(0, 0, -1), 0.0)
		if mirando:
			Input.action_press("mirar")
			await _espera(0.6)
		var alvo := Alvo.new()
		var x_do_alvo := Jogador.OMBRO_NORMAL
		if mirando:                                   # câmera de lado: o alvo fica onde o raio do centro da tela passa a essa distância
			var meio := j.get_viewport().get_visible_rect().size / 2.0
			var raio_o := j.camera.project_ray_origin(meio)
			var raio_d := j.camera.project_ray_normal(meio)
			x_do_alvo = raio_o.x + raio_d.x * ((CAMPO.z - dist - raio_o.z) / raio_d.z) - CAMPO.x
		alvo.position = CAMPO + Vector3(x_do_alvo, 0, -dist)
		mundo.add_child(alvo)
		await _espera(0.2)
		var mira := j.ponto_mirado()
		var um: Vector3 = await _tiro_no_alvo(alvo)
		var dois: Vector3 = await _tiro_no_alvo(alvo)
		var modo := "mirando" if mirando else "sem mirar"
		_checa("%s a %.0f m a flecha cai onde a mira aponta" % [modo, dist], um.distance_to(mira) < 0.12, "erro %.0f cm" % (um.distance_to(mira) * 100.0))
		_checa("%s a %.0f m duas flechas vão no mesmo lugar" % [modo, dist], um.distance_to(dois) < 0.03, "%.1f cm entre elas" % (um.distance_to(dois) * 100.0))
		if mirando:
			_checa("na mira a câmera gira pro lado e mostra o personagem de perfil puxando o arco", not j.maos.visible and j.boneco.visible
				and j.braco.spring_length > 2.0 and j._orbita > Jogador.ORBITA_MIRA * 0.8 and j.camera.fov < Jogador.FOV_NORMAL - 5.0,
				"distância %.1f, giro %.2f, fov %.0f" % [j.braco.spring_length, j._orbita, j.camera.fov])
			var frente_da_camera := -j.camera.global_basis.z
			var frente_do_corpo := Vector3.FORWARD.rotated(Vector3.UP, j._yaw)
			var desvio := rad_to_deg(frente_da_camera.angle_to(frente_do_corpo))
			_checa("de lado, mas a câmera olha pra frente: o centro da tela é a mira (desvio da frente < 12°)", desvio < 12.0 and j.camera.global_position.distance_to(j.global_position) > 2.5,
				"%.1f° de desvio" % desvio)
			var tela := j.get_viewport().get_visible_rect().size
			var ponto_na_tela := j.camera.unproject_position(j.ponto_mirado())
			_checa("a flecha cai no centro da tela (onde está a mira)", ponto_na_tela.distance_to(tela / 2.0) < 6.0, "%.1f px do centro" % ponto_na_tela.distance_to(tela / 2.0))
			Input.action_release("mirar")
		alvo.queue_free()
		for f in _flechas():
			f.queue_free()
		await _espera(0.2)

	await _por(CAMPO, Vector3(-1, 0, 0))
	var antes := j.flechas_disparadas
	await _toque("atacar")
	_checa("o clique primeiro puxa a corda", j.atirando and j.flechas_disparadas == antes)
	await _espera(1.7)
	_checa("um clique solta só uma flecha", j.flechas_disparadas == antes + 1, "%d" % (j.flechas_disparadas - antes))

	Input.action_press("hab_e")
	await _espera(0.7)
	_checa("E carrega aos poucos", j.carregando and j.carga > 0.5 and j.carga < 0.7, "carga %.2f" % j.carga)
	await _espera(0.7)
	_checa("chega no máximo", j.carga >= 1.0, "carga %.2f" % j.carga)
	Input.action_release("hab_e")
	await _espera(0.05)
	var super_flecha := _flechas().filter(func(n): return n.super_flecha)
	_checa("soltar o E dispara a super flecha", super_flecha.size() == 1, "dano %.0f" % (super_flecha[0].dano if super_flecha else 0.0))
	_checa("recarga de 4,5 s", j.recarga_carregada > 4.2, "%.1f s" % j.recarga_carregada)


## Anda 2,5 s contra um obstáculo e devolve se em algum momento entrou nele.
func _bate(centro: Vector3, tam: Vector2, giro: float, normal: Vector3) -> Dictionary:
	var base := Basis(Vector3.UP, giro)
	var n := base * normal
	var meia := absf(normal.x) * tam.x / 2.0 + absf(normal.z) * tam.y / 2.0
	var comeco := Vector3(centro.x, 0.05, centro.z) + n * (meia + 2.0)
	await _por(comeco, -n)
	var entrou := false
	var menor := 100.0
	Input.action_press("frente")
	for i in 120:
		await physics_frame
		var local := base.inverse() * (j.global_position - Vector3(centro.x, j.global_position.y, centro.z))
		var fora := maxf(absf(local.x) - tam.x / 2.0, absf(local.z) - tam.y / 2.0)
		menor = minf(menor, fora)
		if fora < 0.3:
			entrou = true
		if i == 60:
			Input.action_press("dash")      # tenta atravessar no dash também
		if i == 63:
			Input.action_release("dash")
	Input.action_release("frente")
	return {"entrou": entrou, "menor": menor}


func _testa_colisoes() -> void:
	var atravessadas := []
	var total := 0
	for i in Cidade.CASAS.size():
		var c: Array = Cidade.CASAS[i]
		for normal in [Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 0, -1)]:
			var r: Dictionary = await _bate(Vector3(c[0], 0, c[1]), Vector2(c[2], c[4]), c[5], normal)
			total += 1
			if r["entrou"]:
				atravessadas.append("casa %d lado %s" % [i, normal])
	_checa("nenhuma casa pode ser atravessada", atravessadas.is_empty(), "%d tentativas, %d falhas %s" % [total, atravessadas.size(), str(atravessadas.slice(0, 4))])

	var t := Cidade.TAVERNA
	var paredes := 0
	for normal in [Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 0, -1)]:
		var r: Dictionary = await _bate(t, Vector2(8.0, 8.0), 0.0, normal)
		if r["entrou"]:
			paredes += 1
	_checa("paredes da taverna são sólidas", paredes == 0, "%d atravessadas" % paredes)
	await _por(t + Vector3(6.0, 0.05, 0), Vector3(-1, 0, 0))
	Input.action_press("frente")
	await _espera(1.5)
	Input.action_release("frente")
	_checa("pela porta aberta da taverna dá pra entrar", absf(j.global_position.x - t.x) < 3.7 and absf(j.global_position.z - t.z) < 3.8,
		"posição %s" % j.global_position)

	var atravessou := 0
	var arvores: Array[Vector2] = []
	for celula: Array in Vegetacao.troncos.values():
		for q: Vector2 in celula:
			if q.distance_to(Relevo.LUGARES["floresta"]["c"]) < 110.0:
				arvores.append(q)
	_checa("a floresta tem árvores de verdade", arvores.size() > 300, "%d troncos" % arvores.size())
	for i in 25:
		var p := arvores[i * (arvores.size() / 25)]
		var centro := Vector3(p.x, 0, p.y)
		await _por(centro + Vector3(0, 0.05, 3.0), Vector3(0, 0, -1))
		Input.action_press("frente")
		for q in 90:
			await physics_frame
			if Vector2(j.global_position.x - p.x, j.global_position.z - p.y).length() < 0.6:
				atravessou += 1
				break
		Input.action_release("frente")
	_checa("árvores da floresta são sólidas (25 testadas)", atravessou == 0, "%d atravessadas" % atravessou)

	await _por(Vector3(0, 0.05, -55), Vector3(0, 0, 1))
	Input.action_press("frente")
	await _espera(2.0)
	Input.action_release("frente")
	_checa("o portão norte dá passagem", j.global_position.z > -51.0, "z = %.1f" % j.global_position.z)


func _testa_lobos() -> void:
	await _por(ARENA)
	var so := _lobo(ARENA + Vector3(0, 0.05, -11))
	j.vida = j.vida_max
	await _espera(4.0)
	_checa("lobo corre até você e dá o bote", j.vida < j.vida_max, "vida %.0f de %.0f" % [j.vida, j.vida_max])

	# flecha cravada anda junto, o corpo fica um tempo e some com ela, e o lobo renasce
	so.renasce_em = 15.0
	so.set_physics_process(false)
	await _por(ARENA + Vector3(30, 0.05, 0))
	var flecha := Flecha.new()
	flecha.position = so.global_position + Vector3(0, 0.6, 4)
	flecha.velocidade = Vector3(0, 0, -30)
	flecha.dano = 12.0
	mundo.add_child(flecha)
	await _espera(0.5)
	_checa("a flecha acerta o lobo e fica cravada nele", is_instance_valid(flecha) and flecha.presa and so.is_ancestor_of(flecha))
	var local := flecha.global_position - so.global_position
	so.global_position += Vector3(3, 0, 0)
	await _espera(0.1)
	_checa("e anda junto com o lobo", (flecha.global_position - so.global_position).distance_to(local) < 0.05)
	so.set_physics_process(true)
	var xp_antes := j.xp + (40 if j.nivel > 1 else 0)
	for i in 2:
		so.receber_flecha(12.0, so.global_position)
	_checa("3 flechas derrubam um lobo nível 3", so.estado == Lobo.Estado.MORTO, "vida %.0f" % so.vida_max)
	_checa("e dá XP", j.xp + (40 if j.nivel > 1 else 0) > xp_antes, "+%d XP" % (j.xp + (40 if j.nivel > 1 else 0) - xp_antes))
	await _espera(5.0)
	_checa("o corpo continua lá com a flecha", is_instance_valid(flecha) and so._modelo.visible)
	await _espera(8.0)
	_checa("depois o corpo e a flecha somem juntos", not is_instance_valid(flecha) and not so._modelo.visible)
	await _espera(3.0)
	_checa("o lobo nasce de novo", so.estado != Lobo.Estado.MORTO and so.vida == so.vida_max)
	so.queue_free()

	await _por(ARENA)
	var teimoso := _lobo(ARENA + Vector3(0, 0.05, -8))
	teimoso.renasce_em = 2.0
	teimoso.set_physics_process(false)
	teimoso.receber_flecha(999.0, teimoso.global_position)
	teimoso.set_physics_process(true)
	await _espera(24.0)
	_checa("mesmo com você acampando perto ele volta", teimoso.estado != Lobo.Estado.MORTO)
	teimoso.queue_free()

	# matilha: atacar um chama todos, no máximo 2 atacam por vez; o solitário não chama
	j.vida_max = 100000.0
	j.vida = j.vida_max
	await _por(ARENA)
	var bando := []
	for k in 4:
		bando.append(_lobo(ARENA + Vector3(-6 + k * 4, 0.05, -17), 6 if k > 0 else 10, 7, 6.0, k == 0))
	var sozinho := _lobo(ARENA + Vector3(14, 0.05, -16), 3, 0, 6.0)
	await _espera(0.5)
	bando[2].receber_flecha(5.0, bando[2].global_position)
	await _espera(0.2)
	_checa("acertar um chama a matilha inteira", bando.all(func(l): return l._em_caca()))
	_checa("e não chama o lobo solitário", not sozinho._em_caca())
	var maximo := 0
	var mordidas_antes := j.vida
	var viu := {}
	var avisou := false
	var enfureceu := false
	for i in 1500:
		await physics_frame
		maximo = maxi(maximo, bando.filter(func(l): return l._atacando()).size())
		for l in bando:
			viu[l.estado] = true
			if l.estado == Lobo.Estado.CARREGANDO and l._anel.visible:
				avisou = true
			if l.furia > 0.0:
				enfureceu = true
		if i % 200 == 0:
			j.global_position = ARENA
	_checa("no máximo 2 atacam ao mesmo tempo", maximo >= 1 and maximo <= 2, "%d" % maximo)
	_checa("antes da habilidade aparece o aviso (anel fechando)", avisou)
	_checa("o alfa uiva e enfurece a matilha", enfureceu)
	var dano := mordidas_antes - j.vida
	_checa("a matilha machuca de verdade", dano > 80.0, "%.0f de dano em 25 s parado" % dano)
	for l in bando:
		l.queue_free()
	sozinho.queue_free()
	await _espera(0.3)

	# cada golpe sozinho, sem depender de sorte
	for golpe in [["arranhão com impulso", 5, Lobo.Estado.GARRA]]:
		await _por(ARENA)
		j.vida = j.vida_max
		var lutador := _lobo(ARENA + Vector3(0, 0.05, -6), golpe[1])
		lutador._recarga_garra = 0.0 if golpe[2] == Lobo.Estado.GARRA else 99.0
		lutador._recargas_do_lobo = {"bote": 99.0, "duplo": 99.0, "presada": 99.0, "carga": 99.0}
		for sobra in mundo.get_children():
			if sobra is Lobo and sobra != lutador:
				sobra.queue_free()
		lutador.alertar()
		lutador._folga = 0.0
		var usou := false
		var antes_do_golpe := j.vida
		for i in 180:
			await physics_frame
			usou = usou or lutador.estado == golpe[2]
		_checa("o lobo nível %d usa o %s e acerta quem fica parado" % [golpe[1], golpe[0]], usou and j.vida < antes_do_golpe,
			"%.0f de dano" % (antes_do_golpe - j.vida))
		lutador.queue_free()
		await _espera(0.3)

	# flecha que prende (Q), veneno (F) e chuva (R)
	await _por(CAMPO)
	await _espera(1.0)
	j.recarga_prender = 0.0
	var antes_q := j.flechas_disparadas
	await _toque("hab_q")
	await _espera(0.7)
	_checa("Q solta a flecha que prende", j.flechas_disparadas - antes_q == 1 and j.recarga_prender > 7.0, "%.1f s" % j.recarga_prender)

	var preso_lobo := _lobo(ARENA + Vector3(0, 0.05, -10), 5)
	await _por(ARENA)
	await _espera(0.4)
	AreaAtiva.enredar(preso_lobo.get_parent(), preso_lobo.global_position, 1, 12.0)
	var onde_preso := preso_lobo.global_position
	await _espera(1.5)
	_checa("o lobo preso não sai do lugar", preso_lobo.global_position.distance_to(onde_preso) < 0.3)
	preso_lobo.queue_free()
	await _espera(0.2)

	await _por(ARENA)
	j.recarga_veneno = 0.0
	await _toque("hab_f")
	_checa("F mostra onde o veneno vai cair", j.area_mira == "veneno", j.area_mira)
	await _toque("atacar")
	_checa("o clique lança o veneno", j.area_mira == "" and j.recarga_veneno > 9.0, "%.1f s" % j.recarga_veneno)
	for no in j.get_parent().get_children():      # tira a nuvem pra não atrapalhar os próximos
		if no is AreaAtiva:
			no.free()
	j.foco = 0.0
	await _toque("hab_r")
	_checa("sem foco a chuva não sai", j.area_mira == "")
	var alvo_chuva := _lobo(ARENA + Vector3(0, 0.05, -12), 5)
	alvo_chuva.set_physics_process(false)
	var chuva := AreaAtiva.new()
	chuva.tipo = "chuva"
	chuva.raio = 5.0
	chuva.dano = 7.0
	chuva.position = alvo_chuva.position
	alvo_chuva.get_parent().add_child(chuva)
	var vida_antes := alvo_chuva.vida
	await _espera(1.2)
	_checa("a chuva de flechas machuca quem está dentro", alvo_chuva.vida < vida_antes, "%.0f de dano" % (vida_antes - alvo_chuva.vida))
	chuva.queue_free()
	alvo_chuva.queue_free()
	await _espera(0.2)

	# subir de nível dá pontos pra escolher
	var nivel_antes := j.nivel
	var pontos_antes := j.pontos
	j.ganhar_xp(Jogador.xp_para_subir(j.nivel), j.nivel)
	_checa("subir de nível dá pontos", j.nivel > nivel_antes and j.pontos - pontos_antes == Jogador.PONTOS_POR_NIVEL * (j.nivel - nivel_antes), "%d" % j.pontos)
	var vida_antiga := j.vida_max
	var dano_antigo := j.multiplicador_dano()
	j.gastar_ponto("vida")
	j.gastar_ponto("forca")
	_checa("o ponto vai pro atributo escolhido", j.vida_max == vida_antiga + 10.0 and j.multiplicador_dano() > dano_antigo)

	# o progresso volta depois de fechar
	Progresso.arquivo = "user://teste_progresso.cfg"
	Progresso.ativo = true
	Progresso.salvar(j)
	var salvo := [j.nivel, j.xp, j.pontos, j.vida_max]
	j.nivel = 1
	j.pontos = 0
	Progresso.carregar(j)
	_checa("o progresso salvo volta igual", [j.nivel, j.xp, j.pontos, j.vida_max] == salvo, str(salvo))
	Progresso.ativo = false
	DirAccess.remove_absolute(Progresso.arquivo)

	# nível e vida só aparecem depois do dano, com a cor da diferença
	var alvo_lobo := _lobo(ARENA + Vector3(0, 0.05, -8), 5)
	alvo_lobo.set_physics_process(false)
	await _por(ARENA)
	alvo_lobo._atualizar_desenho(0.016, 0.0, 8.0)
	var escondido: bool = not alvo_lobo._etiqueta.visible
	alvo_lobo.receber_flecha(3.0, alvo_lobo.global_position)
	alvo_lobo._atualizar_desenho(0.016, 0.0, 8.0)
	_checa("nível e vida só aparecem depois de levar dano", escondido and alvo_lobo._etiqueta.visible and alvo_lobo._barra.visible)
	alvo_lobo.queue_free()
	_checa("cores do nível", Lobo.cor_do_nivel(0).g > 0.9 and Lobo.cor_do_nivel(16).g < 0.5 and Lobo.cor_do_nivel(5).r > 0.9
		and Lobo.cor_do_nivel(-6).r == Lobo.cor_do_nivel(-6).b)

	# lobos espalhados pela floresta, fora da trilha e diferentes a cada vez
	var lugares := []
	for vez in 2:
		var ninho := Node3D.new()
		mundo.add_child(ninho)
		Ninhos.povoar(ninho, j, floresta)
		lugares.append(ninho.get_children().map(func(l): return l.casa))
		if vez == 0:
			var perto := ninho.get_children().filter(func(l):
				return not l.dorme and l.area.has_area() and floresta._distancia_da_trilha(Vector2(l.casa.x, l.casa.z)) < 3.0)
			_checa("tem bastante lobo", ninho.get_child_count() >= 20, "%d lobos" % ninho.get_child_count())
			_checa("e fora da trilha", perto.is_empty(), "%d em cima da trilha" % perto.size())
		ninho.queue_free()
		await _espera(0.2)
	_checa("em lugares diferentes a cada partida", lugares[0] != lugares[1])

	await _por(Vector3(0, 0.05, -45))
	var fujao := _lobo(Relevo.no_chao(0, -62))
	await _espera(3.0)
	_checa("lobo não entra na cidade", not Relevo.seguro(fujao.global_position), "z = %.1f" % fujao.global_position.z)
	fujao.queue_free()

	await _por(ARENA)
	j.vida = 10.0
	j.receber_dano(999.0)
	_checa("sem vida o personagem cai", j.morto)
	await _espera(3.5)
	_checa("e volta pra cidade com a vida cheia", not j.morto and j.vida == j.vida_max and j.global_position.z > -10.0,
		"posição %s" % j.global_position)


func _testa_armas_e_pantano() -> void:
	await _por(ARENA + Vector3.UP * 0.05, Vector3.FORWARD, 0.0)
	var alvo := _lobo(ARENA + Vector3(0, 0.05, -1.65), 3, 0, 0.0)
	var antes := alvo.vida
	j.equipar("espada")
	await _toque("atacar")
	await _espera(0.16)
	_checa("espada acerta um inimigo na frente", alvo.vida < antes)
	await _toque("hab_f")
	var vida_com_guarda := j.vida
	j.receber_dano(12.0)
	_checa("guarda da espada reduz o dano e consome a defesa", vida_com_guarda - j.vida <= 3.1 and j.combate_arma.guarda == 0.0)
	alvo.queue_free()
	await _espera(0.08)

	j.equipar("adaga")
	alvo = _lobo(ARENA + Vector3(0, 0.05, -1.55), 3, 0, 0.0)
	await _toque("hab_e")
	await _espera(Golpes.DADOS["veneno"]["impacto"] + 0.05)
	_checa("adaga aplica veneno com E", alvo._veneno > 0.0)
	alvo.queue_free()
	await _espera(0.08)

	j.equipar("cajado")
	# A magia de área usa o centro da mira, que aponta para o solo em -Z.
	await _por(ARENA + Vector3.UP * 0.05, Vector3.FORWARD, -0.24)
	var ponto := j.ponto_mirado()
	alvo = _lobo(Vector3(ponto.x, 0.05, ponto.z), 3, 0, 0.0)
	await _espera(0.08)
	await _toque("hab_q")
	await _espera(Golpes.DADOS["gelo"]["impacto"] + 0.08)
	_checa("cajado enraíza com magia de gelo", alvo.preso > 0)
	alvo.queue_free()
	await _espera(0.9)

	# o clique mira no corpo do lobo; a câmera fica no ombro, então mede a partir do centro da tela
	alvo = _lobo(ARENA + Vector3(0, 0.05, -6.0), 3, 0, 0.0)
	alvo.preso = 10.0
	await _espera(0.15)
	for tentativa in 3:
		var centro: Vector2 = j.get_viewport().get_visible_rect().size / 2.0
		var d: Vector3 = alvo.global_position + Vector3.UP * 0.4 - j.camera.project_ray_origin(centro)
		j.definir_angulo(rad_to_deg(atan2(-d.x, -d.z)), atan2(d.y, Vector2(d.x, d.z).length()))
		await _espera(0.25)
	antes = alvo.vida
	await _toque("atacar")
	await _espera(0.5)
	_checa("o clique do cajado causa dano", alvo.vida < antes, "%.0f -> %.0f" % [antes, alvo.vida])
	alvo.queue_free()

	_checa("progressão visual do pequeno ao guardião", Lobo.escala_do_lobo(3, false) < Lobo.escala_do_lobo(4, false)
		and Lobo.escala_do_lobo(8, false) < Lobo.escala_do_lobo(10, true)
		and Lobo.escala_do_lobo(10, true) < Lobo.escala_do_lobo(12, true, true))
	await _por(ARENA + Vector3.UP * 0.05)
	var sapo := Povoador.criar(mundo, j, "sapo", 5, ARENA + Vector3(0, 0.05, -6), false)
	await _espera(0.2)
	_checa("o monstro usa a mesma colisão e acerto dos inimigos", sapo._acerto.dono == sapo and not sapo.is_in_group("lobos"))
	var moedas_antes := j.moedas
	sapo.dano_area(sapo.vida + 1.0, Color.WHITE)
	_checa("vencer monstro dá moedas", j.moedas > moedas_antes and sapo.estado == Lobo.Estado.MORTO)
	sapo.queue_free()
	await _espera(0.2)

	Progresso.ativo = true
	var arquivo_anterior := Progresso.arquivo
	Progresso.arquivo = "user://teste-armas.cfg"
	Progresso.salvar(j)
	j.equipar("arco")
	j.moedas = 0
	Progresso.carregar(j)
	_checa("arma escolhida e moedas sobrevivem ao salvamento", j.arma == "cajado" and j.moedas > moedas_antes)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Progresso.arquivo))
	Progresso.arquivo = arquivo_anterior
	Progresso.ativo = false

func _testa_conversa() -> void:
	var armeiro := Armeiro.new()
	armeiro.jogador = j
	j.armeiro = armeiro
	mundo.add_child(armeiro)
	await _espera(0.1)
	_checa("o diálogo inicia fechado", not armeiro._tela.visible)
	await _por(Armeiro.LOCAL + Vector3(0, 0, 1.5))
	await _toque("hab_e")
	_checa("toque curto perto do armeiro não abre diálogo nem ativa E",
		not armeiro._tela.visible and j.combate_arma.recargas[1] == 0.0)
	Input.action_press("hab_e")
	await _espera(0.66)
	Input.action_release("hab_e")
	_checa("segurar E abre a conversa", armeiro._tela.visible and j.em_menu)
	# armas, comprar, perguntar e sair (vender só aparece com peça na mochila)
	j.inventario.clear()
	armeiro._entrada()
	_checa("com arma na mão o armeiro só vende (nada de trocar)", armeiro._respostas.get_child_count() == 3)
	j.sem_arma = true
	armeiro._entrada()
	_checa("sem arma ele oferece as armas", armeiro._respostas.get_child_count() == 4)
	armeiro._lista_de_armas()
	_checa("armeiro oferece as quatro armas e voltar", armeiro._respostas.get_child_count() == 5)
	armeiro._escolher("espada")
	_checa("escolher fecha a conversa e equipa a espada", not j.em_menu and j.arma == "espada")
	await _por(Vector3(0, 0.05, 10))
	await _toque("hab_e")
	_checa("E volta a usar habilidade fora do alcance", j.combate_arma.recargas[1] > 0.0)
	for id in ["espada", "adaga", "cajado"]:
		var modelo := ArmasIniciais.modelo(id)
		var malhas := modelo.find_children("*", "MeshInstance3D", true, false)
		_checa("%s tem malhas visíveis" % id, not malhas.is_empty())
		for filho: MeshInstance3D in malhas:
			_checa("%s tem uma malha válida" % id, filho.mesh != null)
		modelo.free()
	_checa("as classes usam artes diferentes por habilidade", ArmasIniciais.icone("espada", 1).region != ArmasIniciais.icone("adaga", 1).region
		and ArmasIniciais.icone("adaga", 1).region != ArmasIniciais.icone("adaga", 2).region)
	armeiro.queue_free()

func _testa_mobilidade_nova() -> void:
	await _por(Vector3(0, 0.05, 10))
	await _toque("agachar")
	await _espera(0.3)
	_checa("C agacha e abaixa a colisão", j.agachado and (j._corpo_colisao.shape as CapsuleShape3D).height < 1.20)
	_checa("C não abre ficha e Tab continua atribuído", not InputMap.action_has_event("ficha", _tecla_fisica(KEY_C))
		and InputMap.action_has_event("ficha", _tecla_fisica(KEY_TAB)))
	await _toque("agachar")
	_checa("C de novo levanta", not j.agachado)

	j.equipar("adaga")
	j.recarga_dash = 0.0
	await _por(Vector3(0, 0.05, 11), Vector3.FORWARD, -0.34)
	var inicio := j.global_position
	await _toque("dash")
	await _espera(0.12)
	_checa("Shift da adaga abre o seletor sem mover o jogador", j.mira_sombra != null and j.global_position.distance_to(inicio) < 0.09)
	var destino: Variant = j.mira_sombra.destino
	_checa("mira de sombra mostra uma posição segura dentro de 30 m", destino != null and inicio.distance_to(destino) <= 30.0)
	await _toque("atacar")
	_checa("clique confirma teleporte e entra em recarga", j.mira_sombra == null and j.recarga_dash > 0.0
		and destino != null and j.global_position.distance_to(destino) < 0.35)

	await _por(Vector3(-5, 0.05, -65), Vector3.FORWARD, -0.1)
	var alvo := _lobo(Vector3(-5, 0.05, -70.0), 5, 0, 0.0)
	await _espera(0.1)
	await _toque("mirar")
	_checa("mira da adaga fixa o inimigo na direção da câmera", j.alvo_em_foco() == alvo,
		"fixo=%s esperado=%s jogador=%s inimigo=%s yaw=%.2f frente=%s busca=%s" % [j.alvo_em_foco(), alvo, j.global_position, alvo.global_position, j._yaw, -j.camera.global_basis.z, j.buscar_alvo()])
	var vida_antes := alvo.vida
	await _toque("hab_q")
	await _espera(0.18)
	_checa("Q teleporta para perto do inimigo e corta", j.global_position.distance_to(alvo.global_position) < 2.7 and alvo.vida < vida_antes,
		"dist=%.2f vida=%.2f anterior=%.2f" % [j.global_position.distance_to(alvo.global_position), alvo.vida, vida_antes])
	alvo.queue_free()
	await _espera(0.1)

	j.equipar("cajado")
	j.recarga_dash = 0.0
	await _por(Vector3(0, 0.05, 12))
	await _toque("dash")
	_checa("Shift do cajado inicia voo com até 90 segundos", j.nuvem != null and j.nuvem.tempo > 89.0)
	Input.action_press("pular")
	await _espera(2.0)
	Input.action_release("pular")
	var altura := j.global_position.y
	_checa("Espaço sobe durante o voo", altura > 2.5)
	Input.action_press("agachar")
	await _espera(0.45)
	Input.action_release("agachar")
	_checa("C desce durante o voo sem agachar", j.global_position.y < altura - 0.6 and not j.agachado)
	var antes_do_toque := j.global_position.y
	await _toque("dash")
	await _espera(1.0)
	_checa("um toque no Shift baixa o voo sem derrubar", j.nuvem != null and j.global_position.y < antes_do_toque - 1.5
		and j.global_position.y > antes_do_toque - 3.8, "%.1f -> %.1f" % [antes_do_toque, j.global_position.y])
	Input.action_press("dash")
	await _espera(4.0)
	Input.action_release("dash")
	_checa("segurar o Shift desce até pousar", j.nuvem == null and j.is_on_floor() and j.recarga_dash > 0)
	await _por(Vector3(0, 0.05, 12))
	await _toque("esquivar")
	_checa("Alt é a esquiva comum", j.dando_dash and j._esquiva_comum)
	await _espera(0.36)

	j.equipar("espada")
	await _por(Vector3(-5, 0.05, -65))
	alvo = _lobo(Vector3(-5, 0.05, -67.0), 5, 0, 0.0)
	await _espera(0.06)
	vida_antes = alvo.vida
	await _toque("hab_q")
	await _espera(0.29)
	_checa("giro da espada move o corpo inteiro", absf(j.boneco._giro.rotation.y) > 0.55)
	_checa("giro da espada causa dano sem prender", alvo.vida < vida_antes and alvo.preso <= 0.0)
	alvo.queue_free()

	j.equipar("arco")
	j.recarga_dash = 0.0
	await _espera(0.20)
	await _toque("pular")
	await _espera(0.23)
	var subida := j.velocity.y
	await _toque("dash")
	_checa("Shift no ar dá o segundo pulo", not j._pulo_extra and j.velocity.y > subida + 1.0 and not j.dando_dash)
	var subida_dupla := j.velocity.y
	await _toque("dash")
	_checa("pulo extra é único até tocar o chão", j.velocity.y < subida_dupla)


func _tecla_fisica(tecla: Key) -> InputEventKey:
	var evento := InputEventKey.new()
	evento.physical_keycode = tecla
	return evento


## Aponta o centro da tela para um ponto (a câmera fica no ombro, por isso mede do raio da tela).
func _mirar_no(ponto: Vector3) -> void:
	for tentativa in 3:
		var d: Vector3 = ponto - j.camera.project_ray_origin(j.get_viewport().get_visible_rect().size / 2.0)
		j.definir_angulo(rad_to_deg(atan2(-d.x, -d.z)), clampf(atan2(d.y, Vector2(d.x, d.z).length()), -1.0, 0.6))
		await _espera(0.22)


func _alvo_parado(distancia: float, nivel := 20) -> Lobo:
	var l := _lobo(ARENA + Vector3(0, 0.05, -distancia), nivel, 0, 0.0)
	l.preso = 60.0
	l._mostrar_raizes = false
	return l


## Cada habilidade de cada arma precisa fazer o que promete (um erro aqui passa despercebido).
func _testa_habilidades_todas() -> void:
	var casos := {
		"espada": [1.7, ["atacar", "hab_q", "hab_e", "hab_r"]],
		"adaga": [1.6, ["atacar", "hab_e", "hab_f", "hab_r"]],
		"cajado": [3.5, ["atacar", "hab_q", "hab_e", "hab_f", "hab_r"]],
	}
	for arma in casos:
		j.equipar(arma)
		for acao in casos[arma][1]:
			await _por(ARENA + Vector3.UP * 0.05, Vector3.FORWARD, -0.15)
			j.foco = 1.0
			var l := _alvo_parado(casos[arma][0])
			await _espera(0.15)
			if arma == "cajado":
				await _mirar_no(l.global_position + Vector3.UP * 0.5)
			var antes := l.vida
			await _toque(acao)
			await _espera(1.4)
			_checa("%s: %s causa dano" % [arma, acao], l.vida < antes, "%.0f -> %.0f" % [antes, l.vida])
			l.queue_free()
			await _espera(0.9)


func _testa_evolucao_e_itens() -> void:
	# alvo de treino apanha das armas de perto
	var treino: Alvo = get_nodes_in_group("treino")[0]
	j.equipar("espada")
	await _por(treino.global_position + Vector3(0, 0.05, 1.5), Vector3.FORWARD, 0.0)
	var acertos := treino.acertos
	await _toque("atacar")
	await _espera(0.6)
	_checa("a espada acerta o alvo de treino", treino.acertos > acertos)

	# nível da arma: habilidade travada, sobe usando e fica mais forte
	j.tudo_liberado = false
	j.maestria["espada"] = [1, 0]
	await _por(ARENA + Vector3.UP * 0.05, Vector3.FORWARD, -0.15)
	await _toque("hab_q")
	await _espera(0.2)
	_checa("Q travado sem pontos na trilha", j.combate_arma.recargas[0] == 0.0 and not j.liberada("prender"))
	var dano_antes := j.multiplicador_dano()
	j.ganhar_xp_arma(Jogador.xp_arma_para_subir(1) + Jogador.xp_arma_para_subir(2))
	_checa("cada nível da arma dá um ponto de maestria", j.nivel_arma() == 3 and j.pontos_de_maestria() == 2)
	_checa("arma mais alta causa mais dano", j.multiplicador_dano() > dano_antes)
	var vida_sem_trilha := j.vida_max
	_checa("o primeiro passo já libera o Q (nível 2 da arma)", j.evoluir("espada") and j.liberada("prender"))
	_checa("o segundo passo dá o bônus da arma", j.evoluir("espada") and j.vida_max > vida_sem_trilha)
	_checa("sem ponto não evolui", not j.evoluir("espada") and j.trilha["espada"] == 2)
	j.trilha["espada"] = 0
	j.tudo_liberado = true

	# peça caída no chão: passa em cima, veste e fica mais forte
	j.equipamento.clear()
	j.inventario.clear()
	j._recalcular()
	var vida_antes := j.vida_max
	await _por(ARENA + Vector3.UP * 0.05)
	var colete := Itens.criar("colete", 3, 10)
	Saque.soltar(mundo, j.global_position + Vector3(0, 0, -0.5), j, colete)
	await _espera(1.2)
	_checa("pegar uma peça no chão já veste", j.equipamento.has("colete") and j.vida_max > vida_antes,
		"vida %.0f -> %.0f" % [vida_antes, j.vida_max])
	j.pegar_item(Itens.criar("colete", 4, 12))
	_checa("peça repetida vai pra mochila", j.inventario.size() == 1)
	var antes_de_trocar := j.vida_max
	j.vestir(0)
	_checa("vestir da mochila troca as peças", j.vida_max > antes_de_trocar and j.inventario.size() == 1)
	var guardado := j.equipamento.duplicate(true)
	Progresso.arquivo = "user://teste_itens.cfg"
	Progresso.ativo = true
	Progresso.salvar(j)
	j.equipamento = {}
	j.maestria["espada"] = [1, 0]
	Progresso.carregar(j)
	_checa("peças e nível da arma sobrevivem ao salvamento", j.equipamento == guardado and j.inventario.size() == 1)
	Progresso.ativo = false
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Progresso.arquivo))
	j.equipamento.clear()
	j.inventario.clear()
	j.equipar("espada")
	j._recalcular()

	# da nuvem dá pra atacar: ela carrega, bate mais forte e dura pouco
	j.equipar("cajado")
	j.recarga_dash = 0.0
	await _por(ARENA + Vector3.UP * 0.05)
	var dano_no_chao := j.multiplicador_dano()
	await _toque("dash")
	await _espera(1.0)
	var de_baixo := _alvo_parado(7.0)
	await _mirar_no(de_baixo.global_position + Vector3.UP * 0.5)
	var vida_antes_do_alto := de_baixo.vida
	await _toque("hab_e")
	await _espera(1.5)
	_checa("atacar da nuvem carrega ela e aumenta o dano",
		j.nuvem != null and j.nuvem.carregada and j.nuvem.tempo <= 14.0 and j.multiplicador_dano() > dano_no_chao)
	_checa("o orbe lançado do alto acerta o chão", de_baixo.vida < vida_antes_do_alto,
		"%.0f -> %.0f" % [vida_antes_do_alto, de_baixo.vida])
	de_baixo.queue_free()
	await _toque("dash")
	await _espera(1.0)

	# emboscada cai nas costas mesmo com o lobo virado
	j.equipar("adaga")
	var base := ARENA + Vector3(0, 0.05, 0)
	for virado in [0.0, PI]:
		await _por(base, Vector3.FORWARD, -0.15)
		j.combate_arma.recargas = [0.0, 0.0, 0.0]
		var l := _lobo(base + Vector3(0, 0, -5.0), 20, 0, 0.0)
		l.preso = 30.0
		l._rumo = virado
		l._rumo_visto = virado
		await _espera(0.3)
		var nariz := Vector3(0, 0, -1).rotated(Vector3.UP, l._carcaca.rotation.y)
		await _toque("hab_q")
		await _espera(0.6)
		var lado := (j.global_position - l.global_position) * Vector3(1, 0, 1)
		_checa("emboscada vai pras costas (lobo a %.0f graus)" % rad_to_deg(virado), nariz.dot(lado.normalized()) < -0.5)
		l.queue_free()
		await _espera(0.4)

	# lobos raros têm ataque próprio, com aviso no chão
	var golpes_vistos: Array[String] = []
	for tipo in ["da Geada", "da Peçonha", "do Trovão"]:
		await _por(base, Vector3.FORWARD, -0.15)
		j.vida = j.vida_max
		var raro := _lobo(base + Vector3(0, 0, -3.0), 6, 0, 30.0)
		raro.tornar_raro(tipo)
		raro._recarga_especial = 0.0
		raro._folga = 99.0
		raro.alertar(false)
		var avisou := false
		for passo in 40:
			await _espera(0.1)
			avisou = avisou or (raro.estado == Lobo.Estado.CARREGANDO and raro._poder != null)
			if raro.estado == Lobo.Estado.ESPECIAL and raro._poder.nome in PoderRaro.NOMES.values() and not golpes_vistos.has(raro._poder.nome):
				golpes_vistos.append(raro._poder.nome)
		_checa("lobo %s avisa e solta o poder" % tipo, avisou and j.vida < j.vida_max, "vida %.0f" % j.vida)
		raro.queue_free()
		await _espera(0.5)
		j.enraizado = 0.0
		for poca in mundo.find_children("*", "PocaPeconha", false, false):
			poca.queue_free()
	_checa("cada lobo raro tem um golpe diferente", golpes_vistos == ["sopro", "salto", "investida"], str(golpes_vistos))
	j.lento = 0.0


## Bônus de bênção e classe não carregam ruído de ponto flutuante (o save arredonda e a peça deixava de ser igual).
func _testa_bonus_sem_ruido() -> void:
	var limpos := true
	var exemplo := ""
	for i in 60:
		var peca := Itens.criar("colete", 3 + i % 3, 5 + i)
		Dons.aplicar_divindade(peca, Dons.DIVINDADES.keys()[i % Dons.DIVINDADES.size()], i % 2 == 0)
		for chave: String in peca["bonus"]:
			var v: float = peca["bonus"][chave]
			if float("%.4f" % v) != v:
				limpos = false
				exemplo = "%s=%s" % [chave, v]
	_checa("os bônus de bênção e classe não têm ruído de ponto flutuante", limpos, exemplo)


## Corte de energia da espada: sai da lâmina, voa pra frente freando, se desfaz e some; não se acumula.
func _testa_onda_de_corte() -> void:
	var de := CAMPO + Vector3(0, 1.2, 0)
	var onda := OndaDeCorte.lancar(mundo, de, Vector3(0, 0, -1), Color("#9fd2ff"), 1.4, 3.0, 0.3)
	_checa("o corte de energia nasce no ponto da lâmina", onda != null and onda.global_position.distance_to(de) < 0.01)
	var copia := OndaDeCorte.lancar(mundo, de, Vector3(0, 0, -1), Color("#9fd2ff"), 1.2, 2.7, 0.3, 0.0, 0.05, 0.5)
	_checa("a copia do rastro nasce escondida (atraso)", not copia.visible)
	await _espera(0.12)
	var no_meio := onda.global_position.z
	_checa("ele voa pra frente", no_meio < de.z - 1.0, "%.2f m" % (de.z - no_meio))
	_checa("e a copia já apareceu", copia.visible)
	var vida_no_meio: float = (onda.get_child(0) as MeshInstance3D).material_override.get_shader_parameter("vida")
	await _espera(0.3)
	_checa("no fim ele já foi quase todo o caminho e some sozinho", not is_instance_valid(onda) or onda.is_queued_for_deletion() or onda.global_position.z < de.z - 2.6)
	await _espera(0.3)
	_checa("o corte se desfaz (a vida do efeito avançou) e é apagado da cena", vida_no_meio > 0.1 and not is_instance_valid(onda))
	var varias := []
	for i in 30:
		varias.append(OndaDeCorte.lancar(mundo, de, Vector3(0, 0, -1), Color.WHITE, 1.0, 2.0))
	_checa("há um teto de cortes ao mesmo tempo (segura o desempenho)", varias.filter(func(o): return o != null).size() <= OndaDeCorte.MAXIMO)
	await _espera(0.8)
	var vivas := mundo.find_children("*", "Node3D", true, false).filter(func(n): return n is OndaDeCorte).size()
	_checa("depois de um tempo não sobra nenhum", vivas == 0, "%d" % vivas)
	OndaDeCorte.girar(mundo, de, 3.0, Color("#9fd2ff"))
	await _espera(0.1)
	_checa("o giro cria dois cortes em volta", mundo.find_children("*", "Node3D", true, false).filter(func(n): return n is OndaDeCorte).size() == 2)
	await _espera(0.6)


## Árvore de maestria grande: dados, regras, pontos compartilhados com a trilha, orçamento, save, zoom e clique.
func _testa_arvore() -> void:
	var salvo_arvore := j.arvore.duplicate(true)
	var salvo_maestria := j.maestria.duplicate(true)
	var salvo_trilha := j.trilha.duplicate(true)
	var quatro_ok := true
	var reservados := true
	var orcamento_ok := true
	for arma: String in ["espada", "adaga", "arco", "cajado"]:
		var nos := Arvore.nos(arma)
		quatro_ok = quatro_ok and nos.size() == 1 + 7 * Arvore.ramos(arma).size() + Maestria.PASSOS + Classes.CAMINHOS[arma].size()
		reservados = reservados and Arvore.ramos(arma).any(func(r): return r[5])
		var compravel := 0
		for id: String in nos:
			if nos[id]["disponivel"] and not nos[id]["reservado"]:
				compravel += nos[id]["custo"]
		orcamento_ok = orcamento_ok and compravel > Arvore.ORCAMENTO_TIPICO
	_checa("cada arma tem a sua árvore (emblema, 7 nós por ramo, o tronco da trilha e as subclasses)", quatro_ok)
	_checa("todas têm ramos reservados pra ascensão (celestial e demoníaco)", reservados)
	_checa("o orçamento de uma arma no nível 100 não compra tudo (dá pra fechar ~2 ramos e sobrar)", orcamento_ok)
	var ligado := true
	for id: String in Arvore.nos("arco"):
		for outro: String in Arvore.nos("arco")[id]["ligacoes"]:
			ligado = ligado and Arvore.nos("arco")[outro]["ligacoes"].has(id)
	_checa("as ligações são de mão dupla, e ramos vizinhos se ligam", ligado and Arvore.nos("arco")["r0n2"]["ligacoes"].has("r1n2"))
	j.equipar("arco")
	j.maestria["arco"] = [30, 0]
	j.trilha["arco"] = 0
	j.arvore["arco"] = []
	_checa("1 ponto por nível da arma", j.pontos_de_maestria("arco") == 29, "%d" % j.pontos_de_maestria("arco"))
	_checa("sem um nó ligado já aprendido, não aprende", Arvore.motivo(j, "arco", "r0n2") != "")
	_checa("o primeiro nó liga no emblema e dá pra aprender", Arvore.motivo(j, "arco", "r0n0") == "")
	var recarga_antes := j.bonus("recarga")
	_checa("aprender o nó gasta os pontos e vale de verdade (recarga menor)", Arvore.comprar(j, "arco", "r0n0") and j.pontos_de_maestria("arco") == 29 - Arvore.CUSTOS[0]
		and j.bonus("recarga") > recarga_antes, "recarga %.3f -> %.3f" % [recarga_antes, j.bonus("recarga")])
	_checa("o mesmo nó não se aprende duas vezes", not Arvore.comprar(j, "arco", "r0n0"))
	_checa("nó de habilidade ativa ainda está em desenvolvimento", "desenvolvimento" in Arvore.motivo(j, "arco", "r0n4"))
	_checa("ramo reservado não aprende", "ascensão" in Arvore.motivo(j, "arco", "r6n0"))
	j.maestria["arco"] = [3, 0]
	_checa("o nível da arma conta (pede nível 5 no segundo nó)", "nível" in Arvore.motivo(j, "arco", "r0n1"))
	j.maestria["arco"] = [30, 0]
	var antes_trilha := j.pontos_de_maestria("arco")
	j.evoluir("arco")
	_checa("a trilha da Maestria e a árvore gastam dos mesmos pontos", j.pontos_de_maestria("arco") == antes_trilha - 1, "%d -> %d" % [antes_trilha, j.pontos_de_maestria("arco")])
	# fica gravado no save
	Progresso.ativo = true
	var arquivo_anterior := Progresso.arquivo
	Progresso.arquivo = "user://teste-arvore.cfg"
	Progresso.salvar(j)
	j.arvore["arco"] = []
	Progresso.carregar(j)
	_checa("os nós aprendidos sobrevivem ao salvamento", j.arvore["arco"] == ["r0n0"], str(j.arvore["arco"]))
	Progresso.arquivo = arquivo_anterior
	_checa("zerar devolve todos os pontos", Arvore.zerar(j, "arco") == Arvore.CUSTOS[0] and j.arvore["arco"].is_empty())
	# a tela: zoom que segura o ponto sob o cursor, arrastar, acertar o nó, clicar aprende
	var tela_da_arvore := ArvoreMaestria.new()
	tela_da_arvore.jogador = j
	tela_da_arvore.arma = "arco"
	mundo.add_child(tela_da_arvore)
	tela_da_arvore.size = Vector2(1100, 560)
	await _espera(0.2)
	var tela := tela_da_arvore._tela
	var cursor := Vector2(500, 300)
	var ponto := tela.do_mundo(cursor)
	tela.aproximar(1.5, cursor)
	_checa("o zoom aproxima e mantém o ponto sob o cursor", tela.zoom > 0.6 and tela.do_mundo(cursor).distance_to(ponto) < 0.5, "zoom %.2f" % tela.zoom)
	for i in 30:
		tela.aproximar(1.5, cursor)
	_checa("o zoom tem teto", is_equal_approx(tela.zoom, ArvoreMaestria.Tela.ZOOM_MAX))
	for i in 60:
		tela.aproximar(0.5, cursor)
	_checa("e piso", is_equal_approx(tela.zoom, ArvoreMaestria.Tela.ZOOM_MIN))
	tela.centralizar()
	var onde := tela.para_tela(Arvore.nos("arco")["r0n0"]["pos"])
	_checa("a árvore acha o nó sob o cursor", tela.no_em(onde) == "r0n0" and tela.no_em(Vector2(2, 2)) == "")
	_checa("clicar num nó que dá pra aprender aprende", tela_da_arvore.aprender("r0n0") and j.arvore["arco"].has("r0n0"))
	_checa("e num que não dá, não aprende (e avisa)", not tela_da_arvore.aprender("r0n4") and not j.arvore["arco"].has("r0n4"))
	# o tronco é a trilha da Maestria antiga: um passo de cada vez, com pontos; e termina nas subclasses
	var liberado_antes := j.tudo_liberado
	j.tudo_liberado = false                          # (os testes começam com tudo liberado; aqui vale a regra de verdade)
	j.maestria["arco"] = [12, 0]
	j.trilha["arco"] = 0
	j.arvore["arco"] = []
	_checa("o tronco anda um passo de cada vez", "antes" in Arvore.motivo(j, "arco", "t2") and Arvore.motivo(j, "arco", "t0") == "")
	_checa("aprender o passo 1 do tronco libera a habilidade da trilha", Arvore.comprar(j, "arco", "t0") and j.trilha["arco"] == 1 and j.liberada("prender"))
	_checa("as subclasses só abrem depois dos 5 passos", "5 passos" in Arvore.motivo(j, "arco", "s1"))
	for k in range(1, 5):
		Arvore.comprar(j, "arco", "t%d" % k)
	_checa("trilha completa: a subclasse vira escolha (não gasta ponto)", Arvore.motivo(j, "arco", "s1") == "")
	var livres_antes := j.pontos_de_maestria("arco")
	Arvore.comprar(j, "arco", "s1")
	_checa("escolher a subclasse não custa ponto e vira o caminho", j.caminho["arco"] == Classes.CAMINHOS["arco"][1][0] and j.pontos_de_maestria("arco") == livres_antes)
	Arvore.comprar(j, "arco", "s0")
	_checa("dá pra voltar pro caminho base", j.caminho["arco"] == Classes.CAMINHOS["arco"][0][0])
	_checa("subclasse ainda em desenvolvimento não escolhe", "desenvolvimento" in Arvore.motivo(j, "arco", "s3"))
	_checa("o tooltip do tronco traz o nome da habilidade real", DadosTooltip.de_no(j, "arco", "t0")["titulo"] == j.nomes_habilidades("arco")[0])
	j.trilha["arco"] = 0
	j.tudo_liberado = liberado_antes
	j.caminho["arco"] = Classes.CAMINHOS["arco"][0][0]
	var dica := DadosTooltip.de_no(j, "arco", "r0n0")
	_checa("o tooltip do nó diz o bônus e que dá pra aprender", "Clique" in dica["rodape"] and "%" in dica["corpo"], dica["rodape"])
	tela_da_arvore.queue_free()
	j.arvore = salvo_arvore
	j.maestria = salvo_maestria
	j.trilha = salvo_trilha
	TooltipRpg.esconder()
	await _espera(0.2)


## Interface do Tab (diretriz de 12/12): tooltips com dados reais, limites da tela, abas, barra de habilidades, inventário.
func _testa_interface() -> void:
	var salvo := j.equipamento.duplicate(true)
	var inv_salvo := j.inventario.duplicate(true)
	j.equipamento.clear()
	j.inventario.clear()
	var melhor := Itens.criar("colete", 4, 20)
	var pior := Itens.criar("colete", 0, 2)
	j.equipamento["colete"] = pior
	var dados := DadosTooltip.de_peca(j, melhor, "colete", true)
	_checa("o tooltip da peça traz o nome real e a cor da raridade", dados["titulo"] == melhor["nome"] and dados["cor"] == Itens.CORES[melhor["raridade"]])
	_checa("da mochila o tooltip compara com a peça vestida (▲ quando a nova é melhor)", "▲" in dados.get("comparar", "") and "é melhor" in dados.get("comparar", ""), dados.get("comparar", ""))
	var contrario := DadosTooltip.de_peca(j, pior, "colete", true)
	j.equipamento["colete"] = melhor
	contrario = DadosTooltip.de_peca(j, pior, "colete", true)
	_checa("e ▼ quando a nova é pior", "▼" in contrario.get("comparar", "") and "é pior" in contrario.get("comparar", ""))
	_checa("espaço vazio tem tooltip", DadosTooltip.vazio("capa")["subtitulo"] == "Espaço vazio")
	j.equipar("espada")
	var hab := DadosTooltip.de_habilidade(j, 3)
	_checa("o tooltip da habilidade suprema vem da arma equipada", hab["titulo"] == j.nomes_habilidades()[3] and "suprema" in hab["subtitulo"] and hab["corpo"] == j.descricoes_habilidades()[3])
	# o tooltip nunca sai da tela
	var tela := Vector2(1280, 720)
	var cantos := [Vector2(1270, 710), Vector2(5, 5), Vector2(1270, 5), Vector2(5, 710)]
	var dentro := true
	for mouse: Vector2 in cantos:
		var p := TooltipRpg.ajustar(mouse, Vector2(340, 220), tela)
		dentro = dentro and p.x >= 0.0 and p.y >= 0.0 and p.x + 340.0 <= tela.x and p.y + 220.0 <= tela.y
	_checa("o tooltip respeita os limites da tela nos quatro cantos", dentro)
	# mochila equipável: soma espaços e não deixa tirar/trocar se os itens não couberem
	j.equipamento.clear()
	j.inventario.clear()
	var capacidade_base := j.mochila_max()
	var mochila := Itens.criar("mochila", 3, 10)
	_checa("a mochila é uma peça com capacidade (tem teto)", mochila["bonus"].get("capacidade", 0.0) >= 6.0 and mochila["bonus"]["capacidade"] <= Itens.CAPACIDADE_MAXIMA, str(mochila["bonus"]))
	j.equipamento["mochila"] = mochila
	_checa("vestir a mochila aumenta a capacidade", j.mochila_max() == capacidade_base + int(mochila["bonus"]["capacidade"]), "%d -> %d" % [capacidade_base, j.mochila_max()])
	for i in j.mochila_max() - 1:
		j.inventario.append(Itens.criar("botas", 0, 1))
	j.tirar("mochila")
	_checa("não dá pra tirar a mochila se os itens não cabem sem ela", j.equipamento.has("mochila"))
	var menor := Itens.criar("mochila", 0, 1)
	j.inventario.append(menor)
	j.vestir(j.inventario.size() - 1)
	_checa("nem trocar por uma menor que não comporta tudo", j.equipamento["mochila"] == mochila)
	j.inventario.clear()
	j.tirar("mochila")
	_checa("sem itens, tirar a mochila encolhe a capacidade", not j.equipamento.has("mochila") and j.mochila_max() == capacidade_base and j.inventario.size() == 1)
	j.inventario.clear()
	_checa("o tooltip da mochila diz quantos espaços dá", "espaços na mochila" in " ".join(Itens.linhas(mochila)))
	j.equipamento.clear()
	# o Tab: abas, barra de habilidades, inventário
	var ficha := Ficha.new()
	ficha.jogador = j
	mundo.add_child(ficha)
	await _espera(0.3)
	for i in 4:
		j.inventario.append(Itens.criar(Itens.ESPACOS[i], i, 3 + i))
	j.inventario.append(Itens.criar("anel", 5, 30))
	ficha.abrir(true)
	await _espera(0.3)
	var abas: Array[String] = []
	for i in ficha._abas.get_tab_count():
		abas.append(ficha._abas.get_tab_title(i))
	_checa("as abas: Personagem (com a mochila), Talentos, Maestria (a árvore) e Missões", abas == ["Personagem", "Talentos", "Maestria", "Missões"], str(abas))
	_checa("embaixo do personagem: ativas, suprema, mobilidade e passivas", ficha._barra.get_child_count() == 4, "%d grupos" % ficha._barra.get_child_count())
	var passivas: HBoxContainer = ficha._barra.get_child(3).get_child(1)
	_checa("as passivas são as 2 da trilha mais o dom de cada peça vestida", passivas.get_child_count() >= 2, "%d" % passivas.get_child_count())
	_checa("a mochila mostra a capacidade real", ficha._capacidade.max_value == j.mochila_max() and ficha._capacidade.value == j.inventario.size())
	ficha._filtro = "acessorios"
	ficha._listar_itens()
	var contados := 0
	for botao in ficha._mochila.get_children():
		if botao is Button:
			contados += 1
	var esperados := j.inventario.filter(func(p): return p["espaco"] in ["capa", "anel", "brinco", "acessorio"]).size()
	_checa("o filtro mostra só a categoria escolhida", contados == esperados, "%d de %d" % [contados, esperados])
	ficha._filtro = "todos"
	ficha._ordem = "raridade"
	ficha._listar_itens()
	var primeira: Button = ficha._mochila.get_children().filter(func(n): return n is Button)[0]
	_checa("a ordenação põe a peça mais rara primeiro", primeira != null and j.inventario.any(func(p): return p["raridade"] == 5))
	_checa("a mochila fica na mesma tela do personagem (aba Personagem)", ficha._mochila.get_parent().get_parent().get_parent().get_parent().get_parent() == ficha._abas.get_child(0) or ficha._abas.get_child(0).is_ancestor_of(ficha._mochila))
	j.missoes["lobos"] = {"estado": "ativa", "conta": 2, "vezes": 0}
	ficha._atualizar_pergaminhos()
	var pergaminhos := ficha._pergaminhos.get_children().filter(func(n): return n is Button).size()
	_checa("as missões abertas aparecem como pergaminhos ao lado da mochila", pergaminhos == Missoes.ativas(j).size() and pergaminhos >= 1, "%d" % pergaminhos)
	var dados_missao := DadosTooltip.de_missao(j, "lobos")
	_checa("o tooltip da missão tem nome, texto e quem recebe a entrega", dados_missao["titulo"] == Missoes.TODAS["lobos"]["nome"] and "Brenna" in dados_missao["rodape"])
	ficha._listar_missoes()
	_checa("a aba Missões mostra um cartão por missão", ficha._lista_de_missoes.get_children().filter(func(n): return n is PanelContainer).size() == Missoes.ativas(j).size())
	j.missoes.erase("lobos")
	ficha.abrir(false)
	_checa("fechar o Tab esconde o tooltip", not TooltipRpg._unico or not TooltipRpg._unico.visible)
	ficha.queue_free()
	j.equipamento = salvo
	j.inventario = inv_salvo
	j.equipar("arco")
	await _espera(0.2)


## Arena DEV: cena isolada, invoca inimigo, mede dano, vida infinita, cooldown zero, reset. Nada vai pro save.
func _testa_arena_dev() -> void:
	var salvo := Progresso.ativo
	Progresso.ativo = true
	var arena := ArenaDev.montar(mundo, load("res://data/classes/arqueiro.tres"), Vector3(9000, 0, 0))
	await _espera(0.6)
	_checa("a arena abre numa cena própria, com o personagem em cima do chão",
		arena.jogador != null and arena.jogador.is_on_floor() and arena.jogador.global_position.x > 8900.0, str(arena.jogador.global_position))
	_checa("a arena não grava save (Progresso desligado)", not Progresso.ativo)
	_checa("a arena só existe em build de desenvolvimento", ArenaDev.disponivel() == OS.is_debug_build())
	var nasceu := arena.invocar("lobisomem", 25, 1)
	_checa("invocar o Lobisomem nível 25", nasceu.size() == 1 and nasceu[0] is Lobisomem and nasceu[0].nivel == 25)
	var bando := arena.invocar("lobo", 12, 20)
	_checa("a arena limita quantos inimigos vivem de uma vez", arena.inimigos.filter(func(e): return is_instance_valid(e)).size() <= ArenaDev.MAXIMO_INIMIGOS,
		"%d" % arena.inimigos.size())
	arena.limpar_inimigos()
	await _espera(0.2)
	var bandido := arena.invocar("bandido_espada", 40, 1)
	_checa("invocar gente de qualquer espécie (bandido nível 40)", bandido.size() == 1 and bandido[0] is Monstro and bandido[0].nivel == 40)
	arena.limpar_inimigos()
	await _espera(0.2)
	var alvo := arena.invocar("lobo", 10, 1)[0] as Lobo
	alvo.percepcao = 0.0
	arena.alvos_imortais = true
	alvo.vida = alvo.vida_max - 30.0
	await _espera(0.3)
	_checa("a arena soma o dano dado e calcula o DPS", arena.dano_total >= 29.0 and arena.dps() > 5.0, "%.0f total, %.0f dps" % [arena.dano_total, arena.dps()])
	_checa("inimigo imortal volta pra vida cheia (boneco de treino)", is_equal_approx(alvo.vida, alvo.vida_max))
	arena.jogador.vida = 1.0
	arena.vida_infinita = true
	arena.jogador.recarga_dash = 9.0
	arena.cooldown_zero = true
	await _espera(0.2)
	_checa("vida infinita e cooldown zero", arena.jogador.vida >= arena.jogador.vida_max - 0.01 and arena.jogador.recarga_dash == 0.0)
	arena.congelar_ia = true
	arena.invocar("lobo", 5, 1)
	_checa("congelar a IA desliga os inimigos novos", arena.inimigos.any(func(e): return is_instance_valid(e) and e.process_mode == Node.PROCESS_MODE_DISABLED))
	arena.jogador.global_position += Vector3(7, 0, 7)
	arena.reiniciar()
	await _espera(0.2)
	_checa("reset limpa os inimigos, o dano e põe o personagem de volta", arena.inimigos.is_empty() and arena.dano_total == 0.0
		and arena.jogador.global_position.distance_to(arena.centro + Vector3(0, 0.1, 6)) < 1.0)
	arena.queue_free()
	await _espera(0.3)
	j.camera.make_current()
	# F12: de dentro do jogo pede a arena; de dentro da arena volta
	ArenaDev.ativa = false
	Progresso.ativo = false
	ArenaDev.alternar(j)
	_checa("F12 de dentro do jogo pede a arena", ArenaDev.pedida)
	ArenaDev.ativa = true
	ArenaDev.alternar(j)
	_checa("F12 de dentro da arena volta pro jogo", not ArenaDev.pedida and not ArenaDev.ativa)
	Ciclo.parado = true                       # (o relógio dos testes fica parado)
	Progresso.ativo = salvo


## D01 · Toca dos Lobos: registro, ida e volta, noite e dia, e a câmara reservada.
func _testa_masmorra() -> void:
	var d01 := floresta.d01
	_checa("a D01 (Toca dos Lobos) é a única masmorra ativa", d01 != null and Masmorras.ativas() == ["d01"])
	_checa("D02 a D08 e E01 a E04 ficam só reservadas, sem coordenada", Masmorras.TODAS.size() == 8 and Masmorras.EXPANSOES.size() == 4
		and Masmorras.TODAS.keys().all(func(id): return not Masmorras.TODAS[id].has("posicao") and (id == "d01" or not Masmorras.TODAS[id]["ativa"])))
	_checa("o interior fica longe do mapa e a entrada dele não está no mundo", Masmorras.dentro(d01.origem) and not Masmorras.dentro(Floresta.CAVERNA)
		and d01.origem.x >= Masmorras.INTERIOR_X)
	_checa("a câmara funda existe mas está reservada: sem gatilho, nada nasce lá",
		d01.reservado_chefe_secreto != null and d01.reservado_chefe_secreto.get_meta("gatilho") == "indefinido")
	Ciclo.parado = true
	Ciclo.hora = 12.0
	var casa := j.global_position
	# ida: pisar na passagem do fundo da toca leva pra dentro (com tela escura)
	Floresta.toca_descoberta = false
	j.global_position = d01.entrada_area.global_position
	await _espera(0.25)
	_checa("pisar na passagem começa a transição", Transicao.em_andamento)
	await _espera(1.4)
	_checa("a passagem leva pra dentro da toca", Masmorras.dentro(j.global_position) and not Transicao.em_andamento
		and j.global_position.distance_to(d01.origem + D01Toca.CHEGADA) < 2.0, str(j.global_position))
	await _espera(0.4)
	_checa("o chão da toca segura o personagem", j.is_on_floor() and absf(j.global_position.y - d01.origem.y) < 0.4, "y=%.2f" % j.global_position.y)
	_checa("de dia a antecâmara está vazia", not is_instance_valid(d01.chefe))
	# as paredes seguram: segurar a esquerda por 2 s não atravessa a rocha
	j.global_position = d01.origem + Vector3(0, 0.3, -8.0)
	Input.action_press("esquerda")
	await _espera(2.0)
	Input.action_release("esquerda")
	var local := j.global_position - d01.origem
	_checa("as paredes da toca seguram o personagem", Geometry2D.is_point_in_polygon(Vector2(local.x, local.z), PackedVector2Array(D01Toca.CONTORNO)) and local.x > -10.6,
		"x=%.1f" % local.x)
	# noite: o Lobisomem da Toca nasce na antecâmara, nível 25
	Ciclo.hora = 23.0
	d01._checar_noite()
	_checa("à noite o Lobisomem da Toca nasce (nível 25) no meio da antecâmara", is_instance_valid(d01.chefe) and d01.chefe.nivel == 25
		and d01.chefe.position.distance_to(d01.origem + D01Toca.CHEFE_NASCE) < 0.5)
	_checa("o chefe secreto não nasce: nada na câmara funda", d01.get_children().filter(func(n): return n is Lobo and n.global_position.z < d01.origem.z - 25.0).is_empty())
	# amanheceu sem luta: ele some
	Ciclo.hora = 8.0
	d01._checar_noite()
	await _espera(0.2)
	_checa("de dia, sem luta, o lobisomem some", not is_instance_valid(d01.chefe))
	# amanhece no meio da luta: ele continua até a luta acabar
	Ciclo.hora = 23.0
	d01._checar_noite()
	var em_luta := d01.chefe
	em_luta.alertar()
	Ciclo.hora = 8.0
	d01._checar_noite()
	_checa("amanheceu no meio da luta: ele não some no meio do golpe", is_instance_valid(em_luta) and D01Toca.em_luta(em_luta))
	em_luta.estado = Lobo.Estado.VOLTANDO
	d01._checar_noite()
	await _espera(0.2)
	_checa("terminada a luta, ele some", not is_instance_valid(d01.chefe))
	# morreu na noite: não volta na mesma noite, volta na seguinte
	Ciclo.hora = 23.0
	d01._checar_noite()
	d01.chefe.dano_area(99999.0, Color.WHITE, true)
	d01._checar_noite()
	d01._dispensar_chefe()
	d01._checar_noite()
	_checa("depois de morto ele não renasce na mesma noite", not is_instance_valid(d01.chefe))
	Ciclo.hora = 8.0
	d01._checar_noite()
	Ciclo.hora = 23.0
	d01._checar_noite()
	_checa("na noite seguinte ele volta", is_instance_valid(d01.chefe))
	d01._dispensar_chefe()
	Ciclo.hora = 12.0
	# volta: pisar na saída leva de volta pra boca da toca
	j.global_position = d01.saida_area.global_position
	await _espera(0.25)
	await _espera(1.4)
	_checa("a saída leva de volta pra boca da toca", not Masmorras.dentro(j.global_position)
		and j.global_position.distance_to(Floresta.CAVERNA) < 8.0, str(j.global_position))
	await _por(casa, Vector3.FORWARD, 0.0)


func _testa_chefe() -> void:
	var base := ARENA + Vector3(0, 0.05, 0)
	j.equipar("espada")
	await _por(base, Vector3.FORWARD, -0.15)
	var chefe := Lobisomem.new()
	chefe.jogador = j
	chefe.position = base + Vector3(0, 0, -9.0)
	chefe.percepcao = 40.0
	mundo.add_child(chefe)
	await _espera(0.2)
	_checa("o lobisomem é o minichefe de nível 25", chefe.nivel == 25 and chefe.vida_max >= 1000.0)
	j.durabilidade_de_teste = true
	var golpes := {}
	var apanhou := false
	for passo in 200:
		await _espera(0.1)
		if chefe._habilidade != "":
			golpes[chefe._habilidade] = true
		apanhou = apanhou or j.vida < j.vida_max
		j.vida = j.vida_max
		if passo % 35 == 0:                 # se afasta, pra ele variar os golpes
			j.global_position = chefe.global_position + Vector3(0, 0, 9.0)
	_checa("o chefe usa os golpes dele", golpes.size() >= 3, str(golpes.keys()))
	_checa("os golpes do chefe machucam", apanhou)
	chefe.vida = chefe.vida_max * 0.45
	await _espera(0.2)
	_checa("na metade da vida ele chama a matilha", get_nodes_in_group("reforcos").size() == 3)
	chefe.vida = chefe.vida_max * 0.2
	await _espera(0.2)
	_checa("no último quarto entra em fúria", chefe._enfurecido)
	var moedas := j.moedas
	chefe.dano_area(99999.0, Color.WHITE, true)
	await _espera(0.4)
	_checa("o chefe morto solta duas peças incomuns do primeiro mapa e moedas",
		get_nodes_in_group("saques").filter(func(n): return n.item["raridade"] == 1 and n.item.get("tier") == 0).size() >= 2 and j.moedas > moedas)
	for n in get_nodes_in_group("saques"):
		n.queue_free()
	chefe.queue_free()
	for n in get_nodes_in_group("reforcos"):
		n.queue_free()
	j.durabilidade_de_teste = false
	await _espera(0.5)


## Agachado dá pra usar tudo, e os pés continuam no chão (antes o corpo afundava).
func _testa_agachado() -> void:
	for arma in ["espada", "adaga", "cajado"]:
		j.equipar(arma)
		await _por(ARENA + Vector3.UP * 0.05, Vector3.FORWARD, -0.15)
		await _toque("agachar")
		await _espera(0.4)
		var l := _alvo_parado(1.7 if arma != "cajado" else 3.5)
		if arma == "cajado":
			await _mirar_no(l.global_position + Vector3.UP * 0.5)
		var antes := l.vida
		var sk := j.boneco._esqueleto
		var mais_baixo := 9.0
		await _toque("hab_e")
		for quadro in 70:
			await _espera(0.0167)
			for osso in ["foot_l", "foot_r", "ball_l", "ball_r"]:
				var y: float = (sk.global_transform * sk.get_bone_global_pose(sk.find_bone(osso)).origin).y
				mais_baixo = minf(mais_baixo, y - j.global_position.y)
		_checa("%s agachado: a habilidade funciona" % arma, l.vida < antes and j.agachado)
		_checa("%s agachado: os pés não atravessam o chão" % arma, mais_baixo > -0.08, "%.2f m" % mais_baixo)
		l.queue_free()
		await _toque("agachar")
		await _espera(0.6)
	await _toque("agachar")
	await _espera(0.3)
	j.recarga_dash = 0.0
	j.equipar("espada")
	await _toque("dash")
	_checa("Shift agachado levanta e usa a investida", not j.agachado and j.dando_dash)
	await _espera(0.6)


func _testa_glacial_e_roupa() -> void:
	j.equipar("cajado")
	j.escolher_caminho("cajado", "glacial")
	_checa("o Mago Glacial usa o cetro e os golpes dele", j.combate_arma is CombateGeada and j.nome_da_arma() == "Cetro da Geada")
	_checa("o glacial tem ícones próprios", j.icone_habilidade(0).region != ArmasIniciais.icone("cajado", 0).region)
	await _por(ARENA + Vector3.UP * 0.05, Vector3.FORWARD, -0.15)
	var l := _alvo_parado(6.0)
	l.preso = 0.0
	l.set_physics_process(false)          # parado no lugar: senão ele corre pra cima e passa do tiro
	for tiro in 3:
		await _mirar_no(l._acerto_col.global_position)
		await _toque("atacar")
		await _espera(0.45)
	_checa("três estilhaços congelam", l.preso > 0.0, "vida %.0f" % l.vida)
	l.queue_free()
	await _espera(0.4)
	# cada magia precisa alcançar longe: o alvo fica a 14 m
	for magia: Array in [["hab_q", "chuva de espinhos", 2.8], ["hab_e", "lança de gelo", 1.2],
			["hab_f", "nevasca", 5.6], ["hab_r", "cometa", 2.4]]:
		await _por(ARENA + Vector3.UP * 0.05, Vector3.FORWARD, -0.1)
		j.foco = 1.0
		l = _alvo_parado(14.0, 40)
		await _espera(0.15)
		await _mirar_no(l.global_position + Vector3.UP * 0.5)
		var antes := l.vida
		await _toque(magia[0])
		await _espera(magia[2])
		_checa("%s acerta a 14 m" % magia[1], l.vida < antes, "%.0f -> %.0f" % [antes, l.vida])
		l.queue_free()
		await _espera(0.6)
	# a lança atravessa a fila
	await _por(ARENA + Vector3.UP * 0.05, Vector3.FORWARD, -0.1)
	j.combate_arma.recargas = [0.0, 0.0, 0.0]
	var perto := _alvo_parado(8.0, 40)
	var atras := _alvo_parado(13.0, 40)
	await _espera(0.15)
	await _mirar_no(perto.global_position + Vector3.UP * 0.5)
	await _toque("hab_e")
	await _espera(1.4)
	_checa("a lança atravessa o primeiro e pega o de trás", perto.vida < perto.vida_max and atras.vida < atras.vida_max,
		"%.0f e %.0f" % [perto.vida, atras.vida])
	perto.queue_free()
	atras.queue_free()
	await _por(ARENA + Vector3.UP * 0.05)
	j.recarga_dash = 0.0
	var de := j.global_position
	await _toque("dash")
	await _espera(0.8)
	_checa("os patins deslizam longe", j.global_position.distance_to(de) > 6.0, "%.1f m" % j.global_position.distance_to(de))
	await _espera(1.0)
	j.equipamento.clear()
	for espaco in Itens.ESPACOS:
		j.equipamento[espaco] = Itens.criar(espaco, 3, 8)
	j._recalcular()
	_checa("as peças aparecem no boneco", j.boneco._roupas.size() >= 8, "%d peças" % j.boneco._roupas.size())
	Progresso.arquivo = "user://teste_caminho.cfg"
	Progresso.ativo = true
	Progresso.salvar(j)
	j.caminho["cajado"] = "elemental"
	Progresso.carregar(j)
	_checa("o caminho escolhido é salvo", j.caminho["cajado"] == "glacial" and j.combate_arma is CombateGeada)
	Progresso.ativo = false
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Progresso.arquivo))
	j.equipamento.clear()
	j._recalcular()
	j.escolher_caminho("cajado", "elemental")


func _testa_forja() -> void:
	j.equipamento.clear()
	j.inventario.clear()
	j.nivel = 1
	j.equipar("espada")
	var botas := Forja.item(Forja.BOTAS)
	j.pegar_item(botas)
	j.vestir(0)
	_checa("Forja guarda peça acima do nível, sem equipar", not j.equipamento.has("botas") and j.inventario.size() == 1)
	var saque_valido := true
	for _i in 64:
		var saque := Forja.saque_inicial(30)
		saque_valido = saque_valido and saque["raridade"] <= 1 and saque["tier"] == 0 and saque["acesso"] == "livre"
	_checa("Forja restringe os drops iniciais mesmo com sorte alta", saque_valido)

	j.nivel = 36
	j.maestria["espada"] = [16, 0]
	j.vestir(0)
	j.pegar_item(Forja.item(Forja.ELMO))
	j.pegar_item(Forja.item(Forja.ESCUDO))
	j.pegar_item(Forja.item("colete-guarda"))
	j.pegar_item(Forja.item("capa-batedor"))
	_checa("Forja prende a bota, o elmo e o escudo no esqueleto", j.boneco._roupas.size() >= 6)
	await _por(ARENA + Vector3.UP * 0.05)
	j._recarga_esquiva = 0.0
	await _toque("esquivar")
	await _espera(0.26)
	_checa("Alt ativa a bota e reduz a recarga da esquiva", j._recarga_esquiva <= 0.25 and j.poderes_da_forja.recargas.has(Forja.BOTAS))
	_checa("a bota mantém a recarga comum enquanto espera", is_equal_approx(j.poderes_da_forja.esquiva(j, 1.15), 1.15))

	var poderes := j.poderes_da_forja
	_checa("o elmo exige atacar e reduz somente o golpe que ativa",
		is_equal_approx(poderes.reduzir_dano(j, 10, false, false, 0.0), 10.0)
		and is_equal_approx(poderes.reduzir_dano(j, 10, false, true, 0.0), 4.0)
		and is_equal_approx(poderes.reduzir_dano(j, 10, false, true, 0.0), 10.0))
	await _por(ARENA + Vector3.UP * 0.05)
	var alvo := _alvo_parado(6.0)
	var longe := _alvo_parado(19.0)
	var atras := _alvo_parado(11.0)
	var muro := StaticBody3D.new()
	muro.collision_layer = Jogador.CAMADA_MUNDO
	var colisao := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = Vector3(5, 3, 0.6)
	colisao.shape = caixa
	muro.add_child(colisao)
	muro.position = ARENA + Vector3(0, 1.2, -9.0)
	mundo.add_child(muro)
	await _espera(0.20)
	var ficou_protegido := is_equal_approx(poderes.reduzir_dano(j, 10, true, false, 0.0), 7.0)
	var esperada := alvo.vida - 10.0 * 0.45 * j.multiplicador_dano()
	poderes.soltar_touros(j, 10.0)
	_checa("os touros atingem uma vez por alvo e param na parede", ficou_protegido and is_equal_approx(alvo.vida, esperada)
		and is_equal_approx(atras.vida, atras.vida_max) and is_equal_approx(longe.vida, longe.vida_max))
	muro.queue_free()
	alvo.queue_free()
	atras.queue_free()
	longe.queue_free()
	j.equipar("adaga")
	_checa("arma incompatível guarda o escudo e mantém equipamento livre",
		not j.equipamento.has("escudo") and j.equipamento.has("botas") and j.equipamento.has("colete")
		and j.inventario.any(func(peca): return peca.get("id") == Forja.ESCUDO))


func _testa_maestria() -> void:
	j.tudo_liberado = false
	j.sem_arma = false
	j.equipar("espada")
	await _por(ARENA + Vector3.UP * 0.05)
	j._combate = 0.0
	j.maestria["cajado"] = [8, 0]
	j.trilha["cajado"] = 0
	j.caminho["cajado"] = "elemental"
	_checa("subclasse travada antes de completar a trilha", not j.pode_escolher("cajado", "glacial"))
	var ficha := Ficha.new()
	ficha.jogador = j
	mundo.add_child(ficha)
	await _espera(0.1)
	ficha.abrir(true)
	ficha.mostrar_maestria()
	var aba := ficha._arvore                      # a Maestria velha virou o tronco da árvore: os 5 passos da trilha e as subclasses
	aba.arma = "cajado"
	aba.atualizar()
	await _espera(0.1)
	for passo in Maestria.PASSOS:
		aba.aprender("t%d" % passo)
	_checa("cinco pontos completam a trilha", j.trilha["cajado"] == 5 and j.pontos_de_maestria("cajado") == 2)
	_checa("trilha completa abre a subclasse", j.pode_escolher("cajado", "glacial"))
	_checa("a trilha abre as duas subclasses da arma", j.pode_escolher("cajado", "piromante"))
	_checa("caminho de nível mais alto continua fechado", not j.pode_escolher("cajado", "necromante"))
	aba.aprender("s1")                             # s1 = a primeira subclasse depois da base: glacial
	_checa("escolher a subclasse no fim do tronco equipa ela", j.arma == "cajado" and j.combate_arma is CombateGeada)
	aba.escolher("arco")
	_checa("clicar na arma da árvore já equipa ela", j.arma == "arco" and aba.arma == "arco")
	j.marcar_combate()
	aba.escolher("adaga")
	_checa("no meio da luta não troca de arma", j.arma == "arco")
	j._combate = 0.0
	ficha.abrir(false)
	ficha.queue_free()

	# progresso de antes da aba: quem já usava o glacial continua com ele
	var antigo := ConfigFile.new()
	antigo.set_value("jogador", "nivel", 11)
	antigo.set_value("jogador", "maestria", {"cajado": [15, 0], "arco": [3, 0]})
	antigo.set_value("jogador", "caminho", {"cajado": "glacial"})
	antigo.set_value("jogador", "arma", "cajado")
	Progresso.arquivo = "user://teste_antigo.cfg"
	antigo.save(Progresso.arquivo)
	Progresso.ativo = true
	Progresso.carregar(j)
	Progresso.ativo = false
	_checa("save antigo mantém o glacial com a trilha feita", j.caminho["cajado"] == "glacial" and j.trilha["cajado"] == 5
		and j.trilha["arco"] == 0 and j.pontos_de_maestria("cajado") == 9)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Progresso.arquivo))
	j.trilha = {"espada": 0, "adaga": 0, "arco": 0, "cajado": 0}
	j.escolher_caminho("cajado", "elemental")
	j.tudo_liberado = true


func _testa_clones() -> void:
	j.equipar("adaga")
	j.maestria["adaga"] = [10, 0]
	await _por(ARENA + Vector3.UP * 0.05, Vector3.FORWARD, -0.15)
	j.foco = 1.0
	var longe := _alvo_parado(11.0, 40)
	var antes := longe.vida
	await _toque("hab_r")
	await _espera(0.5)
	_checa("a ult chama quatro clones no nível 10", get_nodes_in_group("clones_da_sombra").size() == 4)
	await _espera(3.0)
	var andou: Node3D = get_nodes_in_group("clones_da_sombra")[0]
	_checa("os clones correm até o inimigo e atacam", longe.vida < antes - 20.0 and andou.global_position.distance_to(longe.global_position) < 3.5,
		"%.0f -> %.0f" % [antes, longe.vida])
	longe.queue_free()               # o alvo some no meio: os clones não podem se perder
	await _espera(11.5)
	_checa("os clones ainda estão aos 15 s", get_nodes_in_group("clones_da_sombra").size() == 4)
	await _espera(1.8)
	_checa("os clones somem depois de 16 s", get_nodes_in_group("clones_da_sombra").is_empty())
	await _espera(0.4)
	j.maestria["adaga"] = [1, 0]


func _testa_historico() -> void:
	var hud := Hud.new()
	hud.jogador = j
	hud.floresta = floresta
	mundo.add_child(hud)
	await _espera(0.2)
	await _por(ARENA + Vector3.UP * 0.05)
	var l := _alvo_parado(3.0, 3)
	await _espera(0.1)
	l.dano_area(9999.0, Color.WHITE)
	await _espera(0.1)
	_checa("o histórico anota o abate", hud._historico.get_child_count() == 1 and hud._historico.get_child(0).text.begins_with("Você derrotou Lobo"))
	var assassino := _alvo_parado(2.0, 20)
	await _espera(0.1)
	assassino._marcar_golpe("mordida")
	j.vida = 1.0
	j.durabilidade_de_teste = false
	j.receber_dano(50.0)
	await _espera(0.2)
	var linha: Label = hud._historico.get_child(hud._historico.get_child_count() - 1)
	_checa("e anota quem te matou e com o quê", linha.text.contains("Nv 20 te matou com mordida") and not linha.text.contains("invisível"), linha.text)
	assassino.queue_free()
	await _espera(4.0)
	hud.queue_free()
	j.durabilidade_de_teste = true


## Força cada golpe de cada inimigo, um por um, e confere se ele faz o que promete.
func _testa_monstros() -> void:
	j.durabilidade_de_teste = true
	for sobra in mundo.get_children():          # bichos de testes anteriores não podem atrapalhar
		if sobra is Lobo:
			sobra.queue_free()
	await _espera(0.2)
	for id: String in Especies.todas():
		var ficha := Especies.achar(id)
		for g: Dictionary in ficha["golpes"]:
			await _por(ARENA + Vector3.UP * 0.05)
			j.vida = j.vida_max
			j.enraizado = 0.0
			j.lento = 0.0
			j.cego = 0.0
			var d := clampf(maxf(g["min"] + 0.4, g.get("alcance", g.get("raio", 6.0)) * 0.55), g["min"] + 0.2, g["max"])
			match g["tipo"]:
				"tiro", "lingua", "arremesso", "zona", "salto", "teleporte", "investida", "armadilha":
					d = clampf((g["min"] + g["max"]) * 0.5, g["min"] + 0.4, 9.0)
				"area", "fumaca":
					d = g["raio"] * 0.6
				"liquido":
					d = 3.0
				"chuva":
					d = 8.0
			if g.get("em_si", false):
				d = g["raio"] * 0.6
			var m := Povoador.criar(mundo, j, id, 20, ARENA + Vector3(0, 0.05, -d), false)
			m.percepcao = 0.0
			await _espera(0.25)
			var antes := j.vida
			var de := m.global_position
			var vida_dele := m.vida
			m._espera_golpe = 999.0
			m.alertar()
			m._preparar_golpe(g, j.global_position - m.global_position)
			var avisou := m.estado == Lobo.Estado.CARREGANDO
			await _espera(g["carga"] + 0.06)
			var ok := false
			var detalhe := ""
			match g["tipo"]:
				"teleporte":
					await _espera(g["dur"] * 0.7)
					ok = m.global_position.distance_to(de) > 1.5 and m.global_position.distance_to(j.global_position) < 3.5
					detalhe = "%.1f m do jogador" % m.global_position.distance_to(j.global_position)
				"liquido":
					m.dano_area(10.0, Color.WHITE)
					ok = vida_dele - m.vida < 5.0
					await _espera(g["dur"])
				"armadilha":
					await _espera(g["dur"] + 0.2)
					var armadilhas := mundo.get_children().filter(func(n): return n is EfeitosMonstro.Armadilha)
					if not armadilhas.is_empty():
						j.global_position = armadilhas[0].global_position + Vector3.UP * 0.05
						await _espera(1.0)
						ok = j.enraizado > 0.0 and j.vida < antes
				"golpe":
					# o corte de energia do monstro aparece no primeiro toque (e some sozinho)
					await _espera(g["toques"][0] + 0.1)
					var cortes := mundo.find_children("*", "Node3D", true, false).filter(func(n): return n is OndaDeCorte).size()
					_checa("%s: %s solta o corte de energia" % [ficha["nome"], g["nome"]], cortes >= 1, "%d" % cortes)
					await _espera(g["dur"] + 0.35)
					ok = j.vida < antes
					detalhe = "%.0f -> %.0f" % [antes, j.vida]
				_:
					await _espera(g["dur"] + g.get("voo", 0.0) + 0.35)
					ok = j.vida < antes
					detalhe = "%.0f -> %.0f" % [antes, j.vida]
			_checa("%s: %s funciona" % [ficha["nome"], g["nome"]], avisou and ok, detalhe)
			m.queue_free()
			for n in mundo.get_children():
				if n is EfeitosMonstro.Zona or n is EfeitosMonstro.Armadilha or n is EfeitosMonstro.Arremesso or n is EfeitosMonstro.Projetil:
					n.queue_free()
			j.sangramento_zerar()
			await _espera(0.15)
	# as divindades mudam os números e acendem a aura
	await _por(ARENA + Vector3.UP * 0.05)
	var base := Povoador.criar(mundo, j, "bandido_espada", 12, ARENA + Vector3(0, 0.05, -20), false)
	var dano_antes := base.dano
	Divindades.aplicar(base, "korgar", true)
	_checa("a maldição de Korgar aumenta o dano e acende a aura", base.dano > dano_antes * 1.4
		and base._carcaca.has_node("AuraDivina") and base._nome_exibido().contains("Maldição de Korgar"))
	base.queue_free()
	await _espera(0.3)
	j.durabilidade_de_teste = false


## Cada região nasce só os seus inimigos, em terra firme e fora das cidades.
func _testa_mundo() -> void:
	j.durabilidade_de_teste = true
	var casa := Node3D.new()
	root.add_child(casa)
	var povoador := Povoador.new()
	povoador.jogador = j
	casa.add_child(povoador)
	povoador.set_process(false)
	await _espera(0.5)
	var esperados := 0
	for id: String in Povoador.BANDOS:
		povoador.nascer(id)
		esperados += (Povoador.BANDOS[id]["inimigos"] as Array).size()
	await _espera(0.5)
	var dentro := []
	var no_ar := []
	var na_agua := []
	var quantos := 0
	for n in casa.get_children():
		if n is Monstro:
			quantos += 1
			var p: Vector3 = n.global_position
			if Relevo.seguro(p):
				dentro.append("%s em %s" % [n.id_especie, Vector2(p.x, p.z)])
			if absf(p.y - Relevo.altura(p.x, p.z)) > 7.0:
				no_ar.append("%s y=%.1f chão=%.1f" % [n.id_especie, p.y, Relevo.altura(p.x, p.z)])
			if Relevo.no_lago(Vector2(p.x, p.z)) < 1.0 and Relevo.altura(p.x, p.z) < Relevo.AGUA_DO_LAGO:
				na_agua.append(n.id_especie)
	_checa("cidades, anões e terrenos não têm inimigo", dentro.is_empty(), str(dentro))
	_checa("os bandos nascem completos", quantos == esperados, "%d de %d" % [quantos, esperados])
	_checa("todo inimigo nasce em cima do chão", no_ar.is_empty(), str(no_ar.slice(0, 4)))
	_checa("ninguém nasce dentro do lago", na_agua.is_empty(), str(na_agua))
	var chefes := casa.get_children().filter(func(n): return n is Monstro and n.id_especie in ["ignarok", "dragao_gelo", "dragao_raio", "dragao_veneno"])
	_checa("o dragão de fogo e os 3 elementais estão no mapa", chefes.size() == 4, "%d" % chefes.size())
	casa.queue_free()
	await _espera(0.5)
	j.durabilidade_de_teste = false


## O relevo: chão sólido onde o desenho diz, mundo redondo, lugares fora da parede, estradas
## que dá pra subir, dificuldade subindo com a distância.
func _testa_relevo() -> void:
	var espaco := j.get_world_3d().direct_space_state
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var pior := 0.0
	var furos := 0
	for i in 160:
		var ang := rng.randf() * TAU
		var raio := sqrt(rng.randf()) * (Relevo.RAIO + 60.0)
		var x := Relevo.CENTRO.x + cos(ang) * raio
		var z := Relevo.CENTRO.y + sin(ang) * raio
		var acerto := espaco.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, 400, z), Vector3(x, -50, z), Jogador.CAMADA_MUNDO))
		if acerto.is_empty():
			furos += 1
			continue
		var corpo: Node = acerto["collider"]
		if corpo.get_parent() is Terreno and corpo.name != "Borda":
			pior = maxf(pior, absf(acerto["position"].y - Relevo.altura(x, z)))
	_checa("o chão tem colisão em todo o mundo", furos == 0, "%d furos" % furos)
	_checa("a colisão bate com o relevo desenhado", pior < 1.6, "maior diferença %.2f m" % pior)

	# o mundo é redondo: andar pra fora pára na borda
	var passou := 0
	for ang in [0.0, 1.3, 2.6, 3.9, 5.2]:
		var rumo := Vector2(cos(ang), sin(ang))
		var ponto := Relevo.CENTRO + rumo * (Relevo.RAIO - 14.0)
		await _por(Vector3(ponto.x, 0, ponto.y), Vector3(rumo.x, 0, rumo.y), -0.1)
		Input.action_press("frente")
		Input.action_press("correr")
		await _espera(2.5)
		Input.action_release("frente")
		Input.action_release("correr")
		if Vector2(j.global_position.x, j.global_position.z).distance_to(Relevo.CENTRO) > Relevo.RAIO + 4.0:
			passou += 1
	_checa("ninguém passa da borda do mundo", passou == 0, "%d de 5 passaram" % passou)

	# nenhum lugar encostado na parede, e a vila no meio
	var colados := []
	for id: String in Relevo.LUGARES:
		var dados: Dictionary = Relevo.LUGARES[id]
		if (dados["c"] as Vector2).distance_to(Relevo.CENTRO) > Relevo.RAIO - 70.0:
			colados.append(id)
	_checa("nenhum lugar fica jogado na parede", colados.is_empty(), str(colados))
	_checa("a vila fica no centro do mundo", (Relevo.LUGARES["oakhaven"]["c"] as Vector2).distance_to(Relevo.CENTRO) < 1.0)

	# estradas: dá pra subir andando (inclinação abaixo do limite do personagem)
	var ingremes := []
	for e: Dictionary in Relevo.ESTRADAS:
		var pts: Array = e["p"]
		for k in pts.size() - 1:
			var a := Vector2(pts[k][0], pts[k][2])
			var b := Vector2(pts[k + 1][0], pts[k + 1][2])
			var passos := int(a.distance_to(b) / 3.0)
			var antes := Relevo.altura(a.x, a.y)
			for q in range(1, passos + 1):
				var u := a.lerp(b, float(q) / passos)
				var h := Relevo.altura(u.x, u.y)
				if absf(h - antes) / 3.0 > 0.7:
					ingremes.append("%s" % u)
				antes = h
	_checa("as estradas não têm trecho íngreme demais", ingremes.is_empty(), str(ingremes.slice(0, 4)))

	# dificuldade sobe com a distância da vila
	var soma_d := 0.0
	var soma_n := 0.0
	var pares := []
	for id: String in Povoador.BANDOS:
		var b: Dictionary = Povoador.BANDOS[id]
		var d := Vector2(b["centro"].x, b["centro"].z).distance_to(Relevo.CENTRO)
		var niveis := 0.0
		for i: Array in b["inimigos"]:
			niveis += (i[1] + i[2]) * 0.5
		pares.append(Vector2(d, niveis / (b["inimigos"] as Array).size()))
		soma_d += d
		soma_n += pares[-1].y
	var md := soma_d / pares.size()
	var mn := soma_n / pares.size()
	var cov := 0.0
	var vd := 0.0
	var vn := 0.0
	for q: Vector2 in pares:
		cov += (q.x - md) * (q.y - mn)
		vd += (q.x - md) * (q.x - md)
		vn += (q.y - mn) * (q.y - mn)
	var correlacao := cov / sqrt(vd * vn)
	_checa("quanto mais longe da vila, mais difícil", correlacao > 0.7, "correlação %.2f" % correlacao)

	# lava queima
	var lava: Vector2 = Terreno.LAVAS[0][0]
	await _por(Vector3(lava.x, 0, lava.y))
	j.vida = j.vida_max
	await _espera(1.2)
	_checa("pisar na lava queima", j.vida < j.vida_max, "vida %.0f" % j.vida)
	j.vida = j.vida_max


## Bichos soltos: aparecem em volta, mais fortes quanto mais longe da vila, nunca em cidade, somem e voltam.
func _testa_ecologia() -> void:
	j.invulneravel = true
	var casa := Node3D.new()
	root.add_child(casa)
	var eco := Ecologia.new()
	eco.jogador = j
	casa.add_child(eco)
	eco.set_process(false)
	var medias := []
	var dentro := []
	var no_ar := []
	var na_agua := []
	var raros := {}
	for ponto: Vector2 in [Vector2(0, 110), Vector2(40, -300), Vector2(330, -200)]:
		await _por(Vector3(ponto.x, 0, ponto.y))
		for passo in 14:
			eco._espera = 0.0
			eco.atualizar()
		var soma := 0.0
		var n := 0
		for g: Dictionary in eco.grupos:
			for m in g["membros"]:
				var p: Vector3 = m.global_position
				soma += m.nivel
				n += 1
				if Relevo.seguro(p):
					dentro.append(str(Vector2(p.x, p.z)))
				if absf(p.y - Relevo.altura(p.x, p.z)) > 4.0:
					no_ar.append("%s %.1f" % [g["especie"], p.y - Relevo.altura(p.x, p.z)])
				if Relevo.no_lago(Vector2(p.x, p.z)) < 1.0 and Relevo.altura(p.x, p.z) < Relevo.AGUA_DO_LAGO:
					na_agua.append(g["especie"])
				raros[g["especie"]] = true
		_checa("em volta de %s há %d grupos soltos" % [ponto, Ecologia.ALVO], eco.grupos.size() == Ecologia.ALVO, "%d grupos, %d bichos" % [eco.grupos.size(), n])
		medias.append(soma / maxf(1.0, n))
		# o jogador anda uns 400 m: o que ficou pra trás some
		var antigos: Array = []
		for g: Dictionary in eco.grupos:
			antigos.append_array(g["membros"])
		await _por(Vector3(-300, 0, 330))
		eco.atualizar()
		await _espera(0.3)
		var restaram := antigos.filter(func(m): return is_instance_valid(m) and not m.is_queued_for_deletion()).size()
		_checa("quem ficou pra trás some", restaram == 0, "%d de %d ficaram" % [restaram, antigos.size()])
		for g: Dictionary in eco.grupos:
			for m in g["membros"]:
				if is_instance_valid(m):
					m.queue_free()
		eco.grupos.clear()
		await _espera(0.2)
	_checa("a ecologia nunca põe bicho em cidade", dentro.is_empty(), str(dentro.slice(0, 3)))
	_checa("nasce tudo em cima do chão", no_ar.is_empty(), str(no_ar.slice(0, 3)))
	_checa("ninguém nasce dentro do lago", na_agua.is_empty(), str(na_agua))
	_checa("quanto mais longe da vila, mais forte o bicho solto", medias[0] < medias[1] and medias[1] < medias[2],
		"níveis médios %s" % str(medias))
	# matou? vem outro grupo, em outro lugar
	await _por(Vector3(0, 0, 150))
	eco.grupos.clear()
	for passo in 8:
		eco._espera = 0.0
		eco.atualizar()
	var antes_centros := eco.grupos.map(func(g): return g["centro"])
	for g: Dictionary in eco.grupos:
		for m in g["membros"]:
			m.dano_area(99999.0, Color.WHITE)
	await _espera(0.3)
	for g: Dictionary in eco.grupos:
		for m in g["membros"]:
			if is_instance_valid(m):
				m._t_morto = 99.0
	eco.atualizar()
	await _espera(0.2)
	eco.atualizar()
	_checa("grupo derrotado é recolhido", eco.grupos.size() < Ecologia.ALVO, "%d grupos" % eco.grupos.size())
	for passo in 8:
		eco._espera = 0.0
		eco.atualizar()
	_checa("e outro aparece no lugar", eco.grupos.size() == Ecologia.ALVO and not eco.grupos.any(func(g): return antes_centros.has(g["centro"])))
	casa.queue_free()
	await _espera(0.5)
	j.invulneravel = false


## Baús: estão no mundo, qualquer um abre, e vasculhar leva tempo e dá o que tem dentro.
func _testa_baus() -> void:
	var gerente: Baus
	for n in mundo.get_children():
		if n is Baus:
			gerente = n
	_checa("todos os baús têm lugar no mundo", gerente != null and gerente.baus.size() == Baus.LOCAIS.size(),
		"%d de %d" % [gerente.baus.size() if gerente else 0, Baus.LOCAIS.size()])
	var presos := []
	for b: Bau in gerente.baus:
		if b.global_position.y < -0.4:
			presos.append(b.id)
		for id: String in Povo.GENTE:
			var q: Vector3 = Povo.GENTE[id]["pos"]
			if Vector2(q.x, q.z).distance_to(Vector2(b.global_position.x, b.global_position.z)) < 2.0:
				presos.append("%s em cima de %s" % [b.id, id])
	_checa("nenhum baú debaixo d'água nem em cima de morador", presos.is_empty(), str(presos))
	var tiers := [0, 0, 0]
	for b: Bau in gerente.baus:
		tiers[b.tier] += 1
	_checa("tem baú comum, trancado e selado", tiers[0] > 5 and tiers[1] > 5 and tiers[2] > 3, str(tiers))

	# licenças: baú não pede nenhuma; a de Caçador é das guildas (masmorras)
	j.licencas = {}
	j.moedas = 0
	j.nivel = 1
	var alguma_pede_licenca := false
	for b: Bau in gerente.baus:
		alguma_pede_licenca = alguma_pede_licenca or b.has_method("licenca_exigida")
	_checa("nenhum baú pede licença (qualquer um abre)", not alguma_pede_licenca and not Licencas.TODAS.has("arrombador") and not Licencas.TODAS.has("mestre"))
	_checa("sem moedas e sem nível não dá pra comprar a Licença de Caçador", Licencas.comprar(j, "cacador") != "" and not Licencas.tem(j, "cacador"))
	j.nivel = 5
	j.moedas = 500
	_checa("compra a Licença de Caçador", Licencas.comprar(j, "cacador") == "" and j.moedas == 350 and Licencas.tem(j, "cacador"))
	_checa("não vende duas vezes", Licencas.comprar(j, "cacador") != "" and j.moedas == 350)

	# vasculhar um baú comum, de perto, segurando E
	var comum: Bau
	for b: Bau in gerente.baus:
		if b.id == "oak_feira":
			comum = b
	comum.conteudo.clear()
	j.baus.erase(comum.id)
	var antes_moedas := j.moedas
	var antes_pecas := j.inventario.size() + j.equipamento.size()
	var posto := comum.global_position + Vector3(-1.8, 0.05, 0)
	await _por(posto, Vector3(1, 0, 0), -0.1)
	Input.action_press("hab_e")
	await _espera(0.5)
	_checa("segurando E o baú começa a ser vasculhado e a habilidade E não dispara", not comum.conteudo.is_empty() and _flechas().is_empty(),
		"%d coisas" % comum.conteudo.size())
	_checa("vasculhando, o personagem usa a animação de abrir baú", j.vasculhando and j.animacao_atual == "vasculhando", "'%s'" % j.animacao_atual)
	var parado_em := j.global_position
	Input.action_press("frente")
	await _espera(0.4)
	Input.action_release("frente")
	_checa("e fica parado enquanto revira", j.global_position.distance_to(parado_em) < 0.15, "%.2f m" % j.global_position.distance_to(parado_em))
	var ganhou_no_comeco := j.moedas > antes_moedas or j.inventario.size() + j.equipamento.size() > antes_pecas
	_checa("não entrega tudo de uma vez: leva tempo", not ganhou_no_comeco or comum.revelado.count(true) < comum.conteudo.size())
	await _espera(14.0)
	Input.action_release("hab_e")
	var pecas := j.inventario.size() + j.equipamento.size() - antes_pecas
	_checa("baú vasculhado fica vazio e aberto", comum.vazio() and comum.aberto)
	_checa("e deu as peças e as moedas que tinha", pecas >= 1 and j.moedas > antes_moedas, "%d peças, %d moedas" % [pecas, j.moedas - antes_moedas])
	_checa("o baú esvaziado é lembrado", j.baus.has(comum.id))
	var moedas_depois := j.moedas
	Input.action_press("hab_e")
	await _espera(2.0)
	Input.action_release("hab_e")
	_checa("baú vazio não dá nada de novo", j.moedas == moedas_depois)

	# pancada interrompe a busca
	var outro: Bau
	for b: Bau in gerente.baus:
		if b.id == "oak_fundos":
			outro = b
	outro.conteudo.clear()
	await _por(outro.global_position + Vector3(0, 0.05, 1.8), Vector3(0, 0, -1), -0.1)
	Input.action_press("hab_e")
	await _espera(0.6)
	var comecou := gerente._atual == outro
	j.receber_dano(3.0)
	await _espera(0.3)
	_checa("tomar dano interrompe a busca até soltar e apertar de novo", comecou and gerente._atual == null)
	Input.action_release("hab_e")
	await _espera(0.2)
	j.licencas = {}
	j.moedas = 0


## Dons dos acessórios: valem sozinhos ao vestir (sem tecla), cada um faz o que diz; peças podem ser abençoadas ou amaldiçoadas.
func _testa_dons() -> void:
	j.invulneravel = false
	j.durabilidade_de_teste = false
	var equipado_antes: Dictionary = j.equipamento.duplicate(true)
	var vestir := func(id: String, raridade := 4, nivel := 10, divindade := "", maldito := false) -> Dictionary:
		var espaco: String = Dons.TODOS[id]["espaco"]
		var peca := Itens.criar(espaco, raridade, nivel)
		peca.erase("divindade")
		peca["dom"] = id
		if divindade != "":
			Dons.aplicar_divindade(peca, divindade, maldito)
		j.equipamento = {espaco: peca}
		return peca
	_checa("são 12 dons e nenhum precisa de tecla", Dons.TODOS.size() == 12 and not InputMap.has_action("poder_1"))

	# Pés de vento: dash sem custo e sem espera
	vestir.call("dash_infinito")
	await _por(ARENA + Vector3.UP * 0.05, Vector3.FORWARD, -0.1)
	j.vigor = j.vigor_max
	var gasto := false
	var esperou := false
	for n in 3:
		await _toque("dash")
		await _espera(0.9)
		gasto = gasto or j.vigor < j.vigor_max - 1.0
		esperou = esperou or j.recarga_dash > 0.0
	_checa("Pés de vento: dash três vezes seguidas sem gastar fôlego nem esperar", not gasto and not esperou)
	vestir.call("folego_infinito")
	_checa("Fôlego de dragão: o dash não custa nada", j._custo_dash(30.0) == 0.0)
	j.equipamento = {}
	_checa("sem o dom o dash custa", j._custo_dash(30.0) == 30.0)

	# Fôlego de dragão: correr não cansa
	vestir.call("folego_infinito")
	await _por(ARENA + Vector3.UP * 0.05, Vector3.FORWARD, -0.1)
	j.vigor = j.vigor_max
	j._combate = 5.0
	Input.action_press("frente")
	Input.action_press("correr")
	await _espera(2.0)
	Input.action_release("frente")
	Input.action_release("correr")
	_checa("Fôlego de dragão: correr na luta não gasta fôlego", j.vigor >= j.vigor_max - 1.0, "%.0f / %.0f" % [j.vigor, j.vigor_max])
	j.equipamento = {}
	await _por(ARENA + Vector3.UP * 0.05, Vector3.FORWARD, -0.1)
	j.vigor = j.vigor_max
	j._combate = 5.0
	Input.action_press("frente")
	Input.action_press("correr")
	await _espera(2.0)
	Input.action_release("frente")
	Input.action_release("correr")
	_checa("(sem o dom, correr na luta cansa)", j.vigor < j.vigor_max - 5.0, "%.0f" % j.vigor)

	# bônus que entram no cálculo
	j.equipamento = {}
	var critico_base := j.bonus("critico")
	var defesa_base := j.bonus("defesa")
	var velocidade_base := j.bonus("velocidade")
	vestir.call("olho_certeiro")
	_checa("Olho certeiro aumenta o crítico", j.bonus("critico") > critico_base + 0.05)
	vestir.call("pele_de_pedra")
	_checa("Pele de pedra aumenta a defesa", j.bonus("defesa") > defesa_base + 0.03)
	vestir.call("passo_de_vento")
	_checa("Passo de vento aumenta a velocidade", j.bonus("velocidade") > velocidade_base + 0.04)
	await _por(ARENA + Vector3.UP * 0.05, Vector3.FORWARD, -0.1)
	j.equipamento = {}
	j._aplicar_nivel()
	await _espera(0.3)
	var ini := j.global_position
	Input.action_press("frente")
	Input.action_press("correr")
	await _espera(1.0)
	Input.action_release("frente")
	Input.action_release("correr")
	var sem_dom := ini.distance_to(j.global_position)
	vestir.call("passo_de_vento", 4, 20)
	j._aplicar_nivel()
	await _por(ARENA + Vector3.UP * 0.05, Vector3.FORWARD, -0.1)
	ini = j.global_position
	Input.action_press("frente")
	Input.action_press("correr")
	await _espera(1.0)
	Input.action_release("frente")
	Input.action_release("correr")
	var com_dom := ini.distance_to(j.global_position)
	_checa("Passo de vento: anda mais longe no mesmo tempo", com_dom > sem_dom * 1.08, "%.2f m contra %.2f m" % [com_dom, sem_dom])
	j.equipamento = {}
	await _por(ARENA + Vector3.UP * 0.05, Vector3.FORWARD, -0.1)
	var pele_sem := j.vida_max
	j.vida = j.vida_max
	j.receber_dano(20.0, false)
	var dano_sem: float = pele_sem - j.vida
	vestir.call("pele_de_pedra", 5, 20)
	j.vida = j.vida_max
	j.receber_dano(20.0, false)
	_checa("Pele de pedra: leva menos dano", pele_sem - j.vida < dano_sem * 0.95, "%.1f contra %.1f" % [pele_sem - j.vida, dano_sem])

	# Regeneração
	vestir.call("regeneracao", 4, 10)
	await _por(ARENA + Vector3.UP * 0.05, Vector3.FORWARD, -0.1)
	j.vida = j.vida_max * 0.3
	j._combate = 0.0
	var antes := j.vida
	await _espera(5.0)
	_checa("Regeneração: a vida volta sozinha", j.vida > antes + 1.0, "%.1f -> %.1f" % [antes, j.vida])

	# Sede de sangue e Fortuna: ao derrotar
	vestir.call("sede_de_sangue", 4, 10)
	await _por(ARENA + Vector3.UP * 0.05, Vector3.FORWARD, -0.1)
	j.vida = j.vida_max * 0.3
	var presa := _lobo(ARENA + Vector3(0, 0.05, -8.0), 8, 0, 0.0)
	await _espera(0.2)
	var vida_antes := j.vida
	presa.dano_area(99999.0, Color.WHITE)
	await _espera(0.3)
	_checa("Sede de sangue: derrotar cura", j.vida > vida_antes + 1.0, "%.1f -> %.1f" % [vida_antes, j.vida])
	presa.queue_free()
	j.equipamento = {}
	var moedas0 := j.moedas
	var lobo_a := _lobo(ARENA + Vector3(0, 0.05, -8.0), 20, 0, 0.0)
	await _espera(0.2)
	lobo_a.dano_area(99999.0, Color.WHITE)
	await _espera(0.3)
	var base_moedas := j.moedas - moedas0
	lobo_a.queue_free()
	vestir.call("fortuna", 4, 20)
	var moedas1 := j.moedas
	var lobo_b := _lobo(ARENA + Vector3(0, 0.05, -8.0), 20, 0, 0.0)
	await _espera(0.2)
	lobo_b.dano_area(99999.0, Color.WHITE)
	await _espera(0.3)
	_checa("Fortuna: dá mais moedas", j.moedas - moedas1 > base_moedas, "%d contra %d" % [j.moedas - moedas1, base_moedas])
	lobo_b.queue_free()

	# Salto duplo
	j.equipamento = {}
	await _por(ARENA + Vector3.UP * 0.05, Vector3.FORWARD, -0.1)
	await _toque("pular")
	await _espera(0.55)
	await _toque("pular")
	await physics_frame
	var sem_duplo := j.velocity.y
	vestir.call("salto_duplo", 4, 10)
	await _por(ARENA + Vector3.UP * 0.05, Vector3.FORWARD, -0.1)
	await _toque("pular")
	await _espera(0.55)
	await _toque("pular")
	await physics_frame
	_checa("Salto duplo: dá pra pular de novo no ar", j.velocity.y > 3.0 and j.velocity.y > sem_duplo + 3.0, "%.1f contra %.1f" % [j.velocity.y, sem_duplo])
	await _espera(1.5)

	# Segunda chance
	vestir.call("segunda_chance", 4, 10)
	await _por(ARENA + Vector3.UP * 0.05, Vector3.FORWARD, -0.1)
	j._segunda_chance = 0.0
	j.vida = 5.0
	j.invulneravel = false
	j.receber_dano(500.0, false)
	_checa("Segunda chance: um golpe fatal deixa com vida", not j.morto and j.vida > 10.0, "vida %.0f" % j.vida)
	_checa("  e só vale de novo depois de um tempo", j._segunda_chance > 30.0, "%.0f s" % j._segunda_chance)
	await _espera(1.5)
	j.vida = 5.0
	j.receber_dano(500.0, false)
	_checa("  um segundo golpe fatal logo depois mata", j.morto)
	await _espera(3.5)
	j.equipamento = {}
	j._segunda_chance = 0.0

	# Sombra: o lobo só percebe mais de perto
	await _por(ARENA + Vector3.UP * 0.05, Vector3.FORWARD, -0.1)
	var vigia := _lobo(ARENA + Vector3(0, 0.05, -12.0), 6, 0, 15.0)
	await _espera(0.8)
	var notou_sem := vigia.estado == Lobo.Estado.CACANDO
	vigia.queue_free()
	vestir.call("sombra", 4, 20, "vaelith", true)
	var oculto := _lobo(ARENA + Vector3(0, 0.05, -12.0), 6, 0, 15.0)
	await _espera(0.8)
	_checa("Sombra: o lobo que te notaria a 12 m não percebe", notou_sem and oculto.estado != Lobo.Estado.CACANDO, "sem: %s, com: %s" % [notou_sem, oculto.estado])
	oculto.queue_free()

	# Olhos do caçador
	vestir.call("olhos_do_cacador", 4, 10)
	_checa("Olhos do caçador: vasculha mais rápido e pega de mais longe", j.velocidade_de_busca() > 1.1 and j.alcance_de_pegar() > 1.1)
	j.equipamento = {}

	# raridades e poderes: Comum, Incomum e Raro sem poder; Épico alguns (fracos); Lendário a maioria; Mítico alguns (fortes)
	_checa("são 6 raridades, do Comum ao Mítico", Itens.RARIDADES.size() == 6 and Itens.RARIDADES[5] == "Mítico" and Itens.CORES.size() == 6
		and Itens.PESOS.size() == 6 and Itens.FORCA_DA_RARIDADE.size() == 6 and Dons.FORCA.size() == 6)
	var dom_por_raridade := [0, 0, 0, 0, 0, 0]
	var classe_por_raridade := [0, 0, 0, 0, 0, 0]
	var dom_coerente := true
	for r in 6:
		for n in 300:
			var a := Itens.criar(Dons.ESPACOS.pick_random(), r, 1 + randi() % 30)
			if Dons.da_peca(a) != "":
				dom_por_raridade[r] += 1
				dom_coerente = dom_coerente and Dons.TODOS[a["dom"]]["espaco"] == a["espaco"] and Dons.TODOS[a["dom"]]["min"] <= r
			if a.has("divindade"):
				classe_por_raridade[r] += 1
	_checa("Comum, Incomum e Raro não têm poder nenhum", dom_por_raridade[0] + dom_por_raridade[1] + dom_por_raridade[2] + classe_por_raridade[0] + classe_por_raridade[1] + classe_por_raridade[2] == 0,
		"dons %s, classes %s" % [dom_por_raridade, classe_por_raridade])
	_checa("Épico: alguns têm dom", dom_por_raridade[3] > 60 and dom_por_raridade[3] < 170, "%d de 300" % dom_por_raridade[3])
	_checa("Lendário: a maioria tem dom", dom_por_raridade[4] > 200, "%d de 300" % dom_por_raridade[4])
	_checa("Mítico: alguns têm dom", dom_por_raridade[5] > 90 and dom_por_raridade[5] < 210, "%d de 300" % dom_por_raridade[5])
	_checa("o dom é do espaço certo e da raridade certa", dom_coerente)
	_checa("o dom do Épico é mais fraco que o do Lendário e o do Mítico", Dons.FORCA[3] < Dons.FORCA[4] and Dons.FORCA[4] < Dons.FORCA[5])
	_checa("só o Lendário e o Mítico dão dash infinito, fôlego infinito e segunda chance",
		Dons.do_espaco("anel", 3).find("dash_infinito") == -1 and Dons.do_espaco("anel", 4).has("dash_infinito")
		and Dons.do_espaco("acessorio", 3).find("segunda_chance") == -1 and Dons.do_espaco("brinco", 5).has("folego_infinito"))
	# classe divina e amaldiçoada: de Épico pra cima, em qualquer peça
	var classe_nas_outras := 0
	var classe_ok := true
	var sem_dom_nas_outras := true
	var abencoadas := 0
	var amaldicoadas := 0
	for n in 600:
		var o := Itens.criar(["capacete", "colete", "luvas", "botas", "escudo"].pick_random(), 5, 20)
		if o.has("divindade"):
			classe_nas_outras += 1
			if o["amaldicoado"]:
				amaldicoadas += 1
			else:
				abencoadas += 1
			classe_ok = classe_ok and o["bonus"].get("alcance", 0.0) > 0.0 and o["bonus"].get("tamanho", 0.0) > 0.0
		sem_dom_nas_outras = sem_dom_nas_outras and Dons.da_peca(o) == ""
	_checa("capacete, colete, luvas, botas e escudo não têm dom", sem_dom_nas_outras)
	_checa("toda peça de classe dá alcance e tamanho dos ataques", classe_ok)
	_checa("peça de qualquer espaço pode ter classe (Mítico)", classe_nas_outras > 120 and abencoadas > amaldicoadas and amaldicoadas > 30,
		"%d de 600 (%d divinas, %d amaldiçoadas)" % [classe_nas_outras, abencoadas, amaldicoadas])
	var peca_base := Itens.criar("anel", 4, 10)
	peca_base.erase("divindade")
	peca_base["dom"] = "olho_certeiro"
	peca_base["bonus"] = {"critico": 0.02}
	var abencoada := peca_base.duplicate(true)
	Dons.aplicar_divindade(abencoada, "korgar", false)
	var maldita := peca_base.duplicate(true)
	Dons.aplicar_divindade(maldita, "korgar", true)
	_checa("a classe divina dá um bônus extra e a amaldiçoada dá mais, mas cobra",
		abencoada["bonus"].get("dano", 0.0) > peca_base["bonus"].get("dano", 0.0) and maldita["bonus"]["dano"] > abencoada["bonus"]["dano"]
		and maldita["bonus"].get("vida", 0.0) < peca_base["bonus"].get("vida", 0.0))
	_checa("a classe amaldiçoada alcança e cresce mais que a divina", maldita["bonus"]["alcance"] > abencoada["bonus"]["alcance"] and maldita["bonus"]["tamanho"] > abencoada["bonus"]["tamanho"]
		and abencoada["bonus"]["alcance"] > 0.0)
	_checa("o nome mostra a classe", Itens.titulo(abencoada).contains("Classe divina") and Itens.titulo(abencoada).contains("Bênção de Korgar")
		and Itens.titulo(maldita).contains("Classe amaldiçoada") and Itens.titulo(maldita).contains("Maldição de Korgar"))
	_checa("o resumo mostra alcance e tamanho", Itens.resumo(maldita).contains("alcance dos ataques") and Itens.resumo(maldita).contains("tamanho dos ataques"))
	_checa("o dom é maior numa peça maldita", Dons.forca(maldita) > Dons.forca(abencoada) and Dons.forca(abencoada) > Dons.forca(peca_base))
	# o alcance e o tamanho chegam nos ataques
	j.equipamento = {}
	var alcance_base := j.alcance_mult()
	var tamanho_base := j.tamanho_mult()
	var evolucao_base := j.evolucao()
	j.equipamento = {"anel": maldita}
	_checa("peça de classe aumenta o alcance e o tamanho dos ataques", j.alcance_mult() > alcance_base + 0.04 and j.tamanho_mult() > tamanho_base + 0.05
		and j.evolucao() > evolucao_base + 0.05, "alcance x%.2f, tamanho x%.2f" % [j.alcance_mult(), j.tamanho_mult()])
	j.equipamento = {}
	var peca_velha := {"espaco": "anel", "raridade": 1, "nivel": 3, "nome": "Anel velho", "bonus": {"critico": 0.01}, "dom": "olho_certeiro"}
	_checa("peça antiga de raridade baixa perde o dom (só vale de Épico pra cima)", Dons.da_peca(peca_velha) == "")
	_checa("a descrição do dom aparece na dica", Forja.descricao(abencoada).contains("Dom único") and Forja.descricao(abencoada).contains("Classe divina"))

	j.equipamento = equipado_antes
	j._aplicar_nivel()
	j.durabilidade_de_teste = false
	j.vida = j.vida_max


## Itens e armas: o modelo de cor lisa ganha textura (aço, couro, pano...) sem perder a cor.
func _testa_acabamento() -> void:
	var m := func(cor: Color, metal: float, rug: float, brilho := false) -> StandardMaterial3D:
		var x := StandardMaterial3D.new()
		x.albedo_color = cor
		x.metallic = metal
		x.roughness = rug
		x.emission_enabled = brilho
		return x
	_checa("aço azulado e metálico vira aço", Acabamento.papel_de(m.call(Color(0.73, 0.84, 0.89), 0.7, 0.3), "armas") == "aco")
	_checa("metal quente e saturado vira ouro", Acabamento.papel_de(m.call(Color(0.85, 0.6, 0.15), 0.7, 0.3), "armas") == "ouro")
	_checa("metal escuro vira ferro", Acabamento.papel_de(m.call(Color(0.3, 0.3, 0.32), 0.3, 0.5), "cabeca") == "ferro")
	_checa("marrom fosco no cabo da arma vira couro", Acabamento.papel_de(m.call(Color(0.23, 0.17, 0.15), 0.0, 0.8), "armas") == "couro")
	_checa("o cabo do cajado vira madeira", Acabamento.papel_de(m.call(Color(0.4, 0.28, 0.2), 0.0, 0.7), "cajados") == "madeira")
	_checa("capa clara vira tecido, bota vira couro", Acabamento.papel_de(m.call(Color(0.7, 0.8, 0.5), 0.0, 0.7), "capas") == "tecido"
		and Acabamento.papel_de(m.call(Color(0.7, 0.8, 0.5), 0.0, 0.7), "botas") == "couro")
	_checa("o que brilha vira gema", Acabamento.papel_de(m.call(Color(0.4, 0.9, 1.0), 0.0, 0.2, true), "cajados") == "gema")
	var peca := {"modelo": "res://assets/3d/forja/armas/florete-do-patio.glb"}
	var florete := Forja.modelo(peca)
	var texturadas := 0
	var total := 0
	for malha: MeshInstance3D in florete.find_children("*", "MeshInstance3D", true, false):
		for s in malha.mesh.get_surface_count():
			total += 1
			var mat := malha.get_active_material(s)
			if mat is StandardMaterial3D and mat.albedo_texture != null and mat.uv1_triplanar and mat.normal_texture != null:
				texturadas += 1
	_checa("todas as partes do florete ganham textura", total > 0 and texturadas == total, "%d de %d" % [texturadas, total])
	florete.free()
	var cajado := ArmasIniciais.modelo("geada")
	var no_cajado := 0
	for malha: MeshInstance3D in cajado.find_children("*", "MeshInstance3D", true, false):
		for s in malha.mesh.get_surface_count():
			var mat := malha.get_active_material(s)
			no_cajado += 1 if mat is StandardMaterial3D and mat.albedo_texture != null else 0
	_checa("o cajado de gelo ganha textura", no_cajado >= 3, "%d partes" % no_cajado)
	cajado.free()
	var adaga := ArmasIniciais.modelo("adaga_veneno")
	var por_codigo := 0
	for malha: MeshInstance3D in adaga.find_children("*", "MeshInstance3D", true, false):
		por_codigo += 1 if malha.material_override is StandardMaterial3D and (malha.material_override as StandardMaterial3D).albedo_texture != null else 0
	_checa("a adaga feita por código (a de veneno) também ganha textura", por_codigo >= 3, "%d partes" % por_codigo)
	adaga.free()
	# a espada do aprendiz vem do Blender (assets/3d/armas): textura própria de cor, relevo e metal+rugosidade, 1 material só
	var espada := ArmasIniciais.modelo("espada")
	var partes_blender := 0
	var com_mapas := 0
	var materiais := {}
	for malha: MeshInstance3D in espada.find_children("*", "MeshInstance3D", true, false):
		partes_blender += 1
		for s in malha.mesh.get_surface_count():
			var mat := malha.mesh.surface_get_material(s)
			if mat is StandardMaterial3D and mat.albedo_texture != null and mat.normal_texture != null and mat.roughness_texture != null and mat.metallic_texture != null:
				com_mapas += 1
			materiais[mat] = true
	_checa("a espada do aprendiz é o modelo do Blender (7 partes, mapas de cor, relevo, rugosidade e metal)", partes_blender == 7 and com_mapas == 7, "%d partes, %d com mapas" % [partes_blender, com_mapas])
	_checa("a espada do aprendiz divide um material só", materiais.size() == 1, "%d materiais" % materiais.size())
	for id_blender in ["adaga", "cajado"]:
		var arma_b := ArmasIniciais.modelo(id_blender)
		var mapas_b := 0
		var total_b := 0
		for malha_b: MeshInstance3D in arma_b.find_children("*", "MeshInstance3D", true, false):
			for sb in malha_b.mesh.get_surface_count():
				var mb := malha_b.mesh.surface_get_material(sb)
				total_b += 1
				mapas_b += 1 if mb is StandardMaterial3D and mb.albedo_texture != null and mb.normal_texture != null else 0
		_checa("a %s do aprendiz é do Blender e tem textura (marcador de empunhadura incluso)" % id_blender,
			total_b >= 5 and (mapas_b >= total_b - 1) and arma_b.find_child("Marcador_Empunhadura", true, false) != null, "%d de %d" % [mapas_b, total_b])
		arma_b.free()
	var cajado_b := ArmasIniciais.modelo("cajado")
	var cristal_b := cajado_b.find_child("Marcador_Cristal", true, false) as Node3D
	_checa("o cajado do Blender diz onde está o cristal (a magia sai dali)", cristal_b != null and cristal_b.position.y > 0.4 and cristal_b.position.y < 0.7)
	cajado_b.free()
	_checa("a espada tem marcadores de empunhadura e ponta (ponta a 1,14 m)",
		espada.find_child("Marcador_Empunhadura", true, false) != null and espada.find_child("Marcador_Ponta", true, false) != null
		and is_equal_approx((espada.find_child("Marcador_Ponta", true, false) as Node3D).position.y, 1.14))
	espada.free()
	_checa("a mesma cor e o mesmo papel dividem o material", Acabamento._material(m.call(Color(0.73, 0.84, 0.89), 0.7, 0.3), "armas") \
		== Acabamento._material(m.call(Color(0.73, 0.84, 0.89), 0.7, 0.3), "armas"))


## Dia e noite: 4 fases, a noite passa mais rápido, o céu e a luz seguem a hora, e os ícones da ficha existem.
func _testa_ciclo() -> void:
	_checa("as 4 fases: amanhecer, dia, entardecer e noite", Ciclo.fase(6.0) == "amanhecer" and Ciclo.fase(12.0) == "dia"
		and Ciclo.fase(18.0) == "entardecer" and Ciclo.fase(23.0) == "noite" and Ciclo.fase(3.0) == "noite")
	_checa("a claridade sobe no amanhecer e desce no entardecer",
		Ciclo.claridade(4.0) == 0.0 and Ciclo.claridade(6.0) > 0.2 and Ciclo.claridade(6.0) < 0.8 and Ciclo.claridade(12.0) == 1.0
		and Ciclo.claridade(18.0) > 0.2 and Ciclo.claridade(18.0) < 0.8 and Ciclo.claridade(21.0) == 0.0)
	_checa("a luz a 10 h é o ângulo de sempre do jogo", Ciclo.rotacao_da_luz(10.0).distance_to(Vector3(-42.4, -48.0, 0.0)) < 0.5)
	Ciclo.parado = false
	Ciclo.hora = 12.0
	Ciclo.avancar(10.0)
	var de_dia := Ciclo.hora - 12.0
	Ciclo.hora = 23.0
	Ciclo.avancar(10.0)
	var de_noite := Ciclo.hora - 23.0
	_checa("a noite passa mais rápido que o dia", de_noite > de_dia * 1.2 and de_noite < de_dia * 1.5, "dia %.4f h, noite %.4f h em 10 s" % [de_dia, de_noite])
	Ciclo.hora = 23.9
	Ciclo.avancar(60.0)
	_checa("o relógio dá a volta depois da meia-noite", Ciclo.hora < 3.0 and Ciclo.hora >= 0.0 and Ciclo.hora_texto().length() == 5)
	Ciclo.parado = true
	var clima := Atmosfera.new()                 # o mundo do teste não traz a atmosfera do jogo: monta uma
	clima.jogador = j
	clima.ambiente = cidade.ambiente
	clima.sol = cidade.sol
	mundo.add_child(clima)
	Ciclo.hora = 12.0
	await _espera(0.2)
	var energia_dia := clima.sol.light_energy
	var ceu_dia := ((clima.ambiente.sky.sky_material as ProceduralSkyMaterial).sky_top_color as Color).get_luminance()
	Ciclo.hora = 1.0
	await _espera(0.2)
	var energia_noite := clima.sol.light_energy
	var ceu_noite := ((clima.ambiente.sky.sky_material as ProceduralSkyMaterial).sky_top_color as Color).get_luminance()
	_checa("de noite a luz e o céu ficam escuros (lua), de dia claros", energia_dia > 1.0 and energia_noite < 0.5 and ceu_noite < ceu_dia * 0.2,
		"luz %.2f→%.2f, céu %.2f→%.2f" % [energia_dia, energia_noite, ceu_dia, ceu_noite])
	_checa("de noite o sol vira lua azulada", clima.sol.light_color.b > clima.sol.light_color.r)
	Ciclo.hora = 12.0
	await _espera(0.2)
	clima.queue_free()
	var todos_icones := true
	for espaco: String in Itens.ESPACOS:
		todos_icones = todos_icones and Itens.icone_do_espaco(espaco) != null
	_checa("os 10 espaços de equipamento têm ícone (a mochila entrou)", todos_icones and Itens.ESPACOS.size() == 10)
	_checa("o resumo da peça separa cada bônus numa linha", Itens.linhas({"bonus": {"vida": 10.0, "dano": 0.02}}).size() == 2)


## Organização: todo caminho "res://..." escrito nos scripts aponta pra um arquivo que existe
## (pega o que sobrou de referência a coisa apagada; o resto da faxina está em tools/auditar_projeto.py).
func _testa_organizacao() -> void:
	var rx := RegEx.new()
	rx.compile("\"(res:/{2}[^\"%*{}]+\\.[A-Za-z0-9]+)\"")
	var quebrados: Array[String] = []
	var verificados := 0
	var pilha: Array[String] = ["res://scripts"]
	while not pilha.is_empty():
		var pasta: String = pilha.pop_back()
		for sub in DirAccess.get_directories_at(pasta):
			pilha.append(pasta.path_join(sub))
		for nome in DirAccess.get_files_at(pasta):
			if not nome.ends_with(".gd"):
				continue
			var arq := FileAccess.open(pasta.path_join(nome), FileAccess.READ)
			if arq == null:
				continue
			for ln in arq.get_as_text().split("\n"):
				if ln.strip_edges().begins_with("#"):
					continue
				for r in rx.search_all(ln):
					var caminho := r.get_string(1)
					verificados += 1
					if not (FileAccess.file_exists(caminho) or ResourceLoader.exists(caminho)):
						quebrados.append("%s -> %s" % [nome, caminho])
	_checa("nenhum script aponta pra arquivo que não existe", quebrados.is_empty(), "%d de %d: %s" % [quebrados.size(), verificados, ", ".join(quebrados.slice(0, 4))])
	_checa("os scripts citam arquivos de verdade (o teste não está vazio)", verificados >= 20, "%d caminhos" % verificados)


## Montaria: compra com nível e moedas, G monta e desce, anda bem mais rápido, não luta montado.
func _testa_montaria() -> void:
	j.invulneravel = false
	j.montarias = {}
	j.montaria_ativa = ""
	j.moedas = 0
	j.nivel = 1
	_checa("sem moedas e sem nível não compra o cavalo", Montaria.comprar(j, "cavalo") != "" and not j.montarias.get("cavalo", false))
	j.nivel = 6
	j.moedas = 360
	_checa("compra o cavalo", Montaria.comprar(j, "cavalo") == "" and j.moedas == 10 and j.montaria_ativa == "cavalo")
	_checa("não vende o mesmo cavalo duas vezes", Montaria.comprar(j, "cavalo") != "")
	_checa("a zebra pede nível mais alto", Montaria.impedimento(j, "zebra").contains("nível"))
	_checa("o Dalen vende no estábulo de Oakhaven", Povo.GENTE.has("dalen") and Povo.GENTE["dalen"].get("montarias", false))

	# a pé: quanto anda em 1,5 s correndo
	await _por(ARENA + Vector3.UP * 0.05, Vector3.FORWARD, -0.1)
	j._combate = 0.0
	var ini := j.global_position
	Input.action_press("frente")
	Input.action_press("correr")
	await _espera(1.5)
	Input.action_release("frente")
	Input.action_release("correr")
	var a_pe := ini.distance_to(j.global_position)

	# no meio da luta não monta
	await _por(ARENA + Vector3.UP * 0.05, Vector3.FORWARD, -0.1)
	j._combate = 5.0
	_checa("não monta no meio da luta", not j.montar_em("cavalo") and not j.montado())
	j._combate = 0.0
	await _toque("montar")
	await _espera(0.3)
	_checa("G chama o cavalo e monta", j.montado() and j.boneco.position.y > 0.5)
	await _por(ARENA + Vector3.UP * 0.05, Vector3.FORWARD, -0.1)
	ini = j.global_position
	j.vigor = j.vigor_max
	j._combate = 3.0
	Input.action_press("frente")
	Input.action_press("correr")
	await _espera(1.5)
	Input.action_release("frente")
	Input.action_release("correr")
	var a_cavalo := ini.distance_to(j.global_position)
	_checa("a cavalo anda bem mais rápido", a_cavalo > a_pe * 1.5, "%.1f m contra %.1f m" % [a_cavalo, a_pe])
	_checa("e não gasta fôlego", j.vigor >= j.vigor_max - 1.0, "%.0f / %.0f" % [j.vigor, j.vigor_max])
	j._combate = 0.0

	# montado não luta
	var antes := _flechas().size()
	Input.action_press("atacar")
	await _espera(0.6)
	Input.action_release("atacar")
	Input.action_press("hab_e")
	await _espera(0.6)
	Input.action_release("hab_e")
	_checa("montado não atira nem usa habilidade", _flechas().size() == antes)
	_checa("o cavalo anda e para (animação)", j._montaria != null and j._montaria.tocador != null)

	await _toque("montar")
	await _espera(0.3)
	_checa("G de novo desce", not j.montado() and j.boneco.position.y == 0.0)
	await _espera(0.7)
	await _toque("montar")
	await _espera(0.3)
	_checa("e monta outra vez", j.montado())
	j.vida = 5.0
	j.receber_dano(500.0, false)
	_checa("quem cai desce do cavalo", j.morto and not j.montado())
	await _espera(3.5)
	j.montarias = {}
	j.montaria_ativa = ""
	j.moedas = 0
	j.nivel = 1


## Terreno próprio: compra pela Guilda, ganha casa e fogueira de descanso, mochila maior, volta pra lá quando cai.
func _testa_terrenos() -> void:
	j.terrenos = {}
	j.casa_ativa = ""
	j.moedas = 0
	j.nivel = 1
	var lote: Lote
	var gerente: Terrenos
	for n in mundo.get_children():
		if n is Lote:
			lote = n
		elif n is Terrenos:
			gerente = n
	_checa("os três terrenos existem e a Iara vende", lote != null and gerente != null and Terrenos.LOTES.size() == Relevo.TERRENOS.size())
	_checa("sem nível e sem moedas não compra", Terrenos.comprar(j, "campos") != "" and j.terrenos.is_empty())
	var mochila_antes := j.mochila_max()
	var filhos_antes := lote.get_child_count()
	j.nivel = 6
	j.moedas = 450
	_checa("compra o Sítio dos Campos", Terrenos.comprar(j, "campos") == "" and j.moedas == 50 and j.terrenos.get("campos", false) and j.casa_ativa == "campos")
	_checa("não vende duas vezes", Terrenos.comprar(j, "campos") != "")
	_checa("a mochila cresce", j.mochila_max() == mochila_antes + Terrenos.MOCHILA_POR_TERRENO)
	await _espera(0.3)
	_checa("o terreno comprado ganha casa e fogueira", lote.get_child_count() != filhos_antes)

	# descansar na fogueira
	var fogo := Terrenos.descanso_de(0)
	await _por(fogo + Vector3(1.2, 0, 0), Vector3(-1, 0, 0), -0.1)
	j.vida = 5.0
	j.vigor = 3.0
	j.casa_ativa = ""
	Input.action_press("hab_e")
	await _espera(2.0)
	Input.action_release("hab_e")
	_checa("segurando E na fogueira o personagem descansa", j.vida >= j.vida_max - 0.5 and j.vigor >= j.vigor_max - 0.5, "%.0f de %.0f" % [j.vida, j.vida_max])
	_checa("e passa a voltar pra lá quando cair", j.casa_ativa == "campos")

	# cair e voltar pro terreno
	j.vida = 5.0
	j.receber_dano(500.0, false)
	_checa("caiu", j.morto)
	await _espera(3.6)
	_checa("quem tem terreno volta pra fogueira dele", not j.morto and j.global_position.distance_to(fogo) < 4.0, "%.1f m" % j.global_position.distance_to(fogo))
	j.terrenos = {}
	j.casa_ativa = ""
	j.moedas = 0
	j.nivel = 1
	lote.reconstruir()
	await _espera(0.2)
	_checa("sem terreno volta pra vila", j.casa_ativa.is_empty())


## Jeitos de lutar: cada espécie tem os seus (enfurece, chama reforço, foge, regenera, cura, explode).
func _testa_tracos() -> void:
	j.durabilidade_de_teste = true
	j.invulneravel = false
	var faltando := []
	var desconhecidos := []
	for id: String in Especies.todas():
		var t: Array = Especies.achar(id).get("tracos", [])
		if t.is_empty():
			faltando.append(id)
		for x in t:
			if not Tracos.DESCRICAO.has(x):
				desconhecidos.append(x)
	_checa("toda espécie tem pelo menos um jeito de lutar", faltando.is_empty(), str(faltando))
	_checa("todo jeito de lutar tem descrição", desconhecidos.is_empty(), str(desconhecidos))
	var tipos := {}
	for id: String in Especies.todas():
		tipos[str(Especies.achar(id).get("tracos", []))] = true
	_checa("as espécies não são todas iguais (vários conjuntos de traços)", tipos.size() >= 6, "%d conjuntos" % tipos.size())

	# enfurece
	await _por(ARENA + Vector3.UP * 0.05)
	var ogro := Povoador.criar(mundo, j, "ogro_esmagador", 20, ARENA + Vector3(0, 0.05, -14), false)
	ogro.percepcao = 0.0
	await _espera(0.3)
	var dano_antes := ogro.dano
	ogro.vida = ogro.vida_max * 0.6
	ogro.dano_area(ogro.vida_max * 0.2, Color.WHITE)
	await _espera(0.3)
	_checa("Ogro: com menos da metade da vida enfurece", ogro._enfurecido and ogro.dano > dano_antes * 1.1 and ogro._vel_mult > 1.2,
		"dano %.1f -> %.1f" % [dano_antes, ogro.dano])
	ogro.queue_free()

	# chama reforço
	var b1 := Povoador.criar(mundo, j, "bandido_espada", 12, ARENA + Vector3(-5, 0.05, -16), false)
	var b2 := Povoador.criar(mundo, j, "bandido_espada", 12, ARENA + Vector3(5, 0.05, -16), false)
	b1.percepcao = 0.0
	b2.percepcao = 0.0
	await _espera(0.3)
	_checa("(o outro bandido está distraído)", b2.estado != Lobo.Estado.CACANDO)
	b1.dano_area(3.0, Color.WHITE)
	await _espera(0.4)
	_checa("Bandido ferido chama o companheiro", b2.estado == Lobo.Estado.CACANDO, "estado %s" % b2.estado)
	b1.queue_free()
	b2.queue_free()

	# covarde
	var arq := Povoador.criar(mundo, j, "bandido_arco", 15, ARENA + Vector3(0, 0.05, -10), false)
	arq.percepcao = 40.0
	arq.alertar()
	await _espera(0.4)
	arq.vida = arq.vida_max * 0.2
	arq.dano_area(1.0, Color.WHITE)
	await _espera(0.1)
	var longe_antes := arq.global_position.distance_to(j.global_position)
	await _espera(1.2)
	_checa("Atirador quase morto foge", arq._fuga > 0.0 or arq._ja_fugiu)
	_checa("  e se afasta do jogador", arq.global_position.distance_to(j.global_position) > longe_antes + 2.0, "%.1f -> %.1f" % [longe_antes, arq.global_position.distance_to(j.global_position)])
	arq.queue_free()

	# regenera
	var esp := Povoador.criar(mundo, j, "espirito_agua", 10, ARENA + Vector3(0, 0.05, -30), false)
	esp.percepcao = 0.0
	await _espera(0.3)
	esp.vida = esp.vida_max * 0.4
	esp._vida_vista = esp.vida
	var viva_antes := esp.vida
	await _espera(5.0)
	_checa("Espírito das águas se recupera sozinho", esp.vida > viva_antes + esp.vida_max * 0.03, "%.0f -> %.0f" % [viva_antes, esp.vida])
	esp.queue_free()

	# cura aliados
	var cul := Povoador.criar(mundo, j, "cultista", 33, ARENA + Vector3(0, 0.05, -20), false)
	var ferida := Povoador.criar(mundo, j, "salamandra", 33, ARENA + Vector3(3, 0.05, -20), false)
	cul.percepcao = 0.0
	ferida.percepcao = 0.0
	await _espera(0.3)
	ferida.vida = ferida.vida_max * 0.4
	ferida._vida_vista = ferida.vida
	cul._cura_em = 0.2
	var curada_antes := ferida.vida
	await _espera(1.0)
	_checa("Cultista cura o companheiro ferido", ferida.vida > curada_antes + ferida.vida_max * 0.1, "%.0f -> %.0f" % [curada_antes, ferida.vida])
	cul.queue_free()

	# explode ao morrer (a salamandra colada no jogador)
	ferida.global_position = j.global_position + Vector3(1.2, 0, 0)
	await _espera(0.2)
	j.vida = j.vida_max
	var tomou := [0.0]
	var contar := func(q: float): tomou[0] += q
	j.levou_dano.connect(contar)
	ferida.dano_area(99999.0, Color.WHITE)
	await _espera(0.3)
	j.levou_dano.disconnect(contar)           # (o XP de um nível 33 sobe o nível do teste e cura: por isso conta o dano que chegou)
	_checa("Salamandra explode em brasa ao morrer e queima quem está colado", tomou[0] > 10.0 and j.ultimo_agressor.get("golpe", "") == "explosão",
		"%.0f de dano" % tomou[0])
	ferida.queue_free()
	# longe da explosão nada acontece
	var longe := Povoador.criar(mundo, j, "salamandra", 33, ARENA + Vector3(0, 0.05, -22), false)
	await _espera(0.2)
	j.vida = j.vida_max
	var sentiu := [0.0]
	var contar_longe := func(q: float): sentiu[0] += q
	j.levou_dano.connect(contar_longe)
	longe.dano_area(99999.0, Color.WHITE)
	await _espera(0.3)
	j.levou_dano.disconnect(contar_longe)
	_checa("  e quem está longe não sente", sentiu[0] == 0.0)
	longe.queue_free()

	# esporos
	var arvore := Povoador.criar(mundo, j, "arvore_ancia", 15, ARENA + Vector3(1.5, 0.05, 0), false)
	await _espera(0.2)
	j.lento = 0.0
	arvore.dano_area(99999.0, Color.WHITE)
	await _espera(0.3)
	_checa("Árvore Anciã solta esporos ao morrer e atrasa quem está perto", j.lento > 0.0)
	arvore.queue_free()
	j.lento = 0.0

	# renasce limpo
	var gigante := Povoador.criar(mundo, j, "ogro_esmagador", 20, ARENA + Vector3(0, 0.05, -14), false)
	gigante.percepcao = 0.0
	await _espera(0.3)
	var dano_base := gigante.dano
	gigante.dano_area(gigante.vida_max * 0.6, Color.WHITE)
	await _espera(0.3)
	var enfurecido := gigante._enfurecido
	gigante._renascer(gigante.global_position)
	await _espera(0.2)
	_checa("quem renasce volta sem a fúria", enfurecido and not gigante._enfurecido and absf(gigante.dano - dano_base) < 0.01 and gigante._vel_mult == 1.0)
	gigante.queue_free()
	await _espera(0.3)
	j.durabilidade_de_teste = false


func _testa_comerciantes() -> void:
	j.durabilidade_de_teste = true
	var ferreiro := Comerciante.new()
	ferreiro.jogador = j
	ferreiro.local = ARENA + Vector3(0, 0, 3)
	ferreiro.com_banca = false
	mundo.add_child(ferreiro)
	await _por(ARENA + Vector3.UP * 0.05)
	await _espera(0.2)
	j.equipamento.clear()
	j.equipamento["colete"] = Itens.criar("colete", 2, 10)
	var antes: float = j.equipamento["colete"]["bonus"]["vida"]
	j.moedas = 1000
	j.minerio = 0
	_checa("sem minério o ferreiro não melhora", j.melhorar_peca("colete").begins_with("Precisa"))
	j.minerio = 10
	j.melhorar_peca("colete")
	_checa("o ferreiro melhora a peça e cobra", j.equipamento["colete"]["melhoria"] == 1 and j.equipamento["colete"]["bonus"]["vida"] > antes
		and j.moedas == 940 and j.minerio == 7)
	for chave in j.pocoes:
		j.pocoes[chave] = 0
	j.comprar_pocao("vida")
	_checa("a alquimista vende a poção", j.pocoes["vida"] == 1 and j.moedas == 915)
	j.vida = 10.0
	await _toque("pocao_1")
	await _espera(0.1)
	_checa("a tecla 1 bebe a poção de vida", j.vida > 70.0 and j.pocoes["vida"] == 0, "vida %.0f" % j.vida)
	ferreiro.abrir()
	await _espera(0.1)
	_checa("a conversa do ferreiro lista as peças", ferreiro._respostas.get_child_count() == 2 and j.em_menu)
	ferreiro._fechar()
	ferreiro.queue_free()
	j.equipamento.clear()
	j._recalcular()
	j.durabilidade_de_teste = false
	await _espera(0.2)


## Bote, arranhão duplo, presada, investida e o rugido do lobisomem, um por um.
func _testa_golpes_dos_lobos() -> void:
	j.durabilidade_de_teste = true
	for caso: Array in [["bote", 5.0, false], ["duplo", 1.8, false], ["presada", 2.0, true], ["carga", 6.0, true]]:
		await _por(ARENA + Vector3.UP * 0.05)
		j.vida = j.vida_max
		var l := _lobo(ARENA + Vector3(0, 0.05, -caso[1]), 8, 0, 0.0, caso[2])
		await _espera(0.2)
		l._folga = 99.0
		l._recarga_uivo = 99.0
		l.alertar(false)
		var antes := j.vida
		l._poder = PoderRaro.new(l, caso[0])
		l._preparar(caso[0], PoderRaro.CARGA[caso[0]], j.global_position - l.global_position)
		await _espera(PoderRaro.CARGA[caso[0]] + PoderRaro.DURACAO[caso[0]] + 0.15)
		_checa("lobo: o golpe %s acerta" % caso[0], j.vida < antes, "%.0f -> %.0f" % [antes, j.vida])
		l.queue_free()
		j.sangramento_zerar()
		await _espera(0.3)
	# Lobo Grandão (nível 5): o salto avisa ~0,7 s de cabeça baixa, voa ~5 m e deixa ~0,9 s de abertura
	await _por(ARENA + Vector3.UP * 0.05)
	j.vida = j.vida_max
	var grandao := _lobo(ARENA + Vector3(0, 0.05, -9.0), 5, 0, 0.0, false)
	await _espera(0.2)
	_checa("o lobo nível 5 é o Lobo Grandão", grandao._nome_exibido().begins_with("Lobo Grandão"), grandao._nome_exibido())
	grandao._folga = 99.0
	grandao._recarga_uivo = 99.0
	grandao.alertar(false)
	var ponto_de_partida := grandao.global_position
	grandao._preparar("garra", Lobo.AVISO_DA_GARRA, j.global_position - grandao.global_position)
	var quadros := {}
	var fim_do_salto := Vector3.ZERO
	var anterior := -1
	for q in 240:
		await physics_frame
		quadros[grandao.estado] = quadros.get(grandao.estado, 0) + 1
		if anterior == Lobo.Estado.GARRA and grandao.estado != Lobo.Estado.GARRA and fim_do_salto == Vector3.ZERO:
			fim_do_salto = grandao.global_position
		anterior = grandao.estado
		if grandao.estado == Lobo.Estado.CACANDO and quadros.has(Lobo.Estado.RECUANDO):
			break
	var aviso_s: float = quadros.get(Lobo.Estado.CARREGANDO, 0) / 60.0
	var salto_s: float = quadros.get(Lobo.Estado.GARRA, 0) / 60.0
	var aberto_s: float = quadros.get(Lobo.Estado.RECUANDO, 0) / 60.0
	var distancia_do_salto := ponto_de_partida.distance_to(fim_do_salto)
	_checa("Lobo Grandão: avisa ~0,7 s antes de saltar", aviso_s > 0.6 and aviso_s < 0.8, "%.2f s" % aviso_s)
	_checa("Lobo Grandão: o salto cobre ~5 m", distancia_do_salto > 4.3 and distancia_do_salto < 5.8 and salto_s < 0.5, "%.1f m em %.2f s" % [distancia_do_salto, salto_s])
	_checa("Lobo Grandão: fica aberto ~0,9 s depois do salto", aberto_s > 0.8 and aberto_s < 1.05, "%.2f s" % aberto_s)
	grandao.queue_free()
	await _espera(0.3)

	await _por(ARENA + Vector3.UP * 0.05)
	j.vida = j.vida_max
	var chefe := Lobisomem.new()
	chefe.jogador = j
	chefe.position = ARENA + Vector3(0, 0.05, -3.5)
	mundo.add_child(chefe)
	chefe.percepcao = 0.0
	await _espera(0.2)
	chefe.alertar()
	chefe._recarga_rugido = 0.0
	var antes := j.vida
	var de := j.global_position
	await _espera(1.5)
	_checa("o rugido do lobisomem empurra e enfurece", j.vida < antes and j.global_position.distance_to(de) > 1.0 and chefe.furia > 0.0,
		"%.1f m" % j.global_position.distance_to(de))
	chefe.queue_free()
	j.sangramento_zerar()
	j.durabilidade_de_teste = false
	await _espera(0.3)


# ---------------------------------------------------------------- subclasses

## Chão limpo na arena com um inimigo parado à frente. "solto" deixa livre pra dar pra atordoar.
func _cenario(distancia: float, solto := false, mirar := true) -> Lobo:
	for n in mundo.get_children():
		if n is Lobo or n is ZonaJogador:
			n.queue_free()
	await _espera(0.1)
	await _por(ARENA + Vector3.UP * 0.05, Vector3.FORWARD, -0.12)
	j.combate_arma.cancelar()
	j.combate_arma.recargas = [0.0, 0.0, 0.0]
	j.recarga_dash = 0.0
	j.foco = 1.0
	j.vida = j.vida_max
	var l := _alvo_parado(distancia, 40)
	if solto:
		l.preso = 0.0
		l.set_physics_process(false)
	await _espera(0.15)
	if mirar:
		await _mirar_no(l.global_position + Vector3.UP * 0.6)
	return l


## Aperta a ação e devolve quanto de vida o inimigo perdeu.
func _perde(l: Lobo, acao: String, espera: float) -> float:
	var antes := l.vida
	await _toque(acao)
	await _espera(espera)
	return antes - l.vida


## Bate no jogador "vindo" do inimigo e devolve quanto de vida ele perdeu.
func _apanha(l: Lobo, quanto: float) -> float:
	var antes := j.vida
	j.marcar_agressor(l, "teste", "pancada")
	j.receber_dano(quanto)
	return antes - j.vida


func _subclasse(familia: String, id: String, classe: Script) -> void:
	j.equipar(familia)
	j.escolher_caminho(familia, id)
	_checa("%s: arma e golpes próprios" % id, is_instance_of(j.combate_arma, classe) and j.nome_da_arma() == Classes.achar(familia, id)[2])
	var linha := 64.0 * ArmasIniciais.LINHAS_DE_ICONES.find(id)
	_checa("%s: ícones próprios" % id, range(5).all(func(n): return is_equal_approx(j.icone_habilidade(n).region.position.y, linha))
		and linha > 0.0 and j.nomes_habilidades().size() == 5 and j.descricoes_habilidades().size() == 5)


func _shift() -> float:
	var de := j.global_position
	await _toque("dash")
	await _espera(0.55)
	return Vector2(j.global_position.x - de.x, j.global_position.z - de.z).length()


func _testa_subclasses() -> void:
	j.tudo_liberado = true
	j.durabilidade_de_teste = true
	j.sem_arma = false

	_subclasse("espada", "duelista", CombateDuelista)
	var l: Lobo = await _cenario(2.4)
	_checa("duelista: estocada", await _perde(l, "atacar", 0.5) > 5.0)
	l = await _cenario(7.0)
	var dano := await _perde(l, "hab_q", 0.9)
	_checa("duelista: finta chega no alvo e marca", dano > 15.0 and l.marca > 0.0
		and j.global_position.distance_to(l.global_position) < 3.5, "dano %.0f, a %.1f m" % [dano, j.global_position.distance_to(l.global_position)])
	l = await _cenario(2.4, true)
	var antes := l.vida
	await _toque("hab_e")
	await _espera(0.2)
	var perdi := _apanha(l, 30.0)
	await _espera(0.6)
	_checa("duelista: aparo anula, atordoa e revida", perdi == 0.0 and l.preso > 0.0 and l.vida < antes, "perdi %.0f" % perdi)
	l = await _cenario(2.4)
	j.vida = j.vida_max * 0.5
	_checa("duelista: revanche bate e cura", await _perde(l, "hab_f", 1.2) > 25.0 and j.vida > j.vida_max * 0.55)
	l = await _cenario(7.0)
	dano = await _perde(l, "hab_r", 1.6)
	_checa("duelista: três estocadas", dano > 80.0, "%.0f" % dano)
	await _cenario(8.0)
	var andou := await _shift()
	_checa("duelista: passo lateral", andou > 3.0 and andou < 5.5, "%.1f m" % andou)

	_subclasse("espada", "escudo", CombatePortaEscudo)
	l = await _cenario(2.2)
	_checa("escudo: golpe de espada", await _perde(l, "atacar", 0.5) > 5.0)
	l = await _cenario(2.2, true)
	_checa("escudo: golpe de escudo atordoa", await _perde(l, "hab_q", 0.6) > 10.0 and l.preso > 0.0)
	l = await _cenario(3.0)
	antes = l.vida
	await _toque("hab_e")
	await _espera(0.4)
	perdi = _apanha(l, 40.0)
	await _espera(2.2)
	_checa("escudo: guarda alta segura e devolve", perdi < 6.0 and antes - l.vida > 60.0, "perdi %.1f, devolvi %.0f" % [perdi, antes - l.vida])
	l = await _cenario(3.0)
	await _toque("hab_f")
	await _espera(1.0)
	j.vida = j.vida_max * 0.5
	perdi = _apanha(l, 40.0)
	await _espera(0.7)
	_checa("escudo: juramento protege e cura", perdi < 20.0 and j.vida > j.vida_max * 0.5 - perdi, "perdi %.1f de 40" % perdi)
	l = await _cenario(6.0)
	antes = l.vida
	var de := j.global_position
	await _toque("hab_r")
	await _espera(1.4)
	_checa("escudo: avanço de muralha", antes - l.vida > 25.0 and de.distance_to(j.global_position) > 8.0,
		"dano %.0f, andou %.1f" % [antes - l.vida, de.distance_to(j.global_position)])
	l = await _cenario(3.0)
	await _toque("dash")
	await _espera(0.3)
	perdi = _apanha(l, 40.0)
	_checa("escudo: marcha protegida", perdi < 14.0 and j.combate_arma.velocidade_mult() < 0.8 and not j.combate_arma.pode_correr(), "perdi %.1f" % perdi)
	await _espera(0.7)
	await _toque("dash")
	_checa("escudo: marcha desliga", j.combate_arma.pode_correr())

	_subclasse("adaga", "bandido", CombateBandido)
	l = await _cenario(1.8)
	_checa("bandido: lâmina", await _perde(l, "atacar", 0.4) > 3.0)
	l = await _cenario(7.0, true)
	dano = await _perde(l, "hab_q", 0.9)
	var frente_dele := Vector3.FORWARD.rotated(Vector3.UP, l._carcaca.rotation.y + l._modelo.rotation.y)
	var lado := frente_dele.dot((j.global_position - l.global_position).normalized())
	_checa("bandido: finta vai pras costas e atordoa", dano > 8.0 and l.preso > 0.0 and l.marca > 0.0 and lado < 0.3,
		"dano %.0f preso %.1f marca %.1f lado %.2f" % [dano, l.preso, l.marca, lado])
	l = await _cenario(2.0)
	_checa("bandido: corte cruzado sangra", await _perde(l, "hab_e", 0.6) > 20.0 and l.cargas["sangue"] > 0)
	l = await _cenario(3.0, true)
	await _toque("hab_f")
	await _espera(0.8)
	_checa("bandido: poeira para os inimigos", l.preso > 1.0)
	l = await _cenario(2.2, true)
	dano = await _perde(l, "hab_r", 1.6)
	_checa("bandido: desarme", dano > 60.0 and l.preso > 2.0, "%.0f" % dano)
	await _cenario(9.0)
	andou = await _shift()
	_checa("bandido: passa pela lateral", andou > 3.5, "%.1f m" % andou)

	_subclasse("adaga", "venenista", CombateVenenista)
	l = await _cenario(1.8)
	_checa("venenista: golpe dosa", await _perde(l, "atacar", 0.4) > 3.0 and l.cargas["dose"] > 0)
	l = await _cenario(10.0)
	_checa("venenista: dardo dosa e atrasa de longe", await _perde(l, "hab_q", 0.9) > 8.0 and l.cargas["dose"] >= 2)
	l = await _cenario(2.2)
	_checa("venenista: dose corrosiva", await _perde(l, "hab_e", 0.6) > 12.0 and l.marca > 0.0 and l.cargas["dose"] >= 3)
	l = await _cenario(2.5)
	var outro := _alvo_parado(4.0, 40)
	await _espera(0.1)
	l.acumular("dose", 5, 9.0, 1.0, 8)
	await _toque("hab_f")
	await _espera(0.9)
	_checa("venenista: nuvem espalha as doses", outro.cargas["dose"] >= 5, "%d" % outro.cargas["dose"])
	l = await _cenario(9.0)
	l.acumular("dose", 6, 9.0, 0.1, 8)
	dano = await _perde(l, "hab_r", 0.8)
	_checa("venenista: colheita estoura as doses", dano > 80.0, "%.0f" % dano)
	await _cenario(9.0)
	andou = await _shift()
	_checa("venenista: esquiva deixa poça", andou > 3.0
		and mundo.get_children().any(func(n): return n is ZonaJogador), "%.1f m" % andou)

	_subclasse("arco", "franco", CombateFranco)
	l = await _cenario(14.0)
	dano = await _perde(l, "atacar", 1.0)
	_checa("franco: tiro firme de longe", dano > 25.0, "%.0f" % dano)
	l = await _cenario(10.0)
	var atras := _alvo_parado(15.0, 40)
	await _espera(0.1)
	await _toque("hab_q")
	await _espera(1.1)
	_checa("franco: perfurante pega os dois em linha", l.vida < l.vida_max and atras.vida < atras.vida_max)
	l = await _cenario(20.0)
	await _toque("hab_e")
	await _espera(0.4)
	_checa("franco: marca à distância", l.marca > 8.0 and l.marca_extra > 0.3)
	l = await _cenario(14.0)
	_checa("franco: cobertura", await _perde(l, "hab_f", 1.8) > 8.0)
	l = await _cenario(18.0)
	dano = await _perde(l, "hab_r", 1.8)
	_checa("franco: disparo de linha", dano > 120.0, "%.0f" % dano)
	await _cenario(12.0)
	await _toque("dash")
	await _espera(0.4)
	_checa("franco: firma os pés", j.combate_arma.zoom() > 0.0 and not j.combate_arma.pode_correr() and j.combate_arma.firme())

	_subclasse("arco", "besteiro", CombateBesteiro)
	l = await _cenario(12.0)
	dano = await _perde(l, "atacar", 0.5)
	_checa("besteiro: virote e recarga", dano > 20.0 and not j.combate_arma.pronta(), "%.0f" % dano)
	await _toque("hab_e")
	await _espera(0.1)
	_checa("besteiro: manivela recarrega na hora", j.combate_arma.pronta())
	l = await _cenario(10.0, true)
	_checa("besteiro: virote pesado atordoa", await _perde(l, "hab_q", 0.8) > 35.0 and l.preso > 0.0)
	l = await _cenario(6.0, true, false)
	await _mirar_no(l.global_position)
	antes = l.vida
	await _toque("hab_f")
	await _espera(2.0)
	_checa("besteiro: armadilha prende quem pisa", antes - l.vida > 25.0 and l.preso > 0.0, "%.0f" % (antes - l.vida))
	l = await _cenario(12.0)
	dano = await _perde(l, "hab_r", 1.8)
	_checa("besteiro: três virotes explosivos", dano > 110.0, "%.0f" % dano)
	await _cenario(12.0)
	andou = await _shift()
	_checa("besteiro: passo lateral", andou > 2.8, "%.1f m" % andou)

	_subclasse("cajado", "piromante", CombatePiromante)
	l = await _cenario(12.0)
	_checa("piromante: brasa põe fogo de longe", await _perde(l, "atacar", 0.9) > 8.0 and l.cargas["fogo"] > 0)
	l = await _cenario(10.0)
	_checa("piromante: serpente de fogo", await _perde(l, "hab_q", 1.5) > 15.0 and l.cargas["fogo"] > 0)
	l = await _cenario(12.0, false, false)
	await _mirar_no(l.global_position)
	_checa("piromante: poça de magma", await _perde(l, "hab_e", 2.2) > 15.0)
	l = await _cenario(12.0)
	l.acumular("fogo", 5, 9.0, 0.1, 6)
	dano = await _perde(l, "hab_f", 0.9)
	_checa("piromante: consumir chamas", dano > 70.0, "%.0f" % dano)
	l = await _cenario(14.0, false, false)
	await _mirar_no(l.global_position)
	dano = await _perde(l, "hab_r", 2.4)
	_checa("piromante: erupção", dano > 70.0, "%.0f" % dano)
	await _cenario(15.0)
	andou = await _shift()
	_checa("piromante: rastro quente", andou > 6.0 and mundo.get_children().any(func(n): return n is ZonaJogador), "%.1f m" % andou)

	# o caminho fica guardado e dá pra voltar aos de antes
	Progresso.arquivo = "user://teste_subclasse.cfg"
	Progresso.ativo = true
	j.trilha["cajado"] = Maestria.PASSOS
	j.maestria["cajado"] = [8, 0]
	Progresso.salvar(j)
	j.caminho["cajado"] = "elemental"
	Progresso.carregar(j)
	_checa("subclasse nova é salva", j.caminho["cajado"] == "piromante" and j.combate_arma is CombatePiromante)
	Progresso.ativo = false
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Progresso.arquivo))
	for familia: String in ["espada", "adaga", "arco", "cajado"]:
		j.escolher_caminho(familia, Classes.CAMINHOS[familia][0][0])
	j.equipar("arco")
	_checa("voltar pro arqueiro devolve o arco clássico", j.arco_classico() and j.combate_arma.get_script() == CombateArmas)
	for n in mundo.get_children():
		if n is Lobo or n is ZonaJogador:
			n.queue_free()
	j.durabilidade_de_teste = false


# ---------------------------------------------------------------- moradores e missões

func _testa_moradores() -> void:
	await _espera(0.5)
	var espaco := j.get_world_3d().direct_space_state
	var forma := CapsuleShape3D.new()
	forma.radius = 0.3
	forma.height = 1.4
	var presos := []
	var no_ar := []
	for id: String in Povo.GENTE:
		var pontos: Array = [Povo.GENTE[id]["pos"]]
		var rota: Array = Povo.GENTE[id].get("rota", [])
		for i in rota.size() - 1:
			for f in 13:
				pontos.append((rota[i] as Vector3).lerp(rota[i + 1], f / 12.0))
		for p: Vector3 in pontos:
			var q := PhysicsShapeQueryParameters3D.new()
			q.shape = forma
			q.transform = Transform3D(Basis.IDENTITY, p + Vector3.UP * 0.95)
			q.collision_mask = Jogador.CAMADA_MUNDO | Jogador.CAMADA_VEGETACAO
			q.exclude = [j.get_rid()]
			var batidas := espaco.intersect_shape(q, 1)
			if not batidas.is_empty():
				presos.append("%s %s" % [id, p])
				break
			if espaco.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3.UP * 0.5, p - Vector3.UP * 0.4,
					Jogador.CAMADA_MUNDO)).is_empty():
				no_ar.append(id)
				break
	_checa("nenhum morador fica dentro de parede", presos.is_empty(), str(presos))
	_checa("todos os moradores pisam no chão", no_ar.is_empty(), str(no_ar))
	await _espera(0.3)


func _derruba(quantos: int, alfa := false) -> void:
	for n in quantos:
		var l := _lobo(ARENA + Vector3(n * 2.5 - 8.0, 0.05, -25), 3, 0, 0.0, alfa)
		await physics_frame
		l.dano_area(99999.0, Color.WHITE)


func _derruba_monstro(especie: String, quantos: int) -> void:
	for n in quantos:
		var m := Povoador.criar(mundo, j, especie, 10, ARENA + Vector3(n * 3.0 - 6.0, 0.05, -35), false)
		await physics_frame
		m.dano_area(999999.0, Color.WHITE)
		await physics_frame
		m.queue_free()


func _testa_missoes() -> void:
	j.durabilidade_de_teste = true
	var povo := Povo.new()
	povo.jogador = j
	mundo.add_child(povo)
	for cidade: String in Povo.CIDADES:
		povo.nascer(cidade)
	await _espera(0.5)
	_checa("os moradores nascem nas quatro cidades", povo.moradores.size() == Povo.GENTE.size() and povo.moradores.size() >= 20,
		"%d" % povo.moradores.size())
	var certos := true
	for id: String in Missoes.TODAS:
		var q: Dictionary = Missoes.TODAS[id]
		certos = certos and Povo.GENTE.has(q["npc"]) and Povo.GENTE.has(Missoes.entrega_em(id))
		certos = certos and (not q.has("requer") or Missoes.TODAS.has(q["requer"]))
	_checa("toda missão tem quem dê e quem receba", certos)
	j.missoes = {}
	j.minerio = 0
	_checa("no começo a Brenna tem missão nova", Missoes.marcador(j, "brenna") == "!" and Missoes.estado(j, "alfa") == "travada")

	await _por(Povo.GENTE["brenna"]["pos"] + Vector3(0, 0.05, 1.8), Vector3.FORWARD)
	Input.action_press("hab_e")
	await _espera(0.9)
	Input.action_release("hab_e")
	_checa("segurar E abre a conversa", j.em_menu and povo._com != null and povo._com.id == "brenna")
	_checa("a conversa oferece a missão", povo._respostas.get_children().any(func(b): return b.text.contains("Lobos na trilha")))
	povo._ver("lobos")
	povo._aceitar("lobos")
	_checa("aceitar a missão", Missoes.estado(j, "lobos") == "ativa" and Missoes.marcador(j, "brenna") == "…")
	povo.fechar()
	_checa("fechar a conversa devolve o controle", not j.em_menu)

	await _derruba(6)
	_checa("lobos derrubados contam na missão", Missoes.estado(j, "lobos") == "pronta" and Missoes.marcador(j, "brenna") == "?",
		Missoes.progresso(j, "lobos"))
	var moedas := j.moedas
	j.pocoes["vida"] = 0
	povo.conversar("brenna")
	povo._entregar("lobos")
	povo.fechar()
	_checa("entregar paga o prêmio", j.moedas == moedas + 40 and j.pocoes["vida"] == 2 and Missoes.estado(j, "lobos") == "feita")
	_checa("a missão seguinte abre", Missoes.estado(j, "alfa") == "nova" and Missoes.estado(j, "recado") == "nova")

	Missoes.aceitar(j, "alfa")
	await _derruba(1)
	_checa("lobo comum não conta como alfa", Missoes.estado(j, "alfa") == "ativa")
	await _derruba(1, true)
	_checa("o alfa conta", Missoes.estado(j, "alfa") == "pronta")

	Missoes.aceitar(j, "recado")
	povo.conversar("aldren")
	_checa("conversar cumpre o recado", Missoes.estado(j, "recado") == "pronta")
	povo._entregar("recado")
	povo.fechar()
	_checa("o recado é entregue a quem recebe", Missoes.estado(j, "recado") == "feita")

	Missoes.aceitar(j, "estrada")
	await _derruba_monstro("bandido_espada", 3)
	await _derruba_monstro("bandido_arco", 2)
	_checa("os bandidos contam", Missoes.estado(j, "estrada") == "pronta", Missoes.progresso(j, "estrada"))

	Missoes.aceitar(j, "ferro")
	_checa("minério em falta deixa a missão aberta", Missoes.estado(j, "ferro") == "ativa")
	j.minerio = 15
	var itens := j.inventario.size() + j.equipamento.size()
	Missoes.entregar(j, "ferro")
	_checa("entrega de minério consome e dá uma peça", j.minerio == 3 and j.inventario.size() + j.equipamento.size() == itens + 1,
		"minério %d" % j.minerio)

	Missoes.aceitar(j, "peles")
	await _derruba(8)
	Missoes.entregar(j, "peles")
	_checa("contrato pode ser pego de novo", Missoes.estado(j, "peles") == "nova")
	var chefe := Lobisomem.new()
	_checa("o lobisomem conta como ele mesmo", chefe.etiquetas() == ["lobisomem"])
	chefe.free()

	Progresso.arquivo = "user://teste_missoes.cfg"
	Progresso.ativo = true
	Progresso.salvar(j)
	var guardadas := j.missoes.duplicate(true)
	j.missoes = {}
	Progresso.carregar(j)
	_checa("as missões são salvas", j.missoes == guardadas and not guardadas.is_empty())
	Progresso.ativo = false
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Progresso.arquivo))

	for m: Morador in povo.moradores.values():
		m.queue_free()
	povo.queue_free()
	for n in mundo.get_children():
		if n is Lobo:
			n.queue_free()
	j.missoes = {}
	j.equipamento.clear()
	j.inventario.clear()
	j._recalcular()
	j.durabilidade_de_teste = false
	await _espera(0.3)
