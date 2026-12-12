class_name EstabuloDeOakhaven
extends RegiaoBase
## Logo depois do portão sul da vila: o curral com cavalos e uma zebra, o galpão aberto e a placa.
## Quem vende é o Dalen (Povo.GENTE["dalen"]). Aperte G longe dele pra chamar a montaria que tu comprou.

const CENTRO := Vector2(19.0, 38.0)


func centro() -> Vector3:
	return Relevo.no_chao(CENTRO.x, CENTRO.y, 0.0)


func montar() -> void:
	var m := centro()
	var o := Obra.new(211)
	# cerca em volta do curral (14 x 10), com o vão da porteira virado pra estrada, a oeste
	var meia_x := 7.0
	var meia_z := 5.0
	var cantos := [Vector2(-meia_x, -meia_z), Vector2(meia_x, -meia_z), Vector2(meia_x, meia_z), Vector2(-meia_x, meia_z)]
	for i in 4:
		var a: Vector2 = cantos[i]
		var b: Vector2 = cantos[(i + 1) % 4]
		var d := b - a
		var n := maxi(1, roundi(d.length() / 2.0))
		var giro := atan2(-d.y, d.x)
		for k in n:
			var p := a.lerp(b, (k + 0.5) / n)
			if i == 3 and absf(p.y) < 2.2:
				continue                                      # a porteira
			var onde := em(m, p.x, p.y)
			o.por("Prop_WoodenFence_Single", onde, giro, Vector3(d.length() / n / 2.0, 1.2, 1))
		if i != 3:
			solido(forma_caixa(Vector3(d.length(), 1.0, 0.2)), em(m, (a.x + b.x) / 2.0, (a.y + b.y) / 2.0, 0.5), giro)
		else:
			solido(forma_caixa(Vector3(meia_z - 2.2, 1.0, 0.2)), em(m, a.x, (meia_z + 2.2) / 2.0, 0.5), giro)
			solido(forma_caixa(Vector3(meia_z - 2.2, 1.0, 0.2)), em(m, a.x, -(meia_z + 2.2) / 2.0, 0.5), giro)
	# galpão aberto no fundo do curral
	var galpao := Transform3D(Basis(Vector3.UP, PI / 2.0), em(m, 3.0, 0.0))
	for c in [Vector3(-2.4, 0, -3.8), Vector3(2.4, 0, -3.8), Vector3(-2.4, 0, 3.8), Vector3(2.4, 0, 3.8)]:
		cilindro(0.16, 0.2, 3.0, em(m, 3.0 + c.z, c.x, 1.5), Obra.madeira())
	o.telhado(galpao, 4, 8, 3.0)
	o.fechar(self, 240.0)
	adereco("Bucket_Wooden_1", em(m, 5.6, 2.8), 0.4, 1.2)
	adereco("Barrel", em(m, 6.0, -2.4), 0.2, 1.1, Vector3(0.8, 1.0, 0.8))
	adereco("Crate_Wooden", em(m, 5.9, -3.4), 0.9, 1.0, Vector3(0.9, 0.9, 0.9))
	adereco("Bench", em(m, -9.0, 3.6), -PI / 2.0, 1.0, Vector3(0.6, 0.8, 1.8))
	placa(em(m, -9.4, -2.6), "Estábulo de Oakhaven", -PI / 2.0)
	# quem mora no curral
	for dados: Array in [["cavalo", -1.5, -2.0, 0.6], ["cavalo", 1.2, 2.4, 2.4], ["zebra", -2.8, 0.8, 4.0]]:
		var b := Bicho.new()
		b.especie = dados[0]
		b.passeio = 3.0
		b.position = em(m, dados[1], dados[2])
		b.rotation.y = dados[3]
		add_child(b)
