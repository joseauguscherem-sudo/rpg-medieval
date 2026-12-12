class_name RegiaoBase
extends MundoBase
## Ferramentas pra construir um lugar do mundo. As posições são as do mundo; a altura do chão
## vem de Relevo.

const ADERECOS := "res://assets/3d/aderecos/"

var id := ""
var jogador: Jogador
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = hash(id)
	montar()


func montar() -> void:
	pass


## O meio do lugar, no chão.
func centro() -> Vector3:
	var c: Vector2 = Relevo.LUGARES[id]["c"]
	return Relevo.no_chao(c.x, c.y, 0.0)


## Ponto no chão a partir de um deslocamento do meio.
func em(base: Vector3, x: float, z: float, acima := 0.0) -> Vector3:
	return Vector3(base.x + x, Relevo.altura(base.x + x, base.z + z) + acima, base.z + z)


# ---------------------------------------------------------------- formas

func peca(mesh: Mesh, pos: Vector3, mat: Material, longe := 200.0, sombra := true) -> MeshInstance3D:
	return malha(self, mesh, pos, mat, longe, sombra)


## Caixa visível e sólida, com giro nos três eixos.
func caixa(tam: Vector3, pos: Vector3, mat: Material, giro := Vector3.ZERO, solida := true, longe := 220.0) -> MeshInstance3D:
	if not solida:
		var m := peca(caixa_mesh(tam), pos, mat, longe)
		m.rotation = giro
		return m
	var corpo := solido(forma_caixa(tam), pos)
	corpo.rotation = giro
	return malha(corpo, caixa_mesh(tam), Vector3.ZERO, mat, longe)


func cilindro(raio_cima: float, raio_baixo: float, altura: float, pos: Vector3, mat: Material, solida := true, lados := 10, longe := 220.0) -> MeshInstance3D:
	if solida:
		var corpo := solido(forma_cilindro(maxf(raio_cima, raio_baixo), altura), pos)
		return malha(corpo, cilindro_mesh(raio_cima, raio_baixo, altura, lados), Vector3.ZERO, mat, longe)
	return peca(cilindro_mesh(raio_cima, raio_baixo, altura, lados), pos, mat, longe)


## Torre de pedra de 4 m (peças do kit) com colisão e marca no mapa.
func torre_de_pedra(base: Vector3, andares: int, giro := 0.0, com_telhado := true, tom := Color.WHITE, longe := 600.0) -> void:
	var o := Obra.new(int(base.x * 7.0 + base.z))
	var t := Transform3D(Basis(Vector3.UP, giro), base)
	o.tingir(tom)
	o.torre(t, andares, com_telhado)
	o.fechar(self, longe)
	var corpo := Obra.solido(self, Vector3(4.4, andares * 3.0 + 0.4, 4.4), t)
	marcar_no_mapa(corpo, Vector2(4.4, 4.4), Color(0.6, 0.58, 0.55))


## Casa do kit com colisão e marca no mapa. "giro": a porta olha pro +Z.
func casa_do_kit(base: Vector3, giro: float, larg: int, fundo: int, andares: int, estilo: String, tom := Color.WHITE, chamine := true) -> void:
	var o := Obra.new(int(base.x * 13.0 + base.z * 3.0))
	var t := Transform3D(Basis(Vector3.UP, giro), base)
	o.tingir(tom)
	o.casa(t, larg, fundo, andares, estilo, chamine)
	o.fechar(self, 320.0)
	var corpo := Obra.solido(self, Vector3(larg, andares * 3.0 + 0.4, fundo), t)
	marcar_no_mapa(corpo, Vector2(larg, fundo), Color(0.72, 0.42, 0.3))


func placa(pos: Vector3, texto: String, giro := 0.0) -> void:
	var madeira := Obra.madeira()
	peca(caixa_mesh(Vector3(0.18, 1.9, 0.18)), pos + Vector3.UP * 0.95, madeira, 60.0)
	var tabua := peca(caixa_mesh(Vector3(maxf(2.6, texto.length() * 0.14), 0.6, 0.09)), pos + Vector3.UP * 1.75, madeira, 60.0)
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


func luz(pos: Vector3, tom: Color, energia := 1.5, alcance := 9.0) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = pos
	l.light_color = tom
	l.light_energy = energia
	l.omni_range = alcance
	l.distance_fade_enabled = true
	l.distance_fade_begin = 45.0
	l.distance_fade_length = 15.0
	add_child(l)
	return l


## Fogueira: lenha, pedras, chama e um pouco de luz.
func fogueira(pos: Vector3, tamanho := 1.0, cor_da_chama := Color("#ff8a2a")) -> void:
	var lenha := Obra.madeira()
	for i in 5:
		var tora := peca(cilindro_mesh(0.09 * tamanho, 0.09 * tamanho, 1.1 * tamanho, 6), pos + Vector3(0, 0.14 * tamanho, 0), lenha, 80.0)
		tora.rotation = Vector3(PI / 2.0 - 0.35, TAU * i / 5.0, 0)
	for i in 8:
		var a := TAU * i / 8.0
		peca(Natureza.pedregulho(i % 3), pos + Vector3(cos(a), 0.08, sin(a)) * 0.78 * tamanho, Natureza.material_rocha(0.1), 80.0).scale = Vector3.ONE * 0.2 * tamanho
	var fogo := Efeitos.particulas(cor_da_chama, 40, 0.28 * tamanho, 0.8, 0.16 * tamanho)
	fogo.gravity = Vector3(0, 2.2, 0)
	fogo.lifetime = 0.8
	fogo.position = pos + Vector3.UP * 0.3 * tamanho
	fogo.visibility_range_end = 120.0
	add_child(fogo)
	luz(pos + Vector3.UP * 1.0 * tamanho, cor_da_chama.lightened(0.15), 1.6, 8.0 * tamanho)


## Poste com chama.
func tocha(pos: Vector3, cor_da_chama := Color("#ff9a34"), alto := 2.2) -> void:
	peca(cilindro_mesh(0.06, 0.1, alto, 6), pos + Vector3.UP * alto / 2.0, Obra.madeira(), 80.0)
	peca(cilindro_mesh(0.16, 0.09, 0.22, 6), pos + Vector3.UP * (alto + 0.05), cor(Color(0.2, 0.17, 0.15)), 80.0)
	var f := Efeitos.particulas(cor_da_chama, 18, 0.08, 0.4, 0.12)
	f.gravity = Vector3(0, 1.8, 0)
	f.lifetime = 0.6
	f.position = pos + Vector3.UP * (alto + 0.2)
	f.visibility_range_end = 90.0
	add_child(f)
	luz(pos + Vector3.UP * (alto + 0.5), cor_da_chama, 1.3, 7.0)


## Pano pendurado que balança.
func bandeira(topo: Vector3, giro: float, tinta: Color, alto := 2.6, longe := 220.0) -> void:
	var pivo := Node3D.new()
	pivo.position = topo
	pivo.rotation.y = giro
	add_child(pivo)
	var m := StandardMaterial3D.new()
	m.albedo_color = tinta
	m.roughness = 1.0
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var pano := PlaneMesh.new()
	pano.size = Vector2(alto * 0.45, alto)
	pano.orientation = PlaneMesh.FACE_Z
	var folha := MeshInstance3D.new()
	folha.mesh = pano
	folha.material_override = m
	folha.position = Vector3(0, -alto / 2.0, 0.07)
	folha.visibility_range_end = longe
	pivo.add_child(folha)
	var t := pivo.create_tween().set_loops()
	t.tween_property(pivo, "rotation:x", 0.15, 1.2 + _rng.randf() * 0.6).set_trans(Tween.TRANS_SINE)
	t.tween_property(pivo, "rotation:x", -0.06, 1.4 + _rng.randf() * 0.5).set_trans(Tween.TRANS_SINE)


## Fumaça subindo (chaminé pequena ou coluna que se vê de longe).
func fumaca(pos: Vector3, tinta := Color(0.8, 0.8, 0.84, 0.35), tamanho := 0.45, subida := 0.7, vida := 4.0, longe := 130.0, quantas := 26) -> CPUParticles3D:
	var f := Efeitos.particulas(tinta, quantas, tamanho * 0.5, tamanho * 0.4, tamanho)
	f.gravity = Vector3(0.25, subida, 0.12)
	f.lifetime = vida
	f.preprocess = vida
	f.position = pos
	f.visibility_range_end = longe
	add_child(f)
	return f


## Cristal pontudo que brilha.
func cristal(pos: Vector3, altura: float, tinta: Color, solido_tambem := false) -> void:
	var m := brilhante(tinta, 1.2)
	m.albedo_color.a = 0.85
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var giro := Vector3(_rng.randf_range(-0.2, 0.2), _rng.randf() * TAU, _rng.randf_range(-0.2, 0.2))
	var ponta := peca(cilindro_mesh(0.0, altura * 0.16, altura * 0.65, 6), pos + Vector3.UP * altura * 0.68, m, 200.0)
	ponta.rotation = giro
	var pe := peca(cilindro_mesh(altura * 0.16, altura * 0.07, altura * 0.35, 6), pos + Vector3.UP * altura * 0.18, m, 200.0)
	pe.rotation = giro
	if solido_tambem:
		solido(forma_cilindro(altura * 0.15, altura), pos + Vector3.UP * altura * 0.5)


## Tenda de lona, com a boca virada pro +Z (antes do giro).
func tenda(pos: Vector3, giro: float, tinta: Color, escala := 1.0) -> void:
	var w := 1.9 * escala
	var h := 2.3 * escala
	var d := 1.9 * escala
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tri := func(a: Vector3, b: Vector3, c: Vector3, tom: Color):
		var n := (c - a).cross(b - a).normalized()
		for v: Vector3 in [a, b, c]:
			st.set_color(tom)
			st.set_normal(n)
			st.add_vertex(v)
	for s in [-1.0, 1.0]:
		var topo_f := Vector3(0, h, d)
		var topo_t := Vector3(0, h, -d)
		var pe_f := Vector3(s * w, 0, d)
		var pe_t := Vector3(s * w, 0, -d)
		tri.call(topo_f, pe_f, pe_t, tinta)
		tri.call(topo_f, pe_t, topo_t, tinta)
		# abas da boca
		tri.call(Vector3(0, h, d), Vector3(s * 0.45 * w, 0, d + 0.35 * escala), Vector3(s * w, 0, d), tinta.darkened(0.15))
	tri.call(Vector3(0, h, -d), Vector3(-w, 0, -d), Vector3(w, 0, -d), tinta.darkened(0.2))
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = 1.0
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var no := peca(st.commit(), pos, m, 200.0)
	no.rotation.y = giro
	peca(cilindro_mesh(0.06, 0.06, h + 0.5, 5), pos + Basis(Vector3.UP, giro) * Vector3(0, (h + 0.5) / 2.0, d), Obra.madeira(), 80.0)
	solido(forma_caixa(Vector3(w * 1.5, h * 0.7, d * 1.8)), pos + Vector3(0, h * 0.35, 0), giro)


## Cerca de estacas pontudas entre dois pontos.
func palicada(de: Vector3, ate: Vector3, alto := 2.4, tom := Color(1, 1, 1)) -> void:
	var estacas: Array[Transform3D] = []
	var d := ate - de
	var n := maxi(1, int(Vector2(d.x, d.z).length() / 0.48))
	for i in n:
		var p := de.lerp(ate, (i + 0.5) / n)
		p.y = Relevo.altura(p.x, p.z)
		var e := _rng.randf_range(0.82, 1.16)
		var torta := Basis(Vector3(_rng.randf_range(-1, 1), 0, _rng.randf_range(-1, 1)).normalized(), _rng.randf_range(0.0, 0.08))
		estacas.append(Transform3D(torta.scaled(Vector3(1, e, 1)), p + Vector3(0, alto * e / 2.0 - 0.1, 0)))
	var mat := Obra.madeira()
	if tom != Color.WHITE:
		mat = mat.duplicate()
		(mat as BaseMaterial3D).albedo_color *= tom
	copias(cilindro_mesh(0.02, 0.25, alto, 6), mat, estacas, 200.0)
	var meio := (de + ate) / 2.0
	var plano := Vector2(d.x, d.z).length()
	solido(forma_caixa(Vector3(plano, alto + 1.0, 0.45)), Vector3(meio.x, Relevo.altura(meio.x, meio.z) + alto / 2.0, meio.z), atan2(-d.z, d.x))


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


## Material de uma cor só com brilho (cristais, lava, cogumelos).
func brilhante(tom: Color, energia := 1.6) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = tom
	m.emission_enabled = true
	m.emission = tom
	m.emission_energy_multiplier = energia
	m.roughness = 0.4
	return m


## Material de pedra do kit, tingido.
func pedra_tingida(tom: Color) -> Material:
	var m := Obra.pedra().duplicate() as BaseMaterial3D
	m.albedo_color *= tom
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE * 0.45
	return m


## Coluna antiga, inteira ou quebrada.
func coluna(pos: Vector3, alto: float, mat: Material, quebrada := false) -> void:
	var h := alto * (_rng.randf_range(0.3, 0.7) if quebrada else 1.0)
	cilindro(0.55, 0.62, h, pos + Vector3.UP * h / 2.0, mat, true, 9, 400.0)
	peca(caixa_mesh(Vector3(1.6, 0.45, 1.6)), pos + Vector3.UP * 0.22, mat, 300.0)
	if not quebrada:
		peca(caixa_mesh(Vector3(1.5, 0.4, 1.5)), pos + Vector3.UP * (h + 0.2), mat, 300.0)
	elif _rng.randf() < 0.7:
		var toco := peca(cilindro_mesh(0.52, 0.55, alto * 0.3, 9), pos + Vector3(_rng.randf_range(1.2, 2.2), 0.45, _rng.randf_range(-1.2, 1.2)), mat, 200.0)
		toco.rotation = Vector3(PI / 2.0, _rng.randf() * TAU, 0)
