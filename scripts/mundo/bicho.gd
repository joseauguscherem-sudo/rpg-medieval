class_name Bicho
extends Node3D
## Bicho de fazenda (pacote Quaternius de animais): respira parado ou passeia devagar por perto.
## A Montaria herda daqui. Não tem colisão: é paisagem viva.

const PASTA := "res://assets/3d/animais/"
## espécie → arquivo, escala (os modelos vêm do Blender em centímetros), se tem animação de andar
const DADOS := {
	"cavalo": {"arquivo": "Horse", "escala": 0.29, "anda": true},
	"zebra": {"arquivo": "Zebra", "escala": 0.27, "anda": true},
	"vaca": {"arquivo": "Cow", "escala": 0.27, "anda": true},
	"porco": {"arquivo": "Pig", "escala": 0.19, "anda": false},
	"ovelha": {"arquivo": "Sheep", "escala": 0.22, "anda": false},
	"lhama": {"arquivo": "Llama", "escala": 0.34, "anda": false},
}

var especie := "vaca"
var passeio := 0.0                    # raio do passeio em volta de onde nasceu (0 = fica parado)
var tocador: AnimationPlayer
var modelo: Node3D
var _atual := ""
var _centro := Vector3.ZERO
var _alvo := Vector3.INF
var _espera := 0.0
var _longe := 0.0


func _ready() -> void:
	var d: Dictionary = DADOS[especie]
	modelo = (load("%s%s.fbx" % [PASTA, d["arquivo"]]) as PackedScene).instantiate() as Node3D
	modelo.rotation.y = PI                          # o modelo olha pra +Z; o jogo, pra -Z
	modelo.scale = Vector3.ONE * d["escala"]
	add_child(modelo)
	for m: MeshInstance3D in modelo.find_children("*", "MeshInstance3D", true, false):
		m.visibility_range_end = 140.0
	tocador = modelo.find_children("*", "AnimationPlayer", true, false)[0]
	for nome in tocador.get_animation_list():
		tocador.get_animation(nome).loop_mode = Animation.LOOP_NONE if nome.ends_with("Death") or nome.ends_with("Jump") else Animation.LOOP_LINEAR
	_centro = position
	_espera = randf_range(0.5, 4.0)
	tocar("Idle", randf_range(0.85, 1.1))
	if tocador.has_animation("Armature|Idle"):
		tocador.seek(randf() * tocador.get_animation("Armature|Idle").length, true)    # cada um começa num ponto
	set_process(passeio > 0.0 and d["anda"])


func tocar(nome: String, velocidade := 1.0) -> void:
	var completo := "Armature|" + nome
	if not tocador.has_animation(completo):
		return
	if _atual != completo:
		_atual = completo
		tocador.play(completo, 0.25)
	tocador.speed_scale = velocidade


func _process(delta: float) -> void:
	_longe -= delta
	if _longe <= 0.0:
		_longe = 0.6
		var camera := get_viewport().get_camera_3d()
		var perto := camera != null and camera.global_position.distance_to(global_position) < 90.0
		set_physics_process(perto)
		if not perto:
			tocador.pause()
			_longe = 1.5
			return
		if not tocador.is_playing():
			tocador.play(_atual if _atual != "" else "Armature|Idle")
	if _alvo == Vector3.INF:
		_espera -= delta
		if _espera <= 0.0:
			var a := randf() * TAU
			_alvo = _centro + Vector3(cos(a), 0, sin(a)) * randf_range(passeio * 0.3, passeio)
			tocar("Walk", 0.8)
		return
	var ate := _alvo - position
	ate.y = 0.0
	if ate.length() < 0.35:
		_alvo = Vector3.INF
		_espera = randf_range(3.0, 9.0)
		tocar("Idle", randf_range(0.85, 1.1))
		return
	var olhar := atan2(-ate.x, -ate.z)
	rotation.y = lerp_angle(rotation.y, olhar, minf(1.0, 2.5 * delta))
	position += ate.normalized() * 0.85 * delta
	position.y = Relevo.altura(position.x, position.z)
