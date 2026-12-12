class_name PlanaltoDasTempestades
extends RegiaoBase
## O topo do planalto, onde mora o dragão de raio: círculo de pedras em pé, para-raios e
## relâmpagos caindo de tempos em tempos.

var _relogio := 2.0
var _meio := Vector3.ZERO


func montar() -> void:
	_meio = centro()
	var pedra := pedra_tingida(Color(0.58, 0.62, 0.78))
	var amarelo := Color("#ffe36b")
	for i in 14:
		var a := TAU * i / 14.0
		if absf(wrapf(a - 2.3, -PI, PI)) < 0.45:
			continue                          # a estrada chega por aqui
		var p := em(_meio, cos(a) * 34.0, sin(a) * 34.0, -0.2)
		var alto := _rng.randf_range(5.0, 9.5)
		caixa(Vector3(2.0, alto, 1.2), p + Vector3(0, alto / 2.0, 0), pedra, Vector3(_rng.randf_range(-0.07, 0.07), -a, _rng.randf_range(-0.07, 0.07)), true, 500.0)
		peca(caixa_mesh(Vector3(0.2, alto * 0.5, 1.24)), p + Vector3(0, alto * 0.55, 0), brilhante(amarelo, 2.2), 300.0, false).rotation.y = -a
	for p in [Vector2(-18, -20), Vector2(20, -17), Vector2(6, -32), Vector2(-28, 8)]:
		var pe := em(_meio, p.x, p.y)
		cilindro(0.12, 0.3, 11.0, pe + Vector3(0, 5.5, 0), cor(Color(0.28, 0.27, 0.3)), true, 6, 500.0)
		peca(cilindro_mesh(0.0, 0.45, 0.9, 4), pe + Vector3(0, 11.4, 0), brilhante(amarelo, 2.6), 400.0, false)
	for i in 16:
		var a := _rng.randf() * TAU
		var r := _rng.randf_range(8.0, 50.0)
		cristal(em(_meio, cos(a) * r, sin(a) * r, -0.2), _rng.randf_range(0.5, 1.8), amarelo)
	placa(Relevo.no_chao(184.0, 326.0, 0.0), "Planalto das Tempestades")


func _process(delta: float) -> void:
	if jogador == null or jogador.global_position.distance_to(_meio) > 260.0:
		return
	_relogio -= delta
	if _relogio > 0.0:
		return
	_relogio = _rng.randf_range(2.5, 6.0)
	var a := _rng.randf() * TAU
	var r := _rng.randf_range(20.0, 60.0)
	_relampago(em(_meio, cos(a) * r, sin(a) * r))


func _relampago(ate: Vector3) -> void:
	var raiz := Node3D.new()
	add_child(raiz)
	var m := brilhante(Color("#eaf2ff"), 5.0)
	var antes := ate + Vector3(0, 60.0, 0)
	for i in range(1, 9):
		var f := i / 8.0
		var ponto := (ate + Vector3(0, 60.0, 0)).lerp(ate, f)
		if i < 8:
			ponto += Vector3(_rng.randf_range(-3, 3), 0, _rng.randf_range(-3, 3))
		var trecho := MeshInstance3D.new()
		trecho.mesh = cilindro_mesh(0.12, 0.2, antes.distance_to(ponto), 4)
		trecho.material_override = m
		trecho.position = (antes + ponto) / 2.0
		trecho.quaternion = Quaternion(Vector3.UP, (antes - ponto).normalized())
		raiz.add_child(trecho)
		antes = ponto
	var clarao := OmniLight3D.new()
	clarao.light_color = Color(0.8, 0.86, 1.0)
	clarao.light_energy = 7.0
	clarao.omni_range = 40.0
	clarao.position = ate + Vector3.UP * 4.0
	raiz.add_child(clarao)
	var t := raiz.create_tween()
	t.tween_interval(0.12)
	t.tween_property(clarao, "light_energy", 0.0, 0.2)
	t.tween_callback(raiz.queue_free)
