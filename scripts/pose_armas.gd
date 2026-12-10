class_name PoseArmas
extends SkeletonModifier3D
## Só as posturas paradas: segurar o cajado em pé e a guarda da espada.
## Os golpes são animação de verdade (ver golpes.gd); enquanto um roda, isto sai da frente.

var arma := ""
var guarda := 0.0
var golpeando := false
var ativa := true
## "correndo", "parada" ou "" (a animação já segura a lâmina direito)
var postura := ""
var _peso_lamina := 0.0
var _rumo_lamina := Vector3(-0.15, -0.8, 0.55)
## Eixo da arma (lâmina ou haste) no espaço do osso da mão.
var eixo_na_mao := Vector3.UP
var _peso_guarda := 0.0
var _peso_cajado := 0.0


func _process_modification_with_delta(delta: float) -> void:
	if not ativa:
		return
	var sk := get_skeleton()
	_peso_guarda = move_toward(_peso_guarda, 1.0 if arma == "espada" and guarda > 0.0 else 0.0, delta * 11.0)
	_peso_cajado = move_toward(_peso_cajado, 1.0 if arma == "cajado" and not golpeando else 0.0, delta * 8.0)
	# fora dos golpes a lâmina fica baixa, pra não cortar o rosto nem atravessar o corpo
	var segura := arma in ["espada", "adaga"] and not golpeando and guarda <= 0.0 and postura != ""
	_peso_lamina = move_toward(_peso_lamina, 1.0 if segura else 0.0, delta * 9.0)
	if segura:
		var rumo := Vector3(-0.22, -0.62, -0.75) if postura == "correndo" else Vector3(-0.12, -0.82, 0.55)
		_rumo_lamina = _rumo_lamina.lerp(rumo, minf(1.0, delta * 10.0))
	if _peso_lamina > 0.0:
		_alinhar(sk, _rumo_lamina.normalized(), _peso_lamina)
	if _peso_cajado > 0.0:
		var p := smoothstep(0.0, 1.0, _peso_cajado)
		_apontar(sk, "upperarm_r", "lowerarm_r", Vector3(-0.52, -0.85, 0.06), p)
		_apontar(sk, "lowerarm_r", "hand_r", Vector3(-0.30, -0.12, 0.95), p)
		_alinhar(sk, Vector3(-0.22, 1.0, 0.12), p)           # cajado em pé, ao lado do corpo
	if _peso_guarda > 0.0:
		var p := smoothstep(0.0, 1.0, _peso_guarda)
		_apontar(sk, "upperarm_r", "lowerarm_r", Vector3(-0.35, -0.82, 0.45), p)
		_apontar(sk, "lowerarm_r", "hand_r", Vector3(0.62, 0.10, 0.78), p)
		_apontar(sk, "upperarm_l", "lowerarm_l", Vector3(0.35, -0.75, 0.56), p)
		_apontar(sk, "lowerarm_l", "hand_l", Vector3(-0.55, 0.25, 0.80), p)
		_alinhar(sk, Vector3(0.78, 0.62, 0.05), p)           # lâmina atravessada na frente do peito


## Torce a mão até o eixo da arma apontar na direção pedida (espaço do esqueleto).
func _alinhar(sk: Skeleton3D, direcao: Vector3, peso: float) -> void:
	var i := sk.find_bone("hand_r")
	var pose := sk.get_bone_global_pose(i)
	var atual := (pose.basis.orthonormalized() * eixo_na_mao).normalized()
	var giro := Quaternion.IDENTITY.slerp(Quaternion(atual, direcao.normalized()), peso)
	var base_pai := sk.get_bone_global_pose(sk.get_bone_parent(i)).basis.orthonormalized()
	sk.set_bone_pose_rotation(i, (base_pai.inverse() * (Basis(giro) * pose.basis).orthonormalized()).get_rotation_quaternion())


func _apontar(sk: Skeleton3D, nome: String, filho: String, direcao: Vector3, peso: float) -> void:
	var i := sk.find_bone(nome)
	var pose := sk.get_bone_global_pose(i)
	var atual := (sk.get_bone_global_pose(sk.find_bone(filho)).origin - pose.origin).normalized()
	var giro := Quaternion.IDENTITY.slerp(Quaternion(atual, direcao.normalized()), peso)
	var base_pai := sk.get_bone_global_pose(sk.get_bone_parent(i)).basis.orthonormalized()
	sk.set_bone_pose_rotation(i, (base_pai.inverse() * (Basis(giro) * pose.basis).orthonormalized()).get_rotation_quaternion())
