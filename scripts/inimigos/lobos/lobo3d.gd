class_name Lobo3D
extends Node3D
## O corpo do lobo: modelo 3D animado (Quaternius, CC0). Quem decide o que ele faz é o Lobo.

const MODELO := "res://assets/3d/lobo/lobo_bestiario.glb"      # feito no Blender (tools/blender/criaturas/lobo.py), em metros
const ESCALA := 1.0
const REPETEM := ["Idle", "Idle_2", "Idle_2_HeadLow", "Walk", "Gallop"]

var tamanho := 1.0
var cor := Color.WHITE
var pelo := ""                      # textura do bestiário pro pelo (pelo_geada, pelo_alfa...); vazio = pelo comum

var _tocador: AnimationPlayer
var _malhas: Array[MeshInstance3D] = []
var _atual := ""
var _brilho: StandardMaterial3D


func _ready() -> void:
	var modelo: Node3D = (load(MODELO) as PackedScene).instantiate()
	modelo.scale = Vector3.ONE * ESCALA * tamanho
	modelo.rotation.y = PI                # o modelo olha pra +Z; o jogo, pra -Z
	add_child(modelo)
	for m: MeshInstance3D in modelo.find_children("*", "MeshInstance3D", true, false):
		m.visibility_range_end = 90.0
		_malhas.append(m)
		for s in m.mesh.get_surface_count():
			var tinta := m.mesh.surface_get_material(s).duplicate() as BaseMaterial3D
			tinta.albedo_color *= cor
			if m.mesh.surface_get_format(s) & Mesh.ARRAY_FORMAT_COLOR != 0:
				tinta.vertex_color_use_as_albedo = tinta.albedo_texture == null      # peças só de cor (olho, nariz, dentes)
			m.set_surface_override_material(s, tinta)
	if not pelo.is_empty():
		texturizar(pelo)
	_tocador = modelo.find_children("*", "AnimationPlayer", true, false)[0]
	for nome in REPETEM:
		_tocador.get_animation(nome).loop_mode = Animation.LOOP_LINEAR
	_brilho = Efeitos.material_luz(Color(1, 0.3, 0.1), 0.0, true)
	tocar("Idle")
	_tocador.seek(randf() * 2.0)          # a matilha não respira toda junta


func tocar(nome: String, ritmo := 1.0) -> void:
	if nome != _atual:
		_atual = nome
		_tocador.play(nome, 0.15)
	_tocador.speed_scale = ritmo


## Toca um golpe do começo (os corpos de monstro refazem isto).
func golpe(nome: String, ritmo := 1.0, _de := 0.0) -> void:
	tocar(nome, ritmo)


## Troca a textura do pelo (zonas de assets/3d/texturas/bestiario/): cada lobo raro tem o pelo da sua prancha.
func texturizar(zona: String) -> void:
	var alb := load("res://assets/3d/texturas/bestiario/%s.png" % zona) as Texture2D
	var nor := load("res://assets/3d/texturas/bestiario/%s_n.png" % zona) as Texture2D
	for m in _malhas:
		for sup in m.mesh.get_surface_count():
			var atual := m.get_surface_override_material(sup) if m.get_surface_override_material(sup) != null else m.mesh.surface_get_material(sup)
			var mat := atual.duplicate() as BaseMaterial3D
			if mat.albedo_texture == null:
				continue
			mat.albedo_texture = alb
			mat.normal_texture = nor
			mat.albedo_color = Color.WHITE
			m.set_surface_override_material(sup, mat)
	cor = Color.WHITE


## Troca o tom do pelo depois de já montado.
func pintar(tom: Color) -> void:
	for m in _malhas:
		for sup in m.mesh.get_surface_count():
			var tinta := (m.get_surface_override_material(sup) if m.get_surface_override_material(sup) != null else m.mesh.surface_get_material(sup)).duplicate() as BaseMaterial3D
			tinta.albedo_color *= tom
			m.set_surface_override_material(sup, tinta)
	cor = tom


## Luz por cima do corpo (aviso de golpe, dano, fúria). Alfa 0 apaga.
func brilhar(luz: Color) -> void:
	_brilho.albedo_color = luz
	var usar: Material = _brilho if luz.a > 0.01 else null
	for m in _malhas:
		m.material_overlay = usar


## 1 = inteiro, 0 = sumiu.
func sumir(quanto: float) -> void:
	for m in _malhas:
		m.transparency = 1.0 - quanto


## Longe demais não vale o processamento de animar.
func ligar(sim: bool) -> void:
	_tocador.active = sim
