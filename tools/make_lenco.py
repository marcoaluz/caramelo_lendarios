#!/usr/bin/env python3
"""Separa o lenço vermelho do Caramelo em folhas cinza (`*_lenco.png`), do mesmo tamanho das
originais. O jogo desenha a folha por cima com a cor do enfeite (scripts/live/cosmetics.gd).
Uso: python3 tools/make_lenco.py   (precisa de Pillow, numpy e scipy)"""
import os
import numpy as np
from PIL import Image
from scipy import ndimage

BASE = os.path.join(os.path.dirname(__file__), "..", "assets", "sprites", "caramelo")
SHEETS = ["caramelo_idle_v3", "caramelo_acao_v3", "caramelo_comemora_v3", "caramelo_assustado_v3"]
MIN_AREA = 250  # some a língua e qualquer pinta avermelhada solta


def mask_of(a):
    r, g, b, al = [a[..., k].astype(float) for k in range(4)]
    top = np.maximum(np.maximum(r, g), b)
    sat = (top - np.minimum(np.minimum(r, g), b)) / np.maximum(top, 1)
    red = (r == top) & (sat > 0.60) & (np.abs(g - b) < 0.24 * r) & (g < 0.42 * r) & (al > 60) & (r > 70)
    lab, n = ndimage.label(ndimage.binary_closing(red, iterations=1))
    sizes = ndimage.sum(red, lab, range(1, n + 1))
    keep = np.isin(lab, [i + 1 for i, s in enumerate(sizes) if s >= MIN_AREA])
    return keep & red


for name in SHEETS:
    a = np.array(Image.open(os.path.join(BASE, name + ".png")).convert("RGBA"))
    m = mask_of(a)
    soft = ndimage.gaussian_filter(ndimage.binary_dilation(m).astype(float), 0.7)
    light = a[..., :3].max(axis=2).astype(float)
    light = np.clip(light / 205.0, 0, 1) * 255  # o vermelho cheio (~205) vira branco
    out = np.zeros_like(a)
    for k in range(3):
        out[..., k] = np.where(soft > 0.01, light, 0)
    out[..., 3] = np.clip(soft, 0, 1) * a[..., 3]
    path = os.path.join(BASE, name + "_lenco.png")
    Image.fromarray(out).save(path, optimize=True)
    print(name, a.shape, int(m.sum()), os.path.getsize(path))
