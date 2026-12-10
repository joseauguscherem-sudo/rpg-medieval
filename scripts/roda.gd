class_name Roda
extends Control
## Roda de habilidades no canto: quatro em volta e a ult no meio.
## As que ainda não existem aparecem apagadas.

const RAIO := 31.0
const RAIO_ULT := 37.0
const DIST := 74.0
const OURO := Color(0.93, 0.78, 0.38)
const CLARO := Color(0.88, 1.0, 0.7)
const APAGADO := Color(0.55, 0.55, 0.55)

var jogador: Jogador


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if jogador.sem_arma or jogador.em_menu:
		return
	var c := size / 2.0
	draw_circle(c, DIST + RAIO + 7.0, Color(0.03, 0.05, 0.03, 0.4))
	draw_arc(c, DIST, 0, TAU, 64, Color(OURO, 0.35), 2.0, true)
	if jogador.arma != "arco":
		var tempos: Array = CombateArmas.RECARGAS[jogador.arma]
		var posicoes := [Vector2(0, -DIST), Vector2(-DIST, 0), Vector2(DIST, 0)]
		for n in tempos.size():
			_casa_arma(c + posicoes[n], RAIO, ["Q", "E", "F"][n], n,
				jogador.combate_arma.recargas[n], tempos[n])
		var recarga_mob := 27.0 if jogador.arma == "cajado" else (7.0 if jogador.arma == "adaga" else jogador.classe.dash_recarga)
		_casa_arma(c + Vector2(0, DIST), RAIO, "Shift", 4, jogador.recarga_dash, recarga_mob)
		if jogador.nuvem != null:
			_texto(c + Vector2(0, DIST - 14), "%ds" % ceili(jogador.nuvem.tempo), 14, Color("#a4daf5"))
		_casa_arma(c, RAIO_ULT, "R", 3, 0.0, 1.0)
		var tinta: Color = CombateArmas.CORES[jogador.arma]
		draw_arc(c, RAIO_ULT + 4.0, -PI / 2.0, -PI / 2.0 + maxf(0.01, TAU * jogador.foco), 42, tinta, 4.0, true)
		_travas(c)
		return
	_casa(c + Vector2(0, -DIST), RAIO, "Q", "prender", jogador.recarga_prender, Jogador.PRENDER_RECARGA, true)
	_casa(c + Vector2(-DIST, 0), RAIO, "E", "carregada", jogador.recarga_carregada, Jogador.CARGA_RECARGA, true)
	_casa(c + Vector2(DIST, 0), RAIO, "F", "veneno", jogador.recarga_veneno, Jogador.VENENO_RECARGA, true)
	_casa(c + Vector2(0, DIST), RAIO, "Shift", "rolar", jogador.recarga_dash, jogador.classe.dash_recarga, true)
	_casa(c, RAIO_ULT, "R", "chuva", 1.0 - jogador.foco, 1.0, true)
	# a barra de foco enche em volta da ult
	draw_arc(c, RAIO_ULT + 5.0, -PI / 2.0, -PI / 2.0 + TAU * jogador.foco, 48, Color(0.45, 0.9, 1.0), 4.0, true)
	_travas(c)


## Cobre as habilidades que a arma ainda não liberou.
func _travas(c: Vector2) -> void:
	var casas := {"prender": Vector2(0, -DIST), "especial": Vector2(-DIST, 0), "veneno": Vector2(DIST, 0), "chuva": Vector2.ZERO}
	for tecla in casas:
		if jogador.liberada(tecla):
			continue
		var p: Vector2 = c + casas[tecla]
		draw_circle(p, RAIO_ULT if tecla == "chuva" else RAIO, Color(0.02, 0.02, 0.02, 0.82))
		_texto(p + Vector2(0, 5), "nv %d" % Jogador.LIBERA[tecla], 15, Color(0.75, 0.72, 0.62))


func _casa_arma(p: Vector2, r: float, tecla: String, id: int, recarga: float, total: float) -> void:
	var lado := r * 1.72
	var onde := Rect2(p - Vector2.ONE * lado / 2, Vector2.ONE * lado)
	var fora: Color = CombateArmas.CORES[jogador.arma]
	draw_circle(p, r, Color("#111820"))
	draw_texture_rect(ArmasIniciais.icone(jogador.arma, id), onde, false,
		Color(0.53, 0.53, 0.53) if recarga > 0.0 else Color.WHITE)
	if recarga > 0.0:
		draw_arc(p, r - 4.0, -PI / 2.0, -PI / 2.0 + maxf(0.02, TAU * recarga / total), 32, Color(fora, 0.76), 2.0, true)
		_texto(p + Vector2(0, -14), "%.1f" % recarga, 12, fora)
	draw_arc(p, r, 0, TAU, 40, Color(fora, 0.74), 2.0, true)
	var canto := p + Vector2(0, r - 1.5)
	var meia := 18.0 if tecla == "Shift" else 10.0
	draw_rect(Rect2(canto - Vector2(meia, 8), Vector2(meia * 2.0, 18)), Color("#13191e"))
	_texto(canto + Vector2(0, 5), tecla, 13, Color.WHITE)


func _casa(p: Vector2, r: float, tecla: String, icone: String, recarga: float, total: float, tem: bool) -> void:
	var pronta := tem and recarga <= 0.0
	var cor := CLARO if pronta else APAGADO
	draw_circle(p, r, Color(0.09, 0.15, 0.1, 0.95) if tem else Color(0.1, 0.1, 0.1, 0.8))
	_icone(p, r * 0.58, icone, cor)
	if tem and recarga > 0.0:
		# fatia escura que vai sumindo com a recarga
		var fatia := PackedVector2Array([p])
		var parte := clampf(recarga / total, 0.0, 0.999)
		for i in 25:
			var a := -PI / 2.0 - TAU * parte * (1.0 - i / 24.0)
			fatia.append(p + Vector2(cos(a), sin(a)) * r)
		if parte > 0.02:
			draw_colored_polygon(fatia, Color(0, 0, 0, 0.62))
		_texto(p + Vector2(0, 6), ("%d%%" % int((1.0 - recarga) * 100.0)) if total == 1.0 else "%.1f" % recarga, 17, Color.WHITE)
	draw_arc(p, r, 0, TAU, 48, OURO if pronta else Color(0.35, 0.33, 0.26), 3.0 if r > RAIO else 2.5, true)
	# a tecla numa plaquinha no canto de baixo da casa
	var canto := p + Vector2(r, r) * 0.74
	var meia := 9.0 if tecla.length() == 1 else 19.0
	draw_rect(Rect2(canto - Vector2(meia, 8), Vector2(meia * 2.0, 17)), Color(0.02, 0.03, 0.02, 0.92))
	_texto(canto + Vector2(0, 5), tecla, 13, Color.WHITE if tem else APAGADO)


func _texto(onde: Vector2, texto: String, tamanho: int, cor: Color) -> void:
	var fonte := get_theme_default_font()
	var meio := fonte.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho).x / 2.0
	var pos := onde - Vector2(meio, 0)
	draw_string_outline(fonte, pos, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, 5, Color.BLACK)
	draw_string(fonte, pos, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, cor)


func _flecha(de: Vector2, para: Vector2, cor: Color, grossura: float) -> void:
	var d := (para - de).normalized()
	var lado := d.orthogonal()
	var ponta := grossura * 2.6
	draw_line(de, para - d * ponta * 0.6, cor, grossura, true)
	draw_colored_polygon(PackedVector2Array([para, para - d * ponta + lado * ponta * 0.6, para - d * ponta - lado * ponta * 0.6]), cor)
	for s in [1.0, -1.0]:                                   # penas
		draw_line(de + d * grossura * 1.5, de - d * grossura * 0.6 + lado * s * grossura * 1.7, cor, grossura * 0.7, true)


func _icone(p: Vector2, r: float, qual: String, cor: Color) -> void:
	match qual:
		"prender":
			for lado in [-1.0, 1.0]:
				draw_polyline(PackedVector2Array([p + Vector2(lado * r, r * 0.85), p + Vector2(lado * r * 0.15, r * 0.35), p + Vector2(lado * r * 0.6, -r * 0.05), p + Vector2(lado * r * 0.1, -r * 0.4)]), cor, 3.0, true)
			_flecha(p + Vector2(0, -r * 0.95), p + Vector2(0, r * 0.8), cor, 2.4)
		"veneno":
			draw_circle(p + Vector2(0, r * 0.2), r * 0.62, Color(0.4, 0.85, 0.3, cor.a if cor != APAGADO else 0.35))
			draw_rect(Rect2(p + Vector2(-r * 0.22, -r * 0.9), Vector2(r * 0.44, r * 0.55)), cor)
			draw_arc(p + Vector2(0, r * 0.2), r * 0.62, 0, TAU, 24, cor, 2.0, true)
		"carregada":
			draw_arc(p, r * 0.95, 0, TAU, 32, Color(cor, 0.35), 3.0, true)
			_flecha(p + Vector2(-r, r) * 0.72, p + Vector2(r, -r) * 0.78, cor, 3.6)
		"rolar":
			draw_arc(p, r * 0.78, -PI * 0.2, PI * 1.45, 32, cor, 3.4, true)
			var fim := p + Vector2(cos(PI * 1.45), sin(PI * 1.45)) * r * 0.78
			var t := Vector2(-sin(PI * 1.45), cos(PI * 1.45))
			var n := t.orthogonal()
			draw_colored_polygon(PackedVector2Array([fim + t * 9.0, fim + n * 6.5, fim - n * 6.5]), cor)
		"chuva":
			for o in [Vector2(-0.62, -0.15), Vector2(0.0, 0.1), Vector2(0.62, -0.15)]:
				_flecha(p + o * r + Vector2(-r * 0.22, -r * 0.75), p + o * r + Vector2(r * 0.12, r * 0.55), cor, 2.2)
		_:
			_texto(p + Vector2(0, 9), "?", 26, cor)

