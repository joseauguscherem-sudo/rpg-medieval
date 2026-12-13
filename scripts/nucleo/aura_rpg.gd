class_name AuraRpg
extends Node3D
## Aura em volta do corpo de quem foi abençoado ou amaldiçoado (inspirada nas "Auras" do ParticleFX Studio).
##
## Abençoada: raios de luz atrás do corpo, halo girando sobre a cabeça, partículas e penas de luz subindo e dois anéis girando nos pés.
## Amaldiçoada: fumaça escura que sobe e se enrola, brasas vermelhas, anel rachado no chão e uma sombra que pulsa.
## A cor vem da divindade (Divindades.cor). Tudo é feito por código (sem arquivo): se um dia existir uma folha de quadros baixada do
## ParticleFX Studio em assets/efeitos/auras/<sagrada|amaldicoada>.png (+ .json com colunas, linhas e fps), ela entra no lugar dos raios.

var cor := Color.WHITE
var amaldicoada := false
var altura := 1.8          # altura do corpo (o halo e os raios usam)
var raio := 0.8            # raio do corpo (os anéis e as partículas usam)

var _raios: Node3D
var _aneis: Array[MeshInstance3D] = []
var _halo: MeshInstance3D
var _sombra: MeshInstance3D
var _t := randf() * 10.0
var _folha: Sprite3D
var _folha_quadros := 1
var _folha_fps := 24.0


static func criar(pai: Node3D, e_amaldicoada: bool, tom: Color, alto: float, largura: float) -> AuraRpg:
	var a := AuraRpg.new()
	a.amaldicoada = e_amaldicoada
	a.cor = tom
	a.altura = alto
	a.raio = largura
	a.name = "AuraRpg"
	pai.add_child(a)
	return a


func _ready() -> void:
	if amaldicoada:
		_montar_maldicao()
	else:
		_montar_bencao()


func _process(delta: float) -> void:
	_t += delta
	if _raios != null:
		_raios.rotation.y += delta * 0.35
	for i in _aneis.size():
		_aneis[i].rotation.y += delta * (0.9 if i == 0 else -1.4)
	if _halo != null:
		_halo.rotation.y += delta * 1.1
		_halo.position.y = altura + 0.28 + sin(_t * 2.0) * 0.04
	if _sombra != null:
		var p := 1.0 + sin(_t * 3.0) * 0.06
		_sombra.scale = Vector3(p, 1.0, p)
	if _folha != null:
		_folha.frame = int(_t * _folha_fps) % _folha_quadros


# ---------------------------------------------------------------- abençoada
func _montar_bencao() -> void:
	var ouro := cor.lerp(Color(1.0, 0.92, 0.6), 0.45)
	var luz := cor.lerp(Color.WHITE, 0.55)
	if not _usar_folha("sagrada"):
		# raios de luz em leque, atrás do corpo, girando devagar
		_raios = Node3D.new()
		add_child(_raios)
		var q := QuadMesh.new()
		q.size = Vector2(raio * 0.55, altura * 1.5)
		for i in 7:
			var raio_luz := MeshInstance3D.new()
			raio_luz.mesh = q
			raio_luz.material_override = _material_faixa(Color(ouro, 0.16))
			raio_luz.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			raio_luz.position = Vector3(0, altura * 0.62, 0)
			raio_luz.rotation.y = TAU * i / 7.0
			raio_luz.rotation.z = (i % 2) * 0.12 - 0.06
			_raios.add_child(raio_luz)
	# halo sobre a cabeça
	_halo = Efeitos.anel(raio * 0.42, 0.045, luz, 0.95)
	_halo.material_override = Efeitos.material_luz(luz, 0.95, true)
	_halo.position.y = altura + 0.28
	add_child(_halo)
	# dois anéis nos pés, em sentidos opostos
	for i in 2:
		var r := raio * (1.05 + 0.4 * i)
		var anel := Efeitos.anel(r, 0.05 if i == 0 else 0.035, ouro, 0.9)
		anel.material_override = Efeitos.material_luz(ouro, 0.85, true)
		anel.position.y = 0.07 + 0.01 * i
		add_child(anel)
		_aneis.append(anel)
	# chama de luz e fagulhas subindo em volta do corpo, e penas brancas caindo
	add_child(_particulas(ouro, 18, 1.6, raio * 0.8, Vector3(0, 1.4, 0), 0.2, true, 0.0))
	add_child(_particulas(luz, 12, 2.0, raio * 1.0, Vector3(0, 0.9, 0), 0.08, true, 0.25))
	var penas := _particulas(Color(1, 1, 0.95), 6, 2.6, raio * 0.9, Vector3(0, -0.5, 0), 0.2, true, 0.0)
	penas.position.y = altura * 1.1
	add_child(penas)


# ---------------------------------------------------------------- amaldiçoada
func _montar_maldicao() -> void:
	var fumaca := cor.lerp(Color(0.04, 0.0, 0.06), 0.6)
	var brasa := cor.lerp(Color(1.0, 0.2, 0.1), 0.45)
	if not _usar_folha("amaldicoada"):
		# sombra escura no chão que pulsa
		_sombra = MeshInstance3D.new()
		var d := QuadMesh.new()
		d.size = Vector2(raio * 3.4, raio * 3.4)
		d.orientation = PlaneMesh.FACE_Y
		_sombra.mesh = d
		_sombra.material_override = _material_faixa(Color(fumaca, 0.8), false)
		_sombra.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_sombra.position.y = 0.06
		add_child(_sombra)
	# anel rachado: um anel grosso escuro e outro fino brilhando de brasa
	var a1 := Efeitos.anel(raio * 1.25, 0.09, fumaca, 0.9)
	a1.position.y = 0.07
	add_child(a1)
	_aneis.append(a1)
	var a2 := Efeitos.anel(raio * 1.55, 0.03, brasa, 0.9)
	a2.material_override = Efeitos.material_luz(brasa, 0.8, true)
	a2.position.y = 0.08
	add_child(a2)
	_aneis.append(a2)
	# fumaça escura subindo (mistura normal, não brilha) e brasas vermelhas
	add_child(_particulas(fumaca, 26, 2.2, raio * 0.9, Vector3(0, 0.9, 0), 0.7, false, 0.8))
	add_child(_particulas(Color(fumaca, 0.6), 14, 3.0, raio * 1.2, Vector3(0, 0.6, 0), 1.0, false, 0.5))
	add_child(_particulas(brasa, 14, 1.4, raio * 0.8, Vector3(0, 1.3, 0), 0.12, true, 0.0))


# ---------------------------------------------------------------- peças
func _particulas(tom: Color, quantas: int, vida: float, em_volta: float, vel: Vector3, tamanho: float, soma: bool, giro: float) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = quantas
	p.lifetime = vida
	p.local_coords = false
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = em_volta
	p.position.y = altura * 0.45
	p.direction = Vector3.UP if vel.y >= 0.0 else Vector3.DOWN
	p.spread = 25.0
	p.gravity = Vector3.ZERO
	p.initial_velocity_min = absf(vel.y) * 0.6
	p.initial_velocity_max = absf(vel.y)
	p.orbit_velocity_min = -giro
	p.orbit_velocity_max = giro
	p.scale_amount_min = tamanho * 0.6
	p.scale_amount_max = tamanho * 1.3
	var q := QuadMesh.new()
	q.size = Vector2(1, 1)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.albedo_texture = Efeitos._bola_macia()
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if soma:
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	q.material = m
	p.mesh = q
	p.color = Color(tom, tom.a * (0.32 if soma else 0.85))
	var rampa := Gradient.new()
	rampa.offsets = PackedFloat32Array([0.0, 0.2, 0.75, 1.0])
	rampa.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 0.9), Color(1, 1, 1, 0.6), Color(1, 1, 1, 0)])
	p.color_ramp = rampa
	var curva := Curve.new()
	curva.add_point(Vector2(0, 0.4))
	curva.add_point(Vector2(0.5, 1.0))
	curva.add_point(Vector2(1, 0.7 if soma else 1.5))
	p.scale_amount_curve = curva
	return p


static var _faixa_tex: GradientTexture2D


## Faixa de luz que some nas pontas (raio de luz) ou mancha escura que some nas bordas.
func _material_faixa(tom: Color, vertical := true) -> StandardMaterial3D:
	if _faixa_tex == null:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
		g.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
		_faixa_tex = GradientTexture2D.new()
		_faixa_tex.gradient = g
		_faixa_tex.width = 32
		_faixa_tex.height = 64
		_faixa_tex.fill = GradientTexture2D.FILL_LINEAR
		_faixa_tex.fill_from = Vector2(0.5, 1.0)
		_faixa_tex.fill_to = Vector2(0.5, 0.0)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = tom
	m.albedo_texture = _faixa_tex if vertical else Efeitos._bola_macia()
	if vertical:
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	return m


## Se o José baixou uma folha de quadros do ParticleFX Studio, ela vira a aura (um quadro grande em volta do corpo).
func _usar_folha(nome: String) -> bool:
	var png := "res://assets/efeitos/auras/%s.png" % nome
	if not ResourceLoader.exists(png):
		return false
	var colunas := 8
	var linhas := 8
	var quadros := 0
	var json := "res://assets/efeitos/auras/%s.json" % nome
	if FileAccess.file_exists(json):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(json))
		if d is Dictionary:
			colunas = int(d.get("colunas", 8))
			linhas = int(d.get("linhas", 8))
			quadros = int(d.get("quadros", 0))
			_folha_fps = float(d.get("fps", 24.0))
	_folha = Sprite3D.new()
	_folha.texture = load(png)
	_folha.hframes = colunas
	_folha.vframes = linhas
	_folha_quadros = quadros if quadros > 0 else colunas * linhas
	_folha.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_folha.shaded = false
	_folha.transparent = true
	_folha.modulate = Color(cor.lerp(Color.WHITE, 0.5), 0.9)
	_folha.pixel_size = (altura * 1.9) / float(_folha.texture.get_height() / linhas)
	_folha.position.y = altura * 0.55
	_folha.double_sided = true
	add_child(_folha)
	return true
