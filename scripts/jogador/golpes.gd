class_name Golpes
## Cada golpe é um recorte de uma animação pronta (Quaternius, CC0) com o ritmo refeito:
## preparo, batida rápida e volta. É a única fonte dos tempos: o boneco anima por aqui e
## o combate tira daqui o instante do dano.
##
## "pontos": [tempo no jogo, tempo no clipe]; "impacto": quando o dano sai;
## "trava": quando já pode atacar de novo; "rastro": janela do risco da lâmina.

const DADOS := {
	# espada: o Sword_Attack já tem dois golpes (de cima pra baixo e de volta)
	"corte": {"clipe": "Sword_Attack", "pontos": [[0.0, 0.12], [0.11, 0.33], [0.19, 0.47], [0.40, 0.62]],
		"impacto": 0.16, "trava": 0.34, "rastro": [0.10, 0.23]},
	"reves": {"clipe": "Sword_Attack", "pontos": [[0.0, 0.62], [0.09, 0.80], [0.18, 0.94], [0.40, 1.12]],
		"impacto": 0.14, "trava": 0.33, "rastro": [0.07, 0.22]},
	"final": {"clipe": "Sword_Attack", "pontos": [[0.0, 0.0], [0.17, 0.27], [0.23, 0.32], [0.31, 0.47], [0.55, 0.62]],
		"impacto": 0.28, "trava": 0.50, "rastro": [0.22, 0.36]},
	"pesado": {"clipe": "Sword_Attack", "pontos": [[0.0, 0.0], [0.24, 0.29], [0.32, 0.32], [0.40, 0.47], [0.64, 0.64]],
		"impacto": 0.37, "trava": 0.56, "rastro": [0.31, 0.46]},
	"ruptura": {"clipe": "Sword_Attack", "pontos": [[0.0, 0.0], [0.30, 0.30], [0.40, 0.33], [0.48, 0.47], [0.82, 0.68]],
		"impacto": 0.45, "trava": 0.74, "rastro": [0.39, 0.54]},
	"giro": {"clipe": "Sword_Attack", "pontos": [[0.0, 0.14], [0.13, 0.38], [0.46, 0.44], [0.62, 0.60]],
		"impacto": 0.24, "trava": 0.58, "rastro": [0.08, 0.50]},
	"investida": {"clipe": "Sword_Attack", "pontos": [[0.0, 0.10], [0.16, 0.32], [0.24, 0.47], [0.46, 0.62]],
		"impacto": 0.22, "trava": 0.34, "rastro": [0.15, 0.30]},
	"contra": {"clipe": "Sword_Attack", "pontos": [[0.0, 0.70], [0.07, 0.82], [0.15, 0.94], [0.34, 1.10]],
		"impacto": 0.11, "trava": 0.28, "rastro": [0.05, 0.19]},

	# adaga: estocada com a mão direita e um talho de volta, curtos e rápidos
	"estocada": {"clipe": "Punch_Cross", "pontos": [[0.0, 0.14], [0.04, 0.18], [0.09, 0.26], [0.24, 0.62]],
		"impacto": 0.08, "trava": 0.20, "rastro": [0.03, 0.13]},
	"talho": {"clipe": "Sword_Attack", "pontos": [[0.0, 0.76], [0.04, 0.83], [0.10, 0.93], [0.24, 1.08]],
		"impacto": 0.08, "trava": 0.20, "rastro": [0.02, 0.14]},
	"veneno": {"clipe": "Punch_Cross", "pontos": [[0.0, 0.0], [0.11, 0.17], [0.17, 0.27], [0.34, 0.66]],
		"impacto": 0.15, "trava": 0.29, "rastro": [0.10, 0.22]},
	"emboscada": {"clipe": "Sword_Attack", "pontos": [[0.0, 0.18], [0.07, 0.33], [0.14, 0.47], [0.40, 0.62]],
		"impacto": 0.11, "trava": 0.38, "rastro": [0.05, 0.19]},
	"leque": {"clipe": "Sword_Attack", "pontos": [[0.0, 0.64], [0.06, 0.80], [0.13, 0.94], [0.32, 1.10]],
		"impacto": 0.10, "trava": 0.30, "rastro": [0.04, 0.17]},
	"danca": {"clipe": "Sword_Attack", "pontos": [[0.0, 0.22], [0.10, 0.38], [0.30, 0.44], [0.40, 0.90], [0.56, 1.05]],
		"impacto": 0.17, "trava": 0.54, "rastro": [0.06, 0.48]},

	# adaga esquerda e os dois braços juntos
	"fisgada": {"clipe": "Punch_Jab", "pontos": [[0.0, 0.10], [0.05, 0.14], [0.10, 0.20], [0.24, 0.55]],
		"impacto": 0.09, "trava": 0.20, "rastro": [0.03, 0.14], "mao": "e"},
	"tesoura": {"pose": true, "duracao": 0.36, "impacto": 0.14, "trava": 0.30, "rastro": [0.08, 0.22], "mao": "2"},

	# cajado: o mago conjura (pose própria nos braços, as pernas continuam livres)
	"raio": {"pose": true, "duracao": 0.40, "impacto": 0.14, "trava": 0.36, "rastro": [0.0, 0.0]},
	"raio_ponta": {"pose": true, "duracao": 0.40, "impacto": 0.14, "trava": 0.36, "rastro": [0.0, 0.0]},
	"raio_varre": {"pose": true, "duracao": 0.46, "impacto": 0.18, "trava": 0.42, "rastro": [0.0, 0.0]},
	"gelo": {"pose": true, "duracao": 0.55, "impacto": 0.25, "trava": 0.48, "rastro": [0.0, 0.0]},
	"fogo": {"pose": true, "duracao": 0.58, "impacto": 0.30, "trava": 0.50, "rastro": [0.0, 0.0]},
	"repulsao": {"pose": true, "duracao": 0.62, "impacto": 0.34, "trava": 0.54, "rastro": [0.0, 0.0]},
	"tempestade": {"pose": true, "duracao": 0.90, "impacto": 0.55, "trava": 0.78, "rastro": [0.0, 0.0]},
}

const PASSOS_POR_SEG := 60.0

static var _biblioteca: AnimationLibrary


## Golpes "por pose" não têm clipe: quem move os braços é a PoseArmas.
static func por_pose(nome: String) -> bool:
	return DADOS[nome].has("pose")


## Os golpes que vêm de animação, na ordem em que entram na árvore.
static func com_clipe() -> Array:
	return DADOS.keys().filter(func(n): return not por_pose(n))


static func duracao(nome: String) -> float:
	if por_pose(nome):
		return DADOS[nome]["duracao"]
	var pontos: Array = DADOS[nome]["pontos"]
	return pontos[pontos.size() - 1][0]


## Tempo no clipe correspondente ao instante "t" do golpe.
static func tempo_no_clipe(nome: String, t: float) -> float:
	var pontos: Array = DADOS[nome]["pontos"]
	for i in range(1, pontos.size()):
		if t <= pontos[i][0]:
			var f := inverse_lerp(pontos[i - 1][0], pontos[i][0], t)
			return lerpf(pontos[i - 1][1], pontos[i][1], f)
	return pontos[pontos.size() - 1][1]


## Gera (uma vez) as animações recortadas a partir das originais.
static func biblioteca(tocador: AnimationPlayer) -> AnimationLibrary:
	if _biblioteca:
		return _biblioteca
	_biblioteca = AnimationLibrary.new()
	for nome in com_clipe():
		var origem := tocador.get_animation(DADOS[nome]["clipe"])
		var nova := Animation.new()
		nova.length = duracao(nome)
		var passos := ceili(nova.length * PASSOS_POR_SEG)
		for faixa in origem.get_track_count():
			var tipo := origem.track_get_type(faixa)
			if tipo not in [Animation.TYPE_POSITION_3D, Animation.TYPE_ROTATION_3D, Animation.TYPE_SCALE_3D]:
				continue
			var n := nova.add_track(tipo)
			nova.track_set_path(n, origem.track_get_path(faixa))
			for k in passos + 1:
				var t := minf(nova.length, k / PASSOS_POR_SEG)
				var fonte := tempo_no_clipe(nome, t)
				match tipo:
					Animation.TYPE_POSITION_3D:
						nova.position_track_insert_key(n, t, origem.position_track_interpolate(faixa, fonte))
					Animation.TYPE_ROTATION_3D:
						nova.rotation_track_insert_key(n, t, origem.rotation_track_interpolate(faixa, fonte))
					_:
						nova.scale_track_insert_key(n, t, origem.scale_track_interpolate(faixa, fonte))
		_biblioteca.add_animation(nome, nova)
	return _biblioteca


## Corrida e trote sem o ombro subindo. Só a clavícula e o balanço de lado do tronco são
## contidos: segurar o braço deixava a corrida com cara de rosca de bíceps.
const CONTER := {"clavicle_l": 0.9, "clavicle_r": 0.8}

## Estes são puxados para a própria média (mantém a inclinação da corrida, tira o balanço de lado).
const CONTER_MEDIA := {"pelvis": 0.35, "spine_01": 0.5, "spine_02": 0.5, "spine_03": 0.5}
const CONTER_QUIQUE := 0.35

static var _corridas: AnimationLibrary


static func _media(anim: Animation, faixa: int) -> Quaternion:
	var base: Quaternion = anim.track_get_key_value(faixa, 0)
	var soma := Vector4.ZERO
	for k in anim.track_get_key_count(faixa):
		var q: Quaternion = anim.track_get_key_value(faixa, k)
		if q.dot(base) < 0.0:
			q = -q
		soma += Vector4(q.x, q.y, q.z, q.w)
	soma = soma.normalized()
	return Quaternion(soma.x, soma.y, soma.z, soma.w)


static func corridas(tocador: AnimationPlayer) -> AnimationLibrary:
	if _corridas:
		return _corridas
	_corridas = AnimationLibrary.new()
	var parado := tocador.get_animation("Idle")
	for nome in ["Jog_Fwd", "Sprint"]:
		var nova: Animation = tocador.get_animation(nome).duplicate(true)
		for faixa in nova.get_track_count():
			var osso := String(nova.track_get_path(faixa).get_concatenated_subnames())
			if nova.track_get_type(faixa) == Animation.TYPE_POSITION_3D and osso == "pelvis":
				var meio := Vector3.ZERO
				for k in nova.track_get_key_count(faixa):
					meio += nova.track_get_key_value(faixa, k) as Vector3
				meio /= nova.track_get_key_count(faixa)
				for k in nova.track_get_key_count(faixa):
					var onde: Vector3 = nova.track_get_key_value(faixa, k)
					nova.track_set_key_value(faixa, k, onde.lerp(meio, CONTER_QUIQUE))
				continue
			if nova.track_get_type(faixa) != Animation.TYPE_ROTATION_3D:
				continue
			if CONTER_MEDIA.has(osso):
				var media := _media(nova, faixa)
				for k in nova.track_get_key_count(faixa):
					var q: Quaternion = nova.track_get_key_value(faixa, k)
					nova.track_set_key_value(faixa, k, q.slerp(media, CONTER_MEDIA[osso]))
				continue
			if not CONTER.has(osso):
				continue
			var referencia := parado.find_track(nova.track_get_path(faixa), Animation.TYPE_ROTATION_3D)
			if referencia < 0:
				continue
			var alvo := parado.rotation_track_interpolate(referencia, 0.0)
			for k in nova.track_get_key_count(faixa):
				var atual: Quaternion = nova.track_get_key_value(faixa, k)
				nova.track_set_key_value(faixa, k, atual.slerp(alvo, CONTER[osso]))
		nova.loop_mode = Animation.LOOP_LINEAR
		_corridas.add_animation(nome, nova)
	return _corridas

