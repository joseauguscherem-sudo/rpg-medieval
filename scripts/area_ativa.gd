class_name AreaAtiva
extends Node3D
## Área no chão que machuca os lobos por um tempo: "veneno" ou "chuva" de flechas.

var tipo := "veneno"
var raio := 3.5
var duracao := 5.0
var dano := 4.0              # por pancada
var intervalo := 0.5

var _t := 0.0
var _t_dano := 0.0
var _flechas: Array[Node3D] = []


func _ready() -> void:
	var veneno := tipo == "veneno"
	var cor := Color(0.4, 0.95, 0.3) if veneno else Color(0.95, 0.85, 0.5)
	var borda := Efeitos.anel(raio, 0.08, cor, 0.7)
	borda.position.y = 0.08
	add_child(borda)
	if veneno:
		var nuvem := Efeitos.particulas(Color(0.45, 0.85, 0.3), 90, raio * 0.75, 0.5, 0.16)
		nuvem.lifetime = 1.2
		nuvem.gravity = Vector3(0, 0.5, 0)
		nuvem.scale = Vector3(1, 0.35, 1)
		nuvem.position.y = 0.3
		add_child(nuvem)
		return
	var madeira := Efeitos.material_luz(Color(0.75, 0.6, 0.35))
	for i in 36:
		var f := MeshInstance3D.new()
		var vara := CylinderMesh.new()
		vara.top_radius = 0.018
		vara.bottom_radius = 0.018
		vara.height = 0.85
		vara.radial_segments = 4
		vara.rings = 0
		f.mesh = vara
		f.material_override = madeira
		f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(f)
		_soltar(f, randf() * 12.0)
		_flechas.append(f)


func _soltar(f: Node3D, altura: float) -> void:
	var a := randf() * TAU
	var r := sqrt(randf()) * raio
	f.position = Vector3(cos(a) * r, 2.0 + altura, sin(a) * r)


func _physics_process(delta: float) -> void:
	_t += delta
	_t_dano += delta
	for f in _flechas:
		f.position.y -= 26.0 * delta
		if f.position.y < 0.3:
			if randf() < 0.12:
				Efeitos.explosao(get_parent(), to_global(Vector3(f.position.x, 0.2, f.position.z)), Color(0.55, 0.45, 0.3), 4, 1.5, false)
			_soltar(f, 8.0 + randf() * 3.0)
	if _t_dano >= intervalo:
		_t_dano = 0.0
		for lobo in lobos_perto(get_parent(), global_position, raio):
			if tipo == "veneno":
				lobo.lento = maxf(lobo.lento, intervalo + 0.3)
				lobo.dano_area(dano, Color(0.55, 1.0, 0.35))
			else:
				lobo.dano_area(dano, Color(1.0, 0.9, 0.35))
	if _t >= duracao:
		queue_free()


## Lobos vivos até "distancia" do ponto (medindo no chão), do mais perto pro mais longe.
static func lobos_perto(mundo: Node, ponto: Vector3, distancia: float) -> Array:
	var achados := []
	for n in mundo.get_children():
		if not n is Lobo or n.estado == Lobo.Estado.MORTO:
			continue
		if Vector2(n.global_position.x - ponto.x, n.global_position.z - ponto.z).length() <= distancia:
			achados.append(n)
	achados.sort_custom(func(a, b): return a.global_position.distance_squared_to(ponto) < b.global_position.distance_squared_to(ponto))
	return achados


## Flecha que prende: enraíza os lobos perto de onde bateu. Cresce com o nível.
static func enredar(mundo: Node, ponto: Vector3, nivel: int, dano_flecha: float) -> void:
	var quantos := 4 if nivel >= 20 else 2 if nivel >= 10 else 1
	var evoluida := nivel >= 10          # a partir daqui: lentidão e veneno
	Efeitos.onda(mundo, Vector3(ponto.x, 0.1, ponto.z), Vector3.UP, Efeitos.VERDE, 3.0, 0.4)
	for lobo in lobos_perto(mundo, ponto, 3.0).slice(0, quantos):
		lobo.enredar(3.0, evoluida, dano_flecha * 0.12 if evoluida else 0.0)
