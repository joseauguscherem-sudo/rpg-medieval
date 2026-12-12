class_name Ciclo
## Relógio do mundo: 24 horas do jogo e 4 fases (noite, amanhecer, dia, entardecer).
## O dia passa em tempo normal e a noite passa um pouco mais rápido (NOITE_MAIS_RAPIDA).
## Quem desenha o céu, o sol e a lua é a Atmosfera; aqui fica só a conta do tempo.

const SEGUNDOS_POR_HORA := 62.0      # 1 hora do jogo = 62 s reais de dia (o dia claro, 12 h, dura uns 12 min)
const NOITE_MAIS_RAPIDA := 1.35       # à noite o relógio anda 35% mais rápido
const NASCER := 5.0                   # começa a clarear
const DIA := 7.0                      # dia pleno
const ENTARDECER := 17.0              # começa a escurecer
const NOITE := 19.0                   # noite plena
const HORA_INICIAL := 8.0
const NOMES := {"noite": "Noite", "amanhecer": "Amanhecer", "dia": "Dia", "entardecer": "Entardecer"}

static var hora := HORA_INICIAL
static var parado := false            # fotos e testes: o tempo não anda


static func avancar(delta: float) -> void:
	if parado:
		return
	var vel := 1.0 / SEGUNDOS_POR_HORA
	if fase() == "noite":
		vel *= NOITE_MAIS_RAPIDA
	hora = fposmod(hora + delta * vel, 24.0)


static func fase(h := hora) -> String:
	if h >= NASCER and h < DIA:
		return "amanhecer"
	if h >= DIA and h < ENTARDECER:
		return "dia"
	if h >= ENTARDECER and h < NOITE:
		return "entardecer"
	return "noite"


## 0 = noite escura, 1 = dia pleno (sobe no amanhecer, desce no entardecer).
static func claridade(h := hora) -> float:
	if h >= DIA and h < ENTARDECER:
		return 1.0
	if h >= NASCER and h < DIA:
		return smoothstep(NASCER, DIA, h)
	if h >= ENTARDECER and h < NOITE:
		return 1.0 - smoothstep(ENTARDECER, NOITE, h)
	return 0.0


## 1 no meio do nascer e do pôr do sol (cor quente no horizonte), 0 no resto.
static func calor(h := hora) -> float:
	return maxf(0.0, 1.0 - absf(h - 6.0) / 1.6) if h < 12.0 else maxf(0.0, 1.0 - absf(h - 18.0) / 1.6)


## Quanto o sol (de dia) ou a lua (de noite) está alto: 0 no horizonte, 1 lá em cima.
static func altura_do_astro(h := hora) -> float:
	var t := fposmod(h - 6.0, 12.0) / 12.0          # 0..1 em cada arco (sol de 6 às 18, lua de 18 às 6)
	return sin(t * PI)


## Rotação da luz que faz de sol e de lua (graus). A 10 h dá o ângulo de sempre do jogo (-42, -48).
static func rotacao_da_luz(h := hora) -> Vector3:
	var arco := fposmod(h - 6.0, 12.0) / 12.0
	var elevacao := 6.0 + 42.0 * altura_do_astro(h)
	return Vector3(-elevacao, -78.0 + arco * 90.0, 0.0)


static func hora_texto(h := hora) -> String:
	var total := int(h * 60.0) % 1440
	return "%02d:%02d" % [total / 60, total % 60]


static func nome_da_fase(h := hora) -> String:
	return NOMES[fase(h)]
