class_name Progresso
## Guarda nível, XP e atributos no PC. Só liga no jogo de verdade (não em testes nem capturas).

static var ativo := false
static var arquivo := "user://progresso.cfg"


static func salvar(j: Jogador) -> void:
	if not ativo:
		return
	var c := ConfigFile.new()
	for campo in ["nivel", "xp", "pontos", "atributos", "moedas", "maestria", "arvore", "equipamento", "inventario", "caminho", "trilha", "minerio", "pocoes", "missoes", "licencas", "baus", "montarias", "montaria_ativa", "terrenos", "casa_ativa"]:
		c.set_value("jogador", campo, j.get(campo))
	if j.arma_escolhida:
		c.set_value("jogador", "arma", j.arma)
	# grava num arquivo à parte e só então troca; guarda o anterior como reserva
	if c.save(arquivo + ".tmp") != OK:
		return
	if FileAccess.file_exists(arquivo):
		DirAccess.copy_absolute(arquivo, arquivo + ".bak")
	DirAccess.rename_absolute(arquivo + ".tmp", arquivo)


static func carregar(j: Jogador) -> void:
	if not ativo:
		return
	var c := ConfigFile.new()
	if c.load(arquivo) != OK:
		if FileAccess.file_exists(arquivo):
			DirAccess.copy_absolute(arquivo, arquivo + ".corrompido")
			push_warning("Progresso ilegível; tentando a cópia de segurança")
		c = ConfigFile.new()
		if c.load(arquivo + ".bak") != OK:
			return
	j.nivel = c.get_value("jogador", "nivel", 1)
	j.xp = c.get_value("jogador", "xp", 0)
	j.pontos = c.get_value("jogador", "pontos", 0)
	j.moedas = c.get_value("jogador", "moedas", 0)
	j.minerio = c.get_value("jogador", "minerio", 0)
	j.missoes = c.get_value("jogador", "missoes", {}).duplicate(true)
	j.licencas = c.get_value("jogador", "licencas", {}).duplicate()
	j.baus = c.get_value("jogador", "baus", {}).duplicate()
	j.montarias = c.get_value("jogador", "montarias", {}).duplicate()
	j.montaria_ativa = c.get_value("jogador", "montaria_ativa", "")
	j.terrenos = c.get_value("jogador", "terrenos", {}).duplicate()
	j.casa_ativa = c.get_value("jogador", "casa_ativa", "")
	var guardadas: Dictionary = c.get_value("jogador", "pocoes", {})
	for chave in j.pocoes:
		j.pocoes[chave] = guardadas.get(chave, 0)
	var salvos: Dictionary = c.get_value("jogador", "atributos", {})
	for chave in j.atributos:
		j.atributos[chave] = salvos.get(chave, 0)
	# progresso antigo não tinha nível por arma: começa no nível do personagem pra nada sumir
	var armas: Dictionary = c.get_value("jogador", "maestria", {})
	for id in j.maestria:
		j.maestria[id] = armas.get(id, [maxi(1, j.nivel), 0]).duplicate()
	j.equipamento = c.get_value("jogador", "equipamento", {}).duplicate(true)
	j.inventario = c.get_value("jogador", "inventario", []).duplicate(true)
	var caminhos: Dictionary = c.get_value("jogador", "caminho", {})
	for id in j.caminho:
		j.caminho[id] = Classes.achar(id, caminhos.get(id, ""))[0]
	var trilhas: Dictionary = c.get_value("jogador", "trilha", {})
	for id in j.trilha:
		var teto := mini(Maestria.PASSOS, j.maestria[id][0] - 1)
		j.trilha[id] = clampi(trilhas.get(id, 0), 0, teto)
		# progresso de antes da aba Maestria: quem já usava uma subclasse continua com ela
		if not c.has_section_key("jogador", "trilha") and j.caminho[id] != Classes.CAMINHOS[id][0][0]:
			j.trilha[id] = teto
		if not j.pode_escolher(id, j.caminho[id]):
			j.caminho[id] = Classes.CAMINHOS[id][0][0]
	var arvores: Dictionary = c.get_value("jogador", "arvore", {})        # só ficam os nós que ainda existem
	for id in j.arvore:
		var tudo := Arvore.nos(id)
		var validos: Array = []
		for no in arvores.get(id, []):
			if tudo.has(no) and not validos.has(no):
				validos.append(no)
		j.arvore[id] = validos
	var arma: String = c.get_value("jogador", "arma", "")
	if ArmasIniciais.IDS.has(arma):
		j.equipar(arma)
	j.revisar_equipamento()
	j._aplicar_nivel()
	j.vigor = j.vigor_max
	j.boneco.vestir(j.equipamento)

