"""Build the complete reusable Baie des Rois GLB asset library.

Run from repository root:
  blender --background --factory-startup --python tools/blender/build_baie_des_rois_assets.py

The generators only create reusable assets. They never assign geographic
coordinates or overwrite the V01 source map.
"""
from pathlib import Path
import runpy
import json
import struct

ROOT = Path(__file__).resolve().parents[2]
GENERATOR_DIR = ROOT / "tools" / "blender"
OUTPUT_DIR = ROOT / "assets" / "models" / "baie_des_rois"

GENERATORS = [
    "create_baie_des_rois_kiosk.py",
    "create_baie_des_rois_kiosk_type_b.py",
    "create_baie_des_rois_restaurants.py",
    "create_baie_des_rois_props.py",
    "create_baie_des_rois_missing_assets.py",
]

EXPECTED = [
    "kiosque_baie_des_rois.glb",
    "kiosque_baie_des_rois_type_b.glb",
    "restaurant_pavillon_baie_des_rois_compact.glb",
    "restaurant_pavillon_baie_des_rois.glb",
    "restaurant_pavillon_baie_des_rois_large.glb",
    "palmier_baie_des_rois.glb",
    "banc_baie_des_rois.glb",
    "lampadaire_baie_des_rois.glb",
    "pavillon_chaume_baie_des_rois.glb",
    "aire_jeux_baie_des_rois.glb",
    "table_pique_nique_baie_des_rois.glb",
    "fontaine_baie_des_rois.glb",
    "massif_tropical_baie_des_rois.glb",
]


def main():
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    for generator_name in GENERATORS:
        generator_path = GENERATOR_DIR / generator_name
        if not generator_path.is_file():
            raise FileNotFoundError(f"Missing Blender generator: {generator_path}")
        print(f"\n=== BAIE DES ROIS | {generator_name} ===", flush=True)
        runpy.run_path(str(generator_path), run_name="__main__")

    missing = []
    for filename in EXPECTED:
        asset = OUTPUT_DIR / filename
        if not asset.is_file() or asset.stat().st_size < 1024:
            missing.append(filename)
    if missing:
        raise RuntimeError("GLB assets missing or empty: " + ", ".join(missing))

    print("\nBAIE DES ROIS | ASSET BUILD SUCCESS", flush=True)
    for filename in EXPECTED:
        asset = OUTPUT_DIR / filename
        print(f"GLB_OK {filename} {asset.stat().st_size} bytes", flush=True)
    print(f"TOTAL: {len(EXPECTED)} reusable GLB assets", flush=True)


if __name__ == "__main__":
    main()
