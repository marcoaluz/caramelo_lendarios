#!/usr/bin/env python3
"""Gera reports/cartas/index.html: galeria dinâmica das cartas de guardião.

Só biblioteca padrão. Lê:
  data/cartas.json                       (lista de guardiões e camadas)
  scripts/ui/guardian_card_guardians.gd  (geometria de cada carta)
  scripts/ui/guardian_card_styles.gd     (aparência de Bronze..Ultimate)
  scripts/ui/guardian_card.gd            (constantes de recorte)
  scripts/data/guardians.gd              (nomes)
  assets/ui/cartas/                      (peças; as que faltam caem no mesmo fallback do jogo)
e escreve um único index.html (CSS e JS embutidos, imagens por caminho relativo).

Uso:  python tools/gerar_cartas_html.py [--saida reports/cartas/index.html] [--sem-cache] [--cartas outro.json]
Rodar de novo sempre que entrar guardião, peça ou geometria nova. Não usa o Godot.
Não altera nada do jogo: só escreve dentro de reports/cartas/.
"""
import json
import os
import re
import struct
import sys
import zlib
from datetime import datetime
from itertools import accumulate
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
HERE = Path(__file__).resolve().parent / "cartas_html"
CARTAS = ROOT / "data" / "cartas.json"
GEOM_GD = ROOT / "scripts/ui/guardian_card_guardians.gd"
STYLES_GD = ROOT / "scripts/ui/guardian_card_styles.gd"
CARD_GD = ROOT / "scripts/ui/guardian_card.gd"
DATA_GD = ROOT / "scripts/ui/guardian_card_data.gd"
GUARDIANS_GD = ROOT / "scripts/data/guardians.gd"

# Peças que o Marco já avisou que serão refeitas: id do guardião -> camadas "provisórias".
PROVISIONAL = {}

LAYER_KEYS = [
    "cenario", "pose_carta", "pose_ultimate", "primeiro_plano", "moldura", "ornamento_epico",
    "prata_motivo", "ouro_flora", "platina_cristais",
]
FALLBACK_SCENERY = "assets/backgrounds/mata/mata_manha_v3.png"
SPRITE_FOLDERS = {"cobra": "cobra_grande"}
COMMON = "assets/ui/cartas/comum/"
CANVAS = (640, 864)


# ---------------------------------------------------------------- leitor de literais do GDScript
_TOKEN = re.compile(r'\s*(?:(#[^\n]*)|("(?:[^"\\]|\\.)*")|(-?\d+(?:\.\d+)?)|([A-Za-z_]\w*)|(:=|[{}\[\](),:=]))')


class GdLiteral:
    """Lê dicionários, listas, números, textos, bool e Rect2/Vector2/Color de um .gd."""

    def __init__(self, text, start):
        self.tokens = []
        pos = start
        depth = 0
        while pos < len(text):
            m = _TOKEN.match(text, pos)
            if not m:
                break
            pos = m.end()
            if m.group(1):
                continue
            tok = m.group(0).strip()
            self.tokens.append(tok)
            if tok in "{[(":
                depth += 1
            elif tok in "}])":
                depth -= 1
                if depth == 0:
                    break
        self.i = 0

    def peek(self):
        return self.tokens[self.i] if self.i < len(self.tokens) else None

    def take(self):
        tok = self.tokens[self.i]
        self.i += 1
        return tok

    def value(self):
        tok = self.take()
        if tok == "{":
            out = {}
            while self.peek() != "}":
                key = self.value()
                assert self.take() == ":"
                out[key] = self.value()
                if self.peek() == ",":
                    self.take()
            self.take()
            return out
        if tok == "[":
            out = []
            while self.peek() != "]":
                out.append(self.value())
                if self.peek() == ",":
                    self.take()
            self.take()
            return out
        if tok.startswith('"'):
            return json.loads(tok)
        if re.fullmatch(r"-?\d+", tok):
            return int(tok)
        if re.fullmatch(r"-?\d+\.\d+", tok):
            return float(tok)
        if tok in ("true", "false"):
            return tok == "true"
        if self.peek() == "(":  # Rect2(...), Vector2(...), Color(...)
            self.take()
            args = []
            while self.peek() != ")":
                args.append(self.value())
                if self.peek() == ",":
                    self.take()
            self.take()
            return args
        return tok


def gd_const(path, name):
    text = path.read_text(encoding="utf-8")
    m = re.search(r"^(?:static )?const %s\s*(?::=|=|:\s*\w+\s*=)\s*" % re.escape(name), text, re.M)
    if not m:
        raise SystemExit("constante %s não encontrada em %s" % (name, path))
    return GdLiteral(text, m.end()).value()


# ---------------------------------------------------------------- PNG (só tamanho e alfa)
def read_png_alpha(path):
    """(largura, altura, linhas_de_alfa|None). None = sem canal alfa (ou formato não suportado)."""
    data = path.read_bytes()
    if data[:8] != b"\x89PNG\r\n\x1a\n":
        raise ValueError("não é PNG")
    pos = 8
    idat = []
    header = None
    trns = None
    while pos < len(data):
        (length,) = struct.unpack(">I", data[pos:pos + 4])
        kind = data[pos + 4:pos + 8]
        chunk = data[pos + 8:pos + 8 + length]
        pos += 12 + length
        if kind == b"IHDR":
            header = struct.unpack(">IIBBBBB", chunk)
        elif kind == b"tRNS":
            trns = chunk
        elif kind == b"IDAT":
            idat.append(chunk)
        elif kind == b"IEND":
            break
    width, height, depth, ctype, _, _, interlace = header
    # None = opaco (sem canal alfa); False = formato que este leitor não lê.
    if interlace or depth != 8:
        return width, height, False
    if ctype in (0, 2) or (ctype == 3 and trns is None):
        return width, height, None
    if ctype == 3:
        return width, height, False
    channels = {4: 2, 6: 4}[ctype]
    alpha_at = channels - 1
    raw = zlib.decompress(b"".join(idat))
    stride = 1 + width * channels
    rows = []
    prev = bytes(width)
    for y in range(height):
        base = y * stride
        ftype = raw[base]
        cur = raw[base + 1:base + stride][alpha_at::channels]
        if ftype == 1:
            cur = bytes(accumulate(cur, lambda s, x: (s + x) & 255))
        elif ftype == 2:
            cur = bytes((x + b) & 255 for x, b in zip(cur, prev))
        elif ftype == 3:
            out = bytearray(width)
            left = 0
            for x in range(width):
                left = (cur[x] + ((left + prev[x]) >> 1)) & 255
                out[x] = left
            cur = bytes(out)
        elif ftype == 4:
            out = bytearray(width)
            left = 0
            ul = 0
            for x in range(width):
                up = prev[x]
                p = left + up - ul
                pa, pb, pc = abs(p - left), abs(p - up), abs(p - ul)
                pred = left if (pa <= pb and pa <= pc) else (up if pb <= pc else ul)
                left = (cur[x] + pred) & 255
                out[x] = left
                ul = up
            cur = bytes(out)
        rows.append(cur)
        prev = cur
    return width, height, rows


def png_size(path):
    data = path.read_bytes()[:32]
    w, h = struct.unpack(">II", data[16:24])
    return w, h


def used_rect(rows, width, height, min_alpha):
    """Caixa dos pixels com alfa > min_alpha (como Image.get_used_rect depois do corte de alfa)."""
    table = bytes(1 if i > min_alpha else 0 for i in range(256))
    top = bottom = None
    left, right = width, -1
    for y, row in enumerate(rows):
        if max(row) <= min_alpha:
            continue
        flags = row.translate(table)
        first, last = flags.find(1), flags.rfind(1)
        left, right = min(left, first), max(right, last)
        if top is None:
            top = y
        bottom = y
    if top is None:
        return [0, 0, width, height]
    return [left, top, right - left + 1, bottom - top + 1]


# ---------------------------------------------------------------- máscara da janela
def flood_window(rows, width, height, seed):
    """Flood fill a partir do centro da janela sobre o alfa da moldura (alfa < 0,5). Devolve linhas-bit."""
    inside = bytearray(width * height)
    stack = [seed[1] * width + seed[0]]
    inside[stack[0]] = 1
    while stack:
        at = stack.pop()
        y, x = divmod(at, width)
        for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
            if nx < 0 or ny < 0 or nx >= width or ny >= height:
                continue
            n = ny * width + nx
            if inside[n] or rows[ny][nx] > 127:
                continue
            inside[n] = 1
            stack.append(n)
    flip = bytes(48 + (i & 1) for i in range(256))
    out = []
    for y in range(height):
        bits = bytes(inside[y * width:(y + 1) * width]).translate(flip)
        out.append(int(bits[::-1], 2))
    return out


def arch_rows(window, width, height):
    """Janela em arco do desenho de reserva (guardian_card_frame.gd::_arch), como linhas-bit."""
    import math
    x, y, w, h = window
    half = w * 0.5
    rise = half * 0.9
    out = [0] * height
    for row in range(int(h)):
        inset = 0.0
        if row < rise:
            t = (rise - row - 0.5) / rise
            inset = half * (1.0 - math.sqrt(max(0.0, 1.0 - t * t)))
        left = int(math.floor(x + inset + 0.5))
        wid = int(math.floor(x + w - inset + 0.5)) - left
        yy = int(y) + row
        if wid > 0 and 0 <= yy < height:
            out[yy] = ((1 << wid) - 1) << left
    return out


def dilate(rows, width, radius=3):
    """Cada pixel dentro vira um quadrado (2r+1) (o jogo alarga a máscara 3 px)."""
    full = (1 << width) - 1
    wide = []
    for m in rows:
        acc = m
        for d in range(1, radius + 1):
            acc |= (m << d) | (m >> d)
        wide.append(acc & full)
    out = []
    for y in range(len(wide)):
        acc = 0
        for d in range(-radius, radius + 1):
            if 0 <= y + d < len(wide):
                acc |= wide[y + d]
        out.append(acc)
    return out


def mask_path(rows, width):
    """Caminho SVG da máscara. Uma única faixa por linha vira polígono; senão, retângulos."""
    runs_by_row = []
    for m in rows:
        if m == 0:
            runs_by_row.append([])
            continue
        bits = bin(m)[2:][::-1]
        runs_by_row.append([(g.start(), g.end()) for g in re.finditer(r"1+", bits)])
    ys = [y for y, r in enumerate(runs_by_row) if r]
    if not ys:
        return ""
    y0, y1 = ys[0], ys[-1]
    single = all(len(runs_by_row[y]) == 1 for y in range(y0, y1 + 1))
    if single:
        left, right = [], []
        for y in range(y0, y1 + 1):
            (a, b), = runs_by_row[y]
            if not left or left[-1][0] != a:
                left.append((a, y))
            if not right or right[-1][0] != b:
                right.append((b, y))
        pts = list(left)
        pts.append((left[-1][0], y1 + 1))
        pts.append((right[-1][0], y1 + 1))
        pts.extend(reversed(right))
        return "M" + "L".join("%d %d" % p for p in pts) + "Z"
    parts = []
    y = y0
    while y <= y1:
        runs = runs_by_row[y]
        n = y + 1
        while n <= y1 and runs_by_row[n] == runs:
            n += 1
        for a, b in runs:
            parts.append("M%d %dh%dv%.1fh-%dz" % (a, y, b - a, (n - y) + 0.5, b - a))
        y = n
    return "".join(parts)


# ---------------------------------------------------------------- moldura de reserva (em código)
def code_frame_png(window, dest):
    """Replica guardian_card_frame.gd (madeira, arco, placa, pergaminho) e grava um PNG RGBA."""
    import math
    w, h = CANVAS
    img = [bytearray(w * 4) for _ in range(h)]
    OUTLINE = (51, 26, 10)
    WOOD = (115, 69, 33)
    WOOD_LIGHT = (168, 112, 56)
    PAPER = (230, 204, 153)

    def span(rect, row, inset, color):
        x, y, rw, rh = rect
        left = int(math.floor(x + inset + 0.5))
        width = int(math.floor(x + rw - inset + 0.5)) - left
        yy = int(y) + row
        if width <= 0 or not 0 <= yy < h:
            return
        left2 = max(0, left)
        right = min(w, left + width)
        if right > left2:
            img[yy][left2 * 4:right * 4] = bytes((color[0], color[1], color[2], color[3] if len(color) > 3 else 255)) * (right - left2)

    def rounded(rect, radius, color):
        for row in range(int(rect[3])):
            edge = min(row + 0.5, rect[3] - row - 0.5)
            inset = 0.0
            if edge < radius:
                inset = radius - math.sqrt(radius * radius - (radius - edge) ** 2)
            span(rect, row, inset, color)

    def arch(rect, color):
        half = rect[2] * 0.5
        rise = half * 0.9
        for row in range(int(rect[3])):
            inset = 0.0
            if row < rise:
                t = (rise - row - 0.5) / rise
                inset = half * (1.0 - math.sqrt(max(0.0, 1.0 - t * t)))
            span(rect, row, inset, color)

    def grow(rect, n):
        return (rect[0] - n, rect[1] - n, rect[2] + 2 * n, rect[3] + 2 * n)

    body = (134, 98, 372, 686)
    plank = (166, 492, 310, 62)
    parchment = (176, 566, 290, 196)
    rounded(grow(body, 5), 34.0, OUTLINE)
    rounded(body, 30.0, WOOD)
    vein = tuple(int(c * 0.82) for c in WOOD)
    for i in range(int(body[0]) + 14, int(body[0] + body[2]) - 14, 22):
        for yy in range(int(body[1]) + 20, int(body[1] + body[3]) - 20):
            img[yy][i * 4:(i + 3) * 4] = bytes(vein + (255,)) * 3
    arch(grow(window, 18), OUTLINE)
    arch(grow(window, 14), WOOD_LIGHT)
    arch(grow(window, 4), OUTLINE)
    arch(window, (0, 0, 0, 0))
    rounded(grow(plank, 4), 18.0, OUTLINE)
    rounded(plank, 15.0, WOOD_LIGHT)
    rounded(grow(parchment, 4), 22.0, OUTLINE)
    rounded(parchment, 19.0, PAPER)
    raw = b"".join(b"\x00" + bytes(r) for r in img)

    def chunk(kind, payload):
        body_ = kind + payload
        return struct.pack(">I", len(payload)) + body_ + struct.pack(">I", zlib.crc32(body_) & 0xFFFFFFFF)

    png = (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0))
           + chunk(b"IDAT", zlib.compress(raw, 6)) + chunk(b"IEND", b""))
    dest.parent.mkdir(parents=True, exist_ok=True)
    dest.write_bytes(png)


# ---------------------------------------------------------------- montagem dos dados
REL_PREFIX = "../../"  # from the output folder back to the project root (default: reports/cartas/)


def rel(path_from_root):
    """Caminho relativo a partir da pasta de saída (padrão: reports/cartas/)."""
    return REL_PREFIX + path_from_root


def res_to_rel(res):
    return res[len("res://"):] if res.startswith("res://") else res


class Cache:
    def __init__(self, path, enabled):
        self.path = path
        self.enabled = enabled
        self.data = {}
        if enabled and path.exists():
            try:
                self.data = json.loads(path.read_text(encoding="utf-8"))
            except (ValueError, OSError):
                self.data = {}
        self.dirty = False

    def key(self, file, extra=""):
        st = file.stat()
        return "%s|%d|%d|%s" % (file.relative_to(ROOT).as_posix(), st.st_size, int(st.st_mtime), extra)

    def get(self, key):
        return self.data.get(key)

    def put(self, key, value):
        self.data[key] = value
        self.dirty = True

    def save(self):
        if self.enabled and self.dirty:
            self.path.parent.mkdir(parents=True, exist_ok=True)
            self.path.write_text(json.dumps(self.data), encoding="utf-8")


def texture_info(rel_path, notes):
    file = ROOT / rel_path
    w, h = png_size(file)
    return {"src": rel(rel_path), "w": w, "h": h}


def alpha_rows(rel_path, cache):
    file = ROOT / rel_path
    w, h, rows = read_png_alpha(file)
    return w, h, rows


def common_border_rule():
    """Borda de metal comum em todas as cartas (mesma regra de guardian_card_guardians.gd::geometry)."""
    return {k: gd_const(GEOM_GD, k) for k in (
        "COMMON_BORDER", "COMMON_BORDER_RECT", "COMMON_BACKING", "NO_COMMON_BORDER")}


def build_guardian(gid, entry, geometry_table, default_geom, names, cache, outdir, warnings):
    geom = dict(geometry_table.get(gid, default_geom))
    rule = common_border_rule()
    border = geom.get("border")
    if rule["COMMON_BORDER"] and gid not in rule["NO_COMMON_BORDER"] and not (border and border[2] > 0):
        geom["border"] = rule["COMMON_BORDER_RECT"]
        geom["backing"] = rule["COMMON_BACKING"]
    own_geometry = gid in geometry_table
    notes = []
    if not own_geometry:
        notes.append("sem geometria própria (usa a carta padrão do jogo)")

    def exists(key):
        path = str(entry.get(key, ""))
        if path == "":
            return None
        rel_path = res_to_rel(path)
        if (ROOT / rel_path).is_file():
            return rel_path
        warnings.append("%s: %s aponta para arquivo inexistente (%s)" % (gid, key, path))
        return None

    paths = {k: exists(k) for k in LAYER_KEYS}
    if paths["cenario"] is None:
        paths["cenario"] = FALLBACK_SCENERY
        notes.append("cenário da Mata (fallback)")
    if paths["pose_carta"] is None:
        folder = SPRITE_FOLDERS.get(gid, gid)
        base = "assets/sprites/%s/%s_base_v3.png" % (folder, folder)
        if (ROOT / base).is_file():
            paths["pose_carta"] = base
            notes.append("pose = sprite base (fallback)")
    if paths["pose_ultimate"] is None:
        paths["pose_ultimate"] = paths["pose_carta"]
        if paths["pose_carta"]:
            notes.append("pose da Ultimate = pose da carta (fallback)")
    layers = {}
    pose_used = {}
    for key in LAYER_KEYS:
        rel_path = paths[key]
        if rel_path is None:
            layers[key] = None
            continue
        layers[key] = texture_info(rel_path, notes)
    # Moldura: sem arquivo, a carta usa a moldura desenhada em código.
    window = geom["window"]
    if layers["moldura"] is None:
        name = "moldura_codigo_%s.png" % ("_".join(str(int(v)) for v in window))
        dest = outdir / "gerado" / name
        if not dest.exists():
            code_frame_png(tuple(window), dest)
        layers["moldura"] = {"src": "gerado/" + name, "w": CANVAS[0], "h": CANVAS[1]}
        notes.append("moldura desenhada em código (fallback)")
        rows = arch_rows(window, CANVAS[0], CANVAS[1])
        frame_rows = None
    else:
        frame_rows = True
    # Poses: caixa dos pixels visíveis.
    min_alpha = int(geom["pose_alpha"])
    for key in ("pose_carta", "pose_ultimate"):
        rel_path = paths[key]
        if rel_path is None:
            continue
        file = ROOT / rel_path
        ckey = cache.key(file, "used%d" % min_alpha)
        got = cache.get(ckey)
        if got is None:
            w, h, arows = read_png_alpha(file)
            got = used_rect(arows, w, h, min_alpha) if arows else [0, 0, w, h]
            if arows is False:
                warnings.append("%s: %s com formato de PNG sem leitura de alfa; usando a imagem inteira" % (gid, key))
            cache.put(ckey, got)
        pose_used[key] = got
    # Máscara da janela.
    if frame_rows:
        mfile = ROOT / paths["moldura"]
        ckey = cache.key(mfile, "janela")
        path = cache.get(ckey)
        if path is None:
            w, h, mrows = read_png_alpha(mfile)
            if not mrows:
                warnings.append("%s: moldura sem alfa legível; janela retangular" % gid)
                rows = arch_rows(window, CANVAS[0], CANVAS[1])
            else:
                rows = flood_window(mrows, w, h, WINDOW_SEED)
            path = mask_path(dilate(rows, CANVAS[0]), CANVAS[0])
            cache.put(ckey, path)
    else:
        path = mask_path(dilate(rows, CANVAS[0]), CANVAS[0])
    present = sum(1 for k in LAYER_KEYS if entry.get(k) and paths[k] == res_to_rel(str(entry.get(k))))
    return {
        "id": gid,
        "name": names.get(gid) or geom.get("name") or gid,
        "geom": geom,
        "layers": layers,
        "pose_used": pose_used,
        "window_path": path,
        "notes": notes,
        "pieces": present,
        "provisional": PROVISIONAL.get(gid, []),
    }


def main():
    global WINDOW_SEED, REL_PREFIX
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    args = sys.argv[1:]
    use_cache = "--sem-cache" not in args
    out = ROOT / "reports" / "cartas" / "index.html"
    if "--saida" in args:
        out = Path(args[args.index("--saida") + 1]).resolve()
    outdir = out.parent
    outdir.mkdir(parents=True, exist_ok=True)
    REL_PREFIX = Path(os.path.relpath(ROOT, outdir)).as_posix().rstrip("/") + "/"

    source = CARTAS
    if "--cartas" in args:
        source = Path(args[args.index("--cartas") + 1]).resolve()
    cartas = json.loads(source.read_text(encoding="utf-8"))
    guardians = cartas.get("guardians", {})
    geometry_table = gd_const(GEOM_GD, "TABLE")
    default_geom = gd_const(GEOM_GD, "DEFAULT")
    styles = gd_const(STYLES_GD, "TABLE")
    style_names = gd_const(STYLES_GD, "NAMES")
    WINDOW_SEED = gd_const(CARD_GD, "WINDOW_SEED")
    consts = {k: gd_const(CARD_GD, k) for k in (
        "CANVAS", "BORDER_USED", "WING_LEFT", "WING_RIGHT", "MEDAL", "GEM", "PARALLAX", "BLEED")}
    names_src = gd_const(GUARDIANS_GD, "GUARDIANS")
    names = {k: v.get("name", k) for k, v in names_src.items()}
    chaves = ["metal", "iridescence", "shine", "saturation", "brightness", "tint_top", "tint_bottom",
              "fog_color", "fog", "stars_sky", "rays", "ray_color", "holo", "holo_colorful", "gem",
              "gem_lit", "particles", "particle_colors", "pose_tint"]
    for row in styles:
        for k in chaves:
            if k not in row:
                raise SystemExit("estilo sem a chave %s (guardian_card_styles.gd mudou?)" % k)

    cache = Cache(outdir / "_cache.json", use_cache)
    warnings = []
    cards = []
    for gid, row in guardians.items():
        entry = row.get("layers", {})
        cards.append(build_guardian(gid, entry, geometry_table, default_geom, names, cache, outdir, warnings))
    cache.save()

    sheets = {}
    for key, rel_path in (("metal", COMMON + "folha_metal.png"), ("wood", COMMON + "folha_madeira.png"),
                          ("border", COMMON + "borda_metal.png")):
        if not (ROOT / rel_path).is_file():
            raise SystemExit("peça comum ausente: " + rel_path)
        sheets[key] = texture_info(rel_path, [])

    data = {
        "styles": [{k: v for k, v in row.items()} for row in styles],
        "style_names": style_names,
        "consts": consts,
        "sheets": sheets,
        "font": rel("assets/fonts/Baloo2-Variable.ttf"),
        "guardians": cards,
        "generated": datetime.now().strftime("%d/%m/%Y %H:%M"),
    }
    template = (HERE / "template.html").read_text(encoding="utf-8")
    html = (template
            .replace("/*__CSS__*/", (HERE / "app.css").read_text(encoding="utf-8")
                     .replace("../../assets/", REL_PREFIX + "assets/"))
            .replace("/*__JS__*/", (HERE / "app.js").read_text(encoding="utf-8"))
            .replace("/*__DATA__*/", json.dumps(data, ensure_ascii=False, separators=(",", ":"))
                     .replace("</", "<\\/")))
    out.write_text(html, encoding="utf-8")

    # Verificação: todo caminho relativo citado na página existe.
    missing = []
    for m in set(re.findall(r'"((?:%s|gerado/)[^"]+\.(?:png|ttf))"' % re.escape(REL_PREFIX), html)):
        if not (outdir / m).resolve().is_file():
            missing.append(m)
    for w in warnings:
        print("AVISO:", w)
    for card in cards:
        extra = ("  [" + "; ".join(card["notes"]) + "]") if card["notes"] else ""
        print("  %-12s %d/9 peças%s" % (card["id"], card["pieces"], extra))
    if missing:
        print("ERRO: caminhos que não existem:", *sorted(missing), sep="\n  ")
        sys.exit(1)
    print("OK: %d guardiões -> %s (%d KB)" % (len(cards), out, out.stat().st_size // 1024))


if __name__ == "__main__":
    main()
