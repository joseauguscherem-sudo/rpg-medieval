class_name Mapa
extends Control
## Minimapa (canto) e mapa grande (tecla M), desenhado como um pergaminho.
## Norte sempre pra cima. Os lobos não aparecem: só a toca deles na caverna.

const PAPEL := Color(0.87, 0.79, 0.6)
const TINTA := Color(0.28, 0.19, 0.1)
const MATA := Color(0.5, 0.6, 0.33, 0.75)
const ARVORE := Color(0.27, 0.42, 0.22)
const ESTRADA := Color(0.96, 0.9, 0.74)

var jogador: Jogador
var floresta: Floresta
## Mapa grande: mostra o mundo todo. Pequeno: segue o jogador.
var grande := false

var _relogio := 0.0
var _escala := 1.0
var _foco := Vector2.ZERO


func _ready() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	_relogio += delta
	if visible and _relogio > (0.2 if grande else 0.05):      # o mapa grande é pesado de desenhar
		_relogio = 0.0
		queue_redraw()


func _p(x: float, z: float) -> Vector2:
	return size / 2.0 + (Vector2(x, z) - _foco) * _escala


func _draw() -> void:
	if jogador == null:
		return
	_escala = minf(size.x / 610.0, size.y / 750.0) if grande else size.x / 76.0
	_foco = Vector2(0, -301) if grande else Vector2(jogador.global_position.x, jogador.global_position.z)
	var tudo := Rect2(Vector2.ZERO, size)

	draw_rect(tudo, PAPEL)
	# manchas do papel
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for i in 60:
		var q := _p(rng.randf_range(-290, 290), rng.randf_range(-660, 55))
		draw_circle(q, rng.randf_range(2.0, 9.0) * _escala, Color(0.62, 0.5, 0.3, 0.06), true, -1.0, true)

	_regioes()
	_mata(tudo)
	_cidade()
	_pantano()
	_acampamento()
	if Floresta.toca_descoberta:
		_caverna()

	_sinais_de_missao()

	# jogador: ponta de flecha com contorno
	var aqui := _p(jogador.global_position.x, jogador.global_position.z)
	var a := deg_to_rad(jogador.rumo())
	var frente := Vector2(sin(a), -cos(a))
	var lado := Vector2(-frente.y, frente.x)
	var seta := PackedVector2Array([aqui + frente * 10.0, aqui - frente * 7.0 + lado * 7.0,
		aqui - frente * 3.0, aqui - frente * 7.0 - lado * 7.0])
	draw_colored_polygon(seta, Color(0.85, 0.16, 0.1))
	seta.append(seta[0])
	draw_polyline(seta, Color(1, 0.97, 0.88), 1.6, true)

	var fonte := get_theme_default_font()
	if grande:
		_texto(fonte, _p(0, 36), "OAKHAVEN", 15)
		_texto(fonte, _p(-48, -135), "Floresta dos Lobos", 14)
		_texto(fonte, _p(-40, -305), "Mata Funda", 16)
		if Floresta.toca_descoberta:
			_texto(fonte, _p(Floresta.CAVERNA.x - 10, Floresta.CAVERNA.z - 22), "Toca", 15)

	# rosa dos ventos
	var r := Vector2(size.x / 2.0, 18.0) if not grande else Vector2(size.x - 44.0, 46.0)
	if grande:
		draw_circle(r, 24.0, Color(0.95, 0.89, 0.72), true, -1.0, true)
		draw_circle(r, 24.0, TINTA, false, 1.5, true)
		draw_colored_polygon(PackedVector2Array([r + Vector2(0, -20), r + Vector2(6, 0), r + Vector2(-6, 0)]), Color(0.75, 0.16, 0.1))
		draw_colored_polygon(PackedVector2Array([r + Vector2(0, 20), r + Vector2(6, 0), r + Vector2(-6, 0)]), TINTA)
		_texto(fonte, r + Vector2(0, -26), "N", 15)
	else:
		_texto(fonte, r, "N", 15)

	# moldura dupla
	draw_rect(tudo.grow(-1.0), TINTA, false, 3.0)
	draw_rect(tudo.grow(-6.0), Color(TINTA.r, TINTA.g, TINTA.b, 0.55), false, 1.0)


## "!" onde tem missão nova e "?" onde dá pra entregar.
func _sinais_de_missao() -> void:
	var fonte := get_theme_default_font()
	for id: String in Povo.GENTE:
		var sinal: String = Povo.sinais.get(id, "")
		if sinal != "!" and sinal != "?":
			continue
		var pos: Vector3 = Povo.GENTE[id]["pos"]
		var q := _p(pos.x, pos.z) + (Vector2(0, -17) if grande else Vector2.ZERO)      # sem tampar o nome
		draw_circle(q, 8.0, Color("#e8b020"), true, -1.0, true)
		draw_circle(q, 8.0, TINTA, false, 1.5, true)
		var larg := fonte.get_string_size(sinal, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
		draw_string(fonte, q + Vector2(-larg / 2.0, 5.0), sinal, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, TINTA)


func _mata(tudo: Rect2) -> void:
	var canto_a := _p(-Floresta.LADO, Floresta.FUNDO)
	var canto_b := _p(Floresta.LADO, Floresta.BORDA_CIDADE)
	# contorno irregular da floresta
	var borda := PackedVector2Array()
	var passos := 40
	for i in passos:
		var t := float(i) / passos
		var q: Vector2
		if t < 0.25:
			q = Vector2(lerpf(canto_a.x, canto_b.x, t * 4.0), canto_a.y)
		elif t < 0.5:
			q = Vector2(canto_b.x, lerpf(canto_a.y, canto_b.y, (t - 0.25) * 4.0))
		elif t < 0.75:
			q = Vector2(lerpf(canto_b.x, canto_a.x, (t - 0.5) * 4.0), canto_b.y)
		else:
			q = Vector2(canto_a.x, lerpf(canto_b.y, canto_a.y, (t - 0.75) * 4.0))
		borda.append(q + Vector2(sin(i * 2.7), cos(i * 3.3)) * 2.6 * _escala)
	draw_colored_polygon(borda, MATA)

	var principal: Array = Floresta.TRILHA if Floresta.toca_descoberta else Floresta.TRILHA.slice(0, Floresta.FIM_DA_TERRA + 1)
	var caminhos := [[principal, 3.6], [Floresta.RAMAL_LAGO, 2.6], [Floresta.RAMAL_ACAMPAMENTO, 2.6]]
	for saida: Array in Floresta.SAIDAS:
		caminhos.append([saida, 2.2])
	for caminho in caminhos:
		var trilha := PackedVector2Array()
		for ponto: Vector2 in caminho[0]:
			trilha.append(_p(ponto.x, ponto.y))
		draw_polyline(trilha, TINTA, maxf(3.0, caminho[1] * _escala) + 2.0, true)
		draw_polyline(trilha, ESTRADA, maxf(3.0, caminho[1] * _escala), true)

	# pinheirinhos desenhados
	var i := 0
	for p in floresta.posicoes_arvores:
		i += 1
		if grande and i % 5 != 0:
			continue
		var q := _p(p.x, p.y)
		if not tudo.has_point(q):
			continue
		var h := maxf(4.0, 2.7 * _escala)
		var arvore := PackedVector2Array([q + Vector2(0, -h), q + Vector2(h * 0.7, h * 0.45), q + Vector2(-h * 0.7, h * 0.45)])
		draw_colored_polygon(arvore, ARVORE)
		arvore.append(arvore[0])
		draw_polyline(arvore, TINTA, 1.0, true)


## As outras regiões, cada uma com a sua cor, as passagens e o nível dos inimigos.
func _regioes() -> void:
	var fonte := get_theme_default_font()
	for id in Regioes.TODAS:
		var r: Rect2 = Regioes.TODAS[id]["ret"]
		var area := Rect2(_p(r.position.x, r.position.y), r.size * _escala)
		draw_rect(area, Color(Regioes.TODAS[id]["tinta"], 0.62))
		draw_rect(area, Color(TINTA, 0.7), false, 1.5)
	for parede: Array in Regioes.PAREDES:
		for passagem: Vector2 in parede[2]:
			draw_circle(_p(passagem.x, passagem.y), maxf(3.0, 7.0 * _escala), ESTRADA, true, -1.0, true)
	if not grande:
		return
	for id in Regioes.TODAS:
		var dados: Dictionary = Regioes.TODAS[id]
		var c: Vector2 = (dados["ret"] as Rect2).get_center()
		_texto(fonte, _p(c.x, c.y), dados["nome"], 12 if id.begins_with("lote") else 13)
		if dados["nivel"] != Vector2i.ZERO:
			_texto(fonte, _p(c.x, c.y) + Vector2(0, 14), "nv %d–%d" % [dados["nivel"].x, dados["nivel"].y], 11)


func _pantano() -> void:
	var margem := PackedVector2Array()
	for i in 40:
		var a := TAU * i / 40.0
		var r := Floresta.forma_do_lago(a)
		margem.append(_p(Floresta.LAGO.x + cos(a) * Floresta.LAGO_RAIO.x * r, Floresta.LAGO.y + sin(a) * Floresta.LAGO_RAIO.y * r))
	draw_colored_polygon(margem, Color("#4d7f86"))
	margem.append(margem[0])
	draw_polyline(margem, TINTA, 1.2, true)
	if grande:
		var fonte := get_theme_default_font()
		_texto(fonte, _p(Floresta.LAGO.x, Floresta.LAGO.y - 22), "Lago", 15)
		var armeiro := _p(Armeiro.LOCAL.x, Armeiro.LOCAL.z)
		draw_circle(armeiro, 4.0, Color("#885628"), true, -1.0, true)
		_texto(fonte, armeiro + Vector2(30, -6), "Armeiro", 13)


## Três barracas desenhadas onde ficam os bandidos.
func _acampamento() -> void:
	var c := _p(Floresta.ACAMPAMENTO.x, Floresta.ACAMPAMENTO.y)
	var u := maxf(5.0, 5.0 * _escala)
	for d in [Vector2(-1.3, 0.2), Vector2(1.3, 0.2), Vector2(0, -1.1)]:
		var base: Vector2 = c + d * u
		var barraca := PackedVector2Array([base + Vector2(0, -u), base + Vector2(u * 0.8, u * 0.4), base + Vector2(-u * 0.8, u * 0.4)])
		draw_colored_polygon(barraca, Color(0.55, 0.24, 0.17))
		barraca.append(barraca[0])
		draw_polyline(barraca, TINTA, 1.0, true)
	if grande:
		_texto(get_theme_default_font(), c + Vector2(0, u * 3.2), "Bandidos", 14)


func _cidade() -> void:
	var chao := Rect2(_p(-Cidade.LADO, Cidade.MURALHA_NORTE), _p(Cidade.LADO, Cidade.FUNDO_SUL) - _p(-Cidade.LADO, Cidade.MURALHA_NORTE))
	draw_rect(chao, Color(0.8, 0.72, 0.5))
	for rua in [Rect2(-5.5, -54, 11, 74), Rect2(-13, -18, 26, 18), Rect2(-22, -39.5, 44, 5)]:
		draw_rect(Rect2(_p(rua.position.x, rua.position.y), rua.size * _escala), ESTRADA)

	for no in get_tree().get_nodes_in_group("mapa"):
		var tam: Vector2 = no.get_meta("mapa_tam") * 0.5
		var centro := Vector2(no.global_position.x, no.global_position.z)
		var giro: float = -no.global_rotation.y
		var cantos := PackedVector2Array()
		for c in [Vector2(-tam.x, -tam.y), Vector2(tam.x, -tam.y), Vector2(tam.x, tam.y), Vector2(-tam.x, tam.y)]:
			var w := centro + (c as Vector2).rotated(giro)
			cantos.append(_p(w.x, w.y))
		var tinta: Color = no.get_meta("mapa_cor")
		draw_colored_polygon(cantos, tinta)
		cantos.append(cantos[0])
		draw_polyline(cantos, TINTA, 1.2, true)
		# cumeeira do telhado nas casas
		if tinta.r > 0.7 and tinta.g < 0.7 and tam.x > 1.5:
			var a := centro + Vector2(0, -tam.y * 0.8).rotated(giro)
			var b := centro + Vector2(0, tam.y * 0.8).rotated(giro)
			draw_line(_p(a.x, a.y), _p(b.x, b.y), Color(TINTA.r, TINTA.g, TINTA.b, 0.7), 1.0, true)


## A caverna: um morro de pedra com a cabeça de um lobo.
func _caverna() -> void:
	var c := _p(Floresta.CAVERNA.x, Floresta.CAVERNA.z)
	if not Rect2(Vector2.ZERO, size).grow(20).has_point(c):
		return
	var u := 17.0 if grande else 14.0
	draw_circle(c, u * 1.25, Color(0.55, 0.52, 0.5), true, -1.0, true)
	draw_circle(c, u * 1.25, TINTA, false, 2.0, true)
	# focinho, orelhas e juba (desenho do lobo)
	var forma := [Vector2(-0.75, -0.9), Vector2(-0.35, -0.45), Vector2(0, -0.55), Vector2(0.35, -0.45),
		Vector2(0.75, -0.9), Vector2(0.7, -0.2), Vector2(0.95, 0.15), Vector2(0.55, 0.25), Vector2(0.22, 0.75),
		Vector2(0, 0.9), Vector2(-0.22, 0.75), Vector2(-0.55, 0.25), Vector2(-0.95, 0.15), Vector2(-0.7, -0.2)]
	var lobo := PackedVector2Array()
	for v in forma:
		lobo.append(c + v * u)
	draw_colored_polygon(lobo, Color(0.22, 0.2, 0.22))
	lobo.append(lobo[0])
	draw_polyline(lobo, Color(0.98, 0.94, 0.82), 1.4, true)
	for s in [-1.0, 1.0]:
		draw_colored_polygon(PackedVector2Array([c + Vector2(s * 0.45, -0.1) * u, c + Vector2(s * 0.17, 0.08) * u,
			c + Vector2(s * 0.42, 0.1) * u]), Color(1.0, 0.82, 0.2))
	draw_circle(c + Vector2(0, 0.7) * u, u * 0.13, Color(0.05, 0.04, 0.05), true, -1.0, true)


func _texto(fonte: Font, onde: Vector2, texto: String, tamanho: int) -> void:
	var larg := fonte.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho).x
	var p := onde - Vector2(larg / 2.0, 0)
	draw_string_outline(fonte, p, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, 5, Color(0.97, 0.92, 0.76))
	draw_string(fonte, p, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, TINTA)

