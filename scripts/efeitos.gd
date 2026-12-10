class_name Efeitos
## Efeitos visuais usados por vários lugares (tema natureza: folhas, seiva e raízes).

const VERDE := Color(0.45, 0.85, 0.25)
const VERDE_CLARO := Color(0.78, 1.0, 0.42)
const DOURADO := Color(1.0, 0.86, 0.35)
const RAIZ := Color(0.42, 0.28, 0.15)

static var _folha: ArrayMesh


## Cor da energia conforme a carga (0..1).
static func cor_da_carga(c: float) -> Color:
	if c >= 1.0:
		return Color(0.22, 1.0, 0.3)          # verde forte: super flecha
	if c >= 0.75:
		return VERDE
	return DOURADO.lerp(VERDE, clampf((c - 0.25) * 2.0, 0.0, 1.0))


## Folha pontuda (losango), desenhada dos dois lados.
static func folha_mesh() -> ArrayMesh:
	if _folha == null:
		var v := PackedVector3Array([
			Vector3(0, 0.5, 0), Vector3(0.24, 0.05, 0), Vector3(0, -0.5, 0),
			Vector3(0, 0.5, 0), Vector3(0, -0.5, 0), Vector3(-0.24, 0.05, 0)])
		var dados := []
		dados.resize(Mesh.ARRAY_MAX)
		dados[Mesh.ARRAY_VERTEX] = v
		_folha = ArrayMesh.new()
		_folha.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, dados)
	return _folha


static func material_luz(cor: Color, alfa := 1.0, soma := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_color = Color(cor.r, cor.g, cor.b, alfa)
	if alfa < 1.0 or soma:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if soma:
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	return m


## Partículas. "folhas" troca o quadradinho por folhinhas que rodopiam.
static func particulas(cor: Color, quantidade: int, raio: float, forca: float, tamanho := 0.07, folhas := false) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = quantidade
	p.lifetime = 0.5
	p.local_coords = false
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = raio
	p.direction = Vector3.UP
	p.spread = 180.0
	p.gravity = Vector3(0, -1.2 if folhas else 0.8, 0)
	p.initial_velocity_min = forca * 0.4
	p.initial_velocity_max = forca
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.3
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_color = cor
	if folhas:
		var malha := folha_mesh().duplicate() as ArrayMesh
		malha.surface_set_material(0, m)
		p.mesh = malha
		p.scale_amount_min = tamanho * 1.2
		p.scale_amount_max = tamanho * 2.6
		p.particle_flag_rotate_y = true
		p.angle_min = -180.0
		p.angle_max = 180.0
		p.angular_velocity_min = -360.0
		p.angular_velocity_max = 360.0
	else:
		var quad := QuadMesh.new()
		quad.size = Vector2(tamanho, tamanho)
		m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		quad.material = m
		p.mesh = quad
	return p


## Explosão que acontece uma vez e some.
static func explosao(pai: Node, onde: Vector3, cor: Color, quantidade: int, forca: float, folhas := true) -> void:
	var p := particulas(cor, quantidade, 0.2, forca, 0.09, folhas)
	p.one_shot = true
	p.explosiveness = 1.0
	p.lifetime = 0.8
	p.gravity = Vector3(0, -5.0, 0)
	pai.add_child(p)
	p.global_position = onde
	p.emitting = true
	pai.get_tree().create_timer(1.4).timeout.connect(p.queue_free)


## Anel que se abre e some (onda de choque). "normal" é pra onde o anel "olha".
static func onda(pai: Node, onde: Vector3, normal: Vector3, cor: Color, raio: float, tempo := 0.35) -> void:
	var m := MeshInstance3D.new()
	var t := TorusMesh.new()
	t.inner_radius = 0.82
	t.outer_radius = 1.0
	t.rings = 28
	t.ring_segments = 4
	m.mesh = t
	var mat := material_luz(cor, 0.85, true)
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(m)
	m.global_position = onde
	var n := normal.normalized()
	if absf(n.y) < 0.99:
		m.global_basis = Basis(Quaternion(Vector3.UP, n))
	m.scale = Vector3.ONE * 0.15
	var tw := m.create_tween().set_parallel()
	tw.tween_property(m, "scale", Vector3.ONE * raio, tempo).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(mat, "albedo_color:a", 0.0, tempo)
	tw.chain().tween_callback(m.queue_free)


## Raízes que brotam do chão em volta de um ponto e voltam pra terra.
static func raizes(pai: Node, onde: Vector3, quantidade := 9, alcance := 1.6) -> void:
	var madeira := StandardMaterial3D.new()
	madeira.albedo_color = RAIZ
	var ponta := material_luz(VERDE_CLARO)
	for i in quantidade:
		var a := TAU * i / quantidade + randf_range(-0.25, 0.25)
		var r := randf_range(alcance * 0.35, alcance)
		var no := Node3D.new()
		pai.add_child(no)
		no.global_position = Vector3(onde.x + cos(a) * r, 0.0, onde.z + sin(a) * r)
		no.rotation = Vector3(sin(a) * 0.45, 0, -cos(a) * 0.45)
		var altura := randf_range(0.7, 1.5)
		var cone := CylinderMesh.new()
		cone.top_radius = 0.0
		cone.bottom_radius = 0.13
		cone.height = altura
		cone.radial_segments = 5
		var m := MeshInstance3D.new()
		m.mesh = cone
		m.material_override = madeira
		m.position.y = altura / 2.0
		no.add_child(m)
		var broto := MeshInstance3D.new()
		broto.mesh = folha_mesh()
		broto.material_override = ponta
		broto.scale = Vector3.ONE * 0.3
		broto.position.y = altura
		no.add_child(broto)
		no.scale = Vector3(1, 0.01, 1)
		var tw := no.create_tween()
		tw.tween_property(no, "scale", Vector3.ONE, 0.16 + randf() * 0.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
		tw.tween_interval(0.5)
		tw.tween_property(no, "scale", Vector3(1, 0.01, 1), 0.35)
		tw.tween_callback(no.queue_free)


## Número que sobe e some (dano, XP).
static func numero(pai: Node, onde: Vector3, texto: String, cor: Color, grande := false) -> void:
	var l := Label3D.new()
	l.text = texto
	l.font_size = 150 if grande else 96
	l.outline_size = 36 if grande else 24
	l.modulate = cor
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.pixel_size = 0.005
	pai.add_child(l)
	l.global_position = onde
	var t := l.create_tween()
	t.tween_property(l, "global_position", onde + Vector3(0, 1.0, 0), 0.8)
	t.parallel().tween_property(l, "modulate:a", 0.0, 0.8).set_ease(Tween.EASE_IN)
	t.tween_callback(l.queue_free)
