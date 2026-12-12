class_name DadosTooltip
## Monta o conteúdo dos tooltips (TooltipRpg) a partir dos dados reais do personagem: peças, habilidades e passivas.
## Cada função devolve o dicionário que o TooltipRpg mostra (titulo, cor, subtitulo, corpo, comparar, rodape).

const NOMES_DE_BONUS := {"vida": "Vida", "vigor": "Vigor", "dano": "Dano", "defesa": "Defesa", "critico": "Crítico", "velocidade": "Velocidade",
	"alcance": "Alcance", "tamanho": "Tamanho", "longe": "Dano à distância", "passo": "Passo", "recarga": "Recarga", "capacidade": "Espaços na mochila"}
const CHAVES_PLANAS := ["vida", "vigor", "capacidade"]
const ROTULO_DA_TECLA := ["Q", "E", "F", "R", "Shift"]
const TIPO_DA_HABILIDADE := ["Habilidade ativa", "Habilidade ativa", "Habilidade ativa", "Habilidade suprema", "Mobilidade"]


static func _html(c: Color) -> String:
	return c.to_html(false)


static func vazio(espaco: String) -> Dictionary:
	return {"titulo": Itens.NOMES_ESPACO[espaco], "cor": TemaRpg.MARFIM_FRACO, "subtitulo": "Espaço vazio",
		"rodape": "Peças que caem dos monstros e dos baús entram aqui."}


## Uma peça (vestida ou na mochila). Da mochila, compara com a que está vestida no mesmo espaço.
static func de_peca(j: Jogador, peca: Dictionary, espaco: String, da_mochila: bool) -> Dictionary:
	if peca.is_empty():
		return vazio(espaco)
	var cor: Color = Itens.CORES[peca["raridade"]]
	var corpo := ""
	for linha in Itens.linhas(peca):
		corpo += "[color=#%s]•  %s[/color]\n" % [_html(TemaRpg.MARFIM), linha]
	var dom := Dons.da_peca(peca)
	if not dom.is_empty():
		corpo += "\n[color=#%s][b]◆ Dom: %s[/b][/color]\n[color=#bfe3f7]%s[/color]\n" % [_html(TemaRpg.AZUL), Dons.TODOS[dom]["nome"], Dons.texto_do_dom(peca)]
	if peca.has("divindade"):
		var cor_divina := Dons.cor_divina(peca).lerp(Color.WHITE, 0.3)
		var maldita: bool = peca.get("amaldicoado", false)
		corpo += "\n[color=#%s][b]✦ %s[/b][/color]\n[color=#%s]%s[/color]\n" % [_html(cor_divina), Dons.rotulo_divino(peca), _html(cor_divina),
			"Alcance e tamanho dos ataques maiores, mas cobra um preço." if maldita else "Alcance e tamanho dos ataques maiores."]
	var dados := {"titulo": peca["nome"], "cor": cor, "corpo": corpo.strip_edges(),
		"subtitulo": "%s  ·  %s  ·  nível %d" % [Itens.RARIDADES[peca["raridade"]], Itens.NOMES_ESPACO[espaco], peca["nivel"]]}
	var bloqueio := Forja.impedimento(j, peca)
	if not bloqueio.is_empty():
		dados["rodape"] = "[color=#e59a7a]%s[/color]" % bloqueio
	elif da_mochila:
		dados["comparar"] = comparar(peca, j.equipamento.get(espaco, {}))
		dados["rodape"] = "[color=#8a8f8a]Clique pra vestir.[/color]"
	else:
		dados["rodape"] = "[color=#8a8f8a]Clique pra guardar na mochila.[/color]"
	return dados


## O que muda ao trocar "atual" por "nova": uma linha por atributo, verde quando sobe e vermelho quando desce.
static func comparar(nova: Dictionary, atual: Dictionary) -> String:
	if atual.is_empty():
		return "[color=#%s]Nada vestido nesse espaço: é só ganho.[/color]" % _html(TemaRpg.VERDE)
	var t := "[color=#%s]Vestido agora:[/color] [color=#%s]%s[/color]\n" % [_html(TemaRpg.MARFIM_FRACO), _html(Itens.CORES[atual["raridade"]]), atual["nome"]]
	var chaves := {}
	for k in nova["bonus"]:
		chaves[k] = true
	for k in atual["bonus"]:
		chaves[k] = true
	for k: String in chaves:
		var d: float = float(nova["bonus"].get(k, 0.0)) - float(atual["bonus"].get(k, 0.0))
		if absf(d) < 0.0005:
			continue
		var texto := "%+d" % roundi(d) if k in CHAVES_PLANAS else "%+.1f%%" % (d * 100.0)
		var sobe := d > 0.0
		t += "[color=#%s]%s %s   %s[/color]\n" % [_html(TemaRpg.VERDE if sobe else TemaRpg.VERMELHO), "▲" if sobe else "▼", NOMES_DE_BONUS.get(k, k), texto]
	var poder := Itens.poder(nova) - Itens.poder(atual)
	t += "\n[color=#%s][b]%s[/b][/color]" % [_html(TemaRpg.VERDE if poder > 0.0 else TemaRpg.VERMELHO), "No geral, é melhor." if poder > 0.0 else "No geral, é pior."]
	return t


## Habilidade de arma: n = 0 (Q), 1 (E), 2 (F), 3 (R, a suprema) ou 4 (Shift, mobilidade).
static func de_habilidade(j: Jogador, n: int) -> Dictionary:
	var nomes := j.nomes_habilidades()
	var descricoes := j.descricoes_habilidades()
	var dados := {"titulo": nomes[n], "cor": TemaRpg.VIOLETA if n == 3 else TemaRpg.AZUL,
		"subtitulo": "%s  ·  %s" % [ROTULO_DA_TECLA[n], TIPO_DA_HABILIDADE[n]], "corpo": descricoes[n]}
	if n < 4:
		var tecla: String = Jogador.LIBERA.keys()[n]
		if not j.liberada(tecla):
			var passo: int = Jogador.LIBERA[tecla]
			dados["rodape"] = "[color=#e59a7a]Travada: libera no passo %d da trilha, na aba Maestria.[/color]" % passo
	return dados


## Passiva da trilha de maestria (passos 2 e 4) ou dom de uma peça.
static func de_passiva_da_trilha(j: Jogador, indice: int) -> Dictionary:
	var passo: Array = Maestria.TRILHAS[j.arma]["passos"][indice]
	var liberada: bool = j.trilha[j.arma] > indice
	var dados := {"titulo": passo[0], "cor": TemaRpg.VERDE if liberada else TemaRpg.MARFIM_FRACO, "subtitulo": "Passiva  ·  passo %d da trilha" % (indice + 1),
		"corpo": passo[1]}
	if not liberada:
		dados["rodape"] = "[color=#e59a7a]Ainda não aprendida: gasta um ponto na aba Maestria.[/color]"
	return dados


static func de_dom(peca: Dictionary) -> Dictionary:
	var dom := Dons.da_peca(peca)
	var cor: Color = Itens.CORES[peca["raridade"]]
	if dom.is_empty():
		return {"titulo": "Sem dom", "cor": TemaRpg.MARFIM_FRACO, "subtitulo": "Passiva da peça", "corpo": "Esta peça não traz um dom."}
	return {"titulo": Dons.TODOS[dom]["nome"], "cor": cor, "subtitulo": "Dom  ·  %s" % peca["nome"], "corpo": Dons.texto_do_dom(peca)}
