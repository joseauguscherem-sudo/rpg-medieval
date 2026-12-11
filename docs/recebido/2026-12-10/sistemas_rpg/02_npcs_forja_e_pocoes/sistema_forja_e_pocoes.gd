extends Node
class_name SistemaForjaEPocoes

enum TipoPocao { VIDA, ENERGIA_FOCO_MANA, RESISTENCIA_DANO, VELOCIDADE }

const RECEITAS_POCOES: Dictionary = {
	TipoPocao.VIDA: {"nome": "Pocao de Vitalidade", "cura_vida": 65.0, "custo_moedas": 25},
	TipoPocao.ENERGIA_FOCO_MANA: {"nome": "Elixir de Folego e Arcano", "restaura_recurso": 50.0, "custo_moedas": 30},
	TipoPocao.RESISTENCIA_DANO: {"nome": "Tonico de Casca de Pedra", "reducao_dano": 0.25, "duracao_seg": 20.0, "custo_moedas": 40},
	TipoPocao.VELOCIDADE: {"nome": "Draught de Passos Leves", "bonus_velocidade": 0.20, "duracao_seg": 18.0, "custo_moedas": 35}
}

static func calcular_custo_forja(tier_atual: int) -> Dictionary:
	var n := max(1, tier_atual)
	return {"moedas": n * 60, "sucata_ou_minerio": n * 3, "bonus_dano_pct": 0.12}

static func preparar_pocao(tipo: TipoPocao, moedas_jogador: int) -> Dictionary:
	if not RECEITAS_POCOES.has(tipo):
		return {"ok": false, "motivo": "pocao_invalida"}
	var r: Dictionary = RECEITAS_POCOES[tipo]
	var custo: int = r.get("custo_moedas", 25)
	if moedas_jogador < custo:
		return {"ok": false, "motivo": "sem_moedas", "custo": custo}
	return {"ok": true, "custo": custo, "pocao": r.duplicate(true)}
