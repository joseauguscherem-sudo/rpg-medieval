class_name Jogador
extends CharacterBody3D
## O personagem controlado pelo jogador. Os números vêm da ClassData.
## O que o jogador quer fazer (_ler_intencao) fica separado do que acontece (_aplicar):
## é isso que deixa ligar o multiplayer depois sem reescrever.
## O visual é um desenho 2D em 8 direções dentro do mundo 3D; na mira, as mãos em 3D.

signal levou_dano(quanto: float)
signal morreu
signal renasceu
signal subiu_de_nivel(nivel: int)
signal avisar(texto: String, cor: Color)
signal abateu(quem: String)

const PONTOS_POR_NIVEL := 2
const NIVEL_MAXIMO := 50
const ARMA_MAXIMA := 100
const DANO_POR_NIVEL_DE_ARMA := 0.02
const MOCHILA := 24
const BONUS_DA_NUVEM := 0.25
## Passos da trilha de maestria que liberam cada habilidade. E, clique e Shift vêm de graça.
const LIBERA := {"prender": 1, "especial": 0, "veneno": 3, "chuva": 5}
const LETRA := {"prender": "Q", "especial": "E", "veneno": "F", "chuva": "R"}
## chave → [nome na ficha, o que cada ponto faz]
const ATRIBUTOS := {
	"vida": ["Vida", "+10 de vida"],
	"forca": ["Força", "+5% de dano"],
	"mira": ["Mira", "flecha mais rápida e carga mais curta"],
	"foco": ["Foco", "a ult enche 8% mais rápido"],
	"resistencia": ["Resistência", "+8 de vigor"],
	"durabilidade": ["Durabilidade", "leva 3% menos dano (até 45%)"],
	"sorte": ["Sorte", "+3% de golpe crítico (dano ×1,6)"],
}

var atributos := {"vida": 0, "forca": 0, "mira": 0, "foco": 0, "resistencia": 0, "durabilidade": 0, "sorte": 0}
var pontos := 0
var moedas := 0
var licencas := {}                    # licenças da Guilda já compradas
var montarias := {}                   # montarias compradas no estábulo (id → true)
var terrenos := {}                    # terrenos comprados da Guilda (id → true)
var casa_ativa := ""                  # o terreno onde tu volta quando cai
var montaria_ativa := ""              # a que o G chama
var _montaria: Montaria               # o bicho em que está montado (null = a pé)
var _cd_montaria := 0.0
var vasculhando := false              # revirando um baú (o Baus liga): fica parado e usa a animação de abrir baú
var baus := {}                        # baús esvaziados: id → hora (relógio do PC) em que foi
var minerio := 0                   # cai dos bandidos, elfos, ogros e dragões; o ferreiro usa
var pocoes := {"vida": 0, "foco": 0, "resistencia": 0, "velocidade": 0}
var _resistindo := 0.0             # tônico de casca de pedra
var _ligeiro := 0.0                # passos leves
var _segunda_chance := 0.0         # segundos até o dom "Segunda chance" voltar a valer
var _pulo_dom := true                  # ainda tem o pulo extra do dom "Salto duplo" nesse salto
var _espera_pocao := 0.0
var arma := "arco"
var arma_escolhida := false
var sem_arma := false
var armeiro: Armeiro
var combate_arma := CombateArmas.new()
var enraizado := 0.0
var lento := 0.0
var vulneravel := 0.0              # leva mais dano (golpe de pedra do chefe)
var cego := 0.0                    # escuridão dos elfos e fumaça: a tela escurece
var _empurrado := Vector3.ZERO
## Cada arma sobe usando: id → [nível, xp]
var maestria := {"espada": [1, 0], "adaga": [1, 0], "arco": [1, 0], "cajado": [1, 0]}
var missoes := {}                  # ver missoes/missoes.gd
var poderes_da_forja := PoderesDaForja.new()
var equipamento := {}              # espaço → peça
## Passos feitos na trilha de maestria de cada arma (ver maestria.gd).
var trilha := {"espada": 0, "adaga": 0, "arco": 0, "cajado": 0}
var arvore := {"espada": [], "adaga": [], "arco": [], "cajado": []}      # nós aprendidos na árvore grande de cada arma (classes/arvore.gd)
## Caminho escolhido em cada família (ver classes.gd).
var caminho := {"espada": "guerreiro", "adaga": "assassino", "arco": "arqueiro", "cajado": "elemental"}
## Arma na mão de cada subclasse (vazio = a da arma).
const MODELOS := {"glacial": "geada", "duelista": "florete", "escudo": "escudo", "bandido": "adaga_bandido",
	"venenista": "adaga_veneno", "franco": "arco_longo", "besteiro": "besta", "piromante": "vulcao"}
## Avanços dos golpes (estocada, investida, passo lateral).
var _t_impulso := 0.0
var _vel_impulso := Vector3.ZERO
var _t_patins := 0.0
var _rumo_patins := Vector3.FORWARD
var _t_trilha := 0.0
var inventario: Array = []         # peças guardadas
var tudo_liberado := false         # só para os testes
var durabilidade_de_teste := false # só para os testes: não cai
var _aviso_espera := 0.0


func nivel_arma(id := "") -> int:
	return maestria[arma if id.is_empty() else id][0]


static func xp_arma_para_subir(n: int) -> int:
	return roundi(20.0 + 10.0 * (n - 1) + 0.6 * (n - 1) * (n - 1))


func ganhar_xp_arma(ganho: int) -> void:
	if sem_arma:
		return
	var m: Array = maestria[arma]
	m[1] += ganho
	while m[0] < ARMA_MAXIMA and m[1] >= xp_arma_para_subir(m[0]):
		m[1] -= xp_arma_para_subir(m[0])
		m[0] += 1
		var novidade := "  ·  +1 ponto de maestria (Tab)" if trilha[arma] < Maestria.PASSOS else ""
		if m[0] == 10 or m[0] == 20:
			novidade = "  ·  golpes maiores"
		avisar.emit("%s nível %d%s" % [ArmasIniciais.DADOS[arma][0], m[0], novidade], Color(1.0, 0.85, 0.5))


## O Arqueiro de folhas usa o código de arco daqui; as subclasses usam o próprio combate.
func arco_classico() -> bool:
	return arma == "arco" and caminho["arco"] == "arqueiro"


func modelo_da_arma(id := "") -> String:
	return MODELOS.get(caminho[arma if id.is_empty() else id], "")


func _novo_combate(id: String) -> CombateArmas:
	match caminho[id]:
		"guerreiro": return CombateEspada.new()
		"duelista": return CombateDuelista.new()
		"escudo": return CombatePortaEscudo.new()
		"assassino": return CombateAdaga.new()
		"bandido": return CombateBandido.new()
		"venenista": return CombateVenenista.new()
		"elemental": return CombateCajado.new()
		"glacial": return CombateGeada.new()
		"piromante": return CombatePiromante.new()
		"franco": return CombateFranco.new()
		"besteiro": return CombateBesteiro.new()
	return CombateArmas.new()


## Avança "distancia" metros na direção "dir". "atravessa" passa por dentro dos inimigos.
func impulsionar(dir: Vector3, distancia: float, duracao: float, protegido := false, atravessa := false) -> void:
	dir.y = 0.0
	if dir.length() < 0.05 or distancia <= 0.0:
		return
	_t_impulso = duracao
	_vel_impulso = dir.normalized() * distancia / duracao
	invulneravel = invulneravel or protegido
	if atravessa:
		collision_mask = CAMADA_MUNDO | CAMADA_VEGETACAO


func _fim_do_impulso() -> void:
	if _t_impulso > 0.0 or not is_zero_approx(_vel_impulso.length()):
		_t_impulso = 0.0
		_vel_impulso = Vector3.ZERO
		invulneravel = false
		velocity.x *= 0.2
		velocity.z *= 0.2
		collision_mask = CAMADA_MUNDO | CAMADA_VEGETACAO | CAMADA_INIMIGOS


## Q, E, F, R e Shift do caminho atual.
func nomes_habilidades(id := "") -> Array:
	var qual := arma if id.is_empty() else id
	if Classes.HABILIDADES.has(caminho[qual]):
		return Classes.HABILIDADES[caminho[qual]].map(func(h): return h[0])
	return ArmasIniciais.DADOS[qual].slice(2, 7)


func descricoes_habilidades() -> Array:
	if Classes.HABILIDADES.has(caminho[arma]):
		return Classes.HABILIDADES[caminho[arma]].map(func(h): return h[1])
	return ArmasIniciais.DESCRICOES[arma]


## Nome da arma que está na mão (muda com o caminho).
func nome_da_arma() -> String:
	var c := Classes.achar(arma, caminho[arma])
	return ArmasIniciais.DADOS[arma][0] if c[3] <= 1 else c[2]


## Cada nível da arma dá 1 ponto; os já gastos na trilha saem da conta.
func pontos_de_maestria(id := "") -> int:
	var qual := arma if id.is_empty() else id
	return maxi(0, maestria[qual][0] - 1 - trilha[qual] - Arvore.gasto(qual, arvore[qual]))


## Gasta um ponto no próximo passo da trilha.
func evoluir(id: String) -> bool:
	if trilha[id] >= Maestria.PASSOS or pontos_de_maestria(id) <= 0:
		return false
	trilha[id] += 1
	_recalcular()
	Progresso.salvar(self)
	return true


func pode_escolher(id: String, qual: String) -> bool:
	var c := Classes.achar(id, qual)
	return c[0] == Classes.CAMINHOS[id][0][0] or (c[4] and (trilha[id] >= Maestria.PASSOS or tudo_liberado))


func escolher_caminho(id: String, qual: String) -> void:
	caminho[id] = Classes.achar(id, qual)[0] if pode_escolher(id, qual) else Classes.CAMINHOS[id][0][0]
	equipar(id)


## Trocar de arma ou de caminho no meio da luta zeraria as recargas.
func pode_trocar() -> bool:
	return not sem_arma and not morto and _combate <= 0.0


## Ícones próprios do caminho, quando tem; senão os da arma.
func icone_habilidade(n: int) -> AtlasTexture:
	return ArmasIniciais.icone(caminho[arma] if Classes.HABILIDADES.has(caminho[arma]) else arma, n)


func liberada(tecla: String) -> bool:
	return tudo_liberado or trilha[arma] >= LIBERA[tecla]


## Golpes e áreas crescem nos níveis 10 e 20 da arma e com o tamanho das peças de classe.
func evolucao() -> float:
	var n := nivel_arma()
	return (1.0 + (0.2 if n >= 10 else 0.0) + (0.2 if n >= 20 else 0.0)) * tamanho_mult()


## Peças de classe divina ou amaldiçoada: o quanto os ataques chegam mais longe e ficam maiores (1,0 = sem peça).
func alcance_mult() -> float:
	return 1.0 + clampf(bonus("alcance"), 0.0, 0.6)


func tamanho_mult() -> float:
	return 1.0 + clampf(bonus("tamanho"), 0.0, 0.8)


## Soma de um bônus em todas as peças equipadas.
func bonus(chave: String) -> float:
	var total := 0.0 if sem_arma else Maestria.bonus(arma, trilha[arma], chave) + Arvore.bonus(arma, arvore[arma], chave)
	for peca: Dictionary in equipamento.values():
		total += peca["bonus"].get(chave, 0.0)
	return total + _bonus_dos_dons(chave)


func foi_critico() -> bool:
	return randf() < 0.03 * atributos["sorte"] + bonus("critico")


## Quantas peças cabem na mochila: cada terreno comprado dá mais espaço.
func mochila_max() -> int:
	return MOCHILA + Terrenos.mochila_extra(self) + int(bonus("capacidade"))        # a mochila vestida soma espaços


## Item novo: veste se o espaço está vazio, senão vai pra mochila.
func pegar_item(peca: Dictionary) -> void:
	var espaco: String = peca["espaco"]
	var pode := Forja.impedimento(self, peca).is_empty()
	var vestiu := pode and not equipamento.has(espaco)
	if vestiu:
		equipamento[espaco] = peca
		_recalcular()
	else:
		inventario.append(peca)
		if inventario.size() > mochila_max():
			inventario.sort_custom(func(a, b): return Itens.poder(a) > Itens.poder(b))
			var vendida: Dictionary = inventario.pop_back()
			moedas += Itens.preco_de_venda(vendida)
			avisar.emit("Mochila cheia: vendi %s" % Itens.titulo(vendida), Color(0.85, 0.85, 0.8))
	var atual: Dictionary = equipamento.get(espaco, {})
	var melhor := pode and not vestiu and Itens.poder(peca) > Itens.poder(atual)
	var resto := " — vestido" if vestiu else (" — melhor que o teu: Tab" if melhor else "")
	avisar.emit(Itens.titulo(peca) + resto, Itens.CORES[peca["raridade"]])
	var dom_novo := Dons.resumo(peca)
	if not dom_novo.is_empty():
		avisar.emit(dom_novo, Dons.cor_divina(peca) if peca.has("divindade") else Color("#9ed6ff"))
	Progresso.salvar(self)


## Troca a peça da mochila com a que está vestida.
func vestir(indice: int) -> void:
	if indice < 0 or indice >= inventario.size():
		return
	var peca: Dictionary = inventario[indice]
	var bloqueio := Forja.impedimento(self, peca)
	if not bloqueio.is_empty():
		avisar.emit(bloqueio, Color("#f4bd88"))
		return
	var espaco: String = peca["espaco"]
	if espaco == "mochila":                      # trocar por uma menor não pode deixar itens sem lugar
		var antes := int(equipamento.get("mochila", {}).get("bonus", {}).get("capacidade", 0.0))
		var depois := int(peca["bonus"].get("capacidade", 0.0))
		var ocupados := inventario.size() - (0 if equipamento.has("mochila") else 1)
		if ocupados > mochila_max() - antes + depois:
			avisar.emit("A mochila menor não comporta tudo: esvazia antes.", Color("#f4bd88"))
			return
	inventario.remove_at(indice)
	if equipamento.has(espaco):
		var anterior: Dictionary = equipamento[espaco]
		poderes_da_forja.peca_trocada(anterior.get("id", ""))
		inventario.append(anterior)
	equipamento[espaco] = peca
	_recalcular()
	Progresso.salvar(self)


## Recalcula vida e vigor máximos mantendo a mesma proporção (trocar peça não cura).
func tirar(espaco: String) -> void:
	if not equipamento.has(espaco):
		return
	var peca: Dictionary = equipamento[espaco]
	var espacos_depois := mochila_max() - int(peca["bonus"].get("capacidade", 0.0))     # tirar a mochila encolhe a mochila
	if inventario.size() + 1 > espacos_depois:
		if espaco == "mochila":
			avisar.emit("Esvazia a mochila antes: não cabe tudo sem ela.", Color("#f4bd88"))
		return
	equipamento.erase(espaco)
	poderes_da_forja.peca_trocada(peca.get("id", ""))
	inventario.append(peca)
	_recalcular()
	Progresso.salvar(self)


func revisar_equipamento() -> void:
	for espaco in equipamento.keys():
		var peca: Dictionary = equipamento[espaco]
		if not Forja.impedimento(self, peca).is_empty():
			equipamento.erase(espaco)
			poderes_da_forja.peca_trocada(peca.get("id", ""))
			inventario.append(peca)


func _recalcular() -> void:
	var parte_vida := vida / maxf(1.0, vida_max)
	var parte_vigor := vigor / maxf(1.0, vigor_max)
	_aplicar_nivel()
	vida = vida_max * parte_vida
	vigor = vigor_max * parte_vigor
	boneco.vestir(equipamento)


func equipar(id: String) -> void:
	if not ArmasIniciais.IDS.has(id):
		return
	var proporcao_vida := vida / maxf(1.0, vida_max)
	var proporcao_vigor := vigor / maxf(1.0, vigor_max)
	_limpar_sombra()
	_dispensar_clones()
	_encerrar_voo(false)
	combate_arma.encerrar()
	_fim_do_impulso()
	area_mira = ""
	_t_tiro = -1.0
	atirando = false
	carregando = false
	_alvo_fixo = null
	arma = id
	arma_escolhida = true
	sem_arma = false
	revisar_equipamento()
	classe = ArmasIniciais.classe(id)
	_aplicar_nivel()
	vida = vida_max * proporcao_vida
	vigor = vigor_max * proporcao_vigor
	foco = 0.0
	_t_patins = 0.0
	boneco.equipar(id, modelo_da_arma(id))
	boneco.vestir(equipamento)
	_folhas_dash.color = classe.dash_cor
	combate_arma = _novo_combate(id)
	combate_arma.jogador = self
var em_menu := false

# --- movimento ---
const GRAVIDADE := 24.0
const VEL_PULO := 7.6
const FATOR_ANDAR := 0.55        # andar = 55% da corrida
const ACELERACAO := 45.0
const SENSIBILIDADE := 0.0023
const CUSTO_CORRIDA_POR_SEG := 10.0   # só gasta em combate
const REGEN_VIGOR_POR_SEG := 15.0
const ATRASO_REGEN := 0.8
const TEMPO_DE_COMBATE := 5.0
const FOLEGO_PRA_CORRER := 0.3        # depois de cansar, precisa recuperar 30%
# --- câmera ---
const FOV_NORMAL := 70.0
const ALTURA_OMBRO := 1.55
const ALTURA_CABECA := 1.64
const DIST_CAMERA_NORMAL := 3.5
const OMBRO_NORMAL := 0.75
const DIST_CAMERA_MIRA := 3.4          # na mira do arco a câmera gira pro lado direito do personagem e mostra ele de perfil puxando o arco
const OMBRO_MIRA := 0.7
const FOV_MIRA := 58.0
const ORBITA_MIRA := 0.78              # quanto a câmera gira em volta dele (rad, ~45°) quando mira com o arco
const SUAVIDADE_CAMERA := 14.0
# --- arco ---
const TIRO_PUXAR := 0.4          # do clique até a flecha sair
const TIRO_TOTAL := 0.85         # tempo até poder atirar de novo
const TIRO_TENSAO := 0.1         # segura a corda toda um instante antes de soltar
const TIRO_RECUO := 0.18         # o arco "dá o coice" depois de soltar
const DANO_FLECHA := 12.0
const VEL_FLECHA := 45.0
# --- flecha carregada (E) ---
const CARGA_TEMPO := 1.2
const CARGA_MINIMA := 0.15
const CARGA_RECARGA := 4.5
const CARGA_FORCA := 0.5
const CARGA_FORTE := 0.75
# --- flecha que prende (Q), veneno (F) e chuva (R) ---
const PRENDER_RECARGA := 9.0
const VENENO_RECARGA := 12.0
const VENENO_RAIO := 3.5
const CHUVA_RAIO := 5.0
const FOCO_TEMPO := 45.0          # segundos pra ult encher sozinha
const ALCANCE_AREA := 28.0
# --- vida ---
const SEM_DANO_PRA_CURAR := 6.0
const CURA_POR_SEG := 3.0
const TEMPO_CAIDO := 3.0
# --- desenho ---
const CAMADA_MUNDO := 1
const CAMADA_VEGETACAO := 2
const CAMADA_INIMIGOS := 4
const CAMADA_JOGADOR := 8
## Quanto a câmera pode olhar pra baixo e pra cima.
const PITCH_BAIXO := -1.0
const PITCH_CIMA := 0.65

@export var classe: ClassData

## Só para testes e capturas.
var forcar_mirar := false
var forcar_atirar := false
var forcar_carregar := false
var forcar_prender := false

var recarga_prender := 0.0
var recarga_veneno := 0.0
var foco := 0.0
## Escolhendo onde cai: "", "veneno" ou "chuva".
var area_mira := ""
var _marca: MeshInstance3D
var _prendendo := false
var _sangue_resta := 0.0
var _sangue_por_seg := 0.0
var _sangue_t := 0.0

var nivel: int = 1
var xp: int = 0
var vida_max := 1.0
var vida := 1.0
var vigor_max := 1.0
var vigor := 1.0
var vel_corrida := 5.0
var mirando := false
var correndo := false
var exausto := false
var invulneravel := false
var morto := false

var atirando := false
var carregando := false
var carga := 0.0
var recarga_carregada := 0.0
var flechas_disparadas := 0
var dando_dash := false
var agachado := false
var _corpo_colisao: CollisionShape3D
var _pulo_extra := true
var mira_sombra: MiraSombra
var nuvem: NuvemVoo
var _alvo_fixo: Lobo
var _esquiva_comum := false
var _recarga_esquiva := 0.0
var _voo_iniciou := false
var _descida := 0.0                  # quanto o último toque no Shift ainda vai baixar a nuvem
const DEGRAU_DO_VOO := 2.5
const ALTURA_EM_PE := 1.8
const ALTURA_AGACHADO := 1.17
var recarga_dash := 0.0
var ponto_inicial := Vector3.ZERO

var pivo: Node3D
var _orbita := 0.0                   # o giro atual da câmera de mira (0 = atrás do personagem)
var braco: SpringArm3D
var camera: Camera3D
var maos: ArcoNaMao
## Pra onde o boneco está virado.
var visual: Node3D
var boneco: Boneco3D
var sombra: MeshInstance3D
var animacao_atual := ""

var _t_tiro := -1.0
var _pausa_tiro := 0.0
var _soltou := false
var _tiro_pedido := false
var _soltando := 0.0
var _t_dash := 0.0
var _dir_dash := Vector3.ZERO
var _distancia := 0.0
var _sem_dano := 100.0
var _combate := 0.0
var _t_caido := 0.0
var _tempo_sem_gastar := 0.0
var _corpo_escondido := false
var _yaw := 0.0
var _pitch := -0.2
var _tremor := 0.0
var _soco := 0.0
var _carga_antes := 0.0
var _som_carga: AudioStreamPlayer
var _folhas_arco: OrbitaFolhas
var _sugando: CPUParticles3D
var _nucleo: MeshInstance3D
var _luz_energia: OmniLight3D
var _folhas_dash: CPUParticles3D


func _ready() -> void:
	combate_arma.jogador = self
	add_to_group("jogador")
	collision_layer = CAMADA_JOGADOR
	collision_mask = CAMADA_MUNDO | CAMADA_VEGETACAO | CAMADA_INIMIGOS
	floor_snap_length = 0.55            # gruda no chão descendo morro
	floor_max_angle = deg_to_rad(47.0)
	floor_constant_speed = true
	ponto_inicial = position
	_aplicar_nivel()
	vigor_max = classe.vigor * 10.0
	vigor = vigor_max
	vel_corrida = 1.9 + 0.6 * classe.velocidade
	_montar_corpo()
	_montar_camera()
	_montar_efeitos()
	abateu.connect(_ao_abater)


func definir_angulo(yaw_graus: float, pitch_rad: float) -> void:
	_yaw = deg_to_rad(yaw_graus)
	_pitch = pitch_rad


## Direção da câmera em graus: 0 = norte, 90 = leste.
func rumo() -> float:
	return fposmod(-rad_to_deg(_yaw), 360.0)


## Um inimigo está atrás de você (correr passa a gastar vigor).
func marcar_combate() -> void:
	_combate = TEMPO_DE_COMBATE


func tremer(forca: float) -> void:
	_tremor = maxf(_tremor, forca)


# ---------------------------------------------------------------- montagem

func _montar_corpo() -> void:
	var col := CollisionShape3D.new()
	_corpo_colisao = col
	var forma := CapsuleShape3D.new()
	forma.radius = 0.45
	forma.height = ALTURA_EM_PE
	col.shape = forma
	col.position = Vector3(0, ALTURA_EM_PE / 2.0, 0)
	add_child(col)

	visual = Node3D.new()
	add_child(visual)

	boneco = Boneco3D.new()
	visual.add_child(boneco)
	sombra = Sombra.nova(0.62)
	sombra.top_level = true
	add_child(sombra)


func _montar_camera() -> void:
	pivo = Node3D.new()
	pivo.position = Vector3(0, ALTURA_OMBRO, 0)
	add_child(pivo)

	braco = SpringArm3D.new()
	braco.spring_length = DIST_CAMERA_NORMAL
	braco.margin = 0.2
	braco.collision_mask = CAMADA_MUNDO        # folhagem não empurra a câmera
	braco.add_excluded_object(get_rid())
	pivo.add_child(braco)

	camera = Camera3D.new()
	camera.fov = FOV_NORMAL
	camera.near = 0.04
	camera.far = 1600.0          # montanhas e torres de longe aparecem na névoa
	camera.h_offset = OMBRO_NORMAL
	braco.add_child(camera)
	camera.current = true

	maos = ArcoNaMao.new()
	maos.visible = false
	camera.add_child(maos)


func _montar_efeitos() -> void:
	_folhas_arco = OrbitaFolhas.new()
	_folhas_arco.montar(16, Efeitos.DOURADO)
	_folhas_arco.visible = false
	add_child(_folhas_arco)

	_sugando = Efeitos.particulas(Efeitos.VERDE, 40, 1.3, 0.05, 0.05)
	_sugando.gravity = Vector3.ZERO
	_sugando.radial_accel_min = -6.0
	_sugando.radial_accel_max = -4.0
	_sugando.local_coords = true
	_sugando.emitting = false
	add_child(_sugando)

	_nucleo = MeshInstance3D.new()
	var bola := SphereMesh.new()
	bola.radius = 0.11
	bola.height = 0.22
	_nucleo.mesh = bola
	_nucleo.material_override = Efeitos.material_luz(Color(0.35, 1.0, 0.4), 0.8)
	_nucleo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_nucleo.visible = false
	add_child(_nucleo)

	_luz_energia = OmniLight3D.new()
	_luz_energia.omni_range = 4.5
	_luz_energia.visible = false
	add_child(_luz_energia)

	_marca = Efeitos.anel(1.0, 0.035, Color(0.95, 0.85, 0.5), 0.85)
	_marca.top_level = true
	_marca.visible = false
	add_child(_marca)

	_folhas_dash = Efeitos.particulas(classe.dash_cor, 28, 0.45, 1.2, 0.07, true)
	_folhas_dash.emitting = false
	_folhas_dash.position = Vector3(0, 0.9, 0)
	add_child(_folhas_dash)


# ---------------------------------------------------------------- vida e XP

## XP pra passar do nível "l" ao próximo. Começa curtinho e cresce devagar.
static func xp_para_subir(l: int) -> int:
	return 40 + 35 * (l - 1) + 5 * (l - 1) * (l - 1)


func _aplicar_nivel() -> void:
	vida_max = classe.vida * 10.0 + 10.0 * atributos["vida"] + bonus("vida")
	vigor_max = classe.vigor * 10.0 + 8.0 * atributos["resistencia"] + bonus("vigor")
	vel_corrida = (1.9 + 0.6 * classe.velocidade) * (1.0 + bonus("velocidade"))
	vida = vida_max


func gastar_ponto(chave: String) -> void:
	if pontos <= 0:
		return
	pontos -= 1
	atributos[chave] += 1
	var antes := vida
	var ganho := 10.0 if chave == "vida" else 0.0
	_aplicar_nivel()
	vida = minf(vida_max, antes + ganho)          # gastar ponto não cura de graça
	Progresso.salvar(self)


func ganhar_xp(base: int, nivel_monstro: int) -> int:
	# monstro mais forte que você vale mais; mais fraco vale menos (nunca zero)
	var fator := clampf(1.0 + 0.1 * (nivel_monstro - nivel), 0.25, 1.5)
	var ganho := maxi(1, roundi(base * fator * (1.0 + 0.01 * numero_do_dom("fortuna", "m"))))
	xp += ganho
	var subiu := false
	ganhar_xp_arma(ganho)
	while nivel < NIVEL_MAXIMO and xp >= xp_para_subir(nivel):
		xp -= xp_para_subir(nivel)
		nivel += 1
		pontos += PONTOS_POR_NIVEL
		_aplicar_nivel()
		subiu = true
		subiu_de_nivel.emit(nivel)
	Progresso.salvar(self)
	if subiu:
		Som.tocar(self, "nivel", -2.0, 0.0)
		Efeitos.onda(get_parent(), global_position + Vector3(0, 0.1, 0), Vector3.UP, Efeitos.DOURADO, 3.5, 0.8)
		Efeitos.explosao(get_parent(), global_position + Vector3(0, 1.2, 0), Efeitos.DOURADO, 40, 4.0)
	return ganho


func multiplicador_dano() -> float:
	var da_arma := 1.0 + DANO_POR_NIVEL_DE_ARMA * (nivel_arma() - 1)
	var do_alto := 1.0 + BONUS_DA_NUVEM if nuvem != null and nuvem.carregada else 1.0
	return (1.0 + 0.05 * atributos["forca"]) * da_arma * (1.0 + bonus("dano")) * do_alto


func receber_dano(quanto: float, fisico_direto := true) -> void:
	if morto or invulneravel:
		return
	if not sem_arma:
		var quem: Variant = ultimo_agressor.get("quem")
		quanto = combate_arma.proteger(quanto, quem if is_instance_valid(quem) else null)
		if quanto <= 0.0:
			marcar_combate()
			return
	var bloqueou := false
	var atacava := fisico_direto and not sem_arma and arma in ["espada", "adaga"] and combate_arma.executando()
	if fisico_direto and arma == "espada" and not sem_arma:
		var bloqueado := combate_arma.bloquear(quanto)
		bloqueou = bloqueado < quanto
		quanto = bloqueado
	var escudo_ativo: bool = bloqueou and equipamento.get("escudo", {}).get("id") == Forja.ESCUDO
	var elmo_ativo: bool = atacava and equipamento.get("capacete", {}).get("id") == Forja.ELMO
	if fisico_direto and (escudo_ativo or elmo_ativo):
		quanto = poderes_da_forja.reduzir_dano(self, quanto, bloqueou, atacava, randf())
	quanto *= 1.0 - minf(0.6, 0.03 * atributos["durabilidade"] + bonus("defesa"))
	if vulneravel > 0.0:
		quanto *= 1.35
	if _resistindo > 0.0:
		quanto *= 0.75
	if vida - quanto <= 0.0 and _segunda_chance <= 0.0 and dom("segunda_chance") > 0.0:
		_usar_segunda_chance()
		return
	vida = maxf(1.0 if durabilidade_de_teste else 0.0, vida - quanto)
	_sem_dano = 0.0
	marcar_combate()
	tremer(0.06)
	Som.tocar(self, "dano", -3.0)
	Efeitos.numero(get_parent(), global_position + Vector3(0, 2.0, 0), "-%d" % roundi(quanto), Color(1.0, 0.35, 0.3))
	levou_dano.emit(quanto)
	if vida <= 0.0:
		_cair()


## Estanca sangue e veneno (poções e testes).
func sangramento_zerar() -> void:
	_sangue_resta = 0.0


## Empurrão ou puxão de um golpe inimigo.
func empurrar(impulso: Vector3) -> void:
	_empurrado = impulso


## Sangramento: perde "total" de vida aos poucos, por "segundos".
func sangrar(total: float, segundos: float) -> void:
	if morto:
		return
	_sangue_resta = segundos
	_sangue_por_seg = total / segundos


func _processar_sangue(delta: float) -> void:
	if _sangue_resta <= 0.0:
		return
	_sangue_resta -= delta
	_sangue_t += delta
	if _sangue_t < 0.5:
		return
	_sangue_t = 0.0
	var perde := _sangue_por_seg * 0.5
	vida = maxf(1.0 if durabilidade_de_teste else 0.0, vida - perde)
	_sem_dano = 0.0
	Efeitos.numero(get_parent(), global_position + Vector3(randf_range(-0.4, 0.4), 1.7, 0), "-%d" % maxi(1, roundi(perde)), Color(0.9, 0.42, 0.38))
	Efeitos.explosao(get_parent(), global_position + Vector3(0, 1.0, 0), Color(0.7, 0.05, 0.08), 8, 1.8, false)
	if vida <= 0.0:
		_cair()


## Quem acertou por último, pro histórico dizer quem te matou.
var ultimo_agressor := {}


## "visivel" falso = morreu pra algo que não dava pra ver (provável erro do jogo).
func marcar_agressor(quem: Node3D, nome: String, golpe: String) -> void:
	var visivel := is_instance_valid(quem) and quem.is_visible_in_tree() \
		and quem.global_position.distance_to(global_position) < 45.0
	if quem is Lobo and not (quem as Lobo)._modelo.visible:
		visivel = false
	ultimo_agressor = {"nome": nome, "golpe": golpe, "visivel": visivel, "quem": quem}


func _cair() -> void:
	desmontar(false)
	poderes_da_forja.carga_dos_touros = 0.0
	cego = 0.0
	_empurrado = Vector3.ZERO
	_resistindo = 0.0
	_ligeiro = 0.0
	_dispensar_clones()
	_limpar_sombra()
	_encerrar_voo(false)
	_alvo_fixo = null
	combate_arma.cancelar()
	combate_arma.encerrar()
	_fim_do_impulso()
	morto = true
	invulneravel = false
	_folhas_dash.emitting = false
	_sangue_resta = 0.0
	_prendendo = false
	_t_caido = 0.0
	atirando = false
	carregando = false
	carga = 0.0
	_t_tiro = -1.0
	dando_dash = false
	velocity = Vector3.ZERO
	morreu.emit()


func _renascer() -> void:
	morto = false
	_limpar_sombra()
	enraizado = 0.0
	lento = 0.0
	vulneravel = 0.0
	global_position = ponto_inicial
	var casa := Terrenos.indice_de(casa_ativa)
	if casa >= 0 and terrenos.get(casa_ativa, false):          # quem tem terreno volta pra fogueira dele
		global_position = Terrenos.descanso_de(casa) + Vector3(0, 0.1, 1.2)
	_tentar_agachar(false)
	velocity = Vector3.ZERO
	vida = vida_max
	vigor = vigor_max
	exausto = false
	_sem_dano = 100.0
	_combate = 0.0
	renasceu.emit()


# ---------------------------------------------------------------- entrada

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and alvo_em_foco() == null:
		var fator := 1.0
		_yaw -= event.relative.x * SENSIBILIDADE * fator
		_pitch = clampf(_pitch - event.relative.y * SENSIBILIDADE * fator, PITCH_BAIXO, PITCH_CIMA)


## Montado só dá pra andar: nada de arma, habilidade, dash nem mira.
func _sem_combate(i: Dictionary) -> Dictionary:
	if vasculhando:
		i["mov"] = Vector2.ZERO
		i["pular"] = false
		i["correr"] = false
	if _montaria != null:
		for chave in ["dash", "segurar_dash", "esquivar", "atirar", "clique", "especial", "carregar", "prender", "veneno", "chuva",
				"mirar", "agachar", "cancelar", "subir", "descer"]:
			i[chave] = false
	return i


func _ler_intencao() -> Dictionary:
	return _sem_combate(_intencao_crua())


func _intencao_crua() -> Dictionary:
	if em_menu:                       # com a ficha aberta o boneco fica parado
		return {"mov": Vector2.ZERO, "pular": false, "dash": false, "segurar_dash": false, "correr": false, "agachar": false, "esquivar": false, "subir": false, "descer": false, "mirar": false,
			"atirar": false, "clique": false, "carregar": false, "prender": false, "veneno": false,
			"chuva": false, "cancelar": false, "especial": false}
	var habilidade_e := armeiro == null or not armeiro.bloqueia_habilidade_e()
	for npc in get_tree().get_nodes_in_group("npcs"):
		habilidade_e = habilidade_e and not npc.bloqueia_habilidade_e()
	return {
		"mov": Input.get_vector("esquerda", "direita", "frente", "tras"),
		"pular": Input.is_action_just_pressed("pular"),
		"dash": Input.is_action_just_pressed("dash"),
		"segurar_dash": Input.is_action_pressed("dash"),
		"correr": Input.is_action_pressed("correr"),
		"agachar": Input.is_action_just_pressed("agachar"),
		"esquivar": Input.is_action_just_pressed("esquivar"),
		"subir": Input.is_action_pressed("pular"),
		"descer": Input.is_action_pressed("agachar"),
		"mirar": Input.is_action_pressed("mirar") or forcar_mirar,
		"atirar": Input.is_action_pressed("atacar") or forcar_atirar,
		"clique": Input.is_action_just_pressed("atacar"),
		"especial": habilidade_e and Input.is_action_just_pressed("hab_e"),
		"carregar": (habilidade_e and Input.is_action_pressed("hab_e")) or forcar_carregar,
		"prender": Input.is_action_just_pressed("hab_q") or forcar_prender,
		"veneno": Input.is_action_just_pressed("hab_f"),
		"chuva": Input.is_action_just_pressed("hab_r"),
		"cancelar": Input.is_action_just_pressed("mirar"),
		"pocao": _pocao_pedida(),
		"montar": Input.is_action_just_pressed("montar"),
	}


# ---------------------------------------------------------------- simulação

func _physics_process(delta: float) -> void:
	if morto:
		_t_caido += delta
		velocity = Vector3(0, velocity.y - GRAVIDADE * delta, 0)
		move_and_slide()
		if _t_caido >= TEMPO_CAIDO:
			_renascer()
		return
	_aplicar(_ler_intencao(), delta)
	move_and_slide()
	_nao_ficar_debaixo_do_chao()
	cego = maxf(0.0, cego - delta)
	if _empurrado.length() > 0.2:
		move_and_collide(_empurrado * delta)
		_empurrado = _empurrado.move_toward(Vector3.ZERO, 42.0 * delta)


## Rede de segurança: se algum encontro com a colisão jogar o personagem pra baixo do relevo,
## ele volta pra cima do chão em vez de ficar vendo o mundo por baixo.
func _nao_ficar_debaixo_do_chao() -> void:
	if not Relevo.dentro_do_mundo(global_position):
		return
	var chao := Relevo.altura(global_position.x, global_position.z)
	if global_position.y < chao - 2.5:
		global_position.y = chao + 0.6
		velocity.y = 0.0


func _pocao_pedida() -> String:
	for n in 4:
		if Input.is_action_just_pressed("pocao_%d" % (n + 1)):
			return pocoes.keys()[n]
	return ""


func beber(id: String) -> bool:
	if morto or _espera_pocao > 0.0 or pocoes.get(id, 0) <= 0:
		return false
	pocoes[id] -= 1
	_espera_pocao = 1.5
	match id:
		"vida":
			var cura := 65.0 + vida_max * 0.15
			vida = minf(vida_max, vida + cura)
			_sangue_resta = 0.0
			Efeitos.numero(get_parent(), global_position + Vector3.UP * 2.1, "+%d" % roundi(cura), Color("#8fe08f"))
		"foco":
			foco = minf(1.0, foco + 0.5)
			vigor = minf(vigor_max, vigor + 50.0)
		"resistencia":
			_resistindo = 20.0
		"velocidade":
			_ligeiro = 18.0
	var cor: Color = {"vida": Color("#ff6b6b"), "foco": Color("#6fc3ff"), "resistencia": Color("#d9b45b"), "velocidade": Color("#8fe08f")}[id]
	Efeitos.explosao(get_parent(), global_position + Vector3.UP, cor, 18, 2.0, false)
	Efeitos.onda(get_parent(), global_position + Vector3.UP * 0.2, Vector3.UP, cor, 1.4, 0.35)
	Som.tocar(self, "nivel", -12.0, 0.2)
	Progresso.salvar(self)
	return true


func comprar_pocao(id: String) -> String:
	var preco: int = Comerciante.POCOES[id][2]
	if pocoes[id] >= Comerciante.MAXIMO_DE_POCOES:
		return "Você já carrega %d dessa. Beba uma antes." % pocoes[id]
	if moedas < preco:
		return "Faltam %d moedas." % (preco - moedas)
	moedas -= preco
	pocoes[id] += 1
	Progresso.salvar(self)
	return "%s na bolsa." % Comerciante.POCOES[id][0]


func melhorar_peca(espaco: String) -> String:
	var peca: Dictionary = equipamento.get(espaco, {})
	if peca.is_empty() or int(peca.get("melhoria", 0)) >= Itens.MELHORIA_MAXIMA:
		return "Essa não dá."
	var custo := Itens.custo_de_melhoria(peca)
	if moedas < custo["moedas"] or minerio < custo["minerio"]:
		return "Precisa de %d moedas e %d de minério." % [custo["moedas"], custo["minerio"]]
	moedas -= custo["moedas"]
	minerio -= custo["minerio"]
	Itens.melhorar(peca)
	_recalcular()
	Progresso.salvar(self)
	Som.tocar(self, "acerto", -4.0, 0.1)
	return "Pronto: %s +%d." % [peca["nome"], peca["melhoria"]]


# ---------------------------------------------------------------- montaria

func montado() -> bool:
	return _montaria != null


## G: se está montado, desce; senão chama a montaria escolhida e monta.
func alternar_montaria() -> void:
	if _montaria != null:
		desmontar()
		return
	if montaria_ativa.is_empty() or not montarias.get(montaria_ativa, false):
		avisar.emit("Tu ainda não tem montaria. O estábulo fica logo depois do portão sul de Oakhaven.", Color("#f4bd88"))
		return
	montar_em(montaria_ativa)


func montar_em(id: String) -> bool:
	if _montaria != null or morto or em_menu or _cd_montaria > 0.0 or nuvem != null:
		return false
	if _combate > 0.0:
		avisar.emit("Não dá pra montar no meio da luta.", Color("#f4bd88"))
		return false
	if not Montaria.TODAS.has(id) or not montarias.get(id, false):
		return false
	combate_arma.cancelar()
	combate_arma.encerrar()
	_fim_do_impulso()
	_limpar_sombra()
	_dispensar_clones()
	agachado = false
	_tentar_agachar(false)
	atirando = false
	carregando = false
	carga = 0.0
	_montaria = Montaria.new()
	_montaria.especie = id
	visual.add_child(_montaria)
	boneco.position.y = Montaria.ALTURA_DA_SELA
	Efeitos.explosao(get_parent(), global_position + Vector3.UP * 0.6, Color("#e8dcc0"), 16, 2.0, false)
	Som.tocar(self, "pulo", -4.0)
	_cd_montaria = 0.6
	return true


func desmontar(com_efeito := true) -> void:
	if _montaria == null:
		return
	_montaria.queue_free()
	_montaria = null
	boneco.position.y = 0.0
	_cd_montaria = 0.6
	if com_efeito:
		Efeitos.explosao(get_parent(), global_position + Vector3.UP * 0.6, Color("#e8dcc0"), 12, 1.6, false)


# ---------------------------------------------------------------- dons dos acessórios

## Soma da força do dom "id" nas peças vestidas (0 se nenhuma tem).
func dom(id: String) -> float:
	var total := 0.0
	for peca: Dictionary in equipamento.values():
		if Dons.da_peca(peca) == id:
			total += Dons.forca(peca)
	return total


## Um número do dom (as chaves "n" e "m" de Dons.numeros), somado nas peças vestidas.
func numero_do_dom(id: String, chave := "n") -> float:
	var total := 0.0
	for peca: Dictionary in equipamento.values():
		if Dons.da_peca(peca) == id:
			total += Dons.numeros(id, Dons.forca(peca), peca["raridade"]).get(chave, 0.0)
	return total


func _bonus_dos_dons(chave: String) -> float:
	match chave:
		"critico":
			return numero_do_dom("olho_certeiro") * 0.01
		"defesa":
			return numero_do_dom("pele_de_pedra") * 0.01
		"velocidade":
			return numero_do_dom("passo_de_vento") * 0.01
	return 0.0


## O dash e a esquiva não custam nada com "Pés de vento" ou "Fôlego de dragão".
func _custo_dash(base: float) -> float:
	return 0.0 if dom("dash_infinito") > 0.0 or dom("folego_infinito") > 0.0 else base


func furtividade() -> float:
	return 1.0 - minf(0.55, numero_do_dom("sombra") * 0.01)


func velocidade_de_busca() -> float:
	return 1.0 + numero_do_dom("olhos_do_cacador") * 0.01


func alcance_de_pegar() -> float:
	return 1.0 + numero_do_dom("olhos_do_cacador") * 0.01


## Moedas que um inimigo derrotado dá a esse jogador (dom "Fortuna").
func com_fortuna(moedas: int) -> int:
	return roundi(moedas * (1.0 + 0.01 * numero_do_dom("fortuna")))


func _ao_abater(_quem: String) -> void:
	var cura := numero_do_dom("sede_de_sangue")
	if cura > 0.0 and not morto:
		vida = minf(vida_max, vida + vida_max * cura * 0.01)
		Efeitos.numero(get_parent(), global_position + Vector3(0, 2.2, 0), "+%d vida" % roundi(vida_max * cura * 0.01), Color("#ff7a7a"))


func _usar_segunda_chance() -> void:
	var melhor: Dictionary = {}
	for peca: Dictionary in equipamento.values():
		if Dons.da_peca(peca) == "segunda_chance":
			melhor = peca
	var n := Dons.numeros("segunda_chance", Dons.forca(melhor), melhor["raridade"])
	_segunda_chance = n["m"]
	vida = vida_max * n["n"] * 0.01
	_sem_dano = 0.0
	invulneravel = true
	get_tree().create_timer(1.2).timeout.connect(func(): invulneravel = false if not dando_dash else invulneravel)
	avisar.emit("Segunda chance!", Color("#ffe9a0"))
	Efeitos.onda(get_parent(), global_position + Vector3.UP * 0.2, Vector3.UP, Color("#ffe9a0"), 4.0, 0.6)
	Efeitos.explosao(get_parent(), global_position + Vector3.UP, Color("#ffe9a0"), 30, 3.5, false)
	Som.tocar(self, "nivel", -4.0, 0.0)


func _aplicar(i: Dictionary, delta: float) -> void:
	_resistindo = maxf(0.0, _resistindo - delta)
	_ligeiro = maxf(0.0, _ligeiro - delta)
	_segunda_chance = maxf(0.0, _segunda_chance - delta)
	_cd_montaria = maxf(0.0, _cd_montaria - delta)
	if i.get("montar", false) and not em_menu:
		alternar_montaria()
	if dom("dash_infinito") > 0.0:
		recarga_dash = 0.0
		_recarga_esquiva = 0.0
	var regeneracao := numero_do_dom("regeneracao")
	if regeneracao > 0.0 and vida < vida_max:
		vida = minf(vida_max, vida + vida_max * 0.01 * regeneracao * (0.35 if _combate > 0.0 else 1.0) * delta)
	_espera_pocao = maxf(0.0, _espera_pocao - delta)
	if i.get("pocao", "") != "" and not em_menu:
		beber(i["pocao"])
	poderes_da_forja.passar_tempo(delta)
	_recarga_esquiva = maxf(0.0, _recarga_esquiva - delta)
	var selecionando_sombra := is_instance_valid(mira_sombra)
	if selecionando_sombra:
		mira_sombra.marcar()
		if i["clique"]:
			_confirmar_sombra()
		elif i["cancelar"] or i["dash"] or em_menu:
			_limpar_sombra()
		i["atirar"] = false
		i["clique"] = false
		i["dash"] = false
		i["cancelar"] = false
		i["esquivar"] = false
	elif not sem_arma and arma in ["espada", "adaga"] and i["cancelar"]:
		_alvo_fixo = buscar_alvo() if alvo_em_foco() == null else null
	_atualizar_camera_alvo(delta)
	_aviso_espera = maxf(0.0, _aviso_espera - delta)
	if not sem_arma:
		_filtrar_ataques(i)
	combate_arma.passar_tempo(delta)
	if arco_classico() and not sem_arma:
		_escolher_area(i, delta)
	mirando = not sem_arma and arma == "arco" and caminho["arco"] != "besteiro" and i["mirar"]
	var mov: Vector2 = i["mov"]
	var dir := Basis(Vector3.UP, _yaw) * Vector3(mov.x, 0.0, mov.y)
	if dir.length() > 1.0:
		dir = dir.normalized()

	recarga_dash = maxf(0.0, recarga_dash - delta)
	recarga_carregada = maxf(0.0, recarga_carregada - delta)
	recarga_prender = maxf(0.0, recarga_prender - delta)
	recarga_veneno = maxf(0.0, recarga_veneno - delta)
	foco = minf(1.0, foco + delta * (1.0 + 0.08 * atributos["foco"]) / FOCO_TEMPO)
	_processar_sangue(delta)
	if morto:
		return
	_combate = maxf(0.0, _combate - delta)
	_sem_dano += delta
	if _sem_dano > SEM_DANO_PRA_CURAR:
		vida = minf(vida_max, vida + CURA_POR_SEG * delta)

	_atualizar_mobilidade(delta)
	if i["agachar"] and is_on_floor() and not dando_dash and nuvem == null:
		_tentar_agachar(not agachado)
	enraizado = maxf(0.0, enraizado - delta)
	lento = maxf(0.0, lento - delta)
	vulneravel = maxf(0.0, vulneravel - delta)
	if not arco_classico() and not dando_dash and not selecionando_sombra:
		combate_arma.atualizar(i, delta)
	# agachado, o Shift, o Alt e o pulo levantam primeiro
	if agachado and (i["dash"] or i["esquivar"] or i["pular"]) and is_on_floor():
		_tentar_agachar(false)
	if enraizado <= 0.0 and not dando_dash and not agachado:
		if i["esquivar"] and nuvem == null and is_on_floor() and _recarga_esquiva <= 0.0 and vigor >= 13.0:
			_iniciar_dash(dir, true)
		elif i["dash"]:
			_mobilidade(dir)

	if nuvem != null:
		_voar(dir, i, delta)
		return

	if _t_impulso > 0.0:
		_t_impulso -= delta
		velocity = Vector3(_vel_impulso.x, 0.0 if is_on_floor() else velocity.y - GRAVIDADE * delta, _vel_impulso.z)
		visual.rotation.y = lerp_angle(visual.rotation.y, _yaw, minf(1.0, 18.0 * delta))
		if _t_impulso <= 0.0:
			_t_impulso = 0.0
			_fim_do_impulso()
		return

	if _t_patins > 0.0:
		_patinar(dir, delta)
		return

	if dando_dash:
		_t_dash += delta
		var duracao := 0.22 if _esquiva_comum else classe.dash_duracao
		var velocidade_dash := 13.5 if _esquiva_comum else classe.dash_velocidade
		var f := smoothstep(0.0, duracao, _t_dash)
		var impulso := velocidade_dash * lerpf(1.22, 0.67, f)
		velocity = Vector3(_dir_dash.x * impulso, 0.0, _dir_dash.z * impulso)
		if _t_dash >= duracao:
			dando_dash = false
			invulneravel = false
			_folhas_dash.emitting = false
			if _esquiva_comum:
				_recarga_esquiva = poderes_da_forja.esquiva(self, 1.15)
			else:
				recarga_dash = classe.dash_recarga
			velocity *= 0.53
			if arma == "espada" and not _esquiva_comum:
				combate_arma.concluir_investida()
		return

	if arco_classico() and not sem_arma:
		_usar_arco(i, delta)
	if enraizado > 0.0:
		dir = Vector3.ZERO
	_mover(dir, i["correr"], delta)
	if _alvo_fixo or (not arco_classico() and combate_arma.executando()):
		visual.rotation.y = lerp_angle(visual.rotation.y, _yaw, minf(1.0, 18.0 * delta))

	if is_on_floor():
		velocity.y = VEL_PULO if i["pular"] and not agachado else 0.0
		_pulo_dom = true
		if i["pular"] and not agachado:
			Som.tocar(self, "pulo", -6.0)
	else:
		if i["pular"] and _pulo_dom and nuvem == null and dom("salto_duplo") > 0.0:
			_pulo_dom = false
			velocity.y = VEL_PULO * 0.92
			boneco.saltar_de_novo()
			Som.tocar(self, "pulo", -3.0)
			Efeitos.onda(get_parent(), global_position, Vector3.UP, Color("#c8f0ff"), 0.8, 0.24)
		velocity.y -= GRAVIDADE * delta


## Tira do pedido o que ainda não pode: habilidade não liberada, ou atacar voando.
func _filtrar_ataques(i: Dictionary) -> void:
	for tecla in LIBERA:
		var pedida: bool = i["especial"] or i["carregar"] if tecla == "especial" else i[tecla]
		if pedida and not liberada(tecla):
			_avisar_uma_vez("%s ainda está travado: gaste pontos na aba Maestria (Tab)" % LETRA[tecla])
			i[tecla] = false
	# atacar do alto carrega a nuvem: golpes mais fortes, mas ela dura pouco
	if nuvem != null and not nuvem.carregada and (i["atirar"] or i["especial"] or i["prender"] or i["veneno"] or i["chuva"]):
		nuvem.carregar()
		avisar.emit("Nuvem carregada: +%d%% de dano por %d s" % [roundi(BONUS_DA_NUVEM * 100), roundi(nuvem.tempo)], Color("#9fc4ff"))


func _avisar_uma_vez(texto: String) -> void:
	if _aviso_espera > 0.0:
		return
	_aviso_espera = 1.6
	avisar.emit(texto, Color(0.85, 0.85, 0.8))


## Desliza no gelo: rápido, mas a curva é aberta.
func _patinar(dir: Vector3, delta: float) -> void:
	_t_patins -= delta
	if dir.length() > 0.1:
		var giro := _rumo_patins.signed_angle_to(dir.normalized(), Vector3.UP)
		_rumo_patins = _rumo_patins.rotated(Vector3.UP, clampf(giro, -2.0 * delta, 2.0 * delta))
	var vel := 0.0 if enraizado > 0.0 else 12.0
	velocity = Vector3(_rumo_patins.x * vel, 0.0 if is_on_floor() else velocity.y - GRAVIDADE * delta, _rumo_patins.z * vel)
	visual.rotation.y = lerp_angle(visual.rotation.y, atan2(-_rumo_patins.x, -_rumo_patins.z), minf(1.0, 16.0 * delta))
	_t_trilha -= delta
	if _t_trilha <= 0.0:
		_t_trilha = 0.05
		var placa := MeshInstance3D.new()
		placa.mesh = MundoBase.cilindro_mesh(0.55, 0.55, 0.03, 7)
		placa.material_override = Efeitos.material_luz(Color("#a8e6ff"), 0.55)
		get_parent().add_child(placa)
		placa.global_position = Vector3(global_position.x, global_position.y + 0.03, global_position.z)
		var t := placa.create_tween()
		t.tween_interval(0.7)
		t.tween_property(placa, "transparency", 1.0, 0.7)
		t.tween_callback(placa.queue_free)


func _tentar_agachar(baixo: bool) -> void:
	if not baixo and not _espaco_para_capsula(global_position):
		return
	agachado = baixo
	var altura := ALTURA_AGACHADO if agachado else ALTURA_EM_PE
	(_corpo_colisao.shape as CapsuleShape3D).height = altura
	_corpo_colisao.position.y = altura / 2.0


func _espaco_para_capsula(onde: Vector3) -> bool:
	var forma := CapsuleShape3D.new()
	forma.height = ALTURA_EM_PE
	forma.radius = 0.43
	var teste := PhysicsShapeQueryParameters3D.new()
	teste.shape = forma
	teste.transform = Transform3D(Basis.IDENTITY, onde + Vector3.UP * (ALTURA_EM_PE / 2.0 + 0.06))
	teste.exclude = [get_rid()]
	teste.collision_mask = collision_mask
	return get_world_3d().direct_space_state.intersect_shape(teste, 1).is_empty()


func _mobilidade(dir: Vector3) -> void:
	if nuvem != null:
		return                          # voando, o Shift desce (ver _voar)
	if recarga_dash > 0.0 or vigor < _custo_dash(classe.dash_custo):
		return
	if sem_arma:
		_iniciar_dash(dir)
		return
	if combate_arma.mobilidade(dir):
		return
	match arma:
		"arco":
			if is_on_floor():
				_iniciar_dash(dir)
			elif _pulo_extra:
				velocity.y = VEL_PULO * 0.87
				vigor -= _custo_dash(classe.dash_custo)
				_pulo_extra = false
				boneco.saltar_de_novo()
				Som.tocar(self, "pulo", -3.0)
				Efeitos.onda(get_parent(), global_position, Vector3.UP, classe.dash_cor, 0.8, 0.24)
		"espada":
			_iniciar_dash(Vector3.FORWARD.rotated(Vector3.UP, _yaw))
		"adaga":
			_alvo_fixo = null
			combate_arma.cancelar()
			mira_sombra = MiraSombra.new()
			mira_sombra.jogador = self
			get_parent().add_child(mira_sombra)
			mira_sombra.marcar()
		"cajado":
			combate_arma.cancelar()
			vigor -= _custo_dash(classe.dash_custo)
			if caminho["cajado"] == "glacial":
				_t_patins = 1.5
				_rumo_patins = dir.normalized() if dir.length() > 0.1 else Vector3.FORWARD.rotated(Vector3.UP, _yaw)
				recarga_dash = 7.0
				Som.tocar(self, "dash", -4.0)
				return
			nuvem = NuvemVoo.new()
			add_child(nuvem)
			_voo_iniciou = true
			_descida = 0.0


func _confirmar_sombra() -> void:
	if mira_sombra.destino == null or vigor < _custo_dash(classe.dash_custo) or enraizado > 0.0:
		return
	var destino: Vector3 = mira_sombra.destino
	if destino.distance_to(global_position) > MiraSombra.RAIO or not _espaco_para_capsula(destino):
		return
	Efeitos.explosao(get_parent(), global_position + Vector3.UP * 0.6, classe.dash_cor, 14, 1.9, false)
	teletransportar(destino)
	Efeitos.explosao(get_parent(), global_position + Vector3.UP * 0.6, classe.dash_cor, 14, 1.9, false)
	vigor -= _custo_dash(classe.dash_custo)
	recarga_dash = 7.0
	_limpar_sombra()


func superficie_segura(de: Vector3, ate: Vector3) -> Variant:
	var q := PhysicsRayQueryParameters3D.create(de, ate, CAMADA_MUNDO | CAMADA_VEGETACAO)
	var batida := get_world_3d().direct_space_state.intersect_ray(q)
	if batida.is_empty() or batida.normal.y < 0.62:
		return null
	var destino: Vector3 = batida.position + Vector3.UP * 0.045
	if Relevo.dentro_do_mundo(global_position) and not Relevo.dentro_do_mundo(destino):
		return null
	return destino if _espaco_para_capsula(destino) else null


func teletransportar(onde: Vector3) -> void:
	global_position = onde
	velocity = Vector3.ZERO
	reset_physics_interpolation()


func _voar(dir: Vector3, i: Dictionary, delta: float) -> void:
	nuvem.tempo -= delta
	if nuvem.tempo <= 0.0:
		_encerrar_voo()
		return
	# Shift baixa o voo: um toque desce um pouco, segurando desce até pousar (o C também)
	if i["dash"] and not _voo_iniciou:
		_descida = DEGRAU_DO_VOO
	if i["subir"]:
		_descida = 0.0
	var baixando: bool = i["descer"] or i["segurar_dash"] or _descida > 0.0
	if _voo_iniciou and not i["descer"]:
		baixando = false                    # o toque que sobe na nuvem não conta como descer
	var subida := 3.9 if i["subir"] or (_voo_iniciou and not baixando) else (-4.0 if baixando else 0.0)
	if baixando:
		_descida = maxf(0.0, _descida - 4.0 * delta)
	var solo := Relevo.altura(global_position.x, global_position.z)
	if not baixando and global_position.y < solo + 1.1:
		subida = maxf(subida, 2.5)                 # a nuvem acompanha o morro
	var teto := solo + nuvem.teto()
	if global_position.y >= teto and subida >= 0:
		subida = clampf((teto - global_position.y) * 4.0, -3.5, subida)
	if subida < 0.0 and is_on_floor():
		_encerrar_voo()
		return
	if global_position.y > solo + 0.9:
		_voo_iniciou = false
	if enraizado > 0.0:
		dir = Vector3.ZERO
		subida = 0.0
	var vel := dir * 7.2
	# a nuvem não passa por cima das paredes entre as regiões
	if Relevo.dentro_do_mundo(global_position) and not Relevo.dentro_do_mundo(global_position + vel * 0.25):
		vel = Vector3.ZERO
	velocity = velocity.move_toward(Vector3(vel.x, subida, vel.z), 29.0 * delta)
	if dir.length_squared() > 0.04:
		visual.rotation.y = lerp_angle(visual.rotation.y, atan2(-dir.x, -dir.z), minf(1.0, 14.0 * delta))


func _encerrar_voo(com_recarga := true) -> void:
	if is_instance_valid(nuvem):
		nuvem.queue_free()
		nuvem = null
		if com_recarga:
			recarga_dash = 27.0
	_voo_iniciou = false


func _atualizar_mobilidade(_delta: float) -> void:
	if is_on_floor():
		_pulo_extra = true


func _dispensar_clones() -> void:
	if is_inside_tree():
		get_tree().call_group("clones_da_sombra", "sumir")


func _limpar_sombra() -> void:
	if is_instance_valid(mira_sombra):
		mira_sombra.queue_free()
		mira_sombra = null


func alvo_em_foco() -> Lobo:
	if not is_instance_valid(_alvo_fixo) or not _alvo_fixo._vivo():
		return null
	return _alvo_fixo


func buscar_alvo(alcance := 20.0) -> Lobo:
	var direcao := -camera.global_basis.z
	var de := camera.global_position
	var melhor: Lobo
	var nota := -1.0
	for alvo: Lobo in Alvos.perto(get_parent(), global_position, alcance):
		if not combate_arma.linha_livre(global_position, alvo.global_position):
			continue
		var delta := alvo.global_position + Vector3.UP * 0.8 - de
		var foco_alvo := direcao.dot(delta.normalized())
		var atual := foco_alvo - delta.length() * 0.004
		if foco_alvo >= 0.78 and atual > nota:
			melhor = alvo
			nota = atual
	return melhor


func fixar_alvo(alvo: Lobo) -> void:
	_alvo_fixo = alvo


func virar_para(onde: Vector3) -> void:
	var dir := onde - global_position
	_yaw = atan2(-dir.x, -dir.z)
	visual.rotation.y = _yaw


func _atualizar_camera_alvo(delta: float) -> void:
	var alvo := alvo_em_foco()
	if alvo == null or global_position.distance_to(alvo.global_position) > 24.0:
		_alvo_fixo = null
		return
	var dir := alvo.global_position + Vector3.UP * 0.68 - pivo.global_position
	_yaw = lerp_angle(_yaw, atan2(-dir.x, -dir.z), minf(1.0, 13.0 * delta))
	var altura := sqrt(dir.x * dir.x + dir.z * dir.z)
	_pitch = lerpf(_pitch, clampf(atan2(dir.y, altura), -0.71, 0.29), minf(1.0, 8.0 * delta))


func _iniciar_dash(dir: Vector3, comum := false) -> void:
	_esquiva_comum = comum
	combate_arma.cancelar()
	_fim_do_impulso()
	var d := dir
	if d.length() < 0.1:
		var frente := Basis(Vector3.UP, _yaw) * Vector3.FORWARD
		d = -frente if classe.dash_para_tras_parado and not comum else frente
	d.y = 0.0
	_dir_dash = d.normalized()
	if comum or arma == "arco" or arma == "adaga" or sem_arma:
		boneco.rolar(visual.global_basis.inverse() * _dir_dash)
	else:
		visual.rotation.y = atan2(-_dir_dash.x, -_dir_dash.z)
		boneco.golpear("investida" if arma == "espada" else "passo")
	vigor -= _custo_dash(13.0 if comum else classe.dash_custo)
	_tempo_sem_gastar = 0.0
	dando_dash = true
	correndo = false
	_t_dash = 0.0
	invulneravel = comum or classe.dash_invulneravel
	_folhas_dash.emitting = arma == "arco" and not comum
	Som.tocar(self, "dash", -4.0)
	# o dash cancela o tiro e a carga (sem gastar a recarga)
	_prendendo = false
	_t_tiro = -1.0
	atirando = false
	carregando = false
	carga = 0.0


func _mover(dir: Vector3, quer_correr: bool, delta: float) -> void:
	var com_arco := atirando or carregando
	var parado := dir.length() <= 0.1

	# cansou: só volta a correr depois de recuperar o fôlego (sem engasgar)
	if vigor <= 1.0:
		exausto = true
	elif exausto and vigor >= vigor_max * FOLEGO_PRA_CORRER:
		exausto = false
	correndo = quer_correr and not agachado and not parado and not exausto and not mirando and not com_arco and combate_arma.pode_correr()

	var vel := (vel_corrida if correndo else vel_corrida * FATOR_ANDAR) * (1.0 + clampf(bonus("passo"), -0.20, 0.05))
	if _ligeiro > 0.0:
		vel *= 1.2
	if agachado:
		vel *= 0.49
	if mirando or com_arco:
		vel *= 0.65
	if lento > 0.0:
		vel *= 0.6
	vel *= combate_arma.velocidade_mult()
	if _montaria != null:
		vel *= Montaria.TODAS[_montaria.especie]["mult"]
	var alvo := dir * vel
	var acel := ACELERACAO if is_on_floor() else ACELERACAO * 0.4
	velocity.x = move_toward(velocity.x, alvo.x, acel * delta)
	velocity.z = move_toward(velocity.z, alvo.z, acel * delta)

	if correndo and _combate > 0.0 and dom("folego_infinito") <= 0.0 and _montaria == null:
		vigor -= CUSTO_CORRIDA_POR_SEG * delta
		_tempo_sem_gastar = 0.0
	else:
		_tempo_sem_gastar += delta
		if _tempo_sem_gastar > ATRASO_REGEN:
			vigor += REGEN_VIGOR_POR_SEG * delta
	vigor = clampf(vigor, 0.0, vigor_max)

	if mirando or com_arco:
		visual.rotation.y = lerp_angle(visual.rotation.y, _yaw, minf(1.0, 20.0 * delta))
	elif not parado:
		visual.rotation.y = lerp_angle(visual.rotation.y, atan2(-dir.x, -dir.z), minf(1.0, 14.0 * delta))


# ---------------------------------------------------------------- arco

func _usar_arco(i: Dictionary, delta: float) -> void:
	_soltando = maxf(0.0, _soltando - delta)
	_pausa_tiro = maxf(0.0, _pausa_tiro - delta)

	# --- flecha carregada (E) ---
	# o E vale assim que a flecha comum já saiu (não espera a recuperação)
	if i["carregar"] and recarga_carregada <= 0.0 and (_t_tiro < 0.0 or _soltou):
		if _t_tiro >= 0.0:
			_pausa_tiro = maxf(_pausa_tiro, TIRO_TOTAL - _t_tiro)    # a recuperação continua contando
		_t_tiro = -1.0
		_tiro_pedido = false
		if not carregando:
			if is_instance_valid(_som_carga):
				_som_carga.queue_free()
			_som_carga = AudioStreamPlayer.new()
			_som_carga.stream = load(Som.PASTA + "carga.wav")
			_som_carga.volume_db = -6.0
			add_child(_som_carga)
			_som_carga.play()
		carregando = true
		var antes := carga
		carga = minf(1.0, carga + delta * (1.0 + 0.03 * atributos["mira"]) / CARGA_TEMPO)
		if carga >= 1.0 and antes < 1.0:
			Som.tocar(self, "carga_pronta", -4.0, 0.0)
	elif carregando:
		carregando = false
		if carga >= CARGA_MINIMA:
			_disparar(carga)
			recarga_carregada = CARGA_RECARGA
			_soltando = 0.3
		carga = 0.0

	# --- flecha comum (clique; segurando, repete) ---
	# clique durante a recuperação fica guardado pro próximo tiro
	if i["clique"] and _t_tiro >= TIRO_PUXAR:
		_tiro_pedido = true
	if not carregando and is_instance_valid(_som_carga):
		_som_carga.queue_free()
	# --- flecha que prende (Q): usa o mesmo movimento de puxar ---
	if i["prender"] and recarga_prender <= 0.0 and not carregando and not _prendendo and (_t_tiro < 0.0 or _soltou):
		_prendendo = true
		_t_tiro = 0.0
		_soltou = false
		_tiro_pedido = false
		Som.tocar(self, "arco_puxar", -4.0)
	if _t_tiro < 0.0 and _pausa_tiro <= 0.0 and not carregando and (_tiro_pedido or i["clique"] or i["atirar"]):
		_t_tiro = 0.0
		_soltou = false
		_tiro_pedido = false
		Som.tocar(self, "arco_puxar", -8.0)
	if _t_tiro >= 0.0:
		_t_tiro += delta
		if not _soltou and _t_tiro >= TIRO_PUXAR:
			_soltou = true
			if _prendendo:
				_disparar(0.0, true)
				_prendendo = false
				recarga_prender = PRENDER_RECARGA
			else:
				_disparar(0.0)
		if _t_tiro >= TIRO_TOTAL:
			_t_tiro = -1.0
	atirando = _t_tiro >= 0.0 or _soltando > 0.0


## Quanto a carga multiplica o dano.
static func multiplicador_carga(c: float) -> float:
	if c >= 1.0:
		return 3.0
	if c >= CARGA_FORTE:
		return 2.5
	if c >= CARGA_FORCA:
		return 2.0
	return 1.0 + c


## Ponto do mundo que está no meio da tela (onde a mira aponta).
## Com a câmera de lado (arco mirando) o ponto de mira sai do olhar do personagem; senão, do centro da tela.
func _mira_de_lado() -> bool:
	return _orbita > 0.05


## Onde a mira aparece na tela: no centro, ou (câmera de lado) no ponto onde a flecha vai cair.
func centro_da_mira(tela: Vector2) -> Vector2:
	if not _mira_de_lado():
		return tela / 2.0
	var p := ponto_mirado()
	if camera.is_position_behind(p):
		return tela / 2.0
	return camera.unproject_position(p).clamp(Vector2(40, 40), tela - Vector2(40, 40))


func ponto_mirado(mascara: int = Flecha.MASCARA) -> Vector3:
	var centro := get_viewport().get_visible_rect().size / 2.0
	var origem := camera.project_ray_origin(centro)
	var direcao := camera.project_ray_normal(centro)
	if _mira_de_lado():
		origem = global_position + Vector3(0, 1.45, 0)
		direcao = Basis.from_euler(Vector3(_pitch, _yaw, 0.0), EULER_ORDER_YXZ) * Vector3.FORWARD
	# o raio começa na altura do personagem: o que está entre a câmera e ele não conta
	var avanco := 0.5 if _mira_de_lado() else maxf(0.0, (global_position + Vector3(0, 1.4, 0) - origem).dot(direcao)) + 0.5
	var consulta := PhysicsRayQueryParameters3D.create(origem + direcao * avanco, origem + direcao * 120.0, mascara)
	consulta.collide_with_areas = true
	consulta.exclude = [get_rid()]
	var batida := get_world_3d().direct_space_state.intersect_ray(consulta)
	if batida:
		return batida["position"]
	return origem + direcao * 60.0


## Pra onde lançar de "de" pra cair exatamente em "ate", contando a gravidade.
static func direcao_de_tiro(de: Vector3, ate: Vector3, v: float, g: float) -> Vector3:
	var d := ate - de
	var plano := Vector2(d.x, d.z).length()
	if plano < 0.5:
		return d.normalized()
	var v2 := v * v
	var dentro := v2 * v2 - g * (g * plano * plano + 2.0 * d.y * v2)
	if dentro < 0.0:
		return d.normalized()      # longe demais: vai reto
	var angulo := atan((v2 - sqrt(dentro)) / (g * plano))
	return Vector3(d.x, 0, d.z).normalized() * cos(angulo) + Vector3.UP * sin(angulo)


## F e R: primeiro aparece onde vai cair; o clique lança, o botão direito cancela.
func _escolher_area(i: Dictionary, _delta: float) -> void:
	var pedido := ""
	if i["veneno"] and recarga_veneno <= 0.0:
		pedido = "veneno"
	elif i["chuva"] and foco >= 1.0:
		pedido = "chuva"
	if pedido != "":
		area_mira = "" if area_mira == pedido else pedido
		_marca.visible = false
		if area_mira != "":
			var raio := (VENENO_RAIO if area_mira == "veneno" else CHUVA_RAIO) * tamanho_mult()
			_marca.scale = Vector3.ONE * raio
	if area_mira == "":
		_marca.visible = false
		return

	var onde := ponto_mirado()
	var longe := Vector3(onde.x - global_position.x, 0, onde.z - global_position.z)
	longe = longe.limit_length(ALCANCE_AREA * alcance_mult())
	onde = Vector3(global_position.x + longe.x, 0.12, global_position.z + longe.z)
	_marca.visible = true
	_marca.global_position = onde
	if i["clique"]:
		_lancar_area(onde)
	if i["clique"] or i["cancelar"]:
		area_mira = ""
		_marca.visible = false
	# enquanto escolhe, o mouse não atira nem mira
	i["clique"] = false
	i["atirar"] = false
	i["mirar"] = false


func _lancar_area(onde: Vector3) -> void:
	var area := AreaAtiva.new()
	area.tipo = area_mira
	var base := DANO_FLECHA * multiplicador_dano()
	if area_mira == "veneno":
		area.raio = VENENO_RAIO * tamanho_mult()
		area.dano = base * 0.2
		recarga_veneno = VENENO_RECARGA
		Som.tocar(self, "arco_soltar", -4.0)
	else:
		area.raio = CHUVA_RAIO * tamanho_mult()
		area.duracao = 4.0
		area.intervalo = 0.4
		area.dano = base * 0.55
		foco = 0.0
		tremer(0.08)
		Som.tocar(self, "explosao", -8.0)
	area.position = Vector3(onde.x, Relevo.altura(onde.x, onde.z), onde.z)
	get_parent().add_child(area)


func _disparar(c: float, prende := false) -> void:
	var frente := Basis(Vector3.UP, _yaw) * Vector3.FORWARD
	var direita := Basis(Vector3.UP, _yaw) * Vector3.RIGHT
	var saida := global_position + Vector3(0, 1.35, 0) + frente * 0.55 + direita * 0.12
	var vel: float = VEL_FLECHA * (1.0 + c * 0.45) * (1.0 + 0.04 * atributos["mira"]) * alcance_mult()
	var gravidade := Flecha.GRAVIDADE_SUPER if c >= 1.0 else Flecha.GRAVIDADE
	var direcao := direcao_de_tiro(saida, ponto_mirado(), vel, gravidade)

	var flecha := Flecha.new()
	var critico: bool = foi_critico()
	flecha.velocidade = direcao * vel
	flecha.dano = DANO_FLECHA * multiplicador_dano() * (1.0 if c <= 0.0 else multiplicador_carga(c))
	if critico:
		flecha.dano *= 1.6
	flecha.dono = get_rid()
	flecha.arqueiro = self
	flecha.bonus_longe = bonus("longe")
	flecha.origem = saida
	flecha.carga = 0.3 if prende else c            # a que prende solta folhas
	flecha.enredar = nivel if prende else 0
	flecha.super_flecha = c >= 1.0
	flecha.risco_de_luz = prende
	flecha.position = saida
	get_parent().add_child(flecha)
	flechas_disparadas += 1
	Som.tocar(self, "arco_soltar", -4.0 + c * 4.0, 0.12)
	if c >= 1.0:
		Som.tocar(self, "explosao", -8.0)

	if c >= CARGA_FORCA:
		var cor := Efeitos.cor_da_carga(c)
		Efeitos.onda(get_parent(), saida + direcao * 0.4, direcao, cor, 0.6 + c * 0.7, 0.25)
		tremer(0.03 + c * 0.07)
		_soco = c * 6.0


# ---------------------------------------------------------------- câmera e desenho

func _process(delta: float) -> void:
	var t := clampf(SUAVIDADE_CAMERA * delta, 0.0, 1.0)
	var fov_alvo := FOV_NORMAL
	if dando_dash:
		fov_alvo = FOV_NORMAL + 8.0
	elif carregando:
		fov_alvo = (FOV_MIRA if mirando else FOV_NORMAL) - carga * 11.0    # a visão vai "abrindo o alvo"
	elif mirando:
		fov_alvo = FOV_MIRA
	elif combate_arma.zoom() > 0.0 and not sem_arma:
		fov_alvo = combate_arma.zoom()
	_soco = move_toward(_soco, 0.0, 30.0 * delta)
	camera.fov = lerpf(camera.fov, fov_alvo + _soco, t)
	var distancia := DIST_CAMERA_MIRA if mirando else DIST_CAMERA_NORMAL
	var altura_camera := ALTURA_CABECA if mirando else ALTURA_OMBRO
	if _montaria != null and not morto:            # a cavalo a câmera sobe e se afasta um pouco
		distancia += 1.4
		altura_camera += 0.75
	if morto:                       # a câmera sobe e se afasta devagar, mostrando o corpo no chão
		distancia = 6.8
		altura_camera = ALTURA_OMBRO + 1.6
		_pitch = lerpf(_pitch, -0.7, minf(1.0, 1.4 * delta))
		_yaw += 0.22 * delta
	braco.spring_length = lerpf(braco.spring_length, distancia, minf(1.0, (1.6 if morto else SUAVIDADE_CAMERA) * delta))
	camera.h_offset = lerpf(camera.h_offset, 0.0 if morto else (OMBRO_MIRA if mirando else OMBRO_NORMAL), t)
	pivo.position.y = lerpf(pivo.position.y, altura_camera - (0.48 if agachado else 0.0), t)
	_tremor = move_toward(_tremor, 0.0, delta * 0.45)
	camera.v_offset = randf_range(-_tremor, _tremor) * 0.5
	_pitch = maxf(_pitch, PITCH_BAIXO)
	var orbitar := mirando and arma == "arco" and not sem_arma and not morto and _montaria == null
	_orbita = lerpf(_orbita, ORBITA_MIRA if orbitar else 0.0, t)
	pivo.rotation = Vector3(_pitch, _yaw + _orbita, 0.0)
	var no_pe := global_position.y if is_on_floor() else Relevo.altura(global_position.x, global_position.z)
	sombra.global_position = Vector3(global_position.x, no_pe + 0.06, global_position.z)
	sombra.scale = Vector3.ONE * clampf(1.0 - (global_position.y - no_pe) * 0.3, 0.5, 1.0)
	_atualizar_maos()
	_atualizar_desenho(delta)
	_atualizar_efeitos(delta)


func _atualizar_maos() -> void:
	maos.visible = mirando and braco.spring_length < 0.9 and not morto
	if not maos.visible:
		return
	var puxada := 0.12
	var flecha := true
	var recuo := 0.0
	if carregando:
		puxada = minf(1.0, carga * 2.0)
	elif _t_tiro >= 0.0:
		if _soltou:
			var depois := _t_tiro - TIRO_PUXAR
			recuo = clampf(1.0 - depois / TIRO_RECUO, 0.0, 1.0)
			puxada = 0.0 if depois < TIRO_RECUO else 0.12
			flecha = depois > 0.28            # pega a próxima flecha
		else:
			puxada = curva_de_puxada(_t_tiro)
	elif _soltando > 0.0:
		puxada = 0.0
		flecha = false
		recuo = clampf(_soltando / 0.3, 0.0, 1.0)
	maos.atualizar(puxada, carga if carregando else 0.0, flecha, recuo, _distancia)


## Puxa rápido no começo, freia perto do fim e segura um instante (a tensão).
static func curva_de_puxada(t: float) -> float:
	var p := clampf(t / (TIRO_PUXAR - TIRO_TENSAO), 0.0, 1.0)
	return 1.0 - (1.0 - p) * (1.0 - p)


## Procura os quadros da direção; se não houver, usa o lado oposto espelhado
## e depois os lados vizinhos. Devolve [direção usada, espelhado] ou [].
func _atualizar_desenho(delta: float) -> void:
	var rapidez := Vector2(velocity.x, velocity.z).length()
	var no_ar := not is_on_floor()
	var andando := rapidez > 0.5 and not no_ar and not dando_dash and not morto
	if andando:
		var passos_antes := int(_distancia / 1.15)
		_distancia += rapidez * delta
		if int(_distancia / 1.15) != passos_antes:
			Som.tocar(self, "passo", -14.0 if not correndo else -10.0, 0.15)

	var nome := "parado"
	if morto:
		nome = "morto"
	elif nuvem != null:
		nome = "parado"
	elif no_ar and not dando_dash:
		nome = "pular" if velocity.y > 1.0 else "cair"
	elif andando:
		nome = "correr" if correndo else "andar"
	if vasculhando and not morto and _montaria == null and nuvem == null:
		nome = "vasculhando"
	if _montaria != null and not morto:
		nome = "montado"
		_montaria.atualizar(Vector2(velocity.x, velocity.z).length(), no_ar)
	var com_arco := (atirando or carregando) and not morto
	var local := visual.global_basis.inverse() * velocity
	var puxada := carga * 2.0 if carregando else curva_de_puxada(_t_tiro) if _t_tiro >= 0.0 else (0.12 if mirando else 1.0)
	boneco.em_combate = _combate > 0.0
	boneco.agachar((agachado or _t_patins > 0.0) and not morto)
	boneco.atualizar(delta, nome, Vector2(local.x, -local.z), com_arco or (mirando and not morto), _soltando > 0.0, puxada)
	animacao_atual = "atirar" if com_arco else nome
	boneco.piscar(_sem_dano < 0.18 and not morto)

	# com a câmera colada (parede, galho) o corpo some pra não tapar a tela
	_corpo_escondido = braco.get_hit_length() < 0.9
	boneco.esconder(_corpo_escondido)


## A flecha carregada: folhas girando, energia sendo sugada, círculo no chão
## e, no máximo, um estouro avisando que está pronta.
func _atualizar_efeitos(_delta: float) -> void:
	var forca := carga if carregando else 0.0
	var no_corpo := forca >= 0.25 and not _corpo_escondido
	var cor := Efeitos.cor_da_carga(forca)
	var cam := camera.global_transform.basis
	var frente := Basis(Vector3.UP, _yaw) * Vector3.FORWARD
	var onde := global_position + Vector3(0, 1.25, 0) + cam.x * 0.55 + frente * 0.15
	if mirando and not _corpo_escondido:        # a câmera vê o personagem de lado: a energia fica na flecha, à frente do arco
		onde = global_position + Vector3(0, 1.4, 0) + frente * 0.75

	if forca >= 1.0 and _carga_antes < 1.0:
		Efeitos.explosao(get_parent(), onde, cor, 24, 3.5)
		tremer(0.05)
	_carga_antes = forca

	_folhas_arco.visible = no_corpo
	_nucleo.visible = no_corpo and forca >= CARGA_FORTE
	_luz_energia.visible = forca >= 0.25
	_sugando.emitting = no_corpo and forca >= CARGA_FORCA
	if forca < 0.25:
		return
	_folhas_arco.global_position = onde
	_folhas_arco.global_basis = Basis.looking_at(frente, Vector3.UP)
	_folhas_arco.raio = 0.22 + forca * 0.28
	_folhas_arco.giro = 4.0 + forca * 10.0
	_folhas_arco.comprimento = 0.4 + forca * 0.5
	_folhas_arco.tamanho = 0.09 + forca * 0.09
	_folhas_arco.pintar(cor)
	_sugando.global_position = onde
	_nucleo.global_position = onde
	var pulso := 1.0 + sin(Time.get_ticks_msec() * 0.025) * 0.22
	_nucleo.scale = Vector3.ONE * pulso * (1.7 if forca >= 1.0 else 1.0) * (0.4 if mirando else 1.0)
	_luz_energia.global_position = onde
	_luz_energia.light_color = cor
	_luz_energia.light_energy = 0.6 + forca * 2.2


