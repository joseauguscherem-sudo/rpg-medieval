"""Gera os efeitos sonoros do jogo por código (de graça, sem baixar nada).

Rodar:  python tools/gerar_sons.py      (grava em assets/sons/)
"""
import math
import os
import random
import struct
import wave

SAIDA = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "sons")
os.makedirs(SAIDA, exist_ok=True)
TX = 22050
rng = random.Random(7)


def salvar(nome, amostras, ganho=0.9):
    pico = max(1e-6, max(abs(a) for a in amostras))
    k = ganho / pico
    n = len(amostras)
    fade = min(300, n // 4)
    dados = bytearray()
    for i, a in enumerate(amostras):
        v = a * k
        if i < 40:
            v *= i / 40
        if i > n - fade:
            v *= (n - i) / fade
        dados += struct.pack("<h", int(max(-1, min(1, v)) * 32767))
    with wave.open(os.path.join(SAIDA, nome + ".wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(TX)
        w.writeframes(bytes(dados))
    print("ok", nome)


def ruido():
    return rng.uniform(-1, 1)


def passa_baixa(sinal, corte):
    """Filtro simples: quanto menor o corte (Hz), mais abafado."""
    a = 1 - math.exp(-2 * math.pi * corte / TX)
    y, out = 0.0, []
    for x in sinal:
        y += a * (x - y)
        out.append(y)
    return out


def tom(dur, freq, env, forma="seno"):
    out, fase = [], 0.0
    for i in range(int(dur * TX)):
        t = i / TX
        f = freq(t) if callable(freq) else freq
        fase += f / TX
        x = math.sin(2 * math.pi * fase)
        if forma == "serra":
            x = 2 * (fase % 1.0) - 1
        elif forma == "tri":
            x = 4 * abs((fase % 1.0) - 0.5) - 1
        out.append(x * env(t))
    return out


def chiado(dur, env, corte):
    base = [ruido() for _ in range(int(dur * TX))]
    f = passa_baixa(base, corte)
    return [v * env(i / TX) for i, v in enumerate(f)]


def mistura(*partes):
    n = max(len(p) for p in partes)
    return [sum(p[i] for p in partes if i < len(p)) for i in range(n)]


def atraso(sinal, seg):
    return [0.0] * int(seg * TX) + sinal


decai = lambda k: (lambda t: math.exp(-t * k))
sino = lambda dur: (lambda t: max(0.0, math.sin(math.pi * min(1.0, t / dur))))

# --- arco ---
salvar("arco_puxar", mistura(
    chiado(0.34, lambda t: 0.35 * sino(0.34)(t) * (0.5 + 0.5 * math.sin(2 * math.pi * 38 * t)), 1400),
    tom(0.34, lambda t: 150 + 260 * t, lambda t: 0.08 * sino(0.34)(t), "serra")), 0.35)
salvar("arco_soltar", mistura(
    tom(0.28, lambda t: 190 - 120 * t, decai(18), "tri"),
    tom(0.2, 380, decai(28)),
    chiado(0.16, decai(30), 5000)), 0.8)
salvar("acerto", mistura(
    tom(0.16, lambda t: 140 * math.exp(-t * 12) + 55, decai(26)),
    chiado(0.1, decai(45), 2200)), 0.85)
salvar("carga", mistura(
    tom(1.25, lambda t: 180 + 420 * (t / 1.25) ** 2, lambda t: 0.25 * (t / 1.25), "tri"),
    tom(1.25, lambda t: 183 + 428 * (t / 1.25) ** 2, lambda t: 0.2 * (t / 1.25)),
    chiado(1.25, lambda t: 0.2 * (t / 1.25) ** 2, 3000)), 0.55)
salvar("carga_pronta", mistura(
    tom(0.5, 880, decai(7)), atraso(tom(0.5, 1318, decai(7)), 0.05),
    atraso(tom(0.45, 1760, decai(9)), 0.1)), 0.6)
salvar("explosao", mistura(
    chiado(0.8, decai(5), 700), tom(0.6, lambda t: 90 * math.exp(-t * 4) + 35, decai(6)),
    atraso(chiado(0.4, decai(10), 4500), 0.02)), 0.95)
# --- personagem ---
salvar("dash", chiado(0.28, sino(0.28), 2600), 0.5)
salvar("pulo", mistura(chiado(0.14, decai(20), 900), tom(0.14, lambda t: 220 + 500 * t, decai(22))), 0.35)
salvar("passo", mistura(chiado(0.14, sino(0.14), 420), atraso(chiado(0.06, sino(0.06), 1600), 0.035)), 0.2)
salvar("dano", mistura(tom(0.22, lambda t: 170 - 250 * t, decai(13), "serra"), chiado(0.12, decai(30), 1200)), 0.75)
salvar("nivel", mistura(
    tom(0.6, 523, decai(6)), atraso(tom(0.6, 659, decai(6)), 0.12),
    atraso(tom(0.6, 784, decai(6)), 0.24), atraso(tom(0.9, 1046, decai(4)), 0.36)), 0.7)
# --- lobos ---
salvar("uivo", mistura(
    tom(1.6, lambda t: 330 + 190 * math.sin(math.pi * min(1, t / 1.5)) + 7 * math.sin(2 * math.pi * 5.5 * t),
        lambda t: sino(1.6)(t) ** 0.6),
    tom(1.6, lambda t: 2 * (330 + 190 * math.sin(math.pi * min(1, t / 1.5))), lambda t: 0.22 * sino(1.6)(t)),
    chiado(1.6, lambda t: 0.1 * sino(1.6)(t), 1500)), 0.7)
salvar("rosnado", mistura(
    tom(0.7, lambda t: 78 + 12 * math.sin(2 * math.pi * 23 * t),
        lambda t: sino(0.7)(t) * (0.6 + 0.4 * math.sin(2 * math.pi * 29 * t)), "serra"),
    chiado(0.7, lambda t: 0.5 * sino(0.7)(t), 600)), 0.7)
salvar("mordida", mistura(chiado(0.07, decai(55), 4500), atraso(chiado(0.08, decai(50), 3000), 0.05),
                          tom(0.14, lambda t: 190 - 500 * t, decai(20), "serra")), 0.7)
salvar("garra", mistura(chiado(0.22, sino(0.22), 6000), atraso(chiado(0.18, sino(0.18), 5200), 0.05),
                        tom(0.2, lambda t: 900 - 2500 * t, lambda t: 0.15 * sino(0.2)(t), "serra")), 0.75)
salvar("lobo_morre", mistura(
    tom(0.55, lambda t: 620 - 640 * t + 14 * math.sin(2 * math.pi * 11 * t), decai(5), "tri"),
    chiado(0.3, decai(12), 900)), 0.55)
