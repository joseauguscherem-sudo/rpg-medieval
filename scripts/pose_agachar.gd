class_name PoseAgachar
extends SkeletonModifier3D
## Abaixa o quadril e dobra joelho e tornozelo sem interromper a locomoção dos braços.

var agachado := false
var andando := false
var _mistura := 0.0
var _fase := 0.0


func _process_modification_with_delta(delta: float) -> void:
	_mistura = move_toward(_mistura, 1.0 if agachado else 0.0, delta * 8.0)
	if _mistura <= 0.0:
		return
	_fase += delta * (7.0 if andando else 0.0)
	var sk := get_skeleton()
	var quadril := sk.find_bone("pelvis")
	var pai := sk.get_bone_parent(quadril)
	var base := sk.get_bone_global_pose(pai).basis.orthonormalized()
	sk.set_bone_pose_position(quadril, sk.get_bone_pose_position(quadril) - base.inverse() * Vector3.UP * 0.36 * _mistura)
	for lado in ["l", "r"]:
		var passo := sin(_fase + (PI if lado == "l" else 0.0)) * (0.30 if andando else 0.0)
		var lateral := 0.16 if lado == "l" else -0.16
		_apontar(sk, "thigh_" + lado, "calf_" + lado, Vector3(lateral, -0.66, 0.7 + passo))
		_apontar(sk, "calf_" + lado, "foot_" + lado, Vector3(0, -0.68, -0.72 + passo))
		_apontar(sk, "foot_" + lado, "ball_" + lado, Vector3(0, -0.08, 1.0))


func _apontar(sk: Skeleton3D, nome: String, filho: String, direcao: Vector3) -> void:
	var osso := sk.find_bone(nome)
	var ponta := sk.find_bone(filho)
	if osso < 0 or ponta < 0:
		return
	var atual := sk.get_bone_global_pose(osso)
	var reta := (sk.get_bone_global_pose(ponta).origin - atual.origin).normalized()
	var giro := Quaternion.IDENTITY.slerp(Quaternion(reta, direcao.normalized()), _mistura)
	var pai := sk.get_bone_global_pose(sk.get_bone_parent(osso)).basis.orthonormalized()
	sk.set_bone_pose_rotation(osso, (pai.inverse() * Basis(giro) * atual.basis.orthonormalized()).get_rotation_quaternion())
