class_name EfeitosMonstro
## Coisas que os golpes dos inimigos deixam no mundo: projétil, arremesso, zona no chão e armadilha.
## Guardam os próprios números: continuam valendo mesmo se quem lançou morrer.


## Acerta o jogador com os efeitos do golpe. Devolve false se ele esquivou.
## "golpe": {nome, quem, dano, efeito, fisico, de}.
static func ferir(jogador: Jogador, golpe: Dictionary, fracao := 1.0) -> bool:
	if not is_instance_valid(jogador) or jogador.morto or jogador.invulneravel:
		return false
	var quem: Node3D = golpe.get("quem") if is_instance_valid(golpe.get("quem")) else jogador
	jogador.marcar_agressor(quem, golpe["quem_nome"], golpe["nome"])
	var dano: float = golpe["dano"] * fracao
	if randf() < golpe.get("critico", 0.0):
		dano *= golpe.get("mult_critico", 1.5)
		Efeitos.numero(jogador.get_parent(), jogador.global_position + Vector3.UP * 2.3, "CRÍTICO!", Color("#ff6a4a"))
	jogador.receber_dano(dano, golpe.get("fisico", false))
	var efeito: Dictionary = golpe.get("efeito", {})
	if jogador.morto:
		return true
	if efeito.has("veneno"):
		jogador.sangrar(golpe["dano"] * efeito["veneno"], 3.0)
	if efeito.has("vulneravel"):
		jogador.vulneravel = maxf(jogador.vulneravel, efeito["vulneravel"])
	if efeito.has("lento"):
		jogador.lento = maxf(jogador.lento, efeito["lento"])
	if efeito.has("enraiza"):
		jogador.enraizado = maxf(jogador.enraizado, efeito["enraiza"])
	if efeito.has("cegueira"):
		jogador.cego = maxf(jogador.cego, efeito["cegueira"])
	if efeito.has("empurra") and golpe.has("de"):
		var para: Vector3 = jogador.global_position - golpe["de"]
		para.y = 0.0
		jogador.empurrar(para.normalized() * efeito["empurra"])
	return true


static func malha(pai: Node, mesh: Mesh, mat: Material, onde: Vector3) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(m)
	m.global_position = onde
	return m


static func disco(pai: Node, onde: Vector3, raio: float, cor: Color, alfa: float) -> MeshInstance3D:
	return malha(pai, MundoBase.cilindro_mesh(raio, raio, 0.03, 36), Efeitos.material_luz(cor, alfa), onde + Vector3.UP * 0.05)


static func anel(pai: Node, onde: Vector3, raio: float, cor: Color, alfa := 0.9) -> MeshInstance3D:
	var borda := Efeitos.anel(raio, 0.08, cor, alfa)
	pai.add_child(borda)
	borda.global_position = onde + Vector3.UP * 0.09
	return borda


## Cria o visual do que voa.
static func corpo_voador(tipo: String, cor: Color) -> Node3D:
	var no := Node3D.new()
	match tipo:
		"flecha", "flecha_fogo":
			var haste := MeshInstance3D.new()
			haste.mesh = MundoBase.cilindro_mesh(0.018, 0.018, 0.85, 4)
			haste.material_override = MundoBase.cor(Color("#7a5a30"))
			no.add_child(haste)
			var ponta := MeshInstance3D.new()
			ponta.mesh = MundoBase.cilindro_mesh(0.0, 0.05, 0.14, 4)
			ponta.material_override = MundoBase.cor(Color("#c9ced6"))
			ponta.position.y = 0.48
			no.add_child(ponta)
			if tipo == "flecha_fogo":
				var chama := Efeitos.particulas(Color("#ff8a2a"), 30, 0.1, 0.6, 0.11)
				chama.local_coords = false
				chama.position.y = 0.45
				no.add_child(chama)
		"pedra":
			var pedra := MeshInstance3D.new()
			pedra.mesh = Natureza.pedregulho(0)
			pedra.material_override = Natureza.material_rocha(0.2)
			pedra.scale = Vector3.ONE * 0.75
			no.add_child(pedra)
		_:                      # cristal, jato, bola: luz alongada
			var luz := MeshInstance3D.new()
			luz.mesh = MundoBase.cilindro_mesh(0.0, 0.2, 0.8 if tipo != "bola" else 0.35, 5)
			luz.material_override = Efeitos.material_luz(cor, 0.95)
			luz.position.y = 0.1
			no.add_child(luz)
			var base := MeshInstance3D.new()
			base.mesh = MundoBase.cilindro_mesh(0.2, 0.0, 0.3, 5)
			base.material_override = luz.material_override
			base.position.y = -0.4 if tipo != "bola" else -0.1
			no.add_child(base)
			var rastro := Efeitos.particulas(cor, 30, 0.14, 0.4, 0.09)
			rastro.local_coords = false
			rastro.lifetime = 0.35
			no.add_child(rastro)
	return no


## Voa em linha reta. Para no cenário ou no jogador.
class Projetil extends Node3D:
	var jogador: Jogador
	var golpe := {}
	var direcao := Vector3.FORWARD
	var velocidade := 24.0
	var alcance := 30.0
	var tipo := "flecha"
	var cor := Color.WHITE
	var _andou := 0.0

	func _ready() -> void:
		var corpo := EfeitosMonstro.corpo_voador(tipo, cor)
		add_child(corpo)
		quaternion = Quaternion(Vector3.UP, direcao.normalized())

	func _physics_process(delta: float) -> void:
		var de := global_position
		var passo := direcao * velocidade * delta
		var q := PhysicsRayQueryParameters3D.create(de, de + passo, Jogador.CAMADA_MUNDO | Jogador.CAMADA_VEGETACAO)
		var parede := get_world_3d().direct_space_state.intersect_ray(q)
		global_position = de + passo
		_andou += passo.length()
		if is_instance_valid(jogador):
			var corpo := jogador.global_position
			var perto := Geometry3D.get_closest_point_to_segment(corpo + Vector3.UP, de, global_position)
			if Vector2(perto.x - corpo.x, perto.z - corpo.z).length() < 0.55 and perto.y > corpo.y - 0.1 and perto.y < corpo.y + 1.9:
				if EfeitosMonstro.ferir(jogador, golpe):
					Efeitos.explosao(get_parent(), global_position, cor, 12, 2.4, false)
					queue_free()
					return
		if not parede.is_empty() or _andou >= alcance:
			Efeitos.explosao(get_parent(), global_position, cor, 8, 1.6, false)
			queue_free()


## Vai em arco até o ponto marcado e estoura numa área; pode deixar uma zona.
class Arremesso extends Node3D:
	var jogador: Jogador
	var golpe := {}
	var de := Vector3.ZERO
	var ate := Vector3.ZERO
	var voo := 0.8
	var raio := 2.0
	var tipo := "pedra"
	var cor := Color.WHITE
	var zona := {}                 # {dura, dano (fração)}
	var _t := 0.0
	var _corpo: Node3D
	var _borda: Node3D

	func _ready() -> void:
		_corpo = EfeitosMonstro.corpo_voador(tipo, cor)
		add_child(_corpo)
		global_position = de
		_borda = EfeitosMonstro.anel(get_parent(), ate, raio, cor)

	func _physics_process(delta: float) -> void:
		_t += delta
		var f := clampf(_t / voo, 0.0, 1.0)
		var antes := global_position
		global_position = de.lerp(ate, f) + Vector3.UP * sin(f * PI) * 3.2
		var rumo := global_position - antes
		if rumo.length() > 0.01:
			_corpo.quaternion = Quaternion(Vector3.UP, rumo.normalized())
		if tipo == "pedra":
			_corpo.rotation.x += delta * 9.0
		if f < 1.0:
			return
		var mundo := get_parent()
		Efeitos.onda(mundo, ate + Vector3.UP * 0.15, Vector3.UP, cor, raio, 0.4)
		Efeitos.explosao(mundo, ate + Vector3.UP * 0.5, cor, 28, 4.5, false)
		Som.no_mundo(mundo, "explosao", ate, -4.0)
		if is_instance_valid(jogador) and Vector2(jogador.global_position.x - ate.x, jogador.global_position.z - ate.z).length() < raio:
			EfeitosMonstro.ferir(jogador, golpe)
			jogador.tremer(0.07)
		if not zona.is_empty():
			var z := Zona.new()
			z.jogador = jogador
			z.golpe = golpe.duplicate()
			z.golpe["dano"] = golpe["dano"] / maxf(0.1, golpe.get("mult", 1.0)) * zona["dano"]
			z.raio = raio
			z.dura = zona["dura"]
			z.cor = cor
			z.position = ate
			mundo.add_child(z)
		_borda.queue_free()
		queue_free()


## Área que fica no chão machucando (fogo, veneno, fumaça, domo).
class Zona extends Node3D:
	var jogador: Jogador
	var golpe := {}
	var raio := 2.0
	var dura := 4.0
	var cor := Color.WHITE
	var visual := "chao"
	var _t := 0.0
	var _relogio := 0.35
	var _pecas: Array[GeometryInstance3D] = []

	func _ready() -> void:
		_pecas.append(EfeitosMonstro.disco(self, global_position, raio, cor, 0.34))
		_pecas.append(EfeitosMonstro.anel(self, global_position, raio, cor, 0.8))
		if visual == "domo":
			var esfera := SphereMesh.new()
			esfera.radius = raio
			esfera.height = raio * 1.5
			var casca := EfeitosMonstro.malha(self, esfera, Efeitos.material_luz(Color(cor, 1.0).darkened(0.6), 0.55), global_position)
			_pecas.append(casca)
		else:
			var particulas := Efeitos.particulas(cor, 40 if visual != "nuvem" else 110, raio * 0.8, 0.7, 0.14 if visual != "nuvem" else 0.24)
			particulas.gravity = Vector3(0, 1.4 if visual == "chao" else 0.3, 0)
			particulas.lifetime = 1.1
			particulas.position.y = 0.3 if visual == "chao" else 1.0
			add_child(particulas)

	func _physics_process(delta: float) -> void:
		_t += delta
		_relogio += delta
		for p in _pecas:
			p.transparency = clampf(_t - (dura - 0.8), 0.0, 1.0)
		if _relogio >= 0.5:
			_relogio = 0.0
			if is_instance_valid(jogador) and jogador.global_position.y < global_position.y + 1.5 \
					and Vector2(jogador.global_position.x - global_position.x, jogador.global_position.z - global_position.z).length() < raio:
				EfeitosMonstro.ferir(jogador, golpe)
		if _t >= dura:
			queue_free()


## Armadilha escondida: prende quem pisar.
class Armadilha extends Node3D:
	var jogador: Jogador
	var golpe := {}
	var _t := 0.0
	var _disparou := false
	var _dentes: Array[MeshInstance3D] = []

	func _ready() -> void:
		var ferro := MundoBase.cor(Color("#565c64"))
		var base := Efeitos.anel(0.55, 0.05, Color("#7d848d"), 0.9)
		base.position.y = 0.05
		add_child(base)
		for i in 10:
			var a := TAU * i / 10.0
			var dente := EfeitosMonstro.malha(self, MundoBase.cilindro_mesh(0.0, 0.05, 0.22, 4), ferro,
				global_position + Vector3(cos(a) * 0.5, 0.1, sin(a) * 0.5))
			_dentes.append(dente)

	func _physics_process(delta: float) -> void:
		_t += delta
		if not _disparou and _t > 0.8 and is_instance_valid(jogador) and jogador.global_position.y < global_position.y + 0.8 \
				and Vector2(jogador.global_position.x - global_position.x, jogador.global_position.z - global_position.z).length() < 0.75:
			if EfeitosMonstro.ferir(jogador, golpe):
				_disparou = true
				_t = 17.0
				Som.no_mundo(get_parent(), "mordida", global_position, 4.0)
				for dente in _dentes:                      # as mandíbulas fecham
					var meio := global_position + Vector3.UP * 0.55
					dente.create_tween().tween_property(dente, "global_position", dente.global_position.lerp(meio, 0.65), 0.08)
		if _t >= 20.0:
			queue_free()
