class_name TooltipRpg
extends PanelContainer
## Janela flutuante universal da interface (diretriz de 12/12): serve pra habilidades, passivas, talentos, peças,
## relíquias, consumíveis e efeitos. Aparece perto do cursor, respeita os limites da tela e some quando o mouse sai.
##
##   TooltipRpg.ligar(controle, func() -> Dictionary: return DadosTooltip.de_peca(...))
##
## Os dados são um dicionário: titulo, cor (cor do título e da borda, ex.: a raridade), subtitulo, corpo (BBCode),
## comparar (BBCode: o que muda em relação ao que está vestido) e rodape (BBCode, em tom fraco).

const LARGURA := 340.0
const FOLGA := 10.0

static var _unico: TooltipRpg

var _titulo: Label
var _subtitulo: Label
var _corpo: RichTextLabel
var _linha: HSeparator
var _comparar: RichTextLabel
var _rodape: RichTextLabel
var _fixo := false                    # nas fotos, fica num ponto da tela em vez de seguir o cursor
var _estilo: StyleBoxFlat


static func obter(no: Node) -> TooltipRpg:
	if is_instance_valid(_unico):
		return _unico
	var camada := CanvasLayer.new()
	camada.layer = 120                       # por cima de qualquer janela
	no.get_tree().root.add_child(camada)
	_unico = TooltipRpg.new()
	camada.add_child(_unico)
	return _unico


## Liga o tooltip a um controle: o dicionário é montado na hora, com os dados de agora.
static func ligar(controle: Control, gerador: Callable) -> void:
	controle.mouse_entered.connect(func() -> void:
		if controle.is_inside_tree():
			obter(controle).mostrar(gerador.call()))
	controle.mouse_exited.connect(func() -> void: esconder())
	controle.tree_exiting.connect(func() -> void: esconder())


static func esconder() -> void:
	if is_instance_valid(_unico):
		_unico.visible = false


func _init() -> void:
	theme = TemaRpg.criar()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_estilo = TemaRpg.caixa(Color(0.035, 0.045, 0.07, 0.985), TemaRpg.ACO, 2, 4, 12)
	_estilo.shadow_color = Color(0, 0, 0, 0.55)
	_estilo.shadow_size = 12
	add_theme_stylebox_override("panel", _estilo)
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 3)
	coluna.custom_minimum_size.x = LARGURA
	add_child(coluna)
	_titulo = TemaRpg.titulo("", 21)
	_titulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	coluna.add_child(_titulo)
	_subtitulo = Label.new()
	_subtitulo.add_theme_font_size_override("font_size", 13)
	_subtitulo.add_theme_color_override("font_color", TemaRpg.MARFIM_FRACO)
	_subtitulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	coluna.add_child(_subtitulo)
	_corpo = _texto(coluna)
	_linha = HSeparator.new()
	coluna.add_child(_linha)
	_comparar = _texto(coluna)
	_rodape = _texto(coluna)


func _texto(pai: Node) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = true
	r.scroll_active = false
	r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	r.add_theme_font_size_override("normal_font_size", 14)
	r.add_theme_font_size_override("bold_font_size", 14)
	pai.add_child(r)
	return r


## Mostra os dados. "fixo_em" (opcional) trava a janela num ponto, pras fotos.
func mostrar(dados: Dictionary, fixo_em := Vector2(-1, -1)) -> void:
	var cor: Color = dados.get("cor", TemaRpg.MARFIM)
	_titulo.text = dados.get("titulo", "")
	_titulo.add_theme_color_override("font_color", cor)
	_subtitulo.text = dados.get("subtitulo", "")
	_subtitulo.visible = _subtitulo.text != ""
	_corpo.text = dados.get("corpo", "")
	_corpo.visible = _corpo.text != ""
	_comparar.text = dados.get("comparar", "")
	_linha.visible = _comparar.text != ""
	_comparar.visible = _comparar.text != ""
	_rodape.text = dados.get("rodape", "")
	_rodape.visible = _rodape.text != ""
	_estilo.border_color = Color(cor.r, cor.g, cor.b, 0.85).lerp(TemaRpg.ACO, 0.35)
	_fixo = fixo_em.x >= 0.0
	reset_size()
	modulate.a = 0.0                      # um quadro invisível: o tamanho ainda está se acertando
	visible = true
	if _fixo:
		position = fixo_em
	_aparecer.call_deferred()


func _aparecer() -> void:
	if visible:
		reset_size()
		if not _fixo:
			_posicionar()
		modulate.a = 1.0


func _process(_delta: float) -> void:
	if visible and not _fixo:
		_posicionar()


## Perto do cursor, mas sempre dentro da tela: passa pro outro lado se não couber.
func _posicionar() -> void:
	position = ajustar(get_viewport().get_mouse_position(), size, get_viewport().get_visible_rect().size)


## Onde pôr uma janela de "tamanho" pro cursor em "mouse": ao lado dele, mas sempre inteira dentro da tela.
static func ajustar(mouse: Vector2, tamanho: Vector2, tela: Vector2) -> Vector2:
	var p := mouse + Vector2(22, 18)
	if p.x + tamanho.x > tela.x - FOLGA:
		p.x = mouse.x - tamanho.x - 16.0
	if p.y + tamanho.y > tela.y - FOLGA:
		p.y = tela.y - tamanho.y - FOLGA
	return Vector2(maxf(FOLGA, p.x), maxf(FOLGA, p.y))
