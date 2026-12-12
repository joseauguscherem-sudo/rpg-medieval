class_name Boneco3D
extends Node3D
## Personagem 3D de roupa simples (Quaternius, CC0). As pernas seguem o movimento e o
## tronco pode atirar ao mesmo tempo. O dash é um rolamento na direção do impulso.

const PASTA := "res://assets/3d/heroi/"
const PECAS := ["roupa", "cabeca", "cabelo", "sobrancelha"]
const COR_CABELO := Color(0.3, 0.19, 0.11)
const DURACAO_ROLAR := 0.62
## Estado das pernas → [animação, velocidade]
const ESTADOS := {
	"parado": ["Idle", 1.0],
	"prontidao": ["Sword_Idle", 1.0],
	"andar": ["passo/Jog_Fwd", 0.95],
	"correr": ["passo/Sprint", 1.05],
	"agachado": ["Crouch_Idle", 1.0],
	"agachado_andando": ["Crouch_Fwd", 1.15],
	"atras": ["Walk", -1.5],
	"lado": ["Walk", 1.6],
	"pular": ["Jump_Start", 1.7],
	"cair": ["Jump", 1.0],
	"pousar": ["Jump_Land", 1.8],
	"rolar": ["Roll", 1.0],
	"morto": ["Death01", 1.0],
	"montado": ["Sitting_Idle", 1.0],              # cavaleiro: sentado no lombo
	"vasculhando": ["u2/Chest_Open", 1.0],         # revirando um baú
}

var estado := ""
var _giro: Node3D
var _modelo: Node3D
var _esqueleto: Skeleton3D
var _arvore: AnimationTree
var _pose: PoseArco
var _malhas: Array[MeshInstance3D] = []
var _arco: Node3D                 # na mão, quando atira
var _arco_costas: Node3D
var _aljava: Node3D
var _arma_equipada := "arco"
var _pose_armas: PoseArmas
var _agachado := false
var _salto_curto := 0.0
var _golpe_corpo: Tween
var _arma_visual: Node3D
var _suporte: BoneAttachment3D    # prende a arma na mão direita
var _rastro: Rastro
var _arma_esquerda: Node3D        # a segunda adaga
var _suporte_esquerdo: BoneAttachment3D
var _rastro_esquerdo: Rastro
var golpe := ""                    # nome do golpe rodando ("" = nenhum)
var _t_golpe := 0.0
var _parado := 0.0                 # pausa curtinha quando o golpe acerta
var em_combate := false
var andando_no_golpe := false

## Onde a arma fica na mão, com o boneco parado em T (+Z é a frente dele).
const PEGADA := Vector3(-0.085, -0.025, 0.012)


var _modelo_da_arma := ""
var _roupas: Array = []
var _escudo: Node3D              # fica no braço esquerdo, virado pra onde a guarda aponta
var _escudo_erguido := false
var _mistura_escudo := 0.0
var _besta: Node3D               # na mão direita, apontada pra frente quando atira
var _t_besta := 0.0
var _alcance_do_arco := 1.0
var _escala_do_arco_nas_costas := Vector3.ONE


## Mostra no corpo as peças equipadas (o elmo esconde o cabelo).
func vestir(equipamento: Dictionary) -> void:
	for no: Node in _roupas:
		_malhas = _malhas.filter(func(m): return not no.is_ancestor_of(m))
		no.queue_free()
	var a_mostra := equipamento
	if _modelo_da_arma == "escudo" and equipamento.has("escudo"):
		a_mostra = equipamento.duplicate()
		a_mostra.erase("escudo")              # o Porta-Escudo já tem o dele no braço
	_roupas = Vestimenta.montar(self, a_mostra)
	for no: Node in _roupas:
		for m: MeshInstance3D in no.find_children("*", "MeshInstance3D", true, false):
			_malhas.append(m)
	for m in _malhas:
		if is_instance_valid(m) and m.name.begins_with("Hair"):
			m.visible = not equipamento.has("capacete")


func equipar(id: String, modelo := "") -> void:
	if id == _arma_equipada and modelo == _modelo_da_arma:
		return
	cancelar_golpe()
	_arma_equipada = id
	_modelo_da_arma = modelo
	_arco_costas.visible = id == "arco" and modelo != "besta"
	_aljava.visible = id == "arco"
	# o arco longo é o mesmo desenho, mais comprido
	_alcance_do_arco = 1.38 if modelo == "arco_longo" else 1.0
	_arco_costas.scale = _escala_do_arco_nas_costas * Vector3(1, _alcance_do_arco, 1)
	for no: Node3D in [_escudo, _besta]:
		if is_instance_valid(no):
			no.queue_free()
	_escudo = null
	_besta = null
	_escudo_erguido = false
	if is_instance_valid(_suporte):
		_suporte.queue_free()
		_suporte = null
		_arma_visual = null
	if is_instance_valid(_suporte_esquerdo):
		_suporte_esquerdo.queue_free()
		_suporte_esquerdo = null
		_arma_esquerda = null
	if _pose_armas == null:
		_pose_armas = PoseArmas.new()
		_pose_armas.depois = _seguir_as_maos
		_esqueleto.add_child(_pose_armas)
	_pose_armas.arma = "besta" if modelo == "besta" else id
	_pose_armas.guarda = 0.0
	_pose_armas.escudo = 0.0
	if modelo == "besta":
		_besta = ArmasIniciais.modelo("besta")
		_besta.top_level = true
		add_child(_besta)
		return
	if id.is_empty() or id == "arco":
		return
	if modelo == "escudo":
		_escudo = ArmasIniciais.modelo("escudo")
		_escudo.top_level = true
		add_child(_escudo)
		_arma_visual = ArmasIniciais.modelo("espada")
	else:
		_arma_visual = ArmasIniciais.modelo(id if modelo.is_empty() else modelo)
	var mao := _esqueleto.get_bone_global_rest(_esqueleto.find_bone("hand_r")).origin
	var eixo := Vector3(-0.30, 0.0, 1.0).normalized()     # o cabo cruza a palma um pouco inclinado
	_suporte = _prender("hand_r", _arma_visual, Transform3D(Basis(Quaternion(Vector3.UP, eixo)), mao + PEGADA))
	var osso := _esqueleto.get_bone_global_rest(_esqueleto.find_bone("hand_r")).basis.orthonormalized()
	_pose_armas.eixo_na_mao = osso.inverse() * eixo
	if id in ["espada", "adaga"]:
		_rastro.arma = _arma_visual
		_rastro.pe = Vector3(0, 0.68 if id == "espada" else 0.16, 0)
		_rastro.ponta = Vector3(0, 1.14 if id == "espada" else 0.46, 0)
	if id == "adaga":
		_arma_esquerda = ArmasIniciais.modelo(id if modelo.is_empty() else modelo)
		var mao_e := _esqueleto.get_bone_global_rest(_esqueleto.find_bone("hand_l")).origin
		var eixo_e := Vector3(0.30, 0.0, 1.0).normalized()
		_suporte_esquerdo = _prender("hand_l", _arma_esquerda,
			Transform3D(Basis(Quaternion(Vector3.UP, eixo_e)), mao_e + PEGADA * Vector3(-1, 1, 1)))
		var osso_e := _esqueleto.get_bone_global_rest(_esqueleto.find_bone("hand_l")).basis.orthonormalized()
		_pose_armas.eixo_na_mao_esquerda = osso_e.inverse() * eixo_e
		_rastro_esquerdo.arma = _arma_esquerda
		_rastro_esquerdo.pe = Vector3(0, 0.16, 0)
		_rastro_esquerdo.ponta = Vector3(0, 0.46, 0)


func golpear(tipo: String, cor := Color.TRANSPARENT) -> void:
	if not Golpes.DADOS.has(tipo):
		return
	_cancelar_gesto_corpo()
	golpe = tipo
	_t_golpe = 0.0
	_parado = 0.0
	if cor.a > 0.0:
		_rastro.cor = cor
	else:
		_rastro.cor = Color(0.92, 0.55, 0.95) if _arma_equipada == "adaga" else Color(0.92, 0.94, 0.86)
	_rastro_esquerdo.cor = Color(0.55, 0.35, 0.95) if cor.a <= 0.0 else cor
	if Golpes.por_pose(tipo):
		_arvore.set("parameters/golpe/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_ABORT)
	else:
		_arvore.set("parameters/qual_golpe/transition_request", tipo)
		_arvore.set("parameters/golpe/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
	if tipo in ["giro", "danca"]:
		# o corpo inteiro gira junto com a lâmina; a câmera continua parada
		_golpe_corpo = create_tween()
		_golpe_corpo.tween_property(_giro, "rotation:y", -0.35, 0.11).set_trans(Tween.TRANS_SINE)
		_golpe_corpo.tween_property(_giro, "rotation:y", TAU - 0.07, 0.34).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_golpe_corpo.tween_property(_giro, "rotation:y", TAU, 0.12)
		_golpe_corpo.tween_callback(func(): _giro.rotation.y = 0.0)


func cancelar_golpe() -> void:
	_cancelar_gesto_corpo()
	golpe = ""
	_parado = 0.0
	if _arvore:
		_arvore.set("parameters/golpe/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_ABORT)
		_arvore.set("parameters/tempo/scale", 1.0)
	if _rastro:
		_rastro.ligado = false
		_rastro_esquerdo.ligado = false


## Congela a animação por um instante: é o "peso" do acerto.
func parar(segundos: float) -> void:
	if golpe != "":
		_parado = maxf(_parado, segundos)


func _cancelar_gesto_corpo() -> void:
	if _golpe_corpo and _golpe_corpo.is_running():
		_golpe_corpo.kill()
	_giro.rotation = Vector3.ZERO


func _atualizar_golpe(delta: float) -> void:
	if golpe == "":
		return
	var parado := _parado > 0.0
	_parado = maxf(0.0, _parado - delta)
	_arvore.set("parameters/tempo/scale", 0.04 if parado else 1.0)
	if not parado:
		_t_golpe += delta
	var dados: Dictionary = Golpes.DADOS[golpe]
	var riscando: bool = _t_golpe >= dados["rastro"][0] and _t_golpe <= dados["rastro"][1]
	var mao: String = dados.get("mao", "d")
	_rastro.ligado = riscando and mao != "e"
	_rastro_esquerdo.ligado = riscando and _arma_equipada == "adaga" and mao != "d"
	# parado, o corpo todo entra no golpe; andando, só do tronco pra cima
	var um_tiro := _arvore.tree_root.get_node("golpe") as AnimationNodeOneShot
	um_tiro.filter_enabled = andando_no_golpe
	if _t_golpe >= Golpes.duracao(golpe):
		golpe = ""
		_rastro.ligado = false
		_rastro_esquerdo.ligado = false
		_arvore.set("parameters/tempo/scale", 1.0)


func agachar(sim: bool) -> void:
	_agachado = sim


func saltar_de_novo() -> void:
	_salto_curto = 0.22


func mostrar_guarda(tempo: float) -> void:
	if _pose_armas:
		_pose_armas.guarda = tempo


## Porta-Escudo: escudo na frente do corpo.
func erguer_escudo(sim: bool) -> void:
	_escudo_erguido = sim


## Besteiro: segura a besta apontada por um tempo.
func apontar_besta(segundos: float) -> void:
	_t_besta = maxf(_t_besta, segundos)


## O que acompanha os braços depois que a animação já posicionou os ossos.
func _seguir_as_maos() -> void:
	var base := global_basis.orthonormalized()
	if is_instance_valid(_escudo):
		_escudo.visible = is_visible_in_tree()
		var cotovelo := _osso_no_mundo("lowerarm_l")
		var mao := _osso_no_mundo("hand_l")
		var meio := cotovelo.lerp(mao, 0.7)
		var erguido := _mistura_escudo
		if golpe in ["escudada", "avanco", "guarda_alta"]:
			erguido = 1.0
		# baixo: ao lado do braço, virado pra fora; erguido: na frente do peito
		var lado := base * Vector3(-1, 0, 0)
		var adiante := base * Vector3(0, 0, -1)
		var normal := lado.slerp(adiante, erguido).normalized()
		var onde := meio + normal * (0.09 + 0.05 * erguido)
		var tombo := Basis.looking_at(normal, Vector3.UP)
		_escudo.global_transform = Transform3D(tombo, onde)
	if is_instance_valid(_besta):
		_besta.visible = is_visible_in_tree()
		var mao_d := _osso_no_mundo("hand_r")
		var rumo := base * Vector3(0, 0, -1)
		if _t_besta <= 0.0:
			rumo = (base * Vector3(0.25, -0.65, -0.75)).normalized()
		_besta.global_transform = Transform3D(Basis.looking_at(rumo, Vector3.UP), mao_d + rumo * 0.1 + Vector3.UP * 0.03)


func origem_magia(pela_mao_esquerda := false) -> Vector3:
	if pela_mao_esquerda and _esqueleto:
		return _osso_no_mundo("hand_l")
	if is_instance_valid(_arma_visual):
		var cristal := _arma_visual.find_child("Marcador_Cristal", true, false) as Node3D     # armas do Blender dizem onde sai a magia
		if cristal:
			return cristal.global_position
		return _arma_visual.to_global(Vector3(0, 0.48, 0))
	return global_position + Vector3.UP * 1.10

var _cordas: Array[MeshInstance3D] = []
var _flecha: Node3D
var _mistura := 0.0
var _puxada := 0.0
var _solto := false
var _t_rolar := -1.0
var _pouso := 0.0
var _no_ar := false
var _vermelho: StandardMaterial3D


func _ready() -> void:
	_giro = Node3D.new()
	add_child(_giro)
	_modelo = (load(PASTA + "animacoes.glb") as PackedScene).instantiate()
	_modelo.rotation.y = PI               # o modelo olha pra +Z; o jogo, pra -Z
	_giro.add_child(_modelo)
	_esqueleto = _modelo.find_children("*", "Skeleton3D", true, false)[0]
	for m: MeshInstance3D in _modelo.find_children("*", "MeshInstance3D", true, false):
		m.visible = false                 # o manequim que vem com as animações
	for peca in PECAS:
		_vestir(peca)
	_montar_arco()
	_montar_aljava()
	_montar_arvore()
	_rastro = Rastro.new()
	add_child(_rastro)
	_rastro_esquerdo = Rastro.new()
	add_child(_rastro_esquerdo)
	_vermelho = Efeitos.material_luz(Color(1.0, 0.4, 0.3), 0.22)


## Passa as malhas de uma peça pro esqueleto que é animado (mesmos ossos).
func _vestir(peca: String) -> void:
	var cena: Node = (load(PASTA + peca + ".gltf") as PackedScene).instantiate()
	for m: MeshInstance3D in cena.find_children("*", "MeshInstance3D", true, false):
		m.get_parent().remove_child(m)
		m.owner = null
		_esqueleto.add_child(m)
		m.skeleton = NodePath("..")
		if peca == "cabelo" or peca == "sobrancelha":      # vem cinza: tinge de castanho
			var tinta := m.mesh.surface_get_material(0).duplicate() as BaseMaterial3D
			tinta.albedo_color = COR_CABELO
			m.set_surface_override_material(0, tinta)
		_malhas.append(m)
	cena.free()


func _montar_arvore() -> void:
	var tocador: AnimationPlayer = _modelo.find_children("*", "AnimationPlayer", true, false)[0]
	var arvore := AnimationNodeBlendTree.new()
	var troca := AnimationNodeTransition.new()
	troca.xfade_time = 0.14
	troca.input_count = ESTADOS.size()
	arvore.add_node("pernas", troca)
	var i := 0
	for nome in ESTADOS:
		troca.set_input_name(i, nome)
		var a := AnimationNodeAnimation.new()
		a.animation = ESTADOS[nome][0]
		arvore.add_node("a_" + nome, a)
		arvore.add_node("v_" + nome, AnimationNodeTimeScale.new())
		arvore.connect_node("v_" + nome, 0, "a_" + nome)
		arvore.connect_node("pernas", i, "v_" + nome)
		i += 1

	var cima := AnimationNodeAnimation.new()
	cima.animation = "Pistol_Aim_Neutral"          # mãos fechadas; os braços a PoseArco ajeita
	arvore.add_node("cima", cima)
	var mistura := AnimationNodeBlend2.new()
	mistura.filter_enabled = true
	var mira := tocador.get_animation("Pistol_Aim_Neutral")
	var tronco := _esqueleto.find_bone("spine_01")
	for t in mira.get_track_count():
		var caminho := mira.track_get_path(t)
		var osso := _esqueleto.find_bone(String(caminho.get_concatenated_subnames()))
		while osso >= 0 and osso != tronco:
			osso = _esqueleto.get_bone_parent(osso)
		if osso == tronco:
			mistura.set_filter_path(caminho, true)
	arvore.add_node("mistura", mistura)
	arvore.connect_node("mistura", 0, "pernas")
	arvore.connect_node("mistura", 1, "cima")

	# golpes: entram por cima de tudo (ou só do tronco, se estiver andando ou agachado)
	if not tocador.has_animation_library("u2"):           # segundo pacote: escudo, estocadas, arremesso
		var outro: Node = (load(PASTA + "animacoes2.glb") as PackedScene).instantiate()
		var dele: AnimationPlayer = outro.find_children("*", "AnimationPlayer", true, false)[0]
		tocador.add_animation_library("u2", dele.get_animation_library(""))
		outro.free()
		tocador.get_animation("u2/Chest_Open").loop_mode = Animation.LOOP_LINEAR
	tocador.add_animation_library("golpe", Golpes.biblioteca(tocador))
	tocador.add_animation_library("passo", Golpes.corridas(tocador))
	var qual := AnimationNodeTransition.new()
	qual.xfade_time = 0.0
	qual.allow_transition_to_self = true
	qual.input_count = Golpes.com_clipe().size()
	arvore.add_node("qual_golpe", qual)
	var g := 0
	for nome in Golpes.com_clipe():
		qual.set_input_name(g, nome)
		var a := AnimationNodeAnimation.new()
		a.animation = "golpe/" + nome
		arvore.add_node("g_" + nome, a)
		arvore.connect_node("qual_golpe", g, "g_" + nome)
		g += 1
	var um_tiro := AnimationNodeOneShot.new()
	um_tiro.fadein_time = 0.05
	um_tiro.fadeout_time = 0.14
	for t in mira.get_track_count():
		var caminho := mira.track_get_path(t)
		if mistura.is_path_filtered(caminho):
			um_tiro.set_filter_path(caminho, true)
	um_tiro.filter_enabled = false
	arvore.add_node("golpe", um_tiro)
	arvore.connect_node("golpe", 0, "mistura")
	arvore.connect_node("golpe", 1, "qual_golpe")
	arvore.add_node("tempo", AnimationNodeTimeScale.new())
	arvore.connect_node("tempo", 0, "golpe")
	arvore.connect_node("output", 0, "tempo")

	_arvore = AnimationTree.new()
	_arvore.tree_root = arvore
	_modelo.add_child(_arvore)
	_arvore.anim_player = _arvore.get_path_to(tocador)
	_arvore.active = true
	for nome in ESTADOS:
		var ritmo: float = ESTADOS[nome][1]
		if nome == "rolar":
			ritmo = tocador.get_animation("Roll").length / DURACAO_ROLAR
		_arvore.set("parameters/v_%s/scale" % nome, ritmo)
	_ir("parado")

	_pose = PoseArco.new()
	_pose.depois = _armar_corda
	_esqueleto.add_child(_pose)


## Prende um objeto num osso, informando onde ele fica com o boneco parado em T.
func _prender(osso: String, no: Node3D, no_modelo: Transform3D) -> BoneAttachment3D:
	var b := BoneAttachment3D.new()
	b.bone_name = osso
	_esqueleto.add_child(b)
	b.add_child(no)
	no.transform = _esqueleto.get_bone_global_rest(_esqueleto.find_bone(osso)).affine_inverse() * no_modelo
	return b


func _material(cor: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = cor
	return m


## Arco de madeira feito de gomos; devolve as duas pontas pra prender a corda.
func _gomos(pai: Node3D) -> Array[Vector3]:
	var madeira := _material(Color(0.36, 0.21, 0.09))
	var pontos: Array[Vector3] = []
	for i in 11:
		var f := i / 10.0 * 2.0 - 1.0                 # -1..1, de uma ponta à outra
		pontos.append(Vector3(0, f * 0.66, 0.22 * f * f))     # pontas voltadas pro arqueiro
	for i in 10:
		_vara(pai, pontos[i], pontos[i + 1], 0.026 - absf(i - 4.5) * 0.0028, madeira)
	return [pontos[0], pontos[10]]


## O arco feito no Blender (tools/blender/arcos.py): sem corda, com marcadores onde a corda prende.
const ARCO_DO_BLENDER := "res://assets/3d/armas/arco_carvalho.glb"
var _ponta_cima := Vector3(0, 0.66, 0.22)
var _ponta_baixo := Vector3(0, -0.66, 0.22)


## Põe o desenho do arco em "pai" e devolve [ponta de baixo, ponta de cima]. Sem o arquivo, usa o arco de gomos.
func _desenho_do_arco(pai: Node3D) -> Array[Vector3]:
	if ResourceLoader.exists(ARCO_DO_BLENDER):
		var modelo := (load(ARCO_DO_BLENDER) as PackedScene).instantiate() as Node3D
		var cima := modelo.find_child("Marcador_Ponta_Cima", true, false) as Node3D
		var baixo := modelo.find_child("Marcador_Ponta_Baixo", true, false) as Node3D
		if cima != null and baixo != null:
			pai.add_child(modelo)
			return [baixo.position, cima.position]
		modelo.free()
	return _gomos(pai)


func _montar_arco() -> void:
	var corda := _material(Color(0.92, 0.9, 0.8))
	_arco = Node3D.new()
	_arco.top_level = true
	add_child(_arco)
	var pontas_da_mao := _desenho_do_arco(_arco)
	_ponta_baixo = pontas_da_mao[0]
	_ponta_cima = pontas_da_mao[1]
	for i in 2:
		var fio := _vara(_arco, Vector3.ZERO, Vector3.UP, 0.004, corda)
		_cordas.append(fio)
	_arco.visible = false

	_arco_costas = Node3D.new()
	var pontas := _desenho_do_arco(_arco_costas)
	_vara(_arco_costas, pontas[0], pontas[1], 0.004, corda)
	_prender("spine_03", _arco_costas, Transform3D(Basis.from_euler(Vector3(0, PI, 0.7)), Vector3(0.02, 1.25, -0.19)))
	_escala_do_arco_nas_costas = _arco_costas.scale

	_flecha = Node3D.new()
	_flecha.top_level = true
	add_child(_flecha)
	_vara(_flecha, Vector3.ZERO, Vector3(0, 0, -0.85), 0.009, _material(Color(0.55, 0.4, 0.2)))
	_vara(_flecha, Vector3(0, 0, -0.85), Vector3(0, 0, -0.95), 0.022, _material(Color(0.7, 0.72, 0.76)))
	_vara(_flecha, Vector3(0, -0.035, -0.06), Vector3(0, 0.035, -0.06), 0.012, _material(Color(0.45, 0.7, 0.25)))
	_flecha.visible = false


func _montar_aljava() -> void:
	_aljava = Node3D.new()
	var aljava := _aljava
	_vara(aljava, Vector3(0, -0.26, 0), Vector3(0, 0.24, 0), 0.07, _material(Color(0.3, 0.17, 0.08)))
	for i in 4:
		var onde := Vector3(cos(i * 1.7) * 0.035, 0, sin(i * 1.7) * 0.035)
		_vara(aljava, onde + Vector3(0, 0.2, 0), onde + Vector3(0, 0.38, 0), 0.006, _material(Color(0.55, 0.4, 0.2)))
		_vara(aljava, onde + Vector3(0, 0.32, 0), onde + Vector3(0, 0.41, 0), 0.018, _material(Color(0.45, 0.7, 0.25)))
	_prender("spine_03", aljava, Transform3D(Basis.from_euler(Vector3(0, 0, 0.45)), Vector3(-0.09, 1.24, -0.22)))


func _vara(pai: Node3D, a: Vector3, b: Vector3, raio: float, material: Material) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = raio
	c.bottom_radius = raio
	c.height = 1.0
	c.radial_segments = 6
	c.rings = 0
	m.mesh = c
	m.material_override = material
	pai.add_child(m)
	_esticar(m, a, b)
	return m


func _esticar(m: MeshInstance3D, a: Vector3, b: Vector3) -> void:
	var d := b - a
	var base := Basis(Quaternion(Vector3.UP, d.normalized()))
	m.transform = Transform3D(Basis(base.x, base.y * d.length(), base.z), (a + b) / 2.0)


func _osso_no_mundo(nome: String) -> Vector3:
	return _esqueleto.global_transform * _esqueleto.get_bone_global_pose(_esqueleto.find_bone(nome)).origin


## Chamado pela PoseArco: com os braços no lugar, põe arco, corda e flecha nas mãos.
func _armar_corda() -> void:
	var base := global_basis.orthonormalized()
	_arco.global_transform = Transform3D(base * Basis.from_scale(Vector3(1, _alcance_do_arco, 1)), _osso_no_mundo("hand_l"))
	var mao := _arco.to_local(_osso_no_mundo("hand_r"))
	var puxando := not _solto
	var encaixe := mao if puxando else (_ponta_baixo + _ponta_cima) / 2.0
	_esticar(_cordas[0], _ponta_baixo, encaixe)
	_esticar(_cordas[1], encaixe, _ponta_cima)
	_flecha.visible = _arco.visible and puxando
	if _flecha.visible:
		var de := _arco.to_global(mao) + Vector3(0, 0.04, 0)          # apoiada em cima da mão
		var para := _arco.global_position + Vector3(0, 0.04, 0)
		_flecha.global_transform = Transform3D(Basis.looking_at((para - de).normalized(), Vector3.UP), de)


func _ir(novo: String) -> void:
	if novo == estado:
		return
	estado = novo
	_arvore.set("parameters/pernas/transition_request", novo)


## "nome": parado, andar, correr, pular, cair ou morto.
## "local": movimento visto pelo boneco (x = direita, y = frente).
func atualizar(delta: float, nome: String, local: Vector2, mirando_arco: bool, soltou: bool, puxada := 1.0) -> void:
	var no_ar := nome == "pular" or nome == "cair"
	if _no_ar and not no_ar:
		_pouso = 0.14
	_no_ar = no_ar
	_pouso = maxf(0.0, _pouso - delta)

	if nome == "andar" or nome == "correr":
		var lado := absf(atan2(local.x, local.y))            # 0 = pra frente
		if lado > deg_to_rad(130.0):
			nome = "atras"
		elif lado > deg_to_rad(50.0):
			nome = "lado"
	elif nome == "parado" and _pouso > 0.0:
		nome = "pousar"
	elif nome == "parado" and em_combate and _arma_equipada in ["espada", "adaga"]:
		nome = "prontidao"            # postura de luta enquanto tem inimigo atrás de você
	if _agachado and nome in ["parado", "andar", "correr", "atras", "lado", "pousar", "prontidao"]:
		nome = "agachado_andando" if local.length() > 0.5 else "agachado"
	# andando ou agachado, o golpe só usa o tronco: as pernas continuam no chão
	andando_no_golpe = local.length() > 0.8 or _agachado
	if nome == "morto" and golpe != "":
		cancelar_golpe()

	if _t_rolar >= 0.0:
		_t_rolar += delta
		if _t_rolar >= DURACAO_ROLAR or nome == "morto":
			_t_rolar = -1.0
			_giro.rotation.y = 0.0
		else:
			nome = "rolar"
	_salto_curto = maxf(0.0, _salto_curto - delta)
	if _salto_curto > 0.0 and nome != "morto":
		nome = "pular"
	_ir(nome)

	var livre := nome != "rolar" and nome != "morto"
	_atualizar_golpe(delta)
	if _pose_armas:
		_pose_armas.ativa = livre
		_pose_armas.golpeando = golpe != ""
		_pose_armas.magia = golpe if golpe != "" and Golpes.por_pose(golpe) else ""
		_pose_armas.tempo = _t_golpe
		_pose_armas.postura = "correndo" if nome in ["andar", "correr", "atras", "lado"] else ("parada" if nome in ["parado", "pousar"] else "")
	_t_besta = maxf(0.0, _t_besta - delta)
	_mistura_escudo = move_toward(_mistura_escudo, 1.0 if _escudo_erguido else 0.0, delta * 7.0)
	if _pose_armas:
		_pose_armas.escudo = _mistura_escudo
	var com_besta := is_instance_valid(_besta)
	var alvo := 1.0 if livre and (mirando_arco or (com_besta and _t_besta > 0.0)) else 0.0
	_mistura = move_toward(_mistura, alvo, delta * 9.0) if livre else 0.0
	_solto = soltou
	_puxada = 1.0 if soltou else clampf(puxada, 0.0, 1.0)
	_arvore.set("parameters/mistura/blend_amount", _mistura)
	_pose.peso = 0.0 if com_besta else _mistura        # a besta usa a pose de apontar pura
	_pose.puxada = _puxada
	var na_mao := _mistura > 0.45 and not com_besta
	_arco.visible = na_mao and is_visible_in_tree()
	_arco_costas.visible = not na_mao and _arma_equipada == "arco" and not com_besta
	if not _arco.visible:
		_flecha.visible = false


## Rolamento pro lado do impulso ("direcao" vista pelo boneco, com -Z na frente).
func rolar(direcao: Vector3) -> void:
	direcao.y = 0.0
	if direcao.length() < 0.1:
		return
	cancelar_golpe()
	_giro.rotation.y = atan2(-direcao.x, -direcao.z)
	_t_rolar = 0.0
	estado = ""                    # recomeça mesmo se já estava rolando


func esconder(sim: bool) -> void:
	visible = not sim
	if sim:
		_arco.visible = false
		_flecha.visible = false
		for no: Variant in [_escudo, _besta]:
			if is_instance_valid(no):
				no.visible = false


func piscar(sim: bool) -> void:
	for m in _malhas:
		m.material_overlay = _vermelho if sim else null

