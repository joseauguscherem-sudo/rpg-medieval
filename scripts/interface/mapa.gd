class_name Mapa
extends Control
## Minimapa (canto) e mapa grande (tecla M): um pergaminho redondo desenhado a partir do próprio
## relevo. Só aparecem os nomes dos lugares. Norte sempre pra cima.

const PAPEL := Color(0.87, 0.79, 0.6)
const TINTA := Color(0.28, 0.19, 0.1)
const ESTRADA := Color(0.45, 0.28, 0.14)
const AGUA := Color(0.36, 0.55, 0.6)
const ALCANCE_DO_PEQUENO := 160.0      # metros de lado a lado no minimapa
## Nomes no mapa grande: id → [nome, deslocamento em pixels, tamanho]
const NOMES := {
	"oakhaven": ["OAKHAVEN", Vector2(0, 24), 17], "ironford": ["Ironford", Vector2(0, 20), 15],
	"mistwatch": ["Mistwatch", Vector2(6, 20), 15], "anoes": ["Montanhas dos Anões", Vector2(0, -8), 14],
	"floresta": ["Floresta dos Lobos", Vector2(0, 8), 15], "lago": ["Lago das Brumas", Vector2(8, -24), 12],
	"campos": ["Campos de Oakhaven", Vector2(0, 10), 12], "bandidos": ["Acampamento dos Corvos", Vector2(0, 22), 12],
	"sombrio": ["Floresta Mal-Assombrada", Vector2(0, -6), 15], "ogros": ["Ermo dos Ogros", Vector2(-10, 20), 14],
	"fogo": ["Montanha do Dragão de Fogo", Vector2(0, 34), 15], "gelo": ["Picos Gelados", Vector2(0, 28), 15],
	"tempestade": ["Planalto das Tempestades", Vector2(0, 28), 14], "veneno": ["Charco Venenoso", Vector2(14, 26), 14],
}

var jogador: Jogador
var floresta: Floresta
## Mapa grande: mostra o mundo todo. Pequeno: segue o jogador.
var grande := false

static var _pergaminho: ImageTexture
var _relogio := 0.0
var _escala := 1.0
var _foco := Vector2.ZERO
var _centro := Vector2.ZERO
var _raio := 80.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR


func _process(delta: float) -> void:
	_relogio += delta
	if visible and _relogio > (0.2 if grande else 0.06):
		_relogio = 0.0
		queue_redraw()


## O desenho do relevo, feito uma vez por partida.
static func pergaminho() -> Texture2D:
	if _pergaminho:
		return _pergaminho
	var n := Relevo.pontos_por_lado()
	var alturas := Relevo.grade()
	var cores := Terreno.cores_da_grade()
	var canto := Relevo.CENTRO - Vector2(Relevo.LADO, Relevo.LADO)
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	var lago_c: Vector2 = Relevo.LUGARES["lago"]["c"]
	var charco_c: Vector2 = Relevo.LUGARES["veneno"]["c"]
	var pantano_c: Vector2 = Relevo.LUGARES["pantano"]["c"]
	for j in n:
		for i in n:
			var k := j * n + i
			var h := alturas[k]
			var p := canto + Vector2(i, j) * Relevo.PASSO
			var cor := cores[k].lerp(PAPEL, 0.4)
			# sombra do relevo, com a luz vindo do noroeste
			var dx := alturas[j * n + mini(i + 1, n - 1)] - alturas[j * n + maxi(i - 1, 0)]
			var dz := alturas[mini(j + 1, n - 1) * n + i] - alturas[maxi(j - 1, 0) * n + i]
			var luz := clampf(1.0 - (dx + dz) * 0.05, 0.58, 1.32)
			cor = Color(cor.r * luz, cor.g * luz, cor.b * luz)
			if (h < Relevo.AGUA_DO_LAGO and p.distance_to(lago_c) < 130.0) or (h < Relevo.AGUA_DO_PANTANO - 0.1 and p.distance_to(pantano_c) < 62.0):
				cor = AGUA.lerp(PAPEL, 0.12)
			elif h < Relevo.AGUA_DO_VENENO - 0.1 and p.distance_to(charco_c) < 112.0:
				cor = Color(0.46, 0.66, 0.2)
			for poca: Array in Terreno.LAVAS:
				if p.distance_to(poca[0]) < poca[1]:
					cor = Color(0.92, 0.42, 0.1)
			img.set_pixel(i, j, cor)
	_pergaminho = ImageTexture.create_from_image(img)
	return _pergaminho


func _p(x: float, z: float) -> Vector2:
	return _centro + (Vector2(x, z) - _foco) * _escala


func _dentro(q: Vector2, folga := 0.0) -> bool:
	return q.distance_to(_centro) < _raio - folga


func _draw() -> void:
	if jogador == null:
		return
	_centro = size / 2.0
	_raio = minf(size.x, size.y) / 2.0 - 5.0
	_escala = _raio / (Relevo.RAIO + 48.0) if grande else _raio * 2.0 / ALCANCE_DO_PEQUENO
	_foco = Relevo.CENTRO if grande else Vector2(jogador.global_position.x, jogador.global_position.z)
	_fundo()
	_estradas()
	_construcoes()
	if grande:
		_matas()
		_montanhas()
		_nomes()
	_sinais_de_missao()
	_seta_do_jogador()
	_moldura()


## O disco com o pedaço do pergaminho que está à vista.
func _fundo() -> void:
	var textura := pergaminho()
	var canto := Relevo.CENTRO - Vector2(Relevo.LADO, Relevo.LADO)
	var pontos := PackedVector2Array()
	var uvs := PackedVector2Array()
	for i in 96:
		var q := _centro + Vector2.from_angle(TAU * i / 96.0) * _raio
		pontos.append(q)
		var mundo := _foco + (q - _centro) / _escala
		uvs.append((mundo - canto) / (Relevo.LADO * 2.0))
	draw_colored_polygon(pontos, Color.WHITE, uvs, textura)


func _estradas() -> void:
	for e: Dictionary in Relevo.ESTRADAS:
		var pontos: Array = e["p"]
		for i in pontos.size() - 1:
			var a := _p(pontos[i][0], pontos[i][2])
			var b := _p(pontos[i + 1][0], pontos[i + 1][2])
			if grande:
				draw_dashed_line(a, b, ESTRADA, 2.0, 6.0, true)
				continue
			var largura := maxf(1.5, e["w"] * _escala)
			for k in 8:                                  # em pedaços, pra não passar da moldura
				var q0 := a.lerp(b, k / 8.0)
				var q1 := a.lerp(b, (k + 1) / 8.0)
				if _dentro(q0) and _dentro(q1):
					draw_line(q0, q1, ESTRADA, largura, true)


func _construcoes() -> void:
	for no: Node3D in get_tree().get_nodes_in_group("mapa"):
		var centro := Vector2(no.global_position.x, no.global_position.z)
		var q := _p(centro.x, centro.y)
		var tam: Vector2 = no.get_meta("mapa_tam") * 0.5
		if not _dentro(q, tam.length() * _escala):
			continue
		var tinta: Color = no.get_meta("mapa_cor")
		if grande:
			draw_rect(Rect2(q - Vector2.ONE * 1.4, Vector2.ONE * 2.8), tinta.darkened(0.35))
			continue
		var giro: float = -no.global_rotation.y
		var cantos := PackedVector2Array()
		for c in [Vector2(-tam.x, -tam.y), Vector2(tam.x, -tam.y), Vector2(tam.x, tam.y), Vector2(-tam.x, tam.y)]:
			var w := centro + (c as Vector2).rotated(giro)
			cantos.append(_p(w.x, w.y))
		draw_colored_polygon(cantos, tinta)
		cantos.append(cantos[0])
		draw_polyline(cantos, TINTA, 1.0, true)


## Arvorezinhas desenhadas onde há mata fechada.
func _matas() -> void:
	var i := 0
	for celula: Vector2i in Vegetacao.troncos:
		for t: Vector2 in Vegetacao.troncos[celula]:
			i += 1
			if i % 13 != 0 or t.distance_to(Relevo.CENTRO) > 548.0:
				continue
			var onde := Relevo.bioma(t.x, t.y)
			if onde != "floresta" and onde != "sombrio":
				continue
			var q := _p(t.x, t.y)
			var cor := Color(0.2, 0.33, 0.18) if onde == "floresta" else Color(0.27, 0.16, 0.36)
			var copa := PackedVector2Array([q + Vector2(0, -4.6), q + Vector2(3.0, 1.6), q + Vector2(-3.0, 1.6)])
			draw_colored_polygon(copa, cor)
			draw_line(q + Vector2(0, 1.6), q + Vector2(0, 3.4), TINTA, 1.0)


func _pico(q: Vector2, alto: float, cor: Color, neve := false) -> void:
	var base := alto * 0.78
	var forma := PackedVector2Array([q + Vector2(-base, alto * 0.4), q + Vector2(0, -alto * 0.7), q + Vector2(base, alto * 0.4)])
	draw_colored_polygon(forma, cor)
	draw_colored_polygon(PackedVector2Array([q + Vector2(0, -alto * 0.7), q + Vector2(base, alto * 0.4), q + Vector2(base * 0.25, alto * 0.4)]), cor.darkened(0.28))
	if neve:
		draw_colored_polygon(PackedVector2Array([q + Vector2(0, -alto * 0.7), q + Vector2(alto * 0.28, -alto * 0.28),
			q + Vector2(0, -alto * 0.38), q + Vector2(-alto * 0.28, -alto * 0.28)]), Color(0.97, 0.98, 1.0))
	forma.append(forma[0])
	draw_polyline(forma, TINTA, 1.0, true)


func _montanhas() -> void:
	var rocha := Color(0.55, 0.47, 0.37)
	# a serra que fecha o mundo
	for i in 74:
		var a := TAU * i / 74.0
		var r := Relevo.RAIO - 8.0 + 22.0 * sin(i * 2.7)
		var q := _p(Relevo.CENTRO.x + sin(a) * r, Relevo.CENTRO.y - cos(a) * r)
		_pico(q, 9.0 + 4.0 * absf(sin(i * 1.9)), rocha, i % 3 == 0)
	var anoes: Vector2 = Relevo.LUGARES["anoes"]["c"]
	for d: Array in [[Vector2(-10, -14), 24.0], [Vector2(-58, 8), 15.0], [Vector2(30, -54), 14.0]]:
		_pico(_p(anoes.x + d[0].x, anoes.y + d[0].y), d[1], rocha, true)
	var gelo: Vector2 = Relevo.LUGARES["gelo"]["c"]
	for d: Array in [[Vector2(-62, -18), 17.0], [Vector2(58, -36), 15.0], [Vector2(-40, 58), 13.0], [Vector2(54, 44), 16.0]]:
		_pico(_p(gelo.x + d[0].x, gelo.y + d[0].y), d[1], Color(0.7, 0.78, 0.88), true)
	var fogo: Vector2 = Relevo.LUGARES["fogo"]["c"]
	var v := _p(fogo.x, fogo.y)
	var cone := PackedVector2Array([v + Vector2(-30, 17), v + Vector2(-9, -17), v + Vector2(9, -17), v + Vector2(30, 17)])
	draw_colored_polygon(cone, Color(0.3, 0.22, 0.2))
	cone.append(cone[0])
	draw_polyline(cone, TINTA, 1.4, true)
	draw_colored_polygon(PackedVector2Array([v + Vector2(-9, -17), v + Vector2(-4, -9), v + Vector2(0, -13), v + Vector2(5, -6), v + Vector2(9, -17)]), Color(0.95, 0.42, 0.08))
	for k in 4:
		draw_circle(v + Vector2(k * 3.5, -23.0 - k * 6.0), 4.0 + k * 1.6, Color(0.35, 0.3, 0.3, 0.55 - k * 0.1))
	var ceu: Vector2 = Relevo.LUGARES["tempestade"]["c"]
	var t := _p(ceu.x, ceu.y)
	var mesa := PackedVector2Array([t + Vector2(-23, 14), t + Vector2(-15, -7), t + Vector2(15, -7), t + Vector2(23, 14)])
	draw_colored_polygon(mesa, Color(0.5, 0.5, 0.58))
	mesa.append(mesa[0])
	draw_polyline(mesa, TINTA, 1.2, true)
	draw_polyline(PackedVector2Array([t + Vector2(3, -26), t + Vector2(-3, -15), t + Vector2(3, -15), t + Vector2(-2, -6)]), Color(0.98, 0.8, 0.15), 2.5, true)


func _nomes() -> void:
	var fonte := get_theme_default_font()
	for id: String in NOMES:
		var c: Vector2 = Relevo.LUGARES[id]["c"]
		var dados: Array = NOMES[id]
		_texto(fonte, _p(c.x, c.y) + dados[1], dados[0], dados[2])
	if Floresta.toca_descoberta:
		draw_circle(_p(Relevo.TOCA.x, Relevo.TOCA.y), 3.5, Color(0.2, 0.17, 0.2))
		_texto(fonte, _p(Relevo.TOCA.x, Relevo.TOCA.y) + Vector2(0, -8), "Toca", 12)


## "!" onde tem missão nova e "?" onde dá pra entregar.
func _sinais_de_missao() -> void:
	var fonte := get_theme_default_font()
	for id: String in Povo.GENTE:
		var sinal: String = Povo.sinais.get(id, "")
		if sinal != "!" and sinal != "?":
			continue
		var pos: Vector3 = Povo.GENTE[id]["pos"]
		var q := _p(pos.x, pos.z)
		if not _dentro(q, 9.0):
			continue
		draw_circle(q, 7.0, Color("#e8b020"), true, -1.0, true)
		draw_circle(q, 7.0, TINTA, false, 1.3, true)
		var larg := fonte.get_string_size(sinal, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
		draw_string(fonte, q + Vector2(-larg / 2.0, 4.6), sinal, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, TINTA)


## Ponta de flecha com contorno.
func _seta_do_jogador() -> void:
	var aqui := _p(jogador.global_position.x, jogador.global_position.z)
	if not _dentro(aqui):
		return
	var a := deg_to_rad(jogador.rumo())
	var frente := Vector2(sin(a), -cos(a))
	var lado := Vector2(-frente.y, frente.x)
	var seta := PackedVector2Array([aqui + frente * 10.0, aqui - frente * 7.0 + lado * 7.0, aqui - frente * 3.0, aqui - frente * 7.0 - lado * 7.0])
	draw_colored_polygon(seta, Color(0.85, 0.16, 0.1))
	seta.append(seta[0])
	draw_polyline(seta, Color(1, 0.97, 0.88), 1.6, true)


func _moldura() -> void:
	draw_circle(_centro, _raio + 1.0, TINTA, false, 4.0, true)
	draw_circle(_centro, _raio - 5.0, Color(TINTA.r, TINTA.g, TINTA.b, 0.5), false, 1.2, true)
	var fonte := get_theme_default_font()
	var norte := _centro + Vector2(0, -_raio + 14.0)
	draw_colored_polygon(PackedVector2Array([norte + Vector2(0, -13), norte + Vector2(6, 2), norte + Vector2(-6, 2)]), Color(0.75, 0.16, 0.1))
	_texto(fonte, norte + Vector2(0, 16), "N", 14)


func _texto(fonte: Font, onde: Vector2, texto: String, tamanho: int) -> void:
	var larg := fonte.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho).x
	var p := onde - Vector2(larg / 2.0, 0)
	draw_string_outline(fonte, p, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, 6, Color(0.96, 0.9, 0.74, 0.92))
	draw_string(fonte, p, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, TINTA)
