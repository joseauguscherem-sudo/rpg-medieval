extends Node3D
class_name MundoConstrucoes3DReal

@export var auto_construir_no_ready: bool = true

const POSICOES_MUNDO: Dictionary = {
	"oakhaven": Vector3(0, 0, 120),
	"floresta_sul": Vector3(0, 0, 65),
	"floresta_central_lobos": Vector3(0, 0, 0),
	"ironford": Vector3(-135, 0, -25),
	"mistwatch": Vector3(145, 0, -15),
	"lago_e_pantano": Vector3(95, 0, -55),
	"acampamento_bandidos": Vector3(-95, 0, -85),
	"mata_norte": Vector3(-15, 0, -110),
	"terras_ogros": Vector3(65, 0, -165),
	"floresta_elfos_negros": Vector3(140, 0, -165),
	"montanhas_anoes": Vector3(-125, 0, -175),
	"caverna_dragoes": Vector3(0, 0, -235),
	"terreno_compravel_01": Vector3(75, 0, 95),
	"terreno_compravel_02": Vector3(165, 0, -90),
	"terreno_compravel_03": Vector3(-165, 0, -95),
}

func _ready() -> void:
	if auto_construir_no_ready and get_child_count() == 0:
		construir_mundo_completo()

func construir_mundo_completo() -> void:
	var oakhaven := CidadeOakhavenViking3D.new()
	oakhaven.name = "Cidade_Oakhaven_Viking"
	oakhaven.position = POSICOES_MUNDO["oakhaven"]
	add_child(oakhaven)

	var ironford := CidadeIronfordCastelo3D.new()
	ironford.name = "Cidade_Ironford_Castelo"
	ironford.position = POSICOES_MUNDO["ironford"]
	add_child(ironford)

	var mistwatch := CidadeMistwatchAguas3D.new()
	mistwatch.name = "Cidade_Mistwatch_Aguas"
	mistwatch.position = POSICOES_MUNDO["mistwatch"]
	add_child(mistwatch)

	var f_sul := _criar_grupo("Floresta_Sul_BosqueClaro", POSICOES_MUNDO["floresta_sul"])
	ConstrutorFlorestas3D.construir_bosque_sul_carvalhos(f_sul)

	var f_lobos := _criar_grupo("Floresta_Central_Lobos_Toca", POSICOES_MUNDO["floresta_central_lobos"])
	ConstrutorFlorestas3D.construir_floresta_central_lobos_e_toca(f_lobos)

	var f_norte := _criar_grupo("Floresta_Norte_Pinheiros", POSICOES_MUNDO["mata_norte"])
	ConstrutorFlorestas3D.construir_mata_norte_pinheiros_altos(f_norte)

	var f_leste := _criar_grupo("Floresta_Leste_Lago_Pantano", POSICOES_MUNDO["lago_e_pantano"])
	ConstrutorFlorestas3D.construir_lago_e_pantano_leste(f_leste)

	var f_drow := _criar_grupo("Floresta_Nordeste_ElfosNegros", POSICOES_MUNDO["floresta_elfos_negros"])
	ConstrutorFlorestas3D.construir_floresta_elfos_negros_underdark(f_drow)

	var r_band := _criar_grupo("Regiao_Acampamento_Bandidos", POSICOES_MUNDO["acampamento_bandidos"])
	ConstrutorRegioes3D.construir_acampamento_bandidos(r_band)

	var r_ogros := _criar_grupo("Regiao_Terras_Dos_Ogros", POSICOES_MUNDO["terras_ogros"])
	ConstrutorRegioes3D.construir_terras_dos_ogros(r_ogros)

	var r_anoes := _criar_grupo("Regiao_Montanhas_E_Anoes", POSICOES_MUNDO["montanhas_anoes"])
	ConstrutorRegioes3D.construir_montanhas_e_anoes(r_anoes)

	var r_drag := _criar_grupo("Regiao_Caverna_Ruinas_Dragoes", POSICOES_MUNDO["caverna_dragoes"])
	ConstrutorRegioes3D.construir_caverna_e_ruinas_dragoes(r_drag)

	for idx in range(1, 4):
		var chave := "terreno_compravel_0%d" % idx
		var lote := _criar_grupo("Terreno_Compravel_0%d" % idx, POSICOES_MUNDO[chave])
		ConstrutorRegioes3D.construir_terrenos_compraveis_seguros(lote)

func _criar_grupo(nome: String, pos: Vector3) -> Node3D:
	var n := Node3D.new()
	n.name = nome
	n.position = pos
	add_child(n)
	return n
