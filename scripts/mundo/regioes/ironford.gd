class_name Ironford
extends RegiaoBase
## Cidade-fortaleza de pedra: muralhas com ameias, torre de menagem, quartel e armaria,
## pátio e pontes sobre o fosso. Sem inimigos.

const MEIO := Vector3(-200, 0, -122)


func montar() -> void:
	var pedra := textura("rocha", 2.2, Color(1.1, 1.08, 1.05))
	var tijolo := textura("parede", 2.0, Color(0.82, 0.8, 0.78))
	var telhado := textura("telhado", 1.8, Color(0.55, 0.6, 0.75))
	var piso := textura("pedras", 3.0, Color(0.85, 0.85, 0.88))
	var madeira := textura("madeira", 1.6)
	chao(ret(), textura("grama", 4.0, Color(0.86, 0.9, 0.8)), 0.011)

	# fosso em volta, com ponte nos três portões
	for lado in [Rect2(MEIO.x - 44, MEIO.z - 39, 88, 7), Rect2(MEIO.x - 44, MEIO.z + 32, 88, 7),
			Rect2(MEIO.x - 44, MEIO.z - 32, 7, 64), Rect2(MEIO.x + 37, MEIO.z - 32, 7, 64)]:
		agua(lado, 0.045)
	for ponte in [[Vector3(40.5, 0, 0), Vector3(9, 0.12, 7)], [Vector3(0, 0, 35.5), Vector3(7, 0.12, 9)], [Vector3(0, 0, -35.5), Vector3(7, 0.12, 9)]]:
		peca(caixa_mesh(ponte[1]), MEIO + ponte[0] + Vector3(0, 0.07, 0), madeira, 120.0, false)
		for s in [-1.0, 1.0]:
			var ao_longo: bool = ponte[1].x > ponte[1].z
			var onde: Vector3 = MEIO + ponte[0] + (Vector3(0, 0.55, s * 3.3) if ao_longo else Vector3(s * 3.3, 0.55, 0))
			peca(caixa_mesh(Vector3(9, 0.18, 0.18) if ao_longo else Vector3(0.18, 0.18, 9)), onde, madeira, 80.0)

	# muralha com portões a leste (de quem vem da floresta), sul e norte
	chao(Rect2(MEIO.x - 36, MEIO.z - 31, 72, 62), piso, 0.02)
	var cantos := [Vector3(-35, 0, -30), Vector3(35, 0, -30), Vector3(35, 0, 30), Vector3(-35, 0, 30)]
	for c: Vector3 in cantos:
		torre(MEIO + c, 4.0, 10.0, pedra, telhado)
	muralha(MEIO + cantos[0], MEIO + Vector3(-4.5, 0, -30), 6.0, 2.2, pedra)
	muralha(MEIO + Vector3(4.5, 0, -30), MEIO + cantos[1], 6.0, 2.2, pedra)
	muralha(MEIO + cantos[1], MEIO + Vector3(35, 0, -4.5), 6.0, 2.2, pedra)
	muralha(MEIO + Vector3(35, 0, 4.5), MEIO + cantos[2], 6.0, 2.2, pedra)
	muralha(MEIO + cantos[2], MEIO + Vector3(4.5, 0, 30), 6.0, 2.2, pedra)
	muralha(MEIO + Vector3(-4.5, 0, 30), MEIO + cantos[3], 6.0, 2.2, pedra)
	muralha(MEIO + cantos[3], MEIO + cantos[0], 6.0, 2.2, pedra)
	for portao in [Vector3(35, 0, -5.5), Vector3(35, 0, 5.5), Vector3(-5.5, 0, 30), Vector3(5.5, 0, 30), Vector3(-5.5, 0, -30), Vector3(5.5, 0, -30)]:
		torre(MEIO + portao, 1.7, 7.5, pedra)

	# torre de menagem no fundo do pátio
	var menagem := MEIO + Vector3(-20, 0, 0)
	var corpo := bloco(Vector3(15, 15, 17), menagem + Vector3(0, 7.5, 0), pedra)
	marcar_no_mapa(corpo, Vector2(15, 17), Color(0.45, 0.45, 0.5))
	for c in [Vector3(-7.5, 0, -8.5), Vector3(7.5, 0, -8.5), Vector3(-7.5, 0, 8.5), Vector3(7.5, 0, 8.5)]:
		torre(menagem + c, 2.4, 18.0, pedra, telhado)
	peca(caixa_mesh(Vector3(0.3, 4.4, 3.4)), menagem + Vector3(7.6, 2.2, 0), madeira)
	for z in [-5.0, 5.0]:
		adereco("Banner_1", menagem + Vector3(7.75, 7.5, z), PI / 2.0, 1.8)
		peca(caixa_mesh(Vector3(0.1, 1.6, 1.0)), menagem + Vector3(7.55, 10.5, z * 0.6), cor(Color("#f2c87a"), true), 100.0, false)

	# quartel e armaria
	casa(MEIO + Vector3(2, 0, -20), 12, 5.0, 8, 0.0, tijolo, telhado)
	casa(MEIO + Vector3(20, 0, -20), 10, 5.0, 8, 0.0, tijolo, telhado)
	casa(MEIO + Vector3(20, 0, 20), 11, 4.6, 8, PI, tijolo, telhado)
	for i in 4:
		adereco("WeaponStand", MEIO + Vector3(-1.0 + i * 2.2, 0, -14.6), 0.0, 1.1, Vector3(1.4, 1.2, 0.5))
	for i in 3:
		adereco("Dummy", MEIO + Vector3(8 + i * 3.4, 0, -9), 0.0, 1.0, Vector3(0.6, 1.8, 0.6))

	# forja a céu aberto, onde fica o ferreiro
	var forja := MEIO + Vector3(1, 0, 18)
	for c in [Vector3(-3.2, 0, -2.6), Vector3(3.2, 0, -2.6), Vector3(-3.2, 0, 2.6), Vector3(3.2, 0, 2.6)]:
		cilindro(0.14, 0.16, 3.0, forja + c + Vector3(0, 1.5, 0), madeira)
	var cume := PrismMesh.new()
	cume.size = Vector3(7.4, 1.3, 6.2)
	peca(cume, forja + Vector3(0, 3.65, 0), telhado)
	adereco("Anvil_Log", forja + Vector3(-0.8, 0, -0.4), 0.4, 1.2, Vector3(0.9, 0.9, 0.9))
	adereco("Workbench", forja + Vector3(2.0, 0, 1.2), PI, 1.1, Vector3(2.0, 1.0, 0.8))
	fogueira(forja + Vector3(-2.3, 0, 1.2), 0.8)

	# feira no pátio
	adereco("Stall_Empty", MEIO + Vector3(18, 0, 7), -PI / 2.0, 1.2, Vector3(1.4, 1.4, 2.6))
	adereco("Stall_Cart_Empty", MEIO + Vector3(12, 0, 9), 0.8, 1.2, Vector3(1.6, 1.2, 1.4))
	for i in 10:
		var onde := MEIO + Vector3(_rng.randf_range(-8, 28), 0, _rng.randf_range(11, 14)) if i % 2 else MEIO + Vector3(_rng.randf_range(26, 31), 0, _rng.randf_range(-16, -10))
		adereco(["Barrel", "Crate_Wooden", "Barrel_Apples", "Bag"][i % 4], onde, _rng.randf() * TAU, 1.1, Vector3(0.8, 1.0, 0.8))
	cilindro(2.6, 2.8, 0.9, MEIO + Vector3(8, 0.45, 0), pedra)
	peca(cilindro_mesh(2.1, 2.1, 0.1, 20), MEIO + Vector3(8, 0.92, 0), cor(Color("#3f86a8")), 100.0, false)

	# estrada da passagem da floresta até o portão, e árvores do lado de fora
	chao(Rect2(-157, MEIO.z - 3.5, 47, 7), piso, 0.025)
	placa(Vector3(-122, 0, -108), "Ironford", PI / 2.0)
	var fora := [Rect2(MEIO.x - 50, MEIO.z - 45, 100, 90), Rect2(-160, -135, 50, 26), Rect2(-210, -62, 20, 12), Rect2(-210, -205, 20, 14)]
	espalhar(Natureza.carvalho(0), 55, ret().grow(-5), Vector2(0.9, 1.4), 130.0, fora, 0.38)
	espalhar(Natureza.arbusto(0), 140, ret().grow(-3), Vector2(0.7, 1.5), 60.0, fora)
	espalhar(Natureza.capim(), 1600, ret().grow(-2), Vector2(0.7, 1.5), 34.0, fora)
