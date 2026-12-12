class_name ArenaDev
extends Node3D
## Arena de desenvolvimento (docs/v2/producao/10_Arena_DEV__ESPECIFICACAO.md): uma cena isolada pra testar arma,
## habilidade e inimigo sem passar pelo mundo nem mexer no save. Só abre com `--arena` (ARENA.bat) e só em
## build de desenvolvimento: no jogo exportado de verdade ela não existe.
##   F2 abre e fecha o painel (o mouse solta). Dá pra invocar qualquer inimigo (nível 1 a 150), trocar de arma,
##   vida infinita, cooldown zero, congelar a IA, velocidade do jogo, hora do dia, e ver FPS, dano e DPS.
## Nada daqui grava no save (Progresso.ativo = false).

const TAMANHO := 90.0
const ANEIS := [5.0, 10.0, 20.0, 30.0, 40.0]
const MAXIMO_INIMIGOS := 8              # teste pesado pede confirmação (aqui: simplesmente tem teto)

var jogador: Jogador
var painel: PanelContainer
var vida_infinita := false
var alvos_imortais := false
var cooldown_zero := false
var congelar_ia := false
var dano_total := 0.0
var inimigos: Array[Node3D] = []
## O ponto do mundo onde a arena fica (longe do mapa: no centro é a zona segura da vila e ninguém ataca).
## O nó em si fica na origem, porque os monstros supõem que posição local = posição do mundo.
var centro := Vector3(9000, 0, 0)

var _fixos: Array[Node] = []
var _vida_vista := {}
var _janela: Array = []                 # [tempo, dano] dos últimos segundos
var _estatistica: Label
var _escolha_arma: OptionButton
var _escolha_inimigo: OptionButton
var _nivel: SpinBox
var _quantidade: SpinBox
var _ids_de_inimigo: Array[String] = []
var _relogio := 0.0


static func disponivel() -> bool:
	return OS.is_debug_build()


## F12 liga e desliga a arena de dentro do jogo: guarda o progresso, marca o pedido e recarrega a cena.
## Quem recarrega é o main.gd, que lê "pedida" na hora de montar.
static var pedida := false
static var ativa := false


static func alternar(j: Jogador) -> void:
	if ativa:
		pedida = false
		ativa = false
		Ciclo.parado = false
		Engine.time_scale = 1.0
	else:
		if Progresso.ativo and is_instance_valid(j):
			Progresso.salvar(j)                         # o que tu fez no jogo fica guardado antes de ir pra arena
		pedida = true


## Monta a arena dentro de "pai" e devolve ela.
static func montar(pai: Node, classe: ClassData, onde := Vector3(9000, 0, 0)) -> ArenaDev:
	var a := ArenaDev.new()
	a.centro = onde
	pai.add_child(a)
	a._construir(classe)
	return a


func _construir(classe: ClassData) -> void:
	Progresso.ativo = false                           # nada da arena vai pro save
	ativa = true
	Ciclo.parado = true
	Ciclo.hora = 12.0
	_montar_ambiente()
	_montar_chao()
	jogador = Jogador.new()
	jogador.classe = classe
	jogador.tudo_liberado = true                      # todas as habilidades, sem gastar pontos
	jogador.position = centro + Vector3(0, 0.1, 6)
	jogador.ponto_inicial = jogador.position
	add_child(jogador)
	_fixos.append(jogador)
	var hud := Hud.new()                               # vida, vigor e as habilidades, como no jogo
	hud.jogador = jogador
	add_child(hud)
	_fixos.append(hud)
	_montar_painel()
	jogador.equipar("espada")
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


# ---------------------------------------------------------------- cenário

func _montar_ambiente() -> void:
	var ceu := ProceduralSkyMaterial.new()
	ceu.sky_top_color = Color(0.16, 0.3, 0.5)
	ceu.sky_horizon_color = Color(0.62, 0.68, 0.72)
	ceu.ground_horizon_color = Color(0.4, 0.42, 0.44)
	ceu.ground_bottom_color = Color(0.2, 0.2, 0.22)
	var c := Sky.new()
	c.sky_material = ceu
	var amb := Environment.new()
	amb.background_mode = Environment.BG_SKY
	amb.sky = c
	amb.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	amb.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	amb.glow_enabled = true
	var mundo := WorldEnvironment.new()
	mundo.environment = amb
	add_child(mundo)
	_fixos.append(mundo)
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-52, -38, 0)
	sol.shadow_enabled = true
	sol.light_energy = 1.2
	add_child(sol)
	_fixos.append(sol)


func _montar_chao() -> void:
	var corpo := StaticBody3D.new()
	corpo.collision_layer = Jogador.CAMADA_MUNDO
	var forma := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = Vector3(TAMANHO * 2.0, 2.0, TAMANHO * 2.0)
	forma.shape = caixa
	corpo.add_child(forma)
	corpo.position = centro + Vector3(0, -1.0, 0)
	var malha := MeshInstance3D.new()
	var plano := BoxMesh.new()
	plano.size = caixa.size
	malha.mesh = plano
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.3, 0.31, 0.33)
	mat.roughness = 1.0
	malha.material_override = mat
	corpo.add_child(malha)
	add_child(corpo)
	_fixos.append(corpo)
	# marcas de distância: anéis a 5, 10, 20, 30 e 40 m do centro e os dois eixos
	var linha := StandardMaterial3D.new()
	linha.albedo_color = Color(0.75, 0.78, 0.85)
	linha.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for r: float in ANEIS:
		var anel := MeshInstance3D.new()
		var toro := TorusMesh.new()
		toro.inner_radius = r - 0.04
		toro.outer_radius = r + 0.04
		toro.rings = 48
		toro.ring_segments = 4
		anel.mesh = toro
		anel.scale = Vector3(1, 0.02, 1)
		anel.position = centro + Vector3(0, 0.02, 0)
		anel.material_override = linha
		add_child(anel)
		_fixos.append(anel)
		var texto := Label3D.new()
		texto.text = "%d m" % int(r)
		texto.font_size = 72
		texto.pixel_size = 0.01
		texto.rotation_degrees = Vector3(-90, 0, 0)
		texto.position = centro + Vector3(0, 0.05, -r)
		add_child(texto)
		_fixos.append(texto)
	for rot in [0.0, 90.0]:
		var eixo := MeshInstance3D.new()
		var tira := BoxMesh.new()
		tira.size = Vector3(0.05, 0.02, TAMANHO * 1.6)
		eixo.mesh = tira
		eixo.rotation_degrees.y = rot
		eixo.position = centro + Vector3(0, 0.02, 0)
		eixo.material_override = linha
		add_child(eixo)
		_fixos.append(eixo)


# ---------------------------------------------------------------- painel

func _montar_painel() -> void:
	var camada := CanvasLayer.new()
	camada.layer = 90
	add_child(camada)
	_fixos.append(camada)
	painel = PanelContainer.new()
	painel.position = Vector2(12, 64)
	painel.visible = false
	camada.add_child(painel)
	var caixa := VBoxContainer.new()
	caixa.custom_minimum_size = Vector2(330, 0)
	painel.add_child(caixa)
	var titulo := Label.new()
	titulo.text = "ARENA DEV · F2 esconde o painel · F12 volta pro jogo · nada aqui vai pro save"
	caixa.add_child(titulo)
	_escolha_arma = OptionButton.new()
	for id: String in ArmasIniciais.IDS:
		_escolha_arma.add_item("Arma: " + id)
	_escolha_arma.item_selected.connect(func(i: int) -> void:
		jogador.sem_arma = false
		jogador.equipar(ArmasIniciais.IDS[i]))
	caixa.add_child(_escolha_arma)
	_escolha_inimigo = OptionButton.new()
	_ids_de_inimigo = ["lobo", "lobisomem"]
	_escolha_inimigo.add_item("Lobo")
	_escolha_inimigo.add_item("Lobisomem da Toca (nv 25)")
	for id: String in Especies.todas():
		_ids_de_inimigo.append(id)
		_escolha_inimigo.add_item(String(Especies.achar(id)["nome"]))
	caixa.add_child(_escolha_inimigo)
	_nivel = _rotulado(caixa, "Nível", 1, 150, 10)
	_quantidade = _rotulado(caixa, "Quantidade (até %d)" % MAXIMO_INIMIGOS, 1, MAXIMO_INIMIGOS, 1)
	_botao(caixa, "Invocar na frente (8 m)", invocar_da_escolha)
	_botao(caixa, "Limpar inimigos", limpar_inimigos)
	_botao(caixa, "Limpar efeitos soltos", limpar_efeitos)
	_botao(caixa, "Reset (vida, posição, inimigos, efeitos)", reiniciar)
	_marca(caixa, "Vida infinita (eu)", func(v: bool) -> void: vida_infinita = v)
	_marca(caixa, "Inimigos imortais (boneco de treino)", func(v: bool) -> void: alvos_imortais = v)
	_marca(caixa, "Cooldown zero", func(v: bool) -> void: cooldown_zero = v)
	_marca(caixa, "Congelar IA dos inimigos", func(v: bool) -> void:
		congelar_ia = v
		for e in inimigos:
			if is_instance_valid(e):
				e.process_mode = Node.PROCESS_MODE_DISABLED if v else Node.PROCESS_MODE_INHERIT)
	var vel := HSlider.new()
	vel.min_value = 0.25
	vel.max_value = 2.0
	vel.step = 0.05
	vel.value = 1.0
	vel.value_changed.connect(func(v: float) -> void: Engine.time_scale = v)
	var rot_vel := Label.new()
	rot_vel.text = "Velocidade do jogo (0,25x a 2x)"
	caixa.add_child(rot_vel)
	caixa.add_child(vel)
	var hora := HSlider.new()
	hora.min_value = 0.0
	hora.max_value = 23.9
	hora.step = 0.1
	hora.value = 12.0
	hora.value_changed.connect(func(v: float) -> void: Ciclo.hora = v)
	var rot_hora := Label.new()
	rot_hora.text = "Hora do dia"
	caixa.add_child(rot_hora)
	caixa.add_child(hora)
	_estatistica = Label.new()
	caixa.add_child(_estatistica)


func _rotulado(pai: Node, texto: String, minimo: int, maximo: int, padrao: int) -> SpinBox:
	var linha := HBoxContainer.new()
	var r := Label.new()
	r.text = texto
	r.custom_minimum_size = Vector2(150, 0)
	linha.add_child(r)
	var s := SpinBox.new()
	s.min_value = minimo
	s.max_value = maximo
	s.value = padrao
	linha.add_child(s)
	pai.add_child(linha)
	return s


func _botao(pai: Node, texto: String, ao_clicar: Callable) -> void:
	var b := Button.new()
	b.text = texto
	b.pressed.connect(ao_clicar)
	pai.add_child(b)


func _marca(pai: Node, texto: String, ao_mudar: Callable) -> void:
	var c := CheckBox.new()
	c.text = texto
	c.toggled.connect(ao_mudar)
	pai.add_child(c)


func alternar_painel() -> void:
	painel.visible = not painel.visible
	jogador.em_menu = painel.visible
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if painel.visible else Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_F2:
		alternar_painel()


# ---------------------------------------------------------------- inimigos

func invocar_da_escolha() -> void:
	invocar(_ids_de_inimigo[_escolha_inimigo.selected], int(_nivel.value), int(_quantidade.value))


## Põe "quantos" inimigos a 8 m na frente do jogador (leque). Devolve os que nasceram.
func invocar(id: String, nivel: int, quantos := 1) -> Array[Node3D]:
	var nasceram: Array[Node3D] = []
	quantos = mini(quantos, MAXIMO_INIMIGOS - inimigos.filter(func(e): return is_instance_valid(e)).size())
	var frente := Vector3.FORWARD.rotated(Vector3.UP, jogador._yaw)
	var lado := frente.cross(Vector3.UP)
	for i in maxi(quantos, 0):
		var onde := jogador.global_position + frente * 8.0 + lado * (i - (quantos - 1) / 2.0) * 3.2
		onde.y = 0.1
		var no: Node3D
		match id:
			"lobo":
				var l := Lobo.new()
				l.jogador = jogador
				l.nivel = nivel
				l.position = onde
				l.percepcao = 30.0
				add_child(l)
				no = l
			"lobisomem":
				var b := Lobisomem.new()
				b.jogador = jogador
				b.position = onde
				b.percepcao = 30.0
				b.renasce_em = 1.0e9
				add_child(b)
				no = b
			_:
				var m := Povoador.criar(self, jogador, id, nivel, onde, false)
				m.percepcao = 30.0
				m.renasce_em = 1.0e9
				no = m
		if congelar_ia:
			no.process_mode = Node.PROCESS_MODE_DISABLED
		if no.get("vida") != null:
			_vida_vista[no.get_instance_id()] = no.vida      # a vida de partida, pra medir o dano desde o primeiro golpe
		inimigos.append(no)
		nasceram.append(no)
	return nasceram


func limpar_inimigos() -> void:
	for e in inimigos:
		if is_instance_valid(e):
			e.queue_free()
	inimigos.clear()
	_vida_vista.clear()


func limpar_efeitos() -> void:
	for filho in get_children():
		if filho in _fixos or filho in inimigos:
			continue
		filho.queue_free()


func reiniciar() -> void:
	limpar_inimigos()
	limpar_efeitos()
	jogador.global_position = centro + Vector3(0, 0.1, 6)
	jogador.velocity = Vector3.ZERO
	jogador.vida = jogador.vida_max
	jogador.vigor = jogador.vigor_max
	dano_total = 0.0
	_janela.clear()
	Engine.time_scale = 1.0


# ---------------------------------------------------------------- por quadro

func _process(delta: float) -> void:
	if not is_instance_valid(jogador):
		return
	if vida_infinita:
		jogador.vida = jogador.vida_max
		jogador.vigor = jogador.vigor_max
	if cooldown_zero:
		_zerar_recargas(jogador)
	var agora := Time.get_ticks_msec() / 1000.0
	for e in inimigos:
		if not is_instance_valid(e):
			continue
		var vida = e.get("vida")
		if vida == null:
			continue
		var antes: float = _vida_vista.get(e.get_instance_id(), vida)
		if vida < antes:                                   # primeiro mede o dano...
			dano_total += antes - vida
			_janela.append([agora, antes - vida])
		if alvos_imortais and e.get("vida_max") != null:   # ...depois devolve a vida (boneco de treino)
			e.vida = e.vida_max
			vida = e.vida
		_vida_vista[e.get_instance_id()] = vida
	_janela = _janela.filter(func(p): return agora - p[0] <= 3.0)
	_relogio += delta
	if _relogio >= 0.25 and _estatistica != null:
		_relogio = 0.0
		_estatistica.text = _texto_de_estatistica()


func dps() -> float:
	var soma := 0.0
	for p: Array in _janela:
		soma += p[1]
	return soma / 3.0


func _texto_de_estatistica() -> String:
	var vivos := inimigos.filter(func(e): return is_instance_valid(e)).size()
	return "FPS %d · quadro %.1f ms\nInimigos %d · corpos físicos %d\nDano total %.0f · DPS (3 s) %.0f" % [
		Engine.get_frames_per_second(), Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, vivos,
		int(Performance.get_monitor(Performance.PHYSICS_3D_ACTIVE_OBJECTS)), dano_total, dps()]


## Zera tudo que se chama recarga* no jogador e nos nós dele (as armas guardam as próprias recargas).
static func _zerar_recargas(no: Node) -> void:
	for p: Dictionary in no.get_property_list():
		var nome: String = p["name"]
		if (nome.begins_with("recarga") or nome.begins_with("_recarga")) and p["type"] == TYPE_FLOAT:
			no.set(nome, 0.0)
	for filho in no.get_children():
		if filho is Node and filho.get_script() != null:
			_zerar_recargas(filho)
