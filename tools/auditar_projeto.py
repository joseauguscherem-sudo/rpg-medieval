"""Auditoria do projeto: acha o que sobrou sem uso (assets, scripts, arquivos órfãos, duplicados)
e o que pesa mais. NÃO apaga nada: só lista. Quem decide é quem roda.

Rodar:  python tools/auditar_projeto.py              (resumo)
        python tools/auditar_projeto.py --tudo       (lista completa)
        python tools/auditar_projeto.py --verificar  (só os erros de verdade; sai com código 1 se achar)
        python tools/auditar_projeto.py --sincronizar  (copia .agents/skills pra .claude/skills)

Como decide "em uso": procura o caminho ou o nome do arquivo (sem extensão) em scripts, dados, cenas,
project.godot, testes e nos .gltf (texturas e .bin). Modelo carregado por nome montado em código
("Wall_" + estilo) só aparece se o nome inteiro estiver escrito em algum lugar; por isso o que sai como
"sem uso" deve ser conferido (apague, rode os testes e tire fotos antes de fechar).
"""
import hashlib
import json
import os
import re
import sys

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8")           # acentos certos no terminal do Windows

RAIZ = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
IGNORAR_PASTAS = {".git", ".godot", "screenshots", "__pycache__", "godot-4.7.2", "gh"}
EXT_TEXTO = {".gd", ".tscn", ".tres", ".json", ".cfg", ".godot", ".gdshader", ".csv", ".txt", ".md", ".bat", ".py", ".ps1", ".sh"}
EXT_ASSET = {".png", ".jpg", ".jpeg", ".webp", ".svg", ".glb", ".gltf", ".fbx", ".obj", ".bin", ".wav", ".ogg", ".mp3", ".ttf", ".otf"}
TUDO = "--tudo" in sys.argv


def arquivos(base=RAIZ):
    for pasta, dirs, nomes in os.walk(base):
        dirs[:] = [d for d in dirs if d not in IGNORAR_PASTAS]
        for n in nomes:
            yield os.path.join(pasta, n)


def rel(p):
    return os.path.relpath(p, RAIZ).replace("\\", "/")


def ler(p):
    try:
        with open(p, encoding="utf-8", errors="replace") as f:
            return f.read()
    except OSError:
        return ""


def mb(n):
    return "%.1f MB" % (n / 1048576.0)


todos = [rel(p) for p in arquivos()]
tamanho = {r: os.path.getsize(os.path.join(RAIZ, r)) for r in todos}

# ------------------------------------------------------------------ onde procurar referências
fontes = ""
for r in todos:
    ext = os.path.splitext(r)[1].lower()
    # o que o jogo lê: scripts, dados, cenas, projeto e testes (docs e ferramentas não contam como uso)
    if ext in {".gd", ".tscn", ".tres", ".json", ".cfg", ".gdshader", ".csv"} or r == "project.godot":
        if r.startswith(("scripts/", "data/", "scenes/", "tests/")) or r == "project.godot":
            fontes += "\n" + ler(os.path.join(RAIZ, r))
# modelos .gltf apontam para .bin e texturas
dependencias = set()
for r in todos:
    if r.endswith(".gltf"):
        try:
            dados = json.loads(ler(os.path.join(RAIZ, r)))
        except ValueError:
            continue
        pasta = os.path.dirname(r)
        for lista in (dados.get("buffers", []), dados.get("images", [])):
            for item in lista:
                if "uri" in item and not item["uri"].startswith("data:"):
                    dependencias.add(os.path.normpath(os.path.join(pasta, item["uri"])).replace("\\", "/"))
# .glb/.fbx: texturas externas aparecem como texto dentro do binário
binarios_texto = {}
for r in todos:
    if r.endswith((".glb", ".fbx")):
        with open(os.path.join(RAIZ, r), "rb") as f:
            binarios_texto[r] = f.read().decode("latin-1", "replace")
fontes_baixa = fontes
em_binarios = "\n".join(binarios_texto.values())


# nomes montados em código: "Wall_%s_Straight", "Roof_RoundTiles_%dx%d", "Rock_Medium_%d"...
padroes = []
for achado in re.findall(r'"([A-Za-z0-9_./:-]*%[sdf][A-Za-z0-9_%sdfx./-]*)"', fontes):
    partes = re.split(r"%[sdf]", achado)
    if len(partes[0]) < 3 or "." in achado:
        continue                                     # sem começo fixo (ou com extensão): largo demais pra valer
    padroes.append(re.compile("^" + ".+".join(re.escape(x) for x in partes) + "$"))


def casa_padrao(base):
    return any(p.match(base) for p in padroes)


# pastas cujos arquivos o jogo escolhe por nome montado em código (não dá pra ver por texto)
PASTAS_POR_NOME = ("assets/texturas/itens/",)           # Acabamento: "<papel>_<mapa>.png"


def extraida_de_glb(r):
    """A Godot, ao importar um .glb, tira as texturas de dentro dele e grava ao lado como "<modelo>_<textura>.png";
    o modelo importado depende desses arquivos. Apagar quebra o modelo."""
    if not r.endswith((".png", ".jpg")):
        return False
    pasta, nome = os.path.split(r)
    return any(f.endswith(".glb") and nome.startswith(f[:-4] + "_") for f in os.listdir(os.path.join(RAIZ, pasta)))


def em_uso(r):
    base = os.path.splitext(os.path.basename(r))[0]
    if r.startswith(PASTAS_POR_NOME) or extraida_de_glb(r):
        return True
    if ("res://" + r) in fontes or r in dependencias:
        return True
    if casa_padrao(base):
        return True
    nome = os.path.basename(r)
    if re.search(r"(?<![A-Za-z0-9_])" + re.escape(base) + r"(?![A-Za-z0-9_])", fontes):
        return True
    return nome in em_binarios or base in em_binarios and r.endswith((".png", ".jpg"))


# ------------------------------------------------------------------ erros de verdade
def referencias_quebradas():
    quebradas = []
    for r in todos:
        ext = os.path.splitext(r)[1].lower()
        if ext not in {".gd", ".tscn", ".tres", ".json", ".cfg", ".gdshader"} and r != "project.godot":
            continue
        if not r.startswith(("scripts/", "data/", "scenes/", "tests/")) and r != "project.godot":
            continue
        for linha_n, linha in enumerate(ler(os.path.join(RAIZ, r)).splitlines(), 1):
            if linha.strip().startswith("#"):
                continue
            for m in re.finditer(r'res://([^"\'\s)\]},]+)', linha):
                caminho = m.group(1)
                if "%" in caminho or "{" in caminho or caminho.endswith("/") or caminho.endswith("."):
                    continue                                   # montado em código
                if "+" in linha[m.end():m.end() + 3]:
                    continue
                if not os.path.exists(os.path.join(RAIZ, caminho)):
                    quebradas.append("%s:%d  res://%s" % (r, linha_n, caminho))
    return quebradas


def orfaos_do_motor():
    achados = []
    for r in todos:
        if r.endswith(".import") and not os.path.exists(os.path.join(RAIZ, r[:-7])):
            achados.append(r)
        elif r.endswith(".uid") and not os.path.exists(os.path.join(RAIZ, r[:-4])):
            achados.append(r)
    return achados


def classes_repetidas():
    vistos = {}
    repetidas = []
    for r in todos:
        if r.endswith(".gd") and r.startswith(("scripts/", "tests/")):
            m = re.search(r"^class_name\s+(\w+)", ler(os.path.join(RAIZ, r)), re.M)
            if m:
                if m.group(1) in vistos:
                    repetidas.append("%s e %s" % (vistos[m.group(1)], r))
                vistos[m.group(1)] = r
    return repetidas


def skills_diferentes():
    """.agents/skills é a fonte; .claude/skills é cópia pro Claude Code. Têm de ser iguais."""
    a = {r[len(".agents/skills/"):]: ler(os.path.join(RAIZ, r)) for r in todos if r.startswith(".agents/skills/")}
    b = {r[len(".claude/skills/"):]: ler(os.path.join(RAIZ, r)) for r in todos if r.startswith(".claude/skills/")}
    return sorted(k for k in set(a) | set(b) if a.get(k) != b.get(k))


if "--sincronizar" in sys.argv:
    import shutil
    destino = os.path.join(RAIZ, ".claude", "skills")
    if os.path.isdir(destino):
        shutil.rmtree(destino)
    shutil.copytree(os.path.join(RAIZ, ".agents", "skills"), destino)
    print(".claude/skills refeito a partir de .agents/skills")
    sys.exit(0)

if "--verificar" in sys.argv:
    erros = []
    erros += ["skills diferentes entre .agents e .claude (rode --sincronizar): " + k for k in skills_diferentes()]
    erros += ["referência quebrada: " + q for q in referencias_quebradas()]
    erros += ["órfão: " + o for o in orfaos_do_motor()]
    erros += ["class_name repetido: " + c for c in classes_repetidas()]
    for e in erros:
        print(e)
    print("verificação: %d problema(s)" % len(erros))
    sys.exit(1 if erros else 0)

assets = [r for r in todos if r.startswith("assets/") and os.path.splitext(r)[1].lower() in EXT_ASSET]
sem_uso = [r for r in assets if not em_uso(r)]
total_sem_uso = sum(tamanho[r] for r in sem_uso)

print("=" * 70)
print("ASSETS: %d arquivos, %s" % (len(assets), mb(sum(tamanho[r] for r in assets))))
print("sem uso aparente: %d arquivos, %s" % (len(sem_uso), mb(total_sem_uso)))
por_pasta = {}
for r in sem_uso:
    pasta = "/".join(r.split("/")[:3])
    por_pasta.setdefault(pasta, []).append(r)
for pasta in sorted(por_pasta, key=lambda p: -sum(tamanho[x] for x in por_pasta[p])):
    lista = por_pasta[pasta]
    print("  %-40s %4d arquivos  %s" % (pasta, len(lista), mb(sum(tamanho[x] for x in lista))))
    if TUDO:
        for x in sorted(lista):
            print("       ", x)

# ------------------------------------------------------------------ órfãos do motor
orfaos = []
for r in todos:
    if r.endswith(".import"):
        if not os.path.exists(os.path.join(RAIZ, r[:-7])):
            orfaos.append(r)
    elif r.endswith(".uid"):
        if not os.path.exists(os.path.join(RAIZ, r[:-4])):
            orfaos.append(r)
print("=" * 70)
print("ÓRFÃOS (.import/.uid sem o arquivo): %d" % len(orfaos))
for r in orfaos[: (None if TUDO else 15)]:
    print("   ", r)

# ------------------------------------------------------------------ scripts
scripts = [r for r in todos if r.endswith(".gd") and r.startswith("scripts/")]
conteudo = {r: ler(os.path.join(RAIZ, r)) for r in scripts}
sem_uso_gd = []
for r in scripts:
    texto = conteudo[r]
    m = re.search(r"^class_name\s+(\w+)", texto, re.M)
    nome = m.group(1) if m else None
    outros = "\n".join(t for k, t in conteudo.items() if k != r) + "\n" + fontes
    usado = False
    if nome and re.search(r"(?<![A-Za-z0-9_])" + nome + r"(?![A-Za-z0-9_])", outros):
        usado = True
    if ("res://" + r) in outros or os.path.basename(r) in outros:
        usado = True
    if not usado and r.endswith("main.gd"):
        usado = True
    if not usado:
        sem_uso_gd.append(r)
print("=" * 70)
print("SCRIPTS: %d; sem nenhuma referência: %d" % (len(scripts), len(sem_uso_gd)))
for r in sem_uso_gd:
    print("   ", r, "(%d linhas)" % conteudo[r].count("\n"))

# ------------------------------------------------------------------ funções que ninguém chama
CALLBACKS = {"_ready", "_process", "_physics_process", "_input", "_unhandled_input", "_draw", "_init", "_enter_tree",
             "_exit_tree", "_notification", "_to_string", "_get", "_set", "_unhandled_key_input", "_gui_input", "_initialize"}
todo_gd = "\n".join(conteudo.values()) + "\n" + "\n".join(ler(os.path.join(RAIZ, r)) for r in todos if r.startswith("tests/") and r.endswith(".gd")) + "\n" + fontes
mortas = []
for r in scripts:
    for m in re.finditer(r"^(?:static )?func (\w+)\(", conteudo[r], re.M):
        nome = m.group(1)
        if nome in CALLBACKS:
            continue
        if len(re.findall(r"(?<![A-Za-z0-9_])" + re.escape(nome) + r"(?![A-Za-z0-9_])", todo_gd)) <= 1:
            mortas.append("%s: %s" % (r, nome))
print("=" * 70)
print("FUNÇÕES SEM NENHUMA CHAMADA: %d" % len(mortas))
for x in mortas:
    print("   ", x)

# ------------------------------------------------------------------ duplicados
por_hash = {}
for r in assets:
    if tamanho[r] < 2048:
        continue
    with open(os.path.join(RAIZ, r), "rb") as f:
        h = hashlib.md5(f.read()).hexdigest()
    por_hash.setdefault(h, []).append(r)
dups = [v for v in por_hash.values() if len(v) > 1]
print("=" * 70)
print("DUPLICADOS (conteúdo idêntico): %d grupos, %s sobrando" % (len(dups), mb(sum(tamanho[g[0]] * (len(g) - 1) for g in dups))))
for g in dups[: (None if TUDO else 10)]:
    print("   ", " = ".join(g))

# ------------------------------------------------------------------ pesos fora do jogo
print("=" * 70)
for pasta in ("docs", "referencias", "tools", "screenshots", "tests"):
    p = os.path.join(RAIZ, pasta)
    if not os.path.isdir(p):
        continue
    total = 0
    n = 0
    for pasta_, dirs, nomes in os.walk(p):
        dirs[:] = [d for d in dirs if d not in {"godot-4.7.2", "gh", "__pycache__"}]
        for nome in nomes:
            total += os.path.getsize(os.path.join(pasta_, nome))
            n += 1
    print("%-14s %5d arquivos  %s" % (pasta + "/", n, mb(total)))
print("=" * 70)
