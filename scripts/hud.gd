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
var _mira: Panel
var _barra_carga: ProgressBar
var _cheio_carga: StyleBoxFlat
var _txt_zoom: Label
var _caixa_e: Panel
var _sombra_q: ColorRect
var _txt_q: Label
var _sombra_e: ColorRect
var _txt_e: Label
var _txt_dash: Label
var _aviso: Label
var _tempo_aviso := 0.0
var _ferida: ColorRect
var _ajuda: Label
var _perf: Label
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
	_montar_habilidades()

	_aviso = _rotulo(34)
	_ancorar(_aviso, Control.PRESET_CENTER, Rect2(-300, -150, 600, 50))
	_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	_ajuda = _rotulo(14)
	_ajuda.text = "WASD andar   Shift dash (segure pra correr)   Espaço pular\nClique: atirar   Q: disparo múltiplo   E (segure): flecha carregada\nBotão direito: mirar (rodinha ajusta o zoom)   M: mapa\nH: esconde ajuda   Esc solta o mouse   F11 tela cheia   F3 desempenho"
	_ancorar(_ajuda, Control.PRESET_BOTTOM_LEFT, Rect2(20, -104, 460, 90))

	_perf = _rotulo(13)
	_ancorar(_perf, Control.PRESET_BOTTOM_RIGHT, Rect2(-230, -90, 214, 76))
	_perf.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_perf.visible = false

	jogador.levou_dano.connect(func(_q): _ferida.color.a = 0.35)
	jogador.subiu_de_nivel.connect(func(n): mostrar_aviso("Nível %d!" % n, Color(0.6, 0.85, 1.0), 2.5))
	jogador.morreu.connect(func(): mostrar_aviso("Você caiu... voltando pra cidade", Color(1.0, 0.5, 0.4), 3.0))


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
	_txt_classe.text = "%s  Nv %d    Visão %d   Mira %d" % [c.nome, jogador.nivel, c.visao, c.mira]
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

	var zoom := jogador.mirando
	_mira.visible = true
	_mira.modulate.a = 1.0 if (zoom or jogador.atirando or jogador.carregando) else 0.55
	_txt_zoom.visible = zoom
	_txt_zoom.text = "Zoom %.1fx" % jogador.zoom_atual

	_barra_carga.visible = jogador.carregando
	_barra_carga.value = jogador.carga
	if jogador.carga >= 1.0:
		_cheio_carga.bg_color = Color(0.3, 1.0, 0.35)
	elif jogador.carga >= Jogador.CARGA_FORCA:
		_cheio_carga.bg_color = Color(1.0, 0.7, 0.2)
	else:
		_cheio_carga.bg_color = Color(0.85, 0.85, 0.85)

	# habilidade E e dash
	var recarga_q := jogador.recarga_multi
	_sombra_q.size.y = 54.0 * recarga_q / Jogador.MULTI_RECARGA
	_txt_q.text = "%.1f" % recarga_q if recarga_q > 0.0 else "Q x%d" % jogador.quantidade_multi()
	var recarga := jogador.recarga_carregada
	_sombra_e.size.y = 54.0 * recarga / Jogador.CARGA_RECARGA
	_txt_e.text = "%.1f" % recarga if recarga > 0.0 else "E"
	_caixa_e.modulate = Color(1, 1, 1) if recarga <= 0.0 else Color(0.7, 0.7, 0.7)
	_txt_dash.text = "Shift  %s%s" % [c.dash_nome, "" if jogador.recarga_dash <= 0.0 else "  (%.1f)" % jogador.recarga_dash]

	_tempo_aviso -= delta
	_aviso.visible = _tempo_aviso > 0.0
	_ferida.color.a = move_toward(_ferida.color.a, 0.18 if jogador.morto else 0.0, delta)

	if _perf.visible:
		_perf.text = "%d quadros por segundo\n%d desenhos\n%d objetos na tela" % [
			Engine.get_frames_per_second(),
			Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
			Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)]


func _montar_mira() -> void:
	_mira = Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0)
	sb.set_border_width_all(2)
	sb.border_color = Color(1, 1, 1, 0.9)
	sb.set_corner_radius_all(11)
	_mira.add_theme_stylebox_override("panel", sb)
	_mira.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ancorar(_mira, Control.PRESET_CENTER, Rect2(-11, -11, 22, 22))
	add_child(_mira)
	# ponto no centro: é exatamente aí que a flecha acerta
	var ponto := ColorRect.new()
	ponto.color = Color(1, 1, 1, 0.95)
	ponto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ponto.position = Vector2(9.5, 9.5)
	ponto.size = Vector2(3, 3)
	_mira.add_child(ponto)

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
	_ancorar(_barra_carga, Control.PRESET_CENTER, Rect2(-50, 20, 100, 9))
	add_child(_barra_carga)
	for marca in [0.5, 0.75]:
		var traco := ColorRect.new()
		traco.color = Color(0, 0, 0, 0.8)
		traco.mouse_filter = Control.MOUSE_FILTER_IGNORE
		traco.position = Vector2(100.0 * marca, 0)
		traco.size = Vector2(2, 9)
		_barra_carga.add_child(traco)

	_txt_zoom = _rotulo(16)
	_ancorar(_txt_zoom, Control.PRESET_CENTER_BOTTOM, Rect2(-80, -140, 160, 30))
	_txt_zoom.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


func _montar_habilidades() -> void:
	# quadradinho do Q, à esquerda do E
	var caixa_q := Panel.new()
	var sb_q := StyleBoxFlat.new()
	sb_q.bg_color = Color(0.08, 0.14, 0.09, 0.85)
	sb_q.set_border_width_all(2)
	sb_q.border_color = Color(0.85, 0.75, 0.35)
	sb_q.set_corner_radius_all(6)
	caixa_q.add_theme_stylebox_override("panel", sb_q)
	caixa_q.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ancorar(caixa_q, Control.PRESET_CENTER_BOTTOM, Rect2(-89, -98, 54, 54))
	add_child(caixa_q)
	_sombra_q = ColorRect.new()
	_sombra_q.color = Color(0, 0, 0, 0.6)
	_sombra_q.size = Vector2(54, 0)
	_sombra_q.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caixa_q.add_child(_sombra_q)
	_txt_q = Label.new()
	_txt_q.set_anchors_preset(Control.PRESET_FULL_RECT)
	_txt_q.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_txt_q.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_txt_q.add_theme_font_size_override("font_size", 18)
	_txt_q.add_theme_color_override("font_outline_color", Color.BLACK)
	_txt_q.add_theme_constant_override("outline_size", 4)
	caixa_q.add_child(_txt_q)

	_caixa_e = Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.14, 0.09, 0.85)
	sb.set_border_width_all(2)
	sb.border_color = Color(0.45, 0.9, 0.4)
	sb.set_corner_radius_all(6)
	_caixa_e.add_theme_stylebox_override("panel", sb)
	_caixa_e.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ancorar(_caixa_e, Control.PRESET_CENTER_BOTTOM, Rect2(-27, -98, 54, 54))
	add_child(_caixa_e)

	_sombra_e = ColorRect.new()
	_sombra_e.color = Color(0, 0, 0, 0.6)
	_sombra_e.size = Vector2(54, 0)
	_sombra_e.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_caixa_e.add_child(_sombra_e)

	_txt_e = Label.new()
	_txt_e.set_anchors_preset(Control.PRESET_FULL_RECT)
	_txt_e.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_txt_e.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_txt_e.add_theme_font_size_override("font_size", 22)
	_txt_e.add_theme_color_override("font_outline_color", Color.BLACK)
	_txt_e.add_theme_constant_override("outline_size", 4)
	_caixa_e.add_child(_txt_e)

	_txt_dash = _rotulo(13)
	_ancorar(_txt_dash, Control.PRESET_CENTER_BOTTOM, Rect2(-150, -36, 300, 22))
	_txt_dash.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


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
