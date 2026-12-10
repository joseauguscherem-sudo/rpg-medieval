class_name Progresso
## Guarda nível, XP e atributos no PC. Só liga no jogo de verdade (não em testes nem capturas).

static var ativo := false
static var arquivo := "user://progresso.cfg"


static func salvar(j: Jogador) -> void:
	if not ativo:
		return
	var c := ConfigFile.new()
	for campo in ["nivel", "xp", "pontos", "atributos"]:
		c.set_value("jogador", campo, j.get(campo))
	c.save(arquivo)


static func carregar(j: Jogador) -> void:
	var c := ConfigFile.new()
	if not ativo or c.load(arquivo) != OK:
		return
	j.nivel = c.get_value("jogador", "nivel", 1)
	j.xp = c.get_value("jogador", "xp", 0)
	j.pontos = c.get_value("jogador", "pontos", 0)
	var salvos: Dictionary = c.get_value("jogador", "atributos", {})
	for chave in j.atributos:
		j.atributos[chave] = salvos.get(chave, 0)
	j._aplicar_nivel()
	j.vigor = j.vigor_max
