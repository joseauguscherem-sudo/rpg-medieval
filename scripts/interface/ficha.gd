class_name Ficha
extends Control
## Menu do Tab: Personagem (boneco e equipamento), Evolução (atributos) e Armas.
## Não pausa o jogo, porque vai ser co-op.

var jogador: Jogador

var _fundo: PanelContainer
var _titulo: Label
var _aviso: Label
var _boneco: Boneco3D
var _linhas := {}
var _armas: VBoxContainer
var _lista_de_missoes: VBoxContainer
var _vestidos: VBoxContainer
var _mochila: VBoxContainer
var _visto := ""                 # pra só redesenhar a lista quando mudar
var _abas: TabContainer
var _maestria: AbaMaestria


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 10                       # por cima da roda e dos textos
	_aviso = Label.new()
	_aviso.add_theme_color_override("font_color", Color(1.0, 0.86, 0.4))
	_aviso.add_theme_color_override("font_outline_color", Color.BLACK)
	_aviso.add_theme_constant_override("outline_size", 5)
	_aviso.position = Vector2(22, 134)
	add_child(_aviso)

	var centro := CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(centro)
	_fundo = PanelContainer.new()
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0.07, 0.1, 0.08, 0.95)
	estilo.border_color = Color(0.85, 0.72, 0.38)
	estilo.set_border_width_all(2)
	estilo.set_corner_radius_all(10)
	estilo.set_content_margin_all(14)
	_fundo.add_theme_stylebox_override("panel", estilo)
	_fundo.visible = false
	centro.add_child(_fundo)

	var abas := TabContainer.new()
	abas.custom_minimum_size = Vector2(880, 480)
	abas.tab_focus_mode = Control.FOCUS_NONE
	_fundo.add_child(abas)
	_abas = abas
	_montar_personagem(abas)
	_montar_evolucao(abas)
	_armas = VBoxContainer.new()
	_armas.name = "Habilidades"
	_armas.add_theme_constant_override("separation", 8)
	abas.add_child(_armas)
	_maestria = AbaMaestria.new()
	_maestria.jogador = jogador
	_maestria.mudou.connect(_redesenhar)
	abas.add_child(_maestria)
	var rolagem := ScrollContainer.new()
	rolagem.name = "Missões"
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	abas.add_child(rolagem)
	_lista_de_missoes = VBoxContainer.new()
	_lista_de_missoes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lista_de_missoes.add_theme_constant_override("separation", 10)
	rolagem.add_child(_lista_de_missoes)


func _montar_personagem(abas: TabContainer) -> void:
	var pagina := HBoxContainer.new()
	pagina.name = "Personagem"
	pagina.add_theme_constant_override("separation", 20)
	abas.add_child(pagina)

	var quadro := SubViewportContainer.new()
	quadro.stretch = true
	quadro.custom_minimum_size = Vector2(300, 340)
	pagina.add_child(quadro)
	var tela := SubViewport.new()
	tela.own_world_3d = true
	tela.transparent_bg = true
	tela.msaa_3d = Viewport.MSAA_2X
	quadro.add_child(tela)
	for giro in [Vector3(-35, 30, 0), Vector3(-10, -120, 0)]:
		var luz := DirectionalLight3D.new()
		luz.rotation_degrees = giro
		tela.add_child(luz)
	var camera := Camera3D.new()
	camera.position = Vector3(0, 0.98, 2.9)
	camera.fov = 40.0
	tela.add_child(camera)
	_boneco = Boneco3D.new()
	_boneco.rotation.y = PI               # de frente
	tela.add_child(_boneco)

	var lista := VBoxContainer.new()
	lista.add_theme_constant_override("separation", 6)
	lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pagina.add_child(lista)
	_vestidos = VBoxContainer.new()
	_vestidos.add_theme_constant_override("separation", 2)
	lista.add_child(_vestidos)
	var rotulo := Label.new()
	rotulo.text = "Mochila (clique pra vestir)"
	rotulo.modulate = Color(0.85, 0.72, 0.38)
	lista.add_child(rotulo)
	var rolagem := ScrollContainer.new()
	rolagem.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	lista.add_child(rolagem)
	_mochila = VBoxContainer.new()
	_mochila.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rolagem.add_child(_mochila)


func _listar_itens() -> void:
	_boneco.vestir(jogador.equipamento)
	_visto = str(jogador.equipamento) + str(jogador.inventario)
	for caixa in [_vestidos, _mochila]:
		for filho in caixa.get_children():
			caixa.remove_child(filho)
			filho.queue_free()
	for espaco in Itens.ESPACOS:
		var linha := Button.new()
		linha.flat = true
		linha.alignment = HORIZONTAL_ALIGNMENT_LEFT
		linha.focus_mode = Control.FOCUS_NONE
		linha.add_theme_font_size_override("font_size", 14)
		var peca: Dictionary = jogador.equipamento.get(espaco, {})
		if peca.is_empty():
			linha.text = "%s:  vazio" % Itens.NOMES_ESPACO[espaco]
			linha.modulate = Color(0.6, 0.6, 0.6)
		else:
			linha.text = "%s:  %s   %s" % [Itens.NOMES_ESPACO[espaco], peca["nome"], Itens.resumo(peca)]
			linha.add_theme_color_override("font_color", Itens.CORES[peca["raridade"]])
			linha.tooltip_text = Forja.descricao(peca) + "\nClique para tirar e guardar."
			linha.icon = Forja.icone(peca)
			linha.add_theme_constant_override("icon_max_width", 24)
			linha.pressed.connect(jogador.tirar.bind(espaco))
		_vestidos.add_child(linha)
		if not peca.is_empty() and not Dons.descricao(peca).is_empty():
			var dom := Label.new()                          # o dom único e a bênção/maldição, logo abaixo da peça
			dom.text = "      " + Dons.descricao(peca).replace("\n", "\n      ")
			dom.add_theme_font_size_override("font_size", 12)
			dom.add_theme_color_override("font_color", Dons.cor_divina(peca).lerp(Color.WHITE, 0.35) if peca.has("divindade") else Color("#9ed6ff"))
			dom.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			_vestidos.add_child(dom)
	if jogador.inventario.is_empty():
		var nada := Label.new()
		nada.text = "Nada ainda. Os monstros deixam cair peças."
		nada.modulate = Color(0.6, 0.6, 0.6)
		_mochila.add_child(nada)
	for i in jogador.inventario.size():
		var peca: Dictionary = jogador.inventario[i]
		var atual: Dictionary = jogador.equipamento.get(peca["espaco"], {})
		var melhor := atual.is_empty() or Itens.poder(peca) > Itens.poder(atual)
		var botao := Button.new()
		botao.focus_mode = Control.FOCUS_NONE
		botao.alignment = HORIZONTAL_ALIGNMENT_LEFT
		botao.add_theme_font_size_override("font_size", 14)
		botao.add_theme_color_override("font_color", Itens.CORES[peca["raridade"]])
		botao.text = "%s%s · %s   %s" % ["▲ " if melhor else "", Itens.NOMES_ESPACO[peca["espaco"]], peca["nome"], Itens.resumo(peca)]
		botao.clip_text = true
		botao.icon = Forja.icone(peca)
		botao.add_theme_constant_override("icon_max_width", 28)
		var bloqueio := Forja.impedimento(jogador, peca)
		botao.tooltip_text = Forja.descricao(peca) + ("\n" + bloqueio if not bloqueio.is_empty() else "")
		botao.disabled = not bloqueio.is_empty()
		botao.pressed.connect(jogador.vestir.bind(i))
		_mochila.add_child(botao)


func _montar_evolucao(abas: TabContainer) -> void:
	var coluna := VBoxContainer.new()
	coluna.name = "Evolução"
	coluna.add_theme_constant_override("separation", 8)
	abas.add_child(coluna)
	_titulo = Label.new()
	_titulo.add_theme_font_size_override("font_size", 20)
	_titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coluna.add_child(_titulo)

	for chave in Jogador.ATRIBUTOS:
		var linha := HBoxContainer.new()
		linha.add_theme_constant_override("separation", 12)
		coluna.add_child(linha)
		var nome := Label.new()
		nome.text = Jogador.ATRIBUTOS[chave][0]
		nome.custom_minimum_size.x = 120
		linha.add_child(nome)
		var valor := Label.new()
		valor.custom_minimum_size.x = 30
		linha.add_child(valor)
		var efeito := Label.new()
		efeito.text = Jogador.ATRIBUTOS[chave][1]
		efeito.custom_minimum_size.x = 300
		efeito.modulate = Color(0.75, 0.8, 0.72)
		linha.add_child(efeito)
		var mais := Button.new()
		mais.text = "  +  "
		mais.focus_mode = Control.FOCUS_NONE
		mais.pressed.connect(jogador.gastar_ponto.bind(chave))
		linha.add_child(mais)
		_linhas[chave] = [valor, mais]


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ficha"):
		abrir(not _fundo.visible)
		get_viewport().set_input_as_handled()
	elif _fundo.visible and event.is_action_pressed("ui_cancel"):
		abrir(false)
		get_viewport().set_input_as_handled()


func _listar_habilidades() -> void:
	for filho in _armas.get_children():
		_armas.remove_child(filho)
		filho.queue_free()
	var titulo := Label.new()
	titulo.add_theme_font_size_override("font_size", 21)
	_armas.add_child(titulo)
	if jogador.sem_arma:
		titulo.text = "Vai até o armeiro para escolher tua primeira arma."
		return
	var id := jogador.arma
	var nomes := jogador.nomes_habilidades()
	var m: Array = jogador.maestria[id]
	titulo.text = "%s  ·  nível %d   (+%d%% de dano)" % [jogador.nome_da_arma(), m[0], roundi((m[0] - 1) * Jogador.DANO_POR_NIVEL_DE_ARMA * 100.0)]
	var dica := Label.new()
	dica.text = "A arma sobe derrotando inimigos: cada nível dá 1 ponto na aba Maestria. Nos níveis 10 e 20 os golpes ficam maiores."
	dica.modulate = Color(0.75, 0.8, 0.72)
	_armas.add_child(dica)
	for n in 5:
		var linha := HBoxContainer.new()
		linha.add_theme_constant_override("separation", 11)
		_armas.add_child(linha)
		if not jogador.arco_classico():
			var arte := TextureRect.new()
			arte.texture = jogador.icone_habilidade(n)
			arte.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			arte.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			arte.custom_minimum_size = Vector2(49, 49)
			linha.add_child(arte)
		var rotulo := Label.new()
		var trava := ""
		if n < 4:
			var tecla: String = Jogador.LIBERA.keys()[n]
			if not jogador.liberada(tecla):
				trava = "   (travado: aba Maestria)"
				linha.modulate = Color(0.55, 0.55, 0.55)
		rotulo.text = "%s  ·  %s%s\n%s" % [["Q", "E", "F", "R", "Shift"][n], nomes[n], trava, jogador.descricoes_habilidades()[n]]
		linha.add_child(rotulo)


## Depois de gastar ponto ou trocar de arma na Maestria, o resto da ficha acompanha.
func _redesenhar() -> void:
	_listar_habilidades()
	_listar_itens()
	_boneco.equipar("" if jogador.sem_arma else jogador.arma, jogador.modelo_da_arma())


func _listar_missoes() -> void:
	for filho in _lista_de_missoes.get_children():
		_lista_de_missoes.remove_child(filho)
		filho.queue_free()
	var ativas := Missoes.ativas(jogador)
	var feitas := 0
	for id: String in jogador.missoes:
		feitas += jogador.missoes[id].get("vezes", 0)
	_paragrafo("Em andamento: %d   ·   entregues: %d" % [ativas.size(), feitas], 18, Color(0.85, 0.72, 0.38))
	if ativas.is_empty():
		_paragrafo("Nenhuma missão aberta. Procura quem tem \"!\" em cima da cabeça (e no mapa, tecla M).", 15, Estilo.TEXTO)
	for id: String in ativas:
		var q: Dictionary = Missoes.TODAS[id]
		var dono := Missoes.entrega_em(id)
		var onde: String = {"oakhaven": "Oakhaven", "ironford": "Ironford", "mistwatch": "Mistwatch",
			"anoes": "Montanhas dos Anões"}[Povo.GENTE[dono]["cidade"]]
		var pronta := Missoes.estado(jogador, id) == "pronta"
		var resumo := "pronta pra entregar" if pronta else "%s %s" % [q["que"], Missoes.progresso(jogador, id)]
		_paragrafo("%s  —  %s" % [q["nome"], resumo], 16, Color("#ffd86a") if pronta else Estilo.TEXTO)
		_paragrafo("%s\nEntregar pra %s, em %s.  Prêmio: %s." % [q["texto"], Povo.nome_de(dono), onde, Missoes.texto_do_premio(id)], 13, Estilo.FRACO)


func _paragrafo(texto: String, tamanho: int, cor: Color) -> void:
	var r := Label.new()
	r.text = texto
	r.add_theme_font_size_override("font_size", tamanho)
	r.add_theme_color_override("font_color", cor)
	r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	r.custom_minimum_size.x = 820
	_lista_de_missoes.add_child(r)


func mostrar_missoes() -> void:
	_abas.current_tab = _lista_de_missoes.get_parent().get_index()


func mostrar_maestria() -> void:
	_abas.current_tab = _maestria.get_index()


func abrir(sim: bool) -> void:
	if sim:
		_maestria.escolhida = jogador.arma
		_maestria.redesenhar()
		_redesenhar()
		_listar_missoes()
	_fundo.visible = sim
	jogador.em_menu = sim
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if sim else Input.MOUSE_MODE_CAPTURED


func _process(delta: float) -> void:
	var de_maestria := 0 if jogador.sem_arma else mini(jogador.pontos_de_maestria(), Maestria.PASSOS - jogador.trilha[jogador.arma])
	var avisos := PackedStringArray()
	if jogador.pontos > 0:
		avisos.append("%d de atributo" % jogador.pontos)
	if de_maestria > 0:
		avisos.append("%d de maestria" % de_maestria)
	_aviso.visible = not avisos.is_empty() and not _fundo.visible
	_aviso.text = "Pontos pra gastar (%s): aperte Tab" % " e ".join(avisos)
	if not _fundo.visible:
		return
	_boneco.rotation.y += delta * 0.5
	if _visto != str(jogador.equipamento) + str(jogador.inventario):
		_listar_itens()
	_titulo.text = "Nível %d   ·   pontos livres: %d" % [jogador.nivel, jogador.pontos]
	for chave in _linhas:
		_linhas[chave][0].text = str(jogador.atributos[chave])
		_linhas[chave][1].disabled = jogador.pontos <= 0

