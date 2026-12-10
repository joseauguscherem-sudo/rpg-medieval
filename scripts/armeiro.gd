class_name Armeiro
extends CanvasLayer

const LOCAL := Vector3(2.8, 0.05, 2.4)

var jogador: Jogador
var _tela: Control
var _chamada: Label
var _aberto := false


func _ready() -> void:
	layer = 5
	var npc := Boneco3D.new()
	npc.position = LOCAL
	npc.rotation.y = PI * 0.74
	get_parent().add_child.call_deferred(npc)
	_chamada = Label.new()
	_chamada.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_chamada.offset_left = -250
	_chamada.offset_right = 250
	_chamada.offset_top = -155
	_chamada.offset_bottom = -122
	_chamada.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_chamada.add_theme_constant_override("outline_size", 6)
	add_child(_chamada)
	_tela = Control.new()
	add_child(_tela)
	_tela.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var fundo := ColorRect.new()
	fundo.color = Color(0.026, 0.04, 0.033, 0.78)
	_tela.add_child(fundo)
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var centro := CenterContainer.new()
	_tela.add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var painel := PanelContainer.new()
	centro.add_child(painel)
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color("#11221e")
	estilo.border_color = Color("#a78a53")
	estilo.set_border_width_all(2)
	estilo.set_corner_radius_all(12)
	estilo.set_content_margin_all(28)
	painel.add_theme_stylebox_override("panel", estilo)
	painel.custom_minimum_size.x = 650
	var itens := VBoxContainer.new()
	itens.add_theme_constant_override("separation", 14)
	painel.add_child(itens)
	var titulo := Label.new()
	titulo.text = "O Armeiro"
	titulo.add_theme_font_size_override("font_size", 32)
	titulo.add_theme_color_override("font_color", Color("#efce8e"))
	itens.add_child(titulo)
	var fala := Label.new()
	fala.text = "Tu é aventureiro, né? Quer erguer teu próprio império?\nEntão começa pelo dinheiro. Pra ganhar dinheiro lá fora,\ntu vai ter que aprender a lutar. Um passo errado e tu pode morrer.\n\nQual arma tu prefere? Eu te empresto uma."
	fala.add_theme_font_size_override("font_size", 20)
	itens.add_child(fala)
	var cartas := GridContainer.new()
	cartas.columns = 2
	cartas.add_theme_constant_override("h_separation", 12)
	cartas.add_theme_constant_override("v_separation", 9)
	itens.add_child(cartas)
	for id in ArmasIniciais.IDS:
		var dados: Array = ArmasIniciais.DADOS[id]
		var botao := Button.new()
		botao.text = "%s\n%s" % [dados[0], dados[1]]
		botao.custom_minimum_size = Vector2(284, 65)
		botao.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		botao.pressed.connect(_escolher.bind(id))
		cartas.add_child(botao)
	_tela.hide()


func abrir() -> void:
	_aberto = true
	jogador.em_menu = true
	jogador.set_process_unhandled_input(false)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_tela.show()


func _escolher(id: String) -> void:
	jogador.equipar(id)
	Progresso.salvar(jogador)
	_fechar()


func _fechar() -> void:
	_aberto = false
	_tela.hide()
	jogador.em_menu = false
	jogador.set_process_unhandled_input(true)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _process(_delta: float) -> void:
	var perto := not jogador.morto and jogador.global_position.distance_to(LOCAL) < 4.0
	_chamada.visible = perto and not _aberto and not jogador.em_menu
	_chamada.text = "T · Falar com o armeiro"


func _input(event: InputEvent) -> void:
	if _aberto:
		if event.is_action_pressed("ficha") or event.is_action_pressed("ui_cancel") or event.is_action_pressed("armeiro"):
			get_viewport().set_input_as_handled()
			if jogador.arma_escolhida and event.is_action_pressed("ui_cancel"):
				_fechar()
	elif _chamada.visible and event.is_action_pressed("armeiro"):
		get_viewport().set_input_as_handled()
		abrir()
