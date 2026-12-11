class_name Divindades
## Bênção ou maldição de uma das 6 divindades (material do José): muda números e comportamento
## do inimigo e acende uma aura no chão. Abençoado é equilibrado; amaldiçoado bate mais e tem menos vida.

const CHANCE := 0.22
const CHANCE_DE_MALDICAO := 0.42
## id → [nome, cor da bênção, cor da maldição, só pra quem usa magia]
const TODAS := {
	"korgar": ["Korgar", Color(1.0, 0.28, 0.15), Color(0.55, 0.08, 0.05), false],
	"vaelith": ["Vaelith", Color(1.0, 0.78, 0.15), Color(0.65, 0.42, 0.05), false],
	"zephyra": ["Zephyra", Color(0.25, 0.92, 0.95), Color(0.12, 0.48, 0.58), false],
	"mystral": ["Mystral", Color(0.68, 0.3, 1.0), Color(0.32, 0.1, 0.55), true],
	"solon": ["Solon", Color(0.35, 0.65, 1.0), Color(0.15, 0.28, 0.58), false],
	"aetherion": ["Aetherion", Color(1.0, 0.96, 0.78), Color(0.4, 0.34, 0.5), false],
}


static func rotulo(id: String, amaldicoado: bool) -> String:
	return ("Maldição de " if amaldicoado else "Bênção de ") + TODAS[id][0]


static func cor(id: String, amaldicoado: bool) -> Color:
	return TODAS[id][2 if amaldicoado else 1]


## Chamado por quem cria o inimigo, depois de ele entrar no mundo.
static func sortear(l: Lobo, magico := false, chance := CHANCE) -> void:
	if randf() >= chance:
		return
	var validas: Array = TODAS.keys().filter(func(k): return magico or not TODAS[k][3])
	aplicar(l, validas.pick_random(), randf() < CHANCE_DE_MALDICAO)


static func aplicar(l: Lobo, id: String, amaldicoado := false) -> void:
	l.divindade = id
	l.amaldicoado = amaldicoado
	var mais := 1.15 if amaldicoado else 1.0
	var menos := 0.85 if amaldicoado else 1.0
	match id:
		"korgar":
			l.dano *= 1.35 * mais
			l.vida_max *= 1.25 * menos
		"vaelith":
			l.chance_critico += 0.25
			l.mult_critico += 0.65
			l.dano *= mais
			l.vida_max *= menos
		"zephyra":
			l.vel_caca *= 1.32
			l.mult_recarga *= 0.68
			l.vida_max *= menos
			l.dano *= mais
		"mystral":
			l.dano *= 1.45 * mais
			l.vida_max *= menos
		"solon":
			l.inteligencia = mini(3, l.inteligencia + 2)
			l.mult_recarga *= 0.88
			l.dano *= mais
			l.vida_max *= menos
		"aetherion":
			l.dano *= 1.16 * mais
			l.vida_max *= 1.16 * menos
			l.vel_caca *= 1.12
			l.mult_recarga *= 0.86
			l.chance_critico += 0.1
			l.inteligencia = mini(3, l.inteligencia + 1)
	l.vida = l.vida_max
	l.xp_mult *= 1.4
	l.coroar(cor(id, amaldicoado))
