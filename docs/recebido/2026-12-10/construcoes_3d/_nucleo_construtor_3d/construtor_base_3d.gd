extends Node3D
class_name ConstrutorBase3D

# Construtor 3D real para Godot 4.7.2:
# Gera geometria 3D visivel e distinta (paredes, telhados, torres, muralhas, pontes, cavernas,
# arvores, barcos, tendas, fogueiras) com materiais PBR leves e colisoes ajustadas as medidas reais.

static var _cache_materiais: Dictionary = {}

static func obter_material(chave: String, cor: Color, rugosidade: float = 0.85, metalico: float = 0.0, emissao: Color = Color.BLACK, energia_emissao: float = 0.0) -> StandardMaterial3D:
	if _cache_materiais.has(chave):
		return _cache_materiais[chave]
	var mat := StandardMaterial3D.new()
	mat.albedo_color = cor
	mat.roughness = rugosidade
	mat.metallic = metalico
	if energia_emissao > 0.0:
		mat.emission_enabled = true
		mat.emission = emissao
		mat.emission_energy_multiplier = energia_emissao
	_cache_materiais[chave] = mat
	return mat

static func criar_bloco(pai: Node3D, nome: String, tamanho: Vector3, pos: Vector3, rot_graus: Vector3, mat: Material, com_colisao: bool = true, layer: int = 1) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nome
	var box := BoxMesh.new()
	box.size = tamanho
	mi.mesh = box
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_graus
	pai.add_child(mi)
	if com_colisao:
		_anexar_colisao_box(mi, tamanho, layer)
	return mi

static func criar_cilindro(pai: Node3D, nome: String, raio_topo: float, raio_base: float, altura: float, pos: Vector3, rot_graus: Vector3, mat: Material, lados: int = 12, com_colisao: bool = true, layer: int = 1) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nome
	var cyl := CylinderMesh.new()
	cyl.top_radius = raio_topo
	cyl.bottom_radius = raio_base
	cyl.height = altura
	cyl.radial_segments = lados
	mi.mesh = cyl
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_graus
	pai.add_child(mi)
	if com_colisao:
		var sb := StaticBody3D.new()
		sb.collision_layer = layer
		sb.collision_mask = 0
		var cs := CollisionShape3D.new()
		var shape := CylinderShape3D.new()
		shape.radius = max(raio_topo, raio_base)
		shape.height = altura
		cs.shape = shape
		sb.add_child(cs)
		mi.add_child(sb)
	return mi

static func criar_telhado_duas_aguas(pai: Node3D, nome: String, largura: float, altura: float, comprimento: float, pos: Vector3, rot_graus: Vector3, mat: Material, com_colisao: bool = true) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nome
	var prism := PrismMesh.new()
	prism.left_to_right = 0.5
	prism.size = Vector3(largura, altura, comprimento)
	mi.mesh = prism
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_graus
	pai.add_child(mi)
	if com_colisao:
		_anexar_colisao_box(mi, Vector3(largura * 0.92, altura * 0.85, comprimento), 1)
	return mi

static func criar_esfera_organica(pai: Node3D, nome: String, raio: float, escala: Vector3, pos: Vector3, mat: Material, com_colisao: bool = false, layer: int = 1) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nome
	var sph := SphereMesh.new()
	sph.radius = raio
	sph.height = raio * 2.0
	sph.radial_segments = 12
	sph.rings = 8
	mi.mesh = sph
	mi.scale = escala
	mi.material_override = mat
	mi.position = pos
	pai.add_child(mi)
	if com_colisao:
		var sb := StaticBody3D.new()
		sb.collision_layer = layer
		sb.collision_mask = 0
		var cs := CollisionShape3D.new()
		var shape := SphereShape3D.new()
		shape.radius = raio * max(escala.x, max(escala.y, escala.z))
		cs.shape = shape
		sb.add_child(cs)
		mi.add_child(sb)
	return mi

static func criar_fogueira(pai: Node3D, nome: String, pos: Vector3) -> Node3D:
	var grupo := Node3D.new()
	grupo.name = nome
	grupo.position = pos
	pai.add_child(grupo)
	var mat_pedra := obter_material("pedra_escura", Color(0.28, 0.27, 0.26), 0.92)
	var mat_lenha := obter_material("madeira_queimada", Color(0.22, 0.14, 0.08), 0.9)
	var mat_fogo := obter_material("chama_fogueira", Color(1.0, 0.45, 0.1), 0.2, 0.0, Color(1.0, 0.42, 0.08), 2.4)
	for i in range(8):
		var ang := (TAU / 8.0) * i
		criar_esfera_organica(grupo, "Pedra_%d" % i, 0.28, Vector3(1.1, 0.7, 1.0), Vector3(cos(ang) * 1.05, 0.18, sin(ang) * 1.05), mat_pedra, false)
	criar_cilindro(grupo, "Lenha1", 0.12, 0.14, 1.4, Vector3(0, 0.25, 0), Vector3(65, 20, 0), mat_lenha, 8, false)
	criar_cilindro(grupo, "Lenha2", 0.12, 0.14, 1.4, Vector3(0, 0.25, 0), Vector3(-65, 110, 0), mat_lenha, 8, false)
	criar_cilindro(grupo, "Chama", 0.05, 0.55, 1.15, Vector3(0, 0.65, 0), Vector3.ZERO, mat_fogo, 10, false)
	return grupo

static func _anexar_colisao_box(mi: MeshInstance3D, tamanho: Vector3, layer: int) -> void:
	var sb := StaticBody3D.new()
	sb.collision_layer = layer
	sb.collision_mask = 0
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = tamanho
	cs.shape = shape
	sb.add_child(cs)
	mi.add_child(sb)
