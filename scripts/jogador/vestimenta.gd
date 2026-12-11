class_name Vestimenta
## As peças equipadas aparecem no boneco: elmo ou capuz, peitoral, ombreiras, braçadeiras,
## capa e colar. Peças rígidas presas nos ossos; o detalhe usa a cor da raridade.


static func _material(cor: Color, metal := 0.0, aspereza := 0.85) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = cor
	m.metallic = metal
	m.roughness = aspereza
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


static func _base(peca: Dictionary) -> StandardMaterial3D:
	var nome: String = peca["nome"]
	for palavra in ["ferro", "aço", "malha", "Manoplas"]:
		if nome.contains(palavra):
			return _material(Color(0.5, 0.53, 0.58), 0.75, 0.4)
	return _material(Color(0.27, 0.17, 0.1))


static func _malha(mesh: Mesh, mat: Material, pos := Vector3.ZERO, escala := Vector3.ONE) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = mat
	m.position = pos
	m.scale = escala
	return m


static func _tubo(raio_cima: float, raio_baixo: float, altura: float) -> CylinderMesh:
	var c := MundoBase.cilindro_mesh(raio_cima, raio_baixo, altura, 14)
	c.cap_top = false
	c.cap_bottom = false
	return c


static func _aro(raio: float, grossura: float) -> TorusMesh:
	var t := TorusMesh.new()
	t.inner_radius = raio - grossura
	t.outer_radius = raio
	t.rings = 20
	t.ring_segments = 5
	return t


static func _prender(b: Boneco3D, osso: String, no: Node3D, onde: Vector3, lista: Array, giro := Basis.IDENTITY) -> void:
	lista.append(b._prender(osso, no, Transform3D(giro, onde)))


static func montar(b: Boneco3D, equipamento: Dictionary) -> Array:
	var criadas: Array = []
	var sk := b._esqueleto
	var em := func(osso: String) -> Vector3: return sk.get_bone_global_rest(sk.find_bone(osso)).origin
	for espaco in ["capacete", "colete", "luvas", "capa", "botas", "anel", "brinco", "escudo"]:
		if not equipamento.has(espaco):
			continue
		var peca: Dictionary = equipamento[espaco]
		match espaco:
			"capacete": _encaixar(b, peca, "Head", Vector3(0, 0.055, 0), criadas)
			"colete": _encaixar(b, peca, "spine_02", Vector3(0, 0.145, 0.035), criadas)
			"capa": _encaixar(b, peca, "spine_03", Vector3(0, 0.085, -0.075), criadas)
			"anel": _encaixar(b, peca, "hand_r", Vector3(-0.095, -0.005, 0.015), criadas)
			"escudo": _encaixar(b, peca, "hand_l", Vector3(0.045, 0, 0.105), criadas)
			"luvas", "botas", "brinco":
				for lado in ["l", "r"]:
					var sinal := 1.0 if lado == "l" else -1.0
					if espaco == "luvas":
						_encaixar(b, peca, "hand_" + lado, Vector3(sinal * 0.025, 0, 0), criadas)
					elif espaco == "botas":
						_encaixar(b, peca, "foot_" + lado, Vector3(0, -0.004, 0), criadas)
					else:
						_encaixar(b, peca, "Head", Vector3(sinal * 0.089, 0.035, 0.015), criadas)
	if equipamento.has("capacete") and not equipamento["capacete"].has("modelo"):
		var peca: Dictionary = equipamento["capacete"]
		var capuz: bool = (peca["nome"] as String).begins_with("Capuz") or (peca["nome"] as String).begins_with("Máscara")
		var no := Node3D.new()
		var cupula := SphereMesh.new()
		cupula.radius = 0.142
		cupula.height = 0.16
		cupula.is_hemisphere = true
		no.add_child(_malha(cupula, _material(Color(0.2, 0.25, 0.16)) if capuz else _base(peca), Vector3.ZERO, Vector3(1.0, 1.05, 1.1)))
		no.add_child(_malha(_aro(0.154, 0.022), _material(Itens.CORES[peca["raridade"]], 0.4, 0.5), Vector3(0, 0.006, 0), Vector3(1, 1, 1.1)))
		if capuz:      # pano caindo na nuca
			no.add_child(_malha(_tubo(0.125, 0.16, 0.17), _material(Color(0.2, 0.25, 0.16)), Vector3(0, -0.07, -0.05), Vector3(1.05, 1, 0.8)))
		_prender(b, "Head", no, em.call("Head") + Vector3(0, 0.108, 0.006), criadas)
	if equipamento.has("colete") and not equipamento["colete"].has("modelo"):
		var peca: Dictionary = equipamento["colete"]
		var no := Node3D.new()
		no.add_child(_malha(_tubo(0.185, 0.15, 0.34), _base(peca), Vector3.ZERO, Vector3(1.08, 1, 0.82)))
		no.add_child(_malha(_aro(0.158, 0.024), _material(Itens.CORES[peca["raridade"]], 0.4, 0.5), Vector3(0, -0.17, 0), Vector3(1.08, 1, 0.82)))
		no.add_child(_malha(MundoBase.cilindro_mesh(0.032, 0.032, 0.015, 8), _material(Itens.CORES[peca["raridade"]], 0.5, 0.4), Vector3(0, 0.07, 0.15)))
		no.get_child(2).rotation.x = PI / 2.0
		_prender(b, "spine_02", no, em.call("spine_02") + Vector3(0, 0.12, 0.012), criadas)
		for lado in ["l", "r"]:
			var ombro := SphereMesh.new()
			ombro.radius = 0.095
			ombro.height = 0.09
			ombro.is_hemisphere = true
			var sinal := 1.0 if lado == "l" else -1.0
			_prender(b, "upperarm_" + lado, _malha(ombro, _base(peca)), em.call("upperarm_" + lado) + Vector3(sinal * 0.04, 0.035, 0), criadas, Basis(Vector3.BACK, -sinal * 0.45))
	if equipamento.has("luvas") and not equipamento["luvas"].has("modelo"):
		var peca: Dictionary = equipamento["luvas"]
		for lado in ["l", "r"]:
			var de: Vector3 = em.call("lowerarm_" + lado)
			var ate: Vector3 = em.call("hand_" + lado)
			var no := Node3D.new()
			no.add_child(_malha(_tubo(0.047, 0.062, 0.17), _base(peca)))
			no.add_child(_malha(_aro(0.062, 0.014), _material(Itens.CORES[peca["raridade"]], 0.4, 0.5), Vector3(0, -0.07, 0)))
			_prender(b, "lowerarm_" + lado, no, de.lerp(ate, 0.62), criadas, Basis(Quaternion(Vector3.UP, (ate - de).normalized())))
	if equipamento.has("capa") and not equipamento["capa"].has("modelo"):
		var peca: Dictionary = equipamento["capa"]
		var pano := SurfaceTool.new()
		pano.begin(Mesh.PRIMITIVE_TRIANGLES)
		var ponto := func(i: int, j: int) -> Vector3:
			var f := j / 7.0
			var x := (i / 6.0 - 0.5) * lerpf(0.36, 0.66, f)
			return Vector3(x, -f * 0.98, -0.02 - f * 0.07 - sin(i * 2.1) * 0.03 * f + x * x * 0.35)
		for i in 6:
			for j in 7:
				for v in [ponto.call(i, j), ponto.call(i + 1, j), ponto.call(i + 1, j + 1), ponto.call(i, j), ponto.call(i + 1, j + 1), ponto.call(i, j + 1)]:
					pano.add_vertex(v)
		pano.generate_normals()
		var no := Node3D.new()
		var cor: Color = (Itens.CORES[peca["raridade"]] as Color).darkened(0.55)
		no.add_child(_malha(pano.commit(), _material(cor)))
		_prender(b, "spine_03", no, em.call("spine_03") + Vector3(0, 0.17, -0.12), criadas)
	if equipamento.has("acessorio"):
		var peca: Dictionary = equipamento["acessorio"]
		var conta := SphereMesh.new()
		conta.radius = 0.026
		conta.height = 0.052
		_prender(b, "spine_03", _malha(conta, _material(Itens.CORES[peca["raridade"]], 0.6, 0.3)), em.call("spine_03") + Vector3(0, 0.09, 0.185), criadas)
	return criadas


static func _encaixar(b: Boneco3D, peca: Dictionary, osso: String, deslocamento: Vector3, lista: Array) -> void:
	var sk := b._esqueleto
	var indice := sk.find_bone(osso)
	if indice < 0:
		return
	var modelo := Forja.modelo(peca)
	if modelo == null:
		return
	var encaixe := Node3D.new()
	encaixe.name = "Forja_" + peca["id"]
	encaixe.add_child(modelo)
	_prender(b, osso, encaixe, sk.get_bone_global_rest(indice).origin + deslocamento, lista)
