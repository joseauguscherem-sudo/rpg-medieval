class_name MontanhasDosAnoes
extends RegiaoBase
## Montanha escalável a pé (três patamares ligados por rampas), a vila anã no alto,
## o portão da forja na rocha e as ruínas do mirante. Os anões são amigáveis.

const MEIO := Vector3(-205, 0, -325)
## Patamar: [meia largura x, meia largura z, altura do piso].
const PATAMARES := [[52.0, 60.0, 5.0], [34.0, 42.0, 10.0], [17.0, 22.0, 15.0]]


func montar() -> void:
	var rocha := textura("rocha", 3.0, Color(0.95, 0.88, 0.78))
	var topo := textura("grama", 3.0, Color(0.72, 0.76, 0.56))
	var pedra := textura("parede", 2.0, Color(0.74, 0.66, 0.56))
	var telhado := textura("telhado", 1.6, Color(0.75, 0.55, 0.4))
	var madeira := textura("madeira", 1.4)
	chao(ret(), textura("grama", 4.0, Color(0.78, 0.74, 0.56)), 0.012)
	var terra := textura("pedras", 3.0, Color(0.74, 0.62, 0.48))
	chao(Rect2(-143, -303.5, 32, 7), terra, 0.02)
	chao(Rect2(-203.5, -262, 7, 62), terra, 0.022)

	for p: Array in PATAMARES:
		var base: float = p[2] - 5.0
		caixa(Vector3(p[0] * 2.0, 5.0, p[1] * 2.0), MEIO + Vector3(0, base + 2.5, 0), Natureza.material_rocha(0.45))
		peca(caixa_mesh(Vector3(p[0] * 2.0, 0.06, p[1] * 2.0)), MEIO + Vector3(0, p[2] + 0.03, 0), topo, 160.0, false)
		# pedregulhos nas quinas pra não parecer caixa
		var quantos := int((p[0] + p[1]) * 0.9)
		for i in quantos:
			var a := TAU * i / quantos
			var borda := Vector3(clampf(cos(a) * 1.45, -1.0, 1.0) * p[0], base + _rng.randf_range(0.5, 3.0), clampf(sin(a) * 1.45, -1.0, 1.0) * p[1])
			if absf(borda.x - p[0]) < 1.0 and absf(borda.z) < 16.0:
				continue
			if absf(borda.z - p[1]) < 1.0 and absf(borda.x) < 16.0:
				continue
			var e := _rng.randf_range(1.4, 3.4)
			var rochedo := peca(Natureza.pedregulho(i % 3), MEIO + borda, Natureza.material_rocha(0.4), 160.0)
			rochedo.scale = Vector3(e, e * _rng.randf_range(0.9, 1.7), e)
			rochedo.rotation = Vector3(_rng.randf_range(-0.3, 0.3), _rng.randf() * TAU, _rng.randf_range(-0.3, 0.3))
	var no_alto: Array[Transform3D] = []
	for i in 22:
		var e := _rng.randf_range(0.5, 0.85)
		var onde := MEIO + Vector3(_rng.randf_range(36.0, 50.0), 5.0, (1.0 if i % 2 else -1.0) * _rng.randf_range(14.0, 56.0))
		no_alto.append(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * e), onde))
	copias(Natureza.pinheiro(1), null, no_alto, 160.0)
	# rampas: leste (do chão), sul (1º → 2º) e leste (2º → topo); todas a uns 20 graus
	_rampa(MEIO + Vector3(52.0, 0, 0), Vector3(1, 0, 0), 5.0, 0.0, rocha)
	_rampa(MEIO + Vector3(0, 0, 42.0), Vector3(0, 0, 1), 5.0, 5.0, rocha)
	_rampa(MEIO + Vector3(17.0, 0, 0), Vector3(1, 0, 0), 5.0, 10.0, rocha)
	var marca := Node3D.new()
	marca.position = MEIO
	add_child(marca)
	marcar_no_mapa(marca, Vector2(104, 120), Color(0.58, 0.47, 0.36))

	# vila anã no primeiro patamar (lado norte e oeste)
	var piso := 5.0
	for c: Array in [[Vector3(-43, piso, -44), 0.5], [Vector3(-44, piso, -14), PI / 2.0], [Vector3(-43, piso, 20), PI / 2.0],
			[Vector3(-12, piso, -52), 0.0], [Vector3(16, piso, -52), 0.0], [Vector3(-26, piso, 51), PI], [Vector3(30, piso, 49), PI - 0.4]]:
		casa(MEIO + c[0], 6.0, 2.8, 5.0, c[1], pedra, telhado)
	for p in [Vector3(-42, piso, 4), Vector3(8, piso, -50)]:
		fogueira(MEIO + p, 1.0)
	for i in 14:
		var onde := MEIO + Vector3(-37.0, piso, -34.0 + i * 4.6)
		if i % 4 == 2:
			continue
		adereco(["Barrel", "Crate_Wooden", "Bench", "Barrel_Apples"][i % 4], onde, _rng.randf() * TAU, 0.95, Vector3(0.7, 0.8, 0.7))

	# portão da forja na parede do segundo patamar
	var portao := MEIO + Vector3(-34.2, piso, 0)
	for z in [-3.6, 3.6]:
		caixa(Vector3(1.2, 4.6, 1.4), portao + Vector3(-0.4, 2.3, z), pedra)
		adereco("Torch_Metal", portao + Vector3(-1.1, 2.2, z), -PI / 2.0, 1.6)
		luz(portao + Vector3(-1.6, 3.0, z), Color(1.0, 0.6, 0.25), 1.8, 9.0)
	caixa(Vector3(1.4, 1.2, 8.6), portao + Vector3(-0.4, 5.1, 0), pedra)
	peca(caixa_mesh(Vector3(0.2, 4.4, 5.8)), portao + Vector3(0.0, 2.2, 0), brilhante(Color("#c4561c"), 0.8), 130.0, false)
	for z in [-1.4, 1.4]:
		peca(caixa_mesh(Vector3(0.28, 4.4, 2.6)), portao + Vector3(-0.15, 2.2, z), textura("madeira", 1.2, Color(0.45, 0.35, 0.28)))
	adereco("Anvil", portao + Vector3(-4.0, 0, -4.5), 0.6, 1.3, Vector3(0.9, 0.8, 0.6))
	adereco("Workbench", portao + Vector3(-3.6, 0, 4.8), -PI / 2.0, 1.0, Vector3(0.8, 1.0, 2.0))

	# ruínas e mirante no topo
	for i in 10:
		var a := TAU * i / 10.0
		if absf(wrapf(a, -PI, PI)) < 0.6:
			continue
		var alto := _rng.randf_range(1.2, 4.8)
		cilindro(0.55, 0.65, alto, MEIO + Vector3(cos(a) * 11.0, 15.0 + alto / 2.0, sin(a) * 14.0), pedra, true, 8)
	caixa(Vector3(7, 1.0, 1.2), MEIO + Vector3(-8, 15.5, -6), pedra, Vector3(0, 0.4, 0.1))
	peca(cilindro_mesh(0.0, 0.7, 1.8, 6), MEIO + Vector3(0, 17.6, 0), brilhante(Color("#ffc65a"), 1.8), 160.0, false)
	caixa(Vector3(2.0, 1.4, 2.0), MEIO + Vector3(0, 15.7, 0), pedra)
	luz(MEIO + Vector3(0, 18.5, 0), Color(1.0, 0.8, 0.4), 2.0, 16.0)

	# os anões
	for d: Array in [[Vector3(-38, piso, -6), 1.6], [Vector3(-39, piso, 8), -1.2], [Vector3(-6, piso, -46), 3.0], [Vector3(-38.5, piso, -2), -1.5], [Vector3(20, piso, 46), 0.2]]:
		_anao(MEIO + d[0], d[1])
	var livres := [Rect2(MEIO.x - 56, MEIO.z - 64, 112, 128), Rect2(-155, -312, 44, 24), Rect2(-212, -266, 24, 66)]
	espalhar(Natureza.pinheiro(0), 120, ret().grow(-4), Vector2(0.9, 1.6), 130.0, livres, 0.4)
	espalhar(Natureza.pedregulho(1), 130, ret().grow(-3), Vector2(0.4, 1.6), 90.0, livres, 0.7)
	espalhar(Natureza.capim(), 1100, ret().grow(-2), Vector2(0.8, 1.6), 32.0, livres)
	placa(Vector3(-122, 0, -293), "Montanhas dos Anões", PI / 2.0)


## Rampa de pedra descendo pra fora do patamar. "pe" é o ponto na parede; "sobe" a altura vencida.
func _rampa(pe: Vector3, para_fora: Vector3, sobe: float, base: float, mat: Material) -> void:
	var comp := 14.0                                  # 5 m de altura em 14 de chão: ~20 graus
	var inclina := atan2(sobe, comp)
	var meio := pe + para_fora * comp * 0.5 + Vector3(0, base + sobe * 0.5 - 0.4 * cos(inclina), 0)
	var tam := Vector3(sqrt(comp * comp + sobe * sobe) + 0.6, 0.8, 7.0)
	var giro := atan2(-para_fora.z, para_fora.x)
	var corpo := solido(forma_caixa(tam), meio)
	corpo.basis = Basis(Vector3.UP, giro) * Basis(Vector3.BACK, -inclina)
	malha(corpo, caixa_mesh(tam), Vector3.ZERO, mat, 160.0)


## Um anão: gente baixa e larga, de barba, parada na vila.
func _anao(onde: Vector3, giro: float) -> void:
	var corpo := CorpoHumano.new()
	var tom: Color = [Color(0.8, 0.6, 0.45), Color(0.55, 0.45, 0.4), Color(0.75, 0.4, 0.3)][_rng.randi_range(0, 2)]
	corpo.pecas = [["res://assets/3d/heroi/roupa.gltf", {"tinta": tom}], [Especies.CABECA, {}]]
	corpo.altura = 0.72
	corpo.position = onde
	corpo.rotation.y = giro
	corpo.scale = Vector3(1.28, 1.0, 1.28)
	add_child(corpo)
	var barba := MeshInstance3D.new()
	barba.mesh = cilindro_mesh(0.14, 0.02, 0.36, 7)
	barba.material_override = cor([Color("#8a4a22"), Color("#b9b2a6"), Color("#3c2a1c")][_rng.randi_range(0, 2)])
	barba.position = Vector3(0, 0.99, -0.13)
	barba.visibility_range_end = 60.0
	corpo.add_child(barba)
	solido(forma_cilindro(0.45, 1.3), onde + Vector3(0, 0.65, 0))
