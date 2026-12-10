class_name Alvo
extends StaticBody3D
## Alvo de treino: treme e mostra o dano quando leva uma flecha.

var acertos := 0
var ultimo_ponto := Vector3.ZERO
var _tremor := 0.0
var _relogio := 0.0


func _ready() -> void:
	add_to_group("treino")
	var col := CollisionShape3D.new()
	var forma := BoxShape3D.new()
	forma.size = Vector3(1.2, 2.0, 0.3)
	col.shape = forma
	col.position = Vector3(0, 1.0, 0)
	add_child(col)

	var poste := BoxMesh.new()
	poste.size = Vector3(0.16, 1.0, 0.16)
	_malha(poste, Vector3(0, 0.5, -0.1), Color(0.38, 0.25, 0.13))

	# anéis do alvo, do maior pro menor, virados pra praça (+Z)
	var aneis := [
		[0.62, Color(0.86, 0.74, 0.45)],
		[0.45, Color(0.92, 0.9, 0.84)],
		[0.3, Color(0.2, 0.35, 0.62)],
		[0.15, Color(0.75, 0.12, 0.1)],
	]
	for i in aneis.size():
		var disco := CylinderMesh.new()
		disco.top_radius = aneis[i][0]
		disco.bottom_radius = aneis[i][0]
		disco.height = 0.14 + 0.012 * i
		var m := _malha(disco, Vector3(0, 1.35, 0), aneis[i][1])
		m.rotation.x = PI / 2.0


func _malha(mesh: Mesh, pos: Vector3, cor: Color) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.position = pos
	var mat := StandardMaterial3D.new()
	mat.albedo_color = cor
	mat.roughness = 1.0
	m.material_override = mat
	add_child(m)
	return m


func prender_flecha(flecha: Node3D) -> void:
	flecha.reparent(self, true)


func receber_flecha(dano: float, ponto: Vector3) -> void:
	acertos += 1
	ultimo_ponto = ponto
	_tremor = 0.4

	var numero := Label3D.new()
	numero.text = str(roundi(dano))
	numero.font_size = 96
	numero.outline_size = 24
	numero.modulate = Color(1.0, 0.9, 0.35)
	numero.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	numero.no_depth_test = true
	numero.pixel_size = 0.005
	get_parent().add_child(numero)
	numero.global_position = ponto + Vector3(0, 0.3, 0.2)
	var t := numero.create_tween()
	t.tween_property(numero, "global_position", numero.global_position + Vector3(0, 1.0, 0), 0.8)
	t.parallel().tween_property(numero, "modulate:a", 0.0, 0.8).set_ease(Tween.EASE_IN)
	t.tween_callback(numero.queue_free)


func _process(delta: float) -> void:
	_relogio += delta
	_tremor = maxf(0.0, _tremor - delta)
	rotation.z = sin(_relogio * 45.0) * 0.12 * _tremor
