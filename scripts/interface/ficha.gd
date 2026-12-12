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
var _lista_de_missoes: VBoxContainer
var _col_esq: VBoxContainer          # espaços do lado esquerdo do boneco
var _col_dir: VBoxContainer
var _mochila: GridContainer
var _barra: HBoxContainer            # habilidades e passivas equipadas (embaixo do personagem)
var _capacidade: ProgressBar
var _filtro := "todos"
var _ordem := "poder"
var _stats: RichTextLabel            # atributos do personagem (aba Personagem)
var _rotulo_mochila: Label
var _visto := ""                 # pra só redesenhar a lista quando mudar
var _abas: TabContainer
var _pergaminhos: HBoxContainer      # as missões abertas, como pergaminhos, ao lado da mochila
var _visto_missoes := ""
var _arvore: ArvoreMaestria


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
	_montar_personagem(abas)                            # Personagem (com a mochila e as missões), Talentos, Maestria (a árvore) e Missões
	_montar_evolucao(abas)
	_arvore = ArvoreMaestria.new()
	_arvore.jogador = jogador
	_arvore.mudou.connect(_redesenhar)
	abas.add_child(_arvore)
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
const COLUNA_DIR := ["capa", "anel", "brinco", "acessorio", "mochila"]


func _montar_personagem(abas: TabContainer) -> void:
	var pagina := VBoxContainer.new()
	pagina.name = "Personagem"
	pagina.add_theme_constant_override("separation", 8)
	abas.add_child(pagina)
	var topo := HBoxContainer.new()
	topo.add_theme_constant_override("separation", 12)
	topo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pagina.add_child(topo)

	_col_esq = VBoxContainer.new()
	_col_esq.add_theme_constant_override("separation", 6)
	topo.add_child(_col_esq)

	var quadro := SubViewportContainer.new()
	quadro.stretch = true
	quadro.custom_minimum_size = Vector2(290, 400)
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

	var direita := VBoxContainer.new()                       # atributos, missões e a mochila: o personagem e o inventário são uma tela só
	direita.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	direita.add_theme_constant_override("separation", 6)
	topo.add_child(direita)
	var painel_stats := PanelContainer.new()
	direita.add_child(painel_stats)
	_stats = RichTextLabel.new()
	_stats.bbcode_enabled = true
	_stats.scroll_active = false
	_stats.fit_content = true
	_stats.add_theme_font_size_override("normal_font_size", 14)
	painel_stats.add_child(_stats)
	_pergaminhos = HBoxContainer.new()
	_pergaminhos.add_theme_constant_override("separation", 6)
	direita.add_child(_pergaminhos)
	direita.add_child(_montar_mochila())

	_barra = HBoxContainer.new()                             # habilidades e passivas equipadas, embaixo
	_barra.alignment = BoxContainer.ALIGNMENT_CENTER
	_barra.add_theme_constant_override("separation", 22)
	pagina.add_child(_barra)


const FILTROS := {"todos": ["Todas", []], "armaduras": ["Armaduras", ["capacete", "colete", "luvas", "botas", "escudo"]],
	"acessorios": ["Acessórios", ["capa", "anel", "brinco", "acessorio"]]}
const ORDENS := {"poder": "Poder", "raridade": "Raridade", "nivel": "Nível", "recente": "Chegada"}


## A mochila: grade de peças com filtro por categoria, ordenação e a capacidade (cresce com mochilas e terrenos).
## Nada de texto fixo: o detalhe de cada peça e a comparação com a vestida aparecem no tooltip.
func _montar_mochila() -> VBoxContainer:
	var caixa := VBoxContainer.new()
	caixa.size_flags_vertical = Control.SIZE_EXPAND_FILL
	caixa.add_theme_constant_override("separation", 6)
	var cima := HBoxContainer.new()
	cima.add_theme_constant_override("separation", 6)
	caixa.add_child(cima)
	_rotulo_mochila = TemaRpg.titulo("Mochila", 20)
	cima.add_child(_rotulo_mochila)
	_capacidade = ProgressBar.new()
	_capacidade.custom_minimum_size = Vector2(90, 14)
	_capacidade.show_percentage = false
	_capacidade.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_capacidade.add_theme_stylebox_override("background", TemaRpg.caixa(TemaRpg.ARDOSIA_FUNDA, TemaRpg.ACO, 1, 3, 0))
	_capacidade.add_theme_stylebox_override("fill", TemaRpg.caixa(TemaRpg.OURO_ESCURO, TemaRpg.OURO_ESCURO, 0, 3, 0))
	cima.add_child(_capacidade)
	var vao := Control.new()
	vao.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cima.add_child(vao)
	var grupo_filtro := ButtonGroup.new()
	for chave: String in FILTROS:
		cima.add_child(_botao_de_escolha(FILTROS[chave][0], chave == _filtro, grupo_filtro, func() -> void:
			_filtro = chave
			_listar_itens()))
	var ordem := OptionButton.new()                          # a ordenação num menu só, pra o cabeçalho caber
	ordem.focus_mode = Control.FOCUS_NONE
	for chave: String in ORDENS:
		ordem.add_item("Ordem: %s" % ORDENS[chave])
	ordem.select(ORDENS.keys().find(_ordem))
	ordem.item_selected.connect(func(i: int) -> void:
		_ordem = ORDENS.keys()[i]
		_listar_itens())
	cima.add_child(ordem)
	var rolagem := ScrollContainer.new()
	rolagem.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	caixa.add_child(rolagem)
	_mochila = GridContainer.new()
	_mochila.columns = 10
	_mochila.add_theme_constant_override("h_separation", 5)
	_mochila.add_theme_constant_override("v_separation", 5)
	rolagem.add_child(_mochila)
	return caixa


func _botao_de_escolha(texto: String, ligado: bool, grupo: ButtonGroup, ao_escolher: Callable) -> Button:
	var b := Button.new()
	b.text = texto
	b.toggle_mode = true
	b.button_group = grupo
	b.button_pressed = ligado
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_stylebox_override("pressed", TemaRpg.caixa(Color(0.17, 0.15, 0.1), TemaRpg.OURO, 1, 3, 8))
	b.add_theme_color_override("font_pressed_color", TemaRpg.OURO)
	b.pressed.connect(ao_escolher)
	return b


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
	TooltipRpg.esconder()
	for par in [[_col_esq, COLUNA_ESQ], [_col_dir, COLUNA_DIR]]:
		for espaco: String in par[1]:
			var peca: Dictionary = jogador.equipamento.get(espaco, {})
			var botao := _slot(peca, espaco, LADO_SLOT)
			TooltipRpg.ligar(botao, func() -> Dictionary: return DadosTooltip.de_peca(jogador, peca, espaco, false))
			if not peca.is_empty():
				botao.pressed.connect(jogador.tirar.bind(espaco))
			par[0].add_child(botao)
	# a mochila: [posição na mochila, peça], filtrada por categoria e ordenada
	var lista: Array = []
	var permitidos: Array = FILTROS[_filtro][1]
	for i in jogador.inventario.size():
		var peca: Dictionary = jogador.inventario[i]
		if permitidos.is_empty() or peca["espaco"] in permitidos:
			lista.append([i, peca])
	match _ordem:
		"poder":
			lista.sort_custom(func(a, b): return Itens.poder(a[1]) > Itens.poder(b[1]))
		"raridade":
			lista.sort_custom(func(a, b): return a[1]["raridade"] > b[1]["raridade"] or (a[1]["raridade"] == b[1]["raridade"] and Itens.poder(a[1]) > Itens.poder(b[1])))
		"nivel":
			lista.sort_custom(func(a, b): return a[1]["nivel"] > b[1]["nivel"])
	for par: Array in lista:
		var i: int = par[0]
		var peca: Dictionary = par[1]
		var atual: Dictionary = jogador.equipamento.get(peca["espaco"], {})
		var melhor := atual.is_empty() or Itens.poder(peca) > Itens.poder(atual)
		var bloqueio := Forja.impedimento(jogador, peca)
		var botao := _slot(peca, peca["espaco"], LADO_MOCHILA, melhor and bloqueio.is_empty(), not bloqueio.is_empty())
		TooltipRpg.ligar(botao, func() -> Dictionary: return DadosTooltip.de_peca(jogador, peca, peca["espaco"], true))
		botao.disabled = not bloqueio.is_empty()
		botao.pressed.connect(jogador.vestir.bind(i))
		_mochila.add_child(botao)
	_rotulo_mochila.text = "Mochila   %d / %d" % [jogador.inventario.size(), jogador.mochila_max()]
	_capacidade.max_value = jogador.mochila_max()
	_capacidade.value = jogador.inventario.size()
	if _filtro == "todos":                                  # as casas que ainda estão vazias: a mochila lê como uma grade
		for i in maxi(0, jogador.mochila_max() - jogador.inventario.size()):
			var vazia := Panel.new()
			vazia.custom_minimum_size = Vector2(LADO_MOCHILA, LADO_MOCHILA)
			vazia.add_theme_stylebox_override("panel", TemaRpg.caixa(Color(0.03, 0.04, 0.06, 0.8), Color(TemaRpg.ACO, 0.45), 1, 4, 0))
			vazia.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_mochila.add_child(vazia)
	if lista.is_empty():
		var nada := Label.new()
		nada.text = "Nada aqui. Os monstros e os baús deixam cair peças." if jogador.inventario.is_empty() else "Nenhuma peça dessa categoria."
		nada.modulate = TemaRpg.MARFIM_FRACO
		_mochila.add_child(nada)
	_atualizar_stats()
	_atualizar_barra()
	_atualizar_pergaminhos()








func _atualizar_stats() -> void:
	var linhas := [
		["Vida", "%d" % roundi(jogador.vida_max)],
		["Vigor", "%d" % roundi(jogador.vigor_max)],
		["Dano", "+%d%%" % roundi(jogador.bonus("dano") * 100.0)],
		["Defesa", "%d%%" % roundi(minf(0.6, 0.03 * jogador.atributos["durabilidade"] + jogador.bonus("defesa")) * 100.0)],
		["Crítico", "%d%%" % roundi((0.03 * jogador.atributos["sorte"] + jogador.bonus("critico")) * 100.0)],
		["Velocidade", "%+d%%" % roundi(jogador.bonus("velocidade") * 100.0)],
		["Alcance", "+%d%%" % roundi((jogador.alcance_mult() - 1.0) * 100.0)],
		["Tamanho", "+%d%%" % roundi((jogador.tamanho_mult() - 1.0) * 100.0)],
	]
	var t := "[font_size=18][color=#%s][b]Atributos[/b][/color][/font_size]   [font_size=13][color=#%s]%s · nível %d[/color][/font_size]\n[table=4]" % [
		TemaRpg.OURO.to_html(false), TemaRpg.MARFIM_FRACO.to_html(false), jogador.nome_da_arma() if not jogador.sem_arma else "Sem arma", jogador.nivel]
	for i in 4:
		for l: Array in [linhas[i], linhas[i + 4]]:
			t += "[cell][color=#%s]%s   [/color][/cell][cell][right][color=#%s][b]%s[/b][/color]       [/right][/cell]" % [
				TemaRpg.MARFIM_FRACO.to_html(false), l[0], TemaRpg.MARFIM.to_html(false), l[1]]
	_stats.text = t + "[/table]"


## As missões abertas viram pergaminhos ao lado da mochila (não gastam espaço). Passar o mouse mostra o detalhe; clicar abre a aba Missões.
func _atualizar_pergaminhos() -> void:
	for filho in _pergaminhos.get_children():
		_pergaminhos.remove_child(filho)
		filho.queue_free()
	_pergaminhos.add_child(TemaRpg.titulo("Missões", 18))
	var ativas := Missoes.ativas(jogador)
	if ativas.is_empty():
		var nada := Label.new()
		nada.text = "Nenhuma aberta. Procura quem tem \"!\" em cima da cabeça."
		nada.modulate = TemaRpg.MARFIM_FRACO
		_pergaminhos.add_child(nada)
		return
	for id: String in ativas:
		var pronta := Missoes.estado(jogador, id) == "pronta"
		var b := Button.new()
		b.custom_minimum_size = Vector2(46, 46)
		b.focus_mode = Control.FOCUS_NONE
		b.icon = Itens.icone_do_espaco("pergaminho")
		b.expand_icon = true
		b.add_theme_stylebox_override("normal", TemaRpg.caixa(Color(0.05, 0.065, 0.1), TemaRpg.OURO if pronta else TemaRpg.ACO_CLARO, 2, 4, 3))
		b.add_theme_stylebox_override("hover", TemaRpg.caixa(Color(0.1, 0.12, 0.17), TemaRpg.OURO, 2, 4, 3))
		b.modulate = Color(1.0, 0.9, 0.55) if pronta else Color.WHITE
		TooltipRpg.ligar(b, func() -> Dictionary: return DadosTooltip.de_missao(jogador, id))
		b.pressed.connect(mostrar_missoes)
		_pergaminhos.add_child(b)


## Mostra o tooltip da peça num ponto fixo (pras fotos do Tab: --detalhe=capa).
func mostrar_tooltip_de_teste(qual: String) -> void:
	var dados := {}
	if qual.begins_with("hab"):
		dados = DadosTooltip.de_habilidade(jogador, int(qual.substr(3)))
	elif qual == "passiva":
		dados = DadosTooltip.de_passiva_da_trilha(jogador, 1)
	elif qual.begins_with("no:"):
		dados = DadosTooltip.de_no(jogador, _arvore.arma, qual.substr(3))
	elif qual.begins_with("mochila"):
		var peca: Dictionary = jogador.inventario[int(qual.substr(7))]
		dados = DadosTooltip.de_peca(jogador, peca, peca["espaco"], true)
	elif jogador.equipamento.has(qual):
		dados = DadosTooltip.de_peca(jogador, jogador.equipamento[qual], qual, false)
	if not dados.is_empty():
		TooltipRpg.obter(self).mostrar(dados, Vector2(420, 250) if qual.begins_with("hab") or qual == "passiva" or qual.begins_with("no:") else Vector2(300, 170))


func _mostrar_peca(peca: Dictionary, espaco: String, da_mochila: bool) -> void:
	TooltipRpg.obter(self).mostrar(DadosTooltip.de_peca(jogador, peca, espaco, da_mochila), Vector2(720, 140))


## Embaixo do personagem: as habilidades de arma (ativas, suprema, mobilidade) e as passivas (trilha e dons das peças).
## São ícones; o nome, a descrição e o que falta pra liberar aparecem no tooltip.
func _atualizar_barra() -> void:
	for filho in _barra.get_children():
		_barra.remove_child(filho)
		filho.queue_free()
	if jogador.sem_arma:
		var aviso := Label.new()
		aviso.text = "Vai até o armeiro pra escolher a primeira arma: as habilidades aparecem aqui."
		aviso.modulate = TemaRpg.MARFIM_FRACO
		_barra.add_child(aviso)
		return
	var tem_arte := not jogador.arco_classico()
	var grupos: Array = [["ATIVAS", [0, 1, 2]], ["SUPREMA", [3]], ["MOBILIDADE", [4]]]
	for g: Array in grupos:
		var caixa := _grupo_da_barra(g[0])
		for n: int in g[1]:
			var tecla: String = Jogador.LIBERA.keys()[n] if n < 4 else ""
			var travada := n < 4 and not jogador.liberada(tecla)
			var cor := TemaRpg.VIOLETA if n == 3 else TemaRpg.AZUL
			var casa := _casa_da_barra(56.0, cor, travada)
			if tem_arte:
				casa.add_child(_arte(jogador.icone_habilidade(n)))
			else:
				var letra := TemaRpg.titulo(DadosTooltip.ROTULO_DA_TECLA[n], 22)
				letra.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				letra.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				casa.add_child(letra)
			TooltipRpg.ligar(casa, func() -> Dictionary: return DadosTooltip.de_habilidade(jogador, n))
			var coluna := VBoxContainer.new()
			coluna.add_theme_constant_override("separation", 1)
			coluna.add_child(casa)
			var rotulo := Label.new()
			rotulo.text = DadosTooltip.ROTULO_DA_TECLA[n]
			rotulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			rotulo.add_theme_font_size_override("font_size", 12)
			rotulo.add_theme_color_override("font_color", TemaRpg.MARFIM_FRACO)
			coluna.add_child(rotulo)
			caixa.get_child(1).add_child(coluna)
		_barra.add_child(caixa)
	var passivas := _grupo_da_barra("PASSIVAS")
	for indice in [1, 3]:                                    # os dois passos da trilha que dão bônus
		var liberada: bool = jogador.trilha[jogador.arma] > indice
		var casa := _casa_da_barra(56.0, TemaRpg.VERDE, not liberada)
		var marca := TemaRpg.titulo("◆", 24)
		marca.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		marca.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		marca.add_theme_color_override("font_color", TemaRpg.VERDE)
		casa.add_child(marca)
		TooltipRpg.ligar(casa, func() -> Dictionary: return DadosTooltip.de_passiva_da_trilha(jogador, indice))
		passivas.get_child(1).add_child(casa)
	for espaco: String in Dons.ESPACOS:                      # o dom único de cada acessório vestido
		var peca: Dictionary = jogador.equipamento.get(espaco, {})
		if peca.is_empty() or Dons.da_peca(peca).is_empty():
			continue
		var casa := _casa_da_barra(56.0, Itens.CORES[peca["raridade"]], false)
		casa.add_child(_arte(Itens.icone(peca)))
		TooltipRpg.ligar(casa, func() -> Dictionary: return DadosTooltip.de_dom(peca))
		passivas.get_child(1).add_child(casa)
	_barra.add_child(passivas)


func _grupo_da_barra(titulo: String) -> VBoxContainer:
	var g := VBoxContainer.new()
	g.add_theme_constant_override("separation", 3)
	var t := Label.new()
	t.text = titulo
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_font_size_override("font_size", 11)
	t.add_theme_color_override("font_color", TemaRpg.MARFIM_FRACO)
	g.add_child(t)
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 6)
	linha.alignment = BoxContainer.ALIGNMENT_CENTER
	g.add_child(linha)
	return g


func _casa_da_barra(lado: float, cor: Color, apagada: bool) -> PanelContainer:
	var c := PanelContainer.new()
	c.custom_minimum_size = Vector2(lado, lado)
	c.add_theme_stylebox_override("panel", TemaRpg.caixa(Color(0.035, 0.045, 0.07, 0.96), Color(cor, 0.9), 2, 4, 3))
	if apagada:
		c.modulate = Color(0.5, 0.52, 0.58, 0.9)
	return c


func _arte(textura: Texture2D) -> TextureRect:
	var t := TextureRect.new()
	t.texture = textura
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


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





func _redesenhar() -> void:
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
	_lista_de_missoes.add_child(TemaRpg.titulo("Em andamento: %d   ·   entregues: %d" % [ativas.size(), feitas], 22))
	if ativas.is_empty():
		var nada := Label.new()
		nada.text = "Nenhuma missão aberta. Procura quem tem \"!\" em cima da cabeça (e no mapa, tecla M)."
		nada.modulate = TemaRpg.MARFIM_FRACO
		_lista_de_missoes.add_child(nada)
	for id: String in ativas:
		var q: Dictionary = Missoes.TODAS[id]
		var pronta := Missoes.estado(jogador, id) == "pronta"
		var cartao := PanelContainer.new()
		cartao.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cartao.add_theme_stylebox_override("panel", TemaRpg.caixa(TemaRpg.ARDOSIA_FUNDA, TemaRpg.OURO if pronta else TemaRpg.ACO, 1, 4, 12))
		_lista_de_missoes.add_child(cartao)
		var linha := HBoxContainer.new()
		linha.add_theme_constant_override("separation", 14)
		cartao.add_child(linha)
		var arte := _arte(Itens.icone_do_espaco("pergaminho"))
		arte.custom_minimum_size = Vector2(52, 52)
		arte.modulate = Color(1.0, 0.9, 0.55) if pronta else Color.WHITE
		linha.add_child(arte)
		var coluna := VBoxContainer.new()
		coluna.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		coluna.add_theme_constant_override("separation", 3)
		linha.add_child(coluna)
		var titulo := TemaRpg.titulo(q["nome"], 20)
		titulo.add_theme_color_override("font_color", TemaRpg.OURO if pronta else TemaRpg.MARFIM)
		coluna.add_child(titulo)
		var estado := Label.new()
		estado.text = "Pronta pra entregar" if pronta else "%s %s" % [q["que"], Missoes.progresso(jogador, id)]
		estado.add_theme_color_override("font_color", TemaRpg.VERDE if pronta else TemaRpg.AZUL)
		coluna.add_child(estado)
		var texto := Label.new()
		texto.text = q["texto"]
		texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		texto.add_theme_font_size_override("font_size", 14)
		texto.add_theme_color_override("font_color", TemaRpg.MARFIM_FRACO)
		coluna.add_child(texto)
		var entrega := Label.new()
		entrega.text = DadosTooltip.linha_de_entrega(id)
		entrega.add_theme_font_size_override("font_size", 14)
		entrega.add_theme_color_override("font_color", TemaRpg.OURO_ESCURO.lerp(TemaRpg.OURO, 0.6))
		coluna.add_child(entrega)





func mostrar_missoes() -> void:
	_abas.current_tab = _lista_de_missoes.get_parent().get_index()


func mostrar_arvore() -> void:
	_abas.current_tab = _arvore.get_index()


func mostrar_talentos() -> void:
	_abas.current_tab = 1


func mostrar_inventario() -> void:
	_abas.current_tab = 0


func mostrar_maestria() -> void:
	_abas.current_tab = _arvore.get_index()


func abrir(sim: bool) -> void:
	if sim:
		_arvore.arma = jogador.arma
		_arvore.atualizar()
		_redesenhar()
		_listar_missoes()
	_fundo.visible = sim
	TooltipRpg.esconder()
	jogador.em_menu = sim
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if sim else Input.MOUSE_MODE_CAPTURED


func _process(delta: float) -> void:
	var de_maestria := 0 if jogador.sem_arma else jogador.pontos_de_maestria()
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
	var missoes_agora := str(jogador.missoes)
	if missoes_agora != _visto_missoes:                  # aceitou, andou ou entregou uma missão com o Tab aberto
		_visto_missoes = missoes_agora
		_atualizar_pergaminhos()
		_listar_missoes()
	if _visto != str(jogador.equipamento) + str(jogador.inventario):
		_listar_itens()
	_titulo.text = "Nível %d   ·   pontos livres: %d" % [jogador.nivel, jogador.pontos]
	for chave in _linhas:
		_linhas[chave][0].text = str(jogador.atributos[chave])
		_linhas[chave][1].disabled = jogador.pontos <= 0

