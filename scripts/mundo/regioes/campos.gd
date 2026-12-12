class_name CamposDeOakhaven
extends RegiaoBase
## Ao sul da vila: o moinho (com as pás girando), sítios, plantações cercadas, feno e espantalho.


func montar() -> void:
	_moinho(Relevo.no_chao(Relevo.MOINHO.x, Relevo.MOINHO.y, 0.0))
	for s: Array in [[Vector2(-58, 96), 1.9, 6, 6, 2, "vila"], [Vector2(38, 112), -1.5, 4, 6, 1, "enxaimel"],
			[Vector2(46, 190), -2.0, 6, 6, 1, "reboco"], [Vector2(-52, 180), 1.2, 4, 4, 1, "vila"]]:
		var p := Relevo.no_chao(s[0].x, s[0].y, 0.0)
		casa_do_kit(p, s[1], s[2], s[3], s[4], s[5])
		fumaca(p + Vector3(0, s[4] * 3.0 + 5.0, 0))
		for k in 3:
			adereco(["Barrel", "Crate_Wooden", "Bag"][k], Relevo.no_chao(p.x + 5.0 + k * 0.9, p.z - 2.0 + k, 0.0), k * 1.4, 1.1, Vector3(0.8, 0.9, 0.8))
	_plantacao(Vector2(52, 138), Vector2(26, 20), "Grass_Wispy_Tall", "outono")
	_plantacao(Vector2(-86, 152), Vector2(22, 28), "Plant_1", "")
	_plantacao(Vector2(30, 66), Vector2(18, 16), "Flower_4_Group", "")
	_espantalho(Relevo.no_chao(52.0, 138.0, 0.0))
	var o := Obra.new(101)
	for p in [Vector2(-30, 108), Vector2(-52, 140), Vector2(20, 130)]:
		var base := Relevo.no_chao(p.x, p.y, 0.0)
		o.por("Prop_Wagon", base, _rng.randf() * TAU)
		solido(forma_caixa(Vector3(2.4, 1.5, 2.4)), base + Vector3(0, 0.75, 0))
	o.fechar(self, 200.0)
	var palha := cor(Color(0.84, 0.69, 0.28))
	for i in 18:
		var p := Relevo.no_chao(-30.0 + _rng.randf_range(-10, 10), 134.0 + _rng.randf_range(-12, 12) if i % 2 else 92.0 + _rng.randf_range(-8, 8), 0.0)
		if Relevo.estrada(p.x, p.z) > 0.02 or p.distance_to(Vector3(Relevo.MOINHO.x, 0, Relevo.MOINHO.y)) < 7.0:
			continue
		var rolo := peca(cilindro_mesh(0.7, 0.7, 1.0, 10), p + Vector3(0, 0.68, 0), palha, 140.0)
		rolo.rotation = Vector3(PI / 2.0, _rng.randf() * TAU, 0)
		solido(forma_cilindro(0.7, 1.3), p + Vector3(0, 0.65, 0))


func _moinho(p: Vector3) -> void:
	var pedra := pedra_tingida(Color(0.98, 0.94, 0.86))
	cilindro(2.7, 3.6, 12.0, p + Vector3(0, 6.0, 0), pedra, true, 12, 800.0)
	peca(cilindro_mesh(3.0, 3.0, 0.5, 12), p + Vector3(0, 12.1, 0), Obra.madeira(), 700.0)
	var o := Obra.new(103)
	o.por("Roof_Tower_RoundTiles", p + Vector3(0, 12.4, 0), 0.0, Vector3(1.15, 0.9, 1.15))
	o.por("Door_4_Round", p + Vector3(-0.55, 0, 3.52))
	o.por("DoorFrame_Round_WoodDark", p + Vector3(0, 0, 3.5))
	o.por("Window_Thin_Round1", p + Vector3(0, 5.0, 3.12))
	o.fechar(self, 700.0)
	# as pás
	var eixo := Node3D.new()
	eixo.position = p + Vector3(0, 10.2, 3.9)
	add_child(eixo)
	var madeira := Obra.madeira()
	var pano := cor(Color(0.93, 0.9, 0.8))
	for i in 4:
		var braco := Node3D.new()
		braco.rotation.z = TAU * i / 4.0
		eixo.add_child(braco)
		malha(braco, caixa_mesh(Vector3(0.22, 7.6, 0.18)), Vector3(0, 3.8, 0), madeira, 600.0)
		malha(braco, caixa_mesh(Vector3(1.5, 5.4, 0.04)), Vector3(0.85, 4.7, 0.02), pano, 600.0)
		for k in 7:
			malha(braco, caixa_mesh(Vector3(1.7, 0.09, 0.09)), Vector3(0.82, 2.1 + k * 0.88, 0.06), madeira, 160.0, false)
	malha(eixo, cilindro_mesh(0.4, 0.4, 0.9, 8), Vector3.ZERO, madeira, 300.0).rotation.x = PI / 2.0
	var gira := eixo.create_tween().set_loops()
	gira.tween_property(eixo, "rotation:z", TAU, 14.0).from(0.0)


func _plantacao(meio: Vector2, tam: Vector2, planta: String, variacao: String) -> void:
	var m := Vegetacao.modelo(planta, variacao, 1.6)
	var lugares: Array[Transform3D] = []
	var terra := Natureza.chao("terra")
	var x := meio.x - tam.x / 2.0 + 1.0
	while x < meio.x + tam.x / 2.0 - 0.5:
		var z := meio.y - tam.y / 2.0 + 0.8
		while z < meio.y + tam.y / 2.0 - 0.5:
			var p := Relevo.no_chao(x, z, -0.03)
			var e := _rng.randf_range(0.45, 0.7)
			lugares.append(Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * e), p) * (m[1] as Transform3D))
			z += 0.9
		x += 2.0
	copias(m[0], null, lugares, 60.0, false)
	# canteiros de terra
	var solo := StandardMaterial3D.new()
	solo.albedo_texture = terra
	solo.albedo_color = Color(0.75, 0.62, 0.5)
	solo.uv1_triplanar = true
	solo.uv1_scale = Vector3.ONE * 0.4
	x = meio.x - tam.x / 2.0 + 1.0
	while x < meio.x + tam.x / 2.0 - 0.5:
		peca(caixa_mesh(Vector3(1.1, 0.14, tam.y - 1.0)), Relevo.no_chao(x, meio.y, 0.0), solo, 90.0, false)
		x += 2.0
	var o := Obra.new(int(meio.x))
	var cantos := [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]
	for i in 4:
		var a: Vector2 = meio + cantos[i] * (tam / 2.0 + Vector2(0.8, 0.8))
		var b: Vector2 = meio + cantos[(i + 1) % 4] * (tam / 2.0 + Vector2(0.8, 0.8))
		var n := int(a.distance_to(b) / 2.0)
		for k in n:
			if i == 0 and k == n / 2:
				continue
			var q := a.lerp(b, (k + 0.5) / n)
			var giro := atan2(-(b - a).y, (b - a).x)
			o.por("Prop_WoodenFence_Single", Relevo.no_chao(q.x, q.y, 0.0), giro, Vector3(a.distance_to(b) / n / 2.0, 1.2, 1))
		var c := (a + b) / 2.0
		solido(forma_caixa(Vector3(a.distance_to(b), 1.0, 0.2)), Relevo.no_chao(c.x, c.y, 0.5), atan2(-(b - a).y, (b - a).x))
	o.fechar(self, 120.0)


func _espantalho(p: Vector3) -> void:
	var madeira := Obra.madeira()
	var palha := cor(Color(0.82, 0.66, 0.26))
	peca(cilindro_mesh(0.08, 0.1, 2.2, 6), p + Vector3(0, 1.1, 0), madeira, 120.0)
	peca(caixa_mesh(Vector3(1.8, 0.1, 0.1)), p + Vector3(0, 1.65, 0), madeira, 120.0)
	peca(cilindro_mesh(0.2, 0.42, 0.9, 8), p + Vector3(0, 1.45, 0), cor(Color("#7a3b2c")), 120.0)
	var cabeca := SphereMesh.new()
	cabeca.radius = 0.24
	cabeca.height = 0.46
	peca(cabeca, p + Vector3(0, 2.2, 0), palha, 120.0)
	peca(cilindro_mesh(0.0, 0.42, 0.34, 10), p + Vector3(0, 2.48, 0), palha, 120.0)
