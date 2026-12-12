class_name Acampamento
extends RegiaoBase
## O acampamento dos Corvos, a sudoeste: paliçada de estacas, torre de vigia, tendas, jaulas e o
## que roubaram na estrada. A estrada atravessa o meio.


func montar() -> void:
	var m := centro()
	# paliçada em arco dos dois lados; norte e sul abertos pra estrada
	for lado: Array in [[-0.95, 0.95], [PI - 0.95, PI + 0.95]]:
		var antes := Vector3.INF
		for i in 9:
			var a: float = lerpf(lado[0], lado[1], i / 8.0)
			var p := em(m, cos(a) * 22.0, sin(a) * 22.0)
			if antes != Vector3.INF:
				palicada(antes, p, 2.8)
			antes = p
	var panos := [Color("#7a3b2c"), Color("#8a7a54"), Color("#4f5b45"), Color("#5a2f2a")]
	for c: Array in [[Vector2(-13, -8), 1.1], [Vector2(-15, 5), 1.7], [Vector2(-8, 15), 2.6], [Vector2(13, -9), -1.1],
			[Vector2(15, 4), -1.7], [Vector2(9, 15), -2.5]]:
		tenda(em(m, c[0].x, c[0].y), c[1], panos[_rng.randi() % 4], _rng.randf_range(0.9, 1.15))
	fogueira(em(m, -6.0, 1.0), 1.5)
	tocha(em(m, 4.5, -20.0))
	tocha(em(m, -4.5, -20.0))
	_vigia(em(m, -14.0, 14.0))
	_vigia(em(m, 14.0, -15.0))
	var o := Obra.new(91)
	o.por("Prop_Wagon", em(m, 8.0, 6.0), 0.7)
	o.por("Prop_Wagon", em(m, -7.0, -11.0), 2.4)
	o.fechar(self, 200.0)
	solido(forma_caixa(Vector3(2.0, 1.5, 3.2)), em(m, 8.0, 6.0, 0.75), 0.7)
	solido(forma_caixa(Vector3(2.0, 1.5, 3.2)), em(m, -7.0, -11.0, 0.75), 2.4)
	for i in 16:
		var a := _rng.randf() * TAU
		var r := _rng.randf_range(5.0, 18.0)
		var p := em(m, cos(a) * r, sin(a) * r)
		if absf(p.x - m.x) < 4.0:
			continue
		adereco(["Crate_Wooden", "Barrel", "Bag", "Chest_Wood", "Bench", "Coin_Pile"][i % 6], p, _rng.randf() * TAU, 1.1,
			Vector3(0.7, 0.8, 0.7) if i % 6 != 5 else Vector3.ZERO)
	adereco("Cage_Small", em(m, 6.0, -15.0), 0.4, 2.4, Vector3(1.4, 1.6, 1.4))
	adereco("Cage_Small", em(m, 9.0, -13.0), 1.2, 2.2, Vector3(1.3, 1.5, 1.3))
	bandeira(em(m, -13.6, 14.0, 8.4), 0.0, Color(0.13, 0.1, 0.12), 3.0)
	placa(em(m, 6.0, -27.0), "Corvos: dê meia-volta")


## Torre de madeira com plataforma e cobertura.
func _vigia(p: Vector3) -> void:
	var madeira := Obra.madeira()
	for x in [-1.3, 1.3]:
		for z in [-1.3, 1.3]:
			cilindro(0.17, 0.22, 6.4, p + Vector3(x, 3.2, z), madeira)
	var o := Obra.new(int(p.x))
	o.por("Floor_WoodDark", p + Vector3(0, 6.2, 0), 0.0, Vector3(1.7, 1, 1.7))
	for lado in [0.0, PI / 2.0, PI, -PI / 2.0]:
		o.por("Prop_WoodenFence_Single", p + Vector3(0, 6.25, 0) + Basis(Vector3.UP, lado) * Vector3(0, 0, 1.6), lado, Vector3(1.55, 1.2, 1))
	o.tingir(Color(0.5, 0.4, 0.34))
	o.telhado(Transform3D(Basis(), p), 4, 4, 8.6)
	o.fechar(self, 260.0)
	for x in [-1.3, 1.3]:
		for z in [-1.3, 1.3]:
			peca(cilindro_mesh(0.1, 0.1, 2.4, 6), p + Vector3(x, 7.4, z), madeira, 150.0)
