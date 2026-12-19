"""Funcoes comuns para normalizar as 9 camadas de uma carta (mesmo metodo do ET de Varginha).

Usado por normalizar_carta_cuca.py, normalizar_carta_caipora.py e normalizar_carta_boi_bumba.py
(e pelo ornamento t3c do ET). Originais em art/raw/ nunca sao alterados.
Rode sempre com `python -I`; os scripts finos inserem a pasta tools/ no sys.path.
"""
import os
import shutil
from collections import deque

import numpy as np
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RAW = os.path.join(ROOT, "art", "raw")
CANVAS = (640, 864)
ORN = 864


def load(path: str) -> Image.Image:
    return Image.open(path).convert("RGBA")


def components(mask: np.ndarray):
    h, w = mask.shape
    lab = np.zeros((h, w), np.int32)
    n = 0
    out = []
    for y in range(h):
        for x in range(w):
            if mask[y, x] and not lab[y, x]:
                n += 1
                q = deque([(y, x)])
                lab[y, x] = n
                pts = []
                while q:
                    cy, cx = q.popleft()
                    pts.append((cy, cx))
                    for dy in (-1, 0, 1):
                        for dx in (-1, 0, 1):
                            ny, nx = cy + dy, cx + dx
                            if 0 <= ny < h and 0 <= nx < w and mask[ny, nx] and not lab[ny, nx]:
                                lab[ny, nx] = n
                                q.append((ny, nx))
                out.append(pts)
    return out


def pose(src: str, dst: str) -> None:
    """Recorta pelo alfa e recoloca no centro de uma tela 2x o corpo (corpo = 50% da altura)."""
    im = load(src)
    a = np.array(im)
    a[..., 3][a[..., 3] <= 4] = 0
    im = Image.fromarray(a)
    box = im.getchannel("A").point(lambda v: 255 if v > 8 else 0).getbbox()
    body = im.crop(box)
    w, h = body.size
    canvas = Image.new("RGBA", (w * 2, h * 2), (0, 0, 0, 0))
    canvas.paste(body, (w // 2, h // 2))
    canvas.save(dst)
    print(os.path.basename(dst), "corpo", body.size, "tela", canvas.size)


def prata(src: str, dst: str, body_px: float = 85.0, offset=(0, 0)) -> None:
    """2 medalhoes ~body_px px em (160,187)/(480,187) (+offset), tela 640x864; tira pontinhos."""
    im = load(src)
    arr = np.array(im)
    comps = sorted(components(arr[..., 3] > 40), key=len, reverse=True)[:2]
    comps.sort(key=lambda pts: np.mean([p[1] for p in pts]))
    canvas = Image.new("RGBA", CANVAS, (0, 0, 0, 0))
    targets = [(160 + offset[0], 187 + offset[1]), (480 + offset[0], 187 + offset[1])]
    for pts, (tx, ty) in zip(comps, targets):
        ys = np.array([p[0] for p in pts])
        xs = np.array([p[1] for p in pts])
        rgb = arr[ys, xs, :3].astype(int)
        sat = rgb.max(axis=1) - rgb.min(axis=1)
        silver = (arr[ys, xs, 3] > 200) & (sat < 30)
        sx, sy = xs[silver], ys[silver]
        cx, cy = (sx.min() + sx.max()) / 2.0, (sy.min() + sy.max()) / 2.0
        diam = max(sx.max() - sx.min(), sy.max() - sy.min()) + 1
        radius = diam / 2.0 + 1.0
        yy, xx = np.mgrid[0:arr.shape[0], 0:arr.shape[1]]
        dist = np.hypot(xx - cx, yy - cy)
        keep = np.clip((radius - dist) / 1.5, 0.0, 1.0)
        piece = arr.copy()
        piece[..., 3] = (piece[..., 3] * keep).astype(np.uint8)
        side = int(radius * 2) + 4
        crop = Image.fromarray(piece).crop((int(cx - side / 2), int(cy - side / 2),
                                            int(cx - side / 2) + side, int(cy - side / 2) + side))
        k = body_px / diam
        small = crop.resize((max(1, round(side * k)), max(1, round(side * k))), Image.LANCZOS)
        canvas.alpha_composite(small, (round(tx - small.width / 2), round(ty - small.height / 2)))
        print("  medalhao: centro", (round(cx), round(cy)), "diametro", diam, "->", round(diam * k))
    canvas.save(dst)
    print(os.path.basename(dst), "ok")


def primeiro_plano(src: str, dst: str, foot: int = 856, fade: int = 44,
                   spark_area: int = 400, spark_x=(190, 450)) -> None:
    """Desce a faixa ate o pe ficar em y=foot, degrade no pe, apaga luzinhas/fumacas soltas no miolo."""
    im = load(src)
    arr = np.array(im)
    alpha = arr[..., 3].astype(np.float32)
    removed = []
    comps = components(alpha > 0)
    big = max(len(p) for p in comps)
    for pts in comps:
        if len(pts) == big or len(pts) > spark_area:
            continue
        xs = [p[1] for p in pts]
        cx = sum(xs) / len(xs)
        if spark_x[0] <= cx <= spark_x[1]:
            for y, x in pts:
                alpha[y, x] = 0
            removed.append(len(pts))
    arr[..., 3] = np.clip(alpha, 0, 255).astype(np.uint8)
    ys = np.where((arr[..., 3] > 8).any(axis=1))[0]
    bottom = int(ys.max())
    dy = foot - bottom
    out = np.zeros((CANVAS[1], CANVAS[0], 4), np.uint8)
    h = arr.shape[0]
    for y in range(h):
        ny = y + dy
        if 0 <= ny < CANVAS[1]:
            out[ny] = arr[y, :CANVAS[0]]
    yy = np.arange(CANVAS[1], dtype=np.float32)[:, None]
    f = np.clip((foot - yy) / float(fade), 0.0, 1.0)
    out[..., 3] = np.clip(out[..., 3].astype(np.float32) * f, 0, 255).astype(np.uint8)
    Image.fromarray(out).save(dst)
    print(os.path.basename(dst), "descida dy=%d (pe %d -> %d)" % (dy, bottom, foot),
          "luzinhas removidas:", len(removed), removed)


def ornamento(src: str, dst: str, scale: float = 0.91, max_frac: float = 0.84,
              offset=(0, 0), hole: float = 0.33) -> dict:
    """864x864; bbox centrado (+offset) e reduzido por `scale` (limitado a max_frac da tela);
    3 px de borda com alfa 0; miolo (circulo de raio hole*864) com alfa 0. Devolve as medidas."""
    im = load(src)
    a = np.array(im)
    a[..., 3][a[..., 3] <= 4] = 0
    im = Image.fromarray(a)
    box = im.getchannel("A").point(lambda v: 255 if v > 8 else 0).getbbox()
    body = im.crop(box)
    k = min(scale, max_frac * ORN / max(body.size))
    nw, nh = max(1, round(body.width * k)), max(1, round(body.height * k))
    body = body.resize((nw, nh), Image.LANCZOS)
    canvas = Image.new("RGBA", (ORN, ORN), (0, 0, 0, 0))
    canvas.paste(body, ((ORN - nw) // 2 + offset[0], (ORN - nh) // 2 + offset[1]))
    arr = np.array(canvas)
    arr[:3, :, 3] = 0
    arr[-3:, :, 3] = 0
    arr[:, :3, 3] = 0
    arr[:, -3:, 3] = 0
    yy, xx = np.mgrid[0:ORN, 0:ORN]
    dist = np.hypot(xx - ORN / 2.0, yy - ORN / 2.0)
    # nunca corta o aro: o raio do miolo fica 4 px abaixo do pixel solido (alfa>128) mais proximo do centro
    r_solid = float(dist[arr[..., 3] > 128].min())
    r_hole = min(hole * ORN, r_solid - 4.0)
    inside = dist < r_hole
    cut = arr[..., 3][inside]
    stats = {"raio_miolo_px": round(r_hole, 1), "raio_miolo_pct_tela": round(r_hole / ORN, 3),
             "raio_solido_min_px": round(r_solid, 1), "escala_pedida": scale, "escala_real": round(k, 4),
             "miolo_px_zerados": int((cut > 0).sum()), "miolo_alfa_max_zerado": int(cut.max()),
             "miolo_px_alfa_gt128_zerados": int((cut > 128).sum())}
    arr[..., 3][inside] = 0
    Image.fromarray(arr).save(dst)
    ys, xs = np.where(arr[..., 3] > 8)
    stats.update({"bbox": tuple(int(v) for v in (xs.min(), ys.min(), xs.max(), ys.max())),
                  "bbox_pct_tela": (float(round((xs.max() - xs.min() + 1) / ORN * 100, 1)),
                                    float(round((ys.max() - ys.min() + 1) / ORN * 100, 1))),
                  "margem_min_pct": float(round(min(xs.min(), ys.min(), ORN - 1 - xs.max(), ORN - 1 - ys.max())
                                                / ORN * 100, 1)),
                  "miolo_alfa_max_apos": int(arr[..., 3][inside].max())})
    print(os.path.basename(dst), "bbox original", box, stats)
    return stats


def build(slug: str, sel: dict, orn_scale: float = 0.91, orn_offset=(0, 0),
          prata_px: float = 85.0, prata_offset=(0, 0)) -> int:
    """sel: caminho relativo a art/raw/ de cada camada aprovada. Grava em assets/ui/cartas/<slug>/."""
    out = os.path.join(ROOT, "assets", "ui", "cartas", slug)
    os.makedirs(out, exist_ok=True)
    p = lambda k: os.path.join(RAW, sel[k])  # noqa: E731
    pose(p("pose_carta"), os.path.join(out, "pose_carta.png"))
    pose(p("pose_ultimate"), os.path.join(out, "pose_ultimate.png"))
    prata(p("prata_motivo"), os.path.join(out, "prata_motivo.png"), prata_px, prata_offset)
    primeiro_plano(p("primeiro_plano"), os.path.join(out, "primeiro_plano.png"))
    ornamento(p("ornamento_epico"), os.path.join(out, "ornamento_epico.png"), orn_scale,
              offset=orn_offset)
    for key, name in (("cenario", "cenario.png"), ("moldura", "moldura.png"),
                      ("ouro_flora", "ouro_flora.png"), ("platina_cristais", "platina_cristais.png")):
        shutil.copyfile(p(key), os.path.join(out, name))
        print(name, Image.open(p(key)).size)
    return 0
