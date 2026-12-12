class_name PicosGelados
extends RegiaoBase
## O vale do dragão de gelo: cristais enormes, ruínas congeladas e neve caindo.


func montar() -> void:
	var m := centro()
	var gelado := pedra_tingida(Color(0.85, 1.02, 1.3))
	var azul := Color("#8fd8ff")
	for i in 34:
		var a := TAU * i / 34.0 + _rng.randf() * 0.15
		var r := _rng.randf_range(31.0, 44.0)
		var p := em(m, cos(a) * r, sin(a) * r, -0.3)
		if Relevo.estrada(p.x, p.z) > 0.01:
			continue
		for k in _rng.randi_range(1, 3):
			cristal(p + Vector3(_rng.randf_range(-1.5, 1.5), 0, _rng.randf_range(-1.5, 1.5)), _rng.randf_range(1.4, 6.5), azul, k == 0)
		if i % 6 == 0:
			luz(p + Vector3.UP * 3.0, azul, 1.8, 12.0)
	for i in 8:
		var a := TAU * i / 8.0 + 0.4
		var p := em(m, cos(a) * 22.0, sin(a) * 22.0, -0.2)
		if Relevo.estrada(p.x, p.z) > 0.01:
			continue
		coluna(p, 7.0, gelado, i % 3 == 0)
	for s in [-1.0, 1.0]:
		coluna(em(m, s * 5.0, -42.0), 10.0, gelado, false)
	caixa(Vector3(12.0, 1.2, 1.6), em(m, 0, -42.0, 10.9), gelado, Vector3.ZERO, false, 400.0)
	var neve := Efeitos.particulas(Color(0.95, 0.98, 1.0, 0.85), 420, 40.0, 0.3, 0.07)
	neve.gravity = Vector3(0.5, -1.5, 0.2)
	neve.lifetime = 7.0
	neve.preprocess = 7.0
	neve.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	neve.emission_box_extents = Vector3(45, 1, 45)
	neve.position = m + Vector3(0, 11.0, 0)
	neve.visibility_range_end = 140.0
	add_child(neve)
	placa(Relevo.no_chao(-208.0, 352.0, 0.0), "Picos Gelados")
