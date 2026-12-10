class_name NuvemVoo
extends Node3D

const MAXIMO := 90.0
const TETO := 14.0
const CARREGADA_TETO := 6.0
const CARREGADA_TEMPO := 14.0
var tempo := MAXIMO
var carregada := false
var _material: StandardMaterial3D
var _fase := 0.0


func _ready() -> void:
	var material := Efeitos.material_luz(Color("#9cd8ed"), 0.63)
	_material = material
	for i in 10:
		var ang := TAU * i / 10.0
		var nevoa := MeshInstance3D.new()
		var esfera := SphereMesh.new()
		esfera.radius = 0.30 + (i % 3) * 0.05
		esfera.height = esfera.radius * 2.0
		esfera.radial_segments = 10
		esfera.rings = 5
		nevoa.mesh = esfera
		nevoa.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		nevoa.material_override = material
		nevoa.position = Vector3(cos(ang) * 0.56, -0.16 + sin(ang * 2.0) * 0.06, sin(ang) * 0.38)
		nevoa.scale.y = 0.56
		add_child(nevoa)


func _process(delta: float) -> void:
	_fase += delta
	rotation.y += delta * 0.31
	position.y = 0.12 + sin(_fase * 2.1) * 0.024


## Vira nuvem de tempestade: mais forte, mais baixa e por pouco tempo.
func carregar() -> void:
	carregada = true
	tempo = minf(tempo, CARREGADA_TEMPO)
	_material.albedo_color = Color(0.24, 0.27, 0.55, 0.78)
	var raios := Efeitos.particulas(Color("#bcd4ff"), 26, 0.75, 1.6, 0.05, false)
	raios.position.y = -0.1
	add_child(raios)
	raios.emitting = true


func teto() -> float:
	return CARREGADA_TETO if carregada else TETO

