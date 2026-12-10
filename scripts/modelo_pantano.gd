class_name ModeloPantano
extends Lobo3D
## Criaturas low-poly feitas de malhas originais, com olhos e silhuetas distintas.

var especie := 0
var _corpo: Node3D
var _passo := false
var _fase := 0.0
var _vivo_visual := true


func _ready() -> void:
	_corpo = Node3D.new()
	add_child(_corpo)
	_brilho = Efeitos.material_luz(Color("#e9a977"), 0.0, true)
	match especie:
		0: _sapo()
		1: _gosma()
		2: _raiz()
		3: _luz()


func _sapo() -> void:
	_bola(Vector3(0, 0.61, 0.1), Vector3(1.45, 0.97, 1.32), Color("#64834c"))
	_bola(Vector3(0, 0.57, -0.47), Vector3(1.30, 0.62, 0.77), Color("#a9a261"))
	_bola(Vector3(0, 0.48, -0.77), Vector3(1.02, 0.095, 0.23), Color("#2d3c29"))
	for s in [-1, 1]:
		_bola(Vector3(s * 0.57, 0.32, 0.39), Vector3(0.58, 0.54, 0.90), Color("#526943"))
		_bola(Vector3(s * 0.60, 0.13, -0.34), Vector3(0.36, 0.18, 0.51), Color("#879659"))
		_bola(Vector3(s * 0.37, 0.99, -0.37), Vector3(0.38, 0.46, 0.38), Color("#9f9e56"))
		_bola(Vector3(s * 0.37, 1.01, -0.55), Vector3(0.19, 0.18, 0.14), Color("#efd17b"), true)
		_bola(Vector3(s * 0.37, 1.01, -0.62), Vector3(0.078, 0.14, 0.045), Color("#172218"))


func _gosma() -> void:
	_bola(Vector3(0, 0.41, 0), Vector3(1.58, 0.84, 1.37), Color("#6a963a"))
	_bola(Vector3(0, 0.53, 0.02), Vector3(1.22, 0.94, 1.12), Color("#88b84a"))
	for s in [-1, 1]:
		_bola(Vector3(s * 0.57, 0.13, -0.23), Vector3(0.63, 0.25, 0.53), Color("#71983b"))
		_bola(Vector3(s * 0.24, 0.59, -0.47), Vector3(0.16, 0.19, 0.12), Color("#d7ffa2"), true)
	_bola(Vector3(0.12, 0.73, -0.09), Vector3(0.24, 0.20, 0.22), Color("#bfe26d"))


func _raiz() -> void:
	_ramo(Vector3(0.07, 0.20, 0.04), Vector3(0, 1.61, 0), 0.43, Color("#593e2b"))
	_bola(Vector3(0, 1.53, -0.13), Vector3(0.80, 0.56, 0.58), Color("#7c5937"))
	for s in [-1, 1]:
		_ramo(Vector3(s * 0.19, 0.5, 0), Vector3(s * 0.46, 0.02, -0.21), 0.19, Color("#584333"))
		_ramo(Vector3(s * 0.25, 1.20, 0), Vector3(s * 0.78, 0.65, -0.28), 0.16, Color("#735239"))
		_ramo(Vector3(s * 0.26, 1.57, 0), Vector3(s * 0.58, 1.96, -0.04), 0.10, Color("#735239"))
		_bola(Vector3(s * 0.51, 1.96, -0.01), Vector3(0.45, 0.33, 0.35), Color("#6c7b43"))
		_bola(Vector3(s * 0.16, 1.54, -0.4), Vector3(0.13, 0.09, 0.07), Color("#ffb758"), true)


func _luz() -> void:
	_bola(Vector3(0, 1.10, 0), Vector3(0.66, 0.73, 0.68), Color("#59c4da"), true)
	_bola(Vector3(0, 1.15, -0.14), Vector3(0.44, 0.55, 0.52), Color("#a2edf2"), true)
	for i in 6:
		var a := i * TAU / 6.0
		var r := 0.42 + (i % 2) * 0.13
		var x := cos(a) * r
		var z := sin(a) * r
		_ramo(Vector3(x, 0.56 + (i % 3) * 0.17, z), Vector3(x * 0.62, 1.42 + (i % 2) * 0.29, z * 0.62), 0.10, Color("#4382ac"), true)
	_bola(Vector3(0.0, 0.46, 0.12), Vector3(0.23, 0.27, 0.23), Color("#78d0e3"), true)


func _bola(pos: Vector3, tam: Vector3, tinta: Color, luz := false) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 9
	mesh.rings = 4
	var no := _malha(mesh, tinta, luz)
	no.position = pos
	no.scale = tam


func _ramo(a: Vector3, b: Vector3, raio: float, tinta: Color, luz := false) -> void:
	var no := _malha(MundoBase.cilindro_mesh(raio * 0.33, raio, a.distance_to(b), 5), tinta, luz)
	no.position = (a + b) * 0.5
	no.quaternion = Quaternion(Vector3.UP, (b - a).normalized())


func _malha(mesh: Mesh, tinta: Color, luz: bool) -> MeshInstance3D:
	var no := MeshInstance3D.new()
	no.mesh = mesh
	no.material_override = MundoBase.cor(tinta, luz)
	no.visibility_range_end = 65.0
	_corpo.add_child(no)
	_malhas.append(no)
	return no


func tocar(nome: String, _ritmo := 1.0) -> void:
	_passo = nome == "Walk"
	_vivo_visual = nome != "Death"


func ligar(_sim: bool) -> void:
	pass


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_fase += delta * (8.0 if _passo else 3.0)
	_corpo.rotation.z = lerpf(_corpo.rotation.z, 0.0 if _vivo_visual else PI * 0.48, minf(1.0, delta * 8.0))
	_corpo.position.y = sin(_fase) * (0.20 if especie == 3 else (0.09 if _passo else 0.02)) if _vivo_visual else 0.0
	_corpo.scale.y = 1.0 + sin(_fase) * 0.12 if especie == 1 else 1.0
