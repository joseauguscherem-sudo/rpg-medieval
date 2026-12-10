class_name Floresta
extends MundoBase
## A floresta ao norte da cidade: trilha, árvores, arbustos, pedras e a caverna dos lobos.
## Árvores e pedras são sólidas. Arbustos e capim dá pra atravessar.

const LADO := 58.0
const FUNDO := -172.0
const BORDA_CIDADE := -53.0
const CAVERNA := Vector3(0, 0, -149)
## Por onde a trilha passa (do portão até a caverna).
const TRILHA := [Vector2(0, -50), Vector2(-5, -70), Vector2(4, -92), Vector2(-3, -115), Vector2(0, -141)]

## Pro minimapa.
var posicoes_arvores := PackedVector2Array()

var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = 21
	_montar_chao()
	_montar_arvores()
	_montar_caverna()
	_montar_pedras()
	_montar_mato()
	_montar_bordas()


func _distancia_da_trilha(p: Vector2) -> float:
	return minf(_distancia_de_caminho(p, TRILHA), _distancia_de_caminho(p, Pantano.TRILHA))


func _distancia_de_caminho(p: Vector2, caminho: Array) -> float:
	var menor := 1000.0
	for i in caminho.size() - 1:
		var q := Geometry2D.get_closest_point_to_segment(p, caminho[i], caminho[i + 1])
		menor = minf(menor, p.distance_to(q))
	return menor


func _montar_chao() -> void:
	var escura := textura("grama", 4.0, Color(0.7, 0.8, 0.68))
	var tam := Vector3(190, 0.02, 128)
	malha(self, caixa_mesh(tam), Vector3(0, 0.002, BORDA_CIDADE - 64.0), escura, 0.0, false)
	var terra := textura("terra", 2.5)
	for i in TRILHA.size() - 1:
		var a: Vector2 = TRILHA[i]
		var b: Vector2 = TRILHA[i + 1]
		var d := b - a
		var pedaco := malha(self, caixa_mesh(Vector3(3.6, 0.03, d.length() + 2.0)),
			Vector3((a.x + b.x) / 2.0, 0.015 + i * 0.001, (a.y + b.y) / 2.0), terra, 0.0, false)
		pedaco.rotation.y = atan2(d.x, d.y)


func _montar_arvores() -> void:
	var troncos: Array[Transform3D] = []
	var pinhas_a: Array[Transform3D] = []
	var pinhas_b: Array[Transform3D] = []
	var copas: Array[Transform3D] = []
	var tentativas := 0
	while posicoes_arvores.size() < 300 and tentativas < 4000:
		tentativas += 1
		var p := Vector2(_rng.randf_range(-LADO, LADO), _rng.randf_range(FUNDO, BORDA_CIDADE - 4.0))
		if Pantano.RESERVA.has_point(p) or _distancia_da_trilha(p) < 3.6:
			continue
		if p.distance_to(Vector2(CAVERNA.x, CAVERNA.z + 5)) < 17.0:
			continue
		var perto := false
		for q in posicoes_arvores:
			if p.distance_squared_to(q) < 10.0:
				perto = true
				break
		if perto:
			continue
		posicoes_arvores.append(p)
		var e := _rng.randf_range(0.85, 1.35)
		var base := Vector3(p.x, 0, p.y)
		var giro := Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * e)
		troncos.append(Transform3D(giro, base + Vector3(0, 1.2 * e, 0)))
		if _rng.randf() < 0.65:      # pinheiro
			pinhas_a.append(Transform3D(giro, base + Vector3(0, 2.7 * e, 0)))
			pinhas_b.append(Transform3D(giro, base + Vector3(0, 4.3 * e, 0)))
		else:                        # carvalho
			copas.append(Transform3D(giro, base + Vector3(0, 3.2 * e, 0)))
		solido(forma_cilindro(0.42 * e, 3.0), base + Vector3(0, 1.5, 0), 0.0, Jogador.CAMADA_VEGETACAO)

	# árvores só de cenário, onde ninguém chega (em volta da cidade)
	for i in 160:
		var lado := 1.0 if i % 2 == 0 else -1.0
		var p := Vector3(lado * _rng.randf_range(37.0, 75.0), 0, _rng.randf_range(BORDA_CIDADE + 4.0, 55.0))
		if i % 5 == 0:
			p = Vector3(_rng.randf_range(-70, 70), 0, _rng.randf_range(26.0, 55.0))
		var e := _rng.randf_range(0.9, 1.5)
		var giro := Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * e)
		troncos.append(Transform3D(giro, p + Vector3(0, 1.2 * e, 0)))
		pinhas_a.append(Transform3D(giro, p + Vector3(0, 2.7 * e, 0)))
		pinhas_b.append(Transform3D(giro, p + Vector3(0, 4.3 * e, 0)))

	# o tronco também some quando fica colado na câmera (senão sobra um poste solto)
	var casca := textura("madeira", 1.0, Color(0.6, 0.5, 0.45)).duplicate() as StandardMaterial3D
	casca.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_DITHER
	casca.distance_fade_min_distance = 2.8
	casca.distance_fade_max_distance = 3.1
	var folha := folhagem(1.8, Color(0.82, 0.92, 0.85))
	var folha_clara := folhagem(1.8, Color(1.1, 1.12, 0.9))
	copias(cilindro_mesh(0.22, 0.36, 2.4, 6), casca, troncos, 90.0)
	copias(cilindro_mesh(0.0, 1.9, 2.8, 8), folha, pinhas_a, 105.0)
	copias(cilindro_mesh(0.0, 1.35, 2.4, 8), folha, pinhas_b, 105.0)
	var bola := SphereMesh.new()
	bola.radius = 1.8
	bola.height = 3.0
	bola.radial_segments = 8
	bola.rings = 4
	copias(bola, folha_clara, copas, 105.0)


func _montar_caverna() -> void:
	var rocha := textura("rocha", 2.5)
	var escura := textura("rocha", 2.5, Color(0.62, 0.6, 0.64))
	var c := CAVERNA
	# paredes (sólidas) e teto
	for s in [-1.0, 1.0]:
		var parede := bloco(Vector3(2.0, 5.0, 14.0), c + Vector3(s * 8.0, 2.5, 0), escura)
		marcar_no_mapa(parede, Vector2(2, 14), Color(0.45, 0.45, 0.5))
		bloco(Vector3(4.0, 5.0, 2.0), c + Vector3(s * 5.5, 2.5, 7.0), escura)
	var fundo := bloco(Vector3(18.0, 5.0, 2.0), c + Vector3(0, 2.5, -8.0), escura)
	marcar_no_mapa(fundo, Vector2(18, 2), Color(0.45, 0.45, 0.5))
	bloco(Vector3(18.0, 1.0, 16.0), c + Vector3(0, 5.5, -0.5), escura)
	malha(self, caixa_mesh(Vector3(14, 0.03, 14)), c + Vector3(0, 0.02, 0), escura, 0.0, false)

	# pedras grandes por fora, pra parecer um morro
	var posicoes := []
	for i in 46:
		var a := _rng.randf_range(0.0, TAU)
		var p := c + Vector3(cos(a) * _rng.randf_range(9.0, 12.5), _rng.randf_range(0.0, 4.0), sin(a) * _rng.randf_range(8.5, 11.0) - 1.0)
		if p.z > c.z + 5.0 and absf(p.x - c.x) < 5.5:
			continue            # deixa a boca da caverna livre
		posicoes.append([p, _rng.randf_range(1.8, 3.6)])
	for i in 18:
		posicoes.append([c + Vector3(_rng.randf_range(-8, 8), 6.2, _rng.randf_range(-7, 5)), _rng.randf_range(2.0, 3.4)])
	for x in [-3.6, -1.2, 1.2, 3.6]:
		posicoes.append([c + Vector3(x, 5.4, 7.6), 1.7])
	for item in posicoes:
		_pedra(item[0], item[1], rocha, item[0].y < 2.0)

	var luz := OmniLight3D.new()
	luz.light_color = Color(0.6, 0.7, 1.0)
	luz.light_energy = 1.2
	luz.omni_range = 10.0
	luz.position = c + Vector3(0, 3.5, -2)
	add_child(luz)
	# ossos
	for i in 14:
		var osso := malha(self, cilindro_mesh(0.05, 0.05, 0.5, 5), c + Vector3(_rng.randf_range(-6, 6), 0.08, _rng.randf_range(-6, 4)),
			cor(Color(0.9, 0.87, 0.76)), 35.0, false)
		osso.rotation = Vector3(PI / 2.0, _rng.randf() * TAU, 0)


func _pedra(p: Vector3, raio: float, mat: Material, com_colisao: bool) -> void:
	var bola := SphereMesh.new()
	bola.radius = raio
	bola.height = raio * 1.5
	bola.radial_segments = 8
	bola.rings = 4
	var m := malha(self, bola, p, mat, 120.0)
	m.rotation = Vector3(_rng.randf_range(-0.3, 0.3), _rng.randf() * TAU, _rng.randf_range(-0.3, 0.3))
	if com_colisao:
		var forma := SphereShape3D.new()
		forma.radius = raio * 0.82
		solido(forma, p)


func _montar_pedras() -> void:
	var rocha := textura("rocha", 2.0)
	var feitas := 0
	while feitas < 38:
		var p := Vector2(_rng.randf_range(-LADO + 3, LADO - 3), _rng.randf_range(FUNDO + 4, BORDA_CIDADE - 6))
		if Pantano.RESERVA.has_point(p) or _distancia_da_trilha(p) < 3.5 or p.distance_to(Vector2(CAVERNA.x, CAVERNA.z)) < 16.0:
			continue
		var raio := _rng.randf_range(0.6, 1.5)
		_pedra(Vector3(p.x, raio * 0.35, p.y), raio, rocha, true)
		feitas += 1


func _montar_mato() -> void:
	var arbustos: Array[Transform3D] = []
	var capim: Array[Transform3D] = []
	for i in 360:
		var p := Vector2(_rng.randf_range(-LADO, LADO), _rng.randf_range(FUNDO, BORDA_CIDADE - 2.0))
		if Pantano.RESERVA.has_point(p) or _distancia_da_trilha(p) < 2.6:
			continue
		var e := _rng.randf_range(0.6, 1.5)
		arbustos.append(Transform3D(Basis().scaled(Vector3(e, e * 0.75, e)), Vector3(p.x, 0.28 * e, p.y)))
	for i in 1400:
		var p := Vector2(_rng.randf_range(-LADO, LADO), _rng.randf_range(FUNDO, BORDA_CIDADE - 2.0))
		if Pantano.RESERVA.has_point(p) or _distancia_da_trilha(p) < 2.0:
			continue
		var e := _rng.randf_range(0.7, 1.6)
		capim.append(Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * e), Vector3(p.x, 0.2 * e, p.y)))
	var moita := SphereMesh.new()
	moita.radius = 0.6
	moita.height = 1.0
	moita.radial_segments = 7
	moita.rings = 3
	copias(moita, textura("folhas", 1.2, Color(0.95, 1.0, 0.85)), arbustos, 55.0)
	copias(cilindro_mesh(0.0, 0.14, 0.42, 4), cor(Color(0.36, 0.5, 0.22)), capim, 28.0, false)


## Limites: fileira de pedras onde a floresta encosta na cidade e parede invisível nas pontas.
func _montar_bordas() -> void:
	var rocha := textura("rocha", 2.0)
	for s in [-1.0, 1.0]:
		var x := Cidade.LADO + 1.0
		while x < LADO + 2.0:
			_pedra(Vector3(s * x, 0.9, BORDA_CIDADE + 1.0), _rng.randf_range(1.7, 2.3), rocha, false)
			x += 2.4
		var comp := LADO - Cidade.LADO + 4.0
		solido(forma_caixa(Vector3(comp, 8, 2.0)), Vector3(s * (Cidade.LADO + comp / 2.0), 4, BORDA_CIDADE + 1.0))
		solido(forma_caixa(Vector3(1, 8, BORDA_CIDADE - FUNDO + 4)), Vector3(s * (LADO + 2.5), 4, (BORDA_CIDADE + FUNDO) / 2.0))
	solido(forma_caixa(Vector3(LADO * 2 + 6, 8, 1)), Vector3(0, 4, FUNDO - 2.0))

