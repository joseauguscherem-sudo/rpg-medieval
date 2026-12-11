class_name Rastro
extends MeshInstance3D
## Risco de luz que segue a lâmina durante a batida: liga a ponta e o pé da lâmina de um
## quadro ao outro, com curva suave, e some em poucos centésimos.

const VIDA := 0.085
const PARTES := 4          # pedaços entre dois quadros, pra curva não ficar quadrada

var arma: Node3D
var pe := Vector3(0, 0.2, 0)
var ponta := Vector3(0, 1.12, 0)
var cor := Color(0.95, 0.95, 0.9)
var ligado := false

var _amostras: Array = []          # [pe, ponta, idade]
var _malha := ImmediateMesh.new()


func _ready() -> void:
	top_level = true
	mesh = _malha
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.vertex_color_use_as_albedo = true
	material_override = m


func _process(delta: float) -> void:
	global_transform = Transform3D.IDENTITY
	for a in _amostras:
		a[2] += delta
	while not _amostras.is_empty() and _amostras[0][2] > VIDA:
		_amostras.pop_front()
	if ligado and is_instance_valid(arma) and arma.is_visible_in_tree():
		_amostras.append([arma.to_global(pe), arma.to_global(ponta), 0.0])
	_malha.clear_surfaces()
	if _amostras.size() < 2:
		return
	_malha.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in _amostras.size() - 1:
		for p in PARTES:
			_vertices(i, float(p) / PARTES)
	_vertices(_amostras.size() - 2, 1.0)
	_malha.surface_end()


func _vertices(i: int, f: float) -> void:
	var antes: Array = _amostras[maxi(0, i - 1)]
	var a: Array = _amostras[i]
	var b: Array = _amostras[i + 1]
	var depois: Array = _amostras[mini(_amostras.size() - 1, i + 2)]
	var baixo: Vector3 = (a[0] as Vector3).cubic_interpolate(b[0], antes[0], depois[0], f)
	var alto: Vector3 = (a[1] as Vector3).cubic_interpolate(b[1], antes[1], depois[1], f)
	var forca := clampf(1.0 - lerpf(a[2], b[2], f) / VIDA, 0.0, 1.0)
	_malha.surface_set_color(Color(cor, 0.0))
	_malha.surface_add_vertex(baixo)
	_malha.surface_set_color(Color(cor, 0.42 * forca * forca))
	_malha.surface_add_vertex(alto)
