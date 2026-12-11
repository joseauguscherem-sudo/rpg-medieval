class_name Mistwatch
extends RegiaoBase
## Cidade sobre as águas e a névoa: casas em palafitas, torres ligadas por pontes,
## doca arcana com faróis e o santuário da névoa. Sem inimigos.

const MEIO := Vector3(200, 0, -125)


func montar() -> void:
	var madeira := textura("madeira", 1.6, Color(0.82, 0.8, 0.78))
	var parede := textura("parede", 2.0, Color(0.72, 0.82, 0.9))
	var telhado := textura("telhado", 1.8, Color(0.38, 0.62, 0.66))
	var pedra := textura("rocha", 2.2, Color(0.86, 0.94, 1.05))
	var arcano := brilhante(Color("#6fd6ff"), 1.8)
	chao(ret(), textura("grama", 4.0, Color(0.74, 0.86, 0.84)), 0.011)
	var lagoa := Rect2(MEIO.x - 62, MEIO.z - 55, 124, 110)
	agua(lagoa, 0.04)

	# passarelas: da floresta (oeste) à praça, e dela pros dois outros portões
	for tabuado in [Rect2(110, -113.5, 92, 7), Rect2(196.5, -200, 7, 147), Rect2(188, -137, 24, 24), Rect2(165, -170, 36, 5), Rect2(199, -92, 42, 5)]:
		chao(tabuado, madeira, 0.07)
		var passo := 7.0
		var x := 0.0
		while x < maxf(tabuado.size.x, tabuado.size.y):
			var deitado: bool = tabuado.size.x > tabuado.size.y
			for lado in [0.0, 1.0]:
				var p := Vector3(tabuado.position.x + (x if deitado else lado * tabuado.size.x), 0.35,
					tabuado.position.y + (lado * tabuado.size.y if deitado else x))
				peca(cilindro_mesh(0.13, 0.16, 0.8, 6), p, madeira, 70.0)
			x += passo

	# casas sobre palafitas
	for c in [[Vector3(-34, 0, -26), 0.0], [Vector3(-18, 0, -34), 0.3], [Vector3(-42, 0, 22), PI], [Vector3(-22, 0, 32), PI - 0.3],
			[Vector3(30, 0, -30), -0.4], [Vector3(46, 0, -14), -PI / 2.0], [Vector3(34, 0, 30), PI + 0.4], [Vector3(-48, 0, -4), PI / 2.0]]:
		var base: Vector3 = MEIO + c[0]
		for x in [-3.0, 3.0]:
			for z in [-2.4, 2.4]:
				cilindro(0.22, 0.25, 2.4, base + Vector3(x, 1.2, z).rotated(Vector3.UP, c[1]) + Vector3.ZERO, madeira)
		caixa(Vector3(8.4, 0.25, 7.0), base + Vector3(0, 2.5, 0), madeira, Vector3(0, c[1], 0))
		casa(base + Vector3(0, 2.6, 0), 6.4, 3.4, 5.2, c[1], parede, telhado)
		luz(base + Vector3(0, 2.0, 0) + Vector3(0, 0, 3.6).rotated(Vector3.UP, c[1]), Color(0.55, 0.85, 1.0), 1.0, 6.0)

	# torres com pontes altas
	var topos: Array[Vector3] = []
	for c in [Vector3(-16, 0, -18), Vector3(16, 0, -18), Vector3(16, 0, 18), Vector3(-16, 0, 18)]:
		torre(MEIO + c, 3.0, 13.0, pedra, telhado)
		topos.append(MEIO + c + Vector3(0, 9.0, 0))
	for i in 4:
		var a := topos[i]
		var b := topos[(i + 1) % 4]
		if i == 3:
			continue                                   # o lado da passarela fica aberto
		var meio := (a + b) * 0.5
		var giro := atan2(-(b - a).z, (b - a).x)
		caixa(Vector3(a.distance_to(b) - 5.0, 0.35, 2.2), meio, madeira, Vector3(0, giro, 0), false)
		for s in [-1.0, 1.0]:
			caixa(Vector3(a.distance_to(b) - 5.0, 0.18, 0.15), meio + Vector3(0, 0.9, s * 1.0).rotated(Vector3.UP, giro), madeira, Vector3(0, giro, 0), false)

	# doca arcana e faróis
	for f in [Vector3(52, 0, 38), Vector3(-52, 0, -44)]:
		var base: Vector3 = MEIO + f
		cilindro(2.0, 3.0, 11.0, base + Vector3(0, 5.5, 0), pedra)
		peca(cilindro_mesh(2.6, 2.6, 0.5, 12), base + Vector3(0, 11.2, 0), pedra)
		peca(cilindro_mesh(0.0, 1.0, 2.0, 6), base + Vector3(0, 12.6, 0), arcano, 150.0, false)
		peca(cilindro_mesh(1.0, 0.0, 1.0, 6), base + Vector3(0, 11.1 + 0.5, 0), arcano, 150.0, false)
		luz(base + Vector3(0, 12.5, 0), Color(0.45, 0.85, 1.0), 3.0, 22.0)
	chao(Rect2(MEIO.x + 24, MEIO.z + 36, 22, 4), madeira, 0.08)
	for i in 3:
		var barco := MEIO + Vector3(28 + i * 7, 0.25, 43)
		caixa(Vector3(1.8, 0.5, 4.6), barco, madeira, Vector3(0, 0.1 * i, 0), false)
		peca(cilindro_mesh(0.06, 0.08, 3.2, 6), barco + Vector3(0, 1.7, 0), madeira, 90.0)

	# santuário da névoa: círculo de pedras com um cristal no meio
	var santuario := MEIO + Vector3(0, 0, -45)
	chao(Rect2(santuario.x - 10, santuario.z - 10, 20, 20), textura("pedras", 3.0, Color(0.8, 0.9, 1.0)), 0.09)
	for i in 9:
		var a := TAU * i / 9.0
		if absf(sin(a)) < 0.35 and cos(a) < 0.0:
			continue
		var p := santuario + Vector3(cos(a), 0, sin(a)) * 8.0
		caixa(Vector3(1.0, 4.2, 1.0), p + Vector3(0, 2.1, 0), pedra, Vector3(0, -a, 0))
		peca(cilindro_mesh(0.0, 0.3, 0.6, 4), p + Vector3(0, 4.6, 0), arcano, 90.0, false)
	peca(cilindro_mesh(0.0, 1.0, 2.6, 6), santuario + Vector3(0, 3.0, 0), arcano, 150.0, false)
	peca(cilindro_mesh(1.0, 0.0, 1.2, 6), santuario + Vector3(0, 1.1, 0), arcano, 150.0, false)
	luz(santuario + Vector3(0, 3.0, 0), Color(0.5, 0.85, 1.0), 2.4, 14.0)
	var nevoa := Efeitos.particulas(Color(0.8, 0.92, 1.0, 0.35), 90, 26.0, 0.25, 0.7)
	nevoa.gravity = Vector3.ZERO
	nevoa.lifetime = 6.0
	nevoa.position = MEIO + Vector3(0, 0.6, -30)
	nevoa.visibility_range_end = 90.0
	add_child(nevoa)

	# banca da alquimista na praça
	var banca := MEIO + Vector3(-6, 0, -2)
	adereco("Table_Large", banca, 0.0, 1.0, Vector3(2.4, 1.0, 1.0))
	adereco("Cauldron", banca + Vector3(-2.2, 0, -0.4), 0.0, 1.1, Vector3(0.9, 1.0, 0.9))
	adereco("Bookcase_2", banca + Vector3(0.6, 0, -2.2), 0.0, 1.0, Vector3(1.6, 2.2, 0.5))
	for i in 4:
		adereco(["Potion_1", "Potion_2", "SmallBottles_1", "Potion_1"][i], banca + Vector3(-0.8 + i * 0.5, 0.92, 0.1), i * 1.3, 1.3)

	placa(Vector3(122, 0, -104), "Mistwatch", -PI / 2.0)
	var fora := [lagoa.grow(3.0), Rect2(110, -120, 40, 22), Rect2(190, -205, 20, 24), Rect2(190, -66, 20, 14)]
	espalhar(Natureza.betula(), 60, ret().grow(-5), Vector2(0.9, 1.3), 130.0, fora, 0.2)
	espalhar(Natureza.capim(), 900, lagoa.grow(2.0), Vector2(1.2, 2.2), 36.0, [lagoa.grow(-6.0), Rect2(190, -200, 20, 147), Rect2(110, -118, 95, 16)])
