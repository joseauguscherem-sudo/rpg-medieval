class_name Ficha
extends Control
## Ficha do personagem (tecla C): gastar os pontos ganhos ao subir de nível.
## Não pausa o jogo, porque vai ser co-op.

var jogador: Jogador

var _fundo: PanelContainer
var _titulo: Label
var _aviso: Label
var _linhas := {}


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_aviso = Label.new()
	_aviso.add_theme_color_override("font_color", Color(1.0, 0.86, 0.4))
	_aviso.add_theme_color_override("font_outline_color", Color.BLACK)
	_aviso.add_theme_constant_override("outline_size", 5)
	_aviso.position = Vector2(22, 128)
	add_child(_aviso)

	var centro := CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(centro)
	_fundo = PanelContainer.new()
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0.07, 0.1, 0.08, 0.94)
	estilo.border_color = Color(0.85, 0.72, 0.38)
	estilo.set_border_width_all(2)
	estilo.set_corner_radius_all(10)
	estilo.set_content_margin_all(18)
	_fundo.add_theme_stylebox_override("panel", estilo)
	_fundo.visible = false
	centro.add_child(_fundo)

	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 7)
	_fundo.add_child(coluna)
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
		nome.custom_minimum_size.x = 110
		linha.add_child(nome)
		var valor := Label.new()
		valor.custom_minimum_size.x = 30
		linha.add_child(valor)
		var efeito := Label.new()
		efeito.text = Jogador.ATRIBUTOS[chave][1]
		efeito.custom_minimum_size.x = 250
		efeito.modulate = Color(0.75, 0.8, 0.72)
		linha.add_child(efeito)
		var mais := Button.new()
		mais.text = " + "
		mais.focus_mode = Control.FOCUS_NONE
		mais.pressed.connect(jogador.gastar_ponto.bind(chave))
		linha.add_child(mais)
		_linhas[chave] = [valor, mais]

	var dica := Label.new()
	dica.text = "C ou Esc fecha"
	dica.modulate = Color(0.7, 0.7, 0.7)
	dica.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coluna.add_child(dica)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ficha"):
		abrir(not _fundo.visible)
	elif _fundo.visible and event.is_action_pressed("ui_cancel"):
		abrir(false)
		get_viewport().set_input_as_handled()


func abrir(sim: bool) -> void:
	_fundo.visible = sim
	jogador.em_menu = sim
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if sim else Input.MOUSE_MODE_CAPTURED


func _process(_delta: float) -> void:
	_aviso.visible = jogador.pontos > 0 and not _fundo.visible
	_aviso.text = "%d pontos pra gastar: aperte C" % jogador.pontos
	if not _fundo.visible:
		return
	_titulo.text = "Nível %d   ·   pontos livres: %d" % [jogador.nivel, jogador.pontos]
	for chave in _linhas:
		_linhas[chave][0].text = str(jogador.atributos[chave])
		_linhas[chave][1].disabled = jogador.pontos <= 0
