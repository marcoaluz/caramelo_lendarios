#!/usr/bin/env python3
"""Separa o pelo do Caramelo em três folhas cinza, para o jogo pintar os visuais por cima
(scripts/live/coat.gd): `*_pelo.png` (corpo inteiro), `*_mancha.png` (costas, orelhas e pernas de
trás) e `*_claro.png` (peito, focinho e ponta do rabo). Nas imagens paradas sai também o lenço
(`*_lenco.png`; o das folhas é do make_lenco.py). Olho, focinho preto e lenço ficam fora.
As folhas de animação saem em 3/4 do tamanho, para gastar menos memória.
Uso: python3 tools/make_pelo.py   (precisa de Pillow, numpy e scipy)"""
import os
import numpy as np
from PIL import Image
from scipy import ndimage as nd

ROOT = os.path.join(os.path.dirname(__file__), "..", "assets")
FILES = {  # arquivo sem .png -> escala
    "sprites/caramelo/caramelo_idle_v3": 0.75, "sprites/caramelo/caramelo_acao_v3": 0.75,
    "sprites/caramelo/caramelo_comemora_v3": 0.75, "sprites/caramelo/caramelo_assustado_v3": 0.75,
    "sprites/caramelo/caramelo_base_v3": 1.0,
    "ui/cartas/caramelo/pose_carta": 1.0, "ui/cartas/caramelo/pose_ultimate": 1.0,
}
REF = {"pelo": 215.0, "mancha": 190.0, "claro": 232.0, "lenco": 205.0}  # claridade que vira branco em cada folha


def step(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def big_parts(mask, low, high=10 ** 9):
    lab, n = nd.label(mask)
    size = nd.sum(mask, lab, range(1, n + 1))
    return np.isin(lab, [i + 1 for i, s in enumerate(size) if low <= s <= high])


def smooth(value, inside, sigma):
    return nd.gaussian_filter(np.where(inside, value, 0), sigma) / np.maximum(nd.gaussian_filter(inside.astype(float), sigma), 0.05)


def split(a):
    rgb = a[..., :3].astype(float)
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    top, low, alpha = rgb.max(2), rgb.min(2), a[..., 3] / 255.0
    sat = (top - low) / np.maximum(top, 1)
    inside = alpha > 0.5
    # lenço: vermelho em pedaço grande, com os buracos fechados
    red = (r == top) & (sat > 0.52) & (g < 0.50 * r) & (np.abs(g - b) < 0.26 * r) & (r > 95) & inside
    scarf = nd.binary_fill_holes(nd.binary_closing(big_parts(nd.binary_opening(red), 250), iterations=5))
    scarf = nd.binary_dilation(scarf, iterations=2)
    # olho: o branco e o que está em volta
    white = big_parts(nd.binary_opening((sat < 0.22) & (top > 170) & (alpha > 0.7)), 40, 4000)
    eye = nd.binary_dilation(white, iterations=5)
    keep = nd.gaussian_filter((~scarf).astype(float), 0.7) * (1 - nd.gaussian_filter(eye.astype(float), 1.2))
    fur = np.where(top < 95, 1.0, step(0.06, 0.14, (g - b) / np.maximum(top, 1)))
    base = alpha * keep * fur
    # sem os traços escuros, para o contorno não virar mancha
    flat = nd.grey_closing(np.where(inside, top, 255), size=(11, 11))
    tone, tint = smooth(flat, inside, 1.5), smooth(sat, inside & (top > 110), 2.0)
    light = step(0.50, 0.41, tint) * step(150, 190, tone)
    main = big_parts(light > 0.5, 260)  # some a luz solta no meio do corpo
    light *= nd.gaussian_filter(nd.binary_dilation(main, iterations=3).astype(float), 1.5)
    patch = step(211, 197, tone) * step(70, 120, tone) * (1 - light)
    patch *= nd.gaussian_filter(nd.binary_dilation(big_parts(patch > 0.5, 160), iterations=3).astype(float), 1.5)
    cloth = alpha * np.minimum(1, nd.gaussian_filter(scarf.astype(float), 0.7) * 1.05)
    return top, {"pelo": base, "mancha": base * patch, "claro": base * light, "lenco": cloth}


def main():
    total = 0
    for name, scale in FILES.items():
        img = Image.open(os.path.join(ROOT, name + ".png")).convert("RGBA")
        top, parts = split(np.array(img))
        for kind, mask in parts.items():
            if kind == "lenco" and scale != 1.0:
                continue
            lum = np.clip(top / REF[kind], 0, 1) * 255
            lum = np.where(mask > 0.004, lum, 0)
            out = Image.fromarray(np.dstack([lum, mask * 255]).astype("uint8"), "LA")
            if scale != 1.0:
                out = out.resize((round(img.width * scale), round(img.height * scale)), Image.LANCZOS)
            path = os.path.join(ROOT, "%s_%s.png" % (name, kind))
            out.save(path, optimize=True)
            total += os.path.getsize(path)
        print(name, img.size)
    print("total %.1f MB" % (total / 1e6))


if __name__ == "__main__":
    main()
