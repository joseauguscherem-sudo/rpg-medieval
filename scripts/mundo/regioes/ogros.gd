class_name TerrasDosOgros
extends RegiaoBase
## Ermo dos Ogros: choças enormes de couro e osso em volta de uma fogueira gigante, totens,
## paliçadas tortas, jaulas e ossadas.


func montar() -> void:
	var m := centro()
	var couro := Obra.reboco().duplicate() as BaseMaterial3D
	couro.albedo_color *= Color(0.55, 0.37, 0.24)
	var osso := cor(Color("#d8ccac"))
	var madeira := Obra.madeira()
	for c: Array in [[Vector2(-19, -13), 1.0], [Vector2(-3, -24), 1.35], [Vector2(18, -16), 1.0], [Vector2(21, 12), 0.95], [Vector2(-18, 16), 0.9]]:
		_choca(em(m, c[0].x, c[0].y), c[1], couro, osso, madeira)
	fogueira(em(m, 1.0, 3.0), 3.2)
	fumaca(em(m, 1.0, 3.0, 4.0), Color(0.28, 0.24, 0.22, 0.45), 1.6, 1.8, 8.0, 500.0, 34)
	for p in [Vector2(-28, 2), Vector2(30, -4), Vector2(-8, 26), Vector2(12, 28), Vector2(-34, -24), Vector2(46, 20)]:
		_totem(em(m, p.x, p.y), madeira, osso)
	for trecho: Array in [[Vector2(-30, -26), Vector2(-14, -34)], [Vector2(12, -34), Vector2(30, -26)], [Vector2(34, -8), Vector2(34, 14)],
			[Vector2(-34, 8), Vector2(-28, 24)]]:
		palicada(em(m, trecho[0].x, trecho[0].y), em(m, trecho[1].x, trecho[1].y), 3.6, Color(0.72, 0.6, 0.5))
	adereco("Cage_Small", em(m, 8.0, 18.0), 0.8, 3.6, Vector3(2.0, 2.4, 2.0))
	adereco("Cauldron", em(m, 5.0, 1.0), 0.0, 2.4, Vector3(1.8, 1.8, 1.8))
	for i in 60:
		var a := _rng.randf() * TAU
		var r := _rng.randf_range(5.0, 55.0)
		var o := peca(cilindro_mesh(0.09, 0.09, _rng.randf_range(0.5, 1.3), 5), em(m, cos(a) * r, sin(a) * r, 0.1), osso, 45.0, false)
		o.rotation = Vector3(PI / 2.0, _rng.randf() * TAU, 0)
	_costelas(em(m, -26.0, -2.0), osso)
	placa(em(m, -62.0, -8.0), "Ermo dos Ogros")


## Choça cônica de couro com varas cruzadas no topo e presas na entrada.
func _choca(p: Vector3, e: float, couro: Material, osso: Material, madeira: Material) -> void:
	var raio := 4.6 * e
	var alto := 6.2 * e
	peca(cilindro_mesh(0.5 * e, raio, alto, 9), p + Vector3(0, alto / 2.0 - 0.2, 0), couro, 400.0)
	var meio := Relevo.LUGARES["ogros"]["c"] as Vector2
	var para := Vector3(meio.x - p.x, 0, meio.y - p.z).normalized()
	for i in 6:
		var a := TAU * i / 6.0
		var vara := peca(cilindro_mesh(0.12, 0.16, alto * 1.25, 5), p + Vector3(cos(a) * raio * 0.42, alto * 0.64, sin(a) * raio * 0.42), madeira, 300.0)
		vara.basis = Basis(Vector3(-sin(a), 0, cos(a)), atan2(raio * 0.82, alto * 1.25))
	var giro := atan2(para.x, para.z)
	var boca := peca(caixa_mesh(Vector3(2.2 * e, 2.9 * e, 0.3)), p + para * (raio * 0.74) + Vector3(0, 1.4 * e, 0), cor(Color("#140d08")), 120.0, false)
	boca.rotation.y = giro
	for s in [-1.0, 1.0]:
		var presa := peca(cilindro_mesh(0.0, 0.24 * e, 3.2 * e, 6), p + para * (raio * 0.84) + Basis(Vector3.UP, giro) * Vector3(s * 1.5 * e, 1.5 * e, 0), osso, 200.0)
		presa.basis = Basis(Vector3.UP, giro) * Basis(Vector3.BACK, s * 0.28)
	solido(forma_cilindro(raio * 0.82, alto), p + Vector3(0, alto / 2.0, 0))


func _totem(p: Vector3, madeira: Material, osso: Material) -> void:
	cilindro(0.35, 0.5, 5.6, p + Vector3(0, 2.8, 0), madeira, true, 7)
	for i in 3:
		var braco := peca(cilindro_mesh(0.1, 0.17, 2.6 - i * 0.5, 5), p + Vector3(0, 2.7 + i * 1.0, 0), osso, 150.0)
		braco.rotation = Vector3(0, i * 0.7, PI / 2.0)
	var cranio := SphereMesh.new()
	cranio.radius = 0.55
	cranio.height = 0.95
	peca(cranio, p + Vector3(0, 6.0, 0), osso, 200.0)
	for s in [-1.0, 1.0]:
		var chifre := peca(cilindro_mesh(0.0, 0.14, 1.1, 5), p + Vector3(s * 0.6, 6.4, 0), osso, 150.0)
		chifre.rotation.z = -s * 0.8


## Ossada gigante (de algo que os ogros comeram).
func _costelas(p: Vector3, osso: Material) -> void:
	for i in 6:
		for s in [-1.0, 1.0]:
			var costela := peca(cilindro_mesh(0.05, 0.22, 3.4 - absf(i - 2.5) * 0.35, 5), p + Vector3(s * 1.0, 1.3, i * 1.1), osso, 200.0)
			costela.rotation.z = s * 0.65
	var espinha := peca(cilindro_mesh(0.24, 0.24, 7.6, 6), p + Vector3(0, 0.25, 2.8), osso, 200.0)
	espinha.rotation.x = PI / 2.0
	solido(forma_caixa(Vector3(2.6, 2.4, 7.0)), p + Vector3(0, 1.2, 2.8))
