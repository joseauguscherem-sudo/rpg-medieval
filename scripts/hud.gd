class_name Hud
extends CanvasLayer
## Tela de status: vida, vigor, XP, bússola, minimapa, habilidade E, mira e avisos.

var jogador: Jogador
var floresta: Floresta

var _txt_classe: Label
var _barra_vida: ProgressBar
var _txt_vida: Label
var _barra_vigor: ProgressBar
var _txt_vigor: Label
var _barra_xp: ProgressBar
var _txt_xp: Label
var _barra_carga: ProgressBar
var _barra_arma: ProgressBar
var _txt_arma: Label
var _noticias: VBoxContainer
var _chefe: VBoxContainer
var _chefe_nome: Label
var _chefe_barra: ProgressBar
var _cheio_carga: StyleBoxFlat
var _aviso: Label
var _tempo_aviso := 0.0
var _ferida: ColorRect
var _ajuda: Label
var _perf: Label
var _arma_ajuda := ""
var _tinha_arma := false
var _nome_habilidade: Label
var _ultima_habilidade := -1
var _tempo_habilidade := 0.0
var _minimapa: Mapa
var _mapa_grande: Mapa


func _ready() -> void:
	_ferida = ColorRect.new()
	_ferida.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ferida.color = Color(0.8, 0.05, 0.05, 0.0)
	_ferida.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_ferida)

	_txt_classe = _rotulo(18)
	_txt_classe.position = Vector2(20, 14)
	var vida := _barra(Vector2(20, 46), Vector2(280, 18), Color(0.78, 0.16, 0.16))
	_barra_vida = vida[0]
	_txt_vida = vida[1]
	var vigor := _barra(Vector2(20, 70), Vector2(280, 18), Color(0.85, 0.66, 0.12))
	_barra_vigor = vigor[0]
	_txt_vigor = vigor[1]
	var xp := _barra(Vector2(20, 94), Vector2(280, 14), Color(0.2, 0.5, 0.85))
	_barra_xp = xp[0]
	_txt_xp = xp[1]

	var da_arma := _barra(Vector2(20, 114), Vector2(280, 14), Color(0.78, 0.5, 0.18))
	_barra_arma = da_arma[0]
	_txt_arma = da_arma[1]

	# itens pegos, níveis e recados: uma listinha que some sozinha
	_noticias = VBoxContainer.new()
	_noticias.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ancorar(_noticias, Control.PRESET_CENTER_TOP, Rect2(-300, 62, 600, 140))
	add_child(_noticias)
	_montar_chefe()

	var bussola := Bussola.new()
	bussola.jogador = jogador
	_ancorar(bussola, Control.PRESET_CENTER_TOP, Rect2(-210, 12, 420, 26))
	add_child(bussola)

	_minimapa = Mapa.new()
	_minimapa.jogador = jogador
	_minimapa.floresta = floresta
	_ancorar(_minimapa, Control.PRESET_TOP_RIGHT, Rect2(-206, 14, 190, 190))
	add_child(_minimapa)

	_mapa_grande = Mapa.new()
	_mapa_grande.jogador = jogador
	_mapa_grande.floresta = floresta
	_mapa_grande.grande = true
	_ancorar(_mapa_grande, Control.PRESET_CENTER, Rect2(-240, -320, 480, 640))
	_mapa_grande.visible = false
	add_child(_mapa_grande)

	_montar_mira()
	var ficha := Ficha.new()
	ficha.jogador = jogador
	add_child(ficha)
	_montar_habilidades()

	_aviso = _rotulo(34)
	_ancorar(_aviso, Control.PRESET_CENTER, Rect2(-300, -150, 600, 50))
	_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	_nome_habilidade = _rotulo(18)
	_ancorar(_nome_habilidade, Control.PRESET_BOTTOM_RIGHT, Rect2(-312, -286, -17, -253))
	_nome_habilidade.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_nome_habilidade.hide()

	_ajuda = _rotulo(14)

	_ajuda.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_ancorar(_ajuda, Control.PRESET_BOTTOM_LEFT, Rect2(20, -170, 560, 158))

	_perf = _rotulo(13)
	_ancorar(_perf, Control.PRESET_TOP_RIGHT, Rect2(-230, 210, 214, 76))
	_perf.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_perf.visible = false

	jogador.levou_dano.connect(func(_q): _ferida.color.a = 0.35)
	jogador.subiu_de_nivel.connect(func(n): mostrar_aviso("Nível %d!" % n, Color(0.6, 0.85, 1.0), 2.5))
	jogador.morreu.connect(func(): mostrar_aviso("Você caiu... voltando pra cidade", Color(1.0, 0.5, 0.4), 3.0))
	jogador.avisar.connect(noticia)


## Recado curto no alto da tela (no máximo quatro por vez).
func noticia(texto: String, cor: Color) -> void:
	while _noticias.get_child_count() >= 4:
		var velha := _noticias.get_child(0)
		_noticias.remove_child(velha)
		velha.queue_free()
	var l := Label.new()
	l.text = texto
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 18)
	l.add_theme_color_override("font_color", cor)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	l.add_theme_constant_override("outline_size", 5)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_noticias.add_child(l)
	var t := l.create_tween()
	t.tween_interval(3.2)
	t.tween_property(l, "modulate:a", 0.0, 0.6)
	t.tween_callback(l.queue_free)


## Barra grande do chefe, que só aparece perto dele.
func _montar_chefe() -> void:
	_chefe = VBoxContainer.new()
	_chefe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ancorar(_chefe, Control.PRESET_CENTER_BOTTOM, Rect2(-195, -112, 390, 52))
	add_child(_chefe)
	_chefe_nome = Label.new()
	_chefe_nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_chefe_nome.add_theme_font_size_override("font_size", 19)
	_chefe_nome.add_theme_color_override("font_outline_color", Color.BLACK)
	_chefe_nome.add_theme_constant_override("outline_size", 6)
	_chefe.add_child(_chefe_nome)
	_chefe_barra = ProgressBar.new()
	_chefe_barra.show_percentage = false
	_chefe_barra.custom_minimum_size = Vector2(390, 14)
	_chefe_barra.step = 0.001
	var fundo := StyleBoxFlat.new()
	fundo.bg_color = Color(0, 0, 0, 0.65)
	var cheio := StyleBoxFlat.new()
	cheio.bg_color = Color(0.72, 0.12, 0.1)
	_chefe_barra.add_theme_stylebox_override("background", fundo)
	_chefe_barra.add_theme_stylebox_override("fill", cheio)
	_chefe.add_child(_chefe_barra)
	_chefe.hide()


func _atualizar_chefe() -> void:
	var achado: Lobo
	for c: Lobo in get_tree().get_nodes_in_group("chefes"):
		if c._vivo() and c.global_position.distance_to(jogador.global_position) < 30.0:
			achado = c
	_chefe.visible = achado != null and not jogador.em_menu
	if achado:
		_chefe_nome.text = achado._nome_exibido()
		_chefe_barra.max_value = achado.vida_max
		_chefe_barra.value = achado.vida


func mostrar_aviso(texto: String, cor: Color, segundos: float) -> void:
	_aviso.text = texto
	_aviso.modulate = cor
	_tempo_aviso = segundos


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("mapa"):
		_mapa_grande.visible = not _mapa_grande.visible
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_H:
			_ajuda.visible = not _ajuda.visible
		elif event.keycode == KEY_F3:
			_perf.visible = not _perf.visible


func _process(delta: float) -> void:
	var c := jogador.classe
	var nome: String = "Aventureiro" if jogador.sem_arma else ArmasIniciais.DADOS[jogador.arma][0]
	_txt_classe.text = "%s  Nv %d    ·    %d moedas" % [nome, jogador.nivel, jogador.moedas]
	_barra_vida.max_value = jogador.vida_max
	_barra_vida.value = jogador.vida
	_txt_vida.text = "Vida %d / %d" % [ceili(jogador.vida), roundi(jogador.vida_max)]
	_barra_vigor.max_value = jogador.vigor_max
	_barra_vigor.value = jogador.vigor
	_txt_vigor.text = "Vigor %d / %d" % [roundi(jogador.vigor), roundi(jogador.vigor_max)]
	var falta := Jogador.xp_para_subir(jogador.nivel)
	_barra_xp.max_value = falta
	_barra_xp.value = jogador.xp
	_txt_xp.text = "XP %d / %d" % [jogador.xp, falta]


	_barra_arma.visible = not jogador.sem_arma
	if not jogador.sem_arma:
		var m: Array = jogador.maestria[jogador.arma]
		var precisa := Jogador.xp_arma_para_subir(m[0])
		_barra_arma.max_value = precisa
		_barra_arma.value = m[1]
		_txt_arma.text = "%s nv %d   %d / %d" % [ArmasIniciais.DADOS[jogador.arma][0], m[0], m[1], precisa]
	_atualizar_chefe()
	_noticias.visible = not jogador.em_menu

	_barra_carga.visible = jogador.carregando
	_barra_carga.value = jogador.carga
	if jogador.carga >= 1.0:
		_cheio_carga.bg_color = Color(0.3, 1.0, 0.35)
	elif jogador.carga >= Jogador.CARGA_FORCA:
		_cheio_carga.bg_color = Color(1.0, 0.7, 0.2)
	else:
		_cheio_carga.bg_color = Color(0.85, 0.85, 0.85)

	_tempo_aviso -= delta
	_aviso.visible = _tempo_aviso > 0.0
	_ferida.color.a = move_toward(_ferida.color.a, 0.18 if jogador.morto else 0.0, delta)

	if _arma_ajuda != jogador.arma or _tinha_arma == jogador.sem_arma:
		_atualizar_ajuda()
	var habilidade := jogador.combate_arma.ultima_habilidade
	if habilidade >= 0 and arma_exibe_habilidades():
		if _ultima_habilidade != habilidade or _tempo_habilidade <= 0.0:
			_ultima_habilidade = habilidade
			_nome_habilidade.text = ArmasIniciais.DADOS[jogador.arma][habilidade + 2]
			_nome_habilidade.modulate = CombateArmas.CORES[jogador.arma]
			_tempo_habilidade = 1.18
		jogador.combate_arma.ultima_habilidade = -1
	_tempo_habilidade = maxf(0.0, _tempo_habilidade - delta)
	if _tempo_habilidade <= 0.0:
		_ultima_habilidade = -1
	_nome_habilidade.visible = _tempo_habilidade > 0.0 and arma_exibe_habilidades()
	if jogador.nuvem != null:
		_nome_habilidade.text = "Espaço sobe · C desce · Shift pousa"
		_nome_habilidade.modulate = Color("#a4daf5")
		_nome_habilidade.visible = true
	elif is_instance_valid(jogador.mira_sombra):
		_nome_habilidade.text = "Clique pra teleportar · Direito cancela"
		_nome_habilidade.modulate = Color("#ddb4ff")
		_nome_habilidade.visible = true
	if _perf.visible:
		_perf.text = "%d quadros por segundo\n%d desenhos\n%d objetos na tela" % [
			Engine.get_frames_per_second(),
			Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
			Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)]


func arma_exibe_habilidades() -> bool:
	return not jogador.sem_arma and not jogador.em_menu and jogador.arma != "arco"


func _atualizar_ajuda() -> void:
	_arma_ajuda = jogador.arma
	_tinha_arma = not jogador.sem_arma
	_tempo_habilidade = 0.0
	_ajuda.text = ""
	if jogador.sem_arma:
		return
	var nomes: Array = ArmasIniciais.DADOS[jogador.arma]
	_ajuda.text = "Q · %s     E · %s\nF · %s     R · %s\nShift · %s     Ctrl · Correr     C · Agachar     Alt · Esquiva\nM · Mapa     Tab · Habilidades" % [nomes[2], nomes[3], nomes[4], nomes[5], nomes[6]]
	match jogador.arma:
		"arco": _ajuda.text += "\nBotão direito · Mirar"
		"espada", "adaga": _ajuda.text += "\nBotão direito · Fixar / soltar alvo"


func _montar_mira() -> void:
	var mira := Mira.new()
	mira.jogador = jogador
	mira.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ancorar(mira, Control.PRESET_CENTER, Rect2(-130, -130, 260, 260))
	add_child(mira)

	_barra_carga = ProgressBar.new()
	_barra_carga.show_percentage = false
	_barra_carga.max_value = 1.0
	_barra_carga.step = 0.001
	_barra_carga.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fundo := StyleBoxFlat.new()
	fundo.bg_color = Color(0, 0, 0, 0.55)
	_cheio_carga = StyleBoxFlat.new()
	_barra_carga.add_theme_stylebox_override("background", fundo)
	_barra_carga.add_theme_stylebox_override("fill", _cheio_carga)
	_ancorar(_barra_carga, Control.PRESET_CENTER, Rect2(-50, 112, 100, 9))
	add_child(_barra_carga)
	for marca in [0.5, 0.75]:
		var traco := ColorRect.new()
		traco.color = Color(0, 0, 0, 0.8)
		traco.mouse_filter = Control.MOUSE_FILTER_IGNORE
		traco.position = Vector2(100.0 * marca, 0)
		traco.size = Vector2(2, 9)
		_barra_carga.add_child(traco)



func _montar_habilidades() -> void:
	var roda := Roda.new()
	roda.jogador = jogador
	roda.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ancorar(roda, Control.PRESET_BOTTOM_RIGHT, Rect2(-238, -244, 214, 214))
	add_child(roda)


## Prende o controle num canto/centro com uma posição e tamanho.
func _ancorar(no: Control, preset: Control.LayoutPreset, r: Rect2) -> void:
	no.set_anchors_preset(preset)
	no.offset_left = r.position.x
	no.offset_top = r.position.y
	no.offset_right = r.position.x + r.size.x
	no.offset_bottom = r.position.y + r.size.y


func _rotulo(tamanho: int) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", tamanho)
	l.add_theme_color_override("font_color", Color.WHITE)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	l.add_theme_constant_override("outline_size", 5)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l


func _barra(pos: Vector2, tam: Vector2, cor: Color) -> Array:
	var b := ProgressBar.new()
	b.position = pos
	b.custom_minimum_size = tam
	b.size = tam
	b.step = 0.001
	b.show_percentage = false
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fundo := StyleBoxFlat.new()
	fundo.bg_color = Color(0, 0, 0, 0.55)
	fundo.set_corner_radius_all(4)
	var cheio := StyleBoxFlat.new()
	cheio.bg_color = cor
	cheio.set_corner_radius_all(4)
	b.add_theme_stylebox_override("background", fundo)
	b.add_theme_stylebox_override("fill", cheio)
	add_child(b)

	var t := Label.new()
	t.set_anchors_preset(Control.PRESET_FULL_RECT)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	t.add_theme_font_size_override("font_size", 11)
	t.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	t.add_theme_constant_override("outline_size", 4)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(t)
	return [b, t]

