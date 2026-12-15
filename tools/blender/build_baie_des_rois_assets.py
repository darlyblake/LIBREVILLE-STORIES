"""Build the reusable Baie des Rois GLB asset library.

Run from repository root:
  blender --background --factory-startup --python tools/blender/build_baie_des_rois_assets.py

The generators create reusable assets only. They never assign geographic
coordinates or overwrite the V01 source map. A machine-readable manifest is written after all 15 exports pass.
"""
from pathlib import Path
import json
import runpy
import struct

ROOT = Path(__file__).resolve().parents[2]
GENERATOR_DIR = ROOT / "tools" / "blender"
OUTPUT_DIR = ROOT / "assets" / "models" / "baie_des_rois"

GENERATORS = [
    "create_baie_des_rois_kiosk.py",
    "create_baie_des_rois_kiosk_type_b.py",
    "create_baie_des_rois_restaurants.py",
    "create_baie_des_rois_props.py",
    "create_baie_des_rois_construction_equipment.py",
    "create_baie_des_rois_missing_assets.py",
]

EXPECTED = [
    "kiosque_baie_des_rois.glb",
    "kiosque_baie_des_rois_type_b.glb",
    "restaurant_pavillon_baie_des_rois_compact.glb",
    "restaurant_pavillon_baie_des_rois.glb",
    "restaurant_pavillon_baie_des_rois_large.glb",
    "restaurant_interieur_baie_des_rois.glb",
    "palmier_baie_des_rois.glb",
    "banc_baie_des_rois.glb",
    "lampadaire_baie_des_rois.glb",
    "equipements_chantier_baie_des_rois.glb",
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
        print()
        print(f"=== BAIE DES ROIS | {generator_name} ===", flush=True)
        runpy.run_path(str(generator_path), run_name="__main__")

    missing = []
    manifest_assets = []
    for filename in EXPECTED:
        asset = OUTPUT_DIR / filename
        if not asset.is_file() or asset.stat().st_size < 1024:
            missing.append(filename)
            continue
        raw = asset.read_bytes()
        if len(raw) < 20:
            raise RuntimeError(f"GLB too small: {filename}")
        magic, version, declared_length = struct.unpack_from("<4sII", raw, 0)
        if magic != b"glTF" or version != 2 or declared_length != len(raw):
            raise RuntimeError(f"Invalid GLB 2.0 header or declared length: {filename}")
        json_length, json_type = struct.unpack_from("<II", raw, 12)
        if json_type != 0x4E4F534A or 20 + json_length > len(raw):
            raise RuntimeError(f"Invalid GLB JSON chunk: {filename}")
        json.loads(raw[20:20 + json_length].decode("utf-8").rstrip(" \\x00"))
        manifest_assets.append({
            "file": filename,
            "bytes": asset.stat().st_size,
            "format": "glb",
        })
    if missing:
        raise RuntimeError("GLB assets missing or empty: " + ", ".join(missing))

    manifest = {
        "schema_version": 1,
        "project": "LIBREVILLE STORIES",
        "area": "Baie des Rois",
        "generator": "tools/blender/build_baie_des_rois_assets.py",
        "blender_pipeline": "5.3",
        "placement_policy": "Reusable assets only; geographic placement must be validated separately.",
        "assets": manifest_assets,
        "total_assets": len(manifest_assets),
        "total_bytes": sum(item["bytes"] for item in manifest_assets),
    }
    manifest_path = OUTPUT_DIR / "manifest.json"
    manifest_path.write_text(
        json.dumps(manifest, ensure_ascii=False, indent=2) + chr(10),
        encoding="utf-8",
    )

    print()
    print("BAIE DES ROIS | ASSET BUILD SUCCESS", flush=True)
    for item in manifest_assets:
        print(f"GLB_OK {item['file']} {item['bytes']} bytes", flush=True)
    print(f"TOTAL: {len(manifest_assets)} reusable GLB assets", flush=True)
    print(f"MANIFEST_OK {manifest_path}", flush=True)


if __name__ == "__main__":
    main()
