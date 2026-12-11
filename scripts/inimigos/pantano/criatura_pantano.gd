class_name CriaturaPantano
extends Lobo
## Reaproveita vida, colisão, enraizamento e recompensa do inimigo básico.

const NOMES := ["Sapo Bocarra", "Gosma Ácida", "Raiz Andante", "Luz Afogada"]
const ATAQUES := ["Salto esmagador", "Poça corrosiva", "Raízes do brejo", "Explosão espectral"]
const CORES := [Color("#d2b365"), Color("#9cda65"), Color("#d08961"), Color("#7bdaf1")]
const ALCANCE := [6.0, 8.0, 5.6, 7.0]
const RAIOS := [2.1, 2.45, 3.0, 3.8]
const CARGA := [0.72, 0.80, 1.05, 1.25]

var especie := 0
var _alvo := Vector3.ZERO
var _salto := Vector3.ZERO
var _marca_ataque: MeshInstance3D
var _recarga := 0.4
var _poca_tempo := 0.0
var _poca_tick := 0.0


func _ready() -> void:
	super()
	toca = casa
	remove_from_group("lobos")
	_perfil_do_corpo()
	_marca_ataque = Efeitos.anel(RAIOS[especie], 0.10, CORES[especie], 0.91)
	_marca_ataque.top_level = true
	add_child(_marca_ataque)
	_marca_ataque.hide()


func _perfil_do_corpo() -> void:
	if especie == 2 or especie == 3:
		var forma := _acerto_col.shape as CapsuleShape3D
		forma.height = 1.9
		_acerto_col.position.y = 1.0
		_acerto_col.rotation.x = 0.0
	_etiqueta.position.y = 2.25


func _nome_exibido() -> String:
	return "%s · Nv %d" % [NOMES[especie], nivel]


func _criar_modelo() -> Lobo3D:
	var corpo := ModeloPantano.new()
	corpo.especie = especie
	return corpo


func alertar(_uivar := true) -> void:
	if _vivo() and not _em_caca():
		_mudar(Estado.CACANDO)


func _morrer() -> void:
	super()
	_marca_ataque.hide()
	_poca_tempo = 0.0


func _physics_process(delta: float) -> void:
	if not _vivo():
		_processar_morte(delta)
		return
	_processar_estados(delta)
	if not _vivo():
		return
	_poca(delta)
	var para := jogador.global_position - global_position
	var plano := Vector3(para.x, 0, para.z)
	var distancia := plano.length()
	if distancia > DIST_DORMIR_IA:
		_cancelar_golpe()
		return
	var perto_de_casa := jogador.global_position.distance_to(casa) < 23.0
	var pode_cacar := perto_de_casa and not jogador.morto and distancia < 20.0
	_recarga = maxf(0.0, _recarga - delta)
	_t += delta
	var mover := Vector3.ZERO
	# Enraizamento também interrompe o ataque em preparação.
	if preso > 0 or not pode_cacar:
		_cancelar_golpe()
	if pode_cacar and preso <= 0 and _poca_tempo <= 0:
		alertar(false)
		jogador.marcar_combate()
		if estado == Estado.CARREGANDO:
			if especie == 0:
				var f := clampf((_t - 0.22) / (CARGA[0] - 0.22), 0.0, 1.0)
				_marca_ataque.global_position = _alvo + Vector3.UP * 0.09
				mover = (_salto.lerp(_alvo, f) - global_position) / delta
				_modelo.position.y = sin(f * PI) * 1.35
			if _t >= CARGA[especie]:
				_soltar_golpe()
		elif _recarga <= 0.0 and distancia <= ALCANCE[especie]:
			_anunciar()
		elif distancia > ALCANCE[especie] * 0.66:
			mover = plano.normalized() * (2.2 if especie == 2 else 3.8)
	elif not pode_cacar and preso <= 0:
		var retorno := casa - global_position
		if retorno.length() > 0.8:
			mover = retorno.normalized() * 2.7
	velocity = Vector3(mover.x, 0, mover.z) * (0.55 if lento > 0.0 else 1.0)
	_aplicar_empurrao(delta)
	move_and_slide()
	if pode_cacar and distancia > 0.2:
		_modelo.rotation.y = lerp_angle(_modelo.rotation.y, atan2(-plano.x, -plano.z), delta * 9.0)
	_modelo.tocar("Walk" if mover.length() > 1.0 else "Idle")
	_sombra.global_position = Vector3(global_position.x, 0.09, global_position.z)
	_mostrar_barra(vida < vida_max and distancia < 28.0)
	_etiqueta.visible = distancia < 18.0
	_etiqueta.modulate = CORES[especie]


func _anunciar() -> void:
	_mudar(Estado.CARREGANDO)
	_salto = global_position
	_alvo = global_position if especie == 2 else jogador.global_position
	_alvo.y = 0.0
	_marca_ataque.global_position = _alvo + Vector3.UP * 0.10
	_marca_ataque.show()
	Efeitos.numero(get_parent(), global_position + Vector3.UP * 2, ATAQUES[especie], CORES[especie])


func _cancelar_golpe() -> void:
	if estado != Estado.CARREGANDO and (not _marca_ataque.visible or _poca_tempo > 0.0):
		return
	_marca_ataque.hide()
	_modelo.position.y = 0.0
	_mudar(Estado.CACANDO)


func _soltar_golpe() -> void:
	Efeitos.onda(get_parent(), _alvo + Vector3.UP * 0.1, Vector3.UP, CORES[especie], RAIOS[especie], 0.55)
	_recarga = 3.2 + especie * 0.45
	if especie == 1:
		_poca_tempo = 3.0
		_poca_tick = 0.0
	else:
		if _dentro():
			_marcar_golpe(ATAQUES[especie])
			jogador.receber_dano(dano * (1.35 if especie == 0 else 1.0))
			if especie == 2 and not jogador.invulneravel:
				jogador.enraizado = maxf(jogador.enraizado, 1.5)
			if especie == 3 and not jogador.invulneravel:
				jogador.vigor = maxf(0.0, jogador.vigor - 18.0)
		_marca_ataque.hide()
	_modelo.position.y = 0.0
	_mudar(Estado.CACANDO)


func _dentro() -> bool:
	var p := jogador.global_position
	return p.y < 1.0 and Vector2(p.x - _alvo.x, p.z - _alvo.z).length() < RAIOS[especie]


func _poca(delta: float) -> void:
	if _poca_tempo <= 0.0:
		return
	_poca_tempo -= delta
	_poca_tick -= delta
	if _poca_tick <= 0.0:
		_poca_tick = 0.5
		if _dentro():
			_marcar_golpe(ATAQUES[especie])
			jogador.receber_dano(dano * 0.28, false)
	if _poca_tempo <= 0.0:
		_marca_ataque.hide()
