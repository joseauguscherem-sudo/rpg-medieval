class_name FlorestaElfica
extends RegiaoBase
## Floresta Mal-Assombrada: ruínas élficas no meio das árvores retorcidas. Arcos quebrados,
## colunas, o altar do cristal roxo, cogumelos que brilham e vaga-lumes.


func montar() -> void:
	var m := centro()
	var pedra := pedra_tingida(Color(0.52, 0.45, 0.7))
	var roxo := Color("#9a4cf0")
	# arcos sobre a estrada
	for p: Array in [[Vector2(-34, 22), 0.9], [Vector2(34, 19), -0.55]]:
		_arco(em(m, p[0].x, p[0].y), p[1], pedra, false)
	# praça circular de colunas e arcos caídos
	for i in 12:
		var a := TAU * i / 12.0
		if absf(wrapf(a - 0.5, -PI, PI)) < 0.4 or absf(wrapf(a - 2.6, -PI, PI)) < 0.4:
			continue                              # a estrada passa
		coluna(em(m, cos(a) * 20.0, sin(a) * 20.0, -0.1), 6.5, pedra, _rng.randf() < 0.45)
	_templo(em(m, 4.0, -30.0), pedra, roxo)
	for i in 5:
		var a := _rng.randf() * TAU
		_arco(em(m, cos(a) * _rng.randf_range(38.0, 62.0), sin(a) * _rng.randf_range(38.0, 62.0)), _rng.randf() * TAU, pedra, true)
	# muros caídos
	var o := Obra.new(95)
	o.tingir(Color(0.5, 0.42, 0.68))
	for i in 14:
		var a := _rng.randf() * TAU
		var r := _rng.randf_range(26.0, 70.0)
		var base := em(m, cos(a) * r, sin(a) * r, -0.2)
		if Relevo.estrada(base.x, base.z) > 0.02:
			continue
		var giro := _rng.randf() * TAU
		var quantos := _rng.randi_range(2, 4)
		for k in quantos:
			var alto := Vector3(1, _rng.randf_range(0.3, 1.0), 1)
			o.por("Wall_UnevenBrick_Straight", base + Basis(Vector3.UP, giro) * Vector3(k * 2.0, 0, 0), giro, alto)
			solido(forma_caixa(Vector3(2.0, 3.0 * alto.y, 0.5)), base + Basis(Vector3.UP, giro) * Vector3(k * 2.0, 1.5 * alto.y, 0), giro)
		o.por("Prop_Vine%d" % [1, 2, 4, 5][i % 4], base + Basis(Vector3.UP, giro) * Vector3(0, 2.2, 0.12), giro)
	o.fechar(self, 220.0)
	# cristais, cogumelos e vaga-lumes
	for i in 26:
		var a := _rng.randf() * TAU
		var r := _rng.randf_range(14.0, 85.0)
		var p := em(m, cos(a) * r, sin(a) * r)
		if Relevo.estrada(p.x, p.z) > 0.02:
			continue
		if i % 2:
			for k in _rng.randi_range(2, 4):
				cristal(p + Vector3(_rng.randf_range(-1.2, 1.2), -0.2, _rng.randf_range(-1.2, 1.2)), _rng.randf_range(0.7, 2.4), roxo if k % 2 else Color("#4fd0e0"))
			if i % 4 == 1:
				luz(p + Vector3.UP * 1.6, roxo, 1.6, 9.0)
		else:
			_cogumelo(p, _rng.randf_range(1.6, 4.2))
	for i in 10:
		var a := TAU * i / 10.0
		var enxame := Efeitos.particulas(Color(0.75, 0.55, 1.0, 0.9), 14, 6.0, 0.35, 0.06)
		enxame.gravity = Vector3(0, 0.05, 0)
		enxame.lifetime = 4.0
		enxame.preprocess = 4.0
		enxame.position = em(m, cos(a) * 30.0, sin(a) * 30.0, 1.8)
		enxame.visibility_range_end = 70.0
		add_child(enxame)
	placa(em(m, -60.0, 46.0), "Floresta Mal-Assombrada")


func _arco(p: Vector3, giro: float, pedra: Material, quebrado: bool) -> void:
	var base := Basis(Vector3.UP, giro)
	for s in [-1.0, 1.0]:
		var alto := 6.0 if not quebrado or s < 0 else _rng.randf_range(2.0, 4.0)
		var pe := p + base * Vector3(s * 3.6, 0, 0)
		cilindro(0.55, 0.7, alto, pe + Vector3.UP * (alto / 2.0 - 0.2), pedra, true, 8, 300.0)
	var passos := 12
	for i in passos:
		if quebrado and i > passos * 0.4:
			break
		var a := PI - i * PI / (passos - 1)
		var onde := p + base * Vector3(cos(a) * 3.6, 6.0 + sin(a) * 2.4, 0)
		var pedaco := peca(caixa_mesh(Vector3(1.25, 0.8, 0.9)), onde, pedra, 300.0)
		pedaco.basis = base * Basis(Vector3.BACK, a - PI / 2.0)


## O altar no fim da praça, com o cristal flutuando.
func _templo(p: Vector3, pedra: Material, roxo: Color) -> void:
	for k in 3:
		caixa(Vector3(14.0 - k * 3.0, 0.5, 10.0 - k * 2.4), p + Vector3(0, 0.25 + k * 0.5, 0), pedra, Vector3.ZERO, false, 300.0)
	solido(forma_caixa(Vector3(14.0, 0.5, 10.0)), p + Vector3(0, 0.1, 0))
	for x in [-5.6, -2.8, 2.8, 5.6]:
		coluna(p + Vector3(x, 0.4, -3.6), 7.0, pedra, absf(x) > 5.0)
	var pivo := Node3D.new()
	pivo.position = p + Vector3(0, 3.4, 0)
	add_child(pivo)
	var m := brilhante(roxo, 2.2)
	for lado in [1.0, -1.0]:
		var ponta := MeshInstance3D.new()
		ponta.mesh = cilindro_mesh(0.0 if lado > 0 else 0.8, 0.8 if lado > 0 else 0.0, 1.8, 6)
		ponta.material_override = m
		ponta.position.y = lado * 0.9
		ponta.visibility_range_end = 400.0
		pivo.add_child(ponta)
	var gira := pivo.create_tween().set_loops()
	gira.tween_property(pivo, "rotation:y", TAU, 9.0).from(0.0)
	var flutua := pivo.create_tween().set_loops()
	flutua.tween_property(pivo, "position:y", p.y + 4.1, 2.4).set_trans(Tween.TRANS_SINE)
	flutua.tween_property(pivo, "position:y", p.y + 3.4, 2.4).set_trans(Tween.TRANS_SINE)
	luz(p + Vector3(0, 4.5, 0), roxo, 3.2, 20.0)
	solido(forma_cilindro(1.0, 5.0), p + Vector3(0, 2.5, 0))


func _cogumelo(p: Vector3, alto: float) -> void:
	var m := Vegetacao.modelo("Mushroom_Common", "sombra", 0.5)
	var no := MeshInstance3D.new()
	no.mesh = m[0]
	no.transform = Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * alto * 2.0), p) * (m[1] as Transform3D)
	no.visibility_range_end = 140.0
	add_child(no)
	if alto > 3.0:
		solido(forma_cilindro(0.5, alto), p + Vector3.UP * alto / 2.0, 0.0, Jogador.CAMADA_VEGETACAO)
		luz(p + Vector3.UP * alto, Color("#a45cff"), 1.1, 7.0)
