extends InimigoIABase
class_name InimigoDragaoVeneno

# Inimigo: Dragao Elemental do Veneno
# Regiao exclusiva: caverna_ruinas_dragoes
# Usa magia: Sim

func _init() -> void:
	nome_inimigo = "Dragao Elemental do Veneno"
	regiao_origem = "caverna_ruinas_dragoes"
	papel = PapelCombate.CHEFE_ELITE
	usa_magia = true
	nivel = 36
	vida_maxima = 960.0
	dano_base = 50.0
	velocidade_movimento = 5.7
	distancia_ideal_min = 4.0
	distancia_ideal_max = 12.0

func _ready() -> void:
	super._ready()
	SistemaBencaoDivina.sortear_e_aplicar(self)

func _configurar_habilidades() -> void:
	habilidades_config = [
		{
			"id": "baforada_acida",
			"nome": "Baforada Corrosiva",
			"tipo": "cone_veneno",
			"nivel_minimo": 1,
			"alcance_min": 2.0,
			"alcance_max": 14.0,
			"cooldown": 5.5,
			"telegrafia_seg": 0.95,
			"prioridade": 4,
			"descricao": "Nevoa acida que corroi defesa e aplica veneno continuo."
		},
		{
			"id": "pocas_toxicas",
			"nome": "Pantano Corrosivo",
			"tipo": "zonas_veneno",
			"nivel_minimo": 1,
			"alcance_min": 0.0,
			"alcance_max": 16.0,
			"cooldown": 10.0,
			"telegrafia_seg": 0.9,
			"prioridade": 5,
			"descricao": "Espalha pocas venenosas pelas ruinas."
		},
	]

func _ao_disparar_habilidade(hab: Dictionary) -> void:
	# Gancho para animacao, hitbox e efeitos visuais especificos desta habilidade
	var id: String = hab.get("id", "")
	match id:
		_:
			pass
