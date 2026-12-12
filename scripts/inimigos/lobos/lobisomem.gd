class_name Lobisomem
extends Lobo
## O Lobisomem da Toca (nível 25), minichefe da antecâmara da D01: só nasce à noite. Todo golpe avisa no chão antes de acertar.
##   GARRA DUPLA   de perto: dois cortes seguidos num leque à frente
##   SALTO         de longe: pula no ponto marcado
##   PEDRA         prende o jogador no chão e deixa ele vulnerável
##   MATILHA       na metade da vida, uiva e chama três lobos
##   FÚRIA         no último quarto, fica mais rápido

const VIDA := 1100.0
const DANO := 19.0
const ALTURA_DO_CORPO := 1.42        # escala do corpo humano
const CORES_GOLPE := {"dupla": Color("#ff7a4d"), "salto": Color("#ffb347"), "pedra": Color("#b9a58a"), "rugido": Color("#c23b3b")}
const RAIO_DO_RUGIDO := 6.5

var _recarga_dupla := 1.0
var _recarga_salto := 5.0
var _recarga_pedra := 9.0
var _chamou := false
var _enfurecido := false
var _marcas: Array[MeshInstance3D] = []
var _salto_de := Vector3.ZERO
var _t_salto := -1.0
var _segundo_corte := -1.0
var _cortes_restantes := 0        # frenesi: três garras em avanço
var _recarga_rugido := 7.0
var _direcao_golpe := Vector3.FORWARD


func _init() -> void:
	nivel = 25
	guardiao = true
	renasce_em = 240.0


func _ready() -> void:
	super()
	vida_max = VIDA
	vida = VIDA
	dano = DANO
	vel_caca = 5.6
	toca = casa
	add_to_group("chefes")
	var forma := _col.shape as SphereShape3D
	forma.radius = 0.7
	_col.position.y = 0.7
	var capsula := _acerto_col.shape as CapsuleShape3D
	capsula.radius = 0.62
	capsula.height = 2.7
	_acerto_col.position = Vector3(0, 1.35, 0)
	_acerto_col.rotation.x = 0.0
	_etiqueta.position.y = 3.05
	_barra.position.y = 2.9
	_barra_fundo.position.y = 2.9
	_etiqueta.text = _nome_exibido()
	for i in 3:
		var anel := Efeitos.anel(1.0, 0.05, Color.WHITE, 0.9)
		anel.top_level = true
		anel.visible = false
		add_child(anel)
		_marcas.append(anel)


func _criar_modelo() -> Lobo3D:
	var corpo := ModeloLobisomem.new()
	corpo.ready.connect(func(): corpo.tocar("Idle"))
	return corpo


func _nome_exibido() -> String:
	return "Lobisomem · Nv %d" % nivel


## Ele é grande: quase não sai do lugar com pancada.
func repelir(impulso: Vector3) -> void:
	super(impulso * 0.15)


## E se solta do gelo e das raízes bem antes.
func imobilizar(segundos: float, lentidao: bool, raizes: bool) -> void:
	if not _vivo():
		return
	preso = maxf(preso, segundos * 0.3)
	_t_raiz = 0.0
	_mostrar_raizes = raizes
	_lento_depois = 2.0 if lentidao else 0.0
	alertar(false)


func alertar(_uivar := true) -> void:
	if not _vivo() or _em_caca():
		return
	_mudar(Estado.CACANDO)
	Som.no_mundo(get_parent(), "uivo", global_position + Vector3.UP * 2, 8.0, 0.0, 90.0)


func _physics_process(delta: float) -> void:
	if estado == Estado.MORTO:
		_processar_morte(delta)
		return
	super(delta)
	_recarga_dupla = maxf(0.0, _recarga_dupla - delta * _ritmo())
	_recarga_salto = maxf(0.0, _recarga_salto - delta * _ritmo())
	_recarga_pedra = maxf(0.0, _recarga_pedra - delta * _ritmo())
	_recarga_rugido = maxf(0.0, _recarga_rugido - delta)
	if _segundo_corte > 0.0:
		_segundo_corte -= delta
		if _segundo_corte <= 0.0 and estado != Estado.MORTO:
			(_modelo as ModeloLobisomem).golpe("Punch_Jab" if _cortes_restantes == 2 else "Punch_Cross", 2.0)
			move_and_collide(_direcao_golpe * 1.1)           # o frenesi avança em cima da presa
			_ferir_leque()
			_cortes_restantes -= 1
			if _cortes_restantes > 0:
				_segundo_corte = 0.34
	_fases()


func _ritmo() -> float:
	return 1.5 if _enfurecido else 1.0


func _fases() -> void:
	# descansou longe do jogador e recuperou: as fases voltam
	if vida >= vida_max:
		if _chamou:
			_dispensar_reforcos()
		_chamou = false
		_enfurecido = false
		vel_caca = 5.6
		return
	if not _chamou and vida <= vida_max * 0.5:
		_chamou = true
		_chamar_matilha()
	if not _enfurecido and vida <= vida_max * 0.25:
		_enfurecido = true
		vel_caca = 7.4
		Efeitos.numero(get_parent(), global_position + Vector3.UP * 3.2, "FÚRIA!", Color(1.0, 0.35, 0.25))
		Efeitos.onda(get_parent(), global_position + Vector3.UP * 0.2, Vector3.UP, Color(1.0, 0.3, 0.2), 5.0, 0.6)


## A matilha chamada vai embora sem dar recompensa.
func _dispensar_reforcos() -> void:
	for lobo: Lobo in get_tree().get_nodes_in_group("reforcos"):
		lobo.remove_from_group("reforcos")
		lobo.queue_free()


func _chamar_matilha() -> void:
	Efeitos.numero(get_parent(), global_position + Vector3.UP * 3.2, "AUUUUUU!", Color(1.0, 0.6, 0.4))
	Som.no_mundo(get_parent(), "uivo", global_position + Vector3.UP * 2, 10.0, 0.0, 90.0)
	for velho: Lobo in get_tree().get_nodes_in_group("reforcos"):
		if not velho._vivo():
			velho.queue_free()
	for i in 3:
		var angulo := TAU * i / 3.0
		var filhote := Lobo.new()
		filhote.jogador = jogador
		filhote.nivel = 7
		filhote.position = global_position + Vector3(cos(angulo) * 4.5, 0.05, sin(angulo) * 4.5)
		filhote.percepcao = 40.0
		filhote.renasce_em = 99999.0           # reforço não volta
		filhote.floresta = floresta
		filhote.add_to_group("reforcos")
		get_parent().add_child(filhote)
		filhote.alertar(false)


## Persegue e escolhe o golpe pela distância.
func _cacar(_delta: float, plano: Vector3, distancia: float) -> Vector3:
	if preso > 0.0 or _t_salto >= 0.0 or _segundo_corte > 0.0 or _folga > 0.0:
		return Vector3.ZERO
	if _recarga_rugido <= 0.0 and distancia < RAIO_DO_RUGIDO - 1.5:
		_anunciar("rugido", 0.8, plano, global_position)
	elif _recarga_pedra <= 0.0 and distancia < 14.0:
		_anunciar("pedra", 1.35, plano, jogador.global_position)
	elif _recarga_salto <= 0.0 and distancia > 5.5 and distancia < 17.0:
		_anunciar("salto", 1.1, plano, jogador.global_position)
	elif _recarga_dupla <= 0.0 and distancia < 3.8:
		_anunciar("dupla", 0.85, plano, global_position)
	elif distancia > 2.4:
		return plano.normalized() * vel_caca
	return Vector3.ZERO


func _anunciar(nome: String, duracao: float, plano: Vector3, onde: Vector3) -> void:
	_alvo_hab = Vector3(onde.x, Relevo.altura(onde.x, onde.z), onde.z)
	_direcao_golpe = plano.normalized()
	_preparar(nome, duracao / (1.25 if _enfurecido else 1.0), plano)


func _carregar_habilidade(plano: Vector3) -> void:
	var fracao := _t / _duracao_carga
	var travado := _t > _duracao_carga - 0.3
	if not travado:
		_dir_bote = plano.normalized()
		_direcao_golpe = _dir_bote
	if _t >= _duracao_carga:
		_soltar_habilidade()
		return
	var cor: Color = CORES_GOLPE.get(_habilidade, Color.WHITE)
	var fecha := 1.0 + 0.45 * (1.0 - clampf(fracao * 1.6, 0.0, 1.0))
	match _habilidade:
		"dupla":      # três círculos desenham o leque à frente
			for i in 3:
				var rumo := _direcao_golpe.rotated(Vector3.UP, (i - 1) * 0.62)
				_marca(i, global_position + rumo * 2.5, 1.35 * fecha, cor)
		"salto":
			_marca(0, _alvo_hab, 3.0 * fecha, cor)
		"rugido":
			_marca(0, global_position, RAIO_DO_RUGIDO * fecha, cor)
			_marca(1, global_position, RAIO_DO_RUGIDO * clampf(fracao, 0.05, 1.0), cor)
		"pedra":
			_marca(0, _alvo_hab, 2.4 * fecha, cor)
			_marca(1, _alvo_hab, 2.4 * clampf(fracao, 0.05, 1.0), cor)


func _marca(i: int, onde: Vector3, raio: float, cor: Color) -> void:
	var m := _marcas[i]
	m.visible = true
	m.global_position = Vector3(onde.x, Relevo.altura(onde.x, onde.z) + 0.12, onde.z)
	m.scale = Vector3.ONE * raio
	(m.material_override as StandardMaterial3D).albedo_color = Color(cor, 0.92)


func _esconder_marcas() -> void:
	for m in _marcas:
		m.visible = false


func _cancelar_habilidade() -> void:
	super()
	_esconder_marcas()
	_segundo_corte = -1.0
	_t_salto = -1.0
	if _modelo:
		_modelo.position = Vector3.ZERO


func etiquetas() -> Array:
	return ["lobisomem"]


func _morrer() -> void:
	_esconder_marcas()
	_segundo_corte = -1.0
	_t_salto = -1.0
	_modelo.position = Vector3.ZERO
	var moedas := 90
	super()
	jogador.moedas += moedas
	jogador.ganhar_xp(420, nivel)
	jogador.avisar.emit("O Lobisomem caiu!  +%d moedas" % moedas, Color(1.0, 0.8, 0.4))
	_dispensar_reforcos()


func _soltar_habilidade() -> void:
	_esconder_aviso()
	_esconder_marcas()
	var corpo := _modelo as ModeloLobisomem
	match _habilidade:
		"dupla":
			_recarga_dupla = 2.6
			corpo.golpe("Punch_Cross", 2.0)
			_ferir_leque()
			_segundo_corte = 0.36
			_cortes_restantes = 2
			_folga = 1.3
			_mudar(Estado.CACANDO)
		"rugido":
			_recarga_rugido = 14.0
			corpo.golpe("Idle_2", 2.0)
			_rugir()
		"salto":
			_recarga_salto = 9.0
			corpo.golpe("Roll", 2.2)
			_salto_de = global_position
			_t_salto = 0.0
			_mudar(Estado.CACANDO)
		"pedra":
			_recarga_pedra = 13.0
			corpo.golpe("Sword_Attack", 2.0)
			_erguer_pedras(_alvo_hab)
			_folga = 0.9
			_mudar(Estado.CACANDO)
	_habilidade = ""


## Empurra quem está colado e entra em fúria por 5 segundos.
func _rugir() -> void:
	Efeitos.numero(get_parent(), global_position + Vector3.UP * 3.3, "GRAAAAU!", Color(1.0, 0.45, 0.35))
	Efeitos.onda(get_parent(), global_position + Vector3.UP * 0.4, Vector3.UP, CORES_GOLPE["rugido"], RAIO_DO_RUGIDO, 0.55)
	Som.no_mundo(get_parent(), "uivo", global_position + Vector3.UP * 2, 12.0, 0.0, 70.0)
	furia = 5.0
	var para := jogador.global_position - global_position
	para.y = 0.0
	if not jogador.morto and not jogador.invulneravel and para.length() < RAIO_DO_RUGIDO:
		_marcar_golpe("rugido aterrorizante")
		jogador.receber_dano(dano * 0.35, false)
		jogador.empurrar(para.normalized() * 15.0)
		jogador.lento = maxf(jogador.lento, 2.0)
		jogador.tremer(0.1)
	_folga = 0.8
	_mudar(Estado.CACANDO)


func _ferir_leque() -> void:
	var frente := _direcao_golpe
	for i in 3:
		var rumo := frente.rotated(Vector3.UP, (i - 1) * 0.62)
		Efeitos.golpe_de_garra(get_parent(), global_position + rumo * 2.1 + Vector3.UP * 1.2, rumo)
	Som.no_mundo(get_parent(), "garra", global_position + Vector3.UP, 6.0)
	var para := jogador.global_position - global_position
	para.y = 0.0
	if para.length() < 4.0 and frente.dot(para.normalized()) > 0.35 and not jogador.invulneravel:
		_atingir(dano, dano * 0.4)
		jogador.tremer(0.07)


func _erguer_pedras(onde: Vector3) -> void:
	var pedra := MundoBase.cor(Color("#7a6c5c"))
	for i in 11:
		var angulo := TAU * i / 11.0
		var altura := randf_range(0.8, 1.7)
		var ponta := MeshInstance3D.new()
		ponta.mesh = MundoBase.cilindro_mesh(0.0, 0.28, altura, 5)
		ponta.material_override = pedra
		var raio := 2.1 if i % 2 == 0 else 1.5
		var chao := onde + Vector3(cos(angulo) * raio, 0, sin(angulo) * raio)
		ponta.position = chao + Vector3.DOWN * altura
		ponta.rotation = Vector3(sin(angulo) * 0.25, 0, -cos(angulo) * 0.25)
		get_parent().add_child(ponta)
		var t := ponta.create_tween()
		t.tween_property(ponta, "position:y", altura * 0.45, 0.13).set_trans(Tween.TRANS_BACK)
		t.tween_interval(1.5)
		t.tween_property(ponta, "position:y", -altura, 0.5)
		t.tween_callback(ponta.queue_free)
	Efeitos.explosao(get_parent(), onde + Vector3.UP * 0.3, Color(0.55, 0.45, 0.35), 40, 4.5, false)
	Som.no_mundo(get_parent(), "explosao", onde + Vector3.UP, 0.0)
	jogador.tremer(0.08)
	var p := jogador.global_position
	if p.y < onde.y + 1.2 and Vector2(p.x - onde.x, p.z - onde.z).length() < 2.4 and not jogador.invulneravel:
		_marcar_golpe("pedras do chão")
		jogador.receber_dano(dano * 0.7, false)
		jogador.enraizado = maxf(jogador.enraizado, 1.8)
		jogador.vulneravel = 5.0
		jogador.avisar.emit("Preso e vulnerável!", Color(1.0, 0.55, 0.4))


## Move o salto pelo arco; o resto dos estados é o mesmo do lobo.
func _atualizar_desenho(_delta: float, rapidez: float, distancia: float) -> void:
	_sombra.global_position = Vector3(global_position.x, global_position.y + 0.06, global_position.z)
	_sombra.scale = Vector3.ONE * 1.3
	_modelo.ligar(distancia < 70.0)
	var corpo := _modelo as ModeloLobisomem
	var atacando := _t_salto >= 0.0 or _segundo_corte > 0.0 or _folga > 0.45
	var brilho := Color(0, 0, 0, 0)
	if estado == Estado.CARREGANDO:
		corpo.tocar("Idle_2_HeadLow" if _habilidade != "pedra" else "Idle_2")
		brilho = Color(1.0, 0.45, 0.15, 0.10 + 0.14 * clampf(_t / _duracao_carga, 0.0, 1.0))
	elif not atacando:
		if rapidez > 3.0:
			corpo.tocar("Gallop", clampf(rapidez / 6.0, 0.8, 1.4))
		elif rapidez > 0.25:
			corpo.tocar("Walk", clampf(rapidez / 1.6, 0.7, 1.8))
		else:
			corpo.tocar("Idle")
	if _enfurecido and brilho.a <= 0.0:
		brilho = Color(1.0, 0.2, 0.1, 0.12)
	if _congelado > 0.0:
		brilho = Color(1.0, 0.95, 0.9, 0.35)
	if _veneno > 0.0:
		brilho = Color(0.35, 0.9, 0.3, 0.2)
	_modelo.brilhar(brilho)
	var machucado := vida < vida_max
	_mostrar_barra(false)
	_etiqueta.visible = not machucado and distancia < 26.0
	_etiqueta.modulate = cor_do_nivel(nivel - jogador.nivel)


func _processar_estados(delta: float) -> void:
	super(delta)
	if _t_salto < 0.0 or estado == Estado.MORTO:
		return
	_t_salto += delta
	var f := clampf(_t_salto / 0.55, 0.0, 1.0)
	var onde := _salto_de.lerp(_alvo_hab, f)
	global_position = Vector3(onde.x, global_position.y, onde.z)
	_modelo.position.y = sin(f * PI) * 2.4
	if f >= 1.0:
		_t_salto = -1.0
		_modelo.position.y = 0.0
		_aterrissar()


func _aterrissar() -> void:
	Efeitos.onda(get_parent(), global_position + Vector3.UP * 0.1, Vector3.UP, CORES_GOLPE["salto"], 3.2, 0.45)
	Efeitos.explosao(get_parent(), global_position + Vector3.UP * 0.2, Color(0.55, 0.45, 0.3), 36, 4.5, false)
	jogador.tremer(0.1)
	var p := jogador.global_position
	if p.y < global_position.y + 1.4 and Vector2(p.x - global_position.x, p.z - global_position.z).length() < 3.1 and not jogador.invulneravel:
		_atingir(dano * 1.7, dano * 0.5)
	_folga = 0.8


func _soltar_saque() -> void:
	for _peca in 2:
		Saque.soltar(get_parent(), global_position, jogador, Forja.saque_inicial(jogador.atributos["sorte"], 1))
