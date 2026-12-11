extends Control
class_name MapaMOverlay

var marcadores: Array[Dictionary] = [
	{"titulo": "Oakhaven", "sub": "Cidade Inicial (Viking)", "uv": Vector2(0.50, 0.88), "cor": Color(0.92, 0.70, 0.28)},
	{"titulo": "Ironford", "sub": "Fortaleza / Castelo", "uv": Vector2(0.18, 0.58), "cor": Color(0.75, 0.78, 0.84)},
	{"titulo": "Mistwatch", "sub": "Cidade sobre as Aguas", "uv": Vector2(0.84, 0.62), "cor": Color(0.30, 0.82, 0.92)},
	{"titulo": "Wolfwood & Den", "sub": "Floresta Central + Toca", "uv": Vector2(0.50, 0.68), "cor": Color(0.35, 0.65, 0.30)},
	{"titulo": "Highspire Pines", "sub": "Floresta Norte", "uv": Vector2(0.45, 0.36), "cor": Color(0.22, 0.52, 0.28)},
	{"titulo": "Mirror Lake & Mirefen", "sub": "Lago e Pantano Leste", "uv": Vector2(0.72, 0.52), "cor": Color(0.42, 0.62, 0.34)},
	{"titulo": "Redfang Camp", "sub": "Bandidos (Construido)", "uv": Vector2(0.28, 0.45), "cor": Color(0.88, 0.32, 0.24)},
	{"titulo": "Umbral Spires", "sub": "Elfos Negros", "uv": Vector2(0.78, 0.24), "cor": Color(0.62, 0.34, 0.92)},
	{"titulo": "Skullcrag Wastes", "sub": "Terras dos Ogros", "uv": Vector2(0.62, 0.24), "cor": Color(0.78, 0.52, 0.25)},
	{"titulo": "Stonehelm Peaks", "sub": "Montanhas + Anoes", "uv": Vector2(0.22, 0.24), "cor": Color(0.68, 0.68, 0.74)},
	{"titulo": "Cindermaw Hollow", "sub": "Caverna + Ruinas Dragoes", "uv": Vector2(0.50, 0.12), "cor": Color(0.95, 0.42, 0.18)},
	{"titulo": "Land Deed I", "sub": "Terreno Seguro (Base)", "uv": Vector2(0.66, 0.78), "cor": Color(0.32, 0.90, 0.52)},
	{"titulo": "Land Deed II", "sub": "Terreno Seguro (Base)", "uv": Vector2(0.86, 0.40), "cor": Color(0.32, 0.90, 0.52)},
	{"titulo": "Land Deed III", "sub": "Terreno Seguro (Base)", "uv": Vector2(0.14, 0.40), "cor": Color(0.32, 0.90, 0.52)},
]

func _ready() -> void:
	visible = false

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_M:
		visible = not visible
		queue_redraw()
		accept_event()

func _draw() -> void:
	if not visible:
		return
	var area := Rect2(size * 0.12, size * 0.76)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.05, 0.07, 0.65), true)
	draw_rect(area, Color(0.16, 0.14, 0.11, 0.96), true)
	draw_rect(area, Color(0.78, 0.65, 0.38, 1.0), false, 3.0)
	var fonte := ThemeDB.fallback_font
	for m in marcadores:
		var pt := area.position + area.size * m["uv"]
		draw_circle(pt, 8.0, m["cor"])
		draw_circle(pt, 8.0, Color.BLACK, false, 1.5)
		draw_string(fonte, pt + Vector2(12, 4), "%s [%s]" % [m["titulo"], m["sub"]], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.96, 0.94, 0.88))
