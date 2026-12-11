class_name Acampamento
extends RegiaoBase
## O acampamento dos bandidos, na clareira a oeste da trilha: tendas, fogueiras, torre de vigia,
## paliçada quebrada, carroças e barricadas. Fica dentro da floresta (não é uma região à parte).

const MEIO := Vector3(-76, 0, -190)


func montar() -> void:
	var madeira := textura("madeira", 1.4, Color(0.78, 0.66, 0.55))
	var pano := [cor(Color("#7a3b2c")), cor(Color("#8a7a54")), cor(Color("#4f5b45"))]
	chao(Rect2(MEIO.x - 13, MEIO.z - 13, 26, 26), textura("grama", 3.0, Color(0.72, 0.58, 0.4)), 0.03)
	fogueira(MEIO, 1.4)
	for i in 5:
		var a := TAU * i / 5.0 + 0.9
		var p := MEIO + Vector3(cos(a), 0, sin(a)) * 9.0
		var giro := atan2(-cos(a), -sin(a))
		var lona := PrismMesh.new()
		lona.size = Vector3(3.6, 2.2, 3.4)
		var tenda := peca(lona, p + Vector3(0, 1.1, 0), pano[i % 3], 110.0)
		tenda.rotation.y = giro
		solido(forma_caixa(Vector3(3.2, 1.8, 3.0)), p + Vector3(0, 0.9, 0), giro)
		var porta := peca(caixa_mesh(Vector3(0.9, 1.2, 0.05)), p + Vector3(0, 0.55, 0), cor(Color("#1b1410")), 60.0, false)
		porta.rotation.y = giro
		porta.position += Vector3(0, 0, 1.72).rotated(Vector3.UP, giro)

	# paliçada de estacas em volta, com falhas; aberta do lado da trilha (leste)
	var estacas: Array[Transform3D] = []
	for i in 96:
		var a := TAU * i / 96.0
		if absf(wrapf(a, -PI, PI)) < 0.42 or (i % 19) in [4, 5, 6]:
			continue
		var p := MEIO + Vector3(cos(a), 0, sin(a)) * 15.0
		var e := _rng.randf_range(0.75, 1.15)
		var torta := Basis(Vector3(_rng.randf_range(-1, 1), 0, _rng.randf_range(-1, 1)).normalized(), _rng.randf_range(0.0, 0.14))
		estacas.append(Transform3D(torta.scaled(Vector3(1, e, 1)), p + Vector3(0, 1.1 * e, 0)))
		solido(forma_cilindro(0.3, 2.4), p + Vector3(0, 1.2, 0))
	copias(cilindro_mesh(0.02, 0.28, 2.4, 6), madeira, estacas, 110.0)

	# torre de vigia
	var torre_em := MEIO + Vector3(-9, 0, 8)
	for x in [-1.4, 1.4]:
		for z in [-1.4, 1.4]:
			cilindro(0.18, 0.22, 7.0, torre_em + Vector3(x, 3.5, z), madeira)
	peca(caixa_mesh(Vector3(4.0, 0.25, 4.0)), torre_em + Vector3(0, 6.2, 0), madeira, 120.0)
	for lado in [Vector3(0, 0, 1.9), Vector3(0, 0, -1.9), Vector3(1.9, 0, 0), Vector3(-1.9, 0, 0)]:
		peca(caixa_mesh(Vector3(4.0, 0.9, 0.15) if lado.x == 0 else Vector3(0.15, 0.9, 4.0)), torre_em + lado + Vector3(0, 6.9, 0), madeira, 100.0)
	var teto := PrismMesh.new()
	teto.size = Vector3(4.6, 1.2, 4.6)
	peca(teto, torre_em + Vector3(0, 8.7, 0), pano[0], 120.0)

	# carroças, barricadas e o que eles roubaram
	for c in [[Vector3(7, 0, 7), 0.7], [Vector3(-6, 0, -9), 2.4]]:
		adereco("Stall_Cart_Empty", MEIO + c[0], c[1], 1.3, Vector3(1.8, 1.4, 1.6))
	for c in [[Vector3(14.5, 0, 6.5), 1.9], [Vector3(14.5, 0, -6.5), 1.2]]:
		for i in 4:
			var tora := caixa(Vector3(0.28, 2.0, 0.28), MEIO + c[0] + Vector3(0, 0.6, (i - 1.5) * 0.7), madeira, Vector3(0.0, 0.0, 0.75 if i % 2 else -0.75), false)
			tora.position.x += 0.1 * i
		solido(forma_caixa(Vector3(0.8, 1.1, 2.8)), MEIO + c[0] + Vector3(0, 0.55, 0))
	for i in 12:
		var a := _rng.randf() * TAU
		var p := MEIO + Vector3(cos(a), 0, sin(a)) * _rng.randf_range(4.0, 12.0)
		adereco(["Crate_Wooden", "Barrel", "Bag", "Chest_Wood", "Bench", "Coin_Pile"][i % 6], p, _rng.randf() * TAU, 1.1, Vector3(0.7, 0.8, 0.7) if i % 6 != 5 else Vector3.ZERO)
	adereco("Cage_Small", MEIO + Vector3(3, 0, -10), 0.4, 2.4, Vector3(1.4, 1.6, 1.4))
	placa(Vector3(-60, 0, -187), "Fora daqui!", PI / 2.0)
