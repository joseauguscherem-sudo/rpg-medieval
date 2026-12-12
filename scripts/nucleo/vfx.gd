class_name Vfx
## Efeitos prontos de Godot (impactos, golpes, magias). Pacotes grátis CC0 do Binbun3D em
## assets/BinbunVFX e assets/BinbunVFX_Vol2 (licença em assets/3d/LICENCAS.txt).
## Um efeito é uma cena que se toca sozinha: "unico" toca uma vez e some; "aberto" fica ligado
## até alguém chamar Vfx.fechar (projétil, área, escudo).

const V2 := "res://assets/BinbunVFX_Vol2/"
const V1 := "res://assets/BinbunVFX/magic_projectiles/effects/"

## nome → [cena, tipo, duração (s)]
const CENAS := {
	# impactos (quando algo é atingido)
	"impacto": [V2 + "StylizedHitFX/effects/impact/vfx_impact_01.tscn", "unico", 1.2],
	"impacto2": [V2 + "StylizedHitFX/effects/impact/vfx_impact_02.tscn", "unico", 1.2],
	"golpe": [V2 + "StylizedHitFX/effects/hit/vfx_hit_01.tscn", "unico", 1.0],
	"golpe2": [V2 + "StylizedHitFX/effects/hit/vfx_hit_02.tscn", "unico", 1.0],
	"explosao": [V2 + "StylizedHitFX/effects/big_impact/vfx_big_impact_01.tscn", "unico", 1.6],
	"explosao2": [V2 + "StylizedHitFX/effects/big_impact/vfx_big_impact_02.tscn", "unico", 1.6],
	# golpes de arma
	"corte": [V2 + "BattleFX/effects/slash/vfx_blank_slash.tscn", "aberto", 0.6],
	"giro": [V2 + "BattleFX/effects/swing/vfx_blank_swing.tscn", "unico", 1.0],
	"garra": [V2 + "BattleFX/effects/claw/vfx_blank_claw.tscn", "unico", 1.0],
	"investida": [V2 + "BattleFX/effects/charge/vfx_blank_charge.tscn", "unico", 1.2],
	"escudo": [V2 + "BattleFX/effects/shield/vfx_blank_shield_01.tscn", "aberto", 3.0],
	# magias
	"fogo_conjurar": [V2 + "ElementalMagicFX/effects/cast/vfx_fire_cast_01.tscn", "unico", 1.2],
	"fogo_bola": [V2 + "ElementalMagicFX/effects/projectile/vfx_fire_projectile_01.tscn", "aberto", 1.0],
	"fogo_area": [V2 + "ElementalMagicFX/effects/area/vfx_fire_area_01.tscn", "aberto", 3.0],
	"sombra_bola": [V2 + "DarkMagicFX/effects/ball/vfx_ball_evil_01.tscn", "aberto", 1.5],
	"sombra_flecha": [V2 + "DarkMagicFX/effects/projectile/vfx_evil_projectile_01.tscn", "aberto", 1.0],
	"sombra_area": [V2 + "DarkMagicFX/effects/area/vfx_evil_area_01.tscn", "aberto", 3.0],
	"raio_bola": [V2 + "ElectricFX/effects/ball/vfx_ball_lightning_01.tscn", "aberto", 1.5],
	"raio": [V2 + "ElectricFX/effects/zap/vfx_zap_lightning_01.tscn", "unico", 1.0],
	"estilhaco": [V2 + "StatusFX/effects/status/vfx_status_shatter.tscn", "aberto", 1.0],
	"orbe1": [V1 + "mprojectile_basic/mprojectile_basic_vfx_01.tscn", "aberto", 1.0],
	"orbe2": [V1 + "mprojectile_basic/mprojectile_basic_vfx_02.tscn", "aberto", 1.0],
	"orbe3": [V1 + "mprojectile_basic/mprojectile_basic_vfx_03.tscn", "aberto", 1.0],
	"orbe4": [V1 + "mprojectile_basic/mprojectile_basic_vfx_04.tscn", "aberto", 1.0],
	"lanca1": [V1 + "mprojectile_javelin/mprojectile_javelin_vfx_01.tscn", "aberto", 1.0],
	"lanca2": [V1 + "mprojectile_javelin/mprojectile_javelin_vfx_02.tscn", "aberto", 1.0],
	"lanca3": [V1 + "mprojectile_javelin/mprojectile_javelin_vfx_03.tscn", "aberto", 1.0],
	"lanca4": [V1 + "mprojectile_javelin/mprojectile_javelin_vfx_04.tscn", "aberto", 1.0],
	"onda1": [V1 + "mprojectile_wave/mprojectile_wave_vfx_01.tscn", "aberto", 1.0],
	"onda2": [V1 + "mprojectile_wave/mprojectile_wave_vfx_02.tscn", "aberto", 1.0],
	"onda3": [V1 + "mprojectile_wave/mprojectile_wave_vfx_03.tscn", "aberto", 1.0],
	"onda4": [V1 + "mprojectile_wave/mprojectile_wave_vfx_04.tscn", "aberto", 1.0],
}

## Efeitos que estouram pra branco quando pintados: o brilho (emission) padrão deles é 2; pintado, usa este valor.
const BRILHO_PINTADO := {"corte": 1.0, "giro": 1.0, "garra": 1.0, "investida": 1.0}

const MAXIMO_LIGADOS := 10          # com muita luta junta, os efeitos extras não aparecem (segura o desempenho)

static var _cenas := {}
static var _ligados := 0


static func existe(nome: String) -> bool:
	return CENAS.has(nome)


## Faísca e clarão no ponto onde algo foi atingido. Cresce com o dano; o golpe forte usa o impacto maior.
## "cor" pinta o efeito (magia); sem cor, fica no laranja do efeito.
static func acerto(pai: Node, onde: Vector3, dano: float, cor := Color(0, 0, 0, 0)) -> void:
	var forte := dano >= 30.0
	tocar(pai, "impacto2" if forte else "golpe", onde, cor, clampf(0.45 + dano / 60.0, 0.5, 1.2))


## Toca o efeito em "onde" (mundo). "cor" (se tiver alfa > 0) pinta o efeito; "escala" aumenta ou diminui.
## Efeitos "unico" somem sozinhos; os "aberto" fecham e somem depois de "duracao" (padrão: o da tabela).
static func tocar(pai: Node, nome: String, onde: Vector3, cor := Color(0, 0, 0, 0), escala := 1.0, duracao := -1.0, rumo := Vector3.ZERO, rolagem := 0.0) -> Node3D:
	if _ligados >= MAXIMO_LIGADOS:
		return null
	var no := _criar(nome, cor, escala)
	if no == null or not pai.is_inside_tree():
		if no != null:
			no.free()
		return null
	pai.add_child(no)
	no.global_position = onde
	if rumo.length() > 0.05:            # a frente do efeito aponta pra "rumo" (golpe de arma, rajada)
		no.look_at(onde + rumo, Vector3.RIGHT if absf(rumo.normalized().y) > 0.97 else Vector3.UP)
	if rolagem != 0.0:                  # gira em volta da frente: o corte deitado vira corte na diagonal
		no.rotate_object_local(Vector3(0, 0, -1), rolagem)
	_ligar(no, CENAS[nome][1])
	_ligados += 1
	var tempo: float = duracao if duracao > 0.0 else CENAS[nome][2]
	pai.get_tree().create_timer(tempo + 0.5).timeout.connect(_encerrar.bind(no))
	return no


## Põe o efeito dentro de outro nó (o projétil, o personagem) e deixa ligado. Quem chamou fecha com Vfx.fechar.
static func anexar(em: Node3D, nome: String, deslocamento := Vector3.ZERO, cor := Color(0, 0, 0, 0), escala := 1.0) -> Node3D:
	var no := _criar(nome, cor, escala)
	if no == null:
		return null
	em.add_child(no)
	no.position = deslocamento
	_ligar(no, CENAS[nome][1])
	return no


## Um efeito que anda de "de" até "ate" em "tempo" segundos (magia que sai da mão). A frente do efeito aponta pro destino.
static func viajar(pai: Node, nome: String, de: Vector3, ate: Vector3, tempo: float, cor := Color(0, 0, 0, 0), escala := 1.0) -> void:
	if _ligados >= MAXIMO_LIGADOS or not pai.is_inside_tree():
		return
	var corpo := Node3D.new()
	pai.add_child(corpo)
	corpo.global_position = de
	var rumo := ate - de
	if rumo.length() > 0.05:
		corpo.look_at(ate, Vector3.RIGHT if absf(rumo.normalized().y) > 0.97 else Vector3.UP)
	var fx := anexar(corpo, nome, Vector3.ZERO, cor, escala)
	if fx == null:
		corpo.queue_free()
		return
	_ligados += 1
	var t := corpo.create_tween()
	t.tween_property(corpo, "global_position", ate, tempo)
	t.tween_callback(func() -> void:
		if is_instance_valid(fx) and fx.has_method("close"):
			fx.call("close"))
	pai.get_tree().create_timer(tempo + 0.7).timeout.connect(_encerrar.bind(corpo))


## Desliga um efeito "aberto" com a animação de saída e some.
static func fechar(no: Node3D, atraso := 0.6) -> void:
	if not is_instance_valid(no) or not no.is_inside_tree():
		return
	if no.has_method("close"):
		no.call("close")
	elif no.has_method("stop"):
		no.call("stop")
	no.get_tree().create_timer(atraso).timeout.connect(_encerrar.bind(no))


static func _criar(nome: String, cor: Color, escala: float) -> Node3D:
	if not CENAS.has(nome):
		return null
	var caminho: String = CENAS[nome][0]
	if not _cenas.has(caminho):
		_cenas[caminho] = load(caminho) if ResourceLoader.exists(caminho) else null
	var cena: PackedScene = _cenas[caminho]
	if cena == null:
		return null
	var no: Node3D = cena.instantiate()
	# os materiais da cena são compartilhados entre todas as cópias: sem isto, pintar um efeito pintava todos
	for filho in no.get_children():
		if (filho is GeometryInstance3D) and filho.material_override is ShaderMaterial:
			filho.material_override = filho.material_override.duplicate()
	if "autoplay" in no:
		no.autoplay = false           # quem toca somos nós, na hora certa
	if "one_shot" in no:
		no.one_shot = true
	no.scale = Vector3.ONE * escala
	if cor.a > 0.0:
		_pintar(no, cor)
		if BRILHO_PINTADO.has(nome) and "emission" in no:
			no.emission = BRILHO_PINTADO[nome]
	return no


static func _ligar(no: Node3D, tipo: String) -> void:
	if tipo == "aberto" and no.has_method("open"):
		no.call("open")
	elif no.has_method("play"):
		no.call("play")


static func _pintar(no: Node3D, cor: Color) -> void:
	if "primary_color" in no:
		no.primary_color = cor
	if "secondary_color" in no:
		no.secondary_color = cor.lerp(Color(1, 1, 1), 0.35)
	if "tertiary_color" in no:
		no.tertiary_color = cor.darkened(0.7)
	if "light_color" in no:
		no.light_color = cor


static func _encerrar(no: Node) -> void:
	if is_instance_valid(no) and not no.is_queued_for_deletion():
		_ligados = maxi(0, _ligados - 1)
		no.queue_free()
