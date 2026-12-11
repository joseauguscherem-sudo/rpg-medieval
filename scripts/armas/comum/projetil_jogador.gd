class_name ProjetilJogador
extends Node3D
## Projétil das subclasses: flecha, virote, dardo, brasa ou o disparo de linha.
## O dano passa por CombateArmas.golpear_alvo (força, nível da arma, crítico e marca).

const MASCARA := 1 | 2 | 16

var combate: CombateArmas
var tipo := "flecha"
var velocidade := Vector3.ZERO
var alcance := 45.0
var dano := 10.0                   # base, sem os bônus do jogador
var perfura := 0                   # quantos inimigos a mais ele atravessa
var largura := 0.0                 # maior que zero: pega quem estiver a essa distância da linha
var raio_explosao := 0.0
var empurrao := 0.0
var atordoa := 0.0
var carga_da_ult := 0.04
var bonus_longe := 0.0             # a mais quando acerta depois de 12 m
var reforco_em_chama := 0.0        # a mais em quem já está queimando
var cor := Color("#e8e9da")
var ao_acertar := Callable()       # (alvo) depois do dano

var _andou := 0.0
var _batidos := {}
var _ignorar: Array[RID] = []


func _ready() -> void:
	_ignorar = [combate.jogador.get_rid()]
	_montar()
	_apontar()


func _montar() -> void:
	match tipo:
		"flecha":
			_vara(0.02, 0.9, Vector3.ZERO, Color("#7a5a32"))
			_vara(0.05, 0.16, Vector3(0, 0, -0.5), Color("#c4ccd4"))
			_peca(MundoBase.caixa_mesh(Vector3(0.18, 0.012, 0.2)), Vector3(0, 0, 0.36), cor)
			_peca(MundoBase.caixa_mesh(Vector3(0.012, 0.18, 0.2)), Vector3(0, 0, 0.36), cor)
			_rastro(0.03, 12, 0.18)
		"virote":
			_vara(0.035, 0.55, Vector3.ZERO, Color("#3d2c1c"))
			_vara(0.075, 0.2, Vector3(0, 0, -0.34), Color("#9aa6b2"))
			_peca(MundoBase.caixa_mesh(Vector3(0.16, 0.014, 0.14)), Vector3(0, 0, 0.24), Color("#8a2f22"))
			_rastro(0.04, 14, 0.2)
		"dardo":
			var lamina := ArmasIniciais.modelo("adaga_veneno")
			lamina.scale = Vector3.ONE * 0.9
			lamina.rotation.x = -PI / 2.0
			add_child(lamina)
			_rastro(0.05, 24, 0.35)
		"brasa":
			var bola := SphereMesh.new()
			bola.radius = 0.16
			bola.height = 0.32
			var miolo := _peca(bola, Vector3.ZERO, cor)
			miolo.material_override = Efeitos.material_luz(Color("#ffd27a"), 0.95)
			_rastro(0.09, 26, 0.35)
		"linha":
			var feixe := _peca(MundoBase.caixa_mesh(Vector3(0.22, 0.22, 3.4)), Vector3.ZERO, cor)
			feixe.material_override = Efeitos.material_luz(cor, 0.75, true)
			_vara(0.04, 1.6, Vector3.ZERO, Color.WHITE)
			_rastro(0.16, 60, 0.45)


func _peca(mesh: Mesh, onde: Vector3, tinta: Color) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.position = onde
	m.material_override = Efeitos.material_luz(tinta, 1.0)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	return m


## Cilindro deitado no eixo do voo (a frente é -Z).
func _vara(raio: float, comprimento: float, onde: Vector3, tinta: Color) -> void:
	var m := _peca(MundoBase.cilindro_mesh(0.0 if raio > 0.045 else raio, raio, comprimento, 6), onde, tinta)
	m.rotation.x = -PI / 2.0


func _rastro(tamanho: float, quantidade: int, vida: float) -> void:
	var p := Efeitos.particulas(cor, quantidade, 0.06, 0.25, tamanho)
	p.lifetime = vida
	p.local_coords = false
	add_child(p)


func _apontar() -> void:
	if velocidade.length() < 0.1:
		return
	var alto := Vector3.UP if absf(velocidade.normalized().y) < 0.98 else Vector3.RIGHT
	basis = Basis.looking_at(velocidade.normalized(), alto)


func _physics_process(delta: float) -> void:
	var jogador := combate.jogador
	if not is_instance_valid(jogador):
		queue_free()
		return
	var de := global_position
	var passo := velocidade * delta
	var ate := de + passo
	var mascara := MASCARA if largura <= 0.0 else Jogador.CAMADA_MUNDO
	if tipo == "linha":
		mascara = Jogador.CAMADA_MUNDO
	var espaco := get_world_3d().direct_space_state
	for tentativa in 4:
		var q := PhysicsRayQueryParameters3D.create(de, ate, mascara, _ignorar)
		q.collide_with_areas = true
		var batida := espaco.intersect_ray(q)
		if batida.is_empty():
			break
		var alvo: Object = batida.collider
		if alvo is Acerto and alvo.dono is Lobo:
			_ignorar.append(batida.rid)
			if _batidos.has(alvo.dono):
				continue
			_ferir(alvo.dono, batida.position)
			if perfura <= 0:
				_terminar(batida.position)
				return
			perfura -= 1
			continue
		if alvo is Alvo:
			alvo.receber_flecha(dano * jogador.multiplicador_dano(), batida.position)
		_terminar(batida.position)
		return
	global_position = ate
	_andou += passo.length()
	if largura > 0.0:
		for lobo: Lobo in Alvos.perto(get_parent(), ate, largura):
			if not _batidos.has(lobo) and absf(lobo.global_position.y + 0.9 - ate.y) < 2.0:
				_ferir(lobo, lobo.global_position + Vector3.UP * 0.9)
		for treino: Alvo in get_tree().get_nodes_in_group("treino"):
			var plano := treino.global_position - ate
			plano.y = 0.0
			if plano.length() < largura and not _batidos.has(treino):
				_batidos[treino] = true
				treino.receber_flecha(dano * jogador.multiplicador_dano(), ate)
	if _andou >= alcance:
		_terminar(global_position)


func _ferir(alvo: Lobo, ponto: Vector3) -> void:
	_batidos[alvo] = true
	var quanto := dano
	if _andou > 12.0:
		quanto *= 1.0 + bonus_longe
	if reforco_em_chama > 0.0 and alvo.cargas["fogo"] > 0:
		quanto *= 1.0 + reforco_em_chama
	combate.golpear_alvo(alvo, quanto, cor, 0.0, carga_da_ult)
	Efeitos.explosao(get_parent(), ponto, cor, 8, 1.8, false)
	if not alvo._vivo():
		return
	if empurrao > 0.0:
		var rumo := velocidade
		rumo.y = 0.0
		alvo.repelir(rumo.normalized() * empurrao)
	alvo.atordoar(atordoa)
	if ao_acertar.is_valid():
		ao_acertar.call(alvo)


func _terminar(ponto: Vector3) -> void:
	if raio_explosao > 0.0:
		var jogador := combate.jogador
		Efeitos.onda(get_parent(), ponto, Vector3.UP, cor, raio_explosao, 0.3)
		Efeitos.explosao(get_parent(), ponto, cor, 26, 4.5, false)
		Som.no_mundo(get_parent(), "explosao", ponto, -4.0)
		for lobo: Lobo in Alvos.perto(get_parent(), ponto, raio_explosao):
			if not _batidos.has(lobo):
				combate.golpear_alvo(lobo, dano * 0.7, cor, 0.0, carga_da_ult)
				if ao_acertar.is_valid() and lobo._vivo():
					ao_acertar.call(lobo)
		combate.ferir_treino(ponto, raio_explosao, -1.0, dano * 0.7)
		jogador.tremer(0.05)
	queue_free()
