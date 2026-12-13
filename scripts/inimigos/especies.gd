class_name Especies
## Quem são os inimigos: corpo, números e golpes. Os golpes vêm do material do José
## (material que o José mandou em 10/12/2026); cada um tem o próprio clipe, movimento de corpo e efeito.
##
## Golpe: tipo (ver monstro.gd), min/max (distância), rec (recarga), carga (aviso), dano (× o do nível),
## clipe, ritmo, mov (movimento de corpo) e os campos de cada tipo.

const RANGER_H := "res://assets/3d/inimigos/roupas/Male_Ranger.gltf"
const RANGER_M := "res://assets/3d/inimigos/roupas/Female_Ranger.gltf"
const CABECA := "res://assets/3d/heroi/cabeca.gltf"
const ELFO_H := "res://assets/3d/inimigos/elfos/Elf_Male.glb"
const ELFO_M := "res://assets/3d/inimigos/elfos/Elf_Female.glb"
const ORC := "res://assets/3d/inimigos/orcs/Orc_Male.glb"
const SAPO := "res://assets/3d/inimigos/sapo/sapo.glb"
const SAPO_BESTIARIO := "res://assets/3d/inimigos/sapo/sapo_bestiario.glb"      # gerado pelo Meshy a partir da prancha 01 e integrado (tools/blender/integrar_modelo.py)
const DRAGAO := "res://assets/3d/inimigos/dragao/Dragon.fbx"
const ARVORE := "res://assets/3d/inimigos/arvore/arvore.fbx"
const JAVALI := "res://assets/3d/inimigos/javali/javali.glb"      # feitos no Blender (tools/blender/criaturas/*.py)
const CERVO := "res://assets/3d/inimigos/cervo/cervo.glb"
const URSO := "res://assets/3d/inimigos/urso/urso.glb"
const ROEDOR := "res://assets/3d/inimigos/roedor/roedor.glb"
const CORVO := "res://assets/3d/inimigos/corvo/corvo.glb"

const LENHADOR := "res://assets/3d/inimigos/lenhador/lenhador.glb"      # peças do Lenhador Oco (tools/blender/criaturas/lenhador.py)
const OGROS := "res://assets/3d/inimigos/ogros/"      # corpo inteiro feito no Blender (tools/blender/criaturas/ogros.py)
const DRAGOES := "res://assets/3d/inimigos/dragoes/"      # feitos no Blender (tools/blender/criaturas/dragoes.py)
const BANDIDOS := "res://assets/3d/inimigos/bandidos/"      # peças feitas no Blender (tools/blender/criaturas/bandidos.py)

## Corpo inteiro gerado no Meshy (prancha do bestiário) e integrado: monstro -> arquivo em assets/3d/inimigos/.
const MESHY_HUMANOS := {"bandido_espada": "bandidos/meshy_bandido_espada.glb", "bandido_arco": "bandidos/meshy_bandido_arco.glb",
	"capitao": "bandidos/meshy_capitao.glb", "elfo_assassino": "elfos/elfo_assassino.glb", "elfo_arcanista": "elfos/elfo_arcanista.glb",
	"cultista": "cultista/cultista.glb", "espirito_agua": "espirito_agua/espirito_agua.glb", "ogro_esmagador": "ogros/meshy_ogro_esmagador.glb",
	"ogro_arremessador": "ogros/meshy_ogro_arremessador.glb", "brasa_bruto": "ogros/meshy_brutamontes.glb"}

const PELE_ELFO := Color(0.46, 0.37, 0.62)
const CABELO_BRANCO := Color(1.9, 1.9, 2.1)


static func _bandido(tom: Color, mulher := false) -> Array:
	return [[RANGER_M if mulher else RANGER_H, {"tinta": tom}], [CABECA, {}]]


## Bandido com as peças novas do Blender (máscara, capuz, ombreira, escudo, manto...): a roupa base perde capuz e ombreira.
static func _bandido_novo(tom: Color, peca: String, sem := ["Hood", "Pauldron"]) -> Array:
	return [[RANGER_H, {"tinta": tom, "sem": sem}], [CABECA, {}], [BANDIDOS + peca, {}]]


static func _elfo(arquivo: String, roupa: String) -> Array:
	return [
		[arquivo, {"so": ["Body"], "tinta": PELE_ELFO}],
		[arquivo, {"so": ["Hair"], "tinta": CABELO_BRANCO}],
		[arquivo, {"so": ["Eyes"], "tinta": Color(2.2, 0.5, 0.5)}],
		[roupa, {"sem": ["Elf_", "Hood", "Pauldron"], "tinta": Color(0.32, 0.26, 0.4)}],
	]


static func _ogro(tom: Color) -> Array:
	return [[ORC, {"tinta": tom}], [RANGER_H, {"so": ["Belt", "Pauldron", "Bracer"], "tinta": Color(0.55, 0.4, 0.3)}]]


## "pele": cores de [corpo, asas, barriga].
static func _dragao(nome: String, nivel: int, pele: Array, cor: Color, golpes: Array) -> Dictionary:
	var mordida := {"id": "mordida_dragao", "nome": "Mordida", "tipo": "golpe", "min": 0.0, "max": 5.0, "rec": 3.4, "carga": 0.6,
		"dano": 1.0, "clipe": "Dragon_Attack2", "ritmo": 1.1, "toques": [0.45], "dur": 0.95, "alcance": 5.6, "angulo": 0.9,
		"mov": "bote"}
	return {"nome": nome, "nivel": nivel, "corpo": "criatura", "arquivo": DRAGAO, "altura": 1.5, "cores": {"Main": pele[0], "Wings": pele[1], "Belly": pele[2]}, "voa": 0.8,
		"clipes": {"Idle": "Dragon_Flying", "Walk": "Dragon_Flying", "Gallop": "Dragon_Flying", "Death": "Dragon_Death",
			"Idle_HitReact_Left": "Dragon_Hit", "Idle_HitReact_Right": "Dragon_Hit"},
		"repete": ["Dragon_Flying"], "raio": 1.9, "alto": 5.6, "vida": 7.0, "dano": 1.25, "vel": 6.0, "papel": "chefe",
		"dist": [3.0, 9.0], "magico": true, "xp": 5.0, "cor": cor, "percepcao": 20.0, "pesado": 0.75,
		"golpes": golpes + [mordida]}


## Jeitos de lutar de cada espécie (ver tracos.gd): é o que faz um parecer diferente do outro.
const TRACOS := {
	"bandido_espada": ["reforco"], "bandido_arco": ["covarde"], "bandido_escudo": ["reforco"], "capitao": ["reforco", "enfurece"],
	"sapo": ["enfurece"], "espirito_agua": ["regenera"], "arvore_ancia": ["regenera", "esporos"],
	"elfo_assassino": ["enfurece"], "elfo_arcanista": ["cura_aliados", "covarde"],
	"ogro_esmagador": ["enfurece", "reforco"], "ogro_arremessador": ["covarde"],
	"salamandra": ["estoura"], "cultista": ["cura_aliados"], "brasa_bruto": ["estoura", "enfurece"],
	"javali": ["enfurece"], "roedor": ["covarde"], "cervo": ["covarde"], "urso": ["enfurece", "regenera"], "lenhador": ["regenera"], "corvo": ["covarde"],
	"dragao_fogo": ["enfurece"], "ignarok": ["enfurece"], "dragao_gelo": ["enfurece"], "dragao_raio": ["enfurece"], "dragao_veneno": ["enfurece"],
	"dragao_fogo_comum": ["enfurece"], "dragao_gelo_comum": ["enfurece"], "dragao_raio_comum": ["enfurece"], "dragao_veneno_comum": ["enfurece"],
	"dragao_cinzento": ["enfurece"], "filhote_fogo": ["covarde"], "filhote_gelo": ["covarde"], "filhote_raio": ["covarde"], "filhote_veneno": ["covarde"],
	"filhote_ignarok": ["covarde"],
}


static func todas() -> Dictionary:
	if _cache.is_empty():
		_montar()
		for id: String in TRACOS:
			if _cache.has(id):
				_cache[id]["tracos"] = TRACOS[id]
		# DRAGÕES: o chefão de cada território é grande e tem o modelo novo (estilo do dragão do gelo do José); em volta dele nascem os
		# filhotes (os modelos das pranchas) e uns dragões comuns (o modelo feito por código) andam pelo território.
		for id: String in ["dragao_fogo", "ignarok", "dragao_gelo", "dragao_raio", "dragao_veneno"]:
			if not _cache.has(id):
				continue
			var chefe: Dictionary = _cache[id]
			var tipo := id.trim_prefix("dragao_")
			var procedural := DRAGOES + "dragao_%s.glb" % ("ignarok" if id == "ignarok" else tipo)
			# comum e filhote saem do dragão como ele é hoje (antes de virar chefão)
			var comum: Dictionary = chefe.duplicate(true)
			comum["arquivo"] = procedural
			comum["cores"] = {}
			comum["altura"] = 1.8 if id == "ignarok" else 1.0
			comum["vida"] = chefe["vida"] * 0.4
			comum["dano"] = chefe["dano"] * 0.7
			comum["xp"] = chefe["xp"] * 0.35
			comum["papel"] = "tanque"
			comum["pesado"] = 0.45
			comum["nome"] = ("Dragão-Cinzento" if id == "ignarok" else chefe["nome"])
			var filhote: Dictionary = chefe.duplicate(true)
			var arq_filhote := DRAGOES + "filhote_%s.glb" % ("ignarok" if id == "ignarok" else id)
			filhote["arquivo"] = arq_filhote if ResourceLoader.exists(arq_filhote) else procedural
			filhote["cores"] = {}
			filhote["nome"] = "Filhote de " + ("Ignarok" if id == "ignarok" else chefe["nome"])
			filhote["altura"] = 0.55 if filhote["arquivo"] == arq_filhote else 0.45
			filhote["raio"] = 0.9
			filhote["alto"] = 2.4
			filhote["voa"] = 0.5
			filhote["vida"] = 0.7
			filhote["dano"] = chefe["dano"] * 0.35
			filhote["xp"] = 0.8
			filhote["vel"] = 7.5
			filhote["papel"] = "agil"
			filhote["dist"] = [2.0, 6.0]
			filhote["pesado"] = 0.1
			filhote["percepcao"] = 22.0
			filhote["tracos"] = ["covarde"]
			var leves: Array = []
			for g: Dictionary in filhote["golpes"]:
				if g["tipo"] in ["cone", "golpe"] and leves.size() < 2:
					g["dano"] = g["dano"] * 0.5
					g["rec"] = g["rec"] * 1.4
					for k: String in ["alcance", "max"]:
						if g.has(k):
							g[k] = minf(g[k], 8.0)
					leves.append(g)
			filhote["golpes"] = leves
			_cache["filhote_" + ("ignarok" if id == "ignarok" else tipo)] = filhote
			if id != "ignarok":
				_cache["dragao_%s_comum" % tipo] = comum
			else:
				_cache["dragao_cinzento"] = comum
			# o chefão: bem maior, mais forte e com o alcance dos golpes na mesma proporção
			var escala := 3.0 if id == "ignarok" else 2.6
			var arq_chefe := DRAGOES + "chefe_%s.glb" % id
			chefe["arquivo"] = arq_chefe if ResourceLoader.exists(arq_chefe) else procedural
			chefe["cores"] = {}
			chefe["altura"] = escala
			if id != "ignarok":
				chefe["nome"] = chefe["nome"] + " Ancestral"
			chefe["raio"] = chefe["raio"] * (1.0 if id == "ignarok" else 2.2)
			chefe["alto"] = chefe["alto"] * (1.0 if id == "ignarok" else 2.2)
			chefe["voa"] = chefe.get("voa", 0.8) * 2.0
			if id != "ignarok":
				chefe["vida"] = chefe["vida"] * 1.8
				chefe["dano"] = chefe["dano"] * 1.15
				chefe["dist"] = [chefe["dist"][0] * 2.0, chefe["dist"][1] * 2.0]
				for g: Dictionary in chefe["golpes"]:
					for k: String in ["min", "max", "alcance", "largura"]:
						if g.has(k):
							g[k] = g[k] * 1.8
					if g.has("raio") and not g.get("em_si", false):
						g["raio"] = g["raio"] * 1.6
		# humanoides das pranchas (Meshy): corpo inteiro no esqueleto do herói, no lugar das peças feitas por código
		for id: String in MESHY_HUMANOS:
			var arq: String = "res://assets/3d/inimigos/" + MESHY_HUMANOS[id]
			if _cache.has(id) and ResourceLoader.exists(arq):
				_cache[id]["pecas"] = [[arq, {}]]
				if id == "espirito_agua":
					_cache[id]["agua"] = false          # o modelo da prancha já é o vulto escuro com as fitas de água
		var arv := "res://assets/3d/inimigos/arvore/arvore_meshy.glb"          # prancha 14 (Meshy), nos clipes da árvore antiga
		if _cache.has("arvore_ancia") and ResourceLoader.exists(arv):
			var fa: Dictionary = _cache["arvore_ancia"]
			fa["arquivo"] = arv
			fa.erase("textura")
			fa.erase("normal")
			fa["altura"] = 1.0
		var jav := "res://assets/3d/inimigos/javali/javali_meshy.glb"          # o javali novo (texto -> imagem -> 3D), nos mesmos clipes do antigo
		if _cache.has("javali") and ResourceLoader.exists(jav):
			_cache["javali"]["arquivo"] = jav
		var sal := "res://assets/3d/inimigos/salamandra/salamandra.glb"
		if _cache.has("salamandra") and ResourceLoader.exists(sal):
			var f: Dictionary = _cache["salamandra"]
			f["arquivo"] = sal
			f.erase("tinta")
			f["clipes"] = {"Idle": "Idle", "Walk": "Walk", "Gallop": "Gallop", "Death": "Death", "Idle_HitReact_Left": "Idle_HitReact_Left",
				"Idle_HitReact_Right": "Idle_HitReact_Right", "Frog_Idle": "Idle", "Frog_Jump": "Saida_Tunel", "Frog_Attack": "Arranque"}
			f["repete"] = ["Idle", "Walk", "Gallop"]
	return _cache


static func achar(id: String) -> Dictionary:
	return todas()[id]


static var _cache := {}


static func _montar() -> void:
	var fogo := Color("#ff7a2e")
	var gelo := Color("#9fe0ff")
	var raio := Color("#ffe36b")
	var veneno := Color("#8fe05a")
	var sombra := Color("#a65cff")
	var agua := Color("#4fc3ff")

	# ---------------------------------------------------------------- acampamento dos bandidos
	_cache["bandido_espada"] = {"nome": "Bandido Espadachim", "corpo": "humano", "pecas": _bandido_novo(Color(0.5, 0.4, 0.31), "bandido_espadachim.glb"),
		"arma": "espada", "altura": 1.0, "raio": 0.42, "alto": 1.8, "vida": 1.35, "dano": 1.0, "vel": 5.6, "papel": "agil",
		"dist": [1.6, 2.4], "magico": false, "xp": 1.2, "cor": Color("#c9a064"), "golpes": [
			{"id": "corte_sujo", "nome": "Corte sujo", "tipo": "golpe", "min": 0.0, "max": 2.6, "rec": 3.2, "carga": 0.45, "dano": 1.0,
				"clipe": "u2/Sword_Regular_B", "ritmo": 1.15, "toques": [0.26], "dur": 0.75, "alcance": 2.8, "angulo": 1.1,
				"mov": "agacha", "efeito": {"vulneravel": 3.0}},
			{"id": "estocada_rapida", "nome": "Estocada rápida", "tipo": "golpe", "min": 2.4, "max": 5.5, "rec": 5.0, "carga": 0.5,
				"dano": 1.25, "clipe": "u2/Sword_Dash", "ritmo": 1.4, "toques": [0.34], "dur": 0.8, "alcance": 2.2, "angulo": 0.6,
				"avanco": 3.8, "mov": "inclina"},
		]}
	_cache["bandido_arco"] = {"nome": "Bandido Atirador", "corpo": "humano", "pecas": _bandido_novo(Color(0.3, 0.31, 0.34), "bandido_atirador.glb", ["Hood"]),
		"arma": "arco", "altura": 0.98, "raio": 0.4, "alto": 1.75, "vida": 1.0, "dano": 1.0, "vel": 5.4, "papel": "longe",
		"dist": [7.0, 14.0], "magico": false, "xp": 1.2, "cor": Color("#c9a064"), "golpes": [
			{"id": "tiro_marcado", "nome": "Tiro marcado", "tipo": "tiro", "min": 4.0, "max": 18.0, "rec": 3.0, "carga": 0.75,
				"dano": 1.15, "clipe": "Pistol_Shoot", "clipe_carga": "Pistol_Aim_Neutral", "ritmo": 1.0, "dur": 0.45, "vel": 28.0,
				"projetil": "flecha", "mira": true, "mov": "firme"},
			{"id": "flecha_incendiaria", "nome": "Flecha incendiária", "tipo": "arremesso", "min": 5.0, "max": 16.0, "rec": 7.5,
				"carga": 0.85, "dano": 0.7, "clipe": "Pistol_Shoot", "clipe_carga": "Pistol_Aim_Up", "ritmo": 0.8, "dur": 0.6,
				"voo": 0.75, "raio": 2.0, "projetil": "flecha_fogo", "cor": fogo, "mov": "empina",
				"zona": {"dura": 4.0, "dano": 0.22}},
		]}
	_cache["bandido_escudo"] = {"nome": "Bandido do Escudo", "corpo": "humano", "pecas": _bandido_novo(Color(0.45, 0.4, 0.33), "bandido_escudeiro.glb"),
		"arma": "espada", "altura": 1.0, "raio": 0.46, "alto": 1.8, "vida": 2.0, "dano": 1.0, "vel": 4.8, "papel": "tanque",
		"dist": [1.6, 2.6], "magico": false, "xp": 1.8, "cor": Color("#9aa0a6"), "pesado": 0.35, "golpes": [
			{"id": "ombrada_ferro", "nome": "Ombrada de Ferro", "tipo": "investida", "min": 3.0, "max": 7.5, "rec": 6.0, "carga": 0.6,
				"dano": 1.2, "clipe": "u2/Shield_Dash", "ritmo": 1.0, "dur": 0.6, "vel": 9.5, "mov": "cabecada"},
			{"id": "varredura_guarda", "nome": "Varredura da Guarda", "tipo": "golpe", "min": 0.0, "max": 3.2, "rec": 4.0, "carga": 0.55,
				"dano": 1.0, "clipe": "u2/Sword_Regular_B", "ritmo": 1.0, "toques": [0.3], "dur": 0.8, "alcance": 3.0, "angulo": 1.5,
				"mov": "agacha", "efeito": {"empurra": 4.0}},
		]}
	_cache["capitao"] = {"nome": "Capitão dos Bandidos", "corpo": "humano", "pecas": _bandido_novo(Color(0.62, 0.2, 0.16), "bandido_capitao.glb"),
		"arma": "espada_adaga", "altura": 1.15, "raio": 0.5, "alto": 2.1, "vida": 3.2, "dano": 1.2, "vel": 6.0, "papel": "chefe",
		"dist": [1.8, 3.0], "magico": false, "xp": 4.0, "cor": Color("#e0663c"), "pesado": 0.4, "golpes": [
			{"id": "bomba_fumaca", "nome": "Bomba de fumaça", "tipo": "fumaca", "min": 0.0, "max": 5.0, "rec": 9.0, "carga": 0.45,
				"dano": 0.3, "clipe": "u2/OverhandThrow", "ritmo": 1.5, "dur": 0.7, "raio": 3.2, "mov": "recua",
				"seguir": "combo_capitania"},
			{"id": "armadilha_chao", "nome": "Armadilha", "tipo": "armadilha", "min": 1.5, "max": 8.0, "rec": 10.0, "carga": 0.6,
				"dano": 0.9, "clipe": "Fixing_Kneeling", "ritmo": 2.2, "dur": 0.8, "mov": "agacha"},
			{"id": "combo_capitania", "nome": "Chute e corte cruzado", "tipo": "golpe", "min": 0.0, "max": 3.2, "rec": 5.0,
				"carga": 0.45, "dano": 0.75, "clipe": "u2/Sword_Regular_Combo", "ritmo": 1.15, "toques": [0.25, 0.65, 1.1],
				"dur": 1.5, "alcance": 3.0, "angulo": 1.0, "avanco": 1.6, "mov": "combo", "efeito": {"empurra": 5.0}},
		]}

	# ---------------------------------------------------------------- floresta e toca (bestiário V5)
	_cache["javali"] = {"nome": "Javali de Ardósia", "corpo": "criatura", "arquivo": JAVALI, "altura": 1.0,
		"clipes": {"Idle": "Idle", "Walk": "Walk", "Gallop": "Gallop", "Death": "Death", "Idle_HitReact_Left": "Idle_HitReact_Left",
			"Idle_HitReact_Right": "Idle_HitReact_Right"},
		"repete": ["Idle", "Walk", "Gallop"], "raio": 0.75, "alto": 1.5, "vida": 1.7, "dano": 1.0, "vel": 5.4, "papel": "tanque",
		"dist": [2.0, 4.5], "magico": false, "xp": 1.3, "cor": Color("#8b949b"), "pesado": 0.3, "golpes": [
			{"id": "arado_raiz", "nome": "Arado de Raiz", "tipo": "investida", "min": 4.0, "max": 13.0, "rec": 6.5, "carga": 1.0,
				"dano": 1.3, "clipe": "Gallop", "clipe_carga": "Aviso_Arado", "ritmo": 1.0, "dur": 0.9, "vel": 11.0, "tonto": 1.8,
				"mov": "cabecada"},
			{"id": "tranco_presa", "nome": "Tranco de Presa", "tipo": "golpe", "min": 0.0, "max": 3.2, "rec": 4.0, "carga": 0.55,
				"dano": 1.0, "clipe": "Ataque_Tranco", "ritmo": 1.0, "toques": [0.42], "dur": 0.9, "alcance": 2.9, "angulo": 1.7,
				"mov": "cabecada"},
		]}

	_cache["roedor"] = {"nome": "Roedor de Raiz", "corpo": "criatura", "arquivo": ROEDOR, "altura": 1.15,
		"clipes": {"Idle": "Idle", "Walk": "Walk", "Gallop": "Gallop", "Death": "Death", "Idle_HitReact_Left": "Idle_HitReact_Left",
			"Idle_HitReact_Right": "Idle_HitReact_Right"},
		"repete": ["Idle", "Walk", "Gallop"], "raio": 0.6, "alto": 1.0, "vida": 1.3, "dano": 0.95, "vel": 6.2, "papel": "agil",
		"dist": [1.5, 3.5], "magico": false, "xp": 1.2, "cor": Color("#a08a68"), "golpes": [
			{"id": "saida_tunel", "nome": "Saída do Túnel", "tipo": "salto", "min": 3.0, "max": 9.0, "rec": 6.0, "carga": 0.75,
				"dano": 1.1, "clipe": "Saida_Tunel", "clipe_carga": "Cavar", "ritmo": 1.0, "dur": 0.6, "raio": 1.9, "arco": 0.6,
				"cor": Color("#8a6b3a"), "mov": "agacha"},
			{"id": "arranque_incisivos", "nome": "Arranque dos Incisivos", "tipo": "investida", "min": 2.5, "max": 8.0, "rec": 5.0,
				"carga": 0.5, "dano": 1.0, "clipe": "Arranque", "clipe_carga": "Dentes", "ritmo": 1.0, "dur": 0.5, "vel": 10.0,
				"mov": "cabecada"},
		]}
	_cache["corvo"] = {"nome": "Corvo de Campanário", "corpo": "criatura", "arquivo": CORVO, "altura": 1.1, "voa": 1.1,
		"clipes": {"Idle": "Voo", "Walk": "Voo", "Gallop": "Voo_Rapido", "Death": "Death", "Idle_HitReact_Left": "Voo",
			"Idle_HitReact_Right": "Voo"},
		"repete": ["Voo", "Voo_Rapido", "Pousado"], "raio": 0.6, "alto": 1.3, "vida": 1.5, "dano": 1.0, "vel": 7.0, "papel": "agil",
		"dist": [3.0, 8.0], "magico": false, "xp": 1.5, "cor": Color("#8d8fa6"), "golpes": [
			{"id": "rasante_sino", "nome": "Rasante do Sino", "tipo": "investida", "min": 5.0, "max": 16.0, "rec": 6.5, "carga": 0.75,
				"dano": 1.2, "clipe": "Rasante", "clipe_carga": "Aviso_Rasante", "ritmo": 1.0, "dur": 0.7, "vel": 15.0, "mov": "bote"},
			{"id": "cortina_penas", "nome": "Cortina de Penas", "tipo": "cone", "min": 0.0, "max": 5.0, "rec": 8.0, "carga": 0.45,
				"dano": 0.15, "clipe": "Ataque_Cortina", "clipe_carga": "Aviso_Cortina", "ritmo": 1.0, "dur": 0.8, "alcance": 5.0,
				"angulo": 0.75, "cor": Color("#3a3b48"), "varre": 0.0, "mov": "firme", "efeito": {"cegueira": 1.8}},
		]}
	_cache["cervo"] = {"nome": "Cervo de Chifres Partidos", "corpo": "criatura", "arquivo": CERVO, "altura": 1.0,
		"clipes": {"Idle": "Idle", "Walk": "Walk", "Gallop": "Gallop", "Death": "Death", "Idle_HitReact_Left": "Idle_HitReact_Left",
			"Idle_HitReact_Right": "Idle_HitReact_Right"},
		"repete": ["Idle", "Walk", "Gallop"], "raio": 0.7, "alto": 2.2, "vida": 2.6, "dano": 1.15, "vel": 6.0, "papel": "agil",
		"dist": [2.5, 5.0], "magico": false, "xp": 2.0, "cor": Color("#c7b48a"), "pesado": 0.2, "golpes": [
			{"id": "foice_galhada", "nome": "Foice de Galhada", "tipo": "golpe", "min": 0.0, "max": 4.2, "rec": 5.0, "carga": 0.75,
				"dano": 1.2, "clipe": "Ataque_Foice", "clipe_carga": "Aviso_Foice", "ritmo": 1.0, "toques": [0.2], "dur": 0.75,
				"alcance": 3.8, "angulo": 1.5, "mov": "cabecada"},
			{"id": "coice_tronco", "nome": "Coice de Tronco", "tipo": "area", "min": 0.0, "max": 3.0, "rec": 6.5, "carga": 0.55,
				"dano": 1.0, "clipe": "Ataque_Coice", "clipe_carga": "Aviso_Coice", "ritmo": 1.0, "dur": 0.55, "raio": 2.8,
				"mov": "firme", "cor": Color("#c7b48a"), "efeito": {"empurra": 9.0}},
		]}
	_cache["urso"] = {"nome": "Urso da Casca", "corpo": "criatura", "arquivo": URSO, "altura": 1.1,
		"clipes": {"Idle": "Idle", "Walk": "Walk", "Gallop": "Gallop", "Death": "Death", "Idle_HitReact_Left": "Idle_HitReact_Left",
			"Idle_HitReact_Right": "Idle_HitReact_Right"},
		"repete": ["Idle", "Walk", "Gallop"], "raio": 0.95, "alto": 2.4, "vida": 4.0, "dano": 1.4, "vel": 4.6, "papel": "tanque",
		"dist": [1.8, 3.5], "magico": false, "xp": 3.5, "cor": Color("#8a6a45"), "pesado": 0.5, "golpes": [
			{"id": "duas_patas_casca", "nome": "Duas Patas na Casca", "tipo": "golpe", "min": 0.0, "max": 3.6, "rec": 5.0, "carga": 0.7,
				"dano": 1.3, "clipe": "Ataque_Patas", "clipe_carga": "Aviso_Patas", "ritmo": 1.0, "toques": [0.23, 0.5], "dur": 0.95,
				"alcance": 3.2, "angulo": 1.2, "mov": "tomba"},
			{"id": "abraco_casca", "nome": "Abraço de Casca", "tipo": "golpe", "min": 0.0, "max": 3.0, "rec": 7.0, "carga": 0.75,
				"dano": 1.1, "clipe": "Ataque_Abraco", "clipe_carga": "Aviso_Abraco", "ritmo": 1.0, "toques": [0.17], "dur": 0.8,
				"alcance": 2.6, "angulo": 0.8, "mov": "firme", "efeito": {"enraiza": 1.2}},
		]}

	_cache["lenhador"] = {"nome": "Lenhador Oco", "corpo": "humano",
		"pecas": [[RANGER_H, {"tinta": Color(0.3, 0.22, 0.16), "sem": ["Hood", "Pauldron"]}], [CABECA, {}], [LENHADOR, {}]],
		"arma": "machado", "altura": 1.22, "raio": 0.6, "alto": 2.3, "vida": 5.0, "dano": 1.6, "vel": 4.4, "papel": "tanque",
		"dist": [2.2, 4.0], "magico": false, "xp": 4.0, "cor": Color("#9a7a4a"), "pesado": 0.55, "percepcao": 16.0, "golpes": [
			{"id": "corte_cerne", "nome": "Corte do Cerne", "tipo": "golpe", "min": 0.0, "max": 3.8, "rec": 5.0, "carga": 0.85,
				"dano": 1.4, "clipe": "u2/Sword_Heavy_Combo", "ritmo": 0.9, "toques": [0.5], "dur": 1.2, "alcance": 3.6, "angulo": 1.0,
				"mov": "tomba", "cor": Color("#c9a064")},
			{"id": "raiz_enroscada", "nome": "Raiz Enroscada", "tipo": "linha", "min": 2.5, "max": 9.0, "rec": 6.5, "carga": 0.8,
				"dano": 1.1, "clipe": "u2/Idle_Rail_Call", "ritmo": 1.0, "toques": [0.4], "dur": 1.0, "alcance": 9.0, "largura": 1.4,
				"cor": Color("#8a6b3a"), "mov": "firme", "efeito": {"enraiza": 1.2}},
		]}

	# ---------------------------------------------------------------- pântano e lago
	_cache["sapo"] = {"nome": "Sapo Gigante", "corpo": "criatura", "arquivo": SAPO_BESTIARIO, "altura": 1.25,
		"clipes": {"Idle": "Frog_Idle", "Walk": "Frog_Jump", "Gallop": "Frog_Jump", "Death": "Frog_Death",
			"Idle_HitReact_Left": "Frog_Idle", "Idle_HitReact_Right": "Frog_Idle"},
		"repete": ["Frog_Idle", "Frog_Jump"], "raio": 1.0, "alto": 1.9, "vida": 1.9, "dano": 1.0, "vel": 4.6, "papel": "tanque",
		"dist": [2.5, 6.0], "magico": false, "xp": 1.4, "cor": veneno, "golpes": [
			{"id": "lingua_arpao", "nome": "Língua arpão", "tipo": "lingua", "min": 3.5, "max": 11.0, "rec": 5.5, "carga": 0.65,
				"dano": 0.7, "clipe": "Frog_Attack", "ritmo": 1.2, "dur": 0.7, "mov": "recua"},
			{"id": "salto_lama", "nome": "Salto esmagador", "tipo": "salto", "min": 2.0, "max": 8.0, "rec": 6.0, "carga": 0.75,
				"dano": 1.3, "clipe": "Frog_Jump", "ritmo": 1.0, "dur": 0.75, "raio": 2.8, "arco": 2.6, "cor": Color("#8a6b3a"),
				"mov": "agacha", "efeito": {"lento": 3.0}},
			{"id": "cuspe_acido", "nome": "Cuspe ácido", "tipo": "arremesso", "min": 3.0, "max": 10.0, "rec": 7.0, "carga": 0.6,
				"dano": 0.5, "clipe": "Frog_Attack", "ritmo": 0.7, "dur": 0.8, "voo": 0.6, "raio": 1.9, "projetil": "bola",
				"cor": veneno, "mov": "empina", "zona": {"dura": 5.0, "dano": 0.25}},
		]}
	_cache["espirito_agua"] = {"nome": "Espírito das Águas", "corpo": "humano",
		"pecas": [[ELFO_M, {"so": ["Body", "Hair"], "tinta": Color(0.5, 1.2, 1.7)}]], "arma": "", "altura": 1.05,
		"agua": true, "voa": 0.35, "raio": 0.45, "alto": 2.0, "vida": 1.3, "dano": 1.05, "vel": 5.6, "papel": "longe",
		"dist": [5.5, 11.0], "magico": true, "xp": 1.5, "cor": agua, "golpes": [
			{"id": "jato_pressao", "nome": "Jato de pressão", "tipo": "tiro", "min": 3.0, "max": 15.0, "rec": 2.8, "carga": 0.5,
				"dano": 0.9, "clipe": "Spell_Simple_Shoot", "ritmo": 1.1, "dur": 0.5, "vel": 22.0, "projetil": "jato", "mira": true,
				"cor": agua, "mov": "recua"},
			{"id": "prisao_agua", "nome": "Prisão de redemoinho", "tipo": "zona", "min": 3.0, "max": 13.0, "rec": 8.0, "carga": 0.9,
				"dano": 0.5, "clipe": "u2/Idle_Rail_Call", "ritmo": 1.0, "dur": 0.8, "raio": 2.4, "cor": agua, "mov": "gira",
				"efeito": {"enraiza": 1.6, "puxa": 7.0}},
			{"id": "forma_liquida", "nome": "Forma líquida", "tipo": "liquido", "min": 0.0, "max": 4.0, "rec": 9.0, "carga": 0.3,
				"dano": 0.0, "clipe": "u2/Slide", "ritmo": 1.0, "dur": 1.6, "cor": agua, "mov": "derrete"},
		]}
	_cache["arvore_ancia"] = {"nome": "Árvore Anciã", "corpo": "criatura", "arquivo": ARVORE, "altura": 1.1,
		"textura": "res://assets/3d/inimigos/arvore/arvore_cor.png", "normal": "res://assets/3d/inimigos/arvore/arvore_normal.png",
		"clipes": {"Idle": "Idle", "Walk": "Run", "Gallop": "Run", "Death": "Death1", "Idle_HitReact_Left": "Idle",
			"Idle_HitReact_Right": "Idle"},
		"repete": ["Idle", "Run"], "raio": 1.0, "alto": 3.8, "vida": 4.2, "dano": 1.4, "vel": 3.2, "papel": "tanque",
		"dist": [2.0, 4.0], "magico": true, "xp": 3.0, "cor": Color("#9fbf5a"), "pesado": 0.6, "golpes": [
			{"id": "esmagamento_galho", "nome": "Esmagamento de galho", "tipo": "golpe", "min": 0.0, "max": 4.2, "rec": 3.4,
				"carga": 0.8, "dano": 1.3, "clipe": "Attack_1", "ritmo": 1.0, "toques": [0.55], "dur": 1.3, "alcance": 4.6,
				"angulo": 0.8, "mov": "tomba", "cor": Color("#c7a25a")},
			{"id": "raizes_aprisionadoras", "nome": "Raízes aprisionadoras", "tipo": "zona", "min": 3.5, "max": 14.0, "rec": 7.0,
				"carga": 0.85, "dano": 0.6, "clipe": "Attack2", "ritmo": 1.0, "dur": 1.1, "raio": 2.2, "visual": "raizes",
				"cor": Color("#8a6b3a"), "efeito": {"enraiza": 1.8}, "mov": "firme"},
			{"id": "nuvem_esporos", "nome": "Nuvem de esporos", "tipo": "zona", "min": 0.0, "max": 5.0, "rec": 8.0, "carga": 0.75,
				"dano": 0.2, "clipe": "Attack3", "ritmo": 0.9, "dur": 1.2, "raio": 4.4, "em_si": true, "visual": "nuvem",
				"cor": veneno, "persiste": 4.0, "mov": "treme"},
		]}

	# ---------------------------------------------------------------- floresta dos elfos negros
	_cache["elfo_assassino"] = {"nome": "Elfo Negro Assassino", "corpo": "humano", "pecas": _elfo(ELFO_H, RANGER_H),
		"arma": "adagas", "altura": 1.02, "raio": 0.42, "alto": 1.85, "vida": 1.6, "dano": 1.1, "vel": 7.2, "papel": "agil",
		"dist": [1.6, 2.8], "magico": true, "xp": 1.6, "cor": sombra, "golpes": [
			{"id": "passo_sombras", "nome": "Passo das sombras", "tipo": "teleporte", "min": 4.0, "max": 14.0, "rec": 6.0,
				"carga": 0.5, "dano": 0.0, "clipe": "Roll", "ritmo": 1.5, "dur": 0.4, "cor": sombra, "mov": "some",
				"seguir": "laminas_envenenadas"},
			{"id": "laminas_envenenadas", "nome": "Lâminas envenenadas", "tipo": "golpe", "min": 0.0, "max": 2.6, "rec": 3.2,
				"carga": 0.4, "dano": 0.8, "clipe": "u2/Sword_Regular_A", "ritmo": 1.3, "toques": [0.18, 0.48], "dur": 0.85,
				"alcance": 2.6, "angulo": 1.1, "cor": veneno, "mov": "gira_meio", "efeito": {"veneno": 0.5}},
		]}
	_cache["elfo_arcanista"] = {"nome": "Elfo Negro Arcanista", "corpo": "humano", "pecas": _elfo(ELFO_M, RANGER_M),
		"arma": "cajado", "altura": 1.0, "raio": 0.42, "alto": 1.8, "vida": 1.4, "dano": 1.15, "vel": 5.8, "papel": "longe",
		"dist": [6.0, 13.0], "magico": true, "xp": 1.6, "cor": sombra, "golpes": [
			{"id": "cristal_sombrio", "nome": "Cristal sombrio", "tipo": "tiro", "min": 3.0, "max": 16.0, "rec": 2.8, "carga": 0.55,
				"dano": 1.0, "clipe": "Spell_Simple_Shoot", "ritmo": 1.0, "dur": 0.55, "vel": 19.0, "projetil": "cristal",
				"cor": sombra, "mira": true, "mov": "inclina"},
			{"id": "domo_escuridao", "nome": "Domo de escuridão", "tipo": "zona", "min": 2.0, "max": 12.0, "rec": 10.0,
				"carga": 0.85, "dano": 0.18, "clipe": "Spell_Simple_Enter", "clipe_carga": "u2/Idle_Rail_Call", "ritmo": 1.0,
				"dur": 0.8, "raio": 4.0, "visual": "domo", "cor": sombra, "persiste": 5.0, "mov": "levita",
				"efeito": {"lento": 1.0, "cegueira": 1.0}},
		]}

	# ---------------------------------------------------------------- terras dos ogros
	_cache["ogro_esmagador"] = {"nome": "Ogro Esmagador", "corpo": "humano", "pecas": [[OGROS + "ogro_esmagador.glb", {}]],
		"arma": "clava", "altura": 1.75, "raio": 0.85, "alto": 3.2, "vida": 4.2, "dano": 1.4, "vel": 4.2, "papel": "tanque",
		"dist": [2.0, 4.0], "magico": false, "xp": 2.5, "cor": Color("#d98e4a"), "pesado": 0.55, "percepcao": 16.0, "golpes": [
			{"id": "clava_sismica", "nome": "Clava sísmica", "tipo": "linha", "min": 0.0, "max": 8.0, "rec": 5.0, "carga": 0.95,
				"dano": 1.25, "clipe": "u2/Sword_Heavy_Combo", "ritmo": 0.9, "toques": [0.45], "dur": 1.2, "alcance": 10.0,
				"largura": 2.2, "visual": "pedras", "mov": "tomba"},
			{"id": "investida_cega", "nome": "Investida cega", "tipo": "investida", "min": 5.0, "max": 15.0, "rec": 8.0,
				"carga": 0.95, "dano": 1.5, "clipe": "u2/Shield_Dash", "ritmo": 0.8, "dur": 1.1, "vel": 12.5, "tonto": 2.2,
				"mov": "cabecada"},
		]}
	_cache["ogro_arremessador"] = {"nome": "Ogro Arremessador", "corpo": "humano", "pecas": [[OGROS + "ogro_arremessador.glb", {}]],
		"arma": "", "altura": 1.6, "raio": 0.8, "alto": 3.0, "vida": 3.4, "dano": 1.35, "vel": 4.0, "papel": "longe",
		"dist": [6.0, 15.0], "magico": false, "xp": 2.5, "cor": Color("#d98e4a"), "pesado": 0.55, "percepcao": 18.0, "golpes": [
			{"id": "arremesso_pedregulho", "nome": "Arremesso de pedregulho", "tipo": "arremesso", "min": 4.5, "max": 18.0,
				"rec": 4.2, "carga": 0.95, "dano": 1.3, "clipe": "u2/OverhandThrow", "ritmo": 1.0, "dur": 0.9, "voo": 0.85,
				"raio": 2.8, "projetil": "pedra", "cor": Color("#c9a064"), "mov": "gira_meio"},
			{"id": "pisao_repulsao", "nome": "Pisão", "tipo": "area", "min": 0.0, "max": 3.4, "rec": 5.5, "carga": 0.65,
				"dano": 0.9, "clipe": "u2/NinjaJump_Land", "ritmo": 0.9, "dur": 0.8, "raio": 4.0, "mov": "pisa",
				"cor": Color("#c9a064"), "efeito": {"empurra": 13.0}},
		]}

	# ---------------------------------------------------------------- terra do fogo
	_cache["salamandra"] = {"nome": "Salamandra de Brasa", "corpo": "criatura", "arquivo": SAPO, "altura": 1.7,
		"tinta": Color(2.8, 0.5, 0.18),
		"clipes": {"Idle": "Frog_Idle", "Walk": "Frog_Jump", "Gallop": "Frog_Jump", "Death": "Frog_Death",
			"Idle_HitReact_Left": "Frog_Idle", "Idle_HitReact_Right": "Frog_Idle"},
		"repete": ["Frog_Idle", "Frog_Jump"], "raio": 1.25, "alto": 2.4, "vida": 2.6, "dano": 1.15, "vel": 5.4, "papel": "agil",
		"dist": [3.0, 7.0], "magico": true, "xp": 2.2, "cor": fogo, "percepcao": 16.0, "golpes": [
			{"id": "salto_brasa", "nome": "Salto em brasa", "tipo": "salto", "min": 2.0, "max": 9.0, "rec": 5.5, "carga": 0.65,
				"dano": 1.2, "clipe": "Frog_Jump", "ritmo": 1.1, "dur": 0.7, "raio": 3.2, "arco": 3.2, "cor": fogo, "mov": "agacha"},
			{"id": "cuspe_lava", "nome": "Cuspe de lava", "tipo": "arremesso", "min": 3.5, "max": 13.0, "rec": 5.0, "carga": 0.6,
				"dano": 0.8, "clipe": "Frog_Attack", "ritmo": 0.8, "dur": 0.8, "voo": 0.6, "raio": 2.2, "projetil": "bola",
				"cor": fogo, "mov": "empina", "zona": {"dura": 5.0, "dano": 0.25}},
			{"id": "lingua_brasa", "nome": "Língua em brasa", "tipo": "lingua", "min": 3.0, "max": 10.0, "rec": 7.0, "carga": 0.55,
				"dano": 0.9, "clipe": "Frog_Attack", "ritmo": 1.3, "dur": 0.7, "mov": "recua", "cor": fogo},
		]}
	_cache["cultista"] = {"nome": "Cultista das Chamas", "corpo": "humano",
		"pecas": [[RANGER_M, {"sem": ["Pauldron"], "tinta": Color(0.62, 0.08, 0.05)}], [CABECA, {}]],
		"arma": "cajado", "altura": 1.03, "raio": 0.42, "alto": 1.85, "vida": 1.8, "dano": 1.2, "vel": 5.4, "papel": "longe",
		"dist": [7.0, 13.0], "magico": true, "xp": 2.0, "cor": fogo, "percepcao": 18.0, "golpes": [
			{"id": "bola_de_fogo", "nome": "Bola de fogo", "tipo": "tiro", "min": 3.0, "max": 18.0, "rec": 2.6, "carga": 0.6,
				"dano": 1.05, "clipe": "Spell_Simple_Shoot", "ritmo": 0.95, "dur": 0.55, "vel": 17.0, "projetil": "cristal",
				"cor": fogo, "mira": true, "mov": "inclina"},
			{"id": "circulo_de_chamas", "nome": "Círculo de chamas", "tipo": "zona", "min": 2.0, "max": 14.0, "rec": 8.0,
				"carga": 0.9, "dano": 0.5, "clipe": "Spell_Simple_Enter", "clipe_carga": "u2/Idle_Rail_Call", "ritmo": 1.0,
				"dur": 0.8, "raio": 3.0, "cor": fogo, "persiste": 4.0, "mov": "levita"},
			{"id": "explosao_cinzas", "nome": "Explosão de cinzas", "tipo": "area", "min": 0.0, "max": 4.0, "rec": 7.0,
				"carga": 0.6, "dano": 0.8, "clipe": "u2/OverhandThrow", "ritmo": 1.2, "dur": 0.7, "raio": 4.2, "cor": fogo,
				"mov": "gira", "efeito": {"empurra": 12.0}},
		]}
	_cache["brasa_bruto"] = {"nome": "Brutamontes de Brasa", "corpo": "humano", "pecas": [[OGROS + "brutamontes.glb", {}]],
		"arma": "clava", "altura": 1.55, "raio": 0.75, "alto": 2.9, "vida": 4.4, "dano": 1.4, "vel": 4.6, "papel": "tanque",
		"dist": [2.0, 3.6], "magico": false, "xp": 2.8, "cor": fogo, "pesado": 0.55, "percepcao": 17.0, "golpes": [
			{"id": "pancada_ardente", "nome": "Pancada ardente", "tipo": "golpe", "min": 0.0, "max": 3.8, "rec": 3.2,
				"carga": 0.65, "dano": 1.15, "clipe": "u2/Sword_Regular_C", "ritmo": 1.0, "toques": [0.6], "dur": 1.2,
				"alcance": 4.0, "angulo": 0.9, "mov": "tomba", "cor": fogo},
			{"id": "investida_ardente", "nome": "Investida ardente", "tipo": "investida", "min": 5.0, "max": 15.0, "rec": 8.0,
				"carga": 0.9, "dano": 1.4, "clipe": "u2/Shield_Dash", "ritmo": 0.85, "dur": 1.0, "vel": 13.0, "tonto": 1.8,
				"mov": "cabecada", "cor": fogo},
			{"id": "tremor_de_brasa", "nome": "Tremor de brasa", "tipo": "area", "min": 0.0, "max": 4.5, "rec": 7.0,
				"carga": 0.85, "dano": 0.9, "clipe": "u2/NinjaJump_Land", "ritmo": 0.8, "dur": 0.9, "raio": 5.0, "mov": "pisa",
				"cor": fogo, "efeito": {"empurra": 9.0}},
		]}

	# ---------------------------------------------------------------- dragões
	_cache["dragao_fogo"] = _dragao("Dragão do Fogo", 32, [Color(0.55, 0.07, 0.03), Color(0.24, 0.03, 0.02), Color(1.0, 0.5, 0.08)], fogo, [
		{"id": "sopro_chamas", "nome": "Sopro de chamas", "tipo": "cone", "min": 2.0, "max": 12.0, "rec": 6.0, "carga": 1.0,
			"dano": 0.3, "clipe": "Dragon_Attack", "ritmo": 0.45, "dur": 1.7, "alcance": 13.0, "angulo": 0.55, "cor": fogo,
			"varre": 0.9, "mov": "sopro", "chao": {"dura": 4.0, "dano": 0.18}},
		{"id": "golpe_cauda", "nome": "Golpe de cauda", "tipo": "area", "min": 0.0, "max": 5.5, "rec": 4.5, "carga": 0.65,
			"dano": 1.1, "clipe": "Dragon_Attack2", "ritmo": 0.8, "dur": 0.9, "raio": 6.0, "cor": fogo, "mov": "volta",
			"efeito": {"empurra": 11.0}},
		{"id": "chuva_brasas", "nome": "Chuva de brasas", "tipo": "chuva", "min": 0.0, "max": 20.0, "rec": 12.0, "carga": 0.9,
			"dano": 0.7, "clipe": "Dragon_Attack", "ritmo": 0.3, "dur": 1.6, "raio": 2.2, "quantas": 7, "cor": fogo,
			"mov": "empina", "zona": {"dura": 5.0, "dano": 0.2}},
	])
	# o dragão grande, na cratera do vulcão
	var ignarok := _dragao("Ignarok, o Devorador de Cinzas", 45, [Color(0.34, 0.03, 0.02), Color(0.12, 0.02, 0.02), Color(1.0, 0.36, 0.02)], fogo, [
		{"id": "inferno", "nome": "Sopro do inferno", "tipo": "cone", "min": 4.0, "max": 24.0, "rec": 7.0, "carga": 1.3,
			"dano": 0.32, "clipe": "Dragon_Attack", "ritmo": 0.35, "dur": 2.4, "alcance": 26.0, "angulo": 0.5, "cor": fogo,
			"varre": 1.2, "mov": "sopro", "chao": {"dura": 5.0, "dano": 0.18}},
		{"id": "cauda_de_obsidiana", "nome": "Cauda de obsidiana", "tipo": "area", "min": 0.0, "max": 10.0, "rec": 5.0,
			"carga": 0.9, "dano": 1.2, "clipe": "Dragon_Attack2", "ritmo": 0.65, "dur": 1.1, "raio": 11.5, "cor": fogo,
			"mov": "volta", "efeito": {"empurra": 18.0}},
		{"id": "chuva_de_meteoros", "nome": "Chuva de meteoros", "tipo": "chuva", "min": 0.0, "max": 45.0, "rec": 14.0,
			"carga": 1.2, "dano": 0.75, "clipe": "Dragon_Attack", "ritmo": 0.25, "dur": 2.9, "raio": 3.0, "quantas": 15,
			"cor": fogo, "mov": "empina", "zona": {"dura": 5.0, "dano": 0.2}},
		{"id": "mergulho", "nome": "Mergulho", "tipo": "investida", "min": 12.0, "max": 36.0, "rec": 11.0, "carga": 1.1,
			"dano": 1.5, "clipe": "Dragon_Flying", "ritmo": 1.6, "dur": 1.2, "vel": 22.0, "tonto": 1.4, "mov": "rasante", "cor": fogo},
		{"id": "rugido_das_cinzas", "nome": "Rugido das cinzas", "tipo": "area", "min": 0.0, "max": 18.0, "rec": 18.0,
			"carga": 1.2, "dano": 0.5, "clipe": "Dragon_Attack2", "ritmo": 0.4, "dur": 1.4, "raio": 19.0, "cor": Color("#ffd27a"),
			"mov": "treme", "efeito": {"lento": 2.5, "empurra": 10.0}},
	])
	ignarok["altura"] = 3.5
	ignarok["raio"] = 3.4
	ignarok["alto"] = 11.5
	ignarok["voa"] = 1.2
	ignarok["vida"] = 20.0
	ignarok["dano"] = 1.35
	ignarok["vel"] = 5.2
	ignarok["pesado"] = 0.93
	ignarok["xp"] = 22.0
	ignarok["percepcao"] = 42.0
	ignarok["dist"] = [7.0, 18.0]
	for g: Dictionary in ignarok["golpes"]:
		if g["id"] == "mordida_dragao":
			g["alcance"] = 10.0
			g["max"] = 9.0
	_cache["ignarok"] = ignarok

	_cache["dragao_gelo"] = _dragao("Dragão do Gelo", 34, [Color(0.16, 0.45, 0.8), Color(0.08, 0.22, 0.5), Color(0.75, 0.92, 1.0)], gelo, [
		{"id": "sopro_nevasca", "nome": "Sopro de nevasca", "tipo": "cone", "min": 2.0, "max": 12.0, "rec": 6.0, "carga": 1.0,
			"dano": 0.26, "clipe": "Dragon_Attack", "ritmo": 0.4, "dur": 1.8, "alcance": 12.0, "angulo": 0.6, "cor": gelo,
			"mov": "sopro_baixo", "efeito": {"lento": 3.0}},
		{"id": "estalactites_gelo", "nome": "Estalactites", "tipo": "chuva", "min": 0.0, "max": 22.0, "rec": 9.0, "carga": 0.9,
			"dano": 0.9, "clipe": "Dragon_Attack2", "ritmo": 0.4, "dur": 1.4, "raio": 1.8, "quantas": 8, "cor": gelo,
			"visual": "estalactite", "mov": "bate_asas"},
	])
	_cache["dragao_raio"] = _dragao("Dragão do Raio", 36, [Color(0.55, 0.4, 0.04), Color(0.16, 0.1, 0.22), Color(1.0, 0.95, 0.5)], raio, [
		{"id": "relampago_linha", "nome": "Relâmpago", "tipo": "linha", "min": 2.0, "max": 18.0, "rec": 5.0, "carga": 0.85,
			"dano": 1.2, "clipe": "Dragon_Attack", "ritmo": 1.4, "toques": [0.15], "dur": 0.6, "alcance": 22.0, "largura": 1.8,
			"visual": "raio", "cor": raio, "mov": "recua"},
		{"id": "rasante_eletrico", "nome": "Rasante elétrico", "tipo": "investida", "min": 5.0, "max": 18.0, "rec": 9.0,
			"carga": 1.0, "dano": 1.2, "clipe": "Dragon_Flying", "ritmo": 2.6, "dur": 1.0, "vel": 19.0, "cor": raio,
			"trilha": {"dura": 3.5, "dano": 0.2}, "mov": "rasante"},
	])
	_cache["dragao_veneno"] = _dragao("Dragão do Veneno", 38, [Color(0.1, 0.34, 0.07), Color(0.05, 0.16, 0.05), Color(0.62, 0.9, 0.15)], veneno, [
		{"id": "baforada_acida", "nome": "Baforada ácida", "tipo": "cone", "min": 2.0, "max": 11.0, "rec": 6.0, "carga": 1.0,
			"dano": 0.24, "clipe": "Dragon_Attack2", "ritmo": 0.45, "dur": 1.7, "alcance": 11.0, "angulo": 0.7, "cor": veneno,
			"mov": "sopro", "efeito": {"veneno": 0.35, "vulneravel": 4.0}},
		{"id": "pocas_toxicas", "nome": "Poças tóxicas", "tipo": "chuva", "min": 0.0, "max": 22.0, "rec": 10.0, "carga": 0.9,
			"dano": 0.4, "clipe": "Dragon_Attack", "ritmo": 0.35, "dur": 1.4, "raio": 2.4, "quantas": 6, "cor": veneno,
			"mov": "treme", "zona": {"dura": 7.0, "dano": 0.2}},
	])
