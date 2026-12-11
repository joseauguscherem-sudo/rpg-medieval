extends Node
class_name SistemaBencaoDivina

# Sistema de Inimigos Abencoados ou Amaldicoados por 6 Divindades (panteao proprio de fantasia D&D).
# Cada divindade altera atributos reais, inteligencia tatica (quando aplicavel) e gera uma AURA visual.

const DIVINDADES: Dictionary = {
	"korgar_forja_belica": {
		"nome": "Korgar, Senhor da Forca Bruta",
		"foco": "forca",
		"cor_aura_bencao": Color(1.0, 0.28, 0.15, 0.85),   # Vermelho-brasa intenso
		"cor_aura_maldicao": Color(0.55, 0.08, 0.05, 0.90), # Carmesim sombrio
		"somente_magicos": false,
		"bonus_dano": 1.35,
		"bonus_vida": 1.25,
	},
	"vaelith_olho_carmesim": {
		"nome": "Vaelith, Cacadora da Precisao Letal",
		"foco": "critico",
		"cor_aura_bencao": Color(1.0, 0.78, 0.15, 0.85),   # Dourado cortante
		"cor_aura_maldicao": Color(0.65, 0.42, 0.05, 0.90), # Ambar oxidado
		"somente_magicos": false,
		"bonus_chance_critico": 0.25,
		"bonus_dano_critico": 0.65,
	},
	"zephyra_passos_do_vento": {
		"nome": "Zephyra, Senhora dos Ventos Velozes",
		"foco": "velocidade_e_cooldown",
		"cor_aura_bencao": Color(0.25, 0.92, 0.95, 0.85),   # Ciano eletrico / vento
		"cor_aura_maldicao": Color(0.12, 0.48, 0.58, 0.90), # Azul tempestade
		"somente_magicos": false,
		"bonus_velocidade": 1.32,
		"fator_cooldown": 0.68, # Reduz cooldown em 32%
	},
	"mystral_veu_arcano": {
		"nome": "Mystral, Tecela da Chama Arcana",
		"foco": "poder_magico",
		"cor_aura_bencao": Color(0.68, 0.30, 1.0, 0.88),    # Violeta arcano
		"cor_aura_maldicao": Color(0.32, 0.10, 0.55, 0.92), # Roxo abissal
		"somente_magicos": true, # Aplica-se APENAS a inimigos com poderes magicos
		"bonus_poder_magico": 1.45,
	},
	"solon_mente_eterna": {
		"nome": "Solon, Oraculo da Estrategia",
		"foco": "inteligencia_ia",
		"cor_aura_bencao": Color(0.35, 0.65, 1.0, 0.88),    # Azul safira luminoso
		"cor_aura_maldicao": Color(0.15, 0.28, 0.58, 0.92), # Azul profundo
		"somente_magicos": false,
		"nivel_ia_bonus": 2, # Eleva a IA para mestre estrategista (flanqueia, guarda cooldown, recua)
	},
	"aetherion_coroa_suprema": {
		"nome": "Aetherion, O Soberano de Todas as Sendas",
		"foco": "hibrido_todas",
		"cor_aura_bencao": Color(1.0, 0.96, 0.78, 0.95),   # Branco-dourado prismatico
		"cor_aura_maldicao": Color(0.25, 0.22, 0.30, 0.95), # Eclipse cinza-violeta
		"somente_magicos": false,
		"bonus_geral": 1.16, # Um pouco de forca, critico, velocidade, cooldown e inteligencia
	}
}

static func sortear_e_aplicar(inimigo: InimigoIABase, chance_ocorrer: float = 0.22) -> void:
	if randf() > chance_ocorrer:
		return

	var chaves_validas: Array[String] = []
	for k in DIVINDADES.keys():
		var dados: Dictionary = DIVINDADES[k]
		if dados.get("somente_magicos", false) and not inimigo.usa_magia:
			continue
		chaves_validas.append(k)

	if chaves_validas.is_empty():
		return

	var escolhida: String = chaves_validas[randi() % chaves_validas.size()]
	var eh_amaldicoado: bool = randf() < 0.42
	aplicar_divindade(inimigo, escolhida, eh_amaldicoado)

static func aplicar_divindade(inimigo: InimigoIABase, divindade_id: String, amaldicoado: bool = false) -> void:
	if not DIVINDADES.has(divindade_id):
		return
	var d: Dictionary = DIVINDADES[divindade_id]
	inimigo.divindade_id = divindade_id
	inimigo.estado_divino = "amaldicoado" if amaldicoado else "abencoado"

	# Maldicao aumenta ainda mais o dano/agressividade, mas deixa o inimigo mais vulneravel (menos vida maxima)
	var fator_maldicao_dano := 1.15 if amaldicoado else 1.0
	var fator_maldicao_vida := 0.85 if amaldicoado else 1.0

	match d["foco"]:
		"forca":
			inimigo.dano_base *= d["bonus_dano"] * fator_maldicao_dano
			inimigo.vida_maxima *= d["bonus_vida"] * fator_maldicao_vida
		"critico":
			inimigo.chance_critico += d["bonus_chance_critico"]
			inimigo.multiplicador_critico += d["bonus_dano_critico"]
			inimigo.dano_base *= fator_maldicao_dano
		"velocidade_e_cooldown":
			inimigo.velocidade_movimento *= d["bonus_velocidade"]
			inimigo.multiplicador_cooldown *= d["fator_cooldown"]
		"poder_magico":
			inimigo.dano_base *= d["bonus_poder_magico"] * fator_maldicao_dano
		"inteligencia_ia":
			inimigo.nivel_inteligencia_tatica = clampi(inimigo.nivel_inteligencia_tatica + d["nivel_ia_bonus"], 1, 3)
			inimigo.multiplicador_cooldown *= 0.88
		"hibrido_todas":
			var g: float = d["bonus_geral"]
			inimigo.dano_base *= g * fator_maldicao_dano
			inimigo.vida_maxima *= g * fator_maldicao_vida
			inimigo.velocidade_movimento *= 1.12
			inimigo.multiplicador_cooldown *= 0.86
			inimigo.chance_critico += 0.10
			inimigo.nivel_inteligencia_tatica = clampi(inimigo.nivel_inteligencia_tatica + 1, 1, 3)

	inimigo.vida_atual = inimigo.vida_maxima
	_criar_aura_visual_leve(inimigo, d["cor_aura_maldicao"] if amaldicoado else d["cor_aura_bencao"])

static func _criar_aura_visual_leve(inimigo: InimigoIABase, cor: Color) -> void:
	# Aura leve em 3D (anel no chao + luz suave opcional) para manter 60 FPS
	if inimigo.has_node("AuraDivina"):
		inimigo.get_node("AuraDivina").queue_free()

	var aura := MeshInstance3D.new()
	aura.name = "AuraDivina"
	var cilindro := CylinderMesh.new()
	cilindro.top_radius = 1.15
	cilindro.bottom_radius = 1.35
	cilindro.height = 0.08
	cilindro.radial_segments = 16
	aura.mesh = cilindro
	aura.position = Vector3(0.0, 0.06, 0.0)

	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = cor
	aura.material_override = mat
	inimigo.add_child(aura)
