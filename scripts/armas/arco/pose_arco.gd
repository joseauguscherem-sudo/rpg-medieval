class_name PoseArco
extends SkeletonModifier3D
## Postura de arqueiro por cima da animação: tronco de lado, braço do arco esticado
## e a outra mão puxando a corda até o rosto. "peso" liga, "puxada" vai de 0 a 1.

var peso := 0.0
var puxada := 0.0
var depois := Callable()          # chamado com os ossos já posicionados


func _process_modification_with_delta(_delta: float) -> void:
	var sk := get_skeleton()
	if sk == null or peso <= 0.01:
		return
	# direções no mundo do modelo: +Z é a frente dele, -X é a direita dele
	_girar(sk, "spine_02", -0.6)
	_girar(sk, "neck_01", 0.6)
	_apontar(sk, "upperarm_l", "lowerarm_l", Vector3(0.12, 0.02, 1.0))
	_apontar(sk, "lowerarm_l", "hand_l", Vector3(-0.04, 0.0, 1.0))
	_apontar(sk, "upperarm_r", "lowerarm_r", Vector3(-0.45, -0.1, 0.9).lerp(Vector3(-1.0, 0.12, -0.45), puxada))
	_apontar(sk, "lowerarm_r", "hand_r", Vector3(0.75, 0.1, 0.65).lerp(Vector3(0.85, 0.22, 0.48), puxada))
	if depois.is_valid():
		depois.call()


func _girar(sk: Skeleton3D, osso: String, angulo: float) -> void:
	var i := sk.find_bone(osso)
	_aplicar(sk, i, Basis(Vector3.UP, angulo * peso) * sk.get_bone_global_pose(i).basis)


## Gira o osso até ele apontar o filho na direção pedida.
func _apontar(sk: Skeleton3D, osso: String, filho: String, direcao: Vector3) -> void:
	var i := sk.find_bone(osso)
	var pose := sk.get_bone_global_pose(i)
	var atual := (sk.get_bone_global_pose(sk.find_bone(filho)).origin - pose.origin).normalized()
	var giro := Quaternion.IDENTITY.slerp(Quaternion(atual, direcao.normalized()), peso)
	_aplicar(sk, i, Basis(giro) * pose.basis)


func _aplicar(sk: Skeleton3D, i: int, base_global: Basis) -> void:
	var pai := sk.get_bone_parent(i)
	var base_pai := sk.get_bone_global_pose(pai).basis.orthonormalized()
	sk.set_bone_pose_rotation(i, (base_pai.inverse() * base_global.orthonormalized()).get_rotation_quaternion())

