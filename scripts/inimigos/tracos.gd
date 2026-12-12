class_name Tracos
## Jeitos de lutar que fazem cada espécie ser diferente de verdade, e não só mais vida e dano.
## A ficha em especies.gd lista os "tracos" de cada espécie; o Monstro chama `passo` a cada quadro,
## `ao_ferir` quando leva dano e `ao_morrer` quando cai.
##
## enfurece        com menos de metade da vida fica mais rápido e bate mais forte
## reforco         ao ser ferido pela primeira vez chama os companheiros de perto
## covarde         ferido de morte (menos de 35%) foge por uns segundos e depois volta
## regenera        sem apanhar por 3 s, cura sozinho
## cura_aliados    de tempos em tempos cura o companheiro mais ferido
## estoura         ao morrer explode em brasa e machuca quem estiver colado
## esporos         ao morrer solta esporos que ferem e atrasam quem estiver perto

const DESCRICAO := {
	"enfurece": "Enfurece com menos da metade da vida",
	"reforco": "Chama os companheiros quando é ferido",
	"covarde": "Foge quando está quase morto",
	"regenera": "Se recupera sozinho se ninguém bater",
	"cura_aliados": "Cura os companheiros",
	"estoura": "Explode em brasa ao morrer",
	"esporos": "Solta esporos ao morrer",
}
const RAIO_DO_REFORCO := 24.0
const RAIO_DA_CURA := 15.0
const RAIO_DA_EXPLOSAO := 3.6


static func tem(m: Monstro, traco: String) -> bool:
	return (m.ficha.get("tracos", []) as Array).has(traco)


## A cada quadro, com o monstro vivo e por perto.
static func passo(m: Monstro, delta: float) -> void:
	var ferido := m.vida < m._vida_vista - 0.01
	if ferido:
		m._sem_apanhar = 0.0
		ao_ferir(m)
	else:
		m._sem_apanhar += delta
	m._vida_vista = m.vida
	if tem(m, "enfurece") and not m._enfurecido and m.vida < m.vida_max * 0.5:
		m._enfurecido = true
		m.furia = 99999.0
		m.dano *= 1.15
		m._vel_mult = 1.3
		m.mult_recarga *= 0.75
		Efeitos.numero(m.get_parent(), m.global_position + Vector3(0, m.ficha["alto"] + 0.8, 0), "ENFURECIDO", Color("#ff7a5a"))
		Efeitos.onda(m.get_parent(), m.global_position + Vector3.UP * 0.2, Vector3.UP, Color("#ff6a3a"), 2.5, 0.5)
	if tem(m, "covarde") and m._fuga <= 0.0 and not m._ja_fugiu and m.vida < m.vida_max * 0.35 and m.estado != Lobo.Estado.MORTO:
		m._fuga = 4.5
		m._ja_fugiu = true
		Efeitos.numero(m.get_parent(), m.global_position + Vector3(0, m.ficha["alto"] + 0.8, 0), "FOGE!", Color("#ffe9a8"))
	m._fuga = maxf(0.0, m._fuga - delta)
	if tem(m, "regenera") and m._sem_apanhar > 3.0 and m.vida < m.vida_max:
		m.vida = minf(m.vida_max, m.vida + m.vida_max * 0.03 * delta)
		m._vida_vista = m.vida
	if tem(m, "cura_aliados"):
		m._cura_em -= delta
		if m._cura_em <= 0.0:
			m._cura_em = 7.0
			_curar(m)


## Primeira vez que apanha: avisa a turma.
static func ao_ferir(m: Monstro) -> void:
	if m._reforcou or not tem(m, "reforco"):
		return
	m._reforcou = true
	var chamados := 0
	for outro: Lobo in Alvos.perto(m.get_parent(), m.global_position, RAIO_DO_REFORCO):
		if outro != m and outro is Monstro and outro.estado in [Lobo.Estado.VAGANDO, Lobo.Estado.DORMINDO, Lobo.Estado.VOLTANDO]:
			outro.alertar()
			chamados += 1
	if chamados > 0:
		Efeitos.numero(m.get_parent(), m.global_position + Vector3(0, m.ficha["alto"] + 0.8, 0), "AJUDA!", Color("#ffd86a"))


static func _curar(m: Monstro) -> void:
	var melhor: Lobo = null
	var pior := 0.8
	for outro: Lobo in Alvos.perto(m.get_parent(), m.global_position, RAIO_DA_CURA):
		if outro == m:
			continue
		var f := outro.vida / maxf(1.0, outro.vida_max)
		if f < pior:
			pior = f
			melhor = outro
	if melhor == null:
		return
	melhor.vida = minf(melhor.vida_max, melhor.vida + melhor.vida_max * 0.15)
	Efeitos.numero(m.get_parent(), melhor.global_position + Vector3(0, 1.8, 0), "CURADO", Color("#9cf5a0"))
	Efeitos.onda(m.get_parent(), melhor.global_position + Vector3.UP * 0.2, Vector3.UP, Color("#9cf5a0"), 1.6, 0.5)


## Na morte: quem estiver colado leva o estouro.
static func ao_morrer(m: Monstro) -> void:
	if tem(m, "estoura") or tem(m, "esporos"):
		var cor := Color("#ff7a2a") if tem(m, "estoura") else Color("#9ecb5a")
		Efeitos.onda(m.get_parent(), m.global_position + Vector3.UP * 0.2, Vector3.UP, cor, RAIO_DA_EXPLOSAO, 0.5)
		Efeitos.explosao(m.get_parent(), m.global_position + Vector3.UP * 0.8, cor, 28, 4.0, false)
		var j := m.jogador
		if j != null and not j.morto and Vector2(j.global_position.x - m.global_position.x, j.global_position.z - m.global_position.z).length() < RAIO_DA_EXPLOSAO:
			j.marcar_agressor(m, m.ficha["nome"], "explosão" if tem(m, "estoura") else "esporos")
			j.receber_dano(m.dano * 0.8, false)
			if tem(m, "esporos"):
				j.lento = maxf(j.lento, 3.0)


## Fuga: o monstro corre pra longe do jogador.
static func fugir(m: Monstro, plano: Vector3) -> Vector3:
	return -plano.normalized() * m.ficha["vel"] * 1.15
