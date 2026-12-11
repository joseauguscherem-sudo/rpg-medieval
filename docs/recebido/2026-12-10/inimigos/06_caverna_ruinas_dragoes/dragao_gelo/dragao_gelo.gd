extends InimigoIABase
class_name InimigoDragaoGelo

# Inimigo: Dragao Elemental do Gelo
# Regiao exclusiva: caverna_ruinas_dragoes
# Usa magia: Sim

func _init() -> void:
	nome_inimigo = "Dragao Elemental do Gelo"
	regiao_origem = "caverna_ruinas_dragoes"
	papel = PapelCombate.CHEFE_ELITE
	usa_magia = true
	nivel = 35
	vida_maxima = 980.0
	dano_base = 48.0
	velocidade_movimento = 5.8
	distancia_ideal_min = 4.0
	distancia_ideal_max = 12.0

func _ready() -> void:
	super._ready()
	SistemaBencaoDivina.sortear_e_aplicar(self)

func _configurar_habilidades() -> void:
	habilidades_config = [
		{
			"id": "sopro_nevasca",
			"nome": "Sopro Glacial",
			"tipo": "cone_lentidao",
			"nivel_minimo": 1,
			"alcance_min": 2.0,
			"alcance_max": 14.0,
			"cooldown": 5.5,
			"telegrafia_seg": 0.95,
			"prioridade": 4,
			"descricao": "Cone gelido que congela parcialmente e reduz velocidade."
		},
		{
			"id": "estalactites_gelo",
			"nome": "Queda de Estalactites",
			"tipo": "area_alvo",
			"nivel_minimo": 1,
			"alcance_min": 3.0,
			"alcance_max": 16.0,
			"cooldown": 8.0,
			"telegrafia_seg": 0.9,
			"prioridade": 5,
			"descricao": "Faz espinhos de gelo cairem do teto da caverna."
		},
	]

func _ao_disparar_habilidade(hab: Dictionary) -> void:
	# Gancho para animacao, hitbox e efeitos visuais especificos desta habilidade
	var id: String = hab.get("id", "")
	match id:
		_:
			pass
