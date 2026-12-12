class_name Floresta
extends MundoBase
## O coração da Floresta dos Lobos: a toca do lobisomem, ossos, troncos caídos e as placas
## das estradas. As árvores do mundo inteiro estão em vegetacao.gd.

const CAVERNA := Vector3(Relevo.TOCA.x, 0, Relevo.TOCA.y)
## Pontos da estrada do norte (os testes usam).
const TRILHA := [Vector2(0, -52), Vector2(-6, -92), Vector2(6, -132), Vector2(-4, -172), Vector2(-24, -204),
	Vector2(-44, -226), Vector2(-64, -244)]

## A toca só aparece no mapa depois que o jogador chega perto.
static var toca_descoberta := false

var _rng := RandomNumberGenerator.new()
## A Toca dos Lobos por dentro (D01): a passagem no fundo da toca leva pra ela.
var d01: D01Toca


func _ready() -> void:
	Relevo.preparar()
	_rng.seed = 21
	_montar_caverna()
	d01 = D01Toca.new()
	d01.floresta = self
	add_child(d01)
	_montar_troncos()
	_montar_placas()


## 1000 se não há estrada; senão a distância até o trecho mais perto.
func _distancia_da_trilha(p: Vector2) -> float:
	var menor := 1000.0
	for e: Dictionary in Relevo.ESTRADAS:
		var pontos: Array = e["p"]
		for i in pontos.size() - 1:
			var a := Vector2(pontos[i][0], pontos[i][2])
			var b := Vector2(pontos[i + 1][0], pontos[i + 1][2])
			menor = minf(menor, p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b)))
	return menor


## Onde não nasce lobo: construções, água, estradas e a boca da toca.
static func reservado(p: Vector2, folga := 0.0) -> bool:
	if p.distance_to(Vector2(CAVERNA.x, CAVERNA.z + 11)) < 8.0 + folga:
		return true
	return Vegetacao.ocupado(p.x, p.y, folga)


# ---------------------------------------------------------------- toca

func _montar_caverna() -> void:
	var c := Relevo.no_chao(CAVERNA.x, CAVERNA.z, 0.0)
	var pedra := Obra.pedra()
	# paredes e teto (sólidos); a boca olha pro sul, pra vila
	var blocos := []
	for s in [-1.0, 1.0]:
		blocos.append([Vector3(2.0, 5.0, 14.0), Vector3(s * 8.0, 0, 0)])
		blocos.append([Vector3(4.0, 5.0, 2.0), Vector3(s * 5.5, 0, 7.0)])
	blocos.append([Vector3(18.0, 5.0, 2.0), Vector3(0, 0, -8.0)])
	blocos.append([Vector3(18.0, 1.0, 16.0), Vector3(0, 5.0, -0.5)])
	var o := Obra.new(51)
	o.tingir(Color(0.42, 0.4, 0.42))
	for b: Array in blocos:
		var tam: Vector3 = b[0]
		var onde: Vector3 = c + b[1]
		o.bloco(tam, Transform3D(Basis(), onde + Vector3(0, tam.y / 2.0, 0)), pedra)
		Obra.solido(self, tam, Transform3D(Basis(), onde))
	o.bloco(Vector3(14, 0.06, 14), Transform3D(Basis(), c + Vector3(0, 0.03, 0)), pedra)
	o.fechar(self, 160.0)

	# morro de rochas por fora
	var rochas := []
	for v in 3:
		var vazio: Array[Transform3D] = []
		rochas.append(vazio)
	var por_rocha := func(onde: Vector3, e: float, solida: bool):
		var v := _rng.randi() % 3
		var m := Vegetacao.modelo("Rock_Medium_%d" % (v + 1), "", 3.0)
		var base := Basis(Vector3.UP, _rng.randf() * TAU) * Basis(Vector3.RIGHT, _rng.randf_range(-0.2, 0.2))
		rochas[v].append(Transform3D(base.scaled(Vector3.ONE * e), onde) * (m[1] as Transform3D))
		if solida:
			var forma := SphereShape3D.new()
			forma.radius = 1.3 * e
			solido(forma, onde + Vector3(0, 0.9 * e, 0))
	for i in 54:
		var a := _rng.randf_range(0.0, TAU)
		var p := c + Vector3(cos(a) * _rng.randf_range(9.6, 13.5), _rng.randf_range(-0.8, 2.5), sin(a) * _rng.randf_range(9.0, 12.0) - 1.0)
		if p.z > c.z + 4.0 and absf(p.x - c.x) < 6.5:
			continue                                  # deixa a boca livre
		por_rocha.call(p, _rng.randf_range(1.4, 2.6), p.y - c.y < 1.0)
	for i in 28:
		por_rocha.call(c + Vector3(_rng.randf_range(-9, 9), _rng.randf_range(4.4, 6.0), _rng.randf_range(-8, 4)), _rng.randf_range(1.3, 2.5), false)
	for x in [-3.8, -1.3, 1.3, 3.8]:
		por_rocha.call(c + Vector3(x, 4.5, 7.6), 1.1, false)
	for v in 3:
		var m := Vegetacao.modelo("Rock_Medium_%d" % (v + 1), "", 3.0)
		copias(m[0], null, rochas[v], 260.0, true, 60.0)

	var luz := OmniLight3D.new()
	luz.light_color = Color(0.6, 0.7, 1.0)
	luz.light_energy = 1.3
	luz.omni_range = 11.0
	luz.position = c + Vector3(0, 3.5, -2)
	add_child(luz)
	for i in 30:                                        # ossos na entrada
		var osso := malha(self, cilindro_mesh(0.05, 0.05, 0.55, 5), c + Vector3(_rng.randf_range(-6, 6), 0.1, _rng.randf_range(-6, 14)),
			cor(Color(0.9, 0.87, 0.76)), 35.0, false)
		osso.rotation = Vector3(PI / 2.0, _rng.randf() * TAU, 0)
	for s in [-1.0, 1.0]:                               # duas caveiras em estacas na boca
		var pe := c + Vector3(s * 5.0, 0, 10.5)
		malha(self, cilindro_mesh(0.07, 0.09, 2.2, 6), pe + Vector3(0, 1.1, 0), Obra.madeira(), 60.0)
		var cranio := SphereMesh.new()
		cranio.radius = 0.2
		cranio.height = 0.34
		malha(self, cranio, pe + Vector3(0, 2.32, 0), cor(Color(0.92, 0.89, 0.78)), 60.0)


# ---------------------------------------------------------------- troncos e placas

func _montar_troncos() -> void:
	var caidos: Array[Transform3D] = []
	var tentativas := 0
	while caidos.size() < 90 and tentativas < 700:
		tentativas += 1
		var a := _rng.randf() * TAU
		var r := sqrt(_rng.randf()) * 165.0
		var p: Vector2 = Relevo.LUGARES["floresta"]["c"] + Vector2(cos(a), sin(a)) * r
		if reservado(p) or _distancia_da_trilha(p) < 4.5 or Relevo.inclinacao(p.x, p.y) > 0.12 or Vegetacao.tem_tronco(p.x, p.y, 2.4):
			continue
		var giro := _rng.randf() * TAU
		var h := Relevo.altura(p.x, p.y)
		caidos.append(Transform3D(Basis(Vector3.UP, giro), Vector3(p.x, h, p.y)))
		solido(forma_caixa(Vector3(3.4, 0.62, 0.62)), Vector3(p.x, h + 0.31, p.y), giro, Jogador.CAMADA_VEGETACAO)
	copias(Natureza.tronco_caido(), null, caidos, 70.0)


func _montar_placas() -> void:
	for placa: Array in [
			[Vector2(-5.8, -57), "Floresta dos Lobos  ↑"], [Vector2(10.5, -135), "Montanha do Dragão  →"],
			[Vector2(40, -33.5), "Mistwatch  →"], [Vector2(42, -42), "Floresta Mal-Assombrada  ↗"],
			[Vector2(-40, -32), "←  Ironford"], [Vector2(5.5, 27), "Campos  ↓"], [Vector2(71, -18), "Pântano  →"],
			[Vector2(-218, -62), "←  Charco Venenoso"], [Vector2(-228, -8), "Montanhas dos Anões  ↑"],
			[Vector2(-224, 52), "Acampamento (perigo)  ↓"], [Vector2(128, -90), "Ermo dos Ogros  →"],
			[Vector2(82, 230), "Planalto das Tempestades  ↘"], [Vector2(-246, 224), "Picos Gelados  ↓"],
			[Vector2(24, -300), "Volte."]]:
		var p: Vector2 = placa[0]
		_placa(Relevo.no_chao(p.x, p.y, 0.0), placa[1])


func _placa(onde: Vector3, texto: String) -> void:
	var madeira := Obra.madeira()
	malha(self, caixa_mesh(Vector3(0.17, 2.0, 0.17)), onde + Vector3.UP * 1.0, madeira, 60.0)
	var base := malha(self, caixa_mesh(Vector3(maxf(2.2, texto.length() * 0.13), 0.55, 0.085)), onde + Vector3.UP * 1.75, madeira, 60.0)
	for lado in [1.0, -1.0]:
		var letreiro := Label3D.new()
		letreiro.position = Vector3(0, 0, 0.054 * lado)
		letreiro.rotation.y = 0.0 if lado > 0 else PI
		letreiro.text = texto
		letreiro.font_size = 44
		letreiro.pixel_size = 0.004
		letreiro.double_sided = false
		letreiro.outline_size = 7
		letreiro.modulate = Color("#eee1b6")
		letreiro.visibility_range_end = 40.0
		base.add_child(letreiro)
