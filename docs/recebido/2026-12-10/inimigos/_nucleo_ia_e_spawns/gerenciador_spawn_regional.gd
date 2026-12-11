extends Node
class_name GerenciadorSpawnRegional

# Garante que cada inimigo nasca APENAS na sua regiao/bioma correto.
# Exemplo: lobos e lobisomem so nascem na Floresta Central; dragoes so na Caverna/Ruinas dos Dragoes.

const TABELA_SPAWN_POR_REGIAO: Dictionary = {
	"floresta_central_lobos": [
		"res://inimigos/01_floresta_central_lobos/lobos/01_lobo_comum/lobo_comum.gd",
		"res://inimigos/01_floresta_central_lobos/lobos/02_lobo_alfa/lobo_alfa.gd",
		"res://inimigos/01_floresta_central_lobos/lobos/03_lobisomem/lobisomem.gd",
	],
	"lago_e_pantano_leste": [
		"res://inimigos/02_lago_e_pantano_leste/sapo_gigante/sapo_gigante.gd",
		"res://inimigos/02_lago_e_pantano_leste/espirito_de_agua/espirito_de_agua.gd",
		"res://inimigos/02_lago_e_pantano_leste/arvore_ancia/arvore_ancia.gd",
	],
	"acampamento_bandidos": [
		"res://inimigos/03_acampamento_bandidos/bandidos/01_bandido_espadachim/bandido_espadachim.gd",
		"res://inimigos/03_acampamento_bandidos/bandidos/02_bandido_arqueiro/bandido_arqueiro.gd",
		"res://inimigos/03_acampamento_bandidos/bandidos/03_lider_bandido/lider_bandido.gd",
	],
	"elfos_negros_nordeste": [
		"res://inimigos/04_elfos_negros_nordeste/elfo_negro_assassino/elfo_negro_assassino.gd",
		"res://inimigos/04_elfos_negros_nordeste/elfo_negro_arcanista/elfo_negro_arcanista.gd",
	],
	"terras_dos_ogros": [
		"res://inimigos/05_terras_dos_ogros/ogro_esmagador/ogro_esmagador.gd",
		"res://inimigos/05_terras_dos_ogros/ogro_arremessador/ogro_arremessador.gd",
	],
	"caverna_ruinas_dragoes": [
		"res://inimigos/06_caverna_ruinas_dragoes/dragao_fogo/dragao_fogo.gd",
		"res://inimigos/06_caverna_ruinas_dragoes/dragao_gelo/dragao_gelo.gd",
		"res://inimigos/06_caverna_ruinas_dragoes/dragao_raio/dragao_raio.gd",
		"res://inimigos/06_caverna_ruinas_dragoes/dragao_veneno/dragao_veneno.gd",
	],
	# Regioes 100% seguras (sem monstros): cidades, anoes amigaveis e terrenos compraveis
	"cidades": [],
	"assentamento_anoes": [],
	"terrenos_compraveis": [],
}

static func inimigo_permitido_na_regiao(regiao_id: String, script_path: String) -> bool:
	var lista: Array = TABELA_SPAWN_POR_REGIAO.get(regiao_id, [])
	return script_path in lista
