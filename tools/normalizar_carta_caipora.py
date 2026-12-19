"""Normaliza as 9 camadas da carta de Caipora (pecas aprovadas pelo Marco; ids em SEL, em art/raw/).

Saida: assets/ui/cartas/caipora/*.png. Logica comum em normalizar_carta_comum.py.
Uso: python -I tools/normalizar_carta_caipora.py
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import normalizar_carta_comum as comum  # noqa: E402

SEL = {
    "pose_carta": "carta_caipora_pose/editImage-e149e7be-v1.png",
    "pose_ultimate": "carta_caipora_pose_ultimate/editImage-4327a12f-v3.png",
    "cenario": "carta_caipora_cenario/createImage-8f77e7d8-v3.png",
    "moldura": "carta_caipora_moldura/editImage-1fbb7bd2-v1.png",
    "primeiro_plano": "carta_caipora_primeiro_plano/createImage-6e8ab900-v1.png",
    "ornamento_epico": "carta_caipora_ornamento_epico/editImage-553cf3b0-v2.png",
    "prata_motivo": "carta_caipora_prata_motivo/editImage-d65028f7-v1.png",
    "ouro_flora": "carta_caipora_ouro_flora/editImage-20c82772-v3.png",
    "platina_cristais": "carta_caipora_platina_cristais/editImage-70f00f98-v1.png",
}


def main() -> int:
    return comum.build("caipora", SEL, orn_scale=0.91, orn_offset=(0, 0), prata_px=85.0, prata_offset=(0, 0))


if __name__ == "__main__":
    sys.exit(main())
