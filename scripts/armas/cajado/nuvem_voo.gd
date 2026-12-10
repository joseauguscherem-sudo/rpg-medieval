class_name NuvemVoo
extends Node3D

const MAXIMO := 90.0
const TETO := 14.0
var tempo := MAXIMO
var _fase := 0.0


func _ready() -> void:
	var material := Efeitos.material_luz(Color("#9cd8ed"), 0.63)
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
