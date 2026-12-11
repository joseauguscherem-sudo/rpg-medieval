extends InimigoIABase
class_name InimigoArvoreAncia

# Inimigo: Arvore Ancia Corrompida
# Regiao exclusiva: lago_e_pantano_leste
# Usa magia: Sim

func _init() -> void:
	nome_inimigo = "Arvore Ancia Corrompida"
	regiao_origem = "lago_e_pantano_leste"
	papel = PapelCombate.TANQUE_PESADO
	usa_magia = true
	nivel = 10
	vida_maxima = 210.0
	dano_base = 19.0
	velocidade_movimento = 3.0
	distancia_ideal_min = 2.0
	distancia_ideal_max = 4.5

func _ready() -> void:
	super._ready()
	SistemaBencaoDivina.sortear_e_aplicar(self)

func _configurar_habilidades() -> void:
	habilidades_config = [
		{
			"id": "esmagamento_galho",
			"nome": "Esmagamento de Galho",
			"tipo": "cone_pesado",
			"nivel_minimo": 1,
			"alcance_min": 0.0,
			"alcance_max": 4.2,
			"cooldown": 3.4,
			"telegrafia_seg": 0.8,
			"prioridade": 2,
			"descricao": "Golpe frontal pesado em cone (vulneravel nas costas)."
		},
		{
			"id": "raizes_aprisionadoras",
			"nome": "Raizes Aprisionadoras",
			"tipo": "enraizar_distancia",
			"nivel_minimo": 1,
			"alcance_min": 3.5,
			"alcance_max": 14.0,
			"cooldown": 6.8,
			"telegrafia_seg": 0.75,
			"prioridade": 4,
			"descricao": "Faz brotar raizes sob os pes do jogador."
		},
		{
			"id": "chuva_esporos",
			"nome": "Nuvem de Esporos",
			"tipo": "area_redor",
			"nivel_minimo": 1,
			"alcance_min": 0.0,
			"alcance_max": 5.0,
			"cooldown": 8.0,
			"telegrafia_seg": 0.7,
			"prioridade": 3,
			"descricao": "Libera esporos toxicos ao redor quando cercada."
		},
	]

func _ao_disparar_habilidade(hab: Dictionary) -> void:
	# Gancho para animacao, hitbox e efeitos visuais especificos desta habilidade
	var id: String = hab.get("id", "")
	match id:
		_:
			pass
