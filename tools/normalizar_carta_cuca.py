"""Normaliza as 9 camadas da carta de Cuca (pecas aprovadas pelo Marco; ids em SEL, em art/raw/).

Saida: assets/ui/cartas/cuca/*.png. Logica comum em normalizar_carta_comum.py.
Uso: python -I tools/normalizar_carta_cuca.py
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import normalizar_carta_comum as comum  # noqa: E402

SEL = {
    "pose_carta": "carta_cuca_pose/editImage-32b9d08a-v4.png",
    "pose_ultimate": "carta_cuca_pose_ultimate/editImage-4007d86f-v3.png",
    "cenario": "carta_cuca_cenario/createImage-d1af804a-v1.png",
    "moldura": "carta_cuca_moldura/editImage-4c09aa7c-v1.png",
    "primeiro_plano": "carta_cuca_primeiro_plano/createImage-61ec96f0-v2.png",
    "ornamento_epico": "carta_cuca_ornamento_epico/editImage-4ce25300-v1.png",
    "prata_motivo": "carta_cuca_prata_motivo/editImage-4695d27a-v1.png",
    "ouro_flora": "carta_cuca_ouro_flora/editImage-01d44d79-v1.png",
    "platina_cristais": "carta_cuca_platina_cristais/editImage-03f68f62-v1.png",
}


def main() -> int:
    return comum.build("cuca", SEL, orn_scale=0.91, orn_offset=(0, 0), prata_px=85.0, prata_offset=(0, 0))


if __name__ == "__main__":
    sys.exit(main())
