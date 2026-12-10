class_name PoseArmas
extends SkeletonModifier3D
## Mantém a arma na mão direita e anima ombro, cotovelo e tronco por cima da locomoção.

var arma := ""
var estilo := ""
var tempo := 0.0
var guarda := 0.0
var _peso_guarda := 0.0
var ativa := true
var empunhadura: Node3D


func iniciar(tipo: String) -> void:
	estilo = tipo
	tempo = 0.0


func _process_modification_with_delta(delta: float) -> void:
	if arma.is_empty() or arma == "arco" or not is_instance_valid(empunhadura):
		return
	var sk := get_skeleton()
	tempo += delta
	empunhadura.visible = ativa
	if not ativa:
		return
	var superior := Vector3(-0.32, -0.92, 0.05)
	var inferior := Vector3(-0.12, -0.55, 0.78)
	var lamina := Vector3(-0.10, -0.25, 0.96)
	var tronco := 0.0
	match arma:
		"espada":
			_peso_guarda = move_toward(_peso_guarda, 1.0 if guarda > 0.0 else 0.0, delta * 11.0)
			if not estilo.is_empty():
				var duracao := 0.43 if estilo == "corte" or estilo == "reves" else 0.64
				var inicio := 0.12 if duracao < 0.5 else (0.28 if estilo == "ruptura" else 0.21)
				var preparo := Vector3(-0.88, -0.18, -0.4)
				var fim := Vector3(0.71, -0.21, 0.66)
				if estilo == "reves":
					preparo = Vector3(0.65, 0.35, 0.67)
					fim = Vector3(-0.90, -0.18, 0.38)
				elif estilo == "investida":
					preparo = Vector3(-0.38, -0.14, 0.18)
					fim = Vector3(-0.04, 0.08, 1.0)
				elif estilo == "giro":
					preparo = Vector3(-0.78, -0.18, -0.44)
					fim = Vector3(-1.0, 0.08, 0.05)
				elif estilo == "pesado" or estilo == "ruptura":
					preparo = Vector3(-0.40, 0.88, -0.25)
					fim = Vector3(-0.10, -0.72, 0.68)
				var arco := _fase(preparo, fim, lamina, inicio, duracao)
				superior = superior.lerp(arco, 0.68)
				inferior = arco
				lamina = arco
				tronco = 0.35 * arco.x
			if _peso_guarda > 0.0:
				var mistura := smoothstep(0.0, 1.0, _peso_guarda)
				superior = superior.lerp(Vector3(-0.25, -0.54, 0.8), mistura)
				inferior = inferior.lerp(Vector3(0.50, 0.72, 0.58), mistura)
				lamina = lamina.lerp(Vector3(0.88, 0.58, 0.0), mistura)
		"adaga":
			lamina = Vector3(-0.13, -0.75, 0.65)
			if not estilo.is_empty():
				var fim := Vector3(-0.03, -0.08, 1.0) if estilo in ["estocada", "emboscada"] else Vector3(0.58, -0.33, 0.74)
				var golpe := _fase(Vector3(-0.68, -0.22, -0.62), fim, inferior, 0.055, 0.27)
				superior = superior.lerp(golpe, 0.49)
				inferior = golpe
				lamina = golpe
		"cajado":
			lamina = Vector3(-0.10, 1.0, 0.10)
			superior = Vector3(-0.26, -0.95, 0.17)
			inferior = Vector3(0.24, -0.02, 0.97)
			if not estilo.is_empty():
				var d := 0.57 if estilo == "tempestade" else 0.42
				var gesto := _fase(Vector3(-0.45, 0.79, -0.21), Vector3(0.0, 0.28, 1.0), lamina, 0.14, d)
				superior = superior.lerp(gesto, 0.6)
				inferior = inferior.lerp(gesto, 0.8)
				lamina = gesto
				_apontar(sk, "upperarm_l", "lowerarm_l", Vector3(0.46, -0.67, 0.55))
				_apontar(sk, "lowerarm_l", "hand_l", Vector3(-0.34, 0.39, 0.83))
	var meio := sk.find_bone("spine_02")
	var base_tronco := sk.get_bone_global_pose(meio).basis
	_aplicar(sk, meio, Basis(Vector3.UP, tronco) * base_tronco)
	_apontar(sk, "upperarm_r", "lowerarm_r", superior)
	_apontar(sk, "lowerarm_r", "hand_r", inferior)
	var mao := sk.get_bone_global_pose(sk.find_bone("hand_r")).origin
	var orientacao := Basis(Quaternion(Vector3.UP, lamina.normalized()))
	empunhadura.global_transform = sk.global_transform * Transform3D(orientacao, mao + inferior.normalized() * 0.034)


func _fase(preparo: Vector3, impacto: Vector3, repouso: Vector3, t_impacto: float, duracao: float) -> Vector3:
	if tempo >= duracao:
		estilo = ""
		return repouso
	if tempo < t_impacto * 0.50:
		return repouso.lerp(preparo, smoothstep(0.0, t_impacto * 0.50, tempo))
	if tempo < t_impacto:
		return preparo.lerp(impacto, smoothstep(t_impacto * 0.50, t_impacto, tempo))
	return impacto.lerp(repouso, smoothstep(t_impacto, duracao, tempo))


func _apontar(sk: Skeleton3D, nome: String, filho: String, direcao: Vector3) -> void:
	var i := sk.find_bone(nome)
	var global := sk.get_bone_global_pose(i)
	var atual := (sk.get_bone_global_pose(sk.find_bone(filho)).origin - global.origin).normalized()
	_aplicar(sk, i, Basis(Quaternion(atual, direcao.normalized())) * global.basis)


func _aplicar(sk: Skeleton3D, osso: int, base_global: Basis) -> void:
	var pai := sk.get_bone_parent(osso)
	var base_pai := sk.get_bone_global_pose(pai).basis.orthonormalized()
	sk.set_bone_pose_rotation(osso, (base_pai.inverse() * base_global.orthonormalized()).get_rotation_quaternion())
