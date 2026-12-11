class_name Fronteiras
extends MundoBase
## Paredões de pedra entre as regiões (ver Regioes.PAREDES), com as passagens marcadas por
## dois marcos de pedra. A parede invisível segura quem tentar escalar.

var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = 91
	var pedras: Array[Transform3D] = []
	for parede: Array in Regioes.PAREDES:
		_levantar(parede[0], parede[1], parede[2], pedras)
	copias(Natureza.pedregulho(1), null, pedras, 150.0, true, 40.0)


func _levantar(de: Vector2, ate: Vector2, passagens: Array, pedras: Array[Transform3D]) -> void:
	var comp := de.distance_to(ate)
	var rumo := (ate - de) / comp
	var meios: Array = passagens.map(func(p): return (p - de).dot(rumo))
	meios.sort()
	var inicio := 0.0
	for meio: float in meios + [comp + Regioes.LARGURA / 2.0]:
		var fim := minf(comp, meio - Regioes.LARGURA / 2.0)
		if fim - inicio > 0.5:
			_trecho(de + rumo * inicio, de + rumo * fim, pedras)
		if meio <= comp:
			for lado in [-1.0, 1.0]:
				_marco(de + rumo * (meio + lado * (Regioes.LARGURA / 2.0 + 0.4)))
		inicio = meio + Regioes.LARGURA / 2.0


func _trecho(de: Vector2, ate: Vector2, pedras: Array[Transform3D]) -> void:
	var meio := (de + ate) * 0.5
	var comp := de.distance_to(ate)
	var giro := atan2(-(ate - de).y, (ate - de).x)
	solido(forma_caixa(Vector3(comp, 9.0, 1.6)), Vector3(meio.x, 4.5, meio.y), giro)
	var passos := maxi(1, int(comp / 3.6))
	for i in passos + 1:
		var p := de.lerp(ate, float(i) / passos)
		var e := _rng.randf_range(1.9, 3.4)
		pedras.append(Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3(e, e * 1.35, e)),
			Vector3(p.x + _rng.randf_range(-0.6, 0.6), 0.5, p.y + _rng.randf_range(-0.6, 0.6))))


## Pilar de pedra na beira da passagem, com um cristal pra se achar de longe.
func _marco(p: Vector2) -> void:
	var pedra := textura("rocha", 1.6, Color(1.05, 1.0, 0.95))
	bloco(Vector3(1.4, 5.0, 1.4), Vector3(p.x, 2.5, p.y), pedra)
	var topo := MeshInstance3D.new()
	topo.mesh = cilindro_mesh(0.0, 0.45, 0.9, 4)
	topo.material_override = cor(Color("#ffce6a"), true)
	topo.position = Vector3(p.x, 5.5, p.y)
	topo.visibility_range_end = 150.0
	add_child(topo)
