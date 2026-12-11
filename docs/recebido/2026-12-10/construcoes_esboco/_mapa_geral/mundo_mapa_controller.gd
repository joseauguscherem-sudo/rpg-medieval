extends Node3D
class_name MundoMapaController

@export var distancia_ativacao_detalhe: float = 160.0
@export var jogador_path: NodePath

var regioes: Dictionary = {
	"oakhaven": {"nome": "Oakhaven", "tipo": "Cidade Inicial (Viking)", "pos_2d": Vector2(0.50, 0.88), "cor": Color(0.85, 0.65, 0.30)},
	"ironford": {"nome": "Ironford", "tipo": "Fortaleza / Castelo", "pos_2d": Vector2(0.18, 0.58), "cor": Color(0.65, 0.68, 0.72)},
	"mistwatch": {"nome": "Mistwatch", "tipo": "Cidade sobre as Aguas", "pos_2d": Vector2(0.84, 0.62), "cor": Color(0.35, 0.75, 0.85)},
	"floresta_lobos": {"nome": "Wolfwood & Den", "tipo": "Floresta Central e Caverna", "pos_2d": Vector2(0.50, 0.68), "cor": Color(0.28, 0.52, 0.25)},
	"mata_funda_norte": {"nome": "Highspire Pines", "tipo": "Floresta Norte", "pos_2d": Vector2(0.45, 0.36), "cor": Color(0.18, 0.42, 0.22)},
	"lago_e_pantano": {"nome": "Mirror Lake & Mirefen", "tipo": "Lago e Pantano Leste", "pos_2d": Vector2(0.72, 0.52), "cor": Color(0.36, 0.50, 0.30)},
	"bandidos": {"nome": "Redfang Camp", "tipo": "Acampamento de Bandidos", "pos_2d": Vector2(0.28, 0.45), "cor": Color(0.75, 0.28, 0.22)},
	"elfos_negros": {"nome": "Umbral Spires", "tipo": "Dominio dos Elfos Negros", "pos_2d": Vector2(0.78, 0.24), "cor": Color(0.48, 0.25, 0.75)},
	"ogros": {"nome": "Skullcrag Wastes", "tipo": "Terras dos Ogros", "pos_2d": Vector2(0.62, 0.24), "cor": Color(0.68, 0.45, 0.24)},
	"montanhas_anoes": {"nome": "Stonehelm Peaks", "tipo": "Montanhas e Anoes", "pos_2d": Vector2(0.22, 0.24), "cor": Color(0.58, 0.58, 0.62)},
	"dragoes": {"nome": "Cindermaw Hollow", "tipo": "Caverna e Ruinas dos Dragoes", "pos_2d": Vector2(0.50, 0.12), "cor": Color(0.85, 0.35, 0.18)},
	"terrenos_base_1": {"nome": "Charter Plot - South Vale", "tipo": "Terreno Compravel (Base)", "pos_2d": Vector2(0.66, 0.78), "cor": Color(0.30, 0.78, 0.45)},
	"terrenos_base_2": {"nome": "Charter Plot - East Ridge", "tipo": "Terreno Compravel (Base)", "pos_2d": Vector2(0.86, 0.40), "cor": Color(0.30, 0.78, 0.45)},
	"terrenos_base_3": {"nome": "Charter Plot - West Hollow", "tipo": "Terreno Compravel (Base)", "pos_2d": Vector2(0.14, 0.40), "cor": Color(0.30, 0.78, 0.45)},
}

func _process(_delta: float) -> void:
	var jogador := get_node_or_null(jogador_path) as Node3D
	if jogador == null:
		return
	for filho in get_children():
		if filho is Node3D:
			var dist := filho.global_position.distance_to(jogador.global_position)
			if filho.has_method("set_detalhe_ativo"):
				filho.call("set_detalhe_ativo", dist <= distancia_ativacao_detalhe)
