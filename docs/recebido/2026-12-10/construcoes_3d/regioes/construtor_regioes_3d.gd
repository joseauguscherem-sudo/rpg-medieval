extends Node3D
class_name ConstrutorRegioes3D

static func construir_acampamento_bandidos(pai: Node3D) -> void:
	var mat_madeira := ConstrutorBase3D.obter_material("bandido_madeira", Color(0.32, 0.22, 0.14), 0.90)
	var mat_lona := ConstrutorBase3D.obter_material("bandido_lona", Color(0.56, 0.22, 0.18), 0.88)
	var mat_lona_bege := ConstrutorBase3D.obter_material("bandido_lona_bege", Color(0.62, 0.54, 0.38), 0.88)
	ConstrutorBase3D.criar_fogueira(pai, "FogueiraBandidos", Vector3(0, 0, 0))
	var tendas := [
		{"pos": Vector3(-11, 0, -8), "rot": 35.0, "mat": mat_lona},
		{"pos": Vector3(11, 0, -7), "rot": -40.0, "mat": mat_lona_bege},
		{"pos": Vector3(-12, 0, 9), "rot": 130.0, "mat": mat_lona_bege},
		{"pos": Vector3(12, 0, 8), "rot": -135.0, "mat": mat_lona},
	]
	for i in range(tendas.size()):
		var t: Dictionary = tendas[i]
		ConstrutorBase3D.criar_telhado_duas_aguas(pai, "TendaBandido_%d" % i, 4.8, 3.0, 5.6, t["pos"] + Vector3(0, 1.5, 0), Vector3(0, t["rot"], 0), t["mat"])
	ConstrutorBase3D.criar_bloco(pai, "PlataformaTorreBandidos", Vector3(4.2, 0.4, 4.2), Vector3(0, 4.5, -15), Vector3.ZERO, mat_madeira)
	for x_p in [-1.8, 1.8]:
		for z_p in [-16.8, -13.2]:
			ConstrutorBase3D.criar_cilindro(pai, "PosteTorre_%d_%d" % [int(x_p), int(z_p)], 0.2, 0.24, 6.2, Vector3(x_p, 3.1, z_p), Vector3.ZERO, mat_madeira, 8)
	ConstrutorBase3D.criar_bloco(pai, "PalicadaQuebradaEsq", Vector3(9.0, 2.8, 0.7), Vector3(-11, 1.4, 15), Vector3(0, 12, 0), mat_madeira)
	ConstrutorBase3D.criar_bloco(pai, "CarrocaBarricada", Vector3(4.2, 1.6, 2.2), Vector3(7.5, 0.8, 14.5), Vector3(0, -18, 0), mat_madeira)

static func construir_terras_dos_ogros(pai: Node3D) -> void:
	var mat_tronco_bruto := ConstrutorBase3D.obter_material("ogro_tronco", Color(0.28, 0.20, 0.13), 0.94)
	var mat_rocha := ConstrutorBase3D.obter_material("ogro_rocha", Color(0.40, 0.35, 0.30), 0.94)
	var mat_osso := ConstrutorBase3D.obter_material("ogro_osso", Color(0.82, 0.78, 0.68), 0.75)
	for idx in range(2):
		var x_c := -14.0 if idx == 0 else 14.0
		ConstrutorBase3D.criar_bloco(pai, "CabanaOgro_%d" % idx, Vector3(9.5, 5.2, 9.5), Vector3(x_c, 2.6, -10.0), Vector3.ZERO, mat_tronco_bruto)
		ConstrutorBase3D.criar_telhado_duas_aguas(pai, "TelhadoOgro_%d" % idx, 10.8, 3.6, 10.8, Vector3(x_c, 7.0, -10.0), Vector3.ZERO, mat_rocha)
	for t_i in range(4):
		var a := deg_to_rad(t_i * 90.0 + 45.0)
		var pos_t := Vector3(cos(a) * 12.0, 0, sin(a) * 12.0)
		ConstrutorBase3D.criar_cilindro(pai, "TotemRocha_%d" % t_i, 0.8, 1.2, 5.5, pos_t + Vector3(0, 2.75, 0), Vector3.ZERO, mat_rocha, 8)
		ConstrutorBase3D.criar_bloco(pai, "TravessaOsso_%d" % t_i, Vector3(3.4, 0.45, 0.45), pos_t + Vector3(0, 4.4, 0), Vector3(0, t_i * 45.0, 12), mat_osso)

static func construir_montanhas_e_anoes(pai: Node3D) -> void:
	var mat_montanha := ConstrutorBase3D.obter_material("montanha_granito", Color(0.45, 0.44, 0.43), 0.93)
	var mat_ouro_anao := ConstrutorBase3D.obter_material("anao_bronze_ouro", Color(0.78, 0.58, 0.22), 0.4, 0.75)
	var mat_forja_lava := ConstrutorBase3D.obter_material("anao_brasa", Color(1.0, 0.35, 0.08), 0.2, 0.0, Color(1.0, 0.32, 0.05), 2.5)
	ConstrutorBase3D.criar_bloco(pai, "PatamarMontanha1", Vector3(44.0, 4.0, 36.0), Vector3(0, 2.0, -10), Vector3.ZERO, mat_montanha)
	ConstrutorBase3D.criar_bloco(pai, "RampaSubida1", Vector3(8.0, 1.2, 16.0), Vector3(0, 2.0, 14), Vector3(-14.5, 0, 0), mat_montanha)
	ConstrutorBase3D.criar_bloco(pai, "PatamarMontanha2", Vector3(32.0, 5.0, 24.0), Vector3(0, 6.5, -16), Vector3.ZERO, mat_montanha)
	ConstrutorBase3D.criar_bloco(pai, "RampaSubida2", Vector3(7.0, 1.2, 14.0), Vector3(-12, 6.5, -2), Vector3(-19.0, 0, 0), mat_montanha)
	ConstrutorBase3D.criar_bloco(pai, "PilarPortaoAnaoEsq", Vector3(2.8, 7.5, 3.2), Vector3(-5.0, 7.75, -4.0), Vector3.ZERO, mat_ouro_anao)
	ConstrutorBase3D.criar_bloco(pai, "PilarPortaoAnaoDir", Vector3(2.8, 7.5, 3.2), Vector3(5.0, 7.75, -4.0), Vector3.ZERO, mat_ouro_anao)
	ConstrutorBase3D.criar_bloco(pai, "VigaPortaoAnao", Vector3(13.5, 2.2, 3.6), Vector3(0, 12.2, -4.0), Vector3.ZERO, mat_ouro_anao)
	ConstrutorBase3D.criar_bloco(pai, "ForjaMonumentalAna", Vector3(5.0, 3.2, 4.0), Vector3(10.0, 5.6, -8.0), Vector3.ZERO, mat_forja_lava)

static func construir_caverna_e_ruinas_dragoes(pai: Node3D) -> void:
	var mat_basalto := ConstrutorBase3D.obter_material("dragao_basalto", Color(0.20, 0.19, 0.21), 0.92)
	var mat_ruina := ConstrutorBase3D.obter_material("dragao_ruina", Color(0.46, 0.43, 0.38), 0.88)
	var cores_elem := [
		{"nome": "NichoFogo", "pos": Vector3(-22, 0, -18), "cor": Color(1.0, 0.32, 0.10)},
		{"nome": "NichoGelo", "pos": Vector3(22, 0, -18), "cor": Color(0.35, 0.82, 1.0)},
		{"nome": "NichoRaio", "pos": Vector3(-22, 0, 16), "cor": Color(0.75, 0.45, 1.0)},
		{"nome": "NichoVeneno", "pos": Vector3(22, 0, 16), "cor": Color(0.28, 0.88, 0.24)},
	]
	ConstrutorBase3D.criar_bloco(pai, "ParedeCavernaOeste", Vector3(4.0, 22.0, 64.0), Vector3(-34, 11.0, 0), Vector3.ZERO, mat_basalto)
	ConstrutorBase3D.criar_bloco(pai, "ParedeCavernaLeste", Vector3(4.0, 22.0, 64.0), Vector3(34, 11.0, 0), Vector3.ZERO, mat_basalto)
	for z_arco in [-22.0, 0.0, 22.0]:
		ConstrutorBase3D.criar_bloco(pai, "ArcoAbobada_%d" % int(z_arco), Vector3(72.0, 3.5, 4.5), Vector3(0, 22.5, z_arco), Vector3.ZERO, mat_basalto)
	for r_i in range(6):
		var ang := (TAU / 6.0) * r_i
		var pos_r := Vector3(cos(ang) * 11.0, 0, sin(ang) * 11.0)
		var alt := 3.5 + float(r_i % 3) * 1.8
		ConstrutorBase3D.criar_cilindro(pai, "ColunaRuina_%d" % r_i, 0.9, 1.1, alt, pos_r + Vector3(0, alt * 0.5, 0), Vector3(r_i * 3.0, 0, -r_i * 2.0), mat_ruina, 10)
	for n in cores_elem:
		var mat_e := ConstrutorBase3D.obter_material(n["nome"], n["cor"], 0.25, 0.0, n["cor"], 1.8)
		ConstrutorBase3D.criar_cilindro(pai, n["nome"] + "_Plataforma", 5.5, 6.2, 0.8, n["pos"] + Vector3(0, 0.4, 0), Vector3.ZERO, mat_e, 14)

static func construir_terrenos_compraveis_seguros(pai: Node3D) -> void:
	var mat_cerca := ConstrutorBase3D.obter_material("lote_cerca", Color(0.52, 0.38, 0.22), 0.85)
	var mat_placa := ConstrutorBase3D.obter_material("lote_placa_ouro", Color(0.85, 0.68, 0.25), 0.45, 0.6)
	var tam_lote := 46.0
	var metade := tam_lote * 0.5
	for x_m in [-metade, metade]:
		for z_m in [-metade, metade]:
			ConstrutorBase3D.criar_cilindro(pai, "MarcoCanto_%d_%d" % [int(x_m), int(z_m)], 0.35, 0.4, 2.4, Vector3(x_m, 1.2, z_m), Vector3.ZERO, mat_cerca, 8)
	ConstrutorBase3D.criar_bloco(pai, "PlacaEscrituraFutura", Vector3(2.8, 1.6, 0.35), Vector3(0, 1.8, metade), Vector3.ZERO, mat_placa)
	ConstrutorBase3D.criar_cilindro(pai, "PostePlaca", 0.18, 0.2, 2.2, Vector3(0, 1.1, metade), Vector3.ZERO, mat_cerca, 8)
