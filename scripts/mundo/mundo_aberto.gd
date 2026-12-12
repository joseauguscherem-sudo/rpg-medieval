class_name MundoAberto
## Monta o mundo em volta da vila: chão, vegetação, os lugares e quem mora neles.

static func _lugares() -> Dictionary:
	return {"ironford": Ironford.new(), "mistwatch": Mistwatch.new(), "anoes": MontanhasDosAnoes.new(),
		"bandidos": Acampamento.new(), "sombrio": FlorestaElfica.new(), "ogros": TerrasDosOgros.new(),
		"fogo": MontanhaDeFogo.new(), "gelo": PicosGelados.new(), "tempestade": PlanaltoDasTempestades.new(),
		"veneno": CharcoVenenoso.new(), "estabulo": EstabuloDeOakhaven.new(), "campos": CamposDeOakhaven.new(), "marcos": Marcos.new(), "lotes": Lote.new()}


static func montar(pai: Node3D, jogador: Jogador, com_inimigos := true) -> Povoador:
	var terreno := Terreno.new()
	terreno.jogador = jogador
	pai.add_child(terreno)
	var vegetacao := Vegetacao.new()
	vegetacao.jogador = jogador
	pai.add_child(vegetacao)
	var lugares := _lugares()
	for id: String in lugares:
		var lugar: RegiaoBase = lugares[id]
		lugar.id = id
		lugar.jogador = jogador
		pai.add_child(lugar)
	var baus := Baus.new()
	baus.jogador = jogador
	pai.add_child(baus)
	var terrenos := Terrenos.new()
	terrenos.jogador = jogador
	pai.add_child(terrenos)
	if not com_inimigos:
		return null
	var povoador := Povoador.new()
	povoador.jogador = jogador
	pai.add_child(povoador)
	var ecologia := Ecologia.new()
	ecologia.jogador = jogador
	pai.add_child(ecologia)
	return povoador
