class_name TemaRpg
## Tema do menu (Tab). Direção do José (docs/v2/producao/09_Referencias__RPG_Medieval_Direcao_2.md e a prancha de
## interface): ardósia azul-acinzentada, aço escurecido, marfim e brilhos seletivos (ouro, violeta, azul).
## Nada de fundo verde-preto nem bronze demais. Uso: `controle.theme = TemaRpg.criar()`.

const ARDOSIA := Color(0.05, 0.065, 0.098, 0.97)       # fundo da janela
const ARDOSIA_FUNDA := Color(0.034, 0.045, 0.07, 0.98)  # vão das caixas (mochila, listas)
const ARDOSIA_CLARA := Color(0.1, 0.125, 0.18, 1.0)     # botões, abas ativas
const ACO := Color(0.3, 0.35, 0.44)                      # bordas comuns
const ACO_CLARO := Color(0.6, 0.66, 0.76)
const OURO := Color(0.84, 0.7, 0.4)
const OURO_ESCURO := Color(0.5, 0.42, 0.26)
const MARFIM := Color(0.92, 0.9, 0.84)
const MARFIM_FRACO := Color(0.64, 0.67, 0.73)
const VIOLETA := Color(0.66, 0.5, 0.97)
const AZUL := Color(0.45, 0.74, 1.0)
const VERDE := Color(0.5, 0.86, 0.6)
const VERMELHO := Color(0.86, 0.34, 0.32)


static func caixa(fundo: Color, borda: Color, espessura := 1, canto := 3, margem := 8) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fundo
	s.border_color = borda
	s.set_border_width_all(espessura)
	s.set_corner_radius_all(canto)
	s.set_content_margin_all(margem)
	return s


## A janela inteira: ardósia, aro de ouro escuro e sombra funda.
static func moldura_principal() -> StyleBoxFlat:
	var s := caixa(ARDOSIA, OURO_ESCURO, 2, 4, 16)
	s.shadow_color = Color(0, 0, 0, 0.6)
	s.shadow_size = 22
	return s


## Painéis de dentro (detalhes, atributos).
static func moldura_interna() -> StyleBoxFlat:
	return caixa(ARDOSIA_FUNDA, ACO, 1, 3, 12)


static func _barra_embaixo(fundo: Color, cor_da_linha: Color, grossura: int) -> StyleBoxFlat:
	var s := caixa(fundo, cor_da_linha, 0, 2, 9)
	s.border_width_bottom = grossura
	s.content_margin_left = 16
	s.content_margin_right = 16
	return s


static var _fonte: SystemFont


static func _fonte_de_titulo() -> SystemFont:
	if _fonte == null:
		_fonte = SystemFont.new()
		_fonte.font_names = PackedStringArray(["Cambria", "Georgia", "Palatino Linotype", "Book Antiqua", "serif"])
	return _fonte


static func fonte_de_titulo() -> SystemFont:
	return _fonte_de_titulo()


static func criar() -> Theme:
	var t := Theme.new()
	t.default_font_size = 16
	t.set_color("font_color", "Label", MARFIM)
	t.set_color("font_shadow_color", "Label", Color(0, 0, 0, 0.75))
	t.set_constant("shadow_offset_x", "Label", 1)
	t.set_constant("shadow_offset_y", "Label", 1)
	t.set_color("default_color", "RichTextLabel", MARFIM)

	# botões
	var normal := caixa(ARDOSIA_CLARA, ACO, 1, 3, 8)
	var sobre := caixa(Color(0.15, 0.18, 0.25), OURO, 1, 3, 8)
	var apertado := caixa(Color(0.07, 0.09, 0.13), OURO, 1, 3, 8)
	var travado := caixa(Color(0.07, 0.085, 0.12, 0.7), Color(ACO, 0.4), 1, 3, 8)
	for estado in ["normal", "hover", "pressed", "disabled", "focus"]:
		var caixa_do_estado: StyleBox = {"normal": normal, "hover": sobre, "pressed": apertado, "disabled": travado, "focus": sobre}[estado]
		t.set_stylebox(estado, "Button", caixa_do_estado)
	t.set_color("font_color", "Button", MARFIM)
	t.set_color("font_hover_color", "Button", Color.WHITE)
	t.set_color("font_pressed_color", "Button", OURO)
	t.set_color("font_disabled_color", "Button", Color(MARFIM_FRACO, 0.5))

	# abas
	t.set_stylebox("panel", "TabContainer", caixa(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 0, 10))
	t.set_stylebox("tab_selected", "TabContainer", _barra_embaixo(ARDOSIA_CLARA, OURO, 3))
	t.set_stylebox("tab_hovered", "TabContainer", _barra_embaixo(Color(0.08, 0.1, 0.15), ACO_CLARO, 2))
	t.set_stylebox("tab_unselected", "TabContainer", _barra_embaixo(Color(0, 0, 0, 0), Color(ACO, 0.5), 1))
	t.set_stylebox("tab_focus", "TabContainer", _barra_embaixo(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0))
	t.set_stylebox("tabbar_background", "TabContainer", caixa(Color(0.03, 0.04, 0.065, 0.9), Color(0, 0, 0, 0), 0, 2, 0))
	t.set_color("font_selected_color", "TabContainer", OURO)
	t.set_color("font_hovered_color", "TabContainer", MARFIM)
	t.set_color("font_unselected_color", "TabContainer", MARFIM_FRACO)
	t.set_font("font", "TabContainer", _fonte_de_titulo())
	t.set_font_size("font_size", "TabContainer", 20)
	t.set_constant("side_margin", "TabContainer", 0)

	# painéis, barras de rolagem, dica
	t.set_stylebox("panel", "PanelContainer", moldura_interna())
	t.set_stylebox("scroll", "VScrollBar", caixa(Color(0, 0, 0, 0.35), Color(0, 0, 0, 0), 0, 3, 0))
	t.set_stylebox("grabber", "VScrollBar", caixa(ACO, Color(0, 0, 0, 0), 0, 3, 0))
	t.set_stylebox("grabber_highlight", "VScrollBar", caixa(ACO_CLARO, Color(0, 0, 0, 0), 0, 3, 0))
	t.set_stylebox("grabber_pressed", "VScrollBar", caixa(OURO, Color(0, 0, 0, 0), 0, 3, 0))
	t.set_stylebox("panel", "TooltipPanel", caixa(ARDOSIA, OURO_ESCURO, 1, 3, 8))
	t.set_color("font_color", "TooltipLabel", MARFIM)
	return t


## Título de seção em fonte com serifa, dourado.
static func titulo(texto: String, tamanho := 24) -> Label:
	var l := Label.new()
	l.text = texto
	l.add_theme_font_override("font", _fonte_de_titulo())
	l.add_theme_font_size_override("font_size", tamanho)
	l.add_theme_color_override("font_color", OURO)
	return l
