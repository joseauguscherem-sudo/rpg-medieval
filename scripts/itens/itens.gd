class_name Itens
## Peças de equipamento que os monstros deixam cair. Cada peça é um dicionário simples,
## fácil de salvar: {espaco, raridade, nivel, nome, bonus: {vida, vigor, dano, defesa, critico}}.

const ESPACOS := ["capacete", "colete", "luvas", "capa", "botas", "anel", "brinco", "escudo", "acessorio", "mochila"]
const NOMES_ESPACO := {"capacete": "Capacete", "colete": "Colete", "luvas": "Luvas", "capa": "Capa", "acessorio": "Acessório",
	"botas": "Botas", "anel": "Anel", "brinco": "Brincos", "escudo": "Escudo", "mochila": "Mochila"}
const RARIDADES := ["Comum", "Incomum", "Raro", "Épico", "Lendário", "Mítico"]
const CORES: Array[Color] = [Color("#d8d8d0"), Color("#7fd46a"), Color("#5aa6f5"), Color("#c084f5"), Color("#ffae3b"), Color("#ff4d6d")]
const PESOS := [62.0, 25.0, 9.0, 3.2, 0.8, 0.12]
const FORCA_DA_RARIDADE := [1.0, 1.5, 2.1, 2.9, 4.0, 5.5]

## espaço → [nomes possíveis], {bônus de base}
const BASES := {
	"capacete": [["Capuz de couro", "Elmo de ferro", "Máscara de caçador"], {"vida": 8.0, "defesa": 0.012}],
	"colete": [["Gibão de couro", "Cota de malha", "Peitoral de aço"], {"vida": 14.0, "defesa": 0.020}],
	"luvas": [["Luvas de couro", "Manoplas", "Braçadeiras de arqueiro"], {"dano": 0.025, "critico": 0.010}],
	"capa": [["Capa de viajante", "Manto da mata", "Capa das sombras"], {"vigor": 10.0, "vida": 4.0}],
	"botas": [["Botas de viagem"], {"vigor": 4.0}],
	"anel": [["Anel de cobre"], {"critico": 0.005}],
	"brinco": [["Brincos de cobre"], {"vigor": 3.0}],
	"escudo": [["Escudo de treino"], {"defesa": 0.008}],
	"acessorio": [["Anel de osso", "Colar de presa", "Amuleto da lua"], {"dano": 0.018, "critico": 0.018}],
	"mochila": [["Bolsa de couro", "Mochila de viajante", "Mochila de aventureiro"], {"capacidade": 6.0}],      # espaços a mais na mochila
}
## O teto de espaços que uma mochila só dá (várias peças não somam: só há um espaço de mochila).
const CAPACIDADE_MAXIMA := 60.0


## "minimo" é a pior raridade que pode sair; a sorte puxa pras melhores.
static func sortear(nivel: int, sorte: int, minimo := 0) -> Dictionary:
	var pesos := []
	var total := 0.0
	for r in PESOS.size():
		var p: float = 0.0 if r < minimo else PESOS[r] * (1.0 + 0.08 * sorte * r)
		pesos.append(p)
		total += p
	var sorteio := randf() * total
	var raridade := minimo
	for r in pesos.size():
		sorteio -= pesos[r]
		if pesos[r] > 0.0 and sorteio <= 0.0:
			raridade = r
			break
	return criar(ESPACOS.pick_random(), raridade, nivel)


static func criar(espaco: String, raridade: int, nivel: int) -> Dictionary:
	var base: Array = BASES[espaco]
	var escala: float = FORCA_DA_RARIDADE[raridade] * (1.0 + 0.07 * maxi(0, nivel - 1))
	var bonus := {}
	for chave in base[1]:
		var v: float = base[1][chave] * escala * randf_range(0.85, 1.15)
		if chave == "capacidade":
			bonus[chave] = minf(CAPACIDADE_MAXIMA, roundf(v))
		else:
			bonus[chave] = roundf(v) if chave in ["vida", "vigor"] else float("%.4f" % snappedf(v, 0.005))   # sem ruído de ponto flutuante (o save arredonda)
	var nomes: Array = base[0]
	var peca := {"espaco": espaco, "raridade": raridade, "nivel": nivel,
		"nome": nomes.pick_random(), "bonus": bonus}
	Dons.dar(peca)                                          # dom único (acessórios, de Épico pra cima) e classe divina ou amaldiçoada (qualquer peça, de Épico pra cima)
	return peca


const MELHORIA_MAXIMA := 5


static func custo_de_melhoria(item: Dictionary) -> Dictionary:
	var n := int(item.get("melhoria", 0)) + 1
	return {"moedas": n * 60, "minerio": n * 3}


## Reforço do ferreiro: +12% nos bônus bons (penalidades não crescem).
static func melhorar(item: Dictionary) -> void:
	item["melhoria"] = int(item.get("melhoria", 0)) + 1
	var bonus: Dictionary = item.get("bonus", {}).duplicate()
	for chave in bonus:
		if bonus[chave] > 0.0:
			bonus[chave] *= 1.12
	item["bonus"] = bonus


## Um número só pra comparar duas peças do mesmo espaço.
static func poder(item: Dictionary) -> float:
	var b: Dictionary = item.get("bonus", {})
	return b.get("vida", 0.0) / 10.0 + b.get("vigor", 0.0) / 14.0 + b.get("dano", 0.0) * 30.0 \
		+ b.get("defesa", 0.0) * 35.0 + b.get("critico", 0.0) * 25.0 + b.get("velocidade", 0.0) * 30.0 + b.get("recarga", 0.0) * 25.0 \
		+ b.get("alcance", 0.0) * 25.0 + b.get("tamanho", 0.0) * 20.0 + b.get("capacidade", 0.0) / 2.0 \
		+ (4.0 if not Dons.da_peca(item).is_empty() else 0.0)


static func preco_de_venda(item: Dictionary) -> int:
	return roundi(4.0 * FORCA_DA_RARIDADE[item["raridade"]] * (1.0 + 0.1 * item["nivel"]))


static func titulo(item: Dictionary) -> String:
	var nome: String = item["nome"]
	if item.has("divindade"):
		nome += " · " + Dons.rotulo_divino(item)
	return "%s  (%s, nv %d)" % [nome, RARIDADES[item["raridade"]].to_lower(), item["nivel"]]


## 0.042 → "+4,2" (com sinal e vírgula).
static func _pct(v: float) -> String:
	return ("%+.1f" % (v * 100.0)).replace(".", ",").trim_suffix(",0")


## Cada bônus numa linha ("+34 vida", "+2,4% dano"...), sem o dom e a classe.
static func linhas(item: Dictionary) -> Array[String]:
	var partes: Array[String] = []
	var b: Dictionary = item["bonus"]
	if b.has("vida"):
		partes.append("%+d vida" % b["vida"])
	if b.has("vigor"):
		partes.append("%+d fôlego" % b["vigor"])
	if b.has("dano"):
		partes.append("%s%% dano" % _pct(b["dano"]))
	if b.has("defesa"):
		partes.append("%s%% defesa" % _pct(b["defesa"]))
	if b.has("critico"):
		partes.append("%s%% crítico" % _pct(b["critico"]))
	if b.has("passo"):
		var passo := roundi(b["passo"] * 100.0)
		partes.append("%+d%% movimento" % passo)
	if b.has("velocidade"):
		partes.append("%s%% velocidade" % _pct(b["velocidade"]))
	if b.has("recarga"):
		partes.append("%s%% recarga" % _pct(b["recarga"]))
	if b.has("alcance"):
		partes.append("%s%% alcance dos ataques" % _pct(b["alcance"]))
	if b.has("tamanho"):
		partes.append("%s%% tamanho dos ataques" % _pct(b["tamanho"]))
	if b.has("capacidade"):
		partes.append("%+d espaços na mochila" % roundi(b["capacidade"]))
	return partes


static func resumo(item: Dictionary) -> String:
	var partes: Array = linhas(item)
	var dom := Dons.resumo(item)
	if not dom.is_empty():
		partes.append(dom)
	return " · ".join(partes)


## O desenho da peça: o ícone próprio (peças da Forja) ou o do espaço (assets/interface/itens, em tons de aço pra pintar pela raridade).
static func icone(peca: Dictionary) -> Texture2D:
	var proprio := Forja.icone(peca)
	if proprio != null:
		return proprio
	return icone_do_espaco(peca.get("espaco", ""))


static func icone_do_espaco(espaco: String) -> Texture2D:
	var caminho := "res://assets/interface/itens/%s.png" % espaco
	return load(caminho) as Texture2D if ResourceLoader.exists(caminho, "Texture2D") else null
