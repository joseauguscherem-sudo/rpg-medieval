extends InimigoIABase
class_name InimigoDragaoRaio

# Inimigo: Dragao Elemental do Raio
# Regiao exclusiva: caverna_ruinas_dragoes
# Usa magia: Sim

func _init() -> void:
	nome_inimigo = "Dragao Elemental do Raio"
	regiao_origem = "caverna_ruinas_dragoes"
	papel = PapelCombate.CHEFE_ELITE
	usa_magia = true
	nivel = 36
	vida_maxima = 910.0
	dano_base = 55.0
	velocidade_movimento = 6.8
	distancia_ideal_min = 4.0
	distancia_ideal_max = 13.0

func _ready() -> void:
	super._ready()
	SistemaBencaoDivina.sortear_e_aplicar(self)

func _configurar_habilidades() -> void:
	habilidades_config = [
		{
			"id": "relampago_em_linha",
			"nome": "Sopro Relampago",
			"tipo": "linha_rapida",
			"nivel_minimo": 1,
			"alcance_min": 2.0,
			"alcance_max": 18.0,
			"cooldown": 4.8,
			"telegrafia_seg": 0.8,
			"prioridade": 4,
			"descricao": "Feixe eletrico de longo alcance e alta velocidade."
		},
		{
			"id": "rasante_eletrico",
			"nome": "Rasante Tempestuoso",
			"tipo": "avanco_area",
			"nivel_minimo": 1,
			"alcance_min": 5.0,
			"alcance_max": 16.0,
			"cooldown": 8.5,
			"telegrafia_seg": 0.85,
			"prioridade": 5,
			"descricao": "Voo rasante deixando trilha eletrificada."
		},
	]

func _ao_disparar_habilidade(hab: Dictionary) -> void:
	# Gancho para animacao, hitbox e efeitos visuais especificos desta habilidade
	var id: String = hab.get("id", "")
	match id:
		_:
			pass
