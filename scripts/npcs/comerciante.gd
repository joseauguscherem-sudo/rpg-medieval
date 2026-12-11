class_name Comerciante
extends CanvasLayer
## Ferreiro (melhora equipamento com moedas e minério) e alquimista (poções). Segurar E abre
## a conversa, como no armeiro.

const DISTANCIA := 2.8
const TEMPO_E := 0.55
const POCOES := {
	"vida": ["Poção de vitalidade", "recupera 65 + 15% da vida", 25],
	"foco": ["Elixir de fôlego e arcano", "metade da barra da ult e 50 de vigor", 30],
	"resistencia": ["Tônico de casca de pedra", "25% menos dano por 20 s", 40],
	"velocidade": ["Passos leves", "20% mais rápido por 18 s", 35],
}
const MAXIMO_DE_POCOES := 5

var tipo := "ferreiro"                  # ou "alquimista"
var local := Vector3.ZERO
var giro := 0.0
var com_banca := true                   # nas cidades de fora a bancada já existe
var jogador: Jogador

var _chamada: VBoxContainer
var _barra: ProgressBar
var _tela: Control
var _fala: Label
var _respostas: VBoxContainer
var _aberto := false
var _segurou := 0.0
var _ate_soltar := false


func nome() -> String:
	return "Ferreiro" if tipo == "ferreiro" else "Alquimista"


func _ready() -> void:
	layer = 5
	add_to_group("npcs")
	_montar_no_mundo.call_deferred()
	_montar_tela()


func _montar_no_mundo() -> void:
	var banca := MundoBase.new()
	banca.position = local
	get_parent().add_child(banca)
	var corpo := CorpoHumano.new()
	if tipo == "ferreiro":
		corpo.pecas = [["res://assets/3d/heroi/roupa.gltf", {"tinta": Color(0.55, 0.34, 0.26)}], [Especies.CABECA, {}]]
		corpo.altura = 1.06
	else:
		corpo.pecas = [[Especies.RANGER_M, {"sem": ["Pauldron"], "tinta": Color(0.62, 0.4, 0.9)}], [Especies.CABECA, {}]]
	corpo.rotation.y = giro
	banca.add_child(corpo)
	banca.solido(MundoBase.forma_cilindro(0.4, 1.8), Vector3(0, 0.9, 0))
	var frente := Vector3.FORWARD.rotated(Vector3.UP, giro)
	if com_banca:
		var objeto := "Anvil_Log" if tipo == "ferreiro" else "Table_Large"
		var cena: Node3D = (load(RegiaoBase.ADERECOS + objeto + ".gltf") as PackedScene).instantiate()
		cena.position = frente * 1.1 + frente.cross(Vector3.UP) * 0.9
		cena.rotation.y = giro
		cena.scale = Vector3.ONE * (1.1 if tipo == "ferreiro" else 0.7)
		banca.add_child(cena)
		banca.solido(MundoBase.forma_caixa(Vector3(0.9, 0.9, 0.9)), cena.position + Vector3(0, 0.45, 0))
		if tipo == "alquimista":
			for i in 3:
				var frasco: Node3D = (load(RegiaoBase.ADERECOS + ["Potion_1", "Potion_2", "SmallBottles_1"][i] + ".gltf") as PackedScene).instantiate()
				frasco.position = cena.position + Vector3(0, 0.66, 0) + frente.cross(Vector3.UP) * (i - 1) * 0.35
				banca.add_child(frasco)
	var letreiro := Label3D.new()
	letreiro.position = Vector3(0, 2.3, 0)
	letreiro.text = nome()
	letreiro.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	letreiro.font_size = 40
	letreiro.pixel_size = 0.008
	letreiro.visibility_range_end = 14.0
	letreiro.modulate = Color("#e9ca8a") if tipo == "ferreiro" else Color("#c9a8ff")
	banca.add_child(letreiro)


func _montar_tela() -> void:
	var centro := CenterContainer.new()
	add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	centro.position.y -= 160
	centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chamada = VBoxContainer.new()
	_chamada.mouse_filter = Control.MOUSE_FILTER_IGNORE
	centro.add_child(_chamada)
	var rotulo := Estilo.rotulo(18)
	rotulo.text = "Segura  E  ·  Falar com %s" % ("o ferreiro" if tipo == "ferreiro" else "a alquimista")
	rotulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_chamada.add_child(rotulo)
	_barra = ProgressBar.new()
	_barra.show_percentage = false
	_barra.max_value = TEMPO_E
	_barra.custom_minimum_size = Vector2(260, 5)
	_chamada.add_child(_barra)
	_chamada.hide()

	_tela = Control.new()
	add_child(_tela)
	_tela.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_tela.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var coluna := CenterContainer.new()
	_tela.add_child(coluna)
	coluna.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	coluna.offset_top = -470
	coluna.offset_bottom = -26
	var painel := PanelContainer.new()
	painel.custom_minimum_size.x = 680
	var fundo := Estilo.caixa(Color("#191815"), Color("#b18b54"), 8, 2)
	fundo.set_content_margin_all(18)
	painel.add_theme_stylebox_override("panel", fundo)
	coluna.add_child(painel)
	var itens := VBoxContainer.new()
	itens.add_theme_constant_override("separation", 8)
	painel.add_child(itens)
	var titulo := Estilo.rotulo(23, Color("#eec888"))
	titulo.text = nome()
	itens.add_child(titulo)
	_fala = Estilo.rotulo(17)
	_fala.custom_minimum_size.x = 640
	_fala.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	itens.add_child(_fala)
	_respostas = VBoxContainer.new()
	_respostas.add_theme_constant_override("separation", 4)
	itens.add_child(_respostas)
	_tela.hide()


func pode_interagir() -> bool:
	return jogador != null and not jogador.em_menu and not jogador.morto and jogador.global_position.distance_to(local) <= DISTANCIA


func bloqueia_habilidade_e() -> bool:
	return _ate_soltar or _aberto or pode_interagir()


func _process(delta: float) -> void:
	if jogador == null:
		return
	var e := Input.is_action_pressed("hab_e")
	if not e:
		_ate_soltar = false
	var perto := pode_interagir()
	_chamada.visible = perto
	if not perto or not e or _ate_soltar:
		_segurou = 0.0
	else:
		_segurou += delta
		_ate_soltar = _segurou >= TEMPO_E
		if _ate_soltar:
			abrir()
	_barra.value = _segurou
	_barra.visible = _segurou > 0.0


func abrir() -> void:
	_aberto = true
	jogador.em_menu = true
	jogador.set_process_unhandled_input(false)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_tela.show()
	_entrada()


func _entrada(recado := "") -> void:
	for filho in _respostas.get_children():
		_respostas.remove_child(filho)
		filho.queue_free()
	if tipo == "ferreiro":
		_fala.text = recado if not recado.is_empty() else "Traz minério dos bandidos, ogros e dragões que eu reforço o que tu veste. Cada melhoria dá +12% na peça."
		_fala.text += "\nTu tens %d moedas e %d de minério." % [jogador.moedas, jogador.minerio]
		var alguma := false
		for espaco in Itens.ESPACOS:
			var peca: Dictionary = jogador.equipamento.get(espaco, {})
			if peca.is_empty():
				continue
			alguma = true
			var nivel := int(peca.get("melhoria", 0))
			if nivel >= Itens.MELHORIA_MAXIMA:
				_resposta("%s +%d  (no máximo)" % [peca["nome"], nivel], Callable())
				continue
			var custo := Itens.custo_de_melhoria(peca)
			_resposta("Melhorar %s +%d → +%d   ·   %d moedas e %d minério" % [peca["nome"], nivel, nivel + 1, custo["moedas"], custo["minerio"]],
				_melhorar.bind(espaco))
		if not alguma:
			_resposta("(Tu não está vestindo nada que dê pra melhorar.)", Callable())
	else:
		_fala.text = recado if not recado.is_empty() else "Poções frescas. Usa com as teclas 1, 2, 3 e 4 no meio da luta."
		_fala.text += "\nTu tens %d moedas." % jogador.moedas
		for id: String in POCOES:
			var p: Array = POCOES[id]
			var tecla: int = POCOES.keys().find(id) + 1
			_resposta("%s  ·  %s  ·  %d moedas   (tecla %d, tu tens %d)" % [p[0], p[1], p[2], tecla, jogador.pocoes[id]], _comprar.bind(id))
	_resposta("Até mais.", _fechar)


func _resposta(texto: String, acao: Callable) -> void:
	var botao := Button.new()
	botao.text = texto
	botao.focus_mode = Control.FOCUS_NONE
	botao.alignment = HORIZONTAL_ALIGNMENT_LEFT
	botao.add_theme_font_size_override("font_size", 15)
	botao.custom_minimum_size.y = 30
	for par: Array in [["normal", Color("#27251f"), Color("#5a4c35")], ["hover", Color("#413420"), Color("#bd9a61")], ["disabled", Color("#1e1d1a"), Color("#3a352a")]]:
		var caixa := Estilo.caixa(par[1], par[2], 4, 1)
		caixa.set_content_margin_all(5)
		caixa.content_margin_left = 12
		botao.add_theme_stylebox_override(par[0], caixa)
	if acao.is_valid():
		botao.pressed.connect(acao)
	else:
		botao.disabled = true
	_respostas.add_child(botao)


func _melhorar(espaco: String) -> void:
	_entrada(jogador.melhorar_peca(espaco))


func _comprar(id: String) -> void:
	_entrada(jogador.comprar_pocao(id))


func _fechar() -> void:
	_aberto = false
	_tela.hide()
	jogador.em_menu = false
	jogador.set_process_unhandled_input(true)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _input(event: InputEvent) -> void:
	if _aberto and (event.is_action_pressed("ficha") or event.is_action_pressed("ui_cancel")):
		get_viewport().set_input_as_handled()
		if event.is_action_pressed("ui_cancel"):
			_fechar()
