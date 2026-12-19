#!/usr/bin/env python3
"""Gera o site estático em site/ (index.html + cartas.html + img/ + fonts/).

Só biblioteca padrão. Lê:
  tools/site/passos.json   (andamento do projeto e estado dos personagens)
  tools/site/template.html, tools/site/estilo.css
  data/cartas.json         (quais guardiões têm carta)
  assets/sprites/<pasta>/  (imagens dos personagens)
  tools/gerar_cartas_html.py (galeria de cartas, chamada com --saida site/cartas.html)

As imagens usadas são COPIADAS para site/img/ e as fontes para site/fonts/, de modo que a
pasta site/ é portátil (pode ser movida ou publicada sem o resto do projeto).

Uso:  python tools/gerar_site.py [--passos caminho/passos.json] [--saida site]
Não usa o Godot, não acessa a rede e não altera nada fora de site/.
"""
import html
import json
import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
HERE = Path(__file__).resolve().parent / "site"
SPRITES = ROOT / "assets" / "sprites"
CARDS_TOOL = ROOT / "tools" / "gerar_cartas_html.py"
# Ids whose sprite folder has a different name.
FOLDERS = {"cobra": "cobra_grande"}
# Characters without a card yet: always listed, with base art or a neutral frame.
NO_CARD = []  # all characters now have a (preview) card
IN_ASSEMBLY = set()  # ids whose card is still being assembled
EXCLUDED = {"negrinho_pastoreio"}  # D9: not shown
POSE_SUFFIXES = ("parado_v3", "idle_v3", "base_v3")
STATES = {"pronto": "pronto", "montagem": "carta em montagem", "producao": "arte em produção"}


def esc(text):
    return html.escape(str(text), quote=True)


def lines(items):
    items = [item_text(i) for i in (items or [])]
    items = [i for i in items if i.strip()]
    if not items:
        return '<p class="legenda">Nada por aqui.</p>'
    return "<ul>" + "".join("<li>%s</li>" % esc(i) for i in items) + "</ul>"


def item_text(item):
    """A list entry is a plain string or {fase, codigo, titulo, linha}."""
    if isinstance(item, dict):
        head = " ".join(x for x in (item.get("codigo", ""), "-", item.get("titulo", "")) if x and x != "-" or x == "-" and item.get("codigo"))
        return (head + ". " + item["linha"]) if item.get("linha") else head
    return str(item)


def progress_bar(count):
    done = int(count.get("concluidos", 0))
    total = done + int(count.get("pendentes", 0)) + int(count.get("bloqueados", 0))
    pct = round(100 * done / total) if total > 0 else 0
    return ('<div class="barra" role="progressbar" aria-valuemin="0" aria-valuemax="%d" aria-valuenow="%d">'
            '<span style="width:%d%%"></span></div><p class="legenda">%d de %d (%d%%)</p>'
            % (total, done, pct, done, total, pct))


def find_image(pid, card_pose):
    """First existing: sprite parado/idle/base v3, then the card pose. Returns project-relative path or None."""
    folder = FOLDERS.get(pid, pid)
    for suffix in POSE_SUFFIXES:
        f = SPRITES / folder / ("%s_%s.png" % (folder, suffix))
        if f.is_file():
            return f.relative_to(ROOT).as_posix()
    if card_pose and (ROOT / card_pose).is_file():
        return card_pose
    return None


def copy_image(rel_path, outdir):
    """Copy a project file into site/img/ keeping its path below assets/. Returns the site-relative URL."""
    sub = rel_path[len("assets/"):] if rel_path.startswith("assets/") else rel_path
    dest = outdir / "img" / sub
    dest.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(ROOT / rel_path, dest)
    return "img/" + sub


def card_pose_of(entry):
    pose = str(entry.get("layers", {}).get("pose_carta", ""))
    return pose[len("res://"):] if pose.startswith("res://") else pose


def character_card(pid, name, state, cards, outdir):
    entry = cards.get(pid)
    has_card = entry is not None and pid not in IN_ASSEMBLY
    img = find_image(pid, card_pose_of(entry) if entry else "")
    if img:
        pic = '<img src="%s" alt="%s" loading="lazy">' % (esc(copy_image(img, outdir)), esc(name))
    else:
        pic = '<div class="quadro">arte em produção</div>'
    if pid in IN_ASSEMBLY:
        state = STATES["montagem"]
    css = "pronto" if "montada" in state else ("montagem" if "montagem" in state else "")
    link = '<a href="cartas.html#%s">Ver a carta</a>' % esc(pid) if has_card else ""
    return ('<article class="cartao" id="%s">%s<h3>%s</h3><span class="selo %s">%s</span>%s</article>'
            % (esc(pid), pic, esc(name), css, esc(state), link))


def build_cards_page(outdir):
    """Run the card gallery generator into site/cartas.html, then move its images into site/img/."""
    target = outdir / "cartas.html"
    cmd = [sys.executable, str(CARDS_TOOL), "--saida", str(target), "--sem-cache"]
    res = subprocess.run(cmd, capture_output=True, text=True, encoding="utf-8")
    if res.returncode != 0:
        sys.exit("gerar_cartas_html falhou:\n" + res.stdout + res.stderr)
    # The tool points at the project tree ("../assets/..."): copy each file and rewrite to img/.
    prefix = Path(__import__("os").path.relpath(ROOT, outdir)).as_posix().rstrip("/") + "/"
    text = target.read_text(encoding="utf-8")

    def swap(m):
        rel_path = m.group(1)
        return copy_image(rel_path, outdir)

    pattern = re.compile(re.escape(prefix) + r"(assets/[^\"')\\]+\.(?:png|ttf))")
    text = pattern.sub(swap, text)
    back = ('<a href="index.html" style="position:fixed;top:8px;left:8px;z-index:9999;padding:4px 10px;'
            'border-radius:999px;background:#2e261cdd;color:#f2a03d;font:700 14px sans-serif;'
            'text-decoration:none">Voltar</a>')
    text = text.replace("<body>", "<body>" + back, 1) if "<body>" in text else text
    target.write_text(text, encoding="utf-8")


def check_links(outdir):
    """Every local src/href/url() in the generated pages and CSS must point to an existing file."""
    bad = []
    for f in (outdir / "index.html", outdir / "cartas.html", outdir / "estilo.css"):
        text = f.read_text(encoding="utf-8")
        refs = re.findall(r'(?:src|href)="([^"#]+)', text) + re.findall(r"url\('([^']+)'\)", text)
        refs += re.findall(r'"((?:img|gerado|fonts)/[^"]+\.(?:png|ttf))"', text)
        for r in set(refs):
            if "${" in r:  # JS template literal, not a real path
                continue
            if re.match(r"^(?:[a-z]+:|//|data:)", r):
                if r.startswith(("http", "//")):
                    bad.append("%s: URL externa %s" % (f.name, r))
                continue
            if not (f.parent / r).resolve().is_file():
                bad.append("%s: %s" % (f.name, r))
    return bad


def main():
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    args = sys.argv[1:]
    passos_path = HERE / "passos.json"
    if "--passos" in args:
        passos_path = Path(args[args.index("--passos") + 1]).resolve()
    outdir = ROOT / "site"
    if "--saida" in args:
        outdir = Path(args[args.index("--saida") + 1]).resolve()
    if not passos_path.is_file():
        sys.exit("passos.json não encontrado: %s" % passos_path)
    passos = json.loads(passos_path.read_text(encoding="utf-8"))
    cards = json.loads((ROOT / "data" / "cartas.json").read_text(encoding="utf-8")).get("guardians", {})

    outdir.mkdir(parents=True, exist_ok=True)
    (outdir / "fonts").mkdir(exist_ok=True)
    for font in ("Baloo2-Variable.ttf", "Nunito-Variable.ttf"):
        shutil.copy2(ROOT / "assets" / "fonts" / font, outdir / "fonts" / font)
    shutil.copy2(HERE / "estilo.css", outdir / "estilo.css")

    chars = [c for c in passos.get("personagens_status", []) if c.get("id") not in EXCLUDED]
    seen = {c["id"] for c in chars}
    for pid, name in NO_CARD:
        if pid not in seen:
            chars.append({"id": pid, "nome": name, "estado": STATES["producao"]})
    cartoes = "\n".join(character_card(c["id"], c.get("nome", c["id"]), c.get("estado", STATES["producao"]), cards, outdir)
                        for c in chars)

    values = {
        "fase_atual": esc(passos.get("fase_atual", "")),
        "barra": progress_bar(passos.get("contagem", {})),
        "pronto": lines(passos.get("pronto")),
        "em_andamento": lines(passos.get("em_andamento")),
        "proximos_passos": lines(passos.get("proximos_passos")),
        "pendencias": lines(passos.get("pendencias")),
        "atualizado_em": esc(passos.get("atualizado_em", "")),
        "cartoes": cartoes,
    }
    page = (HERE / "template.html").read_text(encoding="utf-8")
    for key, val in values.items():
        page = page.replace("{{%s}}" % key, val)
    (outdir / "index.html").write_text(page, encoding="utf-8")
    build_cards_page(outdir)

    bad = check_links(outdir)
    if bad:
        print("ERRO: referências quebradas:", *bad, sep="\n  ")
        sys.exit(1)
    n_img = sum(1 for _ in (outdir / "img").rglob("*") if _.is_file())
    print("OK: %d personagens, %d imagens copiadas -> %s" % (len(chars), n_img, outdir))


if __name__ == "__main__":
    main()
