class_name Obra
extends RefCounted
## Monta construções com as peças do Medieval Village MegaKit (Quaternius, CC0) e junta tudo
## por material, pra cada construção custar poucos desenhos.
##
## Nas peças a face de fora olha pra +Z, a base fica em y = 0 e cada módulo tem 2 m por 3 m.
## Uso: var o := Obra.new(); o.casa(...); o.fechar(pai, 300.0)

const PASTA := "res://assets/3d/construcao/"
const ANDAR := 3.0

static var _pecas := {}              # nome → [[malha, superfície, transform dentro da peça, arrays]]
static var _tintas := {}             # [material, tom] → cópia tingida
static var _giradas := {}            # [nome, parte, orientação] → [vértices, normais, tangentes]

var _grupos := {}                    # material → [vértices, normais, tangentes, uv, índices]
var _tom := Color.WHITE
var rng := RandomNumberGenerator.new()


func _init(semente := 1) -> void:
	rng.seed = semente


## Tinge as próximas peças (pedra mais escura, madeira queimada...). Branco = original.
func tingir(tom := Color.WHITE) -> void:
	_tom = tom


static func _carregar(nome: String) -> Array:
	if not _pecas.has(nome):
		var raiz: Node3D = (load(PASTA + nome + ".gltf") as PackedScene).instantiate()
		var itens := []
		for m: MeshInstance3D in raiz.find_children("*", "MeshInstance3D", true, false):
			var t := m.transform
			var pai := m.get_parent()
			while pai != raiz and pai is Node3D:
				t = (pai as Node3D).transform * t
				pai = pai.get_parent()
			for s in m.mesh.get_surface_count():
				# os dados são lidos uma vez só: pedir de volta a cada encaixe trava a placa de vídeo
				itens.append([m.mesh, s, t, m.mesh.surface_get_arrays(s)])
		raiz.free()
		_pecas[nome] = itens
	return _pecas[nome]


## Um material tirado de uma peça (pra fazer formas próprias com a mesma textura).
static func material(nome: String, trecho: String) -> Material:
	for item: Array in _carregar(nome):
		var m: Material = (item[0] as Mesh).surface_get_material(item[1])
		if m and m.resource_name.contains(trecho):
			return m
	return (_carregar(nome)[0][0] as Mesh).surface_get_material(0)


static func pedra() -> Material:
	return material("Wall_UnevenBrick_Straight", "UnevenBrick")


static func tijolo() -> Material:
	return material("Floor_Brick", "Brick")


static func madeira() -> Material:
	return material("Corner_Exterior_Wood", "Wood")


static func reboco() -> Material:
	return material("Wall_Plaster_Straight", "Plaster")


static func telha() -> Material:
	return material("Roof_RoundTiles_6x8", "RoundTiles")


func _tinta(m: Material) -> Material:
	if _tom == Color.WHITE or not m is BaseMaterial3D:
		return m
	var chave := [m, _tom]
	if not _tintas.has(chave):
		var copia := m.duplicate() as BaseMaterial3D
		copia.albedo_color *= _tom
		_tintas[chave] = copia
	return _tintas[chave]


func _grupo(m: Material) -> Array:
	if not _grupos.has(m):
		_grupos[m] = [PackedVector3Array(), PackedVector3Array(), PackedFloat32Array(), PackedVector2Array(), PackedInt32Array()]
	return _grupos[m]


## Vértices, normais e tangentes de "dados" já girados e escalados por "base".
static func _girar(dados: Array, base: Basis) -> Array:
	var t := Transform3D(base, Vector3.ZERO)
	var vertices: PackedVector3Array = t * (dados[Mesh.ARRAY_VERTEX] as PackedVector3Array)
	var normais: PackedVector3Array = t * (dados[Mesh.ARRAY_NORMAL] as PackedVector3Array)
	var tangentes := PackedFloat32Array()
	if dados[Mesh.ARRAY_TANGENT] != null:
		tangentes = (dados[Mesh.ARRAY_TANGENT] as PackedFloat32Array).duplicate()
		for i in range(0, tangentes.size(), 4):
			var v := (base * Vector3(tangentes[i], tangentes[i + 1], tangentes[i + 2])).normalized()
			tangentes[i] = v.x
			tangentes[i + 1] = v.y
			tangentes[i + 2] = v.z
	else:
		tangentes.resize(vertices.size() * 4)
		for i in range(0, tangentes.size(), 4):
			tangentes[i] = 1.0
			tangentes[i + 3] = 1.0
	return [vertices, normais, tangentes]


func _juntar(m: Material, dados: Array, girada: Array, onde: Vector3) -> void:
	var g := _grupo(m)
	var antes: int = (g[0] as PackedVector3Array).size()
	g[0].append_array(Transform3D(Basis.IDENTITY, onde) * (girada[0] as PackedVector3Array))
	g[1].append_array(girada[1])
	g[2].append_array(girada[2])
	var uv: Variant = dados[Mesh.ARRAY_TEX_UV]
	if uv != null:
		g[3].append_array(uv)
	else:
		var vazio := PackedVector2Array()
		vazio.resize((girada[0] as PackedVector3Array).size())
		g[3].append_array(vazio)
	var indices: PackedInt32Array = g[4]
	var origem: Variant = dados[Mesh.ARRAY_INDEX]
	var base := indices.size()
	if origem != null:
		indices.resize(base + origem.size())
		for i in origem.size():
			indices[base + i] = origem[i] + antes
	else:
		var n: int = (girada[0] as PackedVector3Array).size()
		indices.resize(base + n)
		for i in n:
			indices[base + i] = antes + i
	g[4] = indices


func peca(nome: String, t: Transform3D) -> void:
	var partes := _carregar(nome)
	for k in partes.size():
		var item: Array = partes[k]
		var m: Material = _tinta((item[0] as Mesh).surface_get_material(item[1]))
		var total: Transform3D = t * (item[2] as Transform3D)
		var b := total.basis
		var chave := [nome, k, b.x.snappedf(0.001), b.y.snappedf(0.001), b.z.snappedf(0.001)]
		if not _giradas.has(chave):
			_giradas[chave] = _girar(item[3], b)
		_juntar(m, item[3], _giradas[chave], total.origin)


## Peça num lugar, girada em torno do eixo vertical e escalada.
func por(nome: String, onde: Vector3, giro := 0.0, escala := Vector3.ONE) -> void:
	peca(nome, Transform3D(Basis(Vector3.UP, giro) * Basis.from_scale(escala), onde))


func forma(malha: PrimitiveMesh, t: Transform3D, m: Material) -> void:
	var dados := malha.get_mesh_arrays()
	_juntar(_tinta(m), dados, _girar(dados, t.basis), t.origin)


func bloco(tam: Vector3, t: Transform3D, m: Material) -> void:
	var b := BoxMesh.new()
	b.size = tam
	forma(b, t, m)


func tronco(raio_cima: float, raio_baixo: float, altura: float, t: Transform3D, m: Material, lados := 10) -> void:
	var c := CylinderMesh.new()
	c.top_radius = raio_cima
	c.bottom_radius = raio_baixo
	c.height = altura
	c.radial_segments = lados
	c.rings = 1
	forma(c, t, m)


## Transforma tudo o que foi juntado em um nó (um desenho por material).
func fechar(pai: Node, longe := 0.0, sombra := true) -> Node3D:
	var raiz := Node3D.new()
	pai.add_child(raiz)
	for m: Material in _grupos:
		var g: Array = _grupos[m]
		var dados := []
		dados.resize(Mesh.ARRAY_MAX)
		dados[Mesh.ARRAY_VERTEX] = g[0]
		dados[Mesh.ARRAY_NORMAL] = g[1]
		dados[Mesh.ARRAY_TANGENT] = g[2]
		dados[Mesh.ARRAY_TEX_UV] = g[3]
		dados[Mesh.ARRAY_INDEX] = g[4]
		var malha := ArrayMesh.new()
		malha.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, dados)
		var no := MeshInstance3D.new()
		no.mesh = malha
		no.material_override = m
		if longe > 0.0:
			no.visibility_range_end = longe
		if not sombra:
			no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		raiz.add_child(no)
	_grupos.clear()
	return raiz


## Colisão simples de uma caixa girada (a base em "t").
static func solido(pai: Node, tam: Vector3, t: Transform3D, camada := 1) -> StaticBody3D:
	var corpo := StaticBody3D.new()
	corpo.collision_layer = camada
	corpo.collision_mask = 0
	var col := CollisionShape3D.new()
	var f := BoxShape3D.new()
	f.size = tam
	col.shape = f
	col.position.y = tam.y / 2.0
	corpo.add_child(col)
	corpo.transform = t
	pai.add_child(corpo)
	return corpo


# ---------------------------------------------------------------- paredes

## Os quatro lados: [giro, quantos módulos, centro do primeiro módulo (x, z), passo (x, z)].
static func _lados(larg: int, fundo: int) -> Array:
	var w := larg / 2.0
	var d := fundo / 2.0
	return [
		[0.0, larg / 2, Vector2(-w + 1.0, d), Vector2(2, 0)],             # frente (+z)
		[PI, larg / 2, Vector2(w - 1.0, -d), Vector2(-2, 0)],             # fundos
		[PI / 2.0, fundo / 2, Vector2(w, d - 1.0), Vector2(0, -2)],       # direita (+x)
		[-PI / 2.0, fundo / 2, Vector2(-w, -d + 1.0), Vector2(0, 2)],     # esquerda
	]


## Um módulo de parede com o que vai nele: "lisa", "janela", "porta" ou "grade".
func _modulo(t: Transform3D, material_da_parede: String, o_que: String, redonda: bool) -> void:
	var tipo := material_da_parede
	match o_que:
		"porta":
			peca("Wall_%s_Door_%s" % [tipo, "Round" if redonda else "Flat"], t)
			peca("DoorFrame_%s_%s" % ["Round" if redonda else "Flat", "WoodDark"], t)
			peca("Door_%s_%s" % [["1", "2", "4", "8"][rng.randi_range(0, 3)], "Round" if redonda else "Flat"], t * Transform3D(Basis(), Vector3(-0.53, 0, 0.0)))
		"janela":
			if redonda:
				peca("Wall_%s_Window_Wide_Round" % tipo, t)
				peca("Window_Wide_Round1", t)
				if rng.randf() < 0.55:
					peca("WindowShutters_Wide_Round_%s" % ("Open" if rng.randf() < 0.7 else "Closed"), t)
			else:
				peca("Wall_%s_Window_Wide_Flat" % tipo, t)
				peca("Window_Wide_Flat1", t)
				if rng.randf() < 0.55:
					peca("WindowShutters_Wide_Flat_%s" % ("Open" if rng.randf() < 0.7 else "Closed"), t)
		"fresta":
			peca("Wall_%s_Window_Thin_Round" % ("Plaster" if tipo == "Plaster" else "UnevenBrick"), t) if tipo == "Plaster" \
				else peca("Wall_UnevenBrick_Window_Thin_Round", t)
			peca("Window_Thin_Round1", t)
		"grade":
			peca("Wall_Plaster_WoodGrid", t)
		_:
			peca("Wall_%s_Straight" % tipo, t)


## Casa completa. "t" é o chão no meio da planta, com a porta virada pra +Z.
## estilo: "vila" (térreo de pedra), "pedra", "reboco" ou "enxaimel".
## "telhado" é a largura/fundo do telhado: larg 4, 6 ou 8.
func casa(t: Transform3D, larg: int, fundo: int, andares := 1, estilo := "vila", chamine := true) -> void:
	var redonda := rng.randf() < 0.45
	var lados := _lados(larg, fundo)
	for andar in andares:
		var parede := "UnevenBrick" if estilo == "pedra" or (estilo == "vila" and andar == 0) else "Plaster"
		for n in 4:
			var lado: Array = lados[n]
			for i in int(lado[1]):
				var p: Vector2 = lado[2] + lado[3] * i
				var onde := t * Transform3D(Basis(Vector3.UP, lado[0]), Vector3(p.x, andar * ANDAR, p.y))
				var o_que := "lisa"
				if n == 0 and andar == 0 and i == int(lado[1]) / 2:
					o_que = "porta"
				elif estilo == "enxaimel" and andar > 0 and (i == 0 or i == int(lado[1]) - 1):
					o_que = "grade"
				elif rng.randf() < (0.75 if andar > 0 else 0.5) or (n == 0 and andar == 0 and larg > 4 and i == 0):
					o_que = "janela"
				elif parede == "Plaster" and rng.randf() < 0.4:
					o_que = "grade"
				_modulo(onde, parede, o_que, redonda)
		for canto in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			por_em(t, "Corner_Exterior_Wood", Vector3(canto.x * larg / 2.0, andar * ANDAR, canto.y * fundo / 2.0))
		if andar > 0:
			for i in larg / 2:                    # viga entre os andares, na frente e atrás
				por_em(t, "Wall_BottomCover", Vector3(-larg / 2.0 + 1.0 + 2.0 * i, andar * ANDAR, fundo / 2.0))
				por_em(t, "Wall_BottomCover", Vector3(-larg / 2.0 + 1.0 + 2.0 * i, andar * ANDAR, -fundo / 2.0), PI)
	telhado(t, larg, fundo, andares * ANDAR)
	if chamine:
		por_em(t, "Prop_Chimney" if rng.randf() < 0.6 else "Prop_Chimney2",
			Vector3(larg * 0.24 * (1.0 if rng.randf() < 0.5 else -1.0), andares * ANDAR + larg * 0.22, rng.randf_range(-0.2, 0.2) * fundo))
	# alicerce que entra no chão (cobre pequenas inclinações)
	bloco(Vector3(larg + 0.5, 1.2, fundo + 0.5), t * Transform3D(Basis(), Vector3(0, -0.52, 0)), pedra())
	por_em(t, "Floor_WoodDark", Vector3(0, 0.11, 0), 0.0, Vector3(larg / 2.0, 1, fundo / 2.0))


func por_em(t: Transform3D, nome: String, onde: Vector3, giro := 0.0, escala := Vector3.ONE) -> void:
	peca(nome, t * Transform3D(Basis(Vector3.UP, giro) * Basis.from_scale(escala), onde))


## Telhado de duas águas com os dois oitões, apoiado na altura "base".
func telhado(t: Transform3D, larg: int, fundo: int, base: float) -> void:
	var l := clampi(fundo, 4, 14 if larg > 4 else 8)
	if larg == 8:
		l = clampi(fundo, 8, 14)
	por_em(t, "Roof_RoundTiles_%dx%d" % [larg, l], Vector3(0, base, 0), 0.0, Vector3(1, 1, float(fundo) / l))
	por_em(t, "Roof_Front_Brick%d" % larg, Vector3(0, base, fundo / 2.0))
	por_em(t, "Roof_Front_Brick%d" % larg, Vector3(0, base, -fundo / 2.0), PI)


## Torre quadrada de 4 m com telhado alto.
func torre(t: Transform3D, andares: int, com_telhado := true) -> void:
	for andar in andares:
		for lado: Array in _lados(4, 4):
			for i in 2:
				var p: Vector2 = lado[2] + lado[3] * i
				var onde := t * Transform3D(Basis(Vector3.UP, lado[0]), Vector3(p.x, andar * ANDAR, p.y))
				if andar == 0 and lado[0] == 0.0 and i == 0:
					_modulo(onde, "UnevenBrick", "porta", true)
				elif andar > 0 and i == andar % 2 and rng.randf() < 0.8:
					_modulo(onde, "UnevenBrick", "fresta", true)
				else:
					_modulo(onde, "UnevenBrick", "lisa", true)
		for canto in [Vector2(-2, -2), Vector2(2, -2), Vector2(2, 2), Vector2(-2, 2)]:
			por_em(t, "Corner_ExteriorWide_Brick", Vector3(canto.x, andar * ANDAR, canto.y),
				atan2(canto.x, canto.y) - PI / 4.0)
	bloco(Vector3(4.6, 1.4, 4.6), t * Transform3D(Basis(), Vector3(0, -0.6, 0)), pedra())
	var topo := andares * ANDAR
	bloco(Vector3(4.7, 0.35, 4.7), t * Transform3D(Basis(), Vector3(0, topo, 0)), pedra())
	if com_telhado:
		por_em(t, "Roof_Tower_RoundTiles", Vector3(0, topo + 0.4, 0))
	else:
		for lado: Array in _lados(4, 4):
			for i in 3:
				var giro := Basis(Vector3.UP, lado[0])
				bloco(Vector3(0.85, 0.9, 0.5), t * Transform3D(giro, Vector3(0, topo + 0.6, 0) + giro * Vector3(-1.6 + i * 1.6, 0, 2.15)), pedra())


## Muralha reta de "de" até "ate" (no chão), com passarela e ameias.
func muralha(de: Vector3, ate: Vector3, andares := 2) -> void:
	var d := ate - de
	d.y = 0.0
	var comp := d.length()
	var passos := maxi(1, roundi(comp / 2.0))
	var passo := comp / passos
	var giro := atan2(-d.z, d.x)
	var base := Basis(Vector3.UP, giro)
	var frente := base * Vector3(0, 0, 1)
	for i in passos:
		var meio := de + d * ((i + 0.5) / passos)
		for andar in andares:
			for lado in [1.0, -1.0]:
				var b := base if lado > 0 else Basis(Vector3.UP, giro + PI)
				peca("Wall_UnevenBrick_Straight", Transform3D(b * Basis.from_scale(Vector3(passo / 2.0, 1, 1)), meio + frente * lado * 0.55 + Vector3.UP * andar * ANDAR))
		var topo := andares * ANDAR
		bloco(Vector3(passo, 0.3, 1.7), Transform3D(base, meio + Vector3.UP * (topo + 0.05)), pedra())
		bloco(Vector3(passo * 0.55, 0.85, 0.4), Transform3D(base, meio + frente * 0.7 + Vector3.UP * (topo + 0.6)), pedra())
		bloco(Vector3(passo, 0.9, 1.5), Transform3D(base, meio + Vector3.UP * -0.4), pedra())
