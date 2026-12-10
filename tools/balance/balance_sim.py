"""
Simulador de balanceamento do RPG (Fase 1: Arqueiro x 3 lobos + curva de nivel).

Como usar:   python balance_sim.py
Mexa nos numeros da secao PARAMETROS e rode de novo pra ver o efeito.
Nada aqui e codigo do jogo: serve so pra conferir os numeros antes de colocar no Godot.
"""
import random
import math

random.seed(7)

# ====================== PARAMETROS (mexa aqui) ======================

# --- Lobo (monstro nivel 1, nao muda com o nivel do jogador) ---
LOBO = dict(
    nivel=1,
    vida=36,
    dano=6,          # dano por mordida
    ciclo=1.0,       # segundos entre mordidas
    windup=0.4,      # tempo de aviso antes da 1a mordida (leitura clara do golpe)
    vel=7.0,         # m/s correndo
    aggro=28.0,      # distancia em que a matilha percebe o jogador e ataca
    stagger=0.3,     # flecha que acerta atrasa a proxima mordida desse lobo
    escalonamento=0.4,  # os 3 lobos nao chegam juntos (segundos entre eles)
)

# --- Arqueiro (atributos da tabela do desenho, escala 1-10) ---
ARQ_ATTR = dict(vida=5, vigor=7, vel=6, forca=4, visao=10, mira=10)
VIDA_POR_PONTO = 10          # vida nivel 1 = 5 * 10 = 50
DANO_FLECHA_L1 = 12          # flecha com arco totalmente puxado
CRESC_VIDA = 0.15            # +15% da vida base por nivel
CRESC_DANO = 0.10            # +10% do dano base por nivel
TIRO_INTERVALO = 1.4         # 1.0 s puxando + 0.4 s recuperando
FLINCH = 0.3                 # mordida que acerta o jogador atrasa o proximo tiro
ALCANCE_VISAO_POR_PONTO = 4  # metros de "identificacao" por ponto de visao
METROS_POR_TIRO_LIVRE = 6    # a cada 6 m de vantagem de visao sobre o aggro = 1 tiro gratis
PENALIDADE_TIRO_LONGE = 0.8  # tiro gratis acerta menos (alvo longe)

# --- Armadura ---
K_BASE, K_POR_NIVEL = 40, 20  # K = 40 + 20*nivel_do_atacante
REDUCAO_MAX = 0.75

# --- Curva de XP ---
XP_ENCONTRO_L1 = 60          # um encontro "do mesmo nivel" no nivel 1 (uma matilha de 3 lobos)
XP_EXPOENTE = 1.1            # quanto o XP por encontro cresce com o nivel
NIVEL_MAX = 20
MIN_POR_ENCONTRO_INICIO = 1.5   # minutos por encontro (luta + andar + coletar loot)
MIN_POR_ENCONTRO_FIM = 3.0

# --- XP perdido ao matar monstro de nivel baixo (evita ficar farmando lobo) ---
XP_PERDA_POR_NIVEL = 0.20    # a cada nivel acima do monstro: -20% (zera em 5 niveis)

# --- Loot ---
RARIDADES = [
    # nome, peso, multiplicador de poder, afixos extras
    ("Comum", 600, 1.00, 0),
    ("Incomum", 280, 1.10, 1),
    ("Raro", 90, 1.25, 2),
    ("Epico", 25, 1.45, 3),
    ("Lendario", 5, 1.70, 4),
]
PITY_DROPS = 12   # apos 12 itens sem Raro ou melhor, o proximo e garantido Raro+
CHANCE_DROP_LOBO = 0.30

# ====================== FORMULAS ======================

def encontros_por_nivel(L):
    """Quantos encontros do proprio nivel pra passar de L para L+1."""
    if L == 1:
        return 1                     # primeira matilha ja sobe de nivel (recompensa imediata)
    return 3 + L // 4

def xp_encontro(L):
    return round(XP_ENCONTRO_L1 * (L ** XP_EXPOENTE))

def xp_para_subir(L):
    return encontros_por_nivel(L) * xp_encontro(L)

def minutos_por_encontro(L):
    t = (L - 1) / (NIVEL_MAX - 1)
    return MIN_POR_ENCONTRO_INICIO + t * (MIN_POR_ENCONTRO_FIM - MIN_POR_ENCONTRO_INICIO)

def mult_xp_por_diferenca(nivel_jogador, nivel_monstro):
    dif = max(0, nivel_jogador - nivel_monstro)
    return max(0.0, 1.0 - XP_PERDA_POR_NIVEL * dif)

def vida_arq(L, bonus=0.0):
    base = ARQ_ATTR["vida"] * VIDA_POR_PONTO
    return base * (1 + CRESC_VIDA * (L - 1)) * (1 + bonus)

def dano_arq(L, bonus=0.0):
    return DANO_FLECHA_L1 * (1 + CRESC_DANO * (L - 1)) * (1 + bonus)

def reducao(armadura, nivel_atacante):
    k = K_BASE + K_POR_NIVEL * nivel_atacante
    return min(REDUCAO_MAX, armadura / (armadura + k)) if armadura > 0 else 0.0

def chance_acerto(skill):
    base = min(0.95, 0.5 + 0.045 * ARQ_ATTR["mira"])
    return min(0.95, base * (0.8 + 0.4 * skill))

def tiros_livres():
    alcance = ARQ_ATTR["visao"] * ALCANCE_VISAO_POR_PONTO
    return max(0, int((alcance - LOBO["aggro"]) // METROS_POR_TIRO_LIVRE))

def hits_pra_matar(L, vida_alvo, bonus_dano=0.0):
    return math.ceil(vida_alvo / dano_arq(L, bonus_dano))

# ====================== SIMULACAO DA LUTA ======================

def luta(L, skill, armadura=0, bonus_dano=0.0, bonus_vida=0.0, bonus_cadencia=0.0, n_lobos=3):
    """Retorna (venceu, vida_restante_em_%). bonus_cadencia = % mais rapido pra puxar o arco."""
    intervalo = TIRO_INTERVALO * (1 - bonus_cadencia)
    hp_max = vida_arq(L, bonus_vida)
    hp = hp_max
    dmg = dano_arq(L, bonus_dano)
    p_hit = chance_acerto(skill)
    red = reducao(armadura, LOBO["nivel"])

    lobos = []
    for i in range(n_lobos):
        chegada = LOBO["aggro"] / LOBO["vel"] + i * LOBO["escalonamento"] + random.uniform(-0.2, 0.2)
        lobos.append(dict(hp=LOBO["vida"], chegada=chegada, prox_mordida=None, stagger_ate=0.0))

    # tiros gratis (visao alta enxerga a matilha antes de ela te notar)
    for _ in range(tiros_livres()):
        alvo = next((w for w in lobos if w["hp"] > 0), None)
        if alvo and random.random() < p_hit * PENALIDADE_TIRO_LONGE:
            alvo["hp"] -= dmg

    t, dt = 0.0, 0.05
    prox_tiro = 0.4
    while t < 90:
        if all(w["hp"] <= 0 for w in lobos):
            return True, max(0.0, hp) / hp_max
        if hp <= 0:
            return False, 0.0

        if t >= prox_tiro:
            alvo = next((w for w in lobos if w["hp"] > 0), None)
            if alvo:
                if random.random() < p_hit:
                    alvo["hp"] -= dmg
                    if t >= alvo["chegada"]:
                        alvo["stagger_ate"] = t + LOBO["stagger"]
            prox_tiro = t + intervalo

        for w in lobos:
            if w["hp"] <= 0 or t < w["chegada"]:
                continue
            if w["prox_mordida"] is None:
                w["prox_mordida"] = t + LOBO["windup"]
            if t < w["stagger_ate"]:
                w["prox_mordida"] = max(w["prox_mordida"], w["stagger_ate"])
            if t >= w["prox_mordida"]:
                if random.random() > skill:      # skill = chance de desviar (rolar) da mordida
                    hp -= LOBO["dano"] * (1 - red)
                    prox_tiro += FLINCH
                w["prox_mordida"] = t + LOBO["ciclo"]
        t += dt
    return False, 0.0

def taxa_vitoria(L, skill, n=4000, **kw):
    vit, sobra = 0, []
    for _ in range(n):
        ok, restante = luta(L, skill, **kw)
        if ok:
            vit += 1
            sobra.append(restante)
    media = sum(sobra) / len(sobra) if sobra else 0
    return vit / n, media

# ====================== RELATORIO ======================

def tabela_xp():
    print("### Curva de XP (de 1 a %d)\n" % NIVEL_MAX)
    print("| Nivel | Encontros pra subir | XP por encontro | XP pra subir | XP acumulado | Tempo acumulado |")
    print("|---|---|---|---|---|---|")
    acum_xp, acum_min = 0, 0.0
    for L in range(1, NIVEL_MAX):
        n = encontros_por_nivel(L)
        acum_xp += xp_para_subir(L)
        acum_min += n * minutos_por_encontro(L)
        print(f"| {L} -> {L+1} | {n} | {xp_encontro(L)} | {xp_para_subir(L)} | {acum_xp} | ~{acum_min:.0f} min |")
    print()

def tabela_arqueiro():
    print("### Arqueiro por nivel (sem itens) contra o lobo\n")
    print("| Nivel | Vida | Dano da flecha cheia | Flechas pra matar 1 lobo | Tempo pra matar a matilha |")
    print("|---|---|---|---|---|")
    for L in (1, 2, 3, 4, 5, 8, 10, 15, 20):
        h = hits_pra_matar(L, LOBO["vida"])
        print(f"| {L} | {vida_arq(L):.0f} | {dano_arq(L):.1f} | {h} | ~{3*h*TIRO_INTERVALO:.1f} s |")
    print()

def tabela_vitoria():
    print("### Chance de vencer a matilha de 3 lobos (4000 lutas simuladas por celula)\n")
    print("`skill` = chance de desviar de uma mordida: 0% = fica parado, 30% = jogador comum, 50% = jogador bom.\n")
    print("| Nivel | Fica parado (0%) | Comum (30%) | Bom (50%) | Vida que sobra (comum) |")
    print("|---|---|---|---|---|")
    for L in (1, 2, 3, 4, 5, 6, 7, 8):
        r0, _ = taxa_vitoria(L, 0.0)
        r3, s3 = taxa_vitoria(L, 0.3)
        r5, _ = taxa_vitoria(L, 0.5)
        print(f"| {L} | {r0*100:.0f}% | {r3*100:.0f}% | {r5*100:.0f}% | {s3*100:.0f}% |")
    print()
    print("Com itens no nivel 1 (jogador comum, 30%):\n")
    print("| Itens | Chance de vencer |")
    print("|---|---|")
    casos = [("nenhum", dict()),
             ("2 pecas comuns (armadura 12)", dict(armadura=12)),
             ("so arma incomum (+10% dano): nao muda nada, o lobo ainda morre com 3 flechas", dict(bonus_dano=0.10)),
             ("arma incomum (+10% dano, +8% cadencia)", dict(bonus_dano=0.10, bonus_cadencia=0.08)),
             ("arma incomum + 2 pecas comuns", dict(armadura=12, bonus_dano=0.10, bonus_cadencia=0.08)),
             ("conjunto raro (armadura 30, +25% dano, +15% vida, +15% cadencia)",
              dict(armadura=30, bonus_dano=0.25, bonus_vida=0.15, bonus_cadencia=0.15))]
    for nome, kw in casos:
        r, _ = taxa_vitoria(1, 0.3, **kw)
        print(f"| {nome} | {r*100:.0f}% |")
    print()

def tabela_xp_lobo():
    print("### XP do lobo conforme seu nivel (lobo e nivel 1, vale %d XP cada)\n" % (xp_encontro(1) // 3))
    print("| Seu nivel | XP por lobo | XP da matilha |")
    print("|---|---|---|")
    for L in range(1, 7):
        m = mult_xp_por_diferenca(L, LOBO["nivel"])
        por_lobo = (xp_encontro(1) // 3) * m
        print(f"| {L} | {por_lobo:.0f} | {por_lobo*3:.0f} |")
    print()

def tabela_loot():
    print("### Raridade dos itens\n")
    total = sum(r[1] for r in RARIDADES)
    print("| Raridade | Peso | Chance por drop | Poder (x) | Afixos extras |")
    print("|---|---|---|---|---|")
    for nome, peso, mult, afx in RARIDADES:
        print(f"| {nome} | {peso} | {peso/total*100:.1f}% | x{mult:.2f} | {afx} |")
    p_raro_mais = sum(r[1] for r in RARIDADES[2:]) / total
    print(f"\nChance de Raro ou melhor por drop: {p_raro_mais*100:.1f}%. "
          f"Sem protecao, 12 drops seguidos sem Raro+ acontecem em {((1-p_raro_mais)**12)*100:.1f}% das vezes; "
          f"com a protecao (Raro+ garantido no {PITY_DROPS+1}o drop), esse azar e impossivel.")
    print(f"\nLobo dropa item em {CHANCE_DROP_LOBO*100:.0f}% das vezes: matilha de 3 = {3*CHANCE_DROP_LOBO:.1f} itens em media.\n")

if __name__ == "__main__":
    print(f"Tiros gratis do Arqueiro (visao {ARQ_ATTR['visao']}): {tiros_livres()}\n")
    tabela_xp()
    tabela_xp_lobo()
    tabela_arqueiro()
    tabela_vitoria()
    tabela_loot()
