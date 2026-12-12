class_name Forja

const CATALOGO := "res://data/forja/catalogo.json"
const BOTAS := "botas-do-passo-fantasma"
const ELMO := "elmo-da-guarda-instintiva"
const ESCUDO := "escudo-dos-touros-runicos"
const PROTOTIPOS := [BOTAS, ELMO, ESCUDO]
const NIVEL_DE_TESTE := 36
const MAESTRIA_DE_TESTE := 16

static var _catalogo: Dictionary
static var _primeiro_mapa: Array[Dictionary]


static func _carregar() -> void:
	if not _catalogo.is_empty():
		return
	_catalogo = JSON.parse_string(FileAccess.get_file_as_string(CATALOGO))
	for peca: Dictionary in _catalogo.values():
		peca["raridade"] = int(peca["raridade"])
		peca["nivel"] = int(peca["nivel"])
		if peca["drop_no_primeiro_mapa"] and peca["espaco"] != "arma":
			_primeiro_mapa.append(peca)


static func item(id: String) -> Dictionary:
	_carregar()
	var peca: Dictionary = _catalogo.get(id, {})
	return peca.duplicate(true)


static func saque_inicial(sorte: int, minimo := 0) -> Dictionary:
	_carregar()
	var incomum := minimo >= 1 or randf() < clampf(0.26 + 0.025 * sorte, 0.0, 0.65)
	var raridade := 1 if incomum else 0
	var candidatas := _primeiro_mapa.filter(func(p): return p["raridade"] == raridade)
	return candidatas.pick_random().duplicate(true)


static func impedimento(j: Jogador, peca: Dictionary) -> String:
	if not peca.has("id"):
		return "" # equipamento de saves antigos
	var nivel_minimo := int(peca.get("nivel_minimo", 1))
	if j.nivel < nivel_minimo:
		return "Requer nível %d." % nivel_minimo
	var familia: String = peca.get("familia", "")
	if not familia.is_empty() and (j.sem_arma or j.arma != familia):
		return "Requer %s." % peca["requisito"]
	var caminho: String = peca.get("caminho", "")
	if not caminho.is_empty() and j.caminho.get(familia, "") != caminho:
		return "Requer %s." % peca["requisito"]
	var maestria := int(peca.get("maestria_minima") if peca.get("maestria_minima") != null else 0)
	if maestria > 0 and j.nivel_arma(familia) < maestria:
		return "Requer maestria %d." % maestria
	if peca.get("espaco") == "arma":
		return "A arma principal se troca na aba Maestria."
	return ""


static func descricao(peca: Dictionary) -> String:
	var info := "Nível %d · %s" % [int(peca.get("nivel_minimo", 1)), peca.get("requisito", "") if not peca.get("requisito", "").is_empty() else "Acesso livre por classe"]
	var poder: String = peca.get("descricao", "")
	if not poder.is_empty():
		info += "\n" + poder
	var dom := Dons.descricao(peca)
	if not dom.is_empty():
		info += "\n" + dom
	return info


static func modelo(peca: Dictionary) -> Node3D:
	var arquivo: String = peca.get("modelo", "")
	if arquivo.is_empty() or not ResourceLoader.exists(arquivo, "PackedScene"):
		return null
	var no := (load(arquivo) as PackedScene).instantiate()
	Acabamento.aplicar(no, arquivo.get_base_dir().get_file())         # cor lisa vira aço, couro, pano... com textura
	return no


static func icone(peca: Dictionary) -> Texture2D:
	var arquivo: String = peca.get("icone", "")
	if arquivo.is_empty() or not ResourceLoader.exists(arquivo, "Texture2D"):
		return null
	return load(arquivo) as Texture2D
