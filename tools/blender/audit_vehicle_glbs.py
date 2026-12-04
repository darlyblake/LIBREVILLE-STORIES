#!/usr/bin/env python3
"""Audit GLB vehicle object hierarchy and disconnected mesh islands in Blender 5.x.

Run from the repository root:
blender --background --python tools/blender/audit_vehicle_glbs.py
The report is written to docs/reports/vehicle_glb_audit.json.
This script is read-only: it does not separate, rename, or modify source assets.
"""
import bpy
import bmesh
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
MODEL_DIRS = [
    ROOT / "assets/models/vehicles/realistic/cars",
    ROOT / "assets/models/vehicles/realistic/pickups",
    ROOT / "assets/models/vehicles/realistic/trucks",
    ROOT / "assets/models/vehicles/traffic",
]
REPORT_PATH = ROOT / "docs/reports/vehicle_glb_audit.json"

def connected_face_islands(mesh):
    bm = bmesh.new()
    bm.from_mesh(mesh)
    remaining = set(bm.faces)
    sizes = []
    while remaining:
        seed = remaining.pop()
        stack = [seed]
        count = 0
        while stack:
            face = stack.pop()
            count += 1
            for edge in face.edges:
                for linked in edge.link_faces:
                    if linked in remaining:
                        remaining.remove(linked)
                        stack.append(linked)
        sizes.append(count)
    bm.free()
    return sorted(sizes, reverse=True)

def object_record(obj):
    record = {
        "name": obj.name,
        "type": obj.type,
        "parent": obj.parent.name if obj.parent else None,
    }
    if obj.type == "MESH":
        record.update({
            "vertices": len(obj.data.vertices),
            "polygons": len(obj.data.polygons),
            "materials": [m.name if m else None for m in obj.data.materials],
            "connected_face_islands": connected_face_islands(obj.data),
        })
    if obj.type == "EMPTY":
        record["empty_display_type"] = obj.empty_display_type
    return record

def main():
    report = {
        "blender_version": bpy.app.version_string,
        "read_only": True,
        "models": [],
        "errors": [],
    }
    for directory in MODEL_DIRS:
        if not directory.is_dir():
            continue
        for filepath in sorted(directory.glob("*.glb")):
            before = set(bpy.data.objects)
            try:
                bpy.ops.import_scene.gltf(filepath=str(filepath))
                imported = [obj for obj in bpy.data.objects if obj not in before]
                model = {
                    "path": filepath.relative_to(ROOT).as_posix(),
                    "objects": [object_record(obj) for obj in imported],
                }
                door_names = [
                    obj.name for obj in imported
                    if any(word in obj.name.lower() for word in ("door", "porte", "hatch", "tailgate"))
                ]
                model["door_or_hatch_named_objects"] = door_names
                body_meshes = [obj for obj in imported if obj.type == "MESH" and "body" in obj.name.lower()]
                model["body_mesh_count"] = len(body_meshes)
                model["body_mesh_island_counts"] = {
                    obj.name: len(connected_face_islands(obj.data)) for obj in body_meshes
                }
                report["models"].append(model)
            except Exception as exc:
                report["errors"].append({"path": filepath.relative_to(ROOT).as_posix(), "error": str(exc)})
            finally:
                for obj in [obj for obj in bpy.data.objects if obj not in before]:
                    bpy.data.objects.remove(obj, do_unlink=True)

    REPORT_PATH.parent.mkdir(parents=True, exist_ok=True)
    REPORT_PATH.write_text(json.dumps(report, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print("Vehicle GLB audit: %d models, %d errors -> %s" % (
        len(report["models"]), len(report["errors"]), REPORT_PATH
    ))
    for model in report["models"]:
        print("%s | body=%s | named doors=%s" % (
            model["path"], model["body_mesh_island_counts"], model["door_or_hatch_named_objects"]
        ))
    if report["errors"]:
        raise SystemExit(1)

if __name__ == "__main__":
    main()
