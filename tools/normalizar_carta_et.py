"""Normaliza as camadas da carta do ET de Varginha (mesmo metodo das outras cartas).

Entrada: as pecas aprovadas pelo Marco (ids em RAW abaixo, em art/raw/; originais nunca sao alterados).
Saida: assets/ui/cartas/et_varginha/*.png (640x864; poses em tela ~2x o corpo; ornamento 864x864).
Backup da montagem anterior: reports/tmp17/antes/et_varginha_v2/.
Uso: python -I tools/normalizar_carta_et.py
"""
import os
import shutil
import sys
from collections import deque

import numpy as np
from PIL import Image, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RAW = os.path.join(ROOT, "art", "raw")
OUT = os.path.join(ROOT, "assets", "ui", "cartas", "et_varginha")
# Pecas aprovadas (2026-12-18).
POSE = os.path.join(RAW, "carta_et_varginha_pose", "editImage-80319cd1-v-v1.png")
CENARIO = os.path.join(RAW, "carta_et_varginha_cenario", "createImage-22c04812-v1.png")
MOLDURA = os.path.join(RAW, "carta_et_varginha_moldura", "editImage-498ae02c-v1.png")
PRIMEIRO_PLANO = os.path.join(RAW, "carta_et_varginha_primeiro_plano", "createImage-bca00b83-v1.png")
PRATA = os.path.join(RAW, "carta_et_varginha_prata_motivo", "editImage-25969c25-v3.png")
OURO = os.path.join(RAW, "carta_et_varginha_ouro_flora", "editImage-a30d882c-v2.png")
PLATINA = os.path.join(RAW, "carta_et_varginha_platina_cristais", "editImage-dec64297-v2.png")
ULT = os.path.join(RAW, "carta_et_varginha_pose_ultimate", "editImage-9e8acb5f-v1.png")
# Ornamento epico: t3c v1 aprovado (2026-12-18), normalizado por normalizar_carta_comum.ornamento
# (bbox, 864x864, escala max 1,05, margem >= 8%, miolo com alfa 0). Backup do t2 anterior:
# reports/tmp18/antes_et_ornamento/. `--so-ornamento` regrava apenas essa camada.
GERAR_ORNAMENTO = True
EPIC = os.path.join(RAW, "carta_et_varginha_ornamento_epico_t3c", "createImage-21197b01-v1.png")
ORN_SCALE_MAX = 1.05

CANVAS = (640, 864)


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
    """Recorta pelo alfa e recoloca no centro de uma tela ~2x o corpo."""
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
    print(dst, "corpo", body.size, "tela", canvas.size)


def prata(src: str, dst: str) -> None:
    """Extrai os 2 medalhoes, tira os pontinhos, reduz o corpo a ~85 px e repoe em (160,187)/(480,187)."""
    im = load(src)
    arr = np.array(im)
    comps = sorted(components(arr[..., 3] > 40), key=len, reverse=True)[:2]
    comps.sort(key=lambda pts: np.mean([p[1] for p in pts]))
    canvas = Image.new("RGBA", CANVAS, (0, 0, 0, 0))
    targets = [(160, 187), (480, 187)]
    body_px = 85.0
    for pts, (tx, ty) in zip(comps, targets):
        # aro de prata (sem o crescente bege da sombra): caixa dos pixels pouco saturados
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
        print("medalhao: centro", (cx, cy), "diametro", diam, "->", round(diam * k))
    canvas.save(dst)


def primeiro_plano(src: str, dst: str) -> None:
    """Apaga a faixa de terra e as luzinhas soltas no centro de baixo."""
    im = load(src)
    arr = np.array(im)
    alpha = arr[..., 3].astype(np.float32)
    h, w = alpha.shape
    # luzinhas: componentes pequenos e isolados no miolo (x 190..450)
    removed = 0
    for pts in components(alpha > 0):
        if len(pts) > 400:
            continue
        ys = [p[0] for p in pts]
        xs = [p[1] for p in pts]
        cx = sum(xs) / len(xs)
        if 190 <= cx <= 450 and min(ys) > 380:
            for y, x in pts:
                alpha[y, x] = 0
            removed += 1
    # faixa de terra: o pe da vegetacao some num degrade suave (y 812..856)
    yy = np.arange(h, dtype=np.float32)[:, None]
    fade = np.clip((856.0 - yy) / 44.0, 0.0, 1.0)
    alpha *= fade
    arr[..., 3] = np.clip(alpha, 0, 255).astype(np.uint8)
    Image.fromarray(arr).save(dst)
    print(dst, "luzinhas removidas:", removed)


def ornamento(src: str, dst: str) -> None:
    """864x864, bbox centrado, bordas com alfa 0."""
    im = load(src)
    a = np.array(im)
    a[..., 3][a[..., 3] <= 4] = 0
    im = Image.fromarray(a)
    box = im.getchannel("A").point(lambda v: 255 if v > 8 else 0).getbbox()
    body = im.crop(box)
    canvas = Image.new("RGBA", (864, 864), (0, 0, 0, 0))
    canvas.paste(body, ((864 - body.width) // 2, (864 - body.height) // 2))
    arr = np.array(canvas)
    arr[:3, :, 3] = 0
    arr[-3:, :, 3] = 0
    arr[:, :3, 3] = 0
    arr[:, -3:, 3] = 0
    Image.fromarray(arr).save(dst)
    print(dst, "bbox original", box)


def ornamento_t3c() -> None:
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import normalizar_carta_comum as comum  # noqa: E402
    comum.ornamento(EPIC, os.path.join(OUT, "ornamento_epico.png"), ORN_SCALE_MAX)


def main() -> int:
    if "--so-ornamento" in sys.argv:
        ornamento_t3c()
        return 0
    pose(POSE, os.path.join(OUT, "pose_carta.png"))
    pose(ULT, os.path.join(OUT, "pose_ultimate.png"))
    prata(PRATA, os.path.join(OUT, "prata_motivo.png"))
    primeiro_plano(PRIMEIRO_PLANO, os.path.join(OUT, "primeiro_plano.png"))
    # Cenario (1168x2032), moldura, ouro e platina (640x864) ja vem nas medidas: copia sem mexer.
    for src, name in ((CENARIO, "cenario.png"), (MOLDURA, "moldura.png"),
                      (OURO, "ouro_flora.png"), (PLATINA, "platina_cristais.png")):
        shutil.copyfile(src, os.path.join(OUT, name))
        print(name, Image.open(src).size)
    if GERAR_ORNAMENTO:
        ornamento_t3c()
    return 0


if __name__ == "__main__":
    sys.exit(main())
