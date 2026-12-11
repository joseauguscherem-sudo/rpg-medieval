extends InimigoIABase
class_name InimigoOgroEsmagador

# Inimigo: Ogro Esmagador de Cranios
# Regiao exclusiva: terras_dos_ogros
# Usa magia: Nao

func _init() -> void:
	nome_inimigo = "Ogro Esmagador de Cranios"
	regiao_origem = "terras_dos_ogros"
	papel = PapelCombate.TANQUE_PESADO
	usa_magia = false
	nivel = 22
	vida_maxima = 340.0
	dano_base = 34.0
	velocidade_movimento = 4.4
	distancia_ideal_min = 2.2
	distancia_ideal_max = 4.5

func _ready() -> void:
	super._ready()
	SistemaBencaoDivina.sortear_e_aplicar(self)

func _configurar_habilidades() -> void:
	habilidades_config = [
		{
			"id": "clava_sismica",
			"nome": "Clava Sismica",
			"tipo": "linha_terremoto",
			"nivel_minimo": 1,
			"alcance_min": 0.0,
			"alcance_max": 6.5,
			"cooldown": 4.8,
			"telegrafia_seg": 0.85,
			"prioridade": 3,
			"descricao": "Pancada no chao que levanta pedras em linha reta."
		},
		{
			"id": "investida_cega",
			"nome": "Investida Cega",
			"tipo": "avanco_bruto",
			"nivel_minimo": 1,
			"alcance_min": 5.0,
			"alcance_max": 14.0,
			"cooldown": 7.5,
			"telegrafia_seg": 0.9,
			"prioridade": 4,
			"descricao": "Corre em linha reta; se errar, fica tonto por 2 segundos."
		},
	]

func _ao_disparar_habilidade(hab: Dictionary) -> void:
	# Gancho para animacao, hitbox e efeitos visuais especificos desta habilidade
	var id: String = hab.get("id", "")
	match id:
		_:
			pass
