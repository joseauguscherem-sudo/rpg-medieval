class_name Vegetacao
extends Node3D
## Árvores, pedras e mato do mundo, por bioma (Stylized Nature MegaKit, CC0).
## Árvore perto é o modelo completo; longe, uma versão simples. O mato só existe em volta
## do jogador.

const PASTA := "res://assets/3d/natureza/"
const SHADER_DE_FOLHA := preload("res://scripts/mundo/shaders/folha_vento.gdshader")
const CELULA := 40.0
const PERTO := 62.0
const LONGE := 340.0
const CELULA_DO_MATO := 16.0
const RAIO_DO_MATO := 38.0
const PASSO := 5.2                     # grade onde se sorteia árvore

## espécie → [arquivo, silhueta de longe, altura]
const ARVORES := {
	"carvalho1": ["CommonTree_3", "copa", 9.4], "carvalho2": ["CommonTree_4", "copa", 9.4],
	"carvalho3": ["CommonTree_5", "copa", 7.0], "carvalho4": ["CommonTree_1", "copa", 7.3],
	"pinho1": ["Pine_5", "pinheiro", 8.7], "pinho2": ["Pine_4", "pinheiro", 10.2], "pinho3": ["Pine_2", "pinheiro", 7.4],
	"retorcida1": ["TwistedTree_1", "retorcida", 16.7], "retorcida2": ["TwistedTree_5", "retorcida", 15.6],
	"seca1": ["DeadTree_1", "seca", 9.5], "seca2": ["DeadTree_2", "seca", 11.5], "seca3": ["DeadTree_3", "seca", 13.0],
}
## variação → [cor do tronco, cor das folhas, brilho das folhas]
const TONS := {
	"": [Color.WHITE, Color.WHITE, 0.0],
	"neve": [Color(0.75, 0.8, 0.9), Color(2.3, 2.5, 2.9), 0.0],
	"cinza": [Color(0.17, 0.14, 0.13), Color(0.2, 0.12, 0.08), 0.0],
	"sombra": [Color(0.5, 0.4, 0.62), Color(0.85, 0.45, 1.25), 0.12],
	"veneno": [Color(0.5, 0.58, 0.34), Color(0.9, 1.3, 0.35), 0.15],
	"outono": [Color(0.9, 0.82, 0.72), Color(1.75, 1.05, 0.45), 0.0],
}

var jogador: Jogador

## Onde há árvore (pro nascimento dos lobos não cair em cima).
static var troncos := {}               # célula de 8 m → [Vector2]

static var _malhas := {}               # [espécie, variação] → [malha, transform base]
static var _silhuetas := {}
var _mato := {}                        # célula → Node3D
var _rng := RandomNumberGenerator.new()
var _relogio := 0.0


func _ready() -> void:
	Relevo.preparar()
	troncos.clear()
	_rng.seed = 4242
	_arvores()
	_pedras()


# ---------------------------------------------------------------- modelos

## Malha de um arquivo do pacote, com o vento nas folhas e a cor da variação.
static func modelo(arquivo: String, variacao := "", altura := 8.0) -> Array:
	var chave := [arquivo, variacao]
	if _malhas.has(chave):
		return _malhas[chave]
	var raiz: Node3D = (load(PASTA + arquivo + ".gltf") as PackedScene).instantiate()
	var no: MeshInstance3D = raiz.find_children("*", "MeshInstance3D", true, false)[0]
	var base := no.transform
	var pai := no.get_parent()
	while pai != raiz and pai is Node3D:
		base = (pai as Node3D).transform * base
		pai = pai.get_parent()
	var malha := no.mesh.duplicate() as Mesh
	var tom: Array = TONS[variacao]
	for s in malha.get_surface_count():
		var m := no.mesh.surface_get_material(s) as BaseMaterial3D
		if m == null:
			continue
		var nome := m.resource_name
		if ["Leaves", "Grass", "Flowers", "Leaf"].any(func(t): return nome.contains(t)) and m.albedo_texture:
			var vento := ShaderMaterial.new()
			vento.shader = SHADER_DE_FOLHA
			var desenho := m.albedo_texture
			if arquivo == "Bush_Common":                   # o arbusto vem com a folha vermelha
				desenho = load(PASTA + "Leaves_NormalTree_C.png")
			vento.set_shader_parameter("desenho", desenho)
			vento.set_shader_parameter("tom", m.albedo_color * (tom[1] as Color))
			vento.set_shader_parameter("brilho", tom[2])
			vento.set_shader_parameter("altura_toda", altura)
			malha.surface_set_material(s, vento)
		elif variacao != "":
			var copia := m.duplicate() as BaseMaterial3D
			copia.albedo_color *= tom[0]
			malha.surface_set_material(s, copia)
	raiz.free()
	_malhas[chave] = [malha, base]
	return _malhas[chave]


## Versão de longe: poucos triângulos, mesma altura e cor.
static func silhueta(tipo: String, variacao: String, altura: float) -> Mesh:
	var chave := [tipo, variacao, snappedf(altura, 2.0)]
	if _silhuetas.has(chave):
		return _silhuetas[chave]
	var tom: Array = TONS[variacao]
	var casca := Color(0.27, 0.19, 0.12) * (tom[0] as Color)
	var folha := Color(0.16, 0.28, 0.07)
	if tipo == "pinheiro":
		folha = Color(0.08, 0.19, 0.09)
	elif tipo == "retorcida":
		folha = Color(0.32, 0.09, 0.08)
	folha = Color(folha.r * tom[1].r, folha.g * tom[1].g, folha.b * tom[1].b).clamp()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cone := func(base_y: float, alto: float, raio: float, topo: float, cor: Color, lados: int):
		for i in lados:
			var a := TAU * i / lados
			var b := TAU * (i + 1) / lados
			var p1 := Vector3(cos(a) * raio, base_y, sin(a) * raio)
			var p2 := Vector3(cos(b) * raio, base_y, sin(b) * raio)
			var q1 := Vector3(cos(a) * topo, base_y + alto, sin(a) * topo)
			var q2 := Vector3(cos(b) * topo, base_y + alto, sin(b) * topo)
			for v: Vector3 in [p1, p2, q2, p1, q2, q1]:
				st.set_color(cor.darkened(0.18) if v.y <= base_y + 0.01 else cor)
				st.set_normal(Vector3(v.x, raio * 0.45, v.z).normalized())
				st.add_vertex(v)
	cone.call(0.0, altura * 0.45, altura * 0.035, altura * 0.025, casca, 5)
	match tipo:
		"pinheiro":
			for k in 3:
				cone.call(altura * (0.22 + 0.22 * k), altura * 0.34, altura * (0.26 - 0.06 * k), 0.02, folha, 7)
		"copa":
			cone.call(altura * 0.34, altura * 0.24, altura * 0.1, altura * 0.27, folha, 7)
			cone.call(altura * 0.58, altura * 0.2, altura * 0.27, altura * 0.22, folha, 7)
			cone.call(altura * 0.78, altura * 0.18, altura * 0.22, 0.02, folha, 7)
		"retorcida":
			cone.call(altura * 0.4, altura * 0.3, altura * 0.05, altura * 0.03, casca, 5)
			cone.call(altura * 0.62, altura * 0.14, altura * 0.1, altura * 0.32, folha, 7)
			cone.call(altura * 0.76, altura * 0.16, altura * 0.32, 0.02, folha, 7)
		_:
			cone.call(altura * 0.45, altura * 0.45, altura * 0.025, 0.03, casca, 4)
			for lado in [Vector3(1, 0, 0), Vector3(-0.6, 0, 0.8), Vector3(-0.5, 0, -0.85)]:
				var de := Vector3(0, altura * 0.45, 0)
				var ate: Vector3 = de + lado * altura * 0.22 + Vector3.UP * altura * 0.28
				for v: Vector3 in [de + Vector3(0, 0.2, 0), de - Vector3(0, 0.2, 0), ate]:
					st.set_color(casca)
					st.set_normal(Vector3.UP)
					st.add_vertex(v)
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = 1.0
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	st.set_material(m)
	_silhuetas[chave] = st.commit()
	return _silhuetas[chave]


# ---------------------------------------------------------------- árvores

## O que nasce num ponto: [chance, [espécies], variação, escala mín, escala máx].
func _regra(x: float, z: float, h: float) -> Array:
	var d := Vector2(x, z).distance_to(Relevo.CENTRO)
	if h > 50.0:
		return []
	if d > 545.0:
		return [0.2, ["pinho1", "pinho2", "pinho3"], "", 0.9, 1.5]
	match Relevo.bioma(x, z):
		"oakhaven", "lago":
			return []
		"floresta":
			var fundo := Vector2(x, z).distance_to(Relevo.TOCA) < 80.0
			return [0.4, ["carvalho1", "carvalho3", "carvalho2", "pinho1", "pinho2", "pinho3"] if not fundo
				else ["pinho1", "pinho2", "pinho3"], "", 0.95, 1.55 if fundo else 1.4]
		"sombrio":
			return [0.17, ["retorcida1", "retorcida2", "seca1", "seca2"], "sombra", 0.55, 0.95]
		"pantano":
			return [0.1, ["seca1", "carvalho4", "seca2"], "", 0.55, 0.9]
		"veneno":
			return [0.1, ["seca1", "seca2", "seca3"], "veneno", 0.55, 0.95]
		"fogo":
			return [0.055, ["seca1", "seca2", "seca3"], "cinza", 0.5, 1.0]
		"gelo":
			return [0.1, ["pinho1", "pinho2", "pinho3"], "neve", 0.7, 1.2]
		"tempestade":
			return [0.03, ["seca1", "seca2"], "cinza", 0.5, 0.8]
		"ogros":
			return [0.03, ["seca1", "carvalho3"], "outono", 0.55, 0.9]
		"anoes":
			return [0.16, ["pinho1", "pinho2", "pinho3"], "", 0.8, 1.35]
		"bandidos":
			return [0.1, ["carvalho3", "carvalho4", "pinho1"], "outono", 0.7, 1.1]
		"ironford", "mistwatch":
			return [0.04, ["carvalho1", "carvalho3"], "", 0.8, 1.15]
		"campos":
			return [0.016, ["carvalho1", "carvalho4"], "outono", 0.8, 1.2]
	return [0.03, ["carvalho1", "carvalho3", "carvalho4", "pinho1"], "", 0.85, 1.35]


## Lugar ocupado por construção, estrada ou água.
static func ocupado(x: float, z: float, folga := 0.0) -> bool:
	var p := Vector2(x, z)
	if Rect2(-37, -57, 74, 84).grow(folga).has_point(p):
		return true
	for plano: Array in Relevo.PLANOS:
		if p.distance_to(plano[0]) < plano[1] + 2.0 + folga:
			return true
	if p.distance_to(Relevo.LUGARES["mistwatch"]["c"]) < 56.0 + folga:
		return true
	if p.distance_to(Relevo.LUGARES["fogo"]["c"]) < 60.0 + folga:
		return true
	if Relevo.estrada(x, z) > 0.02:
		return true
	var h := Relevo.altura(x, z)
	if Relevo.no_lago(p) < 1.12 and h < Relevo.AGUA_DO_LAGO + 0.35:
		return true
	if p.distance_to(Relevo.LUGARES["pantano"]["c"]) < 62.0 and h < Relevo.AGUA_DO_PANTANO - 0.05:
		return true
	return p.distance_to(Relevo.LUGARES["veneno"]["c"]) < 112.0 and h < Relevo.AGUA_DO_VENENO - 0.1


func _arvores() -> void:
	var perto := {}                      # [célula, espécie, variação] → [Transform3D]
	var longe := {}                      # [célula, silhueta, variação] → [Transform3D]
	var corpos := {}                     # célula grande → StaticBody3D
	var alcance := Relevo.RAIO + 18.0
	var nz := int(alcance * 2.0 / PASSO)
	for j in nz:
		for i in nz:
			var x := Relevo.CENTRO.x - alcance + (i + _rng.randf_range(0.1, 0.9)) * PASSO
			var z := Relevo.CENTRO.y - alcance + (j + _rng.randf_range(0.1, 0.9)) * PASSO
			if Vector2(x, z).distance_to(Relevo.CENTRO) > alcance:
				continue
			var sorte := _rng.randf()
			if sorte > 0.42:
				continue                   # nenhuma regra passa disso
			var h := Relevo.altura(x, z)
			var regra := _regra(x, z, h)
			if regra.is_empty() or sorte > regra[0] or ocupado(x, z, 0.5) or Relevo.estrada(x + 2.6, z) > 0.05 \
					or Relevo.estrada(x - 2.6, z) > 0.05 or Relevo.estrada(x, z + 2.6) > 0.05 or Relevo.estrada(x, z - 2.6) > 0.05:
				continue
			if Relevo.inclinacao(x, z) > 0.3:
				continue
			var lista: Array = regra[1]
			var especie: String = lista[_rng.randi() % lista.size()]
			var variacao: String = regra[2]
			var e := _rng.randf_range(regra[3], regra[4])
			var base := Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3(e, e * _rng.randf_range(0.9, 1.12), e))
			var t := Transform3D(base, Vector3(x, h - 0.15, z))
			var celula := Vector2i(floori(x / CELULA), floori(z / CELULA))
			var dados: Array = ARVORES[especie]
			var chave := [celula, especie, variacao]
			if not perto.has(chave):
				perto[chave] = []
			perto[chave].append(t)
			var chave_longe := [celula, dados[1], variacao, snappedf(dados[2], 3.0)]
			if not longe.has(chave_longe):
				longe[chave_longe] = []
			longe[chave_longe].append(t)
			var marca := Vector2i(floori(x / 8.0), floori(z / 8.0))
			if not troncos.has(marca):
				troncos[marca] = []
			troncos[marca].append(Vector2(x, z))
			# colisão do tronco
			var grande := Vector2i(floori(x / 80.0), floori(z / 80.0))
			if not corpos.has(grande):
				var corpo := StaticBody3D.new()
				corpo.collision_layer = Jogador.CAMADA_VEGETACAO
				corpo.collision_mask = 0
				add_child(corpo)
				corpos[grande] = corpo
			var col := CollisionShape3D.new()
			var forma := CylinderShape3D.new()
			forma.radius = (0.55 if dados[1] == "retorcida" else 0.36) * e
			forma.height = 3.6
			col.shape = forma
			col.position = Vector3(x, h + 1.6, z)
			corpos[grande].add_child(col)
	for chave: Array in perto:
		var dados: Array = ARVORES[chave[1]]
		var m := modelo(dados[0], chave[2], dados[2])
		_instancias(m[0], perto[chave], chave[0], 0.0, PERTO, true, m[1])
	for chave: Array in longe:
		_instancias(silhueta(chave[1], chave[2], chave[3]), longe[chave], chave[0], PERTO, LONGE, false)


## Um MultiMesh na célula, visível entre "de" e "ate" metros.
func _instancias(malha: Mesh, lista: Array, celula: Vector2i, de: float, ate: float, sombra: bool, base := Transform3D.IDENTITY) -> void:
	var meio := Vector3((celula.x + 0.5) * CELULA, 0.0, (celula.y + 0.5) * CELULA)
	for t: Transform3D in lista:
		meio.y += t.origin.y / lista.size()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = malha
	mm.instance_count = lista.size()
	for i in lista.size():
		var t: Transform3D = (lista[i] as Transform3D) * base
		t.origin -= meio
		mm.set_instance_transform(i, t)
	var no := MultiMeshInstance3D.new()
	no.multimesh = mm
	no.position = meio
	no.visibility_range_begin = de
	no.visibility_range_end = ate
	if not sombra:
		no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(no)


# ---------------------------------------------------------------- pedras

func _pedras() -> void:
	var grupos := {}
	var alcance := Relevo.RAIO
	var corpo := StaticBody3D.new()
	corpo.collision_layer = Jogador.CAMADA_MUNDO
	corpo.collision_mask = 0
	add_child(corpo)
	for n in 5200:
		var a := _rng.randf() * TAU
		var r := sqrt(_rng.randf()) * alcance
		var x := Relevo.CENTRO.x + cos(a) * r
		var z := Relevo.CENTRO.y + sin(a) * r
		var ingreme := Relevo.inclinacao(x, z)
		var onde := Relevo.bioma(x, z)
		var pedregoso := onde in ["ogros", "fogo", "tempestade", "gelo", "anoes"] or ingreme > 0.16
		if (not pedregoso and _rng.randf() > 0.16) or onde in ["oakhaven", "lago"] or ocupado(x, z, 1.5):
			continue
		var grande := _rng.randf() < (0.2 if pedregoso else 0.07)
		var e := _rng.randf_range(1.1, 3.2) if grande else _rng.randf_range(0.25, 0.8)
		var variacao := {"gelo": "neve", "fogo": "cinza", "sombrio": "sombra", "veneno": "veneno"}.get(onde, "") as String
		var celula := Vector2i(floori(x / 80.0), floori(z / 80.0))
		var chave := [celula, 1 + _rng.randi() % 3, variacao, grande]
		if not grupos.has(chave):
			grupos[chave] = []
		var h := Relevo.altura(x, z)
		grupos[chave].append(Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3(e, e * _rng.randf_range(0.7, 1.35), e)),
			Vector3(x, h - 0.2 * e, z)))
		if grande:
			var col := CollisionShape3D.new()
			var forma := SphereShape3D.new()
			forma.radius = 1.25 * e
			col.shape = forma
			col.position = Vector3(x, h + 0.3 * e, z)
			corpo.add_child(col)
	for chave: Array in grupos:
		var m := modelo("Rock_Medium_%d" % chave[1], chave[2], 3.0)
		var celula: Vector2i = chave[0]
		var lista: Array = grupos[chave]
		var meio := Vector3((celula.x + 0.5) * 80.0, 0.0, (celula.y + 0.5) * 80.0)
		for t: Transform3D in lista:
			meio.y += t.origin.y / lista.size()
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = m[0]
		mm.instance_count = lista.size()
		for i in lista.size():
			var t: Transform3D = (lista[i] as Transform3D) * (m[1] as Transform3D)
			t.origin -= meio
			mm.set_instance_transform(i, t)
		var no := MultiMeshInstance3D.new()
		no.multimesh = mm
		no.position = meio
		no.visibility_range_end = 380.0 if chave[3] else 110.0
		add_child(no)


# ---------------------------------------------------------------- mato (só em volta)

## O mato de cada bioma: [arquivo, variação, quantos por célula, escala mín, escala máx, altura].
const MATO := {
	"": [["Grass_Common_Short", "", 34, 0.35, 0.7, 1.3], ["Grass_Wispy_Short", "", 10, 0.5, 0.9, 1.1], ["Flower_3_Group", "", 2, 0.4, 0.7, 2.0], ["Bush_Common", "", 1, 0.5, 0.9, 1.6]],
	"floresta": [["Grass_Common_Short", "", 26, 0.35, 0.75, 1.3], ["Fern_1", "", 9, 0.5, 1.0, 0.8], ["Bush_Common", "", 3, 0.6, 1.1, 1.6], ["Mushroom_Common", "", 2, 0.7, 1.4, 0.5], ["Plant_1", "", 5, 0.6, 1.0, 1.0]],
	"campos": [["Grass_Wispy_Tall", "outono", 40, 0.5, 0.9, 1.7], ["Flower_4_Group", "", 6, 0.4, 0.7, 2.0], ["Clover_1", "", 8, 0.5, 0.8, 1.1]],
	"pantano": [["Grass_Wispy_Tall", "", 30, 0.5, 1.0, 1.7], ["Fern_1", "", 6, 0.5, 0.9, 0.8], ["Mushroom_Laetiporus", "", 1, 0.8, 1.4, 0.8]],
	"sombrio": [["Grass_Wispy_Short", "sombra", 26, 0.5, 1.0, 1.1], ["Fern_1", "sombra", 8, 0.6, 1.1, 0.8], ["Mushroom_Common", "sombra", 5, 1.0, 2.4, 0.5], ["Plant_7_Big", "sombra", 4, 0.6, 1.1, 0.3]],
	"veneno": [["Grass_Wispy_Tall", "veneno", 24, 0.5, 1.0, 1.7], ["Mushroom_Common", "veneno", 6, 1.0, 2.6, 0.5], ["Fern_1", "veneno", 6, 0.6, 1.0, 0.8]],
	"ogros": [["Grass_Wispy_Short", "outono", 14, 0.5, 0.9, 1.1], ["Pebble_Round_1", "", 6, 0.8, 2.0, 0.1]],
	"fogo": [["Pebble_Square_1", "cinza", 12, 0.8, 2.4, 0.1]],
	"gelo": [["Pebble_Round_1", "neve", 6, 0.8, 2.0, 0.1], ["Grass_Wispy_Short", "neve", 4, 0.4, 0.8, 1.1]],
	"tempestade": [["Grass_Wispy_Short", "cinza", 10, 0.4, 0.8, 1.1], ["Pebble_Square_1", "", 6, 0.8, 2.0, 0.1]],
	"anoes": [["Grass_Common_Short", "", 20, 0.35, 0.65, 1.3], ["Pebble_Round_1", "", 5, 0.8, 1.6, 0.1], ["Bush_Common", "", 1, 0.5, 0.8, 1.6]],
}


func _process(delta: float) -> void:
	_relogio -= delta
	if _relogio > 0.0 or jogador == null:
		return
	_relogio = 0.12
	var p := jogador.global_position
	var meio := Vector2i(floori(p.x / CELULA_DO_MATO), floori(p.z / CELULA_DO_MATO))
	var n := int(ceil(RAIO_DO_MATO / CELULA_DO_MATO))
	var falta := Vector2i.MAX
	var perto_de_todas := INF
	for dz in range(-n, n + 1):
		for dx in range(-n, n + 1):
			var c := meio + Vector2i(dx, dz)
			var d := Vector2((c.x + 0.5) * CELULA_DO_MATO - p.x, (c.y + 0.5) * CELULA_DO_MATO - p.z).length()
			if d < RAIO_DO_MATO + 8.0 and not _mato.has(c) and d < perto_de_todas:
				perto_de_todas = d
				falta = c
	if falta != Vector2i.MAX:
		_mato[falta] = _semear(falta)           # uma célula por vez
		_relogio = 0.03
	for c: Vector2i in _mato.keys():
		if Vector2((c.x + 0.5) * CELULA_DO_MATO - p.x, (c.y + 0.5) * CELULA_DO_MATO - p.z).length() > RAIO_DO_MATO + 22.0:
			_mato[c].queue_free()
			_mato.erase(c)


func _semear(celula: Vector2i) -> Node3D:
	var raiz := Node3D.new()
	add_child(raiz)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(celula)
	var meio_x := (celula.x + 0.5) * CELULA_DO_MATO
	var meio_z := (celula.y + 0.5) * CELULA_DO_MATO
	var bioma := Relevo.bioma(meio_x, meio_z)
	if bioma == "oakhaven" and Rect2(-35, -55, 70, 78).has_point(Vector2(meio_x, meio_z)):
		return raiz
	var lista: Array = MATO.get(bioma, MATO[""])
	var base_y := Relevo.altura(meio_x, meio_z)
	for item: Array in lista:
		var lugares: Array[Transform3D] = []
		for i in int(item[2]):
			var x := (celula.x + rng.randf()) * CELULA_DO_MATO
			var z := (celula.y + rng.randf()) * CELULA_DO_MATO
			var h := Relevo.altura(x, z)
			if Relevo.estrada(x, z) > 0.05 or Relevo.inclinacao(x, z) > 0.22 or Rect2(-34, -54, 68, 77).has_point(Vector2(x, z)) \
					or (h < Relevo.AGUA_DO_LAGO and Relevo.no_lago(Vector2(x, z)) < 1.1):
				continue
			var e := rng.randf_range(item[3], item[4])
			lugares.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * e), Vector3(x - meio_x, h - base_y - 0.04, z - meio_z)))
		if lugares.is_empty():
			continue
		var m := modelo(item[0], item[1], item[5])
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = m[0]
		mm.instance_count = lugares.size()
		for i in lugares.size():
			mm.set_instance_transform(i, lugares[i] * (m[1] as Transform3D))
		var no := MultiMeshInstance3D.new()
		no.multimesh = mm
		no.position = Vector3(meio_x, base_y, meio_z)
		no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		no.visibility_range_end = RAIO_DO_MATO + 10.0
		raiz.add_child(no)
	return raiz


## Há tronco a menos de "perto" metros?
static func tem_tronco(x: float, z: float, perto := 2.0) -> bool:
	var c := Vector2i(floori(x / 8.0), floori(z / 8.0))
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			for q: Vector2 in troncos.get(c + Vector2i(dx, dz), []):
				if q.distance_to(Vector2(x, z)) < perto:
					return true
	return false
