class_name Estilo
## As cores e as caixas da interface, num lugar só.

const PAINEL := Color(0.078, 0.071, 0.059, 0.9)
const LINHA := Color("#8a7448")
const TEXTO := Color("#e8e0cf")
const FRACO := Color("#a89f8c")
const DESTAQUE := Color("#d9b45b")
const VIDA := Color("#a8352e")
const VIGOR := Color("#7f9a4e")
const FOCO := Color("#4f86a6")


static func caixa(fundo := PAINEL, borda := LINHA, canto := 3, espessura := 1) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fundo
	s.border_color = borda
	s.set_border_width_all(espessura)
	s.set_corner_radius_all(canto)
	return s


## Letra com sombra fina, no lugar do contorno grosso.
static func rotulo(tamanho: int, cor := TEXTO) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", tamanho)
	l.add_theme_color_override("font_color", cor)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("shadow_offset_x", 1)
	l.add_theme_constant_override("shadow_offset_y", 1)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.55))
	l.add_theme_constant_override("outline_size", 3)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func barra(cor: Color, canto := 2, fundo := Color(0.05, 0.045, 0.04, 0.78)) -> ProgressBar:
	var b := ProgressBar.new()
	b.step = 0.001
	b.show_percentage = false
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_theme_stylebox_override("background", caixa(fundo, Color(0, 0, 0, 0.6), canto))
	b.add_theme_stylebox_override("fill", caixa(cor, cor.darkened(0.3), canto))
	return b
