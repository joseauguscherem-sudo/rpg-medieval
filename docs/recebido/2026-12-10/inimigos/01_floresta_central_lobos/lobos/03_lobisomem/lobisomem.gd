extends InimigoIABase
class_name InimigoLobisomem

# Inimigo: Lobisomem da Toca Profunda
# Regiao exclusiva: floresta_central_lobos
# Usa magia: Nao

func _init() -> void:
	nome_inimigo = "Lobisomem da Toca Profunda"
	regiao_origem = "floresta_central_lobos"
	papel = PapelCombate.CHEFE_ELITE
	usa_magia = false
	nivel = 14
	vida_maxima = 240.0
	dano_base = 24.0
	velocidade_movimento = 7.2
	distancia_ideal_min = 2.0
	distancia_ideal_max = 4.0

func _ready() -> void:
	super._ready()
	SistemaBencaoDivina.sortear_e_aplicar(self)

func _configurar_habilidades() -> void:
	habilidades_config = [
		{
			"id": "frenesi_garras_bipede",
			"nome": "Frenesi de Garras",
			"tipo": "combo_brutal",
			"nivel_minimo": 1,
			"alcance_min": 0.0,
			"alcance_max": 3.2,
			"cooldown": 3.8,
			"telegrafia_seg": 0.55,
			"prioridade": 3,
			"descricao": "Sequencia de tres golpes cruzados de garra em avanco."
		},
		{
			"id": "salto_lunar_esmagador",
			"nome": "Salto Lunar",
			"tipo": "salto_area",
			"nivel_minimo": 1,
			"alcance_min": 4.5,
			"alcance_max": 13.0,
			"cooldown": 6.5,
			"telegrafia_seg": 0.75,
			"prioridade": 4,
			"descricao": "Salto alto que cai com impacto de area e onda de choque."
		},
		{
			"id": "rugido_terror_noturno",
			"nome": "Rugido Aterrorizante",
			"tipo": "controle_area",
			"nivel_minimo": 1,
			"alcance_min": 0.0,
			"alcance_max": 6.5,
			"cooldown": 11.0,
			"telegrafia_seg": 0.8,
			"prioridade": 5,
			"descricao": "Empurra jogadores colados e entra em furia por 5 segundos."
		},
	]

func _ao_disparar_habilidade(hab: Dictionary) -> void:
	# Gancho para animacao, hitbox e efeitos visuais especificos desta habilidade
	var id: String = hab.get("id", "")
	match id:
		_:
			pass
