extends Node3D
class_name CidadeOakhavenViking

# Construcao / Area: Oakhaven - Vila Viking
# Estilo: Madeira escura, telhado inclinado, doca e palicada
# Camada de colisao: 1

@export var detalhes_visuais_path: NodePath = "DetalhesVisuais"

var partes_construidas: Array[String] = [
	"layout_vila_viking",
	"praca_central_fogueira",
	"rotas_internas"
]

func _ready() -> void:
	for nome_no in ["EstruturaPrincipal", "Colisoes", "DetalhesVisuais"]:
		if not has_node(nome_no):
			var n := Node3D.new()
			n.name = nome_no
			add_child(n)
	var colisoes := get_node("Colisoes")
	if colisoes.get_child_count() == 0:
		var corpo := StaticBody3D.new()
		corpo.name = "ColisaoBase_CidadeOakhavenViking"
		corpo.collision_layer = 1
		corpo.collision_mask = 0
		var forma := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(8.0, 4.0, 8.0)
		forma.shape = box
		corpo.add_child(forma)
		colisoes.add_child(corpo)

func set_detalhe_ativo(ativo: bool) -> void:
	var det := get_node_or_null(detalhes_visuais_path) as Node3D
	if det != null:
		det.visible = ativo
