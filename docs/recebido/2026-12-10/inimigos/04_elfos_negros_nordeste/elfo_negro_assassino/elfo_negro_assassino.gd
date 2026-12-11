extends InimigoIABase
class_name InimigoElfoNegroAssassino

# Inimigo: Elfo Negro Lâmina das Sombras
# Regiao exclusiva: elfos_negros_nordeste
# Usa magia: Sim

func _init() -> void:
	nome_inimigo = "Elfo Negro Lâmina das Sombras"
	regiao_origem = "elfos_negros_nordeste"
	papel = PapelCombate.CORPO_AGIL
	usa_magia = true
	nivel = 18
	vida_maxima = 175.0
	dano_base = 26.0
	velocidade_movimento = 7.4
	distancia_ideal_min = 1.6
	distancia_ideal_max = 3.2

func _ready() -> void:
	super._ready()
	SistemaBencaoDivina.sortear_e_aplicar(self)

func _configurar_habilidades() -> void:
	habilidades_config = [
		{
			"id": "passo_das_sombras",
			"nome": "Passo das Sombras",
			"tipo": "teleporte_flanco",
			"nivel_minimo": 1,
			"alcance_min": 4.0,
			"alcance_max": 14.0,
			"cooldown": 5.5,
			"telegrafia_seg": 0.5,
			"prioridade": 4,
			"descricao": "Teleporta para o flanco ou costas do jogador."
		},
		{
			"id": "laminas_envenenadas",
			"nome": "Laminas Envenenadas",
			"tipo": "veneno_rapido",
			"nivel_minimo": 1,
			"alcance_min": 0.0,
			"alcance_max": 2.8,
			"cooldown": 2.8,
			"telegrafia_seg": 0.4,
			"prioridade": 3,
			"descricao": "Golpes duplos que aplicam veneno sombrio."
		},
	]

func _ao_disparar_habilidade(hab: Dictionary) -> void:
	# Gancho para animacao, hitbox e efeitos visuais especificos desta habilidade
	var id: String = hab.get("id", "")
	match id:
		_:
			pass
