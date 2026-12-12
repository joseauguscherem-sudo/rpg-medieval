class_name Montaria
extends Bicho
## O bicho em que o jogador monta. Fica embaixo do `visual` do jogador e gira com ele.
## O Estábulo de Oakhaven vende; G chama e G desce. Montado: bem mais rápido, sem gastar fôlego,
## mas sem usar a arma (habilidades, dash e mira ficam fora).

## id → nome, preço, nível mínimo, multiplicador de velocidade
const TODAS := {
	"cavalo": {"nome": "Cavalo", "preco": 350, "nivel": 5, "mult": 1.9,
		"texto": "Cavalo de viagem: quase o dobro da tua velocidade e não gasta fôlego."},
	"zebra": {"nome": "Zebra veloz", "preco": 900, "nivel": 12, "mult": 2.35,
		"texto": "Mais rápida que qualquer cavalo da região. Sobe morro correndo."},
}
## Altura onde o cavaleiro senta no lombo, e quanto o galope acelera a animação.
const ALTURA_DA_SELA := 1.02


func _init() -> void:
	passeio = 0.0


## "" se pode comprar; senão o motivo.
static func impedimento(j: Jogador, id: String) -> String:
	var m: Dictionary = TODAS[id]
	if j.montarias.get(id, false):
		return "Você já tem %s." % String(m["nome"]).to_lower()
	if j.nivel < m["nivel"]:
		return "O estábulo só vende essa montaria a partir do nível %d." % m["nivel"]
	if j.moedas < m["preco"]:
		return "Faltam %d moedas." % (m["preco"] - j.moedas)
	return ""


static func comprar(j: Jogador, id: String) -> String:
	var motivo := impedimento(j, id)
	if not motivo.is_empty():
		return motivo
	j.moedas -= TODAS[id]["preco"]
	j.montarias[id] = true
	if j.montaria_ativa.is_empty() or not j.montarias.get(j.montaria_ativa, false):
		j.montaria_ativa = id
	j.avisar.emit("%s comprado. Aperte G pra montar." % TODAS[id]["nome"], Color("#8fe08f"))
	Progresso.salvar(j)
	return ""


## Escolhe a animação pela velocidade (m/s) e pelo ar.
func atualizar(rapidez: float, no_ar: bool) -> void:
	if no_ar:
		tocar("Run", 1.0)
	elif rapidez < 0.4:
		tocar("Idle", 1.0)
	elif rapidez < 4.6:
		tocar("Walk", clampf(rapidez / 2.6, 0.6, 1.5))
	else:
		tocar("Run", clampf(rapidez / 8.0, 0.7, 1.4))
