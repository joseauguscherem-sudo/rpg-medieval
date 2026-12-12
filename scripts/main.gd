extends Node3D
## Monta o jogo: cidade, floresta, o Arqueiro, os lobos e a tela de status.
##
## Argumentos de teste (depois de "--"):
##   --captura=arquivo.png   tira uma foto da tela e fecha (assim eu confiro o visual)
##   --mirar / --carregar / --atirar   começa fazendo a ação
##   --angulo=yaw,pitch      yaw em graus, pitch em radianos
##   --pos=x,z               onde o personagem começa
##   --medir                 imprime o desempenho antes de fechar
##   --quadros=n             quantos quadros esperar antes da foto
##   --mapa                  abre o mapa grande
##   --arma=id [--caminho=id] [--maestria=nivel,passos]   começa com essa arma
##   --ficha[=maestria|missoes|inventario|arvore]   abre o menu do Tab (na aba pedida)
##   --usar=hab_q            aperta a ação uns quadros antes da foto (--antes=quadros)
##   --monstro=id,nivel,metros   põe um inimigo parado na frente (vários separados por ";")
##   --dash                  dá um dash logo antes da foto
##   --multi                 solta o disparo múltiplo
##   --lobo=nivel,metros     põe um lobo na frente, já atacando (pra ver os golpes)
##   --chefe=metros          põe o lobisomem na frente (pra ver a luta)
##   --povo=cidade           os moradores da cidade já nascidos (oakhaven, ironford, mistwatch, anoes)
##   --falar=pessoa          abre a conversa com o morador
##   --missoes=a,b           começa com essas missões aceitas
##   --camera=x,y,z,ax,ay,az  câmera livre em (x,y,z) olhando pra (ax,ay,az), sem a interface
##   --semnevoa              desliga a névoa (foto do mundo inteiro de cima)
##   --morrer=quadros        o personagem morre esse tanto de quadros antes da foto
##   --acessorios            já veste anel, brincos, acessório e capa (foto dos dons)
##   --montado=cavalo        já nasce montado (cavalo ou zebra)
##   --terreno=campos        já é dono desse terreno (campos, vale ou brejo)
##   --mochila=14            enche a mochila com 14 peças sorteadas; --detalhe=capa|hab3|passiva|mochila0 mostra o tooltip disso (junto de --ficha)
##   --hora=14               hora do dia da foto (0 a 24; padrão 10). Nas fotos o relógio fica parado
##   --viajar=nome [--antes=quadros]   um efeito de magia cruzando a tela, da esquerda pra direita
##   --arena[=id,nivel,quantos] [--painel]   abre a Arena DEV (cena isolada pra testar arma, habilidade e inimigo; F2 abre o painel; não grava save)
##   --circulo=raio,aviso[,cor] [--antes=quadros]   solta um círculo rúnico de aviso na frente (a foto sai no meio do aviso)
##   --vfx=a,b,c [--vfx-em=x,y,z] [--vfx-rumo=x,y,z] [--antes=quadros]   toca esses efeitos (nomes de Vfx.CENAS) em fila, 2,2 m um do outro

const ARQUEIRO := preload("res://data/classes/arqueiro.tres")
var jogador: Jogador

var _args := {}
var _frames := 0
var _abertura_ms := 0                 # quanto o jogo levou pra montar o mundo (a partir do início do programa)


func _ready() -> void:
	Entradas.configurar()
	_ler_argumentos()
	if _args.has("captura") or _args.has("hora"):
		Ciclo.parado = true
		Ciclo.hora = float(_args.get("hora", "10")) if _args.get("hora", "") != "" else 10.0
	if (_args.has("arena") or ArenaDev.pedida) and ArenaDev.disponivel():          # F12 ou ARENA.bat: cena isolada de testes (só em build de desenvolvimento)
		var arena := ArenaDev.montar(self, ARQUEIRO)
		jogador = arena.jogador
		if ArmasIniciais.IDS.has(_args.get("arma", "")):
			jogador.equipar(_args["arma"])
		if _args.get("arena", "") != "":                         # --arena=lobisomem,25,2  (id, nível, quantos)
			var p: PackedStringArray = _args["arena"].split(",")
			arena.invocar(p[0], int(p[1]) if p.size() > 1 else 10, int(p[2]) if p.size() > 2 else 1)
		if _args.has("painel"):
			arena.alternar_painel()
		return
	var cidade := Cidade.new()
	add_child(cidade)

	jogador = Jogador.new()
	jogador.classe = ARQUEIRO
	jogador.position = Vector3(0, 0.05, 5)
	if _args.has("pos"):
		var p: PackedStringArray = _args["pos"].split(",")
		jogador.position = Vector3(float(p[0]), float(p[2]) if p.size() > 2 else Relevo.altura(float(p[0]), float(p[1])) + 0.1, float(p[1]))
	jogador.forcar_mirar = _args.has("mirar")
	jogador.forcar_carregar = _args.has("carregar")
	jogador.forcar_atirar = _args.has("atirar")
	jogador.forcar_prender = _args.has("multi")
	if _args.has("angulo"):
		var a: PackedStringArray = _args["angulo"].split(",")
		jogador.definir_angulo(float(a[0]), float(a[1]))
	if _args.has("terreno"):
		jogador.terrenos[_args["terreno"]] = true
		jogador.casa_ativa = _args["terreno"]
	add_child(jogador)
	jogador.ponto_inicial = Vector3(0, 0.05, 5)

	Atmosfera.sem_neblina = _args.has("semnevoa")
	MundoAberto.montar(self, jogador, not _args.has("sem-bandos"))
	var floresta := Floresta.new()
	add_child(floresta)
	Ninhos.povoar(self, jogador, floresta)
	# ferreiro e alquimista: na vila e nas cidades
	for n: Array in [["ferreiro", Vector3(-5.6, 0, -25.5), -PI / 2.0, true], ["alquimista", Vector3(6.6, 0, -22.5), PI / 2.0, true],
			["ferreiro", Vector3(-227, 0, 35.4), 0.0, false], ["alquimista", Vector3(231, 0.14, 108), PI / 2.0, true]]:
		var comerciante := Comerciante.new()
		comerciante.tipo = n[0]
		comerciante.local = n[1]
		comerciante.giro = n[2]
		comerciante.com_banca = n[3]
		comerciante.jogador = jogador
		add_child(comerciante)
	var povo := Povo.new()
	povo.jogador = jogador
	add_child(povo)
	var clima := Atmosfera.new()
	clima.jogador = jogador
	clima.ambiente = cidade.ambiente
	clima.sol = cidade.sol
	add_child(clima)
	Progresso.ativo = get_tree().current_scene == self and OS.get_cmdline_user_args().is_empty()
	Progresso.carregar(jogador)
	if _args.has("lobo"):
		var p: PackedStringArray = _args["lobo"].split(",")
		var frente := Vector3.FORWARD.rotated(Vector3.UP, jogador._yaw)
		var lobo := Lobo.new()
		lobo.jogador = jogador
		lobo.nivel = int(p[0])
		lobo.position = jogador.position + frente * float(p[1])
		lobo.percepcao = 30.0
		lobo._recarga_garra = 0.0
		add_child(lobo)
		if _args.has("raro"):              # --raro=Geada|Peçonha|Trovão
			lobo.tornar_raro(("do " if _args["raro"] == "Trovão" else "da ") + _args["raro"])
			lobo._recarga_especial = 0.0
			lobo._folga = 99.0

	if _args.has("monstro"):
		var lista: PackedStringArray = _args["monstro"].split(";")
		var frente := Vector3.FORWARD.rotated(Vector3.UP, jogador._yaw)
		var lado := frente.cross(Vector3.UP)
		for i in lista.size():
			var p := lista[i].split(",")
			var onde := jogador.position + frente * float(p[2]) + lado * (i - (lista.size() - 1) / 2.0) * 3.2
			var m := Povoador.criar(self, jogador, p[0], int(p[1]), onde, false)
			m.percepcao = 0.0
			m._rumo = jogador._yaw + PI
			m._carcaca.rotation.y = m._rumo

	if _args.has("chefe"):
		var frente := Vector3.FORWARD.rotated(Vector3.UP, jogador._yaw)
		var chefe := Lobisomem.new()
		chefe.jogador = jogador
		chefe.position = jogador.position + frente * float(_args["chefe"])
		chefe.percepcao = 30.0
		add_child(chefe)

	var hud := Hud.new()
	hud.jogador = jogador
	hud.floresta = floresta
	add_child(hud)
	if _args.has("mapa"):
		hud._mapa_grande.visible = true

	if OS.get_cmdline_user_args().is_empty() or _args.has("armeiro") or _args.has("forja"):
		var armeiro := Armeiro.new()
		armeiro.jogador = jogador
		jogador.armeiro = armeiro
		add_child(armeiro)
		if not jogador.arma_escolhida:
			jogador.sem_arma = true
			jogador.boneco.equipar("")
		if _args.has("armeiro"):
			armeiro.abrir.call_deferred()
	elif ArmasIniciais.IDS.has(_args.get("arma", "")):
		var id: String = _args["arma"]
		if _args.has("maestria"):
			var p: PackedStringArray = _args["maestria"].split(",")
			jogador.maestria[id] = [int(p[0]), 0]
			jogador.trilha[id] = int(p[1])
		jogador.equipar(id)
		if _args.has("caminho"):
			jogador.escolher_caminho(id, _args["caminho"])

	if _args.has("forja"):
		_preparar_forja()

	for id: String in _args.get("missoes", "").split(",", false):
		jogador.missoes[id] = {"estado": "ativa", "conta": 2, "vezes": 0}
	if _args.has("camera"):
		var v: PackedStringArray = _args["camera"].split(",")
		var livre := Camera3D.new()
		livre.far = 2600.0
		livre.fov = 62.0
		add_child(livre)
		livre.look_at_from_position(Vector3(float(v[0]), float(v[1]), float(v[2])), Vector3(float(v[3]), float(v[4]), float(v[5])))
		livre.make_current.call_deferred()
		hud.visible = false
	if _args.has("povo"):
		povo.nascer(_args["povo"])
	if _args.has("falar"):
		povo.conversar.call_deferred(_args["falar"])

	if not _args.has("captura") and not _args.has("armeiro"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_abertura_ms = Time.get_ticks_msec()


func _preparar_forja() -> void:
	jogador.nivel = Forja.NIVEL_DE_TESTE
	jogador.maestria["espada"] = [Forja.MAESTRIA_DE_TESTE, 0]
	jogador.trilha["espada"] = Maestria.PASSOS
	jogador.equipar("espada")
	# Começa equipado para testar os gatilhos e tem as peças comuns na mochila.
	for id in Forja.PROTOTIPOS + ["colete-guarda", "capa-batedor", "anel-de-cobre", "argolas-de-cobre"]:
		jogador.pegar_item(Forja.item(id))


func _ler_argumentos() -> void:
	for a in OS.get_cmdline_user_args():
		var partes := a.trim_prefix("--").split("=", true, 1)
		_args[partes[0]] = partes[1] if partes.size() > 1 else ""


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and not jogador.em_menu:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventKey and event.pressed and event.keycode == KEY_F12 and ArenaDev.disponivel() and not _args.has("captura"):
		ArenaDev.alternar(jogador)                       # F12: vai pra arena de testes e, de lá, volta pro jogo
		get_tree().reload_current_scene()
	elif event is InputEventKey and event.pressed and event.keycode == KEY_F11:
		var w := get_window()
		w.mode = Window.MODE_WINDOWED if w.mode == Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN


func _process(_delta: float) -> void:
	if not _args.has("captura"):
		return
	_frames += 1
	if _args.has("ficha") and _frames == 5:
		jogador.pontos = 6
		for no in find_children("*", "", true, false):
			if no is Ficha:
				no.abrir(true)
				if _args["ficha"] == "maestria" or _args["ficha"] == "arvore":
					no.mostrar_maestria()
				elif _args["ficha"] == "missoes":
					no.mostrar_missoes()
				elif _args["ficha"] == "inventario":
					no.mostrar_inventario()
				elif _args["ficha"] == "talentos":
					no.mostrar_talentos()
	if _args.has("usar") and _frames == int(_args.get("quadros", "90")) - int(_args.get("antes", "30")):
		jogador.foco = 1.0
		Input.action_press(_args["usar"])
	if _args.has("vfx") and _frames == int(_args.get("quadros", "90")) - int(_args.get("antes", "30")):
		var base := Vector3(0, 0.3, -2)
		if _args.has("vfx-em"):
			var v: PackedStringArray = _args["vfx-em"].split(",")
			base = Vector3(float(v[0]), float(v[1]), float(v[2]))
		var nomes: PackedStringArray = _args["vfx"].split(",")
		for i in nomes.size():
			var partes := nomes[i].split("@")            # "sombra_area@ff8800" pinta o efeito dessa cor
			var cor := Color(partes[1]) if partes.size() > 1 else Color(0, 0, 0, 0)
			var rumo := Vector3.ZERO
			if _args.has("vfx-rumo"):
				var r: PackedStringArray = _args["vfx-rumo"].split(",")
				rumo = Vector3(float(r[0]), float(r[1]), float(r[2]))
			Vfx.tocar(self, partes[0], base + Vector3((i - (nomes.size() - 1) / 2.0) * 2.2, 0, 0), cor, 1.0, 4.0, rumo)
	if _args.has("circulo") and _frames == int(_args.get("quadros", "90")) - int(_args.get("antes", "30")):
		var cp: PackedStringArray = _args["circulo"].split(",")       # --circulo=raio,aviso[,cor]
		var cor_c := Color(cp[2]) if cp.size() > 2 else Color("#ff6a3a")
		var frente_c := Vector3.FORWARD.rotated(Vector3.UP, jogador._yaw)
		var onde_c := jogador.global_position + frente_c * float(cp[0]) * 0.9
		CirculoRunico.avisar(self, Vector3(onde_c.x, Relevo.altura(onde_c.x, onde_c.z), onde_c.z), float(cp[0]), float(cp[1]), cor_c)
	if _args.has("viajar") and _frames == int(_args.get("quadros", "90")) - int(_args.get("antes", "30")):
		Vfx.viajar(self, _args["viajar"], Vector3(-4, 1.3, -2), Vector3(4, 1.3, -2), 1.4)
	if _args.has("montado") and _frames == 3:
		jogador.montarias[_args["montado"]] = true
		jogador.montaria_ativa = _args["montado"]
		jogador.montar_em(_args["montado"])
	if _args.has("mochila") and _frames == 2:
		for n in int(_args["mochila"]):
			jogador.inventario.append(Itens.sortear(14, 6, 1 + n % 5))
	if _args.has("arvore") and _frames == 3:                      # --arvore=nivel_da_arma: aprende uns nós de cada ramo (pras fotos)
		jogador.maestria[jogador.arma] = [int(_args["arvore"]), 0]
		var tudo := Arvore.nos(jogador.arma)
		for k in 4:
			for ri in 3:
				Arvore.comprar(jogador, jogador.arma, "r%dn%d" % [ri, k])
	if _args.has("detalhe") and _args.has("ficha") and _frames == 9:
		for no in find_children("*", "", true, false):
			if no is Ficha:
				no.mostrar_tooltip_de_teste(_args["detalhe"])        # capa, hab3, passiva, mochila0...
	if _args.has("acessorios") and _frames == 2:
		for espaco: String in Dons.ESPACOS:
			jogador.equipamento[espaco] = Itens.criar(espaco, 3, 10)
	if _args.has("morrer") and _frames == int(_args.get("quadros", "90")) - int(_args["morrer"]):
		jogador.vida = 0.0
		jogador._cair()
	if _args.has("dash") and _frames == int(_args.get("quadros", "90")) - 11:
		Input.action_press("dash")
	if _frames == int(_args.get("quadros", "90")):
		await RenderingServer.frame_post_draw
		if _args.has("medir"):
			print("DESEMPENHO fps=%d desenhos=%d objetos=%d triangulos=%d" % [
				Engine.get_frames_per_second(),
				Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
				Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME),
				Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)])
			print("RECURSOS abertura=%d ms  nos=%d  memoria=%.0f MB  video=%.0f MB  textura=%.0f MB  script=%.1f ms  fisica=%.1f ms" % [
				_abertura_ms, Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
				Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0,
				Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0,
				Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0,
				Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
				Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0])
		get_viewport().get_texture().get_image().save_png(_args["captura"])
		get_tree().quit()

