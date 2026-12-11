extends InimigoIABase
class_name InimigoOgroArremessador

# Inimigo: Ogro Lancador de Rochas
# Regiao exclusiva: terras_dos_ogros
# Usa magia: Nao

func _init() -> void:
	nome_inimigo = "Ogro Lancador de Rochas"
	regiao_origem = "terras_dos_ogros"
	papel = PapelCombate.DISTANCIA_MAGICO
	usa_magia = false
	nivel = 22
	vida_maxima = 290.0
	dano_base = 31.0
	velocidade_movimento = 4.2
	distancia_ideal_min = 6.0
	distancia_ideal_max = 16.0

func _ready() -> void:
	super._ready()
	SistemaBencaoDivina.sortear_e_aplicar(self)

func _configurar_habilidades() -> void:
	habilidades_config = [
		{
			"id": "arremesso_pedregulho",
			"nome": "Arremesso de Pedregulho",
			"tipo": "projetil_pesado",
			"nivel_minimo": 1,
			"alcance_min": 4.5,
			"alcance_max": 18.0,
			"cooldown": 4.2,
			"telegrafia_seg": 0.85,
			"prioridade": 4,
			"descricao": "Arranca rocha do chao e arremessa com impacto de area."
		},
		{
			"id": "pisao_repulsao",
			"nome": "Pisao Sismico",
			"tipo": "area_redor",
			"nivel_minimo": 1,
			"alcance_min": 0.0,
			"alcance_max": 4.0,
			"cooldown": 6.5,
			"telegrafia_seg": 0.7,
			"prioridade": 3,
			"descricao": "Empurra quem tentar colar nele."
		},
	]

func _ao_disparar_habilidade(hab: Dictionary) -> void:
	# Gancho para animacao, hitbox e efeitos visuais especificos desta habilidade
	var id: String = hab.get("id", "")
	match id:
		_:
			pass
