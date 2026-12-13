class_name ModeloLobisomem
extends Lobo3D
## O corpo do lobisomem, montado com peças que o jogo já tem (Quaternius, CC0): o corpo humano
## das animações (então ele soca, corta, salta e conjura), com a cabeça e o rabo recortados do
## lobo, garras, juba e uma postura curvada.

const CORPO := "res://assets/3d/heroi/animacoes.glb"
const DO_MESHY := "res://assets/3d/inimigos/lobisomem/lobisomem.glb"      # prancha 03, gerado no Meshy e integrado ao esqueleto do herói
const PELO := Color(0.17, 0.14, 0.15)
const PELO_CLARO := Color(0.36, 0.31, 0.29)
const GARRA := Color(0.86, 0.82, 0.70)
## nomes que o código do lobo usa → animação do corpo humano
const TRADUCAO := {
	"Idle": "Idle", "Idle_2": "Spell_Simple_Idle", "Idle_2_HeadLow": "Crouch_Idle", "Walk": "Walk",
	"Gallop": "Sprint", "Gallop_Jump": "Roll", "Attack": "Punch_Cross", "Death": "Death01",
	"Idle_HitReact_Left": "Hit_Chest", "Idle_HitReact_Right": "Hit_Head",
}
const EM_CICLO := ["Idle", "Spell_Simple_Idle", "Crouch_Idle", "Walk", "Sprint"]

var _esqueleto: Skeleton3D


func _ready() -> void:
	var modelo: Node3D = (load(CORPO) as PackedScene).instantiate()
	modelo.scale = Vector3.ONE * Lobisomem.ALTURA_DO_CORPO
	modelo.rotation.y = PI
	add_child(modelo)
	_esqueleto = modelo.find_children("*", "Skeleton3D", true, false)[0]
	if ResourceLoader.exists(DO_MESHY):
		_vestir_do_meshy(modelo)
		return
	var pelo := _material(PELO)
	var pelo_claro := _material(PELO_CLARO)
	var couro := _material(Color.WHITE)
	couro.albedo_texture = _textura_de_pelo()
	couro.uv1_scale = Vector3(3.0, 3.0, 1.0)
	for m: MeshInstance3D in modelo.find_children("*", "MeshInstance3D", true, false):
		for sup in m.mesh.get_surface_count():
			m.set_surface_override_material(sup, couro)     # sem as juntas claras de manequim
		_malhas.append(m)
	_tocador = modelo.find_children("*", "AnimationPlayer", true, false)[0]
	for nome in EM_CICLO:
		_tocador.get_animation(nome).loop_mode = Animation.LOOP_LINEAR

	_cabeca_e_rabo(pelo, pelo_claro)
	_garras()
	_juba(pelo, pelo_claro)
	var postura := PoseCorcunda.new()
	_esqueleto.add_child(postura)

	_brilho = Efeitos.material_brilho_do_corpo()
	tocar("Idle")


## O corpo inteiro da prancha (Meshy) no lugar do manequim e das peças feitas por código; mantém a postura curvada e as animações do herói.
func _vestir_do_meshy(modelo: Node3D) -> void:
	for m: MeshInstance3D in modelo.find_children("*", "MeshInstance3D", true, false):
		m.visible = false
	var cena: Node = (load(DO_MESHY) as PackedScene).instantiate()
	for m: MeshInstance3D in cena.find_children("*", "MeshInstance3D", true, false):
		m.get_parent().remove_child(m)
		m.owner = null
		_esqueleto.add_child(m)
		m.skeleton = NodePath("..")
		m.visibility_range_end = 90.0
		_malhas.append(m)
	cena.free()
	_tocador = modelo.find_children("*", "AnimationPlayer", true, false)[0]
	for nome in EM_CICLO:
		_tocador.get_animation(nome).loop_mode = Animation.LOOP_LINEAR
	_esqueleto.add_child(PoseCorcunda.new())
	_brilho = Efeitos.material_brilho_do_corpo()
	tocar("Idle")


func clipe_real(nome: String) -> String:
	return TRADUCAO.get(nome, nome)


func tocar(nome: String, ritmo := 1.0) -> void:
	var clipe: String = TRADUCAO.get(nome, nome)
	if clipe != _atual:
		_atual = clipe
		_tocador.play(clipe, 0.12)
	_tocador.speed_scale = ritmo


## Começa o clipe do zero (para os golpes, que se repetem).
func golpe(clipe: String, ritmo := 1.0, _de := 0.0) -> void:
	_atual = clipe
	_tocador.stop()
	_tocador.play(clipe, 0.08)
	_tocador.speed_scale = ritmo


func pintar(_tom: Color) -> void:
	pass


## Riscos de pelo gerados por ruído, pra o corpo não ficar liso.
func _textura_de_pelo() -> Texture2D:
	var ruido := FastNoiseLite.new()
	ruido.seed = 7
	ruido.frequency = 0.09
	var img := Image.create(128, 128, false, Image.FORMAT_RGB8)
	for x in 128:
		for y in 128:
			var v := ruido.get_noise_2d(x * 3.2, y * 0.7) * 0.5 + 0.5
			img.set_pixel(x, y, PELO.darkened(0.45).lerp(PELO_CLARO, smoothstep(0.3, 0.8, v)))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


func _material(tom: Color, brilho := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = tom
	m.roughness = 0.95
	if brilho:
		m.emission_enabled = true
		m.emission = tom
		m.emission_energy_multiplier = 2.4
	else:
		# contorno de luz, pra silhueta escura não sumir na floresta
		m.rim_enabled = true
		m.rim = 0.35
		m.rim_tint = 0.4
	return m


## Prende uma peça num osso, informando onde ela fica com o corpo parado em T.
func _prender(osso: String, peca: Node3D, no_corpo: Transform3D) -> void:
	var apoio := BoneAttachment3D.new()
	apoio.bone_name = osso
	_esqueleto.add_child(apoio)
	apoio.add_child(peca)
	peca.transform = _esqueleto.get_bone_global_rest(_esqueleto.find_bone(osso)).affine_inverse() * no_corpo


func _repouso(osso: String) -> Vector3:
	return _esqueleto.get_bone_global_rest(_esqueleto.find_bone(osso)).origin


func _cabeca_e_rabo(pelo: Material, pelo_claro: Material) -> void:
	var lobo: Node3D = (load(Lobo3D.MODELO) as PackedScene).instantiate()
	var materiais := [pelo, pelo_claro, _material(Color(1.0, 0.72, 0.12), true), _material(Color(0.04, 0.03, 0.03))]
	var cabeca := _recortar(lobo, ["Head", "Neck3", "Ear"], materiais)
	var rabo := _recortar(lobo, ["Tail"], materiais)
	lobo.free()
	if cabeca:
		var caixa := cabeca.mesh.get_aabb()
		var escala := 0.52 / caixa.size.z          # comprimento do focinho à nuca
		var centro := caixa.get_center()
		var alvo := _repouso("Head") + Vector3(0, 0.09, 0.07)
		_prender("Head", cabeca, Transform3D(Basis().scaled(Vector3.ONE * escala), alvo - centro * escala))
		_malhas.append(cabeca)
	if rabo:
		var caixa := rabo.mesh.get_aabb()
		var escala := 0.62 / maxf(caixa.size.z, caixa.size.y)
		var base := Vector3(caixa.get_center().x, caixa.end.y, caixa.end.z)    # onde o rabo nasce
		var alvo := _repouso("pelvis") + Vector3(0, 0.02, -0.12)
		_prender("pelvis", rabo, Transform3D(Basis().scaled(Vector3.ONE * escala), alvo - base * escala))
		_malhas.append(rabo)


## Copia só os triângulos do lobo presos nos ossos pedidos, parados na pose de repouso.
func _recortar(lobo: Node3D, ossos: Array, materiais: Array) -> MeshInstance3D:
	var pele: MeshInstance3D = lobo.find_children("*", "MeshInstance3D", true, false)[0]
	var esqueleto: Skeleton3D = lobo.find_children("*", "Skeleton3D", true, false)[0]
	var skin := pele.skin
	var quero := {}
	var matriz := {}
	for i in skin.get_bind_count():
		var nome := skin.get_bind_name(i)
		var osso := esqueleto.find_bone(nome) if not nome.is_empty() else skin.get_bind_bone(i)
		if nome.is_empty():
			nome = esqueleto.get_bone_name(osso)
		for pedido: String in ossos:
			if String(nome).begins_with(pedido):
				quero[i] = true
		matriz[i] = esqueleto.get_bone_global_rest(osso) * skin.get_bind_pose(i)
	# o esqueleto pode estar girado ou escalado dentro da cena
	var acima := Transform3D.IDENTITY
	var no: Node = esqueleto
	while no != lobo:
		acima = (no as Node3D).transform * acima
		no = no.get_parent()
	var nova := ArrayMesh.new()
	for s in pele.mesh.get_surface_count():
		var dados := pele.mesh.surface_get_arrays(s)
		var pontos: PackedVector3Array = dados[Mesh.ARRAY_VERTEX]
		var normais: PackedVector3Array = dados[Mesh.ARRAY_NORMAL]
		var ligados: PackedInt32Array = dados[Mesh.ARRAY_BONES]
		var pesos: PackedFloat32Array = dados[Mesh.ARRAY_WEIGHTS]
		var indices: PackedInt32Array = dados[Mesh.ARRAY_INDEX]
		var por_ponto := ligados.size() / pontos.size()
		var dono := PackedInt32Array()
		dono.resize(pontos.size())
		for v in pontos.size():
			var melhor := 0
			for k in range(1, por_ponto):
				if pesos[v * por_ponto + k] > pesos[v * por_ponto + melhor]:
					melhor = k
			dono[v] = ligados[v * por_ponto + melhor]
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var quantos := 0
		for t in range(0, indices.size(), 3):
			if not (quero.has(dono[indices[t]]) and quero.has(dono[indices[t + 1]]) and quero.has(dono[indices[t + 2]])):
				continue
			for k in 3:
				var v := indices[t + k]
				var m: Transform3D = acima * matriz[dono[v]]
				st.set_normal((m.basis * normais[v]).normalized())
				st.add_vertex(m * pontos[v])
			quantos += 1
		if quantos > 0:
			st.set_material(materiais[mini(s, materiais.size() - 1)])
			st.commit(nova)
	if nova.get_surface_count() == 0:
		return null
	var peca := MeshInstance3D.new()
	peca.mesh = nova
	return peca


func _cone(raio: float, altura: float, material: Material) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = MundoBase.cilindro_mesh(0.0, raio, altura, 5)
	m.material_override = material
	return m


func _garras() -> void:
	var unha := _material(GARRA)
	for lado in ["l", "r"]:
		var para_fora := Vector3(1, 0, 0) if lado == "l" else Vector3(-1, 0, 0)
		for dedo in ["index", "middle", "ring", "pinky"]:
			var osso: String = "%s_03_%s" % [dedo, lado]
			var garra := _cone(0.017, 0.13, unha)
			var rumo := (para_fora + Vector3(0, -0.35, 0)).normalized()
			_prender(osso, garra, Transform3D(Basis(Quaternion(Vector3.UP, rumo)), _repouso(osso) + rumo * 0.075))
			_malhas.append(garra)


## Tufos de pelo nos ombros, na nuca e nos antebraços: é o que dá a silhueta de bicho.
func _juba(pelo: Material, pelo_claro: Material) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 33
	for grupo in [
		# osso, quantos, centro, espalhamento, rumo, comprimento
		["spine_03", 46, Vector3(0, 0.05, -0.07), Vector3(0.19, 0.12, 0.05), Vector3(0, 0.55, -1.0), 0.20],
		["neck_01", 26, Vector3(0, 0.0, -0.02), Vector3(0.09, 0.07, 0.07), Vector3(0, 0.35, -1.0), 0.17],
		["spine_02", 22, Vector3(0, 0.04, 0.09), Vector3(0.14, 0.10, 0.03), Vector3(0, -1.0, 0.45), 0.15],
		["pelvis", 18, Vector3(0, -0.02, -0.07), Vector3(0.13, 0.06, 0.05), Vector3(0, -1.0, -0.6), 0.14],
		["upperarm_l", 14, Vector3(0.12, 0.03, -0.02), Vector3(0.10, 0.03, 0.03), Vector3(0.45, 0.3, -1.0), 0.13],
		["upperarm_r", 14, Vector3(-0.12, 0.03, -0.02), Vector3(0.10, 0.03, 0.03), Vector3(-0.45, 0.3, -1.0), 0.13],
		["calf_l", 11, Vector3(0, -0.20, -0.04), Vector3(0.04, 0.14, 0.02), Vector3(0, -0.8, -1.0), 0.11],
		["calf_r", 11, Vector3(0, -0.20, -0.04), Vector3(0.04, 0.14, 0.02), Vector3(0, -0.8, -1.0), 0.11],
		["lowerarm_l", 9, Vector3(0.10, 0.0, -0.02), Vector3(0.09, 0.02, 0.02), Vector3(0.5, -0.2, -1.0), 0.11],
		["lowerarm_r", 9, Vector3(-0.10, 0.0, -0.02), Vector3(0.09, 0.02, 0.02), Vector3(-0.5, -0.2, -1.0), 0.11],
	]:
		var base := _repouso(grupo[0]) + (grupo[2] as Vector3)
		var folga: Vector3 = grupo[3]
		for i in grupo[1]:
			var ponto := base + Vector3(rng.randf_range(-folga.x, folga.x), rng.randf_range(-folga.y, folga.y), rng.randf_range(-folga.z, folga.z))
			var rumo: Vector3 = (grupo[4] as Vector3) + Vector3(rng.randf_range(-0.5, 0.5), rng.randf_range(-0.4, 0.4), 0)
			var comprimento: float = grupo[5] * rng.randf_range(0.7, 1.3)
			var tufo := _cone(0.03, comprimento, pelo if i % 3 else pelo_claro)
			rumo = rumo.normalized()
			_prender(grupo[0], tufo, Transform3D(Basis(Quaternion(Vector3.UP, rumo)), ponto + rumo * comprimento * 0.35))
			_malhas.append(tufo)
