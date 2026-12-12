class_name Povo
extends CanvasLayer
## Os moradores das cidades: quem são, onde ficam e a conversa (segurar E). As missões saem
## daqui; as regras delas estão em missoes/missoes.gd. Cada cidade só nasce quando o jogador
## chega perto, um morador de cada vez, pra não engasgar.

const DISTANCIA := 2.7
const TEMPO_E := 0.45
const NASCER_A := 130.0

const CIDADES := {"oakhaven": Vector3(0, 0, -15), "ironford": Vector3(-228, 0, 17),
	"mistwatch": Vector3(238, 0, 112), "anoes": Vector3(-214, 17, -208)}

const GENTE := {
	# ------------------------------------------------ Oakhaven
	"brenna": {"nome": "Brenna", "titulo": "Chefe de Oakhaven", "cidade": "oakhaven", "pos": Vector3(0.6, 0, -32.2), "giro": PI,
		"roupa": "maga", "tom": Color(0.8, 0.42, 0.3), "cabelo": Color(0.75, 0.38, 0.15),
		"falas": ["Bem-vindo a Oakhaven. Aqui quem ajuda, come.", "Meu avô ergueu aquele salão com as próprias mãos.",
			"Se for pra floresta, volta antes de escurecer. Ou não volta tarde sozinho."]},
	"tobias": {"nome": "Tobias", "titulo": "Caçador", "cidade": "oakhaven", "pos": Vector3(4.4, 0, -47.0), "giro": PI,
		"roupa": "viajante", "tom": Color(0.5, 0.62, 0.35), "arma": "arco", "cabelo": Color(0.3, 0.2, 0.12),
		"falas": ["Lobo caça em grupo. Se um te viu, já são três.", "O pântano fica a leste, antes do lago. Segue a placa.",
			"Quem uiva primeiro é o alfa. Mata ele e o resto perde a pressa."]},
	"nilo": {"nome": "Nilo", "cidade": "oakhaven", "pos": Vector3(-1.8, 0, -2.0), "tom": Color(0.55, 0.5, 0.75),
		"rota": [Vector3(-1.8, 0, -2.0), Vector3(-1.8, 0, -14.0), Vector3(0.0, 0, -24.0), Vector3(1.2, 0, -27.0)],
		"falas": ["Tô levando recado. De quem pra quem eu já esqueci.", "O armeiro vende caro, mas a peça aguenta."]},
	"rosa": {"nome": "Rosa", "cidade": "oakhaven", "pos": Vector3(-3.0, 0, 9.0), "roupa": "mulher", "tom": Color(0.85, 0.55, 0.55),
		"rota": [Vector3(-3.0, 0, 9.0), Vector3(1.0, 0, 13.0), Vector3(-1.0, 0, 18.0)],
		"falas": ["A alquimista faz poção boa. Cara, mas boa.", "Meu marido jura que viu fumaça saindo da montanha do norte."]},
	"dalen": {"nome": "Dalen", "titulo": "Cavalariço do Estábulo", "cidade": "oakhaven", "pos": Vector3(9.8, 0, 38.0), "giro": -PI / 2.0,
		"roupa": "viajante", "tom": Color(0.62, 0.45, 0.3), "cabelo": Color("#5a3a22"), "montarias": true,
		"falas": ["Cavalo bom não se discute: se compra. Quem anda a pé numa terra desse tamanho sofre.",
			"Aperta G e a montaria vem. Aperta G de novo e tu desce. Ninguém monta no meio da luta, nem eu.",
			"A zebra? Mais brava e mais rápida. Vale cada moeda, se tu aguentar o preço."]},
	"iara": {"nome": "Iara", "titulo": "Escrivã da Guilda", "cidade": "oakhaven", "pos": Vector3(6.6, 0, -15.6), "giro": -PI / 2.0,
		"roupa": "mulher", "tom": Color(0.45, 0.75, 0.6), "cabelo": Color("#3a2a20"), "licencas": true,
		"falas": ["Baú é de quem achar: abre o que quiser, a Guilda não se mete.", "Masmorra é outra história: cada guilda cuida de algumas. Sem a licença dela, dá pra entrar, mas os guardas e os monstros vão atrás de ti.",
			"A Licença de Caçador é o registro da nossa Guilda. Com ela, as masmorras daqui te recebem de portas abertas."]},
	"bia": {"nome": "Bia", "cidade": "oakhaven", "pos": Vector3(6.5, 0, -10.4), "giro": -PI / 2.0, "roupa": "mulher", "tom": Color(0.95, 0.8, 0.4),
		"falas": ["Maçã fresca! Quase toda.", "Depois que os bandidos fecharam a estrada, sobra fruta e falta freguês."]},
	"gil": {"nome": "Gil", "cidade": "oakhaven", "pos": Vector3(-5.9, 0, 1.8), "giro": -2.2, "tom": Color(0.6, 0.45, 0.3), "cabelo": Color(0.6, 0.6, 0.6),
		"falas": ["Eu já fui aventureiro. Aí levei uma flechada no joelho... brincadeira, foi no orgulho.", "A cerveja daqui é a única coisa que não morde."]},
	"haldor": {"nome": "Haldor", "titulo": "Guarda do salão", "cidade": "oakhaven", "pos": Vector3(-18.4, 0, 12.4), "giro": 0.0,
		"roupa": "guarda", "tom": Color(0.5, 0.4, 0.34), "arma": "espada", "cabelo": Color(0.85, 0.7, 0.4), "altura": 1.07,
		"falas": ["No salão só entra quem a Brenna chama.", "Escudo bom vale mais que espada bonita."]},
	"sigrid": {"nome": "Sigrid", "cidade": "oakhaven", "pos": Vector3(-19.2, 0, -19.4), "giro": -PI / 2.0, "roupa": "mulher", "tom": Color(0.45, 0.6, 0.7),
		"cabelo": Color(0.9, 0.75, 0.35),
		"falas": ["Hidromel é mel, água e paciência.", "Na minha terra quem conta bravata paga a rodada."]},

	# ------------------------------------------------ Ironford
	"aldren": {"nome": "Capitão Aldren", "titulo": "Guarda de Ironford", "cidade": "ironford", "pos": Vector3(-238, 0, 21), "giro": -PI / 2.0,
		"roupa": "guarda", "tom": Color(0.75, 0.2, 0.18), "arma": "espada", "altura": 1.08,
		"falas": ["Muralha segura bandido. Não segura fome. Precisamos da estrada.", "Disciplina primeiro, bravura depois."]},
	"guarda_n": {"nome": "Sentinela", "cidade": "ironford", "pos": Vector3(-196, 0, 12.4), "giro": -PI / 2.0,
		"roupa": "guarda", "tom": Color(0.55, 0.55, 0.65), "arma": "espada",
		"falas": ["Pode passar. Sem confusão dentro dos muros."]},
	"guarda_s": {"nome": "Sentinela", "cidade": "ironford", "pos": Vector3(-196, 0, 21.6), "giro": -PI / 2.0,
		"roupa": "guarda", "tom": Color(0.55, 0.55, 0.65), "arma": "espada",
		"falas": ["O capitão fica na porta da torre grande."]},
	"tomas": {"nome": "Tomás", "cidade": "ironford", "pos": Vector3(-222, 0, 13), "tom": Color(0.5, 0.55, 0.4),
		"rota": [Vector3(-222, 0, 13), Vector3(-206, 0, 13), Vector3(-206, 0, 29), Vector3(-222, 0, 29)],
		"falas": ["Carrego pedra o dia todo. A muralha nunca acaba.", "O ferreiro daqui é melhor que o de Oakhaven. Não conta pra ele."]},
	"marta": {"nome": "Marta", "cidade": "ironford", "pos": Vector3(-212, 0, 25), "giro": -PI / 2.0, "roupa": "mulher", "tom": Color(0.7, 0.5, 0.75),
		"falas": ["Pão de ontem é mais barato.", "Meu filho quer ser guarda. Eu quero que ele seja padeiro."]},
	"olaf": {"nome": "Olaf", "cidade": "ironford", "pos": Vector3(-231.5, 0, 36), "giro": -PI / 2.0, "tom": Color(0.4, 0.3, 0.26), "careca": true,
		"falas": ["Fole, bigorna e barulho. Amo esse lugar."]},

	# ------------------------------------------------ Mistwatch
	"selene": {"nome": "Selene", "titulo": "Maga das Brumas", "cidade": "mistwatch", "pos": Vector3(238, 0.14, 102), "giro": PI,
		"roupa": "maga", "tom": Color(0.35, 0.5, 0.95), "arma": "cajado",
		"falas": ["A névoa daqui escuta. Fala com educação.", "Os faróis não guiam barcos. Guiam o que sobe do fundo."]},
	"oren": {"nome": "Irmão Oren", "titulo": "Santuário da Névoa", "cidade": "mistwatch", "pos": Vector3(241, 0.14, 52), "giro": 0.5,
		"roupa": "viajante", "tom": Color(0.85, 0.88, 0.95), "careca": true,
		"falas": ["Seis deuses olham por aqui. Nem todos gostam do que veem.",
			"Bicho abençoado brilha. Amaldiçoado também. Os dois mordem."]},
	"lia": {"nome": "Lia", "cidade": "mistwatch", "pos": Vector3(238, 0.14, 92), "roupa": "mulher", "tom": Color(0.4, 0.75, 0.75),
		"rota": [Vector3(238, 0.14, 94), Vector3(238, 0.14, 76)],
		"falas": ["Anda no meio da passarela. A beirada é escorregadia."]},
	"rui": {"nome": "Rui", "cidade": "mistwatch", "pos": Vector3(176, 0.14, 112), "tom": Color(0.55, 0.6, 0.5),
		"rota": [Vector3(172, 0.14, 112), Vector3(216, 0.14, 112)],
		"falas": ["Trago peixe do lago. Trago menos do que sai."]},
	"dario": {"nome": "Dario", "titulo": "Pescador", "cidade": "mistwatch", "pos": Vector3(262, 0.14, 148.5), "giro": 0.0, "tom": Color(0.8, 0.7, 0.45),
		"cabelo": Color(0.7, 0.7, 0.72),
		"falas": ["Shhh. Tá mordendo.", "Já fisguei uma bota, um elmo e um desgosto."]},

	# ------------------------------------------------ Anões
	"durgan": {"nome": "Durgan", "titulo": "Mestre da forja", "cidade": "anoes", "pos": Vector3(-239.4, 17, -208.4), "giro": 0.0,
		"roupa": "anao", "tom": Color(0.75, 0.4, 0.25), "cabelo": Color("#c4561c"),
		"falas": ["Humano alto. Cuidado com a viga.", "Minha avó forjou o portão. Ninguém passa sem convite."]},
	"hilde": {"nome": "Hilde", "cidade": "anoes", "pos": Vector3(-233, 17, -196), "giro": PI / 2.0, "roupa": "anao", "tom": Color(0.55, 0.5, 0.45),
		"cabelo": Color("#b9b2a6"),
		"falas": ["Minério bom canta quando bate. O ruim só reclama.", "Os ogros ficam lá pro leste. Longe, ainda bem."]},
	"borin": {"nome": "Borin", "cidade": "anoes", "pos": Vector3(-208, 17, -196), "roupa": "anao", "tom": Color(0.5, 0.45, 0.35),
		"rota": [Vector3(-208, 17, -198), Vector3(-196, 17, -214)],
		"falas": ["Subi a montanha toda pra esquecer o martelo.", "Cerveja de anão tem pedaço. É assim mesmo."]},
}

## Sinal de cada pessoa ("!", "?", "…" ou ""), refeito duas vezes por segundo: o mapa lê daqui.
static var sinais := {}

var jogador: Jogador
var moradores := {}                   # id → Morador (só quem já nasceu)

var _nascidas := {}
var _fila: Array = []
var _quadro := 0
var _relogio := 0.0
var _perto: Morador
var _com: Morador                     # com quem a conversa está aberta
var _segurou := 0.0
var _ate_soltar := false
var _chamada: VBoxContainer
var _convite: Label
var _barra: ProgressBar
var _tela: Control
var _titulo: Label
var _fala: Label
var _respostas: VBoxContainer


static func nome_de(id: String) -> String:
	return GENTE.get(id, {}).get("nome", id)


func _ready() -> void:
	layer = 5
	add_to_group("npcs")
	_montar_tela()


## A cidade inteira de uma vez (testes e fotos).
func nascer(cidade: String) -> void:
	_nascidas[cidade] = true
	for id: String in GENTE:
		if GENTE[id]["cidade"] == cidade:
			_nasce(id)


func _nasce(id: String) -> void:
	if moradores.has(id):
		return
	var m := Morador.new()
	m.id = id
	m.dados = GENTE[id]
	get_parent().add_child(m)
	moradores[id] = m
	m.sinalizar(Missoes.marcador(jogador, id))


func _povoar() -> void:
	for cidade: String in CIDADES:
		if _nascidas.has(cidade):
			continue
		var plano: Vector3 = jogador.global_position - CIDADES[cidade]
		if Vector2(plano.x, plano.z).length() < NASCER_A:
			_nascidas[cidade] = true
			for id: String in GENTE:
				if GENTE[id]["cidade"] == cidade:
					_fila.append(id)
	_quadro += 1
	if not _fila.is_empty() and _quadro % 4 == 0:
		_nasce(_fila.pop_front())


func pode_interagir() -> bool:
	return _perto != null and not jogador.em_menu and not jogador.morto


func bloqueia_habilidade_e() -> bool:
	return _ate_soltar or _com != null or pode_interagir()


func _process(delta: float) -> void:
	if jogador == null or not jogador.is_inside_tree():
		return
	_povoar()
	_perto = null
	var melhor := DISTANCIA
	for m: Morador in moradores.values():
		m.viver(delta, jogador)
		var d := m.global_position.distance_to(jogador.global_position)
		if d < melhor:
			melhor = d
			_perto = m
	_relogio -= delta
	if _relogio <= 0.0:
		_relogio = 0.5
		for id: String in GENTE:
			sinais[id] = Missoes.marcador(jogador, id)
			if moradores.has(id):
				moradores[id].sinalizar(sinais[id])

	var e := Input.is_action_pressed("hab_e")
	if not e:
		_ate_soltar = false
	var pode := pode_interagir()
	_chamada.visible = pode
	if pode:
		_convite.text = "Segura  E  ·  Falar com %s" % _perto.dados["nome"]
	if not pode or not e or _ate_soltar:
		_segurou = 0.0
	else:
		_segurou += delta
		if _segurou >= TEMPO_E:
			_ate_soltar = true
			conversar(_perto.id)
	_barra.value = _segurou
	_barra.visible = _segurou > 0.0


# ---------------------------------------------------------------- conversa

func conversar(id: String) -> void:
	_nasce(id)
	_com = moradores[id]
	_com.ocupado = true
	jogador.em_menu = true
	jogador.set_process_unhandled_input(false)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_chamada.hide()
	_tela.show()
	Missoes.falar(jogador, id)
	_entrada()


func fechar() -> void:
	if _com:
		_com.ocupado = false
		_com = null
	_tela.hide()
	jogador.em_menu = false
	jogador.set_process_unhandled_input(true)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _entrada(recado := "") -> void:
	var id := _com.id
	var dados: Dictionary = _com.dados
	_titulo.text = dados["nome"] + ("  ·  " + dados["titulo"] if dados.has("titulo") else "")
	_fala.text = recado if not recado.is_empty() else dados["falas"][0]
	_limpar()
	for m: String in Missoes.TODAS:
		if Missoes.estado(jogador, m) == "pronta" and Missoes.entrega_em(m) == id:
			_resposta("✓  Entregar: %s" % Missoes.TODAS[m]["nome"], _entregar.bind(m), Color("#ffd86a"))
	for m: String in Missoes.TODAS:
		var q: Dictionary = Missoes.TODAS[m]
		if q["npc"] != id:
			continue
		match Missoes.estado(jogador, m):
			"nova":
				_resposta("!  %s   (pra nível %d)" % [q["nome"], q["nivel"]], _ver.bind(m), Color("#ffd86a"))
			"ativa":
				_resposta("…  %s   %s" % [q["nome"], Missoes.progresso(jogador, m)], _lembrar.bind(m), Color("#c9c2b0"))
	if dados.get("licencas", false):
		for lid: String in Licencas.TODAS:
			if not Licencas.tem(jogador, lid):
				_resposta("%s   (%d moedas)" % [Licencas.TODAS[lid]["nome"], Licencas.TODAS[lid]["preco"]], _oferta.bind(lid), Color("#9ed6ff"))
	if dados.get("licencas", false):
		for l: Dictionary in Terrenos.LOTES:
			if not jogador.terrenos.get(l["id"], false):
				_resposta("Terreno: %s   (%d moedas, nível %d)" % [l["nome"], l["preco"], l["nivel"]], _oferta_terreno.bind(l["id"]), Color("#e8c98a"))
	if dados.get("montarias", false):
		for mid: String in Montaria.TODAS:
			var m: Dictionary = Montaria.TODAS[mid]
			if not jogador.montarias.get(mid, false):
				_resposta("%s   (%d moedas, nível %d)" % [m["nome"], m["preco"], m["nivel"]], _oferta_montaria.bind(mid), Color("#c6e8a0"))
			elif jogador.montaria_ativa != mid:
				_resposta("Usar o(a) %s" % String(m["nome"]).to_lower(), _escolher_montaria.bind(mid), Color("#c6e8a0"))
	if dados["falas"].size() > 1:
		_resposta("Me conta alguma coisa.", _papo)
	_resposta("Até mais.", fechar)


func _oferta_terreno(id: String) -> void:
	var l: Dictionary = Terrenos.LOTES[Terrenos.indice_de(id)]
	_fala.text = "%s\n\n%s\nCom a escritura tu ganha: casa, fogueira de descanso (cura tudo e é onde tu volta quando cair) e +%d de espaço na mochila.\nPreço: %d moedas. Vale a partir do nível %d." % [l["nome"], l["texto"], Terrenos.MOCHILA_POR_TERRENO, l["preco"], l["nivel"]]
	_limpar()
	_resposta("Comprar a escritura", _comprar_terreno.bind(id), Color("#ffd86a"))
	_resposta("Deixa pra lá.", _entrada)


func _comprar_terreno(id: String) -> void:
	var motivo := Terrenos.comprar(jogador, id)
	if motivo.is_empty():
		Som.tocar(jogador, "nivel", -8.0, 0.0)
		_entrada("Escritura registrada. A fogueira já está acesa lá.")
	else:
		_entrada(motivo)


func _oferta_montaria(id: String) -> void:
	var m: Dictionary = Montaria.TODAS[id]
	_fala.text = "%s\n\n%s\nPreço: %d moedas. Vale a partir do nível %d." % [m["nome"], m["texto"], m["preco"], m["nivel"]]
	_limpar()
	_resposta("Comprar", _comprar_montaria.bind(id), Color("#ffd86a"))
	_resposta("Deixa pra lá.", _entrada)


func _comprar_montaria(id: String) -> void:
	var motivo := Montaria.comprar(jogador, id)
	if motivo.is_empty():
		Som.tocar(jogador, "nivel", -8.0, 0.0)
		_entrada("Negócio fechado. Aperta G que ela vem. Cuida bem.")
	else:
		_entrada(motivo)


func _escolher_montaria(id: String) -> void:
	jogador.montaria_ativa = id
	Progresso.salvar(jogador)
	_entrada("Combinado: agora o G chama o(a) %s." % String(Montaria.TODAS[id]["nome"]).to_lower())


func _oferta(id: String) -> void:
	var l: Dictionary = Licencas.TODAS[id]
	_fala.text = "%s\n\n%s\nPreço: %d moedas. Vale a partir do nível %d." % [l["nome"], l["texto"], l["preco"], l["nivel"]]
	_limpar()
	_resposta("Comprar", _comprar_licenca.bind(id), Color("#ffd86a"))
	_resposta("Deixa pra lá.", _entrada)


func _comprar_licenca(id: String) -> void:
	var motivo := Licencas.comprar(jogador, id)
	if motivo.is_empty():
		Som.tocar(jogador, "nivel", -8.0, 0.0)
		_entrada("Pronto, está no registro. %s" % Licencas.TODAS[id]["texto"])
	else:
		_entrada(motivo)


func _papo() -> void:
	var falas: Array = _com.dados["falas"]
	var outras := falas.filter(func(f): return f != _fala.text)
	_entrada(outras.pick_random() if not outras.is_empty() else falas[0])


func _ver(id: String) -> void:
	var q: Dictionary = Missoes.TODAS[id]
	_fala.text = "%s\n\nPrêmio: %s." % [q["texto"], Missoes.texto_do_premio(id)]
	if jogador.nivel + 3 < q["nivel"]:
		_fala.text += "\n(Recomendado nível %d: você está no %d.)" % [q["nivel"], jogador.nivel]
	_limpar()
	_resposta("Aceito.", _aceitar.bind(id), Color("#ffd86a"))
	_resposta("Agora não.", _entrada)


func _aceitar(id: String) -> void:
	Missoes.aceitar(jogador, id)
	jogador.avisar.emit("Missão aceita: %s" % Missoes.TODAS[id]["nome"], Color("#ffd86a"))
	_com.sinalizar(Missoes.marcador(jogador, _com.id))
	_entrada("Boa sorte. Eu espero aqui.")


func _lembrar(id: String) -> void:
	_entrada(Missoes.TODAS[id]["texto"])


func _entregar(id: String) -> void:
	var premio := Missoes.entregar(jogador, id)
	if premio.is_empty():
		_entrada()
		return
	jogador.avisar.emit("Missão cumprida: %s" % Missoes.TODAS[id]["nome"], Color("#8fe08f"))
	Som.tocar(jogador, "nivel", -8.0, 0.0)
	_com.sinalizar(Missoes.marcador(jogador, _com.id))
	_entrada("%s\n\nVocê recebeu: %s." % [Missoes.TODAS[id]["fim"], premio])


func _limpar() -> void:
	for filho in _respostas.get_children():
		_respostas.remove_child(filho)
		filho.queue_free()


func _resposta(texto: String, acao: Callable, cor := Color.TRANSPARENT) -> void:
	var botao := Button.new()
	botao.text = texto
	botao.focus_mode = Control.FOCUS_NONE
	botao.alignment = HORIZONTAL_ALIGNMENT_LEFT
	botao.add_theme_font_size_override("font_size", 15)
	botao.custom_minimum_size.y = 30
	if cor.a > 0.0:
		botao.add_theme_color_override("font_color", cor)
	for par: Array in [["normal", Color("#27251f"), Color("#5a4c35")], ["hover", Color("#413420"), Color("#bd9a61")]]:
		var caixa := Estilo.caixa(par[1], par[2], 4, 1)
		caixa.set_content_margin_all(5)
		caixa.content_margin_left = 12
		botao.add_theme_stylebox_override(par[0], caixa)
	botao.pressed.connect(acao)
	_respostas.add_child(botao)


func _montar_tela() -> void:
	var centro := CenterContainer.new()
	add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	centro.position.y -= 160
	centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chamada = VBoxContainer.new()
	_chamada.mouse_filter = Control.MOUSE_FILTER_IGNORE
	centro.add_child(_chamada)
	_convite = Estilo.rotulo(18)
	_convite.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_chamada.add_child(_convite)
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
	coluna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var painel := PanelContainer.new()
	painel.custom_minimum_size.x = 700
	var fundo := Estilo.caixa(Color("#191815"), Color("#b18b54"), 8, 2)
	fundo.set_content_margin_all(18)
	painel.add_theme_stylebox_override("panel", fundo)
	coluna.add_child(painel)
	var itens := VBoxContainer.new()
	itens.add_theme_constant_override("separation", 8)
	painel.add_child(itens)
	_titulo = Estilo.rotulo(22, Color("#eec888"))
	itens.add_child(_titulo)
	_fala = Estilo.rotulo(17)
	_fala.custom_minimum_size.x = 660
	_fala.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	itens.add_child(_fala)
	_respostas = VBoxContainer.new()
	_respostas.add_theme_constant_override("separation", 4)
	itens.add_child(_respostas)
	_tela.hide()


func _input(event: InputEvent) -> void:
	if _com and (event.is_action_pressed("ficha") or event.is_action_pressed("ui_cancel")):
		get_viewport().set_input_as_handled()
		if event.is_action_pressed("ui_cancel"):
			fechar()
