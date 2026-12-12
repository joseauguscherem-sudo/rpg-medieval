class_name D01Toca
extends MundoBase
## D01 · Toca dos Lobos (docs/v2/mapa-e-dungeons.md). Blockout jogável:
##   fora   a boca da toca existente (Floresta) ganha uma passagem escura no fundo; entrar leva pra dentro
##   dentro túnel de entrada → antecâmara → passagem funda, fechada por um desabamento; atrás dela fica a
##          câmara profunda, RESERVADA ao chefe secreto (sem gatilho definido: nada nasce lá)
## O Lobisomem da Toca (nível 25) só nasce à noite. Se amanhecer no meio da luta, ele fica até a luta acabar.

const ID := "d01"
const ALTURA := 6.5                          # teto da antecâmara
const ALTURA_TUNEL := 3.8
const ESPESSURA := 1.8
const CHEFE_NASCE := Vector3(0, 0, -8.5)     # no meio da antecâmara
const CHEGADA := Vector3(0, 0.15, 10.2)      # onde o personagem aparece (olhando pro norte)
const SAIDA_Z := 11.7                        # o gatilho de saída
## Contorno (x, z) do túnel de entrada, da antecâmara e da passagem funda (z negativo = mais fundo).
const CONTORNO := [Vector2(-2.6, 13.0), Vector2(-2.6, 3.5), Vector2(-4.6, 2.2), Vector2(-7.6, -0.2), Vector2(-9.6, -3.4),
	Vector2(-10.4, -7.4), Vector2(-9.8, -11.4), Vector2(-7.6, -14.8), Vector2(-4.2, -16.6), Vector2(-2.0, -17.4),
	Vector2(-2.0, -25.0), Vector2(2.0, -25.0), Vector2(2.0, -17.4), Vector2(4.2, -16.6), Vector2(7.6, -14.8),
	Vector2(9.8, -11.4), Vector2(10.4, -7.4), Vector2(9.6, -3.4), Vector2(7.6, -0.2), Vector2(4.6, 2.2),
	Vector2(2.6, 3.5), Vector2(2.6, 13.0)]
const CENTRO_FUNDO := Vector2(0, -38.0)      # câmara profunda
const RAIO_FUNDO := 9.5

var origem := Masmorras.origem_do_interior(ID)
var chefe: Lobisomem
var floresta: Floresta
var reservado_chefe_secreto: Marker3D          # o ponto onde o chefe secreto nasceria (ainda sem gatilho)
var saida_area: Area3D
var entrada_area: Area3D
var _rng := RandomNumberGenerator.new()
var _rochas: Array = [[], [], []]
var _matou_nesta_noite := false
var _t := 0.0


func _ready() -> void:
	_rng.seed = 77
	var chao_mat := _material_do_chao()
	var rocha_mat := _material_da_rocha()
	var contorno_fundo := PackedVector2Array()
	for i in 16:
		var a := TAU * i / 16.0
		var r := RAIO_FUNDO + (1.1 if i % 2 == 0 else -0.9)
		contorno_fundo.append(CENTRO_FUNDO + Vector2(cos(a), sin(a)) * r)
	var principal := PackedVector2Array(CONTORNO)
	for c: PackedVector2Array in [principal, contorno_fundo]:
		_chao(c, chao_mat)
		_paredes(c, rocha_mat)
	# tetos: baixo nos túneis, alto na antecâmara e na câmara funda
	_teto(Vector2(0, 8.5), Vector2(7.2, 10.6), ALTURA_TUNEL, rocha_mat)
	_teto(Vector2(0, -8.0), Vector2(24.0, 21.0), ALTURA, rocha_mat)
	_teto(Vector2(0, -21.0), Vector2(5.4, 9.0), ALTURA_TUNEL, rocha_mat)
	_teto(CENTRO_FUNDO, Vector2(25.0, 25.0), ALTURA + 1.0, rocha_mat)
	_espalhar_rochas()
	_montar_antecamara()
	_montar_desabamento()
	_montar_camara_funda()
	_montar_luzes()
	_montar_saida()
	_montar_entrada_no_mundo()
	set_process(true)


## O personagem entra na toca (de fora pra dentro).
func entrar(j: Jogador, com_tela := true) -> void:
	if com_tela:
		Transicao.ir(j, origem + CHEGADA, 0.0, func() -> void: _checar_noite())
	else:
		Transicao.ir_ja(j, origem + CHEGADA, 0.0)
		_checar_noite()


## E volta pra boca da toca, no mundo.
func sair(j: Jogador, com_tela := true) -> void:
	var fora := Floresta.CAVERNA + Vector3(0, 0.15, -4.2)
	if com_tela:
		Transicao.ir(j, fora, PI)
	else:
		Transicao.ir_ja(j, fora, PI)


# ---------------------------------------------------------------- noite e chefe

func _process(delta: float) -> void:
	_t += delta
	if _t >= 1.0:
		_t = 0.0
		_checar_noite()


func _jogador() -> Jogador:
	var lista := get_tree().get_nodes_in_group("jogador") if is_inside_tree() else []
	return lista[0] if not lista.is_empty() else null


func eh_noite() -> bool:
	return Ciclo.fase() == "noite"


## Chefe em luta de verdade (não está dormindo, passeando nem voltando pra casa).
static func em_luta(b: Lobo) -> bool:
	return is_instance_valid(b) and b.estado not in [Lobo.Estado.DORMINDO, Lobo.Estado.VAGANDO, Lobo.Estado.VOLTANDO, Lobo.Estado.MORTO]


func _checar_noite() -> void:
	if eh_noite():
		if not is_instance_valid(chefe) and not _matou_nesta_noite:
			_chamar_chefe()
	else:
		_matou_nesta_noite = false
		if is_instance_valid(chefe) and not em_luta(chefe):
			_dispensar_chefe()
	if is_instance_valid(chefe) and chefe.estado == Lobo.Estado.MORTO:
		_matou_nesta_noite = true
		if chefe.get("_t_morto") != null and float(chefe._t_morto) > Lobo.TEMPO_CARCACA:
			_dispensar_chefe()


func _chamar_chefe() -> void:
	var j := _jogador()
	if j == null:
		return
	chefe = Lobisomem.new()
	chefe.jogador = j
	chefe.position = origem + CHEFE_NASCE
	chefe.percepcao = 14.0
	chefe.renasce_em = 1.0e9                 # quem faz ele voltar é a noite seguinte, não o relógio dele
	add_child(chefe)


func _dispensar_chefe() -> void:
	if is_instance_valid(chefe):
		chefe.queue_free()
	chefe = null


# ---------------------------------------------------------------- materiais

func _material_do_chao() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	var ruido := FastNoiseLite.new()
	ruido.frequency = 0.05
	ruido.fractal_octaves = 4
	var tex := NoiseTexture2D.new()
	tex.noise = ruido
	tex.seamless = true
	tex.width = 512
	tex.height = 512
	var rampa := Gradient.new()
	rampa.colors = PackedColorArray([Color(0.09, 0.075, 0.07), Color(0.27, 0.23, 0.2)])
	tex.color_ramp = rampa
	m.albedo_texture = tex
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE * 0.18
	m.roughness = 1.0
	return m


func _material_da_rocha() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.2, 0.19, 0.2)
	m.roughness = 1.0
	return m


# ---------------------------------------------------------------- forma da toca

func _chao(contorno: PackedVector2Array, mat: Material) -> void:
	var idx := Geometry2D.triangulate_polygon(contorno)
	var pontos := PackedVector3Array()
	for i in range(0, idx.size(), 3):
		var tri := [contorno[idx[i]], contorno[idx[i + 1]], contorno[idx[i + 2]]]
		var a := Vector3(tri[0].x, 0, tri[0].y)
		var b := Vector3(tri[1].x, 0, tri[1].y)
		var c := Vector3(tri[2].x, 0, tri[2].y)
		if (b - a).cross(c - a).y > 0.0:           # a Godot desenha a frente no sentido horário (visto de cima)
			var troca := b
			b = c
			c = troca
		pontos.append_array([origem + a, origem + b, origem + c])
	var normais := PackedVector3Array()
	normais.resize(pontos.size())
	normais.fill(Vector3.UP)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = pontos
	arrays[Mesh.ARRAY_NORMAL] = normais
	var malha_chao := ArrayMesh.new()
	malha_chao.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var no := MeshInstance3D.new()
	no.mesh = malha_chao
	no.material_override = mat
	add_child(no)
	var corpo := StaticBody3D.new()
	corpo.collision_layer = 1
	corpo.collision_mask = 0
	var col := CollisionShape3D.new()
	var forma := ConcavePolygonShape3D.new()
	forma.set_faces(pontos)
	forma.backface_collision = true
	col.shape = forma
	corpo.add_child(col)
	add_child(corpo)


func _paredes(contorno: PackedVector2Array, mat: Material) -> void:
	for i in contorno.size():
		var a := contorno[i]
		var b := contorno[(i + 1) % contorno.size()]
		var d := b - a
		var comp := d.length()
		if comp < 0.05:
			continue
		var dir := d / comp
		var fora := Vector2(dir.y, -dir.x)
		var meio := (a + b) / 2.0
		if Geometry2D.is_point_in_polygon(meio + fora * 0.5, contorno):
			fora = -fora
		var centro := meio + fora * ESPESSURA / 2.0
		var giro := atan2(-dir.y, dir.x)
		var altura := ALTURA + 1.5
		var pos := origem + Vector3(centro.x, altura / 2.0, centro.y)
		var corpo := solido(forma_caixa(Vector3(comp + 0.4, altura, ESPESSURA)), pos, giro)
		malha(corpo, caixa_mesh(Vector3(comp + 0.4, altura, ESPESSURA)), Vector3.ZERO, mat)
		# rochas por cima da parede, viradas pra dentro, pra quebrar a linha reta
		# (o raio da rocha é ~1,3 × a escala; o centro fica pra fora da parede, só uma ponta aparece pra dentro)
		var n := maxi(1, int(comp / 2.2))
		for k in n:
			for altura_da_pedra: float in [_rng.randf_range(0.2, 1.4), _rng.randf_range(2.4, 5.2)]:
				var escala := _rng.randf_range(0.9, 1.5)
				var p := a + d * ((k + _rng.randf_range(0.2, 0.8)) / n) + fora * (1.3 * escala - _rng.randf_range(0.1, 0.45))
				_pedra_de_parede(origem + Vector3(p.x, altura_da_pedra, p.y), escala)


func _pedra_de_parede(onde: Vector3, escala: float) -> void:
	var v := _rng.randi() % 3
	var m := Vegetacao.modelo("Rock_Medium_%d" % (v + 1), "", 3.0)
	var base := Basis(Vector3.UP, _rng.randf() * TAU) * Basis(Vector3.RIGHT, _rng.randf_range(-0.2, 0.2))
	_rochas[v].append(Transform3D(base.scaled(Vector3.ONE * escala), onde) * (m[1] as Transform3D))


func _espalhar_rochas() -> void:
	for v in 3:
		var m := Vegetacao.modelo("Rock_Medium_%d" % (v + 1), "", 3.0)
		var lista: Array[Transform3D] = []
		lista.assign(_rochas[v])
		copias(m[0], null, lista, 90.0, true, 40.0)
	_rochas = [[], [], []]


func _teto(centro: Vector2, tam: Vector2, y: float, mat: Material) -> void:
	var pos := origem + Vector3(centro.x, y + 0.5, centro.y)
	var corpo := solido(forma_caixa(Vector3(tam.x, 1.0, tam.y)), pos)
	malha(corpo, caixa_mesh(Vector3(tam.x, 1.0, tam.y)), Vector3.ZERO, mat)
	# estalactites
	var principal := PackedVector2Array(CONTORNO)
	for i in int(tam.x * tam.y / 16.0):
		var p := centro + Vector2(_rng.randf_range(-tam.x / 2.0, tam.x / 2.0), _rng.randf_range(-tam.y / 2.0, tam.y / 2.0))
		var dentro := Geometry2D.is_point_in_polygon(p, principal) or p.distance_to(CENTRO_FUNDO) < RAIO_FUNDO - 1.0
		if not dentro:
			continue
		var h := _rng.randf_range(0.5, 1.7)
		malha(self, cilindro_mesh(_rng.randf_range(0.14, 0.34), 0.0, h, 6), origem + Vector3(p.x, y - h / 2.0, p.y), mat, 60.0, false)


# ---------------------------------------------------------------- dentro: pistas de dia, perigo à noite

func _montar_antecamara() -> void:
	var osso := cor(Color(0.9, 0.87, 0.76))
	for i in 44:                                          # ossos pelo chão
		var o := malha(self, cilindro_mesh(0.045, 0.045, _rng.randf_range(0.3, 0.7), 5),
			origem + Vector3(_rng.randf_range(-8.0, 8.0), 0.08, _rng.randf_range(-14.0, 1.5)), osso, 40.0, false)
		o.rotation = Vector3(PI / 2.0, _rng.randf() * TAU, 0)
	for i in 7:                                           # caveiras
		var c := SphereMesh.new()
		c.radius = 0.17
		c.height = 0.28
		malha(self, c, origem + Vector3(_rng.randf_range(-7.0, 7.0), 0.13, _rng.randf_range(-13.0, -2.0)), osso, 40.0, false)
	# o ninho: feno amassado no fundo
	var feno := cor(Color(0.45, 0.35, 0.16))
	for i in 9:
		var m := SphereMesh.new()
		m.radius = _rng.randf_range(0.7, 1.3)
		m.height = 0.55
		malha(self, m, origem + Vector3(_rng.randf_range(-3.2, 3.2), 0.12, _rng.randf_range(-15.0, -11.0)), feno, 40.0, false)
	# restos de fogueira
	var carvao := cor(Color(0.05, 0.045, 0.04))
	malha(self, cilindro_mesh(0.9, 0.9, 0.05, 12), origem + Vector3(5.0, 0.04, -4.0), carvao)
	for i in 8:
		var a := TAU * i / 8.0
		var pedra := SphereMesh.new()
		pedra.radius = 0.24
		pedra.height = 0.36
		malha(self, pedra, origem + Vector3(5.0 + cos(a) * 1.05, 0.16, -4.0 + sin(a) * 1.05), cor(Color(0.34, 0.33, 0.34)))
	# marcas de garra nas paredes (três riscos inclinados) e pegadas do túnel até o ninho
	var risco := cor(Color(0.72, 0.68, 0.6))
	for lado in [-1.0, 1.0]:
		for z in [-5.0, -9.5, -13.0]:
			for k in 3:
				var g := malha(self, caixa_mesh(Vector3(0.05, 1.3, 0.03)),
					origem + Vector3(lado * (9.6 if z > -12.0 else 7.6), 1.7 + k * 0.05, z + k * 0.2), risco, 40.0, false)
				g.rotation = Vector3(0, PI / 2.0, 0.45)
	var pegada := cor(Color(0.06, 0.05, 0.05))
	for i in 12:
		var lado := 1.0 if i % 2 == 0 else -1.0
		var p := malha(self, cilindro_mesh(0.11, 0.11, 0.012, 8), origem + Vector3(lado * 0.45 + sin(i * 0.8) * 0.4, 0.015, 9.0 - i * 1.5), pegada, 40.0, false)
		p.scale = Vector3(1.0, 1.0, 1.35)


func _montar_desabamento() -> void:
	# a passagem funda está soterrada: o chefe secreto é para depois
	solido(forma_caixa(Vector3(4.4, ALTURA_TUNEL + 0.5, 4.5)), origem + Vector3(0, ALTURA_TUNEL / 2.0, -22.8))
	for i in 12:
		_pedra_de_parede(origem + Vector3(_rng.randf_range(-1.6, 1.6), _rng.randf_range(0.2, 3.0), _rng.randf_range(-24.4, -20.4)), _rng.randf_range(1.5, 2.6))
	_espalhar_rochas()
	malha(self, caixa_mesh(Vector3(1.0, 1.0, 1.0)), origem + Vector3(0, -50, 0), cor(Color.BLACK), 1.0, false)   # (peça escondida: só pra manter a ordem de criação)


func _montar_camara_funda() -> void:
	var c := origem + Vector3(CENTRO_FUNDO.x, 0, CENTRO_FUNDO.y)
	var pedra := cor(Color(0.26, 0.25, 0.28))
	var plataforma := malha(self, cilindro_mesh(3.4, 3.8, 0.3, 14), c + Vector3(0, 0.15, 0), pedra)
	plataforma.name = "Plataforma"
	var corpo := solido(forma_cilindro(3.8, 0.3), c + Vector3(0, 0.15, 0))
	corpo.name = "PlataformaSolida"
	var brilho := cor(Color(0.62, 0.3, 0.95), true)
	for i in 8:                                           # pedras em pé e fendas brilhando, em volta
		var a := TAU * (i + 0.5) / 8.0
		var em_pe := malha(self, caixa_mesh(Vector3(0.9, 3.2, 0.9)), c + Vector3(cos(a) * 6.4, 1.6, sin(a) * 6.4), pedra)
		em_pe.rotation.y = -a
		solido(forma_caixa(Vector3(0.9, 3.2, 0.9)), c + Vector3(cos(a) * 6.4, 1.6, sin(a) * 6.4), -a)
		var fenda := malha(self, caixa_mesh(Vector3(0.12, 0.02, 3.4)), c + Vector3(cos(a) * 4.7, 0.02, sin(a) * 4.7), brilho, 40.0, false)
		fenda.rotation.y = -a + PI / 2.0
	var luz := OmniLight3D.new()
	luz.light_color = Color(0.7, 0.36, 1.0)
	luz.light_energy = 1.4
	luz.omni_range = 14.0
	luz.position = c + Vector3(0, 2.2, 0)
	add_child(luz)
	reservado_chefe_secreto = Marker3D.new()
	reservado_chefe_secreto.name = "ChefeSecreto_reservado"
	reservado_chefe_secreto.position = c + Vector3(0, 0.3, 0)
	reservado_chefe_secreto.set_meta("gatilho", "indefinido")      # sem gatilho aprovado: nada nasce aqui
	add_child(reservado_chefe_secreto)


func _montar_luzes() -> void:
	# tochas no túnel e uma brasa na antecâmara; o resto é escuro de propósito
	for p in [Vector3(-2.35, 2.2, 7.0), Vector3(2.35, 2.2, 7.0), Vector3(-9.2, 2.4, -5.0), Vector3(9.2, 2.4, -5.0), Vector3(-1.7, 2.2, -16.5), Vector3(1.7, 2.2, -16.5)]:
		_tocha(origem + p)
	var brasa := OmniLight3D.new()
	brasa.light_color = Color(1.0, 0.45, 0.2)
	brasa.light_energy = 1.0
	brasa.omni_range = 8.0
	brasa.position = origem + Vector3(5.0, 0.6, -4.0)
	add_child(brasa)
	var meio := OmniLight3D.new()                         # um fio de luz azulada, como se entrasse luar por uma fresta
	meio.light_color = Color(0.5, 0.65, 1.0)
	meio.light_energy = 0.8
	meio.omni_range = 16.0
	meio.position = origem + Vector3(0, 5.0, -8.0)
	add_child(meio)


func _tocha(onde: Vector3) -> void:
	var madeira := cor(Color(0.28, 0.17, 0.09))
	malha(self, cilindro_mesh(0.05, 0.06, 0.7, 6), onde, madeira, 40.0, false)
	var chama := SphereMesh.new()
	chama.radius = 0.075
	chama.height = 0.24
	malha(self, chama, onde + Vector3(0, 0.42, 0), cor(Color(1.0, 0.42, 0.1), true), 40.0, false)
	var luz := OmniLight3D.new()
	luz.light_color = Color(1.0, 0.58, 0.26)
	luz.light_energy = 1.7
	luz.omni_range = 9.0
	luz.position = onde + Vector3(0, 0.6, 0)
	add_child(luz)


func _montar_saida() -> void:
	# o fundo do túnel de entrada é a luz de fora; o gatilho fica logo antes
	var luz_de_fora := malha(self, QuadMesh.new(), origem + Vector3(0, 1.7, 12.9), cor(Color(0.55, 0.68, 0.95), true))
	(luz_de_fora.mesh as QuadMesh).size = Vector2(3.8, 3.4)
	luz_de_fora.rotation.y = PI
	saida_area = _gatilho(origem + Vector3(0, 1.4, SAIDA_Z), Vector3(4.0, 3.0, 1.3))
	saida_area.name = "Saida"
	saida_area.body_entered.connect(func(c: Node3D) -> void:
		if c is Jogador:
			sair(c))


# ---------------------------------------------------------------- fora: a passagem no fundo da boca da toca

func _montar_entrada_no_mundo() -> void:
	var c := Relevo.no_chao(Floresta.CAVERNA.x, Floresta.CAVERNA.z, 0.0)
	var escuro := cor(Color(0.01, 0.01, 0.015))
	# a passagem: um vão escuro com moldura de pedra, na parede do fundo da toca (o lado de dentro é z = -7)
	malha(self, caixa_mesh(Vector3(3.2, 3.6, 0.2)), c + Vector3(0, 1.8, -6.85), escuro)
	var moldura := Obra.pedra()
	for s in [-1.0, 1.0]:
		malha(self, caixa_mesh(Vector3(0.6, 3.9, 0.7)), c + Vector3(s * 1.9, 1.95, -6.7), moldura)
	malha(self, caixa_mesh(Vector3(4.4, 0.6, 0.7)), c + Vector3(0, 3.9, -6.7), moldura)
	var luz := OmniLight3D.new()                           # um brilho fraco no vão, pra chamar o jogador
	luz.light_color = Color(1.0, 0.5, 0.25)
	luz.light_energy = 0.9
	luz.omni_range = 6.0
	luz.position = c + Vector3(0, 2.0, -5.6)
	add_child(luz)
	entrada_area = _gatilho(c + Vector3(0, 1.5, -6.2), Vector3(3.0, 3.0, 1.0))
	entrada_area.name = "Entrada"
	entrada_area.body_entered.connect(func(corpo: Node3D) -> void:
		if corpo is Jogador:
			entrar(corpo))


func _gatilho(pos: Vector3, tam: Vector3) -> Area3D:
	var area := Area3D.new()
	area.collision_layer = 0
	area.collision_mask = 8                                # o jogador
	area.monitoring = true
	var col := CollisionShape3D.new()
	var forma := BoxShape3D.new()
	forma.size = tam
	col.shape = forma
	area.add_child(col)
	area.position = pos
	add_child(area)
	return area
