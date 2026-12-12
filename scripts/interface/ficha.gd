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
var _col_esq: VBoxContainer          # espaços do lado esquerdo do boneco
var _col_dir: VBoxContainer
var _mochila: GridContainer
var _detalhe: RichTextLabel          # o que mostra a peça sobre a qual o mouse está
var _detalhes: Array[RichTextLabel] = []   # o painel da aba Personagem e o da aba Inventário mostram o mesmo texto
var _stats: RichTextLabel            # atributos do personagem (aba Personagem)
var _rotulo_mochila: Label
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
	_fundo.theme = TemaRpg.criar()                     # ardósia, aço e marfim (direção do José)
	_fundo.add_theme_stylebox_override("panel", TemaRpg.moldura_principal())
	_fundo.visible = false
	centro.add_child(_fundo)

	var abas := TabContainer.new()
	abas.custom_minimum_size = Vector2(1120, 620)
	abas.tab_focus_mode = Control.FOCUS_NONE
	abas.tab_alignment = TabBar.ALIGNMENT_CENTER
	_fundo.add_child(abas)
	_abas = abas
	_montar_personagem(abas)
	_montar_inventario(abas)
	_montar_evolucao(abas)
	_armas = VBoxContainer.new()
	_armas.name = "Habilidades"
	_armas.add_theme_constant_override("separation", 8)
	abas.add_child(_armas)
	_maestria = AbaMaestria.new()
	_maestria.jogador = jogador
	_maestria.mudou.connect(_redesenhar)
	abas.add_child(_maestria)
	abas.move_child(_maestria, 2)                      # Personagem, Inventário, Maestria, Talentos, Habilidades, Missões
	var rolagem := ScrollContainer.new()
	rolagem.name = "Missões"
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	abas.add_child(rolagem)
	_lista_de_missoes = VBoxContainer.new()
	_lista_de_missoes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lista_de_missoes.add_theme_constant_override("separation", 10)
	rolagem.add_child(_lista_de_missoes)


const LADO_SLOT := 62.0
const LADO_MOCHILA := 52.0
const COLUNA_ESQ := ["capacete", "colete", "luvas", "botas", "escudo"]
const COLUNA_DIR := ["capa", "anel", "brinco", "acessorio"]
const DICA := "Passa o mouse numa peça pra ver os detalhes.\nClique numa peça vestida pra guardar, ou numa da mochila pra vestir.\n\n[color=#9ed6ff]◆[/color] tem dom único    [color=#ffd86a]✦[/color] classe divina ou amaldiçoada    [color=#7fe08a]▲[/color] melhor que a vestida"


func _montar_personagem(abas: TabContainer) -> void:
	var pagina := VBoxContainer.new()
	pagina.name = "Personagem"
	pagina.add_theme_constant_override("separation", 6)
	abas.add_child(pagina)
	var topo := HBoxContainer.new()
	topo.add_theme_constant_override("separation", 10)
	pagina.add_child(topo)

	_col_esq = VBoxContainer.new()
	_col_esq.add_theme_constant_override("separation", 6)
	topo.add_child(_col_esq)

	var quadro := SubViewportContainer.new()
	quadro.stretch = true
	quadro.custom_minimum_size = Vector2(300, 470)
	topo.add_child(quadro)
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

	_col_dir = VBoxContainer.new()
	_col_dir.add_theme_constant_override("separation", 6)
	topo.add_child(_col_dir)

	var direita := VBoxContainer.new()                  # atributos em cima, detalhe da peça embaixo
	direita.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	direita.add_theme_constant_override("separation", 8)
	topo.add_child(direita)
	var painel_stats := PanelContainer.new()
	painel_stats.custom_minimum_size = Vector2(0, 285)
	direita.add_child(painel_stats)
	_stats = RichTextLabel.new()
	_stats.bbcode_enabled = true
	_stats.scroll_active = false
	_stats.add_theme_font_size_override("normal_font_size", 15)
	painel_stats.add_child(_stats)
	var painel := PanelContainer.new()
	painel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	direita.add_child(painel)
	_detalhe = _texto_de_detalhe()
	painel.add_child(_detalhe)


func _texto_de_detalhe() -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.scroll_active = true
	r.add_theme_font_size_override("normal_font_size", 14)
	r.add_theme_font_size_override("bold_font_size", 16)
	_detalhes.append(r)
	return r


## Aba Inventário: a mochila numa grade e, ao lado, o detalhe da peça sobre a qual o mouse está.
func _montar_inventario(abas: TabContainer) -> void:
	var pagina := HBoxContainer.new()
	pagina.name = "Inventário"
	pagina.add_theme_constant_override("separation", 14)
	abas.add_child(pagina)
	var esquerda := VBoxContainer.new()
	esquerda.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pagina.add_child(esquerda)
	_rotulo_mochila = TemaRpg.titulo("Mochila", 22)
	esquerda.add_child(_rotulo_mochila)
	var rolagem := ScrollContainer.new()
	rolagem.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	esquerda.add_child(rolagem)
	_mochila = GridContainer.new()
	_mochila.columns = 9
	_mochila.add_theme_constant_override("h_separation", 6)
	_mochila.add_theme_constant_override("v_separation", 6)
	rolagem.add_child(_mochila)
	var painel := PanelContainer.new()
	painel.custom_minimum_size = Vector2(430, 0)
	pagina.add_child(painel)
	painel.add_child(_texto_de_detalhe())


## Um quadrado de equipamento: ícone pintado pela raridade, moldura da cor da raridade, marcas de dom e de classe.
func _slot(peca: Dictionary, espaco: String, lado: float, melhor := false, bloqueada := false) -> Button:
	var botao := Button.new()
	botao.focus_mode = Control.FOCUS_NONE
	botao.custom_minimum_size = Vector2(lado, lado)
	botao.expand_icon = true
	botao.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	botao.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
	botao.add_theme_constant_override("icon_max_width", int(lado - 12.0))
	var vazio := peca.is_empty()
	var cor := Color(0.32, 0.34, 0.32, 0.8) if vazio else (Itens.CORES[peca["raridade"]] as Color)
	var tinta := Color(0.42, 0.44, 0.42, 0.5) if vazio else cor.lerp(Color.WHITE, 0.12)
	if not vazio and Forja.icone(peca) != null:
		tinta = Color.WHITE                    # peça da Forja já vem colorida
	botao.icon = Itens.icone_do_espaco(espaco) if vazio else Itens.icone(peca)
	for nome in ["icon_normal_color", "icon_hover_color", "icon_pressed_color", "icon_hover_pressed_color", "icon_focus_color", "icon_disabled_color"]:
		botao.add_theme_color_override(nome, tinta if not bloqueada else tinta.darkened(0.55))
	for nome in ["normal", "hover", "pressed", "focus", "disabled"]:
		var estilo := StyleBoxFlat.new()
		estilo.bg_color = Color(0.07, 0.09, 0.08, 0.95) if nome != "hover" else Color(0.14, 0.17, 0.14, 0.98)
		estilo.border_color = cor if nome != "hover" else cor.lerp(Color.WHITE, 0.45)
		estilo.set_border_width_all(2 if vazio else 3)
		estilo.set_corner_radius_all(6)
		botao.add_theme_stylebox_override(nome, estilo)
	if not vazio:
		if not Dons.da_peca(peca).is_empty():
			_marca(botao, "◆", Color("#9ed6ff"), Control.PRESET_TOP_RIGHT)
		if peca.has("divindade"):
			_marca(botao, "✦", Dons.cor_divina(peca).lerp(Color("#ffd86a"), 0.4), Control.PRESET_TOP_LEFT)
		if melhor:
			_marca(botao, "▲", Color("#7fe08a"), Control.PRESET_BOTTOM_RIGHT)
	return botao


func _marca(botao: Button, texto: String, cor: Color, canto: int) -> void:
	var marca := Label.new()
	marca.text = texto
	marca.mouse_filter = Control.MOUSE_FILTER_IGNORE
	marca.add_theme_font_size_override("font_size", 13)
	marca.add_theme_color_override("font_color", cor)
	marca.add_theme_color_override("font_outline_color", Color.BLACK)
	marca.add_theme_constant_override("outline_size", 4)
	botao.add_child(marca)
	marca.set_anchors_and_offsets_preset(canto, Control.PRESET_MODE_MINSIZE, 4)


func _listar_itens() -> void:
	_boneco.vestir(jogador.equipamento)
	_visto = str(jogador.equipamento) + str(jogador.inventario)
	for caixa in [_col_esq, _col_dir, _mochila]:
		for filho in caixa.get_children():
			caixa.remove_child(filho)
			filho.queue_free()
	for par in [[_col_esq, COLUNA_ESQ], [_col_dir, COLUNA_DIR]]:
		for espaco: String in par[1]:
			var peca: Dictionary = jogador.equipamento.get(espaco, {})
			var botao := _slot(peca, espaco, LADO_SLOT)
			botao.mouse_entered.connect(_mostrar_peca.bind(peca, espaco, false))
			botao.mouse_exited.connect(_mostrar_dica)
			if not peca.is_empty():
				botao.pressed.connect(jogador.tirar.bind(espaco))
			par[0].add_child(botao)
	for i in jogador.inventario.size():
		var peca: Dictionary = jogador.inventario[i]
		var atual: Dictionary = jogador.equipamento.get(peca["espaco"], {})
		var melhor := atual.is_empty() or Itens.poder(peca) > Itens.poder(atual)
		var bloqueio := Forja.impedimento(jogador, peca)
		var botao := _slot(peca, peca["espaco"], LADO_MOCHILA, melhor and bloqueio.is_empty(), not bloqueio.is_empty())
		botao.mouse_entered.connect(_mostrar_peca.bind(peca, peca["espaco"], true))
		botao.mouse_exited.connect(_mostrar_dica)
		botao.disabled = not bloqueio.is_empty()
		botao.pressed.connect(jogador.vestir.bind(i))
		_mochila.add_child(botao)
	_rotulo_mochila.text = "Mochila   %d / %d" % [jogador.inventario.size(), jogador.mochila_max()]
	_atualizar_stats()
	if jogador.inventario.is_empty():
		var nada := Label.new()
		nada.text = "Nada ainda. Os monstros e os baús deixam cair peças."
		nada.modulate = Color(0.6, 0.6, 0.6)
		_mochila.add_child(nada)
	_mostrar_dica()


func _mostrar_dica() -> void:
	_escrever(DICA)


func _escrever(texto: String) -> void:
	for r in _detalhes:
		r.text = texto


## Os números do personagem, como na prancha: vida, vigor, dano, defesa, crítico, velocidade, alcance e tamanho.
func _atualizar_stats() -> void:
	var linhas := [
		["Vida máxima", "%d" % roundi(jogador.vida_max)],
		["Vigor máximo", "%d" % roundi(jogador.vigor_max)],
		["Bônus de dano", "+%d%%" % roundi(jogador.bonus("dano") * 100.0)],
		["Defesa", "%d%%" % roundi(minf(0.6, 0.03 * jogador.atributos["durabilidade"] + jogador.bonus("defesa")) * 100.0)],
		["Chance de crítico", "%d%%" % roundi((0.03 * jogador.atributos["sorte"] + jogador.bonus("critico")) * 100.0)],
		["Velocidade", "%+d%%" % roundi(jogador.bonus("velocidade") * 100.0)],
		["Alcance dos ataques", "+%d%%" % roundi((jogador.alcance_mult() - 1.0) * 100.0)],
		["Tamanho dos ataques", "+%d%%" % roundi((jogador.tamanho_mult() - 1.0) * 100.0)],
	]
	var t := "[font_size=20][color=#%s][b]Atributos[/b][/color][/font_size]\n[font_size=13][color=#%s]%s · nível %d[/color][/font_size]\n[table=2]" % [
		TemaRpg.OURO.to_html(false), TemaRpg.MARFIM_FRACO.to_html(false), jogador.nome_da_arma() if not jogador.sem_arma else "Sem arma", jogador.nivel]
	for l: Array in linhas:
		t += "[cell][color=#%s]%s   [/color][/cell][cell][right][color=#%s][b]%s[/b][/color][/right][/cell]" % [TemaRpg.MARFIM_FRACO.to_html(false), l[0], TemaRpg.MARFIM.to_html(false), l[1]]
	_stats.text = t + "[/table]"


## O texto de uma peça no painel da direita (e, se veio da mochila, o que está vestido no lugar).
func _mostrar_peca(peca: Dictionary, espaco: String, da_mochila: bool) -> void:
	if peca.is_empty():
		_escrever("[color=#8a8f8a][b]%s[/b][/color]\nEspaço vazio." % Itens.NOMES_ESPACO[espaco])
		return
	var cor := (Itens.CORES[peca["raridade"]] as Color).to_html(false)
	var t := "[font_size=21][color=#%s][b]%s[/b][/color][/font_size]\n" % [cor, peca["nome"]]
	t += "[color=#%s]%s[/color]  ·  %s  ·  nível %d\n\n" % [cor, Itens.RARIDADES[peca["raridade"]], Itens.NOMES_ESPACO[espaco], peca["nivel"]]
	for linha in Itens.linhas(peca):
		t += "[color=#e9e4cf]•  %s[/color]\n" % linha
	var dom := Dons.da_peca(peca)
	if not dom.is_empty():
		t += "\n[color=#9ed6ff][b]◆ Dom: %s[/b][/color]\n[color=#bfe3f7]%s[/color]\n" % [Dons.TODOS[dom]["nome"], Dons.texto_do_dom(peca)]
	if peca.has("divindade"):
		var maldita: bool = peca.get("amaldicoado", false)
		var cor_divina := Dons.cor_divina(peca).lerp(Color.WHITE, 0.3).to_html(false)
		t += "\n[color=#%s][b]✦ %s[/b][/color]\n[color=#%s]%s[/color]\n" % [cor_divina, Dons.rotulo_divino(peca), cor_divina,
			"Alcance e tamanho dos ataques maiores, mas cobra um preço." if maldita else "Alcance e tamanho dos ataques maiores."]
	var bloqueio := Forja.impedimento(jogador, peca)
	if not bloqueio.is_empty():
		t += "\n[color=#e59a7a]%s[/color]\n" % bloqueio
	if da_mochila:
		var atual: Dictionary = jogador.equipamento.get(espaco, {})
		if atual.is_empty():
			t += "\n[color=#7fe08a]Nada vestido nesse espaço.[/color]"
		else:
			var diferenca := Itens.poder(peca) - Itens.poder(atual)
			t += "\n[color=#8a8f8a]Vestido agora:[/color] [color=#%s]%s[/color]  [color=%s]%s[/color]" % [
				(Itens.CORES[atual["raridade"]] as Color).to_html(false), atual["nome"], "#7fe08a" if diferenca > 0.0 else "#e59a7a",
				"(esta é melhor)" if diferenca > 0.0 else "(esta é pior)"]
	else:
		t += "\n[color=#8a8f8a]Clique pra guardar na mochila.[/color]"
	_escrever(t)


func _montar_evolucao(abas: TabContainer) -> void:
	var coluna := VBoxContainer.new()
	coluna.name = "Talentos"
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
	elif _fundo.visible and (event.is_action_pressed("hab_q") or event.is_action_pressed("hab_e")):
		# Q e E passam as abas (como na prancha da interface); com o menu aberto não soltam habilidade
		var n := _abas.get_tab_count()
		_abas.current_tab = posmod(_abas.current_tab + (-1 if event.is_action_pressed("hab_q") else 1), n)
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


func mostrar_inventario() -> void:
	_abas.current_tab = 1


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

