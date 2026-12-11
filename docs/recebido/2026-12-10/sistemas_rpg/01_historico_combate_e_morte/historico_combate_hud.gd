extends Control
class_name HistoricoCombateHUD

@export var max_linhas: int = 6
@export var duracao_linha_seg: float = 9.0

var _linhas: Array[Dictionary] = []
var _label_log: RichTextLabel

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label_log = RichTextLabel.new()
	_label_log.bbcode_enabled = true
	_label_log.fit_content = true
	_label_log.scroll_active = false
	_label_log.position = Vector2(20, 95)
	_label_log.size = Vector2(540, 180)
	_label_log.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_label_log)

func registrar_abate(nome_inimigo: String, nivel_inimigo: int = 1, detalhe_divino: String = "") -> void:
	var tag_div := (" [%s]" % detalhe_divino) if detalhe_divino != "" else ""
	_adicionar_linha("[color=#7be888][b]ABATE[/b][/color] — Voce derrotou [b]%s[/b] (Nv.%d)%s" % [nome_inimigo, nivel_inimigo, tag_div])

func registrar_morte_jogador(causa_nome: String, causa_tipo: String = "inimigo", estava_visivel: bool = true, habilidade: String = "") -> void:
	var aviso_bug := " [color=#ff6b6b][b][POSSIVEL BUG: INIMIGO INVISIVEL/SEM VISAO][/b][/color]" if not estava_visivel else ""
	var hab_txt := (" usando [i]%s[/i]" % habilidade) if habilidade != "" else ""
	_adicionar_linha("[color=#ff5c5c][b]MORTE[/b][/color] — Eliminado por [b]%s[/b] (%s)%s%s" % [causa_nome, causa_tipo, hab_txt, aviso_bug])

func _adicionar_linha(texto_bbcode: String) -> void:
	_linhas.append({"texto": texto_bbcode, "tempo": duracao_linha_seg})
	if _linhas.size() > max_linhas:
		_linhas.pop_front()
	_reconstruir_texto()

func _process(delta: float) -> void:
	var mudou := false
	for i in range(_linhas.size() - 1, -1, -1):
		_linhas[i]["tempo"] -= delta
		if _linhas[i]["tempo"] <= 0.0:
			_linhas.remove_at(i)
			mudou = true
	if mudou:
		_reconstruir_texto()

func _reconstruir_texto() -> void:
	var partes: PackedStringArray = []
	for item in _linhas:
		partes.append(item["texto"])
	_label_log.text = "\n".join(partes)
