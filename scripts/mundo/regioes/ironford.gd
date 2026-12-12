class_name Ironford
extends RegiaoBase
## Cidade-fortaleza a oeste: muralha dupla com portões a leste, sul e norte, torres, a torre
## de menagem, casas de pedra, forja, feira e pátio de treino.

const MEIA_LARGURA := 36.0
const MEIO_FUNDO := 31.0


func montar() -> void:
	var m := centro()
	_calcamento(m)
	_muralhas(m)
	_menagem(m)
	for c: Array in [[Vector2(2, -20), 0.0, 8, 6, 2], [Vector2(20, -21), 0.0, 6, 6, 2], [Vector2(21, 20), PI, 8, 6, 2],
			[Vector2(-16, 21), PI, 6, 6, 1], [Vector2(-24, -21), 0.0, 6, 6, 1]]:
		casa_do_kit(m + Vector3(c[0].x, 0, c[0].y), c[1], c[2], c[3], c[4], "pedra")
		fumaca(m + Vector3(c[0].x, c[4] * 3.0 + 5.5, c[0].y), Color(0.7, 0.7, 0.75, 0.35))
	_forja(m + Vector3(1, 0, 19))
	_patio(m)
	placa(Vector3(m.x + 44.0, 0, m.z + 5.0), "Ironford", PI / 2.0)


func _calcamento(m: Vector3) -> void:
	var o := Obra.new(61)
	o.tingir(Color(0.82, 0.82, 0.86))
	var x := -MEIA_LARGURA + 2.0
	while x < MEIA_LARGURA - 1.0:
		var z := -MEIO_FUNDO + 2.0
		while z < MEIO_FUNDO - 1.0:
			if absf(z) < 4.0 or absf(x) < 4.0 or (x > -12.0 and x < 18.0 and z > -13.0 and z < 14.0):
				o.por("Floor_UnevenBrick", m + Vector3(x, 0.03, z))
			z += 2.0
		x += 2.0
	o.fechar(self, 200.0, false)


func _muralhas(m: Vector3) -> void:
	var w := MEIA_LARGURA
	var d := MEIO_FUNDO
	var o := Obra.new(63)
	var trechos := [
		[Vector3(-w, 0, -d), Vector3(-6.5, 0, -d)], [Vector3(6.5, 0, -d), Vector3(w, 0, -d)],
		[Vector3(-w, 0, d), Vector3(-6.5, 0, d)], [Vector3(6.5, 0, d), Vector3(w, 0, d)],
		[Vector3(w, 0, -d), Vector3(w, 0, -6.5)], [Vector3(w, 0, 6.5), Vector3(w, 0, d)],
		[Vector3(-w, 0, -d), Vector3(-w, 0, d)],
	]
	for t: Array in trechos:
		var de: Vector3 = m + t[0]
		var ate: Vector3 = m + t[1]
		o.muralha(de, ate, 2)
		var v := ate - de
		var corpo := Obra.solido(self, Vector3(v.length(), 6.8, 1.6), Transform3D(Basis(Vector3.UP, atan2(-v.z, v.x)), (de + ate) / 2.0))
		marcar_no_mapa(corpo, Vector2(v.length(), 1.4), Color(0.5, 0.5, 0.55))
	o.fechar(self, 620.0)
	for c in [Vector3(-w, 0, -d), Vector3(w, 0, -d), Vector3(w, 0, d), Vector3(-w, 0, d)]:
		torre_de_pedra(m + c, 4, 0.0, true, Color.WHITE, 750.0)
	for p in [Vector3(w, 0, -8.5), Vector3(w, 0, 8.5), Vector3(-8.5, 0, -d), Vector3(8.5, 0, -d), Vector3(-8.5, 0, d), Vector3(8.5, 0, d)]:
		torre_de_pedra(m + p, 3, 0.0, false)
	for s in [-1.0, 1.0]:
		bandeira(m + Vector3(w + 2.4, 8.4, s * 8.5), PI / 2.0, Color(0.6, 0.12, 0.1), 3.4)
		bandeira(m + Vector3(s * 8.5, 8.4, d + 2.4), 0.0, Color(0.6, 0.12, 0.1), 3.4)
		tocha(m + Vector3(w + 3.5, 0, s * 4.8))
		tocha(m + Vector3(s * 4.8, 0, d + 3.0))


## Torre de menagem: um salão alto de três andares colado numa torre de seis.
func _menagem(m: Vector3) -> void:
	var base := m + Vector3(-21, 0, 0)
	casa_do_kit(base, PI / 2.0, 8, 12, 3, "pedra", Color(0.88, 0.88, 0.92), false)
	torre_de_pedra(base + Vector3(-5.5, 0, -7.0), 6, 0.0, true, Color(0.9, 0.9, 0.94), 800.0)
	torre_de_pedra(base + Vector3(-5.5, 0, 7.0), 5, 0.0, true, Color(0.9, 0.9, 0.94), 800.0)
	for z in [-2.6, 2.6]:
		bandeira(base + Vector3(6.4, 8.6, z), PI / 2.0, Color(0.6, 0.12, 0.1), 4.2)
		tocha(base + Vector3(7.2, 0, z * 0.9))


func _forja(forja: Vector3) -> void:
	var madeira := Obra.madeira()
	for c in [Vector3(-3.2, 0, -2.4), Vector3(3.2, 0, -2.4), Vector3(-3.2, 0, 2.4), Vector3(3.2, 0, 2.4)]:
		cilindro(0.16, 0.18, 3.0, forja + c + Vector3(0, 1.5, 0), madeira)
	var o := Obra.new(65)
	o.telhado(Transform3D(Basis(Vector3.UP, PI / 2.0), forja), 4, 6, 3.0)
	o.fechar(self, 220.0)
	adereco("Anvil_Log", forja + Vector3(-1.0, 0, -0.4), 0.4, 1.2, Vector3(0.9, 0.9, 0.9))
	adereco("Workbench", forja + Vector3(1.8, 0, 1.3), PI, 1.1, Vector3(2.0, 1.0, 0.8))
	adereco("WeaponStand", forja + Vector3(-2.4, 0, 1.8), 0.2, 1.0, Vector3(1.2, 1.2, 0.5))
	# fornalha com brasa
	caixa(Vector3(1.6, 1.4, 1.4), forja + Vector3(2.4, 0.7, -1.3), Obra.pedra())
	peca(caixa_mesh(Vector3(0.9, 0.5, 0.1)), forja + Vector3(2.4, 0.75, -0.58), brilhante(Color("#ff6a1a"), 2.6), 90.0, false)
	caixa(Vector3(0.7, 2.6, 0.7), forja + Vector3(2.4, 3.4, -1.5), Obra.pedra(), Vector3.ZERO, false)
	luz(forja + Vector3(2.0, 1.2, 0.0), Color(1.0, 0.5, 0.2), 2.0, 9.0)
	fumaca(forja + Vector3(2.4, 5.0, -1.5), Color(0.45, 0.45, 0.48, 0.4))


func _patio(m: Vector3) -> void:
	# poço, treino, armas e a feira
	cilindro(1.9, 2.1, 0.9, m + Vector3(9, 0.45, 0), Obra.pedra())
	peca(cilindro_mesh(1.55, 1.55, 0.08, 18), m + Vector3(9, 0.93, 0), cor(Color("#2f6f8a")), 90.0, false)
	for s in [-1.0, 1.0]:
		peca(caixa_mesh(Vector3(0.2, 2.4, 0.2)), m + Vector3(9 + s * 1.7, 1.6, 0), Obra.madeira(), 90.0)
	var o := Obra.new(67)
	o.telhado(Transform3D(Basis(), m + Vector3(9, 0, 0)), 4, 4, 2.7)
	o.por("Prop_Wagon", m + Vector3(13, 0.02, 10), 0.8)
	o.por("Prop_Wagon", m + Vector3(27, 0.02, -13), -0.4)
	o.fechar(self, 220.0)
	solido(forma_caixa(Vector3(2.0, 1.5, 3.2)), m + Vector3(13, 0.75, 10), 0.8)
	solido(forma_caixa(Vector3(2.0, 1.5, 3.2)), m + Vector3(27, 0.75, -13), -0.4)
	for i in 5:
		adereco("WeaponStand", m + Vector3(-1.0 + i * 2.2, 0, -13.0), 0.0, 1.1, Vector3(1.4, 1.2, 0.5))
	for i in 3:
		adereco("Dummy", m + Vector3(12 + i * 3.4, 0, -9), 0.0, 1.0, Vector3(0.6, 1.8, 0.6))
	adereco("Stall_Empty", m + Vector3(18, 0, 8), -PI / 2.0, 1.2, Vector3(1.4, 1.4, 2.6))
	for i in 18:
		var onde := m + Vector3(_rng.randf_range(24, 31), 0, _rng.randf_range(-24, 24))
		if absf(onde.z - m.z) < 6.0:
			continue
		adereco(["Barrel", "Crate_Wooden", "Barrel_Apples", "Bag"][i % 4], onde, _rng.randf() * TAU, 1.1, Vector3(0.8, 1.0, 0.8))
