class_name Cidade
extends MundoBase
## Oakhaven, no centro do mundo: casas de enxaimel viradas pra rua, muralha com quatro portões,
## a torre da vila, a taverna (dá pra entrar), a feira, o lado viking e o laguinho.
## Também monta o céu, o sol e a névoa.

## [x, z, largura, altura, fundo, giro, andares, estilo]. A porta olha pro +Z da casa.
const CASAS := [
	[9.4, -1.0, 4.0, 6.0, 6.0, -1.77, 2, "vila"],
	[-12.4, -13.0, 6.0, 6.0, 6.0, 1.92, 2, "enxaimel"],
	[12.6, -14.0, 6.0, 6.0, 6.0, -1.97, 2, "vila"],
	[-11.0, -23.4, 6.0, 3.0, 6.0, 1.57, 1, "reboco"],
	[11.2, -26.0, 6.0, 6.0, 8.0, -1.42, 2, "enxaimel"],
	[-19.4, -29.6, 4.0, 6.0, 6.0, 1.97, 2, "pedra"],
	[20.2, -29.4, 4.0, 6.0, 6.0, -1.87, 2, "reboco"],
	[-11.0, 11.4, 6.0, 3.0, 6.0, 1.32, 1, "vila"],
	[11.0, 12.0, 4.0, 6.0, 6.0, -1.37, 2, "enxaimel"],
	[-22.0, -8.0, 6.0, 6.0, 4.0, 2.07, 2, "vila"],
	[22.0, -9.0, 4.0, 6.0, 6.0, -2.07, 2, "pedra"],
	[-11.0, -45.0, 6.0, 6.0, 6.0, 0.2, 2, "enxaimel"],
	[11.0, -45.0, 6.0, 6.0, 6.0, -0.15, 2, "vila"],
	[-24.0, 6.0, 4.0, 3.0, 6.0, 2.37, 1, "reboco"],
	[24.0, 6.0, 6.0, 3.0, 4.0, -2.27, 1, "vila"],
	[23.0, -45.5, 6.0, 6.0, 4.0, 0.3, 2, "reboco"],
	[-23.0, -45.5, 6.0, 3.0, 6.0, -0.3, 1, "enxaimel"],
]
const TAVERNA := Vector3(-11.0, 0, -1.5)
const TAMANHO_DA_TAVERNA := 8.0
const LADO := 33.0              # muro leste/oeste
const FUNDO_SUL := 22.0
const MURALHA_NORTE := -52.0
const PORTAO := 4.0             # meia largura dos portões norte e sul
const RUA_CRUZADA := -37.0      # rua leste-oeste, com um portão em cada ponta

## Pro clima de cada região mexer (atmosfera.gd).
var ambiente: Environment
var sol: DirectionalLight3D

var _pedra: Material
var _madeira: Material


func _ready() -> void:
	_pedra = Obra.pedra()
	_madeira = Obra.madeira()
	_montar_ceu()
	_calcamento()
	_casas()
	_montar_taverna(TAVERNA)
	_torre_da_vila(Vector3(0, 0, -36))
	_muros()
	_fonte(Vector3(2.8, 0, -9))
	_feira_e_enfeites()
	_verde()
	_alvos()
	_oakhaven()


# ---------------------------------------------------------------- céu

func _montar_ceu() -> void:
	var ceu_mat := ProceduralSkyMaterial.new()
	ceu_mat.sky_top_color = Color(0.1, 0.36, 0.66)
	ceu_mat.sky_horizon_color = Color(0.72, 0.84, 0.9)
	ceu_mat.ground_horizon_color = Color(0.72, 0.84, 0.9)
	ceu_mat.ground_bottom_color = Color(0.35, 0.45, 0.4)
	ceu_mat.sun_angle_max = 24.0
	var ceu := Sky.new()
	ceu.sky_material = ceu_mat
	ceu.radiance_size = Sky.RADIANCE_SIZE_64
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = ceu
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.8
	# névoa por distância: perto fica limpo e as montanhas de longe viram silhueta
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_depth_begin = 55.0
	env.fog_depth_end = 780.0
	env.fog_density = 0.93
	env.fog_light_color = Color(0.64, 0.76, 0.84)
	env.fog_aerial_perspective = 0.25
	env.fog_sky_affect = 0.12
	env.fog_sun_scatter = 0.2
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.12
	env.tonemap_white = 1.3
	env.glow_enabled = true
	env.glow_intensity = 0.55
	env.glow_bloom = 0.04
	env.glow_hdr_threshold = 0.95
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.14
	env.adjustment_contrast = 1.07
	ambiente = env
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	sol = DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-42, -48, 0)
	sol.light_energy = 1.25
	sol.light_color = Color(1.0, 0.93, 0.8)
	sol.shadow_enabled = true
	sol.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sol.directional_shadow_max_distance = 60.0
	add_child(sol)


# ---------------------------------------------------------------- chão e casas

## Calçamento de pedra por cima da grama.
func _calcamento() -> void:
	var o := Obra.new(5)
	for area: Rect2 in [Rect2(-5, -52, 10, 74), Rect2(-13, -18, 8, 18), Rect2(5, -18, 8, 18), Rect2(-33, -40, 28, 6),
			Rect2(5, -40, 28, 6), Rect2(-11, -44, 6, 4), Rect2(5, -44, 6, 4)]:
		var x := area.position.x + 1.0
		while x < area.end.x:
			var z := area.position.y + 1.0
			while z < area.end.y:
				o.por("Floor_UnevenBrick", Vector3(x, 0.025, z))
				z += 2.0
			x += 2.0
	o.fechar(self, 190.0, false)


func _casas() -> void:
	var n := 0
	for c: Array in CASAS:
		n += 1
		var o := Obra.new(100 + n)
		var t := Transform3D(Basis(Vector3.UP, c[5]), Vector3(c[0], 0, c[1]))
		o.casa(t, int(c[2]), int(c[4]), c[6], c[7])
		o.fechar(self, 260.0)
		var corpo := Obra.solido(self, Vector3(c[2], c[3] + 0.4, c[4]), t)
		marcar_no_mapa(corpo, Vector2(c[2], c[4]), Color(0.75, 0.4, 0.28))
		# o que fica atrás das casas não precisa ser desenhado
		var oc := OccluderInstance3D.new()
		var forma := BoxOccluder3D.new()
		forma.size = Vector3(c[2], c[3], c[4]) * 0.9
		oc.occluder = forma
		oc.position.y = c[3] / 2.0
		corpo.add_child(oc)


## Taverna de dois andares com a porta aberta pra rua (leste): só se entra por ela.
func _montar_taverna(p: Vector3) -> void:
	var m := TAMANHO_DA_TAVERNA / 2.0
	var o := Obra.new(7)
	var t := Transform3D(Basis(), p)
	for lado: Array in [[0.0, Vector3(0, 0, m)], [PI, Vector3(0, 0, -m)], [-PI / 2.0, Vector3(-m, 0, 0)]]:
		var giro := Basis(Vector3.UP, lado[0])
		for i in 4:
			var onde: Vector3 = lado[1] + giro * Vector3(-3.0 + i * 2.0, 0, 0)
			o.por_em(t, "Wall_UnevenBrick_Window_Wide_Round" if i in [1, 2] else "Wall_UnevenBrick_Straight", onde, lado[0])
			if i in [1, 2]:
				o.por_em(t, "Window_Wide_Round1", onde, lado[0])
	# frente: porta no meio, uma janela de cada lado
	o.por_em(t, "Wall_UnevenBrick_Door_Round", Vector3(m, 0, 0), PI / 2.0)
	o.por_em(t, "DoorFrame_Round_WoodDark", Vector3(m, 0, 0), PI / 2.0)
	for z: float in [-2.5, 2.5]:
		o.por_em(t, "Wall_UnevenBrick_Window_Wide_Round", Vector3(m, 0, z), PI / 2.0, Vector3(1.5, 1, 1))
		o.por_em(t, "Window_Wide_Round1", Vector3(m, 0, z), PI / 2.0)
		o.por_em(t, "WindowShutters_Wide_Round_Open", Vector3(m, 0, z), PI / 2.0)
	o.por_em(t, "Door_4_Round", Vector3(m - 0.12, 0, -0.62), PI)          # aberta, por dentro
	# andar de cima e telhado
	for lado: Array in Obra._lados(8, 8):
		for i in int(lado[1]):
			var q: Vector2 = lado[2] + lado[3] * i
			var onde := Vector3(q.x, 3.0, q.y)
			if i in [1, 2]:
				o.por_em(t, "Wall_Plaster_Window_Wide_Flat", onde, lado[0])
				o.por_em(t, "Window_Wide_Flat1", onde, lado[0])
			else:
				o.por_em(t, "Wall_Plaster_WoodGrid", onde, lado[0])
	for canto in [Vector2(-m, -m), Vector2(m, -m), Vector2(m, m), Vector2(-m, m)]:
		for andar in 2:
			o.por_em(t, "Corner_Exterior_Wood", Vector3(canto.x, andar * 3.0, canto.y))
	o.telhado(t, 8, 8, 6.0)
	o.por_em(t, "Prop_Chimney", Vector3(-1.8, 7.4, 2.0))
	for x in 4:
		for z in 4:
			o.por_em(t, "Floor_WoodDark", Vector3(-3.0 + x * 2.0, 0.06, -3.0 + z * 2.0))
			o.por_em(t, "Floor_WoodDark", Vector3(-3.0 + x * 2.0, 3.02, -3.0 + z * 2.0))
	o.fechar(self, 260.0)

	# colisão: três paredes inteiras, a da frente com o vão da porta, e o forro
	var esp := 0.4
	var meia := 0.72
	Obra.solido(self, Vector3(esp, 3.0, TAMANHO_DA_TAVERNA), Transform3D(Basis(), p + Vector3(-m, 0, 0)))
	Obra.solido(self, Vector3(TAMANHO_DA_TAVERNA, 3.0, esp), Transform3D(Basis(), p + Vector3(0, 0, -m)))
	Obra.solido(self, Vector3(TAMANHO_DA_TAVERNA, 3.0, esp), Transform3D(Basis(), p + Vector3(0, 0, m)))
	for s in [-1.0, 1.0]:
		Obra.solido(self, Vector3(esp, 3.0, m - meia), Transform3D(Basis(), p + Vector3(m, 0, s * (meia + (m - meia) / 2.0))))
	var forro := Obra.solido(self, Vector3(TAMANHO_DA_TAVERNA, 3.2, TAMANHO_DA_TAVERNA), Transform3D(Basis(), p + Vector3(0, 2.95, 0)))
	marcar_no_mapa(forro, Vector2(8, 8), Color(0.9, 0.65, 0.25))

	# dentro: balcão, mesas, barris e lareira
	bloco(Vector3(0.8, 1.05, 4.2), p + Vector3(-2.4, 0.52, -0.8), _madeira)
	for z in [-2.6, -1.5]:
		_barril(p + Vector3(-3.35, 0, z), 0.34)
	for q in [Vector3(0.6, 0, -2.4), Vector3(1.0, 0, 2.3)]:
		_mesa(p + q)
	bloco(Vector3(2.2, 1.3, 0.6), p + Vector3(-1.2, 0.65, m - 0.6), _pedra)
	malha(self, caixa_mesh(Vector3(1.1, 0.5, 0.05)), p + Vector3(-1.2, 0.55, m - 0.93), cor(Color(1.0, 0.5, 0.12), true), 30.0, false)
	var fogo := OmniLight3D.new()
	fogo.light_color = Color(1.0, 0.7, 0.4)
	fogo.light_energy = 2.2
	fogo.omni_range = 7.0
	fogo.position = p + Vector3(0, 2.4, 0.5)
	add_child(fogo)
	var placa := Label3D.new()
	placa.text = "TAVERNA"
	placa.font_size = 72
	placa.outline_size = 18
	placa.pixel_size = 0.006
	placa.modulate = Color(1.0, 0.86, 0.5)
	placa.position = p + Vector3(m + 0.4, 3.05, 0)
	placa.rotation.y = PI / 2.0
	placa.visibility_range_end = 40.0
	add_child(placa)
	_fumaca(p + Vector3(-1.8, 12.0, 2.0))


## A torre da vila, o ponto de referência que se vê de longe.
func _torre_da_vila(pos: Vector3) -> void:
	var o := Obra.new(11)
	var t := Transform3D(Basis(), pos)
	o.torre(t, 4)
	o.fechar(self, 700.0)
	var corpo := Obra.solido(self, Vector3(4.4, 12.6, 4.4), t)
	marcar_no_mapa(corpo, Vector2(5, 5), Color(0.85, 0.82, 0.75))
	for s in [-1.0, 1.0]:
		_bandeira(pos + Vector3(s * 1.1, 8.6, 2.45), 0.0, Color(0.62, 0.12, 0.1), 3.2)


## Muralha com quatro portões e torres nos cantos.
func _muros() -> void:
	var o := Obra.new(13)
	var trechos := [
		[Vector3(-LADO, 0, MURALHA_NORTE), Vector3(-PORTAO - 1.6, 0, MURALHA_NORTE)],
		[Vector3(PORTAO + 1.6, 0, MURALHA_NORTE), Vector3(LADO, 0, MURALHA_NORTE)],
		[Vector3(-LADO, 0, FUNDO_SUL), Vector3(-PORTAO - 1.6, 0, FUNDO_SUL)],
		[Vector3(PORTAO + 1.6, 0, FUNDO_SUL), Vector3(LADO, 0, FUNDO_SUL)],
		[Vector3(-LADO, 0, MURALHA_NORTE), Vector3(-LADO, 0, RUA_CRUZADA - 3.6)],
		[Vector3(-LADO, 0, RUA_CRUZADA + 3.6), Vector3(-LADO, 0, FUNDO_SUL)],
		[Vector3(LADO, 0, MURALHA_NORTE), Vector3(LADO, 0, RUA_CRUZADA - 3.6)],
		[Vector3(LADO, 0, RUA_CRUZADA + 3.6), Vector3(LADO, 0, FUNDO_SUL)],
	]
	for trecho: Array in trechos:
		o.muralha(trecho[0], trecho[1], 1)
		var d: Vector3 = trecho[1] - trecho[0]
		var corpo := Obra.solido(self, Vector3(d.length(), 3.8, 1.5),
			Transform3D(Basis(Vector3.UP, atan2(-d.z, d.x)), (trecho[0] + trecho[1]) / 2.0))
		marcar_no_mapa(corpo, Vector2(d.length(), 1.2), Color(0.6, 0.6, 0.62))
	o.fechar(self, 420.0)
	# torres dos cantos e dos portões
	var torres := [Vector3(-LADO, 0, MURALHA_NORTE), Vector3(LADO, 0, MURALHA_NORTE), Vector3(-LADO, 0, FUNDO_SUL), Vector3(LADO, 0, FUNDO_SUL),
		Vector3(-PORTAO - 3.4, 0, MURALHA_NORTE), Vector3(PORTAO + 3.4, 0, MURALHA_NORTE)]
	for i in torres.size():
		var obra := Obra.new(20 + i)
		var t := Transform3D(Basis(), torres[i])
		obra.torre(t, 2 if i < 4 else 3)
		obra.fechar(self, 520.0)
		Obra.solido(self, Vector3(4.4, 6.4 if i < 4 else 9.4, 4.4), t)
	# traves e lampiões nos portões
	for portao: Array in [[Vector3(0, 0, MURALHA_NORTE), 0.0, PORTAO + 0.6], [Vector3(0, 0, FUNDO_SUL), 0.0, PORTAO + 1.6],
			[Vector3(-LADO, 0, RUA_CRUZADA), PI / 2.0, 3.6], [Vector3(LADO, 0, RUA_CRUZADA), PI / 2.0, 3.6]]:
		var onde: Vector3 = portao[0]
		var giro: float = portao[1]
		var meia: float = portao[2]
		var viga := malha(self, caixa_mesh(Vector3(meia * 2.0 + 1.0, 0.6, 0.7)), onde + Vector3.UP * 4.4, _madeira, 120.0)
		viga.rotation.y = giro
		for s in [-1.0, 1.0]:
			var pe: Vector3 = onde + Vector3(s * meia, 0, 0).rotated(Vector3.UP, giro)
			bloco(Vector3(0.6, 4.4, 0.6), pe + Vector3.UP * 2.2, _madeira)
		_bandeira(onde + Vector3.UP * 4.1, giro, Color(0.15, 0.3, 0.55), 1.4)
		_lampiao(onde + Vector3(meia - 0.8, 0, 0).rotated(Vector3.UP, giro) + Vector3(0, 0, 1.6).rotated(Vector3.UP, giro))


func _fonte(p: Vector3) -> void:
	var corpo := solido(forma_cilindro(1.6, 0.8), p + Vector3(0, 0.4, 0))
	malha(corpo, cilindro_mesh(1.55, 1.7, 0.8, 12), Vector3.ZERO, _pedra)
	malha(corpo, cilindro_mesh(1.3, 1.3, 0.06, 12), Vector3(0, 0.41, 0), cor(Color(0.12, 0.42, 0.5)), 60.0, false)
	malha(corpo, cilindro_mesh(0.22, 0.3, 1.4, 8), Vector3(0, 0.9, 0), _pedra)
	malha(corpo, cilindro_mesh(0.7, 0.3, 0.25, 10), Vector3(0, 1.65, 0), _pedra)
	var agua := Efeitos.particulas(Color(0.65, 0.9, 1.0, 0.8), 30, 0.15, 1.6, 0.06)
	agua.gravity = Vector3(0, -4.0, 0)
	agua.position = Vector3(0, 1.8, 0)
	agua.visibility_range_end = 35.0
	corpo.add_child(agua)
	marcar_no_mapa(corpo, Vector2(3.2, 3.2), Color(0.3, 0.7, 0.85))


# ---------------------------------------------------------------- enfeites

func _objeto(nome: String, p: Vector3, giro := 0.0, escala := 1.0, bloqueia := Vector3.ZERO) -> Node3D:
	var no: Node3D = (load(RegiaoBase.ADERECOS + nome + ".gltf") as PackedScene).instantiate()
	no.position = p
	no.rotation.y = giro
	no.scale = Vector3.ONE * escala
	for m: MeshInstance3D in no.find_children("*", "MeshInstance3D", true, false):
		m.visibility_range_end = 60.0
	add_child(no)
	if bloqueia != Vector3.ZERO:
		solido(forma_caixa(bloqueia), p + Vector3(0, bloqueia.y / 2.0, 0), giro)
	return no


func _barril(p: Vector3, raio := 0.42) -> void:
	_objeto("Barrel", p, p.x * 1.7, raio * 2.6, Vector3(raio * 1.8, raio * 2.4, raio * 1.8))


func _mesa(p: Vector3) -> void:
	_objeto("Table_Large", p, 0.4, 0.62, Vector3(1.4, 0.85, 0.9))
	for a in [1.9, 5.0]:
		_objeto("Bench", p + Vector3(cos(a), 0, sin(a)) * 0.95, a + PI / 2.0, 0.7, Vector3(0.9, 0.45, 0.35))


func _lampiao(p: Vector3) -> void:
	var corpo := solido(forma_cilindro(0.16, 3.0), p + Vector3(0, 1.5, 0))
	malha(corpo, cilindro_mesh(0.07, 0.12, 3.0, 6), Vector3.ZERO, cor(Color(0.18, 0.15, 0.14)), 60.0)
	malha(corpo, caixa_mesh(Vector3(0.3, 0.38, 0.3)), Vector3(0, 1.65, 0), cor(Color(1.0, 0.82, 0.4), true), 60.0, false)
	malha(corpo, cilindro_mesh(0.0, 0.28, 0.2, 4), Vector3(0, 1.95, 0), cor(Color(0.18, 0.15, 0.14)), 60.0, false)


## Pano pendurado que balança com o vento.
func _bandeira(topo: Vector3, giro: float, tinta: Color, alto: float) -> void:
	var pivo := Node3D.new()
	pivo.position = topo
	pivo.rotation.y = giro
	add_child(pivo)
	var m := StandardMaterial3D.new()
	m.albedo_color = tinta
	m.roughness = 1.0
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var pano := PlaneMesh.new()
	pano.size = Vector2(alto * 0.42, alto)
	pano.orientation = PlaneMesh.FACE_Z
	var folha := MeshInstance3D.new()
	folha.mesh = pano
	folha.material_override = m
	folha.position = Vector3(0, -alto / 2.0, 0.06)
	folha.visibility_range_end = 150.0
	pivo.add_child(folha)
	var t := pivo.create_tween().set_loops()
	t.tween_property(pivo, "rotation:x", 0.13, 1.3 + fmod(absf(topo.x), 0.7)).set_trans(Tween.TRANS_SINE)
	t.tween_property(pivo, "rotation:x", -0.05, 1.5).set_trans(Tween.TRANS_SINE)


## Fumaça de chaminé.
func _fumaca(p: Vector3) -> void:
	var f := Efeitos.particulas(Color(0.82, 0.82, 0.86, 0.35), 26, 0.2, 0.25, 0.42)
	f.gravity = Vector3(0.25, 0.7, 0.1)
	f.lifetime = 4.0
	f.position = p
	f.visibility_range_end = 120.0
	add_child(f)


func _barraca(p: Vector3, giro: float, tinta: Color) -> void:
	_objeto("Stall_Empty", p, giro, 1.05, Vector3(1.2, 1.2, 2.4))
	var pano := malha(self, caixa_mesh(Vector3(1.5, 0.06, 2.7)), p + Vector3(0, 2.45, 0), cor(tinta), 60.0)
	pano.rotation = Vector3(0, giro, 0.14)
	var coisas := ["Barrel_Apples", "Crate_Wooden", "Bag", "SmallBottles_1"]
	for i in 3:
		var onde := p + Vector3(0.0, 0.92, -0.7 + i * 0.7).rotated(Vector3.UP, giro)
		_objeto(coisas[(i + int(absf(p.z))) % 4], onde, i * 1.3, 0.42)


func _feira_e_enfeites() -> void:
	for p in [Vector3(-5.8, 0, 3.5), Vector3(-6.4, 0, 4.2), Vector3(6.0, 0, -4.5), Vector3(14.6, 0, -21.4),
			Vector3(15.4, 0, -22.2), Vector3(-6.2, 0, -30), Vector3(6.4, 0, -47)]:
		_barril(p)
	var caixotes := [[Vector3(6.6, 0, -5.6), 1.0, 0.3], [Vector3(7.4, 0, -4.8), 0.7, -0.5],
		[Vector3(-15, 0, -19), 1.1, 0.8], [Vector3(-6.5, 0, -47), 1.0, 0.1], [Vector3(16, 0, 3), 0.9, 1.1],
		[Vector3(16.9, 0, 3.4), 0.7, 0.2]]
	for c in caixotes:
		_objeto("Crate_Wooden", c[0], c[2], c[1], Vector3.ONE * c[1] * 0.85)
	_barraca(Vector3(8.2, 0, -10.5), 0.0, Color(0.7, 0.16, 0.12))
	_barraca(Vector3(8.4, 0, -15.5), 0.0, Color(0.15, 0.35, 0.6))
	_barraca(Vector3(-8.0, 0, -9.5), PI, Color(0.25, 0.45, 0.2))
	var o := Obra.new(31)
	for carroca: Array in [[Vector3(-7.6, 0, -17.5), 0.5], [Vector3(15.5, 0, -43), -1.2], [Vector3(-27, 0, -2), 2.4]]:
		o.por("Prop_Wagon", carroca[0] + Vector3(0, 0.02, 0), carroca[1])
		solido(forma_caixa(Vector3(1.9, 1.5, 3.2)), carroca[0] + Vector3(0, 0.75, 0), carroca[1])
	for cerca: Array in [[Vector3(-20, 0, 0), Vector3(-14.5, 0, 0)], [Vector3(-20, 0, 0), Vector3(-20, 0, 4)],
			[Vector3(14, 0, 17), Vector3(26, 0, 17)], [Vector3(-31, 0, -14), Vector3(-23, 0, -14)]]:
		var d: Vector3 = cerca[1] - cerca[0]
		var n := maxi(1, roundi(d.length() / 2.0))
		for i in n:
			o.por("Prop_WoodenFence_Single", cerca[0] + d * ((i + 0.5) / n), atan2(-d.z, d.x), Vector3(d.length() / n / 2.0, 1.25, 1))
		solido(forma_caixa(Vector3(d.length(), 1.1, 0.2)), (cerca[0] + cerca[1]) / 2.0 + Vector3(0, 0.55, 0), atan2(-d.z, d.x))
	o.fechar(self, 140.0)
	for p in [Vector3(5.6, 0, 4), Vector3(-5.6, 0, -5), Vector3(5.6, 0, -20), Vector3(-5.6, 0, -20),
			Vector3(5.6, 0, -32), Vector3(-5.6, 0, -43), Vector3(14, 0, -33.6), Vector3(-14, 0, -33.6)]:
		_lampiao(p)
	_objeto("Bench", Vector3(2.8, 0, -12.2), PI, 1.0, Vector3(2.0, 0.5, 0.6))
	_objeto("Bench", Vector3(-0.6, 0, -9), PI / 2.0, 1.0, Vector3(2.0, 0.5, 0.6))
	_objeto("Bench", Vector3(-9, 0, -34.4), 0.0, 1.0, Vector3(2.0, 0.5, 0.6))
	for f in [[Vector3(-17, 0, 3), 0.2], [Vector3(-15.8, 0, 4), 1.4]]:
		bloco(Vector3(1.3, 0.8, 0.9), f[0] + Vector3(0, 0.4, 0), cor(Color(0.82, 0.68, 0.28)), f[1])
	_fumaca(Vector3(-11, 9.0, -23))
	_fumaca(Vector3(12, 10.5, -14))
	_fumaca(Vector3(-23, 6.0, -45))


## Árvores (sólidas), arbustos e canteiros de flores dentro da cidade.
func _verde() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	var arvores := [Vector3(-29, 0, -3), Vector3(28, 0, -1), Vector3(-30, 0, -30), Vector3(29, 0, -25),
		Vector3(-15, 0, 18), Vector3(8.4, 0, 18), Vector3(-29, 0, 9), Vector3(29, 0, 14),
		Vector3(-17, 0, -48), Vector3(17, 0, -47), Vector3(-29, 0, -13), Vector3(29, 0, -45)]
	var especies := ["CommonTree_3", "CommonTree_5", "CommonTree_1"]
	for i in arvores.size():
		var p: Vector3 = arvores[i]
		var m := Vegetacao.modelo(especies[i % 3], "outono" if i % 4 == 1 else "", 8.0)
		var no := MeshInstance3D.new()
		no.mesh = m[0]
		no.transform = Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.75, 0.95)), p) * (m[1] as Transform3D)
		no.visibility_range_end = 150.0
		add_child(no)
		var corpo := solido(forma_cilindro(0.4, 3.0), p + Vector3(0, 1.5, 0), 0.0, Jogador.CAMADA_VEGETACAO)
		marcar_no_mapa(corpo, Vector2(2.4, 2.4), Color(0.3, 0.55, 0.25))
	for tipo: Array in [["Bush_Common_Flowers", 40, 0.45, 0.8], ["Flower_4_Group", 70, 0.35, 0.6], ["Grass_Common_Short", 260, 0.25, 0.45], ["Clover_1", 60, 0.4, 0.7]]:
		var lugares: Array[Transform3D] = []
		var m := Vegetacao.modelo(tipo[0], "", 1.4)
		while lugares.size() < int(tipo[1]):
			var x := rng.randf_range(5.8, 31.5) * (1.0 if rng.randf() < 0.5 else -1.0)
			var z := rng.randf_range(MURALHA_NORTE + 2.0, FUNDO_SUL - 1.5)
			if (z > -41.0 and z < -33.0) or (absf(x) < 13.0 and z > -18.0 and z < 0.0):
				continue
			var e := rng.randf_range(tipo[2], tipo[3])
			lugares.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * e), Vector3(x, 0, z)) * (m[1] as Transform3D))
		copias(m[0], null, lugares, 45.0, false)


## Alvos de treino a distâncias diferentes.
func _alvos() -> void:
	for p in [Vector3(-3.0, 0, -6.0), Vector3(4.0, 0, -18.0), Vector3(-2.0, 0, -29.0)]:
		var alvo := Alvo.new()
		alvo.position = p
		add_child(alvo)


# ---------------------------------------------------------------- Oakhaven (lado viking)

## O salão comprido, a casa de hidromel e o laguinho com doca e barcos.
func _oakhaven() -> void:
	_salao(Vector3(-25, 0, 17), 12, 8, PI / 2.0, "Salão de Oakhaven", Color(0.72, 0.6, 0.5))
	_salao(Vector3(-27, 0, -22), 8, 6, PI / 2.0, "Hidromel", Color(0.9, 0.75, 0.55))
	for i in 3:
		_barril(Vector3(-21.8, 0, -23.6 + i * 1.3))
	_mesa(Vector3(-21.0, 0, -19.5))

	var lago := Vector3(24, 0, -21)
	var agua_mat := StandardMaterial3D.new()
	agua_mat.albedo_color = Color(0.1, 0.34, 0.42, 0.92)
	agua_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	agua_mat.roughness = 0.08
	agua_mat.metallic = 0.2
	malha(self, cilindro_mesh(4.3, 4.3, 0.05, 28), lago + Vector3(0, 0.07, 0), agua_mat, 90.0, false)
	var pedra_do_lago := Vegetacao.modelo("Rock_Medium_1", "", 2.0)
	var borda: Array[Transform3D] = []
	for i in 18:
		var a := TAU * i / 18.0
		borda.append(Transform3D(Basis(Vector3.UP, a * 3.0).scaled(Vector3(0.4, 0.22, 0.4)), lago + Vector3(cos(a) * 4.45, -0.02, sin(a) * 4.45)) * (pedra_do_lago[1] as Transform3D))
	copias(pedra_do_lago[0], null, borda, 70.0)
	solido(forma_cilindro(4.2, 1.2), lago + Vector3(0, 0.6, 0))
	var o := Obra.new(33)
	for i in 3:
		o.por("Floor_WoodDark", lago + Vector3(-4.2 + i * 1.5, 0.24, 0), 0.0, Vector3(0.75, 1, 1.0))
	for x in [-4.6, -2.6, -0.9]:
		for z in [-1.0, 1.0]:
			o.tronco(0.09, 0.11, 0.8, Transform3D(Basis(), lago + Vector3(x, 0.2, z)), _madeira, 6)
	for b: Array in [[Vector3(0.9, 0.18, 2.0), 0.3], [Vector3(1.5, 0.18, -1.8), -0.5]]:
		var t := Transform3D(Basis(Vector3.UP, b[1]), lago + b[0])
		o.bloco(Vector3(2.4, 0.28, 0.9), t, _madeira)
		for ponta in [-1.0, 1.0]:
			o.tronco(0.04, 0.4, 0.9, t * Transform3D(Basis(Vector3.BACK, -ponta * 1.15), Vector3(ponta * 1.5, 0.18, 0)), _madeira, 4)
	o.fechar(self, 90.0)


## Salão de madeira com telhado escuro, carrancas nas pontas e tochas na porta.
func _salao(p: Vector3, comp: int, larg: int, giro: float, nome: String, tom: Color) -> void:
	var o := Obra.new(40 + comp)
	var t := Transform3D(Basis(Vector3.UP, giro), p)
	var porta := -PI / 2.0 if p.z < 0.0 else PI / 2.0
	o.tingir(tom)
	for lado: Array in Obra._lados(larg, comp):
		for i in int(lado[1]):
			var q: Vector2 = lado[2] + lado[3] * i
			var onde := Vector3(q.x, 0, q.y)
			if is_equal_approx(lado[0], porta) and i == int(lado[1]) / 2:
				o.por_em(t, "Wall_Plaster_Door_Round", onde, lado[0])
				o.por_em(t, "DoorFrame_Round_WoodDark", onde, lado[0])
				o.por_em(t, "Door_8_Round", onde + Basis(Vector3.UP, lado[0]) * Vector3(-0.53, 0, 0), lado[0])
			else:
				o.por_em(t, "Wall_Plaster_WoodGrid", onde, lado[0])
	for canto in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		o.por_em(t, "Corner_ExteriorWide_Wood", Vector3(canto.x * larg / 2.0, 0, canto.y * comp / 2.0))
	o.tingir(Color(0.55, 0.42, 0.34))
	o.telhado(t, larg, comp, 3.0)
	# traves cruzadas em forma de carranca nas duas pontas
	var madeira := Obra.madeira()
	for ponta in [-1.0, 1.0]:
		for s in [-1.0, 1.0]:
			var alto := 3.0 + larg * 0.62
			o.bloco(Vector3(0.18, 2.0, 0.18), t * Transform3D(Basis(Vector3.BACK, s * 0.62), Vector3(s * -0.5, alto + 0.35, ponta * (comp / 2.0 + 0.8))), madeira)
			o.tronco(0.02, 0.16, 0.55, t * Transform3D(Basis(Vector3.BACK, s * 1.15), Vector3(s * -1.3, alto + 1.2, ponta * (comp / 2.0 + 0.8))), madeira, 6)
	o.tingir()
	o.fechar(self, 300.0)
	var corpo := Obra.solido(self, Vector3(larg, 3.4, comp), t)
	marcar_no_mapa(corpo, Vector2(larg, comp), Color(0.55, 0.36, 0.22))
	# a porta fica no lado virado pro meio da vila
	var frente := Vector3(0, 0, -larg / 2.0) if p.z > 0.0 else Vector3(0, 0, larg / 2.0)
	var letreiro := Label3D.new()
	letreiro.text = nome
	letreiro.position = p + frente * 1.1 + Vector3(0, 3.05, 0)
	letreiro.rotation.y = PI if p.z > 0.0 else 0.0
	letreiro.font_size = 48
	letreiro.pixel_size = 0.006
	letreiro.outline_size = 10
	letreiro.modulate = Color("#eee1b6")
	letreiro.visibility_range_end = 40.0
	add_child(letreiro)
	for s in [-1.4, 1.4]:
		_objeto("Torch_Metal", p + frente * 1.06 + Vector3(s, 1.7, 0), PI if p.z > 0.0 else 0.0, 1.2)
