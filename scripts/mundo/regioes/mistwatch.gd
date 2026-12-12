class_name Mistwatch
extends RegiaoBase
## Cidade sobre o lago: passarelas, casas em estacas, torres de vigia ligadas por pontes,
## faróis, barcos e o santuário da névoa. O cais começa na margem oeste.

const PISO := 0.14
const TOM := Color(0.72, 0.84, 0.95)


func montar() -> void:
	var m := Vector3(Relevo.LUGARES["mistwatch"]["c"].x, 0, Relevo.LUGARES["mistwatch"]["c"].y)
	var o := Obra.new(71)
	# [área em volta do meio (x, z, largura, fundo), lados com guarda-corpo: o, l, n, s]
	var tabuados := [
		[Rect2(-90, -3, 78, 6), "ns"],                       # cais, da margem até a praça
		[Rect2(-12, -12, 24, 24), ""],                       # praça
		[Rect2(-3, -52, 6, 40), "ol"],                       # pro santuário
		[Rect2(-10, -72, 20, 20), ""],                       # santuário
		[Rect2(-3, 12, 6, 22), "ol"],                        # pra doca
		[Rect2(-3, 34, 34, 5), ""],                          # doca
		[Rect2(-32, -22, 20, 10), ""], [Rect2(-32, 12, 20, 10), ""],
		[Rect2(12, -22, 20, 10), ""], [Rect2(12, 12, 20, 10), ""],
		[Rect2(12, -5, 18, 10), ""],
	]
	for t: Array in tabuados:
		var r: Rect2 = t[0]
		_tabuado(o, m, r, t[1])
	o.fechar(self, 320.0)

	# casas sobre as estacas
	for c: Array in [[Vector2(-26, -17), 0.0, 6, 6, 1], [Vector2(-26, 17), PI, 6, 6, 2], [Vector2(24, -17), 0.0, 6, 6, 2],
			[Vector2(24, 17), PI, 6, 6, 1], [Vector2(25, 0), -PI / 2.0, 6, 8, 2]]:
		var base := m + Vector3(c[0].x, PISO, c[0].y)
		casa_do_kit(base, c[1], c[2], c[3], c[4], "reboco", TOM, false)
		luz(base + Vector3(0, 2.2, 0) + Vector3(0, 0, c[3] / 2.0 + 0.6).rotated(Vector3.UP, c[1]), Color(0.55, 0.85, 1.0), 1.0, 6.0)

	_torres(m)
	_santuario(m + Vector3(0, PISO, -62))
	_farois(m)
	_barcos(m)
	for x in [-84.0, -62.0, -40.0, -18.0]:
		for s in [-3.4, 3.4]:
			_lanterna(m + Vector3(x, PISO, s))
	placa(Relevo.no_chao(m.x - 94.0, m.z + 5.0, 0.0), "Mistwatch", PI / 2.0)


func _tabuado(o: Obra, m: Vector3, r: Rect2, guardas: String) -> void:
	var nx := maxi(1, roundi(r.size.x / 2.0))
	var nz := maxi(1, roundi(r.size.y / 2.0))
	var px := r.size.x / nx
	var pz := r.size.y / nz
	for i in nx:
		for j in nz:
			o.por("Floor_WoodDark", m + Vector3(r.position.x + (i + 0.5) * px, PISO, r.position.y + (j + 0.5) * pz), 0.0, Vector3(px / 2.0, 1, pz / 2.0))
	var meio := m + Vector3(r.get_center().x, 0, r.get_center().y)
	var corpo := solido(forma_caixa(Vector3(r.size.x, 0.6, r.size.y)), meio + Vector3(0, PISO - 0.3, 0))
	marcar_no_mapa(corpo, r.size, Color(0.5, 0.4, 0.28))
	var madeira := Obra.madeira()
	# estacas e saia
	for i in int(r.size.x / 4.0) + 1:
		for borda in [r.position.y + 0.25, r.end.y - 0.25]:
			o.tronco(0.16, 0.2, 3.0, Transform3D(Basis(), m + Vector3(r.position.x + i * r.size.x / (int(r.size.x / 4.0) + 0.001), PISO - 1.45, borda)), madeira, 6)
	for letra in guardas:
		var vertical := letra in ["o", "l"]
		var comp := r.size.y if vertical else r.size.x
		var onde := Vector3(r.position.x if letra == "o" else r.end.x, 0, r.get_center().y) if vertical \
			else Vector3(r.get_center().x, 0, r.position.y if letra == "n" else r.end.y)
		var tam := Vector3(0.14, 0.12, comp) if vertical else Vector3(comp, 0.12, 0.14)
		o.bloco(tam, Transform3D(Basis(), m + onde + Vector3(0, PISO + 0.95, 0)), madeira)
		for i in int(comp / 2.5) + 1:
			var f := -comp / 2.0 + i * comp / int(comp / 2.5)
			o.bloco(Vector3(0.16, 1.0, 0.16), Transform3D(Basis(), m + onde + Vector3(0 if vertical else f, PISO + 0.5, f if vertical else 0)), madeira)
		solido(forma_caixa(Vector3(tam.x, 1.1, tam.z)), m + onde + Vector3(0, PISO + 0.55, 0))


## Quatro torres nos cantos da praça, com pontes no alto.
func _torres(m: Vector3) -> void:
	var cantos := [Vector3(-12, 0, -17), Vector3(12, 0, -17), Vector3(12, 0, 17), Vector3(-12, 0, 17)]
	for c: Vector3 in cantos:
		torre_de_pedra(m + c + Vector3(0, PISO - 1.4, 0), 5, 0.0, true, TOM, 700.0)
	var madeira := Obra.madeira()
	for i in 3:
		var a: Vector3 = m + cantos[i] + Vector3(0, 10.6, 0)
		var b: Vector3 = m + cantos[(i + 1) % 4] + Vector3(0, 10.6, 0)
		var meio := (a + b) * 0.5
		var giro := atan2(-(b - a).z, (b - a).x)
		var comp := a.distance_to(b) - 4.4
		caixa(Vector3(comp, 0.3, 1.8), meio, madeira, Vector3(0, giro, 0), false)
		for s in [-1.0, 1.0]:
			caixa(Vector3(comp, 0.14, 0.12), meio + Vector3(0, 0.9, s * 0.85).rotated(Vector3.UP, giro), madeira, Vector3(0, giro, 0), false)
		luz(meio + Vector3(0, 1.4, 0), Color(0.5, 0.85, 1.0), 1.2, 9.0)


func _santuario(onde: Vector3) -> void:
	var pedra := pedra_tingida(Color(0.8, 0.95, 1.1))
	var arcano := brilhante(Color("#6fd6ff"), 1.8)
	for i in 9:
		var a := TAU * i / 9.0
		if sin(a) < -0.0 and absf(cos(a)) < 0.4:
			pass
		if absf(wrapf(a - PI / 2.0, -PI, PI)) < 0.45:
			continue                                   # a entrada, virada pro cais
		var p := onde + Vector3(cos(a), 0, sin(a)) * 8.2
		caixa(Vector3(1.0, 4.4, 0.8), p + Vector3(0, 2.2, 0), pedra, Vector3(0, -a, 0))
		peca(cilindro_mesh(0.0, 0.32, 0.65, 4), p + Vector3(0, 4.8, 0), arcano, 200.0, false)
	cilindro(1.4, 1.8, 0.8, onde + Vector3(0, 0.4, 0), pedra)
	cristal(onde + Vector3(0, 1.4, 0), 3.4, Color("#6fd6ff"))
	luz(onde + Vector3(0, 3.4, 0), Color(0.5, 0.85, 1.0), 2.6, 15.0)
	var motes := Efeitos.particulas(Color(0.65, 0.9, 1.0, 0.8), 40, 7.0, 0.2, 0.09)
	motes.gravity = Vector3(0, 0.3, 0)
	motes.lifetime = 5.0
	motes.position = onde + Vector3(0, 0.6, 0)
	motes.visibility_range_end = 80.0
	add_child(motes)


func _farois(m: Vector3) -> void:
	var arcano := brilhante(Color("#6fd6ff"), 2.2)
	for f in [Vector3(56, 0, 46), Vector3(46, 0, -50)]:
		var base: Vector3 = m + f
		base.y = minf(Relevo.altura(base.x, base.z), Relevo.AGUA_DO_LAGO) - 0.4
		cilindro(1.8, 3.0, 14.0, base + Vector3(0, 7.0, 0), pedra_tingida(TOM), true, 10, 700.0)
		peca(cilindro_mesh(2.5, 2.5, 0.5, 12), base + Vector3(0, 14.1, 0), pedra_tingida(TOM), 600.0)
		peca(cilindro_mesh(0.0, 1.0, 2.0, 6), base + Vector3(0, 15.6, 0), arcano, 700.0, false)
		peca(cilindro_mesh(1.0, 0.0, 1.0, 6), base + Vector3(0, 14.1 + 0.5, 0), arcano, 700.0, false)
		luz(base + Vector3(0, 15.5, 0), Color(0.45, 0.85, 1.0), 3.5, 26.0)


func _barcos(m: Vector3) -> void:
	var madeira := Obra.madeira()
	var o := Obra.new(73)
	for b: Array in [[Vector2(12, 42), 0.2], [Vector2(22, 43), -0.15], [Vector2(32, 36), 1.3], [Vector2(-40, 8), 0.1], [Vector2(-66, -8), -0.3]]:
		var t := Transform3D(Basis(Vector3.UP, b[1]), m + Vector3(b[0].x, Relevo.AGUA_DO_LAGO + 0.18, b[0].y))
		o.bloco(Vector3(1.7, 0.32, 3.6), t, madeira)
		for s in [-1.0, 1.0]:
			o.bloco(Vector3(0.14, 0.5, 3.6), t * Transform3D(Basis(), Vector3(s * 0.85, 0.35, 0)), madeira)
			o.tronco(0.03, 0.85, 1.4, t * Transform3D(Basis(Vector3.RIGHT, s * PI / 2.0), Vector3(0, 0.2, s * 2.4)), madeira, 4)
		o.tronco(0.06, 0.08, 3.4, t * Transform3D(Basis(), Vector3(0, 1.8, 0.2)), madeira, 6)
		o.bloco(Vector3(1.7, 1.5, 0.05), t * Transform3D(Basis(), Vector3(0, 2.4, 0.2)), Obra.reboco())
	o.fechar(self, 260.0)


func _lanterna(p: Vector3) -> void:
	peca(cilindro_mesh(0.07, 0.1, 2.2, 6), p + Vector3(0, 1.1, 0), Obra.madeira(), 80.0)
	peca(caixa_mesh(Vector3(0.28, 0.34, 0.28)), p + Vector3(0, 2.35, 0), cor(Color(0.6, 0.9, 1.0), true), 90.0, false)
