extends InimigoIABase
class_name InimigoElfoNegroArcanista

# Inimigo: Elfo Negro Tecelao Umbral
# Regiao exclusiva: elfos_negros_nordeste
# Usa magia: Sim

func _init() -> void:
	nome_inimigo = "Elfo Negro Tecelao Umbral"
	regiao_origem = "elfos_negros_nordeste"
	papel = PapelCombate.DISTANCIA_MAGICO
	usa_magia = true
	nivel = 19
	vida_maxima = 155.0
	dano_base = 29.0
	velocidade_movimento = 5.8
	distancia_ideal_min = 6.0
	distancia_ideal_max = 14.0

func _ready() -> void:
	super._ready()
	SistemaBencaoDivina.sortear_e_aplicar(self)

func _configurar_habilidades() -> void:
	habilidades_config = [
		{
			"id": "cristal_sombrio",
			"nome": "Lanca de Cristal Sombrio",
			"tipo": "projetil_magico",
			"nivel_minimo": 1,
			"alcance_min": 3.0,
			"alcance_max": 16.0,
			"cooldown": 2.7,
			"telegrafia_seg": 0.55,
			"prioridade": 3,
			"descricao": "Projetil arcano perfurante."
		},
		{
			"id": "domo_escuridao",
			"nome": "Domo de Escuridao",
			"tipo": "area_cegueira",
			"nivel_minimo": 1,
			"alcance_min": 2.0,
			"alcance_max": 12.0,
			"cooldown": 9.5,
			"telegrafia_seg": 0.8,
			"prioridade": 4,
			"descricao": "Cria nevoa roxa que reduz visao na area."
		},
	]

func _ao_disparar_habilidade(hab: Dictionary) -> void:
	# Gancho para animacao, hitbox e efeitos visuais especificos desta habilidade
	var id: String = hab.get("id", "")
	match id:
		_:
			pass
