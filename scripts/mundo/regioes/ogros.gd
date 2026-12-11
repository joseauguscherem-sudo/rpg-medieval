class_name TerrasDosOgros
extends RegiaoBase
## Terras dos ogros, ao lado dos elfos: cabanas brutas de tronco, totens de ossos, arena e fossos.


func montar() -> void:
	var tronco := textura("madeira", 1.2, Color(0.62, 0.5, 0.38))
	var pedra := textura("rocha", 2.6, Color(0.88, 0.76, 0.6))
	var osso := cor(Color("#ded2b4"))
	var couro := textura("parede", 1.6, Color(0.62, 0.45, 0.3))
	chao(ret(), textura("grama", 4.0, Color(0.74, 0.62, 0.38)), 0.012)
	var terra := textura("grama", 3.0, Color(0.6, 0.44, 0.3))
	chao(Rect2(196, -475, 8, 75), terra, 0.02)
	chao(Rect2(61, -474, 143, 8), terra, 0.022)

	# cabanas de tronco empilhado com telhado de couro
	var cabanas := [[Vector3(150, 0, -440), 0.3], [Vector3(172, 0, -510), -0.5], [Vector3(235, 0, -440), PI + 0.4],
		[Vector3(112, 0, -508), 1.2], [Vector3(264, 0, -505), -1.0], [Vector3(110, 0, -432), 2.4]]
	for c: Array in cabanas:
		var base: Vector3 = c[0]
		var giro: float = c[1]
		solido(forma_caixa(Vector3(8.0, 4.0, 7.0)), base + Vector3(0, 2.0, 0), giro)
		for nivel in 6:
			for lado in [-1.0, 1.0]:
				var tora := peca(cilindro_mesh(0.36, 0.36, 8.6, 7), base + Vector3(0, 0.36 + nivel * 0.68, lado * 3.4).rotated(Vector3.UP, giro), tronco)
				tora.rotation = Vector3(0, giro, PI / 2.0)
				var outra := peca(cilindro_mesh(0.36, 0.36, 7.4, 7), base + Vector3(lado * 3.9, 0.7 + nivel * 0.68, 0).rotated(Vector3.UP, giro), tronco)
				outra.rotation = Vector3(PI / 2.0, giro, 0)
		var cume := PrismMesh.new()
		cume.size = Vector3(10.0, 3.4, 8.6)
		peca(cume, base + Vector3(0, 5.9, 0), couro).rotation.y = giro
		peca(caixa_mesh(Vector3(2.0, 3.0, 0.4)), base + Vector3(0, 1.5, 3.7).rotated(Vector3.UP, giro), cor(Color("#1a120c")), 80.0, false).rotation.y = giro

	# totens de ossos e rochas
	for p in [Vector3(185, 0, -420), Vector3(216, 0, -420), Vector3(130, 0, -478), Vector3(215, 0, -495), Vector3(80, 0, -458)]:
		cilindro(0.35, 0.5, 5.0, p + Vector3(0, 2.5, 0), tronco)
		for i in 3:
			var braco := peca(cilindro_mesh(0.1, 0.16, 2.4 - i * 0.4, 5), p + Vector3(0, 2.4 + i * 0.9, 0), osso, 100.0)
			braco.rotation.z = PI / 2.0
		var cranio := SphereMesh.new()
		cranio.radius = 0.55
		cranio.height = 0.95
		peca(cranio, p + Vector3(0, 5.4, 0), osso, 110.0)
		for s in [-1.0, 1.0]:
			var chifre := peca(cilindro_mesh(0.0, 0.18, 1.1, 5), p + Vector3(s * 0.6, 5.9, 0), osso, 100.0)
			chifre.rotation.z = -s * 0.8

	# arena: anel de rochas em volta de um fosso de terra batida
	var arena := Vector3(255, 0, -470)
	chao(Rect2(arena.x - 14, arena.z - 14, 28, 28), terra, 0.05)
	peca(cilindro_mesh(13.0, 13.0, 0.04, 40), arena + Vector3(0, 0.07, 0), textura("grama", 3.0, Color(0.42, 0.28, 0.2)), 130.0, false)
	for i in 26:
		var a := TAU * i / 26.0
		if absf(wrapf(a - PI, -PI, PI)) < 0.4:
			continue
		var p := arena + Vector3(cos(a), 0, sin(a)) * 15.0
		var e := _rng.randf_range(1.2, 2.2)
		var pedregulho := peca(Natureza.pedregulho(i % 3), p + Vector3(0, e * 0.5, 0), Natureza.material_rocha(0.2), 130.0)
		pedregulho.scale = Vector3(e, e * 1.4, e)
		solido(forma_cilindro(e * 0.8, 3.0), p + Vector3(0, 1.5, 0))
		if i % 4 == 0:
			var estaca := peca(cilindro_mesh(0.0, 0.2, 2.8, 5), p + Vector3(0, e + 1.6, 0), osso, 100.0)
			estaca.rotation.z = _rng.randf_range(-0.3, 0.3)

	for p in [Vector3(160, 0, -455), Vector3(228, 0, -455), Vector3(120, 0, -465), Vector3(255, 0, -470)]:
		fogueira(p, 1.8)
	for i in 26:
		var onde := Vector3(_rng.randf_range(110, 270), 0, _rng.randf_range(-520, -420))
		if absf(onde.x - 200) < 7 or absf(onde.z + 470) < 7:
			continue
		adereco(["Barrel", "Crate_Wooden", "Bag", "Cage_Small", "Vase_Rubble_Medium"][i % 5], onde, _rng.randf() * TAU, 2.2, Vector3(1.4, 1.6, 1.4))

	var livres := [Rect2(192, -480, 16, 80), Rect2(61, -478, 145, 16), Rect2(arena.x - 18, arena.z - 18, 36, 36), Rect2(100, -520, 185, 105)]
	espalhar(Natureza.pinheiro(2), 130, ret().grow(-4), Vector2(1.1, 1.8), 130.0, livres, 0.4)
	espalhar(Natureza.pedregulho(2), 90, ret().grow(-3), Vector2(0.4, 1.8), 90.0, livres.slice(0, 3), 0.7)
	espalhar(Natureza.capim(), 1200, ret().grow(-2), Vector2(0.8, 1.8), 32.0, livres.slice(0, 2), 0.0, folhagem(1.5, Color(0.9, 0.7, 0.35)))
	placa(Vector3(205, 0, -406), "Terras dos Ogros")
