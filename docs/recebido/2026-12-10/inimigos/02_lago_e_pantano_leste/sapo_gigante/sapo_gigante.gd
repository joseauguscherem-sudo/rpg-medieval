extends InimigoIABase
class_name InimigoSapoGigante

# Inimigo: Sapo Gigante do Pantano
# Regiao exclusiva: lago_e_pantano_leste
# Usa magia: Nao

func _init() -> void:
	nome_inimigo = "Sapo Gigante do Pantano"
	regiao_origem = "lago_e_pantano_leste"
	papel = PapelCombate.TANQUE_PESADO
	usa_magia = false
	nivel = 6
	vida_maxima = 95.0
	dano_base = 12.0
	velocidade_movimento = 4.8
	distancia_ideal_min = 2.5
	distancia_ideal_max = 6.0

func _ready() -> void:
	super._ready()
	SistemaBencaoDivina.sortear_e_aplicar(self)

func _configurar_habilidades() -> void:
	habilidades_config = [
		{
			"id": "lingua_arpao",
			"nome": "Lingua Arpao",
			"tipo": "puxao",
			"nivel_minimo": 1,
			"alcance_min": 3.5,
			"alcance_max": 11.0,
			"cooldown": 5.5,
			"telegrafia_seg": 0.65,
			"prioridade": 4,
			"descricao": "Dispara a lingua para puxar o jogador para perto."
		},
		{
			"id": "salto_lama",
			"nome": "Salto Esmagador de Lama",
			"tipo": "area_lentidao",
			"nivel_minimo": 1,
			"alcance_min": 2.0,
			"alcance_max": 8.0,
			"cooldown": 6.0,
			"telegrafia_seg": 0.75,
			"prioridade": 3,
			"descricao": "Pula e cria onda de lama que reduz velocidade."
		},
		{
			"id": "cuspe_acido",
			"nome": "Cuspe Acido",
			"tipo": "poca_veneno",
			"nivel_minimo": 1,
			"alcance_min": 3.0,
			"alcance_max": 10.0,
			"cooldown": 7.0,
			"telegrafia_seg": 0.6,
			"prioridade": 2,
			"descricao": "Deixa poca toxica no chao."
		},
	]

func _ao_disparar_habilidade(hab: Dictionary) -> void:
	# Gancho para animacao, hitbox e efeitos visuais especificos desta habilidade
	var id: String = hab.get("id", "")
	match id:
		_:
			pass
