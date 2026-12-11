class_name FlorestaElfica
extends RegiaoBase
## Floresta dos elfos negros, no nordeste: chão escuro, cogumelos gigantes que brilham,
## arcos de pedra, o templo e os cristais.


func montar() -> void:
	var obsidiana := textura("rocha", 2.4, Color(0.34, 0.3, 0.5))
	var caule := textura("parede", 2.0, Color(0.7, 0.66, 0.82))
	var roxo := brilhante(Color("#8a3fe0"), 1.5)
	var azul := brilhante(Color("#3fb8e0"), 1.5)
	chao(ret(), textura("grama", 4.0, Color(0.38, 0.3, 0.55)), 0.012)
	var trilha := textura("pedras", 3.0, Color(0.45, 0.4, 0.62))
	chao(Rect2(112, -243.5, 90, 7), trilha, 0.02)
	chao(Rect2(196.5, -400, 7, 200), trilha, 0.022)
	var templo := Vector3(245, 0, -315)
	var livres := [Rect2(112, -250, 92, 20), Rect2(192, -400, 16, 200), Rect2(templo.x - 18, templo.z - 18, 36, 36)]

	# cogumelos gigantes
	for i in 46:
		var p := Vector2(_rng.randf_range(ret().position.x + 4, ret().end.x - 4), _rng.randf_range(ret().position.y + 4, ret().end.y - 4))
		if livres.any(func(r: Rect2): return r.has_point(p)):
			continue
		var alto := _rng.randf_range(3.5, 11.0)
		var base := Vector3(p.x, 0, p.y)
		cilindro(alto * 0.07, alto * 0.11, alto, base + Vector3(0, alto / 2.0, 0), caule)
		var luminoso := roxo if i % 3 else azul
		peca(cilindro_mesh(alto * 0.05, alto * 0.42, alto * 0.16, 10), base + Vector3(0, alto, 0), obsidiana)
		peca(cilindro_mesh(alto * 0.4, alto * 0.34, alto * 0.025, 10), base + Vector3(0, alto * 0.915, 0), luminoso, 130.0, false)
		if i % 6 == 0:
			luz(base + Vector3(0, alto * 0.8, 0), Color(0.6, 0.35, 1.0), 2.0, 13.0)

	# arcos de pedra escura sobre a trilha
	for z in [-228.0, -270.0, -352.0, -385.0]:
		for s in [-1.0, 1.0]:
			caixa(Vector3(1.6, 7.0, 1.6), Vector3(200 + s * 5.0, 3.5, z), obsidiana)
			caixa(Vector3(0.9, 3.8, 1.0), Vector3(200 + s * 3.2, 8.0, z), obsidiana, Vector3(0, 0, s * 0.85), false)
		peca(cilindro_mesh(0.0, 0.4, 0.8, 4), Vector3(200, 8.9, z), roxo, 120.0, false)

	# o templo: degraus, colunas e o altar
	chao(Rect2(templo.x - 14, templo.z - 14, 28, 28), textura("pedras", 2.0, Color(0.32, 0.26, 0.48)), 0.05)
	for i in 12:
		var a := TAU * i / 12.0
		if absf(wrapf(a - PI, -PI, PI)) < 0.35:
			continue
		var p := templo + Vector3(cos(a), 0, sin(a)) * 12.0
		cilindro(0.8, 1.0, 8.0, p + Vector3(0, 4, 0), obsidiana, true, 8)
		peca(cilindro_mesh(0.0, 0.35, 0.9, 5), p + Vector3(0, 8.8, 0), roxo, 140.0, false)
	caixa(Vector3(5.0, 1.2, 3.0), templo + Vector3(6, 0.6, 0), obsidiana)
	peca(cilindro_mesh(0.0, 1.1, 3.0, 6), templo + Vector3(6, 3.4, 0), roxo, 150.0, false)
	peca(cilindro_mesh(1.1, 0.0, 1.0, 6), templo + Vector3(6, 1.7, 0), roxo, 150.0, false)
	luz(templo + Vector3(4, 4, 0), Color(0.65, 0.3, 1.0), 3.0, 20.0)
	var marca := Node3D.new()
	marca.position = templo
	add_child(marca)
	marcar_no_mapa(marca, Vector2(22, 22), Color(0.4, 0.2, 0.6))

	# cristais, árvores secas e mato escuro
	for i in 40:
		var p := Vector2(_rng.randf_range(ret().position.x + 3, ret().end.x - 3), _rng.randf_range(ret().position.y + 3, ret().end.y - 3))
		if livres.any(func(r: Rect2): return r.has_point(p)):
			continue
		var e := _rng.randf_range(0.6, 1.8)
		var cristal := peca(cilindro_mesh(0.0, 0.25 * e, 1.5 * e, 5), Vector3(p.x, 0.6 * e, p.y), roxo if i % 2 else azul, 90.0, false)
		cristal.rotation = Vector3(_rng.randf_range(-0.4, 0.4), 0, _rng.randf_range(-0.4, 0.4))
	espalhar(Natureza.arvore_seca(), 90, ret().grow(-4), Vector2(0.9, 1.7), 120.0, livres, 0.3)
	espalhar(Natureza.samambaia(), 500, ret().grow(-2), Vector2(0.7, 1.6), 38.0, livres, 0.0, folhagem(1.5, Color(0.55, 0.35, 0.8)))
	espalhar(Natureza.cogumelos(), 260, ret().grow(-2), Vector2(1.2, 3.0), 36.0, livres)
	placa(Vector3(122, 0, -233), "Floresta dos Elfos Negros (perigo)", -PI / 2.0)
