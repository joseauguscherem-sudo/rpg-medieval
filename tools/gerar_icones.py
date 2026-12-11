"""Desenha os ícones das subclasses em assets/interface/habilidades.svg.

As quatro primeiras linhas (espada, adaga, cajado, glacial) são mantidas; as das subclasses
são reescritas a partir daqui. A ordem das linhas é ArmasIniciais.LINHAS_DE_ICONES.
Rodar na pasta do jogo:  python tools/gerar_icones.py
"""
import io
import re

ARQUIVO = "assets/interface/habilidades.svg"
FIXAS = 4

# (fundo, borda, traço, cheio)
CORES = {
    "duelista": ("#101c2c", "#4a6a9a", "#dce9ff", "#5f86c4"),
    "escudo": ("#2a2008", "#9a7a26", "#ffe29a", "#8a6a1c"),
    "bandido": ("#2a120c", "#9a4426", "#ffc0a0", "#a8432a"),
    "venenista": ("#132308", "#4e7a24", "#d6ffac", "#5a9a28"),
    "franco": ("#0f2410", "#3f7a3a", "#dcffc8", "#4f9a44"),
    "besteiro": ("#261608", "#8a5a22", "#ffd6a8", "#96601f"),
    "piromante": ("#2c0e06", "#b0441a", "#ffd9a8", "#e05a18"),
}

# Q, E, F, R, Shift. "@" vira a cor de preenchimento.
GLIFOS = {
    "duelista": [
        '<path d="M10 54 44 20M17 39c-1 7 3 11 10 10M13 45l8 8"/><path d="m50 5 8 8-8 8-8-8z" fill="@"/>',
        '<path d="M14 52 42 18M50 52 22 18M12 44l10 10M52 44 42 54"/><path d="M32 5v9M21 9l5 7M43 9l-5 7"/>',
        '<path d="M9 16h30m-7-5 7 5-7 5M9 28h40m-7-5 7 5-7 5M9 40h24m-7-5 7 5-7 5"/><path d="M45 57c-7-4-10-8-10-12a5 5 0 0 1 10-1 5 5 0 0 1 10 1c0 4-3 8-10 12z" fill="@"/>',
        '<path d="M11 56 28 36M32 57V36M53 56 36 36"/><path d="m32 6 10 26-10-7-10 7z" fill="@"/>',
        '<path d="M12 32h38m-12-12 12 12-12 12M10 17h16M10 47h16"/>',
    ],
    "escudo": [
        '<path d="m8 14 17-5 15 6v15c0 11-6 19-15 24C15 49 8 41 8 30z" fill="@"/><path d="m46 18 11-7M49 32h11M46 46l11 7"/>',
        '<path d="m21 22 11-4 11 4v12c0 8-5 13-11 17-6-4-11-9-11-17z" fill="@"/><path d="M13 24c-4 10-2 22 7 29M51 24c4 10 2 22-7 29M15 13c9-9 25-9 34 0"/>',
        '<path d="M9 47c0-5 10-9 23-9s23 4 23 9-10 9-23 9S9 52 9 47z" fill="@"/><path d="M32 7v37M22 18h20M14 24v8M50 24v8"/>',
        '<path d="m29 11 16-4 13 6v15c0 10-5 18-13 23-9-5-16-13-16-23z" fill="@"/><path d="M5 19h16M3 31h19M7 43h15M12 53h13"/>',
        '<path d="m10 11 13-4 13 5v10c0 8-6 14-13 18-7-4-13-10-13-18z" fill="@"/><path d="m33 40 4 9 7-2m2 3 4 9 7-2"/>',
    ],
    "bandido": [
        '<circle cx="24" cy="24" r="7" fill="@"/><path d="M14 46c0-8 5-13 10-13s10 5 10 13"/><path d="M12 54c24 8 46-6 40-30m-8 7 8-9 6 10"/>',
        '<path d="M11 11 53 49M53 11 11 49M11 11l2 11m-2-11 11 2M53 11l-2 11m2-11-11 2"/><path d="M32 45c-4 5-6 8-6 11a6 6 0 0 0 12 0c0-3-2-6-6-11z" fill="@"/>',
        '<path d="M15 44a9 9 0 0 1 2-18 13 13 0 0 1 23-4 10 10 0 0 1 12 11 7 7 0 0 1-4 11z" fill="@"/><path d="M20 52h2m10 3h2m10-3h2M26 33h12"/>',
        '<path d="M12 54 26 40M17 36l13 13"/><path d="m35 29 15-21 6 8-16 19z" fill="@"/><path d="m27 29 6 3-4 5 7 2M46 40l8 4M42 47l4 9"/>',
        '<circle cx="34" cy="30" r="11" fill="@"/><path d="M5 50c14-2 19-9 28-15s17-9 24-20m-12 1 13-2 1 13"/>',
    ],
    "venenista": [
        '<path d="M22 42 40 24l15-15-4 19-15 15zM18 38l12 12M20 44 9 55M8 36l9-4M26 58l5-8"/><path d="M46 40c-4 5-6 7-6 10a6 6 0 0 0 12 0c0-3-2-5-6-10z" fill="@"/>',
        '<path d="M24 7h16M27 7v16L15 48a6 6 0 0 0 6 9h22a6 6 0 0 0 6-9L37 23V7"/><path d="M21 40h22l4 9a4 4 0 0 1-4 6H21a4 4 0 0 1-4-6z" fill="@"/><path d="M28 47h1m8 2h1M32 32h1"/>',
        '<path d="M16 40a9 9 0 0 1 2-18 13 13 0 0 1 24-3 10 10 0 0 1 11 11 7 7 0 0 1-5 10z" fill="@"/><path d="m18 46-8 9m0 0 1-7m-1 7 7-1M46 46l8 9m0 0-1-7m1 7-7-1M32 46v12"/>',
        '<path d="m32 4 6 15 16-7-8 15 14 7-15 4 5 17-13-10-5 15-5-15-13 10 5-17-15-4 14-7-8-15 16 7z"/><path d="M32 23c-5 7-8 10-8 14a8 8 0 0 0 16 0c0-4-3-7-8-14z" fill="@"/>',
        '<path d="M18 28a15 15 0 1 1 9 14m-3-10 3 11 11-3"/><path d="M9 53c0-3 10-6 23-6s23 3 23 6-10 6-23 6S9 56 9 53z" fill="@"/>',
    ],
    "franco": [
        '<path d="M5 32h48m-10-9 12 9-12 9M5 32l-1-8m1 8-1 8M13 32l-3-8m3 8-3 8"/><path d="M23 12v13m0 14v13M36 12v13m0 14v13"/>',
        '<circle cx="32" cy="32" r="17"/><path d="M32 6v15M32 43v15M6 32h15M43 32h15"/><path d="m32 25 7 7-7 7-7-7z" fill="@"/>',
        '<path d="m16 8 6 28m-8-5 8 6 3-10M32 5l1 33m-7-7 7 7 6-8M49 8l-7 29m-4-9 4 10 9-4"/><path d="M8 50c12 9 36 9 48 0-12-5-36-5-48 0z" fill="@"/>',
        '<path d="M5 42 46 17l13-9-9 14L10 48z" fill="@"/><path d="M9 28l15-9M34 54l21-13M50 8h9v9"/>',
        '<path d="M20 22v20l-9 8h17V22m8 0v28h17l-9-8V22M7 57h50"/><circle cx="32" cy="12" r="5" fill="@"/><path d="M32 3v3M23 12h3m12 0h3"/>',
    ],
    "besteiro": [
        '<path d="M9 55 38 26M7 47l10 10M12 42l10 10"/><path d="m33 14 23-6-6 23z" fill="@"/><path d="m50 40 8 3M24 12l-3-8"/>',
        '<circle cx="27" cy="36" r="13" fill="@"/><path d="M27 17v6m0 26v6M8 36h6m26 0h6M14 23l4 4m18 18 4 4M14 49l4-4m18-18 4-4M27 36 49 14h9"/>',
        '<path d="M9 41c4-11 12-17 23-17s19 6 23 17"/><path d="m13 38 4 8 5-12 5 10 5-13 5 13 5-10 5 12 4-8" fill="@"/><path d="M8 52h48M16 52v6m32-6v6"/>',
        '<path d="M7 42 24 25M18 54l20-20M34 58l18-18"/><path d="m20 18 12-3-3 12zm14 9 12-3-3 12zm14 8 11-3-3 11z" fill="@"/>',
        '<path d="M7 45h42m-11-9 12 9-12 9"/><path d="M13 9c12 1 20 8 21 19M13 9l21 19M10 26 29 6"/>',
    ],
    "piromante": [
        '<path d="M9 55c14 5 22-7 13-16s-5-21 9-19 7 18 18 15" stroke-width="5"/><path d="M50 5c3 8 9 11 9 18a8 8 0 0 1-16 0c0-4 2-6 3-9 2 2 3 3 5 3 0-4-2-8-1-12z" fill="@"/>',
        '<path d="M7 46c0-6 11-11 25-11s25 5 25 11-11 11-25 11S7 52 7 46z" fill="@"/><circle cx="23" cy="45" r="3"/><circle cx="39" cy="49" r="4"/><path d="M20 28c-3-5 1-7 1-13 5 4 6 9 3 13zm20 1c-3-6 2-9 1-16 7 5 8 12 3 16z"/>',
        '<path d="M32 18c5 8 12 11 12 20a12 12 0 0 1-24 0c0-5 3-8 4-12 3 3 4 4 6 4 0-5-1-7 2-12z" fill="@"/><path d="M32 12V4m-3 3 3-3 3 3M13 36H5m3-3-3 3 3 3M51 36h8m-3-3 3 3-3 3M17 20l-6-6m0 5v-5h5M47 20l6-6m0 5v-5h-5"/>',
        '<path d="m5 55 17-27h7l3 6 4-6h6l17 27z" fill="@"/><path d="M32 23V6M22 21l-7-10M42 21l7-10M13 22h1M51 22h1M26 8h1M39 9h1"/>',
        '<path d="M22 32h34m-13-11 13 11-13 11"/><path d="M12 14c5 6 8 8 6 13-3 5-10 3-10-2 0-3 2-4 4-11zm2 24c4 5 6 7 5 11-3 4-9 2-9-2 0-2 1-4 4-9z" fill="@"/>',
    ],
}

ORDEM = ["duelista", "escudo", "bandido", "venenista", "franco", "besteiro", "piromante"]


def celula(coluna, linha, id_, n):
    fundo, borda, traco, cheio = CORES[id_]
    glifo = GLIFOS[id_][n].replace("@", cheio)
    return ('<g transform="translate(%d %d)"><rect x="2" y="2" width="60" height="60" rx="12" fill="%s"/>'
            '<rect x="4" y="4" width="56" height="56" rx="10" fill="none" stroke="%s" stroke-width="2"/>'
            '<circle cx="32" cy="32" r="23" fill="none" stroke="%s" stroke-opacity=".34"/>'
            '<g fill="none" stroke="%s" stroke-width="2.8" stroke-linecap="round" stroke-linejoin="round">%s</g></g>'
            % (coluna * 64, linha * 64, fundo, borda, borda, traco, glifo))


def main():
    texto = io.open(ARQUIVO, encoding="utf-8", newline="").read()
    nl = "\r\n" if "\r\n" in texto else "\n"
    linhas = []
    for linha in texto.split(nl):
        achado = re.match(r'<g transform="translate\((\d+) (\d+)\)">', linha)
        if achado and int(achado.group(2)) < FIXAS * 64:
            linhas.append(linha)
    for i, id_ in enumerate(ORDEM):
        for n in range(5):
            linhas.append(celula(n, FIXAS + i, id_, n))
    alto = (FIXAS + len(ORDEM)) * 64
    abre = '<svg xmlns="http://www.w3.org/2000/svg" width="320" height="%d" viewBox="0 0 320 %d">' % (alto, alto)
    io.open(ARQUIVO, "w", encoding="utf-8", newline="").write(nl.join([abre] + linhas + ["</svg>"]) + nl)
    print("%d ícones, folha de 320x%d" % (len(linhas), alto))


if __name__ == "__main__":
    main()
