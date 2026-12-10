class_name Ficha
extends Control
## Menu do Tab: Personagem (boneco e equipamento), Evolução (atributos) e Armas.
## Não pausa o jogo, porque vai ser co-op.

const ESPACOS := ["Capacete", "Colete", "Luvas", "Acessório", "Capa", "Mascote"]
var jogador: Jogador

var _fundo: PanelContainer
var _titulo: Label
var _aviso: Label
var _boneco: Boneco3D
var _linhas := {}
var _armas: VBoxContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 10                       # por cima da roda e dos textos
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
	estilo.bg_color = Color(0.07, 0.1, 0.08, 0.95)
	estilo.border_color = Color(0.85, 0.72, 0.38)
	estilo.set_border_width_all(2)
	estilo.set_corner_radius_all(10)
	estilo.set_content_margin_all(14)
	_fundo.add_theme_stylebox_override("panel", estilo)
	_fundo.visible = false
	centro.add_child(_fundo)

	var abas := TabContainer.new()
	abas.custom_minimum_size = Vector2(660, 390)
	abas.tab_focus_mode = Control.FOCUS_NONE
	_fundo.add_child(abas)
	_montar_personagem(abas)
	_montar_evolucao(abas)
	_armas = VBoxContainer.new()
	_armas.name = "Habilidades"
	_armas.add_theme_constant_override("separation", 8)
	abas.add_child(_armas)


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
	lista.add_theme_constant_override("separation", 10)
	lista.alignment = BoxContainer.ALIGNMENT_CENTER
	pagina.add_child(lista)
	for nome in ESPACOS:
		var espaco := Button.new()
		espaco.text = "%s:  vazio" % nome
		espaco.disabled = true
		espaco.custom_minimum_size = Vector2(300, 38)
		lista.add_child(espaco)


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
	var nomes: Array = ArmasIniciais.DADOS[id]
	titulo.text = nomes[0]
	for n in 5:
		var linha := HBoxContainer.new()
		linha.add_theme_constant_override("separation", 11)
		_armas.add_child(linha)
		if id != "arco":
			var arte := TextureRect.new()
			arte.texture = ArmasIniciais.icone(id, n)
			arte.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			arte.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			arte.custom_minimum_size = Vector2(49, 49)
			linha.add_child(arte)
		var rotulo := Label.new()
		rotulo.text = "%s  ·  %s\n%s" % [["Q", "E", "F", "R", "Shift"][n], nomes[n + 2], ArmasIniciais.DESCRICOES[id][n]]
		linha.add_child(rotulo)


func abrir(sim: bool) -> void:
	if sim:
		_listar_habilidades()
		_boneco.equipar("" if jogador.sem_arma else jogador.arma)
	_fundo.visible = sim
	jogador.em_menu = sim
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if sim else Input.MOUSE_MODE_CAPTURED


func _process(delta: float) -> void:
	_aviso.visible = jogador.pontos > 0 and not _fundo.visible
	_aviso.text = "%d pontos pra gastar: aperte Tab" % jogador.pontos
	if not _fundo.visible:
		return
	_boneco.rotation.y += delta * 0.5
	_titulo.text = "Nível %d   ·   pontos livres: %d" % [jogador.nivel, jogador.pontos]
	for chave in _linhas:
		_linhas[chave][0].text = str(jogador.atributos[chave])
		_linhas[chave][1].disabled = jogador.pontos <= 0

