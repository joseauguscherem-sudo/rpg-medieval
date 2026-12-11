class_name Alvos

## Lobos vivos até "distancia" do ponto (medindo no chão), do mais perto pro mais longe.
static func perto(mundo: Node, ponto: Vector3, distancia: float) -> Array[Lobo]:
	var achados: Array[Lobo] = []
	for n in mundo.get_children():
		if not n is Lobo or n.estado == Lobo.Estado.MORTO:
			continue
		if Vector2(n.global_position.x - ponto.x, n.global_position.z - ponto.z).length() <= distancia:
			achados.append(n)
	achados.sort_custom(func(a, b): return a.global_position.distance_squared_to(ponto) < b.global_position.distance_squared_to(ponto))
	return achados
