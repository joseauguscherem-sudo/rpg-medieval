class_name PoseCorcunda
extends SkeletonModifier3D
## Curva o tronco pra frente por cima da animação, mantendo o focinho apontado pra presa.

const CURVAS := [["spine_01", 0.12], ["spine_02", 0.20], ["spine_03", 0.18], ["neck_01", -0.14], ["Head", -0.30]]
## osso → quanto engrossa (o comprimento não muda)
const GROSSURA := {"spine_03": 1.22, "neck_01": 0.9, "upperarm_l": 1.3, "upperarm_r": 1.3,
	"thigh_l": 1.28, "thigh_r": 1.28}


func _process_modification_with_delta(_delta: float) -> void:
	var sk := get_skeleton()
	for curva in CURVAS:
		var i := sk.find_bone(curva[0])
		var pose := sk.get_bone_global_pose(i)
		var pai := sk.get_bone_global_pose(sk.get_bone_parent(i)).basis.orthonormalized()
		var novo := Basis(Vector3.RIGHT, curva[1]) * pose.basis.orthonormalized()
		sk.set_bone_pose_rotation(i, (pai.inverse() * novo).get_rotation_quaternion())
	for nome in GROSSURA:
		var g: float = GROSSURA[nome]
		sk.set_bone_pose_scale(sk.find_bone(nome), Vector3(g, 1.0, g))
