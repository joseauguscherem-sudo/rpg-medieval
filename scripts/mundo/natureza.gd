class_name Natureza
## Fábrica da natureza: pinta as texturas (folhas, agulhas, capim, chão, pedra) e monta os
## modelos (árvores, arbustos, samambaias, flores, pedras). Tudo feito uma vez e guardado.

static var _guardado := {}


static func _uma_vez(chave: String, fazer: Callable) -> Variant:
	if not _guardado.has(chave):
		_guardado[chave] = fazer.call()
	return _guardado[chave]


static func limpar() -> void:
	_guardado.clear()


# ---------------------------------------------------------------- pintura

static func _textura(img: Image) -> ImageTexture:
	img.fix_alpha_edges()
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


## Uma folha: elipse com a nervura mais clara.
static func _folha(img: Image, centro: Vector2, angulo: float, comp: float, larg: float, cor: Color, dobra := false) -> void:
	var eixo := Vector2.from_angle(angulo)
	var lado := eixo.orthogonal()
	var alcance := ceili(comp)
	var w := img.get_width()
	var h := img.get_height()
	for dy in range(-alcance, alcance + 1):
		for dx in range(-alcance, alcance + 1):
			var d := Vector2(dx, dy)
			var u := d.dot(eixo) / comp
			var v := d.dot(lado) / larg
			if u * u + v * v * (1.0 + 0.8 * maxf(0.0, u)) > 1.0:
				continue
			var tom := cor
			if absf(v) < 0.14:
				tom = cor.lightened(0.18)
			elif v > 0.0:
				tom = cor.darkened(0.12)
			var x := int(centro.x) + dx
			var y := int(centro.y) + dy
			if dobra:               # textura que se repete: dá a volta nas bordas
				img.set_pixel(posmod(x, w), posmod(y, h), tom)
			elif x >= 0 and y >= 0 and x < w and y < h:
				img.set_pixel(x, y, tom)


static func _risco(img: Image, de: Vector2, ate: Vector2, grossura: float, cor: Color, dobra := false) -> void:
	var passos := ceili(de.distance_to(ate)) + 1
	var w := img.get_width()
	var h := img.get_height()
	for i in passos + 1:
		var f := float(i) / passos
		var p := de.lerp(ate, f)
		var r := maxf(0.5, grossura * (1.0 - f * 0.75))
		for dy in range(-ceili(r), ceili(r) + 1):
			for dx in range(-ceili(r), ceili(r) + 1):
				if Vector2(dx, dy).length() > r:
					continue
				var x := int(p.x) + dx
				var y := int(p.y) + dy
				if dobra:
					img.set_pixel(posmod(x, w), posmod(y, h), cor)
				elif x >= 0 and y >= 0 and x < w and y < h:
					img.set_pixel(x, y, cor)


static func folhas_de_carvalho() -> Texture2D:
	return _uma_vez("t_carvalho", func():
		var rng := RandomNumberGenerator.new()
		rng.seed = 11
		var img := Image.create(256, 256, false, Image.FORMAT_RGBA8)
		for i in 150:
			var a := rng.randf() * TAU
			var r := sqrt(rng.randf()) * 104.0
			var onde := Vector2(128, 128) + Vector2(cos(a), sin(a)) * r
			var claro := float(i) / 150.0
			var cor := Color(0.13, 0.27, 0.09).lerp(Color(0.43, 0.6, 0.18), claro * rng.randf_range(0.6, 1.0))
			_folha(img, onde, a + rng.randf_range(-0.9, 0.9), rng.randf_range(13, 21), rng.randf_range(6, 10), cor)
		return _textura(img))


static func galho_de_pinheiro() -> Texture2D:
	return _uma_vez("t_pinheiro", func():
		var rng := RandomNumberGenerator.new()
		rng.seed = 5
		var img := Image.create(256, 256, false, Image.FORMAT_RGBA8)
		_risco(img, Vector2(0, 128), Vector2(240, 128), 4.0, Color(0.2, 0.13, 0.08))
		for i in 300:
			var t := rng.randf()
			var base := Vector2(lerpf(4, 238, t), 128)
			var comp := lerpf(104, 22, t) * rng.randf_range(0.65, 1.05)
			var lado := 1.0 if i % 2 == 0 else -1.0
			var fim := base + Vector2(comp * rng.randf_range(0.35, 0.8), lado * comp * rng.randf_range(0.55, 0.95))
			var cor := Color(0.07, 0.2, 0.14).lerp(Color(0.25, 0.46, 0.24), rng.randf())
			_risco(img, base, fim, 2.6, cor)
		return _textura(img))


static func tufo_de_capim() -> Texture2D:
	return _uma_vez("t_capim", func():
		var rng := RandomNumberGenerator.new()
		rng.seed = 9
		var img := Image.create(128, 128, false, Image.FORMAT_RGBA8)
		for i in 34:
			var base := Vector2(64 + rng.randf_range(-34, 34), 127)
			var meio := base + Vector2(rng.randf_range(-16, 16), -rng.randf_range(35, 75))
			var ponta := meio + Vector2(rng.randf_range(-24, 24), -rng.randf_range(10, 48))
			var cor := Color(0.18, 0.34, 0.1).lerp(Color(0.6, 0.72, 0.25), rng.randf())
			_risco(img, base, meio, 2.8, cor)
			_risco(img, meio, ponta, 1.7, cor.lightened(0.12))
		return _textura(img))


static func fronde() -> Texture2D:
	return _uma_vez("t_fronde", func():
		var img := Image.create(128, 256, false, Image.FORMAT_RGBA8)
		_risco(img, Vector2(64, 255), Vector2(64, 14), 3.0, Color(0.2, 0.34, 0.1))
		for i in 17:
			var f := i / 16.0
			var y := lerpf(238, 20, f)
			var comp := lerpf(34, 8, f)
			var cor := Color(0.16, 0.4, 0.14).lerp(Color(0.42, 0.62, 0.2), f)
			for s in [-1.0, 1.0]:
				var a: float = -PI / 2.0 + s * 1.15
				_folha(img, Vector2(64, y) + Vector2.from_angle(a) * comp * 0.9, a, comp, comp * 0.26, cor)
		return _textura(img))


static func flor() -> Texture2D:
	return _uma_vez("t_flor", func():
		var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
		for i in 6:
			var a := TAU * i / 6.0
			_folha(img, Vector2(32, 32) + Vector2.from_angle(a) * 15.0, a, 15.0, 8.0, Color(0.96, 0.96, 0.96))
		_folha(img, Vector2(32, 32), 0.0, 8.0, 8.0, Color(1.0, 0.8, 0.2))
		return _textura(img))


## Texturas de chão e de superfície, que se repetem sem emenda.
static func _ruido_imagem(tam: int, frequencia: float, semente: int) -> Image:
	var r := FastNoiseLite.new()
	r.seed = semente
	r.frequency = frequencia
	r.fractal_octaves = 4
	return r.get_seamless_image(tam, tam)


static func _base(tam: int, semente: int, frequencia: float, escura: Color, clara: Color) -> Image:
	var ruido := _ruido_imagem(tam, frequencia, semente)
	var img := Image.create(tam, tam, false, Image.FORMAT_RGBA8)
	for y in tam:
		for x in tam:
			img.set_pixel(x, y, escura.lerp(clara, ruido.get_pixel(x, y).r))
	return img


static func chao(qual: String) -> Texture2D:
	return _uma_vez("c_" + qual, func():
		var rng := RandomNumberGenerator.new()
		rng.seed = hash(qual)
		var img: Image
		match qual:
			"grama":
				img = _base(256, 21, 0.02, Color(0.13, 0.24, 0.08), Color(0.3, 0.45, 0.14))
				for i in 1500:
					var p := Vector2(rng.randf() * 256, rng.randf() * 256)
					var cor := Color(0.2, 0.34, 0.09).lerp(Color(0.52, 0.66, 0.22), rng.randf())
					_risco(img, p, p + Vector2(rng.randf_range(-4, 4), -rng.randf_range(5, 11)), 1.1, cor, true)
			"folhas":
				img = _base(256, 22, 0.025, Color(0.13, 0.1, 0.06), Color(0.3, 0.24, 0.12))
				var tons := [Color(0.5, 0.33, 0.12), Color(0.42, 0.22, 0.08), Color(0.4, 0.4, 0.14), Color(0.57, 0.45, 0.18)]
				for i in 520:
					var p := Vector2(rng.randf() * 256, rng.randf() * 256)
					_folha(img, p, rng.randf() * TAU, rng.randf_range(4, 8), rng.randf_range(2, 4), (tons[i % 4] as Color).darkened(rng.randf() * 0.25), true)
			"terra":
				img = _base(256, 23, 0.018, Color(0.29, 0.2, 0.12), Color(0.55, 0.42, 0.26))
				for i in 380:
					var p := Vector2(rng.randf() * 256, rng.randf() * 256)
					var r := rng.randf_range(1.2, 4.0)
					_folha(img, p + Vector2(0, 1), 0.0, r, r * 0.75, Color(0.17, 0.12, 0.08), true)
					_folha(img, p, 0.0, r * 0.85, r * 0.62, Color(0.55, 0.48, 0.38).darkened(rng.randf() * 0.35), true)
			"pedra":
				img = _base(256, 24, 0.016, Color(0.27, 0.28, 0.3), Color(0.62, 0.61, 0.58))
				for i in 46:
					var p := Vector2(rng.randf() * 256, rng.randf() * 256)
					for k in 3:
						var q := p + Vector2(rng.randf_range(-18, 18), rng.randf_range(-14, 14))
						_risco(img, p, q, 1.2, Color(0.17, 0.17, 0.19), true)
						p = q
			"musgo":
				img = _base(256, 25, 0.04, Color(0.13, 0.25, 0.05), Color(0.42, 0.56, 0.13))
				for i in 1300:
					var p := Vector2(rng.randf() * 256, rng.randf() * 256)
					_folha(img, p, rng.randf() * TAU, 2.6, 1.6, Color(0.24, 0.42, 0.07).lerp(Color(0.6, 0.72, 0.2), rng.randf()), true)
			"casca":
				img = _base(256, 26, 0.012, Color(0.14, 0.09, 0.06), Color(0.36, 0.26, 0.17))
				for i in 260:
					var p := Vector2(rng.randf() * 256, rng.randf() * 256)
					_risco(img, p, p + Vector2(rng.randf_range(-3, 3), rng.randf_range(16, 52)), 1.6, Color(0.09, 0.06, 0.04).lerp(Color(0.44, 0.33, 0.22), float(i % 3) / 2.0), true)
			"betula":
				img = _base(256, 27, 0.02, Color(0.62, 0.62, 0.58), Color(0.9, 0.89, 0.83))
				for i in 110:
					var p := Vector2(rng.randf() * 256, rng.randf() * 256)
					_risco(img, p, p + Vector2(rng.randf_range(8, 30), rng.randf_range(-1, 1)), 2.2, Color(0.15, 0.13, 0.11), true)
		img.generate_mipmaps()
		return ImageTexture.create_from_image(img))


static func ruido() -> Texture2D:
	return _uma_vez("ruido", func():
		var img := _ruido_imagem(256, 0.018, 99)
		img.generate_mipmaps()
		return ImageTexture.create_from_image(img))


static func ondas() -> Texture2D:
	return _uma_vez("ondas", func():
		var img := _ruido_imagem(256, 0.035, 41)
		img.convert(Image.FORMAT_RGBA8)
		img.bump_map_to_normal_map(5.0)
		img.generate_mipmaps()
		return ImageTexture.create_from_image(img))


# ---------------------------------------------------------------- materiais

static func material_folha(textura: Texture2D, tom := Color.WHITE, vento := 0.12, some_de_perto := 0.0) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = preload("res://scripts/mundo/shaders/folha.gdshader")
	m.set_shader_parameter("desenho", textura)
	m.set_shader_parameter("tom", tom)
	m.set_shader_parameter("vento", vento)
	m.set_shader_parameter("some_de_perto", some_de_perto)
	return m


static func material_rocha(quanto_musgo := 0.55) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = preload("res://scripts/mundo/shaders/rocha.gdshader")
	m.set_shader_parameter("pedra", chao("pedra"))
	m.set_shader_parameter("musgo", chao("musgo"))
	m.set_shader_parameter("ruido", ruido())
	m.set_shader_parameter("quanto_musgo", quanto_musgo)
	return m


static func material_casca(qual := "casca", some := true) -> StandardMaterial3D:
	return _uma_vez("casca_%s_%s" % [qual, some], func():
		var m := StandardMaterial3D.new()
		m.albedo_texture = chao(qual)
		m.roughness = 1.0
		if some:          # tronco colado na câmera some, senão tampa a tela
			m.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_DITHER
			m.distance_fade_min_distance = 2.8
			m.distance_fade_max_distance = 3.1
		return m)


# ---------------------------------------------------------------- modelos

## Um retângulo no espaço. "vento_pe" e "vento_topo" dizem quanto cada ponta balança.
static func _carta(st: SurfaceTool, pe: Vector3, eixo: Vector3, lado: Vector3, normal: Vector3, deitada := false, vento_pe := 0.0, vento_topo := 1.0) -> void:
	var cantos := [pe - lado, pe + lado, pe + eixo + lado, pe + eixo - lado]
	var uvs := [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]
	if deitada:       # o desenho cresce da esquerda pra direita (galhos de pinheiro)
		uvs = [Vector2(0, 0), Vector2(0, 1), Vector2(1, 1), Vector2(1, 0)]
	var pesos := [vento_pe, vento_pe, vento_topo, vento_topo]
	for i in [0, 1, 2, 0, 2, 3]:
		st.set_normal(normal)
		st.set_uv(uvs[i])
		st.set_uv2(Vector2(pesos[i], 0))
		st.add_vertex(cantos[i])


## Tronco ou galho: tubo que afina, de "de" até "ate".
static func _tubo(st: SurfaceTool, de: Vector3, ate: Vector3, raio_de: float, raio_ate: float, lados := 7) -> void:
	var eixo := (ate - de).normalized()
	var u := eixo.cross(Vector3.FORWARD if absf(eixo.z) < 0.9 else Vector3.RIGHT).normalized()
	var v := eixo.cross(u)
	var comp := de.distance_to(ate)
	for i in lados:
		var a0 := TAU * i / lados
		var a1 := TAU * (i + 1) / lados
		var d0 := u * cos(a0) + v * sin(a0)
		var d1 := u * cos(a1) + v * sin(a1)
		var cantos := [de + d0 * raio_de, de + d1 * raio_de, ate + d1 * raio_ate, ate + d0 * raio_ate]
		var normais := [d0, d1, d1, d0]
		var uvs := [Vector2(float(i) / lados * 2.0, 0), Vector2(float(i + 1) / lados * 2.0, 0),
			Vector2(float(i + 1) / lados * 2.0, comp * 0.35), Vector2(float(i) / lados * 2.0, comp * 0.35)]
		for k in [0, 2, 1, 0, 3, 2]:
			st.set_normal(normais[k])
			st.set_uv(uvs[k])
			st.add_vertex(cantos[k])


static func _juntar(partes: Array) -> ArrayMesh:
	var malha := ArrayMesh.new()
	for parte in partes:
		var st: SurfaceTool = parte[0]
		st.set_material(parte[1])
		st.commit(malha)
	return malha


static func _novo() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


static func pinheiro(variante: int) -> ArrayMesh:
	return _uma_vez("pinheiro%d" % variante, func():
		var rng := RandomNumberGenerator.new()
		rng.seed = 100 + variante
		var altura := 7.5 + variante * 1.4
		var tronco := _novo()
		_tubo(tronco, Vector3.ZERO, Vector3(0, altura * 0.92, 0), 0.3, 0.05)
		var copa := _novo()
		var andares := 8 + variante
		for i in andares:
			var f := float(i) / (andares - 1)
			var y := lerpf(1.7, altura - 0.9, f)
			var raio := lerpf(2.5 + variante * 0.18, 0.55, f)
			var ramos := 8 if i < andares - 2 else 5
			for k in ramos:
				var a := TAU * k / ramos + i * 0.83 + rng.randf_range(-0.18, 0.18)
				var rumo := Vector3(cos(a), 0, sin(a))
				var eixo := (rumo + Vector3.DOWN * rng.randf_range(0.18, 0.42)).normalized() * raio * rng.randf_range(0.85, 1.12)
				var lado := rumo.cross(Vector3.UP).normalized().rotated(rumo, rng.randf_range(-0.55, 0.55)) * raio * 0.42
				_carta(copa, Vector3(0, y + rng.randf_range(-0.15, 0.15), 0), eixo, lado, (rumo * 0.55 + Vector3.UP * 0.8).normalized(), true, 0.0, 0.5)
		for k in 3:
			var lado := Vector3(0.5, 0, 0).rotated(Vector3.UP, k * PI / 3.0)
			_carta(copa, Vector3(0, altura - 1.3, 0), Vector3(0, 1.8, 0), lado, Vector3.UP, false, 0.2, 0.8)
		return _juntar([[tronco, material_casca()], [copa, material_folha(galho_de_pinheiro(), Color.WHITE, 0.1, 3.4)]]))


static func _copa(st: SurfaceTool, centro: Vector3, raios: Vector3, quantas: int, tam: float, rng: RandomNumberGenerator) -> void:
	for i in quantas:
		var z := rng.randf_range(-0.85, 1.0)
		var a := rng.randf() * TAU
		var r := sqrt(1.0 - z * z)
		var fora := Vector3(cos(a) * r, z, sin(a) * r)
		var onde := centro + fora * raios * rng.randf_range(0.55, 0.95)
		var lado := fora.cross(Vector3.UP).normalized() * tam * 0.5 * rng.randf_range(0.8, 1.2)
		if lado.length() < 0.1:
			lado = Vector3.RIGHT * tam * 0.5
		var cima := lado.cross(fora).normalized().rotated(fora, rng.randf_range(-1.2, 1.2)) * tam
		lado = cima.cross(fora).normalized() * tam * 0.5
		# a luz bate como se a copa fosse redonda
		_carta(st, onde - cima * 0.5, cima, lado, (fora + Vector3.UP * 0.6).normalized(), false, 0.45, 1.0)


static func carvalho(variante: int) -> ArrayMesh:
	return _uma_vez("carvalho%d" % variante, func():
		var rng := RandomNumberGenerator.new()
		rng.seed = 200 + variante
		var tronco := _novo()
		var folhas := _novo()
		var topo := Vector3(rng.randf_range(-0.3, 0.3), 3.3 + variante * 0.5, rng.randf_range(-0.3, 0.3))
		_tubo(tronco, Vector3.ZERO, topo, 0.42, 0.24, 8)
		_tubo(tronco, Vector3(0, 0.55, 0), Vector3(0, -0.05, 0), 0.42, 0.62, 8)      # raiz alargada
		_copa(folhas, topo + Vector3(0, 2.0, 0), Vector3(2.5, 1.9, 2.5), 52, 1.75, rng)
		for k in 3:
			var a := TAU * k / 3.0 + variante
			var ponta := topo + Vector3(cos(a) * 2.0, rng.randf_range(0.7, 1.5), sin(a) * 2.0)
			_tubo(tronco, topo - Vector3(0, 0.5, 0), ponta, 0.19, 0.07, 6)
			_copa(folhas, ponta + Vector3(0, 0.4, 0), Vector3(1.5, 1.1, 1.5), 16, 1.35, rng)
		return _juntar([[tronco, material_casca()], [folhas, material_folha(folhas_de_carvalho(), Color.WHITE, 0.16, 3.4)]]))


static func betula() -> ArrayMesh:
	return _uma_vez("betula", func():
		var rng := RandomNumberGenerator.new()
		rng.seed = 301
		var tronco := _novo()
		var folhas := _novo()
		_tubo(tronco, Vector3.ZERO, Vector3(0.2, 5.6, 0.1), 0.2, 0.07)
		_copa(folhas, Vector3(0.2, 5.4, 0.1), Vector3(1.5, 2.2, 1.5), 40, 1.2, rng)
		return _juntar([[tronco, material_casca("betula")], [folhas, material_folha(folhas_de_carvalho(), Color(1.5, 1.35, 0.6), 0.2, 3.4)]]))


static func arvore_seca() -> ArrayMesh:
	return _uma_vez("seca", func():
		var rng := RandomNumberGenerator.new()
		rng.seed = 55
		var st := _novo()
		_tubo(st, Vector3.ZERO, Vector3(0.1, 3.6, 0), 0.34, 0.12)
		for k in 5:
			var base := Vector3(0.05, 1.6 + k * 0.5, 0)
			var a := k * 2.3
			var ponta := base + Vector3(cos(a) * 1.4, rng.randf_range(0.4, 1.1), sin(a) * 1.4)
			_tubo(st, base, ponta, 0.11, 0.02, 5)
			_tubo(st, base.lerp(ponta, 0.6), ponta + Vector3(0, 0.7, 0.3), 0.045, 0.01, 4)
		return _juntar([[st, material_casca()]]))


static func arbusto(variante: int) -> ArrayMesh:
	return _uma_vez("arbusto%d" % variante, func():
		var rng := RandomNumberGenerator.new()
		rng.seed = 400 + variante
		var st := _novo()
		_copa(st, Vector3(0, 0.42, 0), Vector3(0.75, 0.5, 0.75), 18, 0.7, rng)
		var tom := Color(0.9, 1.0, 0.85) if variante == 0 else Color(1.15, 1.1, 0.7)
		return _juntar([[st, material_folha(folhas_de_carvalho(), tom, 0.08)]]))


static func capim() -> ArrayMesh:
	return _uma_vez("capim", func():
		var st := _novo()
		for k in 3:
			var lado := Vector3(0.42, 0, 0).rotated(Vector3.UP, k * PI / 3.0)
			_carta(st, Vector3(0, -0.03, 0), Vector3(0, 0.55, 0), lado, Vector3.UP, false, 0.0, 1.0)
		return _juntar([[st, material_folha(tufo_de_capim(), Color.WHITE, 0.09)]]))


static func samambaia() -> ArrayMesh:
	return _uma_vez("samambaia", func():
		var st := _novo()
		for k in 8:
			var a := TAU * k / 8.0
			var rumo := Vector3(cos(a), 0, sin(a))
			var lado := rumo.cross(Vector3.UP) * 0.2
			var meio := rumo * 0.38 + Vector3.UP * 0.5
			var ponta := rumo * 0.9 + Vector3.UP * 0.36
			# duas partes: sobe e depois arqueia
			var cantos := [-lado, lado, meio + lado, meio - lado, meio - lado, meio + lado, ponta + lado, ponta - lado]
			var uvs := [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0.5), Vector2(0, 0.5), Vector2(0, 0.5), Vector2(1, 0.5), Vector2(1, 0), Vector2(0, 0)]
			for i in [0, 1, 2, 0, 2, 3, 4, 5, 6, 4, 6, 7]:
				st.set_normal(Vector3.UP)
				st.set_uv(uvs[i])
				st.set_uv2(Vector2(0.0 if i < 2 else 0.7, 0))
				st.add_vertex(cantos[i])
		return _juntar([[st, material_folha(fronde(), Color.WHITE, 0.05)]]))


static func canteiro_de_flores(variante: int) -> ArrayMesh:
	return _uma_vez("flores%d" % variante, func():
		var rng := RandomNumberGenerator.new()
		rng.seed = 500 + variante
		var st := _novo()
		var talo := _novo()
		for i in 7:
			var base := Vector3(rng.randf_range(-0.45, 0.45), 0, rng.randf_range(-0.45, 0.45))
			var altura := rng.randf_range(0.18, 0.38)
			_carta(talo, base, Vector3(0, altura, 0), Vector3(0.09, 0, 0), Vector3.UP)
			_carta(st, base + Vector3(0, altura, -0.08), Vector3(0, 0.03, 0.16), Vector3(0.08, 0, 0), Vector3.UP, false, 0.6, 0.6)
		var tons := [Color(1.0, 0.95, 0.9), Color(1.0, 0.75, 0.25), Color(0.65, 0.55, 1.0)]
		return _juntar([[talo, material_folha(tufo_de_capim(), Color.WHITE, 0.07)], [st, material_folha(flor(), tons[variante], 0.07)]]))


static func pedregulho(variante: int) -> ArrayMesh:
	return _uma_vez("pedra%d" % variante, func():
		var esfera := SphereMesh.new()
		esfera.radius = 1.0
		esfera.height = 2.0
		esfera.radial_segments = 14
		esfera.rings = 8
		var dados := esfera.get_mesh_arrays()
		var pontos: PackedVector3Array = dados[Mesh.ARRAY_VERTEX]
		var indices: PackedInt32Array = dados[Mesh.ARRAY_INDEX]
		var ruidoso := FastNoiseLite.new()
		ruidoso.seed = 600 + variante
		ruidoso.frequency = 0.75
		var st := _novo()
		st.set_smooth_group(-1)              # faces retas, jeito de pedra
		for i in indices:
			var p: Vector3 = pontos[i]
			var empurra := 1.0 + ruidoso.get_noise_3dv(p * 1.4) * 0.65
			p *= empurra
			p.y *= 0.72
			st.add_vertex(p)
		st.generate_normals()
		return _juntar([[st, material_rocha(0.85)]]))


static func tronco_caido() -> ArrayMesh:
	return _uma_vez("caido", func():
		var st := _novo()
		_tubo(st, Vector3(-1.7, 0.3, 0), Vector3(1.7, 0.34, 0.1), 0.34, 0.27, 9)
		_tubo(st, Vector3(0.5, 0.45, 0), Vector3(0.9, 1.0, 0.35), 0.11, 0.04, 5)
		return _juntar([[st, material_casca("casca", false)]]))


static func cogumelos() -> ArrayMesh:
	return _uma_vez("cogumelos", func():
		var rng := RandomNumberGenerator.new()
		rng.seed = 77
		var pe := _novo()
		var chapeu := _novo()
		for i in 5:
			var base := Vector3(rng.randf_range(-0.25, 0.25), 0, rng.randf_range(-0.25, 0.25))
			var alt := rng.randf_range(0.09, 0.2)
			_tubo(pe, base, base + Vector3(0, alt, 0), 0.025, 0.02, 5)
			_tubo(chapeu, base + Vector3(0, alt - 0.01, 0), base + Vector3(0, alt + 0.06, 0), 0.085, 0.01, 8)
		var claro := StandardMaterial3D.new()
		claro.albedo_color = Color(0.86, 0.82, 0.7)
		var vermelho := StandardMaterial3D.new()
		vermelho.albedo_color = Color(0.72, 0.2, 0.12)
		vermelho.cull_mode = BaseMaterial3D.CULL_DISABLED
		return _juntar([[pe, claro], [chapeu, vermelho]]))
