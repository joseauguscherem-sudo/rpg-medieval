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
var eixo_na_mao_esquerda := Vector3.UP
## Golpe feito só de pose (magias do cajado, tesoura das adagas) e o instante dele.
var magia := ""
var tempo := 0.0
var _peso_magia := 0.0
var _ultima := ""

## Chaves de cada golpe: [tempo, braço D, antebraço D, braço E, antebraço E, haste, giro, curva].
## Direções no esqueleto: +X é a esquerda de quem conjura, +Z a frente. null = deixa como está.
const MAGIAS := {
	"raio": [    # a mão esquerda dispara, o cajado fica em pé do lado
		[0.0, Vector3(-0.5, -0.86, 0.05), Vector3(-0.3, -0.1, 0.95), Vector3(0.5, -0.4, -0.2), Vector3(0.1, 0.5, 0.6), Vector3(-0.2, 1, 0.1), 0.25, 0.0],
		[0.14, Vector3(-0.6, -0.78, -0.2), Vector3(-0.4, -0.3, 0.8), Vector3(0.2, -0.05, 0.98), Vector3(-0.05, 0.05, 1.0), Vector3(-0.3, 1, 0.0), -0.3, 0.06],
		[0.40, Vector3(-0.52, -0.85, 0.06), Vector3(-0.3, -0.12, 0.95), Vector3(0.35, -0.9, 0.15), Vector3(0.2, -0.5, 0.8), Vector3(-0.2, 1, 0.1), 0.0, 0.0]],
	"raio_ponta": [    # aponta o cajado e dá um peteleco com a ponta pra cima
		[0.0, Vector3(-0.7, -0.6, -0.35), Vector3(-0.3, 0.2, 0.7), Vector3(0.6, -0.7, 0.3), Vector3(0.1, -0.2, 0.95), Vector3(0, 0.9, -0.2), -0.35, 0.0],
		[0.14, Vector3(-0.35, -0.25, 0.9), Vector3(-0.1, 0.05, 1), Vector3(0.8, -0.5, -0.2), Vector3(0.5, -0.4, 0.6), Vector3(0, 0.25, 1), 0.3, 0.08],
		[0.24, Vector3(-0.38, -0.2, 0.9), Vector3(-0.1, 0.35, 0.9), Vector3(0.8, -0.5, -0.2), Vector3(0.5, -0.4, 0.6), Vector3(0, 0.75, 0.65), 0.3, 0.0],
		[0.40, Vector3(-0.52, -0.85, 0.06), Vector3(-0.3, -0.12, 0.95), Vector3(0.35, -0.9, 0.15), Vector3(0.2, -0.5, 0.8), Vector3(-0.2, 1, 0.1), 0.0, 0.0]],
	"raio_varre": [    # varre o cajado de fora pra frente
		[0.0, Vector3(-0.95, 0.1, -0.1), Vector3(-0.9, 0.1, 0.4), Vector3(0.8, -0.1, 0.55), Vector3(0.5, 0.2, 0.85), Vector3(-0.8, 0.6, 0.1), -0.55, 0.0],
		[0.18, Vector3(-0.2, -0.2, 0.96), Vector3(0.1, -0.1, 1), Vector3(0.9, -0.2, -0.3), Vector3(0.8, 0.0, 0.2), Vector3(0.35, 0.3, 0.9), 0.4, 0.1],
		[0.46, Vector3(-0.52, -0.85, 0.06), Vector3(-0.3, -0.12, 0.95), Vector3(0.35, -0.9, 0.15), Vector3(0.2, -0.5, 0.8), Vector3(-0.2, 1, 0.1), 0.0, 0.0]],
	"gelo": [    # ergue com as duas mãos e crava no chão
		[0.0, Vector3(-0.35, -0.3, 0.8), Vector3(0.2, 0.3, 0.9), Vector3(0.35, -0.3, 0.8), Vector3(-0.2, 0.3, 0.9), Vector3(0, 1, 0.1), 0.0, 0.0],
		[0.15, Vector3(-0.35, 0.8, 0.45), Vector3(0.25, 0.95, 0.2), Vector3(0.35, 0.8, 0.45), Vector3(-0.25, 0.95, 0.2), Vector3(0, 1, 0), 0.0, -0.18],
		[0.26, Vector3(-0.25, -0.5, 0.83), Vector3(0.15, -0.1, 1), Vector3(0.25, -0.5, 0.83), Vector3(-0.15, -0.1, 1), Vector3(0, 1, 0.25), 0.0, 0.38],
		[0.55, Vector3(-0.52, -0.85, 0.06), Vector3(-0.3, -0.12, 0.95), Vector3(0.35, -0.9, 0.15), Vector3(0.2, -0.5, 0.8), Vector3(-0.2, 1, 0.1), 0.0, 0.0]],
	"fogo": [    # leva a mão esquerda pra trás e arremessa por cima
		[0.0, Vector3(-0.55, -0.83, 0.1), Vector3(-0.35, -0.1, 0.93), Vector3(0.5, -0.5, 0.2), Vector3(0.0, 0.6, 0.7), Vector3(-0.25, 1, 0.1), 0.2, 0.0],
		[0.20, Vector3(-0.6, -0.7, 0.35), Vector3(-0.3, 0.0, 0.95), Vector3(0.7, 0.55, -0.45), Vector3(-0.1, 0.95, -0.3), Vector3(-0.3, 1, 0.3), 0.62, -0.12],
		[0.31, Vector3(-0.7, -0.6, -0.35), Vector3(-0.5, -0.4, 0.5), Vector3(0.25, 0.15, 0.95), Vector3(0.0, -0.1, 1), Vector3(-0.4, 1, -0.1), -0.42, 0.25],
		[0.40, Vector3(-0.7, -0.6, -0.35), Vector3(-0.5, -0.4, 0.5), Vector3(-0.2, -0.55, 0.8), Vector3(-0.35, -0.6, 0.7), Vector3(-0.4, 1, -0.1), -0.45, 0.28],
		[0.58, Vector3(-0.52, -0.85, 0.06), Vector3(-0.3, -0.12, 0.95), Vector3(0.35, -0.9, 0.15), Vector3(0.2, -0.5, 0.8), Vector3(-0.2, 1, 0.1), 0.0, 0.0]],
	"repulsao": [    # roda o cajado em cima da cabeça e abre os braços
		[0.0, Vector3(-0.3, 0.7, 0.5), Vector3(0.2, 1, 0.2), Vector3(0.9, 0.0, 0.3), Vector3(0.8, 0.2, 0.5), Vector3(1, 0, 0), 0.0, -0.05],
		[0.12, Vector3(-0.25, 0.9, 0.3), Vector3(0.2, 1, 0.1), Vector3(0.95, 0.05, 0.2), Vector3(0.9, 0.2, 0.3), Vector3(0, 0.0, 1), 0.2, -0.1],
		[0.23, Vector3(-0.25, 0.9, 0.3), Vector3(0.2, 1, 0.1), Vector3(0.95, 0.05, 0.2), Vector3(0.9, 0.2, 0.3), Vector3(-1, 0.0, 0.1), -0.2, -0.1],
		[0.36, Vector3(-0.9, -0.3, 0.3), Vector3(-0.8, -0.3, 0.55), Vector3(0.9, -0.3, 0.3), Vector3(0.8, -0.3, 0.55), Vector3(-0.8, 0.4, 0.4), 0.0, 0.32],
		[0.62, Vector3(-0.52, -0.85, 0.06), Vector3(-0.3, -0.12, 0.95), Vector3(0.35, -0.9, 0.15), Vector3(0.2, -0.5, 0.8), Vector3(-0.2, 1, 0.1), 0.0, 0.0]],
	"tempestade": [    # chama o céu com os braços em V e descarrega no alvo
		[0.0, Vector3(-0.5, -0.3, 0.8), Vector3(0.1, 0.3, 0.9), Vector3(0.5, -0.3, 0.8), Vector3(-0.1, 0.3, 0.9), Vector3(0, 1, 0.1), 0.0, 0.05],
		[0.28, Vector3(-0.55, 0.83, 0.1), Vector3(-0.2, 1, 0.1), Vector3(0.55, 0.83, 0.1), Vector3(0.2, 1, 0.1), Vector3(0, 1, 0), 0.0, -0.3],
		[0.48, Vector3(-0.6, 0.8, -0.05), Vector3(-0.3, 1, -0.1), Vector3(0.6, 0.8, -0.05), Vector3(0.3, 1, -0.1), Vector3(0, 1, -0.2), 0.0, -0.36],
		[0.57, Vector3(-0.2, -0.1, 1), Vector3(0.0, -0.1, 1), Vector3(0.2, -0.1, 1), Vector3(0.0, -0.1, 1), Vector3(0, 0.2, 1), 0.0, 0.3],
		[0.90, Vector3(-0.52, -0.85, 0.06), Vector3(-0.3, -0.12, 0.95), Vector3(0.35, -0.9, 0.15), Vector3(0.2, -0.5, 0.8), Vector3(-0.2, 1, 0.1), 0.0, 0.0]],
	"tesoura": [    # as duas lâminas abrem e fecham em X
		[0.0, Vector3(-0.7, 0.0, 0.5), Vector3(-0.4, 0.5, 0.7), Vector3(0.7, 0.0, 0.5), Vector3(0.4, 0.5, 0.7), Vector3(-0.5, 0.8, 0.2), 0.0, -0.05],
		[0.08, Vector3(-0.95, 0.15, 0.1), Vector3(-0.8, 0.5, 0.3), Vector3(0.95, 0.15, 0.1), Vector3(0.8, 0.5, 0.3), Vector3(-0.8, 0.5, 0.2), 0.0, -0.15],
		[0.17, Vector3(-0.15, -0.35, 0.92), Vector3(0.65, -0.15, 0.74), Vector3(0.15, -0.35, 0.92), Vector3(-0.65, -0.15, 0.74), Vector3(0.7, -0.2, 0.7), 0.0, 0.3],
		[0.36, Vector3(-0.4, -0.9, 0.1), Vector3(-0.2, -0.4, 0.9), Vector3(0.4, -0.9, 0.1), Vector3(0.2, -0.4, 0.9), Vector3(-0.2, -0.3, 0.9), 0.0, 0.0]],
}
var _peso_guarda := 0.0
var _peso_cajado := 0.0
## Porta-Escudo: 0..1 do braço do escudo na frente do peito.
var escudo := 0.0
var depois := Callable()          # chamado com os ossos já posicionados


func _process_modification_with_delta(delta: float) -> void:
	if not ativa:
		if depois.is_valid():
			depois.call()
		return
	var sk := get_skeleton()
	if magia != "":
		_ultima = magia
	_peso_magia = move_toward(_peso_magia, 1.0 if magia != "" else 0.0, delta * (16.0 if magia != "" else 7.0))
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
		if arma == "adaga":
			_alinhar(sk, _rumo_lamina.normalized() * Vector3(-1, 1, 1), _peso_lamina, "hand_l", eixo_na_mao_esquerda)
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
	if _peso_magia > 0.0 and MAGIAS.has(_ultima):
		_conjurar(sk, _ultima, tempo, smoothstep(0.0, 1.0, _peso_magia))
	if escudo > 0.0:
		var p := smoothstep(0.0, 1.0, escudo)
		_apontar(sk, "upperarm_l", "lowerarm_l", Vector3(0.30, -0.55, 0.72), p)
		_apontar(sk, "lowerarm_l", "hand_l", Vector3(-0.72, 0.22, 0.62), p)
	if depois.is_valid():
		depois.call()


func _conjurar(sk: Skeleton3D, nome: String, t: float, peso: float) -> void:
	var chaves: Array = MAGIAS[nome]
	var a: Array = chaves[0]
	var b: Array = chaves[chaves.size() - 1]
	for i in range(1, chaves.size()):
		if t <= chaves[i][0]:
			a = chaves[i - 1]
			b = chaves[i]
			break
		a = chaves[i]
	var f := 1.0 if a == b else smoothstep(0.0, 1.0, clampf(inverse_lerp(a[0], b[0], t), 0.0, 1.0))
	_girar(sk, "spine_02", Vector3.UP, lerpf(a[6], b[6], f) * peso)
	_girar(sk, "spine_03", Vector3.RIGHT, lerpf(a[7], b[7], f) * peso)
	var ossos := [["upperarm_r", "lowerarm_r"], ["lowerarm_r", "hand_r"], ["upperarm_l", "lowerarm_l"], ["lowerarm_l", "hand_l"]]
	for k in 4:
		var rumo: Vector3 = (a[k + 1] as Vector3).normalized().lerp((b[k + 1] as Vector3).normalized(), f)
		_apontar(sk, ossos[k][0], ossos[k][1], rumo, peso)
	var haste: Vector3 = (a[5] as Vector3).normalized().lerp((b[5] as Vector3).normalized(), f)
	_alinhar(sk, haste, peso)
	if nome == "tesoura":
		_alinhar(sk, haste * Vector3(-1, 1, 1), peso, "hand_l", eixo_na_mao_esquerda)


func _girar(sk: Skeleton3D, nome: String, eixo: Vector3, angulo: float) -> void:
	var i := sk.find_bone(nome)
	var pose := sk.get_bone_global_pose(i)
	var base_pai := sk.get_bone_global_pose(sk.get_bone_parent(i)).basis.orthonormalized()
	sk.set_bone_pose_rotation(i, (base_pai.inverse() * (Basis(eixo, angulo) * pose.basis).orthonormalized()).get_rotation_quaternion())


## Torce a mão até o eixo da arma apontar na direção pedida (espaço do esqueleto).
func _alinhar(sk: Skeleton3D, direcao: Vector3, peso: float, mao := "hand_r", eixo := Vector3.ZERO) -> void:
	var i := sk.find_bone(mao)
	var pose := sk.get_bone_global_pose(i)
	var atual := (pose.basis.orthonormalized() * (eixo_na_mao if eixo == Vector3.ZERO else eixo)).normalized()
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
