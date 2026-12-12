class_name ZonaMagica
extends Node3D
## Magia que continua no mundo depois do gesto: chuva de espinhos, lança, nevasca,
## cometa (Mago Glacial) e redemoinho (Elemental).

const GELO := Color("#9fe6ff")
const FUNDO := Color("#3f9fe8")          # gelo escuro, pra aparecer contra o céu e as paredes
const VENTO := Color("#c4f5ea")
const VENTO_FUNDO := Color("#49c2a6")

var combate: CombateCajado
var tipo := "espinhos"
var raio := 3.5
var direcao := Vector3.FORWARD          # só a lança

var _t := 0.0
var _passo := 0.0                       # relógio das pancadas
var _ondas := 0
var _andou := 0.0
var _atingidos := {}
var _dentro := {}                       # nevasca: há quanto tempo cada um está dentro
var _pecas: Array[Node3D] = []

var _jogador: Jogador
var _mundo: Node


func _ready() -> void:
	_jogador = combate.jogador
	_mundo = get_parent()
	match tipo:
		"espinhos":
			_anel(raio, GELO, 0.9)
			_chao(FUNDO, 0.2)
		"nevasca":
			_anel(raio, GELO, 0.8)
			_chao(Color("#dff4ff"), 0.28)
			for i in 150:
				var floco := _peca(MundoBase.caixa_mesh(Vector3.ONE * 0.13), Efeitos.material_luz(Color.WHITE if i % 3 else GELO, 0.95))
				floco.set_meta("giro", randf() * TAU)
				floco.set_meta("raio", sqrt(randf()) * raio)
				floco.position.y = randf() * 3.4
		"cometa":
			_anel(raio, GELO, 0.95)
			_anel(raio * 0.45, Color.WHITE, 0.8)
			_chao(FUNDO, 0.22)
			var pedra := Node3D.new()
			add_child(pedra)
			for lado in [1.0, -1.0]:
				var cone := MeshInstance3D.new()
				cone.mesh = MundoBase.cilindro_mesh(0.0 if lado > 0.0 else 1.7, 1.7 if lado > 0.0 else 0.0, 2.4, 6)
				cone.material_override = Efeitos.material_luz(FUNDO if lado > 0.0 else GELO, 0.96)
				cone.position.y = lado * 1.2
				pedra.add_child(cone)
			var cauda := Efeitos.particulas(GELO, 70, 0.8, 1.0, 0.22)
			cauda.lifetime = 0.45
			pedra.add_child(cauda)
			pedra.position.y = 12.0
			_pecas.append(pedra)
		"redemoinho":
			_anel(raio, VENTO_FUNDO, 0.8)
			_chao(VENTO_FUNDO, 0.18)
			for i in 8:
				var volta := Efeitos.anel(0.45 + i * 0.25, 0.15, VENTO if i % 2 == 0 else VENTO_FUNDO, 0.8)
				volta.position.y = 0.2 + i * 0.38
				add_child(volta)
				_pecas.append(volta)
			var folhas := Efeitos.particulas(VENTO_FUNDO, 90, 1.5, 2.4, 0.16, true)
			folhas.position.y = 0.9
			add_child(folhas)
		"lanca":
			_peca(MundoBase.cilindro_mesh(0.0, 0.3, 1.7, 6), Efeitos.material_luz(FUNDO, 0.96)).position.y = 0.45
			_peca(MundoBase.cilindro_mesh(0.3, 0.0, 0.6, 6), Efeitos.material_luz(GELO, 0.96)).position.y = -0.7
			quaternion = Quaternion(Vector3.UP, direcao)
			var rastro := Efeitos.particulas(GELO, 30, 0.1, 0.4, 0.07)
			rastro.lifetime = 0.35
			rastro.local_coords = false
			add_child(rastro)


## Mancha no chão: mostra de longe onde a magia vai pegar.
func _chao(cor: Color, alfa: float) -> void:
	var disco := MeshInstance3D.new()
	disco.mesh = MundoBase.cilindro_mesh(raio, raio, 0.03, 40)
	disco.material_override = Efeitos.material_luz(cor, alfa)
	disco.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	disco.position.y = 0.05
	add_child(disco)


func _anel(tamanho: float, cor: Color, alfa: float) -> void:
	var borda := Efeitos.anel(tamanho, 0.07, cor, alfa)
	borda.position.y = 0.08
	add_child(borda)


func _peca(mesh: Mesh, mat: Material) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	_pecas.append(m)
	return m


func _physics_process(delta: float) -> void:
	if not is_instance_valid(_jogador):
		queue_free()
		return
	_t += delta
	_passo += delta
	match tipo:
		"espinhos": _chover_espinhos()
		"nevasca": _nevar(delta)
		"cometa": _cair_cometa()
		"redemoinho": _girar(delta)
		"lanca": _voar(delta)


## Dano contínuo: não dá tranco, senão o inimigo nunca reage.
func _ferir(alvo: Lobo, base: float, cor: Color) -> void:
	alvo.dano_area(base * _jogador.multiplicador_dano(), cor)
	_jogador.foco = minf(1.0, _jogador.foco + 0.01)


func _lobos() -> Array[Lobo]:
	return Alvos.perto(_mundo, global_position, raio)


func _chover_espinhos() -> void:
	# os espinhos caem por 1,4 s; o dano vem em quatro pancadas enquanto eles batem
	while _t < 1.4 and _passo >= 0.03:
		_passo -= 0.03
		var a := randf() * TAU
		var r := sqrt(randf()) * raio
		var espinho := _peca(MundoBase.cilindro_mesh(0.2, 0.0, 1.8, 5), Efeitos.material_luz(FUNDO if randf() < 0.6 else GELO, 0.95))
		espinho.position = Vector3(cos(a) * r, 9.0, sin(a) * r)
		var queda := espinho.create_tween()
		queda.tween_property(espinho, "position:y", 0.7, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		queda.tween_interval(0.45)
		queda.tween_property(espinho, "transparency", 1.0, 0.25)
	if _ondas < 4 and _t >= 0.4 + _ondas * 0.3:
		_ondas += 1
		for alvo: Lobo in _lobos():
			combate.acertar(alvo, 8.0, GELO, 0.0)
			alvo.lento = maxf(alvo.lento, 2.5)
			_jogador.foco = minf(1.0, _jogador.foco + 0.02)
		combate.ferir_treino(global_position, raio, -1.0, 8.0)
		Efeitos.explosao(_mundo, global_position + Vector3.UP * 0.2, GELO, 14, 3.0, false)
	if _t >= 2.2:
		queue_free()


func _nevar(delta: float) -> void:
	for floco in _pecas:
		var giro: float = floco.get_meta("giro") + delta * 2.4
		floco.set_meta("giro", giro)
		var r: float = floco.get_meta("raio")
		var y := floco.position.y - delta * 1.8
		floco.position = Vector3(cos(giro) * r, y if y > 0.05 else 3.4, sin(giro) * r)
	if _ondas == 0 or _passo >= 0.5:
		_passo = 0.0
		_ondas += 1
		for alvo: Lobo in _lobos():
			_ferir(alvo, 4.0, GELO)
			alvo.lento = maxf(alvo.lento, 0.9)
			_dentro[alvo] = _dentro.get(alvo, 0.0) + 0.5
			if _dentro[alvo] >= 2.5 and not _atingidos.has(alvo):
				_atingidos[alvo] = true
				alvo.imobilizar(1.8, true, false)
				Efeitos.numero(_mundo, alvo.global_position + Vector3.UP * 1.8, "CONGELADO", Color("#bfeeff"))
		combate.ferir_treino(global_position, raio, -1.0, 4.0)
	if _t >= 5.0:
		queue_free()


func _cair_cometa() -> void:
	var pedra := _pecas[0]
	var parte := minf(1.0, _t / 1.0)
	pedra.position.y = lerpf(12.0, 1.0, parte * parte)
	pedra.rotation.y += 0.12
	if parte < 1.0:
		return
	for alvo: Lobo in _lobos():
		combate.acertar(alvo, 52.0, GELO, 0.0)
		alvo.imobilizar(3.0, true, false)
	combate.ferir_treino(global_position, raio, -1.0, 52.0)
	Efeitos.onda(_mundo, global_position + Vector3.UP * 0.2, Vector3.UP, GELO, raio * 1.15, 0.6)
	Efeitos.explosao(_mundo, global_position + Vector3.UP * 0.7, GELO, 70, 8.0, false)
	Som.no_mundo(_mundo, "explosao", global_position, 0.0)
	if combate is CombateGeada:
		for i in 16:
			var a := TAU * i / 16.0
			var longe := raio * (0.85 if i % 2 == 0 else 0.45)
			(combate as CombateGeada).cristal(global_position + Vector3(cos(a), 0, sin(a)) * longe, randf_range(1.0, 2.4), 0.34, 2.0, i * 0.008)
	_jogador.tremer(0.14)
	queue_free()


func _girar(delta: float) -> void:
	for i in _pecas.size():
		var volta := _pecas[i]
		volta.rotation.y += delta * (9.0 - i)
		volta.position.x = cos(_t * 7.0 + i * 0.9) * 0.14
		volta.position.z = sin(_t * 7.0 + i * 0.9) * 0.14
	if _ondas == 0 or _passo >= 0.2:
		_passo = 0.0
		_ondas += 1
		for alvo: Lobo in _lobos():
			var rumo := global_position - alvo.global_position
			rumo.y = 0.0
			if rumo.length() > 0.7 and alvo.pesado < 0.35 and not alvo is Lobisomem:   # os grandes não são arrastados
				alvo.repelir(rumo.normalized() * minf(7.5, rumo.length() * 5.0))
			if _ondas % 2 == 1:
				_ferir(alvo, 4.0, VENTO)
		if _ondas % 4 == 1:
			combate.ferir_treino(global_position, raio, -1.0, 8.0)
	if _t >= 2.6:
		queue_free()


func _voar(delta: float) -> void:
	var de := global_position
	var passo := direcao * 38.0 * delta
	var q := PhysicsRayQueryParameters3D.create(de, de + passo, Jogador.CAMADA_MUNDO)
	var parede := get_world_3d().direct_space_state.intersect_ray(q)
	global_position = parede.position if not parede.is_empty() else de + passo
	_andou += passo.length()
	for alvo: Lobo in Alvos.perto(_mundo, global_position, 1.35):
		if not _atingidos.has(alvo) and absf(alvo.global_position.y + 0.8 - global_position.y) < 1.7:
			_atingidos[alvo] = true
			combate.acertar(alvo, 22.0, GELO, 0.0)
			alvo.lento = maxf(alvo.lento, 3.0)
			_jogador.foco = minf(1.0, _jogador.foco + 0.05)
	for alvo: Alvo in get_tree().get_nodes_in_group("treino"):
		var plano := alvo.global_position - global_position
		plano.y = 0.0
		if plano.length() < 0.9 and not _atingidos.has(alvo):
			_atingidos[alvo] = true
			alvo.receber_flecha(22.0 * _jogador.multiplicador_dano(), global_position)
	# perto do chão ela nivela e segue reta, pra atravessar a fila
	if direcao.y < 0.0 and global_position.y <= Relevo.altura(global_position.x, global_position.z) + 0.9:
		direcao = Vector3(direcao.x, 0.0, direcao.z).normalized()
		quaternion = Quaternion(Vector3.UP, direcao)
	if _andou >= 34.0 or not parede.is_empty():
		Efeitos.explosao(_mundo, global_position, GELO, 18, 3.0, false)
		queue_free()
