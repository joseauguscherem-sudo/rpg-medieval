class_name Armeiro
extends CanvasLayer

const LOCAL := Vector3(3.25, 0.05, -1.7)
const DISTANCIA := 3.2
const TEMPO_E := 0.55
const PRECO_DO_FARDO := 60

var jogador: Jogador
var _tela: Control
var _chamada: Control
var _barra: ProgressBar
var _fala: Label
var _respostas: VBoxContainer
var _aberto := false
var _escolhendo := false
var _segurou := 0.0
var _ate_soltar := false


func _ready() -> void:
	layer = 5
	_montar_banca()
	_montar_indicador()
	_montar_conversa()


func _montar_banca() -> void:
	var banca := MundoBase.new()
	banca.position = LOCAL
	get_parent().add_child.call_deferred(banca)
	var npc := Boneco3D.new()
	npc.position = Vector3.ZERO
	npc.rotation.y = 2.69             # virado pra quem chega do começo da vila
	npc.ready.connect(npc.equipar.bind(""))
	banca.add_child(npc)
	var madeira := MundoBase.cor(Color("#704a33"))
	var ferro := MundoBase.cor(Color("#4c5253"))
	banca.solido(MundoBase.forma_caixa(Vector3(2.1, 0.97, 0.74)), Vector3(1.43, 0.485, -0.72))
	banca.malha(banca, MundoBase.caixa_mesh(Vector3(2.1, 0.12, 0.78)), Vector3(1.43, 0.9, -0.72), madeira)
	for lado in [-1, 1]:
		banca.malha(banca, MundoBase.caixa_mesh(Vector3(0.16, 0.86, 0.62)), Vector3(1.43 + lado * 0.88, 0.44, -0.72), madeira)
	banca.malha(banca, MundoBase.caixa_mesh(Vector3(0.47, 0.17, 0.27)), Vector3(1.95, 1.00, -0.72), ferro)
	banca.malha(banca, MundoBase.caixa_mesh(Vector3(0.31, 0.11, 0.23)), Vector3(1.93, 1.14, -0.72), ferro)
	for i in 2:
		var arma := ArmasIniciais.modelo(["espada", "adaga"][i])
		arma.position = Vector3(0.62 + i * 0.70, 1.01, -0.64)
		arma.rotation = Vector3(PI / 2, 0, (i - 0.4) * 0.50)
		banca.add_child(arma)
	var letreiro := Label3D.new()
	letreiro.position = Vector3(0, 2.22, 0)
	letreiro.text = "Armeiro"
	letreiro.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	letreiro.font_size = 43
	letreiro.pixel_size = 0.008
	letreiro.visibility_range_end = 13.0
	letreiro.modulate = Color("#e9ca8a")
	banca.add_child(letreiro)


func _montar_indicador() -> void:
	var centro := CenterContainer.new()
	add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	centro.position.y -= 160
	centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chamada = VBoxContainer.new()
	_chamada.mouse_filter = Control.MOUSE_FILTER_IGNORE
	centro.add_child(_chamada)
	var rotulo := _rotulo("Segura  E  ·  Falar com o armeiro", 18)
	rotulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_chamada.add_child(rotulo)
	_barra = ProgressBar.new()
	_barra.show_percentage = false
	_barra.max_value = TEMPO_E
	_barra.custom_minimum_size = Vector2(260, 5)
	_chamada.add_child(_barra)
	_chamada.hide()


func _montar_conversa() -> void:
	_tela = Control.new()
	add_child(_tela)
	_tela.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var coluna := CenterContainer.new()
	_tela.add_child(coluna)
	coluna.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	coluna.offset_top = -358
	coluna.offset_bottom = -26
	var painel := PanelContainer.new()
	painel.custom_minimum_size.x = 640
	painel.add_theme_stylebox_override("panel", _painel(Color("#191815"), Color("#b18b54")))
	coluna.add_child(painel)
	var itens := VBoxContainer.new()
	itens.add_theme_constant_override("separation", 9)
	painel.add_child(itens)
	var nome := _rotulo("Armeiro", 24)
	nome.modulate = Color("#eec888")
	itens.add_child(nome)
	_fala = _rotulo("", 19)
	_fala.custom_minimum_size.x = 600
	_fala.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	itens.add_child(_fala)
	_respostas = VBoxContainer.new()
	_respostas.add_theme_constant_override("separation", 4)
	itens.add_child(_respostas)
	_tela.hide()


func pode_interagir() -> bool:
	return not jogador.em_menu and not jogador.morto and jogador.global_position.distance_to(LOCAL) <= DISTANCIA


func bloqueia_habilidade_e() -> bool:
	return _ate_soltar or _aberto or pode_interagir()


func _process(delta: float) -> void:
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


func _entrada() -> void:
	_escolhendo = false
	_limpar_respostas()
	_fala.text = "Tu eras um aventureiro, certo? Se queres construir teu império, começa juntando dinheiro. Fora dos muros, quem não sabe se defender pode morrer. Qual arma tu preferes?"
	_resposta("Quero ver as armas.", _lista_de_armas)
	_resposta("Comprar um fardo com uma peça  (%d moedas)" % PRECO_DO_FARDO, _comprar)
	if not jogador.inventario.is_empty():
		_resposta("Vender tudo que está na mochila  (+%d moedas)" % _valor_da_mochila(), _vender)
	_resposta("Onde eu posso ganhar dinheiro?", _contar_caminho)
	_resposta("Volto mais tarde.", _fechar)


func _lista_de_armas() -> void:
	_escolhendo = true
	_limpar_respostas()
	_fala.text = "Eu te empresto uma. Experimenta nos alvos da vila antes de seguir pra floresta."
	for id in ArmasIniciais.IDS:
		var dados: Array = ArmasIniciais.DADOS[id]
		_resposta("%s  ·  %s" % [dados[0], dados[1]], _escolher.bind(id))
	_resposta("Voltar.", _entrada)


func _contar_caminho() -> void:
	_limpar_respostas()
	_fala.text = "Sai pelo portão norte e segue a trilha. Os lobos rendem moedas. À direita tem um lago, à esquerda um acampamento de bandidos. A toca... dizem que fica lá no fundo, escondida."
	_resposta("Quero ver as armas.", _lista_de_armas)
	_resposta("Valeu. Vou seguir viagem.", _fechar)


func _valor_da_mochila() -> int:
	var total := 0
	for peca: Dictionary in jogador.inventario:
		total += Itens.preco_de_venda(peca)
	return total


func _vender() -> void:
	var ganho := _valor_da_mochila()
	jogador.moedas += ganho
	jogador.inventario.clear()
	Progresso.salvar(jogador)
	_entrada()
	_fala.text = "Fico com tudo. Toma %d moedas. O que mais?" % ganho


func _comprar() -> void:
	if jogador.inventario.size() >= Jogador.MOCHILA:
		_fala.text = "Tua mochila está cheia. Vende alguma coisa antes."
		return
	if jogador.moedas < PRECO_DO_FARDO:
		_fala.text = "Faltam %d moedas. Volta quando os lobos te renderem mais." % (PRECO_DO_FARDO - jogador.moedas)
		return
	jogador.moedas -= PRECO_DO_FARDO
	var peca := Itens.sortear(jogador.nivel, jogador.atributos["sorte"])
	jogador.pegar_item(peca)
	_entrada()
	_fala.text = "Abre aí... %s. %s" % [Itens.titulo(peca), Itens.resumo(peca)]


func _escolher(id: String) -> void:
	var abertos := Classes.disponiveis(id, jogador.nivel_arma(id))
	if abertos.size() > 1:
		_limpar_respostas()
		_fala.text = "Tua maestria já rende outro caminho. Qual queres?"
		for c: Array in abertos:
			_resposta("%s  ·  %s" % [c[1], c[2]], _escolher_caminho.bind(id, c[0]))
		_resposta("Voltar.", _lista_de_armas)
		return
	jogador.equipar(id)
	Progresso.salvar(jogador)
	_fechar()


func _escolher_caminho(id: String, qual: String) -> void:
	jogador.escolher_caminho(id, qual)
	Progresso.salvar(jogador)
	_fechar()


func _fechar() -> void:
	_aberto = false
	_tela.hide()
	jogador.em_menu = false
	jogador.set_process_unhandled_input(true)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _limpar_respostas() -> void:
	for filho in _respostas.get_children():
		_respostas.remove_child(filho)
		filho.queue_free()


func _resposta(texto: String, acao: Callable) -> void:
	var botao := Button.new()
	botao.text = texto
	botao.alignment = HORIZONTAL_ALIGNMENT_LEFT
	botao.add_theme_font_size_override("font_size", 16)
	botao.custom_minimum_size.y = 34
	botao.add_theme_stylebox_override("normal", _painel(Color("#27251f"), Color("#5a4c35"), 4))
	botao.add_theme_stylebox_override("hover", _painel(Color("#413420"), Color("#bd9a61"), 4))
	botao.pressed.connect(acao)
	_respostas.add_child(botao)


func _painel(fundo: Color, contorno: Color, margem := 17) -> StyleBoxFlat:
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = fundo
	estilo.border_color = contorno
	estilo.set_border_width_all(1)
	estilo.set_corner_radius_all(6)
	estilo.set_content_margin_all(margem)
	estilo.content_margin_left = margem + 6
	estilo.content_margin_right = margem + 6
	return estilo


func _rotulo(texto: String, tamanho: int) -> Label:
	var rotulo := Label.new()
	rotulo.text = texto
	rotulo.add_theme_font_size_override("font_size", tamanho)
	rotulo.add_theme_color_override("font_outline_color", Color("#15110e"))
	rotulo.add_theme_constant_override("outline_size", 5)
	return rotulo


func _input(event: InputEvent) -> void:
	if _aberto and (event.is_action_pressed("ficha") or event.is_action_pressed("ui_cancel")):
		get_viewport().set_input_as_handled()
		if event.is_action_pressed("ui_cancel"):
			if _escolhendo:
				_entrada()
			else:
				_fechar()
