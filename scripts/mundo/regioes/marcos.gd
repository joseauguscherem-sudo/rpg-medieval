class_name Marcos
extends RegiaoBase
## Pontos de referência e segredos pelo caminho, pra nunca andar muito tempo sem ver algo:
## torre arruinada, santuário dos seis deuses, torre do mago, cemitério, ruínas, acampamento de
## viajantes e a estátua do antigo rei.


func montar() -> void:
	_torre_arruinada(Relevo.no_chao(124.0, -244.0, 0.0))
	_torre_arruinada(Relevo.no_chao(-168.0, 252.0, 0.0))
	_santuario(Relevo.no_chao(-92.0, -66.0, 0.0))
	_torre_do_mago(Relevo.no_chao(168.0, 214.0, 0.0))
	_cemiterio(Relevo.no_chao(96.0, -44.0, 0.0))
	_ruina(Relevo.no_chao(-156.0, -104.0, 0.0))
	_ruina(Relevo.no_chao(352.0, 78.0, 0.0))
	_ruina(Relevo.no_chao(-330.0, 74.0, 0.0))
	_viajantes(Relevo.no_chao(-118.0, 36.0, 0.0))
	_viajantes(Relevo.no_chao(166.0, -112.0, 0.0))
	_estatua_do_rei(Relevo.no_chao(-96.0, -6.0, 0.0))
	_menires(Relevo.no_chao(-40.0, 300.0, 0.0))
	_menires(Relevo.no_chao(-380.0, -330.0, 0.0))


func _torre_arruinada(p: Vector3) -> void:
	torre_de_pedra(p + Vector3(0, -0.3, 0), 3, _rng.randf() * TAU, false, Color(0.78, 0.76, 0.72))
	var pedra := pedra_tingida(Color(0.78, 0.76, 0.72))
	for i in 18:
		var a := _rng.randf() * TAU
		var r := _rng.randf_range(3.5, 9.0)
		var q := em(p, cos(a) * r, sin(a) * r, 0.2)
		caixa(Vector3(_rng.randf_range(0.5, 1.4), 0.5, 0.8), q, pedra, Vector3(_rng.randf_range(-0.4, 0.4), _rng.randf() * TAU, _rng.randf_range(-0.4, 0.4)), i < 6)
	bandeira(p + Vector3(0, 9.0, 2.6), 0.0, Color(0.35, 0.1, 0.1), 2.0)
	adereco("Chest_Wood", em(p, 3.4, 3.4), 0.7, 1.4, Vector3(1.0, 0.9, 0.8))


## Seis colunas, uma pra cada deus que abençoa (ou amaldiçoa) os bichos.
func _santuario(p: Vector3) -> void:
	var pedra := pedra_tingida(Color(1.05, 1.02, 0.94))
	var cores := [Color("#ff5a3a"), Color("#ff6ad0"), Color("#7ae0ff"), Color("#b06aff"), Color("#ffe36b"), Color("#8fe05a")]
	cilindro(5.2, 5.4, 0.3, p + Vector3(0, 0.05, 0), pedra, false, 24)
	for i in 6:
		var a := TAU * i / 6.0
		var q := p + Vector3(cos(a), 0, sin(a)) * 4.4
		coluna(q, 3.6, pedra, false)
		peca(cilindro_mesh(0.0, 0.26, 0.5, 5), q + Vector3(0, 4.4, 0), brilhante(cores[i], 2.0), 220.0, false)
	cilindro(0.7, 0.9, 1.0, p + Vector3(0, 0.6, 0), pedra)
	cristal(p + Vector3(0, 1.3, 0), 1.8, Color("#f4ecd0"))
	luz(p + Vector3(0, 3.0, 0), Color("#fff0c0"), 1.6, 9.0)


func _torre_do_mago(p: Vector3) -> void:
	torre_de_pedra(p, 5, 0.6, true, Color(0.72, 0.74, 0.92), 900.0)
	var azul := Color("#7aa0ff")
	var pivo := Node3D.new()
	pivo.position = p + Vector3(0, 25.0, 0)
	add_child(pivo)
	for i in 4:
		var m := MeshInstance3D.new()
		m.mesh = cilindro_mesh(0.0, 0.45, 1.4, 5)
		m.material_override = brilhante(azul, 2.6)
		m.position = Vector3(cos(TAU * i / 4.0) * 2.8, sin(i * 1.7) * 0.5, sin(TAU * i / 4.0) * 2.8)
		m.visibility_range_end = 700.0
		pivo.add_child(m)
	var gira := pivo.create_tween().set_loops()
	gira.tween_property(pivo, "rotation:y", TAU, 11.0).from(0.0)
	luz(p + Vector3(0, 23.0, 0), azul, 3.0, 28.0)
	adereco("Bookcase_2", em(p, 3.6, 2.0), -PI / 2.0, 1.0, Vector3(0.5, 2.2, 1.6))
	adereco("Cauldron", em(p, -3.6, 2.4), 0.0, 1.3, Vector3(1.0, 1.1, 1.0))


func _cemiterio(p: Vector3) -> void:
	var pedra := pedra_tingida(Color(0.74, 0.74, 0.78))
	var ferro := cor(Color(0.2, 0.2, 0.23))
	for i in 4:
		for k in 3:
			var q := em(p, -4.5 + i * 3.0 + _rng.randf_range(-0.3, 0.3), -3.0 + k * 3.0)
			caixa(Vector3(0.9, _rng.randf_range(0.8, 1.4), 0.22), q + Vector3(0, 0.45, 0), pedra,
				Vector3(_rng.randf_range(-0.12, 0.12), _rng.randf_range(-0.2, 0.2), _rng.randf_range(-0.12, 0.12)))
	for s in [-1.0, 1.0]:
		for i in 9:
			peca(cilindro_mesh(0.04, 0.04, 1.3, 5), em(p, -8.0 + i * 2.0, s * 7.0, 0.65), ferro, 80.0)
		peca(caixa_mesh(Vector3(16.4, 0.07, 0.07)), em(p, 0, s * 7.0, 1.1), ferro, 80.0)
	var arvore := Vegetacao.modelo("DeadTree_1", "", 9.0)
	var no := MeshInstance3D.new()
	no.mesh = arvore[0]
	no.transform = Transform3D(Basis().scaled(Vector3.ONE * 0.7), em(p, 7.0, -4.0)) * (arvore[1] as Transform3D)
	no.visibility_range_end = 160.0
	add_child(no)
	solido(forma_cilindro(0.3, 3.0), em(p, 7.0, -4.0, 1.5), 0.0, Jogador.CAMADA_VEGETACAO)


func _ruina(p: Vector3) -> void:
	var o := Obra.new(int(p.x + p.z))
	o.tingir(Color(0.76, 0.74, 0.68))
	var giro := _rng.randf() * TAU
	var base := Basis(Vector3.UP, giro)
	for lado: Array in [[Vector3(-4, 0, -4), 0.0, 4], [Vector3(-5, 0, -3), PI / 2.0, 3], [Vector3(-4, 0, 4), 0.0, 2]]:
		for k in int(lado[2]):
			var onde: Vector3 = p + base * (lado[0] + Basis(Vector3.UP, lado[1]) * Vector3(k * 2.0, 0, 0) * (Vector3(1, 1, -1) if lado[1] != 0.0 else Vector3.ONE))
			onde.y = Relevo.altura(onde.x, onde.z) - 0.2
			var alto := _rng.randf_range(0.35, 1.0)
			o.peca("Wall_UnevenBrick_Straight" if _rng.randf() < 0.7 else "Wall_UnevenBrick_Window_Wide_Round",
				Transform3D(Basis(Vector3.UP, giro + lado[1]) * Basis.from_scale(Vector3(1, alto, 1)), onde))
			solido(forma_caixa(Vector3(2.0, 3.0 * alto, 0.5)), onde + Vector3(0, 1.5 * alto, 0), giro + lado[1])
	o.por("Prop_Vine6", p + base * Vector3(-4, 2.0, -3.8), giro)
	o.fechar(self, 260.0)
	adereco("Chest_Wood", p + base * Vector3(1, 0, -2), giro, 1.3, Vector3(1.0, 0.9, 0.8))
	for i in 5:
		var q := em(p, _rng.randf_range(-6, 6), _rng.randf_range(-6, 6), 0.1)
		caixa(Vector3(_rng.randf_range(0.4, 1.0), 0.35, 0.6), q, pedra_tingida(Color(0.76, 0.74, 0.68)), Vector3(0, _rng.randf() * TAU, 0.2), false, 120.0)


func _viajantes(p: Vector3) -> void:
	tenda(em(p, -3.5, 0), 1.4, Color("#4f5b45"), 0.8)
	fogueira(p, 0.9)
	var o := Obra.new(int(p.x))
	o.por("Prop_Wagon", em(p, 4.0, -1.0), 0.5)
	o.fechar(self, 160.0)
	solido(forma_caixa(Vector3(1.9, 1.5, 3.2)), em(p, 4.0, -1.0, 0.75), 0.5)
	adereco("Bag", em(p, 1.5, 2.0), 0.4, 1.2)
	adereco("Barrel", em(p, 2.6, 2.4), 0.0, 1.0, Vector3(0.7, 0.9, 0.7))


func _estatua_do_rei(p: Vector3) -> void:
	var pedra := pedra_tingida(Color(0.92, 0.9, 0.86))
	caixa(Vector3(3.6, 2.2, 3.6), p + Vector3(0, 1.1, 0), pedra)
	cilindro(0.65, 1.15, 3.6, p + Vector3(0, 4.0, 0), pedra, false, 9, 500.0)
	var cabeca := SphereMesh.new()
	cabeca.radius = 0.55
	cabeca.height = 1.15
	peca(cabeca, p + Vector3(0, 6.35, 0), pedra, 500.0)
	peca(cilindro_mesh(0.5, 0.42, 0.45, 7), p + Vector3(0, 6.95, 0), pedra, 500.0)
	var espada := peca(caixa_mesh(Vector3(0.22, 4.6, 0.12)), p + Vector3(0, 4.6, 1.15), pedra, 500.0)
	espada.rotation.x = -0.06
	peca(caixa_mesh(Vector3(1.2, 0.2, 0.2)), p + Vector3(0, 5.6, 1.1), pedra, 300.0)


## Pedras antigas em círculo no topo de um morro.
func _menires(p: Vector3) -> void:
	var pedra := pedra_tingida(Color(0.7, 0.72, 0.7))
	for i in 7:
		var a := TAU * i / 7.0
		var q := em(p, cos(a) * 6.0, sin(a) * 6.0, -0.4)
		var alto := _rng.randf_range(2.6, 4.8)
		caixa(Vector3(1.3, alto, 0.8), q + Vector3(0, alto / 2.0, 0), pedra, Vector3(_rng.randf_range(-0.12, 0.12), -a, _rng.randf_range(-0.12, 0.12)), true, 400.0)
	cristal(p + Vector3(0, -0.2, 0), 1.2, Color("#7ae0ff"))
