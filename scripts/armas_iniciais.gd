class_name ArmasIniciais
## Dados das armas emprestadas pelo armeiro. O arco usa o combate original.
const IDS := ["espada", "adaga", "arco", "cajado"]
const DADOS := {
	"espada": ["Espada", "Corte amplo · guarda e contra-ataque", "Giro", "Golpe pesado", "Guarda", "Ruptura", "Avanço"],
	"adaga": ["Adaga", "Golpes rápidos · veneno e evasão", "Passo sombrio", "Corte envenenado", "Leque de lâminas", "Dança de lâminas", "Esquiva curta"],
	"arco": ["Arco", "Ataque à distância · mira e controle", "Flecha que prende", "Flecha carregada", "Veneno", "Chuva de flechas", "Salto das folhas"],
	"cajado": ["Cajado", "Magia à distância · gelo e área", "Prisão de gelo", "Orbe de fogo", "Repulsão", "Tempestade arcana", "Passo arcano"],
}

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

static func modelo(id: String) -> Node3D:
	var no := Node3D.new()
	var metal := MundoBase.cor(Color("#c1d6dc"))
	var couro := MundoBase.cor(Color("#69412b"))
	match id:
		"espada", "adaga":
			var comprimento := 0.88 if id == "espada" else 0.39
			_peca(no, MundoBase.caixa_mesh(Vector3(0.11, comprimento, 0.045)), Vector3(0, comprimento / 2.0, 0), metal)
			_peca(no, MundoBase.cilindro_mesh(0.0, 0.061, 0.15, 4), Vector3(0, comprimento + 0.075, 0), metal)
			_peca(no, MundoBase.caixa_mesh(Vector3(0.30, 0.05, 0.07)), Vector3.ZERO, MundoBase.cor(Color("#bf8d4d")))
			_peca(no, MundoBase.cilindro_mesh(0.036, 0.04, 0.19, 7), Vector3(0, -0.11, 0), couro)
		"cajado":
			_peca(no, MundoBase.cilindro_mesh(0.046, 0.06, 1.48, 6), Vector3(0, 0.22, 0), couro)
			_peca(no, MundoBase.cilindro_mesh(0.0, 0.16, 0.30, 5), Vector3(0, 1.04, 0), MundoBase.cor(Color("#54afff"), true))
			_peca(no, MundoBase.cilindro_mesh(0.16, 0.0, 0.16, 5), Vector3(0, 0.81, 0), MundoBase.cor(Color("#357dc3"), true))
	return no

static func _peca(pai: Node3D, mesh: Mesh, onde: Vector3, mat: Material) -> void:
	var no := MeshInstance3D.new()
	no.mesh = mesh
	no.material_override = mat
	no.position = onde
	pai.add_child(no)
