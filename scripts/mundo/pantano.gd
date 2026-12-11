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


static func povoar(pai: Node, jogador: Jogador) -> void:
	# em volta do lago, cada bicho no seu canto
	var angulos := [3.0, 4.2, 5.4, 0.9]
	for id in angulos.size():
		var a: float = angulos[id]
		var p := Floresta.LAGO + Vector2(cos(a) * Floresta.LAGO_RAIO.x, sin(a) * Floresta.LAGO_RAIO.y) * 1.3
		var criatura := CriaturaPantano.new()
		criatura.especie = id
		criatura.nivel = 7 + id * 2
		criatura.position = Vector3(p.x, 0.05, p.y)
		criatura.jogador = jogador
		pai.add_child(criatura)
