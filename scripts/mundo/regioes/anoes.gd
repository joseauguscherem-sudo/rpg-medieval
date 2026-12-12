class_name MontanhasDosAnoes
extends RegiaoBase
## A cidade anã num terraço cavado na montanha: o portão colossal na rocha com duas estátuas,
## casas baixas de pedra, a forja e a mureta que olha pro vale.

## Da vila pra dentro da montanha.
var _dentro := Vector3.ZERO
var _lado := Vector3.ZERO


func montar() -> void:
	var t := Vector3(Relevo.TERRACO.x, Relevo.ALTURA_DO_TERRACO, Relevo.TERRACO.y)
	var pico: Vector2 = Relevo.LUGARES["anoes"]["c"]
	_dentro = Vector3(pico.x - t.x, 0, pico.y - t.z).normalized()
	_lado = Vector3(-_dentro.z, 0, _dentro.x)
	_portao(t + _dentro * 35.0)
	for c: Array in [[Vector2(24, -8), -PI / 2.0], [Vector2(20, 16), -2.3], [Vector2(-18, 24), PI], [Vector2(-30, 6), PI / 2.0],
			[Vector2(10, -28), 0.0]]:
		var base: Vector3 = t + Vector3(c[0].x, 0, c[0].y)
		casa_do_kit(base, c[1], 4, 4, 1, "pedra", Color(0.78, 0.7, 0.62))
		fumaca(base + Vector3(0, 7.0, 0), Color(0.6, 0.55, 0.5, 0.4))
	_forja(t + _dentro * 20.0 - _lado * 14.0)
	for i in 14:
		var a := TAU * i / 14.0
		var onde := t + Vector3(cos(a), 0, sin(a)) * _rng.randf_range(14.0, 30.0)
		if (onde - (t + Vector3(8, 0, 24))).length() < 9.0:
			continue
		adereco(["Barrel", "Crate_Wooden", "Bench", "Barrel_Apples", "Bag"][i % 5], onde, _rng.randf() * TAU, 1.0, Vector3(0.7, 0.8, 0.7))
	fogueira(t + Vector3(-6, 0, 4), 1.2)
	_mureta(t)
	placa(Relevo.no_chao(t.x + 10.0, t.z + 46.0, 0.0), "Montanhas dos Anões")


## Fachada de pedra escavada, porta redonda enorme e duas estátuas.
func _portao(p: Vector3) -> void:
	var frente := -_dentro
	var giro := atan2(frente.x, frente.z)
	var base := Transform3D(Basis(Vector3.UP, giro), p)
	var o := Obra.new(81)
	o.tingir(Color(0.72, 0.66, 0.6))
	for i in 7:
		for andar in 4:
			if andar < 2 and i in [2, 3, 4]:
				continue
			o.peca("Wall_UnevenBrick_Straight", base * Transform3D(Basis(), Vector3(-6.0 + i * 2.0, andar * 3.0, 0)))
	o.por_em(base, "DoorFrame_Round_Brick", Vector3(0, 0, 0.1), 0.0, Vector3(3.6, 2.45, 2.0))
	var pedra := Obra.pedra()
	for s in [-1.0, 1.0]:
		o.bloco(Vector3(2.2, 14.0, 2.4), base * Transform3D(Basis(), Vector3(s * 8.0, 7.0, 0.2)), pedra)
		o.bloco(Vector3(2.8, 1.0, 3.0), base * Transform3D(Basis(), Vector3(s * 8.0, 14.5, 0.2)), pedra)
	o.bloco(Vector3(19.0, 1.6, 2.8), base * Transform3D(Basis(), Vector3(0, 12.8, 0.1)), pedra)
	o.tingir(Color(0.34, 0.24, 0.18))
	for s in [-1.0, 1.0]:
		o.bloco(Vector3(2.7, 5.6, 0.3), base * Transform3D(Basis(), Vector3(s * 1.38, 2.8, -0.2)), Obra.madeira())
	o.tingir()
	o.fechar(self, 700.0)
	for s in [-1.0, 1.0]:
		var pe: Vector3 = base * Vector3(s * 8.0, 0, 0.2)
		var corpo := solido(forma_caixa(Vector3(2.2, 14.0, 2.4)), pe + Vector3(0, 7, 0))
		corpo.rotation.y = giro
		_estatua(base * Vector3(s * 12.5, 0, 2.6), giro)
		fogueira(base * Vector3(s * 5.4, 0, 3.2), 1.1)
		bandeira(base * Vector3(s * 8.0, 11.6, 1.7), giro, Color(0.55, 0.25, 0.1), 4.6, 400.0)
	var muro := solido(forma_caixa(Vector3(14.0, 12.0, 1.0)), p + Vector3(0, 6, 0))
	muro.rotation.y = giro
	marcar_no_mapa(muro, Vector2(18, 3), Color(0.45, 0.4, 0.36))
	# rochas encaixando a fachada na montanha
	for i in 26:
		var onde: Vector3 = base * Vector3(_rng.randf_range(-16, 16), 0, _rng.randf_range(-5.0, -1.5))
		var alto := _rng.randf_range(0.0, 15.0) if absf((onde - p).dot(_lado)) > 10.0 else _rng.randf_range(13.0, 18.0)
		var m := Vegetacao.modelo("Rock_Medium_%d" % (1 + i % 3), "", 3.0)
		var rocha := MeshInstance3D.new()
		rocha.mesh = m[0]
		var e := _rng.randf_range(1.6, 3.4)
		rocha.transform = Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * e), onde + Vector3(0, alto, 0)) * (m[1] as Transform3D)
		rocha.visibility_range_end = 500.0
		add_child(rocha)


## Guerreiro anão de pedra apoiado no machado.
func _estatua(p: Vector3, giro: float) -> void:
	var o := Obra.new(83)
	var pedra := pedra_tingida(Color(0.95, 0.92, 0.86))
	var t := Transform3D(Basis(Vector3.UP, giro), p)
	var bloco_em := func(tam: Vector3, onde: Vector3): o.bloco(tam, t * Transform3D(Basis(), onde), pedra)
	bloco_em.call(Vector3(3.2, 1.0, 3.2), Vector3(0, 0.5, 0))
	for s in [-1.0, 1.0]:
		bloco_em.call(Vector3(0.65, 1.5, 0.75), Vector3(s * 0.55, 1.75, 0))
		o.tronco(0.3, 0.34, 1.7, t * Transform3D(Basis(Vector3.BACK, s * 0.45), Vector3(s * 1.2, 3.6, 0.2)), pedra, 7)
	o.tronco(0.9, 1.15, 2.1, t * Transform3D(Basis(), Vector3(0, 3.55, 0)), pedra, 9)
	var cabeca := SphereMesh.new()
	cabeca.radius = 0.62
	cabeca.height = 1.2
	o.forma(cabeca, t * Transform3D(Basis(), Vector3(0, 5.15, 0.1)), pedra)
	o.tronco(0.75, 0.0, 1.8, t * Transform3D(Basis(Vector3.RIGHT, -0.18), Vector3(0, 4.2, 0.75)), pedra, 7)       # barba
	o.tronco(0.1, 0.62, 0.8, t * Transform3D(Basis(), Vector3(0, 5.9, 0.05)), pedra, 8)                           # elmo
	o.tronco(0.14, 0.14, 4.2, t * Transform3D(Basis(), Vector3(0, 3.0, 1.25)), pedra, 6)                          # cabo
	bloco_em.call(Vector3(2.0, 0.9, 0.22), Vector3(0, 1.4, 1.25))                                                  # lâmina
	o.fechar(self, 500.0)
	solido(forma_cilindro(1.7, 6.0), p + Vector3(0, 3.0, 0))


func _forja(p: Vector3) -> void:
	var madeira := Obra.madeira()
	for c in [Vector3(-3.0, 0, -2.2), Vector3(3.0, 0, -2.2), Vector3(-3.0, 0, 2.2), Vector3(3.0, 0, 2.2)]:
		cilindro(0.22, 0.26, 2.9, p + c + Vector3(0, 1.45, 0), pedra_tingida(Color(0.8, 0.72, 0.62)))
	var o := Obra.new(85)
	o.telhado(Transform3D(Basis(), p), 6, 4, 2.9)
	o.fechar(self, 260.0)
	adereco("Anvil", p + Vector3(-1.2, 0, 0.2), 0.6, 1.3, Vector3(0.9, 0.8, 0.6))
	adereco("Workbench", p + Vector3(1.8, 0, 1.2), PI, 1.0, Vector3(2.0, 1.0, 0.8))
	caixa(Vector3(2.0, 1.6, 1.4), p + Vector3(0.8, 0.8, -1.4), Obra.pedra())
	peca(caixa_mesh(Vector3(1.2, 0.6, 0.1)), p + Vector3(0.8, 0.85, -0.66), brilhante(Color("#ff5a10"), 3.0), 120.0, false)
	luz(p + Vector3(0.8, 1.4, 0.4), Color(1.0, 0.48, 0.15), 2.6, 10.0)
	fumaca(p + Vector3(0.8, 5.4, -1.4), Color(0.35, 0.33, 0.34, 0.45), 0.8, 1.0, 5.0, 300.0)


## Mureta baixa na beira do terraço, com o vão da estrada.
func _mureta(t: Vector3) -> void:
	var o := Obra.new(87)
	o.tingir(Color(0.75, 0.68, 0.6))
	var fora := -_dentro
	var base_ang := atan2(fora.z, fora.x)
	for i in 22:
		var a := base_ang - 1.5 + i * 3.0 / 21.0
		var onde := t + Vector3(cos(a), 0, sin(a)) * 38.5
		if onde.distance_to(t + Vector3(8, 0, 37)) < 9.0:
			continue                          # por aqui chega a estrada
		onde.y = Relevo.altura(onde.x, onde.z)
		o.bloco(Vector3(4.8, 1.0, 0.7), Transform3D(Basis(Vector3.UP, -a + PI / 2.0), onde + Vector3(0, 0.3, 0)), Obra.pedra())
		if i % 4 == 0:
			tocha(onde + Vector3(0, 0.6, 0), Color("#ffb04a"), 1.4)
	o.fechar(self, 300.0)
