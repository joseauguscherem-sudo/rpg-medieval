class_name Monstro
extends Lobo
## Inimigo com ficha em especies.gd. Aproveita do lobo a vida, o XP, o saque, os status
## (veneno, raízes, empurrão) e o renascimento; o corpo, a cabeça e os golpes são daqui.
## Fases de um golpe: CARREGANDO (aviso no chão) → ESPECIAL (acontece) → RECUANDO (reposiciona).

const GRAVIDADE_DO_CORPO := 20.0
const LONGE_DE_CASA := 36.0

var id_especie := ""
var ficha := {}

var _golpe := {}
var _recargas := {}
var _fila := ""                       # golpe que vem emendado no anterior
var _alvo_g := Vector3.ZERO
var _rumo_g := Vector3.FORWARD
var _de_g := Vector3.ZERO
var _toques_feitos := 0
var _feito := false
var _relogio := 0.0
var _avisos: Array[Node3D] = []
var _circulo: CirculoRunico                  # o círculo rúnico dos golpes grandes (raio de 2,5 m ou mais)
var _reposiciona := 0.0
var _tonto := 0.0
var _liquido := 0.0
var _lado := 1.0
var _espera_golpe := 1.0
var _impulso := Vector3.ZERO         # avanço do golpe (investida, salto, recuo)
# traços de luta (ver tracos.gd)
var _vida_vista := 0.0
var _sem_apanhar := 99.0
var _enfurecido := false
var _fuga := 0.0
var _ja_fugiu := false
var _cura_em := 3.0
var _reforcou := false
var _vel_mult := 1.0
var _dano_base := 0.0


func _ready() -> void:
	ficha = Especies.achar(id_especie)
	percepcao = ficha.get("percepcao", 15.0)
	super()
	remove_from_group("lobos")
	vida_max = Lobo.vida_do_nivel(nivel, false) * ficha["vida"]
	vida = vida_max
	dano = Lobo.dano_do_nivel(nivel, false) * ficha["dano"]
	_dano_base = dano
	_vida_vista = vida
	_cura_em = randf_range(2.0, 6.0)
	xp_mult = ficha["xp"]
	pesado = ficha.get("pesado", 0.0)
	_lado = 1.0 if randf() < 0.5 else -1.0
	_espera_golpe = randf_range(0.4, 1.4)
	var raio: float = ficha["raio"]
	(_col.shape as SphereShape3D).radius = raio
	_col.position.y = raio
	var capsula := _acerto_col.shape as CapsuleShape3D
	capsula.radius = raio + 0.1
	capsula.height = maxf(ficha["alto"], capsula.radius * 2.1)
	_acerto_col.position = Vector3(0, ficha["alto"] * 0.5 + ficha.get("voa", 0.0), 0)
	_acerto_col.rotation = Vector3.ZERO
	var alto: float = ficha["alto"] + ficha.get("voa", 0.0) + 0.15
	_barra_fundo.position.y = alto
	_barra.position.y = alto
	_etiqueta.position.y = alto + 0.2
	if ficha.get("agua", false):
		_virar_agua()


func _criar_modelo() -> Lobo3D:
	if ficha["corpo"] == "humano":
		var humano := CorpoHumano.new()
		humano.pecas = ficha["pecas"]
		humano.arma = ficha["arma"]
		humano.altura = ficha["altura"] * _variacao_de_tamanho()
		return humano
	var criatura := CorpoCriatura.new()
	criatura.arquivo = ficha["arquivo"]
	criatura.altura = ficha["altura"] * _variacao_de_tamanho()
	criatura.cores = ficha.get("cores", {})
	criatura.tinta = ficha.get("tinta", Color.WHITE)
	criatura.textura = ficha.get("textura", "")
	criatura.normal = ficha.get("normal", "")
	criatura.clipes = ficha["clipes"]
	criatura.repete = ficha["repete"]
	return criatura


## Cada bicho sai um pouco maior ou menor que o outro (chefes não).
func _variacao_de_tamanho() -> float:
	return 1.0 if ficha["papel"] == "chefe" else randf_range(0.93, 1.09)


## Espírito: o corpo vira água, com um redemoinho no lugar das pernas.
func _virar_agua() -> void:
	var agua := Efeitos.material_luz(Color(ficha["cor"], 1.0), 0.55)
	for m: MeshInstance3D in _modelo.find_children("*", "MeshInstance3D", true, false):
		m.material_override = agua
	var gotas := Efeitos.particulas(ficha["cor"], 70, 0.45, 1.1, 0.1)
	gotas.gravity = Vector3(0, 1.5, 0)
	gotas.position.y = 0.4
	_modelo.add_child(gotas)


func _nome_exibido() -> String:
	var titulo: String = ficha["nome"]
	if not divindade.is_empty():
		titulo += " · " + Divindades.rotulo(divindade, amaldicoado)
	return "%s · Nv %d" % [titulo, nivel]


func alertar(_uivar := true) -> void:
	if _vivo() and not _em_caca():
		_mudar(Estado.CACANDO)


func _em_caca() -> bool:
	return estado in [Estado.CACANDO, Estado.CARREGANDO, Estado.ESPECIAL, Estado.RECUANDO]


const GRUPOS := {"bandido_espada": ["bandido"], "bandido_arco": ["bandido"], "capitao": ["bandido", "capitao"],
	"sapo": ["sapo"], "espirito_agua": ["espirito"], "arvore_ancia": ["arvore"], "elfo_assassino": ["elfo"],
	"elfo_arcanista": ["elfo", "arcanista"], "ogro_esmagador": ["ogro"], "ogro_arremessador": ["ogro"],
	"salamandra": ["fogo"], "cultista": ["fogo", "cultista"], "brasa_bruto": ["fogo"], "ignarok": ["dragao", "ignarok"], "filhote_fogo": ["filhote"], "filhote_gelo": ["filhote"],
	"filhote_raio": ["filhote"], "filhote_veneno": ["filhote"], "filhote_ignarok": ["filhote"]}


func etiquetas() -> Array:
	return GRUPOS.get(id_especie, ["dragao"])


func _morrer() -> void:
	_cancelar_golpe_do_monstro()
	Tracos.ao_morrer(self)
	super()
	var minerio := 40 if id_especie == "ignarok" else (6 if id_especie.begins_with("dragao") and not id_especie.ends_with("_comum") else (3 if ficha["papel"] in ["chefe", "tanque"] else 1))
	jogador.minerio += minerio
	Efeitos.numero(get_parent(), global_position + Vector3(0, 2.1, 0), "+%d minério" % minerio, Color("#c9b8a0"))


func _renascer(onde: Vector3) -> void:
	_cancelar_golpe_do_monstro()
	super(onde)
	_recargas.clear()
	_fila = ""
	_tonto = 0.0
	_liquido = 0.0
	_enfurecido = false
	_ja_fugiu = false
	_reforcou = false
	_fuga = 0.0
	_vel_mult = 1.0
	furia = 0.0
	dano = _dano_base
	_vida_vista = vida


func dano_area(quanto: float, cor: Color, tranco := false) -> void:
	super(quanto * (0.3 if _liquido > 0.0 else 1.0), cor, tranco)


func receber_impacto(quanto: float, ponto: Vector3) -> void:
	super(quanto * (0.3 if _liquido > 0.0 else 1.0), ponto)


# ---------------------------------------------------------------- cabeça

func _physics_process(delta: float) -> void:
	if not _vivo():
		_processar_morte(delta)
		return
	_processar_estados(delta)
	if not _vivo():
		return
	var para := jogador.global_position - global_position
	var plano := Vector3(para.x, 0, para.z)
	var distancia := plano.length()
	if distancia > DIST_DORMIR_IA:
		if visible:
			visible = false
			_modelo.ligar(false)
			_cancelar_golpe_do_monstro()
		return
	if not visible:
		visible = true
		_modelo.ligar(true)

	var pressa := mult_recarga
	for id in _recargas:
		_recargas[id] = maxf(0.0, _recargas[id] - delta / pressa)
	_espera_golpe = maxf(0.0, _espera_golpe - delta)
	_tonto = maxf(0.0, _tonto - delta)
	_liquido = maxf(0.0, _liquido - delta)
	_atordoado = maxf(0.0, _atordoado - delta)
	_t += delta
	Tracos.passo(self, delta)

	var presa := not jogador.morto and not Relevo.seguro(jogador.global_position)
	var mover := Vector3.ZERO
	# raízes, gelo e o tonto interrompem o golpe
	if not _golpe.is_empty() and (preso > 0.0 or _tonto > 0.0 or not estado in [Estado.CARREGANDO, Estado.ESPECIAL]):
		_cancelar_golpe_do_monstro()
		if estado in [Estado.CARREGANDO, Estado.ESPECIAL]:
			_mudar(Estado.CACANDO)

	_impulso = Vector3.ZERO
	if _em_caca():
		jogador.marcar_combate()
		if not presa or global_position.distance_to(casa) > LONGE_DE_CASA or distancia > 45.0:
			_cancelar_golpe_do_monstro()
			_fila = ""
			_mudar(Estado.VOLTANDO)
		elif preso <= 0.0 and _tonto <= 0.0:
			match estado:
				Estado.CARREGANDO:
					_carregar(plano)
				Estado.ESPECIAL:
					_executar(delta)
				Estado.RECUANDO:
					var lado := Vector3(-plano.z, 0, plano.x).normalized() * _lado
					mover = lado * ficha["vel"] * 0.55
					if _t >= _reposiciona:
						_mudar(Estado.CACANDO)
				_:
					mover = Tracos.fugir(self, plano) if _fuga > 0.0 else _decidir(plano, distancia)
	elif estado == Estado.VOLTANDO:
		var volta := Vector3(casa.x - global_position.x, 0, casa.z - global_position.z)
		if presa and distancia < percepcao and volta.length() < 20.0:
			alertar()
		elif volta.length() < 1.2:
			vida = vida_max
			_mudar(Estado.VAGANDO)
		else:
			mover = volta.normalized() * ficha["vel"] * 0.6
	else:
		if presa and distancia < percepcao and _linha_ate_o_jogador():
			alertar()
		else:
			_espera -= delta
			var falta := Vector3(_destino.x - global_position.x, 0, _destino.z - global_position.z)
			if falta.length() > 0.6 and _espera <= 0.0:
				mover = falta.normalized() * VEL_PASSEIO
				if get_slide_collision_count() > 1:
					_destino = casa
			elif _espera <= 0.0:
				_espera = randf_range(2.0, 5.0)
				_destino = casa + Vector3(randf_range(-4, 4), 0, randf_range(-4, 4))

	var freio := (0.55 if lento > 0.0 else 1.0) * _vel_mult
	velocity.x = move_toward(velocity.x, mover.x * freio, ACELERACAO * delta)
	velocity.z = move_toward(velocity.z, mover.z * freio, ACELERACAO * delta)
	if preso > 0.0 or estado == Estado.CARREGANDO or estado == Estado.ESPECIAL:
		velocity.x = _impulso.x if preso <= 0.0 else 0.0
		velocity.z = _impulso.z if preso <= 0.0 else 0.0
	velocity.y = 0.0 if is_on_floor() else velocity.y - GRAVIDADE_DO_CORPO * delta
	_aplicar_empurrao(delta)
	var antes := global_position
	move_and_slide()
	if Relevo.seguro(global_position) and not Relevo.seguro(antes):
		global_position = antes
	_virar(delta, plano, mover)
	_animar_monstro(mover)


func _linha_ate_o_jogador() -> bool:
	var q := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP, jogador.global_position + Vector3.UP, Jogador.CAMADA_MUNDO)
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()


func _virar(delta: float, plano: Vector3, mover: Vector3) -> void:
	var olhar := Vector3.ZERO
	if estado == Estado.ESPECIAL:
		olhar = _rumo_g
	elif _em_caca():
		olhar = _rumo_g if estado == Estado.CARREGANDO else plano
	elif mover.length() > 0.2:
		olhar = mover
	if olhar.length() > 0.05 and preso <= 0.0 and _tonto <= 0.0:
		var vel := 3.5 if ficha["papel"] == "tanque" else 9.0
		_rumo = lerp_angle(_rumo, atan2(-olhar.x, -olhar.z), minf(1.0, vel * delta))
	_carcaca.rotation.y = _rumo


## Anda conforme o papel; quando um golpe encaixa na distância, começa o aviso.
func _decidir(plano: Vector3, distancia: float) -> Vector3:
	var golpe := _escolher(distancia)
	if not golpe.is_empty():
		_preparar_golpe(golpe, plano)
		return Vector3.ZERO
	var perto: float = ficha["dist"][0]
	var longe: float = ficha["dist"][1]
	var rumo := plano.normalized()
	var lado := Vector3(-rumo.z, 0, rumo.x) * _lado
	var passo := Vector3.ZERO
	match ficha["papel"]:
		"longe":
			passo = (-rumo + lado * 0.5) if distancia < perto else (rumo if distancia > longe else lado * 0.45)
		"tanque":
			passo = rumo if distancia > perto else Vector3.ZERO
		"agil":
			passo = rumo + lado * 0.35 if distancia > longe else lado * 0.55
		_:
			passo = rumo if distancia > perto + 0.5 else lado * 0.3
	if distancia < ficha["raio"] + 0.9 and ficha["papel"] != "longe":
		passo = lado * 0.4
	if get_slide_collision_count() > 1 and randf() < 0.05:
		_lado = -_lado
	return passo.normalized() * ficha["vel"] * minf(1.0, passo.length() + 0.1)


func _escolher(distancia: float) -> Dictionary:
	if _fila != "":
		var nome := _fila
		for g: Dictionary in ficha["golpes"]:
			if g["id"] == nome and distancia <= g["max"] + 1.5:
				_fila = ""
				return g
		if distancia > 8.0:
			_fila = ""
		return {}
	if _espera_golpe > 0.0:
		return {}
	var cabem: Array = ficha["golpes"].filter(func(g):
		return _recargas.get(g["id"], 0.0) <= 0.0 and distancia >= g["min"] and distancia <= g["max"])
	if cabem.is_empty():
		return {}
	if inteligencia >= 2:                      # guarda os golpes fortes pra hora certa
		cabem.sort_custom(func(a, b): return a["rec"] > b["rec"])
		return cabem[0]
	return cabem.pick_random()


# ---------------------------------------------------------------- aviso

func _preparar_golpe(golpe: Dictionary, plano: Vector3) -> void:
	_golpe = golpe
	_mudar(Estado.CARREGANDO)
	_duracao_carga = golpe["carga"] * (0.8 if inteligencia >= 3 else 1.0)
	_rumo_g = plano.normalized() if plano.length() > 0.05 else Vector3.FORWARD
	_alvo_g = Vector3(jogador.global_position.x, global_position.y, jogador.global_position.z)
	if golpe.has("clipe_carga"):
		_modelo.golpe(golpe["clipe_carga"], 1.0)
	else:
		_modelo.tocar("Idle")
	Efeitos.numero(get_parent(), global_position + Vector3.UP * (ficha["alto"] + 0.5), golpe["nome"], ficha["cor"])
	Som.no_mundo(get_parent(), "rosnado", global_position + Vector3.UP, -2.0, 0.2)


func _cor_do_golpe() -> Color:
	return _golpe.get("cor", ficha["cor"])


func _carregar(plano: Vector3) -> void:
	var fracao := clampf(_t / _duracao_carga, 0.0, 1.0)
	if _t < _duracao_carga - 0.3 and plano.length() > 0.05:      # no fim a mira trava: dá pra sair
		_rumo_g = plano.normalized()
		_alvo_g = Vector3(jogador.global_position.x, global_position.y, jogador.global_position.z)
	_mostrar_aviso(fracao)
	if _t >= _duracao_carga:
		_soltar()


func _novo_aviso(no: Node3D) -> void:
	_avisos.append(no)


func _mostrar_aviso(fracao: float) -> void:
	var mundo := get_parent()
	var cor := _cor_do_golpe()
	var cheio := clampf(fracao * 1.25, 0.05, 1.0)
	var de := Vector3(global_position.x, global_position.y, global_position.z)
	var tipo: String = _golpe["tipo"]
	if _avisos.is_empty():
		match tipo:
			"golpe", "cone":
				for i in 2:
					_novo_aviso(EfeitosMonstro.malha(mundo, _leque(_golpe["alcance"], _golpe["angulo"]), Efeitos.material_luz(cor, 0.2 + i * 0.12), de))
			"linha", "investida":
				var comprimento: float = _golpe.get("alcance", _golpe.get("vel", 10.0) * _golpe["dur"])
				for i in 2:
					_novo_aviso(EfeitosMonstro.malha(mundo, MundoBase.caixa_mesh(Vector3(_golpe.get("largura", ficha["raio"] * 2.2), 0.02, comprimento)),
						Efeitos.material_luz(cor, 0.18 + i * 0.14), de))
			"zona", "arremesso", "salto":
				var onde := de if _golpe.get("em_si", false) else _alvo_g
				_novo_aviso(EfeitosMonstro.anel(mundo, onde, _golpe["raio"], cor))
				_novo_aviso(EfeitosMonstro.disco(mundo, onde, _golpe["raio"], cor, 0.25))
				_abrir_circulo(onde, cor)
			"area", "fumaca":
				_novo_aviso(EfeitosMonstro.anel(mundo, de, _golpe["raio"], cor))
				_novo_aviso(EfeitosMonstro.disco(mundo, de, _golpe["raio"], cor, 0.25))
				_abrir_circulo(de, cor)
			_:
				if _golpe.get("mira", false):
					_novo_aviso(EfeitosMonstro.malha(mundo, MundoBase.caixa_mesh(Vector3(0.06, 0.02, 1.0)), Efeitos.material_luz(cor, 0.7), de))
				else:
					_novo_aviso(EfeitosMonstro.anel(mundo, de, ficha["raio"] + 0.6, cor))
	if _avisos.is_empty():
		return
	var giro := atan2(-_rumo_g.x, -_rumo_g.z)
	match tipo:
		"golpe", "cone":
			for i in 2:
				_avisos[i].global_position = de + Vector3.UP * (0.1 + i * 0.02)
				_avisos[i].rotation.y = giro
			_avisos[1].scale = Vector3.ONE * cheio
		"linha", "investida":
			var comprimento: float = _golpe.get("alcance", _golpe.get("vel", 10.0) * _golpe["dur"])
			for i in 2:
				var comp := 1.0 if i == 0 else cheio
				_avisos[i].global_position = de + _rumo_g * comprimento * comp * 0.5 + Vector3.UP * (0.1 + i * 0.02)
				_avisos[i].rotation.y = giro
				_avisos[i].scale = Vector3(1.0, 1.0, comp)
		"zona", "arremesso", "salto":
			var onde := de if _golpe.get("em_si", false) else _alvo_g
			_avisos[0].global_position = onde + Vector3.UP * 0.1
			_avisos[1].global_position = onde + Vector3.UP * 0.05
			_avisos[1].scale = Vector3(cheio, 1.0, cheio)
			if is_instance_valid(_circulo):
				_circulo.global_position = onde
		"area", "fumaca":
			_avisos[1].scale = Vector3(cheio, 1.0, cheio)
		_:
			if _golpe.get("mira", false):
				var comprimento := maxf(1.0, de.distance_to(_alvo_g))
				_avisos[0].global_position = de + _rumo_g * comprimento * 0.5 + Vector3.UP * 0.12
				_avisos[0].rotation.y = giro
				_avisos[0].scale = Vector3(1.0 + fracao, 1.0, comprimento)


## Golpe grande: além do anel e do disco, abre o círculo rúnico (dura o mesmo que o aviso).
func _abrir_circulo(onde: Vector3, cor: Color) -> void:
	if float(_golpe.get("raio", 0.0)) >= 2.5 and not is_instance_valid(_circulo):
		_circulo = CirculoRunico.avisar(get_parent(), onde, _golpe["raio"], _duracao_carga, cor)


func _leque(raio: float, abertura: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 14:
		var a := lerpf(-abertura, abertura, i / 14.0)
		var b := lerpf(-abertura, abertura, (i + 1) / 14.0)
		st.add_vertex(Vector3.ZERO)
		st.add_vertex(Vector3(sin(a), 0, -cos(a)) * raio)
		st.add_vertex(Vector3(sin(b), 0, -cos(b)) * raio)
	return st.commit()


func _limpar_avisos() -> void:
	for no in _avisos:
		if is_instance_valid(no):
			no.queue_free()
	_avisos.clear()


func _cancelar_golpe_do_monstro() -> void:
	_limpar_avisos()
	if is_instance_valid(_circulo):                 # golpe interrompido: o círculo some sem clarão
		_circulo.cancelar()
	_circulo = null
	if _golpe.is_empty():
		return
	_golpe = {}
	if is_instance_valid(_modelo):
		_modelo.tocar("Idle")


# ---------------------------------------------------------------- golpe

## Pacote com os números do golpe, pro que fica no mundo depois.
func _pacote(mult := -1.0, fisico := false) -> Dictionary:
	var m: float = _golpe["dano"] if mult < 0.0 else mult
	return {"nome": _golpe["nome"], "quem": self, "quem_nome": _nome_exibido(), "dano": dano * m, "mult": m,
		"efeito": _golpe.get("efeito", {}), "fisico": fisico, "de": global_position,
		"critico": chance_critico, "mult_critico": mult_critico}


func _soltar() -> void:
	_limpar_avisos()
	_recargas[_golpe["id"]] = _golpe["rec"]
	_mudar(Estado.ESPECIAL)
	_toques_feitos = 0
	_feito = false
	_relogio = 0.0
	_de_g = global_position
	_modelo.golpe(_golpe["clipe"], _golpe.get("ritmo", 1.0))
	if _golpe["tipo"] == "liquido":
		_liquido = _golpe["dur"]
		Efeitos.explosao(get_parent(), global_position + Vector3.UP, ficha["cor"], 40, 3.5, false)
	if _golpe["tipo"] == "investida":
		Som.no_mundo(get_parent(), "garra", global_position + Vector3.UP, 4.0)


func _terminar() -> void:
	var seguir: String = _golpe.get("seguir", "")
	_golpe = {}
	_limpar_avisos()
	_modelo.tocar("Idle")
	if not seguir.is_empty():
		_fila = seguir
		_mudar(Estado.CACANDO)
		return
	_espera_golpe = randf_range(0.5, 1.3) * (0.7 if inteligencia >= 2 else 1.0)
	_reposiciona = 0.4 if ficha["papel"] == "tanque" else randf_range(0.5, 0.9)
	if randf() < 0.45:
		_lado = -_lado
	_mudar(Estado.RECUANDO)


## O jogador está dentro de um cone à frente?
func _no_cone(alcance: float, abertura: float, rumo: Vector3) -> bool:
	var ate := jogador.global_position - global_position
	var alto := absf(ate.y)
	ate.y = 0.0
	return alto < 2.2 and ate.length() <= alcance and (ate.length() < ficha["raio"] + 0.7 or rumo.angle_to(ate.normalized()) <= abertura)


func _perto_de(onde: Vector3, raio: float) -> bool:
	return Vector2(jogador.global_position.x - onde.x, jogador.global_position.z - onde.z).length() < raio and jogador.global_position.y < onde.y + 1.8


func _executar(delta: float) -> void:
	var mundo := get_parent()
	var cor := _cor_do_golpe()
	var dur: float = _golpe["dur"]
	match _golpe["tipo"]:
		"golpe":
			var toques: Array = _golpe["toques"]
			if _golpe.has("avanco") and _t < toques[0]:
				if global_position.distance_to(jogador.global_position) > ficha["raio"] + 0.8:
					_impulso = _rumo_g * _golpe["avanco"] / toques[0]
			if _toques_feitos < toques.size() and _t >= toques[_toques_feitos]:
				_toques_feitos += 1
				if _no_cone(_golpe["alcance"], _golpe["angulo"], _rumo_g):
					var pacote := _pacote(-1.0, true)
					if _toques_feitos < toques.size():
						pacote["efeito"] = _golpe.get("efeito", {}) if _golpe["id"] == "combo_capitania" else {}
					EfeitosMonstro.ferir(jogador, pacote)
				var frente: Vector3 = global_position + _rumo_g * (ficha["raio"] + 0.7) + Vector3.UP * ficha["alto"] * 0.55
				# o corte de energia sai da arma e voa pra frente, na cor do golpe (alterna o lado a cada toque)
				OndaDeCorte.lancar(mundo, frente, _rumo_g, cor, clampf(_golpe["alcance"] * 0.42, 0.7, 1.9), _golpe["alcance"] * 0.95, 0.3,
					0.6 if _toques_feitos % 2 else -0.6, 0.0, 1.0)
		"tiro", "lingua":
			if not _feito and _t >= 0.14:
				_feito = true
				if _golpe["tipo"] == "lingua":
					_lingua()
				else:
					_atirar()
		"arremesso":
			if not _feito and _t >= dur * 0.45:
				_feito = true
				var bola := EfeitosMonstro.Arremesso.new()
				bola.jogador = jogador
				bola.golpe = _pacote()
				bola.de = global_position + Vector3.UP * ficha["alto"] * 0.85
				bola.ate = _alvo_g
				bola.voo = _golpe["voo"]
				bola.raio = _golpe["raio"]
				bola.tipo = _golpe["projetil"]
				bola.cor = cor
				bola.zona = _golpe.get("zona", {})
				mundo.add_child(bola)
		"zona":
			if not _feito and _t >= 0.12:
				_feito = true
				_zona_no_ponto(global_position if _golpe.get("em_si", false) else _alvo_g)
		"area":
			if not _feito and _t >= dur * 0.4:
				_feito = true
				Efeitos.onda(mundo, global_position + Vector3.UP * 0.2, Vector3.UP, cor, _golpe["raio"], 0.45)
				Efeitos.explosao(mundo, global_position + Vector3.UP * 0.3, cor, 34, 5.5, false)
				Vfx.tocar(mundo, "explosao", global_position + Vector3.UP * 0.4, cor, clampf(_golpe["raio"] / 2.2, 1.0, 3.2))
				Som.no_mundo(mundo, "explosao", global_position, -6.0)
				if _perto_de(global_position, _golpe["raio"]):
					EfeitosMonstro.ferir(jogador, _pacote(-1.0, true))
					jogador.tremer(0.09)
		"salto":
			var f := clampf(_t / dur, 0.0, 1.0)
			var passo := _de_g.lerp(_alvo_g, f) - global_position
			passo.y = 0.0
			_impulso = passo / delta
			if f >= 1.0 and not _feito:
				_feito = true
				Efeitos.onda(mundo, global_position + Vector3.UP * 0.15, Vector3.UP, cor, _golpe["raio"], 0.4)
				Efeitos.explosao(mundo, global_position + Vector3.UP * 0.3, cor, 30, 4.0, false)
				Vfx.tocar(mundo, "explosao2", global_position + Vector3.UP * 0.4, cor, clampf(_golpe["raio"] / 2.4, 0.9, 3.0))
				if _perto_de(global_position, _golpe["raio"]):
					EfeitosMonstro.ferir(jogador, _pacote(-1.0, true))
					jogador.tremer(0.08)
		"cone":
			_soprar(delta)
		"linha":
			if not _feito and _t >= _golpe["toques"][0]:
				_feito = true
				_linha()
		"investida":
			_investir(delta)
		"teleporte":
			if not _feito and _t >= dur * 0.5:
				_feito = true
				_teleportar()
		"fumaca":
			if not _feito and _t >= 0.2:
				_feito = true
				var nuvem := EfeitosMonstro.Zona.new()
				nuvem.jogador = jogador
				nuvem.golpe = _pacote(_golpe["dano"] * 0.35)
				nuvem.golpe["efeito"] = {"cegueira": 0.9, "lento": 1.0}
				nuvem.raio = _golpe["raio"]
				nuvem.dura = 4.0
				nuvem.cor = Color(0.55, 0.55, 0.58)
				nuvem.visual = "nuvem"
				nuvem.position = global_position
				mundo.add_child(nuvem)
			if _feito and _t < 0.55:
				_impulso = -_rumo_g * 11.0
		"armadilha":
			if not _feito and _t >= dur * 0.6:
				_feito = true
				var armadilha := EfeitosMonstro.Armadilha.new()
				armadilha.jogador = jogador
				armadilha.golpe = _pacote(-1.0, true)
				armadilha.golpe["efeito"] = {"enraiza": 1.8}
				var meio := global_position.lerp(jogador.global_position, 0.65)
				armadilha.position = Vector3(meio.x, global_position.y, meio.z)
				mundo.add_child(armadilha)
		"liquido":
			var fuga := global_position - jogador.global_position
			fuga.y = 0.0
			_impulso = fuga.normalized() * 9.0
		"chuva":
			if _t >= 0.1 + _toques_feitos * 0.18 and _toques_feitos < _golpe["quantas"]:
				_cair_um(_toques_feitos)
				_toques_feitos += 1
	if _estado_ainda_e_golpe() and _t >= dur:
		_terminar()


func _estado_ainda_e_golpe() -> bool:
	return estado == Estado.ESPECIAL and not _golpe.is_empty()


func _atirar() -> void:
	var projetil := EfeitosMonstro.Projetil.new()
	projetil.jogador = jogador
	projetil.golpe = _pacote()
	var de: Vector3 = global_position + Vector3.UP * ficha["alto"] * 0.68 + _rumo_g * 0.5
	var ate := Vector3(_alvo_g.x, jogador.global_position.y + 1.0, _alvo_g.z)
	projetil.position = de
	projetil.direcao = (ate - de).normalized()
	projetil.velocidade = _golpe["vel"]
	projetil.tipo = _golpe["projetil"]
	projetil.cor = _cor_do_golpe()
	get_parent().add_child(projetil)
	Som.no_mundo(get_parent(), "arco_soltar", de, 0.0)


## Língua do sapo: estica até o alvo e puxa.
func _lingua() -> void:
	var boca: Vector3 = global_position + Vector3.UP * 0.9 + _rumo_g * ficha["raio"]
	var alcance := minf(11.5, global_position.distance_to(_alvo_g) + 0.6)
	var pega := _no_cone(alcance + 0.5, 0.2, _rumo_g)
	var fim: Vector3 = jogador.global_position + Vector3.UP if pega else boca + _rumo_g * alcance
	var lingua := EfeitosMonstro.malha(get_parent(), MundoBase.cilindro_mesh(0.09, 0.14, boca.distance_to(fim), 6),
		MundoBase.cor(Color("#e0637a")), (boca + fim) * 0.5)
	lingua.quaternion = Quaternion(Vector3.UP, (fim - boca).normalized())
	var volta := lingua.create_tween()
	volta.tween_interval(0.16)
	volta.tween_property(lingua, "scale", Vector3(1, 0.05, 1), 0.18)
	volta.parallel().tween_property(lingua, "global_position", boca, 0.18)
	volta.tween_callback(lingua.queue_free)
	if pega and EfeitosMonstro.ferir(jogador, _pacote()):
		var puxao := global_position - jogador.global_position
		puxao.y = 0.0
		jogador.empurrar(puxao.normalized() * minf(24.0, puxao.length() * 3.6))


func _zona_no_ponto(onde: Vector3) -> void:
	var mundo := get_parent()
	var cor := _cor_do_golpe()
	var raio: float = _golpe["raio"]
	var visual: String = _golpe.get("visual", "")
	Efeitos.onda(mundo, onde + Vector3.UP * 0.15, Vector3.UP, cor, raio, 0.4)
	if visual == "raizes":
		Efeitos.raizes(mundo, onde, 14, raio)
	var persiste: float = _golpe.get("persiste", 0.0)
	if _golpe.get("efeito", {}).has("puxa"):                  # redemoinho: arrasta pro meio
		if _perto_de(onde, raio * 1.4):
			var meio := onde - jogador.global_position
			meio.y = 0.0
			jogador.empurrar(meio.normalized() * _golpe["efeito"]["puxa"])
		for i in 5:
			var volta := Efeitos.anel(raio * (0.35 + i * 0.16), 0.12, cor, 0.75)
			mundo.add_child(volta)
			volta.global_position = onde + Vector3.UP * (0.2 + i * 0.35)
			var some := volta.create_tween()
			some.tween_property(volta, "rotation:y", TAU * 3.0, 1.4)
			some.parallel().tween_property(volta, "transparency", 1.0, 1.4)
			some.tween_callback(volta.queue_free)
	if persiste > 0.0:
		var zona := EfeitosMonstro.Zona.new()
		zona.jogador = jogador
		zona.golpe = _pacote()
		zona.raio = raio
		zona.dura = persiste
		zona.cor = cor
		zona.visual = visual if visual in ["domo", "nuvem"] else "chao"
		zona.position = onde
		mundo.add_child(zona)
	elif _perto_de(onde, raio):
		EfeitosMonstro.ferir(jogador, _pacote())


func _soprar(delta: float) -> void:
	var mundo := get_parent()
	var cor := _cor_do_golpe()
	var alcance: float = _golpe["alcance"]
	var abertura: float = _golpe["angulo"]
	var f := clampf(_t / _golpe["dur"], 0.0, 1.0)
	var rumo := _rumo_g.rotated(Vector3.UP, lerpf(-1.0, 1.0, f) * _golpe.get("varre", 0.0) * 0.5)
	var boca: Vector3 = global_position + Vector3.UP * (ficha["alto"] * 0.62 + ficha.get("voa", 0.0)) + rumo * 1.7
	_relogio += delta
	for i in 3:
		var giro := randf_range(-abertura, abertura) * 0.8
		var fim: Vector3 = global_position + rumo.rotated(Vector3.UP, giro) * randf_range(alcance * 0.45, alcance)
		fim.y += randf_range(0.1, 1.0)
		var lasca := EfeitosMonstro.malha(mundo, MundoBase.cilindro_mesh(0.0, randf_range(0.14, 0.34), randf_range(0.5, 1.1), 4),
			Efeitos.material_luz(cor if i else cor.lightened(0.5), 0.85), boca)
		lasca.quaternion = Quaternion(Vector3.UP, (fim - boca).normalized())
		var voo := lasca.create_tween()
		voo.tween_property(lasca, "global_position", fim, 0.38)
		voo.tween_property(lasca, "transparency", 1.0, 0.2)
		voo.tween_callback(lasca.queue_free)
	if _relogio < 0.28:
		return
	_relogio = 0.0
	_toques_feitos += 1
	if _no_cone(alcance, abertura, rumo):
		EfeitosMonstro.ferir(jogador, _pacote())
	if _golpe.has("chao") and _toques_feitos % 2 == 0:
		var zona := EfeitosMonstro.Zona.new()
		zona.jogador = jogador
		zona.golpe = _pacote(_golpe["chao"]["dano"])
		zona.raio = 1.6
		zona.dura = _golpe["chao"]["dura"]
		zona.cor = cor
		var onde := global_position + rumo * randf_range(alcance * 0.4, alcance * 0.9)
		zona.position = Vector3(onde.x, global_position.y, onde.z)
		mundo.add_child(zona)


## Pancada em linha: pedras que levantam em fila ou um relâmpago.
func _linha() -> void:
	var mundo := get_parent()
	var cor := _cor_do_golpe()
	var alcance: float = _golpe["alcance"]
	var largura: float = _golpe["largura"]
	var de: Vector3 = global_position
	var raio: bool = _golpe.get("visual", "") == "raio"
	if raio:
		var anterior := de + Vector3.UP * 2.2
		for k in range(1, 12):
			var ponto := de + _rumo_g * alcance * k / 11.0 + Vector3(randf_range(-0.6, 0.6), randf_range(0.3, 1.6), randf_range(-0.6, 0.6))
			var traco := EfeitosMonstro.malha(mundo, MundoBase.cilindro_mesh(0.14, 0.14, anterior.distance_to(ponto), 5),
				Efeitos.material_luz(cor, 1.0), (anterior + ponto) * 0.5)
			traco.quaternion = Quaternion(Vector3.UP, (ponto - anterior).normalized())
			var some := traco.create_tween()
			some.tween_property(traco, "transparency", 1.0, 0.5)
			some.tween_callback(traco.queue_free)
			anterior = ponto
	else:
		for k in range(1, 9):
			var onde := de + _rumo_g * alcance * k / 9.0
			for j in 2:
				var pedra := EfeitosMonstro.malha(mundo, MundoBase.cilindro_mesh(0.0, randf_range(0.25, 0.5), randf_range(0.8, 1.7), 5),
					Natureza.material_rocha(0.15), onde + Vector3(randf_range(-0.6, 0.6), -0.9, randf_range(-0.6, 0.6)))
				pedra.rotation = Vector3(randf_range(-0.35, 0.35), randf() * TAU, randf_range(-0.35, 0.35))
				var sobe := pedra.create_tween()
				sobe.tween_interval(k * 0.045)
				sobe.tween_property(pedra, "global_position:y", de.y + 0.5, 0.1).set_trans(Tween.TRANS_BACK)
				sobe.tween_interval(0.7)
				sobe.tween_property(pedra, "global_position:y", de.y - 1.2, 0.35)
				sobe.tween_callback(pedra.queue_free)
		Efeitos.explosao(mundo, de + _rumo_g * 2.0, cor, 30, 4.0, false)
	Som.no_mundo(mundo, "explosao", de, -2.0)
	var ate := jogador.global_position - de
	var ao_longo := ate.dot(_rumo_g)
	var de_lado := (ate - _rumo_g * ao_longo)
	de_lado.y = 0.0
	if ao_longo > -0.5 and ao_longo < alcance and de_lado.length() < largura * 0.5 + 0.35 and absf(ate.y) < 2.0:
		EfeitosMonstro.ferir(jogador, _pacote(-1.0, not raio))
		jogador.tremer(0.1)


func _investir(delta: float) -> void:
	var mundo := get_parent()
	var antes := global_position
	_impulso = _rumo_g * _golpe["vel"]
	_relogio += delta
	if _relogio > 0.09:
		_relogio = 0.0
		Efeitos.explosao(mundo, global_position + Vector3.UP * 0.2, _cor_do_golpe(), 8, 2.0, false)
		if _golpe.has("trilha"):
			var zona := EfeitosMonstro.Zona.new()
			zona.jogador = jogador
			zona.golpe = _pacote(_golpe["trilha"]["dano"])
			zona.raio = 1.3
			zona.dura = _golpe["trilha"]["dura"]
			zona.cor = _cor_do_golpe()
			zona.position = antes
			mundo.add_child(zona)
	if not _feito and _perto_de(global_position, ficha["raio"] + 0.8):
		_feito = true
		var pacote := _pacote(-1.0, true)
		pacote["efeito"] = {"empurra": 12.0}
		EfeitosMonstro.ferir(jogador, pacote)
		jogador.tremer(0.1)
	# bateu na parede ou passou direto: fica tonto
	var acabou: bool = (_t > 0.15 and _bateu_na_parede()) or _t >= _golpe["dur"] - delta
	if acabou and not _feito and _golpe.has("tonto"):
		_tonto = _golpe["tonto"]
		Efeitos.numero(mundo, global_position + Vector3.UP * (ficha["alto"] + 0.3), "TONTO!", Color("#fff0a0"))
		_terminar()


## Só pedra e muro atordoam; esbarrar em outro bicho não.
func _bateu_na_parede() -> bool:
	for k in get_slide_collision_count():
		var batida := get_slide_collision(k)
		var corpo := batida.get_collider() as CollisionObject3D
		if corpo and corpo.collision_layer & (Jogador.CAMADA_MUNDO | Jogador.CAMADA_VEGETACAO) and absf(batida.get_normal().y) < 0.5:
			return true
	return false


func _teleportar() -> void:
	var mundo := get_parent()
	var atras := Vector3(0, 0, 1).rotated(Vector3.UP, jogador.visual.rotation.y)
	Efeitos.explosao(mundo, global_position + Vector3.UP, _cor_do_golpe(), 26, 3.0, false)
	for direcao: Vector3 in [atras, atras.rotated(Vector3.UP, 1.4), atras.rotated(Vector3.UP, -1.4)]:
		var ponto: Vector3 = jogador.global_position + direcao * (1.3 + ficha["raio"])
		var solo: Variant = jogador.superficie_segura(ponto + Vector3.UP * 1.5, ponto - Vector3.UP * 2.0)
		if solo != null:
			global_position = solo
			break
	reset_physics_interpolation()
	var para := jogador.global_position - global_position
	_rumo_g = Vector3(para.x, 0, para.z).normalized()
	_rumo = atan2(-_rumo_g.x, -_rumo_g.z)
	Efeitos.explosao(mundo, global_position + Vector3.UP, _cor_do_golpe(), 26, 3.0, false)


## Um dos vários que caem do céu (brasas, estalactites, poças).
func _cair_um(qual: int) -> void:
	var mundo := get_parent()
	var cor := _cor_do_golpe()
	var raio: float = _golpe["raio"]
	var onde := Vector3(jogador.global_position.x, global_position.y, jogador.global_position.z)
	if qual > 0:
		var a := randf() * TAU
		onde += Vector3(cos(a), 0, sin(a)) * randf_range(raio, raio * 4.0)
	var bola := EfeitosMonstro.Arremesso.new()
	bola.jogador = jogador
	bola.golpe = _pacote()
	bola.de = onde + Vector3(randf_range(-1.5, 1.5), 11.0, randf_range(-1.5, 1.5))
	bola.ate = onde
	bola.voo = 0.9
	bola.raio = raio
	bola.tipo = "pedra" if _golpe.get("visual", "") == "" and not _golpe.has("zona") else "bola"
	if _golpe.get("visual", "") == "estalactite":
		bola.tipo = "cristal"
	bola.cor = cor
	bola.zona = _golpe.get("zona", {})
	mundo.add_child(bola)


# ---------------------------------------------------------------- corpo

## Cada golpe mexe o corpo do próprio jeito, por cima do clipe.
func _animar_monstro(mover: Vector3) -> void:
	var altura: float = ficha.get("voa", 0.0)
	if altura > 0.0:
		altura += sin(Time.get_ticks_msec() * 0.004 + get_instance_id()) * 0.12
	var inclina := 0.0
	var gira := 0.0
	var forma := Vector3.ONE
	var brilho := Color(0, 0, 0, 0)
	var tremor := Vector3.ZERO
	var golpeando := estado in [Estado.CARREGANDO, Estado.ESPECIAL] and not _golpe.is_empty()
	if golpeando:
		var carregando := estado == Estado.CARREGANDO
		var f := clampf(_t / (_duracao_carga if carregando else _golpe["dur"]), 0.0, 1.0)
		var meio := sin(f * PI)
		if carregando:
			brilho = Color(_cor_do_golpe(), f * (0.12 + 0.1 * absf(sin(_t * 14.0))))
		match _golpe.get("mov", ""):
			"agacha":
				forma = Vector3(1.0 + 0.08 * f, 1.0 - 0.22 * f, 1.0) if carregando else Vector3.ONE
			"inclina":
				inclina = 0.2 * f if carregando else -0.35 * meio
			"empina":
				inclina = 0.32 * f if carregando else 0.32 * (1.0 - f)
				altura += 0.15 * f if carregando else 0.0
			"recua":
				inclina = 0.24 * f if carregando else -0.16 * meio
			"gira":
				gira = 0.0 if carregando else f * TAU
			"gira_meio":
				gira = -0.5 * f if carregando else meio * PI * 0.9 - 0.5 * (1.0 - f)
			"volta":
				gira = -0.7 * f if carregando else -0.7 + f * (TAU + 0.7)
			"tomba":
				inclina = 0.3 * f if carregando else -0.55 * minf(1.0, f * 2.2) * (1.0 - maxf(0.0, f - 0.75) * 4.0)
			"pisa":
				altura += 0.7 * sin(f * PI * 0.5) if carregando else 0.7 * maxf(0.0, 1.0 - f * 3.0)
			"treme":
				tremor = Vector3(randf_range(-0.07, 0.07), 0, randf_range(-0.07, 0.07))
			"cabecada":
				inclina = -0.2 * f if carregando else -0.45
				forma = Vector3.ONE * (1.0 + 0.06 * f) if carregando else Vector3.ONE
			"combo":
				inclina = 0.1 * f if carregando else -absf(sin(f * PI * 3.0)) * 0.22
				altura += 0.0 if carregando else absf(sin(f * PI * 3.0)) * 0.12
			"bote":
				inclina = 0.18 * f if carregando else -0.3 * meio
				altura += 0.0 if carregando else 0.5 * meio
			"some":
				forma = Vector3(1.0 - 0.3 * f, 1.0 + 0.2 * f, 1.0 - 0.3 * f) if carregando else Vector3(0.7, 1.2, 0.7).lerp(Vector3.ONE, f)
				gira = f * PI * 2.0 if carregando else 0.0
			"levita":
				altura += 0.6 * f if carregando else 0.6 * (1.0 - f)
			"derrete":
				forma = Vector3.ONE if carregando else Vector3(1.0 + 0.5 * meio, 1.0 - 0.6 * meio, 1.0 + 0.5 * meio)
			"sopro":
				inclina = 0.34 * f if carregando else -0.12 + sin(_t * 45.0) * 0.025
				altura += 0.4 * f if carregando else 0.2
			"sopro_baixo":
				inclina = 0.26 * f if carregando else -0.36
				altura += 0.5 * f if carregando else -0.2
			"bate_asas":
				altura += 0.8 * f if carregando else 0.8 + sin(_t * 11.0) * 0.35
			"rasante":
				altura += 1.2 * f if carregando else -0.55
				inclina = 0.2 * f if carregando else -0.5
		if _golpe["tipo"] == "salto" and not carregando:
			altura += sin(f * PI) * _golpe.get("arco", 2.0)
			inclina = lerpf(0.4, -0.4, f)
	var rapidez := Vector2(velocity.x, velocity.z).length()
	if not golpeando and preso <= 0.0:
		var nome := "Idle"
		var ritmo := 1.0
		if rapidez > 3.2:
			nome = _modelo.clipe_de_passo("Gallop", rapidez)
		elif rapidez > 0.3:
			nome = _modelo.clipe_de_passo("Walk", rapidez)
		if nome == "Gallop":
			ritmo = _modelo.ritmo_de_passo("Gallop", rapidez, clampf(rapidez / 5.5, 0.7, 1.5))
		elif nome == "Walk":
			ritmo = _modelo.ritmo_de_passo("Walk", rapidez, clampf(rapidez / 1.6, 0.6, 1.8))
		if _atordoado > 0.1:
			nome = "Idle_HitReact_" + _lado_tranco
			ritmo = 1.5
		_modelo.tocar(nome, ritmo)
	if _tonto > 0.0:
		gira += sin(_t * 6.0) * 0.4
		inclina = sin(_t * 8.0) * 0.1
	if _atordoado > 0.1:
		brilho = Color(1.0, 0.85, 0.75, 0.2)
	if _veneno > 0.0:
		brilho = Color(0.35, 0.9, 0.3, 0.2)
	if _congelado > 0.0:
		brilho = Color(1.0, 0.95, 0.9, 0.4)
	_modelo.brilhar(brilho)
	var chao_firme: float = _modelo.compensacao_do_chao(get_physics_process_delta_time()) if ficha.get("voa", 0.0) <= 0.0 else 0.0
	_modelo.position = Vector3(0, altura + chao_firme, 0) + tremor
	_modelo.rotation = Vector3(inclina, gira, 0)
	_modelo.scale = forma
	_sombra.global_position = Vector3(global_position.x, global_position.y + 0.06, global_position.z)
	var machucado := vida < vida_max and global_position.distance_to(jogador.global_position) < 40.0
	_mostrar_barra(machucado)
	_etiqueta.visible = machucado or global_position.distance_to(jogador.global_position) < 22.0
	_etiqueta.modulate = Divindades.cor(divindade, amaldicoado) if not divindade.is_empty() else Lobo.cor_do_nivel(nivel - jogador.nivel)
