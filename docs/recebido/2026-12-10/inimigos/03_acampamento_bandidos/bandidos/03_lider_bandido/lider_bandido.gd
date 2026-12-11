extends InimigoIABase
class_name InimigoLiderBandido

# Inimigo: Capitao dos Bandidos
# Regiao exclusiva: acampamento_bandidos
# Usa magia: Nao

func _init() -> void:
	nome_inimigo = "Capitao dos Bandidos"
	regiao_origem = "acampamento_bandidos"
	papel = PapelCombate.CHEFE_ELITE
	usa_magia = false
	nivel = 12
	vida_maxima = 185.0
	dano_base = 21.0
	velocidade_movimento = 6.0
	distancia_ideal_min = 2.0
	distancia_ideal_max = 4.0

func _ready() -> void:
	super._ready()
	SistemaBencaoDivina.sortear_e_aplicar(self)

func _configurar_habilidades() -> void:
	habilidades_config = [
		{
			"id": "bomba_fumaca",
			"nome": "Bomba de Fumaca",
			"tipo": "evasao_area",
			"nivel_minimo": 1,
			"alcance_min": 0.0,
			"alcance_max": 5.0,
			"cooldown": 8.5,
			"telegrafia_seg": 0.45,
			"prioridade": 5,
			"descricao": "Joga fumaca, recua e flanqueia pelas costas."
		},
		{
			"id": "armadilha_chao",
			"nome": "Armadilha de Urso",
			"tipo": "armadilha",
			"nivel_minimo": 1,
			"alcance_min": 1.5,
			"alcance_max": 7.0,
			"cooldown": 9.0,
			"telegrafia_seg": 0.6,
			"prioridade": 4,
			"descricao": "Planta armadilha oculta que prende quem pisar."
		},
		{
			"id": "combo_capitania",
			"nome": "Execucao do Capitao",
			"tipo": "combo",
			"nivel_minimo": 1,
			"alcance_min": 0.0,
			"alcance_max": 3.0,
			"cooldown": 4.2,
			"telegrafia_seg": 0.55,
			"prioridade": 3,
			"descricao": "Combo duplo com chute e corte cruzado."
		},
	]

func _ao_disparar_habilidade(hab: Dictionary) -> void:
	# Gancho para animacao, hitbox e efeitos visuais especificos desta habilidade
	var id: String = hab.get("id", "")
	match id:
		_:
			pass
