extends InimigoIABase
class_name InimigoEspiritoAgua

# Inimigo: Espirito das Aguas
# Regiao exclusiva: lago_e_pantano_leste
# Usa magia: Sim

func _init() -> void:
	nome_inimigo = "Espirito das Aguas"
	regiao_origem = "lago_e_pantano_leste"
	papel = PapelCombate.DISTANCIA_MAGICO
	usa_magia = true
	nivel = 7
	vida_maxima = 82.0
	dano_base = 14.0
	velocidade_movimento = 5.6
	distancia_ideal_min = 5.5
	distancia_ideal_max = 11.0

func _ready() -> void:
	super._ready()
	SistemaBencaoDivina.sortear_e_aplicar(self)

func _configurar_habilidades() -> void:
	habilidades_config = [
		{
			"id": "jato_pressao",
			"nome": "Jato de Pressao",
			"tipo": "projetil_magico",
			"nivel_minimo": 1,
			"alcance_min": 3.0,
			"alcance_max": 15.0,
			"cooldown": 2.6,
			"telegrafia_seg": 0.5,
			"prioridade": 2,
			"descricao": "Disparo rapido de agua pressurizada em linha reta."
		},
		{
			"id": "prisao_redemoinho",
			"nome": "Prisao de Agua",
			"tipo": "controle_area",
			"nivel_minimo": 1,
			"alcance_min": 3.0,
			"alcance_max": 13.0,
			"cooldown": 7.5,
			"telegrafia_seg": 0.85,
			"prioridade": 4,
			"descricao": "Cria vortice no chao que puxa e prende o alvo."
		},
		{
			"id": "forma_liquida",
			"nome": "Forma Liquida",
			"tipo": "defesa_deslize",
			"nivel_minimo": 1,
			"alcance_min": 0.0,
			"alcance_max": 4.0,
			"cooldown": 8.5,
			"telegrafia_seg": 0.3,
			"prioridade": 5,
			"descricao": "Vira agua fluida, desliza para longe e reduz dano recebido."
		},
	]

func _ao_disparar_habilidade(hab: Dictionary) -> void:
	# Gancho para animacao, hitbox e efeitos visuais especificos desta habilidade
	var id: String = hab.get("id", "")
	match id:
		_:
			pass
