extends Node3D
class_name ConstrutorFlorestas3D

static func construir_bosque_sul_carvalhos(pai: Node3D) -> void:
	var mat_tronco := ConstrutorBase3D.obter_material("carvalho_tronco", Color(0.36, 0.25, 0.15), 0.90)
	var mat_copa := ConstrutorBase3D.obter_material("carvalho_copa_clara", Color(0.24, 0.52, 0.20), 0.85)
	var posicoes := [Vector3(-14, 0, -8), Vector3(12, 0, -10), Vector3(-18, 0, 12), Vector3(16, 0, 14), Vector3(0, 0, -20), Vector3(-8, 0, 22), Vector3(22, 0, -2)]
	for i in range(posicoes.size()):
		var p: Vector3 = posicoes[i]
		ConstrutorBase3D.criar_cilindro(pai, "CarvalhoTronco_%d" % i, 0.45, 0.65, 5.2, p + Vector3(0, 2.6, 0), Vector3.ZERO, mat_tronco, 8, true, 2)
		ConstrutorBase3D.criar_esfera_organica(pai, "CarvalhoCopa_%d" % i, 3.2, Vector3(1.2, 0.9, 1.2), p + Vector3(0, 6.4, 0), mat_copa, false)

static func construir_floresta_central_lobos_e_toca(pai: Node3D) -> void:
	var mat_tronco := ConstrutorBase3D.obter_material("lobos_tronco_escuro", Color(0.24, 0.19, 0.16), 0.92)
	var mat_copa := ConstrutorBase3D.obter_material("lobos_copa_musgo", Color(0.16, 0.34, 0.17), 0.88)
	var mat_rocha := ConstrutorBase3D.obter_material("toca_rocha", Color(0.30, 0.29, 0.28), 0.94)
	var arvores := [Vector3(-18, 0, -14), Vector3(18, 0, -12), Vector3(-20, 0, 10), Vector3(19, 0, 14), Vector3(-10, 0, 20), Vector3(11, 0, 21)]
	for i in range(arvores.size()):
		var p: Vector3 = arvores[i]
		var incl := 8.0 if i % 2 == 0 else -8.0
		ConstrutorBase3D.criar_cilindro(pai, "TroncoRetorcido_%d" % i, 0.4, 0.72, 6.0, p + Vector3(0, 2.9, 0), Vector3(incl, i * 35.0, -incl), mat_tronco, 8, true, 2)
		ConstrutorBase3D.criar_esfera_organica(pai, "CopaLobos_%d" % i, 3.4, Vector3(1.3, 0.85, 1.1), p + Vector3(0, 6.6, 0), mat_copa, false)
	var toca := Node3D.new()
	toca.name = "CavernaTocaDosLobos"
	toca.position = Vector3(0, 0, -22)
	pai.add_child(toca)
	ConstrutorBase3D.criar_bloco(toca, "ParedeTocaEsq", Vector3(4.5, 6.5, 12.0), Vector3(-5.2, 3.25, 0), Vector3(0, 0, -8), mat_rocha)
	ConstrutorBase3D.criar_bloco(toca, "ParedeTocaDir", Vector3(4.5, 6.5, 12.0), Vector3(5.2, 3.25, 0), Vector3(0, 0, 8), mat_rocha)
	ConstrutorBase3D.criar_bloco(toca, "TetoToca", Vector3(14.5, 3.2, 13.0), Vector3(0, 7.2, 0), Vector3.ZERO, mat_rocha)
	ConstrutorBase3D.criar_bloco(toca, "FundoToca", Vector3(11.0, 6.5, 2.5), Vector3(0, 3.25, -5.5), Vector3.ZERO, mat_rocha)

static func construir_mata_norte_pinheiros_altos(pai: Node3D) -> void:
	var mat_tronco := ConstrutorBase3D.obter_material("pinheiro_tronco", Color(0.28, 0.18, 0.12), 0.90)
	var mat_agulhas := ConstrutorBase3D.obter_material("pinheiro_copa", Color(0.11, 0.28, 0.16), 0.86)
	var pts := [Vector3(-16, 0, -16), Vector3(14, 0, -18), Vector3(-22, 0, 4), Vector3(20, 0, 6), Vector3(-10, 0, 18), Vector3(12, 0, 20), Vector3(0, 0, -8)]
	for i in range(pts.size()):
		var p: Vector3 = pts[i]
		ConstrutorBase3D.criar_cilindro(pai, "PinheiroTronco_%d" % i, 0.35, 0.55, 8.5, p + Vector3(0, 4.25, 0), Vector3.ZERO, mat_tronco, 8, true, 2)
		ConstrutorBase3D.criar_cilindro(pai, "PinheiroCone1_%d" % i, 0.2, 3.2, 4.8, p + Vector3(0, 7.2, 0), Vector3.ZERO, mat_agulhas, 10, false)
		ConstrutorBase3D.criar_cilindro(pai, "PinheiroCone2_%d" % i, 0.1, 2.4, 4.2, p + Vector3(0, 10.2, 0), Vector3.ZERO, mat_agulhas, 10, false)

static func construir_lago_e_pantano_leste(pai: Node3D) -> void:
	var mat_lago := ConstrutorBase3D.obter_material("lago_cristalino", Color(0.14, 0.55, 0.72, 0.86), 0.12, 0.1)
	var mat_pantano := ConstrutorBase3D.obter_material("pantano_turvo", Color(0.18, 0.25, 0.14, 0.92), 0.35)
	var mat_passarela := ConstrutorBase3D.obter_material("passarela_pantano", Color(0.34, 0.24, 0.15), 0.88)
	var mat_rocha := ConstrutorBase3D.obter_material("margem_rocha", Color(0.38, 0.37, 0.35), 0.90)
	ConstrutorBase3D.criar_bloco(pai, "LagoCristalino", Vector3(28.0, 0.2, 34.0), Vector3(-18, -0.25, 0), Vector3.ZERO, mat_lago, false)
	for z_div in [-12.0, -4.0, 4.0, 12.0]:
		ConstrutorBase3D.criar_esfera_organica(pai, "RochaDivisoria_%d" % int(z_div), 2.2, Vector3(1.3, 0.8, 1.4), Vector3(0, 0.6, z_div), mat_rocha, true, 1)
	ConstrutorBase3D.criar_bloco(pai, "AguaPantanoSombrio", Vector3(30.0, 0.2, 34.0), Vector3(20, -0.22, 0), Vector3.ZERO, mat_pantano, false)
	ConstrutorBase3D.criar_bloco(pai, "PassarelaPantano1", Vector3(22.0, 0.35, 2.4), Vector3(18, 0.22, -5), Vector3.ZERO, mat_passarela)
	ConstrutorBase3D.criar_bloco(pai, "PassarelaPantano2", Vector3(2.4, 0.35, 16.0), Vector3(22, 0.22, 4), Vector3.ZERO, mat_passarela)

static func construir_floresta_elfos_negros_underdark(pai: Node3D) -> void:
	var mat_obsidiana := ConstrutorBase3D.obter_material("drow_obsidiana", Color(0.14, 0.12, 0.20), 0.65, 0.2)
	var mat_caule := ConstrutorBase3D.obter_material("cogumelo_caule", Color(0.58, 0.54, 0.66), 0.80)
	var mat_chapeu := ConstrutorBase3D.obter_material("cogumelo_biolum", Color(0.45, 0.18, 0.78), 0.35, 0.0, Color(0.48, 0.20, 0.88), 1.6)
	var cogs := [Vector3(-16, 0, -12), Vector3(16, 0, -10), Vector3(-14, 0, 14), Vector3(15, 0, 12)]
	for i in range(cogs.size()):
		var p: Vector3 = cogs[i]
		ConstrutorBase3D.criar_cilindro(pai, "CogumeloCaule_%d" % i, 0.7, 1.1, 6.8, p + Vector3(0, 3.4, 0), Vector3.ZERO, mat_caule, 10)
		ConstrutorBase3D.criar_cilindro(pai, "CogumeloChapeu_%d" % i, 1.2, 4.4, 2.2, p + Vector3(0, 7.4, 0), Vector3.ZERO, mat_chapeu, 14, false)
	ConstrutorBase3D.criar_bloco(pai, "PlataformaTemploDrow", Vector3(14.0, 1.2, 14.0), Vector3(0, 0.6, -16), Vector3.ZERO, mat_obsidiana)
	for x_p in [-5.0, 5.0]:
		for z_p in [-21.0, -11.0]:
			ConstrutorBase3D.criar_bloco(pai, "PilarDrow_%d_%d" % [int(x_p), int(z_p)], Vector3(1.2, 7.5, 1.2), Vector3(x_p, 4.8, z_p), Vector3.ZERO, mat_obsidiana)
	ConstrutorBase3D.criar_bloco(pai, "TetoTemploDrow", Vector3(13.5, 1.4, 13.5), Vector3(0, 9.0, -16), Vector3.ZERO, mat_obsidiana)
