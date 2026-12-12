class_name Licencas
## Licenças da Guilda de Oakhaven. Quem fica forte compra o direito de abrir baús trancados,
## inspecionar ruínas e abrir os selados. Ficam guardadas no jogador (`licencas`).

const TODAS := {
	"arrombador": {"nome": "Licença de Arrombador", "preco": 120, "nivel": 3,
		"texto": "Abre baús trancados (cadeado). Os trancados guardam peças melhores."},
	"explorador": {"nome": "Licença de Explorador", "preco": 260, "nivel": 6,
		"texto": "Permite inspecionar ruínas, carroças e restos de aventureiros pelo mundo."},
	"mestre": {"nome": "Licença de Mestre da Guilda", "preco": 900, "nivel": 14, "requer": ["arrombador", "explorador"],
		"texto": "Abre os baús selados, os melhores do mapa. Pede as outras duas licenças."},
}


static func tem(j: Jogador, id: String) -> bool:
	return j.licencas.get(id, false)


## "" se pode comprar; senão o motivo.
static func impedimento(j: Jogador, id: String) -> String:
	var l: Dictionary = TODAS[id]
	if tem(j, id):
		return "Você já tem essa licença."
	for outra: String in l.get("requer", []):
		if not tem(j, outra):
			return "Antes é preciso ter a %s." % TODAS[outra]["nome"]
	if j.nivel < l["nivel"]:
		return "A Guilda só vende essa licença a partir do nível %d." % l["nivel"]
	if j.moedas < l["preco"]:
		return "Faltam %d moedas." % (l["preco"] - j.moedas)
	return ""


## Compra: devolve "" se deu certo, senão o motivo.
static func comprar(j: Jogador, id: String) -> String:
	var motivo := impedimento(j, id)
	if not motivo.is_empty():
		return motivo
	j.moedas -= TODAS[id]["preco"]
	j.licencas[id] = true
	j.avisar.emit("%s comprada" % TODAS[id]["nome"], Color("#8fe08f"))
	Progresso.salvar(j)
	return ""
