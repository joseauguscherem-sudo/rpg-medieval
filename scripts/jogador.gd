class_name Jogador
extends CharacterBody3D
## O personagem controlado pelo jogador. Os números vêm da ClassData.
## O que o jogador quer fazer (_ler_intencao) fica separado do que acontece (_aplicar):
## é isso que deixa ligar o multiplayer depois sem reescrever.
## O visual é um desenho 2D em 8 direções dentro do mundo 3D; na mira, as mãos em 3D.

signal levou_dano(quanto: float)
signal morreu
signal renasceu
signal subiu_de_nivel(nivel: int)

# --- movimento ---
const GRAVIDADE := 24.0
const VEL_PULO := 7.6
const FATOR_ANDAR := 0.55        # andar = 55% da corrida
const ACELERACAO := 45.0
const SENSIBILIDADE := 0.0023
const CUSTO_CORRIDA_POR_SEG := 10.0   # só gasta em combate
const REGEN_VIGOR_POR_SEG := 15.0
const ATRASO_REGEN := 0.8
const TEMPO_DE_COMBATE := 5.0
const FOLEGO_PRA_CORRER := 0.3        # depois de cansar, precisa recuperar 30%
# --- câmera ---
const FOV_NORMAL := 70.0
const ALTURA_OMBRO := 1.55
const ALTURA_CABECA := 1.64
const DIST_CAMERA_NORMAL := 4.2
const OMBRO_NORMAL := 0.75
const SUAVIDADE_CAMERA := 14.0
const ZOOM_MIRA_PADRAO := 1.5
const ZOOM_MIRA_MINIMO := 1.2
# --- arco ---
const TIRO_PUXAR := 0.4          # do clique até a flecha sair
const TIRO_TOTAL := 0.85         # tempo até poder atirar de novo
const TIRO_TENSAO := 0.1         # segura a corda toda um instante antes de soltar
const TIRO_RECUO := 0.18         # o arco "dá o coice" depois de soltar
const DANO_FLECHA := 12.0
const VEL_FLECHA := 45.0
# --- flecha carregada (E) ---
const CARGA_TEMPO := 1.2
const CARGA_MINIMA := 0.15
const CARGA_RECARGA := 4.5
const CARGA_FORCA := 0.5
const CARGA_FORTE := 0.75
# --- disparo múltiplo (Q) ---
const MULTI_RECARGA := 7.0
const MULTI_ABERTURA := 7.0      # graus entre uma flecha e outra
const MULTI_DANO := 0.8          # cada flecha dá 80% de uma comum
# --- vida ---
const SEM_DANO_PRA_CURAR := 6.0
const CURA_POR_SEG := 3.0
const TEMPO_CAIDO := 3.0
# --- desenho ---
## Um por direção, na ordem em que se gira para a direita. "north" = de costas.
const DIRECOES := ["north", "north-east", "east", "south-east", "south", "south-west", "west", "north-west"]
const PASTA_SPRITES := "res://assets/2d/arqueiro/"
const METROS_POR_PIXEL := 0.0161
## Quanto a câmera pode olhar pra baixo e pra cima (o desenho foi feito visto quase de frente).
const PITCH_BAIXO := -0.6
const PITCH_CIMA := 0.65
## Distância (em pixels) do centro do desenho até os pés no desenho parado.
const PE_ABAIXO_DO_CENTRO := 56.0
## Animações em assets/2d/arqueiro/<nome>/<direção>/frame_000.png
const ANIMACOES := ["atirar", "andar", "correr", "pular", "parado"]
const ESPELHOS := {
	"west": "east", "east": "west",
	"north-west": "north-east", "north-east": "north-west",
	"south-west": "south-east", "south-east": "south-west",
}
## Sem animação numa direção, usa a de um lado próximo (melhor que deslizar parado).
const VIZINHAS := {
	"north-east": ["north", "east"], "north-west": ["north", "west"],
	"south-east": ["east", "south"], "south-west": ["west", "south"],
	"north": ["north-east", "north-west"], "south": ["south-east", "south-west"],
	"east": ["north-east", "south-east"], "west": ["north-west", "south-west"],
}
# --- camadas de colisão ---
const CAMADA_MUNDO := 1
const CAMADA_VEGETACAO := 2
const CAMADA_INIMIGOS := 4
const CAMADA_JOGADOR := 8

@export var classe: ClassData

## Só para testes e capturas.
var forcar_mirar := false
var forcar_atirar := false
var forcar_carregar := false
var forcar_multi := false

var recarga_multi := 0.0
var _multi := false
var _sangue_resta := 0.0
var _sangue_por_seg := 0.0
var _sangue_t := 0.0

var nivel: int = 1
var xp: int = 0
var vida_max := 1.0
var vida := 1.0
var vigor_max := 1.0
var vigor := 1.0
var vel_corrida := 5.0
## Maior zoom da mira (depende da visão). A rodinha do mouse ajusta.
var zoom_max := 1.0
var zoom_mira := ZOOM_MIRA_PADRAO
var zoom_atual := 1.0
var mirando := false
var correndo := false
var exausto := false
var invulneravel := false
var morto := false

var atirando := false
var carregando := false
var carga := 0.0
var recarga_carregada := 0.0
var flechas_disparadas := 0
var dando_dash := false
var recarga_dash := 0.0
var ponto_inicial := Vector3.ZERO

var pivo: Node3D
var braco: SpringArm3D
var camera: Camera3D
var maos: ArcoNaMao
## Só guarda pra onde o boneco está virado (o desenho 2D sempre encara a câmera).
var visual: Node3D
var sprite: Sprite3D
var sombra: MeshInstance3D
var direcao_sprite := "north"
var animacao_atual := ""

var _texturas := {}
var _animacoes := {}
var _pes := {}                 # ajuste de altura por animação/direção (em pixels)
var _setor := 0
var _t_tiro := -1.0
var _soltou := false
var _tiro_pedido := false
var _soltando := 0.0
var _t_dash := 0.0
var _dir_dash := Vector3.ZERO
var _distancia := 0.0
var _tempo_parado := 0.0
var _sem_dano := 100.0
var _combate := 0.0
var _t_caido := 0.0
var _tempo_sem_gastar := 0.0
var _no_ar := false
var _pouso := 0.0
var _corpo_escondido := false
var _yaw := 0.0
var _pitch := -0.2
var _tremor := 0.0
var _soco := 0.0
var _carga_antes := 0.0
var _som_carga: AudioStreamPlayer
var _folhas_arco: OrbitaFolhas
var _sugando: CPUParticles3D
var _nucleo: MeshInstance3D
var _luz_energia: OmniLight3D
var _circulo: Node3D
var _circulo_material: StandardMaterial3D
var _folhas_dash: CPUParticles3D


func _ready() -> void:
	collision_layer = CAMADA_JOGADOR
	collision_mask = CAMADA_MUNDO | CAMADA_VEGETACAO | CAMADA_INIMIGOS
	ponto_inicial = position
	_aplicar_nivel()
	vigor_max = classe.vigor * 10.0
	vigor = vigor_max
	vel_corrida = 1.9 + 0.6 * classe.velocidade
	zoom_max = 1.0 + 0.18 * (classe.visao - 1)
	_montar_corpo()
	_montar_camera()
	_montar_efeitos()


func definir_angulo(yaw_graus: float, pitch_rad: float) -> void:
	_yaw = deg_to_rad(yaw_graus)
	_pitch = pitch_rad


## Direção da câmera em graus: 0 = norte, 90 = leste.
func rumo() -> float:
	return fposmod(-rad_to_deg(_yaw), 360.0)


## Um inimigo está atrás de você (correr passa a gastar vigor).
func marcar_combate() -> void:
	_combate = TEMPO_DE_COMBATE


func tremer(forca: float) -> void:
	_tremor = maxf(_tremor, forca)


# ---------------------------------------------------------------- montagem

func _montar_corpo() -> void:
	var col := CollisionShape3D.new()
	var forma := CapsuleShape3D.new()
	forma.radius = 0.45
	forma.height = 1.8
	col.shape = forma
	col.position = Vector3(0, 0.9, 0)
	add_child(col)

	visual = Node3D.new()
	add_child(visual)

	for d in DIRECOES:
		_texturas[d] = load(PASTA_SPRITES + d + ".png")
	_carregar_animacoes()
	# o desenho fica preso pelos pés e encara a câmera de qualquer ângulo
	sprite = Sprite3D.new()
	sprite.texture = _texturas[direcao_sprite]
	sprite.pixel_size = METROS_POR_PIXEL
	sprite.offset = Vector2(0, PE_ABAIXO_DO_CENTRO)
	sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sprite)
	sombra = Sombra.nova(0.62)
	sombra.top_level = true
	add_child(sombra)


## Carrega o que já existir de animação e mede onde ficam os pés em cada uma,
## pra o boneco não "pular" na tela ao trocar de animação.
func _carregar_animacoes() -> void:
	for nome in ANIMACOES:
		_animacoes[nome] = {}
		_pes[nome] = {}
		for d in DIRECOES:
			var quadros: Array[Texture2D] = []
			while ResourceLoader.exists("%s%s/%s/frame_%03d.png" % [PASTA_SPRITES, nome, d, quadros.size()]):
				quadros.append(load("%s%s/%s/frame_%03d.png" % [PASTA_SPRITES, nome, d, quadros.size()]))
			if quadros.is_empty():
				continue
			_animacoes[nome][d] = quadros
			var ajustes := PackedFloat32Array()
			var mais_baixo := -1000.0
			for q in quadros:
				var usado := q.get_image().get_used_rect()
				var pe := usado.end.y - q.get_height() / 2.0 - PE_ABAIXO_DO_CENTRO
				ajustes.append(pe)
				mais_baixo = maxf(mais_baixo, pe)
			# no pulo quem sobe é a física: cada quadro encosta o pé no chão
			if nome != "pular":
				ajustes.fill(mais_baixo)
			_pes[nome][d] = ajustes


func _montar_camera() -> void:
	pivo = Node3D.new()
	pivo.position = Vector3(0, ALTURA_OMBRO, 0)
	add_child(pivo)

	braco = SpringArm3D.new()
	braco.spring_length = DIST_CAMERA_NORMAL
	braco.margin = 0.2
	braco.collision_mask = CAMADA_MUNDO        # folhagem não empurra a câmera
	braco.add_excluded_object(get_rid())
	pivo.add_child(braco)

	camera = Camera3D.new()
	camera.fov = FOV_NORMAL
	camera.near = 0.04
	camera.far = 260.0
	camera.h_offset = OMBRO_NORMAL
	braco.add_child(camera)
	camera.current = true

	maos = ArcoNaMao.new()
	maos.visible = false
	camera.add_child(maos)


func _montar_efeitos() -> void:
	_folhas_arco = OrbitaFolhas.new()
	_folhas_arco.montar(16, Efeitos.DOURADO)
	_folhas_arco.visible = false
	add_child(_folhas_arco)

	_sugando = Efeitos.particulas(Efeitos.VERDE, 40, 1.3, 0.05, 0.05)
	_sugando.gravity = Vector3.ZERO
	_sugando.radial_accel_min = -6.0
	_sugando.radial_accel_max = -4.0
	_sugando.local_coords = true
	_sugando.emitting = false
	add_child(_sugando)

	_nucleo = MeshInstance3D.new()
	var bola := SphereMesh.new()
	bola.radius = 0.11
	bola.height = 0.22
	_nucleo.mesh = bola
	_nucleo.material_override = Efeitos.material_luz(Color(0.35, 1.0, 0.4), 0.8)
	_nucleo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_nucleo.visible = false
	add_child(_nucleo)

	_luz_energia = OmniLight3D.new()
	_luz_energia.omni_range = 4.5
	_luz_energia.visible = false
	add_child(_luz_energia)

	# círculo de raízes no chão: dois anéis e folhas apontando pro centro
	_circulo = Node3D.new()
	_circulo.position = Vector3(0, 0.07, 0)
	_circulo.visible = false
	add_child(_circulo)
	_circulo_material = Efeitos.material_luz(Efeitos.VERDE, 0.7)     # sem somar luz: fica verde
	for raio in [0.95, 1.4]:
		var anel := MeshInstance3D.new()
		var torus := TorusMesh.new()
		torus.inner_radius = raio - 0.04
		torus.outer_radius = raio
		torus.rings = 40
		torus.ring_segments = 3
		anel.mesh = torus
		anel.material_override = _circulo_material
		anel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_circulo.add_child(anel)
	for i in 8:
		var a := TAU * i / 8.0
		var folha := MeshInstance3D.new()
		folha.mesh = Efeitos.folha_mesh()
		folha.material_override = _circulo_material
		folha.position = Vector3(cos(a), 0, sin(a)) * 1.18
		folha.basis = Basis(Vector3.UP, -a + PI / 2.0) * Basis(Vector3.RIGHT, PI / 2.0)
		folha.scale = Vector3.ONE * 0.36
		folha.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_circulo.add_child(folha)

	_folhas_dash = Efeitos.particulas(classe.dash_cor, 28, 0.45, 1.2, 0.07, true)
	_folhas_dash.emitting = false
	_folhas_dash.position = Vector3(0, 0.9, 0)
	add_child(_folhas_dash)


# ---------------------------------------------------------------- vida e XP

## XP pra passar do nível "l" ao próximo. Começa curtinho e cresce devagar.
static func xp_para_subir(l: int) -> int:
	return 40 + 35 * (l - 1) + 5 * (l - 1) * (l - 1)


func _aplicar_nivel() -> void:
	vida_max = classe.vida * 10.0 * (1.0 + 0.15 * (nivel - 1))
	vida = vida_max


func ganhar_xp(base: int, nivel_monstro: int) -> int:
	# monstro mais forte que você vale mais; mais fraco vale menos (nunca zero)
	var fator := clampf(1.0 + 0.1 * (nivel_monstro - nivel), 0.25, 1.5)
	var ganho := maxi(1, roundi(base * fator))
	xp += ganho
	var subiu := false
	while nivel < 20 and xp >= xp_para_subir(nivel):
		xp -= xp_para_subir(nivel)
		nivel += 1
		_aplicar_nivel()
		subiu = true
		subiu_de_nivel.emit(nivel)
	if subiu:
		Som.tocar(self, "nivel", -2.0, 0.0)
		Efeitos.onda(get_parent(), global_position + Vector3(0, 0.1, 0), Vector3.UP, Efeitos.DOURADO, 3.5, 0.8)
		Efeitos.explosao(get_parent(), global_position + Vector3(0, 1.2, 0), Efeitos.DOURADO, 40, 4.0)
	return ganho


func multiplicador_dano() -> float:
	return 1.0 + 0.10 * (nivel - 1)


func receber_dano(quanto: float) -> void:
	if morto or invulneravel:
		return
	vida = maxf(0.0, vida - quanto)
	_sem_dano = 0.0
	marcar_combate()
	tremer(0.06)
	Som.tocar(self, "dano", -3.0)
	Efeitos.numero(get_parent(), global_position + Vector3(0, 2.0, 0), "-%d" % roundi(quanto), Color(1.0, 0.35, 0.3))
	levou_dano.emit(quanto)
	if vida <= 0.0:
		_cair()


## Sangramento: perde "total" de vida aos poucos, por "segundos".
func sangrar(total: float, segundos: float) -> void:
	if morto:
		return
	_sangue_resta = segundos
	_sangue_por_seg = total / segundos


func _processar_sangue(delta: float) -> void:
	if _sangue_resta <= 0.0:
		return
	_sangue_resta -= delta
	_sangue_t += delta
	if _sangue_t < 0.5:
		return
	_sangue_t = 0.0
	var perde := _sangue_por_seg * 0.5
	vida = maxf(0.0, vida - perde)
	_sem_dano = 0.0
	Efeitos.numero(get_parent(), global_position + Vector3(randf_range(-0.4, 0.4), 1.7, 0), "-%d" % maxi(1, roundi(perde)), Color(0.85, 0.1, 0.15))
	Efeitos.explosao(get_parent(), global_position + Vector3(0, 1.0, 0), Color(0.7, 0.05, 0.08), 8, 1.8, false)
	if vida <= 0.0:
		_cair()


func _cair() -> void:
	morto = true
	_sangue_resta = 0.0
	_multi = false
	_t_caido = 0.0
	atirando = false
	carregando = false
	carga = 0.0
	_t_tiro = -1.0
	dando_dash = false
	velocity = Vector3.ZERO
	morreu.emit()


func _renascer() -> void:
	morto = false
	global_position = ponto_inicial
	velocity = Vector3.ZERO
	vida = vida_max
	vigor = vigor_max
	exausto = false
	_sem_dano = 100.0
	_combate = 0.0
	renasceu.emit()


# ---------------------------------------------------------------- entrada

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		# com zoom a mira fica mais lenta, pra dar pra acertar de longe
		var fator := 1.0 / maxf(1.0, zoom_atual)
		_yaw -= event.relative.x * SENSIBILIDADE * fator
		# na mira dá pra olhar mais pra baixo (o corpo nem aparece)
		var baixo := -1.1 if mirando else PITCH_BAIXO
		_pitch = clampf(_pitch - event.relative.y * SENSIBILIDADE * fator, baixo, PITCH_CIMA)
	elif event is InputEventMouseButton and event.pressed and mirando:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom_mira = minf(zoom_max, zoom_mira + 0.2)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom_mira = maxf(ZOOM_MIRA_MINIMO, zoom_mira - 0.2)


func _ler_intencao() -> Dictionary:
	return {
		"mov": Input.get_vector("esquerda", "direita", "frente", "tras"),
		"pular": Input.is_action_just_pressed("pular"),
		"dash": Input.is_action_just_pressed("dash"),
		"segurar_dash": Input.is_action_pressed("dash"),
		"mirar": Input.is_action_pressed("mirar") or forcar_mirar,
		"atirar": Input.is_action_pressed("atacar") or forcar_atirar,
		"clique": Input.is_action_just_pressed("atacar"),
		"carregar": Input.is_action_pressed("hab_e") or forcar_carregar,
		"multi": Input.is_action_just_pressed("hab_q") or forcar_multi,
	}


# ---------------------------------------------------------------- simulação

func _physics_process(delta: float) -> void:
	if morto:
		_t_caido += delta
		velocity = Vector3(0, velocity.y - GRAVIDADE * delta, 0)
		move_and_slide()
		if _t_caido >= TEMPO_CAIDO:
			_renascer()
		return
	_aplicar(_ler_intencao(), delta)
	move_and_slide()


func _aplicar(i: Dictionary, delta: float) -> void:
	mirando = i["mirar"]
	var mov: Vector2 = i["mov"]
	var dir := Basis(Vector3.UP, _yaw) * Vector3(mov.x, 0.0, mov.y)
	if dir.length() > 1.0:
		dir = dir.normalized()

	recarga_dash = maxf(0.0, recarga_dash - delta)
	recarga_carregada = maxf(0.0, recarga_carregada - delta)
	recarga_multi = maxf(0.0, recarga_multi - delta)
	_processar_sangue(delta)
	if morto:
		return
	_combate = maxf(0.0, _combate - delta)
	_sem_dano += delta
	if _sem_dano > SEM_DANO_PRA_CURAR:
		vida = minf(vida_max, vida + CURA_POR_SEG * delta)

	if i["dash"] and not dando_dash and recarga_dash <= 0.0 and vigor >= classe.dash_custo:
		_iniciar_dash(dir)

	if dando_dash:
		_t_dash += delta
		velocity = Vector3(_dir_dash.x * classe.dash_velocidade, 0.0, _dir_dash.z * classe.dash_velocidade)
		if _t_dash >= classe.dash_duracao:
			dando_dash = false
			invulneravel = false
			_folhas_dash.emitting = false
			recarga_dash = classe.dash_recarga
			velocity *= 0.3
		return

	_usar_arco(i, delta)
	_mover(dir, i["segurar_dash"], delta)

	if is_on_floor():
		velocity.y = VEL_PULO if i["pular"] else 0.0
		if i["pular"]:
			Som.tocar(self, "pulo", -6.0)
	else:
		velocity.y -= GRAVIDADE * delta


func _iniciar_dash(dir: Vector3) -> void:
	var d := dir
	if d.length() < 0.1:
		var frente := Basis(Vector3.UP, _yaw) * Vector3.FORWARD
		d = -frente if classe.dash_para_tras_parado else frente
	d.y = 0.0
	_dir_dash = d.normalized()
	vigor -= classe.dash_custo
	_tempo_sem_gastar = 0.0
	dando_dash = true
	correndo = false
	_t_dash = 0.0
	invulneravel = classe.dash_invulneravel
	_folhas_dash.emitting = true
	Som.tocar(self, "dash", -4.0)
	# o dash cancela o tiro e a carga (sem gastar a recarga)
	_multi = false
	_t_tiro = -1.0
	atirando = false
	carregando = false
	carga = 0.0


func _mover(dir: Vector3, quer_correr: bool, delta: float) -> void:
	var com_arco := atirando or carregando
	var parado := dir.length() <= 0.1

	# cansou: só volta a correr depois de recuperar o fôlego (sem engasgar)
	if vigor <= 1.0:
		exausto = true
	elif exausto and vigor >= vigor_max * FOLEGO_PRA_CORRER:
		exausto = false
	correndo = quer_correr and not parado and not exausto and not mirando and not com_arco

	var vel := vel_corrida if correndo else vel_corrida * FATOR_ANDAR
	if mirando or com_arco:
		vel *= 0.65
	var alvo := dir * vel
	var acel := ACELERACAO if is_on_floor() else ACELERACAO * 0.4
	velocity.x = move_toward(velocity.x, alvo.x, acel * delta)
	velocity.z = move_toward(velocity.z, alvo.z, acel * delta)

	if correndo and _combate > 0.0:
		vigor -= CUSTO_CORRIDA_POR_SEG * delta
		_tempo_sem_gastar = 0.0
	else:
		_tempo_sem_gastar += delta
		if _tempo_sem_gastar > ATRASO_REGEN:
			vigor += REGEN_VIGOR_POR_SEG * delta
	vigor = clampf(vigor, 0.0, vigor_max)

	if mirando or com_arco:
		visual.rotation.y = lerp_angle(visual.rotation.y, _yaw, minf(1.0, 20.0 * delta))
	elif not parado:
		visual.rotation.y = lerp_angle(visual.rotation.y, atan2(-dir.x, -dir.z), minf(1.0, 14.0 * delta))


# ---------------------------------------------------------------- arco

func _usar_arco(i: Dictionary, delta: float) -> void:
	_soltando = maxf(0.0, _soltando - delta)

	# --- flecha carregada (E) ---
	# o E vale assim que a flecha comum já saiu (não espera a recuperação)
	if i["carregar"] and recarga_carregada <= 0.0 and (_t_tiro < 0.0 or _soltou):
		_t_tiro = -1.0
		_tiro_pedido = false
		if not carregando:
			_som_carga = AudioStreamPlayer.new()
			_som_carga.stream = load(Som.PASTA + "carga.wav")
			_som_carga.volume_db = -6.0
			add_child(_som_carga)
			_som_carga.play()
		carregando = true
		var antes := carga
		carga = minf(1.0, carga + delta / CARGA_TEMPO)
		if carga >= 1.0 and antes < 1.0:
			Som.tocar(self, "carga_pronta", -4.0, 0.0)
	elif carregando:
		carregando = false
		if carga >= CARGA_MINIMA:
			_disparar(carga)
			recarga_carregada = CARGA_RECARGA
			_soltando = 0.3
		carga = 0.0

	# --- flecha comum (clique; segurando, repete) ---
	# clique durante a recuperação fica guardado pro próximo tiro
	if i["clique"] and _t_tiro >= TIRO_PUXAR:
		_tiro_pedido = true
	if not carregando and is_instance_valid(_som_carga):
		_som_carga.queue_free()
	# --- disparo múltiplo (Q): usa o mesmo movimento de puxar ---
	if i["multi"] and recarga_multi <= 0.0 and not carregando and not _multi and (_t_tiro < 0.0 or _soltou):
		_multi = true
		_t_tiro = 0.0
		_soltou = false
		_tiro_pedido = false
		Som.tocar(self, "arco_puxar", -4.0)
	if _t_tiro < 0.0 and not carregando and (_tiro_pedido or i["clique"] or i["atirar"]):
		_t_tiro = 0.0
		_soltou = false
		_tiro_pedido = false
		Som.tocar(self, "arco_puxar", -8.0)
	if _t_tiro >= 0.0:
		_t_tiro += delta
		if not _soltou and _t_tiro >= TIRO_PUXAR:
			_soltou = true
			if _multi:
				_disparar_multiplo()
			else:
				_disparar(0.0)
		if _t_tiro >= TIRO_TOTAL:
			_t_tiro = -1.0
	atirando = _t_tiro >= 0.0 or _soltando > 0.0


## Quanto a carga multiplica o dano.
static func multiplicador_carga(c: float) -> float:
	if c >= 1.0:
		return 3.0
	if c >= CARGA_FORTE:
		return 2.5
	if c >= CARGA_FORCA:
		return 2.0
	return 1.0 + c


## Ponto do mundo que está no meio da tela (onde a mira aponta).
func ponto_mirado() -> Vector3:
	var centro := get_viewport().get_visible_rect().size / 2.0
	var origem := camera.project_ray_origin(centro)
	var direcao := camera.project_ray_normal(centro)
	# o raio começa na altura do personagem: o que está entre a câmera e ele não conta
	var avanco := maxf(0.0, (global_position + Vector3(0, 1.4, 0) - origem).dot(direcao)) + 0.5
	var consulta := PhysicsRayQueryParameters3D.create(origem + direcao * avanco, origem + direcao * 120.0, Flecha.MASCARA)
	consulta.collide_with_areas = true
	consulta.exclude = [get_rid()]
	var batida := get_world_3d().direct_space_state.intersect_ray(consulta)
	if batida:
		return batida["position"]
	return origem + direcao * 60.0


## Pra onde lançar de "de" pra cair exatamente em "ate", contando a gravidade.
static func direcao_de_tiro(de: Vector3, ate: Vector3, v: float, g: float) -> Vector3:
	var d := ate - de
	var plano := Vector2(d.x, d.z).length()
	if plano < 0.5:
		return d.normalized()
	var v2 := v * v
	var dentro := v2 * v2 - g * (g * plano * plano + 2.0 * d.y * v2)
	if dentro < 0.0:
		return d.normalized()      # longe demais: vai reto
	var angulo := atan((v2 - sqrt(dentro)) / (g * plano))
	return Vector3(d.x, 0, d.z).normalized() * cos(angulo) + Vector3.UP * sin(angulo)


## 3 flechas; 4 a partir do nível 5 e 5 a partir do 10.
func quantidade_multi() -> int:
	return 3 + int(nivel >= 5) + int(nivel >= 10)


func _disparar_multiplo() -> void:
	var n := quantidade_multi()
	for i in n:
		_disparar(0.0, deg_to_rad((i - (n - 1) / 2.0) * MULTI_ABERTURA), true)
	_multi = false
	recarga_multi = MULTI_RECARGA
	var frente := Basis(Vector3.UP, _yaw) * Vector3.FORWARD
	Efeitos.onda(get_parent(), global_position + Vector3(0, 1.35, 0) + frente * 0.9, frente, Efeitos.VERDE, 1.2, 0.28)
	tremer(0.05)


func _disparar(c: float, desvio := 0.0, em_leque := false) -> void:
	var frente := Basis(Vector3.UP, _yaw) * Vector3.FORWARD
	var direita := Basis(Vector3.UP, _yaw) * Vector3.RIGHT
	var saida := global_position + Vector3(0, 1.35, 0) + frente * 0.55 + direita * 0.12
	if mirando:
		# sai da flecha que está na mão, bem perto da linha da mira
		saida = camera.global_transform * Vector3(-0.05, -0.12, -0.75)
	var vel := VEL_FLECHA * (1.0 + c * 0.45)
	var gravidade := Flecha.GRAVIDADE_SUPER if c >= 1.0 else Flecha.GRAVIDADE
	var direcao := direcao_de_tiro(saida, ponto_mirado(), vel, gravidade).rotated(Vector3.UP, -desvio)

	var flecha := Flecha.new()
	flecha.velocidade = direcao * vel
	flecha.dano = DANO_FLECHA * multiplicador_dano() * (1.0 if c <= 0.0 else multiplicador_carga(c))
	if em_leque:
		flecha.dano *= MULTI_DANO
	flecha.dono = get_rid()
	flecha.arqueiro = self
	flecha.carga = 0.3 if em_leque else c          # o leque solta folhas, sem ser carregada
	flecha.super_flecha = c >= 1.0
	flecha.risco_de_luz = em_leque
	flecha.position = saida
	get_parent().add_child(flecha)
	flechas_disparadas += 1
	if not em_leque or desvio == 0.0 or flechas_disparadas % 2 == 0:
		Som.tocar(self, "arco_soltar", -4.0 + c * 4.0, 0.12)
	if c >= 1.0:
		Som.tocar(self, "explosao", -8.0)

	if c >= CARGA_FORCA:
		var cor := Efeitos.cor_da_carga(c)
		Efeitos.onda(get_parent(), saida + direcao * 0.4, direcao, cor, 0.6 + c * 0.7, 0.25)
		tremer(0.03 + c * 0.07)
		_soco = c * 6.0


# ---------------------------------------------------------------- câmera e desenho

func _process(delta: float) -> void:
	var t := clampf(SUAVIDADE_CAMERA * delta, 0.0, 1.0)
	var fov_alvo := FOV_NORMAL
	if mirando:
		fov_alvo = rad_to_deg(2.0 * atan(tan(deg_to_rad(FOV_NORMAL) / 2.0) / zoom_mira))
	elif dando_dash:
		fov_alvo = FOV_NORMAL + 8.0
	elif carregando:
		fov_alvo = FOV_NORMAL - carga * 8.0     # a câmera "prende o fôlego"
	_soco = move_toward(_soco, 0.0, 30.0 * delta)
	camera.fov = lerpf(camera.fov, fov_alvo + _soco, t)
	braco.spring_length = lerpf(braco.spring_length, 0.0 if mirando else DIST_CAMERA_NORMAL, t)
	camera.h_offset = lerpf(camera.h_offset, 0.0 if mirando else OMBRO_NORMAL, t)
	pivo.position.y = lerpf(pivo.position.y, ALTURA_CABECA if mirando else ALTURA_OMBRO, t)
	_tremor = move_toward(_tremor, 0.0, delta * 0.45)
	camera.v_offset = randf_range(-_tremor, _tremor) * 0.5
	zoom_atual = tan(deg_to_rad(FOV_NORMAL) / 2.0) / tan(deg_to_rad(camera.fov) / 2.0)
	if not mirando:
		_pitch = maxf(_pitch, PITCH_BAIXO)
	pivo.rotation = Vector3(_pitch, _yaw, 0.0)
	sombra.global_position = Vector3(global_position.x, 0.06, global_position.z)
	sombra.scale = Vector3.ONE * clampf(1.0 - global_position.y * 0.3, 0.5, 1.0)
	_atualizar_maos()
	_atualizar_desenho(delta)
	_atualizar_efeitos(delta)


func _atualizar_maos() -> void:
	maos.visible = mirando and braco.spring_length < 0.9 and not morto
	if not maos.visible:
		return
	var puxada := 0.12
	var flecha := true
	var recuo := 0.0
	if carregando:
		puxada = minf(1.0, carga * 2.0)
	elif _t_tiro >= 0.0:
		if _soltou:
			var depois := _t_tiro - TIRO_PUXAR
			recuo = clampf(1.0 - depois / TIRO_RECUO, 0.0, 1.0)
			puxada = 0.0 if depois < TIRO_RECUO else 0.12
			flecha = depois > 0.28            # pega a próxima flecha
		else:
			puxada = curva_de_puxada(_t_tiro)
	elif _soltando > 0.0:
		puxada = 0.0
		flecha = false
		recuo = clampf(_soltando / 0.3, 0.0, 1.0)
	maos.atualizar(puxada, carga if carregando else 0.0, flecha, recuo, _distancia)


## Puxa rápido no começo, freia perto do fim e segura um instante (a tensão).
static func curva_de_puxada(t: float) -> float:
	var p := clampf(t / (TIRO_PUXAR - TIRO_TENSAO), 0.0, 1.0)
	return 1.0 - (1.0 - p) * (1.0 - p)


## Procura os quadros da direção; se não houver, usa o lado oposto espelhado
## e depois os lados vizinhos. Devolve [direção usada, espelhado] ou [].
func _procurar(nome: String, direcao: String, com_vizinhas: bool) -> Array:
	var tentativas := [direcao]
	if com_vizinhas:
		tentativas.append_array(VIZINHAS[direcao])
	for d in tentativas:
		if _animacoes[nome].has(d):
			return [d, false]
		var oposta: String = ESPELHOS.get(d, "")
		if _animacoes[nome].has(oposta):
			return [oposta, true]
	return []


func _atualizar_desenho(delta: float) -> void:
	# a direção só troca com folga, pra não ficar tremendo entre duas
	var relativo := wrapf(visual.rotation.y - _yaw, -PI, PI)
	if absf(wrapf(relativo + _setor * PI / 4.0, -PI, PI)) > deg_to_rad(29.0):
		_setor = wrapi(roundi(-relativo / (PI / 4.0)), 0, 8)
	direcao_sprite = DIRECOES[_setor]
	var com_arco := atirando or carregando
	# atirando de costas, mostra em 3/4 pra dar pra ver o braço puxando a corda
	if com_arco and direcao_sprite == "north":
		direcao_sprite = "north-east"

	var rapidez := Vector2(velocity.x, velocity.z).length()
	var no_ar := not is_on_floor()
	if _no_ar and not no_ar:
		_pouso = 0.12
	_no_ar = no_ar
	_pouso = maxf(0.0, _pouso - delta)
	var andando := rapidez > 0.5 and not no_ar and not dando_dash and not morto
	if andando:
		var passos_antes := int(_distancia / 1.15)
		_distancia += rapidez * delta
		_tempo_parado = 0.0
		if int(_distancia / 1.15) != passos_antes:
			Som.tocar(self, "passo", -14.0 if not correndo else -10.0, 0.15)
	else:
		_tempo_parado += delta

	var nome := "parado"
	if com_arco:
		nome = "atirar"
	elif no_ar:
		nome = "pular"
	elif andando:
		nome = "correr" if correndo else "andar"

	var textura: Texture2D = _texturas[direcao_sprite]
	var espelhado := false
	var animado := false
	var ajuste := 0.0
	var escolha := _procurar(nome, direcao_sprite, nome == "andar" or nome == "correr")
	if nome == "correr" and escolha.is_empty():
		nome = "andar"
		escolha = _procurar(nome, direcao_sprite, true)
	if not escolha.is_empty() and not morto:
		animado = true
		var quadros: Array = _animacoes[nome][escolha[0]]
		espelhado = escolha[1]
		var ultimo := quadros.size() - 1
		var indice := 0
		match nome:
			"atirar":
				# vai até a corda toda; o último quadro é a soltura
				var cheio := maxi(0, ultimo - 1)
				if carregando:
					indice = roundi(minf(1.0, carga * 2.0) * cheio)
				elif _soltando > 0.0:
					indice = ultimo
				elif _t_tiro < TIRO_PUXAR:
					indice = roundi(curva_de_puxada(_t_tiro) * cheio)
				else:
					indice = ultimo
			"pular":
				# já sai do chão com as pernas dobradas (sem agachar no ar)
				if velocity.y > 2.0:
					indice = 4
				elif velocity.y > -1.0:
					indice = 5
				elif velocity.y > -5.0:
					indice = 6
				else:
					indice = 7
			"correr":
				indice = int(_distancia / 0.4) % quadros.size()
			"andar":
				indice = int(_distancia / 0.24) % quadros.size()
			"parado":
				# respiração: vai e volta
				var ciclo := int(_tempo_parado / 0.22) % maxi(1, ultimo * 2)
				indice = ciclo if ciclo <= ultimo else ultimo * 2 - ciclo
		indice = clampi(indice, 0, ultimo)
		textura = quadros[indice]
		ajuste = _pes[nome][escolha[0]][indice]
	animacao_atual = nome if animado else ""
	sprite.texture = textura
	sprite.flip_h = espelhado
	# o ponto de apoio é o pé: o desenho sobe a partir dele
	sprite.offset = Vector2(0, PE_ABAIXO_DO_CENTRO + ajuste)

	var altura := 0.0
	var escala := Vector3.ONE
	if andando and not animado:
		altura = absf(sin(_distancia * 2.6)) * 0.06
	if not animado and not andando and not no_ar:
		escala.y = 1.0 + sin(_tempo_parado * 2.4) * 0.012     # respira
	if _pouso > 0.0 and not com_arco:
		escala.y = 1.0 - _pouso * 1.1                          # amortece a queda
		escala.x = 1.0 + _pouso * 0.6
	sprite.position.y = altura
	sprite.scale = escala
	sprite.modulate = Color(1, 1, 1)
	if morto:
		sprite.scale.y = 0.4
		sprite.modulate = Color(0.6, 0.35, 0.35)
	elif _sem_dano < 0.18:
		sprite.modulate = Color(1.0, 0.45, 0.45)

	# na mira (ou com a câmera colada) o corpo some
	_corpo_escondido = mirando or braco.get_hit_length() < 0.9
	sprite.visible = not _corpo_escondido


## A flecha carregada: folhas girando, energia sendo sugada, círculo no chão
## e, no máximo, um estouro avisando que está pronta.
func _atualizar_efeitos(_delta: float) -> void:
	var forca := carga if carregando else 0.0
	var no_corpo := forca >= 0.25 and not _corpo_escondido
	var cor := Efeitos.cor_da_carga(forca)
	var cam := camera.global_transform.basis
	var frente := Basis(Vector3.UP, _yaw) * Vector3.FORWARD
	var onde := global_position + Vector3(0, 1.25, 0) + cam.x * 0.55 + frente * 0.15

	if forca >= 1.0 and _carga_antes < 1.0:
		Efeitos.onda(get_parent(), global_position + Vector3(0, 0.1, 0), Vector3.UP, cor, 3.0, 0.45)
		Efeitos.explosao(get_parent(), onde, cor, 24, 3.5)
		tremer(0.05)
	elif forca >= CARGA_FORCA and _carga_antes < CARGA_FORCA:
		Efeitos.onda(get_parent(), global_position + Vector3(0, 0.1, 0), Vector3.UP, cor, 1.8, 0.35)
	_carga_antes = forca

	_folhas_arco.visible = no_corpo
	_nucleo.visible = no_corpo and forca >= CARGA_FORTE
	_luz_energia.visible = forca >= 0.25
	_sugando.emitting = no_corpo and forca >= CARGA_FORCA
	_circulo.visible = forca >= CARGA_FORCA
	if forca < 0.25:
		return
	_folhas_arco.global_position = onde
	_folhas_arco.global_basis = Basis.looking_at(frente, Vector3.UP)
	_folhas_arco.raio = 0.22 + forca * 0.28
	_folhas_arco.giro = 4.0 + forca * 10.0
	_folhas_arco.comprimento = 0.4 + forca * 0.5
	_folhas_arco.tamanho = 0.09 + forca * 0.09
	_folhas_arco.pintar(cor)
	_sugando.global_position = onde
	_nucleo.global_position = onde
	var pulso := 1.0 + sin(Time.get_ticks_msec() * 0.025) * 0.22
	_nucleo.scale = Vector3.ONE * pulso * (1.7 if forca >= 1.0 else 1.0)
	_luz_energia.global_position = onde
	_luz_energia.light_color = cor
	_luz_energia.light_energy = 0.6 + forca * 2.2
	_circulo.scale = Vector3.ONE * (0.5 + forca * 0.6) * (1.0 + (sin(Time.get_ticks_msec() * 0.012) * 0.05 if forca >= 1.0 else 0.0))
	_circulo.rotation.y += _delta_circulo(forca)
	_circulo_material.albedo_color = Color(cor.r, cor.g, cor.b, 0.35 + forca * 0.45)


func _delta_circulo(forca: float) -> float:
	return get_process_delta_time() * (0.8 + forca * 2.5)
