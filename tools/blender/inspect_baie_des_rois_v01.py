"""Inspect the existing Baie des Rois V01 GLB without modifying it.

Run from the repository root:
  blender --background --python tools/blender/inspect_baie_des_rois_v01.py -- \
    --input "baie des rois/Baie_des_Rois_reproduction_photos_corrigee.glb" \
    --output "reports/baie_des_rois_v01"

The script imports the source GLB into a fresh Blender scene and writes:
- objects.csv: one row per object, including world bounds and mesh statistics;
- materials.csv: one row per material slot, including Principled values and image nodes;
- inventory.json: complete structured inventory and summary.

It never saves or exports over the source GLB.
"""
import argparse
import csv
import json
import os
import sys

import bpy
from mathutils import Vector


def parse_args():
    argv = sys.argv
    argv = argv[argv.index("--") + 1:] if "--" in argv else []
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--input", required=True, help="Source GLB path")
    parser.add_argument("--output", required=True, help="Output directory")
    return parser.parse_args(argv)


def socket_value(node, names, default=None):
    if node is None:
        return default
    for name in names:
        socket = node.inputs.get(name)
        if socket is not None:
            value = socket.default_value
            if hasattr(value, "__len__") and not isinstance(value, str):
                return list(value)
            return value
    return default


def material_record(material, object_name, slot_index):
    record = {
        "object": object_name,
        "slot_index": slot_index,
        "material": material.name if material else "",
        "diffuse_color": list(material.diffuse_color) if material else None,
        "roughness": None,
        "metallic": None,
        "alpha": None,
        "transmission": None,
        "principled_base_color": None,
        "image_nodes": [],
    }
    if not material or not material.use_nodes or not material.node_tree:
        return record

    principled = next(
        (node for node in material.node_tree.nodes if node.type == "BSDF_PRINCIPLED"),
        None,
    )
    record["roughness"] = socket_value(principled, ["Roughness"])
    record["metallic"] = socket_value(principled, ["Metallic"])
    record["alpha"] = socket_value(principled, ["Alpha"])
    record["transmission"] = socket_value(principled, ["Transmission Weight", "Transmission"])
    record["principled_base_color"] = socket_value(principled, ["Base Color"])

    for node in material.node_tree.nodes:
        if node.type == "TEX_IMAGE" and node.image:
            image = node.image
            record["image_nodes"].append({
                "node": node.name,
                "image": image.name,
                "filepath": bpy.path.abspath(image.filepath) if image.filepath else "",
                "packed": bool(image.packed_file),
                "colorspace": image.colorspace_settings.name,
            })
    return record


def object_record(obj):
    world_corners = [obj.matrix_world @ Vector(corner) for corner in obj.bound_box]
    if world_corners:
        minimum = [min(v[i] for v in world_corners) for i in range(3)]
        maximum = [max(v[i] for v in world_corners) for i in range(3)]
        center = [(minimum[i] + maximum[i]) * 0.5 for i in range(3)]
        dimensions = [maximum[i] - minimum[i] for i in range(3)]
    else:
        minimum = maximum = center = dimensions = [0.0, 0.0, 0.0]

    mesh = obj.data if obj.type == "MESH" else None
    materials = []
    for index, slot in enumerate(obj.material_slots):
        materials.append(slot.material.name if slot.material else "")

    return {
        "name": obj.name,
        "type": obj.type,
        "parent": obj.parent.name if obj.parent else "",
        "collection": [collection.name for collection in obj.users_collection],
        "location_local": list(obj.location),
        "rotation_euler": list(obj.rotation_euler),
        "scale": list(obj.scale),
        "bounds_min_world": minimum,
        "bounds_max_world": maximum,
        "center_world": center,
        "dimensions_world": dimensions,
        "vertices": len(mesh.vertices) if mesh else 0,
        "edges": len(mesh.edges) if mesh else 0,
        "polygons": len(mesh.polygons) if mesh else 0,
        "materials": materials,
        "material_slots": len(obj.material_slots),
        "hide_render": obj.hide_render,
        "hide_viewport": obj.hide_viewport,
    }


def main():
    args = parse_args()
    source = os.path.abspath(args.input)
    output = os.path.abspath(args.output)
    if not os.path.isfile(source):
        raise FileNotFoundError("GLB source not found: " + source)
    os.makedirs(output, exist_ok=True)

    # Reset only the temporary Blender scene; the source file is read-only.
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)
    bpy.ops.import_scene.gltf(filepath=source)
    bpy.context.view_layer.update()

    objects = [object_record(obj) for obj in bpy.context.scene.objects]
    material_rows = []
    seen = set()
    for obj in bpy.context.scene.objects:
        for index, slot in enumerate(obj.material_slots):
            material = slot.material
            key = (obj.name, index, material.name if material else "")
            if key in seen:
                continue
            seen.add(key)
            material_rows.append(material_record(material, obj.name, index))

    meshes = [row for row in objects if row["type"] == "MESH"]
    summary = {
        "source": source,
        "source_size_bytes": os.path.getsize(source),
        "blender_version": bpy.app.version_string,
        "object_count": len(objects),
        "mesh_object_count": len(meshes),
        "non_mesh_object_count": len(objects) - len(meshes),
        "vertex_count": sum(row["vertices"] for row in meshes),
        "edge_count": sum(row["edges"] for row in meshes),
        "polygon_count": sum(row["polygons"] for row in meshes),
        "material_slot_count": sum(row["material_slots"] for row in objects),
        "unique_material_names": sorted({
            name for row in objects for name in row["materials"] if name
        }),
    }
    payload = {
        "summary": summary,
        "objects": objects,
        "material_slots": material_rows,
    }

    json_path = os.path.join(output, "inventory.json")
    with open(json_path, "w", encoding="utf-8") as handle:
        json.dump(payload, handle, ensure_ascii=False, indent=2)

    object_fields = [
        "name", "type", "parent", "collection", "location_local",
        "rotation_euler", "scale", "bounds_min_world", "bounds_max_world",
        "center_world", "dimensions_world", "vertices", "edges", "polygons",
        "materials", "material_slots", "hide_render", "hide_viewport",
    ]
    with open(os.path.join(output, "objects.csv"), "w", newline="", encoding="utf-8-sig") as handle:
        writer = csv.DictWriter(handle, fieldnames=object_fields)
        writer.writeheader()
        for row in objects:
            writer.writerow({
                key: json.dumps(row[key], ensure_ascii=False) if isinstance(row[key], (list, dict)) else row[key]
                for key in object_fields
            })

    material_fields = [
        "object", "slot_index", "material", "diffuse_color", "roughness",
        "metallic", "alpha", "transmission", "principled_base_color", "image_nodes",
    ]
    with open(os.path.join(output, "materials.csv"), "w", newline="", encoding="utf-8-sig") as handle:
        writer = csv.DictWriter(handle, fieldnames=material_fields)
        writer.writeheader()
        for row in material_rows:
            writer.writerow({
                key: json.dumps(row[key], ensure_ascii=False) if isinstance(row[key], (list, dict)) else row[key]
                for key in material_fields
            })

    print("BAIE_V01_INSPECTION_OK")
    print(json.dumps(summary, ensure_ascii=False, indent=2))
    print("INVENTORY_JSON:", json_path)
    print("OBJECTS_CSV:", os.path.join(output, "objects.csv"))
    print("MATERIALS_CSV:", os.path.join(output, "materials.csv"))


if __name__ == "__main__":
    main()
