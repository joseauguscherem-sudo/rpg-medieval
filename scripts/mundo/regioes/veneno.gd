class_name CharcoVenenoso
extends RegiaoBase
## O brejo do dragão de veneno: cogumelos gigantes que brilham, ruínas afundadas tortas,
## bolhas subindo da água e ossadas.


func montar() -> void:
	var m := centro()
	var musgo := pedra_tingida(Color(0.5, 0.68, 0.36))
	var verde := Color("#9dff3a")
	for i in 22:
		var a := TAU * i / 22.0 + _rng.randf() * 0.2
		var r := _rng.randf_range(32.0, 68.0)
		var p := em(m, cos(a) * r, sin(a) * r)
		if Relevo.estrada(p.x, p.z) > 0.01:
			continue
		var alto := _rng.randf_range(3.0, 9.0)
		var modelo_c := Vegetacao.modelo("Mushroom_Common", "veneno", 0.5)
		var no := MeshInstance3D.new()
		no.mesh = modelo_c[0]
		no.transform = Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * alto * 2.0), p) * (modelo_c[1] as Transform3D)
		no.visibility_range_end = 220.0
		add_child(no)
		solido(forma_cilindro(0.18 * alto, alto), p + Vector3.UP * alto / 2.0, 0.0, Jogador.CAMADA_VEGETACAO)
		if i % 3 == 0:
			luz(p + Vector3.UP * alto, verde, 1.5, 12.0)
	for i in 12:
		var a := _rng.randf() * TAU
		var r := _rng.randf_range(20.0, 80.0)
		var p := em(m, cos(a) * r, sin(a) * r, -0.8)
		coluna(p, _rng.randf_range(4.0, 8.0), musgo, _rng.randf() < 0.6)
	for p in [Vector2(-14, -20), Vector2(24, 6), Vector2(-26, 18)]:
		var base := em(m, p.x, p.y, -0.6)
		caixa(Vector3(7.0, 3.4, 0.9), base + Vector3(0, 1.4, 0), musgo, Vector3(_rng.randf_range(-0.15, 0.15), _rng.randf() * TAU, _rng.randf_range(-0.25, 0.25)))
	for i in 8:
		var a := TAU * i / 8.0
		var bolhas := Efeitos.particulas(Color(0.62, 1.0, 0.24, 0.75), 18, 8.0, 0.25, 0.14)
		bolhas.gravity = Vector3(0, 0.9, 0)
		bolhas.lifetime = 2.4
		bolhas.preprocess = 2.4
		bolhas.position = Vector3(m.x + cos(a) * 55.0, Relevo.AGUA_DO_VENENO, m.z + sin(a) * 55.0)
		bolhas.visibility_range_end = 90.0
		add_child(bolhas)
	var vapor := Efeitos.particulas(Color(0.55, 0.85, 0.25, 0.14), 40, 50.0, 0.2, 2.6)
	vapor.gravity = Vector3(0.2, 0.05, 0.1)
	vapor.lifetime = 8.0
	vapor.preprocess = 8.0
	vapor.position = m + Vector3(0, 0.6, 0)
	vapor.visibility_range_end = 150.0
	add_child(vapor)
	placa(Relevo.no_chao(-424.0, -138.0, 0.0), "Charco Venenoso", PI / 2.0)
