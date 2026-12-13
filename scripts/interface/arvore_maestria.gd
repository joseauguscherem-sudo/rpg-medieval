class_name ArvoreMaestria
extends HBoxContainer
## Aba "Maestria" do Tab: à esquerda as armas (clicar numa já equipa) e os pontos; à direita a árvore grande da arma, com zoom (roda do mouse),
## arrastar pra mover, tooltip em cada nó e clique pra aprender. O tronco é a trilha de 5 passos da arma (habilidades Q, F, R e passivas) e
## termina nas subclasses. Os dados e as regras estão em classes/arvore.gd.

signal mudou

var jogador: Jogador
var arma := "espada"

var _tela: Tela
var _pontos: Label
var _caminho: Label
var _zerar: Button
var _botoes := {}


func _init() -> void:
	name = "Maestria"
	add_theme_constant_override("separation", 12)


func _ready() -> void:
	var esquerda := VBoxContainer.new()
	esquerda.custom_minimum_size = Vector2(190, 0)
	esquerda.add_theme_constant_override("separation", 6)
	add_child(esquerda)
	esquerda.add_child(TemaRpg.titulo("Maestria", 22))
	var grupo := ButtonGroup.new()
	for id: String in ["espada", "adaga", "arco", "cajado"]:
		var b := Button.new()
		b.toggle_mode = true
		b.button_group = grupo
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_stylebox_override("pressed", TemaRpg.caixa(Color(0.17, 0.15, 0.1), TemaRpg.OURO, 1, 3, 8))
		b.add_theme_color_override("font_pressed_color", TemaRpg.OURO)
		b.pressed.connect(func() -> void: escolher(id))
		esquerda.add_child(b)
		_botoes[id] = b
	_pontos = Label.new()
	_pontos.add_theme_font_size_override("font_size", 17)
	esquerda.add_child(_pontos)
	_caminho = Label.new()
	_caminho.add_theme_font_size_override("font_size", 14)
	_caminho.add_theme_color_override("font_color", TemaRpg.MARFIM_FRACO)
	_caminho.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	esquerda.add_child(_caminho)
	var centralizar := Button.new()
	centralizar.text = "Centralizar"
	centralizar.focus_mode = Control.FOCUS_NONE
	centralizar.pressed.connect(func() -> void: _tela.centralizar())
	esquerda.add_child(centralizar)
	_zerar = Button.new()
	_zerar.focus_mode = Control.FOCUS_NONE
	_zerar.pressed.connect(func() -> void:
		Arvore.zerar(jogador, arma)
		atualizar()
		mudou.emit())
	esquerda.add_child(_zerar)
	var dica := Label.new()
	dica.text = "Roda do mouse: zoom\nArrastar: mover"
	dica.add_theme_font_size_override("font_size", 12)
	dica.add_theme_color_override("font_color", TemaRpg.MARFIM_FRACO)
	esquerda.add_child(dica)
	_tela = Tela.new()
	_tela.dono = self
	add_child(_tela)


## Escolhe a arma da árvore e já pega ela na mão (se não estiver lutando e já tiver a primeira arma).
func escolher(id: String) -> void:
	arma = id
	if id != jogador.arma and not jogador.sem_arma and jogador.pode_trocar():
		jogador.equipar(id)
		Progresso.salvar(jogador)
		mudou.emit()
	_tela.centralizar()
	atualizar()


## Redesenha com os dados de agora (pontos, nós aprendidos, arma).
func atualizar() -> void:
	if _tela == null or jogador == null:
		return
	for id: String in _botoes:
		_botoes[id].text = "%s   nv %d" % [ArmasIniciais.DADOS[id][0], jogador.nivel_arma(id)]
		_botoes[id].set_pressed_no_signal(id == arma)
	var livres := jogador.pontos_de_maestria(arma)
	_pontos.text = "Pontos livres: %d" % livres
	_pontos.add_theme_color_override("font_color", TemaRpg.OURO if livres > 0 else TemaRpg.MARFIM_FRACO)
	var gasto := Arvore.gasto(arma, jogador.arvore[arma])
	var subclasse: Array = Classes.achar(arma, jogador.caminho[arma])
	_caminho.text = "Caminho: %s\nTrilha: %d de %d passos" % [subclasse[1], jogador.trilha[arma], Maestria.PASSOS]
	_zerar.text = "Zerar nós (+%d)" % gasto
	_zerar.disabled = gasto == 0
	_tela.queue_redraw()


## Aprende o nó (o clique na árvore chama isto). Devolve se deu certo; se não, avisa o motivo.
func aprender(id: String) -> bool:
	var motivo := Arvore.motivo(jogador, arma, id)
	if not motivo.is_empty():
		jogador.avisar.emit(motivo, Color("#f4bd88"))
		return false
	Arvore.comprar(jogador, arma, id)
	atualizar()
	mudou.emit()
	return true


## A área grande onde a árvore é desenhada.
class Tela extends Control:
	const RAIO_DO_NO := {"emblema": 46.0, "pequeno": 15.0, "medio": 20.0, "ativa": 25.0, "suprema": 31.0}
	const SIMBOLO := {"pequeno": "◆", "medio": "◈", "ativa": "✦", "suprema": "✺"}
	const ZOOM_MIN := 0.32
	const ZOOM_MAX := 1.8

	var dono: ArvoreMaestria
	var deslocamento := Vector2.ZERO
	var zoom := 0.47
	var _arrastando := false
	var _andou := 0.0
	var _sobre := ""


	func _init() -> void:
		clip_contents = true
		size_flags_horizontal = Control.SIZE_EXPAND_FILL
		size_flags_vertical = Control.SIZE_EXPAND_FILL
		custom_minimum_size = Vector2(820, 520)
		mouse_exited.connect(func() -> void:
			_sobre = ""
			TooltipRpg.esconder())


	func _process(_delta: float) -> void:
		if is_visible_in_tree():
			queue_redraw()                      # o brilho dos nós que dá pra aprender pulsa


	func centralizar() -> void:
		deslocamento = Vector2.ZERO
		zoom = 0.47
		queue_redraw()


	func para_tela(p: Vector2) -> Vector2:
		return size / 2.0 + deslocamento + p * zoom


	func do_mundo(t: Vector2) -> Vector2:
		return (t - size / 2.0 - deslocamento) / zoom


	func aproximar(fator: float, ponto_da_tela: Vector2) -> void:
		var antes := do_mundo(ponto_da_tela)
		zoom = clampf(zoom * fator, ZOOM_MIN, ZOOM_MAX)
		deslocamento += ponto_da_tela - para_tela(antes)            # o que está sob o cursor fica sob o cursor
		queue_redraw()


	## O nó que está sob um ponto da tela ("" se nenhum).
	func no_em(t: Vector2) -> String:
		var mundo := do_mundo(t)
		var achado := ""
		var menor := INF
		for id: String in Arvore.nos(dono.arma):
			var no: Dictionary = Arvore.nos(dono.arma)[id]
			var d := mundo.distance_to(no["pos"])
			if d <= RAIO_DO_NO[no["tipo"]] + 5.0 and d < menor:
				menor = d
				achado = id
		return achado


	func _gui_input(evento: InputEvent) -> void:
		if evento is InputEventMouseButton:
			var botao := evento as InputEventMouseButton
			if botao.button_index == MOUSE_BUTTON_WHEEL_UP and botao.pressed:
				aproximar(1.12, botao.position)
			elif botao.button_index == MOUSE_BUTTON_WHEEL_DOWN and botao.pressed:
				aproximar(1.0 / 1.12, botao.position)
			elif botao.button_index == MOUSE_BUTTON_LEFT:
				if botao.pressed:
					_arrastando = true
					_andou = 0.0
				else:
					_arrastando = false
					if _andou < 6.0:                  # clicou (não arrastou)
						var id := no_em(botao.position)
						if id != "" and id != "c":
							dono.aprender(id)
		elif evento is InputEventMouseMotion:
			var mov := evento as InputEventMouseMotion
			if _arrastando:
				deslocamento += mov.relative
				_andou += mov.relative.length()
				queue_redraw()
			else:
				var id := no_em(mov.position)
				if id != _sobre:
					_sobre = id
					if id == "":
						TooltipRpg.esconder()
					else:
						TooltipRpg.obter(self).mostrar(DadosTooltip.de_no(dono.jogador, dono.arma, id))


	func _estado(id: String) -> String:
		var j := dono.jogador
		var no: Dictionary = Arvore.nos(dono.arma)[id]
		if Arvore.aprendido(j, dono.arma, id):
			return "aprendido"
		if no["reservado"]:
			return "reservado"
		if not no["disponivel"]:
			return "em_desenvolvimento"
		return "aprender" if Arvore.motivo(j, dono.arma, id).is_empty() else "fechado"


	## Arco entre dois pontos da árvore seguindo o anel (ângulo e raio na elipse da árvore), em coordenadas de tela.
	func _arco_do_anel(de: Vector2, ate: Vector2) -> PackedVector2Array:
		var na := Vector2(de.x / 1.32, de.y / 0.8)
		var nb := Vector2(ate.x / 1.32, ate.y / 0.8)
		var ang_a := na.angle()
		var delta := wrapf(nb.angle() - ang_a, -PI, PI)               # o caminho curto em volta do centro
		var pts := PackedVector2Array()
		for i in 13:
			var t := i / 12.0
			var raio := lerpf(na.length(), nb.length(), t)
			var ang := ang_a + delta * t
			pts.append(para_tela(Vector2(cos(ang) * 1.32, sin(ang) * 0.8) * raio))
		return pts


	func _draw() -> void:
		if dono == null or dono.jogador == null:
			return
		var j := dono.jogador
		var tudo := Arvore.nos(dono.arma)
		var centro := para_tela(Vector2.ZERO)
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.028, 0.036, 0.056, 0.9))
		for r: float in Arvore.RAIOS:                                        # anéis de fundo, bem discretos
			draw_arc(centro, r * zoom, 0, TAU, 96, Color(0.3, 0.35, 0.44, 0.1), 1.0, true)
		var pulso := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.005)
		for id: String in tudo:                                              # as ligações
			var a: Dictionary = tudo[id]
			for outro: String in a["ligacoes"]:
				if outro < id:
					continue
				var b: Dictionary = tudo[outro]
				var aberto_a: bool = Arvore.aprendido(j, dono.arma, id)
				var aberto_b: bool = Arvore.aprendido(j, dono.arma, outro)
				var cor: Color = (a["cor"] if id != "c" else b["cor"])
				var cruzada: bool = a["ramo"] != b["ramo"] and a["ramo"] >= 0 and b["ramo"] >= 0
				# ligação entre ramos vizinhos: um arco que acompanha o anel (reta atravessaria a árvore toda)
				var pontos: PackedVector2Array = _arco_do_anel(a["pos"], b["pos"]) if cruzada else PackedVector2Array([para_tela(a["pos"]), para_tela(b["pos"])])
				if aberto_a and aberto_b:
					draw_polyline(pontos, Color(cor, 0.95), maxf(2.0, 4.0 * zoom), true)
				elif aberto_a or aberto_b:
					draw_polyline(pontos, Color(cor, 0.5), maxf(1.5, 3.0 * zoom), true)
				else:
					draw_polyline(pontos, Color(0.4, 0.45, 0.55, 0.22 if not cruzada else 0.14), maxf(1.0, 2.0 * zoom), true)
		var fonte := ThemeDB.fallback_font
		for id: String in tudo:                                              # os nós
			var no: Dictionary = tudo[id]
			var p: Vector2 = para_tela(no["pos"])
			var r: float = RAIO_DO_NO[no["tipo"]] * zoom
			if id == "c":
				draw_circle(p, r, Color(0.06, 0.08, 0.12))
				draw_arc(p, r, 0, TAU, 48, TemaRpg.OURO, maxf(2.0, 3.0 * zoom), true)
				draw_arc(p, r * 0.78, 0, TAU, 48, Color(TemaRpg.OURO, 0.4), 1.5, true)
				var titulo: String = ArmasIniciais.DADOS[dono.arma][0].to_upper()
				var tam_titulo := int(maxf(9.0, 15.0 * zoom))
				var largura := TemaRpg.fonte_de_titulo().get_string_size(titulo, HORIZONTAL_ALIGNMENT_LEFT, -1, tam_titulo).x
				while largura > r * 1.7 and tam_titulo > 7:          # o nome cabe dentro do emblema (antes cortava: "CAJAD")
					tam_titulo -= 1
					largura = TemaRpg.fonte_de_titulo().get_string_size(titulo, HORIZONTAL_ALIGNMENT_LEFT, -1, tam_titulo).x
				draw_string(TemaRpg.fonte_de_titulo(), p + Vector2(-largura / 2.0, tam_titulo * 0.36), titulo, HORIZONTAL_ALIGNMENT_LEFT, -1, tam_titulo, TemaRpg.OURO)
				continue
			var estado := _estado(id)
			var cor: Color = no["cor"]
			match estado:
				"aprendido":
					draw_circle(p, r, cor.darkened(0.15))
					draw_arc(p, r, 0, TAU, 32, cor.lightened(0.45), maxf(2.0, 3.0 * zoom), true)
				"aprender":
					draw_circle(p, r, Color(0.05, 0.065, 0.1))
					draw_arc(p, r + 4.0 * zoom * pulso, 0, TAU, 32, Color(cor, 0.35 + 0.35 * pulso), maxf(1.5, 2.0 * zoom), true)
					draw_arc(p, r, 0, TAU, 32, cor, maxf(2.0, 3.0 * zoom), true)
				"fechado":
					draw_circle(p, r, Color(0.045, 0.055, 0.08))
					draw_arc(p, r, 0, TAU, 32, Color(cor, 0.4), maxf(1.5, 2.0 * zoom), true)
				"em_desenvolvimento":
					draw_circle(p, r, Color(0.04, 0.045, 0.065))
					draw_arc(p, r, 0, TAU, 32, Color(0.5, 0.52, 0.6, 0.5), maxf(1.5, 2.0 * zoom), true)
				_:                                                           # reservado pra ascensão
					draw_circle(p, r, Color(0.03, 0.03, 0.04))
					draw_arc(p, r, 0, TAU, 32, Color(0.35, 0.3, 0.4, 0.45), maxf(1.0, 1.5 * zoom), true)
			if id == _sobre:
				draw_arc(p, r + 6.0 * zoom, 0, TAU, 32, Color(1, 1, 1, 0.85), maxf(1.5, 2.0 * zoom), true)
			var luz := Color(1, 1, 1, 0.95) if estado == "aprendido" else Color(cor, 0.55 if estado in ["aprender", "fechado"] else 0.25)
			var tam := int(maxf(8.0, RAIO_DO_NO[no["tipo"]] * 1.1 * zoom))
			var glifo: String = no.get("glifo", "") if no.get("glifo", "") != "" else SIMBOLO[no["tipo"]]
			draw_string(fonte, p + Vector2(-r, tam * 0.36), glifo, HORIZONTAL_ALIGNMENT_CENTER, r * 2.0, tam, luz)
			if no.get("subclasse", "") != "":                       # as subclasses levam o nome embaixo
				draw_string(TemaRpg.fonte_de_titulo(), p + Vector2(-70, r + 16.0 * zoom + 4.0), no["nome"], HORIZONTAL_ALIGNMENT_CENTER, 140.0,
					int(maxf(11.0, 17.0 * zoom)), Color(1, 1, 1, 0.95) if estado == "aprendido" else Color(no["cor"], 0.8 if estado != "em_desenvolvimento" else 0.4))
		draw_string(TemaRpg.fonte_de_titulo(), para_tela(Vector2(0, 0.8 * 330.0)) + Vector2(24, 0), "Trilha", HORIZONTAL_ALIGNMENT_LEFT, 120.0,
			int(maxf(11.0, 18.0 * zoom)), Color(Arvore.COR_DO_TRONCO, 0.85))
		for ri in Arvore.ramos(dono.arma).size():                            # o nome de cada ramo, na ponta
			var ramo: Array = Arvore.ramos(dono.arma)[ri]
			var fim: Vector2 = tudo["r%dn6" % ri]["pos"]
			var longe := para_tela(fim * 1.1)
			draw_string(TemaRpg.fonte_de_titulo(), longe + Vector2(-90, 6), ramo[0], HORIZONTAL_ALIGNMENT_CENTER, 180.0, int(maxf(14.0, 26.0 * zoom)),
				Color(ramo[1], 0.35 if ramo[5] else 0.95))
