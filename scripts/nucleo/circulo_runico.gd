class_name CirculoRunico
extends Node3D
## Círculo rúnico no chão: o aviso dos golpes grandes (e a marca das zonas de magia). Estilo "Retro Runic".
## Durante o aviso o disco enche de dentro pra fora e as runas acendem e giram; no fim vem o clarão do impacto e
## o círculo some. É um Decal: acompanha o relevo do chão. Quem ataca chama CirculoRunico.avisar(...) e usa o
## tempo do aviso como o tempo que o jogador tem pra sair.
##   var c := CirculoRunico.avisar(pai, onde, 6.0, 1.2, Color("#ff6a3a"))
##   c.cancelar()          # se o golpe foi interrompido

const RUNAS := "res://assets/texturas/vfx/circulo_runico.png"
const ARO := "res://assets/texturas/vfx/circulo_simples.png"
const ALTURA := 3.0                    # o decal projeta no chão dentro desta altura (cobre degraus e ladeiras)
const MAXIMO := 6                      # com muitos juntos, os novos não aparecem (segura o desempenho)

static var _ativos := 0

var raio := 5.0
var aviso := 1.0
var cor := Color("#ff6a3a")
var terminou := false

var _runas: Decal
var _aro: Decal
var _disco: Decal
var _t := 0.0
var _fase := 0                         # 0 aviso, 1 clarão, 2 some


## Cria o círculo em "onde" (mundo) com "raio" (m) e "aviso" (s). Devolve null se já há círculos demais.
static func avisar(pai: Node, onde: Vector3, raio_: float, aviso_: float, cor_ := Color("#ff6a3a")) -> CirculoRunico:
	if _ativos >= MAXIMO or not is_instance_valid(pai) or not pai.is_inside_tree():
		return null
	var c := CirculoRunico.new()
	c.raio = raio_
	c.aviso = maxf(0.1, aviso_)
	c.cor = cor_
	pai.add_child(c)
	c.global_position = onde
	_ativos += 1
	return c


func _ready() -> void:
	_aro = _decal(ARO, 1.0, 0.0)
	_disco = _decal("", 0.0, 0.0)
	_runas = _decal(RUNAS, 1.0, 0.0)
	_aro.modulate = Color(cor.r, cor.g, cor.b, 0.85)
	_disco.modulate = Color(cor.r, cor.g, cor.b, 0.0)
	_runas.modulate = Color(cor.r, cor.g, cor.b, 0.0)
	_disco.size = Vector3(0.1, ALTURA, 0.1)


func _decal(arquivo: String, escala: float, brilho: float) -> Decal:
	var d := Decal.new()
	d.size = Vector3(raio * 2.0 * escala, ALTURA, raio * 2.0 * escala)
	if arquivo != "":
		d.texture_albedo = load(arquivo)
		d.texture_emission = load(arquivo)
	else:
		d.texture_albedo = _gradiente_do_disco()
	d.emission_energy = brilho
	d.cull_mask = 1
	d.upper_fade = 0.2
	d.lower_fade = 0.2
	d.distance_fade_enabled = true
	d.distance_fade_begin = 70.0
	d.distance_fade_length = 20.0
	add_child(d)
	return d


static var _disco_tex: GradientTexture2D

static func _gradiente_do_disco() -> GradientTexture2D:
	if _disco_tex == null:
		var g := Gradient.new()
		g.colors = PackedColorArray([Color(1, 1, 1, 0.55), Color(1, 1, 1, 0.5), Color(1, 1, 1, 0.0)])
		g.offsets = PackedFloat32Array([0.0, 0.88, 1.0])
		_disco_tex = GradientTexture2D.new()
		_disco_tex.gradient = g
		_disco_tex.fill = GradientTexture2D.FILL_RADIAL
		_disco_tex.fill_from = Vector2(0.5, 0.5)
		_disco_tex.fill_to = Vector2(1.0, 0.5)
		_disco_tex.width = 128
		_disco_tex.height = 128
	return _disco_tex


func _process(delta: float) -> void:
	_t += delta
	match _fase:
		0:                                               # aviso: o disco enche e as runas acendem
			var f := clampf(_t / aviso, 0.0, 1.0)
			_runas.rotation.y += delta * (0.35 + 0.9 * f)
			_runas.modulate.a = 0.35 + 0.65 * f
			_runas.emission_energy = 0.8 + 2.4 * f
			var lado := raio * 2.0 * maxf(f, 0.04)
			_disco.size = Vector3(lado, ALTURA, lado)
			_disco.modulate.a = 0.25 + 0.25 * f
			_aro.emission_energy = 0.6 + 0.8 * f
			if _t >= aviso:
				_fase = 1
				_t = 0.0
		1:                                               # clarão do impacto
			_runas.emission_energy = 7.0
			_aro.emission_energy = 4.0
			_disco.modulate.a = 0.75
			_disco.modulate = Color(minf(1.0, cor.r + 0.4), minf(1.0, cor.g + 0.4), minf(1.0, cor.b + 0.4), 0.75)
			if _t >= 0.16:
				_fase = 2
				_t = 0.0
		2:                                               # some
			var s := clampf(_t / 0.45, 0.0, 1.0)
			_runas.modulate.a = 1.0 - s
			_aro.modulate.a = 0.85 * (1.0 - s)
			_disco.modulate.a = 0.75 * (1.0 - s)
			if s >= 1.0:
				_acabar()


func _exit_tree() -> void:
	if not terminou:
		terminou = true
		_ativos = maxi(0, _ativos - 1)


## O golpe foi interrompido: some na hora, sem clarão.
func cancelar() -> void:
	if not terminou:
		_acabar()


## Quanto do aviso já passou (0 a 1). Serve pra sincronizar o golpe com o círculo.
func progresso() -> float:
	return 1.0 if _fase > 0 else clampf(_t / aviso, 0.0, 1.0)


func _acabar() -> void:
	terminou = true
	_ativos = maxi(0, _ativos - 1)
	queue_free()
