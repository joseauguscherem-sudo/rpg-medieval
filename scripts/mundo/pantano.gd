class_name Pantano
extends MundoBase
## O que vive na beira do lago: árvores secas e as criaturas.


func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1764
	var secas: Array[Transform3D] = []
	for i in 11:
		var a := rng.randf_range(-1.4, 2.6)
		var r := rng.randf_range(1.28, 1.55)
		var p := Floresta.LAGO + Vector2(cos(a) * Floresta.LAGO_RAIO.x, sin(a) * Floresta.LAGO_RAIO.y) * r
		if Floresta._distancia_de_caminho(p, Floresta.RAMAL_LAGO) < 4.0:
			continue
		var e := rng.randf_range(0.8, 1.3)
		secas.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * e), Vector3(p.x, 0, p.y)))
		solido(forma_cilindro(0.35 * e, 3.4), Vector3(p.x, 1.7, p.y), 0, Jogador.CAMADA_VEGETACAO)
	copias(Natureza.arvore_seca(), null, secas, 110.0)
	_passarelas()


## Tábuas sobre a lama, contornando o lado sul e oeste do lago.
func _passarelas() -> void:
	var madeira := textura("madeira", 1.4, Color(0.62, 0.52, 0.4))
	var tabuas: Array[Transform3D] = []
	var estacas: Array[Transform3D] = []
	var anterior := Vector2.ZERO
	for i in 46:
		var a := lerpf(0.5, 3.3, i / 45.0)
		var p := Floresta.LAGO + Vector2(cos(a) * Floresta.LAGO_RAIO.x, sin(a) * Floresta.LAGO_RAIO.y) * 1.2 * Floresta.forma_do_lago(a)
		if i > 0:
			var meio := (anterior + p) * 0.5
			var giro := atan2(-(p - anterior).y, (p - anterior).x)
			tabuas.append(Transform3D(Basis(Vector3.UP, giro).scaled(Vector3(anterior.distance_to(p) / 1.2, 1.0, 1.0)), Vector3(meio.x, 0.13, meio.y)))
			if i % 4 == 0:
				for lado in [-1.0, 1.0]:
					var q: Vector2 = meio + (p - anterior).orthogonal().normalized() * lado
					estacas.append(Transform3D(Basis.IDENTITY, Vector3(q.x, 0.4, q.y)))
		anterior = p
	copias(caixa_mesh(Vector3(1.22, 0.08, 1.9)), madeira, tabuas, 90.0, false)
	copias(cilindro_mesh(0.07, 0.09, 0.9, 6), madeira, estacas, 60.0)
