class_name Roda
extends Control
## Barra de habilidades embaixo, no meio: Q, E, F, R e o Shift.

const LADO := 52.0
const LADO_MENOR := 44.0
const LADO_PODER := 40.0
const VAO := 8.0
const APAGADO := Color(0.55, 0.55, 0.55)
const CLARO := Color(0.95, 0.9, 0.72)

var jogador: Jogador
var escondida := false          # o mapa grande está aberto


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if jogador.sem_arma or jogador.em_menu or escondida:
		return
	var arco := jogador.arco_classico()
	var tinta: Color = Estilo.FOCO if arco else jogador.combate_arma.cor()
	var x := 0.0
	for i in 5:
		var lado := LADO if i < 4 else LADO_MENOR
		var casa := Rect2(x, LADO - lado, lado, lado)
		x += lado + VAO
		_casa(casa, i, tinta, arco)
	x += 12.0                                      # as três dos acessórios: Z, X, V
	for k in 3:
		_poder(Rect2(x, LADO - LADO_PODER, LADO_PODER, LADO_PODER), k)
		x += LADO_PODER + VAO - 2.0


func _casa(casa: Rect2, i: int, tinta: Color, arco: bool) -> void:
	var meio := casa.get_center()
	var tecla: String = ["Q", "E", "F", "R", "Shift"][i]
	var id: String = ["prender", "especial", "veneno", "chuva", ""][i]
	var trancada := id != "" and not jogador.liberada(id)
	var recarga := 0.0
	var total := 1.0
	if arco:
		recarga = [jogador.recarga_prender, jogador.recarga_carregada, jogador.recarga_veneno, 0.0, jogador.recarga_dash][i]
		total = [Jogador.PRENDER_RECARGA, Jogador.CARGA_RECARGA, Jogador.VENENO_RECARGA, 1.0, jogador.classe.dash_recarga][i]
	elif i < 3:
		recarga = jogador.combate_arma.recargas[i]
		total = jogador.combate_arma.recarga_total(i)
	elif i == 4:
		recarga = jogador.recarga_dash
		total = jogador.combate_arma.recarga_do_shift()
		if total < 0.0:
			total = 27.0 if jogador.arma == "cajado" else (7.0 if jogador.arma == "adaga" else jogador.classe.dash_recarga)

	var pronta := not trancada and recarga <= 0.0 and (i != 3 or jogador.foco >= 1.0)
	draw_style_box(Estilo.caixa(Estilo.PAINEL, tinta if pronta else Color(Estilo.LINHA, 0.55), 4, 2 if pronta else 1), casa)
	# a ultimate enche de baixo pra cima
	if i == 3 and not trancada and jogador.foco < 1.0:
		var alto := (casa.size.y - 4.0) * jogador.foco
		draw_rect(Rect2(casa.position.x + 2.0, casa.end.y - 2.0 - alto, casa.size.x - 4.0, alto), Color(tinta, 0.28))
	if arco:
		var desenho: String = ["prender", "carregada", "veneno", "chuva", "rolar"][i]
		_icone(meio, casa.size.x * 0.3, desenho, CLARO if pronta else APAGADO)
	else:
		draw_texture_rect(jogador.icone_habilidade(i), casa.grow(-2.0), false,
			Color.WHITE if pronta else Color(0.5, 0.5, 0.5))
	if trancada:
		draw_rect(casa.grow(-2.0), Color(0, 0, 0, 0.72))
		_texto(meio + Vector2(0, 5), "Tab", 13, Estilo.FRACO)
	elif recarga > 0.0:
		var parte := clampf(recarga / total, 0.0, 1.0)
		draw_rect(Rect2(casa.position.x + 2.0, casa.position.y + 2.0, casa.size.x - 4.0, (casa.size.y - 4.0) * parte), Color(0, 0, 0, 0.62))
		_texto(meio + Vector2(0, 6), "%.0f" % ceilf(recarga), 17, Estilo.TEXTO)
	if i == 4 and jogador.nuvem != null:
		_texto(meio + Vector2(0, 5), "%d" % ceili(jogador.nuvem.tempo), 15, Color("#bfe4f5"))
	# a tecla embaixo da casa
	_texto(Vector2(meio.x, casa.end.y + 13.0), tecla, 11, Estilo.FRACO)


## Casa da habilidade de um acessório: vazia sem peça, colorida com a cor do poder quando há.
func _poder(casa: Rect2, k: int) -> void:
	var meio := casa.get_center()
	var peca: Dictionary = jogador.equipamento.get(Poderes.ESPACOS[k], {})
	var id := Poderes.da_peca(peca) if not peca.is_empty() else ""
	var tecla: String = Poderes.TECLAS[k]
	if id.is_empty():
		draw_style_box(Estilo.caixa(Color(Estilo.PAINEL, 0.55), Color(Estilo.LINHA, 0.3), 4, 1), casa)
		_texto(meio + Vector2(0, 5), "–", 15, Color(Estilo.FRACO, 0.5))
		_texto(Vector2(meio.x, casa.end.y + 13.0), tecla, 11, Color(Estilo.FRACO, 0.6))
		return
	var cor: Color = Poderes.TODOS[id]["cor"]
	var recarga: float = jogador.recarga_poder[k]
	var pronta := recarga <= 0.0
	draw_style_box(Estilo.caixa(Estilo.PAINEL, cor if pronta else Color(Estilo.LINHA, 0.55), 4, 2 if pronta else 1), casa)
	draw_circle(meio, casa.size.x * 0.27, Color(cor, 0.9 if pronta else 0.35))
	draw_arc(meio, casa.size.x * 0.27, 0, TAU, 20, Color(1, 1, 1, 0.5 if pronta else 0.2), 1.5, true)
	_texto(meio + Vector2(0, 5), String(Poderes.TODOS[id]["nome"]).substr(0, 1), 15, Color(0.08, 0.07, 0.05) if pronta else Estilo.FRACO)
	if recarga > 0.0:
		var total: float = Poderes.recarga(id, peca)
		draw_rect(Rect2(casa.position.x + 2.0, casa.position.y + 2.0, casa.size.x - 4.0, (casa.size.y - 4.0) * clampf(recarga / total, 0.0, 1.0)), Color(0, 0, 0, 0.62))
		_texto(meio + Vector2(0, 6), "%.0f" % ceilf(recarga), 15, Estilo.TEXTO)
	_texto(Vector2(meio.x, casa.end.y + 13.0), tecla, 11, Estilo.FRACO)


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

