class_name Poderes
## Habilidades que vêm nos acessórios: anel (Z), acessório/amuleto (X) e capa (V). Junto com as 5 da arma
## (Q E F R Shift) o personagem passa de 8. Cada peça traz uma habilidade; a raridade e o nível da peça
## deixam ela mais forte. Quem vestir a peça ganha a habilidade na tecla do espaço.

const ESPACOS := ["anel", "acessorio", "capa"]       # espaço → tecla, na ordem de TECLAS
const TECLAS := ["Z", "X", "V"]

## id → nome, espaço, recarga em segundos, cor, o que faz
const TODOS := {
	"nova_de_brasa": {"nome": "Nova de brasa", "espaco": "anel", "recarga": 16.0, "cor": Color("#ff7a2a"),
		"texto": "Explosão de fogo em volta de quem veste: machuca e empurra."},
	"geada_do_anel": {"nome": "Geada do anel", "espaco": "anel", "recarga": 20.0, "cor": Color("#8fd8ff"),
		"texto": "Congela e atrasa por 4 s quem está perto."},
	"raios_do_anel": {"nome": "Raios do anel", "espaco": "anel", "recarga": 18.0, "cor": Color("#f4e66a"),
		"texto": "Três raios caem nos inimigos mais próximos."},
	"luz_curativa": {"nome": "Luz curativa", "espaco": "acessorio", "recarga": 32.0, "cor": Color("#9cf5a0"),
		"texto": "Recupera uma parte da vida."},
	"escudo_de_luz": {"nome": "Escudo de luz", "espaco": "acessorio", "recarga": 28.0, "cor": Color("#ffe9a0"),
		"texto": "Por 6 s tu leva bem menos dano."},
	"furia": {"nome": "Fúria", "espaco": "acessorio", "recarga": 30.0, "cor": Color("#ff5a4a"),
		"texto": "Por 8 s tu causa bem mais dano."},
	"vento_leve": {"nome": "Vento leve", "espaco": "capa", "recarga": 22.0, "cor": Color("#c8f0e0"),
		"texto": "Por 6 s tu corre muito mais rápido."},
	"veu_de_neblina": {"nome": "Véu de neblina", "espaco": "capa", "recarga": 26.0, "cor": Color("#b9c4d6"),
		"texto": "Inimigos por perto ficam atordoados por 3 s e perdem tu de vista."},
	"manto_de_espinhos": {"nome": "Manto de espinhos", "espaco": "capa", "recarga": 24.0, "cor": Color("#8ac26a"),
		"texto": "Espinhos explodem em volta: dano e lentidão em quem está perto."},
}


static func do_espaco(espaco: String) -> Array:
	return TODOS.keys().filter(func(id): return TODOS[id]["espaco"] == espaco)


static func sortear(espaco: String) -> String:
	return do_espaco(espaco).pick_random()


## A habilidade da peça. Peça antiga, de antes das habilidades, ganha a dela na primeira vez que alguém pergunta.
static func da_peca(peca: Dictionary) -> String:
	if not peca.has("espaco") or not ESPACOS.has(peca["espaco"]):
		return ""
	if not peca.has("poder"):
		peca["poder"] = sortear(peca["espaco"])
	return peca["poder"]


## Quanto a peça aumenta o efeito (1 numa peça comum de nível 1).
static func forca(peca: Dictionary) -> float:
	return Itens.FORCA_DA_RARIDADE[peca["raridade"]] * (1.0 + 0.07 * maxi(0, peca["nivel"] - 1))


static func recarga(id: String, peca: Dictionary) -> float:
	return TODOS[id]["recarga"] * (1.0 - 0.04 * peca["raridade"])


static func texto_da_peca(peca: Dictionary) -> String:
	var id := da_peca(peca)
	if id.is_empty():
		return ""
	return "%s (%s): %s" % [TODOS[id]["nome"], TECLAS[ESPACOS.find(peca["espaco"])], TODOS[id]["texto"]]


## Faz o efeito. Quem chama já conferiu a recarga.
static func usar(j: Jogador, id: String, peca: Dictionary) -> void:
	var cor: Color = TODOS[id]["cor"]
	var f := forca(peca)
	var raridade: int = peca["raridade"]
	var mundo := j.get_parent()
	var centro := j.global_position
	Som.tocar(j, "carga_pronta", -6.0, 0.0)
	match id:
		"nova_de_brasa":
			Efeitos.onda(mundo, centro + Vector3.UP * 0.2, Vector3.UP, cor, 5.5, 0.45)
			Efeitos.explosao(mundo, centro + Vector3.UP * 0.8, cor, 30, 5.0, false)
			for m: Lobo in Alvos.perto(mundo, centro, 5.5):
				m.dano_area(24.0 * f * j.multiplicador_dano(), cor, true)
		"geada_do_anel":
			Efeitos.onda(mundo, centro + Vector3.UP * 0.2, Vector3.UP, cor, 6.5, 0.5)
			Efeitos.explosao(mundo, centro + Vector3.UP * 0.8, cor, 26, 3.5, false)
			for m: Lobo in Alvos.perto(mundo, centro, 6.5):
				m.dano_area(10.0 * f * j.multiplicador_dano(), cor)
				m.atordoar(1.0 + 0.2 * raridade)
				m.lento = maxf(m.lento, 4.0)
		"raios_do_anel":
			var alvos := Alvos.perto(mundo, centro, 20.0)
			for m: Lobo in alvos.slice(0, 3):
				m.dano_area(30.0 * f * j.multiplicador_dano(), cor)
				var p: Vector3 = m.global_position
				var raio := MeshInstance3D.new()
				raio.mesh = MundoBase.cilindro_mesh(0.05, 0.05, 14.0, 6)
				raio.material_override = Efeitos.material_luz(cor, 1.2)
				raio.position = p + Vector3(0, 7.0, 0)
				mundo.add_child(raio)
				j.get_tree().create_timer(0.18).timeout.connect(raio.queue_free)
				Efeitos.explosao(mundo, p + Vector3.UP, cor, 12, 3.0, false)
		"luz_curativa":
			j.vida = minf(j.vida_max, j.vida + j.vida_max * (0.22 + 0.06 * raridade))
			Efeitos.onda(mundo, centro + Vector3.UP * 0.2, Vector3.UP, cor, 2.5, 0.5)
			Efeitos.explosao(mundo, centro + Vector3.UP, cor, 24, 2.5, false)
		"escudo_de_luz":
			j.escudo_de_luz = 6.0 + 0.5 * raridade
			Efeitos.onda(mundo, centro + Vector3.UP * 0.2, Vector3.UP, cor, 2.0, 0.4)
		"furia":
			j.furia = 8.0 + 0.5 * raridade
			j.furia_bonus = 0.25 + 0.04 * raridade
			Efeitos.explosao(mundo, centro + Vector3.UP, cor, 20, 3.0, false)
		"vento_leve":
			j.vento = 6.0 + 0.5 * raridade
			Efeitos.explosao(mundo, centro + Vector3.UP * 0.4, cor, 16, 2.0, true)
		"veu_de_neblina":
			Efeitos.onda(mundo, centro + Vector3.UP * 0.2, Vector3.UP, cor, 9.0, 0.6)
			Efeitos.explosao(mundo, centro + Vector3.UP, cor, 26, 2.5, false)
			for m: Lobo in Alvos.perto(mundo, centro, 9.0):
				m.atordoar(3.0)
		"manto_de_espinhos":
			Efeitos.onda(mundo, centro + Vector3.UP * 0.2, Vector3.UP, cor, 4.5, 0.4)
			Efeitos.explosao(mundo, centro + Vector3.UP * 0.8, cor, 28, 4.5, true)
			for m: Lobo in Alvos.perto(mundo, centro, 4.5):
				m.dano_area(16.0 * f * j.multiplicador_dano(), cor, true)
				m.lento = maxf(m.lento, 3.5)
