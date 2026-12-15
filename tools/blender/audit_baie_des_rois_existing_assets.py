"""Read-only audit of existing Baie des Rois geometry and texture resources.

Run:
  blender --background --factory-startup --python tools/blender/audit_baie_des_rois_existing_assets.py -- \
    --input "baie des rois/Baie_des_Rois_reproduction_photos_corrigee.glb" \
    --texture-root assets/textures --output reports/baie_des_rois_audit

This script never edits or exports over the source map. It inventories existing
objects/materials and flags likely matches for requested prop categories. The
keyword classification is a review aid, not proof that an object is suitable.
"""
import argparse
import csv
import json
import os
import sys
from pathlib import Path

import bpy
from mathutils import Vector

CATEGORIES = {
    "kiosk": ("kiosk", "kiosque", "commerce", "shop"),
    "restaurant": ("restaurant", "resto", "cafe", "café", "food"),
    "palm_tree": ("palm", "palmer", "coconut", "cocotier", "palmier"),
    "bench": ("bench", "banc", "seat"),
    "streetlight": ("lamp", "light", "lampadaire", "streetlight"),
    "pavilion": ("pavilion", "pavillon", "gazebo", "pergola"),
    "playground": ("playground", "aire_jeux", "jeux", "slide", "swing", "balançoire"),
    "picnic_table": ("picnic", "pique", "table_pique", "table_pique_nique"),
    "fountain": ("fountain", "fontaine", "water_feature"),
    "tropical_planter": ("planter", "massif", "flowerbed", "plantation", "jardiniere", "jardinière"),
}

def parse_args():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--input", required=True)
    p.add_argument("--texture-root", required=True)
    p.add_argument("--model-root", required=True)
    p.add_argument("--output", required=True)
    return p.parse_args(argv)

def bounds_for(obj):
    corners = [obj.matrix_world @ Vector(c) for c in obj.bound_box]
    if not corners:
        return None, None
    lo = [min(v[i] for v in corners) for i in range(3)]
    hi = [max(v[i] for v in corners) for i in range(3)]
    return lo, hi

def main():
    args = parse_args()
    source = Path(args.input).resolve()
    texture_root = Path(args.texture_root).resolve()
    model_root = Path(args.model_root).resolve()
    output = Path(args.output).resolve()
    if not source.is_file():
        raise FileNotFoundError(f"Source GLB not found: {source}")
    output.mkdir(parents=True, exist_ok=True)

    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)
    bpy.ops.import_scene.gltf(filepath=str(source))
    bpy.context.view_layer.update()

    objects = []
    category_hits = {key: [] for key in CATEGORIES}
    for obj in bpy.context.scene.objects:
        material_names = [slot.material.name for slot in obj.material_slots if slot.material]
        searchable = " ".join([obj.name, obj.parent.name if obj.parent else "", *material_names]).lower()
        lo, hi = bounds_for(obj)
        row = {
            "name": obj.name,
            "type": obj.type,
            "parent": obj.parent.name if obj.parent else "",
            "materials": material_names,
            "bounds_min": lo,
            "bounds_max": hi,
            "dimensions": [hi[i] - lo[i] for i in range(3)] if lo and hi else None,
            "vertices": len(obj.data.vertices) if obj.type == "MESH" else 0,
            "polygons": len(obj.data.polygons) if obj.type == "MESH" else 0,
        }
        objects.append(row)
        for category, keywords in CATEGORIES.items():
            if any(word in searchable for word in keywords):
                category_hits[category].append(obj.name)

    materials = []
    images = {}
    for material in bpy.data.materials:
        image_nodes = []
        if material.use_nodes and material.node_tree:
            for node in material.node_tree.nodes:
                if node.type == "TEX_IMAGE" and node.image:
                    image = node.image
                    image_nodes.append({
                        "name": image.name,
                        "size": list(image.size),
                        "packed": bool(image.packed_file),
                        "filepath": image.filepath,
                        "colorspace": image.colorspace_settings.name,
                    })
                    images[image.name] = image_nodes[-1]
        materials.append({"name": material.name, "image_nodes": image_nodes})

    external_textures = []
    if texture_root.exists():
        for path in sorted(texture_root.rglob("*")):
            if path.is_file() and path.suffix.lower() in {".png", ".jpg", ".jpeg", ".webp", ".tif", ".tiff"}:
                external_textures.append({
                    "path": str(path.relative_to(texture_root)),
                    "bytes": path.stat().st_size,
                    "extension": path.suffix.lower(),
                })

    model_files = []
    if model_root.exists():
        for path in sorted(model_root.rglob("*")):
            if path.is_file() and path.suffix.lower() in {".glb", ".gltf", ".blend", ".fbx", ".obj"}:
                model_files.append({"path": str(path.relative_to(model_root)), "bytes": path.stat().st_size, "extension": path.suffix.lower()})

    payload = {
        "schema_version": 1,
        "audit_type": "read_only_existing_asset_inventory",
        "source": str(source),
        "source_bytes": source.stat().st_size,
        "blender_version": bpy.app.version_string,
        "summary": {
            "objects": len(objects),
            "meshes": sum(1 for item in objects if item["type"] == "MESH"),
            "vertices": sum(item["vertices"] for item in objects),
            "polygons": sum(item["polygons"] for item in objects),
            "materials": len(materials),
            "unique_embedded_images": len(images),
            "external_texture_files": len(external_textures),
        },
        "category_keyword_matches": category_hits,
        "classification_note": "Keyword matches are candidates for manual/visual review; absence of a match does not prove an asset is absent.",
        "objects": objects,
        "materials": materials,
        "external_textures": external_textures,
        "existing_model_files": model_files,
    }
    (output / "inventory.json").write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    with (output / "objects.csv").open("w", newline="", encoding="utf-8-sig") as f:
        writer = csv.DictWriter(f, fieldnames=["name", "type", "parent", "materials", "bounds_min", "bounds_max", "dimensions", "vertices", "polygons"])
        writer.writeheader()
        for row in objects:
            writer.writerow({k: json.dumps(row[k], ensure_ascii=False) if isinstance(row[k], (list, dict)) else row[k] for k in writer.fieldnames})
    with (output / "materials.csv").open("w", newline="", encoding="utf-8-sig") as f:
        writer = csv.DictWriter(f, fieldnames=["name", "image_nodes"])
        writer.writeheader()
        for row in materials:
            writer.writerow({"name": row["name"], "image_nodes": json.dumps(row["image_nodes"], ensure_ascii=False)})
    print("BAIE_DES_ROIS_READ_ONLY_AUDIT_OK")
    print(json.dumps(payload["summary"], ensure_ascii=False))
    for category, matches in category_hits.items():
        print(f"CATEGORY {category}: {len(matches)} keyword matches")

if __name__ == "__main__":
    main()
