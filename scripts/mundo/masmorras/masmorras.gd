class_name Masmorras
## Registro das masmorras (docs/v2/mapa-e-dungeons.md). Só a D01 existe de verdade; as outras são pontos
## reservados: sem coordenada, sem ícone no mapa, sem spawn. Cada masmorra por dentro é uma cena isolada
## montada longe do mapa (x >= INTERIOR_X): a entrada no mundo leva pra lá com uma tela escura e a saída volta.

const INTERIOR_X := 5000.0
## Cada masmorra por dentro fica numa faixa de 400 m: d01 em x=5000, d02 em 5400...
const FAIXA := 400.0
## O interior fica 3 m acima do plano do mundo (o chão e o capim do mundo ficam escondidos embaixo).
const ALTURA_DO_INTERIOR := 3.0

## id -> ficha. "entrada" é o ponto relativo do documento; "ativa" liga a masmorra de verdade.
const TODAS := {
	"d01": {"nome": "Toca dos Lobos", "regiao": "Floresta dos Lobos", "ativa": true, "indice": 0,
		"entrada": "encosta fora da trilha principal, ao norte de Oakhaven",
		"uso": "Antecâmara noturna com o Lobisomem nível 25; câmara profunda reservada ao chefe secreto"},
	"d02": {"nome": "Galeria de Mistwatch", "regiao": "Lago das Brumas", "ativa": false, "indice": 1,
		"entrada": "margem sul do Lago das Brumas, atrás de Mistwatch (na margem, não na água)",
		"uso": "Diques, passagens inundadas e sinos"},
	"d03": {"nome": "Raízes dos Elfos Negros", "regiao": "Floresta Mal-Assombrada", "ativa": false, "indice": 2,
		"entrada": "borda sudeste da Floresta Mal-Assombrada, recuada da trilha para o Ermo dos Ogros",
		"uso": "Raízes, teias de fadas e sala de eco; ala funda para o chefe do santuário"},
	"d04": {"nome": "Galerias da Cratera", "regiao": "Cinzas", "ativa": false, "indice": 3,
		"entrada": "flanco sul do vulcão, entre a subida e a arena, sem encostar no marcador de Ignarok",
		"uso": "Salamandra, Cultista e Brutamontes na rota; Ignarok fica no topo"},
	"d05": {"nome": "Passagem da Geleira", "regiao": "Picos Gelados", "ativa": false, "indice": 4,
		"entrada": "ombro nordeste dos Picos Gelados, no caminho que vem dos Campos, abaixo do cume",
		"uso": "Frio, vento e cobertura; a toca do Lobisomem Branco num desvio, o Dragão do Gelo no cume"},
	"d06": {"nome": "Pedreira dos Ogros", "regiao": "Ermo dos Ogros", "ativa": false, "indice": 5,
		"entrada": "lado interno do Ermo dos Ogros, com trilha curta visível da estrada",
		"uso": "Arena de desníveis baixos e marcos de pedra para os dois tipos de ogro"},
	"d07": {"nome": "Galeria do Charco", "regiao": "Charco Venenoso", "ativa": false, "indice": 6,
		"entrada": "borda seca entre o Charco Venenoso e o desvio de Ironford, antes da névoa externa",
		"uso": "Bacia, comportas e rotas secas; não liga à galeria de Mistwatch"},
	"d08": {"nome": "Abóbada das Tempestades", "regiao": "Planalto das Tempestades", "ativa": false, "indice": 7,
		"entrada": "abaixo do acesso ao Planalto das Tempestades, no lado voltado aos Campos de Oakhaven",
		"uso": "Pontes sob vento, torres e abrigo; o Dragão do Raio tem arena própria acima"},
}

## Espaço guardado pra o que vier depois (não preencher agora).
const EXPANSOES := {
	"e01": "noroeste: vale livre entre as Montanhas dos Anões e a subida do vulcão (futura mina ou montanha)",
	"e02": "sul: corredor livre entre os Picos Gelados e o Planalto das Tempestades",
	"e03": "leste: faixa atrás do Ermo, sem esticar o lago nem mover Mistwatch (futura costa)",
	"e04": "oeste: corredor de recuo antes da névoa externa (futura travessia do Charco)",
}


static func ativas() -> Array:
	return TODAS.keys().filter(func(id): return TODAS[id]["ativa"])


## Onde fica o interior da masmorra (a origem local dele).
static func origem_do_interior(id: String) -> Vector3:
	return Vector3(INTERIOR_X + FAIXA * float(TODAS[id]["indice"]), ALTURA_DO_INTERIOR, 0.0)


## O ponto está dentro de alguma masmorra (e não no mapa de verdade)?
static func dentro(p: Vector3) -> bool:
	return p.x >= INTERIOR_X - 200.0
