class_name Missoes
## As missões e as regras delas. O que o jogador já fez fica em Jogador.missoes:
## id → {"estado": "ativa" ou "feita", "conta": n, "vezes": quantas entregas}.
##
## Objetivos: {"matar": etiqueta, "quanto": n} (ver Lobo.etiquetas), {"falar": pessoa}
## ou {"minerio": n} (entrega o minério). "entrega" = quem recebe (padrão: quem deu).

const TODAS := {
	# ------------------------------------------------ Oakhaven
	"lobos": {"npc": "brenna", "nome": "Lobos na trilha", "nivel": 1,
		"texto": "Os lobos desceram até a trilha e ninguém mais passa pro norte. Derruba seis e a gente volta a respirar.",
		"fim": "Já dá pra ouvir passarinho na trilha outra vez. Toma, tu mereceu.",
		"obj": {"matar": "lobo", "quanto": 6}, "que": "lobos",
		"premio": {"xp": 120, "moedas": 40, "pocoes": {"vida": 2}}},
	"alfa": {"npc": "brenna", "nome": "O alfa da matilha", "nivel": 5, "requer": "lobos",
		"texto": "Matilha sem cabeça se espalha. Procura o alfa, o grandão que uiva, e acaba com ele.",
		"fim": "Sem o alfa eles vão pensar duas vezes. Esse anel era do meu pai.",
		"obj": {"matar": "lobo_alfa", "quanto": 1}, "que": "alfa",
		"premio": {"xp": 220, "moedas": 70, "item": 1}},
	"recado": {"npc": "brenna", "entrega": "aldren", "nome": "Recado pra Ironford", "nivel": 8, "requer": "lobos",
		"texto": "O Capitão Aldren, em Ironford, precisa saber que os bandidos estão rondando. Vai pro oeste e conta pra ele.",
		"fim": "Brenna mandou? Então a coisa tá feia mesmo. Obrigado por vir.",
		"obj": {"falar": "aldren"}, "que": "falar com o Capitão Aldren",
		"premio": {"xp": 150, "moedas": 40}},
	"toca": {"npc": "brenna", "nome": "Olhos na toca", "nivel": 10, "requer": "alfa",
		"texto": "No fundo da Mata Funda tem uma toca. O que mora lá não é lobo. Se tu voltar vivo, a vila te deve uma.",
		"fim": "Tu mataste o lobisomem... Vão cantar isso no salão por um ano.",
		"obj": {"matar": "lobisomem", "quanto": 1}, "que": "lobisomem",
		"premio": {"xp": 900, "moedas": 250, "item": 2}},

	"sapos": {"npc": "tobias", "nome": "Coaxar no pântano", "nivel": 7,
		"texto": "Os sapos do pântano, lá no leste da floresta, cresceram demais. Três a menos e eu volto a pescar.",
		"fim": "Silêncio. Que coisa boa. Leva essas poções, eu faço em casa.",
		"obj": {"matar": "sapo", "quanto": 3}, "que": "sapos",
		"premio": {"xp": 200, "moedas": 60, "pocoes": {"velocidade": 2}}},
	"aguas": {"npc": "tobias", "nome": "Águas agitadas", "nivel": 9, "requer": "sapos",
		"texto": "A água do pântano anda levantando sozinha. Desfaz dois desses espíritos antes que subam o rio.",
		"fim": "A água assentou. Tu leva jeito pra isso.",
		"obj": {"matar": "espirito", "quanto": 2}, "que": "espíritos da água",
		"premio": {"xp": 320, "moedas": 90, "pocoes": {"resistencia": 1}}},
	"arvore": {"npc": "tobias", "nome": "A árvore que anda", "nivel": 12, "requer": "aguas",
		"texto": "Tem uma árvore no pântano que muda de lugar de noite. Derruba ela. Bate de longe se puder.",
		"fim": "Lenha pro inverno inteiro. Isso aqui eu achei preso nas raízes dela.",
		"obj": {"matar": "arvore", "quanto": 1}, "que": "árvore anciã",
		"premio": {"xp": 600, "moedas": 160, "item": 2}},
	"peles": {"npc": "tobias", "nome": "Contrato: peles de lobo", "nivel": 1, "repete": true,
		"texto": "Sempre tem comprador pra pele. Oito lobos e eu te pago. Pode repetir quando quiser.",
		"fim": "Bela pelagem. Volta quando quiser mais trabalho.",
		"obj": {"matar": "lobo", "quanto": 8}, "que": "lobos",
		"premio": {"xp": 160, "moedas": 80}},

	# ------------------------------------------------ Ironford
	"estrada": {"npc": "aldren", "nome": "Estrada tomada", "nivel": 12,
		"texto": "Os bandidos fizeram acampamento a oeste da floresta e cobram pedágio de quem passa. Quero cinco a menos.",
		"fim": "Os mercadores já voltaram a passar. Ironford paga o que deve.",
		"obj": {"matar": "bandido", "quanto": 5}, "que": "bandidos",
		"premio": {"xp": 700, "moedas": 180, "minerio": 4}},
	"capitao": {"npc": "aldren", "nome": "A cabeça do bando", "nivel": 15, "requer": "estrada",
		"texto": "Sem o líder eles se matam entre si. Encontra o capitão no acampamento e resolve isso.",
		"fim": "Então acabou o reinado dele. Escolhe uma peça do meu arsenal, essa é boa.",
		"obj": {"matar": "capitao", "quanto": 1}, "que": "capitão dos bandidos",
		"premio": {"xp": 1100, "moedas": 300, "item": 2}},
	"patrulha": {"npc": "aldren", "nome": "Contrato: limpar a estrada", "nivel": 12, "repete": true,
		"texto": "Bandido nasce que nem mato. Seis a menos, pago por rodada.",
		"fim": "Estrada limpa por hoje.",
		"obj": {"matar": "bandido", "quanto": 6}, "que": "bandidos",
		"premio": {"xp": 450, "moedas": 150, "minerio": 3}},

	# ------------------------------------------------ Mistwatch
	"elfos": {"npc": "selene", "nome": "Sombras no bosque", "nivel": 18,
		"texto": "Os elfos negros estão apagando as luzes do santuário, uma por uma. Quatro deles a menos e eu seguro o resto.",
		"fim": "As luzes voltaram a firmar. Mistwatch lembra de quem ajuda.",
		"obj": {"matar": "elfo", "quanto": 4}, "que": "elfos negros",
		"premio": {"xp": 1400, "moedas": 320, "minerio": 5}},
	"arcanistas": {"npc": "selene", "nome": "As vozes no escuro", "nivel": 20, "requer": "elfos",
		"texto": "Quem comanda são os arcanistas. Enquanto eles murmurarem, a névoa não baixa. Cala três.",
		"fim": "Silêncio no bosque. Guardei isto pra alguém que voltasse de lá.",
		"obj": {"matar": "arcanista", "quanto": 3}, "que": "arcanistas",
		"premio": {"xp": 1700, "moedas": 400, "item": 3}},
	"aviso": {"npc": "selene", "entrega": "durgan", "nome": "Notícias pras montanhas", "nivel": 20, "requer": "elfos",
		"texto": "Os anões precisam saber que o bosque está se mexendo. Procura Durgan na forja, nas montanhas do oeste.",
		"fim": "Elfo andando de noite, é? Vou mandar trancar o portão. Obrigado, grandão.",
		"obj": {"falar": "durgan"}, "que": "falar com Durgan",
		"premio": {"xp": 500, "moedas": 120}},
	"bosque": {"npc": "selene", "nome": "Contrato: bosque sombrio", "nivel": 18, "repete": true,
		"texto": "Sempre voltam. Cinco elfos por contrato.",
		"fim": "Mais uma noite tranquila.",
		"obj": {"matar": "elfo", "quanto": 5}, "que": "elfos negros",
		"premio": {"xp": 900, "moedas": 260, "minerio": 5}},

	# ------------------------------------------------ Anões
	"ferro": {"npc": "durgan", "nome": "Ferro pra forja", "nivel": 20,
		"texto": "Minha forja tá com fome. Me traz doze de minério e eu faço uma peça pra ti.",
		"fim": "Isso é minério bom. Segura aqui, saiu quente.",
		"obj": {"minerio": 12}, "que": "minério",
		"premio": {"xp": 600, "moedas": 200, "item": 3}},
	"ogros": {"npc": "durgan", "nome": "Pedreira ocupada", "nivel": 24,
		"texto": "Os ogros sentaram na nossa pedreira, no norte do leste. Quatro no chão e a gente volta a cavar.",
		"fim": "HA! Quatro! Bebe comigo depois. Toma o teu.",
		"obj": {"matar": "ogro", "quanto": 4}, "que": "ogros",
		"premio": {"xp": 2000, "moedas": 500, "minerio": 8}},
	"quebra": {"npc": "durgan", "nome": "Quebra-ossos", "nivel": 28, "requer": "ogros",
		"texto": "Agora é pra assustar eles de vez. Oito ogros. Se conseguir, te dou a melhor coisa que eu tenho.",
		"fim": "Nunca vi um humano fazer isso. É tua.",
		"obj": {"matar": "ogro", "quanto": 8}, "que": "ogros",
		"premio": {"xp": 3000, "moedas": 800, "item": 4}},
	"pedreira": {"npc": "durgan", "nome": "Contrato: pedreira", "nivel": 24, "repete": true,
		"texto": "Quando tiver sobrando coragem, tem sempre mais ogro. Quatro por contrato.",
		"fim": "Pedreira limpa, caneca cheia.",
		"obj": {"matar": "ogro", "quanto": 4}, "que": "ogros",
		"premio": {"xp": 1200, "moedas": 350, "minerio": 8}},
}


static func entrega_em(id: String) -> String:
	return TODAS[id].get("entrega", TODAS[id]["npc"])


static func quanto(id: String) -> int:
	var obj: Dictionary = TODAS[id]["obj"]
	return obj.get("minerio", obj.get("quanto", 1))


## "travada", "nova", "ativa", "pronta" ou "feita".
static func estado(j: Jogador, id: String) -> String:
	var salvo: Dictionary = j.missoes.get(id, {})
	if salvo.get("estado", "") == "ativa":
		return "pronta" if feito(j, id) >= quanto(id) else "ativa"
	if salvo.get("estado", "") == "feita" and not TODAS[id].get("repete", false):
		return "feita"
	var antes: String = TODAS[id].get("requer", "")
	if not antes.is_empty() and j.missoes.get(antes, {}).get("vezes", 0) == 0:
		return "travada"
	return "nova"


## Quanto do objetivo já foi feito.
static func feito(j: Jogador, id: String) -> int:
	if TODAS[id]["obj"].has("minerio"):
		return mini(j.minerio, quanto(id))
	return j.missoes.get(id, {}).get("conta", 0)


static func progresso(j: Jogador, id: String) -> String:
	if TODAS[id]["obj"].has("falar"):
		return ""
	return "%d/%d" % [feito(j, id), quanto(id)]


static func aceitar(j: Jogador, id: String) -> bool:
	if estado(j, id) != "nova":
		return false
	j.missoes[id] = {"estado": "ativa", "conta": 0, "vezes": j.missoes.get(id, {}).get("vezes", 0)}
	Progresso.salvar(j)
	return true


## Entrega e devolve o texto do prêmio (vazio = ainda não dá).
static func entregar(j: Jogador, id: String) -> String:
	if estado(j, id) != "pronta":
		return ""
	var obj: Dictionary = TODAS[id]["obj"]
	if obj.has("minerio"):
		j.minerio -= obj["minerio"]
	j.missoes[id] = {"estado": "feita", "conta": 0, "vezes": j.missoes[id].get("vezes", 0) + 1}
	var premio: Dictionary = TODAS[id]["premio"]
	j.moedas += premio.get("moedas", 0)
	j.minerio += premio.get("minerio", 0)
	for qual: String in premio.get("pocoes", {}):
		j.pocoes[qual] = mini(Comerciante.MAXIMO_DE_POCOES, j.pocoes[qual] + premio["pocoes"][qual])
	if premio.has("item"):
		j.pegar_item(Itens.criar(Itens.ESPACOS.pick_random(), premio["item"], j.nivel))
	if premio.has("xp"):
		j.ganhar_xp(premio["xp"], j.nivel)          # nível igual: ganha o valor cheio
	Progresso.salvar(j)
	return texto_do_premio(id)


static func texto_do_premio(id: String) -> String:
	var premio: Dictionary = TODAS[id]["premio"]
	var partes := PackedStringArray()
	if premio.has("xp"):
		partes.append("%d XP" % premio["xp"])
	if premio.has("moedas"):
		partes.append("%d moedas" % premio["moedas"])
	if premio.has("minerio"):
		partes.append("%d de minério" % premio["minerio"])
	for qual: String in premio.get("pocoes", {}):
		partes.append("%d× %s" % [premio["pocoes"][qual], Comerciante.POCOES[qual][0].to_lower()])
	if premio.has("item"):
		partes.append("uma peça %s" % ["comum", "incomum", "rara", "épica", "lendária"][premio["item"]])
	return ", ".join(partes)


## Um inimigo caiu: conta pra quem pede ele.
static func contar(j: Jogador, etiquetas: Array) -> void:
	for id: String in j.missoes:
		if not TODAS.has(id) or j.missoes[id].get("estado", "") != "ativa":
			continue
		var obj: Dictionary = TODAS[id]["obj"]
		if not obj.has("matar") or not etiquetas.has(obj["matar"]) or j.missoes[id]["conta"] >= quanto(id):
			continue
		j.missoes[id]["conta"] += 1
		if j.missoes[id]["conta"] >= quanto(id):
			j.avisar.emit("%s: pronta! Volta pra %s" % [TODAS[id]["nome"], Povo.nome_de(entrega_em(id))], Color("#ffd86a"))
		else:
			j.avisar.emit("%s  %s" % [TODAS[id]["nome"], progresso(j, id)], Color(0.9, 0.9, 0.8))


## Conversou com alguém: cumpre os recados pra essa pessoa.
static func falar(j: Jogador, pessoa: String) -> void:
	for id: String in j.missoes:
		if TODAS.has(id) and j.missoes[id].get("estado", "") == "ativa" and TODAS[id]["obj"].get("falar", "") == pessoa:
			j.missoes[id]["conta"] = 1


## O que aparece em cima da pessoa: "?" tem entrega, "!" tem missão nova, "…" em andamento.
static func marcador(j: Jogador, pessoa: String) -> String:
	var nova := false
	var andando := false
	for id: String in TODAS:
		var onde := estado(j, id)
		if onde == "pronta" and entrega_em(id) == pessoa:
			return "?"
		if TODAS[id]["npc"] == pessoa:
			# contrato repetível não fica chamando atenção
			nova = nova or (onde == "nova" and not TODAS[id].get("repete", false))
			andando = andando or onde == "ativa"
	return "!" if nova else ("…" if andando else "")


static func ativas(j: Jogador) -> Array:
	return TODAS.keys().filter(func(id): return estado(j, id) in ["ativa", "pronta"])
