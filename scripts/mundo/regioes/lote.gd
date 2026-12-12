class_name Lote
extends RegiaoBase
## Os três terrenos perto da vila. À venda: cerca, entrada e uma placa. Comprado (Guilda de Oakhaven):
## casa, fogueira de descanso, arca e horta. Ver Terrenos.


func montar() -> void:
	add_to_group("lotes")
	for i in Relevo.TERRENOS.size():
		var m := Terrenos.centro_de(i)
		_cerca(m)
		if jogador != null and jogador.terrenos.get(Terrenos.LOTES[i]["id"], false):
			_casa(m, i)
		else:
			_a_venda(m, i)


## Comprou um terreno: refaz tudo com o estado novo.
func reconstruir() -> void:
	for filho in get_children():
		remove_child(filho)
		filho.queue_free()
	montar()


func _cerca(m: Vector3) -> void:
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


func _a_venda(m: Vector3, i: int) -> void:
	var l: Dictionary = Terrenos.LOTES[i]
	bandeira(em(m, cos(1.45) * 17.0, sin(1.45) * 17.0, 3.2), 0.0, Color(0.72, 0.27, 0.18), 1.4)
	placa(em(m, 0, 18.5), "%s — à venda: %d moedas (nível %d). Guilda de Oakhaven" % [l["nome"], l["preco"], l["nivel"]])
	var area := cilindro_mesh(0.16, 0.16, 0.1, 6)
	for k in 12:
		var a := _rng.randf() * TAU
		peca(area, em(m, cos(a) * _rng.randf_range(2, 14), sin(a) * _rng.randf_range(2, 14), 0.05), cor(Color(0.9, 0.85, 0.5)), 40.0, false)


func _casa(m: Vector3, i: int) -> void:
	var l: Dictionary = Terrenos.LOTES[i]
	var plano: Array = [[6, 6, 1, "reboco"], [6, 8, 2, "enxaimel"], [8, 8, 2, "pedra"]][i]
	var base := em(m, -5.0, -5.0)
	casa_do_kit(base, 0.0, plano[0], plano[1], plano[2], plano[3])
	fumaca(base + Vector3(0, plano[2] * 3.0 + 5.0, 0))
	bandeira(em(m, cos(1.45) * 17.0, sin(1.45) * 17.0, 3.2), 0.0, Color(0.2, 0.5, 0.78), 1.4)     # azul: tem dono
	placa(em(m, 0, 18.5), l["nome"])
	# fogueira de descanso, com bancos
	var fogo := Terrenos.descanso_de(i)
	fogueira(fogo, 1.1)
	adereco("Bench", fogo + Vector3(-2.2, 0, 0.4), PI / 2.0, 1.0, Vector3(0.6, 0.8, 1.8))
	adereco("Bench", fogo + Vector3(2.2, 0, -0.4), -PI / 2.0, 1.0, Vector3(0.6, 0.8, 1.8))
	# arca da casa, barris e caixas
	adereco("Chest_Wood", em(m, -1.0, -2.2), 0.3, 1.3, Vector3(1.0, 0.8, 0.7))
	adereco("Barrel", em(m, 3.2, -6.5), 0.6, 1.1, Vector3(0.8, 1.0, 0.8))
	adereco("Barrel", em(m, 4.2, -6.2), 1.4, 1.1, Vector3(0.8, 1.0, 0.8))
	adereco("Crate_Wooden", em(m, 5.6, -5.4), 0.3, 1.0, Vector3(0.9, 0.9, 0.9))
	# horta
	var planta := Vegetacao.modelo("Plant_1", "", 1.6)
	var lugares: Array[Transform3D] = []
	for fila in 3:
		for k in 6:
			var p := em(m, 6.0 + k * 1.1, -2.0 + fila * 1.5, -0.03)
			var e := _rng.randf_range(0.5, 0.75)
			lugares.append(Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * e), p) * (planta[1] as Transform3D))
	copias(planta[0], null, lugares, 60.0, false)
