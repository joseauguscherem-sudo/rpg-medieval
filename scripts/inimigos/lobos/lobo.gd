class_name Lobo
extends CharacterBody3D
## Lobo da floresta. Cada um tem seu nível (3 a 10), que define vida, dano e XP.
## Caçam em matilha: cercam, poucos atacam por vez e recuam depois.
## Habilidades (sempre com aviso e barra de carga antes):
##   nível 4+  ARRANHÃO com impulso (linha vermelha no chão)
##   nível 8+  UIVO: chama quem está perto; todos correm e atacam mais rápido
##   alfa      UIVO que fortalece a matilha

enum Estado { DORMINDO, VAGANDO, UIVANDO, CACANDO, ARMANDO, BOTE, RECUANDO, VOLTANDO, CARREGANDO, GARRA, MORTO, ESPECIAL }

const NIVEL_DA_GARRA := 4
const NIVEL_DO_SANGRAMENTO := 6
const NIVEL_DO_UIVO := 8
const PRESSA := 1.6             # quanto o uivo acelera os ataques
const COR_RISCO := Color(0.95, 0.6, 0.3, 0.35)
const COR_RISCO_TRAVADO := Color(1.0, 0.9, 0.65, 0.75)
const VEL_CERCO := 3.8
const VEL_BOTE := 11.0
const VEL_PASSEIO := 1.4
const ACELERACAO := 28.0
const RAIO_CERCO := 5.0
const DIST_BOTE := 3.4
const AVISO := 0.45
const DURACAO_BOTE := 0.34
const RECUO := 0.7
## O salto de garra (Bote de Flanco do Lobo Grandão, docs/v2/bestiario.json): avisa ~0,7 s de cabeça baixa, salta ~5 m e fica aberto ~0,9 s.
const AVISO_DA_GARRA := 0.7
const DURACAO_DA_GARRA := 0.40
const RECUPERACAO_DA_GARRA := 0.9
const ATACANTES_POR_VEZ := 2
const DIST_DORMIR_IA := 80.0
const TEMPO_CARCACA := 12.0

var jogador: Jogador
var nivel := 3
var raridade := ""
var guardiao := false
var nome_lobo := ""
var vinganca := 0

static func escala_do_lobo(n: int, lider: bool, ultimo := false) -> float:
	# o José achou os lobos pequenos demais. O modelo novo (Blender, em metros) já é bem maior que o antigo:
	# nível 3 = ~0,8 m na cernelha; o líder e o guardião crescem a partir daí.
	if ultimo:
		return 2.5
	if lider:
		return 1.9
	return 0.95 + 0.07 * clampi(n - 3, 0, 7)

## Transforma um lobo comum já criado num raro (usado pra garantir um de cada na partida).
func tornar_raro(tipo: String) -> void:
	raridade = tipo
	vida_max *= 1.26
	vida = vida_max
	dano *= 1.15
	_cor = CORES_RARAS[tipo]
	_modelo.trocar_variante(tipo)
	_modelo.texturizar(PELOS[tipo])          # (só vale se o lobo do bestiário ainda não existir)
	_etiqueta.text = _nome_exibido()

## Como este inimigo conta nas missões.
func etiquetas() -> Array:
	var lista := ["lobo"]
	if alfa:
		lista.append("lobo_alfa")
	if not raridade.is_empty():
		lista.append("lobo_raro")
	return lista


func _criar_modelo() -> Lobo3D:
	return Lobo3D.new()

func _nome_exibido() -> String:
	var titulo := "Guardião da Toca" if guardiao else ("Alfa" if alfa else (("Lobo Grandão" if nivel == 5 else "Lobo") if raridade.is_empty() else "Lobo " + raridade))
	if not nome_lobo.is_empty():
		titulo = nome_lobo + " · " + titulo
	if not divindade.is_empty():
		titulo += " · " + Divindades.rotulo(divindade, amaldicoado)
	return "%s · Nv %d" % [titulo, nivel]

func _marcar_golpe(golpe: String) -> void:
	jogador.marcar_agressor(self, _nome_exibido(), golpe)


func _atingir(quanto: float, sangramento: float) -> void:
	if jogador.morto:
		return
	_marcar_golpe("garra" if estado == Estado.GARRA else "mordida")
	if randf() < chance_critico:
		quanto *= mult_critico
		Efeitos.numero(get_parent(), jogador.global_position + Vector3.UP * 2.3, "CRÍTICO!", Color("#ff6a4a"))
	jogador.receber_dano(quanto)
	if jogador.morto:
		if vinganca < 3 and not guardiao:
			vinganca += 1
			nivel += 1
			vida_max = vida_do_nivel(nivel, alfa) * (1.0 if raridade.is_empty() else 1.26)
			dano = dano_do_nivel(nivel, alfa) * (1.0 if raridade.is_empty() else 1.15)
			if nome_lobo.is_empty():
				nome_lobo = ["Presafria", "Cinza", "Dente Turvo", "Bruma"].pick_random()
			_etiqueta.text = _nome_exibido()
			_etiqueta.visible = true
		return
	if sangramento > 0.0:
		jogador.sangrar(sangramento, 3.0)
	if raridade == "da Geada":
		jogador.lento = maxf(jogador.lento, 2.4)
	elif raridade == "da Peçonha":
		jogador.sangrar(dano * 0.55, 3.0)
	elif raridade == "do Trovão":
		jogador.vigor = maxf(0.0, jogador.vigor - 16.0)

## Bênção ou maldição (ver divindades.gd).
var divindade := ""
var amaldicoado := false
var chance_critico := 0.0
var mult_critico := 1.5
var mult_recarga := 1.0
var inteligencia := 1
var xp_mult := 1.0
## 0..1: quanto resiste a raízes, gelo e puxões (chefes e bichos grandes).
var pesado := 0.0
## O líder: maior, mais forte e sabe uivar.
var alfa := false
## Mesmo número = mesma matilha. 0 = sozinho.
var matilha := 0
var dorme := false
var percepcao := 15.0
var casa := Vector3.ZERO
var toca := Floresta.CAVERNA + Vector3(0, 0, 6)
var renasce_em := 40.0
var vida := 33.0
var vida_max := 33.0
var dano := 7.0
var vel_caca := 6.7
var estado := Estado.VAGANDO
## Segundos restantes do uivo do alfa (mais rápido e mais forte).
var furia := 0.0
## Enraizado e devagar (flecha que prende, veneno).
var preso := 0.0
var _empurrao := Vector3.ZERO

func repelir(impulso: Vector3) -> void:
	_empurrao = impulso


var frio := 0

## Efeitos que as subclasses deixam: marca (apanha mais), queimadura, doses de veneno e sangria.
const CORES_DE_CARGA := {"fogo": Color("#ff8a3a"), "dose": Color("#8fe04f"), "sangue": Color("#e05a52")}
var marca := 0.0
var marca_extra := 0.0
var cargas := {"fogo": 0, "dose": 0, "sangue": 0}
var _resta_carga := {"fogo": 0.0, "dose": 0.0, "sangue": 0.0}
var _dano_carga := {"fogo": 0.0, "dose": 0.0, "sangue": 0.0}
var _t_carga := 0.0
var _marcador: MeshInstance3D


## Soma cargas de um efeito. "dano" é por carga, por segundo.
func acumular(tipo: String, quantas: int, segundos: float, dano_por_carga: float, teto := 5) -> void:
	if not _vivo():
		return
	cargas[tipo] = mini(teto, cargas[tipo] + quantas)
	_resta_carga[tipo] = maxf(_resta_carga[tipo], segundos)
	_dano_carga[tipo] = maxf(_dano_carga[tipo] if cargas[tipo] > quantas else 0.0, dano_por_carga)
	alertar(false)


## Gasta todas as cargas de uma vez e diz quantas eram.
func consumir(tipo: String) -> int:
	var tinha: int = cargas[tipo]
	cargas[tipo] = 0
	_resta_carga[tipo] = 0.0
	return tinha


func marcar_presa(segundos: float, extra: float) -> void:
	if not _vivo():
		return
	marca_extra = maxf(marca_extra if marca > 0.0 else 0.0, extra)
	marca = maxf(marca, segundos)
	if _marcador == null:
		_marcador = MeshInstance3D.new()
		var ponta := SphereMesh.new()
		ponta.radius = 0.12
		ponta.height = 0.34
		ponta.radial_segments = 4
		ponta.rings = 1
		_marcador.mesh = ponta
		_marcador.material_override = Efeitos.material_luz(Color("#ff5a4a"), 0.95)
		_marcador.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_marcador)
	_marcador.position.y = 1.5 + 0.9 * _escala


## Não anda nem ataca (os grandes se soltam mais cedo).
func atordoar(segundos: float) -> void:
	if not _vivo() or segundos <= 0.0:
		return
	imobilizar(segundos, false, false)
	Efeitos.numero(get_parent(), global_position + Vector3.UP * 1.9, "ATORDOADO", Color("#ffe9a8"))


func _limpar_efeitos() -> void:
	marca = 0.0
	for tipo in cargas:
		cargas[tipo] = 0
		_resta_carga[tipo] = 0.0
	if _marcador:
		_marcador.visible = false


func _processar_efeitos(delta: float) -> void:
	marca = maxf(0.0, marca - delta)
	if _marcador:
		_marcador.visible = marca > 0.0
		_marcador.rotation.y += delta * 3.0
	_t_carga += delta
	if _t_carga < 0.5:
		return
	_t_carga = 0.0
	for tipo: String in cargas:
		if cargas[tipo] <= 0:
			continue
		dano_area(cargas[tipo] * _dano_carga[tipo] * 0.5, CORES_DE_CARGA[tipo])
		if not _vivo():
			return
		Efeitos.explosao(get_parent(), global_position + Vector3.UP * 0.7 * _escala, CORES_DE_CARGA[tipo], 3 + cargas[tipo], 1.1, false)
		_resta_carga[tipo] -= 0.5
		if _resta_carga[tipo] <= 0.0:
			cargas[tipo] = 0


## Estilhaço de gelo: três seguidos congelam.
func resfriar() -> void:
	if not _vivo():
		return
	frio += 1
	lento = maxf(lento, 1.8)
	if frio >= 3:
		frio = 0
		imobilizar(2.2, true, false)
		Efeitos.numero(get_parent(), global_position + Vector3.UP * 1.8, "CONGELADO", Color("#bfeeff"))
var lento := 0.0
var _lento_depois := 0.0
var _veneno := 0.0
var _veneno_dano := 0.0
var _veneno_t := 0.0
var _t_raiz := 0.0
var _mostrar_raizes := true

var _escala := 1.0
var _cor := Color(1, 1, 1)
var _modelo: Lobo3D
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
var _t_poeira := 0.0
## Onde ele pode renascer (vazio = renasce em casa). Preenchido por Ninhos.
var area := Rect2()
var floresta: Floresta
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
var _sentido := 1.0
var _angulo_cerco := 0.0
# habilidades
var _habilidade := ""
var _recuo := RECUO                  # quanto dura a recuperação atual (maior depois do salto de garra)
var _duracao_carga := 1.0
var _recarga_garra := 3.0
var _recarga_uivo := 6.0
## Peso do golpe: o bicho congela um instante quando é acertado.
var _congelado := 0.0
var _lado_tranco := "Left"
## Golpe próprio dos lobos raros (ver poder_raro.gd).
var _poder: PoderRaro
## Recargas dos golpes de comuns e alfas.
var _recargas_do_lobo := {"bote": 3.0, "duplo": 2.0, "presada": 4.0, "carga": 6.0}
var _recarga_especial := 4.0
var _alvo_hab := Vector3.ZERO
var _marca_alvo: MeshInstance3D

const CORES_RARAS := {"da Geada": Color("#82b7ed"), "da Peçonha": Color("#91c879"), "do Trovão": Color("#e8c379")}
## O pelo de cada lobo raro é o da prancha dele no bestiário (a cor acima fica pros efeitos e o nome).
const PELOS := {"da Geada": "pelo_geada", "da Peçonha": "pelo_peconha", "do Trovão": "pelo_trovao"}


## Números do lobo conforme o nível.
static func vida_do_nivel(n: int, lider: bool) -> float:
	return (15.0 + 6.0 * n + 6.0 * maxi(0, n - 5)) * (1.5 if lider else 1.0)


static func dano_do_nivel(n: int, lider: bool) -> float:
	return (3.0 + 1.4 * n) * (1.1 if lider else 1.0)


static func xp_do_nivel(n: int, lider: bool) -> int:
	return roundi((8.0 + 6.0 * n) * (1.5 if lider else 1.0) * randf_range(0.85, 1.2))


func _ready() -> void:
	vida_max = vida_do_nivel(nivel, alfa)
	vida = vida_max
	dano = dano_do_nivel(nivel, alfa)
	vel_caca = 6.4 + 0.1 * nivel
	_escala = escala_do_lobo(nivel, alfa, guardiao) * (1.0 if raridade.is_empty() else 1.12)
	_cor = Color(0.8, 0.72, 0.95) if alfa else Color(1, 1, 1).darkened(clampf((nivel - 3) * 0.025, 0.0, 0.2))
	if not raridade.is_empty():
		_cor = CORES_RARAS[raridade]
		vida_max *= 1.26
		vida = vida_max
		dano *= 1.15
	collision_layer = Jogador.CAMADA_INIMIGOS
	floor_snap_length = 0.6              # não "descola" descendo morro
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

	_modelo = _criar_modelo()
	_modelo.tamanho = _escala
	_modelo.cor = _cor
	if PELOS.has(raridade):
		_modelo.cor = Color.WHITE
		_modelo.pelo = PELOS[raridade]
		_modelo.variante = raridade
	elif alfa or guardiao:
		_modelo.pelo = "pelo_alfa"
		_modelo.variante = "alfa"
	_carcaca.add_child(_modelo)
	_sombra = Sombra.nova(0.75 * _escala)
	_sombra.top_level = true
	_sombra.visibility_range_end = 70.0
	add_child(_sombra)

	# vida e nível só aparecem depois de levar dano
	var alto := 1.3 * _escala + 0.08
	_barra_fundo = _quadro_barra(Color(0, 0, 0, 0.55), 0, alto, 0.06)
	_barra = _quadro_barra(Color(0.72, 0.27, 0.22) if not alfa else Color(0.72, 0.22, 0.88), 1, alto, 0.06)
	_etiqueta = _texto(Vector3(0, alto + 0.17, 0), 19)
	_etiqueta.text = _nome_exibido()
	_mostrar_barra(false)
	_etiqueta.visible = false

	_anel = Efeitos.anel(1.0, 0.07, Color(0.95, 0.65, 0.3), 0.55)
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
	_esconder_aviso()
	_marca_alvo = Efeitos.anel(1.0, 0.045, Color.WHITE, 0.9)
	_marca_alvo.top_level = true
	_marca_alvo.visible = false
	add_child(_marca_alvo)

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
	for r in _rastros:
		r.visible = false


## Aura no chão de quem foi abençoado ou amaldiçoado.
func coroar(cor: Color) -> void:
	var raio := 0.9 * maxf(1.0, _escala)
	if _col.shape is SphereShape3D:
		raio = maxf(0.9, (_col.shape as SphereShape3D).radius * 1.9)
	var disco := MeshInstance3D.new()
	disco.mesh = MundoBase.cilindro_mesh(raio, raio * 1.15, 0.05, 24)
	disco.material_override = Efeitos.material_luz(cor, 0.34)
	disco.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	disco.position.y = 0.05
	disco.name = "AuraDivina"
	_carcaca.add_child(disco)
	var borda := Efeitos.anel(raio, 0.06, cor, 0.9)
	borda.position.y = 0.09
	_carcaca.add_child(borda)
	var faiscas := Efeitos.particulas(cor, 14, raio * 0.7, 0.4, 0.06)
	faiscas.gravity = Vector3(0, 1.2, 0)
	faiscas.lifetime = 1.0
	_carcaca.add_child(faiscas)
	# aura em volta do corpo (luz dourada e penas pra bênção, fumaça e brasa pra maldição), na cor da divindade
	var alto := 1.3 * _escala
	var ficha_do_corpo: Variant = get("ficha")
	if ficha_do_corpo is Dictionary:
		alto = float(ficha_do_corpo.get("alto", alto)) + float(ficha_do_corpo.get("voa", 0.0)) * 0.5
	AuraRpg.criar(_carcaca, amaldicoado, cor, alto, raio * 0.6)
	_etiqueta.text = _nome_exibido()


func _mudar(novo: Estado) -> void:
	estado = novo
	_t = 0.0


func _vivo() -> bool:
	return estado != Estado.MORTO


func _em_caca() -> bool:
	return estado in [Estado.UIVANDO, Estado.CACANDO, Estado.ARMANDO, Estado.BOTE, Estado.RECUANDO,
		Estado.CARREGANDO, Estado.GARRA]


## Está num golpe? (o uivo não é golpe: não ocupa a vez de ninguém)
func _atacando() -> bool:
	if estado == Estado.CARREGANDO:
		return _habilidade != "uivo"
	return estado in [Estado.ARMANDO, Estado.BOTE, Estado.GARRA, Estado.ESPECIAL]


func _companheiros() -> Array:
	if matilha == 0:
		return []
	return get_tree().get_nodes_in_group("lobos").filter(
		func(o): return o != self and o.matilha == matilha and o._vivo())


# ---------------------------------------------------------------- dano e morte

func receber_flecha(quanto: float, ponto: Vector3) -> void:
	receber_impacto(quanto, ponto)


func receber_impacto(quanto: float, ponto: Vector3) -> void:
	if not _vivo():
		return
	if marca > 0.0:
		quanto *= 1.0 + marca_extra
	vida -= quanto
	# a flechada atrasa o lobo, mas não interrompe habilidade já preparada
	_atordoado = 0.08 if alfa else 0.2
	_tranco_visual()
	Efeitos.numero(get_parent(), ponto + Vector3(0, 0.3, 0), str(roundi(quanto)), Color(1.0, 0.9, 0.35))
	Vfx.acerto(get_parent(), ponto, quanto)
	Som.no_mundo(get_parent(), "acerto", ponto, 2.0)
	if vida <= 0.0:
		_morrer()
		return
	alertar()


func enredar(segundos: float, lentidao: bool, veneno_por_vez: float) -> void:
	imobilizar(segundos, lentidao, true)
	if veneno_por_vez > 0.0:
		envenenar(segundos + 3.0, veneno_por_vez)


func envenenar(segundos: float, dano_por_vez: float) -> void:
	if not _vivo():
		return
	_veneno_dano = maxf(_veneno_dano if _veneno > 0.0 else 0.0, dano_por_vez)
	_veneno = maxf(_veneno, segundos)
	alertar(false)


func imobilizar(segundos: float, lentidao: bool, raizes: bool) -> void:
	if not _vivo():
		return
	preso = maxf(preso, segundos * (1.0 - pesado))
	_t_raiz = 0.0
	_mostrar_raizes = raizes
	_lento_depois = 4.0 if lentidao else 0.0
	alertar(false)
	if estado in [Estado.CARREGANDO, Estado.GARRA, Estado.BOTE, Estado.ARMANDO, Estado.ESPECIAL]:
		_esconder_aviso()
		_mudar(Estado.CACANDO)


## Congela um instante e escolhe pra que lado o corpo balança.
func _tranco_visual() -> void:
	_congelado = 0.07
	_lado_tranco = "Left" if randf() < 0.5 else "Right"


## Dano de golpe, magia, veneno ou chuva. "tranco" = pancada direta (o veneno não balança).
func dano_area(quanto: float, cor: Color, tranco := false) -> void:
	if not _vivo():
		return
	if marca > 0.0:
		quanto *= 1.0 + marca_extra
	vida -= quanto
	if tranco:
		_atordoado = 0.1 if alfa else 0.24
		_tranco_visual()
		var meio := global_position + Vector3.UP * 0.65 * _escala
		Efeitos.explosao(get_parent(), meio, Color(1.0, 0.86, 0.62), 9, 2.8, false)
		Vfx.acerto(get_parent(), meio, quanto, cor if cor.s > 0.45 else Color(0, 0, 0, 0))
		Som.no_mundo(get_parent(), "acerto", meio, 2.0)
	Efeitos.numero(get_parent(), global_position + Vector3(randf_range(-0.3, 0.3), 1.2, 0), str(maxi(1, roundi(quanto))), cor)
	if vida <= 0.0:
		_morrer()
		return
	alertar(false)


func _processar_estados(delta: float) -> void:
	_congelado = maxf(0.0, _congelado - delta)
	_recarga_especial = maxf(0.0, _recarga_especial - delta)
	if preso > 0.0:
		preso -= delta
		_t_raiz -= delta
		if _mostrar_raizes and _t_raiz <= 0.0:
			_t_raiz = 0.9
			Efeitos.raizes(get_parent(), global_position, 7, 0.9)
		if preso <= 0.0:
			lento = _lento_depois
	else:
		lento = maxf(0.0, lento - delta)
	if _veneno > 0.0:
		_veneno -= delta
		_veneno_t += delta
		if _veneno_t >= 0.5:
			_veneno_t = 0.0
			dano_area(_veneno_dano, Color(0.55, 1.0, 0.35))
	if _vivo():
		_processar_efeitos(delta)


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
	preso = 0.0
	lento = 0.0
	_veneno = 0.0
	_limpar_efeitos()
	_col.set_deferred("disabled", true)
	_acerto_col.set_deferred("disabled", true)
	_mostrar_barra(false)
	_etiqueta.visible = false
	_esconder_aviso()
	_marca_alvo.visible = false
	_encerrar_poder()
	velocity = Vector3.ZERO
	_soltar_saque()
	var moedas := jogador.com_fortuna(maxi(1, nivel / 2) + (2 if alfa or not raridade.is_empty() else 0))
	jogador.moedas += moedas
	jogador.abateu.emit(_nome_exibido())
	Missoes.contar(jogador, etiquetas())
	var ganho := jogador.ganhar_xp(roundi(xp_do_nivel(nivel, alfa) * xp_mult), nivel)
	Efeitos.numero(get_parent(), global_position + Vector3(0, 1.6, 0), "+%d XP · +%d moedas" % [ganho, moedas], Color(0.5, 0.85, 1.0))
	Som.no_mundo(get_parent(), "lobo_morre", global_position + Vector3.UP, 2.0)
	_modelo.brilhar(Color(0, 0, 0, 0))
	_modelo.ligar(true)
	_modelo.tocar("Death", 1.2)
	var t := create_tween().set_parallel()
	t.tween_interval(0.45)
	for f in _flechas:
		if is_instance_valid(f):
			t.tween_property(f, "position:y", f.position.y * 0.35, 0.45)


func _renascer(onde: Vector3) -> void:
	_empurrao = Vector3.ZERO
	position = onde
	vida = vida_max
	_col.disabled = false
	_acerto_col.disabled = false
	_modelo.sumir(1.0)
	_modelo.visible = true
	_modelo.position = Vector3.ZERO
	_modelo.ligar(true)
	_modelo.tocar("Idle")
	_sombra.visible = true
	_recarga_garra = 3.0
	_recarga_uivo = 6.0
	_recarga_especial = 4.0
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
		_modelo.sumir(sumindo)
		for f in _flechas:
			if is_instance_valid(f):
				f.scale = Vector3.ONE * maxf(0.05, sumindo)
	if _t_morto >= TEMPO_CARCACA and _modelo.visible:
		_modelo.visible = false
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
	_processar_estados(delta)
	if estado == Estado.MORTO:
		return
	var para := jogador.global_position - global_position
	var plano := Vector3(para.x, 0, para.z)
	var distancia := plano.length()
	# longe demais: nem desenha nem anima (o mapa é grande)
	if distancia > DIST_DORMIR_IA:
		if visible:
			visible = false
			_modelo.ligar(false)
		return
	visible = true

	var presa := not jogador.morto and not Relevo.seguro(jogador.global_position)
	var desejada := Vector3.ZERO
	_atordoado = maxf(0.0, _atordoado - delta)
	var pressa := PRESSA if furia > 0.0 else 1.0
	_folga = maxf(0.0, _folga - delta * pressa)
	furia = maxf(0.0, furia - delta)
	_recarga_garra = maxf(0.0, _recarga_garra - delta * pressa)
	_recarga_uivo = maxf(0.0, _recarga_uivo - delta)
	for golpe in _recargas_do_lobo:
		_recargas_do_lobo[golpe] = maxf(0.0, _recargas_do_lobo[golpe] - delta * pressa)
	_t += delta
	if _em_caca():
		jogador.marcar_combate()
		if (not presa or distancia > 45.0) and not estado in [Estado.BOTE, Estado.GARRA, Estado.ESPECIAL]:
			_cancelar_habilidade()
			_mudar(Estado.VOLTANDO)

	match estado:
		Estado.DORMINDO:
			if presa and distancia < percepcao * jogador.furtividade() * 0.5:
				alertar()
		Estado.VAGANDO:
			if presa and distancia < percepcao * jogador.furtividade():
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
			if _t >= AVISO / (PRESSA if furia > 0.0 else 1.0):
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
					_atingir(_dano_atual(), _dano_atual() * 0.6 if nivel >= NIVEL_DO_SANGRAMENTO else 0.0)
			if _t >= DURACAO_BOTE or (_mordeu and distancia < 1.0):
				_mudar(Estado.RECUANDO)
		Estado.CARREGANDO:
			_carregar_habilidade(plano)
		Estado.ESPECIAL:
			if _poder == null or _poder.processar(delta):
				_encerrar_poder()
				_folga = randf_range(1.0, 2.0)
				_mudar(Estado.RECUANDO)
		Estado.GARRA:
			desejada = _dir_bote * 12.0
			_t_poeira -= delta
			if _t_poeira <= 0.0:
				_t_poeira = 0.06
				Efeitos.explosao(get_parent(), global_position + Vector3(0, 0.15, 0), Color(0.55, 0.45, 0.3), 5, 1.6, false)
			if not _mordeu and distancia < 1.8 * _escala and absf(para.y) < 0.9:       # a pata alcança um pouco além do corpo
				_mordeu = true
				Efeitos.golpe_de_garra(get_parent(), jogador.global_position + Vector3(0, 1.05, 0), _dir_bote)
				if not jogador.invulneravel:
					_atingir(_dano_atual() * 1.6, _dano_atual() * 0.8 if nivel >= NIVEL_DO_SANGRAMENTO else 0.0)
			if _t >= DURACAO_DA_GARRA:
				_folga = randf_range(1.0, 2.0)
				_recuo = RECUPERACAO_DA_GARRA            # depois do salto ele fica aberto: é a hora de contra-atacar
				_mudar(Estado.RECUANDO)
		Estado.RECUANDO:
			var de_lado := Vector3(-plano.z, 0, plano.x).normalized() * _sentido
			desejada = (-plano.normalized() * 0.5 + de_lado).normalized() * VEL_CERCO * 1.3
			if _t >= _recuo:
				_recuo = RECUO
				_folga = maxf(_folga, randf_range(0.8, 1.8) if not alfa else randf_range(0.5, 1.2))
				_mudar(Estado.CACANDO)
		Estado.VOLTANDO:
			var volta := Vector3(casa.x - global_position.x, 0, casa.z - global_position.z)
			if presa and distancia < percepcao * jogador.furtividade() and volta.length() < 30.0:
				alertar(false)
			elif volta.length() < 1.2:
				vida = vida_max
				_mudar(Estado.DORMINDO if dorme else Estado.VAGANDO)
			else:
				desejada = volta.normalized() * vel_caca * 0.55

	if _atordoado > 0.0 and not estado in [Estado.BOTE, Estado.GARRA]:
		desejada *= 0.3

	# acelera e freia aos poucos (sem movimento "travado"); nos golpes é seco
	if estado in [Estado.BOTE, Estado.GARRA]:
		velocity.x = desejada.x
		velocity.z = desejada.z
	else:
		var freio := 0.55 if lento > 0.0 else 1.0
		velocity.x = move_toward(velocity.x, desejada.x * freio, ACELERACAO * delta)
		velocity.z = move_toward(velocity.z, desejada.z * freio, ACELERACAO * delta)
	if preso > 0.0:                       # enraizado: não anda nem ataca
		velocity.x = 0.0
		velocity.z = 0.0
		_folga = maxf(_folga, 0.3)
		if estado in [Estado.ARMANDO, Estado.BOTE, Estado.GARRA, Estado.ESPECIAL]:
			_encerrar_poder()
			_mudar(Estado.CACANDO)
	velocity.y = 0.0 if is_on_floor() else velocity.y - Jogador.GRAVIDADE * delta
	_aplicar_empurrao(delta)
	var antes := global_position
	move_and_slide()
	if Relevo.seguro(global_position) and not Relevo.seguro(antes):
		global_position = antes              # bicho não entra em vila nem em cidade

	var rapidez := Vector2(velocity.x, velocity.z).length()
	if estado in [Estado.CARREGANDO, Estado.GARRA]:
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


func _aplicar_empurrao(delta: float) -> void:
	if _empurrao.length() < 0.1:
		return
	move_and_collide(_empurrao * delta)
	_empurrao = _empurrao.move_toward(Vector3.ZERO, delta * 30.0)


func _dano_atual() -> float:
	return dano


## Cerca a presa; quando abre vaga, ataca (habilidade se der, senão mordida).
func _cacar(delta: float, plano: Vector3, distancia: float) -> Vector3:
	var companheiros := _companheiros()
	var atacando := companheiros.filter(func(o): return o._atacando()).size()
	var rapidez := vel_caca * (1.35 if furia > 0.0 else 1.0)
	var vez := _folga <= 0.0 and atacando < ATACANTES_POR_VEZ

	if PoderRaro.NOMES.has(raridade) and _recarga_especial <= 0.0:
		var nome: String = PoderRaro.NOMES[raridade]
		if distancia < PoderRaro.ALCANCE[nome]:
			_encerrar_poder()
			_poder = PoderRaro.new(self, nome)
			_preparar(nome, PoderRaro.CARGA[nome], plano)
			return Vector3.ZERO
	if (alfa or nivel >= NIVEL_DO_UIVO) and _recarga_uivo <= 0.0 and furia <= 0.0 and distancia < 20.0:
		_preparar("uivo", 1.2, plano)
		return Vector3.ZERO
	if vez and absf(jogador.global_position.y - global_position.y) < 1.5:
		if nivel >= NIVEL_DA_GARRA and _recarga_garra <= 0.0 and distancia > 3.0 and distancia < 7.5:
			_preparar("garra", AVISO_DA_GARRA, plano)
			return Vector3.ZERO
		for golpe: String in _golpes_do_lobo():
			var perto: float = 3.2 if golpe in ["bote", "carga"] else 0.0
			if _recargas_do_lobo[golpe] <= 0.0 and distancia > perto and distancia < PoderRaro.ALCANCE[golpe]:
				_encerrar_poder()
				_poder = PoderRaro.new(self, golpe)
				_preparar(golpe, PoderRaro.CARGA[golpe], plano)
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
	_mudar(Estado.CARREGANDO)
	Som.no_mundo(get_parent(), "rosnado" if nome != "uivo" else "uivo", global_position + Vector3.UP, 4.0, 0.1, 60.0)


## Enche a barra; a mira do golpe trava nos últimos 0,35 s (dá pra desviar).
func _carregar_habilidade(plano: Vector3) -> void:
	var fracao := _t / _duracao_carga
	var travado := _t > _duracao_carga - 0.35
	if not travado:
		_dir_bote = plano.normalized()
	if _t >= _duracao_carga:
		_soltar_habilidade()
		return

	if _poder:
		# cada lobo raro mostra o próprio aviso no chão
		_poder.carregar(fracao, travado)

	# o anel nas patas fecha enquanto ele carrega: é o tempo que você tem
	_anel.visible = true
	_anel.global_position = Vector3(global_position.x, global_position.y + 0.09, global_position.z)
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
			r.global_transform = Transform3D(Basis.looking_at(_dir_bote, Vector3.UP), Vector3(inicio.x, global_position.y + 0.08, inicio.z))
			r.scale = Vector3(1.0, 1.0, comprimento * (0.82 if i != 1 else 1.0))


func _soltar_habilidade() -> void:
	_esconder_aviso()
	_mordeu = false
	match _habilidade:
		"garra":
			_recarga_garra = randf_range(7.0, 9.0) * mult_recarga
			_mudar(Estado.GARRA)
			Som.no_mundo(get_parent(), "garra", global_position + Vector3.UP, 4.0)
		"bote", "duplo", "presada", "carga":
			_recargas_do_lobo[_habilidade] = randf_range(6.0, 9.0) * mult_recarga
			_poder.soltar()
			_mudar(Estado.ESPECIAL)
		"sopro", "salto", "investida":
			_recarga_especial = randf_range(7.0, 10.0) * mult_recarga
			_poder.soltar()
			_mudar(Estado.ESPECIAL)
		"uivo":
			_recarga_uivo = randf_range(18.0, 24.0) * mult_recarga
			for outro in get_parent().get_children():
				if outro is Lobo and outro.is_in_group("lobos") and outro._vivo() and outro.global_position.distance_to(global_position) < 20.0:
					outro.furia = 8.0
					if not outro._em_caca():
						outro.alertar(false)
					Efeitos.onda(get_parent(), outro.global_position + Vector3(0, 0.1, 0), Vector3.UP, Color(0.95, 0.65, 0.4), 1.6, 0.5)
			Efeitos.numero(get_parent(), global_position + Vector3(0, 2.2, 0), "AUUUU!", Color(0.95, 0.75, 0.5))
			_mudar(Estado.CACANDO)
	_habilidade = ""


func _cancelar_habilidade() -> void:
	_habilidade = ""
	_esconder_aviso()
	_marca_alvo.visible = false
	_encerrar_poder()


## O alfa tem os dele; o comum ganha o bote no nível 2 e o arranhão duplo no 3.
func _golpes_do_lobo() -> Array:
	if alfa:
		return ["presada", "carga"]
	var golpes := []
	if nivel >= 3:
		golpes.append("duplo")
	if nivel >= 2:
		golpes.append("bote")
	return golpes


func _encerrar_poder() -> void:
	if _poder:
		_poder.cancelar()
		_poder = null


## O que ele deixa no chão quando morre.
func _soltar_saque() -> void:
	var chance := 0.7 if alfa else (0.65 if not raridade.is_empty() else 0.24)
	if randf() < chance:
		var minimo := 1 if alfa or not raridade.is_empty() else 0
		Saque.soltar(get_parent(), global_position, jogador, Forja.saque_inicial(jogador.atributos["sorte"], minimo))


# ---------------------------------------------------------------- desenho

## Cor do nível comparado ao seu.
static func cor_do_nivel(diferenca: int) -> Color:
	if diferenca >= 100:
		return Color(0.08, 0.06, 0.08)      # preto
	if diferenca >= 15:
		return Color(0.92, 0.42, 0.36)      # vermelho
	if diferenca >= 10:
		return Color(1.0, 0.45, 0.08)       # laranja
	if diferenca >= 3:
		return Color(1.0, 0.76, 0.2)        # laranja amarelado
	if diferenca >= -2:
		return Color(0.45, 0.95, 0.35)      # verde
	return Color(0.68, 0.68, 0.68)          # cinza: bem mais fraco que você

func _atualizar_desenho(_delta: float, rapidez: float, distancia: float) -> void:
	_sombra.global_position = Vector3(global_position.x, global_position.y + 0.06, global_position.z)
	_modelo.ligar(distancia < 60.0)

	var nome := "Idle"
	var ritmo := 1.0
	if rapidez > 3.0:
		nome = _modelo.clipe_de_passo("Gallop", rapidez)
	elif rapidez > 0.25:
		nome = _modelo.clipe_de_passo("Walk", rapidez)
	if nome == "Gallop":
		ritmo = _modelo.ritmo_de_passo("Gallop", rapidez, clampf(rapidez / 6.0, 0.8, 1.6))
	elif nome == "Walk":
		ritmo = _modelo.ritmo_de_passo("Walk", rapidez, clampf(rapidez / 1.5, 0.7, 2.0))

	var altura := 0.0
	var brilho := Color(0, 0, 0, 0)
	var tremor := Vector3.ZERO
	if estado == Estado.DORMINDO:
		nome = "Idle_2_HeadLow"
		ritmo = 0.4
	elif estado == Estado.ARMANDO:
		nome = "Idle_2_HeadLow"
		brilho = Color(1.0, 0.55, 0.25, 0.14)
	elif estado == Estado.CARREGANDO:
		var f := clampf(_t / _duracao_carga, 0.0, 1.0)
		nome = "Idle_2" if _habilidade == "uivo" else "Idle_2_HeadLow"
		ritmo = 1.0
		tremor = Vector3(randf_range(-0.03, 0.03), 0, randf_range(-0.03, 0.03)) * f
		brilho = Color(1.0, 0.6, 0.25, f * (0.14 + 0.08 * absf(sin(_t * 14.0))))
	elif estado == Estado.GARRA:
		if distancia > 2.2 and not _mordeu:
			nome = "Gallop_Jump"
			ritmo = 1.7
			altura = sin(clampf(_t / DURACAO_DA_GARRA, 0.0, 1.0) * PI) * 0.7
		else:
			nome = "Attack"
			ritmo = 2.2
	elif estado == Estado.BOTE:
		nome = "Attack"
		ritmo = 2.0
		altura = sin(clampf(_t / DURACAO_BOTE, 0.0, 1.0) * PI) * 0.45
	elif estado == Estado.UIVANDO:
		nome = "Idle_2"
	if _atordoado > 0.1:
		brilho = Color(1.0, 0.85, 0.75, 0.22)
		if not estado in [Estado.GARRA, Estado.BOTE, Estado.CARREGANDO]:
			nome = "Idle_HitReact_" + _lado_tranco
			ritmo = 1.5
	elif furia > 0.0 and estado != Estado.CARREGANDO:
		brilho = Color(1.0, 0.6, 0.3, 0.1 + 0.04 * sin(furia * 9.0))
	if preso > 0.0:
		nome = "Idle_HitReact_Left"
		ritmo = 0.7
	if _veneno > 0.0:
		brilho = Color(0.35, 0.9, 0.3, 0.2)
	if _congelado > 0.0:
		ritmo = 0.05
		brilho = Color(1.0, 0.95, 0.9, 0.4)
	var inclinacao := 0.0
	var forma := Vector3.ONE
	if _poder and estado in [Estado.CARREGANDO, Estado.ESPECIAL]:
		var corpo := _poder.animacao(estado == Estado.CARREGANDO, clampf(_t / _duracao_carga, 0.0, 1.0))
		nome = corpo[0]
		ritmo = corpo[1]
		altura = corpo[2]
		inclinacao = corpo[3]
		forma = corpo[4]
		if _congelado > 0.0:
			ritmo = 0.05
	_modelo.tocar(nome, ritmo)
	_modelo.brilhar(brilho)
	_modelo.position = Vector3(0, altura, 0) + tremor
	_modelo.rotation.x = inclinacao
	_modelo.scale = forma

	var machucado := vida < vida_max and distancia <= jogador.classe.visao * 4.0
	_mostrar_barra(machucado)
	_etiqueta.visible = machucado or (distancia < 15.0 and (not raridade.is_empty() or not nome_lobo.is_empty() or guardiao))
	_etiqueta.modulate = cor_do_nivel(nivel - jogador.nivel)

