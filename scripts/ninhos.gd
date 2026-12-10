class_name Ninhos
## Espalha os lobos pela floresta. A cada partida eles aparecem em lugares diferentes,
## e quando renascem vão pra outro canto. Os mais fortes ficam mais fundo.

## "area" é um retângulo (x, z). "grupos": [quantos lobos no grupo, nível mínimo, nível máximo].
const ZONAS := [
	{"area": Rect2(-50, -90, 100, 28), "grupos": [[1, 3, 3], [1, 3, 3], [1, 3, 3], [2, 3, 4], [2, 3, 4]]},
	{"area": Rect2(-52, -126, 104, 34), "grupos": [[3, 5, 6], [3, 5, 6], [3, 5, 6]]},
	{"area": Rect2(-52, -166, 104, 36), "grupos": [[2, 7, 8], [2, 7, 8]]},
]
## Os donos da toca: [posição, nível, alfa].
const TOCA := [
	[Vector3(0, 0, -154), 12, true],
	[Vector3(-3, 0, -149), 10, true],
	[Vector3(3, 0, -150), 10, true],
	[Vector3(-6, 0, -139), 8, false],
	[Vector3(6, 0, -137), 8, false],
]
const LONGE_DA_TRILHA := 7.0


## Em toda partida há pelo menos um lobo raro de cada tipo, pra dar pra ver os poderes.
static func _garantir_raros(pai: Node) -> void:
	var comuns: Array = pai.get_children().filter(func(n): return n is Lobo and not n.alfa \
		and not n.guardiao and n.raridade.is_empty() and n.nivel >= 4 and n.nivel <= 8)
	comuns.shuffle()
	var faltam := ["da Geada", "da Peçonha", "do Trovão"].filter(func(t):
		return not pai.get_children().any(func(n): return n is Lobo and n.raridade == t))
	for i in mini(faltam.size(), comuns.size()):
		comuns[i].tornar_raro(faltam[i])


static func povoar(pai: Node, jogador: Jogador, floresta: Floresta) -> void:
	var bando := 0
	var centros: Array[Vector3] = []
	for zona in ZONAS:
		for g in zona["grupos"]:
			bando += 1
			var centro := ponto_livre(zona["area"], floresta, Vector3.ZERO, 0.0, centros)
			centros.append(centro)
			for i in g[0]:
				var onde := centro if i == 0 else ponto_perto(centro, floresta)
				var lobo := _novo(jogador, onde, randi_range(g[1], g[2]), false, bando if g[0] > 1 else 0)
				lobo.percepcao = 10.0 if g[0] < 3 else 13.0
				lobo.area = zona["area"]
				lobo.floresta = floresta
				pai.add_child(lobo)
	bando += 1
	for t in TOCA:
		if t[1] == 12:                      # o lugar do dono da toca é do chefe
			var chefe := Lobisomem.new()
			chefe.jogador = jogador
			chefe.position = t[0]
			chefe.percepcao = 16.0
			chefe.floresta = floresta
			pai.add_child(chefe)
			continue
		var lobo := _novo(jogador, t[0], t[1], t[2], bando)
		lobo.percepcao = 15.0
		lobo.dorme = t[2]
		lobo.floresta = floresta
		pai.add_child(lobo)
	_garantir_raros(pai)


static func _novo(jogador: Jogador, onde: Vector3, nivel: int, alfa: bool, matilha: int) -> Lobo:
	var lobo := Lobo.new()
	lobo.jogador = jogador
	lobo.position = onde
	lobo.nivel = nivel
	if not alfa and nivel <= 8 and nivel >= 4 and randf() < 0.08:
		lobo.raridade = ["da Geada", "da Peçonha", "do Trovão"].pick_random()
	lobo.alfa = alfa
	lobo.matilha = matilha
	return lobo


static func _desimpedido(p: Vector2, floresta: Floresta) -> bool:
	if floresta == null:
		return true
	for a in floresta.posicoes_arvores:
		if p.distance_squared_to(a) < 4.0:
			return false
	return true


## Um lugar qualquer da área: fora da trilha, sem árvore em cima, longe de "evitar".
static func ponto_livre(area: Rect2, floresta: Floresta, evitar: Vector3, distancia: float,
		outros: Array[Vector3] = []) -> Vector3:
	var reserva := Vector3(area.get_center().x + 12.0, 0.05, area.get_center().y)
	for tentativa in 80:
		var p := Vector2(randf_range(area.position.x, area.end.x), randf_range(area.position.y, area.end.y))
		if floresta and floresta._distancia_da_trilha(p) < LONGE_DA_TRILHA:
			continue
		if Pantano.RESERVA.has_point(p) or not _desimpedido(p, floresta):
			continue
		var onde := Vector3(p.x, 0.05, p.y)
		if distancia > 0.0 and onde.distance_to(evitar) < distancia:
			continue
		if tentativa < 60 and outros.any(func(o): return o.distance_to(onde) < 16.0):
			continue
		return onde
	return reserva


static func ponto_perto(centro: Vector3, floresta: Floresta) -> Vector3:
	for tentativa in 20:
		var p := Vector2(centro.x + randf_range(-3.5, 3.5), centro.z + randf_range(-3.5, 3.5))
		if not Pantano.RESERVA.has_point(p) and _desimpedido(p, floresta):
			return Vector3(p.x, 0.05, p.y)
	return centro

