extends Node3D
class_name CidadeOakhavenViking3D

func _ready() -> void:
	if get_child_count() == 0:
		construir_cidade()

func construir_cidade() -> void:
	var mat_madeira_escura := ConstrutorBase3D.obter_material("viking_madeira_escura", Color(0.27, 0.18, 0.11), 0.88)
	var mat_madeira_clara := ConstrutorBase3D.obter_material("viking_madeira_clara", Color(0.46, 0.33, 0.20), 0.82)
	var mat_palha_telhado := ConstrutorBase3D.obter_material("viking_telhado_palha", Color(0.42, 0.34, 0.18), 0.94)
	var mat_pedra := ConstrutorBase3D.obter_material("viking_pedra_base", Color(0.34, 0.33, 0.31), 0.92)
	var mat_ferro := ConstrutorBase3D.obter_material("viking_ferro", Color(0.20, 0.21, 0.23), 0.45, 0.8)
	var mat_vela := ConstrutorBase3D.obter_material("viking_vela_listrada", Color(0.76, 0.24, 0.18), 0.85)
	var mat_agua := ConstrutorBase3D.obter_material("agua_porto_viking", Color(0.10, 0.28, 0.38, 0.88), 0.18, 0.1)

	var lh := Node3D.new()
	lh.name = "LonghousePrincipal"
	lh.position = Vector3(0, 0, -18)
	add_child(lh)
	ConstrutorBase3D.criar_bloco(lh, "BasePedra", Vector3(13.0, 1.0, 24.0), Vector3(0, 0.5, 0), Vector3.ZERO, mat_pedra)
	ConstrutorBase3D.criar_bloco(lh, "CorpoMadeira", Vector3(11.6, 4.2, 22.4), Vector3(0, 3.1, 0), Vector3.ZERO, mat_madeira_escura)
	ConstrutorBase3D.criar_telhado_duas_aguas(lh, "TelhadoViking", 13.8, 4.4, 24.2, Vector3(0, 7.4, 0), Vector3.ZERO, mat_palha_telhado)
	ConstrutorBase3D.criar_bloco(lh, "EntradaAlpendre", Vector3(4.2, 3.4, 3.2), Vector3(0, 2.2, 12.2), Vector3.ZERO, mat_madeira_clara)
	for z_pilar in [-9.0, -3.0, 3.0, 9.0]:
		ConstrutorBase3D.criar_cilindro(lh, "PilarEsq_%d" % int(z_pilar), 0.28, 0.32, 4.6, Vector3(-6.1, 2.8, z_pilar), Vector3.ZERO, mat_madeira_clara, 10)
		ConstrutorBase3D.criar_cilindro(lh, "PilarDir_%d" % int(z_pilar), 0.28, 0.32, 4.6, Vector3(6.1, 2.8, z_pilar), Vector3.ZERO, mat_madeira_clara, 10)

	ConstrutorBase3D.criar_fogueira(self, "FogueiraCentralOakhaven", Vector3(0, 0, 2))
	for ang_i in range(4):
		var a := deg_to_rad(45.0 + ang_i * 90.0)
		ConstrutorBase3D.criar_bloco(self, "BancoPraca_%d" % ang_i, Vector3(2.8, 0.55, 0.7), Vector3(cos(a) * 4.2, 0.28, 2.0 + sin(a) * 4.2), Vector3(0, -rad_to_deg(a) + 90.0, 0), mat_madeira_clara)

	var forja := Node3D.new()
	forja.name = "ForjaFerreiroOakhaven"
	forja.position = Vector3(-18, 0, -4)
	add_child(forja)
	ConstrutorBase3D.criar_bloco(forja, "PisoForja", Vector3(8.5, 0.4, 7.5), Vector3(0, 0.2, 0), Vector3.ZERO, mat_pedra)
	ConstrutorBase3D.criar_bloco(forja, "FornalhaPedra", Vector3(2.6, 2.8, 2.4), Vector3(-2.2, 1.6, -1.8), Vector3.ZERO, mat_pedra)
	ConstrutorBase3D.criar_bloco(forja, "ChamineForja", Vector3(1.4, 3.2, 1.4), Vector3(-2.2, 4.5, -1.8), Vector3.ZERO, mat_pedra)
	ConstrutorBase3D.criar_telhado_duas_aguas(forja, "CoberturaForja", 9.0, 2.4, 8.0, Vector3(0, 4.6, 0), Vector3.ZERO, mat_madeira_escura)
	ConstrutorBase3D.criar_bloco(forja, "Bigorna", Vector3(1.1, 0.85, 0.55), Vector3(1.2, 0.82, 0.5), Vector3.ZERO, mat_ferro)
	for pos_col in [Vector3(-3.8, 2.0, 3.2), Vector3(3.8, 2.0, 3.2), Vector3(3.8, 2.0, -3.2)]:
		ConstrutorBase3D.criar_cilindro(forja, "PosteForja", 0.22, 0.25, 3.6, pos_col, Vector3.ZERO, mat_madeira_clara, 8)

	var alq := Node3D.new()
	alq.name = "CabanaAlquimistaOakhaven"
	alq.position = Vector3(18, 0, -4)
	add_child(alq)
	ConstrutorBase3D.criar_bloco(alq, "ParedeAlquimista", Vector3(7.5, 3.6, 7.0), Vector3(0, 1.8, 0), Vector3.ZERO, mat_madeira_clara)
	ConstrutorBase3D.criar_telhado_duas_aguas(alq, "TelhadoAlquimista", 8.6, 3.0, 8.0, Vector3(0, 5.1, 0), Vector3.ZERO, mat_palha_telhado)
	ConstrutorBase3D.criar_bloco(alq, "BalcaoPocoes", Vector3(3.2, 1.0, 1.0), Vector3(0, 0.5, 4.2), Vector3.ZERO, mat_madeira_escura)

	var casas_cfg := [
		{"pos": Vector3(-20, 0, 13), "rot": 22.0, "tam": Vector3(6.8, 3.3, 8.2)},
		{"pos": Vector3(19, 0, 12), "rot": -28.0, "tam": Vector3(7.2, 3.5, 7.6)},
		{"pos": Vector3(-13, 0, -24), "rot": 15.0, "tam": Vector3(6.2, 3.2, 7.0)},
	]
	for i in range(casas_cfg.size()):
		var c := casas_cfg[i]
		var casa := Node3D.new()
		casa.name = "CasaViking_%d" % (i + 1)
		casa.position = c["pos"]
		casa.rotation_degrees = Vector3(0, c["rot"], 0)
		add_child(casa)
		var t: Vector3 = c["tam"]
		ConstrutorBase3D.criar_bloco(casa, "Corpo", t, Vector3(0, t.y * 0.5, 0), Vector3.ZERO, mat_madeira_escura)
		ConstrutorBase3D.criar_telhado_duas_aguas(casa, "Telhado", t.x + 1.2, 2.6, t.z + 1.0, Vector3(0, t.y + 1.3, 0), Vector3.ZERO, mat_palha_telhado)

	var doca := Node3D.new()
	doca.name = "DocaEBarcoViking"
	doca.position = Vector3(0, 0, 28)
	add_child(doca)
	ConstrutorBase3D.criar_bloco(doca, "AguaPorto", Vector3(44.0, 0.2, 22.0), Vector3(0, -0.35, 10.0), Vector3.ZERO, mat_agua, false)
	ConstrutorBase3D.criar_bloco(doca, "PassarelaPier", Vector3(4.2, 0.45, 14.0), Vector3(0, 0.25, 4.0), Vector3.ZERO, mat_madeira_clara)
	for z_est in [-1.0, 3.0, 7.0, 10.5]:
		ConstrutorBase3D.criar_cilindro(doca, "EstacaEsq_%d" % int(z_est), 0.2, 0.22, 2.2, Vector3(-1.9, -0.3, z_est), Vector3.ZERO, mat_madeira_escura, 8)
		ConstrutorBase3D.criar_cilindro(doca, "EstacaDir_%d" % int(z_est), 0.2, 0.22, 2.2, Vector3(1.9, -0.3, z_est), Vector3.ZERO, mat_madeira_escura, 8)
	var barco := Node3D.new()
	barco.name = "BarcoDrakkar"
	barco.position = Vector3(6.8, 0.1, 8.5)
	barco.rotation_degrees = Vector3(0, 12, 0)
	doca.add_child(barco)
	ConstrutorBase3D.criar_bloco(barco, "CascoCentral", Vector3(3.4, 1.1, 11.5), Vector3(0, 0.2, 0), Vector3.ZERO, mat_madeira_escura)
	ConstrutorBase3D.criar_telhado_duas_aguas(barco, "Proa", 3.2, 1.8, 2.6, Vector3(0, 1.1, -6.2), Vector3(90, 0, 0), mat_madeira_clara)
	ConstrutorBase3D.criar_telhado_duas_aguas(barco, "Popa", 3.2, 1.8, 2.6, Vector3(0, 1.1, 6.2), Vector3(-90, 0, 0), mat_madeira_clara)
	ConstrutorBase3D.criar_cilindro(barco, "Mastro", 0.14, 0.18, 7.5, Vector3(0, 4.1, 0), Vector3.ZERO, mat_madeira_clara, 8)
	ConstrutorBase3D.criar_bloco(barco, "VelaViking", Vector3(4.6, 3.8, 0.12), Vector3(0, 5.2, 0.2), Vector3.ZERO, mat_vela, false)

	var palicada := Node3D.new()
	palicada.name = "PalicadaOakhaven"
	add_child(palicada)
	for x_seg in [-22.0, -14.0, 14.0, 22.0]:
		ConstrutorBase3D.criar_bloco(palicada, "MuroTroncosNorte_%d" % int(x_seg), Vector3(7.5, 3.4, 0.8), Vector3(x_seg, 1.7, -32.0), Vector3.ZERO, mat_madeira_escura)
	for z_seg in [-22.0, -10.0, 2.0, 14.0]:
		ConstrutorBase3D.criar_bloco(palicada, "MuroTroncosOeste_%d" % int(z_seg), Vector3(0.8, 3.4, 10.5), Vector3(-28.0, 1.7, z_seg), Vector3.ZERO, mat_madeira_escura)
		ConstrutorBase3D.criar_bloco(palicada, "MuroTroncosLeste_%d" % int(z_seg), Vector3(0.8, 3.4, 10.5), Vector3(28.0, 1.7, z_seg), Vector3.ZERO, mat_madeira_escura)
