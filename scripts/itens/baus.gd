class_name Baus
extends CanvasLayer
## Baús e lugares de inspeção espalhados pelo mundo, e a tela de "vasculhar": segura E perto do baú
## e os quadradinhos vão enchendo, um por um, e revelando o que tem dentro (como alguém revirando).
## Baú trancado pede a Licença de Arrombador; ruína, a de Explorador; selado, a de Mestre (Guilda de Oakhaven).

const ALCANCE := 2.7
const SORTE_DO_BAU := 0.05                 # cada ponto de sorte acelera a busca em 5%

## [id, tipo, tier, nível dos itens, x, z, giro]. A posição é uma dica: o baú vai pro lugar livre mais perto.
const LOCAIS := [
	["oak_fundos", "bau", 0, 1, -14.0, 16.0, 0.4], ["oak_feira", "bau", 0, 1, 14.5, -20.0, -1.2],
	["oak_taverna", "bau", 1, 3, -8.6, -4.4, PI],
	["campo_moinho", "bau", 0, 2, -36.0, 134.0, 0.8], ["campo_leste", "bau", 0, 2, 60.0, 150.0, 2.0],
	["campo_sul", "bau", 0, 3, 80.0, 185.0, 0.2], ["campo_carroca", "ruina", 0, 3, -60.0, 210.0, 0.5],
	["flo_tronco", "bau", 0, 3, -20.0, -120.0, 1.1], ["flo_trilha", "ruina", 0, 4, 10.0, -150.0, 0.0],
	["flo_mata", "bau", 0, 5, 30.0, -180.0, 2.4], ["flo_toca", "bau", 1, 9, -70.0, -250.0, 0.3],
	["iron_feira", "bau", 0, 5, -206.0, 30.0, 1.6], ["iron_menagem", "bau", 1, 6, -228.0, -5.0, 0.0],
	["mist_doca", "bau", 1, 6, 232.0, 100.0, 1.0], ["mist_barco", "bau", 0, 4, 250.0, 126.0, 2.8],
	["anoes_forja", "bau", 1, 8, -236.0, -205.0, 0.0], ["anoes_selado", "bau", 2, 12, -190.0, -190.0, 3.4],
	["estrada_velha", "ruina", 0, 11, -150.0, -100.0, 1.0],
	["pant_ilha", "bau", 0, 8, 100.0, 10.0, 0.9], ["pant_carroca", "ruina", 0, 8, 110.0, -40.0, 2.0],
	["band_capitao", "bau", 1, 14, -236.0, 168.0, 0.0], ["band_tenda", "bau", 0, 13, -246.0, 178.0, 1.5],
	["somb_ruina", "bau", 1, 20, 275.0, -200.0, 0.6], ["somb_altar", "ruina", 0, 20, 260.0, -220.0, 2.2],
	["somb_selado", "bau", 2, 22, 285.0, -230.0, 4.0],
	["ogro_tenda", "bau", 1, 26, 440.0, -88.0, 0.0], ["ogro_tesouro", "bau", 2, 28, 452.0, -100.0, 1.4],
	["cinz_acampamento", "bau", 1, 33, 40.0, -360.0, 0.5], ["crat_selado", "bau", 2, 42, 44.0, -498.0, 0.0],
	["gelo_selado", "bau", 2, 34, -196.0, 405.0, 0.0], ["temp_selado", "bau", 2, 36, 260.0, 400.0, 0.0],
	["ven_selado", "bau", 2, 38, -480.0, -138.0, 0.0],
]

var jogador: Jogador
var baus: Array[Bau] = []
var _perto: Bau
var _atual: Bau
var _ate_soltar := false
var _mostrar := 0.0                       # tempo que a tela continua depois da última revelação
var _chamada: VBoxContainer
var _convite: Label
var _painel: PanelContainer
var _titulo: Label
var _fileira: HBoxContainer
var _legenda: Label
var _casas: Array = []                    # por coisa: {"fundo": Panel, "enche": ColorRect, "nome": Label}
var _montado_de: Bau


func _ready() -> void:
	layer = 5
	add_to_group("npcs")                  # o jogador pergunta a quem está no grupo se o E é dele
	_montar_tela()
	jogador.levou_dano.connect(_interromper)
	_posicionar()
	if jogador.baus.is_empty() and jogador.nivel <= 2:
		get_tree().create_timer(9.0).timeout.connect(_dica)


func _dica() -> void:
	if is_instance_valid(jogador) and jogador.baus.is_empty():
		jogador.avisar.emit("Tem baús espalhados pela vila: chega perto e segura E.", Estilo.DESTAQUE)


func bloqueia_habilidade_e() -> bool:
	return _atual != null or (_perto != null and _falta_licenca(_perto).is_empty() and not _perto.vazio()
		and not jogador.em_menu and not jogador.morto)


# ---------------------------------------------------------------- onde ficam

func _posicionar() -> void:
	for i in 12:
		await get_tree().physics_frame        # espera o chão e as construções existirem
	var espaco := jogador.get_world_3d().direct_space_state
	for dados: Array in LOCAIS:
		var onde := _lugar_livre(espaco, Vector2(dados[4], dados[5]))
		if onde == Vector3.INF:
			push_warning("Baú %s sem lugar livre" % dados[0])
			continue
		var b := Bau.new()
		b.id = dados[0]
		b.tipo = dados[1]
		b.tier = dados[2]
		b.nivel = dados[3]
		b.position = onde
		b.rotation.y = dados[6]
		get_parent().add_child(b)
		baus.append(b)
		_lembrar(b)


## Se esse baú foi esvaziado há pouco, ele continua vazio e aberto.
func _lembrar(b: Bau) -> void:
	var quando: float = jogador.baus.get(b.id, 0.0)
	if quando > 0.0 and Time.get_unix_time_from_system() - quando < Bau.RENOVA:
		b.conteudo = [{"moedas": 0}]
		b.progresso = [1.0]
		b.revelado = [true]
		b.abrir_tampa(true)


func _lugar_livre(espaco: PhysicsDirectSpaceState3D, dica: Vector2) -> Vector3:
	var caixa := BoxShape3D.new()
	caixa.size = Vector3(1.5, 0.9, 1.3)
	for raio in [0.0, 1.4, 2.6, 3.8, 5.2, 7.0, 9.0]:
		for k in (1 if raio == 0.0 else 10):
			var a := TAU * k / 10.0
			var p: Vector2 = dica + Vector2(cos(a), sin(a)) * raio
			var h := Relevo.altura(p.x, p.y)
			var de := Vector3(p.x, maxf(h, 0.0) + 2.5, p.y)
			var chao := espaco.intersect_ray(PhysicsRayQueryParameters3D.create(de, Vector3(p.x, minf(h, 0.0) - 2.0, p.y), Jogador.CAMADA_MUNDO))
			if chao.is_empty() or chao["position"].y < -0.35:
				continue                       # sem chão, ou debaixo d'água
			var y: float = chao["position"].y
			var q := PhysicsShapeQueryParameters3D.new()
			q.shape = caixa
			q.transform = Transform3D(Basis(), Vector3(p.x, y + 0.6, p.y))
			q.collision_mask = Jogador.CAMADA_MUNDO | Jogador.CAMADA_VEGETACAO
			if not espaco.intersect_shape(q, 1).is_empty():
				continue
			if _perto_de_morador(p) or Relevo.inclinacao(p.x, p.y) > 0.5:
				continue
			return Vector3(p.x, y, p.y)
	return Vector3.INF


func _perto_de_morador(p: Vector2) -> bool:
	for id: String in Povo.GENTE:
		var dados: Dictionary = Povo.GENTE[id]
		var pontos: Array = [dados["pos"]]
		pontos.append_array(dados.get("rota", []))
		for q: Vector3 in pontos:
			if Vector2(q.x, q.z).distance_to(p) < 2.6:
				return true
	return false


# ---------------------------------------------------------------- a cada quadro

func _process(delta: float) -> void:
	if jogador == null or not jogador.is_inside_tree():
		return
	_perto = _mais_perto()
	var e := Input.is_action_pressed("hab_e")
	if not e:
		_ate_soltar = false
	var livre := _perto != null and not jogador.em_menu and not jogador.morto
	var falta := _falta_licenca(_perto) if livre else ""
	var pode := livre and falta.is_empty() and not _perto.vazio()
	_chamada.visible = livre and (not falta.is_empty() or pode)
	if livre and not falta.is_empty():
		_convite.text = "%s  ·  precisa da %s  (Guilda de Oakhaven)" % [_perto.rotulo(), Licencas.TODAS[_perto.licenca_exigida()]["nome"]]
		_convite.add_theme_color_override("font_color", Color("#e59a7a"))
	elif pode:
		_convite.text = "Segura  E  ·  %s" % _perto.rotulo()
		_convite.add_theme_color_override("font_color", Estilo.TEXTO)
	if pode and e and not _ate_soltar:
		if _atual != _perto:
			_comecar(_perto)
		_avancar(delta)
	else:
		_atual = null
	jogador.vasculhando = _atual != null
	_mostrar = maxf(0.0, _mostrar - delta)
	var vendo := _perto != null and livre and not _perto.conteudo.is_empty() and (not _perto.vazio() or _mostrar > 0.0)
	_painel.visible = vendo
	if vendo and _montado_de != _perto:
		_montar_casas(_perto)


func _mais_perto() -> Bau:
	var melhor: Bau = null
	var d_melhor := ALCANCE
	for b in baus:
		var d := b.global_position.distance_to(jogador.global_position)
		if d < d_melhor:
			d_melhor = d
			melhor = b
	return melhor


## "" se pode mexer; senão o id da licença que falta.
func _falta_licenca(b: Bau) -> String:
	var id := b.licenca_exigida()
	if id.is_empty() or Licencas.tem(jogador, id):
		return ""
	return id


func _interromper(_quanto: float) -> void:
	if _atual != null:
		_atual = null
		_ate_soltar = true                # tomou pancada: precisa soltar e apertar de novo


func _comecar(b: Bau) -> void:
	_atual = b
	if b.conteudo.is_empty() or (b.vazio() and Time.get_unix_time_from_system() - jogador.baus.get(b.id, 0.0) >= Bau.RENOVA):
		b.encher(jogador.atributos.get("sorte", 0))
	_montar_casas(b)


func _avancar(delta: float) -> void:
	var b := _atual
	var i := b.revelado.find(false)
	if i < 0:
		return
	var rapidez: float = (1.0 + SORTE_DO_BAU * jogador.atributos.get("sorte", 0)) * jogador.velocidade_de_busca()
	b.progresso[i] += delta * rapidez
	var total := b.tempo_de(i)
	_desenhar(i, clampf(b.progresso[i] / total, 0.0, 1.0))
	if b.progresso[i] >= total:
		_revelar(b, i)


func _revelar(b: Bau, i: int) -> void:
	b.revelado[i] = true
	var c: Dictionary = b.conteudo[i]
	var cor := Color("#e8c14a")
	var nome := ""
	if c.has("moedas"):
		jogador.moedas += c["moedas"]
		nome = "%d moedas" % c["moedas"]
		jogador.avisar.emit("+%s" % nome, cor)
	else:
		var peca: Dictionary = c["item"]
		cor = Itens.CORES[peca["raridade"]]
		nome = Itens.titulo(peca)
		jogador.pegar_item(peca)
	_desenhar(i, 1.0, cor, nome)
	_legenda.text = nome
	_legenda.add_theme_color_override("font_color", cor)
	Efeitos.explosao(b.get_parent(), b.global_position + Vector3(0, 0.9, 0), cor, 14, 2.2, false)
	Som.tocar(jogador, "carga_pronta", -10.0, 0.08 * i)
	_mostrar = 2.4
	if b.vazio():
		b.abrir_tampa(true)
		jogador.baus[b.id] = Time.get_unix_time_from_system()
		Progresso.salvar(jogador)
		_atual = null
		_ate_soltar = true


# ---------------------------------------------------------------- a tela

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
	_chamada.hide()

	var meio := Control.new()
	add_child(meio)
	meio.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	meio.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_painel = PanelContainer.new()
	var fundo := Estilo.caixa(Color(0.07, 0.062, 0.05, 0.86), Color("#b18b54"), 8, 2)
	fundo.set_content_margin_all(14)
	_painel.add_theme_stylebox_override("panel", fundo)
	_painel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	meio.add_child(_painel)
	_painel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)    # janela de saque, à direita da mira
	_painel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_painel.position.x -= 90.0
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 8)
	coluna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_painel.add_child(coluna)
	_titulo = Estilo.rotulo(19, Color("#eec888"))
	_titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coluna.add_child(_titulo)
	_fileira = HBoxContainer.new()
	_fileira.add_theme_constant_override("separation", 8)
	_fileira.alignment = BoxContainer.ALIGNMENT_CENTER
	_fileira.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coluna.add_child(_fileira)
	_legenda = Estilo.rotulo(16)
	_legenda.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_legenda.custom_minimum_size.y = 22
	coluna.add_child(_legenda)
	_painel.hide()


func _montar_casas(b: Bau) -> void:
	_montado_de = b
	for f in _fileira.get_children():
		_fileira.remove_child(f)
		f.queue_free()
	_casas.clear()
	_titulo.text = "%s  ·  nível %d" % [b.titulo(), b.nivel]
	_legenda.text = ""
	for i in b.conteudo.size():
		var fundo := Panel.new()
		fundo.custom_minimum_size = Vector2(66, 66)
		fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var enche := ColorRect.new()
		enche.color = Color(0.85, 0.7, 0.35, 0.5)
		enche.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fundo.add_child(enche)
		var nome := Estilo.rotulo(12)
		nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nome.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		nome.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		nome.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		fundo.add_child(nome)
		_fileira.add_child(fundo)
		_casas.append({"fundo": fundo, "enche": enche, "nome": nome})
		if b.revelado[i]:
			var c: Dictionary = b.conteudo[i]
			_desenhar(i, 1.0, Color("#e8c14a") if c.has("moedas") else Itens.CORES[c["item"]["raridade"]],
				"moedas" if c.has("moedas") else Itens.NOMES_ESPACO[c["item"]["espaco"]])
		else:
			_desenhar(i, b.progresso[i] / b.tempo_de(i))


## Uma casa da busca: "feito" mostra a cor da raridade e o que era; antes disso, o quadrado enche de baixo pra cima.
func _desenhar(i: int, fracao: float, cor := Color.TRANSPARENT, texto := "") -> void:
	if i >= _casas.size():
		return
	var casa: Dictionary = _casas[i]
	var fundo: Panel = casa["fundo"]
	var enche: ColorRect = casa["enche"]
	var feita := cor.a > 0.0
	fundo.add_theme_stylebox_override("panel", Estilo.caixa(cor.darkened(0.55) if feita else Color(0.12, 0.11, 0.1, 0.95),
		cor if feita else Color("#5a4c35"), 5, 3 if feita else 2))
	enche.visible = not feita
	enche.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	enche.offset_top = -66.0 * fracao
	enche.offset_bottom = 0.0
	var nome: Label = casa["nome"]
	nome.text = texto.replace(" moedas", "\nmoedas") if feita else "?"
	nome.add_theme_color_override("font_color", cor if feita else Color("#6d6350"))
