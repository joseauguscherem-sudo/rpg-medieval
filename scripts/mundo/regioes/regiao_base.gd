class_name RegiaoBase
extends MundoBase
## O que toda região tem: ferramentas de construção e o "só desenha quando o jogador está perto".

const VER_ATE := 150.0              # além disso a região inteira some (60 quadros)
const ADERECOS := "res://assets/3d/aderecos/"

var id := ""
var jogador: Jogador
var _rng := RandomNumberGenerator.new()
var _relogio := 0.0


func _ready() -> void:
	_rng.seed = hash(id)
	montar()


func montar() -> void:
	pass


func _process(delta: float) -> void:
	_relogio += delta
	if _relogio < 0.5 or jogador == null or id.is_empty():
		return
	_relogio = 0.0
	visible = Regioes.distancia(id, jogador.global_position) < VER_ATE


func ret() -> Rect2:
	return Regioes.TODAS[id]["ret"]


func centro() -> Vector3:
	var c := ret().get_center()
	return Vector3(c.x, 0, c.y)


# ---------------------------------------------------------------- formas

## Mancha de chão (só visual, um dedo acima do chão sólido).
func chao(area: Rect2, mat: Material, altura := 0.015) -> void:
	var c := area.get_center()
	malha(self, caixa_mesh(Vector3(area.size.x, 0.02, area.size.y)), Vector3(c.x, altura, c.y), mat, 0.0, false)


func peca(mesh: Mesh, pos: Vector3, mat: Material, longe := 150.0, sombra := true) -> MeshInstance3D:
	return malha(self, mesh, pos, mat, longe, sombra)


## Caixa visível e sólida, com giro nos três eixos.
func caixa(tam: Vector3, pos: Vector3, mat: Material, giro := Vector3.ZERO, solida := true) -> MeshInstance3D:
	if not solida:
		var m := peca(caixa_mesh(tam), pos, mat)
		m.rotation = giro
		return m
	var corpo := solido(forma_caixa(tam), pos)
	corpo.rotation = giro
	return malha(corpo, caixa_mesh(tam), Vector3.ZERO, mat, 160.0)


func cilindro(raio_cima: float, raio_baixo: float, altura: float, pos: Vector3, mat: Material, solida := true, lados := 10) -> MeshInstance3D:
	if solida:
		var corpo := solido(forma_cilindro(maxf(raio_cima, raio_baixo), altura), pos)
		return malha(corpo, cilindro_mesh(raio_cima, raio_baixo, altura, lados), Vector3.ZERO, mat, 160.0)
	return peca(cilindro_mesh(raio_cima, raio_baixo, altura, lados), pos, mat)


## Casa com telhado de duas águas, porta e janelas.
func casa(pos: Vector3, larg: float, alt: float, fundo: float, giro: float, parede: Material, telhado: Material) -> StaticBody3D:
	var corpo := bloco(Vector3(larg, alt, fundo), pos + Vector3(0, alt / 2.0, 0), parede, giro)
	marcar_no_mapa(corpo, Vector2(larg, fundo), Color(0.72, 0.42, 0.3))
	var cume := PrismMesh.new()
	cume.size = Vector3(larg + 0.7, larg * 0.45, fundo + 0.7)
	malha(corpo, cume, Vector3(0, alt / 2.0 + larg * 0.225, 0), telhado, 160.0)
	var madeira := textura("madeira", 1.4, Color(0.7, 0.6, 0.5))
	malha(corpo, caixa_mesh(Vector3(1.1, 2.0, 0.1)), Vector3(0, -alt / 2.0 + 1.0, fundo / 2.0 + 0.05), madeira, 60.0, false)
	for x in [-larg * 0.3, larg * 0.3]:
		malha(corpo, caixa_mesh(Vector3(0.7, 0.6, 0.08)), Vector3(x, 0.2, fundo / 2.0 + 0.05), cor(Color("#f2c87a"), true), 60.0, false)
	return corpo


## Torre redonda com ameias ou telhado de cone.
func torre(pos: Vector3, raio: float, alt: float, parede: Material, telhado: Material = null) -> void:
	cilindro(raio, raio * 1.08, alt, pos + Vector3(0, alt / 2.0, 0), parede, true, 12)
	if telhado:
		peca(cilindro_mesh(0.0, raio * 1.35, raio * 2.2, 12), pos + Vector3(0, alt + raio * 1.1, 0), telhado)
	else:
		peca(cilindro_mesh(raio * 1.18, raio * 1.18, 0.5, 12), pos + Vector3(0, alt + 0.25, 0), parede)
		for i in 8:
			var a := TAU * i / 8.0
			peca(caixa_mesh(Vector3(0.7, 0.8, 0.7)), pos + Vector3(cos(a) * raio, alt + 0.9, sin(a) * raio), parede)


## Muralha reta entre dois pontos, com ameias.
func muralha(de: Vector3, ate: Vector3, alt: float, grossura: float, mat: Material) -> void:
	var meio := (de + ate) * 0.5
	var comp := de.distance_to(ate)
	var giro := atan2(-(ate - de).z, (ate - de).x)
	if comp < 0.5:
		return
	caixa(Vector3(comp, alt, grossura), meio + Vector3(0, alt / 2.0, 0), mat, Vector3(0, giro, 0))
	var passos := int(comp / 1.6)
	var dentes: Array[Transform3D] = []
	for i in passos:
		var p := de.lerp(ate, (i + 0.5) / passos)
		dentes.append(Transform3D(Basis(Vector3.UP, giro), p + Vector3(0, alt + 0.35, 0)))
	var dente := caixa_mesh(Vector3(0.8, 0.7, grossura))
	copias(dente, mat, dentes, 150.0)


func placa(pos: Vector3, texto: String, giro := 0.0) -> void:
	var madeira := textura("madeira", 1.0, Color(0.8, 0.7, 0.6))
	peca(caixa_mesh(Vector3(0.18, 1.9, 0.18)), pos + Vector3.UP * 0.95, madeira, 60.0)
	var tabua := peca(caixa_mesh(Vector3(maxf(2.6, texto.length() * 0.17), 0.6, 0.09)), pos + Vector3.UP * 1.75, madeira, 60.0)
	tabua.rotation.y = giro
	for lado in [1.0, -1.0]:
		var letreiro := Label3D.new()
		letreiro.position = Vector3(0, 0, 0.06 * lado)
		letreiro.rotation.y = 0.0 if lado > 0 else PI
		letreiro.text = texto
		letreiro.font_size = 44
		letreiro.pixel_size = 0.004
		letreiro.double_sided = false
		letreiro.outline_size = 8
		letreiro.modulate = Color("#eee1b6")
		letreiro.visibility_range_end = 40.0
		tabua.add_child(letreiro)


func luz(pos: Vector3, tom: Color, energia := 1.5, alcance := 9.0) -> void:
	var l := OmniLight3D.new()
	l.position = pos
	l.light_color = tom
	l.light_energy = energia
	l.omni_range = alcance
	l.distance_fade_enabled = true
	l.distance_fade_begin = 40.0
	l.distance_fade_length = 15.0
	add_child(l)


## Fogueira: lenha, chama e um pouco de luz.
func fogueira(pos: Vector3, tamanho := 1.0) -> void:
	var lenha := textura("madeira", 0.8, Color(0.5, 0.4, 0.32))
	for i in 5:
		var tora := peca(cilindro_mesh(0.09 * tamanho, 0.09 * tamanho, 1.1 * tamanho, 6), pos + Vector3(0, 0.14, 0), lenha, 80.0)
		tora.rotation = Vector3(PI / 2.0 - 0.35, TAU * i / 5.0, 0)
	for i in 8:
		var a := TAU * i / 8.0
		peca(Natureza.pedregulho(i % 3), pos + Vector3(cos(a), 0.08, sin(a)) * 0.75 * tamanho, Natureza.material_rocha(0.1), 80.0).scale = Vector3.ONE * 0.2 * tamanho
	var fogo := Efeitos.particulas(Color("#ff8a2a"), 40, 0.28 * tamanho, 0.8, 0.16 * tamanho)
	fogo.gravity = Vector3(0, 2.2, 0)
	fogo.lifetime = 0.8
	fogo.position = pos + Vector3.UP * 0.3
	fogo.visibility_range_end = 70.0
	add_child(fogo)
	luz(pos + Vector3.UP * 1.0, Color(1.0, 0.6, 0.25), 1.6, 8.0 * tamanho)


## Objeto do pacote de adereços (barril, bigorna, caixote...). "bloqueia" = tamanho da colisão.
func adereco(nome: String, pos: Vector3, giro := 0.0, escala := 1.0, bloqueia := Vector3.ZERO) -> Node3D:
	var no: Node3D = (load(ADERECOS + nome + ".gltf") as PackedScene).instantiate()
	no.position = pos
	no.rotation.y = giro
	no.scale = Vector3.ONE * escala
	for m: MeshInstance3D in no.find_children("*", "MeshInstance3D", true, false):
		m.visibility_range_end = 70.0
	add_child(no)
	if bloqueia != Vector3.ZERO:
		solido(forma_caixa(bloqueia), pos + Vector3(0, bloqueia.y / 2.0, 0), giro)
	return no


## Espalha cópias de uma malha pela área, fora dos retângulos em "evitar".
func espalhar(mesh: Mesh, quantas: int, area: Rect2, escala: Vector2, longe: float, evitar: Array = [], raio_solido := 0.0, mat: Material = null) -> Array[Vector2]:
	var lugares: Array[Transform3D] = []
	var pontos: Array[Vector2] = []
	var tentativas := 0
	while lugares.size() < quantas and tentativas < quantas * 4:
		tentativas += 1
		var p := Vector2(_rng.randf_range(area.position.x, area.end.x), _rng.randf_range(area.position.y, area.end.y))
		if evitar.any(func(r: Rect2): return r.has_point(p)):
			continue
		var e := _rng.randf_range(escala.x, escala.y)
		lugares.append(Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * e), Vector3(p.x, 0, p.y)))
		pontos.append(p)
		if raio_solido > 0.0:
			solido(forma_cilindro(raio_solido * e, 3.2), Vector3(p.x, 1.6, p.y), 0.0, Jogador.CAMADA_VEGETACAO)
	copias(mesh, mat, lugares, longe, raio_solido > 0.0)
	return pontos


## Material de uma cor só com brilho (cristais, lava, cogumelos).
func brilhante(tom: Color, energia := 1.6) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = tom
	m.emission_enabled = true
	m.emission = tom
	m.emission_energy_multiplier = energia
	m.roughness = 0.4
	return m


## Água parada (a mesma do lago).
func agua(area: Rect2, altura := 0.05) -> void:
	var plano := PlaneMesh.new()
	plano.size = area.size
	plano.subdivide_width = 24
	plano.subdivide_depth = 24
	var m := ShaderMaterial.new()
	m.shader = preload("res://scripts/mundo/shaders/agua.gdshader")
	m.set_shader_parameter("ondas", Natureza.ondas())
	m.set_shader_parameter("ruido", Natureza.ruido())
	var c := area.get_center()
	peca(plano, Vector3(c.x, altura, c.y), m, 0.0, false)
