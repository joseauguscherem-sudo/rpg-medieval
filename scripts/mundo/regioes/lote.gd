class_name Lote
extends RegiaoBase
## Terrenos planos perto da vila, cercados, esperando o dia em que o jogador puder comprar
## (nível 40+, a construir).


func montar() -> void:
	for i in Relevo.TERRENOS.size():
		_terreno(Relevo.no_chao(Relevo.TERRENOS[i].x, Relevo.TERRENOS[i].y, 0.0))


func _terreno(m: Vector3) -> void:
	var o := Obra.new(int(m.x))
	const LADOS := 28
	for i in LADOS:
		var a := TAU * i / LADOS
		var b := TAU * (i + 1) / LADOS
		if i == 7:
			continue                                  # a entrada
		var p := em(m, cos(a) * 17.0, sin(a) * 17.0)
		var q := em(m, cos(b) * 17.0, sin(b) * 17.0)
		var d := q - p
		var comp := Vector2(d.x, d.z).length()
		var giro := atan2(-d.z, d.x)
		var n := maxi(1, roundi(comp / 2.0))
		for k in n:
			var onde := p.lerp(q, (k + 0.5) / n)
			onde.y = Relevo.altura(onde.x, onde.z)
			o.por("Prop_WoodenFence_Single", onde, giro, Vector3(comp / n / 2.0, 1.2, 1))
		var meio := (p + q) / 2.0
		solido(forma_caixa(Vector3(comp, 1.0, 0.2)), meio + Vector3(0, 0.5, 0), giro)
	o.fechar(self, 150.0)
	for a in [1.45, 1.95]:
		var p := em(m, cos(a) * 17.0, sin(a) * 17.0)
		cilindro(0.2, 0.24, 3.2, p + Vector3(0, 1.6, 0), Obra.madeira())
	bandeira(em(m, cos(1.45) * 17.0, sin(1.45) * 17.0, 3.2), 0.0, Color(0.72, 0.27, 0.18), 1.4)
	placa(em(m, 0, 18.5), "Terreno do futuro (nível 40+)")
	var area := cilindro_mesh(0.16, 0.16, 0.1, 6)
	for i in 12:
		var a := _rng.randf() * TAU
		peca(area, em(m, cos(a) * _rng.randf_range(2, 14), sin(a) * _rng.randf_range(2, 14), 0.05), cor(Color(0.9, 0.85, 0.5)), 40.0, false)
