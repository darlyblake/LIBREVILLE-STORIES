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

def deck_height_at_xy(deck_obj, x, y):
    heights = []
    for polygon in deck_obj.data.polygons:
        world_normal = deck_obj.matrix_world.to_3x3() @ polygon.normal
        if world_normal.z < 0.5:
            continue
        world_points = [deck_obj.matrix_world @ deck_obj.data.vertices[index].co for index in polygon.vertices]
        if len(world_points) < 3:
            continue
        for index in range(1, len(world_points) - 1):
            a, b, c = world_points[0], world_points[index], world_points[index + 1]
            denominator = (b.y - c.y) * (a.x - c.x) + (c.x - b.x) * (a.y - c.y)
            if abs(denominator) < 1e-9:
                continue
            w1 = ((b.y - c.y) * (x - c.x) + (c.x - b.x) * (y - c.y)) / denominator
            w2 = ((c.y - a.y) * (x - c.x) + (a.x - c.x) * (y - c.y)) / denominator
            w3 = 1.0 - w1 - w2
            if w1 >= -1e-5 and w2 >= -1e-5 and w3 >= -1e-5:
                heights.append(w1 * a.z + w2 * b.z + w3 * c.z)
    return max(heights) if heights else None


def cable_deck_attachment_checks(deck_obj, cable_components):
    checks = []
    for index, component in enumerate(cable_components):
        points = component.get("sample_points", [])
        if not points:
            continue
        lowest_z = min(point[2] for point in points)
        lower_points = [point for point in points if point[2] <= lowest_z + 0.12]
        gaps = []
        for point in lower_points:
            deck_z = deck_height_at_xy(deck_obj, point[0], point[1])
            if deck_z is not None:
                gaps.append(point[2] - deck_z)
        if gaps:
            checks.append({
                "component_index": index,
                "component_vertices": component["vertices"],
                "lowest_cable_z": round(float(lowest_z), 4),
                "deck_gap_min": round(float(min(gaps)), 4),
                "deck_gap_max": round(float(max(gaps)), 4),
                "deck_gap_average": round(float(sum(gaps) / len(gaps)), 4),
                "lower_sample_points": lower_points,
            })
    return checks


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
        component_data = components(obj)
        report["objects"][name] = {
            "vertices": len(obj.data.vertices),
            "edges": len(obj.data.edges),
            "polygons": len(obj.data.polygons),
            "world_bounds": bbox([obj.matrix_world @ Vector(corner) for corner in obj.bound_box]),
            "components": component_data,
        }
        if name == "Pont_BDR_Haubans_et_Lisses":
            deck_obj = objects.get("Pont_BDR_Tablier_et_Arche_Beton")
            if deck_obj is not None:
                report["objects"][name]["deck_attachment_checks"] = cable_deck_attachment_checks(deck_obj, component_data)
        print("ANALYZED", name, "components=", len(component_data))
    output = Path(args.output)
    output.parent.mkdir(parents=True, exist_ok=True)
    output.write_text(json.dumps(report, indent=2), encoding="utf-8")
    print("CRITICAL_GEOMETRY_REPORT", output)

if __name__ == "__main__":
    main()
