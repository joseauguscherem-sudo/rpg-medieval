class_name Lote
extends RegiaoBase
## Terreno plano do tamanho de uma cidade, longe dos monstros, esperando o dia em que o jogador
## puder comprar (nível 40+, a construir).


func montar() -> void:
	var madeira := textura("madeira", 1.2, Color(0.82, 0.72, 0.6))
	chao(ret(), textura("grama", 4.0, Color(0.95, 1.05, 0.78)), 0.012)
	var area := ret().grow(-14.0)
	var postes: Array[Transform3D] = []
	var travessas: Array[Transform3D] = []
	var cantos := [area.position, Vector2(area.end.x, area.position.y), area.end, Vector2(area.position.x, area.end.y)]
	for i in 4:
		var a: Vector2 = cantos[i]
		var b: Vector2 = cantos[(i + 1) % 4]
		var passos := int(a.distance_to(b) / 5.0)
		var giro := atan2(-(b - a).y, (b - a).x)
		for k in passos:
			var p := a.lerp(b, float(k) / passos)
			var q := a.lerp(b, (k + 0.5) / passos)
			postes.append(Transform3D(Basis.IDENTITY, Vector3(p.x, 0.55, p.y)))
			if not (i == 0 and absf(q.x - area.get_center().x) < 6.0):
				travessas.append(Transform3D(Basis(Vector3.UP, giro), Vector3(q.x, 0.75, q.y)))
	copias(caixa_mesh(Vector3(0.22, 1.1, 0.22)), madeira, postes, 90.0)
	copias(caixa_mesh(Vector3(a_passo(area), 0.12, 0.1)), madeira, travessas, 90.0)
	for c: Vector2 in cantos:
		cilindro(0.2, 0.24, 3.4, Vector3(c.x, 1.7, c.y), madeira)
		peca(caixa_mesh(Vector3(1.2, 0.7, 0.05)), Vector3(c.x + 0.7, 3.0, c.y), cor(Color("#b8452f")), 90.0, false)
	placa(Vector3(area.get_center().x, 0, area.position.y - 2.0), "Terreno do futuro (nível 40+)")
	espalhar(Natureza.capim(), 700, area, Vector2(0.6, 1.1), 34.0)
	for v in 3:
		espalhar(Natureza.canteiro_de_flores(v), 40, area, Vector2(0.8, 1.2), 32.0)
	espalhar(Natureza.carvalho(1), 24, ret().grow(-3.0), Vector2(0.9, 1.3), 120.0, [ret().grow(-11.0), Rect2(ret().get_center().x - 10, ret().position.y - 2, 20, 130)], 0.38)


func a_passo(area: Rect2) -> float:
	return area.size.x / int(area.size.x / 5.0)
