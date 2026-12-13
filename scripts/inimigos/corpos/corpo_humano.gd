class_name CorpoHumano
extends Lobo3D
## Inimigo humanoide: o mesmo esqueleto do herói (e as duas bibliotecas de animação),
## com roupa, tom de pele e arma próprios.

const BASE := "res://assets/3d/heroi/animacoes.glb"
const EXTRA := "res://assets/3d/heroi/animacoes2.glb"
const REPETE_AQUI := ["Idle", "Walk", "Jog_Fwd", "Sprint", "Sword_Idle", "Pistol_Aim_Neutral", "Pistol_Idle",
	"Spell_Simple_Idle", "u2/Slide", "u2/Idle_Rail_Call", "u2/Zombie_Idle"]
## Os nomes que a base de inimigo usa → clipes daqui.
const NOMES := {"Gallop": "Jog_Fwd", "Death": "Death01", "Idle_HitReact_Left": "Hit_Chest",
	"Idle_HitReact_Right": "Hit_Head", "Idle_2": "Idle", "Idle_2_HeadLow": "Idle", "Attack": "Sword_Attack"}

## Peças: [arquivo, {opções}] com "so"/"sem" (trechos do nome da malha) e "tinta".
var pecas: Array = []
var arma := ""                 # espada, adaga, adagas, arco, cajado, clava, espada_adaga
var altura := 1.0

var _esqueleto: Skeleton3D


func _ready() -> void:
	var base: Node3D = (load(BASE) as PackedScene).instantiate()
	base.rotation.y = PI
	base.scale = Vector3.ONE * altura
	add_child(base)
	_esqueleto = base.find_children("*", "Skeleton3D", true, false)[0]
	for m: MeshInstance3D in base.find_children("*", "MeshInstance3D", true, false):
		m.visible = false                      # o manequim das animações
	for peca: Array in pecas:
		_vestir(peca[0], peca[1])
	_armar()
	_tocador = base.find_children("*", "AnimationPlayer", true, false)[0]
	if not _tocador.has_animation_library("u2"):
		var extra: Node = (load(EXTRA) as PackedScene).instantiate()
		var outro: AnimationPlayer = extra.find_children("*", "AnimationPlayer", true, false)[0]
		_tocador.add_animation_library("u2", outro.get_animation_library(""))
		extra.free()
	for nome in REPETE_AQUI:
		if _tocador.has_animation(nome):
			_tocador.get_animation(nome).loop_mode = Animation.LOOP_LINEAR
	_brilho = Efeitos.material_brilho_do_corpo()
	tocar("Idle")
	_tocador.seek(randf() * 1.5)


func _vestir(arquivo: String, opcoes: Dictionary) -> void:
	var cena: Node = (load(arquivo) as PackedScene).instantiate()
	for m: MeshInstance3D in cena.find_children("*", "MeshInstance3D", true, false):
		var nome := String(m.name)
		var so: Array = opcoes.get("so", [])
		if not so.is_empty() and not so.any(func(t): return nome.contains(t)):
			continue
		if opcoes.get("sem", []).any(func(t): return nome.contains(t)):
			continue
		m.get_parent().remove_child(m)
		m.owner = null
		_esqueleto.add_child(m)
		m.skeleton = NodePath("..")
		m.visibility_range_end = 70.0
		if ["Eyes", "Hair", "Belt", "Bracer", "Pauldron", "Face", "Horns"].any(func(t): return nome.contains(t)):
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			m.visibility_range_end = 35.0
		# peças pintadas no Blender trazem a cor nos vértices (o Godot não liga isso sozinho)
		for s in m.mesh.get_surface_count():
			if m.mesh.surface_get_format(s) & Mesh.ARRAY_FORMAT_COLOR != 0:
				var pintada := m.get_active_material(s)
				if pintada is BaseMaterial3D:
					var cor_v := pintada.duplicate() as BaseMaterial3D
					cor_v.vertex_color_use_as_albedo = cor_v.albedo_texture == null      # com textura, a cor dos vértices não entra
					m.set_surface_override_material(s, cor_v)
		if opcoes.has("tinta"):
			for s in m.mesh.get_surface_count():
				var material := m.get_active_material(s)
				if material is BaseMaterial3D:
					var copia := material.duplicate() as BaseMaterial3D
					copia.albedo_color *= opcoes["tinta"]
					m.set_surface_override_material(s, copia)
		_malhas.append(m)
	cena.free()


func _prender(osso: String, no: Node3D, no_modelo: Transform3D) -> void:
	var preso := BoneAttachment3D.new()
	preso.bone_name = osso
	_esqueleto.add_child(preso)
	preso.add_child(no)
	no.transform = _esqueleto.get_bone_global_rest(_esqueleto.find_bone(osso)).affine_inverse() * no_modelo


func _na_mao(no: Node3D, esquerda := false) -> void:
	var osso := "hand_l" if esquerda else "hand_r"
	var mao := _esqueleto.get_bone_global_rest(_esqueleto.find_bone(osso)).origin
	var eixo := Vector3(0.30 if esquerda else -0.30, 0.0, 1.0).normalized()
	var pegada := Boneco3D.PEGADA * (Vector3(-1, 1, 1) if esquerda else Vector3.ONE)
	_prender(osso, no, Transform3D(Basis(Quaternion(Vector3.UP, eixo)), mao + pegada))


func _armar() -> void:
	match arma:
		"espada", "cajado", "adaga", "machado":
			_na_mao(ArmasIniciais.modelo(arma))
		"adagas":
			_na_mao(ArmasIniciais.modelo("adaga"))
			_na_mao(ArmasIniciais.modelo("adaga"), true)
		"espada_adaga":
			_na_mao(ArmasIniciais.modelo("espada"))
			_na_mao(ArmasIniciais.modelo("adaga"), true)
		"arco":
			_na_mao(_arco(), true)
		"clava":
			_na_mao(_clava())


func _arco() -> Node3D:
	var no := Node3D.new()
	var madeira := MundoBase.cor(Color("#5a3b22"))
	var anterior := Vector3(0, -0.62, 0)
	for i in range(1, 9):
		var y := lerpf(-0.62, 0.62, i / 8.0)
		var ponto := Vector3(0, y, 0.2 * (1.0 - pow(y / 0.62, 2.0)))
		var vara := MeshInstance3D.new()
		vara.mesh = MundoBase.cilindro_mesh(0.018, 0.018, anterior.distance_to(ponto), 5)
		vara.material_override = madeira
		vara.position = (anterior + ponto) * 0.5
		vara.quaternion = Quaternion(Vector3.UP, (ponto - anterior).normalized())
		no.add_child(vara)
		anterior = ponto
	var corda := MeshInstance3D.new()
	corda.mesh = MundoBase.cilindro_mesh(0.004, 0.004, 1.24, 3)
	corda.material_override = MundoBase.cor(Color("#ded8c6"))
	no.add_child(corda)
	return no


func _clava() -> Node3D:
	var no := Node3D.new()
	var tronco := MeshInstance3D.new()
	tronco.mesh = MundoBase.cilindro_mesh(0.15, 0.045, 0.95, 8)
	tronco.material_override = MundoBase.textura("madeira", 0.8, Color(0.75, 0.62, 0.5))
	tronco.position.y = 0.38
	no.add_child(tronco)
	var ferro := MundoBase.cor(Color("#3d4147"))
	for i in 10:
		var a := TAU * i / 10.0 + (i % 2) * 0.3
		var prego := MeshInstance3D.new()
		prego.mesh = MundoBase.cilindro_mesh(0.0, 0.035, 0.13, 4)
		prego.material_override = ferro
		prego.position = Vector3(cos(a) * 0.15, 0.55 + (i % 3) * 0.1, sin(a) * 0.15)
		prego.quaternion = Quaternion(Vector3.UP, Vector3(cos(a), 0, sin(a)))
		no.add_child(prego)
	return no


func clipe_real(nome: String) -> String:
	return NOMES.get(nome, nome)


func tocar(nome: String, ritmo := 1.0) -> void:
	var real: String = NOMES.get(nome, nome)
	if nome == "Idle" and arma in ["espada", "adaga", "adagas", "clava", "espada_adaga"]:
		real = "Sword_Idle"
	if real != _atual:
		_atual = real
		_tocador.play(real, 0.15)
	_tocador.speed_scale = ritmo


## Toca o clipe de um golpe desde o começo (ou a partir de "de" segundos).
func golpe(clipe: String, ritmo := 1.0, de := 0.0) -> void:
	_atual = clipe
	_tocador.stop(true)
	_tocador.play(clipe, 0.1)
	_tocador.speed_scale = ritmo
	if de > 0.0:
		_tocador.seek(de, true)
