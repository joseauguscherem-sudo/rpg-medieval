class_name Arvore
## A árvore de maestria grande de cada arma (diretriz de interface de 12/12). Vários ramos saem do emblema da arma, cada um com 7 nós;
## ramos vizinhos se ligam por nós do meio, então dá pra ir de um ramo pro outro. Os pontos são os mesmos da trilha da Maestria
## (1 por nível da arma): o orçamento não dá pra comprar tudo; fecha uns 2 ramos e sobra pra investir um pouco nos outros.
##
## Os nós pequenos e médios dão bônus de verdade (os mesmos que as peças dão). Os nós de habilidade ativa e suprema aparecem, mas ainda estão
## em desenvolvimento; e os ramos celestiais e demoníacos (luz, sombras, escuridão, abismo, bênçãos) ficam reservados pra ascensão das armas.

## Cada posição do ramo, do emblema pra fora.
const TIPOS := ["pequeno", "pequeno", "medio", "pequeno", "ativa", "medio", "suprema"]
const CUSTOS := [3, 4, 6, 5, 12, 8, 15]
const NIVEL_MINIMO := [1, 5, 9, 13, 17, 21, 25]       # nível da arma
const RAIOS := [120.0, 205.0, 290.0, 375.0, 470.0, 565.0, 670.0]
const LIGA_ENTRE_RAMOS := [2, 5]                       # os nós dessas posições se ligam ao do ramo vizinho
const ORCAMENTO_TIPICO := 99                           # arma no nível 100 = 99 pontos
const COR_DO_TRONCO := Color("#d9b45b")
const COR_DA_SUBCLASSE := Color("#c9a4ff")

## arma -> ramos: [nome, cor, "o que dá", chave do bônus, valor do nó pequeno (o médio dá o dobro), reservado pra ascensão]
const RAMOS := {
	"arco": [
		["Cadência", Color("#e3b447"), "recarga menor nas habilidades", "recarga", 0.02, false],
		["Precisão", Color("#6fc6ea"), "chance de crítico", "critico", 0.012, false],
		["Furtividade", Color("#8fa4be"), "passos mais rápidos", "passo", 0.015, false],
		["Arcano", Color("#b78cf2"), "ataques com mais alcance", "alcance", 0.02, false],
		["Elementos", Color("#ea7a4c"), "mais dano", "dano", 0.012, false],
		["Destruição", Color("#d6514f"), "ataques maiores", "tamanho", 0.02, false],
		["Escuridão", Color("#5f4b8a"), "reservado: ascensão demoníaca", "dano", 0.0, true],
		["Bênçãos", Color("#e8dca0"), "reservado: ascensão celestial", "vida", 0.0, true],
	],
	"espada": [
		["Defesa", Color("#6fa0d8"), "menos dano recebido", "defesa", 0.008, false],
		["Duelo", Color("#6fc6ea"), "chance de crítico", "critico", 0.012, false],
		["Impacto", Color("#d6514f"), "mais dano", "dano", 0.012, false],
		["Sangramento", Color("#c0392f"), "ataques maiores", "tamanho", 0.02, false],
		["Magia", Color("#b78cf2"), "recarga menor nas habilidades", "recarga", 0.02, false],
		["Luz", Color("#e8dca0"), "reservado: ascensão celestial", "vida", 0.0, true],
		["Sombras", Color("#5f4b8a"), "reservado: ascensão demoníaca", "dano", 0.0, true],
	],
	"adaga": [
		["Velocidade", Color("#e3b447"), "passos mais rápidos", "passo", 0.015, false],
		["Veneno", Color("#8fd45a"), "mais dano", "dano", 0.012, false],
		["Furtividade", Color("#8fa4be"), "chance de crítico", "critico", 0.012, false],
		["Execução", Color("#d6514f"), "ataques maiores", "tamanho", 0.02, false],
		["Ilusões", Color("#b78cf2"), "recarga menor nas habilidades", "recarga", 0.02, false],
		["Sombras", Color("#5f4b8a"), "reservado: ascensão demoníaca", "dano", 0.0, true],
	],
	"cajado": [
		["Elementos", Color("#ea7a4c"), "mais dano", "dano", 0.012, false],
		["Controle", Color("#6fc6ea"), "ataques com mais alcance", "alcance", 0.02, false],
		["Invocação", Color("#8fd45a"), "mais vida", "vida", 4.0, false],
		["Arcano", Color("#b78cf2"), "recarga menor nas habilidades", "recarga", 0.02, false],
		["Luz", Color("#e8dca0"), "reservado: ascensão celestial", "vida", 0.0, true],
		["Abismo", Color("#5f4b8a"), "reservado: ascensão demoníaca", "dano", 0.0, true],
	],
}

static var _cache := {}


static func ramos(arma: String) -> Array:
	return RAMOS[arma]


## id -> nó, de uma arma. O emblema do meio é o nó "c" (sempre aberto). Cada nó:
## id, ramo, k, nome, tipo, custo, nivel_min, pos, ligacoes (ids), bonus {chave: valor}, reservado, cor, disponivel (false = em desenvolvimento).
static func nos(arma: String) -> Dictionary:
	if _cache.has(arma):
		return _cache[arma]
	var r: Array = RAMOS[arma]
	var a0 := PI / 2.0 - TAU * (r.size() - 0.5) / float(r.size())      # o vão entre o último ramo e o primeiro cai embaixo: é por onde sobe o tronco
	var todos := {"c": {"id": "c", "ramo": -1, "k": -1, "nome": "Maestria", "tipo": "emblema", "custo": 0, "nivel_min": 1, "pos": Vector2.ZERO,
		"ligacoes": [], "bonus": {}, "reservado": false, "cor": Color.WHITE, "disponivel": false}}
	for ri in r.size():
		var ramo: Array = r[ri]
		var angulo := a0 + TAU * ri / float(r.size())
		var radial := Vector2(cos(angulo) * 1.32, sin(angulo) * 0.8)          # a árvore é mais larga que alta, como a tela
		var lado := radial.normalized().orthogonal()
		for k in 7:
			var tipo: String = TIPOS[k]
			var id := "r%dn%d" % [ri, k]
			var valor: float = ramo[4] * (2.0 if tipo == "medio" else 1.0)
			var bonus := {}
			if tipo in ["pequeno", "medio"] and not ramo[5]:
				bonus[ramo[3]] = valor
			var nomes := ["%s I", "%s II", "Domínio: %s", "%s III", "Técnica: %s", "Maestria: %s", "Suprema: %s"]
			todos[id] = {"id": id, "ramo": ri, "k": k, "nome": nomes[k] % ramo[0], "tipo": tipo, "custo": CUSTOS[k], "nivel_min": NIVEL_MINIMO[k],
				"pos": radial * RAIOS[k] + lado * (16.0 if k % 2 == 1 else -16.0) * (1.0 if k > 0 else 0.0),
				"ligacoes": ["c" if k == 0 else "r%dn%d" % [ri, k - 1]], "bonus": bonus, "reservado": ramo[5], "cor": ramo[1],
				"disponivel": tipo in ["pequeno", "medio"] and not ramo[5]}
	# o tronco: os 5 passos da trilha da arma (habilidades Q, F, R e passivas), e no fim dele as subclasses
	var passos: Array = Maestria.TRILHAS[arma]["passos"]
	for k in passos.size():
		var passo: Array = passos[k]
		var libera: String = passo[3]
		var id := "t%d" % k
		todos[id] = {"id": id, "ramo": -2, "k": k, "nome": "Passo %d da trilha" % (k + 1), "tipo": "ativa" if libera != "" else "medio", "custo": 1,
			"nivel_min": 1, "pos": Vector2(0.0, 0.8) * (115.0 + 85.0 * k), "ligacoes": ["c" if k == 0 else "t%d" % (k - 1)], "bonus": passo[2],
			"reservado": false, "cor": COR_DO_TRONCO, "disponivel": true, "tronco": true, "subclasse": "",
			"glifo": Jogador.LETRA[libera] if libera != "" else ""}
	var caminhos: Array = Classes.CAMINHOS[arma]
	# as subclasses ficam numa fileira embaixo do fim do tronco, em zigue-zague (os nomes não se atropelam) e dentro do vão entre os ramos
	var espaco := minf(98.0, 700.0 / maxf(1.0, caminhos.size() - 1.0))
	for i in caminhos.size():
		var c: Array = caminhos[i]
		var id := "s%d" % i
		todos[id] = {"id": id, "ramo": -3, "k": i, "nome": c[1], "tipo": "suprema", "custo": 0, "nivel_min": 1,
			"pos": Vector2((i - (caminhos.size() - 1) / 2.0) * espaco, 440.0 + (66.0 if i % 2 == 1 else 0.0)), "ligacoes": ["t%d" % (passos.size() - 1)], "bonus": {},
			"reservado": false, "cor": COR_DA_SUBCLASSE, "disponivel": c[4], "tronco": false, "subclasse": c[0], "glifo": ""}
	# cada nó liga de volta no anterior; e os ramos vizinhos se ligam pelos nós do meio
	for id: String in todos.keys():
		for outro: String in todos[id]["ligacoes"].duplicate():
			if not todos[outro]["ligacoes"].has(id):
				todos[outro]["ligacoes"].append(id)
	for ri in r.size():
		var vizinho := (ri + 1) % r.size()
		if r[ri][5] or r[vizinho][5]:
			continue
		for k: int in LIGA_ENTRE_RAMOS:
			var a := "r%dn%d" % [ri, k]
			var b := "r%dn%d" % [vizinho, k]
			todos[a]["ligacoes"].append(b)
			todos[b]["ligacoes"].append(a)
	_cache[arma] = todos
	return todos


## O nó já está aprendido (ou, no tronco, a trilha já passou dele; numa subclasse, ela é a escolhida)?
static func aprendido(j: Jogador, arma: String, id: String) -> bool:
	if id == "c":
		return true
	var no: Dictionary = nos(arma)[id]
	if no.get("tronco", false):
		return j.trilha[arma] > int(no["k"])
	if no.get("subclasse", "") != "":
		return j.caminho[arma] == no["subclasse"]
	return j.arvore[arma].has(id)


## Pontos gastos numa lista de nós.
static func gasto(arma: String, ids: Array) -> int:
	var total := 0
	var tudo := nos(arma)
	for id: String in ids:
		if tudo.has(id):
			total += int(tudo[id]["custo"])
	return total


static func bonus(arma: String, ids: Array, chave: String) -> float:
	var total := 0.0
	var tudo := nos(arma)
	for id: String in ids:
		if tudo.has(id):
			total += float(tudo[id]["bonus"].get(chave, 0.0))
	return total


## "" se dá pra aprender agora; senão o motivo, curto (o tooltip mostra).
static func motivo(j: Jogador, arma: String, id: String) -> String:
	var tudo := nos(arma)
	if not tudo.has(id) or id == "c":
		return "Não é um nó."
	var no: Dictionary = tudo[id]
	if no.get("tronco", false):                      # a trilha anda um passo de cada vez
		if j.trilha[arma] > int(no["k"]):
			return "Já aprendido."
		if j.trilha[arma] < int(no["k"]):
			return "Aprende antes o passo %d da trilha." % (j.trilha[arma] + 1)
		return "" if j.pontos_de_maestria(arma) >= 1 else "Falta 1 ponto."
	if no.get("subclasse", "") != "":                # subclasse não custa ponto: é escolher o caminho
		if j.caminho[arma] == no["subclasse"]:
			return "É a subclasse escolhida."
		if not no["disponivel"]:
			return "Ainda em desenvolvimento."
		if not j.pode_escolher(arma, no["subclasse"]):
			return "Completa os 5 passos da trilha pra escolher."
		if not j.pode_trocar():
			return "Termina a luta pra trocar de caminho."
		return ""
	if j.arvore[arma].has(id):
		return "Já aprendido."
	if no["reservado"]:
		return "Reservado pra ascensão da arma (ainda não existe)."
	if not no["disponivel"]:
		return "A habilidade deste nó ainda está em desenvolvimento."
	if j.nivel_arma(arma) < int(no["nivel_min"]):
		return "Pede a arma no nível %d." % int(no["nivel_min"])
	var aberto := false
	for lig: String in no["ligacoes"]:
		if aprendido(j, arma, lig):
			aberto = true
	if not aberto:
		return "Aprende primeiro um nó ligado a este."
	if j.pontos_de_maestria(arma) < int(no["custo"]):
		return "Faltam pontos: custa %d." % int(no["custo"])
	return ""


static func comprar(j: Jogador, arma: String, id: String) -> bool:
	if not motivo(j, arma, id).is_empty():
		return false
	var no: Dictionary = nos(arma)[id]
	if no.get("tronco", false):
		return j.evoluir(arma)                       # (evoluir já recalcula e salva)
	if no.get("subclasse", "") != "":
		j.escolher_caminho(arma, no["subclasse"])
		Progresso.salvar(j)
		return true
	j.arvore[arma].append(id)
	j._recalcular()
	Progresso.salvar(j)
	return true


## Devolve todos os pontos da árvore dessa arma. Retorna quantos voltaram.
static func zerar(j: Jogador, arma: String) -> int:
	var devolvidos := gasto(arma, j.arvore[arma])
	j.arvore[arma] = []
	j._recalcular()
	Progresso.salvar(j)
	return devolvidos


## O texto do que um nó dá ("+2% de crítico", "-4% de recarga nas habilidades").
static func texto_do_bonus(bonus: Dictionary) -> String:
	var nomes := {"recarga": "de recarga nas habilidades", "critico": "de chance de crítico", "passo": "de movimento", "alcance": "de alcance dos ataques",
		"dano": "de dano", "tamanho": "de tamanho dos ataques", "defesa": "de defesa", "velocidade": "de velocidade"}
	var partes: Array[String] = []
	for k: String in bonus:
		var v: float = bonus[k]
		if k == "vida":
			partes.append("+%d de vida" % roundi(v))
		else:
			var pct := ("%.1f" % (v * 100.0)).replace(".", ",").trim_suffix(",0")
			partes.append("%s%s%% %s" % ["-" if k == "recarga" else "+", pct, nomes[k]])
	return ", ".join(partes)
