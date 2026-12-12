class_name Ecologia
extends Node
## Vida solta no mundo. Além dos bandos que moram em cada lugar (Povoador) e dos lobos da floresta
## (Ninhos), grupos de bichos aparecem em volta do jogador enquanto ele anda, conforme o lugar e a
## distância da vila (quanto mais longe, mais forte), e somem quando ele se afasta. Matou um grupo?
## Daqui a pouco aparece outro, em outro canto. O mundo nunca fica vazio nem repete os mesmos pontos.

const ANEL_MIN := 55.0            # nasce a pelo menos isso do jogador...
const ANEL_MAX := 108.0           # ...e a no máximo isso
const SUMIR := 200.0              # passou disso e o grupo some (se não está lutando)
const ALVO := 5                   # grupos soltos ao mesmo tempo
const A_CADA := 4.0               # segundos mínimos entre um grupo novo e outro
const NUNCA := 1.0e9

## Lugar → [espécie, peso, tamanho mín do grupo, tamanho máx, distância mínima da vila].
## "lobo:da Geada" é o lobo raro daquele tipo. Lugar que não está aqui (cidades, lago) não tem bicho solto.
const FAUNA := {
	"": [["lobo", 5, 1, 2, 0.0], ["bandido_espada", 2, 2, 3, 170.0], ["bandido_arco", 1, 1, 2, 170.0]],
	"campos": [["lobo", 1, 1, 2, 0.0], ["javali", 1, 1, 2, 30.0]],
	"floresta": [["lobo", 1, 2, 3, 0.0], ["javali", 1, 1, 2, 25.0], ["roedor", 1, 1, 2, 35.0], ["corvo", 1, 1, 2, 45.0], ["cervo", 1, 1, 2, 70.0], ["urso", 1, 1, 1, 110.0], ["lenhador", 1, 1, 1, 130.0]],
	"pantano": [["sapo", 3, 1, 2, 0.0], ["espirito_agua", 2, 1, 1, 0.0]],
	"sombrio": [["elfo_assassino", 3, 1, 2, 0.0], ["elfo_arcanista", 2, 1, 2, 0.0]],
	"ogros": [["ogro_esmagador", 3, 1, 2, 0.0], ["ogro_arremessador", 2, 1, 2, 0.0]],
	"bandidos": [["bandido_espada", 3, 2, 3, 0.0], ["bandido_arco", 2, 1, 2, 0.0], ["bandido_escudo", 2, 1, 2, 0.0]],
	"fogo": [["salamandra", 3, 2, 3, 0.0], ["cultista", 2, 1, 2, 0.0], ["brasa_bruto", 2, 1, 1, 0.0]],
	"gelo": [["lobo:da Geada", 1, 2, 3, 0.0]],
	"tempestade": [["lobo:do Trovão", 1, 2, 3, 0.0]],
	"veneno": [["lobo:da Peçonha", 3, 2, 3, 0.0], ["sapo", 2, 1, 2, 0.0]],
}

var jogador: Jogador
var floresta: Floresta
var grupos: Array = []            # cada um: {"membros": Array, "especie": String}
var _relogio := 0.0
var _espera := 0.0
var _matilha := 5000


func _process(delta: float) -> void:
	_relogio += delta
	_espera -= delta
	if _relogio < 1.0:
		return
	_relogio = 0.0
	atualizar()


## Um passo da ecologia: recolhe quem ficou pra trás ou morreu e, se falta grupo, põe um novo.
func atualizar() -> void:
	if jogador == null or jogador.morto or not Relevo.dentro_do_mundo(jogador.global_position):
		return
	var jp := jogador.global_position
	for g: Dictionary in grupos.duplicate():
		var sobrou := 0
		for m in g["membros"]:
			if not is_instance_valid(m):
				continue
			if m.estado == Lobo.Estado.MORTO:
				if m._t_morto > Lobo.TEMPO_CARCACA + 1.0:
					m.queue_free()
					continue
			elif m.global_position.distance_to(jp) > SUMIR and m.estado in [Lobo.Estado.VAGANDO, Lobo.Estado.DORMINDO]:
				m.queue_free()
				continue
			sobrou += 1
		if sobrou == 0:
			grupos.erase(g)
	if grupos.size() < ALVO and _espera <= 0.0:
		if nascer_grupo():
			_espera = A_CADA


## Nível de quem nasce em "p": sobe com a distância da vila e respeita a faixa do lugar.
static func nivel_em(bioma: String, p: Vector2) -> int:
	var d := p.distance_to(Relevo.CENTRO)
	var base := 1.0 + maxf(0.0, d - 80.0) / 28.0
	var faixa: Vector2i = Relevo.LUGARES[bioma]["nivel"] if Relevo.LUGARES.has(bioma) else Vector2i.ZERO
	if faixa.y > 0:
		return clampi(roundi(base + randf_range(-1.0, 1.0)), faixa.x, faixa.y)
	return maxi(1, roundi(base + randf_range(-1.0, 1.0)))


## Lugar bom pra aparecer bicho: em terra, fora das cidades e dos bandos fixos, sem árvore em cima.
func ponto_bom(p: Vector2, bioma: String) -> bool:
	if p.distance_to(Relevo.CENTRO) > Relevo.RAIO - 30.0:
		return false
	for o: Vector2 in [Vector2.ZERO, Vector2(25, 0), Vector2(-25, 0), Vector2(0, 25), Vector2(0, -25)]:
		if Relevo.seguro(Vector3(p.x + o.x, 0.0, p.y + o.y)):
			return false
	var h := Relevo.altura(p.x, p.y)
	if Relevo.inclinacao(p.x, p.y) > 0.45:
		return false
	var charco := bioma == "pantano" or bioma == "veneno"
	if h < (-0.7 if charco else -0.15):
		return false
	if Relevo.no_lago(p) < 1.15 and h < Relevo.AGUA_DO_LAGO + 0.6:
		return false
	if Vegetacao.tem_tronco(p.x, p.y, 1.8) or Floresta.reservado(p):
		return false
	for poca: Array in Terreno.LAVAS:
		if p.distance_to(poca[0]) < poca[1] + 3.0:
			return false
	for id: String in Povoador.BANDOS:
		var b: Dictionary = Povoador.BANDOS[id]
		if p.distance_to(Vector2(b["centro"].x, b["centro"].z)) < b["raio"] + 22.0:
			return false
	return true


func _escolher(bioma: String, d: float) -> Array:
	var opcoes: Array = (FAUNA[bioma] as Array).filter(func(o): return d >= o[4])
	var total := 0
	for o: Array in opcoes:
		total += o[1]
	if total == 0:
		return []
	var sorte := randi() % total
	for o: Array in opcoes:
		sorte -= o[1]
		if sorte < 0:
			return o
	return opcoes[0]


## Põe um grupo novo num ponto sorteado em volta do jogador. Devolve se conseguiu.
func nascer_grupo() -> bool:
	var jp := jogador.global_position
	var frente := Vector2(-jogador.camera.global_basis.z.x, -jogador.camera.global_basis.z.z).normalized()
	for tentativa in 40:
		var ang := randf() * TAU
		var r := randf_range(ANEL_MIN, ANEL_MAX)
		var dir := Vector2(cos(ang), sin(ang))
		var p := Vector2(jp.x, jp.z) + dir * r
		if r < 90.0 and dir.dot(frente) > 0.55:
			continue                          # não aparece na cara do jogador
		var bioma := Relevo.bioma(p.x, p.y)
		if not FAUNA.has(bioma) or not ponto_bom(p, bioma):
			continue
		var escolha := _escolher(bioma, p.distance_to(Relevo.CENTRO))
		if escolha.is_empty():
			continue
		_criar(bioma, escolha, p)
		return true
	return false


func _criar(bioma: String, escolha: Array, p: Vector2) -> void:
	var quantos := randi_range(escolha[2], escolha[3])
	var especie: String = escolha[0]
	var raro := ""
	if especie.begins_with("lobo:"):
		raro = especie.substr(5)
		especie = "lobo"
	_matilha += 1
	var g := {"membros": [], "especie": escolha[0], "centro": p}
	for i in quantos:
		var q := p + Vector2(randf_range(-3.0, 3.0), randf_range(-3.0, 3.0)) * (0.0 if i == 0 else 1.0)
		if i > 0 and not ponto_bom(q, bioma):
			q = p
		var onde := Relevo.no_chao(q.x, q.y, 0.1)
		var nivel := nivel_em(bioma, q)
		var m: Lobo
		if especie == "lobo":
			m = Ninhos._novo(jogador, onde, nivel, false, _matilha if quantos > 1 else 0)
			if not raro.is_empty():
				m.raridade = raro
			m.percepcao = 11.0 if quantos < 3 else 13.0
			get_parent().add_child(m)
			if nivel >= 4:
				Divindades.sortear(m, false, 0.12)
		else:
			m = Povoador.criar(get_parent(), jogador, especie, nivel, onde)
		m.renasce_em = NUNCA
		(g["membros"] as Array).append(m)
	grupos.append(g)
