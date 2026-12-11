class_name MundoAberto
## Monta o que existe além da vila e da floresta: as regiões e quem mora nelas.

static func _nova(id: String) -> RegiaoBase:
	match id:
		"ironford": return Ironford.new()
		"mistwatch": return Mistwatch.new()
		"anoes": return MontanhasDosAnoes.new()
		"elfos": return FlorestaElfica.new()
		"ogros": return TerrasDosOgros.new()
		"dragoes": return RuinasDosDragoes.new()
	return Lote.new()


static func montar(pai: Node3D, jogador: Jogador, com_inimigos := true) -> Povoador:
	for id: String in Regioes.TODAS:
		var regiao := _nova(id)
		regiao.id = id
		regiao.jogador = jogador
		pai.add_child(regiao)
	pai.add_child(Acampamento.new())
	if not com_inimigos:
		return null
	var povoador := Povoador.new()
	povoador.jogador = jogador
	pai.add_child(povoador)
	return povoador
