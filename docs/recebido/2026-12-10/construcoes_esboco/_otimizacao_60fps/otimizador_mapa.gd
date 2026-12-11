extends Node
class_name OtimizadorMapa

static func criar_multimesh_disperso(malha: Mesh, material: Material, transforms: Array[Transform3D], layer_colisao: int = 2, forma_colisao: Shape3D = null) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = malha
	mm.instance_count = transforms.size()
	for i in range(transforms.size()):
		mm.set_instance_transform(i, transforms[i])
	var inst := MultiMeshInstance3D.new()
	inst.multimesh = mm
	if material != null:
		inst.material_override = material
	if forma_colisao != null and layer_colisao > 0:
		for t in transforms:
			var sb := StaticBody3D.new()
			sb.collision_layer = layer_colisao
			sb.collision_mask = 0
			sb.transform = t
			var cs := CollisionShape3D.new()
			cs.shape = forma_colisao
			sb.add_child(cs)
			inst.add_child(sb)
	return inst
