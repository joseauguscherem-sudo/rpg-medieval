extends InimigoIABase
class_name InimigoLoboComum

# Inimigo: Lobo da Floresta
# Regiao exclusiva: floresta_central_lobos
# Usa magia: Nao

func _init() -> void:
	nome_inimigo = "Lobo da Floresta"
	regiao_origem = "floresta_central_lobos"
	papel = PapelCombate.CORPO_AGIL
	usa_magia = false
	nivel = 3
	vida_maxima = 42.0
	dano_base = 7.0
	velocidade_movimento = 6.2
	distancia_ideal_min = 1.5
	distancia_ideal_max = 2.8

func _ready() -> void:
	super._ready()
	SistemaBencaoDivina.sortear_e_aplicar(self)

func _configurar_habilidades() -> void:
	habilidades_config = [
		{
			"id": "mordida_agil",
			"nome": "Mordida Agil",
			"tipo": "corpo_a_corpo",
			"nivel_minimo": 1,
			"alcance_min": 0.0,
			"alcance_max": 2.4,
			"cooldown": 2.0,
			"telegrafia_seg": 0.4,
			"prioridade": 1,
			"descricao": "Ataque rapido seguido de passo lateral para nao ficar parado."
		},
		{
			"id": "bote_rasteiro",
			"nome": "Bote Rasteiro",
			"tipo": "avanco",
			"nivel_minimo": 2,
			"alcance_min": 3.2,
			"alcance_max": 7.5,
			"cooldown": 4.8,
			"telegrafia_seg": 0.55,
			"prioridade": 3,
			"descricao": "Salto baixo para fechar distancia rapidamente."
		},
		{
			"id": "arranhao_duplo",
			"nome": "Arranhao Duplo",
			"tipo": "combo",
			"nivel_minimo": 4,
			"alcance_min": 0.0,
			"alcance_max": 2.5,
			"cooldown": 4.2,
			"telegrafia_seg": 0.45,
			"prioridade": 2,
			"descricao": "Dois golpes rapidos de pata antes de recuar."
		},
	]

func _ao_disparar_habilidade(hab: Dictionary) -> void:
	# Gancho para animacao, hitbox e efeitos visuais especificos desta habilidade
	var id: String = hab.get("id", "")
	match id:
		_:
			pass
