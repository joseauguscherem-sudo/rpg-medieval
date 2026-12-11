class_name RuinasDosDragoes
extends RegiaoBase
## Ao norte de tudo: a cidade antiga destruída, a mega caverna aberta por cima e os quatro
## nichos elementais (fogo, gelo, raio e veneno), um pra cada dragão.

const CAVERNA_MEIO := Vector3(-55, 0, -575)
## Elemento → [lugar do nicho, cor].
const NICHOS := {
	"fogo": [Vector3(-130, 0, -535), Color("#ff6a1c")],
	"gelo": [Vector3(-130, 0, -625), Color("#8fdcff")],
	"raio": [Vector3(20, 0, -625), Color("#ffe23d")],
	"veneno": [Vector3(20, 0, -535), Color("#7fe03a")],
}


func montar() -> void:
	var cinza := textura("rocha", 3.0, Color(0.62, 0.55, 0.52))
	var ruina := textura("parede", 2.4, Color(0.6, 0.54, 0.5))
	chao(ret(), textura("rocha", 6.0, Color(0.55, 0.42, 0.38)), 0.012)
	var estrada := textura("pedras", 3.0, Color(0.6, 0.5, 0.46))
	chao(Rect2(-49, -480, 8, 80), estrada, 0.02)
	chao(Rect2(-45, -474, 105, 8), estrada, 0.022)

	# cidade destruída: paredes quebradas, colunas caídas e entulho
	var quadras := Rect2(-150, -505, 190, 85)
	var feitas := 0
	while feitas < 46:
		var p := Vector2(_rng.randf_range(quadras.position.x, quadras.end.x), _rng.randf_range(quadras.position.y, quadras.end.y))
		if absf(p.x + 45) < 9.0 or (p.x > -45 and absf(p.y + 470) < 9.0):
			continue
		feitas += 1
		var giro := _rng.randf_range(-0.2, 0.2) + (PI / 2.0 if _rng.randf() < 0.5 else 0.0)
		var comp := _rng.randf_range(4.0, 10.0)
		var base := Vector3(p.x, 0, p.y)
		var pedacos := int(comp / 1.8)
		for i in pedacos:
			var alto := _rng.randf_range(0.8, 5.5)
			caixa(Vector3(1.85, alto, 1.0), base + Vector3((i - pedacos / 2.0) * 1.8, alto / 2.0, 0).rotated(Vector3.UP, giro), ruina, Vector3(0, giro, 0))
		if feitas % 3 == 0:
			var coluna := base + Vector3(_rng.randf_range(-4, 4), 0, 4.0)
			var alto := _rng.randf_range(2.0, 8.0)
			cilindro(0.7, 0.8, alto, coluna + Vector3(0, alto / 2.0, 0), cinza, true, 9)
			var caida := peca(cilindro_mesh(0.65, 0.7, 4.0, 9), coluna + Vector3(2.5, 0.65, 1.5), cinza, 110.0)
			caida.rotation = Vector3(PI / 2.0, _rng.randf() * TAU, 0)
	var marca := Node3D.new()
	marca.position = Vector3(-55, 0, -462)
	add_child(marca)
	marcar_no_mapa(marca, Vector2(180, 74), Color(0.5, 0.4, 0.36))

	# a mega caverna: anel de rochas gigantes e arcos por cima, com a entrada pro sul
	for i in 54:
		var a := TAU * i / 54.0
		if absf(wrapf(a - PI / 2.0, -PI, PI)) < 0.24:
			continue
		var p := CAVERNA_MEIO + Vector3(cos(a) * 98.0, 0, sin(a) * 74.0)
		var e := _rng.randf_range(5.0, 8.0)
		peca(Natureza.pedregulho(i % 3), p + Vector3(0, e * 0.8, 0), Natureza.material_rocha(0.05), 190.0).scale = Vector3(e, e * 2.0, e)
		solido(forma_cilindro(e * 0.85, 12.0), p + Vector3(0, 6.0, 0))
	for z in [-600.0, -555.0]:
		var anterior := Vector3.ZERO
		for k in 13:
			var a := PI * k / 12.0
			var ponto := Vector3(CAVERNA_MEIO.x + cos(a) * 70.0, sin(a) * 34.0, z)
			if k > 0:
				var arco := peca(cilindro_mesh(3.4, 3.4, anterior.distance_to(ponto) + 2.0, 7), (anterior + ponto) * 0.5, Natureza.material_rocha(0.0), 190.0)
				arco.quaternion = Quaternion(Vector3.UP, (ponto - anterior).normalized())
			anterior = ponto

	# nichos elementais
	for nome: String in NICHOS:
		var onde: Vector3 = NICHOS[nome][0]
		var tom: Color = NICHOS[nome][1]
		var brilho := brilhante(tom, 1.5)
		var disco := peca(cilindro_mesh(15.0, 15.0, 0.05, 36), onde + Vector3(0, 0.06, 0), textura("rocha", 3.0, tom.darkened(0.45)), 150.0, false)
		disco.name = "Nicho_" + nome
		for i in 14:
			var a := TAU * i / 14.0
			var p := onde + Vector3(cos(a), 0, sin(a)) * _rng.randf_range(13.0, 16.0)
			var e := _rng.randf_range(0.8, 2.4)
			var cristal := peca(cilindro_mesh(0.0, 0.5 * e, 2.8 * e, 5), p + Vector3(0, 1.1 * e, 0), brilho, 130.0, false)
			cristal.rotation = Vector3(_rng.randf_range(-0.35, 0.35), 0, _rng.randf_range(-0.35, 0.35))
		for i in 5:
			var p := onde + Vector3(_rng.randf_range(-9, 9), 0.09, _rng.randf_range(-9, 9))
			peca(cilindro_mesh(1.8, 2.2, 0.05, 12), p, brilho, 90.0, false)
		luz(onde + Vector3(0, 5, 0), tom, 3.0, 24.0)
	peca(cilindro_mesh(8.0, 9.0, 0.5, 24), CAVERNA_MEIO + Vector3(0, 0.1, 0), cinza, 150.0, false)
	for i in 120:
		var p := CAVERNA_MEIO + Vector3(_rng.randf_range(-70, 70), 0.1, _rng.randf_range(-55, 55))
		var o := peca(cilindro_mesh(0.07, 0.07, _rng.randf_range(0.6, 2.0), 5), p, cor(Color("#cfc3a4")), 60.0, false)
		o.rotation = Vector3(PI / 2.0, _rng.randf() * TAU, 0)
	espalhar(Natureza.pedregulho(2), 80, Rect2(-160, -655, 215, 150), Vector2(0.5, 2.0), 100.0, [Rect2(-60, -520, 30, 40)], 0.7)
	espalhar(Natureza.arvore_seca(), 40, quadras, Vector2(0.8, 1.4), 110.0, [Rect2(-52, -505, 14, 90), Rect2(-45, -478, 105, 16)], 0.3)
	placa(Vector3(-39, 0, -406), "Ruínas dos Dragões. Volte.")
