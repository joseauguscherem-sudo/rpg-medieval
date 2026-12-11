class_name Floresta
extends MundoBase
## A mata ao norte da cidade. A trilha serpenteia pro norte, com ramais pro lago e pro
## acampamento dos bandidos. A toca fica no alto à direita, escondida.
## Árvores, pedras e troncos são sólidos; o resto dá pra atravessar.

const LADO := 110.0
const FUNDO := -400.0
const BORDA_CIDADE := -53.0
const CAVERNA := Vector3(78, 0, -364)
const LAGO := Vector2(60, -178)
const LAGO_RAIO := Vector2(17, 13)
const ACAMPAMENTO := Vector2(-76, -190)
## Por onde a trilha principal passa (do portão até a toca).
const TRILHA := [Vector2(0, -50), Vector2(-8, -85), Vector2(6, -125), Vector2(-4, -165), Vector2(-18, -205),
	Vector2(-8, -250), Vector2(14, -282), Vector2(40, -300), Vector2(52, -322), Vector2(66, -340), Vector2(78, -352)]
const FIM_DA_TERRA := 7            # ponto da trilha onde o caminho se apaga
const RAMAL_LAGO := [Vector2(6, -125), Vector2(24, -142), Vector2(38, -162), Vector2(44, -172)]
const RAMAL_ACAMPAMENTO := [Vector2(-18, -205), Vector2(-40, -204), Vector2(-56, -192), Vector2(-68, -190)]
const CLAREIRAS := [[Vector2(-52, -118), 13.0], [Vector2(36, -238), 15.0], [Vector2(-60, -300), 14.0], [Vector2(60, -108), 11.0]]

## Pro minimapa.
var posicoes_arvores := PackedVector2Array()
## A toca só aparece no mapa depois que o jogador chega perto.
static var toca_descoberta := false

var _rng := RandomNumberGenerator.new()
var _densidade := FastNoiseLite.new()
var _celulas := {}
var _troncos: StaticBody3D


func _ready() -> void:
	_rng.seed = 21
	_densidade.seed = 4
	_densidade.frequency = 0.028
	_troncos = StaticBody3D.new()
	_troncos.collision_layer = Jogador.CAMADA_VEGETACAO
	_troncos.collision_mask = 0
	add_child(_troncos)
	_montar_chao()
	_montar_lago()
	_montar_caverna()
	_montar_pedras()
	_montar_arvores()
	_montar_mato()
	_montar_bordas()
	_montar_placas()


func _distancia_da_trilha(p: Vector2) -> float:
	return minf(_distancia_de_caminho(p, TRILHA),
		minf(_distancia_de_caminho(p, RAMAL_LAGO), _distancia_de_caminho(p, RAMAL_ACAMPAMENTO)))


static func _distancia_de_caminho(p: Vector2, caminho: Array) -> float:
	var menor := 1000.0
	for i in caminho.size() - 1:
		var q := Geometry2D.get_closest_point_to_segment(p, caminho[i], caminho[i + 1])
		menor = minf(menor, p.distance_to(q))
	return menor


## 0 no centro do lago, 1 na margem, mais que 1 fora.
static func no_lago(p: Vector2) -> float:
	var d := p - LAGO
	var a := atan2(d.y, d.x)
	return Vector2(d.x / LAGO_RAIO.x, d.y / LAGO_RAIO.y).length() / forma_do_lago(a)


static func forma_do_lago(a: float) -> float:
	return 1.0 + 0.13 * sin(a * 3.0 + 0.6) + 0.07 * sin(a * 5.0 + 2.0)


## Lugares onde não nasce árvore nem lobo: lago, acampamento, clareiras e a boca da toca.
static func reservado(p: Vector2, folga := 0.0) -> bool:
	if no_lago(p) < 1.28 + folga / 15.0 or p.distance_to(ACAMPAMENTO) < 17.0 + folga:
		return true
	if p.distance_to(Vector2(CAVERNA.x, CAVERNA.z + 11)) < 8.0 + folga:
		return true
	for c in CLAREIRAS:
		if p.distance_to(c[0]) < c[1] + folga:
			return true
	return false


# ---------------------------------------------------------------- chão e água

func _montar_chao() -> void:
	var origem := Vector2(-LADO - 12.0, FUNDO - 12.0)
	var tamanho := Vector2(LADO * 2 + 24.0, BORDA_CIDADE - FUNDO + 12.0)
	var mascara := _pintar_mascara(origem, tamanho)
	var m := ShaderMaterial.new()
	m.shader = preload("res://scripts/mundo/shaders/chao.gdshader")
	m.set_shader_parameter("grama", Natureza.chao("grama"))
	m.set_shader_parameter("folhas", Natureza.chao("folhas"))
	m.set_shader_parameter("terra", Natureza.chao("terra"))
	m.set_shader_parameter("ruido", Natureza.ruido())
	m.set_shader_parameter("mascara", ImageTexture.create_from_image(mascara))
	m.set_shader_parameter("mascara_origem", origem)
	m.set_shader_parameter("mascara_tamanho", tamanho)
	var plano := PlaneMesh.new()
	plano.size = tamanho
	var centro := origem + tamanho / 2.0
	malha(self, plano, Vector3(centro.x, 0.012, centro.y), m, 0.0, false)


## Desenha a trilha (vermelho) e a beira d'água (verde) numa imagem que o chão consulta.
func _pintar_mascara(origem: Vector2, tamanho: Vector2) -> Image:
	const POR_METRO := 2.0
	var w := int(tamanho.x * POR_METRO)
	var h := int(tamanho.y * POR_METRO)
	var img := Image.create(w, h, false, Image.FORMAT_RG8)
	# a terra batida some antes da toca: quem quiser achar tem de se embrenhar
	var caminhos := [[TRILHA.slice(0, FIM_DA_TERRA + 1), 2.3], [RAMAL_LAGO, 1.7], [RAMAL_ACAMPAMENTO, 1.7]]
	for c in caminhos:
		var pontos: Array = c[0]
		for i in pontos.size() - 1:
			var passos := ceili((pontos[i] as Vector2).distance_to(pontos[i + 1]) / 0.6)
			for k in passos + 1:
				_carimbar(img, ((pontos[i] as Vector2).lerp(pontos[i + 1], float(k) / passos) - origem) * POR_METRO, c[1] * POR_METRO, 0)
	_carimbar(img, (ACAMPAMENTO - origem) * POR_METRO, 10.0 * POR_METRO, 0)
	_carimbar(img, (Vector2(CAVERNA.x, CAVERNA.z + 7) - origem) * POR_METRO, 8.0 * POR_METRO, 0)
	var alcance := (LAGO_RAIO.x * 1.8) * POR_METRO
	var meio := (LAGO - origem) * POR_METRO
	for y in range(int(meio.y - alcance), int(meio.y + alcance)):
		for x in range(int(meio.x - alcance), int(meio.x + alcance)):
			var d := no_lago(Vector2(x, y) / POR_METRO + origem)
			var molhado := clampf((1.45 - d) / 0.4, 0.0, 1.0)
			if molhado > 0.0:
				var cor := img.get_pixel(x, y)
				cor.g = molhado
				img.set_pixel(x, y, cor)
	return img


func _carimbar(img: Image, centro: Vector2, raio: float, canal: int) -> void:
	var alcance := ceili(raio * 1.5)
	for dy in range(-alcance, alcance + 1):
		for dx in range(-alcance, alcance + 1):
			var x := int(centro.x) + dx
			var y := int(centro.y) + dy
			if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
				continue
			var forca := clampf(1.5 - Vector2(dx, dy).length() / raio, 0.0, 1.0)
			var cor := img.get_pixel(x, y)
			if canal == 0 and forca > cor.r:
				cor.r = forca
				img.set_pixel(x, y, cor)


func _montar_lago() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const FATIAS := 72
	const ANEIS := 8
	var ponto := func(i: int, anel: int) -> Array:
		var a := TAU * i / FATIAS
		var f := float(anel) / ANEIS
		var r := forma_do_lago(a) * f * 1.06
		return [Vector3(cos(a) * LAGO_RAIO.x * r, 0, sin(a) * LAGO_RAIO.y * r), f]
	for i in FATIAS:
		for anel in ANEIS:
			var cantos := [ponto.call(i, anel), ponto.call(i + 1, anel), ponto.call(i + 1, anel + 1), ponto.call(i, anel + 1)]
			for k in [0, 2, 1, 0, 3, 2]:
				var v: Vector3 = cantos[k][0]
				st.set_normal(Vector3.UP)
				st.set_uv(Vector2(v.x, v.z) * 0.1)
				st.set_uv2(Vector2(cantos[k][1], 0))
				st.add_vertex(v)
	st.generate_tangents()
	var agua := ShaderMaterial.new()
	agua.shader = preload("res://scripts/mundo/shaders/agua.gdshader")
	agua.set_shader_parameter("ondas", Natureza.ondas())
	agua.set_shader_parameter("ruido", Natureza.ruido())
	malha(self, st.commit(), Vector3(LAGO.x, 0.07, LAGO.y), agua, 0.0, false)

	# vitórias-régias, juncos e pedras na margem
	var folha := StandardMaterial3D.new()
	folha.albedo_color = Color(0.2, 0.42, 0.18)
	folha.roughness = 0.7
	var disco := Natureza_disco()
	var juncos: Array[Transform3D] = []
	var pedras: Array[Transform3D] = []
	for i in 46:
		var a := _rng.randf() * TAU
		var r := _rng.randf_range(0.25, 0.85) * forma_do_lago(a)
		var onde := Vector3(LAGO.x + cos(a) * LAGO_RAIO.x * r, 0.095, LAGO.y + sin(a) * LAGO_RAIO.y * r)
		if i % 3 != 0 and r < 0.6:
			continue
		var m := malha(self, disco, onde, folha, 70.0, false)
		m.scale = Vector3.ONE * _rng.randf_range(0.28, 0.6)
		m.rotation.y = _rng.randf() * TAU
	for i in 420:
		var a := _rng.randf() * TAU
		if sin(a * 4.0 + 1.0) < -0.35 or (cos(a) < -0.55 and sin(a) > -0.3):
			continue                     # deixa vãos pra chegar na água
		var r := _rng.randf_range(0.94, 1.14) * forma_do_lago(a)
		var onde := Vector3(LAGO.x + cos(a) * LAGO_RAIO.x * r, 0, LAGO.y + sin(a) * LAGO_RAIO.y * r)
		var e := _rng.randf_range(0.9, 2.1)
		juncos.append(Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3(e * 0.7, e * 1.25, e * 0.7)), onde))
	for i in 40:
		var a := _rng.randf() * TAU
		var r := _rng.randf_range(1.02, 1.2) * forma_do_lago(a)
		var e := _rng.randf_range(0.3, 1.0)
		var onde := Vector3(LAGO.x + cos(a) * LAGO_RAIO.x * r, e * 0.2, LAGO.y + sin(a) * LAGO_RAIO.y * r)
		pedras.append(Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * e), onde))
	copias(Natureza.capim(), null, juncos, 60.0, false)
	copias(Natureza.pedregulho(0), null, pedras, 80.0)


## Folha redonda com um corte, deitada na água.
static func Natureza_disco() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(1, 14):
		var a := TAU * i / 15.0
		var b := TAU * (i + 1) / 15.0
		for v in [Vector3.ZERO, Vector3(cos(b), 0, sin(b)), Vector3(cos(a), 0, sin(a))]:
			st.set_normal(Vector3.UP)
			st.add_vertex(v)
	return st.commit()


# ---------------------------------------------------------------- árvores

func _livre(p: Vector2, distancia: float) -> bool:
	var c := Vector2i(floori(p.x / 4.0), floori(p.y / 4.0))
	for x in range(c.x - 1, c.x + 2):
		for y in range(c.y - 1, c.y + 2):
			for q: Vector2 in _celulas.get(Vector2i(x, y), []):
				if p.distance_squared_to(q) < distancia * distancia:
					return false
	return true


func _guardar(p: Vector2) -> void:
	var c := Vector2i(floori(p.x / 4.0), floori(p.y / 4.0))
	if not _celulas.has(c):
		_celulas[c] = []
	_celulas[c].append(p)
	posicoes_arvores.append(p)


func _montar_arvores() -> void:
	var tipos := [Natureza.pinheiro(0), Natureza.pinheiro(1), Natureza.pinheiro(2),
		Natureza.carvalho(0), Natureza.carvalho(1), Natureza.betula()]
	var lugares: Array = []
	for t in tipos.size():
		var vazio: Array[Transform3D] = []
		lugares.append(vazio)
	var toca := Vector2(CAVERNA.x, CAVERNA.z)
	var tentativas := 0
	while posicoes_arvores.size() < 2100 and tentativas < 16000:
		tentativas += 1
		var p := Vector2(_rng.randf_range(-LADO, LADO), _rng.randf_range(FUNDO + 2.0, BORDA_CIDADE - 4.0))
		var em_volta_da_toca := p.distance_to(toca) < 34.0 and p.distance_to(toca) > 15.0
		if reservado(p) or _distancia_da_trilha(p) < (2.7 if em_volta_da_toca else 3.9) or p.distance_to(toca) < 15.0:
			continue
		# bosques fechados e trechos abertos
		var cheio := _densidade.get_noise_2d(p.x, p.y) * 0.5 + 0.5
		if not em_volta_da_toca and _rng.randf() > smoothstep(0.28, 0.62, cheio) * 0.9 + 0.12:
			continue
		if not _livre(p, 2.9 if em_volta_da_toca else 3.4):
			continue
		_guardar(p)
		var fundo := p.y < -230.0
		var tipo: int
		var sorte := _rng.randf()
		if fundo or em_volta_da_toca:
			tipo = _rng.randi_range(0, 2) if sorte < 0.85 else 3
		else:
			tipo = 5 if sorte < 0.1 else (3 + _rng.randi_range(0, 1) if sorte < 0.52 else _rng.randi_range(0, 2))
		var e := _rng.randf_range(0.82, 1.3) * (1.15 if fundo else 1.0)
		var base := Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3(e, e * _rng.randf_range(0.9, 1.12), e))
		lugares[tipo].append(Transform3D(base, Vector3(p.x, -0.05, p.y)))
		var col := CollisionShape3D.new()
		col.shape = forma_cilindro((0.2 if tipo == 5 else 0.38) * e, 3.2)
		col.position = Vector3(p.x, 1.6, p.y)
		_troncos.add_child(col)

	# árvores só de cenário: em volta da cidade e depois das beiradas
	for i in 260:
		var lado := 1.0 if i % 2 == 0 else -1.0
		var p := Vector3(lado * _rng.randf_range(37.0, 80.0), 0, _rng.randf_range(BORDA_CIDADE + 5.0, 55.0))
		if i % 5 == 0:
			p = Vector3(_rng.randf_range(-75, 75), 0, _rng.randf_range(27.0, 60.0))
		var e := _rng.randf_range(0.9, 1.5)
		lugares[_rng.randi_range(0, 4)].append(Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * e), p))
	for i in 520:
		var p := Vector3.ZERO
		if i % 3 == 0:
			p = Vector3(_rng.randf_range(-LADO - 20, LADO + 20), 0, _rng.randf_range(FUNDO - 22.0, FUNDO - 3.0))
		else:
			var lado := 1.0 if i % 2 == 0 else -1.0
			p = Vector3(lado * _rng.randf_range(LADO + 3.0, LADO + 24.0), 0, _rng.randf_range(FUNDO, BORDA_CIDADE))
		var e := _rng.randf_range(1.1, 1.8)
		lugares[_rng.randi_range(0, 2)].append(Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * e), p))
	for t in tipos.size():
		copias(tipos[t], null, lugares[t], 105.0, true, 32.0)


# ---------------------------------------------------------------- caverna e pedras

func _montar_caverna() -> void:
	var rocha := Natureza.material_rocha(0.5)
	var escura := Natureza.material_rocha(0.2)
	var c := CAVERNA
	# paredes (sólidas) e teto
	for s in [-1.0, 1.0]:
		bloco(Vector3(2.0, 5.0, 14.0), c + Vector3(s * 8.0, 2.5, 0), escura)
		bloco(Vector3(4.0, 5.0, 2.0), c + Vector3(s * 5.5, 2.5, 7.0), escura)
	bloco(Vector3(18.0, 5.0, 2.0), c + Vector3(0, 2.5, -8.0), escura)
	bloco(Vector3(18.0, 1.0, 16.0), c + Vector3(0, 5.5, -0.5), escura)
	malha(self, caixa_mesh(Vector3(14, 0.03, 14)), c + Vector3(0, 0.025, 0), escura, 0.0, false)

	# morro de pedra por fora
	var posicoes := []
	for i in 60:
		var a := _rng.randf_range(0.0, TAU)
		var p := c + Vector3(cos(a) * _rng.randf_range(9.0, 13.5), _rng.randf_range(0.0, 4.5), sin(a) * _rng.randf_range(8.5, 12.0) - 1.0)
		if p.z > c.z + 5.0 and absf(p.x - c.x) < 5.5:
			continue            # deixa a boca da caverna livre
		posicoes.append([p, _rng.randf_range(2.0, 4.0)])
	for i in 24:
		posicoes.append([c + Vector3(_rng.randf_range(-9, 9), 6.2, _rng.randf_range(-8, 5)), _rng.randf_range(2.2, 3.8)])
	for x in [-3.6, -1.2, 1.2, 3.6]:
		posicoes.append([c + Vector3(x, 5.6, 7.6), 1.9])
	for item in posicoes:
		_pedra(item[0], item[1], rocha, item[0].y < 2.0)

	var luz := OmniLight3D.new()
	luz.light_color = Color(0.6, 0.7, 1.0)
	luz.light_energy = 1.3
	luz.omni_range = 11.0
	luz.position = c + Vector3(0, 3.5, -2)
	add_child(luz)
	for i in 22:                                        # ossos na entrada
		var osso := malha(self, cilindro_mesh(0.05, 0.05, 0.5, 5), c + Vector3(_rng.randf_range(-6, 6), 0.08, _rng.randf_range(-6, 13)),
			cor(Color(0.9, 0.87, 0.76)), 35.0, false)
		osso.rotation = Vector3(PI / 2.0, _rng.randf() * TAU, 0)


func _pedra(p: Vector3, raio: float, mat: Material, com_colisao: bool) -> void:
	var m := malha(self, Natureza.pedregulho(_rng.randi_range(0, 2)), p, null, 140.0)
	m.scale = Vector3(raio, raio * 1.05, raio)
	m.rotation = Vector3(_rng.randf_range(-0.2, 0.2), _rng.randf() * TAU, _rng.randf_range(-0.2, 0.2))
	m.set_surface_override_material(0, mat)
	if com_colisao:
		var forma := SphereShape3D.new()
		forma.radius = raio * 0.82
		solido(forma, p)


func _montar_pedras() -> void:
	var lugares: Array = []
	for v in 3:
		var vazio: Array[Transform3D] = []
		lugares.append(vazio)
	var feitas := 0
	while feitas < 190:
		var p := Vector2(_rng.randf_range(-LADO + 3, LADO - 3), _rng.randf_range(FUNDO + 4, BORDA_CIDADE - 6))
		if reservado(p) or _distancia_da_trilha(p) < 3.6 or p.distance_to(Vector2(CAVERNA.x, CAVERNA.z)) < 18.0:
			continue
		var raio := _rng.randf_range(0.35, 1.1) if feitas % 9 else _rng.randf_range(1.6, 2.8)
		var base := Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3(raio, raio * _rng.randf_range(0.8, 1.2), raio))
		lugares[feitas % 3].append(Transform3D(base, Vector3(p.x, raio * 0.2, p.y)))
		var forma := SphereShape3D.new()
		forma.radius = raio * 0.84
		solido(forma, Vector3(p.x, raio * 0.2, p.y))
		feitas += 1
	for v in 3:
		copias(Natureza.pedregulho(v), null, lugares[v], 110.0, true, 32.0)

	# troncos caídos
	var caidos: Array[Transform3D] = []
	while caidos.size() < 60:
		var p := Vector2(_rng.randf_range(-LADO + 5, LADO - 5), _rng.randf_range(FUNDO + 6, BORDA_CIDADE - 8))
		if reservado(p) or _distancia_da_trilha(p) < 4.2:
			continue
		var giro := _rng.randf() * TAU
		caidos.append(Transform3D(Basis(Vector3.UP, giro), Vector3(p.x, 0, p.y)))
		solido(forma_caixa(Vector3(3.4, 0.62, 0.62)), Vector3(p.x, 0.31, p.y), giro, Jogador.CAMADA_VEGETACAO)
	copias(Natureza.tronco_caido(), null, caidos, 70.0)


# ---------------------------------------------------------------- mato

## Espalha um tipo de planta. "perto_trilha" é o mínimo de distância do caminho.
func _espalhar(mesh: Mesh, quantas: int, perto_trilha: float, escala: Vector2, longe: float, sombra := false) -> void:
	var lugares: Array[Transform3D] = []
	var tentativas := 0
	while lugares.size() < quantas and tentativas < quantas * 3:
		tentativas += 1
		var p := Vector2(_rng.randf_range(-LADO, LADO), _rng.randf_range(FUNDO, BORDA_CIDADE - 2.0))
		if no_lago(p) < 1.2 or p.distance_to(ACAMPAMENTO) < 12.0 or _distancia_da_trilha(p) < perto_trilha:
			continue
		var e := _rng.randf_range(escala.x, escala.y)
		lugares.append(Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * e), Vector3(p.x, 0, p.y)))
	copias(mesh, null, lugares, longe, sombra)


func _montar_mato() -> void:
	_espalhar(Natureza.capim(), 11000, 2.3, Vector2(0.7, 1.7), 34.0)
	_espalhar(Natureza.samambaia(), 1700, 2.8, Vector2(0.6, 1.35), 40.0)
	_espalhar(Natureza.arbusto(0), 900, 3.0, Vector2(0.7, 1.7), 55.0)
	_espalhar(Natureza.arbusto(1), 300, 3.0, Vector2(0.6, 1.3), 55.0)
	for v in 3:
		_espalhar(Natureza.canteiro_de_flores(v), 130, 2.4, Vector2(0.8, 1.3), 32.0)
	_espalhar(Natureza.cogumelos(), 170, 2.6, Vector2(0.9, 2.0), 28.0)


## Limites: paredão de pedra nas bordas e paredes invisíveis.
func _montar_bordas() -> void:
	var pedras: Array[Transform3D] = []
	var x := Cidade.LADO + 1.0
	while x < LADO + 2.0:
		for s in [-1.0, 1.0]:
			var e := _rng.randf_range(1.8, 2.5)
			pedras.append(Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * e), Vector3(s * x, 0.8, BORDA_CIDADE + 1.0)))
		x += 2.4
	var z := BORDA_CIDADE
	while z > FUNDO:
		for s in [-1.0, 1.0]:
			var e := _rng.randf_range(2.4, 4.6)
			pedras.append(Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3(e, e * 1.3, e)), Vector3(s * (LADO + 3.5), 0.8, z)))
		z -= 4.0
	x = -LADO
	while x <= LADO:
		var e := _rng.randf_range(2.4, 4.6)
		pedras.append(Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3(e, e * 1.3, e)), Vector3(x, 0.8, FUNDO - 3.5)))
		x += 4.0
	copias(Natureza.pedregulho(1), null, pedras, 130.0, true, 40.0)
	for s in [-1.0, 1.0]:
		var comp := LADO - Cidade.LADO + 4.0
		solido(forma_caixa(Vector3(comp, 8, 2.0)), Vector3(s * (Cidade.LADO + comp / 2.0), 4, BORDA_CIDADE + 1.0))
		solido(forma_caixa(Vector3(1, 8, BORDA_CIDADE - FUNDO + 4)), Vector3(s * (LADO + 1.5), 4, (BORDA_CIDADE + FUNDO) / 2.0))
	solido(forma_caixa(Vector3(LADO * 2 + 6, 8, 1)), Vector3(0, 4, FUNDO - 1.0))


func _montar_placas() -> void:
	_placa(Vector3(-5.5, 0, -57), "Floresta dos Lobos")
	_placa(Vector3(10.5, 0, -127), "Lago  →")
	_placa(Vector3(-22.5, 0, -202), "←  Acampamento (perigo)")
	_placa(Vector3(48, 0, -318), "Volte.")


func _placa(onde: Vector3, texto: String) -> void:
	var madeira := cor(Color("#5d4430"))
	malha(self, caixa_mesh(Vector3(0.17, 1.8, 0.17)), onde + Vector3.UP * 0.9, madeira, 60.0)
	var base := malha(self, caixa_mesh(Vector3(2.6, 0.55, 0.085)), onde + Vector3.UP * 1.62, madeira, 60.0)
	var letreiro := Label3D.new()
	letreiro.position = Vector3(0, 0, 0.054)
	letreiro.text = texto
	letreiro.font_size = 44
	letreiro.pixel_size = 0.004
	letreiro.outline_size = 7
	letreiro.modulate = Color("#eee1b6")
	letreiro.visibility_range_end = 40.0
	base.add_child(letreiro)
