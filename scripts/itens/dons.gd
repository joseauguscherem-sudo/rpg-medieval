class_name Dons
## Poderes das peças. Peça Comum, Incomum e Rara é só número (vida, dano...). O poder aparece de Épico pra cima:
##  - Dom único (só anel, brincos, acessório e capa): vale sozinho ao vestir, sem tecla nem recarga.
##    Chance por raridade em CHANCE_DO_DOM: Épico alguns (e fraquinho), Lendário quase todos, Mítico alguns (e forte).
##  - Classe divina ou amaldiçoada (qualquer peça): abençoada por uma das 6 divindades, dá bônus e aumenta o
##    alcance e o tamanho dos ataques; a amaldiçoada dá mais, mas cobra um preço. Chance em CHANCE_DE_CLASSE.

const ESPACOS := ["anel", "brinco", "acessorio", "capa"]
const FORCA := [1.0, 1.0, 1.0, 1.2, 2.0, 3.0]          # quanto a raridade reforça o dom: Épico fraquinho, Mítico forte
const CHANCE_DO_DOM := [0.0, 0.0, 0.0, 0.35, 0.80, 0.50]    # Comum, Incomum, Raro, Épico, Lendário, Mítico
const CHANCE_DE_CLASSE := [0.0, 0.0, 0.0, 0.06, 0.18, 0.40]
const CHANCE_DE_MALDICAO := 0.38
## Bônus de alcance e de tamanho dos ataques de cada classe (crescem com a raridade e o nível da peça).
const CLASSES := {"divina": {"alcance": 0.05, "tamanho": 0.07}, "amaldicoada": {"alcance": 0.10, "tamanho": 0.14}}

## id → nome, espaço, raridade mínima, o que faz (o {n} vira o número, conforme a força da peça)
const TODOS := {
	"dash_infinito": {"nome": "Pés de vento", "espaco": "anel", "min": 4,
		"texto": "O dash não gasta fôlego e não tem espera: tu pode usar quantas vezes quiser."},
	"olho_certeiro": {"nome": "Olho certeiro", "espaco": "anel", "min": 3,
		"texto": "+{n}% de chance de golpe crítico."},
	"sede_de_sangue": {"nome": "Sede de sangue", "espaco": "anel", "min": 3,
		"texto": "Cada inimigo derrotado te cura {n}% da vida."},
	"folego_infinito": {"nome": "Fôlego de dragão", "espaco": "brinco", "min": 4,
		"texto": "Correr e esquivar não gastam fôlego."},
	"regeneracao": {"nome": "Regeneração", "espaco": "brinco", "min": 3,
		"texto": "Recupera {n}% da vida por segundo (bem menos durante a luta)."},
	"fortuna": {"nome": "Fortuna", "espaco": "brinco", "min": 3,
		"texto": "+{n}% de moedas e +{m}% de experiência ao derrotar inimigos."},
	"pele_de_pedra": {"nome": "Pele de pedra", "espaco": "acessorio", "min": 3,
		"texto": "Tu leva {n}% menos dano."},
	"salto_duplo": {"nome": "Salto duplo", "espaco": "acessorio", "min": 3,
		"texto": "Dá pra pular uma segunda vez no ar."},
	"segunda_chance": {"nome": "Segunda chance", "espaco": "acessorio", "min": 4,
		"texto": "Um golpe que te mataria te deixa com {n}% da vida. Volta a funcionar depois de {m} s."},
	"passo_de_vento": {"nome": "Passo de vento", "espaco": "capa", "min": 3,
		"texto": "+{n}% de velocidade."},
	"sombra": {"nome": "Sombra", "espaco": "capa", "min": 3,
		"texto": "Os inimigos te percebem {n}% mais perto."},
	"olhos_do_cacador": {"nome": "Olhos do caçador", "espaco": "capa", "min": 3,
		"texto": "Vasculha baús {n}% mais rápido e pega itens do chão de mais longe."},
}

## divindade → [bônus da bênção, bônus da maldição, preço da maldição]. Os números crescem com a peça.
const DIVINDADES := {
	"korgar": [{"dano": 0.010}, {"dano": 0.017}, {"vida": -3.0}],
	"vaelith": [{"critico": 0.009}, {"critico": 0.016}, {"defesa": -0.006}],
	"zephyra": [{"velocidade": 0.008}, {"velocidade": 0.015}, {"vigor": -3.0}],
	"mystral": [{"recarga": 0.012}, {"recarga": 0.022}, {"vida": -3.0}],
	"solon": [{"defesa": 0.010}, {"defesa": 0.018}, {"velocidade": -0.008}],
	"aetherion": [{"vida": 3.0, "vigor": 2.0, "dano": 0.005}, {"vida": 5.0, "vigor": 3.0, "dano": 0.009}, {"critico": -0.006}],
}


static func do_espaco(espaco: String, raridade: int) -> Array:
	return TODOS.keys().filter(func(id): return TODOS[id]["espaco"] == espaco and TODOS[id]["min"] <= raridade)


static func sortear(espaco: String, raridade: int) -> String:
	return do_espaco(espaco, raridade).pick_random()


## Chamado quando a peça nasce: o dom (se a raridade der) e, às vezes, a classe divina ou amaldiçoada.
static func dar(peca: Dictionary) -> void:
	var r: int = peca["raridade"]
	peca["dom"] = ""
	if ESPACOS.has(peca["espaco"]) and randf() < CHANCE_DO_DOM[r]:
		peca["dom"] = sortear(peca["espaco"], r)
	if randf() < CHANCE_DE_CLASSE[r]:
		aplicar_divindade(peca, DIVINDADES.keys().pick_random(), randf() < CHANCE_DE_MALDICAO)


static func aplicar_divindade(peca: Dictionary, id: String, amaldicoado: bool) -> void:
	peca["divindade"] = id
	peca["amaldicoado"] = amaldicoado
	var escala := minf(5.0, Itens.FORCA_DA_RARIDADE[peca["raridade"]] * (1.0 + 0.07 * maxi(0, peca["nivel"] - 1)))
	var dados: Array = DIVINDADES[id]
	var bonus: Dictionary = peca["bonus"]
	for chave: String in dados[1 if amaldicoado else 0]:
		_somar(bonus, chave, _arredondar(chave, dados[1 if amaldicoado else 0][chave] * escala))
	if amaldicoado:
		for chave: String in dados[2]:
			_somar(bonus, chave, _arredondar(chave, dados[2][chave] * escala))
	var classe: Dictionary = CLASSES["amaldicoada" if amaldicoado else "divina"]
	for chave: String in classe:
		_somar(bonus, chave, snappedf(minf(chave_teto(chave), classe[chave] * escala), 0.005))
	peca["bonus"] = bonus


## Teto do bônus de classe de uma só peça (várias peças somam, e o jogador limita o total).
static func chave_teto(chave: String) -> float:
	return 0.30 if chave == "alcance" else 0.45


## Soma um bônus sem deixar ruído de ponto flutuante (0,30000000000000004): o arquivo de save arredonda
## e a peça carregada deixava de ser igual à que foi salva.
static func _somar(bonus: Dictionary, chave: String, v: float) -> void:
	bonus[chave] = float("%.4f" % (bonus.get(chave, 0.0) + v))


static func _arredondar(chave: String, v: float) -> float:
	return roundf(v) if chave in ["vida", "vigor"] else snappedf(v, 0.002)


## O dom da peça ("" se não tem). Peça de antes dos dons que não é de Épico pra cima perde o dom antigo.
static func da_peca(peca: Dictionary) -> String:
	if not peca.has("espaco") or not ESPACOS.has(peca["espaco"]):
		return ""
	if not peca.has("dom") or not TODOS.has(peca["dom"]) or int(peca.get("raridade", 0)) < 3:
		peca["dom"] = ""
	return peca["dom"]


## Quanto a peça reforça o dom: sobe com a raridade, e a bênção ou a maldição aumentam.
static func forca(peca: Dictionary) -> float:
	var f: float = FORCA[peca["raridade"]]
	if peca.has("divindade"):
		f *= 1.35 if peca.get("amaldicoado", false) else 1.2
	return f


static func rotulo_divino(peca: Dictionary) -> String:
	if not peca.has("divindade"):
		return ""
	return "Classe %s · %s" % ["amaldiçoada" if peca.get("amaldicoado", false) else "divina", Divindades.rotulo(peca["divindade"], peca.get("amaldicoado", false))]


static func cor_divina(peca: Dictionary) -> Color:
	return Divindades.cor(peca["divindade"], peca.get("amaldicoado", false)) if peca.has("divindade") else Color.WHITE


# ---------------------------------------------------------------- números de cada dom

static func numeros(id: String, f: float, raridade: int) -> Dictionary:
	match id:
		"olho_certeiro":
			return {"n": 4.0 * f}
		"sede_de_sangue":
			return {"n": minf(15.0, 2.5 * f)}
		"regeneracao":
			return {"n": 0.5 * f}
		"fortuna":
			return {"n": 15.0 * f, "m": 10.0 * f}
		"pele_de_pedra":
			return {"n": minf(40.0, 3.5 * f)}
		"segunda_chance":
			return {"n": 25.0 + 5.0 * raridade, "m": maxf(60.0, 160.0 - 18.0 * raridade)}
		"passo_de_vento":
			return {"n": minf(30.0, 4.5 * f)}
		"sombra":
			return {"n": minf(55.0, 8.0 * f)}
		"olhos_do_cacador":
			return {"n": minf(100.0, 14.0 * f)}
	return {}


static func texto_do_dom(peca: Dictionary) -> String:
	var id := da_peca(peca)
	if id.is_empty():
		return ""
	var t: String = TODOS[id]["texto"]
	var n := numeros(id, forca(peca), peca["raridade"])
	for chave: String in n:
		t = t.replace("{%s}" % chave, String.num(n[chave], 1 if n[chave] < 10.0 else 0).replace(".", ","))
	return t


## Uma linha curta pra lista: "Dom: Pés de vento · Bênção de Solon".
static func resumo(peca: Dictionary) -> String:
	var id := da_peca(peca)
	var s := ""
	if not id.is_empty():
		s = "Dom: " + TODOS[id]["nome"]
	if peca.has("divindade"):
		s += (" · " if not s.is_empty() else "") + rotulo_divino(peca)
	return s


## Descrição completa (dica da peça).
static func descricao(peca: Dictionary) -> String:
	var id := da_peca(peca)
	var s := ""
	if not id.is_empty():
		s = "Dom único — %s: %s" % [TODOS[id]["nome"], texto_do_dom(peca)]
	if peca.has("divindade"):
		var maldita: bool = peca.get("amaldicoado", false)
		s += "%s%s%s" % ["\n" if not s.is_empty() else "", rotulo_divino(peca), "  (alcance e tamanho maiores, mas cobra um preço)" if maldita else "  (alcance e tamanho dos ataques maiores)"]
	return s
