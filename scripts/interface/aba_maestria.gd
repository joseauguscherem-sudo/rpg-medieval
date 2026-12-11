class_name AbaMaestria
extends HBoxContainer
## Aba Maestria do Tab: as 4 armas num círculo; ao lado, a trilha de evolução da escolhida,
## as subclasses e a troca de arma.

signal mudou                        # gastou ponto ou trocou: o resto da ficha precisa redesenhar

const OURO := Color("#d9b45b")
const APAGADO := Color("#807868")
## Onde cada arma fica no círculo (graus; -90 é em cima).
const LUGARES := {"cajado": -90.0, "arco": 0.0, "espada": 90.0, "adaga": 180.0}
const RAIO := 112.0
const MEDALHA := 42.0

var jogador: Jogador
var escolhida := "cajado"

var _circulo: Control
var _lado: VBoxContainer
var _visto := ""


func _ready() -> void:
	name = "Maestria"
	add_theme_constant_override("separation", 18)
	_circulo = Control.new()
	_circulo.custom_minimum_size = Vector2(340, 440)
	_circulo.draw.connect(_desenhar_circulo)
	_circulo.gui_input.connect(_clicar_circulo)
	add_child(_circulo)
	_lado = VBoxContainer.new()
	_lado.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lado.add_theme_constant_override("separation", 5)
	add_child(_lado)


func _process(_delta: float) -> void:
	if is_visible_in_tree() and _visto != _estado():
		redesenhar()


func _estado() -> String:
	return str(escolhida, jogador.arma, jogador.sem_arma, jogador.trilha, jogador.maestria, jogador.caminho, jogador.pode_trocar())


func _centro_da_medalha(id: String) -> Vector2:
	return _circulo.size / 2.0 + Vector2.from_angle(deg_to_rad(LUGARES[id])) * RAIO


func _clicar_circulo(evento: InputEvent) -> void:
	if not (evento is InputEventMouseButton and evento.pressed and evento.button_index == MOUSE_BUTTON_LEFT):
		return
	for id in LUGARES:
		if evento.position.distance_to(_centro_da_medalha(id)) <= MEDALHA + 6.0:
			escolhida = id
			redesenhar()
			return


func _desenhar_circulo() -> void:
	var meio := _circulo.size / 2.0
	_circulo.draw_arc(meio, RAIO, 0, TAU, 72, Color(OURO, 0.35), 2.0, true)
	_circulo.draw_arc(meio, RAIO - 7.0, 0, TAU, 72, Color(OURO, 0.15), 1.0, true)
	_escrever(meio + Vector2(0, 5), "MAESTRIA", 15, OURO)
	for id in LUGARES:
		var c := _centro_da_medalha(id)
		var marcada: bool = id == escolhida
		_circulo.draw_circle(c, MEDALHA, Color("#241f16") if marcada else Color("#15130f"))
		_circulo.draw_arc(c, MEDALHA, 0, TAU, 48, OURO if marcada else Color("#6b5c3a"), 3.0 if marcada else 1.5, true)
		_emblema(c, id, OURO if marcada else Color("#b3a684"))
		var nome: String = ArmasIniciais.DADOS[id][0]
		var na_mao: bool = not jogador.sem_arma and jogador.arma == id
		var embaixo := c + Vector2(0, MEDALHA + 15.0)
		_escrever(embaixo, "%s %d%s" % [nome, jogador.maestria[id][0], "  ·  em uso" if na_mao else ""], 13,
			Estilo.TEXTO if marcada else Estilo.FRACO)
		var livres := mini(jogador.pontos_de_maestria(id), Maestria.PASSOS - jogador.trilha[id])
		if livres > 0:
			var bolinha := c + Vector2(MEDALHA, -MEDALHA) * 0.68
			_circulo.draw_circle(bolinha, 11.0, OURO)
			_escrever(bolinha + Vector2(0, 5), str(livres), 13, Color("#1a160e"), false)


## Desenho simples de cada arma, pra não depender de arquivo.
func _emblema(c: Vector2, id: String, cor: Color) -> void:
	var traco := func(a: Vector2, b: Vector2, grossura := 3.0):
		_circulo.draw_line(c + a, c + b, cor, grossura, true)
	match id:
		"espada":
			traco.call(Vector2(0, -26), Vector2(0, 12), 5.0)
			traco.call(Vector2(-12, 12), Vector2(12, 12), 4.0)
			traco.call(Vector2(0, 12), Vector2(0, 24), 3.0)
		"adaga":
			for lado in [-1.0, 1.0]:
				traco.call(Vector2(16 * lado, -20), Vector2(-7 * lado, 9), 4.0)
				traco.call(Vector2(-13 * lado, 3), Vector2(-1 * lado, 14), 3.0)
				traco.call(Vector2(-7 * lado, 9), Vector2(-14 * lado, 20), 3.0)
		"arco":
			_circulo.draw_arc(c + Vector2(-10, 0), 25.0, -PI * 0.42, PI * 0.42, 24, cor, 3.5, true)
			var ponta := Vector2.from_angle(PI * 0.42) * 25.0
			traco.call(Vector2(-10 + ponta.x, -ponta.y), Vector2(-10 + ponta.x, ponta.y), 1.5)
			traco.call(Vector2(-20, 0), Vector2(22, 0), 2.5)
			traco.call(Vector2(22, 0), Vector2(14, -6), 2.5)
			traco.call(Vector2(22, 0), Vector2(14, 6), 2.5)
		"cajado":
			traco.call(Vector2(-9, 25), Vector2(6, -10), 4.0)
			_circulo.draw_circle(c + Vector2(10, -19), 8.0, cor)
			_circulo.draw_arc(c + Vector2(10, -19), 13.0, 0, TAU, 24, Color(cor, 0.5), 1.5, true)


func _escrever(onde: Vector2, texto: String, tamanho: int, cor: Color, sombra := true) -> void:
	var fonte := get_theme_default_font()
	var largura := fonte.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho).x
	var pos := onde - Vector2(largura / 2.0, 0)
	if sombra:
		_circulo.draw_string_outline(fonte, pos, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, 4, Color(0, 0, 0, 0.8))
	_circulo.draw_string(fonte, pos, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, cor)


func redesenhar() -> void:
	_visto = _estado()
	_circulo.queue_redraw()
	for filho in _lado.get_children():
		_lado.remove_child(filho)
		filho.queue_free()
	var id := escolhida
	var feitos: int = jogador.trilha[id]
	var livres := jogador.pontos_de_maestria(id)

	_rotulo("%s  ·  nível %d" % [ArmasIniciais.DADOS[id][0], jogador.maestria[id][0]], 21, Estilo.TEXTO)
	_rotulo("%s   ·   pontos livres: %d" % [Maestria.TRILHAS[id]["tema"], livres], 14, OURO if livres > 0 else Estilo.FRACO)

	var nomes := jogador.nomes_habilidades(id)
	var passos: Array = Maestria.TRILHAS[id]["passos"]
	for i in passos.size():
		var libera: String = passos[i][3]
		var texto := "%s  —  %s" % [passos[i][0], passos[i][1]]
		if libera != "":
			var n: int = Jogador.LIBERA.keys().find(libera)
			texto = "%s · %s  —  libera a habilidade" % [Jogador.LETRA[libera], nomes[n]]
		var feito: bool = i < feitos
		var proximo: bool = i == feitos and livres > 0
		var marca := "✓" if feito else ("+" if proximo else str(i + 1))
		var botao := _botao("  %s    %s" % [marca, texto], OURO if feito or proximo else APAGADO, proximo)
		botao.alignment = HORIZONTAL_ALIGNMENT_LEFT
		botao.disabled = not proximo
		botao.pressed.connect(_gastar)
		_lado.add_child(botao)

	var completa: bool = feitos >= Maestria.PASSOS
	_rotulo("Subclasse" if completa else "Subclasse  (completa a trilha pra escolher)", 14, Estilo.FRACO)
	var cartas := HBoxContainer.new()
	cartas.add_theme_constant_override("separation", 6)
	_lado.add_child(cartas)
	for c: Array in [Classes.CAMINHOS[id][0]] + Maestria.subclasses(id):
		var atual: bool = c[0] == jogador.caminho[id]
		var estado := "escolhida" if atual else ("em breve" if not c[4] else ("escolher" if jogador.pode_escolher(id, c[0]) else "travada"))
		var carta := _botao("%s\n%s" % [c[1], estado], OURO if atual else (Estilo.TEXTO if jogador.pode_escolher(id, c[0]) else APAGADO), atual)
		carta.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		carta.tooltip_text = "%s\n%s" % [c[2], Classes.RESUMO.get(c[0], "")]
		carta.disabled = atual or not jogador.pode_escolher(id, c[0]) or not jogador.pode_trocar()
		carta.pressed.connect(_escolher.bind(c[0]))
		cartas.add_child(carta)

	var linhas := PackedStringArray()
	for c: Array in [Classes.CAMINHOS[id][0]] + Maestria.subclasses(id):
		linhas.append("%s — %s" % [c[1], Classes.RESUMO.get(c[0], "")])
	_rotulo("\n".join(linhas), 13, Estilo.FRACO)
	if completa and livres > 0:
		_rotulo("Os %d pontos que sobraram ficam guardados pra árvore da subclasse (ainda vou montar)." % livres, 12, Estilo.FRACO)

	var na_mao: bool = not jogador.sem_arma and jogador.arma == id
	var aviso := "Em uso" if na_mao else "Usar %s" % ArmasIniciais.DADOS[id][0].to_lower()
	if jogador.sem_arma:
		aviso = "Pega tua primeira arma com o armeiro"
	elif not na_mao and not jogador.pode_trocar():
		aviso = "Termina a luta pra trocar de arma"
	var usar := _botao(aviso, Estilo.TEXTO, not na_mao and jogador.pode_trocar())
	usar.disabled = na_mao or not jogador.pode_trocar()
	usar.pressed.connect(_usar)
	_lado.add_child(usar)


func _gastar() -> void:
	if jogador.evoluir(escolhida):
		redesenhar()
		mudou.emit()


func _escolher(qual: String) -> void:
	if not jogador.pode_trocar():
		return
	jogador.escolher_caminho(escolhida, qual)
	Progresso.salvar(jogador)
	redesenhar()
	mudou.emit()


func _usar() -> void:
	if not jogador.pode_trocar():
		return
	jogador.equipar(escolhida)
	Progresso.salvar(jogador)
	redesenhar()
	mudou.emit()


func _rotulo(texto: String, tamanho: int, cor: Color) -> void:
	var r := Label.new()
	r.text = texto
	r.add_theme_font_size_override("font_size", tamanho)
	r.add_theme_color_override("font_color", cor)
	r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	r.custom_minimum_size.x = 480
	_lado.add_child(r)


func _botao(texto: String, cor: Color, aceso: bool) -> Button:
	var b := Button.new()
	b.text = texto
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size.y = 34
	b.add_theme_font_size_override("font_size", 14)
	for nome in ["font_color", "font_disabled_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(nome, cor)
	var borda := OURO if aceso else Color("#4a4232")
	for estado in ["normal", "disabled", "pressed"]:
		var caixa := Estilo.caixa(Color("#231f17") if aceso else Color("#17150f"), borda, 4, 1)
		caixa.set_content_margin_all(5)
		b.add_theme_stylebox_override(estado, caixa)
	var sobre := Estilo.caixa(Color("#3a3020"), OURO, 4, 1)
	sobre.set_content_margin_all(5)
	b.add_theme_stylebox_override("hover", sobre)
	return b
