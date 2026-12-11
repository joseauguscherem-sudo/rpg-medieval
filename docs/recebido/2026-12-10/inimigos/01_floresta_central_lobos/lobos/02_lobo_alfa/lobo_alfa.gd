extends InimigoIABase
class_name InimigoLoboAlfa

# Inimigo: Lobo Alfa da Matilha
# Regiao exclusiva: floresta_central_lobos
# Usa magia: Nao

func _init() -> void:
	nome_inimigo = "Lobo Alfa da Matilha"
	regiao_origem = "floresta_central_lobos"
	papel = PapelCombate.CHEFE_ELITE
	usa_magia = false
	nivel = 8
	vida_maxima = 115.0
	dano_base = 15.0
	velocidade_movimento = 6.6
	distancia_ideal_min = 1.8
	distancia_ideal_max = 3.5

func _ready() -> void:
	super._ready()
	SistemaBencaoDivina.sortear_e_aplicar(self)

func _configurar_habilidades() -> void:
	habilidades_config = [
		{
			"id": "presada_dilacerante",
			"nome": "Presada Dilacerante",
			"tipo": "sangramento",
			"nivel_minimo": 1,
			"alcance_min": 0.0,
			"alcance_max": 2.8,
			"cooldown": 3.5,
			"telegrafia_seg": 0.5,
			"prioridade": 2,
			"descricao": "Mordida profunda que aplica sangramento continuo."
		},
		{
			"id": "uivo_comandante",
			"nome": "Uivo Comandante",
			"tipo": "buff_matilha",
			"nivel_minimo": 1,
			"alcance_min": 0.0,
			"alcance_max": 16.0,
			"cooldown": 10.0,
			"telegrafia_seg": 0.85,
			"prioridade": 4,
			"descricao": "Acelera os lobos proximos e ordena flanqueio coordenado."
		},
		{
			"id": "investida_predador",
			"nome": "Investida do Predador",
			"tipo": "avanco_pesado",
			"nivel_minimo": 1,
			"alcance_min": 4.0,
			"alcance_max": 10.0,
			"cooldown": 6.0,
			"telegrafia_seg": 0.65,
			"prioridade": 3,
			"descricao": "Avanco veloz que desequilibra o alvo no impacto."
		},
	]

func _ao_disparar_habilidade(hab: Dictionary) -> void:
	# Gancho para animacao, hitbox e efeitos visuais especificos desta habilidade
	var id: String = hab.get("id", "")
	match id:
		_:
			pass
