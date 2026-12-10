class_name ArcoNaMao
extends Node3D
## As mãos e o arco vistos "da cabeça do arqueiro" na mira. Fica preso à câmera.
## A mão direita puxa a corda de verdade e as folhas aparecem conforme a carga.

const MADEIRA := Color(0.45, 0.28, 0.14)
const CIPO := Color(0.25, 0.45, 0.18)
const COURO := Color(0.3, 0.17, 0.09)
const MANGA := Color(0.52, 0.47, 0.35)          # o pano da túnica
const PELE := Color(0.86, 0.66, 0.52)
## Tudo é montado em cima de UMA linha: da mão que puxa até o meio da tela.
## A flecha fica nessa linha e o arco fica em pé, atravessado nela, sem tombar.
## (espaço da câmera: x direita, y cima, -z frente)
const FOCO := Vector3(0, 0, -25)                      # o meio da mira, lá longe
const ENCAIXE_PUXADO := Vector3(0.085, -0.115, -0.40) # mão perto do rosto
const DO_ENCAIXE_AO_PUNHO := 0.40
const CORDA_SOLTA := 0.18                             # distância corda–punho sem puxar

var _corda_cima: MeshInstance3D
var _corda_baixo: MeshInstance3D
var _flecha: Node3D
var _mao_direita: Node3D
var _manga_direita: MeshInstance3D
var _folhas: OrbitaFolhas
var _nucleo: MeshInstance3D
var _sugando: CPUParticles3D
var _luz: OmniLight3D
var _topo := Vector3.ZERO
var _fundo := Vector3.ZERO
## Direção da linha do tiro e ponto onde a mão esquerda segura o arco.
var eixo := Vector3.FORWARD
var punho := Vector3.ZERO
var _t := 0.0


func _ready() -> void:
	eixo = (FOCO - ENCAIXE_PUXADO).normalized()
	punho = ENCAIXE_PUXADO + eixo * DO_ENCAIXE_AO_PUNHO
	var direita := eixo.cross(Vector3.UP).normalized()
	var cima := direita.cross(eixo).normalized()
	var meio := punho - direita * 0.012        # a flecha apoia do lado direito do arco

	# arco curvo e EM PÉ (perpendicular à flecha), com cipó enrolado
	var anterior := Vector3.ZERO
	var passos := 12
	for i in passos + 1:
		var s := -1.0 + 2.0 * i / passos
		var curva := 0.09 * s * s - (0.035 if absf(s) > 0.92 else 0.0)
		var p := meio + cima * (s * 0.3) - eixo * curva
		if i > 0:
			_segmento(anterior, p, 0.027 - 0.01 * absf(s), MADEIRA)
			if i % 2 == 0:
				var folha := _folha((anterior + p) / 2.0 - direita * 0.014, 0.035)
				folha.rotation.z = i * 1.3
		if i == 0:
			_fundo = p
		if i == passos:
			_topo = p
		anterior = p
	for k in 5:
		_bloco(self, Vector3(0.026, 0.012, 0.028), meio + cima * (-0.05 + k * 0.025), CIPO)

	_corda_cima = _segmento(_topo, _fundo, 0.0035, Color(0.9, 0.92, 0.85))
	_corda_baixo = _segmento(_topo, _fundo, 0.0035, Color(0.9, 0.92, 0.85))

	# braço esquerdo segurando o punho (vem de baixo, pela esquerda)
	_bola(self, Vector3(0.031, 0.042, 0.038), meio + Vector3(-0.008, -0.006, 0.008), PELE)
	for i in 4:
		_tubo(self, meio + Vector3(-0.02, 0.016 - i * 0.013, 0.004), meio + Vector3(0.015, 0.016 - i * 0.013, -0.004), 0.0098, PELE)
	_tubo(self, meio + Vector3(-0.016, -0.022, 0.012), meio + Vector3(-0.14, -0.17, 0.15), 0.034, COURO)
	_tubo(self, meio + Vector3(-0.14, -0.17, 0.15), meio + Vector3(-0.3, -0.4, 0.33), 0.05, MANGA)
	_tubo(self, meio + Vector3(-0.125, -0.152, 0.135), meio + Vector3(-0.155, -0.19, 0.167), 0.047, COURO)      # punho da manga

	# flecha encaixada
	_flecha = Node3D.new()
	add_child(_flecha)
	_bloco(_flecha, Vector3(0.009, 0.009, 0.66), Vector3(0, 0, -0.33), MADEIRA)
	_bloco(_flecha, Vector3(0.024, 0.024, 0.045), Vector3(0, 0, -0.68), Color(0.75, 0.77, 0.8))
	_bloco(_flecha, Vector3(0.045, 0.004, 0.08), Vector3(0, 0, -0.05), Color(0.55, 0.72, 0.3))
	_bloco(_flecha, Vector3(0.004, 0.045, 0.08), Vector3(0, 0, -0.05), Color(0.55, 0.72, 0.3))

	# mão direita puxando a corda: três dedos na corda e o antebraço indo pro canto
	_mao_direita = Node3D.new()
	add_child(_mao_direita)
	_bola(_mao_direita, Vector3(0.029, 0.035, 0.04), Vector3(0.03, -0.006, 0.022), PELE)
	for i in 3:
		_tubo(_mao_direita, Vector3(-0.006, 0.012 - i * 0.013, -0.002), Vector3(0.024, 0.012 - i * 0.013, 0.008), 0.0092, PELE)
	_tubo(_mao_direita, Vector3(0.015, 0.012, 0.012), Vector3(0.0, 0.026, -0.004), 0.0105, PELE)
	_tubo(_mao_direita, Vector3(0.036, -0.018, 0.028), Vector3(0.15, -0.12, 0.09), 0.035, COURO)
	_manga_direita = _tubo(_mao_direita, Vector3(0.15, -0.12, 0.09), Vector3(0.4, -0.34, 0.18), 0.052, MANGA)
	_mao_direita.scale = Vector3.ONE * 0.9

	# energia da natureza na ponta da flecha
	_folhas = OrbitaFolhas.new()
	_folhas.raio = 0.07
	_folhas.comprimento = 0.22
	_folhas.tamanho = 0.035
	_folhas.montar(12, Efeitos.DOURADO)
	_folhas.visible = false
	add_child(_folhas)
	_nucleo = MeshInstance3D.new()
	var bola := SphereMesh.new()
	bola.radius = 0.025
	bola.height = 0.05
	_nucleo.mesh = bola
	_nucleo.material_override = Efeitos.material_luz(Color(0.35, 1.0, 0.4), 0.85)
	_nucleo.visible = false
	add_child(_nucleo)
	_sugando = Efeitos.particulas(Efeitos.VERDE, 26, 0.28, 0.02, 0.012)
	_sugando.local_coords = true
	_sugando.gravity = Vector3.ZERO
	_sugando.radial_accel_min = -1.4
	_sugando.radial_accel_max = -0.9
	_sugando.emitting = false
	add_child(_sugando)
	_luz = OmniLight3D.new()
	_luz.omni_range = 2.5
	_luz.visible = false
	add_child(_luz)

	for filho in find_children("*", "GeometryInstance3D", true, false):
		filho.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Atualiza a pose: "puxada" 0..1 move a corda; "carga" 0..1 acende a energia;
## "recuo" 0..1 é o coice do arco logo depois de soltar; "passo" balança ao andar.
func atualizar(puxada: float, carga: float, flecha_visivel: bool, recuo := 0.0, passo := 0.0) -> void:
	_t += get_process_delta_time()
	# respiração, passo, coice ao soltar e um tremor de força com a corda toda puxada
	var treme := 0.001 if puxada > 0.98 else 0.0
	treme += carga * 0.002
	var calma := 1.0 - puxada
	position = Vector3(
		sin(_t * 1.3) * 0.0016 * calma + sin(passo * 2.6) * 0.004 + randf_range(-treme, treme),
		sin(_t * 2.1) * 0.002 * calma - absf(sin(passo * 2.6)) * 0.005 + randf_range(-treme, treme) - recuo * 0.01,
		-recuo * 0.045)
	rotation.x = -recuo * 0.07
	# a corda é puxada exatamente em cima da linha do tiro
	var encaixe := punho - eixo * lerpf(CORDA_SOLTA, DO_ENCAIXE_AO_PUNHO, puxada)
	_ajustar(_corda_cima, _topo, encaixe)
	_ajustar(_corda_baixo, encaixe, _fundo)
	_flecha.transform = Transform3D(Basis.looking_at(eixo, Vector3.UP), encaixe)
	_flecha.visible = flecha_visivel
	_mao_direita.position = encaixe

	var direcao := eixo
	var ponta := encaixe + direcao * 0.62
	var ligado := carga >= 0.25 and flecha_visivel
	_folhas.visible = ligado
	_nucleo.visible = ligado and carga >= 0.75
	_luz.visible = ligado
	_sugando.emitting = ligado and carga >= 0.5
	if ligado:
		var cor := Efeitos.cor_da_carga(carga)
		_folhas.position = ponta
		_folhas.basis = Basis.looking_at(direcao, Vector3.UP)
		_folhas.raio = 0.035 + carga * 0.045
		_folhas.giro = 5.0 + carga * 11.0
		_folhas.tamanho = 0.02 + carga * 0.025
		_folhas.pintar(cor)
		_sugando.position = ponta
		_nucleo.position = ponta
		_nucleo.scale = Vector3.ONE * (1.0 + sin(Time.get_ticks_msec() * 0.025) * 0.25) * (1.6 if carga >= 1.0 else 1.0)
		_luz.position = ponta
		_luz.light_color = cor
		_luz.light_energy = 0.4 + carga * 1.4


# ---------------------------------------------------------------- peças

func _material(cor: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = cor
	m.roughness = 0.9
	# textura feita na hora: veio na madeira, grão no couro, trama no pano, poro na pele
	var grao: Array = []
	if cor == MADEIRA:
		grao = [0.09, Vector3(55, 5, 55), 0.55]
	elif cor == COURO:
		grao = [0.14, Vector3(16, 16, 16), 0.4]
	elif cor == MANGA:
		grao = [0.35, Vector3(22, 22, 22), 0.45]
	elif cor == PELE:
		grao = [0.06, Vector3(14, 14, 14), 0.82]
	if not grao.is_empty():
		m.albedo_texture = _textura(grao[0], grao[2])
		m.albedo_color = cor.lightened(0.12)
		m.uv1_triplanar = true
		m.uv1_scale = grao[1]
	return m


static var _texturas := {}


static func _textura(frequencia: float, escuro: float) -> Texture2D:
	var chave := "%.2f %.2f" % [frequencia, escuro]
	if not _texturas.has(chave):
		var ruido := FastNoiseLite.new()
		ruido.frequency = frequencia
		var faixa := Gradient.new()
		faixa.set_color(0, Color(escuro, escuro, escuro))
		faixa.set_color(1, Color.WHITE)
		var t := NoiseTexture2D.new()
		t.width = 128
		t.height = 128
		t.seamless = true
		t.noise = ruido
		t.color_ramp = faixa
		_texturas[chave] = t
	return _texturas[chave]


func _bloco(pai: Node3D, tam: Vector3, pos: Vector3, cor: Color) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = tam
	m.mesh = b
	m.position = pos
	m.material_override = _material(cor)
	pai.add_child(m)
	return m


func _folha(pos: Vector3, tam: float) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = Efeitos.folha_mesh()
	var mat := _material(CIPO.lightened(0.15))
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.material_override = mat
	m.position = pos
	m.scale = Vector3.ONE * tam
	add_child(m)
	return m


## Tubo arredondado de um ponto a outro (dedos e braços).
func _tubo(pai: Node3D, a: Vector3, b: Vector3, raio: float, cor: Color) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var capsula := CapsuleMesh.new()
	capsula.radius = raio
	capsula.height = a.distance_to(b) + raio * 2.0
	capsula.radial_segments = 10
	capsula.rings = 4
	m.mesh = capsula
	m.material_override = _material(cor)
	m.transform = Transform3D(Basis(Quaternion(Vector3.UP, (b - a).normalized())), (a + b) / 2.0)
	pai.add_child(m)
	return m


func _bola(pai: Node3D, raios: Vector3, pos: Vector3, cor: Color) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var bola := SphereMesh.new()
	bola.radius = 1.0
	bola.height = 2.0
	bola.radial_segments = 12
	bola.rings = 6
	m.mesh = bola
	m.material_override = _material(cor)
	m.position = pos
	m.scale = raios
	pai.add_child(m)
	return m


## Barra de um ponto a outro (galho, braço, corda).
func _segmento(a: Vector3, b: Vector3, grossura: float, cor: Color) -> MeshInstance3D:
	var m := _bloco(self, Vector3(grossura, grossura, 1.0), Vector3.ZERO, cor)
	_ajustar(m, a, b)
	return m


func _ajustar(m: MeshInstance3D, a: Vector3, b: Vector3) -> void:
	var d := b - a
	var cima := Vector3.RIGHT if absf(d.normalized().y) > 0.95 else Vector3.UP
	m.transform = Transform3D(Basis.looking_at(d, cima), (a + b) / 2.0)
	m.scale = Vector3(1, 1, d.length())

