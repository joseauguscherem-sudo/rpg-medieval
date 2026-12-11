extends InimigoIABase
class_name InimigoBandidoEspadachim

# Inimigo: Bandido Saqueador
# Regiao exclusiva: acampamento_bandidos
# Usa magia: Nao

func _init() -> void:
	nome_inimigo = "Bandido Saqueador"
	regiao_origem = "acampamento_bandidos"
	papel = PapelCombate.CORPO_AGIL
	usa_magia = false
	nivel = 8
	vida_maxima = 90.0
	dano_base = 14.0
	velocidade_movimento = 5.8
	distancia_ideal_min = 1.6
	distancia_ideal_max = 2.8

func _ready() -> void:
	super._ready()
	SistemaBencaoDivina.sortear_e_aplicar(self)

func _configurar_habilidades() -> void:
	habilidades_config = [
		{
			"id": "corte_sujo",
			"nome": "Corte Sujo",
			"tipo": "quebra_guarda",
			"nivel_minimo": 1,
			"alcance_min": 0.0,
			"alcance_max": 2.6,
			"cooldown": 3.2,
			"telegrafia_seg": 0.45,
			"prioridade": 3,
			"descricao": "Golpe baixo que desequilibra e abre guarda."
		},
		{
			"id": "estocada_rapida",
			"nome": "Estocada Rapida",
			"tipo": "avanco_curto",
			"nivel_minimo": 1,
			"alcance_min": 2.5,
			"alcance_max": 5.5,
			"cooldown": 4.5,
			"telegrafia_seg": 0.5,
			"prioridade": 2,
			"descricao": "Avanco curto com lamina."
		},
	]

func _ao_disparar_habilidade(hab: Dictionary) -> void:
	# Gancho para animacao, hitbox e efeitos visuais especificos desta habilidade
	var id: String = hab.get("id", "")
	match id:
		_:
			pass
