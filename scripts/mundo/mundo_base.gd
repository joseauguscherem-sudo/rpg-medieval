class_name MundoBase
extends Node3D
## Ferramentas comuns pra montar cidade e floresta: materiais, malhas e corpos sólidos.

const PASTA := "res://assets/cidade/"

static var _cache := {}


## Material com textura pixel art repetida a cada "metros".
static func textura(nome: String, metros: float, tom := Color(1, 1, 1)) -> StandardMaterial3D:
	var chave := "%s|%s|%s" % [nome, metros, tom]
	if not _cache.has(chave):
		var t: Texture2D = load(PASTA + nome + ".png")
		var img := t.get_image()
		img.generate_mipmaps()
		var m := StandardMaterial3D.new()
		m.albedo_texture = ImageTexture.create_from_image(img)
		m.albedo_color = tom
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
		m.uv1_triplanar = true
		m.uv1_world_triplanar = true
		m.uv1_scale = Vector3.ONE / metros
		m.roughness = 1.0
		_cache[chave] = m
	return _cache[chave]


## Folhagem: some quando a câmera chega perto, pra não tampar a tela.
static func folhagem(metros: float, tom := Color(1, 1, 1)) -> StandardMaterial3D:
	var chave := "folhagem|%s|%s" % [metros, tom]
	if not _cache.has(chave):
		var m := textura("folhas", metros, tom).duplicate() as StandardMaterial3D
		m.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_DITHER
		# faixa estreita: perto some de vez, sem deixar pontinhos soltos na tela
		m.distance_fade_min_distance = 2.8
		m.distance_fade_max_distance = 3.1
		_cache[chave] = m
	return _cache[chave]


static func cor(c: Color, brilha := false) -> StandardMaterial3D:
	var chave := "cor|%s|%s" % [c, brilha]
	if not _cache.has(chave):
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.roughness = 1.0
		if brilha:
			m.emission_enabled = true
			m.emission = c
			m.emission_energy_multiplier = 1.6
		_cache[chave] = m
	return _cache[chave]


static func caixa_mesh(tam: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = tam
	return b


static func cilindro_mesh(raio_cima: float, raio_baixo: float, altura: float, lados := 10) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = raio_cima
	c.bottom_radius = raio_baixo
	c.height = altura
	c.radial_segments = lados
	c.rings = 1
	return c


## Peça só visual. "longe" > 0 deixa de desenhar acima dessa distância.
func malha(pai: Node, mesh: Mesh, pos: Vector3, mat: Material, longe := 0.0, sombra := true) -> MeshInstance3D:
	var i := MeshInstance3D.new()
	i.mesh = mesh
	i.position = pos
	i.material_override = mat
	if longe > 0.0:
		i.visibility_range_end = longe
	if not sombra:
		i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(i)
	return i


## Corpo sólido: o boneco, os lobos e as flechas batem nele.
func solido(forma: Shape3D, pos: Vector3, giro := 0.0, camada := 1) -> StaticBody3D:
	var corpo := StaticBody3D.new()
	corpo.position = pos
	corpo.rotation.y = giro
	corpo.collision_layer = camada
	corpo.collision_mask = 0
	var col := CollisionShape3D.new()
	col.shape = forma
	corpo.add_child(col)
	add_child(corpo)
	return corpo


static func forma_caixa(tam: Vector3) -> BoxShape3D:
	var f := BoxShape3D.new()
	f.size = tam
	return f


static func forma_cilindro(raio: float, altura: float) -> CylinderShape3D:
	var f := CylinderShape3D.new()
	f.radius = raio
	f.height = altura
	return f


## Caixa com textura e colisão.
func bloco(tam: Vector3, pos: Vector3, mat: Material, giro := 0.0) -> StaticBody3D:
	var corpo := solido(forma_caixa(tam), pos, giro)
	malha(corpo, caixa_mesh(tam), Vector3.ZERO, mat)
	return corpo


## Marca no minimapa.
static func marcar_no_mapa(no: Node3D, tam: Vector2, tinta: Color) -> void:
	no.add_to_group("mapa")
	no.set_meta("mapa_tam", tam)
	no.set_meta("mapa_cor", tinta)


## Muitas cópias iguais num desenho só (leve). Cada grupo cobre um pedaço do mapa,
## pra Godot poder pular o que está fora da câmera ou longe.
func copias(mesh: Mesh, mat: Material, posicoes: Array[Transform3D], longe: float, sombra := true, pedaco := 24.0) -> void:
	var PEDACO := pedaco
	var grupos := {}
	for t in posicoes:
		var chave := Vector2i(floori(t.origin.x / PEDACO), floori(t.origin.z / PEDACO))
		if not grupos.has(chave):
			grupos[chave] = []
		grupos[chave].append(t)
	for chave in grupos:
		var centro := Vector3((chave.x + 0.5) * PEDACO, 0, (chave.y + 0.5) * PEDACO)
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh
		mm.instance_count = grupos[chave].size()
		for i in grupos[chave].size():
			var t: Transform3D = grupos[chave][i]
			mm.set_instance_transform(i, Transform3D(t.basis, t.origin - centro))
		var no := MultiMeshInstance3D.new()
		no.multimesh = mm
		no.material_override = mat
		no.position = centro
		no.visibility_range_end = longe + PEDACO * 0.7
		if not sombra:
			no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(no)
