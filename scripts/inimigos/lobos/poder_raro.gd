class_name PoderRaro
extends RefCounted
## Os golpes dos lobos com aviso, movimento de corpo e efeito próprios. Os raros têm o deles
## (sopro de gelo, salto venenoso, investida relâmpago); os comuns, bote rasteiro e arranhão duplo;
## o alfa, a presada que sangra e a investida do predador.

const NOMES := {"da Geada": "sopro", "da Peçonha": "salto", "do Trovão": "investida"}
const CARGA := {"sopro": 1.0, "salto": 0.85, "investida": 0.9, "bote": 0.55, "duplo": 0.45, "presada": 0.55, "carga": 0.65}
const ALCANCE := {"sopro": 6.5, "salto": 11.0, "investida": 10.0, "bote": 7.5, "duplo": 2.6, "presada": 2.8, "carga": 10.0}
const DURACAO := {"sopro": 1.4, "salto": 0.6, "investida": 0.84, "bote": 0.42, "duplo": 0.75, "presada": 1.1, "carga": 0.75}
const GELO := Color("#8fd0ff")
const VENENO := Color("#8be25f")
const RAIO := Color("#ffe36b")
const ALCANCE_DO_SOPRO := 7.5
const ABERTURA := 0.55                  # radianos pra cada lado do sopro

var lobo: Lobo
var nome := ""
var t := 0.0
var _pulso := 0.0
var _faisca := 0.0
var _acertos := 0
var _inicio := Vector3.ZERO
var _alvo := Vector3.ZERO
var _rumo := Vector3.FORWARD
var _caminho: Array[Vector3] = []
var _trecho := -1
var _avisos: Array[Node3D] = []


func _init(dono: Lobo, qual: String) -> void:
	lobo = dono
	nome = qual


func _por_no_mundo(no: Node3D, onde: Vector3) -> Node3D:
	lobo.get_parent().add_child(no)
	no.global_position = onde
	return no


func _malha(mesh: Mesh, mat: Material, onde: Vector3) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_por_no_mundo(m, onde)
	return m


func cancelar() -> void:
	for no in _avisos:
		if is_instance_valid(no):
			no.queue_free()
	_avisos.clear()


## Enquanto carrega: o aviso segue a presa e trava no fim, pra dar tempo de sair.
func carregar(fracao: float, travado: bool) -> void:
	var presa: Vector3 = lobo.jogador.global_position
	var de := lobo.global_position
	if not travado:
		_alvo = Vector3(presa.x, de.y, presa.z)
		var plano := _alvo - de
		plano.y = 0.0
		if plano.length() > 0.1:
			_rumo = plano.normalized()
	if _avisos.is_empty():
		_montar_aviso()
	var cheio := clampf(fracao * 1.3, 0.05, 1.0)
	match nome:
		"sopro":
			_avisos[0].global_position = Vector3(de.x, de.y + 0.11, de.z)
			_avisos[0].rotation.y = atan2(-_rumo.x, -_rumo.z)
			_avisos[1].global_position = Vector3(de.x, de.y + 0.13, de.z)
			_avisos[1].rotation.y = _avisos[0].rotation.y
			_avisos[1].scale = Vector3.ONE * cheio
			# o gelo se juntando na boca
			if randf() < 0.5:
				Efeitos.explosao(lobo.get_parent(), _boca(), GELO, 3, 0.8, false)
		"salto":
			_avisos[0].global_position = Vector3(_alvo.x, Relevo.altura(_alvo.x, _alvo.z) + 0.11, _alvo.z)
			_avisos[1].global_position = Vector3(_alvo.x, Relevo.altura(_alvo.x, _alvo.z) + 0.12, _alvo.z)
			_avisos[1].scale = Vector3(cheio, 1.0, cheio)
		"bote":
			_avisos[0].global_position = Vector3(_alvo.x, Relevo.altura(_alvo.x, _alvo.z) + 0.11, _alvo.z)
		"duplo", "presada":
			_avisos[0].global_position = Vector3(de.x, de.y + 0.11, de.z) + _rumo * 1.5 * lobo._escala
			_avisos[0].scale = Vector3.ONE * (1.4 - 0.4 * cheio)
		"carga":
			_avisos[0].global_position = Vector3(de.x, de.y + 0.12, de.z) + _rumo * 4.5 * cheio
			_avisos[0].rotation.y = atan2(-_rumo.x, -_rumo.z)
			_avisos[0].scale = Vector3(1.0, 1.0, maxf(0.05, cheio))
		"investida":
			_tracar_caminho(de)
			for i in 3:
				var a := _caminho[i]
				var b := _caminho[i + 1]
				var faixa := _avisos[i]
				faixa.global_position = Vector3((a.x + b.x) * 0.5, (a.y + b.y) * 0.5 + 0.12, (a.z + b.z) * 0.5)
				faixa.rotation.y = atan2(-(b - a).x, -(b - a).z)
				faixa.scale = Vector3(cheio, 1.0, maxf(0.1, a.distance_to(b)))
			if randf() < 0.45:
				Efeitos.explosao(lobo.get_parent(), de + Vector3.UP * 0.8 * lobo._escala, RAIO, 4, 2.6, false)


func _montar_aviso() -> void:
	match nome:
		"sopro":
			_avisos.append(_malha(_leque(ALCANCE_DO_SOPRO), Efeitos.material_luz(GELO, 0.22), lobo.global_position))
			_avisos.append(_malha(_leque(ALCANCE_DO_SOPRO), Efeitos.material_luz(GELO, 0.3), lobo.global_position))
		"salto":
			var borda := Efeitos.anel(2.4, 0.09, VENENO, 0.9)
			_por_no_mundo(borda, _alvo)
			_avisos.append(borda)
			_avisos.append(_malha(MundoBase.cilindro_mesh(2.4, 2.4, 0.02, 32), Efeitos.material_luz(VENENO, 0.3), _alvo))
		"bote":
			var marca := Efeitos.anel(1.2, 0.07, Color(1.0, 0.6, 0.3), 0.85)
			_por_no_mundo(marca, _alvo)
			_avisos.append(marca)
		"duplo", "presada":
			var marca := Efeitos.anel(1.1 * lobo._escala, 0.07, Color(1.0, 0.45, 0.3) if nome == "duplo" else Color(0.85, 0.1, 0.12), 0.85)
			_por_no_mundo(marca, lobo.global_position)
			_avisos.append(marca)
		"carga":
			_avisos.append(_malha(MundoBase.caixa_mesh(Vector3(1.5, 0.02, 9.0)), Efeitos.material_luz(Color(1.0, 0.4, 0.2), 0.3), lobo.global_position))
		"investida":
			for i in 3:
				_avisos.append(_malha(MundoBase.caixa_mesh(Vector3(1.1, 0.02, 1.0)), Efeitos.material_luz(RAIO, 0.4), lobo.global_position))


func _leque(raio: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 12:
		var a := lerpf(-ABERTURA, ABERTURA, i / 12.0)
		var b := lerpf(-ABERTURA, ABERTURA, (i + 1) / 12.0)
		st.add_vertex(Vector3.ZERO)
		st.add_vertex(Vector3(sin(a), 0, -cos(a)) * raio)
		st.add_vertex(Vector3(sin(b), 0, -cos(b)) * raio)
	return st.commit()


func _tracar_caminho(de: Vector3) -> void:
	var lado := _rumo.cross(Vector3.UP).normalized()
	var longe := clampf(de.distance_to(_alvo) + 2.0, 6.0, 11.0)
	_caminho = [de, de + _rumo * longe * 0.36 + lado * 2.0, de + _rumo * longe * 0.68 - lado * 1.8, de + _rumo * longe]


func soltar() -> void:
	t = 0.0
	_pulso = 0.0
	_inicio = lobo.global_position
	_trecho = -1
	if nome == "investida":
		_tracar_caminho(_inicio)
	cancelar()
	Som.no_mundo(lobo.get_parent(), "uivo" if nome == "sopro" else "garra", lobo.global_position + Vector3.UP, 2.0)


## Devolve true quando o golpe acabou.
func processar(delta: float) -> bool:
	t += delta
	match nome:
		"sopro": _soprar(delta)
		"salto": _saltar()
		"investida": _investir()
		"bote": _botar()
		"duplo": _arranhar_duas()
		"presada": _presar()
		"carga": _atropelar(delta)
	return t >= DURACAO[nome]


func _boca() -> Vector3:
	return lobo.global_position + _rumo * 0.95 * lobo._escala + Vector3.UP * 0.85 * lobo._escala


func _soprar(delta: float) -> void:
	_pulso += delta
	_faisca += delta
	if _faisca >= 0.035:
		_faisca = 0.0
		for i in 3:
			var giro := randf_range(-ABERTURA, ABERTURA)
			var fim := _inicio + _rumo.rotated(Vector3.UP, giro) * randf_range(ALCANCE_DO_SOPRO * 0.6, ALCANCE_DO_SOPRO)
			fim.y = _inicio.y + randf_range(0.1, 1.1)
			var lasca := _malha(MundoBase.cilindro_mesh(0.0, randf_range(0.05, 0.1), randf_range(0.35, 0.7), 4), Efeitos.material_luz(GELO if i else Color.WHITE, 0.9), _boca())
			lasca.quaternion = Quaternion(Vector3.UP, (fim - _boca()).normalized())
			var voo := lasca.create_tween()
			voo.tween_property(lasca, "global_position", fim, 0.34)
			voo.tween_property(lasca, "transparency", 1.0, 0.25)
			voo.tween_callback(lasca.queue_free)
	if _pulso < 0.25:
		return
	_pulso = 0.0
	var jogador := lobo.jogador
	var ate := jogador.global_position - _inicio
	var alto := absf(ate.y)
	ate.y = 0.0
	if jogador.morto or jogador.invulneravel or alto > 1.8 or ate.length() > ALCANCE_DO_SOPRO or _rumo.angle_to(ate.normalized()) > ABERTURA:
		return
	lobo._marcar_golpe("sopro de gelo")
	jogador.receber_dano(lobo.dano * 0.32, false)
	jogador.lento = maxf(jogador.lento, 2.0)
	_acertos += 1
	if _acertos == 4:                  # ficou o sopro inteiro dentro: congela
		jogador.enraizado = maxf(jogador.enraizado, 1.4)
		Efeitos.numero(lobo.get_parent(), jogador.global_position + Vector3.UP * 2.2, "CONGELADO", Color("#bfeeff"))
		for i in 7:
			var a := TAU * i / 7.0
			var cristal := _malha(MundoBase.cilindro_mesh(0.0, 0.2, 1.1, 5), Efeitos.material_luz(GELO, 0.7),
				jogador.global_position + Vector3(cos(a) * 0.55, 0.4, sin(a) * 0.55))
			var some := cristal.create_tween()
			some.tween_interval(1.2)
			some.tween_property(cristal, "transparency", 1.0, 0.25)
			some.tween_callback(cristal.queue_free)


func _saltar() -> void:
	var f := clampf(t / DURACAO["salto"], 0.0, 1.0)
	var destino := _inicio.lerp(_alvo, f)
	var passo := destino - lobo.global_position
	passo.y = 0.0
	lobo.move_and_collide(passo)
	if f < 1.0 or _trecho == 0:
		return
	_trecho = 0                        # caiu: só uma vez
	var chao := Vector3(lobo.global_position.x, lobo.global_position.y + 0.12, lobo.global_position.z)
	Efeitos.onda(lobo.get_parent(), chao, Vector3.UP, VENENO, 2.4, 0.4)
	Efeitos.explosao(lobo.get_parent(), chao + Vector3.UP * 0.4, VENENO, 30, 4.0, false)
	var jogador := lobo.jogador
	var plano := Vector2(jogador.global_position.x - chao.x, jogador.global_position.z - chao.z)
	if not jogador.morto and not jogador.invulneravel and plano.length() < 2.4 and jogador.global_position.y < chao.y + 1.7:
		lobo._marcar_golpe("salto venenoso")
		jogador.receber_dano(lobo.dano * 1.2, false)
		jogador.sangrar(lobo.dano * 0.6, 3.0)
	for i in 3:
		var a := TAU * i / 3.0 + randf()
		var poca := PocaPeconha.new()
		poca.jogador = jogador
		poca.dano = lobo.dano * 0.28
		poca.dono = lobo._nome_exibido()
		_por_no_mundo(poca, chao + Vector3(cos(a), 0, sin(a)) * 2.1)


func _investir() -> void:
	var cada: float = DURACAO["investida"] / 3.0
	var i := mini(2, int(t / cada))
	var f := clampf((t - i * cada) / (cada * 0.55), 0.0, 1.0)   # arranca e para um instante
	var a := _caminho[i]
	var b := _caminho[i + 1]
	var passo := a.lerp(b, f) - lobo.global_position
	passo.y = 0.0
	lobo.move_and_collide(passo)
	var rumo := b - a
	lobo._rumo = atan2(-rumo.x, -rumo.z)
	if i == _trecho or f < 1.0:
		return
	_trecho = i
	_relampago(a, b)
	var jogador := lobo.jogador
	var p := Vector2(jogador.global_position.x, jogador.global_position.z)
	var perto := Geometry2D.get_closest_point_to_segment(p, Vector2(a.x, a.z), Vector2(b.x, b.z))
	if not jogador.morto and not jogador.invulneravel and p.distance_to(perto) < 1.3 and jogador.global_position.y < a.y + 1.8:
		lobo._marcar_golpe("investida relâmpago")
		jogador.receber_dano(lobo.dano * 0.9, false)
		jogador.vigor = maxf(0.0, jogador.vigor - 14.0)
		jogador.tremer(0.08)


func _relampago(a: Vector3, b: Vector3) -> void:
	var anterior := a + Vector3.UP * 0.7
	for k in range(1, 6):
		var ponto := a.lerp(b, k / 5.0) + Vector3.UP * 0.7
		if k < 5:
			ponto += Vector3(randf_range(-0.45, 0.45), randf_range(-0.35, 0.5), randf_range(-0.45, 0.45))
		var traco := _malha(MundoBase.cilindro_mesh(0.07, 0.07, anterior.distance_to(ponto), 5), Efeitos.material_luz(RAIO, 1.0), (anterior + ponto) * 0.5)
		traco.quaternion = Quaternion(Vector3.UP, (ponto - anterior).normalized())
		var some := traco.create_tween()
		some.tween_property(traco, "transparency", 1.0, 0.45)
		some.tween_callback(traco.queue_free)
		anterior = ponto
	Efeitos.explosao(lobo.get_parent(), anterior, RAIO, 16, 3.5, false)


func _alcanca(distancia: float) -> bool:
	var jogador := lobo.jogador
	var plano := Vector2(jogador.global_position.x - lobo.global_position.x, jogador.global_position.z - lobo.global_position.z)
	return not jogador.morto and not jogador.invulneravel and plano.length() < distancia and absf(jogador.global_position.y - lobo.global_position.y) < 1.5


## Salto baixo e rápido pra fechar a distância.
func _botar() -> void:
	var f := clampf(t / DURACAO["bote"], 0.0, 1.0)
	var passo := _inicio.lerp(_alvo - _rumo * 0.7, f) - lobo.global_position
	passo.y = 0.0
	lobo.move_and_collide(passo)
	if f >= 0.85 and _trecho < 0 and _alcanca(1.35 * lobo._escala):
		_trecho = 0
		Efeitos.mordida(lobo.get_parent(), lobo.jogador.global_position + Vector3.UP, _rumo)
		lobo._marcar_golpe("bote rasteiro")
		lobo.jogador.receber_dano(lobo.dano * 1.15)


## Duas patadas seguidas, uma de cada lado.
func _arranhar_duas() -> void:
	var toque := int(t / 0.3)
	if toque > 1 or toque == _trecho or t < 0.12 + toque * 0.3:
		return
	_trecho = toque
	lobo.move_and_collide(_rumo * 0.45)
	var meio := lobo.global_position + _rumo * 1.2 * lobo._escala + Vector3.UP * 0.8
	Efeitos.golpe_de_garra(lobo.get_parent(), meio, _rumo.rotated(Vector3.UP, 0.7 if toque == 0 else -0.7))
	Som.no_mundo(lobo.get_parent(), "garra", meio, -4.0)
	if _alcanca(2.3 * lobo._escala):
		lobo._marcar_golpe("arranhão duplo")
		lobo.jogador.receber_dano(lobo.dano * 0.75)


## O alfa morde, não solta e rasga: sangramento forte.
func _presar() -> void:
	if t < 0.22:
		lobo.move_and_collide(_rumo * 0.12)
		return
	if _trecho >= 0 or not _alcanca(2.2 * lobo._escala):
		return
	_trecho = 0
	Efeitos.mordida(lobo.get_parent(), lobo.jogador.global_position + Vector3.UP, _rumo)
	lobo._marcar_golpe("presada dilacerante")
	lobo.jogador.receber_dano(lobo.dano * 1.2)
	lobo.jogador.sangrar(lobo.dano * 1.4, 5.0)
	lobo.jogador.tremer(0.07)


## Investida reta que derruba.
func _atropelar(delta: float) -> void:
	lobo.move_and_collide(_rumo * 13.0 * delta)
	_faisca += delta
	if _faisca > 0.06:
		_faisca = 0.0
		Efeitos.explosao(lobo.get_parent(), lobo.global_position + Vector3.UP * 0.2, Color(0.6, 0.45, 0.3), 6, 1.8, false)
	if _trecho < 0 and _alcanca(1.5 * lobo._escala):
		_trecho = 0
		lobo._marcar_golpe("investida do predador")
		lobo.jogador.receber_dano(lobo.dano * 1.35)
		lobo.jogador.empurrar(_rumo * 13.0)
		lobo.jogador.tremer(0.1)


## Como o corpo se mexe neste golpe: [animação, ritmo, altura, inclinação, escala].
func animacao(carregando: bool, fracao: float) -> Array:
	match nome:
		"sopro":
			if carregando:              # empina e puxa o ar
				return ["Idle_2", 0.6, 0.12 * fracao, 0.5 * fracao, Vector3.ONE]
			var tremida := sin(t * 55.0) * 0.04
			return ["Attack", 0.35, 0.0, -0.14 + tremida, Vector3.ONE]
		"salto":
			if carregando:              # agacha feito mola
				return ["Idle_2_HeadLow", 1.0, 0.0, 0.0, Vector3(1.0 + 0.12 * fracao, 1.0 - 0.28 * fracao, 1.0)]
			var f := clampf(t / DURACAO["salto"], 0.0, 1.0)
			return ["Gallop_Jump", 1.5, sin(f * PI) * 2.6, lerpf(0.65, -0.7, f), Vector3.ONE]
		"bote":
			if carregando:
				return ["Idle_2_HeadLow", 1.0, 0.0, -0.12 * fracao, Vector3(1.0, 1.0 - 0.15 * fracao, 1.0)]
			var f := clampf(t / DURACAO["bote"], 0.0, 1.0)
			return ["Gallop_Jump", 2.2, sin(f * PI) * 0.8, lerpf(0.3, -0.35, f), Vector3.ONE]
		"duplo":
			if carregando:
				return ["Idle_2", 1.4, 0.0, 0.25 * fracao, Vector3.ONE]
			return ["Attack", 2.6, absf(sin(t * 10.0)) * 0.18, 0.12, Vector3.ONE]
		"presada":
			if carregando:
				return ["Idle_2_HeadLow", 0.6, 0.0, -0.2 * fracao, Vector3.ONE * (1.0 + 0.12 * fracao)]
			return ["Eating", 2.4, 0.0, -0.1 + sin(t * 30.0) * 0.08, Vector3.ONE * 1.12]
		"carga":
			if carregando:
				return ["Walk", 2.4, 0.0, -0.26 * fracao, Vector3.ONE]
			return ["Gallop", 2.4, 0.0, -0.16, Vector3(1.05, 1.0, 1.2)]
		_:
			if carregando:              # cava o chão, eriçado
				return ["Walk", 3.2, 0.0, -0.18 * fracao, Vector3.ONE * (1.0 + 0.1 * fracao)]
			return ["Gallop", 2.8, 0.0, 0.0, Vector3(0.88, 0.9, 1.45)]
