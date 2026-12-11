class_name ArmasIniciais
## Dados das armas emprestadas pelo armeiro. O arco usa o combate original.
const IDS := ["espada", "adaga", "arco", "cajado"]
const DADOS := {
	"espada": ["Espada", "Corte amplo · guarda e contra-ataque", "Giro", "Golpe pesado", "Guarda", "Ruptura", "Investida"],
	"adaga": ["Adaga", "Golpes rápidos · veneno e evasão", "Emboscada sombria", "Corte envenenado", "Leque de lâminas", "Clones das sombras", "Salto sombrio"],
	"arco": ["Arco", "Ataque à distância · mira e controle", "Flecha que prende", "Flecha carregada", "Veneno", "Chuva de flechas", "Rolamento / pulo duplo"],
	"cajado": ["Cajado", "Magia à distância · gelo e área", "Prisão de gelo", "Orbe de fogo", "Redemoinho", "Tempestade arcana", "Nuvem de vento"],
}

## Q, E, F, R, Shift. Nome, descrição e arte usam a mesma ordem.
const DESCRICOES := {
	"espada": ["Corta os inimigos ao teu redor.", "Golpe frontal pesado que empurra com o impacto.",
		"Reduz o próximo dano e responde com um corte.", "Rompe o chão à frente e empurra quem for atingido.", "Investe para a frente com a espada. Tem alcance curto."],
	"adaga": ["Teleporta para o flanco do alvo e corta com alta chance de crítico.", "Aplica veneno que causa dano ao longo do tempo.",
		"Lança lâminas em leque à frente.", "Três cópias tuas (quatro no nível 10) caçam os inimigos por 16 s.", "Mira em uma superfície a até 30 m e clica para teleportar."],
	"cajado": ["Prende no gelo os inimigos na área marcada pelo impacto.", "Dispara uma esfera de fogo que explode no primeiro impacto.",
		"Um redemoinho no ponto mirado puxa os inimigos pro meio e machuca.", "Invoca uma descarga arcana em área no ponto mirado.", "Sobe numa nuvem por até 90 s. Espaço sobe; Shift desce (segura até pousar). Atacar do alto a carrega: mais dano, por 14 s."],
	"arco": ["Prende os inimigos perto do impacto.", "Segura para carregar. Solta para disparar.", "Marca uma área de veneno com o mouse.",
		"Marca uma área para a chuva de flechas.", "Rola no chão. No ar, dá um segundo pulo antes de aterrissar."],
}
const ATLAS := preload("res://assets/interface/habilidades.svg")

static var _icones := {}

static func icone(id: String, indice: int) -> AtlasTexture:
	var chave := Vector2i(indice, ["espada", "adaga", "cajado", "glacial"].find(id))
	if not _icones.has(chave):
		var recorte := AtlasTexture.new()
		recorte.atlas = ATLAS
		recorte.region = Rect2(Vector2(chave) * 64.0, Vector2.ONE * 64.0)
		recorte.filter_clip = true
		_icones[chave] = recorte
	return _icones[chave]


static func classe(id: String) -> ClassData:
	if id == "arco":
		return preload("res://data/classes/arqueiro.tres")
	var dados := ClassData.new()
	dados.nome = DADOS[id][0]
	dados.descricao = DADOS[id][1]
	dados.dash_nome = DADOS[id][6]
	match id:
		"espada":
			dados.vida = 8
			dados.vigor = 7
			dados.dash_velocidade = 12.0
			dados.dash_invulneravel = false
			dados.dash_cor = Color("#ecb36e")
		"adaga":
			dados.vida = 5
			dados.velocidade = 8
			dados.vigor = 8
			dados.dash_duracao = 0.17
			dados.dash_custo = 12.0
			dados.dash_cor = Color("#ba83cf")
		"cajado":
			dados.vida = 5
			dados.visao = 9
			dados.vigor = 6
			dados.dash_velocidade = 23.0
			dados.dash_duracao = 0.15
			dados.dash_para_tras_parado = true
			dados.dash_cor = Color("#81c9f3")
	return dados

static var _modelos := {}

static func modelo(id: String) -> Node3D:
	# se o arquivo do cajado existir, ele vale no lugar do modelo feito por código
	var arquivo := "res://assets/3d/cajados/%s.glb" % id
	if ResourceLoader.exists(arquivo):
		return (load(arquivo) as PackedScene).instantiate()
	if not _modelos.has(id):
		var raiz := Node3D.new()
		_modelar(id, raiz)
		for filho in raiz.get_children():
			filho.owner = raiz
		var modelo_salvo := PackedScene.new()
		modelo_salvo.pack(raiz)
		raiz.free()
		_modelos[id] = modelo_salvo
	return _modelos[id].instantiate()


static func _modelar(id: String, no: Node3D) -> void:
	var bronze := _material(Color("#b48548"), 0.68, 0.35)
	var aco := _material(Color("#b2c2ce"), 0.77, 0.31)
	var fio := _material(Color("#dfebf2"), 0.56, 0.26)
	var couro := _material(Color("#392318"), 0.0, 0.93)
	if id in ["espada", "adaga"]:
		var longa := id == "espada"
		var cabo := 0.21 if longa else 0.11
		_peca(no, MundoBase.cilindro_mesh(0.035, 0.032, cabo, 8), Vector3(0, -0.022, 0), couro)
		for i in (5 if longa else 3):
			_peca(no, MundoBase.cilindro_mesh(0.037, 0.036, 0.010, 8), Vector3(0, -cabo * 0.52 + i * 0.026, 0), bronze)
		_peca(no, MundoBase.cilindro_mesh(0.043, 0.029, 0.037, 8), Vector3(0, -cabo * 0.70, 0), bronze)
		var largura := 0.34 if longa else 0.15
		_peca(no, MundoBase.caixa_mesh(Vector3(largura, 0.042, 0.074)), Vector3(0, 0.073, 0), bronze)
		_lamina(no, longa, aco, fio)
	elif id == "geada":
		var cabo := _material(Color("#2c4a63"), 0.35, 0.5)
		_peca(no, MundoBase.cilindro_mesh(0.03, 0.025, 0.95, 8), Vector3(0, -0.1, 0), cabo)
		for y in [-0.5, -0.08, 0.08, 0.34]:
			_peca(no, MundoBase.cilindro_mesh(0.042, 0.042, 0.025, 8), Vector3(0, y, 0), aco)
		var gelo := Efeitos.material_luz(Color("#a8ecff"), 0.9)
		_peca(no, MundoBase.cilindro_mesh(0.0, 0.075, 0.3, 5), Vector3(0, 0.55, 0), gelo)
		_peca(no, MundoBase.cilindro_mesh(0.075, 0.0, 0.1, 5), Vector3(0, 0.35, 0), gelo)
		for lado in [-1.0, 1.0]:
			var ponta := _peca(no, MundoBase.cilindro_mesh(0.0, 0.035, 0.19, 5), Vector3(lado * 0.085, 0.46, 0), gelo)
			ponta.rotation.z = -lado * 0.6
	elif id == "cajado":
		var madeira := _material(Color("#503121"), 0.0, 0.76)
		_peca(no, MundoBase.cilindro_mesh(0.032, 0.027, 0.91, 9), Vector3(0, -0.11, 0), madeira)
		_peca(no, MundoBase.cilindro_mesh(0.039, 0.039, 0.17, 8), Vector3.ZERO, couro)
		for y in [-0.50, -0.074, 0.076, 0.29, 0.345]:
			_peca(no, MundoBase.cilindro_mesh(0.042, 0.042, 0.023, 9), Vector3(0, y, 0), bronze)
		var pedra := MundoBase.cor(Color("#54d5f2"), true)
		_peca(no, MundoBase.cilindro_mesh(0.0, 0.084, 0.16, 6), Vector3(0, 0.47, 0), pedra)
		_peca(no, MundoBase.cilindro_mesh(0.084, 0.0, 0.10, 6), Vector3(0, 0.34, 0), pedra)
		var arco := TorusMesh.new()
		arco.inner_radius = 0.082
		arco.outer_radius = 0.106
		arco.rings = 14
		arco.ring_segments = 6
		_peca(no, arco, Vector3(0, 0.418, 0), bronze).rotation.z = 0.46


static func _lamina(no: Node3D, longa: bool, aco: Material, fio: Material) -> void:
	var alturas := [0.095, 0.20, 0.92, 1.14] if longa else [0.09, 0.14, 0.305, 0.39]
	var larguras := [0.084, 0.076, 0.044, 0.0] if longa else [0.048, 0.052, 0.032, 0.0]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cores := [aco.albedo_color, fio.albedo_color, aco.albedo_color.darkened(0.31), fio.albedo_color.darkened(0.18)]
	for n in alturas.size() - 1:
		var inicio := _perfil(alturas[n], larguras[n], 0.018 if longa else 0.012)
		var fim := _perfil(alturas[n + 1], larguras[n + 1], 0.0 if n == 2 else (0.018 if longa else 0.012))
		for lado in 4:
			var seguinte := (lado + 1) % 4
			st.set_color(cores[lado])
			for ponto: Vector3 in [inicio[lado], inicio[seguinte], fim[seguinte], inicio[lado], fim[seguinte], fim[lado]]:
				st.add_vertex(ponto)
	st.generate_normals()
	var mat := _material(Color.WHITE, 0.68, 0.31)
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_peca(no, st.commit(), Vector3.ZERO, mat)


static func _perfil(y: float, largura: float, espessura: float) -> Array[Vector3]:
	return [Vector3(-largura, y, 0), Vector3(0, y, espessura), Vector3(largura, y, 0), Vector3(0, y, -espessura)]


static func _material(tinta: Color, metal: float, textura: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = tinta
	material.metallic = metal
	material.roughness = textura
	return material


static func _peca(pai: Node3D, mesh: Mesh, onde: Vector3, mat: Material) -> MeshInstance3D:
	var no := MeshInstance3D.new()
	no.mesh = mesh
	no.material_override = mat
	no.position = onde
	pai.add_child(no)
	return no
