class_name Relevo
## A planta do mundo e o relevo: fonte única de onde fica cada lugar, da altura do chão em
## qualquer ponto, das estradas e dos biomas. A vila é o centro; quanto mais longe, mais difícil.
## Ver docs/mapa/mapa-novo.md. Direção: norte é -z, leste é +x.

const CENTRO := Vector2(0, -15)
const RAIO := 622.0                 # até onde se anda (depois disso são as montanhas da borda)
const LADO := 720.0                 # metade do quadrado que o terreno cobre
const PASSO := 3.0                  # metros entre as amostras de altura
const AGUA_DO_LAGO := -0.75
const AGUA_DO_PANTANO := -0.28
const AGUA_DO_VENENO := -0.45
const CHAO_DA_CRATERA := 28.0

## id → nome no mapa, centro, raio da área, nível dos inimigos (zero = lugar seguro).
const LUGARES := {
	"oakhaven": {"nome": "Oakhaven", "c": Vector2(0, -15), "r": 62.0, "nivel": Vector2i.ZERO},
	"campos": {"nome": "Campos de Oakhaven", "c": Vector2(10, 150), "r": 115.0, "nivel": Vector2i(1, 4)},
	"floresta": {"nome": "Floresta dos Lobos", "c": Vector2(-35, -205), "r": 175.0, "nivel": Vector2i(1, 11)},
	"lago": {"nome": "Lago das Brumas", "c": Vector2(208, 48), "r": 88.0, "nivel": Vector2i.ZERO},
	"pantano": {"nome": "Pântano", "c": Vector2(138, -8), "r": 52.0, "nivel": Vector2i(7, 13)},
	"mistwatch": {"nome": "Mistwatch", "c": Vector2(238, 112), "r": 50.0, "nivel": Vector2i.ZERO},
	"ironford": {"nome": "Ironford", "c": Vector2(-228, 17), "r": 58.0, "nivel": Vector2i.ZERO},
	"bandidos": {"nome": "Acampamento dos Corvos", "c": Vector2(-238, 172), "r": 55.0, "nivel": Vector2i(12, 16)},
	"anoes": {"nome": "Montanhas dos Anões", "c": Vector2(-268, -256), "r": 150.0, "nivel": Vector2i.ZERO},
	"sombrio": {"nome": "Floresta Mal-Assombrada", "c": Vector2(270, -208), "r": 125.0, "nivel": Vector2i(18, 23)},
	"ogros": {"nome": "Ermo dos Ogros", "c": Vector2(445, -92), "r": 125.0, "nivel": Vector2i(24, 30)},
	"fogo": {"nome": "Montanha do Dragão de Fogo", "c": Vector2(44, -515), "r": 175.0, "nivel": Vector2i(32, 45)},
	"gelo": {"nome": "Picos Gelados", "c": Vector2(-200, 412), "r": 140.0, "nivel": Vector2i(32, 34)},
	"tempestade": {"nome": "Planalto das Tempestades", "c": Vector2(265, 408), "r": 125.0, "nivel": Vector2i(34, 36)},
	"veneno": {"nome": "Charco Venenoso", "c": Vector2(-485, -142), "r": 108.0, "nivel": Vector2i(36, 38)},
}

## Onde os anões moram: um terraço cavado na encosta da montanha, virado pra vila.
const TERRACO := Vector2(-214, -208)
const ALTURA_DO_TERRACO := 17.0
const TOCA := Vector2(-76, -262)                          # a caverna do lobisomem
const MOINHO := Vector2(-42, 128)
const TERRENOS := [Vector2(92, 168), Vector2(-112, 112), Vector2(116, -96)]   # lotes pra comprar depois

## Chão plano: [centro, raio plano, raio onde volta ao relevo, altura].
const PLANOS := [
	[Vector2(0, -15), 66.0, 112.0, 0.0],                     # vila
	[Vector2(-228, 17), 56.0, 92.0, 0.0],                    # Ironford
	[Vector2(-238, 172), 27.0, 48.0, 0.0],                   # bandidos
	[Vector2(-214, -208), 40.0, 56.0, 17.0],                 # terraço dos anões
	[Vector2(445, -92), 30.0, 56.0, 5.0],                    # acampamento dos ogros
	[Vector2(-200, 412), 36.0, 72.0, 15.0],                  # vale do dragão de gelo
	[Vector2(-76, -262), 15.0, 34.0, 0.0],                   # toca
	[Vector2(-485, -142), 30.0, 52.0, -0.15],                # ilha do dragão de veneno
	[Vector2(270, -208), 28.0, 55.0, 3.0],                   # ruínas élficas
	[Vector2(-42, 128), 16.0, 38.0, 0.0],                    # moinho
	[Vector2(92, 168), 19.0, 36.0, 0.0],
	[Vector2(-112, 112), 19.0, 36.0, 0.0],
	[Vector2(116, -96), 19.0, 36.0, 0.0],
]

## Estradas: pontos [x, altura, z]; "w" meia largura da terra batida, "b" onde o relevo volta.
const ESTRADAS := [
	# norte: do portão pela floresta até perto da toca
	{"w": 2.4, "b": 11.0, "p": [[0, 0, -52], [-6, 0, -92], [6, 0, -132], [-4, 0, -172], [-24, 0, -204], [-44, 0, -226], [-64, 0, -244]]},
	# norte longe: da floresta à garganta do vulcão
	{"w": 2.6, "b": 20.0, "p": [[6, 0, -132], [30, 1, -192], [34, 3, -262], [18, 6, -334], [28, 12, -392], [40, 21, -438], [44, 28, -470]]},
	# oeste: vila → portão leste de Ironford
	{"w": 3.0, "b": 12.0, "p": [[-33, 0, -37], [-70, 0, -36], [-108, 0, -14], [-150, 0, 8], [-176, 0, 17], [-193, 0, 17]]},
	# Ironford → bandidos → picos gelados
	{"w": 2.4, "b": 13.0, "p": [[-228, 0, 47], [-262, 0, 92], [-250, 0, 140], [-238, 0, 172], [-258, 2, 232], [-226, 7, 300], [-212, 13, 356], [-200, 15, 396]]},
	# Ironford → terraço dos anões
	{"w": 2.6, "b": 12.0, "p": [[-228, 0, -13], [-224, 0, -62], [-246, 3, -104], [-232, 8, -142], [-210, 12, -166], [-206, 17, -190], [-214, 17, -208]]},
	# oeste longe: → charco venenoso
	{"w": 2.2, "b": 11.0, "p": [[-224, 0, -62], [-292, 0, -88], [-372, 1, -122], [-430, 0, -142], [-474, 0, -142]]},
	# leste: vila → cais de Mistwatch
	{"w": 2.8, "b": 11.0, "p": [[33, 0, -37], [66, 0, -22], [92, 0, 24], [112, 0, 70], [136, 0, 104], [152, 0, 112]]},
	# ramal do pântano
	{"w": 1.7, "b": 8.0, "p": [[66, 0, -22], [100, 0, -14], [126, 0, -6]]},
	# nordeste: vila → floresta mal-assombrada → ermo dos ogros
	{"w": 2.6, "b": 12.0, "p": [[33, 0, -37], [74, 0, -62], [124, 0, -96], [176, 1, -138], [230, 3, -182], [270, 3, -208], [328, 4, -176], [388, 5, -132], [445, 5, -92]]},
	# sul: vila → campos → planalto das tempestades
	{"w": 2.8, "b": 13.0, "p": [[0, 0, 22], [2, 0, 74], [-6, 0, 120], [20, 0, 172], [78, 0, 228], [142, 4, 290], [196, 13, 338], [238, 24, 378], [262, 30, 404]]},
]

static var _alturas := PackedFloat32Array()
static var _caminhos := PackedFloat32Array()      # quanto de estrada há em cada ponto (0..1)
static var _n := 0
static var _morro: FastNoiseLite
static var _fino: FastNoiseLite
static var _cume: FastNoiseLite
static var _torto: FastNoiseLite
static var _trechos := {}                          # célula de 48 m → trechos de estrada perto


static func _ruidos() -> void:
	if _morro:
		return
	_morro = FastNoiseLite.new()
	_morro.seed = 41
	_morro.frequency = 0.0072
	_morro.fractal_octaves = 3
	_fino = FastNoiseLite.new()
	_fino.seed = 7
	_fino.frequency = 0.05
	_cume = FastNoiseLite.new()
	_cume.seed = 93
	_cume.frequency = 0.016
	_cume.fractal_type = FastNoiseLite.FRACTAL_RIDGED
	_cume.fractal_octaves = 3
	_torto = FastNoiseLite.new()
	_torto.seed = 12
	_torto.frequency = 0.011
	for e: Dictionary in ESTRADAS:
		var p: Array = e["p"]
		for i in p.size() - 1:
			var a := Vector3(p[i][0], p[i][1], p[i][2])
			var b := Vector3(p[i + 1][0], p[i + 1][1], p[i + 1][2])
			var folga: float = e["b"] + 2.0
			var de := Vector2i(floori((minf(a.x, b.x) - folga) / 48.0), floori((minf(a.z, b.z) - folga) / 48.0))
			var ate := Vector2i(floori((maxf(a.x, b.x) + folga) / 48.0), floori((maxf(a.z, b.z) + folga) / 48.0))
			for cx in range(de.x, ate.x + 1):
				for cz in range(de.y, ate.y + 1):
					var chave := Vector2i(cx, cz)
					if not _trechos.has(chave):
						_trechos[chave] = []
					_trechos[chave].append([a, b, e["w"], e["b"]])


## Calcula a grade inteira (uma vez por execução).
static func preparar() -> void:
	if _n > 0:
		return
	_ruidos()
	var n := int(LADO * 2.0 / PASSO) + 1
	if _ler_guardado(n):
		_n = n
		return
	_alturas.resize(n * n)
	_caminhos.resize(n * n)
	for j in n:
		var z := CENTRO.y - LADO + j * PASSO
		for i in n:
			var x := CENTRO.x - LADO + i * PASSO
			var r := _calcular(x, z)
			_alturas[j * n + i] = r.x
			_caminhos[j * n + i] = r.y
	_n = n
	var f := FileAccess.open(GUARDADO, FileAccess.WRITE)
	if f:
		f.store_var([_chave(), _alturas, _caminhos])


## O cálculo leva uns segundos: fica guardado e só é refeito quando este arquivo muda.
const GUARDADO := "user://relevo.cache"


static func _chave() -> String:
	return FileAccess.get_md5("res://scripts/mundo/relevo.gd")


static func _ler_guardado(n: int) -> bool:
	var f := FileAccess.open(GUARDADO, FileAccess.READ)
	if f == null or _chave().is_empty():
		return false
	var dados: Variant = f.get_var()
	if not dados is Array or dados.size() != 3 or dados[0] != _chave() or (dados[1] as PackedFloat32Array).size() != n * n:
		return false
	_alturas = dados[1]
	_caminhos = dados[2]
	return true


## 0 no centro, 1 na margem do lago.
static func no_lago(p: Vector2) -> float:
	var d: Vector2 = p - LUGARES["lago"]["c"]
	var a := atan2(d.y, d.x)
	return d.length() / (LUGARES["lago"]["r"] * (1.0 + 0.13 * sin(a * 3.0 + 0.6) + 0.07 * sin(a * 5.0 + 2.0)))


## Distância torta: dá margens irregulares às áreas, sem círculo perfeito.
static func _longe(p: Vector2, c: Vector2) -> float:
	var d := p.distance_to(c)
	return d * (1.0 + 0.2 * _torto.get_noise_2d(p.x * 1.7 + c.x, p.y * 1.7 + c.y))


## Altura (x) e quanto de estrada (y) num ponto, calculados do zero.
static func _calcular(x: float, z: float) -> Vector2:
	var p := Vector2(x, z)
	var d := p.distance_to(CENTRO)
	var n1 := _morro.get_noise_2d(x, z)
	var n2 := _fino.get_noise_2d(x, z)

	# morros: quase nada perto da vila, cada vez maiores pra fora
	var amp := lerpf(2.0, 15.0, smoothstep(80.0, 340.0, d))
	var h := pow(clampf(n1 * 0.95 + 0.42, 0.0, 1.2), 2.0) * amp + n2 * 0.45 * smoothstep(66.0, 130.0, d)

	# montanha dos anões
	var l := _longe(p, LUGARES["anoes"]["c"])
	if l < 175.0:
		var cone := 1.0 - l / 175.0
		h = maxf(h, pow(cone, 1.35) * 78.0 + _cume.get_noise_2d(x, z) * 24.0 * cone + _cume.get_noise_2d(x * 3.1, z * 3.1) * 7.0 * cone)
	# vulcão: encosta, borda alta e cratera com chão plano
	var fogo: Vector2 = LUGARES["fogo"]["c"]
	var lf := p.distance_to(fogo) * (1.0 + 0.09 * _torto.get_noise_2d(x * 3.0, z * 3.0))
	if lf < 58.0:
		h = CHAO_DA_CRATERA + n2 * 0.35
	elif lf < 76.0:
		h = lerpf(CHAO_DA_CRATERA, 78.0, smoothstep(58.0, 76.0, lf)) + _cume.get_noise_2d(x * 2.0, z * 2.0) * 5.0 * smoothstep(60.0, 76.0, lf)
	elif lf < 200.0:
		var cone := 1.0 - (lf - 76.0) / 124.0
		h = maxf(h, pow(cone, 1.7) * 78.0 + _cume.get_noise_2d(x * 1.5, z * 1.5) * 18.0 * cone)
	# picos gelados
	var gelo: Vector2 = LUGARES["gelo"]["c"]
	l = _longe(p, gelo)
	if l < 170.0:
		var f := smoothstep(170.0, 80.0, l)
		var pico := clampf(_cume.get_noise_2d(x * 0.85, z * 0.85) * 0.5 + 0.55, 0.0, 1.0)
		h = lerpf(h, 6.0 + pico * pico * 62.0, f)
	# planalto das tempestades: paredes de pedra e topo plano
	var ceu: Vector2 = LUGARES["tempestade"]["c"]
	l = _longe(p, ceu)
	if l < 100.0:
		h = maxf(h, (30.0 + n2 * 0.7) * smoothstep(92.0, 74.0, l))
	# ermo dos ogros: terraços de rocha
	l = _longe(p, LUGARES["ogros"]["c"])
	if l < 150.0:
		var k := clampf(n1 * 1.2 + 0.55, 0.0, 1.0) * 4.0
		var degrau := floorf(k) + smoothstep(0.72, 1.0, k - floorf(k))
		h = lerpf(h, 2.0 + degrau * 6.5, smoothstep(150.0, 100.0, l))
	# floresta mal-assombrada: barrancos
	l = _longe(p, LUGARES["sombrio"]["c"])
	if l < 140.0:
		h += (_cume.get_noise_2d(x * 1.6, z * 1.6) * 0.5 + 0.5) * 6.0 * smoothstep(140.0, 80.0, l)
	# charco e pântano: baixos e encharcados
	l = _longe(p, LUGARES["veneno"]["c"])
	if l < 140.0:
		h = lerpf(h, -0.55 + n2 * 1.1, smoothstep(140.0, 80.0, l))
	l = _longe(p, LUGARES["pantano"]["c"])
	if l < 80.0:
		h = lerpf(h, -0.28 + n2 * 0.65, smoothstep(80.0, 42.0, l))
	# montanhas da borda: fecham o mundo em círculo
	if d > 552.0:
		var k := smoothstep(556.0, 668.0, d)
		var serra := k * k * 84.0 + k * (_cume.get_noise_2d(x * 0.8, z * 0.8) * 0.5 + 0.5) * 62.0 + k * _cume.get_noise_2d(x * 2.6, z * 2.6) * 10.0
		# o vulcão e os dragões continuam alcançáveis
		h += serra * smoothstep(40.0, 110.0, p.distance_to(fogo)) * smoothstep(30.0, 80.0, p.distance_to(gelo)) \
			* smoothstep(30.0, 80.0, p.distance_to(ceu))

	# lago
	var lago := no_lago(p)
	if lago < 1.3:
		h = lerpf(h, -2.1, smoothstep(1.28, 0.74, lago))

	# lugares planos
	for plano: Array in PLANOS:
		var dist := p.distance_to(plano[0])
		if dist < plano[2]:
			h = lerpf(h, plano[3], smoothstep(plano[2], plano[1], dist))

	# estradas: cortam os morros e sobem as encostas
	var caminho := 0.0
	var chave := Vector2i(floori(x / 48.0), floori(z / 48.0))
	if _trechos.has(chave):
		var peso := 0.0
		var alvo := 0.0
		for t: Array in _trechos[chave]:
			var a: Vector3 = t[0]
			var b: Vector3 = t[1]
			var ab := Vector2(b.x - a.x, b.z - a.z)
			var f := clampf((p - Vector2(a.x, a.z)).dot(ab) / ab.length_squared(), 0.0, 1.0)
			var dist := p.distance_to(Vector2(a.x, a.z) + ab * f)
			if dist >= t[3]:
				continue
			var forca := smoothstep(t[3], t[2], dist)
			if forca > peso:
				peso = forca
				alvo = lerpf(a.y, b.y, f)
			caminho = maxf(caminho, smoothstep(t[2] + 0.9, t[2] - 0.7, dist + n2 * 0.5))
		if peso > 0.0 and lago > 1.02:
			h = lerpf(h, alvo, peso)
	return Vector2(h, caminho)


static func pontos_por_lado() -> int:
	preparar()
	return _n


static func grade() -> PackedFloat32Array:
	preparar()
	return _alturas


static func estradas_da_grade() -> PackedFloat32Array:
	preparar()
	return _caminhos


static func _amostra(i: int, j: int) -> float:
	return _alturas[clampi(j, 0, _n - 1) * _n + clampi(i, 0, _n - 1)]


## Altura do chão. Usa os mesmos triângulos da malha e da colisão.
static func altura(x: float, z: float) -> float:
	preparar()
	var fx := (x - (CENTRO.x - LADO)) / PASSO
	var fz := (z - (CENTRO.y - LADO)) / PASSO
	if fx < 0.0 or fz < 0.0 or fx >= _n - 1 or fz >= _n - 1:
		return 0.0                          # fora do terreno (arenas de teste)
	var i := int(fx)
	var j := int(fz)
	var u := fx - i
	var v := fz - j
	if u + v <= 1.0:
		var h00 := _amostra(i, j)
		return h00 + (_amostra(i + 1, j) - h00) * u + (_amostra(i, j + 1) - h00) * v
	var h11 := _amostra(i + 1, j + 1)
	return h11 + (_amostra(i, j + 1) - h11) * (1.0 - u) + (_amostra(i + 1, j) - h11) * (1.0 - v)


## O ponto no chão (ou "acima" metros acima dele).
static func no_chao(x: float, z: float, acima := 0.05) -> Vector3:
	return Vector3(x, altura(x, z) + acima, z)


static func estrada(x: float, z: float) -> float:
	preparar()
	var i := clampi(roundi((x - (CENTRO.x - LADO)) / PASSO), 0, _n - 1)
	var j := clampi(roundi((z - (CENTRO.y - LADO)) / PASSO), 0, _n - 1)
	return _caminhos[j * _n + i]


## Quão íngreme: 0 plano, 1 parede.
static func inclinacao(x: float, z: float) -> float:
	var dx := altura(x + 1.5, z) - altura(x - 1.5, z)
	var dz := altura(x, z + 1.5) - altura(x, z - 1.5)
	return 1.0 - Vector3(-dx, 3.0, -dz).normalized().y


## Em que lugar o ponto está ("" = campo aberto). Os menores ganham dos grandes.
static func bioma(x: float, z: float) -> String:
	_ruidos()
	var p := Vector2(x, z)
	var melhor := ""
	var nota := 1.0
	for id: String in LUGARES:
		var dados: Dictionary = LUGARES[id]
		var r: float = dados["r"]
		if absf(p.x - dados["c"].x) > r * 1.3 or absf(p.y - dados["c"].y) > r * 1.3:
			continue
		var f := _longe(p, dados["c"]) / r
		if f < 1.0:
			# área pequena dentro de uma grande vale mais
			var peso := f * clampf(r / 100.0, 0.45, 1.5)
			if peso < nota:
				nota = peso
				melhor = id
	return melhor


## Onde inimigo não entra nem persegue: a vila, as cidades e o terraço dos anões.
static func seguro(p: Vector3) -> bool:
	var q := Vector2(p.x, p.z)
	if Rect2(-36, -56, 72, 82).has_point(q):
		return true
	return q.distance_to(LUGARES["ironford"]["c"]) < 52.0 or q.distance_to(LUGARES["mistwatch"]["c"]) < 52.0 \
		or q.distance_to(TERRACO) < 40.0


static func dentro_do_mundo(p: Vector3) -> bool:
	return Vector2(p.x, p.z).distance_to(CENTRO) < RAIO
