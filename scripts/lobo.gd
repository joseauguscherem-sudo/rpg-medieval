class_name Lobo
extends CharacterBody3D
## Lobo da floresta. Cada um tem seu nível (3 a 10), que define vida, dano e XP.
## Caçam em matilha: cercam, poucos atacam por vez e recuam depois.
## Habilidades (sempre com aviso e barra de carga antes):
##   nível 4+  ARRANHÃO com impulso (linha vermelha no chão)
##   nível 8+  SALTO esmagador (círculo vermelho onde vai cair)
##   alfa      UIVO que fortalece a matilha

enum Estado { DORMINDO, VAGANDO, UIVANDO, CACANDO, ARMANDO, BOTE, RECUANDO, VOLTANDO, CARREGANDO, GARRA, SALTO, MORTO }

const NIVEL_DA_GARRA := 4
const NIVEL_DO_SANGRAMENTO := 6
const NIVEL_DO_SALTO := 8
const COR_RISCO := Color(1.0, 0.42, 0.12, 0.45)
const COR_RISCO_TRAVADO := Color(1.0, 0.86, 0.55, 0.95)
const VEL_CERCO := 3.8
const VEL_BOTE := 11.0
const VEL_PASSEIO := 1.4
const ACELERACAO := 28.0
const RAIO_CERCO := 5.0
const DIST_BOTE := 3.4
const AVISO := 0.45
const DURACAO_BOTE := 0.34
const RECUO := 0.7
const ATACANTES_POR_VEZ := 2
const LIMITE_SUL := -57.0
const DIST_DORMIR_IA := 80.0
const TEMPO_CARCACA := 12.0
const DIRECOES := ["north", "north-east", "east", "south-east", "south", "south-west", "west", "north-west"]
const PASTA := "res://assets/2d/lobo/"
const METROS_POR_PIXEL := 0.022
## Pixels do centro do desenho até as patas.
const PATAS_ABAIXO_DO_CENTRO := 21.0
const ANIMACOES := ["correr", "andar", "parado"]

var jogador: Jogador
var nivel := 3
## O líder: maior, mais forte e sabe uivar.
var alfa := false
## Mesmo número = mesma matilha. 0 = sozinho.
var matilha := 0
var dorme := false
var percepcao := 15.0
var casa := Vector3.ZERO
var toca := Vector3(0, 0, -143)
var renasce_em := 40.0
var vida := 33.0
var vida_max := 33.0
var dano := 7.0
var vel_caca := 6.7
var estado := Estado.VAGANDO
## Segundos restantes do uivo do alfa (mais rápido e mais forte).
var furia := 0.0

var _escala := 1.0
var _cor := Color(1, 1, 1)
var _sprite: Sprite3D
var _sombra: MeshInstance3D
var _col: CollisionShape3D
var _acerto: Acerto
var _acerto_col: CollisionShape3D
var _carcaca: Node3D
var _flechas: Array[Node3D] = []
var _barra_fundo: MeshInstance3D
var _barra: MeshInstance3D
var _etiqueta: Label3D
## Aviso de habilidade: anel nas patas que fecha, energia juntando e rastro no chão.
var _anel: MeshInstance3D
var _energia: CPUParticles3D
var _rastros: Array[MeshInstance3D] = []
var _alvo_anel: MeshInstance3D
var _alvo_anel_dentro: MeshInstance3D
var _t_fantasma := 0.0
## Onde ele pode renascer (vazio = renasce em casa). Preenchido por Ninhos.
var area := Rect2()
var floresta: Floresta
var _texturas := {}
var _animacoes := {}
var _destino := Vector3.ZERO
var _espera := 0.0
var _t := 0.0
var _folga := 0.0
var _dir_bote := Vector3.ZERO
var _mordeu := false
var _atordoado := 0.0
var _t_morto := 0.0
var _distancia := 0.0
var _rumo := 0.0
var _rumo_visto := 0.0
var _setor := 4
var _sentido := 1.0
var _angulo_cerco := 0.0
# habilidades
var _habilidade := ""
var _duracao_carga := 1.0
var _recarga_garra := 3.0
var _recarga_salto := 5.0
var _recarga_uivo := 6.0
var _alvo_salto := Vector3.ZERO
var _origem_salto := Vector3.ZERO


## Números do lobo conforme o nível.
static func vida_do_nivel(n: int, lider: bool) -> float:
	return (15.0 + 6.0 * n) * (1.5 if lider else 1.0)


static func dano_do_nivel(n: int, lider: bool) -> float:
	return (3.0 + 1.4 * n) * (1.1 if lider else 1.0)


static func xp_do_nivel(n: int, lider: bool) -> int:
	return roundi((8.0 + 6.0 * n) * (1.5 if lider else 1.0) * randf_range(0.85, 1.2))


func _ready() -> void:
	vida_max = vida_do_nivel(nivel, alfa)
	vida = vida_max
	dano = dano_do_nivel(nivel, alfa)
	vel_caca = 6.4 + 0.1 * nivel
	_escala = 1.4 if alfa else 0.96 + 0.03 * nivel
	_cor = Color(0.8, 0.72, 0.95) if alfa else Color(1, 1, 1).darkened(clampf((nivel - 3) * 0.025, 0.0, 0.2))
	collision_layer = Jogador.CAMADA_INIMIGOS
	collision_mask = Jogador.CAMADA_MUNDO | Jogador.CAMADA_VEGETACAO | Jogador.CAMADA_INIMIGOS
	add_to_group("lobos")
	casa = position
	_destino = casa
	_angulo_cerco = randf() * TAU
	_sentido = 1.0 if randf() < 0.5 else -1.0
	_rumo = randf() * TAU
	_rumo_visto = _rumo

	_col = CollisionShape3D.new()
	var forma := SphereShape3D.new()
	forma.radius = 0.5 * _escala
	_col.shape = forma
	_col.position = Vector3(0, forma.radius, 0)
	add_child(_col)

	_carcaca = Node3D.new()
	add_child(_carcaca)
	_acerto = Acerto.new()
	_acerto.dono = self
	_acerto.collision_layer = Acerto.CAMADA
	_acerto.collision_mask = 0
	_acerto.monitoring = false
	_acerto_col = CollisionShape3D.new()
	var capsula := CapsuleShape3D.new()
	capsula.radius = 0.45 * _escala
	capsula.height = 1.55 * _escala
	_acerto_col.shape = capsula
	_acerto_col.position = Vector3(0, 0.55 * _escala, 0)
	_acerto_col.rotation.x = PI / 2.0
	_acerto.add_child(_acerto_col)
	_carcaca.add_child(_acerto)

	for d in DIRECOES:
		_texturas[d] = load(PASTA + d + ".png")
	for nome in ANIMACOES:
		_animacoes[nome] = {}
		for d in DIRECOES:
			var quadros: Array[Texture2D] = []
			while ResourceLoader.exists("%s%s/%s/frame_%03d.png" % [PASTA, nome, d, quadros.size()]):
				quadros.append(load("%s%s/%s/frame_%03d.png" % [PASTA, nome, d, quadros.size()]))
			if not quadros.is_empty():
				_animacoes[nome][d] = quadros

	# preso pelas patas e sempre de frente pra câmera, com sombra redonda embaixo
	_sprite = Sprite3D.new()
	_sprite.texture = _texturas["south"]
	_sprite.pixel_size = METROS_POR_PIXEL * _escala
	_sprite.offset = Vector2(0, PATAS_ABAIXO_DO_CENTRO)
	_sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	_sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_sprite.visibility_range_end = 90.0
	_sprite.modulate = _cor
	add_child(_sprite)
	_sombra = Sombra.nova(0.75 * _escala)
	_sombra.top_level = true
	_sombra.visibility_range_end = 70.0
	add_child(_sombra)

	# vida e nível só aparecem depois de levar dano
	var alto := 1.3 * _escala + 0.08
	_barra_fundo = _quadro_barra(Color(0, 0, 0, 0.55), 0, alto, 0.06)
	_barra = _quadro_barra(Color(0.85, 0.16, 0.14) if not alfa else Color(0.72, 0.22, 0.88), 1, alto, 0.06)
	_etiqueta = _texto(Vector3(0, alto + 0.17, 0), 19)
	_etiqueta.text = ("Alfa " if alfa else "") + "Nv %d" % nivel
	_mostrar_barra(false)
	_etiqueta.visible = false

	_anel = Efeitos.anel(1.0, 0.07, Color(1.0, 0.55, 0.12), 0.85)
	_anel.top_level = true
	add_child(_anel)
	_energia = Efeitos.particulas(Color(1.0, 0.6, 0.15), 24, 1.0 * _escala, 0.05, 0.07)
	_energia.local_coords = true
	_energia.gravity = Vector3.ZERO
	_energia.radial_accel_min = -6.0
	_energia.radial_accel_max = -4.0
	_energia.position = Vector3(0, 0.6 * _escala, 0)
	_energia.emitting = false
	add_child(_energia)
	var tinta := Efeitos.material_luz(COR_RISCO, COR_RISCO.a)
	for i in 3:                       # três arranhões no caminho do golpe
		var risco := MeshInstance3D.new()
		risco.mesh = Efeitos.risco_mesh(0.13, (i - 1) * 0.05)
		risco.material_override = tinta
		risco.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		risco.top_level = true
		add_child(risco)
		_rastros.append(risco)
	_alvo_anel = Efeitos.anel(2.3, 0.045, Color(1.0, 0.45, 0.1), 0.6)
	_alvo_anel_dentro = Efeitos.anel(2.3, 0.03, Color(1.0, 0.85, 0.4), 0.75)
	for a in [_alvo_anel, _alvo_anel_dentro]:
		a.top_level = true
		add_child(a)
	_esconder_aviso()

	if dorme:
		estado = Estado.DORMINDO


func _quadro_barra(cor: Color, prioridade: int, altura: float, espessura: float) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(0.9 * _escala, espessura)
	m.mesh = q
	m.position = Vector3(0, altura, 0)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = cor
	mat.no_depth_test = true
	mat.render_priority = prioridade
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	return m


func _texto(onde: Vector3, tamanho: int) -> Label3D:
	var l := Label3D.new()
	l.font_size = tamanho
	l.outline_size = 8
	l.fixed_size = true          # mesmo tamanho na tela, de perto ou de longe
	l.pixel_size = 0.0009
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.position = onde
	add_child(l)
	return l


func _encher(quad: MeshInstance3D, fracao: float) -> void:
	var largura := 0.9 * _escala
	var q := quad.mesh as QuadMesh
	q.size.x = maxf(0.001, largura * fracao)
	q.center_offset.x = -largura * 0.5 * (1.0 - fracao)


func _mostrar_barra(ver: bool) -> void:
	_barra_fundo.visible = ver
	_barra.visible = ver
	if ver:
		_encher(_barra, clampf(vida / vida_max, 0.0, 1.0))


func _esconder_aviso() -> void:
	_anel.visible = false
	_energia.emitting = false
	_alvo_anel.visible = false
	_alvo_anel_dentro.visible = false
	for r in _rastros:
		r.visible = false


func _mudar(novo: Estado) -> void:
	estado = novo
	_t = 0.0


func _vivo() -> bool:
	return estado != Estado.MORTO


func _em_caca() -> bool:
	return estado in [Estado.UIVANDO, Estado.CACANDO, Estado.ARMANDO, Estado.BOTE, Estado.RECUANDO,
		Estado.CARREGANDO, Estado.GARRA, Estado.SALTO]


## Está num golpe? (o uivo não é golpe: não ocupa a vez de ninguém)
func _atacando() -> bool:
	if estado == Estado.CARREGANDO:
		return _habilidade != "uivo"
	return estado in [Estado.ARMANDO, Estado.BOTE, Estado.GARRA, Estado.SALTO]


func _companheiros() -> Array:
	if matilha == 0:
		return []
	return get_tree().get_nodes_in_group("lobos").filter(
		func(o): return o != self and o.matilha == matilha and o._vivo())


# ---------------------------------------------------------------- dano e morte

func receber_flecha(quanto: float, ponto: Vector3) -> void:
	if not _vivo():
		return
	vida -= quanto
	# a flechada atrasa o lobo, mas não interrompe habilidade já preparada
	_atordoado = 0.08 if alfa else 0.2
	Efeitos.numero(get_parent(), ponto + Vector3(0, 0.3, 0), str(roundi(quanto)), Color(1.0, 0.9, 0.35))
	Som.no_mundo(get_parent(), "acerto", ponto, 2.0)
	if vida <= 0.0:
		_morrer()
		return
	alertar()


func prender_flecha(flecha: Node3D) -> void:
	flecha.reparent(_carcaca, true)
	_flechas.append(flecha)
	while _flechas.size() > 8:
		var velha: Node3D = _flechas.pop_front()
		if is_instance_valid(velha):
			velha.queue_free()


func alertar(uivar := true) -> void:
	if not _vivo() or _em_caca():
		return
	if uivar and not _companheiros().is_empty():
		_mudar(Estado.UIVANDO)
		Efeitos.numero(get_parent(), global_position + Vector3(0, 2.1, 0), "AUUUU!", Color(1.0, 0.55, 0.4))
		Som.no_mundo(get_parent(), "uivo", global_position + Vector3.UP, 4.0, 0.08, 70.0)
	else:
		_mudar(Estado.CACANDO)
		if uivar:
			Som.no_mundo(get_parent(), "rosnado", global_position + Vector3.UP, 2.0)
	_folga = randf_range(0.2, 1.2)
	for outro in _companheiros():
		outro.alertar(false)


func _morrer() -> void:
	_mudar(Estado.MORTO)
	_t_morto = 0.0
	furia = 0.0
	_col.set_deferred("disabled", true)
	_acerto_col.set_deferred("disabled", true)
	_mostrar_barra(false)
	_etiqueta.visible = false
	_esconder_aviso()
	velocity = Vector3.ZERO
	var ganho := jogador.ganhar_xp(xp_do_nivel(nivel, alfa), nivel)
	Efeitos.numero(get_parent(), global_position + Vector3(0, 1.6, 0), "+%d XP" % ganho, Color(0.5, 0.85, 1.0))
	Som.no_mundo(get_parent(), "lobo_morre", global_position + Vector3.UP, 2.0)
	var camera := get_viewport().get_camera_3d()
	_sprite.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	_sprite.modulate = _cor.darkened(0.25)
	if camera:
		var d := camera.global_position - global_position
		_sprite.rotation.y = atan2(d.x, d.z)
	var t := create_tween().set_parallel()
	t.tween_property(_sprite, "rotation:z", PI / 2.0 * _sentido, 0.45).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	t.tween_property(_sprite, "position:y", 0.3 * _escala, 0.45).set_ease(Tween.EASE_IN)
	for f in _flechas:
		if is_instance_valid(f):
			t.tween_property(f, "position:y", f.position.y * 0.35, 0.45)


func _renascer(onde: Vector3) -> void:
	position = onde
	vida = vida_max
	_col.disabled = false
	_acerto_col.disabled = false
	_sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_sprite.rotation = Vector3.ZERO
	_sprite.position = Vector3.ZERO
	_sprite.modulate = _cor
	_sprite.visible = true
	_sombra.visible = true
	_recarga_garra = 3.0
	_recarga_salto = 5.0
	_recarga_uivo = 6.0
	_mudar(Estado.DORMINDO if dorme and onde == casa else Estado.VAGANDO)
	_destino = casa


func _limpar_flechas() -> void:
	for f in _flechas:
		if is_instance_valid(f):
			f.queue_free()
	_flechas.clear()


func _processar_morte(delta: float) -> void:
	_t_morto += delta
	var sumindo := clampf((TEMPO_CARCACA - _t_morto) / 2.0, 0.0, 1.0)
	if _t_morto > TEMPO_CARCACA - 2.0:
		_sprite.modulate.a = sumindo
		for f in _flechas:
			if is_instance_valid(f):
				f.scale = Vector3.ONE * maxf(0.05, sumindo)
	if _t_morto >= TEMPO_CARCACA and _sprite.visible:
		_sprite.visible = false
		_sombra.visible = false
		_limpar_flechas()
	if _t_morto < renasce_em:
		return
	if area.has_area():
		# nasce em outro canto da floresta (perto da matilha, se ela ainda vive)
		var onde := Vector3.INF
		var vivos := _companheiros()
		if not vivos.is_empty() and vivos[0].global_position.distance_to(jogador.global_position) > 28.0:
			onde = Ninhos.ponto_perto(vivos[0].global_position, floresta)
		else:
			onde = Ninhos.ponto_livre(area, floresta, jogador.global_position, 30.0)
		_limpar_flechas()
		casa = onde
		_renascer(onde)
	elif jogador.global_position.distance_to(casa) > 18.0:
		_limpar_flechas()
		_renascer(casa)
	elif _t_morto > renasce_em + 20.0:
		_limpar_flechas()
		_renascer(toca)


# ---------------------------------------------------------------- cabeça do lobo

func _physics_process(delta: float) -> void:
	if estado == Estado.MORTO:
		_processar_morte(delta)
		return
	var para := jogador.global_position - global_position
	var plano := Vector3(para.x, 0, para.z)
	var distancia := plano.length()
	if distancia > DIST_DORMIR_IA:
		return

	var presa := not jogador.morto and jogador.global_position.z < LIMITE_SUL
	var desejada := Vector3.ZERO
	_atordoado = maxf(0.0, _atordoado - delta)
	_folga = maxf(0.0, _folga - delta)
	furia = maxf(0.0, furia - delta)
	_recarga_garra = maxf(0.0, _recarga_garra - delta)
	_recarga_salto = maxf(0.0, _recarga_salto - delta)
	_recarga_uivo = maxf(0.0, _recarga_uivo - delta)
	_t += delta
	if _em_caca():
		jogador.marcar_combate()
		if (not presa or distancia > 45.0) and not estado in [Estado.BOTE, Estado.GARRA, Estado.SALTO]:
			_cancelar_habilidade()
			_mudar(Estado.VOLTANDO)

	match estado:
		Estado.DORMINDO:
			if presa and distancia < percepcao * 0.5:
				alertar()
		Estado.VAGANDO:
			if presa and distancia < percepcao:
				alertar()
			else:
				_espera -= delta
				var falta := Vector3(_destino.x - global_position.x, 0, _destino.z - global_position.z)
				if falta.length() > 0.6 and _espera <= 0.0:
					desejada = falta.normalized() * VEL_PASSEIO
					if get_slide_collision_count() > 1:
						_destino = casa
				elif _espera <= 0.0:
					_espera = randf_range(1.5, 4.0)
					_destino = casa + Vector3(randf_range(-5, 5), 0, randf_range(-5, 5))
		Estado.UIVANDO:
			if _t > 0.7:
				_mudar(Estado.CACANDO)
		Estado.CACANDO:
			desejada = _cacar(delta, plano, distancia)
		Estado.ARMANDO:
			if _atordoado > 0.0:
				_t -= delta
			if _t >= AVISO:
				_dir_bote = plano.normalized()
				_mordeu = false
				_mudar(Estado.BOTE)
				Som.no_mundo(get_parent(), "mordida", global_position + Vector3.UP, 0.0)
		Estado.BOTE:
			desejada = _dir_bote * VEL_BOTE
			if not _mordeu and distancia < 1.25 * _escala and absf(para.y) < 0.8:
				_mordeu = true
				if not jogador.invulneravel:
					Efeitos.mordida(get_parent(), jogador.global_position + Vector3(0, 1.0, 0), _dir_bote)
					jogador.receber_dano(_dano_atual())
					if nivel >= NIVEL_DO_SANGRAMENTO:
						jogador.sangrar(_dano_atual() * 0.6, 3.0)
			if _t >= DURACAO_BOTE or (_mordeu and distancia < 1.0):
				_mudar(Estado.RECUANDO)
		Estado.CARREGANDO:
			_carregar_habilidade(plano)
		Estado.GARRA:
			desejada = _dir_bote * 17.0
			_t_fantasma -= delta
			if _t_fantasma <= 0.0:
				_t_fantasma = 0.05
				Efeitos.fantasma(get_parent(), _sprite, Color(1.0, 0.55, 0.2))
			if not _mordeu and distancia < 1.5 * _escala and absf(para.y) < 0.9:
				_mordeu = true
				Efeitos.golpe_de_garra(get_parent(), jogador.global_position + Vector3(0, 1.05, 0), _dir_bote)
				if not jogador.invulneravel:
					jogador.receber_dano(_dano_atual() * 1.6)
					if nivel >= NIVEL_DO_SANGRAMENTO:
						jogador.sangrar(_dano_atual() * 0.8, 3.0)
			if _t >= 0.36:
				_folga = randf_range(1.0, 2.0)
				_mudar(Estado.RECUANDO)
		Estado.SALTO:
			var fase := clampf(_t / 0.55, 0.0, 1.0)
			var alvo := _origem_salto.lerp(_alvo_salto, fase)
			desejada = (alvo - global_position) / maxf(delta, 0.001)
			desejada.y = 0.0
			desejada = desejada.limit_length(30.0)
			if fase >= 1.0:
				_pousar()
		Estado.RECUANDO:
			desejada = -plano.normalized() * VEL_CERCO
			if _t >= RECUO:
				_folga = maxf(_folga, randf_range(0.8, 1.8) if not alfa else randf_range(0.5, 1.2))
				_mudar(Estado.CACANDO)
		Estado.VOLTANDO:
			var volta := Vector3(casa.x - global_position.x, 0, casa.z - global_position.z)
			if presa and distancia < percepcao and volta.length() < 30.0:
				alertar(false)
			elif volta.length() < 1.2:
				vida = vida_max
				_mudar(Estado.DORMINDO if dorme else Estado.VAGANDO)
			else:
				desejada = volta.normalized() * vel_caca * 0.55

	if _atordoado > 0.0 and not estado in [Estado.BOTE, Estado.GARRA, Estado.SALTO]:
		desejada *= 0.3

	# acelera e freia aos poucos (sem movimento "travado"); nos golpes é seco
	if estado in [Estado.BOTE, Estado.GARRA, Estado.SALTO]:
		velocity.x = desejada.x
		velocity.z = desejada.z
	else:
		velocity.x = move_toward(velocity.x, desejada.x, ACELERACAO * delta)
		velocity.z = move_toward(velocity.z, desejada.z, ACELERACAO * delta)
	velocity.y = 0.0 if is_on_floor() else velocity.y - Jogador.GRAVIDADE * delta
	move_and_slide()
	if global_position.z > LIMITE_SUL:
		global_position.z = LIMITE_SUL

	var rapidez := Vector2(velocity.x, velocity.z).length()
	if estado in [Estado.CARREGANDO, Estado.GARRA, Estado.SALTO]:
		_rumo = atan2(-_dir_bote.x, -_dir_bote.z) if _dir_bote.length() > 0.1 else _rumo
	elif estado in [Estado.ARMANDO, Estado.UIVANDO, Estado.RECUANDO]:
		_rumo = atan2(-plano.x, -plano.z)
	elif rapidez > 0.4:
		_rumo = atan2(-velocity.x, -velocity.z)
	elif estado == Estado.CACANDO:
		_rumo = atan2(-plano.x, -plano.z)
	_rumo_visto = lerp_angle(_rumo_visto, _rumo, minf(1.0, 12.0 * delta))     # vira suave
	_carcaca.rotation.y = _rumo_visto
	_atualizar_desenho(delta, rapidez, distancia)


func _dano_atual() -> float:
	return dano * (1.25 if furia > 0.0 else 1.0)


## Cerca a presa; quando abre vaga, ataca (habilidade se der, senão mordida).
func _cacar(delta: float, plano: Vector3, distancia: float) -> Vector3:
	var companheiros := _companheiros()
	var atacando := companheiros.filter(func(o): return o._atacando()).size()
	var rapidez := vel_caca * (1.3 if furia > 0.0 else 1.0)
	var vez := _folga <= 0.0 and atacando < ATACANTES_POR_VEZ

	if alfa and _recarga_uivo <= 0.0 and not companheiros.is_empty() and distancia < 20.0:
		_preparar("uivo", 1.2, plano)
		return Vector3.ZERO
	if vez and absf(jogador.global_position.y - global_position.y) < 1.5:
		if nivel >= NIVEL_DO_SALTO and _recarga_salto <= 0.0 and distancia > 4.5 and distancia < 11.0:
			_preparar("salto", 1.1, plano)
			return Vector3.ZERO
		if nivel >= NIVEL_DA_GARRA and _recarga_garra <= 0.0 and distancia > 3.0 and distancia < 7.5:
			_preparar("garra", 1.0, plano)
			return Vector3.ZERO
		if distancia <= DIST_BOTE:
			_mudar(Estado.ARMANDO)
			return Vector3.ZERO
		return plano.normalized() * rapidez
	if vez:
		return plano.normalized() * rapidez
	if distancia > RAIO_CERCO + 3.0:
		return plano.normalized() * rapidez

	# esperando a vez: roda em volta, cada um no seu lado
	if matilha != 0:
		var meu := atan2(-plano.z, -plano.x)
		for outro in companheiros:
			var dele := atan2(outro.global_position.z - jogador.global_position.z, outro.global_position.x - jogador.global_position.x)
			var d := wrapf(meu - dele, -PI, PI)
			if absf(d) < 1.0 and absf(d) > 0.05:
				_sentido = signf(d)
		_angulo_cerco = meu + _sentido * 0.7
	else:
		_angulo_cerco += _sentido * 0.8 * delta
	var alvo := jogador.global_position + Vector3(cos(_angulo_cerco), 0, sin(_angulo_cerco)) * RAIO_CERCO
	var falta := Vector3(alvo.x - global_position.x, 0, alvo.z - global_position.z)
	if falta.length() < 0.5:
		return Vector3.ZERO
	return falta.normalized() * VEL_CERCO * clampf(falta.length() / 1.5, 0.4, 1.0)


# ---------------------------------------------------------------- habilidades

func _preparar(nome: String, duracao: float, plano: Vector3) -> void:
	_habilidade = nome
	_duracao_carga = duracao
	_dir_bote = plano.normalized()
	_alvo_salto = jogador.global_position
	_mudar(Estado.CARREGANDO)
	Som.no_mundo(get_parent(), "rosnado" if nome != "uivo" else "uivo", global_position + Vector3.UP, 4.0, 0.1, 60.0)


## Enche a barra; a mira do golpe trava nos últimos 0,35 s (dá pra desviar).
func _carregar_habilidade(plano: Vector3) -> void:
	var fracao := _t / _duracao_carga
	var travado := _t > _duracao_carga - 0.35
	if not travado:
		_dir_bote = plano.normalized()
		_alvo_salto = Vector3(jogador.global_position.x, global_position.y, jogador.global_position.z)
	if _t >= _duracao_carga:
		_soltar_habilidade()
		return

	# o anel nas patas fecha enquanto ele carrega: é o tempo que você tem
	_anel.visible = true
	_anel.global_position = Vector3(global_position.x, 0.09, global_position.z)
	_anel.scale = Vector3.ONE * lerpf(2.2, 0.65, fracao) * _escala
	_energia.emitting = true
	if _habilidade == "garra":
		var lado := _dir_bote.cross(Vector3.UP).normalized()
		var comprimento := 5.4 * clampf(fracao * 1.4, 0.05, 1.0)
		var tinta := _rastros[0].material_override as StandardMaterial3D
		tinta.albedo_color = COR_RISCO_TRAVADO if travado else COR_RISCO     # clareou: desvia
		for i in 3:
			var inicio := global_position + _dir_bote * 0.9 + lado * (i - 1) * 0.36
			var r := _rastros[i]
			r.visible = true
			r.global_transform = Transform3D(Basis.looking_at(_dir_bote, Vector3.UP), Vector3(inicio.x, 0.08, inicio.z))
			r.scale = Vector3(1.0, 1.0, comprimento * (0.82 if i != 1 else 1.0))
	elif _habilidade == "salto":
		# dois anéis no ponto de queda: o de dentro fecha até o centro
		var onde := Vector3(_alvo_salto.x, 0.09, _alvo_salto.z)
		_alvo_anel.visible = true
		_alvo_anel.global_position = onde
		_alvo_anel_dentro.visible = true
		_alvo_anel_dentro.global_position = onde
		_alvo_anel_dentro.scale = Vector3.ONE * maxf(0.08, 1.0 - fracao)


func _soltar_habilidade() -> void:
	_esconder_aviso()
	_mordeu = false
	match _habilidade:
		"garra":
			_recarga_garra = randf_range(7.0, 9.0)
			_mudar(Estado.GARRA)
			Som.no_mundo(get_parent(), "garra", global_position + Vector3.UP, 4.0)
		"salto":
			_recarga_salto = randf_range(9.0, 12.0)
			_origem_salto = global_position
			_mudar(Estado.SALTO)
			Som.no_mundo(get_parent(), "dash", global_position + Vector3.UP, 4.0)
		"uivo":
			_recarga_uivo = randf_range(16.0, 20.0)
			furia = 8.0
			for outro in _companheiros():
				outro.furia = 8.0
				Efeitos.onda(get_parent(), outro.global_position + Vector3(0, 0.1, 0), Vector3.UP, Color(1.0, 0.3, 0.2), 1.8, 0.5)
			Efeitos.onda(get_parent(), global_position + Vector3(0, 0.15, 0), Vector3.UP, Color(1.0, 0.3, 0.2), 7.0, 0.8)
			Efeitos.numero(get_parent(), global_position + Vector3(0, 2.4, 0), "MATILHA ENFURECIDA!", Color(1.0, 0.4, 0.3))
			_mudar(Estado.CACANDO)
	_habilidade = ""


func _cancelar_habilidade() -> void:
	_habilidade = ""
	_esconder_aviso()


func _pousar() -> void:
	var longe := Vector2(jogador.global_position.x - global_position.x, jogador.global_position.z - global_position.z).length()
	if longe < 2.3 and jogador.global_position.y < 0.8:
		jogador.receber_dano(_dano_atual() * 1.8)
	jogador.tremer(clampf(0.1 - longe * 0.01, 0.0, 0.1))
	Efeitos.onda(get_parent(), Vector3(global_position.x, 0.1, global_position.z), Vector3.UP, Color(0.85, 0.7, 0.5), 2.6, 0.4)
	Efeitos.explosao(get_parent(), global_position + Vector3(0, 0.2, 0), Color(0.5, 0.38, 0.22), 26, 4.0, false)
	Som.no_mundo(get_parent(), "explosao", global_position, -4.0)
	_folga = randf_range(1.2, 2.2)
	_mudar(Estado.RECUANDO)


# ---------------------------------------------------------------- desenho

## Cor do nível comparado ao seu.
static func cor_do_nivel(diferenca: int) -> Color:
	if diferenca >= 100:
		return Color(0.08, 0.06, 0.08)      # preto
	if diferenca >= 15:
		return Color(1.0, 0.18, 0.15)       # vermelho
	if diferenca >= 10:
		return Color(1.0, 0.45, 0.08)       # laranja
	if diferenca >= 3:
		return Color(1.0, 0.76, 0.2)        # laranja amarelado
	if diferenca >= -2:
		return Color(0.45, 0.95, 0.35)      # verde
	return Color(0.68, 0.68, 0.68)          # cinza: bem mais fraco que você

func _quadros(nome: String, direcao: String) -> Array:
	var tentativas := [direcao]
	tentativas.append_array(Jogador.VIZINHAS[direcao])
	for d in tentativas:
		if _animacoes[nome].has(d):
			return [_animacoes[nome][d], false]
		var oposta: String = Jogador.ESPELHOS.get(d, "")
		if _animacoes[nome].has(oposta):
			return [_animacoes[nome][oposta], true]
	return []


func _atualizar_desenho(delta: float, rapidez: float, distancia: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera:
		var da_camera := global_position - camera.global_position
		var angulo_visao := atan2(-da_camera.x, -da_camera.z)
		var relativo := wrapf(_rumo_visto - angulo_visao, -PI, PI)
		# só troca de desenho com folga, pra não piscar entre duas direções
		if absf(wrapf(relativo + _setor * PI / 4.0, -PI, PI)) > deg_to_rad(29.0):
			_setor = wrapi(roundi(-relativo / (PI / 4.0)), 0, 8)
	var direcao: String = DIRECOES[_setor]

	var nome := "parado"
	if rapidez > 3.0:
		nome = "correr"
	elif rapidez > 0.25:
		nome = "andar" if not _animacoes["andar"].is_empty() else "correr"
	if estado == Estado.ARMANDO or estado == Estado.CARREGANDO:
		nome = "parado"
	_distancia += rapidez * delta if nome != "parado" else delta

	var textura: Texture2D = _texturas[direcao]
	var espelhado := false
	var animado := false
	var escolha := _quadros(nome, direcao)
	if not escolha.is_empty() and estado != Estado.DORMINDO:
		var quadros: Array = escolha[0]
		espelhado = escolha[1]
		animado = true
		var passo := 0.34 if nome == "correr" else (0.2 if nome == "andar" else 0.16)
		textura = quadros[int(_distancia / passo) % quadros.size()]
	_sprite.texture = textura
	_sprite.flip_h = espelhado
	_sombra.global_position = Vector3(global_position.x, 0.06, global_position.z)

	var altura := 0.0           # acima do chão (o desenho já se apoia nas patas)
	var cor := _cor
	var escala := Vector3.ONE
	var tremor := Vector3.ZERO
	if estado == Estado.DORMINDO:
		escala.y = 0.62 + sin(_distancia * 1.6) * 0.025
		cor = _cor.darkened(0.2)
	elif estado == Estado.ARMANDO:
		escala = Vector3(1.08, 0.8, 1.0)
		cor = Color(1.0, 0.5, 0.4)
	elif estado == Estado.CARREGANDO:
		var f := clampf(_t / _duracao_carga, 0.0, 1.0)
		if _habilidade == "uivo":
			escala.y = 1.0 + 0.16 * f
		else:
			escala = Vector3(1.0 + 0.12 * f, 1.0 - 0.22 * f, 1.0)     # vai se encolhendo
		tremor = Vector3(randf_range(-0.03, 0.03), 0, randf_range(-0.03, 0.03)) * f
		cor = _cor.lerp(Color(1.0, 0.45, 0.3), f * (0.6 + 0.4 * absf(sin(_t * 14.0))))
	elif estado == Estado.GARRA:
		escala = Vector3(1.18, 0.9, 1.0)
		cor = Color(1.0, 0.7, 0.6)
	elif estado == Estado.BOTE:
		altura += sin(clampf(_t / DURACAO_BOTE, 0.0, 1.0) * PI) * 0.55
		escala = Vector3(1.12, 0.94, 1.0)
	elif estado == Estado.SALTO:
		altura += sin(clampf(_t / 0.55, 0.0, 1.0) * PI) * 2.2
	elif estado == Estado.UIVANDO:
		escala.y = 1.14
	elif nome == "parado" and not animado:
		escala.y = 1.0 + sin(_distancia * 2.4) * 0.028            # respira
	elif nome != "parado":
		altura += absf(sin(_distancia * 3.4)) * (0.07 if nome == "correr" else 0.025)
	if furia > 0.0 and estado != Estado.CARREGANDO:
		cor = cor.lerp(Color(1.0, 0.45, 0.35), 0.35 + 0.15 * sin(furia * 9.0))
	if _atordoado > 0.1:
		cor = Color(1.0, 0.4, 0.4)
	_sprite.position = Vector3(0, altura, 0) + tremor
	_sprite.scale = escala
	_sprite.modulate = cor

	var machucado := vida < vida_max and distancia <= jogador.classe.visao * 4.0
	_mostrar_barra(machucado)
	_etiqueta.visible = machucado
	_etiqueta.modulate = cor_do_nivel(nivel - jogador.nivel)
