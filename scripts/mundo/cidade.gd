class_name Cidade
extends MundoBase
## A cidadezinha: céu, chão, calçamento, casas, taverna (dá pra entrar), muralha e enfeites.

## [posição x, posição z, largura, altura, profundidade, giro]
const CASAS := [
	[9.0, -1.0, 5.5, 3.8, 5.0, -0.2],
	[-12.0, -13.0, 6.0, 5.5, 6.0, 0.35],
	[12.5, -14.0, 6.5, 4.8, 5.5, -0.4],
	[-10.0, -23.0, 6.0, 5.0, 5.0, 0.0],
	[10.0, -26.0, 7.0, 6.5, 6.0, 0.15],
	[-19.0, -30.0, 6.0, 7.0, 6.0, 0.4],
	[20.0, -33.0, 5.0, 6.0, 7.0, -0.3],
	[-11.0, 11.0, 5.5, 4.0, 5.0, -0.25],
	[11.0, 12.0, 5.0, 4.5, 5.5, 0.2],
	[-22.0, -8.0, 6.0, 4.5, 5.0, 0.5],
	[22.0, -9.0, 5.0, 4.0, 6.0, -0.5],
	[-11.0, -43.0, 7.0, 6.0, 6.0, 0.2],
	[11.0, -44.0, 6.0, 7.5, 6.0, -0.15],
	[-24.0, 8.0, 5.0, 4.0, 5.0, 0.8],
	[24.0, 6.0, 5.5, 4.2, 5.0, -0.7],
	[24.0, -45.0, 6.0, 5.0, 6.0, 0.3],
	[-24.0, -45.0, 6.0, 5.5, 6.0, -0.3],
]
const TAVERNA := Vector3(-10.5, 0, -1.5)
const LADO := 33.0              # muro leste/oeste
const FUNDO_SUL := 22.0
const MURALHA_NORTE := -52.0
const PORTAO := 4.0             # meia largura do portão norte

## Pro clima de cada região mexer (atmosfera.gd).
var ambiente: Environment
var sol: DirectionalLight3D

var _parede: Material
var _telhado: Material
var _pedra: Material
var _madeira: Material
var _folha: Material


func _ready() -> void:
	_parede = textura("parede", 2.2)
	_telhado = textura("telhado", 1.8)
	_pedra = textura("rocha", 2.0, Color(1.15, 1.12, 1.05))
	_madeira = textura("madeira", 1.6)
	_folha = folhagem(1.5)
	_montar_ceu()
	_montar_chao()
	for c in CASAS:
		_casa(Vector3(c[0], 0, c[1]), c[2], c[3], c[4], c[5])
	_montar_taverna(TAVERNA)
	_montar_torre(Vector3(0, 0, -36))
	_montar_muros()
	_montar_fonte(Vector3(2.8, 0, -9))
	_montar_enfeites()
	_montar_verde()
	_montar_alvos()
	_montar_oakhaven()


# ---------------------------------------------------------------- céu e chão

func _montar_ceu() -> void:
	var ceu_mat := ProceduralSkyMaterial.new()
	ceu_mat.sky_top_color = Color(0.07, 0.36, 0.48)
	ceu_mat.sky_horizon_color = Color(0.72, 0.87, 0.80)
	ceu_mat.ground_horizon_color = Color(0.72, 0.87, 0.80)
	ceu_mat.ground_bottom_color = Color(0.35, 0.55, 0.50)
	var ceu := Sky.new()
	ceu.sky_material = ceu_mat
	ceu.radiance_size = Sky.RADIANCE_SIZE_64
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = ceu
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.7
	env.fog_enabled = true
	env.fog_light_color = Color(0.66, 0.79, 0.74)
	env.fog_density = 0.0085     # esconde o que está longe (e some de desenhar)
	env.fog_sky_affect = 0.15
	env.fog_sun_scatter = 0.25
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.12
	env.tonemap_white = 1.3
	# golpes, magias e avisos brilham um pouco
	env.glow_enabled = true
	env.glow_intensity = 0.55
	env.glow_bloom = 0.04
	env.glow_hdr_threshold = 0.95
	# cor um pouco mais viva e com mais contraste: custa quase nada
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
	sol.directional_shadow_max_distance = 55.0
	add_child(sol)


func _montar_chao() -> void:
	# um chão sólido só, da cidade até o fundo da floresta (topo em y = 0); sobra pro lado
	# direito, onde os testes montam a arena deles
	var tam := Vector3(780, 1, 780)
	var base := solido(forma_caixa(tam), Vector3(80, -0.5, -300))
	malha(base, caixa_mesh(tam), Vector3.ZERO, textura("grama", 4.0))
	# ruas e praça (só visual, um pouco acima da grama)
	var pedras := textura("pedras", 3.0)
	malha(self, caixa_mesh(Vector3(11, 0.04, 74)), Vector3(0, 0.02, -17), pedras, 0.0, false)
	malha(self, caixa_mesh(Vector3(26, 0.04, 18)), Vector3(0, 0.025, -9), pedras, 0.0, false)
	malha(self, caixa_mesh(Vector3(44, 0.04, 5)), Vector3(0, 0.03, -37), pedras, 0.0, false)


# ---------------------------------------------------------------- construções

func _casa(pos: Vector3, larg: float, alt: float, fundo: float, giro: float) -> void:
	var tam := Vector3(larg, alt, fundo)
	var corpo := bloco(tam, pos + Vector3(0, alt / 2.0, 0), _parede, giro)
	marcar_no_mapa(corpo, Vector2(larg, fundo), Color(0.75, 0.4, 0.28))
	var telhado := PrismMesh.new()
	telhado.size = Vector3(larg + 0.6, larg * 0.42, fundo + 0.6)
	malha(corpo, telhado, Vector3(0, alt / 2.0 + larg * 0.21, 0), _telhado)
	# porta fechada, chaminé
	malha(corpo, caixa_mesh(Vector3(1.1, 2.0, 0.1)), Vector3(0, -alt / 2.0 + 1.0, fundo / 2.0 + 0.04),
		_madeira, 60.0, false)
	malha(corpo, caixa_mesh(Vector3(0.5, 1.2, 0.5)), Vector3(larg * 0.25, alt / 2.0 + larg * 0.3, 0), _pedra, 60.0)
	# o que fica atrás das casas não precisa ser desenhado
	var oc := OccluderInstance3D.new()
	var forma := BoxOccluder3D.new()
	forma.size = tam * 0.95
	oc.occluder = forma
	corpo.add_child(oc)


## Casa oca com a porta aberta: só dá pra passar pela porta.
func _montar_taverna(p: Vector3) -> void:
	var larg := 7.0     # leste-oeste
	var fundo := 8.0    # norte-sul
	var alt := 3.6
	var esp := 0.35
	var vao := 2.2      # largura da porta, na parede leste (virada pra rua)
	var lado := (fundo - vao) / 2.0
	bloco(Vector3(esp, alt, fundo), p + Vector3(-larg / 2.0, alt / 2.0, 0), _parede)
	bloco(Vector3(larg, alt, esp), p + Vector3(0, alt / 2.0, -fundo / 2.0), _parede)
	bloco(Vector3(larg, alt, esp), p + Vector3(0, alt / 2.0, fundo / 2.0), _parede)
	bloco(Vector3(esp, alt, lado), p + Vector3(larg / 2.0, alt / 2.0, -(vao + lado) / 2.0), _parede)
	bloco(Vector3(esp, alt, lado), p + Vector3(larg / 2.0, alt / 2.0, (vao + lado) / 2.0), _parede)
	# verga em cima da porta e batentes
	bloco(Vector3(esp, alt - 2.5, vao), p + Vector3(larg / 2.0, 2.5 + (alt - 2.5) / 2.0, 0), _parede)
	for sz in [-1.0, 1.0]:
		malha(self, caixa_mesh(Vector3(esp + 0.08, 2.5, 0.14)), p + Vector3(larg / 2.0, 1.25, sz * vao / 2.0), _madeira)
	# porta aberta, encostada por dentro
	bloco(Vector3(vao * 0.85, 2.4, 0.1), p + Vector3(larg / 2.0 - vao * 0.45, 1.2, -vao / 2.0 - 0.06), _madeira)
	# piso, forro (a câmera não sobe além dele) e telhado
	malha(self, caixa_mesh(Vector3(larg, 0.05, fundo)), p + Vector3(0, 0.035, 0), _madeira, 0.0, false)
	var forro := bloco(Vector3(larg + 0.2, 0.2, fundo + 0.2), p + Vector3(0, alt + 0.1, 0), _madeira)
	marcar_no_mapa(forro, Vector2(larg, fundo), Color(0.9, 0.65, 0.25))
	var telhado := PrismMesh.new()
	telhado.size = Vector3(larg + 0.8, 2.6, fundo + 0.8)
	malha(self, telhado, p + Vector3(0, alt + 0.2 + 1.3, 0), _telhado)

	# dentro: balcão, mesas com bancos, barris, lareira e luz
	bloco(Vector3(0.8, 1.05, 4.0), p + Vector3(-2.2, 0.52, -0.8), _madeira)
	for z in [-2.4, -1.4]:
		_barril(p + Vector3(-3.0, 0, z), 0.34)
	for m in [Vector3(0.6, 0, -2.3), Vector3(0.9, 0, 2.2)]:
		_mesa(p + m)
	bloco(Vector3(2.0, 1.3, 0.6), p + Vector3(-1.2, 0.65, fundo / 2.0 - 0.5), _pedra)
	malha(self, caixa_mesh(Vector3(1.1, 0.5, 0.05)), p + Vector3(-1.2, 0.55, fundo / 2.0 - 0.83),
		cor(Color(1.0, 0.5, 0.12), true), 30.0, false)
	var fogo := OmniLight3D.new()
	fogo.light_color = Color(1.0, 0.7, 0.4)
	fogo.light_energy = 2.2
	fogo.omni_range = 7.0
	fogo.position = p + Vector3(0, 2.6, 0.5)
	add_child(fogo)

	# placa na rua
	var placa := Label3D.new()
	placa.text = "TAVERNA"
	placa.font_size = 72
	placa.outline_size = 18
	placa.pixel_size = 0.006
	placa.modulate = Color(1.0, 0.86, 0.5)
	placa.position = p + Vector3(larg / 2.0 + 0.25, 3.0, 0)
	placa.rotation.y = PI / 2.0
	placa.visibility_range_end = 40.0
	add_child(placa)


func _montar_torre(pos: Vector3) -> void:
	var corpo := bloco(Vector3(5, 12, 5), pos + Vector3(0, 6, 0), _parede)
	marcar_no_mapa(corpo, Vector2(5, 5), Color(0.85, 0.82, 0.75))
	malha(corpo, cilindro_mesh(0.0, 4.0, 4.5, 8), Vector3(0, 8.2, 0), _telhado)
	for sx in [-1.2, 1.2]:
		malha(corpo, caixa_mesh(Vector3(0.9, 3.2, 0.08)), Vector3(sx, 0.5, 2.55), cor(Color(0.6, 0.1, 0.1)), 80.0)


## Muralha ao norte com portão (saída pra floresta) e muros baixos nos outros lados.
func _montar_muros() -> void:
	var seg := LADO - PORTAO
	for s in [-1.0, 1.0]:
		var m := bloco(Vector3(seg, 3.6, 1.2), Vector3(s * (PORTAO + seg / 2.0), 1.8, MURALHA_NORTE), _pedra)
		marcar_no_mapa(m, Vector2(seg, 1.2), Color(0.6, 0.6, 0.62))
		bloco(Vector3(1.8, 5.2, 1.8), Vector3(s * (PORTAO + 0.9), 2.6, MURALHA_NORTE), _pedra)
		_lampiao(Vector3(s * (PORTAO - 0.6), 0, MURALHA_NORTE + 1.4))
	bloco(Vector3(PORTAO * 2 + 3.6, 1.0, 1.0), Vector3(0, 5.3, MURALHA_NORTE), _madeira)
	var ameia := caixa_mesh(Vector3(1.1, 0.7, 1.2))
	var x := PORTAO + 3.0
	while x < LADO - 0.5:
		for s in [-1.0, 1.0]:
			malha(self, ameia, Vector3(s * x, 3.95, MURALHA_NORTE), _pedra, 90.0)
		x += 2.4

	var comprimento := FUNDO_SUL - MURALHA_NORTE
	var meio := (FUNDO_SUL + MURALHA_NORTE) / 2.0
	for s in [-1.0, 1.0]:
		var lado := bloco(Vector3(1.0, 2.4, comprimento), Vector3(s * LADO, 1.2, meio), _pedra)
		marcar_no_mapa(lado, Vector2(1.0, comprimento), Color(0.6, 0.6, 0.62))
	var sul := bloco(Vector3(LADO * 2 + 1, 2.4, 1.0), Vector3(0, 1.2, FUNDO_SUL), _pedra)
	marcar_no_mapa(sul, Vector2(LADO * 2, 1.0), Color(0.6, 0.6, 0.62))


func _montar_fonte(p: Vector3) -> void:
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

func _barril(p: Vector3, raio := 0.42) -> void:
	var alt := raio * 2.4
	var corpo := solido(forma_cilindro(raio, alt), p + Vector3(0, alt / 2.0, 0))
	malha(corpo, cilindro_mesh(raio * 0.85, raio * 0.85, alt, 9), Vector3.ZERO, _madeira, 55.0)
	for y in [-alt * 0.28, alt * 0.28]:
		malha(corpo, cilindro_mesh(raio * 0.92, raio * 0.92, 0.08, 9), Vector3(0, y, 0), cor(Color(0.25, 0.24, 0.24)), 40.0, false)


func _caixote(p: Vector3, tam: float, giro: float) -> void:
	var c := bloco(Vector3.ONE * tam, p + Vector3(0, tam / 2.0, 0), _madeira, giro)
	c.get_child(1).visibility_range_end = 60.0


func _mesa(p: Vector3) -> void:
	var corpo := solido(forma_cilindro(0.65, 0.85), p + Vector3(0, 0.42, 0))
	malha(corpo, cilindro_mesh(0.7, 0.7, 0.1, 10), Vector3(0, 0.38, 0), _madeira, 35.0)
	malha(corpo, cilindro_mesh(0.1, 0.16, 0.76, 6), Vector3(0, -0.04, 0), _madeira, 35.0)
	malha(corpo, cilindro_mesh(0.09, 0.07, 0.18, 6), Vector3(0.2, 0.52, 0.1), cor(Color(0.75, 0.62, 0.35)), 20.0, false)
	for a in [0.4, 3.5]:
		var banco := p + Vector3(cos(a), 0, sin(a)) * 1.1
		var b := solido(forma_cilindro(0.28, 0.5), banco + Vector3(0, 0.25, 0))
		malha(b, cilindro_mesh(0.28, 0.24, 0.5, 8), Vector3.ZERO, _madeira, 35.0)


func _lampiao(p: Vector3) -> void:
	var corpo := solido(forma_cilindro(0.16, 3.0), p + Vector3(0, 1.5, 0))
	malha(corpo, cilindro_mesh(0.07, 0.12, 3.0, 6), Vector3.ZERO, cor(Color(0.18, 0.15, 0.14)), 60.0)
	malha(corpo, caixa_mesh(Vector3(0.3, 0.38, 0.3)), Vector3(0, 1.65, 0), cor(Color(1.0, 0.82, 0.4), true), 60.0, false)
	malha(corpo, cilindro_mesh(0.0, 0.28, 0.2, 4), Vector3(0, 1.95, 0), cor(Color(0.18, 0.15, 0.14)), 60.0, false)


## Barraca de feira com toldo listrado e mercadoria.
func _barraca(p: Vector3, giro: float, tinta: Color) -> void:
	var balcao := bloco(Vector3(2.4, 0.9, 1.1), p + Vector3(0, 0.45, 0), _madeira, giro)
	for sx in [-1.1, 1.1]:
		for sz in [-0.5, 0.5]:
			malha(balcao, caixa_mesh(Vector3(0.1, 2.0, 0.1)), Vector3(sx, 0.9, sz), _madeira, 45.0)
	for i in 6:
		var faixa := malha(balcao, caixa_mesh(Vector3(0.45, 0.06, 1.7)), Vector3(-1.125 + i * 0.45, 1.95, 0.1),
			cor(tinta if i % 2 == 0 else Color(0.93, 0.9, 0.82)), 60.0)
		faixa.rotation.x = 0.18
	var frutas := [Color(0.8, 0.15, 0.1), Color(0.95, 0.6, 0.1), Color(0.5, 0.65, 0.2), Color(0.85, 0.75, 0.5)]
	for i in 12:
		var bola := SphereMesh.new()
		bola.radius = 0.13
		bola.height = 0.24
		bola.radial_segments = 6
		bola.rings = 3
		malha(balcao, bola, Vector3(-0.95 + (i % 6) * 0.38, 0.55, -0.22 + (i / 6) * 0.42), cor(frutas[(i / 3) % 4]), 25.0, false)


func _carroca(p: Vector3, giro: float) -> void:
	var c := bloco(Vector3(1.6, 0.6, 2.6), p + Vector3(0, 0.8, 0), _madeira, giro)
	for sx in [-0.9, 0.9]:
		var roda := malha(c, cilindro_mesh(0.55, 0.55, 0.12, 10), Vector3(sx, -0.25, 0.5), cor(Color(0.28, 0.18, 0.1)), 50.0)
		roda.rotation.z = PI / 2.0
	malha(c, caixa_mesh(Vector3(0.1, 0.1, 1.4)), Vector3(0, -0.1, -1.9), _madeira, 50.0)
	for i in 3:
		var saco := SphereMesh.new()
		saco.radius = 0.4
		saco.height = 0.6
		saco.radial_segments = 8
		saco.rings = 4
		malha(c, saco, Vector3(-0.3 + 0.3 * i, 0.5, -0.5 + 0.55 * i), cor(Color(0.72, 0.62, 0.42)), 40.0)


func _banco(p: Vector3, giro: float) -> void:
	var b := bloco(Vector3(2.0, 0.5, 0.6), p + Vector3(0, 0.25, 0), _madeira, giro)
	malha(b, caixa_mesh(Vector3(2.0, 0.6, 0.12)), Vector3(0, 0.55, -0.26), _madeira, 40.0)


func _feno(p: Vector3, giro: float) -> void:
	bloco(Vector3(1.3, 0.8, 0.9), p + Vector3(0, 0.4, 0), cor(Color(0.82, 0.68, 0.28)), giro)


func _cerca(de: Vector3, ate: Vector3) -> void:
	var d := ate - de
	var giro := atan2(-d.z, d.x)
	var meio := (de + ate) / 2.0
	var corpo := solido(forma_caixa(Vector3(d.length(), 1.1, 0.2)), meio + Vector3(0, 0.55, 0), giro)
	for y in [-0.1, 0.3]:
		malha(corpo, caixa_mesh(Vector3(d.length(), 0.09, 0.06)), Vector3(0, y, 0), _madeira, 45.0, false)
	var n := int(d.length() / 1.2) + 1
	for i in n + 1:
		malha(corpo, caixa_mesh(Vector3(0.13, 1.1, 0.13)), Vector3(-d.length() / 2.0 + i * d.length() / n, 0, 0), _madeira, 45.0)


func _montar_enfeites() -> void:
	for p in [Vector3(-5.8, 0, 3.5), Vector3(-6.4, 0, 4.2), Vector3(6.0, 0, -4.5), Vector3(14.0, 0, -22),
			Vector3(14.7, 0, -22.6), Vector3(-6.2, 0, -30), Vector3(6.4, 0, -46)]:
		_barril(p)
	var caixotes := [[Vector3(6.6, 0, -5.6), 1.0, 0.3], [Vector3(7.4, 0, -4.8), 0.7, -0.5],
		[Vector3(-15, 0, -19), 1.1, 0.8], [Vector3(-6.5, 0, -46), 1.0, 0.1], [Vector3(16, 0, 3), 0.9, 1.1],
		[Vector3(16.9, 0, 3.4), 0.7, 0.2]]
	for c in caixotes:
		_caixote(c[0], c[1], c[2])
	_barraca(Vector3(8.2, 0, -10.5), -PI / 2.0, Color(0.7, 0.16, 0.12))
	_barraca(Vector3(8.4, 0, -15.5), -PI / 2.0, Color(0.15, 0.35, 0.6))
	_barraca(Vector3(-8.0, 0, -9.5), PI / 2.0, Color(0.25, 0.45, 0.2))
	_carroca(Vector3(-7.5, 0, -17.5), 0.5)
	_carroca(Vector3(15.5, 0, -39), -1.2)
	for p in [Vector3(5.9, 0, 4), Vector3(-5.9, 0, -5), Vector3(5.9, 0, -20), Vector3(-5.9, 0, -20),
			Vector3(5.9, 0, -32), Vector3(-5.9, 0, -42), Vector3(14, 0, -35), Vector3(-14, 0, -35)]:
		_lampiao(p)
	_banco(Vector3(2.8, 0, -12.2), PI)
	_banco(Vector3(-0.6, 0, -9), PI / 2.0)
	_banco(Vector3(-9, 0, -37.5), 0.0)
	for f in [[Vector3(-17, 0, 3), 0.2], [Vector3(-15.8, 0, 4), 1.4], [Vector3(-16.4, 0.8, 3.5), 0.7]]:
		_feno(f[0], f[1])
	_cerca(Vector3(-20, 0, 0), Vector3(-14.5, 0, 0))
	_cerca(Vector3(-20, 0, 0), Vector3(-20, 0, 7))
	_cerca(Vector3(14, 0, 17), Vector3(26, 0, 17))
	_cerca(Vector3(-26, 0, -18), Vector3(-17, 0, -18))
	_cerca(Vector3(17, 0, -20), Vector3(28, 0, -20))


## Árvores (sólidas), arbustos e canteiros de flores dentro da cidade.
func _montar_verde() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	var arvores := [Vector3(-27, 0, -2), Vector3(27, 0, -1), Vector3(-28, 0, -22), Vector3(28, 0, -26),
		Vector3(-15, 0, 18), Vector3(6.8, 0, 17), Vector3(-28, 0, 16), Vector3(29, 0, 14),
		Vector3(-17, 0, -40), Vector3(18, 0, -48), Vector3(-29, 0, -36), Vector3(29, 0, -40)]
	for p in arvores:
		var corpo := solido(forma_cilindro(0.45, 3.0), p + Vector3(0, 1.5, 0), 0.0, Jogador.CAMADA_VEGETACAO)
		malha(corpo, cilindro_mesh(0.24, 0.38, 2.8, 7), Vector3(0, -0.1, 0), textura("madeira", 1.0, Color(0.7, 0.6, 0.55)), 80.0)
		for c in [[Vector3(0, 2.0, 0), 1.7], [Vector3(0.8, 1.5, 0.3), 1.1], [Vector3(-0.7, 1.6, -0.5), 1.2]]:
			var bola := SphereMesh.new()
			bola.radius = c[1]
			bola.height = c[1] * 1.6
			bola.radial_segments = 8
			bola.rings = 4
			malha(corpo, bola, c[0], _folha, 90.0)
		marcar_no_mapa(corpo, Vector2(2.4, 2.4), Color(0.3, 0.55, 0.25))

	var arbustos: Array[Transform3D] = []
	var flores: Array[Array] = [[], [], []]
	for i in 90:
		var x := rng.randf_range(6.5, 31.0) * (1.0 if rng.randf() < 0.5 else -1.0)
		var z := rng.randf_range(MURALHA_NORTE + 2.0, FUNDO_SUL - 1.5)
		var e := rng.randf_range(0.6, 1.3)
		arbustos.append(Transform3D(Basis().scaled(Vector3(e, e * 0.8, e)), Vector3(x, 0.25 * e, z)))
	for i in 260:
		var x := rng.randf_range(5.8, 30.0) * (1.0 if rng.randf() < 0.5 else -1.0)
		var z := rng.randf_range(MURALHA_NORTE + 2.0, FUNDO_SUL - 1.5)
		flores[i % 3].append(Transform3D(Basis(), Vector3(x, 0.14, z)))
	var moita := SphereMesh.new()
	moita.radius = 0.55
	moita.height = 0.9
	moita.radial_segments = 7
	moita.rings = 3
	copias(moita, _folha, arbustos, 55.0)
	var tintas := [Color(0.95, 0.85, 0.25), Color(0.9, 0.35, 0.4), Color(0.92, 0.92, 0.95)]
	for i in 3:
		var lista: Array[Transform3D] = []
		lista.assign(flores[i])
		copias(caixa_mesh(Vector3(0.14, 0.14, 0.14)), cor(tintas[i]), lista, 30.0, false)


## Alvos de treino a distâncias diferentes.
func _montar_alvos() -> void:
	for p in [Vector3(-3.0, 0, -6.0), Vector3(4.0, 0, -18.0), Vector3(-2.0, 0, -29.0)]:
		var alvo := Alvo.new()
		alvo.position = p
		add_child(alvo)


# ---------------------------------------------------------------- Oakhaven (lado viking)

## O salão comprido, a casa de hidromel, a doca com barcos e a paliçada com portão.
func _montar_oakhaven() -> void:
	_salao_viking(Vector3(-25, 0, 17), 13.0, 6.0, "Salão de Oakhaven")
	_salao_viking(Vector3(-27, 0, -35), 8.0, 7.0, "Hidromel")
	for i in 4:
		_barril(Vector3(-22.4, 0, -37.5 + i * 1.3))
	_mesa(Vector3(-21.5, 0, -32.5))

	# lago pequeno com doca e dois barcos
	var lago := Vector3(28, 0, -34)
	var agua_mat := StandardMaterial3D.new()
	agua_mat.albedo_color = Color(0.1, 0.34, 0.42, 0.9)
	agua_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	agua_mat.roughness = 0.08
	agua_mat.metallic = 0.2
	malha(self, cilindro_mesh(4.6, 4.6, 0.05, 28), lago + Vector3(0, 0.045, 0), agua_mat, 90.0, false)
	for i in 16:
		var a := TAU * i / 16.0
		malha(self, Natureza.pedregulho(i % 3), lago + Vector3(cos(a) * 4.7, 0.08, sin(a) * 4.7), Natureza.material_rocha(0.4), 60.0).scale = Vector3.ONE * 0.35
	solido(forma_cilindro(4.4, 1.2), lago + Vector3(0, 0.6, 0))
	for i in 7:
		malha(self, caixa_mesh(Vector3(0.55, 0.08, 1.9)), lago + Vector3(-4.6 + i * 0.6, 0.2, 0), _madeira, 60.0)
	for x in [-4.4, -2.4, -0.8]:
		for z in [-0.95, 0.95]:
			malha(self, cilindro_mesh(0.09, 0.11, 0.8, 6), lago + Vector3(x, 0.3, z), _madeira, 50.0)
	for b: Array in [[Vector3(0.6, 0.22, 1.9), 0.3], [Vector3(1.2, 0.22, -1.8), -0.5]]:
		var casco := malha(self, caixa_mesh(Vector3(2.6, 0.3, 0.9)), lago + b[0], _madeira, 60.0)
		casco.rotation.y = b[1]
		for ponta in [-1.0, 1.0]:
			var proa := malha(casco, cilindro_mesh(0.05, 0.42, 0.9, 4), Vector3(ponta * 1.6, 0.18, 0), _madeira, 60.0)
			proa.rotation.z = -ponta * 1.1

	# paliçada junto ao muro sul, com o portão no meio
	for lado in [-1.0, 1.0]:
		var x := 4.0
		while x < 15.0:
			var alto := 2.4 + 0.25 * sin(x * 7.0)
			malha(self, cilindro_mesh(0.03, 0.22, alto, 6), Vector3(lado * x, alto / 2.0, 20.4), _madeira, 60.0)
			x += 0.45
		solido(forma_caixa(Vector3(11.0, 2.4, 0.4)), Vector3(lado * 9.5, 1.2, 20.4))
		bloco(Vector3(0.6, 4.2, 0.6), Vector3(lado * 3.6, 2.1, 20.4), _madeira)
	malha(self, caixa_mesh(Vector3(8.2, 0.5, 0.5)), Vector3(0, 4.0, 20.4), _madeira, 80.0)


## Casa comprida de telhado alto, com as traves cruzadas nas pontas.
func _salao_viking(p: Vector3, comp: float, larg: float, nome: String) -> void:
	var corpo := bloco(Vector3(comp, 2.6, larg), p + Vector3(0, 1.3, 0), _madeira)
	marcar_no_mapa(corpo, Vector2(comp, larg), Color(0.55, 0.36, 0.22))
	var cume := PrismMesh.new()
	cume.size = Vector3(larg + 1.4, larg * 0.62, comp + 0.8)
	var telhado := malha(corpo, cume, Vector3(0, 1.3 + larg * 0.31, 0), textura("telhado", 1.6, Color(0.5, 0.42, 0.34)), 130.0)
	telhado.rotation.y = PI / 2.0
	for ponta in [-1.0, 1.0]:
		for lado in [-1.0, 1.0]:
			var trave := malha(corpo, caixa_mesh(Vector3(0.18, larg * 0.8, 0.18)),
				Vector3(ponta * (comp / 2.0 + 0.45), 1.3 + larg * 0.5, lado * larg * 0.12), _madeira, 90.0)
			trave.rotation.x = -lado * 0.62
	var frente := -larg / 2.0 - 0.06 if p.z > 0.0 else larg / 2.0 + 0.06
	malha(corpo, caixa_mesh(Vector3(1.6, 2.1, 0.12)), Vector3(0, -0.25, frente), cor(Color("#24160d")), 60.0, false)
	for x in [-comp * 0.32, comp * 0.32]:
		malha(corpo, caixa_mesh(Vector3(0.7, 0.5, 0.1)), Vector3(x, 0.15, frente), cor(Color("#f2c87a"), true), 60.0, false)
	var letreiro := Label3D.new()
	letreiro.text = nome
	letreiro.position = Vector3(0, 1.15, frente * 1.04)
	letreiro.rotation.y = PI if frente < 0.0 else 0.0
	letreiro.font_size = 44
	letreiro.pixel_size = 0.006
	letreiro.outline_size = 8
	letreiro.double_sided = false
	letreiro.modulate = Color("#eee1b6")
	letreiro.visibility_range_end = 40.0
	corpo.add_child(letreiro)

