class_name Terreno
extends Node3D
## O chão do mundo: malha em pedaços (detalhada perto, simples longe), colisão pela mesma
## grade de alturas, águas, lava e a parede invisível depois das montanhas da borda.

const PEDACO := 32                    # células por pedaço (96 m)
const PERTO := 190.0
const SALTO_DE_LONGE := 4

## Cor do chão de cada lugar (o campo aberto é a de fundo).
const CAMPO := Color(0.43, 0.54, 0.21)
const CORES := {
	"oakhaven": Color(0.45, 0.55, 0.26),
	"campos": Color(0.55, 0.57, 0.22),
	"floresta": Color(0.25, 0.37, 0.15),
	"pantano": Color(0.28, 0.31, 0.16),
	"mistwatch": Color(0.34, 0.44, 0.3),
	"ironford": Color(0.43, 0.49, 0.28),
	"bandidos": Color(0.52, 0.46, 0.27),
	"anoes": Color(0.45, 0.43, 0.27),
	"sombrio": Color(0.23, 0.17, 0.31),
	"ogros": Color(0.62, 0.44, 0.24),
	"fogo": Color(0.2, 0.15, 0.14),
	"gelo": Color(0.86, 0.9, 0.97),
	"tempestade": Color(0.37, 0.39, 0.45),
	"veneno": Color(0.28, 0.34, 0.12),
}
## Poças de lava na cratera: [centro, raio].
const LAVAS := [[Vector2(18, -540), 11.0], [Vector2(72, -538), 9.0], [Vector2(46, -562), 13.0], [Vector2(12, -500), 6.0], [Vector2(82, -502), 5.0]]

var jogador: Jogador
var _relogio_da_lava := 0.0
static var _cores := PackedColorArray()      # cor do chão em cada ponto da grade (o mapa usa)


func _ready() -> void:
	Relevo.preparar()
	_colisao()
	_pedacos()
	_aguas()
	_borda()


## Cor do chão num ponto, em espaço de tela (sRGB). O mapa usa a mesma.
static func cor_do_chao(x: float, z: float, h: float) -> Color:
	var p := Vector2(x, z)
	var soma := 0.0
	var mistura := Vector3.ZERO
	for id: String in CORES:
		var dados: Dictionary = Relevo.LUGARES[id]
		var c: Vector2 = dados["c"]
		var r: float = dados["r"]
		if absf(x - c.x) > r * 1.5 or absf(z - c.y) > r * 1.5:
			continue
		var peso := smoothstep(1.22, 0.72, Relevo._longe(p, c) / r) * clampf(100.0 / r, 0.7, 2.2)
		if peso <= 0.0:
			continue
		var tom: Color = CORES[id]
		mistura += Vector3(tom.r, tom.g, tom.b) * peso
		soma += peso
	var falta := maxf(0.0, 1.0 - soma)
	mistura = (mistura + Vector3(CAMPO.r, CAMPO.g, CAMPO.b) * falta) / maxf(1.0, soma + falta)
	var cor := Color(mistura.x, mistura.y, mistura.z)
	var margem := Relevo.no_lago(p)
	if margem < 1.3:
		cor = cor.lerp(Color(0.6, 0.55, 0.38), smoothstep(1.3, 1.06, margem))
		cor = cor.lerp(Color(0.2, 0.24, 0.2), smoothstep(1.0, 0.8, margem))
	if h > 42.0:
		cor = cor.lerp(Color(0.43, 0.41, 0.37), smoothstep(42.0, 58.0, h))
	var no_fogo := p.distance_to(Relevo.LUGARES["fogo"]["c"])
	if no_fogo < 190.0:
		cor = cor.lerp(CORES["fogo"], smoothstep(190.0, 120.0, no_fogo))
	elif h > 62.0:
		cor = cor.lerp(Color(0.9, 0.93, 0.97), smoothstep(62.0, 76.0, h))
	return cor


static func cores_da_grade() -> PackedColorArray:
	if _cores.is_empty():
		var n := Relevo.pontos_por_lado()
		var chave := FileAccess.get_md5("res://scripts/mundo/relevo.gd") + FileAccess.get_md5("res://scripts/mundo/terreno.gd")
		var guardado := FileAccess.open("user://cores.cache", FileAccess.READ)
		if guardado:
			var dados: Variant = guardado.get_var()
			if dados is Array and dados.size() == 2 and dados[0] == chave and (dados[1] as PackedColorArray).size() == n * n:
				_cores = dados[1]
				return _cores
		var alturas := Relevo.grade()
		var canto := Relevo.CENTRO - Vector2(Relevo.LADO, Relevo.LADO)
		_cores.resize(n * n)
		for j in n:
			for i in n:
				_cores[j * n + i] = cor_do_chao(canto.x + i * Relevo.PASSO, canto.y + j * Relevo.PASSO, alturas[j * n + i])
		var f := FileAccess.open("user://cores.cache", FileAccess.WRITE)
		if f:
			f.store_var([chave, _cores])
	return _cores


## UV2 do chão: x = fendas de lava, y = neve.
static func _efeitos_do_chao(x: float, z: float, h: float) -> Vector2:
	var p := Vector2(x, z)
	var no_fogo := p.distance_to(Relevo.LUGARES["fogo"]["c"])
	var lava := smoothstep(185.0, 80.0, no_fogo)
	var neve := smoothstep(1.2, 0.7, Relevo._longe(p, Relevo.LUGARES["gelo"]["c"]) / 140.0)
	if h > 66.0 and no_fogo > 190.0:
		neve = maxf(neve, smoothstep(66.0, 78.0, h))
	return Vector2(lava, neve)


func _colisao() -> void:
	var n := Relevo.pontos_por_lado()
	var alturas := Relevo.grade()
	var dados := PackedFloat32Array()
	dados.resize(n * n)
	for k in n * n:
		dados[k] = alturas[k] / Relevo.PASSO        # a forma tem 1 m por célula: escala por igual
	var forma := HeightMapShape3D.new()
	forma.map_width = n
	forma.map_depth = n
	forma.map_data = dados
	var corpo := StaticBody3D.new()
	corpo.name = "ChaoSolido"
	corpo.collision_layer = Jogador.CAMADA_MUNDO
	corpo.collision_mask = 0
	var col := CollisionShape3D.new()
	col.shape = forma
	col.scale = Vector3.ONE * Relevo.PASSO
	corpo.add_child(col)
	corpo.position = Vector3(Relevo.CENTRO.x, 0, Relevo.CENTRO.y)
	add_child(corpo)


func _material() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = preload("res://scripts/mundo/shaders/terreno.gdshader")
	m.set_shader_parameter("grama", Natureza.chao("grama"))
	m.set_shader_parameter("terra", Natureza.chao("terra"))
	m.set_shader_parameter("pedra", Natureza.chao("pedra"))
	m.set_shader_parameter("ruido", Natureza.ruido())
	return m


func _pedacos() -> void:
	var n := Relevo.pontos_por_lado()
	var alturas := Relevo.grade()
	var estradas := Relevo.estradas_da_grade()
	var cores := PackedColorArray()
	var efeitos := PackedVector2Array()
	var normais := PackedVector3Array()
	var pintura := cores_da_grade()
	cores.resize(n * n)
	efeitos.resize(n * n)
	normais.resize(n * n)
	var canto := Relevo.CENTRO - Vector2(Relevo.LADO, Relevo.LADO)
	for j in n:
		for i in n:
			var k := j * n + i
			var x := canto.x + i * Relevo.PASSO
			var z := canto.y + j * Relevo.PASSO
			var h := alturas[k]
			var tom := pintura[k].srgb_to_linear()
			tom.a = estradas[k]
			cores[k] = tom
			efeitos[k] = _efeitos_do_chao(x, z, h)
			var dx := alturas[j * n + mini(i + 1, n - 1)] - alturas[j * n + maxi(i - 1, 0)]
			var dz := alturas[mini(j + 1, n - 1) * n + i] - alturas[maxi(j - 1, 0) * n + i]
			normais[k] = Vector3(-dx, Relevo.PASSO * 2.0, -dz).normalized()
	var material := _material()
	var total := (n - 1) / PEDACO
	for pz in total:
		for px in total:
			var meio := Vector3(canto.x + (px + 0.5) * PEDACO * Relevo.PASSO, 0.0, canto.y + (pz + 0.5) * PEDACO * Relevo.PASSO)
			for longe in 2:
				var passo := 1 if longe == 0 else SALTO_DE_LONGE
				var no := MeshInstance3D.new()
				no.mesh = _malha_do_pedaco(px * PEDACO, pz * PEDACO, passo, meio, alturas, cores, efeitos, normais, n)
				no.material_override = material
				no.position = meio
				if longe == 0:
					no.visibility_range_end = PERTO
					no.visibility_range_end_margin = 3.0
				else:
					no.visibility_range_begin = PERTO
					no.visibility_range_begin_margin = 3.0
					no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				add_child(no)


func _malha_do_pedaco(i0: int, j0: int, passo: int, meio: Vector3, alturas: PackedFloat32Array,
		cores: PackedColorArray, efeitos: PackedVector2Array, normais: PackedVector3Array, n: int) -> ArrayMesh:
	var canto := Relevo.CENTRO - Vector2(Relevo.LADO, Relevo.LADO)
	var lado := PEDACO / passo + 1
	var v := PackedVector3Array()
	var nv := PackedVector3Array()
	var c := PackedColorArray()
	var uv2 := PackedVector2Array()
	var indices := PackedInt32Array()
	for j in lado:
		for i in lado:
			var gi := i0 + i * passo
			var gj := j0 + j * passo
			var k := gj * n + gi
			v.append(Vector3(canto.x + gi * Relevo.PASSO - meio.x, alturas[k], canto.y + gj * Relevo.PASSO - meio.z))
			nv.append(normais[k])
			c.append(cores[k])
			uv2.append(efeitos[k])
	for j in lado - 1:
		for i in lado - 1:
			var a := j * lado + i
			indices.append_array([a, a + 1, a + lado, a + 1, a + lado + 1, a + lado])
	# saia nas quatro bordas: esconde a fresta entre o detalhado e o simples
	var bordas: Array = [range(0, lado), range(lado * (lado - 1), lado * lado), range(0, lado * lado, lado), range(lado - 1, lado * lado, lado)]
	for b in 4:
		var linha: Array = bordas[b]
		for q in linha.size() - 1:
			var a: int = linha[q]
			var d: int = linha[q + 1]
			var base := v.size()
			for o: int in [a, d]:
				v.append(v[o] - Vector3(0, 5.0, 0))
				nv.append(nv[o])
				c.append(c[o])
				uv2.append(uv2[o])
			if b == 1 or b == 2:
				indices.append_array([a, base, d, d, base, base + 1])
			else:
				indices.append_array([a, d, base, d, base + 1, base])
	var dados := []
	dados.resize(Mesh.ARRAY_MAX)
	dados[Mesh.ARRAY_VERTEX] = v
	dados[Mesh.ARRAY_NORMAL] = nv
	dados[Mesh.ARRAY_COLOR] = c
	dados[Mesh.ARRAY_TEX_UV2] = uv2
	dados[Mesh.ARRAY_INDEX] = indices
	var malha := ArrayMesh.new()
	malha.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, dados)
	return malha


## Disco de água com margem recortada (UV2.x: 0 no meio, 1 na margem).
func _disco(centro: Vector2, raio: float, altura: float, material: Material, forma := Callable()) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const FATIAS := 64
	const ANEIS := 6
	var ponto := func(i: int, anel: int) -> Array:
		var a := TAU * i / FATIAS
		var f := float(anel) / ANEIS
		var r: float = raio * f * (forma.call(a) if forma.is_valid() else 1.0)
		return [Vector3(cos(a) * r, 0, sin(a) * r), f]
	for i in FATIAS:
		for anel in ANEIS:
			var cantos := [ponto.call(i, anel), ponto.call(i + 1, anel), ponto.call(i + 1, anel + 1), ponto.call(i, anel + 1)]
			for k in [0, 2, 1, 0, 3, 2]:
				var v: Vector3 = cantos[k][0]
				st.set_normal(Vector3.UP)
				st.set_uv(Vector2(v.x, v.z) * 0.1)
				st.set_uv2(Vector2(cantos[k][1], 0))
				st.add_vertex(v)
	st.generate_tangents()
	var no := MeshInstance3D.new()
	no.mesh = st.commit()
	no.material_override = material
	no.position = Vector3(centro.x, altura, centro.y)
	no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(no)
	return no


func _agua(raso: Color, fundo: Color, brilho := 0.0) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = preload("res://scripts/mundo/shaders/agua.gdshader")
	m.set_shader_parameter("ondas", Natureza.ondas())
	m.set_shader_parameter("ruido", Natureza.ruido())
	m.set_shader_parameter("raso", raso)
	m.set_shader_parameter("fundo", fundo)
	m.set_shader_parameter("brilho", brilho)
	return m


func _aguas() -> void:
	var lago: Dictionary = Relevo.LUGARES["lago"]
	_disco(lago["c"], lago["r"] * 1.1, Relevo.AGUA_DO_LAGO, _agua(Color(0.13, 0.43, 0.42), Color(0.02, 0.12, 0.2)),
		func(a: float): return 1.0 + 0.13 * sin(a * 3.0 + 0.6) + 0.07 * sin(a * 5.0 + 2.0))
	_disco(Relevo.LUGARES["pantano"]["c"], 62.0, Relevo.AGUA_DO_PANTANO, _agua(Color(0.2, 0.28, 0.1), Color(0.07, 0.1, 0.04)))
	_disco(Relevo.LUGARES["veneno"]["c"], 112.0, Relevo.AGUA_DO_VENENO, _agua(Color(0.35, 0.75, 0.1), Color(0.1, 0.3, 0.03), 0.55))
	var lava := ShaderMaterial.new()
	lava.shader = preload("res://scripts/mundo/shaders/lava.gdshader")
	lava.set_shader_parameter("ruido", Natureza.ruido())
	for poca: Array in LAVAS:
		var c: Vector2 = poca[0]
		_disco(c, poca[1], Relevo.altura(c.x, c.y) + 0.35, lava)
		var luz := OmniLight3D.new()
		luz.position = Vector3(c.x, Relevo.altura(c.x, c.y) + 3.0, c.y)
		luz.light_color = Color(1.0, 0.42, 0.1)
		luz.light_energy = 2.4
		luz.omni_range = poca[1] * 2.2
		luz.distance_fade_enabled = true
		luz.distance_fade_begin = 90.0
		add_child(luz)


## Parede invisível em círculo, caso alguém consiga subir a serra.
func _borda() -> void:
	var corpo := StaticBody3D.new()
	corpo.name = "Borda"
	corpo.collision_layer = Jogador.CAMADA_MUNDO
	corpo.collision_mask = 0
	const LADOS := 72
	for i in LADOS:
		var a := TAU * i / LADOS
		var forma := BoxShape3D.new()
		forma.size = Vector3(TAU * (Relevo.RAIO + 6.0) / LADOS + 1.0, 240.0, 3.0)
		var col := CollisionShape3D.new()
		col.shape = forma
		col.position = Vector3(Relevo.CENTRO.x + sin(a) * (Relevo.RAIO + 6.0), 80.0, Relevo.CENTRO.y - cos(a) * (Relevo.RAIO + 6.0))
		col.rotation.y = -a
		corpo.add_child(col)
	add_child(corpo)


## Pisar na lava queima.
func _physics_process(delta: float) -> void:
	if jogador == null or jogador.morto:
		return
	_relogio_da_lava -= delta
	if _relogio_da_lava > 0.0:
		return
	var p := jogador.global_position
	for poca: Array in LAVAS:
		var c: Vector2 = poca[0]
		if Vector2(p.x, p.z).distance_to(c) < poca[1] * 0.97 and p.y < Relevo.altura(p.x, p.z) + 0.8:
			_relogio_da_lava = 0.5
			jogador.marcar_agressor(jogador, "Lava", "queimadura")
			jogador.receber_dano(9.0, false)
			return
