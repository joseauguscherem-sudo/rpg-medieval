class_name OrbitaFolhas
extends Node3D
## Folhas girando em espiral em volta do eixo Z do próprio nó (a flecha, o arco).

var raio := 0.3
var giro := 6.0
var comprimento := 0.5
var tamanho := 0.12
var _folhas: Array[MeshInstance3D] = []
var _material: StandardMaterial3D
var _t := 0.0


func montar(quantidade: int, cor: Color) -> void:
	_material = Efeitos.material_luz(cor)
	for i in quantidade:
		var m := MeshInstance3D.new()
		m.mesh = Efeitos.folha_mesh()
		m.material_override = _material
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(m)
		_folhas.append(m)


func pintar(cor: Color) -> void:
	_material.albedo_color = cor


func _process(delta: float) -> void:
	_t += delta * giro
	var n := _folhas.size()
	for i in n:
		var fase := float(i) / n
		var a := _t + fase * TAU * 2.0
		var f := _folhas[i]
		f.position = Vector3(cos(a) * raio, sin(a) * raio, (fase - 0.5) * comprimento)
		f.rotation = Vector3(a * 0.7, a * 0.5, a + PI / 2.0)
		f.scale = Vector3.ONE * tamanho * (0.7 + 0.3 * sin(a * 2.0))
