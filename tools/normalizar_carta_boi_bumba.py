"""Normaliza as 9 camadas da carta de Boi-Bumba (pecas aprovadas pelo Marco; ids em SEL, em art/raw/).

Saida: assets/ui/cartas/boi_bumba/*.png. Logica comum em normalizar_carta_comum.py.
Uso: python -I tools/normalizar_carta_boi_bumba.py
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import normalizar_carta_comum as comum  # noqa: E402

SEL = {
    "pose_carta": "carta_boi_bumba_pose/editImage-09ac343c-v3.png",
    "pose_ultimate": "carta_boi_bumba_pose_ultimate/editImage-b1d7557e-v4.png",
    "cenario": "carta_boi_bumba_cenario/createImage-50f2d149-v1.png",
    "moldura": "carta_boi_bumba_moldura/editImage-8543b827-v1.png",
    "primeiro_plano": "carta_boi_bumba_primeiro_plano/createImage-736c2f02-v1.png",
    "ornamento_epico": "carta_boi_bumba_ornamento_epico/editImage-988e6b58-v3.png",
    "prata_motivo": "carta_boi_bumba_prata_motivo/editImage-9a41ad98-v1.png",
    "ouro_flora": "carta_boi_bumba_ouro_flora/editImage-e530acc4-v1.png",
    "platina_cristais": "carta_boi_bumba_platina_cristais/editImage-bbf8c6e5-v1.png",
}


def main() -> int:
    return comum.build("boi_bumba", SEL, orn_scale=0.91, orn_offset=(0, 0), prata_px=85.0, prata_offset=(0, 0))


if __name__ == "__main__":
    sys.exit(main())
