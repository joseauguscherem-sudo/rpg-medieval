class_name CorpoCriatura
extends Lobo3D
## Criatura com modelo e animações próprias (sapo, árvore, dragão).

var arquivo := ""
var altura := 1.0
var giro := PI                        # os modelos olham pra +Z; o jogo, pra -Z
## Cor por nome de material (os dragões são o mesmo modelo pintado).
var cores := {}
var tinta := Color.WHITE              # multiplica a cor de tudo
var textura := ""                     # quando o modelo vem sem a textura ligada
var normal := ""
## Nome genérico ("Idle", "Walk", "Death"...) → clipe deste modelo.
var clipes := {}
## Clipes que ficam repetindo.
var repete: Array = []


func _ready() -> void:
	var modelo: Node3D = (load(arquivo) as PackedScene).instantiate()
	modelo.rotation.y = giro
	modelo.scale = Vector3.ONE * altura
	add_child(modelo)
	for m: MeshInstance3D in modelo.find_children("*", "MeshInstance3D", true, false):
		m.visibility_range_end = 110.0 if altura < 2.5 else 320.0
		_malhas.append(m)
		for s in m.mesh.get_surface_count():
			var material := m.mesh.surface_get_material(s)
			var copia: BaseMaterial3D = material.duplicate() if material is BaseMaterial3D else StandardMaterial3D.new()
			if not textura.is_empty():
				copia.albedo_texture = load(textura)
				copia.albedo_color = Color.WHITE
				if not normal.is_empty():
					copia.normal_enabled = true
					copia.normal_texture = load(normal)
			# modelos pintados no Blender (javali etc.) trazem a cor nos vértices
			if m.mesh.surface_get_format(s) & Mesh.ARRAY_FORMAT_COLOR != 0:
				copia.vertex_color_use_as_albedo = copia.albedo_texture == null      # com textura, a cor dos vértices não entra
			if material and cores.has(material.resource_name):
				copia.albedo_color = cores[material.resource_name]
			copia.albedo_color *= tinta
			m.set_surface_override_material(s, copia)
	_tocador = modelo.find_children("*", "AnimationPlayer", true, false)[0]
	for nome in repete:
		var completo := _completo(nome)
		if not completo.is_empty():
			_tocador.get_animation(completo).loop_mode = Animation.LOOP_LINEAR
	_brilho = Efeitos.material_brilho_do_corpo()
	tocar("Idle")
	_tocador.seek(randf() * 1.5)


## Os clipes vêm com prefixo do esqueleto ("FrogArmature|Frog_Idle"); acha pelo final.
func _completo(nome: String) -> String:
	for anim in _tocador.get_animation_list():
		if anim == nome or anim.ends_with("|" + nome):
			return anim
	return ""


func _escolher(nome: String) -> String:
	var real := _completo(clipes.get(nome, nome))
	if real.is_empty():
		real = _completo(clipes.get("Idle", "Idle"))
	return real


func clipe_real(nome: String) -> String:
	return _escolher(nome)


func tocar(nome: String, ritmo := 1.0) -> void:
	var real := _escolher(nome)
	if real != _atual:
		_atual = real
		_tocador.play(real, 0.2)
	_tocador.speed_scale = ritmo


func golpe(clipe: String, ritmo := 1.0, de := 0.0) -> void:
	var real := _escolher(clipe)
	_atual = real
	_tocador.stop(true)
	_tocador.play(real, 0.12)
	_tocador.speed_scale = ritmo
	if de > 0.0:
		_tocador.seek(de, true)
