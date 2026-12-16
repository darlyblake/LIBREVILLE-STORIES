#!/usr/bin/env python3
"""Inspect connected components of critical Baie des Rois railing, bridge and lamp meshes."""
import argparse
import json
import sys
from pathlib import Path

import bpy
import bmesh
from mathutils import Vector

TARGETS = [
    "Pont_BDR_Haubans_et_Lisses",
    "Pont_BDR_Tablier_et_Arche_Beton",
    "Garde_corps_placement_approximatif",
    "Barriere_cote_route_approx",
    "NW_Garde_Fous_Mer",
    "NW_Quai_Beton_Mur",
    "NW_Lampadaires_Promenade",
    "NW_Chenal_Lampadaires",
    "BDR_lampadaire_metal",
    "Pont_BDR_Lampadaires",
    "Sol_OSM",
    "NW_Routes_et_Trottoirs_Eden",
    "NW_Chenal_Promenade_Dalle",
    "NW_Bandes_Paves_Sombres",
    "Pont_BDR_Chaussee_Asphalte",
    "Parking_Nord_Enrobe",
    "Parking_Nord_Marquages_Blancs",
    "Parking_Nord_Bordures_Beton",
    "Parking_Nord_Ilots_Herbe",
    "BDR_skate_dalle",
    "BDR_basket_sol_bleu",
]

def parse_args():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    parser = argparse.ArgumentParser()
    parser.add_argument("--input", required=True)
    parser.add_argument("--output", required=True)
    return parser.parse_args(argv)

def bbox(points):
    mins = [min(p[i] for p in points) for i in range(3)]
    maxs = [max(p[i] for p in points) for i in range(3)]
    return {"min": mins, "max": maxs, "size": [maxs[i] - mins[i] for i in range(3)], "center": [(mins[i] + maxs[i]) * 0.5 for i in range(3)]}

def components(obj):
    # GLB export duplicates vertices across material/surface boundaries.
    # Weld a temporary BMesh before measuring connected cable/marking runs.
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.002)
    bm.verts.ensure_lookup_table()

    adjacency = [[] for _ in bm.verts]
    for edge in bm.edges:
        a, b = edge.verts
        adjacency[a.index].append(b.index)
        adjacency[b.index].append(a.index)

    visited = set()
    result = []
    for start in range(len(bm.verts)):
        if start in visited:
            continue
        stack = [start]
        visited.add(start)
        ids = []
        while stack:
            current = stack.pop()
            ids.append(current)
            for neighbor in adjacency[current]:
                if neighbor not in visited:
                    visited.add(neighbor)
                    stack.append(neighbor)
        points = [obj.matrix_world @ bm.verts[index].co for index in ids]
        if not points:
            continue
        bounds = bbox(points)
        result.append({
            "vertices": len(ids),
            "bounds": bounds,
            "sample_points": [[round(float(p.x), 4), round(float(p.y), 4), round(float(p.z), 4)] for p in points[::max(1, len(points)//24)]][:24],
        })

    bm.free()
    result.sort(key=lambda item: item["vertices"], reverse=True)
    # Small bolts and triangle fragments are not useful for placement review.
    return [item for item in result if item["vertices"] >= 8 or max(item["bounds"]["size"]) >= 0.35][:300]

def main():
    args = parse_args()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=args.input)
    objects = {obj.name: obj for obj in bpy.context.scene.objects}
    report = {"source": args.input, "objects": {}}
    for name in TARGETS:
        obj = objects.get(name)
        if obj is None or obj.type != "MESH":
            report["objects"][name] = {"missing": True}
            print("MISSING", name)
            continue
        report["objects"][name] = {
            "vertices": len(obj.data.vertices),
            "edges": len(obj.data.edges),
            "polygons": len(obj.data.polygons),
            "world_bounds": bbox([obj.matrix_world @ Vector(corner) for corner in obj.bound_box]),
            "components": components(obj),
        }
        print("ANALYZED", name, "components=", len(report["objects"][name]["components"]))
    output = Path(args.output)
    output.parent.mkdir(parents=True, exist_ok=True)
    output.write_text(json.dumps(report, indent=2), encoding="utf-8")
    print("CRITICAL_GEOMETRY_REPORT", output)

if __name__ == "__main__":
    main()
