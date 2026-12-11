class_name Bussola
extends Control
## Bússola no alto da tela, com a direção da caverna.

const PONTOS := {0: "N", 45: "NE", 90: "L", 135: "SE", 180: "S", 225: "SO", 270: "O", 315: "NO"}

var jogador: Jogador


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(_delta: float) -> void:
	queue_redraw()


func _x_de(angulo: float) -> float:
	var d := wrapf(angulo - jogador.rumo(), -180.0, 180.0)
	return size.x / 2.0 + d * (size.x / 180.0)


func _draw() -> void:
	if jogador == null:
		return
	var fonte := get_theme_default_font()
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.4))
	for a in PONTOS:
		var x := _x_de(a)
		if x < 10.0 or x > size.x - 10.0:
			continue
		var texto: String = PONTOS[a]
		var principal := texto.length() == 1
		var cor := Color(1.0, 0.45, 0.35) if texto == "N" else (Color.WHITE if principal else Color(0.75, 0.75, 0.75))
		draw_string(fonte, Vector2(x - 20, 19), texto, HORIZONTAL_ALIGNMENT_CENTER, 40, 18 if principal else 13, cor)
	# marcador da caverna: só depois que ela foi achada
	var para := Floresta.CAVERNA - jogador.global_position
	if Vector2(para.x, para.z).length() < 34.0:
		Floresta.toca_descoberta = true
	if not Floresta.toca_descoberta:
		draw_line(Vector2(size.x / 2.0, 0), Vector2(size.x / 2.0, 5), Color(1.0, 0.85, 0.4), 2.0)
		return
	var rumo_caverna := fposmod(rad_to_deg(atan2(para.x, -para.z)), 360.0)
	var xc := clampf(_x_de(rumo_caverna), 8.0, size.x - 8.0)
	draw_colored_polygon(PackedVector2Array([Vector2(xc - 6, size.y), Vector2(xc + 6, size.y), Vector2(xc, size.y - 8)]),
		Color(1.0, 0.3, 0.2))
	draw_string_outline(fonte, Vector2(xc - 60, size.y + 14), "Caverna %d m" % roundi(Vector2(para.x, para.z).length()),
		HORIZONTAL_ALIGNMENT_CENTER, 120, 12, 4, Color.BLACK)
	draw_string(fonte, Vector2(xc - 60, size.y + 14), "Caverna %d m" % roundi(Vector2(para.x, para.z).length()),
		HORIZONTAL_ALIGNMENT_CENTER, 120, 12, Color(1.0, 0.8, 0.7))
	draw_line(Vector2(size.x / 2.0, 0), Vector2(size.x / 2.0, 5), Color(1.0, 0.85, 0.4), 2.0)
