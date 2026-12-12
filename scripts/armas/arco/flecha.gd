class_name Flecha
extends Node3D
## Flecha que voa em arco, crava em quem acertar e anda junto.
## Carregada, leva folhas em espiral; no máximo explode em raízes e atravessa até 3 inimigos.

const GRAVIDADE := 5.0
const GRAVIDADE_SUPER := 1.7
const TEMPO_DE_VIDA := 8.0
## Camadas que a flecha acerta: mundo (1), vegetação (2), inimigos (4), área de acerto (16).
const MASCARA := 1 | 2 | 4 | 16

var velocidade := Vector3.ZERO
var dano := 12.0
## Quem atirou (a flecha não acerta o próprio dono).
var dono := RID()
var arqueiro: Node
## Dano a mais quando acerta a mais de 12 m de onde saiu (trilha do arco).
var bonus_longe := 0.0
var origem := Vector3.ZERO
## 0..1 — quanto a flecha foi carregada (0 = flecha comum).
var carga := 0.0
var super_flecha := false
## Faixa de luz fina, pras flechas do leque aparecerem no ar.
var risco_de_luz := false
## Maior que zero: é a flecha que prende (o número é o nível de quem atirou).
var enredar := 0

var cravada := false
## Cravada num inimigo: quem some com ela é ele.
var presa := false
var _tempo := 0.0
var _ignorar: Array[RID] = []
var _acertados := 0
var _enfeites: Array[Node] = []
var _rastro: CPUParticles3D


func _ready() -> void:
	_ignorar = [dono]
	_peca(Vector3(0.035, 0.035, 0.8), Vector3.ZERO, Color(0.45, 0.3, 0.16))
	_peca(Vector3(0.07, 0.07, 0.12), Vector3(0, 0, -0.44), Color(0.75, 0.77, 0.8))
	var pena := Color(0.55, 0.72, 0.3)
	_peca(Vector3(0.16, 0.012, 0.18), Vector3(0, 0, 0.33), pena)
	_peca(Vector3(0.012, 0.16, 0.18), Vector3(0, 0, 0.33), pena)
	if carga >= 0.25:
		_enfeitar()
	_apontar()


func _enfeitar() -> void:
	var cor := Efeitos.cor_da_carga(carga)
	var folhas := OrbitaFolhas.new()
	folhas.raio = 0.1 + carga * 0.2
	folhas.giro = 12.0 + carga * 8.0
	folhas.comprimento = 0.5 + carga * 0.7
	folhas.tamanho = 0.09 + carga * 0.08
	folhas.montar(int(4 + carga * 10), cor)
	add_child(folhas)
	_enfeites.append(folhas)
	_rastro = Efeitos.particulas(cor, 20 + int(carga * 40), 0.08, 0.7, 0.08, true)
	_rastro.lifetime = 0.35 + carga * 0.3
	if risco_de_luz:                       # leque: três fios de folhas que ficam no ar
		_rastro.lifetime = 0.8
		_rastro.amount = 56
		_rastro.scale_amount_max *= 1.5
	add_child(_rastro)
	if carga >= 0.75:
		var nucleo := MeshInstance3D.new()
		var bola := SphereMesh.new()
		bola.radius = 0.1 if not super_flecha else 0.17
		bola.height = bola.radius * 2.0
		nucleo.mesh = bola
		nucleo.material_override = Efeitos.material_luz(cor, 0.75, true)
		nucleo.position.z = -0.46
		nucleo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(nucleo)
		_enfeites.append(nucleo)
		var luz := OmniLight3D.new()
		luz.light_color = cor
		luz.light_energy = 2.5 if super_flecha else 1.2
		luz.omni_range = 5.0 if super_flecha else 3.0
		add_child(luz)
		_enfeites.append(luz)
	if super_flecha:
		_faixa(0.13, 2.4, Efeitos.VERDE, 0.4)
	elif risco_de_luz:
		_faixa(0.075, 2.2, Efeitos.VERDE_CLARO, 0.65)


## Faixa de luz atrás da flecha, afinando até sumir.
func _faixa(raio: float, comprimento: float, cor: Color, alfa: float) -> void:
	var faixa := MeshInstance3D.new()
	var cone := CylinderMesh.new()
	cone.top_radius = raio
	cone.bottom_radius = 0.0
	cone.height = comprimento
	cone.radial_segments = 8
	faixa.mesh = cone
	faixa.material_override = Efeitos.material_luz(cor, alfa, true)
	faixa.rotation.x = -PI / 2.0
	faixa.position.z = comprimento / 3.0
	faixa.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(faixa)
	_enfeites.append(faixa)


func _peca(tam: Vector3, pos: Vector3, cor: Color) -> void:
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = tam
	m.mesh = b
	m.position = pos
	var mat := StandardMaterial3D.new()
	mat.albedo_color = cor
	m.material_override = mat
	add_child(m)


func _apontar() -> void:
	if velocidade.length() < 0.1:
		return
	var d := velocidade.normalized()
	var cima := Vector3.RIGHT if absf(d.y) > 0.99 else Vector3.UP
	look_at(global_position + d, cima)


func _physics_process(delta: float) -> void:
	if presa:
		return
	_tempo += delta
	if _tempo > TEMPO_DE_VIDA:
		queue_free()
		return
	if cravada:
		return

	var de := global_position
	var antes := velocidade
	velocidade.y -= (GRAVIDADE_SUPER if super_flecha else GRAVIDADE) * delta
	var para := de + (antes + velocidade) * 0.5 * delta
	var consulta := PhysicsRayQueryParameters3D.create(de, para, MASCARA)
	consulta.exclude = _ignorar
	consulta.collide_with_areas = true
	var batida := get_world_3d().direct_space_state.intersect_ray(consulta)
	if batida:
		_acertar(batida, para)
		return

	global_position = para
	_apontar()


func _acertar(batida: Dictionary, para: Vector3) -> void:
	var atingido: Object = batida["collider"]
	var ponto: Vector3 = batida["position"]
	var inimigo := atingido is Acerto or atingido is Lobo
	if atingido is Lobo:
		# bateu no corpo: ignora, quem conta é a área de acerto
		_ignorar.append(batida["rid"])
		return

	if bonus_longe > 0.0 and ponto.distance_to(origem) > 12.0:
		dano *= 1.0 + bonus_longe
		bonus_longe = 0.0                # a que atravessa não soma duas vezes
	if carga >= 0.5:
		_impacto(ponto, inimigo)
	if enredar > 0:
		AreaAtiva.enredar(get_parent(), ponto, enredar, dano)
		enredar = 0
	if atingido is Acerto and is_instance_valid(arqueiro):
		arqueiro.foco = minf(1.0, arqueiro.foco + 0.04)

	if super_flecha and atingido is Acerto and _acertados < 2:
		# a super atravessa: machuca e segue voando
		_acertados += 1
		_ignorar.append(batida["rid"])
		if atingido.dono is CollisionObject3D:
			_ignorar.append(atingido.dono.get_rid())
		atingido.receber_flecha(dano, ponto)
		global_position = para
		return

	cravada = true
	global_position = ponto - velocidade.normalized() * 0.2
	_apagar_enfeites()
	if atingido.has_method("prender_flecha"):
		presa = atingido is Acerto
		_tempo = TEMPO_DE_VIDA - 6.0
		atingido.prender_flecha(self)
	else:
		_tempo = TEMPO_DE_VIDA - 4.0
	if atingido.has_method("receber_flecha"):
		atingido.receber_flecha(dano, ponto)


func _apagar_enfeites() -> void:
	for e in _enfeites:
		e.queue_free()
	_enfeites.clear()
	if _rastro:
		_rastro.emitting = false


## Folhas, onda e (no máximo) raízes e uma micro parada no tempo.
func _impacto(ponto: Vector3, inimigo: bool) -> void:
	var cor := Efeitos.cor_da_carga(carga)
	var mundo := get_parent()
	Efeitos.explosao(mundo, ponto, cor, int(14 + carga * 30), 3.0 + carga * 3.0)
	Efeitos.onda(mundo, ponto, -velocidade.normalized(), cor, 0.8 + carga * 1.4)
	if super_flecha:
		Efeitos.raizes(mundo, ponto)
		Efeitos.onda(mundo, Vector3(ponto.x, Relevo.altura(ponto.x, ponto.z) + 0.08, ponto.z), Vector3.UP, cor, 3.0, 0.5)
		if arqueiro:
			arqueiro.tremer(0.1)
		if inimigo:
			Engine.time_scale = 0.08
			get_tree().create_timer(0.07, true, false, true).timeout.connect(func(): Engine.time_scale = 1.0)

