class_name Licencas
## Licenças das guildas. Baú qualquer um abre; a licença é pra masmorra: cada guilda cuida de alguns lugares e,
## sem a licença dela, dá pra entrar mas os guardas da guilda e os monstros vão atrás de ti (a regra de entrada
## entra junto com as masmorras; ver docs/masmorras/guildas-e-masmorras.md). Ficam guardadas no jogador (`licencas`).

const TODAS := {
	"cacador": {"nome": "Licença de Caçador", "guilda": "Guilda dos Caçadores de Oakhaven", "preco": 150, "nivel": 3,
		"texto": "Registro da Guilda dos Caçadores de Oakhaven: dá entrada livre nas masmorras que ela cuida. Sem a licença dá pra entrar, mas os guardas da guilda e os monstros vão caçar quem entrar."},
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
