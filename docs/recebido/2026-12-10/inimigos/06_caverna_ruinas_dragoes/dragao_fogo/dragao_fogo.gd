extends InimigoIABase
class_name InimigoDragaoFogo

# Inimigo: Dragao Elemental do Fogo
# Regiao exclusiva: caverna_ruinas_dragoes
# Usa magia: Sim

func _init() -> void:
	nome_inimigo = "Dragao Elemental do Fogo"
	regiao_origem = "caverna_ruinas_dragoes"
	papel = PapelCombate.CHEFE_ELITE
	usa_magia = true
	nivel = 35
	vida_maxima = 950.0
	dano_base = 52.0
	velocidade_movimento = 6.0
	distancia_ideal_min = 4.0
	distancia_ideal_max = 12.0

func _ready() -> void:
	super._ready()
	SistemaBencaoDivina.sortear_e_aplicar(self)

func _configurar_habilidades() -> void:
	habilidades_config = [
		{
			"id": "sopro_chamas",
			"nome": "Sopro de Chamas",
			"tipo": "cone_elemental",
			"nivel_minimo": 1,
			"alcance_min": 2.0,
			"alcance_max": 14.0,
			"cooldown": 5.5,
			"telegrafia_seg": 0.95,
			"prioridade": 4,
			"descricao": "Varredura de fogo em cone que deixa chamas no piso."
		},
		{
			"id": "golpe_cauda_dragao",
			"nome": "Golpe de Cauda",
			"tipo": "arco_traseiro",
			"nivel_minimo": 1,
			"alcance_min": 0.0,
			"alcance_max": 5.5,
			"cooldown": 4.0,
			"telegrafia_seg": 0.65,
			"prioridade": 3,
			"descricao": "Varre quem ataca pelos flancos ou costas."
		},
		{
			"id": "chuva_brasas",
			"nome": "Errupcao de Cinzas",
			"tipo": "zonas_chao",
			"nivel_minimo": 1,
			"alcance_min": 0.0,
			"alcance_max": 18.0,
			"cooldown": 11.0,
			"telegrafia_seg": 1.0,
			"prioridade": 5,
			"descricao": "Cria circulos de lava na arena da caverna."
		},
	]

func _ao_disparar_habilidade(hab: Dictionary) -> void:
	# Gancho para animacao, hitbox e efeitos visuais especificos desta habilidade
	var id: String = hab.get("id", "")
	match id:
		_:
			pass
