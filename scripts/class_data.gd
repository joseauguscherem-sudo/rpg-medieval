class_name ClassData
extends Resource
## Uma classe do jogo (Arqueiro, Cavaleiro...). Fica em data/classes/*.tres.
## Todos os atributos vão de 1 a 10 (ver docs/superpowers/specs/2026-12-10-rpg-coop-design.md).

@export var nome: String = ""
@export var descricao: String = ""
@export_range(1, 10) var vida: int = 5
@export_range(1, 10) var vigor: int = 5
@export_range(1, 10) var velocidade: int = 5
@export_range(1, 10) var forca: int = 5
## Visão: define até onde o zoom da mira chega e a que distância se identifica inimigos.
@export_range(1, 10) var visao: int = 5
## Mira: define o espalhamento dos tiros.
@export_range(1, 10) var mira: int = 5

@export_group("Dash (cada classe tem o seu)")
@export var dash_nome: String = "Dash"
@export var dash_velocidade: float = 14.0
@export var dash_duracao: float = 0.25
@export var dash_recarga: float = 1.2
@export var dash_custo: float = 20.0
## Passa por dentro dos golpes enquanto dura.
@export var dash_invulneravel: bool = true
## Sem apertar direção: salta para trás (bom pra quem luta de longe).
@export var dash_para_tras_parado: bool = false
@export var dash_cor: Color = Color(1, 1, 1)
