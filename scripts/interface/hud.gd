class_name Hud
extends CanvasLayer
## Tela de status: vida, vigor, XP, bússola, minimapa, habilidade E, mira e avisos.

var jogador: Jogador
var floresta: Floresta

var _txt_classe: Label
var _barra_vida: ProgressBar
var _txt_vida: Label
var _barra_vigor: ProgressBar
var _barra_xp: ProgressBar
var _barra_carga: ProgressBar
var _barra_arma: ProgressBar
var _txt_arma: Label
var _txt_dons: Label                 # os dons dos acessórios vestidos
var _dons_visto := ""
var _noticias: VBoxContainer
var _historico: VBoxContainer     # quem tu matou e quem te matou
var _bolsa: Label                 # poções e minério
var _missoes: Label               # o que está em andamento, embaixo do minimapa
var _chefe: VBoxContainer
var _chefe_nome: Label
var _chefe_barra: ProgressBar
var _cheio_carga: StyleBoxFlat
var _aviso: Label
var _tempo_aviso := 0.0
var _ferida: ColorRect
var _fade: ColorRect                 # escurece a tela quando o personagem cai
var _escuro: ColorRect            # cegueira (escuridão e fumaça)
var _ajuda: PanelContainer
const PODERES_EQUIPADOS := {
	"botas": [Forja.BOTAS, "Passo Fantasma"],
	"capacete": [Forja.ELMO, "Guarda Instintiva"],
	"escudo": [Forja.ESCUDO, "Touros Rúnicos"],
}

var _forja: Label
var _texto_ajuda: Label
var _perf: Label
var _arma_ajuda := ""
var _tinha_arma := false
var _nome_habilidade: Label
var _ultima_habilidade := -1
var _tempo_habilidade := 0.0
var _minimapa: Mapa
var _roda: Roda
var _mapa_grande: Mapa


func _ready() -> void:
	_ferida = ColorRect.new()
	_ferida.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ferida.color = Color(0.8, 0.05, 0.05, 0.0)
	_ferida.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_ferida)
	_fade = ColorRect.new()
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.color = Color(0, 0, 0, 0.0)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fade)
	_escuro = ColorRect.new()
	_escuro.set_anchors_preset(Control.PRESET_FULL_RECT)
	_escuro.color = Color(0.06, 0.03, 0.1, 0.0)
	_escuro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_escuro)

	# alto à esquerda: nível, moedas e a arma
	_txt_classe = _rotulo(18)
	_txt_classe.position = Vector2(24, 16)
	_txt_arma = _rotulo(14, Estilo.FRACO)
	_txt_arma.position = Vector2(24, 42)
	_txt_dons = _rotulo(13, Color("#9ed6ff"))
	_txt_dons.position = Vector2(24, 74)
	_barra_arma = Estilo.barra(Estilo.DESTAQUE, 1)
	_barra_arma.position = Vector2(24, 62)
	_barra_arma.custom_minimum_size = Vector2(180, 4)
	add_child(_barra_arma)
	_forja = _rotulo(13, Color("#9edfee"))
	_forja.position = Vector2(24, 76)

	# embaixo no meio: vida, vigor, habilidades e a linha de experiência
	_barra_vida = Estilo.barra(Estilo.VIDA)
	_ancorar(_barra_vida, Control.PRESET_CENTER_BOTTOM, Rect2(-160, -112, 320, 13))
	add_child(_barra_vida)
	_txt_vida = Estilo.rotulo(11)
	_txt_vida.set_anchors_preset(Control.PRESET_FULL_RECT)
	_txt_vida.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_txt_vida.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_barra_vida.add_child(_txt_vida)
	_barra_vigor = Estilo.barra(Estilo.VIGOR)
	_ancorar(_barra_vigor, Control.PRESET_CENTER_BOTTOM, Rect2(-160, -96, 320, 5))
	add_child(_barra_vigor)
	_barra_xp = Estilo.barra(Color("#5b86c4"), 0)
	_ancorar(_barra_xp, Control.PRESET_CENTER_BOTTOM, Rect2(-210, -9, 420, 3))
	add_child(_barra_xp)

	_missoes = Estilo.rotulo(13, Estilo.TEXTO)
	_ancorar(_missoes, Control.PRESET_TOP_RIGHT, Rect2(-316, 186, 300, 150))
	_missoes.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(_missoes)

	# avisos de itens e níveis: embaixo à esquerda
	_noticias = VBoxContainer.new()
	_noticias.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_noticias.alignment = BoxContainer.ALIGNMENT_END
	_ancorar(_noticias, Control.PRESET_BOTTOM_LEFT, Rect2(24, -170, 420, 146))
	add_child(_noticias)
	_bolsa = Estilo.rotulo(13, Estilo.FRACO)
	_ancorar(_bolsa, Control.PRESET_BOTTOM_RIGHT, Rect2(-250, -92, 226, 80))
	_bolsa.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_bolsa.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	add_child(_bolsa)
	_historico = VBoxContainer.new()
	_historico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_historico.add_theme_constant_override("separation", 0)
	_historico.position = Vector2(24, 162)
	add_child(_historico)
	_montar_chefe()

	var bussola := Bussola.new()
	bussola.jogador = jogador
	_ancorar(bussola, Control.PRESET_CENTER_TOP, Rect2(-210, 12, 420, 26))
	add_child(bussola)

	_minimapa = Mapa.new()
	_minimapa.jogador = jogador
	_minimapa.floresta = floresta
	_ancorar(_minimapa, Control.PRESET_TOP_RIGHT, Rect2(-174, 16, 158, 158))
	add_child(_minimapa)

	_mapa_grande = Mapa.new()
	_mapa_grande.jogador = jogador
	_mapa_grande.floresta = floresta
	_mapa_grande.grande = true
	_ancorar(_mapa_grande, Control.PRESET_CENTER, Rect2(-355, -355, 710, 710))
	_mapa_grande.visible = false
	add_child(_mapa_grande)

	_montar_mira()
	var ficha := Ficha.new()
	ficha.jogador = jogador
	add_child(ficha)
	_montar_habilidades()

	_aviso = _rotulo(30, Estilo.DESTAQUE)
	_ancorar(_aviso, Control.PRESET_CENTER, Rect2(-300, -160, 600, 46))
	_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	_nome_habilidade = _rotulo(16)
	_ancorar(_nome_habilidade, Control.PRESET_CENTER_BOTTOM, Rect2(-300, -142, 600, 24))
	_nome_habilidade.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_nome_habilidade.hide()

	# a ajuda só aparece quando pedida (H)
	_ajuda = PanelContainer.new()
	var caixa := Estilo.caixa()
	caixa.set_content_margin_all(14)
	_ajuda.add_theme_stylebox_override("panel", caixa)
	_ajuda.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ancorar(_ajuda, Control.PRESET_CENTER_LEFT, Rect2(24, -110, 430, 220))
	add_child(_ajuda)
	_texto_ajuda = Estilo.rotulo(15)
	_ajuda.add_child(_texto_ajuda)
	_ajuda.hide()

	_perf = _rotulo(13, Estilo.FRACO)
	_ancorar(_perf, Control.PRESET_TOP_RIGHT, Rect2(-230, 344, 214, 76))
	_perf.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_perf.visible = false

	jogador.levou_dano.connect(func(_q): _ferida.color.a = 0.35)
	jogador.subiu_de_nivel.connect(func(n): mostrar_aviso("Nível %d" % n, Estilo.DESTAQUE, 2.5))
	jogador.morreu.connect(func(): mostrar_aviso("Você caiu... voltando pra cidade", Color(1.0, 0.5, 0.4), 3.0))
	jogador.avisar.connect(noticia)
	jogador.abateu.connect(func(quem): registrar("Você derrotou %s" % quem, Color("#8fe08f")))
	jogador.morreu.connect(_registrar_morte)
	noticia.call_deferred("H mostra os controles", Estilo.FRACO)


func _registrar_morte() -> void:
	var quem: Dictionary = jogador.ultimo_agressor
	if quem.is_empty():
		registrar("Você caiu", Color("#ff7a6b"))
		return
	var texto := "%s te matou com %s" % [quem["nome"], quem["golpe"].to_lower()]
	if not quem["visivel"]:
		texto += "   [inimigo invisível: provável erro do jogo]"
	registrar(texto, Color("#ff7a6b"))
	jogador.ultimo_agressor = {}


## Histórico de combate à esquerda: no máximo cinco linhas, cada uma some depois de um tempo.
func registrar(texto: String, cor: Color) -> void:
	while _historico.get_child_count() >= 5:
		var velha := _historico.get_child(0)
		_historico.remove_child(velha)
		velha.queue_free()
	var l := Estilo.rotulo(13, cor)
	l.text = texto
	_historico.add_child(l)
	var t := l.create_tween()
	t.tween_interval(12.0)
	t.tween_property(l, "modulate:a", 0.0, 1.0)
	t.tween_callback(l.queue_free)


## Recado curto no alto da tela (no máximo quatro por vez).
func noticia(texto: String, cor: Color) -> void:
	while _noticias.get_child_count() >= 4:
		var velha := _noticias.get_child(0)
		_noticias.remove_child(velha)
		velha.queue_free()
	var l := Estilo.rotulo(15, cor)
	l.text = texto
	_noticias.add_child(l)
	var t := l.create_tween()
	t.tween_interval(3.2)
	t.tween_property(l, "modulate:a", 0.0, 0.6)
	t.tween_callback(l.queue_free)


## Barra grande do chefe, que só aparece perto dele.
func _montar_chefe() -> void:
	_chefe = VBoxContainer.new()
	_chefe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chefe.add_theme_constant_override("separation", 2)
	_ancorar(_chefe, Control.PRESET_CENTER_TOP, Rect2(-220, 58, 440, 40))
	add_child(_chefe)
	_chefe_nome = Estilo.rotulo(17)
	_chefe_nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_chefe.add_child(_chefe_nome)
	_chefe_barra = Estilo.barra(Estilo.VIDA)
	_chefe_barra.custom_minimum_size = Vector2(440, 8)
	_chefe.add_child(_chefe_barra)
	_chefe.hide()


func _atualizar_chefe() -> void:
	var achado: Lobo
	for c: Lobo in get_tree().get_nodes_in_group("chefes"):
		if c._vivo() and c.global_position.distance_to(jogador.global_position) < 30.0:
			achado = c
	_chefe.visible = achado != null and not jogador.em_menu
	if achado:
		_chefe_nome.text = achado._nome_exibido()
		_chefe_barra.max_value = achado.vida_max
		_chefe_barra.value = achado.vida


func mostrar_aviso(texto: String, cor: Color, segundos: float) -> void:
	_aviso.text = texto
	_aviso.modulate = cor
	_tempo_aviso = segundos


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("mapa"):
		_mapa_grande.visible = not _mapa_grande.visible
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_H:
			_ajuda.visible = not _ajuda.visible
		elif event.keycode == KEY_F3:
			_perf.visible = not _perf.visible


func _process(delta: float) -> void:
	var nome: String = "Aventureiro" if jogador.sem_arma else ArmasIniciais.DADOS[jogador.arma][0]
	_txt_classe.text = "Nível %d    ·    %d moedas" % [jogador.nivel, jogador.moedas]
	var dons := ""
	for espaco: String in Dons.ESPACOS:
		var peca: Dictionary = jogador.equipamento.get(espaco, {})
		if not peca.is_empty() and not Dons.da_peca(peca).is_empty():
			dons += "◆ %s%s\n" % [Dons.TODOS[Dons.da_peca(peca)]["nome"], "  (maldito)" if peca.get("amaldicoado", false) else ""]
	if dons != _dons_visto:
		_dons_visto = dons
		_txt_dons.text = dons
	_barra_vida.max_value = jogador.vida_max
	_barra_vida.value = jogador.vida
	_txt_vida.text = "%d / %d" % [ceili(jogador.vida), ceili(jogador.vida_max)]
	_barra_vigor.max_value = jogador.vigor_max
	_barra_vigor.value = jogador.vigor
	_barra_vigor.visible = jogador.vigor < jogador.vigor_max - 0.5      # cheio não precisa aparecer
	_barra_xp.max_value = Jogador.xp_para_subir(jogador.nivel)
	_barra_xp.value = jogador.xp

	_barra_arma.visible = not jogador.sem_arma
	_txt_arma.visible = not jogador.sem_arma
	if not jogador.sem_arma:
		var m: Array = jogador.maestria[jogador.arma]
		_barra_arma.max_value = Jogador.xp_arma_para_subir(m[0])
		_barra_arma.value = m[1]
		_txt_arma.text = "%s · nível %d" % [jogador.nome_da_arma(), m[0]]
	_atualizar_forja()
	_atualizar_chefe()
	_noticias.visible = not jogador.em_menu
	var linhas := PackedStringArray()
	for n in 4:
		var id: String = jogador.pocoes.keys()[n]
		if jogador.pocoes[id] > 0:
			linhas.append("%d  %s  ×%d" % [n + 1, ["Vida", "Fôlego", "Pedra", "Passos"][n], jogador.pocoes[id]])
	if jogador.minerio > 0:
		linhas.append("Minério  %d" % jogador.minerio)
	_bolsa.text = "\n".join(linhas)
	_bolsa.visible = not jogador.em_menu
	_atualizar_missoes()
	_roda.escondida = _mapa_grande.visible

	_barra_carga.visible = jogador.carregando
	_barra_carga.value = jogador.carga
	if jogador.carga >= 1.0:
		_cheio_carga.bg_color = Color(0.3, 1.0, 0.35)
	elif jogador.carga >= Jogador.CARGA_FORCA:
		_cheio_carga.bg_color = Color(1.0, 0.7, 0.2)
	else:
		_cheio_carga.bg_color = Color(0.85, 0.85, 0.85)

	_tempo_aviso -= delta
	_aviso.visible = _tempo_aviso > 0.0
	_ferida.color.a = move_toward(_ferida.color.a, 0.18 if jogador.morto else 0.0, delta)
	var escuro := clampf((jogador._t_caido - 1.5) / 1.3, 0.0, 1.0) if jogador.morto else 0.0
	_fade.color.a = move_toward(_fade.color.a, escuro, delta * (1.0 if jogador.morto else 1.2))
	_escuro.color.a = move_toward(_escuro.color.a, 0.78 if jogador.cego > 0.0 else 0.0, delta * 3.0)

	if _arma_ajuda != jogador.arma + jogador.caminho[jogador.arma] or _tinha_arma == jogador.sem_arma:
		_atualizar_ajuda()
	var habilidade := jogador.combate_arma.ultima_habilidade
	if habilidade >= 0 and arma_exibe_habilidades():
		if _ultima_habilidade != habilidade or _tempo_habilidade <= 0.0:
			_ultima_habilidade = habilidade
			_nome_habilidade.text = jogador.nomes_habilidades()[habilidade]
			_nome_habilidade.modulate = jogador.combate_arma.cor()
			_tempo_habilidade = 1.18
		jogador.combate_arma.ultima_habilidade = -1
	_tempo_habilidade = maxf(0.0, _tempo_habilidade - delta)
	if _tempo_habilidade <= 0.0:
		_ultima_habilidade = -1
	_nome_habilidade.visible = _tempo_habilidade > 0.0 and arma_exibe_habilidades()
	if jogador.nuvem != null:
		_nome_habilidade.text = "Espaço sobe · Shift desce (segura até pousar)"
		_nome_habilidade.modulate = Color("#a4daf5")
		_nome_habilidade.visible = true
	elif is_instance_valid(jogador.mira_sombra):
		_nome_habilidade.text = "Clique pra teleportar · Direito cancela"
		_nome_habilidade.modulate = Color("#ddb4ff")
		_nome_habilidade.visible = true
	if _perf.visible:
		_perf.text = "%d quadros por segundo\n%d desenhos\n%d objetos na tela" % [
			Engine.get_frames_per_second(),
			Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
			Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)]


func _atualizar_missoes() -> void:
	var linhas := PackedStringArray()
	for id: String in Missoes.ativas(jogador).slice(0, 4):
		if Missoes.estado(jogador, id) == "pronta":
			linhas.append("✓ %s: volta pra %s" % [Missoes.TODAS[id]["nome"], Povo.nome_de(Missoes.entrega_em(id))])
		else:
			linhas.append("%s  %s" % [Missoes.TODAS[id]["nome"], Missoes.progresso(jogador, id)])
	_missoes.text = "\n".join(linhas)
	_missoes.visible = not jogador.em_menu and not _mapa_grande.visible


func arma_exibe_habilidades() -> bool:
	return not jogador.sem_arma and not jogador.em_menu and not jogador.arco_classico()


func _atualizar_ajuda() -> void:
	_arma_ajuda = jogador.arma + jogador.caminho[jogador.arma]
	_tinha_arma = not jogador.sem_arma
	_tempo_habilidade = 0.0
	var texto := "WASD · andar      Ctrl · correr      Espaço · pular\nC · agachar      Alt · esquiva      G · montar\nM · mapa      Tab · personagem      H · fechar"
	if not jogador.sem_arma:
		var nomes := jogador.nomes_habilidades()
		texto += "\n\nQ · %s\nE · %s\nF · %s\nR · %s\nShift · %s" % [nomes[0], nomes[1], nomes[2], nomes[3], nomes[4]]
		match jogador.arma:
			"arco": texto += "\nBotão direito · " + ("zoom" if jogador.caminho["arco"] == "besteiro" else "mirar")
			"espada", "adaga": texto += "\nBotão direito · fixar o alvo"
	_texto_ajuda.text = texto


func _montar_mira() -> void:
	var mira := Mira.new()
	mira.jogador = jogador
	mira.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ancorar(mira, Control.PRESET_CENTER, Rect2(-130, -130, 260, 260))
	add_child(mira)

	_barra_carga = ProgressBar.new()
	_barra_carga.show_percentage = false
	_barra_carga.max_value = 1.0
	_barra_carga.step = 0.001
	_barra_carga.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fundo := StyleBoxFlat.new()
	fundo.bg_color = Color(0, 0, 0, 0.55)
	_cheio_carga = StyleBoxFlat.new()
	_barra_carga.add_theme_stylebox_override("background", fundo)
	_barra_carga.add_theme_stylebox_override("fill", _cheio_carga)
	_ancorar(_barra_carga, Control.PRESET_CENTER, Rect2(-50, 112, 100, 9))
	add_child(_barra_carga)
	for marca in [0.5, 0.75]:
		var traco := ColorRect.new()
		traco.color = Color(0, 0, 0, 0.8)
		traco.mouse_filter = Control.MOUSE_FILTER_IGNORE
		traco.position = Vector2(100.0 * marca, 0)
		traco.size = Vector2(2, 9)
		_barra_carga.add_child(traco)



func _montar_habilidades() -> void:
	var roda := Roda.new()
	_roda = roda
	roda.jogador = jogador
	roda.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ancorar(roda, Control.PRESET_CENTER_BOTTOM, Rect2(-146, -80, 292, 68))
	add_child(roda)


## Prende o controle num canto/centro com uma posição e tamanho.
func _ancorar(no: Control, preset: Control.LayoutPreset, r: Rect2) -> void:
	no.set_anchors_preset(preset)
	no.offset_left = r.position.x
	no.offset_top = r.position.y
	no.offset_right = r.position.x + r.size.x
	no.offset_bottom = r.position.y + r.size.y


func _rotulo(tamanho: int, tinta := Estilo.TEXTO) -> Label:
	var l := Estilo.rotulo(tamanho, tinta)
	add_child(l)
	return l


func _atualizar_forja() -> void:
	var linhas := PackedStringArray()
	var poderes := jogador.poderes_da_forja
	for espaco in PODERES_EQUIPADOS:
		var entrada: Array = PODERES_EQUIPADOS[espaco]
		var id: String = entrada[0]
		if jogador.equipamento.get(espaco, {}).get("id") != id:
			continue
		var espera: float = poderes.recargas.get(id, 0.0)
		var estado := "%d s" % ceili(espera) if espera > 0.0 else "pronto"
		if id == Forja.ESCUDO and poderes.carga_dos_touros > 0.0:
			estado = "ataque básico · %d s" % ceili(poderes.carga_dos_touros)
		linhas.append("%s · %s" % [entrada[1], estado])
	var texto := "\n".join(linhas)
	if _forja.text != texto:
		_forja.text = texto
	_forja.visible = not linhas.is_empty() and not jogador.em_menu
