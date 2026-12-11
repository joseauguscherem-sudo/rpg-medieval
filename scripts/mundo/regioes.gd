class_name Regioes
## A planta do mundo: a fonte única de onde fica cada região, quem mora nela e por onde se passa.
## A vila (Oakhaven) e a Floresta dos Lobos são o miolo; o resto fica em volta.
## Retângulos em (x, z). Norte é z negativo.

## id → nome, retângulo, cor no mapa, nível dos inimigos (0 = sem inimigo).
const TODAS := {
	"ironford": {"nome": "Ironford", "ret": Rect2(-290, -200, 180, 147), "tinta": Color(0.62, 0.6, 0.58), "nivel": Vector2i.ZERO},
	"mistwatch": {"nome": "Mistwatch", "ret": Rect2(110, -200, 180, 147), "tinta": Color(0.5, 0.66, 0.72), "nivel": Vector2i.ZERO},
	"anoes": {"nome": "Montanhas dos Anões", "ret": Rect2(-290, -440, 180, 240), "tinta": Color(0.66, 0.56, 0.44), "nivel": Vector2i.ZERO},
	"elfos": {"nome": "Floresta dos Elfos Negros", "ret": Rect2(110, -400, 180, 200), "tinta": Color(0.46, 0.36, 0.58), "nivel": Vector2i(18, 23)},
	"ogros": {"nome": "Terras dos Ogros", "ret": Rect2(60, -540, 230, 140), "tinta": Color(0.58, 0.46, 0.3), "nivel": Vector2i(24, 30)},
	"dragoes": {"nome": "Ruínas dos Dragões", "ret": Rect2(-170, -660, 230, 260), "tinta": Color(0.52, 0.28, 0.22), "nivel": Vector2i(32, 38)},
	"lote_vale": {"nome": "Terreno do Vale", "ret": Rect2(-290, -53, 180, 111), "tinta": Color(0.72, 0.76, 0.46), "nivel": Vector2i.ZERO},
	"lote_leste": {"nome": "Terreno do Leste", "ret": Rect2(110, -53, 180, 111), "tinta": Color(0.72, 0.76, 0.46), "nivel": Vector2i.ZERO},
	"lote_norte": {"nome": "Terreno do Norte", "ret": Rect2(-290, -560, 120, 120), "tinta": Color(0.72, 0.76, 0.46), "nivel": Vector2i.ZERO},
}

## Paredes entre as regiões: [de, até, [centros das passagens]]. Cada passagem tem LARGURA metros.
const LARGURA := 14.0
const PAREDES := [
	# floresta dos lobos
	[Vector2(-111, -53), Vector2(-111, -400), [Vector2(-111, -115), Vector2(-111, -300)]],
	[Vector2(111, -53), Vector2(111, -400), [Vector2(111, -110), Vector2(111, -240)]],
	[Vector2(-111, -401), Vector2(60, -401), [Vector2(-45, -401)]],
	# oeste
	[Vector2(-291, -53), Vector2(-291, -560), []],
	[Vector2(-290, -200), Vector2(-111, -200), [Vector2(-200, -200)]],
	[Vector2(-290, -53), Vector2(-111, -53), [Vector2(-200, -53)]],
	[Vector2(-291, -53), Vector2(-291, 59), []],
	[Vector2(-290, 59), Vector2(-111, 59), []],
	[Vector2(-111, 59), Vector2(-111, -53), []],
	[Vector2(-290, -440), Vector2(-170, -440), [Vector2(-230, -440)]],
	[Vector2(-170, -440), Vector2(-111, -440), []],
	[Vector2(-111, -401), Vector2(-111, -440), []],
	[Vector2(-290, -561), Vector2(-170, -561), []],
	[Vector2(-169, -440), Vector2(-169, -660), []],
	# leste
	[Vector2(291, 59), Vector2(291, -540), []],
	[Vector2(111, -200), Vector2(290, -200), [Vector2(200, -200)]],
	[Vector2(111, -53), Vector2(290, -53), [Vector2(200, -53)]],
	[Vector2(111, 59), Vector2(290, 59), []],
	[Vector2(111, -53), Vector2(111, 59), []],
	[Vector2(111, -400), Vector2(290, -400), [Vector2(200, -400)]],
	# norte
	[Vector2(61, -400), Vector2(61, -661), [Vector2(61, -470)]],
	[Vector2(61, -541), Vector2(290, -541), []],
	[Vector2(-169, -661), Vector2(61, -661), []],
]

## A vila e a floresta (que já existiam) também contam como mundo.
const VILA := Rect2(-35, -57, 70, 81)
const FLORESTA := Rect2(-111, -401, 222, 348)

const LIMITES := Rect2(-295, -665, 590, 728)


static func achar(p: Vector3) -> String:
	var q := Vector2(p.x, p.z)
	for id in TODAS:
		if (TODAS[id]["ret"] as Rect2).has_point(q):
			return id
	return ""


## Dá pra estar aqui? (dentro de alguma área do mundo; "folga" em metros pras passagens)
static func dentro_do_mundo(p: Vector3, folga := 1.5) -> bool:
	var q := Vector2(p.x, p.z)
	if VILA.grow(folga).has_point(q) or FLORESTA.grow(folga).has_point(q):
		return true
	for id in TODAS:
		if (TODAS[id]["ret"] as Rect2).grow(folga).has_point(q):
			return true
	return false


## Distância no chão até a beirada da região (0 se está dentro).
static func distancia(id: String, p: Vector3) -> float:
	var r: Rect2 = TODAS[id]["ret"]
	var q := Vector2(p.x, p.z)
	return q.distance_to(q.clamp(r.position, r.end))
