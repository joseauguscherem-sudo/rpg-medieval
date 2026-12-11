extends Node3D
class_name CidadeMistwatchAguas3D

func _ready() -> void:
	if get_child_count() == 0:
		construir_cidade()

func construir_cidade() -> void:
	var mat_agua := ConstrutorBase3D.obter_material("mistwatch_agua", Color(0.12, 0.42, 0.52, 0.88), 0.14, 0.12)
	var mat_deck := ConstrutorBase3D.obter_material("mistwatch_deck", Color(0.55, 0.44, 0.30), 0.80)
	var mat_marmore := ConstrutorBase3D.obter_material("mistwatch_marmore", Color(0.76, 0.78, 0.80), 0.65)
	var mat_telhado_azul := ConstrutorBase3D.obter_material("mistwatch_telhado", Color(0.18, 0.44, 0.58), 0.60)
	var mat_cristal := ConstrutorBase3D.obter_material("mistwatch_cristal", Color(0.35, 0.92, 0.98), 0.15, 0.1, Color(0.25, 0.85, 0.95), 2.2)

	ConstrutorBase3D.criar_bloco(self, "LagoaMistwatch", Vector3(84.0, 0.25, 84.0), Vector3(0, -0.4, 0), Vector3.ZERO, mat_agua, false)
	ConstrutorBase3D.criar_cilindro(self, "PlataformaCentral", 12.0, 12.5, 0.8, Vector3(0, 0.4, 0), Vector3.ZERO, mat_marmore, 20)
	for i in range(8):
		var a := (TAU / 8.0) * i
		ConstrutorBase3D.criar_cilindro(self, "ColunaSantuario_%d" % i, 0.45, 0.52, 6.2, Vector3(cos(a) * 8.5, 3.9, sin(a) * 8.5), Vector3.ZERO, mat_marmore, 10)
	ConstrutorBase3D.criar_cilindro(self, "CupulaSantuario", 1.5, 9.8, 3.4, Vector3(0, 8.6, 0), Vector3.ZERO, mat_telhado_azul, 16, false)
	ConstrutorBase3D.criar_esfera_organica(self, "OrbeArcanoCentral", 1.1, Vector3.ONE, Vector3(0, 4.5, 0), mat_cristal, false)

	var satelites := [
		{"pos": Vector3(-24, 0, 0), "ponte_pos": Vector3(-15, 0.55, 0), "ponte_tam": Vector3(11.0, 0.4, 3.6)},
		{"pos": Vector3(24, 0, 0), "ponte_pos": Vector3(15, 0.55, 0), "ponte_tam": Vector3(11.0, 0.4, 3.6)},
		{"pos": Vector3(0, 0, -24), "ponte_pos": Vector3(0, 0.55, -15), "ponte_tam": Vector3(3.6, 0.4, 11.0)},
		{"pos": Vector3(0, 0, 24), "ponte_pos": Vector3(0, 0.55, 15), "ponte_tam": Vector3(3.6, 0.4, 11.0)},
	]
	for idx in range(satelites.size()):
		var s: Dictionary = satelites[idx]
		var p: Vector3 = s["pos"]
		ConstrutorBase3D.criar_bloco(self, "Ponte_%d" % idx, s["ponte_tam"], s["ponte_pos"], Vector3.ZERO, mat_deck)
		ConstrutorBase3D.criar_bloco(self, "DeckSatelite_%d" % idx, Vector3(14.0, 0.6, 14.0), p + Vector3(0, 0.5, 0), Vector3.ZERO, mat_deck)
		for dx in [-6.0, 6.0]:
			for dz in [-6.0, 6.0]:
				ConstrutorBase3D.criar_cilindro(self, "Palafita_%d_%d_%d" % [idx, int(dx), int(dz)], 0.28, 0.32, 3.0, p + Vector3(dx, -1.0, dz), Vector3.ZERO, mat_deck, 8)
		ConstrutorBase3D.criar_bloco(self, "CasaAgua_%d" % idx, Vector3(7.0, 3.8, 6.5), p + Vector3(-1.5, 2.7, -1.5), Vector3.ZERO, mat_marmore)
		ConstrutorBase3D.criar_telhado_duas_aguas(self, "TelhadoAgua_%d" % idx, 8.0, 2.8, 7.5, p + Vector3(-1.5, 6.0, -1.5), Vector3.ZERO, mat_telhado_azul)
		ConstrutorBase3D.criar_cilindro(self, "TorreFarol_%d" % idx, 1.4, 1.8, 9.5, p + Vector3(4.2, 5.4, 3.8), Vector3.ZERO, mat_marmore, 12)
		ConstrutorBase3D.criar_esfera_organica(self, "CristalFarol_%d" % idx, 0.75, Vector3(1, 1.4, 1), p + Vector3(4.2, 11.2, 3.8), mat_cristal, false)
