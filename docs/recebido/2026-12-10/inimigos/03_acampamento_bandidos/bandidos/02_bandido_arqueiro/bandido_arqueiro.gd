extends InimigoIABase
class_name InimigoBandidoArqueiro

# Inimigo: Bandido Atirador
# Regiao exclusiva: acampamento_bandidos
# Usa magia: Nao

func _init() -> void:
	nome_inimigo = "Bandido Atirador"
	regiao_origem = "acampamento_bandidos"
	papel = PapelCombate.DISTANCIA_MAGICO
	usa_magia = false
	nivel = 8
	vida_maxima = 72.0
	dano_base = 15.0
	velocidade_movimento = 5.4
	distancia_ideal_min = 7.0
	distancia_ideal_max = 15.0

func _ready() -> void:
	super._ready()
	SistemaBencaoDivina.sortear_e_aplicar(self)

func _configurar_habilidades() -> void:
	habilidades_config = [
		{
			"id": "tiro_marcado",
			"nome": "Tiro Marcado",
			"tipo": "projetil_preciso",
			"nivel_minimo": 1,
			"alcance_min": 4.0,
			"alcance_max": 18.0,
			"cooldown": 3.0,
			"telegrafia_seg": 0.7,
			"prioridade": 3,
			"descricao": "Disparo de alta precisao com linha de mira previa."
		},
		{
			"id": "flecha_incendiaria",
			"nome": "Flecha Incendiaria",
			"tipo": "area_fogo",
			"nivel_minimo": 1,
			"alcance_min": 5.0,
			"alcance_max": 16.0,
			"cooldown": 7.5,
			"telegrafia_seg": 0.8,
			"prioridade": 4,
			"descricao": "Cria pequena zona de fogo no chao."
		},
	]

func _ao_disparar_habilidade(hab: Dictionary) -> void:
	# Gancho para animacao, hitbox e efeitos visuais especificos desta habilidade
	var id: String = hab.get("id", "")
	match id:
		_:
			pass
